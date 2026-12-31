# Update 1.2.1

**State: 31 December 2026.** Fixes for the secondary password, the chat server and GM teleports, the mirror worlds, and a lot of new comfort in Object Søul.

## ⬇ Get it

In `C:\Runewaker\ServerInstall.exe` click **Check for updates**, then **Install update**. Or **[download `ServerInstall.exe` v1.2.1](../../releases/latest)**. One update brings every older setup (1.0, 1.1, 1.2) to 1.2.1 (about 635 MB). Stop the servers and close the game and the editors first.

## 🛠 Changes in 1.2.1

- **Fixed:** unlocking a locked item (for example from the item shop) no longer asks for a secondary password. A simple yes/no is enough; afterwards the item can be destroyed.
- **Fixed:** the chat server stayed on "Starting" when the monitor started all services at once. The monitor now starts the master together with the first services and restarts a service that hangs in "Starting".
- **Fixed:** GM teleports into instances (`/gm ? zone 141`, middle click on the world map) landed on the roof above the instance. They now land on the floor where the instance's NPCs stand.
- **Fixed:** the title window had a tab without a name and groups with raw key names. The official names (build 6152) are back.
- **GM give** (`/gm ? give <id>`) says clearly why it fails: object not known to the server (not exported, or exported for no language) or title already owned.
- **Mirror World I and II** (zones 215-220) have zone servers: the quest port into them works. The updater adds them to the server controller; restart the controller service afterwards. In the monitor, all mirror worlds are in the group **Event**.
- **Object Søul:**
  - ⭐ **[Quest chain map](README.md#-highlight-quest-chain-map):** whole quest lines at a glance, click a box to open the quest.
  - **Choice lists instead of bare number fields** everywhere the values are known: stat types (with search), title tabs and groups with the in-game names, classes, races, factions, kill groups, NPC courage and escape, quest class and sex conditions, guild resources and more. Fields that neither server nor client read are marked "ohne Wirkung" (no effect).
  - The NPC table is split into **Gegner (Monster)** and **NPCs (friedlich)**, by faction.
  - New objects are exported for all languages (before, "+ Neu" could create objects the game never loaded: "Give Error", no tooltip).

<p align="center"><img src="docs/objectsoul-quest-chain.png" alt="Object Søul quest chain map" width="100%"><br><sub>Object Søul: quest chain map</sub></p>

All 3,446 files of the update, compared with the v1.0 package: [`updates/1.2.1/changed-files.csv`](updates/1.2.1/changed-files.csv).

## ⚠ Known problems of 1.2.1

- The quest class and title conditions are not checked by the server (it was never finished in the original code). Object Søul says so next to the fields.
- The instance floor teleport uses the height of the nearest NPCs. In an instance without NPCs near the target, it falls back to the highest ground.

---

# Update 1.2

**State: 31 December 2026.** From now on, an installed setup updates itself and keeps your own changes.

## ⬇ Get it

**[Download `ServerInstall.exe` v1.2](../../releases/latest)** and start it.

| You have | Do this |
|---|---|
| **Nothing installed** | Start `ServerInstall.exe` and install as before. Afterwards click **Check for updates** |
| **Version 1.0 or 1.1** | Stop the servers, close the game and the editors. Start the new `ServerInstall.exe` and click **Check for updates** at the bottom of the first page, then **Install update** |

From now on the link **Check for updates** in `C:\Runewaker\ServerInstall.exe` is enough: it loads only the newest update (version 1.2: about 630 MB).

## 🔄 The updater

- **Your changes stay.** A file is only replaced while it is still exactly as one of our releases left it. A file you changed is kept, and the new version is put next to it as `NAME.update-1.2`. The result page lists these files.
- **Your setup stays.** Passwords, ports, `Global.ini`, the controller settings, the graphics settings, `ObjectDataEdit.ini` and your databases are never touched.
- **Data rows:** our own rows (for example the GM skills) are written into the client tables, the texts and the database row by row. Rows you changed stay.
- **Undo:** every update makes a backup in `C:\Runewaker\_Update`. **Undo last update** restores files and database rows.
- If the game, an editor or a server is still running from the game or developer folder, the update stops and tells you which one.
- Without a window: `ServerInstall.exe --update-install`, `--update-undo`. Put `update.txt` and `Update-1.2.001.zip` next to the exe to update without a download.
- For your own releases: `ServerInstall.exe --make-update VERSION OUTDIR --known known-1.0.tsv …` builds such an update (source and options in `Tools\ServerInstall`).

## 🛠 Changes in 1.2

- **Fixed:** with a German (or other non-English) SQL Server, writes of the servers and editors failed. The logins `romuser` and `UserEdit` now use English date formats; the updater repairs existing setups.
- **Fixed:** the database backups were not found when the developer folder was `C:\RunesOfMagicDev-2`.
- **Fixed:** errors in the bag and character window (items with rainbow rarity colour).
- **Fixed:** the login text fields fit their frames; the sections of the inner bar are gone.
- **Fixed:** a dead target showed 1 % HP in the target frame and tooltip.
- **Removed:** the popup "Your computer memory usage has exceeded a healthy level".
- **New:** boss fight channel for GMs: `/bosslog` shows what happens in every boss fight, also in fights not made with BossForge (casts, buffs, adds, HP steps, scripts, the BossForge plan).
- **New:** GM skill "GM: 100 Prozent" next to "GM: 20 Prozent" (`/gm ? pcall gm20`).
- 33 more world maps and new loading screens.
- New builds of the zone server, client, engine libraries and installer in the developer folder.

## ⚠ Known problems of 1.2

- The updater was tested on copies of a setup, not yet on many different PCs.
- The boss fight channel and the GM 100 % skill are tested offline, not yet in a long game session.
- Everything under [known problems of 1.1](#-known-problems) still applies.

---

# Update 1.1 (work in progress)

**State: 26 December 2026.** This page lists everything that changed since [release v1.0](../../releases/tag/v1.0) and shows the exact version diff.

> [!WARNING]
> **The new zones, NPCs, quests and boss fights are work in progress.**
> - **Placements are not perfect.** The official data has only one position per NPC type. All other positions were filled in by scripts, so some monsters and NPCs stand in the wrong place, too close together or too far apart.
> - **Boss fights have to be finished by hand.** The official server scripts are not available. The fights here are a first version: order, timers, HP limits and positions are guesses. Use [BossForge](DOCUMENTATION.md#247-bossforge-in-game-boss-fight-creator) to rework them.
> - **Quests:** texts, items and rewards are the official ones, but the server side of the scripts was rewritten. Not every quest has been played through.
> - **Portals are often missing.** They are easy to add: see the [portal guide](PORTALS.md).
> - Most of this was only checked with offline tests, not in the game.

## ⬇ Get it

**[Download `ServerInstall.exe` v1.1](../../releases/latest)**. It is the only file you need.

| You have | Do this |
|---|---|
| **Nothing installed** | Start `ServerInstall.exe`, enter an account and click **Install**. It loads the game, sets up the server and installs update 1.1 by itself |
| **Version 1.0** | Stop the servers, close the game and the editors. Start the new `ServerInstall.exe`, click **Choose content …** on the first page, then **Next** and **Install**. Everything is ticked already. Afterwards restart the controller service (or the PC) and start the servers |

- **You can choose:** single zones, quests, items, skills or only our own additions. What an entry needs is added by itself.
- **You can go back:** a backup is made first. **Choose content … → Undo last change** restores the files and the database rows.
- **Your own changes stay:** rows, texts and files you changed yourself are left as they are, and the installer tells you which ones.
- New zones, models and texts are read from the official patch server while installing (up to about 1 GB), or from your own installed official game. They belong to their publisher; use them only for your private server.

**Contents:** [Get it](#-get-it) · [Login scene creator](#-login-scene-creator) · [World Editor](#-world-editor-size-and-new-handles) · [Zones](#-new-and-filled-zones-work-in-progress) · [Other changes](#-other-changes) · [Version diff](#-version-diff-v10--now) · [Build it yourself](#-build-it-yourself) · [Known problems](#-known-problems)

---

## 🎬 Login scene creator

Creator Søul has a tool for the animation you see at login: a camera flight over any game map that ends at your character. It was already part of v1.0, but it was never properly described. The full guide is on the [front page](README.md#-login-scene-creator-animated-camera-flight).

<p align="center"><img src="docs/login-scene-flight.gif" alt="Login camera flight made in Creator Søul: from a fallen golem up to a fortress gate and to the sitting character" width="448"><br><sub>The complete flight with 19 keyframes, 11 seconds</sub></p>

New since v1.0:
- **Fixed:** the example character is now visible in the world view. Before, it was only drawn in edit mode.
- **Fixed:** maps with resource names in the old Chinese code page can be opened again (for example Korris, zone 35). They stopped with "Invalid UTF-8".
- The whole window is now translated into English and Turkish.
- `CreatorStudio40.exe --login-showcase` saves every frame of the current flight as a picture (12 per second).
- `UnpackResources.py` unpacks models and textures from the `.fdb` archives, because Creator Søul reads loose files only.

## 🌍 World Editor: size and new handles

- **Object size:** every placed object can now be scaled from 5 % to 2000 %, for example portals. The size is saved with the object and needs no database change.
- **New handles** for move, rotate and size, the same system as in the Creator Søul map editor. Three buttons below the object switch between them. Hold **Ctrl** for fixed steps.

<p align="center"><img src="docs/world-editor-handles.png" alt="The three handles: move, rotate, size" width="85%"><br><sub>Move, rotate and size (test render)</sub></p>
<p align="center"><img src="docs/world-editor-size.png" alt="World Editor panel with the new size row" width="60%"><br><sub>The new size row in the object tab (German client; in English it is called "Size %")</sub></p>

## 🗺 New and filled zones (work in progress)

The number of placed NPCs, monsters and objects per zone. **See the warning at the top: placements and fights are not final.**

| Zones | Name | Placed objects | State |
|---|---|---|---|
| 35 | Korris | 586 | Monsters, quest NPCs, quests, shops |
| 36 | Enoch | 725 | Monsters, quest NPCs, quests, shops |
| 37 | Vortis | 491 | Monsters, quest NPCs, quests, shops |
| 38 | Chassizz | 556 | Monsters, quest NPCs, quests, shops |
| 257 | Entity Chamber (world boss of zone 38) | 2 | First version of the fight |
| 181 / 182 / 183 | Ice Blade Plateau (hard / normal / easy) | 164 each | Bosses need work by hand |
| 184 / 185 / 186 | Sun Temple (hard / normal / easy) | 151 / 148 / 148 | Bosses need work by hand. The hard version was played in the game, its fights were fixed afterwards |
| 187 / 188 / 189 | Tomb of Souls (hard / normal / easy) | 81 each | Bosses need work by hand |
| 221–229 | Mirror Worlds III, IV and V | 18–87 | Entrance through an own portal in Varanas; 227 may not be reachable on foot |
| 254 / 255 / 256 | New Pantheon | 125 each | Bosses need work by hand |

**Existing zones that can now be started.** They had content but no server configuration, so the monitor showed an error: 163–165 Crypt of Eternity, 166–168 Veiled Crypt of Kashaylan, 169–171 Bone Peak, 172–174 Madro Troll Nest, 175–177 Raven Heart, 178 Vale of Rites, 196–199. Zones 179 and 180 (Vale of Rites normal and easy) also start, but they are still empty.

**Portals:** the instances of zones 35 to 38 and the Mirror Worlds III to V have visible portals. **Most other portals are missing or invisible.** You can add them easily yourself: the guide **[Portals: from no portal to the right place](PORTALS.md)** describes every step, with ready scripts, the way back and a list of what is missing.

## 🔧 Other changes

| Area | Change |
|---|---|
| **Zone server** | Instances opened in the first seconds after a server start stayed empty for good. Their monsters are now added as soon as the zone has finished loading |
| **BossForge** | Danger zones never appeared, because server Lua ignores upper and lower case in names. They now show a warning circle first. Bosses no longer hang at an HP limit. Debuffs and fight items are removed at the end of a fight |
| **Tooltip** | Shows the real HP of an enemy (current / maximum and percent). Addons can use the new Lua function `GetUnitRealHealth(unit)` |
| **GM skill** | `/gm ? pcall gm20` switches an extra bar with a skill that takes 20 % of the maximum HP per hit, for testing fights |
| **Quest window** | "Reward: one of the following" now has a readable colour |
| **Shops** | Shop tables for zones 35 to 38 |
| **Sealbreaker** | The class now uses other database IDs, because the official game took the old ones. Key items: 640001–640120 → 645001–645120 |
| **Client data** | Game data brought up to the official build 6152 (own changes kept) |
| **World Editor language** | The World Editor follows the client language: German client → German, every other language → English |
| **Installer** | Installs update 1.1 by itself. You can choose which zones, quests, NPCs and items you want, and undo it |

---

## 📊 Version diff: v1.0 → now

Compared file by file with the published v1.0 package (113,922 entries, by checksum). Log files, build output and personal settings are left out. The complete list: [`changed-files.csv`](updates/1.1/changed-files.csv).

| Folder | New | Changed | What it is |
|---|---:|---:|---|
| `Resource/model` | 891 | – | Models |
| `Resource/motion` | 933 | – | Animations |
| `Resource/sound` | 45 | – | Sounds |
| `Resource/music` | 2 | – | Music |
| `Resource/wdb` | 13 | – | Maps |
| `Resource/data` | – | 61 | Game data tables and texts |
| `Resource/interface` | 1 | 51 | Interface |
| `Resource/luascript` | 36 | 5 | Server Lua |
| `Resource/cliluascript` | 23 | 4 | Client Lua |
| `Resource/fdb` | – | 1 | Packed archives |
| `Resource/other` | 3 | – | Other game files |
| `Resource/Client.exe` | – | 1 | Game client |
| `Server` | 58 | 1 | Zone server and zone configurations |
| `ServerBG` | – | 1 | Battleground zone server |
| `RA Server Controller` | – | 1 | Server list |
| `SourceCodeVS2019/Client` | 1 | 9 | Client source |
| `SourceCodeVS2019/Server` | – | 3 | Server source |
| `SourceCodeVS2019/Tools` | 29 | 13 | Tools source |
| **Total** | **2035** | **151** | |

**Source code** ([`source.patch`](updates/1.1/source.patch), 38 files, +1,913 / −505 lines):

```diff
  Resource/interface/addons/WorldEditor/BossForge.lua
+ 5 lines
- 5 lines
  Resource/interface/addons/WorldEditor/BossForgeGuide.lua
+ 3 lines
- 3 lines
  Resource/interface/addons/WorldEditor/BossForgeWizard.lua
+ 1 lines
- 1 lines
  Resource/interface/addons/WorldEditor/WorldEditor.lua
+ 342 lines
- 305 lines
  Resource/interface/addons/WorldEditor/WorldEditor.toc
+ 1 lines
  Resource/interface/addons/WorldEditor/WorldEditor.xml
+ 1 lines
  Resource/interface/worldxml/gametooltip.lua
+ 25 lines
- 4 lines
  Resource/interface/worldxml/scriptborder.lua
+ 2 lines
- 1 lines
  Resource/luascript/02248.lua
+ 8 lines
- 8 lines
  Resource/luascript/02679.lua
+ 37 lines
  Resource/luascript/BossForge_4.lua
+ 1 lines
- 1 lines
  Resource/luascript/BossForge_5.lua
+ 1 lines
- 1 lines
  Resource/luascript/BossForge_Runtime.lua
+ 158 lines
- 13 lines
  SourceCodeVS2019/Client/Ispania_English/Interface/GM/GM_ObjEdit.cpp
+ 3 lines
- 3 lines
  SourceCodeVS2019/Client/Ispania_English/Interface/GM/WorldEditor.cpp
+ 717 lines
- 118 lines
  SourceCodeVS2019/Client/Ispania_English/Interface/GM/WorldEditor.h
+ 44 lines
- 6 lines
  SourceCodeVS2019/Client/Ispania_English/Interface/WorldFrames/CombatInfoLua.inl
+ 10 lines
  SourceCodeVS2019/Client/Ispania_English/Interface/WorldFrames/UnitFrame.cpp
+ 1 lines
  SourceCodeVS2019/Client/Ispania_English/netwaker_member/net_move/NetCli_MoveChild.cpp
+ 7 lines
  SourceCodeVS2019/Client/Ispania_English/sprite/basesprite.cpp
+ 18 lines
- 3 lines
  SourceCodeVS2019/Client/Ispania_English/sprite/basesprite.h
+ 4 lines
  SourceCodeVS2019/Client/Ispania_English/sprite/rolesprite.cpp
+ 3 lines
- 3 lines
  SourceCodeVS2019/Server/NetGameServer/NetWalker_Member/Net_CliConnect/NetSrv_CliConnectChild.cpp
+ 4 lines
- 3 lines
  SourceCodeVS2019/Server/NetGameServer/NetWalker_Member/Net_DCBase/Net_DCBaseChild.cpp
+ 46 lines
  SourceCodeVS2019/Server/NetGameServer/NetWalker_Member/Net_DCBase/Net_DCBaseChild.h
+ 3 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/Application.hpp
+ 3 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/ApplicationWorld.cpp
+ 8 lines
- 1 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/LocalizationData.hpp
+ 27 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/LoginSceneTool.cpp
+ 120 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/Main.cpp
+ 2 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/Renderer.cpp
+ 4 lines
- 3 lines
  SourceCodeVS2019/Tools/CreatorStudio40Standalone/src/SelfTest.cpp
+ 10 lines
  SourceCodeVS2019/Tools/ServerInstall/Build.ps1
+ 2 lines
- 2 lines
  SourceCodeVS2019/Tools/ServerInstall/package-excludes.txt
+ 14 lines
- 7 lines
  SourceCodeVS2019/Tools/ServerInstall/src/Engine.cs
+ 66 lines
- 2 lines
  SourceCodeVS2019/Tools/ServerInstall/src/MainForm.cs
+ 35 lines
- 8 lines
  SourceCodeVS2019/Tools/ServerInstall/src/Program.cs
+ 53 lines
- 3 lines
  SourceCodeVS2019/Tools/ServerInstall/src/Text.cs
+ 124 lines
- 1 lines
```

New files are in [`updates/1.1/new-files`](updates/1.1/new-files): the World Editor handles and its English texts, 36 server Lua scripts (zones, quests, boss fights), the zone filling tools and the new installer parts.

## 🧩 Build it yourself

The installer already brings the finished programs **and** the changed source code into `C:\RunesOfMagicDev`. You only need this section if you want to build everything yourself or merge the changes into your own version.

You need the v1.0 developer folder and [Git](https://git-scm.com). **Make a backup of both folders first.**

```bat
rem Source code
cd /d C:\RunesOfMagicDev
git -c core.autocrlf=false apply --include="SourceCodeVS2019/*" C:\path\to\updates\1.1\source.patch

rem Lua and interface
cd /d C:\Runewaker
git -c core.autocrlf=false apply --include="Resource/*" C:\path\to\updates\1.1\source.patch
```

Then copy `new-files\SourceCodeVS2019` into `C:\RunesOfMagicDev` and `new-files\Resource` into `C:\Runewaker`, and build the client, the zone server and Creator Søul as described in the [documentation](DOCUMENTATION.md). The zones, NPCs and quests themselves come from the installer: without them, the scripts for the new zones have nothing to work with.

## ⚠ Known problems

- Placements and boss fights: see the warning at the top.
- The update was tested on a copy of version 1.0: tables, files and all placed objects match the development server, and undo restores the old state. A complete new installation with update 1.1 on an empty PC was not tested yet.
- The World Editor in English was checked with a test program, not yet in the game. Some messages in the chat are still German.
- The new World Editor handles are built and tested offline, but not yet confirmed in the game.
- Zone 227 may not be reachable on foot. Zone 229 can only be crossed in one direction.
- Zones 179 and 180 are empty.
- Many portals are missing or invisible, for example zone 34 → Vale of Rites. How to add them: [portal guide](PORTALS.md).
- Most quests in zones 35 to 38 only appear after earlier quests of the main story. That is how the official game works.
- The tools in `Tools\DungeonFill` are working scripts with fixed folders, not finished programs.
