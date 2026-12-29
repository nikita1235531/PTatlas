local Recorder = require("@s/features/recorder")
local Services = require("@s/services")
local State = require("@s/state")
local Field = require("@s/movement/field")
local Text = require("@s/library/preferences").Text
local cfg = require("@s/core/config").State
local stats = require("@s/features/ai/session").Stats
local core = Services.LocalPlayer.CoreStats
local samples, last, elapsed, mode, connection = {}, nil, 0, 1, nil

local function tick()
	local active = State.Active and cfg.autofarm and State.Root and State.Humanoid.Health > 0
	local field = active and Field.Find(State.Root.Position)
	local job = State.Task1 and State.Task1.Name
	local compare = cfg.recorder_marks and cfg.ai_enabled and not cfg.compare_farms
		and job == "setfield" and field and field == State.FieldName
	local weights = {cfg.ai_mark, 0, 10}
	local weight = if compare then weights[mode] else nil
	stats.TestMarkWeight = weight
	local key = tostring(field or "-") .. " / " .. tostring(weight or "-")
	local now, pollen = os.clock(), core.Pollen.Value
	if compare and last and last.key == key then
		local dt = now - last.time
		if dt > 0 and dt <= 3 then
			local row = samples[key] or {seconds=0, pollen=0}
			row.seconds += dt
			row.pollen += math.max(0,pollen-last.pollen)
			samples[key] = row
			elapsed += dt
			if elapsed >= 60 then mode,elapsed = mode%3+1,0 end
		end
	end
	last = if compare then {key=key,time=now,pollen=pollen} else nil
	Recorder.Event("sample",{Task=job,Field=field,Pollen=pollen,Honey=core.Honey.Value,MarkWeight=weight})
end

local function toggle(on)
	if connection then connection:Disconnect() connection=nil end
	stats.TestMarkWeight = nil
	Recorder.Write()
	Recorder.Data.On = on
	if not on then return end
	Recorder.Reset()
	samples,last,elapsed,mode = {},nil,0,1
	local nextSample = 0
	connection = Services.RunService.Heartbeat:Connect(function()
		if os.clock() >= nextSample then
			nextSample = os.clock()+1
			tick()
		end
	end)
end

local function report()
	local rows = {"Universe / "..Recorder.Folder}
	local seen, got, missed = 0,0,0
	for _,count in Recorder.Data.Tokens do
		seen+=count.Seen
		got+=count.Got
		missed+=count.Missed
	end
	table.insert(rows,string.format("%s %d · %s %d · %s %d",Text("Seen"),seen,Text("Nearby pickups"),got,Text("Missed"),missed))
	if next(samples) then table.insert(rows,Text("Field / mark weight")) end
	local lines = {}
	for key,row in samples do
		table.insert(lines,string.format("%s   %.0fs   %.0f %s",key,row.seconds,row.pollen/row.seconds,Text("Pollen/s")))
	end
	table.sort(lines)
	for _,line in lines do table.insert(rows,line) end
	for name,count in Recorder.Data.Effects do table.insert(rows,name.." ×"..count) end
	return rows
end
return {Toggle=toggle,Report=report}
