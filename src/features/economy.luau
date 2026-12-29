local recipes={
	["Blue Extract"]={Blueberry=50,RoyalJelly=10},
	["Red Extract"]={Strawberry=50,RoyalJelly=10},
	Oil={SunflowerSeed=50,RoyalJelly=10},
	Enzymes={Pineapple=50,RoyalJelly=10},
	Glue={Gumdrops=50,RoyalJelly=10},
	Glitter={MoonCharm=25,MagicBean=1},
}
local function craft(cfg,eggs,lookup)
	local totals={}
	for i=1,2 do
        if lookup and cfg["recipe_"..i] and cfg["recipe_"..i]~="None" then
            local recipe=lookup((cfg["recipe_"..i]:gsub(" ","")))
            if recipe then
                for _,item in recipe.Ingredients do totals[item.Type]=(totals[item.Type] or 0)+item.Amount*cfg["quantity_"..i] end
                continue
            end
        end
		for key,n in recipes[cfg["recipe_"..i]] or {} do
			totals[key]=(totals[key] or 0)+n*cfg["quantity_"..i]
		end
	end
	local lines={}
	for key,n in totals do
		table.insert(lines,string.format("%s   %d / %d",key,n,math.max(0,n-(eggs[key] or 0))))
	end
	table.sort(lines)
	return table.concat(lines,"\n")
end
local function inventory(base,eggs,changes)
	local keys={}
	for k,v in base do if type(v)=="number" then keys[k]=true end end
	for k,v in eggs do if type(v)=="number" then keys[k]=true end end
	local lines={}
	for k in keys do
		local count=eggs[k] or 0
		local delta=count-(base[k] or 0)
		if delta~=0 or not changes and count>0 then
			table.insert(lines,string.format("%s   %d  (%+d)",k,count,delta))
		end
	end
	table.sort(lines)
	return table.concat(lines,"\n")
end
local function protected(cfg,name,count,reserve)
	return (cfg.locked_materials and cfg.locked_materials[name]) or count<=math.max(cfg.supply_reserve or 0,reserve or 0)
end
local function egg(cfg,name,count)
	if cfg.protect_eggs and (name:find("Gifted") or name=="Diamond Egg" or name=="Mythic Egg" or name=="Star Egg") then return false end
	return count>(cfg.egg_reserve or 0)
end
return {Craft=craft,Inventory=inventory,Protected=protected,Egg=egg}
