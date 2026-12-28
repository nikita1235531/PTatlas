--[[
Copyright (C) 2026 Chris12089
Modified for PTatlas on 2026-12-28 (interface, search and motion).
SPDX-License-Identifier: AGPL-3.0-only
Licensed strictly under GNU AGPL version 3 (no later version).
Provided without warranty; see LICENSE.
]]
local a={cache={}}do do local function b()

const function c(d)
	const e = game:GetService(d)
	return if cloneref then cloneref(e) else e
end

const d = (c"Players")
const e = (c"RunService")

const function f(g, h)
const i = h or 2
	const j = os.clock() + i

while g() do

if os.clock() >= j then return false end
		e.Heartbeat:Wait()
	end

return true
end

return {
	WaitWhile = f,
	Players = d,
	RunService = e,

LocalPlayer = (d.LocalPlayer ) ,
	ReplicatedStorage = (c"ReplicatedStorage"),
	ReplicatedFirst = (c"ReplicatedFirst"),

CoreGui = (c"CoreGui"),
	TweenService = (c"TweenService"),
	TextService = (c"TextService"),

StarterGui = (c"StarterGui"),
	GuiService = (c"GuiService"),

VirtualUser = (c"VirtualUser"),
	UserInputService = (c"UserInputService"),
	HttpService = (c"HttpService"),
	TeleportService = (c"TeleportService"),
	Lighting = (c"Lighting"),
}
end a.a=function()local c=a.cache.a if not c then c={c=b()}a.cache.a=c end return c.c end end do local function b()

return true end a.b=function()local c=a.cache.b if not c then c={c=b()}a.cache.b=c end return c.c end end do local function b()

const c = 2
const d= {
	"return function(__renv, __func, ...)",
	"\tsetfenv(0, __renv)",
	`\tlocal function l{c}(...) return __func(...) end`,
}
for e = c - 1, 1, -1 do
	d[#d + 1] = `\tlocal function l{e}(...) return l{e + 1}(...) end`
end
d[#d + 1] = "\treturn l1(...)"
d[#d + 1] = "end"

const e = table.concat(d, "\n")
local f = setmetatable({}, { __mode = "k" })

local function g(h, i)
	local j = h:GetFullName()
	local k, l= pcall(getsenv, h)

if not k or type(l) ~= "table" then
		l = setmetatable({ script = h }, { __index = i, __newindex = i })
	end

local m, n = loadstring(e, `={j}`)
	if not m then
		error(`synthetic sentinel build failed: {n}`, 2)
	end

setfenv(m, l)
	return (m )()
end

return function(h, i, ...)local _=
type(h) == "function", `invalid argument #1 to 'secure_call' (function expected, got {typeof(h)})`local _=

debug.info(h, "s") ~= "[C]"local _=

typeof(i) == "Instance" and i:IsA"LuaSourceContainer",
`invalid argument #2 to 'secure_call' (LuaSourceContainer expected, got {typeof(i)})`

local j= getthreadidentity()
	local k= getrenv()
	local l = f[i]

if not l then
		l = g(i, k)
		f[i] = l
	end

local m = l
	local n= debug.getupvalues(h)

for o = 1, #n do
		local p = n[o]
		if typeof(p) == "Instance" and p:IsA"LuaSourceContainer"then
			debug.setupvalue(h, o, i)
		end
	end

local o, p = pcall(getfenv, 0)
	setthreadidentity(2)

local q = table.pack(...)
	local r = table.pack(pcall(m, k, h, table.unpack(q, 1, q.n)))
	setthreadidentity(j)

if o then
		pcall(setfenv, 0, p)
	end

for s = 1, #n do
		debug.setupvalue(h, s, n[s])
	end

if not r[1] then
		error(r[2], 2)
	end
	return table.unpack(r, 2, r.n)
end
end a.c=function()local c=a.cache.c if not c then c={c=b()}a.cache.c=c end return c.c end end do local function b()a.b()

const d = a.a()
const e = a.c()

const f = game:GetService"ReplicatedStorage"
const g = f.Activatables
const h = f.LocalAnimation

const i = f.Events
const j = require(i).ClientCall

const k = require(f.ClientStatCache)
const l = require(f.StatTools)

const m = require(f.Gui.TileDisplay.BuffTile)
const n = require(f.ClientMonsterTools)
const o = require(f.LocalPlanters).CheckForNearbyHarvestablePlanters
const p = d.ReplicatedFirst.IsBeesmas.Value

const q = require(f.CameraTools)
const r = require(f.LocalFlyingEntity).new

const s = require(f.Quests)
const t = require(f.NPCs)
const u = {}

const v = {
	Hives = require(g.Hives),
	NPCs = require(g.NPCs),
	Shops = require(g.Shops),
	Toys = require(g.Toys),
}

const w= function(w, x, ...)
const y = if x then "ButtonText" else "ButtonEffect"
	return e(v[w][y], g, ...)
end

const function x()
return debug.getupvalue(k.Get, 1)
end

const y= (setmetatable({}, {
	__index = function(y, z)
		return function(A, ...)
const B = (l )[z]
			return e(B, f.ClientStatCache, A or x(), ...)
		end
	end,
}) )

const z= (setmetatable({}, {
	__index = function(z, A)
		return function(...)
return e(j, f.ClientStatTools, A, ...)
		end
	end,
}) )

const A = debug.getupvalue(m.GetBuffTile, 1).TilesByTag
const B = debug.getupvalue(m.GetBuffTile, 2).TilesByTag

const function C(D, E)
if E then
		const F = B[D]
		if F then
			return F.TimerStart, F.Combo
		end
	else
		const F = A[D]
		if F then
			return F.TimerStart, F.Combo
		end
	end
	return nil, nil
end

const function D(E)
return A[E]
end

const function E()
return q.PlayerFrozen
end

const function F(G, H)
local I = u[G]
	if not I then
		const J = workspace.Toys:FindFirstChild(G)
		const K = if J then J:FindFirstChild"HideRequirements"else nil

if K then
			const L = (require(K) )

I = L
			u[G] = L
		end
	end

if I then
		return y.CheckReqs(H, I)
	end
	return false
end

const function G(H)
const I = e(
		n.GetSpawnerCooldown,
		f.ClientScripts.Listeners.MonsterListener,
		H
	)

if not I then
		return false
	end

const J = x().MonsterTimes[H]
	const K = workspace:GetServerTimeNow()
	return type(J) ~= "number" or K - J > I
end

const function H(
	I,
	J,
	K,
	L
)
return e(
		s.GetProgression,
		f.Quests,
		s.GetProgression,
		I,
		J,
		K,
		L
	)
end

const function I(J, K)
return e(t.GetNextEventPhase, f.NPCs, J, K)
end

const function J(K)
return e(t.ResolveOverrideEvent, f.NPCs, K)
end

const function K(
	L,
	M,
	N,
	O
)
return e(r, f.LocalFlyingEntity, L, M, N, O)
end

return {
	SecureCall = e,
	IsBeesmas = p,
	Events = i,

Button = w,
	Cache = x,
	StatTools = y,
	Event = z,

GetBuffInfo = C,
	GetBuffTile = D,

IsPlayerFrozen = E,
	IsGateOpen = F,
	IsMobReady = G,

LocalAnimation = h,
	CreateLocalFlyingEntity = K,
	FlyingEntitiesByID = debug.getupvalue(require(f.LocalFlyingEntity).new, 1),

LocalPlanters = o,

ClickManager = f.ClickManager,
	LocalCollect = require(f.Collectors.LocalCollect),

CameraTools = require(f.CameraTools),

CameraCutScenes = require(f.CameraTools.CameraCutScenes).ZoomDisplay,

MemoryMatchManager = require(f.MemoryMatchManager).SetActiveGame,
	MemoryMatchGameTypes = require(f.MemoryMatchGameTypes),

StickerTypes = (debug.getupvalue(require(f.Stickers.StickerTypes).GetTypes, 1) ),

StickerPrinterAnimator = require(f.Stickers.StickerPrinters.StickerPrinterAnimator),

Collectors = (debug.getupvalue(require(f.Collectors).Get, 1) ),
	NPCData = (debug.getupvalue(t.Get, 1) ),
	QuestData = (debug.getupvalue(s.Get, 1) ),

GetNextEventPhase = I,
	ResolveOverrideEvent = J,
	QuestProgress = H,

LocalBees = ((require(h.LocalBees) )).UpdateAppearance,
	UpdateFieldBoostParticles = require(f.LocalFlowerTools).UpdateFieldBoostParticles,
}
end a.d=function()local c=a.cache.d if not c then c={c=b()}a.cache.d=c end return c.c end end do local function b()
const c= {}

const function d(e, f)
	const g = c[e]
	c[e] = f

if g then
		pcall(g.Disconnect, g)
	end
end

const function e(f)
return c[f]
end

const function f(g)
	const h = c[g]
	if h then
		pcall(h.Disconnect, h)
		c[g] = nil
	end
end

const function g()
	for h in c do
		f(h)
	end
end

return {
	Add = d,
	Get = e,
	Disconnect = f,
	DisconnectAll = g,
}
end a.e=function()local c=a.cache.e if not c then c={c=b()}a.cache.e=c end return c.c end end do local function b()a.b()

const d = a.a()
.LocalPlayer
const e = a.e()

const f = d.Character or (d.CharacterAdded:Wait() )
const g = (f:WaitForChild"Humanoid")
const h = (f:WaitForChild"HumanoidRootPart")

const i= {
	Context = {},
	Active = true,
	Bees = 0,

Character = f,
	Humanoid = g,
	Root = h,

ActiveConfig = "default",
	SelectedConfig = "default",
	SelectedProfile = {
		UserId = tostring(d.UserId),
		Username = d.Name,
		Autoload = "default",
	},
}

const function j()
	i.SprinklersField = nil
	i.Context.Cancelled = true
end

const function k(l)
	const m = (l:WaitForChild"Humanoid")
const n = (l:WaitForChild"HumanoidRootPart")
e.Add("died", m.Died:Connect(j))

i.Character = l
	i.Humanoid = m
	i.Root = n
end

e.Add("died", g.Died:Connect(j))
e.Add("character", d.CharacterAdded:Connect(k))
return i
end a.f=function()local c=a.cache.f if not c then c={c=b()}a.cache.f=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = d.Context

const f= {}
const g= {}
const h= {}

const i= {}
local j = 0

const function k(l, m, n, o)
local p = 1

while p <= n do
		const q = bit32.rshift(p + n, 1)
		const r = l[q].Priority

if r < m or (o and r == m) then
			p = q + 1
		else
			n = q - 1
		end
	end

return p
end

const function l(
	m,
	n,
	o,
	p,
	q
)
	const r = if o then g else f
	const s = q or (j + 2)

i[m] = s
	j = s

const t = {
		Name = m,
		SkipConditions = p,
		Priority = s,
		FN = n,
	}

const u = #r
	if u == 0 or r[u].Priority <= s then
		r[u + 1] = t
		return
	end

const v = k(r, s, u - 1, true)
	table.insert(r, v, t)
end

const function m(n, o)

const p = i[n]
	if not p then return end

i[n] = nil
	const q= if o then g else f
	const r = k(q, p, #q, false)

for s = r, #q do
		const t = q[s]
		if t.Priority ~= p then
			break
		end

if t.Name == n then
			table.remove(q, s)
			break
		end
	end
end

const function n(o, p, q, r, s)
	if s then
		h[o] = p or nil
	end

if not q or e[r] then
		return
	end

local t
if p then
		const u = i[o]
		t = if u then u <= q.Priority else nil
	else
		t = q.Name == o and i[o] == q.Priority
	end

if t then
		e[r] = true
	end
end

const function o(p)
	const q = d.Task1
	const r = i[p]

if q and r and r < q.Priority then
		e.Cancelled = true
	end
end

const function p(q)
	const r = d.Task2
	const s = i[q]

if r and s and not e.Avoid and s < (e.Priority or r.Priority) then
		e.Cancelled2 = true
	end
end

return {
	Queue = f,
	Fallback = g,
	EnabledTasks = h,
	Priorities = i,

Add = l,
	Remove = m,
	Cancel = n,
	CancelTask1 = o,
	CancelTask2 = p,
}
end a.g=function()local c=a.cache.g if not c then c={c=b()}a.cache.g=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = a.a()
.HttpService

const f= {}
const g= {}
const h= {}
const i= {}
const j= {}

const function k(l, m)
if l == m then
		return true
	end

if type(l) ~= "table" or type(m) ~= "table" then
		return false
	end

for n, o in l do
		if m[n] ~= o then
			return false
		end
	end

for n in m do
		if l[n] == nil then
			return false
		end
	end
	return true
end

const function l(m, n, o, p)
const q = math.clamp(m, n, o)
	const r = if p then math.floor(q / p + 0.5) * p else math.floor(q)
	return math.clamp(r, n, o)
end

const function m(n)
	for o, p in n do
		const q= {}

for r, s in p.Children do
			if s.Kind == "navbar" then
				for t, u in s.Children do
					table.insert(q, u)
				end
			else
				table.insert(q, s)
			end
		end

for r, s in q do
			if not s.Children then
				continue
			end

for t, u in s.Children do
				local v
local w

if u.Kind == "slider" then
					v = u.ID
					h[v] = u

const x = u.Default or u.Min
					const y = if u.Options then u.Options.Step else nil
					w = l(x, u.Min, u.Max, y)
				elseif u.Kind == "dropdown" then
					v = u.ID
					w = u.Default

if w == nil and u.Options and (u.Options.Multiple or u.Options.Blacklist) then
						w = {}
					end
				elseif u.Kind == "switch" or u.Kind == "textbox" or u.Kind == "colorpicker" then
					v = u.ID
					w = u.Default
				else
					continue
				end

if w ~= nil then
local _=g[v] == nil
f[v] = w
					g[v] = w
				end
			end
		end
	end
end

const function n()
	const o = {}

for p, q in g do
		const r = f[p]

if not k(r, q) then
			o[p] = r
		end
	end

return e:JSONEncode(o)
end

const function o(p, q)
const r, s = pcall(function()

if not isfolder"atlas"then makefolder"atlas"end
		writefile(`atlas/{p}.json`, q or n())
	end)

return r, if r then nil else tostring(s)
end

local p
local q = false

const function r(s, t)
if p then
		task.cancel(p)
		p = nil
	end

if s then

q = q or t == true
		if not q then return true, nil end

const u, v = o(d.ActiveConfig)
		if not u then return false, v end
		q = false
	else
		q = true
		p = task.delay(1, function()
			p = nil
			const u, v = r(true)

if not u and v then
				const w = d.Notify
				if w then
					w("Failed to save config", v, { Type = "error" })
				else
					warn(`Failed to save config: {v}`)
				end
			end
		end)
	end

return true, nil
end

const function s(t, u, v, w)

const x = i[t]
	if not x then return end

const y, z = pcall(x, u, v, w)

if not y then
		const A = d.Notify
		if A then
			A(`Action Failed: {t}`, tostring(z), { Type = "error" })
		else
			warn(`Config action failed for {t}: {z}`)
		end
	end
end

const function t(u, v, w)
	s(u, v, w)
end

const function u(v, w, x)
	s(v, w, x, true)
end

const function v(w, x, y)
const z = f[w]
	if k(z, x) then
		return false
	end

f[w] = x
	const A = j[w]

if A then

const B = A.Update
		if B then B(x) end

for C, D in A.Listeners do
			D(x)
		end
	end

if not y then
		t(w, x, z)

if g[w] ~= nil then
			r()
		end
	end
	return true
end

const function w(x)
const y = j[x]
	return y and y.Update
end

const function x(y)
local z = j[y]
	if z then
		return z
	else
		const A= { Listeners = {} }
		j[y] = A
		return A
	end
end

const function y(z, A, B)
	const C = x(A)
	C.Update = B

z.Destroying:Once(function()
		C.Update = nil
	end)
end

const function z(A, B)
	i[A] = B
end

const function A(B, C)
	const D = x(B).Listeners
	table.insert(D, C)

return function()
		const E = table.find(D, C)
		if E then
			table.remove(D, E)
		end
	end
end

return {
	State = f ,
	Values = f,
	Defaults = g,
	Sliders = h,
	Events = j,

GenerateDefaults = m,
	GetSliderValue = l,
	SaveConfig = r,
	WriteConfig = o,
	Export = n,

RunAction = t,
	RunLoadedAction = u,
	Set = v,

GetUpdateEvent = w,
	GetEvents = x,
	BindUpdate = y,
	OnChange = z,
	Subscribe = A,
}
end a.h=function()local c=a.cache.h if not c then c={c=b()}a.cache.h=c end return c.c end end do local function b()
const c = a.f()
const d = a.d()

const e = workspace.FlowerZones
const f= {}

const g

= {}

const h= {}
const i= {}
const j= {}
const k= {}

const l = Vector3.new(-5, 0, -5)
const m= {
	["Ant Field"] = Vector3.new(1, 0, 9),
	["Bamboo Field"] = Vector3.new(-11, 0, -13),
	["Clover Field"] = Vector3.new(-10, 0, -10),
	["Coconut Field"] = Vector3.new(-10, 0, -10),
	["Dandelion Field"] = Vector3.new(-10, 0, -10),
	["Mountain Top Field"] = Vector3.new(-10, 0, -10),
	["Mushroom Field"] = Vector3.new(-10, 0, -10),
	["Pine Tree Forest"] = Vector3.new(-10, 0, -10),
	["Pineapple Patch"] = Vector3.new(-10, 0, -10),
	["Pumpkin Patch"] = Vector3.new(-10, 0, -10),
	["Rose Field"] = Vector3.new(-10, 0, -10),
	["Spider Field"] = Vector3.new(-10, 0, -10),
	["Strawberry Field"] = Vector3.new(-10, 0, -10),
	["Stump Field"] = Vector3.new(-25, 0, -25),
	["Sunflower Field"] = Vector3.new(-10, 0, -10),
}

const n = Vector3.new(5, 100, 5)
const o= {
	["Clover Field"] = Vector3.new(0, 100, 5),
	["Blue Flower Field"] = Vector3.new(5, 100, 0),
	["Stump Field"] = Vector3.new(-5, 100, -5),
	["Pepper Patch"] = Vector3.new(5, 100, 15),
}

const p= {
	["Clover Field"] = true,
	["Cactus Field"] = true,
	["Mountain Top Field"] = true,
}

const q = {
	{ req = 0, fields = { "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" } },
	{ req = 5, fields = { "Bamboo Field", "Spider Field", "Strawberry Field" } },
	{ req = 10, fields = { "Pineapple Patch", "Stump Field" } },
	{ req = 15, fields = { "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" } },
	{ req = 25, fields = { "Mountain Top Field" } },
	{ req = 35, fields = { "Coconut Field", "Pepper Patch" } },
}

const function r(s, t, u)
	const v = m[s] or l
	const w = e[s]
	const x = w.Size

c.Field = w
	c.FieldPosition = w.Position
	c.FieldName = s
	c.FieldSize = Vector3.new(x.X + v.X, 0, x.Z + v.Z)

if t then
		c.FarmingField = w
		c.FarmingFieldName = s
	end
end

const function s(t)
const u, v, w = t.X, t.Y, t.Z
	for x, y in g do
		const z, A = y.min, y.max
		if u >= z.X and u <= A.X and v >= z.Y and v <= A.Y and w >= z.Z and w <= A.Z then
			return y.name
		end
	end
	return nil
end

const function t()
	table.clear(g)
	table.clear(h)

table.clear(i)
	table.clear(j)
	table.clear(k)

const u = d.StatTools.CountBees() or 0
	c.Bees = u

for v, w in q do
		table.move(w.fields, 1, #w.fields, #h + 1, h)
		const x = w.req

if u < x then
			break
		end

for y, z in w.fields do
			f[z] = true

if not p[z] then
				const A= e[z]:FindFirstChild"ColorGroup"
const B = if A then A.Value else nil

if B == "Blue" then
					table.insert(i, z)
				elseif B == "Red" then
					table.insert(j, z)
				else
					table.insert(k, z)
				end
			end
		end
	end

for v in f do
		const w = e[v]
		const x = w.Size * 0.5 + (o[v] or n)
		const y = w.Position

table.insert(g, {
			name = v,
			min = y - x,
			max = y + x,
		})
	end
end

return {
	FieldSearch = g,
	FieldNames = f,
	AllFields = h,

Set = r,
	Find = s,
	Load = t,

List = function() return f end,
	ListBlue = function() return i end,
	ListRed = function() return j end,
	ListWhite = function() return k end,
}
end a.i=function()local c=a.cache.i if not c then c={c=b()}a.cache.i=c end return c.c end end do local function b()

return nil
end a.j=function()local c=a.cache.j if not c then c={c=b()}a.cache.j=c end return c.c end end do local function b()a.b()

return function(d)
	d.Balloon = {}
end
end a.k=function()local c=a.cache.k if not c then c={c=b()}a.cache.k=c end return c.c end end do local function b()a.b()

return function(d)
	d.Bloom = {}
end
end a.l=function()local c=a.cache.l if not c then c={c=b()}a.cache.l=c end return c.c end end do local function b()a.b()

return function(d)
	d.Cloud = {}
end
end a.m=function()local c=a.cache.m if not c then c={c=b()}a.cache.m=c end return c.c end end do local function b()a.b()

return function(d)
	d.DupedIdMap = {}
	d.DupedTokens = {}
	d.DupedBear = {}
	d.DupedSmiley = {}
end
end a.n=function()local c=a.cache.n if not c then c={c=b()}a.cache.n=c end return c.c end end do local function b()a.b()

return function(d)
	d.Leaves = {}
	d.Sparkles = {}
	d.AntFire = {}
end
end a.o=function()local c=a.cache.o if not c then c={c=b()}a.cache.o=c end return c.c end end do local function b()a.b()

return function(d)
	d.Mark = {}
	d.PreciseMark = {}
end
end a.p=function()local c=a.cache.p if not c then c={c=b()}a.cache.p=c end return c.c end end do local function b()a.b()

return function(d)
	d.KillTime = {}
	d.Mob = {}

d.Aphid = {}
	d.StickBug = {}
	d.Snowbear = {}
	d.WindyMob = {}
	d.Commando = {}
end
end a.q=function()local c=a.cache.q if not c then c={c=b()}a.cache.q=c end return c.c end end do local function b()a.b()

return function(d)
	d.Avoid = {}

d.Shower = {}
	d.Lob = {}
	d.Bubble = {}
	d.CogSaw = {}
	d.Flame = {}

d.CrabCoconut = {}
	d.ComboCoconut = {}
	d.Coconut = {}

d.Precise = {}
	d.PreciseGroup = {}
	d.PreciseCollected = {}

d.Guiding = {}
	d.Fuzzbomb = {}
end
end a.r=function()local c=a.cache.r if not c then c={c=b()}a.cache.r=c end return c.c end end do local function b()a.b()

const function d()
return (setmetatable({}, { __mode = "v" }) )
end

return function(e)
	e.RbcMobsIdToBucket = d()
	e.GoldCog = d()

e.Cog = d()
	e.CogTurret = d()
	e.Mech = d()
	e.MegaMech = d()

e.PartyCog = d()
	e.PartyCogTurret = d()
	e.PartyMech = d()
	e.PartyMegaMech = d()
end
end a.s=function()local c=a.cache.s if not c then c={c=b()}a.cache.s=c end return c.c end end do local function b()a.b()

return function(d)
	d.Sprout = {}
end
end a.t=function()local c=a.cache.t if not c then c={c=b()}a.cache.t=c end return c.c end end do local function b()a.b()

const function d()
return {
		Token = {},
		PriorityToken = {},
		PriorityTokenLoot = {},
		TreatToken = {},
		TokenLink = {},

BuffToken = {},
		Petal = {},
	}
end

return function(e)
	const f = { None = d() }
	for g, h in workspace.FlowerZones:GetChildren() do
		f[h.Name] = d()
	end

e.Field = f
	e.TokensIdMap = {}
	e.Rare = {}
end
end a.u=function()local c=a.cache.u if not c then c={c=b()}a.cache.u=c end return c.c end end do local function b()a.b()

const d= (setmetatable({}, { __mode = "k" }) )

const e= {}

const f = {
a.j(),
a.k(),
a.l(),
a.m(),
a.n(),
a.o(),
a.p(),
a.q(),
a.r(),
a.s(),
a.t(),
a.u(),
}

for g, h in f do
	h(e)
end

return {
	Items = e,
	List = d,
}
end a.v=function()local c=a.cache.v if not c then c={c=b()}a.cache.v=c end return c.c end end do local function b()a.b()

const d = a.h().State
const e = a.i()
.FieldNames
const f = a.v().Items

const g = a.c()
const h = a.a()
.ReplicatedStorage

const i = a.d()
const j = i.Cache

const k = 0.25
local l = 0

const m= {
	List = {},
	Priority = {},
	Planters = {},
	Puffshrooms = {},
	Tasks = {},
}

const function n(o, p)
	return o == "Black Bear" and not p and d.quest_blackbear
		or o == "Mother Bear" and d.quest_motherbear
		or o == "Panda Bear" and d.quest_pandabear
		or o == "Science Bear" and d.quest_sciencebear
		or o == "Dapper Bear" and d.quest_dapperbear
		or o == "Onett" and d.quest_onett
		or o == "Spirit Bear" and d.quest_spiritbear
		or o == "Black Bear" and p and d.quest_blackbear2
		or o == "Brown Bear" and d.quest_brownbear
		or o == "Bucko Bee" and d.quest_buckobee
		or o == "Riley Bee" and d.quest_rileybee
		or o == "Honey Bee" and d.quest_honeybee
		or o == "Polar Bear" and d.quest_polarbear

or string.find(o, "Gummy Bear", 1, true) and d.quest_gummybear
		or string.find(o, "Bee Bear", 1, true) and d.quest_beebear
end

const function o(p)
if p.Type == "Collect Pollen" then
		if p.Zone == "Ant Field" then
			return d.quest_ants and "Ant" or nil
		else
			return if d.quest_pollen then "Farm" else nil
		end
	elseif p.Type == "Collect Goo" then
		if p.Zone == "Ant Field" then
			return d.quest_ants and "Ant" or nil
		else
			return if d.quest_goo then "Goo" else nil
		end
	elseif p.Type == "Defeat Monsters" then
		if string.find(p.MonsterType, "Ant", 1, true) then
			return d.quest_ants and "Ant" or nil
		else
			return if d.quest_mobs then "Mob" else nil
		end
	elseif p.Type == "Collect Tokens" then
		if d.quest_duped_tokens and p.Tag == "Duped Ability" then
			return "Duped"
		elseif d.quest_rage_tokens and p.Tag == "Rage" then
			return "Rage"
		elseif d.quest_planters and p.Tag and string.find(p.Tag, "Planter", 1, true) then
			return "Planter Tokens"
		end
	elseif p.Type == "Use Toy" then
		return if d.quest_toys then "Toy" else nil
	elseif p.Type == "Match Pairs" then
		return if d.quest_memory_match then "Match" else nil
	elseif p.Type == "Donate To Wind Shrine" then
		return if d.quest_windshrine then "Donate" else nil
	elseif p.Type == "Craft Ingredients" then
		return if d.quest_craft then "Craft" else nil
	elseif p.Type == "Share Jelly Beans" then
		return if d.quest_share_beans then "Share" else nil
	elseif p.Type == "Defeat Puffshrooms" then
		return if d.quest_puffs then "Puffshrooms" else nil
	elseif p.Type == "Have Total" then
		const q = p.Tag
		if d.quest_petals and type(q) == "table" and q[1] == "Petals" then
			return "Petals"
		end
	elseif p.Type == "Use Items" then
		if p.Item == "RoyalJelly" then
			return if d.quest_rj then "RJ" else nil
		else
			return if d.quest_items then "Items" else nil
		end
	elseif p.Type == "Have Bees" then
		return if d.quest_level_bees and p.Level then "Level" else nil
	elseif p.Type == "Collect Items" then
		return if d.quest_planters and p.Source == "Planter" then "Planter Items" else nil
	elseif p.Type == "Collect Nectar" then
		return if d.quest_planters and p.NectarType then "Planter Nectar" else nil
	end

return nil
end

const function p(q)
const r = m.Current
	return r ~= nil and q.Title == r.Title and q.Description == r.Description
end

const function q(r)
local s = 0

if r.Type == "Duped" then
		s += 20
	elseif r.Type2 == "Field" then
		s += 2
	elseif r.Type2 == "Color" then
		s += 1
	end

if r.Type == "Goo" then
		s += 5
	end

if d.quest_xmas_prio and r.Theme == "Xmas" then
		s += 10
	end

return s
end

const function r(s, t)

const u, v = p(s), p(t)
	if u ~= v then
		return u
	end

const w, x = q(s), q(t)
	if w ~= x then
		return w > x
	end

return (s.Amount or math.huge) < (t.Amount or math.huge)
end

const function s()
	if os.clock() - l < k then
		return
	end

const t = j()
	const u, v = m.List, m.Priority
	const w, x = m.Planters, m.Puffshrooms

table.clear(u)
	table.clear(v)
	table.clear(w)
	table.clear(x)

for y, z in t.Quests.Active do
		const A = i.QuestData[z.Name]

if
			A
			and A.NPC
			and not A.Hidden
			and (d.quest_xmas and A.Theme == "Xmas" or A.Theme ~= "Xmas")
			and n(A.NPC, A.Repeatable)
		then
			local B = A.Tasks
			const C = i.QuestProgress(B, t, z.StartValues, A.Name)

if type(B) == "function" then
				B = g(B, h.Quests, t)
			end

if type(B) == "table" then
				for D, E in C do
					if E[1] >= 1 then
						continue
					end

const F = B[D]
					const G = o(F)

if not G then
						continue
					end

local H = F.Description
					if type(H) == "function" then
						H = g(H, h.Gui.QuestMenu.QuestMenuData, t)
					end
					if type(H) ~= "string" then
						continue
					end

local I = A.DisplayName
					if I then
						if type(I) == "function" then
							I = g(I, h.Gui.QuestMenu.QuestMenuData, t)
						end
						if type(I) ~= "string" then
							continue
						end
					end

const J= {
						Type = G,
						Title = I or A.Name,
						Description = H,
						Theme = A.Theme,
					}

if G == "Farm" or G == "Goo" then
						if d.quest_tools and F.Tag then
							const K = i.Collectors[F.Tag]
							if not K or K.Restricted then
								continue
							end

J.Type = "Tool"
							J.Tool = F.Tag
							table.insert(v, J)
							continue
						end

const K = F.Zone and e[F.Zone] ~= nil
						const L = F.Color

if not K and not L then
							continue
						end

local M = F.Amount
						if type(M) == "function" then
							M = g(M, h.Quests, t)
						end
						if type(M) ~= "number" then
							continue
						end

J.Amount = M
						J.NPC = A.NPC

if K then
							J.Type2 = "Field"
							J.Field = F.Zone
						elseif L then
							J.Type2 = "Color"
							J.Color = L
						end

table.insert(u, J)
					elseif G == "Duped" then
						const K = f.CorruptedField
						if not K then
							continue
						end

J.NPC = A.NPC
						J.Field = K
						table.insert(u, J)
					elseif G == "Petals" then
						const K = if (F.Tag[3] == "InByColor" or F.Tag[3] == "In")
							then F.Tag[4]
							else nil

const L = if K then F.Tag[5] else F.Tag[3]

if K and e[K] then
							J.Field = K
							J.NPC = A.NPC
							table.insert(u, J)
						elseif not K and L then
							J.Color = L
							J.NPC = A.NPC
							table.insert(u, J)
						end
					elseif G == "Items" and string.find(J.Description, "Feed", 1, true) then
						J.Type = "Feed"
						J.Progress = E
						table.insert(v, J)
					elseif
						G == "Craft"
						or G == "Share"
						or G == "RJ"
						or G == "Donate"
					then
						J.Progress = E
						table.insert(v, J)
					elseif G == "Puffshrooms" then
						J.Field = F.Zone
						table.insert(x, J)
					elseif G == "Ant" or G == "Rage" or G == "Match" then
						table.insert(v, J)
					elseif G == "Mob" then
						J.MonsterType = F.MonsterType
						table.insert(v, J)
					elseif G == "Toy" then
						J.Toy = F.Toy
						table.insert(v, J)
					elseif G == "Planter Tokens" then
						const K, L = string.gsub(F.Tag, "Planter In ", "")
						if e[K] then
							J.Field = K
						elseif L == 0 then
							J.Planter = F.Tag
						end

if J.Field or J.Planter then
							table.insert(w, J)
						end
					elseif G == "Planter Items" then
						J.Item = F.Item
						table.insert(w, J)
					elseif G == "Planter Nectar" then
						J.NectarType = F.NectarType
						J.Progress = E
						table.insert(w, J)
					end
				end
			end
		end
	end

table.sort(u, r)
	l = os.clock()
end

const function t()
	l = 0
	m.Current = nil
	table.clear(m.Tasks)
end

return {
	State = m,
	Refresh = s,
	Reset = t,
}
end a.w=function()local c=a.cache.w if not c then c={c=b()}a.cache.w=c end return c.c end end do local function b()a.b()

const d = a.h().Values

const e = a.f()
const f = e.Context

const g = a.a()
const h = g.WaitWhile
const i = game:GetService"ReplicatedStorage"
const j = i.Gui.MemoryMatchGui.MemoryMatchGuiTile

const k = a.d()
const l = a.c()

task.spawn(function()
	const m = require(i.MemoryMatchManager)
	setthreadidentity(2)
	m.InitListeners()
end)

const m = {
	Basic = "Memory Match",
	BadgeGuild = "Mega Memory Match",
	Night = "Night Memory Match",
	["35Zone"] = "Extreme Memory Match",
	Winter = "Winter Memory Match",
}

const n = 3
const o = 10

const function p(q)
local r = 0
	for s in q do
		r += 1
	end
	return r
end

const function q(r)
const s = r.Grid.SlotArray
	const t = r.MatchedTiles
	const u = r.RevealedTiles

const v = d[`memorymatch_bl_{r.GameType.Name}`]
local _=type(v) == "table"

const w = r.LastSelectedIndex
	if w and not t[w] then
		const x = u[w]

if x and not v[x] then
			for y, z in s do
				if y ~= w and not t[y] and u[y] == x and z.Tile.Flipped then
					return { z }
				end
			end
		end
	end

for x, y in s do
		if t[x] then
			continue
		end

const z = u[x]
		if not z or v[z] then
			continue
		end

for A, B in s do
			if x == A or t[A] then
				continue
			end

const C = u[A]
			if not C then
				continue
			end

if z == C then
				const D = (table.create(2) )

if y.Tile.Flipped then
					table.insert(D, y)
				end

if B.Tile.Flipped then
					table.insert(D, B)
				end

if #D > 0 then
					return D
				end
			end
		end
	end

return nil
end

const function r(
	s,
	t
)
const u = s.Tile.Button
	if not u:IsA"ImageButton"then
		const v = e.Console
v.Error"Invalid slot button"
return "error"
	end

const v = t.Grid
	const w = t.Chances
	const x = t.LastSelectedIndex
	const y = t.RevealedTiles[s.Index]

const z = getconnections(u.Activated)
	for A, B in z do
		const C = B.Function
		if C then
			l(C, j)
		end
	end

const A = h(function()
		return not f.Cancelled and not v.InputActive and not t.Finished and v.Alive
	end, 4)

if f.Cancelled then
		return "cancelled"
	end

if
		not A
		or t.Chances == w
			and t.LastSelectedIndex == x
			and t.RevealedTiles[s.Index] == y
			and not t.Finished
			and v.Alive
	then
		return "stalled"
	end

task.wait(0.15)
	return "ok"
end

return function()
const s = e.Console
const t = (debug.getupvalue(k.MemoryMatchManager, 2) )
const u = if t then t.Grid else nil

if not t or not u then
		s.Error"No active memory match game found"
return false
	end

s.Status(true, `Doing {m[t.GameType.Name]}: {t.Chances} chances remaining`)

const v = h(function()
		return not f.Cancelled and not u.InputActive and not t.Finished and u.Alive
	end, 4)

if f.Cancelled or not v or t.Finished or not u.Alive then
		if not f.Cancelled and not v then
			s.Error"Memory match timed out waiting for input"
end
		return false
	end

const w = t.NumTiles
	const x = u.SlotArray
	local y = 0

local z = t.Chances
	local A = p(t.MatchedTiles)
	local B = p(t.RevealedTiles)
	local C = os.clock()

const function D()
const E = t.Chances
		const F = p(t.MatchedTiles)
		const G = p(t.RevealedTiles)

if E ~= z or F ~= A or G ~= B then
			z, A, B = E, F, G
			C = os.clock()
			return false
		end

if os.clock() - C >= o then
			s.Error"Memory match made no progress"
return true
		end

return false
	end

while not f.Cancelled and t.Chances > 0 and u.Alive and not t.Finished do
		if D() then
			return false
		end

s.Status(true, `Doing {m[t.GameType.Name]}: {t.Chances} chances remaining`)
		const E = q(t)

if E then
			for F, G in E do
				const H = r(G, t)

if H == "cancelled" or H == "error" then
					return false
				end

if D() then
					return false
				end

if H == "stalled" then
					y += 1
					if y >= n then
						s.Error"Memory match stalled"
return false
					end
					break
				end

y = 0
			end
		else
			const F = t.MatchedTiles
			const G = t.RevealedTiles
			const H = (table.create(w) )

for I = 1, w do
				if not F[I] and not G[I] then
					table.insert(H, I)
				end
			end

if #H == 0 then
				for I = 1, w do
					if not F[I] and x[I].Tile.Flipped then
						table.insert(H, I)
					end
				end
			end

if #H == 0 then
				break
			end

const I = H[math.random(#H)]
			const J = r(x[I], t)

if J == "cancelled" or J == "error" then
				return false
			end

if D() then
				return false
			end

if J == "stalled" then
				y += 1
				if y >= n then
					s.Error"Memory match stalled"
return false
				end
			else
				y = 0
			end
		end
	end

if f.Cancelled then
		return false
	end

const E = {}
	const F = table.create(#t.MatchedTiles / 2)

for G in t.MatchedTiles do
		const H = t.RevealedTiles[G]
		E[H] = true
	end

for G in E do
		table.insert(F, G)
	end

s.Status(true, `{m[t.GameType.Name]} Rewards: {table.concat(F, ", ")}`)
	return true
end
end a.x=function()local c=a.cache.x if not c then c={c=b()}a.cache.x=c end return c.c end end do local function b()a.b()

const d = a.g()
local _=a.h().State
a.i()
const g = a.w()

const h = a.f()
const i = h.Context

const j = a.a()
const k = j.RunService
const l = j.LocalPlayer

const m = a.x()
const n = l.PlayerGui.ScreenGui.MinigameLayer

const o = l.PlayerGui.ScreenGui.NPC
const p = o.OptionFrame

const q = a.c()
const r = l.PlayerGui.Camera.Controllers.NPC

const s = 10
const t = 15

local u, v = 0, 0

const function w()
const x = false
	local y = not x
	local z = x

local A = o.TextBox.Text
	local B = p.Visible
	local C = os.clock()

while o.Visible and k.Heartbeat:Wait() do
		if i.Cancelled then
			return false
		end

const D = o.TextBox.Text
		const E = p.Visible

if D ~= A or E ~= B then
			A = D
			B = E
			C = os.clock()
		elseif os.clock() - C >= s then
			const F = h.Console
F.Warn"NPC dialog stalled"
return false
		end

if p.Visible then
			local F = p.Option1
			local G = false

if y then
				for H, I in p:GetChildren() do
					if I:IsA"TextButton"and I.Visible and string.find(I.Text, "Cancel", 1, true) then
						G = true
						F = I
						break
					end
				end
			elseif z and string.find(F.Text, "Present", 1, true) and p.Option2.Visible then
				F = p.Option2
			end

if not z and not G then
				const H = if p.Option3.Visible
					then p.Option3
					elseif p.Option2.Visible then p.Option2
					else nil

if H then
					F = H
				end
			end

const H = getconnections(F.MouseButton1Click)
			for I, J in H do
				const K = J.Function
				if K then
					q(K, r)
				end
			end
		else
			const F = getconnections(o.ButtonOverlay.MouseButton1Click)
			for G, H in F do
				const I = H.Function
				if I then
					q(I, r)
				end
			end
		end
	end

return true
end

d.Add("menus", function(x)

if o.Visible then
		if os.clock() >= u then
			g.Reset()
			const y = w()

if i.Cancelled then
				return false
			end

task.wait(0.25)
			if not y then
				u = os.clock() + t
			end
		end
	else
		u = 0
	end

if n.Visible then
		local y = false

for z, A in n:GetChildren() do
			if not A:IsA"ImageLabel"then
				continue
			end

const B = A:FindFirstChild"GuiGrid"
const C = A:FindFirstChild"ChancesFrame"
const D = if C then C:FindFirstChild"CountLabel"else nil

if
				B
				and D
				and A.Position.Y.Scale ~= 1
				and D:IsA"TextLabel"
and D.Text ~= "0"
			then
				for E, F in B:GetChildren() do
					if F:FindFirstChild"MemoryMatchGuiSlot"then
						y = true

if os.clock() >= v then
							const G = m()

if not G and not i.Cancelled then
								v = os.clock() + t
								break
							end

return false
						end
					end
				end
			end
		end

if not y then
			v = 0
		end
	end

return true
end)
d.EnabledTasks.menus = true

return {
	Dialog = o,
	DoDialog = w,
}
end a.y=function()local c=a.cache.y if not c then c={c=b()}a.cache.y=c end return c.c end end do local function b()
const c = a.d()
const d = a.a()
.StarterGui
const e = a.y().Dialog

return function()	if
		not c.Cache()
		or type(debug.getupvalue(c.LocalPlanters, 1)) ~= "table"
		or not getconnections(e.ButtonOverlay.MouseButton1Click)[1].Function
	then
		d:SetCore("SendNotification", {
			Title = "Warning",
			Text = "Your executor is not supported.",
			Duration = 10,
		})
		return false
	end

return true
end
end a.z=function()local c=a.cache.z if not c then c={c=b()}a.cache.z=c end return c.c end end do local function b()

const c= {
Home="Главная",
Config="Профили",
	["Loaded config: ?"] = "Настройки загружены из ?",
	["Select config"] = "Выбрать набор",
	["Load config"] = "Загрузить",
	["Duplicate config"] = "Создать копию",
	["Save to config"] = "Сохранить",
	["Delete config"] = "Удалить набор",
	["Create & Rename"] = "Создание и переименование",
	["Create new config"] = "Новый набор",
	["Rename selected config"] = "Переименовать набор",
Autoload="Автозагрузка",
	["Autoload profile: ?"] = "Автопрофиль — ?",
	["Select profile"] = "Выбрать профиль",
	["Add profile (username)"] = "Добавить профиль по имени",
	["Set config for profile"] = "Назначить настройки",
	["Delete profile"] = "Удалить профиль",
	["Import & Export"] = "Импорт и экспорт",
	["Not saved/imported:"] = "Не переносятся",
	["- Webhook URL, Dashboard API key"] = "– Адрес вебхука и ключ API",
	["- Sticker discard and bq discard"] = "– Фильтры удаления наклеек и экипировки",
	["Export config to clipboard"] = "Скопировать настройки",
	["This will replace your loaded config"] = "Текущие настройки будут заменены",
	["Import config"] = "Импортировать",
Farming="Фарм",
Farm="Сбор",
Field="Поле",
Autofarm="Автофарм",
	["Farm Settings"] = "Параметры фарма",
	["Auto Gummy Star"] = "Авто Gummy Star",
	["Farm Blooms"] = "Собирать цветы",
	["Farm Petals"] = "Собирать лепестки",
	["Farm Lobs"] = "Собирать шары",
	["Farm Fuzz Bombs"] = "Собирать пушинки",
	["Farm Leaves"] = "Собирать листья",
	["Farm Marks"] = "Собирать метки",
	["Farm Under Clouds"] = "Под облаками",
	["Farm Under Balloons"] = "Под шарами",
Badges="Значки",
	["Farm Badges"] = "Получать значки",
	["Allowed Badges"] = "Доступные значки",
Priority="Приоритет",
	["Auto Claim Badges"] = "Забирать значки",
Events="События",
	["Sprout Settings"] = "Ростки",
	["Farm Sprouts"] = "Собирать ростки",
	["Allowed Fields"] = "Доступные поля",
	["Sprout Rarity"] = "Редкость ростка",
	["Auto Plant Sprouts"] = "Сажать ростки",
	["Day Only"] = "Только днём",
	["Night Only"] = "Только ночью",
	["Collect Tokens"] = "Собирать токены",
	["Amount To Plant"] = "Сколько посадить",
	["Amount Left: 0?"] = "Осталось 0?",
	["Guiding Star Settings"] = "Путеводная звезда",
	["Farm Guiding Star"] = "Следовать за звездой",
Puffshrooms="Грибы",
	["Farm Puffshrooms"] = "Собирать грибы",
	["High Level Priority"] = "Сначала высокий уровень",
	["Maintain 100x Blessing"] = "Держать благословение ×100",
	["Minimum Level"] = "Мин. уровень",
	["Maximum Level"] = "Макс. уровень",
	["Minimum Time (seconds)"] = "Мин. время, с",
	["Minimum Rarity"] = "Мин. редкость",
	["Priority Fields"] = "Приоритетные поля",
Patterns="Маршруты",
	["Face Settings"] = "Повороты",
	["Face Balloons During Tidal Surge"] = "К шарам при приливе",
	["Face Golden Balloons During Tidal Surge"] = "К золотым шарам при приливе",
	["Face Bubbles"] = "К пузырям",
	["Face Golden Bubbles"] = "К золотым пузырям",
	["Face Blooms"] = "К цветам",
	["Face Center"] = "К центру",
	["Face Direction"] = "По направлению",
	["Direction To Face"] = "Направление",
	["Face Fires"] = "К огню",
	["Refresh Flames"] = "Обновлять пламя",
	["Face Method"] = "Способ поворота",
	["Follow Player"] = "За игроком",
	["This will not work if both are true:"] = "Не работает при двух условиях",
	["- Hide other players is enabled"] = "– Другие игроки скрыты",
	["- Websocket is disabled"] = "– WebSocket отключён",
	["Place Sprinkler Only"] = "Только ставить поливалку",
Tokens="Токены",
	["Farm Digital Smiley"] = "Собирать смайлы",
	["Farm Digital Duped Tokens"] = "Собирать копии токенов",
	["Farm Honey Tokens"] = "Собирать токены мёда",
	["Configure Token Priority"] = "Приоритет токенов",
Red="Красные",
	["Auto Scorching Star (0 = no limit)"] = "Авто Scorching Star (0 — без лимита)",
	["Maximum Scorching Score"] = "Лимит очков жара",
	["Auto Line Up X-Flame (When >= 18)"] = "Выстроить X-Flame от 18",
	["Minimum Scorching Tokens To Line Up"] = "Мин. токенов жара",
	["Farm Fires"] = "Собирать огонь",
	["Farm Precise"] = "Собирать цели",
	["Farm Precise Mark"] = "Собирать точные метки",
	["Stand In Mark To Build Scorching Boost Tokens"] = "Копить усиление жара в метке",
Blue="Синие",
	["Auto Pop Star"] = "Авто Pop Star",
	["Farm Bubbles"] = "Собирать пузыри",
	["Coconuts & Showers"] = "Кокосы и ливни",
	["Farm Combo Coconuts"] = "Собирать комбо кокосов",
	["Change Field (Alt)"] = "Менять поле у альта",
	["Maximum Combo Amount"] = "Лимит комбо",
	["Set this to 100 to always farm"] = "100 — собирать всегда",
	["Farm Coconuts"] = "Собирать кокосы",
	["Farm Showers"] = "Собирать ливни",
Convert="В мёд",
	["Convert Settings"] = "Переработка",
	["Convert Honey"] = "Делать мёд",
	["Convert Honey At"] = "Порог переработки",
	["Wait Before Converting"] = "Ждать до переработки",
	["Time To Wait (seconds)"] = "Ожидание, с",
	["Stand In Precise Crosshair"] = "Вставать в прицел",
	["Stand In Precise Crosshair At"] = "Порог прицела",
	["Stand In Coconut To Convert"] = "Перерабатывать в кокосе",
	["Stand In Coconut At"] = "Порог входа в кокос",
	["Use Coconuts"] = "Использовать кокосы",
	["Use Coconut At"] = "Порог кокоса",
	["Instant Convert"] = "Мгновенная переработка",
	["Instant Convert Type"] = "Тип переработки",
	["Collect Festive Blessing"] = "Праздничное благословение",
	["Convert Only When In Field"] = "Только на поле",
	["Reset When Converting"] = "Сброс при переработке",
	["Balloon Settings"] = "Воздушные шары",
	["Convert Hive Balloon"] = "Переработать шар у улья",
	["Convert Balloon At (blessing minutes)"] = "Остаток бонуса, мин",
	["Use Enzymes For Converting Balloon"] = "Ферменты для шара",
	["Convert Balloon When Bag Full"] = "Когда рюкзак полон",
	["Require Max Bubble Bloat"] = "Только при макс. Bubble Bloat",
	["Auto Honey Mask For Balloon"] = "Медовая маска для шара",
	["Auto Honey Mask For Honey Wreath"] = "Медовая маска для венка",
	["Default Mask"] = "Основная маска",
	["Beesmas Settings"] = "Настройки Beesmas",
	["Maintain Cool Breeze When Converting"] = "Сохранять прохладу",
	["Use Snowflake To Convert"] = "Использовать снежинку",
	["Use Snowflake At"] = "Порог снежинки",
Combat="Бой",
Bosses="Боссы",
	["Wait For Baby Love"] = "Ждать Baby Love",
	["Farm Baby Love"] = "Получать Baby Love",
	["Auto Kill Tunnel Bear"] = "Атаковать медведя в тоннеле",
	["Auto Kill King Beetle"] = "Атаковать короля жуков",
	["Auto King Beetle Amulet"] = "Амулет короля жуков",
	["Auto Keep Old"] = "Оставлять старый",
	["Configure Amulet"] = "Настроить амулет",
	["Coconut Crab"] = "Кокосовый краб",
	["Auto Kill Coconut Crab"] = "Атаковать краба",
	["Auto Oil"] = "Автомасло",
	["Commando Chick"] = "Цыплёнок-коммандос",
	["Auto Kill Commando Chick"] = "Атаковать коммандос",
	["Respawn When Shell"] = "Возрождение при защите",
	["Help Alt"] = "Помогать альту",
	["Mondo Chick"] = "Цыплёнок Мондо",
	["Auto Kill Mondo Chick"] = "Атаковать Мондо",
	["Collect Mondo Chick Loot"] = "Собирать добычу Мондо",
	["Time To Kill Mondo Chick At (minutes)"] = "Время атаки Мондо, мин",
	["Prepare To Kill Mondo Chick"] = "Подготовка к Мондо",
	["Time Before Spawning (seconds)"] = "До появления, с",
	["Stump Snail"] = "Улитка на пне",
	["Train Stump Snail"] = "Тренировка на улитке",
	["Auto Shell Amulet"] = "Амулет ракушки",
	["Boss Timers"] = "Таймеры боссов",
	["Tunnel Bear: —"] = "Медведь в тоннеле —",
	["Commando Chick: —"] = "Коммандос —",
	["King Beetle: —"] = "Король жуков —",
	["Coconut Crab: —"] = "Кокосовый краб —",
	["Stump Snail: —"] = "Улитка —",
	["Vicious Bee"] = "Злая пчела",
	["Auto Kill Vicious Bee"] = "Атаковать злую пчелу",
	["Daily Reward Only"] = "Только награда дня",
	["Gifted Vicious Only"] = "Только одарённая",
	["Ignore Daily If Gifted"] = "Одарённая вне лимита",
	["Min Level"] = "Мин. уровень",
	["Max Level"] = "Макс. уровень",
	["Windy Bee"] = "Ветряная пчела",
	["This is not done yet"] = "В разработке",
	["Auto Kill Windy Bee"] = "Атаковать ветряную пчелу",
	["Stop Farming Degraded Loot"] = "Стоп при снижении наград",
	["Max Daily Kills"] = "Лимит побед в день",
	["Auto Donate Cloud Vials"] = "Дарить флаконы облаков",
	["Min Amount To Donate"] = "Мин. пожертвование",
Monsters="Монстры",
	["Auto Avoid Mobs"] = "Избегать врагов",
	["Auto Kill Aphid"] = "Атаковать тлю",
	["Auto Kill Ladybug"] = "Атаковать божью коровку",
	["Auto Kill Rhino Beetle"] = "Атаковать жука-носорога",
	["Auto Kill Spider"] = "Атаковать паука",
	["Auto Kill Mantis"] = "Атаковать богомола",
	["Auto Kill Scorpion"] = "Атаковать скорпиона",
	["Auto Kill Werewolf"] = "Атаковать оборотня",
	["Auto Demon Mask"] = "Маска демона",
	["Demon Mask Whitelist"] = "Цели для маски",
	["Auto Stingers"] = "Использовать жала",
	["Stingers Whitelist"] = "Цели для жал",
	["Auto Star Saw"] = "Авто Star Saw",
	["Star Saw Whitelist"] = "Цели для Star Saw",
Challenges="Испытания",
	["Ant Challenge"] = "Муравьи",
	["Auto Ant Challenge"] = "Автоиспытание",
	["Auto Buy Ant Pass"] = "Покупать пропуск",
	["Auto Ant Amulet"] = "Муравьиный амулет",
Beesmas="Beesmas",
	["Auto Snowbear"] = "Снежный медведь",
	["Auto Robo Party"] = "Робовечеринка",
	["Auto Spawn Robo Party"] = "Запускать робовечеринку",
	["Mobs To Kill"] = "Цели атаки",
Quests="Задания",
	["Auto Complete Quests"] = "Выполнять задания",
	["Auto Claim Quests"] = "Забирать награды",
	["Quest Settings"] = "Параметры заданий",
	["Best Blue Field"] = "Лучшее синее поле",
	["Best Red Field"] = "Лучшее красное поле",
	["Best White Field"] = "Лучшее белое поле",
	["Goo Method"] = "Способ сбора слизи",
	["Do Xmas Quests"] = "Задания Beesmas",
	["Prioritise Xmas Quests"] = "Сначала Beesmas",
	["Farm Pollen"] = "Собирать пыльцу",
	["Farm Goo"] = "Собирать слизь",
	["Farm Mobs"] = "Охотиться на монстров",
	["Farm Ants"] = "Охотиться на муравьёв",
	["Farm Rage Tokens"] = "Токены ярости",
	["Farm Near Blooms"] = "Собирать у цветов",
	["Do Duped Tokens"] = "Копии токенов",
	["Do Wind Shrine"] = "Святилище ветра",
	["Do Memory Match"] = "Игра на память",
	["Share Jelly Beans"] = "Делиться конфетами",
	["Craft Items"] = "Создавать предметы",
	["Use Items"] = "Использовать предметы",
	["Use Toys"] = "Использовать игрушки",
	["Use Tools"] = "Использовать инструменты",
	["Plant Planters"] = "Ставить горшки",
	["Allowed Planters"] = "Доступные горшки",
	["Prioritise Bears"] = "Сначала медведи",
	["Configure Bear Priority"] = "Приоритет медведей",
	["Main Quest Toggles"] = "Основные задания",
	["Auto Bee Bear"] = "Пчелиный медведь",
	["Auto Gummy Bear"] = "Мармеладный медведь",
	["Auto Stick Bug"] = "Палочник",
	["Auto Black Bear"] = "Чёрный медведь",
	["Auto Mother Bear"] = "Мама-медведица",
	["Auto Panda Bear"] = "Панда",
	["Auto Science Bear"] = "Учёный медведь",
	["Auto Dapper Bear"] = "Модный медведь",
	["Auto Onett"] = "Онетт",
	["Auto Spirit Bear"] = "Дух медведя",
	["Repeatable Quest Toggles"] = "Повторные задания",
	["Auto Brown Bear"] = "Бурый медведь",
	["Auto Bucko Bee"] = "Пчела Бакко",
	["Auto Riley Bee"] = "Пчела Райли",
	["Auto Honey Bee"] = "Медовая пчела",
	["Auto Polar Bear"] = "Белый медведь",
	["Feed Settings"] = "Кормление",
	["Feed Bees"] = "Кормить пчёл",
	["Level Up Bees"] = "Повышать уровень пчёл",
	["Purchase Treats To Level Up"] = "Покупать лакомства",
	["Use Royal Jelly"] = "Маточное молочко",
	["Allowed Bees To RJ"] = "Пчёлы для замены",
	["Auto Harvest"] = "Собирать урожай",
	["Auto Plant"] = "Сажать автоматически",
	["Farm In Field"] = "Собирать на поле",
	["Don't Harvest Smoking"] = "Не трогать дымящиеся",
Planter="Горшок",
	["Harvest At Percentage"] = "Сбор по готовности",
	["Harvest At"] = "Порог сбора",
	["Harvest After Time"] = "Сбор по времени",
	["Time To Harvest (hours)"] = "До сбора, ч",
Planters="Горшки",
	["Auto Planters"] = "Автогоршки",
Method="Режим",
	["Planter Growth"] = "Рост растений",
	["Planter 1: —"] = "Горшок 1 —",
	["Planter 2: —"] = "Горшок 2 —",
	["Planter 3: —"] = "Горшок 3 —",
Nectar="Нектар",
	["Ignore Field Degradation"] = "Игнорировать истощение",
Preset="Шаблон",
	["Minimum (hours)"] = "Минимум, ч",
	["Priority 1 is more important"] = "1 — наивысший приоритет",
	["Monthly Rewards"] = "Награды месяца",
	["Auto Monthly Rewards"] = "Забирать каждый месяц",
	["Farm Swirled Wax"] = "Вихревой воск",
	["Swirled Wax Planters"] = "Горшки для вихревого воска",
	["Farm Caustic Wax"] = "Едкий воск",
	["Caustic Wax Planters"] = "Горшки для едкого воска",
	["Configure Rewards"] = "Выбрать награды",
	["Print Timers"] = "Вывести таймеры",
Toys="Игрушки",
	["Auto Toys"] = "Автоигрушки",
	["Auto Honeystorm"] = "Медовая буря",
	["Auto Wealth Clock"] = "Часы богатства",
	["Auto Sprout Summoner"] = "Призыв ростков",
	["Auto Meteor Shower"] = "Метеоритный дождь",
Dispensers="Раздатчики",
	["Auto Blueberry Dispenser"] = "Черника",
	["Auto Honey Dispenser"] = "Мёд",
	["Auto Strawberry Dispenser"] = "Клубника",
	["Auto Treat Dispenser"] = "Лакомства",
	["Auto Coconut Dispenser"] = "Кокосы",
	["Auto Ant Pass Dispenser"] = "Муравьиный пропуск",
	["Auto Robo Pass Dispenser"] = "Робопропуск",
	["Auto Royal Jelly Dispenser"] = "Маточное молочко",
	["Auto Glue Dispenser"] = "Клей",
	["Auto Beesmas Feast"] = "Праздничный пир",
	["Auto Candles"] = "Свечи",
	["Auto Gingerbread House"] = "Пряничный домик",
	["Auto Onett's Lid Art"] = "Рисунок Онетта",
	["Auto Samovar"] = "Самовар",
	["Auto Stockings"] = "Чулки",
	["Auto Snow Machine"] = "Снежная машина",
	["Check Gingerbread House"] = "Проверить домик",
	["Memory Match"] = "Игра на память",
	["Auto Memory Match"] = "Обычная игра",
	["Auto Mega Memory Match"] = "Мегаигра",
	["Auto Night Memory Match"] = "Ночная игра",
	["Auto Extreme Memory Match"] = "Экстремальная игра",
	["Auto Winter Memory Match"] = "Зимняя игра",
	["Configure Item Blacklist"] = "Исключить предметы",
	["Gummy Beacon"] = "Мармеладный маяк",
	["Auto Gummy Beacon"] = "Автомаяк",
	["Auto Activate"] = "Автозапуск",
	["Field Boosts"] = "Усиления полей",
Boosters="Усилители",
	["Auto Boosters"] = "Автоусилители",
	["Require Field Booster"] = "Требовать усилитель поля",
	["Allowed Boosters"] = "Доступные усилители",
	["Minimum Field Boost To Farm"] = "Мин. усиление для фарма",
	["Wanted Field Boost"] = "Нужное усиление",
	["Min Time Left To Roll Dice"] = "Мин. время до броска",
	["Wind Shrine"] = "Святилище ветра",
	["Auto Wind Shrine"] = "Автопожертвования",
	["Farm Winds"] = "Собирать ветры",
	["Item Name"] = "Название предмета",
Amount="Количество",
	["Check Favour"] = "Проверить благосклонность",
Items="Предметы",
Stickers="Наклейки",
	["Auto Sticker Stacker"] = "Добавлять наклейки",
	["Use Tickets If No Sticker"] = "Билеты вместо наклейки",
	["Configure Stickers"] = "Настроить наклейки",
	["Auto Discard Stickers"] = "Удалять наклейки",
	["Auto Sticker Printer"] = "Печатать наклейки",
	["Egg Types"] = "Типы яиц",
	["Dapper Bear Shop"] = "Магазин модного медведя",
	["Auto Buy Beequips"] = "Покупать снаряжение пчёл",
	["Allowed Slots"] = "Доступные ячейки",
	["Beequips To Buy"] = "Список покупок",
	["Auto Delete Beequips"] = "Удалять снаряжение",
	["Configure Delete"] = "Правила удаления",
	["Show Real Potential"] = "Показать потенциал",
	["Show Wax Predictor"] = "Прогноз воска",
Crafting="Создание",
Materials="Материалы",
	["Auto Materials"] = "Автоматически создавать",
	["Configure Materials"] = "Выбрать материалы",
	["Nectar Condenser"] = "Конденсатор нектара",
	["Auto Nectar Condenser"] = "Сгущать нектар",
Nectars="Виды нектара",
Progression="Развитие",
	["Documentation and hive features are not done yet"] = "Справка и улей в разработке",
	["Default route is blue."] = "Базовый маршрут — синий",
	["Auto Progression"] = "Авторазвитие",
	["Import Route"] = "Импорт маршрута",
	["Export Route"] = "Экспорт маршрута",
	["Reset Route"] = "Сброс маршрута",
	["Next hive slot: 0?"] = "Ячейка улья — 0?",
	["Next item: ?"] = "Следующий предмет — ?",
	["Requirements: ?"] = "Требования — ?",
	["Auto Moon Amulet"] = "Лунный амулет",
	["Configure Amulet (Moon)"] = "Настроить лунный амулет",
	["Auto Star Amulet"] = "Звёздный амулет",
	["Roll Double Passive"] = "Два пассивных эффекта",
	["Configure Amulet (Star)"] = "Настроить звёздный амулет",
	["Available Rolls: 0?"] = "Попыток — 0?",
	["Refresh Available Rolls"] = "Обновить попытки",
Hive="Улей",
	["Select Position (Bee)"] = "Ячейка пчелы",
	["Auto Gifted Basic Bee"] = "Одарённая обычная пчела",
	["Purchase Basic Eggs"] = "Покупать простые яйца",
	["Amount To Purchase (Eggs)"] = "Количество яиц",
	["Purchase Royal Jelly"] = "Покупать молочко",
	["Amount To Purchase (RJ)"] = "Количество молочка",
	["Buy All At Once"] = "Купить всё сразу",
	["Warning: Buying all at once using custom amounts that are not possible in the game (basic eggs >1) could be detected, use at your own risk"] = "Внимание! Покупка недоступных в игре количеств за раз (например, нескольких обычных яиц) может быть обнаружена. Используйте на свой риск.",
	["Auto Royal Jelly"] = "Автозамена пчёл",
	["Stop On Any Gifted"] = "Стоп на любой одарённой",
	["Bee Types (RJ)"] = "Пчёлы для молочка",
	["Stop On Bee Rarity"] = "Стоп по редкости",
	["Auto Mutations"] = "Автомутации",
	["Use Neonberry"] = "Неоновая ягода",
	["Feed Type"] = "Тип корма",
	["Feed Amount"] = "Количество корма",
	["Bee Types"] = "Виды пчёл",
	["Configure Mutations"] = "Настроить мутации",
	["Auto Level Up Hive"] = "Развивать улей",
	["Auto Buy Treats"] = "Покупать лакомства",
	["Buy All At Once (Level)"] = "Купить всё для уровня",
	["Target Level"] = "Целевой уровень",
	["Honey Needed: 0?"] = "Нужно мёда — 0?",
	["Refresh Honey"] = "Обновить мёд",
RBC="Робомедведь",
	["Robo Bear Challenge"] = "Испытание робомедведя",
	["Auto RBC"] = "Автоиспытание",
	["Drives To Buy"] = "Покупать диски",
	["Quit When Reached Round"] = "Раунд выхода",
	["Disable RBC When Reached Round"] = "Раунд отключения",
	["Minimum Round"] = "Мин. раунд",
	["Auto Buy Robo Pass"] = "Покупать робопропуск",
	["Purchase Cooldown (mins)"] = "Пауза покупок, мин",
	["Maintain 10x Precision"] = "Держать точность ×10",
	["Minimum Round (Precision)"] = "Раунд для точности",
	["Reroll Bees For Digital"] = "Искать цифровую пчелу",
	["Maximum Rerolls (Bees)"] = "Лимит замен пчёл",
	["Kill Gold Cogmowers"] = "Убивать золотые косилки",
	["Maximum Round (Gold Cog)"] = "Последний раунд косилок",
	["Auto Use Materials"] = "Использовать материалы",
	["Configure Materials (RBC)"] = "Материалы испытания",
	["Configure Bee Priority"] = "Приоритет пчёл",
	["Only Use Boosters During RBC"] = "Усилители только в RBC",
	["Minimum Round (Boosters)"] = "Раунд усилителей",
	["Only Use Stacker During RBC"] = "Наклейки только в RBC",
	["Minimum Round (Stacker)"] = "Раунд наклеек",
	["Auto Homepage"] = "Авто Homepage",
	["Minimum Level (Homepage)"] = "Уровень Homepage",
	["Choose Highest Cog Quest"] = "Задание с максимумом шестерёнок",
	["Allow Convert Quests"] = "Разрешить переработку",
	["Maximum Round For Cog Quest"] = "Лимит раундов для шестерёнок",
	["Reroll If Hive Color Not Met"] = "Замена при другом цвете",
	["Minimum Round For Reroll"] = "Раунд замены",
	["Upgrade Settings"] = "Улучшения",
	["Buy Cog Upgrades"] = "Улучшения за шестерёнки",
	["Reroll After Buying"] = "Замена после покупки",
	["Maximum Rerolls (Upgrades)"] = "Лимит замен улучшений",
	["Buy Custom Upgrades"] = "Выбранные улучшения",
	["Configure Upgrades"] = "Выбрать улучшения",
	["Equipment Settings"] = "Экипировка",
	["Auto Equip Mask"] = "Надевать маску",
	["Minimum Round (Mask)"] = "Раунд маски",
	["Best Blue Mask"] = "Лучшая синяя маска",
	["Best Red Mask"] = "Лучшая красная маска",
	["Best White Mask"] = "Лучшая белая маска",
	["Auto Equip Tool"] = "Брать инструмент",
	["Minimum Round (Tool)"] = "Раунд инструмента",
	["Best Blue Tool"] = "Синий инструмент",
	["Best Red Tool"] = "Красный инструмент",
	["Best White Tool"] = "Белый инструмент",
	["Amulet Settings"] = "Амулеты",
	["Auto Cog Amulet"] = "Амулет шестерёнки",
	["Configure Amulet (Cog)"] = "Настроить амулет шестерёнки",
Webhook="Вебхук",
	["Enable Webhook"] = "Включить вебхук",
	["Webhook URL"] = "Адрес вебхука",
	["Webhook Interval (minutes)"] = "Интервал, мин",
	["Send Test"] = "Отправить тест",
	["Webhook Settings"] = "Параметры вебхука",
	["Send Balloon Pollen"] = "Пыльца в шарах",
	["Send Nectars"] = "Нектары",
	["Send Planters"] = "Горшки",
	["Send Items"] = "Предметы",
	["Send Console"] = "Консоль",
	["Send Quest Done"] = "Завершённые задания",
	["Send Stickers"] = "Наклейки",
	["Send Beequips"] = "Снаряжение пчёл",
	["Send Digital Bee Drives"] = "Диски цифровой пчелы",
	["Send Dapper Bear Shop"] = "Магазин медведя",
	["Send Disconnect"] = "Отключение",
	["Disconnect Ping ID"] = "ID для уведомления",
	["Graph Settings"] = "Графики",
Enabled="Включить",
	["Send Test (Graph)"] = "Проверить график",
Dashboard="Статистика",
	["Enable Dashboard"] = "Включить статистику",
	["API Key"] = "Ключ API",
	["Copy Link"] = "Скопировать ссылку",
Settings="Настройки",
Movement="Движение",
	["Use Red Cannon"] = "Красная пушка",
	["Use Jump Shortcuts"] = "Срезать путь прыжками",
	["Use Glider"] = "Планер",
	["Anonymous Mode"] = "Анонимный режим",
	["Auto Rejoin"] = "Переподключаться",
	["Enable Websocket"] = "Включить WebSocket",
	["Open Changelogs"] = "История версий",
	["User Interface"] = "Интерфейс",
	["Reduce Motion"] = "Меньше анимаций",
	["Slider Text Boxes"] = "Ввод чисел у ползунков",
	["Mobile Toggle Button"] = "Кнопка на телефоне",
	["Start Minimized"] = "Запускать свёрнутым",
	["Window Title"] = "Заголовок окна",
	["Window Background"] = "Фон окна",
	["Window Scale"] = "Масштаб",
	["Configure Color"] = "Цвет акцента",
	["Anti Lag"] = "Оптимизация",
	["Hide Tokens"] = "Скрыть токены",
	["Only Hide Honey Tokens"] = "Только токены мёда",
	["Hide Particles"] = "Скрыть частицы",
	["Hidden Particles"] = "Какие частицы скрыть",
	["Hide Duped Tokens"] = "Скрыть копии токенов",
	["Hide Blooms"] = "Скрыть цветы",
	["Hide Marks"] = "Скрыть метки",
	["Destroy Bees"] = "Убрать пчёл",
	["Destroy Flowers"] = "Убрать цветы",
	["Destroy Balloons"] = "Убрать шары",
	["Destroy Textures"] = "Убрать текстуры",
	["Destroy Decorations"] = "Убрать декор",
	["Hide Other Players"] = "Скрыть игроков",
	["Hide BSS UI"] = "Скрыть интерфейс BSS",
Search="Поиск",
Page="Вкладка",
Section="Раздел",
Button="Кнопка",
Switch="Переключатель",
Slider="Ползунок",
Dropdown="Список",
ColorPicker="Цвет",
TextBox="Ввод",
Uptime="В игре",
Backpack="Рюкзак",
	["Session Honey"] = "Мёд за сеанс",
	["Honey per Hour"] = "Мёд в час",
	["Server Uptime"] = "Сервер",
	["Last hour"] = "За час",
	["Stop farm"] = "Старт / Стоп",
	["Reset stats"] = "Сброс",
	["Current field"] = "Текущее поле",
	["Honey Last Hour"] = "Мёд за час",
	["Planter growth"] = "Рост растений",
	["Dashboard · Copy link"] = "Ссылка на статистику",
	["Copy Discord"] = "Ссылка Discord",
	["   ACTIVITIES"] = "   АКТИВНОСТИ",
	["   TOOLS"] = "   ИНСТРУМЕНТЫ",
	["    >_     Console"] = "    >_     Консоль",
Session="Сеанс",
	["Honey / h"] = "Мёд в час",
	["Cursor F8"] = "Курсор F8",
	["Camera F8"] = "Камера F8",
on="вкл.",
Start="Старт",
Stop="Стоп",
On="Вкл",
Off="Выкл",
Now="Сейчас",
Reset="Сброс",
	["Empty slot"] = "Пусто",
	["Honey · 60 min"] = "Мёд за 60 минут",
	["2 min per bar"] = "Столбец — 2 мин",
Favorites="Избранное",
	["Pin from search"] = "Добавить из поиска",
	["Dashboard link"] = "Статистика",
	["Start / Stop"] = "Старт / Стоп",
None="Нет",
All="Все",
Prev="Назад",
Next="Далее",
of="из",
	["Find a setting to pin…"] = "Найдите настройку и нажмите ☆…",
	["↑ ↓ Select   ·   Enter Open   ·   Esc Back"] = "↑ ↓ Выбор   ·   Enter Открыть   ·   Esc Назад",
	["No results. Try a different name."] = "Ничего не найдено. Измените запрос.",
	["1 result   ·   Enter to open"] = "1 результат   ·   Enter Открыть",
	["Enter to open"] = "Enter Открыть",
	["Outside field"] = "Вне поля",
Idle="Ожидание",
Gathering="Сбор",
Active="В работе",
Ready="Готов",
	["Route Tween"] = "Твин (Tween) по маршруту",
	["Tween Speed"] = "Скорость Tween",
	["Travel through obstacles between waypoints. Your account may be banned."] = "Движение сквозь препятствия между точками маршрута. Возможна блокировка аккаунта.",
	["Free cursor · F8"] = "Свободный курсор · F8",
honey="мёда",
	["/ h"] = "в час",
Changelogs="История версий",
Error="Ошибка",
	["Action Failed"] = "Не удалось выполнить действие",
	["Task Failed"] = "Ошибка задачи",
	["Failed to save config"] = "Не удалось сохранить настройки",
	["No path found"] = "Путь не найден",
	["Config action failed"] = "Не удалось изменить настройки",
	["Config Loaded"] = "Настройки загружены",
	["Config Duplicated"] = "Копия создана",
	["Config Saved"] = "Настройки сохранены",
	["Config Deleted"] = "Набор удалён",
	["Deleted config"] = "Настройки удалены",
	["Config Created"] = "Набор создан",
	["Config Renamed"] = "Набор переименован",
	["Config Exported"] = "Настройки экспортированы",
	["Copied config to clipboard"] = "Настройки скопированы в буфер обмена",
	["Config Imported"] = "Настройки импортированы",
	["Imported config from JSON"] = "Настройки загружены из JSON",
	["Profile Selected"] = "Профиль выбран",
	["Profile Added"] = "Профиль добавлен",
	["Profile Set"] = "Профиль настроен",
	["Profile Deleted"] = "Профиль удалён",
	["Deleted autoload profile"] = "Профиль автозагрузки удалён",
	["Tunnel Bear"] = "Медведь в тоннеле",
	["King Beetle"] = "Король жуков",
	["This uses the settings in Combat > Ant Challenge"] = "Используются настройки из раздела «Бой → Муравьи»",
	["Auto toys also needs to be enabled"] = "Включите также «Автоигрушки»",
	["This is useful for when you want to do the next round manually"] = "Пригодится, чтобы пройти следующий раунд вручную",
	["This hides names at hives and alerts (client side)"] = "Скрывает имена у ульев и в оповещениях только на вашем экране",
	["This will disable graphs and live field updates when following other atlas players."] = "Графики и обновления полей других игроков Atlas будут отключены.",
	["Requires a field booster before using any other boosters"] = "Сначала нужен усилитель поля.",
	["Permanently discard unplaced stickers selected in Configure Stickers (Discard)?"] = "Безвозвратно удалить выбранные неразмещённые наклейки?",
	["This will stop after finding an amulet to replace"] = "Остановится, когда найдёт амулет для замены",
	["Search..."] = "Поиск…",
Copied="Скопировано",
	["F7 toggles the draggable mini widget."] = "F7 сворачивает окно в подвижный виджет.",
	["Pin three settings from search with the star."] = "Звёздочка в поиске закрепляет до трёх настроек.",
	["The chart shows honey collected in two-minute intervals."] = "График показывает сбор мёда за каждые две минуты.",
	["Use RU / EN to switch languages."] = "Кнопка RU / EN переключает язык.",
	["Initial release - basically all features are missing"] = "Первый выпуск с базовыми функциями",
}

return function(d)
return c[d] or (d:gsub("^Planter (%d+)$", "Горшок %1"))
end
end a.A=function()local c=a.cache.A if not c then c={c=b()}a.cache.A=c end return c.c end end do local function b()

const c = a.a()
.HttpService
const d = a.A()
const e = "atlas/_pt_ui.json"
const f= {}
local g = false
const h = Instance.new"BindableEvent"
pcall(function()
	if not isfile(e) then return end
	const i = c:JSONDecode(readfile(e))
	g = i.english == true
	if type(i.pins) == "table" then
		for j, k in ipairs(i.pins) do
			if type(k) == "string" and not table.find(f, k) then
				table.insert(f, k)
				if #f == 3 then break end
			end
		end
	end
end)

const function i(j)
	h:Fire(j)
	const k = pcall(function()
		if not isfolder"atlas"then makefolder"atlas"end
		writefile(e, c:JSONEncode{english = g, pins = f})
	end)
	if not k then warn"PTatlas: UI preferences are available only for this session"end
end

const function j(k)
return if g then k else d(k)
end

const function k(l, m, n)
	const o = h.Event:Connect(function(o)
		if o or n then m() end
	end)
	l.Destroying:Once(function() o:Disconnect() end)
	m()
end

const function l(m, n)
	k(m, function() m.Text = j(n) end)
end

return {
	Text = j,
	Bind = l,
	Watch = k,
	Pins = f,
	English = function() return g end,
	ToggleLanguage = function()
		g = not g
		i(true)
	end,
	TogglePin = function(m)
		const n = table.find(f, m)
		if n then
			table.remove(f, n)
		else
			if #f == 3 then table.remove(f, 1) end
			table.insert(f, m)
		end
		i(false)
	end,
}
end a.B=function()local c=a.cache.B if not c then c={c=b()}a.cache.B=c end return c.c end end do local function b()
const function c(d, e)
if d == "rewrite.lua" or d == "hivehub.lua" then
		return `https://raw.githubusercontent.com/Chris12089/atlasbss/main/{d}`
	elseif e == "dashboard" then
		return `https://gumtune.net/{d}`
	elseif e == "dashboard_api" then
		return `https://api.gumtune.net/{d}`
	elseif e == "dashboard_websocket" then
		return `wss://api.gumtune.net/websocket/{d}`
	elseif e == "websocket" then
		return `ws://88.99.190.15:8080/{d}`
	else
		return `https://chris12089.github.io/atlas/{d}`
	end
end

const d = request or http_request
const e = a.f()

const function f(g, h)
if not e.Active then
		return nil, nil
	end

const i, j = pcall(d, g)
	if not i or not j then
		const k = e.Console
k.Error(h, j)
		return nil, nil
	end

if not j.Success or (j.StatusCode ~= 200 and j.StatusCode ~= 204) then
		const k = e.Console
k.Error(h, j.StatusCode)

const l= if j.Headers then j.Headers["Content-Type"] else nil

if not l or not l:find("text/html", 1, true) then
			warn(j.Body or j.StatusMessage)
		end

return nil, nil
	end

return j.Body, j.StatusCode
end

return {
	GetUrl = c,
	Req = f,
}
end a.C=function()local c=a.cache.C if not c then c={c=b()}a.cache.C=c end return c.c end end do local function b()
const c = a.B()
const d = a.h()
const e = a.f()
const f = a.C().GetUrl

const function g(h, i)
	const j = e.Notify
if setclipboard then
		setclipboard(i)
		j(h, c.Text"Copied".. " " .. i)
	else
		j(h, i)
	end
end

d.OnChange("discord_copy", function()
	g("Discord", "discord.gg/KevBAZ3SE9")
end)

d.OnChange("dashboard_copy", function()
	g("Dashboard", f("", "dashboard"))
end)

return nil
end a.D=function()local c=a.cache.D if not c then c={c=b()}a.cache.D=c end return c.c end end do local function b()
const c = a.f()
const d= {}

const function e(f)
	const g = d[f]
	if g then
		pcall(task.cancel, g)
		d[f] = nil
	end
end

const function f(g, h)
	e(g)

const i = coroutine.create(function()
		const i, j = xpcall(function()
			h()
			return nil
		end, function(i)
			return debug.traceback(tostring(i), 2)
		end)

if d[g] == coroutine.running() then
			d[g] = nil
		end

if not i then
			const k = c.Notify
k(`Task Failed`, `{g}: {j}`, { Type = "error", Persistent = true })
		end
	end)

d[g] = i
	task.spawn(i)
end

const function g(h)
return d[h]
end

const function h()
	for i in d do
		e(i)
	end
end

return {
	Add = f,
	Get = g,
	Cancel = e,
	CancelAll = h,
}
end a.E=function()local c=a.cache.E if not c then c={c=b()}a.cache.E=c end return c.c end end do local function b()
const c = a.f()
const d = c.Context

const e = a.a()
const f = e.UserInputService
const g = e.RunService.Heartbeat
const h = e.RunService.PreRender

const function i(j, k)
if k.Jump then
		return true
	end

const l = k:GetState()
	return l == Enum.HumanoidStateType.Freefall
		or l == Enum.HumanoidStateType.Landed
		or j:FindFirstChild"Glider"~= nil
end

const function j(k, l)
const m, n = l.X - k.X, l.Z - k.Z
	return m * m + n * n
end

const function k(l)
return l.Health == 0 or d.Cancelled == true
end

const function l()
	const m= {}
	for n, o in getconnections(f.JumpRequest) do
		table.insert(m, o)
		o:Disable()
	end

c.Humanoid.Jump = true
	for n, o in m do o:Enable() end
end

const function m(n, o)
const p = os.clock() + 4

while not k(o) and os.clock() < p do
		if not i(n, o) then
			return true
		end

g:Wait()
	end

return false
end

const function n(o, p, q, r)
const s, t = q.X, q.Z

while not k(o) do
		const u = p.Position
		const v, w = s - u.X, t - u.Z

if v * v + w * w < 16 or r <= 0 then
			return true
		end

o:Move(Vector3.new(v, 0, w).Unit, false)
		r -= h:Wait()
	end

return false
end

const o = 6

const function p(
	q,
	r,
	s,
	t,
	u,
	v,
	w,
	x
)
const y = t * t
	const z = not w and not x
	const A, B, C = s.X, s.Y, s.Z
	local D, E, F = 0, 0, 0
	local G = r.Position
	local H = G

while not k(q) and not (x and d.Cancelled2) do
		const I, J = A - H.X, C - H.Z
		const K = if u then B - H.Y else 0
		const L = I * I + J * J

if L + K * K < y then
			return true
		end

if v and w and w > H.Y + 2 then
			if L > j(H, v) then
				return true
			end
		end

if (z and D >= 6) or (E > 0.1 and F >= o) or L == 0 then
			break
		end

q:Move(Vector3.new(I, 0, J).Unit, false)
		const M = h:Wait()
		D += M

H = r.Position
		if D > 0.2 and (H - G).Magnitude < 0.1 then
			E += M
			F += 1

if not z and E > 0.1 and F >= o then
				break
			end
		else
			G = H
			E, F = 0, 0
		end
	end

return false
end

const function q(
	r,
	s,
	t,
	u,
	v
)
local w = p(r, s, t, 4, false, u, v)
	local x = 0

for y = 1, 12 do
		const z = s.Position.Y
		if w or x >= 3 or k(r) or t.Y < z + 3 then
			break
		end

l()
		w = p(r, s, t, 4, false, u, v)
		x = if s.Position.Y > z + 1 then 0 else x + 1
	end

return w
end

return {
	InAir = i,
	HorizontalDistanceSquared = j,
	Stopped = k,
	Jump = l,
	WaitUntilLanded = m,

MoveTowardFor = n,
	WalkTo = p,
	WalkRoute = q,
}
end a.F=function()local c=a.cache.F if not c then c={c=b()}a.cache.F=c end return c.c end end do local function b()
const c = a.f()
const d = a.F().Stopped

const e = a.a()
const f = e.UserInputService
const g = e.RunService.Heartbeat
const h = e.LocalPlayer

const function i()
return f.MouseBehavior == Enum.MouseBehavior.LockCenter
end

const function j()
const k = h.PlayerGui.ShiftLockButton.MouseLockLabel

if k.Visible then
		return k
	else
		const l = h.PlayerGui:FindFirstChild"ControlGui"
const m = l and l:FindFirstChild"BottomLeftControl"
const n = m and m:FindFirstChild"MouseLockLabel"

if n and n:IsA"ImageButton"then
			return n
		end
	end

return nil
end

const function k(l)
if l == i() then
		return true
	end

const m = c.Humanoid
	local n = j()

if not n then
		UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
		const o = os.clock() + 1

while not n and os.clock() < o and g:Wait() do
			if d(m) then
				return false
			end

n = j()
		end
	end

if n then
		firesignal(n.MouseButton1Click)
		return true
	end

return false
end

return {
	ShiftLock = k,
}
end a.G=function()local c=a.cache.G if not c then c={c=b()}a.cache.G=c end return c.c end end do local function b()
const c = a.i()
.Find

return function(d, e, f, g)	if e.Field then
		return e.Field
	end

const h = c(d)
	if not h then
		f[g] = nil
	end

e.Field = h
	return h
end
end a.H=function()local c=a.cache.H if not c then c={c=b()}a.cache.H=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = a.h().State
const f = a.E()

const g = a.a()
const h = g.RunService
const i = g.UserInputService

const j = a.G().ShiftLock
const k = a.d()
.GetBuffInfo
const l = a.H()

const m = a.v().Items
const n = m.Bubble
const o = m.Balloon
const p = m.Bloom
const q = m.Flame

const r= {
	North = Vector3.new(0, 0, -1),
	West = Vector3.new(-1, 0, 0),
	South = Vector3.new(0, 0, 1),
	East = Vector3.new(1, 0, 0),
}

const function s()
	local t = false
	local u = 0

while h.Heartbeat:Wait() do
		if d.Status == "farm" then
			const v = i.MouseBehavior == Enum.MouseBehavior.LockCenter
			if t and not v then
				u = os.clock() + 2
			end
			t = v

const w = d.FieldName
			const x = d.FieldPosition

if not w or not x then
				continue
			end

const y = d.Root
			const z = y.Position
			local A, B

const C = e.face_bubbles
			const D = e.face_gbubbles

if C or D then
				for E, F in n do
					if not C and not F.Gold then
						continue
					end

const G = F.Position

if l(G, F, n, E) ~= w then
						continue
					end

const H = G.X - z.X
					const I = G.Z - z.Z
					const J = H * H + I * I

if J > 36 and (not B or J > B) then
						A = G
						B = J
					end
				end
			end

const E = e.face_balloons
			const F = e.face_gballoons

if (E or F) and k"Tidal Surge"then
				for G, H in o do
					if not E and H.Body.BrickColor.Name ~= "Gold" then
						continue
					end

const I = H.Body.Position

if l(I, H, o, G) ~= w then
						continue
					end

const J = I.X - z.X
					const K = I.Z - z.Z
					const L = J * J + K * K

if L > 25 and (not B or L > B) then
						A = I
						B = L
					end
				end
			end

if e.face_blooms then
				for G, H in p do
					const I = H.Position

if l(I, H, p, G) ~= w then
						continue
					end

const J = I.X - z.X
					const K = I.Z - z.Z
					const L = J * J + K * K

if L > 36 and (not B or L > B) then
						A = I
						B = L
					end
				end
			end

if e.face_fires then
				if e.face_refresh then
					local G = false
					local H

for I, J in q do
						if not J.Active or J.Dark or l(I, J, q, I) ~= w then
							continue
						end

const K = J.End - os.clock()
						const L = I.X - z.X
						const M = I.Z - z.Z
						const N = L * L + M * M

if K > 3 and N < 900 then
							G = true
						end

if N > 25 then
							if
								K < 3
								and N < 900								and (not B or not H or N < B)
							then
								H = true
								A = I
								B = N
							elseif not B or not H and N < B then
								H = nil
								A = I
								B = N
							end
						end
					end

if A and H then
						d.StopDig = nil
					else
						d.StopDig = G
					end
				else
					for G, H in q do
						if not H.Active or H.Dark or l(G, H, q, G) ~= w then
							continue
						end

const I = G.X - z.X
						const J = G.Z - z.Z
						const K = I * I + J * J

if K > 25 and (not B or K > B) then
							A = G
							B = K
						end
					end
				end
			end

if not A and e.face_center then
				const G = x.X - z.X
				const H = x.Z - z.Z
				const I = G * G + H * H

if I > 36 then
					A = x
				end
			end

if e.face_method == "BodyGyro" then
				local G = d.Gyro
				if not G or not G.Parent then
					G = Instance.new"BodyGyro"
d.Gyro = G

G.D = 0
					G.P = 5000
					G.Parent = y
				end

if A or e.face_direction then
					const H = if A
						then A
						else z + (r[e.face_direction_dir] or r.North)

d.Humanoid.AutoRotate = false
					G.MaxTorque = Vector3.new(0, math.huge, 0)
					G.CFrame = CFrame.new(z, H)
				else
					d.Humanoid.AutoRotate = true
					G.MaxTorque = Vector3.new(0, 0, 0)
				end
			elseif (A or e.face_direction) and os.clock() >= u then
				const G = if A
					then Vector3.new(A.X - z.X, 0, A.Z - z.Z).Unit
					else r[e.face_direction_dir] or r.North

const H = y.Position
				const I = H - G * 12 + Vector3.new(0, 8, 0)

j(true)
				const J = workspace.CurrentCamera
				J.CFrame = CFrame.lookAt(I, H)
			end
		else
			t = false
			d.StopDig = nil
			const v = d.Gyro

if v then
				d.Humanoid.AutoRotate = true
				v:Destroy()
				d.Gyro = nil
			else
				j(false)
			end
		end
	end
end

return function(t)
	if t and not f.Get"face"then
		f.Add("face", s)
	elseif
		not t
		and not e.face_balloons
		and not e.face_gballoons
		and not e.face_bubbles
		and not e.face_gbubbles
		and not e.face_blooms
		and not e.face_center
		and not e.face_direction
		and not e.face_fires
	then
		f.Cancel"face"
j(false)

d.StopDig = false
		const u = d.Gyro

if u then
			d.Humanoid.AutoRotate = true
			u:Destroy()
			d.Gyro = nil
		end
	end
end
end a.I=function()local c=a.cache.I if not c then c={c=b()}a.cache.I=c end return c.c end end do local function b()
const c = a.f()
const d = a.h().State

const e = a.e()
const f = a.a()
.LocalPlayer.Name

const g = a.v().Items
const h = g.Balloon

const function i(j)

const k = j:WaitForChild("PlayerName", 2)
	if not k or not k:IsA"StringValue"or k.Value ~= f or not c.Active then return end

const l = j:WaitForChild("BalloonBody", 2)
	if not l or not l:IsA"Part"or not c.Active then return end

h[j] = {
		Body = l,
	}
end

const function j(k)
	h[k] = nil
end

return function()
	const k = d.balloons
		or d.face_balloons
		or d.face_gballoons
		or d.hide_balloons

if k and not e.Get"balloons1"then
		const l = workspace.Balloons:FindFirstChild"FieldBalloons"
		if l then
			e.Add("balloons1", l.ChildAdded:Connect(i))
			e.Add("balloons2", l.ChildRemoved:Connect(j))

for m, n in l:GetChildren() do
				task.spawn(i, n)
			end
		end
	elseif not k then
		e.Disconnect"balloons1"
e.Disconnect"balloons2"
table.clear(h)
	end
end
end a.J=function()local c=a.cache.J if not c then c={c=b()}a.cache.J=c end return c.c end end do local function b()
const c = a.g()
const d = a.e()

const e = a.f()
const f = a.h().State

const g = a.v().Items
const h = g.Cloud

const function i(j)

local k = j:WaitForChild("Plane", 2)
	if not k or not k:IsA"Part"or not e.Active then return end

h[j] = {
		Plane = k,
	}

c.EnabledTasks.clouds = true
	c.CancelTask2"clouds"
end

const function j(k)
	h[k] = nil
end

return function()
	const k = f.clouds

if k and not d.Get"clouds1"then
		const l = workspace:FindFirstChild"Clouds"

if l then
			d.Add("clouds1", l.ChildAdded:Connect(i))
			d.Add("clouds2", l.ChildRemoved:Connect(j))

for m, n in l:GetChildren() do
				task.spawn(i, n)
			end
		end
	elseif not k then
		d.Disconnect"clouds1"
d.Disconnect"clouds2"

table.clear(h)
		c.EnabledTasks.clouds = nil
	end
end
end a.K=function()local c=a.cache.K if not c then c={c=b()}a.cache.K=c end return c.c end end do local function b()
const c = a.h().State
const d = a.v().Items
const e = a.e()
const f = a.g()

const g = d.Leaves
const h = d.Sparkles
const i = d.AntFire

const function j(k)
	const l = k.Name
	const m = k.Parent

if not m then
		return
	end

if l == "FireParticles" then
		i[m] = true
	elseif m:IsA"BasePart"then
		if l == "LeafBurst" then
			g[m] = {}

if c.leaves then
				f.EnabledTasks.leaves = true
				f.CancelTask2"leaves"
end
		elseif l == "Sparkles" then
			h[m] = {}
		end
	end
end

const function k(l)
	const m = l.Name
	const n = l.Parent

if not n then
		return
	end

if m == "FireParticles" then
		i[n] = nil
	elseif n:IsA"BasePart"then
		if m == "LeafBurst" then
			g[n] = nil
		elseif m == "Sparkles" then
			h[n] = nil
		end
	end
end

return function()
	if not c.leaves then
		table.clear(g)
		table.clear(h)
		f.EnabledTasks.leaves = nil
	end

if not c.ant and not c.quest_ants then
		table.clear(i)
	end

const l = c.leaves or c.ant or c.quest_ants

if l and not e.Get"flowers1"then
		const m = workspace:FindFirstChild"Flowers"

if m then
			e.Add("flowers1", m.DescendantAdded:Connect(j))
			e.Add("flowers2", m.DescendantRemoving:Connect(k))

for n, o in m:GetDescendants() do
				j(o)
			end
		end
	elseif not l then
		e.Disconnect"flowers1"
e.Disconnect"flowers2"
end
end
end a.L=function()local c=a.cache.L if not c then c={c=b()}a.cache.L=c end return c.c end end do local function b()a.b()

const d = a.d()
.Events
const e = a.e()

const f = a.h().State
const g = a.v().Items

const h = a.g()
const i = h.CancelTask2

const function j()
	if f.xflame then
		i"xflamelineup"	end
end

const function k(l)
	for m, n in l do
		if m == "X-Flame" then
			const o = n.Action

if o == "Use" then
				g.XFlame = nil
				g.XFlameActive = os.clock() + 12
				i"xflame"
elseif o == "Update" then
				g.XFlame = n.Values[1]
				j()
			elseif o == "Remove" then
				g.XFlame = nil
			end
		elseif m == "Scorching Star" then
			const o = n.Action

if o == "Update" then
				g.Scorching = n.Values[1]
				j()
			elseif o == "Remove" or o == "Use" then
				g.Scorching = nil
			end
		end
	end
end

return function()
	const l = f.scorching or f.xflame

h.EnabledTasks.xflame = f.scorching or nil
	h.EnabledTasks.xflamelineup = f.xflame or nil

if l and not e.Get"passives"then
		const m = d.PlayerAbilityEvent.OnClientEvent
		e.Add("passives", m:Connect(k))
	elseif not l then
		g.XFlame = nil
		g.XFlameActive = nil

g.Scorching = nil

e.Disconnect"passives"
end
end
end a.M=function()local c=a.cache.M if not c then c={c=b()}a.cache.M=c end return c.c end end do local function b()
const c = a.f()
const d = c.Context

const e = a.h().State
const f = a.e()
const g = a.i()
.Find

const h = a.g()
const i = h.EnabledTasks

const j = a.v().Items
const k = j.Sprout

const l = {
	["Sage green"] = 1,
	["Light grey metallic"] = 2,
	["Medium blue"] = 3,
	Alder = 4,

}

const m= {
	"Basic",
	"Rare",
	"Moon",
	"Gummy",
	"Epic+",
}

const function n(o)
	if o.Name ~= "Sprout" or not o:IsA"MeshPart"then
		return
	end

const p = o.Position
	const q = g(p)

if not q then
		return
	end

i.sprouts = true
	const r = l[o.BrickColor.Name] or 5

k[o] = {
		Rarity = r,
		RarityName = m[r],

Pos = p,
		Field = q,
	}

const s = c.Task1
	if j.SproutLooting or not s then
		return
	end

const t = j.SproutCurrentRarity
	const u = h.Priorities.sprouts

if
		(s.Name ~= "sprouts" or not t) and u and u < s.Priority
		or s.Name == "sprouts" and t and r > t
	then
		j.SproutCurrentRarity = nil
		d.Cancelled = true
	end
end

const function o(p)
	if p.Name == "Sprout" then
		k[p] = nil
	end
end

return function()
	const p = e.sprouts_enabled or e.sprouts_plant

if p and not f.Get"sprouts1"then
		const q = workspace:FindFirstChild"Sprouts"

if q then
			f.Add("sprouts1", q.ChildAdded:Connect(n))
			f.Add("sprouts2", q.ChildRemoved:Connect(o))

for r, s in q:GetChildren() do
				n(s)
			end
		end
	elseif not p then
		table.clear(k)
		i.sprouts = nil

f.Disconnect"sprouts1"
f.Disconnect"sprouts2"
end

j.SproutCurrentRarity = nil
	j.SproutLooting = nil

if e.sprouts_plant then
		i.sprouts = true
	end

const q = c.Task1
	h.Cancel("sprouts", i.sprouts, q, "Cancelled")

if not p and q and q.Name == "sprouts" then
		d.Cancelled = true
	end
end
end a.N=function()local c=a.cache.N if not c then c={c=b()}a.cache.N=c end return c.c end end do local function b()a.b()

const d = a.g()
const e = a.h().State

const f = a.v()
const g = f.List
const h = f.Items.Bloom

const i = a.d()
.Events
const j = getconnections(i.PoppablePlant_Spawn.OnClientEvent)[1].Function
const k = getconnections(i.PoppablePlant_Update.OnClientEvent)[1].Function
const l = getconnections(i.PoppablePlant_Remove.OnClientEvent)[1].Function

local m local n
local o

const function p(q, ...)
const r = e.blooms or e.quest_near_blooms

if r or e.face_blooms then
		h[q.ID] = {
			Position = q.Pos,
			Petals = q.Petals,
		}

if r then
			d.EnabledTasks.blooms = true
			d.CancelTask2"blooms"
end
	end

if not e.hide_blooms then
		return m(q, ...)
	end
end

const function q(...)
if not e.hide_blooms then
		return n(...)
	end
end

const function r(s, ...)
h[s] = nil
	return o(s, ...)
end

return function()
	if j and k and l then
		const s = isfunctionhooked(j)

if
			not e.blooms
			and not e.quest_near_blooms
			and not e.face_blooms
			and not e.hide_blooms
		then
			if s then
				for t, u in { j, k, l } do
					restorefunction(u)
					g[u] = nil
				end
			end

table.clear(h)
		elseif not s then
			m = hookfunction(j, newcclosure(p))
			g[j] = true

n = hookfunction(k, newcclosure(q))
			g[k] = true

o = hookfunction(l, newcclosure(r))
			g[l] = true
		end
	end
end
end a.O=function()local c=a.cache.O if not c then c={c=b()}a.cache.O=c end return c.c end end do local function b()
const c= {
	["Brown Bear Morph"] = "rbxassetid://1472425802",
	["Panda Bear Morph"] = "rbxassetid://1472580249",
	["Polar Bear Morph"] = "rbxassetid://1472532912",
	["Mother Bear Morph"] = "rbxassetid://2032949183",
	["Black Bear Morph"] = "rbxassetid://1472491940",
	["Science Bear Morph"] = "rbxassetid://1489734171",
	["Gummy Bear Morph"] = "rbxassetid://1837410537",
}

return c
end a.P=function()local c=a.cache.P if not c then c={c=b()}a.cache.P=c end return c.c end end do local function b()a.b()

const d = a.g()
const e = a.h().State
const f = a.P()

const g = a.v()
const h = g.List
const i = g.Items

const j = a.d()
.Events
const k = getconnections(j.DupedTokenCreate.OnClientEvent)[1].Function
const l = getconnections(j.DupedTokenDestroy.OnClientEvent)[1].Function
const m = getconnections(j.DupedTokenCharge.OnClientEvent)[1].Function
const n = getconnections(j.DupedTokenUncharge.OnClientEvent)[1].Function

local o local p
local q
local r

const s = i.DupedIdMap
const t = i.DupedTokens
const u = i.DupedBear
const v = i.DupedSmiley

const w = {
	Bucket = u,
	Task = "dupedbear",
}

const x = {
	Bucket = v,
	Task = "dupedsmiley",
}

const y = {
	Bucket = t,
	Task = "dupedtokens",
}

const z= {
	["rbxassetid://5877939956"] = x,
}

for A, B in f do
	z[B] = w
end

const function A(B)
if e.duped_tokens or e.quest_duped_tokens or e.smiley then
		const C = z[B.Icon] or y
		const D = C.Bucket

const E = C.Task
		const F = B.ID

const G = os.clock()
		const H = G + (B.EndTime - workspace.ServerTime.Value)
		const I = if C == y then string.match(B.Icon, "%d+") else nil

const J= {
			Position = B.Pos,
			Icon = B.Icon,
			IconId = I,
			Start = G,
			End = H,
			Bucket = D,
		}

D[F] = J
		s[F] = J

const K = if C == x
			then e.smiley
			else e.duped_tokens or e.quest_duped_tokens

if K then
			d.EnabledTasks[E] = true

if C ~= y then
				task.delay(H - G - 4, function()
					d.CancelTask2(E)
				end)
			else
				d.CancelTask2(E)
			end
		end
	end

if not e.hide_duped_tokens then
		return o(B)
	end
end

const function B(C, D)
const E = s[C]

if E then
		s[C] = nil
		const F = E.Bucket
		F[C] = nil
	end

return p(C, D)
end

const function C(D)
const E = s[D]

if E and not E.ChargeStart then
		E.ChargeStart = os.clock()
	end

if not e.hide_duped_tokens then
		return q(D)
	end
end

const function D(E)
const F = s[E]

if F then
		F.ChargeStart = nil
	end

if not e.hide_duped_tokens then
		return r(E)
	end
end

return function()
	if k and l and m and n then
		const E = isfunctionhooked(k)

const F = e.duped_tokens or e.quest_duped_tokens

if not F then
			d.EnabledTasks.dupedbear = nil
			d.EnabledTasks.dupedtokens = nil
		end

if not e.smiley then
			d.EnabledTasks.dupedsmiley = nil
		end

if not F and not e.smiley and not e.hide_duped_tokens then
			if E then
				for G, H in { k, l, m, n } do
					restorefunction(H)
					h[H] = nil
				end
			end

table.clear(s)
			table.clear(t)
			table.clear(u)
			table.clear(v)
		elseif not E then
			o = hookfunction(k, newcclosure(A))
			h[k] = true

p = hookfunction(l, newcclosure(B))
			h[l] = true

q = hookfunction(m, newcclosure(C))
			h[m] = true

r = hookfunction(n, newcclosure(D))
			h[n] = true
		end
	end
end
end a.Q=function()local c=a.cache.Q if not c then c={c=b()}a.cache.Q=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = a.h().State
const f = a.a()
.LocalPlayer

const g = a.v()const h = g.List

const i = g.Items.Mark
const j = g.Items.PreciseMark

const k = "http://www.roblox.com/asset/?id=8173559749"
const l = a.d()
.Events

const m = getconnections(l.StationEvent.OnClientEvent)[1].Function
local n
const function o(p, q, ...)
if q == "Spawn" then
		if not e.hide_marks then
			n(p, q, ...)
		end

const r = p
const s = r.Model
		const t = r.Id

if r.Targets then
			local u = false
			for v, w in r.Targets do
				if w == f then
					u = true
					break
				end
			end

if not u then
				return
			end
		end

const u = s:WaitForChild("Base", 1)
		if not u or not u:IsA"Part"or not d.Active then
			return
		end

i[t] = {
			Position = u.Position,
			Radius = r.Radius,
		}

const v = s:WaitForChild("Sign", 1)
		const w = if v then v:WaitForChild("FrontDecal", 1) else nil

if not w or not w:IsA"Decal"or not d.Active then
			return
		end

if w.Texture == k then
			j[t] = true
		end
	else
		if q == "AnimDestroy" then
			const r = p
const s = r.Id

i[s] = nil
			j[s] = nil
		end

if q == "AnimDestroy" or not e.hide_marks then
			return n(p, q, ...)
		end
	end
end

return function()
	if m then
		const p = isfunctionhooked(m)

if
			not e.marks
			and not e.hide_marks
			and not e.smiley_marks
			and not e.scorching
		then
			if p then
				restorefunction(m)
				h[m] = nil
			end

table.clear(i)
			table.clear(j)
		elseif not p then
			n = hookfunction(m, newcclosure(o))
			h[m] = true
		end
	end
end
end a.R=function()local c=a.cache.R if not c then c={c=b()}a.cache.R=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = d.OnChange
const f = d.State

const g = a.f()
const h = g.Context

const i = a.g()
const j = i.EnabledTasks

const k = a.I()
const l = a.J()
const m = a.K()
const n = a.L()
const o = a.M()
const p = a.N()

const q = a.O()
const r = a.Q()
const s = a.R()

do
	e("field", function(t)
		const u = g.Task1

if t and u and u.Name == "setfield" then
			h.Cancelled = true
		end
	end)

do
		const function t(u)
			l()
			k(u)
		end

for u, v in { "face_balloons", "face_gballoons" } do
			e(v, t)
		end

for u, v in { "face_bubbles", "face_gbubbles", "face_center", "face_direction", "face_fires" } do
			e(v, k)
		end

e("face_blooms", function(u)
			q()
			k(u)
		end)
	end
end

do
	const t = {
		"fuzzbombs",
		"combo",
		"coconuts",
		"showers",
	}

for u, v in t do
		e(v, function(w)
			if not w then
				j[v] = nil
			end
		end)
	end

const function u()
		j.interrupt = f.scorching or f.pop_star or f.gummy_star or nil
	end

const function v()
		if not f.bubbles and not f.pop_star then
			j.bubbles = nil
		end
	end

e("gummy_star", u)
	e("bubbles", v)

e("pop_star", function()
		v()
		u()
	end)

e("clouds", m)
	e("leaves", n)

const function w()
		j.overlap = f.balloons or f.marks or nil
	end

e("balloons", function()
		l()
		w()
	end)

e("marks", function()
		s()
		w()
	end)

for x, y in { "hide_marks", "smiley_marks" } do
		e(y, s)
	end

e("scorching", function()
		o()
		s()
		u()
	end)

e("xflame", o)

for x, y in { "smiley", "duped_tokens", "quest_duped_tokens", "hide_duped_tokens" } do
		e(y, r)
	end

e("blooms", function(x)
		q()
		if not x and not f.quest_near_blooms then
			j.blooms = nil
		end
	end)

e("hide_blooms", q)
end

e("sprouts_enabled", p)
e("sprouts_plant", p)

return true
end a.S=function()local c=a.cache.S if not c then c={c=b()}a.cache.S=c end return c.c end end do local function b()
return true
end a.T=function()local c=a.cache.T if not c then c={c=b()}a.cache.T=c end return c.c end end do local function b()
return true
end a.U=function()local c=a.cache.U if not c then c={c=b()}a.cache.U=c end return c.c end end do local function b()
return true
end a.V=function()local c=a.cache.V if not c then c={c=b()}a.cache.V=c end return c.c end end do local function b()
return true
end a.W=function()local c=a.cache.W if not c then c={c=b()}a.cache.W=c end return c.c end end do local function b()
return true
end a.X=function()local c=a.cache.X if not c then c={c=b()}a.cache.X=c end return c.c end end do local function b()
const c = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
const d = "rbxassetid://10734950309"
const e = "rbxassetid://10709812485"

local f = Color3.fromHex"3956DC"
const g = f

const h = Color3.fromHex"070B19"
const i = Color3.fromHex"111B34"
const j = Color3.fromHex"080D20"
const k = Color3.fromHex"15203E"
const l = Color3.fromHex"101933"
const m = Color3.fromHex"192647"
const n = Color3.fromHex"283E6C"

const function o(p, q)
	const r = Instance.new"UICorner"
r.CornerRadius = UDim.new(0, q)
	r.Parent = p
	return r
end

const function p(q, r)
	const s = Instance.new"UIStroke"
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = r
	s.Parent = q
	return s
end

const function q(r, s)
	const t = Instance.new"UIListLayout"
t.SortOrder = Enum.SortOrder.LayoutOrder
	t.Padding = UDim.new(0, s)
	t.Parent = r
	return t
end

const function r(s, t)
	const u = Instance.new"UIPadding"
if t.Top then    u.PaddingTop = UDim.new(0, t.Top) end
	if t.Bottom then u.PaddingBottom = UDim.new(0, t.Bottom) end
	if t.Left then   u.PaddingLeft = UDim.new(0, t.Left) end
	if t.Right then  u.PaddingRight = UDim.new(0, t.Right) end
	u.Parent = s
	return u
end

const function s(t, u)
return UDim2.fromOffset(
		math.max(8, (t.X - u.X) / 2),
		math.max(8, (t.Y - u.Y) / 2)
	)
end

const t

= setmetatable({}, { __mode = "k" })

const function u(v)
	v.BackgroundColor3 = f
	t[v] = true

v.Destroying:Once(function()
		t[v] = nil
	end)
end

const function v(w)
	if w ~= f then
		f = w

for x in t do
			x.BackgroundColor3 = w
		end
	end
end

return {
	Ice = Color3.fromHex"99E8FF",
	Pink = Color3.fromHex"FF63ED",
	Indicator = c,
	SettingsIcon = d,
	IndentIcon = e,

OriginalColor = g,
	BackgroundColor = h,
	ModalBackgroundColor = i,
	TabsBackColor = j,
	ModalTabsBackColor = k,
	FolderColor = l,
	ObjectColor = m,
	ObjectLightColor = n,

MainColor = function()
		return f
	end,

SetMainColor = v,
	BindMainColor = u,

AddBorder = p,
	Muted = Color3.fromHex"ABBCDD",
	Text = Color3.fromHex"ECF4FF",
	AddCorner = o,
	AddListLayout = q,
	AddPadding = r,
	CenteredPosition = s,

Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	LayoutTween = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
}
end a.Y=function()local c=a.cache.Y if not c then c={c=b()}a.cache.Y=c end return c.c end end do local function b()
const c

= {}

return c
end a.Z=function()local c=a.cache.Z if not c then c={c=b()}a.cache.Z=c end return c.c end end do local function b()
const c = a.h().State
const d = a.Z()

const e = a.E()
const f = a.i()
.FieldNames

const g = a.C()const h = g.Req
const i = g.GetUrl

const j = a.f()
const k = j.Context

const l = a.a()
const m = l.Players
const n = l.LocalPlayer
const o = l.HttpService

local p
local q

const function r()
	const s = os.clock()
	const t, u = pcall(WebSocket.connect, i(tostring(n.UserId), "websocket"))

if not j.Active then
		return false
	end

const v = j.Console
if t then
		v.Log("Connected to websocket in", math.floor((os.clock() - s) * 100) / 100, "seconds")
		q = u
	else
		v.Error("Failed to connect to websocket:", u)
		task.wait(15)

r()
		return false
	end

q.OnMessage:Connect(function(w)

if not j.Active then return end
		const x = string.sub(w, 1, 1)

if x == "{" then

const y, z = pcall(o.JSONDecode, o, w)
			if not y or not z.type then
				return
			end

if z.type == "farm_field" then
				d.Following = true

const A = j.Task1
				if A and A.Name == "setfield" then
					k.Cancelled = true
				end

if f[z.field] and not c.follow_fields_bl[z.field] then
					d.Field = z.field
				end
			elseif z.type == "follow_stop" then
				d.Following = nil
			elseif z.type == "followed" then
				d.Followed = z.value
			elseif z.type == "planter_times" then

end

if q then
				q:Send(o:JSONEncode{
					_id = z._id,
					type = "ack",
				})
			end
		elseif x == "g" then
			const y = o:JSONEncode{
				username = "Atlas BSS",
				avatar_url = i"icon.png",
				embeds = {
					{
						author = {
							name = `{if string.sub(w, 2, 2) == "t" then "Webhook Test" else "Atlas BSS"} - {identifyexecutor()}`,
							icon_url = i"icon.png",
						},
						image = {
							url = "attachment://image.png",
						},
					},
				},
			}

const z = '--boundary\nContent-Disposition: form-data; name="payload_json"\n\n'
				.. y
				.. "\n"
				.. '--boundary\nContent-Disposition: form-data; name="file[0]"; filename="image.png"\n'
				.. "Content-Type: image/png\n\n"
				.. string.sub(w, 3)
				.. "\n--boundary--"

h({
				Method = "POST",
				Url = c.webhook_graph_url,
				Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
				Body = z,
			}, "Failed to send graph:")
		end
	end)

q.OnClose:Connect(function()

q = nil
		if not j.Active then return end
		v.Warn"Connection to websocket closed"

d.Field = nil
		d.Following = nil
		d.Followed = nil

const w = j.Task1
		if w and w.Name == "setfield" then
			k.Cancelled = true
		end

if p then
			p = nil
			return
		end

e.Add("websocket", function()
			task.wait(15)
			r()
		end)
	end)

const w = c.follow
	const x = if w ~= "None" then m:FindFirstChild(w) else nil

const y = o:JSONEncode{
		type = "follow",
		data = if w ~= "None" and x and x:IsA"Player"then x.UserId else nil,
	}

q:Send(y)
	return true
end

const function s()
	if q then
		p = true
		q:Close()
		q = nil
	end
end

const function t()
	e.Cancel"websocket"
s()

if c.enable_websocket then
		e.Add("websocket", r)
	end
end

return {
	Close = s,
	Connect = t,
}
end a._=function()local c=a.cache._ if not c then c={c=b()}a.cache._=c end return c.c end end do local function b()a.b()

const d = a.h().State

const e = a.f()
const f = e.Context

const g = a.d()
const h = g.LocalAnimation
const i = g.Events

const j = a.v()
const k = j.List
const l = j.Items

const m = getconnections(i.FlyingEntityMove.OnClientEvent)[1].Function
const n = getconnections(i.FlyingEntityMoveToPart.OnClientEvent)[1].Function
const o = getconnections(i.FlyingEntityCreate.OnClientEvent)[1].Function
const p = getconnections(i.FlyingEntityDestroy.OnClientEvent)[1].Function

const q = l.RbcMobsIdToBucket
const r = l.GoldCog

const s = l.Cog
const t = l.CogTurret
const u = l.Mech
const v = l.MegaMech
const w = l.PartyCog
const x = l.PartyCogTurret
const y = l.PartyMech
const z = l.PartyMegaMech

const function A(B, ...)
	local C = g.FlyingEntitiesByID[B]
if C then
		const D = C.TypeName
		if D ~= "Bee" or not d.hide_bees then

(C ):MoveTo(...)
		end

if (D == "Cogmower" or D == "Cogturret") and e.Status == "farm" then
			const E = e.Task1
			if E and E.Name == "rbc" then
				f.Cancelled2 = true
			end
		end
	end
end

const function B(C, ...)
	local D = g.FlyingEntitiesByID[C]
if D then
		const E = D.TypeName
		if E ~= "Bee" or not d.hide_bees then

(D ):MoveToPart(...)
		end

if (E == "Cogmower" or E == "Cogturret") and e.Status == "farm" then
			const F = e.Task1
			if F and F.Name == "rbc" then
				f.Cancelled2 = true
			end
		end
	end
end

const function C(D, E, F, G)

const H = g.CreateLocalFlyingEntity(D, E, F, G)
	local I = G.TypeName

if I ~= "Bee" then
		local J = G.ClientParams

local K = (
			I == "Cogmower" and (J and (J.Gold and r or (J.Party and w)) or s)
			or I == "Cogturret" and (J and (J.Party and x) or t)
			or I == "Mechsquito" and (J and (J.Party and y or u) or u)
			or I == "Mega Mechsquito" and (J and (J.Party and z or v) or v)
		)

if K then
			K[D] = H
			q[D] = K
		end
	end
end

const function D(E)
local F = g.FlyingEntitiesByID[E]
if F then
		if F.TypeName ~= "Bee" then
			local G = q[E]
			if G then
				G[E] = nil
				q[E] = nil
			end
		end

(F ):Destroy()
	end
end

const E, F = {}, {
	"LocalCogmowers",
	"LocalCogturrets",
	"LocalMechsquitos",
	"LocalMegaMechsquitos",
}

for G, H in F do
	const I = (require )((h )[H])
	E[H] = debug.getupvalue(I.Init, 1)
end

const function G()
	for H, I in E do
		for J, K in I do
			const L = K.Model.Name
			const M = string.find(L, "Party")
			const N = string.find(L, "Gold")

const O = (
				string.find(L, "Cogmower") and (N and r or (M and w) or s)
				or string.find(L, "Cogturret") and (M and x or t)
				or string.find(L, "Mechsquito") and (M and y or u)
				or string.find(L, "Mega Mechsquito") and (M and z or v)
			)

if O then
				const P = K.Entity.ID
				O[P] = K
				q[P] = O
			end
		end
	end
end

return function(H)
	if m and n and o and p then
		const I = isfunctionhooked(m)

if not H then
			if I then
				for J, K in { m, n, o, p } do
					restorefunction(K)
					k[K] = nil
				end
			end

table.clear(q)
			table.clear(r)

table.clear(s)
			table.clear(t)
			table.clear(u)
			table.clear(v)

table.clear(w)
			table.clear(x)
			table.clear(y)
			table.clear(z)
		elseif not I then
			G()

hookfunction(m, newcclosure(A))
			k[m] = true

hookfunction(n, newcclosure(B))
			k[n] = true

hookfunction(o, newcclosure(C))
			k[o] = true

hookfunction(p, newcclosure(D))
			k[p] = true
		end
	end
end
end a.aa=function()local c=a.cache.aa if not c then c={c=b()}a.cache.aa=c end return c.c end end do local function b()
const c = a.Y()
const d = a.h().OnChange
const e = a.e()

const f = a.a()
const g = f.Players
const h = f.LocalPlayer
const i = f.RunService
const j = f.Lighting

const k = a.d()
const l = a._()
const m = a.aa()

d("enable_websocket", l.Connect)

d("color", function(n)
	if type(n) == "string" then
		const o = Color3.fromHex(n)

c.SetMainColor(if o == Color3.fromRGB(125, 106, 192) then c.OriginalColor else o)
	end
end)

do
	d("hide_bees", function(n)
		m(n)

if n and not e.Get"hide_bees"then
			const o = workspace.Bees.ChildAdded:Connect(function(o)
				i.Heartbeat:Wait()
				o:Destroy()
			end)

workspace.Bees:ClearAllChildren()
			e.Add("hide_bees", o)

const p = k.LocalBees
			if not isfunctionhooked(p) then
				hookfunction(p, function() end)
			end
		end
	end)

d("hide_flowers", function(n)
		if n then
			local o = workspace:FindFirstChild"Flowers"
if o then
				o:Destroy()
			end

local p = k.UpdateFieldBoostParticles
			if not isfunctionhooked(p) then
				hookfunction(p, function() end)
			end
		end
	end)

d("hide_balloons", function(n)
		if n then
			local o = workspace.Balloons:FindFirstChild"FieldBalloons"
if o then
				o:Destroy()
			end
		end
	end)

d("hide_other_players", function(n)
		if n and not e.Get"hide_other_players"then
			for o, p in g:GetPlayers() do
				if p ~= h then
					(p.Character or p.CharacterAdded:Wait()):Destroy()
				end
			end

e.Add("hide_other_players", g.PlayerAdded:Connect(function(o)
				if o ~= h then
					e.Add(o.Name, o.CharacterAdded:Connect(function(p)
						p:Destroy()
					end))
				end
			end))
		end
	end)

d("hide_bss_ui", function(n)
		h.PlayerGui.ScreenGui.Enabled = not n
	end)

d("hide_main", function(n)
		if n and not e.Get"hide_main"then
			const o = k.Cache()
			o.Settings.PollenPopUps = false

k.Event.PlayerSettingsEvent("PollenPopUps", false)
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

workspace.Terrain.WaterWaveSize = 0
			workspace.Terrain.WaterWaveSpeed = 0
			workspace.Terrain.WaterReflectance = 0
			workspace.Terrain.WaterTransparency = 0

j.GlobalShadows = false
			j.FogEnd = math.huge
			j.FogStart = math.huge
			j.Brightness = 0

e.Add("hide_main", j.Changed:Connect(function()
				j.GlobalShadows = false
				j.FogEnd = math.huge
				j.FogStart = math.huge
				j.Brightness = 0
			end))
		end
	end)
end
return true
end a.ab=function()local c=a.cache.ab if not c then c={c=b()}a.cache.ab=c end return c.c end end do local function b()
const c = a.f()
const d = a.h()

const e = a.a()
const f = e.LocalPlayer
const g = e.HttpService

const h = "default"
const i = "atlas/_autoload.json"
const j = tostring(f.UserId)

if not isfile(`atlas/{h}.json`) then
	const k, l = d.WriteConfig(h, "{}")
	if not k then warn(`Failed to create default config: {l}`) end
end

local k= {}

if isfile(i) then
	const l, m = pcall(readfile, i)

if l then
		const n, o = pcall(g.JSONDecode, g, m)
		if n and type(o) == "table" then
			for p, q in o do
				if type(p) == "string" and p ~= "" and type(q) == "table" then
					const r, s = q[1], q[2]
					if type(r) == "string" and r ~= "" and type(s) == "string" and s ~= "" then
						k[p] = { r, s }
					end
				end
			end
		end
	end
end

const l = k[j]
const m = k[f.Name]

const function n(o)
const p, q = pcall(function()
		writefile(i, g:JSONEncode(o))
	end)

return p, if p then nil else tostring(q)
end

if not l or l[2] ~= f.Name or m then
	const o = l or m

k[j] = {
		if o then o[1] else h,
		f.Name,
	}

if m then
		k[f.Name] = nil
	end

const p, q = n(k)
	if not p then warn(`Failed to save autoload map: {q}`) end
end

const function o()
const p = {}
	for q, r in k do
		table.insert(p, r[2])
	end
	return p
end

const function p(q)
const r, s = n(q)
	if r then
		k = q
	end
	return r, s
end

const function q(r, s)
const t = table.clone(k)
	t[r] = s
	return p(t)
end

const function r(s)
if s == "" then
		return false, "Username cannot be empty"
	elseif s == f.Name then
		return false, "Cannot add your own username"
	elseif k[s] then
		return false, "Username already added"
	else
		for t, u in k do
			if u[2] == s then
				return false, "Username already added"
			end
		end
	end

const t = c.SelectedConfig
	const u, v = q(s, { t, s })
	if not u then return false, v end

c.SelectedProfile = {
		UserId = nil,
		Username = s,
		Autoload = t,
	}

return true, nil
end

const function s()
const t = c.SelectedProfile
	const u = t.UserId or t.Username

if u == j then
		return false, "Cannot delete your own autoload profile"
	end

const v, w = q(u, nil)
	if not v then return false, w end

const x = k[j]
	c.SelectedProfile = {
		UserId = j,
		Username = f.Name,
		Autoload = if x then x[1] else c.ActiveConfig,
	}

return true, nil
end

const function t(u)
for v, w in k do
		if w[2] == u then
			c.SelectedProfile = {
				UserId = v,
				Username = u,
				Autoload = w[1],
			}
			return true, nil
		end
	end

return false, `Autoload not found for {u}`
end

const function u()
const v = c.SelectedConfig
	const w = c.SelectedProfile
	const x = w.UserId or w.Username

const y, z = q(x, { v, w.Username })
	if not y then return false, z end

w.Autoload = v
	return true, nil
end

const function v(w)

const x = k[j]
	if not x then return end

const y = x[1]
	const z, A = w(y)
	if z then
		c.SelectedProfile.Autoload = y
		c.SelectedConfig = y
		return
	else
		warn(`Failed to load autoload config: {A}`)
	end

const B, C = w(h)
	if not B then warn(`Failed to load default config: {C}`) end
end

const function w(x, y)
const z = k
	local A

for B, C in z do
		if C and C[1] == x then
			const D = A or table.clone(z)
			D[B] = { y, C[2] }
			A = D
		end
	end

if A then
		if not isfile(`atlas/{y}.json`) then
			return false, "Cannot redirect to a missing config"
		end

const B, C = p(A)
		if not B then return false, C end
	end

const B = c.SelectedProfile
	const C, D = pcall(delfile, `atlas/{x}.json`)

if not C and A then
		const E, F = p(z)
		if not E then
			if B.Autoload == x then
				B.Autoload = y
			end

return false, `{D}\n{F}`
		end
	elseif C and A and B.Autoload == x then
		B.Autoload = y
	end

return C, if C then nil else `Failed to delete config file: {D}`
end

return {
	GetMap = o,
	Add = r,
	Delete = s,

Select = t,
	Set = u,

LoadPlayerConfig = v,
	Redirect = w,
}
end a.ac=function()local c=a.cache.ac if not c then c={c=b()}a.cache.ac=c end return c.c end end do local function b()
const c = a.f()
const d = a.h()

const e = a.ac()
const f = a.i()
.FieldNames
const g = a.a()
.HttpService

const h = d.Values
const i = d.Defaults
const j = d.Sliders

const k = d.WriteConfig
const l = "default"

const function m()	if not isfolder"atlas"then
		return { l }
	end

const n, o = pcall(listfiles, "atlas")
	if not n or type(o) ~= "table" then return { l } end

const p = {}
	for q, r in o do
		const s = r:match"([^/\\]+)%.json$"		if s and s:sub(1, 1) ~= "_" then
			table.insert(p, s)
		end
	end

if #p == 0 then
		table.insert(p, l)
	end

return p
end

const function n(o)
if o:sub(1, 1) == "_" then
		return false, "Config name cannot start with an underscore"
	elseif o:match"[/\\]"then
		return false, "Config name cannot contain slashes"
	elseif o:match"%.json$"then
		return false, "Config name cannot end with .json"
	elseif o == "" then
		return false, "Config name cannot be empty"
	end

return true, nil
end

const function o(p)
if isfile(`atlas/{p}.json`) then
		return false, "Config already exists"
	end

const q, r = n(p)
	if not q then return false, r end

const s, t = k(p, "{}")
	if not s then return false, t end

c.SelectedConfig = p
	return true, nil
end

const function p(q)
if q == c.ActiveConfig then
		return false, "Cannot delete the active config"
	end

const r = `atlas/{q}.json`
	if not isfile(r) then return false, "Config file not found" end

const s, t = e.Redirect(q, c.ActiveConfig)
	if not s then return false, t end

c.SelectedConfig = c.ActiveConfig
	return true, nil
end

const function q(r, s)

const t = `atlas/{r}.json`
	if not isfile(t) then return nil, "Config file not found" end

if s then

const u, v = d.SaveConfig(true)
		if not u then return nil, v end
	end

const u, v = pcall(readfile, t)
	if not u then return nil, `Failed to read config file: {v}` end

return v, nil
end

const function r(s, t)
const u, v = q(s, s == c.ActiveConfig)

if u == nil then
		return false, v
	end

return k(t, u)
end

const function s(t)
local u = `{t}_copy`
	while isfile(`atlas/{u}.json`) do
		u = `{u}_copy`
	end

const v, w = r(t, u)
	if not v then return false, w end

c.SelectedConfig = u
	return true, nil
end

const function t(u, v)
if isfile(`atlas/{v}.json`) then
		return false, "Config already exists"
	end

const w, x = n(v)
	if not w then return false, x end

const y, z = r(u, v)
	if not y then return false, z end

const A, B = e.Redirect(u, v)
	if not A then return false, B end

if c.ActiveConfig == u then
		c.ActiveConfig = v
	end

c.SelectedConfig = v
	return true, nil
end

const function u(v)
if not isfile(`atlas/{v}.json`) then
		return false, "Config file not found"
	end

return k(v)
end

const function v(w, x)

const y, z = pcall(g.JSONDecode, g, w)
	if not y or type(z) ~= "table" then return false, `Failed to decode JSON: {z}` end

if x then
		c.ActiveConfig = x
	end

const A

= {}

for B, C in i do
		const D = h[B]
		const E= z[B]
		local F = C

if type(E) == "table" and type(C) == "table" then
			const G= {}

for H, I in E do
				if type(H) == "string" and I == true then
					G[H] = true
				end
			end

F = G
		elseif type(E) == "number" and type(C) == "number" and E == E then
			const G = j[B]
			if G then
				const H = if G.Options then G.Options.Step else nil
				F = d.GetSliderValue(E, G.Min, G.Max, H)
			else
				F = E
			end
		elseif type(E) == "string" and type(C) == "string" then
			if B == "field" then
				if f[E] then
					F = E
				end
			elseif B ~= "color" or pcall(Color3.fromHex, E) then
				F = E
			end
		elseif type(E) == "boolean" and type(C) == "boolean" then
			F = E
		end

if d.Set(B, F, true) then
			table.insert(A, {
				Id = B,
				Value = F,
				Old = D,
			})
		end
	end

for B, C in A do
		task.spawn(d.RunLoadedAction, C.Id, C.Value, C.Old)
	end

if not x then
		return d.SaveConfig(true, true)
	end

return true, nil
end

const function w(x)
const y, z = q(x, true)

if y == nil then
		return false, z
	end

return v(y, x)
end

return {
	ListConfigs = m,
	CreateConfig = o,
	DeleteConfig = p,

DuplicateConfig = s,
	RenameConfig = t,

SaveToConfig = u,
	ImportJSON = v,
	LoadConfig = w,
}
end a.ad=function()local c=a.cache.ad if not c then c={c=b()}a.cache.ad=c end return c.c end end do local function b()
const c = a.f()
const d = a.h()
const e = d.GetUpdateEvent
const f = d.OnChange

const g = a.ac()
const h = a.ad()

const function i()
	d.Set("config_select", c.SelectedConfig, true)
	d.Set("profile_select", c.SelectedProfile.Username, true)

const j = e"config_loaded"
const k = e"profile_current"

if j and k then
		j(`Loaded config: {c.ActiveConfig}`)
		k(`Config to autoload: {c.SelectedProfile.Autoload}`)
	end
end

const function j(k, l, m, n)
	const o = c.Notify
if not l then
		o("Error", m or "Config action failed", { Type = "error" })
		return
	end

if n then
		const p = n.CloseDropdown
		if p then
			const q = d.Events[p]
			const r = if q then q.DropdownClose else nil

if r then
				r()
			end
		end

const q = n.Message
		if q then
			o(k, if type(q) == "string" then q else q(), {
				Type = "success",
			})
		end
	end

if not (n and n.SkipRefresh) then
		i()
	end
end

const function k(l, m, n, o)
	f(l, function()
		const p, q = n()
		j(m, p, q, o)
	end)
end

const function l(
	m,
	n,
	o,
	p
)
	f(m, function(q)
		if type(q) == "string" then
			const r, s = o(q)
			j(n, r, s, p)
		end
	end)
end

f("config_select", function(m)
	if type(m) == "string" then
		c.SelectedConfig = m
		i()
	end
end)

k("config_load", "Config Loaded", function()
	return h.LoadConfig(c.SelectedConfig)
end, {
	Message = function()
		return `Loaded config: {c.ActiveConfig}`
	end,
})

k("config_duplicate", "Config Duplicated", function()
	return h.DuplicateConfig(c.SelectedConfig)
end, { CloseDropdown = "config_select" })

k("config_save", "Config Saved", function()
	return h.SaveToConfig(c.SelectedConfig)
end, {
	Message = function()
		return `Saved to config: {c.SelectedConfig}`
	end,
})

k("config_delete", "Config Deleted", function()
	return h.DeleteConfig(c.SelectedConfig)
end, { Message = "Deleted config", CloseDropdown = "config_select" })

l("config_create", "Config Created", h.CreateConfig, { CloseDropdown = "config_select" })

l("config_rename", "Config Renamed", function(m)
	return h.RenameConfig(c.SelectedConfig, m)
end, { CloseDropdown = "config_select" })

k("config_export", "Config Exported", function()
	setclipboard(d.Export())
	return true, nil
end, { Message = "Copied config to clipboard", SkipRefresh = true })

l("config_import", "Config Imported", function(m)
	return h.ImportJSON(m)
end, {
	Message = "Imported config from JSON",
	SkipRefresh = true,
})

l("profile_select", "Profile Selected", g.Select)
l("profile_add", "Profile Added", g.Add, { CloseDropdown = "profile_select" })
k("profile_set", "Profile Set", g.Set, { Message = "Set config for profile" })

k(
	"profile_delete",
	"Profile Deleted",
	g.Delete,
	{ Message = "Deleted autoload profile", CloseDropdown = "profile_select" }
)

return i
end a.ae=function()local c=a.cache.ae if not c then c={c=b()}a.cache.ae=c end return c.c end end do local function b()
return function(c, d, e, f, g, h)
	return math.clamp(c, 0, math.max(0, g - e)), math.clamp(d, 0, math.max(0, h - f))
end
end a.af=function()local c=a.cache.af if not c then c={c=b()}a.cache.af=c end return c.c end end do local function b()
const c = a.h()
const d = a.a()
const e = a.Y()

const f = TweenInfo.new(0)
const g = TweenInfo.new(0.21, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
const h = TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

const function i()
return c.Values.reduce_motion ~= true and not d.GuiService.ReducedMotionEnabled
end

const function j(k, l, m)
return d.TweenService:Create(k, if i() then l else f, m)
end

const function k(l, m, n)
	j(l, m, n):Play()
end

const function l(m, n)
	if not i() then
		return
	end

m.Position = if n then UDim2.fromOffset(10, 0) else UDim2.fromOffset(0, 9)
	k(m, g, { Position = UDim2.new() })

local o = m:FindFirstChild"Transition"
if not o then
		const p = Instance.new"Frame"
p.Name = "Transition"
		p.BackgroundColor3 = e.BackgroundColor
		p.BorderSizePixel = 0
		p.Size = UDim2.fromScale(1, 1)
		p.ZIndex = 8
		p.Interactable = false
		p.Parent = m
		o = p
	end
	if o:IsA"Frame"then
		o.BackgroundTransparency = 0.45
		k(o, g, { BackgroundTransparency = 1 })
	end
end

const function m(n, o)
	const p = e.AddBorder(o, e.MainColor())
	p.Transparency = 1
	n.Focused:Connect(function()
		p.Color = e.MainColor()
		k(p, e.Tween16, { Transparency = 0.08 })
	end)
	n.FocusLost:Connect(function()
		k(p, e.Tween16, { Transparency = 1 })
	end)
end

const function n(o)
	o.AutoButtonColor = false
	o.ClipsDescendants = true
	const p = e.AddBorder(o, Color3.fromRGB(235, 235, 235))
	p.Transparency = 1
	o.MouseEnter:Connect(function()
		if o.Interactable then
			k(p, e.Tween12, { Transparency = 0.56 })
		end
	end)
	o.MouseLeave:Connect(function()
		k(p, e.Tween16, { Transparency = 1 })
	end)

o.Activated:Connect(function(q)
		if not i() then
			return
		end

const r = o.AbsoluteSize
		local s, t = r.X / 2, r.Y / 2
		if
			q
			and (
				q.UserInputType == Enum.UserInputType.MouseButton1
				or q.UserInputType == Enum.UserInputType.Touch
			)
		then
			s = math.clamp(q.Position.X - o.AbsolutePosition.X, 0, r.X)
			t = math.clamp(q.Position.Y - o.AbsolutePosition.Y, 0, r.Y)
		end

const u = Instance.new"Frame"
u.Name = "Ripple"
		u.AnchorPoint = Vector2.new(0.5, 0.5)
		u.Position = UDim2.fromOffset(s, t)
		u.Size = UDim2.new()
		u.BackgroundColor3 = Color3.new(1, 1, 1)
		u.BackgroundTransparency = 0.7
		u.BorderSizePixel = 0
		u.Interactable = false
		const v = 2 * math.max(r.X, r.Y)
		e.AddCorner(u, v)
		u.Parent = o
		const w = j(u, h, {
			Size = UDim2.fromOffset(v, v),
			BackgroundTransparency = 1,
		})
		w.Completed:Once(function()
			u:Destroy()
		end)
		w:Play()
	end)
end

return {
	Enabled = i,
	Create = j,
	Play = k,
	Reveal = l,
	Focus = m,
	Button = n,
	Enter = g,
}
end a.ag=function()local c=a.cache.ag if not c then c={c=b()}a.cache.ag=c end return c.c end end do local function b()
const c = a.af()
const d = a.Y()
const e = d.AddCorner

const f = a.a()
const g = a.ag()
const h = f.RunService.PreRender

local i

const function j()
	if i then
		return i:Clone()
	end

const k = (Instance.new"Frame")
k.Name = "Bar"
	k.Active = true
	k.BorderSizePixel = 0
	k.ClipsDescendants = true
	const l = e(k, 4)
	l.BottomLeftRadius = UDim.new(0, 0)
	l.BottomRightRadius = UDim.new(0, 0)
	k.Size = UDim2.new(1, 0, 0, 25)

const m = Instance.new"TextLabel"
m.BackgroundTransparency = 1
	m.Font = Enum.Font.GothamBold
	m.TextColor3 = Color3.new(1, 1, 1)
	m.TextSize = 14
	m.TextXAlignment = Enum.TextXAlignment.Left
	m.Position = UDim2.fromOffset(10, -1.5)
	m.Size = UDim2.new(1, -45, 1, 0)
	m.Parent = k

const n = Instance.new"ImageButton"
n.BackgroundTransparency = 1
	n.Image = d.Indicator
	n.Rotation = 90
	n.Position = UDim2.new(1, -25, 0, 2.5)
	n.Size = UDim2.fromOffset(20, 20)
	n.Parent = k

i = k
	return k:Clone()
end

return function(k, l, m, n)
	const o = j()
	o.BackgroundColor3 = d.TabsBackColor

const p = o.TextLabel
	p.Text = l

local q = false
	local r
do
		const s = Instance.new"UIDragDetector"
s.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		s.Parent = o

local t
local u
local v
local w = false

const function x(y)
if t and u then
				const z = y - t
				if z.Magnitude >= 5 then w = true end
				if n then
					if not w then return u end
					const A = k.AbsoluteSize
					const B = n.AbsoluteSize
					const C,D = c(u.X.Offset + z.X, u.Y.Offset + z.Y,
						A.X, A.Y, B.X, B.Y)
					return UDim2.fromOffset(C,D)
				end
				return u + UDim2.fromOffset(z.X, z.Y)
			end
			return nil
		end

const function y()
			if v then
				k.Position = v
				v = nil
			end
		end

s.DragStart:Connect(function(z)
			w = false
			t = z
			u = k.Position
			v = nil
		end)

s.DragContinue:Connect(function(z)
			const A = v ~= nil
			v = x(z)

if v and not A then
				h:Once(y)
			end
		end)

s.DragEnd:Connect(function(z)
			v = x(z)
			y()

if n and q and t and not w then
				r(false)
			end
			t = nil
			u = nil
		end)
	end

const s = o.UICorner
	const t = o.ImageButton

r = function(u)

if q == u then return end
		q = u

g.Play(t, d.Tween16, {
			Rotation = if q then 180 else 90,
		})

s.BottomLeftRadius = UDim.new(0, if q then 4 else 0)
		s.BottomRightRadius = UDim.new(0, if q then 4 else 0)
		m(q)
	end

t.Activated:Connect(function()
		r(not q)
	end)

o.Parent = k
	return o, r
end
end a.ah=function()local c=a.cache.ah if not c then c={c=b()}a.cache.ah=c end return c.c end end do local function b()
const c = a.af()
const d = a.ag()
const e = a.ah()
const f = a.Y()

const function g(h, i, j)
const k = math.max(120, h.X - 16)
	const l = math.max(120, h.Y - 16)
	const m = math.min(i.X, k)
	const n = math.min(i.Y, l)

return Vector2.new(
		math.clamp(j.X, m, k),
		math.clamp(j.Y, n, l)
	)
end

return function(
	h,
	i,
	j,
	k,
	l,
	m
)
	local n = g(j.AbsoluteSize, l, k)
	local o = false
	const p = if m and m.HeaderHeight then m.HeaderHeight else 25

const function q()
const r = if o and m and m.CompactWidth then math.min(n.X, m.CompactWidth) else n.X
		return UDim2.fromOffset(r, if o then p else n.Y)
	end

const r = if m then m.OnSizeChanged else nil
	h.Size = q()

const s = Instance.new"Frame"
s.AnchorPoint = Vector2.new(1, 1)
	s.BackgroundTransparency = 1
	s.Position = UDim2.fromScale(1, 1)
	s.Size = UDim2.fromOffset(20, 20)
	s.ZIndex = 5
	s.Parent = h
	for t = 1, 3 do
		for u = 1, t do
			const v = Instance.new"Frame"
v.BorderSizePixel = 0
			v.BackgroundColor3 = f.Muted
			v.BackgroundTransparency = 0.4
			v.Size = UDim2.fromOffset(2, 2)
			v.Position = UDim2.fromOffset(19 - 4 * u, 3 + 4 * t)
			v.Parent = s
		end
	end

local t
local u
const v = m and m.CompactWidth ~= nil
	const w, x = e(h, i, function(w)
		if t then t:Cancel() end
		o = w
		s.Visible = not o
		const x = q()
		local y = h.Position
		if v then
			if not o then u = h.AbsolutePosition end
			const z = if o and u then u else h.AbsolutePosition
			const A = j.AbsoluteSize
			const B, C = c(z.X, z.Y, x.X.Offset, x.Y.Offset, A.X, A.Y)
			y = UDim2.fromOffset(B, C)
			const D = h:FindFirstChildOfClass"UICorner"
if D then
				d.Play(D, d.Enter, {CornerRadius = UDim.new(0, if o then p / 2 else 10)})
			end
		end
		if m and m.OnCollapsed then m.OnCollapsed(o) end
		const z = if v then TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) else d.Enter
		const A = d.Create(h, z, {
			Size = x,
			Position = y,
			BackgroundTransparency = if v then (if o then 0.18 else 0.09) else h.BackgroundTransparency,
		})
		t = A
		A:Play()
		return A
	end, if v then j else nil)

const function y(z, A)
if t then
			t:Cancel()
			t = nil
		end
		n = g(j.AbsoluteSize, l, Vector2.new(z, A))
		h.Size = q()

if r then r(n) end
		return n
	end

const z = Instance.new"UIDragDetector"
z.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	z.Parent = s

local A
local B

z.DragStart:Connect(function(C)
		A = C
		B = h.AbsoluteSize
	end)

z.DragContinue:Connect(function(C)
		const D = B + (C - A)
		y(D.X, D.Y)
	end)

const function C()
return n
	end

return {
		Bar = w,
		SetCollapsed = x,

SetSize = y,
		GetExpandedSize = C,
	}
end
end a.ai=function()local c=a.cache.ai if not c then c={c=b()}a.cache.ai=c end return c.c end end do local function b()
const c = a.ag()
const d = a.Y()
local e

return function(f, g, h)
	if not e then
		const i = Instance.new"TextButton"
e = i

i.BackgroundColor3 = d.ObjectColor
		i.BackgroundTransparency = 0.35
		i.BorderSizePixel = 0
		i.Font = Enum.Font.GothamBold
		i.TextColor3 = Color3.new(1, 1, 1)
		i.TextSize = 12
		i.Size = UDim2.new(0, 60, 0.8, 0)
		d.AddCorner(i, 4)
	end

const i = e:Clone()
	c.Button(i)
	i.Text = g
	i.Position = h
	i.Parent = f
	return i
end
end a.aj=function()local c=a.cache.aj if not c then c={c=b()}a.cache.aj=c end return c.c end end do local function b()
const c = a.a()
const d = c.GuiService

const e = a.Y()
const f = e.AddCorner
const g = e.AddPadding
const h = e.AddListLayout

const i = a.ai()
const j = a.aj()

const k = 8
local l

const function m()
	if not l then
		const n = Instance.new"Frame"
n.Name = "Modal"
		n.Active = true
		n.BackgroundColor3 = e.ModalBackgroundColor
		n.BorderSizePixel = 0
		n.ClipsDescendants = true
		f(n, 4)

const o = Instance.new"ScrollingFrame"
o.AutomaticCanvasSize = Enum.AutomaticSize.Y
		o.BackgroundTransparency = 1
		o.BorderSizePixel = 0
		o.CanvasSize = UDim2.new()
		o.ScrollBarThickness = 6
		o.ScrollingDirection = Enum.ScrollingDirection.Y
		o.Size = UDim2.fromScale(1, 1)

const p = h(o, 4)
		p.HorizontalAlignment = Enum.HorizontalAlignment.Center

g(o, { Left = 10, Right = 10, Top = 35, Bottom = 10 })
		o.Parent = n

const q = Instance.new"TextBox"
q.BackgroundColor3 = e.ObjectColor
		q.BorderSizePixel = 0
		q.ClearTextOnFocus = true
		q.Font = Enum.Font.GothamBold
		q.TextColor3 = Color3.new(1, 1, 1)
		q.TextSize = 13
		q.PlaceholderText = "Search"
		q.Text = ""
		q.Size = UDim2.fromOffset(150, 20)
		f(q, 4)
		g(q, { Bottom = 4 })
		q.Parent = o

l = n
	end

return (l

):Clone()
end

return function(n, o, p, q)
	const r = m()
	const s = r.ScrollingFrame

const t = Vector2.new(300, if o then o.AbsoluteSize.Y else 520)
	const u = i(r, p, n, t, q or Vector2.new(300, 200))
	const v = u.GetExpandedSize().X

const w = n.AbsoluteSize
	local x = if o then o.AbsolutePosition.X + o.AbsoluteSize.X + k else k

if x + v > w.X then
		x = math.max(8, w.X - v - k)
	end

const y = if o then o.AbsolutePosition.Y + d:GetGuiInset().Y else k
	r.Position = UDim2.fromOffset(x, y)
	r.Parent = n

const z = j(u.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
	z.Activated:Once(function()
		r:Destroy()
	end)

return {
		Instance = r,
		Box = s,
		Bar = u.Bar,
	}
end
end a.ak=function()local c=a.cache.ak if not c then c={c=b()}a.cache.ak=c end return c.c end end do local function b()
return {
	{
		Version = "PTatlas 2.0 · Monochrome",
		Changes = {
			"F7 toggles the draggable mini widget.",
			"Pin three settings from search with the star.",
			"The chart shows honey collected in two-minute intervals.",
			"Use RU / EN to switch languages.",
		},
	},
	{
		Version = "v1.3.0",
		Changes = {
			"Initial release - basically all features are missing",
		},
	},
}
end a.al=function()local c=a.cache.al if not c then c={c=b()}a.cache.al=c end return c.c end end do local function b()
const c = a.B()
a.b()
const e = a.ak()
const f = a.al()

const function g(h, i, j)
	const k = Instance.new"TextLabel"
k.AutomaticSize = Enum.AutomaticSize.Y
	k.BackgroundTransparency = 1
	k.Font = if j then Enum.Font.GothamBold else Enum.Font.GothamMedium
	k.TextColor3 = Color3.new(1, 1, 1)
	k.TextSize = if j then 14 else 13
	k.TextXAlignment = Enum.TextXAlignment.Left
	k.TextWrapped = true
	k.Text = i
	k.Size = UDim2.new(1, 0, 0, if j then 22 else 17)
	k.Parent = h
end

local h

return function(i)
	if h then
		h:Destroy()
		h = nil
		return
	end

const j = e(i.Screen, i.Main, c.Text"Changelogs")
	h = j.Instance

const k = j.Box
	k.TextBox:Destroy()

for l, m in f do
		g(k, m.Version, true)

for n, o in m.Changes do
			g(k, `• {c.Text(o)}`, false)
		end
	end
end
end a.am=function()local c=a.cache.am if not c then c={c=b()}a.cache.am=c end return c.c end end do local function b()a.b()

const d = a.f()

return function(e, f, g)
local h = 0

return function(i)
if (g == "Enable" and i == false) or (g == "Disable" and i == true) then
			h = 0
			return true
		end

const j = if type(f) == "function" then f() else f
		const k = os.clock()

if k < h then
			h = 0
			return true
		end

h = k + 4
		const l = d.Notify
l(e, j, { Type = "warning" })
		return false
	end
end
end a.an=function()local c=a.cache.an if not c then c={c=b()}a.cache.an=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.ag()
const f = a.Y()

const g= setmetatable({}, { __mode = "k" })

const function h(i, j, k)
	const l = i.Parent
	const m = if l then g[l] else nil

if m then
		m(i, j, k)
	else
		i.Visible = j
	end
end

const function i(j, k, l)
	if not k then
		return
	end

const m = k.Id
	const n = if k.Value ~= nil then k.Value else true

const function o(p, q)
		if l then
			l(p)
		else
			h(j, p, q)
		end
	end

if type(m) == "boolean" then
		o(m == n, false)
	else
		o(d.Values[m] == n, false)
		j.Destroying:Once(d.Subscribe(m, function(p)
			o(p == n, true)
		end))
	end
end

const function j(k, l)
	const m= {}

const function n(o)
		const p = o.Animation
		o.Animation = nil

if p then
			p.Tween:Cancel()
			p.Tween:Destroy()
		end
	end

const function o(p)
		const q = m[p]
		if not q then
			return
		end

m[p] = nil
		n(q)

p.ClipsDescendants = q.Clipped
		p.Size = q.Size
		p.Visible = q.Visible
	end

g[k] = function(p, q, r)
		const s = m[p]

if not r then
			if s then
				s.Visible = q
				o(p)
			elseif p.Visible ~= q then
				p.Visible = q
			else
				return
			end
		elseif s then
			if s.Visible == q then
				return
			end

s.Visible = q
		elseif p.Visible ~= q then
			m[p] = {
				Visible = q,
				Size = p.Size,
				Clipped = p.ClipsDescendants,
			}
		else
			return
		end

l()
	end

const function p(q)
const r = m[q]

return if r
			then if r.Visible then r.Size.Y.Offset else nil
			else if q.Visible then q.Size.Y.Offset else nil
	end

const function q(r)
		for s, t in m do
			if not r or s.Parent ~= k then
				o(s)
				continue
			end

const u = t.Visible
			const v = t.Animation
			const w = if v then v.Visible else s.Visible

if w == u then
				if not v then
					o(s)
				end
				continue
			end

n(t)
			const x = UDim2.new(t.Size.X.Scale, t.Size.X.Offset, 0, 0)
			s.ClipsDescendants = true

if not s.Visible then
				s.Size = x
				s.Visible = true
			end

const y = e.Create(s, f.LayoutTween, {
				Size = if u then t.Size else x,
			})

y.Completed:Once(function()
				const z = t.Animation

if z and z.Tween == y and t.Visible == u then
					t.Animation = nil
					y:Destroy()
					o(s)
				end
			end)

t.Animation = { Tween = y, Visible = u }
			y:Play()
		end
	end

k.ChildAdded:Connect(l)
	k.ChildRemoved:Connect(function(r)
		if r:IsA"GuiObject"then
			o(r)
		end

l()
	end)

k.Destroying:Once(function()
		g[k] = nil
		q(false)
	end)

return {
		GetTargetHeight = p,
		ApplyPending = q,
		FinishTransition = o,
	}
end

return {
	Bind = i,
	Track = j,
	SetVisible = h,
}
end a.ao=function()local c=a.cache.ao if not c then c={c=b()}a.cache.ao=c end return c.c end end do local function b()
const c = a.B()
a.b()
const e = a.f()
const f = a.d()
.Cache
const g = a.ag()

const h = a.h()const i = h.State

const j = a.an()
const k = a.ao()
const l = a.Y()
const m = l.AddCorner

const n = 3982592
const o = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local p

const function q()
	if not p then
		const r = Instance.new"Frame"
p = r

r.BackgroundTransparency = 1
		r.Size = UDim2.new(1, -11, 0, 20)

const s = Instance.new"TextButton"
s.AutoButtonColor = false
		s.BackgroundTransparency = 1
		s.BorderSizePixel = 0
		s.Text = ""
		s.Size = UDim2.new(1, 0, 0, 20)
		s.Parent = r

const t = Instance.new"TextLabel"
t.Name = "Check"
		t.BorderSizePixel = 0
		t.Text = utf8.char(10003)
		t.Font = Enum.Font.SourceSans
		t.TextColor3 = Color3.new(1, 1, 1)
		t.TextSize = 15
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromOffset(8, 10)
		t.Size = UDim2.fromOffset(16, 16)
		m(t, 4)
		t.Parent = s

const u = Instance.new"TextLabel"
u.BackgroundTransparency = 1
		u.Font = Enum.Font.GothamMedium
		u.TextColor3 = l.Text
		u.TextSize = 12
		u.TextXAlignment = Enum.TextXAlignment.Left
		u.Position = UDim2.fromOffset(23, 0)
		u.TextTruncate = Enum.TextTruncate.AtEnd
		u.Size = UDim2.new(1, -23, 0, 20)
		u.Parent = s
	end

return (p

):Clone()
end

return function(
	r,
	s,
	t,
	u,
	v,
	w
)
	const x = q()
	local y = u == true

const z = if w then w.Confirm else nil
	const A = if w then w.ConfirmOn else nil
	const B = if z then j(s, z, A) else nil

const C = x.TextButton
	const D = C.Check
	l.BindMainColor(D)

const E = C.TextLabel
	c.Bind(E, s)

const F = if w then w.Indent else nil
	const G = if w then w.Tooltip else nil
	const H = if w then w.Settings else nil

if F then
		const I = Instance.new"ImageLabel"
I.BackgroundTransparency = 1
		I.Image = l.IndentIcon
		I.Position = UDim2.fromOffset(5, 4)
		I.Size = UDim2.fromOffset(12, 12)
		I.Parent = x
		C.Position = UDim2.fromOffset(22, 0)
	end

if G then
		const I = Instance.new"ImageButton"
I.AutoButtonColor = false
		I.BackgroundTransparency = 1
		I.Image = "rbxassetid://10723415903"
		I.ImageTransparency = 0.5
		I.Position = UDim2.new(1, if H then -39 else -15, 0, 2.5)
		I.Size = UDim2.fromOffset(15, 15)
		I.Parent = x

I.Activated:Connect(function()
			const J = e.Notify
J(s, G)
		end)
	end

const I = if F then 22 else 0
	const J = (if G then 20 else 0) + (if H then 24 else 0)
	C.Size = UDim2.new(1, -I - J, 0, 20)

if H then
		const K = Instance.new"TextButton"
K.AutoButtonColor = false
		K.BackgroundColor3 = l.ObjectColor
		K.BackgroundTransparency = 0.35
		K.BorderSizePixel = 0
		K.Text = ""
		K.Position = UDim2.new(1, -20, 0, 0)
		K.Size = UDim2.fromOffset(20, 20)
		m(K, 4)
		K.Parent = x

const L = Instance.new"ImageLabel"
L.BackgroundTransparency = 1
		L.Image = l.SettingsIcon
		L.ImageColor3 = Color3.fromRGB(200, 200, 200)
		L.Position = UDim2.fromOffset(3, 3)
		L.Size = UDim2.fromOffset(14, 14)
		L.Parent = K

K.Activated:Connect(function()
			h.RunAction(H)
		end)

K.MouseEnter:Connect(function()
			if g.Enabled() then
				g.Play(L, g.Enter, { Rotation = 36 })
			end
			g.Play(K, l.Tween16, {
				BackgroundColor3 = l.ObjectLightColor,
				BackgroundTransparency = 0,
			})
		end)

K.MouseLeave:Connect(function()
			g.Play(L, g.Enter, { Rotation = 0 })
			g.Play(K, l.Tween16, {
				BackgroundColor3 = l.ObjectColor,
				BackgroundTransparency = 0.35,
			})
		end)
	end

const K = l.AddBorder(D, Color3.fromRGB(133, 133, 133))

D.BackgroundTransparency = if y then 0 else 1
	D.TextTransparency = D.BackgroundTransparency
	K.Transparency = if y then 1 else 0
	const function L(M)
		const N = if y then 0 else 1
		if M and y and g.Enabled() then
			D.Size = UDim2.fromOffset(12, 12)
		end
		g.Play(D, if y then o else l.Tween12, { Size = UDim2.fromOffset(16, 16) })
		g.Play(D, l.Tween12, { BackgroundTransparency = N, TextTransparency = N })
		g.Play(K, l.Tween12, { Transparency = 1 - N })
	end

const function M()
if not w then
			return true
		end

local N

if w.Cannon and not i.cannon then
			N = "You must enable the red cannon"
		elseif w.Bee then

elseif w.Group then
			local O

for P, Q in f().Groups do
				if Q == n then
					O = true
					break
				end
			end

if not O then
				N = "You must join the bss group"
			end
		end

if N then
			const O = e.Notify
O(s, N, { Type = "warning" })
			return false
		end

return true
	end

const function N(O, P)
		if y == O or O and P and not M() then
			return
		end

y = O
		L(P)

if P and v then
			v(t, y)
		end
	end

const function O()
		const P = not y
		if not B or B(P) then
			N(P, true)
		end
	end
	C.Activated:Connect(O)

h.BindUpdate(x, t, function(P)
		if type(P) == "boolean" then
			N(P)
		end
	end)

k.Bind(x, w and w.ShowIf)
	x.Parent = r
	return x
end
end a.ap=function()local c=a.cache.ap if not c then c={c=b()}a.cache.ap=c end return c.c end end do local function b()
const c= {

{ Name = "Inspire", Icon = "2000457501" },
	{ Name = "Scratch", Icon = "1104415222" },
	{ Name = "Festive Mark", Icon = "6077288982" },

{ Name = "Blue Boost", Icon = "1442863423" },
	{ Name = "Red Boost", Icon = "1442859163" },
	{ Name = "Haste", Icon = "65867881" },
	{ Name = "Focus", Icon = "1629649299" },
	{ Name = "Melody", Icon = "253828517" },
	{ Name = "Baby Love", Icon = "1472256444" },
	{ Name = "Inflate Balloon", Icon = "8083436978" },
	{ Name = "Surprise Party", Icon = "8083943936" },
	{ Name = "Fuzz Bombs", Icon = "4889322534" },
	{ Name = "Pollen Haze", Icon = "4889470194" },
	{ Name = "Target Practice", Icon = "8173559749" },
	{ Name = "Flame Fuel", Icon = "4528208186" },
	{ Name = "Summon Frog", Icon = "4528414666" },
	{ Name = "Pollen Mark", Icon = "2499540966" },
	{ Name = "Honey Mark", Icon = "2499514197" },
	{ Name = "Mark Surge", Icon = "4528379338" },
	{ Name = "Festive Gift", Icon = "1874564120" },
	{ Name = "Inferno", Icon = "4519549299" },
	{ Name = "Triangulate", Icon = "4519523935" },
	{ Name = "Tornado", Icon = "3582519526" },
}

return c
end a.aq=function()local c=a.cache.aq if not c then c={c=b()}a.cache.aq=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.ak()
const f = a.ap()

const g = a.aq()
local h

return function(i)
	if h then
		h:Destroy()
		h = nil
		return
	end

const j = d.State.duped_tokens_wl
	const k = e(i.Screen, i.Main, "Allowed Duped Tokens")
	h = k.Instance

const l = k.Box
	const m = l.TextBox

const n= {}
	const o= {}

for p, q in g do
		const r = q.Name
		const s = `duped_tokens_wl_{r}`
		const t = type(j) == "table" and j[r] == true

const u = f(l, r, s, t, function(u, v)
			const w = table.clone(d.State.duped_tokens_wl)
			w[r] = if v then true else nil
			d.Set("duped_tokens_wl", w)
		end)

o[r] = d.GetUpdateEvent(s)
		n[u] = string.lower(r)
	end

m:GetPropertyChangedSignal"Text":Connect(function()
		const p = string.lower(m.Text)

for q, r in n do
			q.Visible = string.find(r, p, 1, true) ~= nil
		end
	end)

const p = d.Subscribe("duped_tokens_wl", function(p)
		if type(p) == "table" then
			for q, r in o do
				r(p[q] == true)
			end
		end
	end)

k.Instance.Destroying:Once(function()
		h = nil
		p()
	end)
end
end a.ar=function()local c=a.cache.ar if not c then c={c=b()}a.cache.ar=c end return c.c end end do local function b()
const c = a.B()
a.b()
const e = a.f()

const f = a.ag()

const g = a.ao()
const h = a.Y()
const i = h.AddCorner
const j = h.AddPadding
const k = h.AddListLayout

local l
const function m()
	if not l then
		const n = Instance.new"Frame"
l = n

n.BackgroundColor3 = h.BackgroundColor
		n.BackgroundTransparency = 1
		n.BorderSizePixel = 0
		n.ClipsDescendants = true
		n.Size = UDim2.new(1, 0, 0, 23)
		i(n, 8)
		const o = Instance.new"Frame"
o.Visible = false
		o.BackgroundTransparency = 1
		o.BorderSizePixel = 0
		o.Position = UDim2.fromOffset(1, 11)
		o.Size = UDim2.new(1, -2, 1, -12)
		i(o, 8)
		h.AddBorder(o, Color3.fromRGB(55, 55, 55))
		o.Parent = n

const p = Instance.new"TextButton"
p.AutoButtonColor = false
		p.Text = ""
		p.BackgroundTransparency = 1
		p.BorderSizePixel = 0
		p.ClipsDescendants = true
		p.Size = UDim2.new(1, 0, 0, 23)
		i(p, 4)
		p.Parent = n

const q = Instance.new"TextLabel"
q.BackgroundColor3 = h.BackgroundColor
		q.BorderSizePixel = 0
		q.TextTruncate = Enum.TextTruncate.AtEnd
		q.RichText = true
		j(q, { Left = 5, Right = 5 })
		q.Font = Enum.Font.GothamBold
		q.TextColor3 = Color3.fromRGB(235, 235, 235)
		q.TextSize = 12
		q.TextXAlignment = Enum.TextXAlignment.Left
		q.Position = UDim2.fromOffset(9, 0)
		q.Size = UDim2.new(1, -38, 0, 20)
		q.Parent = p

const r = Instance.new"ImageLabel"
r.BackgroundColor3 = h.BackgroundColor
		r.BorderSizePixel = 0
		r.Image = h.Indicator
		r.Rotation = 180
		r.Position = UDim2.new(1, -21, 0, 5)
		r.Size = UDim2.fromOffset(12, 12)
		r.ImageTransparency = 0.45
		r.Parent = p

const s = Instance.new"Frame"
s.Name = "Box"
		s.BackgroundTransparency = 1
		s.ClipsDescendants = true
		s.Position = UDim2.fromOffset(0, 21)
		s.Size = UDim2.new(1, 0, 1, -21)
		s.Visible = false
		i(s, 4)
		k(s, 3)
		j(s, { Top = 4, Left = 11 })
		s.Parent = n
	end

return (l

):Clone()
end

return function(
	n,
	o,
	p,
	q,
	r
)
	const s = m()
	const t = s.Box
	const u = t.UIPadding
	const v = t.UIListLayout

const w = s.TextButton
	const x = w.UICorner
	const y = w.ImageLabel

const z = if r then r.Right else nil
	const A = if r then r.Enabled else nil
	const B = if r then r.Enabled_D else nil

local C = 0
	const function D(E)
		C = E
		const F = c.Text(o):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		w.TextLabel.Text = if E > 0
			then `{F}  <font color="#DADADA" size="10">{E} {c.Text"on"}</font>`
			else F
	end
	c.Watch(w, function() D(C) end)
	s.Parent = if e.Desktop and z then q else p

local E = false
	const F= {}
	setmetatable(F, { __mode = "k" })

const function G(H, I)
		const J = f.Create(s, h.LayoutTween, {
			Size = UDim2.new(1, 0, 0, H),
			BackgroundTransparency = if I then 1 else 0,
		})

if I then
			J.Completed:Once(function(K)
				if K == Enum.PlaybackState.Completed and not E then
					t.Visible = false
					x.BottomLeftRadius = UDim.new(0, 4)
					x.BottomRightRadius = UDim.new(0, 4)
				end
			end)
		end

J:Play()
	end

local H

const I = g.Track(t, function()
		H()
	end)

const function J()
local K = 31+ u.PaddingTop.Offset + u.PaddingBottom.Offset
		local L = 0

for M, N in t:GetChildren() do
			if N:IsA"GuiObject"then
				const O = I.GetTargetHeight(N)
				if O ~= nil then
					K += F[N] or O
					L += 1
				end
			end
		end

if L > 1 then
			K += (L - 1) * v.Padding.Offset
		end

return K
	end

local K = false

H = function()

if K then return end
		K = true

task.defer(function()
			K = false

if E and s.Parent then
				const L = J()
				I.ApplyPending(true)
				G(L)
			else
				I.ApplyPending(false)
			end
		end)
	end

const function L(M, N)
		I.FinishTransition(M)
		F[M] = N
		H()
	end

const function M(N)
		s.Parent = if N and z then q else p
	end

const function N(O)

if E == O then return end
		E = O
		s.Frame.Visible = O

if O then
			t.Visible = true
			x.BottomLeftRadius = UDim.new(0, 0)
			x.BottomRightRadius = UDim.new(0, 0)
		end

G(if O then J() else 23, not O)

f.Play(y, h.Tween16, {
			Rotation = if O then 90 else 180,
		})
	end

w.Activated:Connect(function()
		N(not E)
	end)

if A or B and e.Desktop then
		N(true)
	end

local O = false
	local P = false
	local Q

const function R(S)
		Q = S
	end

const function S()
return O
	end

const function T(U)
		P = U
		s.Visible = not O and not P
	end

g.Bind(s, r and r.ShowIf, function(U)
		const V = O == U
		O = not U
		s.Visible = not O and not P

if V and Q then
			Q()
		end
	end)

const U= {
		Instance = s,
		Box = t,
		IsHidden = S,
		OnAvailabilityChanged = R,
		SetFiltered = T,
		SetLayout = M,
		SetCount = D,
		SetOpen = N,
		SetChildHeight = L,
	}

if n then
		table.insert(n.Folders, U)
	end
	return U
end
end a.as=function()local c=a.cache.as if not c then c={c=b()}a.cache.as=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.a()
.ReplicatedStorage.EggTypes

const f = a.d()
const g = f.MemoryMatchGameTypes
const h = f.StickerTypes

const i = a.ao()
const j = a.Y()
const k = a.ak()
const l = a.as()
const m = a.ap()

const n = {
	Basic = "Memory Match",
	BadgeGuild = "Mega Memory Match",
	Night = "Night Memory Match",
	["35Zone"] = "Extreme Memory Match",
	Winter = "Winter Memory Match",
}

const o = {
	"Basic",
	"BadgeGuild",
	"Night",
	"35Zone",
	"Winter",
}

local p
return function(q)
	if p then
		p:Destroy()
		p = nil
		return
	end

const r = k(q.Screen, q.Main, "Memory Match Items Blacklist")
	p = r.Instance

const s = r.Box
	const t = s.TextBox

const u= {}
	const v= {}
	const w= {}

for x, y in g do
		const z = n[x]
		if not z then
			continue
		end

const A = l(
			nil,
			z,
			s,
			nil,
			if x == "Basic"
				then {
					Enabled = true,
				}
				else nil
		)

const B = A.Box
		A.Instance.BackgroundColor3 = j.ModalTabsBackColor
		A.Instance.LayoutOrder = table.find(o, x) or 10

const C = `memorymatch_bl_{x}`
		const D = d.Values[C]

for E, F in y.Pool do
			const G = F.Name
			const H = `memorymatch_bl_{x}_{G}`
			const I = type(D) == "table" and D[G] == true

const J = m(B, G, H, I, function(J, K)
				const L = d.Values[C]
local _=type(L) == "table"

const M = table.clone(L)
				M[G] = if K then true else nil
				d.Set(C, M)
			end)

const K = F.Prize.Category
			const L = if K == "Sticker" then h[F.Prize.Type ] else nil
			const M = if K == "Eggs" then e:FindFirstChild(F.Prize.Type .. "Icon") else nil

const N = if L
				then L.Image
				elseif M and M:IsA"Decal"then M.Texture
				else nil

if N then
				const O = Instance.new"ImageLabel"
O.BackgroundTransparency = 1
				O.Image = N
				O.Position = UDim2.fromOffset(25, 0)
				O.Size = UDim2.fromOffset(20, 20)
				O.Parent = J

const P = J.TextButton.TextLabel
				P.Position = UDim2.fromOffset(50, 0)
				P.Size = UDim2.new(1, -50, 0, 20)
			end

u[J] = string.lower(F.Prize.Type) .. string.lower(x)
			v[G] = d.GetUpdateEvent(H)
		end

const E = d.Subscribe(C, function(E)
			if type(E) == "table" then
				for F, G in v do
					G(E[F] == true)
				end
			end
		end)

table.insert(w, E)
	end

t:GetPropertyChangedSignal"Text":Connect(function()
		const x = string.lower(t.Text)

for y, z in u do
			i.SetVisible(y, string.find(z, x, 1, true) ~= nil, false)
		end
	end)

r.Instance.Destroying:Once(function()
		p = nil
		for x, y in w do
			y()
		end
	end)
end
end a.at=function()local c=a.cache.at if not c then c={c=b()}a.cache.at=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = a.h().Values

const f = a.d()
const g = f.GetBuffInfo

const h= {
	{ Name = "Gumdrops", DefaultInterval = 2, Seconds = 2 },
	{ Name = "Stinger", DefaultInterval = 30, Seconds = 10 },
	{ Name = "Enzymes", DefaultInterval = 10 },
	{ Name = "Glue", DefaultInterval = 10 },
	{ Name = "Oil", DefaultInterval = 10 },
	{ Name = "Snowflake", DefaultInterval = 3, Seconds = 3 },
	{ Name = "Blue Extract", DefaultInterval = 10 },
	{ Name = "Red Extract", DefaultInterval = 10 },
	{ Name = "Jelly Beans", DefaultInterval = 1 },
	{ Name = "Cloud Vial", DefaultInterval = 3 },
	{ Name = "Tropical Drink", DefaultInterval = 10 },
	{ Name = "Purple Potion", DefaultInterval = 15 },
	{ Name = "Super Smoothie", DefaultInterval = 20 },
}

const function i(j)
return (string.gsub(j, " ", ""))
end

const function j(k)
return "materials_" .. string.lower(i(k))
end

const k = {}
for l, m in h do
	const n = j(m.Name)

k[l] = {
		Name = m.Name,
		EggType = i(m.Name),
		Seconds = if m.Seconds then 1 else 60,
		DefaultInterval = m.DefaultInterval,

Enabled = n,
		Interval = n .. "_interval",
		UseAfterInterval = n .. "_after_interval",

StarSaw = n .. "_star_saw",
		Pop = n .. "_pop",
		Scorch = n .. "_scorch",
		Gummy = n .. "_gummy",
	}
end

const function l(m)
if m == "Cloud Vial" then
		return g"Cloud Boost"~= nil or g"Cloud Boost+"~= nil
	elseif m == "Snowflake" then
		return g"Cool Breeze"~= nil
	end

return g(m) ~= nil
end

const function m(
	n,
	o,
	p,
	q
)
const r = p or f.Cache()
	const s = r.PlayerActiveTimes

const t = e.materials and not (o and o.Skip)
	const u = r.Abilities and r.Abilities["Star Saw"] ~= nil

const v = workspace:GetServerTimeNow()
	local w, x, y

for z, A in k do
		if (r.Eggs[A.EggType] or 0) <= 0 then
			continue
		end

const B = A.Name
		const C = s[B]

const D = if C then v - C else math.huge
		local E = false

if B == "Gumdrops" and D > 2.5 then
			E = (o and o.Gumdrops) or g"Unlimited Gumdrops"~= nil
		elseif B == "Stinger" and o then
			E = (o.Stingers and D > 29) or (o.StarSaw and u and D > 10)
		elseif B == "Enzymes" and o then
			E = o.Enzymes and D > 600
		elseif B == "Oil" and o then
			E = o.Oil and D > 600
		end

if not E and t and e[A.Enabled] then
			const F = e[A.Interval]
			const G = if type(F) == "number" then F else A.DefaultInterval

const H = G * A.Seconds
			E = if e[A.UseAfterInterval] then D >= H else nil

const I = B == "Stinger" and u
				and e[A.StarSaw] == true

const J = e[A.Pop] == true
			const K = e[A.Scorch] == true
			const L = e[A.Gummy] == true

if
				not E
				and D >= (if I then 10 else H)
				and (I or J or K or L)
			then
				if w == nil then
					w = g"Pop Star Aura"~= nil
					x = g"Scorching Star Aura"~= nil
					y = g"Gummy Star Aura"~= nil
				end

if I then
					E = w or x or y
				elseif (J and w) or (K and x) or (L and y) then
					E = not l(B)
				end
			end
		end

if E then
			const F = d.Console
F.Log("Using material:", B)

f.Event.PlayerActivesCommand{ Name = B }
s[B] = v
		end
	end

return true
end

return {
	List = h,
	EggType = i,
	ConfigPrefix = j,
	Run = m,
}
end a.au=function()local c=a.cache.au if not c then c={c=b()}a.cache.au=c end return c.c end end do local function b()a.b()

const function d(
	e,
	f,
	g
)
return {
		Kind = "tab",
		Title = e,
		Icon = f,
		Children = g,
	}
end

const function e(f, g)
return {
		Kind = "navbar",
		Title = f,
		Children = g,
	}
end

const function f(
	g,
	h,
	i
)
return {
		Kind = "folder",
		Title = g,
		Children = h,
		Options = i,
	}
end

const function g(h)
return {
		Kind = "space",
		Height = h,
	}
end

const function h(i, j, k)
return {
		Kind = "label",
		Text = i,
		ID = j,
		Options = k,
	}
end

const function i(j, k, l)
return {
		Kind = "button",
		Title = j,
		ID = k,
		Options = l,
	}
end

const function j(k, l, m, n)
return {
		Kind = "switch",
		Title = k,
		ID = l,
		Default = m,
		Options = n,
	}
end

const function k(
	l,
	m,
	n,
	o,
	p
)
return {
		Kind = "dropdown",
		Title = l,
		ID = m,
		Values = n,
		Default = o,
		Options = p,
	}
end

const function l(
	m,
	n,
	o,
	p,
	q,
	r
)
return {
		Kind = "slider",
		Title = m,
		ID = n,
		Min = o,
		Max = p,
		Default = q,
		Options = r,
	}
end

const function m(
	n,
	o,
	p,
	q
)
return {
		Kind = "textbox",
		Title = n,
		ID = o,
		Default = p,
		Options = q,
	}
end

const function n(
	o,
	p,
	q,
	r
)
return {
		Kind = "colorpicker",
		Title = o,
		ID = p,
		Default = q,
		Options = r,
	}
end

return {
	Tab = d,
	NavBar = e,
	Folder = f,
	Space = g,
	Label = h,
	Button = i,
	Switch = j,
	Dropdown = k,
	Slider = l,
	TextBox = m,
	ColorPicker = n,
}
end a.av=function()local c=a.cache.av if not c then c={c=b()}a.cache.av=c end return c.c end end do local function b()a.b()

const d = a.av()
const e = a.au()

const f = {
	{ Suffix = "pop", Name = "Pop Star" },
	{ Suffix = "scorch", Name = "Scorching Star" },
	{ Suffix = "gummy", Name = "Gummy Star" },
}

const g= {}

for h, i in e.List do
	const j = i.Name
	const k = e.ConfigPrefix(j)
	const l = if i.Seconds then "secs" else "mins"

const m= {
		d.Switch(j, k, false),
		d.Slider(`Interval ({l})`, k .. "_interval", i.Seconds or 1, 60, i.DefaultInterval, {
			Scale = true,
		}),
		d.Switch("Use After Interval", k .. "_after_interval", false),
	}

if j == "Stinger" then

table.insert(m, d.Switch("Auto Star Saw", k .. "_star_saw", false, {
			Tooltip = "Uses stingers when you have Star Saw and another SSA passive active.",
		}))
	else
		for n, o in f do
			table.insert(m, d.Switch("Use When " .. o.Name, `{k}_{o.Suffix}`, false))
		end
	end

table.insert(g, d.Folder(j, m))
end

return d.Tab("Materials", "", g)
end a.aw=function()local c=a.cache.aw if not c then c={c=b()}a.cache.aw=c end return c.c end end do local function b()
const c = a.B()
const d = a.ag()
a.b()
const f = a.h()
const g = f.GetSliderValue

const h = a.ao()
const i = a.Y()
const j = i.AddCorner

const k = 56
local l

const function m()
	if not l then
		const n = Instance.new"Frame"
l = n

n.BackgroundColor3 = i.ObjectColor
		n.BorderSizePixel = 0
		n.Size = UDim2.new(1, -11, 0, 20)
		j(n, 4)

const o = Instance.new"Frame"
o.BackgroundColor3 = i.ObjectLightColor
		o.BorderSizePixel = 0
		o.Size = UDim2.fromOffset(0, 20)
		j(o, 4)
		o.Parent = n

const p = Instance.new"TextLabel"
p.Name = "Title"
		p.BackgroundTransparency = 1
		p.Font = Enum.Font.GothamMedium
		p.TextColor3 = i.Text
		p.TextSize = 12
		p.TextXAlignment = Enum.TextXAlignment.Left
		p.Position = UDim2.new(0, 0, 0.5, -10)
		p.Size = UDim2.new(1, -54, 0, 20)
		p.TextTruncate = Enum.TextTruncate.AtEnd
		p.Parent = n

const q = p:Clone()
		q.Name = "Value"
		q.TextXAlignment = Enum.TextXAlignment.Right
		q.Text = "0"
		q.Font = Enum.Font.GothamBold
		q.TextSize = 11
		q.Position = UDim2.new(1, -50, 0.5, -10)
		q.Size = UDim2.fromOffset(45, 20)
		q.Parent = n

const r = Instance.new"Frame"
r.Name = "Drag"
		r.BackgroundTransparency = 1
		r.Size = UDim2.fromScale(1, 1)
		r.Parent = n

const s = Instance.new"UIDragDetector"
s.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		s.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
		s.Parent = r

const t = Instance.new"TextBox"
t.BackgroundColor3 = i.ObjectLightColor
		t.BorderSizePixel = 0
		t.ClearTextOnFocus = false
		t.Visible = false
		t.Font = p.Font
		t.TextColor3 = p.TextColor3
		t.TextSize = p.TextSize
		t.Size = UDim2.fromOffset(k - 4, 16)
		t.Position = UDim2.new(1, -k + 2, 0, 2)
		j(t, 4)
		t.Parent = n
	end

return (l

):Clone()
end

return function(
	n,
	o,
	p,
	q,
	r,
	s,
	t,
	u
)
	const v = m()
	const w = v.Frame
	i.BindMainColor(w)
	w.BackgroundTransparency = 0.5
	const x = v.Value

const y = v.Drag
	const z = v.TextBox

const A = v.Title
	c.Watch(A, function() A.Text = "   " .. c.Text(o) end)

const B = if u then u.Indent else nil
	const C = if u then u.Step else nil

local D
local E = 0

const function F()
		w.Size = UDim2.new(E, y.Size.X.Offset * E, 0, 20)
	end

const function G(H, I)

const J = g(H, q, r, C)
		if J == D then return end

D = J
		x.Text = tostring(J)
		z.Text = x.Text

const K = if J == r then 1 else math.clamp((J - q) / (r - q), 0, 1)
		E = K
		F()

if I and t then
			t(p, J)
		end
	end

const H = y.UIDragDetector
	local I, J

H.DragStart:Connect(function()
		d.Play(w, i.Tween12, { BackgroundTransparency = 0.16 })
		I = y.AbsolutePosition.X
		J = y.AbsoluteSize.X
	end)

H.DragContinue:Connect(function(K)
		if I and J and J > 0 then
			const L = math.clamp((K.X - I) / J, 0, 1)
			G(q + L * (r - q), true)
		end
	end)

H.DragEnd:Connect(function()
		I, J = nil, nil
		d.Play(w, i.Tween16, { BackgroundTransparency = 0.5 })
	end)

z.FocusLost:Connect(function()
		const K = tonumber(z.Text)
		if K and math.abs(K) < math.huge then
			G(K, true)
		end
		z.Text = x.Text
	end)

G(s)

if not (u and u.NoTextBox) then
		const function K(L)
			const M = L == true
			y.Size = UDim2.new(1, if M then -k - 2 else 0, 1, 0)

A.Size = UDim2.new(1, if M then -k - 5 else -54, 0, 20)
			x.Visible = not M
			z.Visible = M
			F()
		end

K(f.State.slider_text_boxes)
		v.Destroying:Once(f.Subscribe("slider_text_boxes", K))
	end

f.BindUpdate(v, p, function(K)
		if type(K) == "number" then
			G(K)
		end
	end)

local K= v
	if B then
		K = Instance.new"Frame"
K.BackgroundTransparency = 1
		K.Size = v.Size

const L = Instance.new"ImageLabel"
L.BackgroundTransparency = 1
		L.Image = i.IndentIcon
		L.Position = UDim2.fromOffset(5, 4)
		L.Size = UDim2.fromOffset(12, 12)
		L.Parent = K

v.Position = UDim2.fromOffset(22, 0)
		v.Size = UDim2.new(1, -22, 1, 0)
		v.Parent = K
	end

h.Bind(K, u and u.ShowIf)
	K.Parent = n
	return K
end
end a.ax=function()local c=a.cache.ax if not c then c={c=b()}a.cache.ax=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.au()
const f = a.aw().Children
const g = a.a()
.ReplicatedStorage.EggTypes

const h = a.ak()
const i = a.ax()
const j = a.ap()

const k = a.Y()
const l = k.AddListLayout

const m = 4
local n
const function o(p, q, r)
	d.Set(p, q, r)
end

return function(p)
	if n then
		n:Destroy()
		n = nil
		return
	end

const q = h(p.Screen, p.Main, "Materials")
	n = q.Instance

const r = q.Box
	const s = r.TextBox

const t = {}

for u, v in f do
		const w = e.List[u]
		const x = v.Children

if not x or #x == 0 then
			continue
		end

const y = Instance.new"Frame"
y.BackgroundColor3 = k.ObjectColor
		y.BorderSizePixel = 0
		y.Size = UDim2.new(1, -20, 0, 2)
		y.Visible = u ~= 1
		y.Parent = r

const z = Instance.new"Frame"
z.BackgroundTransparency = 1
		z.Size = UDim2.new(1, -20, 0, #x * (20 + m) - m)
		l(z, m)
		z.Parent = r

table.insert(t, {
			Name = string.lower(v.Title),
			Divider = y,
			Frame = z,
		})

for A, B in x do
			const C = B.Kind

if C == "switch" or C == "slider" then
				const D = B.ID
				const E = d.Values[D]
				local F

if C == "switch" then
					const G = j(z, B.Title, D, E == true, o, B.Options)
					F = G

if A == 1 then
						const H = e.EggType(w.Name)
						const I = g:FindFirstChild(H .. "Icon")

if I and I:IsA"Decal"then
							const J = Instance.new"ImageLabel"
J.BackgroundTransparency = 1
							J.Image = I.Texture
							J.Position = UDim2.fromOffset(25, 0)
							J.Size = UDim2.fromOffset(20, 20)
							J.Parent = G

const K = G.TextButton.TextLabel
							K.Position = UDim2.fromOffset(50, 0)
							K.Size = UDim2.new(1, -50, 0, 20)
						end
					end
				elseif C == "slider" then
					const G = if type(E) == "number" then E else B.Default or B.Min
					F = i(z, B.Title, D, B.Min, B.Max, G, o, B.Options)
				end

F.Size = UDim2.new(1, 0, 0, 20)
			end
		end
	end

s:GetPropertyChangedSignal"Text":Connect(function()
		const u = string.lower(s.Text)
		local v = true

for w, x in t do
			const y = string.find(x.Name, u, 1, true) ~= nil
			x.Frame.Visible = y
			x.Divider.Visible = y and not v

if y then
				v = false
			end
		end
	end)

q.Instance.Destroying:Once(function()
		n = nil
	end)
end
end a.ay=function()local c=a.cache.ay if not c then c={c=b()}a.cache.ay=c end return c.c end end do local function b()
const c = {
	["Dandelion Field"] = "rbxassetid://2908769047",
	["Sunflower Field"] = "rbxassetid://2908769405",
	["Mushroom Field"] = "rbxassetid://2908769124",
	["Clover Field"] = "rbxassetid://2908768973",
	["Blue Flower Field"] = "rbxassetid://2908768899",
	["Bamboo Field"] = "rbxassetid://2908768829",
	["Spider Field"] = "rbxassetid://2908769301",
	["Strawberry Field"] = "rbxassetid://2908769330",
	["Pineapple Patch"] = "rbxassetid://2908769153",
	["Stump Field"] = "rbxassetid://2908769372",
	["Cactus Field"] = "rbxassetid://2908768937",
	["Pumpkin Patch"] = "rbxassetid://2908769220",
	["Pine Tree Forest"] = "rbxassetid://2908769190",
	["Rose Field"] = "rbxassetid://2908818982",
	["Mountain Top Field"] = "rbxassetid://2908769086",
	["Coconut Field"] = "rbxassetid://2908769010",
	["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
	None = "rbxassetid://10747384394",
}

const d = {
	["Paper Planter"] = "rbxassetid://8310368347",
	["Ticket Planter"] = "rbxassetid://8346910600",
	["Sticker Planter"] = "rbxassetid://15742519363",
	["Festive Planter"] = "rbxassetid://8310370747",
	["Plastic Planter"] = "rbxassetid://8284642158",
	["Candy Planter"] = "rbxassetid://8284643507",
	["Red Clay Planter"] = "rbxassetid://8284644329",
	["Blue Clay Planter"] = "rbxassetid://8284645953",
	["Tacky Planter"] = "rbxassetid://8284648621",
	["Pesticide Planter"] = "rbxassetid://8284650236",
	["Petal Planter"] = "rbxassetid://8284657454",
	["Heat-Treated Planter"] = "rbxassetid://8284652694",
	["Hydroponic Planter"] = "rbxassetid://8284655951",
	["The Planter Of Plenty"] = "rbxassetid://8310373847",
	None = "rbxassetid://10747384394",
}

const e = {
	Blue = "rbxassetid://11782096305",
	Red = "rbxassetid://11782094454",
	White = "rbxassetid://11782092199",
	Glitched = "rbxassetid://11782097887",
}

return { Fields = c, Planters = d, Drives = e }
end a.az=function()local c=a.cache.az if not c then c={c=b()}a.cache.az=c end return c.c end end do local function b()
const c = a.B()
a.b()
const e = a.h()

const f = a.a()
const g = a.ag()

const h = a.ao()
const i = a.Y()
const j = i.AddCorner
const k = i.AddPadding
const l = i.AddListLayout

local m
local n

const o = `  {utf8.char(10003)}  `

const p = a.az()
const q = f.TextService

const function r()
	if not m then
		const s = Instance.new"Frame"
m = s

s.BackgroundTransparency = 1
		s.ClipsDescendants = true
		s.Size = UDim2.fromOffset(200, 20)

const t = Instance.new"TextButton"
t.AutoButtonColor = false
		t.BackgroundColor3 = i.ObjectColor
		t.BorderSizePixel = 0
		t.Font = Enum.Font.GothamMedium
		t.TextColor3 = i.Text
		t.TextSize = 12
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Size = UDim2.new(1, 0, 0, 20)
		j(t, 4)
		t.Parent = s

const u = Instance.new"ImageLabel"
u.BackgroundTransparency = 1
		u.Image = i.Indicator
		u.Rotation = 180
		u.Position = UDim2.new(1, -17, 0, 4)
		u.Size = UDim2.fromOffset(11, 11)
		u.ImageTransparency = 0.45
		u.Parent = t

t.Text = ""
		const v = Instance.new"TextLabel"
v.Name = "Caption"
		v.BackgroundTransparency = 1
		v.Font = Enum.Font.GothamMedium
		v.TextColor3 = i.Text
		v.TextSize = 12
		v.TextXAlignment = Enum.TextXAlignment.Left
		v.TextTruncate = Enum.TextTruncate.AtEnd
		v.Position = UDim2.fromOffset(8, 0)
		v.Parent = t

const w = v:Clone()
		w.Name = "Value"
		w.AnchorPoint = Vector2.new(1, 0)
		w.Font = Enum.Font.GothamBold
		w.TextColor3 = Color3.fromRGB(241, 241, 241)
		w.TextSize = 11
		w.TextXAlignment = Enum.TextXAlignment.Right
		w.Position = UDim2.new(1, -23, 0, 0)
		w.Parent = t

const x = Instance.new"Frame"
x.BackgroundColor3 = i.ObjectColor
		x.Visible = false
		x.BorderSizePixel = 0
		x.Position = UDim2.fromOffset(0, 24)
		x.Size = UDim2.new(1, 0, 1, -20)
		j(x, 4)
		x.Parent = s

const y = Instance.new"TextBox"
y.BackgroundColor3 = i.ObjectLightColor
		y.BorderSizePixel = 0
		y.Font = Enum.Font.GothamMedium
		y.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
		y.PlaceholderText = "Search..."
		y.TextColor3 = i.Text
		y.TextSize = 13
		y.TextXAlignment = Enum.TextXAlignment.Left
		y.Text = ""
		y.Position = UDim2.fromOffset(4, 4)
		y.Size = UDim2.new(1, -8, 0, 20)
		y.Visible = false
		j(y, 4)
		k(y, { Left = 7 })
		y.Parent = x

const z = Instance.new"ScrollingFrame"
z.BackgroundTransparency = 1
		z.BorderSizePixel = 0
		z.CanvasSize = UDim2.new()
		z.ScrollBarThickness = 6
		z.ScrollingDirection = Enum.ScrollingDirection.Y
		z.ScrollingEnabled = false
		z.Size = UDim2.fromScale(1, 1)
		z.Visible = false
		j(z, 4)
		l(z, 0)
		z.Parent = x
	end

return (m

):Clone()
end

const function s()
	if n then
		return n:Clone()
	end

const t = Instance.new"TextButton"
t.AutoButtonColor = false
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.Font = Enum.Font.GothamMedium
	t.TextColor3 = i.Text
	t.TextSize = 12
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Size = UDim2.new(1, 0, 0, 20)
	j(t, 4)

n = t
	return t:Clone()
end

const function t(u, v)
const w= {}
	const x = {}

if type(u) == "table" then
		const y = #u > 0

for z, A in u do
			const B = if y then A else z
			if type(B) == "string" and not w[B] then
				w[B] = true
				table.insert(x, B)
			end
		end

if not y then
			table.sort(x)
		end
	end

if v and not w[v] then
		table.insert(x, 1, v)
	end

return x
end

return function(
	u,
	v,
	w,
	x,
	y,
	z,
	A,
	B
)
	const C= A or {}
	local D = t(x, C.Start)

if #D == (C.Start and 1 or 0) and C.Values then
		D = t(C.Values(), C.Start)
	end

const E = C.Indent == true
	const F = C.Multiple == true or C.Blacklist == true
	const G = C.Blacklist == true
	const H = C.Clear == true

const I = r()
	h.Bind(I, C.ShowIf)

const J = I.TextButton
	const K = J.ImageLabel
	const L = J.Caption
	c.Bind(L, v)
	const M = J.Value
	local N = 0
	const function O()
		const P = math.max(0, J.AbsoluteSize.X - 36)
		const Q = math.min(N, P * 0.62)
		L.Size = UDim2.new(1, -36- Q, 1, 0)
		M.Size = UDim2.new(0, Q, 1, 0)
	end
	J:GetPropertyChangedSignal"AbsoluteSize":Connect(O)

const P = I.Frame
	const Q = P.ScrollingFrame

const R = P.TextBox

if C.Full or B then
		I.Size = UDim2.new(1, if E then -33 else -11, 0, 20)
	elseif C.Width then
		I.Size = UDim2.fromOffset(C.Width, 20)
	end

if E then
		const S = Instance.new"ImageLabel"
S.BackgroundTransparency = 1
		S.Image = i.IndentIcon
		S.Position = UDim2.fromOffset(5, 4)
		S.Size = UDim2.fromOffset(12, 12)
		S.Parent = I

P.Position = UDim2.fromOffset(22, 24)
		J.Position = UDim2.fromOffset(22, 0)
	end

local S = false
	local T = ""
	local U = if H then nil else y

const V= {}
	const W= {}

const function X(Y)
if F then
			const Z = type(U) == "table" and U[Y] == true
			return if G then not Z else Z
		end

return U == Y
	end

const function Y()
		if F then
			local Z = 0
			for _, aa in D do
				if X(aa) then
					Z += 1
				end
			end

M.Text = if Z == 0 then c.Text"None"elseif Z == #D then c.Text"All"else `{Z} {c.Text"of"} {#D}`
		else
			M.Text = if type(U) == "string" then U else ""
		end
		const aa = q:GetTextSize(M.Text, 11, Enum.Font.GothamBold, Vector2.new(1000, 20))
		N = if M.Text == "" then 0 else math.max(58, aa.X + 6)
		O()

for Z, _ in V do
			const ab = _.Name
			const ac = X(ab)
			const ad = _:FindFirstChildOfClass"ImageLabel"

const ae = if ac then o else "      "
			const af = if ad and ac then "     " else ""
			_.Text = ae .. af .. ab

if ad then
				ad.Position = UDim2.new(0, if ac then 20 else 5, 0.5, -7.5)
			end
		end
	end

local aa = 0
	const function ab()
		aa = 0

for ac, ad in V do
			const ae = T == "" or string.find(W[ac], T, 1, true) ~= nil
			ad.Visible = ae

if ae then
				aa += 1
			end
		end
	end

const function ac(ad, ae)
		const af = math.max(0, ad - ae)
		Q.CanvasSize = UDim2.fromOffset(0, ad)
		Q.ScrollingEnabled = af > 0
		Q.CanvasPosition = Vector2.new(0, math.clamp(Q.CanvasPosition.Y, 0, af))
	end

const function ad(ae)

if S == ae then return end
		S = ae

if not ae then
			T = ""
			R.Text = ""

if R:IsFocused() then
				R:ReleaseFocus()
			end
		end

g.Play(K, i.Tween16, {
			Rotation = if ae then 90 else 180,
		})

local af = 20
		P.Interactable = ae
		if ae then
			const Z = #D > 8
			const _ = aa * 20
			const ag = math.min(_, 160)
			const ah = if Z then 28 else 0
			Q.Size = UDim2.new(1, 0, 0, ag)
			Q.Position = UDim2.fromOffset(0, ah)
			Q.Visible = true
			R.Visible = Z
			P.Size = UDim2.new(1, 0, 0, ah + ag)
			P.Visible = true
			ac(_, ag)
			af = 24 + ah + ag
		end

if B then
			B(af)
		end

const ag = g.Create(I, i.LayoutTween, {
			Size = UDim2.new(I.Size.X.Scale, I.Size.X.Offset, 0, af),
		})
		if not ae then
			ag.Completed:Once(function(ah)
				if ah == Enum.PlaybackState.Completed and not S then
					P.Visible = false
				end
			end)
		end
		ag:Play()
	end

const function ae(af, ag)
		if U ~= af then
			U = af
			Y()
		end

if ag and z then
			z(w, af)
		end
	end

const function af(ag)
		const ah = X(ag)

if F then
			const Z = if type(U) == "table" then table.clone(U) else {}
			Z[ag] = if G == ah then true else nil
			ae(Z, true)
		else
			ad(false)

if H then
				if z then
					z(w, ag)
				end
			elseif not ah then
				ae(ag, true)
			end
		end
	end

if C.Values or #D > 8 then
		g.Focus(R, R)
		R:GetPropertyChangedSignal"Text":Connect(function()
			if S then
				T = string.lower(R.Text)
				ab()
				ac(aa * 20, Q.Size.Y.Offset)
			end
		end)

R.FocusLost:Connect(function(ag)
			if ag and S and not F then
				for ah, Z in V do
					if Z.Visible then
						af(D[ah])
						break
					end
				end
			end
		end)
	end

c.Watch(I, function()
		R.PlaceholderText = c.Text"Search..."
Y()
	end)
	local ag = true

J.Activated:Connect(function()
		if S then
			ad(false)
			return
		end

if C.Values then
			const ah = C.Values()
			const Z = t(ah, C.Start)

local _ = #Z ~= #D
			if not _ then
				for ai, aj in Z do
					if D[ai] ~= aj then
						_ = true
						break
					end
				end
			end

if _ then
				D = Z
				ag = true
			end
		end

if ag then
			const ah = #D > 8
			const ai= {}

for aj, Z in V do
				ai[Z.Name] = Z
			end

table.clear(V)
			table.clear(W)

for aj, Z in D do
				if ah then
					W[aj] = string.lower(Z)
				end

const _ = ai[Z]
				if _ then
					_.LayoutOrder = aj
					V[aj] = _
					ai[Z] = nil
				else
					const ak = s()
					V[aj] = ak

ak.Name = Z
					i.BindMainColor(ak)
					ak.LayoutOrder = aj
					ak.Parent = Q

if C.Field or C.Planter or C.Drives then

const al = if C.Field then p.Fields[Z]
							elseif C.Planter then p.Planters[Z]
							else p.Drives[Z]

if al then
							const am = Instance.new"ImageLabel"
am.BackgroundTransparency = 1
							am.Image = al
							am.Position = UDim2.new(0, if X(Z) then 20 else 5, 0.5, -7.5)
							am.Size = UDim2.fromOffset(15, 15)
							am.ZIndex = 2
							am.Parent = ak
						end
					end

ak.MouseEnter:Connect(function()
						g.Play(ak, i.Tween10, { BackgroundTransparency = 0.2 })
					end)
					ak.MouseLeave:Connect(function()
						g.Play(ak, i.Tween16, { BackgroundTransparency = 1 })
					end)

ak.Activated:Connect(function()
						af(Z)
					end)
				end
			end

for aj, ak in ai do ak:Destroy() end
			ag = false
			Y()
		end

if #D > 0 then
			ab()
			ad(true)
		end
	end)

const ah = e.GetEvents(w)

ah.Update = function(ai)
		if not H then
			ae(ai)
		end
	end
	ah.DropdownClose = function()
		ad(false)
	end

I.Parent = u
	return I
end
end a.aA=function()local aa=a.cache.aA if not aa then aa={c=b()}a.cache.aA=aa end return aa.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.d()
.StickerTypes

const ae = a.Y()
const af = a.ak()
const ag = a.aA()

const ah = a.a()
const ai = ah.TextService
const aj = ah.TweenService
const ak = ah.GuiService

const al = 4
const am = UDim2.fromScale(1, 1)
const b = UDim2.fromScale(1.3, 1.3)
local c = 0

return function(d, e)
const f = e == "stacker"
	const g = if f then "stacker_stickers" else "discard_stickers"

const h = d.Screen
	const i = af(h, d.Main, if f then "Stacker Stickers" else "Discard Stickers")

const j = i.Box
	const k = j.TextBox

const l= {}
	for m, n in ad do
		if
			n.CosmeticType == "Sticker"
			and not (n.Test or n.System or n.HiddenFromIndex)
			and not string.find(m, "Star Sign", 1, true)
			and (not f or n.StackBuffDesc)
		then
			table.insert(l, m)
		end
	end

table.sort(l, function(m, n)
		const o = ad[m].SortID or math.huge
		const p = ad[n].SortID or math.huge
		return if o == p then m < n else o < p
	end)

const m = Instance.new"Frame"
m.AutomaticSize = Enum.AutomaticSize.XY
	m.BackgroundTransparency = 1
	m.LayoutOrder = 2
	m.Parent = j

const n = Instance.new"UIGridLayout"
n.CellSize = UDim2.fromOffset(52, 52)
	n.CellPadding = UDim2.fromOffset(4, 4)
	n.FillDirectionMaxCells = 20
	n.HorizontalAlignment = Enum.HorizontalAlignment.Center
	n.SortOrder = Enum.SortOrder.LayoutOrder
	n.Parent = m

const o = Instance.new"TextLabel"
o.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
	o.BackgroundTransparency = 0.3
	o.BorderSizePixel = 0
	o.Font = Enum.Font.Highway
	o.TextColor3 = Color3.new(1, 1, 1)
	o.TextSize = 20
	o.TextWrapped = true
	o.Visible = false
	o.ZIndex = 10
	ae.AddCorner(o, 4)
	ae.AddPadding(o, { Left = 5, Right = 5, Top = 3, Bottom = 3 })
	o.Parent = h

const function p(q)
		aj:Create(q.Icon, ae.Tween10, { Size = am }):Play()
		o.Visible = false
	end

const function q(r)
		aj:Create(r.Icon, ae.Tween16, {
			Size = b,
		}):Play()

const s = if r.Buff then `{r.Name}\n{r.Buff}` else r.Name
		const t = ai:GetTextSize(s, o.TextSize, o.Font, Vector2.new(500, 200))
		o.Size = UDim2.fromOffset(t.X + 10, t.Y + 6)

const u = r.Button
		const v = ak:GetGuiInset()
		const w = u.AbsolutePosition + v

o.Position = UDim2.fromOffset(
			w.X + u.AbsoluteSize.X / 2 - o.Size.X.Offset / 2,
			w.Y - o.Size.Y.Offset - al
		)

o.Text = s
		o.Visible = true
	end

const r= {}
	local s = "All"

const function t()
		const u = ac.Values[g]
local _=type(u) == "table"

const v = string.lower(k.Text)

for w, x in r do
			const y = u[x.Name] == true
			const z = string.find(x.SearchName, v, 1, true) ~= nil

const A = z
				and (s == "All" or s == "Enabled" and y or s == "Disabled" and not y)

x.Check.Visible = y
			x.Button.Visible = A
		end
	end

c += 1
	const u = `sticker_modal_filter_{c}`

ag(j, "Filter", u, { "All", "Enabled", "Disabled" }, s, function(v, w)
		if type(w) == "string" then
			s = w
			j.CanvasPosition = Vector2.zero
			t()
		end
	end, { Width = 150 })

for v, w in ad do
		if
			w.CosmeticType ~= "Sticker"
			or w.Test
			or w.System
			or w.HiddenFromIndex
			or string.find(v, "Star Sign", 1, true)
		then
			continue
		end

const x = Instance.new"ImageButton"
x.BackgroundTransparency = 1
		x.LayoutOrder = w.SortID

const y = Instance.new"ImageLabel"
y.AnchorPoint = Vector2.new(0.5, 0.5)
		y.BackgroundTransparency = 1
		y.Image = w.Image
		y.Position = UDim2.fromScale(0.5, 0.5)
		y.Size = am
		y.Parent = x

const z = Instance.new"TextLabel"
z.AnchorPoint = Vector2.new(1, 1)
		z.BackgroundTransparency = 1
		z.TextScaled = true
		z.Text = "✅"
		z.Position = UDim2.fromScale(1, 1)
		z.Size = UDim2.fromScale(0.3, 0.3)
		z.Parent = x
		z.ZIndex = 2

const A= {
			Button = x,
			Icon = y,
			Check = z,

Name = v,
			SearchName = string.lower(v),
			Buff = w.StackBuffDesc,
		}

r[v] = A
		x.Parent = m

x.MouseEnter:Connect(function()
			q(A)
		end)

x.MouseLeave:Connect(function()
			p(A)
		end)

x.Activated:Connect(function()
			const B = ac.Values[g]
local _=type(B) == "table"

const C = table.clone(B)
			C[v] = not C[v] or nil
			ac.Set(g, C)
		end)
	end

k:GetPropertyChangedSignal"Text":Connect(function()
		j.CanvasPosition = Vector2.zero
		t()
	end)

const v = ac.Subscribe(g, t)
	t()

i.Instance.Destroying:Once(function()
		v()
		o:Destroy()
	end)

return i.Instance
end
end a.aB=function()local ab=a.cache.aB if not ab then ab={c=aa()}a.cache.aB=ab end return ab.c end end do local function aa()

const ab= {
	{ title = "Bear morph", value = "morph" },
	{ title = "Baby love", value = "love" },
	{ title = "Scorching star aura", value = "scorching" },
	{ title = "Inspire", value = "inspire" },
	{ title = "Focus", value = "focus" },
	{ title = "Red boost", value = "red" },
	{ title = "Blue boost", value = "blue" },
	{ title = "Duped tokens in field", value = "duped" },
	{ title = "Marks in field", value = "marks" },
}

return ab
end a.aC=function()local ab=a.cache.aC if not ab then ab={c=aa()}a.cache.aC=ab end return ab.c end end do local function aa()a.b()

const ac = a.av()
const ad = a.aC()

const ae= {}
const af = "smiley_"

for ag, ah in ad do
	const ai = ah.title
	const aj = ah.value

const ak= {
		ac.Switch(ai, af .. aj, false),
	}

if aj ~= "love" and aj ~= "morph" then
		const al = if aj == "scorching" then 1 else 0
		const am = if aj == "scorching" then 250 else 10
		const b = if aj == "scorching" then 100 else 2

table.insert(ak, ac.Slider("Minimum", af .. aj .. "_min", al, am, b, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = af .. aj }
		}))
	end

table.insert(ae, ac.Folder(ai, ak))
end

return ac.Tab("Smiley Conditions", "", ae)
end a.aD=function()local ab=a.cache.aD if not ab then ab={c=aa()}a.cache.aD=ab end return ab.c end end do local function aa()
const ab = a.B()
a.b()
const ad = a.h()
const ae = a.ao()
const af = a.Y()

local ag

return function(ah, ai, aj, ak)
	if not ag then
		const al = Instance.new"TextLabel"
ag = al

al.BackgroundTransparency = 1
		al.Font = Enum.Font.GothamMedium
		al.TextColor3 = af.Text
		al.TextSize = 12
		al.TextTruncate = Enum.TextTruncate.AtEnd
		al.TextXAlignment = Enum.TextXAlignment.Left
		al.Size = UDim2.new(1, -10, 0, 17)
	end

const al = ag:Clone()
	if #ai > 100 then
		al.TextWrapped = true
		al.TextTruncate = Enum.TextTruncate.None
		al.Size = UDim2.new(1, -10, 0, 96)
	end
	local am = ai
	ab.Watch(al, function() al.Text = ab.Text(am) end)

if aj then
		ad.GetEvents(aj).Update = function(b)
			if type(b) == "string" then
				am = b
				al.Text = ab.Text(am)
			end
		end
	end

local b = al
	if ak and ak.Indent then
		b = Instance.new"Frame"
b.BackgroundTransparency = 1
		b.Size = al.Size

const c = Instance.new"ImageLabel"
c.BackgroundTransparency = 1
		c.Image = af.IndentIcon
		c.Position = UDim2.fromOffset(5, 2.5)
		c.Size = UDim2.fromOffset(12, 12)
		c.Parent = b

al.Position = UDim2.fromOffset(22, 0)
		al.Size = UDim2.new(1, -22, 1, 0)
		al.Parent = b
	end

ae.Bind(b, ak and ak.ShowIf)
	b.Parent = ah
	return al
end
end a.aE=function()local ab=a.cache.aE if not ab then ab={c=aa()}a.cache.aE=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aD().Children

const ae = a.ak()
const af = a.ax()
const ag = a.ap()
const ah = a.aE()

const ai = a.ao()
const aj = a.Y()
const ak = aj.AddListLayout

const al = 4
local am

const function b(c, d, e)
	ac.Set(c, d, e)
end

return function(c)
	if am then
		am:Destroy()
		am = nil
		return
	end

const d = ae(c.Screen, c.Main, "Smiley Conditions")
	am = d.Instance

const e = d.Box
	e.TextBox:Destroy()

for f, g in ad do
		const h = g.Children

if not h or #h == 0 then
			continue
		end

const i = Instance.new"Frame"
i.AutomaticSize = Enum.AutomaticSize.Y
		i.BackgroundTransparency = 1
		i.Size = UDim2.new(1, -20, 0, 0)
		ak(i, al)
		i.Parent = e

if f == 1 then
			const j = ah(i, "Will always collect if smiley expires in less than 6 seconds")
			j.AutomaticSize = Enum.AutomaticSize.Y
			j.TextWrapped = true
		end

for j, k in h do
			const l = k.Kind

if l == "switch" or l == "slider" then
				const m = k.ID
				const n = ac.Values[m]
				local o

if l == "switch" then
					o = ag(i, k.Title, m, n == true, b, k.Options)

elseif l == "slider" then

const p = if type(n) == "number" then n else k.Default or k.Min
					o = af(i, k.Title, m, k.Min, k.Max, p, b, k.Options)
				end

o.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local j
local k = false

const function l()
			if k then
				return
			end

k = true
			task.defer(function()
				k = false

if i.Parent then
					j(true)
				end
			end)
		end

j = ai.Track(i, l).ApplyPending
	end

d.Instance.Destroying:Once(function()
		am = nil
	end)
end
end a.aF=function()local ab=a.cache.aF if not ab then ab={c=aa()}a.cache.aF=ab end return ab.c end end do local function aa()
return {
	"Red",
	"Blue",
	"White",
	"Green",
	"Black",
	"Yellow",
	"Scarlet",
	"Cyan",
	"Grey",
	"Violet",
	"Pink",
	"Merigold",
	"Periwinkle",
}
end a.aG=function()local ab=a.cache.aG if not ab then ab={c=aa()}a.cache.aG=ab end return ab.c end end do local function aa()a.b()

const ac = a.av()

const ad = a.aG()
const ae = #ad

const af= {}
const ag = "blooms_"

for ah, ai in ad do
	const aj = string.lower(ai)

const ak= {
		ac.Switch(ai, ag .. aj, true),

ac.Slider("Priority", ag .. aj .. "_prio", 1, ae, 1, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = ag .. aj },
		}),
	}

table.insert(af, ac.Folder(ai, ak))
end

return ac.Tab("Bloom Priorities", "", af)
end a.aH=function()local ab=a.cache.aH if not ab then ab={c=aa()}a.cache.aH=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aH().Children

const ae = a.ak()
const af = a.ax()
const ag = a.ap()
const ah = a.aE()

const ai = a.ao()
const aj = a.Y()
const ak = aj.AddListLayout

const al = 4
local am

const function b(c, d, e)
	ac.Set(c, d, e)
end

return function(c)
	if am then
		am:Destroy()
		am = nil
		return
	end

const d = ae(c.Screen, c.Main, "Bloom Priorities")
	am = d.Instance

const e = d.Box
	e.TextBox:Destroy()

for f, g in ad do
		const h = g.Children

if not h or #h == 0 then
			continue
		end

const i = Instance.new"Frame"
i.AutomaticSize = Enum.AutomaticSize.Y
		i.BackgroundTransparency = 1
		i.Size = UDim2.new(1, -20, 0, 0)
		ak(i, al)
		i.Parent = e

if f == 1 then
			ah(i, "Higher priority is farmed first.")
		end

for j, k in h do
			const l = k.Kind

if l == "switch" or l == "slider" then
				const m = k.ID
				const n = ac.Values[m]
				local o

if l == "switch" then
					o = ag(i, k.Title, m, n == true, b, k.Options)
				elseif l == "slider" then

const p = if type(n) == "number" then n else k.Default or k.Min
					o = af(i, k.Title, m, k.Min, k.Max, p, b, k.Options)
				end

o.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local j
local k = false

const function l()
			if k then
				return
			end

k = true
			task.defer(function()
				k = false

if i.Parent then
					j(true)
				end
			end)
		end

j = ai.Track(i, l).ApplyPending
	end

d.Instance.Destroying:Once(function()
		am = nil
	end)
end
end a.aI=function()local ab=a.cache.aI if not ab then ab={c=aa()}a.cache.aI=ab end return ab.c end end do local function aa()a.b()

const ac = a.av()

const ad = a.aG()
const ae = #ad

const af= {}
const ag = "petals_"

for ah, ai in ad do
	const aj = string.lower(ai)

const ak= {
		ac.Switch(ai, ag .. aj, true),

ac.Slider("Priority", ag .. aj .. "_prio", 1, ae, 1, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = ag .. aj },
		}),
	}

table.insert(af, ac.Folder(ai, ak))
end

return ac.Tab("Petal Priorities", "", af)
end a.aJ=function()local ab=a.cache.aJ if not ab then ab={c=aa()}a.cache.aJ=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aJ().Children

const ae = a.ak()
const af = a.ax()
const ag = a.ap()
const ah = a.aE()

const ai = a.ao()
const aj = a.Y()
const ak = aj.AddListLayout

const al = 4
local am

const function b(c, d, e)
	ac.Set(c, d, e)
end

return function(c)
	if am then
		am:Destroy()
		am = nil
		return
	end

const d = ae(c.Screen, c.Main, "Petal Priorities")
	am = d.Instance

const e = d.Box
	e.TextBox:Destroy()

for f, g in ad do
		const h = g.Children

if not h or #h == 0 then
			continue
		end

const i = Instance.new"Frame"
i.AutomaticSize = Enum.AutomaticSize.Y
		i.BackgroundTransparency = 1
		i.Size = UDim2.new(1, -20, 0, 0)
		ak(i, al)
		i.Parent = e

if f == 1 then
			ah(i, "Higher priority is farmed first.")
		end

for j, k in h do
			const l = k.Kind

if l == "switch" or l == "slider" then
				const m = k.ID
				const n = ac.Values[m]
				local o

if l == "switch" then
					o = ag(i, k.Title, m, n == true, b, k.Options)
				elseif l == "slider" then

const p = if type(n) == "number" then n else k.Default or k.Min
					o = af(i, k.Title, m, k.Min, k.Max, p, b, k.Options)
				end

o.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local j
local k = false

const function l()
			if k then
				return
			end

k = true
			task.defer(function()
				k = false

if i.Parent then
					j(true)
				end
			end)
		end

j = ai.Track(i, l).ApplyPending
	end

d.Instance.Destroying:Once(function()
		am = nil
	end)
end
end a.aK=function()local ab=a.cache.aK if not ab then ab={c=aa()}a.cache.aK=ab end return ab.c end end do local function aa()
const ab= {
	{ Name = "Inspire", Icon = "rbxassetid://2000457501" },
	{ Name = "Glob", Icon = "rbxassetid://177997841" },

{ Name = "Red Boost", Icon = "rbxassetid://1442859163" },
	{ Name = "Blue Boost", Icon = "rbxassetid://1442863423" },
	{ Name = "White Boost", Icon = "http://www.roblox.com/asset/?id=3877732821" },

{ Name = "Buzz Bomb", Icon = "rbxassetid://1442725244" },
	{ Name = "Buzz Bomb+", Icon = "rbxassetid://1442725244" },
	{ Name = "Red Bomb", Icon = "" },
	{ Name = "Red Bomb+", Icon = "" },
	{ Name = "Blue Bomb", Icon = "" },
	{ Name = "Blue Bomb+", Icon = "" },

{ Name = "Focus", Icon = "rbxassetid://1629649299" },
	{ Name = "Rage", Icon = "rbxassetid://1442700745" },
	{ Name = "Honey Gift", Icon = "rbxassetid://1472135114" },

{ Name = "SnowFlake", Icon = "rbxassetid://6087969886" },
	{ Name = "Treats", Icon = "rbxassetid://2028574353" },
}

return ab
end a.aL=function()local ab=a.cache.aL if not ab then ab={c=aa()}a.cache.aL=ab end return ab.c end end do local function aa()a.b()

const ac = a.av()

const ad = a.aL()
const ae = #ad

const af= {}
const ag = "lobs_"

for ah, ai in ad do
	const aj = ai.Name
	const ak = aj:gsub(" ", "_"):lower()

const al= {
		ac.Switch(aj, ag .. ak, true),

ac.Slider("Priority", ag .. ak .. "_prio", 1, ae, 1, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = ag .. ak },
		}),
	}

table.insert(af, ac.Folder(aj, al))
end

return ac.Tab("Lob Priorities", "", af)
end a.aM=function()local ab=a.cache.aM if not ab then ab={c=aa()}a.cache.aM=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aM().Children

const ae = a.ak()
const af = a.ax()
const ag = a.ap()
const ah = a.aE()

const ai = a.ao()
const aj = a.Y()
const ak = aj.AddListLayout

const al = 4
local am

const function b(c, d, e)
	ac.Set(c, d, e)
end

return function(c)
	if am then
		am:Destroy()
		am = nil
		return
	end

const d = ae(c.Screen, c.Main, "Lob Priorities")
	am = d.Instance

const e = d.Box
	e.TextBox:Destroy()

for f, g in ad do
		const h = g.Children

if not h or #h == 0 then
			continue
		end

const i = Instance.new"Frame"
i.AutomaticSize = Enum.AutomaticSize.Y
		i.BackgroundTransparency = 1
		i.Size = UDim2.new(1, -20, 0, 0)
		ak(i, al)
		i.Parent = e

if f == 1 then
			ah(i, "Higher priority is farmed first.")
		end

for j, k in h do
			const l = k.Kind

if l == "switch" or l == "slider" then
				const m = k.ID
				const n = ac.Values[m]
				local o

if l == "switch" then
					o = ag(i, k.Title, m, n == true, b, k.Options)
				elseif l == "slider" then

const p = if type(n) == "number" then n else k.Default or k.Min
					o = af(i, k.Title, m, k.Min, k.Max, p, b, k.Options)
				end

o.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local j
local k = false

const function l()
			if k then
				return
			end

k = true
			task.defer(function()
				k = false

if i.Parent then
					j(true)
				end
			end)
		end

j = ai.Track(i, l).ApplyPending
	end

d.Instance.Destroying:Once(function()
		am = nil
	end)
end
end a.aN=function()local ab=a.cache.aN if not ab then ab={c=aa()}a.cache.aN=ab end return ab.c end end do local function aa()
const ab = a.av()
const ac = a.aq()

const ad= {}
for ae, af in ac do
	table.insert(ad, af.Name)
end

return ab.Tab("Duped Tokens", "", {
	ab.Folder("Duped Tokens", {
		ab.Dropdown("Allowed Duped Tokens", "duped_tokens_wl", ad, {
			Inspire = true,
			Scratch = true,
			["Festive Mark"] = true,
		}, {
			Multiple = true,
		}),
	}),
})
end a.aO=function()local ab=a.cache.aO if not ab then ab={c=aa()}a.cache.aO=ab end return ab.c end end do local function aa()a.b()

const ac = a.av()
const ad = a.d()
.MemoryMatchGameTypes

const ae= {}

for af, ag in ad do
	const ah = ac.Folder(af, {
		ac.Dropdown("Blacklisted Items", `memorymatch_bl_{af}`, {}, nil, {
			Multiple = true,
			Width = 250,
		}),
	})

table.insert(ae, ah)
end

return ac.Tab("Memory Match Items Blacklist", "", ae)
end a.aP=function()local ab=a.cache.aP if not ab then ab={c=aa()}a.cache.aP=ab end return ab.c end end do local function aa()const ab = a.av()

return ab.Tab("Stickers", "", {
	ab.Folder("Stickers", {
		ab.Dropdown("Stacker Stickers", "stacker_stickers", {}, nil, { Multiple = true }),
		ab.Dropdown("Discard Stickers", "discard_stickers", {}, nil, { Multiple = true }),
	}),
})end a.aQ=function()local ab=a.cache.aQ if not ab then ab={c=aa()}a.cache.aQ=ab end return ab.c end end do local function aa()
return {

Changelogs = a.am(),

DupedTokens = a.ar(),
	MemoryMatch = a.at(),
	Materials = a.ay(),
	Stickers = a.aB(),
	Smiley = a.aF(),
	Blooms = a.aI(),
	Petals = a.aK(),
	Lobs = a.aN(),

Schemas = {
a.aO(),
a.aP(),
a.aw(),
a.aQ(),
a.aD(),
a.aH(),
a.aJ(),
a.aM(),
	},
}
end a.aR=function()local ab=a.cache.aR if not ab then ab={c=aa()}a.cache.aR=ab end return ab.c end end do local function aa()a.b()

const ac = a.aR()

const ad = a.h()
const ae = ad.State
const af = ad.OnChange

return function(ag)
	const function ah(ai)
		ag.SetTitle(if type(ai) == "string" then ai else nil)
	end

af("window_title", ah)
	ah(ae.window_title)

const function ai(aj)
		ag.SetMobileToggle(aj == true)
	end

af("mobile_toggle", ai)
	ai(ae.mobile_toggle)

if ae.mobile_toggle and ae.start_minimized then
		ag.Main.Visible = false
	end

af("duped_tokens_open", function()
		ac.DupedTokens(ag)
	end)

af("smiley_open", function()
		ac.Smiley(ag)
	end)

af("blooms_open", function()
		ac.Blooms(ag)
	end)

af("petals_open", function()
		ac.Petals(ag)
	end)

af("lobs_open", function()
		ac.Lobs(ag)
	end)

af("memorymatch_bl_open", function()
		ac.MemoryMatch(ag)
	end)

af("materials_open", function()
		ac.Materials(ag)
	end)

af("sticker_stacker_open", function()
		ac.Stickers(ag, "stacker")
	end)

af("sticker_discard_open", function()
		ac.Stickers(ag, "discard")
	end)

af("changelogs_open", function()
		ac.Changelogs(ag)
	end)
end
end a.aS=function()local ab=a.cache.aS if not ab then ab={c=aa()}a.cache.aS=ab end return ab.c end end do local function aa()a.D()
a.S()
a.T()
a.U()
a.V()
a.W()
a.X()
a.ab()
a.ae()

return a.aS()
end a.aT=function()local ab=a.cache.aT if not ab then ab={c=aa()}a.cache.aT=ab end return ab.c end end do local function aa()const ab = a.av()

return ab.Tab("Home", "rbxassetid://10723415903", {})
end a.aU=function()local ab=a.cache.aU if not ab then ab={c=aa()}a.cache.aU=ab end return ab.c end end do local function aa()const ab = a.av()
const ac = a.i()
const ad = a.d()
.IsBeesmas

const ae = a.a()
const af = ae.Players
const ag = ae.LocalPlayer

const function ah()	const ai = {}
	for aj, ak in af:GetPlayers() do
		if ak ~= ag then
			table.insert(ai, ak.Name)
		end
	end
	return ai
end

return ab.Tab("Farming", "rbxassetid://10723407389", {
	ab.NavBar("Farm", {
		ab.Folder("Farming", {
			ab.Dropdown("Field", "field", nil, "Dandelion Field", {
				Field = true,
				Values = ac.List,
			}),
			ab.Switch("Autofarm", "autofarm", false),
		}, { Enabled = true }),

ab.Folder("Farm Settings", {
			ab.Switch("Auto Gummy Star", "gummy_star", true),

ab.Switch("Farm Blooms", "blooms", false, { Settings = "blooms_open" }),
			ab.Switch("Farm Petals", "petals", true, { Settings = "petals_open" }),
			ab.Switch("Farm Lobs", "lobs", true, { Settings = "lobs_open" }),

ab.Switch("Farm Fuzz Bombs", "fuzzbombs", false),
			ab.Switch("Farm Leaves", "leaves", false),
			ab.Switch("Farm Marks", "marks", false),

ab.Switch("Farm Under Clouds", "clouds", true),
			ab.Switch("Farm Under Balloons", "balloons", false),
		}, { Right = true, Enabled_D = true }),

ab.Folder("Badges", {
			ab.Switch("Farm Badges", "badges", false),
			ab.Dropdown(
				"Allowed Badges",
				"badges_bl",
				ac.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			ab.Dropdown("Priority", "badges_prio", {
				"Highest Level",
				"Lowest Level",
				"Lowest Pollen Needed",
			}, "Lowest Pollen Needed"),
			ab.Switch("Auto Claim Badges", "badges_claim", false),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Events", {
		ab.Folder("Sprout Settings", {
			ab.Switch("Farm Sprouts", "sprouts_enabled", false),
			ab.Dropdown(
				"Allowed Fields",
				"sprouts_fields_bl",
				ac.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			ab.Dropdown("Sprout Rarity", "sprouts_rarity_bl", {
				"Basic",
				"Rare",
				"Moon",
				"Gummy",
				"Epic+",
			}, nil, { Multiple = true, Blacklist = true }),

ab.Switch("Auto Plant Sprouts", "sprouts_plant", false),
			ab.Switch("Day Only", "sprouts_plant_day", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			ab.Switch("Night Only", "sprouts_plant_night", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			ab.Switch("Collect Tokens", "sprouts_collect", true, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			ab.TextBox("Amount To Plant", "sprouts_amount", nil, {
				Number = true,
				Width = 178,
				Indent = true,
				ShowIf = { Id = "sprouts_plant" },
			}),
			ab.Label("Amount Left: 0?", "sprouts_left", { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
		}, { Enabled = true }),

ab.Folder("Guiding Star Settings", {
			ab.Switch("Farm Guiding Star", "guiding", false),
			ab.Dropdown(
				"Allowed Fields",
				"guidingfieldsbl",
				ac.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true, Width = 250 }
			),
		}, { Enabled_D = true }),

ab.Folder("Puffshrooms", {
			ab.Switch("Farm Puffshrooms", "puffs_enabled", false),
			ab.Switch("High Level Priority", "puffs_high_lvl_priority", false),
			ab.Switch("Maintain 100x Blessing", "puffs_maintain", false),
			ab.Slider("Minimum Level", "puffs_min_lvl", 1, 30, 1),
			ab.Slider("Maximum Level", "puffs_max_lvl", 1, 30, 15),
			ab.Slider("Minimum Time (seconds)", "puffs_min_time", 1, 60, 30),

ab.Dropdown("Minimum Rarity", "puffs_min_rarity", {
				"Common",
				"Rare",
				"Epic",
			}, "Common"),

ab.Dropdown(
				"Allowed Fields",
				"puffs_fields_bl",
				ac.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			ab.Dropdown(
				"Priority Fields",
				"puffs_priority_fields",
				ac.AllFields,
				nil,
				{ Field = true, Multiple = true }
			),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Patterns", {
		ab.Folder("Face Settings", {
			ab.Switch("Face Balloons During Tidal Surge", "face_balloons", false),
			ab.Switch("Face Golden Balloons During Tidal Surge", "face_gballoons", false),

ab.Switch("Face Bubbles", "face_bubbles", false),
			ab.Switch("Face Golden Bubbles", "face_gbubbles", false),

ab.Switch("Face Blooms", "face_blooms", false),
			ab.Switch("Face Center", "face_center", false),

ab.Switch("Face Direction", "face_direction", false),
			ab.Dropdown("Direction To Face", "face_direction_dir", { "North", "West", "South", "East" }, "North", {
				ShowIf = { Id = "face_direction" },
			}),

ab.Switch("Face Fires", "face_fires", false),
			ab.Switch("Refresh Flames", "face_refresh", false, { Indent = true }),
			ab.Dropdown("Face Method", "face_method", { "Shift Lock", "BodyGyro" }, "Shift Lock"),
		}, { Enabled = true }),

ab.Folder("Follow Player", {
			ab.Label"This will not work if both are true:",
			ab.Label"- Hide other players is enabled",
			ab.Label"- Websocket is disabled",

ab.Dropdown("Follow Player", "follow", nil, "None", { Start = "None", Values = ah }),
			ab.Dropdown(
				"Allowed Fields",
				"follow_fields_bl",
				ac.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			ab.Switch("Place Sprinkler Only", "follow_sprinkler_only", false),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Tokens", {
		ab.Folder("Tokens", {
			ab.Switch("Farm Digital Smiley", "smiley", true, { Settings = "smiley_open" }),
			ab.Switch("Farm Digital Duped Tokens", "duped_tokens", false, { Settings = "duped_tokens_open" }),

ab.Switch("Farm Honey Tokens", "honey_tokens", false),
			ab.Button("Configure Token Priority", "priority_tokens_open"),
		}, { Enabled = true }),

ab.Folder("Red", {
			ab.Switch("Auto Scorching Star (0 = no limit)", "scorching", true),
			ab.Slider("Maximum Scorching Score", "scorching_score", 0, 250, 250, {
				Indent = true,
				ShowIf = { Id = "scorching" },
			}),

ab.Switch("Auto Line Up X-Flame (When >= 18)", "xflame", false),
			ab.Slider("Minimum Scorching Tokens To Line Up", "xflame_tokens", 0, 29, 25, {
				Indent = true,
				ShowIf = { Id = "xflame" },
			}),

ab.Switch("Farm Fires", "flames", false),
			ab.Switch("Farm Precise", "precise", true),

ab.Switch("Farm Precise Mark", "precise_mark", true, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
			ab.Switch("Stand In Mark To Build Scorching Boost Tokens", "precise_mark_stand", false, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
		}, { Enabled_D = true }),

ab.Folder("Blue", {
			ab.Switch("Auto Pop Star", "pop_star", true),
			ab.Switch("Farm Bubbles", "bubbles", false),
		}, { Enabled_D = true }),

ab.Folder("Coconuts & Showers", {
			ab.Switch("Farm Combo Coconuts", "combo", true),
			ab.Switch("Change Field (Alt)", "combo_field", false, { Indent = true }),
			ab.Slider("Maximum Combo Amount", "combo_amount", 1, 100, 100),
			ab.Label"Set this to 100 to always farm",

ab.Switch("Farm Coconuts", "coconuts", true),
			ab.Switch("Farm Showers", "showers", true),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Convert", {
		ab.Folder("Convert Settings", {
			ab.Switch("Convert Honey", "convert_honey", true),
			ab.Slider("Convert Honey At", "convert_honey_at", 1, 100, 100, {
				Indent = true,
				ShowIf = { Id = "convert_honey" },
			}),

ab.Switch("Wait Before Converting", "convert_wait", false),
			ab.Slider("Time To Wait (seconds)", "convert_wait_time", 1, 60, 15, {
				Indent = true,
				ShowIf = { Id = "convert_wait" },
			}),

ab.Switch("Stand In Precise Crosshair", "convert_precise_stand", true),
			ab.Slider("Stand In Precise Crosshair At", "convert_precise_stand_at", 1, 100, 75, {
				Indent = true,
				ShowIf = { Id = "convert_precise_stand" },
			}),

ab.Switch("Stand In Coconut To Convert", "convert_coconut_stand", false),
			ab.Slider("Stand In Coconut At", "convert_coconut_stand_at", 1, 100, 85, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),
			ab.Switch("Use Coconuts", "convert_coconut_use", false, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),
			ab.Slider("Use Coconut At", "convert_coconut_use_at", 1, 100, 85, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),

ab.Switch("Instant Convert", "convert_instant", false),
			ab.Dropdown("Instant Convert Type", "convert_allowed_instants", {
				"Honey Wreath",
				"Micro Converter",
				"Ticket Converters",
				"Whirligig",
			}, nil, { Multiple = true, Width = 250, ShowIf = { Id = "convert_instant" } }),

ab.Switch("Collect Festive Blessing", "convert_festive_gift", false),
			ab.Switch("Convert Only When In Field", "convert_field", false),
			ab.Switch("Reset When Converting", "convert_reset", false),
		}, { Enabled = true }),

ab.Folder("Balloon Settings", {
			ab.Switch("Convert Hive Balloon", "convert_balloon", false),
			ab.Slider("Convert Balloon At (blessing minutes)", "convert_balloon_at", 5, 55, 30),
			ab.Switch("Use Enzymes For Converting Balloon", "convert_enzymes", false),

ab.Switch("Convert Balloon When Bag Full", "convert_balloon_bag", false),
			ab.Switch("Require Max Bubble Bloat", "convert_balloon_bloat", false, {
				Indent = true,
				ShowIf = { Id = "convert_balloon_bag" },
			}),

ab.Switch("Auto Honey Mask For Balloon", "convert_honey_mask", false),
			ab.Switch("Auto Honey Mask For Honey Wreath", "convert_honey_mask_wreath", false, {
				ShowIf = { Id = ad },
			}),

ab.Dropdown("Default Mask", "convert_default_mask", {
				"Demon Mask",
				"Diamond Mask",
				"Gummy Mask",
				"Bubble Mask",
				"Fire Mask",
			}, "Diamond Mask", { Width = 250 }),
		}, { Right = true, Enabled_D = true }),

ab.Folder("Beesmas Settings", {
			ab.Switch("Maintain Cool Breeze When Converting", "convert_cool_breeze", false),
			ab.Switch("Use Snowflake To Convert", "convert_snowflake", false),
			ab.Slider("Use Snowflake At", "convert_snowflake_at", 1, 100, 95, {
				Indent = true,
				ShowIf = { Id = "convert_snowflake" },
			}),
		}, { Right = true, Enabled_D = true, ShowIf = { Id = ad } }),
	}),
})
end a.aV=function()local ab=a.cache.aV if not ab then ab={c=aa()}a.cache.aV=ab end return ab.c end end do local function aa()const ab = a.av()
const ac = a.d()
.IsBeesmas

return ab.Tab("Combat", "rbxassetid://10734975692", {
	ab.NavBar("Bosses", {
		ab.Folder("Bosses", {
			ab.Switch("Wait For Baby Love", "baby_love", false),
			ab.Switch("Farm Baby Love", "baby_love_farm", false, { Indent = true }),
			ab.Switch("Auto Kill Tunnel Bear", "tunnel_bear", false),
			ab.Switch("Auto Kill King Beetle", "king_beetle", false),
			ab.Switch("Auto King Beetle Amulet", "amulet_kb", false),
			ab.Switch("Auto Keep Old", "amulet_kb_old", false),
			ab.Button("Configure Amulet", "amulet_kb_open"),
		}, { Enabled = true }),

ab.Folder("Coconut Crab", {
			ab.Switch("Auto Kill Coconut Crab", "crab", false),
			ab.Switch("Auto Oil", "crab_oil", false),
		}, { Enabled_D = true }),

ab.Folder("Mondo Chick", {
			ab.Switch("Auto Kill Mondo Chick", "mondo", false),
			ab.Switch("Collect Mondo Chick Loot", "mondo_loot", false),
			ab.Slider("Time To Kill Mondo Chick At (minutes)", "mondo_time", 1, 15, 15),
			ab.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false),
			ab.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 20),
		}, { Enabled_D = true }),

ab.Folder("Stump Snail", {
			ab.Switch("Train Stump Snail", "snail", false),
			ab.Switch("Auto Shell Amulet", "amulet_snail", false),
			ab.Switch("Auto Keep Old", "amulet_snail_old", false),
			ab.Button("Configure Amulet", "amulet_snail_open"),
		}, { Enabled_D = true }),

ab.Folder("Boss Timers", {
			ab.Label("Tunnel Bear: —", "boss_timer_1"),
			ab.Label("Commando Chick: —", "boss_timer_2"),
			ab.Label("King Beetle: —", "boss_timer_3"),
			ab.Label("Coconut Crab: —", "boss_timer_4"),
			ab.Label("Stump Snail: —", "boss_timer_5"),
		}, { Right = true, Enabled_D = true }),

ab.Folder("Vicious Bee", {
			ab.Switch("Auto Kill Vicious Bee", "vicious", false),
			ab.Switch("Daily Reward Only", "vicious_daily", false, { Indent = true }),
			ab.Switch("Gifted Vicious Only", "vicious_gifted", false, { Indent = true }),
			ab.Switch("Ignore Daily If Gifted", "vicious_ignore", false, { Indent = true }),
			ab.Slider("Min Level", "vicious_min", 1, 12, 1),
			ab.Slider("Max Level", "vicious_max", 1, 12, 12),
		}, { Right = true, Enabled_D = true }),

ab.Folder("Windy Bee", {
			ab.Label"This is not done yet",
			ab.Switch("Auto Kill Windy Bee", "windy", false),
			ab.Slider("Min Level", "windy_min", 1, 25, 1),
			ab.Slider("Max Level", "windy_max", 1, 25, 25),
			ab.Switch("Stop Farming Degraded Loot", "windy_degrade", false),
			ab.Slider("Max Daily Kills", "windy_max_kills", 1, 20, 5),
			ab.Switch(
				"Auto Donate Cloud Vials",
				"vials_donate",
				false,
				{ Tooltip = "Auto toys also needs to be enabled" }
			),
			ab.Slider("Min Amount To Donate", "vials_min", 1, 10, 5),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Monsters", {
		ab.Folder("Monsters", {
			ab.Switch("Auto Avoid Mobs", "avoid_mobs", true),
			ab.Switch("Auto Kill Aphid", "aphid", true),
			ab.Switch("Auto Kill Ladybug", "ladybug", false),
			ab.Switch("Auto Kill Rhino Beetle", "beetle", false),
			ab.Switch("Auto Kill Spider", "spider", false),
			ab.Switch("Auto Kill Mantis", "mantis", false),
			ab.Switch("Auto Kill Scorpion", "scorpion", false),
			ab.Switch("Auto Kill Werewolf", "werewolf", false),
		}, { Enabled = true }),

ab.Folder("Combat", {

ab.Switch("Auto Stingers", "stingers", false),
			ab.Dropdown("Stingers Whitelist", "stingers_wl", {
				"Ant Challenge",
				"Coconut Crab",
				"Commando Chick",
				"King Beetle",
				"Mondo Chick",
				"Robo Party",
				"Snowbear",
				"Stick Bug",
				"Stump Snail",
				"Tunnel Bear",
			}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "stingers" } }),

ab.Switch("Auto Star Saw", "starsaw", false),
			ab.Dropdown("Star Saw Whitelist", "starsaw_wl", {
				"Ant Challenge",
				"Commando Chick",
				"Mondo Chick",
				"Robo Party",
				"Snowbear",
				"Stick Bug",
				"Stump Snail",
			}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "starsaw" } }),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Challenges", {
		ab.Folder("Ant Challenge", {
			ab.Switch("Auto Ant Challenge", "ant", false),
			ab.Switch("Auto Buy Ant Pass", "ant_buy_pass", false),
			ab.Switch("Auto Ant Amulet", "amulet_ant", false),
			ab.Switch("Auto Keep Old", "amulet_ant_old", false),
			ab.Button("Configure Amulet", "amulet_ant_open"),
		}, { Enabled = true }),

ab.Folder("Beesmas", {
			ab.Switch("Auto Snowbear", "snowbear", false),
			ab.Switch("Auto Robo Party", "roboparty", false),
			ab.Switch("Auto Spawn Robo Party", "roboparty_spawn", false),
			ab.Dropdown("Mobs To Kill", "roboparty_mobs_bl", {
				"Party Cogmower",
				"Party Cogturret",
				"Party Mechsquito",
				"Party Mega Mechsquito",
			}, nil, { Multiple = true, Blacklist = true }),
		}, { Right = true, ShowIf = { Id = ac }, Enabled_D = true }),
	}),
})
end a.aW=function()local ab=a.cache.aW if not ab then ab={c=aa()}a.cache.aW=ab end return ab.c end end do local function aa()
const ab = a.av()
const ac = a.i()
const ad = a.d()
.IsBeesmas

return ab.Tab("Quests", "rbxassetid://10709781824", {
	ab.Folder("Quests", {
		ab.Switch("Auto Complete Quests", "quest_enabled", false),
		ab.Dropdown("Auto Claim Quests", "quest_claim", {
			"Bee Bear",
			"Black Bear",
			"Brown Bear",
			"Bucko Bee",
			"Dapper Bear",
			"Honey Bee",
			"Mother Bear",
			"Onett",
			"Panda Bear",
			"Polar Bear",
			"Riley Bee",
			"Science Bear",
			"Spirit Bear",
		}, nil, { Multiple = true }),
	}, { Enabled = true }),

ab.Folder("Quest Settings", {
		ab.Dropdown("Best Blue Field", "quest_best_blue_field", nil, "Auto", {
			Field = true,
			Start = "Auto",
			Width = 250,
			Values = ac.ListBlue,
		}),
		ab.Dropdown("Best Red Field", "quest_best_red_field", nil, "Auto", {
			Field = true,
			Start = "Auto",
			Width = 250,
			Values = ac.ListRed,
		}),
		ab.Dropdown("Best White Field", "quest_best_white_field", nil, "Auto", {
			Field = true,
			Start = "Auto",
			Width = 250,
			Values = ac.ListWhite,
		}),

ab.Dropdown("Goo Method", "quest_goo_method", {
			"Passive",
			"Gumdrops",
		}, "Gumdrops"),

ab.Switch("Do Xmas Quests", "quest_xmas", false, { ShowIf = { Id = ad } }),
		ab.Switch("Prioritise Xmas Quests", "quest_xmas_prio", false, { ShowIf = { Id = ad } }),
		ab.Switch("Farm Pollen", "quest_pollen", true),
		ab.Switch("Farm Goo", "quest_goo", true),
		ab.Switch("Farm Mobs", "quest_mobs", true),
		ab.Switch("Farm Ants", "quest_ants", false, { Tooltip = "This uses the settings in Combat > Ant Challenge" }),
		ab.Switch("Farm Rage Tokens", "quest_rage_tokens", true),
		ab.Switch("Farm Puffshrooms", "quest_puffs", true),
		ab.Switch("Farm Petals", "quest_petals", false),
		ab.Switch("Farm Near Blooms", "quest_near_blooms", false, { Indent = true, ShowIf = { Id = "quest_petals" } }),
		ab.Switch("Do Duped Tokens", "quest_duped_tokens", false),
		ab.Switch("Do Wind Shrine", "quest_windshrine", false),
		ab.Switch("Do Memory Match", "quest_memory_match", true),
		ab.Switch("Share Jelly Beans", "quest_share_beans", false),
		ab.Switch("Craft Items", "quest_craft", false),
		ab.Switch("Use Items", "quest_items", false),
		ab.Switch("Use Toys", "quest_toys", false),
		ab.Switch("Use Tools", "quest_tools", false),

ab.Switch("Plant Planters", "quest_planters", false),
		ab.Dropdown("Allowed Planters", "quest_allowed_planters", {
			"Paper Planter",
			"Plastic Planter",
			"Candy Planter",
			"Red Clay Planter",
			"Blue Clay Planter",
			"Tacky Planter",
			"Pesticide Planter",
			"Petal Planter",
			"Heat-Treated Planter",
			"Hydroponic Planter",
			"The Planter Of Plenty",
		}, nil, { Planter = true, Multiple = true, Width = 250 }),

ab.Switch("Prioritise Bears", "quest_bear_priority", false),
		ab.Button("Configure Bear Priority", "quest_bear_priority_open"),
	}, { Right = true, Enabled_D = true }),

ab.Folder("Main Quest Toggles", {
		ab.Switch("Auto Bee Bear", "quest_beebear", false, { ShowIf = { Id = ad } }),
		ab.Switch("Auto Gummy Bear", "quest_gummybear", false, { ShowIf = { Id = ad } }),

ab.Switch("Auto Black Bear", "quest_blackbear", false),
		ab.Switch("Auto Mother Bear", "quest_motherbear", false),
		ab.Switch("Auto Panda Bear", "quest_pandabear", false),
		ab.Switch("Auto Science Bear", "quest_sciencebear", false),
		ab.Switch("Auto Dapper Bear", "quest_dapperbear", false),
		ab.Switch("Auto Onett", "quest_onett", false),
		ab.Switch("Auto Spirit Bear", "quest_spiritbear", false),
	}),

ab.Folder("Repeatable Quest Toggles", {
		ab.Switch("Auto Black Bear", "quest_blackbear2", false),
		ab.Switch("Auto Brown Bear", "quest_brownbear", false),
		ab.Switch("Auto Bucko Bee", "quest_buckobee", false),
		ab.Switch("Auto Riley Bee", "quest_rileybee", false),
		ab.Switch("Auto Honey Bee", "quest_honeybee", false),
		ab.Switch("Auto Polar Bear", "quest_polarbear", false),
	}),

ab.Folder("Feed Settings", {
		ab.Switch("Feed Bees", "quest_feed_bees", false),
		ab.Switch("Level Up Bees", "quest_level_bees", false),
		ab.Switch("Purchase Treats To Level Up", "quest_treats", false),
		ab.Switch("Use Royal Jelly", "quest_rj", false),

ab.Dropdown("Allowed Bees To RJ", "quest_rj_bee_bl", {
			"BasicBee",
			"BomberBee",
			"BraveBee",
			"BumbleBee",
			"CoolBee",
			"HastyBee",
			"LookerBee",
			"RadBee",
			"RascalBee",
			"StubbornBee",
		}, nil, { Multiple = true, Blacklist = true }),
	}, { Right = true }),
})
end a.aX=function()local ab=a.cache.aX if not ab then ab={c=aa()}a.cache.aX=ab end return ab.c end end do local function aa()a.b()
const ac = a.av()
const ad = a.i()

const ae = {
	"Paper Planter",
	"Ticket Planter",
	"Sticker Planter",
	"Festive Planter",
	"Plastic Planter",
	"Candy Planter",
	"Red Clay Planter",
	"Blue Clay Planter",
	"Tacky Planter",
	"Pesticide Planter",
	"Petal Planter",
	"Heat-Treated Planter",
	"Hydroponic Planter",
	"The Planter Of Plenty",
}

const af = {
	"Plastic Planter",
	"Candy Planter",
	"Red Clay Planter",
	"Blue Clay Planter",
	"Tacky Planter",
	"Pesticide Planter",
	"Heat-Treated Planter",
	"Hydroponic Planter",
	"Petal Planter",
}

const ag = { "None" }
for ah, ai in ae do
	table.insert(ag, ai)
end

const function ah(ai, aj, ak)
	if ak then
		return ac.Dropdown(ai, aj, nil, "Dandelion Field", { Field = true, Width = 250, Values = ad.List })
	end

return ac.Dropdown(ai, aj, nil, "None", { Field = true, Start = "None", Width = 250, Values = ad.List })
end

const function ai(aj)
	local ak = `planters_manual_planter{aj}_`
	local al= {
		ac.Switch("Auto Harvest", ak .. "harvest", false),
		ac.Switch("Auto Plant", ak .. "plant", false),
	}

if aj == 1 then
		table.insert(al, ac.Switch("Farm In Field", "planters_manual_farm_field", false))
	end

table.insert(al, ac.Switch("Don't Harvest Smoking", ak .. "ignore_smoking", false))
	table.insert(
		al,
		ac.Dropdown("Planter", ak .. "planter", ae, "Plastic Planter", { Planter = true, Width = 250 })
	)

for am = 1, 4 do
		table.insert(
			al,
			ah(`Field {am}`, ak .. "field" .. am, am == 1)
		)
	end

table.insert(al, ac.Switch("Harvest At Percentage", ak .. "harvest_at_percentage", true))
	table.insert(al, ac.Slider("Harvest At", ak .. "harvest_at", 1, 100, 100))
	table.insert(al, ac.Switch("Harvest After Time", ak .. "harvest_after_time", false))
	table.insert(al, ac.Slider("Time To Harvest (hours)", ak .. "time_to_harvest", 1, 16, 4))

return ac.Folder(`Planter {aj}`, al, {
		ShowIf = { Id = "planters_method", Value = "Manual" },
	})
end

const function aj(ak)
	local al = `planters_cycles_cycle{ak}_`
	local am= {
		ac.Switch("Harvest At Percentage", al .. "harvest_at_percentage", true),
		ac.Slider("Harvest At", al .. "harvest_at", 1, 100, 100),
		ac.Switch("Harvest After Time", al .. "harvest_after_time", false),
		ac.Slider("Time To Harvest (hours)", al .. "time_to_harvest", 1, 6, 2),
		ac.Switch("Don't Harvest Smoking", al .. "ignore_smoking", false),
	}

for b = 1, 3 do
		table.insert(am, ac.Space(5))
		table.insert(am, ac.Label(`Planter {b}`))
		table.insert(
			am,
			ac.Dropdown("Planter", al .. "planter" .. b, ag, "None", {
				Planter = true,
				Width = 250,
			})
		)
		table.insert(am, ah("Field", al .. "field" .. b, true))
	end

return ac.Folder(`Cycle {ak}`, am, {
		ShowIf = { Id = "planters_method", Value = "Cycles" },
	})
end

const ak = {
	"Comforting",
	"Motivating",
	"Satisfying",
	"Refreshing",
	"Invigorating",
}

return ac.Tab("Planters", "rbxassetid://10747362748", {
	ac.Folder("Planters", {
		ac.Switch("Auto Planters", "planters_enabled", false),
		ac.Dropdown("Method", "planters_method", { "Manual", "Nectar", "Cycles" }, "Manual", { Width = 250 }),
	}, { Enabled = true }),

ac.Folder("Planter Growth", {
		ac.Label("Planter 1: —", "planter_growth_1"),
		ac.Label("Planter 2: —", "planter_growth_2"),
		ac.Label("Planter 3: —", "planter_growth_3"),
	}, { Right = true, Enabled_D = true }),

ac.Folder(
		"Nectar",
		(function()
			local al= {
				ac.Switch("Farm In Field", "planters_nectar_farm_field", false),
				ac.Switch("Don't Harvest Smoking", "planters_nectar_ignore_smoking", false),
				ac.Switch("Ignore Field Degradation", "planters_nectar_ignore_field_degradation", true),
				ac.Dropdown("Preset", "planters_nectar_preset", { "Blue", "Red", "White", "Custom" }, "Red", {
					Width = 250,
				}),
				ac.Dropdown("Allowed Planters", "planters_nectar_allowed_planters", ae, nil, {
					Multiple = true,
					Width = 250,
				}),
				ac.Dropdown("Allowed Fields", "planters_nectar_fields_bl", ad.AllFields, nil, {
					Field = true,
					Multiple = true,
					Blacklist = true,
					Width = 250,
				}),
				ac.Switch("Harvest At Percentage", "planters_nectar_harvest_atpercentage", false),
				ac.Slider("Harvest At", "planters_nectar_harvest_at", 1, 100, 100),
				ac.Switch("Harvest After Time", "planters_nectar_harvest_after_time", true),
				ac.Slider("Time To Harvest (hours)", "planters_nectar_time_to_harvest", 1, 6, 2),
			}

for am, b in ak do
				local c = string.lower(b)
				table.insert(al, ac.Switch(`Farm {b} Nectar`, `planters_nectar_{c}`, false))
				table.insert(al, ac.Slider("Priority", `planters_nectar_{c}_p`, 1, 5, am))
				table.insert(al, ac.Slider("Minimum (hours)", `planters_nectar_{c}_min`, 1, 24, 16))
			end

table.insert(al, ac.Label"Priority 1 is more important")
			return al
		end)(),
		{
			ShowIf = { Id = "planters_method", Value = "Nectar" },
			Enabled_D = true,
		}
	),

ac.Folder("Monthly Rewards", {
		ac.Label"This is not done yet",
		ac.Switch("Auto Monthly Rewards", "planters_rewards_enabled", false),
		ac.Switch("Farm Swirled Wax", "planters_rewards_swirled", false),
		ac.Dropdown("Swirled Wax Planters", "planters_rewards_swirled_p", af, nil, {
			Planter = true,
			Multiple = true,
		}),
		ac.Switch("Farm Caustic Wax", "planters_rewards_caustic", false),
		ac.Dropdown("Caustic Wax Planters", "planters_rewards_caustic_p", af, nil, {
			Planter = true,
			Multiple = true,
		}),
		ac.Button("Configure Rewards", "planters_rewards_open"),
		ac.Button("Print Timers", "planters_rewards_print_timers"),
	}, { Right = true, Enabled_D = true }),

ai(1),
	ai(2),
	ai(3),
	aj(1),
	aj(2),
	aj(3),
	aj(4),
	aj(5),
})
end a.aY=function()local ab=a.cache.aY if not ab then ab={c=aa()}a.cache.aY=ab end return ab.c end end do local function aa()
const ab = a.av()
const ac = a.i()
const ad = a.d()
.IsBeesmas

return ab.Tab("Toys", "rbxassetid://10747361919", {
	ab.NavBar("Toys", {
		ab.Folder("Toys", {
			ab.Switch("Auto Toys", "toys_enabled", false),
			ab.Switch("Auto Honeystorm", "honeystorm", false),
			ab.Switch("Auto Wealth Clock", "wealth_clock", false),
			ab.Switch("Auto Sprout Summoner", "sprout_summoner", false),
			ab.Switch("Auto Meteor Shower", "meteor", false, { Cannon = true }),
		}, { Enabled = true }),

ab.Folder("Dispensers", {
			ab.Switch("Auto Blueberry Dispenser", "dispenser_blueberry", false, { Group = true }),
			ab.Switch("Auto Honey Dispenser", "dispenser_honey", false, { Group = true }),
			ab.Switch("Auto Strawberry Dispenser", "dispenser_strawberry", false, { Group = true }),
			ab.Switch("Auto Treat Dispenser", "dispenser_treat", false, { Group = true }),
			ab.Switch("Auto Coconut Dispenser", "dispenser_coconut", false),
			ab.Switch("Auto Ant Pass Dispenser", "dispenser_antpass", false),
			ab.Switch("Auto Robo Pass Dispenser", "dispenser_robopass", false),
			ab.Switch("Auto Royal Jelly Dispenser", "dispenser_royaljelly", false, { Cannon = true }),
			ab.Switch("Auto Glue Dispenser", "dispenser_glue", false),
		}, { Right = true, Enabled_D = true }),

ab.Folder("Beesmas", {
			ab.Switch("Auto Beesmas Feast", "beesmas_feast", false, { ShowIf = { Id = ad } }),
			ab.Switch("Auto Candles", "candles", false),
			ab.Switch("Auto Gingerbread House", "gingerbread_house", false),
			ab.Switch("Auto Onett's Lid Art", "onett_lid_art", false),
			ab.Switch("Auto Samovar", "samovar", false),
			ab.Switch("Auto Stockings", "stockings", false),
			ab.Switch("Auto Snow Machine", "snow_machine", false),
			ab.Button("Check Gingerbread House", "check_gingerbread_house"),
		}, { Right = true }),

ab.Folder("Memory Match", {
			ab.Switch("Auto Memory Match", "memorymatch_basic", false),
			ab.Switch("Auto Mega Memory Match", "memorymatch_mega", false),
			ab.Switch("Auto Night Memory Match", "memorymatch_night", false),
			ab.Switch("Auto Extreme Memory Match", "memorymatch_extreme", false),
			ab.Switch("Auto Winter Memory Match", "memorymatch_winter", false, { ShowIf = { Id = ad } }),
			ab.Button("Configure Item Blacklist", "memorymatch_bl_open"),
		}),

ab.Folder("Gummy Beacon", {
			ab.Switch("Auto Gummy Beacon", "gummy_beacon", false),
			ab.Switch("Auto Activate", "gummy_beacon_activate", false),
			ab.Dropdown("Allowed Fields", "gummy_beacon_fields_bl", nil, {}, {
				Field = true,
				Multiple = true,
				Blacklist = true,
				Values = ac.List,
			}),
		}, { Right = true }),
	}),
	ab.NavBar("Field Boosts", {
		ab.Folder("Boosters", {
			ab.Switch("Auto Boosters", "boosters_enabled", false),
			ab.Switch(
				"Require Field Booster",
				"boosters_required",
				false,
				{ Tooltip = "Requires a field booster before using any other boosters" }
			),
			ab.Dropdown(
				"Allowed Fields",
				"boosters_fields_bl",
				nil,
				{},
				{ Field = true, Multiple = true, Blacklist = true, Values = ac.List }
			),
			ab.Dropdown("Allowed Boosters", "boosters_allowed", {
				"Field Booster",
				"Blue Field Booster",
				"Red Field Booster",
				"Loaded Dice",
				"Smooth Dice",
				"Field Dice",
				"Glitter",
			}, nil, { Multiple = true }),

ab.Slider("Minimum Field Boost To Farm", "boosters_min", 1, 4, 1),
			ab.Slider("Wanted Field Boost", "boosters_wanted", 1, 4, 1),
			ab.Slider("Min Time Left To Roll Dice", "boosters_dice_time", 0, 120, 90),
		}, { Enabled = true }),

ab.Folder("Wind Shrine", {
			ab.Switch("Auto Wind Shrine", "windshrine", false),
			ab.Switch("Farm Winds", "winds_farm", false),
			ab.Dropdown(
				"Allowed Fields",
				"winds_fields_bl",
				nil,
				{},
				{ Field = true, Multiple = true, Blacklist = true, Values = ac.List }
			),
			ab.TextBox("Item Name", "windshrine_item", "Gumdrops", { Width = 200 }),
			ab.TextBox("Amount", "windshrine_amount", 1, { Width = 200, Number = true }),
			ab.Button("Check Favour", "windshrine_check_favour"),
		}, { Right = true, Enabled_D = true }),
	}),
	ab.NavBar("Items", {
		ab.Folder("Stickers", {
			ab.Switch("Auto Sticker Stacker", "stacker", false),
			ab.Switch("Use Tickets If No Sticker", "stacker_tickets", true),
			ab.Button("Configure Stickers", "sticker_stacker_open"),

ab.Switch("Auto Discard Stickers", "stacker_discard", false, {
				Confirm = "Permanently discard unplaced stickers selected in Configure Stickers (Discard)?",
			}),
			ab.Button("Configure Stickers", "sticker_discard_open"),

ab.Switch("Auto Sticker Printer", "printer", false),
			ab.Dropdown("Egg Types", "printer_eggs", {
				"Basic Egg",
				"Silver Egg",
				"Gold Egg",
				"Diamond Egg",
				"Mythic Egg",
				"Star Egg",
				"Gifted Silver Egg",
				"Gifted Gold Egg",
				"Gifted Diamond Egg",
				"Gifted Mythic Egg",
			}, nil, { Multiple = true }),
		}, { Enabled = true }),

ab.Folder("Dapper Bear Shop", {
			ab.Switch("Auto Buy Beequips", "dapper", false),
			ab.Slider("Allowed Slots", "dapper_slots", 1, 5, 5),
			ab.Button("Beequips To Buy", "bqs_buy_open"),

ab.Switch("Auto Delete Beequips", "bq_del", false),
			ab.Button("Configure Delete", "bqs_del_open"),

ab.Switch("Show Real Potential", "bq_real_pot", false),
			ab.Switch("Show Wax Predictor", "bq_wax_predictor", false),
		}, { Right = true, Enabled_D = true }),
	}),

ab.NavBar("Crafting", {
		ab.Folder("Materials", {
			ab.Switch("Auto Materials", "materials", false),
			ab.Button("Configure Materials", "materials_open"),
		}, { Enabled = true }),

ab.Folder("Nectar Condenser", {
			ab.Switch("Auto Nectar Condenser", "condenser", false),
			ab.Dropdown("Nectars", "condenser_nectars", {
				"Comforting",
				"Motivating",
				"Satisfying",
				"Refreshing",
				"Invigorating",
			}, nil, { Multiple = true }),
		}, { Right = true, Enabled_D = true }),

}),

})
end a.aZ=function()local ab=a.cache.aZ if not ab then ab={c=aa()}a.cache.aZ=ab end return ab.c end end do local function aa()
const ab = a.av()
const ac = a.i()

return ab.Tab("RBC", "rbxassetid://113324128574355", {
	ab.Folder("Robo Bear Challenge", {
		ab.Switch("Auto RBC", "rbc_enabled", false),
		ab.Dropdown("Preset", "rbc_preset", {
			"Blue",
			"Red",
			"White",
		}, "Red"),
		ab.Dropdown("Drives To Buy", "rbc_buy_drives", {
			"Blue",
			"Red",
			"White",
			"Glitched",
		}, nil, { Drives = true, Multiple = true }),
		ab.Switch("Quit When Reached Round", "rbc_quit_at_round", false),
		ab.Switch(
			"Disable RBC When Reached Round",
			"rbc_disable_at_round",
			false,
			{ Tooltip = "This is useful for when you want to do the next round manually" }
		),
		ab.Slider("Minimum Round", "rbc_disable_at_round_min", 4, 25, 15),
		ab.Switch("Auto Buy Robo Pass", "rbc_buy_pass", false),
		ab.Slider("Purchase Cooldown (mins)", "rbc_pass_cooldown", 0, 120, 0),
		ab.Switch("Maintain 10x Precision", "rbc_precise", false, { Remote = true }),
		ab.Slider("Minimum Round (Precision)", "rbc_precise_min", 1, 15, 5),
		ab.Switch("Reroll Bees For Digital", "rbc_reroll_bees", false),
		ab.Slider("Maximum Rerolls (Bees)", "rbc_reroll_bees_max", 0, 5, 2),
		ab.Switch("Kill Gold Cogmowers", "rbc_gold_cog", true),
		ab.Slider("Maximum Round (Gold Cog)", "rbc_gold_cog_max", 1, 22, 6),
		ab.Switch("Auto Use Materials", "rbc_materials", false),
		ab.Button("Configure Materials (RBC)", "rbc_materials_open"),
		ab.Button("Configure Bee Priority", "rbc_beepriority_open"),
	}, { Enabled = true }),

ab.Folder("Toys", {
		ab.Switch("Auto Boosters", "rbc_boosters", false),
		ab.Switch("Only Use Boosters During RBC", "rbc_booster_srbc", false, { Indent = true }),
		ab.Slider("Minimum Round (Boosters)", "rbc_boosters_round", 1, 25, 20),
		ab.Switch("Auto Sticker Stacker", "rbc_stacker", false),
		ab.Switch("Only Use Stacker During RBC", "rbc_stacker_rbc", false, { Indent = true }),
		ab.Slider("Minimum Round (Stacker)", "rbc_stacker_round", 1, 25, 20),
	}, { Enabled_D = true }),

ab.Folder("Quest Settings", {
		ab.Dropdown(
			"Best Blue Field",
			"rbc_best_blue_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = ac.ListBlue }
		),
		ab.Dropdown(
			"Best Red Field",
			"rbc_best_red_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = ac.ListRed }
		),
		ab.Dropdown(
			"Best White Field",
			"rbc_best_white_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = ac.ListWhite }
		),
		ab.Dropdown("Goo Method", "rbc_goo_method", { "Passive", "Gumdrops" }, "Gumdrops"),
		ab.Switch("Auto Homepage", "rbc_homepage", false),
		ab.Slider("Minimum Level (Homepage)", "rbc_homepage_min", 1, 10, 1),
		ab.Switch("Choose Highest Cog Quest", "rbc_highest_cog", false),
		ab.Switch("Allow Convert Quests", "rbc_cog_convert", false, { Indent = true }),
		ab.Slider("Maximum Round For Cog Quest", "rbc_cog_max_round", 1, 15, 9),

ab.Switch("Reroll If Hive Color Not Met", "rbc_reroll_quests", false),
		ab.Slider("Minimum Round For Reroll", "rbc_reroll_quests_min", 4, 25, 10),
	}, { Right = true, Enabled_D = true }),

ab.Folder("Upgrade Settings", {
		ab.Switch("Buy Cog Upgrades", "rbc_cog_upgrades", true),
		ab.Switch("Reroll After Buying", "rbc_reroll_upgrades", false),
		ab.Slider("Maximum Rerolls (Upgrades)", "rbc_reroll_upgrades_max", 0, 5, 2),
		ab.Switch("Buy Custom Upgrades", "rbc_upgrades", false),
		ab.Button("Configure Upgrades", "rbc_upgrades_open"),
	}, { Right = true }),

ab.Folder("Equipment Settings", {
		ab.Switch("Auto Equip Mask", "rbc_mask", false),
		ab.Slider("Minimum Round (Mask)", "rbc_mask_min_round", 4, 25, 5),
		ab.Dropdown(
			"Best Blue Mask",
			"rbc_blue_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Diamond Mask",
			{ Width = 250 }
		),
		ab.Dropdown(
			"Best Red Mask",
			"rbc_red_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Demon Mask",
			{ Width = 250 }
		),
		ab.Dropdown(
			"Best White Mask",
			"rbc_white_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Gummy Mask",
			{ Width = 250 }
		),
		ab.Switch("Auto Equip Tool", "rbc_tool", false),
		ab.Slider("Minimum Round (Tool)", "rbc_tool_min_round", 4, 25, 4),
		ab.Dropdown(
			"Best Blue Tool",
			"rbc_blue_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Tide Popper",
			{ Width = 250 }
		),
		ab.Dropdown(
			"Best Red Tool",
			"rbc_red_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Dark Scythe",
			{ Width = 250 }
		),
		ab.Dropdown(
			"Best White Tool",
			"rbc_white_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Gummyballer",
			{ Width = 250 }
		),
	}, { Right = true }),

ab.Folder("Amulet Settings", {
		ab.Switch("Auto Cog Amulet", "amulet_cog", false),
		ab.Switch("Auto Keep Old", "amulet_cog_old", false),
		ab.Button("Configure Amulet (Cog)", "amulet_cog_open"),
	}, { Right = true }),
})
end a.a_=function()local ab=a.cache.a_ if not ab then ab={c=aa()}a.cache.a_=ab end return ab.c end end do local function aa()
const ab = a.av()

return ab.Tab("Webhook", "rbxassetid://10723426722", {
	ab.Folder("Webhook", {
		ab.Switch("Enable Webhook", "webhook", false),
		ab.TextBox("Webhook URL", "webhook_url", ""),
		ab.Slider("Webhook Interval (minutes)", "webhook_interval", 1, 60, 5),
		ab.Button("Send Test", "webhook_test"),
	}, { Enabled = true }),

ab.Folder("Webhook Settings", {
		ab.Switch("Send Balloon Pollen", "webhook_balloon", true),
		ab.Switch("Send Nectars", "webhook_nectars", true),
		ab.Switch("Send Planters", "webhook_planters", true),
		ab.Switch("Send Items", "webhook_items", true),
		ab.Switch("Send Console", "webhook_console", false),
		ab.Switch("Send Quest Done", "webhook_quest_done", false),
		ab.Switch("Send Stickers", "webhook_stickers", false),
		ab.Switch("Send Beequips", "webhook_beequips", false),
		ab.Switch("Send Digital Bee Drives", "webhook_drives", true),
		ab.Switch("Send Dapper Bear Shop", "webhook_dappershop", true),
		ab.Switch("Send Disconnect", "webhook_disconnect", false),
		ab.TextBox("Disconnect Ping ID", "webhook_disconnect_id", ""),
	}, { Right = true, Enabled_D = true }),

ab.Folder("Graph Settings", {
		ab.Switch("Enabled", "webhook_graph", false),
		ab.TextBox("Webhook URL", "webhook_graph_url", ""),
		ab.Button("Send Test (Graph)", "webhook_graph_test"),
	}),

ab.Folder("Dashboard", {
		ab.Switch("Enable Dashboard", "dashboard", false),
		ab.TextBox("API Key", "dashboard_key", ""),
		ab.Button("Copy Link", "dashboard_copy"),
	}),
})
end a.a0=function()local ab=a.cache.a0 if not ab then ab={c=aa()}a.cache.a0=ab end return ab.c end end do local function aa()
const ab = a.av()
const ac = a.Y()

return ab.Tab("Settings", ac.SettingsIcon, {
	ab.Folder("Movement", {
		ab.Switch("Route Tween", "route_tween", false, {
			Tooltip = "Travel through obstacles between waypoints. Your account may be banned.",
		}),
		ab.Slider("Tween Speed", "route_tween_speed", 8, 60, 24, { ShowIf = { Id = "route_tween" } }),
		ab.Switch("Use Red Cannon", "cannon", false),
		ab.Switch("Use Jump Shortcuts", "jump_shortcuts", false),
		ab.Switch("Use Glider", "glider", false),
	}, { Enabled = true }),

ab.Folder("Settings", {
		ab.Switch("Anonymous Mode", "anonymous", false, {
			Tooltip = "This hides names at hives and alerts (client side)",
		}),
		ab.Switch("Auto Rejoin", "auto_rejoin", false),
		ab.Switch("Enable Websocket", "enable_websocket", true, {
			Confirm = "This will disable graphs and live field updates when following other atlas players.",
			ConfirmOn = "Disable",
		}),
		ab.Button("Open Changelogs", "changelogs_open"),
	}, { Enabled_D = true }),

ab.Folder("User Interface", {
		ab.Switch("Reduce Motion", "reduce_motion", false),
		ab.Switch("Slider Text Boxes", "slider_text_boxes", false),
		ab.Switch("Mobile Toggle Button", "mobile_toggle", false),
		ab.Switch("Start Minimized", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),

ab.TextBox("Window Title", "window_title", ""),
		ab.TextBox("Window Background", "window_background", ""),
		ab.TextBox("Window Scale", "window_scale", nil, { Number = true }),
		ab.ColorPicker("Configure Color", "color", `#{ac.OriginalColor:ToHex()}`),
	}, { Enabled_D = true }),

ab.Folder("Anti Lag", {
		ab.Switch("Hide Tokens", "hide_tokens", false),
		ab.Switch("Only Hide Honey Tokens", "hide_honey_tokens", false, { Indent = true }),

ab.Switch("Hide Particles", "hide_particles", false),
		ab.Dropdown("Hidden Particles", "hide_particles_bl", {
			"Precise Targets",
			"Flames",
			"Combo Coconuts",
			"Coconuts",
			"Lobs",
			"Bubbles",
			"Showers",
			"Star Saw",
		}, nil, { Multiple = true, Blacklist = true, Width = 250 }),

ab.Switch("Hide Duped Tokens", "hide_duped_tokens", false),
		ab.Switch("Hide Blooms", "hide_blooms", false),
		ab.Switch("Hide Marks", "hide_marks", false),
		ab.Switch("Destroy Bees", "hide_bees", false),
		ab.Switch("Destroy Flowers", "hide_flowers", false),
		ab.Switch("Destroy Balloons", "hide_balloons", false),
		ab.Switch("Destroy Textures", "hide_textures", false),
		ab.Switch("Destroy Decorations", "hide_decorations", false),
		ab.Switch("Hide Other Players", "hide_other_players", false),
		ab.Switch("Hide BSS UI", "hide_bss_ui", false),
		ab.Switch("Anti Lag", "hide_main", false),
	}, { Right = true, Enabled_D = true }),
})
end a.a1=function()local ab=a.cache.a1 if not ab then ab={c=aa()}a.cache.a1=ab end return ab.c end end do local function aa()
const ab = a.av()
const ac = a.f()

const ad = a.ac()
const ae = a.ad()

return ab.Tab("Config", "rbxassetid://10747372167", {
	ab.Folder("Config", {
		ab.Label("Loaded config: ?", "config_loaded"),
		ab.Dropdown("Select config", "config_select", nil, nil, { Values = ae.ListConfigs }),
		ab.Button("Load config", "config_load"),
		ab.Button("Duplicate config", "config_duplicate"),
		ab.Button("Save to config", "config_save", {
			Confirm = function()
				return `Press again to save to {ac.SelectedConfig}`
			end,
		}),
		ab.Button("Delete config", "config_delete", {
			Confirm = function()
				return `Press again to delete {ac.SelectedConfig}`
			end,
		}),
	}, { Enabled = true }),

ab.Folder("Create & Rename", {
		ab.TextBox("Create new config", "config_create", nil, { Clear = true }),
		ab.TextBox("Rename selected config", "config_rename", nil, { Clear = true }),
	}, { Enabled = true }),

ab.Folder("Autoload", {
		ab.Label("Autoload profile: ?", "profile_current"),
		ab.Dropdown("Select profile", "profile_select", nil, nil, { Values = ad.GetMap }),
		ab.TextBox("Add profile (username)", "profile_add", nil, { Clear = true }),
		ab.Button("Set config for profile", "profile_set"),
		ab.Button("Delete profile", "profile_delete", {
			Confirm = function()
				return `Press again to delete {ac.SelectedProfile.Username}`
			end,
		}),
	}, { Right = true, Enabled_D = true }),

ab.Folder("Import & Export", {
		ab.Label"Not saved/imported:",
		ab.Label"- Webhook URL, Dashboard API key",
		ab.Label"- Sticker discard and bq discard",
		ab.Button("Export config to clipboard", "config_export"),
		ab.Label"This will replace your loaded config",
		ab.TextBox("Import config", "config_import", nil, { Clear = true }),
	}, { Right = true, Enabled_D = true }),
})
end a.a2=function()local ab=a.cache.a2 if not ab then ab={c=aa()}a.cache.a2=ab end return ab.c end end do local function aa()
return {
a.aU(),
a.aV(),
a.aW(),
a.aX(),
a.aY(),
a.aZ(),
a.a_(),
a.a0(),
a.a1(),
a.a2(),
nil,
}
end a.a3=function()local ab=a.cache.a3 if not ab then ab={c=aa()}a.cache.a3=ab end return ab.c end end do local function aa()
return "PTatlas"
end a.a4=function()local ab=a.cache.a4 if not ab then ab={c=aa()}a.cache.a4=ab end return ab.c end end do local function aa()
const ab = a.Y()

const ac = Color3.fromRGB(48, 48, 48)
const ad = 8

const function ae(af, ag, ah, ai)
const aj = Instance.new"TextLabel"
aj.Name = ag
	aj.BackgroundTransparency = 1
	aj.Font = ah
	aj.TextColor3 = Color3.new(1, 1, 1)
	aj.TextSize = ai
	aj.TextXAlignment = Enum.TextXAlignment.Left
	aj.TextYAlignment = Enum.TextYAlignment.Top
	aj.Text = ""
	aj.Parent = af
	return aj
end

const function af(ag, ah, ai)
const aj = Instance.new"Frame"
aj.Name = ah
	aj.BackgroundTransparency = 1
	aj.BorderSizePixel = 0
	aj.Size = UDim2.new(1, 0, 0, ai)
	aj.Parent = ag
	return aj
end

local ag
const function ah()
	if not ag then
		const ai = Instance.new"Frame"
ag = ai

ai.Active = true
		ai.AutomaticSize = Enum.AutomaticSize.Y
		ai.BackgroundColor3 = ab.BackgroundColor
		ai.BackgroundTransparency = 0.05
		ai.BorderSizePixel = 0
		ai.Size = UDim2.fromScale(1, 0)
		ab.AddCorner(ai, 12)
		ab.AddBorder(ai, ab.Muted).Transparency = 0.72
		ab.AddPadding(ai, { Top = 14, Bottom = 14, Left = 14, Right = 14 })
		ab.AddListLayout(ai, 8)

const aj = af(ai, "Message", 0)
		aj.AutomaticSize = Enum.AutomaticSize.Y
		ab.AddListLayout(aj, 3)

const ak = af(aj, "Header", 18)
		ak.AutomaticSize = Enum.AutomaticSize.Y

const al = ae(ak, "Title", Enum.Font.GothamBold, 14)
		al.AutomaticSize = Enum.AutomaticSize.Y
		al.Size = UDim2.fromScale(1, 0)
		al.TextWrapped = true

const am = ae(ak, "Countdown", Enum.Font.GothamMedium, 11)
		am.AnchorPoint = Vector2.new(1, 0)
		am.TextXAlignment = Enum.TextXAlignment.Right
		am.TextYAlignment = Enum.TextYAlignment.Center
		am.Position = UDim2.new(1, -20, 0, -3)
		am.Size = UDim2.fromOffset(56, 18)

const b = Instance.new"ImageButton"
b.AnchorPoint = Vector2.new(1, 0)
		b.BackgroundTransparency = 1
		b.Image = ab.Indicator
		b.Rotation = 90
		b.Position = UDim2.fromScale(1, 0)
		b.Size = UDim2.fromOffset(16, 16)
		b.Parent = ak

const c = ae(aj, "Description", Enum.Font.Gotham, 12)
		c.AutomaticSize = Enum.AutomaticSize.Y
		c.Size = UDim2.fromScale(1, 0)
		c.TextWrapped = true

const d = af(ai, "Actions", 30)
		ab.AddListLayout(d, ad).FillDirection = Enum.FillDirection.Horizontal

const e = af(ai, "Progress", 3)
		e.BackgroundColor3 = ac
		e.BackgroundTransparency = 0
		ab.AddCorner(e, 2)

const f = af(e, "Fill", 3)
		f.BackgroundTransparency = 0
		ab.AddCorner(f, 2)
	end

return (ag

):Clone()
end

const function ai(aj, ak, al)
const am = Instance.new"TextButton"
am.AutoButtonColor = true
	am.BackgroundColor3 = if ak == 1 then ab.OriginalColor else ac
	am.BorderSizePixel = 0
	am.Font = Enum.Font.GothamMedium
	am.TextColor3 = Color3.new(1, 1, 1)
	am.TextSize = 12
	am.Text = aj
	am.TextTruncate = Enum.TextTruncate.AtEnd

const b = ad * (al - 1)
	am.Size = UDim2.new(1 / al, -b / al, 1, 0)
	ab.AddCorner(am, 6)
	return am
end

return {
	CloneNotification = ah,
	CreateAction = ai,
}
end a.a5=function()local ab=a.cache.a5 if not ab then ab={c=aa()}a.cache.a5=ab end return ab.c end end do local function aa()
const ab = a.B()
const ac = a.ag()
const ad = a.a5()
const ae = a.a()
.RunService
const af = a.Y()

const ag = {
	info = af.OriginalColor,
	success = Color3.fromRGB(244, 244, 244),
	warning = Color3.fromRGB(187, 187, 187),
	error = Color3.fromRGB(255, 255, 255),
}

return function(ah)
const ai = Instance.new"Frame"
ai.AnchorPoint = Vector2.new(0, 1)
	ai.BackgroundTransparency = 1
	ai.Position = UDim2.new(0, 12, 1, -12)
	ai.Size = UDim2.new(1, -24, 1, -24)
	ai.Parent = ah

const aj = Instance.new"UISizeConstraint"
aj.MaxSize = Vector2.new(390, math.huge)
	aj.Parent = ai

const ak = Instance.new"UIListLayout"
ak.VerticalAlignment = Enum.VerticalAlignment.Bottom
	ak.HorizontalAlignment = Enum.HorizontalAlignment.Left
	ak.SortOrder = Enum.SortOrder.LayoutOrder
	ak.Padding = UDim.new(0, 8)
	ak.Parent = ai

const function al(am, b, c)
const d = ad.CloneNotification()
		const e = d.Progress
		const f = e.Fill

const g = (c and c.Type) or "info"
		f.BackgroundColor3 = ag[g] or ag.info

const h = if c then c.Actions else nil
		const i = if h then #h else 0
		d.Actions.Visible = i > 0

const j = (c and c.Duration) or 4
		const k = not (c and c.Persistent) and j > 0 and j < math.huge
		e.Visible = k

const l = d.Message
		ab.Bind(l.Description, b)
		l.Description.Visible = b ~= ""

const m = l.Header
		const n = if g == "warning" or g == "error" then "!  " elseif g == "success" then "✓  " else ""
		ab.Watch(m, function() m.Title.Text = n .. ab.Text(am) end)
		m.Title.Size = UDim2.new(1, if k then -84 else -23, 0, 18)
		m.Countdown.Visible = k

const function o()
			if d.Parent then
				d:Destroy()
			end
		end

if h then
			for p, q in h do
				const r = ad.CreateAction(ab.Text(q.Text), p, i)
				r.Parent = d.Actions

r.Activated:Once(function()
					o()
					const s, t = pcall(q.Callback)

if not s then
						al("Action Failed", `Notification action failed: {t}`, { Type = "error" })
					end
				end)
			end
		end

if k then
			const p = os.clock() + j
			local q = math.ceil(j)
			m.Countdown.Text = `{q}s`

const r = ae.Heartbeat:Connect(function()
				const r = p - os.clock()
				if r <= 0 then
					o()
					return
				end

f.Size = UDim2.fromScale(r / j, 1)
				const s = math.ceil(r)

if s ~= q then
					q = s
					m.Countdown.Text = `{q}s`
				end
			end)

d.Destroying:Once(function()
				r:Disconnect()
			end)
		end

m.ImageButton.Activated:Once(o)
		const p = Instance.new"UIScale"
p.Scale = if ac.Enabled() then 0.94 else 1
		p.Parent = d
		d.Parent = ai
		ac.Play(p, ac.Enter, {Scale = 1})
		return o
	end

return al
end
end a.a6=function()local ab=a.cache.a6 if not ab then ab={c=aa()}a.cache.a6=ab end return ab.c end end do local function aa()
const ab = a.Y()
const ac = a.aj()

local ad

const function ae(af, ag, ah)
const ai = ac(af, ag, UDim2.fromOffset(ah, 2))
	ai.Name = ag .. "Button"
	ai.BackgroundTransparency = 0
	ai.Size = UDim2.fromOffset(60, 20)
	return ai
end

const function af()
	const ag = Instance.new"Frame"
ag.Active = true
	ag.BackgroundColor3 = ab.BackgroundColor
	ag.BackgroundTransparency = 0.05
	ag.BorderSizePixel = 0
	ag.ClipsDescendants = true
	ag.Visible = false
	ab.AddCorner(ag, 5)

const ah = Instance.new"Frame"
ah.Name = "Controls"
	ah.BackgroundTransparency = 1
	ah.Position = UDim2.fromOffset(5, 29)
	ah.Size = UDim2.new(1, -10, 0, 24)
	ah.Parent = ag

const ai = Instance.new"ScrollingFrame"
ai.AutomaticCanvasSize = Enum.AutomaticSize.XY
	ai.BackgroundTransparency = 1
	ai.BorderSizePixel = 0
	ai.CanvasSize = UDim2.new()
	ai.ElasticBehavior = Enum.ElasticBehavior.Never
	ai.ScrollBarThickness = 6
	ai.ScrollingDirection = Enum.ScrollingDirection.XY
	ai.Position = UDim2.fromOffset(5, 58)
	ai.Size = UDim2.new(1, -10, 1, -63)
	const aj = ab.AddListLayout(ai, 4)
	ai.Parent = ag

return {
		Main = ag,
		Box = ai,
		Layout = aj,
		CopyButton = ae(ah, "Copy", 0),
		ClearButton = ae(ah, "Clear", 64),
	}
end

const function ag()

const ah = ad
	if ah then return ah:Clone() end

const ai = Instance.new"TextLabel"
ai.AutomaticSize = Enum.AutomaticSize.X
	ai.BackgroundTransparency = 1
	ai.Font = Enum.Font.Ubuntu
	ai.RichText = true
	ai.TextSize = 14
	ai.TextXAlignment = Enum.TextXAlignment.Left
	ai.Size = UDim2.fromOffset(0, 15)

ad = ai
	return ai:Clone()
end

return {
	CreateConsole = af,
	CloneLogLabel = ag,
}
end a.a7=function()local ab=a.cache.a7 if not ab then ab={c=aa()}a.cache.a7=ab end return ab.c end end do local function aa()

local ab = { spaces = 4, highlighting = true }
local ac = clonefunction
local ad = string
local ae = game
local af = ac(ad.sub)
local ag = ac(ad.format)
local ah = ac(ad.rep)
local ai = ac(ad.byte)
local aj = ac(ad.match)
local ak = ac(ae.GetFullName)
local al = ac(debug.getinfo)
local am = math.huge
local b = ac(typeof)
local c = ac(pairs)
local d = ac(assert)
local e = ac(tostring)
local f = ac(table.concat)
local g = ac(getmetatable)
local h = ac(rawget)
local i = ac(rawset)
local j = ah(" ", ab.spaces or 4)
local k

local l = {
	Axes = true,
	BrickColor = true,
	CatalogSearchParams = true,
	CFrame = true,
	Color3 = true,
	ColorSequence = true,
	ColorSequenceKeypoint = true,
	DateTime = true,
	DockWidgetPluginGuiInfo = true,
	Enum = true,
	Faces = true,
	Instance = true,
	NumberRange = true,
	NumberSequence = true,
	NumberSequenceKeypoint = true,
	OverlapParams = true,
	PathWaypoint = true,
	PhysicalProperties = true,
	Random = true,
	Ray = true,
	RaycastParams = true,
	RaycastResult = true,
	Rect = true,
	Region3 = true,
	Region3int16 = true,
	TweenInfo = true,
	UDim = true,
	UDim2 = true,
	Vector2 = true,
	Vector2int16 = true,
	Vector3 = true,
	Vector3int16 = true,
}

local function m(n)
	local o, p, q = g(n)
	if not o or b(o) ~= "table" then
		return e(n)
	end

q = h(o, "__tostring")
	i(o, "__tostring", nil)
	p = e(n)
	i(o, "__tostring", q)
	return p
end

local function n(...)
	local o = {}

for p, q in c{ ... }do
		local r = b(q)
		local s = #o + 1
		if r == "string" then
			o[s] = ag('<font color="#00ff00">"%s"</font>', q)
		elseif r == "table" then
			o[s] = k(q, 0)
		else
			o[s] = m(q)
		end
	end

return f(o, ", ")
end

local function o(p)
	if al then
		local q = al(p)
		local r = {}

if q.nparams then
			for s = 1, q.nparams do
				r[s] = ag("p%d", s)
			end
			if q.isvararg then
				r[#r + 1] = "..."
			end
		end

return ag(
			'function (%s) --[[ Function Name: "%s" ]] end',
			f(r, ", "),
			q.namewhat or q.name or ""
		)
	end
	return "function () end"
end

local function p(q)
	local r = 1
	local s = {}
	while r <= #q do
		local t = af(q, r, r)
		if t == "\n" then
			s[r] = "\\n"
		elseif t == "\t" then
			s[r] = "\\t"
		elseif t == '"' then
			s[r] = '\\"'
		else
			local u = ai(t)
			if u < 32 or u > 126 then
				s[r] = ag("\\%d", u)
			else
				s[r] = t
			end
		end
		r = r + 1
	end
	return f(s)
end

local function q(r)
	if r == am then
		return "math.huge"
	elseif r == -am then
		return "-math.huge"
	end
	return m(r)
end

local function r(s, t)
	local u = b(s)
	local v = s

if u == "string" then
		if aj(s, "[^_%a%d]+") then
			v =
				ag(ab.highlighting and '<font color="#00ff00">"%s"</font>' or '"%s"', p(s))
		else
			return s
		end
	elseif u == "table" then
		t = t + 1
		v = k(s, t)
	elseif u == "number" or u == "boolean" then
		if ab.highlighting then
			v = ag('<font color="#ffff00">%s</font>', q(s))
		else
			v = q(s)
		end
	elseif u == "function" then
		v = o(s)
	elseif u == "Instance" then
		v = ak(s)
	else
		v = m(s)
	end

return ag("[%s]", v)
end

k = function(s, t, u)
	u = u or {}

if u[s] then
		return ag('"%s -- recursive table"', m(s))
	end

u[s] = true
	t = t or 0

local v = {}
	local w = ah(j, t)
	local x = ah(j, t + 1)

local y = 0
	for z, A in c(s) do
		local B = y + 1 ~= z
		local C = ag(B and "%s = " or "", r(z, t))
		local D = b(A)
		local E = #v + 1

if D == "string" then
			v[E] = ag(
				ab.highlighting and '%s%s<font color="#00ff00">"%s"</font>,\n' or '%s%s"%s",\n',
				x,
				C,
				p(A)
			)
		elseif D == "number" or D == "boolean" then
			v[E] = ag(
				ab.highlighting and '%s%s<font color="#ffff00">%s</font>,\n' or "%s%s%s,\n",
				x,
				C,
				q(A)
			)
		elseif D == "table" then
			v[E] =
				ag("%s%s%s,\n", x, C, k(A, t + 1, u))
		elseif D == "userdata" then
			v[E] = ag("%s%s newproxy(),\n", x, C)
		elseif D == "function" then
			v[E] = ag("%s%s%s,\n", x, C, o(A))
		elseif D == "Instance" then
			v[E] = ag("%s%s%s,\n", x, C, ak(A))
		elseif l[D] then
			v[E] = ag("%s%s%s.new(%s),\n", x, C, D, m(A))
		else
			v[E] = ag('%s%s"%s",\n', x, C, m(A))
		end

y = y + 1
	end

local z = v[#v]
	if z then
		v[#v] = `{af(z, 0, -3)}\n`
	end

if y > 0 then
		if t < 1 then
			return ag("{\n%s}", f(v))
		else
			return ag("{\n%s%s}", f(v), w)
		end
	else
		return "{}"
	end
end

local s = {}

s.Serialize=function(t)
if b(t) ~= "table" then
		error"invalid argument #1 to 'Serialize' (table expected)"
end
	d(b(t) == "table", "")
	return k(t)
end

s.FormatArguments=function(...)
return n(...)
end

s.FormatString=function(t)
if b(t) ~= "string" then
		error"invalid argument #1 to 'FormatString' (string expected)"
end
	return p(t)
end

s.UpdateConfig=function(t)
d(b(t) == "table", "invalid argument #1 to 'UpdateConfig' (table expected)")
	ab.spaces = t.spaces or 4
	ab.highlighting = t.highlighting
	j = ah(" ", ab.spaces or 4)
end

return s
end a.a8=function()local ab=a.cache.a8 if not ab then ab={c=aa()}a.cache.a8=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()
.RunService

const ad = a.a8()
const ae = a.a7()

const af = 30
const ag = Color3.new(1, 1, 1)
const ah = Color3.fromRGB(255, 230, 30)
const ai = Color3.fromRGB(255, 0, 0)
const aj = Color3.fromRGB(200, 200, 255)

const function ak(...)
	const al = select("#", ...)
	if al == 1 then return tostring((...)) end

const am = table.create(al)

for b = 1, al do
		am[b] = tostring(select(b, ...))
	end

return table.concat(am, " ")
end

return function(al, am)
	const b= {}
	const c= {}

local d
local e
local f = false

const function g()
return table.remove(b) or ae.CloneLogLabel()
	end

local h = true
	local i = false

const function j()
return al.CanvasPosition.Y >= al.AbsoluteCanvasSize.Y - al.AbsoluteWindowSize.Y - 1
	end

al:GetPropertyChangedSignal"CanvasPosition":Connect(function()
		h = j()
	end)

const function k()
		if i then
			return
		end

i = true
		ac.Heartbeat:Once(function()
			i = false
			const l = math.max(0, am.AbsoluteContentSize.Y - al.AbsoluteWindowSize.Y)
			al.CanvasPosition = Vector2.new(al.CanvasPosition.X, l)
			h = true
		end)
	end

const function l()
return h or j()
	end

const function m()
		for n, o in c do
			o.Parent = nil
			table.insert(b, o)
		end
		table.clear(c)

if d then
			d.Parent = nil
			table.insert(b, d)
			d = nil

e = nil
			f = false
		end
	end

const function n()
		const o = ab.Notify
const p = table.create(#c)

for q, r in c do
			local s = string.gsub(r.Text, '<font color="#00ff00">', "")
			s = string.gsub(s, '<font color="#ffff00">', "")
			s = string.gsub(s, "</font>", "")
			p[q] = s
		end

if #p == 0 then
			o("Console", "There is nothing to copy", { Type = "warning" })
			return
		end

const q, r = pcall(setclipboard, table.concat(p, "\n"))
		if q then
			o("Console", "Console output copied", { Type = "success" })
		else
			o("Console", `Copy failed: {r}`, { Type = "error" })
		end
	end

const function o(p, q)
		const r = l()
		local s = if #c == 0 then 1 else c[#c].LayoutOrder + 1

for t, u in p do
			const v = if #c == af then table.remove(c, 1) else nil
			const w = v or g()

w.LayoutOrder = s
			s += 1

w.TextColor3 = q
			w.Text = u

if not v then w.Parent = al end
			table.insert(c, w)
		end

if d then
			d.LayoutOrder = s
		end

if r then
			k()
		end
	end

const function p(q, r, ...)
		const s = `[{os.date"%X"}] [{q}] `
		const t = ak(...):split"\n"
t[1] = s .. t[1]
		o(t, r)
	end

const function q(...)

const r = select("#", ...)
		if r == 0 then return end

const s = `[{os.date"%X"}] [Table] `
		const t= {}

for u = 1, r do
			const v = select(u, ...)
			const w = tostring(if type(v) == "table" then ad.Serialize(v) else v)
			const x = w:split"\n"
x[1] = s .. x[1]

if #x >= af then

table.move(x, #x - af + 1, #x, 1, t)
			else
				const y = math.max(0, #t + #x - af)
				const z = #t - y

if y > 0 then

table.move(t, y + 1, #t, 1)
				end

table.move(x, 1, #x, z + 1, t)
			end
		end

o(t, aj)
	end

const function r(s, ...)
		const t = ak(...)
		if d and e == t then
			f = not s
			return
		end

if f and e then
			p("Info", ag, e)
		end

const u = d or g()
		if not d then
			u.LayoutOrder = if #c == 0 then 1 else c[#c].LayoutOrder + 1
			u.TextColor3 = ag
			d = u
		end

u.Text = t
		f = not s
		e = t

if not u.Parent then
			const v = l()
			u.Parent = al

if v then
				k()
			end
		end
	end

return {
		Clear = m,
		Copy = n,
		Log = function(...) p("Info", ag, ...) end,
		Warn = function(...) p("Warn", ah, ...) end,
		Error = function(...) p("Error", ai, ...) end,
		Table = q,
		Status = r,
	}
end
end a.a9=function()local ab=a.cache.a9 if not ab then ab={c=aa()}a.cache.a9=ab end return ab.c end end do local function aa()
const ab = a.ai()
const ac = a.a7()
const ad = a.a9()

const ae = a.a()
const af = ae.GuiService
const ag = 8

return function(ah, ai)
const aj = ac.CreateConsole()
	const ak = aj.Main

const al = Vector2.new(450, ai.AbsoluteSize.Y)
	const am = ab(ak, "PTatlas Console", ah, al, Vector2.new(300, 180))

const b = ad(aj.Box, aj.Layout)
	aj.CopyButton.Activated:Connect(b.Copy)
	aj.ClearButton.Activated:Connect(b.Clear)

const function c()
		if ak.Visible then
			ak.Visible = false
		else
			const d = am.SetSize(am.GetExpandedSize().X, ai.AbsoluteSize.Y)
			const e = d.X

const f = ah.AbsoluteSize
			const g = ai.AbsolutePosition.X + ai.AbsoluteSize.X + ag
			const h = math.clamp(g, ag, math.max(ag, f.X - e - ag))

ak.Position = UDim2.fromOffset(h, ai.AbsolutePosition.Y + af:GetGuiInset().Y)
			ak.Visible = true
		end
	end

const d= {
		Toggle = c,

Log = b.Log,
		Warn = b.Warn,
		Error = b.Error,
		Table = b.Table,
		Status = b.Status,
	}

ak.Parent = ah
	return d
end
end a.ba=function()local ab=a.cache.ba if not ab then ab={c=aa()}a.cache.ba=ab end return ab.c end end do local function aa()
const ab = a.ag()
const ac = a.Y()

return function(ad)
	const ae = Instance.new"UIStroke"
ae.Name = "SearchHighlight"
	ae.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ae.Color = ac.MainColor()
	ae.Thickness = 2
	ae.Parent = ad
	if ab.Enabled() then
		ae.Thickness = 4
		ae.Transparency = 0.55
		ab.Play(ae, ab.Enter, { Thickness = 2, Transparency = 0 })
	end

task.delay(0.9, function()
		if not ae.Parent then
			return
		end

const af = ab.Create(ae, ac.Tween16, {
			Transparency = 1,
		})

af.Completed:Once(function() ae:Destroy() end)
		af:Play()
	end)
end
end a.bb=function()local ab=a.cache.bb if not ab then ab={c=aa()}a.cache.bb=ab end return ab.c end end do local function aa()

local ab = false
const ac= {}

const function ad(ae)
const af = ae:lower():match"^%s*(.-)%s*$"
if af ~= "zov" and af ~= "mono" then return false end
	const ag = af == "zov"
	if ab ~= ag then
		ab = ag
		for ah in ac do ah() end
	end
	return true
end

const function ae(af)
	ac[af] = true
	af()
	return function() ac[af] = nil end
end

return { Command = ad, Watch = ae, Active = function() return ab end }
end a.bc=function()local ab=a.cache.bc if not ab then ab={c=aa()}a.cache.bc=ab end return ab.c end end do local function aa()
const ab = a.B()
a.b()
const ad = a.f()
const ae = a.ag()

const af = a.Y()
const ag = af.AddCorner
const ah = af.AddPadding
const ai = af.AddListLayout

const aj = 23

local ak
local al

local am
local b

const function c()
	if ak then
		return ak:Clone()
	end

const d = (Instance.new"TextButton")
d.AutoButtonColor = false
	d.BackgroundColor3 = Color3.fromHex"3351DB"
d.BackgroundTransparency = 1
	d.BorderSizePixel = 0
	d.Text = ""
	d.ClipsDescendants = true
	d.Size = UDim2.new(1, 0, 0, 26)
	ag(d, 4)

const e = Instance.new"ImageLabel"
e.BackgroundTransparency = 1
	e.Position = UDim2.fromOffset(10, 6)
	e.Size = UDim2.fromOffset(14, 14)
	e.Parent = d

const f = Instance.new"TextLabel"
f.BackgroundTransparency = 1
	f.Font = Enum.Font.GothamMedium
	f.TextColor3 = af.Muted
	e.ImageColor3 = af.Muted
	f.TextSize = 12
	f.TextXAlignment = Enum.TextXAlignment.Left
	f.Position = UDim2.fromOffset(34, 0)
	f.Size = UDim2.fromOffset(94, 26)
	f.TextTruncate = Enum.TextTruncate.AtEnd
	f.Parent = d

ak = d
	return d:Clone()
end

const function d()
	if al then
		return al:Clone()
	end

const e = (Instance.new"ScrollingFrame")
e.AutomaticCanvasSize = Enum.AutomaticSize.Y
	e.BackgroundTransparency = 1
	e.BorderSizePixel = 0
	e.CanvasSize = UDim2.new()
	e.ScrollBarThickness = 2
	e.ScrollBarImageTransparency = 0.6
	e.ScrollBarImageColor3 = af.Muted
	e.ScrollingDirection = Enum.ScrollingDirection.Y
	e.VerticalScrollBarInset = Enum.ScrollBarInset.None
	e.Size = UDim2.fromScale(1, 1)
	ah(e, { Bottom = 8, Top = 2, Left = 5, Right = 5 })

const f = Instance.new"Frame"
f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Size = UDim2.fromScale(1, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	ai(f, 7)
	f.Parent = e

al = e
	return e:Clone()
end

const function e()
if am then
		return am:Clone()
	end

const f = Instance.new"ScrollingFrame"
f.ScrollingDirection = Enum.ScrollingDirection.X
	f.ScrollBarThickness = 0
	f.AutomaticCanvasSize = Enum.AutomaticSize.X
	f.CanvasSize = UDim2.new()
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ClipsDescendants = true
	f.Size = UDim2.fromScale(1, 1)
	f.Visible = false
	ai(f, 2).FillDirection = Enum.FillDirection.Horizontal

am = f
	return f:Clone()
end

const function f()
if b then
		return b:Clone()
	end

const g = Instance.new"TextButton"
g.AutoButtonColor = false
	g.AutomaticSize = Enum.AutomaticSize.X
	g.BackgroundColor3 = af.FolderColor
	g.BorderSizePixel = 0
	g.Font = Enum.Font.GothamMedium
	g.TextColor3 = af.Muted
	g.TextSize = 12
	g.Size = UDim2.fromOffset(0, aj)
	ag(g, 4)
	ah(g, { Left = 8, Right = 8 })

b = g
	return g:Clone()
end

const function g(h, i)

if not h.Parent then
		return
	end

ae.Play(h, af.Tween16, {
		BackgroundTransparency = i,
	})
end

const function h(i, j, k)
	i.Visible = k
	i.Parent = if k then j else nil
end

return function(i, j, k, l, m)
	const n = c()
	ab.Bind(n.TextLabel, j)
	n.ImageLabel.Image = k or ""
	if j == "Farming" or j == "Webhook" then
		const o = Instance.new"TextLabel"
o.BackgroundTransparency = 1
		o.Size = UDim2.new(1, 0, 0, 21)
		o.Font = Enum.Font.GothamMedium
		o.TextSize = 10
		o.TextXAlignment = Enum.TextXAlignment.Left
		o.TextColor3 = Color3.fromHex"91A4D0"
ab.Bind(o, if j == "Farming" then "   ACTIVITIES" else "   TOOLS")
		o.Visible = i.TabButtons.Size.X.Offset > 40
		o.Parent = i.TabButtons
	end
	const o = Instance.new"Frame"
o.BorderSizePixel = 0
	o.Name = "ActiveTab"
	o.AnchorPoint = Vector2.new(0, 0.5)
	o.Size = UDim2.fromOffset(3, 0)
	o.Position = UDim2.fromScale(0, 0.5)
	o.BackgroundTransparency = 1
	o.BackgroundColor3 = af.Ice
	ag(o, 2)
	o.Parent = n
	n.Parent = i.TabButtons

const p = i.Tabs
	const q = #p + 1

const r = if m then e() else nil

if r then
		r.Parent = i.Navigation
	end

const s= {}
	const t= {}
	const u= {}
	local v

const w = d()
	w.Visible = false
	local x

if l then
		const y = d()
		y.Visible = false
		x = y
	end

i.Main.Destroying:Once(function()
		w:Destroy()
		if x then
			x:Destroy()
		end
	end)

n.MouseEnter:Connect(function()
		const y = ad.SelectedTab
		if not y or y.Index ~= q then
			g(n, 0.9)
		end
	end)

n.MouseLeave:Connect(function()
		const y = ad.SelectedTab
		if not y or y.Index ~= q then
			g(n, 1)
		end
	end)

const function y(z)
		if not x then
			return
		end

const A = z == true
		w.Size = UDim2.fromScale(if A then 0.5 else 1, 1)
		x.Position = UDim2.fromScale(0.5, 0)
		x.Size = UDim2.fromScale(0.5, 1)
		h(x, i.Content, w.Visible and A)

for B, C in s do
			C.SetLayout(A)
		end
	end

const function z()
		if not r or not v or not r.Visible then
			return
		end
		const A = v.Button
		const B = A.AbsolutePosition.X - r.AbsolutePosition.X
		const C = B + A.AbsoluteSize.X - r.AbsoluteWindowSize.X
		if B < 0 or C > 0 then
			r.CanvasPosition = Vector2.new(math.max(0, r.CanvasPosition.X + (if B < 0 then B else C)), 0)
		end
	end

const function A(B, C)
		const D = v == B
		ae.Play(B.Button, af.Tween16, {
			BackgroundColor3 = if D or C then af.ObjectLightColor else af.FolderColor,
			BackgroundTransparency = if C and not D then 0.3 else 0,
			TextColor3 = if D then af.Text else af.Muted,
		})
	end

const function B(C)
		if v == C then
			return
		end
		const D = v
		v = C
		if w.Visible and D and C then
			ae.Reveal(i.Content, true)
		end

for E, F in u do
			if F == D or F == C then
				A(F, false)
				for G, H in F.Folders do
					H.SetFiltered(F ~= C)
				end
			end
		end

task.defer(z)
		w.CanvasPosition = Vector2.new()
		if x then
			x.CanvasPosition = Vector2.new()
		end
	end

const function C()
		for D, E in u do
			if E.Button.Visible then
				B(E)
				return
			end
		end

B(nil)
	end

const function D(E, F)
		const G = f()
		ab.Bind(G, E)
		G.Parent = r

const H= { Button = G, Folders = F }
		table.insert(u, H)

G.MouseEnter:Connect(function()
			A(H, true)
		end)
		G.MouseLeave:Connect(function()
			A(H, false)
		end)

const function I()
			local J = false
			for K, L in F do
				if not L.IsHidden() then
					J = true
					break
				end
			end

G.Visible = J
			if (not J and v == H) or (J and not v) then
				C()
			end
		end

for J, K in F do
			t[K] = H
			K.SetFiltered(true)
			K.OnAvailabilityChanged(I)
		end
		I()

G.Activated:Connect(function()
			B(H)
		end)
	end

const function E(F)
		const G = t[F]

if G and not F.IsHidden() then
			B(G)
		end
	end

const function F(G)
		if r then
			r.Visible = G
			if G then
				task.defer(z)
			end
		end

if x then
			h(x, i.Content, G and ad.Desktop == true)
		end

h(w, i.Content, G)
		if G then
			i.SetSection(j, r ~= nil)
		end
		if n.Parent then
			ae.Play(o, ae.Enter, {
				Size = UDim2.fromOffset(3, if G then 16 else 0),
				BackgroundTransparency = if G then 0 else 1,
			})
			n.TextLabel.Font = if G then Enum.Font.GothamBold else Enum.Font.GothamMedium
			ae.Play(n.TextLabel, af.Tween16, {
				TextColor3 = if G then Color3.new(1, 1, 1) else af.Muted,
			})
			ae.Play(n.ImageLabel, af.Tween16, {
				ImageColor3 = if G then af.Ice else af.Muted,
			})
			g(n, if G then 0.29 else 1)
		end
	end

const function G()
		const H = ad.SelectedTab
		y(ad.Desktop)

if H then
			if H.Index ~= q then
				const I = p[H.Index]

if I then
					I.SetVisible(false)
				end
			end

H.Name = j
			H.Index = q
		else
			ad.SelectedTab = {
				Name = j,
				Index = q,
			}
		end

F(true)
	end

if #p == 1 then G() end
	n.Activated:Connect(G)

const H= {
		Folders = s,
		Button = n,
		Left = w,
		Right = x,

AddNavGroup = D,
		SelectGroup = E,

SetVisible = F,
		SetLayout = y,
		Select = G,
	}

y(ad.Desktop)
	table.insert(p, H)
	return H
end
end a.bd=function()local ab=a.cache.bd if not ab then ab={c=aa()}a.cache.bd=ab end return ab.c end end do local function aa()
const ab = a.B()
const ac = a.ag()
const ad = a.Y()
const ae = ad.AddCorner
const af = ad.AddPadding
local ag

const function ah(ai, aj, ak)
	const al = Instance.new"TextButton"
ab.Bind(al, aj)
	al.Font = Enum.Font.GothamMedium
	al.TextSize = 11
	al.TextColor3 = ad.Text
	al.BackgroundColor3 = ad.ObjectLightColor
	al.BorderSizePixel = 0
	al.Size = UDim2.fromOffset(48, 20)
	al.Position = UDim2.new(1, ak, 0, 36)
	ae(al, 4)
	ac.Button(al)
	al.Parent = ai
	return al
end

const function ai(aj)
	const ak = Instance.new"Frame"
ak.BackgroundTransparency = 1
	ak.Position = UDim2.fromOffset(5, 2)
	ak.Size = UDim2.new(1, -10, 0, 60)
	ak.Visible = false
	ak.Parent = aj

const al = Instance.new"TextBox"
al.BackgroundColor3 = ad.ObjectColor
	al.BorderSizePixel = 0
	al.ClearTextOnFocus = false
	al.Font = Enum.Font.GothamMedium
	al.PlaceholderColor3 = ad.Muted
	ab.Watch(al, function() al.PlaceholderText = ab.Text"Find a setting to pin…"end)
	al.TextColor3 = ad.Text
	al.TextSize = 13
	al.TextXAlignment = Enum.TextXAlignment.Left
	al.Size = UDim2.new(1, 0, 0, 30)
	ae(al, 4)
	af(al, { Left = 7 })
	ac.Focus(al, al)
	al.Parent = ak

const am = Instance.new"TextLabel"
am.BackgroundTransparency = 1
	am.Font = Enum.Font.GothamMedium
	am.TextColor3 = ad.Text
	am.TextSize = 11
	am.TextXAlignment = Enum.TextXAlignment.Left
	am.Text = "Введите название или раздел."
	am.Size = UDim2.new(1, -15, 0, 16)
	am.Position = UDim2.fromOffset(2, 38)
	am.TextTruncate = Enum.TextTruncate.AtEnd
	am.Parent = ak

return {
		Header = ak,
		Previous = ah(ak, "Prev", -101),
		Next = ah(ak, "Next", -48),
		TextBox = al,
		TextLabel = am,
	}
end

const function aj()
	if not ag then
		const ak = Instance.new"TextButton"
ak.AutoButtonColor = false
		ak.BackgroundColor3 = ad.FolderColor
		ak.BackgroundTransparency = 0
		ak.BorderSizePixel = 0
		ak.Text = ""
		ak.Size = UDim2.new(1, 0, 0, 44)
		ae(ak, 4)

const al = Instance.new"UIStroke"
al.Name = "SelectionOutline"
		al.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		al.Thickness = 2
		al.Enabled = false
		al.Parent = ak

const am = Instance.new"TextLabel"
am.Name = "Title"
		am.BackgroundTransparency = 1
		am.Font = Enum.Font.GothamMedium
		am.TextColor3 = ad.Text
		am.TextSize = 13
		am.Font = Enum.Font.GothamBold
		am.TextTruncate = Enum.TextTruncate.AtEnd
		am.TextXAlignment = Enum.TextXAlignment.Left
		am.Position = UDim2.fromOffset(34, 4)
		am.Size = UDim2.new(0.68, -50, 0, 18)
		am.Parent = ak

const b = Instance.new"TextLabel"
b.Name = "Path"
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.Gotham
		b.TextColor3 = ad.Muted
		b.TextTransparency = 0.1
		b.TextSize = 11
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Position = UDim2.fromOffset(34, 23)
		b.Size = UDim2.new(0.68, -50, 0, 16)
		b.Parent = ak

const c = Instance.new"TextLabel"
c.Name = "Value"
		c.BackgroundColor3 = ad.ObjectLightColor
		c.BorderSizePixel = 0
		c.Font = Enum.Font.GothamMedium
		c.TextColor3 = ad.Text
		c.TextSize = 12
		c.TextTruncate = Enum.TextTruncate.AtEnd
		c.Position = UDim2.new(0.68, -8, 0.25, 0)
		c.Size = UDim2.new(0.32, -26, 0.5, 0)
		ae(c, 4)
		c.Parent = ak

const d = Instance.new"TextButton"
d.Name = "Pin"
		d.TextSize = 17
		d.BackgroundTransparency = 1
		d.Size = UDim2.fromOffset(32, 44)
		d.Parent = ak

const e = Instance.new"TextButton"
e.Name = "Back"
		e.AutoButtonColor = false
		e.BackgroundTransparency = 1
		e.Text = ""
		e.Position = UDim2.new(1, -26, 0.5, -8)
		e.Size = UDim2.fromOffset(16, 16)
		e.Parent = ak

for f = 1, 2 do
			const g = Instance.new"Frame"
g.Name = "Stroke"
			g.AnchorPoint = Vector2.new(0.5, 0.5)
			g.BackgroundColor3 = ad.Ice
			g.BorderSizePixel = 0
			g.Rotation = if f == 1 then 231 else 129
			g.Position = UDim2.fromOffset(8, if f == 1 then 6 else 10)
			g.Size = UDim2.fromOffset(6, 1)
			g.Parent = e
		end

ag = ak
	end

return (ag

):Clone()
end

return {
	CreateContents = ai,
	CloneResult = aj,
}
end a.be=function()local ab=a.cache.be if not ab then ab={c=aa()}a.cache.be=ab end return ab.c end end do local function aa()

const ab= {
	["твин"] = "tween",
	["главная"] = "home",
	["мед"] = "honey",
	["рюкзак"] = "backpack",
	["ферма"] = "farming",
	["фарм"] = "farm",
	["автофарм"] = "autofarm",
	["поле"] = "field",
	["поля"] = "field",
	["маска"] = "mask",
	["цвет"] = "color",
	["сбор"] = "collect",
	["токены"] = "token",
	["приоритеты"] = "priorit",
	["события"] = "events",
	["ростки"] = "sprout",
	["росток"] = "sprout",
	["грибы"] = "puffshroom",
	["пузыри"] = "bubble",
	["шары"] = "balloon",
	["конвертация"] = "convert",
	["движение"] = "movement",
	["огонь"] = "fire",
	["босс"] = "boss",
	["боссы"] = "boss",
	["бой"] = "combat",
	["монстры"] = "monster",
	["квесты"] = "quest",
	["задания"] = "quest",
	["игрушки"] = "toys",
	["плантеры"] = "planter",
	["горшки"] = "planter",
	["нектар"] = "nectar",
	["настройки"] = "settings",
	["интерфейс"] = "interface",
	["анимации"] = "motion",
	["эффекты"] = "motion",
	["плавность"] = "motion",
	["конфиг"] = "config",
	["вебхук"] = "webhook",
	["дискорд"] = "discord",
	["таймеры"] = "timer",
	["скрыть"] = "hide",
	["лаг"] = "lag",
	["курсор"] = "cursor",
}

const function ac(ad)
ad = ad:gsub(utf8.charpattern, function(ae)
		const af = utf8.codepoint(ae)
		if af == 1025 or af == 1105 then return "е" end
		return if af >= 1040 and af <= 1071 then utf8.char(af + 32) else ae
	end)
	return (ad:lower():gsub("[_%s%p]+", " "):gsub("^ +", ""):gsub(" +$", ""))
end

const function ad(ae)
const af = {}
	for ag in ac(ae):gmatch"%S+"do
		table.insert(af, ab[ag] or ag)
	end
	return af
end

const function ae(af, ag, ah, ai)
if af == ai then
		return 0
	end
	local aj = if af:find(ai, 1, true) == 1 then 1 else 2
	for ak, al in ah do
		if af:find(al, 1, true) then
			continue
		end
		if not ag:find(al, 1, true) then
			return nil
		end
		aj += 2
	end
	return aj
end

return { Normalize = ac, Parse = ad, Score = ae }
end a.bf=function()local ab=a.cache.bf if not ab then ab={c=aa()}a.cache.bf=ab end return ab.c end end do local function aa()
const ab = a.bc()
const ac = a.B()
const ad = a.A()

const function ae(af, ag)
const ah = af:split" / "
for ai, aj in ah do
		ah[ai] = if ag then ad(aj) else ac.Text(aj)
	end
	return table.concat(ah, " / ")
end

const af = a.ag()
a.b()
const ah = a.f()
const ai = a.h().Values

const aj = a.a()
.UserInputService
const ak = a.e()

const al = a.bd()

const am = a.Y()
const b = a.be()

const c = a.bf()

const d = 24

const function e()
const f = ah.SelectedTab
	return f ~= nil and f.Name == "Search"
end

return function(f)
const g = al(f, "Search")
	g.Button:Destroy()

const h = g.Left
	h.Position = UDim2.fromOffset(0, 62)
	h.Size = UDim2.new(1, 0, 1, -62)
	const i = h.Frame
	const j = b.CreateContents(f.Content)
	h:GetPropertyChangedSignal"Visible":Connect(function()
		j.Header.Visible = h.Visible
		if not h.Visible then
			j.TextBox:ReleaseFocus()
		end
	end)
	const k = j.TextLabel
	const l = j.TextBox

const m= {}
	const n= {}

const o= {}

local p
local q, r = "", 0
	local s, t = 0, 0
	const u= {}

const function v(w)
		const x = r
		r = w

if x ~= 0 then
			m[x].SelectionOutline.Enabled = false
		end

if w ~= 0 then
			const y = m[w]
			y.SelectionOutline.Color = am.MainColor()
			y.SelectionOutline.Enabled = true

const z = h.AbsoluteWindowSize.Y
			const A = y.AbsolutePosition.Y - h.AbsolutePosition.Y
			const B = A + y.AbsoluteSize.Y

if A < 0 or B > z then
				const C = if A < 0 or y.AbsoluteSize.Y >= z then A else B - z
				const D = math.max(0, h.AbsoluteCanvasSize.Y - z)

const E = h.CanvasPosition
				h.CanvasPosition = Vector2.new(E.X, math.clamp(E.Y + C, 0, D))
			end
		end
	end

const function w(x)
		const y = n[x]
		if y and y.IsAvailable() then
			p = nil
			l:ReleaseFocus()
			y.NavigateTo()
		end
	end

const function x(y)
		v(0)
		h.CanvasPosition = Vector2.new()
		t = y
		const z = s
		const A = #u
		s = math.min(d, A - t)
		for B = 1, s do
			const C = u[t + B].Item
			local D = m[B]

if not D then
				const E = b.CloneResult()
				D = E

E.LayoutOrder = B + 2
				E.Parent = i
				m[B] = E

const function F()
					w(B)
				end

E.Pin.Activated:Connect(function()
					const G = n[B]
					if G and G.ID then ac.TogglePin(G.ID) end
				end)
				E.Activated:Connect(F)
				E.Back.Activated:Connect(F)

E.MouseEnter:Connect(function()
					af.Play(E, am.Tween12, { BackgroundColor3 = am.ObjectLightColor })
				end)
				E.MouseLeave:Connect(function()
					af.Play(E, am.Tween16, { BackgroundColor3 = am.FolderColor })
				end)
			end

if n[B] ~= C then
				n[B] = C
				D.Visible = true
				D.Path.Text = ae(C.Path)
				D.Title.Text = ac.Text(C.Title)
			end

const E = C.ID
			D.Pin.Visible = E ~= nil
			const F = E and table.find(ac.Pins, E)
			D.Pin.Text = if F then "★" else "☆"
			D.Pin.TextColor3 = if F then Color3.new(1,1,1) else am.Muted

const G = if E and C.Kind ~= "TextBox" then ai[E] else nil

if G == nil then
				D.Value.Text = ac.Text(C.Kind)
			elseif type(G) == "boolean" then
				D.Value.Text = ac.Text(if G then "On" else "Off")
			elseif type(G) == "table" then
				const H = {}
				for I, J in G do
					if J then
						table.insert(H, I)
					end
				end

table.sort(H)
				D.Value.Text = if #H > 0 then table.concat(H, ", ") else ac.Text"None"
else
				D.Value.Text = tostring(G)
			end
		end

const B = A > d
		j.Previous.Visible = B
		j.Next.Visible = B
		j.Previous.Interactable = t > 0
		j.Next.Interactable = t + s < A
		j.Previous.TextTransparency = if t > 0 then 0 else 0.6
		j.Next.TextTransparency = if t + s < A then 0 else 0.6
		k.Size = UDim2.new(1, if B then -110 else -4, 0, 16)
		k.Text = if q == ""
			then ac.Text"↑ ↓ Select   ·   Enter Open   ·   Esc Back"
elseif A == 0 then ac.Text"No results. Try a different name."
elseif B then `{t + 1}–{t + s} {ac.Text"of"} {A}`
			elseif A == 1 then ac.Text"1 result   ·   Enter to open"
else `{A}   ·   {ac.Text"Enter to open"}`

for C = s + 1, z do
			m[C].Visible = false
			n[C] = nil
		end
	end

j.Previous.Activated:Connect(function()
		if t > 0 then
			x(t - d)
		end
	end)
	j.Next.Activated:Connect(function()
		if t + s < #u then
			x(t + d)
		end
	end)

const function y()
		const z = c.Parse(q)
		const A = table.concat(z, " ")
		table.clear(u)
		for B, C in o do
			local D = if #z == 0
				then (if C.Item.Kind == "Page" then 0 else nil)
				else c.Score(C.Title, C.Context, z, A)
			if D and C.Item.IsAvailable() then
				C.Rank = D
				table.insert(u, C)
			end
		end
		table.sort(u, function(B, C)
			if B.Rank == C.Rank then
				return B.Order < C.Order
			end
			return B.Rank < C.Rank
		end)

x(0)
	end

const function z()
		l:ReleaseFocus()
		if e() and p then
			const A = p
			p = nil
			A.Select()
		end
	end

l.FocusLost:Connect(function(A)
		const B = if r == 0 then 1 else r
		v(0)

if A and e() then
			w(B)
		end
	end)

ak.Add("search_navigation", aj.InputBegan:Connect(function(A)
		const B = A.KeyCode
		if (B == Enum.KeyCode.Tab or B == Enum.KeyCode.Up or B == Enum.KeyCode.Down)
			and e() and l:IsFocused() then
			const C = s

if C > 0 then
				const D = B == Enum.KeyCode.Up or (B == Enum.KeyCode.Tab and (
					aj:IsKeyDown(Enum.KeyCode.LeftShift)
					or aj:IsKeyDown(Enum.KeyCode.RightShift)))

if D and r <= 1 then
					x(if t > 0 then t - d else math.floor((#u - 1) / d) * d)
					v(s)
				elseif not D and r == C then
					x(if t + C < #u then t + C else 0)
					v(1)
				else
					v(r + (if D then -1 else 1))
				end
			end
		end
	end))

l:GetPropertyChangedSignal"Text":Connect(function()
		const A = l.Text
		const B, C = A:gsub("\t", "")

if C > 0 then
			const D = l.CursorPosition
			l.Text = B

if D > 0 then
local E, F =A:sub(1, D - 1):gsub("\t", "")
				l.CursorPosition = D - F
			end
		end

const D = string.lower(B:match"^%s*(.-)%s*$"or "")
		if D ~= q then
			ab.Command(D)
			q = D
			y()
		end
	end)

const function A()
		if e() then
			z()
		else
			const B = ah.SelectedTab
			p = if B then f.Tabs[B.Index] else nil
			g.Select()
			j.Header.Visible = true

q = ""
			l.Text = ""
			y()
			l:CaptureFocus()
		end
	end

ac.Watch(j.Header, function()
		for B = 1, s do
			const C = n[B]
			if C then
				const D = m[B]
				D.Path.Text = ae(C.Path)
				D.Title.Text = ac.Text(C.Title)
				const E = C.ID and table.find(ac.Pins, C.ID)
				D.Pin.Text = if E then "★" else "☆"
				D.Pin.TextColor3 = if E then Color3.new(1,1,1) else am.Muted
			end
		end
	end, true)
	ac.Watch(j.Header, function()
		if e() then x(t) end
	end)

const function B(C)
		table.clear(o)
		for D, E in C do
			o[D] = {
				Item = E,
				Order = D,
				Rank = 0,
				Title = c.Normalize(E.Title .. " " .. ad(E.Title)),
				Context = c.Normalize(E.Path .. " " .. ae(E.Path, true) .. " " .. (E.ID or "")),
			}
		end
	end

return {
		TextBox = l,
		IsOpen = e,
		Close = z,

Toggle = A,
		SetItems = B,
	}
end
end a.bg=function()local ab=a.cache.bg if not ab then ab={c=aa()}a.cache.bg=ab end return ab.c end end do local function aa()
const ab = a.bc()
const ac = Color3.new(1,1,1)
const ad = Color3.fromRGB(12,12,12)
const ae = ColorSequence.new(ac, Color3.fromRGB(192,192,192))
const af = Color3.fromRGB(0,50,160)
const ag = Color3.fromRGB(218,41,28)
const ah = ColorSequence.new{
	ColorSequenceKeypoint.new(0,ac),
	ColorSequenceKeypoint.new(0.333,ac),
	ColorSequenceKeypoint.new(0.334,af),
	ColorSequenceKeypoint.new(0.666,af),
	ColorSequenceKeypoint.new(0.667,ag),
	ColorSequenceKeypoint.new(1,ag),
}

return function(ai, aj)
	const ak = Instance.new"Frame"
ak.Name = "PTatlas"
	ak.BackgroundColor3 = ac
	ak.BorderSizePixel = 0
	ak.Size = UDim2.fromOffset(aj, aj)
	const al = Instance.new"UICorner"
al.CornerRadius = UDim.new(0.30, 0)
	al.Parent = ak
	const am = Instance.new"UIGradient"
am.Parent = ak
	const b = Instance.new"TextLabel"
b.BackgroundTransparency = 1
	b.Size = UDim2.fromScale(1,1)
	b.Text = "PT"
	b.TextSize = math.round(aj * 0.53)
	b.Font = Enum.Font.GothamBlack
	b.TextStrokeColor3 = ad
	b.Parent = ak
	const function c()
		const d = ab.Active()
		am.Color = if d then ah else ae
		am.Rotation = if d then 90 else 55
		b.TextColor3 = if d then ac else ad
		b.TextStrokeTransparency = if d then 0.24 else 1
	end
	ak.Destroying:Once(ab.Watch(c))
	ak.Parent = ai
	return ak
end
end a.bh=function()local ab=a.cache.bh if not ab then ab={c=aa()}a.cache.bh=ab end return ab.c end end do local function aa()
const ab = a.bh()
const ac = a.Y()

return function(ad, ae)
const af = Instance.new"ImageButton"
af.BackgroundTransparency = 1
	af.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
	af.Position = UDim2.new(0.5, -22, 0, 12)
	af.Size = UDim2.fromOffset(44, 44)
	af.Visible = false
	ac.AddCorner(af, 6)

const ag = ab(af, 32)
	ag.Position = UDim2.fromOffset(6, 6)

const ah = Instance.new"UIDragDetector"
ah.Parent = af

local ai

ah.DragStart:Connect(function(aj)
		ai = aj
	end)

ah.DragEnd:Connect(function(aj)
		if ai and (aj - ai).Magnitude < 4 then
			ae.Visible = not ae.Visible
		end

ai = nil
	end)

af.Parent = ad

return function(aj)

if af.Visible and not aj then
			ae.Visible = true
		end

af.Visible = aj
	end
end
end a.bi=function()local ab=a.cache.bi if not ab then ab={c=aa()}a.cache.bi=ab end return ab.c end end do local function aa()

return function()
	const ab = table.create(30, 0)
	local ac

const function ad(ae, af)
		const ag = math.floor(ae / 120)
		const ah = math.min(30, ag - (ac or ag))
		if ah > 0 then
			table.move(ab, ah + 1, 30, 1)
			for ai = 31 - ah, 30 do ab[ai] = 0 end
		end
		ac = ag
		ab[30] += math.max(0, af)
		return ab
	end

const function ae()
		ac = nil
		for af = 1, 30 do ab[af] = 0 end
	end
	return {Record = ad, Reset = ae}
end
end a.bj=function()local ab=a.cache.bj if not ab then ab={c=aa()}a.cache.bj=ab end return ab.c end end do local function aa()

const ab = a.bj()()
const ac = Instance.new"BindableEvent"

return {
	Bind = function(ad, ae)
		const af = ac.Event:Connect(ae)
		ad.Destroying:Once(function() af:Disconnect() end)
	end,
	Update = function(ad, ae, af, ag, ah)
		const ai = ab.Record(ad, ae)
		ac:Fire(ai, af, ag, ah)
	end,
	Reset = ab.Reset,
}
end a.bk=function()local ab=a.cache.bk if not ab then ab={c=aa()}a.cache.bk=ab end return ab.c end end do local function aa()
const ab = a.B()
const ac = a.bk()
const ad = a.h()
const ae = a.Y()
const af = a.a()
.LocalPlayer
const ag = a.bh()

return function(ah)
	const ai = Instance.new"Frame"	ai.Name = "MiniStats"
	ai.BackgroundTransparency = 1
	ai.Size = UDim2.fromScale(1,1)
	ai.Visible = false
	ai.Parent = ah

const aj = Instance.new"ImageLabel"
aj.Size = UDim2.fromOffset(36,36)
	aj.Position = UDim2.fromOffset(7,7)
	aj.BackgroundColor3 = ae.ObjectLightColor
	aj.BorderSizePixel = 0
	aj.Image = `rbxthumb://type=AvatarHeadShot&id={af.UserId}&w=150&h=150`
	ae.AddCorner(aj, 18)
	aj.Parent = ai
	const ak = ag(ai, 34)
	ak.Position = UDim2.fromOffset(8,8)
	const function al()
		aj.Visible = aj.IsLoaded and not ad.State.anonymous
		ak.Visible = not aj.Visible
	end
	aj:GetPropertyChangedSignal"IsLoaded":Connect(al)
	aj.Destroying:Once(ad.Subscribe("anonymous", al))
	al()

const function am(b, c, d)
		const e = Instance.new"TextLabel"
e.BackgroundTransparency = 1
		e.Font = if d then Enum.Font.GothamBold else Enum.Font.GothamMedium
		e.TextColor3 = if d then Color3.new(1,1,1) else ae.Muted
		e.TextSize = c
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.TextTruncate = Enum.TextTruncate.AtEnd
		e.Position = UDim2.fromOffset(52,b)
		e.Size = UDim2.new(1,-116,0,17)
		e.Parent = ai
		return e
	end
	const b = am(7,13,true)
	b.TextColor3 = ae.Ice
	const c = am(25,10,false)
	b.Text = "PTatlas"
	c.Text = "—"
	const d= {}
	for e = 1, 7 do
		const f = Instance.new"Frame"
f.BorderSizePixel = 0
		f.BackgroundColor3 = if e == 7 then ae.Pink else ae.Ice
		f.BackgroundTransparency = 0.75
		f.Size = UDim2.fromOffset(4,4)
		f.Position = UDim2.new(1,-62+ e * 6,0,14)
		ae.AddCorner(f, 1)
		f.Parent = ai
		d[e] = f
	end
	const e = am(24,10,true)
	e.Position = UDim2.new(1,-58,0,24)
	e.Size = UDim2.fromOffset(44,17)
	e.TextXAlignment = Enum.TextXAlignment.Center
	e.Text = "—"
	ac.Bind(ai, function(f, g, h, i)
		b.Text = h .. "  " .. ab.Text"honey"
c.Text = g .. " " .. ab.Text"/ h"
e.Text = if i < 0 then "—" else `{math.round(100*i)}%`
		for j, k in d do
			k.BackgroundTransparency = if j <= math.round(i * 7) then 0 else 0.75
		end
	end)
	return ai
end
end a.bl=function()local ab=a.cache.bl if not ab then ab={c=aa()}a.cache.bl=ab end return ab.c end end do local function aa()
const ab = a.B()
const ac = a.bl()
const ad = a.ag()
const ae = a.bh()
const af = a.a()
const ag = a.Y()
const ah = a.ai()
const ai = a.aj()

const aj = 50
const ak = 154

const function al(am, b, c, d)
	const e = Instance.new"TextLabel"
e.Text = b
	e.BackgroundTransparency = 1
	e.Font = Enum.Font.GothamBold
	e.TextSize = c
	e.TextColor3 = Color3.fromRGB(243, 243, 243)
	e.TextXAlignment = Enum.TextXAlignment.Left
	e.Position = UDim2.fromOffset(d, 0)
	e.Size = UDim2.new(1, -d, 1, 0)
	e.Parent = am
	return e
end

return function(am, b, c, d)
	const e = Instance.new"Frame"
e.BackgroundColor3 = Color3.new(1,1,1)
	const f = Instance.new"UIGradient"
f.Rotation = 80
	f.Color = ColorSequence.new(Color3.fromHex"101B38", Color3.fromHex"080D1C")
	f.Transparency = NumberSequence.new(0.06, 0.02)
	f.Parent = e
	e.BorderSizePixel = 0
	ag.AddCorner(e, 9)
	ag.AddBorder(e, Color3.fromHex"23345B")
	e.Parent = am

const g = Instance.new"Frame"
g.Name = "Viewport"
	g.ClipsDescendants = true
	g.BackgroundTransparency = 1
	g.Parent = e

const h = Instance.new"Frame"
h.Name = "Content"
	h.Size = UDim2.fromScale(1, 1)
	h.BackgroundTransparency = 1
	h.Parent = g

const i = Instance.new"ScrollingFrame"
i.Name = "Sidebar"
	i.AutomaticCanvasSize = Enum.AutomaticSize.Y
	i.BackgroundTransparency = 1
	i.BorderSizePixel = 0
	i.CanvasSize = UDim2.new()
	i.ScrollBarThickness = 0
	i.ScrollingDirection = Enum.ScrollingDirection.Y
	i.Position = UDim2.fromOffset(8, aj + 32)
	ag.AddPadding(i, { Bottom = 8 })
	ag.AddListLayout(i, 2)
	i.Parent = am

const j = ai(am, "", UDim2.fromOffset(8, aj))
	j.Name = "Search"
	j.BackgroundTransparency = 0
	j.ClipsDescendants = true
	const k = Instance.new"Frame"
k.BackgroundTransparency = 1
	k.Size = UDim2.fromOffset(9, 9)
	k.Position = UDim2.fromOffset(11, 7)
	ag.AddCorner(k, 6)
	ag.AddBorder(k, ag.Muted)
	k.Parent = j
	const l = Instance.new"Frame"
l.BorderSizePixel = 0
	l.BackgroundColor3 = ag.Muted
	l.Size = UDim2.fromOffset(6, 1)
	l.Position = UDim2.fromOffset(7, 9)
	l.Rotation = 45
	l.Parent = k
	const m = al(j, "Поиск", 12, 29)
	ab.Bind(m, "Search")
	m.Font = Enum.Font.GothamMedium
	m.TextColor3 = ag.Muted
	const n = al(j, "Ctrl K", 10, 0)
	n.TextXAlignment = Enum.TextXAlignment.Center
	n.TextColor3 = ag.Muted
	n.BackgroundColor3 = ag.ObjectLightColor
	n.BackgroundTransparency = 0
	n.Position = UDim2.new(1, -47, 0, 5)
	n.Size = UDim2.fromOffset(40, 16)
	ag.AddCorner(n, 4)

local o = false
	local p = true
	local q
local r
local s
const t = ah(am, c, b, Vector2.new(800, 498), Vector2.new(440, 280), {
		HeaderHeight = aj,
		CompactWidth = 212,
		OnSizeChanged = function(t)
			r(t)
		end,
		OnCollapsed = function(t)
			o = t
			if not t then
				p = true
				ad.Reveal(h)
			end
			s()
		end,
	})
	am.Position = ag.CenteredPosition(b.AbsoluteSize, t.GetExpandedSize())
	const u = t.Bar
	u.BackgroundTransparency = 1
	u.Size = UDim2.new(1, 0, 0, aj)
	u.ImageButton.Size = UDim2.fromOffset(14, 14)
	u.ImageButton.Position = UDim2.new(1, -32, 0, 19)
	u.ImageButton.ImageTransparency = 0.4
	const v = ae(u, 32)
	v.Position = UDim2.fromOffset(9, 9)
	v.MouseEnter:Connect(function()
		if ad.Enabled() then
			ad.Play(v, ad.Enter, { Rotation = -10})
		end
	end)
	v.MouseLeave:Connect(function()
		ad.Play(v, ad.Enter, { Rotation = 0 })
	end)
	const w = u.TextLabel
	w.Size = UDim2.fromOffset(ak - 50, aj)
	w.TextSize = 15
	w.Position = UDim2.fromOffset(47, 0)
	w.TextTruncate = Enum.TextTruncate.AtEnd
	const x = al(u, "", 15, 0)
	x.Size = UDim2.fromOffset(110, aj)
	x.TextTruncate = Enum.TextTruncate.AtEnd

const y = Instance.new"Frame"
y.Name = "Navigation"
	y.BackgroundTransparency = 1
	y.Parent = am
	local z = false
	local A = ""
	const B = ai(u, "", UDim2.new(1, -163, 0, 15))
	B.Size = UDim2.fromOffset(36, 20)
	B.TextSize = 10
	B.TextColor3 = ag.Ice
	B.Activated:Connect(ab.ToggleLanguage)

const C = ac(u)

const D = ai(u, "", UDim2.new(1, -121, 0, 15))
	D.Name = "Cursor"
	D.Size = UDim2.fromOffset(78, 20)
	D.TextSize = 10
	D.Visible = af.UserInputService.MouseEnabled
	s = function()
		const E = am.Visible and b.Enabled and not o
		D.Modal = E and p and af.UserInputService.MouseEnabled
		D.Text = ab.Text(if p then "Cursor F8" else "Camera F8")
		C.Visible = o
		v.Visible = not o
		u.ImageButton.Visible = not o
		x.Visible = not o
		B.Visible = not o
		w.Visible = not q and not o
		e.Visible = not o
		D.TextColor3 = if p then ag.Ice else ag.Muted
		D.Visible = af.UserInputService.MouseEnabled and not o
		y.Visible = z and not o
		g.Visible = not o
		i.Visible = not o
		j.Visible = not o
	end
	const function E()
		if am.Visible and not o and D.Visible then
			p = not p
			s()
		end
	end
	ab.Watch(u, function()
		B.Text = if ab.English() then "RU" else "EN"
		x.Text = ab.Text(A)
		s()
	end)
	D.Activated:Connect(E)
	am:GetPropertyChangedSignal"Visible":Connect(function()
		if am.Visible then
			p = true
			if not o then
				ad.Reveal(h)
			end
		end
		s()
	end)
	b:GetPropertyChangedSignal"Enabled":Connect(s)
	s()

const function F(G)
		const H = if q then 50 else ak
		x.Size = UDim2.fromOffset(math.clamp(G.X - H - 182, 0, 110), aj)
		const I = z and G.X - H < 620
		const J = if I then 29 else 0
		y.Position = if I then UDim2.fromOffset(H + 12, aj) else UDim2.fromOffset(H + 125, 13)
		y.Size = UDim2.new(1, -H - (if I then 26 else 295), 0, 24)
		y.Visible = z and not o
		g.Position = UDim2.fromOffset(8, aj - 6 + J)
		g.Size = UDim2.new(1, -16, 1, -aj + 2 - J)
	end

r = function(G)
		const H = G.X < 540
		if q ~= H then
			q = H
			const I = if H then 50 else ak
			e.Position = UDim2.fromOffset(I, 6)
			e.Size = UDim2.new(1, -I - 6, 1, -12)
			i.Size = UDim2.new(0, I - 16, 1, -aj - 38)
			j.Size = UDim2.fromOffset(I - 16, 26)
			w.Visible = not H and not o
			m.Visible = not H
			n.Visible = not H
			x.Position = UDim2.fromOffset(I + 14, 2)
			for J, K in i:GetChildren() do
				if K:IsA"TextLabel"then
					K.Visible = not H
				end
			end
		end
		F(G)
		d(G)
	end
	r(t.GetExpandedSize())
	b:GetPropertyChangedSignal"AbsoluteSize":Connect(function()
		const G = t.GetExpandedSize()
		t.SetSize(G.X, G.Y)
		const H = t.GetExpandedSize()
		const I = if o then Vector2.new(math.min(212, H.X), aj) else H
		const J = b.AbsoluteSize
		am.Position = UDim2.fromOffset(
			math.clamp(am.Position.X.Offset, 0, math.max(0, J.X - I.X)),
			math.clamp(am.Position.Y.Offset, 0, math.max(0, J.Y - I.Y))
		)
	end)

return {
		Tabs = i,
		Content = h,
		Navigation = y,
		Search = j,
		Cursor = D,
		SetSection = function(G, H)
			if A ~= G then
				A = G
				x.Text = ab.Text(G)
				if ad.Enabled() then
					x.TextTransparency = 0.6
					ad.Play(x, ag.Tween16, { TextTransparency = 0 })
					ad.Reveal(h)
				end
				ad.Play(j, ag.Tween16, {
					BackgroundColor3 = if G == "Search" then ag.ObjectLightColor else ag.ObjectColor,
				})
			end
			z = H
			F(t.GetExpandedSize())
		end,
		SetTitle = function(G)
			w.Text = if G and G:match"%S"then G else c
		end,
		ToggleCursor = E,
		ToggleMini = function()
			am.Visible = true
			t.SetCollapsed(not o)
		end,
		Open = function()
			am.Visible = true
			t.SetCollapsed(false)
			p = true
			s()
		end,
	}
end
end a.bm=function()local ab=a.cache.bm if not ab then ab={c=aa()}a.cache.bm=ab end return ab.c end end do local function aa()

return function(ab)
	const ac = ab < 273
	const ad = ab >= 522
	const ae = if ad then math.floor((ab - 10) * 0.52) else ab
	const af = if ad then ae + 10 else 0
	const ag = not ad and ab < 368
	const ah = ab - (if ad then 458 elseif ag then 189 else 284)
	const ai = math.max(0, math.min(if ag then 56 else 96, math.floor(ah / 1.5)))
	const aj = math.max(0, math.floor((ab - 108) / 2))
	return {
		Wide = ad,
		Left = ae,
		Right = af,
		Height = if ad then 100 else 154,
		Span = if ac then math.max(4, math.floor((ab - 20) / 2)) else 131,
		Inset = if ac then 10 else 16,
		Font = if ac then 19 else 24,
		StartX = if ac then 6 else 16,
		StartWidth = if ac then aj else 70,
		TravelX = if ac then 10 + aj else 92,
		ResetX = if ac then 102 + aj else 186,
		ResetWidth = if ac then aj else 72,
		BeeWidth = math.floor(ai * 1.5),
		BeeHeight = ai,
		BeeY = if ag then 122 else 50,
		ChartTitle = math.clamp(ab - af - 106, 0, 128),
	}
end
end a.bn=function()local ab=a.cache.bn if not ab then ab={c=aa()}a.cache.bn=ab end return ab.c end end do local function aa()
const ab = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }

const function ac(ad)
ad = math.round(ad)

if ad == 0 then
		return "0"
	end

local ae = math.abs(ad)
	if ae < 1000 then
		return tostring(ad)
	end

local af = 0
	while ae >= 1000 do
		af += 1
		ae /= 1000
	end

const ag = if ad < 0 then "-" else ""
	const ah = math.floor(ae * 100) / 100
	return `{ag}{ah}{ab[af] or "?"}`
end

const function ad(ae)
return string.format(
		"%02i:%02i:%02i",
		math.floor(ae / 3600),
		math.floor(ae / 60) % 60,
		math.floor(ae) % 60
	)
end

return {
	FormatNum = ac,
	FormatTime = ad,
}
end a.bo=function()local ab=a.cache.bo if not ab then ab={c=aa()}a.cache.bo=ab end return ab.c end end do local function aa()

return function(ab)
	const ac = Instance.new"Frame"
ac.Name = "DigitalGrid"
	ac.Size = UDim2.fromOffset(180, 100)
	ac.Position = UDim2.new(1, -180, 0, 0)
	ac.BackgroundTransparency = 1
	ac.Parent = ab
	const function ad(ae, af, ag, ah, ai, aj)
		const ak = Instance.new"Frame"
ak.BackgroundColor3 = Color3.fromHex(ai)
		ak.BackgroundTransparency = 1 - aj
		ak.BorderSizePixel = 0
		ak.Size = UDim2.fromOffset(ag, ah)
		ak.Position = UDim2.fromOffset(ae, af)
		ak.Parent = ac
	end
	for ae = 1, 11 do
		ad(ae * 16, 0, 1, 100, "99DEFF", 0.012 * ae)
		for af = 1, 6 do
			ad(ae * 16 - 16, af * 16, 16, 1, "99DEFF", 0.012 * ae)
		end
	end
	for ae, af in {{4,2},{6,5},{8,1},{10,4},{3,4},{10,1}} do
		ad(16 * af[1] - 2, 16 * af[2] - 2, 5, 5, if af[1] == 6 then "FF66F7" else "A1EEFF", 0.65)
	end
	return ac
end
end a.bp=function()local ab=a.cache.bp if not ab then ab={c=aa()}a.cache.bp=ab end return ab.c end end do local function aa()

const ab = a.Y()
return function(ac)
	const ad = Instance.new"Frame"
ad.Name = "DigitalStatus"
	ad.BorderSizePixel = 0
	ad.Size = UDim2.fromOffset(15, 15)
	ad.Position = UDim2.fromOffset(11, 4)
	ab.AddCorner(ad, 8)
	const ae = ab.AddBorder(ad, ab.Text)
	ae.Thickness = 1.4
	const af = Color3.fromHex"090C19"
const ag, ah = {}, {}
	const function ai(aj, ak, al, am)
		const b = Instance.new"Frame"
b.BorderSizePixel = 0
		b.Size = UDim2.fromOffset(al, am)
		b.Position = UDim2.fromOffset(aj, ak)
		ab.AddCorner(b, 1)
		b.Parent = ad
		return b
	end
	for aj, ak in {4,9} do table.insert(ag, ai(ak, 4, 2, 2)) end
	for aj, ak in {3,4,5,9,10} do
		table.insert(ah, ai(ak, 0, if aj == 3 then 5 else 2, 1.5))
	end
	ad.Parent = ac
	local aj = ""
	return function(ak, al)
		const am = if al then "Full" elseif ak then "Running" else "Idle"
		if am == aj then return end
		aj = am
		const b = if al then Color3.fromHex"FF4756"elseif ak then ab.Pink else af
		ad.BackgroundColor3 = if am == "Idle" then ab.Text else af
		ae.Color = b
		for c, d in ag do d.BackgroundColor3 = b end
		for c, d in ah do
			d.BackgroundColor3 = b
			const e = math.abs(c - 3)
			d.Position = UDim2.fromOffset(d.Position.X.Offset, if al then 8 + e else 11 - e)
		end
	end
end
end a.bq=function()local ab=a.cache.bq if not ab then ab={c=aa()}a.cache.bq=ab end return ab.c end end do local function aa()

const ab = {}
const function ac(ad, ae, af, ag, ah,
	ai, aj, ak, al, am)
	table.insert(ab, {
		name = ad, color = ae, x = af, y = ag, z = ah,
		w = ai, h = aj, d = ak, shape = al or "Block", alpha = am or 0,
	})
end

ac("Chassis", "FFFCEB", 0, 0, 0.285, 3, 3, 2.14)
ac("Collar", "A6A399", 0, 0, -0.99, 2.98, 2.98, 0.41)
ac("Trim", "F012ED", 0, 0, -1.32, 2.92, 3.02, 0.25)
ac("Back", "0C0816", 0, 0, -2.02, 2.96, 2.96, 1.15)
for ad, ae in {-1, 1} do
	ac("Wing", "6E9AB8", 3.2 * ae, 0.4, -0.4, 3.4, 0.18, 2.1, nil, 0.23)
end
ac("Socket", "838676", 0, 1.58, 0, 0.17, 0.72, 0.72, "Cylinder")
ac("Stem", "929788", 0, 1.84, 0, 0.47, 0.17, 0.17, "Cylinder")
ac("Antenna", "FF15F6", 0, 2.26, 0, 0.72, 0.72, 0.72, "Ball")
ac("Screen", "1611D0", 0, 0, 1.37, 2.32, 2.32, 0.045)

const ad = {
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
for ae, af in ad do
	for ag = 1, #af do
		if af:sub(ag, ag) == "#" then
			ac("Pixel", "DCFAFF", (ag - 6.5) * 0.155, (6 - ae) * 0.147, 1.401, 0.131, 0.125, 0.025)
		end
	end
end

return {
	Parts = ab,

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
end a.br=function()local ab=a.cache.br if not ab then ab={c=aa()}a.cache.br=ab end return ab.c end end do local function aa()
const ab = a.br()
const ac = a.ag()

return function(ad, ae)
	const af = Instance.new"ViewportFrame"
af.Name = "DigitalBee"
	af.BackgroundTransparency = 1
	af.Size = UDim2.fromOffset(math.floor(ae * 1.5), ae)
	af.Ambient = Color3.fromRGB(158, 158, 166)
	af.LightColor = Color3.fromRGB(255, 254, 245)
	af.LightDirection = Vector3.new(-0.15, -0.65, -1).Unit

const ag = Instance.new"Camera"
ag.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	ag.FieldOfView = ab.FieldOfView
	const ah = Vector3.new(table.unpack(ab.Center))
	const ai = CFrame.lookAt(ah + Vector3.new(table.unpack(ab.Eye)), ah)

const aj = ai * CFrame.Angles(0, 0, -math.rad(ab.Tilt))
	ag.CFrame = ai
	ag.Parent = af
	af.CurrentCamera = ag
	const ak = {}
	for al, am in ab.Parts do
		const b = Instance.new"Part"
b.Name = am.name
		b.Shape = Enum.PartType[am.shape]
		b.Anchored = true
		b.CanCollide = false
		b.CastShadow = false
		b.Material = Enum.Material.SmoothPlastic
		b.Color = Color3.fromHex(am.color)
		b.Transparency = am.alpha
		b.Size = Vector3.new(am.w, am.h, am.d)
		b.CFrame = CFrame.new(am.x, am.y, am.z)
		if am.shape == "Cylinder" then b.CFrame *= CFrame.Angles(0, 0, math.pi / 2) end
		const c = ab.Hover[am.name]
		if c then
			table.insert(ak, {part = b, idle = b.Color, active = Color3.fromHex(c)})
		end
		b.Parent = af
	end

const function al(am)
		for b, c in ak do
			c.part.Color = if am then c.active else c.idle
		end
		const b = if am and ac.Enabled() then aj else ai
		ac.Play(ag, ac.Enter, {CFrame = b})
	end
	af.MouseEnter:Connect(function() al(true) end)
	af.MouseLeave:Connect(function() al(false) end)
	af.Parent = ad
	return af
end
end a.bs=function()local ab=a.cache.bs if not ab then ab={c=aa()}a.cache.bs=ab end return ab.c end end do local function aa()
const ab = a.B()

const ac = a.h()
const ad = a.f()
const ae = a.a()
.LocalPlayer
const af = a.i()
.Find

const ag = {
	{ "Tunnel Bear", "TunnelBear" },
	{ "Commando Chick", "Commando Chick" },
	{ "King Beetle", "King Beetle Cave" },
	{ "Coconut Crab", "CoconutCrab" },
	{ "Stump Snail", "StumpSnail" },
}

const function ah(ai, aj)	const ak = ai and ai:FindFirstChild(aj)
	const al = ak and ak:FindFirstChild("TimerGui", true)
	const am = al and al:FindFirstChild"TimerLabel"	if not am or not am:IsA"TextLabel"then
		return "—"
	end
	if not am.Visible then
		return ab.Text"Ready"
end
	return am.Text:match"^.-:%s*(.+)$"or "—"
end

const function ai(aj, ak)
	const al = ac.GetUpdateEvent(aj)
	if al then
		al(ak)
	end
end

const function aj()
	const ak = ad.SelectedTab
	if not ak then
		return
	end
	const al = ak.Name
	if al == "Home" then
		const am = ae.CoreStats
		const b = am.Capacity.Value
		ai("home_backpack", if b > 0 then math.clamp(am.Pollen.Value / b, 0, 1) else -1)
		const c = af(ad.Root.Position)
		ai("home_field", c or ab.Text"Outside field")
		ai(
			"home_status",
			if not ac.State.autofarm then ab.Text"Idle"elseif ad.Status == "farm" then ab.Text"Gathering"else ab.Text"Active"
)
	end
	if al == "Home" or al == "Combat" then
		const am = workspace:FindFirstChild"MonsterSpawners"
for b, c in ag do
			const d = ah(am, c[2])
			ai(`home_boss_{b}`, d)
			ai(`boss_timer_{b}`, `{ab.Text(c[1])}: {d}`)
		end
	end
	if al == "Home" or al == "Planters" then
		const am = workspace:FindFirstChild"Planters"
local b = 0
		if am then
			for c, d in am:GetChildren() do
				if not d:IsA"BasePart"then
					continue
				end
				const e = d:FindFirstChild"Gui Attach"
const f = e and e:FindFirstChild"Planter Gui"
const g = f and f:FindFirstChild"Bar"
const h = g and g:FindFirstChild"TextLabel"
if not h or not h:IsA"TextLabel"then
					continue
				end
				const i, j = h.Text:match"^(.-)%s*%(([0-9.]+%%)%)"
if not i or not j then
					continue
				end
				b += 1
				const k = af(d.Position) or ""
				ai(`home_pot_{b}`, i)
				ai(`home_zone_{b}`, k)
				ai(`home_growth_{b}`, j)
				ai(`planter_growth_{b}`, `{i} · {j}`)
				if b == 3 then
					break
				end
			end
		end
		for c = b + 1, 3 do
			ai(`home_pot_{c}`, if am then "" else "—")
			ai(`home_zone_{c}`, "")
			ai(`home_growth_{c}`, "")
			ai(`planter_growth_{c}`, `{ab.Text"Planter"} {c}: —`)
		end
	end
end

return { Bosses = ag, Refresh = aj }
end a.bt=function()local ab=a.cache.bt if not ab then ab={c=aa()}a.cache.bt=ab end return ab.c end end do local function aa()
const ab = a.bn()
const ac = a.B()
const ad = a.bk()
const ae = a.bo().FormatNum
const af = a.bp()
const ag = a.bq()
const ah = a.ag()
const ai = a.bs()
a.b()
const ak = a.h()
const al = a.Y()
const am = a.az()
const b = a.bb()
const c = a.bt()

const d = Color3.fromRGB(250, 250, 250)
const e = Color3.fromHex"C3D4EF"
const f = TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const g = TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
const h = TweenInfo.new(0.38, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

const function i(j, k, l)
	const m = Instance.new"Frame"
m.BorderSizePixel = 0
	m.BackgroundColor3 = k
	al.AddCorner(m, l)
	m.Parent = j
	return m
end

const function j(k, l, m, n)
	const o = Instance.new"UIGradient"
o.Color = ColorSequence.new(Color3.fromHex(l), Color3.fromHex(m))
	o.Rotation = if n then 90 else 18
	o.Parent = k
end

const function k(l, m, n, o)
	const p = i(l, Color3.new(1, 1, 1), 9)
	p.Name = m
	p.ClipsDescendants = true
	const q = al.AddBorder(p, al.Ice)
	q.Transparency = 0.87
	p.MouseEnter:Connect(function()
		ah.Play(q, ah.Enter, { Transparency = 0.46 })
	end)
	p.MouseLeave:Connect(function()
		ah.Play(q, ah.Enter, { Transparency = 0.87 })
	end)
	j(p, n, o)
	return p
end

const function l(m)
	const n = i(m, d, 9)
	n.Name = "Shine"
	n.Interactable = false
	n.Size = UDim2.fromScale(1, 1)
	const o = Instance.new"UIGradient"
o.Rotation = 16
	o.Transparency = NumberSequence.new{
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.36, 1),
		NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(0.64, 1),
		NumberSequenceKeypoint.new(1, 1),
	}
o.Offset = Vector2.new(1, 0)
	o.Parent = n
	return o
end

const function m(n, o, p, q, r, s, t)
	const u = Instance.new"TextLabel"
u.BackgroundTransparency = 1
	u.TextXAlignment = Enum.TextXAlignment.Left
	u.TextTruncate = Enum.TextTruncate.AtEnd
	u.Font = if t then Enum.Font.GothamBold else Enum.Font.GothamMedium
	u.TextColor3 = if t then d else e
	u.TextSize = s
	if o == "—" or o == "" then
		u.Text = o
	else
		ac.Bind(u, o)
	end
	u.Position = UDim2.fromOffset(p, q)
	u.Size = UDim2.fromOffset(r, s + 5)
	u.Parent = n
	return u
end

const function n(o, p, q, r)
	const s = Instance.new"ImageLabel"
s.BackgroundTransparency = 1
	s.Position = UDim2.fromOffset(p, q)
	s.Size = UDim2.fromOffset(r, r)
	s.Parent = o
	return s
end

const function o(p, q)
	ak.BindUpdate(p, q, function(r)
		p.Text = tostring(r)
	end)
	return p
end

const function p(q, r, s, t, u, v)
	const w = Instance.new"TextButton"
w.BackgroundColor3 = d
	w.BorderSizePixel = 0
	w.Font = Enum.Font.GothamBold
	w.TextColor3 = Color3.fromHex"101938"
w.TextSize = 11
	w.Text = r
	w.Position = UDim2.fromOffset(s, t)
	w.Size = UDim2.fromOffset(u, 24)
	al.AddCorner(w, 6)
	j(w, "FFFFFF", "D6E8FF")
	ah.Button(w)
	w.Activated:Connect(v)
	w.Parent = q
	return w
end

return function(q, r, s)
	const t = q.Left
	const u = i(t.Frame, d, 0)
	u.Name = "Overview"
	u.BackgroundTransparency = 1
	const function v(w, x, y)
		table.insert(r, {
			Title = w,
			Path = "Home",
			Kind = y,
			IsAvailable = function()
				return true
			end,
			NavigateTo = function()
				q.Select()
				task.defer(function()
					const z = x.AbsolutePosition.Y - t.AbsolutePosition.Y + t.CanvasPosition.Y
					t.CanvasPosition = Vector2.new(0, math.max(0, z - 8))
					b(x)
				end)
			end,
		})
	end

const w = k(u, "Session", "101D40", "2638CA")
	const x = af(w)
	const y = l(w)
	const z = ai(w, 96)
	z.AnchorPoint = Vector2.new(0.5, 0.5)
	const A = Instance.new"UIScale"
A.Parent = z
	const B = {}
	const C = {}
	for D, E in { { "Session Honey", "session_honey" }, { "Honey per Hour", "honey_per_hour" } } do
		const F = 16 + (D - 1) * 131
		const G = m(w, E[1], F, 9, 126, 11)
		const H = o(m(w, "—", F, 25, 128, 24, true), E[2])
		if D == 2 then H.TextColor3 = al.Ice end
		B[D] = {G,H}
		v(E[1], w, "Section")
	end
	for D, E in { { "Uptime", "uptime" }, { "Server Uptime", "server_uptime" }, { "Last hour", "honey_last_hour" } } do
		const F = i(w, d, 0)
		F.Size = UDim2.fromOffset(166, 18)
		F.BackgroundTransparency = 1
		m(F, E[1], 0, 0, 88, 10)
		const G = o(m(F, "—", 88, 0, 74, 11, true), E[2])
		G.TextXAlignment = Enum.TextXAlignment.Right
		C[D] = F
	end
	const D = p(w, "Stop farm", 16, 65, 70, function()
		ak.Set("autofarm", not ak.State.autofarm)
	end)
	const function E(F)
		D.Text = ac.Text(if F == true then "Stop" else "Start")
		D.Interactable = true
		D.BackgroundColor3 = if F == true then d else al.Ice
	end
	ac.Watch(D, function() E(ak.State.autofarm) end)
	D.Destroying:Once(ak.Subscribe("autofarm", E))
	const F = p(w, "Tween", 92, 65, 88, function()
		ak.Set("route_tween", not ak.State.route_tween)
	end)
	const function G(H)
		F.BackgroundColor3 = if H == true then al.Ice else Color3.fromHex"273B86"
F.TextColor3 = if H == true then al.BackgroundColor else d
		F.Text = "Tween · " .. ac.Text(if H == true then "On" else "Off")
	end
	ac.Watch(F, function() G(ak.State.route_tween) end)
	F.Destroying:Once(ak.Subscribe("route_tween", G))
	v("Tween", F, "Button")
	const H = p(w, "Reset", 186, 65, 72, function()
		ak.RunAction"reset_stats"
end)
	ac.Bind(H, "Reset")
	H.BackgroundColor3 = Color3.fromHex"293A69"
H.TextColor3 = d
	v("Start / Stop", D, "Button")
	v("Reset stats", H, "Button")
	v("Uptime", w, "Section")
	v("Server Uptime", w, "Section")
	v("Honey Last Hour", w, "Section")

const I = k(u, "Now", "192C52", "121C36")
	m(I, "Now", 32, 4, 90, 11, true)
	const J = ag(I)
	local K = false
	const function L()
		J(ak.State.autofarm, K)
	end
	L()
	I.Destroying:Once(ak.Subscribe("autofarm", L))
	const M = n(I, 10, 23, 24)
	const N = m(I, "—", 40, 19, 132, 11, true)
	N.Size = UDim2.new(1, -154, 0, 16)
	ak.BindUpdate(N, "home_field", function(O)
		N.Text = tostring(O)
		M.Image = am.Fields[N.Text] or am.Fields.None
	end)
	const O = o(m(I, "—", 40, 35, 108, 10), "home_status")
	O.Size = UDim2.new(1, -154, 0, 15)
	const P = m(I, "—", 0, 19, 98, 10)
	P.Position = UDim2.new(1, -110, 0, 19)
	P.TextXAlignment = Enum.TextXAlignment.Right
	const Q = i(I, Color3.fromHex"101938", 3)
	Q.Size = UDim2.fromOffset(94, 5)
	Q.Position = UDim2.new(1, -106, 0, 39)
	const R = i(Q, al.Ice, 3)
	R.Size = UDim2.fromScale(0, 1)
	local S = 0
	ak.BindUpdate(Q, "home_backpack", function(T)
		if type(T) ~= "number" then
			return
		end
		P.Text = ac.Text"Backpack".. (if T < 0 then "   —" else `   {math.round(100 * T)}%`)
		K = T >= 1
		L()
		R.BackgroundColor3 = if K then Color3.fromHex"FF4756"else al.Ice
		const U = math.clamp(T, 0, 1)
		if S ~= U then
			S = U
			ah.Play(R, h, { Size = UDim2.fromScale(U, 1) })
		end
	end)
	v("Backpack", I, "Section")
	v("Current field", I, "Section")

const T = k(u, "Bosses", "101933", "19274A")
	m(T, "Boss Timers", 12, 5, 160, 12, true)
	for U, V in c.Bosses do
		const W = 24 + 18 * (U - 1)
		const X = i(T, al.Ice, 1)
		X.Position = UDim2.fromOffset(13, W + 5)
		X.Size = UDim2.fromOffset(5, 5)
		const Y = m(T, V[1], 26, W, 139, 11)
		Y.Size = UDim2.new(1, -123, 0, 16)
		const Z = o(m(T, "—", 0, W, 80, 11, true), `home_boss_{U}`)
		Z.Position = UDim2.new(1, -92, 0, W)
		Z.TextXAlignment = Enum.TextXAlignment.Right
	end
	v("Boss Timers", T, "Section")

const U = k(u, "Planters", "18284A", "101A34")
	m(U, "Planters", 12, 4, 140, 12, true)
	for V = 1, 3 do
		const W = 23 + (V - 1) * 18
		const X = n(U, 11, W, 15)
		const Y = m(U, "—", 30, W, 112, 10)
		const Z = o(m(U, "", 0, W, 97, 10), `home_zone_{V}`)
		Z.Position = UDim2.new(0.5, 0, 0, W)
		Z.Size = UDim2.new(0.5, -59, 0, 15)
		const _ = o(m(U, "", 0, W, 49, 10, true), `home_growth_{V}`)
		_.Position = UDim2.new(1, -60, 0, W)
		_.TextXAlignment = Enum.TextXAlignment.Right
		ak.BindUpdate(Y, `home_pot_{V}`, function(an)
			Y.Text = if an == "" then ac.Text"Empty slot"else tostring(an)
			X.Image = am.Planters[tostring(an)] or ""
		end)
		Y.Size = UDim2.new(0.5, -33, 0, 15)
	end
	v("Planter growth", U, "Section")

const an = k(u, "HoneyHistory", "172950", "0D1630")
	const V = m(an, "Honey · 60 min", 12, 8, 128, 12, true)
	const W = m(an, "—", 0, 9, 77, 10)
	W.Position = UDim2.new(1, -89, 0, 9)
	W.TextXAlignment = Enum.TextXAlignment.Right
	const X = i(an, d, 0)
	X.BackgroundTransparency = 1
	X.Position = UDim2.fromOffset(12, 33)
	X.Size = UDim2.new(1, -24, 0, 65)
	for Y = 0, 2 do
		const Z = i(X, d, 0)
		Z.Size = UDim2.new(1, 0, 0, 1)
		Z.Position = UDim2.fromScale(0, Y / 2)
		Z.BackgroundTransparency = 0.9
	end
	const Y= {}
	for Z = 1, 30 do
		const _ = i(X, d, 2)
		_.AnchorPoint = Vector2.new(0, 1)
		_.Position = UDim2.fromScale((Z - 1) / 30, 1)
		_.Size = UDim2.new(3.333333333333333E-2, -2, 0, 1)
		_.BackgroundTransparency = if Z == 30 then 0 else 0.26
		j(_, if Z == 30 then "FF94F3" else "96EDFF", if Z == 30 then "EE39CC" else "375AFF", true)
		Y[Z] = _
	end
	m(an, "2 min per bar", 12, 104, 127, 10)
	const Z = m(an, "Now", 0, 104, 70, 10)
	Z.Position = UDim2.new(1, -82, 0, 104)
	Z.TextXAlignment = Enum.TextXAlignment.Right
	ad.Bind(an, function(_)
		const ao = math.max(table.unpack(_))
		W.Text = "↑ " .. ae(ao)
		for ap, aq in _ do
			const ar = math.max(1, math.round(65 * aq / math.max(1, ao)))
			if Y[ap].Size.Y.Offset ~= ar then
				ah.Play(Y[ap], h, {Size = UDim2.new(3.333333333333333E-2, -2, 0, ar)})
			end
		end
	end)
	v("Honey · 60 min", an, "Section")

const ao = k(u, "Favorites", "111B37", "192549")
	m(ao, "Favorites", 12, 6, 115, 12, true)
	const ap = m(ao, "☆  Ctrl K", 0, 6, 70, 11)
	ap.TextColor3 = al.Ice
	ap.Position = UDim2.new(1, -84, 0, 6)
	ap.TextXAlignment = Enum.TextXAlignment.Right
	const aq= {}
	const function ar(_)
		const as = ac.Pins[_]
		if as then
			for at, au in r do
				if au.ID == as then return au end
			end
		end
		return nil
	end
	const function as()
		for at, au in aq do
			const _ = ar(at)
			au.Text = if _ then "★   " .. ac.Text(_.Title) else "+   " .. ac.Text"Pin from search"
au.TextColor3 = if _ then d else al.Muted
		end
	end
	for at = 1, 3 do
		const au = p(ao, "", 10, 26 + 25 * (at-1), 100, function()
			const au = ar(at)
			if au and au.IsAvailable() then
				au.NavigateTo()
			else
				s()
			end
		end)
		au.BackgroundColor3 = Color3.fromHex"223562"
au.Size = UDim2.new(1, -20, 0, 22)
		au.TextXAlignment = Enum.TextXAlignment.Left
		au.TextTruncate = Enum.TextTruncate.AtEnd
		al.AddPadding(au, {Left = 8, Right = 6})
		aq[at] = au
	end
	ac.Watch(ao, as, true)
	task.defer(as)
	v("Favorites", ao, "Section")
	const at = p(u, "", 0, 0, 100, function() ak.RunAction"dashboard_copy"end)
	ac.Bind(at, "Dashboard link")
	const au = p(u, "Discord ↗", 0, 0, 100, function() ak.RunAction"discord_copy"end)
	for _, av in {at, au} do
		av.TextColor3 = d
		av.BackgroundColor3 = Color3.fromHex"1D3056"
end
	v("Dashboard · Copy link", at, "Button")
	v("Copy Discord", au, "Button")

const function av()
		const _ = u.AbsoluteSize.X
		const aw = ab(_)
		for ax, ay in B do
			const az = aw.Inset + aw.Span * (ax-1)
			ay[1].Position = UDim2.fromOffset(az, 9)
			ay[1].Size = UDim2.fromOffset(aw.Span-3, 16)
			ay[2].Position = UDim2.fromOffset(az, 25)
			ay[2].TextSize = aw.Font
			ay[2].Size = UDim2.fromOffset(aw.Span-3, 29)
		end
		D.Position = UDim2.fromOffset(aw.StartX, 65)
		D.Size = UDim2.fromOffset(aw.StartWidth, 24)
		F.Position = UDim2.fromOffset(aw.TravelX, 65)
		H.Position = UDim2.fromOffset(aw.ResetX, 65)
		H.Size = UDim2.fromOffset(aw.ResetWidth, 24)
		V.Size = UDim2.fromOffset(aw.ChartTitle, 17)
		const ax, ay = aw.Wide, aw.Height
		const az = ay + 10
		const aA, aB = aw.Left, aw.Right
		const aC = if ax then az else az + 290
		u.Size = UDim2.new(1, 0, 0, aC + 280)
		w.Size = UDim2.new(1, 0, 0, ay)
		z.Size = UDim2.fromOffset(aw.BeeWidth, aw.BeeHeight)
		z.Position = UDim2.new(1, -4- aw.BeeWidth / 2, 0, aw.BeeY)
		x.Visible = aw.BeeHeight >= 56 and aw.BeeY == 50
		for aD, aE in C do
			aE.Position = if ax
				then UDim2.fromOffset(282, 18 + 22 * (aD - 1))
				else UDim2.fromOffset(16, 95 + 18 * (aD - 1))
		end
		I.Position = UDim2.fromOffset(0, az)
		I.Size = UDim2.fromOffset(aA, 56)
		T.Position = UDim2.fromOffset(0, az + 66)
		T.Size = UDim2.fromOffset(aA, 122)
		U.Position = UDim2.fromOffset(0, az + 198)
		U.Size = UDim2.fromOffset(aA, 82)
		an.Position = UDim2.fromOffset(aB, aC)
		an.Size = UDim2.new(1, -aB, 0, 126)
		ao.Position = UDim2.fromOffset(aB, aC + 136)
		ao.Size = UDim2.new(1, -aB, 0, 110)
		const aD = math.floor((_ - aB - 8) / 2)
		at.Position = UDim2.fromOffset(aB, aC + 256)
		au.Position = UDim2.fromOffset(aB + aD + 8, aC + 256)
		at.Size = UDim2.fromOffset(aD, 24)
		au.Size = at.Size
	end
	const function aw()
		if not t.Visible or not ah.Enabled() then
			return
		end

y.Offset = Vector2.new(-1, 0)
		ah.Play(y, f, { Offset = Vector2.new(1, 0) })
		A.Scale = 0.82
		ah.Play(A, g, { Scale = 1 })
	end

u:GetPropertyChangedSignal"AbsoluteSize":Connect(av)
	t:GetPropertyChangedSignal"Visible":Connect(aw)
	av()
	aw()
end
end a.bu=function()local ab=a.cache.bu if not ab then ab={c=aa()}a.cache.bu=ab end return ab.c end end do local function aa()
local ab

return function(ac, ad)
	if not ab then
		const ae = Instance.new"Frame"
ab = ae

ae.BackgroundTransparency = 1
		ae.Size = UDim2.new(1, 0, 0, 20)
	end

const ae = ab:Clone()
	if ad then
		ae.Size = UDim2.new(1, 0, 0, ad)
	end

ae.Parent = ac
	return ae
end
end a.bv=function()local ab=a.cache.bv if not ab then ab={c=aa()}a.cache.bv=ab end return ab.c end end do local function aa()
const ab = a.B()
const ac = a.ag()
a.b()
const ae = a.h()

const af = a.ao()
const ag = a.Y()
const ah = ag.AddCorner
local ai

const function aj()
	if not ai then
		const ak = Instance.new"Frame"
ai = ak

ak.BackgroundColor3 = ag.ObjectColor
		ak.BorderSizePixel = 0
		ak.Size = UDim2.new(1, -11, 0, 20)
		ah(ak, 4)

const al = Instance.new"TextBox"
al.BackgroundTransparency = 1
		al.ClearTextOnFocus = false
		al.Font = Enum.Font.GothamBold
		al.MultiLine = false
		al.PlaceholderColor3 = ag.Text
		al.TextColor3 = ag.Text
		al.TextSize = 12
		al.TextXAlignment = Enum.TextXAlignment.Left
		al.TextTruncate = Enum.TextTruncate.AtEnd
		al.Text = ""
		al.Position = UDim2.fromOffset(10, 0)
		al.Size = UDim2.new(1, -10, 1, 0)
		al.Parent = ak
	end

return (ai

):Clone()
end

return function(
	ak,
	al,
	am,
	an,
	ao,
	ap
)
	const aq = aj()
	const ar = aq.TextBox
	ac.Focus(ar, aq)

const as = if ap then ap.Width else nil
	const at = if ap then ap.Number else nil
	const au = if ap then ap.Clear else nil

if as then
		aq.Size = UDim2.fromOffset(as, 20)
	end

local av = if an == nil then "" else tostring(an)

const function aw(ax)
		ar.TextTruncate = if ax then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd
		const ay = ab.Text(al)
		ar.Text = if ax then av elseif av == "" then ay else `{ay}: {av}`
	end

ab.Watch(aq, function() if not ar:IsFocused() then aw(false) end end)
	ar.Focused:Connect(function() aw(true) end)

ar.FocusLost:Connect(function()
		const ax = if at then tonumber(ar.Text) else ar.Text
		if ax then
			av = tostring(ax)
			if ao then
				ao(am, ax)
			end
		end

if au then av = "" end
		aw(false)
	end)

ae.BindUpdate(aq, am, function(ax)
		if au then
			return
		end

if ax == nil then
			av = ""
		elseif at then
			const ay = tonumber(ax)
			av = if ay then tostring(ay) else ""
		else
			av = tostring(ax)
		end

aw(ar:IsFocused())
	end)

local ax = aq
	if ap and ap.Indent then
		ax = Instance.new"Frame"
ax.BackgroundTransparency = 1
		ax.Size = if as then UDim2.fromOffset(as + 22, 20) else aq.Size

const ay = Instance.new"ImageLabel"
ay.BackgroundTransparency = 1
		ay.Image = ag.IndentIcon
		ay.Position = UDim2.fromOffset(5, 4)
		ay.Size = UDim2.fromOffset(12, 12)
		ay.Parent = ax

aq.Position = UDim2.fromOffset(22, 0)
		aq.Size = UDim2.new(1, -22, 1, 0)
		aq.Parent = ax
	end

af.Bind(ax, ap and ap.ShowIf)
	ax.Parent = ak
	return ax
end
end a.bw=function()local ab=a.cache.bw if not ab then ab={c=aa()}a.cache.bw=ab end return ab.c end end do local function aa()
const ab = a.B()
a.b()
const ad = a.h()

const ae = a.a()
.TextService
const af = a.ag()

const ag = a.an()
const ah = a.ao()
const ai = a.Y()
const aj = ai.AddCorner

local ak
return function(al, am, an, ao)
	if not ak then
		const ap = Instance.new"TextButton"
ak = ap

ap.AutoButtonColor = false
		ap.BorderSizePixel = 0
		ap.ClipsDescendants = true
		ap.Font = Enum.Font.GothamBold
		ap.TextColor3 = Color3.new(1, 1, 1)
		ap.TextSize = 12
		ap.Size = UDim2.fromOffset(91, 20)
		aj(ap, 4)
	end

const ap = ak:Clone()
	ap.BackgroundColor3 = ai.ObjectLightColor
	af.Button(ap)
	ap.TextTruncate = Enum.TextTruncate.AtEnd
	ab.Bind(ap, am)

const aq = if ao then ao.Confirm else nil
	const ar = if aq then ag(am, aq) else nil

ab.Watch(ap, function()
		const as = ae:GetTextSize(ab.Text(am), 12, Enum.Font.GothamBold, Vector2.new(300, 0)).X
		ap.Size = if al:IsA"GuiObject"and al.AbsoluteSize.X > 0 and as + 30 > al.AbsoluteSize.X
			then UDim2.new(1, -10, 0, 20) else UDim2.fromOffset(as + 20, 20)
	end)

ap.Activated:Connect(function()
		if an and (not ar or ar()) then
			ad.RunAction(an)
		end
	end)

ah.Bind(ap, ao and ao.ShowIf)
	ap.Parent = al
	return ap
end
end a.bx=function()local ab=a.cache.bx if not ab then ab={c=aa()}a.cache.bx=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()

const ad = a.a()
const ae = ad.GuiService

const af = a.aj()
const ag = a.bx()
const ah = a.ak()
const ai = a.ax()
const aj = a.bv()
const ak = a.bw()

const al = a.ao()
const am = a.Y()
const an = am.OriginalColor
local ao

const function ap(aq)
return string.format("%d, %d, %d", math.round(aq.R * 255), math.round(aq.G * 255), math.round(aq.B * 255))
end

const function aq()
	if not ao then
		const ar = Instance.new"Frame"
ao = ar

ar.BackgroundTransparency = 1
		ar.BorderSizePixel = 0
		ar.Size = UDim2.fromOffset(180, 180)

const as = Instance.new"UIDragDetector"
as.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		as.Parent = ar

const at = Instance.new"ImageLabel"
at.BackgroundTransparency = 1
		at.Image = "rbxassetid://102199950536953"
		at.Size = UDim2.fromScale(1, 1)
		at.Parent = ar

const au = Instance.new"ImageLabel"
au.AnchorPoint = Vector2.new(0.5, 0.5)
		au.BackgroundTransparency = 1
		au.Image = "rbxassetid://93079291196574"
		au.Size = UDim2.fromOffset(20, 20)
		au.Parent = at
	end

return (ao

):Clone()
end

return function(
	ar,
	as,
	at,
	au,
	av,
	aw,
	ax
)
	const ay, az = pcall(Color3.fromHex, av)
	const aA = if ay then az else am.MainColor()

const aB = ag(as, at)
	al.Bind(aB, ax and ax.ShowIf)

local aC
local aD

local aE = aA
	local b, c, d = aA:ToHSV()

const e = `colorpicker:{au}:brightness`
	const f = `colorpicker:{au}:hex`
	const g = `colorpicker:{au}:rgb`

aB.Activated:Connect(function()
		if aD then
			aD:Destroy()
			aD = nil

aC = nil
			return
		end

const h = ah(ar.Screen, ar.Main, "Color Picker")
		aD = h.Instance

h.Box.TextBox:Destroy()
		aj(h.Box, 10)

h.Instance.Destroying:Once(function()
			aD = nil
			aC = nil
		end)

const i = ae:GetGuiInset()
		local j
local k

const l = aq()
		const m = l.ImageLabel.ImageLabel
		l.Parent = h.Box

const n = ai(h.Box, "", e, 0, 1, d, function(n, o)
			if aC then
				aC(b, c, o, true)
			end
		end, { Step = 0.01, NoTextBox = true })

const o = ac.GetUpdateEvent(e)
		n.BackgroundColor3 = Color3.new(1, 1, 1)

for p, q in n:GetChildren() do
			if q:IsA"GuiObject"and q.Name ~= "Drag" then
				q.Visible = false
			end
		end

ak(h.Box, "Hex", f, "", function(p, q)
			if aC and type(q) == "string" then
				const r, s = pcall(Color3.fromHex, q)

if r then
					const t, u, v = s:ToHSV()
					aC(t, u, v, true)
				else
					j(`#{aE:ToHex()}`)
				end
			end
		end)

ak(h.Box, "RGB", g, "", function(p, q)
			if aC and type(q) == "string" then
				local r, s, t = q:match"^(%d+),%s*(%d+),%s*(%d+)$"
r, s, t = tonumber(r), tonumber(s), tonumber(t)

if r and s and t and r <= 255 and s <= 255 and t <= 255 then
					const u = Color3.fromRGB(r, s, t)
					const v, w, x = u:ToHSV()
					aC(v, w, x, true)
				else
					k(ap(aE))
				end
			end
		end)

j = ac.GetUpdateEvent(f)
k = ac.GetUpdateEvent(g)

ac.Events[e] = nil
		ac.Events[f] = nil
		ac.Events[g] = nil

const p = Instance.new"ImageLabel"
p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.BackgroundTransparency = 1
		p.Image = "rbxassetid://15702060640"
		p.Size = UDim2.fromOffset(20, 20)
		p.Parent = n

const q = Instance.new"UIGradient"
q.Parent = n

aC = function(r, s, t, u)
			b, c, d = r, s, t
			const v = Color3.fromHSV(r, s, t)
			aE = v

q.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(r, s, 1))
			p.Position = UDim2.fromScale(t, 0.5)

const w = s / 2
			const x = r * 2 * math.pi - math.pi
			m.Position = UDim2.fromScale(0.5 + math.cos(x) * w, 0.5 - math.sin(x) * w)

if o then
				o(t)
			end

const y = `#{v:ToHex()}`
			j(y)
			k(ap(v))

if u and aw then
				aw(au, y)
			end
		end

l.UIDragDetector.DragContinue:Connect(function(r)
			if aC then
				const s = (r - i - l.AbsolutePosition) / l.AbsoluteSize - Vector2.new(0.5, 0.5)
				const t = s * Vector2.new(1, -1)

const u = (math.atan2(t.Y, t.X) + math.pi) / (2 * math.pi)
				const v = math.min(t.Magnitude * 2, 1)
				aC(u, v, d, true)
			end
		end)

aC(b, c, d)
		const r = af(h.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))

r.Activated:Connect(function()
			if aC then
				const s, t, u = an:ToHSV()
				aC(s, t, u, true)
			end
		end)
	end)

ac.GetEvents(au).Update = function(h)
		if type(h) == "string" then
			const i, j = pcall(Color3.fromHex, h)

if i and j:ToHex() ~= aE:ToHex() then
				aE = j
				b, c, d = j:ToHSV()

if aC then
					aC(b, c, d)
				end
			end
		end
	end

return aB
end
end a.by=function()local ab=a.cache.by if not ab then ab={c=aa()}a.cache.by=ab end return ab.c end end do local function aa()
const ab = a.ag()
a.b()
const ad = a.h()
const ae = a.Y()

const af = a.bb()
const ag = a.bu()
const ah = a.bd()
const ai = a.as()
const aj = a.bv()
const ak = a.aE()
const al = a.ap()
const am = a.aA()
const an = a.ax()
const ao = a.bw()
const ap = a.bx()
const aq = a.by()

const function ar(as, at, au)
	ad.Set(as, at, au)
end

const function as(
	at,
	au,
	av,
	aw,
	ax,
	ay,
	az
)
const function aA()
return (av == "Section" or ax.Visible) and not az.IsHidden()
	end

const function aB()
		ay.Select()
		ay.SelectGroup(az)
		az.SetOpen(true)

task.delay(if ab.Enabled() then ae.LayoutTween.Time + 0.03 else 0, function()
			local aC = ax.Parent
			while aC and not aC:IsA"ScrollingFrame"do
				aC = aC.Parent
			end

if not aC or not aC:IsA"ScrollingFrame"or not aC.Visible or not aC.Parent then
				return
			end

const aD = ax.AbsolutePosition.Y - aC.AbsolutePosition.Y + aC.CanvasPosition.Y - 12
			const aE = math.max(0, aC.AbsoluteCanvasSize.Y - aC.AbsoluteWindowSize.Y)
			aC.CanvasPosition = Vector2.new(0, math.clamp(aD, 0, aE))
			af(ax)
		end)
	end

return {
		Title = at,
		Path = au,
		Kind = av,
		ID = aw,
		IsAvailable = aA,
		NavigateTo = aB,
	}
end

const at= {
	Farming = { "autofarm" },
	Combat = {
		"crab",
		"tunnel_bear",
		"king_beetle",
		"mondo",
		"snail",
		"windy",
		"vicious",
		"ant",
		"roboparty",
		"snowbear",
		"aphid",
		"ladybug",
		"beetle",
		"spider",
		"mantis",
		"scorpion",
		"werewolf",
	},
	Quests = { "quest_enabled" },
	Planters = { "planters_enabled" },
	Toys = { "toys_enabled" },
	RBC = { "rbc_enabled" },
	Webhook = { "webhook", "dashboard", "webhook_graph" },
}

const function au(av, aw)
	const ax = at[aw]
	if not ax then
		return
	end
	const ay = Instance.new"Frame"
ay.Size = UDim2.fromOffset(6, 6)
	const function az()
		ay.Position = if av.Button.AbsoluteSize.X < 60 then UDim2.new(1, -7, 0, 3) else UDim2.new(1, -15, 0, 10)
	end
	az()
	av.Button:GetPropertyChangedSignal"AbsoluteSize":Connect(az)
	ay.BorderSizePixel = 0
	ay.BackgroundColor3 = Color3.fromRGB(196, 180, 255)
	ae.AddCorner(ay, 3)
	ay.Parent = av.Button
	const function aA()
		for aB, aC in ax do
			if ad.Values[aC] == true then
				ay.Visible = true
				return
			end
		end
		ay.Visible = false
	end
	for aB, aC in ax do
		ay.Destroying:Once(ad.Subscribe(aC, aA))
	end
	aA()
end

return function(av, aw)
const ax= {}

for ay, az in aw do
		local aA = false
		local aB = false

const aC= {}
		const aD= {}

for aE, b in az.Children do
			if b.Kind == "navbar" then
				aA = true
				aD[b] = {}

for c, d in b.Children do
					table.insert(aC, {
						Data = d,
						Group = b,
					})
				end
			else
				table.insert(aC, {
					Data = b,
				})
			end
		end

for aE, b in aC do
			const c = b.Data.Options
			if c and c.Right then
				aB = true
				break
			end
		end

const aE = ah(av, az.Title, az.Icon, aB, aA)
		au(aE, az.Title)
		table.insert(ax, {
			Title = az.Title,
			Path = "PTatlas",
			Kind = "Page",
			IsAvailable = function()
				return true
			end,
			NavigateTo = function()
				aE.Select()
			end,
		})

if az.Title == "Home" then
			ag(aE, ax, av.OpenSearch)
		end

for b, c in aC do
			const d = c.Data
			const e = c.Group

const f = ai(
				aE,
				d.Title,
				aE.Left.Frame,
				if aE.Right then aE.Right.Frame else nil,
				d.Options
			)

if e then
				table.insert(aD[e], f)
			end

if not d.Children then
				continue
			end

const g = if e and e.Title ~= d.Title
				then `{az.Title} / {e.Title} / {d.Title}`
				else `{az.Title} / {d.Title}`

if d.Title ~= az.Title then
				table.insert(
					ax,
					as(d.Title, g, "Section", nil, f.Instance, aE, f)
				)
			end
			local h = 0
			for i, j in d.Children do
				local k
local l

if j.Kind == "label" then
					ak(f.Box, j.Text, j.ID, j.Options)
					continue
				elseif j.Kind == "space" then
					aj(f.Box, j.Height)
					continue
				elseif j.Kind == "button" then
					k = ap(f.Box, j.Title, j.ID, j.Options)
					l = "Button"
				elseif j.Kind == "switch" then
					const m = ad.Values[j.ID]
					const n = if type(m) == "boolean" then m else j.Default

k = al(f.Box, j.Title, j.ID, n, ar, j.Options)
					const o = k
					const p = j.ID
					local q = false
					const function r()
						const s = o.Visible and ad.Values[p] == true
						if q ~= s then
							q = s
							h += if q then 1 else -1
f.SetCount(h)
						end
					end
					r()
					o:GetPropertyChangedSignal"Visible":Connect(r)
					o.Destroying:Once(ad.Subscribe(p, r))
					l = "Switch"
				elseif j.Kind == "dropdown" then
					const m = ad.Values[j.ID]
					const n = if m ~= nil then m else j.Default

const o = j.Options
					const p = if o and o.Clear then ad.RunAction else ar

local q
q = am(
						f.Box,
						j.Title,
						j.ID,
						j.Values,
						n,
						p,
						o,
						function(r)
							f.SetChildHeight(q, r)
						end
					)

k = q
					l = "Dropdown"
				elseif j.Kind == "slider" then
					l = "Slider"
					const m = ad.Values[j.ID]

const n = if type(m) == "number"
							and m <= j.Max
							and m >= j.Min
						then m
						else (j.Default or j.Min)

k = an(
						f.Box,
						j.Title,
						j.ID,
						j.Min,
						j.Max,
						n,
						ar,
						j.Options
					)
				elseif j.Kind == "textbox" then
					const m = ad.Values[j.ID]
					const n = if m ~= nil then m else j.Default
					const o = j.Options

const p= if o and o.Clear
						then ad.RunAction
						else ar

k = ao(f.Box, j.Title, j.ID, n, p, o)
					l = "TextBox"
				elseif j.Kind == "colorpicker" then
					const m = ad.Values[j.ID]

const n = if type(m) ~= "string"
						then (j.Default or `#{ae.OriginalColor:ToHex()}`)
						else m

k = aq(av, f.Box, j.Title, j.ID, n, ar, j.Options)
					l = "ColorPicker"
				else
					warn(`Unknown item kind: {j.Kind}`)
					continue
				end

table.insert(ax, as(j.Title, g, l, j.ID, k, aE, f))
			end
		end

for b, c in az.Children do
			if c.Kind == "navbar" then
				aE.AddNavGroup(c.Title, aD[c])
			end
		end
	end

return ax
end
end a.bz=function()local ab=a.cache.bz if not ab then ab={c=aa()}a.cache.bz=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.h().State
const ae = a.a()
.RunService.PreSimulation
const af = a.F().Stopped

local ag
const function ah(ai, aj, ak, al, am, an)
local ao = false
	const function ap()
		return not ao and ac.Active and ac.Character == ai and ac.Root == ak and ac.Humanoid == aj
			and ai.Parent ~= nil and ak.Parent == ai and aj.Parent == ai
			and not ak.Anchored and not af(aj) and ad.route_tween
	end
	if ag or not ap() then return false end

const aq= {}
	const ar = aj.AutoRotate
	local as = ak.CFrame
	local at
const function au(av)
		if av:IsA"BasePart"and aq[av] == nil then
			aq[av] = av.CanCollide
		end
	end
	const function av(aw)
		ak.AssemblyAngularVelocity = Vector3.zero
		ak.AssemblyLinearVelocity = Vector3.zero
		ak.CFrame = aw
	end

const aw = OverlapParams.new()
	aw.FilterDescendantsInstances = { ai }
	aw.RespectCanCollide = true
	aw.CollisionGroup = ak.CollisionGroup
	aw.MaxParts = 1

const function ax()
		if #workspace:GetPartsInPart(ak, aw) ~= 0 then return false end
		for ay, az in aq do
			if az and ay ~= ak and ay.Parent == ai
				and #workspace:GetPartsInPart(ay, aw) ~= 0 then return false end
		end
		return true
	end

const function ay()
		const az = RaycastParams.new()
		az.FilterDescendantsInstances = { ai }
		az.RespectCanCollide = true
		az.CollisionGroup = ak.CollisionGroup
		const aA = ai:FindFirstChild"Left Leg"
const aB = aj.HipHeight + ak.Size.Y / 2
			+ (if aA and aA:IsA"BasePart"and aj.RigType == Enum.HumanoidRigType.R6 then aA.Size.Y else 0)

aj:Move(Vector3.zero, false)
		aj.AutoRotate = false
		for aC, aD in ai:GetDescendants() do au(aD) end
		at = ai.DescendantAdded:Connect(au)

local aC = ak.Position
		local aD = ak.CFrame.LookVector * Vector3.new(1, 0, 1)
		aD = if aD.Magnitude > 0.001 then aD.Unit else -Vector3.zAxis
		as = CFrame.lookAt(aC, aC + aD)
		for aE = am, an do
			local b = al[aE].Position

const c = workspace:Raycast(b + Vector3.yAxis, -Vector3.yAxis * (aB + 1), az)
			if c and c.Normal.Y > 0.6 then
				b = Vector3.new(b.X, math.max(b.Y, c.Position.Y + aB), b.Z)
			end
			const d = b - aC
			const e = d.Magnitude
			const f = d * Vector3.new(1, 0, 1)
			if f.Magnitude > 0.001 then aD = f.Unit end
			local g = 0
			while g < e do
				const h = ae:Wait()
				if not ap() then return false end
				for i, j in aq do
					if not i:IsDescendantOf(ai) then
						i.CanCollide = j
						aq[i] = nil
					elseif i.CanCollide then
						i.CanCollide = false
					end
				end
				g = math.min(e, g + h * math.clamp(ad.route_tween_speed or 24, 8, 60))
				const i = aC:Lerp(b, g / e)
				av(CFrame.lookAt(i, i + aD))
			end
			aC = b
			if ax() then
				as = ak.CFrame
			elseif aE == an then
				return false
			end
		end
		return true
	end

const function az(aA)
		if ao then return end
		ao = true
		ag = nil
		if at then at:Disconnect() end
		if not aA and ac.Root == ak and ak.Parent == ai and ai.Parent
			and aj.Health > 0 and not ak.Anchored then
			const aB, aC = pcall(ax)
			if not aB or not aC then av(as) end
		end
		for aB, aC in aq do
			aB.CanCollide = aC
		end
		aj.AutoRotate = ar
	end
	ag = az
	const aA, aB = pcall(ay)
	az(aA and aB == true)
	if not aA then warn("Route Tween", aB) end
	return aA and aB == true
end

return {
	Run = ah,
	Cancel = function()
		if ag then ag(false) end
	end,
}
end a.bA=function()local ab=a.cache.bA if not ab then ab={c=aa()}a.cache.bA=ab end return ab.c end end do local function aa()
const ab = a.ag()
const ac = a.bs()
const ad = a.Y()

return function(ae)
	if not ab.Enabled() then return end
	const af = Instance.new"CanvasGroup"
af.Name = "Welcome"
	af.BackgroundColor3 = ad.BackgroundColor
	af.Size = UDim2.fromScale(1,1)
	af.ZIndex = 20
	af.Interactable = false
	ad.AddCorner(af, 10)
	af.Parent = ae
	const ag = ac(af, 68)
	ag.AnchorPoint = Vector2.new(0.5, 0.5)
	ag.Position = UDim2.new(0.5, -42, 0.5, -8)
	ag.ImageTransparency = 0.25
	const ah = Instance.new"TextLabel"
ah.Size = UDim2.new(1,0,0,20)
	ah.Position = UDim2.new(0,0,0.5,20)
	ah.BackgroundTransparency = 1
	ah.TextColor3 = ad.Ice
	ah.Font = Enum.Font.GothamBold
	ah.TextSize = 14
	ah.Text = "PTatlas    /    Digital Bee"
	ah.Parent = af
	ab.Play(ag, TweenInfo.new(0.32, Enum.EasingStyle.Quart), {Position = UDim2.new(0.5,0,0.5,-22), ImageTransparency = 0})
	task.delay(0.38, function()
		if not af.Parent then return end
		const ai = ab.Create(af, ab.Enter, {GroupTransparency = 1})
		ai.Completed:Once(function() af:Destroy() end)
		ai:Play()
	end)
end
end a.bB=function()local ab=a.cache.bB if not ab then ab={c=aa()}a.cache.bB=ab end return ab.c end end do local function aa()
const ab = a.B()
a.b()
const ad = a.f()

const ae = a.a()
const af = ae.CoreGui
const ag = ae.UserInputService
const ah = ae.WaitWhile

const ai = a.e()
const aj = a.E()
const ak = a.v().List
const al = a._()
.Close

const am = a.Y()
const an = am.AddCorner

const ao = a.aj()
const ap = a.a6()
const aq = a.ba()
const ar = a.bb()
const as = a.bg()
const at = a.bi()

const au = a.bm()
const av = a.bz()

return function(aw)	if _G.atlas then
		_G.atlas:Destroy()

ah(function()
			return _G.atlas ~= nil
		end, 3)
	end

const ax = Instance.new"ScreenGui"
ax.DisplayOrder = -1
ax.ScreenInsets = Enum.ScreenInsets.None
	ax.Parent = if gethui then gethui() else af
	_G.atlas = ax

const ay= {}

const az = (Instance.new"Frame")
az.Active = true
	az.BackgroundColor3 = am.TabsBackColor
	az.BackgroundTransparency = 0.09
	am.AddBorder(az, Color3.fromHex"304571")
	az.BorderSizePixel = 0
	az.ClipsDescendants = true
	an(az, 10)
	az.Parent = ax

const function aA(aB)
		const aC = aB.X >= 760 and aB.Y >= 350

if aC ~= ad.Desktop then
			ad.Desktop = aC

const aD = ad.SelectedTab
			const aE = if aD then ay[aD.Index] else nil

if aE then
				aE.SetLayout(aC)
			end
		end
	end

const aB = au(az, ax, aw, aA)
	const aC = at(ax, az)

ad.Notify = ap(ax)
	local aD

const aE = aq(ax, az)
	ad.Console = aE

ai.Add("keybinds", ag.InputBegan:Connect(function(b)
		if b.KeyCode == Enum.KeyCode.F7 and not ag:GetFocusedTextBox() then
			aB.ToggleMini()
			return
		end
		if b.KeyCode == Enum.KeyCode.F8 and not ag:GetFocusedTextBox() then
			aB.ToggleCursor()
			return
		end
		if b.KeyCode == Enum.KeyCode.Semicolon then
			if ag:GetFocusedTextBox() then
				return
			end

az.Visible = not az.Visible
			return
		end

if aD then
			if b.KeyCode == Enum.KeyCode.Escape and aD.IsOpen() then
				aD.Close()
				return
			end

if (b.KeyCode == Enum.KeyCode.F or b.KeyCode == Enum.KeyCode.K) and (
				ag:IsKeyDown(Enum.KeyCode.LeftControl)
				or ag:IsKeyDown(Enum.KeyCode.RightControl)
			) then
				const c = ag:GetFocusedTextBox()
				if not c or c == aD.TextBox then
					aB.Open()
					aD.Toggle()
				end
			end
		end
	end))

ax.Destroying:Connect(function()
		ad.Active = false
a.bA().Cancel()
		al()

ai.DisconnectAll()
		aj.CancelAll()

const b = ad.Gyro
		const c = ad.Root

if b then
			b:Destroy()
			ad.Gyro = nil
		end

ah(function()
			return c.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

for d in ak do
			restorefunction(d)
		end

if _G.atlas == ax then
			_G.atlas = nil
		end
	end)

const b= function(b, c)
		aD = as(b)
		aB.Search.Activated:Connect(aD.Toggle)
		const d = av(b, c)
a.bB()(az)
		table.insert(d, {
			Title = "Free cursor · F8",
			Path = "Shift Lock",
			Kind = "Button",
			IsAvailable = function()
				return aB.Cursor.Visible
			end,
			NavigateTo = function()
				const e = b.Tabs[2]
				if e then
					e.Select()
				end
				aB.Open()
				ar(aB.Cursor)
			end,
		})
		aD.SetItems(d)
		const e = ao(aB.Tabs, "    >_     Console", UDim2.new())
		ab.Bind(e, "    >_     Console")
		e.Font = Enum.Font.GothamMedium
		e.TextColor3 = am.Muted
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.BackgroundTransparency = 1
		e.ClipsDescendants = true
		e.Size = UDim2.new(1, 0, 0, 26)
		e.Activated:Connect(aE.Toggle)
	end

return {
		Screen = ax,
		Main = az,
		TabButtons = aB.Tabs,
		Content = aB.Content,
		SetSection = aB.SetSection,
		Navigation = aB.Navigation,
		OpenSearch = function()
			if aD and not aD.IsOpen() then aD.Toggle() end
		end,
		Tabs = ay,

SetTitle = aB.SetTitle,
		SetMobileToggle = aC,
		Load = b,
	}
end
end a.bC=function()local ab=a.cache.bC if not ab then ab={c=aa()}a.cache.bC=ab end return ab.c end end do local function aa()
return {
	BlueHQ = Vector3.new(282, 5, 83),
	RedHQ = Vector3.new(-325, 21, 197),
	GummyBearShop = Vector3.new(273, 25270, -785),
	DiamondMaskShop = Vector3.new(-337, 132, -390),
	LavaShop = Vector3.new(298, 26, 272),

["Petal Shop"] = Vector3.new(-500, 50, 450),
	EventShop = Vector3.new(-230, 16, 400),
	BasicShop = Vector3.new(77, 5, 293),
	ProShop = Vector3.new(165, 69, -155),
	Mountaintop = Vector3.new(-19, 177, -160),
	CoconutShop = Vector3.new(-140, 72, 500),
	DapperBeequipShop = Vector3.new(504, 139, -366),
	DapperPlanterShop = Vector3.new(540, 139, -325),
	BadgeBearersGuild = Vector3.new(-390, 69, -25),
	MasterRoomShop = Vector3.new(-487, 70, 1),

DigitalBeeShop = Vector3.new(-473, 61, 111),
	RoyalJellyShop = Vector3.new(-298, 52, 68),
	BasicEggShop = Vector3.new(-140, 2, 240),
	TreatShop = Vector3.new(-230, 5, 89),
}
end a.bD=function()local ab=a.cache.bD if not ab then ab={c=aa()}a.cache.bD=ab end return ab.c end end do local function aa()
const function ab(ac, ad, ae)
local af
if ac == "BluePortal" or ac == "RedPortal" then
		af = 1.5
	elseif ac == "BlueCannon" or ac == "YellowCannon" or ac == "Slingshot" then
		af = 2 + ad / 90
	else
		af = 0.6 + ad / 110
	end

return af * ae
end

return ab
end a.bE=function()local ab=a.cache.bE if not ab then ab={c=aa()}a.cache.bE=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.bE()

const function ae(af, ag)
return af.Priority < ag.Priority or (af.Priority == ag.Priority and af.Serial < ag.Serial)
end

const function af(ag, ah)
	local ai = ah.Index

while ai > 1 do
		const aj = math.floor(ai / 2)
		const ak = ag[aj]

if not ae(ah, ak) then
			break
		end

ag[ai] = ak
		ak.Index = ai
		ai = aj
	end

ag[ai] = ah
	ah.Index = ai
end

const function ag(ah)
const ai = ah[1]
	const aj = table.remove(ah)
	const ak = #ah

if ak > 0 and aj then
		local al = 1

while al * 2 <= ak do
			local am = al * 2
			if am < ak and ae(ah[am + 1], ah[am]) then
				am += 1
			end

const an = ah[am]
			if not ae(an, aj) then break end

ah[al] = an
			an.Index = al
			al = am
		end

ah[al] = aj
		aj.Index = al
	end

return ai
end

const function ah(
	ai,
	aj,
	ak,
	al,
	am,
	an
)
const ao= {}
	local ap = al
	local aq = ai[ap]

while aq do

const ar = aq.Parent
		if not ar then break end

const as = {
			Position = aj[ap],
			Label = aq.Label,
		}

ap = ar
		aq = ai[ap]
		ao[#ao + 1] = as
	end

const ar = #ao
	for as = 1, math.floor(ar / 2) do
		const at = ar - as + 1
		ao[as], ao[at] = ao[at], ao[as]
	end

const as = {
		Position = am,
		Label = "",
	}

ao[ar + 1] = as

const at = ao[1]
	if at and (at.Label ~= "" or (an and an(at.Position))) then
		const au = {
			Position = aj[ak],
			Label = "",
		}

table.insert(ao, 1, au)
	end

return ao
end

return function(
	ai,
	aj,
	ak,
	al,
	am,
	an,
	ao,
	ap,
	aq
)
const ar = if ap then ap.Edges else nil
	const as = if ap then ap.Nodes else nil

if as and (as[ak] or as[al]) then
		return nil
	end

const at = ai[al]
	const au = if ao and ac.Humanoid then math.max(ac.Humanoid.WalkSpeed, 16) else 16

const av= {
		Serial = ak,
		Cost = 0,
		Heuristic = 0,
		Priority = 0,
		Index = 1,
		Label = "",
	}

const aw = { av }
	const ax= { [ak] = av }

while #aw > 0 do
		const ay = ag(aw)
		const az = ay.Serial

if az == al then
			return ah(ax, ai, ak, az, an, aq)
		end

ay.Index = 0
		const aA = aj[az]
		const aB = if ar then ar[az] else nil

if not aA then
			continue
		end

const aC = ai[az]
		const aD = if ao then ao[az] else nil

for aE, b in aA do
			if (aB and aB[aE]) or (as and as[aE]) then
				continue
			end

const c = ax[aE]
			const d = ai[aE]

if (c and c.Index == 0) or not d then
				continue
			end

local e = (d - aC).Magnitude
			if aD and aD[aE] == b then
				e = ad(b, e, au)
			end

const f = ay.Cost + e

if c then
				if f >= c.Cost then
					continue
				end

c.Cost = f
				c.Priority = f + c.Heuristic
				c.Parent = az
				c.Label = b
				af(aw, c)
			else
				const g = if ao then 0 else (d - at).Magnitude

const h= {
					Serial = aE,
					Cost = f,
					Heuristic = g,
					Priority = f + g,
					Index = #aw + 1,
					Parent = az,
					Label = b,
				}

ax[aE] = h
				af(aw, h)
			end
		end
	end

return nil
end
end a.bF=function()local ab=a.cache.bF if not ab then ab={c=aa()}a.cache.bF=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.h()

local ad = ac.State.hide_decorations == true
ac.Subscribe("hide_decorations", function(ae)
	if ae == true then
		ad = true
	end
end)

const ae= {
	Requires35Bees = function()
		return not (ab.Bees >= 35)
	end,
	DecorationsDestroyed = function()
		return not (ad or ac.State.hide_decorations)
	end,
}

const function af(ag, ah, ai)
	local aj = ag[ah]

if not aj then
		aj = {}
		ag[ah] = aj
	end

aj[ai] = true
end

return function(ag, ah)
const ai= {}
	const aj= {}
	const ak= {}

const function al(am)
const an = ak[am]
		if an ~= nil then
			return an
		end

const ao = ae[am]
		local ap = true

if ao then
			ap = ao()
		end

ak[am] = ap
		return ap
	end

for am, an in ag do
		if #an == 0 or not al(am) then
			continue
		end

for ao, ap in an do
			af(ai, ap.From, ap.To)

if ap.BothWays then
				af(ai, ap.To, ap.From)
			end
		end
	end

for am, an in ah do
		if #an > 0 and al(am) then
			for ao, ap in an do
				aj[ap] = true
			end
		end
	end

const am = if next(ai) then ai else nil
	const an = if next(aj) then aj else nil
	return if am or an then { Edges = am, Nodes = an } else nil
end
end a.bG=function()local ab=a.cache.bG if not ab then ab={c=aa()}a.cache.bG=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()
.LocalPlayer

const ad = a.d()
.Button
const ae = a.F().WalkTo

return function(af)	const ag = ab.Humanoid
	const ah = ab.Root

const ai = workspace.Toys:FindFirstChild(af)
	const aj = if ai then ai:FindFirstChild"Platform"else nil

if not ai or not aj or not aj:IsA"BasePart"then
		return false
	end

const ak = aj.Position
	const al = ah.Position - ak

if al:Dot(al) > 144 and not ae(ag, ah, ak, 8, true) then
		return false
	end
local am, an =ad("Toys", true, ac, ai)
	if an == "Red" then
		return false
	end

ad("Toys", nil, ac, ai)
	task.wait(if af == "Red Cannon" then 0.1 else 1)
	return true
end
end a.bH=function()local ab=a.cache.bH if not ab then ab={c=aa()}a.cache.bH=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()
.WaitWhile
const ad = a.bH()

const ae = a.F()const af = ae.HorizontalDistanceSquared
const ag = ae.Stopped
const ah = ae.MoveTowardFor
const ai = ae.WaitUntilLanded

return function(aj, ak, al)
if not ad"Red Cannon"then
		return false
	end

const am = ab.Character
	const an = ab.Humanoid
	const ao = ab.Root

if al == 0 then

ac(function()
			return af(ao.Position, aj) > 16
				and not ag(an)
		end, ak)
	else
		task.wait(ak)

if ag(an) then
			return false
		end

an.Jump = true
		an.Jump = false
		an.Jump = true
		an.Jump = false

if not ah(an, ao, aj, al) then
			return false
		end

an.Jump = true
	end

return ai(am, an)
end
end a.bI=function()local ab=a.cache.bI if not ab then ab={c=aa()}a.cache.bI=ab end return ab.c end end do local function aa()
const ab = a.f()

const ac = a.F()
const ad = ac.Stopped
const ae = ac.WalkTo
const af = ac.Jump

const ag = Vector3.new(219, 4, 125)
const ah = Vector3.new(227, 4, 120)
const ai = Vector3.new(219, 18, 132)

return function(aj)
const ak, al = ab.Humanoid, ab.Root
	const am = workspace.Decorations.Misc:FindFirstChild"Blue Flower 5"

if not ae(ak, al, if am then ah else ag, 2) then
		return false
	end

task.wait(0.35)
	if ad(ak) then return false end
	af()

if am and not ae(ak, al, ai, 2) then
		return false
	end

return ae(ak, al, aj, 2)
end
end a.bJ=function()local ab=a.cache.bJ if not ab then ab={c=aa()}a.cache.bJ=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.d()

const ae = a.a()
.RunService.PreRender
const af = a.G().ShiftLock

const ag = a.F()const ah = ag.HorizontalDistanceSquared
const ai = ag.Stopped

const aj = 70
const ak = 24

const al = 0.24

const am = 0.11

const an = 145

const ao = 3

const ap = RaycastParams.new()
ap.FilterType = Enum.RaycastFilterType.Exclude
ap.RespectCanCollide = true

local aq = 0

const function ar(as, at)
return math.sqrt(ah(as, at))
end

const function as()
if ad.Cache().EquippedParachute ~= "Glider" then
		return nil
	end

const at = ac.Humanoid
	const au = workspace.Gravity

return {
		WalkSpeed = at.WalkSpeed,
		JumpSpeed = if at.UseJumpPower then at.JumpPower else math.sqrt(2 * au * at.JumpHeight),
		Gravity = au,
		RootHeight = at.HipHeight + ac.Root.Size.Y / 2,
	}
end

const function at()
	ap.FilterDescendantsInstances = { ac.Character }
	ap.CollisionGroup = ac.Root.CollisionGroup
end

const function au(av, aw)
const ax = math.min(aw, math.max(aj - av.WalkSpeed, 0) / an)
	return aj * ax - an / 2 * ax * ax + av.WalkSpeed * (aw - ax)
end

const function av(aw, ax)
const ay, az = ak, aw.Gravity
	return (math.sqrt(ay * ay + 2 * az * math.max(ax, 0)) - ay) / az
end

const function aw(ax, ay, az)
const aA, aB, aC = ax.WalkSpeed, ax.JumpSpeed, ax.Gravity

const aD = aB / aC
	const aE = ak / aj
	const b = (aj - aA) / an

local c = al
	while true do
		const d = ay - aA * c
		if d <= 0 then
			return nil
		end

const e = aB * c - aC / 2 * c * c - az
		const f = e - d * aE - 3

if f >= 0 then
			local g = math.sqrt(f / (aC / 2 + aE * an / 2))

if g > b then
				const h = ak - aE * aA
				const i = au(ax, b) - aA * b

const j = f + aE * i
				g = (math.sqrt(h * h + 2 * aC * j) - h) / aC
			end

const h = au(ax, g)
			if h < d then
				const i = d - h

return {
					Time = c + am + i / aj + g,
					OpenTime = c,
					CoastDistance = h,
					CloseHeight = e - i * aE,
				}
			end

return nil
		end

if c >= aD then
			return nil
		end

c = math.min(c + 0.04, aD)
	end
end

const function ax(ay, az, aA)
const aB = workspace:Raycast(ay + Vector3.new(0, 3, 0), Vector3.new(0, -az - aA - 3, 0), ap)
	return if aB then Vector3.new(ay.X, aB.Position.Y + aA, ay.Z) else nil
end

const function ay(az, aA, aB, aC)
const aD = Vector3.new(aA.X - az.X, 0, aA.Z - az.Z).Unit

if not ax(aA + aD * 6, ao, aC.RootHeight) then
		return false
	end

const function aE(b)
const c = aC.JumpSpeed * b - aC.Gravity / 2 * b * b
		return az + aD * aC.WalkSpeed * b + Vector3.new(0, c, 0)
	end

const b = {
		aE(aB.OpenTime / 2),
		aE(aB.OpenTime),
		aA - aD * aB.CoastDistance + Vector3.new(0, aB.CloseHeight, 0),
		aA + Vector3.yAxis,
	}

const c = CFrame.lookAlong(Vector3.zero, aD)
	local d = az

for e, f in b do
		if workspace:Blockcast(c + d, Vector3.new(3, 4, 3), f - d, ap) then
			return false
		end

d = f
	end

return true
end

const function az(aA, aB, aC)
const aD = aA.Y - aB.Y + ao
	const aE = Vector3.new(aB.X, aA.Y, aB.Z)
	local b, c = 0, 1

for d = 1, 4 do
		const e = (b + c) / 2
		const f = ax(aA:Lerp(aE, e), aD, aC.RootHeight)

if f and aA.Y - f.Y < ao then
			b = e
		else
			c = e
		end
	end

return aA:Lerp(aE, b)
end

const function aA(
	aB,
	aC,
	aD,
	aE,
	b
)
	const c = aB[#aB]
	if c then
		const d = c.Position
		const e = d.Y - aC.Y > ao
		const f = if e then ar(d, aC) else (aC - d).Magnitude
		c.WalkTime = f / b.WalkSpeed
	end

table.insert(aB, {
		Position = aC,
		Usable = aD,
		PathIndex = aE,
		WalkTime = 0,
	})
end

const function aB(aC, aD, aE, b)
	const c = math.max(aD.Y, aE.Y)
	const d = math.abs(aD.Y - aE.Y) + ao

const e = math.ceil(ar(aD, aE) / 5)
	local f = aD

for g = 1, e do
		const h = aD:Lerp(aE, g / e)
		const i = Vector3.new(h.X, c, h.Z)
		const j = if g == e then aE else ax(i, d, b.RootHeight)

if j and f.Y - j.Y > ao then
			const k = az(f, j, b)

if ar(f, k) > 1 then
				aA(aC, k, true, nil, b)
			end
		end

if g < e then
			aA(aC, j or h, j ~= nil, nil, b)
			f = j or f
		end
	end
end

const function aC(aD, aE)
const b = #aD
	const c= {}

const d= {
		[b] = 0,
	}

for e = b - 1, 1, -1 do
		const f = aD[e]
		const g = f.Position
		local h = f.WalkTime + d[e + 1]

if f.Usable then
			const i= {}
			local j = 0

for k = e + 1, b do
				j += aD[k - 1].WalkTime * aE.WalkSpeed
				if j > 400 then
					break
				end

if not aD[k].Usable then
					continue
				end

const l = aD[k].Position
				const m = ar(g, l)
				const n = d[k] + 0.15

if m / aj + al + am + n >= h then
					continue
				end

const o = aw(aE, m, l.Y - g.Y)
				if o and o.Time + n < h then
					table.insert(i, { Landing = k, TotalTime = o.Time + n, Flight = o })
				end
			end

table.sort(i, function(k, l)
return k.TotalTime < l.TotalTime
			end)

for k = 1, math.min(#i, 12) do
				const l = i[k]

if ay(g, aD[l.Landing].Position, l.Flight, aE) then
					h = l.TotalTime
					c[e] = l.Landing
					break
				end
			end
		end

d[e] = h
	end

return c
end

const function aD(
	aE,
	b,
	c,
	d
)
	const e = aC(c, d)
	local f = 1

while f <= #c do
		const g = e[f]

if g then
			table.insert(aE, { Position = c[f].Position, Label = "" })
			table.insert(aE, { Position = c[g].Position, Label = "Glide" })
			f = g
		else
			f += 1
			const h = c[f]

if h and h.PathIndex then
				table.insert(aE, b[h.PathIndex])
			end
		end
	end
end

const function aE(b, c)
const d = as()
	if not d or d.WalkSpeed <= 0 or aj <= d.WalkSpeed or os.clock() < aq then
		return c
	end

at()
	const e= {}
	local f= {}

const function g(h, i)
const j = ax(h, ao, d.RootHeight)
		const k = j or h

aA(f, k, j ~= nil, i, d)
		return k
	end

local h = g(b)

for i, j in c do
		const k = j.Label

if k == "" then
			const l = ax(j.Position, ao, d.RootHeight)
			aB(f, h, l or j.Position, d)
			h = g(j.Position, i)
		elseif k == "Jump" or k == "Jump1" then
			h = g(j.Position, i)
		else
			aD(e, c, f, d)
			table.insert(e, j)

f = {}
			h = g(j.Position)
		end
	end

aD(e, c, f, d)
	return e
end

const function b(c, d)
const e = os.clock() + d

while not ai(c) and os.clock() < e do
		if c:GetState() == Enum.HumanoidStateType.Running then
			return true
		end
		ae:Wait()
	end

return false
end

const function c(d, e, f)
if (e:FindFirstChild"SteeringVelocity"~= nil) == f then
		d.Jump = false
		return true
	end

d.Jump = not d.Jump
	return false
end

const function d(e, f, g, h)
const i = f.Position
	const j = os.clock() + 1

while not ai(e) and os.clock() < j and ah(i, f.Position) < 36 do
		const k = f.Position
		const l = aw(h, ar(k, g), g.Y - k.Y)

if l and ay(k, g, l, h) then
			return l
		end

const m = Vector3.new(g.X - k.X, 0, g.Z - k.Z)
		if m.Magnitude < 4 then
			break
		end

e:Move(m.Unit, false)
		ae:Wait()
	end

return nil
end

const function e(
	f,
	g,
	h,
	i,
	j
)
const k = os.clock()
	const l = k + j.Time + 2

const m = g.Position
	const n = Vector3.new(h.X - m.X, 0, h.Z - m.Z).Unit

const o = j.OpenTime
	local p, q, r, s = false, false, false, false
	ag.Jump()

while os.clock() < l do
		if ai(f) then
			f.Jump = false
			return false
		end

const t = g.Position
		const u = Vector3.new(h.X - t.X, 0, h.Z - t.Z)

const v = u:Dot(n)
		const w = os.clock() - k

if w > al and f.FloorMaterial ~= Enum.Material.Air then
			break
		end

if u.Magnitude > 1 then
			f:Move(u.Unit, false)
		else
			f:Move(Vector3.zero, false)
		end

if not q then
			const x = g.CFrame.LookVector:Dot(u.Unit) > 0.97
			p = p or (w >= o and x)

if p then
				q = c(f, g, true)
			end
		elseif not s then
			const x = av(i, t.Y - h.Y)
			r = r or v <= au(i, x)

if r then
				s = c(f, g, false)
			end
		end

ae:Wait()
	end

f.Jump = false

if not q and os.clock() - k > o + 0.5 then
		aq = os.clock() + 30
	end

return b(f, 2) and ag.WalkTo(f, g, h, 4, false)
end

const function f(g)
const h, i = ac.Humanoid, ac.Root
	const j = as()

if not b(h, 2) then
		return false
	end

at()
	const k = if j then d(h, i, g, j) else nil

if not j or not k then
		return ag.WalkTo(h, i, g, 4, false)
	end

return e(h, i, g, j, k)
end

const function g(h)
const i, j = ac.Humanoid, ac.Root
	const k = as()

if not k or not af(false) or not b(i, 2) then
		return false
	end

at()
	const l = ax(h, ao, k.RootHeight)
	const m = if l then d(i, j, l, k) else nil

if not l or not m then
		return false
	end

return e(i, j, l, k, m) and math.abs(j.Position.Y - l.Y) < ao
end

return {
	GetRoute = aE,
	Glide = f,
	GlideOnly = g,
}
end a.bK=function()local ab=a.cache.bK if not ab then ab={c=aa()}a.cache.bK=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.F().WalkTo
const ad = a.bK().GlideOnly

const ae = Vector3.new(-340, 132, -378)

return {
	DiamondGlider = ad,
	Diamond1 = ad,
	Diamond2 = function(af)
return ac(ab.Humanoid, ab.Root, ae, 5) and ad(af)
	end,
	Diamond3 = ad,
}
end a.bL=function()local ab=a.cache.bL if not ab then ab={c=aa()}a.cache.bL=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = Vector3.new(0, 0, 2)

const ad = a.F()
const ae = ad.Stopped
const af = ad.MoveTowardFor
const ag = ad.Jump
const ah = ad.WaitUntilLanded

const function ai(aj)
task.wait(0.5)
	return ah(ab.Character, ab.Humanoid)
end

const function aj(ak)
task.wait(0.2)
	const al, am = ab.Humanoid, ab.Root
	return af(al, am, ak, 0.2) and af(al, am, ak + ac, 0.2)
end

const function ak(al)
const am, an, ao = ab.Character, ab.Humanoid, ab.Root
	task.wait(0.25)

if ae(an) then
		return false
	end

ag()
	return af(an, ao, al, 1) and ah(am, an)
end

return {
	DropWait = ai,
	TunnelBearDrop = aj,
	Night = ak,
}
end a.bM=function()local ab=a.cache.bM if not ab then ab={c=aa()}a.cache.bM=ab end return ab.c end end do local function aa()
const ab = a.f()

const ac = a.a()
const ad = ac.RunService
const ae = ac.LocalPlayer

const af = a.F()
const ag = af.Stopped
const ah = af.Jump

const function ai(aj)
ab.Humanoid.Health = 0
	ae.CharacterAdded:Wait()

task.wait(1)
	return not ag(ab.Humanoid)
end

const function aj(ak, al)
const am, an = ab.Humanoid, ab.Root
	const ao, ap, aq = ak.X, ak.Y, ak.Z + (if al then 10 else 0)
	const ar = os.clock() + 2

while not ag(am) and os.clock() < ar do
		const as = an.Position
		const at = math.abs(as.Y - ap)

const au = ao - as.X
		const av = aq - as.Z
		const aw = au * au + av * av

if
			al and at < 2 and am:GetState() == Enum.HumanoidStateType.Landed
			or not al and aw < 16
		then
			return true
		end

if al or at > 2 then
			ah()
		end

am:Move(Vector3.new(au, 0, av).Unit, false)
		ad.PreRender:Wait()
	end

return false
end

const function ak(al)
return aj(al, false)
end

const function al(am)
return aj(am, true)
end

return {
	Reset = ai,
	MultiJump = ak,
	CoconutJump = al,
}
end a.bN=function()local ab=a.cache.bN if not ab then ab={c=aa()}a.cache.bN=ab end return ab.c end end do local function aa()
const ab = a.bI()
const ac = a.bH()

const ad= {
	KingBeetle = a.bJ(),
	Glide = a.bK().Glide,
}

const ae = {
a.bL(),
a.bM(),
a.bN(),
}

for af, ag in ae do
	for ah, ai in ag do
		ad[ah] = ai
	end
end

const af= {
	BluePortal = "Blue Portal",
	RedPortal = "Red Portal",
	BlueCannon = "Blue Cannon",
	YellowCannon = "Yellow Cannon",
	Slingshot = "Slingshot",
}

const ag= {
	["20BeeGate"] = { Delay = 0.6, Duration = 5 },
	["Badge Guild"] = { Delay = 0.95, Duration = 4.7 },
	["Bamboo Field"] = { Delay = 1.25, Duration = 2 },
	["Blue Flower Field"] = { Delay = 0.7, Duration = 3.3 },
	["Blue HQ"] = { Delay = 0.4, Duration = 4.4 },
	["Brown Bear"] = { Delay = 1.4, Duration = 6 },
	["Cactus Field"] = { Delay = 0.95, Duration = 2.7 },
	["Clover Field"] = { Delay = 0.5, Duration = 4 },
	["Honey Bee"] = { Delay = 1.15, Duration = 6 },
	["Mountain Top Field"] = { Delay = 2.25, Duration = 0 },
	["Mythic Meteor Shower"] = { Delay = 0.95, Duration = 6 },
	["Pine Tree Forest"] = { Delay = 0.925, Duration = 5 },
	["Pineapple Patch"] = { Delay = 1.85, Duration = 3 },
	["Polar Bear"] = { Delay = 1.2, Duration = 1.4 },
	["Pumpkin Patch"] = { Delay = 0.95, Duration = 3.5 },
	["Rose Field"] = { Delay = 0.55, Duration = 3 },
	["Spider Field"] = { Delay = 0.9, Duration = 0.3 },
	["Star Hall"] = { Delay = 0.75, Duration = 4.15 },
	["Strawberry Field"] = { Delay = 0.7, Duration = 1.8 },
	["Stump Field"] = { Delay = 1.85, Duration = 5.4 },
	["Treat Dispenser"] = { Delay = 1.6, Duration = 2.3 },
}

return function(ah, ai)
const aj = ad[ah]
	if aj then
		return aj(ai)
	end

const ak = ag[ah]
	if ak then
		return ab(ai, ak.Delay, ak.Duration)
	end

const al = af[ah]
	if al then
		return ac(al)
	end

return nil
end
end a.bO=function()local ab=a.cache.bO if not ab then ab={c=aa()}a.cache.bO=ab end return ab.c end end do local function aa()a.b()

const function ac(ad)

const ae = #ad
	if ae == 0 then return nil end

if ae == 1 then
		return { Entry = ad[1], Axis = "X" }
	end

const af = ad[1].Position
	local ag, ah, ai = af.X, af.Y, af.Z
	local aj, ak, al = ag, ah, ai

for am = 2, ae do
		const an = ad[am].Position
		ag = math.min(ag, an.X)
		ah = math.min(ah, an.Y)
		ai = math.min(ai, an.Z)

aj = math.max(aj, an.X)
		ak = math.max(ak, an.Y)
		al = math.max(al, an.Z)
	end

const am, an, ao = aj - ag, ak - ah, al - ai
	const ap= if am >= an and am >= ao then "X" elseif an >= ao then "Y" else "Z"

table.sort(ad, function(aq, ar)
		return aq.Position[ap] < ar.Position[ap]
	end)

const aq = (ae + 1) // 2
	const ar= {}
	const as= {}

table.move(ad, 1, aq - 1, 1, ar)
	table.move(ad, aq + 1, ae, 1, as)

return {
		Entry = ad[aq],
		Axis = ap,
		Left = ac(ar),
		Right = ac(as),
	}
end

const function ad(
	ae,
	af,
	ag,
	ah,
	ai,
	aj
)
const ak, al = ae.Entry, ae.Axis
	local am, an = ae.Left, ae.Right

const ao= (af )[al] - (ak ).Position[al]
	const ap = ao * ao

if ao > 0 then
		am, an = an, am
	end

if am then
		ag, ah = ad(am, af, ag, ah, ai, aj)
	end

if not (ap <= ah) then
		return ag, ah
	end

const aq = ak.Position - af
	const ar = aq:Dot(aq)
	if
		ar < ah
		and not (aj and aj[ak.Id])
		and not (ai and workspace:Raycast(af, aq, ai))
	then
		ag, ah = ak.Id, ar
	end

if an and ap <= ah then
		return ad(an, af, ag, ah, ai, aj)
	end

return ag, ah
end

return function(ae)
	const af= {}
	for ag, ah in ae do
		af[#af + 1] = { Id = ag, Position = ah }
	end

const ag = ac(af)
	return function(ah, ai, aj, ak)
if not ag then
			return nil
		end

const al = ai or math.huge
		return (ad(ag, ah, nil, al * al, aj, ak))
	end
end
end a.bP=function()local ab=a.cache.bP if not ab then ab={c=aa()}a.cache.bP=ab end return ab.c end end do local function aa()
return {
	[1] = Vector3.new(47, 30, 479),
	[2] = Vector3.new(47, 30, 492),
	[3] = Vector3.new(47, 30, 505),
	[4] = Vector3.new(47, 30, 518),
	[5] = Vector3.new(47, 30, 531),
	[6] = Vector3.new(47, 30, 544),
	[7] = Vector3.new(47, 30, 557),
	[8] = Vector3.new(60, 30, 479),
	[9] = Vector3.new(60, 30, 492),
	[10] = Vector3.new(60, 30, 505),
	[11] = Vector3.new(60, 30, 518),
	[12] = Vector3.new(60, 30, 531),
	[13] = Vector3.new(60, 30, 544),
	[14] = Vector3.new(60, 30, 557),
	[15] = Vector3.new(73, 30, 479),
	[16] = Vector3.new(73, 30, 492),
	[17] = Vector3.new(73, 30, 505),
	[18] = Vector3.new(73, 30, 518),
	[19] = Vector3.new(73, 30, 531),
	[20] = Vector3.new(73, 30, 544),
	[21] = Vector3.new(73, 30, 557),
	[22] = Vector3.new(86, 30, 479),
	[23] = Vector3.new(86, 30, 492),
	[24] = Vector3.new(86, 30, 505),
	[25] = Vector3.new(86, 30, 518),
	[26] = Vector3.new(86, 30, 531),
	[27] = Vector3.new(86, 30, 544),
	[28] = Vector3.new(86, 30, 557),
	[31] = Vector3.new(99, 30, 505),
	[32] = Vector3.new(99, 30, 518),
	[33] = Vector3.new(99, 30, 531),
	[34] = Vector3.new(99, 30, 544),
	[35] = Vector3.new(99, 30, 557),
	[38] = Vector3.new(112, 30, 505),
	[39] = Vector3.new(112, 30, 518),
	[40] = Vector3.new(112, 30, 531),
	[41] = Vector3.new(112, 30, 544),
	[42] = Vector3.new(112, 30, 557),
	[43] = Vector3.new(89, 18, -61),
	[44] = Vector3.new(89, 18, -48),
	[45] = Vector3.new(89, 18, -35),
	[46] = Vector3.new(89, 18, -22),
	[47] = Vector3.new(89, 18, -9),
	[48] = Vector3.new(89, 18, 4),
	[49] = Vector3.new(102, 18, -61),
	[50] = Vector3.new(102, 18, -48),
	[51] = Vector3.new(102, 18, -35),
	[52] = Vector3.new(102, 18, -22),
	[53] = Vector3.new(102, 18, -9),
	[54] = Vector3.new(102, 18, 4),
	[55] = Vector3.new(115, 18, -61),
	[56] = Vector3.new(115, 18, -48),
	[57] = Vector3.new(115, 18, -35),
	[58] = Vector3.new(115, 18, -22),
	[59] = Vector3.new(115, 18, -9),
	[60] = Vector3.new(115, 18, 4),
	[61] = Vector3.new(128, 18, -61),
	[62] = Vector3.new(128, 18, -48),
	[63] = Vector3.new(128, 18, -35),
	[64] = Vector3.new(128, 18, -22),
	[65] = Vector3.new(128, 18, -9),
	[66] = Vector3.new(128, 18, 4),
	[67] = Vector3.new(141, 18, -61),
	[68] = Vector3.new(141, 18, -48),
	[69] = Vector3.new(141, 18, -35),
	[70] = Vector3.new(141, 18, -22),
	[71] = Vector3.new(141, 18, -9),
	[72] = Vector3.new(141, 18, 4),
	[73] = Vector3.new(154, 18, -61),
	[74] = Vector3.new(154, 18, -48),
	[75] = Vector3.new(154, 18, -35),
	[76] = Vector3.new(154, 18, -22),
	[77] = Vector3.new(154, 18, -9),
	[78] = Vector3.new(154, 18, 4),
	[79] = Vector3.new(167, 18, -61),
	[80] = Vector3.new(167, 18, -48),
	[81] = Vector3.new(167, 18, -35),
	[82] = Vector3.new(167, 18, -22),
	[83] = Vector3.new(167, 18, -9),
	[84] = Vector3.new(167, 18, 4),
	[85] = Vector3.new(180, 18, -61),
	[86] = Vector3.new(180, 18, -48),
	[87] = Vector3.new(180, 18, -35),
	[88] = Vector3.new(180, 18, -22),
	[89] = Vector3.new(180, 18, -9),
	[90] = Vector3.new(180, 18, 4),
	[91] = Vector3.new(193, 18, -61),
	[92] = Vector3.new(193, 18, -48),
	[93] = Vector3.new(193, 18, -35),
	[94] = Vector3.new(193, 18, -22),
	[95] = Vector3.new(193, 18, -9),
	[96] = Vector3.new(193, 18, 4),
	[97] = Vector3.new(206, 18, -61),
	[98] = Vector3.new(206, 18, -48),
	[99] = Vector3.new(206, 18, -35),
	[100] = Vector3.new(206, 18, -22),
	[101] = Vector3.new(206, 18, -9),
	[102] = Vector3.new(206, 18, 4),
	[103] = Vector3.new(29, 18, -48),
	[104] = Vector3.new(29, 18, -35),
	[105] = Vector3.new(29, 18, -22),
	[106] = Vector3.new(29, 18, -9),
	[107] = Vector3.new(29, 18, 4),
	[108] = Vector3.new(29, 18, 17),
	[109] = Vector3.new(29, 18, 30),
	[110] = Vector3.new(29, 18, 43),
	[112] = Vector3.new(42, 18, -48),
	[113] = Vector3.new(42, 18, -35),
	[114] = Vector3.new(42, 18, -22),
	[115] = Vector3.new(42, 18, -9),
	[116] = Vector3.new(42, 18, 4),
	[117] = Vector3.new(42, 18, 17),
	[118] = Vector3.new(42, 18, 30),
	[119] = Vector3.new(42, 18, 43),
	[121] = Vector3.new(55, 18, -48),
	[122] = Vector3.new(55, 18, -35),
	[123] = Vector3.new(55, 18, -22),
	[124] = Vector3.new(55, 18, -9),
	[125] = Vector3.new(55, 18, 4),
	[126] = Vector3.new(55, 18, 17),
	[127] = Vector3.new(55, 18, 30),
	[128] = Vector3.new(55, 18, 43),
	[130] = Vector3.new(68, 18, -48),
	[131] = Vector3.new(68, 18, -35),
	[132] = Vector3.new(68, 18, -22),
	[133] = Vector3.new(68, 18, -9),
	[134] = Vector3.new(68, 18, 4),
	[135] = Vector3.new(68, 18, 17),
	[136] = Vector3.new(68, 18, 30),
	[137] = Vector3.new(68, 18, 43),
	[139] = Vector3.new(81, 18, -48),
	[140] = Vector3.new(81, 18, -35),
	[141] = Vector3.new(81, 18, -22),
	[142] = Vector3.new(81, 18, -9),
	[143] = Vector3.new(81, 18, 4),
	[144] = Vector3.new(82, 18, 8),
	[146] = Vector3.new(81, 18, 43),
	[147] = Vector3.new(81, 18, 56),
	[148] = Vector3.new(-132, 18, 4),
	[149] = Vector3.new(-132, 18, 17),
	[151] = Vector3.new(-132, 18, 43),
	[152] = Vector3.new(-132, 18, 56),
	[153] = Vector3.new(-119, 18, 4),
	[154] = Vector3.new(-119, 18, 17),
	[155] = Vector3.new(-119, 18, 30),
	[156] = Vector3.new(-119, 18, 43),
	[157] = Vector3.new(-119, 18, 56),
	[158] = Vector3.new(-106, 18, 4),
	[159] = Vector3.new(-106, 18, 17),
	[160] = Vector3.new(-106, 18, 30),
	[161] = Vector3.new(-106, 18, 43),
	[162] = Vector3.new(-106, 18, 56),
	[163] = Vector3.new(169, 18, 20),
	[164] = Vector3.new(169, 18, 33),
	[165] = Vector3.new(169, 18, 46),
	[166] = Vector3.new(169, 18, 59),
	[167] = Vector3.new(182, 18, 20),
	[168] = Vector3.new(182, 18, 33),
	[169] = Vector3.new(182, 18, 46),
	[171] = Vector3.new(195, 18, 20),
	[172] = Vector3.new(195, 18, 33),
	[173] = Vector3.new(195, 18, 46),
	[174] = Vector3.new(195, 18, 59),
	[176] = Vector3.new(92, 34, 36),
	[177] = Vector3.new(92, 34, 49),
	[178] = Vector3.new(92, 34, 62),
	[179] = Vector3.new(105, 34, 23),
	[180] = Vector3.new(105, 34, 36),
	[181] = Vector3.new(105, 34, 49),
	[182] = Vector3.new(105, 34, 62),
	[183] = Vector3.new(118, 34, 23),
	[184] = Vector3.new(118, 34, 36),
	[185] = Vector3.new(118, 34, 49),
	[186] = Vector3.new(118, 34, 62),
	[188] = Vector3.new(131, 34, 36),
	[189] = Vector3.new(131, 34, 49),
	[190] = Vector3.new(131, 34, 62),
	[192] = Vector3.new(144, 34, 36),
	[193] = Vector3.new(144, 34, 49),
	[194] = Vector3.new(144, 34, 62),
	[195] = Vector3.new(157, 34, 23),
	[196] = Vector3.new(157, 34, 36),
	[197] = Vector3.new(157, 34, 49),
	[198] = Vector3.new(157, 34, 62),
	[199] = Vector3.new(121, 2, 149),
	[200] = Vector3.new(121, 2, 162),
	[201] = Vector3.new(121, 2, 175),
	[202] = Vector3.new(121, 2, 188),
	[203] = Vector3.new(121, 2, 201),
	[204] = Vector3.new(121, 2, 214),
	[205] = Vector3.new(121, 2, 227),
	[206] = Vector3.new(121, 2, 240),
	[207] = Vector3.new(134, 2, 149),
	[208] = Vector3.new(134, 2, 162),
	[209] = Vector3.new(134, 2, 175),
	[210] = Vector3.new(134, 2, 188),
	[211] = Vector3.new(134, 2, 201),
	[212] = Vector3.new(134, 2, 214),
	[213] = Vector3.new(134, 2, 227),
	[214] = Vector3.new(134, 2, 240),
	[215] = Vector3.new(147, 2, 149),
	[216] = Vector3.new(147, 2, 162),
	[217] = Vector3.new(147, 2, 175),
	[218] = Vector3.new(147, 2, 188),
	[219] = Vector3.new(147, 2, 201),
	[220] = Vector3.new(147, 2, 214),
	[221] = Vector3.new(147, 2, 227),
	[222] = Vector3.new(147, 2, 240),
	[223] = Vector3.new(160, 2, 149),
	[224] = Vector3.new(160, 2, 162),
	[225] = Vector3.new(160, 2, 175),
	[226] = Vector3.new(160, 2, 188),
	[227] = Vector3.new(160, 2, 201),
	[228] = Vector3.new(160, 2, 214),
	[229] = Vector3.new(160, 2, 227),
	[230] = Vector3.new(160, 2, 240),
	[231] = Vector3.new(173, 2, 149),
	[232] = Vector3.new(173, 2, 162),
	[233] = Vector3.new(173, 2, 175),
	[234] = Vector3.new(173, 2, 188),
	[235] = Vector3.new(173, 2, 201),
	[236] = Vector3.new(173, 2, 214),
	[237] = Vector3.new(173, 2, 227),
	[238] = Vector3.new(173, 2, 240),
	[239] = Vector3.new(186, 2, 149),
	[240] = Vector3.new(186, 2, 162),
	[241] = Vector3.new(186, 2, 175),
	[242] = Vector3.new(186, 2, 188),
	[243] = Vector3.new(186, 2, 201),
	[244] = Vector3.new(186, 2, 214),
	[245] = Vector3.new(186, 2, 227),
	[246] = Vector3.new(186, 2, 240),
	[247] = Vector3.new(199, 2, 149),
	[248] = Vector3.new(199, 2, 162),
	[249] = Vector3.new(199, 2, 175),
	[250] = Vector3.new(199, 2, 188),
	[251] = Vector3.new(199, 2, 201),
	[252] = Vector3.new(199, 2, 214),
	[253] = Vector3.new(199, 2, 227),
	[254] = Vector3.new(199, 2, 240),
	[255] = Vector3.new(212, 2, 149),
	[256] = Vector3.new(212, 2, 162),
	[257] = Vector3.new(212, 2, 175),
	[258] = Vector3.new(212, 2, 188),
	[259] = Vector3.new(212, 2, 201),
	[260] = Vector3.new(212, 2, 214),
	[261] = Vector3.new(212, 2, 227),
	[262] = Vector3.new(212, 2, 240),
	[263] = Vector3.new(225, 2, 149),
	[264] = Vector3.new(225, 2, 162),
	[265] = Vector3.new(225, 2, 175),
	[266] = Vector3.new(225, 2, 188),
	[267] = Vector3.new(225, 2, 201),
	[268] = Vector3.new(225, 2, 214),
	[269] = Vector3.new(225, 2, 227),
	[270] = Vector3.new(225, 2, 240),
	[271] = Vector3.new(238, 2, 149),
	[272] = Vector3.new(238, 2, 162),
	[273] = Vector3.new(238, 2, 175),
	[274] = Vector3.new(238, 2, 188),
	[275] = Vector3.new(238, 2, 201),
	[276] = Vector3.new(238, 2, 214),
	[277] = Vector3.new(238, 2, 227),
	[278] = Vector3.new(238, 2, 240),
	[279] = Vector3.new(29, 2, 68),
	[280] = Vector3.new(29, 2, 81),
	[281] = Vector3.new(29, 2, 94),
	[282] = Vector3.new(29, 2, 107),
	[283] = Vector3.new(29, 2, 120),
	[284] = Vector3.new(42, 2, 68),
	[285] = Vector3.new(42, 2, 81),
	[286] = Vector3.new(42, 2, 94),
	[287] = Vector3.new(42, 2, 107),
	[288] = Vector3.new(42, 2, 120),
	[289] = Vector3.new(55, 2, 68),
	[290] = Vector3.new(55, 2, 81),
	[291] = Vector3.new(55, 2, 94),
	[292] = Vector3.new(55, 2, 107),
	[293] = Vector3.new(55, 2, 120),
	[294] = Vector3.new(68, 2, 68),
	[295] = Vector3.new(68, 2, 81),
	[296] = Vector3.new(68, 2, 94),
	[297] = Vector3.new(68, 2, 107),
	[298] = Vector3.new(68, 2, 120),
	[299] = Vector3.new(81, 2, 68),
	[300] = Vector3.new(81, 2, 81),
	[301] = Vector3.new(81, 2, 94),
	[302] = Vector3.new(81, 2, 107),
	[303] = Vector3.new(81, 2, 120),
	[304] = Vector3.new(94, 2, 68),
	[305] = Vector3.new(94, 2, 81),
	[306] = Vector3.new(94, 2, 94),
	[307] = Vector3.new(94, 2, 107),
	[308] = Vector3.new(94, 2, 120),
	[309] = Vector3.new(107, 2, 68),
	[310] = Vector3.new(107, 2, 81),
	[311] = Vector3.new(107, 2, 94),
	[312] = Vector3.new(107, 2, 107),
	[313] = Vector3.new(107, 2, 120),
	[314] = Vector3.new(120, 2, 68),
	[315] = Vector3.new(120, 2, 81),
	[316] = Vector3.new(120, 2, 94),
	[317] = Vector3.new(120, 2, 107),
	[318] = Vector3.new(120, 2, 120),
	[319] = Vector3.new(133, 2, 68),
	[320] = Vector3.new(133, 2, 81),
	[321] = Vector3.new(133, 2, 94),
	[322] = Vector3.new(133, 2, 107),
	[323] = Vector3.new(133, 2, 120),
	[324] = Vector3.new(146, 2, 68),
	[325] = Vector3.new(146, 2, 81),
	[326] = Vector3.new(146, 2, 94),
	[327] = Vector3.new(146, 2, 107),
	[328] = Vector3.new(146, 2, 120),
	[329] = Vector3.new(159, 2, 68),
	[330] = Vector3.new(159, 2, 81),
	[331] = Vector3.new(159, 2, 94),
	[332] = Vector3.new(159, 2, 107),
	[333] = Vector3.new(159, 2, 120),
	[334] = Vector3.new(172, 2, 68),
	[335] = Vector3.new(172, 2, 81),
	[336] = Vector3.new(172, 2, 94),
	[337] = Vector3.new(172, 2, 107),
	[338] = Vector3.new(172, 2, 120),
	[339] = Vector3.new(185, 2, 68),
	[340] = Vector3.new(185, 2, 81),
	[341] = Vector3.new(185, 2, 94),
	[342] = Vector3.new(185, 2, 107),
	[343] = Vector3.new(185, 2, 120),
	[344] = Vector3.new(198, 2, 68),
	[345] = Vector3.new(198, 2, 81),
	[346] = Vector3.new(198, 2, 94),
	[347] = Vector3.new(198, 2, 107),
	[348] = Vector3.new(198, 2, 120),
	[349] = Vector3.new(211, 2, 68),
	[350] = Vector3.new(211, 2, 81),
	[351] = Vector3.new(211, 2, 94),
	[352] = Vector3.new(211, 2, 107),
	[353] = Vector3.new(211, 2, 120),
	[354] = Vector3.new(224, 2, 68),
	[355] = Vector3.new(224, 2, 81),
	[356] = Vector3.new(224, 2, 94),
	[357] = Vector3.new(224, 2, 107),
	[358] = Vector3.new(224, 2, 120),
	[359] = Vector3.new(237, 2, 68),
	[360] = Vector3.new(237, 2, 81),
	[361] = Vector3.new(237, 2, 94),
	[362] = Vector3.new(237, 2, 107),
	[363] = Vector3.new(237, 2, 120),
	[364] = Vector3.new(272, 2, 82),
	[365] = Vector3.new(272, 2, 95),
	[366] = Vector3.new(272, 2, 108),
	[367] = Vector3.new(272, 2, 121),
	[368] = Vector3.new(285, 2, 82),
	[369] = Vector3.new(285, 2, 95),
	[370] = Vector3.new(285, 2, 108),
	[371] = Vector3.new(285, 2, 121),
	[372] = Vector3.new(298, 2, 82),
	[373] = Vector3.new(298, 2, 95),
	[374] = Vector3.new(298, 2, 108),
	[375] = Vector3.new(298, 2, 121),
	[376] = Vector3.new(311, 2, 82),
	[377] = Vector3.new(311, 2, 95),
	[378] = Vector3.new(311, 2, 108),
	[379] = Vector3.new(311, 2, 121),
	[380] = Vector3.new(324, 2, 82),
	[381] = Vector3.new(324, 2, 95),
	[382] = Vector3.new(324, 2, 108),
	[383] = Vector3.new(324, 2, 121),
	[384] = Vector3.new(337, 2, 82),
	[385] = Vector3.new(337, 2, 95),
	[386] = Vector3.new(337, 2, 108),
	[387] = Vector3.new(337, 2, 121),
	[388] = Vector3.new(287, 56, 63),
	[389] = Vector3.new(287, 56, 76),
	[390] = Vector3.new(287, 56, 89),
	[391] = Vector3.new(300, 56, 63),
	[392] = Vector3.new(300, 56, 76),
	[393] = Vector3.new(300, 56, 89),
	[394] = Vector3.new(313, 56, 63),
	[395] = Vector3.new(313, 56, 76),
	[396] = Vector3.new(313, 56, 89),
	[397] = Vector3.new(326, 56, 63),
	[398] = Vector3.new(326, 56, 76),
	[399] = Vector3.new(326, 56, 89),
	[400] = Vector3.new(-372, 66, -214),
	[401] = Vector3.new(-372, 66, -201),
	[402] = Vector3.new(-372, 66, -188),
	[403] = Vector3.new(-372, 66, -175),
	[404] = Vector3.new(-372, 66, -162),
	[405] = Vector3.new(-372, 66, -149),
	[406] = Vector3.new(-372, 66, -136),
	[407] = Vector3.new(-372, 66, -123),
	[408] = Vector3.new(-372, 66, -110),
	[409] = Vector3.new(-372, 66, -97),
	[410] = Vector3.new(-372, 66, -84),
	[411] = Vector3.new(-372, 66, -71),
	[412] = Vector3.new(-359, 66, -214),
	[413] = Vector3.new(-359, 66, -201),
	[414] = Vector3.new(-359, 66, -188),
	[415] = Vector3.new(-359, 66, -175),
	[416] = Vector3.new(-359, 66, -162),
	[417] = Vector3.new(-359, 66, -149),
	[418] = Vector3.new(-359, 66, -136),
	[419] = Vector3.new(-359, 66, -123),
	[420] = Vector3.new(-359, 66, -110),
	[421] = Vector3.new(-359, 66, -97),
	[422] = Vector3.new(-359, 66, -84),
	[423] = Vector3.new(-359, 66, -71),
	[424] = Vector3.new(-346, 66, -214),
	[425] = Vector3.new(-346, 66, -201),
	[426] = Vector3.new(-346, 66, -188),
	[427] = Vector3.new(-346, 66, -175),
	[428] = Vector3.new(-346, 66, -162),
	[429] = Vector3.new(-346, 66, -149),
	[430] = Vector3.new(-346, 66, -136),
	[431] = Vector3.new(-346, 66, -123),
	[432] = Vector3.new(-346, 66, -110),
	[433] = Vector3.new(-346, 66, -97),
	[434] = Vector3.new(-346, 66, -84),
	[435] = Vector3.new(-346, 66, -71),
	[436] = Vector3.new(-333, 66, -214),
	[437] = Vector3.new(-333, 66, -201),
	[438] = Vector3.new(-333, 66, -188),
	[439] = Vector3.new(-333, 66, -175),
	[440] = Vector3.new(-333, 66, -162),
	[441] = Vector3.new(-333, 66, -149),
	[442] = Vector3.new(-333, 66, -136),
	[443] = Vector3.new(-333, 66, -123),
	[444] = Vector3.new(-333, 66, -110),
	[445] = Vector3.new(-333, 66, -97),
	[446] = Vector3.new(-333, 66, -84),
	[447] = Vector3.new(-333, 66, -71),
	[448] = Vector3.new(-320, 66, -214),
	[449] = Vector3.new(-320, 66, -201),
	[450] = Vector3.new(-320, 66, -188),
	[451] = Vector3.new(-320, 66, -175),
	[452] = Vector3.new(-320, 66, -162),
	[453] = Vector3.new(-320, 66, -149),
	[454] = Vector3.new(-320, 66, -136),
	[455] = Vector3.new(-320, 66, -123),
	[456] = Vector3.new(-320, 66, -110),
	[457] = Vector3.new(-320, 66, -97),
	[458] = Vector3.new(-320, 66, -84),
	[459] = Vector3.new(-320, 66, -71),
	[460] = Vector3.new(-307, 66, -214),
	[461] = Vector3.new(-307, 66, -201),
	[462] = Vector3.new(-307, 66, -188),
	[463] = Vector3.new(-307, 66, -175),
	[464] = Vector3.new(-307, 66, -162),
	[465] = Vector3.new(-307, 66, -149),
	[466] = Vector3.new(-307, 66, -136),
	[467] = Vector3.new(-307, 66, -123),
	[468] = Vector3.new(-307, 66, -110),
	[469] = Vector3.new(-307, 66, -97),
	[470] = Vector3.new(-307, 66, -84),
	[471] = Vector3.new(-307, 66, -71),
	[472] = Vector3.new(-294, 66, -214),
	[473] = Vector3.new(-294, 66, -201),
	[474] = Vector3.new(-294, 66, -188),
	[475] = Vector3.new(-294, 66, -175),
	[476] = Vector3.new(-294, 66, -162),
	[477] = Vector3.new(-294, 66, -149),
	[478] = Vector3.new(-294, 66, -136),
	[479] = Vector3.new(-294, 66, -123),
	[480] = Vector3.new(-294, 66, -110),
	[481] = Vector3.new(-294, 66, -97),
	[482] = Vector3.new(-294, 66, -84),
	[483] = Vector3.new(-294, 66, -71),
	[484] = Vector3.new(-281, 66, -214),
	[485] = Vector3.new(-281, 66, -201),
	[486] = Vector3.new(-281, 66, -188),
	[487] = Vector3.new(-281, 66, -175),
	[488] = Vector3.new(-281, 66, -162),
	[489] = Vector3.new(-281, 66, -149),
	[490] = Vector3.new(-281, 66, -136),
	[491] = Vector3.new(-281, 66, -123),
	[492] = Vector3.new(-281, 66, -110),
	[493] = Vector3.new(-281, 66, -97),
	[494] = Vector3.new(-281, 66, -84),
	[495] = Vector3.new(-281, 66, -71),
	[496] = Vector3.new(-268, 66, -214),
	[497] = Vector3.new(-268, 66, -201),
	[498] = Vector3.new(-268, 66, -188),
	[499] = Vector3.new(-268, 66, -175),
	[500] = Vector3.new(-268, 66, -162),
	[501] = Vector3.new(-268, 66, -149),
	[502] = Vector3.new(-268, 66, -136),
	[503] = Vector3.new(-268, 66, -123),
	[504] = Vector3.new(-268, 66, -110),
	[505] = Vector3.new(-268, 66, -97),
	[506] = Vector3.new(-268, 66, -84),
	[507] = Vector3.new(-268, 66, -71),
	[509] = Vector3.new(-255, 66, -201),
	[510] = Vector3.new(-255, 66, -188),
	[511] = Vector3.new(-255, 66, -175),
	[512] = Vector3.new(-255, 66, -162),
	[514] = Vector3.new(-255, 66, -136),
	[515] = Vector3.new(-255, 66, -123),
	[516] = Vector3.new(-255, 66, -110),
	[517] = Vector3.new(-255, 66, -97),
	[518] = Vector3.new(-255, 66, -84),
	[519] = Vector3.new(-255, 66, -71),
	[520] = Vector3.new(-242, 66, -214),
	[521] = Vector3.new(-242, 66, -201),
	[522] = Vector3.new(-242, 66, -188),
	[523] = Vector3.new(-242, 66, -175),
	[524] = Vector3.new(-242, 66, -162),
	[525] = Vector3.new(-242, 66, -149),
	[526] = Vector3.new(-242, 66, -136),
	[527] = Vector3.new(-242, 66, -123),
	[528] = Vector3.new(-242, 66, -110),
	[529] = Vector3.new(-242, 66, -97),
	[530] = Vector3.new(-242, 66, -84),
	[531] = Vector3.new(-242, 66, -71),
	[532] = Vector3.new(-229, 66, -214),
	[533] = Vector3.new(-229, 66, -201),
	[534] = Vector3.new(-229, 66, -188),
	[535] = Vector3.new(-229, 66, -175),
	[536] = Vector3.new(-229, 66, -162),
	[537] = Vector3.new(-229, 66, -149),
	[538] = Vector3.new(-229, 66, -136),
	[539] = Vector3.new(-229, 66, -123),
	[540] = Vector3.new(-229, 66, -110),
	[541] = Vector3.new(-229, 66, -97),
	[542] = Vector3.new(-229, 66, -84),
	[543] = Vector3.new(-227, 66, -68),
	[544] = Vector3.new(-216, 66, -214),
	[545] = Vector3.new(-216, 66, -201),
	[546] = Vector3.new(-216, 66, -188),
	[547] = Vector3.new(-216, 66, -175),
	[548] = Vector3.new(-216, 66, -162),
	[549] = Vector3.new(-216, 66, -149),
	[550] = Vector3.new(-216, 66, -136),
	[551] = Vector3.new(-216, 66, -123),
	[552] = Vector3.new(-216, 66, -110),
	[553] = Vector3.new(-216, 66, -97),
	[554] = Vector3.new(-223, 66, -82),
	[555] = Vector3.new(-218, 66, -75),
	[556] = Vector3.new(-203, 66, -214),
	[557] = Vector3.new(-203, 66, -201),
	[558] = Vector3.new(-203, 66, -188),
	[559] = Vector3.new(-203, 66, -175),
	[560] = Vector3.new(-203, 66, -162),
	[561] = Vector3.new(-203, 66, -149),
	[562] = Vector3.new(-203, 66, -136),
	[563] = Vector3.new(-203, 66, -123),
	[564] = Vector3.new(-203, 66, -110),
	[565] = Vector3.new(-203, 66, -97),
	[566] = Vector3.new(-203, 66, -84),
	[568] = Vector3.new(-190, 66, -214),
	[569] = Vector3.new(-190, 66, -201),
	[570] = Vector3.new(-190, 66, -188),
	[571] = Vector3.new(-190, 66, -175),
	[572] = Vector3.new(-190, 66, -162),
	[573] = Vector3.new(-190, 66, -149),
	[574] = Vector3.new(-190, 66, -136),
	[575] = Vector3.new(-190, 66, -123),
	[576] = Vector3.new(-190, 66, -110),
	[577] = Vector3.new(-190, 66, -97),
	[578] = Vector3.new(-190, 66, -84),
	[579] = Vector3.new(-190, 66, -71),
	[580] = Vector3.new(-177, 66, -214),
	[581] = Vector3.new(-177, 66, -201),
	[582] = Vector3.new(-177, 66, -188),
	[583] = Vector3.new(-177, 66, -175),
	[584] = Vector3.new(-177, 66, -162),
	[585] = Vector3.new(-177, 66, -149),
	[586] = Vector3.new(-177, 66, -136),
	[587] = Vector3.new(-177, 66, -123),
	[588] = Vector3.new(-177, 66, -110),
	[589] = Vector3.new(-177, 66, -97),
	[590] = Vector3.new(-177, 66, -84),
	[591] = Vector3.new(-177, 66, -71),
	[592] = Vector3.new(-164, 66, -214),
	[593] = Vector3.new(-164, 66, -201),
	[594] = Vector3.new(-164, 66, -188),
	[595] = Vector3.new(-164, 66, -175),
	[596] = Vector3.new(-164, 66, -162),
	[597] = Vector3.new(-164, 66, -149),
	[598] = Vector3.new(-164, 66, -136),
	[599] = Vector3.new(-164, 66, -123),
	[600] = Vector3.new(-164, 66, -110),
	[601] = Vector3.new(-164, 66, -97),
	[602] = Vector3.new(-164, 66, -84),
	[603] = Vector3.new(-164, 66, -71),
	[604] = Vector3.new(-151, 66, -214),
	[605] = Vector3.new(-151, 66, -201),
	[606] = Vector3.new(-151, 66, -188),
	[607] = Vector3.new(-151, 66, -175),
	[608] = Vector3.new(-151, 66, -162),
	[609] = Vector3.new(-151, 66, -149),
	[610] = Vector3.new(-151, 66, -136),
	[611] = Vector3.new(-151, 66, -123),
	[612] = Vector3.new(-151, 66, -110),
	[613] = Vector3.new(-151, 66, -97),
	[614] = Vector3.new(-151, 66, -84),
	[615] = Vector3.new(-151, 66, -71),
	[616] = Vector3.new(-138, 66, -214),
	[617] = Vector3.new(-138, 66, -201),
	[618] = Vector3.new(-138, 66, -188),
	[619] = Vector3.new(-138, 66, -175),
	[620] = Vector3.new(-138, 66, -162),
	[621] = Vector3.new(-138, 66, -149),
	[622] = Vector3.new(-138, 66, -136),
	[623] = Vector3.new(-138, 66, -123),
	[624] = Vector3.new(-138, 66, -110),
	[625] = Vector3.new(-138, 66, -97),
	[626] = Vector3.new(-138, 66, -84),
	[627] = Vector3.new(-138, 66, -71),
	[628] = Vector3.new(-125, 66, -214),
	[629] = Vector3.new(-125, 66, -201),
	[630] = Vector3.new(-125, 66, -188),
	[631] = Vector3.new(-125, 66, -175),
	[632] = Vector3.new(-125, 66, -162),
	[633] = Vector3.new(-125, 66, -149),
	[634] = Vector3.new(-125, 66, -136),
	[635] = Vector3.new(-125, 66, -123),
	[637] = Vector3.new(-125, 66, -97),
	[638] = Vector3.new(-125, 66, -84),
	[640] = Vector3.new(108, 31, 137),
	[641] = Vector3.new(108, 31, 150),
	[642] = Vector3.new(108, 31, 163),
	[643] = Vector3.new(108, 31, 176),
	[644] = Vector3.new(108, 31, 189),
	[645] = Vector3.new(108, 31, 202),
	[646] = Vector3.new(108, 31, 215),
	[647] = Vector3.new(108, 31, 228),
	[648] = Vector3.new(108, 31, 241),
	[649] = Vector3.new(108, 31, 254),
	[650] = Vector3.new(121, 31, 137),
	[651] = Vector3.new(121, 31, 150),
	[652] = Vector3.new(121, 31, 163),
	[653] = Vector3.new(121, 31, 176),
	[654] = Vector3.new(121, 31, 189),
	[655] = Vector3.new(121, 31, 202),
	[656] = Vector3.new(121, 31, 215),
	[657] = Vector3.new(121, 31, 228),
	[658] = Vector3.new(121, 31, 241),
	[659] = Vector3.new(121, 31, 254),
	[660] = Vector3.new(134, 31, 137),
	[661] = Vector3.new(134, 31, 150),
	[662] = Vector3.new(134, 31, 163),
	[663] = Vector3.new(134, 31, 176),
	[664] = Vector3.new(134, 31, 189),
	[665] = Vector3.new(134, 31, 202),
	[666] = Vector3.new(134, 31, 215),
	[667] = Vector3.new(134, 31, 228),
	[668] = Vector3.new(134, 31, 241),
	[669] = Vector3.new(134, 31, 254),
	[670] = Vector3.new(147, 31, 137),
	[671] = Vector3.new(147, 31, 150),
	[672] = Vector3.new(147, 31, 163),
	[673] = Vector3.new(147, 31, 176),
	[674] = Vector3.new(147, 31, 189),
	[675] = Vector3.new(147, 31, 202),
	[676] = Vector3.new(147, 31, 215),
	[677] = Vector3.new(147, 31, 228),
	[678] = Vector3.new(147, 31, 241),
	[679] = Vector3.new(147, 31, 254),
	[680] = Vector3.new(160, 31, 137),
	[681] = Vector3.new(160, 31, 150),
	[682] = Vector3.new(160, 31, 163),
	[683] = Vector3.new(160, 31, 176),
	[684] = Vector3.new(160, 31, 189),
	[685] = Vector3.new(160, 31, 202),
	[686] = Vector3.new(160, 31, 215),
	[687] = Vector3.new(160, 31, 228),
	[688] = Vector3.new(160, 31, 241),
	[689] = Vector3.new(160, 31, 254),
	[690] = Vector3.new(173, 31, 137),
	[691] = Vector3.new(173, 31, 150),
	[692] = Vector3.new(173, 31, 163),
	[693] = Vector3.new(173, 31, 176),
	[694] = Vector3.new(173, 31, 189),
	[695] = Vector3.new(173, 31, 202),
	[696] = Vector3.new(173, 31, 215),
	[697] = Vector3.new(173, 31, 228),
	[698] = Vector3.new(173, 31, 241),
	[699] = Vector3.new(173, 31, 254),
	[700] = Vector3.new(186, 31, 137),
	[701] = Vector3.new(186, 31, 150),
	[702] = Vector3.new(186, 31, 163),
	[703] = Vector3.new(186, 31, 176),
	[704] = Vector3.new(186, 31, 189),
	[705] = Vector3.new(186, 31, 202),
	[706] = Vector3.new(186, 31, 215),
	[707] = Vector3.new(186, 31, 228),
	[708] = Vector3.new(186, 31, 241),
	[709] = Vector3.new(186, 31, 254),
	[710] = Vector3.new(199, 31, 137),
	[711] = Vector3.new(199, 31, 150),
	[712] = Vector3.new(199, 31, 163),
	[713] = Vector3.new(199, 31, 176),
	[714] = Vector3.new(199, 31, 189),
	[715] = Vector3.new(199, 31, 202),
	[716] = Vector3.new(199, 31, 215),
	[717] = Vector3.new(199, 31, 228),
	[718] = Vector3.new(199, 31, 241),
	[719] = Vector3.new(199, 31, 254),
	[720] = Vector3.new(212, 31, 137),
	[721] = Vector3.new(212, 31, 150),
	[722] = Vector3.new(212, 31, 163),
	[723] = Vector3.new(212, 31, 176),
	[724] = Vector3.new(212, 31, 189),
	[725] = Vector3.new(212, 31, 202),
	[726] = Vector3.new(212, 31, 215),
	[727] = Vector3.new(212, 31, 228),
	[728] = Vector3.new(212, 31, 241),
	[729] = Vector3.new(212, 31, 254),
	[730] = Vector3.new(225, 31, 137),
	[731] = Vector3.new(225, 31, 150),
	[732] = Vector3.new(225, 31, 163),
	[733] = Vector3.new(225, 31, 176),
	[734] = Vector3.new(225, 31, 189),
	[735] = Vector3.new(225, 31, 202),
	[736] = Vector3.new(225, 31, 215),
	[737] = Vector3.new(225, 31, 228),
	[738] = Vector3.new(225, 31, 241),
	[740] = Vector3.new(238, 31, 137),
	[741] = Vector3.new(238, 31, 150),
	[742] = Vector3.new(238, 31, 163),
	[743] = Vector3.new(238, 31, 176),
	[744] = Vector3.new(238, 31, 189),
	[745] = Vector3.new(238, 31, 202),
	[746] = Vector3.new(238, 31, 215),
	[747] = Vector3.new(238, 31, 228),
	[748] = Vector3.new(238, 31, 241),
	[750] = Vector3.new(251, 31, 137),
	[751] = Vector3.new(251, 31, 150),
	[752] = Vector3.new(251, 31, 163),
	[753] = Vector3.new(251, 31, 176),
	[754] = Vector3.new(251, 31, 189),
	[755] = Vector3.new(251, 31, 202),
	[756] = Vector3.new(251, 31, 215),
	[757] = Vector3.new(251, 31, 228),
	[758] = Vector3.new(251, 31, 241),
	[760] = Vector3.new(272, 31, 159),
	[761] = Vector3.new(272, 31, 172),
	[762] = Vector3.new(285, 31, 159),
	[763] = Vector3.new(285, 31, 172),
	[764] = Vector3.new(298, 31, 159),
	[765] = Vector3.new(298, 31, 172),
	[766] = Vector3.new(311, 31, 159),
	[767] = Vector3.new(311, 31, 172),
	[768] = Vector3.new(324, 31, 159),
	[769] = Vector3.new(324, 31, 172),
	[770] = Vector3.new(337, 31, 159),
	[771] = Vector3.new(337, 31, 172),
	[772] = Vector3.new(350, 31, 159),
	[773] = Vector3.new(350, 31, 172),
	[774] = Vector3.new(363, 31, 159),
	[775] = Vector3.new(363, 31, 172),
	[776] = Vector3.new(291, 49, 185),
	[777] = Vector3.new(291, 49, 198),
	[778] = Vector3.new(304, 49, 185),
	[779] = Vector3.new(304, 49, 198),
	[780] = Vector3.new(317, 49, 185),
	[781] = Vector3.new(317, 49, 198),
	[782] = Vector3.new(330, 49, 185),
	[783] = Vector3.new(330, 49, 198),
	[786] = Vector3.new(300, 59, 209),
	[787] = Vector3.new(300, 59, 222),
	[788] = Vector3.new(313, 59, 209),
	[789] = Vector3.new(313, 59, 222),
	[790] = Vector3.new(326, 59, 209),
	[791] = Vector3.new(326, 59, 222),
	[792] = Vector3.new(339, 59, 209),
	[793] = Vector3.new(339, 59, 222),
	[794] = Vector3.new(308, 71, 228),
	[795] = Vector3.new(308, 71, 241),
	[796] = Vector3.new(308, 71, 254),
	[797] = Vector3.new(321, 71, 228),
	[798] = Vector3.new(321, 71, 241),
	[799] = Vector3.new(321, 71, 254),
	[800] = Vector3.new(334, 71, 228),
	[802] = Vector3.new(334, 71, 254),
	[803] = Vector3.new(347, 71, 228),
	[804] = Vector3.new(347, 71, 241),
	[805] = Vector3.new(347, 71, 254),
	[806] = Vector3.new(-310, 69, 430),
	[807] = Vector3.new(-310, 69, 443),
	[808] = Vector3.new(-310, 69, 456),
	[809] = Vector3.new(-310, 69, 469),
	[810] = Vector3.new(-310, 69, 482),
	[811] = Vector3.new(-310, 69, 495),
	[812] = Vector3.new(-310, 69, 508),
	[813] = Vector3.new(-297, 69, 430),
	[814] = Vector3.new(-297, 69, 443),
	[815] = Vector3.new(-297, 69, 456),
	[816] = Vector3.new(-297, 69, 469),
	[817] = Vector3.new(-297, 69, 482),
	[818] = Vector3.new(-297, 69, 495),
	[819] = Vector3.new(-297, 69, 508),
	[820] = Vector3.new(-284, 69, 430),
	[821] = Vector3.new(-284, 69, 443),
	[822] = Vector3.new(-284, 69, 456),
	[823] = Vector3.new(-284, 69, 469),
	[824] = Vector3.new(-284, 69, 482),
	[825] = Vector3.new(-284, 69, 495),
	[826] = Vector3.new(-284, 69, 508),
	[827] = Vector3.new(-271, 69, 430),
	[828] = Vector3.new(-271, 69, 443),
	[829] = Vector3.new(-271, 69, 456),
	[830] = Vector3.new(-271, 69, 469),
	[831] = Vector3.new(-271, 69, 482),
	[832] = Vector3.new(-271, 69, 495),
	[833] = Vector3.new(-271, 69, 508),
	[834] = Vector3.new(-258, 69, 430),
	[835] = Vector3.new(-258, 69, 443),
	[836] = Vector3.new(-258, 69, 456),
	[837] = Vector3.new(-258, 69, 469),
	[838] = Vector3.new(-258, 69, 482),
	[839] = Vector3.new(-258, 69, 495),
	[840] = Vector3.new(-258, 69, 508),
	[841] = Vector3.new(-245, 69, 430),
	[842] = Vector3.new(-245, 69, 443),
	[843] = Vector3.new(-245, 69, 456),
	[844] = Vector3.new(-245, 69, 469),
	[845] = Vector3.new(-245, 69, 482),
	[846] = Vector3.new(-245, 69, 495),
	[847] = Vector3.new(-245, 69, 508),
	[848] = Vector3.new(-232, 69, 430),
	[849] = Vector3.new(-232, 69, 443),
	[850] = Vector3.new(-232, 69, 456),
	[851] = Vector3.new(-232, 69, 469),
	[852] = Vector3.new(-232, 69, 482),
	[853] = Vector3.new(-232, 69, 495),
	[854] = Vector3.new(-232, 69, 508),
	[855] = Vector3.new(-219, 69, 430),
	[856] = Vector3.new(-219, 69, 443),
	[857] = Vector3.new(-219, 69, 456),
	[858] = Vector3.new(-219, 69, 469),
	[859] = Vector3.new(-219, 69, 482),
	[860] = Vector3.new(-219, 69, 495),
	[861] = Vector3.new(-219, 69, 508),
	[862] = Vector3.new(-206, 69, 430),
	[863] = Vector3.new(-206, 69, 443),
	[864] = Vector3.new(-206, 69, 456),
	[865] = Vector3.new(-206, 69, 469),
	[866] = Vector3.new(-206, 69, 482),
	[867] = Vector3.new(-206, 69, 495),
	[868] = Vector3.new(-206, 69, 508),
	[869] = Vector3.new(-118, 2, 214),
	[870] = Vector3.new(-118, 2, 227),
	[871] = Vector3.new(-118, 2, 240),
	[872] = Vector3.new(-118, 2, 253),
	[873] = Vector3.new(-105, 2, 214),
	[874] = Vector3.new(-105, 2, 227),
	[875] = Vector3.new(-105, 2, 240),
	[876] = Vector3.new(-105, 2, 253),
	[877] = Vector3.new(-92, 2, 214),
	[878] = Vector3.new(-92, 2, 227),
	[879] = Vector3.new(-92, 2, 240),
	[880] = Vector3.new(-92, 2, 253),
	[881] = Vector3.new(-79, 2, 214),
	[882] = Vector3.new(-79, 2, 227),
	[883] = Vector3.new(-79, 2, 240),
	[884] = Vector3.new(-79, 2, 253),
	[885] = Vector3.new(-66, 2, 214),
	[886] = Vector3.new(-66, 2, 227),
	[887] = Vector3.new(-66, 2, 240),
	[888] = Vector3.new(-66, 2, 253),
	[889] = Vector3.new(-53, 2, 214),
	[890] = Vector3.new(-53, 2, 227),
	[891] = Vector3.new(-53, 2, 240),
	[892] = Vector3.new(-53, 2, 253),
	[893] = Vector3.new(-40, 2, 214),
	[894] = Vector3.new(-40, 2, 227),
	[895] = Vector3.new(-40, 2, 240),
	[896] = Vector3.new(-40, 2, 253),
	[897] = Vector3.new(-27, 2, 214),
	[898] = Vector3.new(-27, 2, 227),
	[899] = Vector3.new(-27, 2, 240),
	[900] = Vector3.new(-27, 2, 253),
	[901] = Vector3.new(-14, 2, 214),
	[902] = Vector3.new(-14, 2, 227),
	[903] = Vector3.new(-14, 2, 240),
	[904] = Vector3.new(-14, 2, 253),
	[905] = Vector3.new(-1, 2, 214),
	[906] = Vector3.new(-1, 2, 227),
	[907] = Vector3.new(-1, 2, 240),
	[908] = Vector3.new(-1, 2, 253),
	[909] = Vector3.new(12, 2, 214),
	[910] = Vector3.new(12, 2, 227),
	[911] = Vector3.new(12, 2, 240),
	[912] = Vector3.new(12, 2, 253),
	[913] = Vector3.new(25, 2, 214),
	[914] = Vector3.new(25, 2, 227),
	[915] = Vector3.new(25, 2, 240),
	[916] = Vector3.new(25, 2, 253),
	[917] = Vector3.new(38, 2, 214),
	[918] = Vector3.new(38, 2, 227),
	[919] = Vector3.new(38, 2, 240),
	[920] = Vector3.new(38, 2, 253),
	[921] = Vector3.new(51, 2, 214),
	[922] = Vector3.new(51, 2, 227),
	[923] = Vector3.new(51, 2, 240),
	[924] = Vector3.new(51, 2, 253),
	[925] = Vector3.new(20, 174, -241),
	[929] = Vector3.new(20, 174, -189),
	[930] = Vector3.new(20, 174, -176),
	[931] = Vector3.new(20, 174, -163),
	[932] = Vector3.new(20, 174, -150),
	[933] = Vector3.new(20, 174, -137),
	[934] = Vector3.new(20, 174, -124),
	[935] = Vector3.new(20, 174, -111),
	[936] = Vector3.new(33, 174, -241),
	[937] = Vector3.new(33, 174, -228),
	[938] = Vector3.new(33, 174, -215),
	[939] = Vector3.new(33, 174, -202),
	[940] = Vector3.new(33, 174, -189),
	[941] = Vector3.new(33, 174, -176),
	[942] = Vector3.new(33, 174, -163),
	[943] = Vector3.new(33, 174, -150),
	[944] = Vector3.new(33, 174, -137),
	[945] = Vector3.new(33, 174, -124),
	[946] = Vector3.new(33, 174, -111),
	[947] = Vector3.new(46, 174, -241),
	[948] = Vector3.new(46, 174, -228),
	[949] = Vector3.new(46, 174, -215),
	[950] = Vector3.new(46, 174, -202),
	[951] = Vector3.new(46, 174, -189),
	[952] = Vector3.new(46, 174, -176),
	[953] = Vector3.new(46, 174, -163),
	[954] = Vector3.new(46, 174, -150),
	[955] = Vector3.new(46, 174, -137),
	[956] = Vector3.new(46, 174, -124),
	[957] = Vector3.new(46, 174, -111),
	[958] = Vector3.new(59, 174, -241),
	[959] = Vector3.new(59, 174, -228),
	[960] = Vector3.new(59, 174, -215),
	[961] = Vector3.new(59, 174, -202),
	[962] = Vector3.new(59, 174, -189),
	[963] = Vector3.new(59, 174, -176),
	[964] = Vector3.new(59, 174, -163),
	[965] = Vector3.new(59, 174, -150),
	[966] = Vector3.new(59, 174, -137),
	[967] = Vector3.new(59, 174, -124),
	[968] = Vector3.new(59, 174, -111),
	[969] = Vector3.new(72, 174, -241),
	[970] = Vector3.new(72, 174, -228),
	[971] = Vector3.new(72, 174, -215),
	[972] = Vector3.new(72, 174, -202),
	[973] = Vector3.new(72, 174, -189),
	[974] = Vector3.new(72, 174, -176),
	[975] = Vector3.new(72, 174, -163),
	[976] = Vector3.new(72, 174, -150),
	[977] = Vector3.new(72, 174, -137),
	[978] = Vector3.new(72, 174, -124),
	[979] = Vector3.new(72, 174, -111),
	[980] = Vector3.new(85, 174, -241),
	[981] = Vector3.new(85, 174, -228),
	[982] = Vector3.new(85, 174, -215),
	[983] = Vector3.new(85, 174, -202),
	[984] = Vector3.new(85, 174, -189),
	[985] = Vector3.new(85, 174, -176),
	[986] = Vector3.new(85, 174, -163),
	[987] = Vector3.new(85, 174, -150),
	[988] = Vector3.new(85, 174, -137),
	[989] = Vector3.new(85, 174, -124),
	[990] = Vector3.new(85, 174, -111),
	[991] = Vector3.new(98, 174, -241),
	[992] = Vector3.new(98, 174, -228),
	[993] = Vector3.new(98, 174, -215),
	[994] = Vector3.new(98, 174, -202),
	[995] = Vector3.new(98, 174, -189),
	[996] = Vector3.new(98, 174, -176),
	[997] = Vector3.new(98, 174, -163),
	[998] = Vector3.new(98, 174, -150),
	[999] = Vector3.new(98, 174, -137),
	[1000] = Vector3.new(98, 174, -124),
	[1001] = Vector3.new(98, 174, -111),
	[1003] = Vector3.new(111, 174, -228),
	[1004] = Vector3.new(111, 174, -215),
	[1005] = Vector3.new(111, 174, -202),
	[1006] = Vector3.new(111, 174, -189),
	[1007] = Vector3.new(111, 174, -176),
	[1008] = Vector3.new(111, 174, -163),
	[1009] = Vector3.new(111, 174, -150),
	[1010] = Vector3.new(111, 174, -137),
	[1011] = Vector3.new(111, 174, -124),
	[1012] = Vector3.new(111, 174, -111),
	[1015] = Vector3.new(124, 174, -215),
	[1016] = Vector3.new(124, 174, -202),
	[1017] = Vector3.new(124, 174, -189),
	[1018] = Vector3.new(124, 174, -176),
	[1019] = Vector3.new(124, 174, -163),
	[1020] = Vector3.new(124, 174, -150),
	[1021] = Vector3.new(124, 174, -137),
	[1022] = Vector3.new(124, 174, -124),
	[1023] = Vector3.new(124, 174, -111),
	[1027] = Vector3.new(-44, 174, -129),
	[1028] = Vector3.new(-44, 174, -116),
	[1029] = Vector3.new(-44, 174, -103),
	[1030] = Vector3.new(-31, 174, -168),
	[1031] = Vector3.new(-31, 174, -155),
	[1032] = Vector3.new(-31, 174, -142),
	[1033] = Vector3.new(-31, 174, -129),
	[1034] = Vector3.new(-31, 174, -116),
	[1035] = Vector3.new(-31, 174, -103),
	[1036] = Vector3.new(-18, 174, -168),
	[1037] = Vector3.new(-18, 174, -155),
	[1038] = Vector3.new(-18, 174, -142),
	[1039] = Vector3.new(-18, 174, -129),
	[1040] = Vector3.new(-18, 174, -116),
	[1041] = Vector3.new(-18, 174, -103),
	[1048] = Vector3.new(-50, 230, -591),
	[1049] = Vector3.new(-50, 230, -578),
	[1050] = Vector3.new(-50, 230, -565),
	[1051] = Vector3.new(-50, 230, -552),
	[1052] = Vector3.new(-50, 230, -539),
	[1053] = Vector3.new(-50, 230, -526),
	[1054] = Vector3.new(-50, 230, -513),
	[1055] = Vector3.new(-50, 230, -500),
	[1056] = Vector3.new(-50, 230, -487),
	[1057] = Vector3.new(-50, 230, -474),
	[1058] = Vector3.new(-50, 230, -461),
	[1059] = Vector3.new(-37, 230, -591),
	[1060] = Vector3.new(-37, 230, -578),
	[1061] = Vector3.new(-37, 230, -565),
	[1062] = Vector3.new(-37, 230, -552),
	[1063] = Vector3.new(-37, 230, -539),
	[1064] = Vector3.new(-37, 230, -526),
	[1065] = Vector3.new(-37, 230, -513),
	[1066] = Vector3.new(-37, 230, -500),
	[1067] = Vector3.new(-37, 230, -487),
	[1068] = Vector3.new(-37, 230, -474),
	[1069] = Vector3.new(-37, 230, -461),
	[1070] = Vector3.new(-24, 230, -591),
	[1071] = Vector3.new(-24, 230, -578),
	[1072] = Vector3.new(-24, 230, -565),
	[1073] = Vector3.new(-24, 230, -552),
	[1074] = Vector3.new(-24, 230, -539),
	[1075] = Vector3.new(-24, 230, -526),
	[1076] = Vector3.new(-24, 230, -513),
	[1077] = Vector3.new(-24, 230, -500),
	[1078] = Vector3.new(-24, 230, -487),
	[1079] = Vector3.new(-24, 230, -474),
	[1080] = Vector3.new(-24, 230, -461),
	[1081] = Vector3.new(-11, 230, -591),
	[1082] = Vector3.new(-11, 230, -578),
	[1083] = Vector3.new(-11, 230, -565),
	[1084] = Vector3.new(-11, 230, -552),
	[1085] = Vector3.new(-11, 230, -539),
	[1086] = Vector3.new(-11, 230, -526),
	[1087] = Vector3.new(-11, 230, -513),
	[1088] = Vector3.new(-11, 230, -500),
	[1089] = Vector3.new(-11, 230, -487),
	[1090] = Vector3.new(-11, 230, -474),
	[1091] = Vector3.new(-11, 230, -461),
	[1092] = Vector3.new(2, 230, -591),
	[1093] = Vector3.new(2, 230, -578),
	[1094] = Vector3.new(2, 230, -565),
	[1095] = Vector3.new(2, 230, -552),
	[1096] = Vector3.new(2, 230, -539),
	[1097] = Vector3.new(2, 230, -526),
	[1098] = Vector3.new(2, 230, -513),
	[1099] = Vector3.new(2, 230, -500),
	[1100] = Vector3.new(2, 230, -487),
	[1101] = Vector3.new(2, 230, -474),
	[1102] = Vector3.new(2, 230, -461),
	[1110] = Vector3.new(15, 230, -500),
	[1111] = Vector3.new(15, 230, -487),
	[1112] = Vector3.new(15, 230, -474),
	[1113] = Vector3.new(15, 230, -461),
	[1121] = Vector3.new(28, 230, -500),
	[1122] = Vector3.new(28, 230, -487),
	[1123] = Vector3.new(28, 230, -474),
	[1124] = Vector3.new(28, 230, -461),
	[1132] = Vector3.new(41, 230, -500),
	[1133] = Vector3.new(41, 230, -487),
	[1134] = Vector3.new(41, 230, -474),
	[1135] = Vector3.new(41, 230, -461),
	[1143] = Vector3.new(54, 230, -500),
	[1144] = Vector3.new(54, 230, -487),
	[1145] = Vector3.new(54, 230, -474),
	[1146] = Vector3.new(54, 230, -461),
	[1147] = Vector3.new(67, 230, -591),
	[1148] = Vector3.new(67, 230, -578),
	[1149] = Vector3.new(67, 230, -565),
	[1150] = Vector3.new(67, 230, -552),
	[1151] = Vector3.new(67, 230, -539),
	[1152] = Vector3.new(67, 230, -526),
	[1153] = Vector3.new(67, 230, -513),
	[1154] = Vector3.new(67, 230, -500),
	[1155] = Vector3.new(67, 230, -487),
	[1156] = Vector3.new(67, 230, -474),
	[1157] = Vector3.new(67, 230, -461),
	[1158] = Vector3.new(80, 230, -591),
	[1159] = Vector3.new(80, 230, -578),
	[1160] = Vector3.new(80, 230, -565),
	[1161] = Vector3.new(80, 230, -552),
	[1162] = Vector3.new(80, 230, -539),
	[1163] = Vector3.new(80, 230, -526),
	[1164] = Vector3.new(80, 230, -513),
	[1165] = Vector3.new(80, 230, -500),
	[1166] = Vector3.new(80, 230, -487),
	[1167] = Vector3.new(80, 230, -474),
	[1168] = Vector3.new(80, 230, -461),
	[1169] = Vector3.new(93, 230, -591),
	[1170] = Vector3.new(93, 230, -578),
	[1171] = Vector3.new(93, 230, -565),
	[1172] = Vector3.new(93, 230, -552),
	[1173] = Vector3.new(93, 230, -539),
	[1174] = Vector3.new(93, 230, -526),
	[1175] = Vector3.new(93, 230, -513),
	[1176] = Vector3.new(93, 230, -500),
	[1177] = Vector3.new(93, 230, -487),
	[1178] = Vector3.new(93, 230, -474),
	[1179] = Vector3.new(93, 230, -461),
	[1180] = Vector3.new(106, 230, -591),
	[1181] = Vector3.new(106, 230, -578),
	[1182] = Vector3.new(106, 230, -565),
	[1183] = Vector3.new(106, 230, -552),
	[1184] = Vector3.new(106, 230, -539),
	[1185] = Vector3.new(106, 230, -526),
	[1186] = Vector3.new(106, 230, -513),
	[1187] = Vector3.new(106, 230, -500),
	[1188] = Vector3.new(106, 230, -487),
	[1189] = Vector3.new(106, 230, -474),
	[1190] = Vector3.new(106, 230, -461),
	[1191] = Vector3.new(119, 230, -591),
	[1192] = Vector3.new(119, 230, -578),
	[1193] = Vector3.new(119, 230, -565),
	[1194] = Vector3.new(119, 230, -552),
	[1195] = Vector3.new(119, 230, -539),
	[1196] = Vector3.new(119, 230, -526),
	[1197] = Vector3.new(119, 230, -513),
	[1198] = Vector3.new(119, 230, -500),
	[1199] = Vector3.new(119, 230, -487),
	[1200] = Vector3.new(119, 230, -474),
	[1201] = Vector3.new(119, 230, -461),
	[1202] = Vector3.new(-157, 1, 71),
	[1203] = Vector3.new(-157, 1, 84),
	[1204] = Vector3.new(-157, 1, 97),
	[1205] = Vector3.new(-157, 1, 110),
	[1206] = Vector3.new(-157, 1, 123),
	[1207] = Vector3.new(-157, 1, 136),
	[1208] = Vector3.new(-157, 1, 149),
	[1209] = Vector3.new(-157, 1, 162),
	[1210] = Vector3.new(-157, 1, 175),
	[1211] = Vector3.new(-157, 1, 188),
	[1213] = Vector3.new(-144, 1, 71),
	[1214] = Vector3.new(-144, 1, 84),
	[1215] = Vector3.new(-144, 1, 97),
	[1216] = Vector3.new(-144, 1, 110),
	[1217] = Vector3.new(-144, 1, 123),
	[1218] = Vector3.new(-144, 1, 136),
	[1219] = Vector3.new(-144, 1, 149),
	[1220] = Vector3.new(-144, 1, 162),
	[1221] = Vector3.new(-144, 1, 175),
	[1222] = Vector3.new(-144, 1, 188),
	[1223] = Vector3.new(-144, 1, 201),
	[1224] = Vector3.new(-131, 1, 71),
	[1225] = Vector3.new(-131, 1, 84),
	[1226] = Vector3.new(-131, 1, 97),
	[1227] = Vector3.new(-131, 1, 110),
	[1228] = Vector3.new(-131, 1, 123),
	[1231] = Vector3.new(-131, 1, 162),
	[1232] = Vector3.new(-131, 1, 175),
	[1233] = Vector3.new(-131, 1, 188),
	[1234] = Vector3.new(-131, 1, 201),
	[1235] = Vector3.new(-118, 1, 71),
	[1236] = Vector3.new(-118, 1, 84),
	[1237] = Vector3.new(-118, 1, 97),
	[1238] = Vector3.new(-118, 1, 110),
	[1239] = Vector3.new(-118, 1, 123),
	[1240] = Vector3.new(-118, 1, 136),
	[1241] = Vector3.new(-118, 1, 149),
	[1242] = Vector3.new(-118, 1, 162),
	[1243] = Vector3.new(-118, 1, 175),
	[1244] = Vector3.new(-118, 1, 188),
	[1245] = Vector3.new(-118, 1, 201),
	[1246] = Vector3.new(-105, 1, 71),
	[1247] = Vector3.new(-105, 1, 84),
	[1248] = Vector3.new(-105, 1, 97),
	[1249] = Vector3.new(-105, 1, 110),
	[1250] = Vector3.new(-105, 1, 123),
	[1251] = Vector3.new(-105, 1, 136),
	[1252] = Vector3.new(-105, 1, 149),
	[1253] = Vector3.new(-105, 1, 162),
	[1254] = Vector3.new(-105, 1, 175),
	[1255] = Vector3.new(-105, 1, 188),
	[1256] = Vector3.new(-105, 1, 201),
	[1257] = Vector3.new(-92, 1, 71),
	[1258] = Vector3.new(-92, 1, 84),
	[1259] = Vector3.new(-92, 1, 97),
	[1260] = Vector3.new(-92, 1, 110),
	[1261] = Vector3.new(-92, 1, 123),
	[1262] = Vector3.new(-92, 1, 136),
	[1263] = Vector3.new(-92, 1, 149),
	[1264] = Vector3.new(-92, 1, 162),
	[1265] = Vector3.new(-92, 1, 175),
	[1266] = Vector3.new(-92, 1, 188),
	[1267] = Vector3.new(-92, 1, 201),
	[1268] = Vector3.new(-79, 1, 71),
	[1269] = Vector3.new(-79, 1, 84),
	[1270] = Vector3.new(-79, 1, 97),
	[1271] = Vector3.new(-79, 1, 110),
	[1272] = Vector3.new(-79, 1, 123),
	[1273] = Vector3.new(-79, 1, 136),
	[1274] = Vector3.new(-79, 1, 149),
	[1275] = Vector3.new(-79, 1, 162),
	[1276] = Vector3.new(-79, 1, 175),
	[1277] = Vector3.new(-79, 1, 188),
	[1278] = Vector3.new(-79, 1, 201),
	[1279] = Vector3.new(-66, 1, 71),
	[1280] = Vector3.new(-66, 1, 84),
	[1281] = Vector3.new(-66, 1, 97),
	[1282] = Vector3.new(-66, 1, 110),
	[1283] = Vector3.new(-66, 1, 123),
	[1284] = Vector3.new(-66, 1, 136),
	[1285] = Vector3.new(-66, 1, 149),
	[1286] = Vector3.new(-66, 1, 162),
	[1287] = Vector3.new(-66, 1, 175),
	[1288] = Vector3.new(-66, 1, 188),
	[1289] = Vector3.new(-66, 1, 201),
	[1290] = Vector3.new(-53, 1, 71),
	[1291] = Vector3.new(-53, 1, 84),
	[1292] = Vector3.new(-53, 1, 97),
	[1294] = Vector3.new(-53, 1, 123),
	[1295] = Vector3.new(-53, 1, 136),
	[1296] = Vector3.new(-53, 1, 149),
	[1297] = Vector3.new(-53, 1, 162),
	[1298] = Vector3.new(-53, 1, 175),
	[1299] = Vector3.new(-53, 1, 188),
	[1300] = Vector3.new(-53, 1, 201),
	[1301] = Vector3.new(-40, 1, 71),
	[1302] = Vector3.new(-40, 1, 84),
	[1303] = Vector3.new(-40, 1, 97),
	[1304] = Vector3.new(-40, 1, 110),
	[1305] = Vector3.new(-40, 1, 123),
	[1306] = Vector3.new(-40, 1, 136),
	[1307] = Vector3.new(-40, 1, 149),
	[1308] = Vector3.new(-40, 1, 162),
	[1309] = Vector3.new(-40, 1, 175),
	[1310] = Vector3.new(-40, 1, 188),
	[1311] = Vector3.new(-40, 1, 201),
	[1312] = Vector3.new(-27, 1, 71),
	[1313] = Vector3.new(-27, 1, 84),
	[1314] = Vector3.new(-27, 1, 97),
	[1315] = Vector3.new(-27, 1, 110),
	[1316] = Vector3.new(-27, 1, 123),
	[1317] = Vector3.new(-27, 1, 136),
	[1318] = Vector3.new(-27, 1, 149),
	[1319] = Vector3.new(-27, 1, 162),
	[1320] = Vector3.new(-27, 1, 175),
	[1321] = Vector3.new(-27, 1, 188),
	[1322] = Vector3.new(-27, 1, 201),
	[1323] = Vector3.new(-535, 121, 470),
	[1324] = Vector3.new(-535, 121, 483),
	[1325] = Vector3.new(-535, 121, 496),
	[1326] = Vector3.new(-535, 121, 509),
	[1327] = Vector3.new(-535, 121, 522),
	[1328] = Vector3.new(-535, 121, 535),
	[1329] = Vector3.new(-535, 121, 548),
	[1330] = Vector3.new(-535, 121, 561),
	[1331] = Vector3.new(-535, 121, 574),
	[1332] = Vector3.new(-535, 121, 587),
	[1333] = Vector3.new(-535, 121, 600),
	[1334] = Vector3.new(-522, 121, 470),
	[1335] = Vector3.new(-522, 121, 483),
	[1336] = Vector3.new(-522, 121, 496),
	[1337] = Vector3.new(-522, 121, 509),
	[1338] = Vector3.new(-522, 121, 522),
	[1339] = Vector3.new(-522, 121, 535),
	[1340] = Vector3.new(-522, 121, 548),
	[1341] = Vector3.new(-522, 121, 561),
	[1342] = Vector3.new(-522, 121, 574),
	[1343] = Vector3.new(-522, 121, 587),
	[1344] = Vector3.new(-522, 121, 600),
	[1345] = Vector3.new(-509, 121, 470),
	[1346] = Vector3.new(-509, 121, 483),
	[1347] = Vector3.new(-509, 121, 496),
	[1348] = Vector3.new(-509, 121, 509),
	[1349] = Vector3.new(-509, 121, 522),
	[1350] = Vector3.new(-509, 121, 535),
	[1351] = Vector3.new(-509, 121, 548),
	[1352] = Vector3.new(-509, 121, 561),
	[1353] = Vector3.new(-509, 121, 574),
	[1354] = Vector3.new(-509, 121, 587),
	[1355] = Vector3.new(-509, 121, 600),
	[1356] = Vector3.new(-496, 121, 470),
	[1357] = Vector3.new(-496, 121, 483),
	[1358] = Vector3.new(-496, 121, 496),
	[1359] = Vector3.new(-496, 121, 509),
	[1360] = Vector3.new(-496, 121, 522),
	[1361] = Vector3.new(-496, 121, 535),
	[1362] = Vector3.new(-496, 121, 548),
	[1363] = Vector3.new(-496, 121, 561),
	[1364] = Vector3.new(-496, 121, 574),
	[1365] = Vector3.new(-496, 121, 587),
	[1366] = Vector3.new(-496, 121, 600),
	[1367] = Vector3.new(-483, 121, 470),
	[1368] = Vector3.new(-483, 121, 483),
	[1369] = Vector3.new(-483, 121, 496),
	[1370] = Vector3.new(-483, 121, 509),
	[1371] = Vector3.new(-483, 121, 522),
	[1372] = Vector3.new(-483, 121, 535),
	[1373] = Vector3.new(-483, 121, 548),
	[1374] = Vector3.new(-483, 121, 561),
	[1375] = Vector3.new(-483, 121, 574),
	[1376] = Vector3.new(-483, 121, 587),
	[1377] = Vector3.new(-483, 121, 600),
	[1378] = Vector3.new(-470, 121, 470),
	[1379] = Vector3.new(-470, 121, 483),
	[1380] = Vector3.new(-470, 121, 496),
	[1381] = Vector3.new(-470, 121, 509),
	[1382] = Vector3.new(-470, 121, 522),
	[1383] = Vector3.new(-470, 121, 535),
	[1384] = Vector3.new(-470, 121, 548),
	[1385] = Vector3.new(-470, 121, 561),
	[1386] = Vector3.new(-470, 121, 574),
	[1387] = Vector3.new(-470, 121, 587),
	[1388] = Vector3.new(-470, 121, 600),
	[1389] = Vector3.new(-457, 121, 470),
	[1390] = Vector3.new(-457, 121, 483),
	[1391] = Vector3.new(-457, 121, 496),
	[1392] = Vector3.new(-457, 121, 509),
	[1393] = Vector3.new(-457, 121, 522),
	[1394] = Vector3.new(-457, 121, 535),
	[1395] = Vector3.new(-457, 121, 548),
	[1396] = Vector3.new(-457, 121, 561),
	[1397] = Vector3.new(-457, 121, 574),
	[1398] = Vector3.new(-457, 121, 587),
	[1399] = Vector3.new(-457, 121, 600),
	[1400] = Vector3.new(-444, 121, 470),
	[1401] = Vector3.new(-444, 121, 483),
	[1402] = Vector3.new(-444, 121, 496),
	[1403] = Vector3.new(-444, 121, 509),
	[1404] = Vector3.new(-444, 121, 522),
	[1405] = Vector3.new(-444, 121, 535),
	[1406] = Vector3.new(-444, 121, 548),
	[1407] = Vector3.new(-444, 121, 561),
	[1408] = Vector3.new(-444, 121, 574),
	[1409] = Vector3.new(-444, 121, 587),
	[1410] = Vector3.new(-444, 121, 600),
	[1411] = Vector3.new(-544, 136, 369),
	[1412] = Vector3.new(-544, 136, 382),
	[1413] = Vector3.new(-544, 136, 395),
	[1414] = Vector3.new(-544, 136, 408),
	[1415] = Vector3.new(-544, 136, 421),
	[1416] = Vector3.new(-544, 136, 434),
	[1417] = Vector3.new(-544, 136, 447),
	[1418] = Vector3.new(-544, 136, 460),
	[1419] = Vector3.new(-531, 136, 369),
	[1420] = Vector3.new(-531, 136, 382),
	[1421] = Vector3.new(-531, 136, 395),
	[1422] = Vector3.new(-531, 136, 408),
	[1423] = Vector3.new(-531, 136, 421),
	[1424] = Vector3.new(-531, 136, 434),
	[1425] = Vector3.new(-531, 136, 447),
	[1426] = Vector3.new(-531, 136, 460),
	[1427] = Vector3.new(-518, 136, 369),
	[1428] = Vector3.new(-518, 136, 382),
	[1429] = Vector3.new(-518, 136, 395),
	[1430] = Vector3.new(-518, 136, 408),
	[1431] = Vector3.new(-518, 136, 421),
	[1432] = Vector3.new(-518, 136, 434),
	[1433] = Vector3.new(-518, 136, 447),
	[1434] = Vector3.new(-518, 136, 460),
	[1435] = Vector3.new(-505, 136, 369),
	[1437] = Vector3.new(-505, 136, 395),
	[1438] = Vector3.new(-505, 136, 408),
	[1439] = Vector3.new(-505, 136, 421),
	[1442] = Vector3.new(-505, 136, 460),
	[1443] = Vector3.new(-492, 136, 369),
	[1444] = Vector3.new(-492, 136, 382),
	[1445] = Vector3.new(-492, 136, 395),
	[1448] = Vector3.new(-492, 136, 434),
	[1449] = Vector3.new(-492, 136, 447),
	[1450] = Vector3.new(-492, 136, 460),
	[1451] = Vector3.new(-479, 136, 369),
	[1452] = Vector3.new(-479, 136, 382),
	[1453] = Vector3.new(-479, 136, 395),
	[1456] = Vector3.new(-479, 136, 434),
	[1457] = Vector3.new(-479, 136, 447),
	[1458] = Vector3.new(-479, 136, 460),
	[1459] = Vector3.new(-466, 136, 369),
	[1460] = Vector3.new(-466, 136, 382),
	[1461] = Vector3.new(-466, 136, 395),
	[1462] = Vector3.new(-466, 136, 408),
	[1463] = Vector3.new(-466, 136, 421),
	[1464] = Vector3.new(-466, 136, 434),
	[1465] = Vector3.new(-466, 136, 447),
	[1466] = Vector3.new(-466, 136, 460),
	[1467] = Vector3.new(-453, 136, 369),
	[1468] = Vector3.new(-453, 136, 382),
	[1469] = Vector3.new(-453, 136, 395),
	[1470] = Vector3.new(-453, 136, 408),
	[1471] = Vector3.new(-453, 136, 421),
	[1472] = Vector3.new(-453, 136, 434),
	[1473] = Vector3.new(-453, 136, 447),
	[1474] = Vector3.new(-453, 136, 460),
	[1475] = Vector3.new(-440, 136, 369),
	[1476] = Vector3.new(-440, 136, 382),
	[1477] = Vector3.new(-440, 136, 395),
	[1478] = Vector3.new(-440, 136, 408),
	[1479] = Vector3.new(-440, 136, 421),
	[1480] = Vector3.new(-440, 136, 434),
	[1481] = Vector3.new(-440, 136, 447),
	[1482] = Vector3.new(-440, 136, 460),
	[1483] = Vector3.new(-372, 66, -252),
	[1484] = Vector3.new(-372, 66, -239),
	[1485] = Vector3.new(-372, 66, -226),
	[1486] = Vector3.new(-359, 66, -252),
	[1487] = Vector3.new(-359, 66, -239),
	[1488] = Vector3.new(-359, 66, -226),
	[1489] = Vector3.new(-346, 66, -252),
	[1490] = Vector3.new(-346, 66, -239),
	[1491] = Vector3.new(-346, 66, -226),
	[1492] = Vector3.new(-333, 66, -252),
	[1493] = Vector3.new(-333, 66, -239),
	[1494] = Vector3.new(-333, 66, -226),
	[1495] = Vector3.new(-320, 66, -252),
	[1496] = Vector3.new(-320, 66, -239),
	[1497] = Vector3.new(-320, 66, -226),
	[1498] = Vector3.new(-307, 66, -252),
	[1499] = Vector3.new(-307, 66, -239),
	[1500] = Vector3.new(-307, 66, -226),
	[1501] = Vector3.new(-294, 66, -252),
	[1502] = Vector3.new(-294, 66, -239),
	[1503] = Vector3.new(-294, 66, -226),
	[1504] = Vector3.new(-281, 66, -252),
	[1505] = Vector3.new(-281, 66, -239),
	[1506] = Vector3.new(-281, 66, -226),
	[1507] = Vector3.new(-268, 66, -252),
	[1508] = Vector3.new(-268, 66, -239),
	[1509] = Vector3.new(-268, 66, -226),
	[1510] = Vector3.new(-255, 66, -252),
	[1511] = Vector3.new(-255, 66, -239),
	[1512] = Vector3.new(-255, 66, -226),
	[1513] = Vector3.new(-242, 66, -252),
	[1514] = Vector3.new(-242, 66, -239),
	[1515] = Vector3.new(-242, 66, -226),
	[1517] = Vector3.new(-435, 66, -48),
	[1518] = Vector3.new(-435, 66, -35),
	[1519] = Vector3.new(-435, 66, -22),
	[1520] = Vector3.new(-435, 66, -9),
	[1521] = Vector3.new(-435, 66, 4),
	[1522] = Vector3.new(-435, 66, 17),
	[1523] = Vector3.new(-435, 66, 30),
	[1526] = Vector3.new(-422, 66, -61),
	[1527] = Vector3.new(-422, 66, -48),
	[1528] = Vector3.new(-422, 66, -35),
	[1529] = Vector3.new(-422, 66, -22),
	[1530] = Vector3.new(-422, 66, -9),
	[1531] = Vector3.new(-422, 66, 4),
	[1532] = Vector3.new(-422, 66, 17),
	[1533] = Vector3.new(-422, 66, 30),
	[1534] = Vector3.new(-422, 66, 43),
	[1536] = Vector3.new(-409, 66, -61),
	[1537] = Vector3.new(-409, 66, -48),
	[1538] = Vector3.new(-409, 66, -35),
	[1539] = Vector3.new(-409, 66, -22),
	[1540] = Vector3.new(-409, 66, -9),
	[1541] = Vector3.new(-409, 66, 4),
	[1542] = Vector3.new(-409, 66, 17),
	[1543] = Vector3.new(-409, 66, 30),
	[1544] = Vector3.new(-409, 66, 43),
	[1545] = Vector3.new(-409, 66, 56),
	[1546] = Vector3.new(-396, 66, -61),
	[1547] = Vector3.new(-396, 66, -48),
	[1548] = Vector3.new(-396, 66, -35),
	[1549] = Vector3.new(-396, 66, -22),
	[1550] = Vector3.new(-396, 66, -9),
	[1551] = Vector3.new(-396, 66, 4),
	[1552] = Vector3.new(-396, 66, 17),
	[1553] = Vector3.new(-396, 66, 30),
	[1554] = Vector3.new(-396, 66, 43),
	[1555] = Vector3.new(-396, 66, 56),
	[1556] = Vector3.new(-383, 66, -61),
	[1557] = Vector3.new(-383, 66, -48),
	[1558] = Vector3.new(-383, 66, -35),
	[1559] = Vector3.new(-383, 66, -22),
	[1560] = Vector3.new(-383, 66, -9),
	[1561] = Vector3.new(-383, 66, 4),
	[1562] = Vector3.new(-383, 66, 17),
	[1563] = Vector3.new(-383, 66, 30),
	[1564] = Vector3.new(-383, 66, 43),
	[1565] = Vector3.new(-383, 66, 56),
	[1566] = Vector3.new(-474, 66, -110),
	[1567] = Vector3.new(-474, 66, -97),
	[1568] = Vector3.new(-474, 66, -84),
	[1569] = Vector3.new(-461, 66, -110),
	[1570] = Vector3.new(-461, 66, -97),
	[1571] = Vector3.new(-461, 66, -84),
	[1573] = Vector3.new(-448, 66, -97),
	[1574] = Vector3.new(-448, 66, -84),
	[1576] = Vector3.new(-435, 66, -97),
	[1577] = Vector3.new(-435, 66, -84),
	[1580] = Vector3.new(-422, 66, -84),
	[1583] = Vector3.new(-409, 66, -84),
	[1585] = Vector3.new(-396, 66, -97),
	[1586] = Vector3.new(-396, 66, -84),
	[1587] = Vector3.new(-383, 66, -110),
	[1588] = Vector3.new(-383, 66, -97),
	[1589] = Vector3.new(-383, 66, -84),
	[1590] = Vector3.new(-474, 88, -129),
	[1591] = Vector3.new(-474, 88, -116),
	[1592] = Vector3.new(-461, 88, -129),
	[1593] = Vector3.new(-461, 88, -116),
	[1594] = Vector3.new(-448, 88, -129),
	[1595] = Vector3.new(-448, 88, -116),
	[1596] = Vector3.new(-435, 88, -129),
	[1597] = Vector3.new(-435, 88, -116),
	[1598] = Vector3.new(-422, 88, -129),
	[1599] = Vector3.new(-422, 88, -116),
	[1600] = Vector3.new(-409, 88, -129),
	[1601] = Vector3.new(-409, 88, -116),
	[1602] = Vector3.new(-396, 88, -129),
	[1603] = Vector3.new(-396, 88, -116),
	[1604] = Vector3.new(-383, 88, -129),
	[1605] = Vector3.new(-383, 88, -116),
	[1606] = Vector3.new(-396, 88, -245),
	[1607] = Vector3.new(-396, 88, -232),
	[1608] = Vector3.new(-396, 88, -219),
	[1609] = Vector3.new(-396, 88, -206),
	[1610] = Vector3.new(-396, 88, -193),
	[1611] = Vector3.new(-396, 88, -180),
	[1612] = Vector3.new(-396, 88, -167),
	[1613] = Vector3.new(-396, 88, -154),
	[1614] = Vector3.new(-396, 88, -141),
	[1615] = Vector3.new(-383, 88, -245),
	[1616] = Vector3.new(-383, 88, -232),
	[1617] = Vector3.new(-383, 88, -219),
	[1618] = Vector3.new(-383, 88, -206),
	[1619] = Vector3.new(-383, 88, -193),
	[1620] = Vector3.new(-383, 88, -180),
	[1621] = Vector3.new(-383, 88, -167),
	[1622] = Vector3.new(-383, 88, -154),
	[1623] = Vector3.new(-383, 88, -141),
	[1624] = Vector3.new(-472, 102, -247),
	[1625] = Vector3.new(-472, 102, -234),
	[1626] = Vector3.new(-472, 102, -221),
	[1627] = Vector3.new(-472, 102, -208),
	[1628] = Vector3.new(-459, 102, -247),
	[1629] = Vector3.new(-459, 102, -234),
	[1630] = Vector3.new(-459, 102, -221),
	[1631] = Vector3.new(-459, 102, -208),
	[1632] = Vector3.new(-446, 102, -247),
	[1633] = Vector3.new(-446, 102, -234),
	[1634] = Vector3.new(-446, 102, -221),
	[1635] = Vector3.new(-446, 102, -208),
	[1636] = Vector3.new(-470, 109, -188),
	[1637] = Vector3.new(-470, 109, -175),
	[1638] = Vector3.new(-470, 109, -162),
	[1639] = Vector3.new(-470, 109, -149),
	[1640] = Vector3.new(-470, 109, -136),
	[1641] = Vector3.new(-457, 109, -188),
	[1644] = Vector3.new(-457, 109, -149),
	[1645] = Vector3.new(-457, 109, -136),
	[1646] = Vector3.new(-444, 109, -188),
	[1649] = Vector3.new(-444, 109, -149),
	[1650] = Vector3.new(-444, 109, -136),
	[1651] = Vector3.new(-431, 109, -188),
	[1652] = Vector3.new(-431, 109, -175),
	[1655] = Vector3.new(-431, 109, -136),
	[1656] = Vector3.new(-418, 109, -188),
	[1657] = Vector3.new(-418, 109, -175),
	[1658] = Vector3.new(-418, 109, -162),
	[1659] = Vector3.new(-418, 109, -149),
	[1660] = Vector3.new(-418, 109, -136),
	[1661] = Vector3.new(-405, 109, -188),
	[1662] = Vector3.new(-405, 109, -175),
	[1663] = Vector3.new(-405, 109, -162),
	[1664] = Vector3.new(-405, 109, -149),
	[1665] = Vector3.new(-405, 109, -136),
	[1667] = Vector3.new(-531, 66, -10),
	[1668] = Vector3.new(-531, 66, 3),
	[1669] = Vector3.new(-531, 66, 16),
	[1671] = Vector3.new(-518, 66, -23),
	[1675] = Vector3.new(-518, 66, 29),
	[1676] = Vector3.new(-505, 66, -23),
	[1680] = Vector3.new(-505, 66, 29),
	[1681] = Vector3.new(-492, 66, -23),
	[1682] = Vector3.new(-492, 66, -10),
	[1683] = Vector3.new(-492, 66, 3),
	[1684] = Vector3.new(-492, 66, 16),
	[1685] = Vector3.new(-492, 66, 29),
	[1686] = Vector3.new(-479, 66, -23),
	[1687] = Vector3.new(-479, 66, -10),
	[1688] = Vector3.new(-479, 66, 3),
	[1689] = Vector3.new(-479, 66, 16),
	[1690] = Vector3.new(-479, 66, 29),
	[1691] = Vector3.new(-466, 66, -23),
	[1692] = Vector3.new(-466, 66, -10),
	[1693] = Vector3.new(-466, 66, 3),
	[1694] = Vector3.new(-466, 66, 16),
	[1695] = Vector3.new(-466, 66, 29),
	[1696] = Vector3.new(197, 66, -247),
	[1697] = Vector3.new(197, 66, -234),
	[1698] = Vector3.new(197, 66, -221),
	[1699] = Vector3.new(197, 66, -208),
	[1700] = Vector3.new(197, 66, -195),
	[1701] = Vector3.new(197, 66, -182),
	[1702] = Vector3.new(197, 66, -169),
	[1703] = Vector3.new(210, 66, -247),
	[1704] = Vector3.new(210, 66, -234),
	[1705] = Vector3.new(210, 66, -221),
	[1706] = Vector3.new(210, 66, -208),
	[1707] = Vector3.new(210, 66, -195),
	[1708] = Vector3.new(210, 66, -182),
	[1709] = Vector3.new(210, 66, -169),
	[1710] = Vector3.new(223, 66, -247),
	[1711] = Vector3.new(223, 66, -234),
	[1712] = Vector3.new(223, 66, -221),
	[1713] = Vector3.new(223, 66, -208),
	[1714] = Vector3.new(223, 66, -195),
	[1715] = Vector3.new(223, 66, -182),
	[1716] = Vector3.new(223, 66, -169),
	[1717] = Vector3.new(236, 66, -247),
	[1718] = Vector3.new(236, 66, -234),
	[1719] = Vector3.new(236, 66, -221),
	[1720] = Vector3.new(236, 66, -208),
	[1721] = Vector3.new(236, 66, -195),
	[1722] = Vector3.new(236, 66, -182),
	[1723] = Vector3.new(236, 66, -169),
	[1724] = Vector3.new(249, 66, -247),
	[1725] = Vector3.new(249, 66, -234),
	[1726] = Vector3.new(249, 66, -221),
	[1727] = Vector3.new(249, 66, -208),
	[1728] = Vector3.new(249, 66, -195),
	[1729] = Vector3.new(249, 66, -182),
	[1730] = Vector3.new(249, 66, -169),
	[1731] = Vector3.new(262, 66, -247),
	[1732] = Vector3.new(262, 66, -234),
	[1733] = Vector3.new(262, 66, -221),
	[1734] = Vector3.new(262, 66, -208),
	[1735] = Vector3.new(262, 66, -195),
	[1736] = Vector3.new(262, 66, -182),
	[1737] = Vector3.new(262, 66, -169),
	[1738] = Vector3.new(275, 66, -247),
	[1739] = Vector3.new(275, 66, -234),
	[1740] = Vector3.new(275, 66, -221),
	[1741] = Vector3.new(275, 66, -208),
	[1742] = Vector3.new(275, 66, -195),
	[1743] = Vector3.new(275, 66, -182),
	[1744] = Vector3.new(275, 66, -169),
	[1745] = Vector3.new(288, 66, -247),
	[1746] = Vector3.new(288, 66, -234),
	[1747] = Vector3.new(288, 66, -221),
	[1748] = Vector3.new(288, 66, -208),
	[1749] = Vector3.new(288, 66, -195),
	[1750] = Vector3.new(288, 66, -182),
	[1751] = Vector3.new(288, 66, -169),
	[1752] = Vector3.new(301, 66, -247),
	[1753] = Vector3.new(301, 66, -234),
	[1754] = Vector3.new(301, 66, -221),
	[1755] = Vector3.new(301, 66, -208),
	[1756] = Vector3.new(301, 66, -195),
	[1757] = Vector3.new(301, 66, -182),
	[1758] = Vector3.new(301, 66, -169),
	[1759] = Vector3.new(314, 66, -247),
	[1760] = Vector3.new(314, 66, -234),
	[1761] = Vector3.new(314, 66, -221),
	[1762] = Vector3.new(314, 66, -208),
	[1763] = Vector3.new(314, 66, -195),
	[1764] = Vector3.new(314, 66, -182),
	[1765] = Vector3.new(314, 66, -169),
	[1766] = Vector3.new(130, 66, -139),
	[1767] = Vector3.new(130, 66, -126),
	[1768] = Vector3.new(130, 66, -113),
	[1769] = Vector3.new(130, 66, -100),
	[1770] = Vector3.new(130, 66, -87),
	[1771] = Vector3.new(143, 66, -139),
	[1772] = Vector3.new(143, 66, -126),
	[1773] = Vector3.new(143, 66, -113),
	[1774] = Vector3.new(143, 66, -100),
	[1775] = Vector3.new(143, 66, -87),
	[1776] = Vector3.new(156, 66, -139),
	[1777] = Vector3.new(156, 66, -126),
	[1778] = Vector3.new(156, 66, -113),
	[1779] = Vector3.new(156, 66, -100),
	[1780] = Vector3.new(156, 66, -87),
	[1781] = Vector3.new(169, 66, -139),
	[1782] = Vector3.new(169, 66, -126),
	[1783] = Vector3.new(169, 66, -113),
	[1784] = Vector3.new(169, 66, -100),
	[1785] = Vector3.new(169, 66, -87),
	[1786] = Vector3.new(182, 66, -139),
	[1787] = Vector3.new(182, 66, -126),
	[1788] = Vector3.new(182, 66, -113),
	[1789] = Vector3.new(182, 66, -100),
	[1790] = Vector3.new(182, 66, -87),
	[1792] = Vector3.new(195, 66, -126),
	[1793] = Vector3.new(195, 66, -113),
	[1794] = Vector3.new(195, 66, -100),
	[1795] = Vector3.new(195, 66, -87),
	[1797] = Vector3.new(208, 66, -126),
	[1798] = Vector3.new(208, 66, -113),
	[1799] = Vector3.new(208, 66, -100),
	[1800] = Vector3.new(208, 66, -87),
	[1801] = Vector3.new(221, 66, -139),
	[1802] = Vector3.new(221, 66, -126),
	[1803] = Vector3.new(221, 66, -113),
	[1804] = Vector3.new(221, 66, -100),
	[1805] = Vector3.new(221, 66, -87),
	[1806] = Vector3.new(234, 66, -139),
	[1807] = Vector3.new(234, 66, -126),
	[1808] = Vector3.new(234, 66, -113),
	[1809] = Vector3.new(234, 66, -100),
	[1810] = Vector3.new(234, 66, -87),
	[1811] = Vector3.new(247, 66, -139),
	[1812] = Vector3.new(247, 66, -126),
	[1813] = Vector3.new(247, 66, -113),
	[1814] = Vector3.new(247, 66, -100),
	[1815] = Vector3.new(247, 66, -87),
	[1816] = Vector3.new(260, 66, -139),
	[1817] = Vector3.new(260, 66, -126),
	[1818] = Vector3.new(260, 66, -113),
	[1819] = Vector3.new(260, 66, -100),
	[1820] = Vector3.new(260, 66, -87),
	[1821] = Vector3.new(273, 66, -139),
	[1822] = Vector3.new(273, 66, -126),
	[1823] = Vector3.new(273, 66, -113),
	[1824] = Vector3.new(273, 66, -100),
	[1825] = Vector3.new(273, 66, -87),
	[1826] = Vector3.new(286, 66, -139),
	[1827] = Vector3.new(286, 66, -126),
	[1828] = Vector3.new(286, 66, -113),
	[1829] = Vector3.new(286, 66, -100),
	[1830] = Vector3.new(286, 66, -87),
	[1831] = Vector3.new(-389, 18, 90),
	[1832] = Vector3.new(-389, 18, 103),
	[1833] = Vector3.new(-389, 18, 116),
	[1838] = Vector3.new(-376, 18, 90),
	[1839] = Vector3.new(-376, 18, 103),
	[1840] = Vector3.new(-376, 18, 116),
	[1841] = Vector3.new(-376, 18, 129),
	[1842] = Vector3.new(-376, 18, 142),
	[1843] = Vector3.new(-376, 18, 155),
	[1844] = Vector3.new(-376, 18, 168),
	[1845] = Vector3.new(-363, 18, 90),
	[1846] = Vector3.new(-363, 18, 103),
	[1847] = Vector3.new(-363, 18, 116),
	[1848] = Vector3.new(-363, 18, 129),
	[1849] = Vector3.new(-363, 18, 142),
	[1850] = Vector3.new(-363, 18, 155),
	[1851] = Vector3.new(-363, 18, 168),
	[1852] = Vector3.new(-350, 18, 90),
	[1853] = Vector3.new(-350, 18, 103),
	[1854] = Vector3.new(-350, 18, 116),
	[1855] = Vector3.new(-350, 18, 129),
	[1856] = Vector3.new(-350, 18, 142),
	[1857] = Vector3.new(-350, 18, 155),
	[1858] = Vector3.new(-350, 18, 168),
	[1859] = Vector3.new(-337, 18, 90),
	[1860] = Vector3.new(-337, 18, 103),
	[1861] = Vector3.new(-337, 18, 116),
	[1862] = Vector3.new(-337, 18, 129),
	[1863] = Vector3.new(-337, 18, 142),
	[1864] = Vector3.new(-337, 18, 155),
	[1865] = Vector3.new(-337, 18, 168),
	[1866] = Vector3.new(-324, 18, 90),
	[1867] = Vector3.new(-324, 18, 103),
	[1868] = Vector3.new(-324, 18, 116),
	[1869] = Vector3.new(-324, 18, 129),
	[1870] = Vector3.new(-324, 18, 142),
	[1871] = Vector3.new(-324, 18, 155),
	[1872] = Vector3.new(-324, 18, 168),
	[1873] = Vector3.new(-311, 18, 90),
	[1874] = Vector3.new(-311, 18, 103),
	[1875] = Vector3.new(-311, 18, 116),
	[1876] = Vector3.new(-311, 18, 129),
	[1877] = Vector3.new(-311, 18, 142),
	[1878] = Vector3.new(-311, 18, 155),
	[1879] = Vector3.new(-311, 18, 168),
	[1880] = Vector3.new(-298, 18, 90),
	[1881] = Vector3.new(-298, 18, 103),
	[1882] = Vector3.new(-298, 18, 116),
	[1883] = Vector3.new(-298, 18, 129),
	[1884] = Vector3.new(-298, 18, 142),
	[1885] = Vector3.new(-298, 18, 155),
	[1886] = Vector3.new(-298, 18, 168),
	[1887] = Vector3.new(-285, 18, 90),
	[1888] = Vector3.new(-285, 18, 103),
	[1889] = Vector3.new(-285, 18, 116),
	[1890] = Vector3.new(-285, 18, 129),
	[1891] = Vector3.new(-285, 18, 142),
	[1892] = Vector3.new(-285, 18, 155),
	[1893] = Vector3.new(-285, 18, 168),
	[1894] = Vector3.new(-272, 18, 90),
	[1895] = Vector3.new(-272, 18, 103),
	[1896] = Vector3.new(-272, 18, 116),
	[1897] = Vector3.new(-272, 18, 129),
	[1898] = Vector3.new(-272, 18, 142),
	[1899] = Vector3.new(-272, 18, 155),
	[1900] = Vector3.new(-272, 18, 168),
	[1906] = Vector3.new(-379, 18, 188),
	[1907] = Vector3.new(-379, 18, 201),
	[1908] = Vector3.new(-379, 18, 214),
	[1909] = Vector3.new(-379, 18, 227),
	[1910] = Vector3.new(-379, 18, 240),
	[1911] = Vector3.new(-366, 18, 188),
	[1912] = Vector3.new(-366, 18, 201),
	[1913] = Vector3.new(-366, 18, 214),
	[1914] = Vector3.new(-366, 18, 227),
	[1915] = Vector3.new(-366, 18, 240),
	[1916] = Vector3.new(-353, 18, 188),
	[1917] = Vector3.new(-353, 18, 201),
	[1918] = Vector3.new(-353, 18, 214),
	[1919] = Vector3.new(-353, 18, 227),
	[1920] = Vector3.new(-353, 18, 240),
	[1921] = Vector3.new(-340, 18, 188),
	[1922] = Vector3.new(-340, 18, 201),
	[1923] = Vector3.new(-340, 18, 214),
	[1924] = Vector3.new(-340, 18, 227),
	[1925] = Vector3.new(-340, 18, 240),
	[1926] = Vector3.new(-327, 18, 188),
	[1927] = Vector3.new(-327, 18, 201),
	[1928] = Vector3.new(-327, 18, 214),
	[1929] = Vector3.new(-327, 18, 227),
	[1930] = Vector3.new(-327, 18, 240),
	[1931] = Vector3.new(-314, 18, 188),
	[1932] = Vector3.new(-314, 18, 201),
	[1933] = Vector3.new(-314, 18, 214),
	[1934] = Vector3.new(-314, 18, 227),
	[1935] = Vector3.new(-314, 18, 240),
	[1936] = Vector3.new(-423, 44, 264),
	[1937] = Vector3.new(-423, 44, 277),
	[1938] = Vector3.new(-423, 44, 290),
	[1939] = Vector3.new(-423, 44, 303),
	[1940] = Vector3.new(-410, 44, 264),
	[1943] = Vector3.new(-410, 44, 303),
	[1944] = Vector3.new(-397, 44, 264),
	[1945] = Vector3.new(-397, 44, 277),
	[1946] = Vector3.new(-397, 44, 290),
	[1947] = Vector3.new(-397, 44, 303),
	[1948] = Vector3.new(-384, 44, 264),
	[1949] = Vector3.new(-384, 44, 277),
	[1950] = Vector3.new(-384, 44, 290),
	[1951] = Vector3.new(-384, 44, 303),
	[1952] = Vector3.new(-371, 44, 264),
	[1953] = Vector3.new(-371, 44, 277),
	[1954] = Vector3.new(-371, 44, 290),
	[1955] = Vector3.new(-371, 44, 303),
	[1956] = Vector3.new(-358, 44, 264),
	[1957] = Vector3.new(-358, 44, 277),
	[1958] = Vector3.new(-358, 44, 290),
	[1959] = Vector3.new(-358, 44, 303),
	[1961] = Vector3.new(-345, 44, 277),
	[1962] = Vector3.new(-345, 44, 290),
	[1963] = Vector3.new(-345, 44, 303),
	[1965] = Vector3.new(-332, 44, 277),
	[1966] = Vector3.new(-332, 44, 290),
	[1967] = Vector3.new(-332, 44, 303),
	[1969] = Vector3.new(-319, 44, 277),
	[1970] = Vector3.new(-319, 44, 290),
	[1971] = Vector3.new(-319, 44, 303),
	[1973] = Vector3.new(-306, 44, 277),
	[1974] = Vector3.new(-306, 44, 290),
	[1975] = Vector3.new(-306, 44, 303),
	[1977] = Vector3.new(-293, 44, 277),
	[1978] = Vector3.new(-293, 44, 290),
	[1979] = Vector3.new(-293, 44, 303),
	[1980] = Vector3.new(-385, 18, 317),
	[1981] = Vector3.new(-385, 18, 330),
	[1982] = Vector3.new(-372, 18, 317),
	[1984] = Vector3.new(-359, 18, 317),
	[1985] = Vector3.new(-359, 18, 330),
	[1986] = Vector3.new(-346, 18, 317),
	[1987] = Vector3.new(-346, 18, 330),
	[1988] = Vector3.new(-333, 18, 317),
	[1989] = Vector3.new(-333, 18, 330),
	[1990] = Vector3.new(-320, 18, 317),
	[1991] = Vector3.new(-320, 18, 330),
	[1992] = Vector3.new(-307, 18, 317),
	[1993] = Vector3.new(-307, 18, 330),
	[1994] = Vector3.new(-294, 18, 317),
	[1995] = Vector3.new(-294, 18, 330),
	[1996] = Vector3.new(-281, 18, 317),
	[1997] = Vector3.new(-281, 18, 330),
	[1998] = Vector3.new(-382, 66, 175),
	[1999] = Vector3.new(-382, 66, 188),
	[2005] = Vector3.new(-369, 66, 175),
	[2006] = Vector3.new(-369, 66, 188),
	[2010] = Vector3.new(-369, 66, 240),
	[2011] = Vector3.new(-369, 66, 253),
	[2012] = Vector3.new(-356, 66, 175),
	[2013] = Vector3.new(-356, 66, 188),
	[2017] = Vector3.new(-356, 66, 240),
	[2018] = Vector3.new(-356, 66, 253),
	[2019] = Vector3.new(-343, 66, 175),
	[2020] = Vector3.new(-343, 66, 188),
	[2021] = Vector3.new(-343, 66, 201),
	[2022] = Vector3.new(-343, 66, 214),
	[2023] = Vector3.new(-343, 66, 227),
	[2024] = Vector3.new(-343, 66, 240),
	[2026] = Vector3.new(-330, 66, 175),
	[2027] = Vector3.new(-330, 66, 188),
	[2028] = Vector3.new(-330, 66, 201),
	[2029] = Vector3.new(-330, 66, 214),
	[2030] = Vector3.new(-330, 66, 227),
	[2031] = Vector3.new(-330, 66, 240),
	[2033] = Vector3.new(-317, 66, 175),
	[2034] = Vector3.new(-317, 66, 188),
	[2035] = Vector3.new(-317, 66, 201),
	[2036] = Vector3.new(-317, 66, 214),
	[2037] = Vector3.new(-317, 66, 227),
	[2038] = Vector3.new(-316, 66, 237),
	[2039] = Vector3.new(-317, 66, 253),
	[2040] = Vector3.new(-304, 66, 175),
	[2041] = Vector3.new(-304, 66, 188),
	[2042] = Vector3.new(-304, 66, 201),
	[2043] = Vector3.new(-304, 66, 214),
	[2044] = Vector3.new(-304, 66, 227),
	[2045] = Vector3.new(-304, 66, 240),
	[2046] = Vector3.new(-304, 66, 253),
	[2047] = Vector3.new(-379, 48, 359),
	[2048] = Vector3.new(-379, 48, 372),
	[2049] = Vector3.new(-379, 48, 385),
	[2050] = Vector3.new(-379, 48, 398),
	[2051] = Vector3.new(-366, 48, 359),
	[2052] = Vector3.new(-366, 48, 372),
	[2053] = Vector3.new(-366, 48, 385),
	[2054] = Vector3.new(-366, 48, 398),
	[2055] = Vector3.new(-353, 48, 359),
	[2056] = Vector3.new(-353, 48, 372),
	[2057] = Vector3.new(-353, 48, 385),
	[2059] = Vector3.new(-340, 48, 359),
	[2060] = Vector3.new(-340, 48, 372),
	[2061] = Vector3.new(-340, 48, 385),
	[2062] = Vector3.new(-340, 48, 398),
	[2063] = Vector3.new(-327, 48, 359),
	[2064] = Vector3.new(-327, 48, 372),
	[2065] = Vector3.new(-327, 48, 385),
	[2066] = Vector3.new(-327, 48, 398),
	[2067] = Vector3.new(-314, 48, 359),
	[2068] = Vector3.new(-314, 48, 372),
	[2069] = Vector3.new(-314, 48, 385),
	[2070] = Vector3.new(-314, 48, 398),
	[2071] = Vector3.new(-301, 48, 359),
	[2072] = Vector3.new(-301, 48, 372),
	[2073] = Vector3.new(-301, 48, 385),
	[2074] = Vector3.new(-301, 48, 398),
	[2075] = Vector3.new(-523, 48, 384),
	[2076] = Vector3.new(-523, 48, 397),
	[2077] = Vector3.new(-523, 48, 410),
	[2078] = Vector3.new(-510, 48, 384),
	[2079] = Vector3.new(-510, 48, 397),
	[2080] = Vector3.new(-510, 48, 410),
	[2081] = Vector3.new(-497, 48, 384),
	[2082] = Vector3.new(-497, 48, 397),
	[2084] = Vector3.new(-484, 48, 384),
	[2085] = Vector3.new(-484, 48, 397),
	[2087] = Vector3.new(-471, 48, 384),
	[2088] = Vector3.new(-471, 48, 397),
	[2090] = Vector3.new(-458, 48, 384),
	[2091] = Vector3.new(-458, 48, 397),
	[2093] = Vector3.new(-445, 48, 384),
	[2094] = Vector3.new(-445, 48, 397),
	[2096] = Vector3.new(-432, 48, 384),
	[2097] = Vector3.new(-432, 48, 397),
	[2099] = Vector3.new(-419, 48, 384),
	[2100] = Vector3.new(-419, 48, 397),
	[2103] = Vector3.new(-406, 48, 397),
	[2105] = Vector3.new(-393, 48, 384),
	[2106] = Vector3.new(-393, 48, 397),
	[2107] = Vector3.new(-393, 48, 410),
	[2120] = Vector3.new(-496, 48, 427),
	[2121] = Vector3.new(-496, 48, 440),
	[2122] = Vector3.new(-496, 48, 453),
	[2123] = Vector3.new(-496, 48, 466),
	[2124] = Vector3.new(-496, 48, 479),
	[2125] = Vector3.new(-496, 48, 492),
	[2126] = Vector3.new(-496, 48, 505),
	[2127] = Vector3.new(-496, 48, 518),
	[2128] = Vector3.new(-496, 48, 531),
	[2129] = Vector3.new(-496, 48, 544),
	[2130] = Vector3.new(-496, 48, 557),
	[2131] = Vector3.new(-496, 48, 570),
	[2144] = Vector3.new(-432, 70, 426),
	[2145] = Vector3.new(-432, 70, 439),
	[2146] = Vector3.new(-432, 70, 452),
	[2147] = Vector3.new(-432, 70, 465),
	[2148] = Vector3.new(-419, 70, 426),
	[2149] = Vector3.new(-419, 70, 439),
	[2150] = Vector3.new(-419, 70, 452),
	[2151] = Vector3.new(-419, 70, 465),
	[2152] = Vector3.new(-406, 70, 426),
	[2153] = Vector3.new(-406, 70, 439),
	[2154] = Vector3.new(-406, 70, 452),
	[2155] = Vector3.new(-406, 70, 465),
	[2156] = Vector3.new(-393, 70, 426),
	[2157] = Vector3.new(-393, 70, 439),
	[2158] = Vector3.new(-393, 70, 452),
	[2159] = Vector3.new(-393, 70, 465),
	[2168] = Vector3.new(-358, 80, 449),
	[2169] = Vector3.new(-358, 80, 462),
	[2170] = Vector3.new(-345, 80, 436),
	[2171] = Vector3.new(-345, 80, 449),
	[2172] = Vector3.new(-345, 80, 462),
	[2173] = Vector3.new(-332, 80, 436),
	[2174] = Vector3.new(-332, 80, 449),
	[2175] = Vector3.new(-332, 80, 462),
	[2176] = Vector3.new(-319, 80, 436),
	[2177] = Vector3.new(-319, 80, 449),
	[2178] = Vector3.new(-319, 80, 462),
	[2179] = Vector3.new(-14, 2, 162),
	[2180] = Vector3.new(-14, 2, 175),
	[2181] = Vector3.new(-14, 2, 188),
	[2182] = Vector3.new(-14, 2, 201),
	[2183] = Vector3.new(-1, 2, 162),
	[2184] = Vector3.new(-1, 2, 175),
	[2185] = Vector3.new(-1, 2, 188),
	[2186] = Vector3.new(-1, 2, 201),
	[2187] = Vector3.new(12, 2, 162),
	[2188] = Vector3.new(12, 2, 175),
	[2189] = Vector3.new(12, 2, 188),
	[2190] = Vector3.new(12, 2, 201),
	[2191] = Vector3.new(25, 2, 162),
	[2192] = Vector3.new(25, 2, 175),
	[2193] = Vector3.new(25, 2, 188),
	[2194] = Vector3.new(25, 2, 201),
	[2195] = Vector3.new(38, 2, 162),
	[2196] = Vector3.new(38, 2, 175),
	[2197] = Vector3.new(38, 2, 188),
	[2198] = Vector3.new(38, 2, 201),
	[2199] = Vector3.new(51, 2, 162),
	[2200] = Vector3.new(51, 2, 175),
	[2201] = Vector3.new(51, 2, 188),
	[2202] = Vector3.new(51, 2, 201),
	[2203] = Vector3.new(-196, 2, 267),
	[2204] = Vector3.new(-196, 2, 280),
	[2205] = Vector3.new(-196, 2, 293),
	[2206] = Vector3.new(-196, 2, 306),
	[2207] = Vector3.new(-196, 2, 319),
	[2208] = Vector3.new(-196, 2, 332),
	[2210] = Vector3.new(-183, 2, 267),
	[2211] = Vector3.new(-183, 2, 280),
	[2212] = Vector3.new(-183, 2, 293),
	[2213] = Vector3.new(-183, 2, 306),
	[2214] = Vector3.new(-183, 2, 319),
	[2215] = Vector3.new(-183, 2, 332),
	[2217] = Vector3.new(-170, 2, 267),
	[2218] = Vector3.new(-170, 2, 280),
	[2219] = Vector3.new(-170, 2, 293),
	[2220] = Vector3.new(-170, 2, 306),
	[2221] = Vector3.new(-170, 2, 319),
	[2222] = Vector3.new(-170, 2, 332),
	[2224] = Vector3.new(-157, 2, 267),
	[2225] = Vector3.new(-157, 2, 280),
	[2226] = Vector3.new(-157, 2, 293),
	[2227] = Vector3.new(-157, 2, 306),
	[2228] = Vector3.new(-157, 2, 319),
	[2229] = Vector3.new(-157, 2, 332),
	[2231] = Vector3.new(-144, 2, 267),
	[2232] = Vector3.new(-144, 2, 280),
	[2233] = Vector3.new(-144, 2, 293),
	[2234] = Vector3.new(-144, 2, 306),
	[2235] = Vector3.new(-144, 2, 319),
	[2236] = Vector3.new(-144, 2, 332),
	[2238] = Vector3.new(-131, 2, 267),
	[2239] = Vector3.new(-131, 2, 280),
	[2240] = Vector3.new(-131, 2, 293),
	[2241] = Vector3.new(-131, 2, 306),
	[2242] = Vector3.new(-131, 2, 319),
	[2243] = Vector3.new(-131, 2, 332),
	[2245] = Vector3.new(-118, 2, 267),
	[2246] = Vector3.new(-118, 2, 280),
	[2247] = Vector3.new(-118, 2, 293),
	[2248] = Vector3.new(-118, 2, 306),
	[2249] = Vector3.new(-118, 2, 319),
	[2250] = Vector3.new(-118, 2, 332),
	[2252] = Vector3.new(-105, 2, 267),
	[2253] = Vector3.new(-105, 2, 280),
	[2254] = Vector3.new(-105, 2, 293),
	[2255] = Vector3.new(-105, 2, 306),
	[2256] = Vector3.new(-105, 2, 319),
	[2257] = Vector3.new(-105, 2, 332),
	[2259] = Vector3.new(-92, 2, 267),
	[2260] = Vector3.new(-92, 2, 280),
	[2261] = Vector3.new(-92, 2, 293),
	[2262] = Vector3.new(-92, 2, 306),
	[2263] = Vector3.new(-92, 2, 319),
	[2264] = Vector3.new(-92, 2, 332),
	[2267] = Vector3.new(-79, 2, 280),
	[2268] = Vector3.new(-79, 2, 293),
	[2269] = Vector3.new(-79, 2, 306),
	[2270] = Vector3.new(-79, 2, 319),
	[2271] = Vector3.new(-79, 2, 332),
	[2273] = Vector3.new(-66, 2, 267),
	[2274] = Vector3.new(-66, 2, 280),
	[2275] = Vector3.new(-66, 2, 293),
	[2276] = Vector3.new(-66, 2, 306),
	[2277] = Vector3.new(-66, 2, 319),
	[2278] = Vector3.new(-66, 2, 332),
	[2280] = Vector3.new(-53, 2, 267),
	[2282] = Vector3.new(-53, 2, 293),
	[2283] = Vector3.new(-53, 2, 306),
	[2284] = Vector3.new(-53, 2, 319),
	[2285] = Vector3.new(-53, 2, 332),
	[2287] = Vector3.new(-40, 2, 267),
	[2289] = Vector3.new(-40, 2, 293),
	[2290] = Vector3.new(-40, 2, 306),
	[2291] = Vector3.new(-40, 2, 319),
	[2292] = Vector3.new(-40, 2, 332),
	[2294] = Vector3.new(-27, 2, 267),
	[2295] = Vector3.new(-27, 2, 280),
	[2296] = Vector3.new(-27, 2, 293),
	[2297] = Vector3.new(-27, 2, 306),
	[2298] = Vector3.new(-27, 2, 319),
	[2299] = Vector3.new(-27, 2, 332),
	[2302] = Vector3.new(-14, 2, 280),
	[2303] = Vector3.new(-14, 2, 293),
	[2304] = Vector3.new(-14, 2, 306),
	[2305] = Vector3.new(-14, 2, 319),
	[2306] = Vector3.new(-14, 2, 332),
	[2309] = Vector3.new(-1, 2, 280),
	[2310] = Vector3.new(-1, 2, 293),
	[2311] = Vector3.new(-1, 2, 306),
	[2312] = Vector3.new(-1, 2, 319),
	[2313] = Vector3.new(-1, 2, 332),
	[2315] = Vector3.new(12, 2, 267),
	[2316] = Vector3.new(12, 2, 280),
	[2317] = Vector3.new(12, 2, 293),
	[2318] = Vector3.new(12, 2, 306),
	[2319] = Vector3.new(12, 2, 319),
	[2320] = Vector3.new(12, 2, 332),
	[2321] = Vector3.new(12, 2, 345),
	[2322] = Vector3.new(25, 2, 267),
	[2323] = Vector3.new(25, 2, 280),
	[2324] = Vector3.new(25, 2, 293),
	[2325] = Vector3.new(25, 2, 306),
	[2326] = Vector3.new(25, 2, 319),
	[2329] = Vector3.new(38, 2, 267),
	[2330] = Vector3.new(38, 2, 280),
	[2331] = Vector3.new(38, 2, 293),
	[2332] = Vector3.new(38, 2, 306),
	[2333] = Vector3.new(38, 2, 319),
	[2336] = Vector3.new(51, 2, 267),
	[2337] = Vector3.new(51, 2, 280),
	[2338] = Vector3.new(51, 2, 293),
	[2339] = Vector3.new(51, 2, 306),
	[2340] = Vector3.new(51, 2, 319),
	[2343] = Vector3.new(-273, 2, 288),
	[2344] = Vector3.new(-273, 2, 301),
	[2346] = Vector3.new(-260, 2, 288),
	[2347] = Vector3.new(-260, 2, 301),
	[2348] = Vector3.new(-260, 2, 314),
	[2349] = Vector3.new(-247, 2, 288),
	[2350] = Vector3.new(-247, 2, 301),
	[2351] = Vector3.new(-247, 2, 314),
	[2352] = Vector3.new(-234, 2, 288),
	[2353] = Vector3.new(-234, 2, 301),
	[2354] = Vector3.new(-234, 2, 314),
	[2355] = Vector3.new(-221, 2, 288),
	[2356] = Vector3.new(-221, 2, 301),
	[2357] = Vector3.new(-221, 2, 314),
	[2358] = Vector3.new(-208, 2, 288),
	[2359] = Vector3.new(-208, 2, 301),
	[2360] = Vector3.new(-208, 2, 314),
	[2361] = Vector3.new(25, 2, 133),
	[2362] = Vector3.new(25, 2, 146),
	[2363] = Vector3.new(38, 2, 133),
	[2364] = Vector3.new(38, 2, 146),
	[2366] = Vector3.new(51, 2, 146),
	[2367] = Vector3.new(67, 17, 167),
	[2368] = Vector3.new(67, 17, 180),
	[2369] = Vector3.new(67, 17, 193),
	[2370] = Vector3.new(67, 17, 206),
	[2371] = Vector3.new(67, 17, 219),
	[2372] = Vector3.new(67, 17, 232),
	[2373] = Vector3.new(67, 17, 245),
	[2374] = Vector3.new(80, 17, 167),
	[2375] = Vector3.new(80, 17, 180),
	[2376] = Vector3.new(80, 17, 193),
	[2377] = Vector3.new(80, 17, 206),
	[2378] = Vector3.new(80, 17, 219),
	[2379] = Vector3.new(80, 17, 232),
	[2380] = Vector3.new(80, 17, 245),
	[2381] = Vector3.new(93, 17, 167),
	[2382] = Vector3.new(93, 17, 180),
	[2383] = Vector3.new(93, 17, 193),
	[2384] = Vector3.new(93, 17, 206),
	[2385] = Vector3.new(93, 17, 219),
	[2386] = Vector3.new(93, 17, 232),
	[2388] = Vector3.new(-94, 18, -61),
	[2389] = Vector3.new(-94, 18, -48),
	[2390] = Vector3.new(-94, 18, -35),
	[2391] = Vector3.new(-94, 18, -22),
	[2392] = Vector3.new(-94, 18, -9),
	[2393] = Vector3.new(-94, 18, 4),
	[2394] = Vector3.new(-94, 18, 17),
	[2395] = Vector3.new(-94, 18, 30),
	[2396] = Vector3.new(-94, 18, 43),
	[2397] = Vector3.new(-81, 18, -61),
	[2398] = Vector3.new(-81, 18, -48),
	[2399] = Vector3.new(-81, 18, -35),
	[2400] = Vector3.new(-81, 18, -22),
	[2401] = Vector3.new(-81, 18, -9),
	[2402] = Vector3.new(-81, 18, 4),
	[2403] = Vector3.new(-81, 18, 17),
	[2404] = Vector3.new(-81, 18, 30),
	[2405] = Vector3.new(-81, 18, 43),
	[2406] = Vector3.new(-68, 18, -61),
	[2407] = Vector3.new(-68, 18, -48),
	[2408] = Vector3.new(-68, 18, -35),
	[2409] = Vector3.new(-68, 18, -22),
	[2410] = Vector3.new(-68, 18, -9),
	[2411] = Vector3.new(-68, 18, 4),
	[2412] = Vector3.new(-68, 18, 17),
	[2413] = Vector3.new(-68, 18, 30),
	[2414] = Vector3.new(-68, 18, 43),
	[2415] = Vector3.new(-55, 18, -61),
	[2416] = Vector3.new(-55, 18, -48),
	[2417] = Vector3.new(-55, 18, -35),
	[2418] = Vector3.new(-55, 18, -22),
	[2419] = Vector3.new(-55, 18, -9),
	[2420] = Vector3.new(-55, 18, 4),
	[2421] = Vector3.new(-55, 18, 17),
	[2422] = Vector3.new(-55, 18, 30),
	[2423] = Vector3.new(-55, 18, 43),
	[2424] = Vector3.new(-42, 18, -61),
	[2425] = Vector3.new(-42, 18, -48),
	[2426] = Vector3.new(-42, 18, -35),
	[2427] = Vector3.new(-42, 18, -22),
	[2428] = Vector3.new(-42, 18, -9),
	[2429] = Vector3.new(-42, 18, 4),
	[2430] = Vector3.new(-42, 18, 17),
	[2431] = Vector3.new(-42, 18, 30),
	[2432] = Vector3.new(-42, 18, 43),
	[2433] = Vector3.new(-29, 18, -61),
	[2434] = Vector3.new(-29, 18, -48),
	[2435] = Vector3.new(-29, 18, -35),
	[2436] = Vector3.new(-29, 18, -22),
	[2437] = Vector3.new(-29, 18, -9),
	[2438] = Vector3.new(-29, 18, 4),
	[2439] = Vector3.new(-29, 18, 17),
	[2440] = Vector3.new(-29, 18, 30),
	[2441] = Vector3.new(-29, 18, 43),
	[2442] = Vector3.new(-16, 18, -61),
	[2443] = Vector3.new(-16, 18, -48),
	[2444] = Vector3.new(-16, 18, -35),
	[2445] = Vector3.new(-16, 18, -22),
	[2446] = Vector3.new(-16, 18, -9),
	[2447] = Vector3.new(-16, 18, 4),
	[2448] = Vector3.new(-16, 18, 17),
	[2449] = Vector3.new(-16, 18, 30),
	[2450] = Vector3.new(-16, 18, 43),
	[2451] = Vector3.new(-3, 18, -61),
	[2452] = Vector3.new(-3, 18, -48),
	[2453] = Vector3.new(-3, 18, -35),
	[2454] = Vector3.new(-3, 18, -22),
	[2455] = Vector3.new(-3, 18, -9),
	[2456] = Vector3.new(-3, 18, 4),
	[2457] = Vector3.new(-3, 18, 17),
	[2458] = Vector3.new(-3, 18, 30),
	[2459] = Vector3.new(-3, 18, 43),
	[2460] = Vector3.new(10, 18, -61),
	[2461] = Vector3.new(10, 18, -48),
	[2462] = Vector3.new(10, 18, -35),
	[2463] = Vector3.new(10, 18, -22),
	[2464] = Vector3.new(10, 18, -9),
	[2465] = Vector3.new(10, 18, 4),
	[2466] = Vector3.new(10, 18, 17),
	[2467] = Vector3.new(10, 18, 30),
	[2468] = Vector3.new(10, 18, 43),
	[2470] = Vector3.new(64, 63, 272),
	[2471] = Vector3.new(64, 63, 285),
	[2473] = Vector3.new(64, 63, 311),
	[2474] = Vector3.new(64, 63, 324),
	[2475] = Vector3.new(77, 63, 259),
	[2476] = Vector3.new(77, 63, 272),
	[2477] = Vector3.new(77, 63, 285),
	[2478] = Vector3.new(77, 63, 298),
	[2479] = Vector3.new(77, 63, 311),
	[2480] = Vector3.new(77, 63, 324),
	[2481] = Vector3.new(90, 63, 259),
	[2482] = Vector3.new(90, 63, 272),
	[2483] = Vector3.new(90, 63, 285),
	[2484] = Vector3.new(90, 63, 298),
	[2485] = Vector3.new(90, 63, 311),
	[2486] = Vector3.new(90, 63, 324),
	[2487] = Vector3.new(103, 63, 259),
	[2488] = Vector3.new(103, 63, 272),
	[2489] = Vector3.new(103, 63, 285),
	[2490] = Vector3.new(103, 63, 298),
	[2491] = Vector3.new(103, 63, 311),
	[2493] = Vector3.new(-218, 18, -61),
	[2494] = Vector3.new(-218, 18, -48),
	[2495] = Vector3.new(-218, 18, -35),
	[2496] = Vector3.new(-218, 18, -22),
	[2497] = Vector3.new(-218, 18, -9),
	[2498] = Vector3.new(-218, 18, 4),
	[2499] = Vector3.new(-218, 18, 17),
	[2500] = Vector3.new(-218, 18, 30),
	[2501] = Vector3.new(-218, 18, 43),
	[2502] = Vector3.new(-205, 18, -61),
	[2503] = Vector3.new(-205, 18, -48),
	[2504] = Vector3.new(-205, 18, -35),
	[2505] = Vector3.new(-205, 18, -22),
	[2506] = Vector3.new(-205, 18, -9),
	[2507] = Vector3.new(-205, 18, 4),
	[2508] = Vector3.new(-205, 18, 17),
	[2509] = Vector3.new(-205, 18, 30),
	[2510] = Vector3.new(-205, 18, 43),
	[2511] = Vector3.new(-192, 18, -61),
	[2512] = Vector3.new(-192, 18, -48),
	[2513] = Vector3.new(-192, 18, -35),
	[2514] = Vector3.new(-192, 18, -22),
	[2515] = Vector3.new(-192, 18, -9),
	[2516] = Vector3.new(-192, 18, 4),
	[2517] = Vector3.new(-192, 18, 17),
	[2518] = Vector3.new(-192, 18, 30),
	[2519] = Vector3.new(-192, 18, 43),
	[2520] = Vector3.new(-179, 18, -61),
	[2521] = Vector3.new(-179, 18, -48),
	[2522] = Vector3.new(-179, 18, -35),
	[2523] = Vector3.new(-179, 18, -22),
	[2524] = Vector3.new(-179, 18, -9),
	[2525] = Vector3.new(-179, 18, 4),
	[2526] = Vector3.new(-179, 18, 17),
	[2527] = Vector3.new(-179, 18, 30),
	[2528] = Vector3.new(-179, 18, 43),
	[2529] = Vector3.new(-166, 18, -61),
	[2530] = Vector3.new(-166, 18, -48),
	[2531] = Vector3.new(-166, 18, -35),
	[2532] = Vector3.new(-166, 18, -22),
	[2533] = Vector3.new(-166, 18, -9),
	[2534] = Vector3.new(-166, 18, 4),
	[2535] = Vector3.new(-166, 18, 17),
	[2536] = Vector3.new(-166, 18, 30),
	[2537] = Vector3.new(-166, 18, 43),
	[2538] = Vector3.new(-153, 18, -61),
	[2539] = Vector3.new(-153, 18, -48),
	[2540] = Vector3.new(-153, 18, -35),
	[2541] = Vector3.new(-153, 18, -22),
	[2542] = Vector3.new(-153, 18, -9),
	[2543] = Vector3.new(-153, 18, 4),
	[2544] = Vector3.new(-153, 18, 17),
	[2545] = Vector3.new(-153, 18, 30),
	[2546] = Vector3.new(-153, 18, 43),
	[2547] = Vector3.new(-140, 18, -61),
	[2548] = Vector3.new(-140, 18, -48),
	[2549] = Vector3.new(-140, 18, -35),
	[2550] = Vector3.new(-140, 18, -22),
	[2551] = Vector3.new(-140, 18, -9),
	[2552] = Vector3.new(-140, 18, 4),
	[2553] = Vector3.new(-140, 18, 17),
	[2554] = Vector3.new(-140, 18, 30),
	[2555] = Vector3.new(-140, 18, 43),
	[2556] = Vector3.new(378, 94, -221),
	[2557] = Vector3.new(378, 94, -208),
	[2558] = Vector3.new(378, 94, -195),
	[2559] = Vector3.new(378, 94, -182),
	[2560] = Vector3.new(378, 94, -169),
	[2561] = Vector3.new(378, 94, -156),
	[2562] = Vector3.new(378, 94, -143),
	[2563] = Vector3.new(378, 94, -130),
	[2564] = Vector3.new(391, 94, -221),
	[2565] = Vector3.new(391, 94, -208),
	[2566] = Vector3.new(391, 94, -195),
	[2567] = Vector3.new(391, 94, -182),
	[2568] = Vector3.new(391, 94, -169),
	[2569] = Vector3.new(391, 94, -156),
	[2570] = Vector3.new(391, 94, -143),
	[2571] = Vector3.new(391, 94, -130),
	[2572] = Vector3.new(404, 94, -221),
	[2573] = Vector3.new(404, 94, -208),
	[2574] = Vector3.new(404, 94, -195),
	[2575] = Vector3.new(404, 94, -182),
	[2576] = Vector3.new(404, 94, -169),
	[2577] = Vector3.new(404, 94, -156),
	[2578] = Vector3.new(404, 94, -143),
	[2579] = Vector3.new(404, 94, -130),
	[2580] = Vector3.new(417, 94, -221),
	[2581] = Vector3.new(417, 94, -208),
	[2582] = Vector3.new(417, 94, -195),
	[2583] = Vector3.new(417, 94, -182),
	[2584] = Vector3.new(417, 94, -169),
	[2585] = Vector3.new(417, 94, -156),
	[2586] = Vector3.new(417, 94, -143),
	[2587] = Vector3.new(417, 94, -130),
	[2588] = Vector3.new(430, 94, -221),
	[2589] = Vector3.new(430, 94, -208),
	[2590] = Vector3.new(430, 94, -195),
	[2591] = Vector3.new(430, 94, -182),
	[2592] = Vector3.new(430, 94, -169),
	[2593] = Vector3.new(430, 94, -156),
	[2594] = Vector3.new(430, 94, -143),
	[2595] = Vector3.new(430, 94, -130),
	[2596] = Vector3.new(443, 94, -221),
	[2597] = Vector3.new(443, 94, -208),
	[2598] = Vector3.new(443, 94, -195),
	[2599] = Vector3.new(443, 94, -182),
	[2600] = Vector3.new(443, 94, -169),
	[2601] = Vector3.new(443, 94, -156),
	[2602] = Vector3.new(443, 94, -143),
	[2603] = Vector3.new(443, 94, -130),
	[2604] = Vector3.new(456, 94, -221),
	[2605] = Vector3.new(456, 94, -208),
	[2606] = Vector3.new(456, 94, -195),
	[2607] = Vector3.new(456, 94, -182),
	[2608] = Vector3.new(456, 94, -169),
	[2609] = Vector3.new(456, 94, -156),
	[2610] = Vector3.new(456, 94, -143),
	[2611] = Vector3.new(456, 94, -130),
	[2612] = Vector3.new(469, 94, -221),
	[2613] = Vector3.new(469, 94, -208),
	[2614] = Vector3.new(469, 94, -195),
	[2615] = Vector3.new(469, 94, -182),
	[2616] = Vector3.new(469, 94, -169),
	[2617] = Vector3.new(469, 94, -156),
	[2618] = Vector3.new(469, 94, -143),
	[2619] = Vector3.new(469, 94, -130),
	[2620] = Vector3.new(-246, 2, 71),
	[2621] = Vector3.new(-246, 2, 84),
	[2622] = Vector3.new(-246, 2, 97),
	[2623] = Vector3.new(-246, 2, 110),
	[2624] = Vector3.new(-246, 2, 123),
	[2625] = Vector3.new(-246, 2, 136),
	[2626] = Vector3.new(-246, 2, 149),
	[2627] = Vector3.new(-246, 2, 162),
	[2628] = Vector3.new(-246, 2, 175),
	[2629] = Vector3.new(-246, 2, 188),
	[2630] = Vector3.new(-246, 2, 201),
	[2631] = Vector3.new(-246, 2, 214),
	[2632] = Vector3.new(-246, 2, 227),
	[2633] = Vector3.new(-246, 2, 240),
	[2635] = Vector3.new(-233, 2, 71),
	[2636] = Vector3.new(-233, 2, 84),
	[2637] = Vector3.new(-233, 2, 97),
	[2638] = Vector3.new(-233, 2, 110),
	[2639] = Vector3.new(-233, 2, 123),
	[2640] = Vector3.new(-233, 2, 136),
	[2641] = Vector3.new(-233, 2, 149),
	[2642] = Vector3.new(-233, 2, 162),
	[2643] = Vector3.new(-233, 2, 175),
	[2644] = Vector3.new(-233, 2, 188),
	[2645] = Vector3.new(-233, 2, 201),
	[2646] = Vector3.new(-233, 2, 214),
	[2647] = Vector3.new(-233, 2, 227),
	[2648] = Vector3.new(-233, 2, 240),
	[2649] = Vector3.new(-232, 2, 247),
	[2650] = Vector3.new(-220, 2, 71),
	[2651] = Vector3.new(-220, 2, 84),
	[2652] = Vector3.new(-220, 2, 97),
	[2653] = Vector3.new(-220, 2, 110),
	[2654] = Vector3.new(-220, 2, 123),
	[2655] = Vector3.new(-220, 2, 136),
	[2656] = Vector3.new(-220, 2, 149),
	[2657] = Vector3.new(-220, 2, 162),
	[2658] = Vector3.new(-220, 2, 175),
	[2659] = Vector3.new(-220, 2, 188),
	[2660] = Vector3.new(-220, 2, 201),
	[2661] = Vector3.new(-220, 2, 214),
	[2662] = Vector3.new(-220, 2, 227),
	[2663] = Vector3.new(-220, 2, 240),
	[2664] = Vector3.new(-220, 2, 253),
	[2665] = Vector3.new(-207, 2, 71),
	[2666] = Vector3.new(-207, 2, 84),
	[2667] = Vector3.new(-207, 2, 97),
	[2668] = Vector3.new(-207, 2, 110),
	[2669] = Vector3.new(-207, 2, 123),
	[2670] = Vector3.new(-207, 2, 136),
	[2671] = Vector3.new(-207, 2, 149),
	[2672] = Vector3.new(-207, 2, 162),
	[2673] = Vector3.new(-207, 2, 175),
	[2674] = Vector3.new(-207, 2, 188),
	[2675] = Vector3.new(-207, 2, 201),
	[2676] = Vector3.new(-207, 2, 214),
	[2677] = Vector3.new(-207, 2, 227),
	[2678] = Vector3.new(-207, 2, 240),
	[2679] = Vector3.new(-207, 2, 253),
	[2680] = Vector3.new(-194, 2, 71),
	[2681] = Vector3.new(-194, 2, 84),
	[2682] = Vector3.new(-194, 2, 97),
	[2683] = Vector3.new(-194, 2, 110),
	[2684] = Vector3.new(-194, 2, 123),
	[2685] = Vector3.new(-194, 2, 136),
	[2686] = Vector3.new(-194, 2, 149),
	[2687] = Vector3.new(-194, 2, 162),
	[2688] = Vector3.new(-194, 2, 175),
	[2689] = Vector3.new(-194, 2, 188),
	[2690] = Vector3.new(-194, 2, 201),
	[2691] = Vector3.new(-194, 2, 214),
	[2692] = Vector3.new(-194, 2, 227),
	[2693] = Vector3.new(-194, 2, 240),
	[2694] = Vector3.new(-194, 2, 253),
	[2695] = Vector3.new(-181, 2, 71),
	[2696] = Vector3.new(-181, 2, 84),
	[2697] = Vector3.new(-181, 2, 97),
	[2698] = Vector3.new(-181, 2, 110),
	[2699] = Vector3.new(-181, 2, 123),
	[2700] = Vector3.new(-181, 2, 136),
	[2701] = Vector3.new(-181, 2, 149),
	[2702] = Vector3.new(-181, 2, 162),
	[2703] = Vector3.new(-181, 2, 175),
	[2704] = Vector3.new(-181, 2, 188),
	[2705] = Vector3.new(-181, 2, 201),
	[2706] = Vector3.new(-181, 2, 214),
	[2707] = Vector3.new(-181, 2, 227),
	[2708] = Vector3.new(-181, 2, 240),
	[2709] = Vector3.new(-181, 2, 253),
	[2710] = Vector3.new(-168, 2, 71),
	[2711] = Vector3.new(-168, 2, 84),
	[2712] = Vector3.new(-168, 2, 97),
	[2713] = Vector3.new(-168, 2, 110),
	[2714] = Vector3.new(-168, 2, 123),
	[2715] = Vector3.new(-168, 2, 136),
	[2716] = Vector3.new(-168, 2, 149),
	[2717] = Vector3.new(-168, 2, 162),
	[2718] = Vector3.new(-168, 2, 175),
	[2719] = Vector3.new(-168, 2, 188),
	[2720] = Vector3.new(-168, 2, 201),
	[2721] = Vector3.new(-168, 2, 214),
	[2722] = Vector3.new(-168, 2, 227),
	[2723] = Vector3.new(-168, 2, 240),
	[2724] = Vector3.new(-168, 2, 253),
	[2725] = Vector3.new(-283, 17, 380),
	[2726] = Vector3.new(314, 134, 20),
	[2727] = Vector3.new(219, 2, 150),
	[2728] = Vector3.new(123, 2, 140),
	[2729] = Vector3.new(34, 6, 336),
	[2730] = Vector3.new(31, 14, 350),
	[2731] = Vector3.new(18, 14, 360),
	[2732] = Vector3.new(87, 12, 332),
	[2733] = Vector3.new(69, 12, 335),
	[2734] = Vector3.new(59, 14, 343),
	[2735] = Vector3.new(61, 14, 357),
	[2736] = Vector3.new(50, 14, 373),
	[2737] = Vector3.new(27, 14, 397),
	[2738] = Vector3.new(5, 14, 406),
	[2739] = Vector3.new(29, 14, 374),
	[2740] = Vector3.new(82, 25, 348),
	[2741] = Vector3.new(74, 26, 367),
	[2742] = Vector3.new(63, 25, 384),
	[2743] = Vector3.new(40, 33, 426),
	[2744] = Vector3.new(3, 32, 418),
	[2745] = Vector3.new(52, 32, 458),
	[2746] = Vector3.new(68, 32, 452),
	[2747] = Vector3.new(226, 45, 481),
	[2748] = Vector3.new(206, 45, 464),
	[2749] = Vector3.new(186, 45, 445),
	[2750] = Vector3.new(152, 45, 443),
	[2751] = Vector3.new(169, 45, 461),
	[2752] = Vector3.new(190, 45, 484),
	[2753] = Vector3.new(169, 45, 503),
	[2754] = Vector3.new(148, 45, 480),
	[2755] = Vector3.new(131, 45, 462),
	[2756] = Vector3.new(140, 32, 405),
	[2757] = Vector3.new(151, 32, 417),
	[2758] = Vector3.new(129, 33, 437),
	[2759] = Vector3.new(114, 33, 426),
	[2760] = Vector3.new(96, 32, 440),
	[2761] = Vector3.new(107, 32, 457),
	[2762] = Vector3.new(95, 32, 468),
	[2763] = Vector3.new(96, 32, 488),
	[2764] = Vector3.new(121, 33, 495),
	[2765] = Vector3.new(137, 33, 512),
	[2766] = Vector3.new(119, 43, 468),
	[2767] = Vector3.new(81, 32, 447),
	[2768] = Vector3.new(76, 32, 466),
	[2769] = Vector3.new(165, 32, 521),
	[2770] = Vector3.new(176, 32, 545),
	[2771] = Vector3.new(170, 32, 573),
	[2772] = Vector3.new(166, 32, 706),
	[2773] = Vector3.new(107, 32, 701),
	[2774] = Vector3.new(19, 32, 692),
	[2775] = Vector3.new(16, 50, 627),
	[2776] = Vector3.new(14, 66, 554),
	[2777] = Vector3.new(14, 66, 535),
	[2778] = Vector3.new(14, 72, 515),
	[2779] = Vector3.new(14, 73, 484),
	[2780] = Vector3.new(8, 72, 461),
	[2781] = Vector3.new(-7, 63, 460),
	[2782] = Vector3.new(32, 72, 492),
	[2783] = Vector3.new(146, 32, 527),
	[2784] = Vector3.new(150, 32, 557),
	[2785] = Vector3.new(166, 32, 558),
	[2786] = Vector3.new(135, 32, 557),
	[2787] = Vector3.new(123, 32, 556),
	[2788] = Vector3.new(122, 32, 544),
	[2789] = Vector3.new(133, 32, 544),
	[2790] = Vector3.new(122, 33, 530),
	[2791] = Vector3.new(132, 32, 530),
	[2792] = Vector3.new(33, 22, 414),
	[2793] = Vector3.new(27, 11, 348),
	[2794] = Vector3.new(16, 11, 353),
	[2795] = Vector3.new(75, 5, 293),
	[2796] = Vector3.new(-213, 13, 341),
	[2797] = Vector3.new(-222, 17, 351),
	[2798] = Vector3.new(-233, 18, 349),
	[2799] = Vector3.new(-237, 18, 339),
	[2800] = Vector3.new(-247, 18, 341),
	[2801] = Vector3.new(-245, 18, 351),
	[2802] = Vector3.new(-233, 17, 365),
	[2803] = Vector3.new(-233, 18, 387),
	[2804] = Vector3.new(-261, 17, 326),
	[2805] = Vector3.new(-232, 4, 278),
	[2807] = Vector3.new(-222, 4, 270),
	[2808] = Vector3.new(-207, 2, 261),
	[2809] = Vector3.new(-131, 5, 254),
	[2810] = Vector3.new(-131, 5, 239),
	[2811] = Vector3.new(-131, 5, 227),
	[2812] = Vector3.new(-144, 5, 253),
	[2813] = Vector3.new(-144, 5, 238),
	[2814] = Vector3.new(-157, 4, 253),
	[2815] = Vector3.new(-155, 5, 238),
	[2816] = Vector3.new(-152, 4, 219),
	[2817] = Vector3.new(-141, 5, 223),
	[2818] = Vector3.new(11, 8, 146),
	[2819] = Vector3.new(-1, 8, 146),
	[2820] = Vector3.new(-14, 8, 146),
	[2821] = Vector3.new(11, 11, 132),
	[2822] = Vector3.new(-1, 11, 132),
	[2823] = Vector3.new(-14, 11, 132),
	[2824] = Vector3.new(11, 14, 117),
	[2825] = Vector3.new(-1, 14, 117),
	[2826] = Vector3.new(-14, 14, 117),
	[2827] = Vector3.new(11, 17, 102),
	[2828] = Vector3.new(-1, 17, 102),
	[2829] = Vector3.new(-14, 17, 102),
	[2830] = Vector3.new(11, 20, 87),
	[2831] = Vector3.new(-1, 20, 87),
	[2832] = Vector3.new(-14, 20, 87),
	[2833] = Vector3.new(11, 20, 72),
	[2834] = Vector3.new(-1, 20, 72),
	[2835] = Vector3.new(-11, 20, 75),
	[2836] = Vector3.new(10, 20, 58),
	[2837] = Vector3.new(-2, 20, 57),
	[2838] = Vector3.new(-21, 20, 70),
	[2839] = Vector3.new(-15, 20, 57),
	[2840] = Vector3.new(-281, 17, 362),
	[2841] = Vector3.new(-290, 19, 351),
	[2842] = Vector3.new(-281, 19, 343),
	[2843] = Vector3.new(-261, 17, 364),
	[2844] = Vector3.new(-259, 17, 342),
	[2845] = Vector3.new(-238, 17, 356),
	[2846] = Vector3.new(-200, 6, 337),
	[2847] = Vector3.new(-47, 5, 287),
	[2848] = Vector3.new(-52, 5, 278),
	[2849] = Vector3.new(-42, 5, 278),
	[2850] = Vector3.new(-221, 14, 343),
	[2851] = Vector3.new(-225, 4, 319),
	[2852] = Vector3.new(-256, 17, 337),
	[2853] = Vector3.new(-265, 17, 343),
	[2854] = Vector3.new(55, 2, 128),
	[2855] = Vector3.new(-206, 5, 323),
	[2856] = Vector3.new(-202, 3, 328),
	[2857] = Vector3.new(-221, 15, 348),
	[2858] = Vector3.new(-216, 4, 319),
	[2859] = Vector3.new(56, 5, 218),
	[2860] = Vector3.new(104, 34, 180),
	[2861] = Vector3.new(78, 23, 149),
	[2862] = Vector3.new(256, 34, 156),
	[2863] = Vector3.new(259, 33, 184),
	[2864] = Vector3.new(282, 33, 183),
	[2865] = Vector3.new(261, 45, 252),
	[2866] = Vector3.new(261, 45, 240),
	[2867] = Vector3.new(261, 45, 227),
	[2868] = Vector3.new(261, 45, 215),
	[2869] = Vector3.new(261, 40, 202),
	[2870] = Vector3.new(278, 45, 252),
	[2871] = Vector3.new(278, 46, 240),
	[2872] = Vector3.new(278, 46, 227),
	[2873] = Vector3.new(282, 40, 204),
	[2874] = Vector3.new(292, 48, 219),
	[2875] = Vector3.new(102, 19, 173),
	[2876] = Vector3.new(102, 19, 186),
	[2877] = Vector3.new(60, 4, 218),
	[2878] = Vector3.new(288, 47, 202),
	[2879] = Vector3.new(247, 4, 107),
	[2880] = Vector3.new(247, 4, 94),
	[2881] = Vector3.new(262, 4, 94),
	[2882] = Vector3.new(262, 4, 107),
	[2883] = Vector3.new(279, 4, 133),
	[2884] = Vector3.new(291, 4, 133),
	[2885] = Vector3.new(304, 4, 133),
	[2886] = Vector3.new(345, 4, 77),
	[2887] = Vector3.new(331, 4, 66),
	[2888] = Vector3.new(345, 13, 101),
	[2889] = Vector3.new(344, 24, 131),
	[2890] = Vector3.new(289, 48, 132),
	[2891] = Vector3.new(266, 58, 131),
	[2892] = Vector3.new(268, 58, 118),
	[2893] = Vector3.new(319, 58, 133),
	[2894] = Vector3.new(286, 58, 112),
	[2895] = Vector3.new(304, 62, 105),
	[2896] = Vector3.new(273, 58, 85),
	[2897] = Vector3.new(256, 58, 77),
	[2898] = Vector3.new(256, 58, 91),
	[2899] = Vector3.new(256, 58, 115),
	[2900] = Vector3.new(256, 58, 131),
	[2901] = Vector3.new(247, 49, 103),
	[2902] = Vector3.new(-76, 20, 56),
	[2903] = Vector3.new(-95, 20, 56),
	[2904] = Vector3.new(167, 20, 51),
	[2905] = Vector3.new(205, 28, 6),
	[2906] = Vector3.new(206, 36, 32),
	[2907] = Vector3.new(209, 41, 51),
	[2908] = Vector3.new(217, 41, 49),
	[2909] = Vector3.new(216, 41, 55),
	[2910] = Vector3.new(234, 41, 55),
	[2911] = Vector3.new(217, 48, 27),
	[2912] = Vector3.new(217, 54, 9),
	[2913] = Vector3.new(217, 61, -14),
	[2914] = Vector3.new(217, 68, -37),
	[2915] = Vector3.new(217, 68, -60),
	[2916] = Vector3.new(236, 49, 27),
	[2917] = Vector3.new(237, 54, 8),
	[2918] = Vector3.new(238, 62, -16),
	[2919] = Vector3.new(239, 68, -38),
	[2920] = Vector3.new(241, 68, -63),
	[2921] = Vector3.new(217, 68, -81),
	[2922] = Vector3.new(250, 68, -36),
	[2923] = Vector3.new(251, 68, -15),
	[2924] = Vector3.new(251, 68, 14),
	[2925] = Vector3.new(251, 75, 24),
	[2926] = Vector3.new(251, 71, 35),
	[2927] = Vector3.new(256, 67, 52),
	[2928] = Vector3.new(250, 64, 62),
	[2929] = Vector3.new(262, 70, 66),
	[2930] = Vector3.new(275, 70, 66),
	[2931] = Vector3.new(289, 70, 66),
	[2932] = Vector3.new(303, 70, 66),
	[2933] = Vector3.new(317, 70, 66),
	[2934] = Vector3.new(317, 84, 80),
	[2935] = Vector3.new(303, 83, 80),
	[2936] = Vector3.new(289, 83, 80),
	[2937] = Vector3.new(275, 83, 80),
	[2938] = Vector3.new(262, 83, 80),
	[2939] = Vector3.new(275, 92, 93),
	[2940] = Vector3.new(289, 92, 93),
	[2941] = Vector3.new(303, 92, 93),
	[2942] = Vector3.new(317, 92, 93),
	[2943] = Vector3.new(317, 92, 116),
	[2944] = Vector3.new(303, 92, 116),
	[2945] = Vector3.new(289, 92, 116),
	[2946] = Vector3.new(275, 92, 116),
	[2947] = Vector3.new(262, 83, 128),
	[2948] = Vector3.new(275, 83, 128),
	[2949] = Vector3.new(289, 83, 128),
	[2950] = Vector3.new(303, 83, 128),
	[2951] = Vector3.new(317, 83, 128),
	[2952] = Vector3.new(317, 70, 142),
	[2953] = Vector3.new(303, 70, 142),
	[2954] = Vector3.new(289, 70, 142),
	[2955] = Vector3.new(275, 70, 142),
	[2956] = Vector3.new(251, 20, 61),
	[2957] = Vector3.new(252, 20, 49),
	[2958] = Vector3.new(254, 20, 37),
	[2959] = Vector3.new(258, 29, 36),
	[2960] = Vector3.new(266, 29, 37),
	[2961] = Vector3.new(266, 29, 49),
	[2962] = Vector3.new(279, 29, 49),
	[2963] = Vector3.new(279, 29, 37),
	[2964] = Vector3.new(294, 37, 49),
	[2965] = Vector3.new(294, 37, 37),
	[2966] = Vector3.new(314, 37, 49),
	[2967] = Vector3.new(314, 37, 37),
	[2968] = Vector3.new(-124, 20, 20),
	[2969] = Vector3.new(-106, 33, -23),
	[2970] = Vector3.new(-115, 33, -23),
	[2971] = Vector3.new(-122, 33, -23),
	[2972] = Vector3.new(-130, 33, -23),
	[2973] = Vector3.new(-129, 33, -34),
	[2974] = Vector3.new(-122, 33, -34),
	[2975] = Vector3.new(-115, 33, -34),
	[2976] = Vector3.new(-106, 33, -34),
	[2977] = Vector3.new(-129, 28, -13),
	[2978] = Vector3.new(-118, 26, -14),
	[2979] = Vector3.new(-112, 25, -13),
	[2980] = Vector3.new(-113, 20, -4),
	[2981] = Vector3.new(163, 20, 50),
	[2982] = Vector3.new(107, 22, -64),
	[2983] = Vector3.new(69, 19, 48),
	[2984] = Vector3.new(62, 19, 52),
	[2985] = Vector3.new(66, 19, 62),
	[2986] = Vector3.new(52, 19, 56),
	[2987] = Vector3.new(72, 19, 61),
	[2988] = Vector3.new(37, 19, 59),
	[2989] = Vector3.new(31, 19, 53),
	[2990] = Vector3.new(284, 66, -72),
	[2991] = Vector3.new(284, 88, -51),
	[2992] = Vector3.new(284, 88, -46),
	[2993] = Vector3.new(284, 6, -46),
	[2994] = Vector3.new(403, 6, -37),
	[2995] = Vector3.new(166, 67, -158),
	[2996] = Vector3.new(166, 66, -68),
	[2997] = Vector3.new(148, 66, -68),
	[2998] = Vector3.new(223, 66, -154),
	[2999] = Vector3.new(234, 66, -154),
	[3000] = Vector3.new(247, 66, -154),
	[3001] = Vector3.new(260, 66, -154),
	[3002] = Vector3.new(273, 66, -154),
	[3003] = Vector3.new(286, 66, -154),
	[3004] = Vector3.new(299, 66, -154),
	[3005] = Vector3.new(312, 66, -154),
	[3006] = Vector3.new(325, 66, -154),
	[3007] = Vector3.new(338, 66, -154),
	[3008] = Vector3.new(310, 66, -142),
	[3009] = Vector3.new(326, 66, -142),
	[3010] = Vector3.new(342, 66, -142),
	[3011] = Vector3.new(296, 66, -133),
	[3012] = Vector3.new(296, 66, -120),
	[3013] = Vector3.new(296, 66, -107),
	[3014] = Vector3.new(296, 66, -94),
	[3015] = Vector3.new(296, 66, -81),
	[3016] = Vector3.new(296, 66, -72),
	[3017] = Vector3.new(272, 66, -72),
	[3018] = Vector3.new(272, 66, -62),
	[3019] = Vector3.new(279, 66, -62),
	[3020] = Vector3.new(302, 66, -35),
	[3021] = Vector3.new(283, 66, -35),
	[3022] = Vector3.new(261, 66, -36),
	[3023] = Vector3.new(261, 66, -53),
	[3024] = Vector3.new(302, 66, -62),
	[3025] = Vector3.new(293, 82, -45),
	[3026] = Vector3.new(270, 82, -45),
	[3027] = Vector3.new(342, 66, -126),
	[3028] = Vector3.new(342, 66, -112),
	[3029] = Vector3.new(359, 66, -126),
	[3030] = Vector3.new(359, 66, -112),
	[3031] = Vector3.new(374, 66, -106),
	[3032] = Vector3.new(374, 66, -84),
	[3033] = Vector3.new(395, 66, -71),
	[3034] = Vector3.new(418, 66, -74),
	[3035] = Vector3.new(431, 70, -81),
	[3036] = Vector3.new(310, 74, -120),
	[3037] = Vector3.new(326, 74, -120),
	[3038] = Vector3.new(326, 79, -104),
	[3039] = Vector3.new(310, 79, -104),
	[3040] = Vector3.new(310, 84, -90),
	[3041] = Vector3.new(326, 84, -90),
	[3042] = Vector3.new(326, 89, -75),
	[3043] = Vector3.new(310, 89, -75),
	[3044] = Vector3.new(310, 94, -60),
	[3045] = Vector3.new(326, 94, -60),
	[3046] = Vector3.new(326, 99, -45),
	[3047] = Vector3.new(310, 99, -45),
	[3048] = Vector3.new(310, 103, -28),
	[3049] = Vector3.new(326, 103, -28),
	[3050] = Vector3.new(336, 91, -76),
	[3051] = Vector3.new(336, 91, -90),
	[3052] = Vector3.new(349, 92, -84),
	[3053] = Vector3.new(364, 91, -76),
	[3054] = Vector3.new(363, 92, -90),
	[3055] = Vector3.new(349, 91, -98),
	[3056] = Vector3.new(326, 103, -18),
	[3057] = Vector3.new(310, 103, -18),
	[3058] = Vector3.new(310, 103, -5),
	[3059] = Vector3.new(326, 103, -5),
	[3060] = Vector3.new(287, 103, -25),
	[3061] = Vector3.new(287, 103, -14),
	[3062] = Vector3.new(287, 103, -2),
	[3063] = Vector3.new(275, 103, 0),
	[3064] = Vector3.new(263, 103, 0),
	[3065] = Vector3.new(285, 103, 12),
	[3066] = Vector3.new(275, 103, 12),
	[3067] = Vector3.new(263, 103, 12),
	[3068] = Vector3.new(284, 103, 26),
	[3069] = Vector3.new(275, 103, 26),
	[3070] = Vector3.new(263, 103, 26),
	[3071] = Vector3.new(275, 109, -10),
	[3072] = Vector3.new(275, 110, -30),
	[3073] = Vector3.new(264, 110, -30),
	[3074] = Vector3.new(265, 109, -11),
	[3075] = Vector3.new(264, 110, -21),
	[3076] = Vector3.new(314, 133, 4),
	[3077] = Vector3.new(314, 135, 31),
	[3078] = Vector3.new(296, 122, 12),
	[3079] = Vector3.new(296, 122, 39),
	[3080] = Vector3.new(329, 69, -184),
	[3081] = Vector3.new(329, 72, -199),
	[3082] = Vector3.new(365, 93, -215),
	[3083] = Vector3.new(370, 85, -240),
	[3084] = Vector3.new(372, 88, -250),
	[3085] = Vector3.new(374, 88, -269),
	[3086] = Vector3.new(392, 88, -271),
	[3087] = Vector3.new(411, 88, -273),
	[3088] = Vector3.new(430, 88, -275),
	[3089] = Vector3.new(447, 88, -276),
	[3090] = Vector3.new(394, 88, -259),
	[3091] = Vector3.new(413, 88, -259),
	[3092] = Vector3.new(436, 88, -259),
	[3093] = Vector3.new(478, 88, -253),
	[3094] = Vector3.new(487, 88, -240),
	[3095] = Vector3.new(443, 101, -288),
	[3096] = Vector3.new(421, 101, -286),
	[3097] = Vector3.new(400, 101, -284),
	[3098] = Vector3.new(387, 101, -283),
	[3099] = Vector3.new(402, 101, -302),
	[3100] = Vector3.new(384, 101, -323),
	[3101] = Vector3.new(404, 117, -316),
	[3102] = Vector3.new(389, 116, -331),
	[3103] = Vector3.new(384, 115, -340),
	[3104] = Vector3.new(401, 116, -358),
	[3105] = Vector3.new(417, 117, -374),
	[3106] = Vector3.new(432, 117, -389),
	[3107] = Vector3.new(448, 117, -405),
	[3108] = Vector3.new(455, 123, -413),
	[3109] = Vector3.new(461, 130, -408),
	[3110] = Vector3.new(462, 130, -381),
	[3111] = Vector3.new(402, 130, -334),
	[3112] = Vector3.new(417, 130, -353),
	[3113] = Vector3.new(432, 130, -372),
	[3114] = Vector3.new(447, 130, -391),
	[3115] = Vector3.new(417, 130, -323),
	[3116] = Vector3.new(423, 131, -333),
	[3117] = Vector3.new(431, 130, -314),
	[3118] = Vector3.new(485, 130, -406),
	[3119] = Vector3.new(457, 130, -356),
	[3120] = Vector3.new(445, 133, -303),
	[3121] = Vector3.new(444, 130, -338),
	[3122] = Vector3.new(447, 130, -332),
	[3123] = Vector3.new(460, 137, -320),
	[3124] = Vector3.new(461, 137, -313),
	[3125] = Vector3.new(494, 138, -345),
	[3126] = Vector3.new(504, 138, -324),
	[3127] = Vector3.new(496, 138, -365),
	[3128] = Vector3.new(523, 138, -316),
	[3129] = Vector3.new(554, 142, -363),
	[3130] = Vector3.new(535, 138, -384),
	[3131] = Vector3.new(464, 130, -295),
	[3132] = Vector3.new(475, 130, -289),
	[3133] = Vector3.new(514, 130, -276),
	[3134] = Vector3.new(562, 130, -300),
	[3135] = Vector3.new(609, 130, -324),
	[3136] = Vector3.new(613, 123, -332),
	[3137] = Vector3.new(609, 112, -340),
	[3138] = Vector3.new(600, 104, -352),
	[3139] = Vector3.new(599, 104, -362),
	[3140] = Vector3.new(617, 104, -372),
	[3141] = Vector3.new(603, 104, -382),
	[3142] = Vector3.new(-304, 66, -65),
	[3143] = Vector3.new(-396, 66, -107),
	[3144] = Vector3.new(-402, 66, -96),
	[3145] = Vector3.new(-447, 68, -103),
	[3146] = Vector3.new(-422, 68, -91),
	[3147] = Vector3.new(-405, 79, -110),
	[3148] = Vector3.new(-411, 79, -110),
	[3149] = Vector3.new(-424, 79, -110),
	[3150] = Vector3.new(-437, 79, -110),
	[3151] = Vector3.new(-416, 79, -102),
	[3152] = Vector3.new(-407, 88, -206),
	[3153] = Vector3.new(-418, 88, -206),
	[3154] = Vector3.new(-407, 88, -219),
	[3155] = Vector3.new(-418, 88, -219),
	[3156] = Vector3.new(-428, 89, -225),
	[3157] = Vector3.new(-417, 89, -233),
	[3158] = Vector3.new(-415, 89, -246),
	[3159] = Vector3.new(-423, 96, -247),
	[3160] = Vector3.new(-424, 96, -235),
	[3161] = Vector3.new(-431, 96, -236),
	[3162] = Vector3.new(-433, 96, -245),
	[3163] = Vector3.new(-441, 103, -233),
	[3164] = Vector3.new(-436, 103, -206),
	[3165] = Vector3.new(-432, 110, -196),
	[3166] = Vector3.new(-406, 110, -196),
	[3167] = Vector3.new(-194, 87, -224),
	[3168] = Vector3.new(-141, 110, -224),
	[3169] = Vector3.new(-116, 118, -224),
	[3170] = Vector3.new(-117, 118, -186),
	[3171] = Vector3.new(-117, 118, -169),
	[3172] = Vector3.new(-95, 118, -166),
	[3173] = Vector3.new(-87, 118, -147),
	[3174] = Vector3.new(-87, 118, -95),
	[3175] = Vector3.new(-79, 118, -86),
	[3176] = Vector3.new(-103, 119, -81),
	[3177] = Vector3.new(17, 148, -83),
	[3178] = Vector3.new(84, 176, -81),
	[3179] = Vector3.new(99, 177, -71),
	[3180] = Vector3.new(45, 161, -71),
	[3181] = Vector3.new(17, 148, -71),
	[3182] = Vector3.new(-34, 125, -71),
	[3183] = Vector3.new(17, 148, -60),
	[3184] = Vector3.new(17, 88, -60),
	[3185] = Vector3.new(-88, 118, -125),
	[3186] = Vector3.new(-97, 127, -103),
	[3187] = Vector3.new(-97, 127, -122),
	[3188] = Vector3.new(-105, 128, -114),
	[3189] = Vector3.new(-118, 127, -114),
	[3190] = Vector3.new(-113, 119, -81),
	[3191] = Vector3.new(-113, 119, -71),
	[3192] = Vector3.new(-103, 119, -71),
	[3193] = Vector3.new(-454, 66, -8),
	[3194] = Vector3.new(-454, 66, 6),
	[3195] = Vector3.new(-365, 68, -66),
	[3196] = Vector3.new(-360, 68, -55),
	[3197] = Vector3.new(-358, 68, 55),
	[3198] = Vector3.new(-358, 68, 73),
	[3199] = Vector3.new(-378, 68, 70),
	[3200] = Vector3.new(-414, 63, 81),
	[3201] = Vector3.new(-327, 68, -70),
	[3202] = Vector3.new(-351, 68, -69),
	[3203] = Vector3.new(-317, 68, -65),
	[3204] = Vector3.new(-328, 54, -26),
	[3205] = Vector3.new(-328, 36, 21),
	[3206] = Vector3.new(-328, 20, 77),
	[3207] = Vector3.new(-350, 54, -26),
	[3208] = Vector3.new(-350, 36, 21),
	[3209] = Vector3.new(-350, 20, 77),
	[3210] = Vector3.new(-445, 42, 111),
	[3211] = Vector3.new(-392, 20, 111),
	[3212] = Vector3.new(-392, 20, 97),
	[3213] = Vector3.new(-419, 25, 103),
	[3214] = Vector3.new(-420, 23, 154),
	[3215] = Vector3.new(-420, 25, 140),
	[3216] = Vector3.new(-435, 41, 131),
	[3217] = Vector3.new(-436, 37, 157),
	[3218] = Vector3.new(-460, 41, 132),
	[3219] = Vector3.new(-472, 47, 130),
	[3220] = Vector3.new(-474, 60, 112),
	[3221] = Vector3.new(-449, 41, 143),
	[3222] = Vector3.new(-477, 48, 143),
	[3223] = Vector3.new(-446, 37, 160),
	[3224] = Vector3.new(-462, 37, 158),
	[3225] = Vector3.new(-483, 37, 162),
	[3226] = Vector3.new(-446, 30, 172),
	[3227] = Vector3.new(-464, 30, 168),
	[3228] = Vector3.new(-491, 30, 172),
	[3229] = Vector3.new(-456, 30, 165),
	[3230] = Vector3.new(-429, 30, 95),
	[3231] = Vector3.new(-439, 37, 91),
	[3232] = Vector3.new(-450, 37, 86),
	[3233] = Vector3.new(-464, 37, 86),
	[3234] = Vector3.new(-483, 37, 83),
	[3235] = Vector3.new(-426, 30, 85),
	[3236] = Vector3.new(-414, 26, 90),
	[3237] = Vector3.new(-407, 26, 126),
	[3238] = Vector3.new(-438, 30, 79),
	[3239] = Vector3.new(-458, 30, 81),
	[3240] = Vector3.new(-468, 30, 81),
	[3241] = Vector3.new(-263, 18, 159),
	[3242] = Vector3.new(-263, 18, 174),
	[3243] = Vector3.new(-278, 18, 174),
	[3244] = Vector3.new(-263, 18, 189),
	[3245] = Vector3.new(-278, 18, 189),
	[3246] = Vector3.new(-263, 18, 204),
	[3247] = Vector3.new(-278, 18, 204),
	[3248] = Vector3.new(-263, 18, 219),
	[3249] = Vector3.new(-278, 18, 219),
	[3250] = Vector3.new(-263, 18, 234),
	[3251] = Vector3.new(-278, 18, 234),
	[3252] = Vector3.new(-285, 18, 189),
	[3253] = Vector3.new(-285, 18, 204),
	[3254] = Vector3.new(-285, 18, 221),
	[3255] = Vector3.new(-268, 18, 247),
	[3256] = Vector3.new(-262, 18, 245),
	[3257] = Vector3.new(-268, 27, 262),
	[3258] = Vector3.new(-249, 27, 270),
	[3259] = Vector3.new(-251, 27, 253),
	[3260] = Vector3.new(-282, 20, 245),
	[3261] = Vector3.new(-263, 30, 134),
	[3262] = Vector3.new(-263, 50, 88),
	[3263] = Vector3.new(-238, 34, 77),
	[3264] = Vector3.new(-206, 34, 77),
	[3265] = Vector3.new(-194, 29, 63),
	[3266] = Vector3.new(-269, 51, 70),
	[3267] = Vector3.new(-275, 51, 58),
	[3268] = Vector3.new(-293, 51, 52),
	[3269] = Vector3.new(-312, 51, 52),
	[3270] = Vector3.new(-312, 69, 36),
	[3271] = Vector3.new(-315, 68, 5),
	[3272] = Vector3.new(-308, 68, 5),
	[3273] = Vector3.new(-280, 74, 0),
	[3274] = Vector3.new(-268, 74, 0),
	[3275] = Vector3.new(-251, 55, -1),
	[3276] = Vector3.new(-228, 55, -1),
	[3277] = Vector3.new(-260, 45, -52),
	[3278] = Vector3.new(-260, 45, -23),
	[3279] = Vector3.new(-260, 45, 3),
	[3280] = Vector3.new(-259, 45, 23),
	[3281] = Vector3.new(-267, 51, 81),
	[3282] = Vector3.new(-276, 51, 74),
	[3283] = Vector3.new(-287, 51, 73),
	[3284] = Vector3.new(-298, 51, 80),
	[3285] = Vector3.new(-311, 51, 80),
	[3286] = Vector3.new(-306, 68, -13),
	[3287] = Vector3.new(-298, 74, 4),
	[3288] = Vector3.new(-285, 74, 22),
	[3289] = Vector3.new(-317, 68, -26),
	[3290] = Vector3.new(-339, 44, 271),
	[3291] = Vector3.new(-321, 44, 271),
	[3292] = Vector3.new(-339, 66, 253),
	[3293] = Vector3.new(-397, 28, 128),
	[3294] = Vector3.new(-353, 73, 222),
	[3295] = Vector3.new(-353, 73, 213),
	[3296] = Vector3.new(-353, 73, 204),
	[3297] = Vector3.new(-184, 28, 53),
	[3298] = Vector3.new(-229, 35, 50),
	[3299] = Vector3.new(-227, 68, -54),
	[3300] = Vector3.new(-318, 51, 45),
	[3301] = Vector3.new(-307, 51, 44),
	[3302] = Vector3.new(-304, 52, 52),
	[3303] = Vector3.new(-340, 46, 256),
	[3304] = Vector3.new(-331, 46, 259),
	[3305] = Vector3.new(-350, 46, 259),
	[3306] = Vector3.new(-467, 47, 125),
	[3307] = Vector3.new(-471, 47, 125),
	[3308] = Vector3.new(-483, 47, 125),
	[3309] = Vector3.new(-483, 47, 130),
	[3310] = Vector3.new(-477, 47, 133),
	[3311] = Vector3.new(-468, 47, 134),
	[3312] = Vector3.new(-471, 116, -71),
	[3313] = Vector3.new(-456, 116, -71),
	[3314] = Vector3.new(-441, 116, -71),
	[3315] = Vector3.new(-426, 116, -71),
	[3316] = Vector3.new(-411, 116, -71),
	[3317] = Vector3.new(-396, 116, -71),
	[3320] = Vector3.new(-471, 116, -56),
	[3321] = Vector3.new(-456, 116, -56),
	[3322] = Vector3.new(-441, 116, -56),
	[3323] = Vector3.new(-426, 116, -56),
	[3324] = Vector3.new(-411, 116, -56),
	[3325] = Vector3.new(-396, 116, -56),
	[3326] = Vector3.new(-381, 116, -56),
	[3328] = Vector3.new(-471, 116, -41),
	[3329] = Vector3.new(-456, 116, -41),
	[3330] = Vector3.new(-441, 116, -41),
	[3331] = Vector3.new(-426, 116, -41),
	[3332] = Vector3.new(-411, 116, -41),
	[3333] = Vector3.new(-396, 116, -41),
	[3334] = Vector3.new(-381, 116, -41),
	[3335] = Vector3.new(-366, 116, -41),
	[3336] = Vector3.new(-471, 116, -26),
	[3337] = Vector3.new(-456, 116, -26),
	[3338] = Vector3.new(-441, 116, -26),
	[3339] = Vector3.new(-426, 116, -26),
	[3340] = Vector3.new(-411, 116, -26),
	[3341] = Vector3.new(-396, 116, -26),
	[3342] = Vector3.new(-381, 116, -26),
	[3343] = Vector3.new(-366, 116, -26),
	[3344] = Vector3.new(-471, 116, -11),
	[3345] = Vector3.new(-456, 116, -11),
	[3346] = Vector3.new(-441, 116, -11),
	[3347] = Vector3.new(-426, 116, -11),
	[3348] = Vector3.new(-411, 116, -11),
	[3349] = Vector3.new(-396, 116, -11),
	[3350] = Vector3.new(-381, 116, -11),
	[3351] = Vector3.new(-366, 116, -11),
	[3352] = Vector3.new(-471, 116, 4),
	[3353] = Vector3.new(-456, 116, 4),
	[3354] = Vector3.new(-441, 116, 4),
	[3355] = Vector3.new(-426, 116, 4),
	[3356] = Vector3.new(-411, 116, 4),
	[3357] = Vector3.new(-396, 116, 4),
	[3358] = Vector3.new(-381, 116, 4),
	[3359] = Vector3.new(-366, 116, 4),
	[3360] = Vector3.new(-471, 116, 19),
	[3361] = Vector3.new(-456, 116, 19),
	[3362] = Vector3.new(-441, 116, 19),
	[3363] = Vector3.new(-426, 116, 19),
	[3364] = Vector3.new(-411, 116, 19),
	[3365] = Vector3.new(-396, 116, 19),
	[3366] = Vector3.new(-381, 116, 19),
	[3367] = Vector3.new(-366, 116, 19),
	[3368] = Vector3.new(-471, 116, 34),
	[3370] = Vector3.new(-441, 116, 34),
	[3371] = Vector3.new(-426, 116, 34),
	[3372] = Vector3.new(-411, 116, 34),
	[3373] = Vector3.new(-396, 116, 34),
	[3374] = Vector3.new(-381, 116, 34),
	[3375] = Vector3.new(-366, 116, 34),
	[3376] = Vector3.new(-471, 116, 49),
	[3377] = Vector3.new(-456, 116, 49),
	[3378] = Vector3.new(-441, 116, 49),
	[3379] = Vector3.new(-426, 116, 49),
	[3380] = Vector3.new(-411, 116, 49),
	[3381] = Vector3.new(-396, 116, 49),
	[3382] = Vector3.new(-381, 116, 49),
	[3383] = Vector3.new(-366, 116, 49),
	[3384] = Vector3.new(-471, 116, 64),
	[3385] = Vector3.new(-456, 116, 64),
	[3386] = Vector3.new(-441, 116, 64),
	[3387] = Vector3.new(-426, 116, 64),
	[3388] = Vector3.new(-411, 116, 64),
	[3389] = Vector3.new(-396, 116, 64),
	[3390] = Vector3.new(-381, 116, 64),
	[3392] = Vector3.new(-463, 116, 40),
	[3393] = Vector3.new(-451, 116, 28),
	[3394] = Vector3.new(-457, 116, 33),
	[3395] = Vector3.new(16, 176, -88),
	[3396] = Vector3.new(-17, 176, -179),
	[3397] = Vector3.new(-39, 177, -189),
	[3398] = Vector3.new(-4, 176, -189),
	[3399] = Vector3.new(-51, 184, -210),
	[3400] = Vector3.new(-29, 184, -210),
	[3401] = Vector3.new(-2, 184, -210),
	[3402] = Vector3.new(-2, 184, -224),
	[3403] = Vector3.new(-34, 184, -227),
	[3404] = Vector3.new(-11, 184, -238),
	[3405] = Vector3.new(-39, 194, -241),
	[3406] = Vector3.new(-38, 206, -250),
	[3407] = Vector3.new(-130, 232, -250),
	[3408] = Vector3.new(-340, 134, -250),
	[3409] = Vector3.new(-340, 132, -265),
	[3410] = Vector3.new(-340, 132, -292),
	[3411] = Vector3.new(-340, 132, -301),
	[3412] = Vector3.new(-340, 132, -338),
	[3413] = Vector3.new(-340, 132, -349),
	[3414] = Vector3.new(-340, 132, -380),
	[3415] = Vector3.new(-20, 176, -188),
	[3416] = Vector3.new(-25, 176, -198),
	[3417] = Vector3.new(10, 179, -232),
	[3418] = Vector3.new(10, 179, -208),
	[3419] = Vector3.new(142, 182, -219),
	[3420] = Vector3.new(125, 182, -232),
	[3421] = Vector3.new(201, 162, -199),
	[3422] = Vector3.new(132, 170, -179),
	[3423] = Vector3.new(132, 170, -187),
	[3424] = Vector3.new(144, 169, -182),
	[3425] = Vector3.new(153, 160, -185),
	[3426] = Vector3.new(163, 160, -154),
	[3427] = Vector3.new(200, 160, -162),
	[3428] = Vector3.new(225, 160, -196),
	[3429] = Vector3.new(147, 160, -162),
	[3430] = Vector3.new(49, 229, -408),
	[3431] = Vector3.new(44, 232, -418),
	[3432] = Vector3.new(23, 229, -409),
	[3433] = Vector3.new(21, 232, -418),
	[3434] = Vector3.new(94, 229, -424),
	[3435] = Vector3.new(140, 229, -455),
	[3436] = Vector3.new(152, 231, -450),
	[3437] = Vector3.new(163, 231, -444),
	[3438] = Vector3.new(173, 241, -429),
	[3439] = Vector3.new(182, 241, -422),
	[3440] = Vector3.new(187, 248, -398),
	[3441] = Vector3.new(187, 248, -387),
	[3442] = Vector3.new(186, 256, -368),
	[3443] = Vector3.new(185, 256, -354),
	[3444] = Vector3.new(184, 263, -340),
	[3445] = Vector3.new(179, 263, -329),
	[3446] = Vector3.new(172, 273, -318),
	[3447] = Vector3.new(163, 273, -309),
	[3448] = Vector3.new(154, 279, -295),
	[3449] = Vector3.new(144, 279, -289),
	[3450] = Vector3.new(131, 285, -277),
	[3451] = Vector3.new(119, 285, -278),
	[3452] = Vector3.new(90, 310, -284),
	[3453] = Vector3.new(34, 304, -298),
	[3454] = Vector3.new(-18, 310, -283),
	[3455] = Vector3.new(-17, 313, -270),
	[3456] = Vector3.new(34, 304, -325),
	[3457] = Vector3.new(35, 199, -330),
	[3458] = Vector3.new(21, 192, -300),
	[3459] = Vector3.new(11, 195, -301),
	[3460] = Vector3.new(-46, 195, -303),
	[3461] = Vector3.new(-86, 183, -323),
	[3462] = Vector3.new(-92, 183, -296),
	[3463] = Vector3.new(-60, 183, -305),
	[3464] = Vector3.new(33, 236, -512),
	[3465] = Vector3.new(-494, 52, 410),
	[3466] = Vector3.new(-300, 17, 343),
	[3467] = Vector3.new(-324, 33, 349),
	[3468] = Vector3.new(-413, 50, 412),
	[3469] = Vector3.new(-434, 50, 407),
	[3470] = Vector3.new(-380, 72, 458),
	[3471] = Vector3.new(-381, 72, 446),
	[3472] = Vector3.new(-406, 50, 387),
	[3473] = Vector3.new(-320, 95, 471),
	[3474] = Vector3.new(-320, 95, 481),
	[3475] = Vector3.new(-320, 95, 491),
	[3476] = Vector3.new(-320, 95, 501),
	[3477] = Vector3.new(-320, 95, 511),
	[3478] = Vector3.new(-328, 95, 471),
	[3479] = Vector3.new(-328, 95, 481),
	[3480] = Vector3.new(-328, 95, 491),
	[3481] = Vector3.new(-328, 95, 501),
	[3482] = Vector3.new(-328, 95, 511),
	[3483] = Vector3.new(-328, 95, 521),
	[3484] = Vector3.new(-336, 95, 471),
	[3485] = Vector3.new(-336, 95, 481),
	[3486] = Vector3.new(-336, 95, 491),
	[3487] = Vector3.new(-336, 95, 501),
	[3488] = Vector3.new(-336, 95, 511),
	[3489] = Vector3.new(-336, 95, 521),
	[3490] = Vector3.new(-344, 95, 471),
	[3491] = Vector3.new(-344, 95, 481),
	[3492] = Vector3.new(-344, 95, 491),
	[3493] = Vector3.new(-344, 95, 501),
	[3494] = Vector3.new(-344, 95, 511),
	[3495] = Vector3.new(-344, 95, 521),
	[3496] = Vector3.new(-352, 95, 471),
	[3497] = Vector3.new(-352, 95, 481),
	[3498] = Vector3.new(-352, 95, 491),
	[3499] = Vector3.new(-352, 95, 501),
	[3500] = Vector3.new(-352, 95, 511),
	[3501] = Vector3.new(-352, 95, 521),
	[3502] = Vector3.new(-360, 95, 471),
	[3503] = Vector3.new(-360, 95, 481),
	[3504] = Vector3.new(-360, 95, 491),
	[3505] = Vector3.new(-360, 95, 501),
	[3506] = Vector3.new(-360, 95, 511),
	[3507] = Vector3.new(-360, 95, 521),
	[3508] = Vector3.new(-368, 95, 471),
	[3509] = Vector3.new(-368, 95, 481),
	[3510] = Vector3.new(-368, 95, 491),
	[3511] = Vector3.new(-368, 95, 501),
	[3512] = Vector3.new(-368, 95, 511),
	[3513] = Vector3.new(-376, 95, 471),
	[3514] = Vector3.new(-376, 95, 481),
	[3515] = Vector3.new(-376, 95, 491),
	[3516] = Vector3.new(-376, 95, 501),
	[3517] = Vector3.new(-376, 95, 511),
	[3518] = Vector3.new(-384, 95, 471),
	[3519] = Vector3.new(-384, 95, 481),
	[3520] = Vector3.new(-384, 95, 491),
	[3521] = Vector3.new(-384, 95, 501),
	[3522] = Vector3.new(-392, 95, 471),
	[3523] = Vector3.new(-392, 95, 481),
	[3524] = Vector3.new(-392, 95, 491),
	[3525] = Vector3.new(-392, 95, 501),
	[3526] = Vector3.new(-400, 95, 471),
	[3527] = Vector3.new(-400, 95, 481),
	[3528] = Vector3.new(-400, 95, 491),
	[3529] = Vector3.new(-400, 95, 501),
	[3530] = Vector3.new(-408, 95, 471),
	[3531] = Vector3.new(-408, 95, 481),
	[3532] = Vector3.new(-408, 95, 491),
	[3533] = Vector3.new(-416, 95, 471),
	[3534] = Vector3.new(-416, 95, 481),
	[3535] = Vector3.new(-416, 95, 491),
	[3536] = Vector3.new(-424, 95, 471),
	[3537] = Vector3.new(-424, 95, 481),
	[3538] = Vector3.new(-432, 95, 471),
	[3539] = Vector3.new(-432, 95, 481),
	[3540] = Vector3.new(-344, 95, 528),
	[3541] = Vector3.new(-433, 109, 604),
	[3542] = Vector3.new(-433, 109, 594),
	[3543] = Vector3.new(-433, 109, 584),
	[3544] = Vector3.new(-433, 109, 574),
	[3545] = Vector3.new(-433, 109, 564),
	[3546] = Vector3.new(-433, 109, 554),
	[3547] = Vector3.new(-433, 109, 544),
	[3548] = Vector3.new(-433, 109, 534),
	[3549] = Vector3.new(-433, 109, 524),
	[3550] = Vector3.new(-433, 109, 514),
	[3551] = Vector3.new(-433, 109, 504),
	[3552] = Vector3.new(-433, 109, 494),
	[3553] = Vector3.new(-423, 109, 604),
	[3554] = Vector3.new(-423, 109, 594),
	[3555] = Vector3.new(-423, 109, 584),
	[3556] = Vector3.new(-423, 109, 574),
	[3557] = Vector3.new(-423, 109, 564),
	[3558] = Vector3.new(-423, 109, 554),
	[3559] = Vector3.new(-423, 109, 544),
	[3560] = Vector3.new(-423, 109, 534),
	[3561] = Vector3.new(-423, 109, 524),
	[3562] = Vector3.new(-423, 109, 514),
	[3563] = Vector3.new(-423, 109, 504),
	[3564] = Vector3.new(-413, 109, 594),
	[3565] = Vector3.new(-413, 109, 584),
	[3566] = Vector3.new(-413, 109, 574),
	[3568] = Vector3.new(-413, 109, 554),
	[3569] = Vector3.new(-413, 109, 544),
	[3570] = Vector3.new(-413, 109, 534),
	[3571] = Vector3.new(-413, 109, 524),
	[3572] = Vector3.new(-413, 109, 514),
	[3573] = Vector3.new(-403, 109, 584),
	[3574] = Vector3.new(-403, 109, 574),
	[3576] = Vector3.new(-403, 109, 554),
	[3577] = Vector3.new(-403, 109, 544),
	[3578] = Vector3.new(-403, 109, 534),
	[3579] = Vector3.new(-403, 109, 524),
	[3580] = Vector3.new(-403, 109, 514),
	[3581] = Vector3.new(-393, 109, 574),
	[3583] = Vector3.new(-393, 109, 554),
	[3584] = Vector3.new(-393, 109, 544),
	[3585] = Vector3.new(-393, 109, 534),
	[3586] = Vector3.new(-393, 109, 524),
	[3587] = Vector3.new(-393, 109, 514),
	[3588] = Vector3.new(-383, 109, 564),
	[3589] = Vector3.new(-383, 109, 554),
	[3590] = Vector3.new(-383, 109, 544),
	[3591] = Vector3.new(-383, 109, 534),
	[3592] = Vector3.new(-383, 109, 524),
	[3593] = Vector3.new(-373, 109, 554),
	[3594] = Vector3.new(-373, 109, 544),
	[3595] = Vector3.new(-373, 109, 534),
	[3596] = Vector3.new(-373, 109, 524),
	[3597] = Vector3.new(-363, 109, 544),
	[3598] = Vector3.new(-363, 109, 534),
	[3599] = Vector3.new(-353, 109, 534),
	[3600] = Vector3.new(-413, 109, 504),
	[3601] = Vector3.new(-184, 72, 509),
	[3602] = Vector3.new(-138, 72, 499),
	[3603] = Vector3.new(-178, 73, 533),
	[3604] = Vector3.new(-368, 81, 459),
	[3605] = Vector3.new(-368, 81, 449),
	[3606] = Vector3.new(-483, 142, 411),
	[3607] = Vector3.new(-543, 123, 462),
	[3608] = Vector3.new(-534, 123, 462),
	[3609] = Vector3.new(-525, 123, 462),
	[3610] = Vector3.new(-516, 123, 462),
	[3611] = Vector3.new(-507, 123, 462),
	[3612] = Vector3.new(-498, 123, 462),
	[3613] = Vector3.new(-489, 123, 462),
	[3614] = Vector3.new(-480, 123, 462),
	[3615] = Vector3.new(-471, 123, 462),
	[3616] = Vector3.new(-462, 123, 462),
	[3617] = Vector3.new(-453, 123, 462),
	[3618] = Vector3.new(-444, 123, 462),
	[3619] = Vector3.new(-204, 17, 370),
	[3620] = Vector3.new(-315, 82, 415),
	[3621] = Vector3.new(-285, 79, 416),
	[3622] = Vector3.new(-370, 88, 436),
	[3623] = Vector3.new(-352, 89, 431),
	[3624] = Vector3.new(-334, 89, 423),
	[3625] = Vector3.new(-335, 88, 406),
	[3626] = Vector3.new(-350, 88, 411),
	[3627] = Vector3.new(-371, 87, 420),
	[3628] = Vector3.new(-378, 81, 410),
	[3629] = Vector3.new(-387, 81, 395),
	[3630] = Vector3.new(-393, 81, 374),
	[3631] = Vector3.new(-398, 92, 361),
	[3632] = Vector3.new(-410, 101, 349),
	[3633] = Vector3.new(-394, 91, 348),
	[3634] = Vector3.new(-394, 90, 308),
	[3635] = Vector3.new(-353, 46, 350),
	[3636] = Vector3.new(-458, 122, 347),
	[3637] = Vector3.new(131, 65, 281),
	[3638] = Vector3.new(142, 65, 270),
	[3639] = Vector3.new(114, 65, 296),
	[3640] = Vector3.new(152, 65, 259),
	[3641] = Vector3.new(121, 65, 259),
	[3642] = Vector3.new(127, 65, 311),
	[3643] = Vector3.new(146, 65, 297),
	[3644] = Vector3.new(129, 65, 335),
	[3645] = Vector3.new(173, 66, 309),
	[3646] = Vector3.new(175, 65, 329),
	[3647] = Vector3.new(157, 65, 345),
	[3648] = Vector3.new(165, 71, 353),
	[3649] = Vector3.new(182, 71, 338),
	[3650] = Vector3.new(192, 71, 351),
	[3651] = Vector3.new(177, 71, 364),
	[3652] = Vector3.new(197, 77, 357),
	[3653] = Vector3.new(183, 77, 370),
	[3654] = Vector3.new(204, 77, 391),
	[3655] = Vector3.new(216, 77, 381),
	[3656] = Vector3.new(221, 84, 387),
	[3657] = Vector3.new(209, 84, 397),
	[3658] = Vector3.new(236, 84, 407),
	[3659] = Vector3.new(228, 84, 414),
	[3660] = Vector3.new(242, 89, 414),
	[3661] = Vector3.new(234, 89, 420),
	[3662] = Vector3.new(252, 91, 435),
	[3663] = Vector3.new(158, 65, 327),
	[3664] = Vector3.new(276, 25251, -715),
	[3665] = Vector3.new(284, 25253, -723),
	[3666] = Vector3.new(277, 25255, -730),
	[3667] = Vector3.new(271, 25257, -725),
	[3668] = Vector3.new(263, 25255, -730),
	[3669] = Vector3.new(256, 25253, -723),
	[3670] = Vector3.new(264, 25251, -714),
	[3671] = Vector3.new(271, 25283, -837),
	[3672] = Vector3.new(271, 25292, -844),
	[3673] = Vector3.new(258, 25285, -846),
	[3674] = Vector3.new(263, 25292, -848),
	[3675] = Vector3.new(285, 25285, -846),
	[3676] = Vector3.new(280, 25292, -848),
	[3677] = Vector3.new(286, 25290, -866),
	[3678] = Vector3.new(258, 25290, -866),
	[3679] = Vector3.new(271, 25292, -866),
	[3681] = Vector3.new(172, 66, -83),
	[3682] = Vector3.new(74, 19, 38),
	[3686] = Vector3.new(-326, 66, 253),
	[3689] = Vector3.new(-228, 2, 266),
}
end a.bQ=function()local ab=a.cache.bQ if not ab then ab={c=aa()}a.cache.bQ=ab end return ab.c end end do local function aa()a.b()

const ac = a.bP()

const ad= a.bQ()
local ae

const af= {
	workspace.Map,
	workspace.Gates,
	workspace:FindFirstChild"Leaderboards",
}

for ag, ah in workspace.Decorations:GetDescendants() do
	if ah:IsA"Model"then
		table.insert(af, ah)
	end
end

const ag = RaycastParams.new()
ag.FilterDescendantsInstances = af
ag.FilterType = Enum.RaycastFilterType.Include
ag.RespectCanCollide = true

const ah = 100
const ai = ah * ah

const function aj(
	ak,
	al,
	am,
	an
)
if am == ad then
		const ao = ae or ac(ad)
		ae = ao

const ap = ao(ak, ah, ag, an)
		return ap, if ap and al then ao(al, nil, nil, an) else nil
	end

local ao
local ap = ai

local aq
local ar = math.huge

for as, at in am do
		if an and an[as] then
			continue
		end

const au = at - ak
		const av = au:Dot(au)

if av < ap and not workspace:Raycast(ak, au, ag) then
			ao = as
			ap = av
		end

if al then
			const aw = al - at
			const ax = aw:Dot(aw)

if ax < ar then
				aq = as
				ar = ax
			end
		end
	end

return ao, aq
end

const function ak(al, am)
return workspace:Raycast(al, am - al, ag) ~= nil
end

return {
	Find = aj,
	HasObstacle = ak,
}
end a.bR=function()local ab=a.cache.bR if not ab then ab={c=aa()}a.cache.bR=ab end return ab.c end end do local function aa()
return {
	[1] = {
		[2] = "",
		[8] = "",
		[9] = "",
		[2745] = "",
	},
	[2] = {
		[1] = "",
		[3] = "",
		[8] = "",
		[9] = "",
		[10] = "",
	},
	[3] = {
		[2] = "",
		[4] = "",
		[9] = "",
		[10] = "",
		[11] = "",
	},
	[4] = {
		[3] = "",
		[5] = "",
		[10] = "",
		[11] = "",
		[12] = "",
	},
	[5] = {
		[4] = "",
		[6] = "",
		[11] = "",
		[12] = "",
		[13] = "",
	},
	[6] = {
		[5] = "",
		[7] = "",
		[12] = "",
		[13] = "",
		[14] = "",
	},
	[7] = {
		[6] = "",
		[13] = "",
		[14] = "",
	},
	[8] = {
		[1] = "",
		[2] = "",
		[9] = "",
		[15] = "",
		[16] = "",
		[2745] = "",
		[2768] = "",
	},
	[9] = {
		[1] = "",
		[2] = "",
		[3] = "",
		[8] = "",
		[10] = "",
		[15] = "",
		[16] = "",
		[17] = "",
	},
	[10] = {
		[2] = "",
		[3] = "",
		[4] = "",
		[9] = "",
		[11] = "",
		[16] = "",
		[17] = "",
		[18] = "",
	},
	[11] = {
		[3] = "",
		[4] = "",
		[5] = "",
		[10] = "",
		[12] = "",
		[17] = "",
		[18] = "",
		[19] = "",
	},
	[12] = {
		[4] = "",
		[5] = "",
		[6] = "",
		[11] = "",
		[13] = "",
		[18] = "",
		[19] = "",
		[20] = "",
	},
	[13] = {
		[5] = "",
		[6] = "",
		[7] = "",
		[12] = "",
		[14] = "",
		[19] = "",
		[20] = "",
		[21] = "",
	},
	[14] = {
		[6] = "",
		[7] = "",
		[13] = "",
		[20] = "",
		[21] = "",
	},
	[15] = {
		[8] = "",
		[9] = "",
		[16] = "",
		[22] = "",
		[23] = "",
		[2745] = "",
		[2768] = "",
	},
	[16] = {
		[8] = "",
		[9] = "",
		[10] = "",
		[15] = "",
		[17] = "",
		[22] = "",
		[23] = "",
		[24] = "",
	},
	[17] = {
		[9] = "",
		[10] = "",
		[11] = "",
		[16] = "",
		[18] = "",
		[23] = "",
		[24] = "",
		[25] = "",
	},
	[18] = {
		[10] = "",
		[11] = "",
		[12] = "",
		[17] = "",
		[19] = "",
		[24] = "",
		[25] = "",
		[26] = "",
	},
	[19] = {
		[11] = "",
		[12] = "",
		[13] = "",
		[18] = "",
		[20] = "",
		[25] = "",
		[26] = "",
		[27] = "",
	},
	[20] = {
		[12] = "",
		[13] = "",
		[14] = "",
		[19] = "",
		[21] = "",
		[26] = "",
		[27] = "",
		[28] = "",
	},
	[21] = {
		[13] = "",
		[14] = "",
		[20] = "",
		[27] = "",
		[28] = "",
	},
	[22] = {
		[15] = "",
		[16] = "",
		[23] = "",
		[2762] = "",
		[2763] = "",
		[2768] = "",
	},
	[23] = {
		[15] = "",
		[16] = "",
		[17] = "",
		[22] = "",
		[24] = "",
		[31] = "",
		[2763] = "",
	},
	[24] = {
		[16] = "",
		[17] = "",
		[18] = "",
		[23] = "",
		[25] = "",
		[31] = "",
		[32] = "",
	},
	[25] = {
		[17] = "",
		[18] = "",
		[19] = "",
		[24] = "",
		[26] = "",
		[31] = "",
		[32] = "",
		[33] = "",
	},
	[26] = {
		[18] = "",
		[19] = "",
		[20] = "",
		[25] = "",
		[27] = "",
		[32] = "",
		[33] = "",
		[34] = "",
	},
	[27] = {
		[19] = "",
		[20] = "",
		[21] = "",
		[26] = "",
		[28] = "",
		[33] = "",
		[34] = "",
		[35] = "",
	},
	[28] = {
		[20] = "",
		[21] = "",
		[27] = "",
		[34] = "",
		[35] = "",
	},
	[31] = {
		[23] = "",
		[24] = "",
		[25] = "",
		[32] = "",
		[38] = "",
		[39] = "",
		[2763] = "",
	},
	[32] = {
		[24] = "",
		[25] = "",
		[26] = "",
		[31] = "",
		[33] = "",
		[38] = "",
		[39] = "",
		[40] = "",
	},
	[33] = {
		[25] = "",
		[26] = "",
		[27] = "",
		[32] = "",
		[34] = "",
		[39] = "",
		[40] = "",
		[41] = "",
	},
	[34] = {
		[26] = "",
		[27] = "",
		[28] = "",
		[33] = "",
		[35] = "",
		[40] = "",
		[41] = "",
		[42] = "",
	},
	[35] = {
		[27] = "",
		[28] = "",
		[34] = "",
		[41] = "",
		[42] = "",
	},
	[38] = {
		[31] = "",
		[32] = "",
		[39] = "",
		[2763] = "",
		[2764] = "",
		[2765] = "",
		[2790] = "",
		[2791] = "",
	},
	[39] = {
		[31] = "",
		[32] = "",
		[33] = "",
		[38] = "",
		[40] = "",
		[2765] = "",
		[2790] = "",
		[2791] = "",
	},
	[40] = {
		[32] = "",
		[33] = "",
		[34] = "",
		[39] = "",
		[41] = "",
		[2765] = "",
		[2788] = "",
		[2790] = "",
	},
	[41] = {
		[33] = "",
		[34] = "",
		[35] = "",
		[40] = "",
		[42] = "",
		[2787] = "",
		[2788] = "",
		[2790] = "",
	},
	[42] = {
		[34] = "",
		[35] = "",
		[41] = "",
		[2787] = "",
		[2788] = "",
	},
	[43] = {
		[44] = "",
		[49] = "",
		[50] = "",
	},
	[44] = {
		[43] = "",
		[45] = "",
		[50] = "",
		[51] = "",
		[130] = "",
		[139] = "",
		[140] = "",
	},
	[45] = {
		[44] = "",
		[46] = "",
		[50] = "",
		[51] = "",
		[52] = "",
		[130] = "",
		[139] = "",
		[140] = "",
		[141] = "",
	},
	[46] = {
		[45] = "",
		[47] = "",
		[51] = "",
		[52] = "",
		[53] = "",
		[140] = "",
		[141] = "",
		[142] = "",
	},
	[47] = {
		[46] = "",
		[48] = "",
		[52] = "",
		[53] = "",
		[54] = "",
		[141] = "",
		[142] = "",
		[143] = "",
	},
	[48] = {
		[47] = "",
		[53] = "",
		[54] = "",
		[142] = "",
		[143] = "",
		[144] = "",
	},
	[49] = {
		[43] = "",
		[50] = "",
		[56] = "",
		[2982] = "",
	},
	[50] = {
		[43] = "",
		[44] = "",
		[45] = "",
		[49] = "",
		[51] = "",
		[56] = "",
		[57] = "",
	},
	[51] = {
		[44] = "",
		[45] = "",
		[46] = "",
		[50] = "",
		[52] = "",
		[56] = "",
		[57] = "",
		[58] = "",
	},
	[52] = {
		[45] = "",
		[46] = "",
		[47] = "",
		[51] = "",
		[53] = "",
		[57] = "",
		[58] = "",
		[59] = "",
	},
	[53] = {
		[46] = "",
		[47] = "",
		[48] = "",
		[52] = "",
		[54] = "",
		[58] = "",
		[59] = "",
		[60] = "",
	},
	[54] = {
		[47] = "",
		[48] = "",
		[53] = "",
		[59] = "",
		[60] = "",
		[142] = "",
		[143] = "",
		[144] = "",
	},
	[55] = {
		[56] = "",
		[61] = "",
		[62] = "",
	},
	[56] = {
		[49] = "",
		[50] = "",
		[51] = "",
		[55] = "",
		[57] = "",
		[61] = "",
		[62] = "",
		[63] = "",
	},
	[57] = {
		[50] = "",
		[51] = "",
		[52] = "",
		[56] = "",
		[58] = "",
		[62] = "",
		[63] = "",
		[64] = "",
	},
	[58] = {
		[51] = "",
		[52] = "",
		[53] = "",
		[57] = "",
		[59] = "",
		[63] = "",
		[64] = "",
		[65] = "",
	},
	[59] = {
		[52] = "",
		[53] = "",
		[54] = "",
		[58] = "",
		[60] = "",
		[64] = "",
		[65] = "",
		[66] = "",
	},
	[60] = {
		[53] = "",
		[54] = "",
		[59] = "",
		[65] = "",
		[66] = "",
	},
	[61] = {
		[55] = "",
		[56] = "",
		[62] = "",
		[67] = "",
		[68] = "",
	},
	[62] = {
		[55] = "",
		[56] = "",
		[57] = "",
		[61] = "",
		[63] = "",
		[67] = "",
		[68] = "",
		[69] = "",
	},
	[63] = {
		[56] = "",
		[57] = "",
		[58] = "",
		[62] = "",
		[64] = "",
		[68] = "",
		[69] = "",
		[70] = "",
	},
	[64] = {
		[57] = "",
		[58] = "",
		[59] = "",
		[63] = "",
		[65] = "",
		[69] = "",
		[70] = "",
		[71] = "",
	},
	[65] = {
		[58] = "",
		[59] = "",
		[60] = "",
		[64] = "",
		[66] = "",
		[70] = "",
		[71] = "",
		[72] = "",
	},
	[66] = {
		[59] = "",
		[60] = "",
		[65] = "",
		[71] = "",
		[72] = "",
	},
	[67] = {
		[61] = "",
		[62] = "",
		[68] = "",
		[73] = "",
		[74] = "",
	},
	[68] = {
		[61] = "",
		[62] = "",
		[63] = "",
		[67] = "",
		[69] = "",
		[73] = "",
		[74] = "",
		[75] = "",
	},
	[69] = {
		[62] = "",
		[63] = "",
		[64] = "",
		[68] = "",
		[70] = "",
		[74] = "",
		[75] = "",
		[76] = "",
	},
	[70] = {
		[63] = "",
		[64] = "",
		[65] = "",
		[69] = "",
		[71] = "",
		[75] = "",
		[76] = "",
		[77] = "",
	},
	[71] = {
		[64] = "",
		[65] = "",
		[66] = "",
		[70] = "",
		[72] = "",
		[76] = "",
		[77] = "",
		[78] = "",
	},
	[72] = {
		[65] = "",
		[66] = "",
		[71] = "",
		[77] = "",
		[78] = "",
	},
	[73] = {
		[67] = "",
		[68] = "",
		[74] = "",
		[79] = "",
		[80] = "",
	},
	[74] = {
		[67] = "",
		[68] = "",
		[69] = "",
		[73] = "",
		[75] = "",
		[79] = "",
		[80] = "",
		[81] = "",
	},
	[75] = {
		[68] = "",
		[69] = "",
		[70] = "",
		[74] = "",
		[76] = "",
		[80] = "",
		[81] = "",
		[82] = "",
	},
	[76] = {
		[69] = "",
		[70] = "",
		[71] = "",
		[75] = "",
		[77] = "",
		[81] = "",
		[82] = "",
		[83] = "",
	},
	[77] = {
		[70] = "",
		[71] = "",
		[72] = "",
		[76] = "",
		[78] = "",
		[82] = "",
		[83] = "",
		[84] = "",
	},
	[78] = {
		[71] = "",
		[72] = "",
		[77] = "",
		[83] = "",
		[84] = "",
		[163] = "",
	},
	[79] = {
		[73] = "",
		[74] = "",
		[80] = "",
		[85] = "",
		[86] = "",
	},
	[80] = {
		[73] = "",
		[74] = "",
		[75] = "",
		[79] = "",
		[81] = "",
		[85] = "",
		[86] = "",
		[87] = "",
	},
	[81] = {
		[74] = "",
		[75] = "",
		[76] = "",
		[80] = "",
		[82] = "",
		[86] = "",
		[87] = "",
		[88] = "",
	},
	[82] = {
		[75] = "",
		[76] = "",
		[77] = "",
		[81] = "",
		[83] = "",
		[87] = "",
		[88] = "",
		[89] = "",
	},
	[83] = {
		[76] = "",
		[77] = "",
		[78] = "",
		[82] = "",
		[84] = "",
		[88] = "",
		[89] = "",
		[90] = "",
	},
	[84] = {
		[77] = "",
		[78] = "",
		[83] = "",
		[89] = "",
		[90] = "",
		[163] = "",
		[167] = "",
	},
	[85] = {
		[79] = "",
		[80] = "",
		[86] = "",
		[91] = "",
	},
	[86] = {
		[79] = "",
		[80] = "",
		[81] = "",
		[85] = "",
		[87] = "",
		[92] = "",
		[93] = "",
	},
	[87] = {
		[80] = "",
		[81] = "",
		[82] = "",
		[86] = "",
		[88] = "",
		[92] = "",
		[93] = "",
		[94] = "",
	},
	[88] = {
		[81] = "",
		[82] = "",
		[83] = "",
		[87] = "",
		[89] = "",
		[93] = "",
		[94] = "",
		[95] = "",
	},
	[89] = {
		[82] = "",
		[83] = "",
		[84] = "",
		[88] = "",
		[90] = "",
		[94] = "",
		[95] = "",
		[96] = "",
	},
	[90] = {
		[83] = "",
		[84] = "",
		[89] = "",
		[95] = "",
		[96] = "",
		[163] = "",
		[167] = "",
		[171] = "",
	},
	[91] = {
		[85] = "",
		[92] = "",
		[97] = "",
	},
	[92] = {
		[86] = "",
		[87] = "",
		[91] = "",
		[93] = "",
		[98] = "",
		[99] = "",
	},
	[93] = {
		[86] = "",
		[87] = "",
		[88] = "",
		[92] = "",
		[94] = "",
		[98] = "",
		[99] = "",
		[100] = "",
	},
	[94] = {
		[87] = "",
		[88] = "",
		[89] = "",
		[93] = "",
		[95] = "",
		[99] = "",
		[100] = "",
		[101] = "",
	},
	[95] = {
		[88] = "",
		[89] = "",
		[90] = "",
		[94] = "",
		[96] = "",
		[100] = "",
		[101] = "",
		[102] = "",
	},
	[96] = {
		[89] = "",
		[90] = "",
		[95] = "",
		[101] = "",
		[102] = "",
		[167] = "",
		[171] = "",
	},
	[97] = {
		[91] = "",
		[98] = "",
	},
	[98] = {
		[92] = "",
		[93] = "",
		[97] = "",
		[99] = "",
	},
	[99] = {
		[92] = "",
		[93] = "",
		[94] = "",
		[98] = "",
		[100] = "",
	},
	[100] = {
		[93] = "",
		[94] = "",
		[95] = "",
		[99] = "",
		[101] = "",
		[2905] = "",
	},
	[101] = {
		[94] = "",
		[95] = "",
		[96] = "",
		[100] = "",
		[102] = "",
	},
	[102] = {
		[95] = "",
		[96] = "",
		[101] = "",
		[171] = "",
	},
	[103] = {
		[104] = "",
		[112] = "",
		[113] = "",
		[2460] = "",
		[2461] = "",
		[2462] = "",
	},
	[104] = {
		[103] = "",
		[105] = "",
		[112] = "",
		[113] = "",
		[114] = "",
		[2461] = "",
		[2462] = "",
		[2463] = "",
	},
	[105] = {
		[104] = "",
		[106] = "",
		[113] = "",
		[114] = "",
		[115] = "",
		[2462] = "",
		[2463] = "",
		[2464] = "",
	},
	[106] = {
		[105] = "",
		[107] = "",
		[114] = "",
		[115] = "",
		[116] = "",
		[2463] = "",
		[2464] = "",
		[2465] = "",
	},
	[107] = {
		[106] = "",
		[108] = "",
		[115] = "",
		[116] = "",
		[117] = "",
		[2464] = "",
		[2465] = "",
		[2466] = "",
	},
	[108] = {
		[107] = "",
		[109] = "",
		[116] = "",
		[117] = "",
		[118] = "",
		[2465] = "",
		[2466] = "",
		[2467] = "",
	},
	[109] = {
		[108] = "",
		[110] = "",
		[117] = "",
		[118] = "",
		[119] = "",
		[2466] = "",
		[2467] = "",
		[2468] = "",
	},
	[110] = {
		[109] = "",
		[118] = "",
		[119] = "",
		[2467] = "",
		[2468] = "",
		[2989] = "",
	},
	[112] = {
		[103] = "",
		[104] = "",
		[113] = "",
		[121] = "",
		[122] = "",
	},
	[113] = {
		[103] = "",
		[104] = "",
		[105] = "",
		[112] = "",
		[114] = "",
		[121] = "",
		[122] = "",
		[123] = "",
	},
	[114] = {
		[104] = "",
		[105] = "",
		[106] = "",
		[113] = "",
		[115] = "",
		[122] = "",
		[123] = "",
		[124] = "",
	},
	[115] = {
		[105] = "",
		[106] = "",
		[107] = "",
		[114] = "",
		[116] = "",
		[123] = "",
		[124] = "",
		[125] = "",
	},
	[116] = {
		[106] = "",
		[107] = "",
		[108] = "",
		[115] = "",
		[117] = "",
		[124] = "",
		[125] = "",
		[126] = "",
	},
	[117] = {
		[107] = "",
		[108] = "",
		[109] = "",
		[116] = "",
		[118] = "",
		[125] = "",
		[126] = "",
		[127] = "",
	},
	[118] = {
		[108] = "",
		[109] = "",
		[110] = "",
		[117] = "",
		[119] = "",
		[126] = "",
		[127] = "",
		[128] = "",
	},
	[119] = {
		[109] = "",
		[110] = "",
		[118] = "",
		[127] = "",
		[128] = "",
	},
	[121] = {
		[112] = "",
		[113] = "",
		[122] = "",
		[130] = "",
		[131] = "",
	},
	[122] = {
		[112] = "",
		[113] = "",
		[114] = "",
		[121] = "",
		[123] = "",
		[130] = "",
		[131] = "",
		[132] = "",
	},
	[123] = {
		[113] = "",
		[114] = "",
		[115] = "",
		[122] = "",
		[124] = "",
		[131] = "",
		[132] = "",
		[133] = "",
	},
	[124] = {
		[114] = "",
		[115] = "",
		[116] = "",
		[123] = "",
		[125] = "",
		[132] = "",
		[133] = "",
		[134] = "",
	},
	[125] = {
		[115] = "",
		[116] = "",
		[117] = "",
		[124] = "",
		[126] = "",
		[133] = "",
		[134] = "",
		[135] = "",
	},
	[126] = {
		[116] = "",
		[117] = "",
		[118] = "",
		[125] = "",
		[127] = "",
		[134] = "",
		[135] = "",
		[136] = "",
	},
	[127] = {
		[117] = "",
		[118] = "",
		[119] = "",
		[126] = "",
		[128] = "",
		[135] = "",
		[136] = "",
		[137] = "",
		[3682] = "",
	},
	[128] = {
		[118] = "",
		[119] = "",
		[127] = "",
		[136] = "",
		[137] = "",
	},
	[130] = {
		[44] = "",
		[45] = "",
		[121] = "",
		[122] = "",
		[131] = "",
		[139] = "",
		[140] = "",
	},
	[131] = {
		[121] = "",
		[122] = "",
		[123] = "",
		[130] = "",
		[132] = "",
		[139] = "",
		[140] = "",
		[141] = "",
	},
	[132] = {
		[122] = "",
		[123] = "",
		[124] = "",
		[131] = "",
		[133] = "",
		[140] = "",
		[141] = "",
		[142] = "",
	},
	[133] = {
		[123] = "",
		[124] = "",
		[125] = "",
		[132] = "",
		[134] = "",
		[141] = "",
		[142] = "",
		[143] = "",
	},
	[134] = {
		[124] = "",
		[125] = "",
		[126] = "",
		[133] = "",
		[135] = "",
		[142] = "",
		[143] = "",
		[144] = "",
	},
	[135] = {
		[125] = "",
		[126] = "",
		[127] = "",
		[134] = "",
		[136] = "",
		[143] = "",
		[144] = "",
	},
	[136] = {
		[126] = "",
		[127] = "",
		[128] = "",
		[135] = "",
		[137] = "",
		[144] = "",
		[3682] = "",
	},
	[137] = {
		[127] = "",
		[128] = "",
		[136] = "",
		[3682] = "",
	},
	[139] = {
		[44] = "",
		[45] = "",
		[130] = "",
		[131] = "",
		[140] = "",
	},
	[140] = {
		[44] = "",
		[45] = "",
		[46] = "",
		[130] = "",
		[131] = "",
		[132] = "",
		[139] = "",
		[141] = "",
	},
	[141] = {
		[45] = "",
		[46] = "",
		[47] = "",
		[131] = "",
		[132] = "",
		[133] = "",
		[140] = "",
		[142] = "",
	},
	[142] = {
		[46] = "",
		[47] = "",
		[48] = "",
		[54] = "",
		[132] = "",
		[133] = "",
		[134] = "",
		[141] = "",
		[143] = "",
	},
	[143] = {
		[47] = "",
		[48] = "",
		[54] = "",
		[133] = "",
		[134] = "",
		[135] = "",
		[142] = "",
		[144] = "",
	},
	[144] = {
		[48] = "",
		[54] = "",
		[134] = "",
		[135] = "",
		[136] = "",
		[143] = "",
	},
	[146] = {
		[147] = "",
		[2983] = "",
		[2987] = "",
	},
	[147] = {
		[146] = "",
		[290] = "",
		[295] = "",
		[300] = "",
		[2983] = "",
		[2987] = "",
	},
	[148] = {
		[149] = "",
		[153] = "",
		[154] = "",
		[2551] = "",
		[2552] = "",
		[2553] = "",
		[2980] = "",
	},
	[149] = {
		[148] = "",
		[153] = "",
		[154] = "",
		[2552] = "",
		[2553] = "",
		[2554] = "",
		[2968] = "",
	},
	[151] = {
		[152] = "",
		[156] = "",
		[157] = "",
		[2546] = "",
		[2555] = "",
	},
	[152] = {
		[151] = "",
		[156] = "",
		[157] = "",
		[1213] = "",
		[1224] = "",
		[2546] = "",
		[2555] = "",
		[3297] = "",
	},
	[153] = {
		[148] = "",
		[149] = "",
		[154] = "",
		[158] = "",
		[159] = "",
		[2393] = "",
		[2551] = "",
		[2552] = "",
		[2553] = "",
		[2980] = "",
	},
	[154] = {
		[148] = "",
		[149] = "",
		[153] = "",
		[155] = "",
		[158] = "",
		[159] = "",
		[160] = "",
		[2968] = "",
	},
	[155] = {
		[154] = "",
		[156] = "",
		[159] = "",
		[160] = "",
		[161] = "",
		[2968] = "",
	},
	[156] = {
		[151] = "",
		[152] = "",
		[155] = "",
		[157] = "",
		[160] = "",
		[161] = "",
		[162] = "",
	},
	[157] = {
		[151] = "",
		[152] = "",
		[156] = "",
		[161] = "",
		[162] = "",
		[1224] = "",
		[1235] = "",
		[1246] = "",
		[2555] = "",
	},
	[158] = {
		[153] = "",
		[154] = "",
		[159] = "",
		[2392] = "",
		[2393] = "",
		[2394] = "",
		[2980] = "",
	},
	[159] = {
		[153] = "",
		[154] = "",
		[155] = "",
		[158] = "",
		[160] = "",
		[2393] = "",
		[2394] = "",
		[2395] = "",
	},
	[160] = {
		[154] = "",
		[155] = "",
		[156] = "",
		[159] = "",
		[161] = "",
		[2394] = "",
		[2395] = "",
		[2396] = "",
	},
	[161] = {
		[155] = "",
		[156] = "",
		[157] = "",
		[160] = "",
		[162] = "",
		[2395] = "",
		[2396] = "",
		[2405] = "",
		[2903] = "",
	},
	[162] = {
		[156] = "",
		[157] = "",
		[161] = "",
		[1235] = "",
		[1246] = "",
		[1257] = "",
		[2396] = "",
		[2903] = "",
	},
	[163] = {
		[78] = "",
		[84] = "",
		[90] = "",
		[164] = "",
		[167] = "",
		[168] = "",
	},
	[164] = {
		[163] = "",
		[165] = "",
		[167] = "",
		[168] = "",
		[169] = "",
	},
	[165] = {
		[164] = "",
		[166] = "",
		[168] = "",
		[169] = "",
		[2904] = "",
	},
	[166] = {
		[165] = "",
		[169] = "",
		[329] = "",
		[330] = "",
		[334] = "",
		[335] = "",
		[339] = "",
		[340] = "",
		[345] = "",
		[2904] = "",
	},
	[167] = {
		[84] = "",
		[90] = "",
		[96] = "",
		[163] = "",
		[164] = "",
		[168] = "",
		[171] = "",
		[172] = "",
	},
	[168] = {
		[163] = "",
		[164] = "",
		[165] = "",
		[167] = "",
		[169] = "",
		[171] = "",
		[172] = "",
		[173] = "",
	},
	[169] = {
		[164] = "",
		[165] = "",
		[166] = "",
		[168] = "",
		[172] = "",
		[173] = "",
		[174] = "",
		[2904] = "",
	},
	[171] = {
		[90] = "",
		[96] = "",
		[102] = "",
		[167] = "",
		[168] = "",
		[172] = "",
	},
	[172] = {
		[167] = "",
		[168] = "",
		[169] = "",
		[171] = "",
		[173] = "",
	},
	[173] = {
		[168] = "",
		[169] = "",
		[172] = "",
		[174] = "",
	},
	[174] = {
		[169] = "",
		[173] = "",
		[335] = "",
		[339] = "",
		[340] = "",
		[344] = "",
		[345] = "",
		[349] = "",
		[350] = "",
	},
	[176] = {
		[135] = "",
		[146] = "",
		[177] = "",
		[180] = "",
		[181] = "",
	},
	[177] = {
		[146] = "",
		[147] = "",
		[176] = "",
		[178] = "",
		[180] = "",
		[181] = "",
		[182] = "",
		[290] = "",
		[3682] = "",
	},
	[178] = {
		[147] = "",
		[177] = "",
		[181] = "",
		[182] = "",
		[295] = "",
		[300] = "",
		[305] = "",
		[310] = "",
	},
	[179] = {
		[48] = "",
		[54] = "",
		[180] = "",
		[183] = "",
		[184] = "",
	},
	[180] = {
		[176] = "",
		[177] = "",
		[179] = "",
		[181] = "",
		[183] = "",
		[184] = "",
		[185] = "",
	},
	[181] = {
		[176] = "",
		[177] = "",
		[178] = "",
		[180] = "",
		[182] = "",
		[184] = "",
		[185] = "",
		[186] = "",
	},
	[182] = {
		[177] = "",
		[178] = "",
		[181] = "",
		[185] = "",
		[186] = "",
		[305] = "",
		[310] = "",
		[315] = "",
	},
	[183] = {
		[54] = "",
		[60] = "",
		[66] = "",
		[179] = "",
		[180] = "",
		[184] = "",
		[188] = "",
	},
	[184] = {
		[179] = "",
		[180] = "",
		[181] = "",
		[183] = "",
		[185] = "",
		[188] = "",
		[189] = "",
	},
	[185] = {
		[180] = "",
		[181] = "",
		[182] = "",
		[184] = "",
		[186] = "",
		[188] = "",
		[189] = "",
		[190] = "",
	},
	[186] = {
		[181] = "",
		[182] = "",
		[185] = "",
		[189] = "",
		[190] = "",
		[310] = "",
		[315] = "",
		[320] = "",
	},
	[188] = {
		[183] = "",
		[184] = "",
		[185] = "",
		[189] = "",
		[192] = "",
		[193] = "",
	},
	[189] = {
		[184] = "",
		[185] = "",
		[186] = "",
		[188] = "",
		[190] = "",
		[192] = "",
		[193] = "",
		[194] = "",
	},
	[190] = {
		[185] = "",
		[186] = "",
		[189] = "",
		[193] = "",
		[194] = "",
		[315] = "",
		[320] = "",
		[325] = "",
	},
	[192] = {
		[188] = "",
		[189] = "",
		[193] = "",
		[196] = "",
		[197] = "",
	},
	[193] = {
		[188] = "",
		[189] = "",
		[190] = "",
		[192] = "",
		[194] = "",
		[196] = "",
		[197] = "",
		[198] = "",
	},
	[194] = {
		[189] = "",
		[190] = "",
		[193] = "",
		[197] = "",
		[198] = "",
		[320] = "",
		[325] = "",
		[330] = "",
	},
	[195] = {
		[72] = "",
		[78] = "",
		[90] = "",
		[163] = "",
		[164] = "",
		[165] = "",
		[167] = "",
		[168] = "",
		[196] = "",
	},
	[196] = {
		[90] = "",
		[163] = "",
		[164] = "",
		[165] = "",
		[167] = "",
		[168] = "",
		[169] = "",
		[192] = "",
		[193] = "",
		[195] = "",
		[197] = "",
	},
	[197] = {
		[164] = "",
		[165] = "",
		[166] = "",
		[168] = "",
		[192] = "",
		[193] = "",
		[194] = "",
		[196] = "",
		[198] = "",
		[2904] = "",
	},
	[198] = {
		[165] = "",
		[166] = "",
		[169] = "",
		[193] = "",
		[194] = "",
		[197] = "",
		[325] = "",
		[330] = "",
		[335] = "",
	},
	[199] = {
		[200] = "",
		[207] = "",
		[208] = "",
		[2728] = "",
	},
	[200] = {
		[199] = "",
		[201] = "",
		[207] = "",
		[208] = "",
		[209] = "",
	},
	[201] = {
		[200] = "",
		[202] = "",
		[208] = "",
		[209] = "",
		[210] = "",
	},
	[202] = {
		[201] = "",
		[203] = "",
		[209] = "",
		[210] = "",
		[211] = "",
	},
	[203] = {
		[202] = "",
		[204] = "",
		[210] = "",
		[211] = "",
		[212] = "",
	},
	[204] = {
		[203] = "",
		[205] = "",
		[211] = "",
		[212] = "",
		[213] = "",
	},
	[205] = {
		[204] = "",
		[206] = "",
		[212] = "",
		[213] = "",
		[214] = "",
	},
	[206] = {
		[205] = "",
		[213] = "",
		[214] = "",
	},
	[207] = {
		[199] = "",
		[200] = "",
		[208] = "",
		[215] = "",
		[216] = "",
		[2728] = "",
	},
	[208] = {
		[199] = "",
		[200] = "",
		[201] = "",
		[207] = "",
		[209] = "",
		[215] = "",
		[216] = "",
		[217] = "",
	},
	[209] = {
		[200] = "",
		[201] = "",
		[202] = "",
		[208] = "",
		[210] = "",
		[216] = "",
		[217] = "",
		[218] = "",
	},
	[210] = {
		[201] = "",
		[202] = "",
		[203] = "",
		[209] = "",
		[211] = "",
		[217] = "",
		[218] = "",
		[219] = "",
	},
	[211] = {
		[202] = "",
		[203] = "",
		[204] = "",
		[210] = "",
		[212] = "",
		[218] = "",
		[219] = "",
		[220] = "",
	},
	[212] = {
		[203] = "",
		[204] = "",
		[205] = "",
		[211] = "",
		[213] = "",
		[219] = "",
		[220] = "",
		[221] = "",
	},
	[213] = {
		[204] = "",
		[205] = "",
		[206] = "",
		[212] = "",
		[214] = "",
		[220] = "",
		[221] = "",
		[222] = "",
	},
	[214] = {
		[205] = "",
		[206] = "",
		[213] = "",
		[221] = "",
		[222] = "",
	},
	[215] = {
		[207] = "",
		[208] = "",
		[216] = "",
		[223] = "",
		[224] = "",
	},
	[216] = {
		[207] = "",
		[208] = "",
		[209] = "",
		[215] = "",
		[217] = "",
		[223] = "",
		[224] = "",
		[225] = "",
	},
	[217] = {
		[208] = "",
		[209] = "",
		[210] = "",
		[216] = "",
		[218] = "",
		[224] = "",
		[225] = "",
		[226] = "",
	},
	[218] = {
		[209] = "",
		[210] = "",
		[211] = "",
		[217] = "",
		[219] = "",
		[225] = "",
		[226] = "",
		[227] = "",
	},
	[219] = {
		[210] = "",
		[211] = "",
		[212] = "",
		[218] = "",
		[220] = "",
		[226] = "",
		[227] = "",
		[228] = "",
	},
	[220] = {
		[211] = "",
		[212] = "",
		[213] = "",
		[219] = "",
		[221] = "",
		[227] = "",
		[228] = "",
		[229] = "",
	},
	[221] = {
		[212] = "",
		[213] = "",
		[214] = "",
		[220] = "",
		[222] = "",
		[228] = "",
		[229] = "",
		[230] = "",
	},
	[222] = {
		[213] = "",
		[214] = "",
		[221] = "",
		[229] = "",
		[230] = "",
	},
	[223] = {
		[215] = "",
		[216] = "",
		[224] = "",
		[231] = "",
		[232] = "",
	},
	[224] = {
		[215] = "",
		[216] = "",
		[217] = "",
		[223] = "",
		[225] = "",
		[231] = "",
		[232] = "",
		[233] = "",
	},
	[225] = {
		[216] = "",
		[217] = "",
		[218] = "",
		[224] = "",
		[226] = "",
		[232] = "",
		[233] = "",
		[234] = "",
	},
	[226] = {
		[217] = "",
		[218] = "",
		[219] = "",
		[225] = "",
		[227] = "",
		[233] = "",
		[234] = "",
		[235] = "",
	},
	[227] = {
		[218] = "",
		[219] = "",
		[220] = "",
		[226] = "",
		[228] = "",
		[234] = "",
		[235] = "",
		[236] = "",
	},
	[228] = {
		[219] = "",
		[220] = "",
		[221] = "",
		[227] = "",
		[229] = "",
		[235] = "",
		[236] = "",
		[237] = "",
	},
	[229] = {
		[220] = "",
		[221] = "",
		[222] = "",
		[228] = "",
		[230] = "",
		[236] = "",
		[237] = "",
		[238] = "",
	},
	[230] = {
		[221] = "",
		[222] = "",
		[229] = "",
		[237] = "",
		[238] = "",
	},
	[231] = {
		[223] = "",
		[224] = "",
		[232] = "",
		[239] = "",
		[240] = "",
	},
	[232] = {
		[223] = "",
		[224] = "",
		[225] = "",
		[231] = "",
		[233] = "",
		[239] = "",
		[240] = "",
		[241] = "",
	},
	[233] = {
		[224] = "",
		[225] = "",
		[226] = "",
		[232] = "",
		[234] = "",
		[240] = "",
		[241] = "",
		[242] = "",
	},
	[234] = {
		[225] = "",
		[226] = "",
		[227] = "",
		[233] = "",
		[235] = "",
		[241] = "",
		[242] = "",
		[243] = "",
	},
	[235] = {
		[226] = "",
		[227] = "",
		[228] = "",
		[234] = "",
		[236] = "",
		[242] = "",
		[243] = "",
		[244] = "",
	},
	[236] = {
		[227] = "",
		[228] = "",
		[229] = "",
		[235] = "",
		[237] = "",
		[243] = "",
		[244] = "",
		[245] = "",
	},
	[237] = {
		[228] = "",
		[229] = "",
		[230] = "",
		[236] = "",
		[238] = "",
		[244] = "",
		[245] = "",
		[246] = "",
	},
	[238] = {
		[229] = "",
		[230] = "",
		[237] = "",
		[245] = "",
		[246] = "",
	},
	[239] = {
		[231] = "",
		[232] = "",
		[240] = "",
		[247] = "",
		[248] = "",
	},
	[240] = {
		[231] = "",
		[232] = "",
		[233] = "",
		[239] = "",
		[241] = "",
		[247] = "",
		[248] = "",
		[249] = "",
	},
	[241] = {
		[232] = "",
		[233] = "",
		[234] = "",
		[240] = "",
		[242] = "",
		[248] = "",
		[249] = "",
		[250] = "",
	},
	[242] = {
		[233] = "",
		[234] = "",
		[235] = "",
		[241] = "",
		[243] = "",
		[249] = "",
		[250] = "",
		[251] = "",
	},
	[243] = {
		[234] = "",
		[235] = "",
		[236] = "",
		[242] = "",
		[244] = "",
		[250] = "",
		[251] = "",
		[252] = "",
	},
	[244] = {
		[235] = "",
		[236] = "",
		[237] = "",
		[243] = "",
		[245] = "",
		[251] = "",
		[252] = "",
		[253] = "",
	},
	[245] = {
		[236] = "",
		[237] = "",
		[238] = "",
		[244] = "",
		[246] = "",
		[252] = "",
		[253] = "",
		[254] = "",
	},
	[246] = {
		[237] = "",
		[238] = "",
		[245] = "",
		[253] = "",
		[254] = "",
	},
	[247] = {
		[239] = "",
		[240] = "",
		[248] = "",
		[255] = "",
		[256] = "",
	},
	[248] = {
		[239] = "",
		[240] = "",
		[241] = "",
		[247] = "",
		[249] = "",
		[255] = "",
		[256] = "",
		[257] = "",
	},
	[249] = {
		[240] = "",
		[241] = "",
		[242] = "",
		[248] = "",
		[250] = "",
		[256] = "",
		[257] = "",
		[258] = "",
	},
	[250] = {
		[241] = "",
		[242] = "",
		[243] = "",
		[249] = "",
		[251] = "",
		[257] = "",
		[258] = "",
		[259] = "",
	},
	[251] = {
		[242] = "",
		[243] = "",
		[244] = "",
		[250] = "",
		[252] = "",
		[258] = "",
		[259] = "",
		[260] = "",
	},
	[252] = {
		[243] = "",
		[244] = "",
		[245] = "",
		[251] = "",
		[253] = "",
		[259] = "",
		[260] = "",
		[261] = "",
	},
	[253] = {
		[244] = "",
		[245] = "",
		[246] = "",
		[252] = "",
		[254] = "",
		[260] = "",
		[261] = "",
		[262] = "",
	},
	[254] = {
		[245] = "",
		[246] = "",
		[253] = "",
		[261] = "",
		[262] = "",
	},
	[255] = {
		[247] = "",
		[248] = "",
		[256] = "",
		[263] = "",
		[264] = "",
		[2727] = "",
	},
	[256] = {
		[247] = "",
		[248] = "",
		[249] = "",
		[255] = "",
		[257] = "",
		[263] = "",
		[264] = "",
		[265] = "",
		[2727] = "",
	},
	[257] = {
		[248] = "",
		[249] = "",
		[250] = "",
		[256] = "",
		[258] = "",
		[264] = "",
		[265] = "",
		[266] = "",
	},
	[258] = {
		[249] = "",
		[250] = "",
		[251] = "",
		[257] = "",
		[259] = "",
		[265] = "",
		[266] = "",
		[267] = "",
	},
	[259] = {
		[250] = "",
		[251] = "",
		[252] = "",
		[258] = "",
		[260] = "",
		[266] = "",
		[267] = "",
		[268] = "",
	},
	[260] = {
		[251] = "",
		[252] = "",
		[253] = "",
		[259] = "",
		[261] = "",
		[267] = "",
		[268] = "",
		[269] = "",
	},
	[261] = {
		[252] = "",
		[253] = "",
		[254] = "",
		[260] = "",
		[262] = "",
		[268] = "",
		[269] = "",
		[270] = "",
	},
	[262] = {
		[253] = "",
		[254] = "",
		[261] = "",
		[269] = "",
		[270] = "",
	},
	[263] = {
		[255] = "",
		[256] = "",
		[264] = "",
		[271] = "",
		[272] = "",
		[2727] = "",
	},
	[264] = {
		[255] = "",
		[256] = "",
		[257] = "",
		[263] = "",
		[265] = "",
		[271] = "",
		[272] = "",
		[273] = "",
		[2727] = "",
	},
	[265] = {
		[256] = "",
		[257] = "",
		[258] = "",
		[264] = "",
		[266] = "",
		[272] = "",
		[273] = "",
		[274] = "",
	},
	[266] = {
		[257] = "",
		[258] = "",
		[259] = "",
		[265] = "",
		[267] = "",
		[273] = "",
		[274] = "",
		[275] = "",
	},
	[267] = {
		[258] = "",
		[259] = "",
		[260] = "",
		[266] = "",
		[268] = "",
		[274] = "",
		[275] = "",
		[276] = "",
	},
	[268] = {
		[259] = "",
		[260] = "",
		[261] = "",
		[267] = "",
		[269] = "",
		[275] = "",
		[276] = "",
		[277] = "",
	},
	[269] = {
		[260] = "",
		[261] = "",
		[262] = "",
		[268] = "",
		[270] = "",
		[276] = "",
		[277] = "",
		[278] = "",
	},
	[270] = {
		[261] = "",
		[262] = "",
		[269] = "",
		[277] = "",
		[278] = "",
	},
	[271] = {
		[263] = "",
		[264] = "",
		[272] = "",
	},
	[272] = {
		[263] = "",
		[264] = "",
		[265] = "",
		[271] = "",
		[273] = "",
	},
	[273] = {
		[264] = "",
		[265] = "",
		[266] = "",
		[272] = "",
		[274] = "",
	},
	[274] = {
		[265] = "",
		[266] = "",
		[267] = "",
		[273] = "",
		[275] = "",
	},
	[275] = {
		[266] = "",
		[267] = "",
		[268] = "",
		[274] = "",
		[276] = "",
	},
	[276] = {
		[267] = "",
		[268] = "",
		[269] = "",
		[275] = "",
		[277] = "",
	},
	[277] = {
		[268] = "",
		[269] = "",
		[270] = "",
		[276] = "",
		[278] = "",
	},
	[278] = {
		[269] = "",
		[270] = "",
		[277] = "",
	},
	[279] = {
		[280] = "",
		[284] = "",
		[285] = "",
	},
	[280] = {
		[279] = "",
		[281] = "",
		[284] = "",
		[285] = "",
		[286] = "",
	},
	[281] = {
		[280] = "",
		[282] = "",
		[285] = "",
		[286] = "",
		[287] = "",
	},
	[282] = {
		[281] = "",
		[283] = "",
		[286] = "",
		[287] = "",
		[288] = "",
	},
	[283] = {
		[282] = "",
		[287] = "",
		[288] = "",
		[2361] = "",
		[2363] = "",
	},
	[284] = {
		[279] = "",
		[280] = "",
		[285] = "",
		[289] = "",
		[290] = "",
	},
	[285] = {
		[279] = "",
		[280] = "",
		[281] = "",
		[284] = "",
		[286] = "",
		[289] = "",
		[290] = "",
		[291] = "",
	},
	[286] = {
		[280] = "",
		[281] = "",
		[282] = "",
		[285] = "",
		[287] = "",
		[290] = "",
		[291] = "",
		[292] = "",
	},
	[287] = {
		[281] = "",
		[282] = "",
		[283] = "",
		[286] = "",
		[288] = "",
		[291] = "",
		[292] = "",
		[293] = "",
	},
	[288] = {
		[282] = "",
		[283] = "",
		[287] = "",
		[292] = "",
		[293] = "",
		[2361] = "",
		[2363] = "",
		[2854] = "",
	},
	[289] = {
		[284] = "",
		[285] = "",
		[290] = "",
		[294] = "",
		[295] = "",
	},
	[290] = {
		[284] = "",
		[285] = "",
		[286] = "",
		[289] = "",
		[291] = "",
		[294] = "",
		[295] = "",
		[296] = "",
	},
	[291] = {
		[285] = "",
		[286] = "",
		[287] = "",
		[290] = "",
		[292] = "",
		[295] = "",
		[296] = "",
		[297] = "",
	},
	[292] = {
		[286] = "",
		[287] = "",
		[288] = "",
		[291] = "",
		[293] = "",
		[296] = "",
		[297] = "",
		[298] = "",
	},
	[293] = {
		[287] = "",
		[288] = "",
		[292] = "",
		[297] = "",
		[298] = "",
		[2363] = "",
		[2854] = "",
	},
	[294] = {
		[289] = "",
		[290] = "",
		[295] = "",
		[299] = "",
		[300] = "",
	},
	[295] = {
		[289] = "",
		[290] = "",
		[291] = "",
		[294] = "",
		[296] = "",
		[299] = "",
		[300] = "",
		[301] = "",
	},
	[296] = {
		[290] = "",
		[291] = "",
		[292] = "",
		[295] = "",
		[297] = "",
		[300] = "",
		[301] = "",
		[302] = "",
	},
	[297] = {
		[291] = "",
		[292] = "",
		[293] = "",
		[296] = "",
		[298] = "",
		[301] = "",
		[302] = "",
		[303] = "",
	},
	[298] = {
		[292] = "",
		[293] = "",
		[297] = "",
		[302] = "",
		[303] = "",
		[2854] = "",
	},
	[299] = {
		[294] = "",
		[295] = "",
		[300] = "",
		[304] = "",
		[305] = "",
	},
	[300] = {
		[294] = "",
		[295] = "",
		[296] = "",
		[299] = "",
		[301] = "",
		[304] = "",
		[305] = "",
		[306] = "",
	},
	[301] = {
		[295] = "",
		[296] = "",
		[297] = "",
		[300] = "",
		[302] = "",
		[305] = "",
		[306] = "",
		[307] = "",
	},
	[302] = {
		[296] = "",
		[297] = "",
		[298] = "",
		[301] = "",
		[303] = "",
		[306] = "",
		[307] = "",
		[308] = "",
	},
	[303] = {
		[297] = "",
		[298] = "",
		[302] = "",
		[307] = "",
		[308] = "",
	},
	[304] = {
		[299] = "",
		[300] = "",
		[305] = "",
		[309] = "",
		[310] = "",
	},
	[305] = {
		[299] = "",
		[300] = "",
		[301] = "",
		[304] = "",
		[306] = "",
		[309] = "",
		[310] = "",
		[311] = "",
	},
	[306] = {
		[300] = "",
		[301] = "",
		[302] = "",
		[305] = "",
		[307] = "",
		[310] = "",
		[311] = "",
		[312] = "",
	},
	[307] = {
		[301] = "",
		[302] = "",
		[303] = "",
		[306] = "",
		[308] = "",
		[311] = "",
		[312] = "",
		[313] = "",
	},
	[308] = {
		[302] = "",
		[303] = "",
		[307] = "",
		[312] = "",
		[313] = "",
	},
	[309] = {
		[304] = "",
		[305] = "",
		[310] = "",
		[314] = "",
		[315] = "",
	},
	[310] = {
		[304] = "",
		[305] = "",
		[306] = "",
		[309] = "",
		[311] = "",
		[314] = "",
		[315] = "",
		[316] = "",
	},
	[311] = {
		[305] = "",
		[306] = "",
		[307] = "",
		[310] = "",
		[312] = "",
		[315] = "",
		[316] = "",
		[317] = "",
	},
	[312] = {
		[306] = "",
		[307] = "",
		[308] = "",
		[311] = "",
		[313] = "",
		[316] = "",
		[317] = "",
		[318] = "",
	},
	[313] = {
		[307] = "",
		[308] = "",
		[312] = "",
		[317] = "",
		[318] = "",
	},
	[314] = {
		[309] = "",
		[310] = "",
		[315] = "",
		[319] = "",
		[320] = "",
	},
	[315] = {
		[309] = "",
		[310] = "",
		[311] = "",
		[314] = "",
		[316] = "",
		[319] = "",
		[320] = "",
		[321] = "",
	},
	[316] = {
		[310] = "",
		[311] = "",
		[312] = "",
		[315] = "",
		[317] = "",
		[320] = "",
		[321] = "",
		[322] = "",
	},
	[317] = {
		[311] = "",
		[312] = "",
		[313] = "",
		[316] = "",
		[318] = "",
		[321] = "",
		[322] = "",
		[323] = "",
	},
	[318] = {
		[312] = "",
		[313] = "",
		[317] = "",
		[322] = "",
		[323] = "",
	},
	[319] = {
		[314] = "",
		[315] = "",
		[320] = "",
		[324] = "",
		[325] = "",
	},
	[320] = {
		[314] = "",
		[315] = "",
		[316] = "",
		[319] = "",
		[321] = "",
		[324] = "",
		[325] = "",
		[326] = "",
	},
	[321] = {
		[315] = "",
		[316] = "",
		[317] = "",
		[320] = "",
		[322] = "",
		[325] = "",
		[326] = "",
		[327] = "",
	},
	[322] = {
		[316] = "",
		[317] = "",
		[318] = "",
		[321] = "",
		[323] = "",
		[326] = "",
		[327] = "",
		[328] = "",
	},
	[323] = {
		[317] = "",
		[318] = "",
		[322] = "",
		[327] = "",
		[328] = "",
	},
	[324] = {
		[319] = "",
		[320] = "",
		[325] = "",
		[329] = "",
		[330] = "",
	},
	[325] = {
		[319] = "",
		[320] = "",
		[321] = "",
		[324] = "",
		[326] = "",
		[329] = "",
		[330] = "",
		[331] = "",
	},
	[326] = {
		[320] = "",
		[321] = "",
		[322] = "",
		[325] = "",
		[327] = "",
		[330] = "",
		[331] = "",
		[332] = "",
	},
	[327] = {
		[321] = "",
		[322] = "",
		[323] = "",
		[326] = "",
		[328] = "",
		[331] = "",
		[332] = "",
		[333] = "",
	},
	[328] = {
		[322] = "",
		[323] = "",
		[327] = "",
		[332] = "",
		[333] = "",
	},
	[329] = {
		[324] = "",
		[325] = "",
		[330] = "",
		[334] = "",
		[335] = "",
	},
	[330] = {
		[324] = "",
		[325] = "",
		[326] = "",
		[329] = "",
		[331] = "",
		[334] = "",
		[335] = "",
		[336] = "",
	},
	[331] = {
		[325] = "",
		[326] = "",
		[327] = "",
		[330] = "",
		[332] = "",
		[335] = "",
		[336] = "",
		[337] = "",
	},
	[332] = {
		[326] = "",
		[327] = "",
		[328] = "",
		[331] = "",
		[333] = "",
		[336] = "",
		[337] = "",
		[338] = "",
	},
	[333] = {
		[327] = "",
		[328] = "",
		[332] = "",
		[337] = "",
		[338] = "",
	},
	[334] = {
		[329] = "",
		[330] = "",
		[335] = "",
		[339] = "",
		[340] = "",
	},
	[335] = {
		[329] = "",
		[330] = "",
		[331] = "",
		[334] = "",
		[336] = "",
		[339] = "",
		[340] = "",
		[341] = "",
	},
	[336] = {
		[330] = "",
		[331] = "",
		[332] = "",
		[335] = "",
		[337] = "",
		[340] = "",
		[341] = "",
		[342] = "",
	},
	[337] = {
		[331] = "",
		[332] = "",
		[333] = "",
		[336] = "",
		[338] = "",
		[341] = "",
		[342] = "",
		[343] = "",
	},
	[338] = {
		[332] = "",
		[333] = "",
		[337] = "",
		[342] = "",
		[343] = "",
	},
	[339] = {
		[334] = "",
		[335] = "",
		[340] = "",
		[344] = "",
		[345] = "",
	},
	[340] = {
		[334] = "",
		[335] = "",
		[336] = "",
		[339] = "",
		[341] = "",
		[344] = "",
		[345] = "",
		[346] = "",
	},
	[341] = {
		[335] = "",
		[336] = "",
		[337] = "",
		[340] = "",
		[342] = "",
		[345] = "",
		[346] = "",
		[347] = "",
	},
	[342] = {
		[336] = "",
		[337] = "",
		[338] = "",
		[341] = "",
		[343] = "",
		[346] = "",
		[347] = "",
		[348] = "",
	},
	[343] = {
		[337] = "",
		[338] = "",
		[342] = "",
		[347] = "",
		[348] = "",
	},
	[344] = {
		[339] = "",
		[340] = "",
		[345] = "",
		[349] = "",
		[350] = "",
	},
	[345] = {
		[339] = "",
		[340] = "",
		[341] = "",
		[344] = "",
		[346] = "",
		[349] = "",
		[350] = "",
		[351] = "",
	},
	[346] = {
		[340] = "",
		[341] = "",
		[342] = "",
		[345] = "",
		[347] = "",
		[350] = "",
		[351] = "",
		[352] = "",
	},
	[347] = {
		[341] = "",
		[342] = "",
		[343] = "",
		[346] = "",
		[348] = "",
		[351] = "",
		[352] = "",
		[353] = "",
	},
	[348] = {
		[342] = "",
		[343] = "",
		[347] = "",
		[352] = "",
		[353] = "",
	},
	[349] = {
		[344] = "",
		[345] = "",
		[350] = "",
		[354] = "",
		[355] = "",
	},
	[350] = {
		[344] = "",
		[345] = "",
		[346] = "",
		[349] = "",
		[351] = "",
		[354] = "",
		[355] = "",
		[356] = "",
	},
	[351] = {
		[345] = "",
		[346] = "",
		[347] = "",
		[350] = "",
		[352] = "",
		[355] = "",
		[356] = "",
		[357] = "",
	},
	[352] = {
		[346] = "",
		[347] = "",
		[348] = "",
		[351] = "",
		[353] = "",
		[356] = "",
		[357] = "",
		[358] = "",
	},
	[353] = {
		[347] = "",
		[348] = "",
		[352] = "",
		[357] = "",
		[358] = "",
	},
	[354] = {
		[349] = "",
		[350] = "",
		[355] = "",
		[359] = "",
		[360] = "",
	},
	[355] = {
		[349] = "",
		[350] = "",
		[351] = "",
		[354] = "",
		[356] = "",
		[359] = "",
		[360] = "",
		[361] = "",
	},
	[356] = {
		[350] = "",
		[351] = "",
		[352] = "",
		[355] = "",
		[357] = "",
		[360] = "",
		[361] = "",
		[362] = "",
	},
	[357] = {
		[351] = "",
		[352] = "",
		[353] = "",
		[356] = "",
		[358] = "",
		[361] = "",
		[362] = "",
		[363] = "",
	},
	[358] = {
		[352] = "",
		[353] = "",
		[357] = "",
		[362] = "",
		[363] = "",
		[2727] = "KingBeetle",
	},
	[359] = {
		[354] = "",
		[355] = "",
		[360] = "",
	},
	[360] = {
		[354] = "",
		[355] = "",
		[356] = "",
		[359] = "",
		[361] = "",
		[2880] = "",
	},
	[361] = {
		[355] = "",
		[356] = "",
		[357] = "",
		[360] = "",
		[362] = "",
		[2879] = "",
		[2880] = "",
	},
	[362] = {
		[356] = "",
		[357] = "",
		[358] = "",
		[361] = "",
		[363] = "",
		[2879] = "",
		[2880] = "",
	},
	[363] = {
		[357] = "",
		[358] = "",
		[362] = "",
		[2879] = "",
	},
	[364] = {
		[365] = "",
		[368] = "",
		[369] = "",
		[2881] = "",
	},
	[365] = {
		[364] = "",
		[366] = "",
		[368] = "",
		[369] = "",
		[370] = "",
		[2881] = "",
		[2882] = "",
	},
	[366] = {
		[365] = "",
		[367] = "",
		[369] = "",
		[370] = "",
		[371] = "",
		[2881] = "",
		[2882] = "",
	},
	[367] = {
		[366] = "",
		[370] = "",
		[371] = "",
		[2883] = "",
	},
	[368] = {
		[364] = "",
		[365] = "",
		[369] = "",
		[372] = "",
		[373] = "",
	},
	[369] = {
		[364] = "",
		[365] = "",
		[366] = "",
		[368] = "",
		[370] = "",
		[372] = "",
		[373] = "",
		[374] = "",
	},
	[370] = {
		[365] = "",
		[366] = "",
		[367] = "",
		[369] = "",
		[371] = "",
		[373] = "",
		[374] = "",
		[375] = "",
	},
	[371] = {
		[366] = "",
		[367] = "",
		[370] = "",
		[374] = "",
		[375] = "",
		[2883] = "",
		[2884] = "",
	},
	[372] = {
		[368] = "",
		[369] = "",
		[373] = "",
		[376] = "",
		[377] = "",
	},
	[373] = {
		[368] = "",
		[369] = "",
		[370] = "",
		[372] = "",
		[374] = "",
		[376] = "",
		[377] = "",
		[378] = "",
		[2885] = "",
	},
	[374] = {
		[369] = "",
		[370] = "",
		[371] = "",
		[373] = "",
		[375] = "",
		[377] = "",
		[378] = "",
		[379] = "",
	},
	[375] = {
		[370] = "",
		[371] = "",
		[374] = "",
		[378] = "",
		[379] = "",
		[2884] = "",
		[2885] = "",
	},
	[376] = {
		[372] = "",
		[373] = "",
		[377] = "",
		[380] = "",
		[381] = "",
	},
	[377] = {
		[372] = "",
		[373] = "",
		[374] = "",
		[376] = "",
		[378] = "",
		[380] = "",
		[381] = "",
		[382] = "",
	},
	[378] = {
		[373] = "",
		[374] = "",
		[375] = "",
		[377] = "",
		[379] = "",
		[381] = "",
		[382] = "",
		[383] = "",
	},
	[379] = {
		[374] = "",
		[375] = "",
		[378] = "",
		[382] = "",
		[383] = "",
		[2885] = "",
	},
	[380] = {
		[376] = "",
		[377] = "",
		[381] = "",
		[384] = "",
		[385] = "",
		[2887] = "",
	},
	[381] = {
		[376] = "",
		[377] = "",
		[378] = "",
		[380] = "",
		[382] = "",
		[384] = "",
		[385] = "",
		[386] = "",
	},
	[382] = {
		[377] = "",
		[378] = "",
		[379] = "",
		[381] = "",
		[383] = "",
		[385] = "",
		[386] = "",
	},
	[383] = {
		[378] = "",
		[379] = "",
		[382] = "",
	},
	[384] = {
		[380] = "",
		[381] = "",
		[385] = "",
		[2886] = "",
		[2887] = "",
	},
	[385] = {
		[380] = "",
		[381] = "",
		[382] = "",
		[384] = "",
		[386] = "",
	},
	[386] = {
		[381] = "",
		[382] = "",
		[385] = "",
		[387] = "",
	},
	[387] = {
		[386] = "",
	},
	[388] = {
		[389] = "",
		[391] = "",
		[392] = "",
	},
	[389] = {
		[388] = "",
		[390] = "",
		[391] = "",
		[392] = "",
		[393] = "",
	},
	[390] = {
		[389] = "",
		[392] = "",
		[393] = "",
		[2892] = "",
		[2894] = "",
		[2895] = "Jump1",
		[2896] = "",
	},
	[391] = {
		[388] = "",
		[389] = "",
		[392] = "",
		[394] = "",
		[395] = "",
	},
	[392] = {
		[388] = "",
		[389] = "",
		[390] = "",
		[391] = "",
		[393] = "",
		[394] = "",
		[395] = "",
		[396] = "",
	},
	[393] = {
		[389] = "",
		[390] = "",
		[392] = "",
		[395] = "",
		[396] = "",
		[2895] = "Jump1",
	},
	[394] = {
		[391] = "",
		[392] = "",
		[395] = "",
		[397] = "",
		[398] = "",
	},
	[395] = {
		[391] = "",
		[392] = "",
		[393] = "",
		[394] = "",
		[396] = "",
		[397] = "",
		[398] = "",
		[399] = "",
	},
	[396] = {
		[392] = "",
		[393] = "",
		[395] = "",
		[398] = "",
		[399] = "",
		[2895] = "Jump1",
	},
	[397] = {
		[394] = "",
		[395] = "",
		[398] = "",
	},
	[398] = {
		[394] = "",
		[395] = "",
		[396] = "",
		[397] = "",
		[399] = "",
	},
	[399] = {
		[395] = "",
		[396] = "",
		[398] = "",
	},
	[400] = {
		[401] = "",
		[412] = "",
		[413] = "",
		[1484] = "",
		[1485] = "",
		[1488] = "",
	},
	[401] = {
		[400] = "",
		[402] = "",
		[412] = "",
		[413] = "",
		[414] = "",
		[1485] = "",
	},
	[402] = {
		[401] = "",
		[403] = "",
		[413] = "",
		[414] = "",
		[415] = "",
	},
	[403] = {
		[402] = "",
		[404] = "",
		[414] = "",
		[415] = "",
		[416] = "",
	},
	[404] = {
		[403] = "",
		[405] = "",
		[415] = "",
		[416] = "",
		[417] = "",
	},
	[405] = {
		[404] = "",
		[406] = "",
		[416] = "",
		[417] = "",
		[418] = "",
	},
	[406] = {
		[405] = "",
		[407] = "",
		[417] = "",
		[418] = "",
		[419] = "",
	},
	[407] = {
		[406] = "",
		[408] = "",
		[418] = "",
		[419] = "",
		[420] = "",
		[1587] = "",
	},
	[408] = {
		[407] = "",
		[409] = "",
		[419] = "",
		[420] = "",
		[421] = "",
		[1587] = "",
		[1588] = "",
	},
	[409] = {
		[408] = "",
		[410] = "",
		[420] = "",
		[421] = "",
		[422] = "",
		[1587] = "",
		[1588] = "",
		[1589] = "",
	},
	[410] = {
		[409] = "",
		[411] = "",
		[421] = "",
		[422] = "",
		[423] = "",
		[1556] = "",
		[1586] = "",
		[1588] = "",
		[1589] = "",
	},
	[411] = {
		[410] = "",
		[422] = "",
		[423] = "",
		[1556] = "",
		[1557] = "",
		[1589] = "",
		[3195] = "",
	},
	[412] = {
		[400] = "",
		[401] = "",
		[413] = "",
		[424] = "",
		[425] = "",
		[1485] = "",
		[1488] = "",
		[1491] = "",
	},
	[413] = {
		[400] = "",
		[401] = "",
		[402] = "",
		[412] = "",
		[414] = "",
		[424] = "",
		[425] = "",
		[426] = "",
	},
	[414] = {
		[401] = "",
		[402] = "",
		[403] = "",
		[413] = "",
		[415] = "",
		[425] = "",
		[426] = "",
		[427] = "",
	},
	[415] = {
		[402] = "",
		[403] = "",
		[404] = "",
		[414] = "",
		[416] = "",
		[426] = "",
		[427] = "",
		[428] = "",
	},
	[416] = {
		[403] = "",
		[404] = "",
		[405] = "",
		[415] = "",
		[417] = "",
		[427] = "",
		[428] = "",
		[429] = "",
	},
	[417] = {
		[404] = "",
		[405] = "",
		[406] = "",
		[416] = "",
		[418] = "",
		[428] = "",
		[429] = "",
		[430] = "",
	},
	[418] = {
		[405] = "",
		[406] = "",
		[407] = "",
		[417] = "",
		[419] = "",
		[429] = "",
		[430] = "",
		[431] = "",
	},
	[419] = {
		[406] = "",
		[407] = "",
		[408] = "",
		[418] = "",
		[420] = "",
		[430] = "",
		[431] = "",
		[432] = "",
	},
	[420] = {
		[407] = "",
		[408] = "",
		[409] = "",
		[419] = "",
		[421] = "",
		[431] = "",
		[432] = "",
		[433] = "",
	},
	[421] = {
		[408] = "",
		[409] = "",
		[410] = "",
		[420] = "",
		[422] = "",
		[432] = "",
		[433] = "",
		[434] = "",
	},
	[422] = {
		[409] = "",
		[410] = "",
		[411] = "",
		[421] = "",
		[423] = "",
		[433] = "",
		[434] = "",
		[435] = "",
	},
	[423] = {
		[410] = "",
		[411] = "",
		[422] = "",
		[434] = "",
		[435] = "",
		[1556] = "",
		[3195] = "",
		[3196] = "",
		[3202] = "",
	},
	[424] = {
		[412] = "",
		[413] = "",
		[425] = "",
		[436] = "",
		[437] = "",
		[1488] = "",
		[1491] = "",
		[1494] = "",
	},
	[425] = {
		[412] = "",
		[413] = "",
		[414] = "",
		[424] = "",
		[426] = "",
		[436] = "",
		[437] = "",
		[438] = "",
	},
	[426] = {
		[413] = "",
		[414] = "",
		[415] = "",
		[425] = "",
		[427] = "",
		[437] = "",
		[438] = "",
		[439] = "",
	},
	[427] = {
		[414] = "",
		[415] = "",
		[416] = "",
		[426] = "",
		[428] = "",
		[438] = "",
		[439] = "",
		[440] = "",
	},
	[428] = {
		[415] = "",
		[416] = "",
		[417] = "",
		[427] = "",
		[429] = "",
		[439] = "",
		[440] = "",
		[441] = "",
	},
	[429] = {
		[416] = "",
		[417] = "",
		[418] = "",
		[428] = "",
		[430] = "",
		[440] = "",
		[441] = "",
		[442] = "",
	},
	[430] = {
		[417] = "",
		[418] = "",
		[419] = "",
		[429] = "",
		[431] = "",
		[441] = "",
		[442] = "",
		[443] = "",
	},
	[431] = {
		[418] = "",
		[419] = "",
		[420] = "",
		[430] = "",
		[432] = "",
		[442] = "",
		[443] = "",
		[444] = "",
	},
	[432] = {
		[419] = "",
		[420] = "",
		[421] = "",
		[431] = "",
		[433] = "",
		[443] = "",
		[444] = "",
		[445] = "",
	},
	[433] = {
		[420] = "",
		[421] = "",
		[422] = "",
		[432] = "",
		[434] = "",
		[444] = "",
		[445] = "",
		[446] = "",
	},
	[434] = {
		[421] = "",
		[422] = "",
		[423] = "",
		[433] = "",
		[435] = "",
		[445] = "",
		[446] = "",
		[447] = "",
	},
	[435] = {
		[422] = "",
		[423] = "",
		[434] = "",
		[446] = "",
		[447] = "",
		[3202] = "",
	},
	[436] = {
		[424] = "",
		[425] = "",
		[437] = "",
		[448] = "",
		[449] = "",
		[1491] = "",
		[1494] = "",
		[1497] = "",
	},
	[437] = {
		[424] = "",
		[425] = "",
		[426] = "",
		[436] = "",
		[438] = "",
		[448] = "",
		[449] = "",
		[450] = "",
	},
	[438] = {
		[425] = "",
		[426] = "",
		[427] = "",
		[437] = "",
		[439] = "",
		[449] = "",
		[450] = "",
		[451] = "",
	},
	[439] = {
		[426] = "",
		[427] = "",
		[428] = "",
		[438] = "",
		[440] = "",
		[450] = "",
		[451] = "",
		[452] = "",
	},
	[440] = {
		[427] = "",
		[428] = "",
		[429] = "",
		[439] = "",
		[441] = "",
		[451] = "",
		[452] = "",
		[453] = "",
	},
	[441] = {
		[428] = "",
		[429] = "",
		[430] = "",
		[440] = "",
		[442] = "",
		[452] = "",
		[453] = "",
		[454] = "",
	},
	[442] = {
		[429] = "",
		[430] = "",
		[431] = "",
		[441] = "",
		[443] = "",
		[453] = "",
		[454] = "",
		[455] = "",
	},
	[443] = {
		[430] = "",
		[431] = "",
		[432] = "",
		[442] = "",
		[444] = "",
		[454] = "",
		[455] = "",
		[456] = "",
	},
	[444] = {
		[431] = "",
		[432] = "",
		[433] = "",
		[443] = "",
		[445] = "",
		[455] = "",
		[456] = "",
		[457] = "",
	},
	[445] = {
		[432] = "",
		[433] = "",
		[434] = "",
		[444] = "",
		[446] = "",
		[456] = "",
		[457] = "",
		[458] = "",
	},
	[446] = {
		[433] = "",
		[434] = "",
		[435] = "",
		[445] = "",
		[447] = "",
		[457] = "",
		[458] = "",
		[459] = "",
	},
	[447] = {
		[434] = "",
		[435] = "",
		[446] = "",
		[458] = "",
		[459] = "",
		[3201] = "",
	},
	[448] = {
		[436] = "",
		[437] = "",
		[449] = "",
		[460] = "",
		[461] = "",
		[1494] = "",
		[1497] = "",
		[1500] = "",
	},
	[449] = {
		[436] = "",
		[437] = "",
		[438] = "",
		[448] = "",
		[450] = "",
		[460] = "",
		[461] = "",
		[462] = "",
	},
	[450] = {
		[437] = "",
		[438] = "",
		[439] = "",
		[449] = "",
		[451] = "",
		[461] = "",
		[462] = "",
		[463] = "",
	},
	[451] = {
		[438] = "",
		[439] = "",
		[440] = "",
		[450] = "",
		[452] = "",
		[462] = "",
		[463] = "",
		[464] = "",
	},
	[452] = {
		[439] = "",
		[440] = "",
		[441] = "",
		[451] = "",
		[453] = "",
		[463] = "",
		[464] = "",
		[465] = "",
	},
	[453] = {
		[440] = "",
		[441] = "",
		[442] = "",
		[452] = "",
		[454] = "",
		[464] = "",
		[465] = "",
		[466] = "",
	},
	[454] = {
		[441] = "",
		[442] = "",
		[443] = "",
		[453] = "",
		[455] = "",
		[465] = "",
		[466] = "",
		[467] = "",
	},
	[455] = {
		[442] = "",
		[443] = "",
		[444] = "",
		[454] = "",
		[456] = "",
		[466] = "",
		[467] = "",
		[468] = "",
	},
	[456] = {
		[443] = "",
		[444] = "",
		[445] = "",
		[455] = "",
		[457] = "",
		[467] = "",
		[468] = "",
		[469] = "",
	},
	[457] = {
		[444] = "",
		[445] = "",
		[446] = "",
		[456] = "",
		[458] = "",
		[468] = "",
		[469] = "",
		[470] = "",
	},
	[458] = {
		[445] = "",
		[446] = "",
		[447] = "",
		[457] = "",
		[459] = "",
		[469] = "",
		[470] = "",
		[471] = "",
	},
	[459] = {
		[446] = "",
		[447] = "",
		[458] = "",
		[470] = "",
		[471] = "",
		[3201] = "",
		[3203] = "",
	},
	[460] = {
		[448] = "",
		[449] = "",
		[461] = "",
		[472] = "",
		[473] = "",
		[1497] = "",
		[1500] = "",
		[1503] = "",
	},
	[461] = {
		[448] = "",
		[449] = "",
		[450] = "",
		[460] = "",
		[462] = "",
		[472] = "",
		[473] = "",
		[474] = "",
	},
	[462] = {
		[449] = "",
		[450] = "",
		[451] = "",
		[461] = "",
		[463] = "",
		[473] = "",
		[474] = "",
		[475] = "",
	},
	[463] = {
		[450] = "",
		[451] = "",
		[452] = "",
		[462] = "",
		[464] = "",
		[474] = "",
		[475] = "",
		[476] = "",
	},
	[464] = {
		[451] = "",
		[452] = "",
		[453] = "",
		[463] = "",
		[465] = "",
		[475] = "",
		[476] = "",
		[477] = "",
	},
	[465] = {
		[452] = "",
		[453] = "",
		[454] = "",
		[464] = "",
		[466] = "",
		[476] = "",
		[477] = "",
		[478] = "",
	},
	[466] = {
		[453] = "",
		[454] = "",
		[455] = "",
		[465] = "",
		[467] = "",
		[477] = "",
		[478] = "",
		[479] = "",
	},
	[467] = {
		[454] = "",
		[455] = "",
		[456] = "",
		[466] = "",
		[468] = "",
		[478] = "",
		[479] = "",
		[480] = "",
	},
	[468] = {
		[455] = "",
		[456] = "",
		[457] = "",
		[467] = "",
		[469] = "",
		[479] = "",
		[480] = "",
		[481] = "",
	},
	[469] = {
		[456] = "",
		[457] = "",
		[458] = "",
		[468] = "",
		[470] = "",
		[480] = "",
		[481] = "",
		[482] = "",
	},
	[470] = {
		[457] = "",
		[458] = "",
		[459] = "",
		[469] = "",
		[471] = "",
		[481] = "",
		[482] = "",
		[483] = "",
	},
	[471] = {
		[458] = "",
		[459] = "",
		[470] = "",
		[482] = "",
		[483] = "",
		[3142] = "",
		[3203] = "",
	},
	[472] = {
		[460] = "",
		[461] = "",
		[473] = "",
		[484] = "",
		[485] = "",
		[1500] = "",
		[1503] = "",
		[1506] = "",
	},
	[473] = {
		[460] = "",
		[461] = "",
		[462] = "",
		[472] = "",
		[474] = "",
		[484] = "",
		[485] = "",
		[486] = "",
	},
	[474] = {
		[461] = "",
		[462] = "",
		[463] = "",
		[473] = "",
		[475] = "",
		[485] = "",
		[486] = "",
		[487] = "",
	},
	[475] = {
		[462] = "",
		[463] = "",
		[464] = "",
		[474] = "",
		[476] = "",
		[486] = "",
		[487] = "",
		[488] = "",
	},
	[476] = {
		[463] = "",
		[464] = "",
		[465] = "",
		[475] = "",
		[477] = "",
		[487] = "",
		[488] = "",
		[489] = "",
	},
	[477] = {
		[464] = "",
		[465] = "",
		[466] = "",
		[476] = "",
		[478] = "",
		[488] = "",
		[489] = "",
		[490] = "",
	},
	[478] = {
		[465] = "",
		[466] = "",
		[467] = "",
		[477] = "",
		[479] = "",
		[489] = "",
		[490] = "",
		[491] = "",
	},
	[479] = {
		[466] = "",
		[467] = "",
		[468] = "",
		[478] = "",
		[480] = "",
		[490] = "",
		[491] = "",
		[492] = "",
	},
	[480] = {
		[467] = "",
		[468] = "",
		[469] = "",
		[479] = "",
		[481] = "",
		[491] = "",
		[492] = "",
		[493] = "",
	},
	[481] = {
		[468] = "",
		[469] = "",
		[470] = "",
		[480] = "",
		[482] = "",
		[492] = "",
		[493] = "",
		[494] = "",
	},
	[482] = {
		[469] = "",
		[470] = "",
		[471] = "",
		[481] = "",
		[483] = "",
		[493] = "",
		[494] = "",
		[495] = "",
	},
	[483] = {
		[470] = "",
		[471] = "",
		[482] = "",
		[494] = "",
		[495] = "",
		[3142] = "",
	},
	[484] = {
		[472] = "",
		[473] = "",
		[485] = "",
		[496] = "",
		[497] = "",
		[1503] = "",
		[1506] = "",
		[1509] = "",
	},
	[485] = {
		[472] = "",
		[473] = "",
		[474] = "",
		[484] = "",
		[486] = "",
		[496] = "",
		[497] = "",
		[498] = "",
	},
	[486] = {
		[473] = "",
		[474] = "",
		[475] = "",
		[485] = "",
		[487] = "",
		[497] = "",
		[498] = "",
		[499] = "",
	},
	[487] = {
		[474] = "",
		[475] = "",
		[476] = "",
		[486] = "",
		[488] = "",
		[498] = "",
		[499] = "",
		[500] = "",
	},
	[488] = {
		[475] = "",
		[476] = "",
		[477] = "",
		[487] = "",
		[489] = "",
		[499] = "",
		[500] = "",
		[501] = "",
	},
	[489] = {
		[476] = "",
		[477] = "",
		[478] = "",
		[488] = "",
		[490] = "",
		[500] = "",
		[501] = "",
		[502] = "",
	},
	[490] = {
		[477] = "",
		[478] = "",
		[479] = "",
		[489] = "",
		[491] = "",
		[501] = "",
		[502] = "",
		[503] = "",
	},
	[491] = {
		[478] = "",
		[479] = "",
		[480] = "",
		[490] = "",
		[492] = "",
		[502] = "",
		[503] = "",
		[504] = "",
	},
	[492] = {
		[479] = "",
		[480] = "",
		[481] = "",
		[491] = "",
		[493] = "",
		[503] = "",
		[504] = "",
		[505] = "",
	},
	[493] = {
		[480] = "",
		[481] = "",
		[482] = "",
		[492] = "",
		[494] = "",
		[504] = "",
		[505] = "",
		[506] = "",
	},
	[494] = {
		[481] = "",
		[482] = "",
		[483] = "",
		[493] = "",
		[495] = "",
		[505] = "",
		[506] = "",
		[507] = "",
	},
	[495] = {
		[482] = "",
		[483] = "",
		[494] = "",
		[506] = "",
		[507] = "",
		[3142] = "",
	},
	[496] = {
		[484] = "",
		[485] = "",
		[497] = "",
		[509] = "",
		[1506] = "",
		[1509] = "",
		[1512] = "",
	},
	[497] = {
		[484] = "",
		[485] = "",
		[486] = "",
		[496] = "",
		[498] = "",
		[509] = "",
		[510] = "",
	},
	[498] = {
		[485] = "",
		[486] = "",
		[487] = "",
		[497] = "",
		[499] = "",
		[509] = "",
		[510] = "",
		[511] = "",
	},
	[499] = {
		[486] = "",
		[487] = "",
		[488] = "",
		[498] = "",
		[500] = "",
		[510] = "",
		[511] = "",
		[512] = "",
	},
	[500] = {
		[487] = "",
		[488] = "",
		[489] = "",
		[499] = "",
		[501] = "",
		[511] = "",
		[512] = "",
	},
	[501] = {
		[488] = "",
		[489] = "",
		[490] = "",
		[500] = "",
		[502] = "",
		[512] = "",
		[514] = "",
	},
	[502] = {
		[489] = "",
		[490] = "",
		[491] = "",
		[501] = "",
		[503] = "",
		[514] = "",
		[515] = "",
	},
	[503] = {
		[490] = "",
		[491] = "",
		[492] = "",
		[502] = "",
		[504] = "",
		[514] = "",
		[515] = "",
		[516] = "",
	},
	[504] = {
		[491] = "",
		[492] = "",
		[493] = "",
		[503] = "",
		[505] = "",
		[516] = "",
		[517] = "",
	},
	[505] = {
		[492] = "",
		[493] = "",
		[494] = "",
		[504] = "",
		[506] = "",
		[516] = "",
		[517] = "",
		[518] = "",
	},
	[506] = {
		[493] = "",
		[494] = "",
		[495] = "",
		[505] = "",
		[507] = "",
		[517] = "",
		[518] = "",
		[519] = "",
	},
	[507] = {
		[494] = "",
		[495] = "",
		[506] = "",
		[518] = "",
		[519] = "",
	},
	[509] = {
		[496] = "",
		[497] = "",
		[498] = "",
		[510] = "",
		[520] = "",
		[521] = "",
		[522] = "",
	},
	[510] = {
		[497] = "",
		[498] = "",
		[499] = "",
		[509] = "",
		[511] = "",
		[521] = "",
		[522] = "",
		[523] = "",
	},
	[511] = {
		[498] = "",
		[499] = "",
		[500] = "",
		[510] = "",
		[512] = "",
		[522] = "",
		[523] = "",
		[524] = "",
	},
	[512] = {
		[499] = "",
		[500] = "",
		[501] = "",
		[511] = "",
		[523] = "",
		[524] = "",
	},
	[514] = {
		[501] = "",
		[502] = "",
		[503] = "",
		[515] = "",
		[525] = "",
		[526] = "",
		[527] = "",
	},
	[515] = {
		[502] = "",
		[503] = "",
		[514] = "",
		[526] = "",
		[527] = "",
	},
	[516] = {
		[503] = "",
		[504] = "",
		[505] = "",
		[517] = "",
		[527] = "",
		[528] = "",
		[529] = "",
	},
	[517] = {
		[504] = "",
		[505] = "",
		[506] = "",
		[516] = "",
		[518] = "",
		[528] = "",
		[529] = "",
		[530] = "",
	},
	[518] = {
		[505] = "",
		[506] = "",
		[507] = "",
		[517] = "",
		[519] = "",
		[529] = "",
		[530] = "",
		[531] = "",
	},
	[519] = {
		[506] = "",
		[507] = "",
		[518] = "",
		[530] = "",
		[531] = "",
		[3275] = "",
	},
	[520] = {
		[509] = "",
		[521] = "",
		[532] = "",
		[533] = "",
		[1512] = "",
		[1514] = "",
		[1515] = "",
	},
	[521] = {
		[509] = "",
		[510] = "",
		[520] = "",
		[522] = "",
		[532] = "",
		[533] = "",
		[534] = "",
	},
	[522] = {
		[509] = "",
		[510] = "",
		[511] = "",
		[521] = "",
		[523] = "",
		[533] = "",
		[534] = "",
		[535] = "",
	},
	[523] = {
		[510] = "",
		[511] = "",
		[512] = "",
		[522] = "",
		[524] = "",
		[534] = "",
		[535] = "",
		[536] = "",
	},
	[524] = {
		[511] = "",
		[512] = "",
		[523] = "",
		[525] = "",
		[535] = "",
		[536] = "",
		[537] = "",
	},
	[525] = {
		[514] = "",
		[524] = "",
		[526] = "",
		[536] = "",
		[537] = "",
		[538] = "",
	},
	[526] = {
		[514] = "",
		[515] = "",
		[525] = "",
		[527] = "",
		[537] = "",
		[538] = "",
		[539] = "",
	},
	[527] = {
		[514] = "",
		[515] = "",
		[516] = "",
		[526] = "",
		[528] = "",
		[538] = "",
		[539] = "",
		[540] = "",
	},
	[528] = {
		[516] = "",
		[517] = "",
		[527] = "",
		[529] = "",
		[539] = "",
		[540] = "",
		[541] = "",
	},
	[529] = {
		[516] = "",
		[517] = "",
		[518] = "",
		[528] = "",
		[530] = "",
		[540] = "",
		[541] = "",
		[542] = "",
	},
	[530] = {
		[517] = "",
		[518] = "",
		[519] = "",
		[529] = "",
		[531] = "",
		[541] = "",
		[542] = "",
		[543] = "",
	},
	[531] = {
		[518] = "",
		[519] = "",
		[530] = "",
		[542] = "",
		[543] = "",
		[3275] = "",
		[3299] = "",
	},
	[532] = {
		[520] = "",
		[521] = "",
		[533] = "",
		[544] = "",
		[545] = "",
		[1515] = "",
	},
	[533] = {
		[520] = "",
		[521] = "",
		[522] = "",
		[532] = "",
		[534] = "",
		[544] = "",
		[545] = "",
		[546] = "",
	},
	[534] = {
		[521] = "",
		[522] = "",
		[523] = "",
		[533] = "",
		[535] = "",
		[545] = "",
		[546] = "",
		[547] = "",
	},
	[535] = {
		[522] = "",
		[523] = "",
		[524] = "",
		[534] = "",
		[536] = "",
		[546] = "",
		[547] = "",
		[548] = "",
	},
	[536] = {
		[523] = "",
		[524] = "",
		[525] = "",
		[535] = "",
		[537] = "",
		[547] = "",
		[548] = "",
		[549] = "",
	},
	[537] = {
		[524] = "",
		[525] = "",
		[526] = "",
		[536] = "",
		[538] = "",
		[548] = "",
		[549] = "",
		[550] = "",
	},
	[538] = {
		[525] = "",
		[526] = "",
		[527] = "",
		[537] = "",
		[539] = "",
		[549] = "",
		[550] = "",
		[551] = "",
	},
	[539] = {
		[526] = "",
		[527] = "",
		[528] = "",
		[538] = "",
		[540] = "",
		[550] = "",
		[551] = "",
		[552] = "",
	},
	[540] = {
		[527] = "",
		[528] = "",
		[529] = "",
		[539] = "",
		[541] = "",
		[551] = "",
		[552] = "",
		[553] = "",
	},
	[541] = {
		[528] = "",
		[529] = "",
		[530] = "",
		[540] = "",
		[542] = "",
		[552] = "",
		[553] = "",
		[554] = "",
	},
	[542] = {
		[529] = "",
		[530] = "",
		[531] = "",
		[541] = "",
		[543] = "",
		[553] = "",
		[554] = "",
	},
	[543] = {
		[530] = "",
		[531] = "",
		[542] = "",
		[554] = "",
		[555] = "",
		[3275] = "",
		[3299] = "",
	},
	[544] = {
		[532] = "",
		[533] = "",
		[545] = "",
		[556] = "",
		[557] = "",
	},
	[545] = {
		[532] = "",
		[533] = "",
		[534] = "",
		[544] = "",
		[546] = "",
		[556] = "",
		[557] = "",
		[558] = "",
	},
	[546] = {
		[533] = "",
		[534] = "",
		[535] = "",
		[545] = "",
		[547] = "",
		[557] = "",
		[558] = "",
		[559] = "",
	},
	[547] = {
		[534] = "",
		[535] = "",
		[536] = "",
		[546] = "",
		[548] = "",
		[558] = "",
		[559] = "",
		[560] = "",
	},
	[548] = {
		[535] = "",
		[536] = "",
		[537] = "",
		[547] = "",
		[549] = "",
		[559] = "",
		[560] = "",
		[561] = "",
	},
	[549] = {
		[536] = "",
		[537] = "",
		[538] = "",
		[548] = "",
		[550] = "",
		[560] = "",
		[561] = "",
		[562] = "",
	},
	[550] = {
		[537] = "",
		[538] = "",
		[539] = "",
		[549] = "",
		[551] = "",
		[561] = "",
		[562] = "",
		[563] = "",
	},
	[551] = {
		[538] = "",
		[539] = "",
		[540] = "",
		[550] = "",
		[552] = "",
		[562] = "",
		[563] = "",
		[564] = "",
	},
	[552] = {
		[539] = "",
		[540] = "",
		[541] = "",
		[551] = "",
		[553] = "",
		[563] = "",
		[564] = "",
		[565] = "",
	},
	[553] = {
		[540] = "",
		[541] = "",
		[542] = "",
		[552] = "",
		[554] = "",
		[564] = "",
		[565] = "",
		[566] = "",
	},
	[554] = {
		[541] = "",
		[542] = "",
		[543] = "",
		[553] = "",
		[555] = "",
		[565] = "",
		[566] = "",
	},
	[555] = {
		[543] = "",
		[554] = "",
		[566] = "",
	},
	[556] = {
		[544] = "",
		[545] = "",
		[557] = "",
		[568] = "",
		[569] = "",
	},
	[557] = {
		[544] = "",
		[545] = "",
		[546] = "",
		[556] = "",
		[558] = "",
		[568] = "",
		[569] = "",
		[570] = "",
	},
	[558] = {
		[545] = "",
		[546] = "",
		[547] = "",
		[557] = "",
		[559] = "",
		[569] = "",
		[570] = "",
		[571] = "",
	},
	[559] = {
		[546] = "",
		[547] = "",
		[548] = "",
		[558] = "",
		[560] = "",
		[570] = "",
		[571] = "",
		[572] = "",
	},
	[560] = {
		[547] = "",
		[548] = "",
		[549] = "",
		[559] = "",
		[561] = "",
		[571] = "",
		[572] = "",
		[573] = "",
	},
	[561] = {
		[548] = "",
		[549] = "",
		[550] = "",
		[560] = "",
		[562] = "",
		[572] = "",
		[573] = "",
		[574] = "",
	},
	[562] = {
		[549] = "",
		[550] = "",
		[551] = "",
		[561] = "",
		[563] = "",
		[573] = "",
		[574] = "",
		[575] = "",
	},
	[563] = {
		[550] = "",
		[551] = "",
		[552] = "",
		[562] = "",
		[564] = "",
		[574] = "",
		[575] = "",
		[576] = "",
	},
	[564] = {
		[551] = "",
		[552] = "",
		[553] = "",
		[563] = "",
		[565] = "",
		[575] = "",
		[576] = "",
		[577] = "",
	},
	[565] = {
		[552] = "",
		[553] = "",
		[554] = "",
		[564] = "",
		[566] = "",
		[576] = "",
		[577] = "",
		[578] = "",
	},
	[566] = {
		[553] = "",
		[554] = "",
		[555] = "",
		[565] = "",
		[577] = "",
		[578] = "",
		[579] = "",
	},
	[568] = {
		[556] = "",
		[557] = "",
		[569] = "",
		[580] = "",
		[581] = "",
	},
	[569] = {
		[556] = "",
		[557] = "",
		[558] = "",
		[568] = "",
		[570] = "",
		[580] = "",
		[581] = "",
		[582] = "",
	},
	[570] = {
		[557] = "",
		[558] = "",
		[559] = "",
		[569] = "",
		[571] = "",
		[581] = "",
		[582] = "",
		[583] = "",
	},
	[571] = {
		[558] = "",
		[559] = "",
		[560] = "",
		[570] = "",
		[572] = "",
		[582] = "",
		[583] = "",
		[584] = "",
	},
	[572] = {
		[559] = "",
		[560] = "",
		[561] = "",
		[571] = "",
		[573] = "",
		[583] = "",
		[584] = "",
		[585] = "",
	},
	[573] = {
		[560] = "",
		[561] = "",
		[562] = "",
		[572] = "",
		[574] = "",
		[584] = "",
		[585] = "",
		[586] = "",
	},
	[574] = {
		[561] = "",
		[562] = "",
		[563] = "",
		[573] = "",
		[575] = "",
		[585] = "",
		[586] = "",
		[587] = "",
	},
	[575] = {
		[562] = "",
		[563] = "",
		[564] = "",
		[574] = "",
		[576] = "",
		[586] = "",
		[587] = "",
		[588] = "",
	},
	[576] = {
		[563] = "",
		[564] = "",
		[565] = "",
		[575] = "",
		[577] = "",
		[587] = "",
		[588] = "",
		[589] = "",
	},
	[577] = {
		[564] = "",
		[565] = "",
		[566] = "",
		[576] = "",
		[578] = "",
		[588] = "",
		[589] = "",
		[590] = "",
	},
	[578] = {
		[565] = "",
		[566] = "",
		[577] = "",
		[579] = "",
		[589] = "",
		[590] = "",
		[591] = "",
	},
	[579] = {
		[566] = "",
		[578] = "",
		[590] = "",
		[591] = "",
	},
	[580] = {
		[568] = "",
		[569] = "",
		[581] = "",
		[592] = "",
		[593] = "",
	},
	[581] = {
		[568] = "",
		[569] = "",
		[570] = "",
		[580] = "",
		[582] = "",
		[592] = "",
		[593] = "",
		[594] = "",
	},
	[582] = {
		[569] = "",
		[570] = "",
		[571] = "",
		[581] = "",
		[583] = "",
		[593] = "",
		[594] = "",
		[595] = "",
	},
	[583] = {
		[570] = "",
		[571] = "",
		[572] = "",
		[582] = "",
		[584] = "",
		[594] = "",
		[595] = "",
		[596] = "",
	},
	[584] = {
		[571] = "",
		[572] = "",
		[573] = "",
		[583] = "",
		[585] = "",
		[595] = "",
		[596] = "",
		[597] = "",
	},
	[585] = {
		[572] = "",
		[573] = "",
		[574] = "",
		[584] = "",
		[586] = "",
		[596] = "",
		[597] = "",
		[598] = "",
	},
	[586] = {
		[573] = "",
		[574] = "",
		[575] = "",
		[585] = "",
		[587] = "",
		[597] = "",
		[598] = "",
		[599] = "",
	},
	[587] = {
		[574] = "",
		[575] = "",
		[576] = "",
		[586] = "",
		[588] = "",
		[598] = "",
		[599] = "",
		[600] = "",
	},
	[588] = {
		[575] = "",
		[576] = "",
		[577] = "",
		[587] = "",
		[589] = "",
		[599] = "",
		[600] = "",
		[601] = "",
	},
	[589] = {
		[576] = "",
		[577] = "",
		[578] = "",
		[588] = "",
		[590] = "",
		[600] = "",
		[601] = "",
		[602] = "",
	},
	[590] = {
		[577] = "",
		[578] = "",
		[579] = "",
		[589] = "",
		[591] = "",
		[601] = "",
		[602] = "",
		[603] = "",
	},
	[591] = {
		[578] = "",
		[579] = "",
		[590] = "",
		[602] = "",
		[603] = "",
	},
	[592] = {
		[580] = "",
		[581] = "",
		[593] = "",
		[604] = "",
		[605] = "",
	},
	[593] = {
		[580] = "",
		[581] = "",
		[582] = "",
		[592] = "",
		[594] = "",
		[604] = "",
		[605] = "",
		[606] = "",
	},
	[594] = {
		[581] = "",
		[582] = "",
		[583] = "",
		[593] = "",
		[595] = "",
		[605] = "",
		[606] = "",
		[607] = "",
	},
	[595] = {
		[582] = "",
		[583] = "",
		[584] = "",
		[594] = "",
		[596] = "",
		[606] = "",
		[607] = "",
		[608] = "",
	},
	[596] = {
		[583] = "",
		[584] = "",
		[585] = "",
		[595] = "",
		[597] = "",
		[607] = "",
		[608] = "",
		[609] = "",
	},
	[597] = {
		[584] = "",
		[585] = "",
		[586] = "",
		[596] = "",
		[598] = "",
		[608] = "",
		[609] = "",
		[610] = "",
	},
	[598] = {
		[585] = "",
		[586] = "",
		[587] = "",
		[597] = "",
		[599] = "",
		[609] = "",
		[610] = "",
		[611] = "",
	},
	[599] = {
		[586] = "",
		[587] = "",
		[588] = "",
		[598] = "",
		[600] = "",
		[610] = "",
		[611] = "",
		[612] = "",
	},
	[600] = {
		[587] = "",
		[588] = "",
		[589] = "",
		[599] = "",
		[601] = "",
		[611] = "",
		[612] = "",
		[613] = "",
	},
	[601] = {
		[588] = "",
		[589] = "",
		[590] = "",
		[600] = "",
		[602] = "",
		[612] = "",
		[613] = "",
		[614] = "",
	},
	[602] = {
		[589] = "",
		[590] = "",
		[591] = "",
		[601] = "",
		[603] = "",
		[613] = "",
		[614] = "",
		[615] = "",
	},
	[603] = {
		[590] = "",
		[591] = "",
		[602] = "",
		[614] = "",
		[615] = "",
		[2522] = "",
		[2531] = "",
		[2540] = "",
		[2541] = "",
		[2551] = "",
	},
	[604] = {
		[592] = "",
		[593] = "",
		[605] = "",
		[616] = "",
		[617] = "",
	},
	[605] = {
		[592] = "",
		[593] = "",
		[594] = "",
		[604] = "",
		[606] = "",
		[616] = "",
		[617] = "",
		[618] = "",
	},
	[606] = {
		[593] = "",
		[594] = "",
		[595] = "",
		[605] = "",
		[607] = "",
		[617] = "",
		[618] = "",
		[619] = "",
	},
	[607] = {
		[594] = "",
		[595] = "",
		[596] = "",
		[606] = "",
		[608] = "",
		[618] = "",
		[619] = "",
		[620] = "",
	},
	[608] = {
		[595] = "",
		[596] = "",
		[597] = "",
		[607] = "",
		[609] = "",
		[619] = "",
		[620] = "",
		[621] = "",
	},
	[609] = {
		[596] = "",
		[597] = "",
		[598] = "",
		[608] = "",
		[610] = "",
		[620] = "",
		[621] = "",
		[622] = "",
	},
	[610] = {
		[597] = "",
		[598] = "",
		[599] = "",
		[609] = "",
		[611] = "",
		[621] = "",
		[622] = "",
		[623] = "",
	},
	[611] = {
		[598] = "",
		[599] = "",
		[600] = "",
		[610] = "",
		[612] = "",
		[622] = "",
		[623] = "",
		[624] = "",
	},
	[612] = {
		[599] = "",
		[600] = "",
		[601] = "",
		[611] = "",
		[613] = "",
		[623] = "",
		[624] = "",
		[625] = "",
	},
	[613] = {
		[600] = "",
		[601] = "",
		[602] = "",
		[612] = "",
		[614] = "",
		[624] = "",
		[625] = "",
		[626] = "",
	},
	[614] = {
		[601] = "",
		[602] = "",
		[603] = "",
		[613] = "",
		[615] = "",
		[625] = "",
		[626] = "",
		[627] = "",
	},
	[615] = {
		[602] = "",
		[603] = "",
		[614] = "",
		[626] = "",
		[627] = "",
		[2531] = "",
		[2540] = "",
		[2549] = "",
	},
	[616] = {
		[604] = "",
		[605] = "",
		[617] = "",
		[628] = "",
		[629] = "",
	},
	[617] = {
		[604] = "",
		[605] = "",
		[606] = "",
		[616] = "",
		[618] = "",
		[628] = "",
		[629] = "",
		[630] = "",
	},
	[618] = {
		[605] = "",
		[606] = "",
		[607] = "",
		[617] = "",
		[619] = "",
		[629] = "",
		[630] = "",
		[631] = "",
	},
	[619] = {
		[606] = "",
		[607] = "",
		[608] = "",
		[618] = "",
		[620] = "",
		[630] = "",
		[631] = "",
		[632] = "",
	},
	[620] = {
		[607] = "",
		[608] = "",
		[609] = "",
		[619] = "",
		[621] = "",
		[631] = "",
		[632] = "",
		[633] = "",
	},
	[621] = {
		[608] = "",
		[609] = "",
		[610] = "",
		[620] = "",
		[622] = "",
		[632] = "",
		[633] = "",
		[634] = "",
	},
	[622] = {
		[609] = "",
		[610] = "",
		[611] = "",
		[621] = "",
		[623] = "",
		[633] = "",
		[634] = "",
		[635] = "",
	},
	[623] = {
		[610] = "",
		[611] = "",
		[612] = "",
		[622] = "",
		[624] = "",
		[634] = "",
		[635] = "",
	},
	[624] = {
		[611] = "",
		[612] = "",
		[613] = "",
		[623] = "",
		[625] = "",
		[635] = "",
		[637] = "",
	},
	[625] = {
		[612] = "",
		[613] = "",
		[614] = "",
		[624] = "",
		[626] = "",
		[637] = "",
		[638] = "",
	},
	[626] = {
		[613] = "",
		[614] = "",
		[615] = "",
		[625] = "",
		[627] = "",
		[637] = "",
		[638] = "",
	},
	[627] = {
		[614] = "",
		[615] = "",
		[626] = "",
		[638] = "",
		[2531] = "",
		[2540] = "",
		[2548] = "",
		[2549] = "",
	},
	[628] = {
		[616] = "",
		[617] = "",
		[629] = "",
	},
	[629] = {
		[616] = "",
		[617] = "",
		[618] = "",
		[628] = "",
		[630] = "",
	},
	[630] = {
		[617] = "",
		[618] = "",
		[619] = "",
		[629] = "",
		[631] = "",
	},
	[631] = {
		[618] = "",
		[619] = "",
		[620] = "",
		[630] = "",
		[632] = "",
	},
	[632] = {
		[619] = "",
		[620] = "",
		[621] = "",
		[631] = "",
		[633] = "",
	},
	[633] = {
		[620] = "",
		[621] = "",
		[622] = "",
		[632] = "",
		[634] = "",
	},
	[634] = {
		[621] = "",
		[622] = "",
		[623] = "",
		[633] = "",
		[635] = "",
	},
	[635] = {
		[622] = "",
		[623] = "",
		[624] = "",
		[634] = "",
	},
	[637] = {
		[624] = "",
		[625] = "",
		[626] = "",
		[638] = "",
	},
	[638] = {
		[625] = "",
		[626] = "",
		[627] = "",
		[637] = "",
	},
	[640] = {
		[308] = "",
		[313] = "",
		[318] = "",
		[641] = "",
		[650] = "",
		[651] = "",
	},
	[641] = {
		[640] = "",
		[642] = "",
		[650] = "",
		[651] = "",
		[652] = "",
	},
	[642] = {
		[641] = "",
		[643] = "",
		[651] = "",
		[652] = "",
		[653] = "",
		[2381] = "",
		[2861] = "",
	},
	[643] = {
		[642] = "",
		[644] = "",
		[652] = "",
		[653] = "",
		[654] = "",
		[2381] = "",
		[2382] = "",
		[2860] = "",
	},
	[644] = {
		[643] = "",
		[645] = "",
		[653] = "",
		[654] = "",
		[655] = "",
		[2382] = "",
		[2383] = "",
		[2860] = "",
	},
	[645] = {
		[644] = "",
		[646] = "",
		[654] = "",
		[655] = "",
		[656] = "",
		[2383] = "",
		[2384] = "",
	},
	[646] = {
		[645] = "",
		[647] = "",
		[655] = "",
		[656] = "",
		[657] = "",
		[2384] = "",
		[2385] = "",
	},
	[647] = {
		[646] = "",
		[648] = "",
		[656] = "",
		[657] = "",
		[658] = "",
		[2385] = "",
		[2386] = "",
	},
	[648] = {
		[647] = "",
		[649] = "",
		[657] = "",
		[658] = "",
		[659] = "",
		[2386] = "",
	},
	[649] = {
		[648] = "",
		[658] = "",
		[659] = "",
	},
	[650] = {
		[313] = "",
		[318] = "",
		[323] = "",
		[640] = "",
		[641] = "",
		[651] = "",
		[660] = "",
		[661] = "",
	},
	[651] = {
		[640] = "",
		[641] = "",
		[642] = "",
		[650] = "",
		[652] = "",
		[660] = "",
		[661] = "",
		[662] = "",
	},
	[652] = {
		[641] = "",
		[642] = "",
		[643] = "",
		[651] = "",
		[653] = "",
		[661] = "",
		[662] = "",
		[663] = "",
	},
	[653] = {
		[642] = "",
		[643] = "",
		[644] = "",
		[652] = "",
		[654] = "",
		[662] = "",
		[663] = "",
		[664] = "",
		[2860] = "",
	},
	[654] = {
		[643] = "",
		[644] = "",
		[645] = "",
		[653] = "",
		[655] = "",
		[663] = "",
		[664] = "",
		[665] = "",
		[2860] = "",
	},
	[655] = {
		[644] = "",
		[645] = "",
		[646] = "",
		[654] = "",
		[656] = "",
		[664] = "",
		[665] = "",
		[666] = "",
	},
	[656] = {
		[645] = "",
		[646] = "",
		[647] = "",
		[655] = "",
		[657] = "",
		[665] = "",
		[666] = "",
		[667] = "",
	},
	[657] = {
		[646] = "",
		[647] = "",
		[648] = "",
		[656] = "",
		[658] = "",
		[666] = "",
		[667] = "",
		[668] = "",
	},
	[658] = {
		[647] = "",
		[648] = "",
		[649] = "",
		[657] = "",
		[659] = "",
		[667] = "",
		[668] = "",
		[669] = "",
	},
	[659] = {
		[648] = "",
		[649] = "",
		[658] = "",
		[668] = "",
		[669] = "",
	},
	[660] = {
		[318] = "",
		[323] = "",
		[328] = "",
		[650] = "",
		[651] = "",
		[661] = "",
		[670] = "",
		[671] = "",
	},
	[661] = {
		[650] = "",
		[651] = "",
		[652] = "",
		[660] = "",
		[662] = "",
		[670] = "",
		[671] = "",
		[672] = "",
	},
	[662] = {
		[651] = "",
		[652] = "",
		[653] = "",
		[661] = "",
		[663] = "",
		[671] = "",
		[672] = "",
		[673] = "",
	},
	[663] = {
		[652] = "",
		[653] = "",
		[654] = "",
		[662] = "",
		[664] = "",
		[672] = "",
		[673] = "",
		[674] = "",
	},
	[664] = {
		[653] = "",
		[654] = "",
		[655] = "",
		[663] = "",
		[665] = "",
		[673] = "",
		[674] = "",
		[675] = "",
	},
	[665] = {
		[654] = "",
		[655] = "",
		[656] = "",
		[664] = "",
		[666] = "",
		[674] = "",
		[675] = "",
		[676] = "",
	},
	[666] = {
		[655] = "",
		[656] = "",
		[657] = "",
		[665] = "",
		[667] = "",
		[675] = "",
		[676] = "",
		[677] = "",
	},
	[667] = {
		[656] = "",
		[657] = "",
		[658] = "",
		[666] = "",
		[668] = "",
		[676] = "",
		[677] = "",
		[678] = "",
	},
	[668] = {
		[657] = "",
		[658] = "",
		[659] = "",
		[667] = "",
		[669] = "",
		[677] = "",
		[678] = "",
		[679] = "",
	},
	[669] = {
		[658] = "",
		[659] = "",
		[668] = "",
		[678] = "",
		[679] = "",
	},
	[670] = {
		[323] = "",
		[328] = "",
		[333] = "",
		[660] = "",
		[661] = "",
		[671] = "",
		[680] = "",
		[681] = "",
	},
	[671] = {
		[660] = "",
		[661] = "",
		[662] = "",
		[670] = "",
		[672] = "",
		[680] = "",
		[681] = "",
		[682] = "",
	},
	[672] = {
		[661] = "",
		[662] = "",
		[663] = "",
		[671] = "",
		[673] = "",
		[681] = "",
		[682] = "",
		[683] = "",
	},
	[673] = {
		[662] = "",
		[663] = "",
		[664] = "",
		[672] = "",
		[674] = "",
		[682] = "",
		[683] = "",
		[684] = "",
	},
	[674] = {
		[663] = "",
		[664] = "",
		[665] = "",
		[673] = "",
		[675] = "",
		[683] = "",
		[684] = "",
		[685] = "",
	},
	[675] = {
		[664] = "",
		[665] = "",
		[666] = "",
		[674] = "",
		[676] = "",
		[684] = "",
		[685] = "",
		[686] = "",
	},
	[676] = {
		[665] = "",
		[666] = "",
		[667] = "",
		[675] = "",
		[677] = "",
		[685] = "",
		[686] = "",
		[687] = "",
	},
	[677] = {
		[666] = "",
		[667] = "",
		[668] = "",
		[676] = "",
		[678] = "",
		[686] = "",
		[687] = "",
		[688] = "",
	},
	[678] = {
		[667] = "",
		[668] = "",
		[669] = "",
		[677] = "",
		[679] = "",
		[687] = "",
		[688] = "",
		[689] = "",
	},
	[679] = {
		[668] = "",
		[669] = "",
		[678] = "",
		[688] = "",
		[689] = "",
	},
	[680] = {
		[328] = "",
		[333] = "",
		[338] = "",
		[670] = "",
		[671] = "",
		[681] = "",
		[690] = "",
		[691] = "",
	},
	[681] = {
		[670] = "",
		[671] = "",
		[672] = "",
		[680] = "",
		[682] = "",
		[690] = "",
		[691] = "",
		[692] = "",
	},
	[682] = {
		[671] = "",
		[672] = "",
		[673] = "",
		[681] = "",
		[683] = "",
		[691] = "",
		[692] = "",
		[693] = "",
	},
	[683] = {
		[672] = "",
		[673] = "",
		[674] = "",
		[682] = "",
		[684] = "",
		[692] = "",
		[693] = "",
		[694] = "",
	},
	[684] = {
		[673] = "",
		[674] = "",
		[675] = "",
		[683] = "",
		[685] = "",
		[693] = "",
		[694] = "",
		[695] = "",
	},
	[685] = {
		[674] = "",
		[675] = "",
		[676] = "",
		[684] = "",
		[686] = "",
		[694] = "",
		[695] = "",
		[696] = "",
	},
	[686] = {
		[675] = "",
		[676] = "",
		[677] = "",
		[685] = "",
		[687] = "",
		[695] = "",
		[696] = "",
		[697] = "",
	},
	[687] = {
		[676] = "",
		[677] = "",
		[678] = "",
		[686] = "",
		[688] = "",
		[696] = "",
		[697] = "",
		[698] = "",
	},
	[688] = {
		[677] = "",
		[678] = "",
		[679] = "",
		[687] = "",
		[689] = "",
		[697] = "",
		[698] = "",
		[699] = "",
	},
	[689] = {
		[678] = "",
		[679] = "",
		[688] = "",
		[698] = "",
		[699] = "",
	},
	[690] = {
		[333] = "",
		[338] = "",
		[343] = "",
		[680] = "",
		[681] = "",
		[691] = "",
		[700] = "",
		[701] = "",
	},
	[691] = {
		[680] = "",
		[681] = "",
		[682] = "",
		[690] = "",
		[692] = "",
		[700] = "",
		[701] = "",
		[702] = "",
	},
	[692] = {
		[681] = "",
		[682] = "",
		[683] = "",
		[691] = "",
		[693] = "",
		[701] = "",
		[702] = "",
		[703] = "",
	},
	[693] = {
		[682] = "",
		[683] = "",
		[684] = "",
		[692] = "",
		[694] = "",
		[702] = "",
		[703] = "",
		[704] = "",
	},
	[694] = {
		[683] = "",
		[684] = "",
		[685] = "",
		[693] = "",
		[695] = "",
		[703] = "",
		[704] = "",
		[705] = "",
	},
	[695] = {
		[684] = "",
		[685] = "",
		[686] = "",
		[694] = "",
		[696] = "",
		[704] = "",
		[705] = "",
		[706] = "",
	},
	[696] = {
		[685] = "",
		[686] = "",
		[687] = "",
		[695] = "",
		[697] = "",
		[705] = "",
		[706] = "",
		[707] = "",
	},
	[697] = {
		[686] = "",
		[687] = "",
		[688] = "",
		[696] = "",
		[698] = "",
		[706] = "",
		[707] = "",
		[708] = "",
	},
	[698] = {
		[687] = "",
		[688] = "",
		[689] = "",
		[697] = "",
		[699] = "",
		[707] = "",
		[708] = "",
		[709] = "",
	},
	[699] = {
		[688] = "",
		[689] = "",
		[698] = "",
		[708] = "",
		[709] = "",
	},
	[700] = {
		[338] = "",
		[343] = "",
		[348] = "",
		[690] = "",
		[691] = "",
		[701] = "",
		[710] = "",
		[711] = "",
	},
	[701] = {
		[690] = "",
		[691] = "",
		[692] = "",
		[700] = "",
		[702] = "",
		[710] = "",
		[711] = "",
		[712] = "",
	},
	[702] = {
		[691] = "",
		[692] = "",
		[693] = "",
		[701] = "",
		[703] = "",
		[711] = "",
		[712] = "",
		[713] = "",
	},
	[703] = {
		[692] = "",
		[693] = "",
		[694] = "",
		[702] = "",
		[704] = "",
		[712] = "",
		[713] = "",
		[714] = "",
	},
	[704] = {
		[693] = "",
		[694] = "",
		[695] = "",
		[703] = "",
		[705] = "",
		[713] = "",
		[714] = "",
		[715] = "",
	},
	[705] = {
		[694] = "",
		[695] = "",
		[696] = "",
		[704] = "",
		[706] = "",
		[714] = "",
		[715] = "",
		[716] = "",
	},
	[706] = {
		[695] = "",
		[696] = "",
		[697] = "",
		[705] = "",
		[707] = "",
		[715] = "",
		[716] = "",
		[717] = "",
	},
	[707] = {
		[696] = "",
		[697] = "",
		[698] = "",
		[706] = "",
		[708] = "",
		[716] = "",
		[717] = "",
		[718] = "",
	},
	[708] = {
		[697] = "",
		[698] = "",
		[699] = "",
		[707] = "",
		[709] = "",
		[717] = "",
		[718] = "",
		[719] = "",
	},
	[709] = {
		[698] = "",
		[699] = "",
		[708] = "",
		[718] = "",
		[719] = "",
	},
	[710] = {
		[700] = "",
		[701] = "",
		[711] = "",
		[720] = "",
		[721] = "",
	},
	[711] = {
		[700] = "",
		[701] = "",
		[702] = "",
		[710] = "",
		[712] = "",
		[720] = "",
		[721] = "",
		[722] = "",
	},
	[712] = {
		[701] = "",
		[702] = "",
		[703] = "",
		[711] = "",
		[713] = "",
		[721] = "",
		[722] = "",
		[723] = "",
	},
	[713] = {
		[702] = "",
		[703] = "",
		[704] = "",
		[712] = "",
		[714] = "",
		[722] = "",
		[723] = "",
		[724] = "",
	},
	[714] = {
		[703] = "",
		[704] = "",
		[705] = "",
		[713] = "",
		[715] = "",
		[723] = "",
		[724] = "",
		[725] = "",
	},
	[715] = {
		[704] = "",
		[705] = "",
		[706] = "",
		[714] = "",
		[716] = "",
		[724] = "",
		[725] = "",
		[726] = "",
	},
	[716] = {
		[705] = "",
		[706] = "",
		[707] = "",
		[715] = "",
		[717] = "",
		[725] = "",
		[726] = "",
		[727] = "",
	},
	[717] = {
		[706] = "",
		[707] = "",
		[708] = "",
		[716] = "",
		[718] = "",
		[726] = "",
		[727] = "",
		[728] = "",
	},
	[718] = {
		[707] = "",
		[708] = "",
		[709] = "",
		[717] = "",
		[719] = "",
		[727] = "",
		[728] = "",
		[729] = "",
	},
	[719] = {
		[708] = "",
		[709] = "",
		[718] = "",
		[728] = "",
		[729] = "",
	},
	[720] = {
		[710] = "",
		[711] = "",
		[721] = "",
		[730] = "",
		[731] = "",
	},
	[721] = {
		[710] = "",
		[711] = "",
		[712] = "",
		[720] = "",
		[722] = "",
		[730] = "",
		[731] = "",
		[732] = "",
	},
	[722] = {
		[711] = "",
		[712] = "",
		[713] = "",
		[721] = "",
		[723] = "",
		[731] = "",
		[732] = "",
		[733] = "",
	},
	[723] = {
		[712] = "",
		[713] = "",
		[714] = "",
		[722] = "",
		[724] = "",
		[732] = "",
		[733] = "",
		[734] = "",
	},
	[724] = {
		[713] = "",
		[714] = "",
		[715] = "",
		[723] = "",
		[725] = "",
		[733] = "",
		[734] = "",
		[735] = "",
	},
	[725] = {
		[714] = "",
		[715] = "",
		[716] = "",
		[724] = "",
		[726] = "",
		[734] = "",
		[735] = "",
		[736] = "",
	},
	[726] = {
		[715] = "",
		[716] = "",
		[717] = "",
		[725] = "",
		[727] = "",
		[735] = "",
		[736] = "",
		[737] = "",
	},
	[727] = {
		[716] = "",
		[717] = "",
		[718] = "",
		[726] = "",
		[728] = "",
		[736] = "",
		[737] = "",
		[738] = "",
	},
	[728] = {
		[717] = "",
		[718] = "",
		[719] = "",
		[727] = "",
		[729] = "",
		[737] = "",
		[738] = "",
	},
	[729] = {
		[718] = "",
		[719] = "",
		[728] = "",
		[738] = "",
	},
	[730] = {
		[720] = "",
		[721] = "",
		[731] = "",
		[740] = "",
		[741] = "",
		[2879] = "",
	},
	[731] = {
		[720] = "",
		[721] = "",
		[722] = "",
		[730] = "",
		[732] = "",
		[740] = "",
		[741] = "",
		[742] = "",
	},
	[732] = {
		[721] = "",
		[722] = "",
		[723] = "",
		[731] = "",
		[733] = "",
		[741] = "",
		[742] = "",
		[743] = "",
	},
	[733] = {
		[722] = "",
		[723] = "",
		[724] = "",
		[732] = "",
		[734] = "",
		[742] = "",
		[743] = "",
		[744] = "",
	},
	[734] = {
		[723] = "",
		[724] = "",
		[725] = "",
		[733] = "",
		[735] = "",
		[743] = "",
		[744] = "",
		[745] = "",
	},
	[735] = {
		[724] = "",
		[725] = "",
		[726] = "",
		[734] = "",
		[736] = "",
		[744] = "",
		[745] = "",
		[746] = "",
	},
	[736] = {
		[725] = "",
		[726] = "",
		[727] = "",
		[735] = "",
		[737] = "",
		[745] = "",
		[746] = "",
		[747] = "",
	},
	[737] = {
		[726] = "",
		[727] = "",
		[728] = "",
		[736] = "",
		[738] = "",
		[746] = "",
		[747] = "",
		[748] = "",
	},
	[738] = {
		[727] = "",
		[728] = "",
		[729] = "",
		[737] = "",
		[747] = "",
		[748] = "",
	},
	[740] = {
		[352] = "",
		[357] = "",
		[363] = "",
		[730] = "",
		[731] = "",
		[741] = "",
		[750] = "",
		[751] = "",
		[2879] = "",
	},
	[741] = {
		[730] = "",
		[731] = "",
		[732] = "",
		[740] = "",
		[742] = "",
		[750] = "",
		[751] = "",
	},
	[742] = {
		[731] = "",
		[732] = "",
		[733] = "",
		[741] = "",
		[743] = "",
		[752] = "",
		[753] = "",
	},
	[743] = {
		[732] = "",
		[733] = "",
		[734] = "",
		[742] = "",
		[744] = "",
		[752] = "",
		[753] = "",
		[754] = "",
	},
	[744] = {
		[733] = "",
		[734] = "",
		[735] = "",
		[743] = "",
		[745] = "",
		[753] = "",
		[754] = "",
		[755] = "",
	},
	[745] = {
		[734] = "",
		[735] = "",
		[736] = "",
		[744] = "",
		[746] = "",
		[754] = "",
		[755] = "",
		[756] = "",
	},
	[746] = {
		[735] = "",
		[736] = "",
		[737] = "",
		[745] = "",
		[747] = "",
		[755] = "",
		[756] = "",
		[757] = "",
	},
	[747] = {
		[736] = "",
		[737] = "",
		[738] = "",
		[746] = "",
		[748] = "",
		[756] = "",
		[757] = "",
		[758] = "",
	},
	[748] = {
		[737] = "",
		[738] = "",
		[747] = "",
		[757] = "",
		[758] = "",
	},
	[750] = {
		[363] = "",
		[740] = "",
		[741] = "",
		[751] = "",
		[2879] = "",
	},
	[751] = {
		[740] = "",
		[741] = "",
		[750] = "",
		[752] = "",
		[760] = "",
		[2862] = "",
	},
	[752] = {
		[742] = "",
		[743] = "",
		[751] = "",
		[753] = "",
		[760] = "",
		[761] = "",
		[2862] = "",
	},
	[753] = {
		[742] = "",
		[743] = "",
		[744] = "",
		[752] = "",
		[754] = "",
		[761] = "",
		[2863] = "",
	},
	[754] = {
		[743] = "",
		[744] = "",
		[745] = "",
		[753] = "",
		[755] = "",
		[2863] = "",
	},
	[755] = {
		[744] = "",
		[745] = "",
		[746] = "",
		[754] = "",
		[756] = "",
	},
	[756] = {
		[745] = "",
		[746] = "",
		[747] = "",
		[755] = "",
		[757] = "",
	},
	[757] = {
		[746] = "",
		[747] = "",
		[748] = "",
		[756] = "",
		[758] = "",
	},
	[758] = {
		[747] = "",
		[748] = "",
		[757] = "",
	},
	[760] = {
		[751] = "",
		[752] = "",
		[761] = "",
		[762] = "",
		[763] = "",
		[2862] = "",
	},
	[761] = {
		[752] = "",
		[753] = "",
		[760] = "",
		[762] = "",
		[763] = "",
		[2862] = "",
		[2863] = "",
		[2864] = "",
	},
	[762] = {
		[760] = "",
		[761] = "",
		[763] = "",
		[764] = "",
		[765] = "",
	},
	[763] = {
		[760] = "",
		[761] = "",
		[762] = "",
		[764] = "",
		[765] = "",
		[2864] = "",
	},
	[764] = {
		[762] = "",
		[763] = "",
		[765] = "",
		[766] = "",
		[767] = "",
	},
	[765] = {
		[762] = "",
		[763] = "",
		[764] = "",
		[766] = "",
		[767] = "",
	},
	[766] = {
		[764] = "",
		[765] = "",
		[767] = "",
		[768] = "",
		[769] = "",
	},
	[767] = {
		[764] = "",
		[765] = "",
		[766] = "",
		[768] = "",
		[769] = "",
	},
	[768] = {
		[766] = "",
		[767] = "",
		[769] = "",
		[770] = "",
		[771] = "",
	},
	[769] = {
		[766] = "",
		[767] = "",
		[768] = "",
		[770] = "",
		[771] = "",
	},
	[770] = {
		[768] = "",
		[769] = "",
		[771] = "",
		[772] = "",
		[773] = "",
	},
	[771] = {
		[768] = "",
		[769] = "",
		[770] = "",
		[772] = "",
		[773] = "",
	},
	[772] = {
		[770] = "",
		[771] = "",
		[773] = "",
		[774] = "",
		[775] = "",
	},
	[773] = {
		[770] = "",
		[771] = "",
		[772] = "",
		[774] = "",
		[775] = "",
	},
	[774] = {
		[772] = "",
		[773] = "",
		[775] = "",
	},
	[775] = {
		[772] = "",
		[773] = "",
		[774] = "",
	},
	[776] = {
		[761] = "",
		[763] = "",
		[765] = "",
		[777] = "",
		[778] = "",
		[779] = "",
		[2863] = "",
	},
	[777] = {
		[776] = "",
		[778] = "",
		[779] = "",
		[2863] = "",
		[2874] = "",
		[2878] = "",
	},
	[778] = {
		[765] = "",
		[767] = "",
		[776] = "",
		[777] = "",
		[779] = "",
		[780] = "",
		[781] = "",
	},
	[779] = {
		[776] = "",
		[777] = "",
		[778] = "",
		[780] = "",
		[781] = "",
		[2878] = "",
	},
	[780] = {
		[767] = "",
		[769] = "",
		[778] = "",
		[779] = "",
		[781] = "",
		[782] = "",
		[783] = "",
	},
	[781] = {
		[778] = "",
		[779] = "",
		[780] = "",
		[782] = "",
		[783] = "",
	},
	[782] = {
		[769] = "",
		[771] = "",
		[780] = "",
		[781] = "",
		[783] = "",
	},
	[783] = {
		[780] = "",
		[781] = "",
		[782] = "",
	},
	[786] = {
		[777] = "",
		[779] = "",
		[781] = "",
		[787] = "",
		[788] = "",
		[789] = "",
	},
	[787] = {
		[786] = "",
		[788] = "",
		[789] = "",
	},
	[788] = {
		[779] = "",
		[781] = "",
		[783] = "",
		[786] = "",
		[787] = "",
		[789] = "",
		[790] = "",
		[791] = "",
	},
	[789] = {
		[786] = "",
		[787] = "",
		[788] = "",
		[790] = "",
		[791] = "",
	},
	[790] = {
		[781] = "",
		[783] = "",
		[788] = "",
		[789] = "",
		[791] = "",
		[792] = "",
		[793] = "",
	},
	[791] = {
		[788] = "",
		[789] = "",
		[790] = "",
		[792] = "",
		[793] = "",
	},
	[792] = {
		[783] = "",
		[790] = "",
		[791] = "",
		[793] = "",
	},
	[793] = {
		[790] = "",
		[791] = "",
		[792] = "",
	},
	[794] = {
		[786] = "",
		[787] = "",
		[788] = "",
		[789] = "",
		[791] = "",
		[795] = "",
		[797] = "",
		[798] = "",
	},
	[795] = {
		[787] = "",
		[789] = "",
		[794] = "",
		[796] = "",
		[797] = "",
		[798] = "",
		[799] = "",
	},
	[796] = {
		[795] = "",
		[798] = "",
		[799] = "",
	},
	[797] = {
		[787] = "",
		[788] = "",
		[789] = "",
		[790] = "",
		[791] = "",
		[793] = "",
		[794] = "",
		[795] = "",
		[798] = "",
		[800] = "",
	},
	[798] = {
		[794] = "",
		[795] = "",
		[796] = "",
		[797] = "",
		[799] = "",
		[800] = "",
		[802] = "",
	},
	[799] = {
		[795] = "",
		[796] = "",
		[798] = "",
		[802] = "",
	},
	[800] = {
		[789] = "",
		[790] = "",
		[791] = "",
		[792] = "",
		[793] = "",
		[797] = "",
		[798] = "",
		[803] = "",
		[804] = "",
	},
	[802] = {
		[798] = "",
		[799] = "",
		[805] = "",
	},
	[803] = {
		[791] = "",
		[792] = "",
		[793] = "",
		[800] = "",
		[804] = "",
	},
	[804] = {
		[793] = "",
		[800] = "",
		[803] = "",
		[805] = "",
	},
	[805] = {
		[802] = "",
		[804] = "",
	},
	[806] = {
		[807] = "",
		[813] = "",
		[814] = "",
		[2176] = "Jump1",
		[3620] = "Jump",
		[3621] = "Jump",
	},
	[807] = {
		[806] = "",
		[808] = "",
		[813] = "",
		[814] = "",
		[815] = "",
		[2176] = "Jump1",
		[2177] = "Jump1",
	},
	[808] = {
		[807] = "",
		[809] = "",
		[814] = "",
		[815] = "",
		[816] = "",
		[2177] = "Jump1",
		[2178] = "Jump1",
	},
	[809] = {
		[808] = "",
		[810] = "",
		[815] = "",
		[816] = "",
		[817] = "",
		[2178] = "Jump1",
	},
	[810] = {
		[809] = "",
		[811] = "",
		[816] = "",
		[817] = "",
		[818] = "",
	},
	[811] = {
		[810] = "",
		[812] = "",
		[817] = "",
		[818] = "",
		[819] = "",
	},
	[812] = {
		[811] = "",
		[818] = "",
		[819] = "",
	},
	[813] = {
		[806] = "",
		[807] = "",
		[814] = "",
		[820] = "",
		[821] = "",
		[3620] = "Jump",
		[3621] = "Jump",
	},
	[814] = {
		[806] = "",
		[807] = "",
		[808] = "",
		[813] = "",
		[815] = "",
		[820] = "",
		[821] = "",
		[822] = "",
	},
	[815] = {
		[807] = "",
		[808] = "",
		[809] = "",
		[814] = "",
		[816] = "",
		[821] = "",
		[822] = "",
		[823] = "",
	},
	[816] = {
		[808] = "",
		[809] = "",
		[810] = "",
		[815] = "",
		[817] = "",
		[822] = "",
		[823] = "",
		[824] = "",
	},
	[817] = {
		[809] = "",
		[810] = "",
		[811] = "",
		[816] = "",
		[818] = "",
		[823] = "",
		[824] = "",
		[825] = "",
	},
	[818] = {
		[810] = "",
		[811] = "",
		[812] = "",
		[817] = "",
		[819] = "",
		[824] = "",
		[825] = "",
		[826] = "",
	},
	[819] = {
		[811] = "",
		[812] = "",
		[818] = "",
		[825] = "",
		[826] = "",
	},
	[820] = {
		[813] = "",
		[814] = "",
		[821] = "",
		[827] = "",
		[828] = "",
		[3621] = "Jump",
	},
	[821] = {
		[813] = "",
		[814] = "",
		[815] = "",
		[820] = "",
		[822] = "",
		[827] = "",
		[828] = "",
		[829] = "",
	},
	[822] = {
		[814] = "",
		[815] = "",
		[816] = "",
		[821] = "",
		[823] = "",
		[828] = "",
		[829] = "",
		[830] = "",
	},
	[823] = {
		[815] = "",
		[816] = "",
		[817] = "",
		[822] = "",
		[824] = "",
		[829] = "",
		[830] = "",
		[831] = "",
	},
	[824] = {
		[816] = "",
		[817] = "",
		[818] = "",
		[823] = "",
		[825] = "",
		[830] = "",
		[831] = "",
		[832] = "",
	},
	[825] = {
		[817] = "",
		[818] = "",
		[819] = "",
		[824] = "",
		[826] = "",
		[831] = "",
		[832] = "",
		[833] = "",
	},
	[826] = {
		[818] = "",
		[819] = "",
		[825] = "",
		[832] = "",
		[833] = "",
	},
	[827] = {
		[820] = "",
		[821] = "",
		[828] = "",
		[834] = "",
		[835] = "",
		[2840] = "",
		[2843] = "",
	},
	[828] = {
		[820] = "",
		[821] = "",
		[822] = "",
		[827] = "",
		[829] = "",
		[834] = "",
		[835] = "",
		[836] = "",
	},
	[829] = {
		[821] = "",
		[822] = "",
		[823] = "",
		[828] = "",
		[830] = "",
		[835] = "",
		[836] = "",
		[837] = "",
	},
	[830] = {
		[822] = "",
		[823] = "",
		[824] = "",
		[829] = "",
		[831] = "",
		[836] = "",
		[837] = "",
		[838] = "",
	},
	[831] = {
		[823] = "",
		[824] = "",
		[825] = "",
		[830] = "",
		[832] = "",
		[837] = "",
		[838] = "",
		[839] = "",
	},
	[832] = {
		[824] = "",
		[825] = "",
		[826] = "",
		[831] = "",
		[833] = "",
		[838] = "",
		[839] = "",
		[840] = "",
	},
	[833] = {
		[825] = "",
		[826] = "",
		[832] = "",
		[839] = "",
		[840] = "",
	},
	[834] = {
		[827] = "",
		[828] = "",
		[835] = "",
		[841] = "",
		[842] = "",
		[2840] = "",
		[2843] = "",
	},
	[835] = {
		[827] = "",
		[828] = "",
		[829] = "",
		[834] = "",
		[836] = "",
		[841] = "",
		[842] = "",
		[843] = "",
	},
	[836] = {
		[828] = "",
		[829] = "",
		[830] = "",
		[835] = "",
		[837] = "",
		[842] = "",
		[843] = "",
		[844] = "",
	},
	[837] = {
		[829] = "",
		[830] = "",
		[831] = "",
		[836] = "",
		[838] = "",
		[843] = "",
		[844] = "",
		[845] = "",
	},
	[838] = {
		[830] = "",
		[831] = "",
		[832] = "",
		[837] = "",
		[839] = "",
		[844] = "",
		[845] = "",
		[846] = "",
	},
	[839] = {
		[831] = "",
		[832] = "",
		[833] = "",
		[838] = "",
		[840] = "",
		[845] = "",
		[846] = "",
		[847] = "",
	},
	[840] = {
		[832] = "",
		[833] = "",
		[839] = "",
		[846] = "",
		[847] = "",
	},
	[841] = {
		[834] = "",
		[835] = "",
		[842] = "",
		[848] = "",
		[849] = "",
		[2840] = "",
		[2843] = "",
		[3619] = "",
	},
	[842] = {
		[834] = "",
		[835] = "",
		[836] = "",
		[841] = "",
		[843] = "",
		[848] = "",
		[849] = "",
		[850] = "",
	},
	[843] = {
		[835] = "",
		[836] = "",
		[837] = "",
		[842] = "",
		[844] = "",
		[849] = "",
		[850] = "",
		[851] = "",
	},
	[844] = {
		[836] = "",
		[837] = "",
		[838] = "",
		[843] = "",
		[845] = "",
		[850] = "",
		[851] = "",
		[852] = "",
	},
	[845] = {
		[837] = "",
		[838] = "",
		[839] = "",
		[844] = "",
		[846] = "",
		[851] = "",
		[852] = "",
		[853] = "",
	},
	[846] = {
		[838] = "",
		[839] = "",
		[840] = "",
		[845] = "",
		[847] = "",
		[852] = "",
		[853] = "",
		[854] = "",
	},
	[847] = {
		[839] = "",
		[840] = "",
		[846] = "",
		[853] = "",
		[854] = "",
	},
	[848] = {
		[841] = "",
		[842] = "",
		[849] = "",
		[855] = "",
		[856] = "",
		[2840] = "",
		[2843] = "",
		[3619] = "",
	},
	[849] = {
		[841] = "",
		[842] = "",
		[843] = "",
		[848] = "",
		[850] = "",
		[855] = "",
		[856] = "",
		[857] = "",
	},
	[850] = {
		[842] = "",
		[843] = "",
		[844] = "",
		[849] = "",
		[851] = "",
		[856] = "",
		[857] = "",
		[858] = "",
	},
	[851] = {
		[843] = "",
		[844] = "",
		[845] = "",
		[850] = "",
		[852] = "",
		[857] = "",
		[858] = "",
		[859] = "",
	},
	[852] = {
		[844] = "",
		[845] = "",
		[846] = "",
		[851] = "",
		[853] = "",
		[858] = "",
		[859] = "",
		[860] = "",
	},
	[853] = {
		[845] = "",
		[846] = "",
		[847] = "",
		[852] = "",
		[854] = "",
		[859] = "",
		[860] = "",
		[861] = "",
	},
	[854] = {
		[846] = "",
		[847] = "",
		[853] = "",
		[860] = "",
		[861] = "",
	},
	[855] = {
		[848] = "",
		[849] = "",
		[856] = "",
		[862] = "",
		[863] = "",
		[3619] = "",
	},
	[856] = {
		[848] = "",
		[849] = "",
		[850] = "",
		[855] = "",
		[857] = "",
		[862] = "",
		[863] = "",
		[864] = "",
	},
	[857] = {
		[849] = "",
		[850] = "",
		[851] = "",
		[856] = "",
		[858] = "",
		[863] = "",
		[864] = "",
		[865] = "",
	},
	[858] = {
		[850] = "",
		[851] = "",
		[852] = "",
		[857] = "",
		[859] = "",
		[864] = "",
		[865] = "",
		[866] = "",
	},
	[859] = {
		[851] = "",
		[852] = "",
		[853] = "",
		[858] = "",
		[860] = "",
		[865] = "",
		[866] = "",
		[867] = "",
	},
	[860] = {
		[852] = "",
		[853] = "",
		[854] = "",
		[859] = "",
		[861] = "",
		[866] = "",
		[867] = "",
		[868] = "",
	},
	[861] = {
		[853] = "",
		[854] = "",
		[860] = "",
		[867] = "",
		[868] = "",
	},
	[862] = {
		[855] = "",
		[856] = "",
		[863] = "",
		[3619] = "",
	},
	[863] = {
		[855] = "",
		[856] = "",
		[857] = "",
		[862] = "",
		[864] = "",
	},
	[864] = {
		[856] = "",
		[857] = "",
		[858] = "",
		[863] = "",
		[865] = "",
	},
	[865] = {
		[857] = "",
		[858] = "",
		[859] = "",
		[864] = "",
		[866] = "",
		[3601] = "",
	},
	[866] = {
		[858] = "",
		[859] = "",
		[860] = "",
		[865] = "",
		[867] = "",
		[3601] = "",
		[3602] = "",
	},
	[867] = {
		[859] = "",
		[860] = "",
		[861] = "",
		[866] = "",
		[868] = "",
		[3601] = "",
		[3602] = "",
	},
	[868] = {
		[860] = "",
		[861] = "",
		[867] = "",
		[3601] = "",
		[3602] = "",
	},
	[869] = {
		[870] = "",
		[873] = "",
		[874] = "",
		[1234] = "",
		[1245] = "",
		[1256] = "",
		[2811] = "",
	},
	[870] = {
		[869] = "",
		[871] = "",
		[873] = "",
		[874] = "",
		[875] = "",
		[2810] = "",
		[2811] = "",
	},
	[871] = {
		[870] = "",
		[872] = "",
		[874] = "",
		[875] = "",
		[876] = "",
		[2810] = "",
		[2811] = "",
	},
	[872] = {
		[871] = "",
		[875] = "",
		[876] = "",
		[2238] = "",
		[2245] = "",
		[2252] = "",
		[2809] = "",
		[2810] = "",
	},
	[873] = {
		[869] = "",
		[870] = "",
		[874] = "",
		[877] = "",
		[878] = "",
		[1245] = "",
		[1256] = "",
		[1267] = "",
	},
	[874] = {
		[869] = "",
		[870] = "",
		[871] = "",
		[873] = "",
		[875] = "",
		[877] = "",
		[878] = "",
		[879] = "",
	},
	[875] = {
		[870] = "",
		[871] = "",
		[872] = "",
		[874] = "",
		[876] = "",
		[878] = "",
		[879] = "",
		[880] = "",
	},
	[876] = {
		[871] = "",
		[872] = "",
		[875] = "",
		[879] = "",
		[880] = "",
		[2245] = "",
		[2252] = "",
	},
	[877] = {
		[873] = "",
		[874] = "",
		[878] = "",
		[881] = "",
		[882] = "",
		[1256] = "",
		[1267] = "",
		[1278] = "",
	},
	[878] = {
		[873] = "",
		[874] = "",
		[875] = "",
		[877] = "",
		[879] = "",
		[881] = "",
		[882] = "",
		[883] = "",
	},
	[879] = {
		[874] = "",
		[875] = "",
		[876] = "",
		[878] = "",
		[880] = "",
		[882] = "",
		[883] = "",
		[884] = "",
	},
	[880] = {
		[875] = "",
		[876] = "",
		[879] = "",
		[883] = "",
		[884] = "",
	},
	[881] = {
		[877] = "",
		[878] = "",
		[882] = "",
		[885] = "",
		[886] = "",
		[1267] = "",
		[1278] = "",
		[1289] = "",
	},
	[882] = {
		[877] = "",
		[878] = "",
		[879] = "",
		[881] = "",
		[883] = "",
		[885] = "",
		[886] = "",
		[887] = "",
	},
	[883] = {
		[878] = "",
		[879] = "",
		[880] = "",
		[882] = "",
		[884] = "",
		[886] = "",
		[887] = "",
		[888] = "",
	},
	[884] = {
		[879] = "",
		[880] = "",
		[883] = "",
		[887] = "",
		[888] = "",
	},
	[885] = {
		[881] = "",
		[882] = "",
		[886] = "",
		[889] = "",
		[890] = "",
		[1278] = "",
		[1289] = "",
		[1300] = "",
	},
	[886] = {
		[881] = "",
		[882] = "",
		[883] = "",
		[885] = "",
		[887] = "",
		[889] = "",
		[890] = "",
		[891] = "",
	},
	[887] = {
		[882] = "",
		[883] = "",
		[884] = "",
		[886] = "",
		[888] = "",
		[890] = "",
		[891] = "",
		[892] = "",
	},
	[888] = {
		[883] = "",
		[884] = "",
		[887] = "",
		[891] = "",
		[892] = "",
	},
	[889] = {
		[885] = "",
		[886] = "",
		[890] = "",
		[893] = "",
		[894] = "",
		[1289] = "",
		[1300] = "",
		[1311] = "",
	},
	[890] = {
		[885] = "",
		[886] = "",
		[887] = "",
		[889] = "",
		[891] = "",
		[893] = "",
		[894] = "",
		[895] = "",
	},
	[891] = {
		[886] = "",
		[887] = "",
		[888] = "",
		[890] = "",
		[892] = "",
		[894] = "",
		[895] = "",
		[896] = "",
	},
	[892] = {
		[887] = "",
		[888] = "",
		[891] = "",
		[895] = "",
		[896] = "",
		[2273] = "",
		[2280] = "",
		[2287] = "",
	},
	[893] = {
		[889] = "",
		[890] = "",
		[894] = "",
		[897] = "",
		[898] = "",
		[1300] = "",
		[1311] = "",
		[1322] = "",
	},
	[894] = {
		[889] = "",
		[890] = "",
		[891] = "",
		[893] = "",
		[895] = "",
		[897] = "",
		[898] = "",
		[899] = "",
	},
	[895] = {
		[890] = "",
		[891] = "",
		[892] = "",
		[894] = "",
		[896] = "",
		[898] = "",
		[899] = "",
		[900] = "",
	},
	[896] = {
		[891] = "",
		[892] = "",
		[895] = "",
		[899] = "",
		[900] = "",
		[2280] = "",
		[2287] = "",
		[2294] = "",
	},
	[897] = {
		[893] = "",
		[894] = "",
		[898] = "",
		[901] = "",
		[902] = "",
		[1311] = "",
		[1322] = "",
		[2182] = "",
	},
	[898] = {
		[893] = "",
		[894] = "",
		[895] = "",
		[897] = "",
		[899] = "",
		[901] = "",
		[902] = "",
		[903] = "",
	},
	[899] = {
		[894] = "",
		[895] = "",
		[896] = "",
		[898] = "",
		[900] = "",
		[902] = "",
		[903] = "",
		[904] = "",
	},
	[900] = {
		[895] = "",
		[896] = "",
		[899] = "",
		[903] = "",
		[904] = "",
		[2287] = "",
		[2294] = "",
	},
	[901] = {
		[897] = "",
		[898] = "",
		[902] = "",
		[905] = "",
		[906] = "",
		[1322] = "",
		[2182] = "",
		[2186] = "",
	},
	[902] = {
		[897] = "",
		[898] = "",
		[899] = "",
		[901] = "",
		[903] = "",
		[905] = "",
		[906] = "",
		[907] = "",
	},
	[903] = {
		[898] = "",
		[899] = "",
		[900] = "",
		[902] = "",
		[904] = "",
		[906] = "",
		[907] = "",
		[908] = "",
	},
	[904] = {
		[899] = "",
		[900] = "",
		[903] = "",
		[907] = "",
		[908] = "",
	},
	[905] = {
		[901] = "",
		[902] = "",
		[906] = "",
		[909] = "",
		[910] = "",
		[2182] = "",
		[2186] = "",
		[2190] = "",
	},
	[906] = {
		[901] = "",
		[902] = "",
		[903] = "",
		[905] = "",
		[907] = "",
		[909] = "",
		[910] = "",
		[911] = "",
	},
	[907] = {
		[902] = "",
		[903] = "",
		[904] = "",
		[906] = "",
		[908] = "",
		[910] = "",
		[911] = "",
		[912] = "",
	},
	[908] = {
		[903] = "",
		[904] = "",
		[907] = "",
		[911] = "",
		[912] = "",
	},
	[909] = {
		[905] = "",
		[906] = "",
		[910] = "",
		[913] = "",
		[914] = "",
		[2186] = "",
		[2190] = "",
		[2194] = "",
	},
	[910] = {
		[905] = "",
		[906] = "",
		[907] = "",
		[909] = "",
		[911] = "",
		[913] = "",
		[914] = "",
		[915] = "",
	},
	[911] = {
		[906] = "",
		[907] = "",
		[908] = "",
		[910] = "",
		[912] = "",
		[914] = "",
		[915] = "",
		[916] = "",
	},
	[912] = {
		[907] = "",
		[908] = "",
		[911] = "",
		[915] = "",
		[916] = "",
	},
	[913] = {
		[909] = "",
		[910] = "",
		[914] = "",
		[917] = "",
		[918] = "",
		[2190] = "",
		[2194] = "",
		[2198] = "",
	},
	[914] = {
		[909] = "",
		[910] = "",
		[911] = "",
		[913] = "",
		[915] = "",
		[917] = "",
		[918] = "",
		[919] = "",
	},
	[915] = {
		[910] = "",
		[911] = "",
		[912] = "",
		[914] = "",
		[916] = "",
		[918] = "",
		[919] = "",
		[920] = "",
	},
	[916] = {
		[911] = "",
		[912] = "",
		[915] = "",
		[919] = "",
		[920] = "",
	},
	[917] = {
		[913] = "",
		[914] = "",
		[918] = "",
		[921] = "",
		[922] = "",
		[2194] = "",
		[2198] = "",
		[2202] = "",
	},
	[918] = {
		[913] = "",
		[914] = "",
		[915] = "",
		[917] = "",
		[919] = "",
		[921] = "",
		[922] = "",
		[923] = "",
	},
	[919] = {
		[914] = "",
		[915] = "",
		[916] = "",
		[918] = "",
		[920] = "",
		[922] = "",
		[923] = "",
		[924] = "",
	},
	[920] = {
		[915] = "",
		[916] = "",
		[919] = "",
		[923] = "",
		[924] = "",
	},
	[921] = {
		[917] = "",
		[918] = "",
		[922] = "",
		[2198] = "",
		[2202] = "",
		[2859] = "",
	},
	[922] = {
		[917] = "",
		[918] = "",
		[919] = "",
		[921] = "",
		[923] = "",
		[2859] = "",
	},
	[923] = {
		[918] = "",
		[919] = "",
		[920] = "",
		[922] = "",
		[924] = "",
	},
	[924] = {
		[919] = "",
		[920] = "",
		[923] = "",
	},
	[925] = {
		[936] = "",
		[937] = "",
		[3417] = "Jump",
		[3457] = "",
		[3458] = "",
	},
	[929] = {
		[930] = "",
		[939] = "",
		[940] = "",
		[941] = "",
		[3396] = "",
		[3398] = "",
	},
	[930] = {
		[929] = "",
		[931] = "",
		[940] = "",
		[941] = "",
		[942] = "",
		[3396] = "",
	},
	[931] = {
		[930] = "",
		[932] = "",
		[941] = "",
		[942] = "",
		[943] = "",
	},
	[932] = {
		[931] = "",
		[933] = "",
		[942] = "",
		[943] = "",
		[944] = "",
	},
	[933] = {
		[932] = "",
		[934] = "",
		[943] = "",
		[944] = "",
		[945] = "",
	},
	[934] = {
		[933] = "",
		[935] = "",
		[944] = "",
		[945] = "",
		[946] = "",
	},
	[935] = {
		[934] = "",
		[945] = "",
		[946] = "",
		[3395] = "",
	},
	[936] = {
		[925] = "",
		[937] = "",
		[947] = "",
		[948] = "",
		[3457] = "",
		[3458] = "",
	},
	[937] = {
		[925] = "",
		[936] = "",
		[938] = "",
		[947] = "",
		[948] = "",
		[949] = "",
	},
	[938] = {
		[937] = "",
		[939] = "",
		[948] = "",
		[949] = "",
		[950] = "",
		[3418] = "Jump",
	},
	[939] = {
		[929] = "",
		[938] = "",
		[940] = "",
		[949] = "",
		[950] = "",
		[951] = "",
		[3418] = "Jump",
	},
	[940] = {
		[929] = "",
		[930] = "",
		[939] = "",
		[941] = "",
		[950] = "",
		[951] = "",
		[952] = "",
	},
	[941] = {
		[929] = "",
		[930] = "",
		[931] = "",
		[940] = "",
		[942] = "",
		[951] = "",
		[952] = "",
		[953] = "",
	},
	[942] = {
		[930] = "",
		[931] = "",
		[932] = "",
		[941] = "",
		[943] = "",
		[952] = "",
		[953] = "",
		[954] = "",
	},
	[943] = {
		[931] = "",
		[932] = "",
		[933] = "",
		[942] = "",
		[944] = "",
		[953] = "",
		[954] = "",
		[955] = "",
	},
	[944] = {
		[932] = "",
		[933] = "",
		[934] = "",
		[943] = "",
		[945] = "",
		[954] = "",
		[955] = "",
		[956] = "",
	},
	[945] = {
		[933] = "",
		[934] = "",
		[935] = "",
		[944] = "",
		[946] = "",
		[955] = "",
		[956] = "",
		[957] = "",
	},
	[946] = {
		[934] = "",
		[935] = "",
		[945] = "",
		[956] = "",
		[957] = "",
	},
	[947] = {
		[936] = "",
		[937] = "",
		[948] = "",
		[958] = "",
		[959] = "",
		[3430] = "",
		[3457] = "",
		[3458] = "",
	},
	[948] = {
		[936] = "",
		[937] = "",
		[938] = "",
		[947] = "",
		[949] = "",
		[958] = "",
		[959] = "",
		[960] = "",
	},
	[949] = {
		[937] = "",
		[938] = "",
		[939] = "",
		[948] = "",
		[950] = "",
		[959] = "",
		[960] = "",
		[961] = "",
	},
	[950] = {
		[938] = "",
		[939] = "",
		[940] = "",
		[949] = "",
		[951] = "",
		[960] = "",
		[961] = "",
		[962] = "",
	},
	[951] = {
		[939] = "",
		[940] = "",
		[941] = "",
		[950] = "",
		[952] = "",
		[961] = "",
		[962] = "",
		[963] = "",
	},
	[952] = {
		[940] = "",
		[941] = "",
		[942] = "",
		[951] = "",
		[953] = "",
		[962] = "",
		[963] = "",
		[964] = "",
	},
	[953] = {
		[941] = "",
		[942] = "",
		[943] = "",
		[952] = "",
		[954] = "",
		[963] = "",
		[964] = "",
		[965] = "",
	},
	[954] = {
		[942] = "",
		[943] = "",
		[944] = "",
		[953] = "",
		[955] = "",
		[964] = "",
		[965] = "",
		[966] = "",
	},
	[955] = {
		[943] = "",
		[944] = "",
		[945] = "",
		[954] = "",
		[956] = "",
		[965] = "",
		[966] = "",
		[967] = "",
	},
	[956] = {
		[944] = "",
		[945] = "",
		[946] = "",
		[955] = "",
		[957] = "",
		[966] = "",
		[967] = "",
		[968] = "",
	},
	[957] = {
		[945] = "",
		[946] = "",
		[956] = "",
		[967] = "",
		[968] = "",
	},
	[958] = {
		[947] = "",
		[948] = "",
		[959] = "",
		[969] = "",
		[970] = "",
	},
	[959] = {
		[947] = "",
		[948] = "",
		[949] = "",
		[958] = "",
		[960] = "",
		[969] = "",
		[970] = "",
		[971] = "",
	},
	[960] = {
		[948] = "",
		[949] = "",
		[950] = "",
		[959] = "",
		[961] = "",
		[970] = "",
		[971] = "",
		[972] = "",
	},
	[961] = {
		[949] = "",
		[950] = "",
		[951] = "",
		[960] = "",
		[962] = "",
		[971] = "",
		[972] = "",
		[973] = "",
	},
	[962] = {
		[950] = "",
		[951] = "",
		[952] = "",
		[961] = "",
		[963] = "",
		[972] = "",
		[973] = "",
		[974] = "",
	},
	[963] = {
		[951] = "",
		[952] = "",
		[953] = "",
		[962] = "",
		[964] = "",
		[973] = "",
		[974] = "",
		[975] = "",
	},
	[964] = {
		[952] = "",
		[953] = "",
		[954] = "",
		[963] = "",
		[965] = "",
		[974] = "",
		[975] = "",
		[976] = "",
	},
	[965] = {
		[953] = "",
		[954] = "",
		[955] = "",
		[964] = "",
		[966] = "",
		[975] = "",
		[976] = "",
		[977] = "",
	},
	[966] = {
		[954] = "",
		[955] = "",
		[956] = "",
		[965] = "",
		[967] = "",
		[976] = "",
		[977] = "",
		[978] = "",
	},
	[967] = {
		[955] = "",
		[956] = "",
		[957] = "",
		[966] = "",
		[968] = "",
		[977] = "",
		[978] = "",
		[979] = "",
	},
	[968] = {
		[956] = "",
		[957] = "",
		[967] = "",
		[978] = "",
		[979] = "",
	},
	[969] = {
		[958] = "",
		[959] = "",
		[970] = "",
		[980] = "",
		[981] = "",
	},
	[970] = {
		[958] = "",
		[959] = "",
		[960] = "",
		[969] = "",
		[971] = "",
		[980] = "",
		[981] = "",
		[982] = "",
	},
	[971] = {
		[959] = "",
		[960] = "",
		[961] = "",
		[970] = "",
		[972] = "",
		[981] = "",
		[982] = "",
		[983] = "",
	},
	[972] = {
		[960] = "",
		[961] = "",
		[962] = "",
		[971] = "",
		[973] = "",
		[982] = "",
		[983] = "",
		[984] = "",
	},
	[973] = {
		[961] = "",
		[962] = "",
		[963] = "",
		[972] = "",
		[974] = "",
		[983] = "",
		[984] = "",
		[985] = "",
	},
	[974] = {
		[962] = "",
		[963] = "",
		[964] = "",
		[973] = "",
		[975] = "",
		[984] = "",
		[985] = "",
		[986] = "",
	},
	[975] = {
		[963] = "",
		[964] = "",
		[965] = "",
		[974] = "",
		[976] = "",
		[985] = "",
		[986] = "",
		[987] = "",
	},
	[976] = {
		[964] = "",
		[965] = "",
		[966] = "",
		[975] = "",
		[977] = "",
		[986] = "",
		[987] = "",
		[988] = "",
	},
	[977] = {
		[965] = "",
		[966] = "",
		[967] = "",
		[976] = "",
		[978] = "",
		[987] = "",
		[988] = "",
		[989] = "",
	},
	[978] = {
		[966] = "",
		[967] = "",
		[968] = "",
		[977] = "",
		[979] = "",
		[988] = "",
		[989] = "",
		[990] = "",
	},
	[979] = {
		[967] = "",
		[968] = "",
		[978] = "",
		[989] = "",
		[990] = "",
	},
	[980] = {
		[969] = "",
		[970] = "",
		[981] = "",
		[991] = "",
		[992] = "",
	},
	[981] = {
		[969] = "",
		[970] = "",
		[971] = "",
		[980] = "",
		[982] = "",
		[991] = "",
		[992] = "",
		[993] = "",
	},
	[982] = {
		[970] = "",
		[971] = "",
		[972] = "",
		[981] = "",
		[983] = "",
		[992] = "",
		[993] = "",
		[994] = "",
	},
	[983] = {
		[971] = "",
		[972] = "",
		[973] = "",
		[982] = "",
		[984] = "",
		[993] = "",
		[994] = "",
		[995] = "",
	},
	[984] = {
		[972] = "",
		[973] = "",
		[974] = "",
		[983] = "",
		[985] = "",
		[994] = "",
		[995] = "",
		[996] = "",
	},
	[985] = {
		[973] = "",
		[974] = "",
		[975] = "",
		[984] = "",
		[986] = "",
		[995] = "",
		[996] = "",
		[997] = "",
	},
	[986] = {
		[974] = "",
		[975] = "",
		[976] = "",
		[985] = "",
		[987] = "",
		[996] = "",
		[997] = "",
		[998] = "",
	},
	[987] = {
		[975] = "",
		[976] = "",
		[977] = "",
		[986] = "",
		[988] = "",
		[997] = "",
		[998] = "",
		[999] = "",
	},
	[988] = {
		[976] = "",
		[977] = "",
		[978] = "",
		[987] = "",
		[989] = "",
		[998] = "",
		[999] = "",
		[1000] = "",
	},
	[989] = {
		[977] = "",
		[978] = "",
		[979] = "",
		[988] = "",
		[990] = "",
		[999] = "",
		[1000] = "",
		[1001] = "",
	},
	[990] = {
		[978] = "",
		[979] = "",
		[989] = "",
		[1000] = "",
		[1001] = "",
		[3178] = "",
		[3179] = "",
	},
	[991] = {
		[980] = "",
		[981] = "",
		[992] = "",
		[1003] = "",
	},
	[992] = {
		[980] = "",
		[981] = "",
		[982] = "",
		[991] = "",
		[993] = "",
		[1003] = "",
		[1004] = "",
	},
	[993] = {
		[981] = "",
		[982] = "",
		[983] = "",
		[992] = "",
		[994] = "",
		[1003] = "",
		[1004] = "",
		[1005] = "",
	},
	[994] = {
		[982] = "",
		[983] = "",
		[984] = "",
		[993] = "",
		[995] = "",
		[1004] = "",
		[1005] = "",
		[1006] = "",
	},
	[995] = {
		[983] = "",
		[984] = "",
		[985] = "",
		[994] = "",
		[996] = "",
		[1005] = "",
		[1006] = "",
		[1007] = "",
	},
	[996] = {
		[984] = "",
		[985] = "",
		[986] = "",
		[995] = "",
		[997] = "",
		[1006] = "",
		[1007] = "",
		[1008] = "",
	},
	[997] = {
		[985] = "",
		[986] = "",
		[987] = "",
		[996] = "",
		[998] = "",
		[1007] = "",
		[1008] = "",
		[1009] = "",
	},
	[998] = {
		[986] = "",
		[987] = "",
		[988] = "",
		[997] = "",
		[999] = "",
		[1008] = "",
		[1009] = "",
		[1010] = "",
	},
	[999] = {
		[987] = "",
		[988] = "",
		[989] = "",
		[998] = "",
		[1000] = "",
		[1009] = "",
		[1010] = "",
		[1011] = "",
	},
	[1000] = {
		[988] = "",
		[989] = "",
		[990] = "",
		[999] = "",
		[1001] = "",
		[1010] = "",
		[1011] = "",
		[1012] = "",
	},
	[1001] = {
		[989] = "",
		[990] = "",
		[1000] = "",
		[1011] = "",
		[1012] = "",
		[3178] = "",
		[3179] = "",
	},
	[1003] = {
		[991] = "",
		[992] = "",
		[993] = "",
		[1004] = "",
		[1015] = "",
	},
	[1004] = {
		[992] = "",
		[993] = "",
		[994] = "",
		[1003] = "",
		[1005] = "",
		[1015] = "",
		[1016] = "",
	},
	[1005] = {
		[993] = "",
		[994] = "",
		[995] = "",
		[1004] = "",
		[1006] = "",
		[1015] = "",
		[1016] = "",
		[1017] = "",
	},
	[1006] = {
		[994] = "",
		[995] = "",
		[996] = "",
		[1005] = "",
		[1007] = "",
		[1016] = "",
		[1017] = "",
		[1018] = "",
	},
	[1007] = {
		[995] = "",
		[996] = "",
		[997] = "",
		[1006] = "",
		[1008] = "",
		[1017] = "",
		[1018] = "",
		[1019] = "",
	},
	[1008] = {
		[996] = "",
		[997] = "",
		[998] = "",
		[1007] = "",
		[1009] = "",
		[1018] = "",
		[1019] = "",
		[1020] = "",
	},
	[1009] = {
		[997] = "",
		[998] = "",
		[999] = "",
		[1008] = "",
		[1010] = "",
		[1019] = "",
		[1020] = "",
		[1021] = "",
	},
	[1010] = {
		[998] = "",
		[999] = "",
		[1000] = "",
		[1009] = "",
		[1011] = "",
		[1020] = "",
		[1021] = "",
		[1022] = "",
	},
	[1011] = {
		[999] = "",
		[1000] = "",
		[1001] = "",
		[1010] = "",
		[1012] = "",
		[1021] = "",
		[1022] = "",
		[1023] = "",
	},
	[1012] = {
		[1000] = "",
		[1001] = "",
		[1011] = "",
		[1022] = "",
		[1023] = "",
		[3178] = "",
		[3179] = "",
	},
	[1015] = {
		[1003] = "",
		[1004] = "",
		[1005] = "",
		[1016] = "",
		[3419] = "Jump",
	},
	[1016] = {
		[1004] = "",
		[1005] = "",
		[1006] = "",
		[1015] = "",
		[1017] = "",
		[3424] = "",
	},
	[1017] = {
		[1005] = "",
		[1006] = "",
		[1007] = "",
		[1016] = "",
		[1018] = "",
		[3423] = "",
		[3424] = "",
	},
	[1018] = {
		[1006] = "",
		[1007] = "",
		[1008] = "",
		[1017] = "",
		[1019] = "",
		[3422] = "",
		[3424] = "",
	},
	[1019] = {
		[1007] = "",
		[1008] = "",
		[1009] = "",
		[1018] = "",
		[1020] = "",
		[3429] = "",
	},
	[1020] = {
		[1008] = "",
		[1009] = "",
		[1010] = "",
		[1019] = "",
		[1021] = "",
		[3426] = "",
		[3429] = "",
	},
	[1021] = {
		[1009] = "",
		[1010] = "",
		[1011] = "",
		[1020] = "",
		[1022] = "",
	},
	[1022] = {
		[1010] = "",
		[1011] = "",
		[1012] = "",
		[1021] = "",
		[1023] = "",
	},
	[1023] = {
		[1011] = "",
		[1012] = "",
		[1022] = "",
	},
	[1027] = {
		[1028] = "",
		[1032] = "",
		[1033] = "",
		[1034] = "",
	},
	[1028] = {
		[1027] = "",
		[1029] = "",
		[1033] = "",
		[1034] = "",
		[1035] = "",
	},
	[1029] = {
		[1028] = "",
		[1034] = "",
		[1035] = "",
	},
	[1030] = {
		[1031] = "",
		[1036] = "",
		[1037] = "",
	},
	[1031] = {
		[1030] = "",
		[1032] = "",
		[1036] = "",
		[1037] = "",
		[1038] = "",
	},
	[1032] = {
		[1027] = "",
		[1031] = "",
		[1033] = "",
		[1037] = "",
		[1038] = "",
		[1039] = "",
	},
	[1033] = {
		[1027] = "",
		[1028] = "",
		[1032] = "",
		[1034] = "",
		[1038] = "",
		[1039] = "",
		[1040] = "",
	},
	[1034] = {
		[1027] = "",
		[1028] = "",
		[1029] = "",
		[1033] = "",
		[1035] = "",
		[1039] = "",
		[1040] = "",
		[1041] = "",
	},
	[1035] = {
		[1028] = "",
		[1029] = "",
		[1034] = "",
		[1040] = "",
		[1041] = "",
	},
	[1036] = {
		[1030] = "",
		[1031] = "",
		[1037] = "",
		[3396] = "",
	},
	[1037] = {
		[1030] = "",
		[1031] = "",
		[1032] = "",
		[1036] = "",
		[1038] = "",
	},
	[1038] = {
		[1031] = "",
		[1032] = "",
		[1033] = "",
		[1037] = "",
		[1039] = "",
	},
	[1039] = {
		[1032] = "",
		[1033] = "",
		[1034] = "",
		[1038] = "",
		[1040] = "",
	},
	[1040] = {
		[1033] = "",
		[1034] = "",
		[1035] = "",
		[1039] = "",
		[1041] = "",
	},
	[1041] = {
		[1034] = "",
		[1035] = "",
		[1040] = "",
	},
	[1048] = {
		[1049] = "",
		[1059] = "",
		[1060] = "",
	},
	[1049] = {
		[1048] = "",
		[1050] = "",
		[1059] = "",
		[1060] = "",
		[1061] = "",
	},
	[1050] = {
		[1049] = "",
		[1051] = "",
		[1060] = "",
		[1061] = "",
		[1062] = "",
	},
	[1051] = {
		[1050] = "",
		[1052] = "",
		[1061] = "",
		[1062] = "",
		[1063] = "",
	},
	[1052] = {
		[1051] = "",
		[1053] = "",
		[1062] = "",
		[1063] = "",
		[1064] = "",
	},
	[1053] = {
		[1052] = "",
		[1054] = "",
		[1063] = "",
		[1064] = "",
		[1065] = "",
	},
	[1054] = {
		[1053] = "",
		[1055] = "",
		[1064] = "",
		[1065] = "",
		[1066] = "",
	},
	[1055] = {
		[1054] = "",
		[1056] = "",
		[1065] = "",
		[1066] = "",
		[1067] = "",
	},
	[1056] = {
		[1055] = "",
		[1057] = "",
		[1066] = "",
		[1067] = "",
		[1068] = "",
	},
	[1057] = {
		[1056] = "",
		[1058] = "",
		[1067] = "",
		[1068] = "",
		[1069] = "",
	},
	[1058] = {
		[1057] = "",
		[1068] = "",
		[1069] = "",
	},
	[1059] = {
		[1048] = "",
		[1049] = "",
		[1060] = "",
		[1070] = "",
		[1071] = "",
	},
	[1060] = {
		[1048] = "",
		[1049] = "",
		[1050] = "",
		[1059] = "",
		[1061] = "",
		[1070] = "",
		[1071] = "",
		[1072] = "",
	},
	[1061] = {
		[1049] = "",
		[1050] = "",
		[1051] = "",
		[1060] = "",
		[1062] = "",
		[1071] = "",
		[1072] = "",
		[1073] = "",
	},
	[1062] = {
		[1050] = "",
		[1051] = "",
		[1052] = "",
		[1061] = "",
		[1063] = "",
		[1072] = "",
		[1073] = "",
		[1074] = "",
	},
	[1063] = {
		[1051] = "",
		[1052] = "",
		[1053] = "",
		[1062] = "",
		[1064] = "",
		[1073] = "",
		[1074] = "",
		[1075] = "",
	},
	[1064] = {
		[1052] = "",
		[1053] = "",
		[1054] = "",
		[1063] = "",
		[1065] = "",
		[1074] = "",
		[1075] = "",
		[1076] = "",
	},
	[1065] = {
		[1053] = "",
		[1054] = "",
		[1055] = "",
		[1064] = "",
		[1066] = "",
		[1075] = "",
		[1076] = "",
		[1077] = "",
	},
	[1066] = {
		[1054] = "",
		[1055] = "",
		[1056] = "",
		[1065] = "",
		[1067] = "",
		[1076] = "",
		[1077] = "",
		[1078] = "",
	},
	[1067] = {
		[1055] = "",
		[1056] = "",
		[1057] = "",
		[1066] = "",
		[1068] = "",
		[1077] = "",
		[1078] = "",
		[1079] = "",
	},
	[1068] = {
		[1056] = "",
		[1057] = "",
		[1058] = "",
		[1067] = "",
		[1069] = "",
		[1078] = "",
		[1079] = "",
		[1080] = "",
	},
	[1069] = {
		[1057] = "",
		[1058] = "",
		[1068] = "",
		[1079] = "",
		[1080] = "",
	},
	[1070] = {
		[1059] = "",
		[1060] = "",
		[1071] = "",
		[1081] = "",
		[1082] = "",
	},
	[1071] = {
		[1059] = "",
		[1060] = "",
		[1061] = "",
		[1070] = "",
		[1072] = "",
		[1081] = "",
		[1082] = "",
		[1083] = "",
	},
	[1072] = {
		[1060] = "",
		[1061] = "",
		[1062] = "",
		[1071] = "",
		[1073] = "",
		[1082] = "",
		[1083] = "",
		[1084] = "",
	},
	[1073] = {
		[1061] = "",
		[1062] = "",
		[1063] = "",
		[1072] = "",
		[1074] = "",
		[1083] = "",
		[1084] = "",
		[1085] = "",
	},
	[1074] = {
		[1062] = "",
		[1063] = "",
		[1064] = "",
		[1073] = "",
		[1075] = "",
		[1084] = "",
		[1085] = "",
		[1086] = "",
	},
	[1075] = {
		[1063] = "",
		[1064] = "",
		[1065] = "",
		[1074] = "",
		[1076] = "",
		[1085] = "",
		[1086] = "",
		[1087] = "",
	},
	[1076] = {
		[1064] = "",
		[1065] = "",
		[1066] = "",
		[1075] = "",
		[1077] = "",
		[1086] = "",
		[1087] = "",
		[1088] = "",
	},
	[1077] = {
		[1065] = "",
		[1066] = "",
		[1067] = "",
		[1076] = "",
		[1078] = "",
		[1087] = "",
		[1088] = "",
		[1089] = "",
	},
	[1078] = {
		[1066] = "",
		[1067] = "",
		[1068] = "",
		[1077] = "",
		[1079] = "",
		[1088] = "",
		[1089] = "",
		[1090] = "",
	},
	[1079] = {
		[1067] = "",
		[1068] = "",
		[1069] = "",
		[1078] = "",
		[1080] = "",
		[1089] = "",
		[1090] = "",
		[1091] = "",
	},
	[1080] = {
		[1068] = "",
		[1069] = "",
		[1079] = "",
		[1090] = "",
		[1091] = "",
	},
	[1081] = {
		[1070] = "",
		[1071] = "",
		[1082] = "",
		[1092] = "",
		[1093] = "",
	},
	[1082] = {
		[1070] = "",
		[1071] = "",
		[1072] = "",
		[1081] = "",
		[1083] = "",
		[1092] = "",
		[1093] = "",
		[1094] = "",
	},
	[1083] = {
		[1071] = "",
		[1072] = "",
		[1073] = "",
		[1082] = "",
		[1084] = "",
		[1093] = "",
		[1094] = "",
		[1095] = "",
	},
	[1084] = {
		[1072] = "",
		[1073] = "",
		[1074] = "",
		[1083] = "",
		[1085] = "",
		[1094] = "",
		[1095] = "",
		[1096] = "",
	},
	[1085] = {
		[1073] = "",
		[1074] = "",
		[1075] = "",
		[1084] = "",
		[1086] = "",
		[1095] = "",
		[1096] = "",
		[1097] = "",
	},
	[1086] = {
		[1074] = "",
		[1075] = "",
		[1076] = "",
		[1085] = "",
		[1087] = "",
		[1096] = "",
		[1097] = "",
		[1098] = "",
	},
	[1087] = {
		[1075] = "",
		[1076] = "",
		[1077] = "",
		[1086] = "",
		[1088] = "",
		[1097] = "",
		[1098] = "",
		[1099] = "",
	},
	[1088] = {
		[1076] = "",
		[1077] = "",
		[1078] = "",
		[1087] = "",
		[1089] = "",
		[1098] = "",
		[1099] = "",
		[1100] = "",
	},
	[1089] = {
		[1077] = "",
		[1078] = "",
		[1079] = "",
		[1088] = "",
		[1090] = "",
		[1099] = "",
		[1100] = "",
		[1101] = "",
	},
	[1090] = {
		[1078] = "",
		[1079] = "",
		[1080] = "",
		[1089] = "",
		[1091] = "",
		[1100] = "",
		[1101] = "",
		[1102] = "",
	},
	[1091] = {
		[1079] = "",
		[1080] = "",
		[1090] = "",
		[1101] = "",
		[1102] = "",
	},
	[1092] = {
		[1081] = "",
		[1082] = "",
		[1093] = "",
	},
	[1093] = {
		[1081] = "",
		[1082] = "",
		[1083] = "",
		[1092] = "",
		[1094] = "",
	},
	[1094] = {
		[1082] = "",
		[1083] = "",
		[1084] = "",
		[1093] = "",
		[1095] = "",
	},
	[1095] = {
		[1083] = "",
		[1084] = "",
		[1085] = "",
		[1094] = "",
		[1096] = "",
	},
	[1096] = {
		[1084] = "",
		[1085] = "",
		[1086] = "",
		[1095] = "",
		[1097] = "",
	},
	[1097] = {
		[1085] = "",
		[1086] = "",
		[1087] = "",
		[1096] = "",
		[1098] = "",
	},
	[1098] = {
		[1086] = "",
		[1087] = "",
		[1088] = "",
		[1097] = "",
		[1099] = "",
		[1110] = "",
	},
	[1099] = {
		[1087] = "",
		[1088] = "",
		[1089] = "",
		[1098] = "",
		[1100] = "",
		[1110] = "",
		[1111] = "",
	},
	[1100] = {
		[1088] = "",
		[1089] = "",
		[1090] = "",
		[1099] = "",
		[1101] = "",
		[1110] = "",
		[1111] = "",
		[1112] = "",
	},
	[1101] = {
		[1089] = "",
		[1090] = "",
		[1091] = "",
		[1100] = "",
		[1102] = "",
		[1111] = "",
		[1112] = "",
		[1113] = "",
	},
	[1102] = {
		[1090] = "",
		[1091] = "",
		[1101] = "",
		[1112] = "",
		[1113] = "",
		[3433] = "",
	},
	[1110] = {
		[1098] = "",
		[1099] = "",
		[1100] = "",
		[1111] = "",
		[1121] = "",
		[1122] = "",
		[3464] = "Jump",
	},
	[1111] = {
		[1099] = "",
		[1100] = "",
		[1101] = "",
		[1110] = "",
		[1112] = "",
		[1121] = "",
		[1122] = "",
		[1123] = "",
	},
	[1112] = {
		[1100] = "",
		[1101] = "",
		[1102] = "",
		[1111] = "",
		[1113] = "",
		[1122] = "",
		[1123] = "",
		[1124] = "",
	},
	[1113] = {
		[1101] = "",
		[1102] = "",
		[1112] = "",
		[1123] = "",
		[1124] = "",
		[3431] = "",
		[3433] = "",
	},
	[1121] = {
		[1110] = "",
		[1111] = "",
		[1122] = "",
		[1132] = "",
		[1133] = "",
		[3464] = "Jump",
	},
	[1122] = {
		[1110] = "",
		[1111] = "",
		[1112] = "",
		[1121] = "",
		[1123] = "",
		[1132] = "",
		[1133] = "",
		[1134] = "",
	},
	[1123] = {
		[1111] = "",
		[1112] = "",
		[1113] = "",
		[1122] = "",
		[1124] = "",
		[1133] = "",
		[1134] = "",
		[1135] = "",
	},
	[1124] = {
		[1112] = "",
		[1113] = "",
		[1123] = "",
		[1134] = "",
		[1135] = "",
		[3431] = "",
		[3433] = "",
	},
	[1132] = {
		[1121] = "",
		[1122] = "",
		[1133] = "",
		[1143] = "",
		[1144] = "",
		[3464] = "Jump",
	},
	[1133] = {
		[1121] = "",
		[1122] = "",
		[1123] = "",
		[1132] = "",
		[1134] = "",
		[1143] = "",
		[1144] = "",
		[1145] = "",
	},
	[1134] = {
		[1122] = "",
		[1123] = "",
		[1124] = "",
		[1133] = "",
		[1135] = "",
		[1144] = "",
		[1145] = "",
		[1146] = "",
	},
	[1135] = {
		[1123] = "",
		[1124] = "",
		[1134] = "",
		[1145] = "",
		[1146] = "",
		[3431] = "",
		[3433] = "",
	},
	[1143] = {
		[1132] = "",
		[1133] = "",
		[1144] = "",
		[1153] = "",
		[1154] = "",
		[1155] = "",
		[3464] = "Jump",
	},
	[1144] = {
		[1132] = "",
		[1133] = "",
		[1134] = "",
		[1143] = "",
		[1145] = "",
		[1154] = "",
		[1155] = "",
		[1156] = "",
	},
	[1145] = {
		[1133] = "",
		[1134] = "",
		[1135] = "",
		[1144] = "",
		[1146] = "",
		[1155] = "",
		[1156] = "",
		[1157] = "",
	},
	[1146] = {
		[1134] = "",
		[1135] = "",
		[1145] = "",
		[1156] = "",
		[1157] = "",
		[3431] = "",
	},
	[1147] = {
		[1148] = "",
		[1158] = "",
		[1159] = "",
	},
	[1148] = {
		[1147] = "",
		[1149] = "",
		[1158] = "",
		[1159] = "",
		[1160] = "",
	},
	[1149] = {
		[1148] = "",
		[1150] = "",
		[1159] = "",
		[1160] = "",
		[1161] = "",
	},
	[1150] = {
		[1149] = "",
		[1151] = "",
		[1160] = "",
		[1161] = "",
		[1162] = "",
	},
	[1151] = {
		[1150] = "",
		[1152] = "",
		[1161] = "",
		[1162] = "",
		[1163] = "",
	},
	[1152] = {
		[1151] = "",
		[1153] = "",
		[1162] = "",
		[1163] = "",
		[1164] = "",
	},
	[1153] = {
		[1143] = "",
		[1152] = "",
		[1154] = "",
		[1163] = "",
		[1164] = "",
		[1165] = "",
	},
	[1154] = {
		[1143] = "",
		[1144] = "",
		[1153] = "",
		[1155] = "",
		[1164] = "",
		[1165] = "",
		[1166] = "",
	},
	[1155] = {
		[1143] = "",
		[1144] = "",
		[1145] = "",
		[1154] = "",
		[1156] = "",
		[1165] = "",
		[1166] = "",
		[1167] = "",
	},
	[1156] = {
		[1144] = "",
		[1145] = "",
		[1146] = "",
		[1155] = "",
		[1157] = "",
		[1166] = "",
		[1167] = "",
		[1168] = "",
	},
	[1157] = {
		[1145] = "",
		[1146] = "",
		[1156] = "",
		[1167] = "",
		[1168] = "",
		[3431] = "",
	},
	[1158] = {
		[1147] = "",
		[1148] = "",
		[1159] = "",
		[1169] = "",
		[1170] = "",
	},
	[1159] = {
		[1147] = "",
		[1148] = "",
		[1149] = "",
		[1158] = "",
		[1160] = "",
		[1169] = "",
		[1170] = "",
		[1171] = "",
	},
	[1160] = {
		[1148] = "",
		[1149] = "",
		[1150] = "",
		[1159] = "",
		[1161] = "",
		[1170] = "",
		[1171] = "",
		[1172] = "",
	},
	[1161] = {
		[1149] = "",
		[1150] = "",
		[1151] = "",
		[1160] = "",
		[1162] = "",
		[1171] = "",
		[1172] = "",
		[1173] = "",
	},
	[1162] = {
		[1150] = "",
		[1151] = "",
		[1152] = "",
		[1161] = "",
		[1163] = "",
		[1172] = "",
		[1173] = "",
		[1174] = "",
	},
	[1163] = {
		[1151] = "",
		[1152] = "",
		[1153] = "",
		[1162] = "",
		[1164] = "",
		[1173] = "",
		[1174] = "",
		[1175] = "",
	},
	[1164] = {
		[1152] = "",
		[1153] = "",
		[1154] = "",
		[1163] = "",
		[1165] = "",
		[1174] = "",
		[1175] = "",
		[1176] = "",
	},
	[1165] = {
		[1153] = "",
		[1154] = "",
		[1155] = "",
		[1164] = "",
		[1166] = "",
		[1175] = "",
		[1176] = "",
		[1177] = "",
	},
	[1166] = {
		[1154] = "",
		[1155] = "",
		[1156] = "",
		[1165] = "",
		[1167] = "",
		[1176] = "",
		[1177] = "",
		[1178] = "",
	},
	[1167] = {
		[1155] = "",
		[1156] = "",
		[1157] = "",
		[1166] = "",
		[1168] = "",
		[1177] = "",
		[1178] = "",
		[1179] = "",
	},
	[1168] = {
		[1156] = "",
		[1157] = "",
		[1167] = "",
		[1178] = "",
		[1179] = "",
	},
	[1169] = {
		[1158] = "",
		[1159] = "",
		[1170] = "",
		[1180] = "",
		[1181] = "",
	},
	[1170] = {
		[1158] = "",
		[1159] = "",
		[1160] = "",
		[1169] = "",
		[1171] = "",
		[1180] = "",
		[1181] = "",
		[1182] = "",
	},
	[1171] = {
		[1159] = "",
		[1160] = "",
		[1161] = "",
		[1170] = "",
		[1172] = "",
		[1181] = "",
		[1182] = "",
		[1183] = "",
	},
	[1172] = {
		[1160] = "",
		[1161] = "",
		[1162] = "",
		[1171] = "",
		[1173] = "",
		[1182] = "",
		[1183] = "",
		[1184] = "",
	},
	[1173] = {
		[1161] = "",
		[1162] = "",
		[1163] = "",
		[1172] = "",
		[1174] = "",
		[1183] = "",
		[1184] = "",
		[1185] = "",
	},
	[1174] = {
		[1162] = "",
		[1163] = "",
		[1164] = "",
		[1173] = "",
		[1175] = "",
		[1184] = "",
		[1185] = "",
		[1186] = "",
	},
	[1175] = {
		[1163] = "",
		[1164] = "",
		[1165] = "",
		[1174] = "",
		[1176] = "",
		[1185] = "",
		[1186] = "",
		[1187] = "",
	},
	[1176] = {
		[1164] = "",
		[1165] = "",
		[1166] = "",
		[1175] = "",
		[1177] = "",
		[1186] = "",
		[1187] = "",
		[1188] = "",
	},
	[1177] = {
		[1165] = "",
		[1166] = "",
		[1167] = "",
		[1176] = "",
		[1178] = "",
		[1187] = "",
		[1188] = "",
		[1189] = "",
	},
	[1178] = {
		[1166] = "",
		[1167] = "",
		[1168] = "",
		[1177] = "",
		[1179] = "",
		[1188] = "",
		[1189] = "",
		[1190] = "",
	},
	[1179] = {
		[1167] = "",
		[1168] = "",
		[1178] = "",
		[1189] = "",
		[1190] = "",
	},
	[1180] = {
		[1169] = "",
		[1170] = "",
		[1181] = "",
		[1191] = "",
		[1192] = "",
	},
	[1181] = {
		[1169] = "",
		[1170] = "",
		[1171] = "",
		[1180] = "",
		[1182] = "",
		[1191] = "",
		[1192] = "",
		[1193] = "",
	},
	[1182] = {
		[1170] = "",
		[1171] = "",
		[1172] = "",
		[1181] = "",
		[1183] = "",
		[1192] = "",
		[1193] = "",
		[1194] = "",
	},
	[1183] = {
		[1171] = "",
		[1172] = "",
		[1173] = "",
		[1182] = "",
		[1184] = "",
		[1193] = "",
		[1194] = "",
		[1195] = "",
	},
	[1184] = {
		[1172] = "",
		[1173] = "",
		[1174] = "",
		[1183] = "",
		[1185] = "",
		[1194] = "",
		[1195] = "",
		[1196] = "",
	},
	[1185] = {
		[1173] = "",
		[1174] = "",
		[1175] = "",
		[1184] = "",
		[1186] = "",
		[1195] = "",
		[1196] = "",
		[1197] = "",
	},
	[1186] = {
		[1174] = "",
		[1175] = "",
		[1176] = "",
		[1185] = "",
		[1187] = "",
		[1196] = "",
		[1197] = "",
		[1198] = "",
	},
	[1187] = {
		[1175] = "",
		[1176] = "",
		[1177] = "",
		[1186] = "",
		[1188] = "",
		[1197] = "",
		[1198] = "",
		[1199] = "",
	},
	[1188] = {
		[1176] = "",
		[1177] = "",
		[1178] = "",
		[1187] = "",
		[1189] = "",
		[1198] = "",
		[1199] = "",
		[1200] = "",
	},
	[1189] = {
		[1177] = "",
		[1178] = "",
		[1179] = "",
		[1188] = "",
		[1190] = "",
		[1199] = "",
		[1200] = "",
		[1201] = "",
	},
	[1190] = {
		[1178] = "",
		[1179] = "",
		[1189] = "",
		[1200] = "",
		[1201] = "",
	},
	[1191] = {
		[1180] = "",
		[1181] = "",
		[1192] = "",
	},
	[1192] = {
		[1180] = "",
		[1181] = "",
		[1182] = "",
		[1191] = "",
		[1193] = "",
	},
	[1193] = {
		[1181] = "",
		[1182] = "",
		[1183] = "",
		[1192] = "",
		[1194] = "",
	},
	[1194] = {
		[1182] = "",
		[1183] = "",
		[1184] = "",
		[1193] = "",
		[1195] = "",
	},
	[1195] = {
		[1183] = "",
		[1184] = "",
		[1185] = "",
		[1194] = "",
		[1196] = "",
	},
	[1196] = {
		[1184] = "",
		[1185] = "",
		[1186] = "",
		[1195] = "",
		[1197] = "",
	},
	[1197] = {
		[1185] = "",
		[1186] = "",
		[1187] = "",
		[1196] = "",
		[1198] = "",
	},
	[1198] = {
		[1186] = "",
		[1187] = "",
		[1188] = "",
		[1197] = "",
		[1199] = "",
	},
	[1199] = {
		[1187] = "",
		[1188] = "",
		[1189] = "",
		[1198] = "",
		[1200] = "",
	},
	[1200] = {
		[1188] = "",
		[1189] = "",
		[1190] = "",
		[1199] = "",
		[1201] = "",
	},
	[1201] = {
		[1189] = "",
		[1190] = "",
		[1200] = "",
		[3435] = "",
	},
	[1202] = {
		[1203] = "",
		[1213] = "",
		[1214] = "",
	},
	[1203] = {
		[1202] = "",
		[1204] = "",
		[1213] = "",
		[1214] = "",
		[1215] = "",
	},
	[1204] = {
		[1203] = "",
		[1205] = "",
		[1214] = "",
		[1215] = "",
		[1216] = "",
	},
	[1205] = {
		[1204] = "",
		[1206] = "",
		[1215] = "",
		[1216] = "",
		[1217] = "",
	},
	[1206] = {
		[1205] = "",
		[1207] = "",
		[1216] = "",
		[1217] = "",
		[1218] = "",
	},
	[1207] = {
		[1206] = "",
		[1208] = "",
		[1217] = "",
		[1218] = "",
		[1219] = "",
	},
	[1208] = {
		[1207] = "",
		[1209] = "",
		[1218] = "",
		[1219] = "",
		[1220] = "",
		[2716] = "",
		[2717] = "",
	},
	[1209] = {
		[1208] = "",
		[1210] = "",
		[1219] = "",
		[1220] = "",
		[1221] = "",
		[2716] = "",
		[2717] = "",
		[2718] = "",
	},
	[1210] = {
		[1209] = "",
		[1211] = "",
		[1220] = "",
		[1221] = "",
		[1222] = "",
		[2717] = "",
		[2718] = "",
	},
	[1211] = {
		[1210] = "",
		[1221] = "",
		[1222] = "",
		[1223] = "",
	},
	[1213] = {
		[1202] = "",
		[1203] = "",
		[1214] = "",
		[1224] = "",
		[1225] = "",
	},
	[1214] = {
		[1202] = "",
		[1203] = "",
		[1204] = "",
		[1213] = "",
		[1215] = "",
		[1224] = "",
		[1225] = "",
		[1226] = "",
	},
	[1215] = {
		[1203] = "",
		[1204] = "",
		[1205] = "",
		[1214] = "",
		[1216] = "",
		[1225] = "",
		[1226] = "",
		[1227] = "",
	},
	[1216] = {
		[1204] = "",
		[1205] = "",
		[1206] = "",
		[1215] = "",
		[1217] = "",
		[1226] = "",
		[1227] = "",
		[1228] = "",
	},
	[1217] = {
		[1205] = "",
		[1206] = "",
		[1207] = "",
		[1216] = "",
		[1218] = "",
		[1227] = "",
		[1228] = "",
	},
	[1218] = {
		[1206] = "",
		[1207] = "",
		[1208] = "",
		[1217] = "",
		[1219] = "",
		[1228] = "",
	},
	[1219] = {
		[1207] = "",
		[1208] = "",
		[1209] = "",
		[1218] = "",
		[1220] = "",
		[1231] = "",
	},
	[1220] = {
		[1208] = "",
		[1209] = "",
		[1210] = "",
		[1219] = "",
		[1221] = "",
		[1231] = "",
		[1232] = "",
	},
	[1221] = {
		[1209] = "",
		[1210] = "",
		[1211] = "",
		[1220] = "",
		[1222] = "",
		[1231] = "",
		[1232] = "",
		[1233] = "",
	},
	[1222] = {
		[1210] = "",
		[1211] = "",
		[1221] = "",
		[1223] = "",
		[1232] = "",
		[1233] = "",
		[1234] = "",
	},
	[1223] = {
		[1211] = "",
		[1222] = "",
		[1233] = "",
		[1234] = "",
	},
	[1224] = {
		[1213] = "",
		[1214] = "",
		[1225] = "",
		[1235] = "",
		[1236] = "",
	},
	[1225] = {
		[1213] = "",
		[1214] = "",
		[1215] = "",
		[1224] = "",
		[1226] = "",
		[1235] = "",
		[1236] = "",
		[1237] = "",
	},
	[1226] = {
		[1214] = "",
		[1215] = "",
		[1216] = "",
		[1225] = "",
		[1227] = "",
		[1236] = "",
		[1237] = "",
		[1238] = "",
	},
	[1227] = {
		[1215] = "",
		[1216] = "",
		[1217] = "",
		[1226] = "",
		[1228] = "",
		[1237] = "",
		[1238] = "",
		[1239] = "",
	},
	[1228] = {
		[1216] = "",
		[1217] = "",
		[1218] = "",
		[1227] = "",
		[1238] = "",
		[1239] = "",
		[1240] = "",
	},
	[1231] = {
		[1219] = "",
		[1220] = "",
		[1221] = "",
		[1232] = "",
		[1241] = "",
		[1242] = "",
		[1243] = "",
	},
	[1232] = {
		[1220] = "",
		[1221] = "",
		[1222] = "",
		[1231] = "",
		[1233] = "",
		[1242] = "",
		[1243] = "",
		[1244] = "",
	},
	[1233] = {
		[1221] = "",
		[1222] = "",
		[1223] = "",
		[1232] = "",
		[1234] = "",
		[1243] = "",
		[1244] = "",
		[1245] = "",
	},
	[1234] = {
		[869] = "",
		[1222] = "",
		[1223] = "",
		[1233] = "",
		[1244] = "",
		[1245] = "",
	},
	[1235] = {
		[1224] = "",
		[1225] = "",
		[1236] = "",
		[1246] = "",
		[1247] = "",
	},
	[1236] = {
		[1224] = "",
		[1225] = "",
		[1226] = "",
		[1235] = "",
		[1237] = "",
		[1246] = "",
		[1247] = "",
		[1248] = "",
	},
	[1237] = {
		[1225] = "",
		[1226] = "",
		[1227] = "",
		[1236] = "",
		[1238] = "",
		[1247] = "",
		[1248] = "",
		[1249] = "",
	},
	[1238] = {
		[1226] = "",
		[1227] = "",
		[1228] = "",
		[1237] = "",
		[1239] = "",
		[1248] = "",
		[1249] = "",
		[1250] = "",
	},
	[1239] = {
		[1227] = "",
		[1228] = "",
		[1238] = "",
		[1240] = "",
		[1249] = "",
		[1250] = "",
		[1251] = "",
	},
	[1240] = {
		[1228] = "",
		[1239] = "",
		[1241] = "",
		[1250] = "",
		[1251] = "",
		[1252] = "",
	},
	[1241] = {
		[1231] = "",
		[1240] = "",
		[1242] = "",
		[1251] = "",
		[1252] = "",
		[1253] = "",
	},
	[1242] = {
		[1231] = "",
		[1232] = "",
		[1241] = "",
		[1243] = "",
		[1252] = "",
		[1253] = "",
		[1254] = "",
	},
	[1243] = {
		[1231] = "",
		[1232] = "",
		[1233] = "",
		[1242] = "",
		[1244] = "",
		[1253] = "",
		[1254] = "",
		[1255] = "",
	},
	[1244] = {
		[1232] = "",
		[1233] = "",
		[1234] = "",
		[1243] = "",
		[1245] = "",
		[1254] = "",
		[1255] = "",
		[1256] = "",
	},
	[1245] = {
		[869] = "",
		[873] = "",
		[1233] = "",
		[1234] = "",
		[1244] = "",
		[1255] = "",
		[1256] = "",
	},
	[1246] = {
		[1235] = "",
		[1236] = "",
		[1247] = "",
		[1257] = "",
		[1258] = "",
	},
	[1247] = {
		[1235] = "",
		[1236] = "",
		[1237] = "",
		[1246] = "",
		[1248] = "",
		[1257] = "",
		[1258] = "",
		[1259] = "",
	},
	[1248] = {
		[1236] = "",
		[1237] = "",
		[1238] = "",
		[1247] = "",
		[1249] = "",
		[1258] = "",
		[1259] = "",
		[1260] = "",
	},
	[1249] = {
		[1237] = "",
		[1238] = "",
		[1239] = "",
		[1248] = "",
		[1250] = "",
		[1259] = "",
		[1260] = "",
		[1261] = "",
	},
	[1250] = {
		[1238] = "",
		[1239] = "",
		[1240] = "",
		[1249] = "",
		[1251] = "",
		[1260] = "",
		[1261] = "",
		[1262] = "",
	},
	[1251] = {
		[1239] = "",
		[1240] = "",
		[1241] = "",
		[1250] = "",
		[1252] = "",
		[1261] = "",
		[1262] = "",
		[1263] = "",
	},
	[1252] = {
		[1240] = "",
		[1241] = "",
		[1242] = "",
		[1251] = "",
		[1253] = "",
		[1262] = "",
		[1263] = "",
		[1264] = "",
	},
	[1253] = {
		[1241] = "",
		[1242] = "",
		[1243] = "",
		[1252] = "",
		[1254] = "",
		[1263] = "",
		[1264] = "",
		[1265] = "",
	},
	[1254] = {
		[1242] = "",
		[1243] = "",
		[1244] = "",
		[1253] = "",
		[1255] = "",
		[1264] = "",
		[1265] = "",
		[1266] = "",
	},
	[1255] = {
		[1243] = "",
		[1244] = "",
		[1245] = "",
		[1254] = "",
		[1256] = "",
		[1265] = "",
		[1266] = "",
		[1267] = "",
	},
	[1256] = {
		[869] = "",
		[873] = "",
		[877] = "",
		[1244] = "",
		[1245] = "",
		[1255] = "",
		[1266] = "",
		[1267] = "",
	},
	[1257] = {
		[1246] = "",
		[1247] = "",
		[1258] = "",
		[1268] = "",
		[1269] = "",
	},
	[1258] = {
		[1246] = "",
		[1247] = "",
		[1248] = "",
		[1257] = "",
		[1259] = "",
		[1268] = "",
		[1269] = "",
		[1270] = "",
	},
	[1259] = {
		[1247] = "",
		[1248] = "",
		[1249] = "",
		[1258] = "",
		[1260] = "",
		[1269] = "",
		[1270] = "",
		[1271] = "",
	},
	[1260] = {
		[1248] = "",
		[1249] = "",
		[1250] = "",
		[1259] = "",
		[1261] = "",
		[1270] = "",
		[1271] = "",
		[1272] = "",
	},
	[1261] = {
		[1249] = "",
		[1250] = "",
		[1251] = "",
		[1260] = "",
		[1262] = "",
		[1271] = "",
		[1272] = "",
		[1273] = "",
	},
	[1262] = {
		[1250] = "",
		[1251] = "",
		[1252] = "",
		[1261] = "",
		[1263] = "",
		[1272] = "",
		[1273] = "",
		[1274] = "",
	},
	[1263] = {
		[1251] = "",
		[1252] = "",
		[1253] = "",
		[1262] = "",
		[1264] = "",
		[1273] = "",
		[1274] = "",
		[1275] = "",
	},
	[1264] = {
		[1252] = "",
		[1253] = "",
		[1254] = "",
		[1263] = "",
		[1265] = "",
		[1274] = "",
		[1275] = "",
		[1276] = "",
	},
	[1265] = {
		[1253] = "",
		[1254] = "",
		[1255] = "",
		[1264] = "",
		[1266] = "",
		[1275] = "",
		[1276] = "",
		[1277] = "",
	},
	[1266] = {
		[1254] = "",
		[1255] = "",
		[1256] = "",
		[1265] = "",
		[1267] = "",
		[1276] = "",
		[1277] = "",
		[1278] = "",
	},
	[1267] = {
		[873] = "",
		[877] = "",
		[881] = "",
		[1255] = "",
		[1256] = "",
		[1266] = "",
		[1277] = "",
		[1278] = "",
	},
	[1268] = {
		[1257] = "",
		[1258] = "",
		[1269] = "",
		[1279] = "",
		[1280] = "",
	},
	[1269] = {
		[1257] = "",
		[1258] = "",
		[1259] = "",
		[1268] = "",
		[1270] = "",
		[1279] = "",
		[1280] = "",
		[1281] = "",
	},
	[1270] = {
		[1258] = "",
		[1259] = "",
		[1260] = "",
		[1269] = "",
		[1271] = "",
		[1280] = "",
		[1281] = "",
		[1282] = "",
	},
	[1271] = {
		[1259] = "",
		[1260] = "",
		[1261] = "",
		[1270] = "",
		[1272] = "",
		[1281] = "",
		[1282] = "",
		[1283] = "",
	},
	[1272] = {
		[1260] = "",
		[1261] = "",
		[1262] = "",
		[1271] = "",
		[1273] = "",
		[1282] = "",
		[1283] = "",
		[1284] = "",
	},
	[1273] = {
		[1261] = "",
		[1262] = "",
		[1263] = "",
		[1272] = "",
		[1274] = "",
		[1283] = "",
		[1284] = "",
		[1285] = "",
	},
	[1274] = {
		[1262] = "",
		[1263] = "",
		[1264] = "",
		[1273] = "",
		[1275] = "",
		[1284] = "",
		[1285] = "",
		[1286] = "",
	},
	[1275] = {
		[1263] = "",
		[1264] = "",
		[1265] = "",
		[1274] = "",
		[1276] = "",
		[1285] = "",
		[1286] = "",
		[1287] = "",
	},
	[1276] = {
		[1264] = "",
		[1265] = "",
		[1266] = "",
		[1275] = "",
		[1277] = "",
		[1286] = "",
		[1287] = "",
		[1288] = "",
	},
	[1277] = {
		[1265] = "",
		[1266] = "",
		[1267] = "",
		[1276] = "",
		[1278] = "",
		[1287] = "",
		[1288] = "",
		[1289] = "",
	},
	[1278] = {
		[877] = "",
		[881] = "",
		[885] = "",
		[1266] = "",
		[1267] = "",
		[1277] = "",
		[1288] = "",
		[1289] = "",
	},
	[1279] = {
		[1268] = "",
		[1269] = "",
		[1280] = "",
		[1290] = "",
		[1291] = "",
	},
	[1280] = {
		[1268] = "",
		[1269] = "",
		[1270] = "",
		[1279] = "",
		[1281] = "",
		[1290] = "",
		[1291] = "",
		[1292] = "",
	},
	[1281] = {
		[1269] = "",
		[1270] = "",
		[1271] = "",
		[1280] = "",
		[1282] = "",
		[1291] = "",
		[1292] = "",
	},
	[1282] = {
		[1270] = "",
		[1271] = "",
		[1272] = "",
		[1281] = "",
		[1283] = "",
		[1294] = "",
	},
	[1283] = {
		[1271] = "",
		[1272] = "",
		[1273] = "",
		[1282] = "",
		[1284] = "",
		[1294] = "",
		[1295] = "",
	},
	[1284] = {
		[1272] = "",
		[1273] = "",
		[1274] = "",
		[1283] = "",
		[1285] = "",
		[1294] = "",
		[1295] = "",
		[1296] = "",
	},
	[1285] = {
		[1273] = "",
		[1274] = "",
		[1275] = "",
		[1284] = "",
		[1286] = "",
		[1295] = "",
		[1296] = "",
		[1297] = "",
	},
	[1286] = {
		[1274] = "",
		[1275] = "",
		[1276] = "",
		[1285] = "",
		[1287] = "",
		[1296] = "",
		[1297] = "",
		[1298] = "",
	},
	[1287] = {
		[1275] = "",
		[1276] = "",
		[1277] = "",
		[1286] = "",
		[1288] = "",
		[1297] = "",
		[1298] = "",
		[1299] = "",
	},
	[1288] = {
		[1276] = "",
		[1277] = "",
		[1278] = "",
		[1287] = "",
		[1289] = "",
		[1298] = "",
		[1299] = "",
		[1300] = "",
	},
	[1289] = {
		[881] = "",
		[885] = "",
		[889] = "",
		[1277] = "",
		[1278] = "",
		[1288] = "",
		[1299] = "",
		[1300] = "",
	},
	[1290] = {
		[1279] = "",
		[1280] = "",
		[1291] = "",
		[1301] = "",
		[1302] = "",
	},
	[1291] = {
		[1279] = "",
		[1280] = "",
		[1281] = "",
		[1290] = "",
		[1292] = "",
		[1301] = "",
		[1302] = "",
		[1303] = "",
	},
	[1292] = {
		[1280] = "",
		[1281] = "",
		[1291] = "",
		[1302] = "",
		[1303] = "",
		[1304] = "",
	},
	[1294] = {
		[1282] = "",
		[1283] = "",
		[1284] = "",
		[1295] = "",
		[1304] = "",
		[1305] = "",
		[1306] = "",
	},
	[1295] = {
		[1283] = "",
		[1284] = "",
		[1285] = "",
		[1294] = "",
		[1296] = "",
		[1305] = "",
		[1306] = "",
		[1307] = "",
	},
	[1296] = {
		[1284] = "",
		[1285] = "",
		[1286] = "",
		[1295] = "",
		[1297] = "",
		[1306] = "",
		[1307] = "",
		[1308] = "",
	},
	[1297] = {
		[1285] = "",
		[1286] = "",
		[1287] = "",
		[1296] = "",
		[1298] = "",
		[1307] = "",
		[1308] = "",
		[1309] = "",
	},
	[1298] = {
		[1286] = "",
		[1287] = "",
		[1288] = "",
		[1297] = "",
		[1299] = "",
		[1308] = "",
		[1309] = "",
		[1310] = "",
	},
	[1299] = {
		[1287] = "",
		[1288] = "",
		[1289] = "",
		[1298] = "",
		[1300] = "",
		[1309] = "",
		[1310] = "",
		[1311] = "",
	},
	[1300] = {
		[885] = "",
		[889] = "",
		[893] = "",
		[1288] = "",
		[1289] = "",
		[1299] = "",
		[1310] = "",
		[1311] = "",
	},
	[1301] = {
		[1290] = "",
		[1291] = "",
		[1302] = "",
		[1312] = "",
		[1313] = "",
	},
	[1302] = {
		[1290] = "",
		[1291] = "",
		[1292] = "",
		[1301] = "",
		[1303] = "",
		[1312] = "",
		[1313] = "",
		[1314] = "",
	},
	[1303] = {
		[1291] = "",
		[1292] = "",
		[1302] = "",
		[1304] = "",
		[1313] = "",
		[1314] = "",
		[1315] = "",
	},
	[1304] = {
		[1292] = "",
		[1294] = "",
		[1303] = "",
		[1305] = "",
		[1314] = "",
		[1315] = "",
		[1316] = "",
	},
	[1305] = {
		[1294] = "",
		[1295] = "",
		[1304] = "",
		[1306] = "",
		[1315] = "",
		[1316] = "",
		[1317] = "",
	},
	[1306] = {
		[1294] = "",
		[1295] = "",
		[1296] = "",
		[1305] = "",
		[1307] = "",
		[1316] = "",
		[1317] = "",
		[1318] = "",
	},
	[1307] = {
		[1295] = "",
		[1296] = "",
		[1297] = "",
		[1306] = "",
		[1308] = "",
		[1317] = "",
		[1318] = "",
		[1319] = "",
	},
	[1308] = {
		[1296] = "",
		[1297] = "",
		[1298] = "",
		[1307] = "",
		[1309] = "",
		[1318] = "",
		[1319] = "",
		[1320] = "",
	},
	[1309] = {
		[1297] = "",
		[1298] = "",
		[1299] = "",
		[1308] = "",
		[1310] = "",
		[1319] = "",
		[1320] = "",
		[1321] = "",
	},
	[1310] = {
		[1298] = "",
		[1299] = "",
		[1300] = "",
		[1309] = "",
		[1311] = "",
		[1320] = "",
		[1321] = "",
		[1322] = "",
	},
	[1311] = {
		[889] = "",
		[893] = "",
		[897] = "",
		[1299] = "",
		[1300] = "",
		[1310] = "",
		[1321] = "",
		[1322] = "",
	},
	[1312] = {
		[1301] = "",
		[1302] = "",
		[1313] = "",
	},
	[1313] = {
		[1301] = "",
		[1302] = "",
		[1303] = "",
		[1312] = "",
		[1314] = "",
	},
	[1314] = {
		[1302] = "",
		[1303] = "",
		[1304] = "",
		[1313] = "",
		[1315] = "",
	},
	[1315] = {
		[1303] = "",
		[1304] = "",
		[1305] = "",
		[1314] = "",
		[1316] = "",
	},
	[1316] = {
		[1304] = "",
		[1305] = "",
		[1306] = "",
		[1315] = "",
		[1317] = "",
	},
	[1317] = {
		[1305] = "",
		[1306] = "",
		[1307] = "",
		[1316] = "",
		[1318] = "",
	},
	[1318] = {
		[1306] = "",
		[1307] = "",
		[1308] = "",
		[1317] = "",
		[1319] = "",
	},
	[1319] = {
		[1307] = "",
		[1308] = "",
		[1309] = "",
		[1318] = "",
		[1320] = "",
		[2179] = "",
		[2180] = "",
		[2820] = "",
	},
	[1320] = {
		[1308] = "",
		[1309] = "",
		[1310] = "",
		[1319] = "",
		[1321] = "",
		[2179] = "",
		[2180] = "",
		[2181] = "",
	},
	[1321] = {
		[1309] = "",
		[1310] = "",
		[1311] = "",
		[1320] = "",
		[1322] = "",
		[2180] = "",
		[2181] = "",
		[2182] = "",
	},
	[1322] = {
		[893] = "",
		[897] = "",
		[901] = "",
		[1310] = "",
		[1311] = "",
		[1321] = "",
		[2181] = "",
		[2182] = "",
	},
	[1323] = {
		[1324] = "",
		[1334] = "",
		[1335] = "",
		[3607] = "",
		[3608] = "",
		[3609] = "",
	},
	[1324] = {
		[1323] = "",
		[1325] = "",
		[1334] = "",
		[1335] = "",
		[1336] = "",
	},
	[1325] = {
		[1324] = "",
		[1326] = "",
		[1335] = "",
		[1336] = "",
		[1337] = "",
	},
	[1326] = {
		[1325] = "",
		[1327] = "",
		[1336] = "",
		[1337] = "",
		[1338] = "",
	},
	[1327] = {
		[1326] = "",
		[1328] = "",
		[1337] = "",
		[1338] = "",
		[1339] = "",
	},
	[1328] = {
		[1327] = "",
		[1329] = "",
		[1338] = "",
		[1339] = "",
		[1340] = "",
	},
	[1329] = {
		[1328] = "",
		[1330] = "",
		[1339] = "",
		[1340] = "",
		[1341] = "",
	},
	[1330] = {
		[1329] = "",
		[1331] = "",
		[1340] = "",
		[1341] = "",
		[1342] = "",
	},
	[1331] = {
		[1330] = "",
		[1332] = "",
		[1341] = "",
		[1342] = "",
		[1343] = "",
	},
	[1332] = {
		[1331] = "",
		[1333] = "",
		[1342] = "",
		[1343] = "",
		[1344] = "",
	},
	[1333] = {
		[1332] = "",
		[1343] = "",
		[1344] = "",
	},
	[1334] = {
		[1323] = "",
		[1324] = "",
		[1335] = "",
		[1345] = "",
		[1346] = "",
		[3608] = "",
		[3609] = "",
		[3610] = "",
		[3611] = "",
	},
	[1335] = {
		[1323] = "",
		[1324] = "",
		[1325] = "",
		[1334] = "",
		[1336] = "",
		[1345] = "",
		[1346] = "",
		[1347] = "",
	},
	[1336] = {
		[1324] = "",
		[1325] = "",
		[1326] = "",
		[1335] = "",
		[1337] = "",
		[1346] = "",
		[1347] = "",
		[1348] = "",
	},
	[1337] = {
		[1325] = "",
		[1326] = "",
		[1327] = "",
		[1336] = "",
		[1338] = "",
		[1347] = "",
		[1348] = "",
		[1349] = "",
	},
	[1338] = {
		[1326] = "",
		[1327] = "",
		[1328] = "",
		[1337] = "",
		[1339] = "",
		[1348] = "",
		[1349] = "",
		[1350] = "",
	},
	[1339] = {
		[1327] = "",
		[1328] = "",
		[1329] = "",
		[1338] = "",
		[1340] = "",
		[1349] = "",
		[1350] = "",
		[1351] = "",
	},
	[1340] = {
		[1328] = "",
		[1329] = "",
		[1330] = "",
		[1339] = "",
		[1341] = "",
		[1350] = "",
		[1351] = "",
		[1352] = "",
	},
	[1341] = {
		[1329] = "",
		[1330] = "",
		[1331] = "",
		[1340] = "",
		[1342] = "",
		[1351] = "",
		[1352] = "",
		[1353] = "",
	},
	[1342] = {
		[1330] = "",
		[1331] = "",
		[1332] = "",
		[1341] = "",
		[1343] = "",
		[1352] = "",
		[1353] = "",
		[1354] = "",
	},
	[1343] = {
		[1331] = "",
		[1332] = "",
		[1333] = "",
		[1342] = "",
		[1344] = "",
		[1353] = "",
		[1354] = "",
		[1355] = "",
	},
	[1344] = {
		[1332] = "",
		[1333] = "",
		[1343] = "",
		[1354] = "",
		[1355] = "",
	},
	[1345] = {
		[1334] = "",
		[1335] = "",
		[1346] = "",
		[1356] = "",
		[1357] = "",
		[1442] = "Jump1",
		[3610] = "",
		[3611] = "",
		[3612] = "",
	},
	[1346] = {
		[1334] = "",
		[1335] = "",
		[1336] = "",
		[1345] = "",
		[1347] = "",
		[1356] = "",
		[1357] = "",
		[1358] = "",
	},
	[1347] = {
		[1335] = "",
		[1336] = "",
		[1337] = "",
		[1346] = "",
		[1348] = "",
		[1357] = "",
		[1358] = "",
		[1359] = "",
	},
	[1348] = {
		[1336] = "",
		[1337] = "",
		[1338] = "",
		[1347] = "",
		[1349] = "",
		[1358] = "",
		[1359] = "",
		[1360] = "",
	},
	[1349] = {
		[1337] = "",
		[1338] = "",
		[1339] = "",
		[1348] = "",
		[1350] = "",
		[1359] = "",
		[1360] = "",
		[1361] = "",
	},
	[1350] = {
		[1338] = "",
		[1339] = "",
		[1340] = "",
		[1349] = "",
		[1351] = "",
		[1360] = "",
		[1361] = "",
		[1362] = "",
	},
	[1351] = {
		[1339] = "",
		[1340] = "",
		[1341] = "",
		[1350] = "",
		[1352] = "",
		[1361] = "",
		[1362] = "",
		[1363] = "",
	},
	[1352] = {
		[1340] = "",
		[1341] = "",
		[1342] = "",
		[1351] = "",
		[1353] = "",
		[1362] = "",
		[1363] = "",
		[1364] = "",
	},
	[1353] = {
		[1341] = "",
		[1342] = "",
		[1343] = "",
		[1352] = "",
		[1354] = "",
		[1363] = "",
		[1364] = "",
		[1365] = "",
	},
	[1354] = {
		[1342] = "",
		[1343] = "",
		[1344] = "",
		[1353] = "",
		[1355] = "",
		[1364] = "",
		[1365] = "",
		[1366] = "",
	},
	[1355] = {
		[1343] = "",
		[1344] = "",
		[1354] = "",
		[1365] = "",
		[1366] = "",
	},
	[1356] = {
		[1345] = "",
		[1346] = "",
		[1357] = "",
		[1367] = "",
		[1368] = "",
		[1450] = "Jump1",
		[3611] = "",
		[3612] = "",
		[3613] = "",
		[3614] = "",
	},
	[1357] = {
		[1345] = "",
		[1346] = "",
		[1347] = "",
		[1356] = "",
		[1358] = "",
		[1367] = "",
		[1368] = "",
		[1369] = "",
	},
	[1358] = {
		[1346] = "",
		[1347] = "",
		[1348] = "",
		[1357] = "",
		[1359] = "",
		[1368] = "",
		[1369] = "",
		[1370] = "",
	},
	[1359] = {
		[1347] = "",
		[1348] = "",
		[1349] = "",
		[1358] = "",
		[1360] = "",
		[1369] = "",
		[1370] = "",
		[1371] = "",
	},
	[1360] = {
		[1348] = "",
		[1349] = "",
		[1350] = "",
		[1359] = "",
		[1361] = "",
		[1370] = "",
		[1371] = "",
		[1372] = "",
	},
	[1361] = {
		[1349] = "",
		[1350] = "",
		[1351] = "",
		[1360] = "",
		[1362] = "",
		[1371] = "",
		[1372] = "",
		[1373] = "",
	},
	[1362] = {
		[1350] = "",
		[1351] = "",
		[1352] = "",
		[1361] = "",
		[1363] = "",
		[1372] = "",
		[1373] = "",
		[1374] = "",
	},
	[1363] = {
		[1351] = "",
		[1352] = "",
		[1353] = "",
		[1362] = "",
		[1364] = "",
		[1373] = "",
		[1374] = "",
		[1375] = "",
	},
	[1364] = {
		[1352] = "",
		[1353] = "",
		[1354] = "",
		[1363] = "",
		[1365] = "",
		[1374] = "",
		[1375] = "",
		[1376] = "",
	},
	[1365] = {
		[1353] = "",
		[1354] = "",
		[1355] = "",
		[1364] = "",
		[1366] = "",
		[1375] = "",
		[1376] = "",
		[1377] = "",
	},
	[1366] = {
		[1354] = "",
		[1355] = "",
		[1365] = "",
		[1376] = "",
		[1377] = "",
	},
	[1367] = {
		[1356] = "",
		[1357] = "",
		[1368] = "",
		[1378] = "",
		[1379] = "",
		[1450] = "Jump1",
		[1458] = "Jump1",
		[3612] = "",
		[3613] = "",
		[3614] = "",
		[3615] = "",
	},
	[1368] = {
		[1356] = "",
		[1357] = "",
		[1358] = "",
		[1367] = "",
		[1369] = "",
		[1378] = "",
		[1379] = "",
		[1380] = "",
	},
	[1369] = {
		[1357] = "",
		[1358] = "",
		[1359] = "",
		[1368] = "",
		[1370] = "",
		[1379] = "",
		[1380] = "",
		[1381] = "",
	},
	[1370] = {
		[1358] = "",
		[1359] = "",
		[1360] = "",
		[1369] = "",
		[1371] = "",
		[1380] = "",
		[1381] = "",
		[1382] = "",
	},
	[1371] = {
		[1359] = "",
		[1360] = "",
		[1361] = "",
		[1370] = "",
		[1372] = "",
		[1381] = "",
		[1382] = "",
		[1383] = "",
	},
	[1372] = {
		[1360] = "",
		[1361] = "",
		[1362] = "",
		[1371] = "",
		[1373] = "",
		[1382] = "",
		[1383] = "",
		[1384] = "",
	},
	[1373] = {
		[1361] = "",
		[1362] = "",
		[1363] = "",
		[1372] = "",
		[1374] = "",
		[1383] = "",
		[1384] = "",
		[1385] = "",
	},
	[1374] = {
		[1362] = "",
		[1363] = "",
		[1364] = "",
		[1373] = "",
		[1375] = "",
		[1384] = "",
		[1385] = "",
		[1386] = "",
	},
	[1375] = {
		[1363] = "",
		[1364] = "",
		[1365] = "",
		[1374] = "",
		[1376] = "",
		[1385] = "",
		[1386] = "",
		[1387] = "",
	},
	[1376] = {
		[1364] = "",
		[1365] = "",
		[1366] = "",
		[1375] = "",
		[1377] = "",
		[1386] = "",
		[1387] = "",
		[1388] = "",
	},
	[1377] = {
		[1365] = "",
		[1366] = "",
		[1376] = "",
		[1387] = "",
		[1388] = "",
	},
	[1378] = {
		[1367] = "",
		[1368] = "",
		[1379] = "",
		[1389] = "",
		[1390] = "",
		[1458] = "Jump1",
		[1466] = "Jump1",
		[3614] = "",
		[3615] = "",
		[3616] = "",
		[3617] = "",
	},
	[1379] = {
		[1367] = "",
		[1368] = "",
		[1369] = "",
		[1378] = "",
		[1380] = "",
		[1389] = "",
		[1390] = "",
		[1391] = "",
	},
	[1380] = {
		[1368] = "",
		[1369] = "",
		[1370] = "",
		[1379] = "",
		[1381] = "",
		[1390] = "",
		[1391] = "",
		[1392] = "",
	},
	[1381] = {
		[1369] = "",
		[1370] = "",
		[1371] = "",
		[1380] = "",
		[1382] = "",
		[1391] = "",
		[1392] = "",
		[1393] = "",
	},
	[1382] = {
		[1370] = "",
		[1371] = "",
		[1372] = "",
		[1381] = "",
		[1383] = "",
		[1392] = "",
		[1393] = "",
		[1394] = "",
	},
	[1383] = {
		[1371] = "",
		[1372] = "",
		[1373] = "",
		[1382] = "",
		[1384] = "",
		[1393] = "",
		[1394] = "",
		[1395] = "",
	},
	[1384] = {
		[1372] = "",
		[1373] = "",
		[1374] = "",
		[1383] = "",
		[1385] = "",
		[1394] = "",
		[1395] = "",
		[1396] = "",
	},
	[1385] = {
		[1373] = "",
		[1374] = "",
		[1375] = "",
		[1384] = "",
		[1386] = "",
		[1395] = "",
		[1396] = "",
		[1397] = "",
	},
	[1386] = {
		[1374] = "",
		[1375] = "",
		[1376] = "",
		[1385] = "",
		[1387] = "",
		[1396] = "",
		[1397] = "",
		[1398] = "",
	},
	[1387] = {
		[1375] = "",
		[1376] = "",
		[1377] = "",
		[1386] = "",
		[1388] = "",
		[1397] = "",
		[1398] = "",
		[1399] = "",
	},
	[1388] = {
		[1376] = "",
		[1377] = "",
		[1387] = "",
		[1398] = "",
		[1399] = "",
	},
	[1389] = {
		[1378] = "",
		[1379] = "",
		[1390] = "",
		[1400] = "",
		[1401] = "",
		[1466] = "Jump1",
		[1474] = "Jump1",
		[3615] = "",
		[3616] = "",
		[3617] = "",
		[3618] = "",
	},
	[1390] = {
		[1378] = "",
		[1379] = "",
		[1380] = "",
		[1389] = "",
		[1391] = "",
		[1400] = "",
		[1401] = "",
		[1402] = "",
		[3551] = "",
	},
	[1391] = {
		[1379] = "",
		[1380] = "",
		[1381] = "",
		[1390] = "",
		[1392] = "",
		[1401] = "",
		[1402] = "",
		[1403] = "",
		[3550] = "",
		[3551] = "",
	},
	[1392] = {
		[1380] = "",
		[1381] = "",
		[1382] = "",
		[1391] = "",
		[1393] = "",
		[1402] = "",
		[1403] = "",
		[1404] = "",
		[3549] = "",
		[3550] = "",
		[3551] = "",
	},
	[1393] = {
		[1381] = "",
		[1382] = "",
		[1383] = "",
		[1392] = "",
		[1394] = "",
		[1403] = "",
		[1404] = "",
		[1405] = "",
		[3547] = "",
		[3548] = "",
		[3549] = "",
		[3550] = "",
		[3551] = "",
	},
	[1394] = {
		[1382] = "",
		[1383] = "",
		[1384] = "",
		[1393] = "",
		[1395] = "",
		[1404] = "",
		[1405] = "",
		[1406] = "",
		[3546] = "",
		[3547] = "",
		[3548] = "",
		[3549] = "",
	},
	[1395] = {
		[1383] = "",
		[1384] = "",
		[1385] = "",
		[1394] = "",
		[1396] = "",
		[1405] = "",
		[1406] = "",
		[1407] = "",
		[3545] = "",
		[3546] = "",
		[3547] = "",
		[3548] = "",
	},
	[1396] = {
		[1384] = "",
		[1385] = "",
		[1386] = "",
		[1395] = "",
		[1397] = "",
		[1406] = "",
		[1407] = "",
		[1408] = "",
		[3544] = "",
		[3545] = "",
		[3546] = "",
		[3547] = "",
	},
	[1397] = {
		[1385] = "",
		[1386] = "",
		[1387] = "",
		[1396] = "",
		[1398] = "",
		[1407] = "",
		[1408] = "",
		[1409] = "",
		[3542] = "",
		[3543] = "",
		[3544] = "",
	},
	[1398] = {
		[1386] = "",
		[1387] = "",
		[1388] = "",
		[1397] = "",
		[1399] = "",
		[1408] = "",
		[1409] = "",
		[1410] = "",
		[3541] = "",
		[3542] = "",
	},
	[1399] = {
		[1387] = "",
		[1388] = "",
		[1398] = "",
		[1409] = "",
		[1410] = "",
	},
	[1400] = {
		[1389] = "",
		[1390] = "",
		[1401] = "",
		[2152] = "",
		[2153] = "",
		[2158] = "",
		[3533] = "",
		[3534] = "",
		[3535] = "",
		[3617] = "",
		[3618] = "",
	},
	[1401] = {
		[1389] = "",
		[1390] = "",
		[1391] = "",
		[1400] = "",
		[1402] = "",
		[2152] = "",
		[2153] = "",
		[3533] = "",
		[3534] = "",
		[3535] = "",
		[3536] = "",
	},
	[1402] = {
		[1390] = "",
		[1391] = "",
		[1392] = "",
		[1401] = "",
		[1403] = "",
		[2153] = "",
		[3531] = "",
		[3536] = "",
		[3537] = "",
		[3563] = "",
	},
	[1403] = {
		[1391] = "",
		[1392] = "",
		[1393] = "",
		[1402] = "",
		[1404] = "",
		[3524] = "",
		[3561] = "",
		[3562] = "",
		[3563] = "",
	},
	[1404] = {
		[1392] = "",
		[1393] = "",
		[1394] = "",
		[1403] = "",
		[1405] = "",
		[3560] = "",
		[3561] = "",
		[3562] = "",
	},
	[1405] = {
		[1393] = "",
		[1394] = "",
		[1395] = "",
		[1404] = "",
		[1406] = "",
		[3559] = "",
		[3560] = "",
		[3561] = "",
	},
	[1406] = {
		[1394] = "",
		[1395] = "",
		[1396] = "",
		[1405] = "",
		[1407] = "",
		[3558] = "",
		[3559] = "",
		[3560] = "",
	},
	[1407] = {
		[1395] = "",
		[1396] = "",
		[1397] = "",
		[1406] = "",
		[1408] = "",
		[3558] = "",
		[3559] = "",
	},
	[1408] = {
		[1396] = "",
		[1397] = "",
		[1398] = "",
		[1407] = "",
		[1409] = "",
		[3556] = "",
		[3558] = "",
	},
	[1409] = {
		[1397] = "",
		[1398] = "",
		[1399] = "",
		[1408] = "",
		[1410] = "",
		[3557] = "",
		[3566] = "",
	},
	[1410] = {
		[1398] = "",
		[1399] = "",
		[1409] = "",
		[3554] = "",
		[3555] = "",
		[3565] = "",
	},
	[1411] = {
		[1412] = "",
		[1419] = "",
		[1420] = "",
	},
	[1412] = {
		[1411] = "",
		[1413] = "",
		[1419] = "",
		[1420] = "",
		[1421] = "",
	},
	[1413] = {
		[1412] = "",
		[1414] = "",
		[1420] = "",
		[1421] = "",
		[1422] = "",
	},
	[1414] = {
		[1413] = "",
		[1415] = "",
		[1421] = "",
		[1422] = "",
		[1423] = "",
	},
	[1415] = {
		[1414] = "",
		[1416] = "",
		[1422] = "",
		[1423] = "",
		[1424] = "",
	},
	[1416] = {
		[1415] = "",
		[1417] = "",
		[1423] = "",
		[1424] = "",
		[1425] = "",
	},
	[1417] = {
		[1416] = "",
		[1418] = "",
		[1424] = "",
		[1425] = "",
		[1426] = "",
	},
	[1418] = {
		[1323] = "",
		[1417] = "",
		[1425] = "",
		[1426] = "",
	},
	[1419] = {
		[1411] = "",
		[1412] = "",
		[1420] = "",
		[1427] = "",
		[1428] = "",
	},
	[1420] = {
		[1411] = "",
		[1412] = "",
		[1413] = "",
		[1419] = "",
		[1421] = "",
		[1427] = "",
		[1428] = "",
		[1429] = "",
	},
	[1421] = {
		[1412] = "",
		[1413] = "",
		[1414] = "",
		[1420] = "",
		[1422] = "",
		[1428] = "",
		[1429] = "",
		[1430] = "",
	},
	[1422] = {
		[1413] = "",
		[1414] = "",
		[1415] = "",
		[1421] = "",
		[1423] = "",
		[1429] = "",
		[1430] = "",
		[1431] = "",
	},
	[1423] = {
		[1414] = "",
		[1415] = "",
		[1416] = "",
		[1422] = "",
		[1424] = "",
		[1430] = "",
		[1431] = "",
		[1432] = "",
	},
	[1424] = {
		[1415] = "",
		[1416] = "",
		[1417] = "",
		[1423] = "",
		[1425] = "",
		[1431] = "",
		[1432] = "",
		[1433] = "",
	},
	[1425] = {
		[1416] = "",
		[1417] = "",
		[1418] = "",
		[1424] = "",
		[1426] = "",
		[1432] = "",
		[1433] = "",
		[1434] = "",
	},
	[1426] = {
		[1323] = "",
		[1334] = "",
		[1417] = "",
		[1418] = "",
		[1425] = "",
		[1433] = "",
		[1434] = "",
	},
	[1427] = {
		[1419] = "",
		[1420] = "",
		[1428] = "",
		[1435] = "",
	},
	[1428] = {
		[1419] = "",
		[1420] = "",
		[1421] = "",
		[1427] = "",
		[1429] = "",
		[1435] = "",
		[1437] = "",
	},
	[1429] = {
		[1420] = "",
		[1421] = "",
		[1422] = "",
		[1428] = "",
		[1430] = "",
		[1437] = "",
		[1438] = "",
	},
	[1430] = {
		[1421] = "",
		[1422] = "",
		[1423] = "",
		[1429] = "",
		[1431] = "",
		[1437] = "",
		[1438] = "",
		[1439] = "",
	},
	[1431] = {
		[1422] = "",
		[1423] = "",
		[1424] = "",
		[1430] = "",
		[1432] = "",
		[1438] = "",
		[1439] = "",
	},
	[1432] = {
		[1423] = "",
		[1424] = "",
		[1425] = "",
		[1431] = "",
		[1433] = "",
		[1439] = "",
	},
	[1433] = {
		[1424] = "",
		[1425] = "",
		[1426] = "",
		[1432] = "",
		[1434] = "",
		[1442] = "",
	},
	[1434] = {
		[1323] = "",
		[1334] = "",
		[1345] = "",
		[1425] = "",
		[1426] = "",
		[1433] = "",
		[1442] = "",
	},
	[1435] = {
		[1427] = "",
		[1428] = "",
		[1443] = "",
		[1444] = "",
	},
	[1437] = {
		[1428] = "",
		[1429] = "",
		[1430] = "",
		[1438] = "",
		[1444] = "",
		[1445] = "",
		[3606] = "",
	},
	[1438] = {
		[1429] = "",
		[1430] = "",
		[1431] = "",
		[1437] = "",
		[1439] = "",
		[1445] = "",
		[3606] = "",
	},
	[1439] = {
		[1430] = "",
		[1431] = "",
		[1432] = "",
		[1438] = "",
		[1448] = "",
		[3606] = "",
	},
	[1442] = {
		[1334] = "",
		[1345] = "",
		[1356] = "",
		[1433] = "",
		[1434] = "",
		[1449] = "",
		[1450] = "",
	},
	[1443] = {
		[1435] = "",
		[1444] = "",
		[1451] = "",
		[1452] = "",
	},
	[1444] = {
		[1435] = "",
		[1437] = "",
		[1443] = "",
		[1445] = "",
		[1451] = "",
		[1452] = "",
		[1453] = "",
	},
	[1445] = {
		[1437] = "",
		[1438] = "",
		[1444] = "",
		[1452] = "",
		[1453] = "",
		[3606] = "",
	},
	[1448] = {
		[1439] = "",
		[1449] = "",
		[1456] = "",
		[1457] = "",
		[3606] = "",
	},
	[1449] = {
		[1442] = "",
		[1448] = "",
		[1450] = "",
		[1456] = "",
		[1457] = "",
		[1458] = "",
	},
	[1450] = {
		[1345] = "",
		[1356] = "",
		[1367] = "",
		[1442] = "",
		[1449] = "",
		[1457] = "",
		[1458] = "",
	},
	[1451] = {
		[1443] = "",
		[1444] = "",
		[1452] = "",
		[1459] = "",
		[1460] = "",
	},
	[1452] = {
		[1443] = "",
		[1444] = "",
		[1445] = "",
		[1451] = "",
		[1453] = "",
		[1459] = "",
		[1460] = "",
		[1461] = "",
	},
	[1453] = {
		[1444] = "",
		[1445] = "",
		[1452] = "",
		[1460] = "",
		[1461] = "",
		[1462] = "",
		[3606] = "",
	},
	[1456] = {
		[1448] = "",
		[1449] = "",
		[1457] = "",
		[1463] = "",
		[1464] = "",
		[1465] = "",
		[3606] = "",
	},
	[1457] = {
		[1448] = "",
		[1449] = "",
		[1450] = "",
		[1456] = "",
		[1458] = "",
		[1464] = "",
		[1465] = "",
		[1466] = "",
	},
	[1458] = {
		[1356] = "",
		[1367] = "",
		[1378] = "",
		[1449] = "",
		[1450] = "",
		[1457] = "",
		[1465] = "",
		[1466] = "",
	},
	[1459] = {
		[1451] = "",
		[1452] = "",
		[1460] = "",
		[1467] = "",
		[1468] = "",
	},
	[1460] = {
		[1451] = "",
		[1452] = "",
		[1453] = "",
		[1459] = "",
		[1461] = "",
		[1467] = "",
		[1468] = "",
		[1469] = "",
	},
	[1461] = {
		[1452] = "",
		[1453] = "",
		[1460] = "",
		[1462] = "",
		[1468] = "",
		[1469] = "",
		[1470] = "",
		[3606] = "",
	},
	[1462] = {
		[1453] = "",
		[1461] = "",
		[1463] = "",
		[1469] = "",
		[1470] = "",
		[1471] = "",
		[3606] = "",
	},
	[1463] = {
		[1456] = "",
		[1462] = "",
		[1464] = "",
		[1470] = "",
		[1471] = "",
		[1472] = "",
		[3606] = "",
	},
	[1464] = {
		[1456] = "",
		[1457] = "",
		[1463] = "",
		[1465] = "",
		[1471] = "",
		[1472] = "",
		[1473] = "",
		[3606] = "",
	},
	[1465] = {
		[1456] = "",
		[1457] = "",
		[1458] = "",
		[1464] = "",
		[1466] = "",
		[1472] = "",
		[1473] = "",
		[1474] = "",
	},
	[1466] = {
		[1367] = "",
		[1378] = "",
		[1389] = "",
		[1457] = "",
		[1458] = "",
		[1465] = "",
		[1473] = "",
		[1474] = "",
	},
	[1467] = {
		[1459] = "",
		[1460] = "",
		[1468] = "",
		[1475] = "",
		[1476] = "",
	},
	[1468] = {
		[1459] = "",
		[1460] = "",
		[1461] = "",
		[1467] = "",
		[1469] = "",
		[1475] = "",
		[1476] = "",
		[1477] = "",
	},
	[1469] = {
		[1460] = "",
		[1461] = "",
		[1462] = "",
		[1468] = "",
		[1470] = "",
		[1476] = "",
		[1477] = "",
		[1478] = "",
	},
	[1470] = {
		[1461] = "",
		[1462] = "",
		[1463] = "",
		[1469] = "",
		[1471] = "",
		[1477] = "",
		[1478] = "",
		[1479] = "",
	},
	[1471] = {
		[1462] = "",
		[1463] = "",
		[1464] = "",
		[1470] = "",
		[1472] = "",
		[1478] = "",
		[1479] = "",
		[1480] = "",
	},
	[1472] = {
		[1463] = "",
		[1464] = "",
		[1465] = "",
		[1471] = "",
		[1473] = "",
		[1479] = "",
		[1480] = "",
		[1481] = "",
	},
	[1473] = {
		[1464] = "",
		[1465] = "",
		[1466] = "",
		[1472] = "",
		[1474] = "",
		[1480] = "",
		[1481] = "",
		[1482] = "",
	},
	[1474] = {
		[1378] = "",
		[1389] = "",
		[1400] = "",
		[1465] = "",
		[1466] = "",
		[1473] = "",
		[1481] = "",
		[1482] = "",
	},
	[1475] = {
		[1467] = "",
		[1468] = "",
		[1476] = "",
		[3472] = "",
		[3631] = "",
		[3632] = "",
	},
	[1476] = {
		[1467] = "",
		[1468] = "",
		[1469] = "",
		[1475] = "",
		[1477] = "",
		[2103] = "",
		[3472] = "",
	},
	[1477] = {
		[1468] = "",
		[1469] = "",
		[1470] = "",
		[1476] = "",
		[1478] = "",
		[2103] = "",
		[2105] = "",
		[2106] = "",
		[3468] = "",
		[3472] = "",
	},
	[1478] = {
		[1469] = "",
		[1470] = "",
		[1471] = "",
		[1477] = "",
		[1479] = "",
		[2103] = "",
		[2105] = "",
		[2106] = "",
		[2107] = "",
		[3468] = "",
		[3472] = "",
	},
	[1479] = {
		[1470] = "",
		[1471] = "",
		[1472] = "",
		[1478] = "",
		[1480] = "",
		[2103] = "",
		[2105] = "",
		[2106] = "",
		[2107] = "",
		[2148] = "",
		[2149] = "",
		[3468] = "",
		[3472] = "",
	},
	[1480] = {
		[1471] = "",
		[1472] = "",
		[1473] = "",
		[1479] = "",
		[1481] = "",
		[2106] = "",
		[2148] = "",
		[2149] = "",
		[2153] = "",
		[2158] = "",
		[3468] = "",
	},
	[1481] = {
		[1472] = "",
		[1473] = "",
		[1474] = "",
		[1480] = "",
		[1482] = "",
		[2107] = "",
		[2152] = "",
		[2153] = "",
		[2154] = "",
		[2156] = "",
		[2158] = "",
	},
	[1482] = {
		[1389] = "",
		[1400] = "",
		[1473] = "",
		[1474] = "",
		[1481] = "",
		[2107] = "",
		[2153] = "",
		[2154] = "",
		[2155] = "",
		[2156] = "",
		[2158] = "",
		[2159] = "",
	},
	[1483] = {
		[1484] = "",
		[1486] = "",
		[1487] = "",
	},
	[1484] = {
		[400] = "",
		[1483] = "",
		[1485] = "",
		[1486] = "",
		[1487] = "",
		[1488] = "",
	},
	[1485] = {
		[400] = "",
		[401] = "",
		[412] = "",
		[1484] = "",
		[1487] = "",
		[1488] = "",
	},
	[1486] = {
		[1483] = "",
		[1484] = "",
		[1487] = "",
		[1489] = "",
		[1490] = "",
	},
	[1487] = {
		[1483] = "",
		[1484] = "",
		[1485] = "",
		[1486] = "",
		[1488] = "",
		[1489] = "",
		[1490] = "",
		[1491] = "",
	},
	[1488] = {
		[400] = "",
		[412] = "",
		[424] = "",
		[1484] = "",
		[1485] = "",
		[1487] = "",
		[1490] = "",
		[1491] = "",
	},
	[1489] = {
		[1486] = "",
		[1487] = "",
		[1490] = "",
		[1492] = "",
		[1493] = "",
	},
	[1490] = {
		[1486] = "",
		[1487] = "",
		[1488] = "",
		[1489] = "",
		[1491] = "",
		[1492] = "",
		[1493] = "",
		[1494] = "",
	},
	[1491] = {
		[412] = "",
		[424] = "",
		[436] = "",
		[1487] = "",
		[1488] = "",
		[1490] = "",
		[1493] = "",
		[1494] = "",
	},
	[1492] = {
		[1489] = "",
		[1490] = "",
		[1493] = "",
		[1495] = "",
		[1496] = "",
	},
	[1493] = {
		[1489] = "",
		[1490] = "",
		[1491] = "",
		[1492] = "",
		[1494] = "",
		[1495] = "",
		[1496] = "",
		[1497] = "",
	},
	[1494] = {
		[424] = "",
		[436] = "",
		[448] = "",
		[1490] = "",
		[1491] = "",
		[1493] = "",
		[1496] = "",
		[1497] = "",
	},
	[1495] = {
		[1492] = "",
		[1493] = "",
		[1496] = "",
		[1498] = "",
		[1499] = "",
	},
	[1496] = {
		[1492] = "",
		[1493] = "",
		[1494] = "",
		[1495] = "",
		[1497] = "",
		[1498] = "",
		[1499] = "",
		[1500] = "",
	},
	[1497] = {
		[436] = "",
		[448] = "",
		[460] = "",
		[1493] = "",
		[1494] = "",
		[1496] = "",
		[1499] = "",
		[1500] = "",
	},
	[1498] = {
		[1495] = "",
		[1496] = "",
		[1499] = "",
		[1501] = "",
		[1502] = "",
	},
	[1499] = {
		[1495] = "",
		[1496] = "",
		[1497] = "",
		[1498] = "",
		[1500] = "",
		[1501] = "",
		[1502] = "",
		[1503] = "",
	},
	[1500] = {
		[448] = "",
		[460] = "",
		[472] = "",
		[1496] = "",
		[1497] = "",
		[1499] = "",
		[1502] = "",
		[1503] = "",
	},
	[1501] = {
		[1498] = "",
		[1499] = "",
		[1502] = "",
		[1504] = "",
		[1505] = "",
	},
	[1502] = {
		[1498] = "",
		[1499] = "",
		[1500] = "",
		[1501] = "",
		[1503] = "",
		[1504] = "",
		[1505] = "",
		[1506] = "",
	},
	[1503] = {
		[460] = "",
		[472] = "",
		[484] = "",
		[1499] = "",
		[1500] = "",
		[1502] = "",
		[1505] = "",
		[1506] = "",
	},
	[1504] = {
		[1501] = "",
		[1502] = "",
		[1505] = "",
		[1507] = "",
		[1508] = "",
	},
	[1505] = {
		[1501] = "",
		[1502] = "",
		[1503] = "",
		[1504] = "",
		[1506] = "",
		[1507] = "",
		[1508] = "",
		[1509] = "",
	},
	[1506] = {
		[472] = "",
		[484] = "",
		[496] = "",
		[1502] = "",
		[1503] = "",
		[1505] = "",
		[1508] = "",
		[1509] = "",
	},
	[1507] = {
		[1504] = "",
		[1505] = "",
		[1508] = "",
		[1510] = "",
		[1511] = "",
	},
	[1508] = {
		[1504] = "",
		[1505] = "",
		[1506] = "",
		[1507] = "",
		[1509] = "",
		[1510] = "",
		[1511] = "",
		[1512] = "",
	},
	[1509] = {
		[484] = "",
		[496] = "",
		[1505] = "",
		[1506] = "",
		[1508] = "",
		[1511] = "",
		[1512] = "",
	},
	[1510] = {
		[1507] = "",
		[1508] = "",
		[1511] = "",
		[1513] = "",
		[1514] = "",
	},
	[1511] = {
		[1507] = "",
		[1508] = "",
		[1509] = "",
		[1510] = "",
		[1512] = "",
		[1513] = "",
		[1514] = "",
		[1515] = "",
	},
	[1512] = {
		[496] = "",
		[520] = "",
		[1508] = "",
		[1509] = "",
		[1511] = "",
		[1514] = "",
		[1515] = "",
	},
	[1513] = {
		[1510] = "",
		[1511] = "",
		[1514] = "",
	},
	[1514] = {
		[520] = "",
		[1510] = "",
		[1511] = "",
		[1512] = "",
		[1513] = "",
		[1515] = "",
		[3167] = "",
	},
	[1515] = {
		[520] = "",
		[532] = "",
		[1511] = "",
		[1512] = "",
		[1514] = "",
		[3167] = "",
	},
	[1517] = {
		[1518] = "",
		[1526] = "",
		[1527] = "",
		[1528] = "",
	},
	[1518] = {
		[1517] = "",
		[1519] = "",
		[1527] = "",
		[1528] = "",
		[1529] = "",
	},
	[1519] = {
		[1518] = "",
		[1520] = "",
		[1528] = "",
		[1529] = "",
		[1530] = "",
	},
	[1520] = {
		[1519] = "",
		[1521] = "",
		[1529] = "",
		[1530] = "",
		[1531] = "",
		[3193] = "",
		[3194] = "",
	},
	[1521] = {
		[1520] = "",
		[1522] = "",
		[1530] = "",
		[1531] = "",
		[1532] = "",
		[3193] = "",
		[3194] = "",
	},
	[1522] = {
		[1521] = "",
		[1523] = "",
		[1531] = "",
		[1532] = "",
		[1533] = "",
	},
	[1523] = {
		[1522] = "",
		[1532] = "",
		[1533] = "",
		[1534] = "",
	},
	[1526] = {
		[1517] = "",
		[1527] = "",
		[1536] = "",
		[1537] = "",
	},
	[1527] = {
		[1517] = "",
		[1518] = "",
		[1526] = "",
		[1528] = "",
		[1536] = "",
		[1537] = "",
		[1538] = "",
	},
	[1528] = {
		[1517] = "",
		[1518] = "",
		[1519] = "",
		[1527] = "",
		[1529] = "",
		[1537] = "",
		[1538] = "",
		[1539] = "",
	},
	[1529] = {
		[1518] = "",
		[1519] = "",
		[1520] = "",
		[1528] = "",
		[1530] = "",
		[1538] = "",
		[1539] = "",
		[1540] = "",
	},
	[1530] = {
		[1519] = "",
		[1520] = "",
		[1521] = "",
		[1529] = "",
		[1531] = "",
		[1539] = "",
		[1540] = "",
		[1541] = "",
	},
	[1531] = {
		[1520] = "",
		[1521] = "",
		[1522] = "",
		[1530] = "",
		[1532] = "",
		[1540] = "",
		[1541] = "",
		[1542] = "",
	},
	[1532] = {
		[1521] = "",
		[1522] = "",
		[1523] = "",
		[1531] = "",
		[1533] = "",
		[1541] = "",
		[1542] = "",
		[1543] = "",
	},
	[1533] = {
		[1522] = "",
		[1523] = "",
		[1532] = "",
		[1534] = "",
		[1542] = "",
		[1543] = "",
		[1544] = "",
	},
	[1534] = {
		[1523] = "",
		[1533] = "",
		[1543] = "",
		[1544] = "",
		[1545] = "",
	},
	[1536] = {
		[1526] = "",
		[1527] = "",
		[1537] = "",
		[1546] = "",
		[1547] = "",
	},
	[1537] = {
		[1526] = "",
		[1527] = "",
		[1528] = "",
		[1536] = "",
		[1538] = "",
		[1546] = "",
		[1547] = "",
		[1548] = "",
	},
	[1538] = {
		[1527] = "",
		[1528] = "",
		[1529] = "",
		[1537] = "",
		[1539] = "",
		[1547] = "",
		[1548] = "",
		[1549] = "",
	},
	[1539] = {
		[1528] = "",
		[1529] = "",
		[1530] = "",
		[1538] = "",
		[1540] = "",
		[1548] = "",
		[1549] = "",
		[1550] = "",
	},
	[1540] = {
		[1529] = "",
		[1530] = "",
		[1531] = "",
		[1539] = "",
		[1541] = "",
		[1549] = "",
		[1550] = "",
		[1551] = "",
	},
	[1541] = {
		[1530] = "",
		[1531] = "",
		[1532] = "",
		[1540] = "",
		[1542] = "",
		[1550] = "",
		[1551] = "",
		[1552] = "",
	},
	[1542] = {
		[1531] = "",
		[1532] = "",
		[1533] = "",
		[1541] = "",
		[1543] = "",
		[1551] = "",
		[1552] = "",
		[1553] = "",
	},
	[1543] = {
		[1532] = "",
		[1533] = "",
		[1534] = "",
		[1542] = "",
		[1544] = "",
		[1552] = "",
		[1553] = "",
		[1554] = "",
	},
	[1544] = {
		[1533] = "",
		[1534] = "",
		[1543] = "",
		[1545] = "",
		[1553] = "",
		[1554] = "",
		[1555] = "",
	},
	[1545] = {
		[1534] = "",
		[1544] = "",
		[1554] = "",
		[1555] = "",
	},
	[1546] = {
		[1536] = "",
		[1537] = "",
		[1547] = "",
		[1556] = "",
		[1557] = "",
	},
	[1547] = {
		[1536] = "",
		[1537] = "",
		[1538] = "",
		[1546] = "",
		[1548] = "",
		[1556] = "",
		[1557] = "",
		[1558] = "",
	},
	[1548] = {
		[1537] = "",
		[1538] = "",
		[1539] = "",
		[1547] = "",
		[1549] = "",
		[1557] = "",
		[1558] = "",
		[1559] = "",
	},
	[1549] = {
		[1538] = "",
		[1539] = "",
		[1540] = "",
		[1548] = "",
		[1550] = "",
		[1558] = "",
		[1559] = "",
		[1560] = "",
	},
	[1550] = {
		[1539] = "",
		[1540] = "",
		[1541] = "",
		[1549] = "",
		[1551] = "",
		[1559] = "",
		[1560] = "",
		[1561] = "",
	},
	[1551] = {
		[1540] = "",
		[1541] = "",
		[1542] = "",
		[1550] = "",
		[1552] = "",
		[1560] = "",
		[1561] = "",
		[1562] = "",
	},
	[1552] = {
		[1541] = "",
		[1542] = "",
		[1543] = "",
		[1551] = "",
		[1553] = "",
		[1561] = "",
		[1562] = "",
		[1563] = "",
	},
	[1553] = {
		[1542] = "",
		[1543] = "",
		[1544] = "",
		[1552] = "",
		[1554] = "",
		[1562] = "",
		[1563] = "",
		[1564] = "",
	},
	[1554] = {
		[1543] = "",
		[1544] = "",
		[1545] = "",
		[1553] = "",
		[1555] = "",
		[1563] = "",
		[1564] = "",
		[1565] = "",
	},
	[1555] = {
		[1544] = "",
		[1545] = "",
		[1554] = "",
		[1564] = "",
		[1565] = "",
	},
	[1556] = {
		[410] = "",
		[411] = "",
		[423] = "",
		[1546] = "",
		[1547] = "",
		[1557] = "",
		[3195] = "",
	},
	[1557] = {
		[411] = "",
		[1546] = "",
		[1547] = "",
		[1548] = "",
		[1556] = "",
		[1558] = "",
		[3195] = "",
	},
	[1558] = {
		[1547] = "",
		[1548] = "",
		[1549] = "",
		[1557] = "",
		[1559] = "",
	},
	[1559] = {
		[1548] = "",
		[1549] = "",
		[1550] = "",
		[1558] = "",
		[1560] = "",
	},
	[1560] = {
		[1549] = "",
		[1550] = "",
		[1551] = "",
		[1559] = "",
		[1561] = "",
	},
	[1561] = {
		[1550] = "",
		[1551] = "",
		[1552] = "",
		[1560] = "",
		[1562] = "",
	},
	[1562] = {
		[1551] = "",
		[1552] = "",
		[1553] = "",
		[1561] = "",
		[1563] = "",
	},
	[1563] = {
		[1552] = "",
		[1553] = "",
		[1554] = "",
		[1562] = "",
		[1564] = "",
	},
	[1564] = {
		[1553] = "",
		[1554] = "",
		[1555] = "",
		[1563] = "",
		[1565] = "",
	},
	[1565] = {
		[1554] = "",
		[1555] = "",
		[1564] = "",
	},
	[1566] = {
		[1567] = "",
		[1569] = "",
		[1570] = "",
	},
	[1567] = {
		[1566] = "",
		[1568] = "",
		[1569] = "",
		[1570] = "",
		[1571] = "",
	},
	[1568] = {
		[1567] = "",
		[1570] = "",
		[1571] = "",
	},
	[1569] = {
		[1566] = "",
		[1567] = "",
		[1570] = "",
		[1573] = "",
		[3145] = "",
	},
	[1570] = {
		[1566] = "",
		[1567] = "",
		[1568] = "",
		[1569] = "",
		[1571] = "",
		[1573] = "",
		[1574] = "",
	},
	[1571] = {
		[1567] = "",
		[1568] = "",
		[1570] = "",
		[1573] = "",
		[1574] = "",
	},
	[1573] = {
		[1569] = "",
		[1570] = "",
		[1571] = "",
		[1574] = "",
		[1576] = "",
		[1577] = "",
		[3145] = "",
	},
	[1574] = {
		[1570] = "",
		[1571] = "",
		[1573] = "",
		[1576] = "",
		[1577] = "",
	},
	[1576] = {
		[1573] = "",
		[1574] = "",
		[1577] = "",
		[1580] = "",
		[3145] = "",
		[3146] = "",
		[3149] = "Jump",
	},
	[1577] = {
		[1573] = "",
		[1574] = "",
		[1576] = "",
		[1580] = "",
	},
	[1580] = {
		[1576] = "",
		[1577] = "",
		[1583] = "",
		[3146] = "",
	},
	[1583] = {
		[1580] = "",
		[1585] = "",
		[1586] = "",
		[3144] = "",
		[3146] = "",
		[3151] = "Jump",
	},
	[1585] = {
		[1583] = "",
		[1586] = "",
		[1587] = "",
		[1588] = "",
		[1589] = "",
		[3143] = "",
		[3144] = "",
	},
	[1586] = {
		[410] = "",
		[1583] = "",
		[1585] = "",
		[1588] = "",
		[1589] = "",
	},
	[1587] = {
		[407] = "",
		[408] = "",
		[409] = "",
		[1585] = "",
		[1588] = "",
		[3143] = "",
	},
	[1588] = {
		[408] = "",
		[409] = "",
		[410] = "",
		[1585] = "",
		[1586] = "",
		[1587] = "",
		[1589] = "",
	},
	[1589] = {
		[409] = "",
		[410] = "",
		[411] = "",
		[1585] = "",
		[1586] = "",
		[1588] = "",
	},
	[1590] = {
		[1591] = "",
		[1592] = "",
		[1593] = "",
	},
	[1591] = {
		[1566] = "",
		[1590] = "",
		[1592] = "",
		[1593] = "",
	},
	[1592] = {
		[1590] = "",
		[1591] = "",
		[1593] = "",
		[1594] = "",
		[1595] = "",
	},
	[1593] = {
		[1569] = "",
		[1590] = "",
		[1591] = "",
		[1592] = "",
		[1594] = "",
		[1595] = "",
	},
	[1594] = {
		[1592] = "",
		[1593] = "",
		[1595] = "",
		[1596] = "",
		[1597] = "",
	},
	[1595] = {
		[1592] = "",
		[1593] = "",
		[1594] = "",
		[1596] = "",
		[1597] = "",
	},
	[1596] = {
		[1594] = "",
		[1595] = "",
		[1597] = "",
		[1598] = "",
		[1599] = "",
	},
	[1597] = {
		[1594] = "",
		[1595] = "",
		[1596] = "",
		[1598] = "",
		[1599] = "",
		[3150] = "",
	},
	[1598] = {
		[1596] = "",
		[1597] = "",
		[1599] = "",
		[1600] = "",
		[1601] = "",
	},
	[1599] = {
		[1596] = "",
		[1597] = "",
		[1598] = "",
		[1600] = "",
		[1601] = "",
		[3149] = "",
	},
	[1600] = {
		[1598] = "",
		[1599] = "",
		[1601] = "",
		[1602] = "",
		[1603] = "",
		[1614] = "",
	},
	[1601] = {
		[1598] = "",
		[1599] = "",
		[1600] = "",
		[1602] = "",
		[1603] = "",
		[3148] = "",
	},
	[1602] = {
		[1600] = "",
		[1601] = "",
		[1603] = "",
		[1604] = "",
		[1605] = "",
		[1613] = "",
		[1614] = "",
		[1623] = "",
		[3147] = "",
	},
	[1603] = {
		[1600] = "",
		[1601] = "",
		[1602] = "",
		[1604] = "",
		[1605] = "",
		[1614] = "",
	},
	[1604] = {
		[406] = "",
		[407] = "",
		[1602] = "",
		[1603] = "",
		[1605] = "",
		[1614] = "",
		[1622] = "",
		[1623] = "",
	},
	[1605] = {
		[407] = "",
		[408] = "",
		[1587] = "",
		[1602] = "",
		[1603] = "",
		[1604] = "",
		[1623] = "",
	},
	[1606] = {
		[1607] = "",
		[1615] = "",
		[1616] = "",
		[3157] = "",
		[3158] = "",
	},
	[1607] = {
		[1606] = "",
		[1608] = "",
		[1615] = "",
		[1616] = "",
		[1617] = "",
		[3157] = "",
		[3158] = "",
	},
	[1608] = {
		[1607] = "",
		[1609] = "",
		[1616] = "",
		[1617] = "",
		[1618] = "",
		[3152] = "",
		[3154] = "",
		[3157] = "",
		[3158] = "",
	},
	[1609] = {
		[1608] = "",
		[1610] = "",
		[1617] = "",
		[1618] = "",
		[1619] = "",
		[3152] = "",
		[3154] = "",
		[3155] = "",
		[3158] = "",
	},
	[1610] = {
		[1609] = "",
		[1611] = "",
		[1618] = "",
		[1619] = "",
		[1620] = "",
	},
	[1611] = {
		[1610] = "",
		[1612] = "",
		[1619] = "",
		[1620] = "",
		[1621] = "",
	},
	[1612] = {
		[1611] = "",
		[1613] = "",
		[1620] = "",
		[1621] = "",
		[1622] = "",
	},
	[1613] = {
		[1602] = "",
		[1612] = "",
		[1614] = "",
		[1621] = "",
		[1622] = "",
		[1623] = "",
	},
	[1614] = {
		[1600] = "",
		[1602] = "",
		[1603] = "",
		[1604] = "",
		[1613] = "",
		[1622] = "",
		[1623] = "",
	},
	[1615] = {
		[1483] = "",
		[1484] = "",
		[1606] = "",
		[1607] = "",
		[1616] = "",
	},
	[1616] = {
		[1484] = "",
		[1485] = "",
		[1606] = "",
		[1607] = "",
		[1608] = "",
		[1615] = "",
		[1617] = "",
	},
	[1617] = {
		[400] = "",
		[1485] = "",
		[1607] = "",
		[1608] = "",
		[1609] = "",
		[1616] = "",
		[1618] = "",
	},
	[1618] = {
		[400] = "",
		[401] = "",
		[1608] = "",
		[1609] = "",
		[1610] = "",
		[1617] = "",
		[1619] = "",
	},
	[1619] = {
		[401] = "",
		[402] = "",
		[1609] = "",
		[1610] = "",
		[1611] = "",
		[1618] = "",
		[1620] = "",
	},
	[1620] = {
		[402] = "",
		[403] = "",
		[1610] = "",
		[1611] = "",
		[1612] = "",
		[1619] = "",
		[1621] = "",
	},
	[1621] = {
		[403] = "",
		[404] = "",
		[1611] = "",
		[1612] = "",
		[1613] = "",
		[1620] = "",
		[1622] = "",
	},
	[1622] = {
		[404] = "",
		[405] = "",
		[1604] = "",
		[1612] = "",
		[1613] = "",
		[1614] = "",
		[1621] = "",
		[1623] = "",
	},
	[1623] = {
		[405] = "",
		[406] = "",
		[1602] = "",
		[1604] = "",
		[1605] = "",
		[1613] = "",
		[1614] = "",
		[1622] = "",
	},
	[1624] = {
		[1625] = "",
		[1628] = "",
		[1629] = "",
	},
	[1625] = {
		[1624] = "",
		[1626] = "",
		[1628] = "",
		[1629] = "",
		[1630] = "",
	},
	[1626] = {
		[1625] = "",
		[1627] = "",
		[1629] = "",
		[1630] = "",
		[1631] = "",
	},
	[1627] = {
		[1626] = "",
		[1630] = "",
		[1631] = "",
		[1636] = "Jump",
		[1641] = "",
	},
	[1628] = {
		[1624] = "",
		[1625] = "",
		[1629] = "",
		[1632] = "",
		[1633] = "",
	},
	[1629] = {
		[1624] = "",
		[1625] = "",
		[1626] = "",
		[1628] = "",
		[1630] = "",
		[1632] = "",
		[1633] = "",
		[1634] = "",
	},
	[1630] = {
		[1625] = "",
		[1626] = "",
		[1627] = "",
		[1629] = "",
		[1631] = "",
		[1633] = "",
		[1634] = "",
		[1635] = "",
	},
	[1631] = {
		[1626] = "",
		[1627] = "",
		[1630] = "",
		[1634] = "",
		[1635] = "",
		[1636] = "",
		[1641] = "Jump",
		[1646] = "",
	},
	[1632] = {
		[1628] = "",
		[1629] = "",
		[1633] = "",
		[3159] = "",
		[3160] = "",
		[3163] = "",
	},
	[1633] = {
		[1628] = "",
		[1629] = "",
		[1630] = "",
		[1632] = "",
		[1634] = "",
		[3163] = "",
	},
	[1634] = {
		[1629] = "",
		[1630] = "",
		[1631] = "",
		[1633] = "",
		[1635] = "",
		[3155] = "",
		[3163] = "",
		[3164] = "",
	},
	[1635] = {
		[1630] = "",
		[1631] = "",
		[1634] = "",
		[1641] = "",
		[1646] = "Jump",
		[1651] = "",
		[3164] = "",
	},
	[1636] = {
		[1627] = "",
		[1631] = "",
		[1637] = "",
		[1641] = "",
	},
	[1637] = {
		[1636] = "",
		[1638] = "",
		[1641] = "",
	},
	[1638] = {
		[1637] = "",
		[1639] = "",
		[1644] = "",
	},
	[1639] = {
		[1638] = "",
		[1640] = "",
		[1644] = "",
		[1645] = "",
	},
	[1640] = {
		[1590] = "",
		[1592] = "",
		[1639] = "",
		[1644] = "",
		[1645] = "",
	},
	[1641] = {
		[1627] = "",
		[1631] = "",
		[1635] = "",
		[1636] = "",
		[1637] = "",
		[1646] = "",
	},
	[1644] = {
		[1638] = "",
		[1639] = "",
		[1640] = "",
		[1645] = "",
		[1649] = "",
		[1650] = "",
	},
	[1645] = {
		[1592] = "",
		[1594] = "",
		[1639] = "",
		[1640] = "",
		[1644] = "",
		[1649] = "",
		[1650] = "",
	},
	[1646] = {
		[1631] = "",
		[1635] = "",
		[1641] = "",
		[1651] = "",
		[1652] = "",
		[3165] = "",
	},
	[1649] = {
		[1644] = "",
		[1645] = "",
		[1650] = "",
		[1655] = "",
	},
	[1650] = {
		[1594] = "",
		[1596] = "",
		[1644] = "",
		[1645] = "",
		[1649] = "",
		[1655] = "",
	},
	[1651] = {
		[1635] = "",
		[1646] = "",
		[1652] = "",
		[1656] = "",
		[1657] = "",
		[3165] = "",
		[3166] = "",
	},
	[1652] = {
		[1646] = "",
		[1651] = "",
		[1656] = "",
		[1657] = "",
		[1658] = "",
	},
	[1655] = {
		[1596] = "",
		[1598] = "",
		[1649] = "",
		[1650] = "",
		[1659] = "",
		[1660] = "",
	},
	[1656] = {
		[1651] = "",
		[1652] = "",
		[1657] = "",
		[1661] = "",
		[1662] = "",
		[3165] = "",
		[3166] = "",
	},
	[1657] = {
		[1651] = "",
		[1652] = "",
		[1656] = "",
		[1658] = "",
		[1661] = "",
		[1662] = "",
		[1663] = "",
	},
	[1658] = {
		[1652] = "",
		[1657] = "",
		[1659] = "",
		[1662] = "",
		[1663] = "",
		[1664] = "",
	},
	[1659] = {
		[1655] = "",
		[1658] = "",
		[1660] = "",
		[1663] = "",
		[1664] = "",
		[1665] = "",
	},
	[1660] = {
		[1598] = "",
		[1600] = "",
		[1655] = "",
		[1659] = "",
		[1664] = "",
		[1665] = "",
	},
	[1661] = {
		[1610] = "",
		[1611] = "",
		[1656] = "",
		[1657] = "",
		[1662] = "",
		[3166] = "",
	},
	[1662] = {
		[1611] = "",
		[1612] = "",
		[1656] = "",
		[1657] = "",
		[1658] = "",
		[1661] = "",
		[1663] = "",
	},
	[1663] = {
		[1612] = "",
		[1613] = "",
		[1657] = "",
		[1658] = "",
		[1659] = "",
		[1662] = "",
		[1664] = "",
	},
	[1664] = {
		[1613] = "",
		[1614] = "",
		[1658] = "",
		[1659] = "",
		[1660] = "",
		[1663] = "",
		[1665] = "",
	},
	[1665] = {
		[1600] = "",
		[1602] = "",
		[1614] = "",
		[1659] = "",
		[1660] = "",
		[1664] = "",
	},
	[1667] = {
		[1668] = "",
		[1671] = "",
	},
	[1668] = {
		[1667] = "",
		[1669] = "",
	},
	[1669] = {
		[1668] = "",
		[1675] = "",
	},
	[1671] = {
		[1667] = "",
		[1676] = "",
	},
	[1675] = {
		[1669] = "",
		[1680] = "",
	},
	[1676] = {
		[1671] = "",
		[1681] = "",
		[1682] = "",
	},
	[1680] = {
		[1675] = "",
		[1684] = "",
		[1685] = "",
	},
	[1681] = {
		[1676] = "",
		[1682] = "",
		[1686] = "",
		[1687] = "",
	},
	[1682] = {
		[1676] = "",
		[1681] = "",
		[1683] = "",
		[1686] = "",
		[1687] = "",
		[1688] = "",
	},
	[1683] = {
		[1682] = "",
		[1684] = "",
		[1687] = "",
		[1688] = "",
		[1689] = "",
	},
	[1684] = {
		[1680] = "",
		[1683] = "",
		[1685] = "",
		[1688] = "",
		[1689] = "",
		[1690] = "",
	},
	[1685] = {
		[1680] = "",
		[1684] = "",
		[1689] = "",
		[1690] = "",
	},
	[1686] = {
		[1681] = "",
		[1682] = "",
		[1687] = "",
		[1691] = "",
		[1692] = "",
	},
	[1687] = {
		[1681] = "",
		[1682] = "",
		[1683] = "",
		[1686] = "",
		[1688] = "",
		[1691] = "",
		[1692] = "",
		[1693] = "",
	},
	[1688] = {
		[1682] = "",
		[1683] = "",
		[1684] = "",
		[1687] = "",
		[1689] = "",
		[1692] = "",
		[1693] = "",
		[1694] = "",
	},
	[1689] = {
		[1683] = "",
		[1684] = "",
		[1685] = "",
		[1688] = "",
		[1690] = "",
		[1693] = "",
		[1694] = "",
		[1695] = "",
	},
	[1690] = {
		[1684] = "",
		[1685] = "",
		[1689] = "",
		[1694] = "",
		[1695] = "",
	},
	[1691] = {
		[1686] = "",
		[1687] = "",
		[1692] = "",
		[3193] = "",
	},
	[1692] = {
		[1686] = "",
		[1687] = "",
		[1688] = "",
		[1691] = "",
		[1693] = "",
		[3193] = "",
		[3194] = "",
	},
	[1693] = {
		[1687] = "",
		[1688] = "",
		[1689] = "",
		[1692] = "",
		[1694] = "",
		[3193] = "",
		[3194] = "",
	},
	[1694] = {
		[1688] = "",
		[1689] = "",
		[1690] = "",
		[1693] = "",
		[1695] = "",
		[3194] = "",
	},
	[1695] = {
		[1689] = "",
		[1690] = "",
		[1694] = "",
		[3194] = "",
	},
	[1696] = {
		[1697] = "",
		[1703] = "",
		[1704] = "",
	},
	[1697] = {
		[1696] = "",
		[1698] = "",
		[1703] = "",
		[1704] = "",
		[1705] = "",
	},
	[1698] = {
		[1697] = "",
		[1699] = "",
		[1704] = "",
		[1705] = "",
		[1706] = "",
	},
	[1699] = {
		[1698] = "",
		[1700] = "",
		[1705] = "",
		[1706] = "",
		[1707] = "",
	},
	[1700] = {
		[1699] = "",
		[1701] = "",
		[1706] = "",
		[1707] = "",
		[1708] = "",
	},
	[1701] = {
		[1700] = "",
		[1702] = "",
		[1707] = "",
		[1708] = "",
		[1709] = "",
	},
	[1702] = {
		[1701] = "",
		[1708] = "",
		[1709] = "",
	},
	[1703] = {
		[1696] = "",
		[1697] = "",
		[1704] = "",
		[1710] = "",
		[1711] = "",
	},
	[1704] = {
		[1696] = "",
		[1697] = "",
		[1698] = "",
		[1703] = "",
		[1705] = "",
		[1710] = "",
		[1711] = "",
		[1712] = "",
	},
	[1705] = {
		[1697] = "",
		[1698] = "",
		[1699] = "",
		[1704] = "",
		[1706] = "",
		[1711] = "",
		[1712] = "",
		[1713] = "",
	},
	[1706] = {
		[1698] = "",
		[1699] = "",
		[1700] = "",
		[1705] = "",
		[1707] = "",
		[1712] = "",
		[1713] = "",
		[1714] = "",
	},
	[1707] = {
		[1699] = "",
		[1700] = "",
		[1701] = "",
		[1706] = "",
		[1708] = "",
		[1713] = "",
		[1714] = "",
		[1715] = "",
	},
	[1708] = {
		[1700] = "",
		[1701] = "",
		[1702] = "",
		[1707] = "",
		[1709] = "",
		[1714] = "",
		[1715] = "",
		[1716] = "",
	},
	[1709] = {
		[1701] = "",
		[1702] = "",
		[1708] = "",
		[1715] = "",
		[1716] = "",
		[2998] = "",
	},
	[1710] = {
		[1703] = "",
		[1704] = "",
		[1711] = "",
		[1717] = "",
		[1718] = "",
	},
	[1711] = {
		[1703] = "",
		[1704] = "",
		[1705] = "",
		[1710] = "",
		[1712] = "",
		[1717] = "",
		[1718] = "",
		[1719] = "",
	},
	[1712] = {
		[1704] = "",
		[1705] = "",
		[1706] = "",
		[1711] = "",
		[1713] = "",
		[1718] = "",
		[1719] = "",
		[1720] = "",
	},
	[1713] = {
		[1705] = "",
		[1706] = "",
		[1707] = "",
		[1712] = "",
		[1714] = "",
		[1719] = "",
		[1720] = "",
		[1721] = "",
	},
	[1714] = {
		[1706] = "",
		[1707] = "",
		[1708] = "",
		[1713] = "",
		[1715] = "",
		[1720] = "",
		[1721] = "",
		[1722] = "",
	},
	[1715] = {
		[1707] = "",
		[1708] = "",
		[1709] = "",
		[1714] = "",
		[1716] = "",
		[1721] = "",
		[1722] = "",
		[1723] = "",
	},
	[1716] = {
		[1708] = "",
		[1709] = "",
		[1715] = "",
		[1722] = "",
		[1723] = "",
		[2998] = "",
		[2999] = "",
	},
	[1717] = {
		[1710] = "",
		[1711] = "",
		[1718] = "",
		[1724] = "",
		[1725] = "",
	},
	[1718] = {
		[1710] = "",
		[1711] = "",
		[1712] = "",
		[1717] = "",
		[1719] = "",
		[1724] = "",
		[1725] = "",
		[1726] = "",
	},
	[1719] = {
		[1711] = "",
		[1712] = "",
		[1713] = "",
		[1718] = "",
		[1720] = "",
		[1725] = "",
		[1726] = "",
		[1727] = "",
	},
	[1720] = {
		[1712] = "",
		[1713] = "",
		[1714] = "",
		[1719] = "",
		[1721] = "",
		[1726] = "",
		[1727] = "",
		[1728] = "",
	},
	[1721] = {
		[1713] = "",
		[1714] = "",
		[1715] = "",
		[1720] = "",
		[1722] = "",
		[1727] = "",
		[1728] = "",
		[1729] = "",
	},
	[1722] = {
		[1714] = "",
		[1715] = "",
		[1716] = "",
		[1721] = "",
		[1723] = "",
		[1728] = "",
		[1729] = "",
		[1730] = "",
	},
	[1723] = {
		[1715] = "",
		[1716] = "",
		[1722] = "",
		[1729] = "",
		[1730] = "",
		[2998] = "",
		[2999] = "",
		[3000] = "",
	},
	[1724] = {
		[1717] = "",
		[1718] = "",
		[1725] = "",
		[1731] = "",
		[1732] = "",
	},
	[1725] = {
		[1717] = "",
		[1718] = "",
		[1719] = "",
		[1724] = "",
		[1726] = "",
		[1731] = "",
		[1732] = "",
		[1733] = "",
	},
	[1726] = {
		[1718] = "",
		[1719] = "",
		[1720] = "",
		[1725] = "",
		[1727] = "",
		[1732] = "",
		[1733] = "",
		[1734] = "",
	},
	[1727] = {
		[1719] = "",
		[1720] = "",
		[1721] = "",
		[1726] = "",
		[1728] = "",
		[1733] = "",
		[1734] = "",
		[1735] = "",
	},
	[1728] = {
		[1720] = "",
		[1721] = "",
		[1722] = "",
		[1727] = "",
		[1729] = "",
		[1734] = "",
		[1735] = "",
		[1736] = "",
	},
	[1729] = {
		[1721] = "",
		[1722] = "",
		[1723] = "",
		[1728] = "",
		[1730] = "",
		[1735] = "",
		[1736] = "",
		[1737] = "",
	},
	[1730] = {
		[1722] = "",
		[1723] = "",
		[1729] = "",
		[1736] = "",
		[1737] = "",
		[2999] = "",
		[3000] = "",
		[3001] = "",
	},
	[1731] = {
		[1724] = "",
		[1725] = "",
		[1732] = "",
		[1738] = "",
		[1739] = "",
	},
	[1732] = {
		[1724] = "",
		[1725] = "",
		[1726] = "",
		[1731] = "",
		[1733] = "",
		[1738] = "",
		[1739] = "",
		[1740] = "",
	},
	[1733] = {
		[1725] = "",
		[1726] = "",
		[1727] = "",
		[1732] = "",
		[1734] = "",
		[1739] = "",
		[1740] = "",
		[1741] = "",
	},
	[1734] = {
		[1726] = "",
		[1727] = "",
		[1728] = "",
		[1733] = "",
		[1735] = "",
		[1740] = "",
		[1741] = "",
		[1742] = "",
	},
	[1735] = {
		[1727] = "",
		[1728] = "",
		[1729] = "",
		[1734] = "",
		[1736] = "",
		[1741] = "",
		[1742] = "",
		[1743] = "",
	},
	[1736] = {
		[1728] = "",
		[1729] = "",
		[1730] = "",
		[1735] = "",
		[1737] = "",
		[1742] = "",
		[1743] = "",
		[1744] = "",
	},
	[1737] = {
		[1729] = "",
		[1730] = "",
		[1736] = "",
		[1743] = "",
		[1744] = "",
		[3000] = "",
		[3001] = "",
		[3002] = "",
	},
	[1738] = {
		[1731] = "",
		[1732] = "",
		[1739] = "",
		[1745] = "",
		[1746] = "",
	},
	[1739] = {
		[1731] = "",
		[1732] = "",
		[1733] = "",
		[1738] = "",
		[1740] = "",
		[1745] = "",
		[1746] = "",
		[1747] = "",
	},
	[1740] = {
		[1732] = "",
		[1733] = "",
		[1734] = "",
		[1739] = "",
		[1741] = "",
		[1746] = "",
		[1747] = "",
		[1748] = "",
	},
	[1741] = {
		[1733] = "",
		[1734] = "",
		[1735] = "",
		[1740] = "",
		[1742] = "",
		[1747] = "",
		[1748] = "",
		[1749] = "",
	},
	[1742] = {
		[1734] = "",
		[1735] = "",
		[1736] = "",
		[1741] = "",
		[1743] = "",
		[1748] = "",
		[1749] = "",
		[1750] = "",
	},
	[1743] = {
		[1735] = "",
		[1736] = "",
		[1737] = "",
		[1742] = "",
		[1744] = "",
		[1749] = "",
		[1750] = "",
		[1751] = "",
	},
	[1744] = {
		[1736] = "",
		[1737] = "",
		[1743] = "",
		[1750] = "",
		[1751] = "",
		[3001] = "",
		[3002] = "",
		[3003] = "",
	},
	[1745] = {
		[1738] = "",
		[1739] = "",
		[1746] = "",
		[1752] = "",
		[1753] = "",
	},
	[1746] = {
		[1738] = "",
		[1739] = "",
		[1740] = "",
		[1745] = "",
		[1747] = "",
		[1752] = "",
		[1753] = "",
		[1754] = "",
	},
	[1747] = {
		[1739] = "",
		[1740] = "",
		[1741] = "",
		[1746] = "",
		[1748] = "",
		[1753] = "",
		[1754] = "",
		[1755] = "",
	},
	[1748] = {
		[1740] = "",
		[1741] = "",
		[1742] = "",
		[1747] = "",
		[1749] = "",
		[1754] = "",
		[1755] = "",
		[1756] = "",
	},
	[1749] = {
		[1741] = "",
		[1742] = "",
		[1743] = "",
		[1748] = "",
		[1750] = "",
		[1755] = "",
		[1756] = "",
		[1757] = "",
	},
	[1750] = {
		[1742] = "",
		[1743] = "",
		[1744] = "",
		[1749] = "",
		[1751] = "",
		[1756] = "",
		[1757] = "",
		[1758] = "",
	},
	[1751] = {
		[1743] = "",
		[1744] = "",
		[1750] = "",
		[1757] = "",
		[1758] = "",
		[3002] = "",
		[3003] = "",
		[3004] = "",
	},
	[1752] = {
		[1745] = "",
		[1746] = "",
		[1753] = "",
		[1759] = "",
		[1760] = "",
	},
	[1753] = {
		[1745] = "",
		[1746] = "",
		[1747] = "",
		[1752] = "",
		[1754] = "",
		[1759] = "",
		[1760] = "",
		[1761] = "",
	},
	[1754] = {
		[1746] = "",
		[1747] = "",
		[1748] = "",
		[1753] = "",
		[1755] = "",
		[1760] = "",
		[1761] = "",
		[1762] = "",
	},
	[1755] = {
		[1747] = "",
		[1748] = "",
		[1749] = "",
		[1754] = "",
		[1756] = "",
		[1761] = "",
		[1762] = "",
		[1763] = "",
	},
	[1756] = {
		[1748] = "",
		[1749] = "",
		[1750] = "",
		[1755] = "",
		[1757] = "",
		[1762] = "",
		[1763] = "",
		[1764] = "",
	},
	[1757] = {
		[1749] = "",
		[1750] = "",
		[1751] = "",
		[1756] = "",
		[1758] = "",
		[1763] = "",
		[1764] = "",
		[1765] = "",
	},
	[1758] = {
		[1750] = "",
		[1751] = "",
		[1757] = "",
		[1764] = "",
		[1765] = "",
		[3003] = "",
		[3004] = "",
		[3005] = "",
	},
	[1759] = {
		[1752] = "",
		[1753] = "",
		[1760] = "",
	},
	[1760] = {
		[1752] = "",
		[1753] = "",
		[1754] = "",
		[1759] = "",
		[1761] = "",
	},
	[1761] = {
		[1753] = "",
		[1754] = "",
		[1755] = "",
		[1760] = "",
		[1762] = "",
	},
	[1762] = {
		[1754] = "",
		[1755] = "",
		[1756] = "",
		[1761] = "",
		[1763] = "",
		[3081] = "",
	},
	[1763] = {
		[1755] = "",
		[1756] = "",
		[1757] = "",
		[1762] = "",
		[1764] = "",
		[3080] = "",
		[3081] = "",
	},
	[1764] = {
		[1756] = "",
		[1757] = "",
		[1758] = "",
		[1763] = "",
		[1765] = "",
		[3080] = "",
	},
	[1765] = {
		[1757] = "",
		[1758] = "",
		[1764] = "",
		[3004] = "",
		[3005] = "",
	},
	[1766] = {
		[1767] = "",
		[1771] = "",
		[1772] = "",
	},
	[1767] = {
		[1766] = "",
		[1768] = "",
		[1771] = "",
		[1772] = "",
		[1773] = "",
	},
	[1768] = {
		[1767] = "",
		[1769] = "",
		[1772] = "",
		[1773] = "",
		[1774] = "",
	},
	[1769] = {
		[1768] = "",
		[1770] = "",
		[1773] = "",
		[1774] = "",
		[1775] = "",
	},
	[1770] = {
		[1769] = "",
		[1774] = "",
		[1775] = "",
		[2997] = "",
	},
	[1771] = {
		[1766] = "",
		[1767] = "",
		[1772] = "",
		[1776] = "",
		[1777] = "",
	},
	[1772] = {
		[1766] = "",
		[1767] = "",
		[1768] = "",
		[1771] = "",
		[1773] = "",
		[1776] = "",
		[1777] = "",
		[1778] = "",
	},
	[1773] = {
		[1767] = "",
		[1768] = "",
		[1769] = "",
		[1772] = "",
		[1774] = "",
		[1777] = "",
		[1778] = "",
		[1779] = "",
	},
	[1774] = {
		[1768] = "",
		[1769] = "",
		[1770] = "",
		[1773] = "",
		[1775] = "",
		[1778] = "",
		[1779] = "",
		[1780] = "",
	},
	[1775] = {
		[1769] = "",
		[1770] = "",
		[1774] = "",
		[1779] = "",
		[1780] = "",
		[2996] = "",
		[2997] = "",
	},
	[1776] = {
		[1771] = "",
		[1772] = "",
		[1777] = "",
		[1781] = "",
		[1782] = "",
	},
	[1777] = {
		[1771] = "",
		[1772] = "",
		[1773] = "",
		[1776] = "",
		[1778] = "",
		[1781] = "",
		[1782] = "",
		[1783] = "",
	},
	[1778] = {
		[1772] = "",
		[1773] = "",
		[1774] = "",
		[1777] = "",
		[1779] = "",
		[1782] = "",
		[1783] = "",
		[1784] = "",
	},
	[1779] = {
		[1773] = "",
		[1774] = "",
		[1775] = "",
		[1778] = "",
		[1780] = "",
		[1783] = "",
		[1784] = "",
		[1785] = "",
	},
	[1780] = {
		[1774] = "",
		[1775] = "",
		[1779] = "",
		[1784] = "",
		[1785] = "",
		[2996] = "",
		[2997] = "",
	},
	[1781] = {
		[1776] = "",
		[1777] = "",
		[1782] = "",
		[1786] = "",
		[1787] = "",
		[2995] = "",
	},
	[1782] = {
		[1776] = "",
		[1777] = "",
		[1778] = "",
		[1781] = "",
		[1783] = "",
		[1786] = "",
		[1787] = "",
		[1788] = "",
	},
	[1783] = {
		[1777] = "",
		[1778] = "",
		[1779] = "",
		[1782] = "",
		[1784] = "",
		[1787] = "",
		[1788] = "",
		[1789] = "",
	},
	[1784] = {
		[1778] = "",
		[1779] = "",
		[1780] = "",
		[1783] = "",
		[1785] = "",
		[1788] = "",
		[1789] = "",
		[1790] = "",
	},
	[1785] = {
		[1779] = "",
		[1780] = "",
		[1784] = "",
		[1789] = "",
		[1790] = "",
		[2996] = "",
		[2997] = "",
		[3681] = "",
	},
	[1786] = {
		[1781] = "",
		[1782] = "",
		[1787] = "",
	},
	[1787] = {
		[1781] = "",
		[1782] = "",
		[1783] = "",
		[1786] = "",
		[1788] = "",
		[1792] = "",
		[1793] = "",
	},
	[1788] = {
		[1782] = "",
		[1783] = "",
		[1784] = "",
		[1787] = "",
		[1789] = "",
		[1792] = "",
		[1793] = "",
		[1794] = "",
	},
	[1789] = {
		[1783] = "",
		[1784] = "",
		[1785] = "",
		[1788] = "",
		[1790] = "",
		[1793] = "",
		[1794] = "",
		[1795] = "",
	},
	[1790] = {
		[1784] = "",
		[1785] = "",
		[1789] = "",
		[1794] = "",
		[1795] = "",
		[3681] = "",
	},
	[1792] = {
		[1787] = "",
		[1788] = "",
		[1793] = "",
		[1797] = "",
		[1798] = "",
	},
	[1793] = {
		[1787] = "",
		[1788] = "",
		[1789] = "",
		[1792] = "",
		[1794] = "",
		[1797] = "",
		[1798] = "",
		[1799] = "",
	},
	[1794] = {
		[1788] = "",
		[1789] = "",
		[1790] = "",
		[1793] = "",
		[1795] = "",
		[1798] = "",
		[1799] = "",
		[1800] = "",
	},
	[1795] = {
		[1789] = "",
		[1790] = "",
		[1794] = "",
		[1799] = "",
		[1800] = "",
	},
	[1797] = {
		[1792] = "",
		[1793] = "",
		[1798] = "",
		[1801] = "",
		[1802] = "",
		[1803] = "",
	},
	[1798] = {
		[1792] = "",
		[1793] = "",
		[1794] = "",
		[1797] = "",
		[1799] = "",
		[1802] = "",
		[1803] = "",
		[1804] = "",
	},
	[1799] = {
		[1793] = "",
		[1794] = "",
		[1795] = "",
		[1798] = "",
		[1800] = "",
		[1803] = "",
		[1804] = "",
		[1805] = "",
	},
	[1800] = {
		[1794] = "",
		[1795] = "",
		[1799] = "",
		[1804] = "",
		[1805] = "",
		[2921] = "",
	},
	[1801] = {
		[1797] = "",
		[1802] = "",
		[1806] = "",
		[1807] = "",
		[2998] = "",
		[2999] = "",
	},
	[1802] = {
		[1797] = "",
		[1798] = "",
		[1801] = "",
		[1803] = "",
		[1806] = "",
		[1807] = "",
		[1808] = "",
	},
	[1803] = {
		[1797] = "",
		[1798] = "",
		[1799] = "",
		[1802] = "",
		[1804] = "",
		[1807] = "",
		[1808] = "",
		[1809] = "",
	},
	[1804] = {
		[1798] = "",
		[1799] = "",
		[1800] = "",
		[1803] = "",
		[1805] = "",
		[1808] = "",
		[1809] = "",
		[1810] = "",
	},
	[1805] = {
		[1799] = "",
		[1800] = "",
		[1804] = "",
		[1809] = "",
		[1810] = "",
		[2920] = "",
		[2921] = "",
	},
	[1806] = {
		[1801] = "",
		[1802] = "",
		[1807] = "",
		[1811] = "",
		[1812] = "",
		[2998] = "",
		[2999] = "",
		[3000] = "",
	},
	[1807] = {
		[1801] = "",
		[1802] = "",
		[1803] = "",
		[1806] = "",
		[1808] = "",
		[1811] = "",
		[1812] = "",
		[1813] = "",
	},
	[1808] = {
		[1802] = "",
		[1803] = "",
		[1804] = "",
		[1807] = "",
		[1809] = "",
		[1812] = "",
		[1813] = "",
		[1814] = "",
	},
	[1809] = {
		[1803] = "",
		[1804] = "",
		[1805] = "",
		[1808] = "",
		[1810] = "",
		[1813] = "",
		[1814] = "",
		[1815] = "",
	},
	[1810] = {
		[1804] = "",
		[1805] = "",
		[1809] = "",
		[1814] = "",
		[1815] = "",
		[2915] = "",
		[2920] = "",
		[2921] = "",
	},
	[1811] = {
		[1806] = "",
		[1807] = "",
		[1812] = "",
		[1816] = "",
		[1817] = "",
		[2999] = "",
		[3000] = "",
		[3001] = "",
	},
	[1812] = {
		[1806] = "",
		[1807] = "",
		[1808] = "",
		[1811] = "",
		[1813] = "",
		[1816] = "",
		[1817] = "",
		[1818] = "",
	},
	[1813] = {
		[1807] = "",
		[1808] = "",
		[1809] = "",
		[1812] = "",
		[1814] = "",
		[1817] = "",
		[1818] = "",
		[1819] = "",
	},
	[1814] = {
		[1808] = "",
		[1809] = "",
		[1810] = "",
		[1813] = "",
		[1815] = "",
		[1818] = "",
		[1819] = "",
		[1820] = "",
	},
	[1815] = {
		[1809] = "",
		[1810] = "",
		[1814] = "",
		[1819] = "",
		[1820] = "",
		[2915] = "",
		[2920] = "",
	},
	[1816] = {
		[1811] = "",
		[1812] = "",
		[1817] = "",
		[1821] = "",
		[1822] = "",
		[3000] = "",
		[3001] = "",
		[3002] = "",
	},
	[1817] = {
		[1811] = "",
		[1812] = "",
		[1813] = "",
		[1816] = "",
		[1818] = "",
		[1821] = "",
		[1822] = "",
		[1823] = "",
	},
	[1818] = {
		[1812] = "",
		[1813] = "",
		[1814] = "",
		[1817] = "",
		[1819] = "",
		[1822] = "",
		[1823] = "",
		[1824] = "",
	},
	[1819] = {
		[1813] = "",
		[1814] = "",
		[1815] = "",
		[1818] = "",
		[1820] = "",
		[1823] = "",
		[1824] = "",
		[1825] = "",
	},
	[1820] = {
		[1814] = "",
		[1815] = "",
		[1819] = "",
		[1824] = "",
		[1825] = "",
		[3017] = "",
		[3023] = "",
	},
	[1821] = {
		[1816] = "",
		[1817] = "",
		[1822] = "",
		[1826] = "",
		[1827] = "",
		[3001] = "",
		[3002] = "",
		[3003] = "",
	},
	[1822] = {
		[1816] = "",
		[1817] = "",
		[1818] = "",
		[1821] = "",
		[1823] = "",
		[1826] = "",
		[1827] = "",
		[1828] = "",
	},
	[1823] = {
		[1817] = "",
		[1818] = "",
		[1819] = "",
		[1822] = "",
		[1824] = "",
		[1827] = "",
		[1828] = "",
		[1829] = "",
	},
	[1824] = {
		[1818] = "",
		[1819] = "",
		[1820] = "",
		[1823] = "",
		[1825] = "",
		[1828] = "",
		[1829] = "",
		[1830] = "",
	},
	[1825] = {
		[1819] = "",
		[1820] = "",
		[1824] = "",
		[1829] = "",
		[1830] = "",
		[3017] = "",
		[3023] = "",
	},
	[1826] = {
		[1821] = "",
		[1822] = "",
		[1827] = "",
		[3002] = "",
		[3003] = "",
		[3004] = "",
		[3008] = "",
		[3011] = "",
	},
	[1827] = {
		[1821] = "",
		[1822] = "",
		[1823] = "",
		[1826] = "",
		[1828] = "",
		[3011] = "",
		[3012] = "",
	},
	[1828] = {
		[1822] = "",
		[1823] = "",
		[1824] = "",
		[1827] = "",
		[1829] = "",
		[3012] = "",
		[3013] = "",
	},
	[1829] = {
		[1823] = "",
		[1824] = "",
		[1825] = "",
		[1828] = "",
		[1830] = "",
		[3013] = "",
		[3014] = "",
	},
	[1830] = {
		[1824] = "",
		[1825] = "",
		[1829] = "",
		[2990] = "",
		[3014] = "",
		[3015] = "",
		[3017] = "",
	},
	[1831] = {
		[1832] = "",
		[1838] = "",
		[1839] = "",
		[3212] = "",
	},
	[1832] = {
		[1831] = "",
		[1833] = "",
		[1838] = "",
		[1839] = "",
		[1840] = "",
		[3211] = "",
		[3212] = "",
	},
	[1833] = {
		[1832] = "",
		[1839] = "",
		[1840] = "",
		[1841] = "",
		[3211] = "",
		[3237] = "Jump1",
		[3293] = "Jump",
	},
	[1838] = {
		[1831] = "",
		[1832] = "",
		[1839] = "",
		[1845] = "",
		[1846] = "",
		[3212] = "",
	},
	[1839] = {
		[1831] = "",
		[1832] = "",
		[1833] = "",
		[1838] = "",
		[1840] = "",
		[1845] = "",
		[1846] = "",
		[1847] = "",
		[3211] = "",
		[3212] = "",
	},
	[1840] = {
		[1832] = "",
		[1833] = "",
		[1839] = "",
		[1841] = "",
		[1846] = "",
		[1847] = "",
		[1848] = "",
		[3211] = "",
	},
	[1841] = {
		[1833] = "",
		[1840] = "",
		[1842] = "",
		[1847] = "",
		[1848] = "",
		[1849] = "",
	},
	[1842] = {
		[1841] = "",
		[1843] = "",
		[1848] = "",
		[1849] = "",
		[1850] = "",
	},
	[1843] = {
		[1842] = "",
		[1844] = "",
		[1849] = "",
		[1850] = "",
		[1851] = "",
	},
	[1844] = {
		[1843] = "",
		[1850] = "",
		[1851] = "",
	},
	[1845] = {
		[1838] = "",
		[1839] = "",
		[1846] = "",
		[1852] = "",
		[1853] = "",
		[3209] = "",
	},
	[1846] = {
		[1838] = "",
		[1839] = "",
		[1840] = "",
		[1845] = "",
		[1847] = "",
		[1852] = "",
		[1853] = "",
		[1854] = "",
	},
	[1847] = {
		[1839] = "",
		[1840] = "",
		[1841] = "",
		[1846] = "",
		[1848] = "",
		[1853] = "",
		[1854] = "",
		[1855] = "",
	},
	[1848] = {
		[1840] = "",
		[1841] = "",
		[1842] = "",
		[1847] = "",
		[1849] = "",
		[1854] = "",
		[1855] = "",
		[1856] = "",
	},
	[1849] = {
		[1841] = "",
		[1842] = "",
		[1843] = "",
		[1848] = "",
		[1850] = "",
		[1855] = "",
		[1856] = "",
		[1857] = "",
	},
	[1850] = {
		[1842] = "",
		[1843] = "",
		[1844] = "",
		[1849] = "",
		[1851] = "",
		[1856] = "",
		[1857] = "",
		[1858] = "",
	},
	[1851] = {
		[1843] = "",
		[1844] = "",
		[1850] = "",
		[1857] = "",
		[1858] = "",
	},
	[1852] = {
		[1845] = "",
		[1846] = "",
		[1853] = "",
		[1859] = "",
		[1860] = "",
		[3206] = "",
		[3209] = "",
	},
	[1853] = {
		[1845] = "",
		[1846] = "",
		[1847] = "",
		[1852] = "",
		[1854] = "",
		[1859] = "",
		[1860] = "",
		[1861] = "",
	},
	[1854] = {
		[1846] = "",
		[1847] = "",
		[1848] = "",
		[1853] = "",
		[1855] = "",
		[1860] = "",
		[1861] = "",
		[1862] = "",
	},
	[1855] = {
		[1847] = "",
		[1848] = "",
		[1849] = "",
		[1854] = "",
		[1856] = "",
		[1861] = "",
		[1862] = "",
		[1863] = "",
	},
	[1856] = {
		[1848] = "",
		[1849] = "",
		[1850] = "",
		[1855] = "",
		[1857] = "",
		[1862] = "",
		[1863] = "",
		[1864] = "",
	},
	[1857] = {
		[1849] = "",
		[1850] = "",
		[1851] = "",
		[1856] = "",
		[1858] = "",
		[1863] = "",
		[1864] = "",
		[1865] = "",
	},
	[1858] = {
		[1850] = "",
		[1851] = "",
		[1857] = "",
		[1864] = "",
		[1865] = "",
	},
	[1859] = {
		[1852] = "",
		[1853] = "",
		[1860] = "",
		[1866] = "",
		[1867] = "",
		[3206] = "",
		[3209] = "",
	},
	[1860] = {
		[1852] = "",
		[1853] = "",
		[1854] = "",
		[1859] = "",
		[1861] = "",
		[1866] = "",
		[1867] = "",
		[1868] = "",
	},
	[1861] = {
		[1853] = "",
		[1854] = "",
		[1855] = "",
		[1860] = "",
		[1862] = "",
		[1867] = "",
		[1868] = "",
		[1869] = "",
	},
	[1862] = {
		[1854] = "",
		[1855] = "",
		[1856] = "",
		[1861] = "",
		[1863] = "",
		[1868] = "",
		[1869] = "",
		[1870] = "",
	},
	[1863] = {
		[1855] = "",
		[1856] = "",
		[1857] = "",
		[1862] = "",
		[1864] = "",
		[1869] = "",
		[1870] = "",
		[1871] = "",
	},
	[1864] = {
		[1856] = "",
		[1857] = "",
		[1858] = "",
		[1863] = "",
		[1865] = "",
		[1870] = "",
		[1871] = "",
		[1872] = "",
	},
	[1865] = {
		[1857] = "",
		[1858] = "",
		[1864] = "",
		[1871] = "",
		[1872] = "",
	},
	[1866] = {
		[1859] = "",
		[1860] = "",
		[1867] = "",
		[1873] = "",
		[1874] = "",
		[3206] = "",
	},
	[1867] = {
		[1859] = "",
		[1860] = "",
		[1861] = "",
		[1866] = "",
		[1868] = "",
		[1873] = "",
		[1874] = "",
		[1875] = "",
	},
	[1868] = {
		[1860] = "",
		[1861] = "",
		[1862] = "",
		[1867] = "",
		[1869] = "",
		[1874] = "",
		[1875] = "",
		[1876] = "",
	},
	[1869] = {
		[1861] = "",
		[1862] = "",
		[1863] = "",
		[1868] = "",
		[1870] = "",
		[1875] = "",
		[1876] = "",
		[1877] = "",
	},
	[1870] = {
		[1862] = "",
		[1863] = "",
		[1864] = "",
		[1869] = "",
		[1871] = "",
		[1876] = "",
		[1877] = "",
		[1878] = "",
	},
	[1871] = {
		[1863] = "",
		[1864] = "",
		[1865] = "",
		[1870] = "",
		[1872] = "",
		[1877] = "",
		[1878] = "",
		[1879] = "",
	},
	[1872] = {
		[1864] = "",
		[1865] = "",
		[1871] = "",
		[1878] = "",
		[1879] = "",
	},
	[1873] = {
		[1866] = "",
		[1867] = "",
		[1874] = "",
		[1880] = "",
		[1881] = "",
	},
	[1874] = {
		[1866] = "",
		[1867] = "",
		[1868] = "",
		[1873] = "",
		[1875] = "",
		[1880] = "",
		[1881] = "",
		[1882] = "",
	},
	[1875] = {
		[1867] = "",
		[1868] = "",
		[1869] = "",
		[1874] = "",
		[1876] = "",
		[1881] = "",
		[1882] = "",
		[1883] = "",
	},
	[1876] = {
		[1868] = "",
		[1869] = "",
		[1870] = "",
		[1875] = "",
		[1877] = "",
		[1882] = "",
		[1883] = "",
		[1884] = "",
	},
	[1877] = {
		[1869] = "",
		[1870] = "",
		[1871] = "",
		[1876] = "",
		[1878] = "",
		[1883] = "",
		[1884] = "",
		[1885] = "",
	},
	[1878] = {
		[1870] = "",
		[1871] = "",
		[1872] = "",
		[1877] = "",
		[1879] = "",
		[1884] = "",
		[1885] = "",
		[1886] = "",
	},
	[1879] = {
		[1871] = "",
		[1872] = "",
		[1878] = "",
		[1885] = "",
		[1886] = "",
	},
	[1880] = {
		[1873] = "",
		[1874] = "",
		[1881] = "",
		[1887] = "",
		[1888] = "",
	},
	[1881] = {
		[1873] = "",
		[1874] = "",
		[1875] = "",
		[1880] = "",
		[1882] = "",
		[1887] = "",
		[1888] = "",
		[1889] = "",
	},
	[1882] = {
		[1874] = "",
		[1875] = "",
		[1876] = "",
		[1881] = "",
		[1883] = "",
		[1888] = "",
		[1889] = "",
		[1890] = "",
	},
	[1883] = {
		[1875] = "",
		[1876] = "",
		[1877] = "",
		[1882] = "",
		[1884] = "",
		[1889] = "",
		[1890] = "",
		[1891] = "",
	},
	[1884] = {
		[1876] = "",
		[1877] = "",
		[1878] = "",
		[1883] = "",
		[1885] = "",
		[1890] = "",
		[1891] = "",
		[1892] = "",
	},
	[1885] = {
		[1877] = "",
		[1878] = "",
		[1879] = "",
		[1884] = "",
		[1886] = "",
		[1891] = "",
		[1892] = "",
		[1893] = "",
	},
	[1886] = {
		[1878] = "",
		[1879] = "",
		[1885] = "",
		[1892] = "",
		[1893] = "",
	},
	[1887] = {
		[1880] = "",
		[1881] = "",
		[1888] = "",
		[1894] = "",
		[1895] = "",
	},
	[1888] = {
		[1880] = "",
		[1881] = "",
		[1882] = "",
		[1887] = "",
		[1889] = "",
		[1894] = "",
		[1895] = "",
		[1896] = "",
	},
	[1889] = {
		[1881] = "",
		[1882] = "",
		[1883] = "",
		[1888] = "",
		[1890] = "",
		[1895] = "",
		[1896] = "",
		[1897] = "",
	},
	[1890] = {
		[1882] = "",
		[1883] = "",
		[1884] = "",
		[1889] = "",
		[1891] = "",
		[1896] = "",
		[1897] = "",
		[1898] = "",
	},
	[1891] = {
		[1883] = "",
		[1884] = "",
		[1885] = "",
		[1890] = "",
		[1892] = "",
		[1897] = "",
		[1898] = "",
		[1899] = "",
	},
	[1892] = {
		[1884] = "",
		[1885] = "",
		[1886] = "",
		[1891] = "",
		[1893] = "",
		[1898] = "",
		[1899] = "",
		[1900] = "",
	},
	[1893] = {
		[1885] = "",
		[1886] = "",
		[1892] = "",
		[1899] = "",
		[1900] = "",
		[3243] = "",
		[3252] = "",
	},
	[1894] = {
		[1887] = "",
		[1888] = "",
		[1895] = "",
	},
	[1895] = {
		[1887] = "",
		[1888] = "",
		[1889] = "",
		[1894] = "",
		[1896] = "",
	},
	[1896] = {
		[1888] = "",
		[1889] = "",
		[1890] = "",
		[1895] = "",
		[1897] = "",
	},
	[1897] = {
		[1889] = "",
		[1890] = "",
		[1891] = "",
		[1896] = "",
		[1898] = "",
	},
	[1898] = {
		[1890] = "",
		[1891] = "",
		[1892] = "",
		[1897] = "",
		[1899] = "",
	},
	[1899] = {
		[1891] = "",
		[1892] = "",
		[1893] = "",
		[1898] = "",
		[1900] = "",
		[3241] = "",
	},
	[1900] = {
		[1892] = "",
		[1893] = "",
		[1899] = "",
		[3241] = "",
		[3242] = "",
		[3243] = "",
	},
	[1906] = {
		[1907] = "",
		[1911] = "",
		[1912] = "",
	},
	[1907] = {
		[1906] = "",
		[1908] = "",
		[1911] = "",
		[1912] = "",
		[1913] = "",
	},
	[1908] = {
		[1907] = "",
		[1909] = "",
		[1912] = "",
		[1913] = "",
		[1914] = "",
	},
	[1909] = {
		[1908] = "",
		[1910] = "",
		[1913] = "",
		[1914] = "",
		[1915] = "",
	},
	[1910] = {
		[1909] = "",
		[1914] = "",
		[1915] = "",
	},
	[1911] = {
		[1906] = "",
		[1907] = "",
		[1912] = "",
		[1916] = "",
		[1917] = "",
	},
	[1912] = {
		[1906] = "",
		[1907] = "",
		[1908] = "",
		[1911] = "",
		[1913] = "",
		[1916] = "",
		[1917] = "",
		[1918] = "",
	},
	[1913] = {
		[1907] = "",
		[1908] = "",
		[1909] = "",
		[1912] = "",
		[1914] = "",
		[1917] = "",
		[1918] = "",
		[1919] = "",
	},
	[1914] = {
		[1908] = "",
		[1909] = "",
		[1910] = "",
		[1913] = "",
		[1915] = "",
		[1918] = "",
		[1919] = "",
		[1920] = "",
	},
	[1915] = {
		[1909] = "",
		[1910] = "",
		[1914] = "",
		[1919] = "",
		[1920] = "",
		[1952] = "",
	},
	[1916] = {
		[1911] = "",
		[1912] = "",
		[1917] = "",
		[1921] = "",
		[1922] = "",
	},
	[1917] = {
		[1911] = "",
		[1912] = "",
		[1913] = "",
		[1916] = "",
		[1918] = "",
		[1921] = "",
		[1922] = "",
		[1923] = "",
	},
	[1918] = {
		[1912] = "",
		[1913] = "",
		[1914] = "",
		[1917] = "",
		[1919] = "",
		[1922] = "",
		[1923] = "",
		[1924] = "",
	},
	[1919] = {
		[1913] = "",
		[1914] = "",
		[1915] = "",
		[1918] = "",
		[1920] = "",
		[1923] = "",
		[1924] = "",
		[1925] = "",
	},
	[1920] = {
		[1914] = "",
		[1915] = "",
		[1919] = "",
		[1924] = "",
		[1925] = "",
	},
	[1921] = {
		[1916] = "",
		[1917] = "",
		[1922] = "",
		[1926] = "",
		[1927] = "",
	},
	[1922] = {
		[1916] = "",
		[1917] = "",
		[1918] = "",
		[1921] = "",
		[1923] = "",
		[1926] = "",
		[1927] = "",
		[1928] = "",
	},
	[1923] = {
		[1917] = "",
		[1918] = "",
		[1919] = "",
		[1922] = "",
		[1924] = "",
		[1927] = "",
		[1928] = "",
		[1929] = "",
	},
	[1924] = {
		[1918] = "",
		[1919] = "",
		[1920] = "",
		[1923] = "",
		[1925] = "",
		[1928] = "",
		[1929] = "",
		[1930] = "",
	},
	[1925] = {
		[1919] = "",
		[1920] = "",
		[1924] = "",
		[1929] = "",
		[1930] = "",
	},
	[1926] = {
		[1921] = "",
		[1922] = "",
		[1927] = "",
		[1931] = "",
		[1932] = "",
	},
	[1927] = {
		[1921] = "",
		[1922] = "",
		[1923] = "",
		[1926] = "",
		[1928] = "",
		[1931] = "",
		[1932] = "",
		[1933] = "",
	},
	[1928] = {
		[1922] = "",
		[1923] = "",
		[1924] = "",
		[1927] = "",
		[1929] = "",
		[1932] = "",
		[1933] = "",
		[1934] = "",
	},
	[1929] = {
		[1923] = "",
		[1924] = "",
		[1925] = "",
		[1928] = "",
		[1930] = "",
		[1933] = "",
		[1934] = "",
		[1935] = "",
	},
	[1930] = {
		[1924] = "",
		[1925] = "",
		[1929] = "",
		[1934] = "",
		[1935] = "",
	},
	[1931] = {
		[1926] = "",
		[1927] = "",
		[1932] = "",
	},
	[1932] = {
		[1926] = "",
		[1927] = "",
		[1928] = "",
		[1931] = "",
		[1933] = "",
		[3253] = "",
		[3254] = "",
	},
	[1933] = {
		[1927] = "",
		[1928] = "",
		[1929] = "",
		[1932] = "",
		[1934] = "",
		[3253] = "",
		[3254] = "",
	},
	[1934] = {
		[1928] = "",
		[1929] = "",
		[1930] = "",
		[1933] = "",
		[1935] = "",
		[3253] = "",
		[3254] = "",
	},
	[1935] = {
		[1929] = "",
		[1930] = "",
		[1934] = "",
	},
	[1936] = {
		[1937] = "",
		[1940] = "",
	},
	[1937] = {
		[1936] = "",
		[1938] = "",
	},
	[1938] = {
		[1937] = "",
		[1939] = "",
		[1943] = "",
	},
	[1939] = {
		[1938] = "",
		[1943] = "",
	},
	[1940] = {
		[1936] = "",
		[1944] = "",
		[1945] = "",
	},
	[1943] = {
		[1938] = "",
		[1939] = "",
		[1946] = "",
		[1947] = "",
	},
	[1944] = {
		[1940] = "",
		[1945] = "",
		[1948] = "",
		[1949] = "",
	},
	[1945] = {
		[1940] = "",
		[1944] = "",
		[1946] = "",
		[1948] = "",
		[1949] = "",
		[1950] = "",
	},
	[1946] = {
		[1943] = "",
		[1945] = "",
		[1947] = "",
		[1949] = "",
		[1950] = "",
		[1951] = "",
	},
	[1947] = {
		[1943] = "",
		[1946] = "",
		[1950] = "",
		[1951] = "",
	},
	[1948] = {
		[1944] = "",
		[1945] = "",
		[1949] = "",
		[1952] = "",
		[1953] = "",
	},
	[1949] = {
		[1944] = "",
		[1945] = "",
		[1946] = "",
		[1948] = "",
		[1950] = "",
		[1952] = "",
		[1953] = "",
		[1954] = "",
	},
	[1950] = {
		[1945] = "",
		[1946] = "",
		[1947] = "",
		[1949] = "",
		[1951] = "",
		[1953] = "",
		[1954] = "",
		[1955] = "",
	},
	[1951] = {
		[1946] = "",
		[1947] = "",
		[1950] = "",
		[1954] = "",
		[1955] = "",
	},
	[1952] = {
		[1915] = "",
		[1948] = "",
		[1949] = "",
		[1953] = "",
		[1956] = "",
		[1957] = "",
	},
	[1953] = {
		[1948] = "",
		[1949] = "",
		[1950] = "",
		[1952] = "",
		[1954] = "",
		[1956] = "",
		[1957] = "",
		[1958] = "",
	},
	[1954] = {
		[1949] = "",
		[1950] = "",
		[1951] = "",
		[1953] = "",
		[1955] = "",
		[1957] = "",
		[1958] = "",
		[1959] = "",
	},
	[1955] = {
		[1950] = "",
		[1951] = "",
		[1954] = "",
		[1958] = "",
		[1959] = "",
		[1982] = "",
		[1984] = "",
	},
	[1956] = {
		[1952] = "",
		[1953] = "",
		[1957] = "",
		[1961] = "",
		[3290] = "",
		[3305] = "",
	},
	[1957] = {
		[1952] = "",
		[1953] = "",
		[1954] = "",
		[1956] = "",
		[1958] = "",
		[1961] = "",
		[1962] = "",
	},
	[1958] = {
		[1953] = "",
		[1954] = "",
		[1955] = "",
		[1957] = "",
		[1959] = "",
		[1961] = "",
		[1962] = "",
		[1963] = "",
	},
	[1959] = {
		[1954] = "",
		[1955] = "",
		[1958] = "",
		[1962] = "",
		[1963] = "",
		[1982] = "",
		[1984] = "",
		[1986] = "",
	},
	[1961] = {
		[1956] = "",
		[1957] = "",
		[1958] = "",
		[1962] = "",
		[1965] = "",
		[1966] = "",
		[3290] = "",
		[3305] = "",
	},
	[1962] = {
		[1957] = "",
		[1958] = "",
		[1959] = "",
		[1961] = "",
		[1963] = "",
		[1965] = "",
		[1966] = "",
		[1967] = "",
	},
	[1963] = {
		[1958] = "",
		[1959] = "",
		[1962] = "",
		[1966] = "",
		[1967] = "",
		[1984] = "",
		[1986] = "",
		[1988] = "",
	},
	[1965] = {
		[1961] = "",
		[1962] = "",
		[1966] = "",
		[1969] = "",
		[1970] = "",
		[3290] = "",
		[3291] = "",
		[3304] = "",
	},
	[1966] = {
		[1961] = "",
		[1962] = "",
		[1963] = "",
		[1965] = "",
		[1967] = "",
		[1969] = "",
		[1970] = "",
		[1971] = "",
	},
	[1967] = {
		[1962] = "",
		[1963] = "",
		[1966] = "",
		[1970] = "",
		[1971] = "",
		[1986] = "",
		[1988] = "",
		[1990] = "",
	},
	[1969] = {
		[1965] = "",
		[1966] = "",
		[1970] = "",
		[1973] = "",
		[1974] = "",
		[3291] = "",
	},
	[1970] = {
		[1965] = "",
		[1966] = "",
		[1967] = "",
		[1969] = "",
		[1971] = "",
		[1973] = "",
		[1974] = "",
		[1975] = "",
	},
	[1971] = {
		[1966] = "",
		[1967] = "",
		[1970] = "",
		[1974] = "",
		[1975] = "",
		[1988] = "",
		[1990] = "",
		[1992] = "",
	},
	[1973] = {
		[1969] = "",
		[1970] = "",
		[1974] = "",
		[1977] = "",
		[1978] = "",
		[3291] = "",
	},
	[1974] = {
		[1969] = "",
		[1970] = "",
		[1971] = "",
		[1973] = "",
		[1975] = "",
		[1977] = "",
		[1978] = "",
		[1979] = "",
	},
	[1975] = {
		[1970] = "",
		[1971] = "",
		[1974] = "",
		[1978] = "",
		[1979] = "",
		[1990] = "",
		[1992] = "",
		[1994] = "",
	},
	[1977] = {
		[1973] = "",
		[1974] = "",
		[1978] = "",
		[3257] = "",
		[3260] = "",
	},
	[1978] = {
		[1973] = "",
		[1974] = "",
		[1975] = "",
		[1977] = "",
		[1979] = "",
		[2343] = "",
		[2344] = "",
	},
	[1979] = {
		[1974] = "",
		[1975] = "",
		[1978] = "",
		[1994] = "",
		[1996] = "",
		[2343] = "",
		[2344] = "",
	},
	[1980] = {
		[1981] = "",
		[1982] = "",
	},
	[1981] = {
		[1980] = "",
		[1982] = "",
	},
	[1982] = {
		[1980] = "",
		[1981] = "",
		[1984] = "",
		[1985] = "",
	},
	[1984] = {
		[1982] = "",
		[1985] = "",
		[1986] = "",
		[1987] = "",
	},
	[1985] = {
		[1982] = "",
		[1984] = "",
		[1986] = "",
		[1987] = "",
	},
	[1986] = {
		[1984] = "",
		[1985] = "",
		[1987] = "",
		[1988] = "",
		[1989] = "",
	},
	[1987] = {
		[1984] = "",
		[1985] = "",
		[1986] = "",
		[1988] = "",
		[1989] = "",
	},
	[1988] = {
		[1986] = "",
		[1987] = "",
		[1989] = "",
		[1990] = "",
		[1991] = "",
	},
	[1989] = {
		[1986] = "",
		[1987] = "",
		[1988] = "",
		[1990] = "",
		[1991] = "",
	},
	[1990] = {
		[1988] = "",
		[1989] = "",
		[1991] = "",
		[1992] = "",
		[1993] = "",
	},
	[1991] = {
		[1988] = "",
		[1989] = "",
		[1990] = "",
		[1992] = "",
		[1993] = "",
	},
	[1992] = {
		[1990] = "",
		[1991] = "",
		[1993] = "",
		[1994] = "",
		[1995] = "",
	},
	[1993] = {
		[1990] = "",
		[1991] = "",
		[1992] = "",
		[1994] = "",
		[1995] = "",
		[3466] = "",
	},
	[1994] = {
		[1992] = "",
		[1993] = "",
		[1995] = "",
		[1996] = "",
		[1997] = "",
	},
	[1995] = {
		[1992] = "",
		[1993] = "",
		[1994] = "",
		[1996] = "",
		[1997] = "",
		[2842] = "",
		[3466] = "",
	},
	[1996] = {
		[1994] = "",
		[1995] = "",
		[1997] = "",
		[2347] = "",
		[2348] = "",
		[2804] = "",
	},
	[1997] = {
		[1994] = "",
		[1995] = "",
		[1996] = "",
		[2804] = "",
		[2842] = "",
	},
	[1998] = {
		[1843] = "",
		[1850] = "",
		[1999] = "",
		[2005] = "",
		[2006] = "",
	},
	[1999] = {
		[1998] = "",
		[2005] = "",
		[2006] = "",
	},
	[2005] = {
		[1843] = "",
		[1850] = "",
		[1857] = "",
		[1998] = "",
		[1999] = "",
		[2006] = "",
		[2012] = "",
		[2013] = "",
	},
	[2006] = {
		[1998] = "",
		[1999] = "",
		[2005] = "",
		[2012] = "",
		[2013] = "",
	},
	[2010] = {
		[2011] = "",
		[2017] = "",
		[2018] = "",
	},
	[2011] = {
		[1952] = "",
		[1956] = "",
		[2010] = "",
		[2017] = "",
		[2018] = "",
	},
	[2012] = {
		[1850] = "",
		[1857] = "",
		[1864] = "",
		[2005] = "",
		[2006] = "",
		[2013] = "",
		[2019] = "",
		[2020] = "",
	},
	[2013] = {
		[2005] = "",
		[2006] = "",
		[2012] = "",
		[2019] = "",
		[2020] = "",
	},
	[2017] = {
		[2010] = "",
		[2011] = "",
		[2018] = "",
		[2023] = "",
		[2024] = "",
		[3292] = "",
	},
	[2018] = {
		[1956] = "",
		[1961] = "",
		[2010] = "",
		[2011] = "",
		[2017] = "",
		[2024] = "",
		[3292] = "",
	},
	[2019] = {
		[1857] = "",
		[1864] = "",
		[1871] = "",
		[2012] = "",
		[2013] = "",
		[2020] = "",
		[2026] = "",
		[2027] = "",
	},
	[2020] = {
		[2012] = "",
		[2013] = "",
		[2019] = "",
		[2021] = "",
		[2026] = "",
		[2027] = "",
		[2028] = "",
	},
	[2021] = {
		[2020] = "",
		[2022] = "",
		[2027] = "",
		[2028] = "",
		[2029] = "",
		[3296] = "Jump1",
	},
	[2022] = {
		[2021] = "",
		[2023] = "",
		[2028] = "",
		[2029] = "",
		[2030] = "",
		[3295] = "Jump1",
	},
	[2023] = {
		[2017] = "",
		[2022] = "",
		[2024] = "",
		[2029] = "",
		[2030] = "",
		[2031] = "",
		[3294] = "Jump1",
	},
	[2024] = {
		[2017] = "",
		[2018] = "",
		[2023] = "",
		[2030] = "",
		[2031] = "",
		[3292] = "",
	},
	[2026] = {
		[1864] = "",
		[1871] = "",
		[1878] = "",
		[2019] = "",
		[2020] = "",
		[2027] = "",
		[2033] = "",
		[2034] = "",
	},
	[2027] = {
		[2019] = "",
		[2020] = "",
		[2021] = "",
		[2026] = "",
		[2028] = "",
		[2033] = "",
		[2034] = "",
		[2035] = "",
	},
	[2028] = {
		[2020] = "",
		[2021] = "",
		[2022] = "",
		[2027] = "",
		[2029] = "",
		[2034] = "",
		[2035] = "",
		[2036] = "",
	},
	[2029] = {
		[2021] = "",
		[2022] = "",
		[2023] = "",
		[2028] = "",
		[2030] = "",
		[2035] = "",
		[2036] = "",
		[2037] = "",
	},
	[2030] = {
		[2022] = "",
		[2023] = "",
		[2024] = "",
		[2029] = "",
		[2031] = "",
		[2036] = "",
		[2037] = "",
		[2038] = "",
	},
	[2031] = {
		[2023] = "",
		[2024] = "",
		[2030] = "",
		[2037] = "",
		[2038] = "",
		[3292] = "",
		[3686] = "",
	},
	[2033] = {
		[1871] = "",
		[1878] = "",
		[1885] = "",
		[2026] = "",
		[2027] = "",
		[2034] = "",
		[2040] = "",
		[2041] = "",
	},
	[2034] = {
		[2026] = "",
		[2027] = "",
		[2028] = "",
		[2033] = "",
		[2035] = "",
		[2040] = "",
		[2041] = "",
		[2042] = "",
	},
	[2035] = {
		[2027] = "",
		[2028] = "",
		[2029] = "",
		[2034] = "",
		[2036] = "",
		[2041] = "",
		[2042] = "",
		[2043] = "",
	},
	[2036] = {
		[2028] = "",
		[2029] = "",
		[2030] = "",
		[2035] = "",
		[2037] = "",
		[2042] = "",
		[2043] = "",
		[2044] = "",
	},
	[2037] = {
		[2029] = "",
		[2030] = "",
		[2031] = "",
		[2036] = "",
		[2038] = "",
		[2043] = "",
		[2044] = "",
		[2045] = "",
	},
	[2038] = {
		[2030] = "",
		[2031] = "",
		[2037] = "",
		[2044] = "",
		[2045] = "",
	},
	[2039] = {
		[1969] = "",
		[1973] = "",
		[2046] = "",
		[3686] = "",
	},
	[2040] = {
		[1878] = "",
		[1885] = "",
		[2033] = "",
		[2034] = "",
		[2041] = "",
	},
	[2041] = {
		[2033] = "",
		[2034] = "",
		[2035] = "",
		[2040] = "",
		[2042] = "",
	},
	[2042] = {
		[2034] = "",
		[2035] = "",
		[2036] = "",
		[2041] = "",
		[2043] = "",
	},
	[2043] = {
		[2035] = "",
		[2036] = "",
		[2037] = "",
		[2042] = "",
		[2044] = "",
	},
	[2044] = {
		[2036] = "",
		[2037] = "",
		[2038] = "",
		[2043] = "",
		[2045] = "",
	},
	[2045] = {
		[2037] = "",
		[2038] = "",
		[2044] = "",
		[2046] = "",
	},
	[2046] = {
		[1973] = "",
		[1977] = "",
		[2039] = "",
		[2045] = "",
	},
	[2047] = {
		[2048] = "",
		[2051] = "",
		[2052] = "",
	},
	[2048] = {
		[2047] = "",
		[2049] = "",
		[2051] = "",
		[2052] = "",
		[2053] = "",
		[2105] = "",
	},
	[2049] = {
		[2048] = "",
		[2050] = "",
		[2052] = "",
		[2053] = "",
		[2054] = "",
		[2105] = "",
		[2106] = "",
	},
	[2050] = {
		[2049] = "",
		[2053] = "",
		[2054] = "",
		[2105] = "",
		[2106] = "",
		[2107] = "",
	},
	[2051] = {
		[2047] = "",
		[2048] = "",
		[2052] = "",
		[2055] = "",
		[2056] = "",
	},
	[2052] = {
		[2047] = "",
		[2048] = "",
		[2049] = "",
		[2051] = "",
		[2053] = "",
		[2055] = "",
		[2056] = "",
		[2057] = "",
		[3635] = "",
	},
	[2053] = {
		[2048] = "",
		[2049] = "",
		[2050] = "",
		[2052] = "",
		[2054] = "",
		[2056] = "",
		[2057] = "",
	},
	[2054] = {
		[2049] = "",
		[2050] = "",
		[2053] = "",
		[2057] = "",
	},
	[2055] = {
		[2051] = "",
		[2052] = "",
		[2056] = "",
		[2059] = "",
		[2060] = "",
	},
	[2056] = {
		[2051] = "",
		[2052] = "",
		[2053] = "",
		[2055] = "",
		[2057] = "",
		[2059] = "",
		[2060] = "",
		[2061] = "",
	},
	[2057] = {
		[2052] = "",
		[2053] = "",
		[2054] = "",
		[2056] = "",
		[2060] = "",
		[2061] = "",
		[2062] = "",
	},
	[2059] = {
		[2055] = "",
		[2056] = "",
		[2060] = "",
		[2063] = "",
		[2064] = "",
		[3467] = "",
		[3468] = "",
	},
	[2060] = {
		[2055] = "",
		[2056] = "",
		[2057] = "",
		[2059] = "",
		[2061] = "",
		[2063] = "",
		[2064] = "",
		[2065] = "",
	},
	[2061] = {
		[2056] = "",
		[2057] = "",
		[2060] = "",
		[2062] = "",
		[2064] = "",
		[2065] = "",
		[2066] = "",
	},
	[2062] = {
		[2057] = "",
		[2061] = "",
		[2065] = "",
		[2066] = "",
	},
	[2063] = {
		[2059] = "",
		[2060] = "",
		[2064] = "",
		[2067] = "",
		[2068] = "",
	},
	[2064] = {
		[2059] = "",
		[2060] = "",
		[2061] = "",
		[2063] = "",
		[2065] = "",
		[2067] = "",
		[2068] = "",
		[2069] = "",
	},
	[2065] = {
		[2060] = "",
		[2061] = "",
		[2062] = "",
		[2064] = "",
		[2066] = "",
		[2068] = "",
		[2069] = "",
		[2070] = "",
	},
	[2066] = {
		[2061] = "",
		[2062] = "",
		[2065] = "",
		[2069] = "",
		[2070] = "",
	},
	[2067] = {
		[2063] = "",
		[2064] = "",
		[2068] = "",
		[2071] = "",
		[2072] = "",
		[3466] = "",
	},
	[2068] = {
		[2063] = "",
		[2064] = "",
		[2065] = "",
		[2067] = "",
		[2069] = "",
		[2071] = "",
		[2072] = "",
		[2073] = "",
	},
	[2069] = {
		[2064] = "",
		[2065] = "",
		[2066] = "",
		[2068] = "",
		[2070] = "",
		[2072] = "",
		[2073] = "",
		[2074] = "",
	},
	[2070] = {
		[2065] = "",
		[2066] = "",
		[2069] = "",
		[2073] = "",
		[2074] = "",
	},
	[2071] = {
		[2067] = "",
		[2068] = "",
		[2072] = "",
		[2842] = "",
	},
	[2072] = {
		[2067] = "",
		[2068] = "",
		[2069] = "",
		[2071] = "",
		[2073] = "",
	},
	[2073] = {
		[2068] = "",
		[2069] = "",
		[2070] = "",
		[2072] = "",
		[2074] = "",
	},
	[2074] = {
		[2069] = "",
		[2070] = "",
		[2073] = "",
	},
	[2075] = {
		[2076] = "",
		[2078] = "",
		[2079] = "",
	},
	[2076] = {
		[2075] = "",
		[2077] = "",
		[2078] = "",
		[2079] = "",
		[2080] = "",
	},
	[2077] = {
		[2076] = "",
		[2079] = "",
		[2080] = "",
	},
	[2078] = {
		[2075] = "",
		[2076] = "",
		[2079] = "",
		[2081] = "",
		[2082] = "",
	},
	[2079] = {
		[2075] = "",
		[2076] = "",
		[2077] = "",
		[2078] = "",
		[2080] = "",
		[2081] = "",
		[2082] = "",
		[3465] = "",
	},
	[2080] = {
		[2076] = "",
		[2077] = "",
		[2079] = "",
		[2082] = "",
		[2120] = "",
		[3465] = "",
	},
	[2081] = {
		[2078] = "",
		[2079] = "",
		[2082] = "",
		[2084] = "",
		[2085] = "",
	},
	[2082] = {
		[2078] = "",
		[2079] = "",
		[2080] = "",
		[2081] = "",
		[2084] = "",
		[2085] = "",
		[3465] = "",
	},
	[2084] = {
		[2081] = "",
		[2082] = "",
		[2085] = "",
		[2087] = "",
		[2088] = "",
	},
	[2085] = {
		[2081] = "",
		[2082] = "",
		[2084] = "",
		[2087] = "",
		[2088] = "",
		[3465] = "",
	},
	[2087] = {
		[2084] = "",
		[2085] = "",
		[2088] = "",
		[2090] = "",
		[2091] = "",
	},
	[2088] = {
		[2084] = "",
		[2085] = "",
		[2087] = "",
		[2090] = "",
		[2091] = "",
		[3465] = "",
	},
	[2090] = {
		[2087] = "",
		[2088] = "",
		[2091] = "",
		[2093] = "",
		[2094] = "",
	},
	[2091] = {
		[2087] = "",
		[2088] = "",
		[2090] = "",
		[2093] = "",
		[2094] = "",
	},
	[2093] = {
		[2090] = "",
		[2091] = "",
		[2094] = "",
		[2096] = "",
		[2097] = "",
	},
	[2094] = {
		[2090] = "",
		[2091] = "",
		[2093] = "",
		[2096] = "",
		[2097] = "",
		[3469] = "",
	},
	[2096] = {
		[2093] = "",
		[2094] = "",
		[2097] = "",
		[2099] = "",
		[2100] = "",
	},
	[2097] = {
		[2093] = "",
		[2094] = "",
		[2096] = "",
		[2099] = "",
		[2100] = "",
		[3469] = "",
	},
	[2099] = {
		[2096] = "",
		[2097] = "",
		[2100] = "",
		[2103] = "",
		[3472] = "",
	},
	[2100] = {
		[2096] = "",
		[2097] = "",
		[2099] = "",
		[2103] = "",
		[3468] = "",
		[3469] = "",
		[3472] = "",
	},
	[2103] = {
		[2099] = "",
		[2100] = "",
		[2105] = "",
		[2106] = "",
		[2107] = "",
		[3468] = "",
		[3472] = "",
	},
	[2105] = {
		[2048] = "",
		[2049] = "",
		[2050] = "",
		[2103] = "",
		[2106] = "",
		[3472] = "",
	},
	[2106] = {
		[2049] = "",
		[2050] = "",
		[2103] = "",
		[2105] = "",
		[2107] = "",
		[3468] = "",
		[3472] = "",
	},
	[2107] = {
		[2050] = "",
		[2103] = "",
		[2106] = "",
		[3468] = "",
	},
	[2120] = {
		[2080] = "",
		[2121] = "",
		[3465] = "",
	},
	[2121] = {
		[2120] = "",
		[2122] = "",
	},
	[2122] = {
		[2121] = "",
		[2123] = "",
	},
	[2123] = {
		[2122] = "",
		[2124] = "",
	},
	[2124] = {
		[2123] = "",
		[2125] = "",
	},
	[2125] = {
		[2124] = "",
		[2126] = "",
	},
	[2126] = {
		[2125] = "",
		[2127] = "",
	},
	[2127] = {
		[2126] = "",
		[2128] = "",
	},
	[2128] = {
		[2127] = "",
		[2129] = "",
	},
	[2129] = {
		[2128] = "",
		[2130] = "",
	},
	[2130] = {
		[2129] = "",
		[2131] = "",
	},
	[2131] = {
		[2130] = "",
	},
	[2144] = {
		[2145] = "",
		[2148] = "",
		[2149] = "",
	},
	[2145] = {
		[2144] = "",
		[2146] = "",
		[2148] = "",
		[2149] = "",
		[2150] = "",
	},
	[2146] = {
		[2145] = "",
		[2147] = "",
		[2149] = "",
		[2150] = "",
		[2151] = "",
	},
	[2147] = {
		[2146] = "",
		[2150] = "",
		[2151] = "",
	},
	[2148] = {
		[2144] = "",
		[2145] = "",
		[2149] = "",
		[2152] = "",
		[2153] = "",
		[3468] = "",
		[3469] = "",
		[3470] = "",
		[3471] = "",
	},
	[2149] = {
		[2144] = "",
		[2145] = "",
		[2146] = "",
		[2148] = "",
		[2150] = "",
		[2152] = "",
		[2153] = "",
		[2154] = "",
	},
	[2150] = {
		[2145] = "",
		[2146] = "",
		[2147] = "",
		[2149] = "",
		[2151] = "",
		[2153] = "",
		[2154] = "",
		[2155] = "",
	},
	[2151] = {
		[2146] = "",
		[2147] = "",
		[2150] = "",
		[2154] = "",
		[2155] = "",
	},
	[2152] = {
		[2107] = "",
		[2148] = "",
		[2149] = "",
		[2153] = "",
		[2156] = "",
		[2157] = "",
		[3468] = "",
	},
	[2153] = {
		[2148] = "",
		[2149] = "",
		[2150] = "",
		[2152] = "",
		[2154] = "",
		[2156] = "",
		[2157] = "",
		[2158] = "",
	},
	[2154] = {
		[2149] = "",
		[2150] = "",
		[2151] = "",
		[2153] = "",
		[2155] = "",
		[2157] = "",
		[2158] = "",
		[2159] = "",
	},
	[2155] = {
		[2150] = "",
		[2151] = "",
		[2154] = "",
		[2158] = "",
		[2159] = "",
	},
	[2156] = {
		[2050] = "",
		[2100] = "",
		[2152] = "",
		[2153] = "",
		[2157] = "",
	},
	[2157] = {
		[2152] = "",
		[2153] = "",
		[2154] = "",
		[2156] = "",
		[2158] = "",
		[3470] = "",
		[3471] = "",
	},
	[2158] = {
		[2153] = "",
		[2154] = "",
		[2155] = "",
		[2157] = "",
		[2159] = "",
		[3470] = "",
		[3471] = "",
	},
	[2159] = {
		[2154] = "",
		[2155] = "",
		[2158] = "",
		[3470] = "",
		[3471] = "",
	},
	[2168] = {
		[2169] = "",
		[2170] = "",
		[2171] = "",
		[2172] = "",
		[3604] = "",
		[3605] = "",
		[3622] = "Jump1",
		[3623] = "Jump1",
	},
	[2169] = {
		[2168] = "",
		[2171] = "",
		[2172] = "",
		[3604] = "",
		[3605] = "",
	},
	[2170] = {
		[2168] = "",
		[2171] = "",
		[2173] = "",
		[2174] = "",
		[3623] = "Jump1",
		[3624] = "Jump1",
	},
	[2171] = {
		[2168] = "",
		[2169] = "",
		[2170] = "",
		[2172] = "",
		[2173] = "",
		[2174] = "",
		[2175] = "",
		[3623] = "Jump1",
	},
	[2172] = {
		[2168] = "",
		[2169] = "",
		[2171] = "",
		[2174] = "",
		[2175] = "",
	},
	[2173] = {
		[2170] = "",
		[2171] = "",
		[2174] = "",
		[2176] = "",
		[2177] = "",
		[3620] = "",
		[3623] = "Jump1",
		[3624] = "Jump1",
	},
	[2174] = {
		[2170] = "",
		[2171] = "",
		[2172] = "",
		[2173] = "",
		[2175] = "",
		[2176] = "",
		[2177] = "",
		[2178] = "",
	},
	[2175] = {
		[2171] = "",
		[2172] = "",
		[2174] = "",
		[2177] = "",
		[2178] = "",
	},
	[2176] = {
		[806] = "",
		[807] = "",
		[2173] = "",
		[2174] = "",
		[2177] = "",
		[3620] = "",
		[3624] = "Jump1",
	},
	[2177] = {
		[807] = "",
		[808] = "",
		[2173] = "",
		[2174] = "",
		[2175] = "",
		[2176] = "",
		[2178] = "",
	},
	[2178] = {
		[808] = "",
		[809] = "",
		[2174] = "",
		[2175] = "",
		[2177] = "",
	},
	[2179] = {
		[1319] = "",
		[1320] = "",
		[2180] = "",
		[2183] = "",
		[2184] = "",
		[2819] = "",
		[2820] = "",
	},
	[2180] = {
		[1319] = "",
		[1320] = "",
		[1321] = "",
		[2179] = "",
		[2181] = "",
		[2183] = "",
		[2184] = "",
		[2185] = "",
	},
	[2181] = {
		[1320] = "",
		[1321] = "",
		[1322] = "",
		[2180] = "",
		[2182] = "",
		[2184] = "",
		[2185] = "",
		[2186] = "",
	},
	[2182] = {
		[897] = "",
		[901] = "",
		[905] = "",
		[1321] = "",
		[1322] = "",
		[2181] = "",
		[2185] = "",
		[2186] = "",
	},
	[2183] = {
		[2179] = "",
		[2180] = "",
		[2184] = "",
		[2187] = "",
		[2188] = "",
		[2818] = "",
		[2819] = "",
	},
	[2184] = {
		[2179] = "",
		[2180] = "",
		[2181] = "",
		[2183] = "",
		[2185] = "",
		[2187] = "",
		[2188] = "",
		[2189] = "",
	},
	[2185] = {
		[2180] = "",
		[2181] = "",
		[2182] = "",
		[2184] = "",
		[2186] = "",
		[2188] = "",
		[2189] = "",
		[2190] = "",
	},
	[2186] = {
		[901] = "",
		[905] = "",
		[909] = "",
		[2181] = "",
		[2182] = "",
		[2185] = "",
		[2189] = "",
		[2190] = "",
	},
	[2187] = {
		[2183] = "",
		[2184] = "",
		[2188] = "",
		[2191] = "",
		[2192] = "",
		[2818] = "",
		[2819] = "",
	},
	[2188] = {
		[2183] = "",
		[2184] = "",
		[2185] = "",
		[2187] = "",
		[2189] = "",
		[2191] = "",
		[2192] = "",
		[2193] = "",
	},
	[2189] = {
		[2184] = "",
		[2185] = "",
		[2186] = "",
		[2188] = "",
		[2190] = "",
		[2192] = "",
		[2193] = "",
		[2194] = "",
	},
	[2190] = {
		[905] = "",
		[909] = "",
		[913] = "",
		[2185] = "",
		[2186] = "",
		[2189] = "",
		[2193] = "",
		[2194] = "",
	},
	[2191] = {
		[2187] = "",
		[2188] = "",
		[2192] = "",
		[2195] = "",
		[2196] = "",
		[2362] = "",
		[2364] = "",
	},
	[2192] = {
		[2187] = "",
		[2188] = "",
		[2189] = "",
		[2191] = "",
		[2193] = "",
		[2195] = "",
		[2196] = "",
		[2197] = "",
	},
	[2193] = {
		[2188] = "",
		[2189] = "",
		[2190] = "",
		[2192] = "",
		[2194] = "",
		[2196] = "",
		[2197] = "",
		[2198] = "",
	},
	[2194] = {
		[909] = "",
		[913] = "",
		[917] = "",
		[2189] = "",
		[2190] = "",
		[2193] = "",
		[2197] = "",
		[2198] = "",
	},
	[2195] = {
		[2191] = "",
		[2192] = "",
		[2196] = "",
		[2199] = "",
		[2200] = "",
		[2362] = "",
		[2364] = "",
		[2366] = "",
	},
	[2196] = {
		[2191] = "",
		[2192] = "",
		[2193] = "",
		[2195] = "",
		[2197] = "",
		[2199] = "",
		[2200] = "",
		[2201] = "",
	},
	[2197] = {
		[2192] = "",
		[2193] = "",
		[2194] = "",
		[2196] = "",
		[2198] = "",
		[2200] = "",
		[2201] = "",
		[2202] = "",
	},
	[2198] = {
		[913] = "",
		[917] = "",
		[921] = "",
		[2193] = "",
		[2194] = "",
		[2197] = "",
		[2201] = "",
		[2202] = "",
	},
	[2199] = {
		[2195] = "",
		[2196] = "",
		[2200] = "",
		[2364] = "",
		[2366] = "",
	},
	[2200] = {
		[2195] = "",
		[2196] = "",
		[2197] = "",
		[2199] = "",
		[2201] = "",
	},
	[2201] = {
		[2196] = "",
		[2197] = "",
		[2198] = "",
		[2200] = "",
		[2202] = "",
	},
	[2202] = {
		[917] = "",
		[921] = "",
		[2197] = "",
		[2198] = "",
		[2201] = "",
	},
	[2203] = {
		[2204] = "",
		[2210] = "",
		[2211] = "",
		[2358] = "",
		[2808] = "",
	},
	[2204] = {
		[2203] = "",
		[2205] = "",
		[2210] = "",
		[2211] = "",
		[2212] = "",
		[2358] = "",
		[2359] = "",
		[2808] = "",
	},
	[2205] = {
		[2204] = "",
		[2206] = "",
		[2211] = "",
		[2212] = "",
		[2213] = "",
		[2355] = "",
		[2358] = "",
		[2359] = "",
		[2360] = "",
	},
	[2206] = {
		[2205] = "",
		[2207] = "",
		[2212] = "",
		[2213] = "",
		[2214] = "",
		[2358] = "",
		[2359] = "",
		[2360] = "",
	},
	[2207] = {
		[2206] = "",
		[2208] = "",
		[2213] = "",
		[2214] = "",
		[2215] = "",
		[2357] = "",
		[2359] = "",
		[2360] = "",
		[2855] = "",
		[2856] = "",
	},
	[2208] = {
		[2207] = "",
		[2214] = "",
		[2215] = "",
		[2360] = "",
		[2846] = "",
		[2856] = "",
	},
	[2210] = {
		[2203] = "",
		[2204] = "",
		[2211] = "",
		[2217] = "",
		[2218] = "",
	},
	[2211] = {
		[2203] = "",
		[2204] = "",
		[2205] = "",
		[2210] = "",
		[2212] = "",
		[2217] = "",
		[2218] = "",
		[2219] = "",
	},
	[2212] = {
		[2204] = "",
		[2205] = "",
		[2206] = "",
		[2211] = "",
		[2213] = "",
		[2218] = "",
		[2219] = "",
		[2220] = "",
	},
	[2213] = {
		[2205] = "",
		[2206] = "",
		[2207] = "",
		[2212] = "",
		[2214] = "",
		[2219] = "",
		[2220] = "",
		[2221] = "",
	},
	[2214] = {
		[2206] = "",
		[2207] = "",
		[2208] = "",
		[2213] = "",
		[2215] = "",
		[2220] = "",
		[2221] = "",
		[2222] = "",
	},
	[2215] = {
		[2207] = "",
		[2208] = "",
		[2214] = "",
		[2221] = "",
		[2222] = "",
		[2846] = "",
	},
	[2217] = {
		[2210] = "",
		[2211] = "",
	},
	[2218] = {
		[2210] = "",
		[2211] = "",
		[2212] = "",
		[2219] = "",
		[2224] = "",
		[2225] = "",
		[2226] = "",
	},
	[2219] = {
		[2211] = "",
		[2212] = "",
		[2213] = "",
		[2218] = "",
		[2220] = "",
		[2225] = "",
		[2226] = "",
		[2227] = "",
	},
	[2220] = {
		[2212] = "",
		[2213] = "",
		[2214] = "",
		[2219] = "",
		[2221] = "",
		[2226] = "",
		[2227] = "",
		[2228] = "",
	},
	[2221] = {
		[2213] = "",
		[2214] = "",
		[2215] = "",
		[2220] = "",
		[2222] = "",
		[2227] = "",
		[2228] = "",
		[2229] = "",
	},
	[2222] = {
		[2214] = "",
		[2215] = "",
		[2221] = "",
		[2228] = "",
		[2229] = "",
	},
	[2224] = {
		[2218] = "",
		[2225] = "",
		[2231] = "",
		[2232] = "",
		[2812] = "",
	},
	[2225] = {
		[2218] = "",
		[2219] = "",
		[2224] = "",
		[2226] = "",
		[2231] = "",
		[2232] = "",
		[2233] = "",
	},
	[2226] = {
		[2218] = "",
		[2219] = "",
		[2220] = "",
		[2225] = "",
		[2227] = "",
		[2232] = "",
		[2233] = "",
		[2234] = "",
	},
	[2227] = {
		[2219] = "",
		[2220] = "",
		[2221] = "",
		[2226] = "",
		[2228] = "",
		[2233] = "",
		[2234] = "",
		[2235] = "",
	},
	[2228] = {
		[2220] = "",
		[2221] = "",
		[2222] = "",
		[2227] = "",
		[2229] = "",
		[2234] = "",
		[2235] = "",
		[2236] = "",
	},
	[2229] = {
		[2221] = "",
		[2222] = "",
		[2228] = "",
		[2235] = "",
		[2236] = "",
	},
	[2231] = {
		[2224] = "",
		[2225] = "",
		[2232] = "",
		[2238] = "",
		[2239] = "",
		[2812] = "",
		[2814] = "",
	},
	[2232] = {
		[2224] = "",
		[2225] = "",
		[2226] = "",
		[2231] = "",
		[2233] = "",
		[2238] = "",
		[2239] = "",
		[2240] = "",
	},
	[2233] = {
		[2225] = "",
		[2226] = "",
		[2227] = "",
		[2232] = "",
		[2234] = "",
		[2239] = "",
		[2240] = "",
		[2241] = "",
	},
	[2234] = {
		[2226] = "",
		[2227] = "",
		[2228] = "",
		[2233] = "",
		[2235] = "",
		[2240] = "",
		[2241] = "",
		[2242] = "",
	},
	[2235] = {
		[2227] = "",
		[2228] = "",
		[2229] = "",
		[2234] = "",
		[2236] = "",
		[2241] = "",
		[2242] = "",
		[2243] = "",
	},
	[2236] = {
		[2228] = "",
		[2229] = "",
		[2235] = "",
		[2242] = "",
		[2243] = "",
	},
	[2238] = {
		[872] = "",
		[2231] = "",
		[2232] = "",
		[2239] = "",
		[2245] = "",
		[2246] = "",
		[2809] = "",
		[2812] = "",
	},
	[2239] = {
		[2231] = "",
		[2232] = "",
		[2233] = "",
		[2238] = "",
		[2240] = "",
		[2245] = "",
		[2246] = "",
		[2247] = "",
	},
	[2240] = {
		[2232] = "",
		[2233] = "",
		[2234] = "",
		[2239] = "",
		[2241] = "",
		[2246] = "",
		[2247] = "",
		[2248] = "",
	},
	[2241] = {
		[2233] = "",
		[2234] = "",
		[2235] = "",
		[2240] = "",
		[2242] = "",
		[2247] = "",
		[2248] = "",
		[2249] = "",
	},
	[2242] = {
		[2234] = "",
		[2235] = "",
		[2236] = "",
		[2241] = "",
		[2243] = "",
		[2248] = "",
		[2249] = "",
		[2250] = "",
	},
	[2243] = {
		[2235] = "",
		[2236] = "",
		[2242] = "",
		[2249] = "",
		[2250] = "",
	},
	[2245] = {
		[872] = "",
		[876] = "",
		[2238] = "",
		[2239] = "",
		[2246] = "",
		[2252] = "",
		[2253] = "",
		[2809] = "",
	},
	[2246] = {
		[2238] = "",
		[2239] = "",
		[2240] = "",
		[2245] = "",
		[2247] = "",
		[2252] = "",
		[2253] = "",
		[2254] = "",
	},
	[2247] = {
		[2239] = "",
		[2240] = "",
		[2241] = "",
		[2246] = "",
		[2248] = "",
		[2253] = "",
		[2254] = "",
		[2255] = "",
	},
	[2248] = {
		[2240] = "",
		[2241] = "",
		[2242] = "",
		[2247] = "",
		[2249] = "",
		[2254] = "",
		[2255] = "",
		[2256] = "",
	},
	[2249] = {
		[2241] = "",
		[2242] = "",
		[2243] = "",
		[2248] = "",
		[2250] = "",
		[2255] = "",
		[2256] = "",
		[2257] = "",
	},
	[2250] = {
		[2242] = "",
		[2243] = "",
		[2249] = "",
		[2256] = "",
		[2257] = "",
	},
	[2252] = {
		[872] = "",
		[876] = "",
		[2245] = "",
		[2246] = "",
		[2253] = "",
		[2259] = "",
		[2260] = "",
	},
	[2253] = {
		[2245] = "",
		[2246] = "",
		[2247] = "",
		[2252] = "",
		[2254] = "",
		[2259] = "",
		[2260] = "",
		[2261] = "",
	},
	[2254] = {
		[2246] = "",
		[2247] = "",
		[2248] = "",
		[2253] = "",
		[2255] = "",
		[2260] = "",
		[2261] = "",
		[2262] = "",
	},
	[2255] = {
		[2247] = "",
		[2248] = "",
		[2249] = "",
		[2254] = "",
		[2256] = "",
		[2261] = "",
		[2262] = "",
		[2263] = "",
	},
	[2256] = {
		[2248] = "",
		[2249] = "",
		[2250] = "",
		[2255] = "",
		[2257] = "",
		[2262] = "",
		[2263] = "",
		[2264] = "",
	},
	[2257] = {
		[2249] = "",
		[2250] = "",
		[2256] = "",
		[2263] = "",
		[2264] = "",
	},
	[2259] = {
		[2252] = "",
		[2253] = "",
		[2260] = "",
		[2267] = "",
	},
	[2260] = {
		[2252] = "",
		[2253] = "",
		[2254] = "",
		[2259] = "",
		[2261] = "",
		[2267] = "",
		[2268] = "",
	},
	[2261] = {
		[2253] = "",
		[2254] = "",
		[2255] = "",
		[2260] = "",
		[2262] = "",
		[2267] = "",
		[2268] = "",
		[2269] = "",
	},
	[2262] = {
		[2254] = "",
		[2255] = "",
		[2256] = "",
		[2261] = "",
		[2263] = "",
		[2268] = "",
		[2269] = "",
		[2270] = "",
	},
	[2263] = {
		[2255] = "",
		[2256] = "",
		[2257] = "",
		[2262] = "",
		[2264] = "",
		[2269] = "",
		[2270] = "",
		[2271] = "",
	},
	[2264] = {
		[2256] = "",
		[2257] = "",
		[2263] = "",
		[2270] = "",
		[2271] = "",
	},
	[2267] = {
		[2259] = "",
		[2260] = "",
		[2261] = "",
		[2268] = "",
		[2274] = "",
		[2275] = "",
	},
	[2268] = {
		[2260] = "",
		[2261] = "",
		[2262] = "",
		[2267] = "",
		[2269] = "",
		[2274] = "",
		[2275] = "",
		[2276] = "",
	},
	[2269] = {
		[2261] = "",
		[2262] = "",
		[2263] = "",
		[2268] = "",
		[2270] = "",
		[2275] = "",
		[2276] = "",
		[2277] = "",
	},
	[2270] = {
		[2262] = "",
		[2263] = "",
		[2264] = "",
		[2269] = "",
		[2271] = "",
		[2276] = "",
		[2277] = "",
		[2278] = "",
	},
	[2271] = {
		[2263] = "",
		[2264] = "",
		[2270] = "",
		[2277] = "",
		[2278] = "",
	},
	[2273] = {
		[892] = "",
		[2274] = "",
		[2280] = "",
		[2848] = "",
	},
	[2274] = {
		[2267] = "",
		[2268] = "",
		[2273] = "",
		[2275] = "",
		[2280] = "",
		[2282] = "",
		[2848] = "",
	},
	[2275] = {
		[2267] = "",
		[2268] = "",
		[2269] = "",
		[2274] = "",
		[2276] = "",
		[2282] = "",
		[2283] = "",
	},
	[2276] = {
		[2268] = "",
		[2269] = "",
		[2270] = "",
		[2275] = "",
		[2277] = "",
		[2282] = "",
		[2283] = "",
		[2284] = "",
	},
	[2277] = {
		[2269] = "",
		[2270] = "",
		[2271] = "",
		[2276] = "",
		[2278] = "",
		[2283] = "",
		[2284] = "",
		[2285] = "",
	},
	[2278] = {
		[2270] = "",
		[2271] = "",
		[2277] = "",
		[2284] = "",
		[2285] = "",
	},
	[2280] = {
		[892] = "",
		[896] = "",
		[2273] = "",
		[2274] = "",
		[2287] = "",
		[2848] = "",
		[2849] = "",
	},
	[2282] = {
		[2274] = "",
		[2275] = "",
		[2276] = "",
		[2283] = "",
		[2289] = "",
		[2290] = "",
		[2847] = "",
	},
	[2283] = {
		[2275] = "",
		[2276] = "",
		[2277] = "",
		[2282] = "",
		[2284] = "",
		[2289] = "",
		[2290] = "",
		[2291] = "",
	},
	[2284] = {
		[2276] = "",
		[2277] = "",
		[2278] = "",
		[2283] = "",
		[2285] = "",
		[2290] = "",
		[2291] = "",
		[2292] = "",
	},
	[2285] = {
		[2277] = "",
		[2278] = "",
		[2284] = "",
		[2291] = "",
		[2292] = "",
	},
	[2287] = {
		[892] = "",
		[896] = "",
		[900] = "",
		[2280] = "",
		[2294] = "",
		[2295] = "",
		[2848] = "",
		[2849] = "",
	},
	[2289] = {
		[2282] = "",
		[2283] = "",
		[2290] = "",
		[2295] = "",
		[2296] = "",
		[2297] = "",
		[2847] = "",
	},
	[2290] = {
		[2282] = "",
		[2283] = "",
		[2284] = "",
		[2289] = "",
		[2291] = "",
		[2296] = "",
		[2297] = "",
		[2298] = "",
	},
	[2291] = {
		[2283] = "",
		[2284] = "",
		[2285] = "",
		[2290] = "",
		[2292] = "",
		[2297] = "",
		[2298] = "",
		[2299] = "",
	},
	[2292] = {
		[2284] = "",
		[2285] = "",
		[2291] = "",
		[2298] = "",
		[2299] = "",
	},
	[2294] = {
		[896] = "",
		[900] = "",
		[2287] = "",
		[2295] = "",
		[2302] = "",
		[2849] = "",
	},
	[2295] = {
		[2287] = "",
		[2289] = "",
		[2294] = "",
		[2296] = "",
		[2302] = "",
		[2303] = "",
		[2849] = "",
	},
	[2296] = {
		[2289] = "",
		[2290] = "",
		[2295] = "",
		[2297] = "",
		[2302] = "",
		[2303] = "",
		[2304] = "",
	},
	[2297] = {
		[2289] = "",
		[2290] = "",
		[2291] = "",
		[2296] = "",
		[2298] = "",
		[2303] = "",
		[2304] = "",
		[2305] = "",
	},
	[2298] = {
		[2290] = "",
		[2291] = "",
		[2292] = "",
		[2297] = "",
		[2299] = "",
		[2304] = "",
		[2305] = "",
		[2306] = "",
	},
	[2299] = {
		[2291] = "",
		[2292] = "",
		[2298] = "",
		[2305] = "",
		[2306] = "",
	},
	[2302] = {
		[2294] = "",
		[2295] = "",
		[2296] = "",
		[2303] = "",
		[2309] = "",
		[2310] = "",
	},
	[2303] = {
		[2295] = "",
		[2296] = "",
		[2297] = "",
		[2302] = "",
		[2304] = "",
		[2309] = "",
		[2310] = "",
		[2311] = "",
	},
	[2304] = {
		[2296] = "",
		[2297] = "",
		[2298] = "",
		[2303] = "",
		[2305] = "",
		[2310] = "",
		[2311] = "",
		[2312] = "",
	},
	[2305] = {
		[2297] = "",
		[2298] = "",
		[2299] = "",
		[2304] = "",
		[2306] = "",
		[2311] = "",
		[2312] = "",
		[2313] = "",
	},
	[2306] = {
		[2298] = "",
		[2299] = "",
		[2305] = "",
		[2312] = "",
		[2313] = "",
	},
	[2309] = {
		[2302] = "",
		[2303] = "",
		[2310] = "",
		[2315] = "",
		[2316] = "",
		[2317] = "",
	},
	[2310] = {
		[2302] = "",
		[2303] = "",
		[2304] = "",
		[2309] = "",
		[2311] = "",
		[2316] = "",
		[2317] = "",
		[2318] = "",
	},
	[2311] = {
		[2303] = "",
		[2304] = "",
		[2305] = "",
		[2310] = "",
		[2312] = "",
		[2317] = "",
		[2318] = "",
		[2319] = "",
	},
	[2312] = {
		[2304] = "",
		[2305] = "",
		[2306] = "",
		[2311] = "",
		[2313] = "",
		[2318] = "",
		[2319] = "",
		[2320] = "",
	},
	[2313] = {
		[2305] = "",
		[2306] = "",
		[2312] = "",
		[2319] = "",
		[2320] = "",
		[2321] = "",
	},
	[2315] = {
		[2309] = "",
		[2316] = "",
		[2322] = "",
		[2323] = "",
	},
	[2316] = {
		[2309] = "",
		[2310] = "",
		[2315] = "",
		[2317] = "",
		[2322] = "",
		[2323] = "",
		[2324] = "",
	},
	[2317] = {
		[2309] = "",
		[2310] = "",
		[2311] = "",
		[2316] = "",
		[2318] = "",
		[2323] = "",
		[2324] = "",
		[2325] = "",
	},
	[2318] = {
		[2310] = "",
		[2311] = "",
		[2312] = "",
		[2317] = "",
		[2319] = "",
		[2324] = "",
		[2325] = "",
		[2326] = "",
	},
	[2319] = {
		[2311] = "",
		[2312] = "",
		[2313] = "",
		[2318] = "",
		[2320] = "",
		[2325] = "",
		[2326] = "",
	},
	[2320] = {
		[2312] = "",
		[2313] = "",
		[2319] = "",
		[2321] = "",
		[2326] = "",
	},
	[2321] = {
		[2313] = "",
		[2320] = "",
		[2730] = "MultiJump",
		[2731] = "MultiJump",
	},
	[2322] = {
		[2315] = "",
		[2316] = "",
		[2323] = "",
		[2329] = "",
		[2330] = "",
	},
	[2323] = {
		[2315] = "",
		[2316] = "",
		[2317] = "",
		[2322] = "",
		[2324] = "",
		[2329] = "",
		[2330] = "",
		[2331] = "",
	},
	[2324] = {
		[2316] = "",
		[2317] = "",
		[2318] = "",
		[2323] = "",
		[2325] = "",
		[2330] = "",
		[2331] = "",
		[2332] = "",
	},
	[2325] = {
		[2317] = "",
		[2318] = "",
		[2319] = "",
		[2324] = "",
		[2326] = "",
		[2331] = "",
		[2332] = "",
		[2333] = "",
	},
	[2326] = {
		[2318] = "",
		[2319] = "",
		[2320] = "",
		[2325] = "",
		[2332] = "",
		[2333] = "",
		[2729] = "Jump",
	},
	[2329] = {
		[2322] = "",
		[2323] = "",
		[2330] = "",
		[2336] = "",
		[2337] = "",
	},
	[2330] = {
		[2322] = "",
		[2323] = "",
		[2324] = "",
		[2329] = "",
		[2331] = "",
		[2336] = "",
		[2337] = "",
		[2338] = "",
	},
	[2331] = {
		[2323] = "",
		[2324] = "",
		[2325] = "",
		[2330] = "",
		[2332] = "",
		[2337] = "",
		[2338] = "",
		[2339] = "",
	},
	[2332] = {
		[2324] = "",
		[2325] = "",
		[2326] = "",
		[2331] = "",
		[2333] = "",
		[2338] = "",
		[2339] = "",
		[2340] = "",
	},
	[2333] = {
		[2325] = "",
		[2326] = "",
		[2332] = "",
		[2339] = "",
		[2340] = "",
		[2729] = "Jump",
	},
	[2336] = {
		[2329] = "",
		[2330] = "",
		[2337] = "",
	},
	[2337] = {
		[2329] = "",
		[2330] = "",
		[2331] = "",
		[2336] = "",
		[2338] = "",
	},
	[2338] = {
		[2330] = "",
		[2331] = "",
		[2332] = "",
		[2337] = "",
		[2339] = "",
		[2795] = "",
	},
	[2339] = {
		[2331] = "",
		[2332] = "",
		[2333] = "",
		[2338] = "",
		[2340] = "",
	},
	[2340] = {
		[2332] = "",
		[2333] = "",
		[2339] = "",
	},
	[2343] = {
		[2344] = "",
		[2346] = "",
		[2347] = "",
	},
	[2344] = {
		[2343] = "",
		[2346] = "",
		[2347] = "",
		[2348] = "",
	},
	[2346] = {
		[2343] = "",
		[2344] = "",
		[2347] = "",
		[2349] = "",
		[2350] = "",
	},
	[2347] = {
		[2343] = "",
		[2344] = "",
		[2346] = "",
		[2348] = "",
		[2349] = "",
		[2350] = "",
		[2351] = "",
	},
	[2348] = {
		[2344] = "",
		[2347] = "",
		[2350] = "",
		[2351] = "",
	},
	[2349] = {
		[2346] = "",
		[2347] = "",
		[2350] = "",
		[2352] = "",
		[2353] = "",
		[2805] = "",
	},
	[2350] = {
		[2346] = "",
		[2347] = "",
		[2348] = "",
		[2349] = "",
		[2351] = "",
		[2352] = "",
		[2353] = "",
		[2354] = "",
	},
	[2351] = {
		[2347] = "",
		[2348] = "",
		[2350] = "",
		[2353] = "",
		[2354] = "",
	},
	[2352] = {
		[2349] = "",
		[2350] = "",
		[2353] = "",
		[2355] = "",
		[2356] = "",
		[2805] = "",
	},
	[2353] = {
		[2349] = "",
		[2350] = "",
		[2351] = "",
		[2352] = "",
		[2354] = "",
		[2355] = "",
		[2356] = "",
		[2357] = "",
	},
	[2354] = {
		[2350] = "",
		[2351] = "",
		[2353] = "",
		[2356] = "",
		[2357] = "",
		[2851] = "",
		[2858] = "",
	},
	[2355] = {
		[2205] = "",
		[2352] = "",
		[2353] = "",
		[2356] = "",
		[2358] = "",
		[2359] = "",
		[2805] = "",
		[2807] = "",
		[2808] = "",
	},
	[2356] = {
		[2352] = "",
		[2353] = "",
		[2354] = "",
		[2355] = "",
		[2357] = "",
		[2358] = "",
		[2359] = "",
		[2360] = "",
	},
	[2357] = {
		[2207] = "",
		[2353] = "",
		[2354] = "",
		[2356] = "",
		[2359] = "",
		[2360] = "",
		[2851] = "",
		[2858] = "",
	},
	[2358] = {
		[2203] = "",
		[2204] = "",
		[2205] = "",
		[2206] = "",
		[2355] = "",
		[2356] = "",
		[2359] = "",
		[2807] = "",
		[2808] = "",
	},
	[2359] = {
		[2204] = "",
		[2205] = "",
		[2206] = "",
		[2207] = "",
		[2355] = "",
		[2356] = "",
		[2357] = "",
		[2358] = "",
		[2360] = "",
	},
	[2360] = {
		[2205] = "",
		[2206] = "",
		[2207] = "",
		[2208] = "",
		[2356] = "",
		[2357] = "",
		[2359] = "",
		[2796] = "",
		[2850] = "",
		[2855] = "",
		[2858] = "",
	},
	[2361] = {
		[283] = "",
		[288] = "",
		[2362] = "",
		[2363] = "",
		[2364] = "",
	},
	[2362] = {
		[2191] = "",
		[2195] = "",
		[2361] = "",
		[2363] = "",
		[2364] = "",
	},
	[2363] = {
		[283] = "",
		[288] = "",
		[293] = "",
		[2361] = "",
		[2362] = "",
		[2364] = "",
		[2366] = "",
		[2854] = "",
	},
	[2364] = {
		[2191] = "",
		[2195] = "",
		[2199] = "",
		[2361] = "",
		[2362] = "",
		[2363] = "",
		[2366] = "",
		[2854] = "",
	},
	[2366] = {
		[2195] = "",
		[2199] = "",
		[2363] = "",
		[2364] = "",
		[2854] = "",
	},
	[2367] = {
		[2199] = "",
		[2200] = "",
		[2368] = "",
		[2374] = "",
		[2375] = "",
		[2861] = "Jump",
	},
	[2368] = {
		[2200] = "",
		[2201] = "",
		[2367] = "",
		[2369] = "",
		[2374] = "",
		[2375] = "",
		[2376] = "",
	},
	[2369] = {
		[2201] = "",
		[2202] = "",
		[2368] = "",
		[2370] = "",
		[2375] = "",
		[2376] = "",
		[2377] = "",
	},
	[2370] = {
		[921] = "",
		[2202] = "",
		[2369] = "",
		[2371] = "",
		[2376] = "",
		[2377] = "",
		[2378] = "",
	},
	[2371] = {
		[921] = "",
		[922] = "",
		[2370] = "",
		[2372] = "",
		[2375] = "",
		[2377] = "",
		[2378] = "",
		[2379] = "",
		[2382] = "",
		[2859] = "",
	},
	[2372] = {
		[922] = "",
		[923] = "",
		[2371] = "",
		[2373] = "",
		[2378] = "",
		[2379] = "",
		[2380] = "",
	},
	[2373] = {
		[923] = "",
		[924] = "",
		[2372] = "",
		[2379] = "",
		[2380] = "",
	},
	[2374] = {
		[2367] = "",
		[2368] = "",
		[2375] = "",
		[2381] = "",
		[2382] = "",
		[2861] = "Jump",
	},
	[2375] = {
		[2367] = "",
		[2368] = "",
		[2369] = "",
		[2371] = "",
		[2374] = "",
		[2376] = "",
		[2381] = "",
		[2382] = "",
		[2383] = "",
	},
	[2376] = {
		[2368] = "",
		[2369] = "",
		[2370] = "",
		[2375] = "",
		[2377] = "",
		[2382] = "",
		[2383] = "",
		[2384] = "",
	},
	[2377] = {
		[2369] = "",
		[2370] = "",
		[2371] = "",
		[2376] = "",
		[2378] = "",
		[2383] = "",
		[2384] = "",
		[2385] = "",
	},
	[2378] = {
		[2370] = "",
		[2371] = "",
		[2372] = "",
		[2377] = "",
		[2379] = "",
		[2384] = "",
		[2385] = "",
		[2386] = "",
	},
	[2379] = {
		[2371] = "",
		[2372] = "",
		[2373] = "",
		[2378] = "",
		[2380] = "",
		[2385] = "",
		[2386] = "",
	},
	[2380] = {
		[2372] = "",
		[2373] = "",
		[2379] = "",
		[2386] = "",
	},
	[2381] = {
		[2374] = "",
		[2375] = "",
		[2382] = "",
		[2861] = "Jump",
		[2875] = "",
	},
	[2382] = {
		[2371] = "",
		[2374] = "",
		[2375] = "",
		[2376] = "",
		[2381] = "",
		[2383] = "",
		[2860] = "",
	},
	[2383] = {
		[2375] = "",
		[2376] = "",
		[2377] = "",
		[2382] = "",
		[2384] = "",
		[2876] = "",
	},
	[2384] = {
		[2376] = "",
		[2377] = "",
		[2378] = "",
		[2383] = "",
		[2385] = "",
	},
	[2385] = {
		[2377] = "",
		[2378] = "",
		[2379] = "",
		[2384] = "",
		[2386] = "",
	},
	[2386] = {
		[2378] = "",
		[2379] = "",
		[2380] = "",
		[2385] = "",
	},
	[2388] = {
		[2389] = "",
		[2397] = "",
		[2398] = "",
	},
	[2389] = {
		[2388] = "",
		[2390] = "",
		[2397] = "",
		[2398] = "",
		[2399] = "",
	},
	[2390] = {
		[2389] = "",
		[2391] = "",
		[2398] = "",
		[2399] = "",
		[2400] = "",
	},
	[2391] = {
		[2390] = "",
		[2392] = "",
		[2399] = "",
		[2400] = "",
		[2401] = "",
	},
	[2392] = {
		[158] = "",
		[2391] = "",
		[2393] = "",
		[2400] = "",
		[2401] = "",
		[2402] = "",
		[2980] = "",
	},
	[2393] = {
		[153] = "",
		[158] = "",
		[159] = "",
		[2392] = "",
		[2394] = "",
		[2401] = "",
		[2402] = "",
		[2403] = "",
		[2980] = "",
	},
	[2394] = {
		[158] = "",
		[159] = "",
		[160] = "",
		[2393] = "",
		[2395] = "",
		[2402] = "",
		[2403] = "",
		[2404] = "",
	},
	[2395] = {
		[159] = "",
		[160] = "",
		[161] = "",
		[2394] = "",
		[2396] = "",
		[2403] = "",
		[2404] = "",
		[2405] = "",
	},
	[2396] = {
		[160] = "",
		[161] = "",
		[162] = "",
		[2395] = "",
		[2404] = "",
		[2405] = "",
		[2902] = "",
		[2903] = "",
	},
	[2397] = {
		[2388] = "",
		[2389] = "",
		[2398] = "",
		[2406] = "",
		[2407] = "",
	},
	[2398] = {
		[2388] = "",
		[2389] = "",
		[2390] = "",
		[2397] = "",
		[2399] = "",
		[2406] = "",
		[2407] = "",
		[2408] = "",
	},
	[2399] = {
		[2389] = "",
		[2390] = "",
		[2391] = "",
		[2398] = "",
		[2400] = "",
		[2407] = "",
		[2408] = "",
		[2409] = "",
	},
	[2400] = {
		[2390] = "",
		[2391] = "",
		[2392] = "",
		[2399] = "",
		[2401] = "",
		[2408] = "",
		[2409] = "",
		[2410] = "",
	},
	[2401] = {
		[2391] = "",
		[2392] = "",
		[2393] = "",
		[2400] = "",
		[2402] = "",
		[2409] = "",
		[2410] = "",
		[2411] = "",
	},
	[2402] = {
		[2392] = "",
		[2393] = "",
		[2394] = "",
		[2401] = "",
		[2403] = "",
		[2410] = "",
		[2411] = "",
		[2412] = "",
	},
	[2403] = {
		[2393] = "",
		[2394] = "",
		[2395] = "",
		[2402] = "",
		[2404] = "",
		[2411] = "",
		[2412] = "",
		[2413] = "",
	},
	[2404] = {
		[2394] = "",
		[2395] = "",
		[2396] = "",
		[2403] = "",
		[2405] = "",
		[2412] = "",
		[2413] = "",
		[2414] = "",
	},
	[2405] = {
		[161] = "",
		[2395] = "",
		[2396] = "",
		[2404] = "",
		[2413] = "",
		[2414] = "",
		[2902] = "",
		[2903] = "",
	},
	[2406] = {
		[2397] = "",
		[2398] = "",
		[2407] = "",
		[2415] = "",
		[2416] = "",
	},
	[2407] = {
		[2397] = "",
		[2398] = "",
		[2399] = "",
		[2406] = "",
		[2408] = "",
		[2415] = "",
		[2416] = "",
		[2417] = "",
	},
	[2408] = {
		[2398] = "",
		[2399] = "",
		[2400] = "",
		[2407] = "",
		[2409] = "",
		[2416] = "",
		[2417] = "",
		[2418] = "",
	},
	[2409] = {
		[2399] = "",
		[2400] = "",
		[2401] = "",
		[2408] = "",
		[2410] = "",
		[2417] = "",
		[2418] = "",
		[2419] = "",
	},
	[2410] = {
		[2400] = "",
		[2401] = "",
		[2402] = "",
		[2409] = "",
		[2411] = "",
		[2418] = "",
		[2419] = "",
		[2420] = "",
	},
	[2411] = {
		[2401] = "",
		[2402] = "",
		[2403] = "",
		[2410] = "",
		[2412] = "",
		[2419] = "",
		[2420] = "",
		[2421] = "",
	},
	[2412] = {
		[2402] = "",
		[2403] = "",
		[2404] = "",
		[2411] = "",
		[2413] = "",
		[2420] = "",
		[2421] = "",
		[2422] = "",
	},
	[2413] = {
		[2403] = "",
		[2404] = "",
		[2405] = "",
		[2412] = "",
		[2414] = "",
		[2421] = "",
		[2422] = "",
		[2423] = "",
	},
	[2414] = {
		[2404] = "",
		[2405] = "",
		[2413] = "",
		[2422] = "",
		[2423] = "",
		[2902] = "",
	},
	[2415] = {
		[2406] = "",
		[2407] = "",
		[2416] = "",
		[2424] = "",
		[2425] = "",
	},
	[2416] = {
		[2406] = "",
		[2407] = "",
		[2408] = "",
		[2415] = "",
		[2417] = "",
		[2424] = "",
		[2425] = "",
		[2426] = "",
	},
	[2417] = {
		[2407] = "",
		[2408] = "",
		[2409] = "",
		[2416] = "",
		[2418] = "",
		[2425] = "",
		[2426] = "",
		[2427] = "",
	},
	[2418] = {
		[2408] = "",
		[2409] = "",
		[2410] = "",
		[2417] = "",
		[2419] = "",
		[2426] = "",
		[2427] = "",
		[2428] = "",
	},
	[2419] = {
		[2409] = "",
		[2410] = "",
		[2411] = "",
		[2418] = "",
		[2420] = "",
		[2427] = "",
		[2428] = "",
		[2429] = "",
	},
	[2420] = {
		[2410] = "",
		[2411] = "",
		[2412] = "",
		[2419] = "",
		[2421] = "",
		[2428] = "",
		[2429] = "",
		[2430] = "",
	},
	[2421] = {
		[2411] = "",
		[2412] = "",
		[2413] = "",
		[2420] = "",
		[2422] = "",
		[2429] = "",
		[2430] = "",
		[2431] = "",
	},
	[2422] = {
		[2412] = "",
		[2413] = "",
		[2414] = "",
		[2421] = "",
		[2423] = "",
		[2430] = "",
		[2431] = "",
		[2432] = "",
	},
	[2423] = {
		[2413] = "",
		[2414] = "",
		[2422] = "",
		[2431] = "",
		[2432] = "",
		[2902] = "",
	},
	[2424] = {
		[2415] = "",
		[2416] = "",
		[2425] = "",
		[2433] = "",
		[2434] = "",
	},
	[2425] = {
		[2415] = "",
		[2416] = "",
		[2417] = "",
		[2424] = "",
		[2426] = "",
		[2433] = "",
		[2434] = "",
		[2435] = "",
	},
	[2426] = {
		[2416] = "",
		[2417] = "",
		[2418] = "",
		[2425] = "",
		[2427] = "",
		[2434] = "",
		[2435] = "",
		[2436] = "",
	},
	[2427] = {
		[2417] = "",
		[2418] = "",
		[2419] = "",
		[2426] = "",
		[2428] = "",
		[2435] = "",
		[2436] = "",
		[2437] = "",
	},
	[2428] = {
		[2418] = "",
		[2419] = "",
		[2420] = "",
		[2427] = "",
		[2429] = "",
		[2436] = "",
		[2437] = "",
		[2438] = "",
	},
	[2429] = {
		[2419] = "",
		[2420] = "",
		[2421] = "",
		[2428] = "",
		[2430] = "",
		[2437] = "",
		[2438] = "",
		[2439] = "",
	},
	[2430] = {
		[2420] = "",
		[2421] = "",
		[2422] = "",
		[2429] = "",
		[2431] = "",
		[2438] = "",
		[2439] = "",
		[2440] = "",
	},
	[2431] = {
		[2421] = "",
		[2422] = "",
		[2423] = "",
		[2430] = "",
		[2432] = "",
		[2439] = "",
		[2440] = "",
		[2441] = "",
	},
	[2432] = {
		[2422] = "",
		[2423] = "",
		[2431] = "",
		[2440] = "",
		[2441] = "",
		[2902] = "",
	},
	[2433] = {
		[2424] = "",
		[2425] = "",
		[2434] = "",
		[2442] = "",
		[2443] = "",
	},
	[2434] = {
		[2424] = "",
		[2425] = "",
		[2426] = "",
		[2433] = "",
		[2435] = "",
		[2442] = "",
		[2443] = "",
		[2444] = "",
	},
	[2435] = {
		[2425] = "",
		[2426] = "",
		[2427] = "",
		[2434] = "",
		[2436] = "",
		[2443] = "",
		[2444] = "",
		[2445] = "",
	},
	[2436] = {
		[2426] = "",
		[2427] = "",
		[2428] = "",
		[2435] = "",
		[2437] = "",
		[2444] = "",
		[2445] = "",
		[2446] = "",
	},
	[2437] = {
		[2427] = "",
		[2428] = "",
		[2429] = "",
		[2436] = "",
		[2438] = "",
		[2445] = "",
		[2446] = "",
		[2447] = "",
	},
	[2438] = {
		[2428] = "",
		[2429] = "",
		[2430] = "",
		[2437] = "",
		[2439] = "",
		[2446] = "",
		[2447] = "",
		[2448] = "",
	},
	[2439] = {
		[2429] = "",
		[2430] = "",
		[2431] = "",
		[2438] = "",
		[2440] = "",
		[2447] = "",
		[2448] = "",
		[2449] = "",
	},
	[2440] = {
		[2430] = "",
		[2431] = "",
		[2432] = "",
		[2439] = "",
		[2441] = "",
		[2448] = "",
		[2449] = "",
		[2450] = "",
	},
	[2441] = {
		[2431] = "",
		[2432] = "",
		[2440] = "",
		[2449] = "",
		[2450] = "",
	},
	[2442] = {
		[2433] = "",
		[2434] = "",
		[2443] = "",
		[2451] = "",
		[2452] = "",
	},
	[2443] = {
		[2433] = "",
		[2434] = "",
		[2435] = "",
		[2442] = "",
		[2444] = "",
		[2451] = "",
		[2452] = "",
		[2453] = "",
	},
	[2444] = {
		[2434] = "",
		[2435] = "",
		[2436] = "",
		[2443] = "",
		[2445] = "",
		[2452] = "",
		[2453] = "",
		[2454] = "",
	},
	[2445] = {
		[2435] = "",
		[2436] = "",
		[2437] = "",
		[2444] = "",
		[2446] = "",
		[2453] = "",
		[2454] = "",
		[2455] = "",
	},
	[2446] = {
		[2436] = "",
		[2437] = "",
		[2438] = "",
		[2445] = "",
		[2447] = "",
		[2454] = "",
		[2455] = "",
		[2456] = "",
	},
	[2447] = {
		[2437] = "",
		[2438] = "",
		[2439] = "",
		[2446] = "",
		[2448] = "",
		[2455] = "",
		[2456] = "",
		[2457] = "",
	},
	[2448] = {
		[2438] = "",
		[2439] = "",
		[2440] = "",
		[2447] = "",
		[2449] = "",
		[2456] = "",
		[2457] = "",
		[2458] = "",
	},
	[2449] = {
		[2439] = "",
		[2440] = "",
		[2441] = "",
		[2448] = "",
		[2450] = "",
		[2457] = "",
		[2458] = "",
		[2459] = "",
	},
	[2450] = {
		[2440] = "",
		[2441] = "",
		[2449] = "",
		[2458] = "",
		[2459] = "",
		[2837] = "",
		[2839] = "",
	},
	[2451] = {
		[2442] = "",
		[2443] = "",
		[2452] = "",
		[2460] = "",
		[2461] = "",
	},
	[2452] = {
		[2442] = "",
		[2443] = "",
		[2444] = "",
		[2451] = "",
		[2453] = "",
		[2460] = "",
		[2461] = "",
		[2462] = "",
	},
	[2453] = {
		[2443] = "",
		[2444] = "",
		[2445] = "",
		[2452] = "",
		[2454] = "",
		[2461] = "",
		[2462] = "",
		[2463] = "",
	},
	[2454] = {
		[2444] = "",
		[2445] = "",
		[2446] = "",
		[2453] = "",
		[2455] = "",
		[2462] = "",
		[2463] = "",
		[2464] = "",
	},
	[2455] = {
		[2445] = "",
		[2446] = "",
		[2447] = "",
		[2454] = "",
		[2456] = "",
		[2463] = "",
		[2464] = "",
		[2465] = "",
	},
	[2456] = {
		[2446] = "",
		[2447] = "",
		[2448] = "",
		[2455] = "",
		[2457] = "",
		[2464] = "",
		[2465] = "",
		[2466] = "",
	},
	[2457] = {
		[2447] = "",
		[2448] = "",
		[2449] = "",
		[2456] = "",
		[2458] = "",
		[2465] = "",
		[2466] = "",
		[2467] = "",
	},
	[2458] = {
		[2448] = "",
		[2449] = "",
		[2450] = "",
		[2457] = "",
		[2459] = "",
		[2466] = "",
		[2467] = "",
		[2468] = "",
	},
	[2459] = {
		[2449] = "",
		[2450] = "",
		[2458] = "",
		[2467] = "",
		[2468] = "",
		[2836] = "",
		[2837] = "",
		[2839] = "",
	},
	[2460] = {
		[103] = "",
		[2451] = "",
		[2452] = "",
		[2461] = "",
	},
	[2461] = {
		[103] = "",
		[104] = "",
		[2451] = "",
		[2452] = "",
		[2453] = "",
		[2460] = "",
		[2462] = "",
	},
	[2462] = {
		[103] = "",
		[104] = "",
		[105] = "",
		[2452] = "",
		[2453] = "",
		[2454] = "",
		[2461] = "",
		[2463] = "",
	},
	[2463] = {
		[104] = "",
		[105] = "",
		[106] = "",
		[2453] = "",
		[2454] = "",
		[2455] = "",
		[2462] = "",
		[2464] = "",
	},
	[2464] = {
		[105] = "",
		[106] = "",
		[107] = "",
		[2454] = "",
		[2455] = "",
		[2456] = "",
		[2463] = "",
		[2465] = "",
	},
	[2465] = {
		[106] = "",
		[107] = "",
		[108] = "",
		[2455] = "",
		[2456] = "",
		[2457] = "",
		[2464] = "",
		[2466] = "",
	},
	[2466] = {
		[107] = "",
		[108] = "",
		[109] = "",
		[2456] = "",
		[2457] = "",
		[2458] = "",
		[2465] = "",
		[2467] = "",
	},
	[2467] = {
		[108] = "",
		[109] = "",
		[110] = "",
		[2457] = "",
		[2458] = "",
		[2459] = "",
		[2466] = "",
		[2468] = "",
	},
	[2468] = {
		[109] = "",
		[110] = "",
		[2458] = "",
		[2459] = "",
		[2467] = "",
		[2836] = "",
		[2837] = "",
	},
	[2470] = {
		[2329] = "",
		[2330] = "",
		[2331] = "",
		[2471] = "",
		[2475] = "",
		[2476] = "",
		[2477] = "",
	},
	[2471] = {
		[2329] = "",
		[2330] = "",
		[2331] = "",
		[2332] = "",
		[2470] = "",
		[2476] = "",
		[2477] = "",
		[2478] = "",
	},
	[2473] = {
		[2331] = "",
		[2332] = "",
		[2333] = "",
		[2474] = "",
		[2479] = "",
		[2480] = "",
	},
	[2474] = {
		[2332] = "",
		[2333] = "",
		[2473] = "",
		[2479] = "",
		[2480] = "",
		[2734] = "",
	},
	[2475] = {
		[923] = "",
		[2372] = "",
		[2373] = "",
		[2379] = "",
		[2470] = "",
		[2476] = "",
		[2481] = "",
		[2482] = "",
	},
	[2476] = {
		[2470] = "",
		[2471] = "",
		[2475] = "",
		[2477] = "",
		[2481] = "",
		[2482] = "",
		[2483] = "",
	},
	[2477] = {
		[2470] = "",
		[2471] = "",
		[2476] = "",
		[2478] = "",
		[2482] = "",
		[2483] = "",
		[2484] = "",
	},
	[2478] = {
		[2471] = "",
		[2477] = "",
		[2479] = "",
		[2483] = "",
		[2484] = "",
		[2485] = "",
	},
	[2479] = {
		[2473] = "",
		[2474] = "",
		[2478] = "",
		[2480] = "",
		[2484] = "",
		[2485] = "",
		[2486] = "",
	},
	[2480] = {
		[2473] = "",
		[2474] = "",
		[2479] = "",
		[2485] = "",
		[2486] = "",
		[2734] = "",
		[2740] = "",
	},
	[2481] = {
		[2372] = "",
		[2373] = "",
		[2379] = "",
		[2475] = "",
		[2476] = "",
		[2482] = "",
		[2487] = "",
		[2488] = "",
	},
	[2482] = {
		[2475] = "",
		[2476] = "",
		[2477] = "",
		[2481] = "",
		[2483] = "",
		[2487] = "",
		[2488] = "",
		[2489] = "",
	},
	[2483] = {
		[2476] = "",
		[2477] = "",
		[2478] = "",
		[2482] = "",
		[2484] = "",
		[2488] = "",
		[2489] = "",
		[2490] = "",
	},
	[2484] = {
		[2477] = "",
		[2478] = "",
		[2479] = "",
		[2483] = "",
		[2485] = "",
		[2489] = "",
		[2490] = "",
		[2491] = "",
	},
	[2485] = {
		[2478] = "",
		[2479] = "",
		[2480] = "",
		[2484] = "",
		[2486] = "",
		[2490] = "",
		[2491] = "",
	},
	[2486] = {
		[2479] = "",
		[2480] = "",
		[2485] = "",
		[2491] = "",
		[2733] = "",
		[2740] = "",
	},
	[2487] = {
		[648] = "",
		[658] = "",
		[2379] = "",
		[2385] = "",
		[2481] = "",
		[2482] = "",
		[2488] = "",
		[3637] = "",
		[3641] = "",
	},
	[2488] = {
		[2481] = "",
		[2482] = "",
		[2483] = "",
		[2487] = "",
		[2489] = "",
		[3637] = "",
		[3639] = "",
		[3640] = "",
		[3641] = "",
		[3663] = "",
	},
	[2489] = {
		[2482] = "",
		[2483] = "",
		[2484] = "",
		[2488] = "",
		[2490] = "",
		[3637] = "",
		[3639] = "",
		[3640] = "",
		[3641] = "",
	},
	[2490] = {
		[2483] = "",
		[2484] = "",
		[2485] = "",
		[2489] = "",
		[2491] = "",
		[3639] = "",
	},
	[2491] = {
		[2484] = "",
		[2485] = "",
		[2486] = "",
		[2490] = "",
		[3639] = "",
	},
	[2493] = {
		[2494] = "",
		[2502] = "",
		[2503] = "",
	},
	[2494] = {
		[2493] = "",
		[2495] = "",
		[2502] = "",
		[2503] = "",
		[2504] = "",
	},
	[2495] = {
		[2494] = "",
		[2496] = "",
		[2503] = "",
		[2504] = "",
		[2505] = "",
	},
	[2496] = {
		[2495] = "",
		[2497] = "",
		[2504] = "",
		[2505] = "",
		[2506] = "",
	},
	[2497] = {
		[2496] = "",
		[2498] = "",
		[2505] = "",
		[2506] = "",
		[2507] = "",
	},
	[2498] = {
		[2497] = "",
		[2499] = "",
		[2506] = "",
		[2507] = "",
		[2508] = "",
	},
	[2499] = {
		[2498] = "",
		[2500] = "",
		[2507] = "",
		[2508] = "",
		[2509] = "",
	},
	[2500] = {
		[2499] = "",
		[2501] = "",
		[2508] = "",
		[2509] = "",
		[2510] = "",
	},
	[2501] = {
		[2500] = "",
		[2509] = "",
		[2510] = "",
	},
	[2502] = {
		[2493] = "",
		[2494] = "",
		[2503] = "",
		[2511] = "",
		[2512] = "",
	},
	[2503] = {
		[2493] = "",
		[2494] = "",
		[2495] = "",
		[2502] = "",
		[2504] = "",
		[2511] = "",
		[2512] = "",
		[2513] = "",
	},
	[2504] = {
		[2494] = "",
		[2495] = "",
		[2496] = "",
		[2503] = "",
		[2505] = "",
		[2512] = "",
		[2513] = "",
		[2514] = "",
	},
	[2505] = {
		[2495] = "",
		[2496] = "",
		[2497] = "",
		[2504] = "",
		[2506] = "",
		[2513] = "",
		[2514] = "",
		[2515] = "",
	},
	[2506] = {
		[2496] = "",
		[2497] = "",
		[2498] = "",
		[2505] = "",
		[2507] = "",
		[2514] = "",
		[2515] = "",
		[2516] = "",
	},
	[2507] = {
		[2497] = "",
		[2498] = "",
		[2499] = "",
		[2506] = "",
		[2508] = "",
		[2515] = "",
		[2516] = "",
		[2517] = "",
	},
	[2508] = {
		[2498] = "",
		[2499] = "",
		[2500] = "",
		[2507] = "",
		[2509] = "",
		[2516] = "",
		[2517] = "",
		[2518] = "",
	},
	[2509] = {
		[2499] = "",
		[2500] = "",
		[2501] = "",
		[2508] = "",
		[2510] = "",
		[2517] = "",
		[2518] = "",
		[2519] = "",
	},
	[2510] = {
		[2500] = "",
		[2501] = "",
		[2509] = "",
		[2518] = "",
		[2519] = "",
	},
	[2511] = {
		[2502] = "",
		[2503] = "",
		[2512] = "",
		[2520] = "",
		[2521] = "",
	},
	[2512] = {
		[2502] = "",
		[2503] = "",
		[2504] = "",
		[2511] = "",
		[2513] = "",
		[2520] = "",
		[2521] = "",
		[2522] = "",
	},
	[2513] = {
		[2503] = "",
		[2504] = "",
		[2505] = "",
		[2512] = "",
		[2514] = "",
		[2521] = "",
		[2522] = "",
		[2523] = "",
	},
	[2514] = {
		[2504] = "",
		[2505] = "",
		[2506] = "",
		[2513] = "",
		[2515] = "",
		[2522] = "",
		[2523] = "",
		[2524] = "",
	},
	[2515] = {
		[2505] = "",
		[2506] = "",
		[2507] = "",
		[2514] = "",
		[2516] = "",
		[2523] = "",
		[2524] = "",
		[2525] = "",
	},
	[2516] = {
		[2506] = "",
		[2507] = "",
		[2508] = "",
		[2515] = "",
		[2517] = "",
		[2524] = "",
		[2525] = "",
		[2526] = "",
	},
	[2517] = {
		[2507] = "",
		[2508] = "",
		[2509] = "",
		[2516] = "",
		[2518] = "",
		[2525] = "",
		[2526] = "",
		[2527] = "",
	},
	[2518] = {
		[2508] = "",
		[2509] = "",
		[2510] = "",
		[2517] = "",
		[2519] = "",
		[2526] = "",
		[2527] = "",
		[2528] = "",
	},
	[2519] = {
		[2509] = "",
		[2510] = "",
		[2518] = "",
		[2527] = "",
		[2528] = "",
	},
	[2520] = {
		[2511] = "",
		[2512] = "",
		[2521] = "",
		[2529] = "",
		[2530] = "",
	},
	[2521] = {
		[2511] = "",
		[2512] = "",
		[2513] = "",
		[2520] = "",
		[2522] = "",
		[2529] = "",
		[2530] = "",
		[2531] = "",
	},
	[2522] = {
		[2512] = "",
		[2513] = "",
		[2514] = "",
		[2521] = "",
		[2523] = "",
		[2530] = "",
		[2531] = "",
		[2532] = "",
	},
	[2523] = {
		[2513] = "",
		[2514] = "",
		[2515] = "",
		[2522] = "",
		[2524] = "",
		[2531] = "",
		[2532] = "",
		[2533] = "",
	},
	[2524] = {
		[2514] = "",
		[2515] = "",
		[2516] = "",
		[2523] = "",
		[2525] = "",
		[2532] = "",
		[2533] = "",
		[2534] = "",
	},
	[2525] = {
		[2515] = "",
		[2516] = "",
		[2517] = "",
		[2524] = "",
		[2526] = "",
		[2533] = "",
		[2534] = "",
		[2535] = "",
	},
	[2526] = {
		[2516] = "",
		[2517] = "",
		[2518] = "",
		[2525] = "",
		[2527] = "",
		[2534] = "",
		[2535] = "",
		[2536] = "",
	},
	[2527] = {
		[2517] = "",
		[2518] = "",
		[2519] = "",
		[2526] = "",
		[2528] = "",
		[2535] = "",
		[2536] = "",
		[2537] = "",
	},
	[2528] = {
		[2518] = "",
		[2519] = "",
		[2527] = "",
		[2536] = "",
		[2537] = "",
		[3265] = "Jump1",
		[3297] = "Jump1",
	},
	[2529] = {
		[2520] = "",
		[2521] = "",
		[2530] = "",
		[2538] = "",
		[2539] = "",
	},
	[2530] = {
		[2520] = "",
		[2521] = "",
		[2522] = "",
		[2529] = "",
		[2531] = "",
		[2538] = "",
		[2539] = "",
		[2540] = "",
	},
	[2531] = {
		[2521] = "",
		[2522] = "",
		[2523] = "",
		[2530] = "",
		[2532] = "",
		[2539] = "",
		[2540] = "",
		[2541] = "",
	},
	[2532] = {
		[2522] = "",
		[2523] = "",
		[2524] = "",
		[2531] = "",
		[2533] = "",
		[2540] = "",
		[2541] = "",
		[2542] = "",
	},
	[2533] = {
		[2523] = "",
		[2524] = "",
		[2525] = "",
		[2532] = "",
		[2534] = "",
		[2541] = "",
		[2542] = "",
		[2543] = "",
	},
	[2534] = {
		[2524] = "",
		[2525] = "",
		[2526] = "",
		[2533] = "",
		[2535] = "",
		[2542] = "",
		[2543] = "",
		[2544] = "",
	},
	[2535] = {
		[2525] = "",
		[2526] = "",
		[2527] = "",
		[2534] = "",
		[2536] = "",
		[2543] = "",
		[2544] = "",
		[2545] = "",
	},
	[2536] = {
		[2526] = "",
		[2527] = "",
		[2528] = "",
		[2535] = "",
		[2537] = "",
		[2544] = "",
		[2545] = "",
		[2546] = "",
	},
	[2537] = {
		[2527] = "",
		[2528] = "",
		[2536] = "",
		[2545] = "",
		[2546] = "",
		[3297] = "Jump",
	},
	[2538] = {
		[2529] = "",
		[2530] = "",
		[2539] = "",
		[2547] = "",
		[2548] = "",
	},
	[2539] = {
		[2529] = "",
		[2530] = "",
		[2531] = "",
		[2538] = "",
		[2540] = "",
		[2547] = "",
		[2548] = "",
		[2549] = "",
	},
	[2540] = {
		[2530] = "",
		[2531] = "",
		[2532] = "",
		[2539] = "",
		[2541] = "",
		[2548] = "",
		[2549] = "",
		[2550] = "",
	},
	[2541] = {
		[2531] = "",
		[2532] = "",
		[2533] = "",
		[2540] = "",
		[2542] = "",
		[2549] = "",
		[2550] = "",
		[2551] = "",
	},
	[2542] = {
		[2532] = "",
		[2533] = "",
		[2534] = "",
		[2541] = "",
		[2543] = "",
		[2550] = "",
		[2551] = "",
		[2552] = "",
	},
	[2543] = {
		[2533] = "",
		[2534] = "",
		[2535] = "",
		[2542] = "",
		[2544] = "",
		[2551] = "",
		[2552] = "",
		[2553] = "",
	},
	[2544] = {
		[2534] = "",
		[2535] = "",
		[2536] = "",
		[2543] = "",
		[2545] = "",
		[2552] = "",
		[2553] = "",
		[2554] = "",
	},
	[2545] = {
		[2535] = "",
		[2536] = "",
		[2537] = "",
		[2544] = "",
		[2546] = "",
		[2553] = "",
		[2554] = "",
		[2555] = "",
	},
	[2546] = {
		[151] = "",
		[152] = "",
		[2536] = "",
		[2537] = "",
		[2545] = "",
		[2554] = "",
		[2555] = "",
	},
	[2547] = {
		[2538] = "",
		[2539] = "",
		[2548] = "",
	},
	[2548] = {
		[2538] = "",
		[2539] = "",
		[2540] = "",
		[2547] = "",
		[2549] = "",
	},
	[2549] = {
		[2539] = "",
		[2540] = "",
		[2541] = "",
		[2548] = "",
		[2550] = "",
	},
	[2550] = {
		[2540] = "",
		[2541] = "",
		[2542] = "",
		[2549] = "",
		[2551] = "",
	},
	[2551] = {
		[148] = "",
		[153] = "",
		[2541] = "",
		[2542] = "",
		[2543] = "",
		[2550] = "",
		[2552] = "",
		[2977] = "Jump",
	},
	[2552] = {
		[148] = "",
		[149] = "",
		[153] = "",
		[2542] = "",
		[2543] = "",
		[2544] = "",
		[2551] = "",
		[2553] = "",
	},
	[2553] = {
		[148] = "",
		[149] = "",
		[153] = "",
		[2543] = "",
		[2544] = "",
		[2545] = "",
		[2552] = "",
		[2554] = "",
	},
	[2554] = {
		[149] = "",
		[2544] = "",
		[2545] = "",
		[2546] = "",
		[2553] = "",
		[2555] = "",
	},
	[2555] = {
		[151] = "",
		[152] = "",
		[157] = "",
		[2545] = "",
		[2546] = "",
		[2554] = "",
	},
	[2556] = {
		[2557] = "",
		[2564] = "",
		[2565] = "",
		[3082] = "",
		[3090] = "",
	},
	[2557] = {
		[2556] = "",
		[2558] = "",
		[2564] = "",
		[2565] = "",
		[2566] = "",
		[3080] = "",
		[3082] = "",
	},
	[2558] = {
		[2557] = "",
		[2559] = "",
		[2565] = "",
		[2566] = "",
		[2567] = "",
		[3080] = "",
		[3081] = "",
		[3082] = "",
	},
	[2559] = {
		[2558] = "",
		[2560] = "",
		[2566] = "",
		[2567] = "",
		[2568] = "",
		[3007] = "",
		[3080] = "",
		[3081] = "",
	},
	[2560] = {
		[2559] = "",
		[2561] = "",
		[2567] = "",
		[2568] = "",
		[2569] = "",
		[3007] = "",
		[3080] = "",
	},
	[2561] = {
		[2560] = "",
		[2562] = "",
		[2568] = "",
		[2569] = "",
		[2570] = "",
		[3010] = "",
	},
	[2562] = {
		[2561] = "",
		[2563] = "",
		[2569] = "",
		[2570] = "",
		[2571] = "",
		[3010] = "",
		[3029] = "",
	},
	[2563] = {
		[2562] = "",
		[2570] = "",
		[2571] = "",
		[3010] = "",
		[3029] = "",
	},
	[2564] = {
		[2556] = "",
		[2557] = "",
		[2565] = "",
		[2572] = "",
		[2573] = "",
		[3090] = "",
	},
	[2565] = {
		[2556] = "",
		[2557] = "",
		[2558] = "",
		[2564] = "",
		[2566] = "",
		[2572] = "",
		[2573] = "",
		[2574] = "",
	},
	[2566] = {
		[2557] = "",
		[2558] = "",
		[2559] = "",
		[2565] = "",
		[2567] = "",
		[2573] = "",
		[2574] = "",
		[2575] = "",
	},
	[2567] = {
		[2558] = "",
		[2559] = "",
		[2560] = "",
		[2566] = "",
		[2568] = "",
		[2574] = "",
		[2575] = "",
		[2576] = "",
	},
	[2568] = {
		[2559] = "",
		[2560] = "",
		[2561] = "",
		[2567] = "",
		[2569] = "",
		[2575] = "",
		[2576] = "",
		[2577] = "",
	},
	[2569] = {
		[2560] = "",
		[2561] = "",
		[2562] = "",
		[2568] = "",
		[2570] = "",
		[2576] = "",
		[2577] = "",
		[2578] = "",
	},
	[2570] = {
		[2561] = "",
		[2562] = "",
		[2563] = "",
		[2569] = "",
		[2571] = "",
		[2577] = "",
		[2578] = "",
		[2579] = "",
	},
	[2571] = {
		[2562] = "",
		[2563] = "",
		[2570] = "",
		[2578] = "",
		[2579] = "",
	},
	[2572] = {
		[2564] = "",
		[2565] = "",
		[2573] = "",
		[2580] = "",
		[2581] = "",
		[3090] = "",
		[3091] = "",
	},
	[2573] = {
		[2564] = "",
		[2565] = "",
		[2566] = "",
		[2572] = "",
		[2574] = "",
		[2580] = "",
		[2581] = "",
		[2582] = "",
	},
	[2574] = {
		[2565] = "",
		[2566] = "",
		[2567] = "",
		[2573] = "",
		[2575] = "",
		[2581] = "",
		[2582] = "",
		[2583] = "",
	},
	[2575] = {
		[2566] = "",
		[2567] = "",
		[2568] = "",
		[2574] = "",
		[2576] = "",
		[2582] = "",
		[2583] = "",
		[2584] = "",
	},
	[2576] = {
		[2567] = "",
		[2568] = "",
		[2569] = "",
		[2575] = "",
		[2577] = "",
		[2583] = "",
		[2584] = "",
		[2585] = "",
	},
	[2577] = {
		[2568] = "",
		[2569] = "",
		[2570] = "",
		[2576] = "",
		[2578] = "",
		[2584] = "",
		[2585] = "",
		[2586] = "",
	},
	[2578] = {
		[2569] = "",
		[2570] = "",
		[2571] = "",
		[2577] = "",
		[2579] = "",
		[2585] = "",
		[2586] = "",
		[2587] = "",
	},
	[2579] = {
		[2570] = "",
		[2571] = "",
		[2578] = "",
		[2586] = "",
		[2587] = "",
	},
	[2580] = {
		[2572] = "",
		[2573] = "",
		[2581] = "",
		[2588] = "",
		[2589] = "",
		[3091] = "",
		[3092] = "",
	},
	[2581] = {
		[2572] = "",
		[2573] = "",
		[2574] = "",
		[2580] = "",
		[2582] = "",
		[2588] = "",
		[2589] = "",
		[2590] = "",
	},
	[2582] = {
		[2573] = "",
		[2574] = "",
		[2575] = "",
		[2581] = "",
		[2583] = "",
		[2589] = "",
		[2590] = "",
		[2591] = "",
	},
	[2583] = {
		[2574] = "",
		[2575] = "",
		[2576] = "",
		[2582] = "",
		[2584] = "",
		[2590] = "",
		[2591] = "",
		[2592] = "",
	},
	[2584] = {
		[2575] = "",
		[2576] = "",
		[2577] = "",
		[2583] = "",
		[2585] = "",
		[2591] = "",
		[2592] = "",
		[2593] = "",
	},
	[2585] = {
		[2576] = "",
		[2577] = "",
		[2578] = "",
		[2584] = "",
		[2586] = "",
		[2592] = "",
		[2593] = "",
		[2594] = "",
	},
	[2586] = {
		[2577] = "",
		[2578] = "",
		[2579] = "",
		[2585] = "",
		[2587] = "",
		[2593] = "",
		[2594] = "",
		[2595] = "",
	},
	[2587] = {
		[2578] = "",
		[2579] = "",
		[2586] = "",
		[2594] = "",
		[2595] = "",
	},
	[2588] = {
		[2580] = "",
		[2581] = "",
		[2589] = "",
		[2596] = "",
		[2597] = "",
		[3091] = "",
		[3092] = "",
	},
	[2589] = {
		[2580] = "",
		[2581] = "",
		[2582] = "",
		[2588] = "",
		[2590] = "",
		[2596] = "",
		[2597] = "",
		[2598] = "",
	},
	[2590] = {
		[2581] = "",
		[2582] = "",
		[2583] = "",
		[2589] = "",
		[2591] = "",
		[2597] = "",
		[2598] = "",
		[2599] = "",
	},
	[2591] = {
		[2582] = "",
		[2583] = "",
		[2584] = "",
		[2590] = "",
		[2592] = "",
		[2598] = "",
		[2599] = "",
		[2600] = "",
	},
	[2592] = {
		[2583] = "",
		[2584] = "",
		[2585] = "",
		[2591] = "",
		[2593] = "",
		[2599] = "",
		[2600] = "",
		[2601] = "",
	},
	[2593] = {
		[2584] = "",
		[2585] = "",
		[2586] = "",
		[2592] = "",
		[2594] = "",
		[2600] = "",
		[2601] = "",
		[2602] = "",
	},
	[2594] = {
		[2585] = "",
		[2586] = "",
		[2587] = "",
		[2593] = "",
		[2595] = "",
		[2601] = "",
		[2602] = "",
		[2603] = "",
	},
	[2595] = {
		[2586] = "",
		[2587] = "",
		[2594] = "",
		[2602] = "",
		[2603] = "",
	},
	[2596] = {
		[2588] = "",
		[2589] = "",
		[2597] = "",
		[2604] = "",
		[2605] = "",
		[3092] = "",
	},
	[2597] = {
		[2588] = "",
		[2589] = "",
		[2590] = "",
		[2596] = "",
		[2598] = "",
		[2604] = "",
		[2605] = "",
		[2606] = "",
	},
	[2598] = {
		[2589] = "",
		[2590] = "",
		[2591] = "",
		[2597] = "",
		[2599] = "",
		[2605] = "",
		[2606] = "",
		[2607] = "",
	},
	[2599] = {
		[2590] = "",
		[2591] = "",
		[2592] = "",
		[2598] = "",
		[2600] = "",
		[2606] = "",
		[2607] = "",
		[2608] = "",
	},
	[2600] = {
		[2591] = "",
		[2592] = "",
		[2593] = "",
		[2599] = "",
		[2601] = "",
		[2607] = "",
		[2608] = "",
		[2609] = "",
	},
	[2601] = {
		[2592] = "",
		[2593] = "",
		[2594] = "",
		[2600] = "",
		[2602] = "",
		[2608] = "",
		[2609] = "",
		[2610] = "",
	},
	[2602] = {
		[2593] = "",
		[2594] = "",
		[2595] = "",
		[2601] = "",
		[2603] = "",
		[2609] = "",
		[2610] = "",
		[2611] = "",
	},
	[2603] = {
		[2594] = "",
		[2595] = "",
		[2602] = "",
		[2610] = "",
		[2611] = "",
	},
	[2604] = {
		[2596] = "",
		[2597] = "",
		[2605] = "",
		[2612] = "",
		[2613] = "",
		[3093] = "",
	},
	[2605] = {
		[2596] = "",
		[2597] = "",
		[2598] = "",
		[2604] = "",
		[2606] = "",
		[2612] = "",
		[2613] = "",
		[2614] = "",
	},
	[2606] = {
		[2597] = "",
		[2598] = "",
		[2599] = "",
		[2605] = "",
		[2607] = "",
		[2613] = "",
		[2614] = "",
		[2615] = "",
	},
	[2607] = {
		[2598] = "",
		[2599] = "",
		[2600] = "",
		[2606] = "",
		[2608] = "",
		[2614] = "",
		[2615] = "",
		[2616] = "",
	},
	[2608] = {
		[2599] = "",
		[2600] = "",
		[2601] = "",
		[2607] = "",
		[2609] = "",
		[2615] = "",
		[2616] = "",
		[2617] = "",
	},
	[2609] = {
		[2600] = "",
		[2601] = "",
		[2602] = "",
		[2608] = "",
		[2610] = "",
		[2616] = "",
		[2617] = "",
		[2618] = "",
	},
	[2610] = {
		[2601] = "",
		[2602] = "",
		[2603] = "",
		[2609] = "",
		[2611] = "",
		[2617] = "",
		[2618] = "",
		[2619] = "",
	},
	[2611] = {
		[2602] = "",
		[2603] = "",
		[2610] = "",
		[2618] = "",
		[2619] = "",
	},
	[2612] = {
		[2604] = "",
		[2605] = "",
		[2613] = "",
		[3093] = "",
		[3094] = "",
	},
	[2613] = {
		[2604] = "",
		[2605] = "",
		[2606] = "",
		[2612] = "",
		[2614] = "",
	},
	[2614] = {
		[2605] = "",
		[2606] = "",
		[2607] = "",
		[2613] = "",
		[2615] = "",
	},
	[2615] = {
		[2606] = "",
		[2607] = "",
		[2608] = "",
		[2614] = "",
		[2616] = "",
	},
	[2616] = {
		[2607] = "",
		[2608] = "",
		[2609] = "",
		[2615] = "",
		[2617] = "",
	},
	[2617] = {
		[2608] = "",
		[2609] = "",
		[2610] = "",
		[2616] = "",
		[2618] = "",
	},
	[2618] = {
		[2609] = "",
		[2610] = "",
		[2611] = "",
		[2617] = "",
		[2619] = "",
	},
	[2619] = {
		[2610] = "",
		[2611] = "",
		[2618] = "",
	},
	[2620] = {
		[2621] = "",
		[2635] = "",
		[2636] = "",
	},
	[2621] = {
		[2620] = "",
		[2622] = "",
		[2635] = "",
		[2636] = "",
		[2637] = "",
	},
	[2622] = {
		[2621] = "",
		[2623] = "",
		[2636] = "",
		[2637] = "",
		[2638] = "",
	},
	[2623] = {
		[2622] = "",
		[2624] = "",
		[2637] = "",
		[2638] = "",
		[2639] = "",
	},
	[2624] = {
		[2623] = "",
		[2625] = "",
		[2638] = "",
		[2639] = "",
		[2640] = "",
	},
	[2625] = {
		[2624] = "",
		[2626] = "",
		[2639] = "",
		[2640] = "",
		[2641] = "",
	},
	[2626] = {
		[2625] = "",
		[2627] = "",
		[2640] = "",
		[2641] = "",
		[2642] = "",
	},
	[2627] = {
		[2626] = "",
		[2628] = "",
		[2641] = "",
		[2642] = "",
		[2643] = "",
	},
	[2628] = {
		[2627] = "",
		[2629] = "",
		[2642] = "",
		[2643] = "",
		[2644] = "",
	},
	[2629] = {
		[2628] = "",
		[2630] = "",
		[2643] = "",
		[2644] = "",
		[2645] = "",
	},
	[2630] = {
		[2629] = "",
		[2631] = "",
		[2644] = "",
		[2645] = "",
		[2646] = "",
	},
	[2631] = {
		[2630] = "",
		[2632] = "",
		[2645] = "",
		[2646] = "",
		[2647] = "",
	},
	[2632] = {
		[2631] = "",
		[2633] = "",
		[2646] = "",
		[2647] = "",
		[2648] = "",
	},
	[2633] = {
		[2632] = "",
		[2647] = "",
		[2648] = "",
		[2649] = "",
	},
	[2635] = {
		[2620] = "",
		[2621] = "",
		[2636] = "",
		[2650] = "",
		[2651] = "",
	},
	[2636] = {
		[2620] = "",
		[2621] = "",
		[2622] = "",
		[2635] = "",
		[2637] = "",
		[2650] = "",
		[2651] = "",
		[2652] = "",
	},
	[2637] = {
		[2621] = "",
		[2622] = "",
		[2623] = "",
		[2636] = "",
		[2638] = "",
		[2651] = "",
		[2652] = "",
		[2653] = "",
	},
	[2638] = {
		[2622] = "",
		[2623] = "",
		[2624] = "",
		[2637] = "",
		[2639] = "",
		[2652] = "",
		[2653] = "",
		[2654] = "",
	},
	[2639] = {
		[2623] = "",
		[2624] = "",
		[2625] = "",
		[2638] = "",
		[2640] = "",
		[2653] = "",
		[2654] = "",
		[2655] = "",
	},
	[2640] = {
		[2624] = "",
		[2625] = "",
		[2626] = "",
		[2639] = "",
		[2641] = "",
		[2654] = "",
		[2655] = "",
		[2656] = "",
	},
	[2641] = {
		[2625] = "",
		[2626] = "",
		[2627] = "",
		[2640] = "",
		[2642] = "",
		[2655] = "",
		[2656] = "",
		[2657] = "",
	},
	[2642] = {
		[2626] = "",
		[2627] = "",
		[2628] = "",
		[2641] = "",
		[2643] = "",
		[2656] = "",
		[2657] = "",
		[2658] = "",
	},
	[2643] = {
		[2627] = "",
		[2628] = "",
		[2629] = "",
		[2642] = "",
		[2644] = "",
		[2657] = "",
		[2658] = "",
		[2659] = "",
	},
	[2644] = {
		[2628] = "",
		[2629] = "",
		[2630] = "",
		[2643] = "",
		[2645] = "",
		[2658] = "",
		[2659] = "",
		[2660] = "",
	},
	[2645] = {
		[2629] = "",
		[2630] = "",
		[2631] = "",
		[2644] = "",
		[2646] = "",
		[2659] = "",
		[2660] = "",
		[2661] = "",
	},
	[2646] = {
		[2630] = "",
		[2631] = "",
		[2632] = "",
		[2645] = "",
		[2647] = "",
		[2660] = "",
		[2661] = "",
		[2662] = "",
	},
	[2647] = {
		[2631] = "",
		[2632] = "",
		[2633] = "",
		[2646] = "",
		[2648] = "",
		[2661] = "",
		[2662] = "",
		[2663] = "",
	},
	[2648] = {
		[2632] = "",
		[2633] = "",
		[2647] = "",
		[2649] = "",
		[2662] = "",
		[2663] = "",
		[2664] = "",
	},
	[2649] = {
		[2633] = "",
		[2648] = "",
		[2663] = "",
		[2664] = "",
		[2807] = "",
		[3689] = "",
	},
	[2650] = {
		[2635] = "",
		[2636] = "",
		[2651] = "",
		[2665] = "",
		[2666] = "",
	},
	[2651] = {
		[2635] = "",
		[2636] = "",
		[2637] = "",
		[2650] = "",
		[2652] = "",
		[2665] = "",
		[2666] = "",
		[2667] = "",
	},
	[2652] = {
		[2636] = "",
		[2637] = "",
		[2638] = "",
		[2651] = "",
		[2653] = "",
		[2666] = "",
		[2667] = "",
		[2668] = "",
	},
	[2653] = {
		[2637] = "",
		[2638] = "",
		[2639] = "",
		[2652] = "",
		[2654] = "",
		[2667] = "",
		[2668] = "",
		[2669] = "",
	},
	[2654] = {
		[2638] = "",
		[2639] = "",
		[2640] = "",
		[2653] = "",
		[2655] = "",
		[2668] = "",
		[2669] = "",
		[2670] = "",
	},
	[2655] = {
		[2639] = "",
		[2640] = "",
		[2641] = "",
		[2654] = "",
		[2656] = "",
		[2669] = "",
		[2670] = "",
		[2671] = "",
	},
	[2656] = {
		[2640] = "",
		[2641] = "",
		[2642] = "",
		[2655] = "",
		[2657] = "",
		[2670] = "",
		[2671] = "",
		[2672] = "",
	},
	[2657] = {
		[2641] = "",
		[2642] = "",
		[2643] = "",
		[2656] = "",
		[2658] = "",
		[2671] = "",
		[2672] = "",
		[2673] = "",
	},
	[2658] = {
		[2642] = "",
		[2643] = "",
		[2644] = "",
		[2657] = "",
		[2659] = "",
		[2672] = "",
		[2673] = "",
		[2674] = "",
	},
	[2659] = {
		[2643] = "",
		[2644] = "",
		[2645] = "",
		[2658] = "",
		[2660] = "",
		[2673] = "",
		[2674] = "",
		[2675] = "",
	},
	[2660] = {
		[2644] = "",
		[2645] = "",
		[2646] = "",
		[2659] = "",
		[2661] = "",
		[2674] = "",
		[2675] = "",
		[2676] = "",
	},
	[2661] = {
		[2645] = "",
		[2646] = "",
		[2647] = "",
		[2660] = "",
		[2662] = "",
		[2675] = "",
		[2676] = "",
		[2677] = "",
	},
	[2662] = {
		[2646] = "",
		[2647] = "",
		[2648] = "",
		[2661] = "",
		[2663] = "",
		[2676] = "",
		[2677] = "",
		[2678] = "",
	},
	[2663] = {
		[2647] = "",
		[2648] = "",
		[2649] = "",
		[2662] = "",
		[2664] = "",
		[2677] = "",
		[2678] = "",
		[2679] = "",
	},
	[2664] = {
		[2648] = "",
		[2649] = "",
		[2663] = "",
		[2678] = "",
		[2679] = "",
		[2807] = "",
		[2808] = "",
		[3689] = "",
	},
	[2665] = {
		[2650] = "",
		[2651] = "",
		[2666] = "",
		[2680] = "",
		[2681] = "",
	},
	[2666] = {
		[2650] = "",
		[2651] = "",
		[2652] = "",
		[2665] = "",
		[2667] = "",
		[2680] = "",
		[2681] = "",
		[2682] = "",
	},
	[2667] = {
		[2651] = "",
		[2652] = "",
		[2653] = "",
		[2666] = "",
		[2668] = "",
		[2681] = "",
		[2682] = "",
		[2683] = "",
	},
	[2668] = {
		[2652] = "",
		[2653] = "",
		[2654] = "",
		[2667] = "",
		[2669] = "",
		[2682] = "",
		[2683] = "",
		[2684] = "",
	},
	[2669] = {
		[2653] = "",
		[2654] = "",
		[2655] = "",
		[2668] = "",
		[2670] = "",
		[2683] = "",
		[2684] = "",
		[2685] = "",
	},
	[2670] = {
		[2654] = "",
		[2655] = "",
		[2656] = "",
		[2669] = "",
		[2671] = "",
		[2684] = "",
		[2685] = "",
		[2686] = "",
	},
	[2671] = {
		[2655] = "",
		[2656] = "",
		[2657] = "",
		[2670] = "",
		[2672] = "",
		[2685] = "",
		[2686] = "",
		[2687] = "",
	},
	[2672] = {
		[2656] = "",
		[2657] = "",
		[2658] = "",
		[2671] = "",
		[2673] = "",
		[2686] = "",
		[2687] = "",
		[2688] = "",
	},
	[2673] = {
		[2657] = "",
		[2658] = "",
		[2659] = "",
		[2672] = "",
		[2674] = "",
		[2687] = "",
		[2688] = "",
		[2689] = "",
	},
	[2674] = {
		[2658] = "",
		[2659] = "",
		[2660] = "",
		[2673] = "",
		[2675] = "",
		[2688] = "",
		[2689] = "",
		[2690] = "",
	},
	[2675] = {
		[2659] = "",
		[2660] = "",
		[2661] = "",
		[2674] = "",
		[2676] = "",
		[2689] = "",
		[2690] = "",
		[2691] = "",
	},
	[2676] = {
		[2660] = "",
		[2661] = "",
		[2662] = "",
		[2675] = "",
		[2677] = "",
		[2690] = "",
		[2691] = "",
		[2692] = "",
	},
	[2677] = {
		[2661] = "",
		[2662] = "",
		[2663] = "",
		[2676] = "",
		[2678] = "",
		[2691] = "",
		[2692] = "",
		[2693] = "",
	},
	[2678] = {
		[2662] = "",
		[2663] = "",
		[2664] = "",
		[2677] = "",
		[2679] = "",
		[2692] = "",
		[2693] = "",
		[2694] = "",
	},
	[2679] = {
		[2663] = "",
		[2664] = "",
		[2678] = "",
		[2693] = "",
		[2694] = "",
		[2807] = "",
		[2808] = "",
	},
	[2680] = {
		[2665] = "",
		[2666] = "",
		[2681] = "",
		[2695] = "",
		[2696] = "",
	},
	[2681] = {
		[2665] = "",
		[2666] = "",
		[2667] = "",
		[2680] = "",
		[2682] = "",
		[2695] = "",
		[2696] = "",
		[2697] = "",
	},
	[2682] = {
		[2666] = "",
		[2667] = "",
		[2668] = "",
		[2681] = "",
		[2683] = "",
		[2696] = "",
		[2697] = "",
		[2698] = "",
	},
	[2683] = {
		[2667] = "",
		[2668] = "",
		[2669] = "",
		[2682] = "",
		[2684] = "",
		[2697] = "",
		[2698] = "",
		[2699] = "",
	},
	[2684] = {
		[2668] = "",
		[2669] = "",
		[2670] = "",
		[2683] = "",
		[2685] = "",
		[2698] = "",
		[2699] = "",
		[2700] = "",
	},
	[2685] = {
		[2669] = "",
		[2670] = "",
		[2671] = "",
		[2684] = "",
		[2686] = "",
		[2699] = "",
		[2700] = "",
		[2701] = "",
	},
	[2686] = {
		[2670] = "",
		[2671] = "",
		[2672] = "",
		[2685] = "",
		[2687] = "",
		[2700] = "",
		[2701] = "",
		[2702] = "",
	},
	[2687] = {
		[2671] = "",
		[2672] = "",
		[2673] = "",
		[2686] = "",
		[2688] = "",
		[2701] = "",
		[2702] = "",
		[2703] = "",
	},
	[2688] = {
		[2672] = "",
		[2673] = "",
		[2674] = "",
		[2687] = "",
		[2689] = "",
		[2702] = "",
		[2703] = "",
		[2704] = "",
	},
	[2689] = {
		[2673] = "",
		[2674] = "",
		[2675] = "",
		[2688] = "",
		[2690] = "",
		[2703] = "",
		[2704] = "",
		[2705] = "",
	},
	[2690] = {
		[2674] = "",
		[2675] = "",
		[2676] = "",
		[2689] = "",
		[2691] = "",
		[2704] = "",
		[2705] = "",
		[2706] = "",
	},
	[2691] = {
		[2675] = "",
		[2676] = "",
		[2677] = "",
		[2690] = "",
		[2692] = "",
		[2705] = "",
		[2706] = "",
		[2707] = "",
	},
	[2692] = {
		[2676] = "",
		[2677] = "",
		[2678] = "",
		[2691] = "",
		[2693] = "",
		[2706] = "",
		[2707] = "",
		[2708] = "",
	},
	[2693] = {
		[2677] = "",
		[2678] = "",
		[2679] = "",
		[2692] = "",
		[2694] = "",
		[2707] = "",
		[2708] = "",
		[2709] = "",
	},
	[2694] = {
		[2678] = "",
		[2679] = "",
		[2693] = "",
		[2708] = "",
		[2709] = "",
	},
	[2695] = {
		[2680] = "",
		[2681] = "",
		[2696] = "",
		[2710] = "",
		[2711] = "",
	},
	[2696] = {
		[2680] = "",
		[2681] = "",
		[2682] = "",
		[2695] = "",
		[2697] = "",
		[2710] = "",
		[2711] = "",
		[2712] = "",
	},
	[2697] = {
		[2681] = "",
		[2682] = "",
		[2683] = "",
		[2696] = "",
		[2698] = "",
		[2711] = "",
		[2712] = "",
		[2713] = "",
	},
	[2698] = {
		[2682] = "",
		[2683] = "",
		[2684] = "",
		[2697] = "",
		[2699] = "",
		[2712] = "",
		[2713] = "",
		[2714] = "",
	},
	[2699] = {
		[2683] = "",
		[2684] = "",
		[2685] = "",
		[2698] = "",
		[2700] = "",
		[2713] = "",
		[2714] = "",
		[2715] = "",
	},
	[2700] = {
		[2684] = "",
		[2685] = "",
		[2686] = "",
		[2699] = "",
		[2701] = "",
		[2714] = "",
		[2715] = "",
		[2716] = "",
	},
	[2701] = {
		[2685] = "",
		[2686] = "",
		[2687] = "",
		[2700] = "",
		[2702] = "",
		[2715] = "",
		[2716] = "",
		[2717] = "",
	},
	[2702] = {
		[2686] = "",
		[2687] = "",
		[2688] = "",
		[2701] = "",
		[2703] = "",
		[2716] = "",
		[2717] = "",
		[2718] = "",
	},
	[2703] = {
		[2687] = "",
		[2688] = "",
		[2689] = "",
		[2702] = "",
		[2704] = "",
		[2717] = "",
		[2718] = "",
		[2719] = "",
	},
	[2704] = {
		[2688] = "",
		[2689] = "",
		[2690] = "",
		[2703] = "",
		[2705] = "",
		[2718] = "",
		[2719] = "",
		[2720] = "",
	},
	[2705] = {
		[2689] = "",
		[2690] = "",
		[2691] = "",
		[2704] = "",
		[2706] = "",
		[2719] = "",
		[2720] = "",
		[2721] = "",
	},
	[2706] = {
		[2690] = "",
		[2691] = "",
		[2692] = "",
		[2705] = "",
		[2707] = "",
		[2720] = "",
		[2721] = "",
		[2722] = "",
	},
	[2707] = {
		[2691] = "",
		[2692] = "",
		[2693] = "",
		[2706] = "",
		[2708] = "",
		[2721] = "",
		[2722] = "",
		[2723] = "",
	},
	[2708] = {
		[2692] = "",
		[2693] = "",
		[2694] = "",
		[2707] = "",
		[2709] = "",
		[2722] = "",
		[2723] = "",
		[2724] = "",
	},
	[2709] = {
		[2693] = "",
		[2694] = "",
		[2708] = "",
		[2723] = "",
		[2724] = "",
	},
	[2710] = {
		[2695] = "",
		[2696] = "",
		[2711] = "",
	},
	[2711] = {
		[2695] = "",
		[2696] = "",
		[2697] = "",
		[2710] = "",
		[2712] = "",
	},
	[2712] = {
		[2696] = "",
		[2697] = "",
		[2698] = "",
		[2711] = "",
		[2713] = "",
	},
	[2713] = {
		[2697] = "",
		[2698] = "",
		[2699] = "",
		[2712] = "",
		[2714] = "",
	},
	[2714] = {
		[2698] = "",
		[2699] = "",
		[2700] = "",
		[2713] = "",
		[2715] = "",
	},
	[2715] = {
		[2699] = "",
		[2700] = "",
		[2701] = "",
		[2714] = "",
		[2716] = "",
	},
	[2716] = {
		[1208] = "",
		[1209] = "",
		[2700] = "",
		[2701] = "",
		[2702] = "",
		[2715] = "",
		[2717] = "",
	},
	[2717] = {
		[1208] = "",
		[1209] = "",
		[1210] = "",
		[2701] = "",
		[2702] = "",
		[2703] = "",
		[2716] = "",
		[2718] = "",
	},
	[2718] = {
		[1209] = "",
		[1210] = "",
		[2702] = "",
		[2703] = "",
		[2704] = "",
		[2717] = "",
		[2719] = "",
	},
	[2719] = {
		[2703] = "",
		[2704] = "",
		[2705] = "",
		[2718] = "",
		[2720] = "",
	},
	[2720] = {
		[2704] = "",
		[2705] = "",
		[2706] = "",
		[2719] = "",
		[2721] = "",
	},
	[2721] = {
		[2705] = "",
		[2706] = "",
		[2707] = "",
		[2720] = "",
		[2722] = "",
	},
	[2722] = {
		[2706] = "",
		[2707] = "",
		[2708] = "",
		[2721] = "",
		[2723] = "",
	},
	[2723] = {
		[2707] = "",
		[2708] = "",
		[2709] = "",
		[2722] = "",
		[2724] = "",
	},
	[2724] = {
		[2708] = "",
		[2709] = "",
		[2723] = "",
	},
	[2725] = {
		[2804] = "",
		[2840] = "",
		[2843] = "",
	},
	[2726] = {
		[3076] = "",
		[3077] = "",
		[3078] = "",
		[3079] = "",
	},
	[2727] = {
		[255] = "",
		[256] = "",
		[263] = "",
		[264] = "",
	},
	[2728] = {
		[199] = "",
		[207] = "",
		[318] = "Jump",
	},
	[2729] = {
		[2319] = "",
		[2326] = "",
		[2333] = "",
		[2730] = "Jump",
	},
	[2730] = {
		[2321] = "",
		[2729] = "",
		[2731] = "",
		[2734] = "",
		[2736] = "",
		[2738] = "",
		[2739] = "",
	},
	[2731] = {
		[2321] = "",
		[2730] = "",
		[2738] = "",
		[2739] = "",
		[2793] = "",
		[2794] = "",
	},
	[2732] = {
		[2733] = "",
	},
	[2733] = {
		[2732] = "",
		[2734] = "",
		[2735] = "",
	},
	[2734] = {
		[2729] = "",
		[2730] = "",
		[2733] = "",
		[2735] = "",
		[2739] = "",
	},
	[2735] = {
		[2729] = "",
		[2733] = "",
		[2734] = "",
		[2736] = "",
	},
	[2736] = {
		[2730] = "",
		[2735] = "",
		[2737] = "",
		[2739] = "",
	},
	[2737] = {
		[2736] = "",
		[2738] = "",
		[2739] = "",
	},
	[2738] = {
		[2730] = "",
		[2731] = "",
		[2737] = "",
		[2739] = "",
		[2744] = "",
	},
	[2739] = {
		[2730] = "",
		[2731] = "",
		[2734] = "",
		[2736] = "",
		[2737] = "",
		[2738] = "",
	},
	[2740] = {
		[2732] = "",
		[2734] = "",
		[2735] = "",
	},
	[2741] = {
		[2735] = "",
		[2736] = "",
		[2740] = "",
		[2742] = "",
	},
	[2742] = {
		[2735] = "",
		[2736] = "",
		[2741] = "",
	},
	[2743] = {
		[2737] = "",
		[2744] = "",
		[2745] = "",
		[2746] = "",
	},
	[2744] = {
		[2738] = "",
		[2743] = "",
		[2745] = "",
		[2746] = "",
	},
	[2745] = {
		[1] = "",
		[8] = "",
		[15] = "",
		[2737] = "",
		[2743] = "",
		[2744] = "",
		[2746] = "",
		[2768] = "",
	},
	[2746] = {
		[2743] = "",
		[2744] = "",
		[2745] = "",
		[2746] = "",
		[2767] = "",
		[2768] = "",
	},
	[2747] = {
		[2748] = "",
		[2752] = "",
	},
	[2748] = {
		[2747] = "",
		[2749] = "",
		[2751] = "",
		[2752] = "",
	},
	[2749] = {
		[2748] = "",
		[2751] = "",
	},
	[2750] = {
		[2751] = "",
		[2754] = "",
		[2755] = "",
	},
	[2751] = {
		[2748] = "",
		[2749] = "",
		[2750] = "",
		[2752] = "",
		[2753] = "",
		[2754] = "",
		[2755] = "",
	},
	[2752] = {
		[2747] = "",
		[2748] = "",
		[2751] = "",
		[2753] = "",
		[2754] = "",
	},
	[2753] = {
		[2751] = "",
		[2752] = "",
		[2754] = "",
		[2769] = "",
		[2770] = "",
	},
	[2754] = {
		[2750] = "",
		[2751] = "",
		[2752] = "",
		[2753] = "",
		[2755] = "",
	},
	[2755] = {
		[2750] = "",
		[2751] = "",
		[2754] = "",
		[2766] = "",
	},
	[2756] = {
		[2757] = "",
		[2759] = "",
	},
	[2757] = {
		[2756] = "",
		[2758] = "",
	},
	[2758] = {
		[2757] = "",
		[2759] = "",
		[2760] = "",
		[2761] = "",
	},
	[2759] = {
		[2756] = "",
		[2758] = "",
		[2760] = "",
		[2761] = "",
	},
	[2760] = {
		[2758] = "",
		[2759] = "",
		[2761] = "",
		[2767] = "",
	},
	[2761] = {
		[2758] = "",
		[2759] = "",
		[2760] = "",
		[2762] = "",
		[2767] = "",
	},
	[2762] = {
		[22] = "",
		[2761] = "",
		[2763] = "",
		[2767] = "",
		[2768] = "",
	},
	[2763] = {
		[22] = "",
		[23] = "",
		[31] = "",
		[38] = "",
		[2762] = "",
		[2764] = "",
		[2766] = "",
	},
	[2764] = {
		[38] = "",
		[2763] = "",
		[2765] = "",
		[2790] = "",
		[2791] = "",
	},
	[2765] = {
		[38] = "",
		[39] = "",
		[40] = "",
		[2764] = "",
		[2783] = "",
		[2790] = "",
		[2791] = "",
	},
	[2766] = {
		[38] = "",
		[2755] = "",
		[2762] = "",
		[2763] = "",
		[2764] = "",
	},
	[2767] = {
		[2746] = "",
		[2760] = "",
		[2761] = "",
		[2762] = "",
		[2768] = "",
	},
	[2768] = {
		[8] = "",
		[15] = "",
		[22] = "",
		[2745] = "",
		[2746] = "",
		[2762] = "",
		[2767] = "",
	},
	[2769] = {
		[2770] = "",
		[2783] = "",
	},
	[2770] = {
		[2769] = "",
		[2771] = "",
		[2785] = "",
	},
	[2771] = {
		[2770] = "",
		[2772] = "",
		[2785] = "",
	},
	[2772] = {
		[2771] = "",
		[2773] = "",
	},
	[2773] = {
		[2772] = "",
		[2774] = "",
	},
	[2774] = {
		[2773] = "",
		[2775] = "",
	},
	[2775] = {
		[2774] = "",
		[2776] = "",
	},
	[2776] = {
		[4] = "",
		[5] = "",
		[6] = "",
		[2775] = "",
		[2777] = "",
	},
	[2777] = {
		[4] = "",
		[5] = "",
		[6] = "",
		[2776] = "",
		[2778] = "Jump1",
	},
	[2778] = {
		[2] = "",
		[3] = "",
		[4] = "",
		[5] = "",
		[2777] = "",
		[2779] = "",
		[2782] = "",
	},
	[2779] = {
		[2778] = "",
		[2780] = "",
		[2781] = "",
		[2782] = "",
	},
	[2780] = {
		[2737] = "",
		[2744] = "",
		[2779] = "",
		[2781] = "",
		[2782] = "",
	},
	[2781] = {
		[2744] = "",
		[2779] = "Jump",
	},
	[2782] = {
		[8] = "",
		[9] = "",
		[10] = "",
		[11] = "",
		[2778] = "",
		[2779] = "",
		[2780] = "",
	},
	[2783] = {
		[2765] = "",
		[2769] = "",
		[2784] = "",
		[2789] = "",
		[2791] = "",
	},
	[2784] = {
		[2783] = "",
		[2785] = "",
		[2789] = "",
		[2791] = "",
	},
	[2785] = {
		[2770] = "",
		[2771] = "",
		[2784] = "",
		[2786] = "",
	},
	[2786] = {
		[2785] = "",
		[2787] = "",
		[2789] = "",
	},
	[2787] = {
		[41] = "",
		[42] = "",
		[2786] = "",
		[2788] = "",
	},
	[2788] = {
		[40] = "",
		[41] = "",
		[42] = "",
		[2787] = "",
		[2789] = "",
		[2790] = "",
	},
	[2789] = {
		[2783] = "",
		[2784] = "",
		[2786] = "",
		[2788] = "",
		[2790] = "",
	},
	[2790] = {
		[38] = "",
		[39] = "",
		[40] = "",
		[41] = "",
		[2764] = "",
		[2765] = "",
		[2788] = "",
		[2789] = "",
		[2791] = "",
	},
	[2791] = {
		[38] = "",
		[39] = "",
		[2764] = "",
		[2765] = "",
		[2783] = "",
		[2784] = "",
		[2790] = "",
	},
	[2792] = {},
	[2793] = {
		[2320] = "",
		[2321] = "",
		[2333] = "",
		[2731] = "Jump",
	},
	[2794] = {
		[2321] = "",
		[2731] = "Jump",
	},
	[2795] = {
		[2338] = "",
	},
	[2796] = {
		[2360] = "",
		[2797] = "",
		[2846] = "",
		[2850] = "",
		[2855] = "",
		[2856] = "",
		[3619] = "",
	},
	[2797] = {
		[2796] = "",
		[2798] = "",
		[2802] = "",
		[2845] = "",
		[2850] = "",
		[3619] = "",
	},
	[2798] = {
		[2797] = "",
		[2799] = "",
		[2800] = "",
		[2801] = "",
		[2844] = "",
		[2845] = "",
		[2857] = "",
		[3619] = "",
	},
	[2799] = {
		[2798] = "",
		[2800] = "",
		[2801] = "",
	},
	[2800] = {
		[2798] = "",
		[2799] = "",
		[2801] = "",
		[2844] = "",
	},
	[2801] = {
		[2798] = "",
		[2799] = "",
		[2800] = "",
		[2802] = "",
		[2843] = "",
		[2844] = "",
		[2845] = "",
	},
	[2802] = {
		[2797] = "",
		[2801] = "",
		[2803] = "",
		[2843] = "",
		[2845] = "",
		[3619] = "",
	},
	[2803] = {
		[2802] = "",
	},
	[2804] = {
		[1996] = "",
		[1997] = "",
		[2347] = "",
		[2350] = "",
		[2351] = "",
		[2353] = "",
		[2354] = "",
		[2725] = "",
		[2842] = "",
		[2844] = "",
		[2852] = "",
		[2853] = "",
	},
	[2805] = {
		[2349] = "",
		[2352] = "",
		[2355] = "",
		[2807] = "",
		[3689] = "",
	},
	[2807] = {
		[2355] = "",
		[2358] = "",
		[2649] = "",
		[2664] = "",
		[2679] = "",
		[2805] = "",
		[2808] = "",
		[3689] = "",
	},
	[2808] = {
		[2203] = "",
		[2204] = "",
		[2355] = "",
		[2358] = "",
		[2664] = "",
		[2679] = "",
		[2807] = "",
	},
	[2809] = {
		[872] = "",
		[2238] = "",
		[2245] = "",
		[2810] = "",
		[2812] = "",
		[2813] = "",
	},
	[2810] = {
		[870] = "",
		[871] = "",
		[872] = "",
		[2809] = "",
		[2811] = "",
		[2812] = "",
		[2813] = "",
		[2817] = "",
	},
	[2811] = {
		[869] = "",
		[870] = "",
		[871] = "",
		[2810] = "",
		[2813] = "",
		[2817] = "",
	},
	[2812] = {
		[2224] = "",
		[2231] = "",
		[2238] = "",
		[2809] = "",
		[2810] = "",
		[2813] = "",
		[2814] = "",
		[2815] = "",
	},
	[2813] = {
		[2809] = "",
		[2810] = "",
		[2811] = "",
		[2812] = "",
		[2814] = "",
		[2815] = "",
	},
	[2814] = {
		[2231] = "",
		[2812] = "",
		[2813] = "",
		[2815] = "",
	},
	[2815] = {
		[2812] = "",
		[2813] = "",
		[2814] = "",
		[2816] = "",
	},
	[2816] = {
		[2815] = "",
		[2817] = "",
	},
	[2817] = {
		[2810] = "",
		[2811] = "",
		[2816] = "",
	},
	[2818] = {
		[2183] = "",
		[2187] = "",
		[2191] = "",
		[2361] = "",
		[2819] = "",
		[2821] = "",
		[2822] = "",
	},
	[2819] = {
		[2179] = "",
		[2183] = "",
		[2187] = "",
		[2818] = "",
		[2820] = "",
		[2821] = "",
		[2822] = "",
		[2823] = "",
	},
	[2820] = {
		[1318] = "",
		[1319] = "",
		[2179] = "",
		[2819] = "",
		[2822] = "",
		[2823] = "",
	},
	[2821] = {
		[283] = "",
		[2362] = "",
		[2818] = "",
		[2819] = "",
		[2822] = "",
		[2824] = "",
		[2825] = "",
	},
	[2822] = {
		[2818] = "",
		[2819] = "",
		[2820] = "",
		[2821] = "",
		[2823] = "",
		[2824] = "",
		[2825] = "",
		[2826] = "",
	},
	[2823] = {
		[1305] = "",
		[1307] = "",
		[2819] = "",
		[2820] = "",
		[2822] = "",
		[2825] = "",
		[2826] = "",
	},
	[2824] = {
		[282] = "",
		[283] = "",
		[2362] = "",
		[2821] = "",
		[2822] = "",
		[2825] = "",
		[2827] = "",
		[2828] = "",
	},
	[2825] = {
		[2821] = "",
		[2822] = "",
		[2823] = "",
		[2824] = "",
		[2826] = "",
		[2827] = "",
		[2828] = "",
		[2829] = "",
	},
	[2826] = {
		[1305] = "",
		[1306] = "",
		[2822] = "",
		[2823] = "",
		[2825] = "",
		[2828] = "",
		[2829] = "",
	},
	[2827] = {
		[282] = "",
		[283] = "",
		[2361] = "",
		[2824] = "",
		[2825] = "",
		[2828] = "",
		[2830] = "",
		[2831] = "",
	},
	[2828] = {
		[2824] = "",
		[2825] = "",
		[2826] = "",
		[2827] = "",
		[2829] = "",
		[2830] = "",
		[2831] = "",
		[2832] = "",
	},
	[2829] = {
		[1304] = "",
		[1305] = "",
		[2825] = "",
		[2826] = "",
		[2828] = "",
		[2831] = "",
		[2832] = "",
	},
	[2830] = {
		[281] = "",
		[283] = "",
		[2827] = "",
		[2828] = "",
		[2831] = "",
		[2833] = "",
		[2834] = "",
	},
	[2831] = {
		[2827] = "",
		[2828] = "",
		[2829] = "",
		[2830] = "",
		[2832] = "",
		[2833] = "",
		[2834] = "",
		[2835] = "",
	},
	[2832] = {
		[1303] = "",
		[1304] = "",
		[2828] = "",
		[2829] = "",
		[2831] = "",
		[2834] = "",
		[2835] = "",
	},
	[2833] = {
		[280] = "",
		[281] = "",
		[2830] = "",
		[2831] = "",
		[2834] = "",
		[2836] = "",
		[2837] = "",
	},
	[2834] = {
		[2830] = "",
		[2831] = "",
		[2832] = "",
		[2833] = "",
		[2835] = "",
		[2836] = "",
		[2837] = "",
		[2839] = "",
	},
	[2835] = {
		[2831] = "",
		[2832] = "",
		[2834] = "",
		[2837] = "",
		[2838] = "",
	},
	[2836] = {
		[2459] = "",
		[2468] = "",
		[2833] = "",
		[2834] = "",
		[2837] = "",
	},
	[2837] = {
		[2450] = "",
		[2459] = "",
		[2468] = "",
		[2833] = "",
		[2834] = "",
		[2835] = "",
		[2836] = "",
		[2839] = "",
	},
	[2838] = {
		[1302] = "",
		[2835] = "",
		[2839] = "",
	},
	[2839] = {
		[2450] = "",
		[2459] = "",
		[2834] = "",
		[2837] = "",
		[2838] = "",
	},
	[2840] = {
		[2725] = "",
		[2841] = "",
		[2842] = "",
		[2843] = "",
		[2844] = "",
	},
	[2841] = {
		[2840] = "",
		[2842] = "",
		[3466] = "",
	},
	[2842] = {
		[1995] = "",
		[1997] = "",
		[2804] = "",
		[2840] = "",
		[2841] = "",
		[2843] = "",
		[2844] = "",
		[2845] = "",
		[3466] = "",
	},
	[2843] = {
		[2725] = "",
		[2801] = "",
		[2802] = "",
		[2840] = "",
		[2842] = "",
		[2844] = "",
		[2845] = "",
	},
	[2844] = {
		[2798] = "",
		[2800] = "",
		[2801] = "",
		[2804] = "",
		[2840] = "",
		[2842] = "",
		[2843] = "",
		[2853] = "",
	},
	[2845] = {
		[2797] = "",
		[2798] = "",
		[2801] = "",
		[2802] = "",
		[2842] = "",
		[2843] = "",
		[3619] = "",
	},
	[2846] = {
		[2208] = "",
		[2215] = "",
		[2796] = "Jump",
		[2857] = "Jump",
	},
	[2847] = {
		[2282] = "",
		[2289] = "",
		[2848] = "",
		[2849] = "",
	},
	[2848] = {
		[2273] = "",
		[2274] = "",
		[2280] = "",
		[2287] = "",
		[2847] = "",
		[2849] = "",
	},
	[2849] = {
		[2280] = "",
		[2287] = "",
		[2294] = "",
		[2295] = "",
		[2847] = "",
		[2848] = "",
	},
	[2850] = {
		[2360] = "",
		[2796] = "",
		[2797] = "",
		[2858] = "",
	},
	[2851] = {
		[2354] = "",
		[2357] = "",
		[2858] = "",
	},
	[2852] = {
		[2804] = "",
		[2853] = "",
	},
	[2853] = {
		[2804] = "",
		[2844] = "",
		[2852] = "",
	},
	[2854] = {
		[288] = "",
		[293] = "",
		[298] = "",
		[2363] = "",
		[2364] = "",
		[2366] = "",
	},
	[2855] = {
		[2207] = "",
		[2360] = "",
		[2796] = "",
	},
	[2856] = {
		[2207] = "",
		[2208] = "",
		[2796] = "Jump",
	},
	[2857] = {
		[2798] = "",
		[2846] = "",
	},
	[2858] = {
		[2354] = "",
		[2357] = "",
		[2360] = "",
		[2850] = "",
		[2851] = "",
	},
	[2859] = {
		[921] = "",
		[922] = "",
		[2371] = "",
	},
	[2860] = {
		[643] = "",
		[644] = "",
		[653] = "",
		[654] = "",
		[2382] = "",
	},
	[2861] = {
		[2367] = "",
		[2374] = "",
		[2381] = "",
	},
	[2862] = {
		[751] = "",
		[752] = "",
		[760] = "",
		[761] = "",
	},
	[2863] = {
		[753] = "",
		[754] = "",
		[761] = "",
		[2864] = "",
		[2869] = "",
		[2872] = "",
		[2873] = "",
	},
	[2864] = {
		[761] = "",
		[763] = "",
		[2863] = "",
		[2869] = "",
		[2872] = "",
		[2873] = "",
	},
	[2865] = {
		[758] = "",
		[2866] = "",
		[2870] = "",
		[2871] = "",
	},
	[2866] = {
		[757] = "",
		[758] = "",
		[2865] = "",
		[2867] = "",
		[2870] = "",
		[2871] = "",
		[2872] = "",
	},
	[2867] = {
		[756] = "",
		[757] = "",
		[758] = "",
		[2866] = "",
		[2868] = "",
		[2871] = "",
		[2872] = "",
		[2873] = "",
	},
	[2868] = {
		[755] = "",
		[756] = "",
		[757] = "",
		[2867] = "",
		[2869] = "",
		[2872] = "",
		[2873] = "",
	},
	[2869] = {
		[754] = "",
		[755] = "",
		[756] = "",
		[2863] = "",
		[2864] = "",
		[2868] = "",
		[2873] = "",
	},
	[2870] = {
		[2865] = "",
		[2866] = "",
		[2871] = "",
	},
	[2871] = {
		[2865] = "",
		[2866] = "",
		[2867] = "",
		[2870] = "",
		[2872] = "",
	},
	[2872] = {
		[2863] = "",
		[2864] = "",
		[2866] = "",
		[2867] = "",
		[2868] = "",
		[2871] = "",
		[2873] = "",
		[2874] = "Jump1",
	},
	[2873] = {
		[2863] = "",
		[2864] = "",
		[2867] = "",
		[2868] = "",
		[2869] = "",
		[2872] = "",
		[2878] = "Jump1",
	},
	[2874] = {
		[777] = "",
		[2871] = "",
		[2872] = "",
		[2873] = "",
	},
	[2875] = {
		[2381] = "",
	},
	[2876] = {
		[2383] = "",
	},
	[2877] = {
		[2859] = "Reset",
	},
	[2878] = {
		[777] = "",
		[779] = "",
		[2873] = "",
	},
	[2879] = {
		[361] = "",
		[362] = "",
		[363] = "",
		[2880] = "",
		[2881] = "",
	},
	[2880] = {
		[360] = "",
		[361] = "",
		[362] = "",
		[2879] = "",
		[2881] = "",
	},
	[2881] = {
		[364] = "",
		[365] = "",
		[366] = "",
		[2879] = "",
		[2880] = "",
		[2882] = "",
	},
	[2882] = {
		[365] = "",
		[366] = "",
		[2881] = "",
	},
	[2883] = {
		[367] = "",
		[371] = "",
		[2884] = "",
	},
	[2884] = {
		[371] = "",
		[375] = "",
		[2883] = "",
		[2885] = "",
	},
	[2885] = {
		[373] = "",
		[375] = "",
		[379] = "",
		[2884] = "",
	},
	[2886] = {
		[384] = "",
		[2887] = "",
		[2888] = "",
	},
	[2887] = {
		[380] = "",
		[384] = "",
		[2886] = "",
	},
	[2888] = {
		[381] = "",
		[382] = "",
		[2886] = "",
		[2889] = "",
	},
	[2889] = {
		[2888] = "",
		[2890] = "",
	},
	[2890] = {
		[2889] = "",
		[2891] = "",
	},
	[2891] = {
		[2890] = "",
		[2892] = "",
		[2894] = "",
	},
	[2892] = {
		[390] = "",
		[2891] = "",
		[2894] = "",
		[2896] = "",
	},
	[2893] = {
		[2890] = "",
	},
	[2894] = {
		[390] = "",
		[2890] = "",
		[2891] = "",
		[2892] = "",
		[2895] = "Jump1",
		[2896] = "",
	},
	[2895] = {
		[390] = "",
		[393] = "",
		[396] = "",
		[2890] = "",
		[2894] = "",
	},
	[2896] = {
		[390] = "",
		[2892] = "",
		[2894] = "",
	},
	[2897] = {
		[355] = "",
		[356] = "",
		[360] = "",
	},
	[2898] = {
		[355] = "",
		[356] = "",
		[357] = "",
	},
	[2899] = {
		[356] = "",
		[357] = "",
		[358] = "",
	},
	[2900] = {
		[362] = "",
		[363] = "",
		[741] = "",
		[750] = "",
		[751] = "",
	},
	[2901] = {
		[355] = "",
		[356] = "",
		[357] = "",
	},
	[2902] = {
		[1257] = "",
		[1268] = "",
		[1279] = "",
		[2396] = "",
		[2405] = "",
		[2414] = "",
		[2423] = "",
		[2432] = "",
		[2903] = "",
	},
	[2903] = {
		[161] = "",
		[162] = "",
		[1246] = "",
		[1257] = "",
		[1268] = "",
		[2396] = "",
		[2405] = "",
		[2902] = "",
	},
	[2904] = {
		[165] = "",
		[166] = "",
		[169] = "",
		[197] = "",
	},
	[2905] = {
		[95] = "",
		[96] = "",
		[100] = "",
		[171] = "",
		[2906] = "",
	},
	[2906] = {
		[90] = "",
		[169] = "",
		[2905] = "",
		[2907] = "",
	},
	[2907] = {
		[167] = "",
		[340] = "",
		[345] = "",
		[350] = "",
		[355] = "",
		[360] = "",
		[2904] = "",
		[2906] = "",
		[2908] = "",
		[2909] = "",
	},
	[2908] = {
		[2907] = "",
		[2909] = "",
		[2911] = "",
		[2916] = "",
	},
	[2909] = {
		[345] = "",
		[350] = "",
		[355] = "",
		[360] = "",
		[2907] = "",
		[2908] = "",
		[2910] = "",
	},
	[2910] = {
		[350] = "",
		[355] = "",
		[360] = "",
		[2909] = "",
		[2916] = "",
	},
	[2911] = {
		[2908] = "",
		[2912] = "",
		[2916] = "",
		[2917] = "",
	},
	[2912] = {
		[2911] = "",
		[2913] = "",
		[2917] = "",
		[2918] = "",
	},
	[2913] = {
		[2912] = "",
		[2914] = "",
		[2917] = "",
		[2918] = "",
		[2919] = "",
	},
	[2914] = {
		[2913] = "",
		[2915] = "",
		[2918] = "",
		[2919] = "",
		[2920] = "",
	},
	[2915] = {
		[1810] = "",
		[1815] = "",
		[2914] = "",
		[2919] = "",
		[2920] = "",
		[2921] = "",
		[2922] = "",
	},
	[2916] = {
		[2908] = "",
		[2910] = "",
		[2911] = "",
		[2917] = "",
	},
	[2917] = {
		[2911] = "",
		[2912] = "",
		[2913] = "",
		[2916] = "",
		[2918] = "",
	},
	[2918] = {
		[2912] = "",
		[2913] = "",
		[2914] = "",
		[2917] = "",
		[2919] = "",
		[2922] = "",
	},
	[2919] = {
		[2913] = "",
		[2914] = "",
		[2915] = "",
		[2918] = "",
		[2920] = "",
		[2922] = "",
	},
	[2920] = {
		[1805] = "",
		[1810] = "",
		[1815] = "",
		[2914] = "",
		[2915] = "",
		[2919] = "",
		[2921] = "",
		[2922] = "",
	},
	[2921] = {
		[1800] = "",
		[1805] = "",
		[1810] = "",
		[2915] = "",
		[2920] = "",
		[2922] = "",
	},
	[2922] = {
		[2915] = "",
		[2918] = "",
		[2919] = "",
		[2920] = "",
		[2921] = "",
		[2923] = "",
	},
	[2923] = {
		[2917] = "",
		[2918] = "",
		[2919] = "",
		[2922] = "",
		[2924] = "",
	},
	[2924] = {
		[2917] = "",
		[2918] = "",
		[2923] = "",
		[2925] = "Jump",
	},
	[2925] = {
		[2908] = "",
		[2910] = "",
		[2911] = "",
		[2912] = "",
		[2917] = "",
		[2918] = "",
		[2924] = "",
		[2926] = "",
	},
	[2926] = {
		[2908] = "",
		[2910] = "",
		[2911] = "",
		[2912] = "",
		[2925] = "",
		[2927] = "",
		[2928] = "",
	},
	[2927] = {
		[2926] = "",
		[2928] = "",
		[2929] = "",
	},
	[2928] = {
		[354] = "",
		[360] = "",
		[2910] = "",
		[2916] = "",
		[2926] = "",
		[2927] = "",
	},
	[2929] = {
		[2927] = "",
		[2930] = "",
		[2937] = "",
		[2938] = "",
	},
	[2930] = {
		[2929] = "",
		[2931] = "",
		[2936] = "",
		[2937] = "",
		[2938] = "",
	},
	[2931] = {
		[2930] = "",
		[2932] = "",
		[2935] = "",
		[2936] = "",
		[2937] = "",
	},
	[2932] = {
		[2931] = "",
		[2933] = "",
		[2934] = "",
		[2935] = "",
		[2936] = "",
	},
	[2933] = {
		[2932] = "",
		[2934] = "",
		[2935] = "",
	},
	[2934] = {
		[2932] = "",
		[2933] = "",
		[2935] = "",
		[2941] = "",
		[2942] = "",
	},
	[2935] = {
		[2931] = "",
		[2932] = "",
		[2933] = "",
		[2934] = "",
		[2936] = "",
		[2940] = "",
		[2941] = "",
		[2942] = "",
	},
	[2936] = {
		[2930] = "",
		[2931] = "",
		[2932] = "",
		[2935] = "",
		[2937] = "",
		[2939] = "",
		[2940] = "",
		[2941] = "",
	},
	[2937] = {
		[2929] = "",
		[2930] = "",
		[2931] = "",
		[2936] = "",
		[2938] = "",
		[2939] = "",
		[2940] = "",
	},
	[2938] = {
		[2929] = "",
		[2930] = "",
		[2937] = "",
		[2939] = "",
	},
	[2939] = {
		[2936] = "",
		[2937] = "",
		[2938] = "",
		[2940] = "",
		[2945] = "",
		[2946] = "",
	},
	[2940] = {
		[2935] = "",
		[2936] = "",
		[2937] = "",
		[2939] = "",
		[2941] = "",
		[2944] = "",
		[2945] = "",
		[2946] = "",
	},
	[2941] = {
		[2934] = "",
		[2935] = "",
		[2936] = "",
		[2940] = "",
		[2942] = "",
		[2943] = "",
		[2944] = "",
		[2945] = "",
	},
	[2942] = {
		[2934] = "",
		[2935] = "",
		[2941] = "",
		[2943] = "",
		[2944] = "",
	},
	[2943] = {
		[2941] = "",
		[2942] = "",
		[2944] = "",
		[2945] = "",
		[2950] = "",
		[2951] = "",
	},
	[2944] = {
		[2940] = "",
		[2941] = "",
		[2942] = "",
		[2943] = "",
		[2945] = "",
		[2949] = "",
		[2950] = "",
		[2951] = "",
	},
	[2945] = {
		[2939] = "",
		[2940] = "",
		[2941] = "",
		[2943] = "",
		[2944] = "",
		[2946] = "",
		[2948] = "",
		[2949] = "",
		[2950] = "",
	},
	[2946] = {
		[2939] = "",
		[2940] = "",
		[2945] = "",
		[2947] = "",
		[2948] = "",
		[2949] = "",
	},
	[2947] = {
		[2946] = "",
		[2948] = "",
		[2949] = "",
		[2955] = "",
	},
	[2948] = {
		[2945] = "",
		[2946] = "",
		[2947] = "",
		[2949] = "",
		[2954] = "",
		[2955] = "",
	},
	[2949] = {
		[2944] = "",
		[2945] = "",
		[2946] = "",
		[2947] = "",
		[2948] = "",
		[2950] = "",
		[2952] = "",
		[2953] = "",
		[2954] = "",
		[2955] = "",
	},
	[2950] = {
		[2943] = "",
		[2944] = "",
		[2945] = "",
		[2949] = "",
		[2951] = "",
		[2952] = "",
		[2953] = "",
		[2954] = "",
	},
	[2951] = {
		[2943] = "",
		[2944] = "",
		[2950] = "",
		[2952] = "",
		[2953] = "",
	},
	[2952] = {
		[2949] = "",
		[2950] = "",
		[2951] = "",
		[2953] = "",
	},
	[2953] = {
		[2949] = "",
		[2950] = "",
		[2951] = "",
		[2952] = "",
		[2954] = "",
	},
	[2954] = {
		[2948] = "",
		[2949] = "",
		[2950] = "",
		[2953] = "",
		[2955] = "",
	},
	[2955] = {
		[2947] = "",
		[2948] = "",
		[2949] = "",
		[2954] = "",
	},
	[2956] = {
		[359] = "",
		[360] = "",
		[2957] = "",
	},
	[2957] = {
		[2956] = "",
		[2958] = "",
	},
	[2958] = {
		[2957] = "",
		[2959] = "Jump",
	},
	[2959] = {
		[2957] = "",
		[2958] = "",
		[2960] = "",
		[2961] = "",
	},
	[2960] = {
		[2959] = "",
		[2961] = "",
		[2962] = "",
		[2963] = "",
	},
	[2961] = {
		[2959] = "",
		[2960] = "",
		[2962] = "",
		[2963] = "",
	},
	[2962] = {
		[2960] = "",
		[2961] = "",
		[2963] = "",
	},
	[2963] = {
		[2960] = "",
		[2961] = "",
		[2962] = "",
	},
	[2964] = {
		[2962] = "",
		[2963] = "",
		[2965] = "",
		[2966] = "",
		[2967] = "",
	},
	[2965] = {
		[2962] = "",
		[2963] = "",
		[2964] = "",
		[2966] = "",
		[2967] = "",
	},
	[2966] = {
		[2964] = "",
		[2965] = "",
		[2967] = "",
	},
	[2967] = {
		[2964] = "",
		[2965] = "",
		[2966] = "",
	},
	[2968] = {
		[149] = "",
		[154] = "",
		[155] = "",
	},
	[2969] = {
		[2390] = "",
		[2391] = "",
		[2392] = "",
		[2970] = "",
		[2975] = "",
		[2976] = "",
	},
	[2970] = {
		[2969] = "",
		[2971] = "",
		[2974] = "",
		[2975] = "",
		[2976] = "",
		[2978] = "",
		[2979] = "",
	},
	[2971] = {
		[2970] = "",
		[2972] = "",
		[2973] = "",
		[2974] = "",
		[2975] = "",
		[2977] = "",
		[2978] = "",
	},
	[2972] = {
		[2549] = "",
		[2550] = "",
		[2551] = "",
		[2971] = "",
		[2973] = "",
		[2974] = "",
		[2977] = "",
	},
	[2973] = {
		[2549] = "",
		[2550] = "",
		[2971] = "",
		[2972] = "",
		[2974] = "",
	},
	[2974] = {
		[2970] = "",
		[2971] = "",
		[2972] = "",
		[2973] = "",
		[2976] = "",
	},
	[2975] = {
		[2969] = "",
		[2970] = "",
		[2971] = "",
		[2976] = "",
	},
	[2976] = {
		[2390] = "",
		[2391] = "",
		[2969] = "",
		[2970] = "",
		[2974] = "",
		[2975] = "",
	},
	[2977] = {
		[148] = "",
		[153] = "",
		[2551] = "",
		[2552] = "",
		[2971] = "Jump",
		[2972] = "Jump",
		[2978] = "",
	},
	[2978] = {
		[2970] = "Jump",
		[2971] = "Jump",
		[2977] = "",
		[2979] = "",
		[2980] = "",
	},
	[2979] = {
		[2978] = "",
		[2980] = "",
	},
	[2980] = {
		[148] = "",
		[153] = "",
		[158] = "",
		[2392] = "",
		[2393] = "",
		[2978] = "Jump",
		[2979] = "Jump",
	},
	[2981] = {
		[2904] = "Reset",
	},
	[2982] = {
		[49] = "",
	},
	[2983] = {
		[146] = "",
		[147] = "",
		[2987] = "",
	},
	[2984] = {
		[2985] = "",
		[2986] = "",
	},
	[2985] = {
		[295] = "",
		[300] = "",
		[2984] = "",
		[2986] = "",
	},
	[2986] = {
		[2984] = "",
		[2985] = "",
	},
	[2987] = {
		[146] = "",
		[147] = "",
		[290] = "",
		[295] = "",
		[300] = "",
		[305] = "",
		[2983] = "",
	},
	[2988] = {
		[2989] = "",
	},
	[2989] = {
		[110] = "",
		[2988] = "",
	},
	[2990] = {
		[1830] = "",
		[2991] = "",
		[3016] = "",
		[3017] = "",
	},
	[2991] = {
		[2990] = "",
		[2992] = "TunnelBearDrop",
	},
	[2992] = {
		[2993] = "DropWait",
	},
	[2993] = {
		[2994] = "",
	},
	[2994] = {
		[2993] = "",
	},
	[2995] = {
		[1781] = "",
	},
	[2996] = {
		[69] = "",
		[74] = "",
		[75] = "",
		[80] = "",
		[81] = "",
		[86] = "",
		[87] = "",
		[93] = "",
		[1775] = "",
		[1780] = "",
		[1785] = "",
		[2997] = "",
		[3681] = "",
	},
	[2997] = {
		[63] = "",
		[68] = "",
		[69] = "",
		[74] = "",
		[75] = "",
		[80] = "",
		[81] = "",
		[87] = "",
		[1770] = "",
		[1775] = "",
		[1780] = "",
		[1785] = "",
		[2996] = "",
		[3681] = "",
	},
	[2998] = {
		[1709] = "",
		[1716] = "",
		[1723] = "",
		[1801] = "",
		[1806] = "",
		[2999] = "",
	},
	[2999] = {
		[1716] = "",
		[1723] = "",
		[1730] = "",
		[1801] = "",
		[1806] = "",
		[1811] = "",
		[2998] = "",
		[3000] = "",
	},
	[3000] = {
		[1723] = "",
		[1730] = "",
		[1737] = "",
		[1806] = "",
		[1811] = "",
		[1816] = "",
		[2999] = "",
		[3001] = "",
	},
	[3001] = {
		[1730] = "",
		[1737] = "",
		[1744] = "",
		[1811] = "",
		[1816] = "",
		[1821] = "",
		[3000] = "",
		[3002] = "",
	},
	[3002] = {
		[1737] = "",
		[1744] = "",
		[1751] = "",
		[1816] = "",
		[1821] = "",
		[1826] = "",
		[3001] = "",
		[3003] = "",
	},
	[3003] = {
		[1744] = "",
		[1751] = "",
		[1758] = "",
		[1821] = "",
		[1826] = "",
		[3002] = "",
		[3004] = "",
	},
	[3004] = {
		[1751] = "",
		[1758] = "",
		[1765] = "",
		[1826] = "",
		[3003] = "",
		[3005] = "",
		[3008] = "",
	},
	[3005] = {
		[1758] = "",
		[1765] = "",
		[3004] = "",
		[3006] = "",
		[3008] = "",
		[3009] = "",
	},
	[3006] = {
		[3005] = "",
		[3007] = "",
		[3008] = "",
		[3009] = "",
		[3010] = "",
	},
	[3007] = {
		[2559] = "MultiJump",
		[2560] = "MultiJump",
		[3006] = "",
		[3009] = "",
		[3010] = "",
	},
	[3008] = {
		[1826] = "",
		[3004] = "",
		[3005] = "",
		[3006] = "",
		[3009] = "",
		[3011] = "",
		[3036] = "",
	},
	[3009] = {
		[3005] = "",
		[3006] = "",
		[3007] = "",
		[3008] = "",
		[3010] = "",
		[3037] = "",
	},
	[3010] = {
		[3006] = "",
		[3007] = "",
		[3009] = "",
		[3027] = "",
		[3029] = "",
	},
	[3011] = {
		[1826] = "",
		[1827] = "",
		[3008] = "",
		[3012] = "",
	},
	[3012] = {
		[1827] = "",
		[1828] = "",
		[3011] = "",
		[3013] = "",
	},
	[3013] = {
		[1828] = "",
		[1829] = "",
		[3012] = "",
		[3014] = "",
	},
	[3014] = {
		[1829] = "",
		[1830] = "",
		[3013] = "",
		[3015] = "",
	},
	[3015] = {
		[1830] = "",
		[3014] = "",
		[3016] = "",
	},
	[3016] = {
		[2990] = "",
		[3015] = "",
		[3024] = "",
	},
	[3017] = {
		[1820] = "",
		[1825] = "",
		[1830] = "",
		[2990] = "",
		[3018] = "",
		[3023] = "",
	},
	[3018] = {
		[3017] = "",
		[3019] = "",
		[3023] = "",
	},
	[3019] = {
		[3018] = "",
	},
	[3020] = {
		[3021] = "",
		[3024] = "",
	},
	[3021] = {
		[3020] = "",
		[3022] = "",
	},
	[3022] = {
		[3021] = "",
		[3023] = "",
	},
	[3023] = {
		[1820] = "",
		[1825] = "",
		[3017] = "",
		[3018] = "",
		[3022] = "",
	},
	[3024] = {
		[3016] = "",
		[3020] = "",
	},
	[3025] = {
		[3024] = "",
	},
	[3026] = {
		[1820] = "",
		[3018] = "",
	},
	[3027] = {
		[3010] = "",
		[3028] = "",
		[3029] = "",
		[3030] = "",
	},
	[3028] = {
		[3027] = "",
		[3029] = "",
		[3030] = "",
	},
	[3029] = {
		[3010] = "",
		[3027] = "",
		[3028] = "",
		[3030] = "",
		[3031] = "",
	},
	[3030] = {
		[3027] = "",
		[3028] = "",
		[3029] = "",
		[3031] = "",
	},
	[3031] = {
		[3029] = "",
		[3030] = "",
		[3032] = "",
		[3033] = "",
		[3034] = "",
		[3035] = "",
	},
	[3032] = {
		[3031] = "",
		[3033] = "",
	},
	[3033] = {
		[3031] = "",
		[3032] = "",
		[3034] = "",
	},
	[3034] = {
		[3031] = "",
		[3033] = "",
		[3035] = "",
	},
	[3035] = {
		[3031] = "",
		[3034] = "",
	},
	[3036] = {
		[3008] = "",
		[3011] = "",
		[3012] = "",
		[3013] = "",
		[3037] = "",
		[3038] = "",
		[3039] = "",
	},
	[3037] = {
		[3007] = "",
		[3009] = "",
		[3010] = "",
		[3036] = "",
		[3038] = "",
		[3039] = "",
	},
	[3038] = {
		[3007] = "",
		[3010] = "",
		[3036] = "",
		[3037] = "",
		[3039] = "",
		[3040] = "",
		[3041] = "",
	},
	[3039] = {
		[3012] = "",
		[3013] = "",
		[3014] = "",
		[3036] = "",
		[3037] = "",
		[3038] = "",
		[3040] = "",
		[3041] = "",
	},
	[3040] = {
		[3013] = "",
		[3014] = "",
		[3038] = "",
		[3039] = "",
		[3041] = "",
		[3042] = "",
		[3043] = "",
	},
	[3041] = {
		[3038] = "",
		[3039] = "",
		[3040] = "",
		[3042] = "",
		[3043] = "",
		[3051] = "Jump",
	},
	[3042] = {
		[3040] = "",
		[3041] = "",
		[3043] = "",
		[3044] = "",
		[3045] = "",
		[3050] = "Jump",
	},
	[3043] = {
		[3014] = "",
		[3015] = "",
		[3040] = "",
		[3041] = "",
		[3042] = "",
		[3044] = "",
		[3045] = "",
	},
	[3044] = {
		[3015] = "",
		[3016] = "",
		[3042] = "",
		[3043] = "",
		[3045] = "",
		[3046] = "",
		[3047] = "",
	},
	[3045] = {
		[3042] = "",
		[3043] = "",
		[3044] = "",
		[3046] = "",
		[3047] = "",
	},
	[3046] = {
		[3044] = "",
		[3045] = "",
		[3047] = "",
		[3048] = "",
		[3049] = "",
	},
	[3047] = {
		[3044] = "",
		[3045] = "",
		[3046] = "",
		[3048] = "",
		[3049] = "",
	},
	[3048] = {
		[3046] = "",
		[3047] = "",
		[3049] = "",
		[3056] = "",
		[3057] = "",
		[3060] = "",
		[3061] = "",
		[3062] = "",
	},
	[3049] = {
		[3046] = "",
		[3047] = "",
		[3048] = "",
		[3056] = "",
		[3057] = "",
	},
	[3050] = {
		[3042] = "",
		[3051] = "",
		[3052] = "",
	},
	[3051] = {
		[3041] = "",
		[3050] = "",
		[3052] = "",
		[3055] = "",
	},
	[3052] = {
		[3050] = "",
		[3051] = "",
		[3053] = "",
		[3054] = "",
		[3055] = "",
	},
	[3053] = {
		[3052] = "",
		[3054] = "",
	},
	[3054] = {
		[3028] = "",
		[3030] = "",
		[3052] = "",
		[3053] = "",
		[3055] = "",
	},
	[3055] = {
		[3027] = "",
		[3028] = "",
		[3030] = "",
		[3051] = "",
		[3052] = "",
		[3054] = "",
	},
	[3056] = {
		[3048] = "",
		[3049] = "",
		[3057] = "",
		[3058] = "",
		[3059] = "",
	},
	[3057] = {
		[3048] = "",
		[3049] = "",
		[3056] = "",
		[3058] = "",
		[3059] = "",
		[3060] = "",
		[3061] = "",
		[3062] = "",
	},
	[3058] = {
		[3056] = "",
		[3057] = "",
		[3059] = "",
		[3061] = "",
		[3062] = "",
	},
	[3059] = {
		[3056] = "",
		[3057] = "",
		[3058] = "",
	},
	[3060] = {
		[3048] = "",
		[3057] = "",
		[3061] = "",
		[3072] = "Jump1",
	},
	[3061] = {
		[3048] = "",
		[3057] = "",
		[3058] = "",
		[3060] = "",
		[3062] = "",
		[3071] = "Jump",
		[3072] = "Jump",
	},
	[3062] = {
		[3048] = "",
		[3057] = "",
		[3058] = "",
		[3061] = "",
		[3063] = "",
		[3065] = "",
		[3066] = "",
		[3071] = "Jump",
	},
	[3063] = {
		[3062] = "",
		[3064] = "",
		[3065] = "",
		[3066] = "",
		[3067] = "",
		[3071] = "Jump",
		[3074] = "Jump",
	},
	[3064] = {
		[2917] = "Jump",
		[3063] = "",
		[3066] = "",
		[3067] = "",
		[3074] = "Jump",
	},
	[3065] = {
		[3062] = "",
		[3063] = "",
		[3066] = "",
		[3068] = "",
	},
	[3066] = {
		[3062] = "",
		[3063] = "",
		[3064] = "",
		[3065] = "",
		[3067] = "",
		[3068] = "",
		[3069] = "",
		[3070] = "",
	},
	[3067] = {
		[2916] = "Jump",
		[2917] = "Jump",
		[3063] = "",
		[3064] = "",
		[3066] = "",
		[3069] = "",
		[3070] = "",
	},
	[3068] = {
		[3065] = "",
		[3066] = "",
		[3069] = "",
	},
	[3069] = {
		[3066] = "",
		[3067] = "",
		[3068] = "",
		[3070] = "",
	},
	[3070] = {
		[2910] = "Jump",
		[2916] = "Jump",
		[2917] = "Jump",
		[2927] = "Jump",
		[3066] = "",
		[3067] = "",
		[3069] = "",
	},
	[3071] = {
		[3061] = "",
		[3062] = "",
		[3063] = "",
		[3072] = "",
		[3073] = "",
		[3074] = "",
		[3075] = "",
	},
	[3072] = {
		[3026] = "",
		[3060] = "",
		[3061] = "",
		[3071] = "",
		[3073] = "",
		[3074] = "",
		[3075] = "",
	},
	[3073] = {
		[3026] = "",
		[3071] = "",
		[3072] = "",
		[3075] = "",
	},
	[3074] = {
		[3063] = "",
		[3064] = "",
		[3071] = "",
		[3072] = "",
		[3075] = "",
	},
	[3075] = {
		[3071] = "",
		[3072] = "",
		[3073] = "",
		[3074] = "",
	},
	[3076] = {
		[2726] = "",
		[3057] = "",
		[3061] = "",
		[3062] = "",
	},
	[3077] = {
		[2726] = "",
		[2931] = "Jump",
		[2932] = "Jump",
		[2933] = "Jump",
		[3079] = "",
	},
	[3078] = {
		[3048] = "",
		[3061] = "",
		[3062] = "",
		[3066] = "",
		[3076] = "",
		[3079] = "",
	},
	[3079] = {
		[2930] = "Jump",
		[2931] = "Jump",
		[2932] = "Jump",
		[3078] = "",
	},
	[3080] = {
		[1763] = "",
		[1764] = "",
		[2557] = "MultiJump",
		[2558] = "MultiJump",
		[2559] = "MultiJump",
		[2560] = "MultiJump",
		[3081] = "",
	},
	[3081] = {
		[1762] = "",
		[1763] = "",
		[2558] = "MultiJump",
		[2559] = "MultiJump",
		[3080] = "",
		[3082] = "",
	},
	[3082] = {
		[2556] = "",
		[2557] = "",
		[2558] = "",
		[3081] = "MultiJump",
		[3083] = "",
	},
	[3083] = {
		[3082] = "",
		[3084] = "Jump",
	},
	[3084] = {
		[3083] = "",
		[3085] = "",
		[3090] = "",
	},
	[3085] = {
		[3084] = "",
		[3086] = "",
		[3090] = "",
	},
	[3086] = {
		[3085] = "",
		[3087] = "",
		[3090] = "",
		[3091] = "",
	},
	[3087] = {
		[3086] = "",
		[3088] = "",
		[3090] = "",
		[3091] = "",
		[3092] = "",
	},
	[3088] = {
		[3087] = "",
		[3089] = "",
		[3091] = "",
		[3092] = "",
	},
	[3089] = {
		[3088] = "",
		[3092] = "",
		[3093] = "",
		[3095] = "MultiJump",
	},
	[3090] = {
		[2556] = "Jump",
		[2564] = "Jump",
		[2572] = "Jump",
		[3082] = "",
		[3083] = "",
		[3084] = "",
		[3085] = "",
		[3086] = "",
		[3087] = "",
		[3091] = "",
	},
	[3091] = {
		[2572] = "Jump",
		[2580] = "Jump",
		[2588] = "Jump",
		[3086] = "",
		[3087] = "",
		[3088] = "",
		[3090] = "",
		[3092] = "",
	},
	[3092] = {
		[2580] = "Jump",
		[2588] = "Jump",
		[2596] = "Jump",
		[3087] = "",
		[3088] = "",
		[3089] = "",
		[3091] = "",
		[3093] = "",
	},
	[3093] = {
		[2604] = "Jump",
		[2612] = "Jump",
		[3089] = "",
		[3092] = "",
		[3094] = "",
	},
	[3094] = {
		[2612] = "Jump",
		[3093] = "",
	},
	[3095] = {
		[3089] = "",
		[3096] = "",
		[3099] = "",
	},
	[3096] = {
		[3087] = "",
		[3088] = "",
		[3095] = "",
		[3097] = "",
		[3099] = "",
	},
	[3097] = {
		[3086] = "",
		[3087] = "",
		[3096] = "",
		[3098] = "",
		[3099] = "",
		[3100] = "",
	},
	[3098] = {
		[3085] = "",
		[3086] = "",
		[3097] = "",
		[3099] = "",
		[3100] = "",
	},
	[3099] = {
		[3095] = "",
		[3096] = "",
		[3097] = "",
		[3098] = "",
		[3100] = "",
	},
	[3100] = {
		[3097] = "",
		[3098] = "",
		[3099] = "",
		[3103] = "MultiJump",
	},
	[3101] = {
		[3099] = "",
		[3102] = "",
	},
	[3102] = {
		[3101] = "",
		[3103] = "",
	},
	[3103] = {
		[3100] = "",
		[3102] = "",
		[3104] = "",
	},
	[3104] = {
		[3103] = "",
		[3105] = "",
	},
	[3105] = {
		[3104] = "",
		[3106] = "",
	},
	[3106] = {
		[3105] = "",
		[3107] = "",
	},
	[3107] = {
		[3106] = "",
		[3108] = "Jump",
	},
	[3108] = {
		[3107] = "",
		[3109] = "Jump",
	},
	[3109] = {
		[3108] = "",
		[3110] = "",
		[3114] = "",
		[3118] = "",
	},
	[3110] = {
		[3109] = "",
		[3114] = "",
		[3118] = "",
		[3119] = "",
	},
	[3111] = {
		[3097] = "",
		[3098] = "",
		[3101] = "",
		[3112] = "",
		[3115] = "",
		[3116] = "",
	},
	[3112] = {
		[3103] = "",
		[3104] = "",
		[3105] = "",
		[3111] = "",
		[3113] = "",
		[3116] = "",
	},
	[3113] = {
		[3104] = "",
		[3105] = "",
		[3106] = "",
		[3112] = "",
		[3114] = "",
	},
	[3114] = {
		[3105] = "",
		[3106] = "",
		[3107] = "",
		[3109] = "",
		[3110] = "",
		[3113] = "",
	},
	[3115] = {
		[3096] = "",
		[3097] = "",
		[3098] = "",
		[3111] = "",
		[3116] = "",
		[3117] = "",
		[3121] = "",
		[3122] = "",
	},
	[3116] = {
		[3111] = "",
		[3112] = "",
		[3115] = "",
		[3117] = "",
		[3121] = "",
	},
	[3117] = {
		[3096] = "",
		[3097] = "",
		[3115] = "",
		[3116] = "",
		[3120] = "",
		[3121] = "",
		[3123] = "",
		[3124] = "",
	},
	[3118] = {
		[3109] = "",
		[3110] = "",
	},
	[3119] = {
		[3110] = "",
		[3121] = "",
	},
	[3120] = {
		[3091] = "",
		[3092] = "",
		[3096] = "",
		[3117] = "",
		[3123] = "",
		[3124] = "",
		[3129] = "",
		[3131] = "",
	},
	[3121] = {
		[3115] = "",
		[3116] = "",
		[3117] = "",
		[3119] = "",
		[3122] = "",
	},
	[3122] = {
		[3115] = "",
		[3121] = "",
		[3123] = "Jump",
	},
	[3123] = {
		[3116] = "",
		[3117] = "",
		[3120] = "",
		[3122] = "",
		[3124] = "",
		[3125] = "",
		[3126] = "",
		[3129] = "",
	},
	[3124] = {
		[3116] = "",
		[3117] = "",
		[3120] = "",
		[3123] = "",
		[3125] = "",
		[3126] = "",
		[3131] = "",
	},
	[3125] = {
		[3123] = "",
		[3124] = "",
		[3126] = "",
		[3127] = "",
		[3129] = "",
		[3130] = "",
	},
	[3126] = {
		[3123] = "",
		[3124] = "",
		[3125] = "",
		[3128] = "",
		[3129] = "",
	},
	[3127] = {
		[3125] = "",
		[3128] = "",
		[3129] = "",
		[3130] = "",
	},
	[3128] = {
		[3126] = "",
		[3127] = "",
		[3129] = "",
	},
	[3129] = {
		[3120] = "",
		[3123] = "",
		[3125] = "",
		[3126] = "",
		[3127] = "",
		[3128] = "",
	},
	[3130] = {
		[3125] = "",
		[3127] = "",
	},
	[3131] = {
		[3091] = "",
		[3092] = "",
		[3120] = "Jump",
		[3124] = "Jump",
		[3132] = "",
	},
	[3132] = {
		[3091] = "",
		[3092] = "",
		[3131] = "",
		[3133] = "",
	},
	[3133] = {
		[3132] = "",
		[3134] = "",
	},
	[3134] = {
		[3133] = "",
		[3135] = "",
	},
	[3135] = {
		[3134] = "",
		[3136] = "",
	},
	[3136] = {
		[3135] = "Jump",
		[3137] = "",
	},
	[3137] = {
		[3136] = "Jump",
		[3138] = "",
	},
	[3138] = {
		[3137] = "Jump",
		[3139] = "",
	},
	[3139] = {
		[3138] = "",
		[3140] = "",
		[3141] = "",
	},
	[3140] = {
		[3139] = "",
		[3141] = "",
	},
	[3141] = {
		[3139] = "",
		[3140] = "",
	},
	[3142] = {
		[471] = "",
		[483] = "",
		[495] = "",
		[3203] = "",
		[3286] = "",
		[3289] = "",
	},
	[3143] = {
		[1585] = "",
		[1587] = "",
		[3144] = "",
		[3147] = "Jump",
	},
	[3144] = {
		[1583] = "",
		[1585] = "",
		[3143] = "",
		[3147] = "Jump",
		[3151] = "Jump",
	},
	[3145] = {
		[1569] = "",
		[1573] = "",
		[1576] = "",
		[3150] = "Jump",
	},
	[3146] = {
		[1576] = "",
		[1580] = "",
		[1583] = "",
		[3151] = "Jump",
	},
	[3147] = {
		[1602] = "Jump",
		[3143] = "",
		[3144] = "",
		[3148] = "",
		[3151] = "",
	},
	[3148] = {
		[1601] = "Jump",
		[3147] = "",
		[3149] = "",
		[3151] = "",
	},
	[3149] = {
		[1576] = "",
		[1599] = "Jump",
		[3148] = "",
		[3150] = "",
		[3151] = "",
	},
	[3150] = {
		[1597] = "Jump",
		[3145] = "",
		[3149] = "",
		[3151] = "",
	},
	[3151] = {
		[1583] = "",
		[3144] = "",
		[3146] = "",
		[3147] = "",
		[3148] = "",
		[3149] = "",
		[3150] = "",
	},
	[3152] = {
		[1608] = "",
		[1609] = "",
		[3153] = "",
		[3154] = "",
		[3155] = "",
	},
	[3153] = {
		[3152] = "",
		[3154] = "",
		[3155] = "",
		[3156] = "",
	},
	[3154] = {
		[1608] = "",
		[1609] = "",
		[3152] = "",
		[3153] = "",
		[3155] = "",
		[3156] = "",
		[3157] = "",
		[3158] = "",
	},
	[3155] = {
		[1609] = "",
		[3152] = "",
		[3153] = "",
		[3154] = "",
		[3156] = "",
		[3157] = "",
	},
	[3156] = {
		[3153] = "",
		[3154] = "",
		[3155] = "",
		[3160] = "Jump",
		[3161] = "Jump",
	},
	[3157] = {
		[1606] = "",
		[1607] = "",
		[1608] = "",
		[3154] = "",
		[3155] = "",
		[3158] = "",
		[3160] = "Jump",
	},
	[3158] = {
		[1606] = "",
		[1607] = "",
		[1608] = "",
		[1609] = "",
		[3154] = "",
		[3157] = "",
		[3159] = "Jump",
	},
	[3159] = {
		[3158] = "",
		[3160] = "",
		[3161] = "",
		[3162] = "",
	},
	[3160] = {
		[3156] = "",
		[3157] = "",
		[3159] = "",
		[3161] = "",
		[3162] = "",
	},
	[3161] = {
		[3156] = "",
		[3159] = "",
		[3160] = "",
		[3162] = "",
		[3163] = "Jump",
	},
	[3162] = {
		[3159] = "",
		[3160] = "",
		[3161] = "",
		[3163] = "Jump",
	},
	[3163] = {
		[1632] = "",
		[1633] = "",
		[1634] = "",
		[3161] = "",
		[3162] = "",
		[3164] = "",
	},
	[3164] = {
		[1634] = "",
		[1635] = "",
		[3153] = "",
		[3155] = "",
		[3163] = "",
		[3165] = "Jump",
	},
	[3165] = {
		[1646] = "",
		[1651] = "",
		[1656] = "",
		[3164] = "",
		[3166] = "",
	},
	[3166] = {
		[1609] = "",
		[1610] = "",
		[1651] = "",
		[1656] = "",
		[1661] = "",
		[3165] = "",
	},
	[3167] = {
		[1514] = "",
		[1515] = "",
		[3168] = "",
	},
	[3168] = {
		[3167] = "",
		[3169] = "",
	},
	[3169] = {
		[3168] = "",
		[3170] = "",
		[3172] = "",
	},
	[3170] = {
		[3169] = "",
		[3171] = "",
		[3172] = "",
	},
	[3171] = {
		[3170] = "",
		[3172] = "",
	},
	[3172] = {
		[3169] = "",
		[3170] = "",
		[3171] = "",
		[3173] = "",
	},
	[3173] = {
		[3172] = "",
		[3175] = "",
		[3185] = "",
	},
	[3174] = {
		[3175] = "",
		[3176] = "",
		[3185] = "",
		[3186] = "Jump1",
		[3192] = "",
	},
	[3175] = {
		[3173] = "",
		[3174] = "",
		[3176] = "",
		[3177] = "",
		[3182] = "",
		[3185] = "",
		[3192] = "",
	},
	[3176] = {
		[3174] = "",
		[3175] = "",
		[3182] = "",
		[3190] = "",
		[3191] = "",
		[3192] = "",
	},
	[3177] = {
		[3175] = "",
		[3178] = "",
		[3180] = "",
		[3181] = "",
		[3182] = "",
	},
	[3178] = {
		[990] = "",
		[1001] = "",
		[1012] = "",
		[3177] = "",
		[3179] = "",
		[3180] = "",
	},
	[3179] = {
		[46] = "",
		[52] = "",
		[58] = "",
		[141] = "",
		[990] = "",
		[1001] = "",
		[1012] = "",
		[3178] = "",
		[3180] = "",
	},
	[3180] = {
		[105] = "",
		[114] = "",
		[123] = "",
		[132] = "",
		[3177] = "",
		[3178] = "",
		[3179] = "",
		[3181] = "",
	},
	[3181] = {
		[3177] = "",
		[3180] = "",
		[3182] = "",
		[3183] = "",
	},
	[3182] = {
		[2417] = "",
		[2426] = "",
		[2435] = "",
		[2444] = "",
		[3175] = "",
		[3176] = "",
		[3177] = "",
		[3181] = "",
		[3192] = "",
	},
	[3183] = {
		[3181] = "",
		[3184] = "DropWait",
	},
	[3184] = {},
	[3185] = {
		[3173] = "",
		[3174] = "",
		[3175] = "",
		[3187] = "Jump1",
	},
	[3186] = {
		[3174] = "",
		[3187] = "",
		[3188] = "",
	},
	[3187] = {
		[3185] = "",
		[3186] = "",
		[3188] = "",
	},
	[3188] = {
		[3186] = "",
		[3187] = "",
		[3189] = "",
	},
	[3189] = {
		[611] = "",
		[612] = "",
		[623] = "",
		[624] = "",
		[3188] = "",
	},
	[3190] = {
		[612] = "Jump",
		[613] = "Jump",
		[614] = "Jump",
		[615] = "Jump",
		[3176] = "",
		[3191] = "",
		[3192] = "",
	},
	[3191] = {
		[148] = "Jump",
		[2392] = "Jump",
		[2400] = "Jump",
		[2401] = "Jump",
		[2540] = "Jump",
		[2551] = "Jump",
		[2552] = "Jump",
		[3176] = "",
		[3190] = "",
		[3192] = "",
	},
	[3192] = {
		[2392] = "Jump",
		[2400] = "Jump",
		[2401] = "Jump",
		[3174] = "",
		[3175] = "",
		[3176] = "",
		[3182] = "",
		[3190] = "",
		[3191] = "",
	},
	[3193] = {
		[1520] = "",
		[1521] = "",
		[1691] = "",
		[1692] = "",
		[1693] = "",
		[3194] = "",
	},
	[3194] = {
		[1520] = "",
		[1521] = "",
		[1692] = "",
		[1693] = "",
		[1694] = "",
		[1695] = "",
		[3193] = "",
	},
	[3195] = {
		[411] = "",
		[423] = "",
		[1556] = "",
		[1557] = "",
		[3196] = "",
	},
	[3196] = {
		[423] = "",
		[3195] = "",
		[3197] = "",
	},
	[3197] = {
		[1859] = "",
		[1866] = "",
		[3196] = "",
		[3198] = "",
		[3199] = "",
	},
	[3198] = {
		[1838] = "",
		[1839] = "",
		[1853] = "",
		[1861] = "",
		[1866] = "",
		[1867] = "",
		[3197] = "",
		[3199] = "",
		[3200] = "",
	},
	[3199] = {
		[3197] = "",
		[3198] = "",
		[3200] = "",
	},
	[3200] = {
		[3210] = "Jump",
	},
	[3201] = {
		[447] = "",
		[459] = "",
		[3202] = "",
		[3203] = "",
		[3204] = "",
		[3207] = "",
	},
	[3202] = {
		[423] = "",
		[435] = "",
		[3201] = "",
		[3204] = "",
		[3207] = "",
	},
	[3203] = {
		[459] = "",
		[471] = "",
		[3142] = "",
		[3201] = "",
		[3286] = "",
		[3289] = "",
	},
	[3204] = {
		[3201] = "",
		[3202] = "",
		[3205] = "",
	},
	[3205] = {
		[3204] = "",
		[3206] = "",
		[3209] = "",
	},
	[3206] = {
		[1852] = "",
		[1859] = "",
		[1866] = "",
		[3205] = "",
		[3208] = "",
		[3209] = "",
	},
	[3207] = {
		[3201] = "",
		[3202] = "",
		[3208] = "",
	},
	[3208] = {
		[3206] = "",
		[3207] = "",
		[3209] = "",
	},
	[3209] = {
		[1845] = "",
		[1852] = "",
		[1859] = "",
		[3205] = "",
		[3206] = "",
		[3208] = "",
	},
	[3210] = {
		[3213] = "",
		[3216] = "",
		[3218] = "",
		[3230] = "",
		[3231] = "",
		[3232] = "",
		[3233] = "",
		[3237] = "",
	},
	[3211] = {
		[1832] = "",
		[1833] = "",
		[1839] = "",
		[1840] = "",
		[3212] = "",
		[3213] = "Jump1",
		[3237] = "Jump1",
	},
	[3212] = {
		[1831] = "",
		[1832] = "",
		[1838] = "",
		[1839] = "",
		[3211] = "",
		[3213] = "Jump1",
		[3236] = "Jump1",
	},
	[3213] = {
		[3210] = "MultiJump",
		[3211] = "",
		[3212] = "",
		[3230] = "Jump",
		[3236] = "",
		[3237] = "",
	},
	[3214] = {
		[3215] = "Jump1",
		[3217] = "MultiJump",
	},
	[3215] = {
		[3214] = "",
		[3216] = "MultiJump",
		[3237] = "",
		[3293] = "",
	},
	[3216] = {
		[3210] = "",
		[3211] = "",
		[3212] = "",
		[3215] = "",
		[3217] = "",
		[3218] = "",
		[3221] = "",
		[3237] = "",
	},
	[3217] = {
		[3214] = "",
		[3215] = "",
		[3216] = "Jump1",
		[3221] = "Jump1",
		[3223] = "",
	},
	[3218] = {
		[3210] = "",
		[3216] = "",
		[3219] = "Jump1",
		[3221] = "",
		[3224] = "",
	},
	[3219] = {
		[3218] = "",
		[3220] = "",
		[3222] = "",
		[3310] = "",
		[3311] = "",
	},
	[3220] = {
		[3210] = "",
		[3213] = "",
		[3216] = "",
		[3219] = "",
		[3310] = "",
	},
	[3221] = {
		[3216] = "",
		[3217] = "",
		[3218] = "",
		[3223] = "",
		[3224] = "",
	},
	[3222] = {
		[3219] = "",
		[3221] = "",
		[3225] = "",
		[3309] = "",
		[3310] = "",
	},
	[3223] = {
		[3217] = "",
		[3221] = "Jump1",
		[3224] = "",
		[3226] = "",
		[3229] = "",
	},
	[3224] = {
		[3218] = "Jump1",
		[3221] = "Jump1",
		[3223] = "",
		[3225] = "",
		[3227] = "",
		[3229] = "",
	},
	[3225] = {
		[3222] = "Jump1",
		[3224] = "",
		[3227] = "",
		[3228] = "",
	},
	[3226] = {
		[3223] = "Jump1",
		[3227] = "",
		[3229] = "",
	},
	[3227] = {
		[3224] = "Jump1",
		[3226] = "",
		[3229] = "",
	},
	[3228] = {
		[3225] = "Jump1",
	},
	[3229] = {
		[3223] = "Jump1",
		[3224] = "Jump1",
		[3226] = "",
		[3227] = "",
	},
	[3230] = {
		[3210] = "MultiJump",
		[3213] = "",
		[3231] = "Jump1",
		[3235] = "",
		[3236] = "",
	},
	[3231] = {
		[3210] = "Jump1",
		[3230] = "",
		[3232] = "",
		[3235] = "",
		[3238] = "",
	},
	[3232] = {
		[3210] = "Jump1",
		[3231] = "",
		[3233] = "",
		[3238] = "",
		[3239] = "",
	},
	[3233] = {
		[3210] = "Jump1",
		[3232] = "",
		[3234] = "",
		[3240] = "",
	},
	[3234] = {
		[3233] = "",
	},
	[3235] = {
		[3230] = "",
		[3231] = "Jump1",
		[3236] = "",
		[3238] = "",
	},
	[3236] = {
		[1831] = "",
		[3212] = "",
		[3213] = "",
		[3230] = "Jump1",
		[3235] = "Jump1",
		[3237] = "",
	},
	[3237] = {
		[1833] = "",
		[3211] = "",
		[3213] = "",
		[3215] = "",
		[3236] = "",
		[3293] = "",
	},
	[3238] = {
		[3231] = "Jump1",
		[3232] = "Jump1",
		[3235] = "",
	},
	[3239] = {
		[3232] = "Jump1",
		[3240] = "",
	},
	[3240] = {
		[3233] = "Jump1",
		[3239] = "",
	},
	[3241] = {
		[1899] = "",
		[1900] = "",
		[2628] = "",
		[2641] = "",
		[2642] = "",
		[3242] = "",
		[3243] = "",
		[3261] = "",
	},
	[3242] = {
		[1900] = "",
		[2628] = "",
		[2629] = "",
		[2643] = "",
		[2644] = "",
		[3241] = "",
		[3243] = "",
		[3244] = "",
		[3245] = "",
	},
	[3243] = {
		[1893] = "",
		[1900] = "",
		[3242] = "",
		[3244] = "",
		[3245] = "",
		[3252] = "",
	},
	[3244] = {
		[2628] = "",
		[2629] = "",
		[2630] = "",
		[2643] = "",
		[2644] = "",
		[2645] = "",
		[3242] = "",
		[3243] = "",
		[3245] = "",
		[3246] = "",
		[3247] = "",
	},
	[3245] = {
		[3242] = "",
		[3243] = "",
		[3244] = "",
		[3246] = "",
		[3247] = "",
		[3252] = "",
		[3253] = "",
	},
	[3246] = {
		[2629] = "",
		[2630] = "",
		[2631] = "",
		[2644] = "",
		[2645] = "",
		[2646] = "",
		[3244] = "",
		[3245] = "",
		[3247] = "",
		[3248] = "",
		[3249] = "",
	},
	[3247] = {
		[3244] = "",
		[3245] = "",
		[3246] = "",
		[3248] = "",
		[3249] = "",
		[3252] = "",
		[3253] = "",
		[3254] = "",
	},
	[3248] = {
		[2630] = "",
		[2631] = "",
		[2632] = "",
		[2645] = "",
		[2646] = "",
		[2647] = "",
		[3246] = "",
		[3247] = "",
		[3249] = "",
		[3250] = "",
		[3251] = "",
	},
	[3249] = {
		[3246] = "",
		[3247] = "",
		[3248] = "",
		[3250] = "",
		[3251] = "",
		[3253] = "",
		[3254] = "",
	},
	[3250] = {
		[2632] = "",
		[2633] = "",
		[2647] = "",
		[2648] = "",
		[2649] = "",
		[3248] = "",
		[3249] = "",
		[3251] = "",
		[3255] = "",
		[3256] = "",
	},
	[3251] = {
		[3248] = "",
		[3249] = "",
		[3250] = "",
		[3254] = "",
		[3255] = "",
		[3260] = "",
	},
	[3252] = {
		[1893] = "",
		[3243] = "",
		[3245] = "",
		[3247] = "",
		[3253] = "",
	},
	[3253] = {
		[1932] = "",
		[1933] = "",
		[1934] = "",
		[3245] = "",
		[3247] = "",
		[3249] = "",
		[3252] = "",
		[3254] = "",
	},
	[3254] = {
		[1932] = "",
		[1933] = "",
		[1934] = "",
		[3247] = "",
		[3249] = "",
		[3251] = "",
		[3253] = "",
	},
	[3255] = {
		[3250] = "",
		[3251] = "",
		[3256] = "",
		[3257] = "Jump1",
		[3260] = "",
	},
	[3256] = {
		[3250] = "",
		[3255] = "",
		[3257] = "Jump1",
		[3259] = "Jump1",
	},
	[3257] = {
		[3255] = "",
		[3256] = "",
		[3258] = "",
		[3259] = "",
		[3260] = "",
	},
	[3258] = {
		[2349] = "",
		[2352] = "",
		[2649] = "",
		[2805] = "",
		[3257] = "",
		[3259] = "",
	},
	[3259] = {
		[2648] = "",
		[2649] = "",
		[3256] = "",
		[3257] = "",
		[3258] = "",
	},
	[3260] = {
		[3251] = "",
		[3255] = "",
		[3257] = "Jump1",
	},
	[3261] = {
		[3241] = "",
		[3262] = "",
	},
	[3262] = {
		[1888] = "",
		[2638] = "",
		[3261] = "",
		[3263] = "",
		[3266] = "",
		[3281] = "",
	},
	[3263] = {
		[2623] = "",
		[2638] = "",
		[2653] = "",
		[3264] = "",
		[3275] = "",
		[3280] = "",
		[3297] = "",
		[3298] = "",
	},
	[3264] = {
		[2653] = "",
		[2668] = "",
		[2683] = "",
		[3263] = "",
		[3265] = "",
		[3280] = "",
		[3298] = "",
	},
	[3265] = {
		[2528] = "",
		[3264] = "Jump",
		[3297] = "",
	},
	[3266] = {
		[3262] = "",
		[3267] = "",
		[3281] = "",
		[3282] = "",
	},
	[3267] = {
		[3266] = "",
		[3268] = "",
		[3282] = "",
	},
	[3268] = {
		[3267] = "",
		[3269] = "",
		[3283] = "",
		[3284] = "",
		[3285] = "",
		[3302] = "",
	},
	[3269] = {
		[3268] = "",
		[3270] = "",
		[3283] = "",
		[3284] = "",
		[3285] = "",
		[3302] = "",
	},
	[3270] = {
		[3269] = "",
		[3271] = "",
		[3272] = "",
		[3288] = "Jump",
	},
	[3271] = {
		[3204] = "",
		[3206] = "",
		[3209] = "",
		[3270] = "",
		[3272] = "",
		[3286] = "",
		[3289] = "",
	},
	[3272] = {
		[3270] = "",
		[3271] = "",
		[3286] = "",
		[3287] = "Jump",
		[3288] = "Jump",
		[3289] = "",
	},
	[3273] = {
		[3274] = "",
		[3287] = "",
		[3288] = "",
	},
	[3274] = {
		[3273] = "",
		[3275] = "Jump",
	},
	[3275] = {
		[519] = "",
		[531] = "",
		[543] = "",
		[3263] = "",
		[3276] = "",
		[3279] = "",
		[3280] = "",
		[3298] = "",
	},
	[3276] = {
		[2505] = "",
		[2506] = "",
		[2507] = "",
		[2508] = "",
		[3275] = "",
		[3298] = "",
		[3299] = "",
	},
	[3277] = {
		[3278] = "",
	},
	[3278] = {
		[3277] = "",
		[3279] = "",
	},
	[3279] = {
		[3275] = "Jump",
		[3278] = "",
		[3280] = "",
	},
	[3280] = {
		[3263] = "",
		[3264] = "",
		[3275] = "Jump",
		[3279] = "",
	},
	[3281] = {
		[3262] = "",
		[3263] = "",
		[3266] = "",
		[3282] = "",
		[3283] = "",
		[3284] = "",
	},
	[3282] = {
		[3266] = "",
		[3267] = "",
		[3281] = "",
		[3283] = "",
		[3284] = "",
	},
	[3283] = {
		[3268] = "",
		[3269] = "",
		[3281] = "",
		[3282] = "",
		[3284] = "",
	},
	[3284] = {
		[1874] = "",
		[1881] = "",
		[1888] = "",
		[3268] = "",
		[3269] = "",
		[3281] = "",
		[3282] = "",
		[3283] = "",
		[3285] = "",
	},
	[3285] = {
		[1867] = "",
		[1874] = "",
		[1881] = "",
		[3268] = "",
		[3269] = "",
		[3284] = "",
	},
	[3286] = {
		[3142] = "",
		[3203] = "",
		[3271] = "",
		[3272] = "",
		[3287] = "Jump",
	},
	[3287] = {
		[3272] = "",
		[3273] = "",
		[3286] = "",
		[3288] = "",
	},
	[3288] = {
		[3270] = "",
		[3272] = "",
		[3273] = "",
		[3287] = "",
	},
	[3289] = {
		[3142] = "",
		[3203] = "",
		[3205] = "",
		[3208] = "",
		[3271] = "",
		[3272] = "",
	},
	[3290] = {
		[1956] = "",
		[1961] = "",
		[1965] = "",
		[3291] = "",
		[3292] = "",
	},
	[3291] = {
		[1965] = "",
		[1969] = "",
		[1973] = "",
		[3290] = "",
		[3304] = "",
	},
	[3292] = {
		[1961] = "",
		[1965] = "",
		[2017] = "",
		[2018] = "",
		[2024] = "",
		[2031] = "",
		[3290] = "",
		[3686] = "",
	},
	[3293] = {
		[1833] = "",
		[3215] = "",
		[3237] = "",
	},
	[3294] = {
		[2017] = "",
		[2023] = "",
		[2024] = "",
		[3295] = "",
	},
	[3295] = {
		[2022] = "",
		[3294] = "",
		[3296] = "",
	},
	[3296] = {
		[2006] = "",
		[2013] = "",
		[2020] = "",
		[2021] = "",
		[3295] = "",
	},
	[3297] = {
		[152] = "",
		[2528] = "",
		[2537] = "",
		[3263] = "",
		[3265] = "",
		[3298] = "",
	},
	[3298] = {
		[3263] = "",
		[3264] = "",
		[3275] = "",
		[3276] = "",
		[3297] = "",
	},
	[3299] = {
		[531] = "",
		[543] = "",
		[2504] = "",
		[3276] = "",
	},
	[3300] = {
		[3301] = "",
	},
	[3301] = {
		[3300] = "",
		[3302] = "",
	},
	[3302] = {
		[3268] = "",
		[3269] = "",
		[3301] = "",
	},
	[3303] = {
		[3304] = "",
		[3305] = "",
	},
	[3304] = {
		[1965] = "",
		[3291] = "",
		[3303] = "",
	},
	[3305] = {
		[1956] = "",
		[1961] = "",
		[3303] = "",
	},
	[3306] = {
		[3218] = "",
		[3311] = "",
	},
	[3307] = {
		[3306] = "Reset",
	},
	[3308] = {
		[3307] = "Reset",
		[3309] = "",
	},
	[3309] = {
		[3222] = "",
		[3308] = "",
		[3310] = "",
	},
	[3310] = {
		[3219] = "",
		[3220] = "",
		[3222] = "",
		[3309] = "",
	},
	[3311] = {
		[3219] = "",
		[3306] = "",
	},
	[3312] = {
		[3145] = "",
		[3313] = "",
		[3320] = "",
		[3321] = "",
	},
	[3313] = {
		[1576] = "",
		[3145] = "",
		[3146] = "",
		[3312] = "",
		[3314] = "",
		[3320] = "",
		[3321] = "",
		[3322] = "",
	},
	[3314] = {
		[1576] = "",
		[1583] = "",
		[3145] = "",
		[3146] = "",
		[3313] = "",
		[3315] = "",
		[3321] = "",
		[3322] = "",
		[3323] = "",
	},
	[3315] = {
		[1576] = "",
		[1583] = "",
		[1585] = "",
		[1586] = "",
		[3146] = "",
		[3314] = "",
		[3316] = "",
		[3322] = "",
		[3323] = "",
		[3324] = "",
	},
	[3316] = {
		[1585] = "",
		[1586] = "",
		[3144] = "",
		[3146] = "",
		[3315] = "",
		[3317] = "",
		[3323] = "",
		[3324] = "",
		[3325] = "",
	},
	[3317] = {
		[408] = "",
		[421] = "",
		[422] = "",
		[423] = "",
		[3144] = "",
		[3316] = "",
		[3324] = "",
		[3325] = "",
		[3326] = "",
	},
	[3320] = {
		[3312] = "",
		[3313] = "",
		[3321] = "",
		[3328] = "",
		[3329] = "",
	},
	[3321] = {
		[3312] = "",
		[3313] = "",
		[3314] = "",
		[3320] = "",
		[3322] = "",
		[3328] = "",
		[3329] = "",
		[3330] = "",
	},
	[3322] = {
		[3313] = "",
		[3314] = "",
		[3315] = "",
		[3321] = "",
		[3323] = "",
		[3329] = "",
		[3330] = "",
		[3331] = "",
	},
	[3323] = {
		[3314] = "",
		[3315] = "",
		[3316] = "",
		[3322] = "",
		[3324] = "",
		[3330] = "",
		[3331] = "",
		[3332] = "",
	},
	[3324] = {
		[3315] = "",
		[3316] = "",
		[3317] = "",
		[3323] = "",
		[3325] = "",
		[3331] = "",
		[3332] = "",
		[3333] = "",
	},
	[3325] = {
		[3316] = "",
		[3317] = "",
		[3324] = "",
		[3326] = "",
		[3332] = "",
		[3333] = "",
		[3334] = "",
	},
	[3326] = {
		[409] = "",
		[421] = "",
		[422] = "",
		[423] = "",
		[434] = "",
		[3317] = "",
		[3325] = "",
		[3333] = "",
		[3334] = "",
		[3335] = "",
	},
	[3328] = {
		[3320] = "",
		[3321] = "",
		[3329] = "",
		[3336] = "",
		[3337] = "",
	},
	[3329] = {
		[3320] = "",
		[3321] = "",
		[3322] = "",
		[3328] = "",
		[3330] = "",
		[3336] = "",
		[3337] = "",
		[3338] = "",
	},
	[3330] = {
		[3321] = "",
		[3322] = "",
		[3323] = "",
		[3329] = "",
		[3331] = "",
		[3337] = "",
		[3338] = "",
		[3339] = "",
	},
	[3331] = {
		[3322] = "",
		[3323] = "",
		[3324] = "",
		[3330] = "",
		[3332] = "",
		[3338] = "",
		[3339] = "",
		[3340] = "",
	},
	[3332] = {
		[3323] = "",
		[3324] = "",
		[3325] = "",
		[3331] = "",
		[3333] = "",
		[3339] = "",
		[3340] = "",
		[3341] = "",
	},
	[3333] = {
		[3324] = "",
		[3325] = "",
		[3326] = "",
		[3332] = "",
		[3334] = "",
		[3340] = "",
		[3341] = "",
		[3342] = "",
	},
	[3334] = {
		[3325] = "",
		[3326] = "",
		[3333] = "",
		[3335] = "",
		[3341] = "",
		[3342] = "",
		[3343] = "",
	},
	[3335] = {
		[422] = "",
		[434] = "",
		[447] = "",
		[459] = "",
		[3326] = "",
		[3334] = "",
		[3342] = "",
		[3343] = "",
	},
	[3336] = {
		[3328] = "",
		[3329] = "",
		[3337] = "",
		[3344] = "",
		[3345] = "",
	},
	[3337] = {
		[3328] = "",
		[3329] = "",
		[3330] = "",
		[3336] = "",
		[3338] = "",
		[3344] = "",
		[3345] = "",
		[3346] = "",
	},
	[3338] = {
		[3329] = "",
		[3330] = "",
		[3331] = "",
		[3337] = "",
		[3339] = "",
		[3345] = "",
		[3346] = "",
		[3347] = "",
	},
	[3339] = {
		[3330] = "",
		[3331] = "",
		[3332] = "",
		[3338] = "",
		[3340] = "",
		[3346] = "",
		[3347] = "",
		[3348] = "",
	},
	[3340] = {
		[3331] = "",
		[3332] = "",
		[3333] = "",
		[3339] = "",
		[3341] = "",
		[3347] = "",
		[3348] = "",
		[3349] = "",
	},
	[3341] = {
		[3332] = "",
		[3333] = "",
		[3334] = "",
		[3340] = "",
		[3342] = "",
		[3348] = "",
		[3349] = "",
		[3350] = "",
	},
	[3342] = {
		[3333] = "",
		[3334] = "",
		[3335] = "",
		[3341] = "",
		[3343] = "",
		[3349] = "",
		[3350] = "",
		[3351] = "",
	},
	[3343] = {
		[435] = "",
		[447] = "",
		[459] = "",
		[3205] = "",
		[3207] = "",
		[3208] = "",
		[3334] = "",
		[3335] = "",
		[3342] = "",
		[3350] = "",
		[3351] = "",
	},
	[3344] = {
		[3336] = "",
		[3337] = "",
		[3345] = "",
		[3352] = "",
		[3353] = "",
	},
	[3345] = {
		[3336] = "",
		[3337] = "",
		[3338] = "",
		[3344] = "",
		[3346] = "",
		[3352] = "",
		[3353] = "",
		[3354] = "",
	},
	[3346] = {
		[3337] = "",
		[3338] = "",
		[3339] = "",
		[3345] = "",
		[3347] = "",
		[3353] = "",
		[3354] = "",
		[3355] = "",
	},
	[3347] = {
		[3338] = "",
		[3339] = "",
		[3340] = "",
		[3346] = "",
		[3348] = "",
		[3354] = "",
		[3355] = "",
		[3356] = "",
	},
	[3348] = {
		[3339] = "",
		[3340] = "",
		[3341] = "",
		[3347] = "",
		[3349] = "",
		[3355] = "",
		[3356] = "",
		[3357] = "",
	},
	[3349] = {
		[3340] = "",
		[3341] = "",
		[3342] = "",
		[3348] = "",
		[3350] = "",
		[3356] = "",
		[3357] = "",
		[3358] = "",
	},
	[3350] = {
		[3341] = "",
		[3342] = "",
		[3343] = "",
		[3349] = "",
		[3351] = "",
		[3357] = "",
		[3358] = "",
		[3359] = "",
	},
	[3351] = {
		[435] = "",
		[447] = "",
		[459] = "",
		[3205] = "",
		[3206] = "",
		[3208] = "",
		[3342] = "",
		[3343] = "",
		[3350] = "",
		[3358] = "",
		[3359] = "",
	},
	[3352] = {
		[3344] = "",
		[3345] = "",
		[3353] = "",
		[3360] = "",
		[3361] = "",
	},
	[3353] = {
		[3344] = "",
		[3345] = "",
		[3346] = "",
		[3352] = "",
		[3354] = "",
		[3360] = "",
		[3361] = "",
		[3362] = "",
	},
	[3354] = {
		[3345] = "",
		[3346] = "",
		[3347] = "",
		[3353] = "",
		[3355] = "",
		[3361] = "",
		[3362] = "",
		[3363] = "",
	},
	[3355] = {
		[3346] = "",
		[3347] = "",
		[3348] = "",
		[3354] = "",
		[3356] = "",
		[3362] = "",
		[3363] = "",
		[3364] = "",
	},
	[3356] = {
		[3347] = "",
		[3348] = "",
		[3349] = "",
		[3355] = "",
		[3357] = "",
		[3363] = "",
		[3364] = "",
		[3365] = "",
	},
	[3357] = {
		[3348] = "",
		[3349] = "",
		[3350] = "",
		[3356] = "",
		[3358] = "",
		[3364] = "",
		[3365] = "",
		[3366] = "",
	},
	[3358] = {
		[3349] = "",
		[3350] = "",
		[3351] = "",
		[3357] = "",
		[3359] = "",
		[3365] = "",
		[3366] = "",
		[3367] = "",
	},
	[3359] = {
		[447] = "",
		[459] = "",
		[3206] = "",
		[3350] = "",
		[3351] = "",
		[3358] = "",
		[3366] = "",
		[3367] = "",
	},
	[3360] = {
		[3352] = "",
		[3353] = "",
		[3361] = "",
		[3368] = "",
		[3392] = "",
	},
	[3361] = {
		[3352] = "",
		[3353] = "",
		[3354] = "",
		[3360] = "",
		[3362] = "",
		[3368] = "",
		[3370] = "",
		[3392] = "",
		[3393] = "",
	},
	[3362] = {
		[3353] = "",
		[3354] = "",
		[3355] = "",
		[3361] = "",
		[3363] = "",
		[3370] = "",
		[3371] = "",
		[3393] = "",
	},
	[3363] = {
		[3354] = "",
		[3355] = "",
		[3356] = "",
		[3362] = "",
		[3364] = "",
		[3370] = "",
		[3371] = "",
		[3372] = "",
	},
	[3364] = {
		[3355] = "",
		[3356] = "",
		[3357] = "",
		[3363] = "",
		[3365] = "",
		[3371] = "",
		[3372] = "",
		[3373] = "",
	},
	[3365] = {
		[3356] = "",
		[3357] = "",
		[3358] = "",
		[3364] = "",
		[3366] = "",
		[3372] = "",
		[3373] = "",
		[3374] = "",
	},
	[3366] = {
		[3357] = "",
		[3358] = "",
		[3359] = "",
		[3365] = "",
		[3367] = "",
		[3373] = "",
		[3374] = "",
		[3375] = "",
	},
	[3367] = {
		[3206] = "",
		[3358] = "",
		[3359] = "",
		[3366] = "",
		[3374] = "",
		[3375] = "",
	},
	[3368] = {
		[3360] = "",
		[3361] = "",
		[3376] = "",
		[3377] = "",
		[3392] = "",
		[3393] = "",
	},
	[3370] = {
		[3361] = "",
		[3362] = "",
		[3363] = "",
		[3371] = "",
		[3377] = "",
		[3378] = "",
		[3379] = "",
		[3393] = "",
	},
	[3371] = {
		[3362] = "",
		[3363] = "",
		[3364] = "",
		[3370] = "",
		[3372] = "",
		[3378] = "",
		[3379] = "",
		[3380] = "",
	},
	[3372] = {
		[3363] = "",
		[3364] = "",
		[3365] = "",
		[3371] = "",
		[3373] = "",
		[3379] = "",
		[3380] = "",
		[3381] = "",
	},
	[3373] = {
		[3364] = "",
		[3365] = "",
		[3366] = "",
		[3372] = "",
		[3374] = "",
		[3380] = "",
		[3381] = "",
		[3382] = "",
	},
	[3374] = {
		[3365] = "",
		[3366] = "",
		[3367] = "",
		[3373] = "",
		[3375] = "",
		[3381] = "",
		[3382] = "",
		[3383] = "",
	},
	[3375] = {
		[1866] = "",
		[3198] = "",
		[3206] = "",
		[3366] = "",
		[3367] = "",
		[3374] = "",
		[3382] = "",
		[3383] = "",
	},
	[3376] = {
		[3368] = "",
		[3377] = "",
		[3384] = "",
		[3385] = "",
		[3392] = "",
	},
	[3377] = {
		[3368] = "",
		[3370] = "",
		[3376] = "",
		[3378] = "",
		[3384] = "",
		[3385] = "",
		[3386] = "",
		[3392] = "",
	},
	[3378] = {
		[3370] = "",
		[3371] = "",
		[3377] = "",
		[3379] = "",
		[3385] = "",
		[3386] = "",
		[3387] = "",
	},
	[3379] = {
		[3370] = "",
		[3371] = "",
		[3372] = "",
		[3378] = "",
		[3380] = "",
		[3386] = "",
		[3387] = "",
		[3388] = "",
	},
	[3380] = {
		[3371] = "",
		[3372] = "",
		[3373] = "",
		[3379] = "",
		[3381] = "",
		[3387] = "",
		[3388] = "",
		[3389] = "",
	},
	[3381] = {
		[3372] = "",
		[3373] = "",
		[3374] = "",
		[3380] = "",
		[3382] = "",
		[3388] = "",
		[3389] = "",
		[3390] = "",
	},
	[3382] = {
		[3373] = "",
		[3374] = "",
		[3375] = "",
		[3381] = "",
		[3383] = "",
		[3389] = "",
		[3390] = "",
	},
	[3383] = {
		[1866] = "",
		[3198] = "",
		[3211] = "",
		[3374] = "",
		[3375] = "",
		[3382] = "",
		[3390] = "",
	},
	[3384] = {
		[3376] = "",
		[3377] = "",
		[3385] = "",
	},
	[3385] = {
		[3376] = "",
		[3377] = "",
		[3378] = "",
		[3384] = "",
		[3386] = "",
	},
	[3386] = {
		[3377] = "",
		[3378] = "",
		[3379] = "",
		[3385] = "",
		[3387] = "",
	},
	[3387] = {
		[3378] = "",
		[3379] = "",
		[3380] = "",
		[3386] = "",
		[3388] = "",
	},
	[3388] = {
		[1846] = "",
		[1853] = "",
		[3379] = "",
		[3380] = "",
		[3381] = "",
		[3387] = "",
		[3389] = "",
	},
	[3389] = {
		[1846] = "",
		[1852] = "",
		[1853] = "",
		[3200] = "",
		[3380] = "",
		[3381] = "",
		[3382] = "",
		[3388] = "",
		[3390] = "",
	},
	[3390] = {
		[1853] = "",
		[1866] = "",
		[3198] = "",
		[3200] = "",
		[3381] = "",
		[3382] = "",
		[3383] = "",
		[3389] = "",
	},
	[3392] = {
		[3360] = "",
		[3361] = "",
		[3368] = "",
		[3376] = "",
		[3377] = "",
		[3394] = "",
	},
	[3393] = {
		[3361] = "",
		[3362] = "",
		[3368] = "",
		[3370] = "",
		[3394] = "",
	},
	[3394] = {
		[3392] = "",
		[3393] = "",
	},
	[3395] = {
		[3177] = "DropWait",
	},
	[3396] = {
		[929] = "",
		[930] = "",
		[1036] = "",
		[3397] = "",
		[3398] = "",
		[3415] = "",
	},
	[3397] = {
		[3396] = "",
		[3415] = "",
		[3416] = "",
	},
	[3398] = {
		[929] = "",
		[3396] = "",
		[3415] = "",
	},
	[3399] = {
		[3169] = "",
		[3170] = "",
		[3171] = "",
		[3173] = "",
		[3400] = "",
		[3403] = "",
	},
	[3400] = {
		[3399] = "",
		[3401] = "",
		[3402] = "",
		[3403] = "",
		[3404] = "",
		[3416] = "",
	},
	[3401] = {
		[3400] = "",
		[3402] = "",
		[3403] = "",
		[3418] = "",
	},
	[3402] = {
		[937] = "",
		[938] = "",
		[939] = "",
		[3400] = "",
		[3401] = "",
		[3403] = "",
		[3404] = "",
		[3417] = "",
	},
	[3403] = {
		[3399] = "",
		[3400] = "",
		[3401] = "",
		[3402] = "",
		[3404] = "",
		[3405] = "Jump",
	},
	[3404] = {
		[3400] = "",
		[3402] = "",
		[3403] = "",
		[3417] = "",
	},
	[3405] = {
		[3399] = "",
		[3400] = "",
		[3401] = "",
		[3403] = "",
		[3406] = "Jump",
	},
	[3406] = {
		[3405] = "",
		[3407] = "",
	},
	[3407] = {
		[3406] = "",
		[3408] = "DiamondGlider",
	},
	[3408] = {
		[424] = "",
		[436] = "",
		[448] = "",
		[460] = "",
		[472] = "",
		[1503] = "",
		[1506] = "",
		[3409] = "",
	},
	[3409] = {
		[3408] = "",
		[3410] = "Diamond1",
	},
	[3410] = {
		[3409] = "Diamond3",
		[3411] = "",
	},
	[3411] = {
		[3410] = "",
		[3412] = "Diamond1",
	},
	[3412] = {
		[3411] = "Diamond3",
		[3413] = "",
	},
	[3413] = {
		[3412] = "",
		[3414] = "Diamond1",
	},
	[3414] = {
		[3413] = "Diamond2",
	},
	[3415] = {
		[3396] = "",
		[3397] = "",
		[3398] = "",
		[3416] = "",
	},
	[3416] = {
		[3397] = "",
		[3400] = "Jump",
		[3415] = "",
	},
	[3417] = {
		[925] = "",
		[3402] = "Jump",
		[3418] = "",
	},
	[3418] = {
		[938] = "",
		[939] = "",
		[3401] = "Jump",
		[3417] = "",
	},
	[3419] = {
		[1015] = "",
		[3420] = "",
		[3421] = "",
		[3423] = "",
		[3426] = "",
		[3427] = "",
	},
	[3420] = {
		[1003] = "",
		[1004] = "",
		[3419] = "",
	},
	[3421] = {
		[3425] = "",
		[3426] = "",
		[3427] = "",
		[3428] = "",
		[3429] = "",
	},
	[3422] = {
		[1018] = "Jump",
		[3423] = "",
		[3424] = "",
	},
	[3423] = {
		[1017] = "Jump",
		[3422] = "",
	},
	[3424] = {
		[3422] = "",
		[3425] = "",
	},
	[3425] = {
		[3421] = "",
		[3424] = "Jump",
		[3426] = "",
		[3427] = "",
		[3428] = "",
	},
	[3426] = {
		[1777] = "",
		[1782] = "",
		[1787] = "",
		[3421] = "",
		[3425] = "",
		[3427] = "",
		[3429] = "",
	},
	[3427] = {
		[1806] = "",
		[2999] = "",
		[3421] = "",
		[3425] = "",
		[3426] = "",
		[3428] = "",
		[3429] = "",
	},
	[3428] = {
		[1734] = "",
		[1736] = "",
		[1737] = "",
		[3000] = "",
		[3421] = "",
		[3425] = "",
		[3427] = "",
		[3429] = "",
	},
	[3429] = {
		[3421] = "",
		[3426] = "",
		[3427] = "",
		[3428] = "",
	},
	[3430] = {
		[947] = "",
		[3431] = "Jump",
		[3432] = "",
		[3434] = "",
		[3457] = "",
		[3458] = "",
	},
	[3431] = {
		[1113] = "",
		[1124] = "",
		[1135] = "",
		[1146] = "",
		[1157] = "",
		[3430] = "",
		[3432] = "",
		[3433] = "",
	},
	[3432] = {
		[3430] = "",
		[3433] = "Jump",
		[3457] = "",
		[3458] = "",
	},
	[3433] = {
		[1102] = "",
		[1113] = "",
		[1124] = "",
		[1135] = "",
		[3430] = "",
		[3431] = "",
		[3432] = "",
	},
	[3434] = {
		[3430] = "",
		[3435] = "",
	},
	[3435] = {
		[1201] = "Jump",
		[3434] = "",
		[3436] = "Night",
	},
	[3436] = {
		[3435] = "Night",
		[3437] = "",
	},
	[3437] = {
		[3436] = "",
		[3438] = "Night",
	},
	[3438] = {
		[3437] = "Night",
		[3439] = "",
	},
	[3439] = {
		[3438] = "",
		[3440] = "Night",
	},
	[3440] = {
		[3439] = "Night",
		[3441] = "",
	},
	[3441] = {
		[3440] = "",
		[3442] = "Night",
	},
	[3442] = {
		[3441] = "Night",
		[3443] = "",
	},
	[3443] = {
		[3442] = "",
		[3444] = "Night",
	},
	[3444] = {
		[3443] = "Night",
		[3445] = "",
	},
	[3445] = {
		[3444] = "",
		[3446] = "Night",
	},
	[3446] = {
		[3445] = "Night",
		[3447] = "",
	},
	[3447] = {
		[3446] = "",
		[3448] = "Night",
	},
	[3448] = {
		[3447] = "Night",
		[3449] = "",
	},
	[3449] = {
		[3448] = "",
		[3450] = "Night",
	},
	[3450] = {
		[3449] = "Night",
		[3451] = "",
	},
	[3451] = {
		[3450] = "",
		[3452] = "Night",
	},
	[3452] = {
		[3451] = "Night",
		[3453] = "",
	},
	[3453] = {
		[3452] = "",
		[3454] = "",
		[3456] = "",
	},
	[3454] = {
		[3453] = "",
		[3455] = "",
	},
	[3455] = {
		[3453] = "",
		[3454] = "",
	},
	[3456] = {
		[3457] = "",
	},
	[3457] = {
		[925] = "",
		[936] = "",
		[947] = "",
		[3430] = "",
		[3432] = "",
		[3458] = "",
	},
	[3458] = {
		[925] = "",
		[936] = "",
		[947] = "",
		[3430] = "",
		[3432] = "",
		[3457] = "",
		[3459] = "Jump1",
	},
	[3459] = {
		[3458] = "",
		[3460] = "",
	},
	[3460] = {
		[3459] = "",
		[3461] = "",
		[3462] = "",
		[3463] = "",
	},
	[3461] = {
		[3462] = "",
		[3463] = "",
	},
	[3462] = {
		[3461] = "",
		[3463] = "",
	},
	[3463] = {
		[3460] = "Jump",
		[3461] = "",
		[3462] = "",
	},
	[3464] = {
		[1097] = "",
		[1098] = "",
		[1110] = "",
		[1121] = "",
		[1132] = "",
		[1143] = "",
		[1152] = "",
		[1153] = "",
	},
	[3465] = {
		[2079] = "",
		[2080] = "",
		[2082] = "",
		[2085] = "",
		[2088] = "",
		[2120] = "",
	},
	[3466] = {
		[1993] = "",
		[1995] = "",
		[2841] = "",
		[2842] = "",
		[3467] = "Jump1",
	},
	[3467] = {
		[2059] = "Jump1",
		[3466] = "",
	},
	[3468] = {
		[2059] = "",
		[2100] = "",
		[2103] = "",
		[2106] = "",
		[2107] = "",
		[2148] = "CoconutJump",
	},
	[3469] = {
		[2094] = "",
		[2097] = "",
		[2100] = "",
		[2148] = "CoconutJump",
	},
	[3470] = {
		[2148] = "",
		[2157] = "",
		[2158] = "",
		[2159] = "",
		[3471] = "",
		[3604] = "Jump1",
		[3605] = "Jump1",
	},
	[3471] = {
		[2148] = "",
		[2157] = "",
		[2158] = "",
		[2159] = "",
		[3470] = "",
		[3604] = "Jump1",
		[3605] = "Jump1",
	},
	[3472] = {
		[2099] = "",
		[2100] = "",
		[2103] = "",
		[2105] = "",
		[2106] = "",
	},
	[3473] = {
		[814] = "",
		[815] = "",
		[816] = "",
		[817] = "",
		[2173] = "",
		[2176] = "",
		[3474] = "",
		[3478] = "",
		[3479] = "",
	},
	[3474] = {
		[816] = "",
		[817] = "",
		[818] = "",
		[3473] = "",
		[3475] = "",
		[3478] = "",
		[3479] = "",
		[3480] = "",
	},
	[3475] = {
		[817] = "",
		[818] = "",
		[3474] = "",
		[3476] = "",
		[3479] = "",
		[3480] = "",
		[3481] = "",
	},
	[3476] = {
		[817] = "",
		[818] = "",
		[819] = "",
		[3475] = "",
		[3477] = "",
		[3480] = "",
		[3481] = "",
		[3482] = "",
	},
	[3477] = {
		[818] = "",
		[819] = "",
		[3476] = "",
		[3481] = "",
		[3482] = "",
		[3483] = "",
	},
	[3478] = {
		[2171] = "",
		[2173] = "",
		[2174] = "",
		[2176] = "",
		[2177] = "",
		[3473] = "",
		[3474] = "",
		[3479] = "",
		[3484] = "",
		[3485] = "",
	},
	[3479] = {
		[3473] = "",
		[3474] = "",
		[3475] = "",
		[3478] = "",
		[3480] = "",
		[3484] = "",
		[3485] = "",
		[3486] = "",
	},
	[3480] = {
		[3474] = "",
		[3475] = "",
		[3476] = "",
		[3479] = "",
		[3481] = "",
		[3485] = "",
		[3486] = "",
		[3487] = "",
	},
	[3481] = {
		[3475] = "",
		[3476] = "",
		[3477] = "",
		[3480] = "",
		[3482] = "",
		[3486] = "",
		[3487] = "",
		[3488] = "",
	},
	[3482] = {
		[3476] = "",
		[3477] = "",
		[3481] = "",
		[3483] = "",
		[3487] = "",
		[3488] = "",
		[3489] = "",
	},
	[3483] = {
		[3477] = "",
		[3482] = "",
		[3488] = "",
		[3489] = "",
		[3540] = "",
	},
	[3484] = {
		[2171] = "",
		[2174] = "",
		[2177] = "",
		[3478] = "",
		[3479] = "",
		[3485] = "",
		[3490] = "",
		[3491] = "",
	},
	[3485] = {
		[3478] = "",
		[3479] = "",
		[3480] = "",
		[3484] = "",
		[3486] = "",
		[3490] = "",
		[3491] = "",
		[3492] = "",
	},
	[3486] = {
		[3479] = "",
		[3480] = "",
		[3481] = "",
		[3485] = "",
		[3487] = "",
		[3491] = "",
		[3492] = "",
		[3493] = "",
	},
	[3487] = {
		[3480] = "",
		[3481] = "",
		[3482] = "",
		[3486] = "",
		[3488] = "",
		[3492] = "",
		[3493] = "",
		[3494] = "",
	},
	[3488] = {
		[3481] = "",
		[3482] = "",
		[3483] = "",
		[3487] = "",
		[3489] = "",
		[3493] = "",
		[3494] = "",
		[3495] = "",
	},
	[3489] = {
		[3482] = "",
		[3483] = "",
		[3488] = "",
		[3494] = "",
		[3495] = "",
		[3540] = "",
	},
	[3490] = {
		[2168] = "",
		[2171] = "",
		[2173] = "",
		[2174] = "",
		[3484] = "",
		[3485] = "",
		[3491] = "",
		[3496] = "",
		[3497] = "",
	},
	[3491] = {
		[3484] = "",
		[3485] = "",
		[3486] = "",
		[3490] = "",
		[3492] = "",
		[3496] = "",
		[3497] = "",
		[3498] = "",
	},
	[3492] = {
		[3485] = "",
		[3486] = "",
		[3487] = "",
		[3491] = "",
		[3493] = "",
		[3497] = "",
		[3498] = "",
		[3499] = "",
	},
	[3493] = {
		[3486] = "",
		[3487] = "",
		[3488] = "",
		[3492] = "",
		[3494] = "",
		[3498] = "",
		[3499] = "",
		[3500] = "",
	},
	[3494] = {
		[3487] = "",
		[3488] = "",
		[3489] = "",
		[3493] = "",
		[3495] = "",
		[3499] = "",
		[3500] = "",
		[3501] = "",
	},
	[3495] = {
		[3488] = "",
		[3489] = "",
		[3494] = "",
		[3500] = "",
		[3501] = "",
		[3540] = "",
	},
	[3496] = {
		[2171] = "",
		[2173] = "",
		[3490] = "",
		[3491] = "",
		[3497] = "",
		[3502] = "",
		[3503] = "",
		[3604] = "",
	},
	[3497] = {
		[3490] = "",
		[3491] = "",
		[3492] = "",
		[3496] = "",
		[3498] = "",
		[3502] = "",
		[3503] = "",
		[3504] = "",
	},
	[3498] = {
		[3491] = "",
		[3492] = "",
		[3493] = "",
		[3497] = "",
		[3499] = "",
		[3503] = "",
		[3504] = "",
		[3505] = "",
	},
	[3499] = {
		[3492] = "",
		[3493] = "",
		[3494] = "",
		[3498] = "",
		[3500] = "",
		[3504] = "",
		[3505] = "",
		[3506] = "",
	},
	[3500] = {
		[3493] = "",
		[3494] = "",
		[3495] = "",
		[3499] = "",
		[3501] = "",
		[3505] = "",
		[3506] = "",
		[3507] = "",
	},
	[3501] = {
		[3494] = "",
		[3495] = "",
		[3500] = "",
		[3506] = "",
		[3507] = "",
		[3540] = "",
	},
	[3502] = {
		[2168] = "",
		[2171] = "",
		[3496] = "",
		[3497] = "",
		[3503] = "",
		[3508] = "",
		[3509] = "",
	},
	[3503] = {
		[3496] = "",
		[3497] = "",
		[3498] = "",
		[3502] = "",
		[3504] = "",
		[3508] = "",
		[3509] = "",
		[3510] = "",
	},
	[3504] = {
		[3497] = "",
		[3498] = "",
		[3499] = "",
		[3503] = "",
		[3505] = "",
		[3509] = "",
		[3510] = "",
		[3511] = "",
	},
	[3505] = {
		[3498] = "",
		[3499] = "",
		[3500] = "",
		[3504] = "",
		[3506] = "",
		[3510] = "",
		[3511] = "",
		[3512] = "",
	},
	[3506] = {
		[3499] = "",
		[3500] = "",
		[3501] = "",
		[3505] = "",
		[3507] = "",
		[3511] = "",
		[3512] = "",
	},
	[3507] = {
		[3500] = "",
		[3501] = "",
		[3506] = "",
		[3512] = "",
		[3517] = "",
		[3540] = "",
		[3595] = "Jump1",
	},
	[3508] = {
		[2168] = "",
		[3502] = "",
		[3503] = "",
		[3509] = "",
		[3513] = "",
		[3514] = "",
		[3604] = "",
	},
	[3509] = {
		[3502] = "",
		[3503] = "",
		[3504] = "",
		[3508] = "",
		[3510] = "",
		[3513] = "",
		[3514] = "",
		[3515] = "",
	},
	[3510] = {
		[3503] = "",
		[3504] = "",
		[3505] = "",
		[3509] = "",
		[3511] = "",
		[3514] = "",
		[3515] = "",
		[3516] = "",
	},
	[3511] = {
		[3504] = "",
		[3505] = "",
		[3506] = "",
		[3510] = "",
		[3512] = "",
		[3515] = "",
		[3516] = "",
		[3517] = "",
	},
	[3512] = {
		[3505] = "",
		[3506] = "",
		[3507] = "",
		[3511] = "",
		[3516] = "",
		[3517] = "",
	},
	[3513] = {
		[2157] = "",
		[3508] = "",
		[3509] = "",
		[3514] = "",
		[3518] = "",
		[3519] = "",
		[3604] = "",
	},
	[3514] = {
		[3508] = "",
		[3509] = "",
		[3510] = "",
		[3513] = "",
		[3515] = "",
		[3518] = "",
		[3519] = "",
		[3520] = "",
	},
	[3515] = {
		[3509] = "",
		[3510] = "",
		[3511] = "",
		[3514] = "",
		[3516] = "",
		[3519] = "",
		[3520] = "",
		[3521] = "",
	},
	[3516] = {
		[3510] = "",
		[3511] = "",
		[3512] = "",
		[3515] = "",
		[3517] = "",
		[3520] = "",
		[3521] = "",
	},
	[3517] = {
		[3507] = "",
		[3511] = "",
		[3512] = "",
		[3516] = "",
		[3521] = "",
		[3525] = "",
		[3529] = "",
		[3586] = "Jump1",
		[3592] = "Jump1",
	},
	[3518] = {
		[2158] = "",
		[3513] = "",
		[3514] = "",
		[3519] = "",
		[3522] = "",
		[3523] = "",
	},
	[3519] = {
		[3513] = "",
		[3514] = "",
		[3515] = "",
		[3518] = "",
		[3520] = "",
		[3522] = "",
		[3523] = "",
		[3524] = "",
		[3604] = "",
	},
	[3520] = {
		[3514] = "",
		[3515] = "",
		[3516] = "",
		[3519] = "",
		[3521] = "",
		[3523] = "",
		[3524] = "",
		[3525] = "",
	},
	[3521] = {
		[3515] = "",
		[3516] = "",
		[3517] = "",
		[3520] = "",
		[3524] = "",
		[3525] = "",
	},
	[3522] = {
		[2154] = "",
		[2158] = "",
		[3518] = "",
		[3519] = "",
		[3523] = "",
		[3526] = "",
		[3527] = "",
	},
	[3523] = {
		[3518] = "",
		[3519] = "",
		[3520] = "",
		[3522] = "",
		[3524] = "",
		[3526] = "",
		[3527] = "",
		[3528] = "",
	},
	[3524] = {
		[3519] = "",
		[3520] = "",
		[3521] = "",
		[3523] = "",
		[3525] = "",
		[3527] = "",
		[3528] = "",
		[3529] = "",
	},
	[3525] = {
		[3517] = "",
		[3520] = "",
		[3521] = "",
		[3524] = "",
		[3528] = "",
		[3529] = "",
	},
	[3526] = {
		[2154] = "",
		[2158] = "",
		[3522] = "",
		[3523] = "",
		[3527] = "",
		[3530] = "",
		[3531] = "",
	},
	[3527] = {
		[3522] = "",
		[3523] = "",
		[3524] = "",
		[3526] = "",
		[3528] = "",
		[3530] = "",
		[3531] = "",
		[3532] = "",
	},
	[3528] = {
		[3523] = "",
		[3524] = "",
		[3525] = "",
		[3527] = "",
		[3529] = "",
		[3531] = "",
		[3532] = "",
	},
	[3529] = {
		[3517] = "",
		[3524] = "",
		[3525] = "",
		[3528] = "",
		[3532] = "",
		[3535] = "",
		[3572] = "Jump1",
	},
	[3530] = {
		[2150] = "",
		[2154] = "",
		[2158] = "",
		[3526] = "",
		[3527] = "",
		[3531] = "",
		[3533] = "",
		[3534] = "",
	},
	[3531] = {
		[3526] = "",
		[3527] = "",
		[3528] = "",
		[3530] = "",
		[3532] = "",
		[3533] = "",
		[3534] = "",
		[3535] = "",
	},
	[3532] = {
		[3527] = "",
		[3528] = "",
		[3529] = "",
		[3531] = "",
		[3534] = "",
		[3535] = "",
	},
	[3533] = {
		[2146] = "",
		[2150] = "",
		[2154] = "",
		[3530] = "",
		[3531] = "",
		[3534] = "",
		[3536] = "",
		[3537] = "",
	},
	[3534] = {
		[3530] = "",
		[3531] = "",
		[3532] = "",
		[3533] = "",
		[3535] = "",
		[3536] = "",
		[3537] = "",
	},
	[3535] = {
		[3529] = "",
		[3531] = "",
		[3532] = "",
		[3534] = "",
		[3537] = "",
		[3539] = "",
		[3563] = "Jump1",
	},
	[3536] = {
		[2146] = "",
		[2150] = "",
		[2154] = "",
		[3533] = "",
		[3534] = "",
		[3537] = "",
		[3538] = "",
		[3539] = "",
	},
	[3537] = {
		[3533] = "",
		[3534] = "",
		[3535] = "",
		[3536] = "",
		[3538] = "",
		[3539] = "",
	},
	[3538] = {
		[2146] = "",
		[2150] = "",
		[3536] = "",
		[3537] = "",
		[3539] = "",
	},
	[3539] = {
		[3535] = "",
		[3536] = "",
		[3537] = "",
		[3538] = "",
	},
	[3540] = {
		[3483] = "",
		[3489] = "",
		[3495] = "",
		[3501] = "",
		[3507] = "",
	},
	[3541] = {
		[1398] = "Jump1",
		[3542] = "",
		[3553] = "",
		[3554] = "",
	},
	[3542] = {
		[1397] = "Jump1",
		[1398] = "Jump1",
		[3541] = "",
		[3543] = "",
		[3553] = "",
		[3554] = "",
		[3555] = "",
	},
	[3543] = {
		[1397] = "Jump1",
		[3542] = "",
		[3544] = "",
		[3554] = "",
		[3555] = "",
		[3556] = "",
	},
	[3544] = {
		[1396] = "Jump1",
		[1397] = "Jump1",
		[3543] = "",
		[3545] = "",
		[3555] = "",
		[3556] = "",
		[3557] = "",
	},
	[3545] = {
		[1395] = "Jump1",
		[1396] = "Jump1",
		[3544] = "",
		[3546] = "",
		[3556] = "",
		[3557] = "",
		[3558] = "",
	},
	[3546] = {
		[1394] = "Jump1",
		[1395] = "Jump1",
		[1396] = "Jump1",
		[3545] = "",
		[3547] = "",
		[3557] = "",
		[3558] = "",
		[3559] = "",
	},
	[3547] = {
		[1393] = "Jump1",
		[1394] = "Jump1",
		[1395] = "Jump1",
		[1396] = "Jump1",
		[3546] = "",
		[3548] = "",
		[3558] = "",
		[3559] = "",
		[3560] = "",
	},
	[3548] = {
		[1393] = "Jump1",
		[1394] = "Jump1",
		[1395] = "Jump1",
		[3547] = "",
		[3549] = "",
		[3559] = "",
		[3560] = "",
		[3561] = "",
	},
	[3549] = {
		[1392] = "Jump1",
		[1393] = "Jump1",
		[1394] = "Jump1",
		[3548] = "",
		[3550] = "",
		[3560] = "",
		[3561] = "",
		[3562] = "",
	},
	[3550] = {
		[1391] = "Jump1",
		[1392] = "Jump1",
		[1393] = "Jump1",
		[3549] = "",
		[3551] = "",
		[3561] = "",
		[3562] = "",
		[3563] = "",
	},
	[3551] = {
		[1390] = "Jump1",
		[1391] = "Jump1",
		[1392] = "Jump1",
		[1393] = "Jump1",
		[3550] = "",
		[3552] = "",
		[3562] = "",
		[3563] = "",
	},
	[3552] = {
		[3534] = "",
		[3537] = "",
		[3539] = "",
		[3551] = "",
		[3563] = "",
	},
	[3553] = {
		[3541] = "",
		[3542] = "",
		[3554] = "",
		[3564] = "",
	},
	[3554] = {
		[3541] = "",
		[3542] = "",
		[3543] = "",
		[3553] = "",
		[3555] = "",
		[3564] = "",
		[3565] = "",
	},
	[3555] = {
		[3542] = "",
		[3543] = "",
		[3544] = "",
		[3554] = "",
		[3556] = "",
		[3564] = "",
		[3565] = "",
		[3566] = "",
	},
	[3556] = {
		[3543] = "",
		[3544] = "",
		[3545] = "",
		[3555] = "",
		[3557] = "",
		[3565] = "",
		[3566] = "",
	},
	[3557] = {
		[3544] = "",
		[3545] = "",
		[3546] = "",
		[3556] = "",
		[3558] = "",
		[3566] = "",
		[3568] = "",
	},
	[3558] = {
		[3545] = "",
		[3546] = "",
		[3547] = "",
		[3557] = "",
		[3559] = "",
		[3568] = "",
		[3569] = "",
	},
	[3559] = {
		[3546] = "",
		[3547] = "",
		[3548] = "",
		[3558] = "",
		[3560] = "",
		[3568] = "",
		[3569] = "",
		[3570] = "",
	},
	[3560] = {
		[3547] = "",
		[3548] = "",
		[3549] = "",
		[3559] = "",
		[3561] = "",
		[3569] = "",
		[3570] = "",
		[3571] = "",
	},
	[3561] = {
		[3548] = "",
		[3549] = "",
		[3550] = "",
		[3560] = "",
		[3562] = "",
		[3570] = "",
		[3571] = "",
		[3572] = "",
	},
	[3562] = {
		[3549] = "",
		[3550] = "",
		[3551] = "",
		[3561] = "",
		[3563] = "",
		[3571] = "",
		[3572] = "",
		[3600] = "",
	},
	[3563] = {
		[3535] = "",
		[3550] = "",
		[3551] = "",
		[3552] = "",
		[3562] = "",
		[3600] = "",
	},
	[3564] = {
		[3553] = "",
		[3554] = "",
		[3555] = "",
		[3565] = "",
		[3573] = "",
	},
	[3565] = {
		[3554] = "",
		[3555] = "",
		[3556] = "",
		[3564] = "",
		[3566] = "",
		[3573] = "",
		[3574] = "",
	},
	[3566] = {
		[3555] = "",
		[3556] = "",
		[3557] = "",
		[3565] = "",
		[3573] = "",
		[3574] = "",
	},
	[3568] = {
		[3557] = "",
		[3558] = "",
		[3559] = "",
		[3569] = "",
		[3576] = "",
		[3577] = "",
	},
	[3569] = {
		[3558] = "",
		[3559] = "",
		[3560] = "",
		[3568] = "",
		[3570] = "",
		[3576] = "",
		[3577] = "",
		[3578] = "",
	},
	[3570] = {
		[3559] = "",
		[3560] = "",
		[3561] = "",
		[3569] = "",
		[3571] = "",
		[3577] = "",
		[3578] = "",
		[3579] = "",
	},
	[3571] = {
		[3560] = "",
		[3561] = "",
		[3562] = "",
		[3570] = "",
		[3572] = "",
		[3578] = "",
		[3579] = "",
		[3580] = "",
	},
	[3572] = {
		[3529] = "",
		[3561] = "",
		[3562] = "",
		[3571] = "",
		[3579] = "",
		[3580] = "",
		[3600] = "",
	},
	[3573] = {
		[3564] = "",
		[3565] = "",
		[3566] = "",
		[3574] = "",
		[3581] = "",
	},
	[3574] = {
		[3565] = "",
		[3566] = "",
		[3573] = "",
		[3581] = "",
	},
	[3576] = {
		[3568] = "",
		[3569] = "",
		[3577] = "",
		[3583] = "",
		[3584] = "",
	},
	[3577] = {
		[3568] = "",
		[3569] = "",
		[3570] = "",
		[3576] = "",
		[3578] = "",
		[3583] = "",
		[3584] = "",
		[3585] = "",
	},
	[3578] = {
		[3569] = "",
		[3570] = "",
		[3571] = "",
		[3577] = "",
		[3579] = "",
		[3584] = "",
		[3585] = "",
		[3586] = "",
	},
	[3579] = {
		[3570] = "",
		[3571] = "",
		[3572] = "",
		[3578] = "",
		[3580] = "",
		[3585] = "",
		[3586] = "",
		[3587] = "",
	},
	[3580] = {
		[3571] = "",
		[3572] = "",
		[3579] = "",
		[3586] = "",
		[3587] = "",
		[3600] = "",
	},
	[3581] = {
		[3573] = "",
		[3574] = "",
		[3588] = "",
	},
	[3583] = {
		[3576] = "",
		[3577] = "",
		[3584] = "",
		[3588] = "",
		[3589] = "",
		[3590] = "",
	},
	[3584] = {
		[3576] = "",
		[3577] = "",
		[3578] = "",
		[3583] = "",
		[3585] = "",
		[3589] = "",
		[3590] = "",
		[3591] = "",
	},
	[3585] = {
		[3577] = "",
		[3578] = "",
		[3579] = "",
		[3584] = "",
		[3586] = "",
		[3590] = "",
		[3591] = "",
		[3592] = "",
	},
	[3586] = {
		[3517] = "",
		[3578] = "",
		[3579] = "",
		[3580] = "",
		[3585] = "",
		[3587] = "",
		[3591] = "",
		[3592] = "",
	},
	[3587] = {
		[3516] = "",
		[3520] = "",
		[3521] = "",
		[3524] = "",
		[3579] = "",
		[3580] = "",
		[3586] = "",
	},
	[3588] = {
		[3581] = "",
		[3583] = "",
		[3589] = "",
		[3593] = "",
	},
	[3589] = {
		[3583] = "",
		[3584] = "",
		[3588] = "",
		[3590] = "",
		[3593] = "",
		[3594] = "",
	},
	[3590] = {
		[3583] = "",
		[3584] = "",
		[3585] = "",
		[3589] = "",
		[3591] = "",
		[3593] = "",
		[3594] = "",
		[3595] = "",
	},
	[3591] = {
		[3584] = "",
		[3585] = "",
		[3586] = "",
		[3590] = "",
		[3592] = "",
		[3594] = "",
		[3595] = "",
		[3596] = "",
	},
	[3592] = {
		[3517] = "",
		[3585] = "",
		[3586] = "",
		[3591] = "",
		[3595] = "",
		[3596] = "",
	},
	[3593] = {
		[3588] = "",
		[3589] = "",
		[3590] = "",
		[3594] = "",
		[3597] = "",
	},
	[3594] = {
		[3589] = "",
		[3590] = "",
		[3591] = "",
		[3593] = "",
		[3595] = "",
		[3597] = "",
		[3598] = "",
	},
	[3595] = {
		[3507] = "",
		[3590] = "",
		[3591] = "",
		[3592] = "",
		[3594] = "",
		[3596] = "",
		[3598] = "",
	},
	[3596] = {
		[3500] = "",
		[3501] = "",
		[3506] = "",
		[3511] = "",
		[3516] = "",
		[3591] = "",
		[3592] = "",
		[3595] = "",
	},
	[3597] = {
		[3593] = "",
		[3594] = "",
		[3598] = "",
		[3599] = "",
	},
	[3598] = {
		[3594] = "",
		[3595] = "",
		[3597] = "",
		[3599] = "",
	},
	[3599] = {
		[3483] = "",
		[3488] = "",
		[3489] = "",
		[3494] = "",
		[3500] = "",
		[3506] = "",
		[3597] = "",
		[3598] = "",
	},
	[3600] = {
		[3523] = "",
		[3524] = "",
		[3527] = "",
		[3528] = "",
		[3531] = "",
		[3532] = "",
		[3534] = "",
		[3535] = "",
		[3537] = "",
		[3562] = "",
		[3563] = "",
		[3572] = "",
		[3580] = "",
	},
	[3601] = {
		[865] = "",
		[866] = "",
		[867] = "",
		[868] = "",
		[3602] = "",
		[3603] = "",
	},
	[3602] = {
		[866] = "",
		[867] = "",
		[868] = "",
		[3601] = "",
		[3603] = "",
	},
	[3603] = {
		[3601] = "",
		[3602] = "",
	},
	[3604] = {
		[2168] = "",
		[2169] = "",
		[3470] = "",
		[3471] = "",
		[3508] = "Jump1",
		[3513] = "Jump1",
		[3519] = "Jump1",
		[3605] = "",
	},
	[3605] = {
		[2168] = "",
		[2169] = "",
		[3470] = "",
		[3471] = "",
		[3604] = "",
		[3622] = "Jump1",
	},
	[3606] = {
		[1437] = "",
		[1438] = "",
		[1439] = "",
		[1445] = "",
		[1448] = "",
		[1453] = "",
		[1456] = "",
		[1461] = "",
		[1462] = "",
		[1463] = "",
		[1464] = "",
	},
	[3607] = {
		[1323] = "",
		[3608] = "",
	},
	[3608] = {
		[1323] = "",
		[1334] = "",
		[3607] = "",
		[3609] = "",
	},
	[3609] = {
		[1323] = "",
		[1334] = "",
		[3608] = "",
		[3610] = "",
	},
	[3610] = {
		[1334] = "",
		[1345] = "",
		[3609] = "",
		[3611] = "",
	},
	[3611] = {
		[1334] = "",
		[1345] = "",
		[1356] = "",
		[3610] = "",
		[3612] = "",
	},
	[3612] = {
		[1345] = "",
		[1356] = "",
		[1367] = "",
		[3611] = "",
		[3613] = "",
	},
	[3613] = {
		[1356] = "",
		[1367] = "",
		[3612] = "",
		[3614] = "",
	},
	[3614] = {
		[1356] = "",
		[1367] = "",
		[1378] = "",
		[3613] = "",
		[3615] = "",
	},
	[3615] = {
		[1367] = "",
		[1378] = "",
		[1389] = "",
		[3614] = "",
		[3616] = "",
	},
	[3616] = {
		[1378] = "",
		[1389] = "",
		[3615] = "",
		[3617] = "",
	},
	[3617] = {
		[1378] = "",
		[1389] = "",
		[1400] = "",
		[3616] = "",
		[3618] = "",
	},
	[3618] = {
		[1389] = "",
		[1400] = "",
		[3617] = "",
	},
	[3619] = {
		[2796] = "",
		[2797] = "",
		[2798] = "",
		[2802] = "",
		[2845] = "",
	},
	[3620] = {
		[806] = "",
		[813] = "",
		[2061] = "",
		[2065] = "",
		[2069] = "",
		[2073] = "",
		[2173] = "",
		[2176] = "",
		[2843] = "",
		[3621] = "",
	},
	[3621] = {
		[806] = "",
		[813] = "",
		[820] = "",
		[2066] = "",
		[2070] = "",
		[2840] = "",
		[2843] = "",
		[3620] = "",
	},
	[3622] = {
		[2168] = "",
		[3605] = "",
		[3623] = "",
		[3625] = "",
		[3626] = "",
		[3627] = "",
	},
	[3623] = {
		[2168] = "",
		[2170] = "",
		[2171] = "",
		[2173] = "",
		[3622] = "",
		[3624] = "",
		[3625] = "",
		[3626] = "",
		[3627] = "",
	},
	[3624] = {
		[2170] = "",
		[2173] = "",
		[2176] = "",
		[3620] = "",
		[3623] = "",
		[3625] = "",
		[3627] = "",
	},
	[3625] = {
		[2057] = "",
		[2061] = "",
		[2065] = "",
		[2069] = "",
		[3622] = "",
		[3623] = "",
		[3624] = "",
		[3626] = "",
	},
	[3626] = {
		[2061] = "",
		[2062] = "",
		[2065] = "",
		[3622] = "",
		[3623] = "",
		[3625] = "",
		[3627] = "",
	},
	[3627] = {
		[3622] = "",
		[3623] = "",
		[3624] = "",
		[3626] = "",
		[3628] = "",
	},
	[3628] = {
		[2056] = "",
		[2100] = "",
		[3627] = "Jump1",
		[3629] = "",
	},
	[3629] = {
		[3628] = "",
		[3630] = "",
	},
	[3630] = {
		[2051] = "",
		[2052] = "",
		[2055] = "",
		[3629] = "",
		[3631] = "Jump1",
	},
	[3631] = {
		[2051] = "",
		[2052] = "",
		[2096] = "",
		[2097] = "",
		[3468] = "",
		[3630] = "",
		[3632] = "Jump1",
		[3633] = "",
	},
	[3632] = {
		[1987] = "",
		[2047] = "",
		[2096] = "",
		[2097] = "",
		[2100] = "",
		[2103] = "",
		[3631] = "",
		[3634] = "",
	},
	[3633] = {
		[1987] = "",
		[3631] = "",
		[3634] = "",
	},
	[3634] = {
		[1946] = "",
		[1950] = "",
		[1954] = "",
		[1955] = "",
		[3633] = "",
	},
	[3635] = {
		[2052] = "Jump1",
	},
	[3636] = {
		[3631] = "",
		[3632] = "",
	},
	[3637] = {
		[2487] = "",
		[2488] = "",
		[2489] = "",
		[3638] = "",
		[3639] = "",
		[3641] = "",
		[3642] = "",
		[3643] = "",
		[3663] = "",
	},
	[3638] = {
		[3637] = "",
		[3640] = "",
		[3641] = "",
	},
	[3639] = {
		[2488] = "",
		[2489] = "",
		[2490] = "",
		[2491] = "",
		[3637] = "",
		[3642] = "",
		[3643] = "",
		[3663] = "",
	},
	[3640] = {
		[668] = "",
		[678] = "",
		[688] = "",
		[698] = "",
		[708] = "",
		[2488] = "",
		[2489] = "",
		[3638] = "",
		[3641] = "",
	},
	[3641] = {
		[648] = "",
		[658] = "",
		[668] = "",
		[678] = "",
		[688] = "",
		[2386] = "",
		[2487] = "",
		[2488] = "",
		[2489] = "",
		[3637] = "",
		[3638] = "",
		[3640] = "",
	},
	[3642] = {
		[3637] = "",
		[3639] = "",
		[3643] = "",
		[3644] = "",
		[3645] = "",
		[3646] = "",
		[3647] = "",
		[3663] = "",
	},
	[3643] = {
		[3637] = "",
		[3639] = "",
		[3642] = "",
		[3644] = "",
		[3645] = "",
		[3646] = "",
		[3647] = "",
		[3663] = "",
	},
	[3644] = {
		[3642] = "",
		[3643] = "",
		[3645] = "",
		[3646] = "",
		[3647] = "",
	},
	[3645] = {
		[3642] = "",
		[3643] = "",
		[3644] = "",
		[3646] = "",
		[3647] = "",
	},
	[3646] = {
		[3642] = "",
		[3643] = "",
		[3644] = "",
		[3645] = "",
		[3647] = "",
		[3649] = "Jump1",
	},
	[3647] = {
		[3642] = "",
		[3643] = "",
		[3644] = "",
		[3645] = "",
		[3646] = "",
		[3648] = "Jump1",
	},
	[3648] = {
		[3647] = "",
		[3649] = "",
		[3650] = "",
		[3651] = "",
	},
	[3649] = {
		[3646] = "",
		[3648] = "",
		[3650] = "",
		[3651] = "",
	},
	[3650] = {
		[3648] = "",
		[3649] = "",
		[3651] = "",
		[3652] = "Jump1",
	},
	[3651] = {
		[3648] = "",
		[3649] = "",
		[3650] = "",
		[3653] = "Jump1",
	},
	[3652] = {
		[3650] = "",
		[3653] = "",
		[3654] = "",
		[3655] = "",
	},
	[3653] = {
		[3651] = "",
		[3652] = "",
		[3654] = "",
		[3655] = "",
	},
	[3654] = {
		[3652] = "",
		[3653] = "",
		[3655] = "",
		[3657] = "Jump1",
	},
	[3655] = {
		[3652] = "",
		[3653] = "",
		[3654] = "",
		[3656] = "Jump1",
	},
	[3656] = {
		[3655] = "",
		[3657] = "",
		[3658] = "",
		[3659] = "",
	},
	[3657] = {
		[3654] = "",
		[3656] = "",
		[3658] = "",
		[3659] = "",
	},
	[3658] = {
		[3656] = "",
		[3657] = "",
		[3659] = "",
		[3660] = "Jump1",
	},
	[3659] = {
		[3656] = "",
		[3657] = "",
		[3658] = "",
		[3661] = "Jump1",
	},
	[3660] = {
		[3658] = "",
		[3661] = "",
		[3662] = "",
	},
	[3661] = {
		[3659] = "",
		[3660] = "",
		[3662] = "",
	},
	[3662] = {
		[3660] = "",
		[3661] = "",
		[3663] = "",
	},
	[3663] = {
		[2488] = "",
		[3637] = "",
		[3639] = "",
		[3642] = "",
		[3643] = "",
	},
	[3664] = {
		[3665] = "",
	},
	[3665] = {
		[3664] = "",
		[3666] = "",
		[3671] = "",
	},
	[3666] = {
		[3665] = "",
		[3667] = "",
		[3668] = "",
		[3671] = "",
	},
	[3667] = {
		[3666] = "",
		[3668] = "",
		[3671] = "",
	},
	[3668] = {
		[3666] = "",
		[3667] = "",
		[3669] = "",
		[3671] = "",
	},
	[3669] = {
		[3668] = "",
		[3670] = "",
		[3671] = "",
	},
	[3670] = {
		[3669] = "",
	},
	[3671] = {
		[3665] = "",
		[3666] = "",
		[3667] = "",
		[3668] = "",
		[3669] = "",
		[3672] = "Jump1",
		[3673] = "",
		[3675] = "",
	},
	[3672] = {
		[3671] = "",
		[3674] = "",
		[3676] = "",
		[3679] = "",
	},
	[3673] = {
		[3671] = "",
		[3674] = "Jump1",
		[3678] = "",
	},
	[3674] = {
		[3672] = "",
		[3673] = "",
		[3679] = "",
	},
	[3675] = {
		[3671] = "",
		[3676] = "Jump1",
		[3677] = "",
	},
	[3676] = {
		[3672] = "",
		[3675] = "",
		[3679] = "",
	},
	[3677] = {
		[3675] = "",
		[3679] = "",
	},
	[3678] = {
		[3673] = "",
		[3679] = "",
	},
	[3679] = {
		[3672] = "",
		[3674] = "",
		[3676] = "",
		[3677] = "",
		[3678] = "",
	},
	[3681] = {
		[1785] = "",
		[1790] = "",
		[2996] = "",
		[2997] = "",
	},
	[3682] = {
		[127] = "",
		[136] = "",
		[137] = "",
	},
	[3686] = {
		[1965] = "",
		[1969] = "",
		[2031] = "",
		[2039] = "",
		[3292] = "",
	},
	[3689] = {
		[2649] = "",
		[2664] = "",
		[2805] = "",
		[2807] = "",
	},
}
end a.bS=function()local ab=a.cache.bS if not ab then ab={c=aa()}a.cache.bS=ab end return ab.c end end do local function aa()
return {
	DecorationsDestroyed = {
		{
			BothWays = true,
			From = 555,
			To = 566,
		},
		{
			BothWays = true,
			From = 554,
			To = 555,
		},
		{
			BothWays = true,
			From = 543,
			To = 555,
		},
		{
			BothWays = true,
			From = 519,
			To = 506,
		},
		{
			BothWays = true,
			From = 507,
			To = 518,
		},
		{
			BothWays = true,
			From = 507,
			To = 519,
		},
		{
			From = 1301,
			To = 2441,
		},
		{
			From = 1301,
			To = 2432,
		},
		{
			From = 1301,
			To = 2423,
		},
		{
			From = 1290,
			To = 2432,
		},
		{
			From = 1290,
			To = 2423,
		},
		{
			From = 1290,
			To = 2414,
		},
	},
	Requires35Bees = {
		{
			From = 2048,
			To = 2105,
		},
		{
			From = 2054,
			To = 2050,
		},
		{
			From = 2053,
			To = 2050,
		},
		{
			From = 2049,
			To = 2106,
		},
		{
			From = 2049,
			To = 2050,
		},
		{
			From = 2049,
			To = 2105,
		},
		{
			From = 2059,
			To = 3468,
		},
	},
}
end a.bT=function()local ab=a.cache.bT if not ab then ab={c=aa()}a.cache.bT=ab end return ab.c end end do local function aa()
return {
	DecorationsDestroyed = {
		3263,
		3264,
		3265,
	},
}
end a.bU=function()local ab=a.cache.bU if not ab then ab={c=aa()}a.cache.bU=ab end return ab.c end end do local function aa()
return {
	[2725] = {
		[382] = "BluePortal",
	},
	[2726] = {
		[1916] = "RedPortal",
	},
	[2798] = {
		[70] = "Bamboo Field",
		[326] = "Blue Flower Field",
		[361] = "Blue HQ",
		[411] = "Badge Guild",
		[438] = "Pine Tree Forest",
		[570] = "Pumpkin Patch",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[777] = "Brown Bear",
		[973] = "Mountain Top Field",
		[1617] = "Honey Bee",
		[1737] = "Pineapple Patch",
		[1792] = "Treat Dispenser",
		[1876] = "Rose Field",
		[2426] = "Spider Field",
		[2489] = "Star Hall",
		[2524] = "Strawberry Field",
		[2584] = "Stump Field",
		[2743] = "20BeeGate",
		[3176] = "Polar Bear",
		[3367] = "Mythic Meteor Shower",
	},
	[2799] = {
		[70] = "Bamboo Field",
		[326] = "Blue Flower Field",
		[361] = "Blue HQ",
		[411] = "Badge Guild",
		[438] = "Pine Tree Forest",
		[570] = "Pumpkin Patch",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[777] = "Brown Bear",
		[973] = "Mountain Top Field",
		[1617] = "Honey Bee",
		[1737] = "Pineapple Patch",
		[1792] = "Treat Dispenser",
		[1876] = "Rose Field",
		[2426] = "Spider Field",
		[2489] = "Star Hall",
		[2524] = "Strawberry Field",
		[2584] = "Stump Field",
		[2743] = "20BeeGate",
		[3176] = "Polar Bear",
		[3367] = "Mythic Meteor Shower",
	},
	[2800] = {
		[70] = "Bamboo Field",
		[326] = "Blue Flower Field",
		[361] = "Blue HQ",
		[411] = "Badge Guild",
		[438] = "Pine Tree Forest",
		[570] = "Pumpkin Patch",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[777] = "Brown Bear",
		[973] = "Mountain Top Field",
		[1617] = "Honey Bee",
		[1737] = "Pineapple Patch",
		[1792] = "Treat Dispenser",
		[1876] = "Rose Field",
		[2426] = "Spider Field",
		[2489] = "Star Hall",
		[2524] = "Strawberry Field",
		[2584] = "Stump Field",
		[2743] = "20BeeGate",
		[3176] = "Polar Bear",
		[3367] = "Mythic Meteor Shower",
	},
	[2801] = {
		[70] = "Bamboo Field",
		[326] = "Blue Flower Field",
		[361] = "Blue HQ",
		[411] = "Badge Guild",
		[438] = "Pine Tree Forest",
		[570] = "Pumpkin Patch",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[777] = "Brown Bear",
		[973] = "Mountain Top Field",
		[1617] = "Honey Bee",
		[1737] = "Pineapple Patch",
		[1792] = "Treat Dispenser",
		[1876] = "Rose Field",
		[2426] = "Spider Field",
		[2489] = "Star Hall",
		[2524] = "Strawberry Field",
		[2584] = "Stump Field",
		[2743] = "20BeeGate",
		[3176] = "Polar Bear",
		[3367] = "Mythic Meteor Shower",
	},
	[2861] = {
		[1782] = "Slingshot",
	},
	[3075] = {
		[2252] = "YellowCannon",
	},
	[3288] = {
		[714] = "BlueCannon",
	},
}
end a.bV=function()local ab=a.cache.bV if not ab then ab={c=aa()}a.cache.bV=ab end return ab.c end end do local function aa()
return {
	[334] = {
		[166] = "Jump1",
	},
	[344] = {
		[174] = "Jump1",
	},
	[1213] = {
		[152] = "Jump1",
	},
	[1224] = {
		[152] = "Jump1",
		[157] = "Jump1",
	},
	[1235] = {
		[152] = "Jump1",
		[157] = "Jump1",
		[162] = "Jump1",
	},
	[1246] = {
		[157] = "Jump1",
		[162] = "Jump1",
		[2903] = "Jump1",
	},
	[1257] = {
		[162] = "Jump1",
		[2902] = "Jump1",
		[2903] = "Jump1",
	},
	[1268] = {
		[2902] = "Jump1",
		[2903] = "Jump1",
	},
	[1279] = {
		[2902] = "Jump1",
	},
	[1290] = {
		[2414] = "Jump1",
		[2423] = "Jump1",
		[2432] = "Jump1",
	},
	[1301] = {
		[2423] = "Jump1",
		[2432] = "Jump1",
		[2441] = "Jump1",
	},
	[2200] = {
		[2367] = "Jump1",
		[2368] = "Jump1",
	},
	[2201] = {
		[2368] = "Jump1",
		[2369] = "Jump1",
	},
	[2381] = {
		[642] = "Jump1",
		[643] = "Jump1",
	},
	[2383] = {
		[644] = "Jump1",
		[645] = "Jump1",
	},
	[2628] = {
		[3242] = "Jump1",
	},
	[2629] = {
		[3244] = "Jump1",
	},
	[2630] = {
		[3244] = "Jump1",
		[3246] = "Jump1",
	},
	[2631] = {
		[3246] = "Jump1",
		[3248] = "Jump1",
	},
	[2632] = {
		[3248] = "Jump1",
		[3250] = "Jump1",
	},
	[2633] = {
		[3243] = "Jump1",
		[3250] = "Jump1",
	},
	[2737] = {
		[2792] = "Jump1",
	},
	[2792] = {
		[2743] = "Jump",
	},
}
end a.bW=function()local ab=a.cache.bW if not ab then ab={c=aa()}a.cache.bW=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.h().State

const ae = a.bF()
const af = a.bG()
const ag = a.bO()
const ah = a.bK().GetRoute

const ai = a.bR()
const aj = ai.Find
const ak = ai.HasObstacle

const al = a.bA()
const am = a.F()
const an = am.HorizontalDistanceSquared
const ao = am.Stopped
const ap = am.InAir
const aq = am.Jump
const ar = am.WalkRoute

const as = a.a()
const at = as.WaitWhile
const au = as.LocalPlayer

const av= a.bQ()
const aw = (a.bS() )
const ax = (a.bT() )
const ay = (a.bU() )
const az = (a.bV() )
const aA = (a.bW() )

local aB = false
local aC = false

const function aD(aE, b)
	for c, d in aE do
		const e = aw[c]

for f, g in d do
			e[f] = if b then g else nil
		end
	end
end

const function aE(
	b,
	c,
	d,
	e,
	f,
	g
)
if not g then
		const h = d == true
		if aB ~= h then
			aB = h
			aD(az, h)
		end

const i = e == true
		if aC ~= i then
			aC = i
			aD(aA, i)
		end
	end

const h = f or av
	const i = g or aw
	const j = if not g then af(ax, ay) else nil

const k, l = aj(b, c, h, j and j.Nodes)
	if not k or not l then return nil end

const m = if d and not g then az else nil
	const n = if not g
		then function(n)
return ak(b, n)
		end
		else nil

return ae(h, i, k, l, b, c, m, j, n)
end

const function b(c, d, e)
const f = ac.Character
	const g = ac.Humanoid
	const h = ac.Root

am.WaitUntilLanded(f, g)
	if ao(g) then return false end

const i = e or aE(h.Position, c, ad.cannon, ad.jump_shortcuts)
	if not i then
		const j = ac.Notify
j("No path found", d or "<no name>", { Type = "error" })

if an(h.Position, au.SpawnPos.Value.Position) > 81 then
			g.Health = 0
			au.CharacterAdded:Wait()
		end

task.wait(1)
		return false
	end

const j = nil

const k = if ad.glider then ah(h.Position, i) else i
	const l = if j then j.Draw(h.Position, k) else nil
	local m = true

local n = 1
	while n <= #k do
		const o = k[n]
		if ao(g) then
			m = false
			break
		end

const p = o.Label
		const q = p == "Jump" or p == "Jump1"

if p ~= "" and not q then
			if ag(p, o.Position) == false then
				m = false
				break
			end
		elseif ad.route_tween and not q then
			const r = n
			while n < #k and k[n + 1].Label == "" do n += 1 end
			if not al.Run(f, g, h, k, r, n) then
				m = false
				break
			end
		else
			const r = o.Position
			const s = h.Position.Y

if q then
				if p == "Jump1" and g.WalkSpeed > 55 then
					task.wait(0.1)
				end

local t

at(function()
					t = an(h.Position, r)
					return t > 16 and not ao(g) and ap(f, g)
				end, 4)

if ao(g) then
					m = false
					break
				end

if t > 16 or math.abs(s - r.Y) > 2 then
					aq()
				end
			end

const t = k[n + 1]
			if not ar(g, h, r, t and t.Position, s) then
				m = false
				break
			end
		end
		n += 1
	end

g:Move(Vector3.zero, false)

if j then
		j.Clear(l)
	end
	return m
end

return {
	GetPath = aE,
	Pathfind = b,
}
end a.bX=function()local ab=a.cache.bX if not ab then ab={c=aa()}a.cache.bX=ab end return ab.c end end do local function aa()a.b()

const ac = a.v().Items

const ad = a.f()
const ae = ad.Context

const af = a.a()
const ag = af.RunService
const ah = af.LocalPlayer
const ai = af.WaitWhile

const aj = a.d()
const ak = a.bD()

const al = a.bX().Pathfind
const am = a.F()
const an = am.Stopped

const ao = a.y()
const ap = ao.DoDialog
const aq = ao.Dialog

const ar = 500
const as = Vector3.new(-2, 0, 8)

const at = RaycastParams.new()
at.FilterDescendantsInstances = { workspace.Cave }
at.FilterType = Enum.RaycastFilterType.Include

local au
local av

const function aw(ax, ay, az, aA)
if ay == "Glue Dispenser" or ay == "Gummy Mask" or ay == "Gummyballer" then
		return av(ax)
	end

if not aA and (ad.Root.Position - ax).Magnitude > 9 and not au() then
		return false
	end

const aB = ad.Root
	if (aB.Position - ax).Magnitude > 9 then
		if not al(ax, ay, az) then
			return false
		end

ai(function()
			return aB.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

if (aB.Position - ax).Magnitude > 9 then
			return false
		end
	end
	return true
end

av = function(ax)
const ay = ad.Character
	const az = ad.Humanoid
	const aA = ad.Root

if (aA.Position - ax).Magnitude > ar then
		const aB = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
const aC = if aB then aB:FindFirstChild"Platform"else nil

if
			not aC
			or not aC:IsA"BasePart"
or not aw(aC.Position + as, "Gummy Bee Claimer", nil, true)
		then
			return false
		end

const aD = workspace:GetServerTimeNow()
		const aE = aj.Cache().PlayerActiveTimes.Gumdrops
		local b = if type(aE) == "number" then math.clamp(2 - (aD - aE), 0, 2) else 0

while b > 0 and not an(az) do
			b -= ag.Heartbeat:Wait()
		end

if not am.WaitUntilLanded(ay, az) then
			return false
		end

am.Jump()
		const c = os.clock() + 4

while not ac.GummyBee and os.clock() < c and ag.Heartbeat:Wait() do
			if an(az) then
				return false
			end
		end

aj.Event.PlayerActivesCommand{
			Name = "Gumdrops",
		}

if
			not ai(function()
				return not an(az) and (aA.Position - ax).Magnitude > ar
			end, 4) or an(az)
		then
			return false
		end

if not am.WaitUntilLanded(ay, az) then
			return false
		end
	end

return am.WalkTo(az, aA, ax, 8, true)
end

au = function()
if (ad.Root.Position - ak.GummyBearShop).Magnitude >= ar then
		return true
	end

if table.find(aj.Cache().Accessories, "Gummy Mask") then
		const ax = workspace.NPCs["Gummy Bear"]
		if not aw(ax.Platform.Position, "Gummy Bear", nil, true) then
			return false
		end

aj.Button("NPCs", nil, ah, ax)
		const ay = ai(function() return not aq.Visible end, 4)

if not ay then
			return false
		end

const az = ad.Root
		const aA = ap()

if not aA then
			return false
		end

if
			not ai(function()
				return (az.Position - ax.Platform.Position).Magnitude < ar
			end, 4)
		then
			return false
		end
	else
		ad.Humanoid.Health = 0
		ah.CharacterAdded:Wait()
		task.wait(1)
	end

return not ae.Cancelled
end

const ax = {
	"Cloud Boost",
	"Cloud Boost+",
}

const function ay(
	az,
	aA,
	aB,
	aC,
	aD,
	aE,
	b,
	c
)
const d = ad.Root
	const e = ad.Humanoid

const f = aA * aA
	const g = os.clock()

local h, i = d.Position
local j = 0

while true do
		if ae.Cancelled or ae.Cancelled2 or aB and aC and not aB[aC] then
			return false
		end

const k = d.Position
		const l = if b then az.Position else az

const m = l.X - k.X
		const n = l.Z - k.Z
		const o = m * m + n * n

if o < f then
			if c then
				const p = workspace:GetServerTimeNow()
				for q, r in ax do
					const s = aj.GetBuffInfo(r)
					if s and p - s < 1 then
						c = nil
						break
					end
				end

if not (i and o > 9) then
					i = nil
					ag.Heartbeat:Wait()
					continue
				end
			else
				if aE and aC then
					ac.PreciseCollected[aC] = true
				elseif aD and aB and aC then
					aB[aC] = nil
				end

return true
			end
		end

i = true
		e:Move(Vector3.new(m, 0, n).Unit, false)
		const p = ag.PreRender:Wait()

if os.clock() - g > 0.2 and (d.Position - h).Magnitude < 0.1 then
			j += p
			if j > 0.1 then
				return false
			end
		else
			h = d.Position
			j = 0
		end
	end
end

return {
	Move = aw,
	GummyLeave = au,
	FarmParticle = ay,
}
end a.bY=function()local ab=a.cache.bY if not ab then ab={c=aa()}a.cache.bY=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()

const ad = ac.RunService
const ae = ac.LocalPlayer

const af = ac.WaitWhile
const ag = a.d()
.Button
const ah = a.bY().Move

const function ai(aj)
const ak = (workspace.Honeycombs:FindFirstChild(`Hive{aj}`) )

if ak and not ak.Owner.Value then
		for al = 1, 4 do
			if ae:FindFirstChild"Honeycomb"then
				return true
			end
			if ak.Owner.Value then
				break
			end

if ab.Humanoid.Health == 0 then
				ae.CharacterAdded:Wait()
				task.wait(1)
			end

table.clear(ab.Context)
			const am = ak.Platform.Value

if am and ah(ak.patharrow.Base.Position, `Hive{aj}`) then
				const an, ao = ag("Hives", true, ae, am)

if an == "Claim Hive" and ao ~= "Red" then
					ag("Hives", nil, ae, am)

af(function()
						return not ae:FindFirstChild"Honeycomb"
end, 4)

if ae:FindFirstChild"Honeycomb"then
						return true
					end
				end
			end
		end
	end
	return false
end

return function()
	if _G.disable_hive then
		return
	end

const aj = _G.hive
	local ak, al, am = 6, 1, -1

if aj then
		ak, al, am = 1, 6, 1
	end

while not ae:FindFirstChild"Honeycomb"and ad.Heartbeat:Wait() do
		if aj and ai(aj) then
			break
		end

for an = ak, al, am do
			if ae:FindFirstChild"Honeycomb"or ai(an) then
				break
			end
		end

if ae:FindFirstChild"Honeycomb"then
			break
		end
	end

af(function()
		return ae.SpawnPos.Value.Position.Y < 0
	end, 4)
end
end a.bZ=function()local ab=a.cache.bZ if not ab then ab={c=aa()}a.cache.bZ=ab end return ab.c end end do local function aa()a.b()

const ac = a.h().State
const ad = a.v().Items

const ae = a.f()
const af = ae.Context

const ag = a.g()
const ah = ag.EnabledTasks

const ai = a.a()
.LocalPlayer
const aj = a.e()
const ak = a.i()
.Find

const al = ad.Mob
const am= {}

const an= {
	["Coconut Crab (Lvl 12)"] = "CocoCrab",
	["King Beetle (Lvl 7)"] = "KingBeetle",
	["Stump Snail (Lvl 6)"] = "StumpSnail",
	["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
const ao= {
	Stick = ad.StickBug,
	Snowbear = ad.Snowbear,
	["Windy Bee"] = ad.WindyMob,
	["Commando Chick"] = ad.Commando,
}

const function ap(aq)	for ar, as in ao do
		if string.find(aq, ar, 1, true) then
			return as
		end
	end

return nil
end

const function aq(ar, as)
	ad[ar] = as

if ar == "StumpSnail" then
		ah.avoidsnail = if as then true else nil
	end
end

const function ar(as)
	if not as:IsA"Model"then
		return
	end

const at = as.Name
	if at == "Mondo Chick (Lvl 8)" then
		ad.Mondo = as
		ah.avoidmondo = true

if ae.Task1 and ah.mondo then
			af.Cancelled = true
		elseif ae.Task2 then
			af.Cancelled2 = true
		end

return
	end

const au = an[at]
	if au then
		const av = as:WaitForChild("Target", 2)
		if not av or not av:IsA"ObjectValue"or not as.Parent or not ae.Active then
			return
		end

if av.Value == ai then
			am[as] = au
			aq(au, as)
		end

return
	end

const av = ap(at)
	if av then
		av[as] = true
		return
	end

const aw = string.find(at, "Vicious", 1, true) ~= nil
	const ax = not aw and string.find(at, "Aphid", 1, true) ~= nil

if aw or ax then
		if ax and not ac.aphid then
			return
		end

const ay = as:WaitForChild("HumanoidRootPart", 2)
		if not ay or not ay:IsA"BasePart"or not as.Parent or not ae.Active then
			return
		end

const az = ak(ay.Position)
		if not az then
			return
		end

if aw then
			ad.Vicious = {
				Instance = as,
				Gifted = string.find(at, "Gifted Vicious", 1, true) ~= nil,
				Lvl = tonumber(string.match(at, "%d+")) or 1,
				Field = az,
				Root = ay,
			}

ah.vicious = ac.vicious
			ah.avoidvicious = true
		else
			ad.Aphid[as] = { Field = az, Root = ay }
			ah.avoidaphid = true
		end
	else
		al[as] = true
		const ay = ae.Task1

if ay and ay.Name == "antchallenge" then
			af.Cancelled = true
		end

if
			ac.avoid_mobs
			and (
				string.find(at, "Ladybug", 1, true)
				or string.find(at, "Rhino", 1, true)
				or at == "Spider (Lvl 4)"
				or string.find(at, "Mantis", 1, true)
				or string.find(at, "Scorpion", 1, true)
				or at == "Werewolf (Lvl 7)"
			)
		then
			const az = as:WaitForChild("Target", 2)
			if az and az:IsA"ObjectValue"and as.Parent and ae.Active then
				const aA = az.Value

if aA and aA.Name == ai.Name then
					ag.Cancel("avoidmobs", true, ae.Task2, "Cancelled2", true)
				end
			end
		end
	end
end

const function as(at)
	const au = am[at]
	const av = ad.Vicious

if au then
		am[at] = nil
		aq(au, nil)
	elseif ad.Mondo == at then
		ad.Mondo = nil
		ah.avoidmondo = nil
	elseif av and av.Instance == at then
		ad.Vicious = nil
		ah.avoidvicious = nil
		ah.vicious = nil
	elseif ad.Aphid[at] then
		ad.Aphid[at] = nil
		if not next(ad.Aphid) then
			ah.avoidaphid = nil
		end
	elseif al[at] then
		al[at] = nil
	elseif at:IsA"Model"then
		const aw = ap(at.Name)

if aw then
			aw[at] = nil
		end
	end
end

const at = workspace.Monsters
aj.Add("monsters1", at.ChildAdded:Connect(ar))
aj.Add("monsters2", at.ChildRemoved:Connect(as))

for au, av in at:GetChildren() do
	task.spawn(ar, av)
end

return true
end a.b_=function()local ab=a.cache.b_ if not ab then ab={c=aa()}a.cache.b_=ab end return ab.c end end do local function aa()
const ab = a.h().State
const ac = a.v().Items
const ad = a.e()

const ae = a.f()
const af = ae.Context

const ag = a.g()
const ah = ag.EnabledTasks
const ai = ag.Cancel
const aj = ag.CancelTask2

const ak = ac.Avoid
const al = ac.Guiding
const am = ac.Fuzzbomb

const an = os.clock
const ao = task.delay
local ap = an() - 10

const function aq(ar)
	if not ar:IsA"BasePart"and not ar:IsA"Folder"then
		return
	end

const as = ar.Name
	if as == "WarningDisk" then
		if ar.Size.X == 10 then
			ak[ar.Position] = 8

if ae.Status == "farm" then
				const at = an()
				if at - ap > 1 then
					ap = at
					af.Cancelled2 = true
				end
			end
		end
	elseif as == "Guiding Star" then
		al[ar] = {}
		ai("guiding", ab.guiding, ae.Task1, "Cancelled", true)
	elseif as == "DustBunnyInstance" and ab.fuzzbombs and ar:IsA"BasePart"then
		const at = ar:WaitForChild("Plane", 2)

if at and at:IsA"BasePart"and ar.Parent and ae.Active then
			am[ar] = {
				Plane = at,
			}

ah.fuzzbombs = true
			aj"fuzzbombs"
end
	end
end

const function ar(as)
	if not as:IsA"BasePart"and not as:IsA"Folder"then
		return
	end

const at = as.Name
	if at == "WarningDisk" then
		if as.Size.X == 10 then
			const au = as.Position
			ao(2, function()
				ak[au] = nil
			end)
		end
	elseif at == "Guiding Star" then
		al[as] = nil
	elseif at == "DustBunnyInstance" then
		am[as] = nil
	end
end

const as = workspace.Particles
ad.Add("particles1", as.ChildAdded:Connect(aq))
ad.Add("particles2", as.ChildRemoved:Connect(ar))
return true
end a.b0=function()local ab=a.cache.b0 if not ab then ab={c=aa()}a.cache.b0=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.d()
.Events

const ad = a.v()const ae = ad.List
const af = ad.Items

const ag = getconnections(ac.ReceiveAlert.OnClientEvent)[1].Function
local ah

const function ai(aj, ...)
if aj == "The Gummy Bee wants Gumdrops" then
		af.GummyBee = os.clock()

task.spawn(function()
			const ak = ab.Root
			const al = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
const am = if al then al:FindFirstChild"Platform"else nil

if am and am:IsA"BasePart"then
				while (ak.Position - am.Position).Magnitude < 50 do
					task.wait(1)
				end
			end

af.GummyBee = nil
		end)
	end

return ah(aj, ...)
end

if ag then
	ah = hookfunction(ag, newcclosure(ai))
	ae[ag] = true
end
return true
end a.b1=function()local ab=a.cache.b1 if not ab then ab={c=aa()}a.cache.b1=ab end return ab.c end end do local function aa()a.b()

const ac = a.h().State

const ad = a.v()
const ae = ad.List
const af = ad.Items.KillTime

const ag = a.d()
.Events
const ah = getconnections(ag.ServerMonsterEvent.OnClientEvent)[1].Function
local ai
const function aj(ak, ...)
const al = ak.Action

if al == "Kill" then

const am = ak.Spawner
		const an = ak.KillTime

if am and an then
			af[am] = an
		end
	elseif al == "Damage" and ac.hide_main then
		return
	end

return ai(ak, ...)
end

if ah then
	ai = hookfunction(ah, newcclosure(aj))
	ae[ah] = true
end

return true
end a.b2=function()local ab=a.cache.b2 if not ab then ab={c=aa()}a.cache.b2=ab end return ab.c end end do local function aa()
const ab = a.f()
.Context
const ac = a.v().List

const ad = a.d()
.CameraTools.DisablePlayerMovement
local ae
const function af()
	ab.Cancelled = true
	return ae()
end

if ad then
	ae = hookfunction(ad, newcclosure(af))
	ac[ad] = true
end
return true
end a.b3=function()local ab=a.cache.b3 if not ab then ab={c=aa()}a.cache.b3=ab end return ab.c end end do local function aa()a.b()
const ac = a.g()
const ad = a.h().State
const ae = a.a()
.LocalPlayer

const af = a.f()
const ag = af.Context

const ah = a.i()
const ai = ah.FieldNames
const aj = ah.Find

const ak = a.v()const al = ak.List
const am = ak.Items

const an = ac.EnabledTasks
const ao = ac.CancelTask1
const ap = ac.CancelTask2

const aq = am.Shower
const ar = am.Lob
const as = am.Bubble
const at = am.CogSaw
const au = am.Flame

const av = am.CrabCoconut
const aw = am.ComboCoconut
const ax = am.Coconut

const ay = am.Precise
const az = am.PreciseGroup

const aA = am.Field
const aB = workspace.ServerTime
const aC = os.clock

const aD = a.d()
.Events
const aE = getconnections(aD.LocalFX.OnClientEvent)[1].Function
local b
const c = {
	AquaWave = true,
	BeamShot = true,
	BubbleBloatCollect = true,
	CCRocket = true,
	CCRocketCrosshairs = true,
	CCRocketCrosshairsOld = true,
	DiamondDrain = true,
	EggShield = true,
	FallingCoal = true,
	FallingSnowflake = true,
	FieldRectPulses = true,
	GoldenRake = true,
	Gummyball = true,
	GummyStar = true,
	HoneyHammer = true,
	InspireStar = true,
	JellyBeanToss = true,
	KickableCoconut = true,
	KickedComboCoconut = true,
	MechsquitoShot = true,
	OrbExplode = true,
	PartyPopper = true,
	PetalShuriken = true,
	PopStar = true,
	PorcelainDipperAbility = true,
	["Precise Shot"] = true,
	RectPulse = true,
	RingPulse = true,
	ScorchingStar = true,
	SnowballThrow = true,
	SnowflakeBreeze = true,
	SpitBubble = true,
	SpotlightBeam = true,
	StarShowerGuide = true,
	StickerTokenBeam = true,
	SweepArch = true,
	WaterRipple = true,
}

const function d(e)
return ad.hide_particles and not ad.hide_particles_bl[e]
end

const function e(f, g)
if f == "FallingStar" or f == "BeesmasLightsFallingStar" then
		const h = g

if h.Target == ae and ad.showers then
			const i = aC()
			aq[h.Pos] = {
				Start = i,
				End = i + 2,
			}

an.showers = true
			ap"showers"
end

if d"Showers"then
			return
		end
	elseif f == "PluckedPetal" then
		const h = g

if (ad.petals or ad.quest_petals) and ai[h.ZoneName] then
			local i = aA[h.ZoneName]
i.Petal[h.GoalPos] = {
				End = aC() + h.Duration,
				Color = h.Color,
			}

an.petals = true
			ap"petals"
end

if d"Petals"then
			return
		end
	elseif f == "Lob" then
		const h = g

if
			ad.lobs
			and not h.Caught
			and not h.Bounce
			and h.ID
			and h.Start
			and h.Goal
			and h.Icon
		then
			const i = workspace:GetServerTimeNow()
			const j = h.StartTime or i

ar[h.ID] = {
				End = aC() + (j + (h.FlightTime or 2) - i),
				Icon = h.Icon,
				Pos = h.Goal,
			}

an.lobs = true
			ap"lobs"
end

if d"Lobs"then
			return
		end
	elseif f == "Bubble" then
		const h = g
const i = h.Action or "Spawn"

if i == "Pop" then
			as[h.ID] = nil
		elseif i == "TurnGold" then
			const j = as[h.ID]
			if j then
				j.Gold = true
			end
		elseif
			i == "Spawn"
			and (ad.bubbles or ad.pop_star or ad.face_bubbles or ad.face_gbubbles)
		then
			as[h.ID] = {
				Position = h.Pos,
				Gold = h.Gold,
				End = aC() + (h.Dur or 4),
			}

an.bubbles = true
			ap"bubbles"
end

if d"Bubbles"then
			return
		end
	elseif f == "CogSawProjectile" then
		const h = g

const i = {
			Start = h.Pos1,
			EndPos = h.Pos2,
			End = aC() + (h.EndTime - aB.Value),
		}

at[i] = true
		const j = af.Task1

if af.Status == "farm" and j and j.Name == "rbc" then
			ag.Cancelled2 = true
		end
	elseif f == "FallingCoconut" then
		const h = g
const i = h.Radius

if h.Target == ae or h.Combo then
			if i == 20 then
				av[h.Pos] = {
					Start = aC(),
					End = aC() + h.FallDuration,
				}

if af.Status == "farm" then
					ag.Cancelled2 = true
				end
			elseif i == 13 and h.Friendly then
				if h.Points and ad.combo then
					aw[h.Pos] = {
						End = aC() + h.Dur,
						Points = h.Points,
					}

an.combo = true
					if ad.combo_field then
						an.combococonutfield = true
						ao"combococonutfield"
else
						ap"combo"
end
				elseif ad.coconuts or ad.convert_coconut_stand then
					ax[h.Pos] = {
						Start = aC(),
						End = aC() + h.Dur,
					}

an.coconuts = true
					ap"coconuts"
end
			end
		end

if i ~= 20 and d(h.Combo and "Combo Coconuts" or "Coconuts") then
			return
		end
	elseif f == "PrecisionPopUp" then
		const h = g

if h.Player ~= ae or d"Precise Targets"then
			return
		end
	elseif f == "LocalTargetPracticeBeam" then
		const h = g
const i = h.Action

if i == "Make" then
			if
				h.Player == ae
				and (
					ad.precise
					or ad.precise_mark
					or ad.convert_precise_stand
					or ad.xflame
				)
			then
				local j = h.Pos
				local k = aj(j)

if k then
					local l = h.ID
					az[l] = h.FEID

ay[l] = {
						Field = k,
						Position = j,
						End = aC() + 2.5,
						Mark = h.Mark,
					}

an.precise = true
					an.preciseavoid = true
					an.precisemaintain = true
					ap"preciseavoid"
end
			end

if h.Player ~= ae or d"Precise Targets"then
				return
			end
		elseif i == "Touch" then
			const j = ay[h.ID]
			if j then
				j.Touched = true
			end

if d"Precise Targets"then
				return
			end
		elseif i == "TurnPurple" and d"Precise Targets"then
			return
		end
	elseif f == "LocalFlames" then
		const h = g

if h.PID == ae.UserId and (ad.flames or ad.scorching or ad.face_fires) then
			const i = h.P
			const j = au[i]
			const k = aC() + math.min(h.T, 12)

if not j then
				au[i] = {
					Active = true,
					Position = i,

Dark = h.D,
					End = k,
				}

an.flames = true
				if ad.scorching then
					ap"xflame"
end
				ap"flames"
else
				j.Active = true
				j.Dark = h.D
				j.End = k
			end
		end

if d"Flames"then
			return
		end
	elseif f == "PuffshroomSporeThrow" and ad.puffs_enabled then

elseif f == "MythicMeteor" then

elseif f == "Triangulate" then

elseif f == "StarSaw" then
		if d"Star Saw"then
			return
		end
	elseif c[f] and ad.hide_particles then
		return
	end

return b(f, g)
end

if aE then
	b = hookfunction(aE, newcclosure(e))
	al[aE] = true
end
return true
end a.b4=function()local ab=a.cache.b4 if not ab then ab={c=aa()}a.cache.b4=ab end return ab.c end end do local function aa()a.b()

const ac = a.h().State

const ad = a.i()
.Find

const ae = a.v()const af = ae.List
const ag = ae.Items

const ah = ag.Field
const ai = ag.TokensIdMap

const aj = os.clock
const ak = string.match

const al

= {}

const am= {
	["rbxassetid://1629649299"] = "Focus",
	["rbxassetid://1472256444"] = "Baby Love",
	["rbxassetid://4097473201"] = "Dark Heat",
	["http://www.roblox.com/asset/?id=253828517"] = "Melody",
	["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
	["rbxassetid://8173559749"] = "Precision",
	["rbxassetid://1442859163"] = "Red Boost",
	["rbxassetid://1442863423"] = "Blue Boost",
}

const an = a.d()
.Events
const ao = getconnections(an.CollectibleEvent.OnClientEvent)[1].Function
local ap
const function aq(ar, as)
if ar == "Spawn" then
		const at = as
const au, av, aw, ax = at.Dur, at.Pos, at.ID, at.Icon
		const ay = at.Rainbow

if not au or not av or not aw or not ax then
			return ap(ar, at)
		end

const az = ad(av) or "None"
		const aA = ah[az]

if aA then
			local aB
local aC

if ax == "rbxassetid://1472135114" or ax == "rbxassetid://2028574353" then
				const aD = aA.TreatToken
				aD[aw] = av
				aB = aD
			elseif ax == "rbxassetid://1629547638" then
				const aD = aA.TokenLink
				aD[aw] = av
				aB = aD
			else
				const aD = am[ax]
				if aD then
					const aE = aA.BuffToken
					aE[aw] = { Pos = av, Name = aD }
					aB = aE
				else
					local aE = al[ax]
					if aE == nil then
						const b = ak(ax, "%d+")
						aE = if b then tonumber(b) else nil
						al[ax] = aE
					end

if ay then
						const b = aA.PriorityToken
						const c = aA.PriorityTokenLoot
						b[aw] = av
						c[aw] = av
						aB = b
						aC = c

else
						const b = aA.Token
						b[aw] = av
						aB = b
					end
				end
			end

ai[aw] = {
				End = aj() + au,
				Bucket1 = aB,
				Bucket2 = aC,
			}
		end

if not ac.hide_tokens or ac.hide_honey_tokens and ax ~= "rbxassetid://1472135114" then
			return ap(ar, at)
		end
	elseif ar == "Collect" then
		const at = as
const au = at.ID
		const av = ai[au]

if av then
			ai[au] = nil
			av.Bucket1[au] = nil

const aw = av.Bucket2
			if aw then
				aw[au] = nil
			end
		end
	end

if ar ~= "Spawn" then
		return ap(ar, as)
	end
end

if ao then
	ap = hookfunction(ao, newcclosure(aq))
	af[ao] = true
end
return true
end a.b5=function()local ab=a.cache.b5 if not ab then ab={c=aa()}a.cache.b5=ab end return ab.c end end do local function aa()
const ab = a.v().Items
const ac = a.e()
const ad = a.E()

const ae = a.a()
const af = ae.LocalPlayer

const ag = {
	ab.Shower,
	ab.Bubble,
	ab.CrabCoconut,
	ab.ComboCoconut,
	ab.Coconut,
	ab.Lob,

}

ac.Add("antiafk", af.Idled:Connect(function()
	ae.VirtualUser:ClickButton2(Vector2.new())
end))

ad.Add("items", function()
	const ah = os.clock
	const ai = task.wait
	const aj = math.min
	const ak = math.clamp

const al = ab.DupedIdMap
	const am = ab.TokensIdMap
	const an = ab.Field

const ao = ab.Precise
	const ap = ab.PreciseGroup
	const aq = ab.PreciseCollected

const ar = ab.Flame
	const as = ab.CogSaw

while true do
		const at = ah()
		local au = 1

for av, aw in ar do
			const ax = aw.End - at

if ax <= 0 then
				ar[av] = nil
			elseif ax <= 1 then
				aw.Active = false
				au = aj(au, ax)
			else
				au = aj(au, ax - 1)
			end
		end

for av, aw in am do
			const ax = aw.End - at

if ax <= 0 then
				am[av] = nil
				aw.Bucket1[av] = nil

const ay = aw.Bucket2
				if ay then
					ay[av] = nil
				end
			else
				au = aj(au, ax)
			end
		end

for av, aw in ao do
			const ax = aw.End - at

if ax <= 0 then
				ao[av] = nil
				ap[av] = nil
				aq[av] = nil
			else
				au = aj(au, ax)
			end
		end

for av, aw in al do
			const ax = aw.End - at

if ax <= 0 then
				al[av] = nil
				aw.Bucket[av] = nil
			else
				au = aj(au, ax)
			end
		end

for av, aw in ag do
			for ax, ay in aw do
				const az = ay.End - at

if az <= 0 then
					aw[ax] = nil
				else
					au = aj(au, az)
				end
			end
		end

for av in as do
			const aw = av.End - at

if aw <= 0 then
				as[av] = nil
			else
				au = aj(au, aw)
			end
		end

for av, aw in an do
			const ax = aw.Petal
			for ay, az in ax do
				const aA = az.End - at

if aA <= 0 then
					ax[ay] = nil
				else
					au = aj(au, aA)
				end
			end
		end

ai(ak(au, 0.05, 1))
	end
end)
a.b_()
a.b0()
a.b1()
a.b2()
a.b3()
a.b4()
a.b5()

const ah = a.K()
ah()

const ai = a.R()
ai()

const aj = a.M()
aj()

const ak = a.Q()
ak()

const al = a._()
al.Connect()
return true
end a.b6=function()local ab=a.cache.b6 if not ab then ab={c=aa()}a.cache.b6=ab end return ab.c end end do local function aa()
const ab = a.a()
.LocalPlayer
const ac = a.E()

const ad = a.h()const ae = ad.GetUpdateEvent
const af = ad.OnChange

const ag = a.bk()
const ah = a.bt()
const ai = a.bo()
const aj = ai.FormatNum
const ak = ai.FormatTime

const al = ae"uptime"
const am = ae"server_uptime"
const an = ae"session_honey"
const ao = ae"honey_per_hour"
const ap = ae"honey_last_hour"

if not al or not am or not an or not ao or not ap then
	return false
end

const aq = ab.CoreStats.Honey
const ar = workspace.ServerTime

const as = 3600
const at= {}
const au= {}

local av = 1
local aw = 0

local ax = 0
local ay = aq.Value

local az = ay
local aA = os.clock()

ac.Add("home", function()
	while true do
		const aB = os.clock()
		const aC = aB - aA

const aD = aq.Value
		const aE = aD - az

const b = aD - ay
		ay = aD

if b > 0 then
			aw += 1
			at[aw] = aB
			au[aw] = b
			ax += b
		end

const c = aB - as
		while av <= aw and at[av] <= c do
			ax -= au[av]
			at[av] = nil
			au[av] = nil
			av += 1
		end

if av > aw then
			av = 1
			aw = 0
			ax = 0
		end

al(ak(aC))
		am(ak(ar.Value))
		an(aj(aE))
		const d = aj(aE / math.max(aC, 1) * 3600)
		ao(d)
		const e = ab.CoreStats
		const f = if e.Capacity.Value > 0 then math.clamp(e.Pollen.Value / e.Capacity.Value, 0, 1) else -1
ag.Update(aC, b, d, aj(aE), f)
		ap(aj(math.max(0, ax)))
		ah.Refresh()
		task.wait(1)
	end
end)

af("reset_stats", function()
	aA = os.clock()
	ag.Reset()
	const aB = aq.Value
	az = aB
	ay = aB
	ax = 0

table.clear(at)
	table.clear(au)

av = 1
	aw = 0
end)

return true
end a.b7=function()local ab=a.cache.b7 if not ab then ab={c=aa()}a.cache.b7=ab end return ab.c end end do local function aa()a.b()

const ac = a.E()
const ad = a.g()

const ae = a.h()
const af = ae.State

const ag = a.f()
const ah = ag.Context

const ai = a.d()
const aj = ai.SecureCall

const ak = ai.LocalCollect
const al = ai.ClickManager

const function am(an)
	ah.Cancelled = true

if type(an) == "boolean" then
		ad.Cancel("sprinklers", an, ag.Task2, "Cancelled2", true)
	end

if an and not ac.Get"autodig"then
		ac.Add("autodig", function()
			while true do
				if ag.StopDig then
					task.wait(0.1)
					continue
				end

aj(ak.Run, al)
				const ao = aj(ak.GetCollectorCooldown, al)
				task.wait(ao)
			end
		end)
	elseif not an then
		ac.Cancel"autodig"
end
end

ae.OnChange("autofarm", am)
am(af.autofarm)

return true
end a.b8=function()local ab=a.cache.b8 if not ab then ab={c=aa()}a.cache.b8=ab end return ab.c end end do local function aa()a.b()

const ac = a.a()
.LocalPlayer
const ad = a.d()
.Events

const ae = a.h()const af = ae.State

const function ag(ah)
	if not ah then
		return
	end

const ai = ac.Honeycomb.Value
	const aj = workspace:FindFirstChild"Collectibles"	const ak = workspace.Particles
	const al = workspace.Planters
	const am = workspace.Sprouts
	const an = workspace.Toys

for ao, ap in workspace:GetDescendants() do
		if
			ap:IsA"BasePart"
or ap:IsA"Part"
or ap:IsA"WedgePart"
or ap:IsA"TrussPart"
or ap:IsA"UnionOperation"
or ap:IsA"SpawnLocation"
then
			if ap.CollisionGroup == "BoostBallBarrier" then
				ap:Destroy()
			else
				ap.Material = Enum.Material.Plastic
				ap.Reflectance = 0
			end
		elseif
			(ap:IsA"Decal"or ap:IsA"Texture")
			and ap.Texture ~= "rbxassetid://3581259086"
			and not ap:IsDescendantOf(an)
			and (not ai or not ap:IsDescendantOf(ai))
			and (not aj or not ap:IsDescendantOf(aj))
			and not ap:IsDescendantOf(ak)
		then
			ap:Destroy()
		elseif
			ap.ClassName == "ParticleEmitter"
			and ap.Name ~= "PuffshroomSpores"
			and not ap:IsDescendantOf(ak)
			and not ap:IsDescendantOf(al)
			and not ap:IsDescendantOf(am)
		then
			ap:Destroy()
		end
	end
end

const function ah(ai)
	if not ai then
		return
	end

for aj, ak in getconnections(ad.LocalAmuletEvent.OnClientEvent) do
		ak:Disable()
	end

for aj, ak in
		{
			"Amulets",
			"Shell Amulets",
			"Stickbug Amulets",
			"BallArrowFolder",
			"BoostBalls",
			"Campsite",
			"ClassicMinigame",
			"Cubs",
			"Faces",
			"FieldDecos",
			"Frame",
			"Frogs",
			"Goo",
			"Paths",
			"Invisible Walls",
			"Leaderboards",
			"Territories",
			"TheGamesEvent",
			"TheGames_WideBanners",
			"Bee Bear Hive",
			"Noob Bear",
			"OnettNPC",
			"Pro Bear",
			"Top Bear",
			"BuckoAtHQ",
			"RileyAtHQ",
			"Honey",
			"Lion",
		}
	do
		const al = workspace:FindFirstChild(ak)
		if al then
			al:Destroy()
		end
	end

const aj = workspace:FindFirstChild"Map"
const ak = if aj then aj:FindFirstChild"Fences"else nil

if ak then
		ak:Destroy()
	end

const al = workspace:FindFirstChild"HiveDeco"
const am = if al then al:FindFirstChild"HiveModels"else nil

if am then
		am:Destroy()
	end

const an = workspace:FindFirstChild"HivePlatforms"
if an then
		for ao, ap in an:GetChildren() do
			for aq, ar in ap:GetChildren() do
				if ar.Name == "Platform" and ar:IsA"Part"then
					ar.CanCollide = false
				elseif ar.Name ~= "Hive" and ar.Name ~= "PlayerRef" then
					ar:Destroy()
				end
			end
		end
	end

const ao = workspace:FindFirstChild"Decorations"
if ao then
		const ap = ao:FindFirstChild"Misc"
if ap then
			for aq, ar in ap:GetChildren() do
				if
					string.find(ar.Name, "Blue Flower", 1, true)
					or ar.Name == "Bamboo"
					or ar.Name == "Bush"
					or ar.Name == "Mushroom"
				then
					ar:Destroy()
				end
			end
		end

for aq, ar in
			{
				"35ZoneCave",
				"BubbleWandChimney",
				"TreatBooth",
				"Coconut Field",
				"Pepper Patch",
				"Pine Tree",
				"SpiderCave",
				"Petal Shop",
				"JumpGames",
				"PEggMaze",
			}
		do
			const as = ao:FindFirstChild(ar)
			if as then
				as:Destroy()
			end
		end

for aq, ar in ao:GetChildren() do
			const as = ar.Name
			if
				as == "ShopWord"
				or string.find(as, "Dandelion", 1, true)
				or string.find(as, "Clover", 1, true)
				or string.find(as, "Rose", 1, true)
				or string.find(as, "Sign", 1, true)
				or string.find(as, "Glider", 1, true)
			then
				ar:Destroy()
			end
		end
	end

for ap, aq in workspace:GetChildren() do
		if aq:IsA"Part"and aq.CollisionGroup == "BoostBallBarrier" then
			aq:Destroy()
		end
	end
end

ae.OnChange("hide_textures", ag)
ag(af.hide_textures)

ae.OnChange("hide_decorations", ah)
ah(af.hide_decorations)
return nil
end a.b9=function()local ab=a.cache.b9 if not ab then ab={c=aa()}a.cache.b9=ab end return ab.c end end do local function aa()
const ab = a.ae()
ab()
return true
end a.ca=function()local ab=a.cache.ca if not ab then ab={c=aa()}a.cache.ca=ab end return ab.c end end do local function aa()a.b()

const ac = a.h().State

const ad = a.f()
const ae = ad.Context

const af = a.g()
const ag = af.EnabledTasks
const ah = af.Queue
const ai = af.Fallback

const aj = a.d()
.IsPlayerFrozen
const ak = a.E()

const al = a.a()
const am = al.LocalPlayer
const an = al.RunService

const ao = 1
const ap= {}

const function aq(ar)	for as, at in ar do
		if ae[at] then
			return true
		end
	end

return false
end

const function ar()
return ad.Active and ac.autofarm and ad.Humanoid.Health > 0
end

const function as(at, au)
ae.Cancelled = nil
	ae.Cancelled2 = nil

if au then
		ad.Task2 = at
		const av = af.Priorities.movetofield

if av and at.Priority > av then
			ad.Status = "farm"
		end
	else
		ad.Task1 = at
		ad.Task2 = nil
	end

const av, aw = xpcall(at.FN, function(av)
		return debug.traceback(tostring(av), 2)
	end, ae)
	ad.Status = nil

if au then
		ad.Task2 = nil
		ae.Priority = nil
	end

if av then
		return aw
	end

const ax = os.clock()
	const ay = ap[at.Name]

if not ay or ax - ay >= ao then
		ap[at.Name] = ax

const az = ad.Notify
az(`Task Error: {at.Name}`, tostring(aw), { Type = "error", Persistent = true })
	end

return nil
end

const function at()
for au, av in ai do
		if not ar() or ae.Cancelled then
			return false
		end

if
			ag[av.Name]
			and not (av.SkipConditions and aq(av.SkipConditions))
			and not as(av, true)
		then
			return false
		end
	end
	return true
end

const function au(av)
table.clear(ae)

if av then
		for aw, ax in av do
			ae[aw] = ax
		end
	end

return at()
end

const function av()
	ak.Add("farm", function()
		while an.Heartbeat:Wait() do
			if ad.Humanoid.Health == 0 then
				am.CharacterAdded:Wait()
				task.wait(1)
				continue
			end

if ar() then
				table.clear(ae)

for aw, ax in ah do
					if not ar() then
						break
					end

if
						ag[ax.Name]
						and (ax.Name == "menus" or not aj())
						and not (ax.SkipConditions and aq(ax.SkipConditions))
					then

const ay = as(ax, false)
						if ay == "farm" then at() end
						ad.Task1 = nil

if not ay or ay == "farm" or ae.Cancelled then
							break
						end
					end
				end
			else
				task.wait(0.05)
			end
		end
	end)
end

return {
	Farm = au,
	Start = av,
}
end a.cb=function()local ab=a.cache.cb if not ab then ab={c=aa()}a.cache.cb=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()

const ad = a.h().State

const ae = a.f()
const af = ae.Context

const ag = a.v().Items
const ah = ag.Sprout

const ai = a.a()
const aj = ai.Lighting
const ak = ai.RunService
const al = ai.LocalPlayer
const am = ai.WaitWhile

const an = a.d()
const ao = an.IsMobReady
const ap = an.Cache

const aq = a.i()
const ar = aq.Find
const as = aq.Set

const at = a.bY()
const au = a.bX().Pathfind

const av = a.cb().Farm
const aw = a.h()

local ax = 0
local ay
local az

const function aA()
	const aB = aw.GetUpdateEvent"sprouts_left"
if aB then
		aB(`Amount Left: {ax}`)
	end
end

aw.OnChange("sprouts_amount", function(aB)
	if type(aB) == "number" and aB >= 0 and aB % 1 == 0 then
		ax = aB
		aA()
	end
end)

const function aB()
	local aC = 0
	for aD in ah do
		aC += 1
	end
	return aC
end

const function aC(aD)
for aE, b in ah do
		if b.Field == aD then
			return true
		end
	end
	return false
end

const function aD(aE, b, c)
as(b.Field, true)

while aE.Parent and ak.Heartbeat:Wait() and not af.Cancelled do
		av()
	end

if af.Cancelled then
		return false
	end

ag.SproutLooting = true
	af.Priority = 0

local d = os.clock()
	local e, f

const g= {
		Loot = true,
	}

while not af.Cancelled and os.clock() - d < 20 and ak.Heartbeat:Wait() do
		if ae.Humanoid.Health == 0 then
			af.Cancelled = nil
			al.CharacterAdded:Wait()
			task.wait(1)
			continue
		end

if not c or ad.sprouts_collect then
			if av(g) then
				e = os.clock()
			end

if e and os.clock() - e > 1.5 then
				break
			end
		end

if f then
			for h, i in ah do
				if i.Field == b.Field then
					ag.SproutLooting = nil
					ay = h
					az = i

const j = ae.Console
j.Status(nil, "Farming", i.RarityName, "Sprout in", i.Field)
					return aD(h, i, true)
				end
			end
		end

if
			ad.sprouts_plant
			and ad.field == b.Field
			and ax > 0
			and (b.Field ~= "Stump Field" or not ao"StumpSnail")
			and (b.Field ~= "Coconut Field" or not ao"CoconutCrab")
			and (b.Field ~= "Mountain Top Field" or not ag.Mondo)
			and (not ad.sprouts_plant_day and not ad.sprouts_plant_night or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5) or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5)
			and not aC(b.Field)
		then
			const h = ap()
			const i = h.PlayerActiveTimes["Magic Bean"]
			const j = h.Eggs.MagicBean

if j and j > 0 and (not i or workspace:GetServerTimeNow() - i > 5) then
				ax -= 1
				aA()

an.Event.PlayerActivesCommand{
					Name = "Magic Bean",
				}

const k = ae.Console
k.Log("Planting sprout in", b.Field)

d = os.clock()
				e = nil
				f = true
			end
		end
	end

ag.SproutLooting = nil
	return true
end

const function aE()
const b = ap()
	const c = b.Eggs.MagicBean
	local d = aB()

if c and c > 0 then
		const e = ae.Console
e.Status(nil, "Planting sprout in", ad.field)
		as(ad.field)

if ar(ae.Root.Position) ~= ad.field then
			if not at.GummyLeave() then
				return false
			end

if not au(ae.FieldPosition, ad.field) then
				return false
			end
		end

const f = b.PlayerActiveTimes["Magic Bean"]
		if f and workspace:GetServerTimeNow() - f < 5 then
			am(function()
				return not af.Cancelled and aB() <= d
			end, 5)

if af.Cancelled then
				return false
			end

if aB() > d then
				return true
			end
		end

ax -= 1
		aA()

an.Event.PlayerActivesCommand{
			Name = "Magic Bean",
		}

am(function()
			return not af.Cancelled and aB() <= d
		end, 5)

if af.Cancelled then
			return false
		end

if aB() > d then
			return true
		end
	end

return true
end

ac.Add("sprouts", function(b)
	if not next(ah) and not (ad.sprouts_plant and ax > 0) then
		ac.EnabledTasks.sprouts = nil
		return true
	end

if ay and (not ay.Parent or not ag.SproutCurrentRarity) then
		ay = nil
		az = nil
		ag.SproutCurrentRarity = nil
	end

const c = ay ~= nil
	if not c then
		local d
		local e, f
		const g = ae.Root.Position

for h, i in ah do
			const j = i.Field
			const k = i.Rarity

if
				(
					j == ad.field
					or ad.sprouts_enabled and not ad.sprouts_rarity_bl[i.RarityName]
				)
				and not (
					j ~= ad.field and ad.sprouts_fields_bl[j]
					or j == "Stump Field" and ao"StumpSnail"
or j == "Coconut Field" and ao"CoconutCrab"
or j == "Mountain Top Field" and ag.Mondo
				)
			then
				const l = i.Pos
				const m = l.X - g.X
				const n = l.Z - g.Z
				const o = m * m + n * n

if
					not e
					or not f
					or k > e.Rarity
					or k == e.Rarity and o < f
				then
					d = h
					e = i
					f = o
				end
			end
		end

if d and e then
			ay = d
			az = e
			ag.SproutCurrentRarity = e.Rarity
		end
	end

const d = ay
	const e = az

if not d or not e then
		if
			ad.sprouts_plant
			and ax > 0
			and (ad.field ~= "Stump Field" or not ao"StumpSnail")
			and (ad.field ~= "Coconut Field" or not ao"CoconutCrab")
			and (ad.field ~= "Mountain Top Field" or not ag.Mondo)
			and (
				not ad.sprouts_plant_day and not ad.sprouts_plant_night
				or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5)
				or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5
			)
		then
			return aE()
		end

return true
	end

if not c then

const f = ae.Console
f.Status(nil, "Farming", e.RarityName, "Sprout in", e.Field)
	end

return aD(d, e)
end)
return nil
end a.cc=function()local ab=a.cache.cc if not ab then ab={c=aa()}a.cache.cc=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items
const af = a.d()
.GetBuffInfo

ab.Add("interrupt", function(ag)
	const ah = ac.FarmingField
	const ai = ac.Root

if not ah or (ai.Position - ah.Position).Magnitude > 200 then
		return true
	end

if
		ad.scorching and (ae.Scorching and ae.Scorching >= 26 or af"Scorching Star Aura")
		or ad.pop_star and af"Pop Star Aura"		or ad.gummy_star and af"Gummy Star Aura"
then
		ag.Passive = true
		return true
	end

return true
end)

ab.EnabledTasks.interrupt = ad.scorching or ad.pop_star or ad.gummy_star or nil
return nil
end a.cd=function()local ab=a.cache.cd if not ab then ab={c=aa()}a.cache.cd=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()

const ad = a.f()
const ae = ad.Context

const af = a.h()
const ag = af.State

const ah = a.a()
const ai = ah.LocalPlayer
const aj = ah.WaitWhile

const ak = a.d()
const al = a.bY().Move
const am = a.y().Dialog

const an = 1
const ao = 60

local ap = 0
const aq= {}

const ar= {
	["Panda Bear"] = { Bees = 5 },
	["Science Bear"] = { Bees = 10 },
	["Dapper Bear"] = { Bees = 10, Gate = "Dapper Shop" },
	["Polar Bear"] = { Bees = 15 },
	["Honey Bee"] = { Bees = 15 },
	["Riley Bee"] = { Bees = 15, Gate = "Red HQ" },
	["Bucko Bee"] = { Gate = "Blue HQ" },
	Onett = { Bees = 30 },
	["Spirit Bear"] = { Bees = 35 },
}

const function as(at, au)
const av = ar[at]
	if not av then
		return true
	end

if av.Bees and ad.Bees < av.Bees then
		return false
	end

return not av.Gate or ak.IsGateOpen(av.Gate, au)
end

const function at(au)
if au ~= "Bee Bear" then
		return ak.NPCData[au ]
	end

for av, aw in ak.NPCData do
		if aw.DisplayName == "Bee Bear" and aw.Model then
			return aw
		end
	end

return nil
end

const function au(av)
const aw = ak.QuestData[av]
	const ax = if aw then aw.DisplayName else nil
	return if type(ax) == "string" then ax else av
end

const function av(aw, ax)
const ay, az = ak.GetNextEventPhase(aw.Name, ax)
	const aA = if ay then aw.Events[ay] else nil

if aA and (az == "Start" or az == "Finish") then
		if aA.Type == "Single Quest" then
			return az, au(aA.Quest)
		elseif aA.Type == "Repeat Quest" then
			return az, nil
		end
	end

const aB, aC = ak.ResolveOverrideEvent(aw.Name)
	if aB and aB.Type == "Single Quest" and (aC == "Start" or aC == "Finish") then
		return aC, au(aB.Quest)
	end

return nil, nil
end

const function aw(ax, ay, az, aA)
const aB = ay.Model
	const aC = if aB then aB:FindFirstChild"Platform"else nil

if not aB or not aC or not aC:IsA"BasePart"then
		return false
	end

const aD = ad.Console
aD.Status(nil, if az == "Start" then "Starting" else "Claiming", aA or "quest", "from", ax)

if not al(aC.Position, ax) then
		return false
	end

ak.Button("NPCs", nil, ai, aB)
	aj(function()
		return not ae.Cancelled and not am.Visible
	end, 4)

if ae.Cancelled then
		return false
	end

if not am.Visible then
		aD.Error("Failed to open", ax, "dialog")
		return false
	end

task.wait(0.2)
	return true
end

ac.Add("claim_quests", function(ax)
	if os.clock() < ap then
		return true
	end

const ay = ak.Cache()

for az in ag.quest_claim do
		if os.clock() < (aq[az] or 0) or not as(az, ay) then
			continue
		end

const aA = at(az)
		if not aA then
			continue
		end

const aB, aC = av(aA, ay)
		if aB then
			if not aw(az, aA, aB, aC) and not ae.Cancelled then
				aq[az] = os.clock() + ao
			end

return false
		end
	end

ap = os.clock() + an
	return true
end, nil, { "Passive" })

const function ax()
	table.clear(aq)
	ap = 0
	ac.Cancel("claim_quests", next(ag.quest_claim) ~= nil, ad.Task1, "Cancelled", true)
end

ax()
af.OnChange("quest_claim", ax)

return nil
end a.ce=function()local ab=a.cache.ce if not ab then ab={c=aa()}a.cache.ce=ab end return ab.c end end do local function aa()a.b()

const ac = a.v().Items.Sprout

const ad = a.f()
const ae = ad.Context
const af = a.h().State

const ag = a.d()
const ah = a.bY()
const ai = a.i()
const aj = a.cb().Farm

const ak = a.a()
const al = ak.LocalPlayer
const am = ak.Lighting
const an = ak.RunService.Heartbeat
const ao = ak.WaitWhile

const ap= {}
const aq= {}

const ar= {
	Samovar = 10,
	["Snow Machine"] = 10,
	["Treat Dispenser"] = 10,
	["Memory Match"] = 10,

["Sprout Summoner"] = 15,
	["Mythic Meteor Shower"] = 15,
	["Mega Memory Match"] = 15,
	["Beesmas Feast"] = 15,
	["Strawberry Dispenser"] = 15,
	["Honeyday Candles"] = 15,

["Glue Dispenser"] = 20,
	["Free Ant Pass Dispenser"] = 20,

["Sticker Printer"] = 25,
	["Onett's Lid Art"] = 30,
	["Night Memory Match"] = 30,
	["Free Robo Pass Dispenser"] = 30,

["Extreme Memory Match"] = 35,
	["Coconut Dispenser"] = 35,
}

const as= {
	["Honey Wreath"] = true,
	["Beesmas Feast"] = true,
	["Honeyday Candles"] = true,
	Samovar = true,
	Stockings = true,
	["Onett's Lid Art"] = true,
}

const function at(au, av)
const aw = ar[au]
	if aw and ad.Bees < aw then
		return false
	elseif au == "Coconut Dispenser" and ag.IsMobReady"CoconutCrab"then
		return false
	elseif
		au == "Night Memory Match"
		and (am.ClockTime < 19 and am.ClockTime > 5 or ad.Humanoid.WalkSpeed > 50)
	then
		return false
	elseif
		(au == "Mythic Meteor Shower" or au == "Free Royal Jelly Dispenser" or au == "Gummy Beacon")
		and not af.cannon
	then
		return false
	end

local ax
if au == "Strawberry Dispenser" or au == "Honeyday Candles" then
		ax = "Red HQ"
	elseif au == "Blueberry Dispenser" then
		ax = "Blue HQ"
	end
	if ax and not ag.IsGateOpen(ax, av) then
		return false
	end

return true
end

const function au(av)
for aw in af.printer_eggs do
		const ax = aw:gsub(" Egg", ""):gsub(" ", "")
		const ay = av.Eggs[ax] or 0

if ay > 0 then
			return aw
		end
	end
	return nil
end

const function av(aw, ax, ay)
if not at(aw, ay) or aw == "Glue Dispenser" and (ay.Eggs.Gumdrops or 0) <= 0 then
		return 30
	end

const az = workspace:GetServerTimeNow()
	if aw == "Sticker Printer" then
		const aA = ay.SystemTimes.StickerPrinter
		if aA and az - aA < 3600 then
			return 3600 - (az - aA)
		end

if not au(ay) then
			return 30
		end
	else
		local aA = ap[aw]
		local aB = if not aA then aq[aw] else nil

if not aA and not aB then
			const aC = ax:FindFirstChild"Cooldown"
const aD = if not aA then ax:FindFirstChild"PlaytimeCooldown"else nil

if aC and aC:IsA"NumberValue"then
				const aE = aC.Value
				aA = aE
				ap[aw] = aE
			elseif aD and aD:IsA"NumberValue"then
				const aE = aD.Value
				aB = aE
				aq[aw] = aE
			else
				return 300
			end
		end

if not aA and not aB then
			return 300
		end

const aC = ay.ToyTimes[aw]
		if aA and aC and math.floor(az) - aC < aA then
			return aA - (math.floor(az) - aC)
		end

if aB then
			const aD = ag.StatTools.GetTotalPlaytime(ay, true)
			if not aD then
				return 30
			end

const aE = ay.ToyPlaytimes
			const b = aD - (aE and aE[aw] or 0)

if b < aB then
				return aB - b
			end
		end
	end

const aA, aB = ag.Button("Toys", true, al, ax)
	return if aA and aB ~= "Red" then 0 else 30
end

const function aw(ax)

const ay = if ax == "Snow Machine" then "Blue Flower Field"
		elseif ax == "Honeystorm" then "Clover Field"
		else nil

if ay then
		ai.Set(ay)
	end

const az= {
		Loot = true,
		Loot2 = ax ~= "Snow Machine",
		IgnoreMask = true,
		IgnoreMats = true,
		IgnoreConvert = true,
		IgnoreSprinklers = true,
		IgnoreStatus = true,
	}

if not ay then
		az.Origin = ad.Root.Position
		az.Range = 25

az.IgnoreField = true
		az.IgnoreFlower = true
		az.IgnorePrio = true
		az.IgnoreHeight = ax ~= "Onett's Lid Art"
	end

const aA = table.clone(ae)
	const aB = os.clock() + (if ay then 35 else 5)

while not ae.Cancelled and ad.Active and af.autofarm and os.clock() < aB do
		aj(az)
		an:Wait()
	end

if ae.Cancelled then
		return false
	end

table.clear(ae)

for aC, aD in aA do
		ae[aC] = aD
	end

return true
end

const function ax(ay)
	if ay == "Stockings" then
		return
	end

const az = tick()
	local aA

ao(function()
		const aB = debug.getupvalue(ag.CameraCutScenes, 3)
		const aC = if type(aB) == "table" then aB[1] else nil

if aC and not aC.Completed and aC.StartTick >= az - 1 then
			if ay ~= "Beesmas Feast" or aC.ShowDur == 0.41 then
				aA = aC
				return false
			end
		end

return not ae.Cancelled
	end, if ay == "Beesmas Feast" then 10 else 5)

if aA then
		ao(function()
			return not ae.Cancelled and not aA.Completed
		end, 5)
	end
end

const function ay(az, aA, aB)
const aC = ad.Console
aC.Status(true, "Doing", az)

if not ah.Move(aA.Position, az, aB, true) then
		return false
	end

const aD = ag.Cache()
	const aE = aA.Instance

if av(az, aE, aD) > 0 then
		return true
	end

if az == "Sticker Printer" then
		const b = au(aD)
		const c = ag.StickerPrinterAnimator

if b and not c.IsAnimating then
			aC.Status(nil, "Doing", az, `({b})`)
			ag.Event.StickerPrinterActivate(b)

ao(function()
				return not ae.Cancelled and not c.IsAnimating
			end, 5)
		end

return not ae.Cancelled
	end

const b = az == "Sprout Summoner" and af.sprouts_enabled
	const c= {}

if b then
		for d in ac do
			c[d] = true
		end
	end

aC.Status(nil, "Doing", az)
	ag.Button("Toys", false, al, aE)

const d = ao(function()
		if ae.Cancelled then
			return false
		end
local
d, e =ag.Button("Toys", true, al, aE)
		return e ~= "Red"
	end, 5)

if ae.Cancelled then
		return false
	end

if not d then

return true
	end

if as[az] then
		ax(az)
		return not ae.Cancelled and aw(az)
	elseif az == "Snow Machine" or az == "Honeystorm" then
		return aw(az)
	elseif az:find("Memory Match", 1, true) then
		ao(function()
			return not ae.Cancelled
		end, 2)

return false
	elseif b then
		const e = ao(function()
			if ae.Cancelled then
				return false
			end

for e in ac do
				if not c[e] then
					return false
				end
			end

return true
		end, 2)

return e and not ae.Cancelled
	end

return true
end

return {
	DoToy = ay,
	GetCooldown = av,
}
end a.cf=function()local ab=a.cache.cf if not ab then ab={c=aa()}a.cache.cf=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.h()
const af = ae.State

const ag = a.bY()
const ah = a.bX().GetPath
const ai = a.bD()

const aj = a.d()
const ak = a.cf()

local al, am = 0, 0
local an

const ao= {}
const ap= {}

const function aq(ar)
	const as = (ao[ar] or 0) + 1
	ao[ar] = as
	ap[ar] = os.clock() + math.min(60 * 2 ^ (as - 1), 1800)
end

const ar= {
	["Wealth Clock"] = "wealth_clock",
	Honeystorm = "honeystorm",
	["Sprout Summoner"] = "sprout_summoner",
	["Mythic Meteor Shower"] = "meteor",

["Beesmas Feast"] = "beesmas_feast",
	["Honeyday Candles"] = "candles",
	["Gingerbread House"] = "gingerbread_house",
	["Onett's Lid Art"] = "onett_lid_art",
	Samovar = "samovar",
	Stockings = "stockings",
	["Snow Machine"] = "snow_machine",

["Blueberry Dispenser"] = "dispenser_blueberry",
	["Honey Dispenser"] = "dispenser_honey",
	["Strawberry Dispenser"] = "dispenser_strawberry",
	["Treat Dispenser"] = "dispenser_treat",
	["Coconut Dispenser"] = "dispenser_coconut",
	["Free Ant Pass Dispenser"] = "dispenser_antpass",
	["Free Robo Pass Dispenser"] = "dispenser_robopass",
	["Free Royal Jelly Dispenser"] = "dispenser_royaljelly",
	["Glue Dispenser"] = "dispenser_glue",

["Memory Match"] = "memorymatch_basic",
	["Mega Memory Match"] = "memorymatch_mega",
	["Night Memory Match"] = "memorymatch_night",
	["Extreme Memory Match"] = "memorymatch_extreme",
	["Winter Memory Match"] = "memorymatch_winter",
	["Sticker Printer"] = "printer",

}

const as = {
	["Wealth Clock"] = ar["Wealth Clock"],
}

const function at(au, av)
const aw = {}
	local ax = 300
	const ay = if av then as else ar

for az, aA in ay do
		if not ae.Values[aA] then
			continue
		end

const aB = workspace.Toys:FindFirstChild(az)
		const aC = if aB then aB:FindFirstChild"Platform"else nil
		const aD = if aC and aC:IsA"BasePart"then aC else nil

if aB and aD then
			const aE = (ap[az] or 0) - os.clock()
			const b = math.max(ak.GetCooldown(az, aB, au), aE)

if b > 0 then
				ax = math.min(ax, b)
			else
				aw[az] = {
					Instance = aB,
					Position = aD.Position,
				}
			end
		end
	end

return aw, ax
end

const function au(av)
const aw = ad.Root.Position
	local ax
local ay = math.huge

for az, aA in av do
		const aB = az == "Glue Dispenser"
		const aC = aB and (aw - aA.Position).Magnitude > 500

if aC and not an then
			const aD = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
const aE = if aD then aD:FindFirstChild"Platform"else nil

if aE and aE:IsA"BasePart"then
				an = aE
			else
				continue
			end
		end

const aD = if aC and an then assert(an).Position else aA.Position
		const aE = (aw - aD).Magnitude

local b
local c = aE

if aE > 9 and not (aB and aD == aA.Position) then
			b = ah(aw, aD, af.cannon, af.jump_shortcuts)

if not b then
				aq(az)
				av[az] = nil
				continue
			end

c = 0
			local d = aw

for e, f in b do
				c += (f.Position - d).Magnitude
				d = f.Position
			end
		end

if az == "Night Memory Match" then
			return {
				Name = az,
				Waypoints = b,
			}
		end

if c < ay then
			const d= {
				Name = az,
				Waypoints = if aB then nil else b,
			}

ay = c
			ax = d
		end
	end

return ax
end

ac.Add("toys", function(av, aw)
	const ax = aw == true
	const ay = if ax then am else al

if os.clock() < ay then
		return true
	end

const az = aj.Cache()
	const aA, aB = at(az, ax)

while next(aA) and not av.Cancelled do
		const aC = (ad.Root.Position - ai.GummyBearShop).Magnitude < 500
		if aC and not aA["Glue Dispenser"] and not ag.GummyLeave() then
			return false
		end

const aD= if aC and aA["Glue Dispenser"]
			then { Name = "Glue Dispenser" }
			else au(aA)

if not aD then
			break
		end

const aE = aA[aD.Name]
		const b = aD.Name
		aA[b] = nil

if not ak.DoToy(b, aE, aD.Waypoints) then
			if not av.Cancelled then
				aq(b)
			end
			return false
		end
		ao[b] = nil
	end

if av.Cancelled then
		return false
	end

if ax then
		am = os.clock() + aB
	else
		al = os.clock() + aB
	end

return true
end, nil, { "Passive" })

const function av(aw, ax, ay)
	if aw == true and not ay then
		ae.Set("toys_enabled", true, true)
	end

table.clear(ao)
	table.clear(ap)

al, am = 0, 0
	ac.Cancel("toys", af.toys_enabled, ad.Task1, "Cancelled", true)
end

av()
ae.OnChange("toys_enabled", av)

for aw, ax in ar do
	ae.OnChange(ax, av)
end

ae.OnChange("printer_eggs", function()
	al, am = 0, 0
	ac.Cancel("toys", af.toys_enabled, ad.Task1, "Cancelled", true)
end)

return nil
end a.cg=function()local ab=a.cache.cg if not ab then ab={c=aa()}a.cache.cg=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.g()
const ad = a.i()

const ae = a.h()
const af = ae.State

const ag = a.a()
.Players
const ah = a.Z()

ac.Add("follow", function(ai)
	if not ah.Field or not ah.Following then
		const aj = ag:FindFirstChild(af.follow)
		const ak = if aj and aj:IsA"Player"then aj.Character else nil
		const al = if ak then ak:FindFirstChild"HumanoidRootPart"else nil
		const am = if al and al:IsA"BasePart"then ad.Find(al.Position) else nil

if am and am ~= ah.Field and not af.follow_fields_bl[am] then
			ah.Field = am
		end
	end

const aj = ah.Field
	if aj then
		if not af.follow_sprinkler_only or ab.SprinklersField ~= aj then
			if aj ~= ab.FieldName then
				ad.Set(aj, true)
			end

const ak = ab.Console			ak.Status(true, "Following player in", aj)

return "farm"
		elseif af.follow_sprinkler_only then
			ai.IgnoreSprinklers = true
		end
	end

return true
end)

const function ai()
	ac.Cancel("follow", af.follow ~= "None", ab.Task1, "Cancelled", true)
end

ai()
ae.OnChange("follow", function()
	ah.Field = nil
	ah.Following = nil
	ai()
end)

return nil
end a.ch=function()local ab=a.cache.ch if not ab then ab={c=aa()}a.cache.ch=ab end return ab.c end end do local function aa()
const ab= {

White = { "Dandelion Field", "Spider Field", "Coconut Field" },
	Red = { "Pepper Patch", "Mushroom Field", "Strawberry Field", "Rose Field" },
	Blue = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field", "Stump Field" },
	Green = { "Cactus Field", "Clover Field" },
	Pink = { "Strawberry Field" },
	Black = { "Cactus Field" },
	Yellow = { "Sunflower Field", "Pineapple Patch" },
	Grey = { "Dandelion Field", "Rose Field", "Pumpkin Patch" },
	Cyan = { "Stump Field", "Pumpkin Patch", "Pineapple Patch", "Blue Flower Field" },
	Scarlet = { "Pepper Patch", "Mountain Top Field", "Rose Field" },
	Violet = { "Rose Field", "Clover Field" },
	Merigold = { "Sunflower Field", "Mountain Top Field" },
}

return ab
end a.ci=function()local ab=a.cache.ci if not ab then ab={c=aa()}a.cache.ci=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.h()
const af = ae.State

const ag = a.w()
const ah = ag.State
const ai = ah.Tasks

const aj = a.i()
const ak = aj.FieldNames

const al = a.v().Items
const am = a.d()
.IsMobReady
const an = a.ci()

const ao= {
	["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
	["Coconut Field"] = { "Spider Field" },
}

const function ap(aq)	return ak[aq] == true
		and (aq ~= "Stump Field" or not am"StumpSnail")
		and (aq ~= "Coconut Field" or not am"CoconutCrab")
		and (aq ~= "Mountain Top Field" or not al.Mondo)
end

const function aq(ar)
if ar then
		for as, at in ar do
			if ap(at) then
				return at
			end
		end
	end

return nil
end

const function ar(as)
local at
local au

if as == "Blue" then
		at, au = af.quest_best_blue_field, aj.ListBlue()
	elseif as == "Red" then
		at, au = af.quest_best_red_field, aj.ListRed()
	elseif as == "White" then
		at, au = af.quest_best_white_field, aj.ListWhite()
	else
		return nil
	end

if not ak[at] then
		at = au[#au]
	end

if not at then
		return nil
	end

return if ap(at) then at else aq(ao[at])
end

const function as(at)
const au = at.Field
	if au then
		return if ap(au) then au else nil
	end

const av = at.Color
	if not av then
		return nil
	end

return if at.Type == "Petals" then aq(an[av]) else ar(av)
end

const function at(au)
if au.Type == "Duped" then
		return "duped tokens"
	elseif au.Type == "Goo" then
		return "goo"
	end

const av = if au.Type == "Petals" then "petals" else "pollen"
	return if au.Color then `{string.lower(au.Color)} {av}` else av
end

ac.Add("quests", function(au)
	ag.Refresh()
	table.clear(ai)

for av, aw in ah.List do
		const ax = as(aw)
		if not ax then
			continue
		end

if ax ~= ad.FieldName then
			aj.Set(ax, true, true)
		end

if aw.Type == "Duped" then
			ai.DupedTokens = true
		elseif aw.Type == "Petals" then
			ai.Petals = true
			ai.Blooms = af.quest_near_blooms or nil
		elseif aw.Type == "Goo" and af.quest_goo_method == "Gumdrops" then
			au.Gumdrops = true
			ac.EnabledTasks.materials = true
		end

ah.Current = aw
		const ay = ad.Console
ay.Status(true, `Auto Quest: Collecting {at(aw)} in {ax} ({aw.Title})`)
		return "farm"
	end

ah.Current = nil
	return true
end)

const au = a.L()
ae.OnChange("quest_ants", au)
au()

const av = a.O()
ae.OnChange("quest_near_blooms", av)
av()

const function aw()
	ag.Reset()
	ac.Cancel("quests", af.quest_enabled, ad.Task1, "Cancelled", true)
end

for ax, ay in
	{
		"quest_enabled",
		"quest_best_blue_field",
		"quest_best_red_field",
		"quest_best_white_field",
		"quest_goo_method",
		"quest_xmas",
		"quest_xmas_prio",
		"quest_pollen",
		"quest_goo",
		"quest_petals",
	}
do
	ae.OnChange(ay, aw)
end

aw()
return nil
end a.cj=function()local ab=a.cache.cj if not ab then ab={c=aa()}a.cache.cj=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.h().State
const ad = a.i()
const ae = a.f()

ab.Add("setfield", function()
	const af = ac.field

if af ~= ae.FieldName then
		ad.Set(af, true, true)
	end

const ag = ae.Console
ag.Status(true, `Farming {af}`)
	return "farm"
end)

ab.EnabledTasks.setfield = true
return true
end a.ck=function()local ab=a.cache.ck if not ab then ab={c=aa()}a.cache.ck=ab end return ab.c end end do local function aa()a.b()
local _=a.h()
.State

const ad = a.f()
const ae = ad.Context

const af = a.d()
const ag = a.bD()
const ah = a.bY().Move

const ai = {
	["Gummy Mask"] = ag.GummyBearShop,
Gummyballer=ag.GummyBearShop,
	["Bubble Mask"] = ag.BlueHQ,
	["Tide Popper"] = ag.BlueHQ,
	["Fire Mask"] = ag.RedHQ,
	["Dark Scythe"] = ag.RedHQ,
	["Diamond Mask"] = ag.DiamondMaskShop,
	["Demon Mask"] = ag.LavaShop,
	["Honey Mask"] = ag.MasterRoomShop,
	["Petal Wand"] = ag["Petal Shop"],
}

local aj

const function ak(al, am)
if aj then
		if os.clock() < aj then
			return true
		end

aj = nil
	end

const an = ai[al]
	local ao

if not an then
		return true
	end

const ap = af.Cache()
	const aq = string.find(al, "Mask") ~= nil
	const ar = if aq then ap.Accessories else ap.Collectors

for as, at in ar do
		if at == al then
			ao = true
			break
		end
	end

if not ao then
		return true
	end

if not am then
		const as = ad.Console
as.Status(nil, "Equiping", al)
	end

for as = 1, 4 do
		if ah(ai[al], al) then
			task.wait(0.25)
			break
		end

if ae.Cancelled or ae.Cancelled2 then
			return false
		end

if as == 4 then
			aj = os.clock() + 60
			return true
		end
	end

const as= {
		Type = al,
		Category = if aq then "Accessory" else "Collector",
	}

if af.Event.ItemPackageEvent("Equip", as) then
		task.wait(0.25)
		return true
	else
		const at = ad.Console
at.Error("Failed to equip", al)

aj = os.clock() + 60
		return true
	end
end

return {
	Equip = ak,

}
end a.cl=function()local ab=a.cache.cl if not ab then ab={c=aa()}a.cache.cl=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.h().State

const ae = a.d()
const af = ae.Cache

const ag = a.bD()
const ah = a.au()
.Run
const ai = a.i()
.Find
const aj = a.cl().Equip
const ak = a.bY().Move

const al = a.f()
const am = al.Context

const an = a.a()
const ao = an.WaitWhile
const ap = an.RunService
const aq = an.LocalPlayer

local ar const function as()	const at = aq.CoreStats.Pollen.Value
	const au = aq.CoreStats.Capacity.Value
	const av = at / au * 100

if ad.convert_wait then
		const aw = math.min(ad.convert_honey_at, 95)

if not ar and av >= aw then
			ar = os.clock()
		elseif av < aw then
			ar = nil
		end
	end

return av
end

const function at()
	al.Humanoid.Health = 0
	aq.CharacterAdded:Wait()
	task.wait(1)
end

const function au(av)
const aw = aq.SpawnPos.Value.Position
	const ax = al.Root

const ay = workspace:GetServerTimeNow()
	const az = av.Whirligig

if (not az or ay - az > 180) and (aw - ax.Position).Magnitude > 9 then
		ae.Event.PlayerActivesCommand{
			Name = "Whirligig",
		}

const function aA()
			if am.Cancelled or am.Cancelled2 then
				return false
			end

const aB = aw.X - ax.Position.X
			const aC = aw.Z - ax.Position.Z
			const aD = aB * aB + aC * aC
			return aD >= 81
		end

if not ao(aA, 4) or am.Cancelled or am.Cancelled2 then
			return false
		end
	end

return true
end

const function av()
if not ad.convert_balloon_bag then
		return false
	elseif not ad.convert_balloon_bloat then
		return true
	end

const aw = ae.GetBuffTile"Bubble Bloat"
const ax = if aw then aw.Obj:FindFirstChild"BG"else nil
	const ay = if ax then ax:FindFirstChild"Bar"else nil
	return ay ~= nil and ay:IsA"Frame"and ay.Size.Y.Scale > 0.8
end

const function aw(
	ax,
	ay,
	az,
	aA,
	aB
)
const aC = al.FieldName
	if not aC or ae.GetBuffInfo"Festive Blessing"then
		return false
	end

const aD = ax.Eggs

const aE = ad.convert_snowflake
		and az >= ad.convert_snowflake_at
		and (aD.Snowflake or 0) > 0
		and (not ay.Snowflake or aA - ay.Snowflake> 3)
		and not ae.GetBuffInfo"Cool Breeze"

const b = ad.convert_coconut_stand
		and ad.convert_coconut_use
		and az >= ad.convert_coconut_use_at
		and (aD.Coconut or 0) > 0
		and (not ay.Coconut or aA - ay.Coconut> 10)

if not (aE or b) or ai(aB.Position) ~= aC then
		return false
	end

if aE then
		ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
ay.Snowflake= aA
		return true
	end

if b then
		ae.Event.PlayerActivesCommand{ Name = "Coconut" }
ay.Coconut= aA
		return true
	end

return false
end

const function ax(ay, az, aA)
if
		ay
		and ad.convert_honey_mask
		and not az:FindFirstChild"Honey Mask"
and not aj"Honey Mask"
then
		return "restart"
	end

if ad.convert_reset then
		at()
	elseif ay and ad.convert_instant and ad.convert_allowed_instants.Whirligig then
		au(aA or af().PlayerActiveTimes)
	end

return "balloon"
end

const function ay(az, aA)
if am.Cancelled or am.Cancelled2 then
		return nil
	end

const aB = as()
	const aC = if az then af() else nil
	const aD = if aC then aC.PlayerActiveTimes else nil
	const aE = workspace:GetServerTimeNow()

if aD then
		const b = aD["Micro-Converter"]
		const c = aD.Coconut

if b and aE - b < 5 or c and aE - c < 10 then
			return nil
		end
	end

const b = al.Character
	const c = al.Root

if aC and aD and aw(aC, aD, aB, aE, c) then
		return nil
	end

if
		az
		and (
			ad.pop_star and (ae.GetBuffInfo"Pop Star Aura"or ae.GetBuffInfo"Tidal Surge")
			or ad.scorching and ae.GetBuffInfo"Scorching Star Aura"
or ad.gummy_star and ae.GetBuffInfo"Gummy Star Aura"
or ae.GetBuffInfo"Festive Blessing"
)
	then
		return nil
	end

if aA and aB > 0 then
		return "honey"
	end

const d = if ad.convert_balloon then af().HiveBalloon else nil

if aA and d and av() then
		return "balloon"
	end

if d then
		const e = ae.GetBuffInfo"Balloon Blessing"
if not e or 3600 - (aE - e) <= ad.convert_balloon_at * 60 then
			return ax(az, b, aD)
		end
	end

if ad.convert_wait and (not ar or os.clock() - ar < ad.convert_wait_time) then
		return nil
	end

if
		(d or ad.convert_honey)
		and aB >= ad.convert_honey_at
		and (
			not ad.convert_field
			or ar == 0
			or al.FieldName and ai(c.Position) == al.FieldName
			or (c.Position - ag.MasterRoomShop).Magnitude < 20
		)
	then
		if d and av() then
			return ax(az, b, aD)
		end

if ad.convert_honey and not ae.GetBuffInfo"Festive Blessing"then
			if ad.convert_reset then
				at()
			end

return "honey"
		end
	end

return nil
end

local az

ac.Add("convert", function(aA, aB)
	if not az then
		az = aq.Honeycomb.Value
	end

if not az or (not aB and not ad.convert_honey and not ad.convert_balloon) then
		return true
	end

const aC = az.Phase
	const aD = az.Platform.Value
	const aE = ay(true, aC.Value ~= "Idle")

if not aE and not aB then
		return true
	elseif aE == "restart" then
		return false
	end

const b = al.Console
b.Status(true, "Converting", if aB then "honey for rbc" else aE)

while ay(nil, true) and ap.Heartbeat:Wait() do
		if not ak(aq.SpawnPos.Value.Position, "Hive") then
			return false
		end

if ad.convert_balloon and ad.convert_enzymes and af().HiveBalloon then
			ah(aA, { Skip = true, Enzymes = true })
		end

if ad.convert_cool_breeze and not ae.GetBuffInfo"Cool Breeze"then
			const c = af()
			const d = c.PlayerActiveTimes
			const e = workspace:GetServerTimeNow()

if (c.Eggs.Snowflake or 0) > 0 and (not d.Snowflake or e - d.Snowflake> 3) then
				ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
d.Snowflake= e
			end
		end

if aD and aC.Value == "Idle" then
			ae.Button("Hives", nil, aq, aD)

ao(function()
				return aC.Value == "Idle"
			end, 2)

if aC.Value == "Idle" then
				b.Error"Failed to press convert button"
end
		end

if ad.convert_festive_gift then

end

ao(function()
			return not am.Cancelled
		end, 1)
	end

ao(function()
		return not am.Cancelled
	end, 5)

return not am.Cancelled
end, true, { "ComboField", "IgnoreField", "IgnoreConvert" })

ac.EnabledTasks.convert = true
return nil
end a.cm=function()local ab=a.cache.cm if not ab then ab={c=aa()}a.cache.cm=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.cl().Equip

const ad = a.f()
const ae = a.h()
const af = ae.State

ab.Add("mask", function(ag)
	const ah = af.convert_default_mask
	const ai = ad.Character

const aj = not ai:FindFirstChild(ah) and not ac(ah)
	return not aj
end, true, { "ComboField", "IgnoreMask" })

const function ag()
	ab.Cancel("mask", af.convert_honey_mask, ad.Task2, "Cancelled2", true)
end

ag()
ae.OnChange("convert_honey_mask", ag)
return nil
end a.cn=function()local ab=a.cache.cn if not ab then ab={c=aa()}a.cache.cn=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.bY()
const ae = a.bX().Pathfind
const af = a.i()

ab.Add("movetofield", function(ag)
	const ah = ac.Root
	const ai = ah.Position

const aj = ac.FieldName
	local ak = ac.FieldPosition

if not aj or not ak then
		return false
	end

if af.Find(ai) == aj then
		return true
	end

if not ad.GummyLeave() then
		return false
	end

if aj == "Coconut Field" then
		ak += Vector3.new(0, 0, -10)
	end

if not ae(ak, aj) then
		return false
	end

return af.Find(ah.Position) == aj
end, true, { "IgnoreField" })

ab.EnabledTasks.movetofield = true
return nil
end a.co=function()local ab=a.cache.co if not ab then ab={c=aa()}a.cache.co=ab end return ab.c end end do local function aa()a.b()

return function(ac)
const ad = ac.Avoid or {}
	ac.Avoid = ad

ac.IgnoreMask = true
	ac.IgnoreMats = true
	ac.IgnoreConvert = true
	ac.IgnoreSprinklers = true
	ac.IgnoreAvoidMobs = true
	ac.IgnoreStatus = true

return ad
end
end a.cp=function()local ab=a.cache.cp if not ab then ab={c=aa()}a.cache.cp=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items

const af = a.au()
.Run
const ag = a.cp()

local ah
ab.Add("avoidmondo", function(ai)
	if ac.FieldName ~= "Mountain Top Field" then
		ah = nil
		return true
	end

const aj = ae.Mondo
	if not aj then
		ab.EnabledTasks.avoidmondo = nil
		ah = nil
		return true
	end

if not ah or not ah.Parent then
		const ak = aj:FindFirstChild"HumanoidRootPart"
ah = if ak and ak:IsA"BasePart"then ak else nil
	end

if not ah then
		return true
	end

const ak = if ad.stingers then ad.stingers_wl["Mondo Chick"] else nil
	const al = if ad.starsaw then ad.starsaw_wl["Mondo Chick"] else nil

if ak or al then
		af(ai, {
			Skip = true,
			Stingers = ak,
			StarSaw = al,
		})
	end

const am = ag(ai)
	am[ah] = 40

ai.Range = nil
	return true
end, true, { "IgnoreField" })
return nil
end a.cq=function()local ab=a.cache.cq if not ab then ab={c=aa()}a.cache.cq=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()
const ad = a.h().State
const ae = a.v().Items
const af = a.a()
.LocalPlayer

const ag = a.au()
.Run
const ah = a.cp()

local ai
ab.Add("avoidsnail", function(aj)
	const ak = ae.StumpSnail

if not ak then
		ab.EnabledTasks.avoidsnail = nil
		ai = nil
		return true
	end

if ac.FieldName ~= "Stump Field" then
		ai = nil
		return true
	end

if ai and not ai.Parent then
		ai = nil
	end

if not ai then
		const al = ak:FindFirstChild"Target"		const am = ak:FindFirstChild"HumanoidRootPart"

if am and am:IsA"BasePart"and al and al:IsA"ObjectValue"then
			const an = al.Value

if an and an.Name == af.Name then
				ai = am
			end
		end
	end

if not ai then
		return true
	end

local al = if ad.stingers then ad.stingers_wl["Stump Snail"] else nil
	local am = if ad.starsaw then ad.starsaw_wl["Stump Snail"] else nil

if al or am then
		ag(aj, {
			Skip = true,
			Stingers = al,
			StarSaw = am,
		})
	end

const an = ah(aj)
	an[ai] = 25

aj.Range = nil
	return true
end, true, { "IgnoreField" })
return nil
end a.cr=function()local ab=a.cache.cr if not ab then ab={c=aa()}a.cache.cr=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = a.cp()

ab.Add("avoidvicious", function(af)
	const ag = ad.Vicious

if not ag then
		ab.EnabledTasks.avoidvicious = nil
		return true
	end

if ag.Field ~= ac.FieldName then
		return true
	end

const ah = ae(af)
	for ai, aj in ad.Avoid do
		ah[ai] = aj
	end

af.Origin = ag.Root.Position
	af.Range = 30

local ai = workspace.Particles.WTs:FindFirstChild"WaitingThorn"
if ai and ai:IsA"BasePart"then
		af.Loot = true
		af.Origin = ai.Position + Vector3.new(0, 0, 5)
		af.Range = 6
	end

return true
end, true, { "IgnoreField" })
return nil
end a.cs=function()local ab=a.cache.cs if not ab then ab={c=aa()}a.cache.cs=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.cp()
const af = a.v().Items.Aphid

local ag
local ah

ac.Add("avoidaphid", function(ai)
	if ag and ah and (not ag.Parent or ah.Field ~= ad.FieldName) then
		ag = nil
		ah = nil
	end

if not ag then
		for aj, ak in af do
			if ak.Field == ad.FieldName then
				ag = aj
				ah = ak
				break
			end
		end
	end

const aj = ag
	const ak = ah

if not aj or not ak then
		return true
	end

const al = ae(ai)
	al[ak.Root] = 20

ai.Origin = ak.Root.Position
	ai.Range = 60

return true
end, true, { "IgnoreField" })
return nil
end a.ct=function()local ab=a.cache.ct if not ab then ab={c=aa()}a.cache.ct=ab end return ab.c end end do local function aa()

return nil
end a.cu=function()local ab=a.cache.cu if not ab then ab={c=aa()}a.cache.cu=ab end return ab.c end end do local function aa()a.b()

return function(ac, ad, ae)
const af, ag, ah = ad.X, ad.Y, ad.Z
	const ai = ae.X - af
	const aj = ae.Y - ag
	const ak = ae.Z - ah

const al = ai * ai + aj * aj + ak * ak

for am, an in ac do
		const ao = if typeof(am) == "Vector3" then am else am.Position
		const ap = an * an

const aq, ar, as = ao.X - af, ao.Y - ag, ao.Z - ah

const at, au, av = aq - ai, ar - aj, as - ak
		if at * at + au * au + av * av < ap then return true end

const aw = aq * aq + ar * ar + as * as
		if aw <= ap then continue end

const ax = aq * ai + ar * aj + as * ak

if ax > 0 and ax < al then
			const ay = ax / al

const az = aq - ai * ay
			const aA = ar - aj * ay
			const aB = as - ak * ay

if az * az + aA * aA + aB * aB < ap then
				return true
			end
		end
	end

return false
end
end a.cv=function()local ab=a.cache.cv if not ab then ab={c=aa()}a.cache.cv=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.a()
.RunService

return function(
	ae,
	af,
	ag,
	ah,
	ai)
const aj, ak = ac.Root, ac.Humanoid
	local al = aj.Position

const am = os.clock()
	local an = 0

while true do
		if ae.Cancelled or ae.Cancelled2 or not af[ag] then
			return false
		end

const ao = aj.Position
		const ap = ag.X - ao.X
		const aq = ag.Z - ao.Z
		const ar = ap * ap + aq * aq

if ar < ah then
			break
		end

ak:Move(Vector3.new(ap, 0, aq).Unit, false)
		const as = ad.PreRender:Wait()

const at = aj.Position
		const au = at - al

if os.clock() - am > 0.2 and au:Dot(au) < 0.01 then
			an += as
			if an > 0.1 then
				return true
			end
		else
			al = at
			an = 0
		end
	end

while not ae.Cancelled and not ae.Cancelled2 and af[ag] do
		if ai then
			ak:Move(Vector3.zero, false)
			ad.PreRender:Wait()
		else
			ad.Heartbeat:Wait()
		end
	end

return true
end
end a.cw=function()local ab=a.cache.cw if not ab then ab={c=aa()}a.cache.cw=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items.ComboCoconut

const af = a.H()
const ag = a.cv()

const ah = a.d()
.GetBuffInfo
const ai = a.cw()

ab.Add("combo", function(aj, ak)
	if not next(ae) then
		ab.EnabledTasks.combo = nil
		return true
	end

const al = ac.FieldName
	if not al then return false end

if ad.combo_amount < 100 then
		const am, an = ah"Coconut Combo"
		if am and an and workspace:GetServerTimeNow() - am < 10 and an >= ad.combo_amount then
			return true
		end
	end

const am = ac.Humanoid.WalkSpeed
	const an = ac.Root.Position

const ao = os.clock()
	local ap

for aq, ar in ae do
		if af(aq, ar, ae, aq) ~= al then
			continue
		end

if ak then
			const as = aq.X - an.X
			const at = aq.Z - an.Z
			const au = as * as + at * at

const av = math.sqrt(au) / am
			const aw = ao + av

if ar.End - aw > 1 then
				continue
			end
		end

if aj.Avoid and ag(aj.Avoid, an, aq) then
			continue
		end

ap = aq
		break
	end

if not ap then
		return true
	end

return ai(aj, ae, ap, 64, ak)
end, true, { "Loot", "NoWait" })
return nil
end a.cx=function()local ab=a.cache.cx if not ab then ab={c=aa()}a.cache.cx=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()
const ad = a.h().State
const ae = a.Z()

const af = a.F()
const ag = a.bY().FarmParticle

const ah = a.d()
const ai = ah.Event
const aj = ah.Cache

const ak= {
	["Silver Soakers"] = {
		Vector3.new(-12, 0, -12),
		Vector3.new(12, 0, 12),
	},
	["Golden Gushers"] = {
		Vector3.new(12, 0, -12),
		Vector3.new(-16, 0, -12),
		Vector3.new(0, 0, 12),
	},
	["Diamond Drenchers"] = {
		Vector3.new(-16, 0, 0),
		Vector3.new(16, 0, 0),
		Vector3.new(0, 0, 16),
		Vector3.new(0, 0, -16),
	},
}

ab.Add("sprinklers", function(al)
	const am = ac.FieldName
	const an = ac.FieldPosition

if not am or not an then
		return true
	end

if ac.SprinklersField == am or ae.Field ~= am and ad.follow_sprinkler_only then
		return true
	end

const ao = aj().EquippedSprinkler
	local ap

if al.OneSprinkler and al.Origin then
		ap = { al.Origin }
	elseif ao == "The Supreme Saturator" or ao == "Basic Sprinkler" then
		ap = { an }
	else

const aq = if ao then ak[ao] else nil
		if not aq then return true end

ap = {}
		for ar, as in aq do
			ap[ar] = an + as
		end
	end

const aq = #ap
	for ar, as in ap do
		if al.Cancelled or al.Cancelled2 or not ag(as, 4) then
			return false
		end

task.wait(0.1)
		if ar > 1 then
			af.Jump()
			task.wait(0.2)
		end

af.WaitUntilLanded(ac.Character, ac.Humanoid)
		if al.Cancelled or al.Cancelled2 then
			return false
		end

ai.PlayerActivesCommand{
			Name = "Sprinkler Builder",
		}

if ar < aq then
			task.wait(0.8)
		end
	end

ac.SprinklersField = am
	return true
end, true, { "ComboField", "Loot", "IgnoreSprinklers" })
return nil
end a.cy=function()local ab=a.cache.cy if not ab then ab={c=aa()}a.cache.cy=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.au()
.Run

const ad = a.f()
const ae = a.h()const af = ae.State

ab.Add("materials", function(ag)
	if not af.materials and not ag.Gumdrops then
		ab.EnabledTasks.materials = nil
		return true
	end

return ac(ag, {
		Gumdrops = ag.Gumdrops,
	})
end, true, { "IgnoreMats" })

const function ag()
	ab.Cancel("materials", af.materials, ad.Task2, "Cancelled2", true)
end

ag()
ae.OnChange("materials", ag)
return nil
end a.cz=function()local ab=a.cache.cz if not ab then ab={c=aa()}a.cache.cz=ab end return ab.c end end do local function aa()
return function(ab, ac, ad)
	if ac and ad then
		const ae = ab.X - ac.X
		const af = ab.Z - ac.Z
		const ag = ae * ae + af * af

if ag > ad * ad then
			return false
		end
	end

return true
end
end a.cA=function()local ab=a.cache.cA if not ab then ab={c=aa()}a.cache.cA=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = ad.Flame

const af = a.H()
const ag = a.cA()
const ah = a.cv()

const ai = a.h().State
const aj = a.d()
.GetBuffInfo
const ak = a.bY().FarmParticle

const al = 15
const am = al * al

ab.Add("xflame", function(an)
	const ao = ac.FieldName
	const ap = ac.FieldPosition
	const aq = ac.FieldSize

if not ao or not ap or not aq then
		return false
	end
local ar, as =aj"Scorching Star Aura"
if not as or ai.scorching_score ~= 0 and as > ai.scorching_score then
		return true
	end

const at, au = aj"Precision"
const av = at and ai.precise and au == 10 and workspace:GetServerTimeNow() - at > 40

if av then

if ab.EnabledTasks.precise then
			const aw = ad.Precise
			const ax = ad.PreciseCollected

if not next(aw) then
				ab.EnabledTasks.preciseavoid = nil
				ab.EnabledTasks.precisemaintain = nil
				ab.EnabledTasks.precise = nil
			else
				const ay = ac.Humanoid.WalkSpeed
				const az = ac.Root.Position

local aA
				local aB, aC

for aD, aE in aw do
					if aE.Touched or aE.Field ~= ao or ax[aD] then
						continue
					end

const b = aE.Position
					const c = b.X - az.X
					const d = b.Z - az.Z
					const e = c * c + d * d

if aE.End - os.clock() - 0.5 < math.sqrt(e) / ay then
						continue
					end

if aC and e >= aC or an.Avoid and ah(an.Avoid, az, b) then
						continue
					end

aA = aD
					aB = b
					aC = e
				end

if aB then
					ak(aB, 6, aw, aA, nil, true)
					return false
				end
			end
		end

const aw = ad.Field[ao]
		if not aw then
			return false
		end

const ax = aw.BuffToken
		const ay = ac.Root.Position

local az
		local aA, aB

for aC, aD in ax do
			const aE = aD.Pos
			if aD.Name ~= "Precision" or not an.IgnoreHeight and math.abs(aE.Y - ay.Y) > 6 then
				continue
			end

const b = aE.X - ay.X
			const c = aE.Z - ay.Z
			const d = b * b + c * c

if aB and d >= aB or an.Avoid and ah(an.Avoid, ay, aE) then
				continue
			end

az = aC
			aA = aE
			aB = d
		end

if aA and not ak(aA, 4, ax, az, true) then
			return true
		end
	end

const aw = {}

for ax, ay in ae do

if af(ax, ay, ae, ax) ~= ao
			or not ag(ax, an.Origin, an.Range)
		then
			continue
		end

aw[ax] = true
	end

const ax = ac.Root.Position
	const ay = ax.Y

const az = aq.X * 0.5
	const aA = aq.Z * 0.5

local aB = 0
	local aC, aD

for aE = ap.X - az, ap.X + az, 3 do
		for b = ap.Z - aA, ap.Z + aA, 3 do
			local c = 0
			local d = 0

for e in aw do
				const f = e.X - aE
				const g = e.Z - b
				const h = f * f + g * g

if h <= am then
					c += 1
					d += h
				end
			end

if
				(c > aB or aD and c == aB and c > 0 and d < aD)
				and not (an.Avoid and ah(an.Avoid, ax, Vector3.new(aE, ay, b)))
			then
				aD = d
				aB = c
				aC = Vector3.new(aE, 0, b)
			end
		end
	end

return if aC then ak(aC, 5) else true
end, true, { "Loot" })
return nil
end a.cB=function()local ab=a.cache.cB if not ab then ab={c=aa()}a.cache.cB=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = ad.Precise

const af = a.h().State
const ag = a.cv()

const ah = a.bY().FarmParticle
const ai = a.d()
.GetBuffInfo
const aj = a.a()
.WaitWhile

ab.Add("xflamelineup", function(ak)
	const al = ac.FieldName
	const am = ac.FieldPosition

if not al or not am then
		return false
	end

const an = ad.XFlame
	const ao = ad.Scorching

if
		not an or an < 18
		or not ai"Scorching Star Aura"and (not ao or ao < af.xflame_tokens)
	then
		return true
	end

const ap = if an >= 22 then 30 else 40
	ak.Range = ap

ak.Origin = am
	ak.XFlame = true

if not ab.EnabledTasks.precise then
		return true
	end

if not next(ae) then
		ab.EnabledTasks.preciseavoid = nil
		ab.EnabledTasks.precisemaintain = nil
		ab.EnabledTasks.precise = nil
		return false
	end

const aq = ac.Humanoid.WalkSpeed
	const ar = ac.Root.Position

local as
	local at, au

for av, aw in ae do
		if aw.Field ~= al then
			continue
		end

const ax = aw.Position
		const ay = ax.X - am.X
		const az = ax.Z - am.Z
		const aA = ay * ay + az * az

const aB = Vector3.new(ax.X - ar.X, 0, ax.Z - ar.Z).Magnitude

if aw.End - os.clock() - 0.5 < aB / aq then
			continue
		end

if
			au and aA >= au
			or aA > ap * ap
			or ak.Avoid and ag(ak.Avoid, ar, ax)
		then
			continue
		end

as = av
		at = ax
		au = aA
	end

if not at or not ah(at, 6, ae, as, nil, true) then
		return true
	end

aj(function()
		return not ak.Cancelled and not ak.Cancelled2 and as ~= nil and ae[as] ~= nil
	end, 4)

return true
end, true, { "Avoid", "Loot", "Range", "Origin" })
return nil
end a.cC=function()local ab=a.cache.cC if not ab then ab={c=aa()}a.cache.cC=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.d()
.GetBuffInfo

const af = a.v().Items
const ag = af.PreciseCollected
const ah = af.PreciseGroup
const ai = af.Precise

const aj = a.cA()
const ak = a.cv()

const al = a.a()
const am = al.LocalPlayer.CoreStats
const an = am.Capacity
const ao = am.Pollen

ab.Add("preciseavoid", function(ap)
	if not next(ai) then
		ab.EnabledTasks.preciseavoid = nil
		ab.EnabledTasks.precisemaintain = nil
		ab.EnabledTasks.precise = nil
		return false
	end

const aq = ac.FieldName
	if not aq then return false end

const ar = ad.convert_precise_stand
		and ao.Value / an.Value * 100 >= ad.convert_precise_stand_at

if not ad.precise and not ar then
		return true
	end

const as, at = ae"Precision"

local au = if ad.scorching then ae"Scorching Star Aura"else nil

if au then
		local av = 0
		for aw in af.PreciseMark do
			av += 1
		end

if av < 3 then
			au = false
		end
	end

const av = as
		and not au
		and ad.precise_mark
		and at == 10
		and workspace:GetServerTimeNow() - as < 30

const aw = ac.Humanoid.WalkSpeed
	const ax = ac.Root.Position

local ay, az
	local aA, aB

for aC, aD in ai do
		if aD.Touched or aD.Field ~= aq or ag[aC] then
			continue
		end

local aE = "Collect"
		if av then
			aE = nil
			local b = 0
			const c = ah[aC]

for d, e in ah do
				if c == e then
					b += 1
					const f = ai[d]

if f and not f.Mark and f.Touched then
						aE = "Collect"
					end
				end
			end

if not aE then
				if b == 3 and aD.Mark then
					aE = "Purple"
				else
					const d = ap.Avoid or {}
					ap.Avoid = d

d[aD.Position] = 8
				end
			end
		end

if aE then
			const b = aD.Position
			const c = b.X - ax.X
			const d = b.Z - ax.Z
			const e = c * c + d * d

if aD.End - os.clock() - 0.5 < math.sqrt(e) / aw then
				continue
			end

if
				aB and e >= aB
				or ap.XFlame and not aj(b, ap.Origin, ap.Range)
				or ap.Avoid and ak(ap.Avoid, ax, b)
			then
				continue
			end

ay = aC
			aA = b
			aB = e
			az = aE
		end
	end

if ay and az and aA then
		ap.Precise = {
			ID = ay,
			Action = az,
			Pos = aA,
		}
	end

return true
end, true, { "Loot" })
return nil
end a.cD=function()local ab=a.cache.cD if not ab then ab={c=aa()}a.cache.cD=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()
const ad = a.d()
.GetBuffInfo

ab.Add("precisemaintain", function(ae)
	if not ae.Precise then
		return true
	end

const af, ag = ad"Precision"	if af and ag and ag >= 10 and workspace:GetServerTimeNow() - af <= 40 then
		return true
	end

for ah, ai in ab.Fallback do
		if ai.Name == "precise" then
			ac.Task2 = ai
			return ai.FN(ae)
		end
	end

return true
end, true, { "Loot" })
return nil
end a.cE=function()local ab=a.cache.cE if not ab then ab={c=aa()}a.cache.cE=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.cw()
const ae = a.H()
const af = a.cA()
const ag = a.cv()

const function ah(ai, aj)
const ak, al = aj.X - ai.X, aj.Z - ai.Z
	return math.sqrt(ak * ak + al * al)
end

const function ai(aj, ak, al)
return ak < aj.ArriveTime and (not al or aj.EndTime - ak <= 1)
end

const function aj(ak, al, am, an)
return ak > am or (ak == am and al < an)
end

return function(
	ak,
	al,
	am,
	an,
	ao,
	ap,
	aq,
	ar
)
const as = math.sqrt(ao)

while not ak.Cancelled and not ak.Cancelled2 do
		const at = ac.Root.Position
		const au = ac.Humanoid.WalkSpeed

const av = os.clock()
		const aw = ak.Avoid
		const ax= {}

for ay, az in al do
			const aA = math.min(az.Start + an, az.End)
			if aA <= av or (ap and not af(ay, ak.Origin, ak.Range)) then
				continue
			end

if ae(ay, az, al, ay) == am then
				ax[#ax + 1] = { Pos = ay, ArriveTime = aA, EndTime = az.End }
			end
		end

table.sort(ax, function(ay, az)
			return ay.EndTime < az.EndTime
		end)

const ay = #ax
		local az, aA, aB = 0, math.huge, math.huge

const aC = table.create(ay, 1)
		const aD = table.create(ay, 0)
		local aE

for b = ay, 1, -1 do
			const c = ax[b]
			const d = c.Pos

local e = c.EndTime
			local f = 1

if au > 0 then
				for g = b + 1, ay do
					const h = ax[g]
					if h.ArriveTime <= c.EndTime then
						continue
					end

const i = 1 + aC[g]
					const j = aD[g]

if not aj(i, j, f, e) then
						continue
					end

const k = ah(d, h.Pos)
					const l = c.EndTime + k / au

if
						not ai(h, l, aq)
						or aw and ag(aw, d, h.Pos)
					then
						continue
					end

f = i
					e = j
				end
			end

aC[b] = f
			aD[b] = e

if aj(az, aA, f, e) then
				continue
			end

const g = az == f and aA == e
			const h = ah(at, d)

const i = if h < as
				then av
				elseif au > 0 then av + (h - as + 0.1) / au
				else math.huge

if
				not ai(c, i, aq)
				or (g and i >= aB)
				or aw and ag(aw, at, d)
			then
				continue
			end

aE = d
			az = f
			aA = e
			aB = i
		end

if not aE then
			return true
		end

if ar then
			ak.Priority = ar
		end

if not ad(ak, al, aE, ao, aq) then
			return false
		end
	end

return true
end
end a.cF=function()local ab=a.cache.cF if not ab then ab={c=aa()}a.cache.cF=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Shower
const ae = a.cF()

ab.Add("showers", function(af, ag)
	if not next(ad) then
		ab.EnabledTasks.showers = nil
		return true
	end

const ah = ac.FieldName
	if not ah then return false end

return ae(af, ad, ah, 1.75, 25, true, ag)
end, true, { "Loot", "NoWait" })
return nil
end a.cG=function()local ab=a.cache.cG if not ab then ab={c=aa()}a.cache.cG=ab end return ab.c end end do local function aa()a.b()

const ac = 3
const ad = (ac * 2) ^ 2
const ae = 1

const function af(ag, ah, ai)
	ag[ah][ai] = ""
	ag[ai][ah] = ""
end

const function ag(ah, ai)
const aj = if ai > ac then ai - ac else ai
	const ak = math.floor(aj / ac)
	const al = ah - (ak * ac) * 0.5
	return al, ak + 1
end

const function ah(ai, aj)
const ak, al, am = aj.X, aj.Y, aj.Z

for an, ao in ai do
		const ap = ao.X - ak
		const aq = ao.Y - al
		const ar = ao.Z - am

if ap * ap + aq * aq + ar * ar < ao.RadiusSquared then
			return true
		end
	end

return false
end

return function(ai, aj, ak)
	const al, am = ag(ai.X, aj.X)
	const an, ao = ag(ai.Z, aj.Z)
	const ap = math.floor(ai.Y - aj.Y * 0.5 + ae)

const aq= {}
	const ar= {}

const as= {}
	const at= {}

if ak then
		for au, av in ak do
			const aw = if typeof(au) == "Vector3" then au else au.Position

table.insert(at, {
				X = aw.X,
				Y = aw.Y,
				Z = aw.Z,
				RadiusSquared = av * av,
			})
		end
	end

const au = #at > 0
	local av = 1

for aw = 1, am do
		const ax = math.floor(al + ac * (aw - 1))
		const ay= {}

for az = 1, ao do
			const aA = math.floor(an + ac * (az - 1))
			const aB = Vector3.new(ax, ap, aA)

if not au or not ah(at, aB) then
				const aC = av
				av += 1

aq[aC] = aB
				ar[aC] = {}
				ay[az] = aC
			end
		end

as[aw] = ay
	end

for aw = 1, am do
		const ax = as[aw - 1]
		const ay = as[aw]
		const az = as[aw + 1]

for aA = 1, ao do

const aB = ay[aA]
			if not aB then continue end

const aC = ay[aA + 1]
			if aC then
				af(ar, aB, aC)
			end

if az then
				const aD = az[aA]
				if aD then
					af(ar, aB, aD)
				end

const aE = az[aA + 1]
				if aE then
					af(ar, aB, aE)
				end
			end

if ax then
				const aD = ax[aA + 1]
				if aD then
					af(ar, aB, aD)
				end
			end
		end
	end

const aw= {}
	local ax = 0

for ay = 1, am do
		const az = as[ay]
		const aA = ay == 1 or ay == am

for aB = 1, ao do

const aC = az[aB]
			if not aC then continue end

if not next(ar[aC]) then
				aq[aC] = nil
				ar[aC] = nil
			elseif aA or aB == 1 or aB == ao then
				ax += 1
				aw[ax] = aC
			end
		end
	end

for ay = 1, ax - 1 do
		const az = aw[ay]
		const aA = ar[az]
		const aB = aq[az]
		const aC, aD, aE = aB.X, aB.Y, aB.Z

for b = ay + 1, ax do
			const c = aw[b]

if not aA[c] then
				const d = aq[c]
				const e = d.X - aC
				const f = d.Y - aD
				const g = d.Z - aE

if e * e + f * f + g * g < ad then
					af(ar, az, c)
				end
			end
		end
	end

return aq, ar
end
end a.cH=function()local ab=a.cache.cH if not ab then ab={c=aa()}a.cache.cH=ab end return ab.c end end do local function aa()a.b()

const ac = a.cH()

local ad

const function ae(af, ag, ah, ai)
if af.FieldPosition ~= ag or af.FieldSize ~= ah then
		return false
	end

local aj = 0

if ai then
		for ak, al in ai do
			aj += 1

if
				af.Avoid[ak] ~= al
				or typeof(ak) ~= "Vector3" and af.Positions[ak] ~= ak.Position
			then
				return false
			end
		end
	end

return aj == af.AvoidCount
end

return function(af, ag, ah)
const ai = ad
	if ai and ae(ai, af, ag, ah) then
		return ai
	end

const aj= {}
	local ak = 0

if ah then
		for al in ah do
			ak += 1
			if typeof(al) ~= "Vector3" then
				aj[al] = al.Position
			end
		end
	end

const al, am = ac(af, ag, ah)
	const an = {}

for ao in al do
		table.insert(an, ao)
	end

const ao= {
		FieldPosition = af,
		FieldSize = ag,
		Avoid = if ah then table.clone(ah) else {},
		Positions = aj,
		AvoidCount = ak,
		Waypoints = al,
		Connections = am,
		PointIds = an,
	}

ad = ao
	return ao
end
end a.cI=function()local ab=a.cache.cI if not ab then ab={c=aa()}a.cache.cI=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.bY().FarmParticle
const af = a.cv()

const ag = a.v().Items
const ah = ag.Precise
const ai = ag.PreciseCollected

const aj = a.cI()
const ak = a.bX().GetPath
const al = a.d()
.GetBuffInfo

const am = a.a()
const an = am.RunService
const ao = am.WaitWhile

const ap = am.LocalPlayer.CoreStats
const aq = ap.Capacity
const ar = ap.Pollen

ab.Add("precise", function(as)
	const at = as.Precise
	if not at then
		return true
	end

local au = ad.convert_precise_stand
		and ar.Value / aq.Value * 100 >= ad.convert_precise_stand_at

local av = at.ID
	local aw = at.Pos

if at.Action == "Purple" then
		const ax = ac.FieldPosition
		const ay = ac.FieldSize

if not ax or not ay then
			return true
		end

const az = aj(ax, ay, as.Avoid)
		const aA = ak(ac.Root.Position, aw, nil, nil, az.Waypoints, az.Connections)

if as.Cancelled or as.Cancelled2 then
			return false
		elseif not aA then
			const aB = ac.Console			aB.Warn"No path to precise found"

ai[av] = true
			return false
		else
			for aB, aC in ipairs(aA) do
				if not ae(aC.Position, 4, ah, av) then
					return false
				end
			end

au = ad.convert_precise_stand
				and ar.Value / aq.Value * 100 >= ad.convert_precise_stand_at

ai[av] = true

if au or ad.convert_precise_stand and not al"Scorching Star Aura"then
				as.Priority = ab.Priorities.preciseavoid
				const aB = os.clock() + 4

while not as.Cancelled and not as.Cancelled2 and ah[av] and os.clock() < aB do
					an.Heartbeat:Wait()
				end
			end

return true
		end
	elseif au then

const ax = ac.FieldName
		if not ax then return false end

const ay = ac.Root
		const az = ac.Humanoid.WalkSpeed
		const aA = os.clock() + 4

while aw and os.clock() < aA and an.Heartbeat:Wait() do
			if not ae(aw, 6, ah, av, nil, true) then
				return false
			end

local aB, aC = 0, 0
			local aD, aE, b

for c, d in ah do
				aC += 1

if
					not d.Touched
					and d.Field == ax
					and not ai[c]
					and not (as.Avoid and af(as.Avoid, ay.Position, d.Position))
				then
					const e = d.Position.X - ay.Position.X
					const f = d.Position.Z - ay.Position.Z
					const g = e * e + f * f

if d.End - os.clock() - 0.5 < math.sqrt(g) / az then
						continue
					end

aB += 1
					if not b or g < b then
						aE = d.Position
						b = g
						aD = c
					end
				end
			end

if aC > 2 and aB == 0 then
				as.Priority = ab.Priorities.preciseavoid

ao(function()
					return not as.Cancelled and not as.Cancelled2 and av ~= nil and ah[av] ~= nil
				end, 4)

return true
			else
				aw = aE
				av = aD
			end
		end
	elseif not ae(aw, 6, ah, av, nil, true) then
		return true
	end

return true
end, true, { "Loot" })
return nil
end a.cJ=function()local ab=a.cache.cJ if not ab then ab={c=aa()}a.cache.cJ=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = ad.DupedSmiley

const af = a.h()
const ag = a.aC()
const ah = a.P()

const ai = a.bY().FarmParticle
const aj = a.d()
.GetBuffInfo

const ak = a.H()
const al = a.cA()
const am = a.cv()

const an = a.a()
const ao = an.RunService
const ap = an.WaitWhile

const aq = {
	scorching = "Scorching Star Aura",
	inspire = "Inspire",
	focus = "Focus",
	red = "Red Boost",
	blue = "Blue Boost",
}

ab.Add("dupedsmiley", function(ar)
	if not next(ae) then
		ab.EnabledTasks.dupedsmiley = nil
		return false
	end

const as = ac.FieldName
	if not as then return false end

local at = true
	if af.State.smiley then
		for au, av in ag do
			const aw = av.value
			if not af.Values[`smiley_{aw}`] then
				continue
			end

if aw == "morph" then
				for ax in ah do
					if aj(ax) then
						at = false
						break
					end
				end

if not at then
					break
				end
			elseif aw == "love" and not aj"Baby Love"then
				at = false
				break
			elseif aq[aw] then
				const ax = af.Values[`smiley_{aw}_min`]
				if type(ax) ~= "number" then
					continue
				end
local ay, az =aj(aq[aw])
				if not az or az < ax then
					at = false
					break
				end
			elseif aw == "duped" then
				local ax = 0

for ay, az in { ad.DupedBear, ad.DupedSmiley, ad.DupedTokens } do
					for aA in az do
						ax += 1
					end
				end

if ax < af.State.smiley_duped_min then
					at = false
					break
				end
			elseif aw == "marks" then
				local ax = 0

for ay in ad.Mark do
					ax += 1
				end

if ax < af.State.smiley_marks_min then
					at = false
					break
				end
			end
		end
	end

const au = ac.Root.Position

local av
	local aw, ax

for ay, az in ae do
		if not at and az.End - os.clock() > 6 then
			continue
		end

const aA = az.Position
		if ak(aA, az, ae, ay) ~= as then
			continue
		end

const aB = aA.X - au.X
		const aC = aA.Z - au.Z
		const aD = aB * aB + aC * aC

if
			ax and aD >= ax
			or ar.XFlame and not al(aA, ar.Origin, ar.Range)
			or ar.Avoid and am(ar.Avoid, au, aA)
		then
			continue
		end

av = ay
		aw = az
		ax = aD
	end

if not aw then
		return true
	end

if not ai(aw.Position, 4, ae, av) then
		return false
	end

ap(function()
		return not ar.Cancelled
			and not ar.Cancelled2
			and aw ~= nil
			and not aw.ChargeStart
			and av ~= nil
			and ae[av] ~= nil
	end, 1.5)

while
		not ar.Cancelled
		and not ar.Cancelled2
		and aw.ChargeStart
		and os.clock() - aw.ChargeStart < 1
	do
		ao.Heartbeat:Wait()
	end

return not ar.Cancelled and not ar.Cancelled2
end, true, { "Loot" })
return nil
end a.cK=function()local ab=a.cache.cK if not ab then ab={c=aa()}a.cache.cK=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.w()
.State.Tasks

const af = a.v().Items.DupedBear
const ag = a.P()

const ah = a.bY().FarmParticle
const ai = a.d()
.GetBuffInfo

const aj = a.H()
const ak = a.cA()
const al = a.cv()

const am = a.a()
const an = am.RunService
const ao = am.WaitWhile

const ap = {}
for aq, ar in ag do
	ap[ar] = aq
end

ab.Add("dupedbear", function(aq)
	if not next(af) then
		ab.EnabledTasks.dupedbear = nil
		return false
	end

if not ad.duped_tokens and not ae.DupedTokens then
		return true
	end

const ar = ac.FieldName
	if not ar then return false end

const as = ac.Root.Position

local at
	local au, av

for aw, ax in af do
		if ax.End - os.clock() > 6 and ai(ap[ax.Icon]) then
			continue
		end

const ay = ax.Position
		if aj(ay, ax, af, aw) ~= ar then
			continue
		end

const az = ay.X - as.X
		const aA = ay.Z - as.Z
		const aB = az * az + aA * aA

if
			av and aB >= av
			or aq.XFlame and not ak(ay, aq.Origin, aq.Range)
			or aq.Avoid and al(aq.Avoid, as, ay)
		then
			continue
		end

at = aw
		au = ax
		av = aB
	end

if not au then
		return true
	end

if not ah(au.Position, 4, af, at) then
		return false
	end

ao(function()
		return not aq.Cancelled
			and not aq.Cancelled2
			and au ~= nil
			and not au.ChargeStart
			and at ~= nil
			and af[at] ~= nil
	end, 1.5)

while
		not aq.Cancelled
		and not aq.Cancelled2
		and au.ChargeStart
		and os.clock() - au.ChargeStart < 1
	do
		an.Heartbeat:Wait()
	end

return true
end, true, { "Loot" })
return nil
end a.cL=function()local ab=a.cache.cL if not ab then ab={c=aa()}a.cache.cL=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.h().Values
const ad = a.f()

const ae = a.w()
.State.Tasks
const af = a.v().Items.Field
const ag = a.bY().FarmParticle

const ah = a.cA()
const ai = a.cv()

ab.Add("petals", function(aj)
	const ak = ae.Petals
	if not ac.petals and not ak then
		return true
	end

const al = ad.FieldName
	const am = if al then af[al] else nil
	const an = if am then am.Petal else nil

if not an then
		return false
	end

const ao = ad.Root
	const ap = ao.Position

local aq
	local ar, as
	local at = -1
	for au, av in an do
		const aw = if av.Color then string.lower(av.Color) else nil
		if aw and not ak and not ac[`petals_{aw}`] then
			continue
		end

const ax = if aw then ac[`petals_{aw}_prio`] else nil
		const ay = if type(ax) == "number" then ax else 0

const az = au.X - ap.X
		const aA = au.Z - ap.Z
		const aB = az * az + aA * aA

if
			ay < at
			or (ay == at and as and aB >= as)
			or not ah(au, aj.Origin, aj.Range)
			or aj.Avoid and ai(aj.Avoid, ap, au)
		then
			continue
		end

aq = au
		ar = au
		at = ay
		as = aB
	end

return if ar and aq then ag(ar, 5, an, aq, true) else true
end, true, { "Loot" })
return nil
end a.cM=function()local ab=a.cache.cM if not ab then ab={c=aa()}a.cache.cM=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.w()
.State.Tasks
const ae = a.v().Items.DupedTokens
const af = a.aq()

const ag = a.bY().FarmParticle
const ah = a.h().State

const ai = a.H()
const aj = a.cA()
const ak = a.cv()

const al = a.a()
const am = al.RunService
const an = al.WaitWhile

const ao= {}
for ap, aq in af do
	ao[aq.Icon] = aq.Name
end

ab.Add("dupedtokens", function(ap)
	if not next(ae) then
		ab.EnabledTasks.dupedtokens = nil
		return true
	end

if not ah.duped_tokens and not ad.DupedTokens then
		return true
	end

const aq = ac.FieldName
	if not aq then return false end

const ar = ac.Root.Position

local as
	local at, au

for av, aw in ae do
		if not ad.DupedTokens then
			const ax = if aw.IconId then ao[aw.IconId] else nil
			if not ax or not ah.duped_tokens_wl[ax] then
				ae[av] = nil
				continue
			end
		end

const ax = aw.Position
		if ai(ax, aw, ae, av) ~= aq then
			continue
		end

const ay = ax.X - ar.X
		const az = ax.Z - ar.Z
		const aA = ay * ay + az * az

if
			au and aA >= au
			or ap.XFlame and not aj(ax, ap.Origin, ap.Range)
			or ap.Avoid and ak(ap.Avoid, ar, ax)
		then
			continue
		end

as = av
		at = aw
		au = aA
	end

if not at then
		return true
	end

if not ag(at.Position, 4, ae, as) then
		return false
	end

an(function()
		return not ap.Cancelled
			and not ap.Cancelled2
			and at ~= nil
			and not at.ChargeStart
			and as ~= nil
			and ae[as] ~= nil
	end, 1.5)

while
		not ap.Cancelled
		and not ap.Cancelled2
		and at.ChargeStart
		and os.clock() - at.ChargeStart < 1
	do
		am.Heartbeat:Wait()
	end

return true
end, true, { "Loot" })
return nil
end a.cN=function()local ab=a.cache.cN if not ab then ab={c=aa()}a.cache.cN=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items.Coconut

const af = a.cF()

const ag = a.a()
const ah = ag.LocalPlayer.CoreStats
const ai = ah.Capacity
const aj = ah.Pollen

ab.Add("coconuts", function(ak)
	if not next(ae) then
		ab.EnabledTasks.coconuts = nil
		return false
	end

const al = ac.FieldName
	if not al then return false end

const am = ad.convert_coconut_stand
		and aj.Value / ai.Value * 100 >= ad.convert_coconut_stand_at

if not am and not ad.coconuts then
		return true
	end

return af(
		ak,
		ae,
		al,
		2.5,
		64,
		ak.XFlame == true,
		nil,
		if am then ab.Priorities.preciseavoid else nil
	)
end, true, { "Loot", "NoWait" })
return nil
end a.cO=function()local ab=a.cache.cO if not ab then ab={c=aa()}a.cache.cO=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Lob
const ae = a.aL()

const af = a.a()
.WaitWhile
const ag = a.bY().FarmParticle
const ah = a.h().Values

const ai = a.H()
const aj = a.cA()
const ak = a.cv()

const al= {}
for am, an in ae do
	al[an.Icon] = an.Name:gsub(" ", "_"):lower()
end

ab.Add("lobs", function(am)
	if not next(ad) then
		ab.EnabledTasks.lobs = nil
		return true
	end

const an = ac.FieldName
	if not an then return false end

const ao = ac.Root
	const ap = ao.Position

local aq
	local ar, as
	local at = -1
	for au, av in ad do
		const aw = if av.Icon then al[av.Icon] else nil
		if not aw or not ah[`lobs_{aw}`] then
			ad[au] = nil
			continue
		end

const ax = av.Pos

if ai(ax, av, ad, au) ~= an then
			print("Skipping lob:", aw, av.Field, "not in field:", an)
			continue
		end

const ay = ah[`lobs_{aw}_prio`]
		const az = if type(ay) == "number" then ay else 0

const aA = ax.X - ap.X
		const aB = ax.Z - ap.Z
		const aC = aA * aA + aB * aB

if
			az < at
			or (az == at and as and aC >= as)
			or not aj(ax, am.Origin, am.Range)
			or am.Avoid and ak(am.Avoid, ap, ax)
		then
			continue
		end

aq = au
		ar = ax
		at = az
		as = aC
	end

if ar and aq then
		if not ag(ar, 4, ad, aq) then
			return false
		end

af(function()
			return not am.Cancelled and not am.Cancelled2 and aq ~= nil and ad[aq] ~= nil
		end, 4)
	end

return not am.Cancelled and not am.Cancelled2
end, true, { "Loot" })
return nil
end a.cP=function()local ab=a.cache.cP if not ab then ab={c=aa()}a.cache.cP=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.bY().FarmParticle
const ae = a.cA()
const af = a.cv()

const ag = a.v().Items
const ah = ag.Field
const ai = ag.TokensIdMap

ab.Add("tokenlink", function(aj)
	const ak = ac.FieldName
	const al = if ak then ah[ak] else nil
	const am = if al then al.TokenLink else nil

if not am then
		return false
	end

const an = ac.Root
	const ao = an.Position

const ap = ac.Humanoid.WalkSpeed
	const aq = os.clock()

local ar, as
	local at

for au, av in am do
		if not aj.IgnoreHeight and math.abs(av.Y - ao.Y) > 6 then
			continue
		end

const aw = av.X - ao.X
		const ax = av.Z - ao.Z
		const ay = aw * aw + ax * ax

if
			at and ay >= at
			or aj.XFlame and not ae(av, aj.Origin, aj.Range)
			or aj.Avoid and af(aj.Avoid, ao, av)
		then
			continue
		end

const az = ai[au]
		if az and az.End - aq - 0.5 < math.sqrt(ay) / ap then
			continue
		end

ar = au
		as = av
		at = ay
	end

return if as and ar then ad(as, 4, am, ar, true) else true
end, true, { "IgnorePrio" })

ab.EnabledTasks.tokenlink = true
return nil
end a.cQ=function()local ab=a.cache.cQ if not ab then ab={c=aa()}a.cache.cQ=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.bY().FarmParticle
const ae = a.cA()
const af = a.cv()
const ag = a.d()
.GetBuffTile

const ah = a.v().Items
const ai = ah.Field
const aj = ah.TokensIdMap

ab.Add("prioritytoken", function(ak, al)
	const am = ac.FieldName
	const an = if am then ai[am] else nil

if not an then
		return false
	end

const ao = ac.Root
	const ap = ao.Position

const aq = ac.Humanoid.WalkSpeed
	const ar = os.clock()

local as
	local at, au, av

const aw = an.PriorityTokenLoot
	for ax, ay in aw do
		if not ak.IgnoreHeight and math.abs(ay.Y - ap.Y) > 6 then
			continue
		end

const az = ay.X - ap.X
		const aA = ay.Z - ap.Z
		const aB = az * az + aA * aA

if
			av and aB >= av
			or ak.XFlame and not ae(ay, ak.Origin, ak.Range)
			or ak.Avoid and af(ak.Avoid, ap, ay)
		then
			continue
		end

const aC = aj[ax]
		if aC and aC.End - ar - 0.5 < math.sqrt(aB) / aq then
			continue
		end

as = aw
		at = ax
		au = ay
		av = aB
	end

if not al then
		const ax = an.PriorityToken
		for ay, az in ax do
			if not ak.IgnoreHeight and math.abs(az.Y - ap.Y) > 6 then
				continue
			end

const aA = az.X - ap.X
			const aB = az.Z - ap.Z
			const aC = aA * aA + aB * aB

if
				av and aC >= av
				or ak.XFlame and not ae(az, ak.Origin, ak.Range)
				or ak.Avoid and af(ak.Avoid, ap, az)
			then
				continue
			end

const aD = aj[ay]
			if aD and aD.End - ar - 0.5 < math.sqrt(aC) / aq then
				continue
			end

as = ax
			at = ay
			au = az
			av = aC
		end

const ay = an.BuffToken
		local az, aA

const aB = workspace:GetServerTimeNow()
		const aC = av

for aD, aE in ay do
			const b = aE.Pos
			if not ak.IgnoreHeight and math.abs(b.Y - ap.Y) > 6 then
				continue
			end

const c = b.X - ap.X
			const d = b.Z - ap.Z
			const e = c * c + d * d

if aC and e >= aC then
				continue
			end

const f = ag(aE.Name)
			const g = if f then (f.TimerDur - (aB - f.TimerStart)) else 0
			const h = if f then (g / f.TimerDur) else 0

if
				g > 4
				or az and h > az
				or az and h == az and aA and e >= aA
				or not ae(b, ak.Origin, ak.Range)
				or ak.Avoid and af(ak.Avoid, ap, b)
			then
				continue
			end

const i = aj[aD]
			if i and i.End - ar - 0.5 < math.sqrt(e) / aq then
				continue
			end

az = h
			aA = e

as = ay
			at = aD
			au = b
			av = e
		end
	end

return if au and at then ad(au, 4, as, at, true) else true
end, true, { "IgnorePrio" })

ab.EnabledTasks.prioritytoken = true
return nil
end a.cR=function()local ab=a.cache.cR if not ab then ab={c=aa()}a.cache.cR=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Cloud
const ae = a.H()
const af = a.cA()
const ag = a.cv()

const ah = a.bY().FarmParticle
const ai = a.d()
.GetBuffInfo

const function aj()	const ak = workspace:GetServerTimeNow()
	const al = ai"Cloud Boost"

if al and ak - al < 3 then
		return true
	end

const am = ai"Cloud Boost+"
return am ~= nil and ak - am < 3
end

ab.Add("clouds", function(ak)
	if not next(ad) then
		ab.EnabledTasks.clouds = nil
		return true
	end

const al = ac.FieldName
	if not al or aj() then return true end

const am = ac.Root
	const an = am.Position

local ao
	local ap, aq

for ar, as in ad do
		const at = as.Plane.Position

if ae(at, as, ad, ar) ~= al then
			continue
		end

const au = at.X - an.X
		const av = at.Z - an.Z
		const aw = au * au + av * av

if
			aq and aw >= aq
			or not af(at, ak.Origin, ak.Range)
			or ak.Avoid and ag(ak.Avoid, an, at)
		then
			continue
		end

ao = ar
		ap = as.Plane
		aq = aw
	end

return if ap and ao then ah(ap, 8, ad, ao, nil, nil, true, true) else true
end, true, { "Loot" })
return nil
end a.cS=function()local ab=a.cache.cS if not ab then ab={c=aa()}a.cache.cS=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.w()
.State.Tasks
const ae = a.v().Items.Bloom
const af = a.h().Values

const ag = a.H()
const ah = a.cv()

const function ai(aj)	if not aj or #aj == 0 then
		return 0
	end

local ak
for al, am in aj do
		const an = string.lower(am)
		if not af[`blooms_{an}`] then
			continue
		end

const ao = af[`blooms_{an}_prio`]
		const ap = if type(ao) == "number" then ao else 1

if not ak or ap > ak then
			ak = ap
		end
	end

return ak
end

ab.Add("blooms", function(aj)
	if not next(ae) then
		ab.EnabledTasks.blooms = nil
		return true
	end

if not af.blooms and not ad.Blooms then
		return true
	end

const ak = ac.FieldName
	if not ak then return false end

const al = ac.Root
	const am = al.Position
	local an, ao
	local ap = -1

for aq, ar in ae do
		const as = ar.Position

if ag(as, ar, ae, aq) ~= ak then
			continue
		end

const at = ai(ar.Petals)
		if not at then
			continue
		end

const au = as.X - am.X
		const av = as.Z - am.Z
		const aw = au * au + av * av

if
			at < ap
			or (at == ap and ao and aw >= ao)
			or aj.Avoid and ah(aj.Avoid, am, as)
		then
			continue
		end

an = as
		ap = at
		ao = aw
	end

if an then
		aj.Origin = an
		aj.Range = 25
	end

return true
end, true, { "Avoid", "Loot", "Range", "Origin", "Passive" })
return nil
end a.cT=function()local ab=a.cache.cT if not ab then ab={c=aa()}a.cache.cT=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.H()
const ae = a.cA()
const af = a.cv()

const ag = a.v().Items.Fuzzbomb
const ah = a.bY().FarmParticle

ab.Add("fuzzbombs", function(ai)
	if not next(ag) then
		ab.EnabledTasks.fuzzbombs = nil
		return true
	end

const aj = ac.Root
	const ak = aj.Position

const al = ac.FieldName
	if not al then return false end

local am
	local an, ao

for ap, aq in ag do
		const ar = aq.Plane.Position

if ad(ar, aq, ag, ap) ~= al then
			continue
		end

const as = ar.X - ak.X
		const at = ar.Z - ak.Z
		const au = as * as + at * at

if
			ao and au >= ao
			or not ae(ar, ai.Origin, ai.Range)
			or ai.Avoid and af(ai.Avoid, ak, ar)
		then
			continue
		end

am = ap
		an = aq.Plane
		ao = au
	end

return if an and am then ah(an, 2, ag, am, true, nil, true) else true
end, true, { "Loot" })
return nil
end a.cU=function()local ab=a.cache.cU if not ab then ab={c=aa()}a.cache.cU=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Bubble
const ae = a.h().State

const af = a.bY().FarmParticle
const ag = a.d()
.GetBuffInfo

const ah = a.H()
const ai = a.cA()
const aj = a.cv()

const ak = 8.5

ab.Add("bubbles", function(al)
	if not next(ad) then
		ab.EnabledTasks.bubbles = nil
		return true
	end

const am = ac.FieldName
	if not am then return false end

if
		not ae.bubbles
		and not (ae.pop_star and (ag"Pop Star Aura"or ag"Tidal Surge"))
	then
		return true
	end

const an = ac.Root
	const ao = an.Position

const ap = ac.Humanoid.WalkSpeed
	const aq = os.clock()

local ar
	local as, at

for au, av in ad do
		const aw = av.Position

if ah(aw, av, ad, au) ~= am then
			continue
		end

const ax = aw.X - ao.X
		const ay = aw.Z - ao.Z
		const az = ax * ax + ay * ay

if
			at and az >= at
			or av.End - aq < (math.sqrt(az) - ak) / ap
			or not ai(aw, al.Origin, al.Range)
			or al.Avoid and aj(al.Avoid, ao, aw)
		then
			continue
		end

ar = au
		as = aw
		at = az
	end

return if as and ar then af(as, ak, ad, ar, true) else true
end, true, { "Loot" })
return nil
end a.cV=function()local ab=a.cache.cV if not ab then ab={c=aa()}a.cache.cV=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Flame
const ae = a.h().State

const af = a.H()
const ag = a.cA()
const ah = a.cv()

const ai = a.d()
.GetBuffInfo
const aj = a.bY().FarmParticle

const ak = 15
const al = ak * ak

ab.Add("flames", function(am)
	if not next(ad) then
		ab.EnabledTasks.flames = nil
		return true
	end

const an = ac.FieldName
	const ao = ac.FieldPosition
	const ap = ac.FieldSize

if not an or not ao or not ap then
		return false
	end

const aq = if ae.flames then ai"Flame Heat"else nil
	local ar, as

if ae.scorching then
		ar, as = ai"Scorching Star Aura"	end

if
		(not aq or workspace:GetServerTimeNow() - aq <= 4)
		and (not as or ae.scorching_score ~= 0 and as >= ae.scorching_score)
	then
		return true
	end

const at = {}

for au, av in ad do

if af(au, av, ad, au) ~= an
			or not ag(au, am.Origin, am.Range)
		then
			continue
		end

at[au] = true
	end

const au = ac.Root.Position
	const av = au.Y

const aw = ap.X * 0.5
	const ax = ap.Z * 0.5

local ay = 0
	local az, aA

for aB = ao.X - aw, ao.X + aw, 3 do
		for aC = ao.Z - ax, ao.Z + ax, 3 do
			local aD = 0
			local aE = 0

for b in at do
				const c = b.X - aB
				const d = b.Z - aC
				const e = c * c + d * d

if e <= al then
					aD += 1
					aE += e
				end
			end

if
				(aD > ay or aA and aD == ay and aD > 0 and aE < aA)
				and not (am.Avoid and ah(am.Avoid, au, Vector3.new(aB, av, aC)))
			then
				aA = aE
				ay = aD
				az = Vector3.new(aB, 0, aC)
			end
		end
	end

return if az then aj(az, 5) else true
end, true, { "Loot" })
return nil
end a.cW=function()local ab=a.cache.cW if not ab then ab={c=aa()}a.cache.cW=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.H()

const af = a.v().Items
const ag = af.Balloon
const ah = af.Mark

const ai = 10
const aj = 0.25

local ak
local al = 0

const function am(an, ao)
local ap = math.huge
	const aq = an.X
	const ar = an.Z

for as, at in ao do
		const au = at.x - aq
		const av = at.z - ar
		const aw = au * au + av * av

if aw < ap then
			ap = aw
		end
	end

return ap
end

const function an(ao, ap, aq)
	const ar = ao.count + 1
	ao.count = ar
	ao.x[ar] = ap.X
	ao.z[ar] = ap.Z
	ao.r[ar] = aq
	ao.counts[ar] = 1
end

const function ao(ap)
const aq = {
		x = {},
		z = {},
		r = {},
		counts = {},
		count = 0,
	}

if ad.balloons then
		for ar, as in ag do
			const at = as.Body.Position
			if ae(at, as, ag, ar) == ap then
				an(aq, at, ai)
			end
		end
	end

if ad.marks then
		for ar, as in ah do
			const at = as.Position
			if ae(at, as, ah, ar) == ap then
				an(aq, at, as.Radius)
			end
		end
	end

return aq
end

const function ap(aq, ar, as)
const at, au, av = aq.x, aq.z, aq.r
	const aw = at[ar]
	const ax = au[ar]
	const ay = av[ar]

const az = {
		{ x = aw, z = ax, radius_sq = ay * ay },
	}

if as <= 1 then
		return az
	end

local aA = 1
	for aB = 1, aq.count do
		if aB == ar then
			continue
		end

const aC = aw - at[aB]
		const aD = ax - au[aB]
		const aE = aC * aC + aD * aD

const b = av[aB]
		const c = ay + b

if aE < c * c then
			aA += 1
			az[aA] = { x = at[aB], z = au[aB], radius_sq = b * b }
		end
	end

return az
end

const function aq(ar)
const as = ar.count
	if as == 0 then
		return nil
	end

const at = ar.x
	const au = ar.z
	const av = ar.r
	const aw = ar.counts

if as == 1 then
		const ax = av[1]
		return { { x = at[1], z = au[1], radius_sq = ax * ax } }
	end

local ax = 0
	local ay = 1
	local az = 0

for aA = 1, as do
		const aB = at[aA]
		const aC = au[aA]
		const aD = av[aA]
		local aE = aw[aA]

for b = aA + 1, as do
			const c = aB - at[b]
			const d = aC - au[b]
			const e = c * c + d * d
			const f = aD + av[b]

if e < f * f then
				aE += 1
				aw[b] += 1
			end
		end

aw[aA] = aE

if aE > ax then
			ax = aE
			ay = aA
			az = 1
		elseif aE == ax then
			az += 1
		end
	end

if az == 1 then
		return ap(ar, ay, ax)
	end

const aA = ac.Root.Position
	local aB = math.huge
	local aC

for aD = 1, as do
		if aw[aD] ~= ax then
			continue
		end

const aE = ap(ar, aD, ax)
		const b = am(aA, aE)

if not aC or b < aB then
			aB = b
			aC = aE
		end
	end

return aC
end

const function ar(as)
if not ak then
		return true
	end

const at = as.X
	const au = as.Z

for av, aw in ak do
		const ax = at - aw.x
		const ay = au - aw.z

if ax * ax + ay * ay < aw.radius_sq then
			return true
		end
	end

return false
end

ab.Add("overlap", function()
const as = os.clock()
	if as < al then
		return true
	end

al = as + aj
	const at = ac.FieldName

if not at then
		return false
	end

ak = aq(ao(at))
	return true
end, true, { "Loot" })

return ar
end a.cX=function()local ab=a.cache.cX if not ab then ab={c=aa()}a.cache.cX=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.h().State
const af = a.cX()
const ag = a.cA()
const ah = a.bY().FarmParticle
const ai = a.cv()

const aj = a.v().Items
const ak = aj.Field
const al = aj.TokensIdMap

const function am(
	an,
	ao,
	ap,
	aq,
	ar,
	as
)
local at
local au, av

if an.Loot2 or not an.Loot and ae.honey_tokens then
		const aw = ao.TreatToken
		for ax, ay in aw do
			if not an.IgnoreHeight and math.abs(ay.Y - aq.Y) > 6 then
				continue
			end

const az = ay.X - aq.X
			const aA = ay.Z - aq.Z
			const aB = az * az + aA * aA

if
				ap and aB >= ap
				or not ag(ay, an.Origin, an.Range)
				or an.Avoid and ai(an.Avoid, aq, ay)
			then
				continue
			end

if
				an.Loot
				or an.Avoid
				or not ae.balloons and not ae.marks
				or af(ay)
			then
				const aC = al[ax]
				if aC and aC.End - as - 0.5 < math.sqrt(aB) / ar then
					continue
				end

at = aw
				au = ax
				av = ay
				ap = aB
			end
		end
	end

const aw = ao.BuffToken
	for ax, ay in aw do
		const az = ay.Pos
		if not an.IgnoreHeight and math.abs(az.Y - aq.Y) > 6 then
			continue
		end

const aA = az.X - aq.X
		const aB = az.Z - aq.Z
		const aC = aA * aA + aB * aB

if
			ap and aC >= ap
			or not ag(az, an.Origin, an.Range)
			or an.Avoid and ai(an.Avoid, aq, az)
		then
			continue
		end

if an.Loot or an.Avoid or not ae.balloons and not ae.marks or af(az) then
			const aD = al[ax]
			if aD and aD.End - as - 0.5 < math.sqrt(aC) / ar then
				continue
			end

at = aw
			au = ax
			av = az
			ap = aC
		end
	end

const ax = ao.Token
	for ay, az in ax do
		if not an.IgnoreHeight and math.abs(az.Y - aq.Y) > 6 then
			continue
		end

const aA = az.X - aq.X
		const aB = az.Z - aq.Z
		const aC = aA * aA + aB * aB

if
			ap and aC >= ap
			or not ag(az, an.Origin, an.Range)
			or an.Avoid and ai(an.Avoid, aq, az)
		then
			continue
		end

if an.Loot or an.Avoid or not ae.balloons and not ae.marks or af(az) then
			const aD = al[ay]
			if aD and aD.End - as - 0.5 < math.sqrt(aC) / ar then
				continue
			end

at = ax
			au = ay
			av = az
			ap = aC
		end
	end

if an.IgnorePrio then
		for ay, az in { ao.PriorityToken, ao.PriorityTokenLoot, ao.TokenLink } do
			for aA, aB in az do
				if not an.IgnoreHeight and math.abs(aB.Y - aq.Y) > 6 then
					continue
				end

const aC = aB.X - aq.X
				const aD = aB.Z - aq.Z
				const aE = aC * aC + aD * aD

if
					ap and aE >= ap
					or not ag(aB, an.Origin, an.Range)
					or an.Avoid and ai(an.Avoid, aq, aB)
				then
					continue
				end

const b = al[aA]
				if b and b.End - as - 0.5 < math.sqrt(aE) / ar then
					continue
				end

at = az
				au = aA
				av = aB
				ap = aE
			end
		end
	end

return at, au, av, ap
end

ac.Add("token", function(an)
	const ao = ad.Root
	const ap = ao.Position

const aq = ad.Humanoid.WalkSpeed
	const ar = os.clock()

local as
	local at, au, av

if an.IgnoreField then
		for aw, ax in ak do
			const ay, az, aA, aB = am(an, ax, av, ap, aq, ar)

if aA then
				as, at, au, av = ay, az, aA, aB
			end
		end
	else
		const aw = ad.FieldName
		const ax = if aw then ak[aw] else nil

if not ax then
			return false
		end

as, at, au, av = am(an, ax, av, ap, aq, ar)
	end

return if au and at then ah(au, 4, as, at, true) else true
end, true)

ac.EnabledTasks.token = true
return nil
end a.cY=function()local ab=a.cache.cY if not ab then ab={c=aa()}a.cache.cY=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Leaves
const ae = a.h().State

const af = a.bY().FarmParticle
const ag = a.a()
.RunService

const ah = a.cX()
const ai = a.cA()

const aj = a.H()
const ak = a.cv()

ab.Add("leaves", function(al)
	if not next(ad) then
		ab.EnabledTasks.leaves = nil
		return true
	end

const am = ac.FieldName
	if not am then return false end

const an = ac.Root
	const ao = an.Position

local ap
	local aq, ar

for as, at in ad do
		const au = as.Position

if aj(au, at, ad, as) ~= am then
			continue
		end

const av = au.X - ao.X
		const aw = au.Z - ao.Z
		const ax = av * av + aw * aw

if
			ar and ax >= ar
			or not ai(au, al.Origin, al.Range)
			or al.Avoid and ak(al.Avoid, ao, au)
		then
			continue
		end

if al.Loot or al.Avoid or not ae.balloons and not ae.marks or ah(au) then
			ap = as
			aq = au
			ar = ax
		end
	end

if not aq then
		return true
	end

if not af(aq, 4, ad, ap) then
		return false
	end

while not al.Cancelled and not al.Cancelled2 and ap and ad[ap] do
		ag.Heartbeat:Wait()
	end

return true
end, true, { "Loot" })
return nil
end a.cZ=function()local ab=a.cache.cZ if not ab then ab={c=aa()}a.cache.cZ=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.cX()
const ae = a.cA()
const af = a.a()
.WaitWhile

const ag = a.cI()
const ah = a.bX().GetPath
const ai = a.bY().FarmParticle

const aj = a.h().State
const ak = 100

ab.Add("flower", function(al)
	const am = ac.FieldName
	const an = ac.FieldPosition
	const ao = ac.FieldSize

if not am or not an or not ao then
		return false
	end

const ap = ac.Root.Position
	const aq, ar = ao.X, ao.Z

if al.Avoid then
		const as = ag(an, ao, al.Avoid)
		const at = as.PointIds
		const au = #at

if au > 0 then
			for av = 1, ak do
				const aw = as.Waypoints[at[math.random(1, au)] ]
				const ax = aw.X - ap.X
				const ay = aw.Z - ap.Z
				const az = ax * ax + ay * ay

if az < 36 or not ae(aw, al.Origin, al.Range) then
					continue
				end

const aA = ah(ap, aw, nil, nil, as.Waypoints, as.Connections)

if al.Cancelled or al.Cancelled2 then
					return false
				end

if not aA then
					continue
				end

for aB, aC in aA do
					if not ai(aC.Position, 4) then
						return false
					end
				end

return true
			end
		end
	else
		const as = if al.Origin then al.Range else nil
		const at = if as then as * as else math.huge

const au = if as then al.Origin or ap else ap
		const av = not al.Loot and (aj.balloons or aj.marks)
		const aw, ax = aq / 2, ar / 2

for ay = 1, ak do
			const az = an.X + math.random(-aw, aw)
			const aA = an.Z + math.random(-ax, ax)

const aB = az - au.X
			const aC = aA - au.Z
			const aD = aB * aB + aC * aC

if aD > 36 and aD < at then
				const aE = Vector3.new(az, 0, aA)
				if not av or ad(aE) then
					return ai(aE, 4)
				end
			end
		end
	end

al.Priority = ab.Priorities.preciseavoid
	af(function()
		return not al.Cancelled and not al.Cancelled2
	end, 0.25)

return true
end, true, { "IgnoreFlower" })

ab.EnabledTasks.flower = true
return nil
end a.c_=function()local ab=a.cache.c_ if not ab then ab={c=aa()}a.cache.c_=ab end return ab.c end end do local function aa()a.b7()
a.b8()
a.b9()
a.ca()
a.y()a.cc()
a.cd()
a.ce()
a.cg()
a.ch()
a.cj()
a.ck()
a.cm()
a.cn()
a.co()
a.cq()
a.cr()
a.cs()
a.ct()
a.cu()
a.cx()
a.cy()
a.cz()
a.cB()
a.cC()
a.cD()
a.cE()
a.cG()
a.cJ()
a.cK()
a.cL()
a.cM()
a.cN()
a.cO()
a.cP()
a.cQ()
a.cR()
a.cS()
a.cT()
a.cU()
a.cV()
a.cW()
a.cX()
a.cY()
a.cZ()
a.c_()

return true
end a.c0=function()local ab=a.cache.c0 if not ab then ab={c=aa()}a.cache.c0=ab end return ab.c end end end

while not game:IsLoaded() do
	task.wait()
end

const aa = a.a()
const ab = aa.LocalPlayer

aa.WaitWhile(function()
	const ac = ab.PlayerGui:FindFirstChild"LoadingScreenGui"
const ad = if ac then ac:FindFirstChild"LoadingMessage"else nil
	return not ad or ad:IsA"GuiObject"and ad.Visible
end, 10)

if _G.loading then return end
_G.loading = true

if not a.z()() then
	return
end

const ac = a.aT()
a.i()
.Load()

const ad = a.a3()
const ae = a.h()ae.GenerateDefaults(ad)
ae.GenerateDefaults(a.aR()
.Schemas)
a.ac()
.LoadPlayerConfig(a.ad()
.LoadConfig)

const af = a.a4()
const ag = a.bC()(af)
ag:Load(ad)
ac(ag)
_G.loading = nil

const ah = a.bZ()
ah()
a.b6()
a.c0()
a.cb().Start()
