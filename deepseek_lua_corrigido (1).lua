--// SERVICES
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

--// THEME
local Theme = {
    Background = Color3.fromRGB(15, 15, 15),
    Accent = Color3.fromRGB(0, 220, 255), -- Azul Neon
    Text = Color3.fromRGB(255, 255, 255),
}

local Library = {}
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

--// VARIÁVEIS GLOBAIS PARA AS FUNÇÕES
local ESPEnabled = false
local ESPDistanceEnabled = false
local ESPHealthEnabled = false
local InvisibleEnabled = false
local SpeedEnabled = false
local InfiniteJumpEnabled = false
local FlyEnabled = false
local FlyCarEnabled = false
local NoclipEnabled = false
local FlingEnabled = false
local AntiFlingEnabled = false
local IntensityValue = 1000

--// VARIÁVEIS DO ESP
local ESPPlayers = {}
local ESPConnections = {}
local ESPHighlights = {}
local ESPBillboards = {}
local ESPUpdateConnection

--// VARIÁVEIS DA INVISIBILIDADE
local invisOn = false
local charAddedConnection
local currentSeat = nil
local invis_transparency = 0.75
local voidLevelYThreshold = -50

--// VARIÁVEIS DE VELOCIDADE E PULO
local SpeedConnection
local JumpModule = nil

--// VARIÁVEIS DO FLY CAR
local FlyCarModule = nil
local FlyCarScriptActive = false

--// VARIÁVEIS DO FLY NORMAL
local FlyModule = nil
local FlyScriptActive = false

--// ================= INFINITO PULO COM BYPASS AVANÇADO =================

-- Script de Infinite Jump com Bypass Anti-Cheat
local InfiniteJumpScript = [[
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    
    local player = Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    
    -- ================= CONFIG =================
    local jumpEnabled = true
    local defaultJumpPower = 50
    local customJumpPower = getgenv().CAI_SPEED_VALUE or 50
    local jumpCooldown = false
    
    -- ================= CONNECTIONS =================
    local connections = {}
    
    -- ================= BYPASS METHODS =================
    -- Método 1: JumpPower direto (sem proteção)
    local function Method1()
        if humanoid then
            humanoid.JumpPower = customJumpPower
        end
    end
    
    -- Método 2: Impulso vertical via Velocity (proteção média)
    local function Method2()
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not jumpCooldown then
            jumpCooldown = true
            
            local jumpForce = customJumpPower * 1.5
            hrp.Velocity = Vector3.new(
                hrp.Velocity.X,
                jumpForce,
                hrp.Velocity.Z
            )
            
            task.wait(0.1)
            jumpCooldown = false
        end
    end
    
    -- Método 3: Impulso via AssemblyLinearVelocity (proteção forte)
    local function Method3()
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not jumpCooldown then
            jumpCooldown = true
            
            local jumpForce = customJumpPower * 1.8
            hrp.AssemblyLinearVelocity = Vector3.new(
                hrp.AssemblyLinearVelocity.X,
                jumpForce,
                hrp.AssemblyLinearVelocity.Z
            )
            
            task.wait(0.1)
            jumpCooldown = false
        end
    end
    
    -- Método 4: CFrame teleport para cima (proteção muito forte)
    local function Method4()
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not jumpCooldown then
            jumpCooldown = true
            
            local jumpHeight = customJumpPower / 10
            hrp.CFrame = hrp.CFrame + Vector3.new(0, jumpHeight, 0)
            
            -- Adiciona velocidade para simular pulo natural
            hrp.Velocity = Vector3.new(
                hrp.Velocity.X,
                customJumpPower,
                hrp.Velocity.Z
            )
            
            task.wait(0.15)
            jumpCooldown = false
        end
    end
    
    -- ================= DETECÇÃO DE PROTEÇÃO =================
    local protectionLevel = 0
    local function DetectProtection()
        local originalJump = humanoid.JumpPower
        local testJump = 100
        
        humanoid.JumpPower = testJump
        task.wait(0.1)
        
        if humanoid.JumpPower == testJump then
            protectionLevel = 0
            print("[CAI JUMP] 🟢 Sem proteção - Método Direto")
        elseif humanoid.JumpPower ~= testJump and humanoid.JumpPower ~= originalJump then
            protectionLevel = 1
            print("[CAI JUMP] 🟡 Proteção média - Método Velocity")
        else
            protectionLevel = 2
            print("[CAI JUMP] 🔴 Proteção forte - Método Híbrido")
        end
        
        humanoid.JumpPower = originalJump
    end
    
    -- ================= INFINITE JUMP =================
    local function OnJumpRequest()
        if not jumpEnabled then return end
        
        -- Atualiza valor customizado
        if getgenv().CAI_SPEED_VALUE then
            customJumpPower = getgenv().CAI_SPEED_VALUE
        end
        
        -- Aplica método baseado na proteção
        pcall(function()
            if protectionLevel == 0 then
                Method1()
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            elseif protectionLevel == 1 then
                Method2()
            elseif protectionLevel == 2 then
                Method3()
            else
                Method4()
            end
        end)
    end
    
    -- ================= LOOP PRINCIPAL =================
    local function StartInfiniteJump()
        DetectProtection()
        
        -- Atualiza JumpPower constantemente
        connections.jumpLoop = RunService.Heartbeat:Connect(function()
            if not jumpEnabled then return end
            
            -- Atualiza valor se mudou
            if getgenv().CAI_SPEED_VALUE and getgenv().CAI_SPEED_VALUE ~= customJumpPower then
                customJumpPower = getgenv().CAI_SPEED_VALUE
                print("[CAI JUMP] 🦘 Novo poder de pulo:", customJumpPower)
            end
            
            -- Mantém JumpPower
            if protectionLevel == 0 then
                Method1()
            end
        end)
        
        -- Detecta espaço pressionado para pular infinitamente
        connections.jumpInput = UserInputService.JumpRequest:Connect(OnJumpRequest)
        
        -- Monitora mudanças de personagem
        connections.charAdded = player.CharacterAdded:Connect(function(newChar)
            character = newChar
            humanoid = newChar:WaitForChild("Humanoid")
            task.wait(0.5)
            DetectProtection()
        end)
        
        -- Monitora reset de JumpPower
        connections.jumpChanged = humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if jumpEnabled and humanoid.JumpPower ~= customJumpPower and protectionLevel == 0 then
                protectionLevel = 1
                print("[CAI JUMP] ⚠️ Anti-cheat detectado! Mudando método")
            end
        end)
        
        print("[CAI JUMP] ✅ Infinite Jump ativado! Poder:", customJumpPower)
    end
    
    -- ================= DISABLE FUNCTION =================
    local function DisableInfiniteJump()
        jumpEnabled = false
        
        for _, conn in pairs(connections) do
            if conn then
                conn:Disconnect()
            end
        end
        
        connections = {}
        
        if humanoid then
            humanoid.JumpPower = defaultJumpPower
        end
        
        print("[CAI JUMP] ❌ Infinite Jump desativado")
    end
    
    -- Inicia automaticamente
    StartInfiniteJump()
    
    -- ================= RETORNO PARA CAI HUB =================
    return {
        Disable = DisableInfiniteJump,
        SetJumpPower = function(power)
            customJumpPower = power
            getgenv().CAI_SPEED_VALUE = power
        end,
        GetJumpPower = function()
            return customJumpPower
        end,
        Enable = function()
            jumpEnabled = true
            StartInfiniteJump()
        end
    }
]]

-- Função para carregar e controlar o módulo de infinito pulo
local function LoadInfiniteJumpModule()
    if JumpModule then
        JumpModule.Disable()
        JumpModule = nil
    end
    
    -- Define o valor inicial no getgenv()
    getgenv().CAI_SPEED_VALUE = IntensityValue / 10  -- Converte de 1-2000 para 0.1-200
    
    -- Carrega o script
    local success, result = pcall(function()
        return loadstring(InfiniteJumpScript)()
    end)
    
    if success then
        JumpModule = result
        print("Módulo de Infinito Pulo carregado com sucesso!")
        return JumpModule
    else
        print("Erro ao carregar módulo de Infinito Pulo:", result)
        return nil
    end
end

-- Função para atualizar o poder do pulo
local function UpdateJumpPower()
    if JumpModule then
        local newPower = IntensityValue / 10
        JumpModule.SetJumpPower(newPower)
        print("Poder do pulo atualizado para:", newPower)
    end
end

-- Função principal para controlar infinito pulo
local function InfiniteJumpFunction(enabled)
    InfiniteJumpEnabled = enabled
    
    if enabled then
        print("Infinito pulo ativado!")
        LoadInfiniteJumpModule()
    else
        print("Infinito pulo desativado!")
        if JumpModule then
            JumpModule.Disable()
            JumpModule = nil
        end
    end
end

--// ================= FLY NORMAL (V2) SCRIPT CORRETO =================

-- Script de Fly V2 (corrigido para ser o FLY NORMAL)
local FlyScript = [[
    -- NEON HUB - FLY SCRIPT V2 (FLY NORMAL)
    -- FIX: Movimento restaurado do script original
    
    print("[NEON FLY] 🔄 Iniciando Fly Normal...")
    
    -- ================= CONFIGURAÇÕES =================
    local config = {
        applyVel = true,
        applyRot = true,
        platstand = true,
        applyCFRot = true,
        useBody = false,
        useAnims = true,
        flyAnimR6 = 130025294780390,
        flyAnimR15 = 121812367375506
    }
    
    -- ================= SERVICES =================
    local Players = game:GetService("Players")
    local RS = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    
    -- ================= VARIÁVEIS =================
    local player = Players.LocalPlayer
    local char = player.Character or player.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    local att, LV, AV
    local FlyTrack
    local heartbeatConnection
    local charAddedConnection
    local isActive = false
    
    -- ================= INICIALIZA VELOCIDADE =================
    getgenv().CAI_SPEED_VALUE = getgenv().CAI_SPEED_VALUE or ]] .. tostring(IntensityValue / 10) .. [[
    
    -- ================= CRIAR FÍSICA =================
    local function CreatePhysics()
        pcall(function()
            if att then att:Destroy() end
            if LV then LV:Destroy() end
            if AV then AV:Destroy() end
        end)
        
        if not root then return end
        
        if config.useBody then
            LV = Instance.new("BodyVelocity", root)
            LV.MaxForce = Vector3.zero
            LV.Velocity = Vector3.zero
            
            AV = Instance.new("BodyAngularVelocity", root)
            AV.MaxTorque = Vector3.zero
            AV.AngularVelocity = Vector3.zero
        else
            att = Instance.new("Attachment", root)
            att.Name = "CAI_FlyAttachment"
            
            LV = Instance.new("LinearVelocity", root)
            LV.Name = "CAI_LinearVelocity"
            LV.Attachment0 = att
            LV.ForceLimitMode = Enum.ForceLimitMode.Magnitude
            LV.MaxForce = 0
            LV.VectorVelocity = Vector3.zero
            LV.RelativeTo = Enum.ActuatorRelativeTo.World
            
            AV = Instance.new("AngularVelocity", root)
            AV.Name = "CAI_AngularVelocity"
            AV.Attachment0 = att
            AV.MaxTorque = 0
            AV.AngularVelocity = Vector3.zero
            AV.RelativeTo = Enum.ActuatorRelativeTo.World
        end
        
        print("[NEON FLY] ✓ Física criada")
    end
    
    -- ================= ANIMAÇÃO =================
    local function PlayFlyAnimation()
        pcall(function()
            if FlyTrack then 
                FlyTrack:Stop() 
                FlyTrack:Destroy()
                FlyTrack = nil
            end
            
            if not config.useAnims or not hum then return end
            
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. (hum.RigType == Enum.HumanoidRigType.R6 and config.flyAnimR6 or config.flyAnimR15)
            FlyTrack = hum:LoadAnimation(anim)
            FlyTrack.Priority = Enum.AnimationPriority.Action4
            FlyTrack.Looped = true
            FlyTrack:Play()
            
            print("[NEON FLY] 🎬 Animação iniciada")
        end)
    end
    
    local function StopFlyAnimation()
        pcall(function()
            if FlyTrack then
                FlyTrack:Stop()
                FlyTrack:Destroy()
                FlyTrack = nil
            end
        end)
    end
    
    -- ================= ATIVAR FLY =================
    local function EnableFly()
        if isActive then return end
        
        print("[NEON FLY] 🚀 Ativando Fly Normal...")
        
        CreatePhysics()
        
        if not LV or not AV then 
            warn("[NEON FLY] ✗ Falha ao criar física!")
            return 
        end
        
        -- Ativa a física
        if config.useBody then
            LV.MaxForce = Vector3.new(1,1,1) * math.huge
            AV.MaxTorque = Vector3.new(1,1,1) * math.huge
        else
            LV.MaxForce = math.huge
            AV.MaxTorque = math.huge
        end
        
        PlayFlyAnimation()
        isActive = true
        
        print("[NEON FLY] ✓ Fly Normal ATIVO | Velocidade:", getgenv().CAI_SPEED_VALUE)
    end
    
    -- ================= DESATIVAR FLY =================
    local function DisableFly()
        if not isActive then return end
        
        print("[NEON FLY] 🛑 Desativando...")
        
        isActive = false
        
        StopFlyAnimation()
        
        pcall(function()
            if att then att:Destroy() end
            if LV then LV:Destroy() end
            if AV then AV:Destroy() end
        end)
        
        if hum then
            hum.PlatformStand = false
        end
        
        print("[NEON FLY] ✓ Fly Normal DESATIVADO")
    end
    
    -- ================= CONTROLES PERSONALIZADOS =================
    local FLY_CONTROLS = {
        Up = {Enum.KeyCode.Space, Enum.KeyCode.E},
        Down = {Enum.KeyCode.LeftControl, Enum.KeyCode.Q}
    }
    
    local function IsKeyDown(keys)
        if typeof(keys) == "table" then
            for _, key in ipairs(keys) do
                if UIS:IsKeyDown(key) then
                    return true
                end
            end
            return false
        else
            return UIS:IsKeyDown(keys)
        end
    end
    
    -- ================= LOOP PRINCIPAL (RESTAURADO DO ORIGINAL) =================
    heartbeatConnection = RS.Heartbeat:Connect(function(dt)
        if not isActive or not root or not hum or not LV or not AV then 
            return 
        end
        
        -- PlatformStand
        if config.platstand then
            hum.PlatformStand = true
        end
        
        local camCF = camera.CFrame
        local move = hum.MoveDirection
        local moveVec = Vector3.zero
        
        -- 🔧 LÓGICA ORIGINAL RESTAURADA
        if move.Magnitude > 0 then
            -- Direção baseada na câmera (igual ao original)
            local direction = (camCF.LookVector * move.Z * -1) + (camCF.RightVector * move.X)
            moveVec = move
            
            -- Movimento vertical baseado na inclinação da câmera
            if math.abs(camCF.LookVector.Y) > 0.1 then
                local verticalMove = camCF.LookVector * (move.Z > 0 and 1 or 0)
                moveVec = (move + Vector3.new(0, camCF.LookVector.Y * 1.5, 0)).Unit
            end
        end
        
        -- Controles manuais para cima/baixo
        if IsKeyDown(FLY_CONTROLS.Up) then
            moveVec = moveVec + Vector3.new(0, 1, 0)
        end
        
        if IsKeyDown(FLY_CONTROLS.Down) then
            moveVec = moveVec + Vector3.new(0, -1, 0)
        end
        
        -- Normaliza o vetor de movimento
        if moveVec.Magnitude > 0 then
            moveVec = moveVec.Unit
        end
        
        -- ================= MOVIMENTO (LÓGICA ORIGINAL) =================
        local currentVel = getgenv().CAI_SPEED_VALUE or 50
        
        if moveVec.Magnitude > 0 then
            if config.applyVel then
                if config.useBody then
                    LV.Velocity = moveVec * currentVel
                else
                    LV.VectorVelocity = moveVec * currentVel
                end
            else
                if config.useBody then 
                    LV.Velocity = Vector3.zero 
                else 
                    LV.VectorVelocity = Vector3.zero 
                end
                root.CFrame = CFrame.new(root.Position + moveVec * currentVel * dt) * (root.CFrame - root.Position)
            end
        else
            -- Para quando não há input
            if config.useBody then
                LV.Velocity = Vector3.zero
            else
                LV.VectorVelocity = Vector3.zero
            end
        end
        
        -- ================= ROTAÇÃO =================
        if config.applyRot then
            if config.useBody then
                AV.MaxTorque = Vector3.new(1,1,1) * math.huge
                AV.AngularVelocity = Vector3.zero
            else
                AV.MaxTorque = math.huge
                AV.AngularVelocity = Vector3.zero
            end
        end
        
        if config.applyCFRot then
            -- Faz o personagem olhar para onde a câmera aponta
            root.CFrame = CFrame.new(root.Position, root.Position + camCF.LookVector)
        end
    end)
    
    -- ================= RECONECTAR AO MORRER =================
    charAddedConnection = player.CharacterAdded:Connect(function(newChar)
        print("[NEON FLY] 💀 Personagem morreu, reconectando...")
        
        char = newChar
        hum = newChar:WaitForChild("Humanoid")
        root = newChar:WaitForChild("HumanoidRootPart")
        
        task.wait(0.3)
        
        if isActive then
            DisableFly()
            task.wait(0.1)
            EnableFly()
        end
    end)
    
    -- ================= RETORNO PARA O HUB =================
    return {
        Disable = function()
            print("[NEON FLY] 🔄 Desligando Fly Normal...")
            
            DisableFly()
            
            if heartbeatConnection then
                heartbeatConnection:Disconnect()
                heartbeatConnection = nil
            end
            
            if charAddedConnection then
                charAddedConnection:Disconnect()
                charAddedConnection = nil
            end
            
            print("[NEON FLY] ✓ Limpeza completa")
        end,
        
        Enable = function()
            EnableFly()
        end,
        
        IsActive = function() 
            return isActive 
        end,
        
        SetSpeed = function(speed)
            getgenv().CAI_SPEED_VALUE = speed
            print("[NEON FLY] ✈️ Velocidade ajustada para:", speed)
        end,
        
        GetSpeed = function()
            return getgenv().CAI_SPEED_VALUE or 50
        end,
        
        SetConfig = function(newConfig)
            for key, value in pairs(newConfig) do
                if config[key] ~= nil then
                    config[key] = value
                end
            end
            print("[NEON FLY] ⚙️ Configurações atualizadas")
        end
    }
]]

-- Função para carregar e controlar o módulo do Fly Normal
local function LoadFlyModule()
    if FlyModule then
        FlyModule.Disable()
        FlyModule = nil
    end
    
    -- Define o valor inicial no getgenv()
    getgenv().CAI_SPEED_VALUE = IntensityValue / 10
    
    -- Carrega o script
    local success, result = pcall(function()
        return loadstring(FlyScript)()
    end)
    
    if success then
        FlyModule = result
        print("Módulo de Fly Normal carregado com sucesso!")
        FlyScriptActive = true
        return FlyModule
    else
        print("Erro ao carregar módulo de Fly Normal:", result)
        return nil
    end
end

-- Função para atualizar a velocidade do Fly Normal
local function UpdateFlySpeed()
    if FlyModule then
        local newSpeed = IntensityValue / 10
        FlyModule.SetSpeed(newSpeed)
        print("Velocidade do Fly Normal atualizada para:", newSpeed)
    end
end

-- Função principal para controlar Fly Normal
local function FlyFunction(enabled)
    FlyEnabled = enabled
    
    if enabled then
        print("Fly Normal ativado!")
        
        -- Desativa o Fly Car se estiver ativo
        if FlyCarEnabled then
            print("⚠️ Desativando Fly Car para ativar Fly Normal...")
            FlyCarFunction(false)
        end
        
        LoadFlyModule()
        
        if FlyModule then
            FlyModule.Enable()
            print("✅ Fly Normal ATIVADO com sucesso!")
            print("🕹️ Controles Fly Normal:")
            print("   WASD - Movimento horizontal")
            print("   Space/E - Subir")
            print("   Ctrl/Q - Descer")
            print("   📱 Movimento baseado na direção da câmera!")
        end
    else
        print("Fly Normal desativado!")
        if FlyModule then
            FlyModule.Disable()
            FlyModule = nil
        end
        FlyScriptActive = false
    end
end

--// ================= FLY CAR V3 SCRIPT CORRETO =================

-- Script de Fly Car V3 (corrigido para ser o FLY CAR)
local FlyCarV3Script = [[
    -- NEON HUB - FLY SCRIPT V3 (FLY CAR)
    -- FEATURES: Anti-Fling + Bypass + Fly Car + God Mode
    
    print("[NEON FLY CAR] 🔄 Iniciando XYZ Hybrid Fly...")
    
    -- ================= SERVICES =================
    local Players = game:GetService("Players")
    local RS = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    
    -- ================= VARIÁVEIS =================
    local player = Players.LocalPlayer
    local char = player.Character or player.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    local heartbeatConnection
    local renderSteppedConnection
    local charAddedConnection
    local isActive = false
    
    -- ================= INICIALIZA VELOCIDADE =================
    getgenv().CAI_SPEED_VALUE = getgenv().CAI_SPEED_VALUE or ]] .. tostring(IntensityValue / 10) .. [[
    
    -- ================= ANTI-DETECTION BYPASS (SEMPRE ATIVO) =================
    pcall(function()
        local mt = getrawmetatable(game)
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            
            -- Bypass Kick/Ban detection
            if method == "Kick" or method == "kick" then
                return wait(9e9)
            end
            
            -- Bypass FireServer detection (anti-cheat)
            if method == "FireServer" or method == "InvokeServer" then
                if tostring(self):lower():find("anticheat") or
                   tostring(self):lower():find("cheat") or
                   tostring(self):lower():find("exploit") or
                   tostring(self):lower():find("ban") or
                   tostring(self):lower():find("detection") then
                    return wait(9e9)
                end
            end
            
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
    
    -- ================= ANTI-FLING SYSTEM =================
    local function AntiFling()
        pcall(function()
            local char = player.Character
            if not char then return end
            
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    -- Proteção contra velocidades anormais
                    if part.AssemblyLinearVelocity.Magnitude > 250 then
                        part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    end
                    
                    -- Proteção contra rotação anormal
                    if part.AssemblyAngularVelocity.Magnitude > 100 then
                        part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    end
                end
            end
            
            -- Proteção extra no HumanoidRootPart
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hrp.AssemblyLinearVelocity.Magnitude > 250 then
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end
            end
        end)
    end
    
    -- ================= ANTI-FLING PARA VEÍCULOS =================
    local function AntiFlingVehicle(vehicle)
        pcall(function()
            if not vehicle then return end
            
            for _, part in pairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    if part.AssemblyLinearVelocity.Magnitude > 500 then
                        part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    end
                    
                    if part.AssemblyAngularVelocity.Magnitude > 100 then
                        part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    end
                end
            end
        end)
    end
    
    -- ================= BYPASS: HUMANOID STATE PROTECTION =================
    local function ProtectStates()
        pcall(function()
            local char = player.Character
            if char and char:FindFirstChild("Humanoid") then
                local hum = char.Humanoid
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
            end
        end)
    end
    
    -- ================= GOD MODE =================
    local function GodMode()
        pcall(function()
            local char = player.Character
            if char and char:FindFirstChild("Humanoid") then
                local hum = char.Humanoid
                hum.MaxHealth = math.huge
                hum.Health = math.huge
            end
        end)
    end
    
    -- ================= PEGAR VEÍCULO =================
    local function GetVehicle()
        local char = player.Character
        if not char then return nil end
        
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return nil end
        
        local seat = hum.SeatPart
        if seat and seat:IsA("VehicleSeat") then
            return seat.Parent
        end
        
        return nil
    end
    
    -- ================= MANTER COLISÃO =================
    local function KeepCollision(vehicle)
        pcall(function()
            if vehicle then
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end)
    end
    
    -- ================= CLEANUP PHYSICS =================
    local function CleanupPhysics()
        pcall(function()
            -- Cleanup veículo
            local vehicle = GetVehicle()
            if vehicle then
                local primaryPart = vehicle.PrimaryPart or vehicle:FindFirstChild("VehicleSeat")
                if primaryPart then
                    if primaryPart:FindFirstChild("StableBV") then primaryPart.StableBV:Destroy() end
                    if primaryPart:FindFirstChild("StableBG") then primaryPart.StableBG:Destroy() end
                end
            end
            
            -- Cleanup personagem
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                if hrp:FindFirstChild("StableBV") then hrp.StableBV:Destroy() end
                if hrp:FindFirstChild("StableBG") then hrp.StableBG:Destroy() end
            end
        end)
    end
    
    -- ================= ATIVAR FLY =================
    local function EnableFly()
        if isActive then 
            print("[NEON FLY CAR] ⚠️ Fly já está ativo!")
            return 
        end
        
        print("[NEON FLY CAR] 🚀 Ativando XYZ Hybrid Fly...")
        
        -- Atualiza referências do personagem
        char = player.Character or player.CharacterAdded:Wait()
        hum = char:WaitForChild("Humanoid")
        root = char:WaitForChild("HumanoidRootPart")
        
        isActive = true
        GodMode()
        ProtectStates()
        
        print("[NEON FLY CAR] ✓ Fly ATIVO | Velocidade:", getgenv().CAI_SPEED_VALUE)
    end
    
    -- ================= DESATIVAR FLY =================
    local function DisableFly()
        if not isActive then 
            print("[NEON FLY CAR] ⚠️ Fly já está desativado!")
            return 
        end
        
        print("[NEON FLY CAR] 🛑 Desativando...")
        
        isActive = false
        CleanupPhysics()
        
        pcall(function()
            if hum then
                hum.PlatformStand = false
            end
        end)
        
        print("[NEON FLY CAR] ✓ Fly DESATIVADO")
    end
    
    -- ================= CONTROLES PERSONALIZADOS =================
    local FLY_CONTROLS = {
        Up = {Enum.KeyCode.Space, Enum.KeyCode.E},
        Down = {Enum.KeyCode.LeftControl, Enum.KeyCode.Q}
    }
    
    local function IsKeyDown(keys)
        if typeof(keys) == "table" then
            for _, key in ipairs(keys) do
                if UIS:IsKeyDown(key) then
                    return true
                end
            end
            return false
        else
            return UIS:IsKeyDown(keys)
        end
    end
    
    -- ================= MAIN FLY LOOP =================
    renderSteppedConnection = RS.RenderStepped:Connect(function()
        if not isActive then return end
        
        pcall(function()
            local char = player.Character
            if not char then return end
            
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            
            local vehicle = GetVehicle()
            
            -- ANTI-FLING SEMPRE ATIVO
            AntiFling()
            if vehicle then
                AntiFlingVehicle(vehicle)
            end
            
            if vehicle and hum.SeatPart then
                -- ================= MODO VEÍCULO =================
                KeepCollision(vehicle)
                ProtectStates()
                GodMode()
                
                local seat = hum.SeatPart
                local target = vehicle.PrimaryPart or seat
                
                if not target or not target:IsA("BasePart") then
                    target = seat
                end
                
                local cam = workspace.CurrentCamera
                local speed = tonumber(getgenv().CAI_SPEED_VALUE) or 100
                
                -- BODY MOVERS NO VEÍCULO
                local bv = target:FindFirstChild("StableBV") or Instance.new("BodyVelocity")
                if not bv.Parent then
                    bv.Name = "StableBV"
                    bv.Parent = target
                end
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                
                local bg = target:FindFirstChild("StableBG") or Instance.new("BodyGyro")
                if not bg.Parent then
                    bg.Name = "StableBG"
                    bg.Parent = target
                end
                bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                bg.P = 9e4
                bg.D = 500
                
                -- STABILIZER
                local look = cam.CFrame.LookVector
                bg.CFrame = CFrame.new(target.Position, target.Position + Vector3.new(look.X, 0, look.Z))
                
                -- CONTROLE ANALÓGICO COM WASD
                local moveVector = Vector3.new(0, 0, 0)
                
                if UIS:IsKeyDown(Enum.KeyCode.W) then
                    moveVector = moveVector + cam.CFrame.LookVector
                end
                if UIS:IsKeyDown(Enum.KeyCode.S) then
                    moveVector = moveVector - cam.CFrame.LookVector
                end
                if UIS:IsKeyDown(Enum.KeyCode.A) then
                    moveVector = moveVector - cam.CFrame.RightVector
                end
                if UIS:IsKeyDown(Enum.KeyCode.D) then
                    moveVector = moveVector + cam.CFrame.RightVector
                end
                
                -- Controles de altitude
                if IsKeyDown(FLY_CONTROLS.Up) then
                    moveVector = moveVector + Vector3.new(0, 1, 0)
                end
                if IsKeyDown(FLY_CONTROLS.Down) then
                    moveVector = moveVector - Vector3.new(0, 1, 0)
                end
                
                -- Normaliza e aplica velocidade
                if moveVector.Magnitude > 0 then
                    moveVector = moveVector.Unit
                    bv.Velocity = moveVector * speed
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                end
                
                -- FÍSICA DO VEÍCULO
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                        part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
                    end
                end
                
                -- PREVENIR EJEÇÃO
                hum.Sit = true
                
                -- NETWORK OWNERSHIP
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part:SetNetworkOwner(player)
                    end
                end
                
            else
                -- ================= MODO A PÉ =================
                local root = char:FindFirstChild("HumanoidRootPart")
                if root and hum then
                    local cam = workspace.CurrentCamera
                    local speed = tonumber(getgenv().CAI_SPEED_VALUE) or 100
                    
                    local bv = root:FindFirstChild("StableBV") or Instance.new("BodyVelocity")
                    if not bv.Parent then
                        bv.Name = "StableBV"
                        bv.Parent = root
                    end
                    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    
                    local bg = root:FindFirstChild("StableBG") or Instance.new("BodyGyro")
                    if not bg.Parent then
                        bg.Name = "StableBG"
                        bg.Parent = root
                    end
                    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                    bg.P = 9e4
                    
                    local look = cam.CFrame.LookVector
                    bg.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
                    
                    -- CONTROLE ANALÓGICO COM WASD
                    local moveVector = Vector3.new(0, 0, 0)
                    
                    if UIS:IsKeyDown(Enum.KeyCode.W) then
                        moveVector = moveVector + cam.CFrame.LookVector
                    end
                    if UIS:IsKeyDown(Enum.KeyCode.S) then
                        moveVector = moveVector - cam.CFrame.LookVector
                    end
                    if UIS:IsKeyDown(Enum.KeyCode.A) then
                        moveVector = moveVector - cam.CFrame.RightVector
                    end
                    if UIS:IsKeyDown(Enum.KeyCode.D) then
                        moveVector = moveVector + cam.CFrame.RightVector
                    end
                    
                    -- Controles de altitude
                    if IsKeyDown(FLY_CONTROLS.Up) then
                        moveVector = moveVector + Vector3.new(0, 1, 0)
                    end
                    if IsKeyDown(FLY_CONTROLS.Down) then
                        moveVector = moveVector - Vector3.new(0, 1, 0)
                    end
                    
                    -- Normaliza e aplica velocidade
                    if moveVector.Magnitude > 0 then
                        moveVector = moveVector.Unit
                        bv.Velocity = moveVector * speed
                    else
                        bv.Velocity = Vector3.new(0, 0, 0)
                    end
                    
                    root.CanCollide = false
                    hum.PlatformStand = true
                end
            end
        end)
    end)
    
    -- ================= ANTI-FLING HEARTBEAT =================
    heartbeatConnection = RS.Heartbeat:Connect(function()
        if not isActive then return end
        
        pcall(function()
            local char = player.Character
            if not char then return end
            
            local hum = char:FindFirstChildOfClass("Humanoid")
            
            -- ANTI-FLING CONTÍNUO
            AntiFling()
            
            local vehicle = GetVehicle()
            if vehicle then
                AntiFlingVehicle(vehicle)
            end
            
            -- PREVENIR EJEÇÃO DO ASSENTO
            if hum and hum.SeatPart then
                hum.Sit = true
            end
        end)
    end)
    
    -- ================= RECONECTAR AO MORRER =================
    charAddedConnection = player.CharacterAdded:Connect(function(newChar)
        print("[NEON FLY CAR] 💀 Personagem morreu, reconectando...")
        
        char = newChar
        hum = newChar:WaitForChild("Humanoid")
        root = newChar:WaitForChild("HumanoidRootPart")
        
        task.wait(0.5)
        
        if isActive then
            GodMode()
            ProtectStates()
        end
    end)
    
    -- ================= BYPASS: ANTI-AFK =================
    pcall(function()
        local VirtualUser = game:GetService("VirtualUser")
        player.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)
    
    -- ================= RETORNO PARA O HUB =================
    return {
        Disable = function()
            print("[NEON FLY CAR] 🔄 Desligando XYZ Hybrid Fly...")
            
            DisableFly()
            
            if heartbeatConnection then
                heartbeatConnection:Disconnect()
                heartbeatConnection = nil
            end
            
            if renderSteppedConnection then
                renderSteppedConnection:Disconnect()
                renderSteppedConnection = nil
            end
            
            if charAddedConnection then
                charAddedConnection:Disconnect()
                charAddedConnection = nil
            end
            
            print("[NEON FLY CAR] ✓ Limpeza completa")
        end,
        
        Enable = function()
            EnableFly()
        end,
        
        IsActive = function() 
            return isActive 
        end,
        
        SetSpeed = function(speed)
            getgenv().CAI_SPEED_VALUE = speed
            print("[NEON FLY CAR] ✈️ Velocidade ajustada para:", speed)
        end,
        
        GetSpeed = function()
            return getgenv().CAI_SPEED_VALUE or 100
        end
    }
]]

-- Função para carregar e controlar o módulo do Fly Car V3
local function LoadFlyCarV3Module()
    if FlyCarModule then
        FlyCarModule.Disable()
        FlyCarModule = nil
    end
    
    -- Define o valor inicial no getgenv()
    getgenv().CAI_SPEED_VALUE = IntensityValue / 10
    
    -- Carrega o script
    local success, result = pcall(function()
        return loadstring(FlyCarV3Script)()
    end)
    
    if success then
        FlyCarModule = result
        print("Módulo de Fly Car V3 carregado com sucesso!")
        FlyCarScriptActive = true
        return FlyCarModule
    else
        print("Erro ao carregar módulo de Fly Car V3:", result)
        return nil
    end
end

-- Função para atualizar a velocidade do Fly Car V3
local function UpdateFlyCarV3Speed()
    if FlyCarModule then
        local newSpeed = IntensityValue / 10
        FlyCarModule.SetSpeed(newSpeed)
        print("Velocidade do Fly Car V3 atualizada para:", newSpeed)
    end
end

-- Função principal para controlar Fly Car V3
local function FlyCarFunction(enabled)
    FlyCarEnabled = enabled
    
    if enabled then
        print("Fly Car V3 ativado!")
        
        -- Desativa o Fly Normal se estiver ativo
        if FlyEnabled then
            print("⚠️ Desativando Fly Normal para ativar Fly Car V3...")
            FlyFunction(false)
        end
        
        LoadFlyCarV3Module()
        
        if FlyCarModule then
            FlyCarModule.Enable()
            print("✅ Fly Car V3 ATIVADO com sucesso!")
            print("🕹️ Controles Fly Car V3:")
            print("   W/S - Frente/Trás")
            print("   A/D - Esquerda/Direita")
            print("   Space/E - Subir")
            print("   Ctrl/Q - Descer")
            print("   🚗 Funciona tanto a pé quanto em veículos!")
            print("   🛡️ Anti-Fling + God Mode ATIVADO!")
        end
    else
        print("Fly Car V3 desativado!")
        if FlyCarModule then
            FlyCarModule.Disable()
            FlyCarModule = nil
        end
        FlyCarScriptActive = false
    end
end

--// ================= FUNÇÕES RESTANTES =================

-- Função para criar ESP completo (NOME, DISTÂNCIA, VIDA)
local function CreateESP(player)
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
        return
    end
    
    local character = player.Character
    local rootPart = character.HumanoidRootPart
    
    -- Remover ESP anterior se existir
    if ESPBillboards[player] then
        ESPBillboards[player]:Destroy()
        ESPBillboards[player] = nil
    end
    
    if ESPHighlights[player] then
        ESPHighlights[player]:Destroy()
        ESPHighlights[player] = nil
    end
    
    -- Criar Highlight (Efeito de destaque)
    if ESPEnabled then
        local highlight = Instance.new("Highlight")
        highlight.Adornee = character
        highlight.Parent = character
        highlight.FillColor = Color3.fromRGB(255, 255, 255) -- Branco
        highlight.FillTransparency = 0.3 -- Levemente transparente
        highlight.OutlineColor = Color3.fromRGB(0, 0, 0) -- Preto
        highlight.OutlineTransparency = 0 -- Borda sólida preta
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        
        ESPHighlights[player] = highlight
    end
    
    -- Criar BillboardGui para texto
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. player.Name
    billboard.Adornee = rootPart
    billboard.Size = UDim2.new(0, 200, 0, 150)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0) -- Ajustado para não sobrepor
    billboard.AlwaysOnTop = true
    billboard.Parent = rootPart
    
    -- Frame para organização
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1
    frame.Parent = billboard
    
    -- UIListLayout para organizar verticalmente
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 2)
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = frame
    
    -- NOME DO JOGADOR (SEMPRE MOSTRADO SE ESP ATIVADO)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255) -- Branco
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0) -- Contorno preto
    nameLabel.TextStrokeTransparency = 0
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.Visible = ESPEnabled
    nameLabel.LayoutOrder = 1
    nameLabel.Parent = frame
    
    -- DISTÂNCIA DO JOGADOR
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Name = "Distance"
    distanceLabel.Size = UDim2.new(1, 0, 0, 18)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = "Distância: 0"
    distanceLabel.TextColor3 = Color3.fromRGB(0, 255, 0) -- Verde
    distanceLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0) -- Contorno preto
    distanceLabel.TextStrokeTransparency = 0
    distanceLabel.Font = Enum.Font.Gotham
    distanceLabel.TextSize = 12
    distanceLabel.Visible = ESPDistanceEnabled
    distanceLabel.LayoutOrder = 2
    distanceLabel.Parent = frame
    
    -- VIDA DO JOGADOR
    local healthLabel = Instance.new("TextLabel")
    healthLabel.Name = "Health"
    healthLabel.Size = UDim2.new(1, 0, 0, 18)
    healthLabel.BackgroundTransparency = 1
    healthLabel.Text = "Vida: 100/100"
    healthLabel.TextColor3 = Color3.fromRGB(255, 50, 50) -- Vermelho
    healthLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0) -- Contorno preto
    healthLabel.TextStrokeTransparency = 0
    healthLabel.Font = Enum.Font.Gotham
    healthLabel.TextSize = 12
    healthLabel.Visible = ESPHealthEnabled
    healthLabel.LayoutOrder = 3
    healthLabel.Parent = frame
    
    -- Armazenar referências
    ESPBillboards[player] = billboard
    
    -- Conectar para quando o personagem mudar
    local connection
    connection = player.CharacterAdded:Connect(function(newChar)
        task.wait(0.5) -- Esperar personagem carregar
        if ESPEnabled or ESPDistanceEnabled or ESPHealthEnabled then
            CreateESP(player)
        end
    end)
    
    table.insert(ESPConnections, connection)
end

-- Função para atualizar ESP (DISTÂNCIA E VIDA)
local function UpdateESP()
    for player, billboard in pairs(ESPBillboards) do
        if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local character = player.Character
            local rootPart = character.HumanoidRootPart
            local humanoid = character:FindFirstChild("Humanoid")
            
            -- Atualizar distância se ativada
            if ESPDistanceEnabled then
                local distanceLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Distance")
                if distanceLabel then
                    local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if localRoot then
                        local distance = (rootPart.Position - localRoot.Position).Magnitude
                        distanceLabel.Text = "Distância: " .. math.floor(distance)
                    end
                end
            end
            
            -- Atualizar vida se ativada
            if ESPHealthEnabled then
                local healthLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Health")
                if healthLabel and humanoid then
                    healthLabel.Text = "Vida: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
                end
            end
        end
    end
end

-- Função para ativar/desativar ESP
local function ESPFunction(enabled)
    ESPEnabled = enabled
    
    if enabled then
        print("ESP ativado! Todos os jogadores ficarão brancos com bordas pretas.")
        
        -- Criar ESP para todos os jogadores existentes
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then -- Não aplicar em si mesmo
                CreateESP(player)
            end
        end
        
        -- Atualizar visibilidade dos nomes
        for _, billboard in pairs(ESPBillboards) do
            local nameLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Name")
            if nameLabel then
                nameLabel.Visible = true
            end
        end
        
    else
        print("ESP desativado!")
        
        -- Remover apenas os highlights e ocultar nomes
        for player, highlight in pairs(ESPHighlights) do
            if highlight then
                highlight:Destroy()
            end
        end
        
        -- Ocultar nomes mas manter billboards se outras funções estiverem ativas
        for _, billboard in pairs(ESPBillboards) do
            local nameLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Name")
            if nameLabel then
                nameLabel.Visible = false
            end
        end
        
        ESPHighlights = {}
    end
end

-- Função para ativar/desativar ESP DISTÂNCIA
local function ESPDistanceFunction(enabled)
    ESPDistanceEnabled = enabled
    
    if enabled then
        print("ESP distância ativado!")
        
        -- Criar ESP para todos se não existir
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and not ESPBillboards[player] then
                CreateESP(player)
            end
        end
        
        -- Atualizar visibilidade das distâncias
        for _, billboard in pairs(ESPBillboards) do
            local distanceLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Distance")
            if distanceLabel then
                distanceLabel.Visible = true
            end
        end
        
        -- Iniciar atualização contínua
        if not ESPUpdateConnection then
            ESPUpdateConnection = RunService.RenderStepped:Connect(UpdateESP)
        end
        
    else
        print("ESP distância desativado!")
        
        -- Ocultar distâncias
        for _, billboard in pairs(ESPBillboards) do
            local distanceLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Distance")
            if distanceLabel then
                distanceLabel.Visible = false
            end
        end
        
        -- Parar atualização se nada mais precisar
        if not ESPEnabled and not ESPHealthEnabled then
            if ESPUpdateConnection then
                ESPUpdateConnection:Disconnect()
                ESPUpdateConnection = nil
            end
        end
    end
end

-- Função para ativar/desativar ESP VIDA
local function ESPHealthFunction(enabled)
    ESPHealthEnabled = enabled
    
    if enabled then
        print("ESP vida ativado!")
        
        -- Criar ESP para todos se não existir
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and not ESPBillboards[player] then
                CreateESP(player)
            end
        end
        
        -- Atualizar visibilidade das vidas
        for _, billboard in pairs(ESPBillboards) do
            local healthLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Health")
            if healthLabel then
                healthLabel.Visible = true
            end
        end
        
        -- Iniciar atualização contínua
        if not ESPUpdateConnection then
            ESPUpdateConnection = RunService.RenderStepped:Connect(UpdateESP)
        end
        
    else
        print("ESP vida desativado!")
        
        -- Ocultar vidas
        for _, billboard in pairs(ESPBillboards) do
            local healthLabel = billboard:FindFirstChild("Frame"):FindFirstChild("Health")
            if healthLabel then
                healthLabel.Visible = false
            end
        end
        
        -- Parar atualização se nada mais precisar
        if not ESPEnabled and not ESPDistanceEnabled then
            if ESPUpdateConnection then
                ESPUpdateConnection:Disconnect()
                ESPUpdateConnection = nil
            end
        end
    end
end

-- Função para limpar ESP completamente
local function CleanupESP()
    -- Limpar highlights
    for player, highlight in pairs(ESPHighlights) do
        if highlight then
            highlight:Destroy()
        end
    end
    
    -- Limpar billboards
    for player, billboard in pairs(ESPBillboards) do
        if billboard then
            billboard:Destroy()
        end
    end
    
    -- Limpar conexões
    for _, connection in pairs(ESPConnections) do
        if connection then
            connection:Disconnect()
        end
    end
    
    -- Limpar tabelas
    ESPHighlights = {}
    ESPBillboards = {}
    ESPConnections = {}
    
    -- Parar atualização
    if ESPUpdateConnection then
        ESPUpdateConnection:Disconnect()
        ESPUpdateConnection = nil
    end
end

--// ================= INVISIBILIDADE =================

-- Função para definir transparência do personagem
local function setCharacterTransparency(transparency)
    pcall(function()
        local character = LocalPlayer.Character
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.Transparency = transparency
                end
            end
        end
    end)
end

-- Limpeza da invisibilidade
local function ForceCleanup()
    pcall(function()
        if currentSeat and currentSeat.Parent then
            currentSeat:Destroy()
        end
        currentSeat = nil
        
        for _, obj in pairs(workspace:GetChildren()) do
            if obj.Name == "CAI_InvisChair" then
                obj:Destroy()
            end
        end
        
        setCharacterTransparency(0)
        
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.Sit = false
                humanoid:ChangeState(Enum.HumanoidStateType.Running)
            end
        end
    end)
end

-- Ativar invisibilidade
local function EnableInvis()
    if invisOn then return end
    invisOn = true
    
    ForceCleanup()
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end
    
    local savedPos = hrp.CFrame
    setCharacterTransparency(invis_transparency)
    task.wait(0.05)
    
    local camera = workspace.CurrentCamera
    local oldCameraType = camera.CameraType
    local oldCameraCFrame = camera.CFrame
    
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CFrame = oldCameraCFrame
    
    local underMapPos = Vector3.new(hrp.Position.X, -30, hrp.Position.Z)
    character:MoveTo(underMapPos)
    task.wait(0.12)
    
    if hrp.Position.Y < voidLevelYThreshold then
        hrp.CFrame = savedPos
        invisOn = false
        setCharacterTransparency(0)
        camera.CameraType = oldCameraType
        return
    end
    
    local Seat = Instance.new("Seat")
    Seat.Name = "CAI_InvisChair"
    Seat.Size = Vector3.new(2, 0.2, 2)
    Seat.Transparency = 1
    Seat.CanCollide = false
    Seat.Anchored = false
    Seat.Parent = workspace
    Seat.CFrame = hrp.CFrame
    currentSeat = Seat
    
    local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
    if not torso then
        ForceCleanup()
        invisOn = false
        camera.CameraType = oldCameraType
        return
    end
    
    local Weld = Instance.new("Weld")
    Weld.Part0 = Seat
    Weld.Part1 = torso
    Weld.Parent = Seat
    
    task.wait(0.05)
    Seat.CFrame = savedPos
    task.wait(0.03)
    
    humanoid:ChangeState(Enum.HumanoidStateType.Seated)
    camera.CameraType = oldCameraType
    
    print("Invisibilidade ATIVA")
end

-- Desativar invisibilidade
local function DisableInvis()
    if not invisOn then return end
    invisOn = false
    ForceCleanup()
    print("Invisibilidade DESATIVADA")
end

-- Função principal para controlar invisibilidade
local function InvisibleFunction(enabled)
    InvisibleEnabled = enabled
    
    if enabled then
        print("Invisibilidade ativada!")
        EnableInvis()
    else
        print("Invisibilidade desativada!")
        DisableInvis()
    end
end

--// ================= VELOCIDADE COM BYPASS =================

-- Função para ativar velocidade com bypass
local function EnableSpeed()
    if SpeedConnection then return end
    
    print("Velocidade ativada com bypass!")
    
    -- Usar BodyVelocity para bypass de velocidade
    local function applyVelocity()
        if not Character then return end
        local rootPart = Character:FindFirstChild("HumanoidRootPart")
        local humanoid = Character:FindFirstChildOfClass("Humanoid")
        
        if not rootPart or not humanoid then return end
        
        -- Calcular velocidade baseada no slider (IntensityValue)
        local speedMultiplier = IntensityValue / 20 -- Converte de 1-2000 para 0.05-100
        if speedMultiplier < 1 then speedMultiplier = 1 end
        
        -- Direção do movimento
        local moveDirection = humanoid.MoveDirection
        if moveDirection.Magnitude > 0 then
            -- Aplicar velocidade usando BodyVelocity para bypass
            if not rootPart:FindFirstChild("SpeedVelocity") then
                local velocity = Instance.new("BodyVelocity")
                velocity.Name = "SpeedVelocity"
                velocity.MaxForce = Vector3.new(math.huge, 0, math.huge)
                velocity.Velocity = moveDirection * (16 * speedMultiplier) -- 16 é a velocidade normal
                velocity.P = 10000
                velocity.Parent = rootPart
            else
                local velocity = rootPart:FindFirstChild("SpeedVelocity")
                velocity.Velocity = moveDirection * (16 * speedMultiplier)
            end
        else
            -- Parar o movimento quando não há input
            if rootPart:FindFirstChild("SpeedVelocity") then
                local velocity = rootPart:FindFirstChild("SpeedVelocity")
                velocity.Velocity = Vector3.new(0, 0, 0)
            end
        end
    end
    
    -- Conexão para aplicar velocidade constantemente
    SpeedConnection = RunService.Heartbeat:Connect(function()
        if SpeedEnabled then
            applyVelocity()
        end
    end)
    
    -- Também aplicar velocidade normal para compatibilidade
    if Humanoid then
        Humanoid.WalkSpeed = IntensityValue / 10
    end
end

-- Função para desativar velocidade
local function DisableSpeed()
    print("Velocidade desativada!")
    
    -- Remover conexão
    if SpeedConnection then
        SpeedConnection:Disconnect()
        SpeedConnection = nil
    end
    
    -- Remover BodyVelocity
    if Character and Character:FindFirstChild("HumanoidRootPart") then
        local rootPart = Character.HumanoidRootPart
        local velocity = rootPart:FindFirstChild("SpeedVelocity")
        if velocity then
            velocity:Destroy()
        end
    end
    
    -- Restaurar velocidade normal
    if Humanoid then
        Humanoid.WalkSpeed = 16
    end
end

-- Função principal para controlar velocidade
local function SpeedFunction(enabled)
    SpeedEnabled = enabled
    
    if enabled then
        EnableSpeed()
    else
        DisableSpeed()
    end
end

-- Conectar evento de troca de personagem
charAddedConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    invisOn = false
    InvisibleEnabled = false
    ForceCleanup()
    
    -- Reaplicar configurações se necessário
    if SpeedEnabled then
        task.wait(1)
        EnableSpeed()
    end
    
    if InfiniteJumpEnabled then
        task.wait(1)
        LoadInfiniteJumpModule()
    end
    
    if FlyEnabled then
        task.wait(1)
        if FlyModule then
            FlyModule.Enable()
        end
    end
    
    if FlyCarEnabled then
        task.wait(1)
        LoadFlyCarV3Module()
        if FlyCarModule then
            FlyCarModule.Enable()
        end
    end
end)

--// SALVAR POSIÇÃO NO GuiService (persistente durante a sessão)
local function SaveGuiPosition(position)
    pcall(function()
        GuiService:SetAttribute("NeonGuiPosition", position)
    end)
end

local function LoadGuiPosition()
    return pcall(function()
        return GuiService:GetAttribute("NeonGuiPosition")
    end)
end

--// SISTEMA DE CLIQUE E ARRASTE ROBUSTO - CORRIGIDO E MELHORADO
-- Agora permite arrastar clicando no título ou na área de arrasto
local function AddDragAndClick(frame, dragTarget)
    local dragging = false
    local dragStart, frameStart
    local moveConnection
    
    local function UpdateDrag(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                frameStart.X.Scale, 
                frameStart.X.Offset + delta.X,
                frameStart.Y.Scale, 
                frameStart.Y.Offset + delta.Y
            )
            SaveGuiPosition(frame.Position)
        end
    end
    
    dragTarget.InputBegan:Connect(function(input, gameProcessed)
        -- Só arrastar se o clique foi no DragArea (título) e não em um elemento dentro
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed then
            dragging = true
            dragStart = input.Position
            frameStart = frame.Position
            
            -- Conectar para movimento do mouse
            moveConnection = UIS.InputChanged:Connect(UpdateDrag)
            
            -- Desconectar quando soltar o mouse
            UIS.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                    if moveConnection then
                        moveConnection:Disconnect()
                        moveConnection = nil
                    end
                end
            end)
        end
    end)
end

--// FUNÇÃO PARA CRIAR JANELA COM ARRASTE COMPLETO
function Library:CreateWindow(titleText)
    local ScreenGui = Instance.new("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"))
    ScreenGui.Name = "NeonCompactGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.DisplayOrder = 10000

    --// CARREGAR POSIÇÃO SALVA OU USAR A POSIÇÃO PADRÃO
    local savedPosition
    local success, loadedPosition = LoadGuiPosition()
    if success and loadedPosition then
        savedPosition = loadedPosition
    end

    --// 1. ÍCONE DE ABRIR/FECHAR (NO TOPO - SEMPRE FIXO)
    local OpenBtn = Instance.new("TextButton", ScreenGui)
    OpenBtn.Name = "TopButton"
    OpenBtn.Size = UDim2.new(0, 35, 0, 35)
    OpenBtn.Position = UDim2.new(0.5, -17, 0, 5) -- SEMPRE NO TOPO, CENTRALIZADO
    OpenBtn.BackgroundTransparency = 1 
    OpenBtn.Text = "⚒️"
    OpenBtn.TextSize = 25
    OpenBtn.Visible = true -- SEMPRE VISÍVEL
    OpenBtn.Active = true
    
    -- Adicionar um glow ao botão do topo para ficar mais visível
    local OpenBtnGlow = Instance.new("UIStroke", OpenBtn)
    OpenBtnGlow.Color = Theme.Accent
    OpenBtnGlow.Thickness = 1.5
    OpenBtnGlow.Transparency = 0.3

    --// 2. JANELA PRINCIPAL (ALTURA AUMENTADA PARA CABER TODOS OS TOGGLES)
    local Main = Instance.new("Frame", ScreenGui)
    Main.Name = "MainFrame"
    Main.Size = UDim2.new(0, 240, 0, 320) -- Aumentada para 320px de altura
    Main.Position = savedPosition or UDim2.new(0.5, -120, 0.5, -160) -- Ajustado para -160 (metade de 320)
    Main.BackgroundColor3 = Theme.Background
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = false 
    Main.Visible = false -- Começa invisível
    Main.Active = true
    
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = Theme.Accent
    MainStroke.Thickness = 1.6

    --// ÁREA DE ARRASTE DO TÍTULO (AGORA FUNCIONA!)
    local DragArea = Instance.new("TextLabel", Main)
    DragArea.Name = "DragArea"
    DragArea.Size = UDim2.new(0.7, 0, 0, 30)
    DragArea.Position = UDim2.new(0, 10, 0, 0)
    DragArea.BackgroundTransparency = 1
    DragArea.Text = titleText
    DragArea.TextColor3 = Theme.Text
    DragArea.Font = Enum.Font.GothamBold
    DragArea.TextSize = 14
    DragArea.TextXAlignment = Enum.TextXAlignment.Left
    DragArea.Active = true
    DragArea.Selectable = true

    -- Divisória
    local Div = Instance.new("Frame", Main)
    Div.Size = UDim2.new(1, -20, 0, 1)
    Div.Position = UDim2.new(0, 10, 0, 32)
    Div.BackgroundColor3 = Color3.fromRGB(50, 50, 50)

    -- Container principal (lista vertical de toggles/sliders)
    local MainContainer = Instance.new("ScrollingFrame", Main)
    MainContainer.Size = UDim2.new(1, -20, 1, -40)
    MainContainer.Position = UDim2.new(0, 10, 0, 35)
    MainContainer.BackgroundTransparency = 1
    MainContainer.ScrollBarThickness = 3
    MainContainer.ScrollBarImageColor3 = Theme.Accent
    MainContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local ElementsLayout = Instance.new("UIListLayout", MainContainer)
    ElementsLayout.Padding = UDim.new(0, 5)
    
    -- Ajustar o tamanho do canvas automaticamente
    ElementsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        MainContainer.CanvasSize = UDim2.new(0, 0, 0, ElementsLayout.AbsoluteContentSize.Y)
    end)

    --// LÓGICA DE ABRIR E FECHAR
    local isAnimating = false

    local function ToggleInterface()
        if isAnimating then return end
        isAnimating = true

        if Main.Visible then
            -- FECHAR
            local closeTween = TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 0, 0, 0),
                Position = OpenBtn.Position,
                BackgroundTransparency = 1
            })
            TweenService:Create(MainStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
            
            closeTween:Play()
            closeTween.Completed:Connect(function()
                Main.Visible = false
                isAnimating = false
            end)
        else
            -- ABRIR
            Main.Visible = true
            
            -- Carrega a posição salva para abrir no mesmo lugar
            local savedPos = savedPosition or UDim2.new(0.5, -120, 0.5, -160)
            
            -- Resetar estados
            Main.Size = UDim2.new(0, 0, 0, 0)
            Main.Position = savedPos
            Main.BackgroundTransparency = 1
            
            -- 1. Expandir na posição salva
            local openTween = TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 240, 0, 320),
                Position = savedPos,
                BackgroundTransparency = 0
            })
            TweenService:Create(MainStroke, TweenInfo.new(0.4), {Transparency = 0}):Play()
            openTween:Play()
            isAnimating = false
        end
    end

    --// CONECTAR AS FUNÇÕES AOS BOTÕES
    
    -- 1. Botão do Topo (Abre/Fecha) - SEMPRE VISÍVEL
    OpenBtn.MouseButton1Click:Connect(ToggleInterface)
    
    -- 2. Corpo Principal (Arrastar pelo título) - AGORA FUNCIONA!
    AddDragAndClick(Main, DragArea)

    --// FUNÇÕES PARA CRIAR ELEMENTOS
    local Elements = {}
    
    -- Função para criar Sliders
    function Elements:CreateSlider(text, min, max, default, callback)
        local SliderFrame = Instance.new("Frame", MainContainer)
        SliderFrame.Size = UDim2.new(1, 0, 0, 35)
        SliderFrame.BackgroundTransparency = 1
        
        local SliderLabel = Instance.new("TextLabel", SliderFrame)
        SliderLabel.Text = text
        SliderLabel.Size = UDim2.new(0.7, 0, 0, 15)
        SliderLabel.Position = UDim2.new(0, 0, 0, 0)
        SliderLabel.BackgroundTransparency = 1
        SliderLabel.TextColor3 = Theme.Text
        SliderLabel.Font = Enum.Font.Gotham
        SliderLabel.TextSize = 11
        SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local SliderBack = Instance.new("Frame", SliderFrame)
        SliderBack.Size = UDim2.new(1, 0, 0, 6)
        SliderBack.Position = UDim2.new(0, 0, 0, 20)
        SliderBack.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        SliderBack.BorderSizePixel = 0
        Instance.new("UICorner", SliderBack).CornerRadius = UDim.new(1, 0)
        
        local SliderFill = Instance.new("Frame", SliderBack)
        SliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        SliderFill.BackgroundColor3 = Theme.Accent
        SliderFill.BorderSizePixel = 0
        Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)
        
        local SliderButton = Instance.new("TextButton", SliderBack)
        SliderButton.Size = UDim2.new(0, 12, 0, 12)
        SliderButton.Position = UDim2.new((default - min) / (max - min), -6, 0, -3)
        SliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        SliderButton.Text = ""
        SliderButton.AutoButtonColor = false
        SliderButton.ZIndex = 2
        Instance.new("UICorner", SliderButton).CornerRadius = UDim.new(1, 0)
        
        local ValueLabel = Instance.new("TextLabel", SliderFrame)
        ValueLabel.Text = tostring(default)
        ValueLabel.Size = UDim2.new(0.25, 0, 0, 15)
        ValueLabel.Position = UDim2.new(0.75, -5, 0, 0)
        ValueLabel.BackgroundTransparency = 1
        ValueLabel.TextColor3 = Theme.Text
        ValueLabel.Font = Enum.Font.Gotham
        ValueLabel.TextSize = 11
        ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
        
        local dragging = false
        local connection
        local dragging = false
        local connection
        
        local function updateSlider(input)
            local sliderAbsolutePos = SliderBack.AbsolutePosition
            local sliderAbsoluteSize = SliderBack.AbsoluteSize
            
            -- Usar GetMouseLocation em vez de input.Position
            local mouseX = UIS:GetMouseLocation().X
            local relativeX = (mouseX - sliderAbsolutePos.X) / sliderAbsoluteSize.X
            relativeX = math.clamp(relativeX, 0, 1)
            
            local value = math.floor(min + (max - min) * relativeX)
            
            SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
            SliderButton.Position = UDim2.new(relativeX, -6, 0, -3)
            ValueLabel.Text = tostring(value)
            
            if callback then
                callback(value)
            end
        end
        

        local function startDragging(input, gameProcessed)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                updateSlider(input)
                
                -- Conectar eventos globais para arrastar
                connection = UIS.InputChanged:Connect(function(input)
                    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                        updateSlider(input)
                    end
                end)
            end
        end
        
        local function stopDragging()
            if dragging then
                dragging = false
                if connection then
                    connection:Disconnect()
                    connection = nil
                end
            end
        end
        
        -- Conectar eventos ao botão do slider
        SliderButton.InputBegan:Connect(startDragging)
        SliderButton.InputEnded:Connect(stopDragging)
        
        -- Permitir clicar na barra para definir valor
        SliderBack.InputBegan:Connect(startDragging)
        SliderBack.InputEnded:Connect(stopDragging)
        
        -- Parar de arrastar quando soltar em qualquer lugar
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                stopDragging()
            end
        end)
    end
    
    -- Função para criar Toggles
    function Elements:CreateToggle(text, callback)
        local Tgl = Instance.new("TextButton", MainContainer)
        Tgl.Size = UDim2.new(1, 0, 0, 26)
        Tgl.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        Tgl.Text = " " .. text
        Tgl.TextColor3 = Theme.Text
        Tgl.Font = Enum.Font.Gotham
        Tgl.TextSize = 11
        Tgl.TextXAlignment = Enum.TextXAlignment.Left
        Tgl.TextWrapped = true
        Instance.new("UICorner", Tgl).CornerRadius = UDim.new(0, 6)

        local Ind = Instance.new("Frame", Tgl)
        Ind.Size = UDim2.new(0, 18, 0, 8)
        Ind.Position = UDim2.new(1, -23, 0.5, -4)
        Ind.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        Instance.new("UICorner", Ind).CornerRadius = UDim.new(1, 0)

        local Ball = Instance.new("Frame", Ind)
        Ball.Size = UDim2.new(0, 6, 0, 6)
        Ball.Position = UDim2.new(0, 1, 0.5, -3)
        Ball.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
        Instance.new("UICorner", Ball).CornerRadius = UDim.new(1, 0)

        local on = false
        Tgl.MouseButton1Click:Connect(function()
            on = not on
            local targetColor = on and Theme.Accent or Color3.fromRGB(50, 50, 50)
            local targetPos = on and UDim2.new(1, -8, 0.5, -3) or UDim2.new(0, 1, 0.5, -3)
            
            TweenService:Create(Ind, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
            TweenService:Create(Ball, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Position = targetPos}):Play()
            callback(on)
        end)
    end
    
    return Elements
end

--// FUNÇÕES RESTANTES DOS BOTÕES

-- Função No Clip
local function NoclipFunction(enabled)
    if enabled then
        print("No clip ativado!")
        NoclipEnabled = true
    else
        print("No clip desativado!")
        NoclipEnabled = false
    end
end

-- Função Fling
local function FlingFunction(enabled)
    if enabled then
        print("Fling ativado!")
        FlingEnabled = true
    else
        print("Fling desativado!")
        FlingEnabled = false
    end
end

-- Função Anti Fling
local function AntiFlingFunction(enabled)
    if enabled then
        print("Anti fling ativado!")
        AntiFlingEnabled = true
    else
        print("Anti fling desativado!")
        AntiFlingEnabled = false
    end
end

-- Função para atualizar intensidade (usado pelo slider)
local function UpdateIntensity(value)
    IntensityValue = value
    print("Intensidade ajustada para:", value)
    
    -- Atualizar velocidade se estiver ativada
    if SpeedEnabled then
        if SpeedConnection then
            SpeedConnection:Disconnect()
            SpeedConnection = nil
        end
        EnableSpeed()
    end
    
    -- Atualizar infinito pulo se estiver ativado
    if InfiniteJumpEnabled and JumpModule then
        UpdateJumpPower()
    end
    
    -- Atualizar fly normal se estiver ativado
    if FlyEnabled and FlyModule then
        UpdateFlySpeed()
    end
    
    -- Atualizar fly car se estiver ativado
    if FlyCarEnabled and FlyCarModule then
        UpdateFlyCarV3Speed()
    end
end

-- Conexões para funcionalidades contínuas
local NoclipConnection

-- Sistema de No Clip
NoclipConnection = RunService.Stepped:Connect(function()
    if NoclipEnabled and Character then
        for _, part in pairs(Character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

--// CONEXÕES PARA NOVOS JOGADORES (ESP)
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        if ESPEnabled or ESPDistanceEnabled or ESPHealthEnabled then
            task.wait(0.5)
            CreateESP(player)
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    -- Limpar ESP do jogador que saiu
    if ESPHighlights[player] then
        ESPHighlights[player]:Destroy()
        ESPHighlights[player] = nil
    end
    if ESPBillboards[player] then
        ESPBillboards[player]:Destroy()
        ESPBillboards[player] = nil
    end
end)

---// INICIALIZAÇÃO
local Window = Library:CreateWindow("NEON HUB")

-- Slider principal (1 a 2000, valor padrão 1000)
Window:CreateSlider("Intensidade", 1, 2000, 1000, UpdateIntensity)

-- Todos os toggles em lista vertical com funções conectadas
Window:CreateToggle("ESP", function(v) 
    ESPFunction(v)
end)

Window:CreateToggle("ESP distância", function(v) 
    ESPDistanceFunction(v)
end)

Window:CreateToggle("ESP vida", function(v) 
    ESPHealthFunction(v)
end)

Window:CreateToggle("Invisível", function(v) 
    InvisibleFunction(v)
end)

Window:CreateToggle("Velocidade", function(v) 
    SpeedFunction(v)
end)

Window:CreateToggle("Infinito pulo", function(v) 
    InfiniteJumpFunction(v)
end)

Window:CreateToggle("Fly", function(v) 
    FlyFunction(v)
end)

Window:CreateToggle("Fly Car", function(v) 
    FlyCarFunction(v)
end)

Window:CreateToggle("No clip", function(v) 
    NoclipEnabled = v
    NoclipFunction(v)
end)

Window:CreateToggle("Fling", function(v) 
    FlingEnabled = v
    FlingFunction(v)
end)

Window:CreateToggle("Anti fling", function(v) 
    AntiFlingEnabled = v
    AntiFlingFunction(v)
end)

-- Conectar evento de character spawn para atualizar referências
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    
    -- Reaplicar configurações se necessário
    if InvisibleEnabled then
        InvisibleFunction(true)
    end
    if SpeedEnabled then
        task.wait(1)
        EnableSpeed()
    end
    if InfiniteJumpEnabled then
        task.wait(1)
        LoadInfiniteJumpModule()
    end
    if FlyEnabled then
        task.wait(1)
        if FlyModule then
            FlyModule.Enable()
        else
            LoadFlyModule()
            if FlyModule then
                FlyModule.Enable()
            end
        end
    end
    if FlyCarEnabled then
        task.wait(1)
        LoadFlyCarV3Module()
        if FlyCarModule then
            FlyCarModule.Enable()
        end
    end
    if ESPEnabled or ESPDistanceEnabled or ESPHealthEnabled then
        -- Limpar ESP antigo e recriar para todos
        CleanupESP()
        
        -- Recriar ESP para todos os jogadores
        task.wait(1)
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                CreateESP(player)
            end
        end
    end
end)

-- Criar ESP para jogadores existentes ao iniciar
task.wait(1)
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        CreateESP(player)
    end
end

print("============================================")
print("✅ Neon HUB carregado com sucesso!")
print("============================================")
print("📌 Clique no ícone ⚒️ no topo para abrir/fechar")
print("📌 Segure e arraste o TÍTULO para mover a janela")
print("")
print("✈️ FLY NORMAL:")
print("   • Ative o toggle 'Fly'")
print("   • Controles WASD + Space/E (subir) + Ctrl/Q (descer)")
print("   • Movimento baseado na câmera")
print("")
print("🚗 FLY CAR V3:")
print("   • Ative o toggle 'Fly Car'")
print("   • Mesmos controles do Fly Normal")
print("   • Funciona a pé e em veículos")
print("   • Inclui Anti-Fling + God Mode")
print("")
print("⚠️ ATENÇÃO: Fly e Fly Car são mutuamente exclusivos!")
print("   Ativar um automaticamente desativa o outro")
print("============================================")