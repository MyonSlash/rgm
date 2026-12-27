-- very basics
local model = script.Parent
local ts = game:GetService("TweenService")
local rs = game:GetService("RunService")
local util = require(game:GetService("ReplicatedStorage").Modules.Utility)

local screen = model.ControlPanel.Screen.SurfaceGui

local connection = nil

local restoreTweens = {
	ts:Create(model.Main.Loop, TweenInfo.new(0.2), {
		PlaybackSpeed = 0.75
	})
}

function update(override)
	local percent
	local activeTime = model.PrimaryPart:GetAttribute("ActiveTime")
	local damageTime = model.PrimaryPart:GetAttribute("DamageTime")
	if activeTime == nil or damageTime == nil or override == true then
		percent = 0 -- No percent to track
	else
		percent = (game.Workspace:GetServerTimeNow() - activeTime) / (damageTime - activeTime)
	end
	percent = math.clamp(percent, 0, 1)
	
	if not override then
		model.Main.Loop.PlaybackSpeed = 0.75 + (percent * 2.25)
	end
	
	screen.Content.RPM.Value.Text = util.format_int(4600 - (percent * 4600))
	screen.Content.RPM.StatBar.Progress.Size = UDim2.fromScale(1, (1 - percent) * 0.6)
	
	screen.Content.Pressure.Value.Text = util.format_int(2177 + percent * 3000)
	screen.Content.Pressure.StatBar.Progress.Size = UDim2.fromScale(1, ((2177 + percent * 3000) * 0.8)/(2177))
	
	screen.Content.Temp.Value.Text = util.format_int(350 + percent * 450).."°C"
	screen.Content.Temp.StatBar.Progress.Size = UDim2.fromScale(1, ((350 + percent * 1000) * 0.35)/(350))
	
	local highestAlarm = 0
	for i, v in ipairs({"RPM", "Pressure", "Temp"}) do
		-- Check for alarms
		local aSize = screen.Content[v].StatBar.Progress.Size.Y.Scale
		if aSize >= 0.9 or aSize <= 0.05 then
			screen.Content[v].Faults.Text = "DANGER!!!"
			screen.Content[v].Faults.TextColor3 = Color3.new(1, 0, 0)
			highestAlarm = math.max(highestAlarm, 2)
		elseif aSize >= 0.7 or aSize <= 0.1 then
			screen.Content[v].Faults.Text = "WARNING"
			screen.Content[v].Faults.TextColor3 = Color3.new(1, 0.666667, 0)
			highestAlarm = math.max(highestAlarm, 1)
		else
			screen.Content[v].Faults.Text = "ALL GOOD"
			screen.Content[v].Faults.TextColor3 = Color3.new(1, 1, 1)
		end
		screen.Content[v].Value.TextColor3 = screen.Content[v].Faults.TextColor3
	end
	
	screen.Parent.Danger.Playing = (highestAlarm >= 2)
	screen.Parent.Warning.Playing = (highestAlarm >= 1)
end

function onChange()
	local state = model.PrimaryPart:GetAttribute("State")
	model.Panel.Base.Smoke.Enabled = model.Enabled.Value
	model.WarnPart.Active.Playing = model.Enabled.Value
	model.WarnPart.Damaging.Playing = (state == "Damaging")
	
	if model.Enabled.Value == true then
		if connection == nil then
			-- Positive edge
			connection = rs.Heartbeat:Connect(update)
		end
		
		model.Panel.Screen.SurfaceGui.Content.Intake.Text = "0.00%/s"
		model.Panel.Screen.SurfaceGui.Content.Output.Text = "A LOT/s"
	else
		if connection ~= nil then
			connection:Disconnect()
			connection = nil
			for _, v in ipairs(restoreTweens) do
				v:Play()
			end
			update(true) -- Resets to nothing
		end
		
		model.Panel.Screen.SurfaceGui.Content.Intake.Text = "0.05%/s"
		model.Panel.Screen.SurfaceGui.Content.Output.Text = "0.05%/s"
	end
	
	model.Debounce.Value = false -- Ready to change
end

model.Enabled.Changed:Connect(onChange)
model.PrimaryPart:GetAttributeChangedSignal("State"):Connect(onChange)

onChange()

function kaboom()
	if model.Failed.Value ~= true then
		return
	end

	-- Faileffects
	model.WarnPart.kaboom:Play()
	for _, part in ipairs(model.WarnPart:GetDescendants()) do
		if part:IsA("ParticleEmitter") then
			part:Emit(part:GetAttribute("EmitCount") or 1)
		end
	end
end

model.Failed:GetPropertyChangedSignal("Value"):Connect(kaboom)