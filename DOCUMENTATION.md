# Runes of Magic Dev – Setup Guide, Feature Reference and Code Map

**Runes of Magic Dev** is a complete development setup for a Runes of Magic server, based on the public development release from 2020. It contains server, client, database backups, source code and editors, plus a large set of new engine, gameplay, interface and tool features.

This document is the only documentation of the extensions. It has four parts:

1. **[Setup guide](#part-1--setup-guide)**: what to install, what goes where, what to enter, and how to start everything.
2. **[Feature reference](#part-2--feature-reference)**: every new feature and option, and how to use it.
3. **[Tools](#part-3--tools)**: the editors and helper programs.
4. **[Reference and code map](#part-4--reference-and-code-map)**: commands, settings, IDs, and where every feature lives in the code.

The original release notes (`README.txt`, credits, `Passwords.txt`) are kept unchanged in `C:\RunesOfMagicDev`.

---

## Contents

- [Part 1 – Setup guide](#part-1--setup-guide)
  - [Quick setup: ServerInstall.exe](#quick-setup-serverinstallexe)
  - [1.1 Folder layout (fixed paths)](#11-folder-layout-fixed-paths)
  - [1.2 What you need to install](#12-what-you-need-to-install)
  - [1.3 SQL Server setup](#13-sql-server-setup)
  - [1.4 Restore the databases](#14-restore-the-databases)
  - [1.5 Configure the server](#15-configure-the-server)
  - [1.6 Install the server controller service](#16-install-the-server-controller-service)
  - [1.7 Start the servers](#17-start-the-servers)
  - [1.8 Create a game account](#18-create-a-game-account)
  - [1.9 Start the client and log in](#19-start-the-client-and-log-in)
  - [1.10 GM rights](#110-gm-rights)
  - [1.11 First start: caches](#111-first-start-caches)
  - [1.12 Building from source](#112-building-from-source)
  - [1.13 Applying data changes (reload cycle)](#113-applying-data-changes-reload-cycle)
  - [1.14 Troubleshooting](#114-troubleshooting)
- [Part 2 – Feature reference](#part-2--feature-reference)
  - [2.1 Graphics engine (DirectX 12)](#21-graphics-engine-directx-12)
  - [2.2 World, weather and loading](#22-world-weather-and-loading)
  - [2.3 Gameplay and content](#23-gameplay-and-content)
  - [2.4 GM features](#24-gm-features)
  - [2.5 User interface](#25-user-interface)
- [Part 3 – Tools](#part-3--tools)
- [Part 4 – Reference and code map](#part-4--reference-and-code-map)
- [Known issues and limitations](#known-issues-and-limitations)

---

# Part 1 – Setup guide

## Quick setup: ServerInstall.exe

**`ServerInstall.exe`** installs the game and sets up the whole server in one run. Start it, confirm the administrator prompt, enter a game account, and wait. It does everything described in sections 1.3 to 1.8.

It works in two ways:

- **From the download:** `ServerInstall.exe` alone is enough; it loads `Game.manifest` and the volumes `Game.001`, `Game.002`, … from release v1.0 by itself (an interrupted download continues). If these files already lie next to the exe, they are used. On the first page you choose the install folder (default `C:\Runewaker`; about 37 GB free space in total: about 25 GB for the game, about 11 GB for the developer folder). The installer checks every volume (size and SHA-256), unpacks the game with the database backups into that folder, unpacks the developer folder (source code, tools, SQL scripts, this document) into `C:\RunesOfMagicDev`, copies itself into the game folder, and continues with the steps below. The page shows the space needed on each drive. The download folder is no longer needed afterwards.
- **Inside an existing game folder** (`C:\Runewaker\ServerInstall.exe`): the files are already there, so it starts with "Check system".

| Step | What it does |
|---|---|
| Game files | Package only: free space check, volume check, unpacking with progress. Skipped when this package is already unpacked in the folder (`Setup\package.id`) |
| Check system | Windows 10/11 64-bit, administrator rights, complete game folder, no servers from this folder running, 6 GB free on the system drive, database backups found |
| Runtimes | Installs what is missing: Visual C++ 2015–2022 x64 and x86, DirectX End-User Runtime, .NET 8 Desktop Runtime (silent, downloaded from Microsoft) |
| SQL Server | Uses an existing SQL Server 2019 or newer (the default instance first), or downloads and installs **SQL Server 2019 Express** silently. Switches on SQL Server and Windows authentication, TCP/IP and fixed port 1433, and sets the service to start automatically |
| Game databases | Restores all eight databases with `SQL\scripts\Setup-Extended-Databases.sql` (embedded in the exe). If game databases already exist, it asks whether to replace or keep them |
| Server configuration | Creates random 20-character passwords for `romuser` and `UserEdit`, writes the encoded password into `Server\Global.ini` and `ServerBG\Global.ini`, sets the paths and the project name, and tests the login exactly as the game servers do (ODBC driver "SQL Server") |
| Game account | Creates your account (or sets a new password if it exists) and gives it GM level 13 in both worlds |
| Update 1.1 | On by default: new zones, quests, characters, items and our own changes. Reads the official content from the patch server (or `--source FOLDER`), makes a backup in `_Content` and writes files and database together. A failure is only a warning. "Choose content …" on the first page installs single parts later or takes the last change back |
| Server controller service | Installs or re-points the RA Server Controller service and starts it |
| SQL Server Management Studio | Only if chosen on the settings page: installs SSMS 22 silently through Microsoft's installer (1–2 GB download). A failure here is only a warning |
| Firewall and shortcuts | Optional firewall rule for the client ports, desktop shortcuts for the Server Monitor and the client |

Settings page:

| Field | Meaning |
|---|---|
| Project name | Shown in the server list, the game window title (`Resource\RuneDev.ini [Game] Name`), the Server Monitor groups (the battleground cluster gets "… BG", its server list entry "… PvP") and the shortcut names. Default: Runes of Magic Dev |
| Account name / password | Your game login. 3–30 letters, digits or `_`; password 4–30 characters |
| Server type | **Development**: `GMCommand = 1`, every player gets full GM rights. **Public server**: `GMCommand = 0`, only your account is GM |
| Allow other players | Writes the address into `ServerListIP_Outside`, `SwitchIP_Outside` and `ProxyIP_Outside` and opens the client ports in the Windows firewall |
| SQL Server Management Studio | Optional, off by default. Not needed for the game data: Object Søul edits items, skills, NPCs and quests (see [3.2](#32-object-søul-game-database-editor)). SSMS is for working directly with tables and SQL |
| Advanced | SQL Server instance (or "install SQL Server 2019 Express"), SQL administrator login instead of Windows login, folder of the database backups, what to do with existing databases |

Good to know:
- The database passwords are written to **`Server\ServerInstall-Passwords.txt`** (including the `sa` password if SQL Express was installed). Keep this file private. Passwords never appear in the log.
- The log is `C:\Runewaker\ServerInstall.log`. If a step fails, fix the cause and click "Try again": finished work is detected and skipped.
- If Windows has a restart pending before SQL Server can be installed, the installer asks for a restart and continues automatically afterwards.
- The installer looks for the database backups in `Setup\Databases` next to the exe, then in `C:\RunesOfMagicDev\SQL\databases_extended`. Offline installers can be placed in `C:\Runewaker\Setup\Redist` (same file names as the downloads, `SQLEXPR_x64_ENU.exe` for SQL Express).
- The original ObjectEdit login (`Tools\ObjectEdit\ObjectDataEdit.ini`) is updated with the new `UserEdit` password.
- Unattended use: `ServerInstall.exe --unattended --account NAME --password PW [--name "PROJECT"] [--public] [--network IP] [--no-shortcuts] [--no-content] [--source FOLDER] [--ssms] [--replace-databases|--keep-databases] [--instance NAME|new] [--sql-user U --sql-password P] [--backups DIR] [--lang en|de]`. Exit code 0 = done, 1 = failed, 2 = bad arguments, 3010 = restart needed. Without `--replace-databases`, existing databases are kept.
- In package mode, unattended use takes `--root DIR` as the install folder (default `C:\Runewaker`) and `--dev-root DIR` for the developer folder (default `C:\RunesOfMagicDev`; the projects expect this path, so change it only if you know why); `--package DIR` points to a package in another folder.
- Unattended runs show a small progress window (step, percent, elapsed time) and close it 5 seconds after the end; `--quiet` runs without any window.
- Downloads are tried four times (waits of 5, 15 and 30 seconds), so a short network or DNS failure does not stop the setup.
- `ServerInstall.exe --selftest` runs checks that change nothing and writes `ServerInstall-selftest.txt` (it includes a pack, verify and unpack round trip in the temp folder, and the relocation of the controller paths to another game folder).
- The "Details" box of the installer shows every command and its output as it happens; during the SQL Server installation it follows Microsoft's setup log and shows each setup action live.
- The game folder may contain spaces (for example `C:\Games\My Server`): the server controller starts every server with its path in quotes, and the installer rewrites the server paths in `RAServerController.xml` and `.ini` to the chosen folder.
- **Testing a package without installing:** `ServerInstall.exe --test-unpack TARGET --package DIR [--game-source C:\Runewaker] [--dev-source C:\RunesOfMagicDev]` checks the volumes, unpacks everything into `TARGET\Runewaker` and `TARGET\RunesOfMagicDev`, and compares each file byte for byte with the originals. It installs nothing (no SQL, no service, no shortcuts), refuses a TARGET that already holds these folders, and writes `TARGET\PackageTest.log`. Files changed after packing are listed as "changed since packing (OK)"; any real difference, missing file or private file in the package (password files, logs, caches, `*.pdb`) makes it fail. Checking, unpacking and comparing run in parallel.
- **Building the package:** `ServerInstall.exe --pack C:\Runewaker OUTDIR --volume-mb 1900 --add C:\RunesOfMagicDev\SQL\databases_extended=Setup\Databases --add C:\RunesOfMagicDev=@dev --exclude-file C:\RunesOfMagicDev\SourceCodeVS2019\Tools\ServerInstall\package-excludes.txt` writes `Game.001…` and `Game.manifest` into OUTDIR (1900 MB volumes stay under the 2 GB limit for GitHub release files; progress in `OUTDIR\pack.log`, delete it before sharing); then copy `ServerInstall.exe` next to them. `--add FOLDER=TARGET` adds a folder under TARGET in the archive; the target `@dev` means the developer folder. `package-excludes.txt` lists what stays out, one pattern per line (`#` starts a comment): logs, caches and machine-specific files of the game folder (`ServerInstall.log`, the password files, `RA Server Controller\Log\`, `RuneGr2Cache\`, `Setup\`, `Resource\*.lnk`, because shortcuts contain the machine name), and in the developer folder the videos, editor settings and build output (`_build\`, `obj\`, `.vs\`, `*.pdb`, `*.obj` in Release/Debug folders, …). Patterns are relative to the archive, with `@dev\` in front for the developer folder. A pattern ending in `\` excludes a whole folder; `*` matches within one name, `?` one character, `**\` any number of folders; case does not matter. Keep build patterns narrow: `*.obj` alone would also remove Wavefront 3D models, and `**\obj\` would remove the assimp OBJ importer sources (`code\AssetLib\Obj`). `--exclude PATTERN` adds a single pattern on the command line. The archive is a normal ZIP cut into byte slices: joined together (`copy /b Game.001+Game.002+… Game.zip`) it opens in any ZIP tool.

### Two setups on one PC (side by side)

When the installer finds a setup on the PC (the `RAServerController` service, or `C:\RunesOfMagicDev`), the first page offers two choices:

- **Install next to it (recommended):** the new setup gets everything of its own, and both run at the same time. Nothing of the existing setup is changed.
- **Replace or update the existing setup:** the old behaviour. Same SQL Server, new passwords for `romuser` and `UserEdit`, files in the folders are overwritten.

What a further setup (slot 2, 3, …) gets of its own. The values are for the second setup; each further one adds another 200 to the ports.

| Part | Standard setup | Second setup |
|---|---|---|
| Game folder | `C:\Runewaker` | `C:\Runewaker-2` (changeable) |
| Developer folder | `C:\RunesOfMagicDev` | `C:\RunesOfMagicDev-2` |
| SQL Server | default instance, TCP 1433 | instance `ROMDEV2`, TCP 1633 (SQL Server 2019 Express, own `sa`, `romuser`, `UserEdit` and databases) |
| Game ports (`Server\*.ini`, `ServerBG\*.ini`, client `Resource\RuneDev.ini`) | 21000, 21001, 21002, 16401, … | every `…Port` value + 200 (21200, 21202, 16601, …) |
| Controller service | `RAServerController`, monitor port 36579, server port 36580 | `RAServerController2`, 36779, 36780 |
| Desktop shortcuts, firewall rule | project name | project name with the number of the setup |

How it works:

- The controller reads `MonitorPort`, `ServerPort` and `ServiceName` from `RA Server Controller\Config.ini` (defaults 36579, 36580, `RAServerController`). It passes the server port to every server it starts in the environment variable `RA_CONTROLLER_PORT`; `ControllerClient` in each server reads it (default 36580).
- The Radiant Arcana Monitor takes the controller path, the server folder and the monitor port from the game folder it is installed in, so each setup's monitor talks to its own controller.
- The installer shifts every `…Port = n` line by the offset of the slot and remembers the applied offset in `Setup\ports.offset`, so a repeated run does not shift twice. The `…_DBServer` lines in both `Global.ini` point to `127.0.0.1,<port of the own instance>`.
- `ServerInstall-Passwords.txt` of the second setup lists its instance, port, controller service and monitor port.
- Unattended: `ServerInstall.exe --unattended … --parallel` picks the next free slot and the default folders; `--root` and `--dev-root` override them.

Limits of a second setup:

- The build projects expect the source code in `C:\RunesOfMagicDev`. Editors and tools run from `C:\RunesOfMagicDev-2`, but to build from that copy, swap the folder names first.
- **Object Søul:** enter server `127.0.0.1,1633` in its connection settings. The original ObjectEdit (`Tools\ObjectEdit\ObjectDataEdit.ini` of the second developer folder) is set up by the installer.
- **Creator Søul "Test in game"** writes to the default SQL instance (`sqlcmd -S .`), and **RuneForge "Add to game"** to `127.0.0.1,1433`. Both reach the standard setup, not the second one.
- Both clients keep their user settings (`Documents`) in the same place.

After the installer: open the Server Monitor, click **Server starten**, start the client and log in (sections 1.7 and 1.9). The sections below describe the same setup by hand.

## 1.1 Folder layout (fixed paths)

Several configuration files and tools use absolute paths. **Extract the package so that these two folders exist exactly like this:**

```
C:\RunesOfMagicDev   development root: sources, tools, SQL backups, installers
C:\Runewaker         runtime: game client, servers, server monitor, ServerInstall.exe
```

| Folder | Content |
|---|---|
| `C:\RunesOfMagicDev\InstallationFiles` | Installers from the original release (SQL Server 2019, VS installer, DirectX, VC++ x86 runtime, Windows SDK, 7-Zip, WinRAR) |
| `C:\RunesOfMagicDev\SQL\databases` | Original database backups from 2020 (reference only) |
| `C:\RunesOfMagicDev\SQL\databases_extended` | **Database backups of this extended version – use these** |
| `C:\RunesOfMagicDev\SQL\scripts` | Setup and helper SQL scripts |
| `C:\RunesOfMagicDev\SourceCodeVS2019` | Client, servers, engine and new tools (main source tree) |
| `C:\RunesOfMagicDev\SourceCodeVS2005` | Original legacy projects (ObjectEdit sources and others) |
| `C:\RunesOfMagicDev\Tools` | Original tools (Creator, ObjectEdit, MapServer, FDB tools, patch chain) and the HD texture tools |
| `C:\RunesOfMagicDev\PatchServer`, `PatchTemplate` | Patch server structure and patch-building chain (original) |
| `C:\Runewaker\Resource` | Game client (`Client.exe`) and all game data |
| `C:\Runewaker\Server` | Main server cluster (all zones) |
| `C:\Runewaker\ServerBG` | Battleground server cluster |
| `C:\Runewaker\RA Server Controller` | Windows service that starts and stops the servers |
| `C:\Runewaker\RadiantArcanaMonitor` | New server control panel |
| `C:\Runewaker\RA Server Monitor` | Original server control panel |
| `C:\Runewaker\Tools\ItemWorkshop` | Source copy, schema and scripts of the Item Workshop feature |
| `C:\Runewaker\ServerInstall.exe` | One-click server setup (see above) |

Paths that are hard-coded and need to be changed if you use other folders:
- `Server\Global.ini` and `ServerBG\Global.ini`: `DataPath`, `LuaPath`
- `Server\GM_ExtraSkillCatalog_V5.csv` (read from `C:\Runewaker\Server`)
- The build scripts of the tools (they reference `C:\RunesOfMagicDev\...`)

## 1.2 What you need to install

### To run the server and client

| Software | Where to get it | Notes |
|---|---|---|
| Windows 10 or 11, 64-bit | – | The DX12 renderer needs Windows 10 1909 or newer |
| GPU with DirectX 12 support | – | The client falls back to Direct3D 9 automatically if DX12 is not available |
| **Microsoft SQL Server 2019** (Developer or Express) | `InstallationFiles\SQL2019-SSEI-Dev.exe` or microsoft.com | See [1.3](#13-sql-server-setup) |
| **sqlcmd** | Installed with SQL Server; also in "Microsoft Command Line Utilities for SQL Server" | Used by the setup script |
| SQL Server Management Studio (optional) | microsoft.com | Convenient for browsing the databases |
| **Microsoft Visual C++ Redistributable 2015–2022 (x64)** | microsoft.com | Needed by the client and servers |
| Visual C++ Redistributable (x86) | `InstallationFiles\vcredist_x86.exe` | Needed by some original 32-bit tools |
| **DirectX End-User Runtime** (June 2010) | `InstallationFiles\directXSetup.exe` | Installs d3dx9 and other legacy DLLs |
| .NET Desktop Runtime 8 (x64) | microsoft.com | Needed by the Radiant Arcana Monitor |
| .NET Framework 3.5 / 4.x | Windows features | Needed by the original Creator and ObjectEdit |
| Microsoft ODBC Driver 17 for SQL Server | microsoft.com | Needed by Object Søul |

### To build from source

| Software | Notes |
|---|---|
| **Visual Studio 2022** (Community is enough) | Workload "Desktop development with C++" |
| VS component **"MSVC v142 – VS 2019 C++ x64/x86 build tools"** | All client, server and engine projects use toolset **v142** |
| VS component **"C++ MFC for v142 build tools (x86 & x64)"** | Needed by the RA Server Controller |
| VS component **"C++ CMake tools for Windows"** | Needed to build Assimp for Creator Søul |
| **Windows 10/11 SDK** (10.0.x) | The projects target "10.0" (latest installed SDK) |
| .NET 8 SDK | To build the Radiant Arcana Monitor |
| Git (optional) | The engine and the new tools are git repositories |
| Blender 5.2 (optional) | For RuneForge and for the Blender import fallback of Creator Søul |
| Vulkan-capable GPU (optional) | For the Real-ESRGAN texture upscaler |

`InstallationFiles\VS2019.vsconfig` is the original component list for Visual Studio 2019. It can be imported in the Visual Studio Installer ("More" > "Import configuration"), but the v142, MFC and CMake components listed above must also be selected when using Visual Studio 2022.

## 1.3 SQL Server setup

1. Run the SQL Server 2019 installer (`InstallationFiles\SQL2019-SSEI-Dev.exe`). Choose **Basic** or **Custom**.
2. Use the **default instance** (`MSSQLSERVER`). A named instance works too, see the note below.
3. **Authentication mode: Mixed Mode** (SQL Server and Windows authentication). The game servers log in with an SQL login. If you installed with Windows authentication only, change it in SSMS: server properties > Security > "SQL Server and Windows Authentication mode", then restart the SQL Server service.
4. **Enable TCP/IP on port 1433:**
   - Open "SQL Server 2019 Configuration Manager".
   - SQL Server Network Configuration > Protocols for MSSQLSERVER > TCP/IP > **Enabled**.
   - TCP/IP properties > IP Addresses > IPAll: clear "TCP Dynamic Ports" and set **TCP Port = 1433**.
   - Restart the "SQL Server (MSSQLSERVER)" service.
5. Make sure the SQL Server service is running and set to start automatically.

The server configuration uses `127.0.0.1\MSSQLSERVER01,1433`. Because a port is given, the instance name in that string is ignored and the connection goes to whatever SQL Server listens on TCP port 1433.

## 1.4 Restore the databases

The game uses eight databases:

| Database | Restored from | Used by |
|---|---|---|
| `ObjectData` | `ObjectEdit.bak` | All game objects (items, NPCs, skills, quests, strings); the editors |
| `ROM_Account` | `ROM_Account.bak` | Login accounts |
| `ROM_GlobalDB` | `ROM_Global.bak` | NPC placement, global data |
| `ROM_ImportDB` | `ROM_Import.bak` | Item shop, mails sent by script, system tables |
| `ROM_World` | `ROM_World.bak` | Characters, guilds, houses (main cluster) |
| `ROM_World_BG` | `ROM_World.bak` | Characters of the battleground cluster |
| `ROM_WorldLog` | `ROM_WorldLog.bak` | Logs (main cluster) |
| `ROM_WorldLog_BG` | `ROM_WorldLog.bak` | Logs (battleground cluster) |

The backups in `SQL\databases_extended` contain all content of this version: the Sealbreaker class, the zone Vitris, the new emote, the skill catalog, the flying-mount flags, the item templates and so on. They contain **no accounts and no characters**.

The backups in `SQL\databases` are the untouched originals from 2020. They do **not** match the client data of this version; do not use them together with this client.

**Restore everything with one command.** Open a command prompt **as administrator** and run:

```bat
sqlcmd -E -S . -i "C:\RunesOfMagicDev\SQL\scripts\Setup-Extended-Databases.sql" -v BakDir="C:\RunesOfMagicDev\SQL\databases_extended" RomPassword="ChooseAStrongPassword" EditPassword="yourPassword"
```

| Parameter | Meaning |
|---|---|
| `-S .` | The local default instance. Use `-S .\NAME` for a named instance |
| `BakDir` | Folder with the six `.bak` files |
| `RomPassword` | Password for the SQL login **`romuser`**, used by all game servers. Remember it for step [1.5](#15-configure-the-server) |
| `EditPassword` | Password for the SQL login **`UserEdit`**, used by the original ObjectEdit tool. The original release uses `yourPassword` (see `Passwords.txt`) |

The script does the following:
1. Restores all eight databases into SQL Server's default data folder, replacing databases with the same names.
2. Sets the owner of each database to `sa`.
3. Creates or updates the logins `romuser` (server role sysadmin, as in the original setup) and `UserEdit`.
4. Re-links the database users stored in the backups to these logins (`db_owner`).

Manual alternative: restore each backup in SSMS (Databases > Restore Database > Device), restore `ROM_World.bak` a second time as `ROM_World_BG` and `ROM_WorldLog.bak` a second time as `ROM_WorldLog_BG` (change the file names on the Files page), then create the logins and map them as described above.

## 1.5 Configure the server

### 1.5.1 Database password

The servers read their database connection from **`C:\Runewaker\Server\Global.ini`** and **`C:\Runewaker\ServerBG\Global.ini`**. In the shipped files the password fields are empty.

1. Start **`C:\RunesOfMagicDev\Tools\PasswordEncode.exe`**, enter the `romuser` password you chose in [1.4](#14-restore-the-databases), and copy the encoded result.
2. In both `Global.ini` files, enter the encoded password in all five fields:

```ini
Acc_DBServer      = 127.0.0.1\MSSQLSERVER01,1433
Acc_DataBase      = ROM_Account
Acc_Account       = romuser
Acc_Password      = <encoded password>

Game_Password     = <encoded password>
Global_Password   = <encoded password>
Import_Password   = <encoded password>
Log_Password      = <encoded password>
```

`ServerBG\Global.ini` uses `ROM_World_BG` and `ROM_WorldLog_BG` as `Game_DataBase` and `Log_DataBase`. Leave those names as they are.

### 1.5.2 Other important Global.ini keys

| Key | Value | Meaning |
|---|---|---|
| `DataPath` | `"C:\Runewaker\Resource"` | The server reads the same data tables (`Resource\data\*.db`) as the client |
| `LuaPath` | `"C:\Runewaker\Resource\LuaScript"` | Server Lua scripts, including BossForge fights |
| `ServerListCliPort` | 21002 | Port the client connects to |
| `GMCommand` | 1 | **1 = every character gets the highest GM level** (development). Set to 0 for a public server, see [1.10](#110-gm-rights) |
| `DisableGMPassword` / `GMPassword` | 1 / `yourGmPassHere` | Original GM password settings |

`Master.ini`: `CheckSecondPassword = 0`. The second password is removed completely in this version, see [2.3.10](#2310-second-password-removed).

### 1.5.3 Server list for the controller

`C:\Runewaker\RA Server Controller\RAServerController.xml` lists every service and zone server that can be started: Account, ServerList, Switch, Proxy, Master, PlayerCenter, DataCenter, Partition, Chat, and the zones (`ZONE_1`, … , `ZONE_964 [Vitris]`, …). Each zone needs a matching `Zone_<id>.ini` in the server folder. New zones are appended **at the end** of the list, because the monitors address servers by list position. Every entry has a `RegionName`: "Runes of Magic Dev" for the main cluster and "Runes of Magic Dev BG" for the battleground cluster. The monitor groups and starts servers per region, so the two names must stay different. The controller writes `RAServerController.ini` (UTF-16) from this xml.

### 1.5.4 Firewall (only for LAN or internet play)

Everything runs on `127.0.0.1` by default. For other players, allow the client ports in the Windows firewall (ServerList 21002, Switch 16401, Proxy 16402; BG cluster 16403/16404) and enter the public IP in `ServerListIP_Outside`, `SwitchIP_Outside` and `ProxyIP_Outside` of both `Global.ini` files. ServerInstall.exe does both when "Allow other players" is ticked.

## 1.6 Install the server controller service

1. Open `C:\Runewaker\RA Server Controller`.
2. Run **`install.bat`** (it asks for administrator rights). It registers `RAServerController.exe` as a Windows service.
3. Start the service ("RA Server Controller" in `services.msc`) or let the monitor start it.

`uninstall.bat` removes the service again. The service listens on `127.0.0.1:36579` for the monitor programs.

## 1.7 Start the servers

**Radiant Arcana Monitor** (new): `C:\Runewaker\RadiantArcanaMonitor\RadiantArcanaMonitor.exe`

- **Server starten** starts the group "Service": login, the world services and the first zone, in the right order. For the other zones select their group (or "Alle Server") and click **Gruppe starten**, which starts all servers shown. The **parallel fast start** brings up Account, ServerList and Switch first, then all other services and zones of the chosen group at once. With 31+ zones the cluster is usually ready in about 10 seconds. Failed servers are retried in the classic order.
- **Alles stoppen** stops everything. A graceful stop is force-killed after 90 s.
- Per server: start, restart, stop and **Zwangsbeenden** (force kill), plus a live console in the detail pane.
- Filters: Alle, Online, Offline, Probleme; search box; group list with per-group start and stop.
- Banner "Keine Verbindung zum RA Server Controller" with a **Controller starten** button if the service is not running.
- Settings: `%APPDATA%\RadiantArcanaMonitor\settings.json`. `ParallelStart=false` restores the old one-by-one start order.

The original **RA Server Monitor** (`C:\Runewaker\RA Server Monitor`) still works as well.

The battleground cluster (`ServerBG`) is optional and only needed for battlegrounds.

**Zone servers and seamless borders:** walking across a zone border without a loading screen works only if the neighbouring Zone server is running. Start all zones of a continent.

## 1.8 Create a game account

Run in SSMS or sqlcmd (`C:\RunesOfMagicDev\SQL\scripts\CreateAccount.sql`):

```sql
INSERT INTO [ROM_Account].[dbo].[PlayerAccount]
([Account_ID],[Password],[IsMd5Password],[IsAutoConvertMd5])
VALUES
('accountname','password',0,1)
```

The password is converted to MD5 at the first login.

Optional, for the **"Test Login"** button on the login screen: enter the account in `C:\Runewaker\Resource\interface\loginxml\TestLoginConfig.lua`:

```lua
TEST_LOGIN_ACCOUNT = "accountname";
TEST_LOGIN_PASSWORD = "password";
```

When both values are empty the button does nothing.

## 1.9 Start the client and log in

1. Check `C:\Runewaker\Resource\RuneDev.ini`:

   ```ini
   [Locale]
   Language=eneu
   [Server]
   Ip=127.0.0.1
   Port=21002
   [Debug]
   SkipVersionCheck=1
   [Path]
   Resource=.\
   ```

2. Start **`C:\Runewaker\Resource\Client.exe`**. The working directory must be `C:\Runewaker\Resource`.
3. The user agreement is accepted automatically. Log in, choose the server and create a character. The Sealbreaker class is offered for dwarves.
4. The second password is never asked.

Graphics options are in the game under **System > Advanced Graphics Settings** (see [2.1](#21-graphics-engine-directx-12)) and in `Resource\RuneVisual.ini`.

## 1.10 GM rights

- **Development (default):** `GMCommand = 1` in `Server\Global.ini` gives every character the highest management level (GameCreator, 13). All GM commands work at once.
- **Public server:** set `GMCommand = 0` and give single accounts a level in `ROM_World.dbo.RoleData_Account.ManageLv` (and in `ROM_World_BG` for the BG cluster):

  | Level | Name |
  |---|---|
  | 0 | Normal player |
  | 9 | GameVisitor |
  | 10 | GameService |
  | 11 | GameMaster |
  | 12 | BigGM |
  | 13 | GameCreator |

  The row exists after the account has logged in once.
  ```sql
  UPDATE ROM_World.dbo.RoleData_Account SET ManageLv = 13 WHERE Account_ID = 'accountname';
  ```
- Some features also need the **GM class** on the character: the map teleport, `/gmcast`, `GMMaxSkills` and the full skill catalog. Switch class with the original `ChangeJob` GM command.
- Server GM commands are typed as **`/gm ? <Command> <Parameters>`**. `/gm ? help` lists them. `%t_id` stands for the current target.

## 1.11 First start: caches

The package ships without the runtime caches. The first start is slower and may stutter for a while:

| Cache | Created | Content |
|---|---|---|
| `Resource\RuneDX12Cache\` | First start with DX12 | Compiled shaders and pipeline cache |
| `Resource\RuneGr2Cache\` | On demand | Converted animation files (about 1.1 GB when complete) |

To build the animation cache in advance, run once: `Client.exe -gr2warmup` (takes about 4 minutes, then the client exits).

## 1.12 Building from source

All projects use **toolset v142** and the **x64** platform. Open a "Developer Command Prompt for VS 2022" or use the full path to `MSBuild.exe`.

| What | Command | Output |
|---|---|---|
| **Client** (with engine and libraries) | `msbuild C:\RunesOfMagicDev\SourceCodeVS2019\AllProject\AllClient.sln /t:AllClient\Client /p:Configuration=Release_Redux /p:Platform=x64 /m` | `SourceCodeVS2019\_bin\Client\Release_Redux\Client.exe` |
| **Zone server** | `msbuild C:\RunesOfMagicDev\SourceCodeVS2019\Server\NetGameServer\NetGameServer.vcxproj /p:Configuration=Release /p:Platform=x64 /p:SolutionDir=C:\RunesOfMagicDev\SourceCodeVS2019\AllProject\ /m` (build the libraries once via `AllProject.sln` first) | `_bin\Zone\Release\Zone.exe` |
| All servers and libraries | `AllProject\AllProject.sln` in Visual Studio, configuration Release / x64 | `_bin\<Project>\Release\` |
| RA Server Controller | `Server\ServerController\RAServerController.vcxproj` (v142 + MFC) | `RAServerController.exe` |
| Creator Søul | `powershell -File Build.ps1` in `Tools\CreatorStudio40Standalone` | `Dist\CreatorStudio40.exe` |
| Object Søul | `powershell -File Build.ps1` in `Tools\ObjectSoul` | `Dist\ObjectSoul.exe` |
| Radiant Arcana Monitor | `dotnet publish -c Release -r win-x64 --self-contained false` in `Tools\RadiantArcanaMonitorSoul` | copy to `C:\Runewaker\RadiantArcanaMonitor` |

**Installing a build:**
- `Client.exe` goes to `C:\Runewaker\Resource`. Close the game first.
- `Zone.exe` goes to **both** `C:\Runewaker\Server` and `C:\Runewaker\ServerBG`. Both must be the same build (the cooldown format changed, see [2.3.8](#238-cooldown-v2)).
- Do not ship `.pdb` files; they contain local build paths.

**Release builds and the symbol store:** the original projects run a symbol-store post-build step. If it fails, remove it in Project Settings > Build Events > Post-Build Event, or install the Windows SDK debugging tools and add them to `PATH`. This note is from the original release.

**Source encoding:** many original client and server files use the Big5 code page, and some (for example `Server\NetGameServer\MainProc\Global.cpp`) are UTF-16. Edit them with an editor that keeps the encoding.

## 1.13 Applying data changes (reload cycle)

The client and the server read the same tables in `C:\Runewaker\Resource\data`. These tables are **exported from the `ObjectData` database** by Object Søul (or the original ObjectEdit). The database is the source of truth.

| Change | Steps |
|---|---|
| Objects, skills, items, strings (ObjectData) | Edit in Object Søul > export > in game `/gm ? ReloadObj` (server) and `/reloadobj` (client) |
| Server Lua (`Resource\LuaScript`) | Save the file > `/gm ? ReloadPlot` |
| Client Lua (`Resource\cliluascript`) | `/ReloadCliScript` |
| Interface (`Resource\interface`) | Images update live (hot reload); XML/Lua with `/reloadui` |
| Graphics settings | Live in the Advanced Graphics tab; some need a restart (marked "(restart)") |
| New zone | See [2.3.2](#232-new-zone-vitris-964) |

`ReloadObj` reloads only the zone process your character is in.

## 1.14 Troubleshooting

| Symptom | Check |
|---|---|
| Servers stop right after start, log shows database errors | Mixed Mode enabled? TCP 1433 enabled? Password encoded and entered in **both** `Global.ini` files? Login `romuser` mapped to all databases (run the setup script again)? |
| "Keine Verbindung zum RA Server Controller" | Service installed (`install.bat`) and running? |
| Client cannot connect | Account, ServerList, Switch, Proxy, Master and at least zone 1 online? `RuneDev.ini` Ip/Port correct? |
| Black screen or crash at start on old GPUs | Set `[Renderer] Backend=d3d9` in `Resource\RuneVisual.ini` |
| Cooldowns ten times too long | `Zone.exe` in `Server` and `ServerBG` are different builds |
| Loading screen at a zone border | Neighbouring zone server not running |
| Interface broken after editing Lua | Open the error window or read `Resource\UiErrors.txt` |
| GPU hang | Start with `RUNE_DX12_DRED=1` and read `Resource\RuneDX12.log` |

Logs: `Server\Log\`, `ServerBG\Log\`, `Resource\RuneDX12.log`, `Resource\RuneWeather.log`, `Resource\RuneGranny.log`, `Resource\loading_trace.txt`, `Resource\UiErrors.txt`.

---

# Part 2 – Feature reference

## 2.1 Graphics engine (DirectX 12)

The original engine was pure Direct3D 9. This version adds its own DirectX 12 backend and a complete modern effect chain. **All new graphics effects exist only on the DX12 backend.**

All options are stored in **`C:\Runewaker\Resource\RuneVisual.ini`** (grass: `RuneGrass.ini`, thunder and rain sound: `RuneWeather.ini`). Almost all of them can be changed in the game under **System > Advanced Graphics Settings** (see [2.5.10](#2510-advanced-graphics-settings-tab)).

In the tables below, **Default** is the value the engine uses when the key is missing, and **Shipped** is the value in the shipped ini.

### 2.1.1 DirectX 12 renderer

The new backend implements the subset of the Direct3D 9 interfaces the engine uses, on top of Direct3D 12 ("D3D9-on-D3D12"). Engine logic, resource pools and state caching stay unchanged.

- **Render thread:** rendering runs on its own thread beside the game thread.
- **Shader translation:** all 51 original HLSL shaders are compiled at run time (SM 5.0). The 24 assembler shaders (vs/ps 1.1, ps 2.0) are translated, and the fixed-function texture stages are generated as shaders. Alpha test, vertex fog, VPOS/VFACE and the half-pixel offset are emulated.
- **Disk caches:** compiled shaders and pipelines are stored in `Resource\RuneDX12Cache\` (`pipelines2.bin`). Recorded pipelines are warmed up at start.
- **Memory:** placed resources in shared heaps, dynamic buffers as upload-page slices, lazy texture upload on first use. This removed periodic 7 ms spikes.
- **No "device lost":** a reset happens only on a resolution change.
- **Fallback:** if no D3D12 device can be created, the engine uses Direct3D 9 (without the new effects).
- **Measured:** about 250–310 FPS standing at 1440p on an RX 7900 XTX. The original D3D9 path gave about 187.

| Key | Values | Default | Notes |
|---|---|---|---|
| `[Renderer] Backend` | `dx12` / `d3d9` | dx12 | Restart required. Overridden by env var `RUNE_RENDERER` |

Hotkeys (DX12):
- **Ctrl+F9** toggles the shadow passes.
- **Ctrl+F10** dumps the next frame (shaders, textures, terrain readback) to `RuneDX12Cache\dump`.

Developer environment variables: see [4.6](#46-environment-variables-and-command-line).

### 2.1.2 Post-processing chain

One pass chain per frame, before the interface, so the UI stays sharp:

> scene copy → ambient occlusion (SSAO) and optional screen-space sun shadows → depth-aware blur → bloom → composite (AO, bloom, highlight roll-off, filmic curve, time-of-day mood, vignette, dither, height fog, aerial perspective, sun shafts, enhanced sky) → TAA or FXAA → contrast-adaptive sharpening

| Key | Meaning | Default | Shipped | Range |
|---|---|---|---|---|
| `[Quality] Anisotropy` | Anisotropic filtering of world textures | 16 | 16 | 1–16 |
| `[Post] Enabled` | Master switch of the whole chain (also HDR, FSR, AO, fog) | 1 | 1 | 0/1 |
| `SSAO` | Ambient occlusion | 1 | 1 | 0/1 |
| `SSAORadius` | AO radius (engine units, about 10 cm each) | 6 | 26 | 1–40 |
| `SSAOStrength` | AO darkness | 1.0 | 0.30 | 0–3 |
| `SSAODistance` | AO fades out up to this distance | 900 | 3200 | 50–5000 |
| `Bloom` | Glow around bright areas | 1 | 0 | 0/1 |
| `BloomStrength` | Glow amount | 0.35 | 0 | 0–2 |
| `BloomThreshold` | Brightness at which glow starts | 0.72 | 0.94 | 0–0.98 |
| `HighlightRolloff` | Soft roll-off instead of clipping (SDR only) | 0.7 | 0.82 | 0–1 |
| `FXAA` | Single-frame anti-aliasing (when TAA is off) | 1 | 1 | 0/1 |
| `Sharpen` | Contrast-adaptive sharpening | 0.35 | 1.0 | 0–1 |
| `SunShafts` | Light shafts | 1 | 0 | 0/1 |
| `SunShaftStrength` | Shaft intensity | 0.45 | 1.37 | 0–2 |
| `Vignette` | Darker screen corners | 0.22 | 0.26 | 0–1 |
| `Dither` | Noise against colour banding | 1 | 1 | 0/1 |
| `HeightFog` | Valley fog relative to the player's ground | 1 | 0 | 0/1 |
| `HeightFogDensity` | | 0.0018 | 0.01 | 0–0.05 |
| `HeightFogFalloff` | | 0.012 | 0.1 | 0.0005–0.2 |
| `HeightFogMax` | Maximum fog amount | 0.55 | 0.75 | 0–1 |
| `HeightFogBase` | Base height relative to the player's ground | -25 | -500 | -500–500 |
| `AerialPerspective` | Distant terrain fades to the sky colour | 0.22 | 0.02 | 0–1 |
| `AerialDistance` | | 2200 | 20000 | 100–20000 |
| `SoftParticles` | Particles fade where they touch geometry | 1 | 0 | 0/1 |
| `SoftParticleDistance` | | 6 | 55.5 | 0.5–100 |
| `FoliageDepth` | Leaves are written to depth so fog, AO and shafts see them | 1 | 1 | 0/1 |
| `TAA` | Temporal anti-aliasing (not used while temporal FSR runs) | 1 | 1 | 0/1 |
| `TAABlend` | Share of the new frame | 0.1 | 0.30 | 0.03–1 |
| `TimeOfDayMood` | Warm sunrise and sunset, cool nights | 1.0 | 1.60 | 0–2 |
| `Filmic` | Filmic tone curve | 0.6 | 0.54 | 0–1 |

The environment variable `RUNE_POST=0` disables the chain.

### 2.1.3 World colour grade

A final colour pass on the 3D world (not on the UI).

| Key | Default | Shipped | Range |
|---|---|---|---|
| `[WorldColor] Enabled` | 1 | 1 | 0/1 |
| `Saturation` | 1.12 | 1.19 | 0–2 |
| `Vibrance` (boosts only dull colours) | 0.10 | 1.00 | 0–1 |
| `Contrast` | 1.025 | 1.085 | 0.5–1.5 |
| `Brightness` | 1.01 | 1.005 | 0.8–1.2 |

The environment variable `RUNE_COLORGRADE=0` disables it.

### 2.1.4 HDR

- **Stage 1, FP16 world (`[HDR] Enabled`):** the world renders into a 16-bit float target. Fire, magic, sun and bloom keep values above 1.0 and roll off softly instead of clipping. The output is still SDR.
- **Stage 2, HDR output (`[HDR] Output`):** when Windows HDR is on for the monitor the window is on, the swap chain switches to scRGB (16-bit float). The world is mapped to nits; the UI is drawn separately and composited at paper-white brightness. The decision is made again when the window moves to another monitor or is resized.

| Key | Meaning | Default | Shipped | Range |
|---|---|---|---|---|
| `[HDR] Enabled` | FP16 world | 0 | 1 | 0/1 |
| `Output` | Real HDR output (restart) | 1 | 1 | 0/1 |
| `PaperWhite` | Nits for white surfaces and the UI | 200 | 430 | 80–500 |
| `PeakNits` | Highlight limit, 0 = value reported by the monitor | 0 | 200 | 0–10000 |

HDR output with upscaling works only with temporal FSR (3.1/4). FSR 1 is SDR-only.

### 2.1.5 Upscaling: AMD FSR 1, FSR 3.1, FSR 4 and dynamic resolution

The world renders at a lower internal resolution and is upscaled; the UI always draws at full resolution.

- **FSR 1:** spatial upscaling (EASU + RCAS).
- **Temporal FSR 3.1 / 4:** loaded from the AMD FidelityFX DLLs next to `Client.exe` (`amd_fidelityfx_loader_dx12.dll`, `amd_fidelityfx_upscaler_dx12.dll`). Temporal FSR replaces TAA. Any failure falls back to FSR 1; the reason is written to `RuneDX12.log`.
- **Per-character motion vectors:** players, NPCs, monsters and mounts get their own motion vectors, so they do not ghost.
- **Mip bias:** world textures get a negative mip bias so they stay sharp at lower render scales.
- **Dynamic resolution:** steps of 10 % between `RenderScale` and `DynamicMin`, driven by GPU time only, so a CPU-limited frame rate never lowers quality.
- **Cost:** about 0.5 ms (FSR 3.1) and 1.55 ms (FSR 4) GPU time on an RX 7900 XTX. FSR 4 is meant for RDNA 4 cards.

| Key | Meaning | Default | Shipped | Range |
|---|---|---|---|---|
| `[Upscale] RenderScale` | % of window size. 100 = off. Presets: 77 Ultra Quality, 67 Quality, 59 Balanced, 50 Performance | 100 | 100 | 50–100 |
| `Sharpness` | Sharpening after upscaling | 0.9 | 1.0 | 0–1 |
| `Mode` | 1 = temporal FSR, 0 = FSR 1 | 1 | 1 | 0/1 |
| `Version` | 3 = FSR 3.1, 4 = FSR 4 | 3 | 3 | 3–4 |
| `ObjectMotion` | Per-character motion vectors | 1 | 1 | 0/1 |
| `DynamicResolution` | | 0 | 1 | 0/1 |
| `DynamicMin` | Lowest render scale | 67 | 90 | 50–100 |
| `DynamicTargetFPS` | Target, 0 = use `[Display] MaxFPS` | 0 | 150 | 0–1000 |

### 2.1.6 Lighting and shadows

- **Per-pixel lighting** for terrain, static models (houses, rocks, trees, props) and characters (including dye variants), with relief derived from the colour textures and specular highlights. The original lighting was per vertex. Switching is live.
- **Sun shadow maps (new):** every shadow-casting draw is rendered again from the sun. A static shadow cache redraws terrain and buildings only when the sun or the shadow area moves enough; otherwise only animated characters are redrawn.
- **Screen-space sun shadows:** contact shadows from the depth buffer. Off by default (they depend on the view angle).

| Key | Default | Shipped | Range |
|---|---|---|---|
| `[Lighting] Terrain` | 1 | 1 | 0/1 |
| `TerrainRelief` | 0.35 | 3.0 | 0–3 |
| `TerrainReliefDistance` | 600 | 5000 | 50–5000 |
| `ReliefShading` | 0.85 | 0 | 0–1 |
| `TerrainSpecular` | 0.12 | 0.43 | 0–3 |
| `Objects` | 1 | 1 | 0/1 |
| `ObjectRelief` | 0.25 | 3.0 | 0–3 |
| `ObjectReliefDistance` | 500 | 3700 | 50–5000 |
| `ObjectReliefShading` | 0.7 | 0 | 0–1 |
| `ObjectSpecular` | 1.0 | 1.75 | 0–3 |
| `Characters` | 1 | 1 | 0/1 |
| `CharacterRelief` | 0.12 | 0 | 0–2 |
| `CharacterReliefShading` | 0.6 | 1.0 | 0–1 |
| `CharacterSpecular` | 1.0 | 3.0 | 0–3 |
| `ShadowMaps` (restart) | 1 | 1 | 0/1 |
| `ShadowMapSize` (512/1024/2048/4096, restart) | 2048 | 512 | 512–4096 |
| `ShadowMapDistance` | 450 | 910 | 100–2000 |
| `ShadowMapStrength` | 0.6 | **0** | 0–1 |
| `ShadowMapBias` | 1.5 | 0 | 0–20 |
| `SunShadows` | 0 | 0 | 0/1 |
| `SunShadowStrength` | 0.35 | 0 | 0–1 |
| `SunShadowLength` | 40 | 240 | 10–1000 |
| `SunShadowThickness` | 8 | 86 | 1–500 |
| `SunShadowDistance` | 1500 | 4000 | 50–10000 |

**Note:** the shipped ini has `ShadowMapStrength=0`, so shadow maps are calculated but invisible. Raise this value (for example to 0.6) to see them.

### 2.1.7 Enhanced water

- Screen-space reflections of shore, trees and buildings, with the sky colour where nothing is reflected.
- Refraction with per-channel absorption: clear shallows, then turquoise, then deep blue.
- Sun glitter, fine ripples near the camera and a foam band at the shore.
- Smooth waves at any speed; adjustable wave speed.
- Optional blending of the zone's original water colour.
- Fixed: a flickering white line along water chunk borders.

| Key | Meaning | Default | Shipped | Range |
|---|---|---|---|---|
| `[Water] Enhanced` | 0 = original water (restart) | 1 | 1 | 0/1 |
| `FoamWidth` | Shore foam width | 5 | 50 | 0–50 |
| `Clarity` | See-through distance | 30 | 172 | 1–500 |
| `SunGlint` | | 1.0 | 0.85 | 0–3 |
| `Detail` | Fine ripples | 0.5 | 1.0 | 0–1 |
| `Reflections` | Reflection amount | 0.85 | 1.0 | 0–1 |
| `MapColor` | Share of the zone's own water colour | 0.2 | 0.0 | 0–1 |
| `WaveSpeed` | 1 = original | 1.0 | 0.35 | 0.2–3 |

### 2.1.8 Sky, wind and foliage

- **Enhanced sky:** sun disk with halo, back-lit clouds and a warm horizon at sunrise and sunset. Hidden when overcast, foggy or indoors.
- **Wind:** trees, bushes and plants sway with gusts, leaves flutter, and sunlight shines through leaves.

| Key | Default | Shipped | Range |
|---|---|---|---|
| `[Sky] Enhanced` | 1 | 0 | 0/1 |
| `[Sky] Strength` | 1 | 3 | 0–3 |
| `[Wind] Enabled` | 1 | 0 | 0/1 |
| `[Wind] Strength` | 1 | 3 | 0–3 |
| `[Wind] LeafFlutter` | 1 | 3 | 0–3 |
| `[Wind] LeafTranslucency` | 0.5 | 1.1 | 0–2 |

Both are switched off in the shipped ini.

### 2.1.9 View distance, objects, animation rate, camera, cursor

| Key | Meaning | Default | Shipped | Range |
|---|---|---|---|---|
| `[World] ViewDistance` | Far plane (original maximum 3000). 0 = game option | 0 | 4500 | 0–4500 |
| `[World] ObjectDistance` | Small and medium objects stay visible N times farther | 1.5 | 4 | 0.5–4 |
| `[World] ObjectFade` | Fade-in band instead of hard pop-in | 0.12 | 0.5 | 0–0.5 |
| `[World] AnimationRate` | Skeleton updates per second, 0 = every frame (saves CPU at high FPS) | 0 | 144 | |
| `[Camera] ZoomSpeed` | Mouse-wheel zoom speed | 1 | 5 | 0.1–5 |
| `[Display] CursorScale` | Larger, filtered mouse cursor (ini only) | 1 | 1.35 | 1–4 |

### 2.1.10 Frame limiter

An evenly paced frame limiter on the render thread.

- `[Display] MaxFPS`: 0 = off, values below 30 are raised to 30. Shipped: 144.
- In the game: **System > Display > Frame Rate Limit** (Unlimited, 30, 60, 75, 90, 120, 144, 160, 165, 200, 240), also on the login screen. Applies immediately.
- The environment variable `RUNE_MAXFPS=<5..1000>` overrides it.

### 2.1.11 3D grass

Real grass blades grow automatically on terrain materials recognised as grass. They bend in the wind, move aside for up to 4 characters walking through them, get snow and let sunlight through.

- **GPU path (DX12):** compute shaders generate the blades per patch; everything is drawn with one indirect draw call, with frustum culling per patch.
- **CPU fallback** (D3D9 or `GPU=0`): patches are built on worker threads.
- Changing a setting rebuilds the grass around the player without a restart.

| Key (`RuneGrass.ini [Grass]`) | Meaning | Default | Shipped | Range |
|---|---|---|---|---|
| `Enabled` | | 1 | 1 | 0/1 |
| `GPU` | GPU generation | 1 | (1) | 0/1 |
| `TuftBlades` | Blades per tuft | 9 | 9 | 3–12 |
| `Spacing` | Tuft spacing (lower = denser) | 2.4 | 1.8 | 1.8–8 |
| `Height` | | 2.8 | 1.3 | 1–12 |
| `BladeWidth` | | 0.60 | 1.5 | 0.15–1.5 |
| `WindStrength` | | 0.38 | 0.36 | 0–1.2 |
| `Translucency` | | 0.8 | 0.25 | 0–3 |
| `DrawDistance` | Fades out from 80 % | 650 | 1200 | 120–1200 |
| `PrebuildDistance` | Hidden pre-build band | 0.6 × Draw | 2000 | 50–2000 |
| `BuildPatchesPerFrame` | | 2 | 3 | 3–8 |
| `AdditionalTextures` | Extra texture-name fragments, `;`-separated | "" | "" | |

Environment variables: `RUNE_GRASS=0` (off), `RUNE_GRASS_GPU=0` (CPU path).

### 2.1.12 HD textures

An optional HD override layer:

- For world textures (`texture\`, `model\`), the engine first looks for `Resource\hd\<same path>.dds`, then the normal file. Broken or unsupported files fall back to the original.
- Interface/skin overrides are accepted only when marked (the `RUHD` marker with the original size in the DDS header), so layouts keep their logical size. The `RUPS` marker requests pixel-snapped sampling.
- BC7 (DX10-header) DDS files are supported on DX12; D3D9 skips them.

| Key | Default | Shipped |
|---|---|---|
| `[Textures] HD` (restart) | 0 | 1 |

Current content: 666 world textures (about 1.1 GB, the Logar / Wailing Mountains area) and 220 interface textures (about 157 MB). More can be produced with the HD texture tools (see [3.4](#34-hd-texture-pipeline)).

#### Extending the HD layer

The HD layer is meant to grow. Everything in `Resource\hd` overrides the original file with the same path, so new zones and interface art can be added one file at a time; nothing original is changed, and deleting a file from `Resource\hd` brings the original back.

**More zones (world textures)** – the fastest way is the automatic pipeline:
1. Close the client.
2. Run `C:\RunesOfMagicDev\Tools\TextureUpscale\Start-HD-All.cmd` and pick "choose folders".
3. Select the zone folders, e.g. `texture\element\<zone name>` and the matching `model\` folders, and start. Progress is stored per file; the same command resumes an interrupted run.
4. The results go straight to `Resource\hd\…`. Start the client with `[Textures] HD=1` and compare (`Compare-Textures.ps1` makes before/after sheets).

Tips: do one zone at a time and check it in game before the next. Keep the maximum at 2048 px; larger files cost VRAM without visible gain. Normal, gloss and mask maps are only interpolated by design, so leave them to the pipeline.

**Interface art and hand-picked textures** – best results came from **ChatGPT** (image generation). It was used for the interface redesign in this project (masters in `Resource\interface\_HD`) and gave the cleanest and most consistent results of the tools tried. Recommended workflow:
1. Export the original: `RuTexUpscale.exe export <original.dds> rgb.png alpha.png`.
2. Give ChatGPT the PNG and ask for a faithful redraw, for example: *"Redraw this game UI texture at 4× resolution. Keep the exact layout, proportions, borders and transparent areas; do not add or move elements; no text; same colours."* For a restyle, describe the style and attach one finished master as a reference, so every frame matches.
3. Check the result: same aspect ratio as the original, clean transparent edges, nothing shifted. Save it as the master in `Resource\interface\_HD\<frame>\<name>-HD.png`.
4. Pack it: `RuTexUpscale.exe pack <original.dds> <rgb.png> <alpha.png|-> Resource\hd\interface\<same path>.dds <width> <height>` (split RGB and alpha with any image editor; the tool keeps the original block format and builds the mips).
5. Interface overrides need the `RUHD` marker with the **original** size, or the game ignores them. From `SourceCodeVS2019\Tools\RuneForge`: `python -c "from pathlib import Path; from runeforge.gen.hd_full import stamp_size; stamp_size(Path(r'C:\Runewaker\Resource\hd\interface\<path>.dds'), <orig width>, <orig height>)"`.
6. Changes under `Resource\hd\interface` are picked up while the game runs.

Keep the masters: they are the source for later edits, while the DDS files are only the packed result.

### 2.1.13 Performance work (engine internals)

- **Job system:** a worker pool (hardware threads − 2, from 2 to 12) for grass builds, coverage maps and parallel texture copies. `RUNE_JOBS=0` runs everything inline.
- **Animation (Granny) cache:** every 32-bit `.gr2` file used to be converted on each read (100–310 ms per 10 s on the game thread). Now each file is converted once and stored in `Resource\RuneGr2Cache\`. Result: 2.5–7 ms per 10 s. `Client.exe -gr2warmup` pre-builds the cache. `RUNE_GR2CACHE=0` disables it.
- **Asynchronous texture binding:** characters coming into view no longer stall for about 9 ms. `RUNE_SYNC_TEXTURES=1` restores the old behaviour.
- **AnimationRate** limit and **static shadow cache** (see above).
- **Interface hot reload** (see [2.5.7](#257-interface-hot-reload)).

### 2.1.14 Measurement and diagnostics

- **Frame log:** `RUNE_FRAMELOG=1` writes `FrameLog_<date>_<time>.csv` with one row per frame. It covers CPU sections, draw calls, GPU timestamps (scene, grass, post, FSR, UI), render-thread wait, resource creation, animation and network. Analyse only rows with `window_active=1`. While it runs, `RuneQueue.log` and `RuneInstance.log` are written too.
- **Hitch profiler:** active with the frame log. It samples the game thread's call stack every 1 ms during frames over 8 ms and writes `RuneHitch.log` (function names come from `Client.pdb` if present). `RUNE_HITCHLOG=0` disables it.
- **Dev Monitor** in the game: `/dev` (see [2.5.5](#255-dev-monitor-dev)).
- `loading_trace.txt`: loading phases, terrain stages, decompression totals, zone handoffs.

## 2.2 World, weather and loading

### 2.2.1 Map weather (shared by all players)

A new weather system: clear, cloudy, rain, storm with lightning and thunder, snow and fog.

- **Server driven:** the state is replicated to every client in the zone room (no new network packets). Everyone sees the same weather and the same lightning strikes at the same moment.
- **Rain and snow** stop at roofs (a ground/roof height grid around the camera) and are tinted by the scene light.
- **Shelter detection** muffles rain under roofs and indoors.
- **Wet ground:** full rain soaks the ground in about 40 s; it dries in about 4 minutes.
- **Snow cover** builds in about 3 minutes of full snow and melts in about 10 minutes (faster in rain).
- **Lightning:** branched bolts 300–1300 units away with flashes of the environment light.
- **Thunder:** delayed by distance, near and far sound sets, volume falloff, follows the Master and Environment volume sliders.
- **Snow footprints:** characters leave footprints in snow (up to 1024, filled by fresh snow over time). They appear only on real terrain, not on bridges or steep slopes.

GM command (see [2.4.4](#244-gm-weather)):
```
/gm ? weather clear|cloudy|rain|storm|snow|fog|reset|status|lightning [strength 0..100] [fade 0..120 s] [duration 0..86400 s]
```

Sound settings in `Resource\RuneWeather.ini` (read at start):

| Key | Meaning | Default | Shipped |
|---|---|---|---|
| `[Thunder] Enabled` | | 1 | 1 |
| `Volume` | On top of the effects volume | 0.5 | 0.5 |
| `FadeOut` | Seconds of fade at the end | 1.5 | 1.5 |
| `MaxLength` | Cut-off in seconds (0 = whole file) | 0 | 5 |
| `HalfVolumeDistance` | | 450 | 550 |
| `MinVolume` | | 0.12 | 0.15 |
| `SoundSpeed` | Units per second (delay) | 450 | 450 |
| `NearDistance` | Near/far sound threshold | 450 | 600 |
| `NearSounds` / `FarSounds` | `;`-separated list relative to Resource; loose files override fdb | `sound\weather\thunder.mp3` | 4 files each |
| `[Rain] Enabled` | | 1 | 1 |
| `Sound` | | `sound\weather\rain.mp3` | same |
| `Volume` | | 0.35 | 0.35 |
| `Fade` | Seconds | 2.5 | 2.5 |
| `IndoorVolume` | | 0.3 | 0.3 |
| `ShelteredVolume` | | 0.6 | 0.6 |

The log is `Resource\RuneWeather.log`.

### 2.2.2 Seamless world (no loading screen at zone borders)

Walking or riding across a zone border on the same continent map no longer shows a loading screen. The client keeps its position, and objects of the old zone are held for 3 s to avoid flicker. The handoff takes about 62 ms.

Continents with seamless borders:

| Map | Zones |
|---|---|
| `world.wdb` | 1–12, 358 |
| `world_2` | 15–21 |
| `world_3` | 13–14 |
| `world_4` | 22–26 |
| `world_5` | 27–30 |
| `world_6` | 32–33 |

The neighbouring zone server must be running. NPCs beyond the border appear only after you cross it.

### 2.2.3 Faster loading screens

Portals and teleports between continents load much faster: 4.3–4.6 s went down to 1.4–2.2 s.

- The loading screen closes once the ground near the player and all world objects are loaded; far terrain keeps streaming.
- The server is told "ready" early, so players and NPCs load in parallel.
- Streaming stays at full speed for a few seconds after the screen closes.
- New look: full-screen zone picture, game logo, slim animated progress bar with percentage, status text and tips.

| Key (`RuneVisual.ini [Loading]`, read at every load) | Meaning | Shipped |
|---|---|---|
| `EarlyServer` | Terrain stage at which the server is told ready (1 = original) | 0.25 |
| `CloseAt` | Stage at which the screen may close (1 = original) | 0.5 |
| `TailBoost` | Seconds of full streaming after closing | 3 |
| `CloseNear` | Radius for "near ground + objects", 0 = off | 1500 |

## 2.3 Gameplay and content

### 2.3.1 New class: Sealbreaker (Siegelbrecher)

| Property | Value |
|---|---|
| Class ID | **12** (`EM_Vocation_Sealbreaker`, token `SEALBREAKER`) |
| Race | Dwarf only (7th class in character creation, CreateRole 760022) |
| Resource | Rage (like Warrior/Champion) |
| Special resource | **Sigils**, up to 6, shown in the PSI bar (works like Warlock PSI) |
| Skills | 144 skills, IDs 852299–852442 (16 class skills, 8 general, 120 elite) |
| Elite keys | 120 key items, IDs 640001–640120 |
| Icons | `interface\Icons\siegelbrecher\*.dds` (ImageEx 806721–806864) |
| Other IDs | FightArg 301024/301025, EqWearSkill 12, LearnMagic 590012, magic base copies 626328–626471 |

Class skills (852299–852314): Siegelhieb, Bindendes Zeichen, Runenschnitt, Angriffssiegel, Schutzsiegel, Siegelbruch (852304), Runenpanzer, Resonanzschlag, Siegelrückgewinnung, Gebundener Wille, Zersplitterung, Runenverankerung, Doppelgravur, Uralte Bindung, Meister des Bruchs, Vollkommener Siegelbruch.

**Elite skills** are unlocked with key items, which are hooked into the existing "proof of progress" quest flow:
- Each class pair has 10 keys. Index 1–8 are for levels 15–50, index 9–10 for levels 60 and 70.
- Pairs exist with Warrior (1), Rogue (3), Mage (4), Priest (5), Warlock (9) and Champion (10), in both directions.
- Base IDs with Sealbreaker as main class: 640001, 640021, 640041, 640061, 640081, 640101.
- Base IDs with Sealbreaker as secondary class: 640011, 640031, 640051, 640071, 640091, 640111.
- Code: `SB_EliteKeyBase` / `SB_EliteKey(main, sub, index)` in `Resource\LuaScript\02248.lua`.
- Side fix: `voc_lv` in `00651.lua` and the constants in `00016.lua` were also broken for Warlock and Champion; both are fixed.

GM test commands:
- `/gm ? ChangeJob`
- `/gm ? GMMaxSkills`
- `/gm ? SpellMagic %t_id 852304` (casts Siegelbruch on the target)
- `/gm ? ShowKeyItem`

Status: skill effects are cloned from existing templates. The sigil buffs (A/B/S) and the Siegelbruch combo script are not built yet, and there is no elite quest NPC.

### 2.3.2 New zone: Vitris (964)

| Part | Value |
|---|---|
| Map | `Resource\wdb\world\world_own_Vitris.wdb` |
| Server ini | `Server\Zone_964.ini` (ZoneID=964, ZoneName=Vitris) |
| Database | `ObjectData.ZoneObjectDB` guid 750964 + string "Vitris" |
| Controller | `ZONE_964 [Vitris]` in `RAServerController.xml` |
| Content | Empty map, no NPCs placed yet |

**How to add a new zone:**
1. Create the map with a zone descriptor and zone trigger (Creator Søul adds a full-map zone automatically when saving).
2. Add a row to `ObjectData.ZoneObjectDB` (guid 750000 + zone ID) and a string `Sys<guid>_name`. Set **`outputlanguage = -1`**; with 0 the server crashes while loading.
3. Export the tables so that `Resource\data\zoneobject.db` contains the zone.
4. Create `Server\Zone_<id>.ini` (copy an existing one and change `ZoneID`, `ZoneName`, `BaseIni`).
5. Append the zone **at the end** of `RAServerController.xml`, then press "Config neu laden" in the monitor.

### 2.3.3 Chronicle of the Zone (quest completion item)

| Property | Value |
|---|---|
| Item ID | **299980** "Chronicle of the Zone" |
| Server script | `UseZoneQuestCompletionItem` (native Lua function) |
| How to get | `/gm ? Give 299980` |

The item completes all unfinished quests of the current zone, including quests for other classes and races:
- Each quest is accepted and handed in through the normal quest code, so quest scripts run and the normal rewards are given (always the first choice reward).
- Progress is saved after each step.
- It pauses when the bag or the quest log is full and continues by itself.
- It stops on a zone change; rewards already given stay.
- The item is reusable.

### 2.3.4 Backpack with 12 pages (360 slots)

- Every character has **12 bag pages with 30 slots each** (360 slots). The original had 6 pages, partly rented. Nothing has to be rented any more.
- `_MAX_BODY_COUNT_` = 420 (60 special slots + 12 × 30).
- The page order is stored in the existing client data with a `BAG12` header. Old layouts are converted page by page; items are never moved.
- New bag window, see [2.5.14](#2514-obsidian--antique-gold-redesign).

### 2.3.5 Flying mounts

Mounts can fly when their ride buff has `MagicObjectDB.effect1` bit **0x1000** (Fly) together with the ride bit (`effect` 0x200000).

- **Space** in the air takes off; Space again climbs.
- **X** (sit/stand key) sinks.

Flying mounts in the database (ride buff IDs): 501980 Little Demon 5000, 623391 Little Demon 2000, 502557 / 505066 Pegasus, 503672 / 505065 Black Pegasus, 505480 Flame, 505481 Star, 506174 Storm Hippogriff, 506176 Flying Rune Disk (item 206946), 506239 Military Hippogriff, 507975 Thunder Hippogriff, 507984 Aurelius, 507988 Spinel Chimera, 507989 Sapphire Chimera, 507990 Flame Rynus.

To make another mount fly, set the bit in Object Søul and export `magicobject.db`. There is no fly animation yet; the run and idle animations are shown in the air.

### 2.3.6 Smoke flight (free flight as black smoke)

- **Hold Space** longer than the hold time (default 350 ms) to dissolve into smoke and fly. A short tap is still a normal jump.
- **Left mouse:** free look while the flight heading stays.
- **Right mouse drag:** steer with the camera, including up and down.
- **Release Space:** you reappear and fall if you are in the air.
- Not possible while mounted, dead, attached, rooted or feared.
- Speed is fixed (not affected by run speed or buffs).
- **Off by default.** A GM switches it on per map instance; see [2.4.6](#246-smoke-flight-and-smoke-travel-settings).

Three visual styles: 0 Körpernebel (body mist), 1 Schattenflug (shadow flight), 2 Dunkler Sturm (dark storm). Each has smoke puffs, wisps and small black lightning bolts.

### 2.3.7 Smoke travel (recorded flight routes)

Travel NPCs offer a dialog option (for example "Travel with Style"). The player then flies a recorded route as black smoke.

- It crosses zone borders without stopping or a loading screen when both zones share the same map.
- The return route is generated automatically and offered by the destination NPC.
- Routes are recorded by GMs in the World Editor, see [2.4.6](#246-smoke-flight-and-smoke-travel-settings).
- Data: `Server\SmokeRoutes\zone_<N>.txt`, shared by all zone servers and reloaded automatically when the file changes.
- Shipped routes: "Logar - Varanas" (zone 1) and a test route in zone 2.

### 2.3.8 Cooldown V2

- Skill cooldowns count in **tenths of a second** on server and client (`BaseData.Coldown`). The server counts down every 100 ms, and the global cooldown from weapon speed is sent to the client.
- Fixes skills that looked ready but could not be used for 1–2 seconds.
- The cooldown text rounds seconds up, shows tenths below 3 s and flashes when a real cooldown (≥1.5 s) ends.
- **Both `Zone.exe` (Server and ServerBG) must be this build**, or cooldowns become ten times longer.

### 2.3.9 New emote: Middle Finger

| Property | Value |
|---|---|
| Command | `/middlefinger` |
| Table_Motion | GUID 33, MotionID 219 |
| Icon | `interface\icons\emo_middlefinger.dds` |
| Strings | `EMOTE_33_*` ("Middle Finger", "%s shows %s the middle finger.") |
| Behaviour | Held like `/kneel` (states 219/220/221 begin/loop/end); moving ends it |

To support it, the human and dwarf skeletons got new finger bones (`Bip01 L/R Finger3` and `Finger31`). All 528 human and dwarf motions were updated and about 530 hand meshes were re-weighted.

**Adding a new emote:**
1. Add the engine state and mime.
2. Insert the motion entry into the ACT (before the ACT tail).
3. Add a `Table_Motion` row and the `StringDB` entries.
4. Add a 64×64 icon.
5. Export with Object Søul.

### 2.3.10 Second password removed

The second password is never asked anywhere: login, character select, item shop, gifts, auction house, mail, trade, house energy, dyeing, item-to-item and the Lua check.

- Master server: `NetSrv_Master_Login_Child.cpp` sets the check to OK.
- Game server: 14 checks are disabled.
- Client: `CGameMain::CheckSecondPassword()` returns true (marker `RW_NO_SECOND_PASSWORD`).

### 2.3.11 Enemy combat values in the tooltip

Hovering an attackable living mob within 300 units shows four extra rows:
- Physical defence (PDEF) and magic defence (MDEF).
- Physical crit chance and magic crit chance. The crit rows also show your own crit rating in brackets.

Values come live from the server (packets 4500/4501). The client asks at most every 750 ms; the server accepts at most one request per 500 ms per connection. "Loading" or "unavailable" is shown instead of fake zeros.

## 2.4 GM features

### 2.4.1 New and changed GM commands

Typed as `/gm ? <Command>`. New commands have English help texts in `/gm ? help`.

| Command | Level | Syntax / effect |
|---|---|---|
| `weather` | GameMaster | `weather <mode> [strength] [fade] [duration]`, see [2.4.4](#244-gm-weather) |
| `apparition` | GameMaster | `apparition on\|off <speed 30..600> <hold-ms 150..1500> <smoke 20..100> [style 0..2]` – smoke flight for this map instance |
| `bossforge` | GameMaster | `bossforge begin\|part\|commit\|delete <id> [hex]` – sent by the BossForge window |
| `smokeroute` | ManageLV ≥ 11 | `list \| get <id> \| test <id> \| anchor s\|e <guid> \| spawn s\|e <OrgID> \| delete <id> \| begin … \| points … \| ret … \| commit` – sent by the World Editor |
| `GotoMapPos` (extended) | GameVisitor | `GotoMapPos X Z [Y] [Zone]` – lands on the topmost walkable surface; can change zone and continent |
| `GMMaxSkills` | GameCreator, GM class | All skills of the GM class to max level at no cost, including the full catalog |
| `GMExtraValidate` | GameCreator, GM class | Read-only check of the skill catalog against the loaded magic data |
| `GMExtraCatalog` | GameCreator, GM class | Loads the catalog CSV into zone memory (grants nothing) |
| `GMExtraProbe` | GameCreator, GM class | Self-test of the skill bridge |

Client command: **`/gmcast <TargetID> <MagicID>`** (GM class) casts any skill of the GM catalog.

### 2.4.2 GM class with the full skill catalog

The GM class can see and use skills of **all classes**:
- At load time a catalog of up to 631 skills is built from every class (LearnMagic SP and normal skills; equipment and pet skills excluded, duplicates removed).
- The skill book shows them on the class tabs.
- Cast them with the skill book or `/gmcast`. `GMMaxSkills` sets max levels.
- Extra levels live in zone memory only and are not saved (by design).

| Data | Content |
|---|---|
| `ROM_World.GM_ExtraSkillCatalog` | 381 rows (MagicID, SkillName, MaxSkillLv) |
| `ROM_World.GM_ExpansionBatch` | 25 rows |
| `ROM_World.GM_ExtraSkills`, `GM_ExtraSkillLevels` | Prepared for saving, currently unused |
| `Server\GM_ExtraSkillCatalog_V5.csv` | 381 lines, read from `C:\Runewaker\Server` |

### 2.4.3 World map teleport

With the GM class, **middle-click** any spot on the world map. The character lands on the topmost walkable surface there, so never under the ground. This works across zones and continents; the target zone server must be running.

### 2.4.4 GM weather

```
/gm ? weather clear|cloudy|rain|storm|snow|fog [strength 0..100] [fade 0..120 s] [duration 0..86400 s]
/gm ? weather status
/gm ? weather lightning      one strike for everyone in the room
/gm ? weather reset          back to the zone's normal environment
```

German aliases also work: klar, bewoelkt, regen, gewitter, schnee, nebel, blitz.
- The weather applies per zone room (instance).
- A duration ends by itself; 0 = until reset.
- It is not kept after a zone server restart.

The World Editor tab "Wetter" does the same with buttons.

### 2.4.5 Item Workshop (create new items live)

`/itemworkshop` (GameCreator only, checked on client and server).

1. Load an existing weapon or armour (ID below 290000, not stackable) as the base.
2. Edit:
   - name and description
   - level, rarity (0–5, or 10 = Rainbow), refine level, tier
   - damage, magic attack, defence, magic defence
   - rune slots and 4 runes
   - 6 bonus stats (searchable by name)
   - quality and durability
   - soulbound / trade / lock / protect / ignore level limit
3. **Validate**, then **CREATE ITEM**.

Result:
- The server takes the next free ID in **290000–299999** and registers the item live.
- The item is written to `Server\ItemWorkshop.catalog` and `Resource\ItemWorkshop.catalog`, and one copy goes into the GM's bag.
- No restart or export is needed. Other players need the updated `Resource\ItemWorkshop.catalog`.
- The shipped catalog contains one example item (290000).

The draft, save and grant functions use the tables `ItemWorkshopDraft` / `ItemWorkshopGrant`. They are not in the database by default; run `C:\Runewaker\Tools\ItemWorkshop\schema.sql` against `ObjectData` to enable them.

### 2.4.6 Smoke flight and smoke travel settings

**Smoke flight per instance:**
- World Editor tab **"Smoke flight"**, or `/gm ? apparition on|off speed hold smoke [style]`.
- Defaults: style 2, speed 180, hold 350 ms, smoke 80 %.
- Valid until the instance or server resets.

**Recording a smoke travel route** (World Editor tab **"Reisen"**):
1. Choose the start NPC, or "Start-NPC hier" to spawn a travel NPC.
2. Record and fly the route; stop.
3. Assign the destination NPC.
4. Save.

There are also a test flight, a route list and delete.

Rules:
- At most 128 routes per zone.
- The first waypoint must be within 100 units of the start NPC.
- The destination must be on the ground.
- Names: up to 48 bytes; option text: up to 64 bytes.
- Not available in instances or parallel zones (zone ID > 1000).

### 2.4.7 BossForge (in-game boss fight creator)

A boss tactics editor that produces a Lua fight script on the server. It is built from the patterns of 20 original boss scripts.

**Open:** `/bossforge`, or World Editor > Details > "Boss fight …". "From target" reads the targeted NPC's existing scripts and turns them into an approximate blueprint.

**Guide pages:** Choose boss → Fight rules → Attacks → Build sequence → Test sequence → Save. An expert "Blueprint" view shows the full boss → trigger → condition → action graph (zoom and pan).

**Step assistant:** each step asks WHEN, WHAT and WHAT NEXT. The path view shows the sequence, for example "Step 1, 2, 3 … at exactly X % HP".

**Building blocks:**

| Type | Options |
|---|---|
| Triggers | pull, every N s, at N s, HP %, phase, death, reset, spell hit / wrong spell hit, buff on/off, adds dead, player dead, item used, counter, sequence (now/since), touch, manual |
| Conditions | buff, player buff, item, HP, counter, adds, players, time, once, cooldown, marked, stage; negation |
| Actions | cast, buff/unbuff, summon adds, messages (center/chat/yell), phase, pull, move, heal, immune/shield (HP lock), animation, despawn adds, spawn object, give/deal/take items, counters, step toggle, wait, kill boss, reset, hit scale, retarget, player HP, boss HP, teleport, scale, sound, hazard (hidden helper NPC casts an area effect every N s), mark, kill target, interrupt, leap, vanish, click object, countdown, run step, go to stage |
| Targets | boss, current target, random, all, nearest/farthest, in range, all but the tank, weakest, marked, outside radius, clustered, alone, triggering player |

Other features:
- **Exact HP gates:** the boss is locked at exactly X % until the gate fires.
- Enrage timer with buff.
- **Attack pool:** the NPC's own database spells are switched off unless "own spells" is chosen.
- **Step tester:** forces a condition or runs only the actions of a step; results come back as "BF-Test:" system lines.

**Saving:**
- "Save + attach to NPC" uploads the fight in chunks.
- The server checks the Lua syntax, writes `Resource\LuaScript\BossForge_<id>.lua`, runs it, and sets the NPC's AutoPlot to `BossForge_<id>`.
- `/gm ? ReloadPlot` updates running bosses.
- A local library of fights is kept per account (`BossForge_Library`).

Shipped fights: `BossForge_2.lua` (Gokhur, NPC 108818), `BossForge_4.lua` (Hellwatcher Darius, NPC 109991), `BossForge_5.lua` (test fight on test NPC 109993).

Limitations:
- Only spells count as hits (not melee auto-attacks).
- Bosses spawned before a runtime update keep the old logic until they respawn.

### 2.4.8 World Editor (GM panel)

`/we` or `/worldeditor` opens the new GM panel ("3.0.1 ALTGOLD GM").

| Tab | Purpose |
|---|---|
| Object | Select, move, rotate, scale and place objects; undo, revert, duplicate |
| Details | Object details; "Boss fight …" opens BossForge |
| Waypoints | Waypoints |
| Create | Create objects |
| Markers | Markers |
| Weather | Map weather for all players of the instance |
| Smoke flight | Smoke flight settings per map instance |
| Travel | Smoke travel route recording |

**Language:** the panel follows the client language: German, or English for every other language. The English texts are in `WorldEditorLang.lua`; `WE_LangForce = "DE"` or `"EN"` in that file sets a fixed language.

**Size and handles** (since version 1.1):
- "Size %" scales the selected object from 5 % to 2000 %. The size is stored as the length of the up vector (`vX`, `vY`, `vZ`) in `NPCData`, so no table changes are needed.
- The selected object shows handles for move, rotate and size. The three buttons below it switch between them. Hold Ctrl for fixed steps.
- Source: `Client\Ispania_English\Interface\GM\WorldEditor.cpp` and `WorldEditorGizmo.h`.

![Handles for move, rotate and size](docs/world-editor-handles.png)

**Portals:** the [portal guide](PORTALS.md) describes how to build a working portal, from reading the destination to the script, the object and the way back.

Extra commands:
- `/webook` opens the panel.
- `/wediag` shows diagnostics.
- `/weformat dds|tga` sets the skin texture format.
- `/worldeditor_alt` opens the original GM object editor.

Shift+drag on the corner grip scales the window (saved in `WorldEditorSettings`).

## 2.5 User interface

### 2.5.1 Interface Editor: `/hud`

Move, scale, fade and hide every HUD frame and window.

**Open:** `/hud`, `/hudedit`, or the **"Interface Editor"** button in the Esc menu. `/hud reset` puts every frame back at its default place.

**Markers:** each HUD frame and open window gets a marker.
- **Left-drag** moves the frame.
- **Mouse wheel** scales it (0.5–2.0, keeping its centre).
- **Right-click** resets it.

**Panel:**
- Scale −/+ and opacity −/+ (0.2–1.0).
- Nudge arrows (1 unit, 10 with Shift).
- Reset frame, Hide / Show again, Reset all, Done, "Action bars …".
- Options: "Snap to grid and screen edges" (8-unit grid, 10 px edge snap) and "Show frames that are hidden right now".
- **Frame list:** all frames, including closed windows; clicking an entry shows its marker.

**Covers 37 HUD frames:** player, target, target of target, focus, party, minimap, buffs, cast/warning/countdown bars, action bars 1–8, pet/extra/vehicle bars, XP bar, menu bar, quest tracker, aggro list, public encounter, raid, loot roll, popups, banner messages, battleground, tower defence, guild war, timer and score. Chat frames keep their own system.

**Saving:**
- The layout is saved per character (`HudEditor_Layout`).
- There are **4 account-wide profile slots** (`HudEditor_Profiles`).
- Positions are relative to the nearest screen corner or edge, so they survive resolution and UI-scale changes.
- The old ways of moving frames (Shift+right-drag, dragging a window title) still work and are taken over into the layout.

### 2.5.2 Eight action bars and the Action Bar Editor: `/bars`

- **8 action bars** with up to 20 buttons each (bars 5–8 and slots 81–160 are new), plus the pet bar and the extra bar. No server change was needed; old saves stay compatible.
- **Key bindings:** `ACTIONBAR5BUTTON1` … `ACTIONBAR8BUTTON20`. The key binding window lists all 8 bars.
- **Open:** `/bars`, `/actionbars`, "Action bars …" in the Interface Editor, or the button on the old action bar options page.

Per bar:
- On/off, buttons (1–20), buttons per row, size 50–200 %, spacing 0–16, opacity 10–100 %.
- **Show:** always / mouse-over only (also while dragging a skill) / in combat only / out of combat only. Changes fade smoothly.
- Hotkeys, macro names, item counts and a background that follows the bar's shape.

Global options: **Lock buttons**, **Hide empty buttons** (empty buttons reappear while dragging).

Buttons in the window: shape presets 12×1, 6×2, 4×3, 3×4, 2×6, 1×12; "Build shape …"; "Place on screen"; "Key bindings"; "Copy to all bars"; "Reset bar"; "Done".

Settings are saved per character (`ActionBars_Settings`). Bars 1–4 are also mirrored to the server-side setting.

### 2.5.3 Action Bar Builder ("Build shape …")

Builds any bar shape from blocks on a 16×10 grid (up to 20 blocks).

- Click an empty cell to add a button; hold the mouse button and move to paint several.
- Drag a block to move it (its skill moves with it). Dropping a block on another swaps them. Right-click removes a block.
- **10 stamps:** Line, Block, L, T, Cross, Ring, Diamond, Stairs, Arrow, Pyramid, with a size control.
- Clear all (skills stay), Back to simple rows, Place on screen.

### 2.5.4 Windows come to the front when clicked

The original UI engine had no "bring to front". Now every click on a window, and every window that opens, raises it to the top of its layer. Exceptions are the background and tooltip layers and frames covering 60 % or more of the screen.

### 2.5.5 Dev Monitor: `/dev`

A live performance window with graphs.

| Command | Effect |
|---|---|
| `/dev`, `/devmonitor` | Open or close |
| `/dev scale 1.2` | Window scale |
| `/dev reset` | Clear measurements |
| `/dev default` | Reset position, size and filters |

- Move by dragging; resize with the grip (260×160 up to 1600×1200).
- **Filter panel:** a value tile and a graph switch per metric; time range 15/30/60/150 s.
- **22 metrics:** FPS, 1 % low, 0.1 % low, frame time, single frames, max frame, CPU game, CPU main thread, CPU system, GPU usage, GPU game, GPU time, render scale, RAM, VRAM (used / budget), draw calls, CPU update, CPU animation, animated figures, CPU scene, CPU draw, present.
- FPS shows "current / cap" when a frame limit is set.
- Data is collected only while the window is open. Settings are saved in `DevMonitorSettings`.

### 2.5.6 Combat Log+: `/clog`

A readable, colour-coded combat log in chat.

- `/clog` or `/combatlog` opens the settings; `/clog on|off` switches it (off = original lines).
- **11 categories**, each with on/off and 10 colours: damage dealt, damage taken, heals cast, heals received, your pet, misses/dodges/resists/immune, absorbed damage, buffs gained, debuffs gained, mana/rage/focus/energy (off by default), everything else.
- Text style: Short / Sentence / Game text.
- Numbers: 1234 / 1,234 / 1.2k. "Hide below": all, 10, 100, 1,000 or 10,000.
- Options: time stamps, your name instead of "You", white numbers, coloured names.
- Tags: CRIT, DEVASTATING, COUNTER, PARRIED, BLOCKED, MISS, DODGE, IMMUNE, RESIST, NO EFFECT.
- Output goes to every chat tab with "Combat Log" enabled. There is a live preview in the settings.
- Saved account-wide (`CombatLogPlusSettings`).
- New UI event for addons: **`COMBATLOG_ENTRY`**.

Only lines that involve you or your pet are logged (a game rule).

### 2.5.7 Interface hot reload

- Background threads watch `Resource\interface` and `Resource\hd\interface`.
- **Images** (.dds/.tga/.png) are swapped live about 400 ms after saving.
- **XML/Lua/TOC** changes apply with `/reloadui`. With `HotReloadScripts=1` they reload automatically.
- `/reloadui` also drops cached interface textures.

| Key (`RuneVisual.ini [Interface]`) | Default |
|---|---|
| `HotReload` | 1 |
| `HotReloadScripts` | 0 |

### 2.5.8 Interface settings follow the character (UISync)

The account and character `SaveVariables.lua` files (window positions, addon and interface settings) are uploaded to the server as character data:
- every 10 minutes, and at zone changes (at most once a minute), only when something changed
- up to 64 KB compressed

At login, the server copy is applied when it is newer than the local file. Your layout follows you to another PC.

### 2.5.9 Loading screen

A full-screen zone picture, a dark shade at the bottom, the game logo, and a slim animated progress bar with percentage, status text and a tip. See also [2.2.3](#223-faster-loading-screens).

### 2.5.10 Advanced Graphics Settings tab

**System > Advanced Graphics Settings**, also on the login screen. It has about 100 controls with sub-tabs:

| Sub-tab | Content |
|---|---|
| Renderer | DX12 / D3D9, anisotropy |
| Upscaling | render scale, FSR 3.1/4 or FSR 1, sharpness, dynamic resolution |
| Colour | colour grade, saturation, vibrance, contrast, brightness, filmic curve, time-of-day mood, highlight roll-off, vignette, dither |
| HDR | rendering, monitor output, paper white, peak nits |
| Post-processing | TAA, FXAA, sharpen, SSAO, bloom, sun shafts, soft particles, foliage depth |
| Fog and atmosphere | height fog, aerial perspective, enhanced sky |
| Lighting | per-pixel terrain/objects/characters, shadow maps, screen-space sun shadows |
| World | view distance, object distance, object fade |
| Wind and plants | wind settings |
| Grass | `RuneGrass.ini` |
| Water | water settings |
| Controls | mouse-wheel zoom speed |

- Every option has a tooltip.
- Options that cannot work right now are greyed out, and the tooltip says why.
- "(restart)" options need a restart; all others apply live.
- The "default" column of the tab shows the engine defaults, not the shipped ini values.

### 2.5.11 Display additions

- **Frame rate limit slider** (System > Display and login settings).
- **Windowed Fullscreen** (borderless) mode. The resolution list is greyed out in this mode.
- **Cursor scale:** `[Display] CursorScale` (ini only).

### 2.5.12 Tooltip improvements

- Enemy combat values (see [2.3.11](#2311-enemy-combat-values-in-the-tooltip)).
- The tooltip follows the cursor and stays on screen.
- **Database ID footer** "ID: <n>" for items, titles, quests and units.
- German clients use "." as the thousands separator.

### 2.5.13 Rainbow rarity (item quality 10)

- Items of the new quality **10 ("Rainbow")** get an animated rainbow border in bag and equipment (24 frames, `interface\RainbowRarity\`), and an animated rainbow tooltip edge.
- Characters of the GM class get an animated rainbow name above their head.

### 2.5.14 Obsidian & Antique Gold redesign

A repaint of the whole interface in dark obsidian and matte antique gold. Small elements (buttons, icons) keep their original design, repainted in HD.

- **Modern bag:**
  - all 12 pages; the expanded view (940×754) shows all 360 slots at once in a 4×3 page grid
  - centred button row (goods, partner, magic box, garbage, refresh, expand)
  - centred currency row (gold, diamonds, rubies)
  - scales itself to fit small screens
- **Modern character window** (704×576):
  - evenly spaced tab rail
  - new stats page with Aggro (threat bonus) and Droprate (personal drop bonus)
- **Item Shop "Altgold":**
  - 3 views: Kompakt (list), Galerie (cards), Markthalle (cards with rotating 3D previews)
  - currency tabs, purchase history
  - search, sorting (Standard, price up/down, name)
  - paged categories
  - detail panel with 3D preview, quantity, buy and gift
  - a "recently viewed" strip
  - prices, password checks and transactions stay native
- **Repainted:** cast bar (gold, green for done, red for failed), login screens, target frame, loot, macro, minimap, health bars, player frame, skill book, dialog window and system settings.

PNG masters of the HD art are in `Resource\interface\_HD`; the game itself uses the DDS files in `Resource\hd\interface`.

### 2.5.15 Error window and Lua safety

**Error window:**
- New buttons: COPY CURRENT, COPY ALL, DELETE ALL ERRORS.
- It keeps up to 200 entries and merges identical errors.

**Client hardening:**
- Unprotected Lua calls were changed to protected calls (SaveVariables, macros, password callback, mail rank).
- **SaveVariables writer:**
  - handles reference cycles (used to crash the client), non-string keys and inf/nan
  - writes to a `.tmp` file first, then replaces the old file
  - a variable that fails is skipped instead of breaking the file
- **Error output:**
  - identical errors within 10 s are merged, at most 20 per second
  - all interface errors also go to `Resource\UiErrors.txt`
- A watchdog stops runaway scripts. A Lua panic writes a FATAL line.
- Broken XML (file, line, column) and missing templates are reported.

### 2.5.16 Login changes

- The user agreement is accepted automatically.
- **Test Login** button (see [1.8](#18-create-a-game-account)).
- No second password.
- **Custom login scene:** the client reads `Resource\wdb\login\loginscene.ini` (map, camera flight, character position and pose) and falls back to the built-in scene. It is created with Creator Søul (see [3.1](#31-creator-søul-map-model-and-npc-editor)).

---

# Part 3 – Tools

## 3.1 Creator Søul (map, model and NPC editor)

**Location:** `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\CreatorStudio40Standalone`
**Start:** `Start.cmd`, or `Dist\CreatorStudio40.exe`

A standalone editor that replaces the original Creator for maps, models, motions, rigging, NPC export, dungeons and the login scene.
- **Technology:** C++17, Direct3D 11, Dear ImGui, ufbx, Assimp 6.0.6 and the Granny SDK (built from source). No .NET or DevExpress.
- **UI languages:** German, English, Turkish (Settings > language, no restart).
- **Settings and data:** `%LOCALAPPDATA%\CreatorStudio40Standalone`: settings, recovery, imported models, logs, `Thumbnails.pack`, world working copies. The environment variable `CREATOR_SOUL_SETTINGS=<folder>` moves all of it. Rigs are saved in the `Rigs` subfolder of this settings folder.
- **Debug mode:** if the exe name contains "debug", input and UI state are logged and **F8** saves a marker with a screenshot.

**Interface:**
- One dockable layout for the Map, Model, Motion and Architecture editors.
- Panels: Hierarchy, Scene, Inspector, Project, Console, Animation, Actions.
- **Ctrl+K** opens the command palette (fuzzy search over commands, models and objects).
- **Camera:** WASD/arrows, Q/E or PgUp/PgDn for height, right mouse rotates, middle mouse pans, Shift = faster.
- **Tools:** V/G/R/T (select/move/rotate/scale), F focus, F6 camera position, Ctrl+O/S open/save, Ctrl+Z/Y undo/redo, Ctrl+I import, Esc cancels placement.
- **Asset browser:** thumbnails rendered in the background with a GPU atlas and a persistent cache.

**Maps and worlds:**
- Opens `.dsf`, `.cstudio` and `.wdb`.
  - `.wdb` worlds open in a streamed **world view**: view distance 480–6000, model cache up to ¾ of RAM.
  - **"Bereich hier bearbeiten"** loads up to 4×4 chunks for editing. Changes are kept in a working copy; the original file is never touched until you save.
  - WDBs up to 16×16 chunks (login maps, instances) open directly. **Ctrl+S writes into the file** (temp file, then `.bak`, then replace). Nothing is written if the client has the file locked.
- **New map dialog:** terrain map or cave dungeon; name, grid and chunk size, map size, LOD, splat resolution, origin, start height; target DSF, WDB or project. Up to 4.2 million terrain points.
- **Automatic world zone:** when a map without zones is saved, a full-map zone with lighting, fog, sun and sky is added, so the map is not dark in game.
- **Terrain:**
  - brushes: raise/lower, smooth, level, noise, masks, offset
  - texture painting with game textures, 6 falloff curves
  - droplet erosion over the whole map
- **Objects:** place, transform, duplicate, lock, align; replace or delete all instances in an area; per-instance animation clip; zone bits, detail class, "always visible", "locked", "event".
- **Zones and triggers:** per-time-of-day light, fog, sky, ambience and music.
- **Skybox browser:** built-in skies, 115 game skies, own DDS/PNG/JPG; 2:1 images are used as 360° panoramas.
- **Water:**
  - original tools: paint, remove, raise, lower, level, smooth, alpha, colour
  - new: **fill basin** (flood fill), **river** (point path that never flows uphill, optional riverbed digging), **waterfalls** with fog
- **Spawn points** (editor metadata) and a **path graph**.
- **Procedural map:** 8×8 to 32×32 chunks with border mountains, building plots, roads, passes and a reachability check. Reproducible from a seed.
- **Area builder ("Bauen"):** paint an area and choose a style: forest, rocks, village, town (optional wall with towers and gates), camp or flora. **Neu würfeln** rerolls the last build. The rules come from a survey of 71,483 objects in all 12 game worlds, and only game models are used.
- **Export:** `.cstudio`, DSF, new WDB, GLB, OBJ, PNG minimap.

**Login scene creator** (World > Game login scene…, German: World > Login-Szene des Spiels…):

![Camera flight](docs/login-scene-flight.gif)

The guide with pictures and all controls is in the [README](README.md#-login-scene-creator-animated-camera-flight). Technical details:
- **Export** writes `Resource\wdb\login\loginscene.ini`. The client reads it at start. "Built-in scene" renames it to `loginscene.ini.off`.
- **File format**, one entry per line:

```ini
wdb = wdb\login\login_ch6.wdb
ease = 1
spline = 1
pose = sit
; player = x y z yaw
player = 73.557 1319.211 200.459 -80.600
; camera = x y z pitch yaw roll zoom time
camera = 11.367 1138.488 -1149.735 4.011 55.290 0.000 8.000 0.000
camera = 129.267 1139.079 -1054.720 -2.292 57.583 0.000 8.000 0.500
```

- `x y z` of a camera line is the point it looks at, angles are in degrees, `zoom` is the distance to that point, and `time` is the number of seconds since the previous keyframe.
- `spline = 1` flies one continuous curve; `ease` is used without it. An empty `pose` means standing.
- Test: `--login-scene-test`. Pictures of the current flight: `--login-showcase` (update 1.1) writes them to `Dist\Reports\LoginShowcase`.

**Model import:**
- Ctrl+I or drag and drop.
  - FBX/OBJ via ufbx; glTF/GLB natively; .blend/.usd/.abc via Blender in the background
  - about 40 more formats via Assimp, with Blender as fallback
- Options: target height or scale, origin.
- **"Als ROS ins Spiel übernehmen"** writes a static model to `model\custom_models\<name>`.
- **ROS → GLB** for Blender, also from the command line:
  `CreatorStudio40.exe --convert-ros in.ros out.glb --resources C:\Runewaker\Resource [--skeleton rig.ros] [--animation x.ras]`

**Motion editor:** RAS clips, timeline, scrubbing, clip order.

**Auto-rig** (Animation tab, 6 steps: Model, Points, Rig, Polish, Save, In game):
- **Body profiles:**
  - human (game skeleton, 19 points plus optional fingertips, spine and shoulders)
  - craftsman/dwarf
  - quadruped (hellhound skeleton with paws, jaw, tail, optional flame points)
- Points are suggested automatically; symmetry; front/side/top views.
- **Weights:** heat diffusion ("Bone Heat"), seam separation.
- **Detail bones:** fingers (with thumb detection), cloth chains (skirt, robe, coat), face (jaw, brows).
- **Transfer weights from file rigs:** Mixamo, Rigify, Unreal, VRoid and Biped names.
- **Part marking:** weapons, rigid head/torso, cape, robe, jaw, tail.
- **Weight painting** with add/subtract/smooth/solid brushes, mirroring and test poses. Strokes are replayed on every rig.
- Game motions are retargeted as rotations only, so bone lengths stay the model's.

**Save as game NPC:** writes `model\character\npc\<n>\<n>.ros` (quadrupeds: `model\character\creature\<n>\`), `act_<n>.ros`, motions (30 fps, retargeted from the game motions) and textures (DXT1/5 with mips). Only folders created by the tool (marker `creator_soul_npc.json`) are ever overwritten.

**Test in game:**
- Enter the ACT path, name and size, then click once.
- Free IDs are taken in ImageObjectDB (570001–589999) and NPCObjectDB (100001–109999), and names are added in all languages.
- The client tables are patched.
- In game: `/gm ? CreateObj <id>`.

**Own dungeons:**
- **Generator:** 2–24 organic rock rooms with tunnels and branching; seed, roughness and size variation.
- **Floor plan editor:** draw rooms and corridors on a grid with floor and ceiling heights; reachability and step-height warnings.
- Texture painting.
- **Output:** `Dungeon.dsf`, `Dungeon.cstudio`, models and textures in `dungeon_generated\<ID>`, `wdb\dungeon\dgn_studio_<ID>.wdb` and collision.
- Command line: `--generate-dungeon <dir> --rooms N --seed S --roughness r --variation v`.
- Demos: `Dist\Dungeons\Hoehlenlabyrinth_Demo`, `Dist\Dungeons\Steingruft_Demo`.

**Architecture tab:** CSG building with subtractive bodies (room, corridor, arch, vault), additive bodies (block, pillar, stairs, ramp) and organic bodies (cave, tunnel, stalagmite). Game textures are applied by face direction.

**Self-tests:** `--rig-test`, `--login-scene-test`, `--builder-test`, `--arch-test`, `--dungeon-test`, `--gamenpc-test`, `--creator-parity-test`, `--skybox-test`, `--new-map-test`, `--stream-test`, `--content-census`.

**Build:**
- Requirements: VS 2022 C++, Windows SDK, the CMake component, and `vswhere` on PATH.
- Run `powershell -File Build.ps1`. It builds the icon, Granny (from `Libraries\Rune Engine\Tools\granny\source`), Assimp (static, from `Libraries\assimp\assimp-6.0.6`) and the exe.
- Other scripts: `Test.ps1`, `TestRosGlb.ps1`, `TestDungeon.ps1`, `Package.ps1`, `Release.ps1` (portable single-file exe).

**Not written natively:** navigation meshes, doodads, decals; generated dungeons have no navigation or instance registration.

## 3.2 Object Søul (game database editor)

**Location:** `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\ObjectSoul`
**Start:** `Start.cmd`, or `Dist\ObjectSoul.exe`

Replaces the original ObjectEdit. It edits all game data in the `ObjectData` database. **SQL is the only source of truth:**
- every edit is written immediately, read back and verified
- each write gets a console line: green = saved and checked, red = failed
- one click is one transaction

**Connection and login:**
- Default: Windows authentication to `127.0.0.1,1433`, database `ObjectData`. Override with `--server` and `--database`.
- An optional SQL login is stored in `%LOCALAPPDATA%\ObjectSoul\Connection.txt` (password encrypted).
- Log in with an account from `ObjectData.AccountDB` (the same accounts as the original ObjectEdit).
- Rights per column: write, read or hidden; admin can do everything.
- "Angemeldet bleiben" keeps you logged in (DPAPI). Datei > Konten und Rechte manages accounts.

**Interface:**
- Panels: Categories (31 tables), Objects (search by name or ID), Object, Help, Console.
- The simple view has four task tabs: Overview & Connect, Edit values, Texts & Preview, Content & History. "Alle Details anzeigen" shows every field.
- Every column of all 31 tables has a German label and explanation.
- Choice lists instead of bare number fields wherever the values are known (stat types, classes, races, factions, kill groups, title tabs and groups with the in-game names, NPC courage and escape, quest conditions, guild resources …). Fields that neither server nor client read are marked "ohne Wirkung" (no effect).
- The NPC table is shown as two categories: **Gegner (Monster)** (faction Monster or Enemy) and **NPCs (friedlich)** (all other factions). New objects get the faction of their list and are exported for all languages.
- Dropdowns for enums, clickable ID references (index over about 165,000 objects), back button. Chance fields are shown as 0–100 %.

**Features:**
- **Skill guide:** 5 questions (target, effect, link, condition and chance, check and save). Saved atomically with conflict detection; one Ctrl+Z undoes it all.
- **Link assistants:** link an effect to a skill; "effect on use/attack" for items creates the trigger skill.
- **Readable skill conditions:**
  - all 51 condition types in plain text
  - 3 groups × 4 effect slots, with an explanation of the server rule "first passing slot per group wins"
  - checks the server never implemented are marked red
- **Effect editor:** plain-text summary plus all sections:
  - base values, duration/stacking, 10 attribute slots
  - damage/heal, aggro, damage over time, shield
  - 58 state switches, 24 "disappears when" flags, 34 settings
  - transform/mount, teleport, summon, item, steal, script, revive
- **Text colours:** category tags `<KXXX>` resolved by the client. "Alle Texte einfärben" colours all texts (about 20,749 in under a second), with a TSV backup first; "Alle Farb-Tags entfernen" removes them.
- **In-game preview** of descriptions, with placeholders and numbers resolved like the client and a skill-level slider.
- **Description generator** for all 31 object types: up to 3 English variants (factual, atmospheric, compact) and quest texts.
- **Previews:**
  - icons everywhere
  - 3D model thumbnails (`ModelThumbs.exe`, with paperdoll assembly and weapons in hand)
  - animated effect previews (×0.25–×2)
- **Administration:**
  - change log with per-entry reset; deleted rows can be restored
  - create, copy (optionally with effect copies), delete and reset objects; "Wo wird das benutzt?" before deleting
  - global search (Ctrl+F) and filters (10 comparisons or raw SQL)
  - bulk changes (set, add, multiply, replace) with preview
  - CSV export/import with diff preview
  - system texts (37,987 texts without an object)
- **Game tables** (48 tables):
  - cell editing; duplicate and delete rows
  - "Prüfen" compares with `Resource\data`; "Geänderte übernehmen" writes only what differs
- **Lua scripts:**
  - syntax check of all server and client Lua with the game's Lua 5.1
  - script fields mapped to functions
  - problem list: syntax errors, duplicates, missing functions
- **Other tools:**
  - folder tree with drag and drop
  - loot list editor (100 slots; distribute evenly, merge duplicates, trim to 100 %)
  - NPC tools (placed positions, money formula)
- **Quests:**
  - quest chain map (tab "Inhalt & Verlauf"): up to 3 steps back and 3 forward, 6 quests per column, click opens a quest, blue line = shown next
  - givers
  - conditions exactly as the server checks them
  - preview of the four quest windows
  - "Folge-Quest anlegen" (create a follow-up quest)
- **Balancing:** chart of two fields, median, outliers, compare up to 8 objects. Also "Woher bekommt man das?" (drop sources).
- **Translations:** 24 language columns with statistics and per-language export. Optional DeepL auto-translation (own API key, placeholders protected, review list).
- **Learn lists editor** and **"Neuer Skill" assistant** (class, list, template, slot, icon, then description).
- **Export** of all tables and strings (`string_<lang>.db/.lua`, `loginstring`):
  - byte-identical to the original editor (4 weapons differ by 1 damage point because of float rounding)
  - atomic replace with backup
  - headless: `ObjectSoul.exe --export <dir>` (admin login)

After an export: `/gm ? ReloadObj` and `/reloadobj` in game.

**Settings:** `%LOCALAPPDATA%\ObjectSoul\` (connection, model preview cache, export backups). CSV exports go to `Documents\ObjectSoul`.

**Build:**
- Run `powershell -File Build.ps1`. Requirements: VS 2022 C++, Windows SDK, ODBC Driver 17.
- The export layer is compiled against the original ObjectEdit sources in `C:\RunesOfMagicDev\SourceCodeVS2005\Tools\ObjectEdit\ObjDataEdit\ObjDataEdit`.
- `tools\ModelThumbs\Build.ps1` links object files from the Creator Søul build, so **build Creator Søul first**.
- Self-tests: `TestInputs.ps1`, `TestDescriptions.ps1`, `TestPickers.ps1`, `TestWorkflow.ps1`; exe modes `--selftest-write`, `--object-test`, `--undo-test`, `--tables-test`, `--learn-test`, `--lua-test`, `--translation-test`, `--login-test`.

**Limitations:** no paperdoll colour tinting, no animated NPC previews, no record locking and no database backup/restore (use SQL Server for that).

## 3.3 RuneForge (Python library and Blender add-on)

**Location:** `C:\RunesOfMagicDev\SourceCodeVS2019\Tools\RuneForge`

Reads and writes game assets in pure Python (3.13 + numpy, both included in Blender 5.2). A Blender add-on provides the interface.

**Install:**
1. Run `install_addon.ps1`. It links the add-on into Blender's add-on folder (`%APPDATA%\Blender Foundation\Blender\5.2\scripts\addons\runeforge_blender`).
2. In Blender, enable **"RuneForge (Runes of Magic)"** and set the Resource folder in the add-on preferences.

**Formats:**
- **Read:**
  - ROS: models, hierarchies with skeleton and link points, portals, ACT with parts, anchors and texture variants
  - DDS: DXT1/3/5 and uncompressed
  - RAS: Granny GR2 animations
- **Write:**
  - static models; all 21,200 static game models round-trip byte-identically
  - DDS DXT1/5 with mips

**In Blender:**
- File > Import > Runes of Magic (.ros): model with skeleton, textures and optional motions.
- File > Import > Runes of Magic Motion (.ras): one action per motion.
- File > Export > Runes of Magic (.ros): static model to `model\custom\<name>` and `texture\custom\<name>`. Foreign folders are never overwritten.
- Sidebar (N) > **RuneForge**:
  - **Waffen-Generator:** head of one game weapon on the hilt of another, recolour, seed. "Ins Spiel übernehmen" registers the item in SQL and the client tables.
  - **Waffen-Schmiede:**
    - 7 weapon types, 8 themes (fire, ice, nature, arcane, holy, dragon, blood, void), 7 guard/head shapes
    - settings: wildness, ornament, glow, cut-outs, size, seed
    - writes glow and gloss maps and a glowing ACT
  - **Vorlagen-Schmiede:** catalogue of 2,273 weapon variants as a thumbnail grid (build with `tools\render_thumbnails.py`). Re-themes the original texture with automatic glow and gloss.
  - **NPC:**
    - load any NPC or creature as a template
    - attach your own mesh (Ctrl+P, automatic weights) or repaint it
    - "Variante würfeln" (seeded recolour and size)
    - "Als NPC exportieren" keeps the template's skeleton and animations; "Im Spiel anlegen" adds it to the game
  - **Im Spiel:** list of added objects with ready-to-copy GM commands.

After adding objects: `/gm ? ReloadObj`, `/reloadobj`, then `/gm ? Give <id>` or `/gm ? CreateObj <id>`.

**Command line and tests:** `cli\scan_ros.py`, `cli\roundtrip_ros.py`, `tests\test_core.py`, plus the `blender_*_check.py` scripts (headless).

## 3.4 HD texture pipeline

**Location:** `C:\RunesOfMagicDev\Tools\TextureUpscale`, `C:\RunesOfMagicDev\Tools\RealESRGAN`, `RuneForge\tools\hd_textures`

**`RuTexUpscale.exe`:**
- `export <in.dds> <rgb.png> <alpha.png>` exports the top mip as RGB and alpha PNGs.
- `pack <orig.dds> <rgb.png> <alpha|-> <out.dds> <w> <h> [wrap]` packs them back. It keeps the original block format, matches the mean colour, regenerates mips and has a wrap mode for tiling terrain.

**Scripts:**
- `Upscale-Textures.ps1` upscales a folder or list into Staging: Real-ESRGAN x4plus or anime model, scale 2 or 4, max 2048.
- `Install-Textures.ps1` installs the result (close the client first). It backs up to `C:\Runewaker\_TextureBackups\<time>`; `-Restore` brings the originals back.
- `Compare-Textures.ps1` makes before/after sheets.

**Whole-game run:** `Start-HD-All.cmd` opens a menu:
- whole game, choose folders, resume, status, rescan
- progress is stored per file, so runs can be resumed
- UI textures are enlarged faithfully without AI; normal/gloss/mask maps are interpolated
- output goes to `Resource\hd\…`; enable with `[Textures] HD=1`

## 3.5 Radiant Arcana Monitor and RA Server Controller

See [1.6](#16-install-the-server-controller-service) and [1.7](#17-start-the-servers).

- **Monitor source:** `SourceCodeVS2019\Tools\RadiantArcanaMonitorSoul` (.NET 8 WPF, version 2.0.0). An older variant is in `RadiantArcanaMonitorModern`.
- **Controller source:** `SourceCodeVS2019\Server\ServerController`. Fixes compared to the original:
  - force-kill timeout bug
  - 60 s stop timeout
  - exit commands are re-sent when a server registers while stopping
  - forced terminate also for attached processes

## 3.6 Smaller tools

| Tool | Location | Purpose |
|---|---|---|
| ServerInstall | `SourceCodeVS2019\Tools\ServerInstall` (C#, .NET Framework 4.8; build with `Build.ps1`, output `C:\Runewaker\ServerInstall.exe`) | One-click game and server setup, see [Quick setup](#quick-setup-serverinstallexe). Steps in `src\Engine.cs`, game package (pack, verify, unpack) in `src\Package.cs`, wizard in `src\MainForm.cs`, texts (English/German) in `src\Text.cs`, self-test in `src\SelfTest.cs`. The database script is embedded at build time from `SQL\scripts\Setup-Extended-Databases.sql` |
| UiGen | `C:\RunesOfMagicDev\Tools\UiGen\Build-AdvancedGraphicsXml.ps1` | Generates the Advanced Graphics tab (`sys_advancedgraphics.xml` / `_layout.lua`) from the item list in `sys_advancedgraphics.lua` |
| ObjectEdit (original) | `C:\RunesOfMagicDev\Tools\ObjectEdit` | Original database editor, kept as a fallback. `DevExpress.XtraTreeList.v6.2.dll` carries a 2-byte fix |
| RunewakerFDBExtract | `SourceCodeVS2019\Tools\RunewakerFDBExtract` | `RunewakerFDBExtract.exe model.fdb needle out.ros report.txt` – extracts one file from an FDB |
| RunewakerOBJ2ROS / ROS2OBJ | `SourceCodeVS2019\Tools\RunewakerOBJ2ROS`, `RunewakerROS2OBJ` | OBJ ↔ static ROS (source only, build with v142) |
| RunewakerNPC* | `SourceCodeVS2019\Tools\RunewakerNPC{Skeleton,Mesh,Converter,Complete,Combine,ACTBuilder}` | Early NPC pipeline: skeleton, skinned mesh, animation and ACT builders. Replaced by Creator Søul and RuneForge |

---

# Part 4 – Reference and code map

## 4.1 Client slash commands (new)

| Command | Function |
|---|---|
| `/hud`, `/hudedit`, `/hud reset` | Interface Editor |
| `/bars`, `/actionbars` | Action Bar Editor |
| `/dev`, `/devmonitor` (`scale <n>`, `reset`, `default`) | Dev Monitor |
| `/clog`, `/combatlog` (`on` / `off`) | Combat Log+ |
| `/we`, `/worldeditor`, `/webook`, `/wediag`, `/weformat dds\|tga`, `/worldeditor_alt` | World Editor (GM) |
| `/bossforge` | BossForge (GM) |
| `/itemworkshop` | Item Workshop (GameCreator) |
| `/gmcast <TargetID> <MagicID>` | Cast a catalog skill (GM class) |
| `/middlefinger` | Emote 33 |

Existing useful commands: `/reloadui`, `/reloadobj`, `/ReloadCliScript`, `/script <lua>`.

## 4.2 New Lua API (client)

| Area | Functions |
|---|---|
| Dev Monitor | `DevStats_Enable`, `DevStats_Sample`, `DevStats_History`, `DevStats_Reset`, `DevStats_Frames` |
| Action bars | `SetActionBarLocked`, `GetActionBarLocked`, `SetActionBarHideEmpty`, `GetActionBarHideEmpty` |
| Tooltips / combat info | `RequestUnitCombatInfo`, `GetUnitCombatInfo`, `ClearUnitCombatInfo`; tooltip methods `SetDatabaseID`, `GetDatabaseID`, `SetUnitDatabaseID` |
| Settings | `GetRuneIni(file, section, key, default)`, `SetRuneIni(file, section, key, value)` – only `RuneVisual.ini`, `RuneGrass.ini`, `RuneDev.ini` |
| Display | `SYS_DispSet_SetNeedToBeBorderless`, `IsBorderless` |
| GM | `GM_MapTeleport`, `WorldEditor_*` family (select, nudge, rotate, place, `WP_*` waypoints, `MK_*` markers, weather, smoke flight) |
| Item Workshop | `ItemWorkshopCanUse`, `ItemWorkshopRequest`, `ItemWorkshopGetResult`, `ItemWorkshopObjectName`, `ItemWorkshopSearch` |
| Diagnostics | `UiTestLog` |
| Events | `COMBATLOG_ENTRY` (globals `_cl_tpl`, `_cl_source`, `_cl_target`, `_cl_spell`, `_cl_who_s`, `_cl_who_t`, `_cl_res`, `_cl_value`, `_cl_absorb`) |

New server (zone) Lua functions: `UseZoneQuestCompletionItem`, `SetNpcLuaEvent(org, "OnAttackMagic", plot)`, `SetNpcDbSpells(npc, bool)`.

## 4.3 Network packet IDs (new)

| ID | Use |
|---|---|
| 4500 / 4501 | Enemy combat info request / reply |
| 4502 / 4503 | Item Workshop request / reply |
| 4504 / 4505 | Reserved (unused) |
| 4506 | Combat snapshot (combat log) |

Defined in `SourceCodeVS2019\Libraries\Union\PG\NetWakerPGEnum.h`. Weather, smoke flight and BossForge use existing channels (room values and GM commands).

## 4.4 Database IDs used by the extensions

| Range / ID | Content |
|---|---|
| 852299–852442 | Sealbreaker skills |
| 640001–640120 | Sealbreaker elite key items |
| 626328–626471 | Sealbreaker magic base copies |
| 806721–806864 | Sealbreaker icons (ImageEx) |
| 760022 | Sealbreaker CreateRole |
| 750964 | Zone Vitris (ZoneObjectDB) |
| 299980 | Chronicle of the Zone |
| 290000–299999 | Item Workshop items |
| 570001–589999 | Creator Søul "test in game" images |
| 100001–109999 | Creator Søul "test in game" NPCs |
| 105651 | BossForge hazard helper NPC |
| Table_Motion 33 | Middle Finger emote |

## 4.5 Configuration files

| File | Content |
|---|---|
| `Resource\RuneVisual.ini` | Renderer, post-processing, colour, HDR, upscaling, lighting, water, sky, wind, world, camera, display, loading, interface, textures |
| `Resource\RuneGrass.ini` | 3D grass |
| `Resource\RuneWeather.ini` | Thunder and rain sounds |
| `Resource\RuneDev.ini` | Language, server IP/port, version check, resource path, chat log (original) |
| `Resource\wdb\login\loginscene.ini` | Custom login scene (optional) |
| `Resource\interface\loginxml\TestLoginConfig.lua` | Test Login account |
| `Resource\ItemWorkshop.catalog`, `Server\ItemWorkshop.catalog` | Item Workshop items |
| `Server\Global.ini`, `ServerBG\Global.ini` | Database connection, paths, ports, GM settings |
| `Server\Zone_<id>.ini` | One file per zone |
| `Server\SmokeRoutes\zone_<N>.txt` | Smoke travel routes |
| `Server\GM_ExtraSkillCatalog_V5.csv` | GM skill catalog |
| `RA Server Controller\RAServerController.xml` | Services and zones the controller can start |
| `%APPDATA%\RadiantArcanaMonitor\settings.json` | Monitor settings |
| `Documents\Runes of Magic Dev\` | Client interface data: `SaveVariables.lua` per account and character, screenshots (folder name from `INTERFACE_SAVE_PATH` in `Client\Ispania_English\Interface\interface.h`) |
| `Server\ServerInstall-Passwords.txt` | Database passwords created by ServerInstall.exe (private) |
| `%LOCALAPPDATA%\CreatorStudio40Standalone\` | Creator Søul settings and data |
| `%LOCALAPPDATA%\ObjectSoul\` | Object Søul settings and caches |

## 4.6 Environment variables and command line

| Variable | Effect |
|---|---|
| `RUNE_RENDERER=dx12\|d3d9` | Renderer (overrides the ini) |
| `RUNE_DX12_THREADED=0` | No render thread |
| `RUNE_DX12_NOCACHE=1` | No shader/pipeline disk cache |
| `RUNE_DX12_WARMUP=0` | No pipeline warm-up |
| `RUNE_DX12_LAZYUPLOAD=0` | Upload textures immediately |
| `RUNE_DX12_SETLOD=1` | Honour D3D9 `SetLOD` |
| `RUNE_DX12_VERIFY=1` | Log terrain draws and read textures back |
| `RUNE_DX12_DEBUG=1` / `2` | D3D12 debug layer / plus GPU validation |
| `RUNE_DX12_DRED=1` | GPU crash breadcrumbs in `RuneDX12.log` |
| `RUNE_POST=0` | Disable post-processing |
| `RUNE_COLORGRADE=0` | Disable colour grade |
| `RUNE_FSR=<50..100>` | Override render scale |
| `RUNE_MV_TEST=1\|2` | Motion-vector diagnostics |
| `RUNE_MAXFPS=<5..1000>` | Frame limit |
| `RUNE_GRASS=0`, `RUNE_GRASS_GPU=0` | Grass off / CPU grass |
| `RUNE_JOBS=0` | Run jobs inline |
| `RUNE_PARALLEL_TEXCOPY=0` | Texture copies on the game thread |
| `RUNE_SYNC_TEXTURES=1` | Old synchronous texture binding |
| `RUNE_GR2CACHE=0` | Disable the animation cache |
| `RUNE_FRAMELOG=1` or `=<path>` | Per-frame CSV log |
| `RUNE_HITCHLOG=0` | Disable the hitch profiler |
| `CREATOR_SOUL_SETTINGS=<dir>` | Creator Søul data folder |

Command line: `Client.exe -gr2warmup` builds the animation cache and exits.

## 4.7 Code map – where everything lives

Paths below are relative to `C:\RunesOfMagicDev\SourceCodeVS2019` unless they start with `Resource\` (= `C:\Runewaker\Resource`) or `Server\` (= `C:\Runewaker\Server`).

### Source tree overview

| Folder | Content |
|---|---|
| `AllProject\` | Solutions: `AllProject.sln` (everything), `AllClient.sln` (client) |
| `Client\Ispania_English\` | Game client |
| `Server\NetGameServer\` | Zone server (`Zone.exe`) |
| `Server\MasterServer\`, `AccountAgent\`, `DataCenter\`, `PlayerCenter\`, `PartitionSrv\`, `ServerList\`, `WakerSwitch\`, `WakerProxy\`, `WakerGateway\`, `ChatServer\` | Other server processes |
| `Server\ServerController\` | RA Server Controller |
| `Libraries\Rune Engine\` | 3D engine (git repository) |
| `Libraries\Union\` | Code shared by client and server: packets (`PG\`), role data (`RoleData\`), weather/smoke (`Weather\`) |
| `Libraries\assimp\` | Assimp 6.0.6 source (for Creator Søul) |
| `Tools\` | Creator Søul, Object Søul, RuneForge, Arcana Monitor, converters |
| `ThirdParty\LuaJIT\` | Unused (an evaluated LuaJIT port; the interface needs Lua 5.0 semantics) |
| `_bin\` | Build output (created by the build) |

### Engine and graphics

| Feature | Where to change it |
|---|---|
| DX12 backend | `Libraries\Rune Engine\Rune\Direct3D12\RuD3D9on12_{Core,Device,Direct3D9,Draw,Resources,Threading,Post}.cpp`, `RuD3D9on12_Internal.h`, `Generate-D3D9Stubs.ps1` |
| Shader translation | `Rune\Direct3D12\RuDX12_ShaderTranslator.*`, `RuDX12_AsmTranslator.cpp`, `RuDX12_FixedFunction.cpp`; offline test `ShaderPort\Test\Build-And-Run.cmd` |
| Original shaders (lighting, water, weather) | `Rune\Direct3D\Shader\SM20EZ\RuShader_*_Source.h`, `RuShader_LiveLit.h`, `RuShader_SM20EZ_{Standard,Skin_Standard,Paperdoll}.cpp` |
| Post-processing, HDR composite | `Rune\Direct3D12\RuPostProcess.h` (settings + shaders), `RuD3D9on12_Post.cpp` |
| Colour grade | `Rune\Direct3D12\RuWorldColorGrade.h` |
| HDR swap chain | `RuD3D9on12_Resources.cpp` (`DecideHdr`) |
| FSR | `Rune\Direct3D12\RuFSR1.h`, `RuFSR4.inl`, `ThirdParty\FSR4\`, `ThirdParty\FidelityFX-FSR1\` |
| Dynamic resolution | `RuD3D9on12_Threading.cpp` |
| Frame limiter, cursor scale | `RuD3D9on12_Device.cpp` |
| Shadow maps | `RuD3D9on12_Draw.cpp`, `RuD3D9on12_Internal.h` |
| Water | `RuShader_Water_Source.h`, `Rune\Scene\Terrain\RuWorld_WaterBodyDescriptor.cpp` |
| 3D grass | `Rune\Direct3D12\RuD3D9on12_Grass.inl`, `Rune\Scene\Terrain\RuTerrainGrass_{Config,Core}.h`, `RuTerrainGrass.inl`, `Rune\Engine\Base\RuGrassGPU_Hooks.h` |
| Weather (client) | `Rune\Scene\Terrain\RuMapWeather.h`, `RuMapWeather_Core.h`, `RuWeatherSurface.h`, `RuThunder_Config.h`, `RuShader_MapWeather_Source.h` |
| Snow footprints | `Rune\Scene\Terrain\RuSnowTracks.h` |
| Object distance / fade | `Rune\Renderer\Plugin\RuRendererPlugin_VizCon.cpp` |
| Animation rate | `Rune\Scene\Base\RuHierarchy_GR2.cpp` |
| Animation cache (Granny) | `Rune\ExtLink\RuExtLink_Granny.cpp` |
| HD textures, BC7 | `Rune\Engine\Manager\RuEngine_ResourceManager.cpp`, `Rune\Engine\Texture\RuTexture_HD.h`, `RuTextureUtility.cpp`, `RuTexture_Proxy.cpp` |
| FDB archive reader (loose file first, then FDB) | `Tools\filepackage\cFilePackage.cpp` |
| Job system | `Rune\Core\Thread\RuJobSystem.h` |
| Frame log, hitch profiler, decompress stats | `Rune\Engine\Base\RuEngine_FrameStats.h`, `RuHitchProfiler.h`, `RuDecompressStats.h` |
| Loading stages | `Rune\Scene\Terrain\RuEntityOptimalTerrain.cpp/.h` |

### Gameplay and server

| Feature | Where to change it |
|---|---|
| GM commands | `Server\NetGameServer\MainProc\GMCommand.cpp/.h` |
| Sealbreaker class | Client: `GameControl.cpp`, `GameMain.cpp`, `rolesprite.cpp`, `WorldMap`, `AuctionFrame`, `CharacterCreate.cpp`. Shared: `Libraries\Union\RoleData\ObjectDataClass.cpp`, `RD_Check`, `RD_Normal`, `RD_ValueCal`. Data: ObjectData. Lua: `Resource\LuaScript\02248.lua`, `02746.lua`, `00651.lua`, `00016.lua` |
| Zone Vitris | `Server\Zone_964.ini`, `Resource\wdb\world\world_own_Vitris.wdb`, `ObjectData.ZoneObjectDB`, `RA Server Controller\RAServerController.xml` |
| Chronicle of the Zone | `Server\NetGameServer\NetWalker_Member\Net_Script\ZoneQuestCompletion.inl/.h`, `LuaPlot\LuaPlot.cpp` |
| 12-page bag | `Libraries\Union\RoleData\BagSlotMap.h`, `RD_ValueCal`; UI `Resource\interface\worldxml\BagModern.lua`, `bagframe.xml/.lua` |
| Flying mounts | Engine `CRuFusion_Actor::SetFlying`; client `GameMain` (`StartFlying`, `UpdateFlight`, `FlyDownStart`), `CRoleSprite::CanFly`; server `NetSrv_MoveChild` |
| Smoke flight | `Libraries\Union\Weather\Apparition*.h`, client `ApparitionSmoke.h`, GM command `apparition` |
| Smoke travel | Server `MainProc\SmokeRouteServer.cpp/.h` (called from `NetSrv_TalkChild.cpp`), shared `Libraries\Union\Weather\SmokeRoutes.h`, client `mainproc\SmokeRouteClient.cpp/.h`, data `Server\SmokeRoutes\` |
| Map weather (server) | `Libraries\Union\Weather\MapWeather.h`, `GMCommand.cpp` (`GM_Weather`), `NetSrv_OtherChild.cpp`, `MainProc\Global.cpp` (`ProcessMapWeather`) |
| Seamless zone handoff | Client `SmokeRouteClient::ZoneHandoff`, `CGameMain::SetPlayerCameraPos`, `netwaker_member\net_move\NetCli_MoveChild.cpp`, `Interface\WorldFrames\LoadingFrame.cpp/.h` |
| Map teleport | `Resource\interface\worldxml\worldmap.lua`, client `Interface\WorldFrames\RuGmMapTeleport.h`, server `GM_GotoMapPos` |
| GM skill catalog | `Libraries\Union\RoleData\GMExtra*.h`, `GMFullSkillCatalog631.h`, server `Net_Magic\NetSrv_MagicChild.cpp`, client `Interface\SkillBook\UI_SkillBook.cpp`, `Interface\WorldFrames\ChatEdit.cpp` (`/gmcast`) |
| Item Workshop | `Libraries\Union\RoleData\ItemWorkshop.h`, `ItemWorkshopRuntime.inl`; server `net_other\ItemWorkshopServer.inl`; client `ItemWorkshopClient.inl`, `ItemWorkshopLua.inl`; UI `Resource\interface\worldxml\Itemworkshop.lua/.xml`; schema and scripts `C:\Runewaker\Tools\ItemWorkshop` |
| Enemy combat values | `CombatInfoServer.inl`, `CombatInfoClient.inl`, `CombatInfoLua.inl`, client `UnitFrame.cpp`, UI `gametooltip.lua` |
| Cooldown V2 | Marker `COOLDOWN_V2` in 9 files (client and server); UI `Resource\interface\worldxml\cooldown.lua/.xml` |
| Second password removed | `Server\MasterServer\...\NetSrv_Master_Login_Child.cpp`, zone server checks (`false &&`), client `GameMain.cpp` / `NetCli_Login_Child.cpp` (marker `RW_NO_SECOND_PASSWORD`) |
| BossForge | UI `Resource\interface\addons\WorldEditor\BossForge*.lua/.xml`; runtime `Resource\LuaScript\BossForge_Runtime.lua`; fights `Resource\LuaScript\BossForge_<id>.lua`; server command `GMCommand.cpp`; AI flag `_DbSpellOff` |
| Emote | `Table_Motion`, `StringDB` (ObjectData), ACT files in `Resource\model\character\...`, icon `Resource\interface\icons\emo_middlefinger.dds` |
| Packet IDs | `Libraries\Union\PG\NetWakerPGEnum.h` |

### Interface

| Feature | Where to change it |
|---|---|
| Interface Editor | `Resource\interface\worldxml\hudeditor.xml/.lua` (in `worldxml.toc`) |
| Action bars | `Resource\interface\worldxml\actionbareditor.xml/.lua`, `actionbarframe.xml/.lua`, `actionbarbuilder.xml/.lua`, `bindings.xml`, `keydefineframe.lua`; client `Interface\...\ActionFrame.cpp/.h` |
| Bring to front | Client `ui\core\ui.cpp/.h` (`CUi::RequestRaise`, `ProcessRaise`), `uiframe.cpp` |
| Dev Monitor | Client `Interface\WorldFrames\DevMonitor.cpp`; addon `Resource\interface\addons\DevMonitor\` |
| Combat Log+ | Client `CombatMeter.cpp/.h`, `NetCli_MagicChild`; addon `Resource\interface\addons\CombatLogPlus\` |
| Hot reload, UISync, loading screen | Client `Interface\WorldFrames\LoadingFrame.cpp/.h`, `mainproc\GameMain.cpp`; textures `Resource\interface\Login\LoadingBar\modern_*` |
| Advanced Graphics tab | Client `Interface\WorldFrames\RuAdvancedGraphics.h`, `GameControl.cpp`, `Interface\Login\LoginParent.cpp`; UI `Resource\interface\worldxml\sys_advancedgraphics*.lua/.xml` and the `loginxml` copies; generator `C:\RunesOfMagicDev\Tools\UiGen` |
| Frame limit, borderless | `Resource\interface\worldxml\sys_fpslimit.lua`, `sys_resolution.lua`, `sys_settings.lua/.xml` (and `loginxml`); client `SYS_DisplaySettings.cpp` |
| Tooltips, ID footer | Client `ui\core\uitooltip.cpp`, `ui\core\lua\uiluatooltip.cpp`, `GameTooltip.cpp`; UI `gametooltip.lua/.xml`, `questbook.lua` |
| Rainbow rarity | UI `bagframe.lua`, `characterframe.lua`, `Resource\interface\RainbowRarity\`; client `GameTooltip.cpp`, `rolesprite.cpp` |
| Redesign | `Resource\interface\worldxml\BagModern.lua`, `charactermodern.lua`, `ItemMallModern.lua`, `itemmall.xml`, `castingbarframe.*`; art in `Resource\interface\...` and `Resource\hd\interface\`; PNG masters `Resource\interface\_HD` |
| Error window | `Resource\interface\worldxml\bugmessageframe.lua/.xml` |
| Lua safety | Client `interface.cpp`, `ui\xml\xmlui.cpp`, `xmllayout.cpp` |
| Login | `Resource\interface\loginxml\accountlogin.lua/.xml`, `TestLoginConfig.lua`; client `AccountLogin.cpp` (login scene) |
| World Editor | Client `Interface\GM\WorldEditor.cpp`; addon `Resource\interface\addons\WorldEditor\` |

### Tools

| Tool | Source | Program |
|---|---|---|
| Creator Søul | `Tools\CreatorStudio40Standalone\src` | `Tools\CreatorStudio40Standalone\Dist\CreatorStudio40.exe` |
| Object Søul | `Tools\ObjectSoul\src` | `Tools\ObjectSoul\Dist\ObjectSoul.exe` |
| ModelThumbs | `Tools\ObjectSoul\tools\ModelThumbs` | `Tools\ObjectSoul\Dist\ModelThumbs.exe` |
| RuneForge | `Tools\RuneForge` | Blender add-on |
| Radiant Arcana Monitor | `Tools\RadiantArcanaMonitorSoul` | `C:\Runewaker\RadiantArcanaMonitor` |
| ServerInstall | `Tools\ServerInstall\src` | `C:\Runewaker\ServerInstall.exe` |
| RA Server Controller | `Server\ServerController` | `C:\Runewaker\RA Server Controller` |
| HD textures | `C:\RunesOfMagicDev\Tools\TextureUpscale`, `Tools\RuneForge\tools\hd_textures` | `RuTexUpscale.exe`, `Start-HD-All.cmd` |
| Converters | `Tools\Runewaker*` | `x64\Release\*.exe` |

---

# Known issues and limitations

| Area | Issue |
|---|---|
| Graphics defaults | The shipped `RuneVisual.ini` has `ShadowMapStrength=0` (shadows invisible). Bloom, sun shafts, height fog, soft particles, enhanced sky and wind are switched off. `PeakNits=200` is lower than `PaperWhite=430` |
| Graphics | Multithreaded command recording is not built (one render thread). The D3D9 fallback has none of the new effects |
| HD textures | Only the Logar / Wailing Mountains area and part of the interface are included. No VRAM streaming |
| Test content | BossForge fight 5 and the RuneForge test objects (weapon 214843, NPC 109993, image 589900) are test content |
| Smoke travel | The shipped route "Logar - Varanas" has a dip at the zone 1→2 seam. Server messages are in German |
| Seamless world | NPCs beyond a zone border appear only after crossing. The neighbour zone server must be running |
| Flying mounts | No fly animation |
| GM skill catalog | Extra levels are not saved |
| Item Workshop | Draft/save/grant need `Tools\ItemWorkshop\schema.sql`. Weapons and armour only |
| BossForge | Only spells count as hits; most features tested offline |
| Combat Log+ | No party-member lines, no merging of damage-over-time ticks |
| Creator Søul | No native navigation, doodads or decals; generated dungeons have no navigation |
| Object Søul | No record locking; ModelThumbs needs a Creator Søul build to rebuild |
| TextureUpscale | `Build.cmd` / `Build_new.cmd` reference a DirectXTex copy that is not included; use the prebuilt `RuTexUpscale.exe` |
| Converters | `RunewakerNPCACTBuilder` and `RunewakerROS2OBJ` projects are named `RunewakerNPCMesh.vcxproj`; OBJ2ROS and ROS2OBJ have no prebuilt exe |
| Paths | Server configuration and several tools expect `C:\RunesOfMagicDev` and `C:\Runewaker` |

---

**Credits:** based on the public development release from 2020 – see `README.txt` for its authors and credits. Third-party components keep their own licences: AMD FidelityFX FSR (MIT), Assimp, ufbx, Dear ImGui, Real-ESRGAN, Granny SDK, DevExpress, and the fonts in `Resource\interface\addons\WorldEditor\Fonts`.
