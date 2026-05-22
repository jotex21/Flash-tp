-- // SERVICES
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local workspace = game:GetService("Workspace")
local PlayerGui = player:WaitForChild("PlayerGui")

-- // ARCHIVOS DE GUARDADO
local ArchivoConfig = "JOTEXHUB_FlashTP_Config.json"

-- // LAG ENGINE
local lagPower = 265
local laggerOnSteal = false

local function bomb(amt)
    local main, spam = {}, {{}}
    local z = spam[1]
    
    for i = 1, amt do 
        local t = {} 
        table.insert(z, t) 
        z = t 
    end
    
    local max = math.min(499999/(amt+2), 2000)
    for i = 1, max do 
        table.insert(main, spam) 
    end
    
    pcall(function() 
        game:GetService("RobloxReplicatedStorage").SetPlayerBlockList:FireServer(main) 
    end)
end

local function triggerLaggerOnSteal()
    if not laggerOnSteal then return end
    
    task.spawn(function()
        pcall(function() 
            game:GetService("NetworkClient"):SetOutgoingKBPSLimit(25000) 
        end)
        
        local start = tick()
        while (tick() - start) < 0.5 do 
            bomb(lagPower)
            task.wait(0.07)
        end
    end)
end

-- // PERSISTENCIA DE AJUSTES
local function GuardarAjustes(flashPercent, lagP, isLaggerOn, isMini, pos)
    local data = {
        flashPercent = flashPercent or 50,
        lagPower = lagP or 265,
        laggerOnSteal = isLaggerOn,
        minimo = isMini,
        posX = pos and pos.X.Scale or 0,
        posOffset = pos and pos.X.Offset or 15,
        posY = pos and pos.Y.Scale or 0,
        posYOffset = pos and pos.Y.Offset or 60
    }
    pcall(function() writefile(ArchivoConfig, HttpService:JSONEncode(data)) end)
end

local function CargarAjustes()
    if isfile(ArchivoConfig) then
        local s, r = pcall(function() return HttpService:JSONDecode(readfile(ArchivoConfig)) end)
        if s and r then return r end
    end
    return {flashPercent = 50, lagPower = 265, laggerOnSteal = false, minimo = false, posX = 0, posOffset = 15, posY = 0, posYOffset = 60}
end

local config = CargarAjustes()
local flashPercent = config.flashPercent
local lagPower = config.lagPower
local flashEnabled = true
local hubMinimized = config.minimo

-- // INTERFAZ PRINCIPAL
local function IniciarHub()
    if PlayerGui:FindFirstChild("JOTEXHUB_FlashTP") then
        PlayerGui:FindFirstChild("JOTEXHUB_FlashTP"):Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "JOTEXHUB_FlashTP"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    local Main = Instance.new("Frame", ScreenGui)
    Main.Size = hubMinimized and UDim2.new(0, 260, 0, 35) or UDim2.new(0, 260, 0, 285)
    Main.Position = UDim2.new(0, 15, 0, 60)
    
    -- Cores atualizadas para um Tema Dark Cyberpunk Premium
    Main.BackgroundColor3 = Color3.fromRGB(15, 17, 18)
    Main.BackgroundTransparency = 0.15
    Main.BorderSizePixel = 0
    Main.Active = true
    Main.Draggable = true
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
    
    -- Cores da Paleta Nova (Verde Cyber)
    local VerdeNeonBorda = Color3.fromRGB(0, 200, 115)
    local VerdeTextoAceso = Color3.fromRGB(0, 230, 130)
    local VerdeBotaoFundo = Color3.fromRGB(24, 32, 28)
    local VermelhoSuave = Color3.fromRGB(220, 76, 76)
    
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = VerdeNeonBorda
    MainStroke.Thickness = 1.8

    -- TOP BAR
    local Top = Instance.new("Frame", Main)
    Top.Size = UDim2.new(1, 0, 0, 35)
    Top.BackgroundTransparency = 1

    local Title = Instance.new("TextLabel", Top)
    Title.Size = UDim2.new(0, 210, 1, 0)
    Title.Position = UDim2.new(0, 12, 0, 0)
    Title.Text = "JOTEX HUB — Flash TP"
    Title.TextColor3 = VerdeTextoAceso
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 13
    Title.BackgroundTransparency = 1
    Title.TextXAlignment = Enum.TextXAlignment.Left

    local MinBtn = Instance.new("TextButton", Top)
    MinBtn.Size = UDim2.new(0, 24, 0, 24)
    MinBtn.Position = UDim2.new(1, -32, 0.5, -12)
    MinBtn.Text = hubMinimized and "+" or "—"
    MinBtn.TextColor3 = Color3.new(0.95, 0.95, 0.95)
    MinBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 34)
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.TextSize = 13
    Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", MinBtn).Color = VerdeNeonBorda

    -- CONTENIDO
    local Content = Instance.new("Frame", Main)
    Content.Size = UDim2.new(1, 0, 1, -35)
    Content.Position = UDim2.new(0, 0, 0, 35)
    Content.BackgroundTransparency = 1
    Content.Visible = not hubMinimized

    -- Botão ALIGN CAMERA (Com Gradiente Neon)
    local CamBtn = Instance.new("TextButton", Content)
    CamBtn.Size = UDim2.new(0.92, 0, 0, 34)
    CamBtn.Position = UDim2.new(0.04, 0, 0.03, 0)
    CamBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    CamBtn.Text = "ALIGN CAMERA"
    CamBtn.TextColor3 = Color3.fromRGB(15, 17, 18) -- Texto Escuro para contraste com o gradiente claro
    CamBtn.Font = Enum.Font.GothamBold
    CamBtn.TextSize = 13
    Instance.new("UICorner", CamBtn).CornerRadius = UDim.new(0, 6)

    local CamGradient = Instance.new("UIGradient", CamBtn)
    CamGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 240, 130)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 180, 90))
    })

    -- Flash Toggle
    local ToggleBtn = Instance.new("TextButton", Content)
    ToggleBtn.Size = UDim2.new(0.92, 0, 0, 32)
    ToggleBtn.Position = UDim2.new(0.04, 0, 0.20, 0)
    ToggleBtn.BackgroundColor3 = VerdeBotaoFundo
    ToggleBtn.Text = "FLASH: ON"
    ToggleBtn.TextColor3 = VerdeTextoAceso
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.TextSize = 12
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)
    local ToggleStroke = Instance.new("UIStroke", ToggleBtn)
    ToggleStroke.Color = VerdeNeonBorda
    ToggleStroke.Thickness = 1

    -- Flash % Box
    local FlashBox = Instance.new("TextBox", Content)
    FlashBox.PlaceholderText = "Flash % (1-100)"
    FlashBox.Size = UDim2.new(0.92, 0, 0, 28)
    FlashBox.Position = UDim2.new(0.04, 0, 0.37, 0)
    FlashBox.BackgroundColor3 = Color3.fromRGB(10, 11, 12)
    FlashBox.Text = tostring(flashPercent)
    FlashBox.TextColor3 = Color3.new(0.95, 0.95, 0.95)
    FlashBox.Font = Enum.Font.Gotham
    FlashBox.TextSize = 12
    Instance.new("UICorner", FlashBox).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", FlashBox).Color = Color3.fromRGB(40, 50, 45)

    -- Lagger Toggle
    local LaggerToggle = Instance.new("TextButton", Content)
    LaggerToggle.Size = UDim2.new(0.92, 0, 0, 32)
    LaggerToggle.Position = UDim2.new(0.04, 0, 0.53, 0)
    LaggerToggle.BackgroundColor3 = VerdeBotaoFundo
    LaggerToggle.Text = "LAGGER ON STEAL: " .. (laggerOnSteal and "ON" or "OFF")
    LaggerToggle.TextColor3 = laggerOnSteal and VerdeTextoAceso or VermelhoSuave
    LaggerToggle.Font = Enum.Font.GothamBold
    LaggerToggle.TextSize = 11
    Instance.new("UICorner", LaggerToggle).CornerRadius = UDim.new(0, 6)
    local LaggerStroke = Instance.new("UIStroke", LaggerToggle)
    LaggerStroke.Color = laggerOnSteal and VerdeNeonBorda or Color3.fromRGB(120, 50, 50)
    LaggerStroke.Thickness = 1

    -- Lag Power Box
    local PowerBox = Instance.new("TextBox", Content)
    PowerBox.PlaceholderText = "Lag Power (Sin limite)"
    PowerBox.Size = UDim2.new(0.92, 0, 0, 28)
    PowerBox.Position = UDim2.new(0.04, 0, 0.70, 0)
    PowerBox.BackgroundColor3 = Color3.fromRGB(10, 11, 12)
    PowerBox.Text = tostring(lagPower)
    PowerBox.TextColor3 = Color3.new(0.95, 0.95, 0.95)
    PowerBox.Font = Enum.Font.Gotham
    PowerBox.TextSize = 12
    Instance.new("UICorner", PowerBox).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", PowerBox).Color = Color3.fromRGB(40, 50, 45)

    -- DISCORD LINK
    local DiscordLabel = Instance.new("TextLabel", Content)
    DiscordLabel.Size = UDim2.new(0.92, 0, 0, 20)
    DiscordLabel.Position = UDim2.new(0.04, 0, 0.87, 0)
    DiscordLabel.BackgroundTransparency = 1
    DiscordLabel.Text = "discord.gg/Gt5cVvtFv3"
    DiscordLabel.TextColor3 = Color3.fromRGB(100, 150, 120)
    DiscordLabel.Font = Enum.Font.GothamBold
    DiscordLabel.TextSize = 11

    -- EVENTOS
    CamBtn.MouseButton1Click:Connect(function()
        local camera = workspace.CurrentCamera
        if camera and camera.CameraType == Enum.CameraType.Custom then
            local currentCFrame = camera.CFrame
            local x, y, z = currentCFrame:ToOrientation()
            camera.CFrame = CFrame.new(currentCFrame.Position) * CFrame.fromOrientation(math.rad(38), y, z)
        end
    end)

    MinBtn.MouseButton1Click:Connect(function()
        hubMinimized = not hubMinimized
        Content.Visible = not hubMinimized
        MinBtn.Text = hubMinimized and "+" or "—"
        Main:TweenSize(hubMinimized and UDim2.new(0, 260, 0, 35) or UDim2.new(0, 260, 0, 285), "Out", "Quad", 0.2, true)
        GuardarAjustes(flashPercent, lagPower, laggerOnSteal, hubMinimized, Main.Position)
    end)

    Main:GetPropertyChangedSignal("Position"):Connect(function()
        GuardarAjustes(flashPercent, lagPower, laggerOnSteal, hubMinimized, Main.Position)
    end)

    ToggleBtn.MouseButton1Click:Connect(function()
        flashEnabled = not flashEnabled
        ToggleBtn.Text = flashEnabled and "FLASH: ON" or "FLASH: OFF"
        ToggleBtn.TextColor3 = flashEnabled and VerdeTextoAceso or VermelhoSuave
        ToggleStroke.Color = flashEnabled and VerdeNeonBorda or VermelhoSuave
    end)

    LaggerToggle.MouseButton1Click:Connect(function()
        laggerOnSteal = not laggerOnSteal
        LaggerToggle.Text = "LAGGER ON STEAL: " .. (laggerOnSteal and "ON" or "OFF")
        LaggerToggle.TextColor3 = laggerOnSteal and VerdeTextoAceso or VermelhoSuave
        LaggerStroke.Color = laggerOnSteal and VerdeNeonBorda or Color3.fromRGB(120, 50, 50)
        GuardarAjustes(flashPercent, lagPower, laggerOnSteal, hubMinimized, Main.Position)
    end)

    FlashBox.FocusLost:Connect(function()
        local num = tonumber(FlashBox.Text)
        if num then flashPercent = math.clamp(num, 1, 100) end
        FlashBox.Text = tostring(flashPercent)
        GuardarAjustes(flashPercent, lagPower, laggerOnSteal, hubMinimized, Main.Position)
    end)

    PowerBox.FocusLost:Connect(function()
        local num = tonumber(PowerBox.Text)
        if num then lagPower = num end
        PowerBox.Text = tostring(lagPower)
        GuardarAjustes(flashPercent, lagPower, laggerOnSteal, hubMinimized, Main.Position)
    end)

    -- // FLASH + LAGGER LOGIC
    ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
        if not flashEnabled then return end
        local start = os.clock()
        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not prompt or not prompt.Parent then conn:Disconnect() return end
            if (os.clock() - start) / prompt.HoldDuration >= (flashPercent / 100) then
                conn:Disconnect()
                local tool = player.Character:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
                triggerLaggerOnSteal()
            end
        end)
        prompt.PromptButtonHoldEnded:Connect(function() if conn then conn:Disconnect() end end)
    end)
end

IniciarHub()
