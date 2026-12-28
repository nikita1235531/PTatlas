local rows = {}
local total = 0

local function record(source, message)
	total += 1
	local text = tostring(message):sub(1, 512):gsub("%s+", " ")
	local row = rows[1]
	if not row or row.source ~= source or row.text ~= text then
		row = {source = source, text = text, count = 0}
		table.insert(rows, 1, row)
		rows[31] = nil
	end
	row.count += 1
	row.time = os.date("%H:%M:%S")
end

local function line(index)
	local row = rows[index]
	if not row then return "" end
	return `{row.time}  {row.source} ×{row.count}  {row.text}`
end

return {
	Record = record,
	Line = line,
	Count = function() return total end,
	Clear = function() table.clear(rows) total = 0 end,
}
