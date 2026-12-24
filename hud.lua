-- HUD táctil para el Build Mode de TSB
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local plr = Players.LocalPlayer
local pg = plr:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("BuildHUD")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "BuildHUD", false, 999
gui.Parent = pg

local panel = Instance.new("Frame", gui)
panel.Size = UDim2.fromOffset(196, 312)
panel.Position = UDim2.new(0, 10, 0.5, -156)
panel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
panel.Active = true
Instance.new("UICorner", panel)

local function boton(texto, x, y, w, parent)
	local b = Instance.new("TextButton", parent or panel)
	b.Size = UDim2.fromOffset(w, 34)
	b.Position = UDim2.fromOffset(x, y)
	b.BackgroundColor3 = Color3.fromRGB(48, 48, 60)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 13, texto
	Instance.new("UICorner", b)
	return b
end

local titulo = boton("≡ BUILD HUD", 6, 6, 144)
local mini = boton("—", 156, 6, 34)
local estado = Instance.new("TextLabel", panel)
estado.Size = UDim2.fromOffset(184, 30)
estado.Position = UDim2.fromOffset(6, 276)
estado.BackgroundTransparency = 1
estado.TextColor3 = Color3.fromRGB(180, 220, 255)
estado.TextSize, estado.TextWrapped = 11, true
estado.Text = "Primero toca Asignar"

-- Arrastrar panel
local drag, inicio, pos
titulo.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		drag, inicio, pos = i, i.Position, panel.Position
	end
end)
local c1 = UIS.InputChanged:Connect(function(i)
	if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - inicio
		panel.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
	end
end)
local c2 = UIS.InputEnded:Connect(function(i)
	if i == drag or i.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end
end)

-- Activar un botón del juego
local function pulsar(b)
	for _, nombre in ipairs({"Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up"}) do
		local senal = b[nombre]
		if getconnections and firesignal and #getconnections(senal) > 0 then
			firesignal(senal)
			return true
		end
	end
	return false
end

-- Herramientas: se "aprenden" tocando el botón real del juego
local nombres = {"Move", "Resize", "Rotate", "Delete", "Place", "Configure"}
local guardados, botones, escuchas = {}, {}, {}
local asignando = false

local function limpiar()
	for _, c in ipairs(escuchas) do c:Disconnect() end
	escuchas = {}
end

for n, nombre in ipairs(nombres) do
	local col, fila = (n - 1) % 2, math.floor((n - 1) / 2)
	local b = boton(nombre, 6 + col * 94, 46 + fila * 38, 90)
	botones[nombre] = b
	b.Activated:Connect(function()
		if asignando then
			limpiar()
			estado.Text = "Ahora toca el botón " .. nombre .. " del juego"
			for _, o in ipairs(pg:GetDescendants()) do
				if o:IsA("GuiButton") and not o:IsDescendantOf(gui) then
					table.insert(escuchas, o.Activated:Connect(function()
						guardados[nombre] = o
						b.BackgroundColor3 = Color3.fromRGB(40, 120, 70)
						estado.Text = nombre .. " guardado"
						limpiar()
					end))
				end
			end
		else
			local o = guardados[nombre]
			if not (o and o.Parent) then
				estado.Text = nombre .. ": asígnalo (otra vez)"
			elseif pulsar(o) then
				estado.Text = "Usando " .. nombre
			else
				estado.Text = "Delta no pudo pulsar ese botón"
			end
		end
	end)
end

local asignar = boton("Asignar: NO", 6, 160, 184)
asignar.Activated:Connect(function()
	asignando = not asignando
	limpiar()
	asignar.Text = asignando and "Asignar: SÍ" or "Asignar: NO"
	estado.Text = asignando and "Toca una herramienta del HUD" or "Listo"
end)

-- Bloqueo de cámara y joystick
local camBtn = boton("Cámara: libre", 6, 198, 90)
local joyBtn = boton("Joystick: ON", 100, 198, 90)
local camFija, joyOff = false, false

camBtn.Activated:Connect(function()
	camFija = not camFija
	workspace.CurrentCamera.CameraType = camFija and Enum.CameraType.Scriptable or Enum.CameraType.Custom
	camBtn.Text = camFija and "Cámara: fija" or "Cámara: libre"
end)

joyBtn.Activated:Connect(function()
	local ok, controles = pcall(function()
		return require(plr.PlayerScripts.PlayerModule):GetControls()
	end)
	if not ok then estado.Text = "No pude acceder al joystick" return end
	joyOff = not joyOff
	if joyOff then controles:Disable() else controles:Enable() end
	joyBtn.Text = joyOff and "Joystick: OFF" or "Joystick: ON"
end)

-- Mover la cámara con precisión mientras está fija (mantén presionado)
local mov = Vector3.zero
local giro = 0
local function mantener(texto, x, y, v, g)
	local b = boton(texto, x, y, 43)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			mov, giro = v, g
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then mov, giro = Vector3.zero, 0 end
			end)
		end
	end)
end
mantener("⟲", 6, 236, Vector3.zero, 1)
mantener("▲", 53, 236, Vector3.new(0, 0, -1), 0)
mantener("▼", 100, 236, Vector3.new(0, 0, 1), 0)
mantener("⟳", 147, 236, Vector3.zero, -1)

local c3 = RunService.RenderStepped:Connect(function(dt)
	if not camFija then return end
	local cam = workspace.CurrentCamera
	local cf = cam.CFrame * CFrame.new(mov * 30 * dt)
	cam.CFrame = CFrame.new(cf.Position) * CFrame.Angles(0, giro * 1.5 * dt, 0) * cf.Rotation
end)

mini.Activated:Connect(function()
	local abierto = panel.Size.Y.Offset > 50
	panel.Size = UDim2.fromOffset(196, abierto and 46 or 312)
	panel.ClipsDescendants = abierto
	mini.Text = abierto and "+" or "—"
end)

gui.Destroying:Connect(function()
	c1:Disconnect() c2:Disconnect() c3:Disconnect()
	limpiar()
	if camFija then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
end)
local todo = boton("CONGELAR", 0, 0, 120, gui)
todo.Position = UDim2.new(0.5, -60, 0, 60)
todo.Activated:Connect(function()
	camFija = not camFija
	joyOff = camFija
	workspace.CurrentCamera.CameraType = camFija and Enum.CameraType.Scriptable or Enum.CameraType.Custom
	pcall(function()
		local c = require(plr.PlayerScripts.PlayerModule):GetControls()
		if joyOff then c:Disable() else c:Enable() end
	end)
	todo.Text = camFija and "SOLTAR" or "CONGELAR"
	todo.BackgroundColor3 = camFija and Color3.fromRGB(170, 50, 50) or Color3.fromRGB(48, 48, 60)
end)
