--[[
	ATM Teleport - Auto Multi Area (LocalScript)

	X : ON/OFF mode auto.
	    Saat ON: teleport ke ATM terdekat di area saat ini -> tekan E (ProximityPrompt)
	    berulang sampai E-nya hilang -> pindah ke ATM berikutnya.
	    Kalau area sudah habis, otomatis pindah ke area berikutnya (urutan CONFIG.Areas),
	    dan terus berulang selama mode auto menyala.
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

	-- Titik render tiap area, dikunjungi berurutan dari Z terkecil ke terbesar, lalu kembali ke area 1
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

	AreaRadius = 2000,       -- ATM dalam radius ini dari titik area dianggap bagian area itu (stud)
	StreamTimeout = 5,       -- batas tunggu streaming map setelah pindah area (detik)
	AreaLoadTimeout = 5,     -- batas tunggu sampai ATM di area muncul (detik)

	ATMName = "ATM",
	FrontDistance = 4,       -- jarak berdiri dari depan ATM (stud)
	FrontDirection = 1,      -- ganti ke -1 kalau ternyata muncul di belakang ATM
	FaceATM = true,          -- karakter otomatis menghadap ATM

	InteractStartDelay = 0.2, -- jeda sesaat setelah sampai di ATM sebelum mulai tekan E (detik)
	InteractInterval = 0.15,  -- jeda antar tekan E (detik)
	InteractTimeout = 10,     -- batas maksimal menekan E di satu ATM, kalau lewat lanjut ATM lain (detik)
	NextATMDelay = 0.3,       -- jeda setelah E hilang sebelum pindah ke ATM berikutnya (detik)
	IdleRetryDelay = 10,      -- kalau semua area habis/cooldown, tunggu sekian detik lalu coba lagi

	PromptSearchRadius = 15,  -- kalau tombol E tidak ada di dalam model ATM, cari ProximityPrompt terdekat dalam radius ini (stud)
	Debug = true,             -- cetak info diagnosa ke console (F9) saat tombol E tidak ketemu / tidak hilang

	Notify = true,           -- tampilkan notifikasi di layar
	-- Nama attribute / BoolValue yang dianggap penanda cooldown (tidak peka huruf besar/kecil)
	CooldownNames = { "Cooldown", "OnCooldown", "IsOnCooldown", "Robbed", "Busted", "Locked" },
}

--// STATE
local atms = {}          -- daftar ATM (array)
local atmSet = {}        -- lookup cepat agar tidak ada duplikat
local prompts = {}       -- semua ProximityPrompt (tombol E) di workspace, di-cache
local promptSet = {}
local visited = {}       -- ATM yang sudah dikunjungi pada kunjungan area ini
local currentArea = 0    -- 0 = belum masuk area mana pun
local autoEnabled = false
local running = false    -- true selama loop auto berjalan
local resetPending = false
local needReenter = false -- true setelah respawn, supaya kembali ke area terakhir

local cooldownLookup = {}
for _, name in ipairs(CONFIG.CooldownNames) do
	cooldownLookup[name:lower()] = true
end

-- Fungsi bawaan executor (kalau ada). Kalau tidak ada, dipakai ProximityPrompt:InputHoldBegin/End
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

--// DETEKSI ATM (di-cache, bukan scan seluruh workspace tiap saat)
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

--// DETEKSI PROXIMITYPROMPT (tombol E), di-cache juga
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

-- Posisi dunia sebuah ProximityPrompt (dari part / attachment / model tempat dia menempel)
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

-- Cari tombol E milik ATM: di dalam model ATM dulu,
-- kalau tidak ada cari ProximityPrompt terdekat di sekitar ATM
local function findPrompt(atm)
	local inside = atm:FindFirstChildWhichIsA("ProximityPrompt", true)
	if inside then
		return inside
	end

	local atmPos = atm:GetPivot().Position
	local best, bestDist = nil, CONFIG.PromptSearchRadius
	for _, prompt in ipairs(prompts) do
		if prompt:IsDescendantOf(workspace) then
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

--// DETEKSI COOLDOWN
local function flaggedAsCooldown(inst)
	-- Attribute bernilai true
	for name, value in pairs(inst:GetAttributes()) do
		if value == true and cooldownLookup[name:lower()] then
			return true
		end
	end
	-- BoolValue bernilai true
	if inst:IsA("BoolValue") and inst.Value and cooldownLookup[inst.Name:lower()] then
		return true
	end
	-- ProximityPrompt dimatikan
	if inst:IsA("ProximityPrompt") and not inst.Enabled then
		return true
	end
	return false
end

-- prompt (opsional): tombol E yang sudah diketahui milik ATM ini, supaya tidak dicari ulang
local function isOnCooldown(atm, prompt)
	if flaggedAsCooldown(atm) then
		return true
	end
	for _, desc in ipairs(atm:GetDescendants()) do
		if flaggedAsCooldown(desc) then
			return true
		end
	end
	-- Tombol E bisa berada di luar model ATM, jadi cek juga prompt hasil pencarian
	prompt = prompt or findPrompt(atm)
	if prompt and not prompt.Enabled then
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
	-- Kalau radius dua area tumpang tindih, ATM hanya dihitung untuk area yang paling dekat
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

-- Pilih ATM terdekat di area yang belum dikunjungi dan tidak cooldown.
-- Return: atm, sisa ATM lain yang masih tersedia di area ini
local function pickATM(areaIndex, origin)
	local candidates = {}

	for _, atm in ipairs(atms) do
		if atm:IsDescendantOf(workspace)
			and inArea(atm, areaIndex)
			and not visited[atm]
			and not isOnCooldown(atm)
		then
			table.insert(candidates, {
				atm = atm,
				dist = (atm:GetPivot().Position - origin).Magnitude,
			})
		end
	end

	table.sort(candidates, function(a, b)
		return a.dist < b.dist
	end)

	if candidates[1] then
		return candidates[1].atm, #candidates - 1
	end
	return nil, 0
end

-- Pindah ke titik area, tunggu map ter-stream dan ATM muncul
local function enterArea(areaIndex)
	local char, hrp = getCharacterParts()
	if not char then
		return false
	end

	local pos = CONFIG.Areas[areaIndex]
	table.clear(visited)

	-- Anchor sementara supaya tidak jatuh menembus map yang belum ter-load
	hrp.Anchored = true
	char:PivotTo(CFrame.new(pos))
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	pcall(function()
		player:RequestStreamingAroundAsync(pos, CONFIG.StreamTimeout)
	end)

	-- Tunggu sampai ATM di area ini muncul
	local t0 = os.clock()
	while os.clock() - t0 < CONFIG.AreaLoadTimeout do
		if countATMsInArea(areaIndex) > 0 then
			break
		end
		task.wait(0.25)
	end
	task.wait(0.6) -- beri waktu ATM lain ikut ter-stream

	if hrp.Parent then
		hrp.Anchored = false
	end
	return true
end

--// TELEPORT KE DEPAN ATM
local function teleportToATM(atm)
	local char, hrp = getCharacterParts()
	if not char then
		return false
	end

	visited[atm] = true

	local atmCFrame = atm:GetPivot()
	local atmPos = atmCFrame.Position

	-- Arah depan ATM (diratakan supaya tidak miring ke atas/bawah)
	local forward = Vector3.new(atmCFrame.LookVector.X, 0, atmCFrame.LookVector.Z)
	if forward.Magnitude < 0.01 then
		forward = Vector3.new(0, 0, 1)
	end
	forward = forward.Unit * CONFIG.FrontDirection

	local front = atmPos + forward * CONFIG.FrontDistance

	-- Cari tanah di depan ATM supaya karakter berdiri, bukan melayang / tertanam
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

	-- Hapus momentum supaya tidak terpental / jatuh terlalu cepat
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	return true
end

--// TEKAN E
local function pressPrompt(prompt)
	if fireprompt then
		pcall(fireprompt, prompt)
	else
		pcall(function()
			prompt:InputHoldBegin()
			task.wait(math.max(prompt.HoldDuration, 0) + 0.05)
			prompt:InputHoldEnd()
		end)
	end
end

-- Pastikan karakter berada dalam jangkauan tombol E, kalau tidak geser mendekat ke prompt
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

-- Cetak info diagnosa ke console (F9) kalau tombol E tidak ketemu / tidak hilang
local function debugDump(atm, prompt)
	if not CONFIG.Debug then
		return
	end

	local atmPos = atm:GetPivot().Position
	print("[ATM Teleport][DEBUG] ATM:", atm:GetFullName(), "(" .. atm.ClassName .. ")")
	for _, child in ipairs(atm:GetChildren()) do
		print("   isi ATM:", child.Name, child.ClassName)
	end

	if prompt then
		print(("   prompt dipakai: %s | Enabled=%s | HoldDuration=%s | MaxActivationDistance=%s"):format(
			prompt:GetFullName(),
			tostring(prompt.Enabled),
			tostring(prompt.HoldDuration),
			tostring(prompt.MaxActivationDistance)
		))
	end

	print("   ProximityPrompt dalam radius 40 stud dari ATM:")
	local found = false
	for _, p in ipairs(prompts) do
		local pos = getPromptPosition(p)
		if pos and (pos - atmPos).Magnitude <= 40 then
			found = true
			print(("   - %s | jarak %.1f | Enabled=%s | ActionText=%q"):format(
				p:GetFullName(),
				(pos - atmPos).Magnitude,
				tostring(p.Enabled),
				p.ActionText
			))
		end
	end
	if not found then
		print("   (tidak ada)")
	end
end

-- Tekan E berulang sampai E-nya hilang (prompt dimatikan/dihapus, ATM cooldown, atau ATM hilang)
local function interactUntilGone(atm)
	local prompt = findPrompt(atm)
	if not prompt then
		notify("Tombol E tidak ditemukan di ATM ini, dilewati")
		debugDump(atm, nil)
		return
	end

	local t0 = os.clock()
	while autoEnabled and os.clock() - t0 < CONFIG.InteractTimeout do
		if not getCharacterParts() then
			return -- karakter mati
		end

		if not atm:IsDescendantOf(workspace)
			or not prompt:IsDescendantOf(workspace)
			or isOnCooldown(atm, prompt)
		then
			return -- E sudah hilang
		end

		ensureInRange(prompt)
		pressPrompt(prompt)
		task.wait(CONFIG.InteractInterval)
	end

	if autoEnabled then
		notify("E belum hilang, lanjut ke ATM berikutnya")
		debugDump(atm, prompt)
	end
end

--// LOGIKA UTAMA
-- Pindah ke ATM berikutnya (pindah area kalau perlu).
-- Return: atm kalau berhasil, atau nil + alasan ("nochar" / "habis" / "stopped")
local function goToNextATM()
	local char = getCharacterParts()
	if not char then
		return nil, "nochar"
	end

	local totalAreas = #CONFIG.Areas

	if currentArea == 0 then
		-- Mulai pertama kali: masuk area 1 dulu
		currentArea = 1
		needReenter = false
		notify(("Menuju area 1/%d..."):format(totalAreas))
		enterArea(currentArea)
	elseif needReenter then
		-- Habis respawn: kembali ke area terakhir
		needReenter = false
		notify(("Respawn, kembali ke area %d/%d..."):format(currentArea, totalAreas))
		enterArea(currentArea)
	end

	-- Coba area sekarang; kalau habis, lanjut area berikutnya (maksimal 1 putaran penuh)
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

		-- Area ini sudah habis / cooldown semua → pindah area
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
			task.wait(CONFIG.InteractStartDelay)
			interactUntilGone(atm)
			task.wait(CONFIG.NextATMDelay)
		elseif reason == "nochar" then
			task.wait(1)
		elseif reason == "habis" then
			notify(("Semua area habis / cooldown. Coba lagi %d detik lagi."):format(CONFIG.IdleRetryDelay))
			local t0 = os.clock()
			while autoEnabled and os.clock() - t0 < CONFIG.IdleRetryDelay do
				task.wait(0.25)
			end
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
	if running then
		resetPending = true -- diterapkan begitu loop berhenti
	else
		currentArea = 0
		table.clear(visited)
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
