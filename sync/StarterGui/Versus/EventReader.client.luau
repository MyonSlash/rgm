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

-- Tweens
local infoIn = TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local infoOut = TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
local infoLine = TweenInfo.new(0.25)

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
		},
		Out = {
			ts:Create(frame.Matchup.PlayerInfo, infoOut, {AnchorPoint = Vector2.new(1, 0)}),
			ts:Create(frame.Matchup.EnemyInfo, infoOut, {AnchorPoint = Vector2.new(0, 0)}),
		}
	},
	Glow = ts:Create(frame.Glow, infoLine, {BackgroundTransparency = 1})
}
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
	playGroup(tweens.Matchup.In)
	task.wait(0.3)
	frame.Intro.Visible = false
	frame.Glow.BackgroundTransparency = 0
	tweens.Glow:Play()
	repeat
		task.wait()
	until game.Workspace:GetServerTimeNow() >= startTime
	playGroup(tweens.Matchup.Out)
	task.wait(0.3)
	frame.Matchup.Visible = false
end
function onPoint(recipient, newScore)
	
end
function onEnd(res)
	battleInfo = {} -- Clear all data because we have a full result here to ref
	
end

vEvents.Started.OnClientEvent:Connect(onStart)
vEvents.PointScored.OnClientEvent:Connect(onPoint)
vEvents.Finished.OnClientEvent:Connect(onEnd)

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