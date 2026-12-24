local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local vim = game:GetService("VirtualInputManager")

if pg:FindFirstChild("Dedo") then pg.Dedo:Destroy() end
local gui = Instance.new("ScreenGui", pg)
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Dedo", false, 999

local function boton(texto, x, y, w, h)
	local b = Instance.new("TextButton", gui)
	b.Size, b.Position = UDim2.fromOffset(w, h or 44), UDim2.fromOffset(x, y)
	b.BackgroundColor3, b.TextColor3 = Color3.fromRGB(40, 40, 52), Color3.new(1, 1, 1)
	b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 14, texto
	Instance.new("UICorner", b)
	return b
end

-- Mira: arrástrala encima del punto
local mira = boton("+", 300, 150, 30, 30)
mira.BackgroundTransparency, mira.TextSize = 0.5, 28
local drag, inicio, pos
mira.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		drag, inicio, pos = i, i.Position, mira.Position
	end
end)
local c1 = UIS.InputChanged:Connect(function(i)
	if i == drag then
		local d = i.Position - inicio
		mira.Position = UDim2.fromOffset(pos.X.Offset + d.X, pos.Y.Offset + d.Y)
	end
end)
local c2 = UIS.InputEnded:Connect(function(i)
	if i == drag then drag = nil end
end)

local paso, ocupado = 20, false

local function arrastrar(dx, dy)
	if ocupado then return end
	ocupado = true
	local p = mira.AbsolutePosition + mira.AbsoluteSize / 2 + GuiService:GetGuiInset()
	local cam = workspace.CurrentCamera
	local tipo = cam.CameraType
	cam.CameraType = Enum.CameraType.Scriptable
	mira.Visible = false
	task.wait()
	local ok, err = pcall(function()
		vim:SendTouchEvent(7, 0, p.X, p.Y)
		task.wait(0.1)
		for k = 1, 8 do
			vim:SendTouchEvent(7, 1, p.X + dx * k / 8, p.Y + dy * k / 8)
			task.wait(0.03)
		end
		vim:SendTouchEvent(7, 2, p.X + dx, p.Y + dy)
	end)
	task.wait(0.1)
	cam.CameraType = tipo
	mira.Position += UDim2.fromOffset(dx, dy)
	mira.Visible = true
	if not ok then warn("DEDO:", err) end
	ocupado = false
end

boton("▲", 64, 120, 50).Activated:Connect(function() arrastrar(0, -paso) end)
boton("◀", 10, 168, 50).Activated:Connect(function() arrastrar(-paso, 0) end)
boton("▶", 118, 168, 50).Activated:Connect(function() arrastrar(paso, 0) end)
boton("▼", 64, 216, 50).Activated:Connect(function() arrastrar(0, paso) end)

local bPaso = boton("20", 64, 168, 50)
bPaso.Activated:Connect(function()
	paso = paso == 20 and 60 or paso == 60 and 5 or 20
	bPaso.Text = tostring(paso)
end)

boton("Cerrar", 10, 266, 158, 30).Activated:Connect(function() gui:Destroy() end)
gui.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() end)
