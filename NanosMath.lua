--[[ Nanos Math Library --]]

NanosMath = {}

function NanosMath.Round(value, decimals)
	local decimal_shift = (10 ^ (decimals or 0))
	return (math.floor((value * decimal_shift) + 0.5) / decimal_shift)
end

function NanosMath.Clamp(value, low, high)
	return math.min(math.max(value, low), high)
end

function NanosMath.ClampAxis(angle)
	local new_angle = angle % 360

	if (new_angle < 0) then
		new_angle = new_angle + 360
	end

	return new_angle
end

function NanosMath.NormalizeAxis(angle)
	local new_angle = NanosMath.ClampAxis(angle)

	if (new_angle > 180) then
		new_angle = new_angle - 360
	end

	return new_angle
end

function NanosMath.FInterpTo(current, target, delta_time, interp_speed)
	if (interp_speed <= 0) then return target end

	local delta = target - current

	if (math.sqrt(delta) < 0.00001) then return target end

	local delta_move = delta * NanosMath.Clamp(delta_time * interp_speed, 0, 1)

	return current + delta_move
end

function NanosMath.RInterpTo(current, target, delta_time, interp_speed)
	if (interp_speed <= 0) then return target end

	local delta = (target - current):GetNormalized()

	if (delta:IsNearlyZero()) then return target end

	local delta_move = delta * NanosMath.Clamp(delta_time * interp_speed, 0, 1)

	return (current + delta_move):GetNormalized()
end

function NanosMath.VInterpTo(current, target, delta_time, interp_speed)
	if (interp_speed <= 0) then return target end

	local delta = target - current

	if (delta:IsNearlyZero()) then return target end

	local delta_move = delta * NanosMath.Clamp(delta_time * interp_speed, 0, 1)

	return current + delta_move
end

function NanosMath.VInterpConstantTo(current, target, delta_time, interp_speed)
	local delta = target - current
	local delta_m = delta:Size()
	local max_step = interp_speed * delta_time

	if (delta_m > max_step) then
		if (max_step > 0) then
			local delta_n = delta / delta_m
			return current + delta_n * max_step
		end
	else
		return current
	end

	return target
end

function NanosMath.RInterpConstantTo(current, target, delta_time, interp_speed)
	if (delta_time == 0 or current == target) then return current end
	if (interp_speed <= 0) then return target end

	local delta_interp_speed = interp_speed * delta_time
	local delta_move = (target - current):GetNormalized()

	local result = Rotator(
		NanosMath.Clamp(delta_move.Pitch, -delta_interp_speed, delta_interp_speed),
		NanosMath.Clamp(delta_move.Yaw, -delta_interp_speed, delta_interp_speed),
		NanosMath.Clamp(delta_move.Roll, -delta_interp_speed, delta_interp_speed)
	)

	result:Normalize()

	return result
end

function NanosMath.RelativeTo(location, rotation, actor)
	local actor_location = actor:GetLocation()
	local actor_quaternion = actor:GetRotation():Quaternion()
	local relative_location = actor_quaternion:UnrotateVector(location - actor_location) / actor:GetScale()

	-- Gets the Relative rotation
	local inverse = actor_quaternion:Inverse()
	local relative_rotation = (inverse * rotation:Quaternion()):Rotator()

	return relative_location, relative_rotation
end

function NanosMath.LocalToWorld(local_location, local_rotation, actor)
	local actor_location = actor:GetLocation()
	local actor_quaternion = actor:GetRotation():Quaternion()

	local world_location = actor_location + actor_quaternion:RotateVector(local_location * actor:GetScale())
	local world_rotation = (actor_quaternion * local_rotation:Quaternion()):Rotator()

	return world_location, world_rotation
end

function NanosMath.RandomFloat(min, max)
	return min + math.random() * (max - min)
end

function NanosMath.Lerp(base, target, factor)
	factor = NanosMath.Clamp(factor, 0, 1)

	local metatable = getmetatable(base)

	-- Rotators go through the shortest path
	if (metatable == Rotator) then
		return base + (target - base):GetNormalized() * factor
	end

	-- Quats too: q and -q are the same rotation, so it goes to the closest one
	if (metatable == Quat) then
		local dot = base.X * target.X + base.Y * target.Y + base.Z * target.Z + base.W * target.W
		local result = base * (1 - factor) + target * (dot < 0 and -factor or factor)
		result:Normalize()
		return result
	end

	return base * (1 - factor) + target * factor
end
