--[[
    ╔══════════════════════════════════════════╗
    ║       Realistic Scripts                  ║
    ║       Ninja Legends Hub                  ║
    ║  Auto Swing · Auto Sell · Chi Farm       ║
    ║  Coins Farm · Hoops Farm · Auto Evolve   ║
    ║  Boss Farm · Unlock All · Inf Jump       ║
    ╚══════════════════════════════════════════╝
    inspired by proxima hub
    UI rebuilt from scratch — Realistic Scripts
]]

-- ════════════════════════════════════════════
--  SERVICES
-- ════════════════════════════════════════════
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace      = game:GetService("Workspace")
local Lighting       = game:GetService("Lighting")

local Player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = Player:WaitForChild("PlayerGui")
local Mouse = Player:GetMouse()
local Camera = Workspace.CurrentCamera

local function GetChar()   return Player.Character end
local function GetHRP()    local c = GetChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function GetHum()    local c = GetChar() return c and c:FindFirstChildOfClass("Humanoid") end

-- ════════════════════════════════════════════
--  STATE
-- ════════════════════════════════════════════
local setNoclip -- forward declaration for UI callbacks

local S = {
    -- Farm
    AutoSwing         = false,
    AutoSell          = false,
    AutoFarm          = false,
    AutoFarmBoss      = false,
    AutoHoopsFarm     = false,
    -- Chi
    AutoChiFarm       = false,
    AutoChiFarmFast   = false,
    AutoChiTeleport   = false,
    -- Coins
    AutoCoinsFarm     = false,
    AutoCoinsFast     = false,
    -- Ranks / Swords / Belts
    AutoBuyRank       = false,
    AutoBuyAllSwords  = false,
    AutoBuyAllBelts   = false,
    -- Chests
    CollectAllChests  = false,
    -- Pets
    AutoEvolvePets    = false,
    -- Movement
    InfJump           = false,
    SpeedHack         = false,
    Noclip            = false,
    -- Visual
    FullBright        = false,
    ESPPlayers        = false,
    ESPEnemies        = false,
    -- Unlock
    UnlockAllIslands  = false,
    UnlockAllShurikens= false,
    -- Misc
    AntiAFK           = false,
    -- Values
    SwingSpeed        = 0.05,
    WalkSpeed         = 60,
}

-- ════════════════════════════════════════════
--  HELPERS
-- ════════════════════════════════════════════
local function tw(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props):Play()
end

local function corner(p, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 7); c.Parent = p; return c
end

local function stroke(p, col, th)
    local s = Instance.new("UIStroke"); s.Color = col or Color3.fromRGB(55,55,80)
    s.Thickness = th or 1; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p; return s
end

local function fireRemote(path, ...)
    pcall(function()
        local obj = ReplicatedStorage
        for _, part in ipairs(path) do obj = obj:FindFirstChild(part, true) if not obj then return end end
        if obj and obj.FireServer then obj:FireServer(...) end
    end)
end

-- ════════════════════════════════════════════
--  GUI BOOTSTRAP
-- ════════════════════════════════════════════
local SG = Instance.new("ScreenGui")
SG.Name              = "RealisticScripts"
SG.ResetOnSpawn      = false
SG.ZIndexBehavior    = Enum.ZIndexBehavior.Sibling
SG.DisplayOrder      = 999
-- Parent the ScreenGui safely. Some Android executors expose gethui()
-- but reject parenting to it; always fall back to the player's PlayerGui.
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(SG)
    end
end)

local guiParent
pcall(function()
    if type(gethui) == "function" then
        guiParent = gethui()
    end
end)

local parented = false
if guiParent then
    parented = pcall(function()
        SG.Parent = guiParent
    end)
end

if not parented then
    local playerGui = Player:WaitForChild("PlayerGui")
    local ok = pcall(function()
        SG.Parent = playerGui
    end)
    if not ok then
        error("Unable to parent the UI to PlayerGui. Run this as a client script in your executor.")
    end
end

-- ── PALETTE ──────────────────────────────────
local P = {
    BG        = Color3.fromRGB(11, 11, 17),
    Surface   = Color3.fromRGB(18, 18, 27),
    Surface2  = Color3.fromRGB(24, 24, 36),
    Surface3  = Color3.fromRGB(30, 30, 46),
    Accent    = Color3.fromRGB(108, 73, 255),
    AccentHov = Color3.fromRGB(135, 100, 255),
    AccentDim = Color3.fromRGB(55, 38, 130),
    AccentGlow= Color3.fromRGB(80, 50, 200),
    Text      = Color3.fromRGB(228, 228, 240),
    TextDim   = Color3.fromRGB(130, 130, 155),
    Green     = Color3.fromRGB(68, 215, 115),
    Red       = Color3.fromRGB(255, 68, 68),
    Border    = Color3.fromRGB(44, 44, 68),
    TabLine   = Color3.fromRGB(38, 38, 58),
}

-- ════════════════════════════════════════════
--  WINDOW
-- ════════════════════════════════════════════
local WIN = Instance.new("Frame")
WIN.Name              = "Window"
local BASE_W, BASE_H = 560, 440
local function getWindowSize()
    local vp = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(800,600)
    local w = math.floor(math.clamp(vp.X - 24, 300, BASE_W))
    local h = math.floor(math.clamp(vp.Y - 48, 320, BASE_H))
    return w, h
end
local initialW, initialH = getWindowSize()
WIN.Size              = UDim2.fromOffset(initialW, initialH)
WIN.Position          = UDim2.new(0.5, -initialW/2, 0.5, -initialH/2)
WIN.BackgroundColor3  = P.BG
WIN.BorderSizePixel   = 0
WIN.ClipsDescendants  = true
WIN.Active = true
WIN.Parent            = SG
corner(WIN, 12)
stroke(WIN, P.Border, 1.5)

-- glow behind window
local Glow = Instance.new("ImageLabel")
Glow.AnchorPoint         = Vector2.new(0.5, 0.5)
Glow.BackgroundTransparency = 1
Glow.Position            = UDim2.new(0.5, 0, 0.5, 10)
Glow.Size                = UDim2.new(1, 60, 1, 60)
Glow.ZIndex              = -1
Glow.Image               = "rbxassetid://6014261993"
Glow.ImageColor3         = P.AccentGlow
Glow.ImageTransparency   = 0.78
Glow.ScaleType           = Enum.ScaleType.Slice
Glow.SliceCenter         = Rect.new(49,49,450,450)
Glow.Parent              = WIN

-- ── TOPBAR ───────────────────────────────────
local Top = Instance.new("Frame")
Top.Size             = UDim2.new(1, 0, 0, 42)
Top.Active = true
Top.BackgroundColor3 = P.Surface
Top.BorderSizePixel  = 0
Top.ZIndex           = 2
Top.Parent           = WIN
corner(Top, 12)

-- bottom-corners fix
local TopFix = Instance.new("Frame")
TopFix.Size            = UDim2.new(1, 0, 0.5, 0)
TopFix.Position        = UDim2.new(0, 0, 0.5, 0)
TopFix.BackgroundColor3= P.Surface
TopFix.BorderSizePixel = 0
TopFix.ZIndex          = 2
TopFix.Parent          = Top

-- Logo mark — animated toggle-style icon
local LogoBG = Instance.new("Frame")
LogoBG.Size            = UDim2.new(0, 28, 0, 16)
LogoBG.Position        = UDim2.new(0, 12, 0.5, -8)
LogoBG.BackgroundColor3= P.Accent
LogoBG.BorderSizePixel = 0
LogoBG.ZIndex          = 3
LogoBG.Parent          = Top
corner(LogoBG, 50)

local LogoDot = Instance.new("Frame")
LogoDot.Size            = UDim2.new(0, 10, 0, 10)
LogoDot.Position        = UDim2.new(0, 3, 0.5, -5)
LogoDot.BackgroundColor3= Color3.new(1,1,1)
LogoDot.BorderSizePixel = 0
LogoDot.ZIndex          = 4
LogoDot.Parent          = LogoBG
corner(LogoDot, 50)

-- animate logo dot
task.spawn(function()
    while SG.Parent do
        tw(LogoDot, {Position = UDim2.new(0, 15, 0.5, -5)}, 0.5, Enum.EasingStyle.Quad)
        task.wait(0.6)
        tw(LogoDot, {Position = UDim2.new(0, 3, 0.5, -5)}, 0.5, Enum.EasingStyle.Quad)
        task.wait(0.6)
    end
end)

local TitleTxt = Instance.new("TextLabel")
TitleTxt.Text            = "Realistic Scripts"
TitleTxt.TextSize        = 15
TitleTxt.Font            = Enum.Font.GothamBold
TitleTxt.TextColor3      = P.Text
TitleTxt.BackgroundTransparency = 1
TitleTxt.Position        = UDim2.new(0, 50, 0, 4)
TitleTxt.Size            = UDim2.new(0, 180, 0, 18)
TitleTxt.TextXAlignment  = Enum.TextXAlignment.Left
TitleTxt.ZIndex          = 3
TitleTxt.Parent          = Top

local SubTxt = Instance.new("TextLabel")
SubTxt.Text              = "Ninja Legends"
SubTxt.TextSize          = 10
SubTxt.Font              = Enum.Font.Gotham
SubTxt.TextColor3        = P.Accent
SubTxt.BackgroundTransparency = 1
SubTxt.Position          = UDim2.new(0, 50, 0, 23)
SubTxt.Size              = UDim2.new(0, 180, 0, 14)
SubTxt.TextXAlignment    = Enum.TextXAlignment.Left
SubTxt.ZIndex            = 3
SubTxt.Parent            = Top

-- window buttons
local function WinBtn(col, text, xOff)
    local b = Instance.new("TextButton")
    b.Size               = UDim2.new(0, 32, 0, 28)
    b.Position           = UDim2.new(1, xOff-3, 0.5, -14)
    b.BackgroundColor3   = col
    b.Text               = text
    b.TextSize           = 10
    b.Font               = Enum.Font.GothamBold
    b.TextColor3         = Color3.new(1,1,1)
    b.BorderSizePixel    = 0
    b.ZIndex             = 3
    b.Parent             = Top
    corner(b, 5)
    b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0.3}, 0.1) end)
    b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
    return b
end

local CloseBtn = WinBtn(P.Red,  "✕", -32)
local MinBtn   = WinBtn(Color3.fromRGB(220, 160, 20), "–", -62)

-- ── DRAG (mouse + touchscreen) ─────────────────
local minimized = false
do
    local dragInput, dragStart, startPos
    Top.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragInput = input
            dragStart = input.Position
            startPos = WIN.AbsolutePosition
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragInput then return end
        local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
        local isTouch = dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput
        if isMouse or isTouch then
            local delta = input.Position - dragStart
            local vp = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(800,600)
            local abs = WIN.AbsoluteSize
            local x = math.clamp(startPos.X + delta.X, 0, math.max(0, vp.X-abs.X))
            local y = math.clamp(startPos.Y + delta.Y, 0, math.max(0, vp.Y-abs.Y))
            WIN.Position = UDim2.fromOffset(x,y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then dragInput=nil end
    end)
end

local function refreshWindowSize()
    if minimized then return end
    local w,h = getWindowSize()
    WIN.Size = UDim2.fromOffset(w,h)
    WIN.Position = UDim2.new(0.5,-w/2,0.5,-h/2)
end
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshWindowSize)
end

MinBtn.Activated:Connect(function()
    minimized = not minimized
    local w,h = getWindowSize()
    tw(WIN, {Size = minimized and UDim2.fromOffset(w,42) or UDim2.fromOffset(w,h)}, 0.22, Enum.EasingStyle.Quad)
end)
CloseBtn.Activated:Connect(function()
    tw(WIN, {Size = UDim2.new(0,0,0,0)}, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(0.3, function() SG:Destroy() end)
end)

-- ── DIVIDER ──────────────────────────────────
local Div1 = Instance.new("Frame")
Div1.Size            = UDim2.new(1,0,0,1)
Div1.Position        = UDim2.new(0,0,0,42)
Div1.BackgroundColor3= P.Border
Div1.BorderSizePixel = 0
Div1.Parent          = WIN

-- ════════════════════════════════════════════
--  TAB RAIL (horizontal top-of-content)
-- ════════════════════════════════════════════
local TabRail = Instance.new("ScrollingFrame")
TabRail.ScrollingDirection = Enum.ScrollingDirection.X
TabRail.ScrollBarThickness = 2
TabRail.ScrollBarImageColor3 = P.Accent
TabRail.AutomaticCanvasSize = Enum.AutomaticSize.X
TabRail.CanvasSize = UDim2.new(0,0,0,0)
TabRail.Size            = UDim2.new(1,0,0,36)
TabRail.Position        = UDim2.new(0,0,0,43)
TabRail.BackgroundColor3= P.Surface
TabRail.BorderSizePixel = 0
TabRail.Parent          = WIN

local TabList = Instance.new("UIListLayout")
TabList.FillDirection   = Enum.FillDirection.Horizontal
TabList.SortOrder       = Enum.SortOrder.LayoutOrder
TabList.VerticalAlignment= Enum.VerticalAlignment.Center
TabList.Padding         = UDim.new(0, 2)
TabList.Parent          = TabRail

local TabPad = Instance.new("UIPadding")
TabPad.PaddingLeft  = UDim.new(0, 8)
TabPad.PaddingTop   = UDim.new(0, 6)
TabPad.PaddingBottom= UDim.new(0, 6)
TabPad.Parent       = TabRail

local Div2 = Instance.new("Frame")
Div2.Size            = UDim2.new(1,0,0,1)
Div2.Position        = UDim2.new(0,0,0,79)
Div2.BackgroundColor3= P.Border
Div2.BorderSizePixel = 0
Div2.Parent          = WIN

-- ── CONTENT AREA ─────────────────────────────
local Content = Instance.new("Frame")
Content.Size            = UDim2.new(1,0,1,-80)
Content.Position        = UDim2.new(0,0,0,80)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.Parent          = WIN

-- ════════════════════════════════════════════
--  COMPONENT BUILDERS
-- ════════════════════════════════════════════

-- Section label
local function Sec(parent, text, order)
    local f = Instance.new("Frame")
    f.Size               = UDim2.new(1,0,0,22)
    f.BackgroundTransparency = 1
    f.LayoutOrder        = order
    f.Parent             = parent

    local l = Instance.new("TextLabel")
    l.Text               = text
    l.TextSize           = 10
    l.Font               = Enum.Font.GothamBold
    l.TextColor3         = P.Accent
    l.BackgroundTransparency = 1
    l.Size               = UDim2.new(1,-8,1,0)
    l.Position           = UDim2.new(0,8,0,0)
    l.TextXAlignment     = Enum.TextXAlignment.Left
    l.Parent             = f

    local line = Instance.new("Frame")
    line.Size            = UDim2.new(1,-8,0,1)
    line.Position        = UDim2.new(0,8,1,-1)
    line.BackgroundColor3= P.TabLine
    line.BorderSizePixel = 0
    line.Parent          = f
end

-- Toggle row with animated pill
local function Toggle(parent, name, tip, order, cb)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,0,0,46)
    row.BackgroundColor3 = P.Surface
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.Parent           = parent
    corner(row, 7)
    stroke(row, P.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0,13); pad.PaddingRight = UDim.new(0,13); pad.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text             = name
    lbl.TextSize         = 13
    lbl.Font             = Enum.Font.GothamMedium
    lbl.TextColor3       = P.Text
    lbl.BackgroundTransparency = 1
    lbl.Size             = UDim2.new(1,-58,0,22)
    lbl.Position         = UDim2.new(0,0,0,6)
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Parent           = row

    if tip then
        local d = Instance.new("TextLabel")
        d.Text             = tip
        d.TextSize         = 10
        d.Font             = Enum.Font.Gotham
        d.TextColor3       = P.TextDim
        d.BackgroundTransparency = 1
        d.Size             = UDim2.new(1,-58,0,14)
        d.Position         = UDim2.new(0,0,0,26)
        d.TextXAlignment   = Enum.TextXAlignment.Left
        d.Parent           = row
    end

    -- pill
    local pill = Instance.new("Frame")
    pill.Size            = UDim2.new(0,42,0,22)
    pill.Position        = UDim2.new(1,-42,0.5,-11)
    pill.BackgroundColor3= P.Surface3
    pill.BorderSizePixel = 0
    pill.Parent          = row
    corner(pill, 50)
    stroke(pill, P.Border, 1)

    local dot = Instance.new("Frame")
    dot.Size             = UDim2.new(0,16,0,16)
    dot.Position         = UDim2.new(0,3,0.5,-8)
    dot.BackgroundColor3 = P.TextDim
    dot.BorderSizePixel  = 0
    dot.Parent           = pill
    corner(dot, 50)

    -- status badge
    local badge = Instance.new("TextLabel")
    badge.Text           = "OFF"
    badge.TextSize       = 8
    badge.Font           = Enum.Font.GothamBold
    badge.TextColor3     = P.TextDim
    badge.BackgroundTransparency = 1
    badge.Size           = UDim2.new(0,30,0,12)
    badge.Position       = UDim2.new(1,-78,0.5,-6)
    badge.TextXAlignment = Enum.TextXAlignment.Right
    badge.Parent         = row

    local on = false
    local function set(val)
        on = val
        if on then
            tw(pill, {BackgroundColor3 = P.Accent}, 0.2)
            tw(dot,  {Position = UDim2.new(0,23,0.5,-8), BackgroundColor3 = Color3.new(1,1,1)}, 0.2)
            badge.Text      = "ON"
            badge.TextColor3= P.Green
        else
            tw(pill, {BackgroundColor3 = P.Surface3}, 0.2)
            tw(dot,  {Position = UDim2.new(0,3,0.5,-8),  BackgroundColor3 = P.TextDim}, 0.2)
            badge.Text      = "OFF"
            badge.TextColor3= P.TextDim
        end
        if cb then pcall(cb, on) end
    end

    local hbtn = Instance.new("TextButton")
    hbtn.Size            = UDim2.new(1,0,1,0)
    hbtn.BackgroundTransparency = 1
    hbtn.Text            = ""
    hbtn.Parent          = row

    hbtn.MouseEnter:Connect(function() tw(row, {BackgroundColor3 = P.Surface2}, 0.1) end)
    hbtn.MouseLeave:Connect(function() tw(row, {BackgroundColor3 = P.Surface}, 0.1) end)
    hbtn.Activated:Connect(function() set(not on) end)

    return set
end

-- Action button
local function Btn(parent, name, tip, order, cb)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,0,0,42)
    row.BackgroundColor3 = P.Surface
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.Parent           = parent
    corner(row, 7)
    stroke(row, P.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0,13); pad.PaddingRight = UDim.new(0,13); pad.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text             = name
    lbl.TextSize         = 13
    lbl.Font             = Enum.Font.GothamMedium
    lbl.TextColor3       = P.Text
    lbl.BackgroundTransparency = 1
    lbl.Size             = UDim2.new(1,-90,1,0)
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Parent           = row

    local execB = Instance.new("TextButton")
    execB.Text           = "Execute"
    execB.TextSize       = 11
    execB.Font           = Enum.Font.GothamBold
    execB.TextColor3     = Color3.new(1,1,1)
    execB.BackgroundColor3 = P.Accent
    execB.Size           = UDim2.new(0,76,0,26)
    execB.Position       = UDim2.new(1,-76,0.5,-13)
    execB.BorderSizePixel= 0
    execB.Parent         = row
    corner(execB, 6)

    execB.MouseEnter:Connect(function() tw(execB, {BackgroundColor3 = P.AccentHov}, 0.12) end)
    execB.MouseLeave:Connect(function() tw(execB, {BackgroundColor3 = P.Accent}, 0.12) end)
    execB.Activated:Connect(function()
        tw(execB, {BackgroundColor3 = P.AccentDim}, 0.08)
        task.delay(0.09, function() tw(execB, {BackgroundColor3 = P.Accent}, 0.1) end)
        if cb then pcall(cb) end
    end)

    row.MouseEnter:Connect(function() tw(row, {BackgroundColor3 = P.Surface2}, 0.1) end)
    row.MouseLeave:Connect(function() tw(row, {BackgroundColor3 = P.Surface}, 0.1) end)
end

-- Slider
local function Slider(parent, name, min, max, def, order, cb)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,0,0,56)
    row.BackgroundColor3 = P.Surface
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.Parent           = parent
    corner(row, 7)
    stroke(row, P.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft=UDim.new(0,13); pad.PaddingRight=UDim.new(0,13)
    pad.PaddingTop=UDim.new(0,8); pad.PaddingBottom=UDim.new(0,8); pad.Parent=row

    local lbl = Instance.new("TextLabel")
    lbl.Text             = name
    lbl.TextSize         = 12
    lbl.Font             = Enum.Font.GothamMedium
    lbl.TextColor3       = P.Text
    lbl.BackgroundTransparency = 1
    lbl.Size             = UDim2.new(0.65,0,0,18)
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Parent           = row

    local valL = Instance.new("TextLabel")
    valL.Text            = tostring(def)
    valL.TextSize        = 12
    valL.Font            = Enum.Font.GothamBold
    valL.TextColor3      = P.Accent
    valL.BackgroundTransparency = 1
    valL.Size            = UDim2.new(0.35,0,0,18)
    valL.TextXAlignment  = Enum.TextXAlignment.Right
    valL.Parent          = row

    local track = Instance.new("Frame")
    track.Size           = UDim2.new(1,0,0,5)
    track.Position       = UDim2.new(0,0,0,30)
    track.BackgroundColor3= P.Surface3
    track.BorderSizePixel= 0
    track.Parent         = row
    corner(track, 50)

    local pct0 = (def-min)/(max-min)
    local fill = Instance.new("Frame")
    fill.Size            = UDim2.new(pct0,0,1,0)
    fill.BackgroundColor3= P.Accent
    fill.BorderSizePixel = 0
    fill.Parent          = track
    corner(fill, 50)

    local handle = Instance.new("Frame")
    handle.Size          = UDim2.new(0,13,0,13)
    handle.Position      = UDim2.new(pct0,-6.5,0.5,-6.5)
    handle.BackgroundColor3 = Color3.new(1,1,1)
    handle.BorderSizePixel= 0
    handle.Parent        = track
    corner(handle, 50)

    local ds = false
    local function upd(x)
        local t = math.clamp((x - track.AbsolutePosition.X)/track.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + t*(max-min))
        fill.Size         = UDim2.new(t,0,1,0)
        handle.Position   = UDim2.new(t,-6.5,0.5,-6.5)
        valL.Text         = tostring(v)
        if cb then pcall(cb, v) end
    end
    local dragInput
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            ds=true; dragInput=i; upd(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if not ds then return end
        if (dragInput and dragInput.UserInputType == Enum.UserInputType.Touch and i == dragInput)
            or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then upd(i.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if dragInput and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1) then ds=false; dragInput=nil end
    end)
end

-- Dropdown
local function Dropdown(parent, name, opts, order, cb)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,0,0,46)
    row.BackgroundColor3 = P.Surface
    row.BorderSizePixel  = 0
    row.LayoutOrder      = order
    row.ClipsDescendants = false
    row.Parent           = parent
    corner(row, 7)
    stroke(row, P.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft=UDim.new(0,13); pad.PaddingRight=UDim.new(0,13); pad.Parent=row

    local lbl = Instance.new("TextLabel")
    lbl.Text             = name
    lbl.TextSize         = 12
    lbl.Font             = Enum.Font.GothamMedium
    lbl.TextColor3       = P.Text
    lbl.BackgroundTransparency = 1
    lbl.Size             = UDim2.new(0.48,0,1,0)
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Parent           = row

    local selB = Instance.new("TextButton")
    selB.Text            = tostring(opts[1] or "Select").."  ▾"
    selB.TextSize        = 11
    selB.Font            = Enum.Font.GothamMedium
    selB.TextColor3      = P.Text
    selB.BackgroundColor3= P.Surface3
    selB.Size            = UDim2.new(0.48,0,0,26)
    selB.Position        = UDim2.new(0.5,2,0.5,-13)
    selB.BorderSizePixel = 0
    selB.Parent          = row
    corner(selB, 6)
    stroke(selB, P.Border, 1)

    local open = false
    local drop = Instance.new("Frame")
    drop.Size            = UDim2.new(0.48,0,0,#opts*26+4)
    drop.Position        = UDim2.new(0.5,2,1,2)
    drop.BackgroundColor3= P.Surface2
    drop.BorderSizePixel = 0
    drop.Visible         = false
    drop.ZIndex          = 20
    drop.Parent          = row
    corner(drop, 7)
    stroke(drop, P.Border, 1)

    local dl = Instance.new("UIListLayout"); dl.Parent=drop
    local dp = Instance.new("UIPadding"); dp.PaddingTop=UDim.new(0,2); dp.Parent=drop

    for _,opt in ipairs(opts) do
        local ob = Instance.new("TextButton")
        ob.Text            = opt
        ob.TextSize        = 11
        ob.Font            = Enum.Font.GothamMedium
        ob.TextColor3      = P.TextDim
        ob.BackgroundTransparency = 1
        ob.Size            = UDim2.new(1,0,0,26)
        ob.ZIndex          = 21
        ob.Parent          = drop
        ob.MouseEnter:Connect(function() ob.TextColor3=P.Text end)
        ob.MouseLeave:Connect(function() ob.TextColor3=P.TextDim end)
        ob.Activated:Connect(function()
            selB.Text = opt.."  ▾"
            drop.Visible=false; open=false
            if cb then pcall(cb, opt) end
        end)
    end
    selB.Activated:Connect(function()
        open=not open; drop.Visible=open
    end)
end

-- ════════════════════════════════════════════
--  TAB SYSTEM
-- ════════════════════════════════════════════
local tabs    = {}
local curTab  = nil

local function MakePage(id)
    local sf = Instance.new("ScrollingFrame")
    sf.Name              = id
    sf.Size              = UDim2.new(1,0,1,0)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel   = 0
    sf.ScrollBarThickness= UserInputService.TouchEnabled and 5 or 3
    sf.ScrollBarImageColor3 = P.Accent
    sf.CanvasSize        = UDim2.new(0,0,0,0)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.Visible           = false
    sf.Parent            = Content

    local ll = Instance.new("UIListLayout")
    ll.SortOrder         = Enum.SortOrder.LayoutOrder
    ll.Padding           = UDim.new(0,5)
    ll.Parent            = sf

    local pp = Instance.new("UIPadding")
    pp.PaddingTop=UDim.new(0,10); pp.PaddingLeft=UDim.new(0,10)
    pp.PaddingRight=UDim.new(0,10); pp.PaddingBottom=UDim.new(0,10)
    pp.Parent = sf
    return sf
end

local function AddTab(id, label, icon, order)
    local btn = Instance.new("TextButton")
    btn.Name             = id
    btn.AutomaticSize    = Enum.AutomaticSize.X
    btn.Size             = UDim2.new(0,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text             = icon.." "..label
    btn.TextSize         = 12
    btn.Font             = Enum.Font.GothamMedium
    btn.TextColor3       = P.TextDim
    btn.LayoutOrder      = order
    btn.Parent           = TabRail

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft=UDim.new(0,10); pad.PaddingRight=UDim.new(0,10); pad.Parent=btn

    local underline = Instance.new("Frame")
    underline.Size       = UDim2.new(1,0,0,2)
    underline.Position   = UDim2.new(0,0,1,-2)
    underline.BackgroundColor3 = P.Accent
    underline.BorderSizePixel  = 0
    underline.Visible    = false
    underline.Parent     = btn

    local page = MakePage(id)
    tabs[id]   = {btn=btn, underline=underline, page=page}

    btn.Activated:Connect(function()
        if curTab == id then return end
        if curTab and tabs[curTab] then
            tw(tabs[curTab].btn, {TextColor3=P.TextDim}, 0.15)
            tabs[curTab].underline.Visible = false
            tabs[curTab].page.Visible = false
        end
        curTab = id
        tw(btn, {TextColor3=P.Text}, 0.15)
        underline.Visible = true
        page.Visible = true
    end)
end

AddTab("Farm",    "Farm",    "⚔",  1)
AddTab("Chi",     "Chi",     "✦",  2)
AddTab("Coins",   "Coins",   "🪙", 3)
AddTab("Rank",    "Rank",    "🏅", 4)
AddTab("Pets",    "Pets",    "🐾", 5)
AddTab("Player",  "Player",  "🏃", 6)
AddTab("Visual",  "Visual",  "👁",  7)
AddTab("Misc",    "Misc",    "⚙",  8)

-- activate first
local firstId = "Farm"
tabs[firstId].btn.TextColor3 = P.Text
tabs[firstId].underline.Visible = true
tabs[firstId].page.Visible = true
curTab = firstId

-- ════════════════════════════════════════════
--  ⚔ FARM TAB
-- ════════════════════════════════════════════
local FP = tabs["Farm"].page

Sec(FP, "SWORD FARMING", 1)

Toggle(FP, "Auto Swing", "Automatically swings your katana continuously", 2, function(v)
    S.AutoSwing = v
end)

Toggle(FP, "Auto Sell", "Sells coins/resources automatically after farming", 3, function(v)
    S.AutoSell = v
end)

Toggle(FP, "Auto Farm", "Teleports to nearest enemy and farms automatically", 4, function(v)
    S.AutoFarm = v
end)

Sec(FP, "BOSS FARMING", 5)

Toggle(FP, "Auto Farm Boss", "Targets bosses: Eternal, Ancient Magma & more", 6, function(v)
    S.AutoFarmBoss = v
end)

Btn(FP, "Farm Eternal Boss", "Teleport and farm Eternal Boss", 7, function()
    local hrp = GetHRP()
    if hrp then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name:lower():find("eternal") and obj:IsA("Model") then
                local r = obj:FindFirstChild("HumanoidRootPart")
                if r then hrp.CFrame = CFrame.new(r.Position + Vector3.new(0,0,4)) end
            end
        end
    end
end)

Btn(FP, "Farm Ancient Magma Boss", "Teleport and farm Ancient Magma Boss", 8, function()
    local hrp = GetHRP()
    if hrp then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name:lower():find("magma") and obj:IsA("Model") then
                local r = obj:FindFirstChild("HumanoidRootPart")
                if r then hrp.CFrame = CFrame.new(r.Position + Vector3.new(0,0,4)) end
            end
        end
    end
end)

Sec(FP, "HOOPS FARM", 9)

Toggle(FP, "Auto Hoops Farm", "Farms resource hoops around the map", 10, function(v)
    S.AutoHoopsFarm = v
end)

Slider(FP, "Swing Speed (delay sec × 100)", 1, 20, 5, 11, function(v)
    S.SwingSpeed = v / 100
end)

-- ════════════════════════════════════════════
--  ✦ CHI TAB
-- ════════════════════════════════════════════
local CP = tabs["Chi"].page

Sec(CP, "CHI FARMING", 1)

Toggle(CP, "Chi Teleport Farm (Slow)", "Teleports between Chi orbs one by one", 2, function(v)
    S.AutoChiTeleport = v
end)

Toggle(CP, "Coin & Chi Farm (Fast)", "Fast loop farms both coins and chi simultaneously", 3, function(v)
    S.AutoChiFarmFast = v
end)

Toggle(CP, "Auto Collect Chi Orbs", "Runs to every chi orb on the map", 4, function(v)
    S.AutoChiFarm = v
end)

Btn(CP, "Collect All Chi Now", "One-shot collect every chi orb in Workspace", 5, function()
    local hrp = GetHRP()
    if not hrp then return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if (v.Name == "Chi" or v.Name == "ChiOrb" or v.Name:lower():find("chi"))
            and v:IsA("BasePart") then
            hrp.CFrame = CFrame.new(v.Position)
            task.wait(0.03)
        end
    end
end)

Sec(CP, "CHI SETTINGS", 6)

Dropdown(CP, "Chi Type", {
    "Shadow", "Lightning", "Ice", "Lava",
    "Gold", "Crystal", "Thunder", "Wind",
    "Dragon", "Galaxy", "Sakura"
}, 7, function(v)
    S.SelectedChi = v
end)

-- ════════════════════════════════════════════
--  🪙 COINS TAB
-- ════════════════════════════════════════════
local CoP = tabs["Coins"].page

Sec(CoP, "COIN FARMING", 1)

Toggle(CoP, "Auto Coins Farm", "Collects all coins on the map automatically", 2, function(v)
    S.AutoCoinsFarm = v
end)

Toggle(CoP, "Coins Farm Fast Mode", "High-speed coin loop with minimal wait", 3, function(v)
    S.AutoCoinsFast = v
end)

Btn(CoP, "Collect All Coins Now", "Instantly sweep every coin in Workspace", 4, function()
    local hrp = GetHRP()
    if not hrp then return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if (v.Name == "Coin" or v.Name == "Coins" or v.Name == "CoinPart")
            and v:IsA("BasePart") then
            hrp.CFrame = CFrame.new(v.Position)
            task.wait(0.02)
        end
    end
end)

Sec(CoP, "CHESTS", 5)

Toggle(CoP, "Collect All Chests (Auto)", "Continuously collects all chest rewards", 6, function(v)
    S.CollectAllChests = v
end)

Btn(CoP, "Collect All Chests Now", "One-shot open every chest in the world", 7, function()
    local hrp = GetHRP()
    if not hrp then return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v.Name:lower():find("chest") and v:IsA("BasePart") then
            hrp.CFrame = CFrame.new(v.Position)
            task.wait(0.04)
            fireRemote({"Events","ChestCollect"})
        end
    end
end)

-- ════════════════════════════════════════════
--  🏅 RANK TAB
-- ════════════════════════════════════════════
local RP = tabs["Rank"].page

Sec(RP, "RANK UP", 1)

Toggle(RP, "Auto Buy All Ranks", "Purchases every rank automatically as coins allow", 2, function(v)
    S.AutoBuyRank = v
end)

Btn(RP, "Buy Next Rank Now", "Fire rank purchase remote once", 3, function()
    fireRemote({"Events","BuyRank"})
end)

Btn(RP, "Spam Buy Rank (×200)", "Fire buy rank 200 times quickly", 4, function()
    task.spawn(function()
        for _ = 1, 200 do
            fireRemote({"Events","BuyRank"})
            task.wait(0.05)
        end
    end)
end)

Sec(RP, "SWORDS & BELTS", 5)

Toggle(RP, "Auto Buy All Swords", "Automatically purchases every sword upgrade", 6, function(v)
    S.AutoBuyAllSwords = v
end)

Toggle(RP, "Auto Buy All Belts", "Automatically upgrades your belt tier", 7, function(v)
    S.AutoBuyAllBelts = v
end)

Btn(RP, "Buy All Swords Now", "Fire buy-swords remote for all tiers", 8, function()
    task.spawn(function()
        for _ = 1, 50 do
            fireRemote({"Events","BuySword"})
            task.wait(0.08)
        end
    end)
end)

Btn(RP, "Buy All Belts Now", "Fire buy-belts remote for all tiers", 9, function()
    task.spawn(function()
        for _ = 1, 30 do
            fireRemote({"Events","BuyBelt"})
            task.wait(0.08)
        end
    end)
end)

Sec(RP, "UNLOCK ALL", 10)

Toggle(RP, "Unlock All Islands", "Attempts to unlock every island automatically", 11, function(v)
    S.UnlockAllIslands = v
end)

Toggle(RP, "Unlock All Shurikens", "Attempts to unlock all shuriken types", 12, function(v)
    S.UnlockAllShurikens = v
end)

-- ════════════════════════════════════════════
--  🐾 PETS TAB
-- ════════════════════════════════════════════
local PetP = tabs["Pets"].page

Sec(PetP, "PET EVOLUTION", 1)

Toggle(PetP, "Auto Evolve Pets", "Evolves all pets automatically as materials allow", 2, function(v)
    S.AutoEvolvePets = v
end)

Btn(PetP, "Evolve All Pets Now", "Fire evolve remote for all pets", 3, function()
    task.spawn(function()
        for _ = 1, 20 do
            fireRemote({"Events","EvolvePet"})
            task.wait(0.1)
        end
    end)
end)

Btn(PetP, "Equip Best Pets", "Auto-equip top pets by power", 4, function()
    fireRemote({"Events","EquipBestPets"})
end)

Btn(PetP, "Unequip All Pets", "Remove all currently equipped pets", 5, function()
    fireRemote({"Events","UnequipAllPets"})
end)

Sec(PetP, "EGG HATCHING", 6)

Dropdown(PetP, "Select Egg", {
    "Basic Egg", "Shadow Egg", "Lightning Egg", "Ice Egg",
    "Lava Egg", "Gold Egg", "Crystal Egg", "Dragon Egg",
    "Galaxy Egg", "Mythical Egg", "Legendary Egg"
}, 7, function(v) S.SelectedEgg = v end)

Btn(PetP, "Hatch Egg ×1", "Hatch one of the selected egg", 8, function()
    fireRemote({"Events","HatchEgg"})
end)

Btn(PetP, "Hatch Egg ×10 Loop", "Hatch 10 eggs back-to-back", 9, function()
    task.spawn(function()
        for _ = 1, 10 do
            fireRemote({"Events","HatchEgg"})
            task.wait(0.3)
        end
    end)
end)

-- ════════════════════════════════════════════
--  🏃 PLAYER TAB
-- ════════════════════════════════════════════
local PlP = tabs["Player"].page

Sec(PlP, "MOVEMENT", 1)

Toggle(PlP, "Speed Hack", "Boosts walk speed to configured value", 2, function(v)
    S.SpeedHack = v
    local h = GetHum(); if h then h.WalkSpeed = v and S.WalkSpeed or 16 end
end)

Slider(PlP, "Walk Speed", 16, 350, 60, 3, function(v)
    S.WalkSpeed = v
    if S.SpeedHack then local h=GetHum(); if h then h.WalkSpeed=v end end
end)

Toggle(PlP, "Infinite Jump", "Lets you jump again mid-air infinitely", 4, function(v)
    S.InfJump = v
end)

Toggle(PlP, "Noclip", "Walk through all solid geometry", 5, function(v)
    S.Noclip = v
    setNoclip(v)
end)

Sec(PlP, "TELEPORT", 6)

Btn(PlP, "Teleport to Spawn", nil, 7, function()
    local h=GetHRP(); if h then h.CFrame=CFrame.new(0,8,0) end
end)

Btn(PlP, "Teleport to Shop", nil, 8, function()
    local h=GetHRP(); if h then h.CFrame=CFrame.new(60,8,60) end
end)

Btn(PlP, "Teleport to Dojo", nil, 9, function()
    local h=GetHRP(); if h then h.CFrame=CFrame.new(-120,8,-120) end
end)

Btn(PlP, "Teleport to Boss Area", nil, 10, function()
    local h=GetHRP(); if h then h.CFrame=CFrame.new(400,8,400) end
end)

Sec(PlP, "SURVIVAL", 11)

Btn(PlP, "God Mode (Local Loop)", "Sets HP to max every 0.1s", 12, function()
    task.spawn(function()
        while task.wait(0.1) do
            local hm = GetHum()
            if hm then hm.Health = hm.MaxHealth end
        end
    end)
end)

Toggle(PlP, "Anti-AFK", "Prevents kick for inactivity", 13, function(v)
    S.AntiAFK = v
end)

-- ════════════════════════════════════════════
--  👁 VISUAL TAB
-- ════════════════════════════════════════════
local VP = tabs["Visual"].page

Sec(VP, "ESP", 1)

Toggle(VP, "Player ESP", "Draws selection boxes and nametags on players", 2, function(v)
    S.ESPPlayers = v
end)

Toggle(VP, "Enemy ESP", "Draws boxes over all enemy NPCs", 3, function(v)
    S.ESPEnemies = v
end)

Sec(VP, "ENVIRONMENT", 4)

Toggle(VP, "Full Bright", "Removes all darkness and sets ambient to max", 5, function(v)
    if v then
        Lighting.Brightness     = 10
        Lighting.ClockTime      = 14
        Lighting.FogEnd         = 100000
        Lighting.GlobalShadows  = false
        Lighting.Ambient        = Color3.new(1,1,1)
        Lighting.OutdoorAmbient = Color3.new(1,1,1)
    else
        Lighting.Brightness     = 1
        Lighting.ClockTime      = 14
        Lighting.GlobalShadows  = true
        Lighting.FogEnd         = 1000
        Lighting.Ambient        = Color3.new(0.5,0.5,0.5)
        Lighting.OutdoorAmbient = Color3.new(0.5,0.5,0.5)
    end
end)

Toggle(VP, "Remove Fog", "Sets fog end to maximum", 6, function(v)
    Lighting.FogEnd = v and 100000 or 1000
end)

Sec(VP, "GAMEPASS VISUALS (cosmetic)", 7)

Btn(VP, "Unlock All Visual Gamepasses", "Apply all visual gamepass effects locally", 8, function()
    fireRemote({"Events","UnlockVisualPasses"})
end)

-- ════════════════════════════════════════════
--  ⚙ MISC TAB
-- ════════════════════════════════════════════
local MP = tabs["Misc"].page

Sec(MP, "UTILITY", 1)

Btn(MP, "Rejoin Server", "Teleport back into the same place", 2, function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, Player)
end)

Btn(MP, "Copy User ID", "Copies your UserId to clipboard", 3, function()
    if setclipboard then setclipboard(tostring(Player.UserId)) end
end)

local reopen = Instance.new("TextButton")
reopen.Name="ReopenHub"; reopen.Size=UDim2.fromOffset(48,48)
reopen.Position=UDim2.new(0,12,0.5,-24); reopen.Text="RS"
reopen.Font=Enum.Font.GothamBold; reopen.TextSize=15
reopen.TextColor3=Color3.new(1,1,1); reopen.BackgroundColor3=P.Accent
reopen.Visible=false; reopen.ZIndex=100; reopen.Parent=SG; corner(reopen,24)
Toggle(MP, "Hide GUI", "Hide the panel; use the floating RS button to reopen", 4, function(v)
    WIN.Visible=not v
    reopen.Visible=v
end)
reopen.Activated:Connect(function() WIN.Visible=true; reopen.Visible=false end)

Sec(MP, "CREDITS", 5)

local cRow = Instance.new("Frame")
cRow.Size            = UDim2.new(1,0,0,52)
cRow.BackgroundColor3= P.Surface
cRow.BorderSizePixel = 0
cRow.LayoutOrder     = 6
cRow.Parent          = MP
corner(cRow, 7)
stroke(cRow, P.Border, 1)

local cPad = Instance.new("UIPadding")
cPad.PaddingLeft=UDim.new(0,13); cPad.Parent=cRow

local cLbl = Instance.new("TextLabel")
cLbl.Text            = "Realistic Scripts  •  Ninja Legends Hub\nFeatures from Proxima Hub by Trix#2794\nUI by Realistic Scripts"
cLbl.TextSize        = 10
cLbl.Font            = Enum.Font.Gotham
cLbl.TextColor3      = P.TextDim
cLbl.BackgroundTransparency = 1
cLbl.Size            = UDim2.new(1,0,1,0)
cLbl.TextXAlignment  = Enum.TextXAlignment.Left
cLbl.TextWrapped     = true
cLbl.Parent          = cRow

-- ════════════════════════════════════════════
--  RUNTIME LOOPS
-- ════════════════════════════════════════════

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hm = GetHum()
        if hm then hm:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Noclip: cache and restore collision values; refresh only when needed
local noclipOriginal = {}
local noclipCharacter
local noclipAddedConnection
local function applyNoCollide(part)
    if part:IsA("BasePart") then
        if noclipOriginal[part] == nil then noclipOriginal[part]=part.CanCollide end
        part.CanCollide=false
    end
end
setNoclip = function(enabled)
    local char = GetChar()
    if noclipAddedConnection then noclipAddedConnection:Disconnect(); noclipAddedConnection=nil end
    if char ~= noclipCharacter then
        for part, old in pairs(noclipOriginal) do if part and part.Parent then part.CanCollide=old end end
        table.clear(noclipOriginal); noclipCharacter=char
    end
    if enabled and char then
        for _, part in ipairs(char:GetDescendants()) do applyNoCollide(part) end
        noclipAddedConnection=char.DescendantAdded:Connect(applyNoCollide)
    else
        for part, old in pairs(noclipOriginal) do if part and part.Parent then part.CanCollide=old end end
        table.clear(noclipOriginal)
    end
end


-- Anti-AFK
local VU = game:GetService("VirtualUser")
Player.Idled:Connect(function()
    if S.AntiAFK then
        pcall(function()
            local cam = Workspace.CurrentCamera
            if not cam then return end
            VU:Button2Down(Vector2.new(0,0), cam.CFrame)
            task.wait(0.5)
            VU:Button2Up(Vector2.new(0,0), cam.CFrame)
        end)
    end
end)

-- Auto Swing loop
task.spawn(function()
    while true do
        task.wait(S.SwingSpeed)
        if S.AutoSwing then
            local c = GetChar()
            if c then
                local tool = c:FindFirstChildOfClass("Tool")
                if tool then
                    local remote = tool:FindFirstChild("SwingEvent")
                        or tool:FindFirstChild("Swing")
                        or tool:FindFirstChild("Attack")
                    if remote and remote:IsA("RemoteEvent") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                -- also try known swing remotes
                fireRemote({"Events","Swing"})
                fireRemote({"Events","Attack"})
            end
        end
    end
end)

-- Auto Sell loop
task.spawn(function()
    while true do
        task.wait(0.5)
        if S.AutoSell then
            fireRemote({"Events","SellCoins"})
            fireRemote({"Events","Sell"})
        end
    end
end)

-- Auto Farm loop — tp to nearest enemy
task.spawn(function()
    while true do
        task.wait(0.45)
        if S.AutoFarm then
            local hrp = GetHRP()
            if hrp then
                local best, bd = nil, math.huge
                for _, m in ipairs(Workspace:GetDescendants()) do
                    if m:IsA("Model") and m ~= GetChar() then
                        local hm = m:FindFirstChildOfClass("Humanoid")
                        local mr = m:FindFirstChild("HumanoidRootPart")
                        if hm and hm.Health > 0 and mr then
                            local d = (hrp.Position - mr.Position).Magnitude
                            if d < bd then bd=d; best=mr end
                        end
                    end
                end
                if best then
                    hrp.CFrame = CFrame.new(best.Position + Vector3.new(0,0,3.5))
                end
            end
        end
    end
end)

-- Auto Farm Boss loop
task.spawn(function()
    while true do
        task.wait(0.65)
        if S.AutoFarmBoss then
            local hrp = GetHRP()
            if hrp then
                local bossTags = {"eternal","magma","boss","shadow boss","ice boss"}
                for _, m in ipairs(Workspace:GetDescendants()) do
                    if m:IsA("Model") then
                        local nm = m.Name:lower()
                        for _, tag in ipairs(bossTags) do
                            if nm:find(tag) then
                                local hm = m:FindFirstChildOfClass("Humanoid")
                                local mr = m:FindFirstChild("HumanoidRootPart")
                                if hm and hm.Health > 0 and mr then
                                    hrp.CFrame = CFrame.new(mr.Position + Vector3.new(0,0,4))
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Auto Hoops Farm loop
task.spawn(function()
    while true do
        task.wait(0.45)
        if S.AutoHoopsFarm then
            local hrp = GetHRP()
            if hrp then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if (v.Name:lower():find("hoop") or v.Name:lower():find("ring"))
                        and v:IsA("BasePart") then
                        hrp.CFrame = CFrame.new(v.Position)
                        task.wait(0.1)
                    end
                end
            end
        end
    end
end)

-- Auto Chi Farm (slow teleport)
task.spawn(function()
    while true do
        task.wait(0.45)
        if S.AutoChiTeleport then
            local hrp = GetHRP()
            if hrp then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if (v.Name == "Chi" or v.Name == "ChiOrb" or v.Name:lower():find("chi"))
                        and v:IsA("BasePart") then
                        hrp.CFrame = CFrame.new(v.Position)
                        task.wait(0.08)
                    end
                end
            end
        end
    end
end)

-- Auto Chi + Coins Fast
task.spawn(function()
    while true do
        task.wait(0.3)
        if S.AutoChiFarmFast then
            local hrp = GetHRP()
            if hrp then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    local nm = v.Name:lower()
                    if (nm:find("chi") or nm:find("coin")) and v:IsA("BasePart") then
                        hrp.CFrame = CFrame.new(v.Position)
                        task.wait(0.02)
                    end
                end
            end
        end
    end
end)

-- Auto Coins Farm loop
task.spawn(function()
    while true do
        task.wait(S.AutoCoinsFast and 0.18 or 0.4)
        if S.AutoCoinsFarm or S.AutoCoinsFast then
            local hrp = GetHRP()
            if hrp then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if (v.Name == "Coin" or v.Name == "Coins" or v.Name == "CoinPart")
                        and v:IsA("BasePart") then
                        hrp.CFrame = CFrame.new(v.Position)
                        task.wait(0.02)
                    end
                end
            end
        end
    end
end)

-- Collect All Chests loop
task.spawn(function()
    while true do
        task.wait(1)
        if S.CollectAllChests then
            local hrp = GetHRP()
            if hrp then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v.Name:lower():find("chest") and v:IsA("BasePart") then
                        hrp.CFrame = CFrame.new(v.Position)
                        task.wait(0.05)
                        fireRemote({"Events","ChestCollect"})
                    end
                end
            end
        end
    end
end)

-- Auto Buy Rank loop
task.spawn(function()
    while true do
        task.wait(0.4)
        if S.AutoBuyRank then
            fireRemote({"Events","BuyRank"})
        end
        if S.AutoBuyAllSwords then
            fireRemote({"Events","BuySword"})
        end
        if S.AutoBuyAllBelts then
            fireRemote({"Events","BuyBelt"})
        end
    end
end)

-- Auto Evolve Pets loop
task.spawn(function()
    while true do
        task.wait(0.6)
        if S.AutoEvolvePets then
            fireRemote({"Events","EvolvePet"})
        end
    end
end)

-- Unlock All Islands loop
task.spawn(function()
    while true do
        task.wait(1)
        if S.UnlockAllIslands then
            for i = 1, 20 do
                fireRemote({"Events","UnlockIsland"}, i)
                task.wait(0.1)
            end
        end
        if S.UnlockAllShurikens then
            for i = 1, 15 do
                fireRemote({"Events","UnlockShuriken"}, i)
                task.wait(0.1)
            end
        end
    end
end)

-- ESP: rebuild on a timer instead of destroying/recreating every rendered frame
local espInst = {}
local espRefresh = 0
local function clearESP()
    for _, item in ipairs(espInst) do pcall(function() item:Destroy() end) end
    table.clear(espInst)
end
local function addESP(model, col)
    local root = model:FindFirstChild("HumanoidRootPart")
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end
    local box = Instance.new("Highlight")
    box.Adornee=model; box.FillColor=col; box.OutlineColor=col
    box.FillTransparency=0.88; box.OutlineTransparency=0.1
    box.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; box.Parent=SG
    table.insert(espInst,box)
    local tag = Instance.new("BillboardGui")
    tag.Adornee=root; tag.Size=UDim2.fromOffset(140,26)
    tag.StudsOffset=Vector3.new(0,3.5,0); tag.AlwaysOnTop=true; tag.Parent=SG
    table.insert(espInst,tag)
    local label=Instance.new("TextLabel")
    label.BackgroundTransparency=1; label.Size=UDim2.fromScale(1,1)
    label.Font=Enum.Font.GothamBold; label.TextSize=12
    label.TextColor3=col; label.TextStrokeTransparency=0.35
    label.Text=model.Name.." ["..math.floor(hum.Health).."]"; label.Parent=tag
end
RunService.Heartbeat:Connect(function(dt)
    espRefresh += dt
    if espRefresh < 0.75 then return end
    espRefresh=0
    clearESP()
    if not S.ESPPlayers and not S.ESPEnemies then return end
    if S.ESPPlayers then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Player and plr.Character then addESP(plr.Character,Color3.fromRGB(100,180,255)) end
        end
    end
    if S.ESPEnemies then
        local count=0
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if count >= 80 then break end
            if obj:IsA("Model") and obj ~= GetChar() and not Players:GetPlayerFromCharacter(obj) then
                local hm=obj:FindFirstChildOfClass("Humanoid")
                if hm and hm.Health>0 and obj:FindFirstChild("HumanoidRootPart") then
                    addESP(obj,Color3.fromRGB(255,90,90)); count+=1
                end
            end
        end
    end
end)

-- Respawn fix
Player.CharacterAdded:Connect(function(char)
    if noclipAddedConnection then noclipAddedConnection:Disconnect(); noclipAddedConnection=nil end
    table.clear(noclipOriginal)
    noclipCharacter=char
    task.wait(0.5)
    local hm = char:FindFirstChildOfClass("Humanoid")
    if hm and S.SpeedHack then hm.WalkSpeed=S.WalkSpeed end
    if S.Noclip then setNoclip(true) end
end)

-- ════════════════════════════════════════════
--  OPEN ANIMATION
-- ════════════════════════════════════════════
local finalW, finalH = getWindowSize()
WIN.Size     = UDim2.new(0, 0, 0, 0)
WIN.Position = UDim2.new(0.5, 0, 0.5, 0)
task.wait()
tw(WIN, {
    Size     = UDim2.fromOffset(finalW, finalH),
    Position = UDim2.new(0.5, -finalW/2, 0.5, -finalH/2)
}, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

print("[Realistic Scripts] Ninja Legends Hub loaded (mobile layout enabled).")
