-- Session-only palette shared by the sidebar, mobile button and widget fallback.
local tricolor = false
const listeners: { [() -> ()]: boolean } = {}

const function command(input: string): boolean
	const word = input:lower():match("^%s*(.-)%s*$")
	if word ~= "zov" and word ~= "mono" then return false end
	const nextMode = word == "zov"
	if tricolor ~= nextMode then
		tricolor = nextMode
		for render in listeners do render() end
	end
	return true
end

const function watch(render: () -> ())
	listeners[render] = true
	render()
	return function() listeners[render] = nil end
end

return { Command = command, Watch = watch, Active = function() return tricolor end }
