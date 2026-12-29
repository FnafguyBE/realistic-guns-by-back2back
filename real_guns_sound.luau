-- Real Guns v11.16, sound part: real gun sounds that change with distance.
-- Tested with VODKA (GTA VI 1.0.2.1), should work on any port that has VISE. Offline story mode. The names are in real_guns.luau.
--
-- Close by you hear the close recording, far away the far one, in between a mix.
-- End : the menu Guns Sound by Back2Back.

local VERSION = "11.25"
local SHOW_LABEL = true -- small text at the bottom left. The menu (END) can also hide it, and that choice wins
local VOLUME = 1.0 -- everything together, 0 to 2
local GUNS = 0.72 -- only the gunshots, not the echo, silenced guns or explosions
local DOOR_SHOT, DOOR_ROOM = 0.95, 0.15 -- you inside, the shooter outside in sight: his shot from outside, and a little of your own room
local INDOORS = 1.6 -- shots inside a building, on top of GUNS
local CLOSE_UNTIL = 10 -- metres: up to here only the close sound
local MID_FROM = 26 -- metres: from here only the sound of some distance
local FAR_UNTIL, FAR_FROM = 30, 65 -- metres: from the first on the far sound comes in, from the second only that one
local HEAR_CLOSE, HEAR_FAR = 140, 450 -- metres: how far each sound carries
local FULL_UNTIL = 30 -- metres: up to here a shot is at full loudness
local OTHERS, OTHERS_ECHO = 0.9, 1.0 -- shots and echo of other people, compared with your own
local FAR_BOOST = 1.3 -- the far recordings are softer
local AR_FAR_UNTIL, AR_FAR_FROM = 20, 40 -- metres: the same as FAR_UNTIL and FAR_FROM, for rifles
local AR_CROWD = 0.4 -- how much a far rifle gets softer in a busy fight: 1 = as much as the rest, 0 = not at all
local AR_MID = 0.9 -- the same until 40 metres; from there it slowly goes to AR_FAR at 120 metres
local AR_FAR = 1.4 -- extra loudness of rifles far away
local MIN_GAP = 0.045 -- seconds between two shots of one gun
local ECHO = 1.0 -- loudness of all echoes, 0 is off
local ECHO_PLACE = { city = 0.40, inside = 0.45, open = 0.35 } -- per kind of place
local ECHO_GAP = 0.35 -- seconds between two echoes in fast fire
local MENU_KEY = "END" -- the key that opens the menu, until you choose another one in the menu itself

local ALT_SOUNDS = true -- false brings back the sounds of 8.1

local FOLDER = "real_guns_sounds45/"
-- How many recordings there are of each kind: <name>_close1.wav, <name>_far1.wav, ...
local SETS = {
    glockhd = { close = 4, far = 2, volume = 1.51, far_volume = 0.7, echo = 1.3, others = 0.8 }, -- real 9mm outdoors with the earlier Glock on top
    akx = { close = 4, far = 2, volume = 1.76, far_volume = 0.7, echo = 1 }, 
    drx = { close = 4, far = 2, volume = 2.06, far_volume = 0.7, echo = 0.9 }, -- the same, shorter and sharper
    -- far_volume evens out the far recordings, echo makes the echo softer or louder.
    p22x = { close = 4, far = 2, volume = 0.85, far_volume = 0.7, echo = 0.5 }, -- .22 pistol
    p380x = { close = 4, far = 2, volume = 1.5, far_volume = 0.7, echo = 1.1, others = 0.8 }, -- the same, smaller and higher
    coltx = { close = 4, far = 2, volume = 1.49, far_volume = 0.7, echo = 1.6 }, -- real Colt 1911 with a sharper bang
    revx = { close = 4, far = 2, volume = 1.65, far_volume = 0.7, echo = 0.8 }, -- the same field recording, lighter
    deagx = { close = 4, far = 2, volume = 1.76, far_volume = 0.7, echo = 1.6 }, 
    magx = { close = 4, far = 2, volume = 1.7, far_volume = 0.7, echo = 0.9 }, -- real .44 Magnum in an open field
    smgx = { close = 4, far = 2, volume = 1.3, far_volume = 0.7, echo = 0.8 }, -- 9mm submachine gun
    p90x = { close = 4, far = 2, volume = 1.75, far_volume = 0.7, echo = 1 }, -- PPSh, made sharper
    m4x = { close = 4, far = 2, volume = 1.51, far_volume = 0.7, echo = 1 }, -- real 5.56 outdoors with a clean 24 bit AR-15
    br7x = { close = 4, far = 2, volume = 1.8, far_volume = 0.7, echo = 1.1 }, -- real 7.62x54R, outdoors
    m4y = { close = 4, far = 2, volume = 1.8, far_volume = 0.7, echo = 1 }, -- the 5.56 rifles of other people, made like the AK
    sn308 = { close = 4, far = 2, volume = 1.19, far_volume = 0.9, echo = 1.5 }, -- real .308, outdoors
    barrhd = { close = 4, far = 2, volume = 2.2, far_volume = 1, echo = 1.3 }, -- heavy .30-06 bang with the tail of a real Barrett in an open field
    pumpx = { close = 4, far = 2, volume = 2.05, far_volume = 0.7 }, 
    saigx = { close = 4, far = 2, volume = 1.97, far_volume = 0.7 }, 
    dblx = { close = 4, far = 2, volume = 2.1, far_volume = 0.7 }, 
}
-- Which gun uses which set.
local GUN_SET = {
    [0x5875B5DC] = "glockhd", -- Glock 17
    [0x58A6DAA2] = "glockhd", -- Glock 18
    [0x5DD5E66D] = "akx", 
    [0x01B42DD9] = "drx", -- AK Draco
    [0x5694B416] = "p22x", -- Ruger 10/22
    [0xA0F6D6A7] = "p380x", -- Taurus TCP .380
    [0x63701876] = "coltx", -- Colt M1911
    [0x362C337E] = "glockhd", -- Beretta M9
    [0xB46F4EFE] = "glockhd", -- Beretta 93R
    [0x9FCAD864] = "glockhd", -- SIG Sauer P320
    [0xB0942FB7] = "revx", -- S&W Model 10 .38
    [0x40C2BFB8] = "revx", -- Ruger LCR
    [0x29EB8AE0] = "deagx", 
    [0x63900E61] = "magx", -- Colt Python .357
    [0x796A1F2A] = "magx", -- S&W Model 29
    [0xA96D4140] = "magx", -- Taurus Raging Bull
    [0x5EA6E528] = "smgx", -- CZ Scorpion EVO 3
    [0x3B209582] = "smgx", -- KRISS Vector
    [0x42A2194A] = "smgx", -- SIG Sauer MPX
    [0x9B877501] = "smgx", -- H&K MP5
    [0xEDDA1BF8] = "smgx", -- H&K MP5K
    [0x241C85A2] = "smgx", -- Ruger MP9
    [0x817F229B] = "smgx", -- TEC-9
    [0xE685E32F] = "smgx", -- S&W M&P FPC
    [0x78F78BAD] = "p90x", -- FN P90
    [0x298D4E30] = "m4x", -- Colt M4A1
    [0x1CDD313E] = "m4x", -- Springfield Hellion
    [0xB371B958] = "m4x", -- H&K G36C
    [0x77080F3E] = "m4x", -- Ruger Mini-14
    [0xD1882243] = "m4x", -- FN M249
    [0xD20C3144] = "br7x", -- FN FAL
    [0xACBF3E81] = "br7x", -- Springfield M1A
    [0xCF339C0D] = "sn308", -- Springfield M21
    [0xF2FB85F4] = "br7x", -- M60E6
    [1] = "br7x", -- not a real number: guns on vehicles and sentry guns
    [0x13A8DC79] = "sn308", -- Remington 700
    [0x3DB03763] = "sn308", -- Winchester Model 70
    [0xC4E9D4ED] = "sn308", -- Winchester XPR
    [0xF6F083A9] = "barrhd", -- Barrett M82
    [0x2F824957] = "barrhd", -- Barrett MRAD
    [0x73C0E6BD] = "pumpx", -- Remington TAC-14
    [0xF238661C] = "pumpx", -- Remington 870
    [0x2E40179C] = "saigx", -- Beretta 1301
    [0xA4C51AAE] = "saigx", -- Beretta A400
    [0x218CBD7D] = "saigx", -- Benelli M4 Short
    [0x8A47693C] = "saigx", -- SPAS-12
    [0x62315124] = "saigx", 
    [0x6EE185AC] = "dblx", -- Browning Citori
    [0xDD26FA33] = "dblx", -- Browning Citori Sawed-Off
    [0x3A7F4DE1] = "dblx", -- Winchester Model 21
    [0xF6A49C8C] = "dblx", -- Winchester 21 Sawed-Off
}

-- The alternate sounds. base: the old set with the same echo, silencer and rhythm.
local ALT_SETS = {
    rgarv = { close = 8, far = 2, volume = 2.01, far_volume = 0.6, echo = 1, base = "m4x", long = 3.35, short = 0.47, away = 6 },
    rgburstc = { close = 6, far = 2, volume = 2.11, far_volume = 0.56, echo = 1.3, base = "glockhd", long = 3.05, short = 0.35 },
    rgakv = { close = 8, far = 2, volume = 1.91, far_volume = 0.65, echo = 1, base = "akx", long = 3.35, short = 0.47, away = 6 },
    rgglockc = { close = 8, far = 2, volume = 2.01, far_volume = 0.55, echo = 1.3, base = "glockhd", long = 3.05, short = 0.45 },
    rgmninec = { close = 8, far = 2, volume = 1.96, far_volume = 0.48, echo = 1.3, base = "glockhd", long = 3.05, short = 0.45 },
    rgpsigc = { close = 5, far = 2, volume = 1.88, far_volume = 0.51, echo = 1.3, base = "glockhd", long = 3.05, short = 0.45 },
    rgcoltc = { close = 5, far = 2, volume = 1.91, far_volume = 0.46, echo = 1.6, base = "coltx", long = 3.05, short = 0.5 },
    rgmagc = { close = 5, far = 2, volume = 1.84, far_volume = 0.5, echo = 0.9, base = "magx", long = 3.35, short = 0.65 },
    rgakuv = { close = 6, far = 2, volume = 2.02, far_volume = 0.62, echo = 0.9, base = "drx", long = 3.35, short = 0.47, away = 6 },
    rgfamasv = { close = 7, far = 2, volume = 2.11, far_volume = 0.54, echo = 1, base = "m4x", long = 3.35, short = 0.47, away = 6 },
    rggcv = { close = 5, far = 2, volume = 1.76, far_volume = 0.62, echo = 1, base = "m4x", long = 3.35, short = 0.47, away = 6 },
    rgmgvv = { close = 7, far = 2, volume = 1.57, far_volume = 0.62, echo = 1, base = "m4x", long = 3.35, short = 0.47, away = 6 },
    rgmgzc = { close = 9, far = 2, volume = 2.2, far_volume = 0.57, echo = 1.1, base = "br7x", long = 3.35, short = 0.5 },
    rgscarv = { close = 8, far = 2, volume = 1.99, far_volume = 0.61, echo = 1.1, base = "br7x", long = 3.35, short = 0.5, away = 6 },
    rgemrd = { close = 4, far = 2, volume = 1.98, far_volume = 0.56, echo = 1.1, base = "br7x", long = 5.55, short = 0.6, roll = 5.55 },
    rgczc = { close = 8, far = 2, volume = 1.66, far_volume = 0.53, echo = 0.8, base = "smgx", long = 3.05, short = 0.38 },
    rgmxc = { close = 8, far = 2, volume = 1.52, far_volume = 0.56, echo = 0.8, base = "smgx", long = 3.05, short = 0.38 },
    rgumpc = { close = 6, far = 2, volume = 1.36, far_volume = 0.58, echo = 0.8, base = "smgx", long = 3.05, short = 0.38 },
    rgjsc = { close = 9, far = 2, volume = 1.95, far_volume = 0.56, echo = 1, base = "p90x", long = 3.05, short = 0.35 },
    rgmcsc = { close = 4, far = 2, volume = 1.99, far_volume = 0.54, echo = 1, base = "pumpx", long = 3.35, short = 0.95 },
    rgspasc = { close = 4, far = 2, volume = 1.95, far_volume = 0.49, echo = 1, base = "saigx", long = 3.35, short = 0.95 },
    rgsaigac = { close = 5, far = 2, volume = 1.78, far_volume = 0.63, echo = 1, base = "saigx", long = 3.35, short = 0.85 },
    rgbenellic = { close = 6, far = 2, volume = 1.88, far_volume = 0.56, echo = 1, base = "saigx", long = 3.35, short = 0.85 },
    rgremd = { close = 5, far = 2, volume = 2.03, far_volume = 0.48, echo = 1.5, base = "sn308", long = 6.05, short = 1.25, roll = 6.05 },
    rgcsd = { close = 4, far = 2, volume = 1.91, far_volume = 0.54, echo = 1.5, base = "sn308", long = 6.05, short = 1.25, roll = 6.05 },
    rgbard = { close = 3, far = 2, volume = 1.96, far_volume = 0.92, echo = 1.3, base = "barrhd", long = 6.65, short = 1.45, roll = 6.65 },
    rgzwaarc = { close = 9, far = 2, volume = 1.2, far_volume = 0.5, echo = 0.6, base = "br7x", long = 3.35, short = 0.5 },
    rgsnele = { close = 8, far = 2, volume = 1.15, others = 2.07, far_volume = 0.71, echo = 0.6, base = "br7x", long = 6.25, short = 0.65, roll = 6.25 },
    -- Launchers: the hollow gulp of the tube, on top of the game's own sound. keep: do not mute the game's.
    rgraket = { close = 4, far = 2, volume = 1.75, far_volume = 0.8, echo = 1, base = "saigx", long = 3.35, short = 1.25, keep = true },
    rggran = { close = 4, far = 2, volume = 1.45, far_volume = 0.7, echo = 1, base = "saigx", long = 2.65, short = 1.25, keep = true },
}
local ALT_GUNS = {
    [0x1FEF3CBD] = "rgraket", -- M72 LAW
    [0x7115D13A] = "rggran", -- Milkor MGL
    [0x9A605B86] = "rggran", -- M79
    [0x5875B5DC] = "rgglockc",
    [0x58A6DAA2] = "rgglockc",
    [0x5DD5E66D] = "rgakv",
    [0x01B42DD9] = "rgakuv",
    [0xA0F6D6A7] = "rgpsigc",
    [0x63701876] = "rgcoltc",
    [0x362C337E] = "rgmninec",
    [0xB46F4EFE] = "rgburstc",
    [0x9FCAD864] = "rgpsigc",
    [0xB0942FB7] = "rgmagc",
    [0x40C2BFB8] = "rgmagc",
    [0x29EB8AE0] = "rgmagc",
    [0x63900E61] = "rgmagc",
    [0x796A1F2A] = "rgmagc",
    [0xA96D4140] = "rgmagc",
    [0x5EA6E528] = "rgczc",
    [0x42A2194A] = "rgczc",
    [0x3B209582] = "rgumpc",
    [0x9B877501] = "rgmxc",
    [0xEDDA1BF8] = "rgmxc",
    [0x241C85A2] = "rgmxc",
    [0x817F229B] = "rgmxc",
    [0xE685E32F] = "rgmxc",
    [0x78F78BAD] = "rgjsc",
    [0x298D4E30] = "rgarv",
    [0x77080F3E] = "rgarv",
    [0x1CDD313E] = "rgfamasv",
    [0xB371B958] = "rggcv",
    [0xD1882243] = "rgmgvv",
    [0xD20C3144] = "rgscarv",
    [0xACBF3E81] = "rgemrd",
    [0xCF339C0D] = "rgemrd",
    [0xF2FB85F4] = "rgmgzc",
    [0x00000001] = "rgzwaarc",
    [0x00000002] = "rgsnele",
    [0x13A8DC79] = "rgremd",
    [0x3DB03763] = "rgcsd",
    [0xC4E9D4ED] = "rgcsd",
    [0xF6F083A9] = "rgbard",
    [0x2F824957] = "rgbard",
    [0x73C0E6BD] = "rgmcsc",
    [0xF238661C] = "rgmcsc",
    [0x2E40179C] = "rgbenellic",
    [0xA4C51AAE] = "rgbenellic",
    [0x218CBD7D] = "rgbenellic",
    [0x8A47693C] = "rgspasc",
    [0x62315124] = "rgsaigac",
    [0x6EE185AC] = "rgspasc",
    [0xDD26FA33] = "rgspasc",
    [0x3A7F4DE1] = "rgspasc",
    [0xF6A49C8C] = "rgspasc",
}
if ALT_SOUNDS then
    for name, set in pairs(ALT_SETS) do
        SETS[name] = set
    end
    for code, name in pairs(ALT_GUNS) do
        GUN_SET[code] = name
    end
end
-- Gives the alternate sounds the same extras as the set they replace.
local function inherit(list)
    for name, set in pairs(SETS) do
        if set.base ~= nil and list[name] == nil then
            list[name] = list[set.base]
        end
    end
end

-- Echo for every gun, also those that keep the game's own shot.
local ECHO_PREFIX = { city = "city_", inside = "in_", open = "open_" }
local ECHO_SHORT = { city = "cityq_", inside = "in_", open = "openq_" }
local ECHO_SET = {}
for _, code in ipairs({ 0x63701876, 0x29EB8AE0, 0x362C337E, 0xB46F4EFE, 0x5875B5DC, 0x58A6DAA2, 0x9FCAD864, 0xA0F6D6A7, 0x63900E61, 0xB0942FB7, 0x796A1F2A, 0xA96D4140, 0x40C2BFB8, 0x78F78BAD, 0x5EA6E528, 0x3B209582, 0x42A2194A, 0x9B877501, 0xEDDA1BF8, 0x241C85A2, 0x817F229B, 0xE685E32F, 0x5694B416 }) do
    ECHO_SET[code] = "pistol"
end
for _, code in ipairs({ 0xD20C3144, 0x298D4E30, 0x1CDD313E, 0x01B42DD9, 0x5DD5E66D, 0xB371B958, 0xACBF3E81, 0xCF339C0D, 0x77080F3E, 0x73C0E6BD, 0xF238661C, 0x2E40179C, 0xA4C51AAE, 0x218CBD7D, 0x8A47693C, 0x62315124, 0x6EE185AC, 0xDD26FA33, 0x3A7F4DE1, 0xF6A49C8C, 0xF6F083A9, 0x2F824957, 0x13A8DC79, 0x3DB03763, 0xC4E9D4ED, 0xD1882243, 0xF2FB85F4 }) do
    ECHO_SET[code] = "rifle"
end
-- Snipers get their own longer echo: Remington 700, Model 70, XPR, both Barretts and the M21.
for _, code in ipairs({ 0x13A8DC79, 0x3DB03763, 0xC4E9D4ED, 0xF6F083A9, 0x2F824957, 0xCF339C0D }) do
    ECHO_SET[code] = "sniper"
end

local call = vise.native.call
local clock = 0
local said = {}

local function log(text)
    vise.log("[Real Guns sound] " .. text)
end

local function once(key, text)
    if not said[key] then
        said[key] = true
        log(text)
    end
end

local function try(name, sig, ...)
    local ok, a, b, c = pcall(call, name, sig, ...)
    if not ok then
        once(name, name .. " failed: " .. tostring(a))
        return nil
    end
    return a, b, c
end

local function valid(h)
    return h ~= nil and vise.native.handle_valid(h)
end

local function coords(h)
    local x, y, z = try("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true)
    if type(x) ~= "number" then
        return nil
    end
    return x, y, z
end

local function weapon_of(ped)
    local out = buffer.create(16)
    if try("WEAPON::GET_CURRENT_PED_WEAPON", "h,buf,i32,b->b", ped, out, 0, false) ~= true then
        return 0
    end
    return buffer.readu32(out, 0)
end

local function clip_of(ped)
    local guid, loaded = buffer.create(16), buffer.create(16)
    if try("WEAPON::_GET_CURRENT_PED_WEAPON_GUID", "h,buf->b", ped, guid) ~= true then
        return nil
    end
    if try("WEAPON::GET_AMMO_IN_CLIP_BY_INVENTORY_UID", "h,buf,buf->b", ped, loaded, guid) ~= true then
        return nil
    end
    return buffer.readi32(loaded, 0)
end

-- Where the player hears from: the camera.
local ear_x, ear_y, ear_z = 0, 0, 0
local function listen()
    local x, y, z = try("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
    local _, _, heading = try("CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
    if type(x) ~= "number" or type(heading) ~= "number" then
        return false
    end
    ear_x, ear_y, ear_z = x, y, z
    if math.abs(heading) > 7 then
        heading = math.rad(heading)
    end
    pcall(vise.audio.listener, x, y, z, heading)
    return true
end

local last_pick = {}
local function pick(name, count)
    local n = math.random(1, count)
    if count > 1 and n == last_pick[name] then
        n = n % count + 1 -- never the same recording twice in a row
    end
    last_pick[name] = n
    return FOLDER .. name .. n .. ".wav"
end

-- The game plays 32 sounds at once, shared by all mods. When it gets full, the least important one stops.
-- Importance: 5 own shots and explosions, 4 bullets past you, 3 shots of others, 2 own echo and far shots, 1 echo of others.
local MAX_SOUNDS, MAX_OTHER_ECHOES = 29, 6
local active, stopped, refused = {}, 0, 0

-- How long each sound holds its place, in seconds.
local SECONDS = {
    drx_close = 1.35,
    drx_quick = 0.43,
    drx_far = 1.35,
    drx_dist = 0.75,
    city_ver = 2.65,
    cityq_ver = 1.15,
    in_ver = 0.75,
    open_ver = 2.65,
    openq_ver = 1.15,
    city_outk = 2.05,
    cityq_outk = 1.05,
    in_outk = 0.75,
    open_outk = 2.05,
    openq_outk = 1.05,
    city_outd = 3.95,
    cityq_outd = 1.05,
    in_outd = 0.45,
    open_outd = 3.95,
    openq_outd = 1.05,
    city_outs = 4.05,
    cityq_outs = 1.35,
    in_outs = 0.45,
    open_outs = 4.05,
    openq_outs = 1.35,
    city_outr = 2.45,
    cityq_outr = 1.35,
    in_outr = 0.75,
    open_outr = 2.45,
    openq_outr = 1.35,
    city_outp = 2.45,
    cityq_outp = 1.35,
    in_outp = 0.65,
    open_outp = 2.45,
    openq_outp = 1.35,
    blast_calm = 4.25,
    blast_dicht = 3.85,
    blast_midden = 5.25,
    blast_weg = 6.55,
    blast_dive = 4.05,
    blast_awaye = 7.05,
    blast_remotee = 8.55,
    pumpx_close = 2.85,
    pumpx_quick = 0.95,
    akx_close = 1.65,
    akx_quick = 0.43,
    revx_close = 1.75,
    revx_quick = 0.55,
    p22x_close = 0.65,
    p22x_quick = 0.33,
    barrhd_close = 2.15,
    barrhd_quick = 1.45,
    smgx_close = 0.75,
    smgx_quick = 0.33,
    sn308_close = 1.75,
    sn308_quick = 1.35,
    coltx_close = 1.25,
    coltx_quick = 0.47,
    p90x_close = 0.65,
    p90x_quick = 0.33,
    deagx_close = 1.55,
    deagx_quick = 0.6,
    dblx_close = 2.85,
    dblx_quick = 0.95,
    p380x_close = 1.35,
    p380x_quick = 0.43,
    glockhd_close = 1.35,
    glockhd_quick = 0.43,
    saigx_close = 2.85,
    saigx_quick = 0.95,
    magx_close = 2.15,
    magx_quick = 0.65,
    m4x_close = 1.47,
    m4x_quick = 0.44,
    br7x_close = 1.75,
    br7x_quick = 0.55,
    glockhd_far = 1.35,
    glockhd_dist = 0.75,
    magx_far = 2.15,
    magx_dist = 0.75,
    deagx_far = 1.55,
    deagx_dist = 0.75,
    blast_water = 4.65,
    blast_full = 7.35,
    sil_close = 0.23,
    demp_close = 0.75,
    demak_close = 0.95,
    dems_close = 1.35,
    demp_lang = 2.25,
    demak_lang = 2.25,
    dems_lang = 2.25,
    dem_rol = 2.25,
    demp_binnen = 1.15,
    demak_binnen = 1.15,
    dems_binnen = 1.15,
    demb_rol = 1.15,
    p90x_dist = 0.7,
    p90x_far = 2.25,
    blast_near = 2.75,
    blast_deep = 8.05,
    akx_dist = 0.75,
    akx_far = 1.65,
    br7x_dist = 0.75,
    br7x_far = 1.75,
    barrhd_dist = 0.75,
    barrhd_far = 2.15,
    blast_close = 5.55,
    blast_far = 8.55,
    blast_mid = 6.55,
    sn308_dist = 0.75,
    sn308_far = 1.75,
    city_pistol = 1.35,
    city_rifle = 1.55,
    city_sniper = 2.15,
    cityq_pistol = 1.35,
    cityq_rifle = 1.35,
    cityq_sniper = 1.35,
    dblx_dist = 0.75,
    dblx_far = 2.85,
    in_pistol = 0.65,
    in_rifle = 0.75,
    in_sniper = 0.45,
    m4x_dist = 0.75,
    m4x_far = 1.45,
    open_pistol = 2.45,
    open_rifle = 2.45,
    open_sniper = 4.05,
    openq_pistol = 1.35,
    openq_rifle = 1.35,
    openq_sniper = 1.35,
    p22x_dist = 0.7,
    p22x_far = 2.25,
    p380x_dist = 0.75,
    p380x_far = 1.35,
    coltx_dist = 0.75,
    coltx_far = 1.25,
    zoef = 0.37,
    m4y_close = 1.45,
    m4y_quick = 0.7,
    pumpx_dist = 0.75,
    pumpx_far = 2.85,
    revx_dist = 0.75,
    revx_far = 1.75,
    saigx_dist = 0.75,
    saigx_far = 2.85,
    smgx_dist = 0.7,
    smgx_far = 2.25,
}

for name, set in pairs(SETS) do
    if set.long ~= nil then
        SECONDS[name .. "_close"], SECONDS[name .. "_quick"] = set.long, set.short
    end
    SECONDS[name .. "_rol"], SECONDS[name .. "_hal"] = 3.35, 2.1
    SECONDS[name .. "_in"], SECONDS[name .. "_inq"], SECONDS[name .. "_inr"] = 1.55, set.short, 1.35 -- indoors, a big hall
    SECONDS[name .. "_md"], SECONDS[name .. "_mdq"], SECONDS[name .. "_mdr"] = 1.1, set.short, 0.9 -- a normal room
    SECONDS[name .. "_kl"], SECONDS[name .. "_klq"] = 0.8, set.short -- a small room
    SECONDS[name .. "_sb"], SECONDS[name .. "_sbq"], SECONDS[name .. "_sbr"] = 1.35, 0.35, 1.15 -- with a silencer, outside
    SECONDS[name .. "_si"], SECONDS[name .. "_siq"], SECONDS[name .. "_sir"] = 0.95, 0.35, 0.75 -- with a silencer, indoors
    SECONDS[name .. "_af"], SECONDS[name .. "_afq"] = 1.65, set.short -- under a roof with an open side
    SECONDS[name .. "_df"], SECONDS[name .. "_dfq"] = 1.85, (set.short or 0.5) + 0.25 -- behind a wall
    SECONDS[name .. "_dh"], SECONDS[name .. "_dhq"] = 1.85, (set.short or 0.5) + 0.25 -- behind a wall, but with an opening close by
    SECONDS[name .. "_mc"], SECONDS[name .. "_mcq"] = 2.65, 0.95
    SECONDS[name .. "_vd"], SECONDS[name .. "_vdq"] = 3.65, 0.95
    SECONDS[name .. "_vs"], SECONDS[name .. "_vsq"] = 3.65, 0.95
    if set.away ~= nil then
        SECONDS[name .. "_vsq"], SECONDS[name .. "_vdq"] = 0.45, 0.45
    end
    if set.roll ~= nil then -- snipers roll on much longer
        SECONDS[name .. "_rol"], SECONDS[name .. "_mc"], SECONDS[name .. "_vs"], SECONDS[name .. "_vd"] = set.roll, set.roll, set.roll, set.roll
    end
    SECONDS[name .. "_voor"] = SECONDS[name .. "_close"]
    SECONDS[name .. "_voorq"] = SECONDS[name .. "_quick"]
end
for _, kind in ipairs({ "_mcq", "_vsq", "_vdq" }) do
    SECONDS["rgsnele" .. kind] = 0.65
end
SECONDS.blast_klapdicht, SECONDS.blast_klapmidden, SECONDS.blast_klapweg = 3.85, 5.25, 6.55
local function seconds_of(file)
    return SECONDS[file:match("([%w_]-)%d+%.wav$") or ""] or 2.5
end

-- In a busy fight shots and echoes are shorter, so that all of them fit.
local BUSY_OTHERS, BUSY_OWN = 8, 14
local fight = { most = 0, played = 0, echoes = 0, shots = 0, refused = 0 }

local function clean_up()
    for i = #active, 1, -1 do
        if clock >= active[i].ends then
            table.remove(active, i)
        end
    end
    if #active == 0 and fight.most > 0 then
        if fight.most >= 10 then
            log(string.format("fight over: %d sounds, at most %d at once, cut short: %d echoes that could still be heard and %d other sounds, not played: %d",
                fight.played, fight.most, fight.echoes, fight.shots, fight.refused))
        end
        fight = { most = 0, played = 0, echoes = 0, shots = 0, refused = 0 }
    end
end

local function busy(limit)
    return #active >= limit
end
-- How loud a sound still is by now: a bang is soft again at once, an echo dies slowly.
local function level(v)
    local part = math.clamp((clock - v.start) / v.length, 0, 1)
    local down = if v.length > 1.5 then 25 * part else 10 * math.min(1, part * 4) + 30 * part
    return v.volume * 10 ^ (-down / 20)
end
-- The softest sound makes room, and an echo that can still be heard only when nothing else is left.
local function make_room()
    local worst, softest = nil, math.huge
    for i, v in ipairs(active) do
        local l = level(v) * (if v.length > 1.5 then 4 else 1)
        if l < softest then
            worst, softest = i, l
        end
    end
    if worst == nil then
        return false
    end
    pcall(vise.audio.stop, active[worst].id)
    if active[worst].length > 1.5 and level(active[worst]) > 0.1 * active[worst].volume then
        fight.echoes = fight.echoes + 1
    else
        fight.shots = fight.shots + 1
    end
    table.remove(active, worst)
    stopped = stopped + 1
    if stopped == 1 or stopped % 100 == 0 then
        log(string.format("busy: %d old sounds stopped for new ones", stopped))
    end
    return true
end

local last_played = "nothing"
local told = {} -- shots written down per gun
local menu = { volume = 100 } -- the menu in the game: loudness of all our sounds in percent, 100 is normal
-- What comes back from the walls is kept apart: it never counts as a busy fight and always gives way to a real sound.
menu.returns = {}
-- While someone talks in a mission the guns are softer, so that you can hear it. menu.quiet goes from 1 to TALK and back.
menu.TALK = 0.3
menu.MISSION, menu.on_mission = 1.3, false -- how much louder guns are in a mission, over the music and the voices
menu.TALK_ON = 0.6 -- seconds: between two sentences the guns stay soft
menu.duck, menu.quiet, menu.listen_next, menu.talking, menu.scene = true, 1, 0, false, false
menu.phones, menu.worn, menu.phones_next = true, false, 0
menu.under, menu.UNDER = false, 0.8 -- is the camera under water, and how loud guns are then

-- With headphones on, the game makes the world around you dull. Our sounds are not part of that, so they have a dull copy.
function menu.heard(file, dull)
    if not dull then
        return file
    end
    local name = file:match("([%w_]+)%.wav$")
    return if name ~= nil then (if menu.under then "real_guns_water/" else "real_guns_headset/") .. name .. ".opus" else file
end
function menu.hush(most)
    while #menu.returns > most do
        pcall(vise.audio.stop, table.remove(menu.returns, 1).id)
    end
    if most == 0 then
        menu.bounces = {}
    end
end
-- Your own shot: as far away as it was, but straight in front of the camera.
function menu.centre(x, y, z)
    local dx, dy = x - ear_x, y - ear_y
    local d = math.sqrt(dx * dx + dy * dy)
    if d > 25 or menu.scene then
        return x, y, z
    end
    local _, _, facing = try("CAMERA::GET_FINAL_RENDERED_CAM_ROT", "i32->v3", 2)
    if type(facing) ~= "number" then
        return x, y, z
    end
    if math.abs(facing) > 7 then
        facing = math.rad(facing)
    end
    local fx, fy = -math.sin(facing), math.cos(facing)
    if d > 1 then
        once("middle", string.format("your own shot to the middle: it was %.0f degrees to the side at %.1f m", math.deg(math.atan2(dx * fy - dy * fx, dx * fx + dy * fy)), d))
    end
    d = math.max(d, 1)
    return ear_x + fx * d, ear_y + fy * d, z
end
local function play(file, x, y, z, volume, near, far, importance)
    menu.fresh = nil -- the sound that this call started
    volume = volume * menu.volume / 100 * (if file:find("blast_", 1, true) then math.min(1, menu.quiet) else menu.quiet)
    if volume < 0.02 or (menu.under and importance <= 4 and file:sub(-5) == ".opus") then
        return -- under water there is no echo of the city: the ring is in the sound itself
    end
    if menu.middle then
        local fine, cx, cy, cz = pcall(menu.centre, x, y, z)
        if fine then
            x, y, z = cx, cy, cz
        else
            once("centre", "to the middle: " .. tostring(cx))
        end
    end
    local echoes_of_others = 0
    for i = #active, 1, -1 do
        if clock >= active[i].ends then
            table.remove(active, i)
        elseif active[i].importance == 1 then
            echoes_of_others = echoes_of_others + 1
        end
    end
    if importance == 1 and echoes_of_others >= (if #active >= BUSY_OTHERS then 3 else MAX_OTHER_ECHOES) then
        return
    end
    menu.hush(math.max(0, MAX_SOUNDS - 1 - #active))
    if #active >= MAX_SOUNDS and not make_room() then
        fight.refused = fight.refused + 1
        return
    end
    if importance == 3 then
        menu.fought = clock -- others are shooting
    end
    local options = { volume = math.min(4, volume), near = near, far = far }
    local dull = (menu.worn or menu.under) and file:find("blast_dive", 1, true) == nil
    if menu.under and dull then
        options.volume = options.volume * menu.UNDER
    end
    local sound = menu.heard(file, dull)
    local ok, id = pcall(vise.audio.play_at, sound, x, y, z, options)
    if not ok and dull then
        once("headphones", "headphones: " .. sound .. " not played (" .. tostring(id) .. "), normal sound instead")
        dull, sound = false, file
        ok, id = pcall(vise.audio.play_at, sound, x, y, z, options)
    end
    if ok and id == nil and #menu.returns > 0 then
        menu.hush(0)
        ok, id = pcall(vise.audio.play_at, sound, x, y, z, options)
    end
    if ok and id == nil and make_room() then
        ok, id = pcall(vise.audio.play_at, sound, x, y, z, options)
    end
    if not ok or id == nil then
        refused = refused + 1
        fight.refused = fight.refused + 1
        if refused <= 3 or refused % 50 == 0 then
            log(string.format("not played %d: %s (%s), %d of ours active", refused, file, tostring(id), #active))
        end
        return
    end
    last_played = file
    active[#active + 1] = { id = id, ends = clock + seconds_of(file), importance = importance,
        start = clock, length = seconds_of(file), volume = options.volume,
        file = file, dull = dull, x = x, y = y, z = z, near = near, far = far }
    menu.fresh = active[#active]
    fight.played = fight.played + 1
    fight.most = math.max(fight.most, #active)
end
-- These two sounded like a room with the dense city echo: separate echoes from further away.
local OWN_ECHO = { glockhd = "ver", p380x = "ver", p22x = "ver", coltx = "ver", deagx = "ver", smgx = "ver", p90x = "ver", pumpx = "ver", saigx = "ver", dblx = "ver", magx = "ver", revx = "ver", akx = "ver", drx = "ver", m4x = "ver", br7x = "ver", sn308 = "ver", barrhd = "outd" }
inherit(OWN_ECHO)
for code, name in pairs(GUN_SET) do
    if OWN_ECHO[name] ~= nil then
        ECHO_SET[code] = OWN_ECHO[name]
    end
end

-- What is around the player: one short ray at a time, twelve around and one up.
local place = "open"
local RAYS, REACH = 12, 60
local walls, roof, ray, ray_next = {}, false, 0, 0

-- glass: windows and glass doors count as a wall too.
local function hits(x, y, z, x2, y2, z2, me, glass)
    local t = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", x, y, z, x2, y2, z2, if glass then 17 else 1, me, if glass then 4 else 7)
    if type(t) ~= "number" or t == 0 then
        return false
    end
    local hit, at, normal, entity = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
    local result = try("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", t, hit, at, normal, entity, false)
    return result == 2 and buffer.readu8(hit, 0) ~= 0
end

-- How far the wall is in one direction, in metres, or false when there is none within 15 metres.
-- The second number is surely still in front of that wall.
function menu.wall(x, y, z, dx, dy, me)
    if not hits(x, y, z, x + dx * 15, y + dy * 15, z + 0.3, me, true) then
        return false, 15
    end
    local low, high = 0, 15
    for _ = 1, 5 do
        local half = (low + high) / 2
        if hits(x, y, z, x + dx * half, y + dy * half, z + 0.3 * half / 15, me, true) then
            high = half
        else
            low = half
        end
    end
    return (low + high) / 2, low
end

-- Is there a roof all the way in this direction? Open sky on the way means a terrace, a street or a parking deck.
function menu.covered(x, y, z, dx, dy, reach, me)
    for _, part in ipairs({ 0.35, 0.65, 0.93 }) do
        local far = reach * part
        if far > 2 and not hits(x + dx * far, y + dy * far, z, x + dx * far, y + dy * far, z + 12, me) then
            return false
        end
    end
    return true
end

-- How big the room is: the width from wall to wall in six directions, and the height.
function menu.measure(x, y, z, me)
    local widths = {}
    for i = 1, RAYS / 2 do
        local one, two = menu.near[i] or nil, menu.near[i + RAYS / 2] or nil
        if one ~= nil or two ~= nil then -- an open side: as far as the other side
            widths[#widths + 1] = (one or two) + (two or one)
        end
    end
    if #widths == 0 then
        return
    end
    table.sort(widths)
    local width = widths[math.ceil(#widths / 2)]
    local tall = if hits(x, y, z, x, y, z + 7, me) then 0 else 1
    -- One step aside gives another width. So the average of about a second counts, and the size only changes when it is clearly different.
    local new = menu.size == nil or menu.width == nil or clock - (menu.measured or -9) > 2
    menu.measured = clock
    if new then
        menu.width, menu.tall = width, tall
    else
        menu.width += (width - menu.width) * 0.2
        menu.tall += (tall - menu.tall) * 0.2
    end
    local was = if new then nil else menu.size
    local small = if was == nil then 9 elseif was == "_kl" then 12 else 7
    local big = if was == nil then 18 elseif was == "_in" then 14 else 22
    local high = menu.tall > (if was == "_in" then 0.3 else 0.7)
    local size = if menu.width <= small and not high then "_kl" elseif menu.width <= big and not (high and menu.width > small) then "_md" else "_in"
    if new or size ~= was then
        log(string.format("room: %s (about %.0f m wide, %d directions, %s ceiling)", if size == "_kl" then "small" elseif size == "_md" then "normal" else "big",
            menu.width, #widths, if high then "high" else "normal"))
    end
    menu.size = size
end

-- In a doorway there is sometimes nothing right above you: look one metre to each side as well.
function menu.roof_around(x, y, z, me)
    local around = 0
    for _, side in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        if hits(x + side[1], y + side[2], z, x + side[1], y + side[2], z + 12, me) then
            around = around + 1
        end
    end
    return around >= 2
end

-- Is this shooter inside a building? A roof, and walls on most sides. Kept for one second.
function menu.indoors(ped, x, y, z, d, skip)
    menu.shooters = menu.shooters or {}
    local known = menu.shooters[ped]
    if known ~= nil and clock - known.at < 1 then
        return known.inside
    end
    z = z + 0.8
    skip = skip or ped -- what the rays go through
    local under, sides = hits(x, y, z, x, y, z + 12, skip) or menu.roof_around(x, y, z, skip), 0
    if under then
        for i = 1, 6 do
            local a = i / 6 * 2 * math.pi
            local _, free = menu.wall(x, y, z, math.cos(a), math.sin(a), skip)
            if menu.covered(x, y, z, math.cos(a), math.sin(a), free, skip) then
                sides = sides + 1
            end
        end
    end
    local inside = if under and sides >= 5 then "inside" elseif under and sides >= 2 then "cover" else false
    if known == nil then
        menu.looked = (menu.looked or 0) + 1
        if menu.looked % 60 == 0 then
            menu.shooters = {} -- forget old ones
        end
    end
    if (known == nil or known.inside ~= inside) and menu.looked <= 40 then
        log(string.format("shooter at %.0f m is %s (roof %s, %d of 6 sides closed), you: %s", d, if inside == "cover" then "under a roof" else inside or "outside", tostring(under), sides, menu.where or "outside"))
    end
    menu.shooters[ped] = { at = clock, inside = inside, sides = sides }
    return inside
end

-- Inside, under a roof with an open side ("cover"), or outside (nil). All directions at once when there is a new roof, after that four times a second.
function menu.look(me)
    local x, y, z = coords(me)
    if x == nil then
        return
    end
    z = z + 0.8
    menu.x, menu.y, menu.z, menu.me = x, y, z, me
    roof = hits(x, y, z, x, y, z + 12, me)
    if not roof and menu.where ~= nil then
        roof = menu.roof_around(x, y, z, me)
    end
    menu.no_roof = if roof then 0 else (menu.no_roof or 0) + 1
    local want, closed = nil, 0
    if roof then
        menu.spoke = menu.spoke or 0
        for _ = 1, if menu.near == nil then RAYS else 3 do
            menu.near = menu.near or {}
            menu.spoke = menu.spoke % RAYS + 1
            local a = menu.spoke / RAYS * 2 * math.pi
            local wall, free = menu.wall(x, y, z, math.cos(a), math.sin(a), me)
            menu.near[menu.spoke] = if menu.covered(x, y, z, math.cos(a), math.sin(a), free, me) then wall or 20 else false
        end
        -- Open sides next to each other: a door or window is narrow, a terrace is open over a whole side.
        local row, open_row = 0, 0
        for i = 1, RAYS * 2 do
            if menu.near[(i - 1) % RAYS + 1] then
                row = 0
                if i <= RAYS then
                    closed = closed + 1
                end
            else
                row = math.min(RAYS, row + 1)
                open_row = math.max(open_row, row)
            end
        end
        menu.open_row = open_row
        -- Once inside, an open door beside you does not make it a terrace.
        local still = menu.where == "inside"
        if open_row <= (if still then 3 else 2) and closed >= (if still then 7 else 9) then
            want = "inside"
        elseif closed >= (if menu.where == "cover" then 3 else 5) then
            want = "cover"
        end
    elseif menu.no_roof >= 3 then
        menu.near = nil
    end
    if want == menu.where then
        menu.doubt = 0
    else
        menu.doubt = (menu.doubt or 0) + 1
        -- From outside at once; the other way only when it is sure, for a doorway can look open for a moment.
        local sure = if want == "inside" then 2 else 3
        -- A building with open sides is a close call: walking past the openings it would go back and forth. So that takes longer, and going back in as well.
        local close_call = (menu.where == "inside" and want == "cover" and closed >= 6 and menu.open_row <= 5) or (menu.where == "cover" and want == "inside" and closed <= 10)
        if close_call and (want == "cover" or (menu.moved ~= nil and clock - menu.moved < 20)) then
            sure = 10
        end
        if menu.where == nil or menu.doubt >= sure then
            if want == "inside" then
                menu.measure(x, y, z, me)
            end
            if menu.where ~= nil and want ~= nil then
                menu.moved = clock
            end
            menu.where, menu.doubt = want, 0
            log(string.format("you are %s (%d of %d sides closed, roof %s)", if want == "cover" then "under a roof with an open side" else want or "outside", closed, RAYS, tostring(roof)))
            menu.settle()
        end
    end
    if menu.where == "inside" and want == "inside" and menu.spoke == RAYS then
        menu.measure(x, y, z, me)
    end
end

function menu.settle()
    local now = if menu.where == "inside" then "inside" else menu.outside or "open"
    if now ~= place then
        place = now
        log("place: " .. now)
    end
end

-- Is there a wall between you and this shooter, with one of you inside? "_df": a wall, dull. "_dh": something in between, but also an opening or only glass.
function menu.reach(x, y, z) -- metres from the player himself; the camera can hang far behind him
    if menu.x == nil then
        return 99
    end
    return math.sqrt((x - menu.x) ^ 2 + (y - menu.y) ^ 2 + (z + 0.8 - menu.z) ^ 2)
end
-- A film scene where the camera is not with the player in a building: then we do not know what is around the camera.
function menu.staged()
    if not menu.scene then
        return false
    end
    return menu.where ~= "inside" or menu.x == nil or math.sqrt((ear_x - menu.x) ^ 2 + (ear_y - menu.y) ^ 2 + (ear_z - menu.z) ^ 2) > 12
end
function menu.between(ped, x, y, z, d, his)
    local both = menu.where == "inside" and his == "inside"
    local reach = menu.reach(x, y, z)
    if reach <= 2.5 or (both and reach <= 5) then
        return nil -- right in front of you: a door or a gun between you is no wall
    end
    if menu.x == nil or (menu.where ~= "inside" and his ~= "inside") or (both and d <= 5) then
        return nil
    end
    menu.walls = menu.walls or {}
    local known = menu.walls[ped]
    if known ~= nil and clock - known.at < 0.4 then
        return known.kind
    end
    z = z + 0.8
    local kind = nil
    if hits(x, y, z, menu.x, menu.y, menu.z, ped, true) then
        local dx, dy, solid = (menu.x - x) / math.max(d, 1), (menu.y - y) / math.max(d, 1), 0
        for side = -1, 1 do
            if hits(x, y, z, menu.x - dy * side, menu.y + dx * side, menu.z, ped) then
                solid = solid + 1
            end
        end
        local opening = false
        if menu.where == "inside" then
            opening = (menu.open_row or 0) > 0
        elseif menu.shooters ~= nil and menu.shooters[ped] ~= nil then
            opening = menu.shooters[ped].sides < 6
        end
        if solid == 3 and not opening then
            kind = "_df"
        elseif solid == 3 or not both then
            kind = "_dh"
        end
    end
    if known == nil then
        menu.met = (menu.met or 0) + 1
        if menu.met % 60 == 0 then
            menu.walls = {} -- forget old ones
        end
    end
    if (known == nil or known.kind ~= kind) and menu.met <= 40 then
        log(string.format("shooter at %.0f m, %s: %s", d, his or "outside", if kind == "_df" then "a wall in between, dull" elseif kind == "_dh" then "half behind something, a bit dull" else "in sight, clear"))
    end
    menu.walls[ped] = { at = clock, kind = kind }
    return kind
end

-- Sound that bounces off the walls. Rays go out around the player and find the walls, and from each wall one more ray
-- goes on to the next wall. A shot then comes back from those walls, each time as late as the sound needs for that way.
-- Walls close by answer so quickly that it is one sound with the shot: that is already in the room recordings.
menu.wall_echo = true -- the menu can turn it off
menu.BOUNCE = { loud = 0.5, hall = 0.6, spokes = 24, reach = 60, shortest = 12, longest = 150, own = 3, queue = 10, own_busy = 16, others_busy = 8 }
menu.spots, menu.bounces, menu.bounce_spoke, menu.bounce_next, menu.armed = {}, {}, 0, 0, -99

-- How much of the sound a wall gives back, and whether it comes back dull. Everything that is not here is hard: concrete, stone, brick, metal.
menu.walls_of = {}
for kind, names in pairs({
    leaves = "VEG_BUSHES_DEAD VEG_BUSHES_DENSE VEG_BUSHES_FLOWERS VEG_BUSHES_SPARSE VEG_CROP_HUSK VEG_FLOWER_BED VEG_HAY VEG_HEDGE VEG_LEAVES VEG_LEAVES_DEAD VEG_LEAVES_PALM VEG_LEAVES_TROPICAL VEG_PINE_NEEDLES VEG_SAPLING VEG_TWIGS VEG_TREE_TRUNK VEG_TREE_TRUNK_BARK VEG_TREE_TRUNK_PALM METAL_CHAINLINK METAL_CHICKEN_WIRE METAL_RAILING METAL_GRATING WOOD_LATTICE PHYS_BARBED_WIRE",
    soft = "TERRAIN_DIRT_LOOSE TERRAIN_DIRT_COMPACT TERRAIN_MIXED_DIRT_GRASS TERRAIN_GRASS_SHORT TERRAIN_GRASS_LONG TERRAIN_GRASS_LUSH TERRAIN_GRASS_DEAD TERRAIN_MUD_HARD TERRAIN_MUD_SOFT TERRAIN_SAND_LOOSE TERRAIN_SAND_COMPACT TERRAIN_SOIL TERRAIN_MARSH INT_CLOTH INT_CURTAINS INT_BEDDING INT_FOAM INT_UPHOLSTERY OBJ_FABRIC_CLOTH OBJ_TARPAULIN",
    wood = "WOOD_BEAM_LARGE WOOD_BEAM_SMALL WOOD_CHIPBOARD WOOD_DECKING WOOD_FLOORBOARD WOOD_FLOORBOARD_DILAPIDATED WOOD_HOLLOW_GENERIC WOOD_PLYWOOD WOOD_PLYWOOD_LAMINATED WOOD_SOLID_GENERIC WOOD_PIER STRUCT_ROOFING_WOOD STRUCT_PLASTER_BOARD STRUCT_FIBREGLASS INT_LAMINATE INT_TILE_CEILING INT_PLASTIC",
    glass = "GLASS_CLEAR GLASS_OPAQUE GLASS_TEMPERED_CLEAR GLASS_TEMPERED_OPAQUE GLASS_BULLETPROOF_CLEAR GLASS_BULLETPROOF_OPAQUE GLASS_COVERED EMISSIVE_GLASS",
}) do
    for name in names:gmatch("%S+") do
        menu.walls_of[vise.joaat(name)] = kind
    end
end
menu.GIVES = { leaves = 0, soft = 0.45, wood = 0.7, glass = 0.9, hard = 1 }

-- One ray that tells it all: how far the wall is, how it stands and what it is made of.
-- Gives nil when there is no wall, and false when the game does not answer the way we know: then the other way is used.
menu.cells = { buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16) }
function menu.exact(x, y, z, dx, dy, dz, reach, me)
    local t = try("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", x, y, z, x + dx * reach, y + dy * reach, z + dz * reach, 1, me, 7)
    if type(t) ~= "number" or t == 0 then
        return nil
    end
    local hit, at, normal, made, entity = table.unpack(menu.cells)
    buffer.writeu32(hit, 0, 0)
    buffer.writeu32(made, 0, 0)
    local result = try("SHAPETEST::GET_SHAPE_TEST_RESULT_INCLUDING_MATERIAL", "i32,buf,buf,buf,buf,buf->u32", t, hit, at, normal, made, entity)
    if result == nil then
        return false
    end
    if result ~= 2 or buffer.readu8(hit, 0) == 0 then
        return nil
    end
    local hx, hy, hz = buffer.readf32(at, 0) - x, buffer.readf32(at, 4) - y, buffer.readf32(at, 8) - z
    local d = hx * dx + hy * dy + hz * dz
    local off = math.abs(hx - dx * d) + math.abs(hy - dy * d) + math.abs(hz - dz * d)
    if not (d >= -0.1 and d <= reach + 1 and off < 1) then -- that point is not on our ray (also when it is not a number)
        return false
    end
    return math.max(0, d), buffer.readf32(normal, 0), buffer.readf32(normal, 4), menu.walls_of[buffer.readu32(made, 0)] or "hard"
end

-- The first wall that gives sound back: leaves and fences let it through.
function menu.find_wall(x, y, z, dx, dy, reach, me)
    if not menu.rough then
        local d, nx, ny, kind = menu.exact(x, y, z, dx, dy, 0, reach, me)
        if kind == "leaves" and reach - d > 2 then
            local gone = d + 0.6
            d, nx, ny, kind = menu.exact(x + dx * gone, y + dy * gone, z, dx, dy, 0, reach - gone, me)
            if d then
                d += gone
            end
        end
        if d ~= false then
            if d == nil or menu.GIVES[kind] == 0 then
                return nil
            end
            local long = math.sqrt(nx * nx + ny * ny)
            if not (long > 0.3 and long < 1.1) then -- a floor or a ramp, not a wall
                return nil
            end
            return d, nx / long, ny / long, kind
        end
        menu.odd = (menu.odd or 0) + 1
        if menu.odd < 3 then
            return nil
        end
        menu.rough = true
        log("wall echo: no exact walls here, feeling for them instead")
    end
    -- Without the exact answer: halve the way until the wall is found.
    if not hits(x, y, z, x + dx * reach, y + dy * reach, z, me) then
        return nil
    end
    local low, high = 0, reach
    for _ = 1, 6 do
        local half = (low + high) / 2
        if hits(x, y, z, x + dx * half, y + dy * half, z, me) then
            high = half
        else
            low = half
        end
    end
    return low, -dx, -dy, "hard"
end

-- Two directions at a time, all of them in about a second. Only while someone shoots or you hold a gun, and only when you
-- moved: who stands still needs no new look. So the game is asked as little as possible.
function menu.scan(me)
    if not menu.wall_echo or clock < menu.bounce_next or clock - menu.armed > 6 then
        return
    end
    if clock >= (menu.look_next or 0) and clock < menu.bounce_next + 0.05 then
        return -- the look around the player comes in this frame: not both at once
    end
    menu.bounce_next = clock + 0.08
    local x, y, z = coords(me)
    if x == nil then
        return
    end
    z = z + 0.8
    local B = menu.BOUNCE
    if menu.bounce_spoke == 0 then
        local s = menu.stood
        if s ~= nil and clock - s.at < 20 and (s.x - x) ^ 2 + (s.y - y) ^ 2 + (s.z - z) ^ 2 < 2.25 then
            return
        end
        menu.stood = { x = x, y = y, z = z, at = clock }
        menu.height = if menu.rough then nil else menu.exact(x, y, z, 0, 0, 1, 25, me) or nil
    end
    for _ = 1, if menu.rough then 1 else 2 do
        -- Every fifth direction: after a few of them you already know a little about every side.
        local i = menu.bounce_spoke * 5 % B.spokes + 1
        menu.bounce_spoke = (menu.bounce_spoke + 1) % B.spokes
        local a = (i - 0.5) / B.spokes * 2 * math.pi
        local dx, dy = math.cos(a), math.sin(a)
        local d, nx, ny, kind = menu.find_wall(x, y, z, dx, dy, B.reach, me)
        menu.spots[i] = nil
        if d ~= nil and d >= 0.5 then
            d -= 0.1 -- just in front of the wall
            local into = dx * nx + dy * ny
            local spot = { x = x + dx * d, y = y + dy * d, z = z, at = clock, ox = x, oy = y, facing = math.abs(into), kind = kind } -- facing 1: straight at the wall, 0: along it
            -- On to the next wall, the way a ball bounces.
            local bx, by = dx - 2 * into * nx, dy - 2 * into * ny
            local f, _, _, second = menu.find_wall(spot.x, spot.y, z, bx, by, B.reach, me)
            if f ~= nil and f > 1 then
                f -= 0.1
                local px, py = spot.x + bx * f, spot.y + by * f
                if not hits(px, py, z, x, y, z, me) then
                    spot.x2, spot.y2, spot.leg, spot.kind2 = px, py, f, second
                end
            end
            menu.spots[i] = spot
        end
        if menu.bounce_spoke == 0 then
            local walls_here, given = 0, 0
            for _, v in pairs(menu.spots) do
                walls_here += 1
                given += menu.GIVES[v.kind]
            end
            menu.gives = if walls_here > 0 then given / walls_here else 1
            once("walls around", string.format("wall echo: %d walls in %d directions, gives back %.2f, height %s", walls_here, B.spokes, menu.gives,
                if menu.height then string.format("%.1f m", menu.height) else "open or unknown"))
            break
        end
    end
end

-- The ways this shot comes back to the ear: { later (metres), loud, x, y, z, twice }, first one first.
function menu.ways(x, y, z, direct, other)
    local B, out = menu.BOUNCE, {}
    local function add(way, loud, px, py, pz, dull)
        local later = way - direct
        if later >= B.shortest and later <= B.longest then
            out[#out + 1] = { later = later, loud = loud * (B.shortest / math.max(way, B.shortest)) ^ 0.6, x = px, y = py, z = pz, dull = dull or later > 60 } -- the air takes the high tones on a long way
        end
    end
    for _, v in pairs(menu.spots) do
        if clock - v.at < 25 and (v.ox - ear_x) ^ 2 + (v.oy - ear_y) ^ 2 < 144 then -- not from a place you left
            local to = math.sqrt((v.x - x) ^ 2 + (v.y - y) ^ 2)
            add(to + math.sqrt((v.x - ear_x) ^ 2 + (v.y - ear_y) ^ 2), (0.45 + 0.55 * v.facing) * menu.GIVES[v.kind], v.x, v.y, v.z, v.kind == "wood" or v.kind == "soft")
            if v.x2 ~= nil and not other then
                add(to + v.leg + math.sqrt((v.x2 - ear_x) ^ 2 + (v.y2 - ear_y) ^ 2), 0.7 * menu.GIVES[v.kind] * menu.GIVES[v.kind2], v.x2, v.y2, v.z, true)
            end
        end
    end
    -- The loudest first; one that comes at nearly the same moment as a louder one is not heard apart.
    table.sort(out, function(a, b) return a.loud > b.loud end)
    local kept = {}
    for _, v in ipairs(out) do
        local apart = #kept < (if other then 1 else B.own)
        for _, k in ipairs(kept) do
            if math.abs(k.later - v.later) < 11 then -- about 0.03 s
                apart = false
            end
        end
        if apart and other and hits(x, y, z + 0.8, v.x, v.y, v.z, menu.me or 0) then
            apart = false -- that wall is not in sight of the shooter
        end
        if apart then
            kept[#kept + 1] = v
        end
    end
    return kept
end

-- A shot was played: plan what comes back. Never in a busy fight, the shots themselves go first.
function menu.bounce(name, x, y, z, loud, other, short)
    menu.armed = clock
    local B = menu.BOUNCE
    if not menu.wall_echo or SETS[name].keep or #active + #menu.returns >= (if other then B.others_busy else B.own_busy) or #menu.bounces >= B.queue then
        return
    end
    -- In fast fire one per shot, and not after every shot.
    if short and clock - (menu.bounced or -9) < 0.15 then
        return
    end
    -- A big hall rings on: the sound goes back and forth many times.
    if menu.where == "inside" and menu.size == "_in" and clock - (menu.rang or -9) >= (if short then 0.35 else 0.1) then
        menu.rang = clock
        -- A high hall rings more, open sides and soft walls less.
        local open = 0
        for i = 1, RAYS do
            if menu.near ~= nil and menu.near[i] == false then
                open += 1 / RAYS
            end
        end
        local shape = (0.8 + 0.2 * math.clamp(((menu.height or 5) - 3) / 5, 0, 1)) * (1 - 0.6 * open) * (menu.gives or 1)
        menu.bounces[#menu.bounces + 1] = { at = clock, file = name .. "_hal", count = 2, x = x, y = y, z = z, other = other,
            loud = loud * B.hall * math.clamp(((menu.width or 20) - 10) / 22, 0.35, 1) * shape * (if short then 0.8 else 1) }
        once("hall", string.format("big hall: rings on (about %.0f m wide)", menu.width or 0))
    end
    local ways = menu.ways(x, y, z, math.sqrt((x - ear_x) ^ 2 + (y - ear_y) ^ 2), other)
    for i, v in ipairs(ways) do
        if (short and i > 1) or #menu.bounces >= B.queue then
            break
        end
        menu.bounced = clock
        menu.bounces[#menu.bounces + 1] = { at = clock + v.later / 343, file = name .. (if v.dull then "_dfq" else "_dhq"),
            count = math.min(3, SETS[name].close), x = v.x, y = v.y, z = v.z, loud = loud * B.loud * v.loud, other = other }
    end
    if #ways > 0 then
        once("bounce " .. tostring(menu.where) .. tostring(other ~= nil), string.format("wall echo (%s): %d ways, first after %.2f s, last after %.2f s", menu.where or "outside",
            #ways, math.min(ways[1].later, ways[#ways].later) / 343, math.max(ways[1].later, ways[#ways].later) / 343))
    end
end

function menu.late_bounces(dt)
    for i = #menu.returns, 1, -1 do
        if clock >= menu.returns[i].ends then
            table.remove(menu.returns, i)
        end
    end
    for i = #menu.bounces, 1, -1 do
        local v = menu.bounces[i]
        if clock + dt / 2 >= v.at then -- the frame that is closest
            table.remove(menu.bounces, i)
            local volume = math.min(4, v.loud * menu.volume / 100 * menu.quiet) * (if menu.under then menu.UNDER else 1)
            if menu.wall_echo and not menu.under and volume >= 0.02 and #active + #menu.returns < (if v.other then menu.BOUNCE.others_busy else menu.BOUNCE.own_busy) and listen() then
                local file = pick(v.file, v.count)
                local ok, id = pcall(vise.audio.play_at, menu.heard(file, menu.worn or menu.under), v.x, v.y, v.z, { volume = volume, near = 60, far = HEAR_FAR })
                if ok and id ~= nil then
                    menu.returns[#menu.returns + 1] = { id = id, ends = clock + seconds_of(file) }
                end
            end
        end
    end
end

-- Never let the wall echo stop the gun sounds: after a problem it rests for a while.
function menu.safe(what, ...)
    if clock < (menu.bounce_rest or 0) then
        return
    end
    local fine, problem = pcall(what, ...)
    if not fine then
        menu.bounce_rest, menu.spots, menu.stood, menu.bounce_spoke = clock + 10, {}, nil, 0
        menu.hush(0)
        once("bounce problem", "wall echo: " .. tostring(problem))
    end
end

local function feel_place(me)
    if clock >= (menu.look_next or 0) then
        menu.look_next = clock + 0.05
        local fine, problem = pcall(menu.look, me)
        if not fine then -- never let this stop the gun sounds
            menu.where = nil
            menu.look_next = clock + 5
            once("look", "looking around: " .. tostring(problem))
        end
    end
    if clock < ray_next then
        return
    end
    ray_next = clock + 0.08
    local x, y, z = coords(me)
    if x == nil then
        return
    end
    z = z + 0.8
    if ray ~= 0 then
        local a = ray / RAYS * 2 * math.pi
        walls[ray] = hits(x, y, z, x + math.cos(a) * REACH, y + math.sin(a) * REACH, z + 8, me)
    end
    ray = (ray + 1) % (RAYS + 1)
    if ray ~= 0 then
        return
    end
    local count = 0
    for i = 1, RAYS do
        if walls[i] then
            count = count + 1
        end
    end
    menu.outside = if count >= 4 then "city" else "open"
    menu.settle()
end

local echoes = {} -- per shooter: { last, waiting }
local function play_echo(e, final)
    local w = e.waiting
    e.waiting, e.last = nil, clock
    if listen() then
        local kind = if final and w.importance == 2 then ECHO_PREFIX elseif busy(if w.importance == 1 then BUSY_OTHERS else BUSY_OWN) then ECHO_SHORT else ECHO_PREFIX
        local before = menu.middle
        menu.middle = w.importance == 2 -- yours
        play(pick(kind[place] .. w.name, 2), w.x, w.y, w.z, VOLUME * ECHO * ECHO_PLACE[place] * w.loud, 60, HEAR_FAR, w.importance)
        menu.middle = before
    end
end

-- In fast fire not every shot gets an echo, but the last one always does.
local function add_echo(ped, weapon, x, y, z, boost, theirs)
    local name = ECHO_SET[weapon]
    if name == nil or ECHO <= 0 then
        return
    end
    local who = if theirs then "others" else ped
    local e = echoes[who]
    if e == nil then
        e = { last = -1 }
        echoes[who] = e
    end
    e.waiting = { name = name, x = x, y = y, z = z + 0.5, at = clock, loud = (SETS[GUN_SET[weapon] or ""] or {}).echo or 1 }
    e.waiting.loud = e.waiting.loud * boost
    e.waiting.importance = if theirs then 1 else 2
    if clock - e.last >= ECHO_GAP then
        play_echo(e)
    end
end

local function late_echoes()
    for ped, e in pairs(echoes) do
        if e.waiting ~= nil and clock - e.waiting.at > 0.13 then
            play_echo(e, true)
        elseif e.waiting == nil and clock - e.last > 5 then
            echoes[ped] = nil
        end
    end
end

local shots = 0
local others_count = 0
local muted = {} -- guns of which the game's own sound is off
-- Guns with a silencer: rifles by default, lighter for pistols, heavier for snipers and shotguns.
local SIL_VOLUME = { demp = 1.5, demak = 1, dems = 0.79, own = 1.7 }
local SIL_KIND = { glockhd = "demp", p380x = "demp", p22x = "demp", coltx = "demp", smgx = "demp", p90x = "demp", revx = "demp",
    magx = "demak", deagx = "demak", br7x = "dems", sn308 = "dems", barrhd = "dems", pumpx = "dems", saigx = "dems", dblx = "dems" }
inherit(SIL_KIND)
-- Shots of others: softer with the distance, softer when many people shoot at once,
-- and later when they are further away (343 metres per second).
local late_list = {}
local function late_shots()
    for i = #late_list, 1, -1 do
        if clock >= late_list[i].at then
            table.remove(late_list, i).fire()
        end
    end
end

-- In fast fire the shots are short, so that every bang stays clear. After the last one the echo rolls on.
local RAPID, ROLL_AFTER = 0.25, 0.22 -- seconds
local last_shot, rolls = {}, {}
local others_roll = { at = -9, loud = 0 } -- the last echo of someone else
local function late_rolls()
    for ped, r in pairs(rolls) do
        if clock - r.at > ROLL_AFTER then
            rolls[ped] = nil
            -- In a busy fight one echo of the others covers the next softer one that comes right after it.
            local covered = r.importance == 2 and r.name ~= "rgsnele" and busy(BUSY_OTHERS) and clock - others_roll.at < 0.4 and r.loud < others_roll.loud * 1.4
            if not covered and listen() then
                if r.importance == 2 then
                    others_roll.at, others_roll.loud = clock, r.loud
                end
                menu.middle = r.importance == 4 -- yours
                play(pick(r.name .. (if r.room then r.room .. "r" else "_rol"), 2), r.x, r.y, r.z, r.loud, r.near or 60, r.far or HEAR_FAR, r.importance)
                menu.middle = false
                once("roll", "echo after fast fire: " .. tostring(last_played))
            end
        end
    end
    for ped, at in pairs(last_shot) do
        if clock - at > 5 then
            last_shot[ped] = nil
        end
    end
end

-- Every silenced shot of yours is the whole recording. In fast fire the one before the last stops as soon as the next bang
-- covers it, so the last shot always dies away by itself: also when the game stutters.
menu.ringing = {}
function menu.ring(fresh, quick)
    if fresh == nil then
        return -- not played: then nothing may stop either
    end
    local list = menu.ringing
    if not quick then
        table.clear(list)
    end
    list[#list + 1] = fresh
    while #list > 2 do
        local old = table.remove(list, 1)
        local at = table.find(active, old)
        if at ~= nil then
            table.remove(active, at)
            pcall(vise.audio.stop, old.id)
        end
    end
end

function menu.shoot(ped, weapon, other)
    local name = GUN_SET[weapon]
    if other and name == "m4x" then
        name = "m4y"
    end
    local set = SETS[name or ""]
    if set == nil and ECHO_SET[weapon] == nil then
        return
    end
    if weapon ~= 1 and weapon ~= 2 and try("WEAPON::_IS_PED_CURRENT_WEAPON_SILENCED", "h->b", ped) == true then
        -- The game's own shots are gone (mods/audio), so a silenced gun needs a sound of ours.
        local sx, sy, sz = coords(ped)
        if set ~= nil and sx ~= nil and listen() then
            local kind = SIL_KIND[name] or "demak"
            local own = set.base ~= nil and not set.keep -- every gun has its own silenced sound
            if kind == "demak" and not own then
                add_echo(ped, weapon, sx, sy, sz, 0.3) -- a soft echo, as with the pistols
            end
            -- A single shot dies away slowly. In fast fire the shots are short, and only the last one rolls on.
            local quick = clock - (last_shot[ped] or -9) < RAPID or busy(if other then BUSY_OTHERS else BUSY_OWN)
            last_shot[ped] = clock
            -- Indoors there is less to roll on than outside.
            local inside = menu.where == "inside"
            if other and menu.where ~= nil then
                local d = math.sqrt((sx - ear_x) ^ 2 + (sy - ear_y) ^ 2 + (sz - ear_z) ^ 2)
                if d < 40 then
                    local fine, his = pcall(menu.indoors, ped, sx, sy, sz, d)
                    inside = fine and his == "inside"
                end
            end
            local sil_loud = VOLUME * SIL_VOLUME[if own then "own" else kind] * (0.94 + 0.12 * math.random())
            if other and not menu.staged() then
                local far = menu.reach(sx, sy, sz)
                sil_loud = sil_loud * (8 / math.max(far, 8)) ^ 0.4
                local fine, wall = pcall(menu.between, ped, sx, sy, sz, far, if inside then "inside" else false)
                if fine and wall ~= nil then
                    sil_loud = sil_loud * (if wall == "_df" then 0.35 else 0.6)
                end
            end
            if own then
                local room = if inside then "_si" else "_sb"
                local fast = quick
                if not other and not busy(BUSY_OWN) then
                    quick = false
                end
                play(pick(name .. room .. (if quick then "q" else ""), math.min(4, set.close)), sx, sy, sz + 0.5, sil_loud, 12, 160, if other then 3 else 5)
                if not other and not quick then
                    menu.ring(menu.fresh, fast)
                end
                if quick then
                    rolls[ped] = { at = clock, name = name, room = room, x = sx, y = sy, z = sz + 0.5, importance = if other then 2 else 4, loud = sil_loud, near = 12, far = 160 }
                end
            else
                play(pick(kind .. (if quick then "_close" elseif inside then "_binnen" else "_lang"), 4), sx, sy, sz + 0.5, sil_loud, 12, 120, if other then 3 else 5)
            end
            if quick and not own then
                rolls[ped] = { at = clock, name = if inside then "demb" else "dem", x = sx, y = sy, z = sz + 0.5, importance = if other then 2 else 4, loud = sil_loud, near = 12, far = 120 }
            end
            once("silenced place " .. tostring(inside), "silenced shot " .. (if inside then "indoors" else "outside") .. ": " .. tostring(last_played))
            once("silenced " .. kind, "silenced shot: " .. tostring(name) .. ", played " .. tostring(last_played))
        end
        return
    end
    local x, y, z = coords(ped)
    if x == nil or not listen() then
        return
    end
    local d = math.sqrt((x - ear_x) ^ 2 + (y - ear_y) ^ 2 + (z - ear_z) ^ 2)
    if not other and (weapon == 1 or weapon == 2) then
        d = math.min(d, 5) -- the camera hangs far behind a vehicle, but it is your own gun
    end
    local flyer = other and weapon == 1 and menu.flyer == ped
    if flyer and not menu.scene and d < 200 then
        local near = math.max(8, d / 5) -- 50 m sounds like 10 m, from the same side
        if d > near then
            x, y, z = ear_x + (x - ear_x) * near / d, ear_y + (y - ear_y) * near / d, ear_z + (z - ear_z) * near / d
            d = near
        end
    end
    if menu.scene and other and weapon == 1 and d < 150 then
        if d > 8 then -- from the same side, but not further away at every other camera
            x, y, z = ear_x + (x - ear_x) * 8 / d, ear_y + (y - ear_y) * 8 / d, ear_z + (z - ear_z) * 8 / d
        end
        d = 8
    end
    if menu.staged() and d < 80 then
        d = math.min(d, 15) -- the camera of a film scene jumps around: these people are the ones you look at
    end
    local crowd = if other then math.sqrt(math.min(1, 6 / math.max(#active, 1))) else 1
    local reach = if other then menu.reach(x, y, z) else 0
    if (menu.scene or flyer) and other and weapon == 1 then
        crowd, reach = 1, 6
    end
    if other and reach < 15 then
        crowd = crowd + (1 - crowd) * math.clamp((15 - reach) / 9, 0, 1) -- within 6 metres at full loudness, however busy it is
    end
    local away = if other then (8 / math.max(math.min(d, reach + 2), 8)) ^ 0.4 * crowd else 1
    if set == nil then
        add_echo(ped, weapon, x, y, z, if other then OTHERS_ECHO * away else 1, other ~= nil)
        return
    end
    -- Three sounds: close, some distance, and far away. t goes from close to some distance, u from there to far.
    local t = math.clamp((d - CLOSE_UNTIL) / (MID_FROM - CLOSE_UNTIL), 0, 1)
    local u = math.clamp((d - FAR_UNTIL) / (FAR_FROM - FAR_UNTIL), 0, 1)
    if set.away ~= nil then
        u = math.clamp((d - AR_FAR_UNTIL) / (AR_FAR_FROM - AR_FAR_UNTIL), 0, 1)
    end
    -- A gun sounds sharper in front of the barrel and duller behind it.
    local front, side = false, "from the side"
    if other and d > 3 then
        local fx, fy = try("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", ped)
        if type(fx) == "number" and type(fy) == "number" then
            local aim = ((ear_x - x) * fx + (ear_y - y) * fy) / d
            if aim > 0.6 then
                front, side = true, "towards you"
                t = t ^ 1.3
            elseif aim < -0.3 then
                side = "away from you"
                t = math.max(t, 0.45)
            end
        end
    end
    -- From far you hear a short sharp crack and then the dull roll; behind the gun only the roll.
    if flyer then
        t, u = 0, 0
    end
    local far_name = if side == "away from you" then "_vd" else "_vs"
    side = side .. (if u > 0.5 then ", far sound" elseif t > 0.5 then ", mid sound" else ", close sound")
    local loud = VOLUME * GUNS * set.volume * (if other then OTHERS * away * (set.others or 1) else 1) * (0.94 + 0.12 * math.random())
    if other and weapon == 1 then -- a mounted gun
        loud = loud * 2.2 / math.max(crowd, 0.45) * math.max(crowd, 0.8) * (if menu.scene or flyer then 1.8 else 1)
        if flyer then
            loud = math.min(loud, menu.FLYER) / math.max(menu.quiet, 0.05) -- the same loudness, whether people talk or not
            local key = if menu.scene then "flyer film" else "flyer"
            once(key, string.format("helicopter gun of someone else, film scene %s: loudness %.2f, sounds like %.0f m, talking factor %.2f", tostring(menu.scene), loud * menu.quiet, d, menu.quiet))
        end
        if menu.scene then
            once("film gun", string.format("film scene: heavy gun, loudness %.2f, %d sounds", loud * menu.quiet, #active))
        end
    end
    if not other and weapon == 1 then
        loud = loud * 3.2
        once("own mounted", string.format("your vehicle gun, loudness %.2f", loud * menu.quiet))
    end
    local against = if other and not menu.scene then math.clamp((2.5 - reach) / 1.3, 0, 1) else 0 -- 1: someone fires while you hold on to him
    loud = loud * (1 + 0.8 * against)
    -- Equal power, so the loudness has no dip halfway.
    local rapid = set.base ~= nil and clock - (last_shot[ped] or -9) < RAPID
    last_shot[ped] = clock
    local short = rapid or ((menu.scene or flyer) and weapon == 1) or busy(if other then BUSY_OTHERS else BUSY_OWN)
    local function fire()
        if not listen() then
            return
        end
        -- Indoors: the shot with the room in it, instead of the long echo of outside.
        local where = nil
        if set.base ~= nil and weapon ~= 1 and weapon ~= 2 and (if menu.where ~= nil then d < 40 else other and d < 60) then
            where = menu.where
            if other then
                local fine, his = pcall(menu.indoors, ped, x, y, z, d)
                where = if fine then his else nil
                if not fine then
                    once("shooter", "looking around a shooter: " .. tostring(his))
                end
            end
        end
        if other and not menu.staged() and set.base ~= nil and weapon ~= 1 and weapon ~= 2 then
            local fine, kind = pcall(menu.between, ped, x, y, z, d, where or nil)
            if not fine then
                once("between", "looking for a wall: " .. tostring(kind))
            elseif kind ~= nil then
                if menu.scene and (menu.scene_told or 0) < 5 then
                    menu.scene_told = (menu.scene_told or 0) + 1
                    log(string.format("film scene: shooter at %.0f m, %s, behind a wall: dull", d, where or "outside"))
                end
                play(pick(name .. kind .. (if short then "q" else ""), math.min(3, set.close)), x, y, z + 0.5, loud * (if kind == "_df" then 0.45 else 0.65), FULL_UNTIL, HEAR_FAR, 3)
                once("wall" .. kind, "behind a wall: " .. tostring(last_played))
                return
            end
        end
        if menu.where == nil then
            where = nil -- you are outside yourself: as always
        end
        -- You are inside, and see someone shoot outside through a door or window: his shot from outside with a soft end, and a little of your own room.
        local porch = other and where == "cover" and (d > 8 or menu.shooters == nil or menu.shooters[ped] == nil or menu.shooters[ped].sides <= 3)
        if other and menu.where == "inside" and (where == false or porch) then
            play(pick(name .. (if short then "_afq" else "_af"), math.min(4, set.close)), x, y, z + 0.5, loud * DOOR_SHOT, FULL_UNTIL, HEAR_CLOSE, 3)
            once("door", "through an opening: " .. tostring(last_played))
            play(pick(name .. (menu.size or "_in") .. (if short then "q" else ""), math.min(4, set.close)), x, y, z + 0.5, loud * INDOORS * DOOR_ROOM, FULL_UNTIL, HEAR_CLOSE, 2)
            if short then
                rolls[ped] = { at = clock, name = name, x = x, y = y, z = z + 0.5, importance = 2, loud = loud * 0.5 }
            end
            return
        end
        -- Someone else: in your room is inside for him as well. Both under a roof, but not in the same room: never the bare sound of outside.
        if other and where ~= nil and where ~= false then
            where = if menu.where == "inside" and (where == "inside" or d <= 8) then "inside" else "cover"
        end
        if where == "cover" then
            -- Under a roof with an open side: the ceiling answers, and the rest rolls away outside.
            play(pick(name .. (if short then "_afq" else "_af"), math.min(4, set.close)), x, y, z + 0.5, loud * 1.15, FULL_UNTIL, HEAR_CLOSE, if other then 3 else 5)
            once("cover", "under a roof: " .. tostring(last_played))
            menu.safe(menu.bounce, name, x, y, z, loud * 1.15, other, short)
            add_echo(ped, weapon, x, y, z, (if other then OTHERS_ECHO * away else 1) * 0.7, other ~= nil)
            if short then
                rolls[ped] = { at = clock, name = name, x = x, y = y, z = z + 0.5, importance = if other then 2 else 4, loud = loud * 0.8 }
            end
            return
        end
        if where == "inside" then
            local size = menu.size or "_in"
            play(pick(name .. size .. (if short then "q" else ""), math.min(4, set.close)), x, y, z + 0.5, loud * INDOORS, FULL_UNTIL, HEAR_CLOSE, if other then 3 else 5)
            if against > 0.5 then
                play(pick(name .. (if short then "_quick" else "_close"), set.close), x, y, z + 0.5, loud * 0.8, FULL_UNTIL, HEAR_CLOSE, 3) -- the sharp crack on top
            end
            once("indoors" .. size, "indoors: " .. tostring(last_played))
            if other and reach < 5 and (menu.close_told or 0) < 20 then
                menu.close_told = (menu.close_told or 0) + 1
                log(string.format("right next to you (%.1f m, camera %.1f m): %s, loudness %.2f, %d sounds", reach, d, tostring(last_played), loud * INDOORS * menu.quiet, #active))
            end
            menu.safe(menu.bounce, name, x, y, z, loud * INDOORS, other, short)
            if short and size ~= "_kl" then -- in a small room there is nothing left to roll on
                rolls[ped] = { at = clock, name = name, x = x, y = y, z = z + 0.5, importance = if other then 2 else 4, loud = loud * INDOORS, room = size }
            end
            return
        end
        -- The far recordings already roll on by themselves.
        add_echo(ped, weapon, x, y, z, (if other then OTHERS_ECHO * away else 1) * (1 - 0.35 * t - 0.4 * u), other ~= nil)
        local near_name = if front then (if short then "_voorq" else "_voor") else (if short then "_quick" else "_close")
        local near_part, mid_part, far_part = math.cos(t * math.pi / 2), math.sin(t * math.pi / 2) * math.cos(u * math.pi / 2), math.sin(u * math.pi / 2)
        if other and busy(BUSY_OTHERS) then -- one sound per shot, so that there is room for the echoes
            local most = math.max(near_part, mid_part, far_part)
            near_part, mid_part, far_part = if near_part == most then 1 else 0, if mid_part == most and near_part ~= most then 1 else 0,
                if far_part == most and near_part ~= most and mid_part ~= most then 1 else 0
        end
        play(pick(name .. near_name, if front and set.base == nil then 4 else set.close), x, y, z + 0.5, loud * near_part, FULL_UNTIL, HEAR_CLOSE, if other then 3 else 5)
        local far_loud, tail, rank = loud * FAR_BOOST * (set.far_volume or 1), if short then "q" else "", if other then 3 else 2
        local extra = if set.away ~= nil then AR_MID + (AR_FAR - AR_MID) * math.clamp((d - 40) / 80, 0, 1) else 1
        play(pick(name .. "_mc" .. tail, 2), x, y, z + 0.5, far_loud * math.sqrt(extra) * mid_part, 60, HEAR_FAR, rank)
        play(pick(name .. far_name .. tail, set.away or 2), x, y, z + 0.5, far_loud * extra * (if set.away ~= nil then crowd ^ ((AR_CROWD - 1) * math.clamp((d - 30) / 50, 0, 1)) else 1) * far_part, 60, HEAR_FAR, rank)
        if set.base ~= nil and not set.keep and weapon ~= 1 and weapon ~= 2 and d < 60 then
            menu.safe(menu.bounce, name, x, y, z, loud, other, short)
        end
        if set.base ~= nil and short then
            rolls[ped] = { at = clock, name = name, x = x, y = y, z = z + 0.5, importance = if other then 2 else 4,
                loud = math.max(loud * math.cos(t * math.pi / 2), far_loud * math.sin(t * math.pi / 2)) }
        end
    end
    if other and d > 40 and not menu.scene and #late_list < 60 then
        late_list[#late_list + 1] = { at = clock + (d - 40) / 343, fire = fire }
    else
        fire()
    end
    if other then
        others_count = others_count + 1
        if others_count <= 12 or others_count % 50 == 0 then
            log(string.format("other person, shot %d: %s at %.0f m, %s, seen by %s", others_count, name, d, side, other))
        end
        return
    end
    shots = shots + 1
    told[name] = (told[name] or 0) + 1
    if told[name] <= 3 or shots % 50 == 0 then
        log(string.format("shot %d: %s at %.0f m, ours %s, played %s, loudness now %.2f, original %s", shots, name, d,
            "on", last_played, loud * menu.quiet,
            if next(muted) ~= nil then "off" else "on"))
    end
end

local function shot(ped, weapon, other)
    menu.middle = not other
    local fine, why = pcall(menu.shoot, ped, weapon, other)
    menu.middle = false
    if not fine then
        once("shot failed", "a shot went wrong: " .. tostring(why)) -- one bad shot must not stop the whole mod
    end
end

-- The game's own sound of the gun in your hand: off while ours is on, back when ours is off.
local mutes_said = 0
local function unmute_all()
    for gun in pairs(muted) do
        if valid(gun) then
            try("AUDIO::_SET_ENTITY_AUDIO_EMITTER_ENABLED", "h,b->", gun, true)
        end
        muted[gun] = nil
    end
end

local function apply_mute(ped, weapon)
    -- Silenced guns and launchers have no sound of ours, so they keep the game's.
    if GUN_SET[weapon] == nil or SETS[GUN_SET[weapon]].keep
        or try("WEAPON::_IS_PED_CURRENT_WEAPON_SILENCED", "h->b", ped) == true then
        unmute_all()
        return
    end
    local gun = try("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", ped, 0)
    if not valid(gun) or muted[gun] then
        return
    end
    unmute_all()
    try("AUDIO::_SET_ENTITY_AUDIO_EMITTER_ENABLED", "h,b->", gun, false)
    muted[gun] = true
    mutes_said = mutes_said + 1
    if mutes_said <= 5 then
        log("the game's own sound of this gun is off, enabled now reads "
            .. tostring(try("AUDIO::_IS_ENTITY_AUDIO_EMITTER_ENABLED", "h->b", gun)))
    end
end
local function nearby(me)
    local out = {}
    local cell = buffer.create(64)
    if try("PED::GET_PED_NEARBY_PEDS", "h,buf,i32->i32", me, cell, -1) == nil then
        return out
    end
    local address = buffer.readu32(cell, 4) * 4294967296 + buffer.readu32(cell, 0)
    if address < 0x10000 then
        return out
    end
    local head = vise.memory.read(address, 0x28)
    if head == nil then
        return out
    end
    local count = buffer.readu32(head, 0x08)
    if count > 128 then
        count = buffer.readu32(head, 0x10)
    end
    if count == 0 or count > 128 then
        return out
    end
    local body = vise.memory.read(address + 0x28, count * 16)
    if body == nil then
        return out
    end
    for i = 0, math.min(count, 28) - 1 do
        local h = buffer.readstring(body, i * 16, 16)
        if valid(h) and h ~= me then
            out[#out + 1] = h
        end
    end
    return out
end

-- Film scenes. The list around the player can miss the people in front of the camera, so there we also ask the people we
-- did find who is near them.
menu.scene_notes, menu.crowd_now = 0, {}
function menu.scene_people(me)
    local out, seen = {}, {}
    local function add(list)
        for _, h in ipairs(list) do
            if #out < 40 and h ~= me and not seen[h] then
                seen[h] = true
                out[#out + 1] = h
            end
        end
    end
    add(nearby(me))
    for i = 1, math.min(#out, 5) do
        add(nearby(out[i]))
    end
    return out
end
-- Does someone near you really say something now, so that there is a subtitle? The game calls a conversation "playing" for minutes, also in silence.
function menu.speaks()
    local me = try("PLAYER::PLAYER_PED_ID", "->h")
    if me == nil or not valid(me) then
        return false
    end
    -- Only the story: not in free roam and never with the police after you. What cops and people in the street shout does not count.
    local known, mission = pcall(vise.gameui.mission_flag)
    if not known or mission ~= true or (tonumber(try("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", me)) or 0) > 0 then
        return false
    end
    if try("AUDIO::IS_SCRIPTED_SPEECH_PLAYING", "h->b", me) == true then
        return true
    end
    for i, h in ipairs(nearby(me)) do
        if i > 14 then
            break
        end
        if valid(h) and try("AUDIO::IS_SCRIPTED_SPEECH_PLAYING", "h->b", h) == true then
            return true
        end
    end
    return false
end
-- Is a film scene on, and is someone talking? Asked ten times a second.
function menu.situation(dt)
    if clock >= menu.listen_next then
        menu.listen_next = clock + 0.1
        if clock >= menu.phones_next then
            menu.phones_next = clock + 1
            local known, flag = pcall(vise.gameui.mission_flag)
            local on = known and flag == true
            if on ~= menu.on_mission then
                menu.on_mission = on
                log(if on then "mission: guns a little louder" else "no mission: guns normal")
            end
            local me = if menu.phones then try("PLAYER::PLAYER_PED_ID", "->h") else nil
            local worn = me ~= nil and valid(me) and try("PED::_IS_PED_WEARING_ITEM_IN_CATEGORY", "h,u32->b", me, vise.joaat("headphones")) == true
            if worn ~= menu.worn then
                menu.worn = worn
                log(if worn then "headphones on: guns duller" else "headphones off: guns normal")
            end
        end
        if listen() then
            local cell = buffer.create(16)
            local wet = try("WATER::GET_WATER_HEIGHT", "v3,buf->b", ear_x, ear_y, ear_z + 1, cell) == true
            local deep = if wet then buffer.readf32(cell, 0) - ear_z else 0
            local under = deep > (if menu.under then 0.05 else 0.3)
            if under then -- a cellar below sea level is not the sea
                local me = try("PLAYER::PLAYER_PED_ID", "->h")
                under = me ~= nil and valid(me) and try("ENTITY::IS_ENTITY_IN_WATER", "h->b", me) == true
            end
            local dived = false
            if not under then
                local me = try("PLAYER::PLAYER_PED_ID", "->h")
                dived = me ~= nil and valid(me) and try("PED::IS_PED_SWIMMING_UNDER_WATER", "h->b", me) == true
                under = dived
            end
            if under ~= menu.under then
                menu.under = under
                if under then -- the long echoes of above the water stop here
                    menu.hush(0)
                    for i = #active, 1, -1 do
                        if active[i].importance <= 2 then
                            pcall(vise.audio.stop, active[i].id)
                            table.remove(active, i)
                        end
                    end
                end
                menu.dives = (menu.dives or 0) + 1
                if menu.dives <= 20 then
                    log(if under then string.format("under water (camera %.1f m, seen by %s): sounds of under water", deep, if dived then "diving" else "camera") else "above water: guns normal")
                end
            end
        end
        local scene = try("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b") == true
        if scene ~= menu.scene then
            menu.scene, menu.scene_gun = scene, nil
            menu.scene_shots = if scene then 0 else menu.scene_shots
            menu.changed = true
            menu.scene_told, menu.scene_notes, menu.my_notes = 0, math.min(menu.scene_notes, 40), 0
            menu.gunner_notes, menu.watch_notes, menu.fire_notes = math.min(menu.gunner_notes or 0, 20), 0, 0
            log("film scene " .. (if scene then "starts" else "over, shots of others: " .. tostring(menu.scene_shots)))
        end
        -- In a film scene the shots belong to the story: there they stay as they are.
        local talking = menu.duck and not scene and try("AUDIO::_IS_ANY_SCRIPTED_CONVERSATION_PLAYING", "b->b", false) == true and clock - (menu.fought or -99) > 8 and menu.speaks()
        if talking then
            menu.talked = clock
        elseif menu.duck and not scene and clock - (menu.talked or -9) < menu.TALK_ON and clock - (menu.fought or -99) > 8 then
            talking = true
        end
        if talking ~= menu.talking then
            local lasted = clock - (menu.talk_start or clock)
            menu.talking, menu.talk_start = talking, clock
            menu.talks = (menu.talks or 0) + (if talking then 1 else 0)
            if menu.talks <= 60 then
                log(if talking then "someone talks: guns softer" else string.format("talking over after %.0f s: guns normal", lasted))
            end
        end
    end
    local want = (if menu.talking and clock - (menu.talk_start or clock) < 180 then menu.TALK else 1) * (if menu.on_mission then menu.MISSION else 1)
    menu.quiet += (want - menu.quiet) * (1 - math.exp(-(if menu.talking then 12 else 2.5) * dt))
end

-- Explosions: the sound travels, so a far one is heard later, deeper and longer.
local BOOM = 3.0 -- loudness of explosions, 0 is off
local BOOM_RANGE = 3000 -- metres
local BOOM_CLOSE, BOOM_MID = 30, 110 -- metres: the close bang until the first, some distance from the second
local BOOM_MID_UNTIL, BOOM_FAR = 200, 500 -- metres: far away comes in from the first, only that from the second
local SOUND_SPEED = 343 -- metres per second
local BOOM_SIZE = {} -- by the game's explosion type; what is not here (fire, gas, water, flares) stays as it is
for size, list in pairs({
    [1.4] = { 6, 7, 17, 26, 39, 45, 56 }, -- plane, petrol pump, train, dynamite stack, tanker, truck, helicopter
    [1.0] = { 0, 1, 4, 5, 11, 22, 25, 27, 29, 31, 38, 40, 43, 54, 55, 58, 61 }, -- grenade, car, boat, rocket, ...
    [0.6] = { 15, 28, 35, 41, 42, 44, 57 }, -- small gas bottles, motorbike, petrol can, engine
}) do
    for _, kind in ipairs(list) do
        BOOM_SIZE[kind] = size
    end
end

local function boom_within(kind, x, y, z, r)
    return try("FIRE::IS_EXPLOSION_IN_SPHERE", "i32,v3,f32->b", kind, x, y, z, r) == true
end

local function boom_distance(kind, x, y, z)
    local low, high = 0, BOOM_RANGE + 100
    for _ = 1, 15 do
        local mid = (low + high) / 2
        if boom_within(kind, x, y, z, mid) then
            high = mid
        else
            low = mid
        end
    end
    return high
end

-- The place of the nearest explosion of this type, from four distances.
local function boom_place(kind)
    local x, y, z, e = ear_x, ear_y, ear_z, 40
    local d = boom_distance(kind, x, y, z)
    local dx = (d * d - boom_distance(kind, x + e, y, z) ^ 2 + e * e) / (2 * e)
    local dy = (d * d - boom_distance(kind, x, y + e, z) ^ 2 + e * e) / (2 * e)
    local dz = (d * d - boom_distance(kind, x, y, z + e) ^ 2 + e * e) / (2 * e)
    local length = math.sqrt(dx * dx + dy * dy + dz * dz)
    if length > 0.5 then
        dx, dy, dz = dx / length * d, dy / length * d, dz / length * d
    end
    return x + dx, y + dy, z + dz, d
end

local booms, waiting_booms = {}, {} -- seen just now; still on their way to the player
local boom_next, boom_until, boom_count = 0, -1, 0

-- How deep a point is under water in metres, nil when there is no water.
local function depth_of(x, y, z)
    local out = buffer.create(16)
    if try("WATER::GET_WATER_HEIGHT", "v3,buf->b", x, y, z + 1, out) ~= true then
        return nil
    end
    return buffer.readf32(out, 0) - z
end

local water_tested = false
local function test_water(x, y, z)
    water_tested = true
    local found, example = 0, "none"
    for i = 0, 47 do
        local r, a = 150 * (1 + i // 8), (i % 8) * math.pi / 4
        local deep = depth_of(x + math.cos(a) * r, y + math.sin(a) * r, z)
        if deep ~= nil then
            found = found + 1
            example = string.format("surface at %.1f, camera at %.1f", z + deep, z)
        end
    end
    log(string.format("water test: water at %d of 48 places around the player (%s)", found, example))
end

-- Sound needs time: exactly as in real life, 343 metres per second.
-- The game's own explosions are silent (mods/audio), so there is only one bang.
local function boom_delay(d)
    return d / SOUND_SPEED
end

-- Where an explosion is, as with the shots. "room": in your room. "_op": outside, seen through a door or window. "_dofx" and "_halfx": behind a wall, dull or half dull. nil: as always.
function menu.boom_kind(b)
    if menu.x == nil then
        return nil
    end
    local dx, dy, dz = b.x - menu.x, b.y - menu.y, b.z + 0.8 - menu.z
    local d = math.sqrt(dx * dx + dy * dy + dz * dz)
    local his = if d < 60 then menu.indoors(b, b.x, b.y, b.z, d, menu.me) else false
    if menu.where ~= "inside" and his ~= "inside" then
        return nil
    end
    if d < 1.5 then
        return if menu.where == "inside" then "room" else nil
    end
    -- Far away there may be nothing loaded yet: only the first 60 metres count.
    local reach = math.min(d - 0.7, 60) / d
    local x, y, z = menu.x + dx * reach, menu.y + dy * reach, menu.z + dz * reach
    if not hits(menu.x, menu.y, menu.z, x, y, z, menu.me, true) then
        if menu.where ~= "inside" then
            return nil
        end
        return if d <= 30 and (his == "inside" or (his == "cover" and menu.shooters[b].sides >= 4)) then "room" else "_op"
    end
    local solid = 0
    for side = -1, 1 do
        if hits(menu.x - dy / d * side, menu.y + dx / d * side, menu.z, x, y, z, menu.me) then
            solid = solid + 1
        end
    end
    local opening = if menu.where == "inside" then (menu.open_row or 0) > 0 else menu.shooters[b].sides < 6
    return if solid == 3 and not opening then "_dofx" else "_halfx"
end
for _, kind in ipairs({ "_op", "_halfx", "_dofx" }) do
    SECONDS["blast_klapdicht" .. kind], SECONDS["blast_klapmidden" .. kind], SECONDS["blast_klapweg" .. kind] = 2.65, 3.45, 4.25
end
SECONDS.blast_klapkamer_kl, SECONDS.blast_klapkamer_md, SECONDS.blast_klapkamer_in = 1.15, 1.55, 2.25

local BLAST = if ALT_SOUNDS then "blast_klap" else "blast_"
local function play_boom(b)
    if not listen() then
        return
    end
    local d = math.sqrt((b.x - ear_x) ^ 2 + (b.y - ear_y) ^ 2 + (b.z - ear_z) ^ 2)
    -- Further away is always softer: two thirds up close, a third at 100 m, a tenth at 300 m.
    local loud = VOLUME * BOOM * b.size * 0.7 * (if d < 100 then 0.65 * (10 / math.max(d, 10)) ^ 0.336 elseif d < 300 then 30 / d else 0.1 * (300 / d) ^ 0.6)
    if b.wreck then
        -- A whole plane or helicopter that blows up: still heavy from far away.
        loud = VOLUME * BOOM * b.size * 0.7 * 0.65 * (10 / math.clamp(d, 10, 300)) ^ 0.2 * math.min(1, 300 / math.max(d, 1))
    elseif b.rocket then
        -- The rockets of your own aircraft come in series: softer close by, normal again from 500 m.
        loud = loud * (0.6 + 0.4 * math.clamp((d - 150) / 350, 0, 1))
    end
    -- In the water, or heard from under water: a dull version.
    local deep, ear_deep = depth_of(b.x, b.y, b.z), depth_of(ear_x, ear_y, ear_z)
    local under = deep ~= nil and deep > 0.2 + d * 0.003
    if deep ~= nil then
        log(string.format("explosion near water: %.1f m deep at %.0f m, %s sound, volume %.2f", deep, d, if under then "water" else "normal", loud))
    end
    local diving = ear_deep ~= nil and ear_deep > 0.3
    -- The line above does the distance, so near and far are out of reach here.
    local kind = nil
    if ALT_SOUNDS and not diving and not under then
        local fine, answer = pcall(menu.boom_kind, b)
        kind = if fine then answer else nil
        if not fine then
            once("boom kind", "looking around an explosion: " .. tostring(answer))
        end
    end
    if diving or under then
        play(pick("blast_dive", 4), b.x, b.y, b.z, loud, 4000, 8000, 5)
    elseif kind == "room" then
        play(pick("blast_klapkamer" .. (menu.size or "_in"), 3), b.x, b.y, b.z, loud, 4000, 8000, 5)
    else
        -- As with the guns: a dry bang close by, duller and rolling further away, one flows into the other.
        local t = math.clamp((d - BOOM_CLOSE) / (BOOM_MID - BOOM_CLOSE), 0, 1) * math.pi / 2
        local u = math.clamp((d - BOOM_MID_UNTIL) / (BOOM_FAR - BOOM_MID_UNTIL), 0, 1) * math.pi / 2
        local tail = kind or ""
        -- Behind a wall the sharp part is gone, so the heavy part has to be louder, or a gun would beat a bomb. Far away it is as always.
        loud = loud * (1 + (if kind == "_dofx" then 0.4 elseif kind == "_halfx" then 0.25 else 0) * math.clamp((200 - d) / 140, 0, 1))
        play(pick(BLAST .. "dicht" .. tail, if kind then 3 else 4), b.x, b.y, b.z, loud * math.cos(t), 4000, 8000, 5)
        play(pick(BLAST .. "midden" .. tail, if kind then 2 else 4), b.x, b.y, b.z, loud * math.sin(t) * math.cos(u), 4000, 8000, 5)
        play(pick(BLAST .. "weg" .. tail, if kind then 2 else 4), b.x, b.y, b.z, loud * math.sin(u), 4000, 8000, 5)
        once("boom sound", "explosion sound: " .. tostring(last_played))
    end
    menu.booms_told = (menu.booms_told or 0) + 1
    if menu.booms_told <= 25 then
        log(string.format("explosion at %.0f m, you %s: %s, %s", d, menu.where or "outside", if kind == "room" then "in your room" elseif kind == "_op" then "outside, in sight" elseif kind == "_dofx" then "behind a wall" elseif kind == "_halfx" then "half behind something" else "as always", tostring(last_played)))
    end
    boom_until = clock + (9)
end

local function feel_booms()
    for i = #waiting_booms, 1, -1 do
        if clock >= waiting_booms[i].at then
            play_boom(table.remove(waiting_booms, i))
        end
    end
    if clock < boom_next or BOOM <= 0 then
        return
    end
    boom_next = clock + 0.07
    if clock < boom_until then
        listen() -- long sounds keep their direction when the camera turns
    end
    for i = #booms, 1, -1 do
        if clock - booms[i].seen > 0.6 then
            table.remove(booms, i)
        end
    end
    local x, y, z = try("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
    if type(x) == "number" and not water_tested then
        test_water(x, y, z)
    end
    if type(x) ~= "number" or not boom_within(-1, x, y, z, BOOM_RANGE) then
        return
    end
    if not listen() then
        return
    end
    for kind, size in pairs(BOOM_SIZE) do
        if boom_within(kind, ear_x, ear_y, ear_z, BOOM_RANGE) then
            local bx, by, bz, d = boom_place(kind)
            local known = false
            for _, b in ipairs(booms) do
                -- One wreck often gives several explosions at once: one boom is enough.
                if (b.x - bx) ^ 2 + (b.y - by) ^ 2 + (b.z - bz) ^ 2 < (15 + d * 0.03) ^ 2 then
                    known = true
                    b.seen = clock
                    b.size = math.max(b.size, size)
                    b.wreck = b.wreck or kind == 6 or kind == 56
                    break
                end
            end
            if not known then
                local b = { x = bx, y = by, z = bz, size = size, seen = clock, at = clock + boom_delay(d),
                    wreck = kind == 6 or kind == 56, rocket = kind == 38 and clock - (menu.rocket_at or -99) < 12 }
                booms[#booms + 1] = b
                if #waiting_booms < 12 then
                    waiting_booms[#waiting_booms + 1] = b
                end
                boom_count = boom_count + 1
                if boom_count <= 25 or boom_count % 25 == 0 then
                    log(string.format("explosion %d: type %d at %.0f m, heard after %.1f s", boom_count, kind, d, boom_delay(d)))
                end
            end
        end
    end
end

-- Fast guns: if the game only says "is shooting" and shows no bullets, keep the rhythm going.
local RHYTHM = { drx = 0.1, m4x = 0.085, akx = 0.1, smgx = 0.075, p90x = 0.067 }
inherit(RHYTHM)

-- Bullets that fly past the player: a crack when faster than sound.
local CRACK = 0.6 -- loudness, 0 is off
local CRACK_CHANCE = 0.35 -- not every bullet comes close
local CRACKS = { drx = 1, m4x = 1, akx = 1, br7x = 1, sn308 = 1, barrhd = 1, p90x = 1, magx = 0.8, deagx = 0.8, glockhd = 0.5, smgx = 0.5 } -- how often it cracks
inherit(CRACKS)
local crack_last, crack_count = -1, 0

local function bullet_past(h, weapon, me)
    if CRACK <= 0 or ECHO_SET[weapon] == nil or clock - crack_last < 0.25 or math.random() > CRACK_CHANCE then
        return
    end
    if try("PED::IS_PED_IN_COMBAT", "h,h->b", h, me) ~= true then
        return
    end
    local x, y, z = coords(h)
    local px, py, pz = coords(me)
    local fx, fy = try("ENTITY::GET_ENTITY_FORWARD_VECTOR", "h->v3", h)
    if x == nil or px == nil or type(fx) ~= "number" or type(fy) ~= "number" then
        return
    end
    local dx, dy = px - x, py - y
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 6 or (dx * fx + dy * fy) / d < 0.8 or not listen() then
        return -- too close to hear it apart, or not turned towards the player
    end
    crack_last = clock
    -- Beside the head, on the left or the right of the bullet's path.
    local side = (if math.random() < 0.5 then -1 else 1) * (0.7 + 2.5 * math.random())
    local cx, cy, cz = ear_x - dy / d * side, ear_y + dx / d * side, ear_z + 0.3
    local loud = VOLUME * CRACK * (0.7 + 0.5 * math.random())
    local cracks = math.random() < (CRACKS[GUN_SET[weapon] or ""] or 0)
    if not cracks then
        return -- slower than sound: no crack
    end
    play(pick("zoef", if ALT_SOUNDS then 13 else 10), cx, cy, cz, loud, 8, 60, 4)
    crack_count = crack_count + 1
    if crack_count <= 8 or crack_count % 50 == 0 then
        log(string.format("bullet past you %d: %s, shooter at %.0f m", crack_count, "whizz", d))
    end
end

-- Guns on vehicles and sentry guns: the game uses its machine gun sounds for them, and those are silent.
menu.FLYER = 2.2 -- loudness of a helicopter gun of someone else; at 4 it pushes the rest of the game away
menu.DOOR_GUN = { [0x5AAE9333] = true } -- the machine gun in the door of a helicopter: sounds like the heavy gun on a car
menu.ROCKETS = { [0x750A50D2] = true, [0x4E585B87] = true }
local AIR, AIR_BEAT = 2, 0.12 -- guns on helicopters and planes: a roar, in overlapping pieces
local MOUNTED, MOUNTED_BEAT = 1, if ALT_SOUNDS then 0.116 else 0.095 -- our own number for them, and the seconds between two shots
local OWN_SOUND = { [0x7115D13A] = true, [0x1FEF3CBD] = true, [0x9A605B86] = true, [0xF591E1D5] = true } -- launchers and the taser keep the game's sound
local seen_kinds, seen_next = 0, 0
local function in_vehicle(h)
    return try("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", h, true, false, false) == true
end

local function in_aircraft(h)
    local car = try("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", h, false)
    if not valid(car) then
        return false
    end
    local model = try("ENTITY::GET_ENTITY_MODEL", "h->u64", car)
    return model ~= nil and (try("VEHICLE::IS_THIS_MODEL_A_HELI", "u64->b", model) == true
        or try("VEHICLE::IS_THIS_MODEL_A_PLANE", "u64->b", model) == true)
end

-- For the log: what the game tells about people in vehicles and unknown guns.
local function note(h, weapon, shooting, riding)
    local key = string.format("%08X %s %s", weapon, tostring(shooting), tostring(riding))
    if said[key] or seen_kinds >= 40 then
        return
    end
    seen_kinds = seen_kinds + 1
    local x, y, z = coords(h)
    local d = if x ~= nil then math.sqrt((x - ear_x) ^ 2 + (y - ear_y) ^ 2 + (z - ear_z) ^ 2) else -1
    local out, extra = buffer.create(16), "unknown"
    if riding then
        local ok, found = pcall(call, "WEAPON::GET_CURRENT_PED_VEHICLE_WEAPON", "h,buf->b", h, out)
        extra = if ok then tostring(found) .. string.format(" 0x%08X", buffer.readu32(out, 0)) else "no such function"
    end
    once(key, string.format("mounted check: weapon 0x%08X, shooting %s, in vehicle %s, %.0f m, vehicle gun %s", weapon, tostring(shooting), tostring(riding), d, extra))
end

-- The gun for a shot in a film scene when the game does not tell which one: the last one seen in the scene, or else the last one fired.
function menu.prop_gun(own)
    return own or menu.scene_gun or menu.last_gun or 0x5875B5DC
end
-- In a film scene: someone falls dead by a gun, and no shot was heard. Then it is played after all.
function menu.fallen(h, s, me)
    local dead = try("ENTITY::IS_ENTITY_DEAD", "h->b", h) == true or try("PED::IS_PED_FATALLY_INJURED", "h->b", h) == true
    local before = s.dead
    s.dead = dead
    if not dead or before ~= false then
        return
    end
    local cause = tonumber(try("PED::GET_PED_CAUSE_OF_DEATH", "h->u32", h)) or 0
    local quiet = clock - (menu.scene_heard or -9)
    log(string.format("film scene: someone falls dead, by 0x%08X (%s), last shot %.1f s ago", cause, tostring(GUN_SET[cause] or "no gun of ours"), math.min(quiet, 99)))
    if GUN_SET[cause] == nil or quiet < 0.7 then
        return
    end
    local by = try("PED::GET_PED_SOURCE_OF_DEATH", "h->h", h)
    if by == nil or not valid(by) or by == h then
        by = me
    end
    menu.scene_heard = clock
    shot(by, cause, if by == me then nil else "fall")
end

-- True when a bullet of this person left just now: the time since the last shot jumps back, or there are more bullets in the air.
function menu.fires(h, s)
    local since = tonumber(try("PED::TIME_SINCE_PED_LAST_SHOT", "h->f32", h))
    local flying = tonumber(try("PED::_GET_NUM_ACTIVE_BULLETS_FOR_PED", "h->u32", h))
    local by_time = since ~= nil and s.since ~= nil and since < s.since - 0.001
    local by_bullets = flying ~= nil and s.bullets ~= nil and flying > s.bullets and flying < 1000
    s.since, s.bullets = since, flying
    if (by_time or by_bullets) and (menu.fire_notes or 0) < 25 then
        menu.fire_notes = (menu.fire_notes or 0) + 1
        log(string.format("gunner fires: time %s (%.3f), bullets %s (%d), vehicle gun 0x%08X, hand 0x%08X, film scene %s", tostring(by_time), since or -1, tostring(by_bullets), flying or -1, s.gun_on or 0, weapon_of(h), tostring(menu.scene)))
    end
    return by_time or by_bullets
end

-- One other person. Counts bullets where the game shows them.
local function watch(h, s, me)
    local shooting = try("PED::IS_PED_SHOOTING", "h->b", h) == true
    if clock >= (s.look or 0) then
        s.look = clock + 0.5
        s.riding = in_vehicle(h)
        s.flying = s.riding and in_aircraft(h)
        s.gun_on = nil
        local held = weapon_of(h)
        if held == 0xD1882243 or held == 0xF2FB85F4 then
            local gun = try("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", h, 0)
            if valid(gun) and s.hushed ~= gun then
                s.hushed = gun
                try("AUDIO::_SET_ENTITY_AUDIO_EMITTER_ENABLED", "h,b->", gun, false)
            end
        end
        if s.riding then
            local out = buffer.create(16)
            if try("WEAPON::GET_CURRENT_PED_VEHICLE_WEAPON", "h,buf->b", h, out) == true then
                s.gun_on = buffer.readu32(out, 0)
            end
        end
        if s.riding and try("PED::IS_PED_IN_COMBAT", "h,h->b", h, me) == true then
            note(h, weapon_of(h), shooting, true)
        end
    end
    if s.riding then
        local fine, fires = pcall(menu.fires, h, s)
        if not fine then
            once("fires", "bullets of a gunner: " .. tostring(fires))
        elseif fires and not shooting then
            shooting = true
        end
        if s.gun_on ~= nil and clock >= (s.tell or 0) and (menu.watch_notes or 0) < 40 then
            s.tell, menu.watch_notes = clock + 2, (menu.watch_notes or 0) + 1
            log(string.format("gunner: vehicle gun 0x%08X, shooting %s, last shot %s s ago, %s bullets in the air, film scene %s", s.gun_on, tostring(shooting), tostring(s.since), tostring(s.bullets), tostring(menu.scene)))
        end
    end
    if menu.scene and s.gun_on ~= nil and (menu.gunner_notes or 0) < 40 then
        local note = string.format("0x%08X shooting %s", s.gun_on, tostring(shooting))
        if note ~= s.gunner_note then
            s.gunner_note = note
            menu.gunner_notes = (menu.gunner_notes or 0) + 1
            local gx, gy, gz = coords(h)
            log(string.format("film scene: gunner %s, aircraft %s, %.0f m, %d people seen", note, tostring(s.flying), if gx == nil then -1 else math.sqrt((gx - ear_x) ^ 2 + (gy - ear_y) ^ 2 + (gz - ear_z) ^ 2), #menu.crowd_now))
        end
    end
    if shooting or menu.scene then -- in a film scene a gun can lose bullets while the game does not call it shooting
        s.busy = clock
    end
    if s.busy == nil or clock - s.busy > 1 then
        s.shooting, s.clip, s.early, s.weapon = false, nil, -1, nil
        return
    end
    local weapon = weapon_of(h)
    local clip = clip_of(h)
    if menu.scene then
        if GUN_SET[weapon] ~= nil then
            s.gun, menu.scene_gun = weapon, weapon
        elseif shooting and not s.riding and ECHO_SET[weapon] == nil and not OWN_SOUND[weapon] then
            weapon, clip = menu.prop_gun(s.gun), nil -- the gun is only a prop of the scene: the last one we saw
        end
        -- For the log: what does the game tell about the people in a scene?
        if menu.scene_notes < 60 and (weapon ~= s.told_gun or (shooting and not s.told_shot)) and ((weapon ~= 0 and weapon ~= 0x5595784F) or shooting) then -- 0x5595784F: empty hands
            s.told_gun, s.told_shot = weapon, shooting or s.told_shot
            menu.scene_notes += 1
            log(string.format("film scene: someone with 0x%08X (%s), clip %s, shooting %s", weapon, tostring(GUN_SET[weapon] or "no gun of ours"), tostring(clip), tostring(shooting)))
        end
    end
    if GUN_SET[weapon] == nil and ECHO_SET[weapon] == nil and not OWN_SOUND[weapon] then
        if shooting then
            note(h, weapon, true, s.riding == true)
        end
        local rocket = s.gun_on ~= nil and menu.ROCKETS[s.gun_on] == true
        weapon, clip = if rocket then 0x1FEF3CBD elseif ALT_SOUNDS and s.flying and not menu.DOOR_GUN[s.gun_on or 0] then AIR else MOUNTED, nil
        -- Throwing an apple or a grenade also counts as shooting, for a moment and with empty hands.
        -- A mounted gun shoots on and on, so it only counts from a tenth of a second.
        if shooting then
            if clock - (s.burst_last or -9) > 0.5 then
                s.burst = clock
            end
            s.burst_last = clock
        end
        if not s.flying and not rocket and (s.burst == nil or clock - s.burst < menu.THROW) then
            s.weapon, s.clip, s.shooting = 0, nil, false
            return
        end
    end
    if s.weapon ~= nil and weapon ~= s.weapon then
        s.taken = clock
    end
    -- Someone behind a mounted gun shoots on and on while the gun in the hand stays full.
    if not shooting or clip ~= s.clip then
        s.full = clock
    elseif clock - (s.full or clock) > 0.4 then
        s.counts = false
    end
    local how = nil
    if weapon == s.weapon and clip ~= nil and s.clip ~= nil and clip < s.clip and s.clip - clip <= 3 then
        s.counts = true
        if clock - s.early > 0.15 then
            how = "bullet"
        end
        s.early = -1
    elseif shooting and not s.shooting and (clip == nil or clock - (s.taken or -9) > menu.TAKEN) then
        how = "start"
        s.early = clock
    elseif shooting and not s.counts then
        local beat = if weapon == MOUNTED then MOUNTED_BEAT elseif weapon == AIR then AIR_BEAT else RHYTHM[GUN_SET[weapon] or ""]
        if beat ~= nil and clock - s.last >= beat then
            how = "rhythm"
        end
    end
    s.weapon, s.clip, s.shooting = weapon, clip, shooting
    local steady = weapon == MOUNTED and s.flying
    menu.flyer = if steady then h else nil
    if steady then -- the game says it frame by frame, and at 35 frames that is uneven
        if shooting then
            s.hold = clock
        end
        how = if clock - (s.hold or -9) < 0.22 and clock - s.last >= MOUNTED_BEAT then "rhythm" else nil
    end
    if how ~= nil and clock - s.last >= MIN_GAP then
        s.last = if steady and clock - s.last < 2 * MOUNTED_BEAT then s.last + MOUNTED_BEAT else clock
        if menu.scene then
            menu.scene_shots = (menu.scene_shots or 0) + 1
            menu.scene_heard = clock
        end
        shot(h, weapon, how)
        if weapon == AIR or weapon == MOUNTED then
            once("mounted sound " .. weapon, "vehicle gun of someone else: " .. (if weapon == AIR then "fast gun (aircraft)" else "heavy gun") .. ", played " .. tostring(last_played))
        end
        bullet_past(h, weapon, me)
    end
end

-- The player's own guns on a jet, helicopter or other vehicle.
local NOT_A_GUN = { [0x750A50D2] = true, [0x4E585B87] = true } -- the rockets of the Buzzard keep the sound of the game
local ride = { look = -1, gun = nil, air = false, last = -1, clip = nil, still = 0, notes = 0, note = "" }
-- True when the player shoots with the gun of the vehicle, so not with the gun in the hand.
local function own_vehicle_gun(me, hand)
    if not ALT_SOUNDS then
        return false
    end
    if clock >= ride.look then
        ride.look = clock + 0.3
        ride.gun, ride.air = nil, false
        if in_vehicle(me) then
            ride.air = in_aircraft(me)
            local out = buffer.create(16)
            if try("WEAPON::GET_CURRENT_PED_VEHICLE_WEAPON", "h,buf->b", me, out) == true then
                ride.gun = buffer.readu32(out, 0)
            end
        end
    end
    if ride.gun == nil and not ride.air then
        ride.clip = nil
        return false
    end
    local shooting = try("PED::IS_PED_SHOOTING", "h->b", me) == true
    -- Without a known vehicle gun in the air: the hand gun loses bullets, the gun of the aircraft does not.
    local clip = clip_of(me)
    if clip ~= ride.clip then
        ride.clip, ride.still = clip, clock
    end
    local by_vehicle = ride.gun ~= nil or clock - ride.still > 0.4
    local mouse = vise.input.is_key_down(1) == true
    if shooting or mouse then
        local note = string.format("in vehicle: aircraft %s, vehicle gun %s, hand 0x%08X, shooting %s, mouse %s, by vehicle %s",
            tostring(ride.air), if ride.gun ~= nil then string.format("0x%08X", ride.gun) else "none", hand or 0, tostring(shooting), tostring(mouse), tostring(by_vehicle))
        if note ~= ride.note and ride.notes < 40 then
            ride.note, ride.notes = note, ride.notes + 1
            log(note)
        end
    end
    if not by_vehicle then
        return false
    end
    if NOT_A_GUN[ride.gun or 0] then
        -- The game's own launch is very soft: ours on top, once per rocket. It carries far, because you fly away from it.
        if shooting and not ride.rocket and clock - (menu.rocket_at or -99) > 0.2 then
            local x, y, z = coords(me)
            if x ~= nil and listen() then
                play(pick("rgraket_close", 4), x, y, z, VOLUME * GUNS * 1.5 * (0.94 + 0.12 * math.random()), 500, 1200, 5)
                ride.launches = (ride.launches or 0) + 1
                if ride.launches <= 10 then
                    log(string.format("rocket launch %d, played %s", ride.launches, tostring(last_played)))
                end
            end
        end
        if shooting then
            menu.rocket_at = clock
        end
    end
    ride.rocket = shooting
    local roar = ride.air and not menu.DOOR_GUN[ride.gun or 0]
    if shooting and not NOT_A_GUN[ride.gun or 0] and clock - ride.last >= (if roar then AIR_BEAT else MOUNTED_BEAT) then
        ride.last = clock
        shot(me, if roar then AIR else MOUNTED)
    end
    return ride.gun ~= nil or shooting
end

local me_weapon, me_clip, me_shooting, me_last = 0, nil, false, -1
local heard_early = -1 -- a shot already played before its bullet left the clip
-- Seconds: a throw is shorter than THROW, and so long after taking a gun only a bullet that leaves the clip counts,
-- because after a throw the last gun is back in the hand while the game still says "shooting".
menu.THROW, menu.TAKEN = 0.1, 0.25
local people, people_next = {}, 0
local state = {} -- per person: { shooting, last }

-- The words of the menu in the language of the game. The English text is the key: without a translation it stays English.
-- To add a language: copy the block of "fr", put the game's own code of the language, and translate the right side.
-- %s is filled in later: keep it. In "Check for updates" also keep "gta6-mods.fr.**" and "%s.**" as they are.
menu.WORDS = {
    fr = {
        ["Press %s to open Realistic Guns menu"] = "Appuie sur %s pour ouvrir le menu Realistic Guns",
        [" (silent)"] = " (muet)",
        ["Guns Sound by Back2Back"] = "Sons des armes par Back2Back",
        ["Left and right make all guns and explosions softer or louder. 100% is normal."] = "Gauche et droite baissent ou montent le son des armes et des explosions. 100 % est la valeur normale.",
        ["Normal volume (100%)"] = "Volume normal (100 %)",
        ["Puts the slider back to 100%."] = "Remet le volume à 100 %.",
        ["Original gun names"] = "Noms d'armes du jeu",
        ["On: the game's own gun names. Off: the real ones. The sounds stay."] = "Oui : les noms du jeu. Non : les vrais noms. Les sons ne changent pas.",
        ["Show version text"] = "Afficher la version",
        ["The small text at the bottom left, so you see that the mod works."] = "Le petit texte en bas à gauche, qui montre que le mod fonctionne.",
        ["On: shots bounce off the walls around you. Works right away."] = "Oui : les tirs résonnent sur les murs autour de toi. Effet immédiat.",
        ["Gun smoke"] = "Fumée des armes",
        ["On: smoke comes out of the barrel when you shoot, and for a moment after a long spray."] = "Oui : de la fumée sort du canon quand tu tires, et encore un moment après une longue rafale.",
        ["Quieter guns during dialogue"] = "Armes moins fortes pendant les dialogues",
        ["On: guns and explosions are a little softer while story characters talk in a mission."] = "Oui : les armes et les explosions sont un peu moins fortes quand les personnages parlent en mission.",
        ["Muffled guns with headphones"] = "Armes étouffées avec un casque",
        ["On: guns and explosions sound duller while you wear headphones or earbuds."] = "Oui : les armes et les explosions sont plus sourdes quand tu portes un casque ou des écouteurs.",
        ["Menu key: "] = "Touche du menu : ",
        ["Choose the menu key"] = "Choisis la touche du menu",
        ["Press the key that should open this menu.\nYou can use F1 to F4, Home, End, Delete, Page Up, Page Down and the numpad numbers."] = "Appuie sur la touche qui ouvrira ce menu.\nTouches possibles : F1 à F4, Début, Fin, Suppr, Page haut, Page bas et les chiffres du pavé numérique.",
        ["Cancel"] = "Annuler",
        ["Choose which key opens this menu."] = "Choisis la touche qui ouvre ce menu.",
        ["Get original guns back"] = "Remettre les armes d'origine",
        ["1. Close GTA.  2. Open Real Guns by Back2Back and click Get original guns back.  3. Start GTA again."] = "1. Ferme GTA.  2. Ouvre Real Guns by Back2Back et clique sur Get original guns back.  3. Relance GTA.",
        ["Shows how to put the original names and sounds back. Needs a restart."] = "Explique comment remettre les noms et les sons d'origine. Il faut relancer le jeu.",
        ["Check for updates"] = "Mises à jour",
        ["Because VISE doesn't allow auto updaters, you will have to check for updates yourself on **gta6-mods.fr.**\nYou are currently on version **%s.**"] = "VISE n'autorise pas les mises à jour automatiques : regarde toi-même sur **gta6-mods.fr.**\nTa version actuelle est la **%s.**",
        ["You are currently on version %s."] = "Ta version actuelle est la %s.",
        ["Close"] = "Fermer",
        ["Back to the game."] = "Retour au jeu.",
        ["Make the gun sounds softer, or get the original ones back."] = "Baisse le son des armes, ou remets les sons d'origine.",
        ["Volume: "] = "Volume : ",
        ["How loud the gun sounds are now. Press to go back to 100%."] = "Volume actuel des armes. Appuie pour revenir à 100 %.",
        ["Softer (-10%)"] = "Moins fort (-10 %)",
        ["Makes all gun sounds and explosions softer."] = "Baisse le son de toutes les armes et des explosions.",
        ["Louder (+10%)"] = "Plus fort (+10 %)",
        ["Makes them louder again, up to 100%."] = "Remonte le son, jusqu'à 100 %.",
        [" No restart needed."] = " Pas besoin de relancer le jeu.",
        ["On: small text at the bottom left with the version, so you see that the mod works. Off: no text."] = "Oui : un petit texte en bas à gauche avec la version, qui montre que le mod fonctionne. Non : pas de texte.",
        ["On: shots bounce off the walls around you."] = "Oui : les tirs résonnent sur les murs autour de toi.",
        ["On: smoke comes out of the barrel when you shoot."] = "Oui : de la fumée sort du canon quand tu tires.",
        ["The key that opens the sound menu, where you can choose another one. Press here to go back to %s."] = "La touche qui ouvre le menu des sons, où tu peux en choisir une autre. Appuie ici pour revenir à %s.",
        ["Get original guns name and sounds back"] = "Remettre les noms et les sons d'origine",
        ["Needs a restart: close GTA, open Real Guns by Back2Back, click Get original guns back, start GTA."] = "Il faut relancer le jeu : ferme GTA, ouvre Real Guns by Back2Back, clique sur Get original guns back, relance GTA.",
        ["Close GTA, open Real Guns by Back2Back, click the same button"] = "Ferme GTA, ouvre Real Guns by Back2Back, clique sur Get original guns back",
        ["Because VISE doesn't allow auto updaters, you will have to check for updates yourself on gta6-mods.fr. You are currently on version %s."] = "VISE n'autorise pas les mises à jour automatiques : regarde toi-même sur gta6-mods.fr. Ta version actuelle est la %s.",
        ["You are on version %s, check gta6-mods.fr"] = "Tu as la version %s, regarde sur gta6-mods.fr",
        ["Real Guns - version %s - %s: sound menu"] = "Real Guns - version %s - %s : menu des sons",
        ["END"] = "FIN",
        ["HOME"] = "DÉBUT",
        ["DELETE"] = "SUPPR",
        ["PAGE UP"] = "PAGE HAUT",
        ["PAGE DOWN"] = "PAGE BAS",
    },
}
menu.words = {}
function menu.t(text)
    return menu.words[text] or text
end
function menu.pick_language()
    local now = try("LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32") -- the hash of the code, like "fr"
    for code, words in pairs(menu.WORDS) do
        if type(now) == "number" and vise.joaat(code) == now % 0x100000000 then
            menu.words = words
            log("menu: language " .. code)
        end
    end
end

-- The first time in the game: the game's own notice (top left) says which key opens the menu. Once, never again.
menu.walked, menu.welcome_at, menu.welcome_tries = 0, 8, 0
function menu.welcome(dt)
    if try("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true then
        return
    end
    menu.walked = menu.walked + dt
    if menu.walked < menu.welcome_at then
        return
    end
    local kept_ok, kept = pcall(vise.storage.get, "welcomed")
    if kept_ok and kept == true then
        menu.welcomed = true
        return
    end
    menu.welcome_tries = menu.welcome_tries + 1
    menu.welcome_at = menu.walked + 15
    local ok, id, why = pcall(function()
        return require("ui_kit").notify(menu.t("Press %s to open Realistic Guns menu"):format(menu.key_name(menu.key)), { seconds = 10 })
    end)
    if ok and id then
        menu.welcomed = true
        pcall(vise.storage.set, "welcomed", true)
        log("welcome: shown")
    else
        menu.welcomed = menu.welcome_tries >= 5 -- next time the game starts it tries again
        log("welcome: not shown: " .. tostring(if ok then why else id))
    end
end

vise.on_tick(function(dt)
    clock = clock + dt
    menu.frames, menu.ticked = 0, vise.perf.now_ms()
    if #menu.held > 0 then
        pcall(menu.go_on)
    end
    if menu.tick ~= nil then
        pcall(menu.tick)
    end
    if menu.screen ~= nil then
        local fine, problem = pcall(menu.screen, dt)
        if not fine and menu.problem ~= problem then
            menu.problem = problem
            log("menu: " .. tostring(problem))
        end
    end
    if not vise.native.available() then
        return
    end
    local me = try("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(me) then
        return
    end
    if menu.build ~= nil then
        pcall(menu.build)
    end
    if not menu.welcomed then
        menu.welcome(dt)
    end

    local seen_ok, seen_problem = pcall(menu.situation, dt)
    if not seen_ok then
        once("situation", "film scenes and talking: " .. tostring(seen_problem))
    end
    local weapon = weapon_of(me)
    if menu.scene then
        local fires = try("PED::IS_PED_SHOOTING", "h->b", me) == true
        if (weapon ~= menu.my_gun or (fires and not menu.my_fire)) and (menu.my_notes or 0) < 15 then
            menu.my_notes = (menu.my_notes or 0) + 1
            log(string.format("film scene: you with 0x%08X (%s), clip %s, shooting %s", weapon, tostring(GUN_SET[weapon] or "no gun of ours"), tostring(clip_of(me)), tostring(fires)))
        end
        if fires and not menu.my_fire and GUN_SET[weapon] == nil and ECHO_SET[weapon] == nil and not OWN_SOUND[weapon] and clock - me_last >= MIN_GAP then
            me_last, menu.scene_heard = clock, clock
            shot(me, menu.prop_gun(nil))
        end
        menu.my_gun, menu.my_fire = weapon, fires
    else
        menu.my_gun, menu.my_fire = nil, false
    end
    if own_vehicle_gun(me, weapon) then
        me_clip, me_shooting = nil, false
    elseif GUN_SET[weapon] ~= nil or ECHO_SET[weapon] ~= nil then
        local clip = clip_of(me)
        local shooting = try("PED::IS_PED_SHOOTING", "h->b", me) == true
        local fired = false
        if weapon ~= me_weapon then
            menu.taken = clock
        end
        if weapon == me_weapon and clip ~= nil and me_clip ~= nil and clip < me_clip and me_clip - clip <= 3 then
            -- A bullet left the clip: a shot, unless it was already played below.
            fired = clock - heard_early > 0.15
            heard_early = -1
        elseif shooting and not me_shooting and clip ~= nil and not menu.scene and clock - (menu.taken or -9) <= menu.TAKEN then
            once("thrown", "thrown item: no shot played")
        elseif shooting and not me_shooting then
            fired = true
            heard_early = clock
        end
        if fired and clock - me_last >= MIN_GAP then
            me_last = clock
            if GUN_SET[weapon] ~= nil then
                menu.last_gun = weapon
            end
            menu.scene_heard = clock
            shot(me, weapon)
        end
        me_clip, me_shooting = clip, shooting
    else
        me_clip, me_shooting = nil, false
    end
    me_weapon = weapon
    apply_mute(me, weapon)
    clean_up()
    late_shots()
    late_echoes()
    late_rolls()
    if GUN_SET[weapon] ~= nil then
        menu.armed = clock
    end
    menu.safe(menu.late_bounces, dt)
    menu.safe(menu.scan, me)
    feel_place(me)
    feel_booms()

    if clock >= people_next or menu.changed then
        menu.changed = false
        people_next = clock + (if menu.scene then 0.25 else 0.5)
        people = if menu.scene then menu.scene_people(me) else nearby(me)
        if not menu.scene and menu.on_mission and #people < 12 then
            people = menu.scene_people(me)
        end
        menu.crowd_now = people
        if menu.on_mission and clock >= (menu.census or 0) and (menu.census_notes or 0) < 60 then
            menu.census, menu.census_notes = clock + 5, (menu.census_notes or 0) + 1
            local riders, armed = 0, 0
            for _, h in ipairs(people) do
                local s = state[h]
                if s ~= nil and s.riding then
                    riders += 1
                    armed += if s.gun_on ~= nil then 1 else 0
                end
            end
            log(string.format("people near: %d, in a vehicle %d, with a vehicle gun %d", #people, riders, armed))
        end
        local keep = {}
        for _, h in ipairs(people) do
            keep[h] = state[h] or { shooting = false, last = -1, early = -1 }
        end
        state = keep
    end
    for _, h in ipairs(people) do
        local s = state[h]
        if s ~= nil and valid(h) then
            watch(h, s, me)
            if menu.scene then
                menu.safe(menu.fallen, h, s, me)
            else
                s.dead = nil
            end
        end
    end
end)

vise.on_unload(function()
    if menu.close ~= nil then
        pcall(menu.close)
    end
    pcall(unmute_all)
end)

-- The menu: menu.key opens it, in the look of the pause menu. It is also in the VISE menu (Insert), Extensions & Custom Menus.
do
    local t = menu.t
    local function percent()
        return menu.volume .. "%" .. (if menu.volume == 100 then t(" (normal)") elseif menu.volume == 0 then t(" (silent)") else "")
    end
    local kept_ok, kept = pcall(vise.storage.get, "volume")
    if kept_ok and type(kept) == "number" and kept >= 0 and kept <= 100 then
        menu.volume = math.floor(kept / 5 + 0.5) * 5
    end
    local function change(value)
        menu.volume = math.clamp(math.floor(value + 0.5), 0, 100)
        pcall(vise.storage.set, "volume", menu.volume)
        log("menu: volume " .. menu.volume .. "%")
        if menu.relabel ~= nil then
            pcall(menu.relabel)
        end
        if menu.slider ~= nil then
            menu.slider.value = menu.volume
        end
    end
    -- The names are in real_guns.luau: that script hears this choice and changes them right away.
    local names_ok, names_kept = pcall(vise.storage.get, "original_names")
    menu.original_names = names_ok and names_kept == true
    local function change_names(value)
        menu.original_names = value == true
        pcall(vise.storage.set, "original_names", menu.original_names)
        pcall(vise.events.emit, "real_guns:names", { original = menu.original_names })
        log("menu: original gun names " .. (if menu.original_names then "on" else "off"))
        if menu.names_row ~= nil then
            menu.names_row.value = menu.original_names
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_toggle, menu.names_page, "names", menu.original_names)
        end
    end
    -- The small text at the bottom left.
    local label_ok, label_kept = pcall(vise.storage.get, "show_label")
    menu.show_label = SHOW_LABEL
    if label_ok and type(label_kept) == "boolean" then
        menu.show_label = label_kept
    end
    local function change_label(value)
        menu.show_label = value == true
        pcall(vise.storage.set, "show_label", menu.show_label)
        log("menu: version text " .. (if menu.show_label then "on" else "off"))
        if menu.label_row ~= nil then
            menu.label_row.value = menu.show_label
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_toggle, menu.names_page, "label", menu.show_label)
        end
    end
    -- The sound that comes back from the walls.
    local echo_ok, echo_kept = pcall(vise.storage.get, "wall_echo")
    if echo_ok and type(echo_kept) == "boolean" then
        menu.wall_echo = echo_kept
    end
    local function change_echo(value)
        menu.wall_echo = value == true
        menu.hush(0)
        pcall(vise.storage.set, "wall_echo", menu.wall_echo)
        log("menu: audio tracing " .. (if menu.wall_echo then "on" else "off"))
        if menu.echo_row ~= nil then
            menu.echo_row.value = menu.wall_echo
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_toggle, menu.names_page, "wall_echo", menu.wall_echo)
        end
    end
    -- Softer while someone talks.
    local duck_ok, duck_kept = pcall(vise.storage.get, "duck")
    menu.duck = not (duck_ok and duck_kept == false)
    local function change_duck(value)
        menu.duck = value == true
        pcall(vise.storage.set, "duck", menu.duck)
        log("menu: softer while people talk " .. (if menu.duck then "on" else "off"))
        if menu.duck_row ~= nil then
            menu.duck_row.value = menu.duck
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_toggle, menu.names_page, "duck", menu.duck)
        end
    end
    -- Duller with headphones on.
    local phones_ok, phones_kept = pcall(vise.storage.get, "headphones")
    menu.phones = not (phones_ok and phones_kept == false)
    local function change_phones(value)
        menu.phones, menu.phones_next = value == true, 0
        pcall(vise.storage.set, "headphones", menu.phones)
        log("menu: duller with headphones " .. (if menu.phones then "on" else "off"))
        if menu.phones_row ~= nil then
            menu.phones_row.value = menu.phones
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_toggle, menu.names_page, "headphones", menu.phones)
        end
    end
    -- The smoke is in real_guns_smoke.luau: that script hears this choice and changes right away.
    local smoke_ok, smoke_kept = pcall(vise.storage.get, "smoke")
    menu.smoke = not (smoke_ok and smoke_kept == false)
    local function change_smoke(value)
        menu.smoke = value == true
        pcall(vise.storage.set, "smoke", menu.smoke)
        pcall(vise.events.emit, "real_guns:smoke", { on = menu.smoke })
        log("menu: gun smoke " .. (if menu.smoke then "on" else "off"))
        if menu.smoke_row ~= nil then
            menu.smoke_row.value = menu.smoke
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_toggle, menu.names_page, "smoke", menu.smoke)
        end
    end
    -- The key that opens the menu. Only keys that nothing else uses: not the ones for playing, not F5 to F11
    -- (VODKA) and not Insert (VISE).
    menu.keys = {}
    for name in ("END HOME DELETE PAGEUP PAGEDOWN F1 F2 F3 F4 "
        .. "NUMPAD0 NUMPAD1 NUMPAD2 NUMPAD3 NUMPAD4 NUMPAD5 NUMPAD6 NUMPAD7 NUMPAD8 NUMPAD9"):gmatch("%S+") do
        menu.keys[#menu.keys + 1] = name
    end
    function menu.key_name(key)
        return t((key:gsub("^PAGE", "PAGE "):gsub("^NUMPAD", "NUMPAD ")))
    end
    menu.key = MENU_KEY
    local key_ok, key_kept = pcall(vise.storage.get, "menu_key")
    if key_ok and type(key_kept) == "string" and table.find(menu.keys, key_kept) ~= nil then
        menu.key = key_kept
    end
    local function change_key(key)
        menu.key = key
        pcall(vise.storage.set, "menu_key", key)
        log("menu: opens with " .. key)
        if menu.key_row ~= nil then
            menu.key_row.label = t("Menu key: ") .. menu.key_name(key)
        end
        if menu.names_page ~= nil then
            pcall(menu.names_page.set_label, menu.names_page, "menu_key", t("Menu key: ") .. menu.key_name(key))
        end
    end
    local function pressed(key)
        local ok, down = pcall(vise.input.just_pressed, key)
        return ok and down == true
    end
    -- The pages are made when the player is there: then the game can tell its language. The kits are loaded now.
    pcall(require, "ui_kit")
    pcall(require, "menu_bridge")
    function menu.build()
        menu.build = nil
        menu.pick_language()
        local page_ok, page_problem = pcall(function()
            local UI = require("ui_kit")
            local screen
            local slider = UI.slider(t("Volume"), { id = "guns_volume", min = 0, max = 100, step = 5, value = menu.volume, format = "%d", desc = t("Left and right make all guns and explosions softer or louder. 100% is normal.") }, change)
            local rows = {
                slider,
                UI.action(t("Normal volume (100%)"), function() change(100) end, { desc = t("Puts the slider back to 100%.") }),
                UI.toggle(t("Original gun names"), menu.original_names, change_names, { id = "guns_names", desc = t("On: the game's own gun names. Off: the real ones. The sounds stay.") }),
                UI.toggle(t("Show version text"), menu.show_label, change_label, { id = "guns_label", desc = t("The small text at the bottom left, so you see that the mod works.") }),
                UI.toggle("Audio Tracing Technology", menu.wall_echo, change_echo, { id = "guns_echo", desc = t("On: shots bounce off the walls around you. Works right away.") }),
                UI.toggle(t("Gun smoke"), menu.smoke, change_smoke, { id = "guns_smoke", desc = t("On: smoke comes out of the barrel when you shoot, and for a moment after a long spray.") }),
                UI.toggle(t("Quieter guns during dialogue"), menu.duck, change_duck, { id = "guns_duck", desc = t("On: guns and explosions are a little softer while story characters talk in a mission.") }),
                UI.toggle(t("Muffled guns with headphones"), menu.phones, change_phones, { id = "guns_headphones", desc = t("On: guns and explosions sound duller while you wear headphones or earbuds.") }),
                UI.action(t("Menu key: ") .. menu.key_name(menu.key), function()
                    menu.choosing = UI.alert({ title = t("Choose the menu key"), body = t("Press the key that should open this menu.\nYou can use F1 to F4, Home, End, Delete, Page Up, Page Down and the numpad numbers."),
                        hints = { { "B", t("Cancel") } }, on_close = function() menu.choosing = nil end })
                end, { desc = t("Choose which key opens this menu.") }),
                -- A script cannot do this by itself: the game reads its own gun sounds only while it starts.
                UI.action(t("Get original guns back"), function()
                    UI.alert({ title = t("Get original guns back"), body = t("1. Close GTA.  2. Open Real Guns by Back2Back and click Get original guns back.  3. Start GTA again.") })
                end, { desc = t("Shows how to put the original names and sounds back. Needs a restart.") }),
                UI.action(t("Check for updates"), function()
                    local alert = UI.alert({ title = t("Check for updates"), body = t("Because VISE doesn't allow auto updaters, you will have to check for updates yourself on **gta6-mods.fr.**\nYou are currently on version **%s.**"):format(VERSION) })
                    -- Only the site and the version number in pink. The game shows it much lighter than these numbers, so they are strong.
                    local Draw, pink = require("ui_kit_draw"), { 255, 78, 112, 1 }
                    local draw_alert = alert.draw
                    alert.draw = function(self, on_top)
                        local text = Draw.text
                        Draw.text = function(word, x, y, opts)
                            if opts ~= nil and (word == "gta6-mods.fr." or word == VERSION .. ".") then
                                opts.color = pink
                            end
                            return text(word, x, y, opts)
                        end
                        local ok, problem = pcall(draw_alert, self, on_top)
                        Draw.text = text
                        if not ok then
                            error(problem)
                        end
                    end
                end, { desc = t("You are currently on version %s."):format(VERSION) }),
                UI.action(t("Close"), function() UI.close_all() end, { desc = t("Back to the game.") }),
            }
            screen = UI.page({ title = t("Guns Sound by Back2Back"), tabs = { { name = t("Volume"), rows = rows } } })
            -- The game draws only so many letters at once and drops the last ones. So the page is not drawn under a pop-up.
            local draw_page = screen.draw
            screen.draw = function(self, on_top)
                if on_top ~= false then
                    return draw_page(self, on_top)
                end
                return nil
            end
            menu.slider = screen:list().rows[1] -- the kit keeps its own copy of the row
            menu.names_row = screen:list().rows[3]
            menu.label_row = screen:list().rows[4]
            menu.echo_row = screen:list().rows[5]
            menu.smoke_row = screen:list().rows[6]
            menu.duck_row = screen:list().rows[7]
            menu.phones_row = screen:list().rows[8]
            menu.key_row = screen:list().rows[9]
            -- Not in the shared Mods list of the kit: that always opens with F7, also when another key is chosen here,
            -- and F7 is first person in VODKA.
            menu.screen = function(dt)
                UI.tick(dt)
                if menu.choosing == nil then
                    if pressed(menu.key) then
                        UI.toggle_open(screen)
                    end
                    return
                end
                for _, key in ipairs(menu.keys) do
                    if pressed(key) then
                        change_key(key)
                        menu.choosing:close()
                        menu.choosing = nil
                        return
                    end
                end
            end
            menu.close = UI.close_all
        end)
        log(if page_ok then "slider menu ready, key " .. menu.key else "no slider menu here: " .. tostring(page_problem))
        local ok, problem = pcall(function()
            local bridge = require("menu_bridge").new()
            local page = bridge:add_menu("back2back_guns_sound", t("Guns Sound by Back2Back"), t("Make the gun sounds softer, or get the original ones back."))
            local function title()
                return t("Volume: ") .. percent()
            end
            menu.relabel = function() page:set_label("volume", title()) end
            local set = change
            page:add_action("volume", title(), t("How loud the gun sounds are now. Press to go back to 100%."), function() set(100) end)
            page:add_action("softer", t("Softer (-10%)"), t("Makes all gun sounds and explosions softer."), function() set(menu.volume - 10) end)
            page:add_action("louder", t("Louder (+10%)"), t("Makes them louder again, up to 100%."), function() set(menu.volume + 10) end)
            menu.names_page = page
            page:add_toggle("names", t("Original gun names"), t("On: the game's own gun names. Off: the real ones. The sounds stay.") .. t(" No restart needed."), menu.original_names, change_names)
            page:add_toggle("label", t("Show version text"), t("On: small text at the bottom left with the version, so you see that the mod works. Off: no text.") .. t(" No restart needed."), menu.show_label, change_label)
            page:add_toggle("wall_echo", "Audio Tracing Technology", t("On: shots bounce off the walls around you.") .. t(" No restart needed."), menu.wall_echo, change_echo)
            page:add_toggle("smoke", t("Gun smoke"), t("On: smoke comes out of the barrel when you shoot.") .. t(" No restart needed."), menu.smoke, change_smoke)
            page:add_toggle("duck", t("Quieter guns during dialogue"), t("On: guns and explosions are a little softer while story characters talk in a mission.") .. t(" No restart needed."), menu.duck, change_duck)
            page:add_toggle("headphones", t("Muffled guns with headphones"), t("On: guns and explosions sound duller while you wear headphones or earbuds.") .. t(" No restart needed."), menu.phones, change_phones)
            page:add_action("menu_key", t("Menu key: ") .. menu.key_name(menu.key), t("The key that opens the sound menu, where you can choose another one. Press here to go back to %s."):format(menu.key_name(MENU_KEY)), function() change_key(MENU_KEY) end)
            -- A script cannot do this by itself: the game reads its own gun sounds only while it starts.
            page:add_action("original", t("Get original guns name and sounds back"), t("Needs a restart: close GTA, open Real Guns by Back2Back, click Get original guns back, start GTA."), function()
                page:set_label("original", t("Close GTA, open Real Guns by Back2Back, click the same button"))
                log("menu: asked how to get the original sounds back")
            end)
            page:add_action("updates", t("Check for updates"), t("Because VISE doesn't allow auto updaters, you will have to check for updates yourself on gta6-mods.fr. You are currently on version %s."):format(VERSION), function()
                page:set_label("updates", t("You are on version %s, check gta6-mods.fr"):format(VERSION))
            end)
            local next_sync = 0
            if not bridge:sync(true) then
                log("menu: not shown yet, trying again")
            end
            menu.tick = function()
                bridge:poll()
                if clock >= next_sync and bridge:is_dirty() then
                    next_sync = clock + 0.25
                    bridge:sync(false)
                end
            end
        end)
        log(if ok then "menu ready, volume " .. menu.volume .. "%" else "no menu here: " .. tostring(problem))
    end
end

-- After a pause every stopped sound goes on where it was. VISE cannot start a sound halfway, so the rest of
-- each sound is there as separate files: _t1 is the sound from 0.3 s on, _t2 from 0.7 s and so on.
menu.held, menu.cuts = {}, { 0.3, 0.7, 1.2, 1.8, 2.6, 3.6, 5 }
function menu.go_on()
    for _ = 1, 4 do -- a few per frame, so that the game does not stutter
        local v = table.remove(menu.held)
        if v == nil then
            return
        end
        local best = 1
        for i, cut in ipairs(menu.cuts) do
            if math.abs(cut - v.at) < math.abs(menu.cuts[best] - v.at) then
                best = i
            end
        end
        local name = v.file:match("([%w_]+)%.wav$")
        if name ~= nil and not v.dull and #active < MAX_SOUNDS then -- the late pieces have no dull copy
            for i = best, math.max(1, best - 1), -1 do -- a short sound has no late piece
                local ok, id = pcall(vise.audio.play_at, "real_guns_tails/" .. name .. "_t" .. i .. ".opus", v.x, v.y, v.z,
                    { volume = v.volume, near = v.near, far = v.far })
                if ok and id ~= nil then
                    v.id, v.start, v.ends = id, clock - menu.cuts[i], clock + math.max(0.1, v.length - menu.cuts[i])
                    active[#active + 1] = v
                    menu.resumed = (menu.resumed or 0) + 1
                    break
                end
            end
        end
        if #menu.held == 0 then
            log("game goes on: " .. (menu.resumed or 0) .. " sounds go on")
            menu.resumed = 0
        end
    end
end

-- While the game is paused the scripts stand still, but the screen is still drawn: that shows a pause.
-- Our sounds would play on, so they stop here.
local function stop_on_pause()
    if menu.ticked == nil then
        return
    end
    menu.frames = menu.frames + 1
    if menu.frames < 8 or vise.perf.now_ms() - menu.ticked < 150 then
        return
    end
    menu.hush(0)
    if menu.frames == 8 or #active > 0 then
        local count = 0
        for i = #active, 1, -1 do
            local v = active[i]
            v.at = clock - v.start + (vise.perf.now_ms() - menu.ticked) / 1000 -- how far it had played
            if v.at < v.length then
                count = count + 1
                menu.held[#menu.held + 1] = v
            end
            pcall(vise.audio.stop, v.id)
            table.remove(active, i)
        end
        if count > 0 then
            log("game paused: stopped " .. count .. " sounds")
        end
    end
end

-- Small text at the bottom left, so you can see that the mod is loaded.
vise.ui.on_hud(function()
    pcall(stop_on_pause)
    if not menu.show_label then
        return
    end
    local _, height = vise.ui.viewport_size()
    if type(height) ~= "number" or height <= 0 then
        return
    end
    local text = menu.t("Real Guns - version %s - %s: sound menu"):format(VERSION, menu.key_name(menu.key))
    local y = height - 20
    vise.ui.draw_text_px(13, y + 1, text, 13, 0, 0, 0, 0.7, 400, 0)
    vise.ui.draw_text_px(12, y, text, 13, 1, 1, 1, 0.75, 400, 0)
end)

log("loaded v" .. VERSION .. ": real sounds for all guns and explosions. " .. menu.key_name(menu.key) .. " = sound menu")
