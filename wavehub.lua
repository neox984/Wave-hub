local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local GAP_POSITIONS = {
    Vector3.new(200.00, -2.82, 0.00),
    Vector3.new(284.00, -2.82, 0.00),
    Vector3.new(398.00, -2.82, 0.00),
    Vector3.new(542.00, -2.82, 0.00),
    Vector3.new(756.10, -2.82, 0.05),
    Vector3.new(1072.52, -2.82, 1.26),
    Vector3.new(1552.73, -2.82, 5.37),
    Vector3.new(2244.23, -2.82, -1.24),
    Vector3.new(2588.48, -2.82, 0.99)
}

local currentGapIndex = 0
local autoBatActive = false
local antiRagdollActive = false
local playerESPActive = false
local hitboxExpandActive = false
local instantOn = false
local hitboxValue = 15

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
MainFrame.BorderSizePixel = 3
MainFrame.BorderColor3 = Color3.fromRGB(0, 255, 255)
MainFrame.Size = UDim2.new(0, 320, 0, 420)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 60)
Title.BackgroundTransparency = 1
Title.Text = "WAVE HUB"
Title.TextColor3 = Color3.fromRGB(0, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 35

local ScrollFrame = Instance.new("ScrollingFrame", MainFrame)
ScrollFrame.Size = UDim2.new(1, 0, 1, -120)
ScrollFrame.Position = UDim2.new(0, 0, 0, 70)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 750)
ScrollFrame.ScrollBarThickness = 5

local MiniBar = Instance.new("TextButton", ScreenGui)
MiniBar.Size = UDim2.new(0, 250, 0, 40)
MiniBar.Position = UDim2.new(0.5, -125, 0, 10)
MiniBar.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
MiniBar.BorderColor3 = Color3.fromRGB(0, 255, 255)
MiniBar.Text = "OPEN WAVE HUB"
MiniBar.TextColor3 = Color3.fromRGB(0, 255, 255)
MiniBar.Font = Enum.Font.SourceSansBold
MiniBar.TextSize = 20
MiniBar.Visible = false
Instance.new("UICorner", MiniBar)

local CloseBtn = Instance.new("TextButton", MainFrame)
CloseBtn.Size = UDim2.new(0, 40, 0, 40)
CloseBtn.Position = UDim2.new(1, -45, 0, 10)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "<"
CloseBtn.TextColor3 = Color3.fromRGB(0, 255, 255)
CloseBtn.TextSize = 40
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    MiniBar.Visible = true
end)

MiniBar.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    MiniBar.Visible = false
end)

LocalPlayer.CharacterAdded:Connect(function()
    currentGapIndex = 0
end)

local ypos = 10
local function createBtn(text, callback)
    local btn = Instance.new("TextButton", ScrollFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.Position = UDim2.new(0.05, 0, 0, ypos)
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    btn.BorderColor3 = Color3.fromRGB(0, 255, 255)
    btn.BorderSizePixel = 1
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(0, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 22
    Instance.new("UICorner", btn)
    ypos = ypos + 55
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function updateHitbox()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            if hitboxExpandActive then
                hrp.Size = Vector3.new(hitboxValue, hitboxValue, hitboxValue)
                hrp.Transparency = 0.7
                hrp.BrickColor = BrickColor.new("Really blue")
                hrp.Material = Enum.Material.Neon
                hrp.CanCollide = false
            else
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 0
                hrp.BrickColor = BrickColor.new("Medium stone grey")
                hrp.Material = Enum.Material.Plastic
                hrp.CanCollide = true
            end
        end
    end
end

local function teleport(step)
    if currentGapIndex + step > #GAP_POSITIONS then
        currentGapIndex = 1
    elseif currentGapIndex + step < 1 then
        currentGapIndex = #GAP_POSITIONS
    else
        currentGapIndex = currentGapIndex + step
    end
    
    local targetPos = GAP_POSITIONS[currentGapIndex]
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local nc = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            end
        end)
        TweenService:Create(hrp, TweenInfo.new(0.15), {CFrame = CFrame.new(targetPos + Vector3.new(0,4,0))}):Play()
        task.delay(0.2, function() nc:Disconnect() end)
    end
end

createBtn("GAP UP", function() teleport(1) end)
createBtn("GAP DOWN", function() teleport(-1) end)

local hbBtn = createBtn("Hitbox Expander: OFF", function()
    hitboxExpandActive = not hitboxExpandActive
    hbBtn.Text = "Hitbox Expander: " .. (hitboxExpandActive and "ON" or "OFF")
    updateHitbox()
end)

local hbInput = Instance.new("TextBox", ScrollFrame)
hbInput.Size = UDim2.new(0.9, 0, 0, 45)
hbInput.Position = UDim2.new(0.05, 0, 0, ypos)
hbInput.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
hbInput.BorderColor3 = Color3.fromRGB(0, 255, 255)
hbInput.BorderSizePixel = 1
hbInput.TextColor3 = Color3.fromRGB(0, 255, 255)
hbInput.Font = Enum.Font.SourceSansBold
hbInput.TextSize = 22
hbInput.Text = "Hitbox Size: 15"
hbInput.ClearTextOnFocus = false
Instance.new("UICorner", hbInput)
ypos = ypos + 55

hbInput.FocusLost:Connect(function()
    local val = tonumber(hbInput.Text:match("%d+"))
    if val then
        hitboxValue = val
        hbInput.Text = "Hitbox Size: " .. val
        if hitboxExpandActive then updateHitbox() end
    end
end)

local abBtn = createBtn("Auto Bat: OFF", function()
    autoBatActive = not autoBatActive
    abBtn.Text = "Auto Bat: " .. (autoBatActive and "ON" or "OFF")
end)

local arBtn = createBtn("Anti-Knockback: OFF", function()
    antiRagdollActive = not antiRagdollActive
    arBtn.Text = "Anti-Knockback: " .. (antiRagdollActive and "ON" or "OFF")
end)

local espBtn = createBtn("Player ESP: OFF", function()
    playerESPActive = not playerESPActive
    espBtn.Text = "Player ESP: " .. (playerESPActive and "ON" or "OFF")
    if not playerESPActive then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("ESP") then
                p.Character.Head.ESP:Destroy()
            end
        end
    end
end)

local instBtn = createBtn("Instant Take: OFF", function()
    instantOn = not instantOn
    instBtn.Text = "Instant Take: " .. (instantOn and "ON" or "OFF")
end)

createBtn("Unlock Zoom", function() LocalPlayer.CameraMaxZoomDistance = 10000 end)

task.spawn(function()
    while task.wait(0.5) do
        updateHitbox()
        if playerESPActive then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                    local head = p.Character.Head
                    if not head:FindFirstChild("ESP") then
                        local bbg = Instance.new("BillboardGui", head)
                        bbg.Name = "ESP"
                        bbg.Size = UDim2.new(0, 100, 0, 24)
                        bbg.AlwaysOnTop = true
                        bbg.StudsOffset = Vector3.new(0, 3, 0)
                        local lbl = Instance.new("TextLabel", bbg)
                        lbl.Text = p.DisplayName
                        lbl.TextColor3 = Color3.new(0, 1, 1)
                        lbl.BackgroundTransparency = 1
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 14
                    end
                end
            end
        end
        if instantOn then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") then v.HoldDuration = 0 end
            end
        end
    end
end)

task.spawn(function()
    while RunService.RenderStepped:Wait() do
        if autoBatActive and LocalPlayer.Character then
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
            if tool then
                tool.Parent = LocalPlayer.Character
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local dist = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                        if dist < (hitboxValue/2 + 5) then
                            tool:Activate()
                        end
                    end
                end
            end
        end
        if antiRagdollActive and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            local hum = LocalPlayer.Character.Humanoid
            hum.PlatformStand = false
            hum.Sit = false
            if hum:GetState() == Enum.HumanoidStateType.Ragdoll then hum:ChangeState(Enum.HumanoidStateType.Running) end
        end
    end
end)

local Footer = Instance.new("TextLabel", MainFrame)
Footer.Size = UDim2.new(1, 0, 0, 30)
Footer.Position = UDim2.new(0, 0, 1, -30)
Footer.BackgroundTransparency = 1
Footer.Text = "WAVE HUB | TikTok"
Footer.TextColor3 = Color3.fromRGB(0, 255, 255)
Footer.TextSize = 14
