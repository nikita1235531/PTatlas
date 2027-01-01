local D = {}
-- Editorial ranking of tracked drops, not estimated game probabilities.
local ranks = {}
for i,name in {"Ticket","Moon Charm","Royal Jelly","Micro-Converter","Glitter","Glue","Star Jelly","Magic Bean","Marshmallow Bee","Silver Egg","Gold Egg","Diamond Egg","Star Treat","Mythic Egg","Gifted Diamond Egg","Turpentine","Gifted Mythic Egg"} do
	ranks[name]=i
end
function D.start(now,honey)
	return {started=now,balance=honey,honey=0,tickets=0,rank=0}
end
function D.sample(run,honey)
	run.honey+=math.max(0,honey-run.balance)
	run.balance=honey
end
function D.pick(run,t)
	local name=t.PriorityName
	if tostring(t.Icon):match("%d+")=="1674871631" then name="Ticket" end
	if name=="Ticket" then run.tickets+=1 end
	local rank=ranks[name] or (if t.Rare and name and name~="Token" then 1.5 else 0)
	if rank>run.rank then run.rank,run.rare=rank,name end
end
function D.finish(run,now,book)
	local row={seconds=math.max(1,math.floor(now-run.started)),honey=run.honey,tickets=run.tickets,rare=run.rare,records={}}
	local last=book.last
	for _,k in {"honey","tickets"} do
		if type(last)=="table" and type(last[k])=="number" then row[k.."Diff"]=row[k]-last[k] end
		local best=tonumber(book[k]) or 0
		if row[k]>best then
			if type(last)=="table" then table.insert(row.records,k) end
			book[k]=row[k]
		end
	end
	book.last=row
	return row
end
function D.lines(r,T,F)
	local function diff(n)
		if not n then return "—" end
		return (if n>0 then "+" elseif n<0 then "−" else "")..F(math.abs(n))
	end
	local titles={honey=T("Мёд","Honey"),tickets=T("Билеты","Tickets")}
	local records={}
	for _,k in r.records do table.insert(records,titles[k]) end
	return {
		{titles.honey,F(r.honey)},
		{titles.tickets,tostring(r.tickets)},
		{T("Редчайший по рейтингу","Rarest by ranking"),r.rare or "—"},
		{T("Новые рекорды","New records"),if #records>0 then table.concat(records,", ") else "—"},
		{T("Мёд к прошлой сессии","Honey vs previous"),diff(r.honeyDiff)},
		{T("Билеты к прошлой","Tickets vs previous"),diff(r.ticketsDiff)},
	}
end
local function esc(x)
	return (tostring(x):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"):gsub("%c"," "))
end
function D.svg(lines,time)
	local svg={[=[<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="760" viewBox="0 0 1000 760">
<defs><linearGradient id="sky" x2="1" y2="1"><stop stop-color="#131833"/><stop offset="1" stop-color="#271950"/></linearGradient><radialGradient id="halo"><stop stop-color="#6961dd" stop-opacity=".7"/><stop offset="1" stop-color="#6961dd" stop-opacity="0"/></radialGradient></defs>
<rect width="1000" height="760" rx="40" fill="url(#sky)"/><circle cx="850" cy="36" r="385" fill="url(#halo)"/>
<g fill="none" stroke="#adaaff" opacity=".48" transform="rotate(-27 855 105)"><ellipse cx="855" cy="105" rx="173" ry="50"/><ellipse cx="855" cy="105" rx="210" ry="68"/></g>
<circle cx="855" cy="105" r="48" fill="#e0deff"/><circle cx="843" cy="97" r="16" fill="#c6c2ff"/><circle cx="725" cy="127" r="8" fill="#ffda91"/>
<g font-family="DejaVu Sans, sans-serif" fill="#f3f5ff"><text x="60" y="76" font-size="24" letter-spacing="5" fill="#9fe8ff">UNIVERSE</text>
<text x="57" y="153" font-size="70" font-weight="bold">Wrapped</text>]=]}
	table.insert(svg,'<text x="62" y="205" font-size="26" fill="#c6c6ed">'..esc(time)..'</text>')
	for i,pair in lines do
		local y=220+82*i
		table.insert(svg,string.format('<path d="M60 %dH940" stroke="#494668"/><text x="60" y="%d" font-size="26" fill="#cccfee">%s</text><text x="940" y="%d" text-anchor="end" font-weight="bold" font-size="%d" fill="%s">%s</text>',y-52,y,esc(pair[1]),y,if i==1 then 42 else 27,if i==1 then "#ffdb90" else "#ffffff",esc(pair[2])))
	end
	return table.concat(svg) .. "</g></svg>"
end
return D
