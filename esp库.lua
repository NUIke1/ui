-- Abysall ESP Library
local Abysall = {}

local ESPLibrary = {
    ColorTable = {},
    ESPObjects = {},
    ESPConnections = {},
    RainbowEnabled = false,
    ShowDistance = true,
    FillTransparency = 0.75,
    OutlineTransparency = 0,
    TextTransparency = 0,
    TextOutlineTransparency = 0,
    RenderLimit = 240,
    FadeTime = 0.25,
    TextSize = 20,
    Font = Enum.Font.Highway,
    Tracers = false,
    TracerSize = 0.75,
    TracerOrigin = "底部",
    Arrows = false,
    ArrowRadius = 250,
    DistanceSizeRatio = 0.8
}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local CoreGui = gethui and gethui() or game:GetService("CoreGui")

local ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "Abysall_ESP"
ESPGui.Parent = CoreGui
ESPGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function CreateTextBox(Object, Text, Color, Size, Position, Parent)
    local TextBox = Instance.new("TextLabel")
    TextBox.Text = Text
    TextBox.TextColor3 = Color
    TextBox.TextSize = Size or ESPLibrary.TextSize
    TextBox.TextStrokeTransparency = ESPLibrary.TextOutlineTransparency
    TextBox.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    TextBox.Font = ESPLibrary.Font
    TextBox.BackgroundTransparency = 1
    TextBox.Size = UDim2.new(0, 200, 0, 25)
    TextBox.Position = Position or UDim2.new(0, 0, 0, 0)
    TextBox.Parent = Parent
    return TextBox
end

local function CreateBox(Object, Color, Size, Position, Parent)
    local Box = Instance.new("Frame")
    Box.BackgroundColor3 = Color
    Box.BackgroundTransparency = ESPLibrary.FillTransparency
    Box.BorderColor3 = Color
    Box.BorderSizePixel = 1
    Box.BorderSizePixel = 1
    Box.Size = Size or UDim2.new(0, 50, 0, 50)
    Box.Position = Position or UDim2.new(0, 0, 0, 0)
    Box.Parent = Parent
    return Box
end

local function CreateTracer(Object, Color, Origin)
    local Tracer = Instance.new("Frame")
    Tracer.BackgroundColor3 = Color
    Tracer.BackgroundTransparency = 0.5
    Tracer.BorderSizePixel = 0
    Tracer.Size = UDim2.new(0, 2, 0, 100)
    Tracer.Rotation = 0
    Tracer.Parent = ESPGui
    return Tracer
end

local function CreateArrow(Object, Color, Radius)
    local Arrow = Instance.new("ImageLabel")
    Arrow.BackgroundTransparency = 1
    Arrow.Image = "rbxassetid://4351935427"
    Arrow.ImageColor3 = Color
    Arrow.Size = UDim2.new(0, 20, 0, 20)
    Arrow.Visible = false
    Arrow.Parent = ESPGui
    return Arrow
end

function ESPLibrary:AddESP(Options)
    if not Options.Object then return end
    
    local Object = Options.Object
    local Text = Options.Text or ""
    local Color = Options.Color or Color3.fromRGB(255, 255, 255)
    
    -- 创建ESP元素
    local ESPGroup = Instance.new("Frame")
    ESPGroup.Name = "ESP_" .. tostring(Object)
    ESPGroup.BackgroundTransparency = 1
    ESPGroup.Size = UDim2.new(0, 200, 0, 150)
    ESPGroup.Parent = ESPGui
    ESPGroup.Visible = true
    
    -- 方框
    local Box = CreateBox(Object, Color, UDim2.new(0, 100, 0, 100), UDim2.new(0, -50, 0, 25), ESPGroup)
    
    -- 名称
    local NameLabel = CreateTextBox(Object, Text, Color, nil, UDim2.new(0, -50, 0, -20), ESPGroup)
    NameLabel.Size = UDim2.new(0, 200, 0, 20)
    
    -- 距离
    local DistanceLabel = CreateTextBox(Object, "", Color, nil, UDim2.new(0, -50, 0, 110), ESPGroup)
    DistanceLabel.Size = UDim2.new(0, 200, 0, 20)
    
    local ESPData = {
        Object = Object,
        Group = ESPGroup,
        Box = Box,
        NameLabel = NameLabel,
        DistanceLabel = DistanceLabel,
        Color = Color,
        Text = Text,
        Active = true
    }
    
    self.ColorTable[Object] = Color
    self.ESPObjects[Object] = ESPData
    
    -- 设置更新连接
    local UpdateConnection = RunService.RenderStepped:Connect(function()
        self:UpdateESP(Object)
    end)
    
    self.ESPConnections[Object] = UpdateConnection
    
    -- 对象销毁时清理
    Object.Destroying:Once(function()
        self:RemoveESP(Object)
    end)
    
    return ESPData
end

function ESPLibrary:RemoveESP(Object)
    local ESPData = self.ESPObjects[Object]
    if ESPData then
        if ESPData.Group then
            ESPData.Group:Destroy()
        end
        self.ESPObjects[Object] = nil
        self.ColorTable[Object] = nil
    end
    
    if self.ESPConnections[Object] then
        self.ESPConnections[Object]:Disconnect()
        self.ESPConnections[Object] = nil
    end
end

function ESPLibrary:UpdateESP(Object)
    local ESPData = self.ESPObjects[Object]
    if not ESPData or not ESPData.Active then return end
    
    local ObjectRef = ESPData.Object
    if not ObjectRef then
        self:RemoveESP(Object)
        return
    end
    
    local RootPart
    if ObjectRef:IsA("Model") then
        RootPart = ObjectRef:FindFirstChild("HumanoidRootPart") or ObjectRef:FindFirstChild("PrimaryPart")
    elseif ObjectRef:IsA("BasePart") then
        RootPart = ObjectRef
    end
    
    if not RootPart then
        self:RemoveESP(Object)
        return
    end
    
    local Position, OnScreen = Camera:WorldToViewportPoint(RootPart.Position + Vector3.new(0, 2, 0))
    local BottomPos = Camera:WorldToViewportPoint(RootPart.Position - Vector3.new(0, 2, 0))
    
    if OnScreen then
        ESPData.Group.Visible = true
        
        -- 计算大小
        local Height = math.abs(Position.Y - BottomPos.Y) * 2
        local Width = Height * 0.6
        
        -- 更新位置
        local CenterX = Position.X - (Width / 2)
        local CenterY = Position.Y - (Height / 2)
        
        ESPData.Group.Position = UDim2.new(0, CenterX, 0, CenterY)
        ESPData.Box.Size = UDim2.new(0, Width, 0, Height)
        ESPData.Box.BackgroundTransparency = self.FillTransparency
        ESPData.Box.BorderSizePixel = 1
        ESPData.Box.BorderColor3 = ESPData.Color
        
        -- 更新名称
        ESPData.NameLabel.Position = UDim2.new(0, 0, 0, -20)
        ESPData.NameLabel.Text = ESPData.Text
        
        -- 更新距离
        if self.ShowDistance then
            local Distance = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and 
                (LocalPlayer.Character.HumanoidRootPart.Position - RootPart.Position).Magnitude) or 0
            ESPData.DistanceLabel.Text = math.floor(Distance) .. "m"
            ESPData.DistanceLabel.Visible = true
        else
            ESPData.DistanceLabel.Visible = false
        end
        
        -- 彩虹效果
        if self.RainbowEnabled then
            local Hue = tick() % 1
            local RainbowColor = Color3.fromHSV(Hue, 1, 1)
            ESPData.Color = RainbowColor
            ESPData.Box.BackgroundColor3 = RainbowColor
            ESPData.Box.BorderColor3 = RainbowColor
            ESPData.NameLabel.TextColor3 = RainbowColor
        end
        
        -- 更新颜色
        ESPData.Box.BackgroundColor3 = ESPData.Color
        ESPData.Box.BorderColor3 = ESPData.Color
        ESPData.NameLabel.TextColor3 = ESPData.Color
        
    else
        ESPData.Group.Visible = false
    end
end

function ESPLibrary:UpdateObjectColor(Object, NewColor)
    local ESPData = self.ESPObjects[Object]
    if ESPData then
        ESPData.Color = NewColor
        self.ColorTable[Object] = NewColor
    end
end

function ESPLibrary:SetRainbow(Enabled)
    self.RainbowEnabled = Enabled
end

function ESPLibrary:SetShowDistance(Enabled)
    self.ShowDistance = Enabled
end

function ESPLibrary:SetFillTransparency(Value)
    self.FillTransparency = Value
end

function ESPLibrary:SetOutlineTransparency(Value)
    self.OutlineTransparency = Value
end

function ESPLibrary:SetTextTransparency(Value)
    self.TextTransparency = Value
end

function ESPLibrary:SetTextOutlineTransparency(Value)
    self.TextOutlineTransparency = Value
end

function ESPLibrary:SetRenderLimit(Value)
    self.RenderLimit = Value
end

function ESPLibrary:SetFadeTime(Value)
    self.FadeTime = Value
end

function ESPLibrary:SetTextSize(Value)
    self.TextSize = Value
end

function ESPLibrary:SetFont(Font)
    self.Font = Font
end

function ESPLibrary:SetTracers(Enabled)
    self.Tracers = Enabled
end

function ESPLibrary:SetTracerSize(Value)
    self.TracerSize = Value
end

function ESPLibrary:SetTracerOrigin(Origin)
    self.TracerOrigin = Origin
end

function ESPLibrary:SetArrows(Enabled)
    self.Arrows = Enabled
end

function ESPLibrary:SetArrowRadius(Value)
    self.ArrowRadius = Value
end

function ESPLibrary:SetDistanceSizeRatio(Value)
    self.DistanceSizeRatio = Value
end

function ESPLibrary:Unload()
    for Object, _ in pairs(self.ESPObjects) do
        self:RemoveESP(Object)
    end
    if ESPGui then
        ESPGui:Destroy()
    end
end

Abysall.ESPLibrary = ESPLibrary

return Abysall