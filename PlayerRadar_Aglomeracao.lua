local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local RANGE = 35
local MIN_GROUP = 3
local UPDATE_RATE = 0.5

local gui = Instance.new("ScreenGui")
gui.Name = "PlayerRadar"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(250,230)
panel.Position = UDim2.new(.5,-125,.5,-115)
panel.BackgroundColor3 = Color3.fromRGB(10,10,10)
panel.Parent = gui
Instance.new("UICorner",panel).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "PLAYER RADAR"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = panel

local info = Instance.new("TextLabel")
info.Position = UDim2.fromOffset(10,45)
info.Size = UDim2.new(1,-20,0,65)
info.BackgroundTransparency = 1
info.Text = "Aguardando detecção..."
info.TextColor3 = Color3.new(1,1,1)
info.TextWrapped = true
info.TextSize = 12
info.Parent = panel

local function makeButton(name,y,callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-24,0,35)
    b.Position = UDim2.fromOffset(12,y)
    b.BackgroundColor3 = Color3.fromRGB(35,35,35)
    b.Text = name
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = panel
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    b.Activated:Connect(callback)
    return b
end

local espEnabled = false
local highlights = {}

-- Detecta grupos de jogadores próximos uns dos outros.
-- Cada grupo é contado uma única vez.
local function getGroups()
    local characters = {}

    for _,p in ipairs(Players:GetPlayers()) do
        local char = p.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if char and root and hum and hum.Health > 0 then
            table.insert(characters, {
                player = p,
                character = char,
                root = root
            })
        end
    end

    local visited = {}
    local marked = {}
    local groupCount = 0

    for i, start in ipairs(characters) do
        if not visited[i] then
            local queue = {i}
            local component = {}
            visited[i] = true
            local head = 1

            while head <= #queue do
                local currentIndex = queue[head]
                head += 1

                local current = characters[currentIndex]
                table.insert(component, current)

                for j, other in ipairs(characters) do
                    if not visited[j] then
                        local distance =
                            (current.root.Position - other.root.Position).Magnitude

                        if distance <= RANGE then
                            visited[j] = true
                            table.insert(queue, j)
                        end
                    end
                end
            end

            if #component >= MIN_GROUP then
                groupCount += 1
                for _, member in ipairs(component) do
                    marked[member.character] = member.player
                end
            end
        end
    end

    return marked, groupCount
end

local function clearESP()
    for _, h in pairs(highlights) do
        h:Destroy()
    end
    table.clear(highlights)
end

local function updateRadar()
    local marked, groups = getGroups()
    local total = 0

    for char in pairs(marked) do
        total += 1

        if espEnabled and not highlights[char] then
            local h = Instance.new("Highlight")
            h.Adornee = char
            h.FillColor = Color3.new(1,1,1)
            h.OutlineColor = Color3.new(0,0,0)
            h.FillTransparency = 0.65
            h.Parent = gui
            highlights[char] = h
        end
    end

    for char, h in pairs(highlights) do
        if not marked[char] or not espEnabled or not char.Parent then
            h:Destroy()
            highlights[char] = nil
        end
    end

    info.Text = "Jogadores detectados: " .. total ..
        "\nAglomerações: " .. groups ..
        "\nRaio: " .. RANGE .. " studs"
end

makeButton("SCAN PLAYERS",120,updateRadar)

local label = Instance.new("TextLabel")
label.Position = UDim2.fromOffset(12,175)
label.Size = UDim2.fromOffset(140,35)
label.BackgroundTransparency = 1
label.Text = "ESP AGLOMERAÇÃO"
label.TextColor3 = Color3.new(1,1,1)
label.Font = Enum.Font.GothamBold
label.TextSize = 12
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = panel

local track = Instance.new("TextButton")
track.Size = UDim2.fromOffset(48,27)
track.Position = UDim2.new(1,-62,0,179)
track.BackgroundColor3 = Color3.fromRGB(65,65,65)
track.Text = ""
track.Parent = panel
Instance.new("UICorner",track).CornerRadius = UDim.new(1,0)

local circle = Instance.new("Frame")
circle.Size = UDim2.fromOffset(19,19)
circle.Position = UDim2.fromOffset(4,4)
circle.BackgroundColor3 = Color3.new(1,1,1)
circle.Parent = track
Instance.new("UICorner",circle).CornerRadius = UDim.new(1,0)

track.Activated:Connect(function()
    espEnabled = not espEnabled

    track.BackgroundColor3 = espEnabled
        and Color3.fromRGB(130,130,130)
        or Color3.fromRGB(65,65,65)

    circle:TweenPosition(
        espEnabled and UDim2.fromOffset(25,4)
        or UDim2.fromOffset(4,4),
        "Out","Quad",.18,true
    )

    if not espEnabled then
        clearESP()
    end

    updateRadar()
end)

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.fromOffset(50,50)
toggle.Position = UDim2.new(0,18,.5,-25)
toggle.BackgroundColor3 = Color3.fromRGB(0,0,0)
toggle.Text = "≡"
toggle.TextColor3 = Color3.new(1,1,1)
toggle.TextSize = 25
toggle.Parent = gui
Instance.new("UICorner",toggle).CornerRadius = UDim.new(1,0)

toggle.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed >= UPDATE_RATE then
        elapsed = 0
        updateRadar()
    end
end)

updateRadar()
