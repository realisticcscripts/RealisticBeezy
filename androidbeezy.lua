--[[
    REALISTIC BEEZY - NINJA LEGENDS (REBUILT)
    Mobile-first UI and conservative client-side helpers.
    Notes:
      * This script does not guess undocumented game RemoteEvent names.
      * Auto Sell / Pet Hatch / Island teleport require verified game-specific
        endpoints or coordinates; they are intentionally not faked here.
      * Intended for a Roblox client environment that permits local Lua execution.
]]

local function BeezyMain()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local Workspace = game:GetService("Workspace")
    local StarterGui = game:GetService("StarterGui")
    local LocalPlayer = Players.LocalPlayer

    if not LocalPlayer then
        warn("[Beezy] LocalPlayer is unavailable. Run this from a client.")
        return
    end

    -- Remove an earlier copy cleanly.
    pcall(function()
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local old = pg and pg:FindFirstChild("RealisticBeezyRebuilt")
        if old then old:Destroy() end
    end)

    local State = {
        AutoSwing = false,
        AutoFarm = false,
        ESP = false,
        InfiniteJump = false,
        Noclip = false,
        AntiAFK = false,
        SpeedEnabled = false,
        JumpEnabled = false,
        WalkSpeed = 32,
        JumpPower = 70,
    }

    local function notify(message)
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "Realistic Beezy", Text = tostring(message), Duration = 3
            })
        end)
    end

    local function character()
        return LocalPlayer.Character
    end
    local function humanoid()
        local c = character()
        return c and c:FindFirstChildOfClass("Humanoid")
    end
    local function rootPart()
        local c = character()
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "RealisticBeezyRebuilt"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local parented = false
    pcall(function()
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui", 10)
        parented = gui.Parent ~= nil
    end)
    if not parented then
        warn("[Beezy] Could not create the interface in PlayerGui.")
        return
    end

    local C = {
        Background = Color3.fromRGB(15, 18, 27),
        Panel = Color3.fromRGB(23, 28, 40),
        Panel2 = Color3.fromRGB(31, 38, 53),
        Accent = Color3.fromRGB(105, 93, 255),
        Accent2 = Color3.fromRGB(72, 196, 255),
        Text = Color3.fromRGB(240, 243, 255),
        Muted = Color3.fromRGB(153, 163, 184),
        Green = Color3.fromRGB(61, 194, 128),
        Red = Color3.fromRGB(222, 83, 99),
        Border = Color3.fromRGB(55, 64, 84),
    }

    local function corner(object, radius)
        local x = Instance.new("UICorner")
        x.CornerRadius = UDim.new(0, radius or 9)
        x.Parent = object
        return x
    end
    local function outline(object, color, thickness)
        local x = Instance.new("UIStroke")
        x.Color = color or C.Border
        x.Thickness = thickness or 1
        x.Transparency = 0.15
        x.Parent = object
        return x
    end
    local function make(className, props, parent)
        local object = Instance.new(className)
        for k, v in pairs(props or {}) do object[k] = v end
        object.Parent = parent
        return object
    end

    local screen = gui
    local window = make("Frame", {
        Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(560, 430),
        BackgroundColor3 = C.Background, BorderSizePixel = 0,
        ClipsDescendants = true,
    }, screen)
    corner(window, 14); outline(window, C.Border, 1)

    local top = make("Frame", {
        Name = "TopBar", Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = C.Panel, BorderSizePixel = 0,
    }, window)
    corner(top, 14)
    make("Frame", {Position = UDim2.new(0,0,1,-14), Size = UDim2.new(1,0,0,14), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, top)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 7),
        Size = UDim2.new(1, -120, 0, 24), Font = Enum.Font.GothamBold,
        Text = "REALISTIC BEEZY", TextSize = 17, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(17, 30),
        Size = UDim2.new(1, -130, 0, 16), Font = Enum.Font.Gotham,
        Text = "NINJA LEGENDS  •  MOBILE EDITION", TextSize = 9,
        TextColor3 = C.Accent2, TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    local close = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(38, 34), BackgroundColor3 = C.Red,
        Text = "×", TextColor3 = C.Text, TextSize = 22, Font = Enum.Font.GothamBold,
        BorderSizePixel = 0, AutoButtonColor = true,
    }, top)
    corner(close, 9)
    local minimize = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -54, 0.5, 0),
        Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.Panel2,
        Text = "–", TextColor3 = C.Text, TextSize = 22, Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
    }, top)
    corner(minimize, 9)

    local nav = make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 64), Size = UDim2.new(1, -20, 0, 42),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X,
    }, window)
    local navLayout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, nav)

    local pages = make("Frame", {
        Position = UDim2.fromOffset(10, 114), Size = UDim2.new(1, -20, 1, -124),
        BackgroundColor3 = C.Panel, BorderSizePixel = 0,
    }, window)
    corner(pages, 10)
    local pageLayout = {}
    local selectedTab

    local function makePage(name)
        local page = make("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3,
            CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        }, pages)
        make("UIPadding", {
            PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
        }, page)
        local layout = make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 24)
        end)
        pageLayout[name] = page
        local tab = make("TextButton", {
            Size = UDim2.fromOffset(106, 36), BackgroundColor3 = C.Panel2,
            Text = name, TextColor3 = C.Muted, TextSize = 12,
            Font = Enum.Font.GothamSemibold, BorderSizePixel = 0,
        }, nav)
        corner(tab, 8)
        tab.Activated:Connect(function()
            for n, p in pairs(pageLayout) do
                p.Visible = (n == name)
            end
            for _, child in ipairs(nav:GetChildren()) do
                if child:IsA("TextButton") then
                    child.BackgroundColor3 = child == tab and C.Accent or C.Panel2
                    child.TextColor3 = child == tab and C.Text or C.Muted
                end
            end
            selectedTab = name
        end)
        if not selectedTab then
            selectedTab = name
            page.Visible = true
            tab.BackgroundColor3 = C.Accent
            tab.TextColor3 = C.Text
        end
        return page
    end

    local function section(page, title)
        return make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
            Text = string.upper(title), TextColor3 = C.Accent2,
            TextSize = 10, Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, page)
    end

    local function rowBase(page, height)
        local frame = make("Frame", {
            Size = UDim2.new(1, 0, 0, height or 48),
            BackgroundColor3 = C.Panel2, BorderSizePixel = 0,
        }, page)
        corner(frame, 9)
        return frame
    end

    local function toggle(page, title, description, key, callback)
        local row = rowBase(page, 54)
        make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 7),
            Size = UDim2.new(1, -92, 0, 19), Text = title,
            TextColor3 = C.Text, TextSize = 12, Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 27),
            Size = UDim2.new(1, -92, 0, 17), Text = description or "",
            TextColor3 = C.Muted, TextSize = 9, Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local on = false
        local btn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(58, 30), BackgroundColor3 = C.Background,
            Text = "OFF", TextColor3 = C.Muted, TextSize = 10,
            Font = Enum.Font.GothamBold, BorderSizePixel = 0,
        }, row)
        corner(btn, 8)
        local function set(value)
            on = value
            State[key] = value
            btn.Text = on and "ON" or "OFF"
            btn.BackgroundColor3 = on and C.Green or C.Background
            btn.TextColor3 = C.Text
            if callback then
                local ok, err = pcall(callback, on)
                if not ok then warn("[Beezy] " .. title .. ": " .. tostring(err)) end
            end
        end
        btn.Activated:Connect(function() set(not on) end)
        return set
    end

    local function action(page, title, description, callback)
        local row = rowBase(page, 48)
        make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -110, 1, 0), Text = title,
            TextColor3 = C.Text, TextSize = 12, Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local btn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0),
            Size = UDim2.fromOffset(88, 32), BackgroundColor3 = C.Accent,
            Text = "RUN", TextColor3 = C.Text, TextSize = 10,
            Font = Enum.Font.GothamBold, BorderSizePixel = 0,
        }, row)
        corner(btn, 8)
        btn.Activated:Connect(function()
            if callback then
                local ok, err = pcall(callback)
                if not ok then warn("[Beezy] " .. tostring(err)); notify("Action failed - check console") end
            end
        end)
        return btn
    end

    local farmPage = makePage("Farm")
    section(farmPage, "Farming")
    toggle(farmPage, "Auto Swing", "Activates the currently equipped tool", "AutoSwing")
    toggle(farmPage, "Auto Farm", "Moves toward the nearest living NPC model", "AutoFarm")
    action(farmPage, "Equip best available tool", "Equips a tool already in your Backpack", function()
        local h = humanoid(); local c = character()
        if not h or not c then return end
        local best = LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
        if best then h:EquipTool(best); notify("Equipped " .. best.Name) else notify("No tool found in Backpack") end
    end)

    local playerPage = makePage("Player")
    section(playerPage, "Movement")
    toggle(playerPage, "Speed Boost", "Sets local WalkSpeed to the selected value", "SpeedEnabled", function(v)
        local h = humanoid(); if h then h.WalkSpeed = v and State.WalkSpeed or 16 end
    end)
    toggle(playerPage, "High Jump", "Sets local JumpPower to the selected value", "JumpEnabled", function(v)
        local h = humanoid(); if h then h.UseJumpPower = true; h.JumpPower = v and State.JumpPower or 50 end
    end)
    toggle(playerPage, "Infinite Jump", "Allows repeated jump requests", "InfiniteJump")
    toggle(playerPage, "Noclip", "Temporarily disables collision on your character", "Noclip")

    action(playerPage, "Reset movement settings", nil, function()
        State.SpeedEnabled = false; State.JumpEnabled = false
        local h = humanoid(); if h then h.WalkSpeed = 16; h.JumpPower = 50 end
        notify("Movement reset")
    end)

    local visualPage = makePage("Visuals")
    section(visualPage, "ESP")
    toggle(visualPage, "NPC Highlight ESP", "Highlights nearby humanoid NPCs", "ESP")
    action(visualPage, "Clear ESP", nil, function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Highlight") and obj.Name == "BeezyNPC_Highlight" then obj:Destroy() end
        end
        notify("ESP cleared")
    end)

    local utilityPage = makePage("Utilities")
    section(utilityPage, "Utilities")
    toggle(utilityPage, "Anti-AFK", "Attempts the client idle prevention API when available", "AntiAFK", function(enabled)
        if enabled then
            local ok, virtualUser = pcall(function() return game:GetService("VirtualUser") end)
            if ok and virtualUser then
                LocalPlayer.Idled:Connect(function()
                    if State.AntiAFK then
                        pcall(function()
                            virtualUser:CaptureController()
                            virtualUser:ClickButton2(Vector2.new(0, 0))
                        end)
                    end
                end)
            else
                notify("Anti-AFK API unavailable in this environment")
            end
        end
    end)
    action(utilityPage, "Rejoin server", nil, function()
        local TeleportService = game:GetService("TeleportService")
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
    action(utilityPage, "Respawn character", nil, function()
        local h = humanoid(); if h then h.Health = 0 end
    end)

    local gamePage = makePage("Game")
    section(gamePage, "Game-specific actions")
    action(gamePage, "Auto Sell", "Requires a verified Ninja Legends remote", function()
        notify("Not enabled: sell remote has not been verified")
    end)
    action(gamePage, "Pet / Egg Hatch", "Requires a verified Ninja Legends remote", function()
        notify("Not enabled: hatch remote has not been verified")
    end)
    action(gamePage, "Island Teleports", "Requires verified island coordinates", function()
        notify("Not enabled: island coordinates have not been verified")
    end)

    -- Mobile-friendly drag: supports mouse and touch input.
    do
        local dragging, dragInput, dragStart, startPos
        top.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragStart = input.Position; startPos = window.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        top.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
    end

    local minimized = false
    minimize.Activated:Connect(function()
        minimized = not minimized
        nav.Visible = not minimized
        pages.Visible = not minimized
        TweenService:Create(window, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
            Size = minimized and UDim2.fromOffset(window.AbsoluteSize.X, 54) or UDim2.fromOffset(window.AbsoluteSize.X, 430)
        }):Play()
    end)

    local reopen = make("TextButton", {
        Name = "BeezyReopen", AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(48, 48),
        BackgroundColor3 = C.Accent, Text = "RB", TextColor3 = C.Text,
        TextSize = 14, Font = Enum.Font.GothamBold, BorderSizePixel = 0,
        Visible = false,
    }, screen)
    corner(reopen, 24); outline(reopen, C.Text, 1)
    close.Activated:Connect(function() window.Visible = false; reopen.Visible = true end)
    reopen.Activated:Connect(function() window.Visible = true; reopen.Visible = false end)

    -- Responsive sizing for phones/tablets, including narrow foldable screens.
    local function fitWindow()
        local camera = Workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        local width = math.max(280, math.min(560, viewport.X - 24))
        local height = math.max(300, math.min(430, viewport.Y - 48))
        window.Size = UDim2.fromOffset(width, height)
        if minimized then window.Size = UDim2.fromOffset(width, 54) end
    end
    fitWindow()
    if Workspace.CurrentCamera then
        Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitWindow)
    end

    -- Runtime helpers are throttled and avoid scanning the whole world every frame.
    local lastFarm = 0
    RunService.Heartbeat:Connect(function()
        if State.AutoSwing then
            local c = character()
            local tool = c and c:FindFirstChildOfClass("Tool")
            if tool then pcall(function() tool:Activate() end) end
        end
        if State.AutoFarm and os.clock() - lastFarm > 0.8 then
            lastFarm = os.clock()
            local root = rootPart(); local myChar = character()
            if root then
                local nearest, nearestDistance
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj:IsA("Model") and obj ~= myChar then
                        local h = obj:FindFirstChildOfClass("Humanoid")
                        local r = obj:FindFirstChild("HumanoidRootPart")
                        if h and h.Health > 0 and r then
                            local d = (root.Position - r.Position).Magnitude
                            if d < 250 and (not nearestDistance or d < nearestDistance) then
                                nearest, nearestDistance = r, d
                            end
                        end
                    end
                end
                if nearest then root.CFrame = CFrame.new(nearest.Position + Vector3.new(0, 0, 4)) end
            end
        end
    end)

    local noclipOriginal = {}
    RunService.Stepped:Connect(function()
        local c = character()
        if State.Noclip and c then
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    if noclipOriginal[part] == nil then noclipOriginal[part] = part.CanCollide end
                    part.CanCollide = false
                end
            end
        elseif next(noclipOriginal) then
            for part, original in pairs(noclipOriginal) do
                if part and part.Parent then part.CanCollide = original end
            end
            table.clear(noclipOriginal)
        end
    end)

    UserInputService.JumpRequest:Connect(function()
        if State.InfiniteJump then
            local h = humanoid()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    local lastESP = 0
    RunService.Heartbeat:Connect(function()
        if not State.ESP or os.clock() - lastESP < 1.2 then return end
        lastESP = os.clock()
        local count = 0
        for _, obj in ipairs(Workspace:GetChildren()) do
            if count >= 60 then break end
            if obj:IsA("Model") and obj ~= character() then
                local h = obj:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                    local hi = obj:FindFirstChild("BeezyNPC_Highlight")
                    if not hi then
                        hi = Instance.new("Highlight")
                        hi.Name = "BeezyNPC_Highlight"
                        hi.FillColor = C.Accent2
                        hi.OutlineColor = C.Text
                        hi.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hi.Parent = obj
                    end
                    count += 1
                end
            end
        end
        if not State.ESP then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Highlight") and obj.Name == "BeezyNPC_Highlight" then obj:Destroy() end
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then
            if State.SpeedEnabled then h.WalkSpeed = State.WalkSpeed end
            if State.JumpEnabled then h.UseJumpPower = true; h.JumpPower = State.JumpPower end
        end
    end)

    -- Keep ESP cleanup immediate when toggled off.
    local espToggle = nil
    -- A small periodic cleanup also handles a disabled toggle without world-wide per-frame work.
    task.spawn(function()
        while gui.Parent do
            task.wait(2)
            if not State.ESP then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj:IsA("Model") then
                        local hi = obj:FindFirstChild("BeezyNPC_Highlight")
                        if hi then hi:Destroy() end
                    end
                end
            end
        end
    end)

    print("[Beezy] Rebuilt UI loaded successfully")
    notify("Loaded successfully")
end

local ok, err = xpcall(BeezyMain, function(e)
    return tostring(e) .. "\n" .. (debug and debug.traceback and debug.traceback() or "traceback unavailable")
end)
if not ok then
    warn("[Beezy] STARTUP ERROR: " .. tostring(err))
    pcall(function()
        local Players = game:GetService("Players")
        local player = Players.LocalPlayer
        local pg = player and player:FindFirstChildOfClass("PlayerGui")
        if not pg then return end
        local old = pg:FindFirstChild("BeezyStartupError")
        if old then old:Destroy() end
        local g = Instance.new("ScreenGui")
        g.Name = "BeezyStartupError"
        g.ResetOnSpawn = false
        g.Parent = pg
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0.9, 0, 0, 110)
        f.Position = UDim2.new(0.05, 0, 0.08, 0)
        f.BackgroundColor3 = Color3.fromRGB(55, 20, 25)
        f.BorderSizePixel = 0
        f.Parent = g
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 10)
        c.Parent = f
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -16, 1, -16)
        label.Position = UDim2.fromOffset(8, 8)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextWrapped = true
        label.TextScaled = true
        label.Font = Enum.Font.GothamBold
        label.Text = "BEEZY STARTUP ERROR\n" .. tostring(err):sub(1, 450)
        label.Parent = f
    end)
end
