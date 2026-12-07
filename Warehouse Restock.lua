--------------------------------- WAREHOUSE RESTOCK ---------------------------------
-- Based on Biz-teroids.lua (kept in this folder for reference). Runs once: disable and re-enable the script to run it again.

local WHmaxgoods = true 	-- true = instantly max out each Warehouse (111 crates) | false = mixed goods, one delivery trigger per missing crate every 0.5s (slower)
local WHsetgood = false 	-- Goods type will be random if this is set to false. Only used when WHmaxgoods = true
	local WHgoodtype = 6 	-- 0 = Medical Supplies | 1 = Tobacco & Alcohol | 2 = Art & Antiques | 3 = Electronic Goods | 4 = Weapons & Ammo | 5 = Narcotics | 6 = Gemstones | 7 = Animal Materials | 8 = Counterfeit Goods | 9 = Jewelry | 10 = Bullion

--------------------------------- WAREHOUSE RESTOCK ---------------------------------

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - Warehouse Restock", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - Warehouse Restock", "Warehouse restock will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Globals for GTA V Enhanced 1.73 b1158.13: GPBD_FM = 1845347 (884 per player), warehouse crates = 1882762
	local me = PLAYER.PLAYER_ID()
	local pprops = 1845347 + 1 + me * 884 + 260
	local whprop = pprops + 128 -- Warehouse slot c: ID at whprop:at(c, 3), stock at (whprop + 1):at(c, 3), delivery trigger = packed bool 32359 + c

	local whowned, whrestocked = false, false
	if WHmaxgoods and WHsetgood then
		ScriptGlobal(1882762 + 16):set_int(WHgoodtype)
	end
	for c = 0, 4 do
		if ScriptGlobal(whprop):at(c, 3):get_int() >= 1 then
			whowned = true
			local whstock = ScriptGlobal(whprop + 1):at(c, 3):get_int()
			if whstock <= 110 then
				whrestocked = true
				if WHmaxgoods then
					for i = 1, 5 do
						ScriptGlobal(1882762 + 13):set_int(111)
						stats.set_packed_bool(32359 + c, true)
						script.yield(500)
					end
				else
					for WHl = whstock, 110 do
						stats.set_packed_bool(32359 + c, true)
						script.yield(500)
					end
				end
			end
		end
	end
	if not whowned then
		notify.error("Script - Warehouse Restock", "You don't own a Warehouse")
	elseif whrestocked then
		notify.success("Success!", "Warehouse(s) goods replenished!")
	else
		notify.warn("Oops!", "Warehouse(s) are at max capacity.")
	end
end)
