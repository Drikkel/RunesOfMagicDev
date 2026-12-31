<div align="center">

<img src="docs/logo.png" alt="Runes of Magic Dev" width="180">

# Runes of Magic Development Setup FFA

**A complete Runes of Magic private server development kit: one installer, modern DirectX 12 graphics, new gameplay, new tools and the full source code.**

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011%20x64-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](#-requirements)
[![Renderer](https://img.shields.io/badge/renderer-DirectX%2012-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](DOCUMENTATION.md#21-graphics-engine-directx-12)
[![Install](https://img.shields.io/badge/install-one%20click-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](#-install-in-three-steps)
[![Source](https://img.shields.io/badge/source-included-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](#-where-to-change-what)

[**⬇ Download**](../../releases/latest) · [**Install**](#-install-in-three-steps) · [**Features**](#-what-is-new) · [**Tools**](#-tools) · [**Code map**](#-where-to-change-what) · [**Full documentation**](DOCUMENTATION.md) · [**🆕 Update 1.2.1**](UPDATE.md)

</div>

---

> [!NOTE]
> **🆕 [Update 1.2.1](UPDATE.md) (31 December 2026):** no more secondary password when you unlock an item, the chat server starts reliably, GM teleports into instances land on the floor, Mirror World I and II have zone servers, and **Object Søul** gets choice lists instead of bare number fields, a split NPC list (enemies / NPCs) and the **[quest chain map](#-highlight-quest-chain-map)**. In ServerInstall: **Check for updates**.
>
> **[Update 1.2](UPDATE.md#update-12) (31 December 2026):** the installer now has an **updater**: **Check for updates** brings an installed setup to the newest version and keeps your own changes. Also fixes for German SQL Servers, the bag window, the login fields and dead targets, and a boss fight channel for GMs (`/bosslog`). **[Get version 1.2](UPDATE.md#-get-it)**.
>
> **[Update 1.1](UPDATE.md#update-11-work-in-progress) (work in progress, 26 December 2026):** new world zones and instances, object size and new handles in the World Editor, real HP in the tooltip, and the **[login scene creator](#-login-scene-creator-animated-camera-flight)** explained with pictures. The new zones, NPC placements, quests and boss fights are **not final**: placements are not perfect, portals are often missing ([how to add them](PORTALS.md)) and boss fights have to be finished by hand. 

## ✦ What this is

Runes of Magic Dev takes the public development release of Runes of Magic from 2020 and turns it into a working, modern development setup:

- **Everything in one package:** game client, all server processes, the eight game databases, the server monitor, the full C++ source of client, servers and engine, and all editors.
- **One installer does the setup.** It installs SQL Server, restores the databases, writes the configuration, creates your GM account and sets up the server service. It usually takes 30–60 minutes (most of it is the SQL Server install) and needs no manual steps.
- **A new engine backend.** The game runs on DirectX 12 with HDR, AMD FSR 3.1/4, real shadows, new water, 3D grass and a complete post-processing chain. It reaches about 250–310 FPS where the original reached 187.
- **New content and systems:** a new class, a new zone, shared weather with lightning, flying mounts, smoke flight and a 360-slot bag.
- **In-game creation tools:** design boss fights, create items live, record flight routes and edit the world from inside the game.
- **New editors:** Creator Søul (maps, models, rigging, dungeons), Object Søul (the whole game database), RuneForge (Blender add-on).

All of it is documented in one place: **[DOCUMENTATION.md](DOCUMENTATION.md)**. It covers setup, every feature and every option, and shows where each part lives in the code.

### 💛 Why I am sharing this

I built most of this together with AI. Along the way I learned a lot: about the engine, the servers, the database and how a game like this really works inside.

I am uploading it so that this work does not end on my PC. Use it, learn from it, change it and build on it. My wish is simple: **that Runes of Magic keeps living and keeps getting better.** If you fix something, add something or build a whole new world with it, then this project did what it was made for.

---

## ⚡ Install in three steps

> **1.** Download [**`ServerInstall.exe`**](../../releases/latest) from the latest release. It is the only file you need; it loads the game (about 21 GB) by itself.
>
> **2.** Start it and confirm the administrator prompt.
>
> **3.** Enter a game account name and password, then click **Install**.

```mermaid
flowchart LR
    A["📦 Check &amp; unpack<br/>game + source"] --> B["🧩 Runtimes<br/>VC++ · DirectX · .NET 8"]
    B --> C["🗄️ SQL Server<br/>2019 Express"]
    C --> D["💾 Restore<br/>8 databases"]
    D --> E["⚙️ Server config<br/>passwords · paths"]
    E --> F["👤 GM account"]
    F --> U["🆕 Update 1.1<br/>zones · quests · NPCs"]
    U --> G["🛡️ Controller<br/>service"]
    G --> H["🎮 Shortcuts<br/>ready to play"]
```

<table>
<tr>
<td width="50%" align="center">
<img src="docs/installer-unpack.png" alt="ServerInstall unpacking the game files" width="100%"><br>
<sub><b>1 · Game files</b>: every part is checked, then game and source are unpacked, with live progress</sub>
</td>
<td width="50%" align="center">
<img src="docs/installer-steps.png" alt="ServerInstall working through the setup steps" width="100%"><br>
<sub><b>2 · Setup</b>: runtimes, SQL Server, databases, configuration and account, one step after another</sub>
</td>
</tr>
</table>

| What gets installed | Where |
|---|---|
| Game client, servers, monitor, database backups | `C:\Runewaker` (you can change this on the first page, any folder works) |
| Source code, editors, tools, SQL scripts, documentation | `C:\RunesOfMagicDev` |

<p align="center">
<img src="docs/installed-folders.png" alt="The two folders after the installation: RunesOfMagicDev and Runewaker" width="480"><br>
<sub>After the install: two folders, everything in place.</sub>
</p>

**After the installer:** open **Radiant Arcana Monitor** from the desktop, click **Server starten**, wait about 10 seconds, start the client and log in. You are a GM with full rights.

<details>
<summary><b>Good to know about the installer</b></summary>

- **Version 1.0 or 1.1 is already installed?** Start the new exe and click **Check for updates**, see [Update 1.2](UPDATE.md#-get-it).
- **Update 1.1 is one tick on the settings page** (on by default). If it cannot be installed, for example without a connection to the patch server, the game still works and you can add it later.
- Every download part is checked (size and SHA-256) **before** anything is unpacked. If a part is broken, the installer names the file to download again.
- The database passwords are random and are written to `C:\Runewaker\Server\ServerInstall-Passwords.txt`. Keep that file private.
- If a step fails, fix the cause and click **Try again**. Finished steps are detected and skipped.
- If Windows needs a restart, the installer asks for it and continues by itself after the reboot.
- **Settings page:** project name (shown in the server list, the window title and the monitor), development or public server, LAN/internet play with automatic firewall rule. Under *Advanced* you can use an existing SQL Server.
- **SQL Server Management Studio** can be installed along with it (one tick on the settings page, off by default). You do not need it: **Object Søul** edits all game data. SSMS is for working with tables and SQL directly.
- **Any game folder works**, also one with spaces like `C:\Games\My Server`: the server paths of the controller follow the folder you choose.
- **Details** shows every command and its output live, including each action of the SQL Server setup, so you always see what is happening.
- **Unattended mode** for scripts: `ServerInstall.exe --unattended --account NAME --password PW [--ssms]`, with a small progress window that shows the percentage.
- **Check a package without installing:** `ServerInstall.exe --test-unpack C:\SomeTestFolder` unpacks into that folder and compares every file byte for byte. Nothing else on the PC is touched.
- Tested end to end on a fresh Windows 11 PC: install, all servers online, client in game.
- Full details: [Quick setup](DOCUMENTATION.md#quick-setup-serverinstallexe). Manual setup step by step: [Part 1](DOCUMENTATION.md#part-1--setup-guide).

</details>

### 🧯 Already have a Runes of Magic dev setup on this PC?

The installer finds it and asks on its first page:

| Choice | What happens |
|---|---|
| **Install next to it** (recommended) | The new setup gets **everything of its own**: game folder `C:\Runewaker-2`, developer folder `C:\RunesOfMagicDev-2`, its own SQL Server instance `ROMDEV2` on port **1633**, all game ports **+200**, its own controller service `RAServerController2` and its own monitor. **Both setups run at the same time.** Nothing of the existing setup is changed. |
| **Replace or update** | Uses the existing SQL Server, gives `romuser` and `UserEdit` new passwords and overwrites the files in the folders. Back up first (see below). |

<details>
<summary><b>Details of a side-by-side setup</b></summary>

- Each further setup adds another 200 to all ports (third setup: instance `ROMDEV3`, port 1833, `RAServerController3`, …).
- The monitor and the client of each setup talk only to their own servers. The desktop shortcuts carry the number of the setup.
- **Object Søul:** enter server `127.0.0.1,1633` in its connection settings for the second setup. The connection, login and port of the second setup are also in `C:\Runewaker-2\Server\ServerInstall-Passwords.txt`.
- **Limits:** Creator Søul "Test in game" and RuneForge "Add to game" always write to the standard setup's database. To build from the second source folder, swap it to `C:\RunesOfMagicDev` first (the build projects expect that path).
- Unattended: `ServerInstall.exe --unattended --account NAME --password PW --parallel`.
- Full description: [Two setups on one PC](DOCUMENTATION.md#two-setups-on-one-pc-side-by-side).

</details>

<details>
<summary><b>Before "Replace or update": back up</b></summary>

1. **Stop all servers** in the monitor and close the client, the editors and SQL Server Management Studio.
2. **Back up your databases:** in SSMS right-click each database → *Tasks* → *Back Up…* for `ROM_Account`, `ROM_World`, `ROM_World_BG`, `ROM_WorldLog`, `ROM_WorldLog_BG`, `ROM_GlobalDB`, `ROM_ImportDB` and `ObjectData`.
3. **Copy your developer folder** `C:\RunesOfMagicDev` and your game folder somewhere safe.
4. When the installer asks **"Replace the databases?"**, answer **No** to keep your data, or **Yes** for fresh databases.

Afterwards the new passwords are in `<game folder>\Server\ServerInstall-Passwords.txt`.

</details>

### 🖥 Requirements

| | |
|---|---|
| **System** | Windows 10 or 11, 64-bit, administrator rights |
| **Disk** | About 21 GB download, and about 37 GB free space for the install (game about 25 GB, developer folder about 11 GB). The installer shows the exact amount per drive before it starts |
| **Graphics** | A DirectX 12 GPU for the new effects. Older GPUs fall back to Direct3D 9 automatically |
| **Network** | Internet during setup (runtimes and SQL Server Express come from Microsoft) |
| **To build from source** | Visual Studio 2022 with C++ ([details](DOCUMENTATION.md#12-what-you-need-to-install)) |

---

## 🔥 What is new

### 🎨 Graphics engine: DirectX 12

The original engine was pure Direct3D 9. It now has its own **DirectX 12 backend** with a dedicated render thread, runtime shader translation of all original shaders, disk caches for shaders and pipelines, and no "device lost" any more.

| Feature | What you get | Docs |
|---|---|---|
| **DX12 renderer** | Render thread, 51 HLSL and 24 assembler shaders translated, fixed-function stages as shaders, automatic D3D9 fallback. About 250–310 FPS instead of 187 | [2.1.1](DOCUMENTATION.md#211-directx-12-renderer) |
| **Post-processing** | SSAO, filmic tone curve, time-of-day mood, height fog, aerial perspective, sun shafts, soft particles, TAA/FXAA, contrast-adaptive sharpening | [2.1.2](DOCUMENTATION.md#212-post-processing-chain) |
| **Colour grade** | Saturation, vibrance, contrast and brightness for the 3D world only. The UI stays untouched | [2.1.3](DOCUMENTATION.md#213-world-colour-grade) |
| **HDR** | FP16 world rendering and **real HDR output** (scRGB) on HDR monitors. The UI is composited separately at paper-white brightness | [2.1.4](DOCUMENTATION.md#214-hdr) |
| **AMD FSR 1 / 3.1 / 4** | Spatial or temporal upscaling with per-character motion vectors (no ghosting) and dynamic resolution driven by GPU time | [2.1.5](DOCUMENTATION.md#215-upscaling-amd-fsr-1-fsr-31-fsr-4-and-dynamic-resolution) |
| **Lighting & shadows** | Per-pixel lighting with relief and specular for terrain, buildings and characters. **New sun shadow maps** with a static shadow cache | [2.1.6](DOCUMENTATION.md#216-lighting-and-shadows) |
| **Enhanced water** | Screen-space reflections, refraction with depth absorption, sun glitter, ripples, shore foam | [2.1.7](DOCUMENTATION.md#217-enhanced-water) |
| **Sky, wind & foliage** | Sun disk with halo, back-lit clouds, swaying trees, fluttering and translucent leaves | [2.1.8](DOCUMENTATION.md#218-sky-wind-and-foliage) |
| **3D grass** | Real grass blades generated on the GPU in compute shaders. They bend in the wind, move aside for characters and get snow | [2.1.11](DOCUMENTATION.md#2111-3d-grass) |
| **View distance** | 4500 instead of 3000, objects visible up to 4× farther, smooth fade-in instead of pop-in | [2.1.9](DOCUMENTATION.md#219-view-distance-objects-animation-rate-camera-cursor) |
| **Frame limiter** | Evenly paced, 30–240 FPS, selectable in game and on the login screen | [2.1.10](DOCUMENTATION.md#2110-frame-limiter) |
| **HD textures** | HD override layer for world and interface textures, BC7 support. 666 HD world textures and 220 HD interface textures included | [2.1.12](DOCUMENTATION.md#2112-hd-textures) |
| **Performance** | Job system, Granny animation cache (310 ms down to 7 ms per 10 s), asynchronous texture binding | [2.1.13](DOCUMENTATION.md#2113-performance-work-engine-internals) |
| **Diagnostics** | Per-frame CSV log with CPU/GPU timings, hitch profiler with call stacks | [2.1.14](DOCUMENTATION.md#2114-measurement-and-diagnostics) |

> 💡 **Every graphics option can be changed in game** under *System → Advanced Graphics Settings*: about 100 controls with tooltips, most of them applied live ([2.5.10](DOCUMENTATION.md#2510-advanced-graphics-settings-tab)). All options live in `C:\Runewaker\Resource\RuneVisual.ini`.

> ✨ **Extend the HD layer yourself.** There is an automatic upscaling pipeline for whole zones, and a proven workflow for interface art with ChatGPT image generation, which gave the best results. See [Extending the HD layer](DOCUMENTATION.md#extending-the-hd-layer).

### 🌍 World, weather and loading

| Feature | What you get | Docs |
|---|---|---|
| **Shared map weather** | Clear, cloudy, rain, storm, snow and fog, driven by the server. **Every player sees the same weather and the same lightning strike at the same moment.** Rain stops at roofs, the ground gets wet and dries again, snow builds up and melts, footprints appear in snow, thunder is delayed by distance | [2.2.1](DOCUMENTATION.md#221-map-weather-shared-by-all-players) |
| **Seamless world** | **No loading screen at zone borders** on the same continent. The handoff takes about 62 ms | [2.2.2](DOCUMENTATION.md#222-seamless-world-no-loading-screen-at-zone-borders) |
| **Faster loading screens** | Teleports between continents in 1.4–2.2 s instead of 4.3–4.6 s, with a new full-screen loading design | [2.2.3](DOCUMENTATION.md#223-faster-loading-screens) |

### ⚔️ Gameplay and content

| Feature | What you get | Docs |
|---|---|---|
| **New class: Sealbreaker (Only install no Design to it u can make it all yourself)** | Dwarf-only class 12 with sigils as a special resource (up to 6), 144 skills and 120 elite keys combined with six other classes | [2.3.1](DOCUMENTATION.md#231-new-class-sealbreaker-siegelbrecher) |
| **New zone: Vitris (964)** | An empty map ready to build on, plus a step-by-step recipe for adding your own zones | [2.3.2](DOCUMENTATION.md#232-new-zone-vitris-964) |
| **Flying mounts** | Pegasus, hippogriffs, chimeras and more actually fly. **Space** takes off and climbs, **X** sinks. Any mount can be made to fly with one database bit | [2.3.5](DOCUMENTATION.md#235-flying-mounts) |
| **Smoke flight** | Hold Space to dissolve into black smoke and fly freely, in three visual styles. A GM switches it on per map | [2.3.6](DOCUMENTATION.md#236-smoke-flight-free-flight-as-black-smoke) |
| **Smoke travel** | Travel NPCs send players along recorded flight routes, across zone borders and without loading screens. Return routes are generated automatically | [2.3.7](DOCUMENTATION.md#237-smoke-travel-recorded-flight-routes) |
| **12-page bag** | 360 bag slots for every character, no renting | [2.3.4](DOCUMENTATION.md#234-backpack-with-12-pages-360-slots) |
| **Chronicle of the Zone** | An item that completes every open quest of the current zone through the normal quest code, with normal rewards | [2.3.3](DOCUMENTATION.md#233-chronicle-of-the-zone-quest-completion-item) |
| **Cooldown V2** | Cooldowns count in tenths of a second on server and client. No more "ready but unusable" skills | [2.3.8](DOCUMENTATION.md#238-cooldown-v2) |
| **Enemy values in tooltip** | Live PDEF, MDEF and crit chances of the mob you hover, straight from the server | [2.3.11](DOCUMENTATION.md#2311-enemy-combat-values-in-the-tooltip) |
| **New emote** | `/middlefinger`, with new finger bones on the human and dwarf skeletons and a full recipe for adding your own emotes | [2.3.9](DOCUMENTATION.md#239-new-emote-middle-finger) |
| **No second password** | Removed everywhere: login, item shop, mail, auction house, trade and more | [2.3.10](DOCUMENTATION.md#2310-second-password-removed) |

### 👑 GM features: build the game from inside the game

| Feature | What you get | Docs |
|---|---|---|
| **BossForge** | **A boss fight creator inside the game.** Click through triggers (HP %, timers, phases, deaths …), conditions and over 40 actions, test each step live, and save. The server writes and runs the Lua fight script and attaches it to the NPC. It can also read an existing boss and turn it into a blueprint | [2.4.7](DOCUMENTATION.md#247-bossforge-in-game-boss-fight-creator) |
| **Item Workshop** | Create new weapons and armour **live**: stats, runes, bonuses and rarity, including the new animated **Rainbow** rarity. No restart, no export | [2.4.5](DOCUMENTATION.md#245-item-workshop-create-new-items-live) |
| **World Editor** | A new GM panel: place and move objects, set waypoints and markers, control the weather, configure smoke flight, record travel routes | [2.4.8](DOCUMENTATION.md#248-world-editor-gm-panel) |
| **World map teleport** | Middle-click anywhere on the world map. You land on the topmost walkable surface, across zones and continents | [2.4.3](DOCUMENTATION.md#243-world-map-teleport) |
| **GM class with every skill** | The GM class can see and cast skills of **all classes** (catalog of up to 631 skills) | [2.4.2](DOCUMENTATION.md#242-gm-class-with-the-full-skill-catalog) |
| **GM weather** | `/gm ? weather storm 100 10 600`: storm for everyone, at full strength, with 10 s fade and 10 minutes duration | [2.4.4](DOCUMENTATION.md#244-gm-weather) |
| **New GM commands** | `weather`, `apparition`, `bossforge`, `smokeroute`, extended `GotoMapPos`, `GMMaxSkills` and more | [2.4.1](DOCUMENTATION.md#241-new-and-changed-gm-commands) |

### 🖼 User interface

| Feature | What you get | Docs |
|---|---|---|
| **Obsidian & Antique Gold** | A complete repaint of the interface in HD: a modern bag that shows all 360 slots at once, a new character window, and an item shop with three views and rotating 3D previews | [2.5.14](DOCUMENTATION.md#2514-obsidian--antique-gold-redesign) |
| **Interface Editor `/hud`** | Move, scale, fade or hide **37 HUD frames** with the mouse. Snap to grid, 4 account-wide profiles, survives resolution changes | [2.5.1](DOCUMENTATION.md#251-interface-editor-hud) |
| **8 action bars `/bars`** | Up to 20 buttons each, show on mouse-over or only in combat, and a **shape builder** for any layout (ring, cross, pyramid …) | [2.5.2](DOCUMENTATION.md#252-eight-action-bars-and-the-action-bar-editor-bars) |
| **Dev Monitor `/dev`** | Live performance graphs: FPS, 1 % lows, CPU/GPU times, VRAM, draw calls and 22 metrics in total | [2.5.5](DOCUMENTATION.md#255-dev-monitor-dev) |
| **Combat Log+ `/clog`** | A readable, colour-coded combat log with 11 categories, number formats, crit tags, and a new addon event | [2.5.6](DOCUMENTATION.md#256-combat-log-clog) |
| **Hot reload** | Edited interface images appear in game within 400 ms. Scripts reload on `/reloadui` | [2.5.7](DOCUMENTATION.md#257-interface-hot-reload) |
| **UISync** | Your interface layout follows your character to any PC | [2.5.8](DOCUMENTATION.md#258-interface-settings-follow-the-character-uisync) |
| **Bring to front** | The clicked window comes to the front. The original UI engine could not do this | [2.5.4](DOCUMENTATION.md#254-windows-come-to-the-front-when-clicked) |
| **Better tooltips** | Follow the cursor, show database IDs, and show enemy combat values | [2.5.12](DOCUMENTATION.md#2512-tooltip-improvements) |
| **Rainbow rarity** | New item quality 10 with an animated rainbow border and tooltip | [2.5.13](DOCUMENTATION.md#2513-rainbow-rarity-item-quality-10) |
| **Lua safety** | Error window with copy buttons, crash-proof SaveVariables, runaway-script watchdog | [2.5.15](DOCUMENTATION.md#2515-error-window-and-lua-safety) |
| **Display & login** | Borderless fullscreen, cursor scale, test login button, **custom login scene** made in Creator Søul | [2.5.11](DOCUMENTATION.md#2511-display-additions) · [2.5.16](DOCUMENTATION.md#2516-login-changes) |

<details>
<summary><b>All new slash commands at a glance</b></summary>

| Command | Opens |
|---|---|
| `/hud` · `/hud reset` | Interface Editor |
| `/bars` | Action Bar Editor |
| `/dev` | Dev Monitor |
| `/clog` | Combat Log+ |
| `/we` | World Editor (GM) |
| `/bossforge` | BossForge (GM) |
| `/itemworkshop` | Item Workshop (GameCreator) |
| `/gmcast <TargetID> <MagicID>` | Cast any catalog skill (GM class) |
| `/middlefinger` | Emote |

Server GM commands are typed as `/gm ? <command>`; `/gm ? help` lists them. After editing data: `/gm ? ReloadObj` and `/reloadobj` ([reload cycle](DOCUMENTATION.md#113-applying-data-changes-reload-cycle)). Full list: [4.1](DOCUMENTATION.md#41-client-slash-commands-new) and [2.4.1](DOCUMENTATION.md#241-new-and-changed-gm-commands).

</details>

---

## 🎬 Login scene creator: animated camera flight

Creator Søul includes a tool to build your **own animated login screen**. Take any game map, set camera points like keyframes in an animation program, put your character at the end, and export. The client then flies the camera through your scene after the login. No source code changes and no client build needed.

<p align="center"><img src="docs/login-scene-flight.gif" alt="Login camera flight: from a fallen golem up to a fortress gate and to the sitting character" width="448"><br><sub>A complete flight made with this tool: 19 keyframes, 11 seconds, character pose "Sit (ground)"</sub></p>

<p align="center"><img src="docs/login-scene-editor.png" alt="Login scene window next to the map with the numbered camera path" width="95%"><br><sub>The numbered blue points are the camera positions, the line is the flight path, the golden mark is the character</sub></p>

**How it plays in the game:** before the login the camera stands still on keyframe 1. After the login it flies through all keyframes and ends at the character.

### Step by step

1. Start Creator Søul and open **World > Game login scene…**
2. **Map:** click **Choose map…** and then **Open map**, or open a map yourself and click **Use current map**. The map must be inside the `Resource` folder.
3. **Camera flight:** fly to the first view with **WASD** and the right mouse button, then click **Add camera as keyframe**. Repeat this for every point of the flight.
4. Set the **duration** in seconds for each keyframe (0.1 to 30). Leave **Smooth curved flight** on for one continuous movement without stops.
5. **Character:** click **Place in view** and then the ground where it should stand. Drag the figure to move it, drag the arrow tip to turn it. Choose a **pose**.
6. Click **Final view on the character**. This adds the last keyframe, looking at the character from the front.
7. Click **Play flight** to check the result.
8. Click **Export to the game** and restart the client.

<p align="center"><img src="docs/login-scene-character.png" alt="Lower part of the window: keyframes, smooth flight, character position, facing, pose, preview and export" width="85%"><br><sub>Character, pose, preview and export in the lower part of the window</sub></p>

### All controls

| Control | What it does |
|---|---|
| **View** | Moves the editor camera to this keyframe |
| **Take camera** | Overwrites this keyframe with the current camera |
| **^ / v / x** | Moves the keyframe up or down, or deletes it |
| **Duration (s)** | Flight time from the previous keyframe to this one |
| **Spacing** | Distance between the camera and the point it looks at |
| **Straighten flight path** | Same views, but the camera flies straight from point to point. Use it when the camera swings around |
| **Smooth curved flight** | One curve through all points; it only slows down at the start and the end |
| **Smooth transitions** | Only without the curved flight: eases in and out at every keyframe |
| **Onto the ground / Face the camera** | Puts the character on the floor / turns it to the camera |
| **Pose** | Stand, sit (ground or chair), sleep, craft, dance, guitar, saxophone, tambourine, think, wave, salute, stretch |
| **Markers in the view** | Shows or hides the camera path and the character |
| **Load from the game** | Opens the scene the client uses now |
| **Built-in scene** | Switches your scene off. The file is renamed to `loginscene.ini.off` and the client shows its original scene again |

Everything is saved in one small text file: `Resource\wdb\login\loginscene.ini`. You can copy it as a backup or share it; the map it uses must exist on the other PC.

> [!TIP]
> **No models in the view?** Creator Søul reads loose files, but most models are packed in `Resource\fdb`. [`UnpackResources.py`](updates/1.1/new-files/SourceCodeVS2019/Tools/CreatorStudio40Standalone/UnpackResources.py) unpacks them into a separate folder (needs Python 3 and up to 30 GB). Copy `model`, `texture`, `motion` and `wdb` from the game folder over it, and select it with **File > Choose resource folder…** The export then goes into that folder, so copy `wdb\login\loginscene.ini` back into the game folder.

---

## 🛠 Tools

<table>
<tr>
<td width="50%" valign="top">

### 🗺 Creator Søul
**Map, model, rigging and dungeon editor.** It replaces the original Creator (C++17, Direct3D 11, Dear ImGui).

- Opens `.dsf` and streams whole `.wdb` worlds
- Terrain sculpting, texture painting, erosion
- Water: fill basins, **rivers that never flow uphill**, waterfalls
- **Area builder:** paint an area and get a forest, village or town with walls, built from real game models
- Procedural maps and **dungeon generator**
- Import of **~40 model formats** (FBX, glTF, OBJ, Blender …)
- **Auto-rig** for humans, dwarves and quadrupeds, then **"Test in game"** in one click
- **[Login scene creator](#-login-scene-creator-animated-camera-flight)** with camera flights

📖 [Documentation](DOCUMENTATION.md#31-creator-søul-map-model-and-npc-editor) · 📂 `SourceCodeVS2019\Tools\CreatorStudio40Standalone`

</td>
<td width="50%" valign="top">

### 🗄 Object Søul
**The game database editor.** It replaces the original ObjectEdit, and SQL is the only source of truth.

- Every edit is written, read back and verified (green or red in the console)
- All 31 tables with plain-language labels for every column
- **Skill guide** in 5 questions, readable skill conditions
- **In-game preview** of descriptions, 3D model thumbnails, animated effects
- **Quest chain map:** whole quest lines at a glance, one click opens a quest
- **Choice lists** instead of bare number fields, with the in-game names
- Balancing charts, "where do I get this?"
- Bulk edits, CSV import/export, change log with undo
- 24 languages with optional DeepL translation
- Export **byte-identical** to the original editor

📖 [Documentation](DOCUMENTATION.md#32-object-søul-game-database-editor) · 📂 `SourceCodeVS2019\Tools\ObjectSoul`

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 🐍 RuneForge
**Pure-Python asset library and Blender add-on.**

- Import game models (`.ros`) with skeleton and motions into Blender
- Export static models back into the game. All 21,200 game models round-trip byte-identically
- **Weapon forge:** 7 types, 8 themes (fire, ice, void …), glow maps
- **Template forge:** 2,273 weapon variants to re-theme
- **NPC tools:** reuse any creature's skeleton and animations with your own mesh
- "Add to game" registers items and NPCs directly

📖 [Documentation](DOCUMENTATION.md#33-runeforge-python-library-and-blender-add-on) · 📂 `SourceCodeVS2019\Tools\RuneForge`

</td>
<td width="50%" valign="top">

### 🖥 Server and pipeline tools
- **Radiant Arcana Monitor:** a modern server monitor that starts all zones in parallel, ready in about 10 s ([3.5](DOCUMENTATION.md#35-radiant-arcana-monitor-and-ra-server-controller))
- **RA Server Controller:** fixed stop and kill handling; servers also start from folders with spaces ([3.5](DOCUMENTATION.md#35-radiant-arcana-monitor-and-ra-server-controller))
- **HD texture pipeline:** Real-ESRGAN upscaling of whole zones, resumable, with before/after sheets ([3.4](DOCUMENTATION.md#34-hd-texture-pipeline))
- **ServerInstall:** the one-click installer and package builder ([Quick setup](DOCUMENTATION.md#quick-setup-serverinstallexe))
- Converters, FDB extractor, UI generator ([3.6](DOCUMENTATION.md#36-smaller-tools))

</td>
</tr>
</table>

---

## 📘 Tool guides

Every tool in detail: how it is installed and started, how it signs in, what each feature does and how it works, and step-by-step workflows. Click a ▸ line to open the long parts.

### 🗺 Creator Søul

Creator Søul is a standalone editor for maps, models, motions, rigging, NPC export, dungeons and the login scene. It replaces the original Creator. It is written in C++17 with Direct3D 11 and Dear ImGui, and it uses ufbx, Assimp 6.0.6 and the Granny SDK (built from source). It needs no .NET or DevExpress. It is for anyone who builds content for the server: terrain and villages, new zones, own dungeons, imported characters and the login screen.

**Where:** exe `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\CreatorStudio40Standalone\Dist\CreatorStudio40.exe` (developer folder) · source `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\CreatorStudio40Standalone\src`

#### Install and start

- `ServerInstall.exe` unpacks the developer folder to `C:\RunesOfMagicDev`. The prebuilt exe is part of it, in `...\CreatorStudio40Standalone\Dist`. The installer creates no shortcut for it.
- Start it with `Start.cmd` in `SourceCodeVS2019\Tools\CreatorStudio40Standalone`, or run `Dist\CreatorStudio40.exe` directly.
- It is one exe. The C++ runtime is linked statically, so no extra runtime is needed.
- **Requirements:** Windows 64-bit and a GPU with Direct3D 11. It prefers the high-performance GPU. If no hardware device can be created, it falls back to the WARP software renderer (slow).
- Optional: Blender (installed under `C:\Program Files\Blender Foundation`) for `.blend`, USD and Alembic import and as a fallback for other formats. Optional: `sqlcmd` and a local SQL Server for "Test in game" (see below).

**First start:**
1. The interface starts in German. Change it in **Settings… > interface language** (German, English, Turkish; no restart).
2. Choose the game folder: **File > Choose resource folder…** and select `C:\Runewaker\Resource`. Any folder inside it also works: the editor walks up until it finds a folder with `model` and `texture`.
3. Optionally set a map folder for DSF maps in **Settings…**. Click **Apply** to save the folders.
4. The asset browser now scans `.ros`/`.glb` models, terrain textures and skies, and renders thumbnails in the background.

**What it reads:**

| Path | Content |
|---|---|
| `C:\Runewaker\Resource` (`model`, `texture`, `motion`, `wdb`, `data`) | Game models, textures, skies, maps, client tables |
| `Resource\RuneDev.ini`, `[Locale] Language=` | Client language for "Test in game" (default `eneu`) |
| `%LOCALAPPDATA%\CreatorStudio40Standalone\` | `Settings.json`, `Resources.json` (resource and map folder), `Window.json`, `Layout.ini`, `Recovery.cstudio`, `Thumbnails.pack`, `Logs`, `Assets` (imported models), `Rigs`, `Worlds` (world working copies) |

The environment variable `CREATOR_SOUL_SETTINGS=<folder>` moves the whole data folder.

#### Sign-in and connection

**No sign-in needed.** Creator Søul works directly on files. It needs only the game `Resource` folder.

One exception: **Test in game** writes to the `ObjectData` database. It runs `sqlcmd.exe -E -S . -d ObjectData`, so it needs:
- `sqlcmd.exe` on `PATH` (installed with SQL Server),
- the SQL Server on the **default instance** of the same PC (`ServerInstall.exe` sets up this instance),
- a Windows account that may write to `ObjectData` (Windows authentication, no password is entered).

<p align="center"><img src="docs/creatorsoul-map-editor.png" alt="Creator Søul map editor" width="95%"><br><sub>Map editor: sculpt and paint terrain, place objects, layered textures</sub></p>

<table><tr>
<td width="50%"><img src="docs/creatorsoul-architecture.png" alt="Architecture: rooms, corridors, arches, caves and stairs carved from rock"><br><sub>Architecture: rooms, corridors, arches, caves and stairs carved from rock</sub></td>
<td width="50%"><img src="docs/creatorsoul-procedural-map.png" alt="Procedural map: a whole zone with mountains, build areas and paths"><br><sub>Procedural map: a whole zone with mountains, build areas and paths</sub></td>
</tr></table>

<p align="center"><img src="docs/creatorsoul-model-editor.png" alt="Creator Søul model editor" width="80%"><br><sub>Model editor: import, inspect and convert models (GLB, ROS, RAS motions)</sub></p>

#### Features

| Feature | What it does | How it works |
|---|---|---|
| Editor shell | Dockable Map, Model, Motion and Architecture editors with Hierarchy, Scene, Inspector, Project, Console, Animation and Actions panels | **Ctrl+K** opens a command palette with fuzzy search over commands, models and objects. Layout is stored in `Layout.ini` |
| Map files | Opens `.dsf`, `.cstudio` and `.wdb` | WDBs up to 16×16 chunks open directly. **Ctrl+S** writes a temp file, keeps a `.bak`, then replaces the file. Nothing is written if the client locks the file |
| World view | Streams a whole `.wdb` world | View distance 480–6000, model cache up to ¾ of RAM. **Edit region here** loads up to 4×4 chunks into a working copy; the original is untouched until you save |
| New map | Terrain map or cave dungeon | Name, grid and chunk size, map size, LOD, splat resolution, origin, start height; target DSF, WDB or project. Up to 4.2 million terrain points |
| Automatic world zone | Keeps new maps from being dark in game | When a map without zones is saved, a full-map zone with lighting, fog, sun and sky is added |
| Terrain | Sculpt and paint | Brushes: raise/lower, smooth, level, noise, masks, offset. Texture painting with game textures and 6 falloff curves. Droplet erosion over the whole map |
| Objects | Place and edit game models | Transform, duplicate, lock, align; replace or delete all instances in an area; per-instance animation clip; zone bits, detail class, "always visible", "locked", "event" |
| Zones, sky, water | Atmosphere and water | Per-time-of-day light, fog, sky, ambience and music. Skybox browser with built-in skies, 115 game skies and own DDS/PNG/JPG (2:1 images become 360° panoramas). Water: original tools plus **fill basin** (flood fill), **river** (path that never flows uphill, optional riverbed digging) and waterfalls with fog |
| Spawn points, paths | Editor metadata | Spawn points and a path graph |
| Procedural map | Generates a whole map | 8×8 to 32×32 chunks with border mountains, building plots, roads, passes and a reachability check. Reproducible from a seed |
| Area builder ("Build") | Fills a painted area | Styles: forest, rocks, village, town (optional wall with towers and gates), camp, flora. **Randomize again** rerolls the last build. Rules come from a survey of 71,483 objects in all 12 game worlds; only game models are used |
| [Login scene creator](#-login-scene-creator-animated-camera-flight) | Authors the animated login screen | Camera keyframes, character position, pose; writes `Resource\wdb\login\loginscene.ini`, which the client reads at start |
| Model import | Brings outside models in | FBX/OBJ via ufbx, glTF/GLB natively, about 40 more formats via Assimp (DAE, 3DS, STL, PLY, X, LWO, MS3D, MD2/MD3/MD5, OFF, 3MF, AC, ASE, X3D …), `.blend`/USD/Alembic via Blender run hidden in the background. Assimp failures retry through Blender. Result is stored as GLB in `Assets` |
| Export ROS to game | Static model into the game | Writes `model\custom_models\<name>\<name>.ros` and textures to `texture\custom_models\<name>\` |
| ROS → GLB | Game model to Blender | Menu or command line `--convert-ros` (with optional skeleton and animation) |
| Motion editor | Animation clips | RAS clips, timeline, scrubbing, clip order |
| Auto-rig | Skins a static model to a game skeleton | 6 steps. Profiles: human (game skeleton, 19 points plus optional fingertips, spine, shoulders), craftsman/dwarf, quadruped (hellhound skeleton with paws, jaw, tail, optional flame points). Weights by heat diffusion ("Bone Heat") with seam separation. Game motions are retargeted as rotations only, so bone lengths stay the model's |
| Save as game NPC | Writes a playable character | ROS hierarchy, ACT, motions (30 fps) and DXT1/DXT5 textures with mips. Only folders with the marker `creator_soul_npc.json` are overwritten |
| Test in game | Makes the NPC spawnable | Fills a free ImageObjectDB (570001–589999) and NPCObjectDB (100001–109999) row from a template in one SQL transaction, sets the name in all languages, then patches `imageobject.db`, `npcobject.db` and `string_<language>.db` in `Resource\data` |
| Own dungeons | Generated or drawn caves | Generator: 2–24 organic rock rooms with tunnels and branching (seed, roughness, size variation). Floor plan editor: rooms and corridors on a grid with floor/ceiling heights, reachability and step-height warnings |
| Architecture | CSG buildings | Subtractive (room, corridor, arch, vault), additive (block, pillar, stairs, ramp) and organic (cave, tunnel, stalagmite) bodies. Game textures applied by face direction |
| Export | Other formats | `.cstudio`, DSF, new WDB, GLB, OBJ, PNG minimap |

<details><summary>Auto-rig details</summary>

- Steps: **Model and body type → Check joint points → Rig and view animations → Polish (optional) → Save as game NPC → Test in game**.
- Points are suggested automatically. Symmetry; front, side and top views.
- Detail bones: fingers (with thumb detection), cloth chains (skirt, robe, coat), face (jaw, brows).
- Transfer weights from file rigs with Mixamo, Rigify, Unreal, VRoid or Biped bone names.
- Part marking: weapons, rigid head/torso, cape, robe, jaw, tail.
- Weight painting with add, subtract, smooth and solid brushes, mirroring and test poses. Strokes are stored and replayed on every rig.
- NPC names may contain only lowercase letters, digits and `_` (they become file names). Names of game templates and existing game folders are refused.

</details>

<details><summary>Camera and shortcuts</summary>

- Camera: WASD/arrows, Q/E or PgUp/PgDn for height, right mouse rotates, middle mouse pans, Shift = faster.
- Tools: V/G/R/T (select/move/rotate/scale), F focus, F6 copy camera position, Ctrl+O/S open/save, Ctrl+Z/Y undo/redo, Ctrl+I import, Esc cancels placement. F1 shows all shortcuts.
- Settings: camera speed, view distance, "QWER and fly with right mouse" controls, anti-aliasing (off/2×/4×/8×), vertical sync, model cache size.
- Debug mode: if the exe name contains "debug", input and UI state are logged and **F8** saves a marker with a screenshot.

</details>

#### Step by step

<details><summary>1. Open a game world and sculpt terrain</summary>

1. **File > View entire WDB world…** and pick a `.wdb` from `Resource\wdb`.
2. Fly to the place you want to change, then click **Edit region here** (up to 4×4 chunks).
3. Pick a terrain brush (raise/lower, smooth, level, noise …) and paint. Use texture painting for the ground.
4. Save. The original file is only replaced on save (temp file, `.bak`, replace). Close the game client first.

</details>

<details><summary>2. Build a village with the area builder</summary>

1. Open or create a map. Make sure the resource folder is set, otherwise no models are loaded.
2. **World > Build forest, rocks, village or city…**
3. Paint the area on the terrain and choose the style (for example village, or town with a wall).
4. Click **Build**. Not happy? Click **Randomize again** to reroll the last build.
5. Adjust single objects with the transform tools, then save.

</details>

<details><summary>3. Import a model, auto-rig it and test it in game</summary>

1. **Ctrl+I** or drag the file into the window. Set target height or scale, up axis and origin.
2. Open the **Animation** tab. Step 1: choose the body type (human, craftsman/dwarf, quadruped).
3. Step 2: check the suggested joint points and correct them by clicking into the model.
4. Step 3: click **Rig** and look at the game motions on the model. Step 4 (optional): detail bones, part marking, weight painting.
5. Step 5: enter a name and click **Save as game NPC**. Humans and dwarves go to `model\character\npc\<name>\`, quadrupeds to `model\character\creature\<name>\` (plus `motion\…` and `texture\…`).
6. Step 6: **Test in game**. Check ACT path, name and size (10–1000 %), click once. In game run `/gm ? ReloadObj` and `/reloadobj` (or restart server and client), then `/gm ? CreateObj <id>` with the NPC ID shown.

A second click with the same ACT file updates name and size of the same rows instead of taking new IDs.

</details>

<details><summary>4. Edit the login scene</summary>

See the full guide with pictures: [Login scene creator](#-login-scene-creator-animated-camera-flight).

</details>

<details><summary>5. Create an own dungeon</summary>

1. **Object > Create custom dungeon…** (generator) or **Object > Draw dungeon floor plan…** (grid editor).
2. Set rooms, seed, roughness and size variation, or draw rooms and corridors with floor and ceiling heights.
3. Paint textures, then export. Output: `Dungeon.dsf`, `Dungeon.cstudio`, models and textures in `dungeon_generated\<ID>`, `wdb\dungeon\dgn_studio_<ID>.wdb` and collision.
4. Demos: `Dist\Dungeons\Hoehlenlabyrinth_Demo` and `Dist\Dungeons\Steingruft_Demo`. Command line: `--generate-dungeon <dir> --rooms N --seed S --roughness r --variation v`.

</details>

#### Files it writes

- Maps: the opened `.dsf`/`.wdb` (with `.bak`), `.cstudio` projects, DSF/WDB/GLB/OBJ/PNG exports.
- `Resource\wdb\login\loginscene.ini` (login scene).
- `Resource\model\custom_models\<name>\` and `Resource\texture\custom_models\<name>\` (static models).
- `Resource\model|motion|texture\character\npc|creature\<name>\` with `creator_soul_npc.json` (game NPCs).
- `Resource\data\imageobject.db`, `npcobject.db`, `string_<language>.db` and rows in `ObjectData` (Test in game).
- Dungeon output in `dungeon_generated\<ID>` and `wdb\dungeon\dgn_studio_<ID>.wdb`.
- Everything else (settings, recovery, imported models, rigs, logs, thumbnails, world working copies) in `%LOCALAPPDATA%\CreatorStudio40Standalone`.

#### Tips and troubleshooting

- **Empty asset browser / "no models loaded":** the resource folder is not set. Use **File > Choose resource folder…**.
- **Save to WDB or Test in game fails:** the client keeps the files locked. Close the game client and try again.
- **"sqlcmd.exe not found":** install the SQL Server command-line tools and make sure `sqlcmd` is on `PATH`.
- **Test in game fails with a database error:** SQL Server must run as the default instance on this PC and your Windows account must have write access to `ObjectData`.
- **`.blend`/USD/Alembic import fails:** install Blender into `C:\Program Files\Blender Foundation`; the newest version found there is used.
- **New map is dark in game:** save it once in Creator Søul so the automatic full-map zone is added. For a complete new zone see [2.3.2](DOCUMENTATION.md#232-new-zone-vitris-964).
- **Try something without touching your settings:** start it with `CREATOR_SOUL_SETTINGS` pointing to an empty folder.
- **Not written natively:** navigation meshes, doodads and decals. Generated dungeons have no navigation or instance registration.
- **Build it yourself:** VS 2022 C++, Windows SDK, the "C++ CMake tools for Windows" component and `vswhere` on `PATH`, then `powershell -File Build.ps1`. Build Creator Søul before rebuilding ModelThumbs for Object Søul.

📖 Full reference: [3.1 Creator Søul](DOCUMENTATION.md#31-creator-søul-map-model-and-npc-editor) · [Login changes](DOCUMENTATION.md#2516-login-changes) · [Building from source](DOCUMENTATION.md#112-building-from-source) · [Reload cycle](DOCUMENTATION.md#113-applying-data-changes-reload-cycle) · [Database IDs](DOCUMENTATION.md#44-database-ids-used-by-the-extensions) · [Configuration files](DOCUMENTATION.md#45-configuration-files) · [Environment variables](DOCUMENTATION.md#46-environment-variables-and-command-line) · [Known issues](DOCUMENTATION.md#known-issues-and-limitations)

---

### 🗄 Object Søul

Object Søul is the game database editor. It replaces the original ObjectEdit. It edits all game data in the SQL database `ObjectData`: items, weapons, armour, skills, effects, NPCs, quests, loot lists, shops, texts and more (31 object tables plus 48 game tables). It is written in C++ with Direct3D 11 and Dear ImGui.

**SQL is the only source of truth.** Every edit is written to the database at once, read back and checked. Each write prints a console line: green = saved and checked, red = failed. One click is one SQL transaction. The game itself does not read SQL: you export the data into the game's `.db` files and reload them on the server and in the client.

**Where:** program `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\ObjectSoul\Dist\ObjectSoul.exe` (start with `Start.cmd` in `Tools\ObjectSoul`) · exports to `C:\Runewaker\Resource\data` · original editor `C:\RunesOfMagicDev\Tools\ObjectEdit`

> The interface is in German. Menu and button names below are given in German with an English translation.

#### Install and start

Object Søul ships ready to run; no installer is needed.

1. Make sure SQL Server is running and the database `ObjectData` exists. `ServerInstall.exe` does both.
2. Install the **Microsoft ODBC Driver 17 for SQL Server** if it is missing. Object Søul connects only through this driver.
3. Start `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\ObjectSoul\Start.cmd` (or `Dist\ObjectSoul.exe` directly).
4. Sign in (next section).

<details><summary>Command line and building from source</summary>

| Option | Effect |
|---|---|
| `--server <server>` | SQL Server to use, for example `127.0.0.1,1633`. Overrides the saved connection |
| `--database <name>` | Database to use (default `ObjectData`) |
| `--export <folder> --login <account>:<password>` | Export all tables and texts without a window. Admin accounts only. Report in `<folder>\ExportReport.txt` |

`Start.cmd` passes all options on to the exe.

Build: run `powershell -File Build.ps1` in `SourceCodeVS2019\Tools\ObjectSoul`. Needs Visual Studio 2022 C++, the Windows SDK and ODBC Driver 17. The export layer is compiled against the original ObjectEdit sources in `SourceCodeVS2005\Tools\ObjectEdit\ObjDataEdit\ObjDataEdit`. The 3D preview helper `ModelThumbs.exe` (`tools\ModelThumbs\Build.ps1`) links object files from the Creator Søul build, so build Creator Søul first.

</details>

#### Sign-in and connection

There are two steps: first the **SQL connection**, then the **editor account**.

**1. SQL connection.** If the connection fails, the start screen shows the error and a box **Verbindung** (connection):

| Field | What to enter |
|---|---|
| **Server** | `127.0.0.1,1433` (default). Format is `address,port`. A named instance (`SERVER\INSTANCE`) also works |
| **Datenbank** (database) | `ObjectData` |
| **SQL-Benutzer** (SQL user) | Leave empty for **Windows login**. Or enter `UserEdit` for **SQL login** |
| **SQL-Passwort** (SQL password) | Only for SQL login: the `UserEdit` line in `<game folder>\Server\ServerInstall-Passwords.txt` |

- **Windows login** works if your Windows account has access to SQL Server (for example the account that installed it).
- **SQL login `UserEdit`** always works after `ServerInstall.exe`. The installer creates it with a random 20-character password and writes it to `Server\ServerInstall-Passwords.txt` (for example `C:\Runewaker\Server\ServerInstall-Passwords.txt`). Keep this file private.
- Click **Verbinden und merken** (connect and remember). The connection is saved in `%LOCALAPPDATA%\ObjectSoul\Connection.txt`; the SQL password is encrypted with Windows DPAPI (only your Windows user on this PC can read it).
- **Standard (lokal)** fills in the defaults again (`127.0.0.1,1433`, `ObjectData`, Windows login).
- **SQL Server on another port:** enter that port after the comma. Example for a second setup installed side by side whose SQL Server listens on 1633: Server `127.0.0.1,1633`. Each setup has its own `ServerInstall-Passwords.txt`; use the `UserEdit` password of that setup. You can also start with `Start.cmd --server 127.0.0.1,1633`.

**2. Editor account.** When the connection works, the screen asks for **Konto** (account) and **Passwort**.

- These are editor accounts from the table `ObjectData.AccountDB`, the same accounts the original ObjectEdit uses. They are not game accounts and not SQL logins.
- The shipped ObjectEdit settings (`Tools\ObjectEdit\ObjectDataEdit.ini`, lines `Account=` and `Password=`) name the account it signs in with.
- Rights are set per data type: write, read only, or hidden. An account with `Admin = yes` can do everything, including export and account management.
- **Angemeldet bleiben** (stay signed in) stores account and password encrypted (DPAPI) in `%LOCALAPPDATA%\ObjectSoul\Login.dat`. The next start signs in automatically. Unticking it and signing in again deletes the file.
- Admins manage accounts under **Datei → Konten und Rechte** (File → accounts and rights). Changes apply at the account's next sign-in.

<p align="center"><img src="docs/objectsoul-skill-editor.png" alt="Object Søul skill editor" width="90%"><br><sub>Skill editor: every field has a plain-language explanation, help panel on the right, every SQL write logged in the console</sub></p>

<table><tr>
<td width="50%"><img src="docs/objectsoul-skill-guide.png" alt="Skill guide: build a skill step by step"><br><sub>Skill guide: build a skill step by step</sub></td>
<td width="50%"><img src="docs/objectsoul-weapon.png" alt="Weapons: link effects on use or on attack"><br><sub>Weapons: link effects on use or on attack</sub></td>
</tr></table>

#### ⭐ Highlight: quest chain map

<p align="center"><img src="docs/objectsoul-quest-chain.png" alt="Object Søul quest chain map" width="100%"><br><sub>Quest chain of "Deputy Captain Heffner is Looking for You": three quests before it, then the six class lines with their challenges and follow-ups (32 quests)</sub></p>

Open any quest and choose the tab **Inhalt & Verlauf** (content & history). The map shows the whole quest line around it:

- **Left:** the quests it requires, up to three steps back. **Right:** the quests that require it or follow it, up to three steps forward.
- **Gold box:** the open quest. Each box shows name, level and ID. **Click a box** to open that quest; the map moves along with it.
- **Blue line:** this quest is offered automatically after the one before is done. **Grey line:** it is only required.
- Up to six quests per column are drawn; "+3 weitere" (3 more) shows how many branch off beyond that.
- **Folge-Quest anlegen** (create follow-up quest) copies the quest as a new one that requires it and is shown next, so a chain grows with one click.
- The map reads the conditions straight from SQL. After you change a condition, it updates itself (or click **Kette neu laden**, reload chain).

#### Features

| Feature | What it does | How it works |
|---|---|---|
| Object browser | Categories (31 tables), object list with search by name or ID, object panel, help, console | Simple view with four task tabs; **Alle Details anzeigen** shows every field. Every column has a German label and explanation |
| Field editing | Edit any value with choice lists instead of bare numbers (stat types, classes, races, factions, title tabs with the in-game names, NPC courage and escape, quest conditions …) and clickable ID links | Index over about 165,000 objects; back button; chance fields shown as 0–100 % |
| Skill guide | Builds or changes a skill in 5 questions: target, effect, link, condition and chance, check and save | Saved atomically with conflict detection; one Ctrl+Z undoes all of it |
| Effect editor | All effect sections in plain text: values, duration, damage/heal, states, transform/mount, summon and more | Writes the effect row in `ObjectData`; summary is generated from the fields |
| Skill conditions | All 51 condition types in plain text, 3 groups × 4 effect slots | Explains the server rule "first passing slot per group wins"; checks the server never implemented are marked red |
| Link assistants | Link an effect to a skill; give an item an "effect on use/attack" | Creates the needed trigger skill |
| New skill assistant | Class, learn list, template, slot, icon, description | **Bearbeiten → Neuer Skill für eine Klasse** |
| Texts and preview | In-game preview of descriptions with resolved placeholders and a skill-level slider | Text colours via category tags `<KXXX>`, resolved by the client |
| Description generator | Up to 3 English variants (factual, atmospheric, compact) and quest texts | For all 31 object types, built from the object's data |
| Translations | 24 language columns with statistics and per-language export | Optional DeepL proposals with your own API key; placeholders protected; review list |
| Create, copy, delete | New objects, copies (optionally with effect copies), delete or reset | **Wo benutzt?** (where used) before deleting; deleted rows stay in the change log and can be restored |
| Undo and history | Ctrl+Z / Ctrl+Y over whole actions; change log with per-entry reset | A field changed elsewhere in the meantime is reported, not overwritten |
| Search and bulk edit | Global search (Ctrl+F), filters, bulk set/add/multiply/replace, CSV export and import | Preview before writing; CSV import shows a diff first |
| Game tables | 48 tables (races, experience, guild …) | **Prüfen** compares with `Resource\data`; **Geänderte übernehmen** writes only what differs |
| Lua check | Syntax check of all server and client Lua with the game's Lua 5.1 | Problem list: syntax errors, duplicates, missing functions |
| Quests | [Quest chain map](#-highlight-quest-chain-map), givers, conditions as the server checks them | Preview of the four quest windows; **Folge-Quest anlegen** creates a follow-up quest |
| Balancing | Chart of two fields, median, outliers, compare up to 8 objects | Also "Woher bekommt man das?" (drop sources) |
| Previews | Icons, 3D model thumbnails, animated effect previews | `ModelThumbs.exe` renders models (paperdoll, weapons in hand) |
| Other tools | Loot list editor (100 slots), NPC tools (positions, money formula), folder tree, system texts | Loot: distribute evenly, merge duplicates, trim to 100 % |
| Export | Writes all tables and texts (`string_<lang>.db/.lua`, `loginstring`) | Byte-identical to the original editor; compares first and preselects what changed; backup before replace |

#### Step by step

<details><summary>1. Change an item's stats and see it in game</summary>

1. Pick the category (for example weapons) and search the item by name or ID.
2. Change the value. The console shows a green line when it is saved and checked.
3. **Export → Spieldateien exportieren …** (export game files). Changed tables are preselected. The target is `C:\Runewaker\Resource\data`.
4. Click **Exportieren**. The old files are backed up to `%LOCALAPPDATA%\ObjectSoul\Backups\<time>` first.
5. In game: `/gm ? ReloadObj` (server) and `/reloadobj` (client). `ReloadObj` reloads only the zone your character is in.

</details>

<details><summary>2. Create a new NPC</summary>

1. Open the category **Gegner (Monster)** for an enemy or **NPCs (friedlich)** for a peaceful NPC. Both are the same NPC table, split by faction; changing **Fraktion** (faction) moves an entry to the other list.
2. Click **+ Neu** for an empty NPC, or select an existing NPC and click **Kopieren** to take over its values (choose **alle Felder** or single fields).
3. Set name, level, model and values. ID fields are clickable links to the referenced object.
4. Export (step 1 above) and reload.
5. Spawn it in game with `/gm ? CreateObj <id>`.

</details>

<details><summary>3. Edit a skill with the skill guide</summary>

1. Open the skill and click **Skill-Guide starten …**.
2. Answer the 5 questions: target, effect, link, condition and chance, check and save.
3. Use **Weitere Wirkung verbinden** to link another effect, **Beschreibung erzeugen** to write the description, then **Fertig**.
4. All writes are one transaction. If someone changed the skill meanwhile, the guide reports a conflict.
5. Export and reload. One Ctrl+Z undoes the whole guide.

</details>

<details><summary>4. Translate texts</summary>

1. **Ansicht → Übersetzungen (alle Sprachen) …** (translations, all languages).
2. Pick source and target language. The statistics show what is missing.
3. Edit texts by hand, or request DeepL proposals (own API key, sent only on click). Check the review list before accepting.
4. Export the language from the same window.

</details>

<details><summary>5. Bulk edit via CSV</summary>

1. Filter or search the object list so it shows only the objects you want.
2. **Ansicht → Massenänderung & CSV …** (bulk change and CSV).
3. Either set/add/multiply/replace a field on all of them (**Vorschau** first), or export chosen fields to CSV.
4. Edit the CSV (semicolon-separated), import it and click **Prüfen**. A diff shows every change before anything is written.
5. Every row goes through the change log and can be reverted.

</details>

<details><summary>6. Undo a change</summary>

1. **Bearbeiten → Rückgängig** or Ctrl+Z undoes the last action, even on another object. Ctrl+Y redoes it.
2. For older changes: **Bearbeiten → Änderungsprotokoll …** (change log). Each entry can be reset; deleted objects can be restored.
3. Export and reload again so the game sees the old values.

</details>

#### The original ObjectEdit

`C:\RunesOfMagicDev\Tools\ObjectEdit\ObjDataEdit.exe` is the original editor, kept as a fallback. Its settings are in `ObjectDataEdit.ini`: data path, database `ObjectData`, the editor account, and the SQL login `UserEdit`. `ServerInstall.exe` writes the new `UserEdit` password into this file. It needs .NET Framework 3.5/4.x. The bundled `DevExpress.XtraTreeList.v6.2.dll` carries a 2-byte fix.

How the two relate:
- Both edit the same `ObjectData` database and use the same accounts from `AccountDB`.
- Both export the same `.db` files; Object Søul's export is byte-identical to the original (4 weapons differ by 1 damage point because of float rounding).
- Object Søul's export check finds changes no matter where they were made: Object Søul, ObjectEdit or plain SQL.
- Do not edit the same object in both at once. There is no record locking.

#### Files it writes, Tips and troubleshooting

<details><summary>Files</summary>

| Path | Content |
|---|---|
| `C:\Runewaker\Resource\data\*.db`, `string_eneu.db/.lua`, `loginstring_eneu.lua` | Exported game data (only on export) |
| `%LOCALAPPDATA%\ObjectSoul\Connection.txt` | Server, database, SQL user, SQL password (encrypted) |
| `%LOCALAPPDATA%\ObjectSoul\Login.dat` | Saved editor sign-in (encrypted, only with "stay signed in") |
| `%LOCALAPPDATA%\ObjectSoul\DeepL.dat` | DeepL API key (encrypted), if set |
| `%LOCALAPPDATA%\ObjectSoul\Backups\<time>\` | Game files before each export, text backups |
| `%LOCALAPPDATA%\ObjectSoul\Layout.ini` | Window layout |
| `Documents\ObjectSoul\` | CSV exports |
| `ObjectData` tables | All edits, plus the change log |

</details>

<details><summary>Tips and troubleshooting</summary>

| Problem | Check |
|---|---|
| "Keine Verbindung" (no connection) | SQL Server service running? TCP/IP on the port enabled? Server field `127.0.0.1,1433`? ODBC Driver 17 installed? |
| Windows login refused | Your Windows account has no SQL access. Use SQL login `UserEdit` with the password from `Server\ServerInstall-Passwords.txt` |
| "Konto oder Passwort falsch" | The editor account (from `AccountDB`) is wrong, not the SQL login. The message is the same for unknown accounts and wrong passwords |
| A category is missing | Your account has no right for that data type. An admin sets it in **Konten und Rechte** |
| Change not visible in game | Export first, then `/gm ? ReloadObj` and `/reloadobj`. `ReloadObj` affects only your current zone; texts may need a new login |
| Wrong values after export | Restore the files from `%LOCALAPPDATA%\ObjectSoul\Backups\<time>` or undo in the change log and export again |

- Back up the database with SQL Server before large changes. Object Søul has no database backup or restore.
- Not supported yet: paperdoll colour tinting and animated NPC previews.

</details>

📖 More in the documentation: [Object Søul](DOCUMENTATION.md#32-object-søul-game-database-editor) · [Applying data changes (reload cycle)](DOCUMENTATION.md#113-applying-data-changes-reload-cycle) · [GM rights and commands](DOCUMENTATION.md#110-gm-rights) · [Quick setup: ServerInstall.exe](DOCUMENTATION.md#quick-setup-serverinstallexe) · [SQL Server setup](DOCUMENTATION.md#13-sql-server-setup) · [Smaller tools (ObjectEdit)](DOCUMENTATION.md#36-smaller-tools) · [Building from source](DOCUMENTATION.md#112-building-from-source)

---

### 🐍 RuneForge

RuneForge reads and writes Runes of Magic assets in pure Python. A Blender add-on puts it to work: import `.ros` models with skeleton, textures and motions; export static models back; build new weapons and NPCs; and add them to the game database. Static models round-trip byte-identically. This was checked on all 21,200 static game models.

**Where:** `SourceCodeVS2019\Tools\RuneForge` in the developer folder (`runeforge\` library, `blender_addon\`, `cli\`, `tools\`, `tests\`).

<details>
<summary><b>Install and start</b></summary>

#### Install and start

Requirements:
- **Blender 5.2**. Its bundled Python 3.13 and numpy are all RuneForge needs. You do not need a separate Python.
- The game folder `C:\Runewaker` with its `Resource` folder.
- For "add to game" only: SQL Server with the `ObjectData` database and `sqlcmd.exe` (SQL Server command-line tools) on `PATH`.

Install the add-on:
1. Run `install_addon.ps1` from the RuneForge folder in PowerShell. It creates a junction from `blender_addon` to `%APPDATA%\Blender Foundation\Blender\5.2\scripts\addons\runeforge_blender`. For another Blender version, pass `-BlenderVersion <x.y>`.
2. Start Blender. Open **Edit > Preferences > Add-ons** and enable **"RuneForge (Runes of Magic)"**.
3. In the add-on preferences, set **Resource-Ordner** (Resource folder). The default is `C:\Runewaker\Resource`.

Because the add-on is linked, not copied, code changes in the project apply after **Reload Scripts** or a Blender restart. If the target folder already exists as a normal folder, the script stops and changes nothing.

</details>

<details>
<summary><b>Sign-in and connection</b></summary>

#### Sign-in and connection

- Import, export and the forges need no sign-in. They only read and write the Resource folder.
- "Ins Spiel übernehmen", "Im Spiel anlegen" and the **Im Spiel** list use the database. RuneForge calls `sqlcmd -E` (Windows authentication) against `tcp:127.0.0.1,1433`, database `ObjectData`. Your Windows account needs rights on that database.
- The same step patches the exported tables (`*object.db`) in `Resource\data`, which client and server both read.

</details>

<details>
<summary><b>Features</b></summary>

#### Features

| Feature | What it does | How it works |
|---|---|---|
| ROS import | File > Import > **Runes of Magic (.ros)**: model, hierarchy with skeleton and link points, textures, optional motions (none, idle/walk/run, all) | Pure-Python ROS, DDS (DXT1/3/5, uncompressed) and Granny GR2 readers; converts game axes to Blender space |
| Motion import | File > Import > **Runes of Magic Motion (.ras)**: one Blender action per motion | Reads the Granny animations in `.ras` files |
| ROS export | File > Export > **Runes of Magic (.ros)**: static model to `model\custom\<name>` and textures to `texture\custom\<name>` | ROS writer plus DDS encoder (DXT1/5 with mips). Folders that belong to others are never overwritten |
| Waffen-Generator (weapon generator) | Puts the head of one game weapon on the hilt of another, with recolour and seed | Combines existing game meshes and textures |
| Waffen-Schmiede (weapon forge) | Builds new weapons: 7 types, 8 themes (fire, ice, nature, arcane, holy, dragon, blood, void), 7 guard/head shapes; wildness, ornament, glow, cut-outs, size, seed | Procedural geometry and paint; writes glow and gloss maps and a glowing ACT |
| Vorlagen-Schmiede (template forge) | Thumbnail grid of 2,273 game weapon variants; load one and re-theme it | Re-themes the original texture with automatic glow and gloss; "Als neue Waffe exportieren" saves it as a new weapon |
| NPC | Loads any NPC or creature as a template. Attach your own mesh (Ctrl+P, automatic weights) or repaint it. "Variante würfeln" rolls a seeded recolour and size | "Als NPC exportieren" keeps the template's skeleton and animations |
| Add to game | "Ins Spiel übernehmen" / "Im Spiel anlegen" register the new item or NPC | SQL in one transaction, then each `*object.db` is patched, read back and swapped in |
| Im Spiel (in game) | Lists everything RuneForge added, with ready-to-copy GM commands | Reads rows marked `RuneForge` in `WeaponObjectDB` and `NPCObjectDB` |
| Command line | Scan and round-trip checks without Blender | `cli\scan_ros.py`, `cli\roundtrip_ros.py` |

</details>

<details>
<summary><b>Step by step</b></summary>

#### Step by step

**A. Look at a game model in Blender**
1. File > Import > Runes of Magic (.ros).
2. Pick a `.ros` file below `Resource\model`. Choose which motions to load.
3. The model appears with skeleton and textures. Play the actions in the Action Editor.

**B. Forge a new weapon and put it in the game**
1. Press N in the 3D view and open the **RuneForge** tab.
2. In **Waffen-Schmiede**, choose type, theme and shape. Change the settings and the seed until you like it.
3. Export with **Im Spiel anlegen** switched on.
4. In game, run `/gm ? ReloadObj`, then `/reloadobj`, then `/gm ? Give <id>`. The **Im Spiel** panel shows the ready command.

**C. Make a new NPC from a template**
1. In the **NPC** panel, load an NPC or creature template.
2. Parent your mesh to the skeleton with Ctrl+P (automatic weights), or repaint the template. Use **Variante würfeln** for quick variants.
3. **Als NPC exportieren** with **Im Spiel anlegen** on.
4. In game: `/gm ? ReloadObj`, `/reloadobj`, `/gm ? CreateObj <id>`.

**D. Build the template catalogue thumbnails** (needed once for the Vorlagen-Schmiede grid)
```bat
blender --background --factory-startup --python tools\render_thumbnails.py -- C:\Runewaker\Resource <catalog folder> [limit]
```
The add-on looks in `out\catalog` inside the RuneForge folder. Existing thumbnails are skipped.

</details>

<details>
<summary><b>Files it writes, tips and troubleshooting</b></summary>

#### Files it writes

- `Resource\model\custom\<name>\` and `Resource\texture\custom\<name>\`: exported models, ACT files and DDS textures.
- `Resource\data\*object.db`: patched only by "add to game".
- `ObjectData` database: new rows in `WeaponObjectDB` / `NPCObjectDB`, marked with `RuneForge` as last-modify account.
- `out\catalog\` in the RuneForge folder: weapon catalogue (`weapons.json`) and `thumbs\`.

#### Tips and troubleshooting

- **"sqlcmd.exe nicht gefunden"**: install the SQL Server command-line tools and add them to `PATH`.
- **The add-on is missing in Blender**: check that the junction exists under `...\Blender\5.2\scripts\addons\runeforge_blender`. Re-run `install_addon.ps1`.
- **New object not visible in game**: run the reload sequence (`/gm ? ReloadObj`, `/reloadobj`) before `Give` / `CreateObj`.
- Tests: `python tests\test_core.py` (no Blender). The `tests\blender_*_check.py` scripts run headless in Blender.
- Test content shipped in the database: weapon 214843, NPC 109993, image 589900.

</details>

📖 [RuneForge reference](DOCUMENTATION.md#33-runeforge-python-library-and-blender-add-on) · [Applying data changes](DOCUMENTATION.md#113-applying-data-changes-reload-cycle) · [Code map: tools](DOCUMENTATION.md#tools)

---

### 🖼 HD texture pipeline

The HD pipeline makes higher-resolution copies of game textures with Real-ESRGAN. It never changes the original files. Results go to the HD override layer `Resource\hd\<same path>.dds`, which the client reads first when `[Textures] HD=1`. Delete a file there and the original is back. Whole-game and per-zone runs store progress per file, so they can be stopped and resumed.

**Where:** `Tools\TextureUpscale` (`RuTexUpscale.exe`, `Start-HD-All.cmd`, PowerShell scripts), `Tools\RealESRGAN\bin` (`realesrgan-ncnn-vulkan.exe` and models), `SourceCodeVS2019\Tools\RuneForge\tools\hd_textures` and `cli\hd_full.py` (whole-game job), all in the developer folder.

<details>
<summary><b>Install and start</b></summary>

#### Install and start

Requirements:
- A Vulkan-capable GPU for Real-ESRGAN. The ncnn-Vulkan build and models are included.
- Close the game client before installing textures.
- Whole-game run (`Start-HD-All.cmd`): Blender 5.2 in its default folder. The script uses its bundled Python (`C:\Program Files\Blender Foundation\Blender 5.2\5.2\python\bin\python.exe`).
- Whole-game run: `RuTexHDFull.exe` in `Tools\TextureUpscale\HDFull`. It is not prebuilt. Build it once with `tools\hd_textures\Build-Full.cmd` (Visual Studio 2022 and DirectXTex; see troubleshooting).

Start:
- Whole game or chosen folders: `Tools\TextureUpscale\Start-HD-All.cmd`.
- One folder into a staging area: `Upscale-Textures.ps1 -Folder <path below Resource>`.
- Quick test: `Test-Upscale.cmd` upscales the first 20 Wailing Mountains terrain textures 4x into `Staging`. The game is not changed.

</details>

<details>
<summary><b>Sign-in and connection</b></summary>

#### Sign-in and connection

No sign-in needed. The tools read and write the game folder `C:\Runewaker\Resource` (default `-Resource` parameter). No database is used.

</details>

<details>
<summary><b>Features</b></summary>

#### Features

| Feature | What it does | How it works |
|---|---|---|
| `RuTexUpscale.exe export` | `export <in.dds> <rgb.png> <alpha.png>`: top mip as colour and alpha PNGs | DDS decode |
| `RuTexUpscale.exe pack` | `pack <orig.dds> <rgb.png> <alpha.png\|-> <out.dds> <w> <h> [wrap]`: back to DDS | Keeps the original block format, matches the mean colour, regenerates mips; `wrap` for tiling terrain |
| `Upscale-Textures.ps1` | Upscales a folder (`-Folder`) or a file list (`-ListFile`) into `Staging` | Export, Real-ESRGAN (`realesrgan-x4plus` or `realesrgan-x4plus-anime`), pack. `-Scale 2\|4`, `-MaxSize 2048`, `-SkipFrom 1024`, `-Limit`. Skips textures an earlier install already upscaled |
| `Install-Textures.ps1` | Copies `Staging` into the game | Backs up every replaced file to `C:\Runewaker\_TextureBackups\Upscale_<time>`; new files go to `added.txt`. `-Restore <backup folder>` undoes it. Refuses while the client runs |
| `Compare-Textures.ps1` | Before/after sheets | Left: original, smoothly enlarged. Right: upscaled. Below: 4x zoom of the centre. Output in `Compare\` |
| `Start-HD-All.cmd` | Menu: whole game, choose folders, resume last selection, status, rescan | Calls `cli\hd_full.py`. Job state in SQLite, one receipt per file with hashes; atomic writes, so a crash never leaves a half-written DDS |
| Texture classes | Colour textures get Real-ESRGAN. UI textures are enlarged faithfully without AI. Normal, gloss and mask maps are only interpolated | Classified by folder, file name and, for normal maps, by colour |

</details>

<details>
<summary><b>Step by step</b></summary>

#### Step by step

**A. Upscale one zone (automatic)**
1. Close the client.
2. Run `Tools\TextureUpscale\Start-HD-All.cmd` and pick **[2]** (choose folders).
3. Select the zone folders, e.g. `texture\element\<zone>` and the matching `model\` folders. Start.
4. Output goes straight to `Resource\hd\…`. Start the client with `[Textures] HD=1` in `Resource\RuneVisual.ini` and check the zone.

**B. Resume an interrupted run**
1. Ctrl+C pauses a run.
2. Start `Start-HD-All.cmd` again and pick **[3]** (resume last selection). Finished textures are not computed again.

**C. Staging workflow for one folder**
1. `Upscale-Textures.ps1 -Folder texture\tile\<zone> -Scale 4 -Limit 20` (test with a limit first).
2. `Compare-Textures.ps1 -Files <relative path>.dds` and look at the sheets in `Compare\`.
3. Close the client, then run `Install-Textures.ps1`.
4. To undo: `Install-Textures.ps1 -Restore Upscale_<time>`.

</details>

<details>
<summary><b>Files it writes, tips and troubleshooting</b></summary>

#### Files it writes

- `Resource\hd\…`: HD overrides from the whole-game run.
- `Tools\TextureUpscale\HDFull\`: job state (`jobs.sqlite3`, `receipts\`), `progress.log`, `coverage.csv`, `last-selection.json`, `last-tool.log`.
- `Tools\TextureUpscale\Work\` and `Staging\`: temporary PNGs and staged DDS files from `Upscale-Textures.ps1`.
- `C:\Runewaker\_TextureBackups\Upscale_<time>\`: originals replaced by `Install-Textures.ps1`.

#### Tips and troubleshooting

- Do one zone at a time and check it in game before the next.
- Keep the maximum at 2048 px. Larger files cost VRAM without visible gain.
- `Start-HD-All.ps1` stops with "Build-Full.cmd must be run once before generation" when `RuTexHDFull.exe` is missing.
- `Build-Full.cmd`, `Build.cmd` and `Build_new.cmd` reference a DirectXTex copy that is not included. Use the prebuilt `RuTexUpscale.exe` for the staging scripts.
- A failed texture stops the run and is logged in `progress.log`. The same start command resumes.
- Interface overrides need the `RUHD` size marker or the game ignores them. See the docs link below.
- Shipped HD content covers only the Logar / Wailing Mountains area and part of the interface.

</details>

📖 [HD texture pipeline](DOCUMENTATION.md#34-hd-texture-pipeline) · [HD textures in the engine](DOCUMENTATION.md#2112-hd-textures) · [Extending the HD layer](DOCUMENTATION.md#extending-the-hd-layer) · [Known issues](DOCUMENTATION.md#known-issues-and-limitations)

---

### 🧰 Smaller tools

Helpers for setup, interface generation, database editing and asset conversion. Paths are relative to the developer folder `C:\RunesOfMagicDev`, unless they start with `C:\Runewaker`. None of them needs a sign-in. ServerInstall and the original ObjectEdit work with the local SQL Server.

**Where:** `Tools\` (prebuilt original tools) and `SourceCodeVS2019\Tools\` (sources of the new and converter tools).

<details>
<summary><b>Tool table</b></summary>

| Tool | Purpose | How to run | Input / Output |
|---|---|---|---|
| **ServerInstall** | One-click game and server setup; also builds the game package | `C:\Runewaker\ServerInstall.exe` (wizard). Pack: `ServerInstall.exe --pack SOURCE OUTDIR [--volume-mb 4000]`. Source: `SourceCodeVS2019\Tools\ServerInstall` (C#, .NET Framework 4.8, build with `Build.ps1`) | In: `Game.001…` + `Game.manifest`. Out: game folder, databases, services. Pack log: `OUTDIR\pack.log` |
| **PasswordEncode** | Encodes the SQL `romuser` password for the server config | Start `Tools\PasswordEncode.exe`, enter the password, copy the result | Out: encoded string for the five password fields in `Server\Global.ini` and `ServerBG\Global.ini` |
| **UiGen** | Generates the Advanced Graphics settings tab | `powershell -File Tools\UiGen\Build-AdvancedGraphicsXml.ps1` | In: item list `SYS_AdvGfx_Items` in `Resource\interface\worldxml\sys_advancedgraphics.lua`. Out: `sys_advancedgraphics.xml` and `sys_advancedgraphics_layout.lua` |
| **ObjectEdit (original)** | Original game database editor, kept as a fallback | `Tools\ObjectEdit\ObjDataEdit.exe` | Edits the game database. `DevExpress.XtraTreeList.v6.2.dll` carries a 2-byte fix |
| **RunewakerFDBExtract** | Extracts one file from an FDB archive, with automatic decompression | `RunewakerFDBExtract.exe model.fdb needle out.ros report.txt` (prebuilt in `SourceCodeVS2019\Tools\RunewakerFDBExtract\bin`) | In: FDB and a search string. Out: extracted file and a key report |
| **RunewakerOBJ2ROS / ROS2OBJ** | OBJ ↔ static ROS | Source only. Build with toolset v142 | In/Out: `.obj` ↔ `.ros` |
| **RunewakerNPC\*** (Skeleton, Mesh, Converter, Complete, Combine, ACTBuilder) | Early NPC pipeline: skeleton, skinned mesh, animation and ACT builders | `SourceCodeVS2019\Tools\RunewakerNPC*\x64\Release\*.exe` | Replaced by Creator Søul and RuneForge; kept for reference |
| **FDBEditorRepacker** | Original FDB editor and repacker (for the official 32-bit FDBs) | `Tools\FDBEditorRepacker\dbEditor_English.exe`, `FdbRepack.exe` | Use it to pack or repack FDBs only, not to extract |
| **RWPackageConverter** | Extracts FDBs | `Tools\RWPackageConverter\PackageConv.exe` | In: FDB. Out: extracted files |

Notes:
- `RunewakerNPCACTBuilder` and `RunewakerROS2OBJ` projects are named `RunewakerNPCMesh.vcxproj`. OBJ2ROS and ROS2OBJ have no prebuilt exe.
- The original patch chain (`1_IspaniaPatchMaker.exe`, `2_IncrementVersion.exe`, `3_SelfExtract.exe`) and `MapServer` (needed by the original Creator) are also in `Tools\`. `README.txt` describes them.

</details>

📖 [Smaller tools](DOCUMENTATION.md#36-smaller-tools) · [Quick setup: ServerInstall](DOCUMENTATION.md#quick-setup-serverinstallexe) · [Database password](DOCUMENTATION.md#151-database-password) · [Known issues](DOCUMENTATION.md#known-issues-and-limitations)

---

## 🖥️ Server tools

Three tools set up and run the server cluster: **ServerInstall** installs everything, the **RA Server Controller** service starts and stops the server processes, and the **Radiant Arcana Monitor** is the window you use to control them.

### 📦 ServerInstall

One exe that installs the game, the developer folder and a complete, working server. You start it, confirm the administrator prompt, enter a game account and wait. It does by itself what the manual setup guide describes step by step.

**Where:** [latest release](../../releases/latest) (`ServerInstall.exe`; it loads the game parts `Game.001`, `Game.002`, … from [release v1.0](../../releases/tag/v1.0) by itself). After the install a copy is at `C:\Runewaker\ServerInstall.exe`. Source: `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\ServerInstall` (C#, .NET Framework 4.8, build with `Build.ps1`).

#### Install and start

1. Download `ServerInstall.exe`. If you want to install without loading the game again, put `Game.manifest` and all `Game.0xx` files of [release v1.0](../../releases/tag/v1.0) next to it.
2. Start `ServerInstall.exe` and confirm the administrator prompt.
3. Choose the install folder (default `C:\Runewaker`). You need about 37 GB free, plus about 22 GB for the download and 4 GB for update 1.1: about 25 GB for the game and about 11 GB for the developer folder `C:\RunesOfMagicDev`. The page shows the space needed on each drive.
4. Fill in the settings page and click through. The download folder is not needed afterwards.

Started from inside an existing game folder (`C:\Runewaker\ServerInstall.exe`), it skips unpacking and begins with "Check system".

#### Sign-in and connection

- **Administrator rights** are required (checked in "Check system").
- **SQL Server:** by default it uses your Windows login. Under "Advanced" you can give an SQL administrator login instead (`--sql-user` / `--sql-password`).
- It creates the SQL logins `romuser` (game servers) and `UserEdit` (original ObjectEdit) with random 20-character passwords. They are written to **`<game folder>\Server\ServerInstall-Passwords.txt`**, including the `sa` password if SQL Express was installed. Keep this file private. Passwords never appear in the log.
- SQL Server is set to SQL Server and Windows authentication, TCP/IP on fixed port 1433.
- Your game account gets **GM level 13** (GameCreator) in both worlds.

#### Features

| Feature | What it does | How it works |
|---|---|---|
| Game files | Unpacks game and developer folder | Checks free space, size and SHA-256 of every volume, then unpacks. Skipped if `Setup\package.id` shows this package is already unpacked |
| Check system | Stops early on a bad system | Windows 10/11 64-bit, admin rights, complete game folder, no servers from this folder running, 6 GB free on the system drive, database backups found |
| Runtimes | Installs what is missing | Visual C++ 2015–2022 x64 and x86, DirectX End-User Runtime, .NET 8 Desktop Runtime; silent downloads from Microsoft |
| SQL Server | Provides a database server | Uses SQL Server 2019 or newer if present (default instance first), else installs **SQL Server 2019 Express** silently |
| Game databases | Restores all 8 databases | Runs `SQL\scripts\Setup-Extended-Databases.sql` (embedded in the exe). Asks whether to replace or keep existing databases |
| Server configuration | Makes the servers able to log in | Writes the encoded password, paths and project name into `Server\Global.ini` and `ServerBG\Global.ini`, then tests the login with the ODBC driver "SQL Server", as the servers do |
| Game account | Creates your login | Creates the account (or sets a new password) and sets GM level 13 |
| Update 1.1 | Adds the new zones, quests, characters, items and our changes | On by default. Reads the official content from the patch server, makes a backup and writes files and database in one go. "Choose content …" on the first page does the same for single parts, with undo |
| Controller service | Installs the RA Server Controller | Installs the service, or re-installs it if it points to another folder, and starts it. Rewrites the server paths in `RAServerController.xml` and `.ini` to the chosen folder |
| SSMS (optional) | Installs SQL Server Management Studio 22 | Only if ticked (1–2 GB download). A failure is only a warning |
| Firewall and shortcuts | Opens ports, adds icons | Optional firewall rule for the client ports; desktop shortcuts "*Project name* Server Monitor" and "*Project name*" (client) |
| Retry | Recovers from a failed step | Fix the cause and click "Try again"; finished work is detected and skipped. Downloads are tried 4 times |

<details><summary>Settings page fields</summary>

| Field | Meaning |
|---|---|
| Project name | Shown in the server list, the game window title, the Server Monitor groups (battleground cluster: "… BG", server list entry "… PvP") and the shortcut names. Default: Runes of Magic Dev |
| Account name / password | Your game login. 3–30 letters, digits or `_`; password 4–30 characters |
| Server type | **Development:** `GMCommand = 1`, every player gets full GM rights. **Public server:** `GMCommand = 0`, only your account is GM |
| Allow other players | Writes the address into `ServerListIP_Outside`, `SwitchIP_Outside`, `ProxyIP_Outside` and opens the client ports in the firewall |
| Update 1.1 | On by default: new zones, quests, characters and items (about 1 GB) |
| SQL Server Management Studio | Off by default. Not needed for game data (Object Søul edits it) |
| Advanced | SQL instance or "install SQL Server 2019 Express", SQL admin login, backup folder, what to do with existing databases |

</details>

#### Step by step

1. **Normal install:** start the exe from the package folder → choose the folder → enter project name and account → "Development" → wait → open the "Server Monitor" shortcut and start the servers (see the monitor below).
2. **Unattended install:**
   `ServerInstall.exe --unattended --account NAME --password PW [--name "PROJECT"] [--public] [--network IP] [--no-shortcuts] [--no-content] [--source OFFICIAL_GAME_FOLDER] [--ssms] [--replace-databases|--keep-databases] [--instance NAME|new] [--sql-user U --sql-password P] [--backups DIR] [--lang en|de]`
   In package mode add `--root DIR` (game folder), `--dev-root DIR` (developer folder; keep the default `C:\RunesOfMagicDev`, the projects expect it) and `--package DIR`. A small progress window closes 5 s after the end; `--quiet` shows no window. Exit codes: 0 done, 1 failed, 2 bad arguments, 3010 restart needed. Without `--replace-databases`, existing databases are kept.
3. **Test a package without installing:**
   `ServerInstall.exe --test-unpack TARGET --package DIR [--game-source C:\Runewaker] [--dev-source C:\RunesOfMagicDev]` checks the volumes, unpacks into `TARGET\Runewaker` and `TARGET\RunesOfMagicDev` and compares every file byte for byte. It installs nothing, refuses a TARGET that already holds these folders and writes `TARGET\PackageTest.log`. Private files in the package (password files, logs, caches, `*.pdb`) make it fail.
4. **Self-test:** `ServerInstall.exe --selftest` changes nothing and writes `ServerInstall-selftest.txt` (includes a pack, verify and unpack round trip in the temp folder).
5. **Build a package:**
   `ServerInstall.exe --pack C:\Runewaker OUTDIR --volume-mb 1900 --add C:\RunesOfMagicDev\SQL\databases_extended=Setup\Databases --add C:\RunesOfMagicDev=@dev --exclude-file C:\RunesOfMagicDev\SourceCodeVS2019\Tools\ServerInstall\package-excludes.txt`
   writes `Game.001…` and `Game.manifest`; then copy `ServerInstall.exe` next to them. 1900 MB volumes stay under GitHub's 2 GB release-file limit. The archive is a normal ZIP cut into slices (`copy /b Game.001+Game.002+… Game.zip`).

#### Files it writes, Tips and troubleshooting

<details><summary>Files, tips and troubleshooting</summary>

- Log: `<game folder>\ServerInstall.log`. The "Details" box shows every command and its output live, including Microsoft's SQL setup log.
- Passwords: `<game folder>\Server\ServerInstall-Passwords.txt`. `Tools\ObjectEdit\ObjectDataEdit.ini` gets the new `UserEdit` password.
- Pack progress: `OUTDIR\pack.log`. Delete it before sharing.
- A pending Windows restart before the SQL install: the installer asks for a restart and continues by itself afterwards (`--resume`).
- Offline install: put the installers in `<game folder>\Setup\Redist` with the download file names (`SQLEXPR_x64_ENU.exe` for SQL Express).
- Backups are searched in `Setup\Databases` next to the exe, then in `C:\RunesOfMagicDev\SQL\databases_extended`.
- The game folder may contain spaces; the controller starts every server with its path in quotes.
- `package-excludes.txt`: one pattern per line, `#` comments, `@dev\` prefix for the developer folder, a trailing `\` excludes a folder. Keep build patterns narrow: `*.obj` alone would also remove Wavefront 3D models.

</details>

📖 [Quick setup: ServerInstall.exe](DOCUMENTATION.md#quick-setup-serverinstallexe) · [Smaller tools](DOCUMENTATION.md#36-smaller-tools) · [GM rights](DOCUMENTATION.md#110-gm-rights)

### 📊 Radiant Arcana Monitor

A WPF control panel for the server cluster. It shows every service and zone server in groups, starts and stops them (in parallel where possible), and shows a live console and an event list. It does not start servers itself: it sends commands to the RA Server Controller service.

**Where:** `C:\Runewaker\RadiantArcanaMonitor\RadiantArcanaMonitor.exe`, desktop shortcut "*Project name* Server Monitor". Source: `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\RadiantArcanaMonitorSoul` (.NET 8 WPF, version 2.0.0). The UI text is German.

#### Install and start

- Installed by ServerInstall. Needs the .NET 8 Desktop Runtime.
- Build by hand: `dotnet publish -c Release -r win-x64 --self-contained false` in `Tools\RadiantArcanaMonitorSoul`, then copy the output to `C:\Runewaker\RadiantArcanaMonitor`.
- Double-click the exe. It connects to the controller by itself and retries every 2 seconds.

#### Sign-in and connection

No sign-in needed. The monitor connects to the RA Server Controller on `127.0.0.1:36579`. It takes the controller path and the server folder from the game folder it is installed in. If the controller is not reachable, the banner "Keine Verbindung zum RA Server Controller" appears with a **Controller starten** button.

<p align="center"><img src="docs/monitor-overview.png" alt="Radiant Arcana Monitor" width="90%"><br><sub>All 203 servers in 11 groups; start a group with one click, live console and events on the right</sub></p>

#### Features

| Feature | What it does | How it works |
|---|---|---|
| **Server starten** | Starts the core of the main cluster | Starts the group "Service": Account, ServerList, Switch, the other world services and Zone 1 |
| Parallel fast start | Brings the cluster up quickly | Account → ServerList → Switch one after another, then all other services and zones at once. Services that miss the parallel wave get a classic, ordered second try |
| **Alles stoppen** | Stops everything cleanly | Asks first (shows players online). Zones stop first, all at once, then the services in reverse order. Anything still running after 90 s is force-killed |
| Groups | Controls one group at a time | Group list from `RegionName` / `GroupName` in the controller xml, with "Gruppe starten", "Gruppe stoppen" and restart. Starting zones also starts the region's missing services |
| Per-server buttons | Start, Neu starten, Stoppen | The stop button turns into **Zwangsbeenden** (force kill) when a server cannot take an exit command |
| Filters and search | Finds servers fast | Alle / Online / Offline / Probleme; search by name, group or zone ID |
| Live console | Shows a server's output | Select a server; its console streams in the detail pane. Type a command and press Enter to send it to that server |
| Events (EREIGNISSE) | Logs what happened | Online/offline changes, crashes, "antwortet nicht", lost connections, start times |
| Status bar | Shows load | Online count, problems, players, system CPU and RAM, per-server PID, CPU and RAM |
| Config neu laden | Picks up list changes | Makes the controller read `RAServerController.xml` again |
| Logs | Opens today's logs | Opens `Server\Log\<year>\<MM-dd>` |
| No global lock | Lets actions overlap | Every button depends only on the servers it acts on; a stop always works, also during a start |

#### Step by step

1. **Start a playable server:** open the monitor → wait for "Controller verbunden" → **Server starten** → select the group "Zones" → "Gruppe starten" for the zones you need.
2. **Seamless zone borders:** walking across a border without a loading screen needs the neighbouring zone server running. Start all zones of a continent.
3. **Restart one zone after a `Zone.exe` update:** select the zone → **Neu starten**.
4. **After adding a zone to the xml:** click **Config neu laden**, then start the new zone.
5. **Shut down:** **Alles stoppen** → OK. Players are saved.

#### Files it writes, Tips and troubleshooting

- Settings: `%APPDATA%\RadiantArcanaMonitor\settings.json`. `ParallelStart=false` restores the old one-by-one start.
- The battleground cluster (`ServerBG`, group names "… BG") is optional; it is only needed for battlegrounds.
- The original **RA Server Monitor** (`C:\Runewaker\RA Server Monitor`) still works too.
- "Keine Verbindung zum RA Server Controller": check that the service is installed and running (`services.msc`).

📖 [Start the servers](DOCUMENTATION.md#17-start-the-servers) · [Monitor and controller](DOCUMENTATION.md#35-radiant-arcana-monitor-and-ra-server-controller) · [Troubleshooting](DOCUMENTATION.md#114-troubleshooting)

### ⚙️ RA Server Controller

A Windows service that starts, watches and stops the server processes (Account, ServerList, Switch, Proxy, Master, PlayerCenter, DataCenter, Partition, Chat and the zones). The monitor programs talk to it; it has no window of its own.

**Where:** `C:\Runewaker\RA Server Controller\RAServerController.exe`, service name `RAServerController` (shown as "RA Server Controller" in `services.msc`). Source: `C:\RunesOfMagicDev\SourceCodeVS2019\Server\ServerController` (C++, v142 + MFC).

#### Install and start

1. ServerInstall installs and starts the service. By hand: run **`install.bat`** in the controller folder (it asks for admin rights and calls `RAServerController.exe -install`).
2. Start the service in `services.msc`, or let the monitor start it.
3. `uninstall.bat` (`RAServerController.exe -install -u`) removes the service.

#### Sign-in and connection

- No sign-in needed. Installing or removing the service needs **administrator rights**.
- Port **36579** (`127.0.0.1`): the monitor programs connect here.
- Port **36580**: the game servers it starts report back here.
- It does not use SQL itself; the servers read their database login from `Global.ini`.

#### Features

| Feature | What it does | How it works |
|---|---|---|
| Server list | Knows what can be started | Reads `RAServerController.xml`: per entry `RegionName`, `GroupName`, `ServerName`, `ExePath`, `CmdLine`, `Disabled`. Writes `RAServerController.ini` (UTF-16) from it |
| Start / stop | Runs the processes | Starts each exe with its ini; a stop sends exit commands and force-kills after 60 s |
| Late exit | Stops servers that were still starting | Exit commands are re-sent when a server registers while stopping |
| Forced terminate | Ends stuck processes | Also works for processes that were started before the controller (attached) |
| Monitoring | Feeds the monitor | Status, CPU, memory, player census, console output and crash events |

#### Step by step

1. **Add a zone:** create `Zone_<id>.ini` in the server folder → append an entry **at the end** of `RAServerController.xml` (monitors address servers by list position) → **Config neu laden** in the monitor.
2. **Disable a server:** set `<Member Name="Disabled">true</Member>` in its entry → reload the config.
3. **Move the game folder:** run ServerInstall from the new folder; it re-points the service and rewrites the paths in the xml and ini.

#### Files it writes, Tips and troubleshooting

- `Config.ini` (`[BOOT]`): debug levels and log output (`DebugOutputFile = "Config.log"`, `DebugOutputField = "Log"`). Logs go to the `Log\` folder.
- Keep `RegionName` different for the main cluster ("Runes of Magic Dev") and the BG cluster ("Runes of Magic Dev BG"); the monitor groups and starts per region.
- Servers stop right after start with database errors: check SQL Mixed Mode, TCP 1433 and the encoded password in **both** `Global.ini` files.

📖 [Install the controller service](DOCUMENTATION.md#16-install-the-server-controller-service) · [Server list for the controller](DOCUMENTATION.md#153-server-list-for-the-controller) · [Monitor and controller](DOCUMENTATION.md#35-radiant-arcana-monitor-and-ra-server-controller)

### 🎮 In-game tools

These tools run inside the game client (`C:\Runewaker\Resource\Client.exe`). Nothing extra has to be installed: they ship as interface files. BossForge and the World Editor are in the addon `Resource\interface\addons\WorldEditor`; Dev Monitor and Combat Log+ are the addons `DevMonitor` and `CombatLogPlus`; the Interface and Action Bar Editors are part of the main interface (`Resource\interface\worldxml`). Settings are saved in the client's `SaveVariables.lua` files.

#### 🛡️ GM command basics

- Server GM commands are typed as **`/gm ? <Command> <Parameters>`**. `/gm ? help` lists them; `%t_id` stands for the current target.
- **GM level:** with `GMCommand = 1` in `Server\Global.ini` (development) every character has level 13 (GameCreator). On a public server (`GMCommand = 0`) set `ROM_World.dbo.RoleData_Account.ManageLv` per account (9 GameVisitor … 13 GameCreator). Some features also need the **GM class** on the character.
- **Reload cycle** after changes:

| Change | Command |
|---|---|
| Objects, skills, items, strings (after export from Object Søul) | `/gm ? ReloadObj` (server, only your current zone process) and `/reloadobj` (client) |
| Server Lua (`Resource\LuaScript`) | `/gm ? ReloadPlot` |
| Client Lua (`Resource\cliluascript`) | `/ReloadCliScript` |
| Interface XML/Lua | `/reloadui` (images reload live) |

📖 [GM rights](DOCUMENTATION.md#110-gm-rights) · [New GM commands](DOCUMENTATION.md#241-new-and-changed-gm-commands) · [Reload cycle](DOCUMENTATION.md#113-applying-data-changes-reload-cycle) · [Client slash commands](DOCUMENTATION.md#41-client-slash-commands-new)

### 🐉 BossForge

An in-game boss tactics editor. You build a fight from triggers, conditions, actions and targets; the server turns it into a Lua fight script and attaches it to the NPC. It is built from the patterns of 20 original boss scripts.

**Where:** `/bossforge`, or World Editor → Details → "Boss fight …". Files: `Resource\interface\addons\WorldEditor\BossForge*.lua`.

#### Install and start

Ships with the client. Type `/bossforge` (again to close).

#### Sign-in and connection

GM rights needed. The server command `bossforge` needs GameMaster. The step tester uses `/gm ? pcall`, which needs **GameCreator** (13). The zone server of the boss must be running.

#### Features

| Feature | What it does | How it works |
|---|---|---|
| Guide pages | Leads through a fight | Choose boss → Fight rules → Attacks → Build sequence → Test sequence → Save |
| Step assistant | Builds each step | Asks WHEN, WHAT and WHAT NEXT; the path view shows e.g. "Step 1, 2, 3 … at exactly X % HP" |
| Blueprint view | Expert graph | Full boss → trigger → condition → action graph with zoom and pan |
| From target | Starts from an existing boss | Reads the targeted NPC's scripts and builds an approximate blueprint |
| Building blocks | Fight logic | Triggers (pull, timers, HP %, phase, death, spell hit, buffs, adds dead, …), conditions (with negation), 40+ actions (cast, summon adds, HP lock, hazard, leap, countdown, …), 15 target types |
| Exact HP gates | Precise phases | The boss is locked at exactly X % until the gate fires |
| Attack pool | Controls spells | The NPC's own database spells are switched off unless "own spells" is chosen |
| Step tester | Tests one step | Forces a condition or runs only a step's actions; results come back as "BF-Test:" system lines |
| Save + attach to NPC | Puts the fight live | Uploads in chunks (`? bossforge begin/part/commit`); the server checks the Lua syntax, writes the file, runs it and sets the NPC's AutoPlot |

#### Step by step

1. Target the boss NPC → `/bossforge` → **From target** (or "New").
2. Set the fight rules, pick attacks, build the steps with the step assistant.
3. Test steps with the step tester; read the "BF-Test:" lines in chat.
4. **Save + attach to NPC**. Run `/gm ? ReloadPlot` to update bosses that are already running.

#### Files it writes, Tips and troubleshooting

- Server: `Resource\LuaScript\BossForge_<id>.lua`; NPC AutoPlot `BossForge_<id>`. Shipped: `BossForge_2.lua` (NPC 108818), `BossForge_4.lua` (NPC 109991), `BossForge_5.lua` (test NPC 109993).
- Client: a fight library per account (`BossForge_Library`).
- Only spells count as hits, not melee auto-attacks.
- Bosses spawned before an update keep the old logic until they respawn.

📖 [BossForge](DOCUMENTATION.md#247-bossforge-in-game-boss-fight-creator)

### 🌍 World Editor

The GM panel ("3.0.1 ALTGOLD GM") for placing and editing world objects, waypoints, markers, map weather, smoke flight and smoke travel routes. The panel uses the language of the client: German, or English for every other language.

**Where:** `/we` or `/worldeditor`. Files: `Resource\interface\addons\WorldEditor\WorldEditor.lua`.

#### Install and start

Ships with the client. `/we` toggles the panel; `/webook` opens it directly.

#### Sign-in and connection

GM rights needed; the panel sends GM commands to the zone server. Recording smoke travel routes (`smokeroute`) needs ManageLv 11 or higher. Weather (`weather`) and smoke flight (`apparition`) need GameMaster.

#### Features

| Tab | What it does | How it works |
|---|---|---|
| Object | Select, move, rotate, **scale**, place; undo, revert, duplicate | Edits the selected world object live. New in [update 1.1](UPDATE.md#-world-editor-size-and-new-handles): size from 5 % to 2000 % and handles for move, rotate and size |
| Details | Object details | "Boss fight …" opens BossForge |
| Waypoints | Waypoints | Plan a route, edit order and behaviour per point; "Save route" sends the whole route |
| Create | Create objects | Spawns new objects |
| Markers | Markers | Places markers |
| Weather | Map weather | Same as `/gm ? weather`; applies to all players of the instance |
| Smoke flight | Smoke flight settings | Same as `/gm ? apparition`; per map instance |
| Travel | Smoke travel routes | Record a flight between a start and a destination NPC |

#### Step by step

1. **Move an object:** target it → `/we` → tab Object → move or rotate → undo if needed.
2. **Change the weather:** tab Weather → choose mode and strength. Not kept after a zone server restart.
3. **Add a portal:** the complete way from an empty spot to a portal that brings you to the right place is in the **[portal guide](PORTALS.md)**.
4. **Record a travel route:** tab Travel → choose the start NPC (or "Start NPC here") → record and fly → stop → assign the destination NPC → save. Rules: max 128 routes per zone; first waypoint within 100 units of the start NPC; destination on the ground; not in instances or parallel zones (ID > 1000).

#### Files it writes, Tips and troubleshooting

- Routes: `Server\SmokeRoutes\zone_<N>.txt`. Window settings: `WorldEditorSettings`.
- Shift+drag on the corner grip scales the window.
- `/wediag` shows diagnostics; `/weformat dds|tga` switches the skin texture format; `/worldeditor_alt` opens the original GM object editor.

📖 [World Editor](DOCUMENTATION.md#248-world-editor-gm-panel) · [GM weather](DOCUMENTATION.md#244-gm-weather) · [Smoke flight and travel](DOCUMENTATION.md#246-smoke-flight-and-smoke-travel-settings)

### 🧩 Interface Editor (`/hud`)

Move, scale, fade and hide every HUD frame and window. **Where:** `/hud`, `/hudedit`, or "Interface Editor" in the Esc menu. No sign-in or GM level needed.

| Feature | What it does | How it works |
|---|---|---|
| Markers | Edit frames directly | Left-drag moves, mouse wheel scales (0.5–2.0), right-click resets |
| Panel | Fine control | Scale and opacity (0.2–1.0), nudge arrows (1 unit, 10 with Shift), hide/show, reset all |
| Snap | Clean layouts | 8-unit grid and 10 px edge snap |
| Frame list | Finds hidden frames | All 37 HUD frames, including closed windows |
| Profiles | Reuse layouts | Layout per character (`HudEditor_Layout`), 4 account-wide slots (`HudEditor_Profiles`) |

1. `/hud` → drag and scale frames → **Done**.
2. Broken layout: `/hud reset` puts every frame back at its default place.

Positions are stored relative to the nearest screen corner or edge, so they survive resolution and UI-scale changes. Chat frames keep their own system.

📖 [Interface Editor](DOCUMENTATION.md#251-interface-editor-hud)

### 🎛️ Action Bar Editor (`/bars`)

Configures **8 action bars** with up to 20 buttons each, plus the pet and extra bar. **Where:** `/bars`, `/actionbars`, or "Action bars …" in the Interface Editor. No sign-in or GM level needed.

| Feature | What it does | How it works |
|---|---|---|
| Per bar | Layout and look | On/off, 1–20 buttons, buttons per row, size 50–200 %, spacing 0–16, opacity 10–100 % |
| Show | Visibility rules | Always / mouse-over only / in combat only / out of combat only, with smooth fades |
| Shapes | Quick layouts | Presets 12×1 … 1×12; "Build shape …" paints any shape on a 16×10 grid |
| Global | Safety | Lock buttons, hide empty buttons |
| Key bindings | Hotkeys for new bars | `ACTIONBAR5BUTTON1` … `ACTIONBAR8BUTTON20` |

1. `/bars` → pick a bar → switch it on → choose a shape → "Place on screen" → **Done**.

Saved per character (`ActionBars_Settings`); bars 1–4 are also mirrored to the server-side setting.

📖 [Action Bar Editor](DOCUMENTATION.md#252-eight-action-bars-and-the-action-bar-editor-bars)

### 📈 Dev Monitor (`/dev`)

A live performance window with graphs. **Where:** `/dev` or `/devmonitor`. No sign-in or GM level needed.

| Command / feature | What it does |
|---|---|
| `/dev` | Open or close |
| `/dev scale 1.2` | Window scale |
| `/dev reset` | Clear measurements |
| `/dev default` | Reset position, size and filters |
| Filter panel | Value tile and graph switch per metric; time range 15/30/60/150 s |
| 22 metrics | FPS, 1 % / 0.1 % low, frame time, CPU game/main/system, GPU usage/time, render scale, RAM, VRAM, draw calls, animation and scene timings, present |

Drag to move; resize with the grip (260×160 to 1600×1200). Data is collected only while the window is open. Settings: `DevMonitorSettings`.

📖 [Dev Monitor](DOCUMENTATION.md#255-dev-monitor-dev)

### ⚔️ Combat Log+ (`/clog`)

A readable, colour-coded combat log in chat. **Where:** `/clog` or `/combatlog` opens the settings; `/clog on|off` switches it (off = the game's original lines). No sign-in or GM level needed.

| Feature | What it does |
|---|---|
| 11 categories | Damage dealt/taken, heals cast/received, pet, misses, absorbs, buffs, debuffs, resources, other; each on/off with 10 colours |
| Text style | Short / Sentence / Game text |
| Numbers | 1234 / 1,234 / 1.2k; "Hide below" 10 … 10,000 |
| Tags | CRIT, DEVASTATING, COUNTER, PARRIED, BLOCKED, MISS, DODGE, IMMUNE, RESIST, NO EFFECT |
| Addon event | `COMBATLOG_ENTRY` for other addons |

Output goes to every chat tab with "Combat Log" enabled; the settings show a live preview. Saved account-wide (`CombatLogPlusSettings`). Only lines that involve you or your pet are logged (a game rule).

📖 [Combat Log+](DOCUMENTATION.md#256-combat-log-clog)

---

## 🧭 Where to change what

The whole source is installed to `C:\RunesOfMagicDev`. Paths below are relative to `C:\RunesOfMagicDev\SourceCodeVS2019`. Game data lives in `C:\Runewaker\Resource`.

| I want to change … | Go to |
|---|---|
| The DX12 renderer, shaders, post effects, HDR, FSR | `Libraries\Rune Engine\Rune\Direct3D12\` ([code map](DOCUMENTATION.md#engine-and-graphics)) |
| Grass, weather, snow, water on the client | `Libraries\Rune Engine\Rune\Scene\Terrain\` |
| GM commands | `Server\NetGameServer\MainProc\GMCommand.cpp` |
| Network packets | `Libraries\Union\PG\NetWakerPGEnum.h` ([packet IDs](DOCUMENTATION.md#43-network-packet-ids-new)) |
| Weather, smoke flight, smoke routes (shared code) | `Libraries\Union\Weather\` |
| Classes, stats, bag | `Libraries\Union\RoleData\` ([code map](DOCUMENTATION.md#gameplay-and-server)) |
| Interface windows and addons | `C:\Runewaker\Resource\interface\worldxml\` and `addons\` ([code map](DOCUMENTATION.md#interface)) |
| Items, skills, NPCs, quests, texts | Object Søul ([3.2](DOCUMENTATION.md#32-object-søul-game-database-editor)) |
| Maps, models, NPC models, login scene | Creator Søul ([3.1](DOCUMENTATION.md#31-creator-søul-map-model-and-npc-editor)) |
| Graphics defaults | `C:\Runewaker\Resource\RuneVisual.ini` ([config files](DOCUMENTATION.md#45-configuration-files)) |
| Database IDs used by the extensions | [4.4](DOCUMENTATION.md#44-database-ids-used-by-the-extensions) |

➡ **Complete code map with every feature:** [4.7 Code map – where everything lives](DOCUMENTATION.md#47-code-map--where-everything-lives)

### 🔨 Building from source

Open `SourceCodeVS2019\AllProject\AllProject.sln` (all servers and libraries, *Release x64*) or `AllClient.sln` (client, *Release_Redux x64*) in **Visual Studio 2022** with toolset v142. Each editor has its own `Build.ps1`. Requirements, build order and where the binaries go: [1.12 Building from source](DOCUMENTATION.md#112-building-from-source).

---

## 📚 Documentation

| Part | Content |
|---|---|
| [**Part 1 – Setup guide**](DOCUMENTATION.md#part-1--setup-guide) | The installer, folder layout, SQL Server, databases, configuration, accounts, GM rights, building, troubleshooting |
| [**Part 2 – Feature reference**](DOCUMENTATION.md#part-2--feature-reference) | Every new feature with all options, defaults and ranges |
| [**Part 3 – Tools**](DOCUMENTATION.md#part-3--tools) | Creator Søul, Object Søul, RuneForge, HD pipeline, monitor, smaller tools |
| [**Part 4 – Reference & code map**](DOCUMENTATION.md#part-4--reference-and-code-map) | Commands, Lua API, packet IDs, database IDs, config files, environment variables, code map |
| [**Known issues**](DOCUMENTATION.md#known-issues-and-limitations) | What is not finished yet |

Something not working? See [1.14 Troubleshooting](DOCUMENTATION.md#114-troubleshooting).

---

## 🙏 Credits

This project stands on the shoulders of others.

**Mupu** made it possible. His public development release from 2020 is the foundation of everything here: without it, none of this would exist. The original authors and credits are kept unchanged in `README.txt` in the developer folder.

### 💛 To the RaGEZONE community

A heartfelt thank you to everyone in the **RaGEZONE** community.

Many of your names have been around for years: in guides, fixes, tools, answers to questions nobody else could answer, and countless late-night threads. You kept this game alive long after anyone expected it to last. You created wonderful memories for so many of us, and you are the reason people still come back to Taborea today.

Projects like this will always attract people who want to make money from them. But at the heart of it, we are all here for the same reason: **we love this game.** We love its world, its classes, its music and its little quirks. We want to see it grow, and we want people to keep enjoying it.

This release is my way of giving something back. Take it, learn from it, build on it, and share what you make.

**Thank you, all of you. With love and respect Flúx aka Søul. ❤**

### Third-party components

Third-party components keep their own licences: AMD FidelityFX FSR (MIT), Assimp, ufbx, Dear ImGui, Real-ESRGAN, Granny SDK, DevExpress and the bundled fonts.

<div align="center">

**[⬇ Download the latest release](../../releases/latest)**

</div>
