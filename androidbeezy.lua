--============================================================
--  NINJA LEGENDS  |  REALISTIC SCRIPTS
--  Kavo UI · Mobile Optimized · Fully Draggable
--============================================================
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

-- Load Kavo UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Realistic Scripts | Ninja Legends", "DarkTheme")

--============================================================
-- CONFIG & VARIABLES
--============================================================
local Config = {
    AutoSwing = false, SwingSpeed = 0.1,
    AutoFarm = false, FarmRange = 50,
    AutoUpgrade = false, AutoBuy = false, AutoEquip = false,
    AutoSell = false, SellDelay = 5,
    AutoRebirth = false, AutoAscend = false,
    KillAura = false, AuraRange = 25,
    BringEnemies = false,
    WalkSpeed = false, SpeedVal = 60,
    JumpPower = false, JumpVal = 100
}

-- Remote Finder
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
    ascend = findRemote("Ascend")
}

local function fireRemote(remote, ...)
    if not remote then return end
    pcall(function()
        if remote:IsA("RemoteEvent") then remote:FireServer(...)
        else remote:InvokeServer(...) end
    end)
end

-- Character Helpers
local function getChar() return LP.Character end
local function getHum() local ch = getChar() return ch and ch:FindFirstChildOfClass("Humanoid") end
local function getHRP() local ch = getChar() return ch and ch:FindFirstChild("HumanoidRootPart") end
local function getSword() 
    local ch = getChar() if not ch then return nil end
    for _, v in ipairs(ch:GetChildren()) do if v:IsA("Tool") then return v end end 
    return nil 
end

local function getNearestEnemy()
    local hrp = getHRP() if not hrp then return nil end
    local closest, dist = nil, Config.FarmRange
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChildOfClass("Humanoid") then
            if not Players:GetPlayerFromCharacter(v) and v.Humanoid.Health > 0 then
                local d = (hrp.Position - v.HumanoidRootPart.Position).Magnitude
                if d < dist then dist = d closest = v end
            end
        end
    end
    return closest
end

--============================================================
-- FEATURE LOOPS
--============================================================
local lastSwing, lastSell = 0, 0

-- Fast Loop (Swinging & Farming)
Run.RenderStepped:Connect(function()
    if Config.AutoSwing then
        if tick() - lastSwing >= Config.SwingSpeed then
            lastSwing = tick()
            local sword = getSword()
            if sword then
                pcall(function() sword:Activate() end)
                local re = sword:FindFirstChildWhichIsA("RemoteEvent")
                if re then pcall(function() re:FireServer() end) end
            end
            fireRemote(R.swing)
        end
    end

    if Config.AutoFarm then
        local enemy = getNearestEnemy()
        local hrp = getHRP()
        if enemy and hrp then
            pcall(function() hrp.CFrame = enemy.HumanoidRootPart.CFrame end)
            local sword = getSword()
            if sword then pcall(function() sword:Activate() end) end
            fireRemote(R.swing)
        end
    end

    if Config.KillAura then
        local hrp = getHRP()
        if hrp then
            for _, v in ipairs(WS:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChildOfClass("Humanoid") then
                    if not Players:GetPlayerFromCharacter(v) then
                        if (hrp.Position - v.HumanoidRootPart.Position).Magnitude <= Config.AuraRange then
                            pcall(function() v.Humanoid:TakeDamage(99999) end)
                        end
                    end
                end
            end
        end
    end

    if Config.BringEnemies then
        local hrp = getHRP()
        if hrp then
            for _, v in ipairs(WS:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChildOfClass("Humanoid") then
                    if not Players:GetPlayerFromCharacter(v) then
                        pcall(function() v.HumanoidRootPart.CFrame = hrp.CFrame + Vector3.new(math.random(-5,5),0,math.random(-5,5)) end)
                    end
                end
            end
        end
    end
end)

-- Slow Loop (Upgrades & Auto-Buying)
task.spawn(function()
    while task.wait(0.5) do
        if Config.AutoUpgrade then fireRemote(R.upgrade) end
        if Config.AutoBuy then fireRemote(R.buy) end
        if Config.AutoEquip then 
            fireRemote(R.equip)
            local sg = LP:FindFirstChild("PlayerGui")
            local inv = sg and sg:FindFirstChild("InventoryGui", true)
            if inv then
                local eq = inv:FindFirstChild("Equip", true)
                if eq and eq:IsA("TextButton") then pcall(function() eq:Activate() end) end
            end
        end
        if Config.AutoRebirth then fireRemote(R.rebirth) end
        if Config.AutoAscend then fireRemote(R.ascend) end
        
        if Config.AutoSell and tick() - lastSell > Config.SellDelay then
            lastSell = tick()
            fireRemote(R.sell)
            local sg = LP:FindFirstChild("PlayerGui")
            local sellGui = sg and sg:FindFirstChild("SellGui", true)
            if sellGui then
                local btn = sellGui:FindFirstChild("SellAll", true)
                if btn and btn:IsA("TextButton") then pcall(function() btn:Activate() end) end
            end
        end

        local hum = getHum()
        if hum then
            hum.WalkSpeed = Config.WalkSpeed and Config.SpeedVal or 16
            hum.UseJumpPower = true
            hum.JumpPower = Config.JumpPower and Config.JumpVal or 50
        end
    end
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)
    local hum = getHum()
    if hum then hum.WalkSpeed = Config.WalkSpeed and Config.SpeedVal or 16 end
end)

--============================================================
-- KAVO UI CREATION
--============================================================
local FarmTab = Window:NewTab("Farming")
local FarmSection = FarmTab:NewSection("Auto Farm")

FarmSection:NewToggle("Auto Swing", "Automatically swings your equipped sword", function(state)
    Config.AutoSwing = state
end)

FarmSection:NewSlider("Swing Speed", "Lower = faster", 500, 10, function(val)
    Config.SwingSpeed = (1000 - val) / 1000
end)

FarmSection:NewToggle("Auto Farm", "Teleports to nearest enemy and attacks", function(state)
    Config.AutoFarm = state
end)

FarmSection:NewSlider("Farm Range", "How far to look for enemies", 200, 10, function(val)
    Config.FarmRange = val
end)

local AutoTab = Window:NewTab("Automation")
local AutoSection = AutoTab:NewSection("Sword & Stats")

AutoSection:NewToggle("Auto Upgrade", "Upgrades your sword automatically", function(state)
    Config.AutoUpgrade = state
end)

AutoSection:NewToggle("Auto Buy", "Buys the best available sword", function(state)
    Config.AutoBuy = state
end)

AutoSection:NewToggle("Auto Equip", "Equips the best sword in inventory", function(state)
    Config.AutoEquip = state
end)

AutoSection:NewToggle("Auto Sell", "Sells all swords periodically", function(state)
    Config.AutoSell = state
end)

AutoSection:NewSlider("Sell Delay", "Delay between selling", 30, 1, function(val)
    Config.SellDelay = val
end)

AutoSection:NewToggle("Auto Rebirth", "Automatically rebirthes", function(state)
    Config.AutoRebirth = state
end)

AutoSection:NewToggle("Auto Ascend", "Automatically ascends", function(state)
    Config.AutoAscend = state
end)

local CombatTab = Window:NewTab("Combat")
local CombatSection = CombatTab:NewSection("Kill Aura")

CombatSection:NewToggle("Kill Aura", "Kills enemies around you", function(state)
    Config.KillAura = state
end)

CombatSection:NewSlider("Aura Range", "Radius of Kill Aura", 100, 5, function(val)
    Config.AuraRange = val
end)

CombatSection:NewToggle("Bring Enemies", "Teleports all enemies to you", function(state)
    Config.BringEnemies = state
end)

local PlayerTab = Window:NewTab("Player")
local PlayerSection = PlayerTab:NewSection("Character")

PlayerSection:NewToggle("Speed Hack", "Enables custom walkspeed", function(state)
    Config.WalkSpeed = state
end)

PlayerSection:NewSlider("Walk Speed", "Speed value", 200, 16, function(val)
    Config.SpeedVal = val
end)

PlayerSection:NewToggle("Jump Power", "Enables custom jump power", function(state)
    Config.JumpPower = state
end)

PlayerSection:NewSlider("Jump Power Value", "Jump value", 300, 50, function(val)
    Config.JumpVal = val
end)

-- Teleports
local TpTab = Window:NewTab("Teleports")
local TpSection = TpTab:NewSection("Islands")

local Islands = {"Spawn", "Dojo", "Island1", "Island2", "Island3", "Island4", "Mystic", "Legendary", "Ancient"}
for _, islandName in ipairs(Islands) do
    TpSection:NewButton("Teleport to " .. islandName, "Moves your character to " .. islandName, function()
        local hrp = getHRP()
        if hrp then
            for _, obj in ipairs(WS:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find(islandName:lower(), 1, true) then
                    pcall(function() hrp.CFrame = obj.CFrame + Vector3.new(0, 5, 0) end)
                    break
                end
            end
        end
    end)
end