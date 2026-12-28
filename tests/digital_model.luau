const model = require("../src/library/elements/digital_model")
local pixels = 0
local wings = 0
local antenna = 0
-- Check the viewport bounds in both poses and during the turn towards the cursor.
const eye = vector.create(table.unpack(model.Eye))
const center = vector.create(table.unpack(model.Center))
const view = vector.normalize(-eye)
const right = vector.normalize(vector.cross(view, vector.create(0,1,0)))
const up = vector.cross(right, view)
local maximum = 0
for _, part in model.Parts do
	assert(#part.color == 6 and tonumber(part.color,16))
	assert(math.min(part.w, part.h, part.d) > 0 and part.alpha >= 0 and part.alpha < 1)
	if part.name == "Pixel" then
		pixels += 1
		assert(math.abs(part.x) < 1.16 and math.abs(part.y) < 1.16 and part.z > 1.39)
	elseif part.name == "Wing" then wings += 1
	elseif part.name == "Antenna" then antenna += 1 end
	for i = 0, 40 do
		const angle = math.rad(model.Tilt * i / 40)
		const horizontal = right * math.cos(angle) - up * math.sin(angle)
		const vertical = up * math.cos(angle) + right * math.sin(angle)
		for mask = 0, 7 do
			const w = if part.shape == "Cylinder" then part.h else part.w
			const h = if part.shape == "Cylinder" then part.w else part.h
			const corner = vector.create(
				part.x + (if bit32.btest(mask, 1) then w else -w)*0.5,
				part.y + (if bit32.btest(mask, 2) then h else -h)*0.5,
				part.z + (if bit32.btest(mask, 4) then part.d else -part.d)*0.5
			) - center - eye
			const half = vector.dot(corner,view) * math.tan(math.rad(model.FieldOfView / 2))
			-- 1.47 allows for rounding to whole pixels on the smallest card.
			const extent = math.max(math.abs(vector.dot(corner, horizontal)) / 1.47, math.abs(vector.dot(corner, vertical)))
			maximum = math.max(maximum, extent / half)
			assert(half > 0 and extent < 0.91 * half, part.name)
		end
	end
end
assert(pixels == 50 and wings == 2 and antenna == 1)
print(string.format("Digital Bee: 41 poses, at least %.1f%% padding on each side", (1 - maximum) * 50))
