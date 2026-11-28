--[[
    REALISTIC BEEZY - PROXIMA-STYLE NINJA LEGENDS HUB
    Mobile-first / Delta-compatible PlayerGui UI.

    Important: Game-specific RemoteEvents are discovered by exact name under
    ReplicatedStorage.Events. The original script's remote names are not
    verified against the live game; missing remotes are reported, never faked.
]]
local ok, fatal = pcall(function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")
    local StarterGui = game:GetService("StarterGui")
    local TeleportService = game:GetService("TeleportService")
    local player = Players.LocalPlayer
    assert(player, "Run from a client executor")

    local old = player:FindFirstChildOfClass("PlayerGui") and player.PlayerGui:FindFirstChild("RealisticBeezyProxima")
    if old then old:Destroy() end

    local State = {
        AutoSwing=false, AutoSell=false, AutoFarm=false, AutoBoss=false, AutoHoops=false,
        AutoChi=false, AutoChiFast=false, AutoCoins=false, AutoCoinsFast=false, AutoChests=false,
        AutoRank=false, AutoSwords=false, AutoBelts=false, AutoEvolve=false, AutoHatch=false,
        UnlockIslands=false, UnlockShurikens=false, Speed=false, InfiniteJump=false, Noclip=false,
        AntiAFK=false, PlayerESP=false, EnemyESP=false, FullBright=false, RemoveFog=false,
        WalkSpeed=60, SwingDelay=0.08, SelectedEgg="Basic Egg", Running=true
    }

    local function notify(msg)
        pcall(function() StarterGui:SetCore("SendNotification", {Title="Realistic Beezy", Text=tostring(msg), Duration=3}) end)
    end
    local function getChar() return player.Character end
    local function getHum() local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
    local function getRoot() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
    local function findEvent(name)
        local folder = ReplicatedStorage:FindFirstChild("Events")
        local obj = folder and folder:FindFirstChild(name)
        if obj and obj:IsA("RemoteEvent") then return obj end
        return nil
    end
    local lastRemoteNotice = {}
    local function fireEvent(name, ...)
        local args = {...}
        local remote = findEvent(name)
        if not remote then
            if not lastRemoteNotice[name] or os.clock()-lastRemoteNotice[name] > 8 then
                lastRemoteNotice[name]=os.clock()
                warn("[Beezy] Remote unavailable: ReplicatedStorage.Events."..name)
            end
            return false
        end
        local success, err = pcall(function() remote:FireServer(unpack(args)) end)
        if not success then warn("[Beezy] "..name.." failed: "..tostring(err)) end
        return success
    end
    local function descendants()
        return Workspace:GetDescendants()
    end
    local function findCollectibles(patterns)
        local found = {}
        for _,obj in ipairs(descendants()) do
            if obj:IsA("BasePart") then
                local n=obj.Name:lower()
                for _,pat in ipairs(patterns) do
                    if n==pat or n:find(pat,1,true) then table.insert(found,obj); break end
                end
            end
        end
        return found
    end
    local function nearestNPC(maxDistance, bossOnly)
        local root=getRoot(); if not root then return nil end
        local best, bestD
        for _,obj in ipairs(descendants()) do
            if obj:IsA("Model") and obj~=getChar() and not Players:GetPlayerFromCharacter(obj) then
                local hum=obj:FindFirstChildOfClass("Humanoid")
                local part=obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                local name=obj.Name:lower()
                local isBoss=name:find("boss",1,true) or name:find("eternal",1,true) or name:find("magma",1,true)
                if hum and hum.Health>0 and part and (not bossOnly or isBoss) then
                    local d=(root.Position-part.Position).Magnitude
                    if d<(maxDistance or 500) and (not bestD or d<bestD) then best,bestD=part,d end
                end
            end
        end
        return best
    end

    -- GUI bootstrap: PlayerGui is deliberately used because this is the path
    -- confirmed working in the user's Delta test.
    local gui=Instance.new("ScreenGui")
    gui.Name="RealisticBeezyProxima"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; gui.DisplayOrder=999
    gui.Parent=player:WaitForChild("PlayerGui")

    local C={BG=Color3.fromRGB(13,16,24),Panel=Color3.fromRGB(22,27,39),Panel2=Color3.fromRGB(31,38,54),Accent=Color3.fromRGB(111,91,255),Cyan=Color3.fromRGB(69,202,255),Text=Color3.fromRGB(241,244,255),Muted=Color3.fromRGB(151,163,187),Green=Color3.fromRGB(53,190,125),Red=Color3.fromRGB(218,75,94),Border=Color3.fromRGB(55,66,88)}
    local function make(class,props,parent)
        local x=Instance.new(class); for k,v in pairs(props or {}) do x[k]=v end; x.Parent=parent; return x
    end
    local function round(x,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 9); c.Parent=x end
    local function stroke(x) local s=Instance.new("UIStroke"); s.Color=C.Border; s.Thickness=1; s.Transparency=.15; s.Parent=x end

    local window=make("Frame",{Name="Window",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(560,440),BackgroundColor3=C.BG,BorderSizePixel=0,ClipsDescendants=true},gui); round(window,14); stroke(window)
    local top=make("Frame",{Size=UDim2.new(1,0,0,54),BackgroundColor3=C.Panel,BorderSizePixel=0},window); round(top,14)
    make("Frame",{Position=UDim2.new(0,0,1,-14),Size=UDim2.new(1,0,0,14),BackgroundColor3=C.Panel,BorderSizePixel=0},top)
    make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(15,6),Size=UDim2.new(1,-120,0,24),Font=Enum.Font.GothamBold,Text="REALISTIC BEEZY",TextSize=17,TextColor3=C.Text,TextXAlignment=Enum.TextXAlignment.Left},top)
    make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(16,29),Size=UDim2.new(1,-130,0,16),Font=Enum.Font.Gotham,Text="NINJA LEGENDS  •  PROXIMA-STYLE MOBILE",TextSize=9,TextColor3=C.Cyan,TextXAlignment=Enum.TextXAlignment.Left},top)
    local close=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-9,.5,0),Size=UDim2.fromOffset(36,34),BackgroundColor3=C.Red,Text="×",TextColor3=C.Text,TextSize=22,Font=Enum.Font.GothamBold,BorderSizePixel=0},top); round(close,8)
    local mini=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-51,.5,0),Size=UDim2.fromOffset(34,34),BackgroundColor3=C.Panel2,Text="–",TextColor3=C.Text,TextSize=22,Font=Enum.Font.GothamBold,BorderSizePixel=0},top); round(mini,8)
    local nav=make("ScrollingFrame",{Position=UDim2.fromOffset(9,63),Size=UDim2.new(1,-18,0,42),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new()},window)
    make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},nav)
    local pages=make("Frame",{Position=UDim2.fromOffset(9,112),Size=UDim2.new(1,-18,1,-121),BackgroundColor3=C.Panel,BorderSizePixel=0},window); round(pages,10)
    local pageMap={}; local selected; local reopen
    local function newPage(name)
        local page=make("ScrollingFrame",{Name=name,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},pages)
        make("UIPadding",{PaddingTop=UDim.new(0,11),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,11),PaddingRight=UDim.new(0,11)},page)
        local layout=make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},page)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() page.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+24) end)
        pageMap[name]=page
        local tab=make("TextButton",{Size=UDim2.fromOffset(94,35),BackgroundColor3=C.Panel2,Text=name,TextColor3=C.Muted,TextSize=11,Font=Enum.Font.GothamSemibold,BorderSizePixel=0},nav); round(tab,8)
        tab.Activated:Connect(function()
            for n,p in pairs(pageMap) do p.Visible=n==name end
            for _,b in ipairs(nav:GetChildren()) do if b:IsA("TextButton") then b.BackgroundColor3=(b==tab) and C.Accent or C.Panel2; b.TextColor3=(b==tab) and C.Text or C.Muted end end
            selected=name
        end)
        if not selected then selected=name; page.Visible=true; tab.BackgroundColor3=C.Accent; tab.TextColor3=C.Text end
        return page
    end
    local function section(page,title)
        make("TextLabel",{Size=UDim2.new(1,0,0,21),BackgroundTransparency=1,Text=string.upper(title),TextColor3=C.Cyan,TextSize=10,Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left},page)
    end
    local function baseRow(page,h)
        local f=make("Frame",{Size=UDim2.new(1,0,0,h or 52),BackgroundColor3=C.Panel2,BorderSizePixel=0},page); round(f,9); return f
    end
    local function toggle(page,title,desc,key,callback)
        local row=baseRow(page,54)
        make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(11,6),Size=UDim2.new(1,-91,0,20),Text=title,TextColor3=C.Text,TextSize=12,Font=Enum.Font.GothamSemibold,TextXAlignment=Enum.TextXAlignment.Left},row)
        make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(11,27),Size=UDim2.new(1,-91,0,17),Text=desc or "",TextColor3=C.Muted,TextSize=9,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left},row)
        local state=false
        local b=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-9,.5,0),Size=UDim2.fromOffset(58,30),BackgroundColor3=C.BG,Text="OFF",TextColor3=C.Muted,TextSize=10,Font=Enum.Font.GothamBold,BorderSizePixel=0},row); round(b,8)
        local function set(v)
            state=v; State[key]=v; b.Text=v and "ON" or "OFF"; b.BackgroundColor3=v and C.Green or C.BG; b.TextColor3=C.Text
            if callback then local ok2,err=pcall(callback,v); if not ok2 then warn("[Beezy] "..title..": "..tostring(err)); notify(title.." error - check console") end end
        end
        b.Activated:Connect(function() set(not state) end); return set
    end
    local function action(page,title,desc,callback)
        local row=baseRow(page,48)
        make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(11,0),Size=UDim2.new(1,-105,1,0),Text=title,TextColor3=C.Text,TextSize=12,Font=Enum.Font.GothamSemibold,TextXAlignment=Enum.TextXAlignment.Left},row)
        local b=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-8,.5,0),Size=UDim2.fromOffset(84,31),BackgroundColor3=C.Accent,Text="RUN",TextColor3=C.Text,TextSize=10,Font=Enum.Font.GothamBold,BorderSizePixel=0},row); round(b,8)
        b.Activated:Connect(function() local ok2,err=pcall(callback); if not ok2 then warn("[Beezy] "..tostring(err)); notify("Action failed - check console") end end)
    end
    local function slider(page,title,minV,maxV,defaultV,callback)
        local row=baseRow(page,58)
        local label=make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(11,5),Size=UDim2.new(1,-20,0,18),Text=title..": "..tostring(defaultV),TextColor3=C.Text,TextSize=11,Font=Enum.Font.GothamSemibold,TextXAlignment=Enum.TextXAlignment.Left},row)
        local bar=make("Frame",{Position=UDim2.new(0,11,0,33),Size=UDim2.new(1,-22,0,8),BackgroundColor3=C.BG,BorderSizePixel=0},row); round(bar,5)
        local fill=make("Frame",{Size=UDim2.new((defaultV-minV)/(maxV-minV),0,1,0),BackgroundColor3=C.Accent,BorderSizePixel=0},bar); round(fill,5)
        local knob=make("TextButton",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new((defaultV-minV)/(maxV-minV),0,.5,0),Size=UDim2.fromOffset(18,18),BackgroundColor3=C.Text,Text="",BorderSizePixel=0},bar); round(knob,9)
        local dragging=false
        local function update(x)
            local a=math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1); local v=math.floor(minV+(maxV-minV)*a+.5)
            fill.Size=UDim2.new(a,0,1,0); knob.Position=UDim2.new(a,0,.5,0); label.Text=title..": "..v; callback(v)
        end
        knob.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true end end)
        UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then update(i.Position.X) end end)
        UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
        bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then update(i.Position.X) end end)
    end

    -- FARM TAB
    local farm=newPage("Farm"); section(farm,"Combat and farming")
    toggle(farm,"Auto Swing","Activates equipped sword at selected speed","AutoSwing")
    toggle(farm,"Auto Sell","Uses SellCoins / Sell if those remotes exist","AutoSell")
    toggle(farm,"Auto Farm NPCs","Moves beside nearest living NPC","AutoFarm")
    toggle(farm,"Auto Farm Boss","Targets a nearby model named boss / eternal / magma","AutoBoss")
    toggle(farm,"Auto Hoops","Moves through hoop/ring parts found in Workspace","AutoHoops")
    slider(farm,"Swing delay × 100",2,30,8,function(v) State.SwingDelay=v/100 end)
    action(farm,"Find nearest NPC","Teleport beside nearest living NPC",function() local p=nearestNPC(1000,false); local r=getRoot(); if p and r then r.CFrame=CFrame.new(p.Position+Vector3.new(0,0,4)); notify("Moved to "..p.Parent.Name) else notify("No NPC found") end end)
    action(farm,"Find nearest boss",nil,function() local p=nearestNPC(3000,true); local r=getRoot(); if p and r then r.CFrame=CFrame.new(p.Position+Vector3.new(0,0,5)); notify("Moved to "..p.Parent.Name) else notify("No boss model found") end end)

    -- CHI TAB
    local chi=newPage("Chi"); section(chi,"Chi collection")
    toggle(chi,"Auto Collect Chi","Moves to parts with chi in their names","AutoChi")
    toggle(chi,"Fast Chi + Coins","Rapidly cycles chi and coin parts","AutoChiFast")
    action(chi,"Collect visible Chi now",nil,function() local r=getRoot(); if not r then return end; local list=findCollectibles({"chi","chiorb"}); for i=1,math.min(#list,40) do if not State.Running then break end; r.CFrame=CFrame.new(list[i].Position+Vector3.new(0,3,0)); task.wait(.06) end; notify("Visited "..math.min(#list,40).." Chi objects") end)

    -- COINS TAB
    local coins=newPage("Coins"); section(coins,"Coins and chests")
    toggle(coins,"Auto Coins Farm","Moves through coin parts","AutoCoins")
    toggle(coins,"Fast Coins","Faster coin collection cycle","AutoCoinsFast")
    toggle(coins,"Auto Chests","Moves to chest parts and tries ChestCollect remote","AutoChests")
    action(coins,"Collect coins now",nil,function() local r=getRoot(); if not r then return end; local list=findCollectibles({"coin","coins","coinpart"}); for i=1,math.min(#list,50) do r.CFrame=CFrame.new(list[i].Position+Vector3.new(0,3,0)); task.wait(.04) end; notify("Visited "..math.min(#list,50).." coin objects") end)
    action(coins,"Collect chests now",nil,function() local r=getRoot(); if not r then return end; local list=findCollectibles({"chest"}); for i=1,math.min(#list,30) do r.CFrame=CFrame.new(list[i].Position+Vector3.new(0,3,0)); task.wait(.08); fireEvent("ChestCollect") end; notify("Checked "..math.min(#list,30).." chest objects") end)

    -- RANK TAB
    local rank=newPage("Rank"); section(rank,"Rank and upgrades")
    toggle(rank,"Auto Buy Rank","Tries Events.BuyRank every 1.5 sec","AutoRank")
    toggle(rank,"Auto Buy Swords","Tries Events.BuySword every 1.5 sec","AutoSwords")
    toggle(rank,"Auto Buy Belts","Tries Events.BuyBelt every 1.5 sec","AutoBelts")
    toggle(rank,"Unlock Islands","Tries UnlockIsland IDs 1–20","UnlockIslands")
    toggle(rank,"Unlock Shurikens","Tries UnlockShuriken IDs 1–15","UnlockShurikens")
    action(rank,"Buy next rank once",nil,function() if not fireEvent("BuyRank") then notify("BuyRank remote not found") end end)
    action(rank,"Buy sword once",nil,function() if not fireEvent("BuySword") then notify("BuySword remote not found") end end)
    action(rank,"Buy belt once",nil,function() if not fireEvent("BuyBelt") then notify("BuyBelt remote not found") end end)
    action(rank,"Check game remotes","Reports which expected remotes exist",function() local names={"Swing","Attack","SellCoins","Sell","BuyRank","BuySword","BuyBelt","ChestCollect","EvolvePet","EquipBestPets","UnequipAllPets","HatchEgg","UnlockIsland","UnlockShuriken"}; local yes,no={},{}; for _,n in ipairs(names) do if findEvent(n) then table.insert(yes,n) else table.insert(no,n) end end; notify("Found "..#yes.." / "..#names.." expected remotes; see console"); print("[Beezy] Remotes found: "..table.concat(yes,", ")); print("[Beezy] Missing: "..table.concat(no,", ")) end)

    -- ELEMENTS TAB
    local elements=newPage("Elements"); section(elements,"Element unlocks and mastery")
    local elementNames={"Fire","Water","Lightning","Ice","Earth","Wind","Light","Dark"}
    action(elements,"Unlock All Elements","Attempts the game's element unlock remote when present",function()
        local candidates={"UnlockElement","BuyElement","UnlockElements","BuyElements"}
        local remoteName,remote
        for _,name in ipairs(candidates) do
            remote=findEvent(name)
            if remote then remoteName=name; break end
        end
        if not remote then
            warn("[Beezy] No supported element-unlock RemoteEvent found under ReplicatedStorage.Events")
            notify("Element unlock remote not found; check console")
            return
        end
        local sent,failed=0,0
        for _,elementName in ipairs(elementNames) do
            local success,err=pcall(function() remote:FireServer(elementName) end)
            if success then sent=sent+1 else failed=failed+1; warn("[Beezy] Element "..elementName..": "..tostring(err)) end
            task.wait(0.12)
        end
        print("[Beezy] Element unlock requests sent via "..remoteName..": "..sent.."; failed: "..failed)
        notify("Sent "..sent.." element unlock requests; server may require different arguments")
    end)
    action(elements,"Check Element Support","Lists element-related remotes without invoking them",function()
        local found={}
        for _,obj in ipairs(ReplicatedStorage:GetDescendants()) do
            if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) and obj.Name:lower():find("element",1,true) then
                table.insert(found,obj:GetFullName())
            end
        end
        if #found==0 then
            print("[Beezy] No element-related remotes found in ReplicatedStorage")
            notify("No element remotes detected")
        else
            print("[Beezy] Element remotes:\n"..table.concat(found,"\n"))
            notify("Found "..#found.." element-related remotes; see console")
        end
    end)

    -- PETS TAB
    local pets=newPage("Pets"); section(pets,"Pet evolution and eggs")
    toggle(pets,"Auto Evolve Pets","Tries Events.EvolvePet every 2 seconds","AutoEvolve")
    toggle(pets,"Auto Hatch Selected Egg","Tries Events.HatchEgg every 1.5 seconds","AutoHatch")
    action(pets,"Equip best pets",nil,function() if not fireEvent("EquipBestPets") then notify("EquipBestPets remote not found") end end)
    action(pets,"Unequip all pets",nil,function() if not fireEvent("UnequipAllPets") then notify("UnequipAllPets remote not found") end end)
    action(pets,"Evolve pets once",nil,function() if not fireEvent("EvolvePet") then notify("EvolvePet remote not found") end end)
    action(pets,"Hatch selected egg once","Egg selection name is shown in console; server arguments may differ",function() print("[Beezy] Selected egg: "..State.SelectedEgg); if not fireEvent("HatchEgg",State.SelectedEgg) then notify("HatchEgg remote missing; game may require different arguments") end end)
    action(pets,"Cycle egg selection",nil,function() local eggs={"Basic Egg","Shadow Egg","Lightning Egg","Ice Egg","Lava Egg","Gold Egg","Crystal Egg","Dragon Egg","Galaxy Egg","Mythical Egg","Legendary Egg"}; local at=table.find(eggs,State.SelectedEgg) or 1; State.SelectedEgg=eggs[at%#eggs+1]; notify("Selected: "..State.SelectedEgg) end)

    -- PLAYER TAB
    local playerPage=newPage("Player"); section(playerPage,"Movement")
    toggle(playerPage,"Speed Boost","Sets local Humanoid WalkSpeed","Speed",function(v) local h=getHum(); if h then h.WalkSpeed=v and State.WalkSpeed or 16 end end)
    slider(playerPage,"Walk speed",16,150,60,function(v) State.WalkSpeed=v; if State.Speed then local h=getHum(); if h then h.WalkSpeed=v end end end)
    toggle(playerPage,"Infinite Jump","Allows repeated jump requests","InfiniteJump")
    toggle(playerPage,"Noclip","Disables character part collisions while enabled","Noclip")
    toggle(playerPage,"Anti-AFK","Uses protected VirtualUser idle handler","AntiAFK")
    action(playerPage,"Teleport to spawn","Uses current spawn location when available",function() local r=getRoot(); local spawn=Workspace:FindFirstChildWhichIsA("SpawnLocation",true); if r and spawn then r.CFrame=spawn.CFrame+Vector3.new(0,5,0) else notify("No SpawnLocation found") end end)
    action(playerPage,"Teleport to named island","Finds an island model with island in its name",function() local r=getRoot(); if not r then return end; for _,o in ipairs(Workspace:GetDescendants()) do if o:IsA("Model") and o.Name:lower():find("island",1,true) then local p=o:FindFirstChildWhichIsA("BasePart",true); if p then r.CFrame=p.CFrame+Vector3.new(0,8,0); notify("Moved to "..o.Name); return end end end; notify("No island model found") end)
    action(playerPage,"Respawn character",nil,function() local h=getHum(); if h then h.Health=0 end end)

    -- VISUAL TAB
    local visual=newPage("Visuals"); section(visual,"ESP and environment")
    toggle(visual,"Player ESP","Highlights other player characters","PlayerESP")
    toggle(visual,"Enemy ESP","Highlights living NPC models","EnemyESP")
    toggle(visual,"Full Bright","Brightens local lighting; restores prior values when off","FullBright",function(v) if v then State._lighting={Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,GlobalShadows=Lighting.GlobalShadows,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient}; Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.GlobalShadows=false; Lighting.Ambient=Color3.new(1,1,1); Lighting.OutdoorAmbient=Color3.new(1,1,1) else local s=State._lighting; if s then for k,val in pairs(s) do Lighting[k]=val end end end end)
    toggle(visual,"Remove Fog","Sets local FogEnd to a high value","RemoveFog",function(v) if v then State._fog=Lighting.FogEnd; Lighting.FogEnd=100000 else Lighting.FogEnd=State._fog or 1000 end end)
    action(visual,"Clear Beezy ESP",nil,function() for _,o in ipairs(Workspace:GetDescendants()) do if o:IsA("Highlight") and o.Name:find("BeezyESP") then o:Destroy() end end; notify("ESP cleared") end)

    -- MISC TAB
    local misc=newPage("Misc"); section(misc,"Utilities")
    action(misc,"Rejoin server",nil,function() TeleportService:Teleport(game.PlaceId,player) end)
    action(misc,"Server hop","Uses public server list only if executor request API exists",function() notify("Server hop needs an executor HTTP request API; not enabled in this build") end)
    action(misc,"Copy User ID",nil,function() if setclipboard then setclipboard(tostring(player.UserId)); notify("User ID copied") else notify("Clipboard API unavailable") end end)
    action(misc,"Hide / show UI","Use the floating RB button to reopen",function() window.Visible=false; reopen.Visible=true end)
    section(misc,"About")
    local info=baseRow(misc,56); make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(11,5),Size=UDim2.new(1,-20,1,-10),Text="Realistic Beezy • Ninja Legends\nMobile UI • Feature references inspired by Proxima Hub",TextColor3=C.Muted,TextSize=10,Font=Enum.Font.Gotham,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left},info)

    -- Touch + mouse dragging
    do
        local dragging=false; local dragStart; local startPos
        top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=i.Position; startPos=window.Position; i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then dragging=false end end) end end)
        UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-dragStart; window.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
    end
    local minimized=false
    mini.Activated:Connect(function() minimized=not minimized; nav.Visible=not minimized; pages.Visible=not minimized; TweenService:Create(window,TweenInfo.new(.18),{Size=UDim2.fromOffset(window.AbsoluteSize.X,minimized and 54 or math.min(440,(Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize.Y-48) or 440))}):Play() end)
    reopen=make("TextButton",{Name="BeezyReopen",AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,10,.5,0),Size=UDim2.fromOffset(48,48),BackgroundColor3=C.Accent,Text="RB",TextColor3=C.Text,TextSize=14,Font=Enum.Font.GothamBold,BorderSizePixel=0,Visible=false},gui); round(reopen,24); stroke(reopen)
    close.Activated:Connect(function() window.Visible=false; reopen.Visible=true end)
    reopen.Activated:Connect(function() window.Visible=true; reopen.Visible=false end)
    local function fit()
        local cam=Workspace.CurrentCamera; if not cam then return end
        local v=cam.ViewportSize; local w=math.max(280,math.min(560,v.X-20)); local h=math.max(310,math.min(440,v.Y-40))
        window.Size=UDim2.fromOffset(w,minimized and 54 or h)
        window.Position=UDim2.fromScale(.5,.5)
    end
    fit(); if Workspace.CurrentCamera then Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

    -- Runtime loops. All are throttled; no per-frame full-world scans.
    local lastSwing,lastSell,lastFarm,lastBoss,lastCollect,lastChest,lastUpgrade,lastPet,lastUnlock,lastHoops=0,0,0,0,0,0,0,0,0,0
    local collectIndex,hoopIndex,chestIndex=1,1,1
    RunService.Heartbeat:Connect(function()
        if not State.Running then return end
        local now=os.clock()
        if State.AutoSwing and now-lastSwing>=State.SwingDelay then
            lastSwing=now; local c=getChar(); local tool=c and c:FindFirstChildOfClass("Tool"); if tool then pcall(function() tool:Activate() end) end
            local ev=findEvent("Swing") or findEvent("Attack"); if ev then pcall(function() ev:FireServer() end) end
        end
        if State.AutoSell and now-lastSell>=1 then lastSell=now; if not fireEvent("SellCoins") then fireEvent("Sell") end end
        if State.AutoFarm and now-lastFarm>=.8 then lastFarm=now; local p=nearestNPC(250,false); local r=getRoot(); if p and r then r.CFrame=CFrame.new(p.Position+Vector3.new(0,0,4)) end end
        if State.AutoBoss and now-lastBoss>=1 then lastBoss=now; local p=nearestNPC(3000,true); local r=getRoot(); if p and r then r.CFrame=CFrame.new(p.Position+Vector3.new(0,0,5)) end end
        if (State.AutoChi or State.AutoCoins or State.AutoChiFast or State.AutoCoinsFast) and now-lastCollect>=((State.AutoChiFast or State.AutoCoinsFast) and .12 or .4) then
            lastCollect=now; local r=getRoot(); if r then local pats={}; if State.AutoChi or State.AutoChiFast then table.insert(pats,"chi") end; if State.AutoCoins or State.AutoCoinsFast or State.AutoChiFast then table.insert(pats,"coin") end; local list=findCollectibles(pats); if #list>0 then collectIndex=((collectIndex-1)%#list)+1; r.CFrame=CFrame.new(list[collectIndex].Position+Vector3.new(0,3,0)); collectIndex=collectIndex+1 end end
        end
        if State.AutoHoops and now-lastHoops>=.5 then lastHoops=now; local r=getRoot(); if r then local list=findCollectibles({"hoop","ring"}); if #list>0 then hoopIndex=((hoopIndex-1)%#list)+1; r.CFrame=CFrame.new(list[hoopIndex].Position+Vector3.new(0,3,0)); hoopIndex=hoopIndex+1 end end end
        if State.AutoChests and now-lastChest>=1.5 then lastChest=now; local r=getRoot(); if r then local list=findCollectibles({"chest"}); if #list>0 then chestIndex=((chestIndex-1)%#list)+1; r.CFrame=CFrame.new(list[chestIndex].Position+Vector3.new(0,3,0)); chestIndex=chestIndex+1; fireEvent("ChestCollect") end end end
        if now-lastUpgrade>=1.5 then lastUpgrade=now; if State.AutoRank then fireEvent("BuyRank") end; if State.AutoSwords then fireEvent("BuySword") end; if State.AutoBelts then fireEvent("BuyBelt") end end
        if now-lastPet>=2 then lastPet=now; if State.AutoEvolve then fireEvent("EvolvePet") end; if State.AutoHatch then fireEvent("HatchEgg",State.SelectedEgg) end end
        if State.UnlockIslands and now-lastUnlock>=8 then lastUnlock=now; for i=1,20 do fireEvent("UnlockIsland",i); task.wait(.04) end end
        if State.UnlockShurikens and now-lastUnlock>=8 then lastUnlock=now; for i=1,15 do fireEvent("UnlockShuriken",i); task.wait(.04) end end
    end)

    -- Restore noclip collisions when disabled or respawning.
    local noclipOriginal={}
    RunService.Stepped:Connect(function()
        local c=getChar()
        if State.Noclip and c then
            for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then if noclipOriginal[p]==nil then noclipOriginal[p]=p.CanCollide end; p.CanCollide=false end end
        elseif next(noclipOriginal) then
            for p,v in pairs(noclipOriginal) do if p and p.Parent then p.CanCollide=v end end; table.clear(noclipOriginal)
        end
    end)
    UIS.JumpRequest:Connect(function() if State.InfiniteJump then local h=getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
    player.Idled:Connect(function() if State.AntiAFK then pcall(function() local vu=game:GetService("VirtualUser"); vu:CaptureController(); vu:ClickButton2(Vector2.new(0,0)) end) end end)
    player.CharacterAdded:Connect(function(char) task.wait(.5); local h=char:FindFirstChildOfClass("Humanoid"); if h and State.Speed then h.WalkSpeed=State.WalkSpeed end end)

    -- ESP updates at 1.5s, reuses Highlight objects rather than recreating each frame.
    local lastESP=0
    RunService.Heartbeat:Connect(function()
        if os.clock()-lastESP<1.5 then return end; lastESP=os.clock()
        local seen={}
        local function addESP(model,color)
            if not model or seen[model] then return end; seen[model]=true
            local h=model:FindFirstChild("BeezyESP")
            if not h then h=Instance.new("Highlight"); h.Name="BeezyESP"; h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Parent=model end
            h.FillColor=color; h.OutlineColor=C.Text; h.Enabled=true
        end
        if State.PlayerESP then for _,plr in ipairs(Players:GetPlayers()) do if plr~=player and plr.Character then addESP(plr.Character,Color3.fromRGB(90,170,255)) end end end
        if State.EnemyESP then for _,m in ipairs(Workspace:GetChildren()) do if m:IsA("Model") and m~=getChar() and not Players:GetPlayerFromCharacter(m) then local h=m:FindFirstChildOfClass("Humanoid"); if h and h.Health>0 then addESP(m,Color3.fromRGB(255,95,105)) end end end end
        for _,m in ipairs(Workspace:GetDescendants()) do if m:IsA("Highlight") and m.Name=="BeezyESP" and not seen[m.Parent] then m:Destroy() end end
    end)

    notify("Realistic Beezy loaded • mobile UI ready")
    print("[Realistic Beezy] Ninja Legends mobile hub loaded")
end)
if not ok then
    warn("[Realistic Beezy] STARTUP ERROR: "..tostring(fatal))
    pcall(function()
        local p=game:GetService("Players").LocalPlayer; local pg=p and p:FindFirstChildOfClass("PlayerGui"); if not pg then return end
        local g=Instance.new("ScreenGui"); g.Name="BeezyError"; g.ResetOnSpawn=false; g.Parent=pg
        local f=Instance.new("Frame"); f.Size=UDim2.new(.9,0,0,100); f.Position=UDim2.new(.05,0,.08,0); f.BackgroundColor3=Color3.fromRGB(65,20,28); f.Parent=g
        local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-12,1,-12); l.Position=UDim2.fromOffset(6,6); l.BackgroundTransparency=1; l.TextColor3=Color3.new(1,1,1); l.TextWrapped=true; l.TextScaled=true; l.Font=Enum.Font.GothamBold; l.Text="BEEZY STARTUP ERROR\n"..tostring(fatal):sub(1,350); l.Parent=f
    end)
end
