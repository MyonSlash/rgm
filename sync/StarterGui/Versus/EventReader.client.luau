-- Services
const Players = game:GetService("Players")
const rStorage = game:GetService("ReplicatedStorage")
const events = rStorage.Events
const vEvents = events.Versus
const ts = game:GetService("TweenService")

-- Modules
local util = require(rStorage.Modules.Utility)

-- Tweens
local tweens = {}

-- Storages
local plr = Players.LocalPlayer
local gui = script.Parent

local battleInfo = {}

-- Functionality
function onStart(opponent, startTime)
	-- Autopopulate for future ref
	if type(battleInfo.Opponent) ~= "table" then
		battleInfo.Opponent = {}
	end
	if type(battleInfo.Opponent.Name) ~= "string" then
		battleInfo.Opponent.Name = opponent
	end
	
	local origin = game.Workspace:GetServerTimeNow()
	
end
function onPoint(recipient, newScore)
	
end
function onEnd(res)
	
end

vEvents.Started.OnClientEvent:Connect(onStart)
vEvents.PointScored.OnClientEvent:Connect(onPoint)
vEvents.Finished.OnClientEvent:Connect(onEnd)

-- Receiver (for individual stuff)
function onUpdate(info)
	if battleInfo and battleInfo.ID == info.ID then
		return -- battleinfo only stores stuff like the players and firstto
	end
	
	battleInfo = info
end
events.Gamemodes.ReliableUpdateData.OnClientEvent:Connect(onUpdate)