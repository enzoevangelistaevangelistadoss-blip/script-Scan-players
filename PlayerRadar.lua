local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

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
info.Text = "Clique em SCAN PLAYERS"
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

local function scan()
    local bestCount = 0
    local target = nil

    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local count = 0
                for _,other in ipairs(Players:GetPlayers()) do
                    local r = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
                    if r and (r.Position-root.Position).Magnitude <= 35 then
                        count += 1
                    end
                end

                if count > bestCount then
                    bestCount = count
                    target = p
                end
            end
        end
    end

    if target then
        info.Text = "Área mais cheia!\n" .. bestCount .. " jogadores próximos de " .. target.Name
    else
        info.Text = "Nenhuma área encontrada."
    end
end

makeButton("SCAN PLAYERS",120,scan)

local espEnabled = false
local highlights = {}

local function clearESP()
    for _,h in pairs(highlights) do
        h:Destroy()
    end
    table.clear(highlights)
end

local function addESP(p)
    if p == LocalPlayer or not p.Character then return end

    local char = p.Character
    if highlights[char] then return end

    local h = Instance.new("Highlight")
    h.Adornee = char
    h.FillColor = Color3.new(1,1,1)
    h.OutlineColor = Color3.new(0,0,0)
    h.FillTransparency = .65
    h.Parent = gui
    highlights[char] = h
end

local label = Instance.new("TextLabel")
label.Position = UDim2.fromOffset(12,175)
label.Size = UDim2.fromOffset(140,35)
label.BackgroundTransparency = 1
label.Text = "ESP"
label.TextColor3 = Color3.new(1,1,1)
label.Font = Enum.Font.GothamBold
label.TextSize = 14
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
        and Color3.fromRGB(35,115,235)
        or Color3.fromRGB(65,65,65)

    circle:TweenPosition(
        espEnabled and UDim2.fromOffset(25,4)
        or UDim2.fromOffset(4,4),
        "Out","Quad",.18,true
    )

    clearESP()

    if espEnabled then
        for _,p in ipairs(Players:GetPlayers()) do
            addESP(p)
        end
    end
end)

local function connectPlayer(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        if espEnabled then
            addESP(p)
        end
    end)
end

Players.PlayerAdded:Connect(connectPlayer)

for _,p in ipairs(Players:GetPlayers()) do
    connectPlayer(p)
end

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
