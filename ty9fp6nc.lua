--Client side:
---------------------------------------------------------------------Main variables
local ScreenGui = script.Parent
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
---------------------------------------------------------------------Inventory related viriables
local InventoryFolder = ReplicatedStorage:WaitForChild("Inventory")
local GetInventoryRemote = InventoryFolder:WaitForChild("GetInventory")
local EquipOrUnequipRemote = InventoryFolder:WaitForChild("EquipOrUnequip")
local InventoryIcons = InventoryFolder:WaitForChild("InventoryIcons")
local OpenInventory = ScreenGui:WaitForChild("OpenInventory")
local InventoryFrame = ScreenGui:WaitForChild("InventoryFrame")
local CloseInventory = InventoryFrame:WaitForChild("Close")
local ItemProperties = InventoryFrame:WaitForChild("ItemProperties")
local EquipButton = ItemProperties:WaitForChild("Equip")
local InventoryItemsFrame = InventoryFrame:WaitForChild("ItemsFrame")
---------------------------------------------------------------------Shop releated viriables
local OpenShop = ScreenGui:WaitForChild("OpenShop")
local ShopFrame = ScreenGui:WaitForChild("ShopFrame")
local CloseShop = ShopFrame:WaitForChild("Close")
local RollsFrame = ShopFrame:WaitForChild("Main"):WaitForChild("Rolls")
local RollButtons = {RollsFrame:WaitForChild("CommonRoll"):WaitForChild("Roll"),RollsFrame:WaitForChild("RareRoll"):WaitForChild("Roll"),RollsFrame:WaitForChild("LegenderyRoll"):WaitForChild("Roll")}
local RollRemote = ReplicatedStorage:WaitForChild("Roll")
local RollingTime = 3--Editable
local RewardDuration = 2--Editable
local IsCelebrating = false--becomes true when the reward is shown on the screen
---------------------------------------------------------------------
local RollingFrame = ScreenGui:WaitForChild("RollingFrame")
local RollingItemName = RollingFrame:WaitForChild("Item")
local GetItemsRemote = ReplicatedStorage:WaitForChild("GetItems")
local AllItems = GetItemsRemote:InvokeServer()--getting a copy(NOT ORGINAL FOR SAFETY) of all items names to show in rolling
local CurrentIndex = 1--start from item 1
task.spawn(function()
	while true do
		task.wait(0.1)--editable
		if RollingFrame.Visible and not IsCelebrating then
			if CurrentIndex == #AllItems then--reached the last element,start again
				RollingItemName.Text = AllItems[CurrentIndex]
				CurrentIndex = 1
			else
				RollingItemName.Text = AllItems[CurrentIndex]--go to the nest element
				CurrentIndex += 1
			end
		end
	end
end)
---------------------------------------------------------------------Money related variables
local MoneyLabel = ScreenGui:WaitForChild("Money")
local MoneyRemote = ReplicatedStorage:WaitForChild("Money")
---------------------------------------------------------------------Important variables
local MainFrames = {InventoryFrame,ShopFrame}--they disappeaer when one of close buttons is presed
local Closers = {CloseInventory,CloseShop}
local Connections = {}--very important to clear up and avoid memory leaks
---------------------------------------------------------------------
OpenInventory.Activated:Connect(function()
	ItemProperties.ItemName.Text = "Name:"
	ItemProperties.ItemDescribtion.Text = ""
	ItemProperties.Equip.Text = "Equip"
	ItemProperties.Equip.BackgroundColor3 = Color3.new(150,150,150)
	for _, Connection in pairs(Connections) do--clear up old connections
		Connection:Disconnect()
	end
	table.clear(Connections)
	for _,Frame in pairs(MainFrames) do--so no 2 main frames are visible together
		Frame.Visible = false
	end
	for _,Child in pairs(InventoryItemsFrame:GetChildren()) do--clear up without deleting UI designing stuff
		if Child:IsA("TextButton") or Child:IsA("ImageButton") then
			Child:Destroy()
		end
	end
	InventoryFrame.Visible = true
	local InventoryItemsNames = GetInventoryRemote:InvokeServer()--Getting a copy table of player's inventory items
	for _,InventoryItemName in pairs(InventoryItemsNames) do--copying icons from replicated storage to put them innevmtory
		local Template = InventoryIcons:WaitForChild(InventoryItemName)
		local CloneOfTemplate = Template:Clone()
		CloneOfTemplate.Parent = InventoryItemsFrame
	end
	for _, ItemButton in pairs(InventoryItemsFrame:GetChildren()) do
		if ItemButton:IsA("TextButton") or ItemButton:IsA("ImageButton") then--Because UI designing stuff can't be pressed
			local Connection--avoids memory leaks
			Connection = ItemButton.Activated:Connect(function()
				local DescribtionString = ItemButton.DescribtionValue.Value
				ItemProperties.ItemName.Text = "Name:"..ItemButton.Name
				ItemProperties.ItemDescribtion.Text = DescribtionString
				if Player.Backpack:FindFirstChild(ItemButton.Name) then--the player is equiping the tool
					ItemProperties.Equip.Text = "Unequip"
					ItemProperties.Equip.BackgroundColor3 = Color3.new(255,0,0)
				else--the player isn't equiping the tool
					ItemProperties.Equip.Text = "Equip"
					ItemProperties.Equip.BackgroundColor3 = Color3.new(0,255,0)
				end
			end)
			table.insert(Connections,Connection)--to  clear up later
		end
	end

end)
for _,Closer in pairs(Closers) do--when a closer is pressed,every main frame disappears
	Closer.Activated:Connect(function()
		for _,Frame in pairs(MainFrames) do
			Frame.Visible = false
		end
	end)
end
EquipButton.Activated:Connect(function()
	local Success = EquipOrUnequipRemote:InvokeServer(string.sub(ItemProperties.ItemName.Text,6,#ItemProperties.ItemName.Text))--nothing main is done here,only UI design
	if Success then--can be not success if the player is already equiping 5 tools at once
		if EquipButton.Text == "Equip" then
			ItemProperties.Equip.Text = "Unequip"
			ItemProperties.Equip.BackgroundColor3 = Color3.new(255,0,0)
		else
			ItemProperties.Equip.Text = "Equip"
			ItemProperties.Equip.BackgroundColor3 = Color3.new(0,255,0)
		end
	end
end)
---------------------------------------------------------------------
task.spawn(function()
	while true do--updating money UI
		task.wait(0.5)
		MoneyLabel.Text = MoneyRemote:InvokeServer()
	end
end)
---------------------------------------------------------------------
OpenShop.Activated:Connect(function()
	for _, Connection in pairs(Connections) do
		Connection:Disconnect()--cleaning up
	end
	for _,Frame in pairs(MainFrames) do
		Frame.Visible = false
	end
	ShopFrame.Visible = true
end)
for _, Button in pairs(RollButtons) do
	local RollName = Button.Parent.Name
	Button.Activated:Connect(function()
		local Success,Reward,Rarity = RollRemote:InvokeServer(RollName)--Server handles everything for safety
		if Success then
			for _,Frame in pairs(MainFrames) do
				Frame.Visible = false
			end
			--rolling UI
			RollingFrame.Visible = true
			task.wait(RollingTime)
			IsCelebrating = true
			RollingItemName.Text = "You got: "..Reward.."("..Rarity..")"
			task.wait(RewardDuration)
			IsCelebrating = false
			RollingFrame.Visible = false
		end
	end)
end
---------------------------------------------------------------------------------------------------------------------------------------
--Server side:
---------------------------------------------------------------------Data saving section
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local PlayersDataStore = DataStoreService:GetDataStore("PlayersDataStore")
local DataBase = require(ServerStorage:WaitForChild("DataBase")) --A module script in the Server storage so it can be required from any server side script(NOT CLIENTS SCRIPTS FOR SAFETY)
local BasicDataArray = {
	Coins = 1000,
	Inventory = {"Part"},
}--The data that will be given for a new player
local RetriesForPlayerInLoading = {}--limited retries to not spam
local RetriesForPlayerInSaving = {}--same idea
local MaxRetries = 2--editable
local function CopyDataArray(Array)--this returns a copy of a table or array(Ofc I won't use table.clone because nested tables won't get copied)
	local CopiedDataArray = {}
	for Index,Value in pairs(Array) do
		if type(Value) == "table" then--nested tables
			CopiedDataArray[Index] = CopyDataArray(Value)--adding it to the main copy
		else
			CopiedDataArray[Index] = Value--just a normal element
		end
	end
	return CopiedDataArray
end
local function LoadData(Player:Player)
	RetriesForPlayerInLoading[Player] = (RetriesForPlayerInLoading[Player] or 0)+1--its adds 1 to loading retries(or 0 is a rare case fallback)
	local UserID = Player.UserId
	local Succes, DataForPlayer = pcall(function()--pcall is safer than just get aysnc
		return PlayersDataStore:GetAsync(UserID)
	end)
	local CopiedDataArray = CopyDataArray(BasicDataArray)--as we said before, we need a copy
	DataBase[Player] = CopiedDataArray --now we can get the player's data by saying DataBase[Player]
	if Succes then--Handling if we need to retry
		if DataForPlayer then--if he joined before
			for Index, Value in pairs(CopiedDataArray) do
				DataBase[Player][Index] = DataForPlayer[Index] or Value--this handles if the player already joined, and a new index was added in BasicDataArray(Basically for scalability)
			end			
		else
			print(Player.Name.." is new!")
		end
	else--failed to load data
		warn("Failed to load "..Player.Name.."Data.")
		if RetriesForPlayerInLoading[Player] <= MaxRetries then--if he has more retries
			task.wait(1)
			LoadData(Player)
		end
	end
end
local function SaveData(Player:Player)
	local UserID = Player.UserId
	RetriesForPlayerInSaving[Player] = (RetriesForPlayerInSaving[Player] or 0)+1--its adds 1 to loading retries(or 0 is a rare case fallback)
	if RetriesForPlayerInSaving[Player] <= MaxRetries then--To aviod spam,limited saving retries
		local Success, ErrMsg = pcall(function()--pcall is safer than just UpdateAysnc(I don't use SetAysnc,because UpdateAync is lighter and safer)
			PlayersDataStore:UpdateAsync(UserID,function(OldData)--better than GetAysnc as mentioned before
				return DataBase[Player]
			end)
		end)
		if Success then--saved data,clean up to avoid memory leaks
			RetriesForPlayerInSaving[Player] = nil
			DataBase[Player] = nil
		else
			task.wait(1)
			SaveData(Player)
		end
	else
		RetriesForPlayerInSaving[Player] = nil--the player no longer has more retries,also clean up
		DataBase[Player] = nil
	end
end
Players.PlayerAdded:Connect(function(Player)
	RetriesForPlayerInLoading[Player] = 0--Reseting
	LoadData(Player)
end)
Players.PlayerRemoving:Connect(function(Player)
	RetriesForPlayerInSaving[Player] = 0--Reseting
	SaveData(Player)
end)
game:BindToClose(function()--when the server closes,it gives a limited time to do functions(rare)
	for _,Player in pairs(Players:GetPlayers()) do
		RetriesForPlayerInSaving[Player] = 0
		SaveData(Player)
	end
end)
---------------------------------------------------------------------Stuff related to inventory
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryFolder = ReplicatedStorage:WaitForChild("Inventory")
local GetInventoryRemote = InventoryFolder:WaitForChild("GetInventory")
local EquipOrUnequipRemote = InventoryFolder:WaitForChild("EquipOrUnequip")
local ToolsFolder = ServerStorage:WaitForChild("Tools")
---------------------------------------------------------------------
local MoneyRemote = ReplicatedStorage:WaitForChild("Money")
---------------------------------------------------------------------
local RollRemote = ReplicatedStorage:WaitForChild("Roll")
local GetItemsRemote = ReplicatedStorage:WaitForChild("GetItems")
local Rolls = {
	CommonRoll = {
		{"Common", 70},
		{"Uncommon", 20},
		{"Rare", 9},
		{"Epic", 1},
		{"Legendery", 0}
	},
	RareRoll = {
		{"Common", 20},
		{"Uncommon", 40},
		{"Rare", 30},
		{"Epic", 9.5},
		{"Legendery", 0.5}
	},
	LegenderyRoll = {
		{"Common", 0},
		{"Uncommon", 23},
		{"Rare", 45},
		{"Epic", 30},
		{"Legendery", 2}
	}
}--this is scalable.I used a table that contains two elements so ipiars work(ORDER MATTERS)
local Prices = {
	CommonRoll = 100,
	RareRoll = 500,
	LegenderyRoll = 2500
}--Just setting prices
local Rewards = {
	Common = {"Common1","Common2","Common3","Common4"},
	Uncommon = {"Uncommon1","Uncommon2","Uncommon3","Uncommon4"},
	Rare = {"Rare1","Rare2","Rare3","Rare4"},
	Epic = {"Epic1","Epic2","Epic3","Epic4"},
	Legendery = {"Legendery1","Legendery2"}
}--
local AllRewards = {}--this will contain every element in the game
for _,Rarity in pairs(Rewards) do--puting all elements in a one table(Ill use it later, you'll see)
	for _,Reward in pairs(Rarity) do
		table.insert(AllRewards,Reward)
	end
end
local ExchangeValues = {
	Common = 20,
	Uncommon = 50,
	Rare = 250,
	Epic = 1000,
	Legendery = 2500
}--if you already own the reward, get money instead
local function Roll(ChancesTable:{})--logic explained:it multiplaies the percentage by 100 so it takes percentages like 0.01,then we call this "Weight".After that,we give each rarity chances by adding its weight to current then checking if the random number from 1 to 10000 is smaller than its weight.
	local Current = 0
	local RandomNumber = math.random(1,10000)--10000,so chances like 0.01 are fine
	for _,Data in ipairs(ChancesTable) do--ipairs,order matters
		local Rarity = Data[1]--that table up
		local Chance = Data[2]--that table up
		local Weight = Chance * 100--10000,so chances like 0.01 are fine
		Current += Weight--giving chances to each rarity
		if RandomNumber <= Current then--if the random number is smaller than or equal to current,then this means this rarity won
			return Rarity--rarity won then
		end
	end
	return ChancesTable[#ChancesTable][1]--very rare
end
---------------------------------------------------------------------Inventory functions
GetInventoryRemote.OnServerInvoke = function(Player)
	if DataBase[Player]["Inventory"] then
		local PlayerInventory = CopyDataArray(DataBase[Player]["Inventory"])
		return PlayerInventory--ofc I won't return the original data table.
	end
end
EquipOrUnequipRemote.OnServerInvoke = function(Player,ToolName)--on client side,its expecting to get:success
	if type(ToolName) == "string" and ToolsFolder:FindFirstChild(ToolName) then--To avoid dump players who try to break down the game for no reason
		if Player.Backpack:FindFirstChild(ToolName) then--he is equiping it,we will unequip it
			Player.Backpack:FindFirstChild(ToolName):Destroy()
			return true--success
		else
			if #Player.Backpack:GetChildren() >= 5 then--so he doesnt equip more than 5 tools
				return false--fail
			else
				if table.find(DataBase[Player]["Inventory"],ToolName) then
					local Template = ToolsFolder:FindFirstChild(ToolName)--this folder contains all tools in the game
					Template:Clone().Parent = Player.Backpack
					return true--success
				else
					return false--fail,usually the player is exploiting
				end
			end
		end
	else
		return false--fail
	end
end
---------------------------------------------------------------------
MoneyRemote.OnServerInvoke = function(Player)--Obvious
	if DataBase[Player]["Coins"] then
		return DataBase[Player]["Coins"].."$"
	end
end
---------------------------------------------------------------------
RollRemote.OnServerInvoke = function(Player,RollName)--the client ONLY passes the name for safety.The client isexpecting those:Success,Item won and its rarity(For UI, nothing more)
	if not DataBase[Player] or not Rolls[RollName] then return false end--for dumps as metioned in line 165
	if DataBase[Player]["Coins"] >= Prices[RollName] then--he has enough money
		DataBase[Player]["Coins"] -= Prices[RollName]--paying
		local Rarity = Roll(Rolls[RollName])--returns the rarity
		local TableToChooseFrom = Rewards[Rarity]--the table  from up
		local RandomNumber = math.random(1,#TableToChooseFrom)
		local RandomItem = TableToChooseFrom[RandomNumber]--choosing a random item from the rarity table
		if table.find(DataBase[Player]["Inventory"],RandomItem) then--already owned,get value
			local ValueOfExchange = ExchangeValues[Rarity]--table from up
			DataBase[Player]["Coins"] += ValueOfExchange
			return true,ValueOfExchange,Rarity--success,item got and its rarity
		else
			table.insert(DataBase[Player]["Inventory"],RandomItem)--add it to the player's inventory
			return true,RandomItem,Rarity--success,item got and its rarity
		end
	else--poor player
		return false--fail
	end
end
GetItemsRemote.OnServerInvoke = function(Player)--the client needs all items names in game to show in rolling UI
	local CopyOfAllItems = CopyDataArray(AllRewards)
	return CopyOfAllItems--NOT RETURNING ORIGINAL TABLE
end
---------------------------------------------------------------------
