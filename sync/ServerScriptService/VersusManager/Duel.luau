local module = {}

-- Services
local Facilities = game.Workspace.Facilities
local Handler = require(game:GetService("ServerScriptService").FacilityPack)
-- Storage
local duels = {}

local Tracker = {} -- Discount classes, function exactly the same
Tracker.__index = Tracker -- Ensures this is a metatable

-- Tracker-specific stuff
function Tracker:Start()
	-- Initial state
	self.Player1.InRun.Value = true
	self.Player2.InRun.Value = true
end

function Tracker:Destroy()
	for index, tracker in ipairs(duels) do
		if tracker.Player1 == self.Player1 and tracker.Player2 == self.Player2 then
			table.remove(duels, index)
			break
		end
	end
end

function Tracker:Finalize(culprit)
	-- Send players back
	for _, plr in ipairs({self.Player1, self.Player2}) do
		if plr and plr:FindFirstChild("Facility") then
			plr.Facility.Value = Facilities:FindFirstChild(plr.Name)
		end
	end
	
	if culprit then
		
	end
	
	if self.Facility then
		self.Handler.Reset()
	end
	
	-- Cleanup
	for _, con in ipairs(self.Connections) do
		con:Disconnect()
	end
	
	-- Send events
	
	self:Destroy()
end

function Tracker.new(p1, p2)
	local self = setmetatable({}, Tracker)

	self.Player1 = p1
	self.Player2 = p2
	self.Round = 0
	self.FirstTo = 0
	self.Running = true
	
	-- Both players are sent to P1's facility, so...
	self.Facility = p1.Facility.Value
	self.Handler = Handler.Initiate(self.Facility)
	
	-- Stats
	self.RoundTime = 0
	self.Garbage = {
		p1 = {},
		p2 = {}
	}
	self.Intensities = {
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