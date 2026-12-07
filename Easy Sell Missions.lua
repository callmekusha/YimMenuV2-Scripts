--------------------------------- EASY SELL MISSIONS ---------------------------------
-- Runs once: disable and re-enable the script to run it again.
-- Leaves only the easiest sell (drop-off) mission type for each business and turns off the rest.
-- Based on Samurai's Scripts SSV2-enhanced "Easy ... Missions", narrowed to one type, using the 1.73 game scripts
-- (freemode / gb_biker_contraband_sell / gb_contraband_sell) to see how each business picks its sale.
-- Lasts until you change sessions. Start the sale AFTER running this; a sale that's already running isn't changed.

local EasyBiker = true 		-- MC businesses (Meth, Weed, Cocaine, Cash, Documents)
	local MCkeep = "TRASHMASTER" 		-- TRASHMASTER | BENSON | POSTMAN | CONVOY | PROVEN | BORDER_PATROL | HELICOPTER_DROP | AIR_DROP_AT_SEA
local EasyBunker = true 	-- Bunker
	local BUkeep = "PHANTOM" 			-- PHANTOM | MOVE_WEAPONS | AMBUSHED | HILL_CLIMB | ROUGH_TERRAIN
local EasyCEO = true 		-- CEO special cargo warehouses (the game won't give two land sales in a row, so one land AND one air type are kept)
	local CEOland = "DEFAULT" 			-- DEFAULT | MULTIPLE | NODAMAGE | ATTACKED | DEFEND | STING | TRACKIFY
	local CEOair = "AIRCLEARAREA" 		-- AIRCLEARAREA | AIRDROP | AIRFLYLOW | AIRRESTRICTED | AIRATTACKED
local EasyHangar = true 	-- Hangar
	local HGkeep = "PRECISION_DELIVERY" -- PRECISION_DELIVERY | FLY_LOW | AIR_DELIVERY | AGILE_DELIVERY | CONTESTED | HEAVY_LIFTING | FLYING_FORTRESS | AIR_POLICE | UNDER_THE_RADAR
local EasyNightclub = true 	-- Nightclub
	local NCkeep = "SINGLE_DROP" 		-- SINGLE_DROP | MULTI_DROP | HACK_DROP | ROADBLOCK | PROTECT_BUYER | UNDERCOVER_COPS | OFFSHORE_TRANSFER | NOT_A_SCRATCH | FOLLOW_HELI | FIND_BUYER

--------------------------------- EASY SELL MISSIONS ---------------------------------

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - Easy Sell Missions", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - Easy Sell Missions", "Easy sell missions will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Every sell type per business, from the 1.73 tunables list.
	-- "bool" = DISABLE switch (1 = off, 0 = on). "float" = WEIGHTING, the chance of being picked (0 = never, 1 = normal).
	-- history = how many of your last sales the game refuses to repeat. Set to 0, otherwise with only one type
	-- allowed the next sale would have nothing left to pick (MC/CEO would hang, the others wouldn't start).
	local businesses = {
		{ name = "MC", enabled = EasyBiker, kind = "bool", keep = { MCkeep }, prefix = "BIKER_DISABLE_SELL_",
			types = { "CONVOY", "TRASHMASTER", "PROVEN", "FRIENDS_IN_NEED", "BORDER_PATROL", "HELICOPTER_DROP", "POSTMAN",
				"AIR_DROP_AT_SEA", "STING_OP", "BENSON", "BAG_DROP", "RACE" },
			history = 731581918 }, -- MC sell history (default 6)
		{ name = "Bunker", enabled = EasyBunker, kind = "float", keep = { BUkeep }, prefix = "GR_", suffix = "_WEIGHTING",
			types = { "MOVE_WEAPONS_MOVE_WEAPONS", "AMBUSHED_AMBUSHED", "HILL_CLIMB_HILL_CLIMB", "ROUGH_TERRAIN_ROUGH_TERRAIN", "PHANTOM_PHANTOM" },
			extra = { 926342835 }, -- 6th Bunker sell type (no known name), always turned off
			history = 1667999010 }, -- Bunker sell history (default 2)
		{ name = "CEO", enabled = EasyCEO, kind = "bool", keep = { CEOland, CEOair }, prefix = "EXEC_DISABLE_SELL_",
			types = { "DEFAULT", "MULTIPLE", "STING", "NODAMAGE", "TRACKIFY", "ATTACKED", "DEFEND", "AIRFLYLOW", "AIRDROP",
				"AIRCLEARAREA", "AIRRESTRICTED", "AIRATTACKED", "SEAATTACKED", "SEADEFEND" },
			history = "EXEC_SELL_MISSIONS_HISTORY" }, -- default 5
		{ name = "Hangar", enabled = EasyHangar, kind = "float", keep = { HGkeep }, prefix = "SMUG_SELL_", suffix = "_WEIGHTING",
			types = { "HEAVY_LIFTING", "CONTESTED", "AGILE_DELIVERY", "PRECISION_DELIVERY", "FLYING_FORTRESS", "FLY_LOW",
				"AIR_DELIVERY", "AIR_POLICE", "UNDER_THE_RADAR" },
			history = "SMUG_SELL_HISTORY_LIST" }, -- default 4
		{ name = "Nightclub", enabled = EasyNightclub, kind = "float", keep = { NCkeep }, prefix = "BB_SELL_MISSIONS_WEIGHTING_",
			types = { "SINGLE_DROP", "MULTI_DROP", "HACK_DROP", "ROADBLOCK", "PROTECT_BUYER", "UNDERCOVER_COPS",
				"OFFSHORE_TRANSFER", "NOT_A_SCRATCH", "FOLLOW_HELI", "FIND_BUYER" },
			history = -127287875 } -- Nightclub sell history (default 4)
	}

	local done, skipped, failed = {}, {}, {}
	for _, biz in ipairs(businesses) do
		if not biz.enabled then
			skipped[#skipped + 1] = biz.name
		else
			local floating = biz.kind == "float"
			local get = floating and tunables.get_float or tunables.get_int
			local set = floating and tunables.set_float or tunables.set_int
			local on, off = floating and 1 or 0, floating and 0 or 1

			-- Check the chosen types exist (Bunker names are written twice in the game, e.g. PHANTOM_PHANTOM)
			local keepset, kept, bad = {}, {}, 0
			for _, k in ipairs(biz.keep) do
				local full = (biz.name == "Bunker") and (k.."_"..k) or k
				local found = false
				for _, t in ipairs(biz.types) do if t == full then found = true end end
				if found then keepset[full] = true; kept[#kept + 1] = k
				else bad = bad + 1; log.warn("Easy sell missions: "..biz.name.." - unknown type '"..k.."' at the top of the script") end
			end

			if #kept < #biz.keep then
				failed[#failed + 1] = biz.name.." (bad setting)"
			else
				local function apply(tunable, value, label)
					local ok = pcall(function()
						set(tunable, value)
						if get(tunable) ~= value then error("didn't stick") end
					end)
					if not ok then
						bad = bad + 1
						log.warn("Easy sell missions: "..biz.name.." - "..label.." couldn't be set")
					end
				end
				for _, t in ipairs(biz.types) do
					apply(biz.prefix..t..(biz.suffix or ""), keepset[t] and on or off, t)
				end
				for _, h in ipairs(biz.extra or {}) do apply(h, off, tostring(h)) end
				-- history is always an int
				local ok = pcall(function()
					tunables.set_int(biz.history, 0)
					if tunables.get_int(biz.history) ~= 0 then error("didn't stick") end
				end)
				if not ok then bad = bad + 1; log.warn("Easy sell missions: "..biz.name.." - sell history couldn't be set") end

				log.info("Easy sell missions: "..biz.name.." - only "..table.concat(kept, " + ").." left, "..bad.." failed")
				if bad > 0 then failed[#failed + 1] = biz.name.." ("..bad.." failed)"
				else done[#done + 1] = biz.name..": "..table.concat(kept, " / ") end
			end
		end
	end

	local msg = {}
	if #done > 0 then msg[#msg + 1] = table.concat(done, "\n") end
	if #failed > 0 then msg[#msg + 1] = "Problems: "..table.concat(failed, ", ") end
	if #skipped > 0 then msg[#msg + 1] = "Skipped: "..table.concat(skipped, ", ") end
	if #failed > 0 then
		notify.warn("Easy sell missions", table.concat(msg, "\n"))
	elseif #done > 0 then
		notify.success("Easy sell missions", table.concat(msg, "\n").."\nLasts until you change sessions.")
	else
		notify.info("Easy sell missions", "All businesses are turned off at the top of the script.")
	end
end)
