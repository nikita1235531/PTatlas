-- Same 18-unit grid, weight and tint for each sidebar activity.
-- Line paths, rounded boxes and circles render without remote textures.
local glyphs={
	Farming={{9,16,9,10,5,10,2,7,2,4,5,4,9,8,9,10},{9,9,9,6,13,2,16,2,16,5,12,9,9,9},{5,16,13,16}},
	AI={{"box",4,4,10,10,2},{"box",7,7,4,4,1},{7,2,7,4},{11,2,11,4},{7,14,7,16},{11,14,11,16},{2,7,4,7},{2,11,4,11},{14,7,16,7},{14,11,16,11}},
	Combat={{9,2,16,5,15,11,13,14,9,16,5,14,3,11,2,5,9,2},{9,5,9,12},{6,8,12,8}},
	Quests={{"box",3,3,12,13,2},{"box",6,1,6,4,1},{6,10,8,12,12,8}},
	Planters={{3,9,15,9,13,16,5,16,3,9},{2,9,16,9},{9,9,9,6,6,3,3,3,5,6,9,6},{9,6,12,2,15,2,13,6,9,6}},
	Toys={{"box",2,3,14,13,3},{"dot",6,7},{"dot",9,10},{"dot",12,13}},
	Beesmas={{9,1,9,17},{2,5,16,13},{2,13,16,5},{6,3,9,6,12,3},{6,15,9,12,12,15}},
	RBC={{"box",2,5,14,10,3},{9,2,9,5},{6,9,6,11},{12,9,12,11},{7,15,11,15}},
	Economy={{2,2,2,16,16,16},{5,12,9,8,11,10,16,4},{12,4,16,4,16,8}},
	Inventory={{"box",3,5,12,11,3},{6,5,6,2,12,2,12,5},{6,14,6,10,12,10,12,14}},
	["Loot History"]={{"box",2,2,14,14,7},{9,5,9,9,12,11}},
	Hive={{9,1,16,5,16,13,9,17,2,13,2,5,9,1},{9,5,12,7,12,11,9,13,6,11,6,7,9,5}},
	["3D Map"]={{2,5,9,1,16,5,16,13,9,17,2,13,2,5},{2,5,9,9,16,5},{9,9,9,17}},
	["AI Inspector"]={{"box",2,2,11,11,6},{12,12,16,16},{5,8,7,6,9,9,11,7}},
	["Performance Inspector"]={{1,10,5,10,7,3,10,15,13,7,15,10,17,10}},
}
local function draw(icon,title)
	local paths=glyphs[title]
	if not paths then return false end
	icon.Image=""
	icon.Position=UDim2.fromOffset(8,7)
	icon.Size=UDim2.fromOffset(18,18)
	local ink={}
	local function part(x,y,w,h,angle)
		local line=Instance.new("Frame")
		line.Name="ActivityInk"
		line.AnchorPoint=Vector2.new(.5,.5)
		line.Position=UDim2.fromOffset(x,y)
		line.Size=UDim2.fromOffset(w,h)
		line.Rotation=angle or 0
		line.BorderSizePixel=0
		line.BackgroundColor3=icon.ImageColor3
		line.Interactable=false
		line.Parent=icon
		return line
	end
	for _,p in paths do
		if p[1]=="box" then
			local box=part(p[2]+p[4]/2,p[3]+p[5]/2,p[4],p[5])
			box.BackgroundTransparency=1
			local corner=Instance.new("UICorner")
			corner.CornerRadius=UDim.new(0,p[6])
			corner.Parent=box
			local stroke=Instance.new("UIStroke")
			stroke.Name="ActivityInk"
			stroke.Thickness=1.5
			stroke.Color=icon.ImageColor3
			stroke.Parent=box
			table.insert(ink,{stroke,"Color"})
		elseif p[1]=="dot" then
			table.insert(ink,{part(p[2],p[3],2,2),"BackgroundColor3"})
		else
			for i=1,#p-2,2 do
				local x,y=p[i],p[i+1]
				local dx,dy=p[i+2]-x,p[i+3]-y
				local length=math.sqrt(dx*dx+dy*dy)
				local line=part(x+dx/2,y+dy/2,length+.7,1.5,math.deg(math.atan2(dy,dx)))
				table.insert(ink,{line,"BackgroundColor3"})
			end
		end
	end
	icon:GetPropertyChangedSignal("ImageColor3"):Connect(function()
		for _,p in ink do p[1][p[2]]=icon.ImageColor3 end
	end)
	return true
end
return draw
