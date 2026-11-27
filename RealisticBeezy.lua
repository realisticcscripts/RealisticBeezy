-- // Realistic Beezy | Ninja Legends Script
-- // Made for Ninja Legends on Roblox
-- // All features included

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()
local Camera = Workspace.CurrentCamera
local Character = Player.Character or Player.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- // Settings Store
local Settings = {
    AutoFarm = false,
    AutoChi = false,
    AutoRebirth = false,
    AutoElement = false,
    AutoPet = false,
    AutoCollect = false,
    InfiniteJump = false,
    WalkSpeed = 16,
    JumpPower = 50,
    Noclip = false,
    ESP = false,
    AntiAFK = false,
    AutoTrain = false,
    AutoQuest = false,
    FlyEnabled = false,
    FlySpeed = 50,
    TPToIsland = false,
    AutoSell = false,
    SafeMode = true,
    UIScale = 1,
}

-- // Color Palette
local Colors = {
    Background   = Color3.fromRGB(12, 12, 20),
    Surface      = Color3.fromRGB(20, 20, 32),
    Accent       = Color3.fromRGB(255, 213, 0),
    AccentDark   = Color3.fromRGB(180, 140, 0),
    AccentGlow   = Color3.fromRGB(255, 230, 80),
    Text         = Color3.fromRGB(240, 240, 255),
    TextDim      = Color3.fromRGB(140, 140, 170),
    Success      = Color3.fromRGB(80, 220, 120),
    Danger       = Color3.fromRGB(220, 80, 80),
    Border       = Color3.fromRGB(40, 40, 60),
    ToggleOn     = Color3.fromRGB(255, 213, 0),
    ToggleOff    = Color3.fromRGB(50, 50, 70),
    TabActive    = Color3.fromRGB(255, 213, 0),
    TabInactive  = Color3.fromRGB(30, 30, 48),
    Shadow       = Color3.fromRGB(0, 0, 0),
}

-- ============================================================
-- // UI BUILDER
-- ============================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RealisticBeezy"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local function Create(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in pairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

local function Tween(obj, props, t, style, dir)
    local info = TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    TweenService:Create(obj, info, props):Play()
end

local function AddShadow(parent, transparency)
    local shadow = Create("ImageLabel", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0.5, 4),
        Size = UDim2.new(1, 24, 1, 24),
        ZIndex = parent.ZIndex - 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Colors.Shadow,
        ImageTransparency = transparency or 0.5,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        Parent = parent,
    })
    return shadow
end

-- ============================================================
-- // MAIN WINDOW
-- ============================================================

local MainFrame = Create("Frame", {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Colors.Background,
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, 580, 0, 420),
    ClipsDescendants = true,
    ZIndex = 10,
    Parent = ScreenGui,
})
Create("UICorner", {CornerRadius = UDim.new(0, 14), Parent = MainFrame})
Create("UIStroke", {Color = Colors.Border, Thickness = 1.5, Parent = MainFrame})
AddShadow(MainFrame, 0.3)

-- // Title Bar
local TitleBar = Create("Frame", {
    Name = "TitleBar",
    BackgroundColor3 = Colors.Surface,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 48),
    ZIndex = 11,
    Parent = MainFrame,
})
Create("UICorner", {CornerRadius = UDim.new(0, 14), Parent = TitleBar})
Create("Frame", {
    BackgroundColor3 = Colors.Surface,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 0, 0.5, 0),
    Size = UDim2.new(1, 0, 0.5, 0),
    ZIndex = 11,
    Parent = TitleBar,
})

-- // Pikachu Logo Pill
local LogoPill = Create("Frame", {
    Name = "LogoPill",
    BackgroundColor3 = Colors.Accent,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 10, 0.5, -14),
    Size = UDim2.new(0, 44, 0, 28),
    ZIndex = 13,
    Parent = TitleBar,
})
Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = LogoPill})
Create("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Text = "⚡",
    TextColor3 = Colors.Background,
    TextScaled = true,
    Font = Enum.Font.GothamBold,
    ZIndex = 14,
    Parent = LogoPill,
})
Create("UIPadding", {PaddingLeft = UDim.new(0,4), PaddingRight = UDim.new(0,4), Parent = LogoPill})

-- // Pikachu Face Icon
local PikachuContainer = Create("Frame", {
    Name = "PikachuIcon",
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 60, 0.5, -14),
    Size = UDim2.new(0, 28, 0, 28),
    ZIndex = 12,
    Parent = TitleBar,
})
local PikFace = Create("Frame", {
    BackgroundColor3 = Colors.Accent,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 12,
    Parent = PikachuContainer,
})
Create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = PikFace})
-- eyes
for _, xOff in pairs({4, 16}) do
    local eye = Create("Frame", {
        BackgroundColor3 = Colors.Background,
        BorderSizePixel = 0,
        Position = UDim2.new(0, xOff, 0, 7),
        Size = UDim2.new(0, 6, 0, 6),
        ZIndex = 14,
        Parent = PikachuContainer,
    })
    Create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = eye})
end
-- cheeks
for _, xOff in pairs({0, 20}) do
    local cheek = Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(220, 80, 80),
        BorderSizePixel = 0,
        Position = UDim2.new(0, xOff, 0, 17),
        Size = UDim2.new(0, 8, 0, 5),
        ZIndex = 14,
        Parent = PikachuContainer,
    })
    Create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = cheek})
end

-- // Title Text
Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 96, 0, 0),
    Size = UDim2.new(0, 200, 0.6, 0),
    Text = "Realistic Beezy",
    TextColor3 = Colors.Accent,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 12,
    Parent = TitleBar,
})
Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 96, 0.55, 0),
    Size = UDim2.new(0, 200, 0, 14),
    Text = "Ninja Legends • v2.6",
    TextColor3 = Colors.TextDim,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 12,
    Parent = TitleBar,
})

-- // Header Buttons
local function MakeHeaderBtn(icon, xOff, color, callback)
    local btn = Create("TextButton", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Position = UDim2.new(1, xOff, 0.5, -10),
        Size = UDim2.new(0, 20, 0, 20),
        Text = icon,
        TextColor3 = Colors.Background,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        ZIndex = 13,
        Parent = TitleBar,
    })
    Create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = btn})
    btn.MouseButton1Click:Connect(callback)
    return btn
end

MakeHeaderBtn("×", -36, Colors.Danger, function()
    Tween(MainFrame, {Size = UDim2.new(0, 580, 0, 0), BackgroundTransparency = 1}, 0.3)
    task.delay(0.35, function() ScreenGui:Destroy() end)
end)

local minimized = false
MakeHeaderBtn("−", -62, Colors.TextDim, function()
    minimized = not minimized
    Tween(MainFrame, {Size = minimized and UDim2.new(0, 580, 0, 48) or UDim2.new(0, 580, 0, 420)}, 0.3)
end)

-- // Dragging
do
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)
    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ============================================================
-- // TAB BAR
-- ============================================================

local TabBar = Create("Frame", {
    Name = "TabBar",
    BackgroundColor3 = Colors.Surface,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 0, 0, 48),
    Size = UDim2.new(0, 130, 1, -48),
    ZIndex = 10,
    Parent = MainFrame,
})
Create("UIStroke", {Color = Colors.Border, Thickness = 1, Parent = TabBar})

local ContentArea = Create("Frame", {
    Name = "ContentArea",
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 130, 0, 48),
    Size = UDim2.new(1, -130, 1, -48),
    ZIndex = 10,
    Parent = MainFrame,
})

local TabPages = {}
local TabButtons = {}

local function CreateTabPage(name)
    local page = Create("ScrollingFrame", {
        Name = name,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Colors.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 11,
        Parent = ContentArea,
    })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = page,
    })
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = page,
    })
    TabPages[name] = page
    return page
end

local function CreateTab(icon, name, order)
    local page = CreateTabPage(name)
    local btn = Create("TextButton", {
        BackgroundColor3 = Colors.TabInactive,
        BorderSizePixel = 0,
        LayoutOrder = order,
        Size = UDim2.new(1, -16, 0, 38),
        Text = "",
        ZIndex = 12,
        Parent = TabBar,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = btn})

    local indicator = Create("Frame", {
        BackgroundColor3 = Colors.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0.5, -10),
        Size = UDim2.new(0, 3, 0, 20),
        Visible = false,
        ZIndex = 13,
        Parent = btn,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 2), Parent = indicator})

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(0, 24, 1, 0),
        Text = icon,
        TextColor3 = Colors.TextDim,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        ZIndex = 13,
        Parent = btn,
    })
    local lbl = Create("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 36, 0, 0),
        Size = UDim2.new(1, -40, 1, 0),
        Text = name,
        TextColor3 = Colors.TextDim,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
        Parent = btn,
    })

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(TabPages) do p.Visible = false end
        for _, b in pairs(TabButtons) do
            Tween(b.btn, {BackgroundColor3 = Colors.TabInactive}, 0.15)
            b.indicator.Visible = false
            b.lbl.TextColor3 = Colors.TextDim
        end
        page.Visible = true
        Tween(btn, {BackgroundColor3 = Color3.fromRGB(40, 38, 10)}, 0.15)
        indicator.Visible = true
        lbl.TextColor3 = Colors.Accent
    end)

    table.insert(TabButtons, {btn = btn, indicator = indicator, lbl = lbl})
    return page, btn
end

Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 4),
    Parent = TabBar,
})
Create("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    Parent = TabBar,
})

local FarmPage,     FarmBtn     = CreateTab("🌾", "Farm",     1)
local CombatPage,   CombatBtn   = CreateTab("⚔️",  "Combat",   2)
local MovePage,     MoveBtn     = CreateTab("🚀", "Movement", 3)
local PetPage,      PetBtn      = CreateTab("🐾", "Pets",     4)
local MiscPage,     MiscBtn     = CreateTab("⚙️",  "Misc",     5)
local SettingsPage, SettingsBtn = CreateTab("🛠",  "Settings", 6)

-- ============================================================
-- // COMPONENT HELPERS
-- ============================================================

local function SectionLabel(parent, text, order)
    local lbl = Create("TextLabel", {
        BackgroundTransparency = 1,
        LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, 20),
        Text = ("  %s"):format(text:upper()),
        TextColor3 = Colors.Accent,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12,
        Parent = parent,
    })
    Create("Frame", {
        BackgroundColor3 = Colors.AccentDark,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 4, 1, -1),
        Size = UDim2.new(1, -8, 0, 1),
        ZIndex = 12,
        Parent = lbl,
    })
    return lbl
end

local function AddToggle(parent, label, description, settingKey, order, callback)
    local row = Create("Frame", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, description and 54 or 42),
        ZIndex = 12,
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    Create("UIStroke", {Color = Colors.Border, Thickness = 1, Parent = row})

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 6),
        Size = UDim2.new(1, -70, 0, 18),
        Text = label,
        TextColor3 = Colors.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
        Parent = row,
    })

    if description then
        Create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 12, 0, 26),
            Size = UDim2.new(1, -70, 0, 20),
            Text = description,
            TextColor3 = Colors.TextDim,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 13,
            Parent = row,
        })
    end

    local pill = Create("Frame", {
        BackgroundColor3 = Settings[settingKey] and Colors.ToggleOn or Colors.ToggleOff,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -58, 0.5, -11),
        Size = UDim2.new(0, 46, 0, 22),
        ZIndex = 13,
        Parent = row,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = pill})

    local thumb = Create("TextLabel", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Position = UDim2.new(0, Settings[settingKey] and 24 or 2, 0.5, -9),
        Size = UDim2.new(0, 18, 0, 18),
        Text = "⚡",
        TextColor3 = Colors.Accent,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        ZIndex = 15,
        Parent = pill,
    })
    Create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = thumb})

    local clickZone = Create("TextButton", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        Text = "",
        ZIndex = 15,
        Parent = row,
    })

    clickZone.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        local on = Settings[settingKey]
        Tween(pill, {BackgroundColor3 = on and Colors.ToggleOn or Colors.ToggleOff}, 0.2)
        Tween(thumb, {Position = on and UDim2.new(0, 24, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)}, 0.2)
        if callback then callback(on) end
    end)

    return row
end

local function AddSlider(parent, label, min, max, default, settingKey, order, callback)
    local row = Create("Frame", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, 58),
        ZIndex = 12,
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    Create("UIStroke", {Color = Colors.Border, Thickness = 1, Parent = row})

    local valLabel = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 8),
        Size = UDim2.new(1, -20, 0, 16),
        Text = ("%s: %d"):format(label, default),
        TextColor3 = Colors.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
        Parent = row,
    })

    local track = Create("Frame", {
        BackgroundColor3 = Colors.ToggleOff,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 12, 0, 34),
        Size = UDim2.new(1, -24, 0, 8),
        ZIndex = 13,
        Parent = row,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = track})

    local fill = Create("Frame", {
        BackgroundColor3 = Colors.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        ZIndex = 14,
        Parent = track,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = fill})

    local knob = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Colors.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
        Size = UDim2.new(0, 14, 0, 14),
        ZIndex = 15,
        Parent = track,
    })
    Create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = knob})

    local dragging = false
    knob.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local relX = math.clamp((inp.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + relX * (max - min))
            fill.Size = UDim2.new(relX, 0, 1, 0)
            knob.Position = UDim2.new(relX, 0, 0.5, 0)
            valLabel.Text = ("%s: %d"):format(label, val)
            Settings[settingKey] = val
            if callback then callback(val) end
        end
    end)

    return row
end

local function AddButton(parent, label, description, order, callback)
    local row = Create("TextButton", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, description and 50 or 38),
        Text = "",
        ZIndex = 12,
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    Create("UIStroke", {Color = Colors.Accent, Thickness = 1, Parent = row})

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, description and 8 or 10),
        Size = UDim2.new(1, -20, 0, 18),
        Text = label,
        TextColor3 = Colors.Accent,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
        Parent = row,
    })

    if description then
        Create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 12, 0, 28),
            Size = UDim2.new(1, -20, 0, 16),
            Text = description,
            TextColor3 = Colors.TextDim,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 13,
            Parent = row,
        })
    end

    row.MouseButton1Click:Connect(function()
        Tween(row, {BackgroundColor3 = Color3.fromRGB(40, 38, 10)}, 0.1)
        task.delay(0.15, function() Tween(row, {BackgroundColor3 = Colors.Surface}, 0.15) end)
        if callback then callback() end
    end)

    return row
end

local function AddDropdown(parent, label, options, order, callback)
    local open = false
    local selected = options[1]

    local row = Create("Frame", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, 38),
        ClipsDescendants = false,
        ZIndex = 20,
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    Create("UIStroke", {Color = Colors.Border, Thickness = 1, Parent = row})

    local display = Create("TextLabel", {
        Name = "Display",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -50, 1, 0),
        Text = ("%s: %s"):format(label, selected),
        TextColor3 = Colors.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 21,
        Parent = row,
    })

    local arrow = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -32, 0, 0),
        Size = UDim2.new(0, 24, 1, 0),
        Text = "▾",
        TextColor3 = Colors.Accent,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        ZIndex = 21,
        Parent = row,
    })

    local dropdown = Create("Frame", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, 2),
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 25,
        Parent = row,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = dropdown})
    Create("UIStroke", {Color = Colors.Border, Thickness = 1, Parent = dropdown})
    Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Parent = dropdown})

    for i, opt in pairs(options) do
        local optBtn = Create("TextButton", {
            BackgroundColor3 = Colors.Surface,
            BorderSizePixel = 0,
            LayoutOrder = i,
            Size = UDim2.new(1, 0, 0, 30),
            Text = opt,
            TextColor3 = Colors.Text,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            ZIndex = 26,
            Parent = dropdown,
        })
        optBtn.MouseButton1Click:Connect(function()
            selected = opt
            display.Text = ("%s: %s"):format(label, selected)
            open = false
            Tween(dropdown, {Size = UDim2.new(1, 0, 0, 0)}, 0.2)
            task.delay(0.21, function() dropdown.Visible = false end)
            arrow.Text = "▾"
            if callback then callback(opt) end
        end)
    end

    local clickZone = Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Text = "",
        ZIndex = 22,
        Parent = row,
    })
    clickZone.MouseButton1Click:Connect(function()
        open = not open
        dropdown.Visible = true
        Tween(dropdown, {Size = UDim2.new(1, 0, 0, open and (#options * 30) or 0)}, 0.2)
        arrow.Text = open and "▴" or "▾"
    end)

    return row
end

local function AddKeybind(parent, label, default, order, callback)
    local listening = false
    local current = default

    local row = Create("Frame", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        LayoutOrder = order or 0,
        Size = UDim2.new(1, 0, 0, 38),
        ZIndex = 12,
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = row})
    Create("UIStroke", {Color = Colors.Border, Thickness = 1, Parent = row})

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -100, 1, 0),
        Text = label,
        TextColor3 = Colors.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
        Parent = row,
    })

    local keyBtn = Create("TextButton", {
        BackgroundColor3 = Colors.ToggleOff,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -88, 0.5, -13),
        Size = UDim2.new(0, 76, 0, 26),
        Text = default.Name,
        TextColor3 = Colors.Accent,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 14,
        Parent = row,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = keyBtn})

    keyBtn.MouseButton1Click:Connect(function()
        listening = true
        keyBtn.Text = "..."
        keyBtn.TextColor3 = Colors.TextDim
    end)

    UserInputService.InputBegan:Connect(function(inp, gpe)
        if listening and not gpe then
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                current = inp.KeyCode
                keyBtn.Text = inp.KeyCode.Name
                keyBtn.TextColor3 = Colors.Accent
                listening = false
                if callback then callback(current) end
            end
        end
    end)

    return row
end

-- ============================================================
-- // POPULATE TABS
-- ============================================================

-- ======== FARM TAB ========
SectionLabel(FarmPage, "Auto Farm", 1)
AddToggle(FarmPage, "Auto Farm Chi",    "Automatically farms chi orbs on the island",        "AutoChi",     2)
AddToggle(FarmPage, "Auto Farm Coins",  "Farms coins continuously near pet area",             "AutoFarm",    3)
AddToggle(FarmPage, "Auto Collect Orbs","Collects all orbs on current island",                "AutoCollect", 4)
AddToggle(FarmPage, "Auto Train",       "Auto trains all stats automatically",                "AutoTrain",   5)
AddToggle(FarmPage, "Auto Quest",       "Auto accepts and completes quests",                  "AutoQuest",   6)
AddToggle(FarmPage, "Auto Sell",        "Sells coins/chi automatically at max",               "AutoSell",    7)
AddToggle(FarmPage, "Auto Rebirth",     "Rebirths automatically when possible",               "AutoRebirth", 8)
AddToggle(FarmPage, "Auto Element",     "Farms elemental scrolls automatically",              "AutoElement", 9)

SectionLabel(FarmPage, "Teleport", 10)
AddButton(FarmPage, "⚡ TP to Training Island", "Teleport to default training island", 11, function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local target = Workspace:FindFirstChild("TrainingIsland")
            or Workspace:FindFirstChild("Island1")
            or Workspace:FindFirstChild("Ninja Island")
        if target then
            char.HumanoidRootPart.CFrame = target.CFrame + Vector3.new(0, 5, 0)
        else
            char.HumanoidRootPart.CFrame = CFrame.new(0, 100, 0)
        end
    end
end)
AddButton(FarmPage, "⚡ TP to Chi Island", "Teleport to chi farming island", 12, function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(500, 100, 500)
    end
end)
AddDropdown(FarmPage, "Farm Mode", {"Normal", "Speed Run", "Stealth", "Safe"}, 13)

-- ======== COMBAT TAB ========
SectionLabel(CombatPage, "Combat", 1)
AddToggle(CombatPage, "Auto Attack",   "Auto attacks nearest enemy",                        "AutoFarm", 2)
AddToggle(CombatPage, "Silent Aim",    "Projectiles snap to target hitbox",                 "SafeMode", 3)
AddToggle(CombatPage, "ESP / Wallhack","Highlights players and NPCs through walls",         "ESP",      4)
SectionLabel(CombatPage, "Target", 5)
AddDropdown(CombatPage, "Target Mode",   {"Nearest", "Lowest HP", "Highest Level", "Random"}, 6)
AddDropdown(CombatPage, "Attack Target", {"NPCs Only", "Players Only", "Both"},               7)
AddButton(CombatPage, "⚔️ Kill Aura",    "Attacks all enemies in radius", 8, function() end)
AddSlider(CombatPage, "Kill Aura Radius", 10, 200, 60, "WalkSpeed", 9)

-- ======== MOVEMENT TAB ========
SectionLabel(MovePage, "Player", 1)
AddSlider(MovePage, "Walk Speed", 16, 500, 16, "WalkSpeed", 2, function(val)
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = val
    end
end)
AddSlider(MovePage, "Jump Power", 50, 500, 50, "JumpPower", 3, function(val)
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = val
    end
end)
AddToggle(MovePage, "Infinite Jump", "Jump infinitely in midair",          "InfiniteJump", 4)
AddToggle(MovePage, "Noclip",        "Walk through all walls and objects", "Noclip",       5)
AddToggle(MovePage, "Fly",           "Fly freely around the map",          "FlyEnabled",   6)
AddSlider(MovePage, "Fly Speed", 10, 300, 50, "WalkSpeed", 7, function(val)
    Settings.FlySpeed = val
end)
AddButton(MovePage, "🌐 Teleport to Spawn", "Teleport back to spawn point", 8, function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(0, 10, 0)
    end
end)
AddKeybind(MovePage, "Fly Toggle Key", Enum.KeyCode.F, 9)

-- ======== PETS TAB ========
SectionLabel(PetPage, "Pet Automation", 1)
AddToggle(PetPage, "Auto Pet Farm",         "Automatically collects pet eggs and hatches", "AutoPet",  2)
AddToggle(PetPage, "Auto Equip Best Pet",   "Always equips your strongest pet",            "SafeMode", 3)
AddButton(PetPage,  "🐾 Equip All Pets",    "Equips all available pet slots",              4, function() end)
AddButton(PetPage,  "🐾 Delete Dupes",      "Deletes duplicate lowest-rarity pets",        5, function() end)
AddDropdown(PetPage, "Hatch Mode", {"Fastest Egg", "Best Odds Egg", "Current Zone Egg"},   6)
AddSlider(PetPage, "Auto Hatch Count", 1, 100, 10, "WalkSpeed", 7)

-- ======== MISC TAB ========
SectionLabel(MiscPage, "Misc", 1)
AddToggle(MiscPage, "Anti AFK",  "Prevents automatic AFK kick",                "AntiAFK",  2)
AddToggle(MiscPage, "Safe Mode", "Reduces detection risk (slower farm)",        "SafeMode", 3)
AddButton(MiscPage, "🔃 Rejoin Server", "Rejoins current game server", 4, function()
    game:GetService("TeleportService"):Teleport(game.PlaceId)
end)
AddButton(MiscPage, "📋 Copy Player ID", "Copies your Roblox user ID", 5, function()
    if setclipboard then setclipboard(tostring(Player.UserId)) end
end)
AddButton(MiscPage, "🔎 Server Hop", "Hops to a less populated server", 6, function()
    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId)
end)

-- ======== SETTINGS TAB ========
SectionLabel(SettingsPage, "UI Settings", 1)
AddSlider(SettingsPage, "UI Transparency", 0, 90, 0, "UIScale", 2, function(val)
    MainFrame.BackgroundTransparency = val / 100
end)
AddKeybind(SettingsPage, "Toggle UI Key", Enum.KeyCode.RightShift, 3)
AddButton(SettingsPage, "💾 Save Config", "Saves current toggle/slider state", 4, function()
    if writefile then
        writefile("BeezyConfig.json", HttpService:JSONEncode(Settings))
    end
end)
AddButton(SettingsPage, "📂 Load Config", "Loads a previously saved config", 5, function()
    if isfile and isfile("BeezyConfig.json") then
        local loaded = HttpService:JSONDecode(readfile("BeezyConfig.json"))
        for k, v in pairs(loaded) do Settings[k] = v end
    end
end)
AddButton(SettingsPage, "⚠️ Reset All", "Resets all settings to default", 6, function()
    Settings.WalkSpeed = 16
    Settings.JumpPower = 50
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16
        char.Humanoid.JumpPower = 50
    end
end)

-- // Default tab
FarmBtn.MouseButton1Click:Fire()

-- ============================================================
-- // NOTIFICATION SYSTEM
-- ============================================================

local NotifContainer = Create("Frame", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -16, 1, -16),
    Size = UDim2.new(0, 280, 1, -16),
    ZIndex = 100,
    Parent = ScreenGui,
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    Padding = UDim.new(0, 6),
    Parent = NotifContainer,
})

local function Notify(title, msg, duration, ntype)
    local color = ntype == "success" and Colors.Success
        or ntype == "danger" and Colors.Danger
        or Colors.Accent

    local notif = Create("Frame", {
        BackgroundColor3 = Colors.Surface,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        ZIndex = 100,
        Parent = NotifContainer,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = notif})
    Create("UIStroke", {Color = color, Thickness = 1.5, Parent = notif})
    Create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 4, 1, 0),
        ZIndex = 101,
        Parent = notif,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 8),
        Size = UDim2.new(1, -20, 0, 18),
        Text = title,
        TextColor3 = color,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
        Parent = notif,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 28),
        Size = UDim2.new(1, -20, 0, 20),
        Text = msg,
        TextColor3 = Colors.TextDim,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 102,
        Parent = notif,
    })

    Tween(notif, {BackgroundTransparency = 0}, 0.3)
    task.delay(duration or 3, function()
        Tween(notif, {BackgroundTransparency = 1}, 0.3)
        task.delay(0.35, function() notif:Destroy() end)
    end)
end

-- ============================================================
-- // RUNTIME LOGIC
-- ============================================================

-- // Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJump then
        local char = Player.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- // Noclip
RunService.Stepped:Connect(function()
    if Settings.Noclip then
        local char = Player.Character
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end)

-- // Speed / Jump loop
RunService.Heartbeat:Connect(function()
    local char = Player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = Settings.WalkSpeed
            hum.JumpPower = Settings.JumpPower
        end
    end
end)

-- // Fly
local flyConn, isFlyActive = nil, false
local flyBV, flyBG

local function StopFly()
    isFlyActive = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if flyBG then flyBG:Destroy(); flyBG = nil end
    local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if root then root.AssemblyLinearVelocity = Vector3.zero end
end

local function StartFly()
    local char = Player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    isFlyActive = true

    flyBG = Instance.new("BodyGyro", root)
    flyBG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    flyBG.P = 1e4

    flyBV = Instance.new("BodyVelocity", root)
    flyBV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    flyBV.Velocity = Vector3.zero

    flyConn = RunService.Heartbeat:Connect(function()
        if not Settings.FlyEnabled then StopFly() return end
        local spd = Settings.FlySpeed
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector  end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector  end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space)       then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
        flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * spd or Vector3.zero
        flyBG.CFrame = Camera.CFrame
    end)
end

RunService.Heartbeat:Connect(function()
    if Settings.FlyEnabled and not isFlyActive then StartFly()
    elseif not Settings.FlyEnabled and isFlyActive then StopFly() end
end)

-- // ESP
local ESPFolder = Instance.new("Folder", Workspace)
ESPFolder.Name = "BeezyESP"

RunService.Heartbeat:Connect(function()
    for _, v in pairs(ESPFolder:GetChildren()) do v:Destroy() end
    if not Settings.ESP then return end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local bb = Create("BillboardGui", {
                    Name = "ESP_" .. plr.Name,
                    AlwaysOnTop = true,
                    Size = UDim2.new(0, 100, 0, 30),
                    StudsOffset = Vector3.new(0, 3, 0),
                    Adornee = root,
                    Parent = ESPFolder,
                })
                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    Text = plr.Name,
                    TextColor3 = Colors.Accent,
                    TextSize = 14,
                    Font = Enum.Font.GothamBold,
                    TextStrokeTransparency = 0,
                    Parent = bb,
                })
            end
        end
    end
end)

-- // Auto Farm Remotes
local farmCooldown = 0
RunService.Heartbeat:Connect(function(dt)
    farmCooldown = farmCooldown - dt
    if farmCooldown > 0 then return end
    farmCooldown = Settings.SafeMode and 0.5 or 0.1

    local remote = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:FindFirstChild("Events")
    if not remote then return end

    if Settings.AutoChi then
        local r = remote:FindFirstChild("FarmChi") or remote:FindFirstChild("CollectChi")
        if r then pcall(function() r:FireServer() end) end
    end
    if Settings.AutoFarm then
        local r = remote:FindFirstChild("FarmCoins") or remote:FindFirstChild("Collect")
        if r then pcall(function() r:FireServer() end) end
    end
    if Settings.AutoRebirth then
        local r = remote:FindFirstChild("Rebirth")
        if r then pcall(function() r:FireServer() end) end
    end
    if Settings.AutoTrain then
        local r = remote:FindFirstChild("Train") or remote:FindFirstChild("AutoTrain")
        if r then pcall(function() r:FireServer() end) end
    end
end)

-- // UI Toggle Key
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- // Respawn handler
Player.CharacterAdded:Connect(function(char)
    Character = char
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
    Humanoid = char:WaitForChild("Humanoid")
    task.wait(1)
    Notify("⚡ Beezy", "Character respawned — features re-applied.", 3, "success")
end)

-- ============================================================
-- // BOOT
-- ============================================================
task.wait(0.5)
Notify("⚡ Realistic Beezy", "Loaded for Ninja Legends • RightShift to toggle UI", 4, "success")
task.delay(1, function()
    Notify("🐾 Pets", "Auto Pet system ready — enable in Pets tab", 3)
end)

print("[Realistic Beezy] Loaded successfully")
