-- Tiny local sprites, one frame per horizontal run. No asset downloads or timers.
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
return function(parent, index, x, y)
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
