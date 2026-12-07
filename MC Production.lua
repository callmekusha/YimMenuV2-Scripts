--------------------------------- MC PRODUCTION SPEED-UP ---------------------------------
-- Based on Biz-teroids.lua (kept in this folder for reference). Runs once: disable and re-enable the script to run it again.
-- Sets production time and cost tunables to 1 for each MC business you own that isn't full.
-- RESTART YOUR MC BUSINESSES AFTER RUNNING. The speed-up lasts until you change sessions, even if the script is disabled.

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - MC Production", "Please join any freemode session and reload the script.")
		return
	end

	-- 3s countdown: gives you time to cancel by disabling the script
	local cd_cls = "\r                                                                                \r"
	log.info(cd_cls.."Main logic will start in:")
	notify.info("Script - MC Production", "MC production speed-up will start in 3s.")
	log.info(cd_cls.."\27[1A\27[26C3\r") script.yield(999)
	for i = 2, 1, -1 do log.info(cd_cls.."\27[1A\27[26C"..i.."  \r") script.yield(999) end
	log.info(cd_cls.."\27[1AStarting...                           \r")
	log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")

	-- Globals for GTA V Enhanced 1.73 b1158.13: GPBD_FM = 1845347 (884 per player)
	local me = PLAYER.PLAYER_ID()
	local pprops = 1845347 + 1 + me * 884 + 260
	local bbizprop = pprops + 205 -- MC business slot i: ID at bbizprop:at(i, 13), stock at (bbizprop + 1):at(i, 13)

	local function GetBusinessSlot(businessName)
		local MCbizlocs = {
			[1] = "Paleto Bay", [6] = "El Burro Heights", [11] = "Gran Senora Desert", [16] = "Terminal",
			[2] = "Mount Chiliad", [7] = "Downtown Vinewood", [12] = "San Chianski Mountain Range", [17] = "Elysian Island",
			[3] = "Paleto Bay", [8] = "Morningwood", [13] = "Alamo Sea", [18] = "Elysian Island",
			[4] = "Paleto Bay", [9] = "Vespucci Canals", [14] = "Gran Senora Desert", [19] = "Cypress Flats",
			[5] = "Paleto Bay", [10] = "Textile City", [15] = "Grapeseed", [20] = "Elysian Island",
			[21] = "Grand Senora Oilfields", [22] = "Grand Senora Desert", [23] = "Route 68", [24] = "Farmhouse", [25] = "Smoke Tree Road", [26] = "Thomson Scrapyard", [27] = "Grapeseed", [28] = "Paleto Forest", [29] = "Raton Canyon", [30] = "Lago Zancudo", [31] = "Chumash"
		}
		local MCbiz = {
			{ MCBname = "Methamphetamine Lab", ID = { 1, 6, 11, 16 } },
			{ MCBname = "Weed Farm", ID = { 2, 7, 12, 17 } },
			{ MCBname = "Cocaine Lockup", ID = { 3, 8, 13, 18 } },
			{ MCBname = "Counterfeit Cash Factory", ID = { 4, 9, 14, 19 } },
			{ MCBname = "Document Forgery Office", ID = { 5, 10, 15, 20 } },
			{ MCBname = "Bunker", ID = { 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31 } }
		}
		for _, business in ipairs(MCbiz) do -- Credit to Silenthy6 (SilentSalo) for this part [url]https://www.unknowncheats.me/forum/4380348-post701.html[/url]
			if business.MCBname == businessName then
				for i = 0, 5 do
					local slot = ScriptGlobal(bbizprop):at(i, 13):get_int()
					if slot > 0 then
						for _, id in ipairs(business.ID) do
							if slot == id then
								local mcbizloc = MCbizlocs[slot]
								log.info("\r\27[1;36mBusiness:\27[1;92m "..businessName.." \27[m| \27[1;36mLocation:\27[m "..mcbizloc.." | \27[1;36mSlot:\27[m "..i.." | \27[1;36mID:\27[m "..slot.."            \r")
								return true, i
							end
						end
					end
				end
			end
		end
	end

	local methmc, slot = GetBusinessSlot("Methamphetamine Lab")
	if methmc then
		if ScriptGlobal(bbizprop + 1):at(slot, 13):get_int() <= 19 then
			for _, manuprod in ipairs({1370024930, 1944848251, 1577999189, 1678460062}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({-730135062, -660914094}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Meth Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Meth Business stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own a Methamphetamine Lab.")
	end

	local weedmc, slot = GetBusinessSlot("Weed Farm")
	if weedmc then
		if ScriptGlobal(bbizprop + 1):at(slot, 13):get_int() <= 79 then
			for _, manuprod in ipairs({-635596193, -1694873660, 1575359233, 102029883}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({-373027461, 1195564032}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Weed Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Weed Business stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own a Weed Farm.")
	end

	local crackmc, slot = GetBusinessSlot("Cocaine Lockup")
	if crackmc then
		if ScriptGlobal(bbizprop + 1):at(slot, 13):get_int() <= 9 then
			for _, manuprod in ipairs({702413484, 2070857577, -1539796661, 396217128}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({-161187879, 1500658261}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Coke Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Coke Business stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own a Cocaine Lockup.")
	end

	local cashmc, slot = GetBusinessSlot("Counterfeit Cash Factory")
	if cashmc then
		if ScriptGlobal(bbizprop + 1):at(slot, 13):get_int() <= 39 then
			for _, manuprod in ipairs({1310272402, 1690071006, -1454958662, -1913260493}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({631857857, -891680742}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Cash Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Cash Business stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own a Counterfeit Cash Factory.")
	end

	local fakeidmc, slot = GetBusinessSlot("Document Forgery Office")
	if fakeidmc then
		if ScriptGlobal(bbizprop + 1):at(slot, 13):get_int() <= 59 then
			for _, manuprod in ipairs({-959721585, 1672482518, -518264160, 489023341}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({-1839004359, -192060672}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Documents Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Documents Business stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own a Document Forgery Office.")
	end

	local bunkermc, slot = GetBusinessSlot("Bunker")
	if bunkermc then
		if ScriptGlobal(bbizprop + 1):at(slot, 13):get_int() <= 99 then
			for _, manuprod in ipairs({215868155, 631477612, 818645907}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({-1652502760, 1647327744}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Bunker Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Bunker stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own a Bunker.")
	end

	if ScriptGlobal(bbizprop):at(6, 13):get_int() >= 1 then
		if ScriptGlobal(bbizprop + 1):at(6, 13):get_int() <= 159 then
			for _, manuprod in ipairs({-672998848, 494316332, -40235252}) do
				tunables.set_int(manuprod, 1)
			end
			for _, manucost in ipairs({-1506354854, -993236072}) do
				tunables.set_int(manucost, 1)
			end
			script.yield(2000)
			notify.success("Success!", "Acid Lab Business restock ready!\nPlease restart your business.")
		else
			notify.warn("Oops!", "Acid Lab stock is at max capacity!")
		end
	else
		notify.error("Script - MC Production", "You don't own an Acid Lab.")
	end
end)
