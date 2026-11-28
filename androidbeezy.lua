--============================================================
--  NINJA LEGENDS  |  REALISTIC SCRIPTS (ULTIMATE EDITION)
--  Kavo UI · Mobile Optimized · Every Feature Included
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
-- DRAWING ESP
--============================================================
local ESP_Objects = {}
local function createESP()
    for _, v in pairs(ESP_Objects) do v:Remove() end
    ESP_Objects = {}
    if not (Config.ChestESP or Config.EnemyESP or Config.OrbESP) then return end

    for _, v in ipairs(WS:GetDescendants()) do
        local drawObj = nil
        local text = ""
        
        if Config.EnemyESP and v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") and not Players:GetPlayerFromCharacter(v) then
            drawObj = Drawing.new("Text") text = v.Name
        elseif Config.ChestESP and v:IsA("BasePart") and v.Name:lower():find("chest") then
            drawObj = Drawing.new("Text") text = "Chest"
        elseif Config.OrbESP and v:IsA("BasePart") and (v.Name:lower():find("orb") or v.Name:lower():find("coin")) then
            drawObj = Drawing.new("Text") text = "Orb"
        end

        if drawObj then
            drawObj.Size = 14
            drawObj.Center = true
            drawObj.Outline = true
            drawObj.Color = Color3.fromRGB(0, 255, 0)
            drawObj.Text = text
            table.insert(ESP_Objects, drawObj)
            -- Store the instance inside the drawing object for updates
            drawObj.Instance = v
        end
    end
end

local function updateESP()
    for _, draw in ipairs(ESP_Objects) do
        local inst = draw.Instance
        if inst and inst.Parent then
            local pos = inst:IsA("Model") and inst:FindFirstChild("HumanoidRootPart") and inst.HumanoidRootPart.Position or (inst:IsA("BasePart") and inst.Position)
            if pos then
                local screen, onScreen = Cam:WorldToViewportPoint(pos)
                if onScreen then
                    draw.Position = Vector2.new(screen.X, screen.Y)
                    draw.Visible = true
                else
                    draw.Visible = false
                end
            end
        else
            draw.Visible = false
        end
    end
end

--============================================================
-- MAIN LOOPS
--============================================================
local lastSwing, lastSell = 0, 0
local flyBV, noclipConn, infJumpConn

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
    if Config.AutoFarm and hrp then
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
    if Config.AutoCollect and hrp then
        for _, v in ipairs(WS:GetDescendants()) do
            if v:IsA("BasePart") and (v.Name:lower():find("orb") or v.Name:lower():find("coin")) then
                if (hrp.Position - v.Position).Magnitude <= Config.CollectRange then
                    pcall(function() hrp.CFrame = v.CFrame end)
                end
            end
        end
    end

    -- Kill Aura & Bring
    if (Config.KillAura or Config.BringEnemies) and hrp then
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

    -- Fly (Mobile optimized)
    if Config.Fly and hrp and hum then
        if not flyBV then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            flyBV.Parent = hrp
        end
        hrp.Velocity = Vector3.zero
        local moveDir = hum.MoveDirection
        local vertical = UIS:IsKeyDown(Enum.KeyCode.Space) and Vector3.new(0,1,0) or (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and Vector3.new(0,-1,0) or Vector3.zero)
        if moveDir.Magnitude > 0 or vertical.Magnitude > 0 then
            flyBV.Velocity = (moveDir * Config.FlySpeed) + (vertical * Config.FlySpeed)
        else
            flyBV.Velocity = Vector3.zero
        end
    elseif flyBV then
        flyBV:Destroy() flyBV = nil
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

        -- Noclip
        if Config.Noclip and getChar() then
            for _, v in pairs(getChar():GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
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
LP.Idled:Connect(function()
    if Config.AntiAfk then
        local VirtualUser = game:GetService("VirtualUser")
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- Refresh ESP when toggled
local function refreshESP() task.spawn(createESP) end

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
PlayerSec:NewToggle("Fly (Joystick)", "Use joystick to fly, space to go up", function(s) Config.Fly = s end)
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