--------------------------------- HANGAR RESTOCK ---------------------------------
-- Based on Biz-teroids.lua (kept in this folder for reference). Runs once: disable and re-enable the script to run it again.

local HGmaxgoods = true 	-- true = instantly max out the Hangar (50 crates) | false = mixed goods, one delivery trigger every 1.5s, 50 times (about 75s)
local HGsetgood = false 	-- false = random pick of Chemicals, Medical Supplies or Narcotics. Only used when HGmaxgoods = true
	local HGgoodtype = 5 	-- 0 = Animal Materials | 1 = Art & Antiques | 2 = Chemicals | 3 = Counterfeit Goods | 4 = Jewelry & Gemstones | 5 = Medical Supplies | 6 = Narcotics  | 7 = Tobacco & Alcohol

--------------------------------- HANGAR RESTOCK ---------------------------------

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - Hangar Restock", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - Hangar Restock", "Hangar restock will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Globals for GTA V Enhanced 1.73 b1158.13: GPBD_FM = 1845347 (884 per player), hangar crates = 1882787
	local me = PLAYER.PLAYER_ID()
	local pprops = 1845347 + 1 + me * 884 + 260
	local hangarprop = pprops + 304 -- Hangar: ID at +0, crate count at +3

	if ScriptGlobal(hangarprop):get_int() >= 1 then
		if ScriptGlobal(hangarprop + 3):get_int() <= 49 then
			if HGmaxgoods then
				local goodtype = HGgoodtype
				if not HGsetgood then
					local picks = { 2, 5, 6 } -- Chemicals, Medical Supplies, Narcotics
					math.randomseed(MISC.GET_GAME_TIMER())
					goodtype = picks[math.random(#picks)]
				end
				ScriptGlobal(1882787 + 8):set_int(goodtype)
				ScriptGlobal(1882787 + 7):set_int(50)
				stats.set_packed_bool(36828, true)
			else
				for HGl = 0, 49 do
					stats.set_packed_bool(36828, true)
					script.yield(1500)
				end
			end
			notify.success("Success!", "Hangar goods replenished!")
		else
			notify.warn("Oops!", "Hangar is at max capacity.")
		end
	else
		notify.error("Script - Hangar Restock", "You don't own a Hangar")
	end
end)
