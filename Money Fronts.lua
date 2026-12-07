--------------------------------- MONEY FRONTS ---------------------------------
-- Based on Biz-teroids.lua (kept in this folder for reference). Runs once: disable and re-enable the script to run it again.
-- Removes heat from your Money Fronts businesses.

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - Money Fronts", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - Money Fronts", "Money Fronts heat removal will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Ownership stat and heat packed stat per front (same as Samurai's Scripts SSV2-enhanced, build 1158.16)
	local fronts = {
		{ "MPX_SB_CAR_WASH_OWNED", 24924, "Car Wash" },
		{ "MPX_SB_WEED_SHOP_OWNED", 24925, "Weed Shop" },
		{ "MPX_SB_HELI_TOURS_OWNED", 24926, "Helitours" }
	}
	local cleared = {}
	for _, front in ipairs(fronts) do
		if stats.get_int(front[1]) > 0 then
			stats.set_packed_int(front[2], 0)
			cleared[#cleared + 1] = front[3]
		end
	end
	if #cleared > 0 then
		notify.success("Success!", "Money Fronts heat removed: "..table.concat(cleared, ", "))
	else
		notify.error("Script - Money Fronts", "You don't own any Money Fronts businesses.")
	end
end)
