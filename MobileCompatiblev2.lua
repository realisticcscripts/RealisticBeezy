-- // Realistic Beezy | Ninja Legends
-- // Custom ImGui-Style UI | Black & Red | Draggable

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local UserInputService= game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace       = game:GetService("Workspace")
local VirtualUser     = game:GetService("VirtualUser")

local Player  = Players.LocalPlayer
local Mouse   = Player:GetMouse()
local Camera  = Workspace.CurrentCamera

-- ============================================================
-- CONFIG
-- ============================================================
local CFG = {
    Swing        = false,
    Sell         = false,
    BuyRanks     = false,
    BuySwords    = false,
    BuyBelts     = false,
    BuySkills    = false,
    BuyShurikens = false,
    AutoChi      = false,
    CollectHoops = false,
    AutoKill     = false,
    Invisible    = false,
    AntiAFK      = true,
    Noclip       = false,
    Fly          = false,
    ESP          = false,
    WalkSpeed    = 16,
    JumpPower    = 50,
    FlySpeed     = 80,
    Island       = "Ninja Island",
    Element      = "Shadow Charge",
    Interval     = 0.2,
}

local Islands = {
    "Ninja Island","Samurai Island","Shadow Island","Shinobi Island",
    "Cyber Ninja Island","Dragon Island","Storm Island","Lightning Island",
    "Lava Island","Arctic Island","Void Island","Crystal Island",
    "Galactic Island","Cybernetic Legends Island","Cosmic Island","Celestial Island",
}

local Elements = {
    "Shadow Charge","Electral Chaos","Fire Storm","Ice Blizzard",
    "Wind Slash","Earth Quake","Void Rift","Crystal Burst","Cosmic Ray",
}

-- ============================================================
-- HELPERS
-- ============================================================
local function FireRemote(name, ...)
    local r = ReplicatedStorage:FindFirstChild(name, true)
    if r and r:IsA("RemoteEvent") then
        local args = table.pack(...)
        pcall(function()
            r:FireServer(table.unpack(args, 1, args.n))
        end)
    end
end

local function FindPart(name)
    return Workspace:FindFirstChild(name, true)
end

local function TouchPart(part)
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") and part then
        local p = part:IsA("BasePart") and part or part:FindFirstChildOfClass("BasePart")
        if p then
            char.HumanoidRootPart.CFrame = p.CFrame + Vector3.new(0,3,0)
            task.wait(0.05)
        end
    end
end

-- ============================================================
-- PALETTE
-- ============================================================
local C = {
    BG       = Color3.fromRGB(15, 15, 15),
    Surface  = Color3.fromRGB(22, 22, 22),
    Surface2 = Color3.fromRGB(30, 30, 30),
    Border   = Color3.fromRGB(55, 55, 55),
    Red      = Color3.fromRGB(200, 30, 30),
    RedDark  = Color3.fromRGB(140, 15, 15),
    RedGlow  = Color3.fromRGB(220, 50, 50),
    Text     = Color3.fromRGB(230, 230, 230),
    TextDim  = Color3.fromRGB(140, 140, 140),
    TextRed  = Color3.fromRGB(220, 80, 80),
    Toggle   = Color3.fromRGB(40, 40, 40),
    White    = Color3.fromRGB(255, 255, 255),
    Black    = Color3.fromRGB(0, 0, 0),
}

-- ============================================================
-- GUI ROOT
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name           = "BeezyImGui"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent         = Player:WaitForChild("PlayerGui")

local function New(cls, props)
    local o = Instance.new(cls)
    for k,v in pairs(props) do
        if k ~= "Parent" and k ~= "Children" then
            o[k] = v
        end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

-- ============================================================
-- BLOODY LOADING SCREEN
-- ============================================================
do
    local LoadGui = Instance.new("ScreenGui")
    LoadGui.Name           = "BeezyLoadScreen"
    LoadGui.ResetOnSpawn   = false
    LoadGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    LoadGui.IgnoreGuiInset = true
    LoadGui.DisplayOrder   = 999
    LoadGui.Parent         = Player:WaitForChild("PlayerGui")

    -- Full-screen dark background
    local Bg = Instance.new("Frame")
    Bg.Name                 = "Background"
    Bg.Size                 = UDim2.new(1, 0, 1, 0)
    Bg.BackgroundColor3     = Color3.fromRGB(5, 0, 0)
    Bg.BorderSizePixel      = 0
    Bg.ZIndex               = 100
    Bg.Parent               = LoadGui

    -- Blood drip overlay (top)
    local BloodTop = Instance.new("Frame")
    BloodTop.Name           = "BloodTop"
    BloodTop.Size           = UDim2.new(1, 0, 0, 180)
    BloodTop.Position       = UDim2.new(0, 0, 0, 0)
    BloodTop.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
    BloodTop.BorderSizePixel  = 0
    BloodTop.ZIndex           = 101
    BloodTop.Parent           = Bg
    -- jagged drip edge using UIGradient
    local topGrad = Instance.new("UIGradient")
    topGrad.Color     = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(120,0,0)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(80,0,0)),
    })
    topGrad.Rotation  = 90
    topGrad.Parent    = BloodTop

    -- Blood drip overlay (bottom)
    local BloodBot = Instance.new("Frame")
    BloodBot.Name           = "BloodBot"
    BloodBot.Size           = UDim2.new(1, 0, 0, 180)
    BloodBot.Position       = UDim2.new(0, 0, 1, -180)
    BloodBot.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
    BloodBot.BorderSizePixel  = 0
    BloodBot.ZIndex           = 101
    BloodBot.Parent           = Bg
    local botGrad = Instance.new("UIGradient")
    botGrad.Color     = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(80,0,0)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(120,0,0)),
    })
    botGrad.Rotation  = 90
    botGrad.Parent    = BloodBot

    -- Vignette gradient overlay
    local Vignette = Instance.new("ImageLabel")
    Vignette.Name               = "Vignette"
    Vignette.Size               = UDim2.new(1, 0, 1, 0)
    Vignette.BackgroundTransparency = 1
    Vignette.Image              = "rbxassetid://6014261993"
    Vignette.ImageColor3        = Color3.fromRGB(80, 0, 0)
    Vignette.ImageTransparency  = 0.3
    Vignette.ScaleType          = Enum.ScaleType.Stretch
    Vignette.ZIndex             = 102
    Vignette.Parent             = Bg

    -- Center container
    local Center = Instance.new("Frame")
    Center.Name             = "Center"
    Center.AnchorPoint      = Vector2.new(0.5, 0.5)
    Center.Position         = UDim2.new(0.5, 0, 0.5, 0)
    Center.Size             = UDim2.new(0, 400, 0, 220)
    Center.BackgroundTransparency = 1
    Center.ZIndex           = 103
    Center.Parent           = Bg

    -- Blood splatter decoration behind text
    local Splatter = Instance.new("Frame")
    Splatter.Name           = "Splatter"
    Splatter.AnchorPoint    = Vector2.new(0.5, 0.5)
    Splatter.Position       = UDim2.new(0.5, 0, 0.42, 0)
    Splatter.Size           = UDim2.new(0, 300, 0, 10)
    Splatter.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    Splatter.BorderSizePixel  = 0
    Splatter.ZIndex           = 104
    Splatter.Parent           = Center
    Instance.new("UICorner", Splatter).CornerRadius = UDim.new(1, 0)

    -- Main REALISTIC label
    local Title = Instance.new("TextLabel")
    Title.Name              = "Title"
    Title.AnchorPoint       = Vector2.new(0.5, 0.5)
    Title.Position          = UDim2.new(0.5, 0, 0.3, 0)
    Title.Size              = UDim2.new(1, 0, 0, 72)
    Title.BackgroundTransparency = 1
    Title.Text              = "REALISTIC"
    Title.TextColor3        = Color3.fromRGB(230, 20, 20)
    Title.TextSize          = 62
    Title.Font              = Enum.Font.GothamBlack
    Title.TextStrokeColor3  = Color3.fromRGB(0, 0, 0)
    Title.TextStrokeTransparency = 0
    Title.ZIndex            = 105
    Title.Parent            = Center

    -- Blood drip line under title
    local DripLine = Instance.new("Frame")
    DripLine.Name           = "DripLine"
    DripLine.AnchorPoint    = Vector2.new(0.5, 0)
    DripLine.Position       = UDim2.new(0.5, 0, 0.52, 0)
    DripLine.Size           = UDim2.new(0, 0, 0, 3)
    DripLine.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    DripLine.BorderSizePixel  = 0
    DripLine.ZIndex           = 104
    DripLine.Parent           = Center
    Instance.new("UICorner", DripLine).CornerRadius = UDim.new(1, 0)

    -- Sub label
    local Sub = Instance.new("TextLabel")
    Sub.Name              = "Sub"
    Sub.AnchorPoint       = Vector2.new(0.5, 0)
    Sub.Position          = UDim2.new(0.5, 0, 0.6, 0)
    Sub.Size              = UDim2.new(1, 0, 0, 24)
    Sub.BackgroundTransparency = 1
    Sub.Text              = "Ninja Legends  •  Loading..."
    Sub.TextColor3        = Color3.fromRGB(180, 60, 60)
    Sub.TextSize          = 14
    Sub.Font              = Enum.Font.GothamBold
    Sub.TextStrokeColor3  = Color3.fromRGB(0, 0, 0)
    Sub.TextStrokeTransparency = 0.3
    Sub.ZIndex            = 105
    Sub.Parent            = Center

    -- Progress bar background
    local BarBg = Instance.new("Frame")
    BarBg.Name           = "BarBg"
    BarBg.AnchorPoint    = Vector2.new(0.5, 0)
    BarBg.Position       = UDim2.new(0.5, 0, 0.84, 0)
    BarBg.Size           = UDim2.new(0.85, 0, 0, 6)
    BarBg.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
    BarBg.BorderSizePixel  = 0
    BarBg.ZIndex           = 105
    BarBg.Parent           = Center
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

    local Bar = Instance.new("Frame")
    Bar.Name           = "Bar"
    Bar.Size           = UDim2.new(0, 0, 1, 0)
    Bar.BackgroundColor3 = Color3.fromRGB(200, 20, 20)
    Bar.BorderSizePixel  = 0
    Bar.ZIndex           = 106
    Bar.Parent           = BarBg
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)
    local barGlow = Instance.new("UIGradient")
    barGlow.Color  = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255,60,60)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(160,0,0)),
    })
    barGlow.Parent = Bar

    -- Animate drip line width
    TweenService:Create(DripLine, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 280, 0, 3)
    }):Play()

    -- Animate progress bar over 4.5 s
    TweenService:Create(Bar, TweenInfo.new(4.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
        Size = UDim2.new(1, 0, 1, 0)
    }):Play()

    -- Pulsing title glow
    local function PulseTitle()
        TweenService:Create(Title, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
            TextTransparency = 0.3
        }):Play()
    end
    PulseTitle()
    local pulseConn
    pulseConn = RunService.Heartbeat:Connect(function()
        -- keep pulsing (reconnect after each cycle via Completed would be heavier)
    end)

    -- Dismiss after 5 seconds with a bloody fade-out
    task.delay(5, function()
        if pulseConn then pulseConn:Disconnect() end
        -- Fade out whole screen
        TweenService:Create(Bg, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1
        }):Play()
        for _, obj in ipairs(Bg:GetDescendants()) do
            if obj:IsA("GuiObject") then
                pcall(function()
                    TweenService:Create(obj, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
                        BackgroundTransparency = 1,
                    }):Play()
                end)
                if obj:IsA("TextLabel") then
                    TweenService:Create(obj, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
                        TextTransparency = 1,
                    }):Play()
                end
                if obj:IsA("ImageLabel") then
                    TweenService:Create(obj, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
                        ImageTransparency = 1,
                    }):Play()
                end
            end
        end
        task.delay(0.65, function()
            LoadGui:Destroy()
        end)
    end)
end

local function Corner(r, p) New("UICorner",{CornerRadius=UDim.new(0,r),Parent=p}) end
local function Stroke(c, t, p) New("UIStroke",{Color=c,Thickness=t,Parent=p}) end
local function Pad(l,r,t,b,p)
    New("UIPadding",{PaddingLeft=UDim.new(0,l),PaddingRight=UDim.new(0,r),
        PaddingTop=UDim.new(0,t),PaddingBottom=UDim.new(0,b),Parent=p})
end
local function List(sp, p) New("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,sp),Parent=p}) end
local function Tween(o,props,t)
    TweenService:Create(o,TweenInfo.new(t or .15,Enum.EasingStyle.Quad),props):Play()
end

-- ============================================================
-- MAIN WINDOW
-- ============================================================
local Win = New("Frame",{
    Name="Window", AnchorPoint=Vector2.new(.5,.5),
    BackgroundColor3=C.BG, BorderSizePixel=0,
    Position=UDim2.new(.5,0,.5,0), Size=UDim2.new(0,520,0,440),
    ClipsDescendants=false, ZIndex=10, Parent=gui,
})
Corner(6, Win)
Stroke(C.Red, 1.5, Win)

-- Responsive layout: fits phones, tablets, and desktop screens.
local uiScale = New("UIScale", {Scale = 1, Parent = Win})
local function UpdateResponsiveSize()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local availableW = math.max(260, viewport.X - 24)
    local availableH = math.max(240, viewport.Y - 48)
    local scale = math.min(1, availableW / 520, availableH / 440)
    uiScale.Scale = scale
    Win.Size = UDim2.fromOffset(520, 440)
end
UpdateResponsiveSize()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveSize)
end

-- shadow
local Shad = New("ImageLabel",{
    AnchorPoint=Vector2.new(.5,.5), BackgroundTransparency=1,
    Position=UDim2.new(.5,0,.5,6), Size=UDim2.new(1,30,1,30),
    ZIndex=9, Image="rbxassetid://6014261993",
    ImageColor3=C.Black, ImageTransparency=.55,
    ScaleType=Enum.ScaleType.Slice, SliceCenter=Rect.new(49,49,450,450),
    Parent=Win,
})

-- ============================================================
-- TITLE BAR
-- ============================================================
local TitleH = 32
local TitleBar = New("Frame",{
    Name="TitleBar", BackgroundColor3=C.Surface,
    BorderSizePixel=0, Size=UDim2.new(1,0,0,TitleH), ZIndex=11, Parent=Win,
})
Corner(6, TitleBar)
-- flatten bottom corners
New("Frame",{BackgroundColor3=C.Surface,BorderSizePixel=0,
    Position=UDim2.new(0,0,.5,0),Size=UDim2.new(1,0,.5,0),ZIndex=11,Parent=TitleBar})

-- red left accent bar
New("Frame",{BackgroundColor3=C.Red,BorderSizePixel=0,
    Position=UDim2.new(0,0,0,0),Size=UDim2.new(0,3,1,0),ZIndex=12,Parent=TitleBar})

-- title text
New("TextLabel",{
    BackgroundTransparency=1,
    Position=UDim2.new(0,12,0,0), Size=UDim2.new(1,-80,1,0),
    Text="⚡  Realistic Beezy  |  Ninja Legends",
    TextColor3=C.Text, TextSize=13, Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Left, ZIndex=13, Parent=TitleBar,
})

-- close button
local CloseBtn = New("TextButton",{
    BackgroundColor3=C.RedDark, BorderSizePixel=0,
    Position=UDim2.new(1,-26,0.5,-10), Size=UDim2.new(0,20,0,20),
    Text="×", TextColor3=C.White, TextSize=14, Font=Enum.Font.GothamBold,
    ZIndex=14, Parent=TitleBar,
})
Corner(4, CloseBtn)
CloseBtn.Activated:Connect(function()
    Tween(Win,{Size=UDim2.fromOffset(520,0),BackgroundTransparency=1},.25)
    task.delay(.3,function() gui:Destroy() end)
end)

-- minimize button
local MinBtn = New("TextButton",{
    BackgroundColor3=C.Surface2, BorderSizePixel=0,
    Position=UDim2.new(1,-50,0.5,-10), Size=UDim2.new(0,20,0,20),
    Text="−", TextColor3=C.TextDim, TextSize=14, Font=Enum.Font.GothamBold,
    ZIndex=14, Parent=TitleBar,
})
Corner(4, MinBtn)
local minimized = false
MinBtn.Activated:Connect(function()
    minimized = not minimized
    Tween(Win,{Size=UDim2.fromOffset(520, minimized and TitleH or 440)},.25)
end)

-- ============================================================
-- DRAG  (smooth RenderStepped lerp)
-- ============================================================
do
    local dragging  = false
    local dragInput = nil
    local dragStart = Vector3.zero
    local startPos  = UDim2.new()

    -- Raw target position updated every input event
    local targetX, targetY = 0, 0
    -- Smoothing factor (0–1): higher = snappier, lower = smoother
    local SMOOTH = 0.22

    TitleBar.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging  = true
            dragInput = input
            dragStart = input.Position
            startPos  = Win.Position
            -- seed target so there's no initial jump
            targetX = startPos.X.Offset
            targetY = startPos.Y.Offset
        end
    end)

    TitleBar.InputEnded:Connect(function(input)
        if input == dragInput
            or input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging  = false
            dragInput = nil
        end
    end)

    -- Update raw target on every pointer move (no position set here)
    UserInputService.InputChanged:Connect(function(input)
        local t = input.UserInputType
        if dragging and (t == Enum.UserInputType.MouseMovement
            or (dragInput and input == dragInput)) then
            local delta = input.Position - dragStart
            targetX = startPos.X.Offset + delta.X
            targetY = startPos.Y.Offset + delta.Y
        end
    end)

    -- Lerp window toward target every frame for butter-smooth motion
    RunService.RenderStepped:Connect(function()
        if not dragging then return end
        local curX = Win.Position.X.Offset
        local curY = Win.Position.Y.Offset
        local newX = curX + (targetX - curX) * SMOOTH
        local newY = curY + (targetY - curY) * SMOOTH
        Win.Position = UDim2.new(
            startPos.X.Scale, newX,
            startPos.Y.Scale, newY
        )
    end)
end

-- ============================================================
-- TAB BAR
-- ============================================================
local TabBarH = 28
local TabBar = New("ScrollingFrame",{
    BackgroundColor3=C.Surface, BorderSizePixel=0,
    Position=UDim2.new(0,0,0,TitleH), Size=UDim2.new(1,0,0,TabBarH),
    CanvasSize=UDim2.new(0,0,0,0),
    AutomaticCanvasSize=Enum.AutomaticSize.X,
    ScrollingDirection=Enum.ScrollingDirection.X,
    ScrollBarThickness=2, ScrollBarImageColor3=C.Red,
    ZIndex=11, Parent=Win,
})
Stroke(C.Border,.7,TabBar)

local TabRowLayout = New("UIListLayout",{
    FillDirection=Enum.FillDirection.Horizontal,
    SortOrder=Enum.SortOrder.LayoutOrder,
    Padding=UDim.new(0,1), Parent=TabBar,
})

-- content area
local Content = New("Frame",{
    BackgroundColor3=C.BG, BorderSizePixel=0,
    Position=UDim2.new(0,0,0,TitleH+TabBarH),
    Size=UDim2.new(1,0,1,-(TitleH+TabBarH)),
    ClipsDescendants=true, ZIndex=10, Parent=Win,
})

-- ============================================================
-- TAB SYSTEM
-- ============================================================
local Tabs   = {}
local ActiveTab = nil

local function NewTab(name)
    local page = New("ScrollingFrame",{
        BackgroundTransparency=1, BorderSizePixel=0,
        Size=UDim2.new(1,0,1,0), Visible=false,
        ScrollBarThickness=3, ScrollBarImageColor3=C.Red,
        CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ZIndex=11, Parent=Content,
    })
    Pad(8,8,8,8,page)
    List(5,page)

    local btn = New("TextButton",{
        BackgroundColor3=C.Surface, BorderSizePixel=0,
        LayoutOrder=#Tabs+1,
        Size=UDim2.new(0,0,1,0), AutomaticSize=Enum.AutomaticSize.X,
        Text=name, TextColor3=C.TextDim, TextSize=12,
        Font=Enum.Font.GothamBold, ZIndex=12, Parent=TabBar,
    })
    Pad(10,10,0,0,btn)

    local indicator = New("Frame",{
        BackgroundColor3=C.Red, BorderSizePixel=0,
        Position=UDim2.new(0,0,1,-2), Size=UDim2.new(1,0,0,2),
        Visible=false, ZIndex=13, Parent=btn,
    })

    local tab = {btn=btn,page=page,indicator=indicator}
    table.insert(Tabs,tab)

    btn.Activated:Connect(function()
        for _, t in ipairs(Tabs) do
            t.page.Visible = false
            Tween(t.btn, {BackgroundColor3 = C.Surface}, .12)
            t.btn.TextColor3 = C.TextDim
            t.indicator.Visible = false
        end
        page.Visible = true
        Tween(btn, {BackgroundColor3 = C.Surface2}, .12)
        btn.TextColor3 = C.TextRed
        indicator.Visible = true
        ActiveTab = tab
    end)

    return tab
end

-- ============================================================
-- SECTION / ROW BUILDERS
-- ============================================================
local function Section(page, title, order)
    local sec = New("Frame",{
        BackgroundColor3=C.Surface, BorderSizePixel=0,
        LayoutOrder=order or 0, Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y, ZIndex=12, Parent=page,
    })
    Corner(4,sec)
    Stroke(C.Border,.8,sec)

    local hdr = New("Frame",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        Size=UDim2.new(1,0,0,22), ZIndex=13, Parent=sec,
    })
    Corner(4,hdr)
    New("Frame",{BackgroundColor3=C.Surface2,BorderSizePixel=0,
        Position=UDim2.new(0,0,.5,0),Size=UDim2.new(1,0,.5,0),ZIndex=13,Parent=hdr})
    New("Frame",{BackgroundColor3=C.Red,BorderSizePixel=0,
        Size=UDim2.new(0,3,1,0),ZIndex=14,Parent=hdr})
    New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,8,0,0),Size=UDim2.new(1,-12,1,0),
        Text=title:upper(),TextColor3=C.TextRed,TextSize=10,
        Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left,
        ZIndex=14,Parent=hdr})

    local body = New("Frame",{
        BackgroundTransparency=1,BorderSizePixel=0,
        Position=UDim2.new(0,0,0,24),
        Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y, ZIndex=12, Parent=sec,
    })
    Pad(6,6,4,6,body)
    List(4,body)

    return body
end

-- Toggle
local function Toggle(parent, label, desc, default, order, cb)
    local row = New("Frame",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        LayoutOrder=order or 0, Size=UDim2.new(1,0,0,desc and 44 or 32),
        ZIndex=13, Parent=parent,
    })
    Corner(4,row)

    New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,8,0,desc and 6 or 0), Size=UDim2.new(1,-60,0,18),
        Text=label,TextColor3=C.Text,TextSize=12,Font=Enum.Font.GothamBold,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=row})

    if desc then
        New("TextLabel",{BackgroundTransparency=1,
            Position=UDim2.new(0,8,0,22),Size=UDim2.new(1,-60,0,14),
            Text=desc,TextColor3=C.TextDim,TextSize=9,Font=Enum.Font.Gotham,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=row})
    end

    local state = default or false

    local pill = New("Frame",{
        BackgroundColor3=state and C.Red or C.Toggle, BorderSizePixel=0,
        Position=UDim2.new(1,-50,0.5,-9), Size=UDim2.new(0,38,0,18),
        ZIndex=14, Parent=row,
    })
    Corner(9,pill)

    local knob = New("Frame",{
        BackgroundColor3=C.White, BorderSizePixel=0,
        Position=UDim2.new(0,state and 20 or 2,0.5,-7),
        Size=UDim2.new(0,14,0,14), ZIndex=15, Parent=pill,
    })
    Corner(7,knob)

    local zone = New("TextButton",{
        BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),
        Text="",ZIndex=16,Parent=row})

    zone.Activated:Connect(function()
        state = not state
        Tween(pill,{BackgroundColor3=state and C.Red or C.Toggle},.15)
        Tween(knob,{Position=state and UDim2.new(0,22,0.5,-7) or UDim2.new(0,2,0.5,-7)},.15)
        if cb then cb(state) end
    end)

    return row
end

-- Button
local function Button(parent, label, desc, order, cb)
    local btn = New("TextButton",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        LayoutOrder=order or 0,
        Size=UDim2.new(1,0,0,desc and 42 or 30),
        Text="", ZIndex=13, Parent=parent,
    })
    Corner(4,btn)
    Stroke(C.RedDark,.8,btn)

    New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,8,0,desc and 6 or 0),Size=UDim2.new(1,-16,0,18),
        Text="▶  "..label,TextColor3=C.TextRed,TextSize=12,
        Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left,
        ZIndex=14,Parent=btn})

    if desc then
        New("TextLabel",{BackgroundTransparency=1,
            Position=UDim2.new(0,8,0,22),Size=UDim2.new(1,-16,0,14),
            Text=desc,TextColor3=C.TextDim,TextSize=9,Font=Enum.Font.Gotham,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=btn})
    end

    btn.Activated:Connect(function()
        Tween(btn,{BackgroundColor3=C.RedDark},.08)
        task.delay(.12,function() Tween(btn,{BackgroundColor3=C.Surface2},.12) end)
        if cb then cb() end
    end)
    return btn
end

-- Slider
local function Slider(parent, label, min, max, default, order, cb)
    local row = New("Frame",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        LayoutOrder=order or 0, Size=UDim2.new(1,0,0,48),
        ZIndex=13, Parent=parent,
    })
    Corner(4,row)

    local valLbl = New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,8,0,6),Size=UDim2.new(1,-16,0,16),
        Text=label..": "..default,TextColor3=C.Text,TextSize=12,
        Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left,
        ZIndex=14,Parent=row})

    local track = New("Frame",{
        BackgroundColor3=C.Toggle, BorderSizePixel=0,
        Position=UDim2.new(0,8,0,30), Size=UDim2.new(1,-16,0,6),
        ZIndex=14,Parent=row})
    Corner(3,track)

    local fill = New("Frame",{
        BackgroundColor3=C.Red, BorderSizePixel=0,
        Size=UDim2.new((default-min)/(max-min),0,1,0),
        ZIndex=15,Parent=track})
    Corner(3,fill)

    local knob = New("Frame",{
        AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.White,
        BorderSizePixel=0,
        Position=UDim2.new((default-min)/(max-min),0,.5,0),
        Size=UDim2.new(0,12,0,12),ZIndex=16,Parent=track})
    Corner(6,knob)

    local dragging = false
    local activeTouch = nil

    local function SetSliderFromInput(input)
        local width = math.max(1, track.AbsoluteSize.X)
        local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / width, 0, 1)
        local val = math.floor(min + rel * (max - min))
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, .5, 0)
        valLbl.Text = label .. ": " .. val
        if cb then cb(val) end
    end

    local function BeginSlider(input)
        local kind = input.UserInputType
        if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
            dragging = true
            activeTouch = kind == Enum.UserInputType.Touch and input or nil
            SetSliderFromInput(input)
        end
    end

    knob.InputBegan:Connect(BeginSlider)
    track.InputBegan:Connect(BeginSlider)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or (activeTouch and input == activeTouch) then
            SetSliderFromInput(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or (activeTouch and input == activeTouch) then
            dragging = false
            activeTouch = nil
        end
    end)
    return row
end

-- Dropdown
local function Dropdown(parent, label, options, order, cb)
    local open=false
    local selected=options[1]
    local row=New("Frame",{
        BackgroundColor3=C.Surface2,BorderSizePixel=0,
        LayoutOrder=order or 0,Size=UDim2.new(1,0,0,30),
        ClipsDescendants=false,ZIndex=20,Parent=parent})
    Corner(4,row)

    local display=New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,8,0,0),Size=UDim2.new(1,-30,1,0),
        Text=label..": "..selected,TextColor3=C.Text,TextSize=11,
        Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
        ZIndex=21,Parent=row})

    local arrow=New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(1,-24,0,0),Size=UDim2.new(0,20,1,0),
        Text="▾",TextColor3=C.TextRed,TextSize=12,
        Font=Enum.Font.GothamBold,ZIndex=21,Parent=row})

    local ddFrame=New("Frame",{
        BackgroundColor3=C.Surface2,BorderSizePixel=0,
        Position=UDim2.new(0,0,1,2),
        Size=UDim2.new(1,0,0,0),ClipsDescendants=true,
        Visible=false,ZIndex=25,Parent=row})
    Corner(4,ddFrame)
    Stroke(C.Border,.8,ddFrame)
    List(0,ddFrame)

    for i,opt in pairs(options) do
        local ob=New("TextButton",{
            BackgroundColor3=C.Surface2,BorderSizePixel=0,
            LayoutOrder=i,Size=UDim2.new(1,0,0,26),
            Text="  "..opt,TextColor3=C.Text,TextSize=11,
            Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
            ZIndex=26,Parent=ddFrame})
        ob.Activated:Connect(function()
            selected=opt
            display.Text=label..": "..opt
            open=false
            Tween(ddFrame,{Size=UDim2.new(1,0,0,0)},.15)
            task.delay(.16,function() ddFrame.Visible=false end)
            arrow.Text="▾"
            if cb then cb(opt) end
        end)
        ob.MouseEnter:Connect(function() ob.BackgroundColor3=C.Surface end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3=C.Surface2 end)
    end

    local zone=New("TextButton",{BackgroundTransparency=1,
        Size=UDim2.new(1,0,1,0),Text="",ZIndex=22,Parent=row})
    zone.Activated:Connect(function()
        open=not open
        ddFrame.Visible=true
        Tween(ddFrame,{Size=UDim2.new(1,0,0,open and #options*26 or 0)},.15)
        arrow.Text=open and "▴" or "▾"
    end)
    return row
end

-- ============================================================
-- BUILD TABS
-- ============================================================
local T_Main    = NewTab("  Main  ")
local T_Farm    = NewTab("  Farm  ")
local T_Buy     = NewTab("  Buy   ")
local T_Move    = NewTab("  Move  ")
local T_Misc    = NewTab("  Misc  ")

-- Activate the first tab directly (RBXScriptSignals cannot be fired manually).
local function SelectTab(selectedTab)
    for _, t in ipairs(Tabs) do
        t.page.Visible = false
        t.btn.BackgroundColor3 = C.Surface
        t.btn.TextColor3 = C.TextDim
        t.indicator.Visible = false
    end
    selectedTab.page.Visible = true
    selectedTab.btn.BackgroundColor3 = C.Surface2
    selectedTab.btn.TextColor3 = C.TextRed
    selectedTab.indicator.Visible = true
    ActiveTab = selectedTab
end
SelectTab(T_Main)

-- ============================================================
-- MAIN TAB
-- ============================================================
local sGeneral   = Section(T_Main.page,"General",1)
Toggle(sGeneral,"Anti AFK","Prevents kick for being idle",true,1,function(v) CFG.AntiAFK=v end)

local sIsland    = Section(T_Main.page,"Islands",2)
Dropdown(sIsland,"Island",Islands,1,function(v) CFG.Island=v end)
Button(sIsland,"Teleport to Island","Teleport to selected island",2,function()
    local char=Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    for _,name in pairs(Islands) do
        if name==CFG.Island then
            local t=Workspace:FindFirstChild(name,true)
            if t then
                local p=t:IsA("BasePart") and t or t:FindFirstChildOfClass("BasePart")
                if p then char.HumanoidRootPart.CFrame=p.CFrame+Vector3.new(0,5,0) end
            end
            break
        end
    end
end)
Button(sIsland,"Unlock All Islands","Visits every island sign once",3,function()
    local char=Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local origin=char.HumanoidRootPart.CFrame
    task.spawn(function()
        for _,name in pairs(Islands) do
            local obj=Workspace:FindFirstChild(name,true)
            if obj then TouchPart(obj) end
            FireRemote("UnlockIsland",name)
            FireRemote("BuyIsland",name)
            task.wait(0.4)
        end
        char.HumanoidRootPart.CFrame=origin
    end)
end)

local sElement   = Section(T_Main.page,"Element Mastery",3)
Dropdown(sElement,"Element",Elements,1,function(v) CFG.Element=v end)
Button(sElement,"Master Element","Activate selected element mastery",2,function()
    FireRemote("MasterElement",CFG.Element)
    FireRemote("ActivateElement",CFG.Element)
    local pad=FindPart(CFG.Element) or FindPart(CFG.Element.." Pad")
    if pad then TouchPart(pad) end
end)

-- ============================================================
-- FARM TAB
-- ============================================================
local sFarm = Section(T_Farm.page,"Auto Farm",1)
Toggle(sFarm,"Auto Swing","Swings katana to gain ninjitsu",false,1,function(v) CFG.Swing=v end)
Toggle(sFarm,"Auto Sell","Touches sell pad and fires sell remote",false,2,function(v) CFG.Sell=v end)
Toggle(sFarm,"Auto Chi","Collects blue chi crates",false,3,function(v) CFG.AutoChi=v end)
Toggle(sFarm,"Farm Hoops","Flies through hoop rings for coins",false,4,function(v) CFG.CollectHoops=v end)

-- ============================================================
-- BUY TAB
-- ============================================================
local sBuy = Section(T_Buy.page,"Auto Purchase",1)
Toggle(sBuy,"Auto Buy Ranks","Buys all available ranks",false,1,function(v) CFG.BuyRanks=v end)
Toggle(sBuy,"Auto Buy Swords","Buys all swords on island",false,2,function(v) CFG.BuySwords=v end)
Toggle(sBuy,"Auto Buy Belts","Buys all belts on island",false,3,function(v) CFG.BuyBelts=v end)
Toggle(sBuy,"Auto Buy Skills","Buys all skills on island",false,4,function(v) CFG.BuySkills=v end)
Toggle(sBuy,"Auto Buy Shurikens","Buys all shurikens on island",false,5,function(v) CFG.BuyShurikens=v end)
local sBuyIsland = Section(T_Buy.page,"Purchase Island",2)
Dropdown(sBuyIsland,"Island",Islands,1,function(v) CFG.Island=v end)

-- ============================================================
-- MOVE TAB
-- ============================================================
local sMove = Section(T_Move.page,"Speed & Jump",1)
Slider(sMove,"Walk Speed",16,500,16,1,function(v)
    CFG.WalkSpeed=v
    local char=Player.Character
    if char and char:FindFirstChild("Humanoid") then char.Humanoid.WalkSpeed=v end
end)
Slider(sMove,"Jump Power",50,500,50,2,function(v)
    CFG.JumpPower=v
    local char=Player.Character
    if char and char:FindFirstChild("Humanoid") then char.Humanoid.JumpPower=v end
end)
Slider(sMove,"Fly Speed",20,300,80,3,function(v) CFG.FlySpeed=v end)

local sFly=Section(T_Move.page,"Fly",2)
Toggle(sFly,"Fly (WASD + Space/Ctrl)","Press keys to control flight direction",false,1,function(v)
    CFG.Fly=v
    if not v then
        local char=Player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
        end
    end
end)

local sNoclip=Section(T_Move.page,"Noclip",3)
Toggle(sNoclip,"Noclip","Walk through all walls",false,1,function(v) CFG.Noclip=v end)

Button(Section(T_Move.page,"Teleport",4),"Teleport to Spawn","Returns to map spawn",1,function()
    local char=Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame=CFrame.new(0,10,0)
    end
end)

-- ============================================================
-- MISC TAB
-- ============================================================
local sMisc = Section(T_Misc.page,"Players",1)
Toggle(sMisc,"ESP","Highlights players through walls",false,1,function(v) CFG.ESP=v end)
Toggle(sMisc,"Auto Kill","Teleports to players and attacks",false,2,function(v) CFG.AutoKill=v end)
Toggle(sMisc,"Auto Invisible","Makes character transparent",false,3,function(v)
    CFG.Invisible=v
    local char=Player.Character
    if char then
        for _,p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") then
                p.Transparency=v and 1 or 0
            end
        end
    end
end)

local sUtil=Section(T_Misc.page,"Utilities",2)
Button(sUtil,"Copy Player ID","Copies your Roblox user ID to clipboard",1,function()
    if setclipboard then setclipboard(tostring(Player.UserId)) end
end)
Button(sUtil,"Server Hop","Teleports to a new server",2,function()
    game:GetService("TeleportService"):Teleport(game.PlaceId)
end)
Button(sUtil,"Rejoin","Rejoins current game",3,function()
    game:GetService("TeleportService"):Teleport(game.PlaceId)
end)

-- ============================================================
-- FLY SYSTEM
-- ============================================================
local flyBV, flyBG, flyConn

RunService.Heartbeat:Connect(function()
    if CFG.Fly then
        local char=Player.Character
        if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        if not flyBV or not flyBV.Parent then
            flyBG=Instance.new("BodyGyro",root)
            flyBG.MaxTorque=Vector3.new(1e9,1e9,1e9); flyBG.P=1e4
            flyBV=Instance.new("BodyVelocity",root)
            flyBV.MaxForce=Vector3.new(1e9,1e9,1e9); flyBV.Velocity=Vector3.zero
        end
        local dir=Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir=dir+Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir=dir-Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir=dir-Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir=dir+Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir=dir+Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir=dir-Vector3.new(0,1,0) end
        flyBV.Velocity=dir.Magnitude>0 and dir.Unit*CFG.FlySpeed or Vector3.zero
        flyBG.CFrame=Camera.CFrame
    else
        if flyBV then flyBV:Destroy(); flyBV=nil end
        if flyBG then flyBG:Destroy(); flyBG=nil end
    end
end)

-- ============================================================
-- NOCLIP
-- ============================================================
RunService.Stepped:Connect(function()
    if CFG.Noclip then
        local char=Player.Character
        if char then
            for _,v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide=false end
            end
        end
    end
end)

-- ============================================================
-- SPEED / JUMP LOCK
-- ============================================================
RunService.Heartbeat:Connect(function()
    local char=Player.Character
    if char then
        local h=char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=CFG.WalkSpeed; h.JumpPower=CFG.JumpPower end
    end
end)

-- ============================================================
-- ESP
-- ============================================================
local ESPFolder=Instance.new("Folder",Workspace); ESPFolder.Name="BeezyESP"
RunService.Heartbeat:Connect(function()
    for _,v in pairs(ESPFolder:GetChildren()) do v:Destroy() end
    if not CFG.ESP then return end
    for _,p in pairs(Players:GetPlayers()) do
        if p~=Player and p.Character then
            local root=p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local bb=Instance.new("BillboardGui",ESPFolder)
                bb.AlwaysOnTop=true; bb.Size=UDim2.new(0,100,0,28)
                bb.StudsOffset=Vector3.new(0,3,0); bb.Adornee=root
                local lbl=Instance.new("TextLabel",bb)
                lbl.BackgroundTransparency=1; lbl.Size=UDim2.new(1,0,1,0)
                lbl.Text=p.Name; lbl.TextColor3=C.TextRed
                lbl.TextSize=13; lbl.Font=Enum.Font.GothamBold
                lbl.TextStrokeTransparency=0
            end
        end
    end
end)

-- ============================================================
-- ANTI AFK
-- ============================================================
Player.Idled:Connect(function()
    if CFG.AntiAFK then
        VirtualUser:Button2Down(Vector2.zero,Camera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.zero,Camera.CFrame)
    end
end)

-- ============================================================
-- MAIN FARM LOOP
-- ============================================================
local tick=0
RunService.Heartbeat:Connect(function(dt)
    tick=tick+dt
    if tick<CFG.Interval then return end
    tick=0
    local char=Player.Character
    if not char then return end
    local root=char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- AUTO SWING
    if CFG.Swing then
        local dummy=FindPart("TrainingDummy") or FindPart("Dummy")
            or FindPart("SwingPart") or FindPart("Bag")
        if dummy then
            local p=dummy:IsA("BasePart") and dummy or dummy:FindFirstChildOfClass("BasePart")
            if p then root.CFrame=p.CFrame+Vector3.new(0,3,2) end
        end
        FireRemote("Swing"); FireRemote("Attack"); FireRemote("SwingKatana")
    end

    -- AUTO SELL
    if CFG.Sell then
        local pad=FindPart("SellPad") or FindPart("Sell")
            or FindPart("SellCircle") or FindPart("SellArea")
        if pad then TouchPart(pad) end
        FireRemote("Sell"); FireRemote("SellNinjitsu"); FireRemote("SellAll")
    end

    -- AUTO RANK
    if CFG.BuyRanks then
        FireRemote("BuyRank"); FireRemote("PurchaseRank"); FireRemote("UpgradeRank")
        local pad=FindPart("RankPad") or FindPart("RankShop")
        if pad then TouchPart(pad) end
    end

    -- AUTO SWORDS
    if CFG.BuySwords then
        FireRemote("BuySword"); FireRemote("PurchaseSword")
        FireRemote("BuySword",CFG.Island)
        local shop=FindPart("SwordShop") or FindPart("WeaponShop")
        if shop then TouchPart(shop) end
    end

    -- AUTO BELTS
    if CFG.BuyBelts then
        FireRemote("BuyBelt"); FireRemote("PurchaseBelt")
        FireRemote("BuyBelt",CFG.Island)
    end

    -- AUTO SKILLS
    if CFG.BuySkills then
        FireRemote("BuySkill"); FireRemote("PurchaseSkill"); FireRemote("UpgradeSkill")
    end

    -- AUTO SHURIKENS
    if CFG.BuyShurikens then
        FireRemote("BuyShuriken"); FireRemote("PurchaseShuriken")
    end

    -- AUTO CHI
    if CFG.AutoChi then
        local crate=FindPart("BlueChi") or FindPart("ChiCrate") or FindPart("Chi")
        if crate then TouchPart(crate) end
        FireRemote("CollectChi"); FireRemote("FarmChi")
    end

    -- FARM HOOPS
    if CFG.CollectHoops then
        for _,obj in pairs(Workspace:GetDescendants()) do
            if obj.Name=="Hoop" or obj.Name=="Ring" or obj.Name=="JumpHoop" then
                local p=obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart")
                if p then root.CFrame=p.CFrame+Vector3.new(0,3,0); task.wait(0.05) end
            end
        end
    end

    -- AUTO KILL
    if CFG.AutoKill then
        for _,p in pairs(Players:GetPlayers()) do
            if p~=Player and p.Character then
                local vr=p.Character:FindFirstChild("HumanoidRootPart")
                if vr then
                    root.CFrame=vr.CFrame+Vector3.new(0,0,2)
                    FireRemote("Attack"); FireRemote("Kill",p)
                end
            end
        end
    end
end)

-- respawn
Player.CharacterAdded:Connect(function(c)
    task.wait(1)
end)

print("[Realistic Beezy] Loaded — ImGui UI Black & Red")
