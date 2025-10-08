
local SafeZones = {
    -- Add your safe zones here with vector3 coordinates and radius
    {coords = vec3(282.65, -334.76, 44.05), radius = 25.0, name = "Ocupation Garage"}, -- postal 7196
    {coords = vec3(372.35, 280.46, 102.37), radius = 25.0, name = "Clinton Ave Garage"}, -- Postal 7094
    {coords = vec3(329.28, -597.95, 42.28), radius = 45.0, name = "Pillbox Hospital"}, -- Pillbox Medical
    {coords = vec3(232.77, -788.97, 29.62), radius = 29.0, name = "Legion Square Garage"}, -- Postal 8037
    {coords = vec3(-1188.71, -1487.84, 3.38), radius = 25.0, name = "Aguja St Garage"}, -- Postal 8210
    {coords = vec3(-2044.73, -459.69, 10.35), radius = 25.0, name = "Pacific Bluffs Garage"}, -- Postal 7004
    {coords = vec3(-2022.36, -477.44, 10.35), radius = 25.0, name = "Pacific Bluffs Garage"}, -- Postal 7004
    {coords = vec3(-1145.6, -756.67, 17.94), radius = 25.0, name = "Vespucci Canals Garage"}, -- Postal 8013
    {coords = vec3(63.23, 6390.31, 30.24), radius = 25.0, name = "Paleto Bay Garage"}, -- Postal 1017
    {coords = vec3(74.16, 6367.68, 30.23), radius = 25.0, name = "Paleto Bay Garage"}, -- Postal 1017
    {coords = vec3(1503.07, 3757.37, 32.95), radius = 15.0, name = "Marina Drive Garage"}, -- Postal 3022
    {coords = vec3(1520.86, 3760.96, 33.05), radius = 15.0, name = "Marina Drive Garage"}, -- Postal 3022
    {coords = vec3(1490.27, 3748.44, 32.81), radius = 15.0, name = "Marina Drive Garage"}, -- Postal 3022
    {coords = vec3(1119.77, 2651.85, 37.0), radius = 25.0, name = "Route 68 Garage"}, -- Postal 4025
    {coords = vec3(-534.72, -218.09, 36.65), radius = 50.0, name = "City Hall"}, -- Postal 7248
    {coords = vec3(1701.47, 3781.49, 33.77), radius = 15.0, name = "Sandy City Hall"}, -- Postal 3018
    {coords = vec3(1718.71, 3766.32, 33.36), radius = 10.0, name = "Sandy City Hall"}, -- Postal 3018
    {coords = vec3(-148.76, 6296.25, 30.68), radius = 10.0, name = "Paleto City Hall"}, -- Postal 1026
    {coords = vec3(-141.53, 6305.41, 30.52), radius = 8.0, name = "Paleto City Hall"}, -- Postal 1026
    {coords = vec3(-260.02, 6323.07, 31.43), radius = 28.0, name = "Paleto Medical Center"}, -- Postal 1047
    {coords = vec3(1665.41, 3653.93, 34.34), radius = 25.0, name = "Sandy Shores Medical Center"}, -- Postal 1047
    {coords = vec3(-453.0, -308.92, 33.91), radius = 40.0, name = "Mount Zonah Medical Center"}, -- Postal 1047
    {coords = vec3(-1050.1, -3503.91, 13.14), radius = 50.0, name = "Airport Hanger"}, -- Postal 10013
    {coords = vec3(-41.87, -1098.51, 26.33), radius = 25.0, name = "Premium Deluxe Motorsport City"}, -- Postal 8167
    {coords = vec3(1229.23, 2730.11, 37.12), radius = 25.0, name = "Premium Deluxe Motorsport Sandy"}, -- Postal 4024
    {coords = vec3(-364.58, 7442.86, 10.85), radius = 45.0, name = "Luxury Motorsports"}, -- Postal 916
    
    -- Add more zones as needed
}

local isInSafeZone = false
local currentZoneName = ""

-- Function to check if player is in a safe zone
function IsPlayerInSafeZone(playerCoords)
    for _, zone in ipairs(SafeZones) do
        local distance = #(playerCoords - zone.coords)
        
        if distance <= zone.radius then
            return true, zone.name
        end
    end
    return false, nil
end

-- Main thread to check player location
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500) -- Check every 500ms
        
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local inZone, zoneName = IsPlayerInSafeZone(playerCoords)
        
        if inZone and not isInSafeZone then
            -- Player just entered a safe zone
            isInSafeZone = true
            currentZoneName = zoneName
            
            -- Notify player with ox_lib
            lib.notify({
                title = 'Safe Zone',
                description = 'You have entered ' .. zoneName .. '\n',
                type = 'success',
                position = 'top'
            })
            
            -- Disable combat
            SetPlayerCanDoDriveBy(PlayerId(), false)
            DisablePlayerFiring(PlayerId(), true)
            SetCurrentPedWeapon(playerPed, GetHashKey("WEAPON_UNARMED"), true)
            
        elseif not inZone and isInSafeZone then
            -- Player just left a safe zone
            isInSafeZone = false
            
            -- Notify player with ox_lib
            lib.notify({
                title = 'Safe Zone',
                description = 'You have left ' .. currentZoneName .. '\n',
                type = 'error',
                position = 'top'
            })
            
            currentZoneName = ""
            
            -- Re-enable combat
            SetPlayerCanDoDriveBy(PlayerId(), true)
        end
    end
end)

-- Thread to enforce safe zone rules
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if isInSafeZone then
            local playerPed = PlayerPedId()
            
            -- Disable combat actions
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 257, true) -- Attack 2
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 263, true) -- Melee Attack 1
            DisableControlAction(0, 37, true) -- Select Weapon
            DisableControlAction(0, 47, true) -- Detonate
            DisableControlAction(0, 264, true) -- Melee Attack 2
            DisableControlAction(0, 140, true) -- Melee Attack Light
            DisableControlAction(0, 141, true) -- Melee Attack Heavy
            DisableControlAction(0, 142, true) -- Melee Attack Alternate
            DisableControlAction(0, 143, true) -- Melee Block
            DisablePlayerFiring(playerPed, true) -- Disable weapon firing
            
            -- Remove weapon if player somehow has one out
            if IsPedArmed(playerPed, 7) then
                SetCurrentPedWeapon(playerPed, GetHashKey("WEAPON_UNARMED"), true)
            end
            
            -- Prevent player from entering combat mode
            if IsPedInMeleeCombat(playerPed) then
                ClearPedTasksImmediately(playerPed)
            end
            
            -- Prevent player from taking damage (but keep them visible)
            SetEntityCanBeDamaged(playerPed, false)
            
            -- Display safe zone text
            SetTextComponentFormat("STRING")
            AddTextComponentString("~g~Safe Zone")
            DisplayHelpTextFromStringLabel(0, 0, 1, -1)
        else
            Citizen.Wait(500) -- Sleep longer when not in safe zone
        end
    end
end)

-- Prevent damage in safe zone without making invisible
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if isInSafeZone then
            local playerPed = PlayerPedId()
            
            -- Prevent damage but keep player visible
            SetEntityProofs(playerPed, true, true, true, true, true, true, true, true)
            
            -- Prevent ragdoll
            SetPedCanRagdoll(playerPed, false)
        else
            local playerPed = PlayerPedId()
            
            -- Remove damage protection when not in safe zone
            SetEntityProofs(playerPed, false, false, false, false, false, false, false, false)
            SetPedCanRagdoll(playerPed, true)
            SetEntityCanBeDamaged(playerPed, true)
            
            Citizen.Wait(500)
        end
    end
end)

print("^2[Safe Zones]^7 Script loaded successfully!")
print("^2[Safe Zones]^7 " .. #SafeZones .. " safe zones configured")