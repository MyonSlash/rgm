-- very basics
local model = script.Parent
local ts = game:GetService("TweenService")

function onChange()
	local state = model.PrimaryPart:GetAttribute("State")
	model.ClearPart.Water.Enabled = (state == "Active")
	model.OIL.Sizzle.Playing = (state == "Active")
	model.OIL.Sparks.Enabled = (state == "Active")
	
	model.Debounce.Value = false -- Ready to change
end

model.Enabled.Changed:Connect(onChange)
model.PrimaryPart:GetAttributeChangedSignal("State"):Connect(onChange)

onChange()

function onFail()
	if model.Failed.Value == true then
		model.OIL.Break2:Play()
		for _, v in ipairs(model.OIL.Attachment:GetChildren()) do
			v:Emit(v:GetAttribute("EmitCount") or 1)
		end
	end
end

model.Failed:GetPropertyChangedSignal("Value"):Connect(onFail)