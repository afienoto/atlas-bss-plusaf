-- Chooses a token out of one or more buckets.
const Types = require("@s/types")
const State = require("@s/state")
const TokensIdMap = require("@s/listeners/state").Items.TokensIdMap
const Pick = require("@s/plus/token_core").Pick
const CheckRange = require("@s/tasks/farm/utils/check_range")
const Hit = require("@s/tasks/farm/utils/hit")

export type TokenSource = {
	read Bucket: any,
	read Value: number,
	--- Only tokens this accepts
	read Filter: ((Vector3, any, number) -> boolean)?,
}

const MAX_HEIGHT = 6
const NO_TIMER = 60

type Choice = Types.TokenOption & { Bucket: any, ID: number, Position: Vector3 }

--- Bucket, id, position and distance of the token to collect. `everywhere` ignores the range of the context.
return function(
	context: Types.Context,
	sources: { TokenSource },
	everywhere: boolean?
): (Types.TokenBucket?, number?, Vector3?, number?)
	const start = State.Root.Position
	const speed = State.Humanoid.WalkSpeed
	const now = os.clock()
	const avoid = context.Avoid
	const options: { Choice } = {}

	for _, source in sources do
		const filter = source.Filter
		for id, data in source.Bucket do
			const pos: Vector3 = if typeof(data) == "Vector3" then data else data.Pos
			if
				not context.IgnoreHeight and math.abs(pos.Y - start.Y) > MAX_HEIGHT
				or not everywhere and not CheckRange(pos, context.Origin, context.Range)
				or avoid and Hit(avoid, start, pos)
				or filter and not filter(pos, data, id)
			then
				continue
			end

			const token = TokensIdMap[id]
			table.insert(options, {
				X = pos.X,
				Z = pos.Z,
				Left = if token then token.End - now else NO_TIMER,
				Value = source.Value,
				Distance = 0,
				Bucket = source.Bucket,
				ID = id,
				Position = pos,
			})
		end
	end

	const choice = Pick(options :: any, start.X, start.Z, speed) :: Choice?
	if not choice then
		return nil, nil, nil, nil
	end
	return choice.Bucket, choice.ID, choice.Position, choice.Distance
end
