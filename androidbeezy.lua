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
gui.Name           = "RealisticBeezyKavoV5"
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
-- KAVO UI  |  LARGE, MOBILE-FRIENDLY, DRAGGABLE
-- ================================================================
local KavoURL = "https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"
local KavoSource
local KavoOK, KavoResult = pcall(function()
    return game:HttpGet(KavoURL)
end)
if KavoOK then
    KavoSource = KavoResult
end

if not KavoSource or #KavoSource < 1000 then
    Toast("Kavo UI could not be downloaded", false)
    error("Realistic Beezy: failed to fetch Kavo UI library")
end

local KavoLoader = loadstring(KavoSource)
if not KavoLoader then
    error("Realistic Beezy: Kavo UI source did not compile")
end
local Kavo = KavoLoader()

local Window = Kavo.CreateLib("REALISTIC BEEZY  |  NINJA LEGENDS", "DarkTheme")

-- Kavo's window is draggable by its title/header. Keep its root comfortably
-- large on desktop while constraining it to the available mobile viewport.
local function FitKavoWindow()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize

    -- Motorola Razr 60: use nearly the full usable width and about 80% of
    -- the tall inner display. The scale is allowed above 1 on high-DPI phones.
    -- On the smaller cover display, the same calculation scales the panel down.
    local baseWidth, baseHeight = 560, 1150
    local usableWidth = math.max(280, viewport.X - 24)
    local usableHeight = math.max(320, viewport.Y - 40)
    local scale = math.min(usableWidth / baseWidth, usableHeight / baseHeight)
    scale = math.clamp(scale, 0.45, 2.5)

    for _, obj in ipairs(game.CoreGui:GetDescendants()) do
        if obj:IsA("Frame") and obj.Name == "Main" and obj.Parent and obj.Parent:IsA("ScreenGui") then
            obj.Size = UDim2.fromOffset(baseWidth, baseHeight)
            obj.AnchorPoint = Vector2.new(0.5, 0.5)
            obj.Position = UDim2.new(0.5, 0, 0.5, 0)

            local side = obj:FindFirstChild("MainSide")
            if side then
                side.Size = UDim2.new(0, 158, 1, -60)
                local tabs = side:FindFirstChild("tabFrames")
                if tabs then tabs.Size = UDim2.new(0, 144, 1, -6) end
            end

            local pages = obj:FindFirstChild("pages")
            if pages then
                pages.Position = UDim2.new(0, 180, 0, 46)
                pages.Size = UDim2.new(1, -194, 1, -92)
            end

            local info = obj:FindFirstChild("infoContainer")
            if info then
                info.Position = UDim2.new(0, 180, 1, -40)
                info.Size = UDim2.new(1, -194, 0, 30)
            end

            local scaler = obj:FindFirstChildOfClass("UIScale")
            if not scaler then
                scaler = Instance.new("UIScale")
                scaler.Parent = obj
            end
            scaler.Scale = scale

            -- Kavo's stock drag helper is mouse-only. Add touch dragging.
            local header = obj:FindFirstChild("MainHeader")
            if header and not header:GetAttribute("BeezyTouchDrag") then
                header:SetAttribute("BeezyTouchDrag", true)
                local dragging, touchInput, startTouch, startPosition = false, nil, nil, nil
                header.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        touchInput = input
                        startTouch = input.Position
                        startPosition = obj.Position
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and input == touchInput then
                        local delta = input.Position - startTouch
                        obj.Position = UDim2.new(
                            startPosition.X.Scale, startPosition.X.Offset + delta.X,
                            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
                        )
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input == touchInput then
                        dragging, touchInput = false, nil
                    end
                end)
            end
            break
        end
    end
end

task.defer(function()
    task.wait(0.5)
    FitKavoWindow()
    local camera = Workspace.CurrentCamera
    if camera then
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            task.defer(FitKavoWindow)
        end)
    end
end)

-- Keep the original control callbacks while mapping them to Kavo sections.
local function NewTab(icon, name)
    return Window:NewTab(icon .. "  " .. name)
end

local function Section(tab, name)
    return tab:NewSection(name)
end

local function Toggle(section, label, desc, default, order, callback)
    if default == true and callback then callback(true) end
    return section:NewToggle(label, desc or "", function(value)
        if callback then callback(value) end
    end)
end

local function Button(section, label, desc, order, callback)
    return section:NewButton(label, desc or "", function()
        if callback then task.spawn(callback) end
    end)
end

local function Slider(section, label, minimum, maximum, default, order, callback)
    return section:NewSlider(label, "Adjust " .. label:lower(), maximum, minimum, function(value)
        if callback then callback(value) end
    end)
end

local function Dropdown(section, label, options, default, order, callback)
    local current = default or options[1]
    section:NewDropdown(label, "Choose a destination", options, function(value)
        current = value
        if callback then callback(value) end
    end)
    return nil, function() return current end
end

-- ================================================================
-- BUILD KAVO TABS AND CONTROLS
-- ================================================================
local T_Main = NewTab("⌂", "HOME")
local T_Farm = NewTab("⚔", "FARM")
local T_Buy  = NewTab("＋", "UPGRADES")
local T_Move = NewTab("↗", "MOVEMENT")
local T_Misc = NewTab("⚙", "SETTINGS")

local sGen = Section(T_Main, "SESSION")
Toggle(sGen, "Anti-AFK", "Prevent idle timeout", false, 1, function(v)
    CFG.AntiAFK = v
end)

local sIsland = Section(T_Main, "ISLAND TRAVEL")
local _, getIsland = Dropdown(sIsland, "Island", Islands, CFG.Island, 1, function(v)
    CFG.Island = v
end)
Button(sIsland, "Teleport to Island", "Travel to the selected island", 2, function()
    local name = getIsland()
    local ok = TeleportToIsland(name)
    FireRemote("TeleportToIsland", name)
    FireRemote("BuyIsland", name)
    Toast(ok and ("Teleported to " .. name) or "Island not found", ok)
end)
Button(sIsland, "Unlock All Islands", "Visit every island in sequence", 3, function()
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        Toast("No character found", false)
        return
    end
    local origin = char.HumanoidRootPart.CFrame
    task.spawn(function()
        local done = 0
        for _, name in ipairs(Islands) do
            FireRemote("UnlockIsland", name)
            FireRemote("BuyIsland", name)
            FireRemote("TeleportToIsland", name)
            if TeleportToIsland(name) then done = done + 1 end
            task.wait(0.5)
        end
        local current = Player.Character
        if current and current:FindFirstChild("HumanoidRootPart") then
            current.HumanoidRootPart.CFrame = origin
        end
        Toast("Visited " .. done .. "/" .. #Islands .. " islands", done > 0)
    end)
    Toast("Unlocking all islands...", true)
end)

local sEl = Section(T_Main, "ELEMENT MASTERY")
sEl:NewLabel("Master every available element in sequence.")
Button(sEl, "Master All Elements", "Run through all " .. #Elements .. " elements", 2, function()
    Toast("Starting all-element mastery...", true)
    task.spawn(function()
        local completed = 0
        for _, elementName in ipairs(Elements) do
            FireRemote("MasterElement", elementName)
            FireRemote("ActivateElement", elementName)
            local pad = FindPart(elementName) or FindPart(elementName .. " Pad") or FindPart(elementName .. " Scroll")
            if pad then TouchPart(pad) end
            completed = completed + 1
            task.wait(0.3)
        end
        Toast("Processed " .. completed .. "/" .. #Elements .. " elements", completed == #Elements)
    end)
end)

local sFarm = Section(T_Farm, "FARMING")
Toggle(sFarm, "Auto Swing", "Swing katana for Ninjitsu", false, 1, function(v) CFG.Swing = v end)
Toggle(sFarm, "Auto Sell", "Sell Ninjitsu automatically", false, 2, function(v) CFG.Sell = v end)
Toggle(sFarm, "Auto Chi", "Collect blue chi crates", false, 3, function(v) CFG.AutoChi = v end)
Toggle(sFarm, "Farm Hoops", "Collect hoop rings automatically", false, 4, function(v) CFG.CollectHoops = v end)
Slider(sFarm, "Farm Rate", 1, 5, 3, 5, function(v) CFG.Interval = 0.35 - (v - 1) * 0.05 end)

local sKill = Section(T_Farm, "COMBAT")
Toggle(sKill, "Auto Kill", "Teleport to players and attack", false, 1, function(v) CFG.AutoKill = v end)
Toggle(sKill, "Auto Invisible", "Toggle character visibility", false, 2, function(v)
    CFG.Invisible = v
    local char = Player.Character
    if char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                part.Transparency = v and 1 or 0
            end
        end
    end
end)

local sBuy = Section(T_Buy, "AUTOMATIC UPGRADES")
Toggle(sBuy, "Auto Buy Ranks", "Buy ranks automatically", false, 1, function(v) CFG.BuyRanks = v end)
Toggle(sBuy, "Auto Buy Swords", "Buy swords automatically", false, 2, function(v) CFG.BuySwords = v end)
Toggle(sBuy, "Auto Buy Belts", "Buy belts automatically", false, 3, function(v) CFG.BuyBelts = v end)
Toggle(sBuy, "Auto Buy Skills", "Buy skills automatically", false, 4, function(v) CFG.BuySkills = v end)
Toggle(sBuy, "Auto Buy Shurikens", "Buy shurikens automatically", false, 5, function(v) CFG.BuyShurikens = v end)

local sBuyIsland = Section(T_Buy, "ISLAND TARGET")
local _, getBuyIsland = Dropdown(sBuyIsland, "Island", Islands, CFG.Island, 1, function(v)
    CFG.Island = v
end)
Button(sBuyIsland, "Force Buy on Island", "Attempt all upgrade purchases", 2, function()
    local name = getBuyIsland()
    FireRemote("BuySword", name)
    FireRemote("BuyBelt", name)
    FireRemote("BuySkill", name)
    FireRemote("BuyShuriken", name)
    FireRemote("BuyRank")
    TeleportToIsland(name)
    Toast("Buying on " .. name, true)
end)

local sSpeed = Section(T_Move, "MOVEMENT TUNING")
Slider(sSpeed, "Walk Speed", 16, 500, 16, 1, function(v)
    CFG.WalkSpeed = v
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then char.Humanoid.WalkSpeed = v end
end)
Slider(sSpeed, "Jump Power", 50, 500, 50, 2, function(v)
    CFG.JumpPower = v
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then char.Humanoid.JumpPower = v end
end)
Slider(sSpeed, "Fly Speed", 20, 400, 80, 3, function(v) CFG.FlySpeed = v end)

local sFly = Section(T_Move, "FLIGHT")
Toggle(sFly, "Enable Fly", "Keyboard or touch controls", false, 1, function(v)
    CFG.Fly = v
    if not v then
        local char = Player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
        end
    end
end)

local sNoclip = Section(T_Move, "NOCLIP")
Toggle(sNoclip, "Enable Noclip", "Walk through walls", false, 1, function(v) CFG.Noclip = v end)

local sTp = Section(T_Move, "TELEPORT")
Button(sTp, "Teleport to Spawn", "Return to map origin", 1, function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(0, 10, 0)
        Toast("Teleported to Spawn", true)
    end
end)

local sPlayers = Section(T_Misc, "PLAYERS")
Toggle(sPlayers, "ESP", "Highlight players through walls", false, 1, function(v) CFG.ESP = v end)

local sUtil = Section(T_Misc, "QUICK ACTIONS")
Button(sUtil, "Copy Player ID", "Copy your Roblox UserId", 1, function()
    if setclipboard then
        setclipboard(tostring(Player.UserId))
        Toast("Copied ID: " .. Player.UserId, true)
    else
        Toast("Clipboard unavailable", false)
    end
end)
Button(sUtil, "Server Hop", "Join a fresh server", 2, function()
    Toast("Server hopping...", true)
    task.delay(0.5, function() TeleportService:Teleport(game.PlaceId) end)
end)
Button(sUtil, "Rejoin", "Rejoin current server", 3, function()
    Toast("Rejoining...", true)
    task.delay(0.5, function() TeleportService:Teleport(game.PlaceId) end)
end)

local sInfo = Section(T_Misc, "INFO")
sInfo:NewLabel("Player: " .. Player.Name .. "  |  UserId: " .. Player.UserId)
sInfo:NewLabel("Realistic Beezy v5  |  Kavo UI  |  Ninja Legends")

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

print("[Realistic Beezy v5 - Kavo UI] Loaded")
