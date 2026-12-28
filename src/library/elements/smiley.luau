-- Three status faces, with shape as well as color indicating a full backpack.
const Utils = require("@s/library/utils")
return function(parent: GuiObject)
	const face = Instance.new("Frame")
	face.Name = "DigitalStatus"
	face.BorderSizePixel = 0
	face.Size = UDim2.fromOffset(15, 15)
	face.Position = UDim2.fromOffset(11, 4)
	Utils.AddCorner(face, 8)
	const outline = Utils.AddBorder(face, Utils.Text)
	outline.Thickness = 1.4
	const ink = Color3.fromHex("090C19")
	const eyes, mouth = {}, {}
	const function stroke(x: number, y: number, w: number, h: number)
		const node = Instance.new("Frame")
		node.BorderSizePixel = 0
		node.Size = UDim2.fromOffset(w, h)
		node.Position = UDim2.fromOffset(x, y)
		Utils.AddCorner(node, 1)
		node.Parent = face
		return node
	end
	for _, x in {4,9} do table.insert(eyes, stroke(x, 4, 2, 2)) end
	for i, x in {3,4,5,9,10} do
		table.insert(mouth, stroke(x, 0, if i == 3 then 5 else 2, 1.5))
	end
	face.Parent = parent
	local previous = ""
	return function(running: boolean, full: boolean)
		const mode = if full then "Full" elseif running then "Running" else "Idle"
		if mode == previous then return end
		previous = mode
		const color = if full then Color3.fromHex("FF4756") elseif running then Utils.Pink else ink
		face.BackgroundColor3 = if mode == "Idle" then Utils.Text else ink
		outline.Color = color
		for _, eye in eyes do eye.BackgroundColor3 = color end
		for i, segment in mouth do
			segment.BackgroundColor3 = color
			const dy = math.abs(i - 3)
			segment.Position = UDim2.fromOffset(segment.Position.X.Offset, if full then 8 + dy else 11 - dy)
		end
	end
end
