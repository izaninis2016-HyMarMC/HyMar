--// Panel de vuelo tipo app (un solo script)
--// Ajuste de velocidad + botón para volar
--// Minimizar y abrir con RightShift

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")
local root = char:WaitForChild("HumanoidRootPart")

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local flying = false
local speed = 50
local minimized = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FlyApp"
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,250,0,150)
frame.Position = UDim2.new(0.5,-125,0.5,-75)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.Text = "Fly App"
title.BackgroundColor3 = Color3.fromRGB(20,20,20)
title.TextColor3 = Color3.new(1,1,1)
title.Parent = frame

local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0.8,0,0,35)
flyButton.Position = UDim2.new(0.1,0,0.35,0)
flyButton.Text = "Empezar a volar"
flyButton.BackgroundColor3 = Color3.fromRGB(60,60,60)
flyButton.TextColor3 = Color3.new(1,1,1)
flyButton.Parent = frame

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.8,0,0,30)
speedBox.Position = UDim2.new(0.1,0,0.7,0)
speedBox.Text = tostring(speed)
speedBox.PlaceholderText = "Velocidad"
speedBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.Parent = frame

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.new(0,30,0,30)
minimize.Position = UDim2.new(1,-30,0,0)
minimize.Text = "-"
minimize.BackgroundColor3 = Color3.fromRGB(80,80,80)
minimize.TextColor3 = Color3.new(1,1,1)
minimize.Parent = frame

-- Sistema de vuelo
local bv
local bg

local function startFly()
	if flying then return end
	flying = true

	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(9e9,9e9,9e9)
	bv.Parent = root

	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(9e9,9e9,9e9)
	bg.CFrame = root.CFrame
	bg.Parent = root

	RunService.RenderStepped:Connect(function()
		if not flying then return end

		local cam = workspace.CurrentCamera
		local dir = Vector3.new()

		if UIS:IsKeyDown(Enum.KeyCode.W) then
			dir += cam.CFrame.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.S) then
			dir -= cam.CFrame.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.A) then
			dir -= cam.CFrame.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.D) then
			dir += cam.CFrame.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then
			dir += Vector3.new(0,1,0)
		end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			dir -= Vector3.new(0,1,0)
		end

		bv.Velocity = dir * speed
		bg.CFrame = cam.CFrame
	end)
end

local function stopFly()
	flying = false
	if bv then bv:Destroy() end
	if bg then bg:Destroy() end
end

-- Botón de volar
flyButton.MouseButton1Click:Connect(function()
	if flying then
		stopFly()
		flyButton.Text = "Empezar a volar"
	else
		startFly()
		flyButton.Text = "Parar de volar"
	end
end)

-- Cambiar velocidad
speedBox.FocusLost:Connect(function()
	local num = tonumber(speedBox.Text)
	if num then
		speed = num
	end
end)

-- Minimizar
minimize.MouseButton1Click:Connect(function()
	frame.Visible = false
	minimized = true
end)

-- Abrir con RightShift
UIS.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		if minimized then
			frame.Visible = true
			minimized = false
		end
	end
end)