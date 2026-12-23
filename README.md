<div align="center">

<img src="docs/logo.png" alt="Runes of Magic Dev" width="180">

# Runes of Magic Dev

**A complete Runes of Magic private server development kit: one installer, modern DirectX 12 graphics, new gameplay, new tools and the full source code.**

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011%20x64-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](#-requirements)
[![Renderer](https://img.shields.io/badge/renderer-DirectX%2012-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](DOCUMENTATION.md#21-graphics-engine-directx-12)
[![Install](https://img.shields.io/badge/install-one%20click-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](#-install-in-three-steps)
[![Source](https://img.shields.io/badge/source-included-0b0b0f?style=for-the-badge&labelColor=1a1a22&color=b8913a)](#-where-to-change-what)

[**⬇ Download**](../../releases/latest) · [**Install**](#-install-in-three-steps) · [**Features**](#-what-is-new) · [**Tools**](#-tools) · [**Code map**](#-where-to-change-what) · [**Full documentation**](DOCUMENTATION.md)

</div>

---

## ✦ What this is

Runes of Magic Dev takes the public development release of Runes of Magic from 2020 and turns it into a working, modern development setup:

- **Everything in one package:** game client, all server processes, the eight game databases, the server monitor, the full C++ source of client, servers and engine, and all editors.
- **One installer does the setup.** It installs SQL Server, restores the databases, writes the configuration, creates your GM account and sets up the server service. It usually takes 30–60 minutes (most of it is the SQL Server install) and needs no manual steps.
- **A new engine backend.** The game runs on DirectX 12 with HDR, AMD FSR 3.1/4, real shadows, new water, 3D grass and a complete post-processing chain. It reaches about 250–310 FPS where the original reached 187.
- **New content and systems:** a new class, a new zone, shared weather with lightning, flying mounts, smoke flight and a 360-slot bag.
- **In-game creation tools:** design boss fights, create items live, record flight routes and edit the world from inside the game.
- **New editors:** Creator Søul (maps, models, rigging, dungeons), Object Søul (the whole game database), RuneForge (Blender add-on).

All of it is documented in one place: **[DOCUMENTATION.md](DOCUMENTATION.md)**. It covers setup, every feature and every option, and shows where each part lives in the code.

---

## ⚡ Install in three steps

> **1.** Open the [**latest release**](../../releases/latest) and download **every file** under *Assets* into **one empty folder**.
>
> **2.** Start **`ServerInstall.exe`** and confirm the administrator prompt.
>
> **3.** Enter a game account name and password, then click **Install**.

```mermaid
flowchart LR
    A["📦 Check &amp; unpack<br/>game + source"] --> B["🧩 Runtimes<br/>VC++ · DirectX · .NET 8"]
    B --> C["🗄️ SQL Server<br/>2019 Express"]
    C --> D["💾 Restore<br/>8 databases"]
    D --> E["⚙️ Server config<br/>passwords · paths"]
    E --> F["👤 GM account"]
    F --> G["🛡️ Controller<br/>service"]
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

> [!WARNING]
> The installer is made for a **clean PC**. On a PC that already runs a dev setup it **reuses** what is there:
>
> - It **overwrites** files in the game folder you choose and in **`C:\RunesOfMagicDev`** (fixed path) without asking. Your own changes to sources, tools or configs in these folders are lost.
> - It uses your **existing SQL Server** (default instance). If game databases are already there, it **asks** before replacing them, but it does **not** make a backup first.
> - It gives the SQL logins **`romuser`** and **`UserEdit`** **new passwords**. Even if you keep your databases, your old setup can no longer log in to them until you enter the new passwords there.
> - It moves the **RA Server Controller service** to the new folder. Both setups use the same ports, so only one can run at a time.

**Best option:** install on a second PC or in a virtual machine (Hyper-V is built into Windows 10/11 Pro). Your setup stays exactly as it is.

**On the same PC, do this first:**

1. **Stop all servers** in the monitor and close the client, the editors and SQL Server Management Studio.
2. **Back up your databases:** in SSMS right-click each database → *Tasks* → *Back Up…*. Do this for `ROM_Account`, `ROM_World`, `ROM_World_BG`, `ROM_WorldLog`, `ROM_WorldLog_BG`, `ROM_GlobalDB`, `ROM_ImportDB` and `ObjectData`.
3. **Rename your developer folder**, for example `C:\RunesOfMagicDev` → `C:\RunesOfMagicDev-old`. The installer always writes to `C:\RunesOfMagicDev`.
4. **Choose a new game folder** on the first page, for example `C:\Runewaker-new`. Your old game folder is not touched.
5. When the installer asks **"Replace the databases?"**, answer **No** to keep your data, or **Yes** for fresh databases (only after step 2).

**Afterwards:**

- The new passwords are in `<new game folder>\Server\ServerInstall-Passwords.txt`. To start your **old** setup again, encode the new `romuser` password with `C:\RunesOfMagicDev\Tools\PasswordEncode.exe` and enter it in your old `Server\Global.ini` and `ServerBG\Global.ini` ([details](DOCUMENTATION.md#quick-setup-serverinstallexe)).
- To move the controller service back to your old folder, run `uninstall.bat` in the new `RA Server Controller` folder, then `install.bat` in the old one (both as administrator).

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
- **Login scene editor** with camera flights

📖 [Documentation](DOCUMENTATION.md#31-creator-søul-map-model-and-npc-editor) · 📂 `SourceCodeVS2019\Tools\CreatorStudio40Standalone`

</td>
<td width="50%" valign="top">

### 🗄 Object Søul
**The game database editor.** It replaces the original ObjectEdit, and SQL is the only source of truth.

- Every edit is written, read back and verified (green or red in the console)
- All 31 tables with plain-language labels for every column
- **Skill guide** in 5 questions, readable skill conditions
- **In-game preview** of descriptions, 3D model thumbnails, animated effects
- Quest chain diagrams, balancing charts, "where do I get this?"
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
