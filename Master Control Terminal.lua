--------------------------------- MASTER CONTROL TERMINAL ---------------------------------
-- Opens the Master Control Terminal once, wherever you are. Disable and re-enable the script to open it again.
-- Launch method follows Samurai's Scripts SSV2-enhanced (core/business_actions.lua, build 1158.16).

local useCountdown = true 	-- Wait 1s before opening the terminal? false = open straight away

--------------------------------- MASTER CONTROL TERMINAL ---------------------------------

script.run_in_callback(function()
	natives.load_natives()
	if not (NETWORK.NETWORK_IS_SESSION_STARTED() and not NETWORK.NETWORK_IS_IN_TRANSITION() and not STREAMING.IS_PLAYER_SWITCH_IN_PROGRESS()) then
		notify.info("Script - Master Control Terminal", "Please join any freemode session and reload the script.")
		return
	end

	if useCountdown then
		-- 1s countdown: gives you a moment to cancel by disabling the script
		local cd_cls = "\r                                                                                \r"
		log.info(cd_cls.."Main logic will start in:")
		notify.info("Script - Master Control Terminal", "Master Control Terminal will open in 1s.")
		log.info(cd_cls.."\27[1A\27[26C1\r") script.yield(999)
		log.info(cd_cls.."\27[1AStarting...                           \r")
		log.info(cd_cls.."\27[1A\27[42;30m Start \27[m                           \r\n")
	end

	-- Globals for GTA V Enhanced 1.73 (from SSV2, build 1158.16):
	-- 1951071 = terminal "close now" flag (the terminal shuts itself if this is non-zero)
	-- 1971195 = business screen the terminal is opening (-1 = none)
	local close_flag, screen = 1951071, 1971195

	-- Sale missions: the terminal is unavailable while one is running
	local sales = { "gb_smuggler", "gb_gunrunning", "gb_contraband_sell", "gb_biker_contraband_sell", "business_battles_sell" }
	-- Phone and computer apps: don't open the terminal on top of any of these (includes the terminal itself)
	local apps = { "apparcadebusiness", "apparcadebusinesshub", "appavengeroperations", "appbailoffice",
		"appbikerbusiness", "appbroadcast", "appbunkerbusiness", "appbusinesshub", "appcamera",
		"appchecklist", "appcontacts", "appcovertops", "appemail", "appextraction", "appfixersecurity",
		"apphackertruck", "apphackerden", "apphs_sleep", "appimportexport", "appinternet", "appjipmp",
		"appmedia", "appmpbossagency", "appmpemail", "appmpjoblistnew", "apporganiser", "appprogresshub",
		"apprepeatplay", "appsecurohack", "appsecuroserv", "appsettings", "appsidetask", "appsmuggler",
		"apptextmessage", "apptrackify", "appvinewoodmenu", "appvlsi", "appzit" }

	local function any_active(list)
		for _, name in ipairs(list) do
			if scripts.is_active(name) then return name end
		end
		return nil
	end

	if any_active(sales) then
		notify.warn("Oops!", "Master Control Terminal is unavailable during a sale mission.")
		return
	end
	local open_app = any_active(apps)
	if open_app then
		notify.warn("Oops!", "Close your phone or computer first ("..open_app.." is open).")
		return
	end

	-- Load the terminal script (give up after 10s)
	local deadline = MISC.GET_GAME_TIMER() + 10000
	SCRIPT.REQUEST_SCRIPT("appArcadeBusinessHub")
	while not SCRIPT.HAS_SCRIPT_LOADED("appArcadeBusinessHub") do
		if MISC.GET_GAME_TIMER() > deadline then
			notify.error("Script - Master Control Terminal", "Master Control Terminal failed to load (timed out).")
			return
		end
		script.yield(0)
		SCRIPT.REQUEST_SCRIPT("appArcadeBusinessHub")
	end

	ScriptGlobal(close_flag):set_int(0)
	BUILTIN.START_NEW_SCRIPT("appArcadeBusinessHub", 1424)
	SCRIPT.SET_SCRIPT_AS_NO_LONGER_NEEDED("appArcadeBusinessHub")
	notify.success("Success!", "Master Control Terminal opened.")

	-- While it's open, keep the screen value valid; stop when you close it or a sale mission starts
	script.yield(500)
	while scripts.is_active("apparcadebusinesshub") do
		if ScriptGlobal(screen):get_int() == -1 then
			ScriptGlobal(screen):set_int(0)
		end
		if any_active(sales) then break end
		script.yield(100)
	end
	ScriptGlobal(close_flag):set_int(0)
end)
