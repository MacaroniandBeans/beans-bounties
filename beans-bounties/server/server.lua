CoolDown = false
-- beans rewrite xp logic

lib.callback.register('beans-bounties:coolc', function()
    return CoolDown
end)

RegisterNetEvent('beans-bounties:coolout', function()
    CoolDown = true
    local timer = Config.CoolDown or 300000
    CreateThread(function()
        Wait(timer)
        CoolDown = false
    end)
end)


lib.callback.register('beans-bounties:hasItem', function(source, itemName)
    return exports.ox_inventory:Search(source, 'count', itemName) > 0
end)

RegisterNetEvent('beans-bounties:server:addItem', function(BountyItem)
        local src = source
    if not BountyItem then return end

    exports.ox_inventory:AddItem(src, Config.BountyItem, 1)
        TriggerClientEvent('ox_lib:notify', src, {
        title = 'Photo',
        description = ('You got proof of death'):format(item),
        type = 'success'
    })
end)

RegisterNetEvent('beans-bounties:server:Contract', function(name, lastSeen, bountyPrice, reason)
    local src = source
    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Contract Assigned',
        description = 'A bounty contract has been issued to you.',
        type = 'info'
    })
end)

lib.callback.register('beans-bounties:hasXPLevel', function(source)
    local xpLevel = exports['pickle_xp']:GetPlayerLevel(source, Config.RequiredXP.name)
    return xpLevel and xpLevel >= Config.RequiredXP.level
end)


RegisterNetEvent('beans-bounties:server:GiveRareItem', function(item)
    local src = source
    if not item then return end

    exports.ox_inventory:AddItem(src, item, 1)

    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Rare Find',
        description = ('You found a rare item: %s!'):format(item),
        type = 'success'
    })
end)


---@param data { BountyPay: { min: number, max: number } }
RegisterNetEvent('beans-bounties:server:CollectPay', function(data)
    local src = source
    local bountyTable = data.BountyPay

    if not bountyTable or not bountyTable.min or not bountyTable.max then
        print('[beans-bounties] Invalid BountyPay data received.')
        return
    end

    local pay = math.random(bountyTable.min, bountyTable.max)

    local removed = exports.ox_inventory:RemoveItem(src, Config.BountyItem, 1)
    if removed == true then
        local Player = exports.qbx_core:GetPlayer(src)
        if not Player then return end
        local level = exports['pickle_xp']:GetPlayerLevel(src) or 1
        local multiplier = Config.LevelMultipliers[level] or Config.DefaultMultiplier
        local finalPay = math.floor(pay * multiplier)

        Player.Functions.AddMoney('cash', finalPay, 'bounty-payment')
        
        TriggerClientEvent('beans-bounties:client:Clean', src)
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Contract Complete',
            description = ('Received $%s (Level %s Bonus)'):format(finalPay, level),
            type = 'success'
        })

        if Config.EnablePickleXP then
            exports['pickle_xp']:AddPlayerXP(src, Config.PickleXPType, Config.PickleXPAmt)
        end

        local myGang = exports['av_gangs']:getGang(src)
        if myGang and myGang.name then
            exports['av_gangs']:addXP(myGang.name, Config.GangXPOnCollect.amount, Config.GangXPOnCollect.skipDaily)
        end
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'No Contract',
            description = 'You do not have a bounty contract.',
            type = 'error'
        })
    end
end)



RegisterNetEvent('beans-bounties:server:SendPhoneMail', function(targetName, sender, subject, message)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    local firstname = Player.PlayerData.charinfo.firstname
    local lastname = Player.PlayerData.charinfo.lastname
    local fullName = ('%s %s'):format(firstname, lastname)

    local PhoneNumber = exports["lb-phone"]:GetEquippedPhoneNumber(src)
    local EmailAddress = exports["lb-phone"]:GetEmailAddress(PhoneNumber)

    local formattedMessage = message and message:format(fullName, targetName) or ''

    local success, id = exports["lb-phone"]:SendMail({
        to = EmailAddress,
        sender = sender or "warlord",
        subject = subject or "open a ticket",
        message = formattedMessage
    })
end)


local function resetBountySystem()
    BountyState = {}
    SpawnedNPCs = {}
    ActivePlayerBounties = {}
    CoolDown = false
    TriggerClientEvent('beans-bounties:client:ResetCooldown', -1)

    print('[beans-bounties] CoolDown and bounty data reset.')
end


RegisterCommand('resetbounties', function(src)
    if src == 0 or exports.qbx_core:HasPermission(src, 'admin') then
        resetBountySystem()
        if src ~= 0 then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Bounties Reset',
                description = 'Bounty state has been reset.',
                type = 'success'
            })
        end
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Access Denied',
            description = 'You do not have permission to use this command.',
            type = 'error'
        })
    end
end, false)

