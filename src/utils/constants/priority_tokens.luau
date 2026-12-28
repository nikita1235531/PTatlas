-- Share the token names and icon IDs already shipped with the two selectors.
const names: { [string]: string } = {}
const choices: { { Name: string, Icon: string } } = {}

const function add(name: string, icon: string)
	const id = icon:match("%d+")
	-- Honey and treats have a dedicated switch. Some bombs share one image.
	if not id or names[id] or id == "1472135114" or id == "2028574353" then
		return
	end
	names[id] = name
	table.insert(choices, { Name = name, Icon = "rbxassetid://" .. id })
end

for _, token in require("@s/utils/constants/duped_tokens") do
	add(token.Name, token.Icon)
end
for _, token in require("@s/utils/constants/lobs") do
	add(token.Name, token.Icon)
end
add("Dark Heat", "4097473201")
table.sort(choices, function(a, b)
	return a.Name < b.Name
end)

return {
	Choices = choices,
	Identify = function(icon: string): string?
		const id = icon:match("%d+")
		return if id then names[id] else nil
	end,
}
