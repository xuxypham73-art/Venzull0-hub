local ScreenGui = Instance.new("ScreenGui")
local MainButton = Instance.new("TextButton")
local Player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")

-- --- GIAO DIỆN KÉO THẢ (Di chuyển được) ---
ScreenGui.Parent = game.CoreGui
MainButton.Parent = ScreenGui
MainButton.BackgroundColor3 = Color3.fromRGB(255, 0, 100)
MainButton.Position = UDim2.new(0.1, 0, 0.5, 0)
MainButton.Size = UDim2.new(0, 100, 0, 45)
MainButton.Text = "AUTO: OFF"
MainButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MainButton.Font = Enum.Font.SourceSansBold
MainButton.TextSize = 14
MainButton.Draggable = true 
local Corner = Instance.new("UICorner")
Corner.Parent = MainButton

-- --- CÀI ĐẶT ---
local IsActive = false
local SpeedValue = 1.2 -- Tốc độ chạy
local DodgeDist = 40   -- Khoảng cách nhận diện Bot

-- --- HÀM KIỂM TRA BOT (Dành riêng cho Evade) ---
local function GetNextbot()
    for _, v in pairs(game.Workspace:GetChildren()) do
        -- Evade thường để Bot là Model có HumanoidRootPart và không có Player liên kết
        if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and not game.Players:GetPlayerFromCharacter(v) then
            -- Kiểm tra thêm nếu Model đó có tên hoặc thuộc tính của Nextbot
            local dist = (Player.Character.HumanoidRootPart.Position - v.HumanoidRootPart.Position).Magnitude
            if dist < DodgeDist then
                return v
            end
        end
    end
    return nil
end

-- --- VÒNG LẶP XỬ LÝ ---
RunService.RenderStepped:Connect(function()
    if IsActive and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
        local Root = Player.Character.HumanoidRootPart
        local Hum = Player.Character.Humanoid
        
        -- 1. CHẠY NHANH + CHỐNG Ì (Nâng nhẹ nhân vật lên 0.1 để thoát sàn)
        if Hum.MoveDirection.Magnitude > 0 then
            Root.CFrame = Root.CFrame + (Hum.MoveDirection * SpeedValue) + Vector3.new(0, 0.05, 0)
        end
        
        -- 2. NÉ BOT CƯỜNG ĐỘ CAO
        local bot = GetNextbot()
        if bot then
            local botPart = bot.HumanoidRootPart
            -- Tính toán vector đẩy xa khỏi Bot
            local direction = (Root.Position - botPart.Position).Unit
            -- Dịch chuyển nhân vật ra xa ngay lập tức (Teleport né)
            Root.CFrame = CFrame.new(Root.Position + (direction * 2), Root.Position + direction * 10)
        end
    end
end)

-- Bật/Tắt
MainButton.MouseButton1Click:Connect(function()
    IsActive = not IsActive
    MainButton.Text = IsActive and "AUTO: ON" or "AUTO: OFF"
    MainButton.BackgroundColor3 = IsActive and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 0, 100)
end)
