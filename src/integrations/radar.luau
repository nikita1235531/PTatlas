local services=require("@s/services")
local state=require("@s/state")
local cfg=require("@s/core/config").State
local bosses={"Coconut Crab","King Beetle","Stump Snail","Tunnel Bear","Mondo Chick","Windy Bee","Vicious Bee","Snowbear","Commando Chick","Stick Bug","Cave Monster","Robo Party","Gummy Bear"}

local function scan()
	local points={}
	if not state.Root then return points end
	local origin=state.Root.Position
	local function mark(part,name,kind)
		local d=part.Position-origin
		table.insert(points,{x=math.round(d.X),z=math.round(d.Z),distance=math.round(d.Magnitude),name=name,kind=kind})
	end
	for _,p in services.Players:GetPlayers() do
		local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if p~=services.LocalPlayer and root then mark(root,if cfg.anonymous then "•" else p.Name,"player") end
	end
	for _,m in workspace.Monsters:GetChildren() do
		if not m:IsA("Model") then continue end
		local part=m.PrimaryPart or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
		local h=m:FindFirstChildOfClass("Humanoid")
		if not part or h and h.Health<=0 then continue end
		for _,name in bosses do
			if m.Name:find(name,1,true) then mark(part,name,"boss") break end
		end
	end
	table.sort(points,function(a,b) return a.distance<b.distance end)
	return points
end

local function create(screen)
	local frame=Instance.new("Frame")
	frame.Name="UniverseRadar"
	frame.Size=UDim2.fromOffset(212,248)
	frame.Position=UDim2.new(1,-228,0.2,0)
	frame.BackgroundColor3=Color3.fromRGB(14,17,25)
	frame.BackgroundTransparency=0.1
	frame.BorderSizePixel=0
	frame.Visible=false
	frame.Parent=screen
	Instance.new("UICorner",frame)
	Instance.new("UIDragDetector",frame)
	local function label(text,x,y,w,h,color)
		local t=Instance.new("TextLabel")
		t.BackgroundTransparency=1
		t.Text=text
		t.TextColor3=color or Color3.new(1,1,1)
		t.Position=UDim2.fromOffset(x,y)
		t.Size=UDim2.fromOffset(w,h)
		t.Font=Enum.Font.BuilderSansBold
		t.TextSize=12
		t.TextTruncate=Enum.TextTruncate.AtEnd
		t.Parent=frame
		return t
	end
	local title=label("",4,4,204,21)
	local footer=label("",4,220,204,23,Color3.fromRGB(255,176,99))
	for _,r in {46,92} do
		local ring=Instance.new("Frame")
		ring.Size=UDim2.fromOffset(r*2,r*2)
		ring.Position=UDim2.fromOffset(106-r,122-r)
		ring.BackgroundTransparency=1
		ring.Parent=frame
		Instance.new("UICorner",ring).CornerRadius=UDim.new(1,0)
		Instance.new("UIStroke",ring).Color=Color3.fromRGB(61,74,95)
	end
	label("◆",96,112,20,20)
	local pool={}
	return function(points)
		frame.Visible=cfg.live_map or cfg.live_boss
		if not frame.Visible then return end
		local n,players,targets=0,0,0
		local range=cfg.live_range or 450
		local nearest
		for _,p in points do
			local boss=p.kind=="boss"
			if boss and cfg.live_boss then targets+=1 nearest=nearest or p
			elseif not boss and cfg.live_map then players+=1
			else continue end
			local d=math.sqrt(p.x*p.x+p.z*p.z)
			if not boss and d>range then continue end
			n+=1
			local k=87/math.max(range,d)
			local x,y=106+p.x*k,122+p.z*k
			local t=pool[n]
			if not t then
				t=label("",0,0,14,14)
				t.TextSize=15
				pool[n]=t
			end
			t.Visible=true
			t.Position=UDim2.fromOffset(x-7,y-7)
			t.Text=if boss then "◆" else "●"
			t.TextColor3=if boss then Color3.fromRGB(255,156,62) elseif p.friend then Color3.fromRGB(176,251,103) else Color3.fromRGB(94,216,255)
		end
		for i=n+1,#pool do pool[i].Visible=false end
		title.Text=`● {players}    ◆ {targets}    ·    {range} stud`
		footer.Text=if nearest then `{nearest.name} · {nearest.distance}` else "Universe"
	end
end
return {Scan=scan,Create=create}
