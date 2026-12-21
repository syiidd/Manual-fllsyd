--[[
	ATM Teleport - Hold Bust (LocalScript)

	X : ON/OFF mode auto.
	    Teleport ke ATM terdekat yang belum dikunjungi -> cek apakah ATM itu ada bust-nya
	    (tombol E aktif). Kalau ada: tahan E sampai ring penuh. Kalau tidak: langsung ke ATM lain.
	    Area habis -> pindah area berikutnya, berulang terus.
	Z : stop dan reset, mulai lagi dari area 1.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

--// KONFIGURASI
local CONFIG = {
	ToggleKey = Enum.KeyCode.X,
	ResetKey = Enum.KeyCode.Z,

	Areas = {
		Vector3.new(-2993.21, 107.36, -1581.57),  -- 1
		Vector3.new(-885.67, 140.23, -1280.91),   -- 2
		Vector3.new(-663.39, 144.43, -20.57),     -- 3
		Vector3.new(258.61, 159.93, -357.14),     -- 4
		Vector3.new(781.01, 127.67, 1086.54),     -- 5
		Vector3.new(-535.69, 164.81, 2790.52),    -- 6
		Vector3.new(-2034.40, 130.11, 2150.11),   -- 7
		Vector3.new(-2892.83, 191.52, 3538.73),   -- 8
		Vector3.new(-1589.64, 119.54, 3511.44),   -- 9
		Vector3.new(-1858.49, 165.65, 5304.39),   -- 10
		Vector3.new(-1120.98, 133.60, 11235.20),  -- 11
		Vector3.new(-2217.41, 123.50, 12089.01),  -- 12
		Vector3.new(-2542.68, 150.85, 14269.73),  -- 13
	},

	AreaRadius = 2000,
	StreamTimeout = 5,
	AreaLoadTimeout = 5,

	ATMName = "ATM",
	FrontDistance = 4,
	CloseDistance = 2,         -- jarak berdiri dari tombol E saat bust (stud); kecilkan kalau masih "TooFarFromATM"
	FrontDirection = 1,
	FaceATM = true,

	ArrivalDelay = 0.5,        -- jeda setelah teleport ke ATM sebelum cek bust (detik)
	AreaSettleDelay = 1.5,     -- jeda tambahan di ATM pertama setelah pindah area (detik)
	HoldExtra = 0.25,          -- tambahan waktu menahan E di atas HoldDuration (detik)
	MaxBustsPerATM = 1,        -- berapa kali bust per ATM sebelum pindah (E tidak hilang setelah bust, jadi perlu batas)
	FailedHoldsLimit = 3,      -- kalau hold selesai tidak terdeteksi sekian kali berturut-turut, ATM dianggap gagal
	AfterHoldCheckDelay = 0.4, -- jeda setelah lepas E sebelum cek lagi (detik)
	NextATMDelay = 0.3,
	IdleRetryDelay = 3,

	BustedRecheckDelay = 45,   -- ATM yang selesai di-bust dicek lagi setelah sekian detik
	SkippedRecheckDelay = 10,  -- ATM tanpa bust (E tidak aktif) dicek lagi setelah sekian detik
	FailedRetryDelay = 15,     -- ATM yang gagal di-bust dicoba lagi setelah sekian detik

	PromptSearchRadius = 15,
	-- Tombol E di luar model ATM hanya dipakai kalau tulisannya cocok (supaya tidak salah ambil Cargo Crate dll)
	PromptActionText = "bust", -- ActionText tombol E (tidak peka huruf besar/kecil)
	PromptObjectText = "atm",  -- atau ObjectText-nya
	IgnoreLineOfSight = true,  -- tombol E tetap bisa dipakai walau kamera tidak menghadap ATM

	Debug = true,
	Notify = true,
	CooldownNames = { "Cooldown", "OnCooldown", "IsOnCooldown", "Robbed", "Busted", "Locked" },
}

--// STATE
local atms = {}
local atmSet = {}
local prompts = {}
local promptSet = {}
local visited = {}          -- [atm] = waktu (os.clock) sampai kapan ATM dilewati
local currentArea = 0
local autoEnabled = false
local running = false
local resetPending = false
local needReenter = false
local justEnteredArea = false

local cooldownLookup = {}
for _, name in ipairs(CONFIG.CooldownNames) do
	cooldownLookup[name:lower()] = true
end

local fireprompt = (typeof(fireproximityprompt) == "function") and fireproximityprompt or nil

--// UTIL
local function notify(text)
	if not CONFIG.Notify then
		print("[ATM Teleport]", text)
		return
	end
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "ATM Teleport",
			Text = text,
			Duration = 2,
		})
	end)
end

local function isVisited(atm)
	local untilTime = visited[atm]
	if not untilTime then
		return false
	end
	if os.clock() >= untilTime then
		visited[atm] = nil
		return false
	end
	return true
end

--// DETEKSI ATM & PROMPT
local function registerATM(inst)
	if inst.Name == CONFIG.ATMName
		and (inst:IsA("BasePart") or inst:IsA("Model"))
		and not atmSet[inst]
	then
		atmSet[inst] = true
		table.insert(atms, inst)
	end
end

local function unregisterATM(inst)
	if atmSet[inst] then
		atmSet[inst] = nil
		visited[inst] = nil
		local idx = table.find(atms, inst)
		if idx then
			table.remove(atms, idx)
		end
	end
end

local function registerPrompt(inst)
	if inst:IsA("ProximityPrompt") and not promptSet[inst] then
		promptSet[inst] = true
		table.insert(prompts, inst)
	end
end

local function unregisterPrompt(inst)
	if promptSet[inst] then
		promptSet[inst] = nil
		local idx = table.find(prompts, inst)
		if idx then
			table.remove(prompts, idx)
		end
	end
end

local function onDescendantAdded(inst)
	registerATM(inst)
	registerPrompt(inst)
end

local function onDescendantRemoving(inst)
	unregisterATM(inst)
	unregisterPrompt(inst)
end

for _, obj in ipairs(workspace:GetDescendants()) do
	onDescendantAdded(obj)
end
workspace.DescendantAdded:Connect(onDescendantAdded)
workspace.DescendantRemoving:Connect(onDescendantRemoving)

local function getPromptPosition(prompt)
	local parent = prompt.Parent
	if parent then
		if parent:IsA("BasePart") then
			return parent.Position
		elseif parent:IsA("Attachment") then
			return parent.WorldPosition
		elseif parent:IsA("Model") then
			return parent:GetPivot().Position
		end
	end
	return nil
end

local function isBustPrompt(prompt)
	return prompt.ActionText:lower():find(CONFIG.PromptActionText, 1, true) ~= nil
		or prompt.ObjectText:lower():find(CONFIG.PromptObjectText, 1, true) ~= nil
end

local function findPrompt(atm)
	local inside = atm:FindFirstChildWhichIsA("ProximityPrompt", true)
	if inside then
		return inside
	end

	local atmPos = atm:GetPivot().Position
	local best, bestDist = nil, CONFIG.PromptSearchRadius
	for _, prompt in ipairs(prompts) do
		if prompt:IsDescendantOf(workspace) and isBustPrompt(prompt) then
			local pos = getPromptPosition(prompt)
			if pos then
				local d = (pos - atmPos).Magnitude
				if d <= bestDist then
					best, bestDist = prompt, d
				end
			end
		end
	end
	return best
end

player.CharacterAdded:Connect(function()
	needReenter = true
end)

--// DETEKSI BUST / COOLDOWN
local function flaggedAsCooldown(inst)
	for name, value in pairs(inst:GetAttributes()) do
		if value == true and cooldownLookup[name:lower()] then
			return true
		end
	end
	if inst:IsA("BoolValue") and inst.Value and cooldownLookup[inst.Name:lower()] then
		return true
	end
	return false
end

-- true kalau ATM ini TIDAK punya bust saat ini (cooldown / E mati / E tidak ada)
local function noBustAvailable(atm, prompt)
	if flaggedAsCooldown(atm) then
		return true
	end
	for _, desc in ipairs(atm:GetDescendants()) do
		if flaggedAsCooldown(desc) then
			return true
		end
	end
	prompt = prompt or findPrompt(atm)
	if not prompt or not prompt.Enabled then
		return true
	end
	return false
end

--// KARAKTER
local function getCharacterParts()
	local char = player.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health > 0 and hrp then
		return char, hrp
	end
	return nil
end

--// AREA
local function inArea(atm, areaIndex)
	local atmPos = atm:GetPivot().Position
	local dist = (atmPos - CONFIG.Areas[areaIndex]).Magnitude
	if dist > CONFIG.AreaRadius then
		return false
	end
	for i, other in ipairs(CONFIG.Areas) do
		if i ~= areaIndex and (atmPos - other).Magnitude < dist then
			return false
		end
	end
	return true
end

local function countATMsInArea(areaIndex)
	local n = 0
	for _, atm in ipairs(atms) do
		if atm:IsDescendantOf(workspace) and inArea(atm, areaIndex) then
			n += 1
		end
	end
	return n
end

-- Pilih ATM terdekat di area yang belum dikunjungi (bust dicek setelah sampai di ATM)
local function pickATM(areaIndex, origin)
	local best, bestDist, count = nil, math.huge, 0

	for _, atm in ipairs(atms) do
		if atm:IsDescendantOf(workspace) and inArea(atm, areaIndex) and not isVisited(atm) then
			count += 1
			local d = (atm:GetPivot().Position - origin).Magnitude
			if d < bestDist then
				best, bestDist = atm, d
			end
		end
	end

	return best, math.max(count - 1, 0)
end

local function enterArea(areaIndex)
	local char, hrp = getCharacterParts()
	if not char then
		return false
	end

	local pos = CONFIG.Areas[areaIndex]

	hrp.Anchored = true
	char:PivotTo(CFrame.new(pos))
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	pcall(function()
		player:RequestStreamingAroundAsync(pos, CONFIG.StreamTimeout)
	end)

	local t0 = os.clock()
	while os.clock() - t0 < CONFIG.AreaLoadTimeout do
		if countATMsInArea(areaIndex) > 0 then
			break
		end
		task.wait(0.25)
	end
	task.wait(0.6)

	if hrp.Parent then
		hrp.Anchored = false
	end
	justEnteredArea = true
	return true
end

--// TELEPORT KE DEPAN ATM
local function teleportToATM(atm)
	local char, hrp = getCharacterParts()
	if not char then
		return false
	end

	visited[atm] = os.clock() + CONFIG.FailedRetryDelay

	local atmCFrame = atm:GetPivot()
	local atmPos = atmCFrame.Position

	local forward = Vector3.new(atmCFrame.LookVector.X, 0, atmCFrame.LookVector.Z)
	if forward.Magnitude < 0.01 then
		forward = Vector3.new(0, 0, 1)
	end
	forward = forward.Unit * CONFIG.FrontDirection

	local front = atmPos + forward * CONFIG.FrontDistance

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, atm }

	local hum = char:FindFirstChildOfClass("Humanoid")
	local standHeight = hrp.Size.Y / 2 + (hum and hum.HipHeight or 2)

	local hit = workspace:Raycast(front + Vector3.new(0, 5, 0), Vector3.new(0, -30, 0), params)
	local target
	if hit then
		target = hit.Position + Vector3.new(0, standHeight, 0)
	else
		target = Vector3.new(front.X, atmPos.Y, front.Z)
	end

	if CONFIG.FaceATM then
		char:PivotTo(CFrame.lookAt(target, Vector3.new(atmPos.X, target.Y, atmPos.Z)))
	else
		char:PivotTo(CFrame.new(target) * char:GetPivot().Rotation)
	end

	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	return true
end

--// BERDIRI DEKAT TOMBOL E
-- Game mengecek jarak karakter ke ATM sendiri ("TooFarFromATM"), jadi berdiri rapat tepat di depan tombol E
local function standNearPrompt(atm, prompt)
	local char, hrp = getCharacterParts()
	local pos = getPromptPosition(prompt)
	if not char or not pos then
		return
	end

	local cf = atm:GetPivot()
	local forward = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	if forward.Magnitude < 0.01 then
		forward = Vector3.new(0, 0, 1)
	end
	forward = forward.Unit * CONFIG.FrontDirection

	local xz = pos + forward * CONFIG.CloseDistance

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, atm }

	local hum = char:FindFirstChildOfClass("Humanoid")
	local standHeight = hrp.Size.Y / 2 + (hum and hum.HipHeight or 2)

	local hit = workspace:Raycast(Vector3.new(xz.X, pos.Y + 5, xz.Z), Vector3.new(0, -30, 0), params)
	local y = hit and (hit.Position.Y + standHeight) or hrp.Position.Y
	local target = Vector3.new(xz.X, y, xz.Z)

	char:PivotTo(CFrame.lookAt(target, Vector3.new(pos.X, target.Y, pos.Z)))
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
end

--// HOLD E
local function ensureInRange(prompt)
	local char, hrp = getCharacterParts()
	local pos = getPromptPosition(prompt)
	if not char or not pos then
		return
	end

	local maxDist = prompt.MaxActivationDistance
	local offset = hrp.Position - pos
	if offset.Magnitude <= maxDist - 1 then
		return
	end

	local flat = Vector3.new(offset.X, 0, offset.Z)
	local dir = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, 1)
	local standPos = pos + dir * math.min(3, maxDist * 0.5)
	local feet = Vector3.new(standPos.X, hrp.Position.Y, standPos.Z)

	char:PivotTo(CFrame.lookAt(feet, Vector3.new(pos.X, feet.Y, pos.Z)))
	hrp.AssemblyLinearVelocity = Vector3.zero
end

-- Tahan E satu kali penuh (sampai ring terisi), lalu lepas.
-- Return true kalau game menandai hold selesai (event Triggered), artinya satu bust berhasil.
local function holdOnce(prompt)
	pcall(function()
		if CONFIG.IgnoreLineOfSight then
			prompt.RequiresLineOfSight = false
		end
	end)

	local triggered = false
	local conn = prompt.Triggered:Connect(function(who)
		if who == player then
			triggered = true
		end
	end)

	local hold = math.max(prompt.HoldDuration, 0)
	pcall(function()
		if hold <= 0 and fireprompt then
			fireprompt(prompt)
			task.wait(0.1)
		else
			prompt:InputHoldBegin()
			task.wait(hold + CONFIG.HoldExtra)
			prompt:InputHoldEnd()
		end
	end)

	conn:Disconnect()
	return triggered
end

local function debugDump(atm, prompt)
	if not CONFIG.Debug then
		return
	end

	local _, hrp = getCharacterParts()
	print("[ATM Teleport][DEBUG] ATM:", atm:GetFullName(), "| area:", currentArea)
	if prompt then
		print(("   prompt: %s | Enabled=%s | HoldDuration=%s | MaxActivationDistance=%s"):format(
			prompt:GetFullName(),
			tostring(prompt.Enabled),
			tostring(prompt.HoldDuration),
			tostring(prompt.MaxActivationDistance)
		))
		local pos = getPromptPosition(prompt)
		if hrp and pos then
			print(("   jarak karakter ke prompt: %.1f"):format((hrp.Position - pos).Magnitude))
		end
	else
		print("   (tombol E tidak ditemukan)")
	end
end

-- Cek bust di ATM ini. Return: "busted" / "nobust" / "failed"
local function tryBust(atm)
	local prompt = findPrompt(atm)

	if noBustAvailable(atm, prompt) then
		return "nobust"
	end

	local busts, misses = 0, 0

	while busts < CONFIG.MaxBustsPerATM do
		if not autoEnabled or not getCharacterParts() then
			break
		end

		standNearPrompt(atm, prompt)
		task.wait(0.15)
		local ok = holdOnce(prompt)
		if CONFIG.Debug then
			local _, hrp = getCharacterParts()
			local pos = getPromptPosition(prompt)
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			print(("[ATM Teleport][HOLD] area=%d | Triggered=%s | jarak_prompt=%s | jarak_atm=%s | state=%s | action=%q object=%q | Enabled=%s"):format(
				currentArea,
				tostring(ok),
				(hrp and pos) and ("%.1f"):format((hrp.Position - pos).Magnitude) or "?",
				hrp and ("%.1f"):format((hrp.Position - atm:GetPivot().Position).Magnitude) or "?",
				hum and tostring(hum:GetState()) or "?",
				prompt.ActionText,
				prompt.ObjectText,
				tostring(prompt.Enabled)
			))
		end
		if ok then
			busts += 1
			misses = 0
		else
			misses += 1
		end
		task.wait(CONFIG.AfterHoldCheckDelay)

		-- E hilang / ATM cooldown: sudah tidak ada bust lagi
		if not atm:IsDescendantOf(workspace)
			or not prompt:IsDescendantOf(workspace)
			or noBustAvailable(atm, prompt)
		then
			break
		end

		if misses >= CONFIG.FailedHoldsLimit then
			break
		end
	end

	if busts > 0 then
		return "busted"
	end

	debugDump(atm, prompt)
	return "failed"
end

--// LOGIKA UTAMA
local function goToNextATM()
	local char = getCharacterParts()
	if not char then
		return nil, "nochar"
	end

	local totalAreas = #CONFIG.Areas

	if currentArea == 0 then
		currentArea = 1
		needReenter = false
		notify(("Menuju area 1/%d..."):format(totalAreas))
		enterArea(currentArea)
	elseif needReenter then
		needReenter = false
		notify(("Respawn, kembali ke area %d/%d..."):format(currentArea, totalAreas))
		enterArea(currentArea)
	end

	for attempt = 1, totalAreas do
		if not autoEnabled then
			return nil, "stopped"
		end

		local _, hrpNow = getCharacterParts()
		if not hrpNow then
			return nil, "nochar"
		end

		local atm, remaining = pickATM(currentArea, hrpNow.Position)
		if atm then
			if teleportToATM(atm) then
				notify(("Area %d/%d • sisa %d ATM"):format(currentArea, totalAreas, remaining))
				return atm
			end
			return nil, "nochar"
		end

		if attempt == totalAreas then
			break
		end

		currentArea = currentArea % totalAreas + 1
		notify(("Area habis, pindah ke area %d/%d..."):format(currentArea, totalAreas))
		if not enterArea(currentArea) then
			return nil, "nochar"
		end
	end

	return nil, "habis"
end

local function autoLoop()
	if running then
		return
	end
	running = true

	while autoEnabled do
		local atm, reason = goToNextATM()

		if atm then
			local settle = justEnteredArea and CONFIG.AreaSettleDelay or 0
			justEnteredArea = false
			task.wait(CONFIG.ArrivalDelay + settle)

			local result = tryBust(atm)
			if result == "busted" then
				visited[atm] = os.clock() + CONFIG.BustedRecheckDelay
			elseif result == "nobust" then
				visited[atm] = os.clock() + CONFIG.SkippedRecheckDelay
			else
				visited[atm] = os.clock() + CONFIG.FailedRetryDelay
			end
			task.wait(CONFIG.NextATMDelay)
		elseif reason == "nochar" then
			task.wait(1)
		elseif reason == "habis" then
			notify(("Semua ATM sudah dicek. Cari lagi %d detik lagi."):format(CONFIG.IdleRetryDelay))
			local t0 = os.clock()
			while autoEnabled and os.clock() - t0 < CONFIG.IdleRetryDelay do
				task.wait(0.25)
			end
			currentArea = 0
		end
	end

	running = false

	if resetPending then
		resetPending = false
		currentArea = 0
		table.clear(visited)
	end
end

local function toggleAuto()
	autoEnabled = not autoEnabled
	if autoEnabled then
		notify("Auto ATM: ON")
		task.spawn(autoLoop)
	else
		notify("Auto ATM: OFF")
	end
end

local function resetProgress()
	autoEnabled = false
	table.clear(visited)
	if running then
		resetPending = true
	else
		currentArea = 0
	end
	notify("Stop & reset. Tekan X untuk mulai lagi dari area 1.")
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == CONFIG.ToggleKey then
		toggleAuto()
	elseif input.KeyCode == CONFIG.ResetKey then
		resetProgress()
	end
end)
