local fs = require("@lune/fs")
local r = require("@lune/roblox")
local cfg =
	{ hide_textures = true, potato_material = true, potato_mesh = true, potato_decals = true, potato_shadows = true }
local callbacks = {}
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
			return {
				Disconnect = function()
					self.fire = nil
				end,
			}
		end,
	}
end
local world = {
	DescendantAdded = signal(),
	DescendantRemoving = signal(),
	FindFirstChild = function(self, k)
		return self[k]
	end,
}
local function part(parent, name)
	return {
		Parent = parent,
		Name = name,
		Material = "stone",
		TextureID = "image",
		CastShadow = true,
		Reflectance = 0.1,
		Anchored = true,
		IsA = function(_, k)
			return k == "BasePart" or k == "MeshPart"
		end,
	}
end
local wall = part(world, "Wall")
local toy = part(world, "Toys")
local decal = {
	Parent = wall,
	Name = "Paint",
	Texture = "x",
	Transparency = 0.2,
	IsA = function(_, k)
		return k == "Decal"
	end,
}
function world:GetDescendants()
	return { wall, toy, decal }
end
local screen = { Parent = true, Enabled = true, Destroying = {
	Once = function(self, f)
		self.stop = f
	end,
} }
local output
local state = { SelectedTab = { Name = "Beesmas" } }
local mods = {
	["@s/core/config"] = {
		State = cfg,
		Subscribe = function(k, f)
			callbacks[k] = f
			return function() end
		end,
		GetUpdateEvent = function()
			return function(v)
				output = v
			end
		end,
		OnChange = function(k, f)
			callbacks[k] = f
		end,
	},
	["@s/features/ai/field_plot"] = { Capture = function() end },
	["@s/state"] = state,
	["@s/library/preferences"] = {
		English = function()
			return true
		end,
	},
	["@s/remotes"] = {
		Cache = function()
			return { Totals = { ToyUses = { ["Blue Gift Box"] = 1 } } }
		end,
	},
	["@s/checks/key_policy"] = { Expires = 100 },
}
local function load(name)
	local f = assert(loadstring(fs.readFile("src/features/" .. name .. ".luau")))
	setfenv(
		f,
		setmetatable({
			workspace = world,
			require = function(k)
				return assert(mods[k], k)
			end,
			Enum = r.Enum,
			task = {
				defer = function(fn)
					fn()
				end,
				spawn = function(fn)
					fn()
				end,
				wait = function()
					screen.Parent = false
				end,
			},
		}, { __index = getfenv() })
	)
	return f()
end
load("potato")(screen)
assert(wall.Material == r.Enum.Material.Plastic and wall.TextureID == "" and not wall.CastShadow)
assert(toy.Material == "stone" and decal.Transparency == 1)
local added = part(world, "Added")
world.DescendantAdded.fire(added)
assert(added.TextureID == "")
world.DescendantRemoving.fire(added)
assert(added.TextureID == "image")
wall.Reflectance = 0.5
cfg.hide_textures = false
callbacks.hide_textures()
assert(
	wall.Material == "stone"
		and wall.CastShadow
		and wall.TextureID == "image"
		and wall.Reflectance == 0.5
		and decal.Transparency == 0.2
)
assert(not world.DescendantAdded.fire)
local admin = load("admin_show")
admin(screen)
assert(not callbacks.fun_fly)
mods["@s/checks/key_policy"].Expires = 0
admin(screen)
assert(callbacks.fun_fly and callbacks.fun_stop)
wall.Position = r.Vector3.new(10, 20, 30)
toy.Position = r.Vector3.new(10, 21, 30)
toy.Name = "Rose Field"
local function gift(name)
	return {
		Name = name,
		FindFirstChild = function()
			return wall
		end,
	}
end
world.Toys = {
	GetChildren = function()
		return { gift("Blue Gift Box"), gift("Red Gift Box"), gift("Other") }
	end,
}
world.FlowerZones = {
	GetChildren = function()
		return { toy }
	end,
}
local view = load("gift_view")
for _, hide in { false, true } do
	screen.Parent = true
	cfg.gift_unopened = hide
	view({ Screen = screen, Main = { Visible = true } })
	assert(output and output:find("Rose Field") and output:find("10   20   30") and output:find("Red Gift Box"))
	assert((output:find("Blue Gift Box") ~= nil) == not hide and not output:find("Other"))
end
print("Graphics restore, streaming, permanent-only effects and gift locations passed")
local info = {}
local badge
local factory = assert(loadstring(fs.readFile("src/library/elements/bluestacks.luau")))
setfenv(
	factory,
	setmetatable({
		require = function(id)
			return mods[id]
		end,
		game = {
			GetService = function()
				return {
					GetDeviceInfo = function()
						return info
					end,
				}
			end,
		},
		Instance = {
			new = function(kind)
				local obj = { Destroying = { Once = function() end } }
				if kind == "TextLabel" then
					badge = obj
				end
				return obj
			end,
		},
		Enum = r.Enum,
		UDim = r.UDim,
		UDim2 = r.UDim2,
		Color3 = r.Color3,
		Vector2 = r.Vector2,
	}, { __index = getfenv() })
)
local setup = factory()
cfg.perf_mode = "Standard"
setup({}, {})
assert(not badge.Visible)
cfg.perf_mode = "BlueStacks"
callbacks.perf_mode()
assert(badge.Visible)
cfg.perf_mode = "Standard"
callbacks.perf_mode()
assert(not badge.Visible)
info.model = "BlueStacks 5"
setup({}, {})
assert(badge.Visible)
