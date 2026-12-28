-- Local geometry in studs. The screen faces +Z. One shared model for the intro and home.
const parts = {}
const function box(name: string, color: string, x: number, y: number, z: number,
	w: number, h: number, d: number, shape: string?, transparency: number?)
	table.insert(parts, {
		name = name, color = color, x = x, y = y, z = z,
		w = w, h = h, d = d, shape = shape or "Block", alpha = transparency or 0,
	})
end

-- Keep the dark rear housing behind the pale faceplate, with a recessed pink seam.
box("Chassis", "FFFCEB", 0, 0, 0.285, 3, 3, 2.14)
box("Collar", "A6A399", 0, 0, -0.99, 2.98, 2.98, 0.41)
box("Trim", "F012ED", 0, 0, -1.32, 2.92, 3.02, 0.25)
box("Back", "0C0816", 0, 0, -2.02, 2.96, 2.96, 1.15)
for _, side in {-1, 1} do
	box("Wing", "6E9AB8", 3.2 * side, 0.4, -0.4, 3.4, 0.18, 2.1, nil, 0.23)
end
box("Socket", "838676", 0, 1.58, 0, 0.17, 0.72, 0.72, "Cylinder")
box("Stem", "929788", 0, 1.84, 0, 0.47, 0.17, 0.17, "Cylinder")
box("Antenna", "FF15F6", 0, 2.26, 0, 0.72, 0.72, 0.72, "Ball")
box("Screen", "1611D0", 0, 0, 1.37, 2.32, 2.32, 0.045)

const bitmap = {
	".##......##.",
	"####....####",
	"####....####",
	".##......##.",
	"............",
	"............",
	"............",
	"##........##",
	"###......###",
	".##########.",
	"...######...",
}
for row, line in bitmap do
	for col = 1, #line do
		if line:sub(col, col) == "#" then
			box("Pixel", "DCFAFF", (col - 6.5) * 0.155, (6 - row) * 0.147, 1.401, 0.131, 0.125, 0.025)
		end
	end
end

return {
	Parts = parts,
	-- Aim slightly toward the near wing to offset perspective.
	Center = {-0.65, 0.35, -0.2},
	Eye = {-11, 5, 16},
	FieldOfView = 19.5,
	Tilt = 17,
	Hover = {
		Screen = "0C4F22",
		Pixel = "C3FF6B",
		Antenna = "89EF00",
		Chassis = "FFF2BA",
		Wing = "435A6B",
		Trim = "FF16ED",
	},
}
