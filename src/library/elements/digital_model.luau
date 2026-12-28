-- Local geometry in studs. The screen faces +Z. One shared model for the intro and home.
const parts = {}
const function box(name: string, color: string, x: number, y: number, z: number,
	w: number, h: number, d: number, shape: string?, transparency: number?)
	table.insert(parts, {
		name = name, color = color, x = x, y = y, z = z,
		w = w, h = h, d = d, shape = shape or "Block", alpha = transparency or 0,
	})
end

box("Chassis", "FFFCEB", 0, 0, 0.13, 3, 3, 2.45)
box("Back", "13101D", 0, 0, -1.32, 2.96, 2.96, 0.47)
box("Trim", "E929EC", 0, 0, -1.06, 3.01, 3.01, 0.12)
for _, side in {-1, 1} do
	box("Wing", "86BFE6", 2.8 * side, 0.43, -0.27, 3.12, 0.14, 1.65, nil, 0.27)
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

return parts
