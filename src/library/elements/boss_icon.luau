-- Prefer the bundled BSS render. Restricted clients can still use the
-- live game portrait or the original offline badge.
local picture=require("@s/library/elements/bss_icons")
local embedded = require("@s/library/elements/embedded_texture")
local bind = embedded(
	require("@s/library/elements/boss_badges"), "atlas/universe-boss-badges.png"
)
local names = {
	{"Tunnel Bear", "TunnelBear"}, {"Commando Chick", "CommandoChick"},
	{"King Beetle", "KingBeetle"}, {"Coconut Crab", "CoconutCrab"}, {"Stump Snail", "StumpSnail"},
}
local function portrait(index)
	local storage = game:GetService("ReplicatedStorage")
	local spawners = workspace:FindFirstChild("MonsterSpawners")
	local function image(node)
		if not node then return nil end
		if node:IsA("ImageLabel") or node:IsA("ImageButton") then
			if node.Image ~= "" then return node end
		end
		return nil
	end
	for _, name in names[index] do
		for _, folder in {"MonsterIcons","MonsterTypes","Icons","Gui","MonsterSpawners"} do
			local root = if folder == "MonsterSpawners" then spawners else storage:FindFirstChild(folder)
			if not root then continue end
			local entry = root:FindFirstChild(name,true) or root:FindFirstChild(name.."Icon",true)
			if entry then
				local result = image(entry) or image(entry:FindFirstChild("Icon",true)) or image(entry:FindFirstChild("Portrait",true))
				if result then return result end
			end
		end
	end
	return nil
end

-- Last-resort sprites for clients without embedded texture support.
local palette = {
	k = "141420",
	g = "485065",
	w = "FFF3DA",
	r = "FF4956",
	o = "FF9A32",
	y = "FFE069",
	b = "5279F6",
	c = "83E5FF",
	p = "996AF9",
	v = "5434AB",
	a = "AD643A",
	s = "723E2C",
	l = "99E678",
}
local sprites = {
	{ -- Tunnel Bear
		"..ggg....ggg..",
		".gkkggggggkkg.",
		".gkgkkkkkkgkg.",
		"..gkkkkkkkkg..",
		"..gkkkkkkkkg..",
		"..gkwwkkwwkg..",
		"..gkrwkkwrkg..",
		"..gkkggggkkg..",
		"..gkggkkggkg..",
		"..gkggggggkg..",
		"...gkkkkkkg...",
		"....gggggg....",
	},
	{ -- Commando Chick
		"......rrr.....",
		"....rrrro.....",
		"....yyyyyy....",
		"...ywwwwwwy...",
		"..ryyyyyyyyrr.",
		"..rrrrrrrrrr.r",
		"..ykkkyykkky..",
		"..ykwkyykwky..",
		"..yyyyooyyyy..",
		"...yyorroyy...",
		"....yyooyy....",
		".....yyyy.....",
	},
	{ -- King Beetle
		"...y..yy..y...",
		"...yyyyyyyy...",
		"....yoyyoy....",
		"...cbbbbbbc...",
		"..cbbbcbbbbc..",
		".kbwbbbcbbwbk.",
		".kbbbbbcbbbbk.",
		"kkbbbbbcbbbbkk",
		".k.bbbbbbbb.k.",
		"..k.bbbbbb.k..",
		".k...kkkk...k.",
		"....k....k....",
	},
	{ -- Coconut Crab
		"....aaaaaa....",
		".r.assaaasa.r.",
		"rr.asasassa.rr",
		"ro.aaaaaaaa.or",
		"rrrwwaaaawwrrr",
		".rrkwrrrrwkrr.",
		"..rorrrrrror..",
		".rrrroooorrrr.",
		"r.rrroooorrr.r",
		".r.rroooorr.r.",
		"r.r........r.r",
		"..r........r..",
	},
	{ -- Stump Snail
		"....pppp......",
		"...pwwppp.....",
		"..ppvvvvpp.w.w",
		".ppvppppvp.k.k",
		".ppvpvppvpllll",
		".ppvpvvvvp.lll",
		".ppvppppvpllll",
		"..ppvvvvpllll.",
		"..lpppppllll..",
		".llllllllll...",
		"llllllllll....",
		"..............",
	},
}
local function pixelIcon(parent, index, x, y)
	local icon = Instance.new("Frame")
	icon.Name = "BossIcon" .. index
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(14, 12)
	icon.Position = UDim2.fromOffset(x, y)
	for row, line in sprites[index] do
		local i = 1
		while i <= #line do
			local key = line:sub(i, i)
			local j = i + 1
			while line:sub(j, j) == key do
				j += 1
			end
			if key ~= "." then
				local run = Instance.new("Frame")
				run.BorderSizePixel = 0
				run.BackgroundColor3 = Color3.fromHex(palette[key])
				run.Position = UDim2.fromOffset(i - 1, row - 1)
				run.Size = UDim2.fromOffset(j - i, 1)
				run.Parent = icon
			end
			i = j
		end
	end
	icon.Parent = parent
	return icon
end

return function(parent, index, x, y)
	local slot = Instance.new("Frame")
	slot.Name = "BossBadge"
	slot.BackgroundTransparency = 1
	slot.Position = UDim2.fromOffset(x,y)
	slot.Size = UDim2.fromOffset(20,20)
	local function layer()
		local icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Size = UDim2.fromScale(1,1)
		icon.ScaleType = Enum.ScaleType.Fit
		icon.Parent = slot
		return icon
	end
	local badge = layer()
	if picture(badge,names[index][1]) then slot.Parent=parent return slot end
	badge.ImageRectOffset = Vector2.new((index-1)*64,0)
	badge.ImageRectSize = Vector2.new(64,64)
	local fallback = badge
	if not bind(badge) then
		badge:Destroy()
		fallback = pixelIcon(slot,index,3,4)
	end
	local source = portrait(index)
	if source then
		local icon = layer()
		icon.ImageRectSize = source.ImageRectSize
		icon.ImageRectOffset = source.ImageRectOffset
		icon.Image = source.Image
		local function refresh() fallback.Visible = not icon.IsLoaded end
		icon:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
		refresh()
	end
	slot.Parent = parent
	return slot
end
