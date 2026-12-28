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
local function dodge(start,enemy,velocity,zone,crab,items,now,speed,side,customRadius)
	local center,size=zone.Position,zone.Size
	local w,h=math.max(1,size.X/2-5),math.max(1,size.Z/2-5)
	local dx,dz=start.X-enemy.X,start.Z-enemy.Z
	local angle=math.atan2(dz,dx)
	local radius=if crab then 32 else 15
	radius=customRadius or radius
	local safe=if crab then 26 else 8
	local future=enemy+velocity*math.min(0.35,10/math.max(1,velocity.Magnitude))
	local best,score=nil,math.huge
	for i=0,23 do
		local turn=(i-11)*math.pi/12
		local a=angle+turn*side
		local point=Vector3.new(math.clamp(enemy.X+radius*math.cos(a),center.X-w,center.X+w),
			start.Y,math.clamp(enemy.Z+radius*math.sin(a),center.Z-h,center.Z+h))
		local length=distance(start,point)
		local cost=math.abs(turn-0.53)*6+length*0.08+math.abs(distance(point,enemy)-radius)
		cost+=math.max(0,safe-distance(point,future))*12
		cost+=math.max(0,math.min(safe,distance(start,enemy))-segment(start,point,enemy))*18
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
		if cost<score then score,best=cost,point end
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
return {Dodge=dodge,Reward=reward,Distance=distance}
