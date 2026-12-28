local UI=require("@s/ui_schema/builder")
return UI.Tab("Economy","rbxassetid://10709790644",{
	UI.NavBar("Inventory",{
		UI.Folder("Reserves",{
			UI.Switch("Protect rare eggs","protect_eggs",true),
			UI.Slider("Egg reserve by type","egg_reserve",0,100,1),
			UI.Slider("Material reserve by type","supply_reserve",0,500,0),
			UI.Dropdown("Never use automatically","locked_materials",{
				"Magic Bean","Whirligig","Coconut","Oil","Stinger","Gumdrops","Glue","Enzymes","Blue Extract","Red Extract","Glitter","Loaded Dice","Smooth Dice","Field Dice","Snowflake","Cloud Vial","Jelly Beans","Tropical Drink","Purple Potion","Super Smoothie",
			},nil,{Multiple=true}),
		},{Enabled=true}),
		UI.Folder("Loot tracker",{
			UI.Label("Token pickups this session"),
			UI.Label("","economy_loot"),
		},{Enabled=true}),
		UI.Folder("Items",{
			UI.Switch("Changes only","inventory_changes",false),
			UI.Label("Amount and net change"),
			UI.Label("","economy_items"),
		},{Right=true,Enabled=true}),
	}),
	UI.NavBar("Hive",{
		UI.Folder("Hive analyzer",{
			UI.Label("","economy_hive"),
			UI.Label("","economy_bees"),
		},{Enabled=true}),
		UI.Folder("Craft plan",{
			UI.Label("Ingredient estimates only"),
			UI.Dropdown("First recipe","recipe_1",{"None","Blue Extract","Red Extract","Oil","Enzymes","Glue","Glitter"},"None"),
			UI.Slider("Quantity","quantity_1",1,100,1),
			UI.Dropdown("Second recipe","recipe_2",{"None","Blue Extract","Red Extract","Oil","Enzymes","Glue","Glitter"},"None"),
			UI.Slider("Quantity","quantity_2",1,100,1),
			UI.Label("Required / missing"),
			UI.Label("","economy_craft"),
		},{Right=true,Enabled=true}),
	}),
})
