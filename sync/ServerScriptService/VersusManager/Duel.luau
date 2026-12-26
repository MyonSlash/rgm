local module = {}

-- Services
const rStorage = game:GetService("ReplicatedStorage")
const vEvents = rStorage.Events.Versus
const Handler = require(game:GetService("ServerScriptService").FacilityPack)
const util = require(game:GetService("ReplicatedStorage").Modules.Utility)

-- Storage
local Facilities = game.Workspace.Facilities
local duels = {}

local Tracker = {} -- Discount classes, function exactly the same
Tracker.__index = Tracker -- Ensures this is a metatable

-- Tracker-specific stuff
function Tracker:Finalize(culprit)
	if culprit then
		if culprit == self.Player1 then
			self.Winner = self.Player2
		elseif culprit == self.Player2 then
			self.Winner = self.Player1
		end
	end

	if self.Facility then
		self.Handler.Reset(self.Facility, self.Player1)
		self.Handler.Reset(self.Facility, self.Player2)
	end

	-- Cleanup
	for _, con in ipairs(self.Connections) do
		con:Disconnect()
	end

	-- Send events
	local clone = util.deepClone(self)
	clone.Running = nil
	clone.Garbage = nil
	clone.Intensity = nil
	clone.Integrity = nil
	clone.Connections = nil
	clone.Handler = nil
	clone.Facility = nil

	-- Send players back
	for _, plr in ipairs({self.Player1, self.Player2}) do
		if plr then
			if plr:FindFirstChild("Facility") then
				plr.Facility.Value = Facilities:FindFirstChild(plr.Name)
			end
			if plr:FindFirstChild("InRun") then
				plr.InRun.Value = false
			end
			vEvents.Finished:FireClient(plr, clone)
		end
	end

	self:Destroy()
end

function Tracker:StartRound()
	-- Reload both characters
	if self.Player1 then
		self.Player1:LoadCharacterAsync()
	else
		self:Finalize(self.Player1)
	end
	if self.Player2 then
		self.Player2:LoadCharacterAsync()
	else
		self:Finalize(self.Player2)
	end
	
	-- Reset stats
	self.Integrity = {
		[self.Player1] = 100,
		[self.Player2] = 100
	}
	self.Intensity = {
		[self.Player1] = 100,
		[self.Player2] = 100
	}
	self.RoundStats[self.Round] = {
		GarbageSent = {},
	}
	self.RoundTime = 0
	
	local startTime = game.Workspace:GetServerTimeNow() + 3
	rStorage.Events.Gamemodes.Scene:FireClient(self.Player1, "VSRoundStart", startTime)
	rStorage.Events.Gamemodes.Scene:FireClient(self.Player2, "VSRoundStart", startTime)
	task.wait(3)
	self.Running = true
end

function Tracker:AwardPoint(plr)
	if self.Score[plr] == nil then return end
	
	self.Running = false
	
	-- Award the actual point
	self.Score[plr] += 1
	if self.Score[plr] >= self.FirstTo then
		self.Winner = plr
		self.Finalize()
	end
	
	-- Store stats for the point
	self.RoundStats[self.Round].Time = self.RoundTime
	self.RoundStats[self.Round].Integrity = table.clone(self.Integrity)
	self.RoundStats[self.Round].Intensity = table.clone(self.Intensity)
	
	task.wait(7) -- Wait for cutscene
	
	self.Round += 1
	Tracker:StartRound()
	
	self.Running = true
end

function Tracker:Start()
	-- Initial state
	self.Player1.InRun.Value = true
	self.Player2.InRun.Value = true
	
	-- Intro sequence
	
	
	-- Main functionality
	local function update(dt)
		if self.Running then return end -- For stuff like point scored
		
		-- Update everything, then sort it out...
		self.Handler.EnemyManager.Update(dt)
		local obstacleStats = self.Handler.ObstacleManager.Update(dt)
		
		local updateStates = {}
		for _, plr in ipairs({self.Player1, self.Player2}) do
			if plr then
				updateStates[plr] = {
					Integrity = 1,
				}
				
				if obstacleStats[plr.UserId] then
					updateStates[plr].Integrity -= obstacleStats[plr.UserId].Damage or 0
				end
			end
		end
	end
	
	local function onClear(inst, p, origin)
		if p ~= self.Player1 and p ~= self.Player2 then
			return -- not mine
		end

		-- PLACEHOLDER CODE
		local class = (inst.PrimaryPart and inst.PrimaryPart:GetAttribute("Class")) or "PipeLeak"
		local values = util.BaseValues[class] or util.EnemyValues.PipeLeak
		if inst:FindFirstChild("HazardType") and inst.HazardType.Value == "Special" then
			values = util.BaseValues.Capstone
		end
		
		-- Send garbage (WIP)
		
	end
	table.insert(self.Connections, self.Facility.Events.ObstacleClear.Event:Connect(onClear))

	local function onKnockout(inst, p)
		if p ~= self.Player1 and p ~= self.Player2 then
			return -- not mine
		end

		local class = inst:GetAttribute("MobClass")
		local values = util.EnemyValues[class] or util.EnemyValues.Generic
		
		-- Send garbage (WIP)
		
	end
	table.insert(self.Connections, self.Facility.Events.EnemyClear.Event:Connect(onKnockout))
end

function Tracker:Destroy()
	for index, tracker in ipairs(duels) do
		if tracker.Player1 == self.Player1 and tracker.Player2 == self.Player2 then
			table.remove(duels, index)
			break
		end
	end
end

function Tracker.new(p1, p2)
	local self = setmetatable({}, Tracker)

	self.Player1 = p1
	self.Player2 = p2
	self.Round = 1
	self.FirstTo = 3
	self.Running = false
	
	self.Winner = nil
	
	-- Both players are sent to P1's facility, so...
	self.Facility = p1.Facility.Value
	self.Handler = Handler.Initiate(self.Facility)
	
	-- Stats
	self.RoundTime = 0
	self.Garbage = {
		p1 = {},
		p2 = {}
	}
	self.Intensity = {
		p1 = 0,
		p2 = 0,
	}
	self.Integrity = {
		p1 = 0,
		p2 = 0
	}
	self.Score = {
		p1 = 0,
		p2 = 0
	}
	
	self.RoundStats = {
		
	}
	
	-- Temporaries
	self.Connections = {}
	
	task.spawn(function()
		self:Start()
	end)
	
	return self
end

-- Module-level stuff
function module.Start(p1, p2)
	-- Checking again just to be paranoid...
	for _, duel in pairs(duels) do
		if duel.Player1 == p1 or duel.Player2 == p1 or duel.Player1 == p2 or duel.Player2 == p2 then
			return false
		end
	end
	-- As stated right above, both get sent to P1's facility, so one must exist
	if p1:FindFirstChild("Facility") == nil or p1.Facility.Value == nil then
		return false
	end
	
	-- Create a duel!
	table.insert(duels, Tracker.new(p1, p2))
end

function module.Cancel(p1)
	for _, duel in pairs(duels) do
		if duel.Player1 == p1 or duel.Player2 == p1 then
			duel:Finalize(p1)
		end
	end
end

function module:GetLink()
	return duels -- Live link
end

return module