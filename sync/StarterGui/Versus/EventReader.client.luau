-- Services
const Players = game:GetService("Players")
const rStorage = game:GetService("ReplicatedStorage")
const events = rStorage.Events
const vEvents = events.Versus
const ts = game:GetService("TweenService")

-- Modules
local util = require(rStorage.Modules.Utility)

-- Storage
local frame = script.Parent
local Sounds = frame.Sounds
local gPopupFormats = {
	Default = {Hue = 60, Sat = 200, Val = 255},
	Cancel = {Fixed = true, Hue = 180, Sat = 200, Val = 255}
}
local gChains = {
	-- [key] = {Value = x, Origin = y}
}

-- Tweens
local infoIn = TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local infoOut = TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
local infoLine = TweenInfo.new(0.25)
local infoLong = TweenInfo.new(0.5)

local tweens = {
	Intro = {
		In = {
			ts:Create(frame.Intro.TopBar, infoIn, {AnchorPoint = Vector2.new(0, 0)}),
			ts:Create(frame.Intro.BottomBar, infoIn, {AnchorPoint = Vector2.new(0, 1)}),
			ts:Create(frame.Intro.Content.TopText, infoIn, {AnchorPoint = Vector2.new(0, 0)}),
			ts:Create(frame.Intro.Content.BottomText, infoIn, {AnchorPoint = Vector2.new(1, 0)}),
		},
		Out = {
			ts:Create(frame.Intro.TopBar, infoOut, {AnchorPoint = Vector2.new(0, 1)}),
			ts:Create(frame.Intro.BottomBar, infoOut, {AnchorPoint = Vector2.new(0, 0)}),
			ts:Create(frame.Intro.Content.TopText, infoOut, {AnchorPoint = Vector2.new(1, 0)}),
			ts:Create(frame.Intro.Content.BottomText, infoOut, {AnchorPoint = Vector2.new(0, 0)}),
		}
	},
	Matchup = {
		In = {
			ts:Create(frame.Matchup.PlayerInfo, infoOut, {AnchorPoint = Vector2.new(0, 0)}),
			ts:Create(frame.Matchup.EnemyInfo, infoOut, {AnchorPoint = Vector2.new(1, 0)}),
			ts:Create(frame.Matchup.Score, infoOut, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}),
		},
		InQuick = {
			ts:Create(frame.Matchup.PlayerInfo, infoIn, {AnchorPoint = Vector2.new(0, 0)}),
			ts:Create(frame.Matchup.EnemyInfo, infoIn, {AnchorPoint = Vector2.new(1, 0)}),
			ts:Create(frame.Matchup.Score, infoIn, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}),
		},
		Out = {
			ts:Create(frame.Matchup.PlayerInfo, infoOut, {AnchorPoint = Vector2.new(1, 0)}),
			ts:Create(frame.Matchup.EnemyInfo, infoOut, {AnchorPoint = Vector2.new(0, 0)}),
			ts:Create(frame.Matchup.Score, infoOut, {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0)}),
		}
	},
	Glow = ts:Create(frame.Glow, infoLine, {BackgroundTransparency = 1}),
	Garbage = {},
	Score = {
		Player = ts:Create(frame.Matchup.Score.PlayerFlash, infoLine, {BackgroundTransparency = 1}),
		Opp = ts:Create(frame.Matchup.Score.OppFlash, infoLine, {BackgroundTransparency = 1}),
		Point = ts:Create(frame.PointPopup, infoLong, {TextTransparency = 1, TextStrokeTransparency = 1})
	},
	Results = {
		Phase1 = {
			ts:Create(frame.Results.WinLose.Content.Value, infoOut, {TextTransparency = 0, TextStrokeTransparency = 0, Size = UDim2.fromScale(1, 1)}),
			ts:Create(frame.Results.TopVig, infoLine, {BackgroundTransparency = 0.25}),
			ts:Create(frame.Results.BottomVig, infoLine, {BackgroundTransparency = 0.25}),
			ts:Create(frame.Results, infoLine, {BackgroundTransparency = 0.25}),
		},
		Phase2 = {
			ts:Create(frame.Results.WinLose.Content, infoIn, {Position = UDim2.fromScale(0.5, 0), AnchorPoint = Vector2.new(0.5, 0)}),
			ts:Create(frame.Results.Content, infoIn, {Position = UDim2.fromScale(0.5, 0.5)}),
		},
		Out = {
			ts:Create(frame.Results.WinLose.Content, infoIn, {Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5)}),
			ts:Create(frame.Results.WinLose.Content.Value, infoIn, {TextTransparency = 1, TextStrokeTransparency = 1, Size = UDim2.fromScale(2, 2)}),
			ts:Create(frame.Results.Content, infoIn, {Position = UDim2.fromScale(1.5, 0.5)}),
			ts:Create(frame.Results.TopVig, infoLine, {BackgroundTransparency = 1}),
			ts:Create(frame.Results.BottomVig, infoLine, {BackgroundTransparency = 1}),
			ts:Create(frame.Results, infoLine, {BackgroundTransparency = 1}),
		}
	},
}
for key, _ in pairs(gPopupFormats) do
	tweens.Garbage[key] = {
		In = {
			ts:Create(frame.GPopups[key], infoIn, {Rotation = 10}),
			ts:Create(frame.GPopups[key].Value, infoLong, {TextTransparency = 0}),
			ts:Create(frame.GPopups[key].Value.UIStroke, infoLong, {Transparency = 0})
		},
		Out = {
			ts:Create(frame.GPopups[key].Value, infoLong, {TextTransparency = 1}),
			ts:Create(frame.GPopups[key].Value.UIStroke, infoLong, {Transparency = 1})
		}
	}
end
function playGroup(group)
	if typeof(group) == "Instance" then
		group = group:GetChildren()
	end
	if type(group) ~= "table" then
		group = {group}
	end
	for i, v in pairs(group) do
		v:Play()
	end
end
function resetTweens(group, pause)
	group = group or tweens
	for i, v in pairs(group) do
		if typeof(v) == "table" then
			resetTweens(v, pause)
		else
			if pause then
				v:Pause()
			else
				v:Cancel()
			end
		end
	end
end

-- Storages
local plr = Players.LocalPlayer
local gui = script.Parent

local battleInfo = {}

-- random helper
function onCancelUpdate()
	frame.GPopups.Cancel.Position = UDim2.new(
		0.5, 0, 1,
		(-500 * frame.GPopups.Cancel.UIScale.Scale) - 20
	)
end
frame.GPopups.Cancel.UIScale.Changed:Connect(onCancelUpdate)
onCancelUpdate()

-- Functionality
function onStart(opponent, startTime)
	startTime += 5
	-- Autopopulate for future ref
	if type(battleInfo.Opponent) ~= "table" then
		battleInfo.Opponent = {}
	end
	if type(battleInfo.Opponent.Name) ~= "string" then
		battleInfo.Opponent.Instance = opponent
		battleInfo.Opponent.Name = opponent.DisplayName
		battleInfo.Opponent.Username = opponent.Name
	end
	
	resetTweens()
	endResults()
	plr.PlayerGui.TitleScreen.TitleManager.End:Fire()
	
	frame.Intro.Visible = false
	frame.Matchup.Visible = false
	frame.Intro.Particles.Lines:Clear()
	
	frame.Intro.TopBar.AnchorPoint = Vector2.new(0, 0)
	frame.Intro.BottomBar.AnchorPoint = Vector2.new(0, 1)
	frame.Intro.Content.TopText.AnchorPoint = Vector2.new(1, 0)
	frame.Intro.Content.BottomText.AnchorPoint = Vector2.new(0, 0)
	frame.Matchup.PlayerInfo.AnchorPoint = Vector2.new(1, 0)
	frame.Matchup.EnemyInfo.AnchorPoint = Vector2.new(0, 0)
	frame.Matchup.Frame.Visible = false
	frame.Matchup.Score.Visible = false
	
	-- Start actually playing stuff
	frame.Intro.Visible = true
	frame.Sounds.Challenge:Play()
	frame.Intro.Particles.Lines.Enabled = true
	playGroup(tweens.Intro.In)
	task.wait(60/140 * 3 - 0.3)
	
	-- Add info
	frame.Intro.Particles.Lines.Enabled = false
	for key, v in pairs({PlayerInfo = plr, EnemyInfo = opponent}) do
		local infoFrame = frame.Matchup[key]
		infoFrame.Content.Value.Text = v.DisplayName
		-- Add in a camera
		if infoFrame.ViewportFrame.CurrentCamera == nil then
			local cam = Instance.new("Camera")
			cam.CFrame = CFrame.new(
				vector.create(3, 4, 0.5 * (key == "EnemyInfo" and 1 or -1)),
				vector.create(0, 4, 0.5 * (key == "EnemyInfo" and 1 or -1))
			)
			cam.Parent = infoFrame.ViewportFrame
			infoFrame.ViewportFrame.CurrentCamera = cam
		end
		-- Add in the player model
		if infoFrame.ViewportFrame.WorldModel:FindFirstChild("Rig") then
			infoFrame.ViewportFrame.WorldModel.Rig:Destroy()
		end
		local rig = rStorage.PlayerRefs:FindFirstChild(v.Name)
		if rig then
			rig = rig:Clone()
			rig.Name = "Rig"
			rig:PivotTo(CFrame.new(0, 2.5, 0))
			if key == "EnemyInfo" then
				rig:PivotTo(rig:GetPivot() * CFrame.Angles(0, math.pi, 0))
			end
			rig.Parent = infoFrame.ViewportFrame.WorldModel
		end
	end
	playGroup(tweens.Intro.Out)
	frame.Matchup.Visible = true
	frame.Matchup.Frame.Visible = true
	playGroup(tweens.Matchup.In)
	task.wait(0.3)
	frame.Intro.Visible = false
	frame.Glow.BackgroundTransparency = 0
	tweens.Glow:Play()
	repeat
		task.wait()
	until game.Workspace:GetServerTimeNow() >= startTime
	frame.Matchup.Frame.Visible = false
	playGroup(tweens.Matchup.Out)
	task.wait(0.3)
	frame.Matchup.Visible = false
end
function onPoint(recipient, newScore, endTime)
	if battleInfo == nil or newScore[recipient] > battleInfo.FirstTo then
		return
	end
	frame.Matchup.Visible = false
	frame.Matchup.Frame.Visible = false
	frame.Matchup.Score.Visible = true
	frame.PointPopup.Text = "POINT!"
	frame.PointPopup.Visible = true
	frame.PointPopup.TextTransparency = 0
	frame.PointPopup.TextStrokeTransparency = 0
	
	local oldScore = {}
	local opponent = plr.Name -- dumb fallback
	for pName, val in pairs(newScore) do -- What was the state BEFORE the point scored
		if pName == recipient then
			oldScore[pName] = val - 1
		else
			oldScore[pName] = val
		end
		if pName ~= plr.Name then
			opponent = pName
		end
	end
	
	frame.Sounds.PointScoredCheer:Play()
	frame.Sounds.PointScoredSound:Play()
	task.wait(0.5)
	tweens.Score.Point:Play()
	task.wait(2)
	frame.PointPopup.Visible = false
	
	local key = (recipient == plr.Name and "Player") or "Opp"
	frame.Matchup.Score.Player.Text = oldScore[plr.Name]
	frame.Matchup.Score.Opp.Text = oldScore[opponent]
	frame.Matchup.Score.FirstTo.Text = "FIRST TO "..tostring(battleInfo.FirstTo)
	
	frame.Matchup.Visible = true
	frame.Sounds.Sweep:Play()
	playGroup(tweens.Matchup.In)
	task.wait(1)
	plr.PlayerGui.Music.GlobalSounds.Confirm:Play()
	frame.Sounds.PointReveal:Play()
	if battleInfo.FirstTo - newScore[recipient] == 1 then
		frame.Sounds.MatchPoint:Play()
	end
	frame.Matchup.Score[key].Text = newScore[recipient]
	frame.Matchup.Score[key.."Flash"].BackgroundTransparency = 0
	tweens.Score[key]:Play()
	
	repeat
		task.wait()
	until endTime - game.Workspace:GetServerTimeNow() <= 0
	playGroup(tweens.Matchup.Out)
	task.wait(0.3)
	frame.Matchup.Visible = false
end
function onEnd(res)
	battleInfo = {} -- Clear all data because we have a full result here to ref
	plr.PlayerGui.Main.GamemodeUpdater.TweenOut:Fire()
	
	frame.Results.Visible = false
	playGroup(tweens.Results.Out)
	
	frame.PointPopup.Visible = true
	frame.PointPopup.TextTransparency = 0
	frame.PointPopup.TextStrokeTransparency = 0
	frame.PointPopup.Text = "FINISH!"
	frame.Sounds.End:Play()
	task.wait(1)
	tweens.Score.Point:Play()
	task.wait(2)
	frame.PointPopup.Visible = false
	
	-- Populate results
	plr.PlayerGui:WaitForChild("Death").DeathManager.Fadeout:Fire()
	plr.PlayerGui.TitleScreen.TitleManager.Start:Fire("Versus")
	local opponent = plr.Name
	for name, val in pairs(res.Score) do
		if name ~= plr.Name then
			opponent = Players:FindFirstChild(name)
			if opponent == nil then
				opponent = name
			end
			break
		end
	end
	
	if res.Winner == plr then
		frame.Results.WinLose.Content.Value.Text = "WINNER"
	elseif res.Winner == opponent then
		frame.Results.WinLose.Content.Value.Text = "MONDAYED"
	else
		frame.Results.WinLose.Content.Value.Text = "DRAW"
	end
	for key, inst in pairs({Player = plr, Opp = opponent}) do
		local directFrame = frame.Results.Content[key]
		local name = typeof(inst) == "Instance" and inst.Name or inst
		directFrame.Points.Text = tostring(res.Score[name])
		directFrame.Value.Text = typeof(inst) == "Instance" and inst.DisplayName or inst
	end
	
	frame.Results.Visible = true
	playGroup(tweens.Results.Phase1)
	task.wait(0.3)
	task.spawn(function()
		local clone = frame.Results.WinLose.Content.Value:Clone()
		clone.TextStrokeTransparency = 1
		clone.TextTransparency = 0
		clone.ZIndex = 0
		clone.Size = UDim2.fromScale(1, 1)
		clone.Parent = frame.Results.WinLose.Content
		local tw = ts:Create(clone, infoIn, {Size = UDim2.fromScale(3, 3), TextTransparency = 1})
		tw:Play()
		tw.Completed:Wait()
		clone:Destroy()
		tw:Destroy()
	end)
	task.wait(1)
	playGroup(tweens.Results.Phase2)
end
function endResults()
	playGroup(tweens.Results.Out)
	task.wait(0.5)
	frame.Results.Visible = false
end

vEvents.Started.OnClientEvent:Connect(onStart)
vEvents.PointScored.OnClientEvent:Connect(onPoint)
vEvents.Finished.OnClientEvent:Connect(onEnd)

frame.Results.Content.Back.Activated:Connect(function()
	endResults()
end)
frame.Results.Content.Rematch.Activated:Connect(function()
	vEvents.DuelRequest:FireServer()
end)

-- Receiver (for individual stuff)
function preservedUpdate(newInfo, parent)
	-- Put ONLY changes in newInfo into parent
	for i, v in pairs(newInfo) do
		local trueKey = tonumber(i) or i
		if type(v) == "table" then
			parent[trueKey] = parent[trueKey] or {}
			preservedUpdate(v, parent[trueKey])
		else
			parent[trueKey] = v
		end
	end
	-- Because luau does pointers, it's edited in plce
end

function onUpdate(info)
	if battleInfo and battleInfo.ID == info.ID then
		return -- battleinfo only stores stuff like the players and firstto
	end
	
	preservedUpdate(info, battleInfo)
end
events.Gamemodes.ReliableUpdateData.OnClientEvent:Connect(onUpdate)

-- Garbage popup updater
function onPopup(val, origin, gType)
	if type(val) ~= "number" then return end
	if math.abs(val) < 0.01 then return end
	if gPopupFormats[gType] == nil then
		gType = (val < 0 and "Cancel") or "Default"
	end
	local oTime = os.clock()
	if gChains[gType] == nil then
		gChains[gType] = {
			Value = 0,
			Origin = oTime
		}
	end
	
	-- Set the new values for the popup
	if oTime - gChains[gType].Origin > 1.5 then
		gChains[gType].Value = 0
	end
	gChains[gType].Value += val
	gChains[gType].Origin = oTime
	resetTweens(tweens.Garbage[gType].Out)
	
	local gPopup = frame.GPopups[gType]
	gPopup.Visible = true
	local rawVal = util.format_int(gChains[gType].Value, 2)
	gPopup.Rotation = -20
	local scaleFac = math.clamp(math.abs(val/15) * 0.5 + 0.5, 0.5, 1)
	gPopup.Value.Size = UDim2.fromScale(
		scaleFac,
		scaleFac
	)
	gPopup.Value.Text = string.format(
		"%*<font size='40'>%*</font>",
		string.sub(rawVal, 1, -4),
		string.sub(rawVal, -3)
	)
	gPopup.Value.TextColor3 = Color3.fromHSV(
		gPopupFormats[gType].Hue/255,
		gPopupFormats[gType].Sat * scaleFac/255,
		gPopupFormats[gType].Val/255
	)
	
	-- If necessary, reposition group
	if gPopupFormats[gType].Fixed ~= true and typeof(origin) == "Vector3" then
		local viewportPos = game.Workspace.CurrentCamera:WorldToViewportPoint(origin)
		local viewportSize = game.Workspace.CurrentCamera.ViewportSize
		viewportPos -= vector.create(
			viewportSize.X / 2,
			viewportSize.Y / 2,
			0
		)
		if viewportPos.Z < 0 then
			viewportPos *= -1
		end
		viewportPos *= vector.create(1, 1, 0)
		
		-- Max out at 0.75 of the viewport Y size
		local targetMag = math.min(viewportPos.Magnitude, 0.375 * viewportSize.Y)
		if targetMag ~= 0 then -- Prevting a div/0
			viewportPos *= (targetMag/viewportPos.Magnitude)
		end
		
		-- Add back to convert to absolute sizing
		viewportPos += vector.create(
			viewportSize.X / 2,
			viewportSize.Y / 2,
			0
		)
		gPopup.Position = UDim2.fromOffset(viewportPos.X, viewportPos.Y)
	end
	
	playGroup(tweens.Garbage[gType].In)
	task.wait(0.5)
	if oTime ~= gChains[gType].Origin then return end
	
	playGroup(tweens.Garbage[gType].Out)
	task.wait(0.5)
	if oTime ~= gChains[gType].Origin then return end
	gPopup.Visible = false
end
vEvents.GarbagePopup.OnClientEvent:Connect(onPopup)