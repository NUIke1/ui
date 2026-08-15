--作者现在qq名字瞰qq号3970846924
--我自愿开源，各位脚本作者可参考
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

WindUI:SetTheme("Red")

local Window = WindUI:CreateWindow({
    Title = "Open Sentienl",
    Icon = "sparkles",
    Author = "3970846924",
    Folder = "Sentienl",
    Size = UDim2.fromOffset(640, 540),
    Theme = "Dark",
    Acrylic = true,
    SideBarWidth = 200,
    BackgroundImageTransparency = 0.7,
    Background = "https://raw.githubusercontent.com/NUIke1/7788/refs/heads/main/Image_1785786372922_113.webp",
    User = {
        Enabled = true,
        Anonymous = false,
        Callback = function()
            WindUI:Notify({
                Title = "资料",
                Content = "感谢游玩",
                Duration = 2
            })
        end
    }
})

Window:Tag({
    Title = "本人已退圈",
    Color = Color3.fromHex("#30ff6a")
})

Window:Tag({
    Title = "继承Sentienl hub的最后一个作品",
    Color = Color3.fromHex("#315dff")
})

Window:CreateTopbarButton("theme-switcher", "moon", function()
    WindUI:SetTheme(WindUI:GetCurrentTheme() == "Red" and "Dark")
    WindUI:Notify({
        Title = "主题已更改",
        Content = "当前主题: " .. WindUI:GetCurrentTheme(),
        Duration = 2
    })
end, 990)

local MainSection = Window:Section({ Title = "Main", Opened = true })
local ESPTab = MainSection:Tab({ Title = "ESP", Icon = "eye", Desc = "透视功能" })
local PlayerTab = MainSection:Tab({ Title = "玩家", Icon = "user", Desc = "玩家功能" })

local ESPLibrary = loadstring(game:HttpGet("https://raw.githubusercontent.com/TheHunterSolo1/Scripts/main/ESPLibrary"))()
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local PlayerESPEnabled = false
local EntityESPEnabled = false
local ScrapESPEnabled = false
local AutoCollectScrap = false
local ESPObjects = {}
local EntityESPObjects = {}
local ScrapESPObjects = {}
local CurrentMonsters = {}

local AutoQTEEnabled = false
local AutoRepairEnabled = false
local QTEHitCount = 0
local QTEMissCount = 0
local QTELastPress = 0

local RemoveFogEnabled = false
local SpeedEnabled = false
local JumpBypassEnabled = false
local CurrentSpeed = 16

local ThirdPersonHandler = {enabled = false, offset = Vector3.new(2, 0, 6), angleX = 0, angleY = 0}
local ThirdX, ThirdY, ThirdZ = 2, 0, 6
local IsTouching = false
local LastTouchX = 0
local LastTouchY = 0

local function ThirdPersonStep()
    if not ThirdPersonHandler.enabled then return end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not cam or not char then return end
    
    local head = char:FindFirstChild("Head")
    if not head then return end
    
    cam.CameraType = Enum.CameraType.Scriptable
    
    local offset = ThirdPersonHandler.offset
    local rotatedOffset = CFrame.Angles(0, ThirdPersonHandler.angleX, 0) * CFrame.Angles(ThirdPersonHandler.angleY, 0, 0) * offset
    local targetPos = head.Position + rotatedOffset
    
    cam.CFrame = CFrame.new(targetPos, head.Position)
    
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name == "Head" then
            part.LocalTransparencyModifier = 0
        elseif part:IsA("Accessory") and part:FindFirstChild("Handle") then
            part.Handle.LocalTransparencyModifier = 0
        end
    end
end

pcall(function() RunService:UnbindFromRenderStep("THIRD_PERSON_SYS") end)

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if ThirdPersonHandler.enabled then
        ThirdPersonHandler.enabled = false
        task.wait(0.1)
        ThirdPersonHandler.enabled = true
    end
end)

local function ToggleThirdPerson(state)
    ThirdPersonHandler.enabled = state
    if state then
        RunService:BindToRenderStep("THIRD_PERSON_SYS", Enum.RenderPriority.Camera.Value + 1, ThirdPersonStep)
        WindUI:Notify({
            Title = "第三人称",
            Content = "已开启 (滑动屏幕旋转视角)",
            Duration = 3
        })
    else
        pcall(function() RunService:UnbindFromRenderStep("THIRD_PERSON_SYS") end)
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name == "Head" then
                    part.LocalTransparencyModifier = 1
                elseif part:IsA("Accessory") and part:FindFirstChild("Handle") then
                    part.Handle.LocalTransparencyModifier = 1
                end
            end
        end
        local cam = workspace.CurrentCamera
        if cam then
            cam.CameraType = Enum.CameraType.Custom
        end
        WindUI:Notify({
            Title = "第三人称",
            Content = "已关闭",
            Duration = 2
        })
    end
end

local function OnTouchBegan(input)
    if not ThirdPersonHandler.enabled then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        IsTouching = true
        LastTouchX = input.Position.X
        LastTouchY = input.Position.Y
    end
end

local function OnTouchMoved(input)
    if not ThirdPersonHandler.enabled or not IsTouching then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        local deltaX = input.Position.X - LastTouchX
        local deltaY = input.Position.Y - LastTouchY
        LastTouchX = input.Position.X
        LastTouchY = input.Position.Y
        
        ThirdPersonHandler.angleX = ThirdPersonHandler.angleX - deltaX * 0.008
        ThirdPersonHandler.angleY = math.clamp(ThirdPersonHandler.angleY - deltaY * 0.008, -1.2, 1.2)
    end
end

UIS.InputBegan:Connect(OnTouchBegan)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        IsTouching = false
    end
end)
UIS.InputChanged:Connect(OnTouchMoved)

local function TogglePlayerESP(state)
    PlayerESPEnabled = state
    if state then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                ESPLibrary:AddESP({
                    Object = player.Character,
                    Text = player.Name,
                    Color = player.TeamColor.Color
                })
                ESPObjects[player] = player.Character
            end
        end
    else
        for player, character in pairs(ESPObjects) do
            ESPLibrary:RemoveESP(character)
        end
        ESPObjects = {}
    end
end

local function GetEntities()
    local entities = {}
    local entityFolder = Workspace:FindFirstChild("Entities")
    if entityFolder then
        for _, child in pairs(entityFolder:GetChildren()) do
            if child:IsA("Model") and child:FindFirstChild("HumanoidRootPart") then
                table.insert(entities, child)
            end
        end
    end
    return entities
end

local function ToggleEntityESP(state)
    EntityESPEnabled = state
    if state then
        for _, entity in pairs(GetEntities()) do
            ESPLibrary:AddESP({
                Object = entity,
                Text = entity.Name,
                Color = Color3.fromRGB(255, 100, 100)
            })
            EntityESPObjects[entity] = entity
        end
    else
        for entity, _ in pairs(EntityESPObjects) do
            ESPLibrary:RemoveESP(entity)
        end
        EntityESPObjects = {}
    end
end

local function GetScraps()
    local scraps = {}
    local currentMap = Workspace:FindFirstChild("CurrentMap")
    if not currentMap then return scraps end
    
    local scrapWorld = currentMap:FindFirstChild("FH_ScrapWorld")
    if not scrapWorld then return scraps end
    
    for _, child in pairs(scrapWorld:GetChildren()) do
        if child:IsA("Model") then
            local scrapName = child.Name
            if string.find(scrapName, "FH_Scrap_") then
                local union = child:FindFirstChild("Union")
                if union then
                    local prompt = union:FindFirstChild("ProximityPrompt")
                    if prompt then
                        table.insert(scraps, {
                            Model = child,
                            Union = union,
                            Prompt = prompt,
                            Name = scrapName
                        })
                    end
                end
            end
        end
    end
    return scraps
end

local function ToggleScrapESP(state)
    ScrapESPEnabled = state
    if state then
        for _, scrapData in pairs(GetScraps()) do
            local displayName = string.gsub(scrapData.Name, "FH_Scrap_", "")
            ESPLibrary:AddESP({
                Object = scrapData.Union,
                Text = displayName,
                Color = Color3.fromRGB(0, 150, 255)
            })
            ScrapESPObjects[scrapData.Union] = scrapData
        end
    else
        for union, _ in pairs(ScrapESPObjects) do
            ESPLibrary:RemoveESP(union)
        end
        ScrapESPObjects = {}
    end
end

local function CollectScrap(scrapData)
    if not scrapData or not scrapData.Prompt then return end
    pcall(function()
        scrapData.Prompt:InputHoldBegin()
        task.wait(0.1)
        scrapData.Prompt:InputHoldEnd()
    end)
end

local function TeleportToNearestScrap()
    if not ScrapESPEnabled then
        WindUI:Notify({
            Title = "提示",
            Content = "请先启用废料ESP",
            Duration = 2
        })
        return
    end
    
    local nearest = nil
    local nearestDist = math.huge
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local root = character.HumanoidRootPart
    
    for union, scrapData in pairs(ScrapESPObjects) do
        if union and union:IsA("BasePart") then
            local dist = (root.Position - union.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = scrapData
            end
        end
    end
    
    if nearest and nearest.Union then
        root.CFrame = nearest.Union.CFrame + Vector3.new(0, 2, 0)
        task.wait(0.1)
        CollectScrap(nearest)
        local name = string.gsub(nearest.Name, "FH_Scrap_", "")
        WindUI:Notify({
            Title = "传送拾取",
            Content = "已拾取 " .. name,
            Duration = 2
        })
    else
        WindUI:Notify({
            Title = "传送拾取",
            Content = "未找到可拾取的废料",
            Duration = 2
        })
    end
end

local function GetNeedleFromUI(gui)
    if not gui then return nil end
    local root = gui:FindFirstChild("Root")
    if not root then return nil end
    local bar = root:FindFirstChild("SkillBar")
    if not bar then return nil end
    local needle = bar:FindFirstChild("Needle")
    local zone = bar:FindFirstChild("Zone")
    if not needle or not zone then return nil end
    return {
        Needle = needle.Position.X.Scale,
        ZoneStart = zone.Position.X.Scale,
        ZoneEnd = zone.Position.X.Scale + zone.Size.X.Scale
    }
end

local function IsNeedleInZone(gui)
    local data = GetNeedleFromUI(gui)
    if not data then return false end
    return data.Needle >= data.ZoneStart and data.Needle <= data.ZoneEnd
end

local function PressSpace()
    if tick() - QTELastPress < 0.15 then return end
    QTELastPress = tick()
    local args = {
        KeyCode = Enum.KeyCode.Space,
        UserInputType = Enum.UserInputType.Keyboard,
        UserInputState = Enum.UserInputState.Begin
    }
    UIS.InputBegan:Fire(args)
    task.wait(0.03)
    args.UserInputState = Enum.UserInputState.End
    UIS.InputEnded:Fire(args)
end

local function IsQTEActive(guiName)
    local gui = LocalPlayer.PlayerGui:FindFirstChild(guiName)
    if not gui then return false end
    return gui.Enabled == true and gui.Visible == true
end

local function GetPowerBox()
    local currentMap = Workspace:FindFirstChild("CurrentMap")
    if not currentMap then return nil end
    for _, child in pairs(currentMap:GetDescendants()) do
        if child:IsA("Model") and child.Name == "ElevatorBreaker" then
            return child
        end
        if child:IsA("BasePart") and child.Name == "ElevatorBreaker" then
            return child
        end
    end
    return nil
end

local function TeleportToPowerBox()
    local powerBox = GetPowerBox()
    if not powerBox then
        WindUI:Notify({
            Title = "提示",
            Content = "未找到配电箱",
            Duration = 2
        })
        return
    end
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local root = character.HumanoidRootPart
    local pos
    if powerBox:IsA("Model") and powerBox.PrimaryPart then
        pos = powerBox.PrimaryPart.Position
    elseif powerBox:IsA("BasePart") then
        pos = powerBox.Position
    else
        pos = powerBox:GetPivot().Position
    end
    if pos then
        root.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
        WindUI:Notify({
            Title = "传送完成",
            Content = "已传送到配电箱",
            Duration = 2
        })
    end
end

local function RemoveAllFogEffects()
    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("Atmosphere") or v:IsA("ColorCorrectionEffect") or 
           v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or 
           v:IsA("DepthOfFieldEffect") then
            v:Destroy()
        end
    end
    
    Lighting.Brightness = 1
    Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    Lighting.GlobalShadows = true
    Lighting.ShadowSoftness = 0
    Lighting.FogEnd = 100000
    Lighting.FogStart = 0
    Lighting.ClockTime = 12
    Lighting.EnvironmentDiffuseScale = 1
    Lighting.EnvironmentSpecularScale = 1
end

local function ToggleRemoveFog(state)
    RemoveFogEnabled = state
    if state then
        RemoveAllFogEffects()
        WindUI:Notify({
            Title = "去除雾效",
            Content = "已开启，所有雾效/光照效果已移除",
            Duration = 2
        })
    else
        WindUI:Notify({
            Title = "去除雾效",
            Content = "已关闭",
            Duration = 2
        })
    end
end

local function ApplySpeed()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = CurrentSpeed
        end
    end
end

local function ToggleSpeed(state)
    SpeedEnabled = state
    if state then
        ApplySpeed()
        WindUI:Notify({
            Title = "移动速度",
            Content = "已开启，当前速度: " .. CurrentSpeed,
            Duration = 2
        })
    else
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 16
            end
        end
        WindUI:Notify({
            Title = "移动速度",
            Content = "已关闭",
            Duration = 2
        })
    end
end

local function ToggleJumpBypass(state)
    JumpBypassEnabled = state
    if state then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                hum.UseJumpPower = true
                hum.JumpHeight = 7.5
            end
        end
        WindUI:Notify({
            Title = "跳跃绕过",
            Content = "已开启，跳跃冷却已移除",
            Duration = 2
        })
    else
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                hum.UseJumpPower = false
                hum.JumpHeight = 4.5
            end
        end
        WindUI:Notify({
            Title = "跳跃绕过",
            Content = "已关闭",
            Duration = 2
        })
    end
end

-- ============ ESP Tab ============
ESPTab:Paragraph({
    Title = "🎯 ESP透视",
    Desc = "玩家/实体/废料透视",
    Image = "eye",
    ImageSize = 20
})

ESPTab:Divider()

local espToggle = ESPTab:Toggle({
    Title = "启用玩家ESP",
    Default = false,
    Callback = function(value)
        TogglePlayerESP(value)
    end
})

local entityToggle = ESPTab:Toggle({
    Title = "启用实体ESP",
    Default = false,
    Callback = function(value)
        ToggleEntityESP(value)
    end
})

ESPTab:Divider()

local scrapToggle = ESPTab:Toggle({
    Title = "启用废料ESP",
    Default = false,
    Callback = function(value)
        ToggleScrapESP(value)
    end
})

local autoCollectToggle = ESPTab:Toggle({
    Title = "自动拾取废料",
    Default = false,
    Callback = function(value)
        AutoCollectScrap = value
        if value then
            WindUI:Notify({
                Title = "自动拾取",
                Content = "靠近废料时自动拾取",
                Duration = 2
            })
        end
    end
})

local teleportButton = ESPTab:Button({
    Title = "传送拾取最近废料",
    Callback = function()
        TeleportToNearestScrap()
    end
})

ESPTab:Divider()

local distanceToggle = ESPTab:Toggle({
    Title = "显示距离",
    Default = true,
    Callback = function(value)
        ESPLibrary.Settings.Distance = value
    end
})

local tracerToggle = ESPTab:Toggle({
    Title = "显示射线",
    Default = true,
    Callback = function(value)
        ESPLibrary.Settings.Tracers = value
    end
})

local arrowToggle = ESPTab:Toggle({
    Title = "显示箭头",
    Default = false,
    Callback = function(value)
        ESPLibrary.Settings.Arrows = value
    end
})

local rainbowToggle = ESPTab:Toggle({
    Title = "彩虹模式",
    Default = false,
    Callback = function(value)
        ESPLibrary.Settings.Rainbow = value
    end
})

ESPTab:Divider()

local espModeDropdown = ESPTab:Dropdown({
    Title = "ESP模式",
    Values = {"Highlight/Text", "Highlight", "Text"},
    Default = "Highlight/Text",
    Callback = function(value)
        ESPLibrary.Settings.ESPMode = value
    end
})

local textSizeSlider = ESPTab:Slider({
    Title = "文字大小",
    Value = { Min = 12, Max = 40, Default = 25 },
    Callback = function(value)
        ESPLibrary.Settings.TextSize = value
    end
})

local fadeSlider = ESPTab:Slider({
    Title = "淡入淡出时间",
    Value = { Min = 0, Max = 2, Default = 0.7 },
    Step = 0.1,
    Callback = function(value)
        ESPLibrary.Settings.FadeTime = value
    end
})

local renderSlider = ESPTab:Slider({
    Title = "渲染速度",
    Value = { Min = 10, Max = 240, Default = 60 },
    Callback = function(value)
        ESPLibrary.Settings.RenderTime = value
    end
})

local maxDistSlider = ESPTab:Slider({
    Title = "最大距离",
    Value = { Min = 100, Max = 999999, Default = 999999 },
    Callback = function(value)
        ESPLibrary.Settings.MaxDistance = value
    end
})

ESPTab:Divider()

local fontDropdown = ESPTab:Dropdown({
    Title = "字体选择",
    Values = {"RobotoMono", "Gotham", "Arial", "SourceSans", "Highway", "Fantasy"},
    Default = "RobotoMono",
    Callback = function(value)
        ESPLibrary:SetFont(Enum.Font[value])
    end
})

ESPTab:Divider()

local function ShowMonsterPrediction()
    if #CurrentMonsters == 0 then
        WindUI:Notify({
            Title = "怪物预测",
            Content = "尚未接收到怪物数据，请等待游戏开始",
            Duration = 4
        })
        return
    end
    
    local monsterList = table.concat(CurrentMonsters, "、")
    WindUI:Notify({
        Title = "今晚刷新怪物",
        Content = monsterList,
        Duration = 6
    })
end

ESPTab:Button({
    Title = "预测今晚怪物",
    Callback = function()
        ShowMonsterPrediction()
    end
})

ESPTab:Divider()

local function RefreshPlayerESP()
    if not PlayerESPEnabled then return end
    for player, character in pairs(ESPObjects) do
        ESPLibrary:RemoveESP(character)
    end
    ESPObjects = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            ESPLibrary:AddESP({
                Object = player.Character,
                Text = player.Name,
                Color = player.TeamColor.Color
            })
            ESPObjects[player] = player.Character
        end
    end
end

local function RefreshEntityESP()
    if not EntityESPEnabled then return end
    for entity, _ in pairs(EntityESPObjects) do
        ESPLibrary:RemoveESP(entity)
    end
    EntityESPObjects = {}
    for _, entity in pairs(GetEntities()) do
        ESPLibrary:AddESP({
            Object = entity,
            Text = entity.Name,
            Color = Color3.fromRGB(255, 100, 100)
        })
        EntityESPObjects[entity] = entity
    end
end

local function RefreshScrapESP()
    if not ScrapESPEnabled then return end
    for union, _ in pairs(ScrapESPObjects) do
        ESPLibrary:RemoveESP(union)
    end
    ScrapESPObjects = {}
    for _, scrapData in pairs(GetScraps()) do
        local displayName = string.gsub(scrapData.Name, "FH_Scrap_", "")
        ESPLibrary:AddESP({
            Object = scrapData.Union,
            Text = displayName,
            Color = Color3.fromRGB(0, 150, 255)
        })
        ScrapESPObjects[scrapData.Union] = scrapData
    end
end

ESPTab:Button({
    Title = "刷新ESP",
    Callback = function()
        RefreshPlayerESP()
        RefreshEntityESP()
        RefreshScrapESP()
        WindUI:Notify({
            Title = "已刷新",
            Content = "ESP已刷新",
            Duration = 2
        })
    end
})

-- ============ Player Tab ============
PlayerTab:Paragraph({
    Title = "⚡ 玩家功能",
    Desc = "移动速度/跳跃/第三人称",
    Image = "user",
    ImageSize = 20
})

PlayerTab:Divider()

local speedToggle = PlayerTab:Toggle({
    Title = "移动速度修改",
    Default = false,
    Callback = function(value)
        ToggleSpeed(value)
    end
})

local speedSlider = PlayerTab:Slider({
    Title = "速度数值",
    Value = { Min = 16, Max = 500, Default = 16 },
    Callback = function(value)
        CurrentSpeed = value
        if SpeedEnabled then
            ApplySpeed()
        end
    end
})

PlayerTab:Divider()

local jumpToggle = PlayerTab:Toggle({
    Title = "跳跃冷却绕过",
    Default = false,
    Callback = function(value)
        ToggleJumpBypass(value)
    end
})

PlayerTab:Divider()

local thirdPersonToggle = PlayerTab:Toggle({
    Title = "第三人称",
    Default = false,
    Callback = function(value)
        ToggleThirdPerson(value)
    end
})

local thirdPersonX = PlayerTab:Slider({
    Title = "X偏移 (左右)",
    Value = { Min = -10, Max = 10, Default = 2 },
    Step = 0.5,
    Callback = function(value)
        ThirdX = value
        ThirdPersonHandler.offset = Vector3.new(ThirdX, ThirdY, ThirdZ)
        if ThirdPersonHandler.enabled then
            ThirdPersonStep()
        end
    end
})

local thirdPersonY = PlayerTab:Slider({
    Title = "Y偏移 (上下)",
    Value = { Min = -10, Max = 10, Default = 0 },
    Step = 0.5,
    Callback = function(value)
        ThirdY = value
        ThirdPersonHandler.offset = Vector3.new(ThirdX, ThirdY, ThirdZ)
        if ThirdPersonHandler.enabled then
            ThirdPersonStep()
        end
    end
})

local thirdPersonZ = PlayerTab:Slider({
    Title = "Z偏移 (前后)",
    Value = { Min = -10, Max = 10, Default = 6 },
    Step = 0.5,
    Callback = function(value)
        ThirdZ = value
        ThirdPersonHandler.offset = Vector3.new(ThirdX, ThirdY, ThirdZ)
        if ThirdPersonHandler.enabled then
            ThirdPersonStep()
        end
    end
})

PlayerTab:Divider()

local removeFogToggle = PlayerTab:Toggle({
    Title = "去除雾效/光照",
    Default = false,
    Callback = function(value)
        ToggleRemoveFog(value)
    end
})

PlayerTab:Button({
    Title = "立即清除雾效",
    Callback = function()
        RemoveAllFogEffects()
        WindUI:Notify({
            Title = "已清除",
            Content = "所有雾效/光照效果已移除",
            Duration = 2
        })
    end
})

-- ============ Event Listeners ============
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        if PlayerESPEnabled and character and character:FindFirstChild("HumanoidRootPart") then
            ESPLibrary:AddESP({
                Object = character,
                Text = player.Name,
                Color = player.TeamColor.Color
            })
            ESPObjects[player] = character
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    if ESPObjects[player] then
        ESPLibrary:RemoveESP(ESPObjects[player])
        ESPObjects[player] = nil
    end
end)

local function ScanEntities()
    local entityFolder = Workspace:FindFirstChild("Entities")
    if entityFolder then
        for _, child in pairs(entityFolder:GetChildren()) do
            if child:IsA("Model") and child:FindFirstChild("HumanoidRootPart") then
                if EntityESPEnabled then
                    if not EntityESPObjects[child] then
                        ESPLibrary:AddESP({
                            Object = child,
                            Text = child.Name,
                            Color = Color3.fromRGB(255, 100, 100)
                        })
                        EntityESPObjects[child] = child
                    end
                end
            end
        end
    end
end

local function ScanScraps()
    local scrapWorld = Workspace:FindFirstChild("CurrentMap")
    if scrapWorld then
        scrapWorld = scrapWorld:FindFirstChild("FH_ScrapWorld")
    end
    if scrapWorld then
        for _, child in pairs(scrapWorld:GetChildren()) do
            if child:IsA("Model") and string.find(child.Name, "FH_Scrap_") then
                local union = child:FindFirstChild("Union")
                if union then
                    local prompt = union:FindFirstChild("ProximityPrompt")
                    if prompt then
                        if ScrapESPEnabled then
                            if not ScrapESPObjects[union] then
                                local displayName = string.gsub(child.Name, "FH_Scrap_", "")
                                ESPLibrary:AddESP({
                                    Object = union,
                                    Text = displayName,
                                    Color = Color3.fromRGB(0, 150, 255)
                                })
                                ScrapESPObjects[union] = {
                                    Model = child,
                                    Union = union,
                                    Prompt = prompt,
                                    Name = child.Name
                                }
                            end
                        end
                        if AutoCollectScrap then
                            local character = LocalPlayer.Character
                            if character and character:FindFirstChild("HumanoidRootPart") then
                                local root = character.HumanoidRootPart
                                local dist = (root.Position - union.Position).Magnitude
                                if dist < 8 then
                                    pcall(function()
                                        prompt:InputHoldBegin()
                                        task.wait(0.1)
                                        prompt:InputHoldEnd()
                                    end)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

local entityFolder = Workspace:FindFirstChild("Entities")
if entityFolder then
    entityFolder.ChildAdded:Connect(function(child)
        task.wait(0.5)
        if EntityESPEnabled and child:IsA("Model") and child:FindFirstChild("HumanoidRootPart") then
            ESPLibrary:AddESP({
                Object = child,
                Text = child.Name,
                Color = Color3.fromRGB(255, 100, 100)
            })
            EntityESPObjects[child] = child
        end
    end)
    
    entityFolder.ChildRemoved:Connect(function(child)
        if EntityESPObjects[child] then
            ESPLibrary:RemoveESP(child)
            EntityESPObjects[child] = nil
        end
    end)
end

local scrapWorld = Workspace:FindFirstChild("CurrentMap")
if scrapWorld then
    scrapWorld = scrapWorld:FindFirstChild("FH_ScrapWorld")
end
if scrapWorld then
    scrapWorld.ChildAdded:Connect(function(child)
        task.wait(0.5)
        if child:IsA("Model") and string.find(child.Name, "FH_Scrap_") then
            local union = child:FindFirstChild("Union")
            if union then
                local prompt = union:FindFirstChild("ProximityPrompt")
                if prompt and ScrapESPEnabled then
                    local displayName = string.gsub(child.Name, "FH_Scrap_", "")
                    ESPLibrary:AddESP({
                        Object = union,
                        Text = displayName,
                        Color = Color3.fromRGB(0, 150, 255)
                    })
                    ScrapESPObjects[union] = {
                        Model = child,
                        Union = union,
                        Prompt = prompt,
                        Name = child.Name
                    }
                end
            end
        end
    end)
    
    scrapWorld.ChildRemoved:Connect(function(child)
        if child:IsA("Model") then
            local union = child:FindFirstChild("Union")
            if union and ScrapESPObjects[union] then
                ESPLibrary:RemoveESP(union)
                ScrapESPObjects[union] = nil
            end
        end
    end)
end

local NightRoster = ReplicatedStorage:FindFirstChild("FH_Remotes")
if NightRoster then
    NightRoster = NightRoster:FindFirstChild("NightRoster")
end

if NightRoster then
    NightRoster.OnClientEvent:Connect(function(monsters1, monsters2)
        local monsters = monsters1 or monsters2 or {}
        CurrentMonsters = monsters
        if #monsters > 0 then
            print("[NightRoster] 今晚刷新怪物:")
            for i, name in ipairs(monsters) do
                print("  " .. i .. ". " .. name)
            end
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if PlayerESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                if not ESPObjects[player] or ESPObjects[player] ~= player.Character then
                    if ESPObjects[player] then
                        ESPLibrary:RemoveESP(ESPObjects[player])
                    end
                    ESPLibrary:AddESP({
                        Object = player.Character,
                        Text = player.Name,
                        Color = player.TeamColor.Color
                    })
                    ESPObjects[player] = player.Character
                else
                    ESPLibrary:UpdateESP(player.Character, player.Name, player.TeamColor.Color)
                end
            end
        end
    end
    
    if EntityESPEnabled then
        ScanEntities()
    end
    
    if ScrapESPEnabled or AutoCollectScrap then
        ScanScraps()
    end
    
    if AutoQTEEnabled then
        local qteNames = {"FH_LocustStruggle", "FH_PowerRepair"}
        for _, name in ipairs(qteNames) do
            if IsQTEActive(name) and IsNeedleInZone(LocalPlayer.PlayerGui:FindFirstChild(name)) then
                PressSpace()
            end
        end
    end
    
    if AutoRepairEnabled then
        local repairGui = LocalPlayer.PlayerGui:FindFirstChild("FH_PowerRepair")
        if repairGui and repairGui.Enabled and repairGui.Visible then
            TeleportToPowerBox()
            if IsNeedleInZone(repairGui) then
                PressSpace()
            end
        end
    end
    
    if RemoveFogEnabled then
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") or v:IsA("ColorCorrectionEffect") or 
               v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or 
               v:IsA("DepthOfFieldEffect") then
                v:Destroy()
            end
        end
        if Lighting.Brightness ~= 1 then Lighting.Brightness = 1 end
        if Lighting.Ambient ~= Color3.fromRGB(255, 255, 255) then
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        end
        if Lighting.OutdoorAmbient ~= Color3.fromRGB(255, 255, 255) then
            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        end
    end
    
    if SpeedEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= CurrentSpeed then
                hum.WalkSpeed = CurrentSpeed
            end
        end
    end
    
    if JumpBypassEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                hum.UseJumpPower = true
                hum.JumpHeight = 7.5
            end
        end
    end
    
    if ThirdPersonHandler.enabled then
        ThirdPersonStep()
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if SpeedEnabled then
        ApplySpeed()
    end
    if JumpBypassEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                hum.UseJumpPower = true
                hum.JumpHeight = 7.5
            end
        end
    end
    if ThirdPersonHandler.enabled then
        task.wait(0.1)
        ThirdPersonStep()
    end
end)