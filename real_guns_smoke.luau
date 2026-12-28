-- Realistic Guns by Back2Back: smoke from the barrel.
-- A thin jet with every shot, and a hot barrel that keeps smoking after a long spray.
-- On or off: press END in the game, "Gun smoke".

local MOST = 130 -- puffs at once
local GUNS = { -- only these smoke: no taser, launchers or thrown things
    [0x5875B5DC] = true, -- Glock 17
    [0x58A6DAA2] = true, -- Glock 18
    [0x5DD5E66D] = true, -- AK-47
    [0x01B42DD9] = true, -- AK Draco
    [0x5694B416] = true, -- Ruger 10/22
    [0xA0F6D6A7] = true, -- Taurus TCP .380
    [0x63701876] = true, -- Colt M1911
    [0x362C337E] = true, -- Beretta M9
    [0xB46F4EFE] = true, -- Beretta 93R
    [0x9FCAD864] = true, -- SIG Sauer P320
    [0xB0942FB7] = true, -- S&W Model 10 .38
    [0x40C2BFB8] = true, -- Ruger LCR
    [0x29EB8AE0] = true, -- Desert Eagle
    [0x63900E61] = true, -- Colt Python .357
    [0x796A1F2A] = true, -- S&W Model 29
    [0xA96D4140] = true, -- Taurus Raging Bull
    [0x5EA6E528] = true, -- CZ Scorpion EVO 3
    [0x3B209582] = true, -- KRISS Vector
    [0x42A2194A] = true, -- SIG Sauer MPX
    [0x9B877501] = true, -- H&K MP5
    [0xEDDA1BF8] = true, -- H&K MP5K
    [0x241C85A2] = true, -- Ruger MP9
    [0x817F229B] = true, -- TEC-9
    [0xE685E32F] = true, -- S&W M&P FPC
    [0x78F78BAD] = true, -- FN P90
    [0x298D4E30] = true, -- Colt M4A1
    [0x1CDD313E] = true, -- Springfield Hellion
    [0xB371B958] = true, -- H&K G36C
    [0x77080F3E] = true, -- Ruger Mini-14
    [0xD1882243] = true, -- FN M249
    [0xD20C3144] = true, -- FN FAL
    [0xACBF3E81] = true, -- Springfield M1A
    [0xCF339C0D] = true, -- Springfield M21
    [0xF2FB85F4] = true, -- M60E6
    [0x13A8DC79] = true, -- Remington 700
    [0x3DB03763] = true, -- Winchester Model 70
    [0xC4E9D4ED] = true, -- Winchester XPR
    [0xF6F083A9] = true, -- Barrett M82
    [0x2F824957] = true, -- Barrett MRAD
    [0x73C0E6BD] = true, -- Remington TAC-14
    [0xF238661C] = true, -- Remington 870
    [0x2E40179C] = true, -- Beretta 1301
    [0xA4C51AAE] = true, -- Beretta A400
    [0x218CBD7D] = true, -- Benelli M4 Short
    [0x8A47693C] = true, -- SPAS-12
    [0x62315124] = true, -- Saiga-12
    [0x6EE185AC] = true, -- Browning Citori
    [0xDD26FA33] = true, -- Browning Citori Sawed-Off
    [0x3A7F4DE1] = true, -- Winchester Model 21
    [0xF6A49C8C] = true, -- Winchester 21 Sawed-Off
}

local J, call = vise.joaat, vise.native.call
local MUZZLE = J("WAP_Muzzle")
local clock, said = 0, {}
local function log(text) vise.log("[Real Guns smoke] " .. text) end
local function try(name, sig, ...)
    local ok, a, b, c = pcall(call, name, sig, ...)
    if not ok then
        if not said[name] then said[name] = true log(name .. " failed: " .. tostring(a)) end
        return nil
    end
    return a, b, c
end
local function valid(h) return h ~= nil and vise.native.handle_valid(h) end
local function rnd(a, b) return a + (b - a) * math.random() end

local bx, by = buffer.create(8), buffer.create(8)
local function screen(x, y, z)
    if try("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b", x, y, z, bx, by) ~= true then return nil end
    return buffer.readf32(bx, 0), buffer.readf32(by, 0)
end

local puffs, shots, busiest, slowest = {}, 0, 0, 0
local function puff(x, y, z, vx, vy, vz, drag, rise, life, s0, s1, alpha)
    if #puffs >= MOST then table.remove(puffs, 1) end
    puffs[#puffs + 1] = { x = x, y = y, z = z, vx = vx, vy = vy, vz = vz, drag = drag, rise = rise, age = 0, life = life, full = 14,
        s0 = s0, s1 = s1, alpha = alpha, pic = "real_guns_smoke/w" .. math.random(6), turn = rnd(0, 6.28) }
end

-- Where the barrel ends and where it points: the gun's own axis that runs to the muzzle.
local function barrel(gun)
    local bone = try("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", gun, MUZZLE)
    if type(bone) ~= "number" or bone < 0 then return nil end
    local mx, my, mz = try("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", gun, bone)
    local ox, oy, oz = try("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", gun, 0, 0, 0)
    if type(mx) ~= "number" or type(ox) ~= "number" then return nil end
    local best, dx, dy, dz = 0, 0, 0, 0
    for i = 1, 2 do
        local ax, ay, az = try("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", gun, if i == 1 then 1 else 0, if i == 2 then 1 else 0, 0)
        if type(ax) == "number" then
            ax, ay, az = ax - ox, ay - oy, az - oz
            local along = ax * (mx - ox) + ay * (my - oy) + az * (mz - oz)
            if math.abs(along) > math.abs(best) then
                local s = if along < 0 then -1 else 1
                best, dx, dy, dz = along, ax * s, ay * s, az * s
            end
        end
    end
    if best == 0 then return nil end
    return mx, my, mz, dx, dy, dz
end

local heat, last_shot, next_wisp = 0, -9, 0
local middle = 0 -- from the point the game gives for a person up to the hips: 0 when that is the hips, 1 when it is the feet
local function shot(gun, me)
    local mx, my, mz, dx, dy, dz = barrel(gun)
    if mx == nil then return end
    shots += 1
    local _, _, pz = try("ENTITY::GET_ENTITY_COORDS", "h,b->v3", me, true)
    if type(pz) == "number" then
        local up = mz - pz
        middle = if up > 0.95 then 1 else 0
    end
    local quiet = try("WEAPON::_IS_PED_CURRENT_WEAPON_SILENCED", "h->b", me) == true
    local size = if quiet then 0.6 else 1
    -- the jet: thrown well away from the shooter, thin, gone in a moment. Real cartridges leave little smoke.
    for i = 1, 6 do
        local v = (4 + i * 2.6) * size * rnd(0.8, 1.2)
        local w = 0.05 * v
        local from = 0.06 + 0.05 * i
        puff(mx + dx * from, my + dy * from, mz + dz * from,
            dx * v + rnd(-w, w), dy * v + rnd(-w, w), dz * v + rnd(-w, w),
            8, 0.1, rnd(0.4, 0.6) + 0.05 * i, 0.02 + 0.006 * i, (0.1 + 0.035 * i) * size, 0.12)
    end
    -- the burst itself: a dense round puff right at the barrel, gone in a moment (as in slow-motion film of a real pistol)
    puff(mx + dx * 0.07, my + dy * 0.07, mz + dz * 0.07, dx * 1.5, dy * 1.5, dz * 1.5, 5, 0.1, 0.24, 0.03, 0.15 * size, 0.24)
    puffs[#puffs].full = 20
    -- a haze builds up only when you keep firing
    if math.random() < 0.1 + 0.45 * heat then
        local v = rnd(9, 15) * size
        puff(mx + dx * 0.3, my + dy * 0.3, mz + dz * 0.3, dx * v, dy * v, dz * v + 0.1, 6, 0.06, rnd(0.9, 1.5), 0.08, rnd(0.28, 0.42) * size, 0.12)
        puffs[#puffs].full = 4
    end
    heat = math.min(1, heat + 0.07)
    last_shot = clock
end

local clip, was, shooting_was = nil, nil, false
local function clip_of(ped)
    local guid, loaded = buffer.create(16), buffer.create(16)
    if try("WEAPON::_GET_CURRENT_PED_WEAPON_GUID", "h,buf->b", ped, guid) ~= true then return nil end
    if try("WEAPON::GET_AMMO_IN_CLIP_BY_INVENTORY_UID", "h,buf,buf->b", ped, loaded, guid) ~= true then return nil end
    return buffer.readi32(loaded, 0)
end

local held = { x = nil, y = 0, z = 0, flow = 0 } -- flow: how much smoke leaves the barrel now, 0 to 1, always changes slowly
local line = nil -- where your body is on the screen
local function soft(v) v = math.clamp(v, 0, 1) return v * v * (3 - 2 * v) end
-- how free of your body a point on the screen is: 0 behind it, 1 next to it
local function clear_of_body(px, py, d, edge)
    if line == nil then return 1 end
    local along = math.clamp(((px - line.ax) * line.ex + (py - line.ay) * line.ey) / math.max(1, line.ex * line.ex + line.ey * line.ey), 0, 1)
    local there = line.body + (line.low - line.body) * along
    if d <= there - 0.3 then return 1 end
    local off = math.sqrt((px - line.ax - line.ex * along) ^ 2 + (py - line.ay - line.ey * along) ^ 2)
    return math.clamp((off - 0.28 * line.scale / there) / math.max(1, edge), 0, 1)
end

-- The choice in the sound menu. It is kept for the next time the game starts.
local kept_ok, kept = pcall(vise.storage.get, "smoke")
local on = not (kept_ok and kept == false)
pcall(vise.events.on, "real_guns:smoke", function(message)
    if type(message) == "table" and type(message.on) == "boolean" and message.on ~= on then
        on = message.on
        pcall(vise.storage.set, "smoke", on)
        log(if on then "menu: on" else "menu: off")
    end
end)

local function weapon_of(ped)
    local out = buffer.create(16)
    if try("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", ped, out, 0, false) ~= true then return 0 end
    return buffer.readu32(out, 0)
end

local show, light, light_at = {}, 0.8, -9
local function tick(dt)
    clock += dt
    if not on then
        if #puffs > 0 or #show > 0 then puffs, show, line = {}, {}, nil end
        clip, was, heat = nil, nil, 0
        return
    end
    if not vise.native.available() then return end
    local me = try("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(me) then show = {} return end

    local gun = try("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", me, 0)
    if valid(gun) and GUNS[weapon_of(me)] then
        local now, shooting = clip_of(me), try("PED::IS_PED_SHOOTING", "h->b", me) == true
        if gun == was and ((now ~= nil and clip ~= nil and now < clip and clip - now <= 3) or (now == nil and shooting and not shooting_was)) then shot(gun, me) end
        if gun ~= was then heat = 0 end
        clip, was, shooting_was = now, gun, shooting
        -- a hot barrel keeps smoking after the last shot
        heat = math.max(0, heat - dt * 0.22)
        -- after a long spray that lasts seconds and dies out slowly; after a few shots there is none
        local want = if clock - last_shot > 0.12 then soft((heat - 0.2) / 0.5) else 0
        if want > 0 or held.flow > 0.02 then
            local mx, my, mz = barrel(gun)
            if mx ~= nil then
                local px, py, pz = try("ENTITY::GET_ENTITY_COORDS", "h,b->v3", me, true)
                local rx, ry, rz = mx - (px or 0), my - (py or 0), mz - (pz or 0)
                if held.x ~= nil and dt > 0 then -- a barrel that swings fast leaves less
                    local speed = math.sqrt((rx - held.x) ^ 2 + (ry - held.y) ^ 2 + (rz - held.z) ^ 2) / dt
                    want *= math.clamp(1 - (speed - 0.6) / 1.6, 0, 1)
                end
                held.x, held.y, held.z = rx, ry, rz
                local sx, sy = screen(mx, my, mz)
                local kx, ky, kz = try("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
                local w, h = vise.ui.viewport_size()
                if sx ~= nil and type(kx) == "number" and type(w) == "number" and line ~= nil then -- none while the barrel is behind your head (reloading)
                    local d = math.sqrt((mx - kx) ^ 2 + (my - ky) ^ 2 + (mz - kz) ^ 2)
                    want *= clear_of_body(sx * w, sy * h, d, 0.12 * line.scale / math.max(0.3, d))
                end
                held.flow += (want - held.flow) * (1 - math.exp(-dt * (if want > held.flow then 5 else 7)))
                if held.flow > 0.05 and clock >= next_wisp then
                    next_wisp = clock + 0.045
                    puff(mx, my, mz + 0.01, 0, 0, 0.15, 1.5, 0.42, rnd(1.2, 1.7), 0.018, 0.08 + 0.07 * held.flow, 0.2 * held.flow)
                    puffs[#puffs].turn = clock * 1.8
                    puffs[#puffs].full = 5
                end
            end
        else
            held.x, held.flow = nil, 0
        end
    else
        clip, was, heat = nil, nil, 0
        held.x, held.flow = nil, 0
    end

    -- move and fade
    for i = #puffs, 1, -1 do
        local p = puffs[i]
        p.age += dt
        if p.age >= p.life then table.remove(puffs, i) else
            local k = math.exp(-p.drag * dt)
            p.vx *= k p.vy *= k p.vz = p.vz * k + p.rise * (1 - k)
            local sway = 0.06 * math.min(1, p.age * 2)
            p.x += (p.vx + 0.05 + math.sin(p.turn + p.age * 3) * sway) * dt
            p.y += (p.vy + math.cos(p.turn + p.age * 2.3) * sway) * dt
            p.z += p.vz * dt
        end
    end
    busiest = math.max(busiest, #puffs)

    local out = {}
    if #puffs > 0 then
        if clock - light_at > 5 then
            light_at = clock
            local hour = try("CLOCK::GET_CLOCK_HOURS", "->i32")
            light = if type(hour) ~= "number" or (hour >= 7 and hour < 19) then 0.55 elseif hour >= 6 and hour < 21 then 0.42 else 0.26
        end
        local cx, cy, cz = try("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
        local w, h = vise.ui.viewport_size()
        if type(cx) == "number" and type(w) == "number" and w > 0 then
            -- how big one metre is on the screen at this distance
            local q = puffs[#puffs]
            local sx, sy = screen(q.x, q.y, q.z)
            local far = math.sqrt((q.x - cx) ^ 2 + (q.y - cy) ^ 2 + (q.z - cz) ^ 2)
            local sum = 0
            if sx ~= nil then
                for i = 1, 3 do
                    local ax, ay = screen(q.x + (if i == 1 then 0.02 else 0), q.y + (if i == 2 then 0.02 else 0), q.z + (if i == 3 then 0.02 else 0))
                    if ax ~= nil then sum += ((ax - sx) * w) ^ 2 + ((ay - sy) * h) ^ 2 end
                end
            end
            local scale = math.sqrt(sum / 2) / 0.02 * far
            -- your own body stands in front of smoke that is further away
            local bx0, by0, bz0 = try("ENTITY::GET_ENTITY_COORDS", "h,b->v3", me, true)
            line = nil
            if type(bx0) == "number" and scale > 0 then
                local tx, ty = screen(bx0, by0, bz0 + middle + 0.78)
                local lx, ly = screen(bx0, by0, bz0 + middle - 0.5)
                local body = math.sqrt((bx0 - cx) ^ 2 + (by0 - cy) ^ 2 + (bz0 + middle + 0.78 - cz) ^ 2)
                if tx ~= nil and lx ~= nil and body > 0.8 then
                    line = { ax = tx * w, ay = ty * h, ex = (lx - tx) * w, ey = (ly - ty) * h, scale = scale,
                        body = body, low = math.sqrt((bx0 - cx) ^ 2 + (by0 - cy) ^ 2 + (bz0 + middle - 0.5 - cz) ^ 2) }
                end
            end
            if scale > 0 then
                for _, p in ipairs(puffs) do
                    local x, y = screen(p.x, p.y, p.z)
                    local d = math.sqrt((p.x - cx) ^ 2 + (p.y - cy) ^ 2 + (p.z - cz) ^ 2)
                    if x ~= nil and d > 0.15 and d < 60 then
                        local t = p.age / p.life
                        local size = (p.s0 + (p.s1 - p.s0) * math.sqrt(t)) * 2 * scale / d
                        local a = p.alpha * soft(p.age * p.full) * (1 - t) ^ 1.5
                        a *= clear_of_body(x * w, y * h, d, size * 0.4)
                        a *= math.clamp((d - 0.6) / 1.2, 0, 1) -- not in your face
                        -- very faint pictures are drawn as flat patches with hard edges, and stopping early makes them pop.
                        -- So below 0.07 the smoke dissolves: pictures of which the thin edges go first and the core last.
                        if a > 0.004 then
                            local step = if a >= 0.07 then 0 else math.clamp(math.ceil((0.07 - a) / 0.066 * 6), 1, 6)
                            out[#out + 1] = { if step == 0 then p.pic .. ".png" else p.pic .. "_" .. step .. ".png", x * w - size / 2, y * h - size / 2, math.min(size, h), math.clamp(a, 0.035, 1) }
                        end
                    end
                end
            end
        end
    end
    if #puffs == 0 then line = nil end
    show = out
end

local idle = 0 -- pictures drawn without a tick: then the game is paused
local since = 0
vise.on_tick(function(dt)
    idle = 0
    local from = vise.perf.now_ms()
    local ok, problem = pcall(tick, dt)
    if not ok and not said[problem] then said[problem] = true log("problem: " .. tostring(problem)) end
    slowest = math.max(slowest, vise.perf.now_ms() - from)
    since += dt
    if since > 60 then
        if busiest > 0 then log(string.format("%d shots, at most %d puffs, slowest tick %.2f ms", shots, busiest, slowest)) end
        since, busiest, slowest = 0, 0, 0
    end
end)

-- load every picture before the first shot, else the smoke blinks the first time
local ready = {}
for n = 1, 6 do for s = 0, 6 do ready[#ready + 1] = "real_guns_smoke/w" .. n .. (if s == 0 then "" else "_" .. s) .. ".png" end end
local told, tries = 0, 0
vise.ui.on_hud(function()
    idle += 1
    if idle > 6 then return end
    if #ready > 0 then tries += 1 end
    if #ready > 0 and tries < 2000 and vise.ui.draw_image(ready[#ready], -9, -9, 2, 2, 1, 1, 1, 0.01) then
        ready[#ready] = nil
        if #ready == 0 then log("all pictures loaded") end
    end
    for _, s in ipairs(show) do
        local drawn = vise.ui.draw_image(s[1], s[2], s[3], s[4], s[4], light, light * 0.985, light * 0.93, s[5])
        if not drawn and told < 5 then told += 1 log("picture not drawn yet: " .. s[1]) end
    end
end)

log("loaded, smoke is " .. (if on then "on" else "off"))
