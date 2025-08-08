local data = {}
local Guards = {}
local HasJob = false
local alerted = false
local InRange = false
local InTargetZone = false
local CanCollect = false
local CheckPed = false
local TargetZone
local TargetPed, TargetBlip


local function LoadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
end

function CheckInMsg()
    Wait(6000)

    local sender = "Anonymous"
    local subject = "Help: Find him"
    local message = "Hello %s, Kill that mf %s!"

    TriggerServerEvent('beans-bounties:server:SendPhoneMail', TargetName, sender, subject, message)

    Wait(10000)
    AcceptContract()
end




local function TalkToAgent()
    lib.callback('beans-bounties:coolc', false, function(isCooldown)
        if not isCooldown then
            TriggerEvent('animations:client:EmoteCommandStart', {"argue"})

            lib.progressBar({
                duration = 5000,
                label = "Wow she's a yapper",
                useWhileDead = false,
                canCancel = true,
                disable = { car = true, move = true, mouse = false, combat = true },
            })

            Wait(500)
            TargetName = Config.TargetNames[math.random(#Config.TargetNames)]

            lib.notify({ title = 'Anonymous', description = "One sec, I'll send the info...", type = 'inform' })
            CheckInMsg()
            TriggerEvent('animations:client:EmoteCommandStart', {"c"})
            TriggerServerEvent("beans-bounties:server:coolout")
            HasJob = true
        else
            lib.notify({ title = "Don't ask", description = "I'm good for now..", type = 'error' })
        end
    end)
end




local HasSpawnedStartPed = false
local StartPed = nil

local StartZone = lib.zones.sphere({
    coords = vec3(Config.StartPedLocation.x, Config.StartPedLocation.y, Config.StartPedLocation.z),
    radius = 30.0,
    debug = false,

    onEnter = function()
        if HasSpawnedStartPed then return end

        local pedModel = Config.StartPed
        lib.requestModel(pedModel)

        StartPed = CreatePed(0, pedModel, Config.StartPedLocation.x, Config.StartPedLocation.y, Config.StartPedLocation.z - 1.0, Config.StartPedLocation.w, false, true)
        FreezeEntityPosition(StartPed, true)
        SetEntityInvincible(StartPed, true)
        SetBlockingOfNonTemporaryEvents(StartPed, true)

        exports.ox_target:addLocalEntity(StartPed, {
    {
        icon = 'fas fa-circle',
        label = 'Um Hello?',
        canInteract = function()
            return not HasJob
        end,
        onSelect = function()
            lib.callback('beans-bounties:hasItem', false, function(hasItem)
                if not hasItem then
                    lib.notify({
                        title = 'Missing Item',
                        description = 'You don’t have what I need...',
                        type = 'error'
                    })
                    return
                end

                lib.callback('beans-bounties:hasXPLevel', false, function(hasLevel)
                    if hasLevel then
                        TalkToAgent()
                    else
                        lib.notify({
                            title = 'Wow',
                            description = ('Do I know you?'),
                            type = 'error'
                        })
                    end
                end)
            end, Config.RequiredItem)
        end
    },
    {
        icon = 'fas fa-coins',
        label = 'Collect Coins',
        canInteract = function()
            return CanCollect
        end,
        onSelect = function()
            TriggerServerEvent('beans-bounties:server:CollectPay', data)
        end
    },
})


        HasSpawnedStartPed = true
    end,

    onExit = function()
        if DoesEntityExist(StartPed) then
            DeletePed(StartPed)
            StartPed = nil
            HasSpawnedStartPed = false
        end
    end
})



function AcceptContract()
    data = Config.Locations[math.random(#Config.Locations)]
    local model = Config.TargetPeds[math.random(#Config.TargetPeds)]
    local targetpos = data.TargetLocations

    local name = TargetName
    local wantedFor = Config.WantedFor[math.random(#Config.WantedFor)]
    local bountyPrice = math.random(data.BountyPay.min, data.BountyPay.max)
    local lastSeen = GetStreetNameFromHashKey(GetStreetNameAtCoord(targetpos.x, targetpos.y, targetpos.z))

    -- Server: Send Contract Info
    TriggerServerEvent('beans-bounties:server:Contract', name, lastSeen, bountyPrice, wantedFor)
    GotContract = true

    -- Blip for radius
    TargetArea = AddBlipForRadius(targetpos.x, targetpos.y, targetpos.z, 150.0)
    SetBlipColour(TargetArea, 1)               -- Red (more visible than 80)
    SetBlipAlpha(TargetArea, 128)              -- Semi-transparent
    SetBlipHighDetail(TargetArea, true)        -- Draw at higher zoom levels
    SetBlipAsShortRange(TargetArea, false)     -- Always visible on map


    -- Notify player
    lib.notify({ title = 'Task', description = 'Search and kill the target.', type = 'inform' })

    -- Load target model
    LoadModel(model)

    -- Create ox_lib zone
    TargetZone = lib.zones.box({
        coords = vector3(targetpos.x, targetpos.y, targetpos.z),
        size = vec3(100.0, 100.0, 30.0),
        rotation = targetpos.w or 0.0,
        debug = false,

        onEnter = function()
            if InTargetZone then return end
            InTargetZone = true
            InRange = true
            RemoveBlip(TargetArea)

            SpawnTargetAndGoons(model, targetpos, data)
        end,

        onExit = function()
            -- You could notify on escape or cleanup
        end
    })

    -- Start tracking alert logic
    CreateThread(function()
        while InRange do
            local ped = PlayerPedId()
            if not TargetPed then break end
            local dist = #(GetEntityCoords(ped) - GetEntityCoords(TargetPed))

            if dist <= 35.5 and not alerted then
                alerted = true
                TaskTurnPedToFaceEntity(TargetPed, ped, 5500)
                Wait(1500)
                TaskSmartFleePed(TargetPed, ped, 1000.0, -1, true, true)

            elseif dist >= 200.0 and alerted then
                FailedMsg()
                break
            end

            Wait(1000)
        end
    end)
end

function SpawnTargetAndGoons(model, coords, data)
    TargetPed = CreatePed(0, model, coords.x, coords.y, coords.z - 1, 0.0, true, true)
    SetPedArmour(TargetPed, 300)
    SetPedMaxHealth(TargetPed, 500)
    SetPedSuffersCriticalHits(TargetPed, false)
    SetPedRelationshipGroupHash(TargetPed, `HATES_PLAYER`)
    TaskWanderStandard(TargetPed, 10.0, 10)

    TargetBlip = AddBlipForEntity(TargetPed)
    SetBlipSprite(TargetBlip, 439)
    SetBlipColour(TargetBlip, 1)
    SetBlipScale(TargetBlip, 0.65)
    SetBlipFlashes(TargetBlip, true)

    exports.ox_target:addLocalEntity(TargetPed, {
        {
            icon = 'fas fa-circle',
            label = 'Search Body',
            canInteract = function()
                return not CheckPed
            end,
            onSelect = Search
        }
    })

    if data.SpawnGoons then
        for _, loc in pairs(data.GoonLocations) do
            local goonHash = Config.GoonPeds[math.random(#Config.GoonPeds)]
            LoadModel(goonHash)

            local goon = CreatePed(0, goonHash, loc.x, loc.y, loc.z - 1, 0.0, true, true)
            table.insert(Guards, goon)
            TaskFollowToOffsetOfEntity(goon, TargetPed, 0.5, -1.0, 0.0, 5.0, -1, 1.0, true)
            GiveWeaponToPed(goon, Config.GoonWeapon, 250, false, true)
            SetPedArmour(goon, Config.GoonArmor)
            SetPedMaxHealth(goon, Config.GoonHealth)
            SetPedRelationshipGroupHash(goon, `HATES_PLAYER`)
        end
    end
end

RegisterNetEvent('beans-bounties:client:ResetCooldown', function()
    CanCollect = false 
    HasJob = false
    CheckPed = false
    TargetName = nil
    GotContract = false
    lib.notify({
        title = 'Bounties',
        description = 'Cooldown has been reset by an admin.',
        type = 'info'
    })
end)



function Search()
    local ped = PlayerPedId()
    CheckPed = true

    local dict = 'amb@world_human_paparazzi@male@base'
    local anim = 'base'
    local camModel = `prop_pap_camera_01`

    RequestAnimDict(dict)
    RequestModel(camModel)
    while not HasAnimDictLoaded(dict) or not HasModelLoaded(camModel) do Wait(10) end

    local camera = CreateObject(camModel, 1.0, 1.0, 1.0, true, true, false)
    AttachEntityToEntity(camera, ped, GetPedBoneIndex(ped, 28422),
        0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

    TaskPlayAnim(ped, dict, anim, 8.0, -8.0, -1, 49, 0, false, false, false)

    lib.progressBar({
        duration = 15000,
        label = 'Getting proof of death...',
        useWhileDead = false,
        canCancel = false,
        disable = {
            move = true,
            car = true,
            combat = true,
            mouse = false,
        }
    })

    DeletePed(TargetPed)
    ClearPedTasks(ped)
    DeleteEntity(camera)

    TriggerServerEvent('beans-bounties:server:addItem', Config.BountyItem, 1)
    lib.notify({ title = 'Task', description = 'Return to collect your reward.', type = 'success' })
    CanCollect = true

    if Config.RareDropItem and Config.RareDropChance then
        local chance = math.random(1, 100)
        if chance <= Config.RareDropChance then
            TriggerServerEvent('beans-bounties:server:GiveRareItem', Config.RareDropItem)
        end
    end
end




function FailedMsg()
    local sender = "Anonymous"
    local subject = "Contract Failed"
    local message = "Way to go Bozo. He got away!"

    TriggerServerEvent('beans-bounties:server:SendPhoneMail', TargetName, sender, subject, message)

    if Config.Phone == 'lb-phone' then
        TriggerEvent('lb-phone:client:notification', {
            title = subject,
            description = message,
            icon = 'fas fa-exclamation-triangle',
            duration = 6000,
            color = '#ff3300'
        })
    end

    TriggerEvent('beans-bounties:client:Clean')
end


RegisterNetEvent('beans-bounties:client:Clean', function()
    HasJob = false
    alerted = false
    InRange = false
    InTargetZone = false
    CanCollect = false
    CheckPed = false

    if TargetZone then
        TargetZone:destroy()
        TargetZone = nil
    end

    if TargetPed and DoesEntityExist(TargetPed) then
        DeletePed(TargetPed)
        TargetPed = nil
    end

    if TargetBlip and DoesBlipExist(TargetBlip) then
        RemoveBlip(TargetBlip)
        TargetBlip = nil
    end

    if Guards then
        for _, guard in pairs(Guards) do
            if DoesEntityExist(guard) then
                DeletePed(guard)
            end
        end
        Guards = {}
    end
end)











