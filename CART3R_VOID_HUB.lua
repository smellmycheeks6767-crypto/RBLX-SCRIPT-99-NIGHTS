

-- CART3R VOID HUB
-- 99 NIGHTS IN THE FOREST
-- Updated build: Tree Aura, Fly, Fire Controls, Item Destinations

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
    AutoChop = false,
    TreeAura = false,
    KillAura = false,

    AutoFuel = false,
    KeepFireBurning = false,

    Destination = "Player",

    WalkSpeed = 24,
    FlySpeed = 55,
    FOV = 70,
    Range = 60,
    ChopRange = 100,
    KillRange = 25,
    MaxBring = 100
}

local connections = {}
local highlights = {}
local originalCollision = {}
local removedSkies = {}
local circle
local flyVelocity
local flyGyro
local vertical = 0
local stopped = false
local lastESP = 0
local lastFuel = 0
local heldKeys = {}

local originalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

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

local function notify(msg)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "CART3R VOID HUB",
            Text = tostring(msg),
            Duration = 3
        })
    end)
end

local function getFolders()
    local map = workspace:FindFirstChild("Map")
    return
        map and map:FindFirstChild("Foliage"),
        workspace:FindFirstChild("Items"),
        map
end

local function getPart(obj)
    if not obj then return nil end

    if obj:IsA("BasePart") then
        return obj
    end

    if obj:IsA("Model") then
        return obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function findNamed(rootObject, names)
    if not rootObject then return nil end

    for _, name in ipairs(names) do
        local found = rootObject:FindFirstChild(name, true)
        if found then return found end
    end

    return nil
end

local function getCampFire()
    local _, _, map = getFolders()
    if not map then return nil end

    local camp = map:FindFirstChild("Campground", true)
    return findNamed(camp or map, {
        "MainFire",
        "Campfire",
        "Fire"
    })
end

local function getGrinder()
    local _, _, map = getFolders()

    return findNamed(map or workspace, {
        "Grinder",
        "ScrapMachine",
        "Scrap Machine",
        "Scrap Grinder"
    })
end

local function getWeapon()
    local inventory = LP:FindFirstChild("Inventory")
    local character = char()

    local names = {
        "Old Axe",
        "Good Axe",
        "Strong Axe",
        "Chainsaw"
    }

    for _, name in ipairs(names) do
        local tool = inventory and inventory:FindFirstChild(name)
        if tool then return tool end

        tool = character and character:FindFirstChild(name)
        if tool then return tool end
    end

    return nil
end

local function getDamageRemote()
    local folder = ReplicatedStorage:FindFirstChild("RemoteEvents")
    if not folder then return nil end

    local remote = folder:FindFirstChild("ToolDamageObject")

    if remote and remote:IsA("RemoteFunction") then
        return remote
    end

    return nil
end

local function damageTarget(target)
    local r = root()
    local weapon = getWeapon()
    local remote = getDamageRemote()

    if not r or not weapon or not remote then
        return false
    end

    if not target or not target.Parent then
        return false
    end

    local part = getPart(target)
    if not part then return false end

    local distance = (part.Position - r.Position).Magnitude

    if distance > math.max(S.ChopRange, S.KillRange) then
        return false
    end

    local success, result = pcall(function()
        return remote:InvokeServer(target, weapon, 999, r.CFrame)
    end)

    return success and result ~= false
end

-- GUI

local gui = Instance.new("ScreenGui")
gui.Name = "CART3R_VOID_HUB"
gui.ResetOnSpawn = false
gui.Parent = PG

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(350, 465)
main.Position = UDim2.new(0.5, -175, 0.5, -232)
main.BackgroundColor3 = Color3.fromRGB(17, 22, 19)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(65, 190, 105)
stroke.Thickness = 1.5

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -55, 0, 42)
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
    b.TextColor3 = Color3.new(1, 1, 1)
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

        if callback then callback(S[key]) end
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
        S[key] += step

        if S[key] > maximum then
            S[key] = minimum
        end

        refresh()

        if key == "WalkSpeed" and S.Speed then
            local h = hum()
            if h then h.WalkSpeed = S.WalkSpeed end
        elseif key == "FOV" then
            local camera = workspace.CurrentCamera
            if camera then camera.FieldOfView = S.FOV end
        end
    end)

    refresh()
end

-- TELEPORTS

local function teleportTo(obj)
    local r = root()
    local part = getPart(obj)

    if r and part then
        r.CFrame = part.CFrame + Vector3.new(0, 5, 0)
        return true
    end

    return false
end

local function teleportCamp()
    local fire = getCampFire()

    if fire and teleportTo(fire) then
        return
    end

    notify("Campfire not found")
end

local function nearest(container, filter)
    local r = root()
    if not container or not r then return nil end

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

local function clearESP()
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
        if not obj or not obj:IsDescendantOf(workspace)
            or (not S.TreeESP and not S.ItemESP) then
            h:Destroy()
            highlights[obj] = nil
        end
    end
end

-- ITEM GROUPS

local ItemGroups = {
    Fuel = {
        "Log", "Fuel Canister", "Coal", "Oil Barrel"
    },

    Logs = {
        "Log"
    },

    Food = {
        "Cake", "Carrot", "Morsel", "Meat? Sandwich"
    },

    Healing = {
        "Bandage", "MedKit"
    },

    Gears = {
        "Bolt"
    },

    Guns = {
        "Rifle", "Revolver", "Rifle Ammo", "Revolver Ammo"
    },

    Scraps = {
        "Tyre", "Sheet Metal", "Broken Fan", "Bolt",
        "Old Radio", "UFO Junk", "UFO Scrap",
        "Broken Microwave"
    },

    Others = {
        "Seed Box", "Coin Stack", "Chair",
        "Leather Body", "Iron Body"
    }
}

local function getDestinationPart()
    if S.Destination == "Fire" then
        return getPart(getCampFire())
    elseif S.Destination == "Grinder" then
        return getPart(getGrinder())
    end

    return root()
end

local function moveItemToDestination(obj)
    local destination = getDestinationPart()
    local part = getPart(obj)

    if not destination or not part then
        return false
    end

    local offset = CFrame.new(
        math.random(-3, 3),
        2,
        math.random(-3, 3)
    )

    local targetCFrame = destination.CFrame * offset

    local success = pcall(function()
        if obj:IsA("Model") then
            obj:PivotTo(targetCFrame)
        else
            obj.CFrame = targetCFrame
        end
    end)

    return success
end

local function bringItems(names)
    local items = workspace:FindFirstChild("Items")

    if not items then
        notify("Items folder missing")
        return
    end

    local wanted = {}
    for _, name in ipairs(names) do
        wanted[name] = true
    end

    local moved = 0

    for _, obj in ipairs(items:GetChildren()) do
        if moved >= S.MaxBring then break end

        if wanted[obj.Name] and getPart(obj) then
            if moveItemToDestination(obj) then
                moved += 1
            end

            task.wait(0.03)
        end
    end

    notify(
        "Moved " .. moved .. " items locally toward "
        .. S.Destination
    )
end

-- TREE DETECTION / AUTO CHOP

local TreeNames = {
    ["Small Tree"] = true,
    ["TreeBig1"] = true,
    ["TreeBig2"] = true
}

local function isTree(obj)
    if not obj:IsA("Model") then return false end

    if TreeNames[obj.Name] then
        return true
    end

    local lowerName = string.lower(obj.Name)

    return string.find(lowerName, "tree") ~= nil
        and getPart(obj) ~= nil
end

local function chopTrees()
    local foliage, _, map = getFolders()
    local landmarks = map and map:FindFirstChild("Landmarks")

    local r = root()
    if not r or not getWeapon() then return end

    local folders = {foliage, landmarks}

    for _, folder in ipairs(folders) do
        if folder then
            for _, tree in ipairs(folder:GetChildren()) do
                if not S.AutoChop and not S.TreeAura then
                    return
                end

                if isTree(tree) then
                    local part = getPart(tree)

                    if part then
                        local distance =
                            (part.Position - r.Position).Magnitude

                        if distance <= S.ChopRange then
                            damageTarget(tree)
                            task.wait(0.12)
                        end
                    end
                end
            end
        end
    end
end

-- KILL AURA

local FriendlyNames = {
    ["Lost Child"] = true,
    ["Lost Child2"] = true,
    ["Lost Child3"] = true,
    ["Lost Child4"] = true,
    ["Pelt Trader"] = true
}

local function killAura()
    local characters = workspace:FindFirstChild("Characters")
    local r = root()

    if not characters or not r or not getWeapon() then
        return
    end

    for _, target in ipairs(characters:GetChildren()) do
        if not S.KillAura then return end

        local part = getPart(target)

        if target:IsA("Model")
            and part
            and not FriendlyNames[target.Name] then

            local distance = (part.Position - r.Position).Magnitude

            if distance <= S.KillRange then
                damageTarget(target)
                task.wait(0.1)
            end
        end
    end
end

-- FIRE CONTROLS

local function getFuelItems()
    local items = workspace:FindFirstChild("Items")
    if not items then return {} end

    local fuelNames = {
        ["Log"] = true,
        ["Coal"] = true,
        ["Fuel Canister"] = true,
        ["Oil Barrel"] = true
    }

    local found = {}

    for _, obj in ipairs(items:GetChildren()) do
        if fuelNames[obj.Name] then
            table.insert(found, obj)
        end
    end

    return found
end

local function addFuelToFire()
    local fire = getCampFire()
    local firePart = getPart(fire)

    if not firePart then
        notify("Main fire not found")
        return
    end

    local fuel = getFuelItems()

    if #fuel == 0 then
        notify("No recognized fuel items found")
        return
    end

    local moved = 0

    for _, item in ipairs(fuel) do
        if moved >= S.MaxBring then break end

        local part = getPart(item)

        if part then
            local offset = CFrame.new(
                math.random(-3, 3),
                2,
                math.random(-3, 3)
            )

            local success = pcall(function()
                if item:IsA("Model") then
                    item:PivotTo(firePart.CFrame * offset)
                else
                    item.CFrame = firePart.CFrame * offset
                end
            end)

            if success then
                moved += 1
            end
        end

        task.wait(0.03)
    end

    notify(
        "Placed " .. moved
        .. " fuel items near the fire locally"
    )
end

local function getFireStatus()
    local fire = getCampFire()

    if not fire then
        return "Fire not found"
    end

    local details = {}

    for _, obj in ipairs(fire:GetDescendants()) do
        if obj:IsA("ValueBase") then
            local lower = string.lower(obj.Name)

            if string.find(lower, "fuel")
                or string.find(lower, "level")
                or string.find(lower, "burn") then

                table.insert(
                    details,
                    obj.Name .. ": " .. tostring(obj.Value)
                )
            end
        end
    end

    if #details == 0 then
        return "Fire found; fuel/level data not exposed"
    end

    return table.concat(details, " | ")
end

local function tryUpgradeFire()
    local fire = getCampFire()

    if not fire then
        notify("Fire not found")
        return
    end

    local prompts = {}

    for _, obj in ipairs(fire:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local name = string.lower(obj.Name .. " " .. obj.ActionText)

            if string.find(name, "upgrade") then
                table.insert(prompts, obj)
            end
        end
    end

    if #prompts == 0 then
        notify("No verified fire upgrade prompt found")
        return
    end

    for _, prompt in ipairs(prompts) do
        if prompt.Enabled then
            local success = pcall(function()
                prompt:InputHoldBegin()
                task.wait(math.max(prompt.HoldDuration, 0.2))
                prompt:InputHoldEnd()
            end)

            if success then
                notify("Upgrade interaction attempted")
                return
            end
        end
    end

    notify("Could not activate an upgrade prompt")
end

local function autoFuel()
    if not S.AutoFuel and not S.KeepFireBurning then
        return
    end

    if os.clock() - lastFuel < 3 then
        return
    end

    lastFuel = os.clock()
    addFuelToFire()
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

local function setVertical(value)
    vertical = value
end

flyUp.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        setVertical(1)
    end
end)

flyUp.InputEnded:Connect(function()
    if vertical == 1 then setVertical(0) end
end)

flyDown.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        setVertical(-1)
    end
end)

flyDown.InputEnded:Connect(function()
    if vertical == -1 then setVertical(0) end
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

    local h = hum()
    if h then h.PlatformStand = false end

    flyPad.Visible = false
    vertical = 0
    table.clear(heldKeys)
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
    flyGyro.Parent = r

    flyPad.Visible = UIS.TouchEnabled
end

UIS.InputBegan:Connect(function(input, processed)
    if processed or not S.Fly then return end

    if input.KeyCode == Enum.KeyCode.Space then
        heldKeys.Up = true
    elseif input.KeyCode == Enum.KeyCode.LeftControl then
        heldKeys.Down = true
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then
        heldKeys.Up = false
    elseif input.KeyCode == Enum.KeyCode.LeftControl then
        heldKeys.Down = false
    end
end)

local function getGamepadVertical()
    local states = UIS:GetGamepadState(Enum.UserInputType.Gamepad1)

    for _, input in ipairs(states) do
        if input.KeyCode == Enum.KeyCode.ButtonR2 then
            if input.Position.Z > 0.1 then return 1 end
        elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
            if input.Position.Z > 0.1 then return -1 end
        end
    end

    return 0
end

local function getFlyVertical()
    if heldKeys.Up then return 1 end
    if heldKeys.Down then return -1 end

    local gamepad = getGamepadVertical()
    if gamepad ~= 0 then return gamepad end

    return vertical
end

-- TABS

local Fun = makePage("Fun")
local Main = makePage("Main")
local Auto = makePage("Auto")
local Bring = makePage("Bring Stuff")
local Fire = makePage("Fire")
local Settings = makePage("Settings")
local Misc = makePage("Misc")
local Local = makePage("Local Player")

-- FUN

section(Fun, "TELEPORTS")

button(Fun, "Teleport to Campfire", teleportCamp)

button(Fun, "Teleport to Nearest Tree", function()
    local foliage = getFolders()
    local target = foliage and nearest(foliage, isTree)

    if target then
        teleportTo(target)
    else
        notify("No tree found")
    end
end)

button(Fun, "Teleport to Nearest Chest", function()
    local _, _, map = getFolders()

    local target = map and nearest(map, function(obj)
        return obj:IsA("Model")
            and string.find(string.lower(obj.Name), "chest")
    end)

    if target then
        teleportTo(target)
    else
        notify("No chest found")
    end
end)

button(Fun, "Teleport to Grinder", function()
    local grinder = getGrinder()

    if not grinder or not teleportTo(grinder) then
        notify("Grinder not found")
    end
end)

button(Fun, "Reveal Hidden Map Parts", function()
    local _, _, map = getFolders()
    if not map then return end

    local count = 0

    for _, obj in ipairs(map:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name == "Hidden" then
            obj.LocalTransparencyModifier = 0
            count += 1
        end
    end

    notify("Revealed " .. count .. " hidden parts locally")
end)

-- MAIN

section(Main, "COMBAT")

toggle(Main, "Kill Aura", "KillAura")

cycle(Main, "Kill Aura Range", "KillRange", 10, 10, 300)

section(Main, "RANGE VISUAL")

toggle(Main, "Range Circle", "RangeCircle", function(on)
    if not on then removeCircle() end
end)

cycle(Main, "Circle Range", "Range", 20, 20, 300)

section(Main, "CHARACTER")

button(Main, "Hip Height +1", function()
    local h = hum()
    if h then h.HipHeight += 1 end
end)

button(Main, "Reset Hip Height", function()
    local h = hum()
    if h then h.HipHeight = 0 end
end)

-- AUTO

section(Auto, "TREE FARM")

toggle(Auto, "Auto Chop Trees", "AutoChop")

toggle(Auto, "Tree Aura", "TreeAura")

cycle(Auto, "Chop Range", "ChopRange", 25, 25, 500)

toggle(Auto, "Tree ESP", "TreeESP")

toggle(Auto, "Item ESP", "ItemESP")

button(Auto, "Refresh ESP", refreshESP)

-- BRING STUFF

section(Bring, "ITEM CATEGORIES")

button(Bring, "Bring All Items", function()
    local items = workspace:FindFirstChild("Items")
    local names = {}

    if items then
        for _, obj in ipairs(items:GetChildren()) do
            if getPart(obj) then
                table.insert(names, obj.Name)
            end
        end
    end

    bringItems(names)
end)

button(Bring, "Bring Fuel", function()
    bringItems(ItemGroups.Fuel)
end)

button(Bring, "Bring Logs", function()
    bringItems(ItemGroups.Logs)
end)

button(Bring, "Bring Food", function()
    bringItems(ItemGroups.Food)
end)

button(Bring, "Bring Healing", function()
    bringItems(ItemGroups.Healing)
end)

button(Bring, "Bring Gears", function()
    bringItems(ItemGroups.Gears)
end)

button(Bring, "Bring Guns & Ammo", function()
    bringItems(ItemGroups.Guns)
end)

button(Bring, "Bring Scraps", function()
    bringItems(ItemGroups.Scraps)
end)

button(Bring, "Bring Others", function()
    bringItems(ItemGroups.Others)
end)

cycle(Bring, "Maximum Items", "MaxBring", 25, 25, 500)

-- FIRE

section(Fire, "FIRE STATUS")

button(Fire, "Check Fire Level / Fuel", function()
    notify(getFireStatus())
end)

button(Fire, "Add Fuel Manually", addFuelToFire)

section(Fire, "AUTOMATION")

toggle(Fire, "Auto Feed Fire", "AutoFuel")

toggle(Fire, "Keep Fire Burning", "KeepFireBurning")

button(Fire, "Upgrade Fire", tryUpgradeFire)

button(Fire, "Teleport to Fire", teleportCamp)

section(Fire, "INFORMATION")

button(Fire, "Refresh Fire Status", function()
    notify(getFireStatus())
end)

-- SETTINGS / ITEM DESTINATIONS

section(Settings, "ITEM DESTINATION")

local destinationButton

local function refreshDestination()
    if destinationButton then
        destinationButton.Text =
            "Item Destination : " .. S.Destination
    end
end

destinationButton = button(Settings, "Item Destination : Player", function()
    if S.Destination == "Player" then
        S.Destination = "Fire"
    elseif S.Destination == "Fire" then
        S.Destination = "Grinder"
    else
        S.Destination = "Player"
    end

    refreshDestination()
    notify("Destination set to " .. S.Destination)
end)

button(Settings, "Set Destination: Player", function()
    S.Destination = "Player"
    refreshDestination()
    notify("Destination: Player")
end)

button(Settings, "Set Destination: Campfire", function()
    if not getCampFire() then
        notify("Campfire not found")
        return
    end

    S.Destination = "Fire"
    refreshDestination()
    notify("Destination: Campfire")
end)

button(Settings, "Set Destination: Scrap Machine", function()
    if not getGrinder() then
        notify("Grinder not found")
        return
    end

    S.Destination = "Grinder"
    refreshDestination()
    notify("Destination: Scrap Machine")
end)

section(Settings, "MOVEMENT SETTINGS")

cycle(Settings, "Walk Speed", "WalkSpeed", 5, 16, 100)

cycle(Settings, "Fly Speed", "FlySpeed", 10, 20, 150)

cycle(Settings, "Field of View", "FOV", 10, 50, 120)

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
        table.clear(removedSkies)

        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("Sky") then
                table.insert(removedSkies, obj)
                obj.Parent = nil
            end
        end
    else
        for _, sky in ipairs(removedSkies) do
            if sky then sky.Parent = Lighting end
        end

        table.clear(removedSkies)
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

button(Local, "Reset FOV", function()
    S.FOV = 70

    local camera = workspace.CurrentCamera
    if camera then camera.FieldOfView = 70 end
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

button(Local, "STOP ALL", function()
    S.Fly = false
    S.Speed = false
    S.Noclip = false
    S.InfiniteJump = false
    S.TreeESP = false
    S.ItemESP = false
    S.RangeCircle = false
    S.AutoChop = false
    S.TreeAura = false
    S.KillAura = false
    S.AutoFuel = false
    S.KeepFireBurning = false
    S.Fullbright = false
    S.RemoveFog = false
    S.RemoveSky = false
    S.Coordinates = false

    stopFly()
    removeCircle()
    clearESP()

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

    for _, sky in ipairs(removedSkies) do
        if sky then sky.Parent = Lighting end
    end

    table.clear(removedSkies)

    notify("All hub features stopped")
end)

-- REOPEN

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

    if S.Fly and r and flyVelocity and flyGyro then
        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if h and h.MoveDirection.Magnitude > 0 then
            direction += h.MoveDirection
        end

        direction += Vector3.new(0, getFlyVertical(), 0)

        flyVelocity.Velocity =
            direction.Magnitude > 0
            and direction.Unit * S.FlySpeed
            or Vector3.zero

        if camera then
            flyGyro.CFrame = camera.CFrame
        end
    end

    if S.RangeCircle then
        updateCircle()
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

connections.automation = task.spawn(function()
    while not stopped do
        if S.AutoChop or S.TreeAura then
            pcall(chopTrees)
        end

        if S.KillAura then
            pcall(killAura)
        end

        if S.AutoFuel or S.KeepFireBurning then
            pcall(autoFuel)
        end

        if S.TreeESP or S.ItemESP then
            if os.clock() - lastESP >= 0.5 then
                lastESP = os.clock()
                pcall(refreshESP)
            end
        end

        task.wait(0.15)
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

    if S.Fly then startFly() end

    if S.Speed then
        local h = hum()
        if h then h.WalkSpeed = S.WalkSpeed end
    end
end)

gui.Destroying:Connect(function()
    stopped = true

    for _, connection in pairs(connections) do
        if typeof(connection) == "RBXScriptConnection" then
            pcall(function()
                connection:Disconnect()
            end)
        end
    end

    stopFly()
    removeCircle()
    clearESP()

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

    for _, sky in ipairs(removedSkies) do
        if sky then sky.Parent = Lighting end
    end
end)

notify("CART3R VOID HUB loaded")
