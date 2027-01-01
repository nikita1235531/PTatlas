local D={}
D.colors={"studio_canvas","studio_surface","studio_accent","studio_text","paint_muted","paint_outline","paint_control","paint_button","paint_hover","paint_on","paint_off","paint_knob","paint_track","paint_thumb","paint_icons","paint_gradient1","paint_gradient2","paint_success","paint_error"}
D.numbers={{"paint_angle",0,360},{"paint_radius",0,18},{"paint_width",0,4},{"paint_blend",0,100}}
function D.encode(v)
	local out={"UNI2"}
	for _,k in D.colors do table.insert(out,(v[k]:gsub("#",""):upper())) end
	for _,p in D.numbers do table.insert(out,tostring(v[p[1]])) end
	return table.concat(out,"-")
end
function D.decode(raw,defaults)
	if type(raw)~="string" or #raw>260 then return nil end
	local parts=string.split(raw,"-")
	local old=parts[1]=="UNI1"
	if not old and parts[1]~="UNI2" or #parts~=(if old then 5 else #D.colors+#D.numbers+1) then return nil end
	local out={}
	for i,k in D.colors do
		local hex=if old and i>4 then defaults[k]:gsub("#","") else parts[i+1]
		if not hex:match("^%x%x%x%x%x%x$") then return nil end
		out[k]="#"..hex:upper()
	end
	for i,p in D.numbers do
		local n=if old then defaults[p[1]] else tonumber(parts[1+#D.colors+i])
		if not n or n%1~=0 or n<p[2] or n>p[3] then return nil end
		out[p[1]]=n
	end
	return out
end
function D.contrast(a,b)
	local function luminance(hex)
		local function channel(i)
			local n=tonumber(hex:sub(i,i+1),16)/255
			return if n<=0.04045 then n/12.92 else ((n+0.055)/1.055)^2.4
		end
		return .2126*channel(2)+.7152*channel(4)+.0722*channel(6)
	end
	local x,y=luminance(a),luminance(b)
	return (math.max(x,y)+.05)/(math.min(x,y)+.05)
end
return D
