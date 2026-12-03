--[[ Bone Farm Mini - Blox Fruits (Sea 3)
     Auto Farm Bone + Auto Quest, Fast Attack (bat/tat), Giam Lag, Anti AFK
     Menu nho, co nut thu gon. ]]

if getgenv().BoneMiniStop then pcall(getgenv().BoneMiniStop) end

local Players       = game:GetService("Players")
local RS            = game:GetService("ReplicatedStorage")
local TweenService  = game:GetService("TweenService")
local UIS           = game:GetService("UserInputService")
local RunService    = game:GetService("RunService")
local Lighting      = game:GetService("Lighting")
local VirtualUser   = game:GetService("VirtualUser")
local Workspace     = game:GetService("Workspace")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer
while not LP do task.wait() LP = Players.LocalPlayer end

local CFG = { Bone = false, Fast = false, Lag = false }
local alive = true
local conns = {}
local function keep(c) conns[#conns + 1] = c return c end

-- ====== DU LIEU BONE (lay tu HiruHub) ======
local QUEST_NPC = CFrame.new(-9516.99316, 172.017181, 6078.46533)
local MOB_SPOT  = CFrame.new(-9495.68066, 453.58624, 5977.34863)
local MOBS = { ["Reborn Skeleton"] = true, ["Living Zombie"] = true,
               ["Demonic Soul"] = true, ["Posessed Mummy"] = true }
local QUESTS = { {"HauntedQuest2", 2}, {"HauntedQuest2", 1}, {"HauntedQuest1", 1}, {"HauntedQuest1", 2} }
local questIdx = 1
local HOVER, SPEED = 18, 250

local function isSea3()
    return game.PlaceId == 7449423635 or game.PlaceId == 100117331123089
end

local function getChar()
    local c = LP.Character
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return c, h, r end
end

-- ====== UI ======
local statusLabel
local function setStatus(t) if statusLabel then statusLabel.Text = t end end

local function buildUI()
    local parent
    pcall(function() parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not parent then parent = LP:WaitForChild("PlayerGui") end
    pcall(function() local o = parent:FindFirstChild("BoneMiniGui") if o then o:Destroy() end end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "BoneMiniGui"; gui.ResetOnSpawn = false
    gui.DisplayOrder = 999; gui.Parent = parent

    local main = Instance.new("Frame")
    main.Size = UDim2.fromOffset(210, 168)
    main.Position = UDim2.new(0.5, -105, 0.2, 0)
    main.BackgroundColor3 = Color3.fromRGB(18, 14, 24)
    main.BorderSizePixel = 0; main.ClipsDescendants = true; main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", main)
    stroke.Color = Color3.fromRGB(255, 25, 50); stroke.Thickness = 1.5

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 30); bar.BackgroundColor3 = Color3.fromRGB(60, 8, 20)
    bar.BorderSizePixel = 0; bar.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -70, 1, 0); title.Position = UDim2.fromOffset(10, 0)
    title.BackgroundTransparency = 1; title.Text = "Bone Farm Mini"
    title.TextColor3 = Color3.new(1, 1, 1); title.Font = Enum.Font.GothamBold
    title.TextSize = 14; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = bar

    local function barBtn(txt, x)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(26, 22); b.Position = UDim2.new(1, x, 0, 4)
        b.BackgroundColor3 = Color3.fromRGB(110, 15, 35); b.Text = txt
        b.TextColor3 = Color3.new(1, 1, 1); b.Font = Enum.Font.GothamBold; b.TextSize = 16
        b.AutoButtonColor = true; b.Parent = bar
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
        return b
    end
    local btnCollapse = barBtn("-", -58)
    local btnClose    = barBtn("X", -30)

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -30); body.Position = UDim2.fromOffset(0, 30)
    body.BackgroundTransparency = 1; body.Parent = main
    local layout = Instance.new("UIListLayout", body)
    layout.Padding = UDim.new(0, 6); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local pad = Instance.new("UIPadding", body); pad.PaddingTop = UDim.new(0, 8)

    local function toggle(name, key)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -16, 0, 28); b.Font = Enum.Font.GothamSemibold
        b.TextSize = 13; b.TextColor3 = Color3.new(1, 1, 1); b.Parent = body
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local function refresh()
            b.Text = name .. ": " .. (CFG[key] and "BAT" or "TAT")
            b.BackgroundColor3 = CFG[key] and Color3.fromRGB(30, 140, 70) or Color3.fromRGB(70, 30, 40)
        end
        refresh()
        b.MouseButton1Click:Connect(function() CFG[key] = not CFG[key]; refresh(); return key end)
        return b
    end
    toggle("Auto Farm Bone", "Bone")
    toggle("Fast Attack", "Fast")
    local lagBtn = toggle("Giam Lag", "Lag")

    statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -16, 0, 30); statusLabel.BackgroundTransparency = 1
    statusLabel.TextColor3 = Color3.fromRGB(200, 200, 210); statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 12; statusLabel.TextWrapped = true; statusLabel.Text = "San sang"
    statusLabel.Parent = body

    -- thu gon
    local collapsed = false
    btnCollapse.MouseButton1Click:Connect(function()
        collapsed = not collapsed
        body.Visible = not collapsed
        main.Size = collapsed and UDim2.fromOffset(210, 30) or UDim2.fromOffset(210, 168)
        btnCollapse.Text = collapsed and "+" or "-"
    end)
    btnClose.MouseButton1Click:Connect(function() if getgenv().BoneMiniStop then getgenv().BoneMiniStop() end end)

    -- keo menu (chuot + cam ung)
    local dragging, dragStart, startPos
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    return gui
end

local gui = buildUI()

-- ====== ANTI AFK ======
keep(LP.Idled:Connect(function()
    pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
end))

-- ====== GIAM LAG ======
local function lite(o)
    pcall(function()
        if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke")
            or o:IsA("Fire") or o:IsA("Sparkles") then
            o.Enabled = false
        elseif o:IsA("PostEffect") or o:IsA("Atmosphere") then
            if o:IsA("PostEffect") then o.Enabled = false end
        end
    end)
end
local lagDone, lagConn = false, nil
local function applyLag()
    if lagDone then return end
    lagDone = true
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function()
        Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9; Lighting.Brightness = 2
        for _, v in ipairs(Lighting:GetChildren()) do lite(v) end
        local t = Workspace:FindFirstChildOfClass("Terrain")
        if t then t.WaterWaveSize = 0; t.WaterWaveSpeed = 0; t.WaterReflectance = 0; t.WaterTransparency = 1 end
    end)
    task.spawn(function()
        local n = 0
        for _, o in ipairs(Workspace:GetDescendants()) do
            if not alive then return end
            if o:IsA("BasePart") then
                if not (LP.Character and o:IsDescendantOf(LP.Character)) then
                    pcall(function() o.CastShadow = false; o.Material = Enum.Material.SmoothPlastic end)
                end
            else lite(o) end
            n += 1
            if n % 250 == 0 then task.wait() end -- khong dung hinh, khong crash
        end
    end)
    lagConn = Workspace.DescendantAdded:Connect(lite)
end
local function removeLag()
    if lagConn then lagConn:Disconnect(); lagConn = nil end
    lagDone = false
end
task.spawn(function()
    while alive do
        task.wait(1)
        if CFG.Lag then applyLag() elseif lagDone then removeLag() end
    end
end)

-- ====== VU KHI + DI CHUYEN ======
local function isWeapon(t)
    local wt = t:GetAttribute("WeaponType")
    return t:IsA("Tool") and (wt == "Melee" or wt == "Sword" or t.ToolTip == "Melee" or t.ToolTip == "Sword")
end
local function equip()
    local c, h = getChar()
    if not c then return end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur and isWeapon(cur) then return cur end
    for _, t in ipairs(LP.Backpack:GetChildren()) do
        if isWeapon(t) then pcall(function() h:EquipTool(t) end) return t end
    end
end

local function moveTo(cf)
    local c, h, r = getChar()
    if not r then return end
    local d = (r.Position - cf.Position).Magnitude
    if d <= 60 then
        r.CFrame = cf
        r.AssemblyLinearVelocity = Vector3.zero
        return
    end
    local dur = d / SPEED
    local tw = TweenService:Create(r, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = cf })
    tw:Play()
    local t0 = tick()
    while alive and CFG.Bone and tw.PlaybackState == Enum.PlaybackState.Playing and tick() - t0 < dur + 2 do
        if not getChar() then break end
        task.wait()
    end
    pcall(function() tw:Cancel() end)
end

-- noclip khi dang farm (tranh roi / ket)
keep(RunService.Stepped:Connect(function()
    if not CFG.Bone then return end
    local c = LP.Character
    if not c then return end
    for _, p in ipairs(c:GetChildren()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end))

-- ====== NHIEM VU ======
local function hasQuest()
    local ok, res = pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        if not pg then return false end
        local tq = pg:FindFirstChild("TrackedQuestFrame")
        if tq and tq.Enabled and tq:FindFirstChild("Frame") and tq.Frame.Visible then return true end
        local q = pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Quest")
        if q and q.Visible then
            local ti = q:FindFirstChild("Container") and q.Container:FindFirstChild("QuestTitle")
            ti = ti and ti:FindFirstChild("Title")
            return ti ~= nil and ti.Text ~= "" and ti.Text ~= "QUEST"
        end
        return false
    end)
    return ok and res
end

local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local function takeQuest()
    setStatus("Dang nhan nhiem vu...")
    moveTo(QUEST_NPC + Vector3.new(0, 4, 3))
    local c, h, r = getChar()
    if not r or (r.Position - QUEST_NPC.Position).Magnitude > 25 then return end
    task.wait(0.4)
    if hasQuest() then return end
    local q = QUESTS[questIdx]
    pcall(function() CommF:InvokeServer("StartQuest", q[1], q[2]) end)
    task.wait(1)
    if not hasQuest() then questIdx = questIdx % #QUESTS + 1 end
end

local function nearestMob(pos)
    local best, bd
    local folder = Workspace:FindFirstChild("Enemies")
    if not folder then return end
    for _, e in ipairs(folder:GetChildren()) do
        if MOBS[e.Name] then
            local h, r = e:FindFirstChildOfClass("Humanoid"), e:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then
                local d = (r.Position - pos).Magnitude
                if not bd or d < bd then best, bd = e, d end
            end
        end
    end
    return best
end

-- ====== FAST ATTACK (cach tu HiruHub) ======
local Modules = RS:FindFirstChild("Modules")
local Net = Modules and Modules:FindFirstChild("Net")
local idRemote, idValue
local function scanId()
    for _, n in ipairs({ "Util", "Common", "Remotes", "Assets", "FX" }) do
        local f = RS:FindFirstChild(n)
        if f then
            for _, v in ipairs(f:GetChildren()) do
                if v:IsA("RemoteEvent") and v:GetAttribute("Id") then idRemote, idValue = v, v:GetAttribute("Id") end
            end
            keep(f.ChildAdded:Connect(function(v)
                if v:IsA("RemoteEvent") and v:GetAttribute("Id") then idRemote, idValue = v, v:GetAttribute("Id") end
            end))
        end
    end
end
pcall(scanId)

local function fastAttackOnce()
    local c, h, r = getChar()
    if not c or not Net then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if not tool then return end
    local wt = tool:GetAttribute("WeaponType")
    if wt ~= "Melee" and wt ~= "Sword" then return end
    local folder = Workspace:FindFirstChild("Enemies")
    if not folder then return end
    local targets, count = {}, 0
    for _, e in ipairs(folder:GetChildren()) do
        local eh, er = e:FindFirstChildOfClass("Humanoid"), e:FindFirstChild("HumanoidRootPart")
        if eh and er and eh.Health > 0 and (er.Position - r.Position).Magnitude <= 60 then
            for _, p in ipairs(e:GetChildren()) do
                if p:IsA("BasePart") then targets[#targets + 1] = { e, p } end
            end
            count += 1
            if count >= 5 then break end
        end
    end
    if #targets == 0 then return end
    local seedRF = Net:FindFirstChild("seed")
    local RA, RH = Net:FindFirstChild("RE/RegisterAttack"), Net:FindFirstChild("RE/RegisterHit")
    if not (seedRF and RA and RH) then return end
    local seed = seedRF:InvokeServer()
    RA:FireServer()
    local head = targets[1][1]:FindFirstChild("Head") or targets[1][2]
    RH:FireServer(head, targets, {})
    if idRemote and idValue and type(seed) == "number" and bit32 and cloneref then
        local k = math.floor((Workspace:GetServerTimeNow() / 10) % 10) + 1
        local name = string.gsub("RE/RegisterHit", ".", function(ch)
            return string.char(bit32.bxor(string.byte(ch), k))
        end)
        local code = bit32.bxor(idValue + 909090, seed * 2)
        cloneref(idRemote):FireServer(name, code, head, targets)
    end
end

task.spawn(function()
    while alive do
        task.wait(0.08)
        if CFG.Fast then pcall(fastAttackOnce) end
    end
end)

-- ====== VONG LAP AUTO FARM BONE ======
local function farmStep()
    local c, h, r = getChar()
    if not r then setStatus("Cho hoi sinh...") return end
    if not isSea3() then setStatus("Hay qua Sea 3 (Third Sea)") return end
    if not hasQuest() then takeQuest() return end
    local mob = nearestMob(r.Position)
    if not mob then setStatus("Dang di toi khu quai...") moveTo(MOB_SPOT) return end
    setStatus("Dang farm: " .. mob.Name)
    local t0 = tick()
    while alive and CFG.Bone and tick() - t0 < 40 do
        local _, hum, root = getChar()
        local mh, mr = mob:FindFirstChildOfClass("Humanoid"), mob:FindFirstChild("HumanoidRootPart")
        if not root or not mob.Parent or not mh or not mr or mh.Health <= 0 or not hasQuest() then break end
        moveTo(CFrame.new(mr.Position + Vector3.new(0, HOVER, 0)))
        local tool = equip()
        if not CFG.Fast and tool then pcall(function() tool:Activate() end) end
        task.wait()
    end
end

task.spawn(function()
    while alive do
        task.wait(0.1)
        if CFG.Bone then
            local ok = pcall(farmStep)
            if not ok then task.wait(0.5) end
        end
    end
end)

getgenv().BoneMiniStop = function()
    alive = false
    CFG.Bone, CFG.Fast, CFG.Lag = false, false, false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if lagConn then pcall(function() lagConn:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    getgenv().BoneMiniStop = nil
end
