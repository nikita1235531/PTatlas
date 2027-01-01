-- Keep summary views independent of the single update slot used by each config control.
const history = require("@s/library/features/history")()
const changed = Instance.new("BindableEvent")

return {
	Bind = function(owner: Instance, callback: (values: {number}, rate: string, earned: string, bag: number, elapsed: number) -> ())
		const connection = changed.Event:Connect(callback)
		owner.Destroying:Once(function() connection:Disconnect() end)
	end,
	Update = function(elapsed: number, delta: number, rate: string, earned: string, bag: number)
		const values = history.Record(elapsed, delta)
		changed:Fire(values, rate, earned, bag, elapsed, delta)
	end,
	Reset = history.Reset,
}
