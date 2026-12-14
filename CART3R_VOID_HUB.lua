

-- CART3R VOID HUB
-- 99 NIGHTS IN THE FOREST
-- Client-side features only. No fake server-action buttons.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local old = PG:FindFirstChild("CART3R_VOID_HUB")
if old then old:Destroy() end

local S = {
    Fly = false,
    Speed = false,
    Noclip = false,
    InfiniteJump = false,
    TreeESP = false,
    ItemESP = false,
    Fullbright = false,
    RemoveFog = false,
    RemoveSky = false,
    Coordinates = false,
    RangeCircle = false,

    WalkSpeed = 24,
    FlySpeed = 55,
    FOV = 70,
    Range = 60,
    HipHeight = 0
}

local connections = {}
local highlights = {}
local originalCollision = {}
local originalSky = {}
local vertical = 0
local flyVelocity
local flyGyro
local circle
local stopped = false

local originalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

for _, obj in ipairs(Lighting:GetChildren()) do
    if obj:IsA("Sky") then
        table.insert(originalSky, obj:Clone())
    end
end

local function char()
    return LP.Character
end

local function hum()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function root()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function notify(message)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "CART3R VOID HUB",
            Text = tostring(message),
            Duration = 3
        })
    end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "CART3R_VOID_HUB"
gui.ResetOnSpawn = false
gui.Parent = PG

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(340, 440)
main.Position = UDim2.new(0.5, -170, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(17, 22, 19)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local outline = Instance.new("UIStroke", main)
outline.Color = Color3.fromRGB(65, 190, 105)
outline.Thickness = 1.5

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -50, 0, 42)
header.Position = UDim2.fromOffset(12, 0)
header.BackgroundTransparency = 1
header.Text = "CART3R VOID HUB"
header.TextColor3 = Color3.fromRGB(135, 255, 170)
header.Font = Enum.Font.GothamBold
header.TextSize = 16
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 30)
close.Position = UDim2.new(1, -39, 0, 6)
close.Text = "×"
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = Color3.fromRGB(130, 45, 45)
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

local tabBar = Instance.new("ScrollingFrame")
tabBar.Position = UDim2.fromOffset(7, 46)
tabBar.Size = UDim2.new(1, -14, 0, 36)
tabBar.BackgroundTransparency = 1
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 2
tabBar.ScrollingDirection = Enum.ScrollingDirection.X
tabBar.CanvasSize = UDim2.new()
tabBar.Parent = main

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout.Parent = tabBar

tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    tabBar.CanvasSize = UDim2.fromOffset(
        tabLayout.AbsoluteContentSize.X + 8, 0
    )
end)

local pages = {}
local activePage

local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Position = UDim2.fromOffset(8, 88)
    page.Size = UDim2.new(1, -16, 1, -96)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = main

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = page

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(
            0, layout.AbsoluteContentSize.Y + 12
        )
    end)

    pages[name] = page

    local tab = Instance.new("TextButton")
    tab.Size = UDim2.fromOffset(88, 30)
    tab.BackgroundColor3 = Color3.fromRGB(38, 55, 43)
    tab.TextColor3 = Color3.new(1, 1, 1)
    tab.Font = Enum.Font.GothamSemibold
    tab.TextSize = 11
    tab.Text = name
    tab.Parent = tabBar

    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 7)

    tab.Activated:Connect(function()
        if activePage then
            activePage.Visible = false
        end

        activePage = page
        page.Visible = true

        for _, button in ipairs(tabBar:GetChildren()) do
            if button:IsA("TextButton") then
                button.BackgroundColor3 =
                    button == tab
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

local function section(page, name)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -4, 0, 24)
    label.BackgroundTransparency = 1
    label.Text = "— " .. name .. " —"
    label.TextColor3 = Color3.fromRGB(130, 230, 155)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = page
end

local function button(page, name, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 35)
    b.BackgroundColor3 = Color3.fromRGB(39, 50, 42)
    b.TextColor3 = Color3.fromRGB(245, 245, 245)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.Text = name
    b.Parent = page

    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

    b.Activated:Connect(function()
        local ok, err = pcall(callback)
        if not ok then
            notify("Error: " .. tostring(err))
        end
    end)

    return b
end

local function toggle(page, name, key, callback)
    local b

    local function refresh()
        b.Text = name .. " : " .. (S[key] and "ON" or "OFF")
        b.BackgroundColor3 = S[key]
            and Color3.fromRGB(38, 105, 62)
            or Color3.fromRGB(39, 50, 42)
    end

    b = button(page, name, function()
        S[key] = not S[key]

        if callback then
            callback(S[key])
        end

        refresh()
    end)

    refresh()
    return b
end

local function cycle(page, name, key, step, minimum, maximum)
    local b

    local function refresh()
        b.Text = name .. " : " .. tostring(S[key])
    end

    b = button(page, name, function()
        S[key] = S[key] + step

        if S[key] > maximum then
            S[key] = minimum
        end

        refresh()

        if key == "WalkSpeed" and S.Speed then
            local h = hum()
            if h then h.WalkSpeed = S.WalkSpeed end
        end

        if key == "FOV" then
            local camera = workspace.CurrentCamera
            if camera then camera.FieldOfView = S.FOV end
        end
    end)

    refresh()
end

local function getFolders()
    local map = workspace:FindFirstChild("Map")
    return
        map and map:FindFirstChild("Foliage"),
        workspace:FindFirstChild("Items"),
        map
end

local function getPart(obj)
    if obj:IsA("BasePart") then
        return obj
    end

    if obj:IsA("Model") then
        return obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function teleportTo(obj)
    local r = root()
    local target = getPart(obj)

    if r and target then
        r.CFrame = target.CFrame + Vector3.new(0, 5, 0)
        return true
    end

    return false
end

local function nearestObject(container, filter)
    local r = root()
    if not r or not container then return nil end

    local best
    local bestDistance = math.huge

    for _, obj in ipairs(container:GetDescendants()) do
        if filter(obj) then
            local part = getPart(obj)

            if part then
                local distance = (part.Position - r.Position).Magnitude

                if distance < bestDistance then
                    best = obj
                    bestDistance = distance
                end
            end
        end
    end

    return best
end

local function teleportCamp()
    local _, _, map = getFolders()

    if not map then
        notify("Map folder not found")
        return
    end

    for _, name in ipairs({"Camp", "Campfire", "MainCamp"}) do
        local target = map:FindFirstChild(name, true)

        if target and teleportTo(target) then
            return
        end
    end

    notify("Camp landmark not found")
end

-- ESP

local function addHighlight(obj, color)
    if highlights[obj] then return end
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end

    local h = Instance.new("Highlight")
    h.Adornee = obj
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.72
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = gui

    highlights[obj] = h
end

local function clearHighlights()
    for obj, h in pairs(highlights) do
        if h then h:Destroy() end
        highlights[obj] = nil
    end
end

local function refreshESP()
    local foliage, items = getFolders()

    if S.TreeESP and foliage then
        for _, obj in ipairs(foliage:GetChildren()) do
            addHighlight(obj, Color3.fromRGB(60, 255, 100))
        end
    end

    if S.ItemESP and items then
        for _, obj in ipairs(items:GetChildren()) do
            addHighlight(obj, Color3.fromRGB(255, 205, 55))
        end
    end

    for obj, h in pairs(highlights) do
        local keep = obj and obj:IsDescendantOf(workspace)

        if not keep or (not S.TreeESP and not S.ItemESP) then
            h:Destroy()
            highlights[obj] = nil
        end
    end
end

-- FLY CONTROLS

local flyPad = Instance.new("Frame")
flyPad.Size = UDim2.fromOffset(120, 120)
flyPad.Position = UDim2.new(1, -135, 1, -155)
flyPad.BackgroundColor3 = Color3.fromRGB(25, 45, 32)
flyPad.BackgroundTransparency = 0.15
flyPad.Visible = false
flyPad.Parent = gui

Instance.new("UICorner", flyPad).CornerRadius = UDim.new(1, 0)

local function flyButton(name, position)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(50, 42)
    b.Position = position
    b.Text = name
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.BackgroundColor3 = Color3.fromRGB(50, 100, 65)
    b.Parent = flyPad

    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local flyUp = flyButton("UP", UDim2.new(0.5, -25, 0, 5))
local flyDown = flyButton("DOWN", UDim2.new(0.5, -25, 1, -47))

flyUp.MouseButton1Down:Connect(function()
    vertical = 1
end)

flyUp.MouseButton1Up:Connect(function()
    vertical = 0
end)

flyDown.MouseButton1Down:Connect(function()
    vertical = -1
end)

flyDown.MouseButton1Up:Connect(function()
    vertical = 0
end)

local function stopFly()
    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyGyro then
        flyGyro:Destroy()
        flyGyro = nil
    end

    flyPad.Visible = false
    vertical = 0
end

local function startFly()
    local r = root()
    if not r then return end

    stopFly()

    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "CART3R_FlyVelocity"
    flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = r

    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "CART3R_FlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    flyGyro.P = 1e4
    flyGyro.CFrame = r.CFrame
    flyGyro.Parent = r

    flyPad.Visible = true
end

-- RANGE CIRCLE

local function removeCircle()
    if circle then
        circle:Destroy()
        circle = nil
    end
end

local function updateCircle()
    local r = root()
    if not r or not S.RangeCircle then return end

    if not circle then
        circle = Instance.new("Part")
        circle.Name = "CART3R_RangeCircle"
        circle.Shape = Enum.PartType.Cylinder
        circle.Anchored = true
        circle.CanCollide = false
        circle.CanTouch = false
        circle.CanQuery = false
        circle.Material = Enum.Material.Neon
        circle.Color = Color3.fromRGB(80, 255, 120)
        circle.Transparency = 0.72
        circle.Parent = workspace
    end

    circle.Size = Vector3.new(0.12, S.Range * 2, S.Range * 2)
    circle.CFrame = r.CFrame * CFrame.Angles(0, 0, math.rad(90))
end

-- TABS

local Fun = makePage("Fun")
local Main = makePage("Main")
local Auto = makePage("Auto")
local Misc = makePage("Misc")
local Local = makePage("Local Player")

-- FUN

section(Fun, "TELEPORTS")

button(Fun, "Teleport to Camp", teleportCamp)

button(Fun, "Teleport to Nearest Tree", function()
    local foliage = getFolders()

    local target = foliage and nearestObject(foliage, function(obj)
        return obj:IsA("Model")
    end)

    if target then
        teleportTo(target)
    else
        notify("No tree found")
    end
end)

button(Fun, "Teleport to Nearest Chest", function()
    local _, _, map = getFolders()

    local target = map and nearestObject(map, function(obj)
        return obj:IsA("Model")
            and string.find(string.lower(obj.Name), "chest")
    end)

    if target then
        teleportTo(target)
    else
        notify("No chest found")
    end
end)

button(Fun, "Reveal Hidden Map Parts", function()
    local _, _, map = getFolders()

    if not map then
        notify("Map not found")
        return
    end

    local count = 0

    for _, obj in ipairs(map:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name == "Hidden" then
            obj.LocalTransparencyModifier = 0
            count += 1
        end
    end

    notify("Revealed " .. count .. " local parts")
end)

-- MAIN

section(Main, "VISUAL RANGE")

toggle(Main, "Range Circle", "RangeCircle", function(on)
    if not on then removeCircle() end
end)

cycle(Main, "Range", "Range", 20, 20, 300)

section(Main, "CHARACTER")

button(Main, "Hip Height +1", function()
    local h = hum()
    if h then
        h.HipHeight += 1
        S.HipHeight = h.HipHeight
    end
end)

button(Main, "Reset Hip Height", function()
    local h = hum()
    if h then
        h.HipHeight = 0
        S.HipHeight = 0
    end
end)

-- AUTO

section(Auto, "VISUAL AUTOMATION")

toggle(Auto, "Tree ESP", "TreeESP", function()
    refreshESP()
end)

toggle(Auto, "Item ESP", "ItemESP", function()
    refreshESP()
end)

button(Auto, "Refresh ESP", refreshESP)

-- MISC

section(Misc, "SHOWCASED OPTIONS")

button(Misc, "Reset Camera", function()
    local h = hum()
    local camera = workspace.CurrentCamera

    if h and camera then
        camera.CameraSubject = h
        camera.CameraType = Enum.CameraType.Custom
        camera.FieldOfView = 70
        S.FOV = 70
    end
end)

toggle(Misc, "Fullbright", "Fullbright", function(on)
    if on then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    else
        for k, v in pairs(originalLighting) do
            Lighting[k] = v
        end
    end
end)

toggle(Misc, "Remove Fog", "RemoveFog", function(on)
    Lighting.FogEnd = on and 1000000 or originalLighting.FogEnd
    Lighting.FogStart = on and 0 or originalLighting.FogStart
end)

toggle(Misc, "Remove Sky", "RemoveSky", function(on)
    if on then
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("Sky") then
                obj.Parent = nil
            end
        end
    else
        for _, sky in ipairs(originalSky) do
            sky:Clone().Parent = Lighting
        end
    end
end)

toggle(Misc, "Show Coordinates", "Coordinates")

-- LOCAL PLAYER

section(Local, "MOVEMENT")

toggle(Local, "Fly", "Fly", function(on)
    if on then
        startFly()
    else
        stopFly()
    end
end)

toggle(Local, "Speed", "Speed", function(on)
    local h = hum()
    if h then
        h.WalkSpeed = on and S.WalkSpeed or 16
    end
end)

cycle(Local, "Walk Speed", "WalkSpeed", 5, 16, 100)
cycle(Local, "Fly Speed", "FlySpeed", 10, 20, 150)
cycle(Local, "FOV", "FOV", 10, 50, 120)

button(Local, "Reset FOV", function()
    S.FOV = 70
    workspace.CurrentCamera.FieldOfView = 70
end)

toggle(Local, "Noclip", "Noclip", function(on)
    if not on then
        for part, original in pairs(originalCollision) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end

        table.clear(originalCollision)
    end
end)

toggle(Local, "Infinite Jump", "InfiniteJump")

button(Local, "Teleport to Camp", teleportCamp)

-- STOP ALL

button(Local, "STOP ALL LOCAL FEATURES", function()
    S.Fly = false
    S.Speed = false
    S.Noclip = false
    S.InfiniteJump = false
    S.TreeESP = false
    S.ItemESP = false
    S.RangeCircle = false
    S.Fullbright = false
    S.RemoveFog = false
    S.RemoveSky = false
    S.Coordinates = false

    stopFly()
    removeCircle()
    clearHighlights()

    for part, original in pairs(originalCollision) do
        if part and part.Parent then
            part.CanCollide = original
        end
    end

    table.clear(originalCollision)

    local h = hum()
    if h then
        h.WalkSpeed = 16
        h.HipHeight = 0
    end

    for k, v in pairs(originalLighting) do
        Lighting[k] = v
    end

    notify("Local features stopped")
end)

-- REOPEN BUTTON

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(112, 36)
reopen.Position = UDim2.new(0, 12, 0.5, -18)
reopen.Text = "CART3R OPEN"
reopen.TextColor3 = Color3.new(1, 1, 1)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 12
reopen.BackgroundColor3 = Color3.fromRGB(35, 110, 65)
reopen.Visible = false
reopen.Parent = gui

Instance.new("UICorner", reopen).CornerRadius = UDim.new(0, 8)

close.Activated:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)

reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- RUNTIME

connections.heartbeat = RunService.Heartbeat:Connect(function()
    if stopped then return end

    local h = hum()
    local r = root()

    if S.Speed and h and h.WalkSpeed ~= S.WalkSpeed then
        h.WalkSpeed = S.WalkSpeed
    end

    if S.Fly and r and flyVelocity and flyGyro then
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += camera.CFrame.RightVector
        end

        direction += Vector3.new(0, vertical, 0)

        -- Touch movement uses the mobile thumbstick.
        if h and h.MoveDirection.Magnitude > 0 then
            direction += h.MoveDirection
        end

        flyVelocity.Velocity =
            direction.Magnitude > 0
            and direction.Unit * S.FlySpeed
            or Vector3.zero

        flyGyro.CFrame = camera.CFrame
    end

    if S.Noclip and char() then
        for _, part in ipairs(char():GetDescendants()) do
            if part:IsA("BasePart") then
                if originalCollision[part] == nil then
                    originalCollision[part] = part.CanCollide
                end

                part.CanCollide = false
            end
        end
    end

    if S.RangeCircle then
        updateCircle()
    end

    if S.TreeESP or S.ItemESP then
        refreshESP()
    end

    if S.Coordinates and r then
        header.Text = string.format(
            "CART3R | %.0f, %.0f, %.0f",
            r.Position.X,
            r.Position.Y,
            r.Position.Z
        )
    else
        header.Text = "CART3R VOID HUB"
    end
end)

connections.jump = UIS.JumpRequest:Connect(function()
    if S.InfiniteJump then
        local h = hum()
        if h then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

connections.character = LP.CharacterAdded:Connect(function()
    task.wait(1)

    if S.Fly then
        startFly()
    end

    if S.Speed then
        local h = hum()
        if h then h.WalkSpeed = S.WalkSpeed end
    end
end)

gui.Destroying:Connect(function()
    stopped = true

    for _, connection in pairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    stopFly()
    removeCircle()
    clearHighlights()

    for part, original in pairs(originalCollision) do
        if part and part.Parent then
            part.CanCollide = original
        end
    end

    for k, v in pairs(originalLighting) do
        pcall(function()
            Lighting[k] = v
        end)
    end
end)

notify("CART3R VOID HUB loaded")
