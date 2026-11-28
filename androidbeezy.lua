--============================================================
--  NINJA LEGENDS  |  REALISTIC SCRIPTS (ULTIMATE EDITION)
--  BEEZY EDITION 
--============================================================
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera

-- Load Kavo UI
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Realistic Scripts | Ninja Legends", "DarkTheme")

--============================================================
-- CONFIG
--============================================================
local Config = {
    AutoSwing = false, SwingSpeed = 0.1,
    AutoFarm = false, FarmRange = 50, FarmMode = "Nearest",
    AutoCollect = false, CollectRange = 100,
    AutoUpgrade = false, AutoBuy = false, AutoEquip = false,
    AutoSell = false, SellDelay = 5,
    AutoRebirth = false, AutoAscend = false, AutoRank = false,
    KillAura = false, AuraRange = 25,
    BringEnemies = false,
    WalkSpeed = false, SpeedVal = 60,
    JumpPower = false, JumpVal = 100,
    Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    AntiAfk = true,
    Fullbright = false,
    ChestESP = false, EnemyESP = false, OrbESP = false
}

--============================================================
-- REMOTES & HELPERS
--============================================================
local Remotes = RS:FindFirstChild("Remotes") or RS:FindFirstChild("Events") or RS:FindFirstChild("RemoteEvents") or RS
local function findRemote(...)
    local names = {...}
    for _, nm in ipairs(names) do
        for _, d in ipairs(Remotes:GetDescendants()) do
            if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and d.Name:lower():find(nm:lower(), 1, true) then
                return d
            end
        end
    end
    return nil
end

local R = {
    swing = findRemote("Swing", "Click", "Attack"),
    buy = findRemote("BuySword", "Buy"),
    equip = findRemote("EquipSword", "Equip"),
    upgrade = findRemote("UpgradeSword", "Upgrade"),
    sell = findRemote("SellSword", "Sell"),
    rebirth = findRemote("Rebirth"),
    ascend = findRemote("Ascend"),
    rank = findRemote("Rank")
}

local function fireRemote(remote, ...)
    if not remote then return end
    pcall(function()
        if remote:IsA("RemoteEvent") then remote:FireServer(...)
        else remote:InvokeServer(...) end
    end)
end

local function getChar() return LP.Character end
local function getHum() local ch = getChar() return ch and ch:FindFirstChildOfClass("Humanoid") end
local function getHRP() local ch = getChar() return ch and ch:FindFirstChild("HumanoidRootPart") end
local function getSword() 
    local ch = getChar() if not ch then return nil end
    for _, v in ipairs(ch:GetChildren()) do if v:IsA("Tool") then return v end end 
    return nil 
end

local function clickGuiButton(guiName, btnName)
    local sg = LP:FindFirstChild("PlayerGui")
    local ui = sg and sg:FindFirstChild(guiName, true)
    if ui then
        local btn = ui:FindFirstChild(btnName, true)
        if btn and btn:IsA("TextButton") then pcall(function() btn:Activate() end) end
    end
end

--============================================================
-- MOBILE-SAFE ESP (BillboardGui; no Drawing API required)
--============================================================
local ESP_Objects = {}
local function clearESP()
    for _, gui in ipairs(ESP_Objects) do
        if gui and gui.Parent then gui:Destroy() end
    end
    table.clear(ESP_Objects)
end

local function addESP(target, labelText, color)
    if not target or not target.Parent then return end
    local adornee = target:IsA("Model") and
        (target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart) or target
    if not adornee or not adornee:IsA("BasePart") then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "RealisticScriptsESP"
    billboard.Adornee = adornee
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.fromOffset(120, 28)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.MaxDistance = 150
    billboard.Parent = LP:WaitForChild("PlayerGui")

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = labelText
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.25
    label.TextScaled = true
    label.Parent = billboard
    table.insert(ESP_Objects, billboard)
end

local function createESP()
    clearESP()
    if not (Config.ChestESP or Config.EnemyESP or Config.OrbESP) then return end

    for _, obj in ipairs(WS:GetDescendants()) do
        if Config.EnemyESP and obj:IsA("Model")
            and obj:FindFirstChildOfClass("Humanoid")
            and obj:FindFirstChild("HumanoidRootPart")
            and not Players:GetPlayerFromCharacter(obj) then
            addESP(obj, obj.Name, Color3.fromRGB(255, 90, 90))
        elseif Config.ChestESP and obj:IsA("BasePart")
            and obj.Name:lower():find("chest", 1, true) then
            addESP(obj, "Chest", Color3.fromRGB(255, 220, 70))
        elseif Config.OrbESP and obj:IsA("BasePart")
            and (obj.Name:lower():find("orb", 1, true)
            or obj.Name:lower():find("coin", 1, true)) then
            addESP(obj, "Orb", Color3.fromRGB(80, 220, 255))
        end
    end
end

local function updateESP()
    -- BillboardGuis follow their Adornee automatically; no per-frame work needed.
end

--============================================================
-- MAIN LOOPS
--============================================================
local lastSwing, lastSell = 0, 0
local lastFarmScan, lastCollectScan, lastCombatScan = 0, 0, 0
local flyBV, noclipConn, infJumpConn
local FlyUpHeld, FlyDownHeld = false, false
local originalCollisions = {}

Run.RenderStepped:Connect(function()
    local char = getChar()
    local hrp = getHRP()
    local hum = getHum()

    -- ESP Update
    updateESP()

    -- Auto Swing
    if Config.AutoSwing and tick() - lastSwing >= Config.SwingSpeed then
        lastSwing = tick()
        local sword = getSword()
        if sword then
            pcall(function() sword:Activate() end)
            local re = sword:FindFirstChildWhichIsA("RemoteEvent")
            if re then pcall(function() re:FireServer() end) end
        end
        fireRemote(R.swing)
    end

    -- Auto Farm
    if Config.AutoFarm and hrp and tick() - lastFarmScan >= 0.25 then
        lastFarmScan = tick()
        local closest, dist = nil, Config.FarmRange
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
                if not Players:GetPlayerFromCharacter(v) and v.Humanoid.Health > 0 then
                    local d = (hrp.Position - v.HumanoidRootPart.Position).Magnitude
                    if d < dist then dist = d closest = v end
                end
            end
        end
        if closest then
            pcall(function() hrp.CFrame = closest.HumanoidRootPart.CFrame end)
            if not Config.AutoSwing then
                local sword = getSword()
                if sword then pcall(function() sword:Activate() end) end
                fireRemote(R.swing)
            end
        end
    end

    -- Auto Collect Orbs
    if Config.AutoCollect and hrp and tick() - lastCollectScan >= 0.35 then
        lastCollectScan = tick()
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("BasePart") and (v.Name:lower():find("orb") or v.Name:lower():find("coin")) then
                if (hrp.Position - v.Position).Magnitude <= Config.CollectRange then
                    pcall(function() hrp.CFrame = v.CFrame end)
                end
            end
        end
    end

    -- Kill Aura & Bring
    if (Config.KillAura or Config.BringEnemies) and hrp and tick() - lastCombatScan >= 0.25 then
        lastCombatScan = tick()
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
                if not Players:GetPlayerFromCharacter(v) and v.Humanoid.Health > 0 then
                    local d = (hrp.Position - v.HumanoidRootPart.Position).Magnitude
                    if Config.KillAura and d <= Config.AuraRange then
                        pcall(function() v.Humanoid:TakeDamage(99999) end)
                    end
                    if Config.BringEnemies then
                        pcall(function() v.HumanoidRootPart.CFrame = hrp.CFrame + Vector3.new(math.random(-5,5),0,math.random(-5,5)) end)
                    end
                end
            end
        end
    end

    -- Fly: joystick for horizontal movement, on-screen buttons for vertical movement.
    if Config.Fly and hrp and hum then
        if not flyBV then
            flyBV = Instance.new("BodyVelocity")
            flyBV.Name = "RealisticScriptsFlyVelocity"
            flyBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            flyBV.P = 1e4
            flyBV.Parent = hrp
        end
        local vertical = (FlyUpHeld and 1 or 0) - (FlyDownHeld and 1 or 0)
        flyBV.Velocity = (hum.MoveDirection * Config.FlySpeed)
            + Vector3.new(0, vertical * Config.FlySpeed, 0)
    elseif flyBV then
        flyBV:Destroy()
        flyBV = nil
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        -- Automation
        if Config.AutoUpgrade then fireRemote(R.upgrade) clickGuiButton("SwordsGui", "Upgrade") end
        if Config.AutoBuy then fireRemote(R.buy) clickGuiButton("SwordsGui", "Buy") end
        if Config.AutoEquip then fireRemote(R.equip) clickGuiButton("InventoryGui", "Equip") end
        if Config.AutoRebirth then fireRemote(R.rebirth) clickGuiButton("RebirthGui", "Rebirth") end
        if Config.AutoAscend then fireRemote(R.ascend) clickGuiButton("AscendGui", "Ascend") end
        if Config.AutoRank then fireRemote(R.rank) clickGuiButton("RanksGui", "RankUp") end
        
        if Config.AutoSell and tick() - lastSell > Config.SellDelay then
            lastSell = tick()
            fireRemote(R.sell)
            clickGuiButton("SellGui", "SellAll")
        end

        -- Character Stats
        local hum = getHum()
        if hum then
            hum.WalkSpeed = Config.WalkSpeed and Config.SpeedVal or 16
            hum.UseJumpPower = true
            hum.JumpPower = Config.JumpPower and Config.JumpVal or 50
        end

        -- Noclip: remember each part's original collision state and restore it when disabled.
        local character = getChar()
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

        -- Fullbright
        if Config.Fullbright then
            Lighting.Ambient = Color3.fromRGB(178,178,178)
            Lighting.OutdoorAmbient = Color3.fromRGB(178,178,178)
            Lighting.Brightness = 2
        end
    end
end)

-- Infinite Jump
UIS.JumpRequest:Connect(function()
    if Config.InfJump and getChar() then
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Anti-AFK
LP.CharacterAdded:Connect(function()
    if flyBV then flyBV:Destroy() flyBV = nil end
    table.clear(originalCollisions)
    FlyUpHeld, FlyDownHeld = false, false
end)

LP.Idled:Connect(function()
    if Config.AntiAfk then
        pcall(function()
            local VirtualUser = game:GetService("VirtualUser")
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

--============================================================
-- ANDROID TOUCH FLIGHT CONTROLS
--============================================================
local function createMobileFlightControls()
    local playerGui = LP:WaitForChild("PlayerGui")
    local oldGui = playerGui:FindFirstChild("RealisticScriptsMobile")
    if oldGui then oldGui:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "RealisticScriptsMobile"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui

    local function makeHoldButton(name, caption, position, setHeld)
        local button = Instance.new("TextButton")
        button.Name = name
        button.AnchorPoint = Vector2.new(1, 0.5)
        button.Position = position
        button.Size = UDim2.fromOffset(58, 58)
        button.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
        button.BackgroundTransparency = 0.15
        button.BorderSizePixel = 0
        button.Text = caption
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextScaled = true
        button.Font = Enum.Font.GothamBold
        button.Visible = false
        button.Parent = screenGui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = button

        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                setHeld(true)
            end
        end)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 then
                setHeld(false)
            end
        end)
        return button
    end

    local upButton = makeHoldButton(
        "FlyUp", "▲", UDim2.new(1, -24, 0.55, -34),
        function(value) FlyUpHeld = value end
    )
    local downButton = makeHoldButton(
        "FlyDown", "▼", UDim2.new(1, -24, 0.55, 34),
        function(value) FlyDownHeld = value end
    )

    task.spawn(function()
        while screenGui.Parent do
            local enabled = Config.Fly
            upButton.Visible = enabled
            downButton.Visible = enabled
            if not enabled then
                FlyUpHeld, FlyDownHeld = false, false
            end
            task.wait(0.15)
        end
    end)
end

createMobileFlightControls()

-- Refresh ESP when toggled
local function refreshESP() task.spawn(createESP) end

-- Refresh ESP periodically so newly spawned targets can appear.
task.spawn(function()
    while task.wait(2) do
        if Config.ChestESP or Config.EnemyESP or Config.OrbESP then
            createESP()
        else
            clearESP()
        end
    end
end)

--============================================================
-- KAVO UI
--============================================================
local FarmTab = Window:NewTab("Farming")
local FarmSec = FarmTab:NewSection("Auto Farm")

FarmSec:NewToggle("Auto Swing", "Swings your equipped weapon", function(s) Config.AutoSwing = s end)
FarmSec:NewSlider("Swing Speed", "Lower is faster", 500, 10, function(v) Config.SwingSpeed = (1000 - v) / 1000 end)
FarmSec:NewToggle("Auto Farm", "Teleports and kills nearest enemy", function(s) Config.AutoFarm = s end)
FarmSec:NewSlider("Farm Range", "Search radius for enemies", 200, 10, function(v) Config.FarmRange = v end)
FarmSec:NewToggle("Auto Collect", "Collects orbs and coins", function(s) Config.AutoCollect = s end)

local AutoTab = Window:NewTab("Automation")
local AutoSec = AutoTab:NewSection("Swords & Stats")

AutoSec:NewToggle("Auto Upgrade", "Upgrades sword automatically", function(s) Config.AutoUpgrade = s end)
AutoSec:NewToggle("Auto Buy", "Buys best available sword", function(s) Config.AutoBuy = s end)
AutoSec:NewToggle("Auto Equip", "Equips best sword", function(s) Config.AutoEquip = s end)
AutoSec:NewToggle("Auto Rank", "Buys ranks automatically", function(s) Config.AutoRank = s end)
AutoSec:NewToggle("Auto Rebirth", "Rebirths automatically", function(s) Config.AutoRebirth = s end)
AutoSec:NewToggle("Auto Ascend", "Ascends automatically", function(s) Config.AutoAscend = s end)
AutoSec:NewToggle("Auto Sell", "Sells swords periodically", function(s) Config.AutoSell = s end)
AutoSec:NewSlider("Sell Delay", "Seconds between sells", 30, 1, function(v) Config.SellDelay = v end)

local CombatTab = Window:NewTab("Combat")
local CombatSec = CombatTab:NewSection("Auras")

CombatSec:NewToggle("Kill Aura", "Damages enemies around you", function(s) Config.KillAura = s end)
CombatSec:NewSlider("Aura Range", "Radius of Kill Aura", 100, 5, function(v) Config.AuraRange = v end)
CombatSec:NewToggle("Bring Enemies", "Teleports enemies to you", function(s) Config.BringEnemies = s end)

local PlayerTab = Window:NewTab("Player")
local PlayerSec = PlayerTab:NewSection("Movement")

PlayerSec:NewToggle("Speed Hack", "Enables custom speed", function(s) Config.WalkSpeed = s end)
PlayerSec:NewSlider("Speed Value", "Walkspeed amount", 200, 16, function(v) Config.SpeedVal = v end)
PlayerSec:NewToggle("Jump Power", "Enables custom jump", function(s) Config.JumpPower = s end)
PlayerSec:NewSlider("Jump Value", "Jump power amount", 300, 50, function(v) Config.JumpVal = v end)
PlayerSec:NewToggle("Fly (Touch)", "Use joystick; use on-screen arrows to rise and descend", function(s) Config.Fly = s end)
PlayerSec:NewSlider("Fly Speed", "Speed of flight", 200, 20, function(v) Config.FlySpeed = v end)
PlayerSec:NewToggle("Noclip", "Walk through walls", function(s) Config.Noclip = s end)
PlayerSec:NewToggle("Infinite Jump", "Jump in mid-air", function(s) Config.InfJump = s end)
PlayerSec:NewToggle("Anti-AFK", "Prevents getting kicked", function(s) Config.AntiAfk = s end)

local VisualTab = Window:NewTab("Visuals")
local VisualSec = VisualTab:NewSection("ESP & Lighting")

VisualSec:NewToggle("Chest ESP", "Highlights chests", function(s) Config.ChestESP = s refreshESP() end)
VisualSec:NewToggle("Enemy ESP", "Highlights enemies", function(s) Config.EnemyESP = s refreshESP() end)
VisualSec:NewToggle("Orb ESP", "Highlights coins and orbs", function(s) Config.OrbESP = s refreshESP() end)
VisualSec:NewToggle("Fullbright", "Removes shadows", function(s) Config.Fullbright = s end)

local TpTab = Window:NewTab("Teleports")
local TpSec = TpTab:NewSection("Islands")

local Islands = {"Spawn", "Dojo", "Island1", "Island2", "Island3", "Island4", "Mystic", "Legendary", "Ancient", "Divine", "Void"}
for _, island in ipairs(Islands) do
    TpSec:NewButton("TP to " .. island, "Teleports to " .. island, function()
        local hrp = getHRP()
        if hrp then
            for _, obj in ipairs(WS:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find(island:lower(), 1, true) then
                    pcall(function() hrp.CFrame = obj.CFrame + Vector3.new(0, 5, 0) end)
                    break
                end
            end
        end
    end)
end

TpSec:NewButton("TP to Random Chest", "Finds and teleports to a chest", function()
    local hrp = getHRP()
    if hrp then
        for _, obj in ipairs(WS:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name:lower():find("chest") then
                pcall(function() hrp.CFrame = obj.CFrame + Vector3.new(0, 3, 0) end)
                break
            end
        end
    end
end)