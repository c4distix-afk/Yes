local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
if pg:FindFirstChild("Puntos") then pg.Puntos:Destroy() end
local gui = Instance.new("ScreenGui", pg)
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Puntos", false, 999

local function boton(texto, x, y, w)
	local b = Instance.new("TextButton", gui)
	b.Size, b.Position = UDim2.fromOffset(w, 38), UDim2.fromOffset(x, y)
	b.BackgroundColor3, b.TextColor3 = Color3.fromRGB(40, 40, 52), Color3.new(1, 1, 1)
	b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 13, texto
	Instance.new("UICorner", b)
	return b
end

local estado = boton("Listo", 10, 260, 174)
local pasos = {{1, 15}, {5, 45}, {20, 90}, {0.2, 5}}
local n, signo, ocupado = 1, 1, false

local function jalar(clase, parte)
	if ocupado then return end
	if not (firesignal and getconnections) then estado.Text = "Delta no lo permite" return end
	local junk = pg:FindFirstChild("MobileJunk")
	local h
	for _, o in ipairs(junk and junk:GetChildren() or {}) do
		if o.ClassName == clase and o.Adornee then h = o break end
	end
	if not h then estado.Text = "Selecciona bloque y tool" return end
	if #getconnections(h.MouseDrag) == 0 then estado.Text = "Punto sin conexión" return end
	ocupado = true
	local ok, err = pcall(function()
		firesignal(h.MouseButton1Down, parte)
		task.wait(0.05)
		if clase == "Handles" then
			firesignal(h.MouseDrag, parte, pasos[n][1] * signo)
		else
			firesignal(h.MouseDrag, parte, math.rad(pasos[n][2]) * signo, 0)
		end
		task.wait(0.05)
		firesignal(h.MouseButton1Up, parte)
	end)
	estado.Text = ok and "Hecho" or "Error, ver consola"
	if not ok then warn("PUNTOS:", err) end
	ocupado = false
end

local caras = {
	{"Derecha", "Right"}, {"Izquierda", "Left"},
	{"Arriba", "Top"}, {"Abajo", "Bottom"},
	{"Atrás", "Back"}, {"Frente", "Front"},
}
for i, c in ipairs(caras) do
	local x, y = 10 + (i - 1) % 2 * 89, 50 + math.floor((i - 1) / 2) * 42
	boton(c[1], x, y, 85).Activated:Connect(function()
		jalar("Handles", Enum.NormalId[c[2]])
	end)
end

for i, eje in ipairs({"X", "Y", "Z"}) do
	boton("Girar " .. eje, 10 + (i - 1) * 59, 176, 56).Activated:Connect(function()
		jalar("ArcHandles", Enum.Axis[eje])
	end)
end

local bPaso = boton("Paso 1 / 15°", 10, 218, 115)
bPaso.Activated:Connect(function()
	n = n % #pasos + 1
	bPaso.Text = "Paso " .. pasos[n][1] .. " / " .. pasos[n][2] .. "°"
end)

local bSigno = boton("+", 129, 218, 55)
bSigno.Activated:Connect(function()
	signo = -signo
	bSigno.Text = signo > 0 and "+" or "−"
end)
local UIS = game:GetService("UserInputService")
local panel = Instance.new("Frame")
panel.BackgroundTransparency = 1
panel.Size = UDim2.fromOffset(174, 248)
for _, b in ipairs(gui:GetChildren()) do
	b.Position -= UDim2.fromOffset(10, 50)
	b.BackgroundTransparency = 0.3
	b.Parent = panel
end
panel.Parent = gui
Instance.new("UIScale", panel).Scale = 0.75

local tab = boton("≡ Puntos", 10, 90, 80)
tab.BackgroundTransparency = 0.3
local function seguir()
	panel.Position = tab.Position + UDim2.fromOffset(0, 42)
end
seguir()

local dedo, inicio, pos, movido
tab.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		dedo, inicio, pos, movido = i, i.Position, tab.Position, false
	end
end)
local c1 = UIS.InputChanged:Connect(function(i)
	if i ~= dedo then return end
	local d = i.Position - inicio
	if d.Magnitude > 8 then movido = true end
	if movido then
		tab.Position = pos + UDim2.fromOffset(d.X, d.Y)
		seguir()
	end
end)
local c2 = UIS.InputEnded:Connect(function(i)
	if i ~= dedo then return end
	dedo = nil
	if not movido then panel.Visible = not panel.Visible end
end)
gui.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() end)
