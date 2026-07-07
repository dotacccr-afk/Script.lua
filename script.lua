local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- Очистка
local existingUI = CoreGui:FindFirstChild("DeltaBlackUI")
if existingUI then existingUI:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaBlackUI"
local success, hui = pcall(function() return gethui() end)
ScreenGui.Parent = success and hui or CoreGui

-- Уменьшенный основной фрейм (размер 280x400)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 400)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Thickness = 3

local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundTransparency = 1

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "DELTA PANEL"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local ToggleBtn = Instance.new("TextButton", TopBar)
ToggleBtn.Size = UDim2.new(0, 40, 0, 40)
ToggleBtn.Position = UDim2.new(1, -45, 0, 0)
ToggleBtn.BackgroundTransparency = 1
ToggleBtn.Text = "-"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 20

local Content = Instance.new("ScrollingFrame", MainFrame)
Content.Size = UDim2.new(1, 0, 1, -40)
Content.Position = UDim2.new(0, 0, 0, 40)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 2

local UIListLayout = Instance.new("UIListLayout", Content)
UIListLayout.Padding = UDim.new(0, 12)
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local UIPadding = Instance.new("UIPadding", Content)
UIPadding.PaddingTop = UDim.new(0, 10)

-- Логика сворачивания
local isMinimized = false
ToggleBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    Content.Visible = not isMinimized
    MainFrame.Size = isMinimized and UDim2.new(0, 280, 0, 40) or UDim2.new(0, 280, 0, 400)
    ToggleBtn.Text = isMinimized and "+" or "-"
end)

-- Функции создания элементов (адаптированы под размер 250)
local function CreateButton(text, callback)
    local btn = Instance.new("TextButton", Content)
    btn.Size = UDim2.new(0, 250, 0, 35)
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", btn).Thickness = 1
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- 1. NOUCLIP
local noclip = false
local nBtn = CreateButton("NOUCLIP: OFF", function()
    noclip = not noclip
    nBtn.Text = noclip and "NOUCLIP: ON" or "NOUCLIP: OFF"
end)
RunService.Stepped:Connect(function()
    if noclip and LocalPlayer.Character then
        for _, p in pairs(LocalPlayer.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

-- 2. ECP (ESP)
local esp = false
local eBtn = CreateButton("ECP: OFF", function()
    esp = not esp
    eBtn.Text = esp and "ECP: ON" or "ECP: OFF"
end)
RunService.RenderStepped:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local h = p.Character:FindFirstChild("Highlight") or Instance.new("Highlight", p.Character)
            h.Enabled = esp
        end
    end
end)

-- 3. Anti-AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)
CreateButton("ANTI-AFK: ENABLED", function() end)

-- 4. Infinite Jump
local infJump = false
local iBtn = CreateButton("INF JUMP: OFF", function()
    infJump = not infJump
    iBtn.Text = infJump and "INF JUMP: ON" or "INF JUMP: OFF"
end)
UserInputService.JumpRequest:Connect(function()
    if infJump then LocalPlayer.Character.Humanoid:ChangeState("Jumping") end
end)

-- 5. SPEED
local sBox = Instance.new("TextBox", Content)
sBox.Size = UDim2.new(0, 250, 0, 35)
sBox.BackgroundColor3 = Color3.fromRGB(0,0,0)
sBox.PlaceholderText = "SPEED (16-250)"
sBox.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", sBox).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", sBox).Thickness = 1
sBox.FocusLost:Connect(function()
    if LocalPlayer.Character then LocalPlayer.Character.Humanoid.WalkSpeed = tonumber(sBox.Text) or 16 end
end)

-- 6. LEAVE
CreateButton("LEAVE GAME", function() game:Shutdown() end)
