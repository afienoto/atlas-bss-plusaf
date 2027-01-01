--!strict
--- How fast to walk, from 0 to 1. At a few frames a second one step goes further than the target is away, and the
--- character would jump over it again and again. `distance` is squared, `frame` is the length of the last one.
return function(distance: number, speed: number, frame: number): number
	const step = speed * frame
	return if distance < step * step then math.sqrt(distance) / step else 1
end
