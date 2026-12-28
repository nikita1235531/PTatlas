-- Missing timer data is distinct from a hidden (ready) countdown.
return function(spawn)
	local gui = spawn and spawn:FindFirstChild("TimerGui", true)
	local label = gui and gui:FindFirstChild("TimerLabel")
	if not label or not label:IsA("TextLabel") then return nil end
	return not label.Visible, label.Text
end
