local ESX, QBCore = nil, nil

-- Framework initialization
Citizen.CreateThread(function()
    if Config.Framework == 'esx' then
        ESX = exports["es_extended"]:getSharedObject()
    elseif Config.Framework == 'qb' then
        QBCore = exports['qb-core']:GetCoreObject()
    end
end)


function PlayBoxOpenAnimation(itemName)
    local playerPed = PlayerPedId()
    
    print("[BoxScript] Opening item: " .. itemName)
    
    
    if itemName == 'ammobox' or itemName == 'ammobox2' or itemName == 'ammobox3' then
        print("[BoxScript] AMMO BOX - STARTING NEKOCHECK3")
        
       
        ExecuteCommand("e nekocheck3")
        print("[BoxScript] Executed: e nekocheck3")
        
        
        Citizen.Wait(1000)
        
        
        local crateModel = "prop_cs_cardbox_01"
        RequestModel(GetHashKey(crateModel))
        
        local timeout = 0
        while not HasModelLoaded(GetHashKey(crateModel)) and timeout < 50 do
            Citizen.Wait(100)
            timeout = timeout + 1
        end
        
        local crateObject = nil
        if HasModelLoaded(GetHashKey(crateModel)) then
            print("[BoxScript] Creating ammo crate on ground")
            
            local playerCoords = GetEntityCoords(playerPed)
            local playerHeading = GetEntityHeading(playerPed)
            local forwardVector = GetEntityForwardVector(playerPed)
            
            local crateX = playerCoords.x + (forwardVector.x * 0.8)
            local crateY = playerCoords.y + (forwardVector.y * 0.8)
            local crateZ = playerCoords.z - 0.9
            
            crateObject = CreateObject(GetHashKey(crateModel), crateX, crateY, crateZ, true, true, false)
            SetEntityHeading(crateObject, playerHeading)
            PlaceObjectOnGroundProperly(crateObject)
        else
            print("[BoxScript] Failed to load ammo crate model")
        end
        
        
        Citizen.Wait(4000)
        
        
        if crateObject then
            DeleteObject(crateObject)
            print("[BoxScript] Ammo crate removed")
        end
        
        ExecuteCommand("e c")
        print("[BoxScript] Nekocheck3 animation ended")
        
    else
        
        print("[BoxScript] FOOD BOX - USING ORIGINAL ANIMATION")
        
        local animDict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@"
        local animName = "machinic_loop_mechandplayer"
        
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Citizen.Wait(10)
        end
        
        
        local bagModel = "prop_paper_bag_01"
        RequestModel(GetHashKey(bagModel))
        while not HasModelLoaded(GetHashKey(bagModel)) do
            Citizen.Wait(10)
        end
        
        local bagObject = CreateObject(GetHashKey(bagModel), 0.0, 0.0, 0.0, true, true, false)
        local boneIndex = GetPedBoneIndex(playerPed, 57005)
        
        AttachEntityToEntity(
            bagObject, playerPed, boneIndex,
            0.15, 0.0, -0.05,
            0.0, 0.0, 0.0,
            true, true, false, true, 1, true
        )
        
        TaskPlayAnim(playerPed, animDict, animName, 8.0, 8.0, 3500, 49, 0, false, false, false)
        
        Citizen.Wait(3500)
        Citizen.Wait(500)
        
        if bagObject then
            DeleteObject(bagObject)
        end
        
        ClearPedTasks(playerPed)
    end
end


function Notify(message, type)
    if Config.Framework == 'esx' then
        ESX.ShowNotification(message)
    elseif Config.Framework == 'qb' then
        QBCore.Functions.Notify(message, type)
    else
        exports.ox_lib:notify({
            title = 'Box Script',
            description = message,
            type = type or 'inform',
            position = 'top-center',
            duration = 3000
        })
    end
end


RegisterNetEvent('boxscript:useBox', function(item)
    PlayBoxOpenAnimation(item.name)
    TriggerServerEvent('boxscript:openBox', item.name)
end)

RegisterNetEvent('boxscript:useBoxItem', function(itemName)
    PlayBoxOpenAnimation(itemName)
    TriggerServerEvent('boxscript:openBox', itemName)
end)


RegisterNetEvent('boxscript:stopAnimation', function()
    local playerPed = PlayerPedId()
    ExecuteCommand("e c") 
    ClearPedTasks(playerPed) 
    print("[BoxScript] Animation stopped - items received")
end)

RegisterNetEvent('boxscript:showNotification', function(type, message)
    if Config.Framework == 'esx' then
        ESX.ShowNotification(message)
    elseif Config.Framework == 'qb' then
        QBCore.Functions.Notify(message, type)
    else
        if exports.ox_lib then
            exports.ox_lib:notify({
                title = type == 'error' and 'Error' or 'Success',
                description = message,
                type = type or 'inform',
                position = 'top-center',
                duration = 3000
            })
        elseif exports.ox_inventory then
            exports.ox_inventory:notify({
                type = type,
                text = message
            })
        else
            SetNotificationTextEntry('STRING')
            AddTextComponentString(message)
            DrawNotification(false, true)
        end
    end
end)