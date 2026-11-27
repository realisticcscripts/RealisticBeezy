-- ================================================================
--  Realistic Beezy  |  Ninja Legends  |  v4  |  Polished Black & Crimson
--  Refined interface, responsive layout, and all-element mastery
-- ================================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local TeleportService  = game:GetService("TeleportService")
local Workspace        = game:GetService("Workspace")
local VirtualUser = nil
pcall(function()
    VirtualUser = game:GetService("VirtualUser")
end)

local Player  = Players.LocalPlayer
local Camera  = Workspace.CurrentCamera

-- ================================================================
-- CONFIG
-- ================================================================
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
    Interval     = 0.15,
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

-- ================================================================
-- HELPERS
-- ================================================================
local function FireRemote(name, ...)
    local r = ReplicatedStorage:FindFirstChild(name, true)
    if r and r:IsA("RemoteEvent") then
        local a = table.pack(...)
        pcall(function() r:FireServer(table.unpack(a, 1, a.n)) end)
    end
end

local function FindPart(name)
    return Workspace:FindFirstChild(name, true)
end

-- Improved TouchPart: searches model hierarchy more aggressively
local function TouchPart(part)
    local char = Player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if not part then return end
    local bp = nil
    if part:IsA("BasePart") then
        bp = part
    else
        -- FindFirstChildWhichIsA supports recursive searches in Roblox Lua.
        bp = part:FindFirstChildWhichIsA("BasePart", true)
    end
    if bp then
        root.CFrame = bp.CFrame + Vector3.new(0, 4, 0)
        task.wait(0.08)
    end
end

-- Improved island teleport: tries multiple name patterns
local function TeleportToIsland(islandName)
    local char = Player.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    -- Search patterns: exact name, partial match inside workspace
    local function tryFind(name)
        local obj = Workspace:FindFirstChild(name, true)
        if obj then return obj end
        -- partial match fallback
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v.Name:lower():find(name:lower(), 1, true) then
                return v
            end
        end
        return nil
    end

    local obj = tryFind(islandName)
    if obj then
        TouchPart(obj)
        return true
    end

    -- Try stripping " Island" suffix and searching again
    local short = islandName:gsub(" Island$", "")
    local obj2 = tryFind(short)
    if obj2 then
        TouchPart(obj2)
        return true
    end

    return false
end

-- ================================================================
-- PALETTE  (rich black & red)
-- ================================================================
local C = {
    BG        = Color3.fromRGB(12, 13, 16),
    Surface   = Color3.fromRGB(20, 22, 27),
    Surface2  = Color3.fromRGB(28, 31, 37),
    Surface3  = Color3.fromRGB(38, 42, 50),
    Border    = Color3.fromRGB(48, 53, 62),
    BorderHi  = Color3.fromRGB(75, 82, 94),
    Red       = Color3.fromRGB(190, 38, 52),
    RedDark   = Color3.fromRGB(112, 25, 36),
    RedMid    = Color3.fromRGB(158, 32, 47),
    RedGlow   = Color3.fromRGB(232, 73, 88),
    RedPill   = Color3.fromRGB(180, 42, 57),
    Text      = Color3.fromRGB(240, 242, 246),
    TextDim   = Color3.fromRGB(157, 164, 176),
    TextRed   = Color3.fromRGB(235, 111, 123),
    TextMuted = Color3.fromRGB(111, 119, 132),
    Toggle    = Color3.fromRGB(44, 48, 57),
    White     = Color3.fromRGB(255, 255, 255),
    Black     = Color3.fromRGB(0, 0, 0),
    Success   = Color3.fromRGB(83, 190, 130),
}

-- ================================================================
-- GUI ROOT
-- ================================================================
local gui = Instance.new("ScreenGui")
gui.Name           = "RealisticBeezyV4"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.DisplayOrder   = 10
gui.Parent         = Player:WaitForChild("PlayerGui")

-- ================================================================
-- UTILITY BUILDERS
-- ================================================================
local function New(cls, props)
    local o = Instance.new(cls)
    for k, v in pairs(props) do
        if k ~= "Parent" then o[k] = v end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

local function Corner(r, p)
    New("UICorner", {CornerRadius = UDim.new(0, r), Parent = p})
end
local function Stroke(c, t, p)
    New("UIStroke", {Color = c, Thickness = t, Parent = p})
end
local function Pad(l, r, t, b, p)
    New("UIPadding", {
        PaddingLeft   = UDim.new(0, l), PaddingRight  = UDim.new(0, r),
        PaddingTop    = UDim.new(0, t), PaddingBottom = UDim.new(0, b),
        Parent = p
    })
end
local function List(sp, p)
    New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding   = UDim.new(0, sp),
        Parent    = p,
    })
end
local function Tween(o, props, dur, style, dir)
    TweenService:Create(o, TweenInfo.new(
        dur   or 0.18,
        style or Enum.EasingStyle.Quad,
        dir   or Enum.EasingDirection.Out
    ), props):Play()
end

-- ================================================================
-- BLOODY LOADING SCREEN  (5 seconds)
-- ================================================================
do
    local LG = Instance.new("ScreenGui")
    LG.Name = "BeezyLoader"; LG.ResetOnSpawn = false
    LG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    LG.IgnoreGuiInset = true; LG.DisplayOrder = 999
    LG.Parent = Player:WaitForChild("PlayerGui")

    local Bg = New("Frame",{
        Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.fromRGB(12,13,16),
        BorderSizePixel = 0, ZIndex = 100, Parent = LG,
    })

    -- blood panels top + bottom
    local function BloodPanel(yPos, h, c1, c2)
        local f = New("Frame",{
            Size = UDim2.new(1,0,0,h), Position = UDim2.new(0,0,yPos,0),
            BackgroundColor3 = c1, BorderSizePixel = 0, ZIndex = 101, Parent = Bg,
        })
        local g = Instance.new("UIGradient")
        g.Color    = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(1, c2),
        })
        g.Rotation = 90; g.Parent = f
        return f
    end
    BloodPanel(0,     200, Color3.fromRGB(56,22,29), Color3.fromRGB(20,16,21))
    BloodPanel(1,-200, Color3.fromRGB(20,16,21),  Color3.fromRGB(56,22,29))

    -- vignette
    New("ImageLabel",{
        Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
        Image="rbxassetid://6014261993",
        ImageColor3=Color3.fromRGB(90,0,0), ImageTransparency=0.25,
        ScaleType=Enum.ScaleType.Stretch, ZIndex=102, Parent=Bg,
    })

    -- center card
    local Card = New("Frame",{
        AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0.5,0,0.5,0),
        Size=UDim2.new(0,420,0,240), BackgroundTransparency=1,
        ZIndex=103, Parent=Bg,
    })

    -- glow behind title
    New("Frame",{
        AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0.5,0,0.33,0),
        Size=UDim2.new(0,320,0,8), BackgroundColor3=Color3.fromRGB(180,0,0),
        BorderSizePixel=0, ZIndex=103, Parent=Card,
    }).Parent = Card
    local glow = Instance.new("Frame")
    glow.AnchorPoint = Vector2.new(0.5,0.5)
    glow.Position    = UDim2.new(0.5,0,0.33,0)
    glow.Size        = UDim2.new(0,320,0,8)
    glow.BackgroundColor3 = Color3.fromRGB(180,0,0)
    glow.BorderSizePixel  = 0
    glow.ZIndex = 103
    Corner(4,glow); glow.Parent = Card

    -- REALISTIC title
    local Title = New("TextLabel",{
        AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0.5,0,0.28,0),
        Size=UDim2.new(1,0,0,80), BackgroundTransparency=1,
        Text="BEEZY", TextColor3=Color3.fromRGB(235,75,88),
        TextSize=68, Font=Enum.Font.GothamBlack,
        TextStrokeColor3=Color3.fromRGB(0,0,0), TextStrokeTransparency=0,
        ZIndex=105, Parent=Card,
    })

    -- drip line under title
    local DripLine = New("Frame",{
        AnchorPoint=Vector2.new(0.5,0), Position=UDim2.new(0.5,0,0.54,0),
        Size=UDim2.new(0,0,0,3), BackgroundColor3=Color3.fromRGB(210,10,10),
        BorderSizePixel=0, ZIndex=104, Parent=Card,
    })
    Corner(2, DripLine)

    -- subtitle
    New("TextLabel",{
        AnchorPoint=Vector2.new(0.5,0), Position=UDim2.new(0.5,0,0.63,0),
        Size=UDim2.new(1,0,0,22), BackgroundTransparency=1,
        Text="NINJA LEGENDS  /  LOADING INTERFACE",
        TextColor3=Color3.fromRGB(175,55,55), TextSize=13,
        Font=Enum.Font.GothamBold,
        TextStrokeColor3=Color3.fromRGB(0,0,0), TextStrokeTransparency=0.4,
        ZIndex=105, Parent=Card,
    })

    -- progress track
    local BarBg = New("Frame",{
        AnchorPoint=Vector2.new(0.5,0), Position=UDim2.new(0.5,0,0.86,0),
        Size=UDim2.new(0.88,0,0,5), BackgroundColor3=Color3.fromRGB(35,0,0),
        BorderSizePixel=0, ZIndex=105, Parent=Card,
    })
    Corner(3,BarBg)

    local Bar = New("Frame",{
        Size=UDim2.new(0,0,1,0), BackgroundColor3=Color3.fromRGB(205,18,18),
        BorderSizePixel=0, ZIndex=106, Parent=BarBg,
    })
    Corner(3,Bar)
    local barG = Instance.new("UIGradient")
    barG.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,65)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(150,0,0)),
    })
    barG.Parent = Bar

    -- animations
    TweenService:Create(DripLine, TweenInfo.new(0.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
        {Size=UDim2.new(0,290,0,3)}):Play()
    TweenService:Create(Bar, TweenInfo.new(4.5,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),
        {Size=UDim2.new(1,0,1,0)}):Play()

    -- pulse title
    local function doPulse()
        TweenService:Create(Title, TweenInfo.new(0.85,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,0,true),
            {TextTransparency=0.28}):Play()
    end
    doPulse()
    local pulseTimer = 0
    local pulseConn = RunService.Heartbeat:Connect(function(dt)
        pulseTimer = pulseTimer + dt
        if pulseTimer >= 1.8 then pulseTimer = 0; doPulse() end
    end)

    -- dismiss at 5 s
    task.delay(5, function()
        pulseConn:Disconnect()
        local desc = Bg:GetDescendants()
        for _, o in ipairs(desc) do
            pcall(function()
                if o:IsA("TextLabel") or o:IsA("TextButton") then
                    TweenService:Create(o,TweenInfo.new(0.5,Enum.EasingStyle.Quad),
                        {TextTransparency=1,BackgroundTransparency=1}):Play()
                elseif o:IsA("ImageLabel") then
                    TweenService:Create(o,TweenInfo.new(0.5,Enum.EasingStyle.Quad),
                        {ImageTransparency=1,BackgroundTransparency=1}):Play()
                elseif o:IsA("Frame") then
                    TweenService:Create(o,TweenInfo.new(0.5,Enum.EasingStyle.Quad),
                        {BackgroundTransparency=1}):Play()
                end
            end)
        end
        TweenService:Create(Bg,TweenInfo.new(0.6,Enum.EasingStyle.Quad),
            {BackgroundTransparency=1}):Play()
        task.delay(0.7, function() LG:Destroy() end)
    end)
end

-- ================================================================
-- TOAST NOTIFICATION
-- ================================================================
local function Toast(msg, good)
    local t = New("Frame",{
        AnchorPoint=Vector2.new(0.5,1),
        Position=UDim2.new(0.5,0,0.95,0),
        Size=UDim2.new(0,260,0,34),
        BackgroundColor3 = good and Color3.fromRGB(20,60,20) or C.Surface2,
        BorderSizePixel=0, ZIndex=200, Parent=gui,
    })
    Corner(8,t)
    Stroke(good and C.Success or C.Red, 1, t)
    New("TextLabel",{
        Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
        Text= (good and "✔  " or "⚡  ")..msg,
        TextColor3= good and C.Success or C.TextRed,
        TextSize=12, Font=Enum.Font.GothamBold, ZIndex=201, Parent=t,
    })
    t.Position = UDim2.new(0.5,0,1.1,0)
    Tween(t,{Position=UDim2.new(0.5,0,0.95,0)},0.3)
    task.delay(2.5, function()
        Tween(t,{Position=UDim2.new(0.5,0,1.1,0)},0.3)
        task.delay(0.35, function() t:Destroy() end)
    end)
end

-- ================================================================
-- MAIN WINDOW
-- ================================================================
local WIN_W, WIN_H = 480, 590

local Win = New("Frame",{
    Name="Window", AnchorPoint=Vector2.new(0.5,0.5),
    BackgroundColor3=C.BG, BorderSizePixel=0,
    Position=UDim2.new(0.5,0,0.5,0),
    Size=UDim2.new(0,WIN_W,0,WIN_H),
    ClipsDescendants=false, ZIndex=10, Parent=gui,
})
Corner(10, Win)
Stroke(C.BorderHi, 1.2, Win)

-- outer glow (fake drop-shadow via red-tinted image)
New("ImageLabel",{
    AnchorPoint=Vector2.new(0.5,0.5), BackgroundTransparency=1,
    Position=UDim2.new(0.5,0,0.5,8),
    Size=UDim2.new(1,40,1,40), ZIndex=9,
    Image="rbxassetid://6014261993",
    ImageColor3=Color3.fromRGB(100,0,0), ImageTransparency=0.65,
    ScaleType=Enum.ScaleType.Slice, SliceCenter=Rect.new(49,49,450,450),
    Parent=Win,
})

-- responsive scale
local uiScale = New("UIScale",{Scale=1,Parent=Win})
local function UpdateScale()
    Camera = Workspace.CurrentCamera
    if not Camera then return end
    local vp = Camera.ViewportSize
    local s = math.min(1, (vp.X - 20) / WIN_W, (vp.Y - 20) / WIN_H)
    uiScale.Scale = math.clamp(s, 0.25, 1)
end

UpdateScale()
local function WatchCamera(camera)
    Camera = camera
    if not camera then return end
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
    UpdateScale()
end
if Camera then
    WatchCamera(Camera)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    WatchCamera(Workspace.CurrentCamera)
end)

-- ================================================================
-- TITLE BAR
-- ================================================================
local TITLE_H = 48

local TitleBar = New("Frame",{
    Name="TitleBar", BackgroundColor3=C.Surface,
    BorderSizePixel=0, Size=UDim2.new(1,0,0,TITLE_H),
    ZIndex=11, Parent=Win,
})
Corner(10,TitleBar)
-- flatten bottom corners
New("Frame",{BackgroundColor3=C.Surface,BorderSizePixel=0,
    Position=UDim2.new(0,0,0.5,0),Size=UDim2.new(1,0,0.5,0),ZIndex=11,Parent=TitleBar})

-- red left accent
New("Frame",{BackgroundColor3=C.Red,BorderSizePixel=0,
    Size=UDim2.new(0,4,1,0),ZIndex=13,Parent=TitleBar})

-- logo dot
New("Frame",{
    AnchorPoint=Vector2.new(0,0.5), Position=UDim2.new(0,12,0.5,0),
    Size=UDim2.new(0,8,0,8), BackgroundColor3=C.RedGlow,
    BorderSizePixel=0, ZIndex=13, Parent=TitleBar,
})

-- title
New("TextLabel",{
    BackgroundTransparency=1,
    Position=UDim2.new(0,26,0,0), Size=UDim2.new(1,-110,1,0),
    Text="REALISTIC BEEZY   /   NINJA LEGENDS",
    TextColor3=C.Text, TextSize=13, Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Left, ZIndex=13, Parent=TitleBar,
})

-- window controls
local function WinBtn(xOff, label, bg)
    local b = New("TextButton",{
        AnchorPoint=Vector2.new(1,0.5),
        Position=UDim2.new(1,xOff,0.5,0),
        Size=UDim2.new(0,22,0,22),
        BackgroundColor3=bg, BorderSizePixel=0,
        Text=label, TextColor3=C.White, TextSize=14,
        Font=Enum.Font.GothamBold, ZIndex=14, Parent=TitleBar,
    })
    Corner(5,b); return b
end
local CloseBtn = WinBtn(-6,  "×", C.RedDark)
local MinBtn   = WinBtn(-32, "−", C.Surface3)

CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn,{BackgroundColor3=C.RedGlow},0.1) end)
CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn,{BackgroundColor3=C.RedDark},0.1) end)
CloseBtn.Activated:Connect(function()
    Tween(Win,{Size=UDim2.fromOffset(WIN_W,0),BackgroundTransparency=1},0.25)
    task.delay(0.3,function() gui:Destroy() end)
end)

local minimized = false
MinBtn.Activated:Connect(function()
    minimized = not minimized
    Tween(Win,{Size=UDim2.fromOffset(WIN_W, minimized and TITLE_H or WIN_H)},0.22)
end)

-- ================================================================
-- SMOOTH DRAG
-- ================================================================
do
    local dragging, dragInput = false, nil
    local dragStart, startPos = Vector3.zero, UDim2.new()
    local targetX, targetY   = 0, 0

    TitleBar.InputBegan:Connect(function(inp)
        local t = inp.UserInputType
        if t==Enum.UserInputType.MouseButton1 or t==Enum.UserInputType.Touch then
            dragging=true; dragInput=inp
            dragStart=inp.Position; startPos=Win.Position
            targetX=startPos.X.Offset; targetY=startPos.Y.Offset
        end
    end)
    TitleBar.InputEnded:Connect(function(inp)
        if inp==dragInput or inp.UserInputType==Enum.UserInputType.MouseButton1
            or inp.UserInputType==Enum.UserInputType.Touch then
            dragging=false; dragInput=nil
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        local t = inp.UserInputType
        if dragging and (t==Enum.UserInputType.MouseMovement
            or (dragInput and inp==dragInput)) then
            local d = inp.Position - dragStart
            targetX = startPos.X.Offset + d.X
            targetY = startPos.Y.Offset + d.Y
        end
    end)
    RunService.RenderStepped:Connect(function()
        if not dragging then return end
        local cx,cy = Win.Position.X.Offset, Win.Position.Y.Offset
        Win.Position = UDim2.new(
            startPos.X.Scale, cx+(targetX-cx)*0.32,
            startPos.Y.Scale, cy+(targetY-cy)*0.32
        )
    end)
end

-- ================================================================
-- TAB BAR
-- ================================================================
local TAB_H = 42

local TabBar = New("Frame",{
    BackgroundColor3=C.Surface, BorderSizePixel=0,
    Position=UDim2.new(0,0,0,TITLE_H),
    Size=UDim2.new(1,0,0,TAB_H), ZIndex=11, Parent=Win,
})
-- bottom separator
New("Frame",{BackgroundColor3=C.Red,BorderSizePixel=0,
    Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),ZIndex=12,Parent=TabBar})

local TabBtnHolder = New("ScrollingFrame",{
    BackgroundTransparency=1, BorderSizePixel=0,
    Active=true, ScrollingEnabled=true,
    Size=UDim2.new(1,0,1,0),
    CanvasSize=UDim2.new(0,0,0,0),
    AutomaticCanvasSize=Enum.AutomaticSize.X,
    ScrollingDirection=Enum.ScrollingDirection.X,
    ScrollBarThickness=0, ZIndex=12, Parent=TabBar,
})
local TabLayout = New("UIListLayout",{
    FillDirection=Enum.FillDirection.Horizontal,
    SortOrder=Enum.SortOrder.LayoutOrder,
    Padding=UDim.new(0,0), Parent=TabBtnHolder,
})

-- content area
local Content = New("Frame",{
    BackgroundColor3=C.BG, BorderSizePixel=0,
    Position=UDim2.new(0,0,0,TITLE_H+TAB_H),
    Size=UDim2.new(1,0,1,-(TITLE_H+TAB_H)),
    ClipsDescendants=true, ZIndex=10, Parent=Win,
})

-- Compact dashboard strip: shows live feature count at a glance.
local StatusBar = New("Frame",{
    BackgroundColor3=C.Surface, BorderSizePixel=0,
    Position=UDim2.new(0,0,0,0), Size=UDim2.new(1,0,0,30),
    ZIndex=12, Parent=Content,
})
New("Frame",{BackgroundColor3=C.Border,BorderSizePixel=0,
    Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),ZIndex=13,Parent=StatusBar})
New("TextLabel",{BackgroundTransparency=1,
    Position=UDim2.new(0,12,0,0),Size=UDim2.new(0.55,0,1,0),
    Text="BEEZY CONTROL CENTER",TextColor3=C.TextDim,TextSize=10,
    Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left,
    ZIndex=13,Parent=StatusBar})
local StatusCount = New("TextLabel",{BackgroundTransparency=1,
    AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,0),
    Size=UDim2.new(0.42,0,1,0),Text="0 ENABLED",
    TextColor3=C.TextRed,TextSize=10,Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Right,ZIndex=13,Parent=StatusBar})
local function RefreshStatus()
    local count=0
    for _,value in pairs(CFG) do
        if value==true then count=count+1 end
    end
    StatusCount.Text=tostring(count).." ENABLED"
    Tween(StatusCount,{TextColor3=count>0 and C.RedGlow or C.TextDim},0.15)
end

-- ================================================================
-- TAB SYSTEM
-- ================================================================
local Tabs, ActiveTab = {}, nil

local function NewTab(icon, name)
    local page = New("ScrollingFrame",{
        BackgroundTransparency=1, BorderSizePixel=0,
        Active=true, ScrollingEnabled=true,
        Position=UDim2.new(0,0,0,34),
        Size=UDim2.new(1,0,1,-34), Visible=false,
        ScrollBarThickness=4, ScrollBarImageColor3=C.RedMid,
        CanvasSize=UDim2.new(0,0,0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ZIndex=11, Parent=Content,
    })
    Pad(10,10,10,10,page)
    List(8,page)

    local btn = New("TextButton",{
        BackgroundColor3=C.Surface, BorderSizePixel=0,
        LayoutOrder=#Tabs+1,
        Size=UDim2.new(0,0,1,0), AutomaticSize=Enum.AutomaticSize.X,
        Text= icon.."  "..name,
        TextColor3=C.TextMuted, TextSize=13,
        Font=Enum.Font.GothamBold, ZIndex=13, Parent=TabBtnHolder,
    })
    Pad(12,12,0,0,btn)

    local indicator = New("Frame",{
        BackgroundColor3=C.Red, BorderSizePixel=0,
        Position=UDim2.new(0,0,1,-2),
        Size=UDim2.new(0,0,0,2),
        Visible=false, ZIndex=14, Parent=btn,
    })

    local tab = {btn=btn, page=page, indicator=indicator}
    table.insert(Tabs, tab)

    btn.Activated:Connect(function()
        for _, t in ipairs(Tabs) do
            t.page.Visible=false
            Tween(t.btn,{BackgroundColor3=C.Surface,TextColor3=C.TextMuted},0.14)
            Tween(t.indicator,{Size=UDim2.new(0,0,0,2)},0.14)
            t.indicator.Visible=false
        end
        page.Visible=true
        Tween(btn,{BackgroundColor3=C.Surface2,TextColor3=C.TextRed},0.14)
        indicator.Visible=true
        Tween(indicator,{Size=UDim2.new(1,0,0,2)},0.18)
        ActiveTab=tab
    end)

    return tab
end

local function SelectTab(tab)
    for _, t in ipairs(Tabs) do
        t.page.Visible=false
        t.btn.BackgroundColor3=C.Surface
        t.btn.TextColor3=C.TextMuted
        t.indicator.Visible=false
        t.indicator.Size=UDim2.new(0,0,0,2)
    end
    tab.page.Visible=true
    tab.btn.BackgroundColor3=C.Surface2
    tab.btn.TextColor3=C.TextRed
    tab.indicator.Visible=true
    tab.indicator.Size=UDim2.new(1,0,0,2)
    ActiveTab=tab
end

-- ================================================================
-- SECTION / WIDGET BUILDERS
-- ================================================================
local function Section(page, title, order)
    local sec = New("Frame",{
        BackgroundColor3=C.Surface, BorderSizePixel=0,
        LayoutOrder=order or 0,
        Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,
        ZIndex=12, Parent=page,
    })
    Corner(8,sec)
    Stroke(C.Border,1,sec)

    -- header
    local hdr = New("Frame",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        Size=UDim2.new(1,0,0,30), ZIndex=13, Parent=sec,
    })
    Corner(8,hdr)
    New("Frame",{BackgroundColor3=C.Surface2,BorderSizePixel=0,
        Position=UDim2.new(0,0,0.5,0),Size=UDim2.new(1,0,0.5,0),ZIndex=13,Parent=hdr})
    -- red accent
    local accent=New("Frame",{BackgroundColor3=C.Red,BorderSizePixel=0,
        Size=UDim2.new(0,4,1,0),ZIndex=14,Parent=hdr})
    Corner(2,accent)
    New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,0),Size=UDim2.new(1,-16,1,0),
        Text=title:upper(),TextColor3=C.TextRed,TextSize=10,
        Font=Enum.Font.GothamBold,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=hdr})

    local body=New("Frame",{
        BackgroundTransparency=1,BorderSizePixel=0,
        Position=UDim2.new(0,0,0,32),
        Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,
        ZIndex=12,Parent=sec,
    })
    Pad(8,8,4,8,body)
    List(5,body)
    return body
end

-- Toggle widget
local function Toggle(parent, label, desc, default, order, cb)
    local h = desc and 54 or 44
    local row = New("Frame",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        LayoutOrder=order or 0, Size=UDim2.new(1,0,0,h),
        ZIndex=13, Parent=parent,
    })
    Corner(6,row)

    New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,desc and 8 or 0),
        Size=UDim2.new(1,-76,0,20),
        Text=label,TextColor3=C.Text,TextSize=13,
        Font=Enum.Font.GothamBold,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=row})

    if desc then
        New("TextLabel",{BackgroundTransparency=1,
            Position=UDim2.new(0,12,0,29),Size=UDim2.new(1,-76,0,15),
            Text=desc,TextColor3=C.TextMuted,TextSize=9,Font=Enum.Font.Gotham,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=row})
    end

    local state = default or false
    local pill = New("Frame",{
        BackgroundColor3=state and C.RedPill or C.Toggle,
        BorderSizePixel=0,
        Position=UDim2.new(1,-56,0.5,-12),
        Size=UDim2.new(0,46,0,24), ZIndex=14,Parent=row,
    })
    Corner(10,pill)
    local knob = New("Frame",{
        BackgroundColor3=C.White, BorderSizePixel=0,
        Position=UDim2.new(0,state and 24 or 3,0.5,-9),
        Size=UDim2.new(0,18,0,18), ZIndex=15,Parent=pill,
    })
    Corner(7,knob)

    local zone=New("TextButton",{BackgroundTransparency=1,
        Size=UDim2.new(1,0,1,0),Text="",ZIndex=16,Parent=row})
    zone.Activated:Connect(function()
        state=not state
        Tween(pill,{BackgroundColor3=state and C.RedPill or C.Toggle},0.16)
        Tween(knob,{Position=state and UDim2.new(0,25,0.5,-9) or UDim2.new(0,3,0.5,-9)},0.18,Enum.EasingStyle.Back)
        if cb then cb(state) end
        RefreshStatus()
    end)
    return row
end

-- Button widget
local function Button(parent, label, desc, order, cb)
    local h = desc and 52 or 42
    local btn = New("TextButton",{
        BackgroundColor3=C.Surface2, BorderSizePixel=0,
        LayoutOrder=order or 0, Size=UDim2.new(1,0,0,h),
        Text="", ZIndex=13,Parent=parent,
    })
    Corner(6,btn)
    Stroke(C.RedDark,1,btn)

    -- left accent line
    local acc=New("Frame",{BackgroundColor3=C.Red,BorderSizePixel=0,
        Size=UDim2.new(0,3,0.6,0),AnchorPoint=Vector2.new(0,0.5),
        Position=UDim2.new(0,0,0.5,0),ZIndex=14,Parent=btn})
    Corner(2,acc)

    New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,14,0,desc and 8 or 0),Size=UDim2.new(1,-24,0,20),
        Text=label,TextColor3=C.TextRed,TextSize=13,
        Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left,
        ZIndex=14,Parent=btn})
    if desc then
        New("TextLabel",{BackgroundTransparency=1,
            Position=UDim2.new(0,14,0,29),Size=UDim2.new(1,-24,0,15),
            Text=desc,TextColor3=C.TextMuted,TextSize=9,Font=Enum.Font.Gotham,
            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=btn})
    end

    btn.MouseEnter:Connect(function() Tween(btn,{BackgroundColor3=C.Surface3},0.1) end)
    btn.MouseLeave:Connect(function() Tween(btn,{BackgroundColor3=C.Surface2},0.1) end)
    btn.Activated:Connect(function()
        Tween(btn,{BackgroundColor3=C.RedDark},0.08)
        task.delay(0.14,function() Tween(btn,{BackgroundColor3=C.Surface2},0.14) end)
        if cb then task.spawn(cb) end
    end)
    return btn
end

-- Slider widget
local function Slider(parent, label, min, max, default, order, cb)
    local row=New("Frame",{
        BackgroundColor3=C.Surface2,BorderSizePixel=0,
        LayoutOrder=order or 0,Size=UDim2.new(1,0,0,62),
        ZIndex=13,Parent=parent,
    })
    Corner(6,row)

    local valLbl=New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,10,0,7),Size=UDim2.new(1,-16,0,16),
        Text=label..":  "..tostring(default),
        TextColor3=C.Text,TextSize=12,Font=Enum.Font.GothamBold,
        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=row})

    local track=New("Frame",{
        BackgroundColor3=C.Toggle,BorderSizePixel=0, Active=true,
        Position=UDim2.new(0,12,0,40),
        Size=UDim2.new(1,-20,0,6),ZIndex=14,Parent=row})
    Corner(3,track)

    local ratio = (default-min)/math.max(1,(max-min))
    local fill=New("Frame",{BackgroundColor3=C.RedMid,BorderSizePixel=0,
        Size=UDim2.new(ratio,0,1,0),ZIndex=15,Parent=track})
    Corner(3,fill)
    local knob=New("Frame",{
        AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.White,
        BorderSizePixel=0,Active=true,Position=UDim2.new(ratio,0,0.5,0),
        Size=UDim2.new(0,18,0,18),ZIndex=16,Parent=track})
    Corner(7,knob)

    local dragging,activeTouch=false,nil
    local function SetFromInput(inp)
        local w=math.max(1,track.AbsoluteSize.X)
        local r=math.clamp((inp.Position.X-track.AbsolutePosition.X)/w,0,1)
        local val=math.floor(min+r*(max-min))
        fill.Size=UDim2.new(r,0,1,0); knob.Position=UDim2.new(r,0,0.5,0)
        valLbl.Text=label..":  "..tostring(val)
        if cb then cb(val) end
    end
    local function StartDrag(inp)
        local t=inp.UserInputType
        if t==Enum.UserInputType.MouseButton1 or t==Enum.UserInputType.Touch then
            dragging=true
            activeTouch=(t==Enum.UserInputType.Touch) and inp or nil
            SetFromInput(inp)
        end
    end
    knob.InputBegan:Connect(StartDrag); track.InputBegan:Connect(StartDrag)
    UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType==Enum.UserInputType.MouseMovement
            or (activeTouch and inp==activeTouch) then SetFromInput(inp) end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1
            or (activeTouch and inp==activeTouch) then
            dragging=false; activeTouch=nil end
    end)
    return row
end

-- Dropdown widget  (improved: proper open/close, keyboard dismiss, correct state)
local openDropdown = nil  -- track which dropdown is open globally

local function Dropdown(parent, label, options, default, order, cb)
    local selected = default or options[1]
    local open = false

    local wrapper=New("Frame",{
        BackgroundTransparency=1,BorderSizePixel=0,
        LayoutOrder=order or 0,Size=UDim2.new(1,0,0,40),
        ZIndex=20,Parent=parent,
    })

    local row=New("Frame",{
        BackgroundColor3=C.Surface2,BorderSizePixel=0,
        Size=UDim2.new(1,0,0,40),ClipsDescendants=false,
        ZIndex=20,Parent=wrapper})
    Corner(6,row)
    Stroke(C.Border,1,row)

    local display=New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(0,12,0,0),Size=UDim2.new(1,-38,1,0),
        Text=label..":  "..selected,TextColor3=C.Text,TextSize=11,
        Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
        ZIndex=21,Parent=row})

    local arrow=New("TextLabel",{BackgroundTransparency=1,
        Position=UDim2.new(1,-28,0,0),Size=UDim2.new(0,22,1,0),
        Text="▾",TextColor3=C.TextRed,TextSize=13,
        Font=Enum.Font.GothamBold,ZIndex=21,Parent=row})

    -- dropdown list
    local dd=New("Frame",{
        BackgroundColor3=C.Surface2,BorderSizePixel=0,
        Position=UDim2.new(0,0,1,4),
        Size=UDim2.new(1,0,0,0),
        ClipsDescendants=true,Visible=false,ZIndex=30,Parent=row})
    Corner(6,dd)
    Stroke(C.Red,1,dd)
    List(0,dd)

    local function CloseDD()
        open=false
        Tween(dd,{Size=UDim2.new(1,0,0,0)},0.16)
        arrow.Text="▾"
        task.delay(0.17,function() dd.Visible=false end)
        openDropdown=nil
    end
    local function OpenDD()
        if openDropdown and openDropdown~=CloseDD then openDropdown() end
        open=true; dd.Visible=true
        Tween(dd,{Size=UDim2.new(1,0,0,math.min(#options,6)*34)},0.18)
        arrow.Text="▴"
        openDropdown=CloseDD
    end

    for i,opt in ipairs(options) do
        local ob=New("TextButton",{
            BackgroundColor3=C.Surface2,BorderSizePixel=0,
            LayoutOrder=i,Size=UDim2.new(1,0,0,34),
            Text="   "..opt,TextColor3=C.Text,TextSize=11,
            Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
            ZIndex=31,Parent=dd})
        -- highlight selected
        if opt==selected then ob.TextColor3=C.TextRed end
        ob.MouseEnter:Connect(function()
            Tween(ob,{BackgroundColor3=Color3.fromRGB(40,10,10)},0.08)
            ob.TextColor3=C.TextRed
        end)
        ob.MouseLeave:Connect(function()
            Tween(ob,{BackgroundColor3=C.Surface2},0.08)
            ob.TextColor3= opt==selected and C.TextRed or C.Text
        end)
        ob.Activated:Connect(function()
            selected=opt
            display.Text=label..":  "..opt
            CloseDD()
            -- reset text colours
            for _,ch in ipairs(dd:GetChildren()) do
                if ch:IsA("TextButton") then
                    ch.TextColor3= ch.Text:sub(4)==opt and C.TextRed or C.Text
                end
            end
            if cb then cb(opt) end
        end)
    end

    local zone=New("TextButton",{BackgroundTransparency=1,
        Size=UDim2.new(1,0,1,0),Text="",ZIndex=22,Parent=row})
    zone.Activated:Connect(function()
        if open then CloseDD() else OpenDD() end
    end)

    -- expose getter
    local function getSelected() return selected end
    return wrapper, getSelected
end

-- ================================================================
-- BUILD TABS
-- ================================================================
local T_Main  = NewTab("⌂","Home")
local T_Farm  = NewTab("⚔","Farm")
local T_Buy   = NewTab("＋","Upgrades")
local T_Move  = NewTab("↗","Movement")
local T_Misc  = NewTab("⚙","Settings")

SelectTab(T_Main)
RefreshStatus()

-- ================================================================
-- MAIN TAB
-- ================================================================
local sGen = Section(T_Main.page,"Session",1)
Toggle(sGen,"Anti-AFK","Helps prevent idle timeout",true,1,function(v) CFG.AntiAFK=v end)

-- Island section with improved teleport
local sIsland = Section(T_Main.page,"Island Travel",2)
local _, getIsland = Dropdown(sIsland,"Island",Islands,CFG.Island,1,function(v)
    CFG.Island=v
end)

Button(sIsland,"Teleport to Island","Go to the selected island",2,function()
    local name = getIsland()
    local ok   = TeleportToIsland(name)
    -- also fire remotes
    FireRemote("TeleportToIsland",name)
    FireRemote("BuyIsland",name)
    Toast(ok and ("Teleported → "..name) or "Island not found in Workspace", ok)
end)

Button(sIsland,"Unlock All Islands","Visits every island sequentially",3,function()
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        Toast("No character found",false); return
    end
    local origin = char.HumanoidRootPart.CFrame
    task.spawn(function()
        local done = 0
        for _, name in ipairs(Islands) do
            -- Try multiple remote names
            FireRemote("UnlockIsland",name)
            FireRemote("BuyIsland",name)
            FireRemote("TeleportToIsland",name)
            local ok = TeleportToIsland(name)
            if ok then done=done+1 end
            task.wait(0.5)
        end
        -- return home
        local c2 = Player.Character
        if c2 and c2:FindFirstChild("HumanoidRootPart") then
            c2.HumanoidRootPart.CFrame = origin
        end
        Toast("Visited "..done.."/"..#Islands.." islands", done>0)
    end)
    Toast("Unlocking all islands...",true)
end)

-- Element section: one action cycles through the complete element list.
local sEl = Section(T_Main.page,"Element Mastery",3)
New("TextLabel",{
    BackgroundTransparency=1,
    Size=UDim2.new(1,0,0,34),
    LayoutOrder=1,
    Text="Run the mastery action for every listed element in sequence.",
    TextColor3=C.TextDim,
    TextSize=11,
    Font=Enum.Font.Gotham,
    TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,
    ZIndex=14,
    Parent=sEl,
})
Button(sEl,"Master All Elements","Cycles through all "..#Elements.." elements",2,function()
    Toast("Starting all-element mastery...",true)
    task.spawn(function()
        local completed = 0
        for _, elementName in ipairs(Elements) do
            FireRemote("MasterElement",elementName)
            FireRemote("ActivateElement",elementName)
            local pad = FindPart(elementName)
                or FindPart(elementName.." Pad")
                or FindPart(elementName.." Scroll")
            if pad then
                TouchPart(pad)
            end
            completed = completed + 1
            task.wait(0.3)
        end
        Toast("Processed "..completed.."/"..#Elements.." elements",completed == #Elements)
    end)
end)

-- ================================================================
-- FARM TAB
-- ================================================================
local sFarm = Section(T_Farm.page,"Farming",1)
Toggle(sFarm,"Auto Swing","Swings katana for Ninjitsu",false,1,function(v) CFG.Swing=v end)
Toggle(sFarm,"Auto Sell","Sells Ninjitsu automatically",false,2,function(v) CFG.Sell=v end)
Toggle(sFarm,"Auto Chi","Collects blue chi crates",false,3,function(v) CFG.AutoChi=v end)
Toggle(sFarm,"Farm Hoops","Collects hoop rings automatically",false,4,function(v) CFG.CollectHoops=v end)
Slider(sFarm,"Farm Rate",1,5,3,5,function(v) CFG.Interval=0.35-(v-1)*0.05 end)

local sKill = Section(T_Farm.page,"Combat",2)
Toggle(sKill,"Auto Kill","Teleports to players & attacks",false,1,function(v) CFG.AutoKill=v end)
Toggle(sKill,"Auto Invisible","Makes character invisible",false,2,function(v)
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

-- ================================================================
-- BUY TAB
-- ================================================================
local sBuy = Section(T_Buy.page,"Automatic Upgrades",1)
Toggle(sBuy,"Auto Buy Ranks","Buys ranks automatically",false,1,function(v) CFG.BuyRanks=v end)
Toggle(sBuy,"Auto Buy Swords","Buys swords on island",false,2,function(v) CFG.BuySwords=v end)
Toggle(sBuy,"Auto Buy Belts","Buys belts on island",false,3,function(v) CFG.BuyBelts=v end)
Toggle(sBuy,"Auto Buy Skills","Buys skills on island",false,4,function(v) CFG.BuySkills=v end)
Toggle(sBuy,"Auto Buy Shurikens","Buys shurikens on island",false,5,function(v) CFG.BuyShurikens=v end)

local sBuyIsland = Section(T_Buy.page,"Island Target",2)
local _, getBuyIsland = Dropdown(sBuyIsland,"Island",Islands,CFG.Island,1,function(v)
    CFG.Island=v
end)
Button(sBuyIsland,"Force Buy on Island","Fire all buy remotes for chosen island",2,function()
    local name = getBuyIsland()
    FireRemote("BuySword",name)
    FireRemote("BuyBelt",name)
    FireRemote("BuySkill",name)
    FireRemote("BuyShuriken",name)
    FireRemote("BuyRank")
    TeleportToIsland(name)
    Toast("Buying on "..name,true)
end)

-- ================================================================
-- MOVE TAB
-- ================================================================
local sSpeed = Section(T_Move.page,"Movement Tuning",1)
Slider(sSpeed,"Walk Speed",16,500,16,1,function(v)
    CFG.WalkSpeed=v
    local c=Player.Character
    if c and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed=v end
end)
Slider(sSpeed,"Jump Power",50,500,50,2,function(v)
    CFG.JumpPower=v
    local c=Player.Character
    if c and c:FindFirstChild("Humanoid") then c.Humanoid.JumpPower=v end
end)
Slider(sSpeed,"Fly Speed",20,400,80,3,function(v) CFG.FlySpeed=v end)

local sFly=Section(T_Move.page,"Fly",2)
Toggle(sFly,"Enable Fly","Keyboard or on-screen touch controls",false,1,function(v)
    CFG.Fly=v
    if not v then
        local c=Player.Character
        if c and c:FindFirstChild("HumanoidRootPart") then
            c.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
        end
    end
end)

local sNoclip=Section(T_Move.page,"Noclip",3)
Toggle(sNoclip,"Enable Noclip","Walk through all walls",false,1,function(v) CFG.Noclip=v end)

local sTp=Section(T_Move.page,"Teleport",4)
Button(sTp,"Teleport to Spawn","Returns to map origin (0,10,0)",1,function()
    local c=Player.Character
    if c and c:FindFirstChild("HumanoidRootPart") then
        c.HumanoidRootPart.CFrame=CFrame.new(0,10,0)
        Toast("Teleported to Spawn",true)
    end
end)

-- ================================================================
-- MISC TAB
-- ================================================================
local sPlayers=Section(T_Misc.page,"Players",1)
Toggle(sPlayers,"ESP","Highlights players through walls",false,1,function(v) CFG.ESP=v end)

local sUtil=Section(T_Misc.page,"Quick Actions",2)
Button(sUtil,"Copy Player ID","Copies your Roblox UserId",1,function()
    if setclipboard then
        setclipboard(tostring(Player.UserId))
        Toast("Copied ID: "..Player.UserId,true)
    else
        Toast("setclipboard not available",false)
    end
end)
Button(sUtil,"Server Hop","Rejoins a fresh server",2,function()
    Toast("Server hopping...",true)
    task.delay(0.5,function() TeleportService:Teleport(game.PlaceId) end)
end)
Button(sUtil,"Rejoin","Rejoins current server",3,function()
    Toast("Rejoining...",true)
    task.delay(0.5,function() TeleportService:Teleport(game.PlaceId) end)
end)

local sInfo=Section(T_Misc.page,"Info",3)
New("TextLabel",{
    BackgroundTransparency=1,
    Size=UDim2.new(1,0,0,22),LayoutOrder=1,
    Text="  Player: "..Player.Name.."  |  ID: "..Player.UserId,
    TextColor3=C.TextDim,TextSize=11,Font=Enum.Font.Gotham,
    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=sInfo,
})
New("TextLabel",{
    BackgroundTransparency=1,
    Size=UDim2.new(1,0,0,22),LayoutOrder=2,
    Text="  Script: Realistic Beezy v4  |  github.com/realisticcscripts",
    TextColor3=C.TextMuted,TextSize=10,Font=Enum.Font.Gotham,
    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=14,Parent=sInfo,
})

-- ================================================================
-- FLY SYSTEM (keyboard + Android touch controls)
-- ================================================================
local flyBV, flyBG
local mobileDirections = {
    Forward = false, Back = false, Left = false, Right = false,
    Up = false, Down = false,
}

local flyPad = New("Frame", {
    Name = "MobileFlyControls",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -18, 0.58, 0),
    Size = UDim2.fromOffset(142, 204),
    BackgroundTransparency = 1,
    Visible = UserInputService.TouchEnabled,
    ZIndex = 250,
    Parent = gui,
})

local function MakeFlyButton(label, x, y, direction)
    local button = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, x, 0, y),
        Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = C.Surface2,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = C.White,
        TextSize = 17,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        ZIndex = 251,
        Parent = flyPad,
    })
    Corner(10, button)
    Stroke(C.Red, 1.5, button)

    local heldInput = nil
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            heldInput = input
            mobileDirections[direction] = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if heldInput and (input == heldInput
            or input.UserInputType == Enum.UserInputType.MouseButton1) then
            heldInput = nil
            mobileDirections[direction] = false
        end
    end)
    return button
end

MakeFlyButton("▲", 71, 25, "Forward")
MakeFlyButton("▼", 71, 123, "Back")
MakeFlyButton("◀", 23, 74, "Left")
MakeFlyButton("▶", 119, 74, "Right")
MakeFlyButton("＋", 23, 172, "Up")
MakeFlyButton("－", 119, 172, "Down")

RunService.Heartbeat:Connect(function()
    flyPad.Visible = UserInputService.TouchEnabled and CFG.Fly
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
        Camera = Workspace.CurrentCamera
        if not Camera then return end
        local dir=Vector3.zero
        if UserInputService.KeyboardEnabled then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir=dir+Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir=dir-Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir=dir-Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir=dir+Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir=dir+Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir=dir-Vector3.new(0,1,0) end
        end

        -- Touch buttons can be combined for diagonal movement.
        if mobileDirections.Forward then dir=dir+Camera.CFrame.LookVector end
        if mobileDirections.Back then dir=dir-Camera.CFrame.LookVector end
        if mobileDirections.Left then dir=dir-Camera.CFrame.RightVector end
        if mobileDirections.Right then dir=dir+Camera.CFrame.RightVector end
        if mobileDirections.Up then dir=dir+Vector3.new(0,1,0) end
        if mobileDirections.Down then dir=dir-Vector3.new(0,1,0) end

        flyBV.Velocity=dir.Magnitude>0 and dir.Unit*CFG.FlySpeed or Vector3.zero
        flyBG.CFrame=Camera.CFrame
    else
        for name in pairs(mobileDirections) do mobileDirections[name] = false end
        if flyBV then flyBV:Destroy(); flyBV=nil end
        if flyBG then flyBG:Destroy(); flyBG=nil end
    end
end)

-- ================================================================
-- NOCLIP
-- ================================================================
RunService.Stepped:Connect(function()
    if not CFG.Noclip then return end
    local char=Player.Character
    if char then
        for _,v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide=false end
        end
    end
end)

-- ================================================================
-- SPEED / JUMP LOCK
-- ================================================================
RunService.Heartbeat:Connect(function()
    local char=Player.Character
    if char then
        local h=char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=CFG.WalkSpeed; h.JumpPower=CFG.JumpPower end
    end
end)

-- ================================================================
-- ESP
-- ================================================================
local ESPFolder=Instance.new("Folder",Workspace); ESPFolder.Name="BeezyESP_v4"
RunService.Heartbeat:Connect(function()
    for _,v in pairs(ESPFolder:GetChildren()) do v:Destroy() end
    if not CFG.ESP then return end
    for _,p in pairs(Players:GetPlayers()) do
        if p~=Player and p.Character then
            local root=p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local bb=Instance.new("BillboardGui",ESPFolder)
                bb.AlwaysOnTop=true; bb.Size=UDim2.new(0,110,0,30)
                bb.StudsOffset=Vector3.new(0,3.5,0); bb.Adornee=root
                local lbl=Instance.new("TextLabel",bb)
                lbl.BackgroundTransparency=1; lbl.Size=UDim2.new(1,0,1,0)
                lbl.Text="⚡ "..p.Name; lbl.TextColor3=C.TextRed
                lbl.TextSize=13; lbl.Font=Enum.Font.GothamBold
                lbl.TextStrokeTransparency=0
            end
        end
    end
end)

-- ================================================================
-- ANTI AFK
-- ================================================================
Player.Idled:Connect(function()
    if CFG.AntiAFK and VirtualUser then
        pcall(function()
            local camera = Workspace.CurrentCamera
            local cameraCFrame = camera and camera.CFrame or CFrame.new()
            VirtualUser:Button2Down(Vector2.zero, cameraCFrame)
            task.wait(1)
            VirtualUser:Button2Up(Vector2.zero, cameraCFrame)
        end)
    end
end)

-- ================================================================
-- MAIN FARM LOOP
-- ================================================================
-- Use the equipped Roblox Tool's normal activation for swinging instead
-- of firing guessed RemoteEvent names. Auto-sell looks for a real sell pad
-- and briefly moves the character onto it so the game's touch logic can run.
local farmTick=0
local lastSell=0
local sellBusy=false

local function ActivateEquippedTool()
    local char=Player.Character
    if not char then return end
    local hum=char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local tool=char:FindFirstChildOfClass("Tool")
    if not tool then
        local backpack=Player:FindFirstChildOfClass("Backpack")
        if backpack then
            tool=backpack:FindFirstChildOfClass("Tool")
            if tool then
                pcall(function() hum:EquipTool(tool) end)
            end
        end
    end
    if tool then pcall(function() tool:Activate() end) end
end

local function FindSellPad()
    local names={sellpad=true,sellarea=true,sellcircle=true,sellzone=true,sell=true}
    for _,obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and names[obj.Name:lower()] then
            return obj
        end
    end
    -- Some versions put the actual touch part inside a named sell model.
    for _,obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and names[obj.Name:lower()] then
            local part=obj:FindFirstChildWhichIsA("BasePart",true)
            if part then return part end
        end
    end
    return nil
end

RunService.Heartbeat:Connect(function(dt)
    farmTick=farmTick+dt
    if farmTick<CFG.Interval then return end
    farmTick=0
    local char=Player.Character
    if not char then return end
    local root=char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if CFG.Swing then
        ActivateEquippedTool()
    end

    if CFG.Sell and not sellBusy and (os.clock()-lastSell)>=5 then
        local pad=FindSellPad()
        if pad then
            sellBusy=true
            lastSell=os.clock()
            task.spawn(function()
                local currentChar=Player.Character
                local currentRoot=currentChar and currentChar:FindFirstChild("HumanoidRootPart")
                if currentRoot and pad.Parent then
                    currentRoot.CFrame=pad.CFrame+Vector3.new(0,3,0)
                    task.wait(1.25)
                end
                sellBusy=false
            end)
        end
    end

    if CFG.BuyRanks then
        FireRemote("BuyRank"); FireRemote("PurchaseRank"); FireRemote("UpgradeRank")
        local pad=FindPart("RankPad") or FindPart("RankShop")
        if pad then TouchPart(pad) end
    end

    if CFG.BuySwords then
        FireRemote("BuySword"); FireRemote("PurchaseSword")
        FireRemote("BuySword",CFG.Island)
        local shop=FindPart("SwordShop") or FindPart("WeaponShop")
        if shop then TouchPart(shop) end
    end

    if CFG.BuyBelts then
        FireRemote("BuyBelt"); FireRemote("PurchaseBelt")
        FireRemote("BuyBelt",CFG.Island)
    end

    if CFG.BuySkills then
        FireRemote("BuySkill"); FireRemote("PurchaseSkill"); FireRemote("UpgradeSkill")
    end

    if CFG.BuyShurikens then
        FireRemote("BuyShuriken"); FireRemote("PurchaseShuriken")
    end

    if CFG.AutoChi then
        local crate=FindPart("BlueChi") or FindPart("ChiCrate") or FindPart("Chi")
        if crate then TouchPart(crate) end
        FireRemote("CollectChi"); FireRemote("FarmChi")
    end

    if CFG.CollectHoops then
        for _,obj in pairs(Workspace:GetDescendants()) do
            if obj.Name=="Hoop" or obj.Name=="Ring" or obj.Name=="JumpHoop" then
                local p=obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart")
                if p then root.CFrame=p.CFrame+Vector3.new(0,3,0); task.wait(0.05) end
            end
        end
    end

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

-- ================================================================
-- RESPAWN HANDLER
-- ================================================================
Player.CharacterAdded:Connect(function()
    task.wait(1.5)
end)

print("[Realistic Beezy v4] Loaded")
