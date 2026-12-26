# 🌀 Portals: from no portal to the right place

Many zones and dungeons of [update 1.1](UPDATE.md) have **no portal, or one that you cannot see**. You can add them yourself with a small text file and the World Editor. No programming tools and no compiling are needed.

This guide goes through the whole way: a place without a portal, up to a portal that brings you to exactly the spot you want, and back again.

**Contents:** [How it works](#how-a-portal-works) · [Before you start](#before-you-start) · [1 Destination](#step-1-get-the-destination) · [2 Script](#step-2-write-the-script) · [3 Test](#step-3-test-the-destination-without-a-portal) · [4 Place](#step-4-place-the-portal) · [5 Restart](#step-5-restart-the-zone-and-walk-in) · [6 Way back](#step-6-build-the-way-back) · [Dungeons](#dungeons-with-easy-normal-and-hard) · [Invisible portals](#the-portal-is-there-but-invisible) · [What is missing](#which-portals-are-missing) · [Problems](#something-does-not-work)

---

## How a portal works

A portal has two parts:

| Part | What it does | Where it is |
|---|---|---|
| **The object** | The glowing door you see. Alone it does nothing | Placed with the World Editor, saved in the database `ROM_GlobalDB`, table `NPCData` |
| **The script** | Notices a player at the door and sends them to a zone and position | A text file in `C:\Runewaker\Resource\luascript` |

They are connected by **one name**: the object has the field "Skript (AutoPlot)", and that field contains the name of a function in your script.

## Before you start

- You need a character with GM rights ([GM rights](DOCUMENTATION.md#110-gm-rights)).
- **Both zones must be running** in the server monitor: the one with the portal and the destination.
- The World Editor panel is in German. This guide gives the German button names with a translation.

You enter all lines that start with `/` in the chat, or paste them into a macro.

## Step 1: get the destination

Go to the spot where players should arrive.

- In the open world: **middle-click** on the world map (needs the GM class), or use the command.
- In a dungeon: use the command.

```
/gm ? zone 36 0 -885 333 -2781
/gm ? zone 184 -1 -149 613 -3570
```

The order is: **zone, room, X, Y, Z**. Y is the height. The room is `0` for the open world and `-1` for a dungeon.

Stand where the player should appear and **look in the direction the player should look**. Then run:

```
/script local x,y,z,d=WorldEditor_GetPlayerPos() DEFAULT_CHAT_FRAME:AddMessage(string.format("%.0f, %.0f, %.0f, %.0f",x,y,z,d))
```

The chat shows four numbers, for example `-885, 333, -2781, 210`: **X, Y, Z and direction**. Write them down together with the zone number.

> [!IMPORTANT]
> Keep at least **100 units** between the arrival spot and any other portal. Otherwise the next portal catches the player immediately and sends them back.

## Step 2: write the script

Create a new text file `C:\Runewaker\Resource\luascript\MyPortals.lua` with this content:

```lua
-- A door can fire several times in a row: only the first time within 5 seconds counts.
MyPortal_Last = MyPortal_Last or {};

function MyPortal_Once( player )
	local now = GetTickCount();
	local last = MyPortal_Last[ player ];
	if last ~= nil and now >= last and now - last < 5000 then
		return false;
	end
	MyPortal_Last[ player ] = now;
	return true;
end

function MyPortal_Go( player , zone , room , x , y , z , dir )
	if ChangeZone( player , zone , room , x , y , z , dir ) ~= true then
		ScriptMessage( player , player , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
	end
end

-- ===== Portal 1: to Enoch =====

-- This name goes into the portal object.
function MyPortal_Enoch()
	SetPlot( OwnerID() , "range" , "MyPortal_Enoch_Use" , 60 );
end

-- This happens when a player comes closer than 60 units.
function MyPortal_Enoch_Use()
	local player = OwnerID();
	if MyPortal_Once( player ) then
		--                   zone  room    X     Y      Z    direction
		MyPortal_Go( player , 36 ,  0 , -885 , 333 , -2781 , 210 );
	end
end
```

Put your own numbers from step 1 into the last `MyPortal_Go` line. For another portal, copy the block "Portal 1" and choose new names.

**Rules for the names**
- At most **30 characters**, only letters, digits and `_`.
- Every name may exist only once on the whole server. The server ignores upper and lower case here: `MyPortal_A` and `myportal_a` are the same name.
- `_Use` in the `SetPlot` line must match the name of the second function exactly.

Save the file as plain text (in Notepad: encoding ANSI or UTF-8, **not** UTF-8 with BOM).

## Step 3: test the destination without a portal

Go to the zone where the portal will stand and load the script:

```
/gm ? ReloadPlot
```

The answer must be "Reload Plot OK". Then call the second function directly:

```
/gm ? pcall MyPortal_Enoch_Use
```

You should arrive at your spot, on the ground, looking the right way. If not, correct the numbers and repeat this step. **Only continue when this works**: then every later problem can only be the object.

> [!NOTE]
> `ReloadPlot` only affects the zone you are in, and it stops all scripts that are running there, for example a boss fight.

## Step 4: place the portal

1. Go to the place for the portal and open the World Editor with `/we`.
2. Tab **Erstellen** (create): type the ID of a portal and press **Suchen** (search). Select the result.

   | ID | Look |
   |---|---|
   | `106137`, `106138`, `106139` | Dungeon door, three variants. `106138` is used for most new instances |
   | `106144` | Guild door style, used in Korris and Varanas |

   These objects have no real name in the list, so search for the number.
3. Tick **Dauerhaft speichern** (save permanently) and press **Vor mir erstellen** (create in front of me).
4. Click the portal. In the tab **Objekt**, set position, rotation and size (**Größe %**). The middle of the portal is its zero point: raise it with **Hoch** (up) about **40 to 45 units** above the ground, or it is half buried.
5. Tab **Details**:
   - **Skript (AutoPlot):** the first name from your script, here `MyPortal_Enoch`. Without brackets, without `_Use`.
   - **Sichtbar** (visible): **on**
   - **Schwerkraft** (gravity): **off**, otherwise the portal drops to the ground
   - **Drehen gesperrt** (rotation locked): **on**
   - **Angreifbar** (can be attacked) and **Bewegt sich** (moves): **off**
6. Check that **Dauerhaft speichern** at the bottom is ticked and press **Speichern** (save).

<p align="center"><img src="docs/world-editor-size.png" alt="World Editor panel, object tab" width="60%"><br><sub>Tab "Objekt" with position, movement, rotation and size</sub></p>

## Step 5: restart the zone and walk in

Restart the zone with the portal in the server monitor. The portal now starts its script by itself, as it will after every server start.

Log in again and walk into the portal. **Done: you arrive at the spot from step 1.**

## Step 6: build the way back

The way back is a second portal that stands in the destination zone. Repeat steps 1 to 5 the other way round:

1. Stand in front of the **first** portal, about 100 to 150 units away, look away from it and read the position.
2. Add a second block to `MyPortals.lua`:

```lua
-- ===== Portal 2: from Enoch back to where portal 1 stands =====
function MyPortal_EnochBack()
	SetPlot( OwnerID() , "range" , "MyPortal_EnochBack_Use" , 60 );
end

function MyPortal_EnochBack_Use()
	local player = OwnerID();
	if MyPortal_Once( player ) then
		MyPortal_Go( player , 2 , 0 , 1000 , 50 , -2000 , 90 );   -- replace with your own numbers
	end
end
```

3. Place a second portal in the destination zone with the script name `MyPortal_EnochBack`.
4. Restart the destination zone.

---

## Dungeons with easy, normal and hard

A dungeon is three zones: one number for hard, one for normal and one for easy. The function `All_ZONE_BOSS_IN123` already exists. It reads the difficulty that the player or the group has chosen and opens the right zone as an own instance.

```lua
-- Entrance: stands in the open world
function MyDungeon_In()
	SetPlot( OwnerID() , "range" , "MyDungeon_In_Use" , 60 );
end

function MyDungeon_In_Use()
	if MyPortal_Once( OwnerID() ) then
		--                   hard  normal  easy     X     Y       Z   direction
		All_ZONE_BOSS_IN123( 184 ,  185  , 186 , -149 , 613 , -3570 , 270 );
	end
end

-- Exit: stands inside the dungeon
function MyDungeon_Out()
	SetPlot( OwnerID() , "range" , "MyDungeon_Out_Use" , 60 );
end

function MyDungeon_Out_Use()
	local player = OwnerID();
	if MyPortal_Once( player ) then
		MyPortal_Go( player , 36 , 0 , -885 , 333 , -2781 , 210 );
	end
end
```

- The arrival position is the same for all three difficulties, because they use the same map.
- **Place the exit three times**, once in every one of the three zones. They have separate object lists.
- A dungeon without difficulties: use `MyPortal_Go( player , 257 , -1 , … )`. The room `-1` opens an instance.
- One portal with a list of destinations: see `Z221_MirrorGate_Init` in [`Z221_MirrorWorld3.lua`](update-1.1/new-files/Resource/luascript/Z221_MirrorWorld3.lua). It is the portal to the Mirror Worlds in Varanas.

### Example: the missing door to Vale of Rites (zones 178, 179, 180)

This one is really missing. Door objects already stand in zone 34 at `-2226, 475, 2895` (invisible) and in zone 178 at `614, 41, 660`. They contain the script names `ZONE_34_BOSS_IN_1` and `ZONE_34_BOSS_OUT_1`, but **these two functions do not exist**. So you only have to write them, with exactly these names:

```lua
function ZONE_34_BOSS_IN_1()
	SetPlot( OwnerID() , "range" , "ZONE_34_BOSS_IN_2" , 60 );
end

function ZONE_34_BOSS_IN_2()
	if MyPortal_Once( OwnerID() ) then
		All_ZONE_BOSS_IN123( 178 , 179 , 180 , X , Y , Z , DIR );       -- read inside zone 178
	end
end

function ZONE_34_BOSS_OUT_1()
	SetPlot( OwnerID() , "range" , "ZONE_34_BOSS_OUT_2" , 60 );
end

function ZONE_34_BOSS_OUT_2()
	local player = OwnerID();
	if MyPortal_Once( player ) then
		MyPortal_Go( player , 34 , 0 , X , Y , Z , DIR );               -- read in zone 34
	end
end
```

1. Read both arrival positions as in step 1 and replace `X , Y , Z , DIR`. Zone 178: `/gm ? zone 178 -1 614 0 660`. Zone 34: `/gm ? zone 34 0 -2226 420 2895`.
2. Make the door in zone 34 visible, see the next section.
3. Zones 179 and 180 have no door and no monsters yet. Place the exit there yourself with the script name `ZONE_34_BOSS_OUT_1`.
4. Restart zones 34, 178, 179 and 180.

## The portal is there, but invisible

Sometimes you are teleported although you see nothing: the object exists, but its switch "visible" is off.

**With the World Editor:** `/we` → tab **Objekt** → list **In der Nähe** (nearby). If the door is listed there, select it, tick **Sichtbar** in the tab **Details** and save.

**With the database**, if the World Editor does not list it. First look at the doors of the zone, here zone 34:

```sql
USE ROM_GlobalDB;
SELECT DBID, OrgObjID, Mode, AutoPlot, X, Y, Z
FROM NPCData
WHERE ZoneID = 34 AND IsDelflag = 0 AND AutoPlot LIKE '%BOSS_IN%';
```

An **even** number in `Mode` means invisible. Note the old value, then switch on only the "visible" bit, using the `DBID` you found:

```sql
UPDATE NPCData SET Mode = Mode | 1 WHERE DBID = 12345;   -- your DBID
```

Restart the zone afterwards. If the object has no picture at all (an invisible trigger), leave it alone and place a portal without a script in front of it.

## Which portals are missing

State of 26 December 2026. "Visible" means that a portal object with a picture stands there.

| Portal | State |
|---|---|
| Korris (35) → Ice Blade Plateau (181–183) and back | ✅ Visible, with script |
| Enoch (36) → Sun Temple (184–186) and back | ✅ Visible, with script |
| Vortis (37) → Tomb of Souls (187–189) and back | ✅ Visible, with script |
| Chassizz (38) → New Pantheon (254–256) and back | ✅ Visible, with script |
| Varanas (2) → Mirror Worlds III–V (221–229) | ✅ Visible, own addition with a list |
| Zone 34 → Vale of Rites (178–180) | ❌ Door invisible, script missing in both directions, no exit in 179 and 180 |
| Mirror Worlds VI and VII (230–235) | ❌ No entrance |
| Secret Library (312), Stumbling Knight Inn (314), Snow Mountain Mystery (316), Mysterial Room (362) | ❌ No entrance |
| Older dungeon entrances in zones 22 to 30 and 32 | ⚠ The scripts exist, but many entrances are only invisible triggers |

This list was made from the database. Not every door was tried in the game.

## Something does not work

| What you see | Reason and solution |
|---|---|
| "Zone is Not Open!", or you stay where you are | The destination zone is not running. Start it in the monitor |
| Walking into the portal does nothing | The name in **Skript (AutoPlot)** is not exactly the first function. Or the zone was not restarted after saving |
| `pcall` does nothing either | The script has an error or was not loaded. Run `/gm ? ReloadPlot` in this zone again and look at the message. A missing `end` or bracket is the usual reason |
| You are sent back immediately | The arrival spot is too close to the other portal. Move it at least 100 units away |
| You fall through the ground or arrive in the air | Wrong Y. Read the position again while standing on the ground |
| You look at a wall after arriving | Change the direction (0 to 359 degrees). Turn your character and read the position again |
| The portal is half in the ground | Raise it 40 to 45 units and switch **Schwerkraft** off |
| The portal disappears after a restart | **Dauerhaft speichern** was not ticked when you saved |
| It works in the hard version only | The object is missing in the normal and easy zone. Place it in each of them |
| "Command Error" in the chat | Server commands need the start `/gm ?` with spaces: `/gm ? ReloadPlot` |
