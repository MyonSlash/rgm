local module = {}

-- Services
const rStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")
const vEvents = rStorage.Events.Versus
const gEvents = rStorage.Events.Gamemodes
const Handler = require(game:GetService("ServerScriptService").FacilityPack)
const util = require(game:GetService("ReplicatedStorage").Modules.Utility)

-- Storage
local Facilities = game.Workspace.Facilities
local duels = {}

local Tracker = {} -- Discount classes, function exactly the same
Tracker.__index = Tracker -- Ensures this is a metatable

-- Actual intensity curve
const IntensityCurve = {
	Stress = function(value)
		return math.clamp(value * 20, 0, 375)
	end,
	
	WarnMultiplier = function(value)
		return math.clamp((5 - value)/5, 0, 1)
	end,
	GraceMultiplier = function(value)
		return math.clamp(0.95^value, 0, 1)
	end,
	DecayMultiplier = function(value)
		return math.clamp(value/10 + 0.7, 1, 2)
	end,
	GroupPercent = function(value)
		return math.clamp(value * 0.1 + 0.5, 0.5, 1)
	end,
}

-- Tracker-specific stuff
function Tracker:Finalize(culprit)
	if not self.Active then return end
	
	self.Running = false
	self.Active = false
	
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
	if not self.Active then return end
	if self.Player1 then
		self.Player1:LoadCharacterAsync()
	else -- p1 ragequit
		self:Finalize(self.Player1)
		return
	end
	if self.Player2 then
		self.Player2:LoadCharacterAsync()
	else -- p2 ragequit
		self:Finalize(self.Player2)
		return
	end
	
	-- Reset stats
	self.Integrity = {
		[self.Player1] = 100,
		[self.Player2] = 100
	}
	self.Intensity = {
		[self.Player1] = 0,
		[self.Player2] = 0
	}
	self.RoundStats[self.Round] = {
		GarbageSent = {},
	}
	self.RoundTime = 0
	
	-- Disable movements
	local startTime = game.Workspace:GetServerTimeNow() + 3
	for _, plr in ipairs({self.Player1, self.Player2}) do
		task.spawn(function()
			local opponent = (plr == self.Player1 and self.Player2) or self.Player1
			gEvents.ReliableUpdateData:FireClient(plr, {
				Opponent = {
					Integrity = self.Integrity[opponent],
				},
				Alive = true,
				Score = self.Score,
				FirstTo = self.FirstTo,
				Round = self.Round,
				Integrity = self.Integrity[plr],
				RoundTime = self.RoundTime, -- so far placeholder
				Origin = game.Workspace:GetServerTimeNow(),
				ID = self.StartTime
			})
			local char = plr.Character or plr.CharacterAdded:Wait()
			if char then
				char:WaitForChild("CharacterHandler"):WaitForChild("StateManager"):WaitForChild("SetLastIdle"):Fire("Busy")
				char.CharacterHandler.StateManager.SetState:Fire("Busy")
				repeat
					task.wait()
				until game.Workspace:GetServerTimeNow() - startTime >= 0
				char.CharacterHandler.StateManager.SetLastIdle:Fire("Busy")
				char.CharacterHandler.StateManager.SetState:Fire("Idle")
			end
		end)
	end
	vEvents.RoundStart:FireClient(self.Player1, startTime)
	vEvents.RoundStart:FireClient(self.Player2, startTime)
	task.wait(3)
	self.Running = true
	
	-- Start chaining
	for _, plr in ipairs({self.Player1, self.Player2}) do
		table.insert(self.Chains, task.spawn(function()
			while self.Running do
				if self.IntensityInfo[plr] then
					self.Handler.ObstacleManager.Chain(plr, 1, self.IntensityInfo[plr].GroupPercent)
				end
				task.wait()
			end
		end))
	end
end

function Tracker:AwardPoint(plr)
	if self.Score[plr] == nil then return end
	if not self.Active then return end
	if not self.Running then return end
	
	self.Running = false
	
	-- Award the actual point
	self.Score[plr] += 1
	if self.Score[plr] >= self.FirstTo then
		self.Winner = plr
		self:Finalize()
		return
	end
	
	self.Handler.EnemyManager.Reset({self.Player1, self.Player2})
	self.Handler.ObstacleManager.Reset({self.Player1, self.Player2})
	
	-- Store stats for the point
	self.RoundStats[self.Round].Time = self.RoundTime
	self.RoundStats[self.Round].Integrity = table.clone(self.Integrity)
	self.RoundStats[self.Round].Intensity = table.clone(self.Intensity)
	
	-- Point update
	-- remember: THIS FIRES BEFORE THE POINTSCORED
	for _, p in ipairs({self.Player1, self.Player2}) do
		local opponent = (p == self.Player1 and self.Player2) or self.Player1
		gEvents.ReliableUpdateData:FireClient(p, {
			Opponent = {
				Integrity = self.Integrity[opponent],
			},
			Alive = (p == plr),
			Score = self.Score,
			FirstTo = self.FirstTo,
			Round = self.Round,
			Integrity = self.Integrity[p],
			RoundTime = self.RoundTime, -- so far placeholder
			Origin = game.Workspace:GetServerTimeNow(),
			ID = self.StartTime
		})
	end
	
	vEvents.PointScored:FireClient(self.Player1, plr)
	vEvents.PointScored:FireClient(self.Player2, plr)
	task.wait(7) -- Wait for cutscene
	
	if not self.Active then return end
	self.Round += 1
	self:StartRound()
	
	self.Running = true
end

function Tracker:Start()
	-- Initial state
	self.Player1.InRun.Value = true
	self.Player2.InRun.Value = true
	
	self.StartTime = game.Workspace:GetServerTimeNow()
	vEvents.Started:FireClient(self.Player1, self.StartTime)
	vEvents.Started:FireClient(self.Player2, self.StartTime)
	
	-- Initial update
	for _, plr in ipairs({self.Player1, self.Player2}) do
		local opponent = (plr == self.Player1 and self.Player2) or self.Player1
		gEvents.ReliableUpdateData:FireClient(plr, {
			Opponent = {
				Integrity = self.Integrity[opponent],
				Name = opponent.DisplayName,
			},
			Score = self.Score,
			FirstTo = self.FirstTo,
			Round = self.Round,
			Intensity = self.Intensity[plr],
			Integrity = self.Integrity[plr],
			RoundTime = self.RoundTime, -- so far placeholder
			Origin = game.Workspace:GetServerTimeNow(),
			ID = self.StartTime
		})
	end
	
	-- Intro sequence
	task.wait(10)
	self:StartRound()
	
	-- Main functionality
	local function update(dt)
		if not self.Running then return end -- For stuff like point scored
		
		-- Update everything, then sort it out...
		self.Handler.EnemyManager.Update(dt)
		local obstacleStats = self.Handler.ObstacleManager.Update(dt)
		
		self.RoundTime += dt
		
		local updateStates = {}
		for _, plr in ipairs({self.Player1, self.Player2}) do
			if plr then
				updateStates[plr] = {
					Integrity = plr.Surge.Value / 300 * dt,
				}
				
				-- Update intensity curve
				for stat, func in pairs(IntensityCurve) do
					self.IntensityInfo[plr][stat] = func(self.Intensity[plr])
				end
				plr.Stress.Value = self.IntensityInfo[plr].Stress
				
				if obstacleStats[plr.UserId] then
					if obstacleStats[plr.UserId].Damage then
						obstacleStats[plr.UserId].Damage *= self.IntensityInfo[plr].DecayMultiplier
					end
					updateStates[plr].Integrity -= obstacleStats[plr.UserId].Damage or 0
				end
				
				-- Update actual integrity
				self.Integrity[plr] += (updateStates[plr].Integrity)
				
				-- Resolve garbage
				
				
				-- No plans for beyond 1v1, so no techdebt here
				local opponent = (plr == self.Player1 and self.Player2) or self.Player1
				gEvents.UpdateData:FireClient(plr, {
					Opponent = {
						Integrity = self.Integrity[opponent],
					},
					Score = self.Score,
					Integrity = self.Integrity[plr],
					Intensity = self.Intensity[plr],
					RoundTime = self.RoundTime, -- so far placeholder
					Origin = game.Workspace:GetServerTimeNow(),
					ID = self.StartTime
				})
				
				if self.Integrity[plr] <= 0 then
					self:AwardPoint(opponent)
				end
			end
		end
	end
	table.insert(self.Connections, RunService.Heartbeat:Connect(update))
	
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
		
		local opponent = (p == self.Player1 and self.Player2) or self.Player1
		-- Send intensity garbage
		self.Intensity[opponent] += values.Power * 2
		
		-- Send garbage (WIP)
		
		gEvents.UpdateData:FireClient(opponent, {
			Garbage = self.Garbage,
			Origin = game.Workspace:GetServerTimeNow(),
			ID = self.StartTime
		})
	end
	table.insert(self.Connections, self.Facility.Events.ObstacleClear.Event:Connect(onClear))

	local function onKnockout(inst, p)
		if p ~= self.Player1 and p ~= self.Player2 then
			return -- not mine
		end

		local class = inst:GetAttribute("MobClass")
		local values = util.EnemyValues[class] or util.EnemyValues.Generic
		
		local opponent = (p == self.Player1 and self.Player2) or self.Player1
		-- Send intensity garbage
		self.Intensity[opponent] += values.Power * 2

		-- Send garbage (WIP)
		
		gEvents.UpdateData:FireClient(opponent, {
			Garbage = self.Garbage,
			Origin = game.Workspace:GetServerTimeNow(),
			ID = self.StartTime
		})
	end
	table.insert(self.Connections, self.Facility.Events.EnemyClear.Event:Connect(onKnockout))
	
	local function onDeath(p)
		local opponent = (p == self.Player1 and self.Player2) or self.Player1
		self:AwardPoint(opponent)
	end
	local function onChar(p, char)
		if char == nil then return end
		
		table.insert(self.Connections, char.Humanoid.Died:Connect(function()
			onDeath(p)
		end))
	end
	table.insert(self.Connections, self.Player1.CharacterAdded:Connect(function(char)
		onChar(self.Player1, char)
	end))
	table.insert(self.Connections, self.Player2.CharacterAdded:Connect(function(char)
		onChar(self.Player2, char)
	end))
	
	onChar(self.Player1.Character)
	onChar(self.Player2.Character)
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
	self.Active = true
	
	self.Winner = nil
	
	-- Both players are sent to P1's facility, so...
	self.Facility = p1.Facility.Value
	p2.Facility.Value = self.Facility
	self.Handler = Handler.Initiate(self.Facility)
	
	-- Stats
	self.RoundTime = 0
	self.Garbage = {
		[p1] = {},
		[p2] = {}
	}
	self.Intensity = {
		[p1] = 0,
		[p2] = 0,
	}
	self.Integrity = {
		[p1] = 0,
		[p2] = 0
	}
	self.Score = {
		[p1] = 0,
		[p2] = 0
	}
	self.IntensityInfo = {
		[p1] = {},
		[p2] = {}
	}
	
	self.RoundStats = {
		
	}
	
	-- Temporaries
	self.Connections = {}
	self.Chains = {}
	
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