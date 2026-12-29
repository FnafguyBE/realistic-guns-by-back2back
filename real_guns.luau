-- Real Guns v0.1: real gun names. Tested with VODKA (GTA VI 1.0.2.1), should work on any port that has VISE. Offline story mode.
--
-- To change a name, edit the LAST text on its line below and save the file.
-- A gun is only renamed when the game's own text matches the game name listed here.

local GUNS = {
    -- { code, name in the game, real name }
    -- Pistols
    { 0x63701876, "Duke 1922", "Colt M1911" },
    { 0x29EB8AE0, "Fairview Kalinga .50", "Desert Eagle .50" },
    { 0x362C337E, "Girardi ES9", "Beretta M9" },
    { 0xB46F4EFE, "Girardi ES18", "Beretta 93R" },
    { 0x5875B5DC, "Klose K17", "Glock 17" },
    { 0x58A6DAA2, "Klose K17 MCD", "Glock 18" },
    { 0x9FCAD864, "Schlamm DRX", "SIG Sauer P320" },
    { 0xA0F6D6A7, "Scorpio Nipper .38", "Taurus TCP .380" },
    -- Revolvers
    { 0x63900E61, "Duke Mustang .357", "Colt Python .357" },
    { 0xB0942FB7, "Hawk & Little .38", "S&W Model 10 .38" },
    { 0x796A1F2A, "Hawk & Little Morgan", "S&W Model 29" },
    { 0xA96D4140, "Scorpio Akulus", "Taurus Raging Bull" },
    { 0x40C2BFB8, "Wortham WCR1", "Ruger LCR" },
    -- SMGs
    { 0x78F78BAD, "AdB PD-90", "FN P90" },
    { 0x5EA6E528, "BZI Vatra", "CZ Scorpion EVO 3" },
    { 0x3B209582, "Deever Tech DSG", "KRISS Vector" },
    { 0x42A2194A, "Schlamm DW-9", "SIG Sauer MPX" },
    { 0x9B877501, "Vom Feuer VF5", "H&K MP5" },
    { 0xEDDA1BF8, "Vom Feuer VF5C", "H&K MP5K" },
    { 0x241C85A2, "Wortham W-10", "Ruger MP9" },
    { 0x817F229B, "Zhang Wu Type 9", "TEC-9" },
    -- Assault rifles
    { 0xD20C3144, "AdB FRA", "FN FAL" },
    { 0x298D4E30, "Duke 556", "Colt M4A1" },
    { 0x1CDD313E, "Hillinger Heathen", "Springfield Hellion" },
    { 0x01B42DD9, "Kozlov Hind", "AK Draco" },
    { 0x5DD5E66D, "Kozlov KZ-59", "AK-47" },
    { 0xB371B958, "Vom Feuer VF-G1", "H&K G36C" },
    -- Rifles
    { 0xE685E32F, "Hawk & Little Mediator", "S&W M&P FPC" },
    { 0xACBF3E81, "Hillinger M306", "Springfield M1A" },
    { 0xCF339C0D, "Hillinger M306 TMR", "Springfield M21" },
    { 0x77080F3E, "Wortham W-14", "Ruger Mini-14" },
    { 0x5694B416, "Wortham W-22", "Ruger 10/22" },
    -- Shotguns
    { 0x73C0E6BD, "Fortune & Son Gorse 425", "Remington TAC-14" },
    { 0xF238661C, "Fortune & Son Moreland 850", "Remington 870" },
    { 0x2E40179C, "Girardi AZ1200", "Beretta 1301" },
    { 0xA4C51AAE, "Girardi Super400", "Beretta A400" },
    { 0x218CBD7D, "Girardi Verro", "Benelli M4 Short" },
    { 0x8A47693C, "Goodwin Comshot 12", "SPAS-12" },
    { 0x62315124, "Kozlov KVGA-12", "Saiga-12" },
    { 0x6EE185AC, "Mason & Keen Longshot", "Browning Citori" },
    { 0xDD26FA33, "Mason & Keen Shortstraw", "Browning Citori Sawed-Off" },
    { 0x3A7F4DE1, "Shrewsbury Drifter", "Winchester Model 21" },
    { 0xF6A49C8C, "Shrewsbury Hobo", "Winchester 21 Sawed-Off" },
    -- Sniper rifles
    { 0xF6F083A9, "Fairview FF-50", "Barrett M82" },
    { 0x2F824957, "Fairview FF-SR", "Barrett MRAD" },
    { 0x13A8DC79, "Fortune & Son Laird 350", "Remington 700" },
    { 0x3DB03763, "Shrewsbury SM-69", "Winchester Model 70" },
    { 0xC4E9D4ED, "Shrewsbury SMS-01", "Winchester XPR" },
    -- Machine guns
    { 0xD1882243, "AdB M350", "FN M249" },
    { 0xF2FB85F4, "Goodwin LMG 6", "M60E6" },
    -- Launchers and special
    { 0x7115D13A, "Deever Tech GLR40", "Milkor MGL" },
    { 0x1FEF3CBD, "Hauners H-AT", "M72 LAW" },
    { 0x9A605B86, "Hillinger Boomer", "M79" },
    { 0xF591E1D5, "Coil Shocker", "Taser X26" },
}

-- The Brand line on the gun info card. The game has one text per brand, so two makers can share a line.
local BRANDS = {
    -- { text code, brand in the game, real brand }
    { 0x2F756162, "Duke", "Colt" },
    { 0x06A216BD, "Fairview Firearms", "Barrett / Magnum Research" },
    { 0x3AA9EF96, "Girardi", "Beretta" },
    { 0x247975D7, "Klose", "Glock" },
    { 0xF0322204, "Schlamm", "SIG Sauer" },
    { 0xE1FD32E0, "Scorpio", "Taurus" },
    { 0xC46868A4, "Hawk & Little", "Smith & Wesson" },
    { 0x2E304DF6, "Wortham", "Ruger" },
    { 0x61C6EF2D, "Armurerie de Belgique", "FN Herstal" },
    { 0x848F20FB, "Bohemia Zbraň Industries", "CZ" },
    { 0xCC393D09, "Deever Tech", "KRISS / Milkor" },
    { 0xF52B6B10, "Vom Feuer", "Heckler & Koch" },
    { 0xE39FFE2C, "Zhang Wu", "Intratec" },
    { 0x9DCF0EA2, "Hillinger", "Springfield Armory" },
    { 0xC856ABDF, "Kozlov", "Kalashnikov" },
    { 0x322939ED, "Fortune & Son", "Remington" },
    { 0x7C9988A1, "Goodwin", "Franchi / U.S. Ordnance" },
    { 0x49B20F3C, "Mason & Keen", "Browning" },
    { 0xF8F8C23C, "Shrewsbury", "Winchester" },
    { 0xE62BE403, "Hauners Industries", "Nammo" },
    { 0x0EF7F5B4, "Coil", "TASER" },
}

local RETRY_SECONDS = 10
local MAX_ROUNDS = 6

local call = vise.native.call

local function log(text)
    vise.log("[Real Guns] " .. text)
end

-- Compare without capitals, spaces or punctuation.
local function plain(text)
    return (string.gsub(string.lower(text), "[^%w]", ""))
end

local function read_label(hash)
    if type(hash) ~= "number" or hash == 0 then
        return nil
    end
    local out = buffer.create(256)
    local ok = pcall(call, "VISE::_GET_TEXT_LABEL", "u32,buf,i32->b", hash, out, 256)
    if not ok then
        return nil
    end
    local text = string.match(buffer.tostring(out), "^[^%z]*")
    if text == nil or text == "" then
        return nil
    end
    return text
end

local function write_label(hash, text)
    local b = buffer.create(#text + 1)
    buffer.writestring(b, 0, text)
    local ok, shown = pcall(call, "VISE::_SET_TEXT_LABEL", "u32,buf->b", hash, b)
    return ok and shown == true, shown
end

-- Text codes that may hold this gun's name, as { hash, where it came from }.
local function from_item(code)
    local list = { { code, "item" } }
    local info = buffer.create(256)
    local ok, filled = pcall(call, "ITEMDATABASE::ITEMDATABASE_FILLOUT_ITEM_INFO", "u32,buf->b", code, info)
    if ok and filled == true then
        for at = 0, 124, 4 do
            local value = buffer.readu32(info, at)
            if value > 0xFFFF and value ~= code then
                list[#list + 1] = { value, "info+" .. at }
            end
        end
    end
    return list
end

local function from_localization(code)
    local list = {}
    local ok, types = pcall(call, "ITEMDATABASE::_ITEMDATABASE_LOCALIZATION_GET_NUM_LABEL_TYPES", "u32->i32", code)
    if not ok or type(types) ~= "number" or types < 1 or types > 16 then
        return list
    end
    for t = 0, types - 1 do
        local ok_t, kind = pcall(call, "ITEMDATABASE::_ITEMDATABASE_LOCALIZATION_GET_TYPE", "u32,i32->u32", code, t)
        if ok_t and type(kind) == "number" and kind ~= 0 then
            local ok_n, n = pcall(call, "ITEMDATABASE::_ITEMDATABASE_LOCALIZATION_GET_NUM_VALUES", "u32,u32->i32", code, kind)
            if ok_n and type(n) == "number" and n >= 1 and n <= 16 then
                for i = 0, n - 1 do
                    local ok_v, value = pcall(call, "ITEMDATABASE::_ITEMDATABASE_LOCALIZATION_GET_VALUE", "u32,u32,i32->u32", code, kind, i)
                    if ok_v and type(value) == "number" then
                        list[#list + 1] = { value, string.format("type 0x%08X #%d", kind, i), kind }
                    end
                end
            end
        end
    end
    return list
end

local owned = {} -- text codes this mod changed
local done = {}
local renamed = 0

local function remember()
    local list = {}
    for hash in pairs(owned) do
        list[#list + 1] = hash
    end
    pcall(vise.storage.set, "labels", list)
end

local function try_list(gun, list, notes)
    local hit = false
    for _, entry in ipairs(list) do
        local text = read_label(entry[1])
        if text ~= nil then
            notes[#notes + 1] = string.format('%s 0x%08X "%s"', entry[2], entry[1], string.sub(text, 1, 60))
            if plain(text) == plain(gun[2]) then
                local ok, why = write_label(entry[1], gun[3])
                if ok then
                    owned[entry[1]] = true
                    hit = true
                else
                    log("could not rename " .. gun[2] .. ": " .. tostring(why))
                end
            end
        end
    end
    return hit
end

-- The game also has a longer name, like "KZ-59 Assault Rifle", often without the brand.
local LONG_NAME = 0x00DCA6E6
local longer = 0

-- "KZ-59 Assault Rifle" -> "AK-47 Assault Rifle". Nil when the text doesn't start with the gun's own name.
local function long_name(text, old, new)
    -- Two brands are shortened here: "H&L Morgan Revolver", "MK Longshot Shotgun".
    text = string.match(text, "^H&L (.+)$") or string.match(text, "^MK (.+)$") or text
    local part = old
    while part ~= nil and part ~= "" do
        if string.sub(text, 1, #part) == part then
            local rest = string.sub(text, #part + 1)
            if rest == "" or string.sub(rest, 1, 1) == " " then
                return new .. rest
            end
        end
        part = string.match(part, "^%S+%s+(.+)$")
    end
    return nil
end

-- In other languages the kind of gun comes first and the short name is only that kind: "Fusil d'assaut" and
-- "Fusil d'assaut KZ-59". So there the gun's own name is changed wherever it is: "Fusil d'assaut AK-47".
local function name_inside(text, old, new)
    text = string.gsub(text, "\194\160", " ") -- a space that does not break the line, like in "Comshot 12"
    local part = old
    while part ~= nil and part ~= "" do
        local from, to = string.find(text, part, 1, true)
        while from ~= nil do
            local before, after = string.sub(text, 1, from - 1), string.sub(text, to + 1)
            if (before == "" or string.sub(before, -1) == " ") and (after == "" or string.sub(after, 1, 1) == " ") then
                before = string.match(before, "^(.*)H&L $") or string.match(before, "^(.*)MK $") or before
                return before .. new .. after
            end
            from, to = string.find(text, part, to + 1, true)
        end
        part = string.match(part, "^%S+%s+(.+)$")
    end
    return nil
end

local foreign = false -- the game is not in English

local function rename_long(gun)
    for _, entry in ipairs(from_localization(gun[1])) do
        local text = read_label(entry[1])
        if text ~= nil and not owned[entry[1]] then
            if entry[3] == LONG_NAME then
                local new = long_name(text, gun[2], gun[3])
                if new == nil and foreign then
                    new = name_inside(text, gun[2], gun[3])
                end
                local ok, why = false, "other text"
                if new ~= nil then
                    ok, why = write_label(entry[1], new)
                end
                if ok then
                    owned[entry[1]] = true
                    longer = longer + 1
                    log("long name: " .. text .. " -> " .. tostring(new))
                else
                    log("long name kept: " .. text .. " (" .. gun[2] .. "): " .. tostring(why))
                end
            end
        end
    end
end

local function rename(gun, last_round)
    local notes = {}
    local hit = try_list(gun, from_item(gun[1]), notes)
    if not hit then
        hit = try_list(gun, from_localization(gun[1]), notes)
    end
    if hit then
        rename_long(gun)
    elseif foreign then
        local before = longer
        rename_long(gun)
        hit = longer > before
    end
    if hit then
        done[gun[1]] = true
        renamed = renamed + 1
        log(gun[2] .. " -> " .. gun[3])
    elseif last_round then
        log("not found: " .. gun[2] .. " | texts: " .. (if #notes > 0 then table.concat(notes, "; ") else "none"))
    end
end

local branded = 0

local function rebrand(brand, last_round)
    local text = read_label(brand[1])
    if text ~= nil and plain(text) == plain(brand[2]) then
        local ok, why = write_label(brand[1], brand[3])
        if ok then
            owned[brand[1]] = true
            done[brand[1]] = true
            branded = branded + 1
            return
        end
        log("could not change brand " .. brand[2] .. ": " .. tostring(why))
    elseif last_round then
        log("brand not found: " .. brand[2] .. " | text: " .. tostring(text))
    end
end

local function in_world()
    if not vise.native.available() then
        return false
    end
    local ok, ped = pcall(call, "PLAYER::PLAYER_PED_ID", "->h")
    return ok and vise.native.handle_valid(ped)
end

local started, finished = false, false
local index, round, wait = 1, 1, 3

-- "Original gun names" in the sound menu. The choice is kept for the next time the game starts.
local kept_ok, kept = pcall(vise.storage.get, "original")
local original = kept_ok and kept == true
local switch = false -- the choice changed: done in the next tick, natives only work there

pcall(vise.events.on, "real_guns:names", function(message)
    if type(message) ~= "table" or type(message.original) ~= "boolean" then
        return
    end
    if message.original ~= original then
        original, switch = message.original, true
        pcall(vise.storage.set, "original", original)
    end
end)

local function start_over()
    for hash in pairs(owned) do
        pcall(call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash)
    end
    owned, done = {}, {}
    renamed, longer, branded = 0, 0, 0
    remember()
    index, round, wait, finished = 1, 1, 0, false
end

vise.on_tick(function(dt)
    if switch and started and in_world() then
        switch = false
        start_over()
        log(if original then "menu: original gun names" else "menu: real gun names")
    end
    if finished then
        return
    end
    wait = wait - dt
    if wait > 0 then
        return
    end
    if not in_world() then
        wait = 1
        return
    end
    if not started then
        started = true
        local ok_l, language = pcall(call, "LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32") -- the hash of the code, like "fr"
        foreign = ok_l and type(language) == "number" and language % 0x100000000 ~= vise.joaat("en")
        -- Words stay after a script reload: put the game's own back before starting.
        local ok, old = pcall(vise.storage.get, "labels")
        if ok and type(old) == "table" then
            for _, hash in ipairs(old) do
                pcall(call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash)
            end
        end
        return
    end
    if original then
        finished = true
        log("original gun names are on, nothing renamed")
        return
    end
    -- One gun per frame, so the game doesn't stutter.
    local gun = GUNS[index]
    if gun ~= nil then
        index = index + 1
        if not done[gun[1]] then
            rename(gun, round == 1 or round == MAX_ROUNDS)
        end
        return
    end
    local brand = BRANDS[index - #GUNS]
    if brand ~= nil then
        index = index + 1
        if not done[brand[1]] then
            rebrand(brand, round == 1 or round == MAX_ROUNDS)
        end
        return
    end
    remember()
    log(string.format("round %d: %d of %d guns have their real name, %d of %d brands, %d long names", round, renamed, #GUNS, branded, #BRANDS, longer))
    if (renamed == #GUNS and branded == #BRANDS) or round >= MAX_ROUNDS then
        finished = true
        return
    end
    index, round, wait = 1, round + 1, RETRY_SECONDS
end)

log("loaded: " .. #GUNS .. " guns on the list")
