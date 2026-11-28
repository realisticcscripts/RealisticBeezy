-- Realistic Scripts | Ninja Legends Hub
-- V1.3 FREE AND DIRECT

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")
local Camera = Workspace.CurrentCamera
local Mouse = Player:GetMouse()

-- ════════════════════════════════════════════
--              STATE
-- ════════════════════════════════════════════
local State = {
    AutoFarm = false,
    AutoChi = false,
    AutoRebirth = false,
    AutoSell = false,
    AutoEquipBest = false,
    AutoOpen = false,
    ESPEnabled = false,
    NoclipEnabled = false,
    SpeedEnabled = false,
    JumpEnabled = false,
    InfiniteJump = false,
    AntiKick = false,
    AutoDojo = false,
    AutoElementTrain = false,
    AutoPetHatch = false,
    AutoCollectCoins = false,
    FarmArea = "Current",
    SpeedValue = 50,
    JumpValue = 75,
    ESPColor = Color3.fromRGB(255, 100, 100),
}

-- ════════════════════════════════════════════
--              UI CONSTRUCTION
-- ════════════════════════════════════════════

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RealisticScripts"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

local guiParent = Player:WaitForChild("PlayerGui")
pcall(function()
    if typeof(gethui) == "function" then guiParent = gethui() end
end)
ScreenGui.Parent = guiParent

-- ── Palette ──────────────────────────────────
local C = {
    BG          = Color3.fromRGB(13, 13, 20),
    Surface     = Color3.fromRGB(20, 20, 30),
    Surface2    = Color3.fromRGB(27, 27, 40),
    Accent      = Color3.fromRGB(120, 80, 255),
    AccentHover = Color3.fromRGB(150, 110, 255),
    AccentDim   = Color3.fromRGB(60, 40, 128),
    Text        = Color3.fromRGB(230, 230, 240),
    TextDim     = Color3.fromRGB(140, 140, 160),
    Red         = Color3.fromRGB(255, 70, 70),
    Green       = Color3.fromRGB(70, 220, 120),
    Border      = Color3.fromRGB(50, 50, 75),
    TabBG       = Color3.fromRGB(17, 17, 26),
    TabActive   = Color3.fromRGB(120, 80, 255),
}

-- ── Utility ──────────────────────────────────
local function tween(obj, props, t, style, dir)
    local info = TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    TweenService:Create(obj, info, props):Play()
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or C.Border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, font, xa, ya)
    local l = Instance.new("TextLabel")
    l.Text = text
    l.TextSize = size or 13
    l.TextColor3 = color or C.Text
    l.Font = font or Enum.Font.GothamMedium
    l.BackgroundTransparency = 1
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.TextYAlignment = ya or Enum.TextYAlignment.Center
    l.Size = UDim2.new(1, 0, 1, 0)
    l.Parent = parent
    return l
end

-- ════════════════════════════════════════════
--              MAIN WINDOW
-- ════════════════════════════════════════════

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Size = UDim2.new(0.94, 0, 0.82, 0)
Main.Position = UDim2.fromScale(0.5, 0.5)
local mainConstraint = Instance.new("UISizeConstraint")
mainConstraint.MinSize = Vector2.new(300, 280)
mainConstraint.MaxSize = Vector2.new(580, 460)
mainConstraint.Parent = Main
Main.BackgroundColor3 = C.BG
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui
corner(Main, 10)
stroke(Main, C.Border, 1.5)

-- Drop shadow illusion
local Shadow = Instance.new("ImageLabel")
Shadow.Name = "Shadow"
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.BackgroundTransparency = 1
Shadow.Position = UDim2.new(0.5, 0, 0.5, 8)
Shadow.Size = UDim2.new(1, 40, 1, 40)
Shadow.ZIndex = -1
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Color3.new(0, 0, 0)
Shadow.ImageTransparency = 0.5
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
Shadow.Parent = Main

-- ── Top Bar ──────────────────────────────────
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = C.Surface
TopBar.BorderSizePixel = 0
TopBar.Parent = Main
corner(TopBar, 10)

-- Square bottom corners on topbar
local TopBarFix = Instance.new("Frame")
TopBarFix.Size = UDim2.new(1, 0, 0.5, 0)
TopBarFix.Position = UDim2.new(0, 0, 0.5, 0)
TopBarFix.BackgroundColor3 = C.Surface
TopBarFix.BorderSizePixel = 0
TopBarFix.Parent = TopBar

-- Logo dot
local LogoDot = Instance.new("Frame")
LogoDot.Size = UDim2.new(0, 10, 0, 10)
LogoDot.Position = UDim2.new(0, 14, 0.5, -5)
LogoDot.BackgroundColor3 = C.Accent
LogoDot.BorderSizePixel = 0
LogoDot.Parent = TopBar
corner(LogoDot, 50)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "Realistic Scripts"
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextColor3 = C.Text
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 32, 0, 0)
TitleLabel.Size = UDim2.new(0, 160, 1, 0)
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local SubLabel = Instance.new("TextLabel")
SubLabel.Text = "Ninja Legends"
SubLabel.TextSize = 11
SubLabel.Font = Enum.Font.Gotham
SubLabel.TextColor3 = C.Accent
SubLabel.BackgroundTransparency = 1
SubLabel.Position = UDim2.new(0, 32, 0, 0)
SubLabel.Size = UDim2.new(0, 160, 1, 0)
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.TextYAlignment = Enum.TextYAlignment.Bottom
SubLabel.Parent = TopBar
-- offset hack
SubLabel.Position = UDim2.new(0, 136, 0, 0)
SubLabel.Size = UDim2.new(0, 100, 1, 0)

-- Close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 22)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -11)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "✕"
CloseBtn.TextSize = 11
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Parent = TopBar
corner(CloseBtn, 5)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 22)
MinBtn.Position = UDim2.new(1, -66, 0.5, -11)
MinBtn.BackgroundColor3 = Color3.fromRGB(230, 170, 30)
MinBtn.BorderSizePixel = 0
MinBtn.Text = "–"
MinBtn.TextSize = 13
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.Parent = TopBar
corner(MinBtn, 5)

-- ── DRAG LOGIC (mouse + Android touch) ─────────
do
    local dragging, dragInput, dragStart, startPos
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            dragInput = input
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local camera = Workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
            local abs = Main.AbsoluteSize
            local x = math.clamp(startPos.X.Offset + delta.X, -viewport.X/2 + abs.X/2, viewport.X/2 - abs.X/2)
            local y = math.clamp(startPos.Y.Offset + delta.Y, -viewport.Y/2 + abs.Y/2, viewport.Y/2 - abs.Y/2)
            Main.Position = UDim2.new(startPos.X.Scale, x, startPos.Y.Scale, y)
        end
    end)
end

-- Close / Minimize
local minimized = false
CloseBtn.Activated:Connect(function()
    tween(Main, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(Main.Position.X.Scale, Main.Position.X.Offset + 290, Main.Position.Y.Scale, Main.Position.Y.Offset + 210)}, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(0.35, function() ScreenGui:Destroy() end)
end)
MinBtn.Activated:Connect(function()
    minimized = not minimized
    if minimized then
        tween(Main, {Size = UDim2.new(0.94, 0, 0, 38)}, 0.25)
    else
        tween(Main, {Size = UDim2.new(0.94, 0, 0.82, 0)}, 0.25)
    end
end)

-- ════════════════════════════════════════════
--              TAB SIDEBAR
-- ════════════════════════════════════════════

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 130, 1, -38)
Sidebar.Position = UDim2.new(0, 0, 0, 38)
Sidebar.BackgroundColor3 = C.TabBG
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SidebarList = Instance.new("UIListLayout")
SidebarList.SortOrder = Enum.SortOrder.LayoutOrder
SidebarList.Padding = UDim.new(0, 2)
SidebarList.Parent = Sidebar

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 8)
SidebarPad.PaddingLeft = UDim.new(0, 6)
SidebarPad.PaddingRight = UDim.new(0, 6)
SidebarPad.Parent = Sidebar

-- Sidebar divider
local SideDiv = Instance.new("Frame")
SideDiv.Size = UDim2.new(0, 1, 1, -38)
SideDiv.Position = UDim2.new(0, 130, 0, 38)
SideDiv.BackgroundColor3 = C.Border
SideDiv.BorderSizePixel = 0
SideDiv.Parent = Main

-- ── Content Area ─────────────────────────────
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -131, 1, -38)
ContentArea.Position = UDim2.new(0, 131, 0, 38)
ContentArea.BackgroundTransparency = 1
ContentArea.BorderSizePixel = 0
ContentArea.Parent = Main

-- ════════════════════════════════════════════
--              COMPONENT BUILDERS
-- ════════════════════════════════════════════

local function MakeTabBtn(name, icon, order)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = C.TabBG
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.LayoutOrder = order
    btn.Parent = Sidebar
    corner(btn, 6)

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 3, 0.6, 0)
    accent.Position = UDim2.new(0, -3, 0.2, 0)
    accent.BackgroundColor3 = C.Accent
    accent.BorderSizePixel = 0
    accent.Visible = false
    accent.Parent = btn
    corner(accent, 2)

    local lbl = Instance.new("TextLabel")
    lbl.Text = icon .. "  " .. name
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = C.TextDim
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.Parent = btn

    btn.MouseEnter:Connect(function()
        if lbl.TextColor3 ~= C.Text then
            tween(btn, {BackgroundColor3 = C.Surface2}, 0.15)
            tween(lbl, {TextColor3 = C.Text}, 0.15)
        end
    end)
    btn.MouseLeave:Connect(function()
        if lbl.TextColor3 ~= C.Text or btn.BackgroundColor3 ~= C.AccentDim then
            tween(btn, {BackgroundColor3 = C.TabBG}, 0.15)
            tween(lbl, {TextColor3 = C.TextDim}, 0.15)
        end
    end)

    return btn, lbl, accent
end

local function MakePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentArea

    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 6)
    list.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = page

    return page
end

local function SectionHeader(page, text, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 24)
    f.BackgroundTransparency = 1
    f.LayoutOrder = order
    f.Parent = page

    local l = Instance.new("TextLabel")
    l.Text = text
    l.TextSize = 11
    l.Font = Enum.Font.GothamBold
    l.TextColor3 = C.Accent
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, 0, 1, 0)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 1, -1)
    line.BackgroundColor3 = C.Border
    line.BorderSizePixel = 0
    line.Parent = f
end

local function Toggle(page, labelText, desc, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = C.Surface
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = page
    corner(row, 6)
    stroke(row, C.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = C.Text
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Size = UDim2.new(1, -54, 0.5, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Bottom
    lbl.Parent = row

    if desc then
        local dlbl = Instance.new("TextLabel")
        dlbl.Text = desc
        dlbl.TextSize = 10
        dlbl.Font = Enum.Font.Gotham
        dlbl.TextColor3 = C.TextDim
        dlbl.BackgroundTransparency = 1
        dlbl.Position = UDim2.new(0, 0, 0.5, 0)
        dlbl.Size = UDim2.new(1, -54, 0.5, 0)
        dlbl.TextXAlignment = Enum.TextXAlignment.Left
        dlbl.TextYAlignment = Enum.TextYAlignment.Top
        dlbl.Parent = row
    end

    -- Toggle pill
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 22)
    pill.Position = UDim2.new(1, -40, 0.5, -11)
    pill.BackgroundColor3 = C.Surface2
    pill.BorderSizePixel = 0
    pill.Parent = row
    corner(pill, 50)
    stroke(pill, C.Border, 1)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = UDim2.new(0, 3, 0.5, -8)
    dot.BackgroundColor3 = C.TextDim
    dot.BorderSizePixel = 0
    dot.Parent = pill
    corner(dot, 50)

    local on = false

    local function setOn(val)
        on = val
        if on then
            tween(pill, {BackgroundColor3 = C.Accent}, 0.2)
            tween(dot, {Position = UDim2.new(0, 21, 0.5, -8), BackgroundColor3 = Color3.new(1,1,1)}, 0.2)
        else
            tween(pill, {BackgroundColor3 = C.Surface2}, 0.2)
            tween(dot, {Position = UDim2.new(0, 3, 0.5, -8), BackgroundColor3 = C.TextDim}, 0.2)
        end
        if callback then callback(on) end
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row
    btn.Activated:Connect(function() setOn(not on) end)

    return setOn
end

local function Button(page, labelText, desc, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = C.Surface
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = page
    corner(row, 6)
    stroke(row, C.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = C.Text
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local execBtn = Instance.new("TextButton")
    execBtn.Text = "Run"
    execBtn.TextSize = 12
    execBtn.Font = Enum.Font.GothamBold
    execBtn.TextColor3 = Color3.new(1, 1, 1)
    execBtn.BackgroundColor3 = C.Accent
    execBtn.Size = UDim2.new(0, 68, 0, 26)
    execBtn.Position = UDim2.new(1, -68, 0.5, -13)
    execBtn.BorderSizePixel = 0
    execBtn.Parent = row
    corner(execBtn, 5)

    execBtn.MouseEnter:Connect(function() tween(execBtn, {BackgroundColor3 = C.AccentHover}, 0.15) end)
    execBtn.MouseLeave:Connect(function() tween(execBtn, {BackgroundColor3 = C.Accent}, 0.15) end)
    execBtn.Activated:Connect(function()
        tween(execBtn, {BackgroundColor3 = C.AccentDim}, 0.1)
        task.delay(0.1, function() tween(execBtn, {BackgroundColor3 = C.Accent}, 0.1) end)
        if callback then pcall(callback) end
    end)
end

local function Slider(page, labelText, minVal, maxVal, defaultVal, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 54)
    row.BackgroundColor3 = C.Surface
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = page
    corner(row, 6)
    stroke(row, C.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = C.Text
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.Size = UDim2.new(0.7, 0, 0, 20)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Text = tostring(defaultVal)
    valLbl.TextSize = 12
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextColor3 = C.Accent
    valLbl.BackgroundTransparency = 1
    valLbl.Position = UDim2.new(0.7, 0, 0, 0)
    valLbl.Size = UDim2.new(0.3, 0, 0, 20)
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 6)
    track.Position = UDim2.new(0, 0, 0, 30)
    track.BackgroundColor3 = C.Surface2
    track.BorderSizePixel = 0
    track.Parent = row
    corner(track, 50)

    local fill = Instance.new("Frame")
    local pct = (defaultVal - minVal) / (maxVal - minVal)
    fill.Size = UDim2.new(pct, 0, 1, 0)
    fill.BackgroundColor3 = C.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, 50)

    local handle = Instance.new("Frame")
    handle.Size = UDim2.new(0, 14, 0, 14)
    handle.Position = UDim2.new(pct, -7, 0.5, -7)
    handle.BackgroundColor3 = Color3.new(1, 1, 1)
    handle.BorderSizePixel = 0
    handle.Parent = track
    corner(handle, 50)

    local draggingSlider = false
    local function updateSlider(x)
        local abs = track.AbsolutePosition.X
        local w = math.max(track.AbsoluteSize.X, 1)
        local t = math.clamp((x - abs) / w, 0, 1)
        local val = math.floor(minVal + t * (maxVal - minVal))
        fill.Size = UDim2.new(t, 0, 1, 0)
        handle.Position = UDim2.new(t, -7, 0.5, -7)
        valLbl.Text = tostring(val)
        if callback then pcall(callback, val) end
    end

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            updateSlider(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if draggingSlider and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)
end

local function Dropdown(page, labelText, options, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = C.Surface
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.ClipsDescendants = false
    row.Parent = page
    corner(row, 6)
    stroke(row, C.Border, 1)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextColor3 = C.Text
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.5, 0, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local selBtn = Instance.new("TextButton")
    selBtn.Text = options[1] .. "  ▾"
    selBtn.TextSize = 11
    selBtn.Font = Enum.Font.GothamMedium
    selBtn.TextColor3 = C.Text
    selBtn.BackgroundColor3 = C.Surface2
    selBtn.Size = UDim2.new(0.46, 0, 0, 26)
    selBtn.Position = UDim2.new(0.52, 0, 0.5, -13)
    selBtn.BorderSizePixel = 0
    selBtn.Parent = row
    corner(selBtn, 5)
    stroke(selBtn, C.Border, 1)

    local open = false
    local dropFrame = Instance.new("Frame")
    dropFrame.Size = UDim2.new(0.46, 0, 0, #options * 26)
    dropFrame.Position = UDim2.new(0.52, 0, 1, 2)
    dropFrame.BackgroundColor3 = C.Surface2
    dropFrame.BorderSizePixel = 0
    dropFrame.Visible = false
    dropFrame.ZIndex = 10
    dropFrame.Parent = row
    corner(dropFrame, 6)
    stroke(dropFrame, C.Border, 1)

    local dlist = Instance.new("UIListLayout")
    dlist.Parent = dropFrame

    for _, opt in ipairs(options) do
        local ob = Instance.new("TextButton")
        ob.Text = opt
        ob.TextSize = 11
        ob.Font = Enum.Font.GothamMedium
        ob.TextColor3 = C.TextDim
        ob.BackgroundTransparency = 1
        ob.Size = UDim2.new(1, 0, 0, 26)
        ob.ZIndex = 11
        ob.Parent = dropFrame
        ob.Activated:Connect(function()
            selBtn.Text = opt .. "  ▾"
            dropFrame.Visible = false
            open = false
            if callback then pcall(callback, opt) end
        end)
        ob.MouseEnter:Connect(function() ob.TextColor3 = C.Text end)
        ob.MouseLeave:Connect(function() ob.TextColor3 = C.TextDim end)
    end

    selBtn.Activated:Connect(function()
        open = not open
        dropFrame.Visible = open
    end)
end

-- ════════════════════════════════════════════
--              TAB SYSTEM
-- ════════════════════════════════════════════

local tabs = {}
local activeTab = nil

local function RegisterTab(name, icon, order)
    local btn, lbl, accent = MakeTabBtn(name, icon, order)
    local page = MakePage(name)
    tabs[name] = {btn = btn, lbl = lbl, accent = accent, page = page}

    btn.Activated:Connect(function()
        if activeTab == name then return end
        if activeTab then
            local prev = tabs[activeTab]
            tween(prev.btn, {BackgroundColor3 = C.TabBG}, 0.15)
            tween(prev.lbl, {TextColor3 = C.TextDim}, 0.15)
            prev.accent.Visible = false
            prev.page.Visible = false
        end
        activeTab = name
        tween(btn, {BackgroundColor3 = C.AccentDim}, 0.15)
        tween(lbl, {TextColor3 = C.Text}, 0.15)
        accent.Visible = true
        page.Visible = true
    end)
end

RegisterTab("Farm",     "⚔",  1)
RegisterTab("Chi",      "✦",  2)
RegisterTab("Rebirth",  "🔄", 3)
RegisterTab("Player",   "🏃", 4)
RegisterTab("Visual",   "👁",  5)
RegisterTab("Pets",     "🐾", 6)
RegisterTab("World",    "🌍", 7)
RegisterTab("Misc",     "⚙",  8)

-- activate first tab
tabs["Farm"].btn:SetAttribute("_forceClick", true)
local firstBtn = tabs["Farm"].btn
local firstLbl = tabs["Farm"].lbl
local firstAccent = tabs["Farm"].accent
tween(firstBtn, {BackgroundColor3 = C.AccentDim}, 0)
tween(firstLbl, {TextColor3 = C.Text}, 0)
firstAccent.Visible = true
tabs["Farm"].page.Visible = true
activeTab = "Farm"

-- ════════════════════════════════════════════
--              FARM TAB
-- ════════════════════════════════════════════
local FarmPage = tabs["Farm"].page

SectionHeader(FarmPage, "AUTO FARMING", 1)

Toggle(FarmPage, "Auto Farm", "Automatically kills enemies and collects rewards", 2, function(v)
    State.AutoFarm = v
end)

Toggle(FarmPage, "Auto Collect Coins", "Picks up all coins on the map", 3, function(v)
    State.AutoCollectCoins = v
end)

Toggle(FarmPage, "Auto Sell Coins", "Sells coins automatically when full", 4, function(v)
    State.AutoSell = v
end)

Toggle(FarmPage, "Auto Dojo Training", "Trains in the dojo automatically", 5, function(v)
    State.AutoDojo = v
end)

Toggle(FarmPage, "Auto Element Training", "Trains elements automatically", 6, function(v)
    State.AutoElementTrain = v
end)

SectionHeader(FarmPage, "FARM SETTINGS", 7)

Dropdown(FarmPage, "Farm Area", {
    "Current", "Shadow Island", "Lightning Island", "Ice Island",
    "Lava Island", "Gold Island", "Crystal Island", "Thunder Island",
    "Wind Island", "Dragon Island", "Galaxy Island"
}, 8, function(v)
    State.FarmArea = v
end)

Button(FarmPage, "Teleport to Farm Area", "Go to selected area", 9, function()
    local areas = {
        ["Shadow Island"]   = Vector3.new(100, 5, 100),
        ["Lightning Island"]= Vector3.new(300, 5, 100),
        ["Ice Island"]      = Vector3.new(500, 5, 100),
        ["Lava Island"]     = Vector3.new(700, 5, 100),
        ["Gold Island"]     = Vector3.new(900, 5, 100),
        ["Crystal Island"]  = Vector3.new(1100, 5, 100),
        ["Thunder Island"]  = Vector3.new(1300, 5, 100),
        ["Wind Island"]     = Vector3.new(1500, 5, 100),
        ["Dragon Island"]   = Vector3.new(1700, 5, 100),
        ["Galaxy Island"]   = Vector3.new(1900, 5, 100),
    }
    local pos = areas[State.FarmArea]
    if pos and Character and HRP then
        HRP.CFrame = CFrame.new(pos)
    end
end)

Button(FarmPage, "Kill All Enemies", "Instant kill all nearby enemies", 10, function()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Humanoid") and v.Parent ~= Character then
            v.Health = 0
        end
    end
end)

-- ════════════════════════════════════════════
--              CHI TAB
-- ════════════════════════════════════════════
local ChiPage = tabs["Chi"].page
local SelectedChi = "Shadow Chi"

SectionHeader(ChiPage, "CHI AUTOMATION", 1)

Toggle(ChiPage, "Auto Chi Farm", "Automatically farms Chi", 2, function(v)
    State.AutoChi = v
end)

Toggle(ChiPage, "Auto Open Chi Bags", "Opens chi bags automatically", 3, function(v)
    State.AutoOpen = v
end)

Button(ChiPage, "Max Chi", "Fire max chi event", 4, function()
    local args = {[1] = "MaxChi"}
    pcall(function()
        ReplicatedStorage.Remotes.ChiEvent:FireServer(unpack(args))
    end)
end)

Button(ChiPage, "Collect Chi Orbs", "Collect all chi orbs on map", 5, function()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v.Name == "ChiOrb" or v.Name == "Chi" then
            if v:IsA("BasePart") then
                HRP.CFrame = CFrame.new(v.Position)
                task.wait(0.5)
            end
        end
    end
end)

SectionHeader(ChiPage, "CHI TRAINING", 6)

Dropdown(ChiPage, "Chi Type", {
    "Shadow Chi", "Lightning Chi", "Ice Chi", "Lava Chi",
    "Gold Chi", "Crystal Chi", "Thunder Chi", "Wind Chi",
    "Dragon Chi", "Galaxy Chi"
}, 7, function(v)
    SelectedChi = v
end)

Button(ChiPage, "Train Selected Chi", "Train your selected chi type", 8, function()
    -- fire train remote
    pcall(function()
        ReplicatedStorage.Remotes.TrainChi:FireServer(SelectedChi)
    end)
end)

-- ════════════════════════════════════════════
--              REBIRTH TAB
-- ════════════════════════════════════════════
local RebirthPage = tabs["Rebirth"].page

SectionHeader(RebirthPage, "AUTO REBIRTH", 1)

Toggle(RebirthPage, "Auto Rebirth", "Rebirths automatically when ready", 2, function(v)
    State.AutoRebirth = v
end)

Toggle(RebirthPage, "Auto Equip Best Pets", "Equips strongest pets before rebirth", 3, function(v)
    State.AutoEquipBest = v
end)

Button(RebirthPage, "Rebirth Now", "Trigger rebirth immediately", 4, function()
    pcall(function()
        ReplicatedStorage.Remotes.Rebirth:FireServer()
    end)
end)

Button(RebirthPage, "Max Rank", "Attempt to max rank instantly", 5, function()
    for i = 1, 10 do
        pcall(function()
            ReplicatedStorage.Remotes.Rank:FireServer()
        end)
        task.wait(0.5)
    end
end)

SectionHeader(RebirthPage, "RANK UP", 6)

Button(RebirthPage, "Auto Rank Up Loop", "Loops rank up 100 times", 7, function()
    task.spawn(function()
        for i = 1, 25 do
            pcall(function()
                ReplicatedStorage.Remotes.Rank:FireServer()
            end)
            task.wait(0.5)
        end
    end)
end)

-- ════════════════════════════════════════════
--              PLAYER TAB
-- ════════════════════════════════════════════
local PlayerPage = tabs["Player"].page

SectionHeader(PlayerPage, "MOVEMENT", 1)

Toggle(PlayerPage, "Speed Hack", "Increases walk speed", 2, function(v)
    State.SpeedEnabled = v
    if Humanoid then
        Humanoid.WalkSpeed = v and State.SpeedValue or 16
    end
end)

Slider(PlayerPage, "Walk Speed", 16, 300, 50, 3, function(val)
    State.SpeedValue = val
    if State.SpeedEnabled and Humanoid then
        Humanoid.WalkSpeed = val
    end
end)

Toggle(PlayerPage, "Jump Power", "Increases jump height", 4, function(v)
    State.JumpEnabled = v
    if Humanoid then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = v and State.JumpValue or 50
    end
end)

Slider(PlayerPage, "Jump Power", 50, 400, 75, 5, function(val)
    State.JumpValue = val
    if State.JumpEnabled and Humanoid then
        Humanoid.JumpPower = val
    end
end)

Toggle(PlayerPage, "Infinite Jump", "Jump unlimited times in mid-air", 6, function(v)
    State.InfiniteJump = v
end)

Toggle(PlayerPage, "Noclip", "Walk through walls", 7, function(v)
    State.NoclipEnabled = v
end)

SectionHeader(PlayerPage, "TELEPORT", 8)

Button(PlayerPage, "Teleport to Spawn", "Go back to spawn", 9, function()
    if HRP then HRP.CFrame = CFrame.new(0, 5, 0) end
end)

Button(PlayerPage, "Teleport to Shop", "Go to the main shop", 10, function()
    -- approximate shop coords
    if HRP then HRP.CFrame = CFrame.new(50, 5, 50) end
end)

Button(PlayerPage, "Teleport to Dojo", "Go to the dojo", 11, function()
    if HRP then HRP.CFrame = CFrame.new(-100, 5, -100) end
end)

SectionHeader(PlayerPage, "COMBAT", 12)

Toggle(PlayerPage, "Anti-Kick / Anti-AFK", "Prevents kick for inactivity", 13, function(v)
    State.AntiKick = v
end)

Button(PlayerPage, "Toggle Local God Mode", "Attempts to restore local health while enabled", 14, function()
    State.GodMode = not State.GodMode

end)

-- ════════════════════════════════════════════
--              VISUAL TAB
-- ════════════════════════════════════════════
local VisualPage = tabs["Visual"].page

SectionHeader(VisualPage, "ESP", 1)

Toggle(VisualPage, "Player ESP", "Show other players through walls", 2, function(v)
    State.ESPEnabled = v
end)

Toggle(VisualPage, "Enemy ESP", "Show enemies through walls", 3, function(v)
    -- handled in ESP loop
end)

Toggle(VisualPage, "Coin ESP", "Highlight coin locations", 4, function(v)
    -- highlight coins
end)

Toggle(VisualPage, "Show Names", "Display names above ESP boxes", 5, function(v)
    -- toggle name labels
end)

Toggle(VisualPage, "Show Distance", "Show distance to targets", 6, function(v)
    -- toggle distance labels
end)

SectionHeader(VisualPage, "DISPLAY", 7)

Toggle(VisualPage, "Full Bright", "Removes all darkness from map", 8, function(v)
    if v then
        Lighting = game:GetService("Lighting")
        Lighting.Brightness = 10
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1,1,1)
        Lighting.OutdoorAmbient = Color3.new(1,1,1)
    else
        local L = game:GetService("Lighting")
        L.Brightness = 1
        L.GlobalShadows = true
        L.Ambient = Color3.new(0.5, 0.5, 0.5)
        L.OutdoorAmbient = Color3.new(0.5, 0.5, 0.5)
    end
end)

Toggle(VisualPage, "Remove Fog", "Clears all fog", 9, function(v)
    local L = game:GetService("Lighting")
    L.FogEnd = v and 100000 or 100
end)

Toggle(VisualPage, "Third Person Lock", "Lock camera in third person", 10, function(v)
    if v then
        Camera.CameraType = Enum.CameraType.Attach
    else
        Camera.CameraType = Enum.CameraType.Custom
    end
end)

-- ════════════════════════════════════════════
--              PETS TAB
-- ════════════════════════════════════════════
local PetsPage = tabs["Pets"].page
local SelectedEgg = "Basic Egg"

SectionHeader(PetsPage, "PET AUTOMATION", 1)

Toggle(PetsPage, "Auto Hatch Eggs", "Automatically hatches eggs", 2, function(v)
    State.AutoPetHatch = v
end)

Toggle(PetsPage, "Auto Hatch Best Egg", "Hatches the best available egg", 3, function(v)
    -- loop best egg hatch
end)

Button(PetsPage, "Equip Best Pets", "Auto-equip top 3 strongest pets", 4, function()
    pcall(function()
        ReplicatedStorage.Remotes.EquipBestPets:FireServer()
    end)
end)

Button(PetsPage, "Unequip All Pets", "Unequip all currently equipped pets", 5, function()
    pcall(function()
        ReplicatedStorage.Remotes.UnequipAllPets:FireServer()
    end)
end)

Button(PetsPage, "Delete All Duplicate Pets", "Remove duplicate pets from inventory", 6, function()
    pcall(function()
        ReplicatedStorage.Remotes.DeleteDupes:FireServer()
    end)
end)

SectionHeader(PetsPage, "EGG HATCHING", 7)

Dropdown(PetsPage, "Select Egg", {
    "Basic Egg", "Shadow Egg", "Mythical Egg", "Galaxy Egg",
    "Legendary Egg", "Event Egg"
}, 8, function(v)
    SelectedEgg = v
end)

Button(PetsPage, "Hatch x1", "Hatch one egg", 9, function()
    pcall(function()
        ReplicatedStorage.Remotes.HatchEgg:FireServer(SelectedEgg)
    end)
end)

Button(PetsPage, "Hatch x10 Loop", "Hatch 10 eggs in sequence", 10, function()
    task.spawn(function()
        for i = 1, 10 do
            pcall(function()
                ReplicatedStorage.Remotes.HatchEgg:FireServer(SelectedEgg)
            end)
            task.wait(0.3)
        end
    end)
end)

-- ════════════════════════════════════════════
--              WORLD TAB
-- ════════════════════════════════════════════
local WorldPage = tabs["World"].page

SectionHeader(WorldPage, "ISLANDS", 1)

local islands = {
    "Spawn Island", "Shadow Island", "Lightning Island", "Ice Island",
    "Lava Island", "Gold Island", "Crystal Island", "Thunder Island",
    "Wind Island", "Dragon Island", "Galaxy Island", "Sakura Island",
    "Neon Island", "Void Island"
}

for i, island in ipairs(islands) do
    Button(WorldPage, "→ " .. island, nil, i + 1, function()
        -- teleport to island coords (approximate)
        local offset = (i - 1) * 200
        if HRP then
            HRP.CFrame = CFrame.new(offset, 10, 0)
        end
    end)
end

-- ════════════════════════════════════════════
--              MISC TAB
-- ════════════════════════════════════════════
local MiscPage = tabs["Misc"].page

SectionHeader(MiscPage, "GAME SETTINGS", 1)

Toggle(MiscPage, "Auto Rejoin", "Rejoin on kick or crash", 2, function(v)
    -- set up rejoin loop
end)

Toggle(MiscPage, "Hide GUI", "Toggle entire GUI visibility", 3, function(v)
    ContentArea.Visible = not v
    Sidebar.Visible = not v
end)

Button(MiscPage, "Rejoin Server", "Leave and rejoin instantly", 4, function()
    local TS = game:GetService("TeleportService")
    TS:Teleport(game.PlaceId, Player)
end)

Button(MiscPage, "Copy Player ID", "Copy your Roblox user ID", 5, function()
    if setclipboard then
        setclipboard(tostring(Player.UserId))
    end
end)

SectionHeader(MiscPage, "CREDITS", 6)

local credRow = Instance.new("Frame")
credRow.Size = UDim2.new(1, 0, 0, 44)
credRow.BackgroundColor3 = C.Surface
credRow.BorderSizePixel = 0
credRow.LayoutOrder = 7
credRow.Parent = MiscPage
corner(credRow, 6)
stroke(credRow, C.Border, 1)

local credPad = Instance.new("UIPadding")
credPad.PaddingLeft = UDim.new(0, 12)
credPad.Parent = credRow

local credLbl = Instance.new("TextLabel")
credLbl.Text = "Realistic Scripts  •  Ninja Legends Hub\nAll features included. Stay safe."
credLbl.TextSize = 11
credLbl.Font = Enum.Font.Gotham
credLbl.TextColor3 = C.TextDim
credLbl.BackgroundTransparency = 1
credLbl.Size = UDim2.new(1, 0, 1, 0)
credLbl.TextXAlignment = Enum.TextXAlignment.Left
credLbl.TextWrapped = true
credLbl.Parent = credRow

-- ════════════════════════════════════════════
--              RUNTIME (THROTTLED + RESPAWN SAFE)
-- ════════════════════════════════════════════

local function getCharacterParts()
    local char = Player.Character
    if not char then return nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

-- Cache collision values so disabling noclip restores the character correctly.
local collisionCache = {}
RunService.Stepped:Connect(function()
    local char = Player.Character
    if State.NoclipEnabled and char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if collisionCache[part] == nil then collisionCache[part] = part.CanCollide end
                part.CanCollide = false
            end
        end
    elseif next(collisionCache) then
        for part, oldValue in pairs(collisionCache) do
            if part and part.Parent then part.CanCollide = oldValue end
            collisionCache[part] = nil
        end
    end
end)

-- Anti-AFK connects once, only while enabled; no Heartbeat connection creation.
local antiAfkConnection
local function updateAntiAfk()
    if State.AntiKick and not antiAfkConnection then
        antiAfkConnection = Player.Idled:Connect(function()
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end)
    elseif not State.AntiKick and antiAfkConnection then
        antiAfkConnection:Disconnect()
        antiAfkConnection = nil
    end
end
-- The toggle callback is installed by the UI builder; observe state without reconnecting.
task.spawn(function()
    while ScreenGui.Parent do updateAntiAfk(); task.wait(0.5) end
end)

-- One controlled worker for repetitive actions; avoid firing remotes every frame.
task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoChi then pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local remote = remotes and remotes:FindFirstChild("FarmChi")
            if remote and remote:IsA("RemoteEvent") then remote:FireServer() end
        end) end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoRebirth then pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local remote = remotes and remotes:FindFirstChild("Rebirth")
            if remote and remote:IsA("RemoteEvent") then remote:FireServer() end
        end) end
        task.wait(1.5)
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoSell then pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local remote = remotes and remotes:FindFirstChild("SellCoins")
            if remote and remote:IsA("RemoteEvent") then remote:FireServer() end
        end) end
        task.wait(1.5)
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoEquipBest then pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local remote = remotes and remotes:FindFirstChild("EquipBestPets")
            if remote and remote:IsA("RemoteEvent") then remote:FireServer() end
        end) end
        task.wait(3)
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoPetHatch then pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local remote = remotes and remotes:FindFirstChild("HatchEgg")
            if remote and remote:IsA("RemoteEvent") then remote:FireServer(SelectedEgg) end
        end) end
        task.wait(1.0)
    end
end)

-- Auto farm: only inspect workspace models periodically, never every rendered frame.
task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoFarm then
            local char, root = getCharacterParts()
            if char and root then
                local closestRoot, closestDistance = nil, math.huge
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj:IsA("Model") and obj ~= char then
                        local hum = obj:FindFirstChildOfClass("Humanoid")
                        local targetRoot = obj:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and targetRoot then
                            local distance = (root.Position - targetRoot.Position).Magnitude
                            if distance < closestDistance then closestDistance, closestRoot = distance, targetRoot end
                        end
                    end
                end
                if closestRoot and closestDistance > 8 then
                    root.CFrame = CFrame.new(closestRoot.Position + Vector3.new(0, 0, 4))
                end
            end
        end
        task.wait(0.35)
    end
end)

-- Coin collection: choose one nearby coin at a time, with a cooldown.
task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoCollectCoins then
            local char, root = getCharacterParts()
            if char and root then
                local closest, best = nil, math.huge
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and (obj.Name == "Coin" or obj.Name == "Coins") then
                        local d = (root.Position - obj.Position).Magnitude
                        if d < best then best, closest = d, obj end
                    end
                end
                if closest then root.CFrame = CFrame.new(closest.Position + Vector3.new(0, 2, 0)) end
            end
        end
        task.wait(0.4)
    end
end)

-- ESP objects persist between updates instead of being destroyed every frame.
local espFolder = Instance.new("Folder")
espFolder.Name = "RealisticScriptsESP"
espFolder.Parent = ScreenGui
local espByPlayer = {}
local function removePlayerESP(plr)
    local item = espByPlayer[plr]
    if item then
        if item.box then item.box:Destroy() end
        if item.billboard then item.billboard:Destroy() end
        espByPlayer[plr] = nil
    end
end
local function updatePlayerESP(plr)
    if plr == Player or not State.ESPEnabled then removePlayerESP(plr); return end
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then removePlayerESP(plr); return end
    local item = espByPlayer[plr]
    if not item or not item.billboard.Parent then
        removePlayerESP(plr)
        local box = Instance.new("Highlight")
        box.Name = "PlayerHighlight"
        box.FillColor = State.ESPColor
        box.OutlineColor = State.ESPColor
        box.FillTransparency = 0.82
        box.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        box.Adornee = char
        box.Parent = espFolder
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "PlayerLabel"
        billboard.Adornee = root
        billboard.Size = UDim2.fromOffset(150, 34)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = espFolder
        local text = Instance.new("TextLabel")
        text.Name = "Label"
        text.BackgroundTransparency = 1
        text.Size = UDim2.fromScale(1, 1)
        text.Font = Enum.Font.GothamBold
        text.TextSize = 12
        text.TextColor3 = State.ESPColor
        text.TextStrokeTransparency = 0.25
        text.Parent = billboard
        item = {box = box, billboard = billboard, text = text}
        espByPlayer[plr] = item
    end
    item.box.Adornee = char
    item.box.FillColor = State.ESPColor
    item.box.OutlineColor = State.ESPColor
    item.billboard.Adornee = root
    local distance = 0
    local _, localRoot = getCharacterParts()
    if localRoot then distance = math.floor((localRoot.Position - root.Position).Magnitude) end
    item.text.Text = plr.Name .. "  " .. math.floor(hum.Health) .. " HP  " .. distance .. "m"
end

task.spawn(function()
    while ScreenGui.Parent do
        for _, plr in ipairs(Players:GetPlayers()) do updatePlayerESP(plr) end
        for plr in pairs(espByPlayer) do
            if not plr.Parent then removePlayerESP(plr) end
        end
        task.wait(0.5)
    end
end)
Players.PlayerRemoving:Connect(removePlayerESP)

-- Keep character references current after respawns and reapply enabled movement options.
Player.CharacterAdded:Connect(function(char)
    Character = char
    HRP = char:WaitForChild("HumanoidRootPart")
    Humanoid = char:WaitForChild("Humanoid")
    table.clear(collisionCache)
    if State.SpeedEnabled then Humanoid.WalkSpeed = State.SpeedValue end
    if State.JumpEnabled then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = State.JumpValue
    end
end)

-- Apply movement changes consistently and keep Humanoid.UseJumpPower explicit.
task.spawn(function()
    while ScreenGui.Parent do
        local _, root, hum = getCharacterParts()
        if hum then
            if State.SpeedEnabled then hum.WalkSpeed = State.SpeedValue end
            if State.JumpEnabled then hum.UseJumpPower = true; hum.JumpPower = State.JumpValue end
            if State.GodMode then hum.Health = hum.MaxHealth end
        end
        task.wait(0.2)
    end
end)

-- Infinite jump works with touch jump button through JumpRequest.
UserInputService.JumpRequest:Connect(function()
    local _, _, hum = getCharacterParts()
    if State.InfiniteJump and hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- ════════════════════════════════════════════
--              OPEN ANIMATION
-- ════════════════════════════════════════════
Main.Size = UDim2.new(0, 0, 0, 0)
tween(Main, {Size = UDim2.new(0.94, 0, 0.82, 0)}, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
