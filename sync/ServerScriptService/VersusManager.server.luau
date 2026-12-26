-- Services
const sStorage = game:GetService("ServerStorage")
const sScriptService = game:GetService("ServerScriptService")
const rStorage = game:GetService("ReplicatedStorage")
const vEvents = rStorage.Events.Versus

-- Modules
local manager = require(script.Duel)
local util = require(rStorage.Modules.Utility)

-- Storage
local duels = manager:GetLink()
local requests = {
	-- [Player] = name or nil
}

-- Main "functionality"
function request(sender, receiver)
	if requests[sender] ~= nil then
		if requests[sender] ~= receiver.Name then
			rStorage.Events.Popup:InvokeClient(sender, "yo", "You've already asked them to duel. Slow down.")
		else
			rStorage.Events.Popup:InvokeClient(sender, "yo", "You're already asking to duel "..requests[sender]..".")
		end
		return
	end
	
	-- is plr or receiver in a round
	if sender.InRun.Value or receiver.InRun.Value then
		return
	end
	-- is plr or receiver not accepting a duel
	if not sender.AcceptingDuels.Value or not receiver.AcceptingDuels.Value then
		return
	end
	-- is plr already dueling
	for _, duel in pairs(duels) do
		if duel.Player1 == sender or duel.Player2 == sender then
			return
		end
	end
	
	requests[sender] = receiver.Name
	
	local origin = os.clock()
	local response = nil
	local asyncRes = task.spawn(function()
		response = rStorage.Events.Popup:InvokeClient(receiver, "Challenge incoming!", sender.Name.." has challenged you to a duel! Do you accept?", {"Yes", "No"}, nil, nil, true)
		if response == nil then
			response = "No"
		end
	end)
	repeat
		task.wait()
	until response ~= nil or sender.InRun.Value or receiver.InRun.Value or not sender.AcceptingDuels.Value or not receiver.AcceptingDuels.Value
	
	if response == "Yes" then
		-- DUEL
		manager.Start(sender, receiver)
	end
	
	requests[sender] = nil
end

vEvents.DuelRequest.OnServerEvent:Connect(request)