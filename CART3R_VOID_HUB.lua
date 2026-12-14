
-- CART3R VOID HUB
-- 99 Nights in the Forest
-- Standalone client-side utility UI.
-- Server-authoritative features are marked UNVERIFIED.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local old = PG:FindFirstChild("CART3R_VOID_HUB")
if old then old:Destroy() end

local S = {
    Fly = false, Speed = false, Noclip = false, InfiniteJump = false,
    TreeESP = false, ItemESP = false, Fullbright = false,
    RemoveFog = false, RemoveSky = false, Coordinates = false,
    TreeAuraVisual = false, Range = 60, WalkSpeed = 24, FlySpeed = 45,
    FOV = 70, HipHeight = 0,
}
local connections = {}
local highlights = {}
local originalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
}
local originalSky = {}
for _, v in ipairs(Lighting:GetChildren()) do
    if v:IsA("Sky") then table.insert(originalSky, v:Clone()) end
end

local function char() return LP.Character end
local function hum()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function root()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function notify(msg)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "CART3R VOID HUB", Text = msg, Duration = 3
        })
    end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "CART3R_VOID_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = PG

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 330, 0, 430)
main.Position = UDim2.new(0.5, -165, 0.5, -215)
main.BackgroundColor3 = Color3.fromRGB(18, 22, 20)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(70, 180, 105)
stroke.Thickness = 1.2

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(26, 44, 33)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "CART3R VOID HUB"
title.TextColor3 = Color3.fromRGB(130, 255, 165)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 32, 0, 30)
close.Position = UDim2.new(1, -38, 0, 6)
close.Text = "×"
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(130, 45, 45)
close.Parent = header
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

local tabBar = Instance.new("ScrollingFrame")
tabBar.Position = UDim2.new(0, 7, 0, 48)
tabBar.Size = UDim2.new(1, -14, 0, 36)
tabBar.BackgroundTransparency = 1
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 2
tabBar.ScrollingDirection = Enum.ScrollingDirection.X
tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
tabBar.Parent = main

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    tabBar.CanvasSize = UDim2.new(0, tabLayout.AbsoluteContentSize.X + 5, 0, 0)
end)

local pages = {}
local activePage

local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Position = UDim2.new(0, 8, 0, 90)
    page.Size = UDim2.new(1, -16, 1, -98)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.Visible = false
    page.Parent = main

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0,0,0,list.AbsoluteContentSize.Y + 12)
    end)
    pages[name] = page

    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, 88, 0, 30)
    tab.BackgroundColor3 = Color3.fromRGB(38, 55, 43)
    tab.TextColor3 = Color3.fromRGB(235, 245, 235)
    tab.Font = Enum.Font.GothamSemibold
    tab.TextSize = 11
    tab.Text = name
    tab.Parent = tabBar
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 7)

    tab.Activated:Connect(function()
        if activePage then activePage.Visible = false end
        activePage = page
        page.Visible = true

        for _, b in ipairs(tabBar:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = b == tab
                    and Color3.fromRGB(55, 130, 78)
                    or Color3.fromRGB(38, 55, 43)
            end
        end
    end)

    if not activePage then
        activePage = page
        page.Visible = true
        tab.BackgroundColor3 = Color3.fromRGB(55, 130, 78)
    end
    return page
end

local function section(page, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -4, 0, 24)
    l.BackgroundTransparency = 1
    l.Text = "— " .. text .. " —"
    l.TextColor3 = Color3.fromRGB(130, 230, 155)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.Parent = page
end

local function button(page, text, callback, disabled)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 34)
    b.BackgroundColor3 = disabled
        and Color3.fromRGB(55,55,55)
        or Color3.fromRGB(39,48,42)
    b.TextColor3 = disabled
        and Color3.fromRGB(160,160,160)
        or Color3.fromRGB(245,245,245)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.Text = text
    b.AutoButtonColor = not disabled
    b.Parent = page
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    if not disabled then b.Activated:Connect(callback) end
    return b
end

local function toggle(page, label, key, callback)
    local b
    local function refresh()
        b.Text = label .. " : " .. (S[key] and "ON" or "OFF")
        b.BackgroundColor3 = S[key]
            and Color3.fromRGB(38, 105, 62)
            or Color3.fromRGB(39,48,42)
    end
    b = button(page, "", function()
        S[key] = not S[key]
        if callback then callback(S[key]) end
        refresh()
    end)
    refresh()
    return b
end

local function sliderButtons(page, label, key, step, minV, maxV)
    local b
    local function refresh()
        b.Text = label .. " : " .. tostring(S[key])
    end
    b = button(page, "", function()
        S[key] = S[key] + step
        if S[key] > maxV then S[key] = minV end
        refresh()

        if key == "WalkSpeed" then
            local h = hum()
            if h and S.Speed then h.WalkSpeed = S.WalkSpeed end
        elseif key == "FOV" then
            workspace.CurrentCamera.FieldOfView = S.FOV
        end
    end)
    refresh()
end

local function getFolders()
    local map = workspace:FindFirstChild("Map")
    return map and map:FindFirstChild("Foliage"),
        workspace:FindFirstChild("Items"), map
end

local function clearESP()
    for obj, h in pairs(highlights) do
        if h then h:Destroy() end
        highlights[obj] = nil
    end
end

local function addESP(obj, color)
    if highlights[obj] or not (obj:IsA("Model") or obj:IsA("BasePart")) then
        return
    end
    local h = Instance.new("Highlight")
    h.Adornee = obj
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.72
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = gui
    highlights[obj] = h
end

local function updateESP()
    local foliage, items = getFolders()

    if S.TreeESP and foliage then
        for _, v in ipairs(foliage:GetChildren()) do
            addESP(v, Color3.fromRGB(60,255,100))
        end
    end

    if S.ItemESP and items then
        for _, v in ipairs(items:GetChildren()) do
            addESP(v, Color3.fromRGB(255,205,55))
        end
    end

    for obj, h in pairs(highlights) do
        local keep = obj and obj:IsDescendantOf(workspace)
        if not keep or ((not S.TreeESP) and (not S.ItemESP)) then
            h:Destroy()
            highlights[obj] = nil
        end
    end
end

-- Mobile fly controls
local flyPad = Instance.new("Frame")
flyPad.Size = UDim2.new(0, 116, 0, 116)
flyPad.Position = UDim2.new(1, -128, 1, -150)
flyPad.BackgroundColor3 = Color3.fromRGB(25,45,32)
flyPad.BackgroundTransparency = 0.15
flyPad.Visible = false
flyPad.Parent = gui
Instance.new("UICorner", flyPad).CornerRadius = UDim.new(1,0)

local flyUp = Instance.new("TextButton")
flyUp.Size = UDim2.new(0, 48, 0, 42)
flyUp.Position = UDim2.new(0.5, -24, 0, 5)
flyUp.Text = "UP"
flyUp.Parent = flyPad

local flyDown = Instance.new("TextButton")
flyDown.Size = UDim2.new(0, 48, 0, 42)
flyDown.Position = UDim2.new(0.5, -24, 1, -47)
flyDown.Text = "DOWN"
flyDown.Parent = flyPad

for _, b in ipairs({flyUp, flyDown}) do
    b.BackgroundColor3 = Color3.fromRGB(50,100,65)
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
end

local vertical = 0
flyUp.MouseButton1Down:Connect(function() vertical = 1 end)
flyUp.MouseButton1Up:Connect(function() vertical = 0 end)
flyDown.MouseButton1Down:Connect(function() vertical = -1 end)
flyDown.MouseButton1Up:Connect(function() vertical = 0 end)

local function stopFly()
    local r = root()
    if r then
        local bv = r:FindFirstChild("CART3R_FlyVelocity")
        if bv then bv:Destroy() end
        local bg = r:FindFirstChild("CART3R_FlyGyro")
        if bg then bg:Destroy() end
    end
    flyPad.Visible = false
    vertical = 0
end

local function startFly()
    local r = root()
    if not r then return end
    stopFly()

    local bv = Instance.new("BodyVelocity")
    bv.Name = "CART3R_FlyVelocity"
    bv.MaxForce = Vector3.new(1e5,1e5,1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = r

    local bg = Instance.new("BodyGyro")
    bg.Name = "CART3R_FlyGyro"
    bg.MaxTorque = Vector3.new(1e5,1e5,1e5)
    bg.P = 1e4
    bg.CFrame = r.CFrame
    bg.Parent = r

    flyPad.Visible = true
end

local function teleportTo(obj)
    local r = root()
    if not r then return end

    local target
    if obj:IsA("Model") then
        target = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    elseif obj:IsA("BasePart") then
        target = obj
    end

    if target then
        r.CFrame = target.CFrame + Vector3.new(0, 5, 0)
    end
end

local function teleportCamp()
    local _, _, map = getFolders()
    if not map then notify("Map folder not found"); return end

    local names = {"Camp", "Campfire", "MainCamp"}
    for _, n in ipairs(names) do
        local v = map:FindFirstChild(n, true)
        if v and (v:IsA("Model") or v:IsA("BasePart")) then
            teleportTo(v)
            return
        end
    end
    notify("Camp landmark not found in this version")
end

-- Tabs
local Fun = makePage("Fun")
local Main = makePage("Main")
local Auto = makePage("Auto")
local Misc = makePage("Misc")
local Update = makePage("Update Focused")
local Day = makePage("Day Farm")
local Bring = makePage("Bring Stuff")
local Local = makePage("Local Player")

-- FUN
section(Fun, "MAP & TELEPORT")
button(Fun, "Teleport to Camp", teleportCamp)

button(Fun, "Teleport to Nearest Tree", function()
    local foliage = getFolders()
    local r = root()
    if not foliage or not r then return end

    local best, dist
    for _, v in ipairs(foliage:GetChildren()) do
        local p = v:IsA("Model") and
            (v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true))
        if p then
            local d = (p.Position-r.Position).Magnitude
            if not dist or d < dist then best, dist = v, d end
        end
    end

    if best then teleportTo(best) else notify("No tree found") end
end)

button(Fun, "Teleport to Nearest Chest", function()
    local _, _, map = getFolders()
    local r = root()
    if not map or not r then return end

    local best, dist
    for _, v in ipairs(map:GetDescendants()) do
        if v:IsA("Model") and string.find(string.lower(v.Name), "chest") then
            local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
            if p then
                local d = (p.Position-r.Position).Magnitude
                if not dist or d < dist then best, dist = v, d end
            end
        end
    end

    if best then teleportTo(best) else notify("No chest found") end
end)

button(Fun, "Reveal Map (local transparency only)", function()
    local _, _, map = getFolders()
    if not map then notify("Map not found"); return end

    for _, v in ipairs(map:GetDescendants()) do
        if v:IsA("BasePart") and v.Name == "Hidden" then
            v.LocalTransparencyModifier = 0
        end
    end
    notify("Local hidden-part reveal attempted")
end)

section(Fun, "SERVER FEATURES")
for _, name in ipairs({
    "Teleport All Trees", "Teleport All Big Trees",
    "Teleport All Chests", "Teleport All Children",
    "Teleport Entities", "Freeze Entities"
}) do
    button(Fun, name .. " [UNVERIFIED SERVER ACTION]", function()
        notify("Needs verified game interaction; no guessed remote was sent.")
    end, true)
end

-- MAIN
section(Main, "AURA & COMBAT")
button(Main, "Ore Aura [UNVERIFIED]", function()
    notify("Requires verified damage interaction")
end, true)
button(Main, "Kill Aura [UNVERIFIED]", function()
    notify("Requires verified damage interaction")
end, true)
button(Main, "Auto TP to Targets [UNVERIFIED]", function()
    notify("Requires verified target system")
end, true)

section(Main, "VISUAL RANGE")
toggle(Main, "Range Circle", "TreeAuraVisual", function(on)
    if not on then
        local p = workspace:FindFirstChild("CART3R_RangeCircle")
        if p then p:Destroy() end
    end
end)
sliderButtons(Main, "Aura / Visual Range (tap to cycle)", "Range", 20, 20, 300)

section(Main, "CHARACTER")
button(Main, "Hip Height +1", function()
    local h = hum()
    if h then h.HipHeight = h.HipHeight + 1 end
end)
button(Main, "Hip Height Reset", function()
    local h = hum()
    if h then h.HipHeight = 0 end
end)
button(Main, "Invincibility [UNVERIFIED]", function()
    notify("Server-authoritative; not implemented")
end, true)

-- AUTO
section(Auto, "TREE FARM")
toggle(Auto, "Tree ESP", "TreeESP")
button(Auto, "Auto Chop Trees [UNVERIFIED]", function()
    notify("Needs verified tool damage protocol")
end, true)
button(Auto, "Auto Chop Tree Type [UNVERIFIED]", function()
    notify("Needs verified tool damage protocol")
end, true)
button(Auto, "Auto Chop Range [UNVERIFIED]", function()
    notify("Needs verified tool damage protocol")
end, true)
button(Auto, "Auto Plant Saplings [UNVERIFIED]", function()
    notify("Needs verified planting interaction")
end, true)
button(Auto, "Chop Status Visualiser [UNVERIFIED]", function()
    notify("Needs verified chop status data")
end, true)

section(Auto, "PLAYER AUTOMATION")
button(Auto, "Auto Eat Food [UNVERIFIED]", function()
    notify("Needs verified inventory/use interaction")
end, true)
button(Auto, "Auto Bandage [UNVERIFIED]", function()
    notify("Needs verified healing interaction")
end, true)
button(Auto, "Auto Crock Pot [UNVERIFIED]", function()
    notify("Needs verified cooking interaction")
end, true)
button(Auto, "Auto Campfire / Fill [UNVERIFIED]", function()
    notify("Needs verified fuel interaction")
end, true)
button(Auto, "Auto Scrap Logs / Wood [UNVERIFIED]", function()
    notify("Needs verified scrapper interaction")
end, true)
button(Auto, "Auto Scrap Gears / Metal [UNVERIFIED]", function()
    notify("Needs verified scrapper interaction")
end, true)
button(Auto, "Auto Pickup Flowers / Coins [UNVERIFIED]", function()
    notify("Needs verified pickup interaction")
end, true)
button(Auto, "Auto Open Seed Boxes / Chests [UNVERIFIED]", function()
    notify("Needs verified open interaction")
end, true)
button(Auto, "Build Log Walls in Circle [UNVERIFIED]", function()
    notify("Needs verified building interaction")
end, true)
button(Auto, "Plant & Build Stuff [UNVERIFIED]", function()
    notify("Needs verified placement interaction")
end, true)

-- MISC
section(Misc, "SHOWCASED OPTIONS")
button(Misc, "Reset Camera", function()
    local c = char()
    local h = hum()
    if c and h then
        workspace.CurrentCamera.CameraSubject = h
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        workspace.CurrentCamera.FieldOfView = 70
    end
end)

toggle(Misc, "Fullbright", "Fullbright", function(on)
    if on then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.new(1,1,1)
        Lighting.OutdoorAmbient = Color3.new(1,1,1)
    else
        for k,v in pairs(originalLighting) do
            Lighting[k] = v
        end
    end
end)

toggle(Misc, "Remove Fog", "RemoveFog", function(on)
    Lighting.FogEnd = on and 1e6 or originalLighting.FogEnd
    Lighting.FogStart = on and 0 or originalLighting.FogStart
end)

toggle(Misc, "Remove Sky", "RemoveSky", function(on)
    if on then
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Sky") then v.Parent = nil end
        end
    else
        for _, v in ipairs(originalSky) do
            if not v.Parent then v:Clone().Parent = Lighting end
        end
    end
end)

toggle(Misc, "Show Coordinates", "Coordinates")

-- UPDATE FOCUSED
section(Update, "UPDATE GROUPS")
for _, name in ipairs({
    "Christmas Update", "Halloween Update", "Bee Update",
    "Alien Update", "Easter Update", "Jungle Update",
    "Valentines Update", "Fairy Update", "Classes"
}) do
    button(Update, name .. " [INFO / NOT AUTOMATED]", function()
        notify(name .. " options require their current game-specific data.")
    end, true)
end

-- DAY FARM
section(Day, "DAY FARM")
button(Day, "Day Statistics [UNVERIFIED DATA]", function()
    notify("No verified day-farm data source")
end, true)
button(Day, "Day Farm Status [UNVERIFIED]", function()
    notify("No verified day-farm controller")
end, true)
button(Day, "Start Day Farm [UNVERIFIED]", function()
    notify("Requires verified task progression system")
end, true)
button(Day, "Stop Find Task [UNVERIFIED]", function()
    notify("Requires verified task progression system")
end, true)

-- BRING STUFF
section(Bring, "ITEM CATEGORIES")
for _, name in ipairs({
    "Bring Fuel", "Bring Logs", "Bring Food", "Bring Healing",
    "Bring Gears", "Bring Guns & Armor", "Bring Meteor Items",
    "Bring Others", "Bring All Items"
}) do
    button(Bring, name .. " [UNVERIFIED SERVER ACTION]", function()
        notify("Client-side moving is not the same as server pickup.")
    end, true)
end

section(Bring, "BRING SETTINGS")
button(Bring, "Max Per Item / Cooldown / Height [UNVERIFIED]", function()
    notify("Settings need the game's actual bring method.")
end, true)

-- LOCAL PLAYER
section(Local, "MOVEMENT")
toggle(Local, "Fly", "Fly", function(on)
    if on then startFly() else stopFly() end
end)

toggle(Local, "Speed", "Speed", function(on)
    local h = hum()
    if h then h.WalkSpeed = on and S.WalkSpeed or 16 end
end)

sliderButtons(Local, "Walk Speed (tap to cycle)", "WalkSpeed", 5, 16, 100)
sliderButtons(Local, "FOV (tap to cycle)", "FOV", 10, 50, 120)

button(Local, "Teleport Walk / TP Walk [UNVERIFIED]", function()
    notify("TP Walk needs a safe movement implementation for this game.")
end, true)

toggle(Local, "Noclip", "Noclip")
toggle(Local, "Infinite Jump", "InfiniteJump")
button(Local, "Teleport to Camp", teleportCamp)

section(Local, "VISUALS")
toggle(Local, "Item ESP", "ItemESP")
button(Local, "Reset FOV", function()
    S.FOV = 70
    workspace.CurrentCamera.FieldOfView = 70
end)

-- STOP ALL LOCAL FEATURES
local stopButton = button(Local, "STOP ALL LOCAL FEATURES", function()
    S.Fly = false
    S.Speed = false
    S.Noclip = false
    S.InfiniteJump = false
    S.TreeESP = false
    S.ItemESP = false
    S.TreeAuraVisual = false
    S.Fullbright = false
    S.RemoveFog = false
    S.RemoveSky = false
    S.Coordinates = false

    stopFly()
    clearESP()

    local h = hum()
    if h then
        h.WalkSpeed = 16
        h.HipHeight = 0
    end

    for k,v in pairs(originalLighting) do
        Lighting[k] = v
    end

    local range = workspace:FindFirstChild("CART3R_RangeCircle")
    if range then range:Destroy() end
    notify("Local features stopped")
end)
stopButton.BackgroundColor3 = Color3.fromRGB(130, 45, 45)

-- REOPEN BUTTON
local reopen = Instance.new("TextButton")
reopen.Size = UDim2.new(0, 112, 0, 36)
reopen.Position = UDim2.new(0, 12, 0.5, -18)
reopen.Text = "CART3R OPEN"
reopen.TextColor3 = Color3.new(1,1,1)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 12
reopen.BackgroundColor3 = Color3.fromRGB(35,110,65)
reopen.Visible = false
reopen.Parent = gui
Instance.new("UICorner", reopen).CornerRadius = UDim.new(0,8)

close.Activated:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)

reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- RUNTIME LOOP
connections.heartbeat = RunService.Heartbeat:Connect(function()
    local h, r = hum(), root()

    if S.Speed and h and h.WalkSpeed ~= S.WalkSpeed then
        h.WalkSpeed = S.WalkSpeed
    end

    if S.Fly and r then
        local bv = r:FindFirstChild("CART3R_FlyVelocity")
        local bg = r:FindFirstChild("CART3R_FlyGyro")

        if bv and bg then
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                dir += cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                dir -= cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                dir -= cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                dir += cam.CFrame.RightVector
            end

            dir += Vector3.new(0, vertical, 0)
            bv.Velocity = dir.Magnitude > 0
                and dir.Unit * S.FlySpeed
                or Vector3.zero
            bg.CFrame = cam.CFrame
        end
    end

    if S.Noclip and char() then
        for _, p in ipairs(char():GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
            end
        end
    end

    if S.TreeAuraVisual and r then
        local circle = workspace:FindFirstChild("CART3R_RangeCircle")
        if not circle then
            circle = Instance.new("Part")
            circle.Name = "CART3R_RangeCircle"
            circle.Shape = Enum.PartType.Cylinder
            circle.Anchored = true
            circle.CanCollide = false
            circle.Material = Enum.Material.Neon
            circle.Color = Color3.fromRGB(80,255,120)
            circle.Transparency = 0.72
            circle.Parent = workspace
        end

        circle.Size = Vector3.new(0.12, S.Range*2, S.Range*2)
        circle.CFrame = r.CFrame * CFrame.Angles(0,0,math.rad(90))
    end

    updateESP()

    if S.Coordinates and r then
        title.Text = string.format(
            "CART3R | %.0f, %.0f, %.0f",
            r.Position.X, r.Position.Y, r.Position.Z
        )
    else
        title.Text = "CART3R VOID HUB"
    end
end)

connections.jump = UserInputService.JumpRequest:Connect(function()
    if S.InfiniteJump then
        local h = hum()
        if h then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)

    if S.Fly then startFly() end

    if S.Speed then
        local h = hum()
        if h then h.WalkSpeed = S.WalkSpeed end
    end
end)

gui.Destroying:Connect(function()
    for _, c in pairs(connections) do
        pcall(function() c:Disconnect() end)
    end

    stopFly()
    clearESP()

    for k,v in pairs(originalLighting) do
        pcall(function() Lighting[k] = v end)
    end
end)

notify("Loaded. Green toggles are local features; grey rows need verified server support.")