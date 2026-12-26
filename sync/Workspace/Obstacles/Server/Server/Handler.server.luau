-- very basics
local model = script.Parent
local laptop = model.Laptop.PrimaryPart
local screen = model.Laptop.Screen.BallOS
local ts = game:GetService("TweenService")

function onChange()
	local state = model.PrimaryPart:GetAttribute("State")
	screen.KernelPanic.Visible = (state == "Active")
	
	laptop.Loop.Playing = (state == "Active")
	
	model.Debounce.Value = false -- Ready to change
end

model.Enabled.Changed:Connect(onChange)
model.PrimaryPart:GetAttributeChangedSignal("State"):Connect(onChange)

onChange()

function onFail()
	if model.Failed.Value == true then
		laptop.Kaboom:Play()
	end
end

model.Failed:GetPropertyChangedSignal("Value"):Connect(onFail)