-- Only interact with the game's visible harvest action, never a generic E prompt.
local function visible(node,screen)
	while node and node~=screen do
		if node:IsA("GuiObject") and not node.Visible then return false end
		node=node.Parent
	end
	return node==screen and screen.Enabled
end

local function harvestText(node,screen)
	if not (node:IsA("TextButton") or node:IsA("TextLabel") or node:IsA("TextBox")) or not visible(node,screen) then
		return false
	end
	local text=node.Text:lower():gsub("<.->","")
	local planter=text:find("planter",1,true) or text:find("плантер",1,true)
		or text:find("Плантер",1,true) or text:find("горш",1,true)
	local collect=text:find("harvest",1,true) or text:find("collect",1,true)
		or text:find("собра",1,true) or text:find("Собра",1,true)
	return planter~=nil and collect~=nil
end

return function(services)
	local input=services.UserInputService
	if input:GetFocusedTextBox() or input:IsKeyDown(Enum.KeyCode.E) then return false,"busy" end
	local screen=services.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
	local action=screen and screen:FindFirstChild("ActivateButton",true)
	if not action or not visible(action,screen) then return false,"hidden" end
	local match=harvestText(action,screen)
	if not match then
		for _,node in action:GetDescendants() do
			if harvestText(node,screen) then match=true break end
		end
	end
	if not match then return false,"other" end
	local vim=game:GetService("VirtualInputManager")
	local key=Enum.KeyCode.E
	local function release()
		vim:SendKeyEvent(false,key,false,game)
	end
	vim:SendKeyEvent(true,key,false,game)
	-- Release independently even if the farm task is cancelled during the press.
	task.delay(0.16,function() pcall(release) end)
	return true,"pressed"
end
