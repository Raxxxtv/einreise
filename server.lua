ESX = exports["es_extended"]:getSharedObject()
local oxmysql = exports.oxmysql
local lastKlingelUse = {}
local admins = 0

local PlayerSpawnPoint = vector3(Config.PlayerSpawnPoint.x, Config.PlayerSpawnPoint.y, Config.PlayerSpawnPoint.z)
local KlingelPoint = vector3(Config.EinreiseRingPoint.x, Config.EinreiseRingPoint.y, Config.EinreiseRingPoint.z)
local EinreisePoint = vector3(Config.EinreisePoint.x, Config.EinreisePoint.y, Config.EinreisePoint.z) 
local EinreiseTeamSpawn = vector3(Config.EinreiseTeamPoint.x, Config.EinreiseTeamPoint.y, Config.EinreiseTeamPoint.z)

local allowedGroups = Config.AllowedGroups

local function isInTable(tbl, val)
    for i = 1, #tbl do
        if tbl[i] == val then
            return true
        end
    end
    return false
end

RegisterCommand("rein", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = xPlayer.getGroup()
    local dim = 2
    local admin = GetPlayerName(source)
    local coords = EinreiseTeamSpawn

    if allowedGroups[group] then
        admins = admins + 1
        SetEntityCoords(GetPlayerPed(source), coords.x, coords.y, coords.z, true, true, false, true)
        SetPlayerRoutingBucket(source, tonumber(dim))
        TriggerClientEvent('einreise:loadSkin', source)
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du hast erfolgreich deinen Dienst im Einreiseamt angetreten",
            type = "info",
            duration = 5000,
            position = "top"
        })
        ESX.DiscordLog("einreise", "Einreiseamt", "blue", "**Admin:**```diff\n+ ".. admin .. "``` \n**Action:**```diff\n+ Dienst angetreten``` \n**Koordinaten:**```diff\n+ ".. coords .. "```")
        TriggerClientEvent('einreise:getcoords', source)

        for _, id in pairs(ESX.GetPlayers()) do
            local member = ESX.GetPlayerFromId(id)
            if member and allowedGroups[member.getGroup()] then
                TriggerClientEvent('ox_lib:notify', member.source, {
                    title = "Einreiseamt",
                    description = admin .. " hat den Dienst in der Einreise angetreten",
                    type = "info",
                    duration = 10000,
                    position = "top"
                })
            end
        end
    else
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du hast keine Berechtigungen für diesen Command!",
            type = "error",
            duration = 2500,
            position = "top"
        })
    end
end)

RegisterCommand("raus", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = xPlayer.getGroup()
    local admin = GetPlayerName(source)

    if allowedGroups[group] then
        admins = admins - 1
        TriggerClientEvent('einreise:loadSkin', source)
        TriggerClientEvent('einreise:teleport', source)
        SetPlayerRoutingBucket(source, 0)
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du hast deinen Dienst in der Einreise niedergelegt und hast gekündigt",
            type = "info",
            duration = 2500,
            position = "top"
        })
        ESX.DiscordLog("einreise", "Einreiseamt", "blue", "**Admin:**```diff\n+ ".. admin .. "``` \n**Action:**```diff\n+ Dienst niedergelegt```")

        for _, id in pairs(ESX.GetPlayers()) do
            local member = ESX.GetPlayerFromId(id)
            if member and allowedGroups[member.getGroup()] then
                TriggerClientEvent('ox_lib:notify', member.source, {
                    title = "Einreiseamt",
                    description = admin .. " hat den Dienst in der Einreise niedergelegt",
                    type = "info",
                    duration = 10000,
                    position = "top"
                })
            end
        end
    else
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du hast keine Berechtigungen für diesen Command!",
            duration = 2500,
            position = "top"
        })
    end
end)

RegisterCommand("einreiseadmins", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = xPlayer.getGroup()

    if allowedGroups[group] then 
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Es befinden sich derzeit " .. admins .. " Admins in der Einreise",
            duration = 5000,
            position = "top"
        })
    else 
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du hast keine Berechtigungen für diesen Command!",
            duration = 5000,
            position = "top"
        })
    end
end)

RegisterCommand("einreise", function(source, args)
    local PlayerId = tonumber(args[1]) or source
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = xPlayer.getGroup()
    local player = ESX.GetPlayerFromId(PlayerId)

    if not player then
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Spieler ID " .. PlayerId .. " wurde nicht gefunden",
            type = "error",
            duration = 2500,
            position = "top"
        })
        return
    end

    exports.oxmysql:scalar('SELECT einreise FROM users WHERE identifier = ?', {player.identifier}, function(einreise)
        if einreise == false and allowedGroups[group] then
            local coords = EinreisePoint
            SetEntityCoords(GetPlayerPed(PlayerId), coords.x, coords.y, coords.z, true, true, false, true)
            SetPlayerRoutingBucket(PlayerId, 0)
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Spieler ID " .. PlayerId .. " wurde erfolgreich eingereist",
                type = "info",
                duration = 2500,
                position = "top"
            })
            TriggerClientEvent('ox_lib:notify', PlayerId, {
                title = "Einreiseamt",
                description = "Du wurdest erfolgreich eingereist, viel Spaß auf unserem Server :)",
                type = "info",
                duration = 5000,
                position = "top"
            })
            ESX.DiscordLog("einreise", "Einreiseamt", "blue", "**Admin:**```diff\n+ ".. GetPlayerName(source) .. "``` \n**Action:**```diff\n+ Spieler " .. GetPlayerName(PlayerId) .. " mit ID ".. PlayerId .. " eingereist```" )
            exports.oxmysql:update('UPDATE users SET einreise = ? WHERE identifier = ?', {1, player.identifier})
        elseif einreise == true then
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Spieler ID " .. PlayerId .. " ist bereits eingereist",
                type = "error",
                duration = 2500,
                position = "top"
            })
        else
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Du hast keine Berechtigungen für diesen Command!",
                type = "error",
                duration = 2500,
                position = "top"
            })
        end
    end)
end)

RegisterCommand("ausreise", function(source, args)
    local PlayerId = tonumber(args[1])
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = xPlayer.getGroup()
    local player = ESX.GetPlayerFromId(PlayerId)

    if not player then return end

    exports.oxmysql:scalar('SELECT einreise FROM users WHERE identifier = ?', {player.identifier}, function(einreise)
        if einreise == false and allowedGroups[group] then
            ESX.DiscordLog("einreise", "Einreiseamt", "blue", "**Admin:**```diff\n+ ".. GetPlayerName(source) .. "``` \n**Aktion:**```diff\n+ Spieler " .. GetPlayerName(PlayerId) .. " mit ID ".. PlayerId .. " ausgereist```")
            TriggerEvent("EasyAdmin:banPlayer", PlayerId, "Einreise nicht bestanden!", 7200)
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Spieler ID " .. GetPlayerName(PlayerId) .. " wurde erfolgreich ausgereist",
                type = "info",
                duration = 2500,
                position = "top"
            })
        elseif einreise == true then
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Spieler ID " .. PlayerId .. " ist bereits eingereist und kann nicht ausgereist werden",
                type = "error",
                duration = 2500,
                position = "top"
            })
        else
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Du hast keine Berechtigungen für diesen Command!",
                type = "error",
                duration = 2500,
                position = "top"
            })
        end
    end)
end)

RegisterCommand("klingel", function(source)
    local currentTime = os.time()
    local cooldown = 120
    local xPlayer = ESX.GetPlayerFromId(source)
    local notifygruppen = Config.NotifyGroups

    if lastKlingelUse[source] and (currentTime - lastKlingelUse[source] < cooldown) then
        local remaining = cooldown - (currentTime - lastKlingelUse[source])
        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du musst noch " .. remaining .. " Sekunden warten, bevor du erneut klingeln kannst.",
            type = "error",
            duration = 5000,
            position = "top"
        })
        return
    end

    lastKlingelUse[source] = currentTime

    exports.oxmysql:scalar('SELECT einreise FROM users WHERE identifier = ?', {xPlayer.identifier}, function(einreise)
        if einreise == true then
            TriggerClientEvent('ox_lib:notify', source, {
                title = "Einreiseamt",
                description = "Du bist bereits eingereist",
                type = "error",
                duration = 5000,
                position = "top"
            })
            return
        end

        local name = GetPlayerName(source)
        for _, id in pairs(ESX.GetPlayers()) do
            local member = ESX.GetPlayerFromId(id)
            if member and isInTable(notifygruppen, member.getGroup()) then
                TriggerClientEvent('ox_lib:notify', member.source, {
                    title = "Einreiseamt",
                    description = name .. " hat an der Einreise geklingelt!",
                    type = "info",
                    duration = 10000,
                    position = "top"
                })
            end
        end

        TriggerClientEvent('ox_lib:notify', source, {
            title = "Einreiseamt",
            description = "Du hast an der Einreise geklingelt!",
            type = "info",
            duration = 2500,
            position = "top"
        })

        ESX.DiscordLog("einreise", "Einreiseamt", "blue", "**User:**```diff\n+ ".. name .. "``` \n**Action:**```diff\n+ Hat an der Einreise geklingelt```")
    end)
end)

RegisterNetEvent('esx:playerLoaded', function(playerId, xPlayer)
    exports.oxmysql:scalar('SELECT einreise FROM users WHERE identifier = ?', {xPlayer.identifier}, function(einreise)
        if einreise == false then
            local name = GetPlayerName(playerId)
            local notifygruppen = Config.NotifyGroups

            for _, id in pairs(ESX.GetPlayers()) do
                local member = ESX.GetPlayerFromId(id)
                if member and isInTable(notifygruppen, member.getGroup()) then
                    TriggerClientEvent('ox_lib:notify', member.source, {
                        title = "Einreiseamt",
                        description = name .. " ist in der Einreise angekommen",
                        type = "info",
                        duration = 10000,
                        position = "top"
                    })
                end
            end

            TriggerClientEvent('ox_lib:notify', xPlayer.source, {
                title = "Einreiseamt",
                description = "Du bist neu auf dem Server, bitte lese dir unser Regelwerk durch und rufe anschließend einen Einreisebeamten.",
                type = "info",
                duration = 10000,
                position = "top"
            })
            SetEntityCoords(PlayerSpawnPoint, xPlayer.source)
            SetPlayerRoutingBucket(xPlayer.source, 2)
        end
    end)
end)
