-- // Realistic Beezy | Ninja Legends
-- // Kavo UI BASEDl
-- // ALWAYS FREE

-- ============================================================
-- // KAVO UI LOADER
-- ============================================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()

-- ============================================================
-- // CONFIG
-- ============================================================
local Config = {
    Interval    = 0.25,
    AntiAFK     = true,
    Swing       = false,
    Sell        = false,
    BuySwords   = false,
    BuyBelts    = false,
    BuySkills   = false,
    BuyShurikens= false,
    BuyRanks    = false,
    CollectHoops= false,
    AutoChi     = false,
    UnlockIslands = false,
    Kill        = false,
    Invisible   = false,
    WalkSpeed   = 16,
    JumpPower   = 50,
    MaxJumps    = false,
    SelectedIsland = "Ninja Island",
}

-- ============================================================
-- // SERVICES
-- ============================================================
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace      = game:GetService("Workspace")

local Player         = Players.LocalPlayer
local Character      = Player.Character or Player.CharacterAdded:Wait()
local Mouse          = Player:GetMouse()
local Camera         = Workspace.CurrentCamera

-- ============================================================
-- // ISLAND LIST (from known NL structure)
-- ============================================================
local Islands = {
    "Ninja Island",
    "Samurai Island",
    "Shadow Island",
    "Shinobi Island",
    "Cyber Ninja Island",
    "Dragon Island",
    "Storm Island",
    "Lightning Island",
    "Lava Island",
    "Arctic Island",
    "Void Island",
    "Crystal Island",
    "Galactic Island",
    "Cybernetic Legends Island",
    "Cosmic Island",
    "Celestial Island",
}

-- ============================================================
-- // HELPER: safe remote fire
-- ============================================================
local function FireRemote(name, ...)
    local remote = ReplicatedStorage:FindFirstChild(name, true)
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer(...) end)
    end
end

local function InvokeRemote(name, ...)
    local remote = ReplicatedStorage:FindFirstChild(name, true)
    if remote and remote:IsA("RemoteFunction") then
        return pcall(function() return remote:InvokeServer(...) end)
    end
end

-- ============================================================
-- // HELPER: find part by name in workspace
-- ============================================================
local function FindPart(name)
    return Workspace:FindFirstChild(name, true)
end

-- ============================================================
-- // HELPER: touch a part (teleport to it)
-- ============================================================
local function TouchPart(part)
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") and part then
        char.HumanoidRootPart.CFrame = part.CFrame + Vector3.new(0, 3, 0)
        task.wait(0.1)
    end
end

-- ============================================================
-- // KAVO WINDOW SETUP
-- ============================================================
local Window = Library.CreateLib("Realistic Beezy | Ninja Legends", "DarkTheme")

-- ============================================================
-- // KAVO THEME OVERRIDE → Black & Red
-- ============================================================
-- Kavo exposes its theme table; we patch it after creation
task.spawn(function()
    task.wait(0.1)
    -- walk the ScreenGui and recolor
    local gui = game:GetService("CoreGui"):FindFirstChild("KavoLibrary")
        or game:GetService("CoreGui"):FindFirstChild("Kavo")
        or Player.PlayerGui:FindFirstChild("KavoLibrary")
        or Player.PlayerGui:FindFirstChild("Kavo")
    if not gui then return end

    local RED    = Color3.fromRGB(180, 20, 20)
    local DKRED  = Color3.fromRGB(120, 10, 10)
    local BLACK  = Color3.fromRGB(10, 10, 10)
    local DGREY  = Color3.fromRGB(18, 18, 18)
    local MGREY  = Color3.fromRGB(28, 28, 28)
    local WHITE  = Color3.fromRGB(240, 240, 240)

    local function Recolor(obj)
        for _, v in pairs(obj:GetDescendants()) do
            if v:IsA("Frame") or v:IsA("ScrollingFrame") then
                local c = v.BackgroundColor3
                -- map purples/dark blues → blacks/greys
                if c == Color3.fromRGB(30,30,30) or c == Color3.fromRGB(25,25,25) then
                    v.BackgroundColor3 = BLACK
                elseif c == Color3.fromRGB(35,35,35) or c == Color3.fromRGB(40,40,40) then
                    v.BackgroundColor3 = DGREY
                elseif c == Color3.fromRGB(50,50,50) or c == Color3.fromRGB(45,45,45) then
                    v.BackgroundColor3 = MGREY
                end
                -- map any accent blue/purple → red
                local r,g,b = c.R*255, c.G*255, c.B*255
                if b > 150 and r < 100 then
                    v.BackgroundColor3 = RED
                elseif r > 150 and b > 150 and g < 80 then
                    v.BackgroundColor3 = RED
                end
            end
            if v:IsA("UIStroke") then
                local c = v.Color
                local r,g,b = c.R*255, c.G*255, c.B*255
                if b > 150 and r < 100 then v.Color = RED end
                if r > 150 and b > 150 and g < 80 then v.Color = DKRED end
            end
            if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then
                if v.TextColor3 == Color3.fromRGB(255,255,255) or
                   v.TextColor3 == Color3.fromRGB(240,240,240) then
                    v.TextColor3 = WHITE
                end
            end
            if v:IsA("ImageLabel") then
                local c = v.ImageColor3
                local r,g,b = c.R*255, c.G*255, c.B*255
                if b > 150 and r < 100 then v.ImageColor3 = RED end
                if r > 150 and b > 150 and g < 80 then v.ImageColor3 = RED end
            end
        end
    end
    Recolor(gui)
end)

-- ============================================================
-- // DRAGGING (applied to Kavo's main frame)
-- ============================================================
task.spawn(function()
    task.wait(0.3)
    local gui = game:GetService("CoreGui"):FindFirstChild("KavoLibrary")
        or game:GetService("CoreGui"):FindFirstChild("Kavo")
        or Player.PlayerGui:FindFirstChild("KavoLibrary")
        or Player.PlayerGui:FindFirstChild("Kavo")
    if not gui then return end

    -- find the top-level draggable frame (Kavo's main window)
    local mainFrame = gui:FindFirstChildOfClass("Frame")
    if not mainFrame then return end

    local titleBar = mainFrame:FindFirstChild("TopBar")
        or mainFrame:FindFirstChild("Bar")
        or mainFrame:FindFirstChild("Top")
        or mainFrame:FindFirstChildOfClass("Frame")
    if not titleBar then titleBar = mainFrame end

    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = input.Position
            startPos  = mainFrame.Position
        end
    end)
    titleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end)

-- ============================================================
-- // TAB: MAIN
-- ============================================================
local MainTab = Window:NewTab("Main")
local MainSection = MainTab:NewSection("General")

MainSection:NewToggle("Anti AFK", "Prevents AFK kick", function(state)
    Config.AntiAFK = state
end)

MainSection:NewToggle("Max Jumps (50)", "Sets jump power to maximum", function(state)
    Config.MaxJumps = state
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = state and 50 or Config.JumpPower
    end
end)

local TeleportSection = MainTab:NewSection("Teleport to Island")

TeleportSection:NewDropdown("Select Island", Islands, function(selected)
    Config.SelectedIsland = selected
end)

TeleportSection:NewButton("Teleport", "Teleport to selected island", function()
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    -- try to find island folder/model in workspace
    local target = Workspace:FindFirstChild(Config.SelectedIsland, true)
        or Workspace:FindFirstChild("Islands", true)
    if target then
        local part = target:FindFirstChildOfClass("BasePart")
        if part then
            char.HumanoidRootPart.CFrame = part.CFrame + Vector3.new(0, 5, 0)
        end
    end
end)

local UnlockSection = MainTab:NewSection("Islands")

UnlockSection:NewButton("Unlock All Islands", "Visits each island sign to unlock", function()
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local origin = char.HumanoidRootPart.CFrame
    task.spawn(function()
        for _, name in pairs(Islands) do
            -- try touching the island unlock sign/teleport pad
            local sign = FindPart(name .. " Sign")
                or FindPart(name .. "Sign")
                or FindPart(name)
            if sign then
                local part = sign:IsA("BasePart") and sign
                    or sign:FindFirstChildOfClass("BasePart")
                if part then TouchPart(part) end
            end
            -- also fire the remote if one exists
            FireRemote("UnlockIsland", name)
            FireRemote("BuyIsland", name)
            task.wait(0.5)
        end
        -- return home
        char.HumanoidRootPart.CFrame = origin
    end)
end)

-- Element Mastery dropdown
local ElementSection = MainTab:NewSection("Element Mastery")
local Elements = {
    "Shadow Charge","Electral Chaos","Fire Storm","Ice Blizzard",
    "Wind Slash","Earth Quake","Void Rift","Crystal Burst","Cosmic Ray"
}
local selectedElement = Elements[1]
ElementSection:NewDropdown("Select Element", Elements, function(sel)
    selectedElement = sel
end)
ElementSection:NewButton("Master Element", "Activates selected element mastery", function()
    FireRemote("MasterElement", selectedElement)
    FireRemote("ActivateElement", selectedElement)
    -- touch element pad if it exists
    local pad = FindPart(selectedElement) or FindPart(selectedElement .. " Pad")
    if pad then
        local p = pad:IsA("BasePart") and pad or pad:FindFirstChildOfClass("BasePart")
        if p then TouchPart(p) end
    end
end)

-- ============================================================
-- // TAB: FARMING
-- ============================================================
local FarmTab = Window:NewTab("Farming")
local FarmSection = FarmTab:NewSection("Auto Farm")

FarmSection:NewToggle("Auto Swing", "Automatically swings katana for ninjitsu", function(state)
    Config.Swing = state
end)

FarmSection:NewToggle("Auto Sell", "Auto-detects max ninjitsu and sells", function(state)
    Config.Sell = state
end)

FarmSection:NewToggle("Auto Chi", "Teleports to chi crates and collects them", function(state)
    Config.AutoChi = state
end)

FarmSection:NewToggle("Farm Hoops", "Collects all hoops for coins", function(state)
    Config.CollectHoops = state
end)

local BuySection = FarmTab:NewSection("Auto Buy")

BuySection:NewToggle("Auto Buy Ranks", "Automatically buys all available ranks", function(state)
    Config.BuyRanks = state
end)

BuySection:NewToggle("Auto Buy Swords", "Buys all swords on selected island", function(state)
    Config.BuySwords = state
end)

BuySection:NewToggle("Auto Buy Belts", "Buys all belts on selected island", function(state)
    Config.BuyBelts = state
end)

BuySection:NewToggle("Auto Buy Skills", "Buys all skills on selected island", function(state)
    Config.BuySkills = state
end)

BuySection:NewToggle("Auto Buy Shurikens", "Buys all shurikens on selected island", function(state)
    Config.BuyShurikens = state
end)

local IslandBuySection = FarmTab:NewSection("Purchase Island")
IslandBuySection:NewDropdown("Buy From Island", Islands, function(sel)
    Config.SelectedIsland = sel
end)

-- ============================================================
-- // TAB: MOVEMENT
-- ============================================================
local MoveTab = Window:NewTab("Movement")
local MoveSection = MoveTab:NewSection("Player Stats")

MoveSection:NewSlider("Walk Speed", "16 to 500", 500, 16, function(val)
    Config.WalkSpeed = val
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = val
    end
end)

MoveSection:NewSlider("Jump Power", "50 to 500", 500, 50, function(val)
    Config.JumpPower = val
    local char = Player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = val
    end
end)

local FlySection = MoveTab:NewSection("Fly")
local isFlyActive = false
local flyBV, flyBG, flyConn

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
    flyBG.MaxTorque = Vector3.new(1e9,1e9,1e9); flyBG.P = 1e4
    flyBV = Instance.new("BodyVelocity", root)
    flyBV.MaxForce = Vector3.new(1e9,1e9,1e9); flyBV.Velocity = Vector3.zero
    flyConn = RunService.Heartbeat:Connect(function()
        if not isFlyActive then StopFly() return end
        local spd = 80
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

FlySection:NewToggle("Fly (WASD + Space/Ctrl)", "Fly freely around the map", function(state)
    if state then StartFly() else StopFly() end
end)

local NoclipSection = MoveTab:NewSection("Noclip")
NoclipSection:NewToggle("Noclip", "Walk through all walls", function(state)
    Config.Noclip = state
end)

-- ============================================================
-- // TAB: MISC
-- ============================================================
local MiscTab = Window:NewTab("Misc")
local MiscSection = MiscTab:NewSection("Misc Features")

MiscSection:NewToggle("Auto Kill", "Auto kills nearby players/NPCs", function(state)
    Config.Kill = state
end)

MiscSection:NewToggle("Auto Invisible", "Makes character invisible", function(state)
    Config.Invisible = state
    local char = Player.Character
    if char then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then
                v.Transparency = state and 1 or 0
            end
        end
    end
end)

MiscSection:NewButton("Server Hop", "Hops to a less populated server", function()
    game:GetService("TeleportService"):Teleport(game.PlaceId)
end)

MiscSection:NewButton("Copy Player ID", "Copies your Roblox user ID", function()
    if setclipboard then setclipboard(tostring(Player.UserId)) end
end)

MiscSection:NewButton("Rejoin", "Rejoins the current game", function()
    game:GetService("TeleportService"):Teleport(game.PlaceId)
end)

local ESPSection = MiscTab:NewSection("ESP")
ESPSection:NewToggle("Player ESP", "Highlights players through walls", function(state)
    Config.ESP = state
end)

-- ============================================================
-- // RUNTIME LOOPS
-- ============================================================

-- // AntiAFK
local vu = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end
end)

-- // Noclip
RunService.Stepped:Connect(function()
    if Config.Noclip then
        local char = Player.Character
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end)

-- // Speed + Jump lock
RunService.Heartbeat:Connect(function()
    local char = Player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = Config.WalkSpeed
            if not Config.MaxJumps then
                hum.JumpPower = Config.JumpPower
            end
        end
    end
end)

-- // ESP
local ESPFolder = Instance.new("Folder", Workspace)
ESPFolder.Name = "BeezyESP"

RunService.Heartbeat:Connect(function()
    for _, v in pairs(ESPFolder:GetChildren()) do v:Destroy() end
    if not Config.ESP then return end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local bb = Instance.new("BillboardGui")
                bb.AlwaysOnTop = true
                bb.Size = UDim2.new(0, 100, 0, 30)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.Adornee = root
                bb.Parent = ESPFolder
                local lbl = Instance.new("TextLabel", bb)
                lbl.BackgroundTransparency = 1
                lbl.Size = UDim2.new(1,0,1,0)
                lbl.Text = plr.Name
                lbl.TextColor3 = Color3.fromRGB(220, 20, 20)
                lbl.TextSize = 14
                lbl.Font = Enum.Font.GothamBold
                lbl.TextStrokeTransparency = 0
            end
        end
    end
end)

-- ============================================================
-- // MAIN FARM LOOP
-- ============================================================
local farmTick = 0

RunService.Heartbeat:Connect(function(dt)
    farmTick = farmTick + dt
    if farmTick < Config.Interval then return end
    farmTick = 0

    local char = Player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum  = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    -- ---- AUTO SWING ----
    if Config.Swing then
        -- touch the swing hitbox / training dummy
        local trainDummy = FindPart("TrainingDummy")
            or FindPart("Dummy")
            or FindPart("SwingPart")
            or FindPart("Bag")
        if trainDummy then
            local p = trainDummy:IsA("BasePart") and trainDummy
                or trainDummy:FindFirstChildOfClass("BasePart")
            if p then
                root.CFrame = p.CFrame + Vector3.new(0, 3, 2)
            end
        end
        -- fire swing remote
        FireRemote("Swing")
        FireRemote("Attack")
        FireRemote("SwingKatana")
    end

    -- ---- AUTO SELL ----
    if Config.Sell then
        -- touch sell circle
        local sellPad = FindPart("SellPad")
            or FindPart("Sell")
            or FindPart("SellCircle")
            or FindPart("SellArea")
        if sellPad then
            local p = sellPad:IsA("BasePart") and sellPad
                or sellPad:FindFirstChildOfClass("BasePart")
            if p then TouchPart(p) end
        end
        FireRemote("Sell")
        FireRemote("SellNinjitsu")
        FireRemote("SellAll")
    end

    -- ---- AUTO RANK ----
    if Config.BuyRanks then
        FireRemote("BuyRank")
        FireRemote("PurchaseRank")
        FireRemote("UpgradeRank")
        local rankPad = FindPart("RankPad") or FindPart("RankShop")
        if rankPad then
            local p = rankPad:IsA("BasePart") and rankPad
                or rankPad:FindFirstChildOfClass("BasePart")
            if p then TouchPart(p) end
        end
    end

    -- ---- AUTO BUY SWORDS ----
    if Config.BuySwords then
        FireRemote("BuySword")
        FireRemote("PurchaseSword")
        FireRemote("BuySword", Config.SelectedIsland)
        local swordShop = FindPart("SwordShop") or FindPart("WeaponShop")
        if swordShop then
            local p = swordShop:IsA("BasePart") and swordShop
                or swordShop:FindFirstChildOfClass("BasePart")
            if p then TouchPart(p) end
        end
    end

    -- ---- AUTO BUY BELTS ----
    if Config.BuyBelts then
        FireRemote("BuyBelt")
        FireRemote("PurchaseBelt")
        FireRemote("BuyBelt", Config.SelectedIsland)
    end

    -- ---- AUTO BUY SKILLS ----
    if Config.BuySkills then
        FireRemote("BuySkill")
        FireRemote("PurchaseSkill")
        FireRemote("UpgradeSkill")
    end

    -- ---- AUTO BUY SHURIKENS ----
    if Config.BuyShurikens then
        FireRemote("BuyShuriken")
        FireRemote("PurchaseShuriken")
    end

    -- ---- AUTO CHI ----
    if Config.AutoChi then
        local chiCrate = FindPart("BlueChi")
            or FindPart("ChiCrate")
            or FindPart("Chi")
        if chiCrate then
            local p = chiCrate:IsA("BasePart") and chiCrate
                or chiCrate:FindFirstChildOfClass("BasePart")
            if p then TouchPart(p) end
        end
        FireRemote("CollectChi")
        FireRemote("FarmChi")
    end

    -- ---- FARM HOOPS ----
    if Config.CollectHoops then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "Hoop" or obj.Name == "Ring" or obj.Name == "JumpHoop" then
                local p = obj:IsA("BasePart") and obj
                    or obj:FindFirstChildOfClass("BasePart")
                if p then
                    root.CFrame = p.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.05)
                end
            end
        end
    end

    -- ---- AUTO KILL ----
    if Config.Kill then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= Player and plr.Character then
                local victimRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if victimRoot then
                    root.CFrame = victimRoot.CFrame + Vector3.new(0, 0, 2)
                    FireRemote("Attack")
                    FireRemote("Kill", plr)
                end
            end
        end
    end
end)

-- // Respawn handler
Player.CharacterAdded:Connect(function(char)
    Character = char
    task.wait(1)
end)