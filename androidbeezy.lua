--============================================================
-- NINJA LEGENDS | REALISTIC SCRIPTS - BEEZY CUSTOM EDITION
-- Custom animated, draggable, touch-friendly interface
--============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Remove an older copy
local old = PlayerGui:FindFirstChild("BeezyCustomUI")
if old then old:Destroy() end

--============================================================
-- CONFIG
--============================================================
local Config = {
    AutoSwing = false, SwingSpeed = 0.1,
    AutoFarm = false, FarmRange = 50,
    AutoCollect = false, CollectRange = 100,
    AutoUpgrade = false, AutoBuy = false, AutoEquip = false,
    AutoSell = false, SellDelay = 5,
    AutoRebirth = false, AutoAscend = false, AutoRank = false,
    KillAura = false, AuraRange = 25, BringEnemies = false,
    WalkSpeed = false, SpeedVal = 60,
    JumpPower = false, JumpVal = 100,
    Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    AntiAfk = true, Fullbright = false,
    ChestESP = false, EnemyESP = false, OrbESP = false
}

local function getCharacter()
    return LocalPlayer.Character
end

local function getHumanoid()
    local character = getCharacter()
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local character = getCharacter()
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getSword()
    local character = getCharacter()
    if not character then return nil end
    for _, item in ipairs(character:GetChildren()) do
        if item:IsA("Tool") then return item end
    end
    return nil
end

--============================================================
-- REMOTES
--============================================================
local RemoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
    or ReplicatedStorage:FindFirstChild("Events")
    or ReplicatedStorage:FindFirstChild("RemoteEvents")
    or ReplicatedStorage

local function findRemote(...)
    local names = {...}
    for _, name in ipairs(names) do
        for _, obj in ipairs(RemoteFolder:GetDescendants()) do
            if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction"))
                and obj.Name:lower():find(name:lower(), 1, true) then
                return obj
            end
        end
    end
    return nil
end

local Remotes = {
    Swing = findRemote("Swing", "Click", "Attack"),
    Buy = findRemote("BuySword", "Buy"),
    Equip = findRemote("EquipSword", "Equip"),
    Upgrade = findRemote("UpgradeSword", "Upgrade"),
    Sell = findRemote("SellSword", "Sell"),
    Rebirth = findRemote("Rebirth"),
    Ascend = findRemote("Ascend"),
    Rank = findRemote("Rank")
}

local function fireRemote(remote, ...)
    if not remote then return end
    pcall(function()
        if remote:IsA("RemoteEvent") then
            remote:FireServer(...)
        else
            remote:InvokeServer(...)
        end
    end)
end

local function clickGuiButton(guiName, buttonName)
    local gui = PlayerGui:FindFirstChild(guiName, true)
    local button = gui and gui:FindFirstChild(buttonName, true)
    if button and button:IsA("TextButton") then
        pcall(function() button:Activate() end)
    end
end

--============================================================
-- CUSTOM UI THEME / HELPERS
--============================================================
local Theme = {
    Background = Color3.fromRGB(13, 15, 24),
    Panel = Color3.fromRGB(20, 23, 35),
    Panel2 = Color3.fromRGB(27, 31, 46),
    Element = Color3.fromRGB(31, 36, 53),
    Accent = Color3.fromRGB(133, 92, 255),
    Accent2 = Color3.fromRGB(67, 167, 255),
    Text = Color3.fromRGB(242, 244, 255),
    Muted = Color3.fromRGB(145, 153, 177),
    Green = Color3.fromRGB(75, 210, 145),
    Red = Color3.fromRGB(255, 105, 120)
}

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

local function stroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Accent
    s.Transparency = transparency or 0.7
    s.Thickness = thickness or 1
    s.Parent = parent
    return s
end

local function tween(object, properties, duration)
    local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local t = TweenService:Create(object, info, properties)
    t:Play()
    return t
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local ScreenGui = make("ScreenGui", {
    Name = "BeezyCustomUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(690, 455),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)
corner(Main, 16)
stroke(Main, Theme.Accent, 0.42, 1.3)

-- Responsive sizing for phones and tablets
local function resizeUI()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local width = math.clamp(viewport.X - 24, 276, 690)
    local height = math.clamp(viewport.Y - 64, 330, 455)
    Main.Size = UDim2.fromOffset(width, height)

    -- Narrow navigation rail on phones leaves more room for controls.
    local railWidth = viewport.X < 500 and 88 or 142
    Sidebar.Size = UDim2.new(0, railWidth, 1, -24)
    Content.Position = UDim2.new(0, railWidth + 24, 0, 12)
    Content.Size = UDim2.new(1, -(railWidth + 36), 1, -24)
end
resizeUI()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeUI)
end

-- Header
local Header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)
corner(Header, 16)

local HeaderCover = make("Frame", {
    Position = UDim2.new(0, 0, 1, -15),
    Size = UDim2.new(1, 0, 0, 15),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Header)

local AccentBar = make("Frame", {
    Position = UDim2.new(0, 18, 0, 13),
    Size = UDim2.fromOffset(4, 32),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0
}, Header)
corner(AccentBar, 4)

make("TextLabel", {
    Position = UDim2.new(0, 32, 0, 8),
    Size = UDim2.new(0.7, -32, 0, 25),
    BackgroundTransparency = 1,
    Text = "BEEZY  /  NINJA LEGENDS",
    TextColor3 = Theme.Text,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

make("TextLabel", {
    Position = UDim2.new(0, 32, 0, 31),
    Size = UDim2.new(0.7, -32, 0, 16),
    BackgroundTransparency = 1,
    Text = "CUSTOM EDITION  •  MOBILE OPTIMIZED",
    TextColor3 = Theme.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Minimize = make("TextButton", {
    Name = "Minimize",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -15, 0.5, 0),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Theme.Element,
    Text = "—",
    TextColor3 = Theme.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
corner(Minimize, 9)

-- Main content and navigation
local Body = make("Frame", {
    Position = UDim2.new(0, 0, 0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1
}, Main)

local Sidebar = make("Frame", {
    Position = UDim2.fromOffset(12, 12),
    Size = UDim2.new(0, 142, 1, -24),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Body)
corner(Sidebar, 12)

make("TextLabel", {
    Position = UDim2.new(0, 14, 0, 12),
    Size = UDim2.new(1, -28, 0, 20),
    BackgroundTransparency = 1,
    Text = "NAVIGATION",
    TextColor3 = Theme.Muted,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

local NavList = make("Frame", {
    Position = UDim2.new(0, 8, 0, 42),
    Size = UDim2.new(1, -16, 1, -50),
    BackgroundTransparency = 1
}, Sidebar)
make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, NavList)

local Content = make("Frame", {
    Position = UDim2.new(0, 166, 0, 12),
    Size = UDim2.new(1, -178, 1, -24),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Body)
corner(Content, 12)

local PageTitle = make("TextLabel", {
    Position = UDim2.new(0, 18, 0, 12),
    Size = UDim2.new(1, -36, 0, 25),
    BackgroundTransparency = 1,
    Text = "Farming",
    TextColor3 = Theme.Text,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageSubtitle = make("TextLabel", {
    Position = UDim2.new(0, 18, 0, 36),
    Size = UDim2.new(1, -36, 0, 16),
    BackgroundTransparency = 1,
    Text = "Configure your farming features",
    TextColor3 = Theme.Muted,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageHolder = make("Frame", {
    Position = UDim2.new(0, 12, 0, 62),
    Size = UDim2.new(1, -24, 1, -74),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, Content)

local Pages = {}
local CurrentPage = nil
local NavButtons = {}

local function createPage(name, subtitle)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, PageHolder)

    make("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = {Frame = page, Subtitle = subtitle}
    return page
end

local function showPage(name)
    if not Pages[name] then return end
    if CurrentPage then
        Pages[CurrentPage].Frame.Visible = false
    end
    CurrentPage = name
    Pages[name].Frame.Visible = true
    PageTitle.Text = name
    PageSubtitle.Text = Pages[name].Subtitle
    for pageName, button in pairs(NavButtons) do
        local selected = pageName == name
        tween(button, {
            BackgroundColor3 = selected and Theme.Accent or Theme.Element,
            TextColor3 = selected and Color3.new(1, 1, 1) or Theme.Muted
        }, 0.16)
    end
end

local function addNav(name, iconText)
    local button = make("TextButton", {
        Name = name .. "Nav",
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.Element,
        Text = iconText .. "   " .. name,
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false
    }, NavList)
    corner(button, 9)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 11)
    }, button)
    button.MouseButton1Click:Connect(function() showPage(name) end)
    NavButtons[name] = button
end

local function section(parent, title)
    local holder = make("Frame", {
        Size = UDim2.new(1, -2, 0, 27),
        BackgroundTransparency = 1
    }, parent)
    make("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = string.upper(title),
        TextColor3 = Theme.Accent2,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, holder)
end

local function addToggle(parent, label, description, key, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 55),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0
    }, parent)
    corner(row, 9)

    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 7),
        Size = UDim2.new(1, -75, 0, 20),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 28),
        Size = UDim2.new(1, -75, 0, 16),
        BackgroundTransparency = 1,
        Text = description or "",
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, row)

    local toggle = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(42, 23),
        BackgroundColor3 = Config[key] and Theme.Accent or Color3.fromRGB(63, 68, 84),
        Text = "",
        AutoButtonColor = false
    }, row)
    corner(toggle, 12)

    local knob = make("Frame", {
        Position = Config[key] and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0
    }, toggle)
    corner(knob, 10)

    local function update()
        local enabled = Config[key]
        tween(toggle, {BackgroundColor3 = enabled and Theme.Accent or Color3.fromRGB(63, 68, 84)}, 0.16)
        tween(knob, {Position = enabled and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8)}, 0.16)
    end

    toggle.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        update()
        if callback then callback(Config[key]) end
    end)
end

local function addSlider(parent, label, description, key, minValue, maxValue, decimals)
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 66),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0
    }, parent)
    corner(row, 9)

    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 6),
        Size = UDim2.new(1, -75, 0, 19),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 25),
        Size = UDim2.new(1, -24, 0, 13),
        BackgroundTransparency = 1,
        Text = description or "",
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local valueLabel = make("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 7),
        Size = UDim2.fromOffset(55, 18),
        BackgroundTransparency = 1,
        Text = tostring(Config[key]),
        TextColor3 = Theme.Accent2,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right
    }, row)

    local bar = make("Frame", {
        Position = UDim2.new(0, 12, 1, -15),
        Size = UDim2.new(1, -24, 0, 5),
        BackgroundColor3 = Color3.fromRGB(59, 64, 82),
        BorderSizePixel = 0
    }, row)
    corner(bar, 5)

    local ratio = math.clamp((Config[key] - minValue) / (maxValue - minValue), 0, 1)
    local fill = make("Frame", {
        Size = UDim2.new(ratio, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0
    }, bar)
    corner(fill, 5)

    local dragging = false
    local function setFromX(x)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local pct = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        local value = minValue + (maxValue - minValue) * pct
        if decimals then
            local mult = 10 ^ decimals
            value = math.floor(value * mult + 0.5) / mult
        else
            value = math.floor(value + 0.5)
        end
        Config[key] = value
        valueLabel.Text = tostring(value)
        tween(fill, {Size = UDim2.new(pct, 0, 1, 0)}, 0.06)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function addButton(parent, label, description, callback)
    local button = make("TextButton", {
        Size = UDim2.new(1, -2, 0, 48),
        BackgroundColor3 = Theme.Element,
        Text = "",
        AutoButtonColor = false
    }, parent)
    corner(button, 9)
    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 6),
        Size = UDim2.new(1, -24, 0, 19),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)
    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 25),
        Size = UDim2.new(1, -24, 0, 14),
        BackgroundTransparency = 1,
        Text = description or "Tap to execute",
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)
    button.MouseButton1Click:Connect(function()
        tween(button, {BackgroundColor3 = Theme.Accent}, 0.1)
        task.delay(0.12, function()
            if button.Parent then tween(button, {BackgroundColor3 = Theme.Element}, 0.2) end
        end)
        if callback then callback() end
    end)
end

-- Create pages and navigation
local farmPage = createPage("Farming", "Auto swing, farm enemies, and collect drops")
local autoPage = createPage("Automation", "Automate swords, upgrades, ranks, and rebirths")
local combatPage = createPage("Combat", "Combat utilities and enemy controls")
local playerPage = createPage("Player", "Movement, flight, and character settings")
local visualPage = createPage("Visuals", "ESP overlays and lighting options")
local tpPage = createPage("Teleports", "Quick travel to islands and chests")

addNav("Farming", "⚔")
addNav("Automation", "↻")
addNav("Combat", "✦")
addNav("Player", "➤")
addNav("Visuals", "◉")
addNav("Teleports", "⌖")

--============================================================
-- FARMING PAGE
--============================================================
section(farmPage, "Combat farming")
addToggle(farmPage, "Auto Swing", "Automatically activates your equipped sword", "AutoSwing")
addSlider(farmPage, "Swing Speed", "Seconds between swings (lower is faster)", "SwingSpeed", 0.03, 1, 2)
addToggle(farmPage, "Auto Farm", "Moves to the nearest living NPC in range", "AutoFarm")
addSlider(farmPage, "Farm Range", "Maximum enemy scan distance", "FarmRange", 10, 250)
addToggle(farmPage, "Auto Collect", "Moves to nearby orbs and coins", "AutoCollect")
addSlider(farmPage, "Collect Range", "Maximum collection scan distance", "CollectRange", 10, 300)

--============================================================
-- AUTOMATION PAGE
--============================================================
section(autoPage, "Swords and progression")
addToggle(autoPage, "Auto Upgrade", "Attempts to upgrade your sword", "AutoUpgrade")
addToggle(autoPage, "Auto Buy", "Attempts to buy the next sword", "AutoBuy")
addToggle(autoPage, "Auto Equip", "Attempts to equip your best sword", "AutoEquip")
addToggle(autoPage, "Auto Rank", "Attempts to rank up", "AutoRank")
addToggle(autoPage, "Auto Rebirth", "Attempts to rebirth", "AutoRebirth")
addToggle(autoPage, "Auto Ascend", "Attempts to ascend", "AutoAscend")
addToggle(autoPage, "Auto Sell", "Sells periodically", "AutoSell")
addSlider(autoPage, "Sell Delay", "Seconds between sell attempts", "SellDelay", 1, 30)

--============================================================
-- COMBAT PAGE
--============================================================
section(combatPage, "Enemy controls")
addToggle(combatPage, "Kill Aura", "Attempts local NPC damage within range", "KillAura")
addSlider(combatPage, "Aura Range", "NPC detection radius", "AuraRange", 5, 100)
addToggle(combatPage, "Bring Enemies", "Moves nearby NPCs toward your character", "BringEnemies")

--============================================================
-- PLAYER PAGE
--============================================================
section(playerPage, "Movement")
addToggle(playerPage, "Speed Hack", "Applies custom WalkSpeed", "WalkSpeed")
addSlider(playerPage, "Speed Value", "WalkSpeed amount", "SpeedVal", 16, 200)
addToggle(playerPage, "Jump Power", "Applies custom jump power", "JumpPower")
addSlider(playerPage, "Jump Value", "JumpPower amount", "JumpVal", 50, 300)
addToggle(playerPage, "Fly (Touch)", "Use joystick and the on-screen up/down buttons", "Fly")
addSlider(playerPage, "Fly Speed", "Flight movement speed", "FlySpeed", 20, 200)
addToggle(playerPage, "Noclip", "Disables character-part collisions", "Noclip")
addToggle(playerPage, "Infinite Jump", "Allows repeated mid-air jump requests", "InfJump")
addToggle(playerPage, "Anti-AFK", "Attempts to prevent idle timeout", "AntiAfk")

--============================================================
-- VISUALS PAGE
--============================================================
section(visualPage, "ESP and lighting")
addToggle(visualPage, "Chest ESP", "Labels chest-like parts", "ChestESP")
addToggle(visualPage, "Enemy ESP", "Labels NPC models", "EnemyESP")
addToggle(visualPage, "Orb ESP", "Labels orb and coin parts", "OrbESP")
addToggle(visualPage, "Fullbright", "Brightens the game environment", "Fullbright")

--============================================================
-- TELEPORT PAGE
--============================================================
section(tpPage, "Island teleports")
local function teleportToIsland(islandName)
    local root = getRoot()
    if not root then return end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find(islandName:lower(), 1, true) then
            pcall(function() root.CFrame = obj.CFrame + Vector3.new(0, 5, 0) end)
            return
        end
    end
end

local Islands = {"Spawn", "Dojo", "Island1", "Island2", "Island3", "Island4",
    "Mystic", "Legendary", "Ancient", "Divine", "Void"}
for _, island in ipairs(Islands) do
    addButton(tpPage, "Teleport: " .. island, "Finds a matching island part", function()
        teleportToIsland(island)
    end)
end
addButton(tpPage, "Teleport to Random Chest", "Finds the first chest-like part", function()
    local root = getRoot()
    if not root then return end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("chest", 1, true) then
            pcall(function() root.CFrame = obj.CFrame + Vector3.new(0, 3, 0) end)
            break
        end
    end
end)

showPage("Farming")

--============================================================
-- DRAGGING (MOUSE + TOUCH)
--============================================================
local dragging = false
local dragInput
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Minimize to a small reopen button
local MiniButton = make("TextButton", {
    Name = "BeezyReopen",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 12, 0.5, 0),
    Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = Theme.Accent,
    Text = "B",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 20,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false
}, ScreenGui)
corner(MiniButton, 14)
stroke(MiniButton, Theme.Accent2, 0.2, 1)

Minimize.MouseButton1Click:Connect(function()
    tween(Main, {Size = UDim2.fromOffset(0, 0)}, 0.18)
    task.delay(0.19, function()
        Main.Visible = false
        Main.Size = UDim2.fromOffset(690, 455)
        resizeUI()
        MiniButton.Visible = true
    end)
end)

MiniButton.MouseButton1Click:Connect(function()
    MiniButton.Visible = false
    Main.Visible = true
    Main.Size = UDim2.fromOffset(0, 0)
    resizeUI()
    tween(Main, {Size = Main.Size}, 0.22)
end)

--============================================================
-- ESP (BillboardGui; no Drawing API)
--============================================================
local ESPObjects = {}

local function clearESP()
    for _, gui in ipairs(ESPObjects) do
        if gui and gui.Parent then gui:Destroy() end
    end
    table.clear(ESPObjects)
end

local function addESP(target, text, color)
    if not target or not target.Parent then return end
    local adornee = target:IsA("Model")
        and (target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart)
        or target
    if not adornee or not adornee:IsA("BasePart") then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BeezyESP"
    billboard.Adornee = adornee
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.fromOffset(120, 26)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.MaxDistance = 180
    billboard.Parent = PlayerGui

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.25
    label.TextScaled = true
    label.Parent = billboard
    table.insert(ESPObjects, billboard)
end

local function refreshESP()
    clearESP()
    if not (Config.ChestESP or Config.EnemyESP or Config.OrbESP) then return end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if Config.EnemyESP and obj:IsA("Model")
            and obj:FindFirstChildOfClass("Humanoid")
            and obj:FindFirstChild("HumanoidRootPart")
            and not Players:GetPlayerFromCharacter(obj) then
            addESP(obj, obj.Name, Color3.fromRGB(255, 100, 115))
        elseif Config.ChestESP and obj:IsA("BasePart")
            and obj.Name:lower():find("chest", 1, true) then
            addESP(obj, "CHEST", Color3.fromRGB(255, 220, 90))
        elseif Config.OrbESP and obj:IsA("BasePart")
            and (obj.Name:lower():find("orb", 1, true) or obj.Name:lower():find("coin", 1, true)) then
            addESP(obj, "ORB", Color3.fromRGB(80, 210, 255))
        end
    end
end

-- Refresh ESP when its toggles change
for _, key in ipairs({"ChestESP", "EnemyESP", "OrbESP"}) do
    -- UI toggles update Config directly; periodic refresh handles changes.
end

--============================================================
-- GAME LOOPS
--============================================================
local lastSwing, lastSell = 0, 0
local lastFarmScan, lastCollectScan, lastCombatScan = 0, 0, 0
local lastESPRefresh = 0
local flyVelocity
local flyUpHeld, flyDownHeld = false, false
local originalCollisions = {}
local originalLighting = nil

RunService.RenderStepped:Connect(function()
    local root = getRoot()
    local humanoid = getHumanoid()

    if Config.AutoSwing and tick() - lastSwing >= Config.SwingSpeed then
        lastSwing = tick()
        local sword = getSword()
        if sword then
            pcall(function() sword:Activate() end)
            local event = sword:FindFirstChildWhichIsA("RemoteEvent")
            if event then pcall(function() event:FireServer() end) end
        end
        fireRemote(Remotes.Swing)
    end

    if Config.AutoFarm and root and tick() - lastFarmScan >= 0.3 then
        lastFarmScan = tick()
        local closest, closestDistance = nil, Config.FarmRange
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") then
                local npcHumanoid = obj:FindFirstChildOfClass("Humanoid")
                if npcHumanoid and npcHumanoid.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                    local distance = (root.Position - obj.HumanoidRootPart.Position).Magnitude
                    if distance < closestDistance then
                        closestDistance = distance
                        closest = obj
                    end
                end
            end
        end
        if closest then
            pcall(function() root.CFrame = closest.HumanoidRootPart.CFrame end)
            if not Config.AutoSwing then
                local sword = getSword()
                if sword then pcall(function() sword:Activate() end) end
                fireRemote(Remotes.Swing)
            end
        end
    end

    if Config.AutoCollect and root and tick() - lastCollectScan >= 0.4 then
        lastCollectScan = tick()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart")
                and (obj.Name:lower():find("orb", 1, true) or obj.Name:lower():find("coin", 1, true))
                and (root.Position - obj.Position).Magnitude <= Config.CollectRange then
                pcall(function() root.CFrame = obj.CFrame end)
            end
        end
    end

    if (Config.KillAura or Config.BringEnemies) and root and tick() - lastCombatScan >= 0.3 then
        lastCombatScan = tick()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") then
                local npcHumanoid = obj:FindFirstChildOfClass("Humanoid")
                if npcHumanoid and npcHumanoid.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                    local distance = (root.Position - obj.HumanoidRootPart.Position).Magnitude
                    if Config.KillAura and distance <= Config.AuraRange then
                        pcall(function() npcHumanoid:TakeDamage(99999) end)
                    end
                    if Config.BringEnemies then
                        pcall(function()
                            obj.HumanoidRootPart.CFrame = root.CFrame + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))
                        end)
                    end
                end
            end
        end
    end

    if Config.Fly and root and humanoid then
        if not flyVelocity or not flyVelocity.Parent then
            flyVelocity = Instance.new("BodyVelocity")
            flyVelocity.Name = "BeezyFlyVelocity"
            flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            flyVelocity.P = 1e4
            flyVelocity.Parent = root
        end
        local vertical = (flyUpHeld and 1 or 0) - (flyDownHeld and 1 or 0)
        flyVelocity.Velocity = humanoid.MoveDirection * Config.FlySpeed + Vector3.new(0, vertical * Config.FlySpeed, 0)
    elseif flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end
end)

-- Automation and character state loop
task.spawn(function()
    while task.wait(0.5) do
        if Config.AutoUpgrade then fireRemote(Remotes.Upgrade); clickGuiButton("SwordsGui", "Upgrade") end
        if Config.AutoBuy then fireRemote(Remotes.Buy); clickGuiButton("SwordsGui", "Buy") end
        if Config.AutoEquip then fireRemote(Remotes.Equip); clickGuiButton("InventoryGui", "Equip") end
        if Config.AutoRebirth then fireRemote(Remotes.Rebirth); clickGuiButton("RebirthGui", "Rebirth") end
        if Config.AutoAscend then fireRemote(Remotes.Ascend); clickGuiButton("AscendGui", "Ascend") end
        if Config.AutoRank then fireRemote(Remotes.Rank); clickGuiButton("RanksGui", "RankUp") end

        if Config.AutoSell and tick() - lastSell >= Config.SellDelay then
            lastSell = tick()
            fireRemote(Remotes.Sell)
            clickGuiButton("SellGui", "SellAll")
        end

        local humanoid = getHumanoid()
        if humanoid then
            humanoid.WalkSpeed = Config.WalkSpeed and Config.SpeedVal or 16
            humanoid.UseJumpPower = true
            humanoid.JumpPower = Config.JumpPower and Config.JumpVal or 50
        end

        local character = getCharacter()
        if Config.Noclip and character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if originalCollisions[part] == nil then
                        originalCollisions[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        else
            for part, wasCollidable in pairs(originalCollisions) do
                if part and part.Parent then part.CanCollide = wasCollidable end
                originalCollisions[part] = nil
            end
        end

        if Config.Fullbright then
            if not originalLighting then
                originalLighting = {
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                    Brightness = Lighting.Brightness
                }
            end
            Lighting.Ambient = Color3.fromRGB(178, 178, 178)
            Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
            Lighting.Brightness = 2
        elseif originalLighting then
            Lighting.Ambient = originalLighting.Ambient
            Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
            Lighting.Brightness = originalLighting.Brightness
            originalLighting = nil
        end

        if tick() - lastESPRefresh >= 2 then
            lastESPRefresh = tick()
            refreshESP()
        end
    end
end)

-- Infinite jump
UserInputService.JumpRequest:Connect(function()
    if Config.InfJump then
        local humanoid = getHumanoid()
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    if Config.AntiAfk then
        pcall(function()
            local VirtualUser = game:GetService("VirtualUser")
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

--============================================================
-- MOBILE FLIGHT BUTTONS
--============================================================
local function makeFlightButton(name, text, yOffset, setter)
    local button = make("TextButton", {
        Name = name,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.55, yOffset),
        Size = UDim2.fromOffset(52, 52),
        BackgroundColor3 = Theme.Panel2,
        BackgroundTransparency = 0.08,
        Text = text,
        TextColor3 = Theme.Text,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        Visible = false,
        AutoButtonColor = false
    }, ScreenGui)
    corner(button, 14)
    stroke(button, Theme.Accent, 0.35, 1)

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            setter(true)
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            setter(false)
        end
    end)
    return button
end

local UpButton = makeFlightButton("FlyUp", "▲", -30, function(value) flyUpHeld = value end)
local DownButton = makeFlightButton("FlyDown", "▼", 30, function(value) flyDownHeld = value end)

task.spawn(function()
    while ScreenGui.Parent do
        local enabled = Config.Fly
        UpButton.Visible = enabled
        DownButton.Visible = enabled
        if not enabled then
            flyUpHeld, flyDownHeld = false, false
        end
        task.wait(0.12)
    end
end)

-- Character respawn cleanup
LocalPlayer.CharacterAdded:Connect(function()
    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end
    table.clear(originalCollisions)
    flyUpHeld, flyDownHeld = false, false
end)

-- Small entrance animation
local finalSize = Main.Size
Main.Size = UDim2.fromOffset(0, 0)
tween(Main, {Size = finalSize}, 0.28)

print("[Beezy] Custom mobile UI loaded.")
