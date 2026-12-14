

-- CART3R VOID HUB
-- Original interface rebuild
-- LocalScript / client-side UI

if game:GetService("Players").LocalPlayer == nil then return end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local GUI = Instance.new("ScreenGui")
GUI.Name = "CART3R_VOID_HUB"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.Parent = Player:WaitForChild("PlayerGui")

local State = {
    Fly = false,
    Noclip = false,
    InfiniteJump = false,
    Fullbright = false,
    RemoveFog = false,
    RemoveSky = false,
    Coordinates = false,
    ESP = false,
    Speed = 24,
    FlySpeed = 45,
    FOV = 70,
    HipHeight = 0,
    Range = 60
}

local Original = {
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    Ambient = Lighting.Ambient,
    FOV = Camera.FieldOfView
}

local Colors = {
    Background = Color3.fromRGB(15, 19, 17),
    Panel = Color3.fromRGB(25, 32, 28),
    Green = Color3.fromRGB(45, 160, 95),
    Amber = Color3.fromRGB(170, 115, 40),
    White = Color3.fromRGB(240, 245, 240),
    Muted = Color3.fromRGB(155, 165, 155)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local Main = make("Frame", {
    Size = UDim2.fromOffset(570, 440),
    Position = UDim2.new(0.5, -285, 0.5, -220),
    BackgroundColor3 = Colors.Background,
    BorderSizePixel = 0
}, GUI)

make("UICorner", {CornerRadius = UDim.new(0, 12)}, Main)

local Top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Colors.Panel,
    BorderSizePixel = 0
}, Main)

make("UICorner", {CornerRadius = UDim.new(0, 12)}, Top)

make("TextLabel", {
    Size = UDim2.new(1, -60, 1, 0),
    Position = UDim2.fromOffset(15, 0),
    BackgroundTransparency = 1,
    Text = "CART3R VOID HUB",
    TextColor3 = Colors.White,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Top)

local Close = make("TextButton", {
    Size = UDim2.fromOffset(38, 32),
    Position = UDim2.new(1, -45, 0, 8),
    BackgroundColor3 = Color3.fromRGB(130, 45, 45),
    Text = "X",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 16
}, Top)

make("UICorner", {CornerRadius = UDim.new(0, 7)}, Close)

local Sidebar = make("ScrollingFrame", {
    Size = UDim2.new(0, 145, 1, -60),
    Position = UDim2.fromOffset(8, 55),
    BackgroundColor3 = Colors.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new()
}, Main)

make("UICorner", {CornerRadius = UDim.new(0, 8)}, Sidebar)

local SideLayout = make("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

local Content = make("Frame", {
    Size = UDim2.new(1, -165, 1, -60),
    Position = UDim2.fromOffset(155, 55),
    BackgroundTransparency = 1
}, Main)

local Pages = {}
local CurrentPage
local NotifyLabel

local function notify(message)
    if NotifyLabel then NotifyLabel:Destroy() end

    NotifyLabel = make("TextLabel", {
        Size = UDim2.fromOffset(300, 42),
        Position = UDim2.new(0.5, -150, 1, -60),
        BackgroundColor3 = Colors.Panel,
        TextColor3 = Colors.White,
        Text = tostring(message),
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        ZIndex = 10
    }, GUI)

    make("UICorner", {CornerRadius = UDim.new(0, 8)}, NotifyLabel)

    task.delay(2.5, function()
        if NotifyLabel then
            NotifyLabel:Destroy()
            NotifyLabel = nil
        end
    end)
end

local function getCharacter()
    return Player.Character
end

local function getHumanoid()
    local c = getCharacter()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local c = getCharacter()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function createPage(name)
    local page = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Colors.Panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        Visible = false,
        CanvasSize = UDim2.new()
    }, Content)

    make("UICorner", {CornerRadius = UDim.new(0, 8)}, page)

    local layout = make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)

    Pages[name] = page

    local tab = make("TextButton", {
        Size = UDim2.new(1, -8, 0, 35),
        BackgroundColor3 = Colors.Background,
        Text = name,
        TextColor3 = Colors.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11
    }, Sidebar)

    make("UICorner", {CornerRadius = UDim.new(0, 7)}, tab)

    tab.Activated:Connect(function()
        if CurrentPage then CurrentPage.Visible = false end
        CurrentPage = page
        page.Visible = true
        notify(name .. " opened")
    end)

    if not CurrentPage then
        CurrentPage = page
        page.Visible = true
    end

    return page
end

local function section(page, name)
    make("TextLabel", {
        Size = UDim2.new(1, -12, 0, 27),
        BackgroundTransparency = 1,
        Text = "  " .. name,
        TextColor3 = Colors.Green,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, page)
end

local function button(page, name, callback, experimental)
    local b = make("TextButton", {
        Size = UDim2.new(1, -12, 0, 34),
        BackgroundColor3 = experimental and Colors.Amber or Colors.Background,
        Text = name,
        TextColor3 = Colors.White,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold
    }, page)

    make("UICorner", {CornerRadius = UDim.new(0, 7)}, b)

    b.Activated:Connect(function()
        if callback then
            callback()
        else
            notify(name .. " needs verified game support")
        end
    end)

    return b
end

local function toggle(page, name, callback, initial)
    local enabled = initial or false

    local b = button(page, name .. ": OFF", nil)

    b.Activated:Connect(function()
        enabled = not enabled
        b.Text = name .. ": " .. (enabled and "ON" or "OFF")
        b.BackgroundColor3 = enabled and Colors.Green or Colors.Background
        callback(enabled)
    end)

    return b
end

local function experimental(page, name)
    button(page, name, function()
        notify(name .. " requires verified game-side implementation")
    end, true)
end

local function sliderButtons(page, name, key, minimum, maximum, step)
    button(page, name .. " -", function()
        State[key] = math.max(minimum, State[key] - step)
        notify(name .. ": " .. State[key])
    end)

    button(page, name .. " +", function()
        State[key] = math.min(maximum, State[key] + step)
        notify(name .. ": " .. State[key])
    end)
end

-- TAB 1: FUN
local Fun = createPage("Fun")
section(Fun, "FUN FEATURES")

experimental(Fun, "Reveal Map")
experimental(Fun, "Teleport All Trees")
experimental(Fun, "Teleport Big Trees")
experimental(Fun, "Teleport Chests")
experimental(Fun, "Teleport Children [BETA]")
experimental(Fun, "Teleport Entities")
experimental(Fun, "Freeze Entities")

-- TAB 2: MAIN
local MainPage = createPage("Main")
section(MainPage, "MAIN FEATURES")

experimental(MainPage, "Ore Aura")
toggle(MainPage, "Range Circle", function(v)
    State.TreeAuraVisual = v
end)
sliderButtons(MainPage, "Aura Range", "Range", 10, 250, 10)
experimental(MainPage, "Kill Aura")
experimental(MainPage, "Require Hand Check")
experimental(MainPage, "Auto TP to Targets")
experimental(MainPage, "Infinite Saplings Exploit")
experimental(MainPage, "Spam Plant")
experimental(MainPage, "Restart Exploit")
experimental(MainPage, "Entity Godmode")
experimental(MainPage, "Become Invincible")
sliderButtons(MainPage, "Hip Height", "HipHeight", 0, 30, 1)
experimental(MainPage, "Aura")
experimental(MainPage, "Tree Farm")
experimental(MainPage, "Auto Eat")
experimental(MainPage, "Auto Bandage")
experimental(MainPage, "Hitbox Expansion")
experimental(MainPage, "Security / Anti-AFK")

-- TAB 3: AUTO
local Auto = createPage("Auto")
section(Auto, "AUTOMATION")

experimental(Auto, "Auto Chop Trees")
experimental(Auto, "Auto Chop Tree Type")
experimental(Auto, "Auto Chop Trees Range")
experimental(Auto, "Auto Plant Saplings")
experimental(Auto, "Chop Status Visualiser")
experimental(Auto, "Auto Eat Food")
experimental(Auto, "Hunger Threshold")
experimental(Auto, "Auto Bandage")
experimental(Auto, "MedKit Included")
experimental(Auto, "Heal Below")
experimental(Auto, "Hitbox Size Multiplier")
experimental(Auto, "Auto Skip Night")
experimental(Auto, "Auto Stun")
experimental(Auto, "Auto Crock Pot")
experimental(Auto, "Food Choice")
experimental(Auto, "Bring Food")
experimental(Auto, "Auto Campfire")
experimental(Auto, "Fuel Type")
experimental(Auto, "Auto Fill")
experimental(Auto, "Start Fuel Threshold")
experimental(Auto, "Auto Scrap Logs")
experimental(Auto, "Auto Scrap Gears")
experimental(Auto, "Auto Pickup Flowers")
experimental(Auto, "Auto Collect Coin Stacks")
experimental(Auto, "Auto Open Seed Boxes")
experimental(Auto, "Auto Chest [BETA]")
experimental(Auto, "Plant & Build Stuff")
experimental(Auto, "Plant Saplings")
experimental(Auto, "Build Log Walls in Circle")

-- TAB 4: MISC
local Misc = createPage("Misc")
section(Misc, "MISCELLANEOUS")

button(Misc, "Reset Camera", function()
    Camera.FieldOfView = Original.FOV
    notify("Camera reset")
end)

toggle(Misc, "Fullbright", function(v)
    State.Fullbright = v
    if v then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = Original.Brightness
        Lighting.ClockTime = Original.ClockTime
        Lighting.GlobalShadows = true
    end
end)

toggle(Misc, "Remove Fog", function(v)
    State.RemoveFog = v
    Lighting.FogStart = v and 0 or Original.FogStart
    Lighting.FogEnd = v and 100000 or Original.FogEnd
end)

toggle(Misc, "Remove Sky", function(v)
    State.RemoveSky = v
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") then
            obj.Enabled = not v
        end
    end
end)

toggle(Misc, "Show Coordinates", function(v)
    State.Coordinates = v
end)

-- TAB 5: UPDATE FOCUSED
local Updates = createPage("Update Focused")
section(Updates, "UPDATE FEATURES")

for _, name in ipairs({
    "Christmas", "Halloween", "Bee", "Alien", "Easter",
    "Jungle", "Valentines", "Hard Mode", "Fairy", "Classes",
    "Reindeer Quests", "Feed Chubby Reindeer", "Mail Delivery",
    "Scales", "Lights", "Ice Race"
}) do
    experimental(Updates, name)
end

-- TAB 6: DAY FARM
local DayFarm = createPage("Day Farm")
section(DayFarm, "DAY FARM")

button(DayFarm, "Day Statistics", function()
    notify("Day: " .. tostring(workspace:GetAttribute("Day") or "Unknown"))
end)

experimental(DayFarm, "Day Farm Status")
experimental(DayFarm, "Skipped Steps")
experimental(DayFarm, "Start Day Farm")
experimental(DayFarm, "Stop Find Task")

-- TAB 7: BRING STUFF
local Bring = createPage("Bring Stuff")
section(Bring, "BRING SETTINGS")

experimental(Bring, "Use Freecam")
experimental(Bring, "Untouchable by Others")
experimental(Bring, "Bring Method: Ultra Fast")
experimental(Bring, "Bring Location: Player")
experimental(Bring, "Max Per Item: 100")
experimental(Bring, "Bring Cooldown: 1")
experimental(Bring, "No Bring Amount Limit")
experimental(Bring, "Bring Height: 20")

section(Bring, "ITEM CATEGORIES")

for _, name in ipairs({
    "Bring Cultists", "Bring Meteor Items", "Bring Fuel [BETA]",
    "Bring Logs [BETA]", "Bring Food", "Bring Healing",
    "Bring Gears", "Bring Guns & Armor", "Bring Others"
}) do
    experimental(Bring, name)
end

-- TAB 8: LOCAL PLAYER
local Local = createPage("Local Player")
section(Local, "TELEPORT LOCATIONS")

for _, name in ipairs({
    "Camp", "Stronghold", "Cultist Generator Base",
    "Stronghold Diamond Chest", "Caravan", "Fairy", "Anvil"
}) do
    experimental(Local, "Teleport to " .. name)
end

section(Local, "MOVEMENT")

sliderButtons(Local, "Walk Speed", "WalkSpeed", 8, 100, 4)
sliderButtons(Local, "Fly Speed", "FlySpeed", 10, 150, 5)
sliderButtons(Local, "Field Of View", "FOV", 40, 120, 5)

toggle(Local, "Fly", function(v)
    State.Fly = v
    notify("Fly " .. (v and "enabled" or "disabled"))
end)

toggle(Local, "Noclip", function(v)
    State.Noclip = v
end)

toggle(Local, "Infinite Jump", function(v)
    State.InfiniteJump = v
end)

button(Local, "TP Walk", function()
    notify("TP Walk requires additional movement implementation")
end)

button(Local, "Rich Shader", function()
    notify("Shader preset unavailable")
end)

button(Local, "Shader Color", function()
    notify("Shader color editor unavailable")
end)

button(Local, "Lighting Theme", function()
    notify("Lighting theme selector unavailable")
end)

button(Local, "Enable Lighting Theme", function()
    notify("Lighting theme unavailable")
end)

button(Local, "Aesthetic Lighting", function()
    notify("Aesthetic lighting preset unavailable")
end)

-- LOCAL PLAYER LOOP
local originalCollisions = {}

local function restoreCollisions()
    for part, value in pairs(originalCollisions) do
        if part and part.Parent then
            part.CanCollide = value
        end
    end
    table.clear(originalCollisions)
end

local function stopAll()
    State.Fly = false
    State.Noclip = false
    State.InfiniteJump = false
    State.Fullbright = false
    State.RemoveFog = false
    State.RemoveSky = false
    State.Coordinates = false

    restoreCollisions()

    Lighting.Brightness = Original.Brightness
    Lighting.ClockTime = Original.ClockTime
    Lighting.FogStart = Original.FogStart
    Lighting.FogEnd = Original.FogEnd
    Lighting.GlobalShadows = true

    Camera.FieldOfView = Original.FOV

    local h = getHumanoid()
    if h then
        h.WalkSpeed = 16
        h.HipHeight = 0
    end

    notify("Local settings restored")
end

RunService.Heartbeat:Connect(function()
    local h = getHumanoid()
    local root = getRoot()
    local character = getCharacter()

    if h then
        h.WalkSpeed = State.Speed
        h.HipHeight = State.HipHeight
    end

    if State.Noclip and character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                if originalCollisions[part] == nil then
                    originalCollisions[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    elseif next(originalCollisions) then
        restoreCollisions()
    end

    if State.Fly and root and h then
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += Camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= Camera.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= Camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += Camera.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.yAxis
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            direction -= Vector3.yAxis
        end

        root.AssemblyLinearVelocity = direction.Magnitude > 0
            and direction.Unit * State.FlySpeed
            or Vector3.zero

        h:ChangeState(Enum.HumanoidStateType.Physics)
    end

    if State.Coordinates and root then
        notify(string.format(
            "X %.0f | Y %.0f | Z %.0f",
            root.Position.X,
            root.Position.Y,
            root.Position.Z
        ))
        State.Coordinates = false
    end

    Camera.FieldOfView = State.FOV
end)

UIS.JumpRequest:Connect(function()
    if State.InfiniteJump then
        local h = getHumanoid()
        if h then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

Player.CharacterAdded:Connect(function()
    restoreCollisions()
end)

Close.Activated:Connect(function()
    Main.Visible = false
end)

local Reopen = make("TextButton", {
    Size = UDim2.fromOffset(110, 35),
    Position = UDim2.new(0, 12, 0.5, -17),
    BackgroundColor3 = Colors.Green,
    Text = "OPEN CART3R",
    TextColor3 = Colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    Visible = false
}, GUI)

make("UICorner", {CornerRadius = UDim.new(0, 8)}, Reopen)

Close.Activated:Connect(function()
    Main.Visible = false
    Reopen.Visible = true
end)

Reopen.Activated:Connect(function()
    Main.Visible = true
    Reopen.Visible = false
end)

-- DRAG WINDOW
local dragging = false
local dragStart
local startPosition

Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

button(Local, "STOP ALL", stopAll)

notify("CART3R VOID HUB loaded")
