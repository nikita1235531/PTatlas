const Types = require("@s/types")
const Events = require("@s/remotes").Events

const Config = require("@s/core/config")
const StateConfig = Config.State

const function hide_decorations(value: Types.ConfigValue?)
	if not value then
		return
	end

	for _, v in getconnections(Events.LocalAmuletEvent.OnClientEvent) do
		v:Disable()
	end

	for _, v in
		{
			"Amulets",
			"Shell Amulets",
			"Stickbug Amulets",
			"BallArrowFolder",
			"BoostBalls",
			"Campsite",
			"ClassicMinigame",
			"Cubs",
			"Faces",
			"FieldDecos",
			"Frame",
			"Frogs",
			"Goo",
			"Paths",
			"Invisible Walls",
			"Leaderboards",
			"Territories",
			"TheGamesEvent",
			"TheGames_WideBanners",
			"Bee Bear Hive",
			"Noob Bear",
			"OnettNPC",
			"Pro Bear",
			"Top Bear",
			"BuckoAtHQ",
			"RileyAtHQ",
			"Honey",
			"Lion",
		}
	do
		const folder = workspace:FindFirstChild(v)
		if folder then
			folder:Destroy()
		end
	end

	const map = workspace:FindFirstChild("Map")
	const fences = if map then map:FindFirstChild("Fences") else nil

	if fences then
		fences:Destroy()
	end

	const hive_deco = workspace:FindFirstChild("HiveDeco")
	const hive_models = if hive_deco then hive_deco:FindFirstChild("HiveModels") else nil

	if hive_models then
		hive_models:Destroy()
	end

	const hive_platforms = workspace:FindFirstChild("HivePlatforms")
	if hive_platforms then
		for _, v in hive_platforms:GetChildren() do
			for _, child in v:GetChildren() do
				if child.Name == "Platform" and child:IsA("Part") then
					child.CanCollide = false
				elseif child.Name ~= "Hive" and child.Name ~= "PlayerRef" then
					child:Destroy()
				end
			end
		end
	end

	const decorations = workspace:FindFirstChild("Decorations")
	if decorations then
		const misc = decorations:FindFirstChild("Misc")
		if misc then
			for _, v in misc:GetChildren() do
				if
					string.find(v.Name, "Blue Flower", 1, true)
					or v.Name == "Bamboo"
					or v.Name == "Bush"
					or v.Name == "Mushroom"
				then
					v:Destroy()
				end
			end
		end

		for _, v in
			{
				"35ZoneCave",
				"BubbleWandChimney",
				"TreatBooth",
				"Coconut Field",
				"Pepper Patch",
				"Pine Tree",
				"SpiderCave",
				"Petal Shop",
				"JumpGames",
				"PEggMaze",
			}
		do
			const folder = decorations:FindFirstChild(v)
			if folder then
				folder:Destroy()
			end
		end

		for _, v in decorations:GetChildren() do
			const name = v.Name
			if
				name == "ShopWord"
				or string.find(name, "Dandelion", 1, true)
				or string.find(name, "Clover", 1, true)
				or string.find(name, "Rose", 1, true)
				or string.find(name, "Sign", 1, true)
				or string.find(name, "Glider", 1, true)
			then
				v:Destroy()
			end
		end
	end

	for _, v in workspace:GetChildren() do
		if v:IsA("Part") and v.CollisionGroup == "BoostBallBarrier" then
			v:Destroy()
		end
	end
end


Config.OnChange("hide_decorations", hide_decorations)
hide_decorations(StateConfig.hide_decorations)
return nil
