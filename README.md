# YimMenuV2 Business Scripts

Lua scripts for [YimMenuV2](https://github.com/YimMenu/YimMenuV2) that handle GTA Online business chores: restocking, resupplying, production, popularity, heat, easy sell missions, and a pair of bodyguards.

Written for **GTA V Enhanced, title update 1.73** (game build 1158). Globals and tunables come from the decompiled 1.73 game scripts and from Samurai's Scripts (SSV2-enhanced). A later game update can change these, so check each script still works after GTA updates.

> [!WARNING]
> These scripts change game state that Rockstar can detect. Use them solo or in an invite-only session, and only on an account you're prepared to risk.

## Scripts

| Script | What it does | Runs |
|---|---|---|
| [Hangar Restock](#hangar-restock) | Fills your Hangar with cargo | Once |
| [Warehouse Restock](#warehouse-restock) | Fills your Special Cargo warehouses | Once |
| [MC Resupply](#mc-resupply) | Resupplies MC businesses, the Bunker and the Acid Lab | Once |
| [MC Production](#mc-production) | Speeds up MC, Bunker and Acid Lab production | Once |
| [Nightclub and Salvage Yard](#nightclub-and-salvage-yard) | Maxes out Nightclub and Salvage Yard popularity | Once |
| [Money Fronts](#money-fronts) | Clears heat on your Money Fronts businesses | Once |
| [Master Control Terminal](#master-control-terminal) | Opens the Arcade's Master Control Terminal from anywhere | While the terminal is open |
| [Easy Sell Missions](#easy-sell-missions) | Leaves only the easiest sell mission for each business | Once |
| [Bodyguards](#bodyguards) | Spawns 2 armed bodyguards that follow you | Until disabled |

## How I run the game

1. In Steam/Epic Games, right-click **GTA V Enhanced** > **Properties**, and add `-nobattleye` to the launch options.
2. Open the **Rockstar Games Launcher** > **Settings**, and disable **BattlEye**.
3. Start the game and load into **Story Mode**.
4. Inject YimMenuV2 using Xenos.
5. In YimMenuV2 (while in story mode), go to **Network** > **Go Invite Only Session**.

## Installation

Copy the `.lua` files into the **disabled** folder: `%AppData%\YimMenuV2\scripts\disabled`

1. Press **`Win` + `R`** on your keyboard to open the Run dialog.
2. Type `%AppData%` into the text box.
3. Press **`Enter`** or click **OK**.
4. Then go to folder `%AppData%\YimMenuV2\scripts\disabled`

`YimMenuV2\scripts\` will be there if you ran YimMenuV2 before. You can create the disabled folder. 

Keep them there when you're not using them. A script in the main `scripts` folder is enabled and runs as soon as YimMenuV2 loads, so leave only the ones you're using there.

## Enabling and disabling scripts in YimMenuV2

1. Press **Insert** to open YimMenuV2.
2. Go to **Settings** > **Lua Scripts**. The screen lists disabled scripts on one side and enabled scripts on the other.
3. **To enable a script,** click it in the disabled list. YimMenuV2 moves it from `scripts\disabled` to `scripts`, and it starts running.
4. **To disable a script,** click it in the enabled list, then press the **Disable** button. YimMenuV2 moves it back to `scripts\disabled`.

Each time you use a script: enable it, let it finish, then disable it again so it goes back into `scripts\disabled`.

## Usage

- **Session:** be in a freemode session (story mode, loading screens and session transitions don't count). Otherwise the script asks you to join one and stops.
- **Run once:** most scripts do their job once and then finish. To run one again, disable it and enable it again.
- **Countdown:** each run-once script waits 3 seconds before it starts (Master Control Terminal waits 1). Disable it during the countdown to cancel.
- **Settings:** settings are at the top of each file, between the two banner lines. Edit them in any text editor, then re-enable the script.
- **Results:** every script reports through a YimMenuV2 notification, and most also log details to the YimMenuV2 console.
- **Until you change sessions:** changes marked *lasts until you change sessions* change game settings (tunables). Joining a new session resets them.

---

### Hangar Restock

Fills your Hangar to 50 crates. If the Hangar is already full, it says so and changes nothing.

| Setting | Default | Description |
|---|---|---|
| `HGmaxgoods` | `true` | `true`: fill the Hangar instantly with one goods type. `false`: trigger one delivery every 1.5s, 50 times (about 75s). The game picks each crate's type, so you get a mix. |
| `HGsetgood` | `false` | `false`: pick Chemicals, Medical Supplies or Narcotics at random. `true`: use `HGgoodtype`. Only applies when `HGmaxgoods = true`. |
| `HGgoodtype` | `5` | `0` Animal Materials, `1` Art & Antiques, `2` Chemicals, `3` Counterfeit Goods, `4` Jewelry & Gemstones, `5` Medical Supplies, `6` Narcotics, `7` Tobacco & Alcohol |

### Warehouse Restock

Fills each Special Cargo warehouse you own, up to 5, to 111 crates. Full warehouses are skipped.

| Setting | Default | Description |
|---|---|---|
| `WHmaxgoods` | `true` | `true`: fill each warehouse to 111. `false`: trigger one delivery per missing crate, one every 0.5s (slower). |
| `WHsetgood` | `false` | `false`: the game picks the goods type. `true`: use `WHgoodtype`. Only applies when `WHmaxgoods = true`. |
| `WHgoodtype` | `6` | `0` Medical Supplies, `1` Tobacco & Alcohol, `2` Art & Antiques, `3` Electronic Goods, `4` Weapons & Ammo, `5` Narcotics, `6` Gemstones, `7` Animal Materials, `8` Counterfeit Goods, `9` Jewelry, `10` Bullion |

### MC Resupply

Resupplies every MC business you own: Meth, Weed, Cocaine, Counterfeit Cash, Document Forgery, the Bunker and the Acid Lab.

- Skips businesses whose supplies are already full.
- Waits up to 10 seconds per business for its supplies to go up.
- Sorts the businesses in the notification into three groups:
  - **resupplied**
  - **already full**
  - **not confirmed**: the supplies didn't go up in time

There are no settings.

### MC Production

Sets the production time and cost to the minimum for each MC business you own that isn't full: Meth, Weed, Cocaine, Counterfeit Cash, Document Forgery, the Bunker and the Acid Lab.

- **Restart your businesses afterwards.** The new speed only applies once production restarts. The notification for each business reminds you.
- *Lasts until you change sessions*, even after you disable the script.
- There are no settings.

### Nightclub and Salvage Yard

Maxes out Nightclub and Salvage Yard popularity. Before reporting success, it checks that the Nightclub popularity change stuck.

| Setting | Default | Description |
|---|---|---|
| `NCpopularity` | `true` | Max out Nightclub popularity. |
| `NCkeeppopular` | `false` | Stop Nightclub popularity from dropping. *Lasts until you change sessions.* |
| `NCgoods` | `false` | Fill Nightclub stock for every goods type with a technician assigned. Off by default and not tested in game. |
| `SYpopularity` | `true` | Max out Salvage Yard popularity. |

### Money Fronts

Clears heat on each Money Fronts business you own (Car Wash, Weed Shop, Helitours) and lists the ones it cleared. There are no settings.

### Master Control Terminal

Opens the Arcade's Master Control Terminal wherever you are.

**Keep the script enabled while you use the terminal.** The script keeps the terminal working while it's open, and finishes when you close it. Disable it only after you've closed the terminal.

- **Exiting manually:** after some actions you have to exit the terminal yourself, for example when you start a Hangar cargo sale.
- **MC sales are buggy:** starting an MC business sale from the terminal opened by this script doesn't work reliably. Start MC sales from the Clubhouse laptop instead.

It won't open in these cases:

- **During a sale mission:** the game doesn't allow the terminal then.
- **While your phone or a computer app is open:** close it first. The notification names the open app.

| Setting | Default | Description |
|---|---|---|
| `useCountdown` | `true` | Wait 1 second before opening the terminal. `false` opens it straight away. |

### Easy Sell Missions

Turns off every sell mission type except the easiest one for each business. Run it **before** starting a sale, because a sale that's already running doesn't change. *Lasts until you change sessions.*

The game normally won't repeat a sell mission type you've used recently. This script turns that check off, so the type you keep can come up every time.

CEO warehouses keep two types: the game won't give two land sales in a row, so one land and one air type stay on. Choosing the other kept type for a business means changing its `...keep` setting; the other options are listed beside each setting in the file.

| Setting | Default | Business |
|---|---|---|
| `EasyBiker` / `MCkeep` | `true` / `"TRASHMASTER"` | MC businesses |
| `EasyBunker` / `BUkeep` | `true` / `"PHANTOM"` | Bunker |
| `EasyCEO` / `CEOland`, `CEOair` | `true` / `"DEFAULT"`, `"AIRCLEARAREA"` | CEO Special Cargo |
| `EasyHangar` / `HGkeep` | `true` / `"PRECISION_DELIVERY"` | Hangar |
| `EasyNightclub` / `NCkeep` | `true` / `"SINGLE_DROP"` | Nightclub |

The script reads every value back after setting it. The notification lists which businesses were done, which had a problem, and which you turned off.

### Bodyguards

Spawns bodyguards with the same combat settings as SSV2's:

- 1000 health and full armour
- perfect accuracy
- a 200 m sight and hearing range
- infinite ammo
- a blue "Bodyguard" map marker

**What they do:**

- **Follow you:** they stay in your group, follow you and get into your vehicle.
- **Fight:** they attack whatever you're fighting.
- **Catch up:** if one ends up more than 200 m away, they're put in a free seat of your vehicle, or next to you if you're on foot.
- **When one dies:** you get a notification, and the body is removed after 5 seconds. Dead guards don't respawn; re-enable the script for new ones.

**Disable the script to remove all guards.**

| Setting | Default | Description |
|---|---|---|
| `guardCount` | `2` | How many bodyguards to spawn. |
| `guardModel` | `"s_f_y_stripper_01"` | Ped model. SSV2's default is `"s_m_y_blackops_01"`. |
| `guardWeapon` | `"WEAPON_SPECIALCARBINE_MK2"` | Weapon name, e.g. `"WEAPON_CARBINERIFLE"`. |
| `guardSuppressor` | `true` | Fit a suppressor that suits the weapon. |
| `guardInvincible` | `false` | Make them unkillable. |
| `guardNoRagdoll` | `false` | Stop them from being knocked over. |

## Credits

- **[Biz-teroids](https://www.unknowncheats.me/forum/4539651-post233.html):** the original script the restock, resupply, production, popularity and Money Fronts scripts are based on. `Biz-teroids.lua` is kept in `scripts\disabled` for reference.
- **[Samurai's Scripts (SSV2-enhanced)](https://github.com/YimMenu-Lua/Samurais-Scripts):** the methods behind Money Fronts, Master Control Terminal, the Nightclub stock option, Easy Sell Missions and Bodyguards.
- **[acidlabsdev/gtav-enhanced-scripts](https://github.com/acidlabsdev/gtav-enhanced-scripts):** decompiled GTA V Enhanced game scripts, used to find and check the 1.73 globals and tunables.
- **Silenthy6 (SilentSalo):** the MC business slot lookup in MC Production.
