--[[ ========== ACASOXY00 — DESTRUIDOR DO BROOKHAVEN ==========
	 GLOBAL = todo mundo vê/ouve (pendurado no personagem)
	 LOCAL  = só você (skybox real, mapa, luz)
	 Precisa de espada equipada pro kill de verdade.
=========================================================== ]]

local CONFIG = {
	USER_ID  = 2882929746,
	USUARIO  = "acasoxy00",
	DECAL_ID = "",
	SONS_EXTRA = {},  -- coloque IDs de som assustador aqui, se quiser
}

local Players, RS = game:GetService("Players"), game:GetService("ReplicatedStorage")
local UIS, Lighting, RunService = game:GetService("UserInputService"), game:GetService("Lighting"), game:GetService("RunService")
local plr = Players.LocalPlayer
local mouse = plr:GetMouse()

local IMG = (CONFIG.DECAL_ID ~= "" and ("rbxassetid://" .. CONFIG.DECAL_ID))
	or ("rbxthumb://type=Avatar&id=" .. CONFIG.USER_ID .. "&w=420&h=420")

local TERROR = {
	"rbxasset://sounds/uuhhh.mp3", "rbxasset://sounds/bass.wav",
	"rbxasset://sounds/impact_water.mp3", "rbxasset://sounds/snap.mp3",
	"rbxasset://sounds/action_falling.mp3",
}
for _, id in ipairs(CONFIG.SONS_EXTRA) do table.insert(TERROR, "rbxassetid://" .. id) end

local estado = { ceu = false, aura = false, som = false, terror = false, voo = false, noclip = false, rastro = false }
local conn, ceuParts = {}, {}
local fogAntigo = Lighting.FogEnd

local function novo(c, p, pai)
	local i = Instance.new(c)
	for k, v in pairs(p or {}) do i[k] = v end
	if pai then i.Parent = pai end
	return i
end
local function char() return plr.Character end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end

--------------------------------------------------------------------
-- PAINEL
--------------------------------------------------------------------
local gui = novo("ScreenGui", { ResetOnSpawn = false, DisplayOrder = 999 }, plr:WaitForChild("PlayerGui"))

local abrir = novo("TextButton", { Size = UDim2.fromOffset(60, 60), Position = UDim2.new(1, -74, 0.42, 0), BackgroundColor3 = Color3.fromRGB(175, 10, 10), BorderSizePixel = 0, Text = "", Parent = gui })
novo("UICorner", { CornerRadius = UDim.new(1, 0) }, abrir)
novo("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = IMG, ScaleType = Enum.ScaleType.Crop, Parent = abrir })

local painel = novo("Frame", { Size = UDim2.fromOffset(230, 430), Position = UDim2.new(0.04, 0, 0.06, 0), BackgroundColor3 = Color3.fromRGB(12, 12, 12), BorderSizePixel = 0, Active = true, Draggable = true, Visible = false, Parent = gui })
novo("UICorner", { CornerRadius = UDim.new(0, 10) }, painel)

local topo = novo("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Color3.fromRGB(150, 8, 8), BorderSizePixel = 0 }, painel)
novo("UICorner", { CornerRadius = UDim.new(0, 10) }, topo)
novo("ImageLabel", { Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(8, 8), Image = IMG, ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = Color3.fromRGB(45, 45, 45), Parent = topo })
novo("TextLabel", { Size = UDim2.new(1, -54, 0, 18), Position = UDim2.fromOffset(50, 9), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.new(1, 1, 1), Text = CONFIG.USUARIO, Parent = topo })
novo("TextLabel", { Size = UDim2.new(1, -54, 0, 14), Position = UDim2.fromOffset(50, 28), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 180, 180), Text = "brookhaven chaos", Parent = topo })

local scroll = novo("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -56), Position = UDim2.fromOffset(0, 56), BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 700) }, painel)
novo("UIListLayout", { Padding = UDim.new(0, 5) }, scroll)
novo("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), PaddingTop = UDim.new(0, 5) }, scroll)

local function botao(t, cor, alt)
	local b = novo("TextButton", { Size = UDim2.new(1, 0, 0, alt or 29), BackgroundColor3 = cor or Color3.fromRGB(38, 38, 38), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = t, Parent = scroll })
	novo("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	return b
end
local function secao(t, cor)
	novo("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = cor, Text = t, Parent = scroll })
end

abrir.MouseButton1Click:Connect(function() painel.Visible = not painel.Visible end)
UIS.InputBegan:Connect(function(i, p) if not p and i.KeyCode == Enum.KeyCode.RightShift then painel.Visible = not painel.Visible end end)

--------------------------------------------------------------------
-- CÉU DE ROSTO (global, via BillboardGui no personagem)
--------------------------------------------------------------------
local function ligarCeu()
	if estado.ceu then return end
	estado.ceu = true
	local function montar(c)
		local h = c:WaitForChild("HumanoidRootPart", 6)
		if not h then return end
		local bb = novo("BillboardGui", {
			Name = "acaso_ceu", Adornee = h, Size = UDim2.fromOffset(2400, 2400),
			AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 100000,
			ImageTransparency = 0, Parent = h,
		})
		novo("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = IMG, ImageTransparency = 0.35, ScaleType = Enum.ScaleType.Crop, Parent = bb })
	end
	if char() then montar(char()) end
	table.insert(conn, plr.CharacterAdded:Connect(function(c) if estado.ceu then montar(c) end end))
end
local function desligarCeu()
	estado.ceu = false
	local c = char()
	if c then for _, d in ipairs(c:GetDescendants()) do if d.Name == "acaso_ceu" then d:Destroy() end end end
end

--------------------------------------------------------------------
-- AURA + RASTRO (global)
--------------------------------------------------------------------
local function ligarAura()
	if estado.aura then return end
	estado.aura = true
	local function montar(c)
		local h = c:WaitForChild("HumanoidRootPart", 6)
		if not h then return end
		novo("ParticleEmitter", {
			Name = "acaso_p", Texture = IMG, Rate = 70, Lifetime = NumberRange.new(0.5, 1.2),
			Speed = NumberRange.new(4, 11), SpreadAngle = Vector3.new(180, 180, 0),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.9), NumberSequenceKeypoint.new(1, 0) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1) }),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-200, 200), LightEmission = 1, Parent = h,
		})
		novo("Decal", { Name = "acaso_d", Texture = IMG, Face = Enum.NormalId.Front, Parent = h })
	end
	if char() then montar(char()) end
	table.insert(conn, plr.CharacterAdded:Connect(function(c) if estado.aura then montar(c) end end))
end
local function desligarAura()
	estado.aura = false
	local c = char()
	if c then for _, d in ipairs(c:GetDescendants()) do if d.Name:match("^acaso_[pd]$") then d:Destroy() end end end
end

local function ligarRastro()
	if estado.rastro then return end
	estado.rastro = true
	local h = hrp()
	if not h then return end
	local a0 = novo("Attachment", { Name = "acaso_a0", Position = Vector3.new(0, 1, 0), Parent = h })
	local a1 = novo("Attachment", { Name = "acaso_a1", Position = Vector3.new(0, -1, 0), Parent = h })
	novo("Trail", { Name = "acaso_t", Texture = IMG, Attachment0 = a0, Attachment1 = a1, Lifetime = 1.4, LightEmission = 1, FaceCamera = true, WidthScale = NumberSequence.new(2), Parent = h })
end
local function desligarRastro()
	estado.rastro = false
	local h = hrp()
	if h then for _, d in ipairs(h:GetChildren()) do if d.Name:match("^acaso_") then d:Destroy() end end end
end

--------------------------------------------------------------------
-- SONS ASSUSTADORES (global)
--------------------------------------------------------------------
local function ligarSom()
	if estado.som then return end
	estado.som = true
	task.spawn(function()
		while estado.som do
			local h = hrp()
			if h then
				local s = novo("Sound", {
					SoundId = TERROR[math.random(#TERROR)], Volume = 2,
					PlaybackSpeed = math.random(75, 130) / 100,
					RollOffMode = Enum.RollOffMode.InverseTapered,
					RollOffMinDistance = 20000, RollOffMaxDistance = 100000, Parent = h,
				})
				s:Play()
				task.delay(8, function() if s then s:Destroy() end end)
			end
			task.wait(1.1)
		end
	end)
end
local function desligarSom()
	estado.som = false
	local c = char()
	if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Sound") and d.Name == "Sound" then d:Destroy() end end end
end

--------------------------------------------------------------------
-- AÇÕES NO SERVIDOR (kill / freeze / bring / ragdoll)
--------------------------------------------------------------------
local function remotesAcao()
	local RE = RS:FindFirstChild("RemoteEvents")
	if not RE then return {} end
	local out = {}
	local principal = RE:FindFirstChild("P1layerTriggerEvent54444")
	if principal then table.insert(out, principal) end
	for _, o in ipairs(RE:GetChildren()) do
		if o:IsA("RemoteEvent") and o ~= principal and #out < 4 then
			local n = o.Name:lower()
			if n:find("trigger") or n:find("player") then table.insert(out, o) end
		end
	end
	return out
end

local function dispararAcao(acao, extra)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= plr and p.Character then
			local h = p.Character:FindFirstChild("HumanoidRootPart")
			for _, r in ipairs(remotesAcao()) do
				for _, forma in ipairs({ { p.Character, acao }, { p, acao }, { h, acao }, { p.Character, acao, extra } }) do
					pcall(function() r:FireServer(unpack(forma)) end)
					task.wait(0.015)
				end
			end
		end
	end
end

local function matarTudo()
	if firetouchinterest then
		local handle
		local c = char()
		if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t:FindFirstChild("Handle") then handle = t.Handle end end end
		local bp = plr:FindFirstChild("Backpack")
		if not handle and bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and t:FindFirstChild("Handle") then handle = t.Handle end end end
		if handle then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= plr and p.Character then
					local h = p.Character:FindFirstChild("HumanoidRootPart")
					if h then
						pcall(function()
							handle.CFrame = h.CFrame
							firetouchinterest(handle, h, 0)
							task.wait(0.03)
							firetouchinterest(handle, h, 1)
						end)
						task.wait(0.03)
					end
				end
			end
		end
	end
	dispararAcao("Kill", 99999)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= plr and p.Character then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if h then pcall(function() h.Health = 0 end) end
		end
	end
end

--------------------------------------------------------------------
-- LOCAL: skybox real, mapa, terror
--------------------------------------------------------------------
local DIRS = { Vector3.new(0,0,-1), Vector3.new(0,0,1), Vector3.new(-1,0,0), Vector3.new(1,0,0), Vector3.new(0,1,0), Vector3.new(0,-1,0) }

local function ligarSky()
	if estado.terror then return end
	estado.terror = true
	Lighting.FogEnd = 100000
	for _, d in ipairs(DIRS) do
		local parte = novo("Part", { Size = Vector3.new(3000,3000,3000), Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false, Material = Enum.Material.Neon, Parent = workspace })
		for _, f in ipairs(Enum.NormalId:GetEnumItems()) do novo("Decal", { Texture = IMG, Face = f, Parent = parte }) end
		table.insert(ceuParts, parte)
	end
	table.insert(conn, RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		if not cam or #ceuParts < 6 then return end
		for i, p in ipairs(ceuParts) do p.CFrame = CFrame.lookAt(cam.CFrame.Position + DIRS[i] * 1600, cam.CFrame.Position, Vector3.yAxis) end
	end))
end
local function desligarSky()
	estado.terror = false
	Lighting.FogEnd = fogAntigo
	for _, p in ipairs(ceuParts) do pcall(function() p:Destroy() end) end
	ceuParts = {}
end

local function vandalizar()
	local n = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if n >= 80 then break end
		if d:IsA("BasePart") then
			pcall(function() novo("Decal", { Texture = IMG, Face = Enum.NormalId.Front, Transparency = math.random(0, 50) / 100, Parent = d }) end)
			n += 1
		end
	end
end

local function modoTerror()
	novo("ColorCorrectionEffect", { Name = "acaso_cc", Saturation = -0.4, Contrast = 0.7, TintColor = Color3.fromRGB(255, 120, 120), Parent = Lighting })
	novo("BloomEffect", { Name = "acaso_bl", Intensity = 2, Size = 50, Threshold = 0.4, Parent = Lighting })
	novo("Atmosphere", { Name = "acaso_at", Density = 0.55, Haze = 3, Color = Color3.fromRGB(120, 20, 20), Parent = Lighting })
	Lighting.Ambient = Color3.fromRGB(40, 10, 10)
	Lighting.OutdoorAmbient = Color3.fromRGB(60, 15, 15)
	Lighting.ClockTime = 0
end

local function limparLocal()
	desligarSky()
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == "Decal" or d.Name:match("^acaso_") then pcall(function() d:Destroy() end) end
	end
	for _, o in ipairs(Lighting:GetChildren()) do if o.Name:match("^acaso_") then o:Destroy() end end
	Lighting.Ambient = Color3.fromRGB(128, 128, 128)
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
end

--------------------------------------------------------------------
-- MOVIMENTO
--------------------------------------------------------------------
local function setVel(v) local h = hum(); if h then h.WalkSpeed = v end end
local function setPulo(v) local h = hum(); if h then h.JumpPower = v; h.UseJumpPower = true end end

local flyConn
local function setVoo(on)
	estado.voo = on
	local h = hrp()
	if not h then return end
	if on then
		local bv = novo("BodyVelocity", { Name = "acaso_bv", MaxForce = Vector3.new(1e5,1e5,1e5), Parent = h })
		local bg = novo("BodyGyro", { Name = "acaso_bg", MaxTorque = Vector3.new(1e5,1e5,1e5), P = 2000, Parent = h })
		flyConn = RunService.RenderStepped:Connect(function()
			local cam = workspace.CurrentCamera
			local d = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then d += cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then d -= cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then d -= cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then d += cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then d += Vector3.yAxis end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d -= Vector3.yAxis end
			bv.Velocity = d.Magnitude > 0 and d.Unit * 70 or Vector3.zero
			bg.CFrame = cam.CFrame
		end)
	else
		if flyConn then flyConn:Disconnect() end
		if h:FindFirstChild("acaso_bv") then h.acaso_bv:Destroy() end
		if h:FindFirstChild("acaso_bg") then h.acaso_bg:Destroy() end
	end
end

RunService.Stepped:Connect(function()
	if not estado.noclip then return end
	local c = char()
	if not c then return end
	for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
end)

--------------------------------------------------------------------
-- BOTÕES
--------------------------------------------------------------------
secao("TODOS VEEM", Color3.fromRGB(120, 255, 140))
botao("Céu com meu rosto", Color3.fromRGB(25, 85, 45)).MouseButton1Click:Connect(function() if estado.ceu then desligarCeu() else ligarCeu() end end)
botao("Aura + rastro", Color3.fromRGB(25, 85, 45)).MouseButton1Click:Connect(function()
	if estado.aura then desligarAura(); desligarRastro() else ligarAura(); ligarRastro() end
end)
botao("Sons assustadores", Color3.fromRGB(25, 85, 45)).MouseButton1Click:Connect(function() if estado.som then desligarSom() else ligarSom() end end)

secao("SERVIDOR", Color3.fromRGB(255, 200, 100))
botao("MATAR TODO MUNDO", Color3.fromRGB(220, 160, 0)).MouseButton1Click:Connect(matarTudo)
botao("Congelar todos").MouseButton1Click:Connect(function() dispararAcao("Freeze") end)
botao("Trazer todos").MouseButton1Click:Connect(function() dispararAcao("Bring") end)
botao("Ragdoll geral").MouseButton1Click:Connect(function() dispararAcao("Ragdoll") end)

secao("SÓ VOCÊ", Color3.fromRGB(180, 180, 255))
botao("Skybox real").MouseButton1Click:Connect(function() if estado.terror then desligarSky() else ligarSky() end end)
botao("Vandalizar mapa").MouseButton1Click:Connect(vandalizar)
botao("Modo terror (luz)").MouseButton1Click:Connect(modoTerror)
botao("Velocidade 150").MouseButton1Click:Connect(function() setVel(150) end)
botao("Pulo 250").MouseButton1Click:Connect(function() setPulo(250) end)
botao("Voar").MouseButton1Click:Connect(function() setVoo(not estado.voo) end)
botao("Noclip").MouseButton1Click:Connect(function() estado.noclip = not estado.noclip end)

secao("FIM", Color3.fromRGB(160, 160, 160))
botao("TUDO DE UMA VEZ", Color3.fromRGB(190, 20, 20)).MouseButton1Click:Connect(function()
	ligarCeu(); ligarAura(); ligarRastro(); ligarSom(); ligarSky(); vandalizar(); modoTerror()
	task.wait(0.4); matarTudo()
end)
botao("Restaurar", Color3.fromRGB(60, 60, 60)).MouseButton1Click:Connect(function()
	desligarCeu(); desligarAura(); desligarRastro(); desligarSom(); limparLocal()
	for _, c in ipairs(conn) do pcall(function() c:Disconnect() end) end
	conn = {}
end)
