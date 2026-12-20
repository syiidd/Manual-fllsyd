--[[
	Coord Display (LocalScript)
	- Menampilkan koordinat karakter secara live di layar.
	- Tekan P untuk mencetak posisi ke Developer Console (F9) dalam format Vector3.new(x, y, z)
	  yang siap di-copy ke script.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local PRINT_KEY = Enum.KeyCode.P

--// UI
local gui = Instance.new("ScreenGui")
gui.Name = "CoordDisplay"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- TextBox (tidak bisa diedit) supaya teksnya bisa di-select dan di-copy
local box = Instance.new("TextBox")
box.Size = UDim2.fromOffset(260, 32)
box.Position = UDim2.new(0, 10, 1, -42)
box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
box.BackgroundTransparency = 0.3
box.TextColor3 = Color3.new(1, 1, 1)
box.Font = Enum.Font.Code
box.TextSize = 16
box.TextEditable = false
box.ClearTextOnFocus = false
box.Text = "X, Y, Z"
box.Parent = gui

Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

--// Helper
local function getPosition()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	return hrp and hrp.Position or nil
end

--// Update tiap frame
RunService.RenderStepped:Connect(function()
	local p = getPosition()
	if p then
		box.Text = ("%.1f, %.1f, %.1f"):format(p.X, p.Y, p.Z)
	end
end)

--// Cetak ke console
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == PRINT_KEY then
		local p = getPosition()
		if p then
			print(("Vector3.new(%.2f, %.2f, %.2f)"):format(p.X, p.Y, p.Z))
		end
	end
end)
