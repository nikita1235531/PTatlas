-- Discord renders up to three inline fields per row on desktop.
local nectarIcons={Comforting="🌙",Motivating="💜",Refreshing="💧",Satisfying="☀️",Invigorating="🔥"}
local fieldIcons={
	["Dandelion Field"]="🌼",["Sunflower Field"]="🌻",["Mushroom Field"]="🍄",["Clover Field"]="🍀",
	["Blue Flower Field"]="🪻",["Bamboo Field"]="🎋",["Spider Field"]="🕷️",["Strawberry Field"]="🍓",
	["Pineapple Patch"]="🍍",["Stump Field"]="🪵",["Cactus Field"]="🌵",["Pumpkin Patch"]="🎃",
	["Pine Tree Forest"]="🌲",["Rose Field"]="🌹",["Mountain Top Field"]="⛰️",["Coconut Field"]="🥥",["Pepper Patch"]="🌶️",
}
local pots={Paper="📄",Ticket="🎟️",Sticker="🏷️",Festive="🎁",Plastic="🟦",Candy="🍭",RedClay="🟥",
	BlueClay="🔵",Tacky="🟨",Pesticide="☣️",Petal="🌸",HeatTreated="🔥",Hydroponic="💧",TheOfPlenty="🌈",OfPlenty="🌈"}
local gear={Bandage="🩹",Thimble="🪡",["Pink Eraser"]="🧼",["Autumn Sunhat"]="👒",["Rose Headband"]="🌹",
	Pinecone="🌲",["Candy Ring"]="💍",["Toy Drum"]="🥁",["Pink Shades"]="🕶️",["Safety Cone"]="🚧"}
-- Unicode is supported in all webhook destinations, including outside Universe.
local headers={
	["Honey Per Hour"]="📈", ["Session Honey"]="🍯", Uptime="⏱️", Nectars="🧪",
	Planters="🪴", Balloon="🎈", Drives="💾", ["Dapper Shop"]="🛍️", Items="🎒",
}
local pickups={Ticket="🎟️",Glitter="✨",Glue="🧴",Strawberry="🍓",Blueberry="🫐",
	Pineapple="🍍",SunflowerSeed="🌻",RoyalJelly="👑",StarJelly="🌟",MoonCharm="🌙",
	DiamondEgg="💎",MythicEgg="🥚",Gumdrops="🍬",MicroConverter="🔋",Snowflake="❄️",
	GingerbreadBear="🧸",MagicBean="🫘",Coconut="🥥",Stinger="🦂",Treat="🍪"}
local function shop(offers,now)
	local lines,reset={},nil
	for i=1,6 do
		local offer=if type(offers)=="table" then offers["Dapper Bundle "..i] else nil
		if type(offer)~="table" then continue end
		local at=tonumber(offer.NextUpdate)
		if at and at>now and (not reset or at<reset) then reset=at end
		local name,quality
		for _,pack in (if type(offer.Packs)=="table" then offer.Packs else {}) do
			if type(pack)~="table" or pack.Category and pack.Category~="Beequip" then continue end
			local file=if type(pack.File)=="table" then pack.File else {}
			name=file.T or pack.Type
			quality=tonumber(file.Q or pack.Quality)
			if name then break end
		end
		name=name or offer.DisplayName
		if type(name)=="string" then
			local suffix=if quality and quality>=0 and quality<=1 then string.format(" - %.1f potential",quality*5) else ""
			table.insert(lines,(gear[name] or "🔸").." "..name..suffix)
		end
	end
	if reset then table.insert(lines,1,"Resets <t:"..math.floor(reset)..":R>") end
	return table.concat(lines,"\n")
end

return function(cfg,data,fmt)
	local fields={}
	local function add(name,value,inline)
		table.insert(fields,{name=headers[name].."  "..name..":",value=if value=="" then "—" else value,inline=inline~=false})
	end
	add("Honey Per Hour",data.rate)
	add("Session Honey",data.earned)
	add("Uptime",fmt.FormatTime(data.elapsed))
	if cfg.webhook_nectars then
		local rows={}
		for _,name in {"Motivating","Comforting","Refreshing","Satisfying","Invigorating"} do
			local left=data.nectars[name]
			if left and left>0 then table.insert(rows,nectarIcons[name].." "..name.." · "..fmt.FormatTime(left)) end
		end
		add("Nectars",table.concat(rows,"\n"))
	end
	if cfg.webhook_planters then
		local rows={}
		for _,p in data.planters do
			if not p.mine or not p.field then continue end
			local key=(p.name or ""):gsub("Planter",""):gsub("[^%a]","")
			local icons=(fieldIcons[p.field] or "🌱")..(nectarIcons[data.byField[p.field]] or "")..(pots[key] or "🪴")
			local text=if p.seconds==0 or (p.percent or 0)>=100 then "Ready" else string.format("%.1f%%",p.percent or 0)
			if text~="Ready" and p.seconds and p.seconds>0 then text=fmt.FormatTime(math.ceil(p.seconds)):gsub("^00:","").." left" end
			table.insert(rows,icons.." "..(p.name or "Planter").." · "..text)
		end
		table.sort(rows)
		add("Planters",table.concat(rows,"\n"))
	end
	if cfg.webhook_balloon then
		add("Balloon","Pollen: "..fmt.FormatNum(data.pollen).."\nBlessing: x"..data.blessing)
	end
	-- Keep the next group on a new line when a middle column is disabled.
	if #fields==4 then
		fields[4].inline=false
	elseif #fields==5 and (cfg.webhook_drives or cfg.webhook_dapper) then
		table.insert(fields,{name="\u{200B}",value="\u{200B}",inline=true})
	end
	if cfg.webhook_drives then
		local rows={}
		for i,name in {"RedDrive","WhiteDrive","BlueDrive","GlitchedDrive"} do
			table.insert(rows,({"🟥 Red","⬜ White","🟦 Blue","🟪 Glitched"})[i].." ×"..(data.eggs[name] or 0))
		end
		add("Drives",table.concat(rows,"\n"))
	end
	if cfg.webhook_dapper then add("Dapper Shop",shop(data.offers,data.now)) end
	if cfg.webhook_items then
		local items,top={},{}
		for name,count in data.loot do if count>0 then table.insert(items,name) end end
		table.sort(items,function(a,b) return data.loot[a]>data.loot[b] or data.loot[a]==data.loot[b] and a<b end)
		for i=1,math.min(5,#items) do
			local name=items[i]
			local icon=pickups[(name:gsub("%s",""))] or gear[name] or "🔹"
			table.insert(top,icon.." "..name.." ×"..data.loot[name])
		end
		if #top>0 then add("Items",table.concat(top,"\n"),false) end
	end
	return fields
end
