-- Distances on the field are horizontal. Score the whole segment, including
-- the predicted position when a coconut lands, not just its destination.
local function distance(a,b)
	local x,z=a.X-b.X,a.Z-b.Z
	return math.sqrt(x*x+z*z)
end
local function segment(a,b,p)
	local x,z=b.X-a.X,b.Z-a.Z
	local t=math.clamp(((p.X-a.X)*x+(p.Z-a.Z)*z)/math.max(x*x+z*z,0.001),0,1)
	return distance(a:Lerp(b,t),p)
end
-- Minimum horizontal clearance and preferred orbit in studs. Apply these
-- limits at runtime as well as in the UI for profiles saved before the fix.
local orbits = {
	mondo = {min=40, default=45},
	crab = {min=26, default=32},
	snail = {min=25, default=30},
	snowbear = {min=20, default=26},
	stick_bug = {min=18, default=24},
	vicious = {min=16, default=22},
	windy = {min=14, default=20},
	king_beetle = {min=13, default=17},
	tunnel_bear = {min=12, default=16},
	commando = {min=14, default=18},
}

local function dodge(start,enemy,velocity,zone,key,items,now,speed,side,customRadius,entering)
	local center,size=zone.Position,zone.Size
	local w,h=math.max(1,size.X/2-5),math.max(1,size.Z/2-5)
	local dx,dz=start.X-enemy.X,start.Z-enemy.Z
	local angle=math.atan2(dz,dx)
	local profile=orbits[key]
	local safe=profile.min
	local radius=math.clamp(customRadius or profile.default,safe+2,55)
	local gap=distance(start,enemy)
	local retreat=gap<safe
	local drift=Vector3.new(velocity.X,0,velocity.Z)
	local lead=math.min(0.35,10/math.max(1,drift.Magnitude))
	local future=enemy+drift*lead
	-- Give ground before an approaching boss enters the minimum radius.
	local closing=math.max(0,gap-distance(start,future))
	if closing>0 then
		radius=math.max(radius,safe+2+closing)
		retreat=retreat or gap-closing<safe
	end
	local best,score,leastRisk=nil,math.huge,math.huge
	local function consider(point,turn)
		local length=distance(start,point)
		local clearance=distance(point,enemy)
		-- Never cut across the boss to reach the opposite side of the orbit.
		-- If already inside, allow only outward or tangential escape.
		if segment(start,point,enemy)+0.01<math.min(safe,gap) then return end
		if gap<safe and clearance<=gap+0.01 then return end
		if entering and clearance<safe then return end
		local fraction=math.min(1,lead*speed/math.max(length,0.01))
		local projected=start:Lerp(point,fraction)-drift*lead
		local closest=segment(start,projected,enemy)
		local risk=math.max(0,math.min(gap,safe)-closest)
		local cost=math.abs(turn-(if entering or retreat then 0 else 0.53))*6
			+length*(if entering then 1 else 0.08)+math.abs(clearance-radius)
		cost+=math.max(0,safe-distance(point,future))*12
		if retreat then cost-=distance(projected,enemy)*12 end
		for pos,drop in items.CrabCoconut do
			local left=drop.End-now
			if left>=0 then
				local landing=start:Lerp(point,math.min(1,left*speed/math.max(length,0.01)))
				cost+=math.max(0,23-distance(landing,pos))*25+math.max(0,22-distance(point,pos))*5
			end
		end
		for pos,r in items.Avoid do
			cost+=math.max(0,r+3-segment(start,point,pos))*9+math.max(0,r+3-distance(point,pos))*12
		end
		if risk<leastRisk or (risk==leastRisk and cost<score) then
			leastRisk,score,best=risk,cost,point
		end
	end
	for i=0,23 do
		local turn=(i-11)*math.pi/12
		local a=angle+turn*side
		consider(Vector3.new(math.clamp(enemy.X+radius*math.cos(a),center.X-w,center.X+w),
			start.Y,math.clamp(enemy.Z+radius*math.sin(a),center.Z-h,center.Z+h)),turn)
	end
	-- A clipped circle can miss the only safe part of a narrow field.
	if not best then
		for _,x in {-w,w} do
			for _,z in {-h,h} do
				consider(Vector3.new(center.X+x,start.Y,center.Z+z),0)
			end
		end
	end
	return best
end
local function reward(records,origin,field,scatter,since,now,position,speed,reachable)
	local selected,best=nil,math.huge
	for id,t in records do
		if t.Born and t.Born<since-2 then continue end
		if not t.Bucket1[id] or t.End<=now then continue end
		local gap=distance(t.Position,origin)
		if not (scatter and field and t.Field==field) and gap>(if scatter then 45 else 28) then continue end
		if math.abs(t.Position.Y-position.Y)>6 then continue end
		local d=distance(t.Position,position)
		if not reachable(t,d,speed,now) then continue end
		local cost=d+math.min(6,t.End-now)*1.5
		if cost<best then best,selected=cost,id end
	end
	return selected
end
return {Orbits=orbits,Dodge=dodge,Reward=reward,Distance=distance}
