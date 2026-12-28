const Motion = require("@s/library/motion")
const Utils = require("@s/library/utils")

return function(target: GuiObject)
	const stroke = Instance.new("UIStroke")
	stroke.Name = "SearchHighlight"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Utils.MainColor()
	stroke.Thickness = 2
	stroke.Parent = target
	if Motion.Enabled() then
		stroke.Thickness = 4
		stroke.Transparency = 0.55
		Motion.Play(stroke, Motion.Enter, { Thickness = 2, Transparency = 0 })
	end

	task.delay(0.9, function()
		if not stroke.Parent then
			return
		end

		const tween = Motion.Create(stroke, Utils.Tween16, {
			Transparency = 1,
		})

		-- stylua: ignore
		tween.Completed:Once(function() stroke:Destroy() end)
		tween:Play()
	end)
end
