local module = {}

module.BaseValues = {
	PipeLeak = {
		Power = 0.04,
		RP = 0.025,
		Heal = 1,
	},
	Vent = {
		Power = 0.02,
		RP = 0.015,
		Heal = 0.5,
	},
	CeilingPlank = {
		Power = 0.08,
		RP = 0.035,
		Heal = 2.5,
	},
	Terminal = {
		Power = 0.08,
		RP = 0.035,
		Heal = 2.5,
	},

	-- Capstones
	Capstone = {
		Power = 0.05,
		RP = 0.035,
		Heal = 2,
	}
}
module.EnemyValues = {
	Generic = {
		Power = 0.02,
		RP = 0.01,
		Heal = 0.5
	},
	Rusher = {
		Power = 0.03,
		RP = 0.02,
		Heal = 1
	},
	Tank = {
		Power = 0.04,
		RP = 0.04,
		Heal = 2
	},
	Sniper = {
		Power = 0.03,
		RP = 0.025,
		Heal = 2
	},
	Sapper = {
		Power = 0.075,
		RP = 0.05,
		Heal = 5
	},
}

function module.format_int(number, places) -- credit to Bart Kiers
	if type(places) == "number" then
		number = math.floor(number * 10^places)/10^places
		local cutoffs = places
		for i = 0, places do
			if number == math.floor(number * 10^i)/10^i then -- round check
				cutoffs = places - i
				break
			end
		end

		number = tostring(number)
		if cutoffs == places and places > 0 then -- add decimal
			number = number.."."
		end

		-- Now add zeroes
		for i = 1, cutoffs do
			number = number.."0"
		end
	end

	local i, j, minus, int, fraction = tostring(number):find('([-]?)(%d+)([.]?%d*)')
	-- reverse the int-string and append a comma to all blocks of 3 digits
	int = int:reverse():gsub("(%d%d%d)", "%1,")
	-- reverse the int-string back remove an optional comma and put the 
	-- optional minus and fractional part back
	return minus .. int:reverse():gsub("^,", "") .. fraction
end

function module.formatTime(val)
	local mins = math.floor(val/60)
	local secs = math.fmod(math.floor(val), 60)
	local msec = math.fmod(math.floor(val * 1000), 1000)
	local mString = tostring(msec)

	if secs < 10 then
		secs = "0"..tostring(secs)
	end
	for i = 1, 2 do
		if msec < 10^i then
			mString = "0"..mString
		end
	end
	return tostring(mins)..":"..tostring(secs).."."..mString
end

function module.deepClone(original)
	if type(original) ~= "table" then return original end
	local clone = table.clone(original)
	local mt = getmetatable(original)
	if mt then setmetatable(clone, mt) end
	for key, value in original do
		if type(value) == "table" then
			clone[key] = module.deepClone(value)
		end
	end
	return clone
end

function module.skibidiShuffle(original)
	local copy = table.clone(original)
	local ret = {}
	for i = 1, #original do
		local index = math.random(1, #copy)
		table.insert(ret, copy[index])
		table.remove(copy, index)
	end
	return ret
end

function module.MovementMode(plr, bool)
	if not game:GetService("RunService"):IsServer() then
		return
	end
	
	plr.DevComputerMovementMode = bool and Enum.DevComputerMovementMode.UserChoice or Enum.DevComputerMovementMode.Scriptable
	plr.DevTouchMovementMode = bool and Enum.DevTouchMovementMode.UserChoice or Enum.DevTouchMovementMode.Scriptable
end

function module.ShouldShowTutorial(lastTime, license)
	-- Licensed Rank determines interval.
	local diff = DateTime.now().UnixTimestamp - lastTime
	if license == 0 then
		return true
	end
	
	return ((diff / 60 / 60 / 24) > license)
end

const GarbageTable = {
	-- limit is per group
	{Name = "Generic", Value = 1},
	{Name = "Rusher", Value = 3},
	{Name = "Sniper", Value = 5, Limit = 1},
	{Name = "Tank", Value = 8, RoundTime = 30, Limit = 1},
	{Name = "Sapper", Value = 15, RoundTime = 60, Limit = 1},
}
function module.enemySpawns(amt, extraStats)
	--[[
	Enemies spawn by total Garbage count.
	You must add at least 1 Count to add to pending Garbage.
	Enemies will only spawn in groups of 3 or fewer.
	Enemies' values can only be 1/2 of the group's total value, or fewer.
	So in effect, maximum group size is 30 Garbage.
	(Sapper + Tank + Sniper + 2x Generic)
	]]
	if type(extraStats) == nil then
		extraStats = {}
	end
	local counts = {}
	local spawns = {}

	for i = 1, 3 do
		local chosen = nil
		for index, info in ipairs(GarbageTable) do
			if info.RoundTime and extraStats and extraStats.RoundTime < info.RoundTime then
				chosen = GarbageTable[index - 1]
				break
			end
			if info.Limit and counts[info.Name] and counts[info.Name] >= info.Limit then
				chosen = GarbageTable[index - 1]
				break
			end
			if info.Value > amt then
				chosen = GarbageTable[index - 1]
				break
			end
			
			if index == #GarbageTable and info.Value <= amt then
				chosen = info
				break
			end
		end
		if chosen == nil then
			break
		end

		counts[chosen.Name] = (counts[chosen.Name] or 0) + 1
		amt -= chosen.Value
		table.insert(spawns, chosen.Name)

		if amt <= 0 then
			break -- All done!
		end
	end

	-- Cost
	return spawns, amt
end

return module