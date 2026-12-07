--------------------------------- MC RESUPPLY ---------------------------------
-- Based on Biz-teroids.lua (kept in this folder for reference). Runs once: disable and re-enable the script to run it again.
-- Resupplies every MC business slot you own (Meth, Weed, Cocaine, Cash, Documents, Bunker, Acid Lab).

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - MC Resupply", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - MC Resupply", "MC resupply will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Globals for GTA V Enhanced 1.73 b1158.13: GPBD_FM = 1845347 (884 per player), resupply timers = 1673820
	local me = PLAYER.PLAYER_ID()
	local pprops = 1845347 + 1 + me * 884 + 260
	local bbizprop = pprops + 205 -- MC business slot b: ID at +0, supplies (0 to 100) at +2 (YimMenuV2 FACTORY_INFO)

	-- How the old version worked (before per-business results were added):
	--   It looped over slots 0-6, and for every slot with an ID >= 1 (owned) it set the resupply timer
	--   ScriptGlobal(1673820 + 1 + b) to 1 and remembered that at least one business was resupplied.
	--   It didn't check supplies before or after, so it always said "All businesses supplies have been
	--   replenished!" if you owned anything (even businesses that were already full or didn't actually update),
	--   or "You don't own any MC Businesses." if you owned nothing. The old code was:
	--
	--     local resupplied = false
	--     for b = 0, 6 do
	--         if ScriptGlobal(bbizprop):at(b, 13):get_int() >= 1 then
	--             ScriptGlobal(1673820 + 1 + b):set_int(1)
	--             resupplied = true
	--         end
	--     end
	--     if resupplied then
	--         notify.success("Success!", "All businesses supplies have been replenished!")
	--     else
	--         notify.error("Script - MC Resupply", "You don't own any MC Businesses.")
	--     end
	--
	-- The new version below sends the same resupply trigger, but skips businesses that are already full,
	-- then watches the supply level (slot +2) for up to 10s to report which ones actually went up.

	-- Business name from its property ID (1-20 = the five MC businesses at 4 locations each, 21-31 = Bunker)
	local function BizName(id, b)
		if id >= 1 and id <= 20 then
			return ({ "Meth Lab", "Weed Farm", "Cocaine Lockup", "Counterfeit Cash", "Document Forgery" })[(id - 1) % 5 + 1]
		elseif id >= 21 and id <= 31 then
			return "Bunker"
		elseif b == 6 then
			return "Acid Lab"
		end
		return "Business (ID "..id..")"
	end

	-- Trigger a resupply for every owned slot that isn't already full
	local pending, ok, failed, full = {}, {}, {}, {}
	for b = 0, 6 do
		local biz = ScriptGlobal(bbizprop):at(b, 13)
		local id = biz:get_int()
		if id >= 1 then
			local name = BizName(id, b)
			local supplies = ScriptGlobal(bbizprop + 2):at(b, 13):get_int()
			if supplies >= 100 then
				full[#full + 1] = name
			else
				ScriptGlobal(1673820 + 1 + b):set_int(1)
				pending[#pending + 1] = { b = b, name = name, before = supplies }
			end
		end
	end

	if #pending == 0 and #full == 0 then
		notify.error("Script - MC Resupply", "You don't own any MC Businesses.")
		return
	end

	-- Wait up to 10s for the supplies to go up, then sort into confirmed / not confirmed
	local deadline = MISC.GET_GAME_TIMER() + 10000
	while #pending > 0 and MISC.GET_GAME_TIMER() < deadline do
		script.yield(500)
		for i = #pending, 1, -1 do
			local p = pending[i]
			if ScriptGlobal(bbizprop + 2):at(p.b, 13):get_int() > p.before then
				ok[#ok + 1] = p.name
				table.remove(pending, i)
			end
		end
	end
	for _, p in ipairs(pending) do failed[#failed + 1] = p.name end

	for _, n in ipairs(ok) do log.info("MC resupply: "..n.." - resupplied") end
	for _, n in ipairs(full) do log.info("MC resupply: "..n.." - already full") end
	for _, n in ipairs(failed) do log.warn("MC resupply: "..n.." - not confirmed (supplies didn't go up within 10s)") end

	if #failed == 0 and #full == 0 then
		notify.success("Success!", "All businesses supplies have been replenished!\n"..table.concat(ok, ", "))
	elseif #failed == 0 then
		local msg = "Already full: "..table.concat(full, ", ")
		if #ok > 0 then msg = "Resupplied: "..table.concat(ok, ", ").."\n"..msg end
		notify.success("Success!", msg)
	else
		local msg = "Not confirmed: "..table.concat(failed, ", ")
		if #ok > 0 then msg = "Resupplied: "..table.concat(ok, ", ").."\n"..msg end
		if #full > 0 then msg = msg.."\nAlready full: "..table.concat(full, ", ") end
		notify.warn("Oops!", msg)
	end
end)
