--------------------------------- BODYGUARDS ---------------------------------
-- Spawns 2 bodyguards that follow you, ride with you and fight for you.
-- Disable the script to remove them. Combat settings copied from Samurai's Scripts SSV2-enhanced (core/bodyguards.lua).

local guardCount = 2 					-- How many bodyguards to spawn
local guardModel = "s_f_y_stripper_01" 	-- Ped model (SSV2 default: black ops soldier)
local guardWeapon = "WEAPON_SPECIALCARBINE_MK2" 	-- Weapon (SSV2 default: "WEAPON_TECPISTOL", Tactical SMG). e.g. "WEAPON_CARBINERIFLE", "WEAPON_SPECIALCARBINE"
local guardSuppressor = true 			-- Fit a suppressor? (picks whichever suppressor fits the weapon)
local guardInvincible = false 			-- Make them unkillable?
local guardNoRagdoll = false 			-- Stop them from being knocked over?

--------------------------------- BODYGUARDS ---------------------------------

natives.load_natives()

local guards = {} -- { ped = Ped object, handle = integer, died_at = nil or ms }

-- Remove every bodyguard when the script is disabled or reloaded (same as SSV2 does on unload)
event.register_handler(menu_event.Unload, function()
	for _, g in ipairs(guards) do
		pcall(function() if g.ped:is_valid() then g.ped:delete() end end)
	end
	guards = {}
end)

-- SSV2's ped config flags and combat attributes for bodyguards
local config_flags = { 113, 118, 141, 179, 188, 193, 208, 251, 255, 261, 268, 286, 294, 301, 364, 398, 401, 443 }
local combat_attributes = { 1, 2, 3, 4, 5, 13, 20, 21, 22, 27, 28, 31, 34, 38, 41, 42, 46, 50, 54, 55, 58, 61, 68, 71 }

local function IsGuard(handle)
	for _, g in ipairs(guards) do if g.handle == handle then return true end end
	return false
end

local function Spawn(index, group, relgroup)
	local player = PLAYER.PLAYER_PED_ID()
	local side = (index % 2 == 0) and 1.5 or -1.5
	local pos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(player, side, 2.0, 0.1)
	local model = util.joaat(guardModel)

	STREAMING.REQUEST_MODEL(model)
	local deadline = MISC.GET_GAME_TIMER() + 5000
	while not STREAMING.HAS_MODEL_LOADED(model) and MISC.GET_GAME_TIMER() < deadline do
		script.yield(0); STREAMING.REQUEST_MODEL(model)
	end

	local ped = Ped.create(model, pos, ENTITY.GET_ENTITY_HEADING(player) - 180)
	if not ped or not ped:is_valid() then return nil end
	local h = ped:get_handle()

	-- Strength (same values as SSV2)
	ENTITY.SET_ENTITY_MAX_HEALTH(h, 1000); ENTITY.SET_ENTITY_HEALTH(h, 1000, 0, 0)
	ENTITY.SET_ENTITY_INVINCIBLE(h, guardInvincible, false)
	PED.SET_PED_RANDOM_COMPONENT_VARIATION(h, 0)
	PED.SET_PED_KEEP_TASK(h, true); PED.SET_PED_FIRING_PATTERN(h, 0xC6EE6B4C) -- full auto
	PED.SET_PED_SUFFERS_CRITICAL_HITS(h, false); PED.SET_PED_ARMOUR(h, 100)
	PED.SET_PED_CAN_EVASIVE_DIVE(h, true); PED.SET_PED_CAN_BE_DRAGGED_OUT(h, false)
	PED.SET_PED_CAN_BE_KNOCKED_OFF_VEHICLE(h, 1); PED.SET_CAN_ATTACK_FRIENDLY(h, false, false)
	if guardNoRagdoll then for i = 0, 17 do PED.SET_RAGDOLL_BLOCKING_FLAGS(h, i) end end
	PED.SET_PED_ACCURACY(h, 100); PED.SET_PED_HIGHLY_PERCEPTIVE(h, true)
	PED.SET_PED_SEEING_RANGE(h, 200); PED.SET_PED_HEARING_RANGE(h, 200); PED.SET_PED_ID_RANGE(h, 200)
	PED.SET_PED_SHOOT_RATE(h, 1000); PED.SET_PED_COMBAT_ABILITY(h, 2); PED.SET_DRIVER_AGGRESSIVENESS(h, 1)
	PED.SET_PED_CONFIG_FLAG(h, 360, false); PED.SET_PED_CONFIG_FLAG(h, 431, false)
	for _, flag in ipairs(config_flags) do PED.SET_PED_CONFIG_FLAG(h, flag, true) end
	for _, attr in ipairs(combat_attributes) do PED.SET_PED_COMBAT_ATTRIBUTES(h, attr, true) end

	-- Weapon with infinite ammo
	local weapon = util.joaat(guardWeapon)
	WEAPON.GIVE_WEAPON_TO_PED(h, weapon, 9999, false, true)
	WEAPON.SET_PED_INFINITE_AMMO(h, true, weapon)
	if guardSuppressor then
		-- Rifle suppressor first (Special Carbine Mk II uses COMPONENT_AT_AR_SUPP_02); the game says which one fits
		for _, comp in ipairs({ "COMPONENT_AT_AR_SUPP_02", "COMPONENT_AT_AR_SUPP", "COMPONENT_AT_PI_SUPP", "COMPONENT_AT_PI_SUPP_02",
			"COMPONENT_AT_SR_SUPP", "COMPONENT_AT_SR_SUPP_03" }) do
			local c = util.joaat(comp)
			if WEAPON.DOES_WEAPON_TAKE_WEAPON_COMPONENT(weapon, c) then
				WEAPON.GIVE_WEAPON_COMPONENT_TO_PED(h, weapon, c)
				if not WEAPON.HAS_PED_GOT_WEAPON_COMPONENT(h, weapon, c) then
					log.warn("Bodyguards: suppressor "..comp.." didn't attach")
				end
				break
			end
		end
	end
	WEAPON.SET_CURRENT_PED_WEAPON(h, weapon, true)

	-- Join your group: they follow you, get in your vehicle, and are friendly to you
	PED.SET_PED_RELATIONSHIP_GROUP_HASH(h, relgroup)
	PED.SET_PED_AS_GROUP_MEMBER(h, group)
	PED.SET_PED_NEVER_LEAVES_GROUP(h, true)

	-- Blue friendly blip
	local blip = HUD.ADD_BLIP_FOR_ENTITY(h)
	HUD.SET_BLIP_AS_FRIENDLY(blip, true); HUD.SET_BLIP_COLOUR(blip, 3)
	HUD.BEGIN_TEXT_COMMAND_SET_BLIP_NAME("STRING")
	HUD.ADD_TEXT_COMPONENT_SUBSTRING_PLAYER_NAME("Bodyguard")
	HUD.END_TEXT_COMMAND_SET_BLIP_NAME(blip)

	STREAMING.SET_MODEL_AS_NO_LONGER_NEEDED(model)
	return { ped = ped, handle = h }
end

script.run_in_callback(function()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Bodyguards", "Please join any freemode session and reload the script.")
		return
	end

	local player = PLAYER.PLAYER_PED_ID()
	local group = PLAYER.GET_PLAYER_GROUP(PLAYER.PLAYER_ID())
	local relgroup = PED.GET_PED_RELATIONSHIP_GROUP_HASH(player)
	PED.SET_GROUP_SEPARATION_RANGE(group, 300.0)

	for i = 1, guardCount do
		local g = Spawn(i, group, relgroup)
		if g then guards[#guards + 1] = g end
		script.yield(250)
	end
	if #guards == 0 then
		notify.error("Bodyguards", "Couldn't spawn any bodyguards.")
		return
	end
	notify.success("Bodyguards", #guards.." bodyguard(s) spawned. Disable the script to remove them.")

	-- Every second: clean up dead guards, help them fight your target, and bring them back if they fall far behind
	while true do
		script.yield(1000)
		player = PLAYER.PLAYER_PED_ID()
		local now = MISC.GET_GAME_TIMER()
		local ppos = ENTITY.GET_ENTITY_COORDS(player, false)
		local pveh = PED.GET_VEHICLE_PED_IS_IN(player, false)
		local outside = INTERIOR.GET_INTERIOR_FROM_ENTITY(player) == 0
		local fading = CAMERA.IS_SCREEN_FADED_OUT() or CAMERA.IS_SCREEN_FADING_OUT()

		-- Who you're fighting (same check as SSV2)
		local target = 0
		if PED.IS_PED_IN_COMBAT(player, 0) then
			target = PED.GET_MELEE_TARGET_FOR_PED(player)
			if target == 0 then target = PED.GET_PED_TARGET_FROM_COMBAT_PED(player, 0) end
			if target ~= 0 and (target == player or IsGuard(target) or not ENTITY.DOES_ENTITY_EXIST(target) or ENTITY.IS_ENTITY_DEAD(target, false)) then
				target = 0
			end
		end

		for i = #guards, 1, -1 do
			local g = guards[i]
			local h = g.handle
			if not ENTITY.DOES_ENTITY_EXIST(h) then
				table.remove(guards, i)
			elseif PED.IS_PED_DEAD_OR_DYING(h, true) then
				if not g.died_at then
					g.died_at = now
					notify.warn("Bodyguards", "A bodyguard died.")
				elseif now - g.died_at > 5000 then
					pcall(function() g.ped:delete() end)
					table.remove(guards, i)
				end
			else
				-- Keep them in your group (it can reset after missions or cutscenes)
				if not PED.IS_PED_GROUP_MEMBER(h, group) then
					group = PLAYER.GET_PLAYER_GROUP(PLAYER.PLAYER_ID())
					PED.SET_PED_AS_GROUP_MEMBER(h, group); PED.SET_PED_NEVER_LEAVES_GROUP(h, true)
				end
				-- Fight whoever you're fighting
				if target ~= 0 and not PED.IS_PED_IN_COMBAT(h, target) then
					TASK.TASK_COMBAT_PED(h, target, 0, 16)
				end
				-- Too far away (200m+): put them in your vehicle, or next to you if you're on foot outside
				local gpos = ENTITY.GET_ENTITY_COORDS(h, false)
				local dx, dy, dz = gpos.x - ppos.x, gpos.y - ppos.y, gpos.z - ppos.z
				if not fading and dx * dx + dy * dy + dz * dz > 200 * 200 then
					if pveh ~= 0 and VEHICLE.ARE_ANY_VEHICLE_SEATS_FREE(pveh) then
						TASK.TASK_WARP_PED_INTO_VEHICLE(h, pveh, -2)
					elseif pveh == 0 and outside then
						local pos = ENTITY.GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(player, math.random(-3, 3), -math.random(3, 6), 0.1)
						PED.SET_PED_COORDS_KEEP_VEHICLE(h, pos.x, pos.y, pos.z)
					end
				end
			end
		end

		if #guards == 0 then
			notify.info("Bodyguards", "All bodyguards are gone. Disable and re-enable the script to spawn new ones.")
			return
		end
	end
end)
