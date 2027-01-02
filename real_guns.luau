-- Real Guns v0.1: real gun names. Tested with VODKA (GTA VI 1.0.2.1), should work on any port that has VISE. Offline story mode.
--
-- To change a name, edit its real name on the line below and save the file.
-- English and Simplified Chinese are supported. The game text is matched against the
-- English lists first and the Chinese lists second, and the real name is written in
-- the language the game is running in.
-- Chinese gun rows are { code, Chinese game name, real short name, old game long name, real long name }.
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

-- Simplified Chinese. The game name is the text the game shows when its language is
-- Chinese. The short name is shown for the item, the long name for the longer label.
-- A long name is only changed when the game still shows the old long name below.
local ZH_GUNS = {
    -- { code, name in the Chinese game, real short name, old game long name, real long name }
    [0x63701876] = { "公爵1922", "柯尔特 M1911", "公爵1922手枪", "柯尔特 M1911 手枪" },
    [0x29EB8AE0] = { "美景卡林加.50", "IMI 沙漠之鹰 .50", "卡林加.50手枪", "IMI 沙漠之鹰 .50 手枪" },
    [0x362C337E] = { "吉拉迪ES9", "伯莱塔 M9", "吉拉迪ES9手枪", "伯莱塔 M9 手枪" },
    [0xB46F4EFE] = { "吉拉迪ES18", "伯莱塔 93R", "吉拉迪ES18手枪", "伯莱塔 93R 手枪" },
    [0x5875B5DC] = { "克洛泽K17", "格洛克 17", "克洛泽K17手枪", "格洛克 17 手枪" },
    [0x58A6DAA2] = { "克洛泽K17 MCD", "格洛克 18", "克洛泽K17 MCD手枪", "格洛克 18 手枪" },
    [0x9FCAD864] = { "施拉姆DRX", "S&W M&P 2.0", "施拉姆DRX手枪", "S&W M&P 2.0 手枪" },
    [0xA0F6D6A7] = { "天蝎座尼珀.38", "陶鲁斯 PT 938", "尼珀.38手枪", "陶鲁斯 PT 938 手枪" },
    [0x63900E61] = { "公爵野马.357", "柯尔特蟒蛇 .357", "公爵野马.357左轮手枪", "柯尔特蟒蛇 .357 左轮手枪" },
    [0xB0942FB7] = { "霍克与立德.38", "S&W M10 .38", "霍克与立德.38左轮手枪", "S&W M10 .38 左轮手枪" },
    [0x796A1F2A] = { "霍克与立德摩根", "S&W M29", "霍克与立德摩根左轮手枪", "S&W M29 左轮手枪" },
    [0xA96D4140] = { "天蝎座阿库鲁斯", "陶鲁斯“狂暴猎手”", "天蝎座阿库鲁斯左轮手枪", "陶鲁斯“狂暴猎手” 左轮手枪" },
    [0x40C2BFB8] = { "沃瑟姆WCR1", "S&W M642", "WCR1紧凑型左轮手枪", "S&W M642 紧凑型左轮手枪" },
    [0x78F78BAD] = { "AdB PD-90", "FN P90", "PD-90冲锋枪", "FN P90 冲锋枪" },
    [0x5EA6E528] = { "BZI瓦特拉", "IMI Uzi", "瓦特拉冲锋枪", "IMI Uzi 冲锋枪" },
    [0x3B209582] = { "迪弗科技DSG", "B&T MP9", "迪弗科技DSG冲锋枪", "B&T MP9 冲锋枪" },
    [0x42A2194A] = { "施拉姆DW-9", "B&T APC9K", "施拉姆DW-9冲锋枪", "B&T APC9K 冲锋枪" },
    [0x9B877501] = { "冯·伏厄VF5", "HK MP5A3", "VF5冲锋枪", "HK MP5A3 冲锋枪" },
    [0xEDDA1BF8] = { "冯·伏厄VF5C", "HK MP5K", "VF5C冲锋枪", "HK MP5K 冲锋枪" },
    [0x241C85A2] = { "沃瑟姆W-10", "MAC-11", "W-10冲锋枪", "MAC-11 冲锋枪" },
    [0x817F229B] = { "掌武9型", "TEC-9", "9型冲锋枪", "TEC-9 冲锋枪" },
    [0xD20C3144] = { "AdB FRA", "FN FAL", "FRA突击步枪", "FN FAL 突击步枪" },
    [0x298D4E30] = { "公爵556", "柯尔特 M4A1", "公爵556突击步枪", "柯尔特 M4A1 突击步枪" },
    [0x1CDD313E] = { "希林格异教徒", "春田 Hellion", "异教徒突击步枪", "春田 Hellion 突击步枪" },
    [0x01B42DD9] = { "科兹洛夫雌鹿", "AK Draco", "科兹洛夫雌鹿突击步枪", "AK Draco 突击步枪" },
    [0x5DD5E66D] = { "科兹洛夫KZ-59", "AKM", "KZ-59突击步枪", "AKM 突击步枪" },
    [0xB371B958] = { "冯·伏厄VF-G1", "HK433", "VF-G1突击步枪", "HK433 突击步枪" },
    [0xE685E32F] = { "霍克与立德调停者", "鲁格 PC", "霍克与立德调停者步枪", "鲁格 PC 步枪" },
    [0xACBF3E81] = { "希林格M306", "春田 M14", "M306步枪", "春田 M14 步枪" },
    [0xCF339C0D] = { "希林格M306 TMR", "春田 Mk 14 EBR", "M306 TMR步枪", "春田 Mk 14 EBR 步枪" },
    [0x77080F3E] = { "沃瑟姆W-14", "鲁格 Mini-14", "W-14步枪", "鲁格 Mini-14 步枪" },
    [0x5694B416] = { "沃瑟姆W-22", "鲁格 10/22", "W-22小型猎用步枪", "鲁格 10/22 小型猎用步枪" },
    [0x73C0E6BD] = { "福穹金雀花425", "雷明顿 TAC-14", "金雀花425霰弹枪", "雷明顿 TAC-14 霰弹枪" },
    [0xF238661C] = { "福穹莫兰德850", "雷明顿 870", "莫兰德850霰弹枪", "雷明顿 870 霰弹枪" },
    [0x2E40179C] = { "吉拉迪AZ1200", "伯莱塔 A391", "吉拉迪AZ1200霰弹枪", "伯莱塔 A391 霰弹枪" },
    [0xA4C51AAE] = { "吉拉迪超级400", "伯奈利 M4", "吉拉迪超级400霰弹枪", "伯奈利 M4 霰弹枪" },
    [0x218CBD7D] = { "吉拉迪维罗", "伯莱塔 A391短型", "吉拉迪维罗霰弹枪", "伯莱塔 A391短型 霰弹枪" },
    [0x8A47693C] = { "古德温爆射管12", "SPAS-12", "爆射管12霰弹枪", "SPAS-12 霰弹枪" },
    [0x62315124] = { "科兹洛夫KVGA-12", "Saiga-12", "KVGA-12霰弹枪", "Saiga-12 霰弹枪" },
    [0x6EE185AC] = { "梅森与基恩远射", "伯莱塔 DT11", "梅森与基恩远射霰弹枪", "伯莱塔 DT11 霰弹枪" },
    [0xDD26FA33] = { "梅森与基恩短管", "伯莱塔 DT11截短型", "梅森与基恩短管霰弹枪", "伯莱塔 DT11截短型 霰弹枪" },
    [0x3A7F4DE1] = { "舒兹伯利漂泊者", "双管猎枪", "舒兹伯利漂泊者霰弹枪", "双管猎枪" },
    [0xF6A49C8C] = { "舒兹伯利流浪汉", "截短双管猎枪", "舒兹伯利流浪汉霰弹枪", "截短双管猎枪" },
    [0xF6F083A9] = { "美景FF-50", "猎豹 GM6 山猫", "FF-50狙击步枪", "猎豹 GM6 山猫 狙击步枪" },
    [0x2F824957] = { "美景FF-SR", "雷明顿 MSR", "FF-SR狙击步枪", "雷明顿 MSR 狙击步枪" },
    [0x13A8DC79] = { "福穹莱尔德350", "雷明顿 700", "莱尔德350狙击步枪", "雷明顿 700 狙击步枪" },
    [0x3DB03763] = { "舒兹伯利SM-69", "雷明顿 700 PSS", "SM-69狙击步枪", "雷明顿 700 PSS 狙击步枪" },
    [0xC4E9D4ED] = { "舒兹伯利SMS-01", "雷明顿 700 AICS", "SMS-01狙击步枪", "雷明顿 700 AICS 狙击步枪" },
    [0xD1882243] = { "AdB M350", "FN M249", "M350 LMG", "FN M249 轻机枪" },
    [0xF2FB85F4] = { "古德温LMG 6", "M60E6", "LMG 6机枪", "M60E6 机枪" },
    [0x7115D13A] = { "迪弗科技GLR40", "Milkor MGL", "GLR40发射器", "Milkor MGL 发射器" },
    [0x1FEF3CBD] = { "豪纳斯H-AT", "M72 LAW", "H-AT发射器", "M72 LAW 发射器" },
    [0x9A605B86] = { "希林格爆破者", "M79", "爆破者发射器", "M79 发射器" },
    [0xF591E1D5] = { "线圈电击枪", "TASER X26", "电击枪", "TASER X26 电击枪" },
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

-- Simplified Chinese brand line, keyed by the same text code as BRANDS.
local ZH_BRANDS = {
    -- { text code, brand in the Chinese game, real brands in Chinese }
    [0x2F756162] = { "公爵", "柯尔特" },
    [0x06A216BD] = { "美景军火", "IMI / 猎豹 / 雷明顿" },
    [0x3AA9EF96] = { "吉拉迪", "伯莱塔 / 伯奈利" },
    [0x247975D7] = { "克洛泽", "格洛克" },
    [0xF0322204] = { "施拉姆", "S&W / B&T" },
    [0xE1FD32E0] = { "天蝎座", "陶鲁斯" },
    [0xC46868A4] = { "霍克与立德", "S&W / 鲁格" },
    [0x2E304DF6] = { "沃瑟姆", "S&W / MAC / 鲁格" },
    [0x61C6EF2D] = { "比利时军械库", "FN" },
    [0x848F20FB] = { "波西米亚武器工业", "IMI" },
    [0xCC393D09] = { "迪弗科技", "B&T / Milkor" },
    [0xF52B6B10] = { "冯·伏厄", "HK" },
    [0xE39FFE2C] = { "掌武", "Intratec" },
    [0x9DCF0EA2] = { "希林格", "春田" },
    [0xC856ABDF] = { "科兹洛夫", "卡拉什尼科夫" },
    [0x322939ED] = { "福穹", "雷明顿" },
    [0x7C9988A1] = { "古德温", "Franchi / U.S. Ordnance" },
    [0x49B20F3C] = { "梅森与基恩", "伯莱塔" },
    [0xF8F8C23C] = { "舒兹伯利", "雷明顿" },
    [0xE62BE403] = { "豪纳斯工业", "Nammo" },
    [0x0EF7F5B4] = { "旋风", "TASER" },
}

-- Unique weapon variants found in the Chinese game (one-off probe).
-- Only these item codes are touched, and only the part of the name that is the weapon
-- is replaced; the unique prefix and any suffix stay as the game shows them.
-- { item code, weapon-name part in the game text, real short name }
local UNIQUE = {
    { 0x026F10C5, "ES9", "伯莱塔 M9" }, -- #3 Girardi ES9
    { 0x0369E5C7, "莱尔德350", "雷明顿 700" }, -- #46 Fortune & Son Laird 350
    { 0x0616263A, "调停者", "鲁格 PC" }, -- #28 Hawk & Little Mediator
    { 0x0A9F3C6B, "瓦特拉", "IMI Uzi" }, -- #15 BZI Vatra
    { 0x0BFAB262, "DSG", "B&T MP9" }, -- #16 Deever Tech DSG
    { 0x0CB1AC53, "W-22", "鲁格 10/22" }, -- #32 Wortham W-22
    { 0x0D6F81AE, "超级400", "伯奈利 M4" }, -- #36 Girardi Super400
    { 0x0DCC553C, "LMG 6", "M60E6" }, -- #50 Goodwin LMG 6
    { 0x0EB9AEDE, "K17 MCD", "格洛克 18" }, -- #6 Klose K17 MCD
    { 0x11A1B24A, "漂泊者", "双管猎枪" }, -- #42 Shrewsbury Drifter
    { 0x1CDB2CBB, "异教徒", "春田 Hellion" }, -- #24 Hillinger Heathen
    { 0x1EAC0CE3, "金雀花425", "雷明顿 TAC-14" }, -- #33 Fortune & Son Gorse 425
    { 0x1FFF4D15, "野马.357", "柯尔特蟒蛇 .357" }, -- #9 Duke Mustang .357
    { 0x20F85842, "DRX", "S&W M&P 2.0" }, -- #7 Schlamm DRX
    { 0x21C5830F, "DSG", "B&T MP9" }, -- #16 Deever Tech DSG
    { 0x24708D4A, "霍克与立德.38", "S&W M10 .38" }, -- #10 Hawk & Little .38
    { 0x2734929A, "瓦特拉", "IMI Uzi" }, -- #15 BZI Vatra
    { 0x2C65966E, "KZ-59", "AKM" }, -- #26 Kozlov KZ-59
    { 0x3761EB13, "WCR1", "S&W M642" }, -- #13 Wortham WCR1
    { 0x38065D83, "W-10", "MAC-11" }, -- #20 Wortham W-10
    { 0x3A6BBCFC, "尼珀.38", "陶鲁斯 PT 938" }, -- #8 Scorpio Nipper .38
    { 0x4024A027, "超级400", "伯奈利 M4" }, -- #36 Girardi Super400
    { 0x4B76ED28, "尼珀.38", "陶鲁斯 PT 938" }, -- #8 Scorpio Nipper .38
    { 0x4B9FC780, "阿库鲁斯", "陶鲁斯“狂暴猎手”" }, -- #12 Scorpio Akulus
    { 0x4C727943, "9型", "TEC-9" }, -- #21 Zhang Wu Type 9
    { 0x4CD636AC, "异教徒", "春田 Hellion" }, -- #24 Hillinger Heathen
    { 0x4E1CCD51, "K17", "格洛克 17" }, -- #5 Klose K17
    { 0x50B817D4, "莱尔德350", "雷明顿 700" }, -- #46 Fortune & Son Laird 350
    { 0x51D3A2E9, "卡林加.50", "IMI 沙漠之鹰 .50" }, -- #2 Fairview Kalinga .50
    { 0x520E3438, "K17", "格洛克 17" }, -- #5 Klose K17
    { 0x53371ED1, "DW-9", "B&T APC9K" }, -- #17 Schlamm DW-9
    { 0x555E2464, "W-10", "MAC-11" }, -- #20 Wortham W-10
    { 0x56D31B70, "野马.357", "柯尔特蟒蛇 .357" }, -- #9 Duke Mustang .357
    { 0x599A84FE, "ES9", "伯莱塔 M9" }, -- #3 Girardi ES9
    { 0x5E50E4E2, "W-14", "鲁格 Mini-14" }, -- #31 Wortham W-14
    { 0x619A96E0, "KZ-59", "AKM" }, -- #26 Kozlov KZ-59
    { 0x64572C77, "卡林加.50", "IMI 沙漠之鹰 .50" }, -- #2 Fairview Kalinga .50
    { 0x64C5A615, "K17", "格洛克 17" }, -- #5 Klose K17
    { 0x6856D78E, "VF5", "HK MP5A3" }, -- #18 Vom Feuer VF5
    { 0x6980D289, "W-14", "鲁格 Mini-14" }, -- #31 Wortham W-14
    { 0x6DBBEA37, "金雀花425", "雷明顿 TAC-14" }, -- #33 Fortune & Son Gorse 425
    { 0x6FF3DB61, "KZ-59", "AKM" }, -- #26 Kozlov KZ-59
    { 0x71500633, "W-10", "MAC-11" }, -- #20 Wortham W-10
    { 0x71CE2F14, "W-10", "MAC-11" }, -- #20 Wortham W-10
    { 0x73196453, "SM-69", "雷明顿 700 PSS" }, -- #47 Shrewsbury SM-69
    { 0x7334A196, "W-10", "MAC-11" }, -- #20 Wortham W-10
    { 0x79E5735B, "KVGA-12", "Saiga-12" }, -- #39 Kozlov KVGA-12
    { 0x7AC01354, "瓦特拉", "IMI Uzi" }, -- #15 BZI Vatra
    { 0x80CDCB78, "漂泊者", "双管猎枪" }, -- #42 Shrewsbury Drifter
    { 0x811509A3, "FF-50", "猎豹 GM6 山猫" }, -- #44 Fairview FF-50
    { 0x879291FC, "DW-9", "B&T APC9K" }, -- #17 Schlamm DW-9
    { 0x8BE3AA44, "流浪汉", "截短双管猎枪" }, -- #43 Shrewsbury Hobo
    { 0x92AC39DC, "维罗", "伯莱塔 A391短型" }, -- #37 Girardi Verro
    { 0x97E22C2F, "K17", "格洛克 17" }, -- #5 Klose K17
    { 0x9B775A81, "W-10", "MAC-11" }, -- #20 Wortham W-10
    { 0x9C1BF672, "LMG 6", "M60E6" }, -- #50 Goodwin LMG 6
    { 0x9D09B5D0, "卡林加.50", "IMI 沙漠之鹰 .50" }, -- #2 Fairview Kalinga .50
    { 0x9D587F85, "莱尔德350", "雷明顿 700" }, -- #46 Fortune & Son Laird 350
    { 0x9DA186B7, "VF5", "HK MP5A3" }, -- #18 Vom Feuer VF5
    { 0x9E7557A0, "K17 MCD", "格洛克 18" }, -- #6 Klose K17 MCD
    { 0x9F65ABB0, "VF-G1", "HK433" }, -- #27 Vom Feuer VF-G1
    { 0xA0BB0FA6, "莫兰德850", "雷明顿 870" }, -- #34 Fortune & Son Moreland 850
    { 0xA634A68B, "爆射管12", "SPAS-12" }, -- #38 Goodwin Comshot 12
    { 0xA9D4522F, "莫兰德850", "雷明顿 870" }, -- #34 Fortune & Son Moreland 850
    { 0xAB657CD9, "ES18", "伯莱塔 93R" }, -- #4 Girardi ES18
    { 0xB042CA80, "莱尔德350", "雷明顿 700" }, -- #46 Fortune & Son Laird 350
    { 0xB1AC303B, "尼珀.38", "陶鲁斯 PT 938" }, -- #8 Scorpio Nipper .38
    { 0xB45B016E, "霍克与立德.38", "S&W M10 .38" }, -- #10 Hawk & Little .38
    { 0xC40F3EC4, "瓦特拉", "IMI Uzi" }, -- #15 BZI Vatra
    { 0xC487DB86, "KZ-59", "AKM" }, -- #26 Kozlov KZ-59
    { 0xC8DB537A, "K17", "格洛克 17" }, -- #5 Klose K17
    { 0xCFE4614A, "阿库鲁斯", "陶鲁斯“狂暴猎手”" }, -- #12 Scorpio Akulus
    { 0xD1F59B29, "SM-69", "雷明顿 700 PSS" }, -- #47 Shrewsbury SM-69
    { 0xD6587A06, "霍克与立德.38", "S&W M10 .38" }, -- #10 Hawk & Little .38
    { 0xD6856F41, "M306 TMR", "春田 Mk 14 EBR" }, -- #30 Hillinger M306 TMR
    { 0xD7979F08, "流浪汉", "截短双管猎枪" }, -- #43 Shrewsbury Hobo
    { 0xD93F5080, "远射", "伯莱塔 DT11" }, -- #40 Mason & Keen Longshot
    { 0xDAE3171D, "雌鹿", "AK Draco" }, -- #25 Kozlov Hind
    { 0xDBCADD80, "W-22", "鲁格 10/22" }, -- #32 Wortham W-22
    { 0xDD6A1FB3, "霍克与立德.38", "S&W M10 .38" }, -- #10 Hawk & Little .38
    { 0xE0FB4976, "VF5", "HK MP5A3" }, -- #18 Vom Feuer VF5
    { 0xE2D331AF, "FRA", "FN FAL" }, -- #22 AdB FRA
    { 0xE2E00556, "VF5C", "HK MP5K" }, -- #19 Vom Feuer VF5C
    { 0xE467D276, "尼珀.38", "陶鲁斯 PT 938" }, -- #8 Scorpio Nipper .38
    { 0xE4E24E72, "KZ-59", "AKM" }, -- #26 Kozlov KZ-59
    { 0xE6E3A4E2, "短管", "伯莱塔 DT11截短型" }, -- #41 Mason & Keen Shortstraw
    { 0xE7A27CDF, "霍克与立德.38", "S&W M10 .38" }, -- #10 Hawk & Little .38
    { 0xE96513DC, "FF-SR", "雷明顿 MSR" }, -- #45 Fairview FF-SR
    { 0xEC0BDC6A, "KZ-59", "AKM" }, -- #26 Kozlov KZ-59
    { 0xEC552A26, "爆射管12", "SPAS-12" }, -- #38 Goodwin Comshot 12
    { 0xF1652289, "金雀花425", "雷明顿 TAC-14" }, -- #33 Fortune & Son Gorse 425
    { 0xF2ABAE5D, "SM-69", "雷明顿 700 PSS" }, -- #47 Shrewsbury SM-69
    { 0xF7D3F9B2, "9型", "TEC-9" }, -- #21 Zhang Wu Type 9
    { 0xF80BFC1E, "SMS-01", "雷明顿 700 AICS" }, -- #48 Shrewsbury SMS-01
    { 0xF823D5F4, "ES9", "伯莱塔 M9" }, -- #3 Girardi ES9
    { 0xFA45F3CF, "DRX", "S&W M&P 2.0" }, -- #7 Schlamm DRX
    { 0xFC3C459D, "莫兰德850", "雷明顿 870" }, -- #34 Fortune & Son Moreland 850
    { 0xFE7650AC, "AZ1200", "伯莱塔 A391" }, -- #35 Girardi AZ1200
    { 0xFFB3151D, "9型", "TEC-9" }, -- #21 Zhang Wu Type 9
}

-- Extra text labels that carry the same gun name (hunting card "best weapon" + copies + cheat).
-- Only a label whose current text is exactly the gun's game name is changed.
-- { label hash, gun number (the "no" column of the tables above) }
local EXTRA = {
    { 0x0C1415AE, 28 }, -- PROG_ACTIVITIES_HUNTING_STAT8_VAL5 霍克与立德调停者
    { 0x8281533F, 28 }, -- (no label) 霍克与立德调停者
    { 0x886E0E60, 31 }, -- PROG_ACTIVITIES_HUNTING_STAT8_VAL2 沃瑟姆W-14
    { 0x4994D721, 32 }, -- (no label) 沃瑟姆W-22
    { 0x92AD22DE, 32 }, -- PROG_ACTIVITIES_HUNTING_STAT8_VAL3 沃瑟姆W-22
    { 0x98D0ABAC, 34 }, -- (no label) 福穹莫兰德850
    { 0x39FBF17D, 47 }, -- PROG_ACTIVITIES_HUNTING_STAT8_VAL4 舒兹伯利SM-69
    { 0x3C9DFB73, 47 }, -- (no label) 舒兹伯利SM-69
    { 0x4D6B185B, 48 }, -- PROG_ACTIVITIES_HUNTING_STAT8_VAL1 舒兹伯利SMS-01
    { 0x01A92827, 52 }, -- (no label) 豪纳斯H-AT
    { 0xD0D87080, 52 }, -- PROG_CHEATS_COMBAT_08 豪纳斯H-AT
}

local RETRY_SECONDS = 10
local MAX_ROUNDS = 6

local call = vise.native.call

local function log(text)
    vise.log("[Real Guns] " .. text)
end

-- Compare without capitals, spaces or punctuation. Non-ASCII bytes (Chinese) are kept.
local PLAIN_STRIP = "[^%w" .. string.char(128) .. "-" .. string.char(255) .. "]"

local function plain(text)
    return (string.gsub(string.lower(text), PLAIN_STRIP, ""))
end

-- ASCII-only comparison, like the first version of this script.
local function ascii_plain(text)
    return (string.gsub(string.lower(text), "[^%w]", ""))
end

local function has_chinese(text)
    for i = 1, #text do
        local byte = string.byte(text, i)
        if byte ~= nil and byte >= 228 and byte <= 233 then
            return true
        end
    end
    return false
end

local function has_non_ascii(text)
    for i = 1, #text do
        local byte = string.byte(text, i)
        if byte ~= nil and byte >= 128 then
            return true
        end
    end
    return false
end

-- True when both texts are the same name, whatever the capitals, spaces or punctuation.
local function same(text, name)
    if type(text) ~= "string" or type(name) ~= "string" then
        return false
    end
    if text == name then
        return true
    end
    local other = plain(name)
    if other ~= "" and plain(text) == other then
        return true
    end
    -- Names with accents, like "Bohemia Zbraň Industries", may still match as before.
    -- Never do this for Chinese names (they would lose all their letters) or for plain
    -- ASCII names (Chinese text with the same ASCII letters must not match them).
    if not has_chinese(name) and has_non_ascii(name) then
        local ascii = ascii_plain(name)
        return ascii ~= "" and ascii_plain(text) == ascii
    end
    return false
end

local chinese_seen = false -- the game is showing Chinese text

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
    if has_chinese(text) then
        chinese_seen = true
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
local unique_done = {}
local extra_done = {}
local renamed = 0

local function remember()
    local list = {}
    for hash in pairs(owned) do
        list[#list + 1] = hash
    end
    pcall(vise.storage.set, "labels", list)
end

-- The real name for this text, in the language the game is running in.
local function real_name(text, gun)
    local zh = ZH_GUNS[gun[1]]
    if same(text, gun[2]) then
        if chinese_seen and zh ~= nil then
            return zh[2]
        end
        return gun[3]
    end
    if zh ~= nil and same(text, zh[1]) then
        return zh[2]
    end
    return nil
end

local function try_list(gun, list, notes)
    local hit = false
    for _, entry in ipairs(list) do
        local text = read_label(entry[1])
        if text ~= nil then
            notes[#notes + 1] = string.format('%s 0x%08X "%s"', entry[2], entry[1], string.sub(text, 1, 60))
            local real = real_name(text, gun)
            if real ~= nil then
                local ok, why = write_label(entry[1], real)
                if ok then
                    owned[entry[1]] = true
                    hit = true
                else
                    log("could not rename " .. real .. ": " .. tostring(why))
                end
            end
        end
    end
    return hit
end

-- The game also has a longer name, like "KZ-59 Assault Rifle", often without the brand.
local LONG_NAME = 0x00DCA6E6
local longer = 0
local uniques, unique_longer = 0, 0
local extras = 0

-- "KZ-59 Assault Rifle" -> "AK-47 Assault Rifle". Nil when the text doesn't start with the gun's own name.
local function long_name(text, old, new)
    -- Two brands are shortened here: "H&L Morgan Revolver", "MK Longshot Shotgun".
    text = string.match(text, "^H&L (.+)$") or string.match(text, "^MK (.+)$") or text
    -- The long name often leaves the brand out ("KZ-59", "WCR1", "金雀花425"), so try
    -- every suffix of the name that starts after a space or a non-ASCII character.
    local best, best_len = nil, 0
    for start = 1, #old do
        local byte = string.byte(old, start)
        local prev = if start > 1 then string.byte(old, start - 1) else 0
        local starts_char = byte < 128 or byte > 191
        local boundary = start == 1 or prev == 32 or (prev >= 128 and prev <= 191) or (byte >= 128 and prev < 128)
        if starts_char and boundary then
            local part = string.sub(old, start)
            if #part > best_len and string.sub(text, 1, #part) == part then
                local rest = string.sub(text, #part + 1)
                local first = string.byte(rest, 1)
                if first == nil or first == 32 or first >= 128 then
                    best, best_len = part, #part
                end
            end
        end
    end
    if best ~= nil then
        return new .. string.sub(text, best_len + 1)
    end
    return nil
end

-- Replace every plain occurrence of "part"; no Lua pattern is used.
local function replace_plain(text, part, replacement)
    if part == "" then
        return text
    end
    local out = {}
    local start = 1
    while true do
        local i, j = string.find(text, part, start, true)
        if i == nil then
            out[#out + 1] = string.sub(text, start)
            break
        end
        out[#out + 1] = string.sub(text, start, i - 1)
        out[#out + 1] = replacement
        start = j + 1
    end
    return table.concat(out)
end

local function rename_long(gun)
    local zh = ZH_GUNS[gun[1]]
    for _, entry in ipairs(from_localization(gun[1])) do
        local text = read_label(entry[1])
        if text ~= nil and not owned[entry[1]] then
            if entry[3] == LONG_NAME then
                local new = nil
                if chinese_seen and zh ~= nil then
                    -- The Chinese long name is written only when the game still shows the old one.
                    if same(text, zh[3]) then
                        new = zh[4]
                    end
                else
                    new = long_name(text, gun[2], gun[3])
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
        done[gun[1]] = true
        renamed = renamed + 1
        local zh = ZH_GUNS[gun[1]]
        if chinese_seen and zh ~= nil then
            log(zh[1] .. " -> " .. zh[2])
        else
            log(gun[2] .. " -> " .. gun[3])
        end
        rename_long(gun)
    elseif last_round then
        log("not found: " .. gun[2] .. " | texts: " .. (if #notes > 0 then table.concat(notes, "; ") else "none"))
    end
end

local branded = 0

local function rebrand(brand, last_round)
    local text = read_label(brand[1])
    local real = nil
    if text ~= nil then
        local zh = ZH_BRANDS[brand[1]]
        if same(text, brand[2]) then
            real = if chinese_seen and zh ~= nil then zh[2] else brand[3]
        elseif zh ~= nil and same(text, zh[1]) then
            real = zh[2]
        end
    end
    if real ~= nil then
        local ok, why = write_label(brand[1], real)
        if ok then
            owned[brand[1]] = true
            done[brand[1]] = true
            branded = branded + 1
            return
        end
        log("could not change brand " .. real .. ": " .. tostring(why))
    elseif last_round then
        log("brand not found: " .. brand[2] .. " | text: " .. tostring(text))
    end
end

-- Unique weapon variants. Only the listed item codes are touched, and only the part of
-- the name that is the weapon (for example "W-10") is replaced; the unique prefix and
-- any suffix stay as the game shows them.
local function rename_unique(entry, last_round)
    if not chinese_seen then
        return false
    end
    local hash, part, short = entry[1], entry[2], entry[3]
    local text = read_label(hash)
    if text == nil then
        if last_round then
            log(string.format("unique not found: 0x%08X", hash))
        end
        return false
    end
    if string.find(text, part, 1, true) == nil then
        if last_round then
            log(string.format("unique kept: %s (0x%08X): no %s", text, hash, part))
        end
        return false
    end
    local new_text = replace_plain(text, part, short)
    local ok, why = write_label(hash, new_text)
    if not ok then
        log(string.format("could not rename unique 0x%08X: %s", hash, tostring(why)))
        return false
    end
    owned[hash] = true
    unique_done[hash] = true
    uniques = uniques + 1
    log("unique: " .. text .. " -> " .. new_text)
    -- The variant's own long name (type 0x00DCA6E6) uses the same name part, when it has one.
    for _, loc in ipairs(from_localization(hash)) do
        if not owned[loc[1]] and loc[3] == LONG_NAME then
            local long_text = read_label(loc[1])
            if long_text ~= nil and string.find(long_text, part, 1, true) ~= nil then
                local new_long = replace_plain(long_text, part, short)
                local ok_long, why_long = write_label(loc[1], new_long)
                if ok_long then
                    owned[loc[1]] = true
                    unique_longer = unique_longer + 1
                    log("unique long: " .. long_text .. " -> " .. new_long)
                else
                    log(string.format("could not rename unique long 0x%08X: %s", loc[1], tostring(why_long)))
                end
            elseif last_round and long_text ~= nil then
                log(string.format("unique long kept: %s (0x%08X): no %s", long_text, loc[1], part))
            end
        end
    end
    return true
end

-- Extra labels (weaponspec / weaponpreset / weaponrecipe ...) that show the same gun name.
-- Only a label whose current text is exactly the gun's game name is changed.
local function rename_extra(entry, last_round)
    local hash, no = entry[1], entry[2]
    local gun = GUNS[no]
    if gun == nil then
        return false
    end
    if owned[hash] then
        extra_done[hash] = true
        return false
    end
    local text = read_label(hash)
    if text == nil then
        if last_round then
            log(string.format("extra not found: 0x%08X", hash))
        end
        return false
    end
    local new = nil
    if chinese_seen then
        local zh = ZH_GUNS[gun[1]]
        if zh ~= nil and same(text, zh[1]) then
            new = zh[2]
        end
    else
        if same(text, gun[2]) then
            new = gun[3]
        end
    end
    if new == nil then
        if last_round then
            log(string.format("extra kept: 0x%08X | %s", hash, text))
        end
        return false
    end
    local ok, why = write_label(hash, new)
    if ok then
        owned[hash] = true
        extra_done[hash] = true
        extras = extras + 1
        return true
    end
    log(string.format("could not rename extra 0x%08X: %s", hash, tostring(why)))
    return false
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
    owned, done, unique_done, extra_done = {}, {}, {}, {}
    renamed, longer, branded, uniques, unique_longer, extras = 0, 0, 0, 0, 0, 0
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
    local unique = UNIQUE[index - #GUNS - #BRANDS]
    if unique ~= nil then
        if not chinese_seen then
            -- Unique variants use the Chinese short names; leave English games alone.
            index = #GUNS + #BRANDS + #UNIQUE + 1
            return
        end
        index = index + 1
        if not unique_done[unique[1]] then
            rename_unique(unique, round == MAX_ROUNDS)
        end
        return
    end
    local extra = EXTRA[index - #GUNS - #BRANDS - #UNIQUE]
    if extra ~= nil then
        index = index + 1
        if not extra_done[extra[1]] then
            rename_extra(extra, round == MAX_ROUNDS)
        end
        return
    end
    remember()
    log(string.format("round %d: %d of %d guns have their real name, %d of %d brands, %d long names", round, renamed, #GUNS, branded, #BRANDS, longer))
    if chinese_seen then
        log(string.format("round %d: %d of %d unique weapons have their real name, %d unique long names", round, uniques, #UNIQUE, unique_longer))
    end
    log(string.format("extra: %d of %d labels", extras, #EXTRA))
    if (renamed == #GUNS and branded == #BRANDS and extras == #EXTRA and (not chinese_seen or uniques == #UNIQUE)) or round >= MAX_ROUNDS then
        finished = true
        return
    end
    index, round, wait = 1, round + 1, RETRY_SECONDS
end)

log("loaded: " .. #GUNS .. " guns on the list")
log("loaded: " .. #UNIQUE .. " unique weapons on the list")
log("loaded: " .. #EXTRA .. " extra labels on the list")
