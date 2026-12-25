local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
if pg:FindFirstChild("Puntos") then pg.Puntos:Destroy() end
local gui = Instance.new("ScreenGui", pg)
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Puntos", false, 999

local function boton(padre, texto, x, y, w)
	local b = Instance.new("TextButton", padre)
	b.Size, b.Position = UDim2.fromOffset(w, 38), UDim2.fromOffset(x, y)
	b.BackgroundColor3, b.TextColor3 = Color3.fromRGB(40, 40, 52), Color3.new(1, 1, 1)
	b.BackgroundTransparency = 0.3
	b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 13, texto
	Instance.new("UICorner", b)
	return b
end

local function marco()
	local f = Instance.new("Frame", gui)
	f.BackgroundTransparency, f.Size = 1, UDim2.fromOffset(174, 220)
	Instance.new("UIScale", f).Scale = 0.75
	return f
end
local mover, girar, comun = marco(), marco(), marco()

local pasos = {{1, 15}, {5, 45}, {20, 90}, {0.2, 5}}
local n, signo, ocupado = 1, 1, false

local function buscar(clase)
	local junk = pg:FindFirstChild("MobileJunk")
	for _, o in ipairs(junk and junk:GetChildren() or {}) do
		if o.ClassName == clase and o.Adornee and o.Visible then return o end
	end
end

local function jalar(h, parte, ...)
	if ocupado or not (firesignal and getconnections) then return end
	if #getconnections(h.MouseDrag) == 0 then return end
	ocupado = true
	local args = {...}
	local ok, err = pcall(function()
		firesignal(h.MouseButton1Down, parte)
		task.wait(0.05)
		firesignal(h.MouseDrag, parte, table.unpack(args))
		task.wait(0.05)
		firesignal(h.MouseButton1Up, parte)
	end)
	if not ok then warn("PUNTOS:", err) end
	ocupado = false
end

-- Elige la cara del bloque que apunta hacia donde tú ves
local function direccion(cual)
	local h = buscar("Handles")
	if not h then return end
	local cf = workspace.CurrentCamera.CFrame
	local der = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
	local lejos = Vector3.yAxis:Cross(der)
	local meta = ({der = der, izq = -der, lejos = lejos, cerca = -lejos,
		sube = Vector3.yAxis, baja = -Vector3.yAxis})[cual]
	local base = h.Adornee:IsA("Model") and h.Adornee:GetPivot() or h.Adornee.CFrame
	local mejor, punto = nil, -2
	for _, cara in ipairs(Enum.NormalId:GetEnumItems()) do
		local p = base:VectorToWorldSpace(Vector3.FromNormalId(cara)):Dot(meta)
		if p > punto then mejor, punto = cara, p end
	end
	jalar(h, mejor, pasos[n][1] * signo)
end

-- Mantener presionado para repetir
local dedoActivo
local function repetir(b, accion)
	b.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch then return end
		dedoActivo = i
		task.spawn(function()
			accion()
			task.wait(0.4)
			while dedoActivo == i and i.UserInputState ~= Enum.UserInputState.End and gui.Parent do
				accion()
				task.wait(0.15)
			end
		end)
	end)
end

for _, d in ipairs({
	{"▲", "lejos", 59, 0}, {"◀", "izq", 0, 42}, {"▶", "der", 118, 42},
	{"▼", "cerca", 59, 84}, {"Subir", "sube", 0, 0}, {"Bajar", "baja", 0, 84},
}) do
	repetir(boton(mover, d[1], d[3], d[4], 56), function() direccion(d[2]) end)
end

for i, eje in ipairs({"X", "Y", "Z"}) do
	repetir(boton(girar, "Girar " .. eje, (i - 1) * 59, 42, 56), function()
		local h = buscar("ArcHandles")
		if h then jalar(h, Enum.Axis[eje], math.rad(pasos[n][2]) * signo, 0) end
	end)
end

local bPaso = boton(comun, "Paso 1 / 15°", 0, 126, 115)
bPaso.Activated:Connect(function()
	n = n % #pasos + 1
	bPaso.Text = "Paso " .. pasos[n][1] .. " / " .. pasos[n][2] .. "°"
end)
local bSigno = boton(comun, "+", 119, 126, 55)
bSigno.Activated:Connect(function()
	signo = -signo
	bSigno.Text = signo > 0 and "+" or "−"
end)

local tab = boton(gui, "≡ Puntos", 10, 90, 80)
local abierto = true
local function seguir()
	for _, f in ipairs({mover, girar, comun}) do
		f.Position = tab.Position + UDim2.fromOffset(0, 42)
	end
end
seguir()

-- Muestra solo lo que sirve para la herramienta actual
local c1 = RunService.Heartbeat:Connect(function()
	local m, g = buscar("Handles") ~= nil, buscar("ArcHandles") ~= nil
	mover.Visible = abierto and m
	girar.Visible = abierto and g
	comun.Visible = abierto and (m or g)
end)

local dedo, inicio, pos, movido
tab.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		dedo, inicio, pos, movido = i, i.Position, tab.Position, false
	end
end)
local c2 = UIS.InputChanged:Connect(function(i)
	if i ~= dedo then return end
	local d = i.Position - inicio
	if d.Magnitude > 8 then movido = true end
	if movido then
		tab.Position = pos + UDim2.fromOffset(d.X, d.Y)
		seguir()
	end
end)
local c3 = UIS.InputEnded:Connect(function(i)
	if i == dedoActivo then dedoActivo = nil end
	if i ~= dedo then return end
	dedo = nil
	if not movido then abierto = not abierto end
end)
gui.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() c3:Disconnect() end)
