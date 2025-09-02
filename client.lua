TriggerEvent('chat:addSuggestion', '/einreise', 'Mit diesem Command kannst du einen Spieler einreisen', {
    { name="PlayerId", help="Hier muss die PlayerId rein von dem Spieler den du einreisen mÃ¶chtest" }
})
TriggerEvent('chat:addSuggestion', '/ausreise', 'Mit diesem Command kannst du einen Spieler ausreisen', {
    { name="PlayerId", help="Hier muss die PlayerId rein von dem Spieler den du ausreisen mÃ¶chtest" }
})
TriggerEvent('chat:addSuggestion', '/rein', 'Mit diesem Command kannst du dich in die Einreise teleportieren', {
})
TriggerEvent('chat:addSuggestion', '/raus', 'Mit diesem Command kannst du dich aus dem Einreisedienst setzen', {
})
TriggerEvent('chat:addSuggestion', '/einreiseadmins', 'Mit diesem Command werden dir alle Admins in der Einreise angezeigt', {
})
TriggerEvent('chat:addSuggestion', '/klingel', 'Mit diesem Command kannst du einen Einreisebeamten kontaktieren fÃ¼r die Einreise', {
})

local KlingelPoint = vector3(Config.EinreiseRingPoint.x, Config.EinreiseRingPoint.y, Config.EinreiseRingPoint.z)

local oldskin = {}

TriggerEvent('skinchanger:loadSkin', {

})

local currentcoords = {}

RegisterNetEvent('einreise:getcoords', function()
    currentcoords = GetEntityCoords(PlayerPedId())
end)

RegisterNetEvent('einreise:teleport', function()
    SetEntityCoords(PlayerPedId(), currentcoords.x, currentcoords.y, currentcoords.z, true, true, false, true)
end)

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())

    local dist = Vdist(px, py, pz, x, y, z)

    local scale = 0.35 + (dist / 30) * 0.1  
    SetTextScale(scale, scale)

    SetTextFont(4)
    SetTextProportional(1)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)

    local factor = (string.len(text)) / 370
    local backgroundHeight = 0.03
    local backgroundWidth = 0.015 + factor

    DrawRect(_x, _y + 0.0125, backgroundWidth, backgroundHeight, 0, 0, 0, 75)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local name = GetPlayerName()
        
        local textCoords = KlingelPoint

        local dist = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, textCoords.x, textCoords.y, textCoords.z)
        
        if dist < 5.0 then

            DrawText3D(textCoords.x, textCoords.y, textCoords.z + 1.0, "DrÃ¼cke [E] um einen Einreisebeamten zu rufen") 
            
            if IsControlJustPressed(0, 38) then  
                ExecuteCommand("klingel")
            end
        end
    end
end)
