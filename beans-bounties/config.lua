Config = Config or {}

-- 🕒 Job cooldowns and timers
Config.CoolDown = 100 * 1000 -- 100 seconds cooldown between jobs
Config.CallTimer = {min = 10 * 1000, max = 180 * 1000} -- Random between 10–180 seconds

Config.StartPed = "a_m_m_tranvest_01"
Config.StartPedLocation = vector4(157.53, -3010.04, 7.03, 255.74)

Config.Phone = 'lb-phone'

Config.RequiredItem = 'water_bottle'
Config.BountyItem = 'advancedlockpick'
Config.RareDropItem = 'goldbar' -- or any item in your ox_inventory
Config.RareDropChance = 5 -- % chance (0-100)

Config.RequiredXP = {
    name = 'heist',   -- XP type
    level = 1         -- Minimum level required
}

-- 📍 Mission zones
Config.Locations = {
[1] = {
    SpawnGoons = true,
    TargetLocations = vector4(127.9, -1055.5, 29.2, 160.0),
    GoonLocations = {
        vector4(133.092, -1058.191, 29.192, 127.760),
        vector4(125.696, -1054.803, 29.192, 144.091),
        vector4(124.238, -1052.744, 29.192, 180.273),
        vector4(124.248, -1056.144, 29.192, 180.039)
    },
    BountyPay = {min = 9500, max = 12000}
},
[2] = {
    SpawnGoons = true,
    TargetLocations = vector4(-710.576, -910.743, 19.216, 169.999),
    GoonLocations = {
        vector4(-713.410, -910.271, 19.216, 172.004),
        vector4(-717.157, -910.491, 19.216, 192.844),
        vector4(-717.196, -913.981, 19.216, 257.012),
    },
    BountyPay = {min = 9000, max = 11500}
},
[3] = {
    SpawnGoons = true,
    TargetLocations = vector4(1210.5, -1258.8, 35.4, 185.0),
    GoonLocations = {
        vector4(1210.414, -1261.077, 35.227, 177.884),
        vector4(1206.927, -1256.982, 35.227, 172.564),
        vector4(1208.922, -1250.382, 35.227, 183.595),
        vector4(1203.607, -1261.273, 35.227, 168.192)
    },
    BountyPay = {min = 9500, max = 12500}
},
[4] = {
    SpawnGoons = true,
    TargetLocations = vector4(435.0, -646.0, 28.7, 250.0),
    GoonLocations = {
        vector4(432.581, -645.641, 28.725, 75.331),
        vector4(430.738, -640.427, 28.507, 43.515),
        vector4(431.685, -645.922, 28.500, 182.399),
        vector4(433.464, -652.291, 28.747, 164.710)
    },
    BountyPay = {min = 8500, max = 11500}
},
[5] = {
    SpawnGoons = true,
    TargetLocations = vector4(-1303.0, -392.5, 36.6, 90.0),
    GoonLocations = {
        vector4(-1310.379, -392.600, 36.696, 10.336),
        vector4(-1307.114, -390.640, 36.696, 100.975),
        vector4(-1305.055, -396.043, 36.696, 31.338),
        vector4(-1313.565, -393.693, 36.696, 339.247)
    },
    BountyPay = {min = 9000, max = 12000}
},
[6] = {
    SpawnGoons = true,
    TargetLocations = vector4(2478.893, 4117.463, 38.050, 260.222),
    GoonLocations = {
        vector4(2479.198, 4119.318, 38.041, 260.234),
        vector4(2479.097, 4116.284, 38.059, 205.076),
        vector4(2475.115, 4116.959, 38.062, 289.465),
        vector4(2476.747, 4121.857, 38.026, 287.839)
    },
    BountyPay = {min = 8000, max = 11000}
},
[7] = {
    SpawnGoons = true,
    TargetLocations = vector4(-1100.086, -1682.017, 4.458, 121.703),
    GoonLocations = {
        vector4(-1100.181, -1676.998, 4.471, 123.337),
        vector4(-1097.340, -1685.876, 4.430, 212.949),
        vector4(-1099.873, -1687.569, 4.352, 109.541),
        vector4(-1105.206, -1683.094, 4.314, 41.522)
    },
    BountyPay = {min = 9500, max = 12500}
},

}



-- 🎯 Random target ped models
Config.TargetPeds = {
    `a_m_m_afriamer_01`,
    `a_m_m_bevhills_01`,
    `a_m_m_business_01`,
    `a_m_m_skater_01`,
    `a_m_m_mexlabor_01`,
    `a_m_m_eastsa_01`,
}


-- 🥷 Goon settings
Config.GoonHealth = 100
Config.GoonArmor = 200
Config.GoonWeapon = `weapon_microsmg`
Config.GoonAccuracy = 80

-- 👥 Goon ped models
Config.GoonPeds = {
    `a_f_m_beach_01`,
    `a_f_m_bodybuild_01`,
    `a_f_m_fatcult_01`,
}

-- 📛 Target name pool
Config.TargetNames = {
    'Duffy', 
    'Richochet', 
    'Blindbomb', 
    'Farmer Nik',
    'Eve', 
    'JB', 
    'Fire Ninja', 
    'Crayyzi',
    'Warlord', 
    'Vybze', 
    'Aeronin', 
    'GhostCode', 
    'MJDP'
}


-- 🔍 Crime reasons (randomly shown on item metadata)
Config.WantedFor = {
    'L Rizz',
    'faded than a ho',
    'Being a Dick'
}

-- 🛡️ Gang XP settings
Config.GangXPOnCollect = {
    amount = 10,        -- XP per collection
    skipDaily = false   -- bypass daily XP cap
}

-- 📈 Player XP (Pickle)
Config.EnablePickleXP = true
Config.PickleXPType = 'heist'
Config.PickleXPAmt = 100
Config.LevelMultipliers = {
    [1] = 1.0,
    [2] = 1.1,
    [3] = 1.2,
    [4] = 1.4,
    [5] = 1.6,
    [6] = 1.8,
    [7] = 2.0,
    -- Add more as needed
}
Config.DefaultMultiplier = 1.0

