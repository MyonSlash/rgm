-- Services
const rStorage = game:GetService("ReplicatedStorage")
const Players = game:GetService("Players")
const DataEvent = rStorage.Events.Datastore.OnUpdate

-- Modules
local DSHandler = require(rStorage.DataStoreHandler)
local Modes = require(rStorage.Modules.Databases.ModeInfo):GetModes()
local Ranks = require(rStorage.Modules.RankHandler):GetOrderedRanks()
local UnorderedRanks = require(rStorage.Modules.RankHandler):GetRanks()
local util = require(rStorage.Modules.Utility)
local uiBank = rStorage.UIDatabase

local link = require(game:GetService("ServerScriptService").Scorer):GetLink()

-- Objects/storage
local plr = script.Parent.Parent.Parent
local vsMenu = script.Parent.Versus.Content
local records = {}
local ranks = {}

local license = script.Parent:WaitForChild("MainMenu"):WaitForChild("Content"):WaitForChild("License")

-- Initiate modes
for ID, modeInfo in pairs(Modes) do
	if modeInfo.Unlisted then continue end
	if modeInfo.License <= 0 then
		continue
	end
	
	local clone = script.LicenseModeTemp:Clone()
	clone.Name = ID
	clone.Gamemode.Text = modeInfo.Shortened
	clone.LayoutOrder = modeInfo.Order
	clone.Parent = license.Modes
end

function onUpdate(p, k)
	if k ~= nil and k ~= "Records" and k ~= "LicensedRank" and k ~= "UncappedLicensedRank" then
		return -- Not the correct key
	end
	
	if p == plr then -- You-specifics
		records = DSHandler:GetValue(plr, "Records")
		script.Parent.TitleManager.RecordUpdate:FireClient(plr, records)
		
		for ID, list in pairs(records) do
			if license.Modes:FindFirstChild(ID) == nil then
				continue
			end
			if #list <= 0 or not list[1].Rank then -- No rank
				license.Modes[ID].Value.Text = "-"
				continue
			end
			if Modes[ID].License <= 0 then
				continue
			end
			
			license.Modes[ID].Value.Text = UnorderedRanks[list[1].Rank] and UnorderedRanks[list[1].Rank].Symbol or list[1].Rank
		end
	end
	
	
	local lr = DSHandler:GetValue(p, "LicensedRank")
	local ulr = DSHandler:GetValue(p, "UncappedLicensedRank")
	if lr == nil then
		return
	end
	
	local actualOrder = Ranks[#Ranks]
	for key, info in ipairs(Ranks) do
		if info.Threshold > lr then
			actualOrder = Ranks[key - 1]
			break
		end
	end
	if actualOrder then
		ranks[p] = actualOrder.Symbol or actualOrder.Name
	else
		ranks[p] = "-"
	end
	
	if p == plr then
		script.Parent.MainMenu.Content.License.Rank.Text = ranks[p]
		script.Parent.MainMenu.Content.Options.Tests.Visible = (lr >= 26)
	elseif vsMenu.List:FindFirstChild(p.Name) then
		vsMenu.List[p.Name].Rank.Text = ranks[p]
	end
end
DataEvent.Event:Connect(onUpdate)

function showTut(plr)
	return util.ShouldShowTutorial(
		DSHandler:GetValue(plr, "LastLogin"),
		DSHandler:GetValue(plr, "LicensedRank")
	)
end

script.ShowTutorial.OnServerInvoke = showTut

-- Versus Handling
function onPlayer(p)
	if p == plr then return end -- don't show yourself :skull:
	
	local clone = uiBank.PlayerTemplate:Clone()
	clone.Name = p.Name
	clone.Username.Text = p.Name
	clone.DisplayName.Text = p.DisplayName
	clone.Snapshot.Image = Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size180x180)
	clone.Rank.Text = ranks[p] or "-"
	clone.Parent = vsMenu.List
	
	local function runUpdate()
		clone.Request.Visible = not p.InRun.Value
		clone.InRun.Text = p.InRun.Value and "In A Run" or "Available"
		if p.InRun.Value then
			if link[p] then
				clone.CurrentMode.Text = "Playing "..link[p].Gamemode:upper()
			else
				clone.CurrentMode.Text = "Dueling someone"
			end
		else
			clone.CurrentMode.Text = "Open to duel requests!"
		end
	end
	local function acceptUpdate()
		clone.Overlay.Visible = not p.AcceptingDuels.Value
		clone.Interactable = p.AcceptingDuels.Value
	end
	
	p:WaitForChild("InRun").Changed:Connect(runUpdate)
	p:WaitForChild("AcceptingDuels").Changed:Connect(acceptUpdate)
	
	runUpdate()
	acceptUpdate()
end

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayer, p)
	onUpdate(p)
end
Players.PlayerAdded:Connect(onPlayer)

Players.PlayerRemoving:Connect(function(p)
	ranks[p] = nil
	if vsMenu.List:FindFirstChild(p.Name) then
		vsMenu.List[p.Name]:Destroy()
	end
end)

function toggle(p, updateOnly)
	if not updateOnly and p:FindFirstChild("AcceptingDuels") then
		p.AcceptingDuels.Value = not p.AcceptingDuels.Value
	end
	
	vsMenu.Toggle.Frame.Check.Visible = plr.AcceptingDuels.Value
	vsMenu.Toggle.Frame.X.Visible = not plr.AcceptingDuels.Value
	vsMenu.Toggle.Frame.BackgroundColor3 = plr.AcceptingDuels.Value and Color3.fromRGB(100, 255, 100)
		or Color3.fromRGB(255, 100, 100)
end
script.ToggleVersus.OnServerEvent:Connect(toggle)
toggle(plr, true)