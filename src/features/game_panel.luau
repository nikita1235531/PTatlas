local Services=require("@s/services")
local clean=require("@s/features/challenge_policy").Clean
local function visible(node)
	while node do
		if node:IsA("GuiObject") and not node.Visible then return false end
		if node:IsA("ScreenGui") then return node.Enabled end
		node=node.Parent
	end
	return false
end
local cached=setmetatable({},{__mode="v"})
local function find(names)
	local screen=Services.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
	if not screen then return end
	for _,name in names do
		local obj=cached[name]
		if not obj or not obj:IsDescendantOf(screen) then
			obj=screen:FindFirstChild(name,true)
			cached[name]=obj
		end
		if obj and obj:IsA("GuiObject") and visible(obj) then return obj end
	end
end
local function labels(root)
	local result={}
	for _,node in root:GetDescendants() do
		if (node:IsA("TextLabel") or node:IsA("TextButton")) and visible(node) and node.Text~="" then
			table.insert(result,clean(node.Text))
		end
	end
	return result
end
local function buttons(root)
	local result={}
	for _,node in root:GetDescendants() do
		if node:IsA("TextButton") and node.Active and visible(node) then result[node]=clean(node.Text) end
	end
	return result
end
local function click(button)
	if not button or not button.Active or not visible(button) or Services.UserInputService:GetFocusedTextBox() then return false end
	if type(firesignal)~="function" then return false end
	return pcall(firesignal,button.MouseButton1Click)
end
local function exact(root,words)
	local target
	for node,text in buttons(root) do
		if table.find(words,text) then
			if target then return false end
			target=node
		end
	end
	return click(target)
end
return {Find=find,Visible=visible,Labels=labels,Buttons=buttons,Click=click,Exact=exact}
