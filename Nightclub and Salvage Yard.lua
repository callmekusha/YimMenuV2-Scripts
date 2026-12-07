--------------------------------- NIGHTCLUB & SALVAGE YARD ---------------------------------
-- Based on Biz-teroids.lua (kept in this folder for reference). Runs once: disable and re-enable the script to run it again.

local NCpopularity = true 	-- Max out Nightclub popularity?
local NCkeeppopular = false -- Also stop popularity from dropping? Lasts until you change sessions.
local NCgoods = false 		-- Fill Nightclub stock for every goods type that has a technician assigned?
local SYpopularity = true 	-- Max out Salvage Yard popularity?

--------------------------------- NIGHTCLUB & SALVAGE YARD ---------------------------------

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - Nightclub and Salvage Yard", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - Nightclub and Salvage Yard", "Nightclub & Salvage Yard will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Globals for GTA V Enhanced 1.73 (GPBD_FM = 1845347, 884 per player; hub globals from SSV2, build 1158.16)
	local me = PLAYER.PLAYER_ID()
	local pprops = 1845347 + 1 + me * 884 + 260
	local hubprop = pprops + 321 -- Business Hub: technician bitsets at +2 / +3, stock per goods type at +9+i
	local ncprop, syprop = pprops + 364, pprops + 504 -- Nightclub: ID at +0 | Salvage Yard: ID at +0
	local hub_timers = 2709197 -- production time left per goods type: +1+i
	local tech_timers = 2709178 -- per technician: +1+tech*2
	local hub_trigger = 2709208 -- set to 1 to make the game produce now; flips back to 0 afterwards

	-- Nightclub goods types, in hub order (0-6), with the tunable that holds their max storage
	local hubs = {
		{ "Cargo & Shipments", "BB_BUSINESS_TOTAL_MAX_UNITS_CARGO" },
		{ "Sporting Goods", "BB_BUSINESS_TOTAL_MAX_UNITS_WEAPONS" },
		{ "South American Imports", "BB_BUSINESS_TOTAL_MAX_UNITS_COKE" },
		{ "Pharmaceutical Research", "BB_BUSINESS_TOTAL_MAX_UNITS_METH" },
		{ "Organic Produce", "BB_BUSINESS_TOTAL_MAX_UNITS_WEED" },
		{ "Printing & Copying", "BB_BUSINESS_TOTAL_MAX_UNITS_FORGED_DOCUMENTS" },
		{ "Cash Creation", "BB_BUSINESS_TOTAL_MAX_UNITS_COUNTERFEIT_CASH" }
	}

	-- Which technician (0-4) works on goods type i, or -1 if none (same bit layout as SSV2)
	local function Technician(i)
		for tech = 0, 4 do
			local field = tech < 4 and 2 or 3
			local bitpos = tech < 4 and tech * 7 + i or i
			if math.floor(ScriptGlobal(hubprop + field):get_int() / 2 ^ bitpos) % 2 == 1 then return tech end
		end
		return -1
	end

	if not (NCpopularity or NCgoods or NCkeeppopular) then
		notify.info("Script - Nightclub and Salvage Yard", "Nightclub disabled. Skipping...")
	elseif ScriptGlobal(ncprop):get_int() >= 1 then
		-- Popularity: checked with the MPX_CLUB_POPULARITY stat (0 to 1000), same as SSV2.
		-- (The old version checked the GPBD popularity float at ncprop + 4 instead, which could wrongly say "already maxed".)
		if NCkeeppopular then
			tunables.set_float("NIGHTCLUBPOPDECAY", -1e-16)
			tunables.set_float("INIGHTCLUBPOPDECAYSTAFFUPGRADE", -1e-16)
		end
		if NCpopularity then
			local before = stats.get_int("MPX_CLUB_POPULARITY")
			log.info("Nightclub popularity stat: "..before.." / 1000 (GPBD float: "..ScriptGlobal(ncprop + 4):get_float()..")")
			if before < 1000 then
				stats.set_int("MPX_CLUB_POPULARITY", 1000)
				script.yield(1000)
				if stats.get_int("MPX_CLUB_POPULARITY") >= 1000 then
					notify.success("Success!", "Nightclub Popularity has been maxed out!"..(NCkeeppopular and "\nIt won't drop until you change sessions." or ""))
				else
					notify.warn("Oops!", "Nightclub Popularity didn't stick (stat is "..stats.get_int("MPX_CLUB_POPULARITY")..").")
				end
			else
				notify.warn("Oops!", "Nightclub Popularity is already maxed out.")
			end
		elseif NCkeeppopular then
			notify.success("Success!", "Nightclub Popularity won't drop until you change sessions.")
		end

		-- Goods: same method as SSV2 (core/business_model.lua, Model:produce). For each goods type with a technician:
		-- write the stock to max - 1 (GPBD + MPX_HUB_PROD_TOTAL_i stat), then make the game produce the last unit
		-- itself by zeroing its timers and setting the trigger. Note: SSV2 greys this button out on Enhanced.
		if NCgoods then
			local filled, full, notech, failed = {}, {}, {}, {}
			for i = 0, 6 do
				local name, captunable = hubs[i + 1][1], hubs[i + 1][2]
				local tech = Technician(i)
				local stat = "MPX_HUB_PROD_TOTAL_"..i
				local cap = tunables.get_int(captunable)
				local count = stats.get_int(stat)
				if tech < 0 then
					notech[#notech + 1] = name
				elseif cap <= 0 then
					failed[#failed + 1] = name.." (max unknown)"
				elseif count >= cap then
					full[#full + 1] = name
				else
					if count < cap - 1 then
						ScriptGlobal(hubprop + 9 + i):set_int(cap - 1)
						stats.set_int(stat, cap - 1)
					end
					ScriptGlobal(tech_timers + 1 + tech * 2):set_int(0)
					ScriptGlobal(hub_timers + 1 + i):set_int(0)
					ScriptGlobal(hub_trigger):set_int(1)
					-- Wait for the game to produce (trigger flips back to 0), up to 3s
					local deadline = MISC.GET_GAME_TIMER() + 3000
					repeat script.yield(100) until ScriptGlobal(hub_trigger):get_int() == 0 or MISC.GET_GAME_TIMER() > deadline
					script.yield(500)
					if stats.get_int(stat) >= cap then
						filled[#filled + 1] = name
					else
						failed[#failed + 1] = name.." ("..stats.get_int(stat).."/"..cap..")"
					end
				end
				log.info("Nightclub "..name..": technician "..tech..", stock "..stats.get_int(stat).."/"..cap)
			end

			local msg = {}
			if #filled > 0 then msg[#msg + 1] = "Filled: "..table.concat(filled, ", ") end
			if #full > 0 then msg[#msg + 1] = "Already full: "..table.concat(full, ", ") end
			if #failed > 0 then msg[#msg + 1] = "Not filled: "..table.concat(failed, ", ") end
			if #notech > 0 then msg[#msg + 1] = "No technician: "..table.concat(notech, ", ") end
			if #failed > 0 or #filled + #full == 0 then
				notify.warn("Nightclub goods", table.concat(msg, "\n"))
			else
				notify.success("Nightclub goods", table.concat(msg, "\n"))
			end
		end
		script.yield(2000)
	else
		notify.error("Script - Nightclub and Salvage Yard", "You don't own a Nightclub.")
	end

	-- Old Nightclub goods method (replaced): set the per-goods production time tunables
	-- BB_BUSINESS_DEFAULT_ACCRUE_TIME_* (hashes -147565853, -1390027611, -1292210552, 1007184806, 18969287,
	-- -863328938, 1607981264) to 1 ms. The game only reads those when a production cycle restarts, so you had to
	-- re-assign technicians, and it still made one unit per cycle, which is why the stock didn't fill.

	if not SYpopularity then
		notify.info("Script - Nightclub and Salvage Yard", "Salvage Yard popularity disabled. Skipping...")
	elseif ScriptGlobal(syprop):get_int() >= 1 then
		stats.set_packed_int(51051, 100)
		notify.success("Success!", "Salvage Yard Popularity has been maxed out!")
	else
		notify.error("Script - Nightclub and Salvage Yard", "You don't own a Salvage Yard.")
	end
end)
