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
end a.A=function()local c=a.cache.A if not c then c={c=b()}a.cache.A=c end return c.c end end do local function b()
const c = a.h()
const d = a.f()
const e = a.A().GetUrl

const function f(g, h)
	const i = d.Notify
if setclipboard then
		setclipboard(h)
		i(g, "Copied " .. h)
	else
		i(g, h)
	end
end

c.OnChange("discord_copy", function()
	f("Discord", "discord.gg/KevBAZ3SE9")
end)

c.OnChange("dashboard_copy", function()
	f("Dashboard", e("", "dashboard"))
end)

return nil
end a.B=function()local c=a.cache.B if not c then c={c=b()}a.cache.B=c end return c.c end end do local function b()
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
end a.C=function()local c=a.cache.C if not c then c={c=b()}a.cache.C=c end return c.c end end do local function b()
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
end a.D=function()local c=a.cache.D if not c then c={c=b()}a.cache.D=c end return c.c end end do local function b()
const c = a.f()
const d = a.D().Stopped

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
end a.E=function()local c=a.cache.E if not c then c={c=b()}a.cache.E=c end return c.c end end do local function b()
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
end a.F=function()local c=a.cache.F if not c then c={c=b()}a.cache.F=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = a.h().State
const f = a.C()

const g = a.a()
const h = g.RunService
const i = g.UserInputService

const j = a.E().ShiftLock
const k = a.d()
.GetBuffInfo
const l = a.F()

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
end a.G=function()local c=a.cache.G if not c then c={c=b()}a.cache.G=c end return c.c end end do local function b()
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
end a.H=function()local c=a.cache.H if not c then c={c=b()}a.cache.H=c end return c.c end end do local function b()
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
end a.I=function()local c=a.cache.I if not c then c={c=b()}a.cache.I=c end return c.c end end do local function b()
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
end a.J=function()local c=a.cache.J if not c then c={c=b()}a.cache.J=c end return c.c end end do local function b()a.b()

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
end a.K=function()local c=a.cache.K if not c then c={c=b()}a.cache.K=c end return c.c end end do local function b()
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
end a.L=function()local c=a.cache.L if not c then c={c=b()}a.cache.L=c end return c.c end end do local function b()a.b()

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
end a.M=function()local c=a.cache.M if not c then c={c=b()}a.cache.M=c end return c.c end end do local function b()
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
end a.N=function()local c=a.cache.N if not c then c={c=b()}a.cache.N=c end return c.c end end do local function b()a.b()

const d = a.g()
const e = a.h().State
const f = a.N()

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
end a.O=function()local c=a.cache.O if not c then c={c=b()}a.cache.O=c end return c.c end end do local function b()a.b()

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
end a.P=function()local c=a.cache.P if not c then c={c=b()}a.cache.P=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = d.OnChange
const f = d.State

const g = a.f()
const h = g.Context

const i = a.g()
const j = i.EnabledTasks

const k = a.G()
const l = a.H()
const m = a.I()
const n = a.J()
const o = a.K()
const p = a.L()

const q = a.M()
const r = a.O()
const s = a.P()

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
end a.Q=function()local c=a.cache.Q if not c then c={c=b()}a.cache.Q=c end return c.c end end do local function b()
return true
end a.R=function()local c=a.cache.R if not c then c={c=b()}a.cache.R=c end return c.c end end do local function b()
return true
end a.S=function()local c=a.cache.S if not c then c={c=b()}a.cache.S=c end return c.c end end do local function b()
return true
end a.T=function()local c=a.cache.T if not c then c={c=b()}a.cache.T=c end return c.c end end do local function b()
return true
end a.U=function()local c=a.cache.U if not c then c={c=b()}a.cache.U=c end return c.c end end do local function b()
return true
end a.V=function()local c=a.cache.V if not c then c={c=b()}a.cache.V=c end return c.c end end do local function b()
const c = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
const d = "rbxassetid://10734950309"
const e = "rbxassetid://10709812485"

local f = Color3.fromRGB(110, 110, 110)
const g = f

const h = Color3.fromRGB(12, 12, 12)
const i = Color3.fromRGB(28, 28, 28)
const j = Color3.fromRGB(6, 6, 6)
const k = Color3.fromRGB(33, 33, 33)
const l = Color3.fromRGB(24, 24, 24)
const m = Color3.fromRGB(31, 31, 31)
const n = Color3.fromRGB(51, 51, 51)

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
	Muted = Color3.fromRGB(178, 178, 178),
	Text = Color3.fromRGB(224, 224, 224),
	AddCorner = o,
	AddListLayout = q,
	AddPadding = r,
	CenteredPosition = s,

Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	LayoutTween = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
}
end a.W=function()local c=a.cache.W if not c then c={c=b()}a.cache.W=c end return c.c end end do local function b()
const c

= {}

return c
end a.X=function()local c=a.cache.X if not c then c={c=b()}a.cache.X=c end return c.c end end do local function b()
const c = a.h().State
const d = a.X()

const e = a.C()
const f = a.i()
.FieldNames

const g = a.A()const h = g.Req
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
end a.Y=function()local c=a.cache.Y if not c then c={c=b()}a.cache.Y=c end return c.c end end do local function b()a.b()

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
end a.Z=function()local c=a.cache.Z if not c then c={c=b()}a.cache.Z=c end return c.c end end do local function b()
const c = a.W()
const d = a.h().OnChange
const e = a.e()

const f = a.a()
const g = f.Players
const h = f.LocalPlayer
const i = f.RunService
const j = f.Lighting

const k = a.d()
const l = a.Y()
const m = a.Z()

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
end a._=function()local c=a.cache._ if not c then c={c=b()}a.cache._=c end return c.c end end do local function b()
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
end a.aa=function()local c=a.cache.aa if not c then c={c=b()}a.cache.aa=c end return c.c end end do local function b()
const c = a.f()
const d = a.h()

const e = a.aa()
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
end a.ab=function()local c=a.cache.ab if not c then c={c=b()}a.cache.ab=c end return c.c end end do local function b()
const c = a.f()
const d = a.h()
const e = d.GetUpdateEvent
const f = d.OnChange

const g = a.aa()
const h = a.ab()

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
end a.ac=function()local c=a.cache.ac if not c then c={c=b()}a.cache.ac=c end return c.c end end do local function b()
const c = a.h()
const d = a.a()
const e = a.W()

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
end a.ad=function()local c=a.cache.ad if not c then c={c=b()}a.cache.ad=c end return c.c end end do local function b()
const c = a.W()
const d = c.AddCorner

const e = a.a()
const f = a.ad()
const g = e.RunService.PreRender

local h

const function i()
	if h then
		return h:Clone()
	end

const j = (Instance.new"Frame")
j.Name = "Bar"
	j.Active = true
	j.BorderSizePixel = 0
	j.ClipsDescendants = true
	const k = d(j, 4)
	k.BottomLeftRadius = UDim.new(0, 0)
	k.BottomRightRadius = UDim.new(0, 0)
	j.Size = UDim2.new(1, 0, 0, 25)

const l = Instance.new"TextLabel"
l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Position = UDim2.fromOffset(10, -1.5)
	l.Size = UDim2.new(1, -45, 1, 0)
	l.Parent = j

const m = Instance.new"ImageButton"
m.BackgroundTransparency = 1
	m.Image = c.Indicator
	m.Rotation = 90
	m.Position = UDim2.new(1, -25, 0, 2.5)
	m.Size = UDim2.fromOffset(20, 20)
	m.Parent = j

h = j
	return j:Clone()
end

return function(j, k, l)
	const m = i()
	m.BackgroundColor3 = c.TabsBackColor

const n = m.TextLabel
	n.Text = k

do
		const o = Instance.new"UIDragDetector"
o.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		o.Parent = m

local p
local q
local r

const function s(t)
if p and q then
				const u = t - p
				return q + UDim2.fromOffset(u.X, u.Y)
			end
			return nil
		end

const function t()
			if r then
				j.Position = r
				r = nil
			end
		end

o.DragStart:Connect(function(u)
			p = u
			q = j.Position
			r = nil
		end)

o.DragContinue:Connect(function(u)
			const v = r ~= nil
			r = s(u)

if r and not v then
				g:Once(t)
			end
		end)

o.DragEnd:Connect(function(u)
			r = s(u)
			t()

p = nil
			q = nil
		end)
	end

local o = false
	const p = m.UICorner
	const q = m.ImageButton

const function r(s)

if o == s then return end
		o = s

f.Play(q, c.Tween16, {
			Rotation = if o then 180 else 90,
		})

p.BottomLeftRadius = UDim.new(0, if o then 4 else 0)
		p.BottomRightRadius = UDim.new(0, if o then 4 else 0)
		l(o)
	end

q.Activated:Connect(function()
		r(not o)
	end)

m.Parent = j
	return m, r
end
end a.ae=function()local c=a.cache.ae if not c then c={c=b()}a.cache.ae=c end return c.c end end do local function b()
const c = a.ad()
const d = a.ae()
const e = a.W()

const function f(g, h, i)
const j = math.max(120, g.X - 16)
	const k = math.max(120, g.Y - 16)
	const l = math.min(h.X, j)
	const m = math.min(h.Y, k)

return Vector2.new(
		math.clamp(i.X, l, j),
		math.clamp(i.Y, m, k)
	)
end

return function(
	g,
	h,
	i,
	j,
	k,
	l
)
	local m = f(i.AbsoluteSize, k, j)
	local n = false
	const o = if l and l.HeaderHeight then l.HeaderHeight else 25

const function p()
return UDim2.fromOffset(m.X, if n then o else m.Y)
	end

const q = if l then l.OnSizeChanged else nil
	g.Size = p()

const r = Instance.new"Frame"
r.AnchorPoint = Vector2.new(1, 1)
	r.BackgroundTransparency = 1
	r.Position = UDim2.fromScale(1, 1)
	r.Size = UDim2.fromOffset(20, 20)
	r.ZIndex = 5
	r.Parent = g
	for s = 1, 3 do
		for t = 1, s do
			const u = Instance.new"Frame"
u.BorderSizePixel = 0
			u.BackgroundColor3 = e.Muted
			u.BackgroundTransparency = 0.4
			u.Size = UDim2.fromOffset(2, 2)
			u.Position = UDim2.fromOffset(19 - 4 * t, 3 + 4 * s)
			u.Parent = r
		end
	end

local s
const t, u = d(g, h, function(t)
		n = t
		r.Visible = not n
		if l and l.OnCollapsed then
			l.OnCollapsed(n)
		end

const u = c.Create(g, c.Enter, {
			Size = p(),
		})

s = u
		u:Play()
		return u
	end)

const function v(w, x)
if s then
			s:Cancel()
			s = nil
		end
		m = f(i.AbsoluteSize, k, Vector2.new(w, x))
		g.Size = p()

if q then q(m) end
		return m
	end

const w = Instance.new"UIDragDetector"
w.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	w.Parent = r

local x
local y

w.DragStart:Connect(function(z)
		x = z
		y = g.AbsoluteSize
	end)

w.DragContinue:Connect(function(z)
		const A = y + (z - x)
		v(A.X, A.Y)
	end)

const function z()
return m
	end

return {
		Bar = t,
		SetCollapsed = u,

SetSize = v,
		GetExpandedSize = z,
	}
end
end a.af=function()local c=a.cache.af if not c then c={c=b()}a.cache.af=c end return c.c end end do local function b()
const c = a.ad()
const d = a.W()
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
end a.ag=function()local c=a.cache.ag if not c then c={c=b()}a.cache.ag=c end return c.c end end do local function b()
const c = a.a()
const d = c.GuiService

const e = a.W()
const f = e.AddCorner
const g = e.AddPadding
const h = e.AddListLayout

const i = a.af()
const j = a.ag()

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
end a.ah=function()local c=a.cache.ah if not c then c={c=b()}a.cache.ah=c end return c.c end end do local function b()
return {
	{
		Version = "v1.3.0",
		Changes = {
			"Initial release - basically all features are missing",
		},
	},
}
end a.ai=function()local c=a.cache.ai if not c then c={c=b()}a.cache.ai=c end return c.c end end do local function b()a.b()

const d = a.ah()
const e = a.ai()

const function f(g, h, i)
	const j = Instance.new"TextLabel"
j.AutomaticSize = Enum.AutomaticSize.Y
	j.BackgroundTransparency = 1
	j.Font = if i then Enum.Font.GothamBold else Enum.Font.GothamMedium
	j.TextColor3 = Color3.new(1, 1, 1)
	j.TextSize = if i then 14 else 13
	j.TextXAlignment = Enum.TextXAlignment.Left
	j.TextWrapped = true
	j.Text = h
	j.Size = UDim2.new(1, 0, 0, if i then 22 else 17)
	j.Parent = g
end

local g

return function(h)
	if g then
		g:Destroy()
		g = nil
		return
	end

const i = d(h.Screen, h.Main, "Changelogs")
	g = i.Instance

const j = i.Box
	j.TextBox:Destroy()

for k, l in e do
		f(j, l.Version, true)

for m, n in l.Changes do
			f(j, `• {n}`, false)
		end
	end
end
end a.aj=function()local c=a.cache.aj if not c then c={c=b()}a.cache.aj=c end return c.c end end do local function b()a.b()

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
end a.ak=function()local c=a.cache.ak if not c then c={c=b()}a.cache.ak=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.ad()
const f = a.W()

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
end a.al=function()local c=a.cache.al if not c then c={c=b()}a.cache.al=c end return c.c end end do local function b()a.b()

const d = a.f()
const e = a.d()
.Cache
const f = a.ad()

const g = a.h()const h = g.State

const i = a.ak()
const j = a.al()
const k = a.W()
const l = k.AddCorner

const m = 3982592
const n = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local o

const function p()
	if not o then
		const q = Instance.new"Frame"
o = q

q.BackgroundTransparency = 1
		q.Size = UDim2.new(1, -11, 0, 20)

const r = Instance.new"TextButton"
r.AutoButtonColor = false
		r.BackgroundTransparency = 1
		r.BorderSizePixel = 0
		r.Text = ""
		r.Size = UDim2.new(1, 0, 0, 20)
		r.Parent = q

const s = Instance.new"TextLabel"
s.Name = "Check"
		s.BorderSizePixel = 0
		s.Text = utf8.char(10003)
		s.Font = Enum.Font.SourceSans
		s.TextColor3 = Color3.new(1, 1, 1)
		s.TextSize = 15
		s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Position = UDim2.fromOffset(8, 10)
		s.Size = UDim2.fromOffset(16, 16)
		l(s, 4)
		s.Parent = r

const t = Instance.new"TextLabel"
t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamMedium
		t.TextColor3 = k.Text
		t.TextSize = 12
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Position = UDim2.fromOffset(23, 0)
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.Size = UDim2.new(1, -23, 0, 20)
		t.Parent = r
	end

return (o

):Clone()
end

return function(
	q,
	r,
	s,
	t,
	u,
	v
)
	const w = p()
	local x = t == true

const y = if v then v.Confirm else nil
	const z = if v then v.ConfirmOn else nil
	const A = if y then i(r, y, z) else nil

const B = w.TextButton
	const C = B.Check
	k.BindMainColor(C)

const D = B.TextLabel
	D.Text = r

const E = if v then v.Indent else nil
	const F = if v then v.Tooltip else nil
	const G = if v then v.Settings else nil

if E then
		const H = Instance.new"ImageLabel"
H.BackgroundTransparency = 1
		H.Image = k.IndentIcon
		H.Position = UDim2.fromOffset(5, 4)
		H.Size = UDim2.fromOffset(12, 12)
		H.Parent = w
		B.Position = UDim2.fromOffset(22, 0)
	end

if F then
		const H = Instance.new"ImageButton"
H.AutoButtonColor = false
		H.BackgroundTransparency = 1
		H.Image = "rbxassetid://10723415903"
		H.ImageTransparency = 0.5
		H.Position = UDim2.new(1, if G then -39 else -15, 0, 2.5)
		H.Size = UDim2.fromOffset(15, 15)
		H.Parent = w

H.Activated:Connect(function()
			const I = d.Notify
I(r, F)
		end)
	end

const H = if E then 22 else 0
	const I = (if F then 20 else 0) + (if G then 24 else 0)
	B.Size = UDim2.new(1, -H - I, 0, 20)

if G then
		const J = Instance.new"TextButton"
J.AutoButtonColor = false
		J.BackgroundColor3 = k.ObjectColor
		J.BackgroundTransparency = 0.35
		J.BorderSizePixel = 0
		J.Text = ""
		J.Position = UDim2.new(1, -20, 0, 0)
		J.Size = UDim2.fromOffset(20, 20)
		l(J, 4)
		J.Parent = w

const K = Instance.new"ImageLabel"
K.BackgroundTransparency = 1
		K.Image = k.SettingsIcon
		K.ImageColor3 = Color3.fromRGB(200, 200, 200)
		K.Position = UDim2.fromOffset(3, 3)
		K.Size = UDim2.fromOffset(14, 14)
		K.Parent = J

J.Activated:Connect(function()
			g.RunAction(G)
		end)

J.MouseEnter:Connect(function()
			if f.Enabled() then
				f.Play(K, f.Enter, { Rotation = 36 })
			end
			f.Play(J, k.Tween16, {
				BackgroundColor3 = k.ObjectLightColor,
				BackgroundTransparency = 0,
			})
		end)

J.MouseLeave:Connect(function()
			f.Play(K, f.Enter, { Rotation = 0 })
			f.Play(J, k.Tween16, {
				BackgroundColor3 = k.ObjectColor,
				BackgroundTransparency = 0.35,
			})
		end)
	end

const J = k.AddBorder(C, Color3.fromRGB(133, 133, 133))

C.BackgroundTransparency = if x then 0 else 1
	C.TextTransparency = C.BackgroundTransparency
	J.Transparency = if x then 1 else 0
	const function K(L)
		const M = if x then 0 else 1
		if L and x and f.Enabled() then
			C.Size = UDim2.fromOffset(12, 12)
		end
		f.Play(C, if x then n else k.Tween12, { Size = UDim2.fromOffset(16, 16) })
		f.Play(C, k.Tween12, { BackgroundTransparency = M, TextTransparency = M })
		f.Play(J, k.Tween12, { Transparency = 1 - M })
	end

const function L()
if not v then
			return true
		end

local M

if v.Cannon and not h.cannon then
			M = "You must enable the red cannon"
		elseif v.Bee then

elseif v.Group then
			local N

for O, P in e().Groups do
				if P == m then
					N = true
					break
				end
			end

if not N then
				M = "You must join the bss group"
			end
		end

if M then
			const N = d.Notify
N(r, M, { Type = "warning" })
			return false
		end

return true
	end

const function M(N, O)
		if x == N or N and O and not L() then
			return
		end

x = N
		K(O)

if O and u then
			u(s, x)
		end
	end

const function N()
		const O = not x
		if not A or A(O) then
			M(O, true)
		end
	end
	B.Activated:Connect(N)

g.BindUpdate(w, s, function(O)
		if type(O) == "boolean" then
			M(O)
		end
	end)

j.Bind(w, v and v.ShowIf)
	w.Parent = q
	return w
end
end a.am=function()local c=a.cache.am if not c then c={c=b()}a.cache.am=c end return c.c end end do local function b()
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
end a.an=function()local c=a.cache.an if not c then c={c=b()}a.cache.an=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.ah()
const f = a.am()

const g = a.an()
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
end a.ao=function()local c=a.cache.ao if not c then c={c=b()}a.cache.ao=c end return c.c end end do local function b()a.b()

const d = a.f()

const e = a.ad()

const f = a.al()
const g = a.W()
const h = g.AddCorner
const i = g.AddPadding
const j = g.AddListLayout

local k
const function l()
	if not k then
		const m = Instance.new"Frame"
k = m

m.BackgroundColor3 = g.BackgroundColor
		m.BackgroundTransparency = 1
		m.BorderSizePixel = 0
		m.ClipsDescendants = true
		m.Size = UDim2.new(1, 0, 0, 23)
		h(m, 8)
		const n = Instance.new"Frame"
n.Visible = false
		n.BackgroundTransparency = 1
		n.BorderSizePixel = 0
		n.Position = UDim2.fromOffset(1, 11)
		n.Size = UDim2.new(1, -2, 1, -12)
		h(n, 8)
		g.AddBorder(n, Color3.fromRGB(55, 55, 55))
		n.Parent = m

const o = Instance.new"TextButton"
o.AutoButtonColor = false
		o.Text = ""
		o.BackgroundTransparency = 1
		o.BorderSizePixel = 0
		o.ClipsDescendants = true
		o.Size = UDim2.new(1, 0, 0, 23)
		h(o, 4)
		o.Parent = m

const p = Instance.new"TextLabel"
p.BackgroundColor3 = g.BackgroundColor
		p.BorderSizePixel = 0
		p.AutomaticSize = Enum.AutomaticSize.X
		p.RichText = true
		i(p, { Left = 5, Right = 5 })
		p.Font = Enum.Font.GothamBold
		p.TextColor3 = Color3.fromRGB(235, 235, 235)
		p.TextSize = 12
		p.TextXAlignment = Enum.TextXAlignment.Left
		p.Position = UDim2.fromOffset(9, 0)
		p.Size = UDim2.fromOffset(0, 20)
		p.Parent = o

const q = Instance.new"ImageLabel"
q.BackgroundColor3 = g.BackgroundColor
		q.BorderSizePixel = 0
		q.Image = g.Indicator
		q.Rotation = 180
		q.Position = UDim2.new(1, -21, 0, 5)
		q.Size = UDim2.fromOffset(12, 12)
		q.ImageTransparency = 0.45
		q.Parent = o

const r = Instance.new"Frame"
r.Name = "Box"
		r.BackgroundTransparency = 1
		r.ClipsDescendants = true
		r.Position = UDim2.fromOffset(0, 21)
		r.Size = UDim2.new(1, 0, 1, -21)
		r.Visible = false
		h(r, 4)
		j(r, 3)
		i(r, { Top = 4, Left = 11 })
		r.Parent = m
	end

return (k

):Clone()
end

return function(
	m,
	n,
	o,
	p,
	q
)
	const r = l()
	const s = r.Box
	const t = s.UIPadding
	const u = s.UIListLayout

const v = r.TextButton
	const w = v.UICorner
	const x = v.ImageLabel

const y = if q then q.Right else nil
	const z = if q then q.Enabled else nil
	const A = if q then q.Enabled_D else nil

const B = n:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	const function C(D)
		v.TextLabel.Text = if D > 0
			then `{B}  <font color="#DADADA" size="10">{D} вкл.</font>`
			else B
	end
	C(0)
	r.Parent = if d.Desktop and y then p else o

local D = false
	const E= {}
	setmetatable(E, { __mode = "k" })

const function F(G, H)
		const I = e.Create(r, g.LayoutTween, {
			Size = UDim2.new(1, 0, 0, G),
			BackgroundTransparency = if H then 1 else 0,
		})

if H then
			I.Completed:Once(function(J)
				if J == Enum.PlaybackState.Completed and not D then
					s.Visible = false
					w.BottomLeftRadius = UDim.new(0, 4)
					w.BottomRightRadius = UDim.new(0, 4)
				end
			end)
		end

I:Play()
	end

local G

const H = f.Track(s, function()
		G()
	end)

const function I()
local J = 31+ t.PaddingTop.Offset + t.PaddingBottom.Offset
		local K = 0

for L, M in s:GetChildren() do
			if M:IsA"GuiObject"then
				const N = H.GetTargetHeight(M)
				if N ~= nil then
					J += E[M] or N
					K += 1
				end
			end
		end

if K > 1 then
			J += (K - 1) * u.Padding.Offset
		end

return J
	end

local J = false

G = function()

if J then return end
		J = true

task.defer(function()
			J = false

if D and r.Parent then
				const K = I()
				H.ApplyPending(true)
				F(K)
			else
				H.ApplyPending(false)
			end
		end)
	end

const function K(L, M)
		H.FinishTransition(L)
		E[L] = M
		G()
	end

const function L(M)
		r.Parent = if M and y then p else o
	end

const function M(N)

if D == N then return end
		D = N
		r.Frame.Visible = N

if N then
			s.Visible = true
			w.BottomLeftRadius = UDim.new(0, 0)
			w.BottomRightRadius = UDim.new(0, 0)
		end

F(if N then I() else 23, not N)

e.Play(x, g.Tween16, {
			Rotation = if N then 90 else 180,
		})
	end

v.Activated:Connect(function()
		M(not D)
	end)

if z or A and d.Desktop then
		M(true)
	end

local N = false
	local O = false
	local P

const function Q(R)
		P = R
	end

const function R()
return N
	end

const function S(T)
		O = T
		r.Visible = not N and not O
	end

f.Bind(r, q and q.ShowIf, function(T)
		const U = N == T
		N = not T
		r.Visible = not N and not O

if U and P then
			P()
		end
	end)

const T= {
		Instance = r,
		Box = s,
		IsHidden = R,
		OnAvailabilityChanged = Q,
		SetFiltered = S,
		SetLayout = L,
		SetCount = C,
		SetOpen = M,
		SetChildHeight = K,
	}

if m then
		table.insert(m.Folders, T)
	end
	return T
end
end a.ap=function()local c=a.cache.ap if not c then c={c=b()}a.cache.ap=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.a()
.ReplicatedStorage.EggTypes

const f = a.d()
const g = f.MemoryMatchGameTypes
const h = f.StickerTypes

const i = a.al()
const j = a.W()
const k = a.ah()
const l = a.ap()
const m = a.am()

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
end a.aq=function()local c=a.cache.aq if not c then c={c=b()}a.cache.aq=c end return c.c end end do local function b()a.b()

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
end a.ar=function()local c=a.cache.ar if not c then c={c=b()}a.cache.ar=c end return c.c end end do local function b()a.b()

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
end a.as=function()local c=a.cache.as if not c then c={c=b()}a.cache.as=c end return c.c end end do local function b()a.b()

const d = a.as()
const e = a.ar()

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
end a.at=function()local c=a.cache.at if not c then c={c=b()}a.cache.at=c end return c.c end end do local function b()
const c = a.ad()
a.b()
const e = a.h()
const f = e.GetSliderValue

const g = a.al()
const h = a.W()
const i = h.AddCorner

const j = 56
local k

const function l()
	if not k then
		const m = Instance.new"Frame"
k = m

m.BackgroundColor3 = h.ObjectColor
		m.BorderSizePixel = 0
		m.Size = UDim2.new(1, -11, 0, 20)
		i(m, 4)

const n = Instance.new"Frame"
n.BackgroundColor3 = h.ObjectLightColor
		n.BorderSizePixel = 0
		n.Size = UDim2.fromOffset(0, 20)
		i(n, 4)
		n.Parent = m

const o = Instance.new"TextLabel"
o.Name = "Title"
		o.BackgroundTransparency = 1
		o.Font = Enum.Font.GothamMedium
		o.TextColor3 = h.Text
		o.TextSize = 12
		o.TextXAlignment = Enum.TextXAlignment.Left
		o.Position = UDim2.new(0, 0, 0.5, -10)
		o.Size = UDim2.new(1, -44, 0, 20)
		o.TextTruncate = Enum.TextTruncate.AtEnd
		o.Parent = m

const p = o:Clone()
		p.Name = "Value"
		p.TextXAlignment = Enum.TextXAlignment.Right
		p.Text = "0"
		p.Font = Enum.Font.GothamBold
		p.TextSize = 11
		p.Position = UDim2.new(1, -50, 0.5, -10)
		p.Size = UDim2.fromOffset(45, 20)
		p.Parent = m

const q = Instance.new"Frame"
q.Name = "Drag"
		q.BackgroundTransparency = 1
		q.Size = UDim2.fromScale(1, 1)
		q.Parent = m

const r = Instance.new"UIDragDetector"
r.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		r.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
		r.Parent = q

const s = Instance.new"TextBox"
s.BackgroundColor3 = h.ObjectLightColor
		s.BorderSizePixel = 0
		s.ClearTextOnFocus = false
		s.Visible = false
		s.Font = o.Font
		s.TextColor3 = o.TextColor3
		s.TextSize = o.TextSize
		s.Size = UDim2.fromOffset(j - 4, 16)
		s.Position = UDim2.new(1, -j + 2, 0, 2)
		i(s, 4)
		s.Parent = m
	end

return (k

):Clone()
end

return function(
	m,
	n,
	o,
	p,
	q,
	r,
	s,
	t
)
	const u = l()
	const v = u.Frame
	h.BindMainColor(v)
	v.BackgroundTransparency = 0.5
	const w = u.Value

const x = u.Drag
	const y = u.TextBox

const z = u.Title
	z.Text = `   {n}`

const A = if t then t.Indent else nil
	const B = if t then t.Step else nil

local C
local D = 0

const function E()
		v.Size = UDim2.new(D, x.Size.X.Offset * D, 0, 20)
	end

const function F(G, H)

const I = f(G, p, q, B)
		if I == C then return end

C = I
		w.Text = tostring(I)
		y.Text = w.Text

const J = if I == q then 1 else math.clamp((I - p) / (q - p), 0, 1)
		D = J
		E()

if H and s then
			s(o, I)
		end
	end

const G = x.UIDragDetector
	local H, I

G.DragStart:Connect(function()
		c.Play(v, h.Tween12, { BackgroundTransparency = 0.16 })
		H = x.AbsolutePosition.X
		I = x.AbsoluteSize.X
	end)

G.DragContinue:Connect(function(J)
		if H and I and I > 0 then
			const K = math.clamp((J.X - H) / I, 0, 1)
			F(p + K * (q - p), true)
		end
	end)

G.DragEnd:Connect(function()
		H, I = nil, nil
		c.Play(v, h.Tween16, { BackgroundTransparency = 0.5 })
	end)

y.FocusLost:Connect(function()
		const J = tonumber(y.Text)
		if J and math.abs(J) < math.huge then
			F(J, true)
		end
		y.Text = w.Text
	end)

F(r)

if not (t and t.NoTextBox) then
		const function J(K)
			const L = K == true
			x.Size = UDim2.new(1, if L then -j - 2 else 0, 1, 0)

z.Size = UDim2.new(1, if L then -j - 5 else -44, 0, 20)
			w.Visible = not L
			y.Visible = L
			E()
		end

J(e.State.slider_text_boxes)
		u.Destroying:Once(e.Subscribe("slider_text_boxes", J))
	end

e.BindUpdate(u, o, function(J)
		if type(J) == "number" then
			F(J)
		end
	end)

local J= u
	if A then
		J = Instance.new"Frame"
J.BackgroundTransparency = 1
		J.Size = u.Size

const K = Instance.new"ImageLabel"
K.BackgroundTransparency = 1
		K.Image = h.IndentIcon
		K.Position = UDim2.fromOffset(5, 4)
		K.Size = UDim2.fromOffset(12, 12)
		K.Parent = J

u.Position = UDim2.fromOffset(22, 0)
		u.Size = UDim2.new(1, -22, 1, 0)
		u.Parent = J
	end

g.Bind(J, t and t.ShowIf)
	J.Parent = m
	return J
end
end a.au=function()local c=a.cache.au if not c then c={c=b()}a.cache.au=c end return c.c end end do local function b()a.b()

const d = a.h()
const e = a.ar()
const f = a.at().Children
const g = a.a()
.ReplicatedStorage.EggTypes

const h = a.ah()
const i = a.au()
const j = a.am()

const k = a.W()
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
end a.av=function()local c=a.cache.av if not c then c={c=b()}a.cache.av=c end return c.c end end do local function b()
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
end a.aw=function()local c=a.cache.aw if not c then c={c=b()}a.cache.aw=c end return c.c end end do local function b()a.b()

const d = a.h()

const e = a.a()
const f = a.ad()

const g = a.al()
const h = a.W()
const i = h.AddCorner
const j = h.AddPadding
const k = h.AddListLayout

local l
local m

const n = `  {utf8.char(10003)}  `

const o = a.aw()
const p = e.TextService

const function q()
	if not l then
		const r = Instance.new"Frame"
l = r

r.BackgroundTransparency = 1
		r.ClipsDescendants = true
		r.Size = UDim2.fromOffset(200, 20)

const s = Instance.new"TextButton"
s.AutoButtonColor = false
		s.BackgroundColor3 = h.ObjectColor
		s.BorderSizePixel = 0
		s.Font = Enum.Font.GothamMedium
		s.TextColor3 = h.Text
		s.TextSize = 12
		s.TextXAlignment = Enum.TextXAlignment.Left
		s.Size = UDim2.new(1, 0, 0, 20)
		i(s, 4)
		s.Parent = r

const t = Instance.new"ImageLabel"
t.BackgroundTransparency = 1
		t.Image = h.Indicator
		t.Rotation = 180
		t.Position = UDim2.new(1, -17, 0, 4)
		t.Size = UDim2.fromOffset(11, 11)
		t.ImageTransparency = 0.45
		t.Parent = s

s.Text = ""
		const u = Instance.new"TextLabel"
u.Name = "Caption"
		u.BackgroundTransparency = 1
		u.Font = Enum.Font.GothamMedium
		u.TextColor3 = h.Text
		u.TextSize = 12
		u.TextXAlignment = Enum.TextXAlignment.Left
		u.TextTruncate = Enum.TextTruncate.AtEnd
		u.Position = UDim2.fromOffset(8, 0)
		u.Parent = s

const v = u:Clone()
		v.Name = "Value"
		v.AnchorPoint = Vector2.new(1, 0)
		v.Font = Enum.Font.GothamBold
		v.TextColor3 = Color3.fromRGB(241, 241, 241)
		v.TextSize = 11
		v.TextXAlignment = Enum.TextXAlignment.Right
		v.Position = UDim2.new(1, -23, 0, 0)
		v.Parent = s

const w = Instance.new"Frame"
w.BackgroundColor3 = h.ObjectColor
		w.Visible = false
		w.BorderSizePixel = 0
		w.Position = UDim2.fromOffset(0, 24)
		w.Size = UDim2.new(1, 0, 1, -20)
		i(w, 4)
		w.Parent = r

const x = Instance.new"TextBox"
x.BackgroundColor3 = h.ObjectLightColor
		x.BorderSizePixel = 0
		x.Font = Enum.Font.GothamMedium
		x.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
		x.PlaceholderText = "Search..."
		x.TextColor3 = h.Text
		x.TextSize = 13
		x.TextXAlignment = Enum.TextXAlignment.Left
		x.Text = ""
		x.Position = UDim2.fromOffset(4, 4)
		x.Size = UDim2.new(1, -8, 0, 20)
		x.Visible = false
		i(x, 4)
		j(x, { Left = 7 })
		x.Parent = w

const y = Instance.new"ScrollingFrame"
y.BackgroundTransparency = 1
		y.BorderSizePixel = 0
		y.CanvasSize = UDim2.new()
		y.ScrollBarThickness = 6
		y.ScrollingDirection = Enum.ScrollingDirection.Y
		y.ScrollingEnabled = false
		y.Size = UDim2.fromScale(1, 1)
		y.Visible = false
		i(y, 4)
		k(y, 0)
		y.Parent = w
	end

return (l

):Clone()
end

const function r()
	if m then
		return m:Clone()
	end

const s = Instance.new"TextButton"
s.AutoButtonColor = false
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.Font = Enum.Font.GothamMedium
	s.TextColor3 = h.Text
	s.TextSize = 12
	s.TextXAlignment = Enum.TextXAlignment.Left
	s.Size = UDim2.new(1, 0, 0, 20)
	i(s, 4)

m = s
	return s:Clone()
end

const function s(t, u)
const v= {}
	const w = {}

if type(t) == "table" then
		const x = #t > 0

for y, z in t do
			const A = if x then z else y
			if type(A) == "string" and not v[A] then
				v[A] = true
				table.insert(w, A)
			end
		end

if not x then
			table.sort(w)
		end
	end

if u and not v[u] then
		table.insert(w, 1, u)
	end

return w
end

return function(
	t,
	u,
	v,
	w,
	x,
	y,
	z,
	A
)
	const B= z or {}
	local C = s(w, B.Start)

if #C == (B.Start and 1 or 0) and B.Values then
		C = s(B.Values(), B.Start)
	end

const D = B.Indent == true
	const E = B.Multiple == true or B.Blacklist == true
	const F = B.Blacklist == true
	const G = B.Clear == true

const H = q()
	g.Bind(H, B.ShowIf)

const I = H.TextButton
	const J = I.ImageLabel
	const K = I.Caption
	K.Text = u
	const L = I.Value
	local M = 0
	const function N()
		const O = math.max(0, I.AbsoluteSize.X - 36)
		const P = math.min(M, O * 0.62)
		K.Size = UDim2.new(1, -36- P, 1, 0)
		L.Size = UDim2.new(0, P, 1, 0)
	end
	I:GetPropertyChangedSignal"AbsoluteSize":Connect(N)

const O = H.Frame
	const P = O.ScrollingFrame

const Q = O.TextBox

if B.Full or A then
		H.Size = UDim2.new(1, if D then -33 else -11, 0, 20)
	elseif B.Width then
		H.Size = UDim2.fromOffset(B.Width, 20)
	end

if D then
		const R = Instance.new"ImageLabel"
R.BackgroundTransparency = 1
		R.Image = h.IndentIcon
		R.Position = UDim2.fromOffset(5, 4)
		R.Size = UDim2.fromOffset(12, 12)
		R.Parent = H

O.Position = UDim2.fromOffset(22, 24)
		I.Position = UDim2.fromOffset(22, 0)
	end

local R = false
	local S = ""
	local T = if G then nil else x

const U= {}
	const V= {}

const function W(X)
if E then
			const Y = type(T) == "table" and T[X] == true
			return if F then not Y else Y
		end

return T == X
	end

const function X()
		if E then
			local Y = 0
			for Z, _ in C do
				if W(_) then
					Y += 1
				end
			end

L.Text = if Y == 0 then "None" elseif Y == #C then "All" else `{Y} of {#C}`
		else
			L.Text = if type(T) == "string" then T else ""
		end
		const Y = p:GetTextSize(L.Text, 11, Enum.Font.GothamBold, Vector2.new(1000, 20))
		M = if L.Text == "" then 0 else math.max(58, Y.X + 6)
		N()

for Z, _ in U do
			const aa = _.Name
			const ab = W(aa)
			const ac = _:FindFirstChildOfClass"ImageLabel"

const ad = if ab then n else "      "
			const ae = if ac and ab then "     " else ""
			_.Text = ad .. ae .. aa

if ac then
				ac.Position = UDim2.new(0, if ab then 20 else 5, 0.5, -7.5)
			end
		end
	end

local aa = 0
	const function ab()
		aa = 0

for ac, ad in U do
			const ae = S == "" or string.find(V[ac], S, 1, true) ~= nil
			ad.Visible = ae

if ae then
				aa += 1
			end
		end
	end

const function ac(ad, ae)
		const Y = math.max(0, ad - ae)
		P.CanvasSize = UDim2.fromOffset(0, ad)
		P.ScrollingEnabled = Y > 0
		P.CanvasPosition = Vector2.new(0, math.clamp(P.CanvasPosition.Y, 0, Y))
	end

const function ad(ae)

if R == ae then return end
		R = ae

if not ae then
			S = ""
			Q.Text = ""

if Q:IsFocused() then
				Q:ReleaseFocus()
			end
		end

f.Play(J, h.Tween16, {
			Rotation = if ae then 90 else 180,
		})

local Y = 20
		O.Interactable = ae
		if ae then
			const Z = #C > 8
			const _ = aa * 20
			const af = math.min(_, 160)
			const ag = if Z then 28 else 0
			P.Size = UDim2.new(1, 0, 0, af)
			P.Position = UDim2.fromOffset(0, ag)
			P.Visible = true
			Q.Visible = Z
			O.Size = UDim2.new(1, 0, 0, ag + af)
			O.Visible = true
			ac(_, af)
			Y = 24 + ag + af
		end

if A then
			A(Y)
		end

const af = f.Create(H, h.LayoutTween, {
			Size = UDim2.new(H.Size.X.Scale, H.Size.X.Offset, 0, Y),
		})
		if not ae then
			af.Completed:Once(function(ag)
				if ag == Enum.PlaybackState.Completed and not R then
					O.Visible = false
				end
			end)
		end
		af:Play()
	end

const function ae(af, ag)
		if T ~= af then
			T = af
			X()
		end

if ag and y then
			y(v, af)
		end
	end

const function af(ag)
		const Y = W(ag)

if E then
			const Z = if type(T) == "table" then table.clone(T) else {}
			Z[ag] = if F == Y then true else nil
			ae(Z, true)
		else
			ad(false)

if G then
				if y then
					y(v, ag)
				end
			elseif not Y then
				ae(ag, true)
			end
		end
	end

if B.Values or #C > 8 then
		f.Focus(Q, Q)
		Q:GetPropertyChangedSignal"Text":Connect(function()
			if R then
				S = string.lower(Q.Text)
				ab()
				ac(aa * 20, P.Size.Y.Offset)
			end
		end)

Q.FocusLost:Connect(function(ag)
			if ag and R and not E then
				for Y, Z in U do
					if Z.Visible then
						af(C[Y])
						break
					end
				end
			end
		end)
	end

X()
	local ag = true

I.Activated:Connect(function()
		if R then
			ad(false)
			return
		end

if B.Values then
			const Y = B.Values()
			const Z = s(Y, B.Start)

local _ = #Z ~= #C
			if not _ then
				for ah, ai in Z do
					if C[ah] ~= ai then
						_ = true
						break
					end
				end
			end

if _ then
				C = Z
				ag = true
			end
		end

if ag then
			const ah = #C > 8
			const ai= {}

for Y, Z in U do
				ai[Z.Name] = Z
			end

table.clear(U)
			table.clear(V)

for Y, Z in C do
				if ah then
					V[Y] = string.lower(Z)
				end

const _ = ai[Z]
				if _ then
					_.LayoutOrder = Y
					U[Y] = _
					ai[Z] = nil
				else
					const aj = r()
					U[Y] = aj

aj.Name = Z
					h.BindMainColor(aj)
					aj.LayoutOrder = Y
					aj.Parent = P

if B.Field or B.Planter or B.Drives then

const ak = if B.Field then o.Fields[Z]
							elseif B.Planter then o.Planters[Z]
							else o.Drives[Z]

if ak then
							const al = Instance.new"ImageLabel"
al.BackgroundTransparency = 1
							al.Image = ak
							al.Position = UDim2.new(0, if W(Z) then 20 else 5, 0.5, -7.5)
							al.Size = UDim2.fromOffset(15, 15)
							al.ZIndex = 2
							al.Parent = aj
						end
					end

aj.MouseEnter:Connect(function()
						f.Play(aj, h.Tween10, { BackgroundTransparency = 0.2 })
					end)
					aj.MouseLeave:Connect(function()
						f.Play(aj, h.Tween16, { BackgroundTransparency = 1 })
					end)

aj.Activated:Connect(function()
						af(Z)
					end)
				end
			end

for aj, ak in ai do ak:Destroy() end
			ag = false
			X()
		end

if #C > 0 then
			ab()
			ad(true)
		end
	end)

const ah = d.GetEvents(v)

ah.Update = function(ai)
		if not G then
			ae(ai)
		end
	end
	ah.DropdownClose = function()
		ad(false)
	end

H.Parent = t
	return H
end
end a.ax=function()local aa=a.cache.ax if not aa then aa={c=b()}a.cache.ax=aa end return aa.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.d()
.StickerTypes

const ae = a.W()
const af = a.ah()
const ag = a.ax()

const ah = a.a()
const ai = ah.TextService
const aj = ah.TweenService
const ak = ah.GuiService

const al = 4
const b = UDim2.fromScale(1, 1)
const c = UDim2.fromScale(1.3, 1.3)
local d = 0

return function(e, f)
const g = f == "stacker"
	const h = if g then "stacker_stickers" else "discard_stickers"

const i = e.Screen
	const j = af(i, e.Main, if g then "Stacker Stickers" else "Discard Stickers")

const k = j.Box
	const l = k.TextBox

const m= {}
	for n, o in ad do
		if
			o.CosmeticType == "Sticker"
			and not (o.Test or o.System or o.HiddenFromIndex)
			and not string.find(n, "Star Sign", 1, true)
			and (not g or o.StackBuffDesc)
		then
			table.insert(m, n)
		end
	end

table.sort(m, function(n, o)
		const p = ad[n].SortID or math.huge
		const q = ad[o].SortID or math.huge
		return if p == q then n < o else p < q
	end)

const n = Instance.new"Frame"
n.AutomaticSize = Enum.AutomaticSize.XY
	n.BackgroundTransparency = 1
	n.LayoutOrder = 2
	n.Parent = k

const o = Instance.new"UIGridLayout"
o.CellSize = UDim2.fromOffset(52, 52)
	o.CellPadding = UDim2.fromOffset(4, 4)
	o.FillDirectionMaxCells = 20
	o.HorizontalAlignment = Enum.HorizontalAlignment.Center
	o.SortOrder = Enum.SortOrder.LayoutOrder
	o.Parent = n

const p = Instance.new"TextLabel"
p.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
	p.BackgroundTransparency = 0.3
	p.BorderSizePixel = 0
	p.Font = Enum.Font.Highway
	p.TextColor3 = Color3.new(1, 1, 1)
	p.TextSize = 20
	p.TextWrapped = true
	p.Visible = false
	p.ZIndex = 10
	ae.AddCorner(p, 4)
	ae.AddPadding(p, { Left = 5, Right = 5, Top = 3, Bottom = 3 })
	p.Parent = i

const function q(r)
		aj:Create(r.Icon, ae.Tween10, { Size = b }):Play()
		p.Visible = false
	end

const function r(s)
		aj:Create(s.Icon, ae.Tween16, {
			Size = c,
		}):Play()

const t = if s.Buff then `{s.Name}\n{s.Buff}` else s.Name
		const u = ai:GetTextSize(t, p.TextSize, p.Font, Vector2.new(500, 200))
		p.Size = UDim2.fromOffset(u.X + 10, u.Y + 6)

const v = s.Button
		const w = ak:GetGuiInset()
		const x = v.AbsolutePosition + w

p.Position = UDim2.fromOffset(
			x.X + v.AbsoluteSize.X / 2 - p.Size.X.Offset / 2,
			x.Y - p.Size.Y.Offset - al
		)

p.Text = t
		p.Visible = true
	end

const s= {}
	local t = "All"

const function u()
		const v = ac.Values[h]
local _=type(v) == "table"

const w = string.lower(l.Text)

for x, y in s do
			const z = v[y.Name] == true
			const A = string.find(y.SearchName, w, 1, true) ~= nil

const B = A
				and (t == "All" or t == "Enabled" and z or t == "Disabled" and not z)

y.Check.Visible = z
			y.Button.Visible = B
		end
	end

d += 1
	const v = `sticker_modal_filter_{d}`

ag(k, "Filter", v, { "All", "Enabled", "Disabled" }, t, function(w, x)
		if type(x) == "string" then
			t = x
			k.CanvasPosition = Vector2.zero
			u()
		end
	end, { Width = 150 })

for w, x in ad do
		if
			x.CosmeticType ~= "Sticker"
			or x.Test
			or x.System
			or x.HiddenFromIndex
			or string.find(w, "Star Sign", 1, true)
		then
			continue
		end

const y = Instance.new"ImageButton"
y.BackgroundTransparency = 1
		y.LayoutOrder = x.SortID

const z = Instance.new"ImageLabel"
z.AnchorPoint = Vector2.new(0.5, 0.5)
		z.BackgroundTransparency = 1
		z.Image = x.Image
		z.Position = UDim2.fromScale(0.5, 0.5)
		z.Size = b
		z.Parent = y

const A = Instance.new"TextLabel"
A.AnchorPoint = Vector2.new(1, 1)
		A.BackgroundTransparency = 1
		A.TextScaled = true
		A.Text = "✅"
		A.Position = UDim2.fromScale(1, 1)
		A.Size = UDim2.fromScale(0.3, 0.3)
		A.Parent = y
		A.ZIndex = 2

const B= {
			Button = y,
			Icon = z,
			Check = A,

Name = w,
			SearchName = string.lower(w),
			Buff = x.StackBuffDesc,
		}

s[w] = B
		y.Parent = n

y.MouseEnter:Connect(function()
			r(B)
		end)

y.MouseLeave:Connect(function()
			q(B)
		end)

y.Activated:Connect(function()
			const C = ac.Values[h]
local _=type(C) == "table"

const D = table.clone(C)
			D[w] = not D[w] or nil
			ac.Set(h, D)
		end)
	end

l:GetPropertyChangedSignal"Text":Connect(function()
		k.CanvasPosition = Vector2.zero
		u()
	end)

const w = ac.Subscribe(h, u)
	u()

j.Instance.Destroying:Once(function()
		w()
		p:Destroy()
	end)

return j.Instance
end
end a.ay=function()local ab=a.cache.ay if not ab then ab={c=aa()}a.cache.ay=ab end return ab.c end end do local function aa()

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
end a.az=function()local ab=a.cache.az if not ab then ab={c=aa()}a.cache.az=ab end return ab.c end end do local function aa()a.b()

const ac = a.as()
const ad = a.az()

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
		const b = if aj == "scorching" then 250 else 10
		const c = if aj == "scorching" then 100 else 2

table.insert(ak, ac.Slider("Minimum", af .. aj .. "_min", al, b, c, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = af .. aj }
		}))
	end

table.insert(ae, ac.Folder(ai, ak))
end

return ac.Tab("Smiley Conditions", "", ae)
end a.aA=function()local ab=a.cache.aA if not ab then ab={c=aa()}a.cache.aA=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.al()
const ae = a.W()

local af

return function(ag, ah, ai, aj)
	if not af then
		const ak = Instance.new"TextLabel"
af = ak

ak.BackgroundTransparency = 1
		ak.Font = Enum.Font.GothamMedium
		ak.TextColor3 = ae.Text
		ak.TextSize = 12
		ak.TextXAlignment = Enum.TextXAlignment.Left
		ak.Size = UDim2.new(1, 0, 0, 17)
	end

const ak = af:Clone()
	ak.Text = ah

if ai then
		ac.GetEvents(ai).Update = function(al)
			if type(al) == "string" then
				ak.Text = al
			end
		end
	end

local al = ak
	if aj and aj.Indent then
		al = Instance.new"Frame"
al.BackgroundTransparency = 1
		al.Size = ak.Size

const b = Instance.new"ImageLabel"
b.BackgroundTransparency = 1
		b.Image = ae.IndentIcon
		b.Position = UDim2.fromOffset(5, 2.5)
		b.Size = UDim2.fromOffset(12, 12)
		b.Parent = al

ak.Position = UDim2.fromOffset(22, 0)
		ak.Size = UDim2.new(1, -22, 1, 0)
		ak.Parent = al
	end

ad.Bind(al, aj and aj.ShowIf)
	al.Parent = ag
	return ak
end
end a.aB=function()local ab=a.cache.aB if not ab then ab={c=aa()}a.cache.aB=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aA().Children

const ae = a.ah()
const af = a.au()
const ag = a.am()
const ah = a.aB()

const ai = a.al()
const aj = a.W()
const ak = aj.AddListLayout

const al = 4
local b

const function c(d, e, f)
	ac.Set(d, e, f)
end

return function(d)
	if b then
		b:Destroy()
		b = nil
		return
	end

const e = ae(d.Screen, d.Main, "Smiley Conditions")
	b = e.Instance

const f = e.Box
	f.TextBox:Destroy()

for g, h in ad do
		const i = h.Children

if not i or #i == 0 then
			continue
		end

const j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
		j.BackgroundTransparency = 1
		j.Size = UDim2.new(1, -20, 0, 0)
		ak(j, al)
		j.Parent = f

if g == 1 then
			const k = ah(j, "Will always collect if smiley expires in less than 6 seconds")
			k.AutomaticSize = Enum.AutomaticSize.Y
			k.TextWrapped = true
		end

for k, l in i do
			const m = l.Kind

if m == "switch" or m == "slider" then
				const n = l.ID
				const o = ac.Values[n]
				local p

if m == "switch" then
					p = ag(j, l.Title, n, o == true, c, l.Options)

elseif m == "slider" then

const q = if type(o) == "number" then o else l.Default or l.Min
					p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
				end

p.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local k
local l = false

const function m()
			if l then
				return
			end

l = true
			task.defer(function()
				l = false

if j.Parent then
					k(true)
				end
			end)
		end

k = ai.Track(j, m).ApplyPending
	end

e.Instance.Destroying:Once(function()
		b = nil
	end)
end
end a.aC=function()local ab=a.cache.aC if not ab then ab={c=aa()}a.cache.aC=ab end return ab.c end end do local function aa()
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
end a.aD=function()local ab=a.cache.aD if not ab then ab={c=aa()}a.cache.aD=ab end return ab.c end end do local function aa()a.b()

const ac = a.as()

const ad = a.aD()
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
end a.aE=function()local ab=a.cache.aE if not ab then ab={c=aa()}a.cache.aE=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aE().Children

const ae = a.ah()
const af = a.au()
const ag = a.am()
const ah = a.aB()

const ai = a.al()
const aj = a.W()
const ak = aj.AddListLayout

const al = 4
local b

const function c(d, e, f)
	ac.Set(d, e, f)
end

return function(d)
	if b then
		b:Destroy()
		b = nil
		return
	end

const e = ae(d.Screen, d.Main, "Bloom Priorities")
	b = e.Instance

const f = e.Box
	f.TextBox:Destroy()

for g, h in ad do
		const i = h.Children

if not i or #i == 0 then
			continue
		end

const j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
		j.BackgroundTransparency = 1
		j.Size = UDim2.new(1, -20, 0, 0)
		ak(j, al)
		j.Parent = f

if g == 1 then
			ah(j, "Higher priority is farmed first.")
		end

for k, l in i do
			const m = l.Kind

if m == "switch" or m == "slider" then
				const n = l.ID
				const o = ac.Values[n]
				local p

if m == "switch" then
					p = ag(j, l.Title, n, o == true, c, l.Options)
				elseif m == "slider" then

const q = if type(o) == "number" then o else l.Default or l.Min
					p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
				end

p.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local k
local l = false

const function m()
			if l then
				return
			end

l = true
			task.defer(function()
				l = false

if j.Parent then
					k(true)
				end
			end)
		end

k = ai.Track(j, m).ApplyPending
	end

e.Instance.Destroying:Once(function()
		b = nil
	end)
end
end a.aF=function()local ab=a.cache.aF if not ab then ab={c=aa()}a.cache.aF=ab end return ab.c end end do local function aa()a.b()

const ac = a.as()

const ad = a.aD()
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
end a.aG=function()local ab=a.cache.aG if not ab then ab={c=aa()}a.cache.aG=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aG().Children

const ae = a.ah()
const af = a.au()
const ag = a.am()
const ah = a.aB()

const ai = a.al()
const aj = a.W()
const ak = aj.AddListLayout

const al = 4
local b

const function c(d, e, f)
	ac.Set(d, e, f)
end

return function(d)
	if b then
		b:Destroy()
		b = nil
		return
	end

const e = ae(d.Screen, d.Main, "Petal Priorities")
	b = e.Instance

const f = e.Box
	f.TextBox:Destroy()

for g, h in ad do
		const i = h.Children

if not i or #i == 0 then
			continue
		end

const j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
		j.BackgroundTransparency = 1
		j.Size = UDim2.new(1, -20, 0, 0)
		ak(j, al)
		j.Parent = f

if g == 1 then
			ah(j, "Higher priority is farmed first.")
		end

for k, l in i do
			const m = l.Kind

if m == "switch" or m == "slider" then
				const n = l.ID
				const o = ac.Values[n]
				local p

if m == "switch" then
					p = ag(j, l.Title, n, o == true, c, l.Options)
				elseif m == "slider" then

const q = if type(o) == "number" then o else l.Default or l.Min
					p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
				end

p.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local k
local l = false

const function m()
			if l then
				return
			end

l = true
			task.defer(function()
				l = false

if j.Parent then
					k(true)
				end
			end)
		end

k = ai.Track(j, m).ApplyPending
	end

e.Instance.Destroying:Once(function()
		b = nil
	end)
end
end a.aH=function()local ab=a.cache.aH if not ab then ab={c=aa()}a.cache.aH=ab end return ab.c end end do local function aa()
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
end a.aI=function()local ab=a.cache.aI if not ab then ab={c=aa()}a.cache.aI=ab end return ab.c end end do local function aa()a.b()

const ac = a.as()

const ad = a.aI()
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
end a.aJ=function()local ab=a.cache.aJ if not ab then ab={c=aa()}a.cache.aJ=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()
const ad = a.aJ().Children

const ae = a.ah()
const af = a.au()
const ag = a.am()
const ah = a.aB()

const ai = a.al()
const aj = a.W()
const ak = aj.AddListLayout

const al = 4
local b

const function c(d, e, f)
	ac.Set(d, e, f)
end

return function(d)
	if b then
		b:Destroy()
		b = nil
		return
	end

const e = ae(d.Screen, d.Main, "Lob Priorities")
	b = e.Instance

const f = e.Box
	f.TextBox:Destroy()

for g, h in ad do
		const i = h.Children

if not i or #i == 0 then
			continue
		end

const j = Instance.new"Frame"
j.AutomaticSize = Enum.AutomaticSize.Y
		j.BackgroundTransparency = 1
		j.Size = UDim2.new(1, -20, 0, 0)
		ak(j, al)
		j.Parent = f

if g == 1 then
			ah(j, "Higher priority is farmed first.")
		end

for k, l in i do
			const m = l.Kind

if m == "switch" or m == "slider" then
				const n = l.ID
				const o = ac.Values[n]
				local p

if m == "switch" then
					p = ag(j, l.Title, n, o == true, c, l.Options)
				elseif m == "slider" then

const q = if type(o) == "number" then o else l.Default or l.Min
					p = af(j, l.Title, n, l.Min, l.Max, q, c, l.Options)
				end

p.Size = UDim2.new(1, 0, 0, 20)
			end
		end

local k
local l = false

const function m()
			if l then
				return
			end

l = true
			task.defer(function()
				l = false

if j.Parent then
					k(true)
				end
			end)
		end

k = ai.Track(j, m).ApplyPending
	end

e.Instance.Destroying:Once(function()
		b = nil
	end)
end
end a.aK=function()local ab=a.cache.aK if not ab then ab={c=aa()}a.cache.aK=ab end return ab.c end end do local function aa()
const ab = a.as()
const ac = a.an()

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
end a.aL=function()local ab=a.cache.aL if not ab then ab={c=aa()}a.cache.aL=ab end return ab.c end end do local function aa()a.b()

const ac = a.as()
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
end a.aM=function()local ab=a.cache.aM if not ab then ab={c=aa()}a.cache.aM=ab end return ab.c end end do local function aa()const ab = a.as()

return ab.Tab("Stickers", "", {
	ab.Folder("Stickers", {
		ab.Dropdown("Stacker Stickers", "stacker_stickers", {}, nil, { Multiple = true }),
		ab.Dropdown("Discard Stickers", "discard_stickers", {}, nil, { Multiple = true }),
	}),
})end a.aN=function()local ab=a.cache.aN if not ab then ab={c=aa()}a.cache.aN=ab end return ab.c end end do local function aa()
return {

Changelogs = a.aj(),

DupedTokens = a.ao(),
	MemoryMatch = a.aq(),
	Materials = a.av(),
	Stickers = a.ay(),
	Smiley = a.aC(),
	Blooms = a.aF(),
	Petals = a.aH(),
	Lobs = a.aK(),

Schemas = {
a.aL(),
a.aM(),
a.at(),
a.aN(),
a.aA(),
a.aE(),
a.aG(),
a.aJ(),
	},
}
end a.aO=function()local ab=a.cache.aO if not ab then ab={c=aa()}a.cache.aO=ab end return ab.c end end do local function aa()a.b()

const ac = a.aO()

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
end a.aP=function()local ab=a.cache.aP if not ab then ab={c=aa()}a.cache.aP=ab end return ab.c end end do local function aa()a.B()
a.Q()
a.R()
a.S()
a.T()
a.U()
a.V()
a._()
a.ac()

return a.aP()
end a.aQ=function()local ab=a.cache.aQ if not ab then ab={c=aa()}a.cache.aQ=ab end return ab.c end end do local function aa()const ab = a.as()

return ab.Tab("Home", "rbxassetid://10723415903", {})
end a.aR=function()local ab=a.cache.aR if not ab then ab={c=aa()}a.cache.aR=ab end return ab.c end end do local function aa()const ab = a.as()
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
end a.aS=function()local ab=a.cache.aS if not ab then ab={c=aa()}a.cache.aS=ab end return ab.c end end do local function aa()const ab = a.as()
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
end a.aT=function()local ab=a.cache.aT if not ab then ab={c=aa()}a.cache.aT=ab end return ab.c end end do local function aa()
const ab = a.as()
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
end a.aU=function()local ab=a.cache.aU if not ab then ab={c=aa()}a.cache.aU=ab end return ab.c end end do local function aa()a.b()
const ac = a.as()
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

for b = 1, 4 do
		table.insert(
			al,
			ah(`Field {b}`, ak .. "field" .. b, b == 1)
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
	local b= {
		ac.Switch("Harvest At Percentage", al .. "harvest_at_percentage", true),
		ac.Slider("Harvest At", al .. "harvest_at", 1, 100, 100),
		ac.Switch("Harvest After Time", al .. "harvest_after_time", false),
		ac.Slider("Time To Harvest (hours)", al .. "time_to_harvest", 1, 6, 2),
		ac.Switch("Don't Harvest Smoking", al .. "ignore_smoking", false),
	}

for c = 1, 3 do
		table.insert(b, ac.Space(5))
		table.insert(b, ac.Label(`Planter {c}`))
		table.insert(
			b,
			ac.Dropdown("Planter", al .. "planter" .. c, ag, "None", {
				Planter = true,
				Width = 250,
			})
		)
		table.insert(b, ah("Field", al .. "field" .. c, true))
	end

return ac.Folder(`Cycle {ak}`, b, {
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

for b, c in ak do
				local d = string.lower(c)
				table.insert(al, ac.Switch(`Farm {c} Nectar`, `planters_nectar_{d}`, false))
				table.insert(al, ac.Slider("Priority", `planters_nectar_{d}_p`, 1, 5, b))
				table.insert(al, ac.Slider("Minimum (hours)", `planters_nectar_{d}_min`, 1, 24, 16))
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
end a.aV=function()local ab=a.cache.aV if not ab then ab={c=aa()}a.cache.aV=ab end return ab.c end end do local function aa()
const ab = a.as()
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
end a.aW=function()local ab=a.cache.aW if not ab then ab={c=aa()}a.cache.aW=ab end return ab.c end end do local function aa()
const ab = a.as()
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
end a.aX=function()local ab=a.cache.aX if not ab then ab={c=aa()}a.cache.aX=ab end return ab.c end end do local function aa()
const ab = a.as()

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
end a.aY=function()local ab=a.cache.aY if not ab then ab={c=aa()}a.cache.aY=ab end return ab.c end end do local function aa()
const ab = a.as()
const ac = a.W()

return ab.Tab("Settings", ac.SettingsIcon, {
	ab.Folder("Movement", {
		ab.Switch("Твин (Tween) по маршруту", "route_tween", false, {
			Tooltip = "Плавное движение между точками. Возможна блокировка аккаунта.",
		}),
		ab.Slider("Скорость Tween", "route_tween_speed", 8, 60, 24, { ShowIf = { Id = "route_tween" } }),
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
end a.aZ=function()local ab=a.cache.aZ if not ab then ab={c=aa()}a.cache.aZ=ab end return ab.c end end do local function aa()
const ab = a.as()
const ac = a.f()

const ad = a.aa()
const ae = a.ab()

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
end a.a_=function()local ab=a.cache.a_ if not ab then ab={c=aa()}a.cache.a_=ab end return ab.c end end do local function aa()
return {
a.aR(),
a.aS(),
a.aT(),
a.aU(),
a.aV(),
a.aW(),
a.aX(),
a.aY(),
a.aZ(),
a.a_(),
nil,
}
end a.a0=function()local ab=a.cache.a0 if not ab then ab={c=aa()}a.cache.a0=ab end return ab.c end end do local function aa()
return "PTatlas"
end a.a1=function()local ab=a.cache.a1 if not ab then ab={c=aa()}a.cache.a1=ab end return ab.c end end do local function aa()
const ab = a.W()

const ac = Color3.fromRGB(44, 47, 61)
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
		ab.AddCorner(ai, 10)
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

const b = ae(ak, "Countdown", Enum.Font.GothamMedium, 11)
		b.AnchorPoint = Vector2.new(1, 0)
		b.TextXAlignment = Enum.TextXAlignment.Right
		b.TextYAlignment = Enum.TextYAlignment.Center
		b.Position = UDim2.new(1, -20, 0, -3)
		b.Size = UDim2.fromOffset(56, 18)

const c = Instance.new"ImageButton"
c.AnchorPoint = Vector2.new(1, 0)
		c.BackgroundTransparency = 1
		c.Image = ab.Indicator
		c.Rotation = 90
		c.Position = UDim2.fromScale(1, 0)
		c.Size = UDim2.fromOffset(16, 16)
		c.Parent = ak

const d = ae(aj, "Description", Enum.Font.Gotham, 12)
		d.AutomaticSize = Enum.AutomaticSize.Y
		d.Size = UDim2.fromScale(1, 0)
		d.TextWrapped = true

const e = af(ai, "Actions", 30)
		ab.AddListLayout(e, ad).FillDirection = Enum.FillDirection.Horizontal

const f = af(ai, "Progress", 3)
		f.BackgroundColor3 = ac
		f.BackgroundTransparency = 0
		ab.AddCorner(f, 2)

const g = af(f, "Fill", 3)
		g.BackgroundTransparency = 0
		ab.AddCorner(g, 2)
	end

return (ag

):Clone()
end

const function ai(aj, ak, al)
const b = Instance.new"TextButton"
b.AutoButtonColor = true
	b.BackgroundColor3 = if ak == 1 then ab.OriginalColor else ac
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamMedium
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 12
	b.Text = aj
	b.TextTruncate = Enum.TextTruncate.AtEnd

const c = ad * (al - 1)
	b.Size = UDim2.new(1 / al, -c / al, 1, 0)
	ab.AddCorner(b, 6)
	return b
end

return {
	CloneNotification = ah,
	CreateAction = ai,
}
end a.a2=function()local ab=a.cache.a2 if not ab then ab={c=aa()}a.cache.a2=ab end return ab.c end end do local function aa()
const ab = a.a2()
const ac = a.a()
.RunService
const ad = a.W()

const ae = {
	info = ad.OriginalColor,
	success = Color3.fromRGB(94, 196, 139),
	warning = Color3.fromRGB(240, 177, 79),
	error = Color3.fromRGB(234, 107, 112),
}

return function(af)
const ag = Instance.new"Frame"
ag.AnchorPoint = Vector2.new(0, 1)
	ag.BackgroundTransparency = 1
	ag.Position = UDim2.new(0, 12, 1, -12)
	ag.Size = UDim2.new(1, -24, 1, -24)
	ag.Parent = af

const ah = Instance.new"UISizeConstraint"
ah.MaxSize = Vector2.new(390, math.huge)
	ah.Parent = ag

const ai = Instance.new"UIListLayout"
ai.VerticalAlignment = Enum.VerticalAlignment.Bottom
	ai.HorizontalAlignment = Enum.HorizontalAlignment.Left
	ai.SortOrder = Enum.SortOrder.LayoutOrder
	ai.Padding = UDim.new(0, 8)
	ai.Parent = ag

const function aj(ak, al, b)
const c = ab.CloneNotification()
		const d = c.Progress
		const e = d.Fill

const f = (b and b.Type) or "info"
		e.BackgroundColor3 = ae[f] or ae.info

const g = if b then b.Actions else nil
		const h = if g then #g else 0
		c.Actions.Visible = h > 0

const i = (b and b.Duration) or 4
		const j = not (b and b.Persistent) and i > 0 and i < math.huge
		d.Visible = j

const k = c.Message
		k.Description.Text = al
		k.Description.Visible = al ~= ""

const l = k.Header
		l.Title.Text = ak
		l.Title.Size = UDim2.new(1, if j then -84 else -23, 0, 18)
		l.Countdown.Visible = j

const function m()
			if c.Parent then
				c:Destroy()
			end
		end

if g then
			for n, o in g do
				const p = ab.CreateAction(o.Text, n, h)
				p.Parent = c.Actions

p.Activated:Once(function()
					m()
					const q, r = pcall(o.Callback)

if not q then
						aj("Action Failed", `Notification action failed: {r}`, { Type = "error" })
					end
				end)
			end
		end

if j then
			const n = os.clock() + i
			local o = math.ceil(i)
			l.Countdown.Text = `{o}s`

const p = ac.Heartbeat:Connect(function()
				const p = n - os.clock()
				if p <= 0 then
					m()
					return
				end

e.Size = UDim2.fromScale(p / i, 1)
				const q = math.ceil(p)

if q ~= o then
					o = q
					l.Countdown.Text = `{o}s`
				end
			end)

c.Destroying:Once(function()
				p:Disconnect()
			end)
		end

l.ImageButton.Activated:Once(m)
		c.Parent = ag
		return m
	end

return aj
end
end a.a3=function()local ab=a.cache.a3 if not ab then ab={c=aa()}a.cache.a3=ab end return ab.c end end do local function aa()
const ab = a.W()
const ac = a.ag()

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
end a.a4=function()local ab=a.cache.a4 if not ab then ab={c=aa()}a.cache.a4=ab end return ab.c end end do local function aa()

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
local b = math.huge
local c = ac(typeof)
local d = ac(pairs)
local e = ac(assert)
local f = ac(tostring)
local g = ac(table.concat)
local h = ac(getmetatable)
local i = ac(rawget)
local j = ac(rawset)
local k = ah(" ", ab.spaces or 4)
local l

local m = {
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

local function n(o)
	local p, q, r = h(o)
	if not p or c(p) ~= "table" then
		return f(o)
	end

r = i(p, "__tostring")
	j(p, "__tostring", nil)
	q = f(o)
	j(p, "__tostring", r)
	return q
end

local function o(...)
	local p = {}

for q, r in d{ ... }do
		local s = c(r)
		local t = #p + 1
		if s == "string" then
			p[t] = ag('<font color="#00ff00">"%s"</font>', r)
		elseif s == "table" then
			p[t] = l(r, 0)
		else
			p[t] = n(r)
		end
	end

return g(p, ", ")
end

local function p(q)
	if al then
		local r = al(q)
		local s = {}

if r.nparams then
			for t = 1, r.nparams do
				s[t] = ag("p%d", t)
			end
			if r.isvararg then
				s[#s + 1] = "..."
			end
		end

return ag(
			'function (%s) --[[ Function Name: "%s" ]] end',
			g(s, ", "),
			r.namewhat or r.name or ""
		)
	end
	return "function () end"
end

local function q(r)
	local s = 1
	local t = {}
	while s <= #r do
		local u = af(r, s, s)
		if u == "\n" then
			t[s] = "\\n"
		elseif u == "\t" then
			t[s] = "\\t"
		elseif u == '"' then
			t[s] = '\\"'
		else
			local v = ai(u)
			if v < 32 or v > 126 then
				t[s] = ag("\\%d", v)
			else
				t[s] = u
			end
		end
		s = s + 1
	end
	return g(t)
end

local function r(s)
	if s == b then
		return "math.huge"
	elseif s == -b then
		return "-math.huge"
	end
	return n(s)
end

local function s(t, u)
	local v = c(t)
	local w = t

if v == "string" then
		if aj(t, "[^_%a%d]+") then
			w =
				ag(ab.highlighting and '<font color="#00ff00">"%s"</font>' or '"%s"', q(t))
		else
			return t
		end
	elseif v == "table" then
		u = u + 1
		w = l(t, u)
	elseif v == "number" or v == "boolean" then
		if ab.highlighting then
			w = ag('<font color="#ffff00">%s</font>', r(t))
		else
			w = r(t)
		end
	elseif v == "function" then
		w = p(t)
	elseif v == "Instance" then
		w = ak(t)
	else
		w = n(t)
	end

return ag("[%s]", w)
end

l = function(t, u, v)
	v = v or {}

if v[t] then
		return ag('"%s -- recursive table"', n(t))
	end

v[t] = true
	u = u or 0

local w = {}
	local x = ah(k, u)
	local y = ah(k, u + 1)

local z = 0
	for A, B in d(t) do
		local C = z + 1 ~= A
		local D = ag(C and "%s = " or "", s(A, u))
		local E = c(B)
		local F = #w + 1

if E == "string" then
			w[F] = ag(
				ab.highlighting and '%s%s<font color="#00ff00">"%s"</font>,\n' or '%s%s"%s",\n',
				y,
				D,
				q(B)
			)
		elseif E == "number" or E == "boolean" then
			w[F] = ag(
				ab.highlighting and '%s%s<font color="#ffff00">%s</font>,\n' or "%s%s%s,\n",
				y,
				D,
				r(B)
			)
		elseif E == "table" then
			w[F] =
				ag("%s%s%s,\n", y, D, l(B, u + 1, v))
		elseif E == "userdata" then
			w[F] = ag("%s%s newproxy(),\n", y, D)
		elseif E == "function" then
			w[F] = ag("%s%s%s,\n", y, D, p(B))
		elseif E == "Instance" then
			w[F] = ag("%s%s%s,\n", y, D, ak(B))
		elseif m[E] then
			w[F] = ag("%s%s%s.new(%s),\n", y, D, E, n(B))
		else
			w[F] = ag('%s%s"%s",\n', y, D, n(B))
		end

z = z + 1
	end

local A = w[#w]
	if A then
		w[#w] = `{af(A, 0, -3)}\n`
	end

if z > 0 then
		if u < 1 then
			return ag("{\n%s}", g(w))
		else
			return ag("{\n%s%s}", g(w), x)
		end
	else
		return "{}"
	end
end

local t = {}

t.Serialize=function(u)
if c(u) ~= "table" then
		error"invalid argument #1 to 'Serialize' (table expected)"
end
	e(c(u) == "table", "")
	return l(u)
end

t.FormatArguments=function(...)
return o(...)
end

t.FormatString=function(u)
if c(u) ~= "string" then
		error"invalid argument #1 to 'FormatString' (string expected)"
end
	return q(u)
end

t.UpdateConfig=function(u)
e(c(u) == "table", "invalid argument #1 to 'UpdateConfig' (table expected)")
	ab.spaces = u.spaces or 4
	ab.highlighting = u.highlighting
	k = ah(" ", ab.spaces or 4)
end

return t
end a.a5=function()local ab=a.cache.a5 if not ab then ab={c=aa()}a.cache.a5=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()
.RunService

const ad = a.a5()
const ae = a.a4()

const af = 30
const ag = Color3.new(1, 1, 1)
const ah = Color3.fromRGB(255, 230, 30)
const ai = Color3.fromRGB(255, 0, 0)
const aj = Color3.fromRGB(200, 200, 255)

const function ak(...)
	const al = select("#", ...)
	if al == 1 then return tostring((...)) end

const b = table.create(al)

for c = 1, al do
		b[c] = tostring(select(c, ...))
	end

return table.concat(b, " ")
end

return function(al, b)
	const c= {}
	const d= {}

local e
local f
local g = false

const function h()
return table.remove(c) or ae.CloneLogLabel()
	end

local i = true
	local j = false

const function k()
return al.CanvasPosition.Y >= al.AbsoluteCanvasSize.Y - al.AbsoluteWindowSize.Y - 1
	end

al:GetPropertyChangedSignal"CanvasPosition":Connect(function()
		i = k()
	end)

const function l()
		if j then
			return
		end

j = true
		ac.Heartbeat:Once(function()
			j = false
			const m = math.max(0, b.AbsoluteContentSize.Y - al.AbsoluteWindowSize.Y)
			al.CanvasPosition = Vector2.new(al.CanvasPosition.X, m)
			i = true
		end)
	end

const function m()
return i or k()
	end

const function n()
		for o, p in d do
			p.Parent = nil
			table.insert(c, p)
		end
		table.clear(d)

if e then
			e.Parent = nil
			table.insert(c, e)
			e = nil

f = nil
			g = false
		end
	end

const function o()
		const p = ab.Notify
const q = table.create(#d)

for r, s in d do
			local t = string.gsub(s.Text, '<font color="#00ff00">', "")
			t = string.gsub(t, '<font color="#ffff00">', "")
			t = string.gsub(t, "</font>", "")
			q[r] = t
		end

if #q == 0 then
			p("Console", "There is nothing to copy", { Type = "warning" })
			return
		end

const r, s = pcall(setclipboard, table.concat(q, "\n"))
		if r then
			p("Console", "Console output copied", { Type = "success" })
		else
			p("Console", `Copy failed: {s}`, { Type = "error" })
		end
	end

const function p(q, r)
		const s = m()
		local t = if #d == 0 then 1 else d[#d].LayoutOrder + 1

for u, v in q do
			const w = if #d == af then table.remove(d, 1) else nil
			const x = w or h()

x.LayoutOrder = t
			t += 1

x.TextColor3 = r
			x.Text = v

if not w then x.Parent = al end
			table.insert(d, x)
		end

if e then
			e.LayoutOrder = t
		end

if s then
			l()
		end
	end

const function q(r, s, ...)
		const t = `[{os.date"%X"}] [{r}] `
		const u = ak(...):split"\n"
u[1] = t .. u[1]
		p(u, s)
	end

const function r(...)

const s = select("#", ...)
		if s == 0 then return end

const t = `[{os.date"%X"}] [Table] `
		const u= {}

for v = 1, s do
			const w = select(v, ...)
			const x = tostring(if type(w) == "table" then ad.Serialize(w) else w)
			const y = x:split"\n"
y[1] = t .. y[1]

if #y >= af then

table.move(y, #y - af + 1, #y, 1, u)
			else
				const z = math.max(0, #u + #y - af)
				const A = #u - z

if z > 0 then

table.move(u, z + 1, #u, 1)
				end

table.move(y, 1, #y, A + 1, u)
			end
		end

p(u, aj)
	end

const function s(t, ...)
		const u = ak(...)
		if e and f == u then
			g = not t
			return
		end

if g and f then
			q("Info", ag, f)
		end

const v = e or h()
		if not e then
			v.LayoutOrder = if #d == 0 then 1 else d[#d].LayoutOrder + 1
			v.TextColor3 = ag
			e = v
		end

v.Text = u
		g = not t
		f = u

if not v.Parent then
			const w = m()
			v.Parent = al

if w then
				l()
			end
		end
	end

return {
		Clear = n,
		Copy = o,
		Log = function(...) q("Info", ag, ...) end,
		Warn = function(...) q("Warn", ah, ...) end,
		Error = function(...) q("Error", ai, ...) end,
		Table = r,
		Status = s,
	}
end
end a.a6=function()local ab=a.cache.a6 if not ab then ab={c=aa()}a.cache.a6=ab end return ab.c end end do local function aa()
const ab = a.af()
const ac = a.a4()
const ad = a.a6()

const ae = a.a()
const af = ae.GuiService
const ag = 8

return function(ah, ai)
const aj = ac.CreateConsole()
	const ak = aj.Main

const al = Vector2.new(450, ai.AbsoluteSize.Y)
	const b = ab(ak, "PTatlas Console", ah, al, Vector2.new(300, 180))

const c = ad(aj.Box, aj.Layout)
	aj.CopyButton.Activated:Connect(c.Copy)
	aj.ClearButton.Activated:Connect(c.Clear)

const function d()
		if ak.Visible then
			ak.Visible = false
		else
			const e = b.SetSize(b.GetExpandedSize().X, ai.AbsoluteSize.Y)
			const f = e.X

const g = ah.AbsoluteSize
			const h = ai.AbsolutePosition.X + ai.AbsoluteSize.X + ag
			const i = math.clamp(h, ag, math.max(ag, g.X - f - ag))

ak.Position = UDim2.fromOffset(i, ai.AbsolutePosition.Y + af:GetGuiInset().Y)
			ak.Visible = true
		end
	end

const e= {
		Toggle = d,

Log = c.Log,
		Warn = c.Warn,
		Error = c.Error,
		Table = c.Table,
		Status = c.Status,
	}

ak.Parent = ah
	return e
end
end a.a7=function()local ab=a.cache.a7 if not ab then ab={c=aa()}a.cache.a7=ab end return ab.c end end do local function aa()
const ab = a.ad()
const ac = a.W()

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
end a.a8=function()local ab=a.cache.a8 if not ab then ab={c=aa()}a.cache.a8=ab end return ab.c end end do local function aa()

const ab= {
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
}

return function(ac)
return ab[ac] or (ac:gsub("^Planter (%d+)$", "Горшок %1"))
end
end a.a9=function()local ab=a.cache.a9 if not ab then ab={c=aa()}a.cache.a9=ab end return ab.c end end do local function aa()
const ab = a.a9()
a.b()
const ad = a.f()
const ae = a.ad()

const af = a.W()
const ag = af.AddCorner
const ah = af.AddPadding
const ai = af.AddListLayout

const aj = 23

local ak
local al

local b
local c

const function d()
	if ak then
		return ak:Clone()
	end

const e = (Instance.new"TextButton")
e.AutoButtonColor = false
	e.BackgroundColor3 = Color3.new(1, 1, 1)
	e.BackgroundTransparency = 1
	e.BorderSizePixel = 0
	e.Text = ""
	e.ClipsDescendants = true
	e.Size = UDim2.new(1, 0, 0, 26)
	ag(e, 4)

const f = Instance.new"ImageLabel"
f.BackgroundTransparency = 1
	f.Position = UDim2.fromOffset(10, 6)
	f.Size = UDim2.fromOffset(14, 14)
	f.Parent = e

const g = Instance.new"TextLabel"
g.BackgroundTransparency = 1
	g.Font = Enum.Font.GothamMedium
	g.TextColor3 = af.Muted
	f.ImageColor3 = af.Muted
	g.TextSize = 12
	g.TextXAlignment = Enum.TextXAlignment.Left
	g.Position = UDim2.fromOffset(34, 0)
	g.Size = UDim2.fromOffset(94, 26)
	g.Parent = e

ak = e
	return e:Clone()
end

const function e()
	if al then
		return al:Clone()
	end

const f = (Instance.new"ScrollingFrame")
f.AutomaticCanvasSize = Enum.AutomaticSize.Y
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.CanvasSize = UDim2.new()
	f.ScrollBarThickness = 2
	f.ScrollBarImageTransparency = 0.6
	f.ScrollBarImageColor3 = af.Muted
	f.ScrollingDirection = Enum.ScrollingDirection.Y
	f.VerticalScrollBarInset = Enum.ScrollBarInset.None
	f.Size = UDim2.fromScale(1, 1)
	ah(f, { Bottom = 8, Top = 2, Left = 5, Right = 5 })

const g = Instance.new"Frame"
g.BackgroundTransparency = 1
	g.BorderSizePixel = 0
	g.Size = UDim2.fromScale(1, 0)
	g.AutomaticSize = Enum.AutomaticSize.Y
	ai(g, 7)
	g.Parent = f

al = f
	return f:Clone()
end

const function f()
if b then
		return b:Clone()
	end

const g = Instance.new"ScrollingFrame"
g.ScrollingDirection = Enum.ScrollingDirection.X
	g.ScrollBarThickness = 0
	g.AutomaticCanvasSize = Enum.AutomaticSize.X
	g.CanvasSize = UDim2.new()
	g.BackgroundTransparency = 1
	g.BorderSizePixel = 0
	g.ClipsDescendants = true
	g.Size = UDim2.fromScale(1, 1)
	g.Visible = false
	ai(g, 2).FillDirection = Enum.FillDirection.Horizontal

b = g
	return g:Clone()
end

const function g()
if c then
		return c:Clone()
	end

const h = Instance.new"TextButton"
h.AutoButtonColor = false
	h.AutomaticSize = Enum.AutomaticSize.X
	h.BackgroundColor3 = af.FolderColor
	h.BorderSizePixel = 0
	h.Font = Enum.Font.GothamMedium
	h.TextColor3 = af.Muted
	h.TextSize = 12
	h.Size = UDim2.fromOffset(0, aj)
	ag(h, 4)
	ah(h, { Left = 8, Right = 8 })

c = h
	return h:Clone()
end

const function h(i, j)

if not i.Parent then
		return
	end

ae.Play(i, af.Tween16, {
		BackgroundTransparency = j,
	})
end

const function i(j, k, l)
	j.Visible = l
	j.Parent = if l then k else nil
end

return function(j, k, l, m, n)
	const o = d()
	o.TextLabel.Text = ab(k)
	o.ImageLabel.Image = l or ""
	if k == "Farming" or k == "Webhook" then
		const p = Instance.new"TextLabel"
p.BackgroundTransparency = 1
		p.Size = UDim2.new(1, 0, 0, 21)
		p.Font = Enum.Font.GothamMedium
		p.TextSize = 10
		p.TextXAlignment = Enum.TextXAlignment.Left
		p.TextColor3 = Color3.fromRGB(154, 154, 154)
		p.Text = if k == "Farming" then "   АКТИВНОСТИ" else "   ИНСТРУМЕНТЫ"
		p.Visible = j.TabButtons.Size.X.Offset > 40
		p.Parent = j.TabButtons
	end
	const p = Instance.new"Frame"
p.BorderSizePixel = 0
	p.Name = "ActiveTab"
	p.AnchorPoint = Vector2.new(0, 0.5)
	p.Size = UDim2.fromOffset(3, 0)
	p.Position = UDim2.fromScale(0, 0.5)
	p.BackgroundTransparency = 1
	af.BindMainColor(p)
	ag(p, 2)
	p.Parent = o
	o.Parent = j.TabButtons

const q = j.Tabs
	const r = #q + 1

const s = if n then f() else nil

if s then
		s.Parent = j.Navigation
	end

const t= {}
	const u= {}
	const v= {}
	local w

const x = e()
	x.Visible = false
	local y

if m then
		const z = e()
		z.Visible = false
		y = z
	end

j.Main.Destroying:Once(function()
		x:Destroy()
		if y then
			y:Destroy()
		end
	end)

o.MouseEnter:Connect(function()
		const z = ad.SelectedTab
		if not z or z.Index ~= r then
			h(o, 0.9)
		end
	end)

o.MouseLeave:Connect(function()
		const z = ad.SelectedTab
		if not z or z.Index ~= r then
			h(o, 1)
		end
	end)

const function z(A)
		if not y then
			return
		end

const B = A == true
		x.Size = UDim2.fromScale(if B then 0.5 else 1, 1)
		y.Position = UDim2.fromScale(0.5, 0)
		y.Size = UDim2.fromScale(0.5, 1)
		i(y, j.Content, x.Visible and B)

for C, D in t do
			D.SetLayout(B)
		end
	end

const function A()
		if not s or not w or not s.Visible then
			return
		end
		const B = w.Button
		const C = B.AbsolutePosition.X - s.AbsolutePosition.X
		const D = C + B.AbsoluteSize.X - s.AbsoluteWindowSize.X
		if C < 0 or D > 0 then
			s.CanvasPosition = Vector2.new(math.max(0, s.CanvasPosition.X + (if C < 0 then C else D)), 0)
		end
	end

const function B(C, D)
		const E = w == C
		ae.Play(C.Button, af.Tween16, {
			BackgroundColor3 = if E or D then af.ObjectLightColor else af.FolderColor,
			BackgroundTransparency = if D and not E then 0.3 else 0,
			TextColor3 = if E then af.Text else af.Muted,
		})
	end

const function C(D)
		if w == D then
			return
		end
		const E = w
		w = D
		if x.Visible and E and D then
			ae.Reveal(j.Content, true)
		end

for F, G in v do
			if G == E or G == D then
				B(G, false)
				for H, I in G.Folders do
					I.SetFiltered(G ~= D)
				end
			end
		end

task.defer(A)
		x.CanvasPosition = Vector2.new()
		if y then
			y.CanvasPosition = Vector2.new()
		end
	end

const function D()
		for E, F in v do
			if F.Button.Visible then
				C(F)
				return
			end
		end

C(nil)
	end

const function E(F, G)
		const H = g()
		H.Text = ab(F)
		H.Parent = s

const I= { Button = H, Folders = G }
		table.insert(v, I)

H.MouseEnter:Connect(function()
			B(I, true)
		end)
		H.MouseLeave:Connect(function()
			B(I, false)
		end)

const function J()
			local K = false
			for L, M in G do
				if not M.IsHidden() then
					K = true
					break
				end
			end

H.Visible = K
			if (not K and w == I) or (K and not w) then
				D()
			end
		end

for K, L in G do
			u[L] = I
			L.SetFiltered(true)
			L.OnAvailabilityChanged(J)
		end
		J()

H.Activated:Connect(function()
			C(I)
		end)
	end

const function F(G)
		const H = u[G]

if H and not G.IsHidden() then
			C(H)
		end
	end

const function G(H)
		if s then
			s.Visible = H
			if H then
				task.defer(A)
			end
		end

if y then
			i(y, j.Content, H and ad.Desktop == true)
		end

i(x, j.Content, H)
		if H then
			j.SetSection(k, s ~= nil)
		end
		if o.Parent then
			ae.Play(p, ae.Enter, {
				Size = UDim2.fromOffset(3, if H then 16 else 0),
				BackgroundTransparency = if H then 0 else 1,
			})
			o.TextLabel.Font = if H then Enum.Font.GothamBold else Enum.Font.GothamMedium
			ae.Play(o.TextLabel, af.Tween16, {
				TextColor3 = if H then Color3.new(1, 1, 1) else af.Muted,
			})
			ae.Play(o.ImageLabel, af.Tween16, {
				ImageColor3 = if H then Color3.fromRGB(209, 209, 209) else af.Muted,
			})
			h(o, if H then 0.91 else 1)
		end
	end

const function H()
		const I = ad.SelectedTab
		z(ad.Desktop)

if I then
			if I.Index ~= r then
				const J = q[I.Index]

if J then
					J.SetVisible(false)
				end
			end

I.Name = k
			I.Index = r
		else
			ad.SelectedTab = {
				Name = k,
				Index = r,
			}
		end

G(true)
	end

if #q == 1 then H() end
	o.Activated:Connect(H)

const I= {
		Folders = t,
		Button = o,
		Left = x,
		Right = y,

AddNavGroup = E,
		SelectGroup = F,

SetVisible = G,
		SetLayout = z,
		Select = H,
	}

z(ad.Desktop)
	table.insert(q, I)
	return I
end
end a.ba=function()local ab=a.cache.ba if not ab then ab={c=aa()}a.cache.ba=ab end return ab.c end end do local function aa()
const ab = a.ad()
const ac = a.W()
const ad = ac.AddCorner
const ae = ac.AddPadding
local af

const function ag(ah, ai, aj)
	const ak = Instance.new"TextButton"
ak.Text = ai
	ak.Font = Enum.Font.GothamMedium
	ak.TextSize = 11
	ak.TextColor3 = ac.Text
	ak.BackgroundColor3 = ac.ObjectLightColor
	ak.BorderSizePixel = 0
	ak.Size = UDim2.fromOffset(48, 20)
	ak.Position = UDim2.new(1, aj, 0, 36)
	ad(ak, 4)
	ab.Button(ak)
	ak.Parent = ah
	return ak
end

const function ah(ai)
	const aj = Instance.new"Frame"
aj.BackgroundTransparency = 1
	aj.Position = UDim2.fromOffset(5, 2)
	aj.Size = UDim2.new(1, -10, 0, 60)
	aj.Visible = false
	aj.Parent = ai

const ak = Instance.new"TextBox"
ak.BackgroundColor3 = ac.ObjectColor
	ak.BorderSizePixel = 0
	ak.ClearTextOnFocus = false
	ak.Font = Enum.Font.GothamMedium
	ak.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
	ak.PlaceholderText = "Поиск по вкладкам и настройкам…"
	ak.TextColor3 = Color3.fromRGB(200, 200, 200)
	ak.TextSize = 13
	ak.TextXAlignment = Enum.TextXAlignment.Left
	ak.Size = UDim2.new(1, 0, 0, 30)
	ad(ak, 4)
	ae(ak, { Left = 7 })
	ab.Focus(ak, ak)
	ak.Parent = aj

const al = Instance.new"TextLabel"
al.BackgroundTransparency = 1
	al.Font = Enum.Font.GothamMedium
	al.TextColor3 = Color3.fromRGB(200, 200, 200)
	al.TextSize = 11
	al.TextXAlignment = Enum.TextXAlignment.Left
	al.Text = "Введите название или раздел."
	al.Size = UDim2.new(1, -15, 0, 16)
	al.Position = UDim2.fromOffset(2, 38)
	al.TextTruncate = Enum.TextTruncate.AtEnd
	al.Parent = aj

return {
		Header = aj,
		Previous = ag(aj, "Prev", -101),
		Next = ag(aj, "Next", -48),
		TextBox = ak,
		TextLabel = al,
	}
end

const function ai()
	if not af then
		const aj = Instance.new"TextButton"
aj.AutoButtonColor = false
		aj.BackgroundColor3 = ac.FolderColor
		aj.BackgroundTransparency = 0
		aj.BorderSizePixel = 0
		aj.Text = ""
		aj.Size = UDim2.new(1, 0, 0, 44)
		ad(aj, 4)

const ak = Instance.new"UIStroke"
ak.Name = "SelectionOutline"
		ak.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ak.Thickness = 2
		ak.Enabled = false
		ak.Parent = aj

const al = Instance.new"TextLabel"
al.Name = "Title"
		al.BackgroundTransparency = 1
		al.Font = Enum.Font.GothamMedium
		al.TextColor3 = Color3.fromRGB(200, 200, 200)
		al.TextSize = 13
		al.Font = Enum.Font.GothamBold
		al.TextTruncate = Enum.TextTruncate.AtEnd
		al.TextXAlignment = Enum.TextXAlignment.Left
		al.Position = UDim2.fromOffset(10, 4)
		al.Size = UDim2.new(0.68, -26, 0, 18)
		al.Parent = aj

const b = Instance.new"TextLabel"
b.Name = "Path"
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.Gotham
		b.TextColor3 = Color3.fromRGB(165, 165, 165)
		b.TextTransparency = 0.1
		b.TextSize = 11
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Position = UDim2.fromOffset(10, 23)
		b.Size = UDim2.new(0.68, -26, 0, 16)
		b.Parent = aj

const c = Instance.new"TextLabel"
c.Name = "Value"
		c.BackgroundColor3 = ac.ObjectLightColor
		c.BorderSizePixel = 0
		c.Font = Enum.Font.GothamMedium
		c.TextColor3 = Color3.fromRGB(200, 200, 200)
		c.TextSize = 12
		c.TextTruncate = Enum.TextTruncate.AtEnd
		c.Position = UDim2.new(0.68, -8, 0.25, 0)
		c.Size = UDim2.new(0.32, -26, 0.5, 0)
		ad(c, 4)
		c.Parent = aj

const d = Instance.new"TextButton"
d.Name = "Back"
		d.AutoButtonColor = false
		d.BackgroundTransparency = 1
		d.Text = ""
		d.Position = UDim2.new(1, -26, 0.5, -8)
		d.Size = UDim2.fromOffset(16, 16)
		d.Parent = aj

for e = 1, 2 do
			const f = Instance.new"Frame"
f.Name = "Stroke"
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.BackgroundColor3 = Color3.fromRGB(171, 171, 171)
			f.BorderSizePixel = 0
			f.Rotation = if e == 1 then 231 else 129
			f.Position = UDim2.fromOffset(8, if e == 1 then 6 else 10)
			f.Size = UDim2.fromOffset(6, 1)
			f.Parent = d
		end

af = aj
	end

return (af

):Clone()
end

return {
	CreateContents = ah,
	CloneResult = ai,
}
end a.bb=function()local ab=a.cache.bb if not ab then ab={c=aa()}a.cache.bb=ab end return ab.c end end do local function aa()

const ab= {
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
end a.bc=function()local ab=a.cache.bc if not ab then ab={c=aa()}a.cache.bc=ab end return ab.c end end do local function aa()
const ab = a.a9()

const function ac(ad)
const ae = ad:split" / "
for af, ag in ae do
		ae[af] = ab(ag)
	end
	return table.concat(ae, " / ")
end

const ad = a.ad()
a.b()
const af = a.f()
const ag = a.h().Values

const ah = a.a()
.UserInputService
const ai = a.e()

const aj = a.ba()

const ak = a.W()
const al = a.bb()

const b = a.bc()

const c = 24

const function d()
const e = af.SelectedTab
	return e ~= nil and e.Name == "Search"
end

return function(e)
const f = aj(e, "Search")
	f.Button:Destroy()

const g = f.Left
	g.Position = UDim2.fromOffset(0, 62)
	g.Size = UDim2.new(1, 0, 1, -62)
	const h = g.Frame
	const i = al.CreateContents(e.Content)
	g:GetPropertyChangedSignal"Visible":Connect(function()
		i.Header.Visible = g.Visible
		if not g.Visible then
			i.TextBox:ReleaseFocus()
		end
	end)
	const j = i.TextLabel
	const k = i.TextBox

const l= {}
	const m= {}

const n= {}

local o
local p, q = "", 0
	local r, s = 0, 0
	const t= {}

const function u(v)
		const w = q
		q = v

if w ~= 0 then
			l[w].SelectionOutline.Enabled = false
		end

if v ~= 0 then
			const x = l[v]
			x.SelectionOutline.Color = ak.MainColor()
			x.SelectionOutline.Enabled = true

const y = g.AbsoluteWindowSize.Y
			const z = x.AbsolutePosition.Y - g.AbsolutePosition.Y
			const A = z + x.AbsoluteSize.Y

if z < 0 or A > y then
				const B = if z < 0 or x.AbsoluteSize.Y >= y then z else A - y
				const C = math.max(0, g.AbsoluteCanvasSize.Y - y)

const D = g.CanvasPosition
				g.CanvasPosition = Vector2.new(D.X, math.clamp(D.Y + B, 0, C))
			end
		end
	end

const function v(w)
		const x = m[w]
		if x and x.IsAvailable() then
			o = nil
			k:ReleaseFocus()
			x.NavigateTo()
		end
	end

const function w(x)
		u(0)
		g.CanvasPosition = Vector2.new()
		s = x
		const y = r
		const z = #t
		r = math.min(c, z - s)
		for A = 1, r do
			const B = t[s + A].Item
			local C = l[A]

if not C then
				const D = al.CloneResult()
				C = D

D.LayoutOrder = A + 2
				D.Parent = h
				l[A] = D

const function E()
					v(A)
				end

D.Activated:Connect(E)
				D.Back.Activated:Connect(E)

D.MouseEnter:Connect(function()
					ad.Play(D, ak.Tween12, { BackgroundColor3 = ak.ObjectLightColor })
				end)
				D.MouseLeave:Connect(function()
					ad.Play(D, ak.Tween16, { BackgroundColor3 = ak.FolderColor })
				end)
			end

if m[A] ~= B then
				m[A] = B
				C.Visible = true
				C.Path.Text = ac(B.Path)
				C.Title.Text = ab(B.Title)
			end

const D = B.ID

const E = if D and B.Kind ~= "TextBox" then ag[D] else nil

if E == nil then
				C.Value.Text = ab(B.Kind)
			elseif type(E) == "boolean" then
				C.Value.Text = if E then "Вкл" else "Выкл"
			elseif type(E) == "table" then
				const F = {}
				for G, H in E do
					if H then
						table.insert(F, G)
					end
				end

table.sort(F)
				C.Value.Text = if #F > 0 then table.concat(F, ", ") else "Нет"
			else
				C.Value.Text = tostring(E)
			end
		end

const A = z > c
		i.Previous.Visible = A
		i.Next.Visible = A
		i.Previous.Interactable = s > 0
		i.Next.Interactable = s + r < z
		i.Previous.TextTransparency = if s > 0 then 0 else 0.6
		i.Next.TextTransparency = if s + r < z then 0 else 0.6
		j.Size = UDim2.new(1, if A then -110 else -4, 0, 16)
		j.Text = if p == ""
			then "↑ ↓ Выбор   ·   Enter Открыть   ·   Esc Назад"
			elseif z == 0 then "Ничего не найдено. Измените запрос."
			elseif A then `{s + 1}–{s + r} из {z}`
			elseif z == 1 then "1 результат   ·   Enter Открыть"
			else `Найдено {z}   ·   Enter Открыть`

for B = r + 1, y do
			l[B].Visible = false
			m[B] = nil
		end
	end

i.Previous.Activated:Connect(function()
		if s > 0 then
			w(s - c)
		end
	end)
	i.Next.Activated:Connect(function()
		if s + r < #t then
			w(s + c)
		end
	end)

const function x()
		const y = b.Parse(p)
		const z = table.concat(y, " ")
		table.clear(t)
		for A, B in n do
			local C = if #y == 0
				then (if B.Item.Kind == "Page" then 0 else nil)
				else b.Score(B.Title, B.Context, y, z)
			if C and B.Item.IsAvailable() then
				B.Rank = C
				table.insert(t, B)
			end
		end
		table.sort(t, function(A, B)
			if A.Rank == B.Rank then
				return A.Order < B.Order
			end
			return A.Rank < B.Rank
		end)

w(0)
	end

const function y()
		k:ReleaseFocus()
		if d() and o then
			const z = o
			o = nil
			z.Select()
		end
	end

k.FocusLost:Connect(function(z)
		const A = if q == 0 then 1 else q
		u(0)

if z and d() then
			v(A)
		end
	end)

ai.Add("search_navigation", ah.InputBegan:Connect(function(z)
		const A = z.KeyCode
		if (A == Enum.KeyCode.Tab or A == Enum.KeyCode.Up or A == Enum.KeyCode.Down)
			and d() and k:IsFocused() then
			const B = r

if B > 0 then
				const C = A == Enum.KeyCode.Up or (A == Enum.KeyCode.Tab and (
					ah:IsKeyDown(Enum.KeyCode.LeftShift)
					or ah:IsKeyDown(Enum.KeyCode.RightShift)))

if C and q <= 1 then
					w(if s > 0 then s - c else math.floor((#t - 1) / c) * c)
					u(r)
				elseif not C and q == B then
					w(if s + B < #t then s + B else 0)
					u(1)
				else
					u(q + (if C then -1 else 1))
				end
			end
		end
	end))

k:GetPropertyChangedSignal"Text":Connect(function()
		const z = k.Text
		const A, B = z:gsub("\t", "")

if B > 0 then
			const C = k.CursorPosition
			k.Text = A

if C > 0 then
local D, E =z:sub(1, C - 1):gsub("\t", "")
				k.CursorPosition = C - E
			end
		end

const C = string.lower(A:match"^%s*(.-)%s*$"or "")
		if C ~= p then
			p = C
			x()
		end
	end)

const function z()
		if d() then
			y()
		else
			const A = af.SelectedTab
			o = if A then e.Tabs[A.Index] else nil
			f.Select()
			i.Header.Visible = true

p = ""
			k.Text = ""
			x()
			k:CaptureFocus()
		end
	end

const function A(B)
		table.clear(n)
		for C, D in B do
			n[C] = {
				Item = D,
				Order = C,
				Rank = 0,
				Title = b.Normalize(D.Title .. " " .. ab(D.Title)),
				Context = b.Normalize(D.Path .. " " .. ac(D.Path) .. " " .. (D.ID or "")),
			}
		end
	end

return {
		TextBox = k,
		IsOpen = d,
		Close = y,

Toggle = z,
		SetItems = A,
	}
end
end a.bd=function()local ab=a.cache.bd if not ab then ab={c=aa()}a.cache.bd=ab end return ab.c end end do local function aa()

const ab = a.W()
const ac = Color3.fromHex"DADADA"
const ad = Color3.fromHex"FFFFFF"
const ae = Color3.fromHex"AAAAAA"

return function(af, ag)
	const ah = Instance.new"Frame"
ah.Name = "PTatlas"
	ah.BackgroundTransparency = 1
	ah.Size = UDim2.fromOffset(ag, ag)

const function ai(aj, ak, al, b, c)
		const d = Instance.new"Frame"
d.BackgroundColor3 = aj
		d.BorderSizePixel = 0
		d.Position = UDim2.fromScale(ak / 64, al / 64)
		d.Size = UDim2.fromScale(b / 64, c / 64)
		d.Parent = ah
		return d
	end

const function aj(ak, al, b, c)
		const d, e = b - ak, c - al
		const f = ai(ac, (ak + b) / 2, (al + c) / 2, math.sqrt(d * d + e * e) + 5, 5)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Rotation = math.deg(math.atan2(e, d))
		ab.AddCorner(f, ag / 20)
	end
	aj(32, 4, 56, 18)
	aj(56, 18, 56, 46)
	aj(56, 46, 32, 60)
	aj(32, 60, 8, 46)
	aj(8, 46, 8, 18)
	aj(8, 18, 32, 4)

ai(ad, 15, 21, 6, 23)
	ai(ad, 20, 21, 9, 5)
	ai(ad, 27, 24, 5, 10)
	ai(ad, 20, 32, 9, 5)

for ak, al in { 24, 34 } do
		const b = ai(ad, 29, al, math.sqrt(18), math.sqrt(18))
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Rotation = 45
	end
	ai(ae, 35, 21, 15, 5)
	ai(ae, 40, 25, 6, 19)
	ah.Parent = af
	return ah
end
end a.be=function()local ab=a.cache.be if not ab then ab={c=aa()}a.cache.be=ab end return ab.c end end do local function aa()
const ab = a.be()
const ac = a.W()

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
end a.bf=function()local ab=a.cache.bf if not ab then ab={c=aa()}a.cache.bf=ab end return ab.c end end do local function aa()
const ab = a.a9()
const ac = a.ad()
const ad = a.be()
const ae = a.a()
const af = a.W()
const ag = a.af()
const ah = a.ag()

const ai = 46
const aj = 154

const function ak(al, b, c, d)
	const e = Instance.new"TextLabel"
e.Text = b
	e.BackgroundTransparency = 1
	e.Font = Enum.Font.GothamBold
	e.TextSize = c
	e.TextColor3 = Color3.fromRGB(243, 243, 243)
	e.TextXAlignment = Enum.TextXAlignment.Left
	e.Position = UDim2.fromOffset(d, 0)
	e.Size = UDim2.new(1, -d, 1, 0)
	e.Parent = al
	return e
end

return function(al, b, c, d)
	const e = Instance.new"Frame"
e.BackgroundColor3 = af.BackgroundColor
	e.BorderSizePixel = 0
	af.AddCorner(e, 9)
	af.AddBorder(e, Color3.fromRGB(39, 39, 39))
	e.Parent = al

const f = Instance.new"Frame"
f.Name = "Viewport"
	f.ClipsDescendants = true
	f.BackgroundTransparency = 1
	f.Parent = e

const g = Instance.new"Frame"
g.Name = "Content"
	g.Size = UDim2.fromScale(1, 1)
	g.BackgroundTransparency = 1
	g.Parent = f

const h = Instance.new"ScrollingFrame"
h.Name = "Sidebar"
	h.AutomaticCanvasSize = Enum.AutomaticSize.Y
	h.BackgroundTransparency = 1
	h.BorderSizePixel = 0
	h.CanvasSize = UDim2.new()
	h.ScrollBarThickness = 0
	h.ScrollingDirection = Enum.ScrollingDirection.Y
	h.Position = UDim2.fromOffset(8, ai + 32)
	af.AddPadding(h, { Bottom = 8 })
	af.AddListLayout(h, 2)
	h.Parent = al

const i = ah(al, "", UDim2.fromOffset(8, ai))
	i.Name = "Search"
	i.BackgroundTransparency = 0
	i.ClipsDescendants = true
	const j = Instance.new"Frame"
j.BackgroundTransparency = 1
	j.Size = UDim2.fromOffset(9, 9)
	j.Position = UDim2.fromOffset(11, 7)
	af.AddCorner(j, 6)
	af.AddBorder(j, af.Muted)
	j.Parent = i
	const k = Instance.new"Frame"
k.BorderSizePixel = 0
	k.BackgroundColor3 = af.Muted
	k.Size = UDim2.fromOffset(6, 1)
	k.Position = UDim2.fromOffset(7, 9)
	k.Rotation = 45
	k.Parent = j
	const l = ak(i, "Поиск", 12, 29)
	l.Font = Enum.Font.GothamMedium
	l.TextColor3 = af.Muted
	const m = ak(i, "Ctrl K", 10, 0)
	m.TextXAlignment = Enum.TextXAlignment.Center
	m.TextColor3 = af.Muted
	m.BackgroundColor3 = af.ObjectLightColor
	m.BackgroundTransparency = 0
	m.Position = UDim2.new(1, -47, 0, 5)
	m.Size = UDim2.fromOffset(40, 16)
	af.AddCorner(m, 4)

local n = false
	local o = true
	local p
local q
local r
const s = ag(al, c, b, Vector2.new(760, 474), Vector2.new(440, 280), {
		HeaderHeight = ai,
		OnSizeChanged = function(s)
			q(s)
		end,
		OnCollapsed = function(s)
			n = s
			if not s then
				o = true
				ac.Reveal(g)
			end
			r()
		end,
	})
	al.Position = af.CenteredPosition(b.AbsoluteSize, s.GetExpandedSize())
	const t = s.Bar
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0, ai)
	t.ImageButton.Size = UDim2.fromOffset(14, 14)
	t.ImageButton.Position = UDim2.new(1, -32, 0, 19)
	t.ImageButton.ImageTransparency = 0.4
	const u = ad(t, 32)
	u.Position = UDim2.fromOffset(9, 7)
	u.MouseEnter:Connect(function()
		if ac.Enabled() then
			ac.Play(u, ac.Enter, { Rotation = -10})
		end
	end)
	u.MouseLeave:Connect(function()
		ac.Play(u, ac.Enter, { Rotation = 0 })
	end)
	const v = t.TextLabel
	v.Size = UDim2.fromOffset(aj - 50, ai)
	v.TextSize = 15
	v.Position = UDim2.fromOffset(47, 0)
	v.TextTruncate = Enum.TextTruncate.AtEnd
	const w = ak(t, "", 15, 0)
	w.Size = UDim2.fromOffset(88, ai)
	w.TextTruncate = Enum.TextTruncate.AtEnd

const x = Instance.new"Frame"
x.Name = "Navigation"
	x.BackgroundTransparency = 1
	x.Parent = al
	local y = false

const z = ah(t, "", UDim2.new(1, -121, 0, 15))
	z.Name = "Cursor"
	z.Size = UDim2.fromOffset(78, 20)
	z.TextSize = 10
	z.Visible = ae.UserInputService.MouseEnabled
	r = function()
		const A = al.Visible and b.Enabled and not n
		z.Modal = A and o and ae.UserInputService.MouseEnabled
		z.Text = if o then "Курсор F8" else "Камера F8"
		z.TextColor3 = if o then Color3.fromRGB(213, 213, 213) else af.Muted
		z.Visible = ae.UserInputService.MouseEnabled and not n
		x.Visible = y and not n
		f.Visible = not n
		h.Visible = not n
		i.Visible = not n
	end
	const function A()
		if al.Visible and not n and z.Visible then
			o = not o
			r()
		end
	end
	z.Activated:Connect(A)
	al:GetPropertyChangedSignal"Visible":Connect(function()
		if al.Visible then
			o = true
			if not n then
				ac.Reveal(g)
			end
		end
		r()
	end)
	b:GetPropertyChangedSignal"Enabled":Connect(r)
	r()

const function B(C)
		const D = if p then 50 else aj
		const E = y and C.X - D < 558
		const F = if E then 29 else 0
		x.Position = if E then UDim2.fromOffset(D + 12, ai) else UDim2.fromOffset(D + 100, 13)
		x.Size = UDim2.new(1, -D - (if E then 26 else 228), 0, 24)
		x.Visible = y and not n
		f.Position = UDim2.fromOffset(8, ai - 6 + F)
		f.Size = UDim2.new(1, -16, 1, -ai + 2 - F)
	end

q = function(C)
		const D = C.X < 540
		if p ~= D then
			p = D
			const E = if D then 50 else aj
			e.Position = UDim2.fromOffset(E, 6)
			e.Size = UDim2.new(1, -E - 6, 1, -12)
			h.Size = UDim2.new(0, E - 16, 1, -ai - 38)
			i.Size = UDim2.fromOffset(E - 16, 26)
			v.Visible = not D
			l.Visible = not D
			m.Visible = not D
			w.Position = UDim2.fromOffset(E + 14, 2)
			for F, G in h:GetChildren() do
				if G:IsA"TextLabel"then
					G.Visible = not D
				end
			end
		end
		B(C)
		d(C)
	end
	q(s.GetExpandedSize())
	b:GetPropertyChangedSignal"AbsoluteSize":Connect(function()
		const C = s.GetExpandedSize()
		const D = s.SetSize(C.X, C.Y)
		const E = b.AbsoluteSize
		al.Position = UDim2.fromOffset(
			math.clamp(al.Position.X.Offset, 0, math.max(0, E.X - D.X)),
			math.clamp(al.Position.Y.Offset, 0, math.max(0, E.Y - D.Y))
		)
	end)

return {
		Tabs = h,
		Content = g,
		Navigation = x,
		Search = i,
		Cursor = z,
		SetSection = function(C, D)
			if w.Text ~= C then
				w.Text = ab(C)
				if ac.Enabled() then
					w.TextTransparency = 0.6
					ac.Play(w, af.Tween16, { TextTransparency = 0 })
					ac.Reveal(g)
				end
				ac.Play(i, af.Tween16, {
					BackgroundColor3 = if C == "Search" then af.ObjectLightColor else af.ObjectColor,
				})
			end
			y = D
			B(s.GetExpandedSize())
		end,
		SetTitle = function(C)
			v.Text = if C and C:match"%S"then C else c
		end,
		ToggleCursor = A,
		Open = function()
			al.Visible = true
			s.SetCollapsed(false)
			o = true
			r()
		end,
	}
end
end a.bg=function()local ab=a.cache.bg if not ab then ab={c=aa()}a.cache.bg=ab end return ab.c end end do local function aa()

const ab = a.W()

return function(ac, ad)
	const ae = Instance.new"Frame"
ae.Name = "Bee"
	ae.BackgroundTransparency = 1
	ae.Size = UDim2.fromOffset(ad, ad)

const function af(ag, ah, ai, aj, ak, al)
		const b = Instance.new"Frame"
b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(ag / 80, ah / 80)
		b.Size = UDim2.fromScale(ai / 80, aj / 80)
		b.BackgroundColor3 = Color3.new(ak, ak, ak)
		b.BorderSizePixel = 0
		b.Rotation = al or 0
		ab.AddCorner(b, math.min(ai, aj) * 0.45)
		b.Parent = ae
		return b
	end

for ag, ah in { -1, 1 } do
		af(40 + ah * 23, 40, 20, 33, 1, ah * 42).BackgroundTransparency = 0.18
		af(40 + ah * 24, 53, 14, 20, 0.72, -ah * 49)
		af(40 + ah * 9, 18, 2, 14, 1, ah * 32)
		af(40 + ah * 13, 11, 5, 5, 1)
	end
	af(40, 67, 8, 8, 0.06, 45)
	af(40, 50, 33, 36, 0.06)
	af(40, 50, 33, 6, 1)
	af(40, 61, 26, 5, 0.9)
	af(40, 32, 38, 29, 1)
	for ag, ah in { 32, 48 } do
		af(ah, 32, 5, 8, 0.04)
		af(ah - 1, 30, 2, 2, 1)
	end
	af(40, 39, 6, 2, 0.1)
	ae.Parent = ac
	return ae
end
end a.bh=function()local ab=a.cache.bh if not ab then ab={c=aa()}a.cache.bh=ab end return ab.c end end do local function aa()

const ab = a.h()
const ac = a.f()
const ad = a.a()
.LocalPlayer
const ae = a.i()
.Find

const af = {
	{ "Tunnel Bear", "TunnelBear" },
	{ "Commando Chick", "Commando Chick" },
	{ "King Beetle", "King Beetle Cave" },
	{ "Coconut Crab", "CoconutCrab" },
	{ "Stump Snail", "StumpSnail" },
}

const function ag(ah, ai)	const aj = ah and ah:FindFirstChild(ai)
	const ak = aj and aj:FindFirstChild("TimerGui", true)
	const al = ak and ak:FindFirstChild"TimerLabel"	if not al or not al:IsA"TextLabel"then
		return "—"
	end
	if not al.Visible then
		return "Ready"
	end
	return al.Text:match"^.-:%s*(.+)$"or "—"
end

const function ah(ai, aj)
	const ak = ab.GetUpdateEvent(ai)
	if ak then
		ak(aj)
	end
end

const function ai()
	const aj = ac.SelectedTab
	if not aj then
		return
	end
	const ak = aj.Name
	if ak == "Home" then
		const al = ad.CoreStats
		const b = al.Capacity.Value
		ah("home_backpack", if b > 0 then math.clamp(al.Pollen.Value / b, 0, 1) else -1)
		const c = ae(ac.Root.Position)
		ah("home_field", c or "Вне поля")
		ah(
			"home_status",
			if not ab.State.autofarm then "Ожидание" elseif ac.Status == "farm" then "Сбор" else "В работе"
		)
	end
	if ak == "Home" or ak == "Combat" then
		const al = workspace:FindFirstChild"MonsterSpawners"
for b, c in af do
			const d = ag(al, c[2])
			ah(`home_boss_{b}`, d)
			ah(`boss_timer_{b}`, `{c[1]}: {d}`)
		end
	end
	if ak == "Home" or ak == "Planters" then
		const al = workspace:FindFirstChild"Planters"
local b = 0
		if al then
			for c, d in al:GetChildren() do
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
				const k = ae(d.Position) or ""
				ah(`home_pot_{b}`, i)
				ah(`home_zone_{b}`, k)
				ah(`home_growth_{b}`, j)
				ah(`planter_growth_{b}`, `{i} · {j}`)
				if b == 3 then
					break
				end
			end
		end
		for c = b + 1, 3 do
			ah(`home_pot_{c}`, if al then "" else "—")
			ah(`home_zone_{c}`, "")
			ah(`home_growth_{c}`, "")
			ah(`planter_growth_{c}`, `Planter {c}: —`)
		end
	end
end

return { Bosses = af, Refresh = ai }
end a.bi=function()local ab=a.cache.bi if not ab then ab={c=aa()}a.cache.bi=ab end return ab.c end end do local function aa()
const ab = a.a9()
const ac = a.ad()
const ad = a.bh()
a.b()
const af = a.h()
const ag = a.W()
const ah = a.aw()
const ai = a.a8()
const aj = a.bi()

const ak = Color3.fromRGB(250, 250, 250)
const al = Color3.fromRGB(218, 218, 218)
const b = TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const c = TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
const d = TweenInfo.new(0.38, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

const function e(f, g, h)
	const i = Instance.new"Frame"
i.BorderSizePixel = 0
	i.BackgroundColor3 = g
	ag.AddCorner(i, h)
	i.Parent = f
	return i
end

const function f(g, h, i)
	const j = Instance.new"UIGradient"
j.Color = ColorSequence.new(Color3.fromHex(h), Color3.fromHex(i))
	j.Rotation = 18
	j.Parent = g
end

const function g(h, i, j, k)
	const l = e(h, Color3.new(1, 1, 1), 9)
	l.Name = i
	l.ClipsDescendants = true
	const m = ag.AddBorder(l, ak)
	m.Transparency = 0.87
	l.MouseEnter:Connect(function()
		ac.Play(m, ac.Enter, { Transparency = 0.46 })
	end)
	l.MouseLeave:Connect(function()
		ac.Play(m, ac.Enter, { Transparency = 0.87 })
	end)
	f(l, j, k)
	return l
end

const function h(i)
	const j = e(i, ak, 9)
	j.Name = "Shine"
	j.Interactable = false
	j.Size = UDim2.fromScale(1, 1)
	const k = Instance.new"UIGradient"
k.Rotation = 16
	k.Transparency = NumberSequence.new{
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.36, 1),
		NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(0.64, 1),
		NumberSequenceKeypoint.new(1, 1),
	}
k.Offset = Vector2.new(1, 0)
	k.Parent = j
	return k
end

const function i(j, k, l, m, n, o, p)
	const q = Instance.new"TextLabel"
q.BackgroundTransparency = 1
	q.TextXAlignment = Enum.TextXAlignment.Left
	q.TextTruncate = Enum.TextTruncate.AtEnd
	q.Font = if p then Enum.Font.GothamBold else Enum.Font.GothamMedium
	q.TextColor3 = if p then ak else al
	q.TextSize = o
	q.Text = ab(k)
	q.Position = UDim2.fromOffset(l, m)
	q.Size = UDim2.fromOffset(n, o + 5)
	q.Parent = j
	return q
end

const function j(k, l, m, n)
	const o = Instance.new"ImageLabel"
o.BackgroundTransparency = 1
	o.Position = UDim2.fromOffset(l, m)
	o.Size = UDim2.fromOffset(n, n)
	o.Parent = k
	return o
end

const function k(l, m)
	af.BindUpdate(l, m, function(n)
		l.Text = tostring(n)
	end)
	return l
end

const function l(m, n, o, p, q, r)
	const s = Instance.new"TextButton"
s.BackgroundColor3 = ak
	s.BorderSizePixel = 0
	s.Font = Enum.Font.GothamBold
	s.TextColor3 = Color3.fromRGB(35, 35, 35)
	s.TextSize = 11
	s.Text = n
	s.Position = UDim2.fromOffset(o, p)
	s.Size = UDim2.fromOffset(q, 24)
	ag.AddCorner(s, 6)
	f(s, "FFFFFF", "DDDDDD")
	ac.Button(s)
	s.Activated:Connect(r)
	s.Parent = m
	return s
end

const function m(n, o)
	const p = e(n, ak, 18)
	p.Name = if o then "Chart" else "Chat"
	const q= {}
	p.AnchorPoint = Vector2.new(1, 0.5)
	p.Position = UDim2.new(1, -22, 0.5, 0)
	p.Size = UDim2.fromOffset(83, 83)
	p.Rotation = 15
	f(p, if o then "EAEAEA" else "AAAAAA", if o then "575757" else "353535")
	ag.AddBorder(p, ak).Transparency = 0.32
	const r = e(p, ak, 21)
	r.Size = UDim2.new(1, 10, 1, 10)
	r.Position = UDim2.fromOffset(-5, -5)
	r.BackgroundTransparency = 1
	r.Rotation = -8
ag.AddBorder(r, ak).Transparency = 0.58
	if o then
		for s = 1, 4 do
			const t = e(p, ak, 5)
			const u = 6 + 11 * s
			t.AnchorPoint = Vector2.new(0, 1)
			t.Position = UDim2.fromOffset(4 + 13 * s, 65)
			t.Size = UDim2.fromOffset(9, u)
			q[s] = t
		end
	else
		const s = e(p, ak, 14)
		s.Size = UDim2.fromOffset(54, 39)
		s.Position = UDim2.fromOffset(15, 20)
		const t = e(s, ak, 2)
		t.Rotation = 45
		t.Position = UDim2.fromOffset(10, 31)
		t.Size = UDim2.fromOffset(12, 12)
		for u = 1, 3 do
			const v = e(s, Color3.fromRGB(105, 105, 105), 4)
			v.Position = UDim2.fromOffset(12 * u, 16)
			v.Size = UDim2.fromOffset(7, 7)
		end
	end
	const function s(t)
		const u = t and ac.Enabled()
		ac.Play(p, ac.Enter, {
			Rotation = if u then 8 else 15,
			Position = UDim2.new(1, -22, 0.5, if u then -4 else 0),
		})
	end
	n.MouseEnter:Connect(function()
		s(true)
	end)
	n.MouseLeave:Connect(function()
		s(false)
	end)
	return p, q
end

return function(n, o)
	const p = n.Left
	const q = e(p.Frame, ak, 0)
	q.Name = "Overview"
	q.BackgroundTransparency = 1
	const function r(s, t, u)
		table.insert(o, {
			Title = s,
			Path = "Home",
			Kind = u,
			IsAvailable = function()
				return true
			end,
			NavigateTo = function()
				n.Select()
				task.defer(function()
					const v = t.AbsolutePosition.Y - p.AbsolutePosition.Y + p.CanvasPosition.Y
					p.CanvasPosition = Vector2.new(0, math.max(0, v - 8))
					ai(t)
				end)
			end,
		})
	end

const s = g(q, "Session", "101010", "505050")
	const t = h(s)
	const u = ad(s, 76)
	u.AnchorPoint = Vector2.new(0.5, 0.5)
	u.Position = UDim2.new(1, -52, 0, 50)
	const v = {}
	for w, x in { { "Session Honey", "session_honey" }, { "Honey per Hour", "honey_per_hour" } } do
		const y = 16 + (w - 1) * 131
		i(s, x[1], y, 9, 126, 11)
		k(i(s, "—", y, 25, 128, 24, true), x[2])
		r(x[1], s, "Section")
	end
	for w, x in { { "Uptime", "uptime" }, { "Server Uptime", "server_uptime" }, { "Last hour", "honey_last_hour" } } do
		const y = e(s, ak, 0)
		y.Size = UDim2.fromOffset(166, 18)
		y.BackgroundTransparency = 1
		i(y, x[1], 0, 0, 88, 10)
		const z = k(i(y, "—", 88, 0, 74, 11, true), x[2])
		z.TextXAlignment = Enum.TextXAlignment.Right
		v[w] = y
	end
	const w = l(s, "Stop farm", 16, 65, 70, function()
		af.Set("autofarm", not af.State.autofarm)
	end)
	const function x(y)
		w.Text = if y == true then "Стоп" else "Старт"
		w.Interactable = true
		w.BackgroundTransparency = if y == true then 0 else 0.35
	end
	x(af.State.autofarm)
	w.Destroying:Once(af.Subscribe("autofarm", x))
	const y = l(s, "Tween", 92, 65, 88, function()
		af.Set("route_tween", not af.State.route_tween)
	end)
	const function z(A)
		y.Text = if A == true then "Tween · вкл" else "Tween · выкл"
	end
	z(af.State.route_tween)
	y.Destroying:Once(af.Subscribe("route_tween", z))
	r("Tween", y, "Button")
	const A = l(s, "Сброс", 186, 65, 72, function()
		af.RunAction"reset_stats"
end)
	A.BackgroundColor3 = Color3.fromRGB(69, 69, 69)
	A.TextColor3 = ak
	r("Stop farm", w, "Button")
	r("Reset stats", A, "Button")
	r("Uptime", s, "Section")
	r("Server Uptime", s, "Section")
	r("Honey Last Hour", s, "Section")

const B = g(q, "Now", "292929", "141414")
	i(B, "Сейчас", 12, 4, 90, 11, true)
	const C = j(B, 10, 23, 24)
	const D = i(B, "—", 40, 19, 132, 11, true)
	D.Size = UDim2.new(1, -154, 0, 16)
	af.BindUpdate(D, "home_field", function(E)
		D.Text = tostring(E)
		C.Image = ah.Fields[D.Text] or ah.Fields.None
	end)
	k(i(B, "—", 40, 35, 108, 10), "home_status")
	const E = i(B, "Рюкзак    —", 0, 19, 98, 10)
	E.Position = UDim2.new(1, -110, 0, 19)
	E.TextXAlignment = Enum.TextXAlignment.Right
	const F = e(B, Color3.fromRGB(35, 35, 35), 3)
	F.Size = UDim2.fromOffset(94, 5)
	F.Position = UDim2.new(1, -106, 0, 39)
	const G = e(F, Color3.fromRGB(200, 200, 200), 3)
	G.Size = UDim2.fromScale(0, 1)
	local H = 0
	af.BindUpdate(F, "home_backpack", function(I)
		if type(I) ~= "number" then
			return
		end
		E.Text = if I < 0 then "Рюкзак   —" else `Рюкзак   {math.round(100 * I)}%`
		const J = math.clamp(I, 0, 1)
		if H ~= J then
			H = J
			ac.Play(G, d, { Size = UDim2.fromScale(J, 1) })
		end
	end)
	r("Backpack", B, "Section")
	r("Current field", B, "Section")

const I = g(q, "Bosses", "121212", "323232")
	i(I, "Boss Timers", 12, 5, 160, 12, true)
	for J, K in aj.Bosses do
		const L = 24 + 18 * (J - 1)
		const M = e(I, Color3.fromRGB(200, 200, 200), 3)
		M.Position = UDim2.fromOffset(13, L + 5)
		M.Size = UDim2.fromOffset(5, 5)
		i(I, K[1], 26, L, 139, 11)
		const N = k(i(I, "—", 0, L, 97, 11, true), `home_boss_{J}`)
		N.Position = UDim2.new(1, -109, 0, L)
		N.TextXAlignment = Enum.TextXAlignment.Right
	end
	r("Boss Timers", I, "Section")

const J = g(q, "Planters", "292929", "171717")
	i(J, "Planters", 12, 4, 140, 12, true)
	for K = 1, 3 do
		const L = 23 + (K - 1) * 18
		const M = j(J, 11, L, 15)
		const N = i(J, "—", 30, L, 112, 10)
		const O = k(i(J, "", 0, L, 97, 10), `home_zone_{K}`)
		O.Position = UDim2.new(0.5, 0, 0, L)
		O.Size = UDim2.new(0.5, -59, 0, 15)
		const P = k(i(J, "", 0, L, 49, 10, true), `home_growth_{K}`)
		P.Position = UDim2.new(1, -60, 0, L)
		P.TextXAlignment = Enum.TextXAlignment.Right
		af.BindUpdate(N, `home_pot_{K}`, function(Q)
			N.Text = if Q == "" then "Пусто" else tostring(Q)
			M.Image = ah.Planters[tostring(Q)] or ""
		end)
		N.Size = UDim2.new(0.5, -33, 0, 15)
	end
	r("Planter growth", J, "Section")

const K = g(q, "Dashboard", "181818", "414141")
	const L = g(q, "Discord", "303030", "101010")
	const M, N = m(K, true)
	const O = m(L, false)
	i(K, "Dashboard", 13, 11, 132, 15, true)
	i(K, "История сеансов", 13, 37, 135, 11)
	i(K, "на Gumtune", 13, 52, 126, 11)
	i(K, "от rosegoldisntgay", 13, 71, 134, 10)
	const P = l(K, "Ссылка", 13, 98, 90, function()
		af.RunAction"dashboard_copy"
end)
	i(L, "Discord", 13, 11, 125, 15, true)
	i(L, "Сообщество Atlas", 13, 37, 132, 11)
	i(L, "и поддержка", 13, 52, 132, 11)
	i(L, "Atlas от chris12089", 13, 71, 137, 10)
	const Q = l(L, "Приглашение", 13, 98, 110, function()
		af.RunAction"discord_copy"
end)
	r("Dashboard · Copy link", P, "Button")
	r("Copy Discord", Q, "Button")

const function R()
		const S = q.AbsoluteSize.X
		const T = S >= 522
		const U = if T then 100 else 154
		const V = U + 10
		const W = if T then math.floor((S - 10) * 0.52) else S
		const X = if T then W + 10 else 0
		const Y = if T then V else V + 290
		q.Size = UDim2.new(1, 0, 0, Y + 280)
		s.Size = UDim2.new(1, 0, 0, U)
		u.Visible = S >= 540 or (not T and S >= 355)
		for Z, _ in v do
			_.Position = if T
				then UDim2.fromOffset(282, 18 + 22 * (Z - 1))
				else UDim2.fromOffset(16, 95 + 18 * (Z - 1))
		end
		B.Position = UDim2.fromOffset(0, V)
		B.Size = UDim2.fromOffset(W, 56)
		I.Position = UDim2.fromOffset(0, V + 66)
		I.Size = UDim2.fromOffset(W, 122)
		J.Position = UDim2.fromOffset(0, V + 198)
		J.Size = UDim2.fromOffset(W, 82)
		K.Position = UDim2.fromOffset(X, Y)
		L.Position = UDim2.fromOffset(X, Y + 145)
		K.Size = UDim2.new(1, -X, 0, 135)
		L.Size = K.Size
		M.Visible = S - X >= 249
		O.Visible = M.Visible
	end
	const function S()
		if not p.Visible or not ac.Enabled() then
			return
		end

t.Offset = Vector2.new(-1, 0)
		ac.Play(t, b, { Offset = Vector2.new(1, 0) })
		u.Size = UDim2.fromOffset(57, 57)
		u.Rotation = -14
ac.Play(u, c, { Size = UDim2.fromOffset(76, 76), Rotation = 0 })

for T, U in N do
			U.Size = UDim2.fromOffset(9, 5)
			const V = TweenInfo.new(0.36, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, 0.055 * T)
			ac.Play(U, V, { Size = UDim2.fromOffset(9, 6 + 11 * T) })
		end
	end

q:GetPropertyChangedSignal"AbsoluteSize":Connect(R)
	p:GetPropertyChangedSignal"Visible":Connect(S)
	R()
	S()
end
end a.bj=function()local ab=a.cache.bj if not ab then ab={c=aa()}a.cache.bj=ab end return ab.c end end do local function aa()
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
end a.bk=function()local ab=a.cache.bk if not ab then ab={c=aa()}a.cache.bk=ab end return ab.c end end do local function aa()
const ab = a.ad()
a.b()
const ad = a.h()

const ae = a.al()
const af = a.W()
const ag = af.AddCorner
local ah

const function ai()
	if not ah then
		const aj = Instance.new"Frame"
ah = aj

aj.BackgroundColor3 = af.ObjectColor
		aj.BorderSizePixel = 0
		aj.Size = UDim2.new(1, -11, 0, 20)
		ag(aj, 4)

const ak = Instance.new"TextBox"
ak.BackgroundTransparency = 1
		ak.ClearTextOnFocus = false
		ak.Font = Enum.Font.GothamBold
		ak.MultiLine = false
		ak.PlaceholderColor3 = af.Text
		ak.TextColor3 = af.Text
		ak.TextSize = 12
		ak.TextXAlignment = Enum.TextXAlignment.Left
		ak.Text = ""
		ak.Position = UDim2.fromOffset(10, 0)
		ak.Size = UDim2.new(1, -10, 1, 0)
		ak.Parent = aj
	end

return (ah

):Clone()
end

return function(
	aj,
	ak,
	al,
	b,
	c,
	d
)
	const e = ai()
	const f = e.TextBox
	ab.Focus(f, e)

const g = if d then d.Width else nil
	const h = if d then d.Number else nil
	const i = if d then d.Clear else nil

if g then
		e.Size = UDim2.fromOffset(g, 20)
	end

local j = if b == nil then "" else tostring(b)

const function k(l)
		f.Text = if l then j elseif j == "" then ak else `{ak}: {j}`
	end

k(false)
	f.Focused:Connect(function() k(true) end)

f.FocusLost:Connect(function()
		const l = if h then tonumber(f.Text) else f.Text
		if l then
			j = tostring(l)
			if c then
				c(al, l)
			end
		end

if i then j = "" end
		k(false)
	end)

ad.BindUpdate(e, al, function(l)
		if i then
			return
		end

if l == nil then
			j = ""
		elseif h then
			const m = tonumber(l)
			j = if m then tostring(m) else ""
		else
			j = tostring(l)
		end

k(f:IsFocused())
	end)

local l = e
	if d and d.Indent then
		l = Instance.new"Frame"
l.BackgroundTransparency = 1
		l.Size = if g then UDim2.fromOffset(g + 22, 20) else e.Size

const m = Instance.new"ImageLabel"
m.BackgroundTransparency = 1
		m.Image = af.IndentIcon
		m.Position = UDim2.fromOffset(5, 4)
		m.Size = UDim2.fromOffset(12, 12)
		m.Parent = l

e.Position = UDim2.fromOffset(22, 0)
		e.Size = UDim2.new(1, -22, 1, 0)
		e.Parent = l
	end

ae.Bind(l, d and d.ShowIf)
	l.Parent = aj
	return l
end
end a.bl=function()local ab=a.cache.bl if not ab then ab={c=aa()}a.cache.bl=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()

const ad = a.a()
.TextService
const ae = a.ad()

const af = a.ak()
const ag = a.al()
const ah = a.W()
const ai = ah.AddCorner

local aj
return function(ak, al, b, c)
	if not aj then
		const d = Instance.new"TextButton"
aj = d

d.AutoButtonColor = false
		d.BorderSizePixel = 0
		d.ClipsDescendants = true
		d.Font = Enum.Font.GothamBold
		d.TextColor3 = Color3.new(1, 1, 1)
		d.TextSize = 12
		d.Size = UDim2.fromOffset(91, 20)
		ai(d, 4)
	end

const d = aj:Clone()
	d.BackgroundColor3 = ah.ObjectLightColor
	ae.Button(d)
	d.Text = al

const e = if c then c.Confirm else nil
	const f = if e then af(al, e) else nil

const g = ad:GetTextSize(al, 12, Enum.Font.GothamBold, Vector2.new(300, 0)).X + 20
	d.Size = UDim2.fromOffset(g, 20)

d.Activated:Connect(function()
		if b and (not f or f()) then
			ac.RunAction(b)
		end
	end)

ag.Bind(d, c and c.ShowIf)
	d.Parent = ak
	return d
end
end a.bm=function()local ab=a.cache.bm if not ab then ab={c=aa()}a.cache.bm=ab end return ab.c end end do local function aa()a.b()

const ac = a.h()

const ad = a.a()
const ae = ad.GuiService

const af = a.ag()
const ag = a.bm()
const ah = a.ah()
const ai = a.au()
const aj = a.bk()
const ak = a.bl()

const al = a.al()
const b = a.W()
const c = b.OriginalColor
local d

const function e(f)
return string.format("%d, %d, %d", math.round(f.R * 255), math.round(f.G * 255), math.round(f.B * 255))
end

const function f()
	if not d then
		const g = Instance.new"Frame"
d = g

g.BackgroundTransparency = 1
		g.BorderSizePixel = 0
		g.Size = UDim2.fromOffset(180, 180)

const h = Instance.new"UIDragDetector"
h.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		h.Parent = g

const i = Instance.new"ImageLabel"
i.BackgroundTransparency = 1
		i.Image = "rbxassetid://102199950536953"
		i.Size = UDim2.fromScale(1, 1)
		i.Parent = g

const j = Instance.new"ImageLabel"
j.AnchorPoint = Vector2.new(0.5, 0.5)
		j.BackgroundTransparency = 1
		j.Image = "rbxassetid://93079291196574"
		j.Size = UDim2.fromOffset(20, 20)
		j.Parent = i
	end

return (d

):Clone()
end

return function(
	g,
	h,
	i,
	j,
	k,
	l,
	m
)
	const n, o = pcall(Color3.fromHex, k)
	const p = if n then o else b.MainColor()

const q = ag(h, i)
	al.Bind(q, m and m.ShowIf)

local r
local s

local t = p
	local u, v, w = p:ToHSV()

const x = `colorpicker:{j}:brightness`
	const y = `colorpicker:{j}:hex`
	const z = `colorpicker:{j}:rgb`

q.Activated:Connect(function()
		if s then
			s:Destroy()
			s = nil

r = nil
			return
		end

const A = ah(g.Screen, g.Main, "Color Picker")
		s = A.Instance

A.Box.TextBox:Destroy()
		aj(A.Box, 10)

A.Instance.Destroying:Once(function()
			s = nil
			r = nil
		end)

const B = ae:GetGuiInset()
		local C
local D

const E = f()
		const F = E.ImageLabel.ImageLabel
		E.Parent = A.Box

const G = ai(A.Box, "", x, 0, 1, w, function(G, H)
			if r then
				r(u, v, H, true)
			end
		end, { Step = 0.01, NoTextBox = true })

const H = ac.GetUpdateEvent(x)
		G.BackgroundColor3 = Color3.new(1, 1, 1)

for I, J in G:GetChildren() do
			if J:IsA"GuiObject"and J.Name ~= "Drag" then
				J.Visible = false
			end
		end

ak(A.Box, "Hex", y, "", function(I, J)
			if r and type(J) == "string" then
				const K, L = pcall(Color3.fromHex, J)

if K then
					const M, N, O = L:ToHSV()
					r(M, N, O, true)
				else
					C(`#{t:ToHex()}`)
				end
			end
		end)

ak(A.Box, "RGB", z, "", function(I, J)
			if r and type(J) == "string" then
				local K, L, M = J:match"^(%d+),%s*(%d+),%s*(%d+)$"
K, L, M = tonumber(K), tonumber(L), tonumber(M)

if K and L and M and K <= 255 and L <= 255 and M <= 255 then
					const N = Color3.fromRGB(K, L, M)
					const O, P, Q = N:ToHSV()
					r(O, P, Q, true)
				else
					D(e(t))
				end
			end
		end)

C = ac.GetUpdateEvent(y)
D = ac.GetUpdateEvent(z)

ac.Events[x] = nil
		ac.Events[y] = nil
		ac.Events[z] = nil

const I = Instance.new"ImageLabel"
I.AnchorPoint = Vector2.new(0.5, 0.5)
		I.BackgroundTransparency = 1
		I.Image = "rbxassetid://15702060640"
		I.Size = UDim2.fromOffset(20, 20)
		I.Parent = G

const J = Instance.new"UIGradient"
J.Parent = G

r = function(K, L, M, N)
			u, v, w = K, L, M
			const O = Color3.fromHSV(K, L, M)
			t = O

J.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(K, L, 1))
			I.Position = UDim2.fromScale(M, 0.5)

const P = L / 2
			const Q = K * 2 * math.pi - math.pi
			F.Position = UDim2.fromScale(0.5 + math.cos(Q) * P, 0.5 - math.sin(Q) * P)

if H then
				H(M)
			end

const R = `#{O:ToHex()}`
			C(R)
			D(e(O))

if N and l then
				l(j, R)
			end
		end

E.UIDragDetector.DragContinue:Connect(function(K)
			if r then
				const L = (K - B - E.AbsolutePosition) / E.AbsoluteSize - Vector2.new(0.5, 0.5)
				const M = L * Vector2.new(1, -1)

const N = (math.atan2(M.Y, M.X) + math.pi) / (2 * math.pi)
				const O = math.min(M.Magnitude * 2, 1)
				r(N, O, w, true)
			end
		end)

r(u, v, w)
		const K = af(A.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))

K.Activated:Connect(function()
			if r then
				const L, M, N = c:ToHSV()
				r(L, M, N, true)
			end
		end)
	end)

ac.GetEvents(j).Update = function(A)
		if type(A) == "string" then
			const B, C = pcall(Color3.fromHex, A)

if B and C:ToHex() ~= t:ToHex() then
				t = C
				u, v, w = C:ToHSV()

if r then
					r(u, v, w)
				end
			end
		end
	end

return q
end
end a.bn=function()local ab=a.cache.bn if not ab then ab={c=aa()}a.cache.bn=ab end return ab.c end end do local function aa()
const ab = a.a9()
const ac = a.ad()
a.b()
const ae = a.h()
const af = a.W()

const ag = a.a8()
const ah = a.bj()
const ai = a.ba()
const aj = a.ap()
const ak = a.bk()
const al = a.aB()
const b = a.am()
const c = a.ax()
const d = a.au()
const e = a.bl()
const f = a.bm()
const g = a.bn()

const function h(i, j, k)
	ae.Set(i, j, k)
end

const function i(
	j,
	k,
	l,
	m,
	n,
	o,
	p
)
const function q()
return (l == "Section" or n.Visible) and not p.IsHidden()
	end

const function r()
		o.Select()
		o.SelectGroup(p)
		p.SetOpen(true)

task.delay(if ac.Enabled() then af.LayoutTween.Time + 0.03 else 0, function()
			local s = n.Parent
			while s and not s:IsA"ScrollingFrame"do
				s = s.Parent
			end

if not s or not s:IsA"ScrollingFrame"or not s.Visible or not s.Parent then
				return
			end

const t = n.AbsolutePosition.Y - s.AbsolutePosition.Y + s.CanvasPosition.Y - 12
			const u = math.max(0, s.AbsoluteCanvasSize.Y - s.AbsoluteWindowSize.Y)
			s.CanvasPosition = Vector2.new(0, math.clamp(t, 0, u))
			ag(n)
		end)
	end

return {
		Title = j,
		Path = k,
		Kind = l,
		ID = m,
		IsAvailable = q,
		NavigateTo = r,
	}
end

const j= {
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

const function k(l, m)
	const n = j[m]
	if not n then
		return
	end
	const o = Instance.new"Frame"
o.Size = UDim2.fromOffset(6, 6)
	const function p()
		o.Position = if l.Button.AbsoluteSize.X < 60 then UDim2.new(1, -7, 0, 3) else UDim2.new(1, -15, 0, 10)
	end
	p()
	l.Button:GetPropertyChangedSignal"AbsoluteSize":Connect(p)
	o.BorderSizePixel = 0
	o.BackgroundColor3 = Color3.fromRGB(196, 180, 255)
	af.AddCorner(o, 3)
	o.Parent = l.Button
	const function q()
		for r, s in n do
			if ae.Values[s] == true then
				o.Visible = true
				return
			end
		end
		o.Visible = false
	end
	for r, s in n do
		o.Destroying:Once(ae.Subscribe(s, q))
	end
	q()
end

return function(l, m)
const n= {}

for o, p in m do
		local q = false
		local r = false

const s= {}
		const t= {}

for u, v in p.Children do
			if v.Kind == "navbar" then
				q = true
				t[v] = {}

for w, x in v.Children do
					table.insert(s, {
						Data = x,
						Group = v,
					})
				end
			else
				table.insert(s, {
					Data = v,
				})
			end
		end

for u, v in s do
			const w = v.Data.Options
			if w and w.Right then
				r = true
				break
			end
		end

const u = ai(l, p.Title, p.Icon, r, q)
		k(u, p.Title)
		table.insert(n, {
			Title = p.Title,
			Path = "PTatlas",
			Kind = "Page",
			IsAvailable = function()
				return true
			end,
			NavigateTo = function()
				u.Select()
			end,
		})

if p.Title == "Home" then
			ah(u, n)
		end

for v, w in s do
			const x = w.Data
			const y = w.Group

const z = aj(
				u,
				ab(x.Title),
				u.Left.Frame,
				if u.Right then u.Right.Frame else nil,
				x.Options
			)

if y then
				table.insert(t[y], z)
			end

if not x.Children then
				continue
			end

const A = if y and y.Title ~= x.Title
				then `{p.Title} / {y.Title} / {x.Title}`
				else `{p.Title} / {x.Title}`

if x.Title ~= p.Title then
				table.insert(
					n,
					i(x.Title, A, "Section", nil, z.Instance, u, z)
				)
			end
			local B = 0
			for C, D in x.Children do
				local E
local F

if D.Kind == "label" then
					al(z.Box, ab(D.Text), D.ID, D.Options)
					continue
				elseif D.Kind == "space" then
					ak(z.Box, D.Height)
					continue
				elseif D.Kind == "button" then
					E = f(z.Box, ab(D.Title), D.ID, D.Options)
					F = "Button"
				elseif D.Kind == "switch" then
					const G = ae.Values[D.ID]
					const H = if type(G) == "boolean" then G else D.Default

E = b(z.Box, ab(D.Title), D.ID, H, h, D.Options)
					const I = E
					const J = D.ID
					local K = false
					const function L()
						const M = I.Visible and ae.Values[J] == true
						if K ~= M then
							K = M
							B += if K then 1 else -1
z.SetCount(B)
						end
					end
					L()
					I:GetPropertyChangedSignal"Visible":Connect(L)
					I.Destroying:Once(ae.Subscribe(J, L))
					F = "Switch"
				elseif D.Kind == "dropdown" then
					const G = ae.Values[D.ID]
					const H = if G ~= nil then G else D.Default

const I = D.Options
					const J = if I and I.Clear then ae.RunAction else h

local K
K = c(
						z.Box,
						ab(D.Title),
						D.ID,
						D.Values,
						H,
						J,
						I,
						function(L)
							z.SetChildHeight(K, L)
						end
					)

E = K
					F = "Dropdown"
				elseif D.Kind == "slider" then
					F = "Slider"
					const G = ae.Values[D.ID]

const H = if type(G) == "number"
							and G <= D.Max
							and G >= D.Min
						then G
						else (D.Default or D.Min)

E = d(
						z.Box,
						ab(D.Title),
						D.ID,
						D.Min,
						D.Max,
						H,
						h,
						D.Options
					)
				elseif D.Kind == "textbox" then
					const G = ae.Values[D.ID]
					const H = if G ~= nil then G else D.Default
					const I = D.Options

const J= if I and I.Clear
						then ae.RunAction
						else h

E = e(z.Box, ab(D.Title), D.ID, H, J, I)
					F = "TextBox"
				elseif D.Kind == "colorpicker" then
					const G = ae.Values[D.ID]

const H = if type(G) ~= "string"
						then (D.Default or `#{af.OriginalColor:ToHex()}`)
						else G

E = g(l, z.Box, ab(D.Title), D.ID, H, h, D.Options)
					F = "ColorPicker"
				else
					warn(`Unknown item kind: {D.Kind}`)
					continue
				end

table.insert(n, i(D.Title, A, F, D.ID, E, u, z))
			end
		end

for v, w in p.Children do
			if w.Kind == "navbar" then
				u.AddNavGroup(w.Title, t[w])
			end
		end
	end

return n
end
end a.bo=function()local ab=a.cache.bo if not ab then ab={c=aa()}a.cache.bo=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()

const ad = a.a()
const ae = ad.CoreGui
const af = ad.UserInputService
const ag = ad.WaitWhile

const ah = a.e()
const ai = a.C()
const aj = a.v().List
const ak = a.Y()
.Close

const al = a.W()
const b = al.AddCorner

const c = a.ag()
const d = a.a3()
const e = a.a7()
const f = a.a8()
const g = a.bd()
const h = a.bf()

const i = a.bg()
const j = a.bo()

return function(k)	if _G.atlas then
		_G.atlas:Destroy()

ag(function()
			return _G.atlas ~= nil
		end, 3)
	end

const l = Instance.new"ScreenGui"
l.DisplayOrder = -1
l.ScreenInsets = Enum.ScreenInsets.None
	l.Parent = if gethui then gethui() else ae
	_G.atlas = l

const m= {}

const n = (Instance.new"Frame")
n.Active = true
	n.BackgroundColor3 = al.TabsBackColor
	al.AddBorder(n, Color3.fromRGB(42, 43, 49))
	n.BorderSizePixel = 0
	n.ClipsDescendants = true
	b(n, 10)
	n.Parent = l

const function o(p)
		const q = p.X >= 700 and p.Y >= 350

if q ~= ac.Desktop then
			ac.Desktop = q

const r = ac.SelectedTab
			const s = if r then m[r.Index] else nil

if s then
				s.SetLayout(q)
			end
		end
	end

const p = i(n, l, k, o)
	const q = h(l, n)

ac.Notify = d(l)
	local r

const s = e(l, n)
	ac.Console = s

ah.Add("keybinds", af.InputBegan:Connect(function(t)
		if t.KeyCode == Enum.KeyCode.F8 and not af:GetFocusedTextBox() then
			p.ToggleCursor()
			return
		end
		if t.KeyCode == Enum.KeyCode.Semicolon then
			if af:GetFocusedTextBox() then
				return
			end

n.Visible = not n.Visible
			return
		end

if r then
			if t.KeyCode == Enum.KeyCode.Escape and r.IsOpen() then
				r.Close()
				return
			end

if (t.KeyCode == Enum.KeyCode.F or t.KeyCode == Enum.KeyCode.K) and (
				af:IsKeyDown(Enum.KeyCode.LeftControl)
				or af:IsKeyDown(Enum.KeyCode.RightControl)
			) then
				const u = af:GetFocusedTextBox()
				if not u or u == r.TextBox then
					p.Open()
					r.Toggle()
				end
			end
		end
	end))

l.Destroying:Connect(function()
		ac.Active = false
		ak()

ah.DisconnectAll()
		ai.CancelAll()

const t = ac.Gyro
		const u = ac.Root

if t then
			t:Destroy()
			ac.Gyro = nil
		end

ag(function()
			return u.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

for v in aj do
			restorefunction(v)
		end

if _G.atlas == l then
			_G.atlas = nil
		end
	end)

const t= function(t, u)
		r = g(t)
		p.Search.Activated:Connect(r.Toggle)
		const v = j(t, u)
		table.insert(v, {
			Title = "Free cursor · F8",
			Path = "Shift Lock",
			Kind = "Button",
			IsAvailable = function()
				return p.Cursor.Visible
			end,
			NavigateTo = function()
				const w = t.Tabs[2]
				if w then
					w.Select()
				end
				p.Open()
				f(p.Cursor)
			end,
		})
		r.SetItems(v)
		const w = c(p.Tabs, "    >_     Console", UDim2.new())
		w.Font = Enum.Font.GothamMedium
		w.TextColor3 = al.Muted
		w.TextXAlignment = Enum.TextXAlignment.Left
		w.BackgroundTransparency = 1
		w.ClipsDescendants = true
		w.Size = UDim2.new(1, 0, 0, 26)
		w.Activated:Connect(s.Toggle)
	end

return {
		Screen = l,
		Main = n,
		TabButtons = p.Tabs,
		Content = p.Content,
		SetSection = p.SetSection,
		Navigation = p.Navigation,
		Tabs = m,

SetTitle = p.SetTitle,
		SetMobileToggle = q,
		Load = t,
	}
end
end a.bp=function()local ab=a.cache.bp if not ab then ab={c=aa()}a.cache.bp=ab end return ab.c end end do local function aa()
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
end a.bq=function()local ab=a.cache.bq if not ab then ab={c=aa()}a.cache.bq=ab end return ab.c end end do local function aa()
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
end a.br=function()local ab=a.cache.br if not ab then ab={c=aa()}a.cache.br=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.br()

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
			local b = al * 2
			if b < ak and ae(ah[b + 1], ah[b]) then
				b += 1
			end

const c = ah[b]
			if not ae(c, aj) then break end

ah[al] = c
			c.Index = al
			al = b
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
	b,
	c
)
const d= {}
	local e = al
	local f = ai[e]

while f do

const g = f.Parent
		if not g then break end

const h = {
			Position = aj[e],
			Label = f.Label,
		}

e = g
		f = ai[e]
		d[#d + 1] = h
	end

const g = #d
	for h = 1, math.floor(g / 2) do
		const i = g - h + 1
		d[h], d[i] = d[i], d[h]
	end

const h = {
		Position = b,
		Label = "",
	}

d[g + 1] = h

const i = d[1]
	if i and (i.Label ~= "" or (c and c(i.Position))) then
		const j = {
			Position = aj[ak],
			Label = "",
		}

table.insert(d, 1, j)
	end

return d
end

return function(
	ai,
	aj,
	ak,
	al,
	b,
	c,
	d,
	e,
	f
)
const g = if e then e.Edges else nil
	const h = if e then e.Nodes else nil

if h and (h[ak] or h[al]) then
		return nil
	end

const i = ai[al]
	const j = if d and ac.Humanoid then math.max(ac.Humanoid.WalkSpeed, 16) else 16

const k= {
		Serial = ak,
		Cost = 0,
		Heuristic = 0,
		Priority = 0,
		Index = 1,
		Label = "",
	}

const l = { k }
	const m= { [ak] = k }

while #l > 0 do
		const n = ag(l)
		const o = n.Serial

if o == al then
			return ah(m, ai, ak, o, c, f)
		end

n.Index = 0
		const p = aj[o]
		const q = if g then g[o] else nil

if not p then
			continue
		end

const r = ai[o]
		const s = if d then d[o] else nil

for t, u in p do
			if (q and q[t]) or (h and h[t]) then
				continue
			end

const v = m[t]
			const w = ai[t]

if (v and v.Index == 0) or not w then
				continue
			end

local x = (w - r).Magnitude
			if s and s[t] == u then
				x = ad(u, x, j)
			end

const y = n.Cost + x

if v then
				if y >= v.Cost then
					continue
				end

v.Cost = y
				v.Priority = y + v.Heuristic
				v.Parent = o
				v.Label = u
				af(l, v)
			else
				const z = if d then 0 else (w - i).Magnitude

const A= {
					Serial = t,
					Cost = y,
					Heuristic = z,
					Priority = y + z,
					Index = #l + 1,
					Parent = o,
					Label = u,
				}

m[t] = A
				af(l, A)
			end
		end
	end

return nil
end
end a.bs=function()local ab=a.cache.bs if not ab then ab={c=aa()}a.cache.bs=ab end return ab.c end end do local function aa()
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

const function al(b)
const c = ak[b]
		if c ~= nil then
			return c
		end

const d = ae[b]
		local e = true

if d then
			e = d()
		end

ak[b] = e
		return e
	end

for b, c in ag do
		if #c == 0 or not al(b) then
			continue
		end

for d, e in c do
			af(ai, e.From, e.To)

if e.BothWays then
				af(ai, e.To, e.From)
			end
		end
	end

for b, c in ah do
		if #c > 0 and al(b) then
			for d, e in c do
				aj[e] = true
			end
		end
	end

const b = if next(ai) then ai else nil
	const c = if next(aj) then aj else nil
	return if b or c then { Edges = b, Nodes = c } else nil
end
end a.bt=function()local ab=a.cache.bt if not ab then ab={c=aa()}a.cache.bt=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()
.LocalPlayer

const ad = a.d()
.Button
const ae = a.D().WalkTo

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
local b, c =ad("Toys", true, ac, ai)
	if c == "Red" then
		return false
	end

ad("Toys", nil, ac, ai)
	task.wait(if af == "Red Cannon" then 0.1 else 1)
	return true
end
end a.bu=function()local ab=a.cache.bu if not ab then ab={c=aa()}a.cache.bu=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()
.WaitWhile
const ad = a.bu()

const ae = a.D()const af = ae.HorizontalDistanceSquared
const ag = ae.Stopped
const ah = ae.MoveTowardFor
const ai = ae.WaitUntilLanded

return function(aj, ak, al)
if not ad"Red Cannon"then
		return false
	end

const b = ab.Character
	const c = ab.Humanoid
	const d = ab.Root

if al == 0 then

ac(function()
			return af(d.Position, aj) > 16
				and not ag(c)
		end, ak)
	else
		task.wait(ak)

if ag(c) then
			return false
		end

c.Jump = true
		c.Jump = false
		c.Jump = true
		c.Jump = false

if not ah(c, d, aj, al) then
			return false
		end

c.Jump = true
	end

return ai(b, c)
end
end a.bv=function()local ab=a.cache.bv if not ab then ab={c=aa()}a.cache.bv=ab end return ab.c end end do local function aa()
const ab = a.f()

const ac = a.D()
const ad = ac.Stopped
const ae = ac.WalkTo
const af = ac.Jump

const ag = Vector3.new(219, 4, 125)
const ah = Vector3.new(227, 4, 120)
const ai = Vector3.new(219, 18, 132)

return function(aj)
const ak, al = ab.Humanoid, ab.Root
	const b = workspace.Decorations.Misc:FindFirstChild"Blue Flower 5"

if not ae(ak, al, if b then ah else ag, 2) then
		return false
	end

task.wait(0.35)
	if ad(ak) then return false end
	af()

if b and not ae(ak, al, ai, 2) then
		return false
	end

return ae(ak, al, aj, 2)
end
end a.bw=function()local ab=a.cache.bw if not ab then ab={c=aa()}a.cache.bw=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.d()

const ae = a.a()
.RunService.PreRender
const af = a.E().ShiftLock

const ag = a.D()const ah = ag.HorizontalDistanceSquared
const ai = ag.Stopped

const aj = 70
const ak = 24

const al = 0.24

const b = 0.11

const c = 145

const d = 3

const e = RaycastParams.new()
e.FilterType = Enum.RaycastFilterType.Exclude
e.RespectCanCollide = true

local f = 0

const function g(h, i)
return math.sqrt(ah(h, i))
end

const function h()
if ad.Cache().EquippedParachute ~= "Glider" then
		return nil
	end

const i = ac.Humanoid
	const j = workspace.Gravity

return {
		WalkSpeed = i.WalkSpeed,
		JumpSpeed = if i.UseJumpPower then i.JumpPower else math.sqrt(2 * j * i.JumpHeight),
		Gravity = j,
		RootHeight = i.HipHeight + ac.Root.Size.Y / 2,
	}
end

const function i()
	e.FilterDescendantsInstances = { ac.Character }
	e.CollisionGroup = ac.Root.CollisionGroup
end

const function j(k, l)
const m = math.min(l, math.max(aj - k.WalkSpeed, 0) / c)
	return aj * m - c / 2 * m * m + k.WalkSpeed * (l - m)
end

const function k(l, m)
const n, o = ak, l.Gravity
	return (math.sqrt(n * n + 2 * o * math.max(m, 0)) - n) / o
end

const function l(m, n, o)
const p, q, r = m.WalkSpeed, m.JumpSpeed, m.Gravity

const s = q / r
	const t = ak / aj
	const u = (aj - p) / c

local v = al
	while true do
		const w = n - p * v
		if w <= 0 then
			return nil
		end

const x = q * v - r / 2 * v * v - o
		const y = x - w * t - 3

if y >= 0 then
			local z = math.sqrt(y / (r / 2 + t * c / 2))

if z > u then
				const A = ak - t * p
				const B = j(m, u) - p * u

const C = y + t * B
				z = (math.sqrt(A * A + 2 * r * C) - A) / r
			end

const A = j(m, z)
			if A < w then
				const B = w - A

return {
					Time = v + b + B / aj + z,
					OpenTime = v,
					CoastDistance = A,
					CloseHeight = x - B * t,
				}
			end

return nil
		end

if v >= s then
			return nil
		end

v = math.min(v + 0.04, s)
	end
end

const function m(n, o, p)
const q = workspace:Raycast(n + Vector3.new(0, 3, 0), Vector3.new(0, -o - p - 3, 0), e)
	return if q then Vector3.new(n.X, q.Position.Y + p, n.Z) else nil
end

const function n(o, p, q, r)
const s = Vector3.new(p.X - o.X, 0, p.Z - o.Z).Unit

if not m(p + s * 6, d, r.RootHeight) then
		return false
	end

const function t(u)
const v = r.JumpSpeed * u - r.Gravity / 2 * u * u
		return o + s * r.WalkSpeed * u + Vector3.new(0, v, 0)
	end

const u = {
		t(q.OpenTime / 2),
		t(q.OpenTime),
		p - s * q.CoastDistance + Vector3.new(0, q.CloseHeight, 0),
		p + Vector3.yAxis,
	}

const v = CFrame.lookAlong(Vector3.zero, s)
	local w = o

for x, y in u do
		if workspace:Blockcast(v + w, Vector3.new(3, 4, 3), y - w, e) then
			return false
		end

w = y
	end

return true
end

const function o(p, q, r)
const s = p.Y - q.Y + d
	const t = Vector3.new(q.X, p.Y, q.Z)
	local u, v = 0, 1

for w = 1, 4 do
		const x = (u + v) / 2
		const y = m(p:Lerp(t, x), s, r.RootHeight)

if y and p.Y - y.Y < d then
			u = x
		else
			v = x
		end
	end

return p:Lerp(t, u)
end

const function p(
	q,
	r,
	s,
	t,
	u
)
	const v = q[#q]
	if v then
		const w = v.Position
		const x = w.Y - r.Y > d
		const y = if x then g(w, r) else (r - w).Magnitude
		v.WalkTime = y / u.WalkSpeed
	end

table.insert(q, {
		Position = r,
		Usable = s,
		PathIndex = t,
		WalkTime = 0,
	})
end

const function q(r, s, t, u)
	const v = math.max(s.Y, t.Y)
	const w = math.abs(s.Y - t.Y) + d

const x = math.ceil(g(s, t) / 5)
	local y = s

for z = 1, x do
		const A = s:Lerp(t, z / x)
		const B = Vector3.new(A.X, v, A.Z)
		const C = if z == x then t else m(B, w, u.RootHeight)

if C and y.Y - C.Y > d then
			const D = o(y, C, u)

if g(y, D) > 1 then
				p(r, D, true, nil, u)
			end
		end

if z < x then
			p(r, C or A, C ~= nil, nil, u)
			y = C or y
		end
	end
end

const function r(s, t)
const u = #s
	const v= {}

const w= {
		[u] = 0,
	}

for x = u - 1, 1, -1 do
		const y = s[x]
		const z = y.Position
		local A = y.WalkTime + w[x + 1]

if y.Usable then
			const B= {}
			local C = 0

for D = x + 1, u do
				C += s[D - 1].WalkTime * t.WalkSpeed
				if C > 400 then
					break
				end

if not s[D].Usable then
					continue
				end

const E = s[D].Position
				const F = g(z, E)
				const G = w[D] + 0.15

if F / aj + al + b + G >= A then
					continue
				end

const H = l(t, F, E.Y - z.Y)
				if H and H.Time + G < A then
					table.insert(B, { Landing = D, TotalTime = H.Time + G, Flight = H })
				end
			end

table.sort(B, function(D, E)
return D.TotalTime < E.TotalTime
			end)

for D = 1, math.min(#B, 12) do
				const E = B[D]

if n(z, s[E.Landing].Position, E.Flight, t) then
					A = E.TotalTime
					v[x] = E.Landing
					break
				end
			end
		end

w[x] = A
	end

return v
end

const function s(
	t,
	u,
	v,
	w
)
	const x = r(v, w)
	local y = 1

while y <= #v do
		const z = x[y]

if z then
			table.insert(t, { Position = v[y].Position, Label = "" })
			table.insert(t, { Position = v[z].Position, Label = "Glide" })
			y = z
		else
			y += 1
			const A = v[y]

if A and A.PathIndex then
				table.insert(t, u[A.PathIndex])
			end
		end
	end
end

const function t(u, v)
const w = h()
	if not w or w.WalkSpeed <= 0 or aj <= w.WalkSpeed or os.clock() < f then
		return v
	end

i()
	const x= {}
	local y= {}

const function z(A, B)
const C = m(A, d, w.RootHeight)
		const D = C or A

p(y, D, C ~= nil, B, w)
		return D
	end

local A = z(u)

for B, C in v do
		const D = C.Label

if D == "" then
			const E = m(C.Position, d, w.RootHeight)
			q(y, A, E or C.Position, w)
			A = z(C.Position, B)
		elseif D == "Jump" or D == "Jump1" then
			A = z(C.Position, B)
		else
			s(x, v, y, w)
			table.insert(x, C)

y = {}
			A = z(C.Position)
		end
	end

s(x, v, y, w)
	return x
end

const function u(v, w)
const x = os.clock() + w

while not ai(v) and os.clock() < x do
		if v:GetState() == Enum.HumanoidStateType.Running then
			return true
		end
		ae:Wait()
	end

return false
end

const function v(w, x, y)
if (x:FindFirstChild"SteeringVelocity"~= nil) == y then
		w.Jump = false
		return true
	end

w.Jump = not w.Jump
	return false
end

const function w(x, y, z, A)
const B = y.Position
	const C = os.clock() + 1

while not ai(x) and os.clock() < C and ah(B, y.Position) < 36 do
		const D = y.Position
		const E = l(A, g(D, z), z.Y - D.Y)

if E and n(D, z, E, A) then
			return E
		end

const F = Vector3.new(z.X - D.X, 0, z.Z - D.Z)
		if F.Magnitude < 4 then
			break
		end

x:Move(F.Unit, false)
		ae:Wait()
	end

return nil
end

const function x(
	y,
	z,
	A,
	B,
	C
)
const D = os.clock()
	const E = D + C.Time + 2

const F = z.Position
	const G = Vector3.new(A.X - F.X, 0, A.Z - F.Z).Unit

const H = C.OpenTime
	local I, J, K, L = false, false, false, false
	ag.Jump()

while os.clock() < E do
		if ai(y) then
			y.Jump = false
			return false
		end

const M = z.Position
		const N = Vector3.new(A.X - M.X, 0, A.Z - M.Z)

const O = N:Dot(G)
		const P = os.clock() - D

if P > al and y.FloorMaterial ~= Enum.Material.Air then
			break
		end

if N.Magnitude > 1 then
			y:Move(N.Unit, false)
		else
			y:Move(Vector3.zero, false)
		end

if not J then
			const Q = z.CFrame.LookVector:Dot(N.Unit) > 0.97
			I = I or (P >= H and Q)

if I then
				J = v(y, z, true)
			end
		elseif not L then
			const Q = k(B, M.Y - A.Y)
			K = K or O <= j(B, Q)

if K then
				L = v(y, z, false)
			end
		end

ae:Wait()
	end

y.Jump = false

if not J and os.clock() - D > H + 0.5 then
		f = os.clock() + 30
	end

return u(y, 2) and ag.WalkTo(y, z, A, 4, false)
end

const function y(z)
const A, B = ac.Humanoid, ac.Root
	const C = h()

if not u(A, 2) then
		return false
	end

i()
	const D = if C then w(A, B, z, C) else nil

if not C or not D then
		return ag.WalkTo(A, B, z, 4, false)
	end

return x(A, B, z, C, D)
end

const function z(A)
const B, C = ac.Humanoid, ac.Root
	const D = h()

if not D or not af(false) or not u(B, 2) then
		return false
	end

i()
	const E = m(A, d, D.RootHeight)
	const F = if E then w(B, C, E, D) else nil

if not E or not F then
		return false
	end

return x(B, C, E, D, F) and math.abs(C.Position.Y - E.Y) < d
end

return {
	GetRoute = t,
	Glide = y,
	GlideOnly = z,
}
end a.bx=function()local ab=a.cache.bx if not ab then ab={c=aa()}a.cache.bx=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.D().WalkTo
const ad = a.bx().GlideOnly

const ae = Vector3.new(-340, 132, -378)

return {
	DiamondGlider = ad,
	Diamond1 = ad,
	Diamond2 = function(af)
return ac(ab.Humanoid, ab.Root, ae, 5) and ad(af)
	end,
	Diamond3 = ad,
}
end a.by=function()local ab=a.cache.by if not ab then ab={c=aa()}a.cache.by=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = Vector3.new(0, 0, 2)

const ad = a.D()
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
	const al, b = ab.Humanoid, ab.Root
	return af(al, b, ak, 0.2) and af(al, b, ak + ac, 0.2)
end

const function ak(al)
const b, c, d = ab.Character, ab.Humanoid, ab.Root
	task.wait(0.25)

if ae(c) then
		return false
	end

ag()
	return af(c, d, al, 1) and ah(b, c)
end

return {
	DropWait = ai,
	TunnelBearDrop = aj,
	Night = ak,
}
end a.bz=function()local ab=a.cache.bz if not ab then ab={c=aa()}a.cache.bz=ab end return ab.c end end do local function aa()
const ab = a.f()

const ac = a.a()
const ad = ac.RunService
const ae = ac.LocalPlayer

const af = a.D()
const ag = af.Stopped
const ah = af.Jump

const function ai(aj)
ab.Humanoid.Health = 0
	ae.CharacterAdded:Wait()

task.wait(1)
	return not ag(ab.Humanoid)
end

const function aj(ak, al)
const b, c = ab.Humanoid, ab.Root
	const d, e, f = ak.X, ak.Y, ak.Z + (if al then 10 else 0)
	const g = os.clock() + 2

while not ag(b) and os.clock() < g do
		const h = c.Position
		const i = math.abs(h.Y - e)

const j = d - h.X
		const k = f - h.Z
		const l = j * j + k * k

if
			al and i < 2 and b:GetState() == Enum.HumanoidStateType.Landed
			or not al and l < 16
		then
			return true
		end

if al or i > 2 then
			ah()
		end

b:Move(Vector3.new(j, 0, k).Unit, false)
		ad.PreRender:Wait()
	end

return false
end

const function ak(al)
return aj(al, false)
end

const function al(b)
return aj(b, true)
end

return {
	Reset = ai,
	MultiJump = ak,
	CoconutJump = al,
}
end a.bA=function()local ab=a.cache.bA if not ab then ab={c=aa()}a.cache.bA=ab end return ab.c end end do local function aa()
const ab = a.bv()
const ac = a.bu()

const ad= {
	KingBeetle = a.bw(),
	Glide = a.bx().Glide,
}

const ae = {
a.by(),
a.bz(),
a.bA(),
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
end a.bB=function()local ab=a.cache.bB if not ab then ab={c=aa()}a.cache.bB=ab end return ab.c end end do local function aa()a.b()

const function ac(ad)

const ae = #ad
	if ae == 0 then return nil end

if ae == 1 then
		return { Entry = ad[1], Axis = "X" }
	end

const af = ad[1].Position
	local ag, ah, ai = af.X, af.Y, af.Z
	local aj, ak, al = ag, ah, ai

for b = 2, ae do
		const c = ad[b].Position
		ag = math.min(ag, c.X)
		ah = math.min(ah, c.Y)
		ai = math.min(ai, c.Z)

aj = math.max(aj, c.X)
		ak = math.max(ak, c.Y)
		al = math.max(al, c.Z)
	end

const b, c, d = aj - ag, ak - ah, al - ai
	const e= if b >= c and b >= d then "X" elseif c >= d then "Y" else "Z"

table.sort(ad, function(f, g)
		return f.Position[e] < g.Position[e]
	end)

const f = (ae + 1) // 2
	const g= {}
	const h= {}

table.move(ad, 1, f - 1, 1, g)
	table.move(ad, f + 1, ae, 1, h)

return {
		Entry = ad[f],
		Axis = e,
		Left = ac(g),
		Right = ac(h),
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
	local b, c = ae.Left, ae.Right

const d= (af )[al] - (ak ).Position[al]
	const e = d * d

if d > 0 then
		b, c = c, b
	end

if b then
		ag, ah = ad(b, af, ag, ah, ai, aj)
	end

if not (e <= ah) then
		return ag, ah
	end

const f = ak.Position - af
	const g = f:Dot(f)
	if
		g < ah
		and not (aj and aj[ak.Id])
		and not (ai and workspace:Raycast(af, f, ai))
	then
		ag, ah = ak.Id, g
	end

if c and e <= ah then
		return ad(c, af, ag, ah, ai, aj)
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
end a.bC=function()local ab=a.cache.bC if not ab then ab={c=aa()}a.cache.bC=ab end return ab.c end end do local function aa()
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
end a.bD=function()local ab=a.cache.bD if not ab then ab={c=aa()}a.cache.bD=ab end return ab.c end end do local function aa()a.b()

const ac = a.bC()

const ad= a.bD()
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
	b,
	c
)
if b == ad then
		const d = ae or ac(ad)
		ae = d

const e = d(ak, ah, ag, c)
		return e, if e and al then d(al, nil, nil, c) else nil
	end

local d
local e = ai

local f
local g = math.huge

for h, i in b do
		if c and c[h] then
			continue
		end

const j = i - ak
		const k = j:Dot(j)

if k < e and not workspace:Raycast(ak, j, ag) then
			d = h
			e = k
		end

if al then
			const l = al - i
			const m = l:Dot(l)

if m < g then
				f = h
				g = m
			end
		end
	end

return d, f
end

const function ak(al, b)
return workspace:Raycast(al, b - al, ag) ~= nil
end

return {
	Find = aj,
	HasObstacle = ak,
}
end a.bE=function()local ab=a.cache.bE if not ab then ab={c=aa()}a.cache.bE=ab end return ab.c end end do local function aa()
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
end a.bF=function()local ab=a.cache.bF if not ab then ab={c=aa()}a.cache.bF=ab end return ab.c end end do local function aa()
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
end a.bG=function()local ab=a.cache.bG if not ab then ab={c=aa()}a.cache.bG=ab end return ab.c end end do local function aa()
return {
	DecorationsDestroyed = {
		3263,
		3264,
		3265,
	},
}
end a.bH=function()local ab=a.cache.bH if not ab then ab={c=aa()}a.cache.bH=ab end return ab.c end end do local function aa()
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
end a.bI=function()local ab=a.cache.bI if not ab then ab={c=aa()}a.cache.bI=ab end return ab.c end end do local function aa()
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
end a.bJ=function()local ab=a.cache.bJ if not ab then ab={c=aa()}a.cache.bJ=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.h().State

const ae = a.bs()
const af = a.bt()
const ag = a.bB()
const ah = a.bx().GetRoute

const ai = a.bE()
const aj = ai.Find
const ak = ai.HasObstacle

const al = a.D()
const b = al.HorizontalDistanceSquared
const c = al.Stopped
const d = al.InAir
const e = al.Jump
const f = al.WalkRoute

const g = a.a()
const h = g.WaitWhile
const i = g.LocalPlayer

const j= a.bD()
const k = (a.bF() )
const l = (a.bG() )
const m = (a.bH() )
const n = (a.bI() )
const o = (a.bJ() )

local p = false
local q = false

const function r(s, t)
	for u, v in s do
		const w = k[u]

for x, y in v do
			w[x] = if t then y else nil
		end
	end
end

const function s(
	t,
	u,
	v,
	w,
	x,
	y
)
if not y then
		const z = v == true
		if p ~= z then
			p = z
			r(n, z)
		end

const A = w == true
		if q ~= A then
			q = A
			r(o, A)
		end
	end

const z = x or j
	const A = y or k
	const B = if not y then af(l, m) else nil

const C, D = aj(t, u, z, B and B.Nodes)
	if not C or not D then return nil end

const E = if v and not y then n else nil
	const F = if not y
		then function(F)
return ak(t, F)
		end
		else nil

return ae(z, A, C, D, t, u, E, B, F)
end

const function t(u, v, w)
const x = (w - v.Position).Magnitude
	if x < 1 then return true end
	u:Move(Vector3.zero, false)
	const y = math.clamp(ad.route_tween_speed or 24, 8, 60)
	const z = g.TweenService:Create(v, TweenInfo.new(x / y, Enum.EasingStyle.Linear), {
		CFrame = CFrame.new(w) * v.CFrame.Rotation,
	})
	z:Play()
	while z.PlaybackState == Enum.PlaybackState.Playing do
		if c(u) or not ad.route_tween or ac.Root ~= v or not v.Parent then
			z:Cancel()
			break
		end
		g.RunService.Heartbeat:Wait()
	end
	const A = z.PlaybackState == Enum.PlaybackState.Completed and not c(u)
		and ac.Root == v and (w - v.Position).Magnitude <= 4
	z:Destroy()
	return A
end

const function u(v, w, x)
const y = ac.Character
	const z = ac.Humanoid
	const A = ac.Root

al.WaitUntilLanded(y, z)
	if c(z) then return false end

const B = x or s(A.Position, v, ad.cannon, ad.jump_shortcuts)
	if not B then
		const C = ac.Notify
C("No path found", w or "<no name>", { Type = "error" })

if b(A.Position, i.SpawnPos.Value.Position) > 81 then
			z.Health = 0
			i.CharacterAdded:Wait()
		end

task.wait(1)
		return false
	end

const C = nil

const D = if ad.glider then ah(A.Position, B) else B
	const E = if C then C.Draw(A.Position, D) else nil
	local F = true

for G, H in D do
		if c(z) then
			F = false
			break
		end

const I = H.Label
		const J = I == "Jump" or I == "Jump1"

if I ~= "" and not J then
			if ag(I, H.Position) == false then
				F = false
				break
			end
		elseif ad.route_tween and not J then
			if not t(z, A, H.Position) then
				F = false
				break
			end
		else
			const K = H.Position
			const L = A.Position.Y

if J then
				if I == "Jump1" and z.WalkSpeed > 55 then
					task.wait(0.1)
				end

local M

h(function()
					M = b(A.Position, K)
					return M > 16 and not c(z) and d(y, z)
				end, 4)

if c(z) then
					F = false
					break
				end

if M > 16 or math.abs(L - K.Y) > 2 then
					e()
				end
			end

const M = D[G + 1]
			if not f(z, A, K, M and M.Position, L) then
				F = false
				break
			end
		end
	end

z:Move(Vector3.zero, false)

if C then
		C.Clear(E)
	end
	return F
end

return {
	GetPath = s,
	Pathfind = u,
}
end a.bK=function()local ab=a.cache.bK if not ab then ab={c=aa()}a.cache.bK=ab end return ab.c end end do local function aa()a.b()

const ac = a.v().Items

const ad = a.f()
const ae = ad.Context

const af = a.a()
const ag = af.RunService
const ah = af.LocalPlayer
const ai = af.WaitWhile

const aj = a.d()
const ak = a.bq()

const al = a.bK().Pathfind
const b = a.D()
const c = b.Stopped

const d = a.y()
const e = d.DoDialog
const f = d.Dialog

const g = 500
const h = Vector3.new(-2, 0, 8)

const i = RaycastParams.new()
i.FilterDescendantsInstances = { workspace.Cave }
i.FilterType = Enum.RaycastFilterType.Include

local j
local k

const function l(m, n, o, p)
if n == "Glue Dispenser" or n == "Gummy Mask" or n == "Gummyballer" then
		return k(m)
	end

if not p and (ad.Root.Position - m).Magnitude > 9 and not j() then
		return false
	end

const q = ad.Root
	if (q.Position - m).Magnitude > 9 then
		if not al(m, n, o) then
			return false
		end

ai(function()
			return q.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

if (q.Position - m).Magnitude > 9 then
			return false
		end
	end
	return true
end

k = function(m)
const n = ad.Character
	const o = ad.Humanoid
	const p = ad.Root

if (p.Position - m).Magnitude > g then
		const q = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
const r = if q then q:FindFirstChild"Platform"else nil

if
			not r
			or not r:IsA"BasePart"
or not l(r.Position + h, "Gummy Bee Claimer", nil, true)
		then
			return false
		end

const s = workspace:GetServerTimeNow()
		const t = aj.Cache().PlayerActiveTimes.Gumdrops
		local u = if type(t) == "number" then math.clamp(2 - (s - t), 0, 2) else 0

while u > 0 and not c(o) do
			u -= ag.Heartbeat:Wait()
		end

if not b.WaitUntilLanded(n, o) then
			return false
		end

b.Jump()
		const v = os.clock() + 4

while not ac.GummyBee and os.clock() < v and ag.Heartbeat:Wait() do
			if c(o) then
				return false
			end
		end

aj.Event.PlayerActivesCommand{
			Name = "Gumdrops",
		}

if
			not ai(function()
				return not c(o) and (p.Position - m).Magnitude > g
			end, 4) or c(o)
		then
			return false
		end

if not b.WaitUntilLanded(n, o) then
			return false
		end
	end

return b.WalkTo(o, p, m, 8, true)
end

j = function()
if (ad.Root.Position - ak.GummyBearShop).Magnitude >= g then
		return true
	end

if table.find(aj.Cache().Accessories, "Gummy Mask") then
		const m = workspace.NPCs["Gummy Bear"]
		if not l(m.Platform.Position, "Gummy Bear", nil, true) then
			return false
		end

aj.Button("NPCs", nil, ah, m)
		const n = ai(function() return not f.Visible end, 4)

if not n then
			return false
		end

const o = ad.Root
		const p = e()

if not p then
			return false
		end

if
			not ai(function()
				return (o.Position - m.Platform.Position).Magnitude < g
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

const m = {
	"Cloud Boost",
	"Cloud Boost+",
}

const function n(
	o,
	p,
	q,
	r,
	s,
	t,
	u,
	v
)
const w = ad.Root
	const x = ad.Humanoid

const y = p * p
	const z = os.clock()

local A, B = w.Position
local C = 0

while true do
		if ae.Cancelled or ae.Cancelled2 or q and r and not q[r] then
			return false
		end

const D = w.Position
		const E = if u then o.Position else o

const F = E.X - D.X
		const G = E.Z - D.Z
		const H = F * F + G * G

if H < y then
			if v then
				const I = workspace:GetServerTimeNow()
				for J, K in m do
					const L = aj.GetBuffInfo(K)
					if L and I - L < 1 then
						v = nil
						break
					end
				end

if not (B and H > 9) then
					B = nil
					ag.Heartbeat:Wait()
					continue
				end
			else
				if t and r then
					ac.PreciseCollected[r] = true
				elseif s and q and r then
					q[r] = nil
				end

return true
			end
		end

B = true
		x:Move(Vector3.new(F, 0, G).Unit, false)
		const I = ag.PreRender:Wait()

if os.clock() - z > 0.2 and (w.Position - A).Magnitude < 0.1 then
			C += I
			if C > 0.1 then
				return false
			end
		else
			A = w.Position
			C = 0
		end
	end
end

return {
	Move = l,
	GummyLeave = j,
	FarmParticle = n,
}
end a.bL=function()local ab=a.cache.bL if not ab then ab={c=aa()}a.cache.bL=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.a()

const ad = ac.RunService
const ae = ac.LocalPlayer

const af = ac.WaitWhile
const ag = a.d()
.Button
const ah = a.bL().Move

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
			const b = ak.Platform.Value

if b and ah(ak.patharrow.Base.Position, `Hive{aj}`) then
				const c, d = ag("Hives", true, ae, b)

if c == "Claim Hive" and d ~= "Red" then
					ag("Hives", nil, ae, b)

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
	local ak, al, b = 6, 1, -1

if aj then
		ak, al, b = 1, 6, 1
	end

while not ae:FindFirstChild"Honeycomb"and ad.Heartbeat:Wait() do
		if aj and ai(aj) then
			break
		end

for c = ak, al, b do
			if ae:FindFirstChild"Honeycomb"or ai(c) then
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
end a.bM=function()local ab=a.cache.bM if not ab then ab={c=aa()}a.cache.bM=ab end return ab.c end end do local function aa()a.b()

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
const b= {}

const c= {
	["Coconut Crab (Lvl 12)"] = "CocoCrab",
	["King Beetle (Lvl 7)"] = "KingBeetle",
	["Stump Snail (Lvl 6)"] = "StumpSnail",
	["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
const d= {
	Stick = ad.StickBug,
	Snowbear = ad.Snowbear,
	["Windy Bee"] = ad.WindyMob,
	["Commando Chick"] = ad.Commando,
}

const function e(f)	for g, h in d do
		if string.find(f, g, 1, true) then
			return h
		end
	end

return nil
end

const function f(g, h)
	ad[g] = h

if g == "StumpSnail" then
		ah.avoidsnail = if h then true else nil
	end
end

const function g(h)
	if not h:IsA"Model"then
		return
	end

const i = h.Name
	if i == "Mondo Chick (Lvl 8)" then
		ad.Mondo = h
		ah.avoidmondo = true

if ae.Task1 and ah.mondo then
			af.Cancelled = true
		elseif ae.Task2 then
			af.Cancelled2 = true
		end

return
	end

const j = c[i]
	if j then
		const k = h:WaitForChild("Target", 2)
		if not k or not k:IsA"ObjectValue"or not h.Parent or not ae.Active then
			return
		end

if k.Value == ai then
			b[h] = j
			f(j, h)
		end

return
	end

const k = e(i)
	if k then
		k[h] = true
		return
	end

const l = string.find(i, "Vicious", 1, true) ~= nil
	const m = not l and string.find(i, "Aphid", 1, true) ~= nil

if l or m then
		if m and not ac.aphid then
			return
		end

const n = h:WaitForChild("HumanoidRootPart", 2)
		if not n or not n:IsA"BasePart"or not h.Parent or not ae.Active then
			return
		end

const o = ak(n.Position)
		if not o then
			return
		end

if l then
			ad.Vicious = {
				Instance = h,
				Gifted = string.find(i, "Gifted Vicious", 1, true) ~= nil,
				Lvl = tonumber(string.match(i, "%d+")) or 1,
				Field = o,
				Root = n,
			}

ah.vicious = ac.vicious
			ah.avoidvicious = true
		else
			ad.Aphid[h] = { Field = o, Root = n }
			ah.avoidaphid = true
		end
	else
		al[h] = true
		const n = ae.Task1

if n and n.Name == "antchallenge" then
			af.Cancelled = true
		end

if
			ac.avoid_mobs
			and (
				string.find(i, "Ladybug", 1, true)
				or string.find(i, "Rhino", 1, true)
				or i == "Spider (Lvl 4)"
				or string.find(i, "Mantis", 1, true)
				or string.find(i, "Scorpion", 1, true)
				or i == "Werewolf (Lvl 7)"
			)
		then
			const o = h:WaitForChild("Target", 2)
			if o and o:IsA"ObjectValue"and h.Parent and ae.Active then
				const p = o.Value

if p and p.Name == ai.Name then
					ag.Cancel("avoidmobs", true, ae.Task2, "Cancelled2", true)
				end
			end
		end
	end
end

const function h(i)
	const j = b[i]
	const k = ad.Vicious

if j then
		b[i] = nil
		f(j, nil)
	elseif ad.Mondo == i then
		ad.Mondo = nil
		ah.avoidmondo = nil
	elseif k and k.Instance == i then
		ad.Vicious = nil
		ah.avoidvicious = nil
		ah.vicious = nil
	elseif ad.Aphid[i] then
		ad.Aphid[i] = nil
		if not next(ad.Aphid) then
			ah.avoidaphid = nil
		end
	elseif al[i] then
		al[i] = nil
	elseif i:IsA"Model"then
		const l = e(i.Name)

if l then
			l[i] = nil
		end
	end
end

const i = workspace.Monsters
aj.Add("monsters1", i.ChildAdded:Connect(g))
aj.Add("monsters2", i.ChildRemoved:Connect(h))

for j, k in i:GetChildren() do
	task.spawn(g, k)
end

return true
end a.bN=function()local ab=a.cache.bN if not ab then ab={c=aa()}a.cache.bN=ab end return ab.c end end do local function aa()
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
const b = ac.Fuzzbomb

const c = os.clock
const d = task.delay
local e = c() - 10

const function f(g)
	if not g:IsA"BasePart"and not g:IsA"Folder"then
		return
	end

const h = g.Name
	if h == "WarningDisk" then
		if g.Size.X == 10 then
			ak[g.Position] = 8

if ae.Status == "farm" then
				const i = c()
				if i - e > 1 then
					e = i
					af.Cancelled2 = true
				end
			end
		end
	elseif h == "Guiding Star" then
		al[g] = {}
		ai("guiding", ab.guiding, ae.Task1, "Cancelled", true)
	elseif h == "DustBunnyInstance" and ab.fuzzbombs and g:IsA"BasePart"then
		const i = g:WaitForChild("Plane", 2)

if i and i:IsA"BasePart"and g.Parent and ae.Active then
			b[g] = {
				Plane = i,
			}

ah.fuzzbombs = true
			aj"fuzzbombs"
end
	end
end

const function g(h)
	if not h:IsA"BasePart"and not h:IsA"Folder"then
		return
	end

const i = h.Name
	if i == "WarningDisk" then
		if h.Size.X == 10 then
			const j = h.Position
			d(2, function()
				ak[j] = nil
			end)
		end
	elseif i == "Guiding Star" then
		al[h] = nil
	elseif i == "DustBunnyInstance" then
		b[h] = nil
	end
end

const h = workspace.Particles
ad.Add("particles1", h.ChildAdded:Connect(f))
ad.Add("particles2", h.ChildRemoved:Connect(g))
return true
end a.bO=function()local ab=a.cache.bO if not ab then ab={c=aa()}a.cache.bO=ab end return ab.c end end do local function aa()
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
const b = if al then al:FindFirstChild"Platform"else nil

if b and b:IsA"BasePart"then
				while (ak.Position - b.Position).Magnitude < 50 do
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
end a.bP=function()local ab=a.cache.bP if not ab then ab={c=aa()}a.cache.bP=ab end return ab.c end end do local function aa()a.b()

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

const b = ak.Spawner
		const c = ak.KillTime

if b and c then
			af[b] = c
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
end a.bQ=function()local ab=a.cache.bQ if not ab then ab={c=aa()}a.cache.bQ=ab end return ab.c end end do local function aa()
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
end a.bR=function()local ab=a.cache.bR if not ab then ab={c=aa()}a.cache.bR=ab end return ab.c end end do local function aa()a.b()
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
const b = ak.Items

const c = ac.EnabledTasks
const d = ac.CancelTask1
const e = ac.CancelTask2

const f = b.Shower
const g = b.Lob
const h = b.Bubble
const i = b.CogSaw
const j = b.Flame

const k = b.CrabCoconut
const l = b.ComboCoconut
const m = b.Coconut

const n = b.Precise
const o = b.PreciseGroup

const p = b.Field
const q = workspace.ServerTime
const r = os.clock

const s = a.d()
.Events
const t = getconnections(s.LocalFX.OnClientEvent)[1].Function
local u
const v = {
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

const function w(x)
return ad.hide_particles and not ad.hide_particles_bl[x]
end

const function x(y, z)
if y == "FallingStar" or y == "BeesmasLightsFallingStar" then
		const A = z

if A.Target == ae and ad.showers then
			const B = r()
			f[A.Pos] = {
				Start = B,
				End = B + 2,
			}

c.showers = true
			e"showers"
end

if w"Showers"then
			return
		end
	elseif y == "PluckedPetal" then
		const A = z

if (ad.petals or ad.quest_petals) and ai[A.ZoneName] then
			local B = p[A.ZoneName]
B.Petal[A.GoalPos] = {
				End = r() + A.Duration,
				Color = A.Color,
			}

c.petals = true
			e"petals"
end

if w"Petals"then
			return
		end
	elseif y == "Lob" then
		const A = z

if
			ad.lobs
			and not A.Caught
			and not A.Bounce
			and A.ID
			and A.Start
			and A.Goal
			and A.Icon
		then
			const B = workspace:GetServerTimeNow()
			const C = A.StartTime or B

g[A.ID] = {
				End = r() + (C + (A.FlightTime or 2) - B),
				Icon = A.Icon,
				Pos = A.Goal,
			}

c.lobs = true
			e"lobs"
end

if w"Lobs"then
			return
		end
	elseif y == "Bubble" then
		const A = z
const B = A.Action or "Spawn"

if B == "Pop" then
			h[A.ID] = nil
		elseif B == "TurnGold" then
			const C = h[A.ID]
			if C then
				C.Gold = true
			end
		elseif
			B == "Spawn"
			and (ad.bubbles or ad.pop_star or ad.face_bubbles or ad.face_gbubbles)
		then
			h[A.ID] = {
				Position = A.Pos,
				Gold = A.Gold,
				End = r() + (A.Dur or 4),
			}

c.bubbles = true
			e"bubbles"
end

if w"Bubbles"then
			return
		end
	elseif y == "CogSawProjectile" then
		const A = z

const B = {
			Start = A.Pos1,
			EndPos = A.Pos2,
			End = r() + (A.EndTime - q.Value),
		}

i[B] = true
		const C = af.Task1

if af.Status == "farm" and C and C.Name == "rbc" then
			ag.Cancelled2 = true
		end
	elseif y == "FallingCoconut" then
		const A = z
const B = A.Radius

if A.Target == ae or A.Combo then
			if B == 20 then
				k[A.Pos] = {
					Start = r(),
					End = r() + A.FallDuration,
				}

if af.Status == "farm" then
					ag.Cancelled2 = true
				end
			elseif B == 13 and A.Friendly then
				if A.Points and ad.combo then
					l[A.Pos] = {
						End = r() + A.Dur,
						Points = A.Points,
					}

c.combo = true
					if ad.combo_field then
						c.combococonutfield = true
						d"combococonutfield"
else
						e"combo"
end
				elseif ad.coconuts or ad.convert_coconut_stand then
					m[A.Pos] = {
						Start = r(),
						End = r() + A.Dur,
					}

c.coconuts = true
					e"coconuts"
end
			end
		end

if B ~= 20 and w(A.Combo and "Combo Coconuts" or "Coconuts") then
			return
		end
	elseif y == "PrecisionPopUp" then
		const A = z

if A.Player ~= ae or w"Precise Targets"then
			return
		end
	elseif y == "LocalTargetPracticeBeam" then
		const A = z
const B = A.Action

if B == "Make" then
			if
				A.Player == ae
				and (
					ad.precise
					or ad.precise_mark
					or ad.convert_precise_stand
					or ad.xflame
				)
			then
				local C = A.Pos
				local D = aj(C)

if D then
					local E = A.ID
					o[E] = A.FEID

n[E] = {
						Field = D,
						Position = C,
						End = r() + 2.5,
						Mark = A.Mark,
					}

c.precise = true
					c.preciseavoid = true
					c.precisemaintain = true
					e"preciseavoid"
end
			end

if A.Player ~= ae or w"Precise Targets"then
				return
			end
		elseif B == "Touch" then
			const C = n[A.ID]
			if C then
				C.Touched = true
			end

if w"Precise Targets"then
				return
			end
		elseif B == "TurnPurple" and w"Precise Targets"then
			return
		end
	elseif y == "LocalFlames" then
		const A = z

if A.PID == ae.UserId and (ad.flames or ad.scorching or ad.face_fires) then
			const B = A.P
			const C = j[B]
			const D = r() + math.min(A.T, 12)

if not C then
				j[B] = {
					Active = true,
					Position = B,

Dark = A.D,
					End = D,
				}

c.flames = true
				if ad.scorching then
					e"xflame"
end
				e"flames"
else
				C.Active = true
				C.Dark = A.D
				C.End = D
			end
		end

if w"Flames"then
			return
		end
	elseif y == "PuffshroomSporeThrow" and ad.puffs_enabled then

elseif y == "MythicMeteor" then

elseif y == "Triangulate" then

elseif y == "StarSaw" then
		if w"Star Saw"then
			return
		end
	elseif v[y] and ad.hide_particles then
		return
	end

return u(y, z)
end

if t then
	u = hookfunction(t, newcclosure(x))
	al[t] = true
end
return true
end a.bS=function()local ab=a.cache.bS if not ab then ab={c=aa()}a.cache.bS=ab end return ab.c end end do local function aa()a.b()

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

const b= {
	["rbxassetid://1629649299"] = "Focus",
	["rbxassetid://1472256444"] = "Baby Love",
	["rbxassetid://4097473201"] = "Dark Heat",
	["http://www.roblox.com/asset/?id=253828517"] = "Melody",
	["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
	["rbxassetid://8173559749"] = "Precision",
	["rbxassetid://1442859163"] = "Red Boost",
	["rbxassetid://1442863423"] = "Blue Boost",
}

const c = a.d()
.Events
const d = getconnections(c.CollectibleEvent.OnClientEvent)[1].Function
local e
const function f(g, h)
if g == "Spawn" then
		const i = h
const j, k, l, m = i.Dur, i.Pos, i.ID, i.Icon
		const n = i.Rainbow

if not j or not k or not l or not m then
			return e(g, i)
		end

const o = ad(k) or "None"
		const p = ah[o]

if p then
			local q
local r

if m == "rbxassetid://1472135114" or m == "rbxassetid://2028574353" then
				const s = p.TreatToken
				s[l] = k
				q = s
			elseif m == "rbxassetid://1629547638" then
				const s = p.TokenLink
				s[l] = k
				q = s
			else
				const s = b[m]
				if s then
					const t = p.BuffToken
					t[l] = { Pos = k, Name = s }
					q = t
				else
					local t = al[m]
					if t == nil then
						const u = ak(m, "%d+")
						t = if u then tonumber(u) else nil
						al[m] = t
					end

if n then
						const u = p.PriorityToken
						const v = p.PriorityTokenLoot
						u[l] = k
						v[l] = k
						q = u
						r = v

else
						const u = p.Token
						u[l] = k
						q = u
					end
				end
			end

ai[l] = {
				End = aj() + j,
				Bucket1 = q,
				Bucket2 = r,
			}
		end

if not ac.hide_tokens or ac.hide_honey_tokens and m ~= "rbxassetid://1472135114" then
			return e(g, i)
		end
	elseif g == "Collect" then
		const i = h
const j = i.ID
		const k = ai[j]

if k then
			ai[j] = nil
			k.Bucket1[j] = nil

const l = k.Bucket2
			if l then
				l[j] = nil
			end
		end
	end

if g ~= "Spawn" then
		return e(g, h)
	end
end

if d then
	e = hookfunction(d, newcclosure(f))
	af[d] = true
end
return true
end a.bT=function()local ab=a.cache.bT if not ab then ab={c=aa()}a.cache.bT=ab end return ab.c end end do local function aa()
const ab = a.v().Items
const ac = a.e()
const ad = a.C()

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
	const b = ab.TokensIdMap
	const c = ab.Field

const d = ab.Precise
	const e = ab.PreciseGroup
	const f = ab.PreciseCollected

const g = ab.Flame
	const h = ab.CogSaw

while true do
		const i = ah()
		local j = 1

for k, l in g do
			const m = l.End - i

if m <= 0 then
				g[k] = nil
			elseif m <= 1 then
				l.Active = false
				j = aj(j, m)
			else
				j = aj(j, m - 1)
			end
		end

for k, l in b do
			const m = l.End - i

if m <= 0 then
				b[k] = nil
				l.Bucket1[k] = nil

const n = l.Bucket2
				if n then
					n[k] = nil
				end
			else
				j = aj(j, m)
			end
		end

for k, l in d do
			const m = l.End - i

if m <= 0 then
				d[k] = nil
				e[k] = nil
				f[k] = nil
			else
				j = aj(j, m)
			end
		end

for k, l in al do
			const m = l.End - i

if m <= 0 then
				al[k] = nil
				l.Bucket[k] = nil
			else
				j = aj(j, m)
			end
		end

for k, l in ag do
			for m, n in l do
				const o = n.End - i

if o <= 0 then
					l[m] = nil
				else
					j = aj(j, o)
				end
			end
		end

for k in h do
			const l = k.End - i

if l <= 0 then
				h[k] = nil
			else
				j = aj(j, l)
			end
		end

for k, l in c do
			const m = l.Petal
			for n, o in m do
				const p = o.End - i

if p <= 0 then
					m[n] = nil
				else
					j = aj(j, p)
				end
			end
		end

ai(ak(j, 0.05, 1))
	end
end)
a.bN()
a.bO()
a.bP()
a.bQ()
a.bR()
a.bS()
a.bT()

const ah = a.I()
ah()

const ai = a.P()
ai()

const aj = a.K()
aj()

const ak = a.O()
ak()

const al = a.Y()
al.Connect()
return true
end a.bU=function()local ab=a.cache.bU if not ab then ab={c=aa()}a.cache.bU=ab end return ab.c end end do local function aa()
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
end a.bV=function()local ab=a.cache.bV if not ab then ab={c=aa()}a.cache.bV=ab end return ab.c end end do local function aa()
const ab = a.a()
.LocalPlayer
const ac = a.C()

const ad = a.h()const ae = ad.GetUpdateEvent
const af = ad.OnChange

const ag = a.bi()
const ah = a.bV()
const ai = ah.FormatNum
const aj = ah.FormatTime

const ak = ae"uptime"
const al = ae"server_uptime"
const b = ae"session_honey"
const c = ae"honey_per_hour"
const d = ae"honey_last_hour"

if not ak or not al or not b or not c or not d then
	return false
end

const e = ab.CoreStats.Honey
const f = workspace.ServerTime

const g = 3600
const h= {}
const i= {}

local j = 1
local k = 0

local l = 0
local m = e.Value

local n = m
local o = os.clock()

ac.Add("home", function()
	while true do
		const p = os.clock()
		const q = p - o

const r = e.Value
		const s = r - n

const t = r - m
		m = r

if t > 0 then
			k += 1
			h[k] = p
			i[k] = t
			l += t
		end

const u = p - g
		while j <= k and h[j] <= u do
			l -= i[j]
			h[j] = nil
			i[j] = nil
			j += 1
		end

if j > k then
			j = 1
			k = 0
			l = 0
		end

ak(aj(q))
		al(aj(f.Value))
		b(ai(s))
		c(ai(s / math.max(q, 1) * 3600))
		d(ai(math.max(0, l)))
		ag.Refresh()
		task.wait(1)
	end
end)

af("reset_stats", function()
	o = os.clock()
	const p = e.Value
	n = p
	m = p
	l = 0

table.clear(h)
	table.clear(i)

j = 1
	k = 0
end)

return true
end a.bW=function()local ab=a.cache.bW if not ab then ab={c=aa()}a.cache.bW=ab end return ab.c end end do local function aa()a.b()

const ac = a.C()
const ad = a.g()

const ae = a.h()
const af = ae.State

const ag = a.f()
const ah = ag.Context

const ai = a.d()
const aj = ai.SecureCall

const ak = ai.LocalCollect
const al = ai.ClickManager

const function b(c)
	ah.Cancelled = true

if type(c) == "boolean" then
		ad.Cancel("sprinklers", c, ag.Task2, "Cancelled2", true)
	end

if c and not ac.Get"autodig"then
		ac.Add("autodig", function()
			while true do
				if ag.StopDig then
					task.wait(0.1)
					continue
				end

aj(ak.Run, al)
				const d = aj(ak.GetCollectorCooldown, al)
				task.wait(d)
			end
		end)
	elseif not c then
		ac.Cancel"autodig"
end
end

ae.OnChange("autofarm", b)
b(af.autofarm)

return true
end a.bX=function()local ab=a.cache.bX if not ab then ab={c=aa()}a.cache.bX=ab end return ab.c end end do local function aa()a.b()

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
	const b = workspace.Sprouts
	const c = workspace.Toys

for d, e in workspace:GetDescendants() do
		if
			e:IsA"BasePart"
or e:IsA"Part"
or e:IsA"WedgePart"
or e:IsA"TrussPart"
or e:IsA"UnionOperation"
or e:IsA"SpawnLocation"
then
			if e.CollisionGroup == "BoostBallBarrier" then
				e:Destroy()
			else
				e.Material = Enum.Material.Plastic
				e.Reflectance = 0
			end
		elseif
			(e:IsA"Decal"or e:IsA"Texture")
			and e.Texture ~= "rbxassetid://3581259086"
			and not e:IsDescendantOf(c)
			and (not ai or not e:IsDescendantOf(ai))
			and (not aj or not e:IsDescendantOf(aj))
			and not e:IsDescendantOf(ak)
		then
			e:Destroy()
		elseif
			e.ClassName == "ParticleEmitter"
			and e.Name ~= "PuffshroomSpores"
			and not e:IsDescendantOf(ak)
			and not e:IsDescendantOf(al)
			and not e:IsDescendantOf(b)
		then
			e:Destroy()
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
const b = if al then al:FindFirstChild"HiveModels"else nil

if b then
		b:Destroy()
	end

const c = workspace:FindFirstChild"HivePlatforms"
if c then
		for d, e in c:GetChildren() do
			for f, g in e:GetChildren() do
				if g.Name == "Platform" and g:IsA"Part"then
					g.CanCollide = false
				elseif g.Name ~= "Hive" and g.Name ~= "PlayerRef" then
					g:Destroy()
				end
			end
		end
	end

const d = workspace:FindFirstChild"Decorations"
if d then
		const e = d:FindFirstChild"Misc"
if e then
			for f, g in e:GetChildren() do
				if
					string.find(g.Name, "Blue Flower", 1, true)
					or g.Name == "Bamboo"
					or g.Name == "Bush"
					or g.Name == "Mushroom"
				then
					g:Destroy()
				end
			end
		end

for f, g in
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
			const h = d:FindFirstChild(g)
			if h then
				h:Destroy()
			end
		end

for f, g in d:GetChildren() do
			const h = g.Name
			if
				h == "ShopWord"
				or string.find(h, "Dandelion", 1, true)
				or string.find(h, "Clover", 1, true)
				or string.find(h, "Rose", 1, true)
				or string.find(h, "Sign", 1, true)
				or string.find(h, "Glider", 1, true)
			then
				g:Destroy()
			end
		end
	end

for e, f in workspace:GetChildren() do
		if f:IsA"Part"and f.CollisionGroup == "BoostBallBarrier" then
			f:Destroy()
		end
	end
end

ae.OnChange("hide_textures", ag)
ag(af.hide_textures)

ae.OnChange("hide_decorations", ah)
ah(af.hide_decorations)
return nil
end a.bY=function()local ab=a.cache.bY if not ab then ab={c=aa()}a.cache.bY=ab end return ab.c end end do local function aa()
const ab = a.ac()
ab()
return true
end a.bZ=function()local ab=a.cache.bZ if not ab then ab={c=aa()}a.cache.bZ=ab end return ab.c end end do local function aa()a.b()

const ac = a.h().State

const ad = a.f()
const ae = ad.Context

const af = a.g()
const ag = af.EnabledTasks
const ah = af.Queue
const ai = af.Fallback

const aj = a.d()
.IsPlayerFrozen
const ak = a.C()

const al = a.a()
const b = al.LocalPlayer
const c = al.RunService

const d = 1
const e= {}

const function f(g)	for h, i in g do
		if ae[i] then
			return true
		end
	end

return false
end

const function g()
return ad.Active and ac.autofarm and ad.Humanoid.Health > 0
end

const function h(i, j)
ae.Cancelled = nil
	ae.Cancelled2 = nil

if j then
		ad.Task2 = i
		const k = af.Priorities.movetofield

if k and i.Priority > k then
			ad.Status = "farm"
		end
	else
		ad.Task1 = i
		ad.Task2 = nil
	end

const k, l = xpcall(i.FN, function(k)
		return debug.traceback(tostring(k), 2)
	end, ae)
	ad.Status = nil

if j then
		ad.Task2 = nil
		ae.Priority = nil
	end

if k then
		return l
	end

const m = os.clock()
	const n = e[i.Name]

if not n or m - n >= d then
		e[i.Name] = m

const o = ad.Notify
o(`Task Error: {i.Name}`, tostring(l), { Type = "error", Persistent = true })
	end

return nil
end

const function i()
for j, k in ai do
		if not g() or ae.Cancelled then
			return false
		end

if
			ag[k.Name]
			and not (k.SkipConditions and f(k.SkipConditions))
			and not h(k, true)
		then
			return false
		end
	end
	return true
end

const function j(k)
table.clear(ae)

if k then
		for l, m in k do
			ae[l] = m
		end
	end

return i()
end

const function k()
	ak.Add("farm", function()
		while c.Heartbeat:Wait() do
			if ad.Humanoid.Health == 0 then
				b.CharacterAdded:Wait()
				task.wait(1)
				continue
			end

if g() then
				table.clear(ae)

for l, m in ah do
					if not g() then
						break
					end

if
						ag[m.Name]
						and (m.Name == "menus" or not aj())
						and not (m.SkipConditions and f(m.SkipConditions))
					then

const n = h(m, false)
						if n == "farm" then i() end
						ad.Task1 = nil

if not n or n == "farm" or ae.Cancelled then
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
	Farm = j,
	Start = k,
}
end a.b_=function()local ab=a.cache.b_ if not ab then ab={c=aa()}a.cache.b_=ab end return ab.c end end do local function aa()a.b()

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
const b = ai.WaitWhile

const c = a.d()
const d = c.IsMobReady
const e = c.Cache

const f = a.i()
const g = f.Find
const h = f.Set

const i = a.bL()
const j = a.bK().Pathfind

const k = a.b_().Farm
const l = a.h()

local m = 0
local n
local o

const function p()
	const q = l.GetUpdateEvent"sprouts_left"
if q then
		q(`Amount Left: {m}`)
	end
end

l.OnChange("sprouts_amount", function(q)
	if type(q) == "number" and q >= 0 and q % 1 == 0 then
		m = q
		p()
	end
end)

const function q()
	local r = 0
	for s in ah do
		r += 1
	end
	return r
end

const function r(s)
for t, u in ah do
		if u.Field == s then
			return true
		end
	end
	return false
end

const function s(t, u, v)
h(u.Field, true)

while t.Parent and ak.Heartbeat:Wait() and not af.Cancelled do
		k()
	end

if af.Cancelled then
		return false
	end

ag.SproutLooting = true
	af.Priority = 0

local w = os.clock()
	local x, y

const z= {
		Loot = true,
	}

while not af.Cancelled and os.clock() - w < 20 and ak.Heartbeat:Wait() do
		if ae.Humanoid.Health == 0 then
			af.Cancelled = nil
			al.CharacterAdded:Wait()
			task.wait(1)
			continue
		end

if not v or ad.sprouts_collect then
			if k(z) then
				x = os.clock()
			end

if x and os.clock() - x > 1.5 then
				break
			end
		end

if y then
			for A, B in ah do
				if B.Field == u.Field then
					ag.SproutLooting = nil
					n = A
					o = B

const C = ae.Console
C.Status(nil, "Farming", B.RarityName, "Sprout in", B.Field)
					return s(A, B, true)
				end
			end
		end

if
			ad.sprouts_plant
			and ad.field == u.Field
			and m > 0
			and (u.Field ~= "Stump Field" or not d"StumpSnail")
			and (u.Field ~= "Coconut Field" or not d"CoconutCrab")
			and (u.Field ~= "Mountain Top Field" or not ag.Mondo)
			and (not ad.sprouts_plant_day and not ad.sprouts_plant_night or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5) or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5)
			and not r(u.Field)
		then
			const A = e()
			const B = A.PlayerActiveTimes["Magic Bean"]
			const C = A.Eggs.MagicBean

if C and C > 0 and (not B or workspace:GetServerTimeNow() - B > 5) then
				m -= 1
				p()

c.Event.PlayerActivesCommand{
					Name = "Magic Bean",
				}

const D = ae.Console
D.Log("Planting sprout in", u.Field)

w = os.clock()
				x = nil
				y = true
			end
		end
	end

ag.SproutLooting = nil
	return true
end

const function t()
const u = e()
	const v = u.Eggs.MagicBean
	local w = q()

if v and v > 0 then
		const x = ae.Console
x.Status(nil, "Planting sprout in", ad.field)
		h(ad.field)

if g(ae.Root.Position) ~= ad.field then
			if not i.GummyLeave() then
				return false
			end

if not j(ae.FieldPosition, ad.field) then
				return false
			end
		end

const y = u.PlayerActiveTimes["Magic Bean"]
		if y and workspace:GetServerTimeNow() - y < 5 then
			b(function()
				return not af.Cancelled and q() <= w
			end, 5)

if af.Cancelled then
				return false
			end

if q() > w then
				return true
			end
		end

m -= 1
		p()

c.Event.PlayerActivesCommand{
			Name = "Magic Bean",
		}

b(function()
			return not af.Cancelled and q() <= w
		end, 5)

if af.Cancelled then
			return false
		end

if q() > w then
			return true
		end
	end

return true
end

ac.Add("sprouts", function(u)
	if not next(ah) and not (ad.sprouts_plant and m > 0) then
		ac.EnabledTasks.sprouts = nil
		return true
	end

if n and (not n.Parent or not ag.SproutCurrentRarity) then
		n = nil
		o = nil
		ag.SproutCurrentRarity = nil
	end

const v = n ~= nil
	if not v then
		local w
		local x, y
		const z = ae.Root.Position

for A, B in ah do
			const C = B.Field
			const D = B.Rarity

if
				(
					C == ad.field
					or ad.sprouts_enabled and not ad.sprouts_rarity_bl[B.RarityName]
				)
				and not (
					C ~= ad.field and ad.sprouts_fields_bl[C]
					or C == "Stump Field" and d"StumpSnail"
or C == "Coconut Field" and d"CoconutCrab"
or C == "Mountain Top Field" and ag.Mondo
				)
			then
				const E = B.Pos
				const F = E.X - z.X
				const G = E.Z - z.Z
				const H = F * F + G * G

if
					not x
					or not y
					or D > x.Rarity
					or D == x.Rarity and H < y
				then
					w = A
					x = B
					y = H
				end
			end
		end

if w and x then
			n = w
			o = x
			ag.SproutCurrentRarity = x.Rarity
		end
	end

const w = n
	const x = o

if not w or not x then
		if
			ad.sprouts_plant
			and m > 0
			and (ad.field ~= "Stump Field" or not d"StumpSnail")
			and (ad.field ~= "Coconut Field" or not d"CoconutCrab")
			and (ad.field ~= "Mountain Top Field" or not ag.Mondo)
			and (
				not ad.sprouts_plant_day and not ad.sprouts_plant_night
				or ad.sprouts_plant_night and (aj.ClockTime >= 19 or aj.ClockTime <= 5)
				or ad.sprouts_plant_day and aj.ClockTime < 19 and aj.ClockTime > 5
			)
		then
			return t()
		end

return true
	end

if not v then

const y = ae.Console
y.Status(nil, "Farming", x.RarityName, "Sprout in", x.Field)
	end

return s(w, x)
end)
return nil
end a.b0=function()local ab=a.cache.b0 if not ab then ab={c=aa()}a.cache.b0=ab end return ab.c end end do local function aa()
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
end a.b1=function()local ab=a.cache.b1 if not ab then ab={c=aa()}a.cache.b1=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()

const ad = a.f()
const ae = ad.Context

const af = a.h()
const ag = af.State

const ah = a.a()
const ai = ah.LocalPlayer
const aj = ah.WaitWhile

const ak = a.d()
const al = a.bL().Move
const b = a.y().Dialog

const c = 1
const d = 60

local e = 0
const f= {}

const g= {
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

const function h(i, j)
const k = g[i]
	if not k then
		return true
	end

if k.Bees and ad.Bees < k.Bees then
		return false
	end

return not k.Gate or ak.IsGateOpen(k.Gate, j)
end

const function i(j)
if j ~= "Bee Bear" then
		return ak.NPCData[j ]
	end

for k, l in ak.NPCData do
		if l.DisplayName == "Bee Bear" and l.Model then
			return l
		end
	end

return nil
end

const function j(k)
const l = ak.QuestData[k]
	const m = if l then l.DisplayName else nil
	return if type(m) == "string" then m else k
end

const function k(l, m)
const n, o = ak.GetNextEventPhase(l.Name, m)
	const p = if n then l.Events[n] else nil

if p and (o == "Start" or o == "Finish") then
		if p.Type == "Single Quest" then
			return o, j(p.Quest)
		elseif p.Type == "Repeat Quest" then
			return o, nil
		end
	end

const q, r = ak.ResolveOverrideEvent(l.Name)
	if q and q.Type == "Single Quest" and (r == "Start" or r == "Finish") then
		return r, j(q.Quest)
	end

return nil, nil
end

const function l(m, n, o, p)
const q = n.Model
	const r = if q then q:FindFirstChild"Platform"else nil

if not q or not r or not r:IsA"BasePart"then
		return false
	end

const s = ad.Console
s.Status(nil, if o == "Start" then "Starting" else "Claiming", p or "quest", "from", m)

if not al(r.Position, m) then
		return false
	end

ak.Button("NPCs", nil, ai, q)
	aj(function()
		return not ae.Cancelled and not b.Visible
	end, 4)

if ae.Cancelled then
		return false
	end

if not b.Visible then
		s.Error("Failed to open", m, "dialog")
		return false
	end

task.wait(0.2)
	return true
end

ac.Add("claim_quests", function(m)
	if os.clock() < e then
		return true
	end

const n = ak.Cache()

for o in ag.quest_claim do
		if os.clock() < (f[o] or 0) or not h(o, n) then
			continue
		end

const p = i(o)
		if not p then
			continue
		end

const q, r = k(p, n)
		if q then
			if not l(o, p, q, r) and not ae.Cancelled then
				f[o] = os.clock() + d
			end

return false
		end
	end

e = os.clock() + c
	return true
end, nil, { "Passive" })

const function m()
	table.clear(f)
	e = 0
	ac.Cancel("claim_quests", next(ag.quest_claim) ~= nil, ad.Task1, "Cancelled", true)
end

m()
af.OnChange("quest_claim", m)

return nil
end a.b2=function()local ab=a.cache.b2 if not ab then ab={c=aa()}a.cache.b2=ab end return ab.c end end do local function aa()a.b()

const ac = a.v().Items.Sprout

const ad = a.f()
const ae = ad.Context
const af = a.h().State

const ag = a.d()
const ah = a.bL()
const ai = a.i()
const aj = a.b_().Farm

const ak = a.a()
const al = ak.LocalPlayer
const b = ak.Lighting
const c = ak.RunService.Heartbeat
const d = ak.WaitWhile

const e= {}
const f= {}

const g= {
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

const h= {
	["Honey Wreath"] = true,
	["Beesmas Feast"] = true,
	["Honeyday Candles"] = true,
	Samovar = true,
	Stockings = true,
	["Onett's Lid Art"] = true,
}

const function i(j, k)
const l = g[j]
	if l and ad.Bees < l then
		return false
	elseif j == "Coconut Dispenser" and ag.IsMobReady"CoconutCrab"then
		return false
	elseif
		j == "Night Memory Match"
		and (b.ClockTime < 19 and b.ClockTime > 5 or ad.Humanoid.WalkSpeed > 50)
	then
		return false
	elseif
		(j == "Mythic Meteor Shower" or j == "Free Royal Jelly Dispenser" or j == "Gummy Beacon")
		and not af.cannon
	then
		return false
	end

local m
if j == "Strawberry Dispenser" or j == "Honeyday Candles" then
		m = "Red HQ"
	elseif j == "Blueberry Dispenser" then
		m = "Blue HQ"
	end
	if m and not ag.IsGateOpen(m, k) then
		return false
	end

return true
end

const function j(k)
for l in af.printer_eggs do
		const m = l:gsub(" Egg", ""):gsub(" ", "")
		const n = k.Eggs[m] or 0

if n > 0 then
			return l
		end
	end
	return nil
end

const function k(l, m, n)
if not i(l, n) or l == "Glue Dispenser" and (n.Eggs.Gumdrops or 0) <= 0 then
		return 30
	end

const o = workspace:GetServerTimeNow()
	if l == "Sticker Printer" then
		const p = n.SystemTimes.StickerPrinter
		if p and o - p < 3600 then
			return 3600 - (o - p)
		end

if not j(n) then
			return 30
		end
	else
		local p = e[l]
		local q = if not p then f[l] else nil

if not p and not q then
			const r = m:FindFirstChild"Cooldown"
const s = if not p then m:FindFirstChild"PlaytimeCooldown"else nil

if r and r:IsA"NumberValue"then
				const t = r.Value
				p = t
				e[l] = t
			elseif s and s:IsA"NumberValue"then
				const t = s.Value
				q = t
				f[l] = t
			else
				return 300
			end
		end

if not p and not q then
			return 300
		end

const r = n.ToyTimes[l]
		if p and r and math.floor(o) - r < p then
			return p - (math.floor(o) - r)
		end

if q then
			const s = ag.StatTools.GetTotalPlaytime(n, true)
			if not s then
				return 30
			end

const t = n.ToyPlaytimes
			const u = s - (t and t[l] or 0)

if u < q then
				return q - u
			end
		end
	end

const p, q = ag.Button("Toys", true, al, m)
	return if p and q ~= "Red" then 0 else 30
end

const function l(m)

const n = if m == "Snow Machine" then "Blue Flower Field"
		elseif m == "Honeystorm" then "Clover Field"
		else nil

if n then
		ai.Set(n)
	end

const o= {
		Loot = true,
		Loot2 = m ~= "Snow Machine",
		IgnoreMask = true,
		IgnoreMats = true,
		IgnoreConvert = true,
		IgnoreSprinklers = true,
		IgnoreStatus = true,
	}

if not n then
		o.Origin = ad.Root.Position
		o.Range = 25

o.IgnoreField = true
		o.IgnoreFlower = true
		o.IgnorePrio = true
		o.IgnoreHeight = m ~= "Onett's Lid Art"
	end

const p = table.clone(ae)
	const q = os.clock() + (if n then 35 else 5)

while not ae.Cancelled and ad.Active and af.autofarm and os.clock() < q do
		aj(o)
		c:Wait()
	end

if ae.Cancelled then
		return false
	end

table.clear(ae)

for r, s in p do
		ae[r] = s
	end

return true
end

const function m(n)
	if n == "Stockings" then
		return
	end

const o = tick()
	local p

d(function()
		const q = debug.getupvalue(ag.CameraCutScenes, 3)
		const r = if type(q) == "table" then q[1] else nil

if r and not r.Completed and r.StartTick >= o - 1 then
			if n ~= "Beesmas Feast" or r.ShowDur == 0.41 then
				p = r
				return false
			end
		end

return not ae.Cancelled
	end, if n == "Beesmas Feast" then 10 else 5)

if p then
		d(function()
			return not ae.Cancelled and not p.Completed
		end, 5)
	end
end

const function n(o, p, q)
const r = ad.Console
r.Status(true, "Doing", o)

if not ah.Move(p.Position, o, q, true) then
		return false
	end

const s = ag.Cache()
	const t = p.Instance

if k(o, t, s) > 0 then
		return true
	end

if o == "Sticker Printer" then
		const u = j(s)
		const v = ag.StickerPrinterAnimator

if u and not v.IsAnimating then
			r.Status(nil, "Doing", o, `({u})`)
			ag.Event.StickerPrinterActivate(u)

d(function()
				return not ae.Cancelled and not v.IsAnimating
			end, 5)
		end

return not ae.Cancelled
	end

const u = o == "Sprout Summoner" and af.sprouts_enabled
	const v= {}

if u then
		for w in ac do
			v[w] = true
		end
	end

r.Status(nil, "Doing", o)
	ag.Button("Toys", false, al, t)

const w = d(function()
		if ae.Cancelled then
			return false
		end
local
w, x =ag.Button("Toys", true, al, t)
		return x ~= "Red"
	end, 5)

if ae.Cancelled then
		return false
	end

if not w then

return true
	end

if h[o] then
		m(o)
		return not ae.Cancelled and l(o)
	elseif o == "Snow Machine" or o == "Honeystorm" then
		return l(o)
	elseif o:find("Memory Match", 1, true) then
		d(function()
			return not ae.Cancelled
		end, 2)

return false
	elseif u then
		const x = d(function()
			if ae.Cancelled then
				return false
			end

for x in ac do
				if not v[x] then
					return false
				end
			end

return true
		end, 2)

return x and not ae.Cancelled
	end

return true
end

return {
	DoToy = n,
	GetCooldown = k,
}
end a.b3=function()local ab=a.cache.b3 if not ab then ab={c=aa()}a.cache.b3=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.h()
const af = ae.State

const ag = a.bL()
const ah = a.bK().GetPath
const ai = a.bq()

const aj = a.d()
const ak = a.b3()

local al, b = 0, 0
local c

const d= {}
const e= {}

const function f(g)
	const h = (d[g] or 0) + 1
	d[g] = h
	e[g] = os.clock() + math.min(60 * 2 ^ (h - 1), 1800)
end

const g= {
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

const h = {
	["Wealth Clock"] = g["Wealth Clock"],
}

const function i(j, k)
const l = {}
	local m = 300
	const n = if k then h else g

for o, p in n do
		if not ae.Values[p] then
			continue
		end

const q = workspace.Toys:FindFirstChild(o)
		const r = if q then q:FindFirstChild"Platform"else nil
		const s = if r and r:IsA"BasePart"then r else nil

if q and s then
			const t = (e[o] or 0) - os.clock()
			const u = math.max(ak.GetCooldown(o, q, j), t)

if u > 0 then
				m = math.min(m, u)
			else
				l[o] = {
					Instance = q,
					Position = s.Position,
				}
			end
		end
	end

return l, m
end

const function j(k)
const l = ad.Root.Position
	local m
local n = math.huge

for o, p in k do
		const q = o == "Glue Dispenser"
		const r = q and (l - p.Position).Magnitude > 500

if r and not c then
			const s = workspace.Toys:FindFirstChild"Gummy Bee Claimer"
const t = if s then s:FindFirstChild"Platform"else nil

if t and t:IsA"BasePart"then
				c = t
			else
				continue
			end
		end

const s = if r and c then assert(c).Position else p.Position
		const t = (l - s).Magnitude

local u
local v = t

if t > 9 and not (q and s == p.Position) then
			u = ah(l, s, af.cannon, af.jump_shortcuts)

if not u then
				f(o)
				k[o] = nil
				continue
			end

v = 0
			local w = l

for x, y in u do
				v += (y.Position - w).Magnitude
				w = y.Position
			end
		end

if o == "Night Memory Match" then
			return {
				Name = o,
				Waypoints = u,
			}
		end

if v < n then
			const w= {
				Name = o,
				Waypoints = if q then nil else u,
			}

n = v
			m = w
		end
	end

return m
end

ac.Add("toys", function(k, l)
	const m = l == true
	const n = if m then b else al

if os.clock() < n then
		return true
	end

const o = aj.Cache()
	const p, q = i(o, m)

while next(p) and not k.Cancelled do
		const r = (ad.Root.Position - ai.GummyBearShop).Magnitude < 500
		if r and not p["Glue Dispenser"] and not ag.GummyLeave() then
			return false
		end

const s= if r and p["Glue Dispenser"]
			then { Name = "Glue Dispenser" }
			else j(p)

if not s then
			break
		end

const t = p[s.Name]
		const u = s.Name
		p[u] = nil

if not ak.DoToy(u, t, s.Waypoints) then
			if not k.Cancelled then
				f(u)
			end
			return false
		end
		d[u] = nil
	end

if k.Cancelled then
		return false
	end

if m then
		b = os.clock() + q
	else
		al = os.clock() + q
	end

return true
end, nil, { "Passive" })

const function k(l, m, n)
	if l == true and not n then
		ae.Set("toys_enabled", true, true)
	end

table.clear(d)
	table.clear(e)

al, b = 0, 0
	ac.Cancel("toys", af.toys_enabled, ad.Task1, "Cancelled", true)
end

k()
ae.OnChange("toys_enabled", k)

for l, m in g do
	ae.OnChange(m, k)
end

ae.OnChange("printer_eggs", function()
	al, b = 0, 0
	ac.Cancel("toys", af.toys_enabled, ad.Task1, "Cancelled", true)
end)

return nil
end a.b4=function()local ab=a.cache.b4 if not ab then ab={c=aa()}a.cache.b4=ab end return ab.c end end do local function aa()
const ab = a.f()
const ac = a.g()
const ad = a.i()

const ae = a.h()
const af = ae.State

const ag = a.a()
.Players
const ah = a.X()

ac.Add("follow", function(ai)
	if not ah.Field or not ah.Following then
		const aj = ag:FindFirstChild(af.follow)
		const ak = if aj and aj:IsA"Player"then aj.Character else nil
		const al = if ak then ak:FindFirstChild"HumanoidRootPart"else nil
		const b = if al and al:IsA"BasePart"then ad.Find(al.Position) else nil

if b and b ~= ah.Field and not af.follow_fields_bl[b] then
			ah.Field = b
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
end a.b5=function()local ab=a.cache.b5 if not ab then ab={c=aa()}a.cache.b5=ab end return ab.c end end do local function aa()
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
end a.b6=function()local ab=a.cache.b6 if not ab then ab={c=aa()}a.cache.b6=ab end return ab.c end end do local function aa()a.b()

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
const b = a.d()
.IsMobReady
const c = a.b6()

const d= {
	["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
	["Coconut Field"] = { "Spider Field" },
}

const function e(f)	return ak[f] == true
		and (f ~= "Stump Field" or not b"StumpSnail")
		and (f ~= "Coconut Field" or not b"CoconutCrab")
		and (f ~= "Mountain Top Field" or not al.Mondo)
end

const function f(g)
if g then
		for h, i in g do
			if e(i) then
				return i
			end
		end
	end

return nil
end

const function g(h)
local i
local j

if h == "Blue" then
		i, j = af.quest_best_blue_field, aj.ListBlue()
	elseif h == "Red" then
		i, j = af.quest_best_red_field, aj.ListRed()
	elseif h == "White" then
		i, j = af.quest_best_white_field, aj.ListWhite()
	else
		return nil
	end

if not ak[i] then
		i = j[#j]
	end

if not i then
		return nil
	end

return if e(i) then i else f(d[i])
end

const function h(i)
const j = i.Field
	if j then
		return if e(j) then j else nil
	end

const k = i.Color
	if not k then
		return nil
	end

return if i.Type == "Petals" then f(c[k]) else g(k)
end

const function i(j)
if j.Type == "Duped" then
		return "duped tokens"
	elseif j.Type == "Goo" then
		return "goo"
	end

const k = if j.Type == "Petals" then "petals" else "pollen"
	return if j.Color then `{string.lower(j.Color)} {k}` else k
end

ac.Add("quests", function(j)
	ag.Refresh()
	table.clear(ai)

for k, l in ah.List do
		const m = h(l)
		if not m then
			continue
		end

if m ~= ad.FieldName then
			aj.Set(m, true, true)
		end

if l.Type == "Duped" then
			ai.DupedTokens = true
		elseif l.Type == "Petals" then
			ai.Petals = true
			ai.Blooms = af.quest_near_blooms or nil
		elseif l.Type == "Goo" and af.quest_goo_method == "Gumdrops" then
			j.Gumdrops = true
			ac.EnabledTasks.materials = true
		end

ah.Current = l
		const n = ad.Console
n.Status(true, `Auto Quest: Collecting {i(l)} in {m} ({l.Title})`)
		return "farm"
	end

ah.Current = nil
	return true
end)

const j = a.J()
ae.OnChange("quest_ants", j)
j()

const k = a.M()
ae.OnChange("quest_near_blooms", k)
k()

const function l()
	ag.Reset()
	ac.Cancel("quests", af.quest_enabled, ad.Task1, "Cancelled", true)
end

for m, n in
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
	ae.OnChange(n, l)
end

l()
return nil
end a.b7=function()local ab=a.cache.b7 if not ab then ab={c=aa()}a.cache.b7=ab end return ab.c end end do local function aa()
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
end a.b8=function()local ab=a.cache.b8 if not ab then ab={c=aa()}a.cache.b8=ab end return ab.c end end do local function aa()a.b()
local _=a.h()
.State

const ad = a.f()
const ae = ad.Context

const af = a.d()
const ag = a.bq()
const ah = a.bL().Move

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

const function ak(al, b)
if aj then
		if os.clock() < aj then
			return true
		end

aj = nil
	end

const c = ai[al]
	local d

if not c then
		return true
	end

const e = af.Cache()
	const f = string.find(al, "Mask") ~= nil
	const g = if f then e.Accessories else e.Collectors

for h, i in g do
		if i == al then
			d = true
			break
		end
	end

if not d then
		return true
	end

if not b then
		const h = ad.Console
h.Status(nil, "Equiping", al)
	end

for h = 1, 4 do
		if ah(ai[al], al) then
			task.wait(0.25)
			break
		end

if ae.Cancelled or ae.Cancelled2 then
			return false
		end

if h == 4 then
			aj = os.clock() + 60
			return true
		end
	end

const h= {
		Type = al,
		Category = if f then "Accessory" else "Collector",
	}

if af.Event.ItemPackageEvent("Equip", h) then
		task.wait(0.25)
		return true
	else
		const i = ad.Console
i.Error("Failed to equip", al)

aj = os.clock() + 60
		return true
	end
end

return {
	Equip = ak,

}
end a.b9=function()local ab=a.cache.b9 if not ab then ab={c=aa()}a.cache.b9=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.h().State

const ae = a.d()
const af = ae.Cache

const ag = a.bq()
const ah = a.ar()
.Run
const ai = a.i()
.Find
const aj = a.b9().Equip
const ak = a.bL().Move

const al = a.f()
const b = al.Context

const c = a.a()
const d = c.WaitWhile
const e = c.RunService
const f = c.LocalPlayer

local g const function h()	const i = f.CoreStats.Pollen.Value
	const j = f.CoreStats.Capacity.Value
	const k = i / j * 100

if ad.convert_wait then
		const l = math.min(ad.convert_honey_at, 95)

if not g and k >= l then
			g = os.clock()
		elseif k < l then
			g = nil
		end
	end

return k
end

const function i()
	al.Humanoid.Health = 0
	f.CharacterAdded:Wait()
	task.wait(1)
end

const function j(k)
const l = f.SpawnPos.Value.Position
	const m = al.Root

const n = workspace:GetServerTimeNow()
	const o = k.Whirligig

if (not o or n - o > 180) and (l - m.Position).Magnitude > 9 then
		ae.Event.PlayerActivesCommand{
			Name = "Whirligig",
		}

const function p()
			if b.Cancelled or b.Cancelled2 then
				return false
			end

const q = l.X - m.Position.X
			const r = l.Z - m.Position.Z
			const s = q * q + r * r
			return s >= 81
		end

if not d(p, 4) or b.Cancelled or b.Cancelled2 then
			return false
		end
	end

return true
end

const function k()
if not ad.convert_balloon_bag then
		return false
	elseif not ad.convert_balloon_bloat then
		return true
	end

const l = ae.GetBuffTile"Bubble Bloat"
const m = if l then l.Obj:FindFirstChild"BG"else nil
	const n = if m then m:FindFirstChild"Bar"else nil
	return n ~= nil and n:IsA"Frame"and n.Size.Y.Scale > 0.8
end

const function l(
	m,
	n,
	o,
	p,
	q
)
const r = al.FieldName
	if not r or ae.GetBuffInfo"Festive Blessing"then
		return false
	end

const s = m.Eggs

const t = ad.convert_snowflake
		and o >= ad.convert_snowflake_at
		and (s.Snowflake or 0) > 0
		and (not n.Snowflake or p - n.Snowflake> 3)
		and not ae.GetBuffInfo"Cool Breeze"

const u = ad.convert_coconut_stand
		and ad.convert_coconut_use
		and o >= ad.convert_coconut_use_at
		and (s.Coconut or 0) > 0
		and (not n.Coconut or p - n.Coconut> 10)

if not (t or u) or ai(q.Position) ~= r then
		return false
	end

if t then
		ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
n.Snowflake= p
		return true
	end

if u then
		ae.Event.PlayerActivesCommand{ Name = "Coconut" }
n.Coconut= p
		return true
	end

return false
end

const function m(n, o, p)
if
		n
		and ad.convert_honey_mask
		and not o:FindFirstChild"Honey Mask"
and not aj"Honey Mask"
then
		return "restart"
	end

if ad.convert_reset then
		i()
	elseif n and ad.convert_instant and ad.convert_allowed_instants.Whirligig then
		j(p or af().PlayerActiveTimes)
	end

return "balloon"
end

const function n(o, p)
if b.Cancelled or b.Cancelled2 then
		return nil
	end

const q = h()
	const r = if o then af() else nil
	const s = if r then r.PlayerActiveTimes else nil
	const t = workspace:GetServerTimeNow()

if s then
		const u = s["Micro-Converter"]
		const v = s.Coconut

if u and t - u < 5 or v and t - v < 10 then
			return nil
		end
	end

const u = al.Character
	const v = al.Root

if r and s and l(r, s, q, t, v) then
		return nil
	end

if
		o
		and (
			ad.pop_star and (ae.GetBuffInfo"Pop Star Aura"or ae.GetBuffInfo"Tidal Surge")
			or ad.scorching and ae.GetBuffInfo"Scorching Star Aura"
or ad.gummy_star and ae.GetBuffInfo"Gummy Star Aura"
or ae.GetBuffInfo"Festive Blessing"
)
	then
		return nil
	end

if p and q > 0 then
		return "honey"
	end

const w = if ad.convert_balloon then af().HiveBalloon else nil

if p and w and k() then
		return "balloon"
	end

if w then
		const x = ae.GetBuffInfo"Balloon Blessing"
if not x or 3600 - (t - x) <= ad.convert_balloon_at * 60 then
			return m(o, u, s)
		end
	end

if ad.convert_wait and (not g or os.clock() - g < ad.convert_wait_time) then
		return nil
	end

if
		(w or ad.convert_honey)
		and q >= ad.convert_honey_at
		and (
			not ad.convert_field
			or g == 0
			or al.FieldName and ai(v.Position) == al.FieldName
			or (v.Position - ag.MasterRoomShop).Magnitude < 20
		)
	then
		if w and k() then
			return m(o, u, s)
		end

if ad.convert_honey and not ae.GetBuffInfo"Festive Blessing"then
			if ad.convert_reset then
				i()
			end

return "honey"
		end
	end

return nil
end

local o

ac.Add("convert", function(p, q)
	if not o then
		o = f.Honeycomb.Value
	end

if not o or (not q and not ad.convert_honey and not ad.convert_balloon) then
		return true
	end

const r = o.Phase
	const s = o.Platform.Value
	const t = n(true, r.Value ~= "Idle")

if not t and not q then
		return true
	elseif t == "restart" then
		return false
	end

const u = al.Console
u.Status(true, "Converting", if q then "honey for rbc" else t)

while n(nil, true) and e.Heartbeat:Wait() do
		if not ak(f.SpawnPos.Value.Position, "Hive") then
			return false
		end

if ad.convert_balloon and ad.convert_enzymes and af().HiveBalloon then
			ah(p, { Skip = true, Enzymes = true })
		end

if ad.convert_cool_breeze and not ae.GetBuffInfo"Cool Breeze"then
			const v = af()
			const w = v.PlayerActiveTimes
			const x = workspace:GetServerTimeNow()

if (v.Eggs.Snowflake or 0) > 0 and (not w.Snowflake or x - w.Snowflake> 3) then
				ae.Event.PlayerActivesCommand{ Name = "Snowflake" }
w.Snowflake= x
			end
		end

if s and r.Value == "Idle" then
			ae.Button("Hives", nil, f, s)

d(function()
				return r.Value == "Idle"
			end, 2)

if r.Value == "Idle" then
				u.Error"Failed to press convert button"
end
		end

if ad.convert_festive_gift then

end

d(function()
			return not b.Cancelled
		end, 1)
	end

d(function()
		return not b.Cancelled
	end, 5)

return not b.Cancelled
end, true, { "ComboField", "IgnoreField", "IgnoreConvert" })

ac.EnabledTasks.convert = true
return nil
end a.ca=function()local ab=a.cache.ca if not ab then ab={c=aa()}a.cache.ca=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.b9().Equip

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
end a.cb=function()local ab=a.cache.cb if not ab then ab={c=aa()}a.cache.cb=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.bL()
const ae = a.bK().Pathfind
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
end a.cc=function()local ab=a.cache.cc if not ab then ab={c=aa()}a.cache.cc=ab end return ab.c end end do local function aa()a.b()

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
end a.cd=function()local ab=a.cache.cd if not ab then ab={c=aa()}a.cache.cd=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items

const af = a.ar()
.Run
const ag = a.cd()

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

const b = ag(ai)
	b[ah] = 40

ai.Range = nil
	return true
end, true, { "IgnoreField" })
return nil
end a.ce=function()local ab=a.cache.ce if not ab then ab={c=aa()}a.cache.ce=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()
const ad = a.h().State
const ae = a.v().Items
const af = a.a()
.LocalPlayer

const ag = a.ar()
.Run
const ah = a.cd()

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
		const al = ak:FindFirstChild"Target"		const b = ak:FindFirstChild"HumanoidRootPart"

if b and b:IsA"BasePart"and al and al:IsA"ObjectValue"then
			const c = al.Value

if c and c.Name == af.Name then
				ai = b
			end
		end
	end

if not ai then
		return true
	end

local al = if ad.stingers then ad.stingers_wl["Stump Snail"] else nil
	local b = if ad.starsaw then ad.starsaw_wl["Stump Snail"] else nil

if al or b then
		ag(aj, {
			Skip = true,
			Stingers = al,
			StarSaw = b,
		})
	end

const c = ah(aj)
	c[ai] = 25

aj.Range = nil
	return true
end, true, { "IgnoreField" })
return nil
end a.cf=function()local ab=a.cache.cf if not ab then ab={c=aa()}a.cache.cf=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = a.cd()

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
end a.cg=function()local ab=a.cache.cg if not ab then ab={c=aa()}a.cache.cg=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.cd()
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
end a.ch=function()local ab=a.cache.ch if not ab then ab={c=aa()}a.cache.ch=ab end return ab.c end end do local function aa()

return nil
end a.ci=function()local ab=a.cache.ci if not ab then ab={c=aa()}a.cache.ci=ab end return ab.c end end do local function aa()a.b()

return function(ac, ad, ae)
const af, ag, ah = ad.X, ad.Y, ad.Z
	const ai = ae.X - af
	const aj = ae.Y - ag
	const ak = ae.Z - ah

const al = ai * ai + aj * aj + ak * ak

for b, c in ac do
		const d = if typeof(b) == "Vector3" then b else b.Position
		const e = c * c

const f, g, h = d.X - af, d.Y - ag, d.Z - ah

const i, j, k = f - ai, g - aj, h - ak
		if i * i + j * j + k * k < e then return true end

const l = f * f + g * g + h * h
		if l <= e then continue end

const m = f * ai + g * aj + h * ak

if m > 0 and m < al then
			const n = m / al

const o = f - ai * n
			const p = g - aj * n
			const q = h - ak * n

if o * o + p * p + q * q < e then
				return true
			end
		end
	end

return false
end
end a.cj=function()local ab=a.cache.cj if not ab then ab={c=aa()}a.cache.cj=ab end return ab.c end end do local function aa()a.b()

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

const b = os.clock()
	local c = 0

while true do
		if ae.Cancelled or ae.Cancelled2 or not af[ag] then
			return false
		end

const d = aj.Position
		const e = ag.X - d.X
		const f = ag.Z - d.Z
		const g = e * e + f * f

if g < ah then
			break
		end

ak:Move(Vector3.new(e, 0, f).Unit, false)
		const h = ad.PreRender:Wait()

const i = aj.Position
		const j = i - al

if os.clock() - b > 0.2 and j:Dot(j) < 0.01 then
			c += h
			if c > 0.1 then
				return true
			end
		else
			al = i
			c = 0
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
end a.ck=function()local ab=a.cache.ck if not ab then ab={c=aa()}a.cache.ck=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items.ComboCoconut

const af = a.F()
const ag = a.cj()

const ah = a.d()
.GetBuffInfo
const ai = a.ck()

ab.Add("combo", function(aj, ak)
	if not next(ae) then
		ab.EnabledTasks.combo = nil
		return true
	end

const al = ac.FieldName
	if not al then return false end

if ad.combo_amount < 100 then
		const b, c = ah"Coconut Combo"
		if b and c and workspace:GetServerTimeNow() - b < 10 and c >= ad.combo_amount then
			return true
		end
	end

const b = ac.Humanoid.WalkSpeed
	const c = ac.Root.Position

const d = os.clock()
	local e

for f, g in ae do
		if af(f, g, ae, f) ~= al then
			continue
		end

if ak then
			const h = f.X - c.X
			const i = f.Z - c.Z
			const j = h * h + i * i

const k = math.sqrt(j) / b
			const l = d + k

if g.End - l > 1 then
				continue
			end
		end

if aj.Avoid and ag(aj.Avoid, c, f) then
			continue
		end

e = f
		break
	end

if not e then
		return true
	end

return ai(aj, ae, e, 64, ak)
end, true, { "Loot", "NoWait" })
return nil
end a.cl=function()local ab=a.cache.cl if not ab then ab={c=aa()}a.cache.cl=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()
const ad = a.h().State
const ae = a.X()

const af = a.D()
const ag = a.bL().FarmParticle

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
	const b = ac.FieldName
	const c = ac.FieldPosition

if not b or not c then
		return true
	end

if ac.SprinklersField == b or ae.Field ~= b and ad.follow_sprinkler_only then
		return true
	end

const d = aj().EquippedSprinkler
	local e

if al.OneSprinkler and al.Origin then
		e = { al.Origin }
	elseif d == "The Supreme Saturator" or d == "Basic Sprinkler" then
		e = { c }
	else

const f = if d then ak[d] else nil
		if not f then return true end

e = {}
		for g, h in f do
			e[g] = c + h
		end
	end

const f = #e
	for g, h in e do
		if al.Cancelled or al.Cancelled2 or not ag(h, 4) then
			return false
		end

task.wait(0.1)
		if g > 1 then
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

if g < f then
			task.wait(0.8)
		end
	end

ac.SprinklersField = b
	return true
end, true, { "ComboField", "Loot", "IgnoreSprinklers" })
return nil
end a.cm=function()local ab=a.cache.cm if not ab then ab={c=aa()}a.cache.cm=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.ar()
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
end a.cn=function()local ab=a.cache.cn if not ab then ab={c=aa()}a.cache.cn=ab end return ab.c end end do local function aa()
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
end a.co=function()local ab=a.cache.co if not ab then ab={c=aa()}a.cache.co=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = ad.Flame

const af = a.F()
const ag = a.co()
const ah = a.cj()

const ai = a.h().State
const aj = a.d()
.GetBuffInfo
const ak = a.bL().FarmParticle

const al = 15
const b = al * al

ab.Add("xflame", function(c)
	const d = ac.FieldName
	const e = ac.FieldPosition
	const f = ac.FieldSize

if not d or not e or not f then
		return false
	end
local g, h =aj"Scorching Star Aura"
if not h or ai.scorching_score ~= 0 and h > ai.scorching_score then
		return true
	end

const i, j = aj"Precision"
const k = i and ai.precise and j == 10 and workspace:GetServerTimeNow() - i > 40

if k then

if ab.EnabledTasks.precise then
			const l = ad.Precise
			const m = ad.PreciseCollected

if not next(l) then
				ab.EnabledTasks.preciseavoid = nil
				ab.EnabledTasks.precisemaintain = nil
				ab.EnabledTasks.precise = nil
			else
				const n = ac.Humanoid.WalkSpeed
				const o = ac.Root.Position

local p
				local q, r

for s, t in l do
					if t.Touched or t.Field ~= d or m[s] then
						continue
					end

const u = t.Position
					const v = u.X - o.X
					const w = u.Z - o.Z
					const x = v * v + w * w

if t.End - os.clock() - 0.5 < math.sqrt(x) / n then
						continue
					end

if r and x >= r or c.Avoid and ah(c.Avoid, o, u) then
						continue
					end

p = s
					q = u
					r = x
				end

if q then
					ak(q, 6, l, p, nil, true)
					return false
				end
			end
		end

const l = ad.Field[d]
		if not l then
			return false
		end

const m = l.BuffToken
		const n = ac.Root.Position

local o
		local p, q

for r, s in m do
			const t = s.Pos
			if s.Name ~= "Precision" or not c.IgnoreHeight and math.abs(t.Y - n.Y) > 6 then
				continue
			end

const u = t.X - n.X
			const v = t.Z - n.Z
			const w = u * u + v * v

if q and w >= q or c.Avoid and ah(c.Avoid, n, t) then
				continue
			end

o = r
			p = t
			q = w
		end

if p and not ak(p, 4, m, o, true) then
			return true
		end
	end

const l = {}

for m, n in ae do

if af(m, n, ae, m) ~= d
			or not ag(m, c.Origin, c.Range)
		then
			continue
		end

l[m] = true
	end

const m = ac.Root.Position
	const n = m.Y

const o = f.X * 0.5
	const p = f.Z * 0.5

local q = 0
	local r, s

for t = e.X - o, e.X + o, 3 do
		for u = e.Z - p, e.Z + p, 3 do
			local v = 0
			local w = 0

for x in l do
				const y = x.X - t
				const z = x.Z - u
				const A = y * y + z * z

if A <= b then
					v += 1
					w += A
				end
			end

if
				(v > q or s and v == q and v > 0 and w < s)
				and not (c.Avoid and ah(c.Avoid, m, Vector3.new(t, n, u)))
			then
				s = w
				q = v
				r = Vector3.new(t, 0, u)
			end
		end
	end

return if r then ak(r, 5) else true
end, true, { "Loot" })
return nil
end a.cp=function()local ab=a.cache.cp if not ab then ab={c=aa()}a.cache.cp=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = ad.Precise

const af = a.h().State
const ag = a.cj()

const ah = a.bL().FarmParticle
const ai = a.d()
.GetBuffInfo
const aj = a.a()
.WaitWhile

ab.Add("xflamelineup", function(ak)
	const al = ac.FieldName
	const b = ac.FieldPosition

if not al or not b then
		return false
	end

const c = ad.XFlame
	const d = ad.Scorching

if
		not c or c < 18
		or not ai"Scorching Star Aura"and (not d or d < af.xflame_tokens)
	then
		return true
	end

const e = if c >= 22 then 30 else 40
	ak.Range = e

ak.Origin = b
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

const f = ac.Humanoid.WalkSpeed
	const g = ac.Root.Position

local h
	local i, j

for k, l in ae do
		if l.Field ~= al then
			continue
		end

const m = l.Position
		const n = m.X - b.X
		const o = m.Z - b.Z
		const p = n * n + o * o

const q = Vector3.new(m.X - g.X, 0, m.Z - g.Z).Magnitude

if l.End - os.clock() - 0.5 < q / f then
			continue
		end

if
			j and p >= j
			or p > e * e
			or ak.Avoid and ag(ak.Avoid, g, m)
		then
			continue
		end

h = k
		i = m
		j = p
	end

if not i or not ah(i, 6, ae, h, nil, true) then
		return true
	end

aj(function()
		return not ak.Cancelled and not ak.Cancelled2 and h ~= nil and ae[h] ~= nil
	end, 4)

return true
end, true, { "Avoid", "Loot", "Range", "Origin" })
return nil
end a.cq=function()local ab=a.cache.cq if not ab then ab={c=aa()}a.cache.cq=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.d()
.GetBuffInfo

const af = a.v().Items
const ag = af.PreciseCollected
const ah = af.PreciseGroup
const ai = af.Precise

const aj = a.co()
const ak = a.cj()

const al = a.a()
const b = al.LocalPlayer.CoreStats
const c = b.Capacity
const d = b.Pollen

ab.Add("preciseavoid", function(e)
	if not next(ai) then
		ab.EnabledTasks.preciseavoid = nil
		ab.EnabledTasks.precisemaintain = nil
		ab.EnabledTasks.precise = nil
		return false
	end

const f = ac.FieldName
	if not f then return false end

const g = ad.convert_precise_stand
		and d.Value / c.Value * 100 >= ad.convert_precise_stand_at

if not ad.precise and not g then
		return true
	end

const h, i = ae"Precision"

local j = if ad.scorching then ae"Scorching Star Aura"else nil

if j then
		local k = 0
		for l in af.PreciseMark do
			k += 1
		end

if k < 3 then
			j = false
		end
	end

const k = h
		and not j
		and ad.precise_mark
		and i == 10
		and workspace:GetServerTimeNow() - h < 30

const l = ac.Humanoid.WalkSpeed
	const m = ac.Root.Position

local n, o
	local p, q

for r, s in ai do
		if s.Touched or s.Field ~= f or ag[r] then
			continue
		end

local t = "Collect"
		if k then
			t = nil
			local u = 0
			const v = ah[r]

for w, x in ah do
				if v == x then
					u += 1
					const y = ai[w]

if y and not y.Mark and y.Touched then
						t = "Collect"
					end
				end
			end

if not t then
				if u == 3 and s.Mark then
					t = "Purple"
				else
					const w = e.Avoid or {}
					e.Avoid = w

w[s.Position] = 8
				end
			end
		end

if t then
			const u = s.Position
			const v = u.X - m.X
			const w = u.Z - m.Z
			const x = v * v + w * w

if s.End - os.clock() - 0.5 < math.sqrt(x) / l then
				continue
			end

if
				q and x >= q
				or e.XFlame and not aj(u, e.Origin, e.Range)
				or e.Avoid and ak(e.Avoid, m, u)
			then
				continue
			end

n = r
			p = u
			q = x
			o = t
		end
	end

if n and o and p then
		e.Precise = {
			ID = n,
			Action = o,
			Pos = p,
		}
	end

return true
end, true, { "Loot" })
return nil
end a.cr=function()local ab=a.cache.cr if not ab then ab={c=aa()}a.cache.cr=ab end return ab.c end end do local function aa()const ab = a.g()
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
end a.cs=function()local ab=a.cache.cs if not ab then ab={c=aa()}a.cache.cs=ab end return ab.c end end do local function aa()a.b()

const ac = a.f()
const ad = a.ck()
const ae = a.F()
const af = a.co()
const ag = a.cj()

const function ah(ai, aj)
const ak, al = aj.X - ai.X, aj.Z - ai.Z
	return math.sqrt(ak * ak + al * al)
end

const function ai(aj, ak, al)
return ak < aj.ArriveTime and (not al or aj.EndTime - ak <= 1)
end

const function aj(ak, al, b, c)
return ak > b or (ak == b and al < c)
end

return function(
	ak,
	al,
	b,
	c,
	d,
	e,
	f,
	g
)
const h = math.sqrt(d)

while not ak.Cancelled and not ak.Cancelled2 do
		const i = ac.Root.Position
		const j = ac.Humanoid.WalkSpeed

const k = os.clock()
		const l = ak.Avoid
		const m= {}

for n, o in al do
			const p = math.min(o.Start + c, o.End)
			if p <= k or (e and not af(n, ak.Origin, ak.Range)) then
				continue
			end

if ae(n, o, al, n) == b then
				m[#m + 1] = { Pos = n, ArriveTime = p, EndTime = o.End }
			end
		end

table.sort(m, function(n, o)
			return n.EndTime < o.EndTime
		end)

const n = #m
		local o, p, q = 0, math.huge, math.huge

const r = table.create(n, 1)
		const s = table.create(n, 0)
		local t

for u = n, 1, -1 do
			const v = m[u]
			const w = v.Pos

local x = v.EndTime
			local y = 1

if j > 0 then
				for z = u + 1, n do
					const A = m[z]
					if A.ArriveTime <= v.EndTime then
						continue
					end

const B = 1 + r[z]
					const C = s[z]

if not aj(B, C, y, x) then
						continue
					end

const D = ah(w, A.Pos)
					const E = v.EndTime + D / j

if
						not ai(A, E, f)
						or l and ag(l, w, A.Pos)
					then
						continue
					end

y = B
					x = C
				end
			end

r[u] = y
			s[u] = x

if aj(o, p, y, x) then
				continue
			end

const z = o == y and p == x
			const A = ah(i, w)

const B = if A < h
				then k
				elseif j > 0 then k + (A - h + 0.1) / j
				else math.huge

if
				not ai(v, B, f)
				or (z and B >= q)
				or l and ag(l, i, w)
			then
				continue
			end

t = w
			o = y
			p = x
			q = B
		end

if not t then
			return true
		end

if g then
			ak.Priority = g
		end

if not ad(ak, al, t, d, f) then
			return false
		end
	end

return true
end
end a.ct=function()local ab=a.cache.ct if not ab then ab={c=aa()}a.cache.ct=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Shower
const ae = a.ct()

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
end a.cu=function()local ab=a.cache.cu if not ab then ab={c=aa()}a.cache.cu=ab end return ab.c end end do local function aa()a.b()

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
const ak, al, b = aj.X, aj.Y, aj.Z

for c, d in ai do
		const e = d.X - ak
		const f = d.Y - al
		const g = d.Z - b

if e * e + f * f + g * g < d.RadiusSquared then
			return true
		end
	end

return false
end

return function(ai, aj, ak)
	const al, b = ag(ai.X, aj.X)
	const c, d = ag(ai.Z, aj.Z)
	const e = math.floor(ai.Y - aj.Y * 0.5 + ae)

const f= {}
	const g= {}

const h= {}
	const i= {}

if ak then
		for j, k in ak do
			const l = if typeof(j) == "Vector3" then j else j.Position

table.insert(i, {
				X = l.X,
				Y = l.Y,
				Z = l.Z,
				RadiusSquared = k * k,
			})
		end
	end

const j = #i > 0
	local k = 1

for l = 1, b do
		const m = math.floor(al + ac * (l - 1))
		const n= {}

for o = 1, d do
			const p = math.floor(c + ac * (o - 1))
			const q = Vector3.new(m, e, p)

if not j or not ah(i, q) then
				const r = k
				k += 1

f[r] = q
				g[r] = {}
				n[o] = r
			end
		end

h[l] = n
	end

for l = 1, b do
		const m = h[l - 1]
		const n = h[l]
		const o = h[l + 1]

for p = 1, d do

const q = n[p]
			if not q then continue end

const r = n[p + 1]
			if r then
				af(g, q, r)
			end

if o then
				const s = o[p]
				if s then
					af(g, q, s)
				end

const t = o[p + 1]
				if t then
					af(g, q, t)
				end
			end

if m then
				const s = m[p + 1]
				if s then
					af(g, q, s)
				end
			end
		end
	end

const l= {}
	local m = 0

for n = 1, b do
		const o = h[n]
		const p = n == 1 or n == b

for q = 1, d do

const r = o[q]
			if not r then continue end

if not next(g[r]) then
				f[r] = nil
				g[r] = nil
			elseif p or q == 1 or q == d then
				m += 1
				l[m] = r
			end
		end
	end

for n = 1, m - 1 do
		const o = l[n]
		const p = g[o]
		const q = f[o]
		const r, s, t = q.X, q.Y, q.Z

for u = n + 1, m do
			const v = l[u]

if not p[v] then
				const w = f[v]
				const x = w.X - r
				const y = w.Y - s
				const z = w.Z - t

if x * x + y * y + z * z < ad then
					af(g, o, v)
				end
			end
		end
	end

return f, g
end
end a.cv=function()local ab=a.cache.cv if not ab then ab={c=aa()}a.cache.cv=ab end return ab.c end end do local function aa()a.b()

const ac = a.cv()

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

const al, b = ac(af, ag, ah)
	const c = {}

for d in al do
		table.insert(c, d)
	end

const d= {
		FieldPosition = af,
		FieldSize = ag,
		Avoid = if ah then table.clone(ah) else {},
		Positions = aj,
		AvoidCount = ak,
		Waypoints = al,
		Connections = b,
		PointIds = c,
	}

ad = d
	return d
end
end a.cw=function()local ab=a.cache.cw if not ab then ab={c=aa()}a.cache.cw=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.bL().FarmParticle
const af = a.cj()

const ag = a.v().Items
const ah = ag.Precise
const ai = ag.PreciseCollected

const aj = a.cw()
const ak = a.bK().GetPath
const al = a.d()
.GetBuffInfo

const b = a.a()
const c = b.RunService
const d = b.WaitWhile

const e = b.LocalPlayer.CoreStats
const f = e.Capacity
const g = e.Pollen

ab.Add("precise", function(h)
	const i = h.Precise
	if not i then
		return true
	end

local j = ad.convert_precise_stand
		and g.Value / f.Value * 100 >= ad.convert_precise_stand_at

local k = i.ID
	local l = i.Pos

if i.Action == "Purple" then
		const m = ac.FieldPosition
		const n = ac.FieldSize

if not m or not n then
			return true
		end

const o = aj(m, n, h.Avoid)
		const p = ak(ac.Root.Position, l, nil, nil, o.Waypoints, o.Connections)

if h.Cancelled or h.Cancelled2 then
			return false
		elseif not p then
			const q = ac.Console			q.Warn"No path to precise found"

ai[k] = true
			return false
		else
			for q, r in ipairs(p) do
				if not ae(r.Position, 4, ah, k) then
					return false
				end
			end

j = ad.convert_precise_stand
				and g.Value / f.Value * 100 >= ad.convert_precise_stand_at

ai[k] = true

if j or ad.convert_precise_stand and not al"Scorching Star Aura"then
				h.Priority = ab.Priorities.preciseavoid
				const q = os.clock() + 4

while not h.Cancelled and not h.Cancelled2 and ah[k] and os.clock() < q do
					c.Heartbeat:Wait()
				end
			end

return true
		end
	elseif j then

const m = ac.FieldName
		if not m then return false end

const n = ac.Root
		const o = ac.Humanoid.WalkSpeed
		const p = os.clock() + 4

while l and os.clock() < p and c.Heartbeat:Wait() do
			if not ae(l, 6, ah, k, nil, true) then
				return false
			end

local q, r = 0, 0
			local s, t, u

for v, w in ah do
				r += 1

if
					not w.Touched
					and w.Field == m
					and not ai[v]
					and not (h.Avoid and af(h.Avoid, n.Position, w.Position))
				then
					const x = w.Position.X - n.Position.X
					const y = w.Position.Z - n.Position.Z
					const z = x * x + y * y

if w.End - os.clock() - 0.5 < math.sqrt(z) / o then
						continue
					end

q += 1
					if not u or z < u then
						t = w.Position
						u = z
						s = v
					end
				end
			end

if r > 2 and q == 0 then
				h.Priority = ab.Priorities.preciseavoid

d(function()
					return not h.Cancelled and not h.Cancelled2 and k ~= nil and ah[k] ~= nil
				end, 4)

return true
			else
				l = t
				k = s
			end
		end
	elseif not ae(l, 6, ah, k, nil, true) then
		return true
	end

return true
end, true, { "Loot" })
return nil
end a.cx=function()local ab=a.cache.cx if not ab then ab={c=aa()}a.cache.cx=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items
const ae = ad.DupedSmiley

const af = a.h()
const ag = a.az()
const ah = a.N()

const ai = a.bL().FarmParticle
const aj = a.d()
.GetBuffInfo

const ak = a.F()
const al = a.co()
const b = a.cj()

const c = a.a()
const d = c.RunService
const e = c.WaitWhile

const f = {
	scorching = "Scorching Star Aura",
	inspire = "Inspire",
	focus = "Focus",
	red = "Red Boost",
	blue = "Blue Boost",
}

ab.Add("dupedsmiley", function(g)
	if not next(ae) then
		ab.EnabledTasks.dupedsmiley = nil
		return false
	end

const h = ac.FieldName
	if not h then return false end

local i = true
	if af.State.smiley then
		for j, k in ag do
			const l = k.value
			if not af.Values[`smiley_{l}`] then
				continue
			end

if l == "morph" then
				for m in ah do
					if aj(m) then
						i = false
						break
					end
				end

if not i then
					break
				end
			elseif l == "love" and not aj"Baby Love"then
				i = false
				break
			elseif f[l] then
				const m = af.Values[`smiley_{l}_min`]
				if type(m) ~= "number" then
					continue
				end
local n, o =aj(f[l])
				if not o or o < m then
					i = false
					break
				end
			elseif l == "duped" then
				local m = 0

for n, o in { ad.DupedBear, ad.DupedSmiley, ad.DupedTokens } do
					for p in o do
						m += 1
					end
				end

if m < af.State.smiley_duped_min then
					i = false
					break
				end
			elseif l == "marks" then
				local m = 0

for n in ad.Mark do
					m += 1
				end

if m < af.State.smiley_marks_min then
					i = false
					break
				end
			end
		end
	end

const j = ac.Root.Position

local k
	local l, m

for n, o in ae do
		if not i and o.End - os.clock() > 6 then
			continue
		end

const p = o.Position
		if ak(p, o, ae, n) ~= h then
			continue
		end

const q = p.X - j.X
		const r = p.Z - j.Z
		const s = q * q + r * r

if
			m and s >= m
			or g.XFlame and not al(p, g.Origin, g.Range)
			or g.Avoid and b(g.Avoid, j, p)
		then
			continue
		end

k = n
		l = o
		m = s
	end

if not l then
		return true
	end

if not ai(l.Position, 4, ae, k) then
		return false
	end

e(function()
		return not g.Cancelled
			and not g.Cancelled2
			and l ~= nil
			and not l.ChargeStart
			and k ~= nil
			and ae[k] ~= nil
	end, 1.5)

while
		not g.Cancelled
		and not g.Cancelled2
		and l.ChargeStart
		and os.clock() - l.ChargeStart < 1
	do
		d.Heartbeat:Wait()
	end

return not g.Cancelled and not g.Cancelled2
end, true, { "Loot" })
return nil
end a.cy=function()local ab=a.cache.cy if not ab then ab={c=aa()}a.cache.cy=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.w()
.State.Tasks

const af = a.v().Items.DupedBear
const ag = a.N()

const ah = a.bL().FarmParticle
const ai = a.d()
.GetBuffInfo

const aj = a.F()
const ak = a.co()
const al = a.cj()

const b = a.a()
const c = b.RunService
const d = b.WaitWhile

const e = {}
for f, g in ag do
	e[g] = f
end

ab.Add("dupedbear", function(f)
	if not next(af) then
		ab.EnabledTasks.dupedbear = nil
		return false
	end

if not ad.duped_tokens and not ae.DupedTokens then
		return true
	end

const g = ac.FieldName
	if not g then return false end

const h = ac.Root.Position

local i
	local j, k

for l, m in af do
		if m.End - os.clock() > 6 and ai(e[m.Icon]) then
			continue
		end

const n = m.Position
		if aj(n, m, af, l) ~= g then
			continue
		end

const o = n.X - h.X
		const p = n.Z - h.Z
		const q = o * o + p * p

if
			k and q >= k
			or f.XFlame and not ak(n, f.Origin, f.Range)
			or f.Avoid and al(f.Avoid, h, n)
		then
			continue
		end

i = l
		j = m
		k = q
	end

if not j then
		return true
	end

if not ah(j.Position, 4, af, i) then
		return false
	end

d(function()
		return not f.Cancelled
			and not f.Cancelled2
			and j ~= nil
			and not j.ChargeStart
			and i ~= nil
			and af[i] ~= nil
	end, 1.5)

while
		not f.Cancelled
		and not f.Cancelled2
		and j.ChargeStart
		and os.clock() - j.ChargeStart < 1
	do
		c.Heartbeat:Wait()
	end

return true
end, true, { "Loot" })
return nil
end a.cz=function()local ab=a.cache.cz if not ab then ab={c=aa()}a.cache.cz=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.h().Values
const ad = a.f()

const ae = a.w()
.State.Tasks
const af = a.v().Items.Field
const ag = a.bL().FarmParticle

const ah = a.co()
const ai = a.cj()

ab.Add("petals", function(aj)
	const ak = ae.Petals
	if not ac.petals and not ak then
		return true
	end

const al = ad.FieldName
	const b = if al then af[al] else nil
	const c = if b then b.Petal else nil

if not c then
		return false
	end

const d = ad.Root
	const e = d.Position

local f
	local g, h
	local i = -1
	for j, k in c do
		const l = if k.Color then string.lower(k.Color) else nil
		if l and not ak and not ac[`petals_{l}`] then
			continue
		end

const m = if l then ac[`petals_{l}_prio`] else nil
		const n = if type(m) == "number" then m else 0

const o = j.X - e.X
		const p = j.Z - e.Z
		const q = o * o + p * p

if
			n < i
			or (n == i and h and q >= h)
			or not ah(j, aj.Origin, aj.Range)
			or aj.Avoid and ai(aj.Avoid, e, j)
		then
			continue
		end

f = j
		g = j
		i = n
		h = q
	end

return if g and f then ag(g, 5, c, f, true) else true
end, true, { "Loot" })
return nil
end a.cA=function()local ab=a.cache.cA if not ab then ab={c=aa()}a.cache.cA=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.w()
.State.Tasks
const ae = a.v().Items.DupedTokens
const af = a.an()

const ag = a.bL().FarmParticle
const ah = a.h().State

const ai = a.F()
const aj = a.co()
const ak = a.cj()

const al = a.a()
const b = al.RunService
const c = al.WaitWhile

const d= {}
for e, f in af do
	d[f.Icon] = f.Name
end

ab.Add("dupedtokens", function(e)
	if not next(ae) then
		ab.EnabledTasks.dupedtokens = nil
		return true
	end

if not ah.duped_tokens and not ad.DupedTokens then
		return true
	end

const f = ac.FieldName
	if not f then return false end

const g = ac.Root.Position

local h
	local i, j

for k, l in ae do
		if not ad.DupedTokens then
			const m = if l.IconId then d[l.IconId] else nil
			if not m or not ah.duped_tokens_wl[m] then
				ae[k] = nil
				continue
			end
		end

const m = l.Position
		if ai(m, l, ae, k) ~= f then
			continue
		end

const n = m.X - g.X
		const o = m.Z - g.Z
		const p = n * n + o * o

if
			j and p >= j
			or e.XFlame and not aj(m, e.Origin, e.Range)
			or e.Avoid and ak(e.Avoid, g, m)
		then
			continue
		end

h = k
		i = l
		j = p
	end

if not i then
		return true
	end

if not ag(i.Position, 4, ae, h) then
		return false
	end

c(function()
		return not e.Cancelled
			and not e.Cancelled2
			and i ~= nil
			and not i.ChargeStart
			and h ~= nil
			and ae[h] ~= nil
	end, 1.5)

while
		not e.Cancelled
		and not e.Cancelled2
		and i.ChargeStart
		and os.clock() - i.ChargeStart < 1
	do
		b.Heartbeat:Wait()
	end

return true
end, true, { "Loot" })
return nil
end a.cB=function()local ab=a.cache.cB if not ab then ab={c=aa()}a.cache.cB=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.v().Items.Coconut

const af = a.ct()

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

const b = ad.convert_coconut_stand
		and aj.Value / ai.Value * 100 >= ad.convert_coconut_stand_at

if not b and not ad.coconuts then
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
		if b then ab.Priorities.preciseavoid else nil
	)
end, true, { "Loot", "NoWait" })
return nil
end a.cC=function()local ab=a.cache.cC if not ab then ab={c=aa()}a.cache.cC=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Lob
const ae = a.aI()

const af = a.a()
.WaitWhile
const ag = a.bL().FarmParticle
const ah = a.h().Values

const ai = a.F()
const aj = a.co()
const ak = a.cj()

const al= {}
for b, c in ae do
	al[c.Icon] = c.Name:gsub(" ", "_"):lower()
end

ab.Add("lobs", function(b)
	if not next(ad) then
		ab.EnabledTasks.lobs = nil
		return true
	end

const c = ac.FieldName
	if not c then return false end

const d = ac.Root
	const e = d.Position

local f
	local g, h
	local i = -1
	for j, k in ad do
		const l = if k.Icon then al[k.Icon] else nil
		if not l or not ah[`lobs_{l}`] then
			ad[j] = nil
			continue
		end

const m = k.Pos

if ai(m, k, ad, j) ~= c then
			print("Skipping lob:", l, k.Field, "not in field:", c)
			continue
		end

const n = ah[`lobs_{l}_prio`]
		const o = if type(n) == "number" then n else 0

const p = m.X - e.X
		const q = m.Z - e.Z
		const r = p * p + q * q

if
			o < i
			or (o == i and h and r >= h)
			or not aj(m, b.Origin, b.Range)
			or b.Avoid and ak(b.Avoid, e, m)
		then
			continue
		end

f = j
		g = m
		i = o
		h = r
	end

if g and f then
		if not ag(g, 4, ad, f) then
			return false
		end

af(function()
			return not b.Cancelled and not b.Cancelled2 and f ~= nil and ad[f] ~= nil
		end, 4)
	end

return not b.Cancelled and not b.Cancelled2
end, true, { "Loot" })
return nil
end a.cD=function()local ab=a.cache.cD if not ab then ab={c=aa()}a.cache.cD=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.bL().FarmParticle
const ae = a.co()
const af = a.cj()

const ag = a.v().Items
const ah = ag.Field
const ai = ag.TokensIdMap

ab.Add("tokenlink", function(aj)
	const ak = ac.FieldName
	const al = if ak then ah[ak] else nil
	const b = if al then al.TokenLink else nil

if not b then
		return false
	end

const c = ac.Root
	const d = c.Position

const e = ac.Humanoid.WalkSpeed
	const f = os.clock()

local g, h
	local i

for j, k in b do
		if not aj.IgnoreHeight and math.abs(k.Y - d.Y) > 6 then
			continue
		end

const l = k.X - d.X
		const m = k.Z - d.Z
		const n = l * l + m * m

if
			i and n >= i
			or aj.XFlame and not ae(k, aj.Origin, aj.Range)
			or aj.Avoid and af(aj.Avoid, d, k)
		then
			continue
		end

const o = ai[j]
		if o and o.End - f - 0.5 < math.sqrt(n) / e then
			continue
		end

g = j
		h = k
		i = n
	end

return if h and g then ad(h, 4, b, g, true) else true
end, true, { "IgnorePrio" })

ab.EnabledTasks.tokenlink = true
return nil
end a.cE=function()local ab=a.cache.cE if not ab then ab={c=aa()}a.cache.cE=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.bL().FarmParticle
const ae = a.co()
const af = a.cj()
const ag = a.d()
.GetBuffTile

const ah = a.v().Items
const ai = ah.Field
const aj = ah.TokensIdMap

ab.Add("prioritytoken", function(ak, al)
	const b = ac.FieldName
	const c = if b then ai[b] else nil

if not c then
		return false
	end

const d = ac.Root
	const e = d.Position

const f = ac.Humanoid.WalkSpeed
	const g = os.clock()

local h
	local i, j, k

const l = c.PriorityTokenLoot
	for m, n in l do
		if not ak.IgnoreHeight and math.abs(n.Y - e.Y) > 6 then
			continue
		end

const o = n.X - e.X
		const p = n.Z - e.Z
		const q = o * o + p * p

if
			k and q >= k
			or ak.XFlame and not ae(n, ak.Origin, ak.Range)
			or ak.Avoid and af(ak.Avoid, e, n)
		then
			continue
		end

const r = aj[m]
		if r and r.End - g - 0.5 < math.sqrt(q) / f then
			continue
		end

h = l
		i = m
		j = n
		k = q
	end

if not al then
		const m = c.PriorityToken
		for n, o in m do
			if not ak.IgnoreHeight and math.abs(o.Y - e.Y) > 6 then
				continue
			end

const p = o.X - e.X
			const q = o.Z - e.Z
			const r = p * p + q * q

if
				k and r >= k
				or ak.XFlame and not ae(o, ak.Origin, ak.Range)
				or ak.Avoid and af(ak.Avoid, e, o)
			then
				continue
			end

const s = aj[n]
			if s and s.End - g - 0.5 < math.sqrt(r) / f then
				continue
			end

h = m
			i = n
			j = o
			k = r
		end

const n = c.BuffToken
		local o, p

const q = workspace:GetServerTimeNow()
		const r = k

for s, t in n do
			const u = t.Pos
			if not ak.IgnoreHeight and math.abs(u.Y - e.Y) > 6 then
				continue
			end

const v = u.X - e.X
			const w = u.Z - e.Z
			const x = v * v + w * w

if r and x >= r then
				continue
			end

const y = ag(t.Name)
			const z = if y then (y.TimerDur - (q - y.TimerStart)) else 0
			const A = if y then (z / y.TimerDur) else 0

if
				z > 4
				or o and A > o
				or o and A == o and p and x >= p
				or not ae(u, ak.Origin, ak.Range)
				or ak.Avoid and af(ak.Avoid, e, u)
			then
				continue
			end

const B = aj[s]
			if B and B.End - g - 0.5 < math.sqrt(x) / f then
				continue
			end

o = A
			p = x

h = n
			i = s
			j = u
			k = x
		end
	end

return if j and i then ad(j, 4, h, i, true) else true
end, true, { "IgnorePrio" })

ab.EnabledTasks.prioritytoken = true
return nil
end a.cF=function()local ab=a.cache.cF if not ab then ab={c=aa()}a.cache.cF=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Cloud
const ae = a.F()
const af = a.co()
const ag = a.cj()

const ah = a.bL().FarmParticle
const ai = a.d()
.GetBuffInfo

const function aj()	const ak = workspace:GetServerTimeNow()
	const al = ai"Cloud Boost"

if al and ak - al < 3 then
		return true
	end

const b = ai"Cloud Boost+"
return b ~= nil and ak - b < 3
end

ab.Add("clouds", function(ak)
	if not next(ad) then
		ab.EnabledTasks.clouds = nil
		return true
	end

const al = ac.FieldName
	if not al or aj() then return true end

const b = ac.Root
	const c = b.Position

local d
	local e, f

for g, h in ad do
		const i = h.Plane.Position

if ae(i, h, ad, g) ~= al then
			continue
		end

const j = i.X - c.X
		const k = i.Z - c.Z
		const l = j * j + k * k

if
			f and l >= f
			or not af(i, ak.Origin, ak.Range)
			or ak.Avoid and ag(ak.Avoid, c, i)
		then
			continue
		end

d = g
		e = h.Plane
		f = l
	end

return if e and d then ah(e, 8, ad, d, nil, nil, true, true) else true
end, true, { "Loot" })
return nil
end a.cG=function()local ab=a.cache.cG if not ab then ab={c=aa()}a.cache.cG=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.w()
.State.Tasks
const ae = a.v().Items.Bloom
const af = a.h().Values

const ag = a.F()
const ah = a.cj()

const function ai(aj)	if not aj or #aj == 0 then
		return 0
	end

local ak
for al, b in aj do
		const c = string.lower(b)
		if not af[`blooms_{c}`] then
			continue
		end

const d = af[`blooms_{c}_prio`]
		const e = if type(d) == "number" then d else 1

if not ak or e > ak then
			ak = e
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
	const b = al.Position
	local c, d
	local e = -1

for f, g in ae do
		const h = g.Position

if ag(h, g, ae, f) ~= ak then
			continue
		end

const i = ai(g.Petals)
		if not i then
			continue
		end

const j = h.X - b.X
		const k = h.Z - b.Z
		const l = j * j + k * k

if
			i < e
			or (i == e and d and l >= d)
			or aj.Avoid and ah(aj.Avoid, b, h)
		then
			continue
		end

c = h
		e = i
		d = l
	end

if c then
		aj.Origin = c
		aj.Range = 25
	end

return true
end, true, { "Avoid", "Loot", "Range", "Origin", "Passive" })
return nil
end a.cH=function()local ab=a.cache.cH if not ab then ab={c=aa()}a.cache.cH=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.F()
const ae = a.co()
const af = a.cj()

const ag = a.v().Items.Fuzzbomb
const ah = a.bL().FarmParticle

ab.Add("fuzzbombs", function(ai)
	if not next(ag) then
		ab.EnabledTasks.fuzzbombs = nil
		return true
	end

const aj = ac.Root
	const ak = aj.Position

const al = ac.FieldName
	if not al then return false end

local b
	local c, d

for e, f in ag do
		const g = f.Plane.Position

if ad(g, f, ag, e) ~= al then
			continue
		end

const h = g.X - ak.X
		const i = g.Z - ak.Z
		const j = h * h + i * i

if
			d and j >= d
			or not ae(g, ai.Origin, ai.Range)
			or ai.Avoid and af(ai.Avoid, ak, g)
		then
			continue
		end

b = e
		c = f.Plane
		d = j
	end

return if c and b then ah(c, 2, ag, b, true, nil, true) else true
end, true, { "Loot" })
return nil
end a.cI=function()local ab=a.cache.cI if not ab then ab={c=aa()}a.cache.cI=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Bubble
const ae = a.h().State

const af = a.bL().FarmParticle
const ag = a.d()
.GetBuffInfo

const ah = a.F()
const ai = a.co()
const aj = a.cj()

const ak = 8.5

ab.Add("bubbles", function(al)
	if not next(ad) then
		ab.EnabledTasks.bubbles = nil
		return true
	end

const b = ac.FieldName
	if not b then return false end

if
		not ae.bubbles
		and not (ae.pop_star and (ag"Pop Star Aura"or ag"Tidal Surge"))
	then
		return true
	end

const c = ac.Root
	const d = c.Position

const e = ac.Humanoid.WalkSpeed
	const f = os.clock()

local g
	local h, i

for j, k in ad do
		const l = k.Position

if ah(l, k, ad, j) ~= b then
			continue
		end

const m = l.X - d.X
		const n = l.Z - d.Z
		const o = m * m + n * n

if
			i and o >= i
			or k.End - f < (math.sqrt(o) - ak) / e
			or not ai(l, al.Origin, al.Range)
			or al.Avoid and aj(al.Avoid, d, l)
		then
			continue
		end

g = j
		h = l
		i = o
	end

return if h and g then af(h, ak, ad, g, true) else true
end, true, { "Loot" })
return nil
end a.cJ=function()local ab=a.cache.cJ if not ab then ab={c=aa()}a.cache.cJ=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Flame
const ae = a.h().State

const af = a.F()
const ag = a.co()
const ah = a.cj()

const ai = a.d()
.GetBuffInfo
const aj = a.bL().FarmParticle

const ak = 15
const al = ak * ak

ab.Add("flames", function(b)
	if not next(ad) then
		ab.EnabledTasks.flames = nil
		return true
	end

const c = ac.FieldName
	const d = ac.FieldPosition
	const e = ac.FieldSize

if not c or not d or not e then
		return false
	end

const f = if ae.flames then ai"Flame Heat"else nil
	local g, h

if ae.scorching then
		g, h = ai"Scorching Star Aura"	end

if
		(not f or workspace:GetServerTimeNow() - f <= 4)
		and (not h or ae.scorching_score ~= 0 and h >= ae.scorching_score)
	then
		return true
	end

const i = {}

for j, k in ad do

if af(j, k, ad, j) ~= c
			or not ag(j, b.Origin, b.Range)
		then
			continue
		end

i[j] = true
	end

const j = ac.Root.Position
	const k = j.Y

const l = e.X * 0.5
	const m = e.Z * 0.5

local n = 0
	local o, p

for q = d.X - l, d.X + l, 3 do
		for r = d.Z - m, d.Z + m, 3 do
			local s = 0
			local t = 0

for u in i do
				const v = u.X - q
				const w = u.Z - r
				const x = v * v + w * w

if x <= al then
					s += 1
					t += x
				end
			end

if
				(s > n or p and s == n and s > 0 and t < p)
				and not (b.Avoid and ah(b.Avoid, j, Vector3.new(q, k, r)))
			then
				p = t
				n = s
				o = Vector3.new(q, 0, r)
			end
		end
	end

return if o then aj(o, 5) else true
end, true, { "Loot" })
return nil
end a.cK=function()local ab=a.cache.cK if not ab then ab={c=aa()}a.cache.cK=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.h().State
const ae = a.F()

const af = a.v().Items
const ag = af.Balloon
const ah = af.Mark

const ai = 10
const aj = 0.25

local ak
local al = 0

const function b(c, d)
local e = math.huge
	const f = c.X
	const g = c.Z

for h, i in d do
		const j = i.x - f
		const k = i.z - g
		const l = j * j + k * k

if l < e then
			e = l
		end
	end

return e
end

const function c(d, e, f)
	const g = d.count + 1
	d.count = g
	d.x[g] = e.X
	d.z[g] = e.Z
	d.r[g] = f
	d.counts[g] = 1
end

const function d(e)
const f = {
		x = {},
		z = {},
		r = {},
		counts = {},
		count = 0,
	}

if ad.balloons then
		for g, h in ag do
			const i = h.Body.Position
			if ae(i, h, ag, g) == e then
				c(f, i, ai)
			end
		end
	end

if ad.marks then
		for g, h in ah do
			const i = h.Position
			if ae(i, h, ah, g) == e then
				c(f, i, h.Radius)
			end
		end
	end

return f
end

const function e(f, g, h)
const i, j, k = f.x, f.z, f.r
	const l = i[g]
	const m = j[g]
	const n = k[g]

const o = {
		{ x = l, z = m, radius_sq = n * n },
	}

if h <= 1 then
		return o
	end

local p = 1
	for q = 1, f.count do
		if q == g then
			continue
		end

const r = l - i[q]
		const s = m - j[q]
		const t = r * r + s * s

const u = k[q]
		const v = n + u

if t < v * v then
			p += 1
			o[p] = { x = i[q], z = j[q], radius_sq = u * u }
		end
	end

return o
end

const function f(g)
const h = g.count
	if h == 0 then
		return nil
	end

const i = g.x
	const j = g.z
	const k = g.r
	const l = g.counts

if h == 1 then
		const m = k[1]
		return { { x = i[1], z = j[1], radius_sq = m * m } }
	end

local m = 0
	local n = 1
	local o = 0

for p = 1, h do
		const q = i[p]
		const r = j[p]
		const s = k[p]
		local t = l[p]

for u = p + 1, h do
			const v = q - i[u]
			const w = r - j[u]
			const x = v * v + w * w
			const y = s + k[u]

if x < y * y then
				t += 1
				l[u] += 1
			end
		end

l[p] = t

if t > m then
			m = t
			n = p
			o = 1
		elseif t == m then
			o += 1
		end
	end

if o == 1 then
		return e(g, n, m)
	end

const p = ac.Root.Position
	local q = math.huge
	local r

for s = 1, h do
		if l[s] ~= m then
			continue
		end

const t = e(g, s, m)
		const u = b(p, t)

if not r or u < q then
			q = u
			r = t
		end
	end

return r
end

const function g(h)
if not ak then
		return true
	end

const i = h.X
	const j = h.Z

for k, l in ak do
		const m = i - l.x
		const n = j - l.z

if m * m + n * n < l.radius_sq then
			return true
		end
	end

return false
end

ab.Add("overlap", function()
const h = os.clock()
	if h < al then
		return true
	end

al = h + aj
	const i = ac.FieldName

if not i then
		return false
	end

ak = f(d(i))
	return true
end, true, { "Loot" })

return g
end a.cL=function()local ab=a.cache.cL if not ab then ab={c=aa()}a.cache.cL=ab end return ab.c end end do local function aa()a.b()

const ac = a.g()
const ad = a.f()

const ae = a.h().State
const af = a.cL()
const ag = a.co()
const ah = a.bL().FarmParticle
const ai = a.cj()

const aj = a.v().Items
const ak = aj.Field
const al = aj.TokensIdMap

const function b(
	c,
	d,
	e,
	f,
	g,
	h
)
local i
local j, k

if c.Loot2 or not c.Loot and ae.honey_tokens then
		const l = d.TreatToken
		for m, n in l do
			if not c.IgnoreHeight and math.abs(n.Y - f.Y) > 6 then
				continue
			end

const o = n.X - f.X
			const p = n.Z - f.Z
			const q = o * o + p * p

if
				e and q >= e
				or not ag(n, c.Origin, c.Range)
				or c.Avoid and ai(c.Avoid, f, n)
			then
				continue
			end

if
				c.Loot
				or c.Avoid
				or not ae.balloons and not ae.marks
				or af(n)
			then
				const r = al[m]
				if r and r.End - h - 0.5 < math.sqrt(q) / g then
					continue
				end

i = l
				j = m
				k = n
				e = q
			end
		end
	end

const l = d.BuffToken
	for m, n in l do
		const o = n.Pos
		if not c.IgnoreHeight and math.abs(o.Y - f.Y) > 6 then
			continue
		end

const p = o.X - f.X
		const q = o.Z - f.Z
		const r = p * p + q * q

if
			e and r >= e
			or not ag(o, c.Origin, c.Range)
			or c.Avoid and ai(c.Avoid, f, o)
		then
			continue
		end

if c.Loot or c.Avoid or not ae.balloons and not ae.marks or af(o) then
			const s = al[m]
			if s and s.End - h - 0.5 < math.sqrt(r) / g then
				continue
			end

i = l
			j = m
			k = o
			e = r
		end
	end

const m = d.Token
	for n, o in m do
		if not c.IgnoreHeight and math.abs(o.Y - f.Y) > 6 then
			continue
		end

const p = o.X - f.X
		const q = o.Z - f.Z
		const r = p * p + q * q

if
			e and r >= e
			or not ag(o, c.Origin, c.Range)
			or c.Avoid and ai(c.Avoid, f, o)
		then
			continue
		end

if c.Loot or c.Avoid or not ae.balloons and not ae.marks or af(o) then
			const s = al[n]
			if s and s.End - h - 0.5 < math.sqrt(r) / g then
				continue
			end

i = m
			j = n
			k = o
			e = r
		end
	end

if c.IgnorePrio then
		for n, o in { d.PriorityToken, d.PriorityTokenLoot, d.TokenLink } do
			for p, q in o do
				if not c.IgnoreHeight and math.abs(q.Y - f.Y) > 6 then
					continue
				end

const r = q.X - f.X
				const s = q.Z - f.Z
				const t = r * r + s * s

if
					e and t >= e
					or not ag(q, c.Origin, c.Range)
					or c.Avoid and ai(c.Avoid, f, q)
				then
					continue
				end

const u = al[p]
				if u and u.End - h - 0.5 < math.sqrt(t) / g then
					continue
				end

i = o
				j = p
				k = q
				e = t
			end
		end
	end

return i, j, k, e
end

ac.Add("token", function(c)
	const d = ad.Root
	const e = d.Position

const f = ad.Humanoid.WalkSpeed
	const g = os.clock()

local h
	local i, j, k

if c.IgnoreField then
		for l, m in ak do
			const n, o, p, q = b(c, m, k, e, f, g)

if p then
				h, i, j, k = n, o, p, q
			end
		end
	else
		const l = ad.FieldName
		const m = if l then ak[l] else nil

if not m then
			return false
		end

h, i, j, k = b(c, m, k, e, f, g)
	end

return if j and i then ah(j, 4, h, i, true) else true
end, true)

ac.EnabledTasks.token = true
return nil
end a.cM=function()local ab=a.cache.cM if not ab then ab={c=aa()}a.cache.cM=ab end return ab.c end end do local function aa()
const ab = a.g()
const ac = a.f()

const ad = a.v().Items.Leaves
const ae = a.h().State

const af = a.bL().FarmParticle
const ag = a.a()
.RunService

const ah = a.cL()
const ai = a.co()

const aj = a.F()
const ak = a.cj()

ab.Add("leaves", function(al)
	if not next(ad) then
		ab.EnabledTasks.leaves = nil
		return true
	end

const b = ac.FieldName
	if not b then return false end

const c = ac.Root
	const d = c.Position

local e
	local f, g

for h, i in ad do
		const j = h.Position

if aj(j, i, ad, h) ~= b then
			continue
		end

const k = j.X - d.X
		const l = j.Z - d.Z
		const m = k * k + l * l

if
			g and m >= g
			or not ai(j, al.Origin, al.Range)
			or al.Avoid and ak(al.Avoid, d, j)
		then
			continue
		end

if al.Loot or al.Avoid or not ae.balloons and not ae.marks or ah(j) then
			e = h
			f = j
			g = m
		end
	end

if not f then
		return true
	end

if not af(f, 4, ad, e) then
		return false
	end

while not al.Cancelled and not al.Cancelled2 and e and ad[e] do
		ag.Heartbeat:Wait()
	end

return true
end, true, { "Loot" })
return nil
end a.cN=function()local ab=a.cache.cN if not ab then ab={c=aa()}a.cache.cN=ab end return ab.c end end do local function aa()const ab = a.g()
const ac = a.f()

const ad = a.cL()
const ae = a.co()
const af = a.a()
.WaitWhile

const ag = a.cw()
const ah = a.bK().GetPath
const ai = a.bL().FarmParticle

const aj = a.h().State
const ak = 100

ab.Add("flower", function(al)
	const b = ac.FieldName
	const c = ac.FieldPosition
	const d = ac.FieldSize

if not b or not c or not d then
		return false
	end

const e = ac.Root.Position
	const f, g = d.X, d.Z

if al.Avoid then
		const h = ag(c, d, al.Avoid)
		const i = h.PointIds
		const j = #i

if j > 0 then
			for k = 1, ak do
				const l = h.Waypoints[i[math.random(1, j)] ]
				const m = l.X - e.X
				const n = l.Z - e.Z
				const o = m * m + n * n

if o < 36 or not ae(l, al.Origin, al.Range) then
					continue
				end

const p = ah(e, l, nil, nil, h.Waypoints, h.Connections)

if al.Cancelled or al.Cancelled2 then
					return false
				end

if not p then
					continue
				end

for q, r in p do
					if not ai(r.Position, 4) then
						return false
					end
				end

return true
			end
		end
	else
		const h = if al.Origin then al.Range else nil
		const i = if h then h * h else math.huge

const j = if h then al.Origin or e else e
		const k = not al.Loot and (aj.balloons or aj.marks)
		const l, m = f / 2, g / 2

for n = 1, ak do
			const o = c.X + math.random(-l, l)
			const p = c.Z + math.random(-m, m)

const q = o - j.X
			const r = p - j.Z
			const s = q * q + r * r

if s > 36 and s < i then
				const t = Vector3.new(o, 0, p)
				if not k or ad(t) then
					return ai(t, 4)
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
end a.cO=function()local ab=a.cache.cO if not ab then ab={c=aa()}a.cache.cO=ab end return ab.c end end do local function aa()a.bW()
a.bX()
a.bY()
a.bZ()
a.y()a.b0()
a.b1()
a.b2()
a.b4()
a.b5()
a.b7()
a.b8()
a.ca()
a.cb()
a.cc()
a.ce()
a.cf()
a.cg()
a.ch()
a.ci()
a.cl()
a.cm()
a.cn()
a.cp()
a.cq()
a.cr()
a.cs()
a.cu()
a.cx()
a.cy()
a.cz()
a.cA()
a.cB()
a.cC()
a.cD()
a.cE()
a.cF()
a.cG()
a.cH()
a.cI()
a.cJ()
a.cK()
a.cL()
a.cM()
a.cN()
a.cO()

return true
end a.cP=function()local ab=a.cache.cP if not ab then ab={c=aa()}a.cache.cP=ab end return ab.c end end end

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

const ac = a.aQ()
a.i()
.Load()

const ad = a.a0()
const ae = a.h()ae.GenerateDefaults(ad)
ae.GenerateDefaults(a.aO()
.Schemas)
a.aa()
.LoadPlayerConfig(a.ab()
.LoadConfig)

const af = a.a1()
const ag = a.bp()(af)
ag:Load(ad)
ac(ag)
_G.loading = nil

const ah = a.bM()
ah()
a.bU()
a.cP()
a.b_().Start()
