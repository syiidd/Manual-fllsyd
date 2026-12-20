local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local function getNearestATM(hrp)
    local nearest, nearestDist = nil, math.huge

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "ATM" and (obj:IsA("BasePart") or obj:IsA("Model")) then
            local dist = (obj:GetPivot().Position - hrp.Position).Magnitude
            if dist < nearestDist then
                nearest, nearestDist = obj, dist
            end
        end
    end

    return nearest
end

local function teleportToATM()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")

    local atm = getNearestATM(hrp)
    if atm then
        hrp.CFrame = atm:GetPivot() * CFrame.new(0, 0, 3)
    else
        warn("ATM tidak ditemukan")
    end
end

-- Tekan tombol T untuk teleport
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.T then
        teleportToATM()
    end
end)
