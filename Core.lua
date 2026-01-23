return function()

local _Players = game:GetService("Players")
local _LP = _Players.LocalPlayer
local _RS = game:GetService("RunService")
local _TS = game:GetService("TweenService")

local _GAPS = {
    Vector3.new(200.0, -2.8, 0.0),
    Vector3.new(284.0, -2.8, 0.0),
    Vector3.new(398.0, -2.8, 0.0),
    Vector3.new(542.0, -2.8, 0.0),
    Vector3.new(756.1, -2.8, 0.0),
    Vector3.new(1072.5, -2.8, 1.2),
    Vector3.new(1552.7, -2.8, 5.3),
    Vector3.new(2244.2, -2.8, -1.2),
    Vector3.new(2588.4, -2.8, 0.9)
}

local _idx = 1
local _bat = false
local _rag = false
local _esp = false
local _hit = false
local _inst = false
local _size = 15

local _GUI = Instance.new("ScreenGui")
_GUI.Name = "WaveHub"
_GUI.Parent = game.CoreGui

local _MF = Instance.new("Frame", _GUI)
_MF.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
_MF.BorderColor3 = Color3.fromRGB(0, 255, 255)
_MF.Size = UDim2.new(0, 320, 0, 420)
_MF.Position = UDim2.new(0.5, -160, 0.5, -210)
_MF.Active = true
_MF.Draggable = true
Instance.new("UICorner", _MF)

local _SF = Instance.new("ScrollingFrame", _MF)
_SF.Size = UDim2.new(1, 0, 1, -110)
_SF.Position = UDim2.new(0, 0, 0, 60)
_SF.BackgroundTransparency = 1
_SF.CanvasSize = UDim2.new(0, 0, 0, 750)
_SF.ScrollBarImageTransparency = 0.4

local _MB = Instance.new("TextButton", _GUI)
_MB.Size = UDim2.new(0, 180, 0, 40)
_MB.Position = UDim2.new(0.5, -90, 0, 15)
_MB.Text = "ABRIR WAVE HUB"
_MB.Visible = false
_MB.BackgroundColor3 = Color3.fromRGB(20,20,20)
_MB.TextColor3 = Color3.fromRGB(0,255,255)
Instance.new("UICorner", _MB)

local _CB = Instance.new("TextButton", _MF)
_CB.Size = UDim2.new(0, 35, 0, 35)
_CB.Position = UDim2.new(1, -40, 0, 5)
_CB.Text = "X"
_CB.TextColor3 = Color3.new(1, 0, 0)
_CB.BackgroundTransparency = 1

_CB.MouseButton1Click:Connect(function()
    _MF.Visible = false
    _MB.Visible = true
end)

_MB.MouseButton1Click:Connect(function()
    _MF.Visible = true
    _MB.Visible = false
end)

local function _move(_p)
    local _c = _LP.Character
    local _h = _c and _c:FindFirstChild("HumanoidRootPart")
    if _h then
        local _d = (_h.Position - _p).Magnitude
        _TS:Create(
            _h,
            TweenInfo.new(_d > 400 and 0.8 or 0.4, Enum.EasingStyle.Linear),
            {CFrame = CFrame.new(_p + Vector3.new(0, 5, 0))}
        ):Play()
    end
end

local _y = 10
local function _btn(_t, _tp, _f)
    local _b = Instance.new("TextButton", _SF)
    _b.Size = UDim2.new(0.9, 0, 0, 45)
    _b.Position = UDim2.new(0.05, 0, 0, _y)
    _b.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    _b.TextColor3 = Color3.fromRGB(0, 255, 255)
    _b.Text = _t .. (_tp == "toggle" and ": OFF" or "")
    _b.TextSize = 18
    Instance.new("UICorner", _b)
    _y = _y + 52

    local _st = false
    _b.MouseButton1Click:Connect(function()
        if _tp == "toggle" then
            _st = not _st
            _b.Text = _t .. ": " .. (_st and "ON" or "OFF")
            _f(_st)
        else
            _f()
        end
    end)
end

_btn("GAP UP", "action", function()
    _idx = math.min(_idx + 1, #_GAPS)
    _move(_GAPS[_idx])
end)

_btn("GAP DOWN", "action", function()
    _idx = math.max(_idx - 1, 1)
    _move(_GAPS[_idx])
end)

_btn("Hitbox Expander", "toggle", function(v)
    _hit = v
end)

local _in = Instance.new("TextBox", _SF)
_in.Size = UDim2.new(0.9, 0, 0, 40)
_in.Position = UDim2.new(0.05, 0, 0, _y)
_in.Text = "Tamanho: 15"
_in.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
_in.TextColor3 = Color3.fromRGB(0,255,255)
_y = _y + 50

_in.FocusLost:Connect(function()
    _size = tonumber(_in.Text:match("%d+")) or 15
end)

_btn("Auto Bat", "toggle", function(v) _bat = v end)
_btn("Anti-Ragdoll", "toggle", function(v) _rag = v end)
_btn("Player ESP", "toggle", function(v) _esp = v end)
_btn("Instant Take", "toggle", function(v) _inst = v end)
_btn("Unlock Zoom", "action", function()
    _LP.CameraMaxZoomDistance = 10000
end)

local function _getBat()
    local _bp = _LP:FindFirstChild("Backpack")
    local _ch = _LP.Character
    if not _bp or not _ch then return end

    local _nm = {"morcego","bastão","bastao","bat","stick","espada","sword"}
    for _, i in ipairs(_bp:GetChildren()) do
        if i:IsA("Tool") then
            for _, n in ipairs(_nm) do
                if i.Name:lower():find(n) then
                    _ch:FindFirstChildOfClass("Humanoid"):EquipTool(i)
                    return i
                end
            end
        end
    end
end

_RS.RenderStepped:Connect(function()
    local _ch = _LP.Character
    if not _ch then return end

    local _hm = _ch:FindFirstChildOfClass("Humanoid")
    local _hr = _ch:FindFirstChild("HumanoidRootPart")

    if _rag and _hm then
        _hm:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        _hm:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        _hm:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        _hm.Sit = false
        _hm.PlatformStand = false
    end

    for _, p in ipairs(_Players:GetPlayers()) do
        if p ~= _LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local th = p.Character.HumanoidRootPart
            local hd = p.Character:FindFirstChild("Head")

            if _esp and hd then
                if not hd:FindFirstChild("_EL") then
                    local bg = Instance.new("BillboardGui", hd)
                    bg.Name = "_EL"
                    bg.AlwaysOnTop = true
                    bg.Size = UDim2.new(0,100,0,50)
                    bg.StudsOffset = Vector3.new(0,2,0)

                    local tl = Instance.new("TextLabel", bg)
                    tl.Size = UDim2.new(1,0,1,0)
                    tl.BackgroundTransparency = 1
                    tl.Text = p.DisplayName or p.Name
                    tl.TextColor3 = Color3.fromRGB(0,255,255)
                    tl.TextStrokeTransparency = 0
                    tl.Font = Enum.Font.GothamBold
                    tl.TextSize = 14
                end
            elseif hd and hd:FindFirstChild("_EL") then
                hd._EL:Destroy()
            end

            if _hit then
                th.Size = Vector3.new(_size,_size,_size)
                th.Transparency = 0.8
                th.CanCollide = false
            else
                th.Size = Vector3.new(2,2,1)
                th.Transparency = 0
                th.CanCollide = true
            end

            if _bat and _hr then
                if (_hr.Position - th.Position).Magnitude <= (_size/2 + 8) then
                    local tl = _getBat()
                    if tl then tl:Activate() end
                end
            end
        end
    end

    if _inst then
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                v.HoldDuration = 0
            end
        end
    end
end)

_LP.CharacterAdded:Connect(function()
    _idx = 1
end)

end
