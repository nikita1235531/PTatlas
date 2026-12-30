-- Twemoji graphics © Twitter and contributors, CC BY 4.0, see THIRD_PARTY.md.
local icons="https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72/"
local avatar=icons.."1f41d.png"
local colors={Standard=0xE2E6EF,Blue=0x6BE3FF,Red=0xFF8590,Gummy=0x32C99D,["Ultra Black"]=0xAAAAAA}
local blocks={"▁","▂","▃","▄","▅","▆","▇","█"}

local function address(raw)
	if type(raw)~="string" then return nil end
	local url=raw:match("^%s*(.-)%s*$")
	if #url>300 then return nil end
	local id,token=url:match("^https://discord%.com/api/webhooks/(%d+)/([%w_%.%-]+)$")
	if id and #id>=15 and #id<=22 and #token>=30 and not token:find("..",1,true) then return url end
	return nil
end

local function graph(values)
	local peak=0
	for _,v in values do peak=math.max(peak,v) end
	local line={}
	for _,v in values do
		table.insert(line,blocks[1+math.floor(7*v/math.max(1,peak))])
	end
	return table.concat(line)
end

local function card(title,theme,fields,detail,stamp)
	local embed={
		title=title,color=colors[theme] or colors.Standard,
		footer={text="UNIVERSE  /  DIGITAL BEE"},
		timestamp=os.date("!%Y-%m-%dT%H:%M:%SZ",stamp),
	}
	if detail and detail~="" then embed.description=detail end
	if fields and #fields>0 then embed.fields=fields end
	return {username="Universe",avatar_url=avatar,allowed_mentions={parse={}},embeds={embed}}
end
return {Address=address,Graph=graph,Card=card,HoneyIcon=icons.."1f36f.png"}
