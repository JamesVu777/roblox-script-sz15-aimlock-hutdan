-- 👑 JamesVu PREMIUM - ENEMY ONLY (FULL FEATURES)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

-- ⚙️ SETTINGS (CÓ THỂ THAY ĐỔI)
local HitboxSize = 15        -- Hitbox size (hút đạn)
local AimRange = 250         -- Khoảng cách aim
local AimSmooth = 0.15       -- Độ mượt aim
local AimPart = "Head"       -- Phần aim (Head/UpperTorso)
local Aiming = false

-- 📢 Notification
local function Notify(msg)
    pcall(function()
        game.StarterGui:SetCore("SendNotification", {
            Title = "👑 JamesVu PREMIUM";
            Text = msg;
            Duration = 3;
        })
    end)
end

-- 🎯 HITBOX EXPANDER + HÚT ĐẠN (ENEMY ONLY)
spawn(function()
    while true do
        pcall(function()
            for _, p in pairs(Players:GetPlayers()) do
                -- ✅ CHỈ ENEMY (team check)
                if p ~= LocalPlayer and p.Character and p.Team ~= LocalPlayer.Team then
                    local root = p.Character:FindFirstChild("HumanoidRootPart")
                    local head = p.Character:FindFirstChild("Head")
                    
                    if root then
                        -- Hitbox chính (hút đạn)
                        root.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
                        root.Transparency = 1
                        root.CanCollide = false
                    end
                    
                    if head then
                        -- Hitbox đầu (bonus)
                        head.Size = Vector3.new(HitboxSize/2, HitboxSize/2, HitboxSize/2)
                        head.Transparency = 1
                        head.CanCollide = false
                    end
                end
            end
        end)
        wait()
    end
end)

-- 🔍 AIMLOCK ENEMY ONLY (TEAM CHECK)
local function GetTarget()
    local target = nil
    local dist = AimRange
    
    pcall(function()
        for _, p in pairs(Players:GetPlayers()) do
            -- ✅ CHỈ ENEMY + CÒN SỐNG
            if p ~= LocalPlayer and p.Character and p.Team ~= LocalPlayer.Team then
                local part = p.Character:FindFirstChild(AimPart)
                local hum = p.Character:FindFirstChild("Humanoid")
                
                if part and hum and hum.Health > 0 then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    local d = (part.Position - Camera.CFrame.Position).Magnitude
                    
                    -- Ưu tiên gần + trên màn hình
                    if d < dist and onScreen then
                        dist = d
                        target = part
                    end
                end
            end
        end
    end)
    return target
end

-- ⌨️ Q TOGGLE AIMLOCK
UserInputService.InputBegan:Connect(function(key, gp)
    if gp then return end -- Ignore typing
    
    if key.KeyCode == Enum.KeyCode.Q then
        Aiming = not Aiming
        Notify(Aiming and "🎯 AIMLOCK ON" or "🎯 AIMLOCK OFF")
        print("JamesVu Aim:", Aiming and "ON" or "OFF")
    end
end)

-- 🔄 AIM LOOP (RenderStepped = siêu mượt)
RunService.RenderStepped:Connect(function()
    if Aiming then
        local target = GetTarget()
        if target then
            -- Aim mượt + prediction
            local targetPos = target.Position + (target.Velocity * 0.1)
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.lookAt(Camera.CFrame.Position, targetPos),
                AimSmooth
            )
        end
    end
end)

-- 🚀 LOAD COMPLETE
Notify("✅ JamesVu PREMIUM LOADED!\n🔥 Hitbox 15 | Aim Q | Enemy Only")
print("👑 JamesVu FULL - Hitbox 15 + Aimlock Q + Enemy Only!")
