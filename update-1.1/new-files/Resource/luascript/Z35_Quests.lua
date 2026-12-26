-- Zone 35 (Korris): quest and object scripts
-- "guess" marks behaviour that the official data does not prove.

-- ---------------------------------------------------------------------------
-- common helpers
-- ---------------------------------------------------------------------------

-- quest is in the log and the key item for it is still missing
function Z35_QuestNeedsFlag( player, questID, keyItem )
	if player == nil or CheckID( player ) == false then
		return false
	end
	return CheckAcceptQuest( player, questID ) == true and CheckFlag( player, keyItem ) == false
end

function Z35_Message( player, text, color )
	ScriptMessage( player, player, 0, text, 0 )
	ScriptMessage( player, player, 1, text, color )
end

-- players within range of obj that have the quest
function Z35_QuestPlayers( obj, range, questID )
	local list = {}
	local found = SearchRangePlayer( obj, range )
	for i = 0, #found, 1 do
		if found[i] ~= -1 and CheckID( found[i] ) == true and CheckAcceptQuest( found[i], questID ) == true then
			table.insert( list, found[i] )
		end
	end
	return list
end

-- first object with this database id within range, or nil
function Z35_FindNpc( obj, range, orgID )
	local found = SearchRangeNPC( obj, range )
	for i = 0, #found, 1 do
		if found[i] ~= -1 and CheckID( found[i] ) == true and ReadRoleValue( found[i], EM_RoleValue_OrgID ) == orgID then
			return found[i]
		end
	end
	return nil
end

-- ---------------------------------------------------------------------------
-- altars: use the Incantograph (click quests, one key item each)
-- questID2 = daily version of the same quest or 0
-- ---------------------------------------------------------------------------

function Z35_AltarBefore( questID1, questID2, keyItem )
	local player = OwnerID()
	return Z35_QuestNeedsFlag( player, questID1, keyItem ) or ( questID2 ~= 0 and Z35_QuestNeedsFlag( player, questID2, keyItem ) )
end

function Z35_AltarAfter( questID1, questID2, keyItem )
	if Z35_AltarBefore( questID1, questID2, keyItem ) == true then
		SetFlag( OwnerID(), keyItem, 1 )
	end
	return true
end

function Z35_NPC124403_ClickBefore()	-- Shadow Altar
	return Z35_AltarBefore( 427453, 0, 549373 )
end

function Z35_NPC124403_ClickAfter()
	return Z35_AltarAfter( 427453, 0, 549373 )
end

-- Altar of the Dying Sea. The quest uses the same functions for the
-- Darkwind Talismans (124331): a clicked talisman vanishes for its revive
-- time, the altar can be used only while none of them is standing.
function Z35_NPC124404_ClickBefore()
	local player = OwnerID()
	local npc = TargetID()

	if Z35_AltarBefore( 427461, 0, 549374 ) == false then
		return false
	end
	if ReadRoleValue( npc, EM_RoleValue_OrgID ) == 124404 and Z35_FindNpc( npc, 200, 124331 ) ~= nil then
		Z35_Message( player, "[Z35_QUEST427461_01]", C_Red )
		return false
	end
	return true
end

function Z35_NPC124404_ClickAfter()
	if ReadRoleValue( TargetID(), EM_RoleValue_OrgID ) == 124404 then
		-- a talisman may have come back during the cast
		if Z35_NPC124404_ClickBefore() == false then
			return false
		end
		return Z35_AltarAfter( 427461, 0, 549374 )
	end
	return true
end

function Z35_NPC124405_ClickBefore()	-- Darkfell Altar
	return Z35_AltarBefore( 427466, 0, 549375 )
end

function Z35_NPC124405_ClickAfter()
	return Z35_AltarAfter( 427466, 0, 549375 )
end

function Z35_NPC124406_ClickBefore()	-- Altar in the Frost Camp
	return Z35_AltarBefore( 427501, 427538, 549380 )
end

function Z35_NPC124406_ClickAfter()
	return Z35_AltarAfter( 427501, 427538, 549380 )
end

function Z35_NPC124407_ClickBefore()	-- Altar in the Eye of Frost
	return Z35_AltarBefore( 427507, 427541, 549394 )
end

function Z35_NPC124407_ClickAfter()
	return Z35_AltarAfter( 427507, 427541, 549394 )
end

function Z35_NPC124408_ClickBefore()	-- Altar of the Frigid Wastelands
	return Z35_AltarBefore( 427511, 427543, 549395 )
end

function Z35_NPC124408_ClickAfter()
	return Z35_AltarAfter( 427511, 427543, 549395 )
end

-- ---------------------------------------------------------------------------
-- 427467 Why So Cooperative?: one document from each decoration
-- (which decoration holds which document: guess from the item texts)
-- ---------------------------------------------------------------------------

function Z35_NPC124333and34_Items( npc )
	local cyclopsPaper = 243446	-- Secret Cooperation Document
	local minotaurPaper = 243447	-- Oracle's Prophecy
	if ReadRoleValue( npc, EM_RoleValue_OrgID ) == 124333 then
		return cyclopsPaper, minotaurPaper
	end
	return minotaurPaper, cyclopsPaper
end

function Z35_NPC124333and34_ClickBefore()
	local player = OwnerID()
	local own, other = Z35_NPC124333and34_Items( TargetID() )

	if Z35_QuestNeedsFlag( player, 427467, 549376 ) == false then
		return false
	end
	-- both papers but no key item yet: allow another click
	return CountBodyItem( player, own ) < 1 or CountBodyItem( player, other ) >= 1
end

function Z35_NPC124333and34_ClickAfter()
	local player = OwnerID()
	local own, other = Z35_NPC124333and34_Items( TargetID() )

	if Z35_QuestNeedsFlag( player, 427467, 549376 ) == true then
		if CountBodyItem( player, own ) < 1 then
			GiveBodyItem( player, own, 1 )
		end
		if CountBodyItem( player, other ) >= 1 then
			SetFlag( player, 549376, 1 )
		end
	end
	return true
end

-- ---------------------------------------------------------------------------
-- 427510 / 427542: destroy Minotaur Totems of Worship (kill counter 109401)
-- ---------------------------------------------------------------------------

function Z35_NPC124372_ClickBefore()
	local player = OwnerID()
	return CheckAcceptQuest( player, 427510 ) == true or CheckAcceptQuest( player, 427542 ) == true
end

function Z35_NPC124372_ClickAfter()
	if Z35_NPC124372_ClickBefore() == true then
		DW_QietKillOne( OwnerID(), 109401 )
	end
	return true
end

-- ---------------------------------------------------------------------------
-- 427471 - 427473: the scouts report as soon as they are spoken to
-- ---------------------------------------------------------------------------

function Z35_ScoutReport( questID, keyItem )
	local player = OwnerID()
	if Z35_QuestNeedsFlag( player, questID, keyItem ) == true then
		SetFlag( player, keyItem, 1 )
	end
	LoadQuestOption( player )
end

function Z34_NPC124385SK()	-- Frost Camp
	Z35_ScoutReport( 427471, 549377 )
end

function Z34_NPC124386SK()	-- Eye of Frost
	Z35_ScoutReport( 427472, 549378 )
end

function Z34_NPC124387SK()	-- Snow Fortress
	Z35_ScoutReport( 427473, 549379 )
end

-- ---------------------------------------------------------------------------
-- 427477 The Leader of the Cyclopes: Cador dies, his father Zeyj answers
-- through his Arcanium Communication Crystals (124400). Behaviour: guess.
-- ---------------------------------------------------------------------------

function Z35_NPC109377_CALL()
	local cador = OwnerID()
	local x, y, z, dir, crystal

	if #Z35_QuestPlayers( cador, 400, 427477 ) == 0 or Z35_FindNpc( cador, 400, 124400 ) ~= nil then
		return true
	end
	x, y, z, dir = DW_Location( cador )
	crystal = CreateObj( 124400, x, y, z, dir, 1 )
	WriteRoleValue( crystal, EM_RoleValue_LiveTime, 20 )
	SetModeEx( crystal, EM_SetModeType_Show, true )
	SetModeEx( crystal, EM_SetModeType_Mark, false )
	AddToPartition( crystal, ReadRoleValue( cador, EM_RoleValue_RoomID ) )
	CallPlot( crystal, "Z35_Quest427477_BossYell" )
	return true
end

function Z35_Quest427477_BossYell()
	local crystal = OwnerID()
	Sleep( 15 )
	NpcSay( crystal, "[Z35_QUEST427477_BOSSYELL]" )
	Sleep( 80 )
	DelObj( crystal )
end

-- ---------------------------------------------------------------------------
-- 427479 Cibel the Mediator: Cibel (109376) stands next to the Oracle Crystal
-- (124412) in the Frost Camp. The quest data gives the key item for her
-- death. Moment of the lines and hiding the crystal: guess.
-- ---------------------------------------------------------------------------

function Npc_109376_Fight()
	NpcSay( OwnerID(), "[Z35_QUEST427479_01]" )
	return true
end

function Npc_109376_Dead()
	local cibel = OwnerID()
	local crystal = Z35_FindNpc( cibel, 500, 124412 )
	-- the scripts of a dead npc are stopped, so the crystal runs the rest
	if crystal ~= nil then
		CallPlot( crystal, "Z35_Quest427479_Escape", cibel )
	end
	return true
end

function Z35_Quest427479_Escape( cibel )
	local crystal = OwnerID()
	local near

	for i = 2, 5, 1 do
		Sleep( 15 )
		if CheckID( cibel ) == true then
			NpcSay( cibel, "[Z35_QUEST427479_0"..i.."]" )
		end
	end
	Sleep( 15 )
	near = SearchRangePlayer( crystal, 400 )
	for i = 0, #near, 1 do
		if near[i] ~= -1 and CheckID( near[i] ) == true then
			Z35_Message( near[i], "[Z35_QUEST427479_06]", C_LightGreen )
		end
	end
	SetModeEx( crystal, EM_SetModeType_Show, false )
	Sleep( 100 )
	SetModeEx( crystal, EM_SetModeType_Show, true )
end

-- ---------------------------------------------------------------------------
-- 427482 Prevent the Ritual of Displacement: Aydan Highlander (124396)
-- The quest can be finished in the instance or by talking to him.
-- Order of the three official lines: guess.
-- ---------------------------------------------------------------------------

function Z35_NPC124396SK_00()
	local player = OwnerID()
	local npc = TargetID()

	if Z35_QuestNeedsFlag( player, 427482, 549512 ) == true then
		if Z35_Quest427482_Proof( player ) == true then
			AddSpeakOption( player, npc, "[SC_Z35_Q427482_02]", "Z35_NPC124396SK_02", 0 )
		else
			AddSpeakOption( player, npc, "[SC_Z35_Q427482_01]", "Z35_NPC124396SK_01", 0 )
		end
	end
	LoadQuestOption( player )
end

-- Nasqtas was defeated: key item 549397 or his legacy (item, or its quest)
function Z35_Quest427482_Proof( player )
	return CheckFlag( player, 549397 ) == true or CountBodyItem( player, 243469 ) >= 1
		or CheckAcceptQuest( player, 427515 ) == true or CheckCompleteQuest( player, 427515 ) == true
end

function Z35_NPC124396SK_01()	-- are you sure?
	local player = OwnerID()
	local npc = TargetID()

	SetSpeakDetail( player, "[SC_Z35_Q427482_03]" )
	AddSpeakOption( player, npc, "[SO_YES]", "Z35_NPC124396SK_02", 0 )
	AddSpeakOption( player, npc, "[SO_NO]", "Z35_NPC124396SK_00", 0 )
end

function Z35_NPC124396SK_02()
	local player = OwnerID()

	if Z35_QuestNeedsFlag( player, 427482, 549512 ) == true then
		SetFlag( player, 549512, 1 )
	end
	LoadQuestOption( player )
end

-- item 243469 High Priest's Legacy starts quest 427515
function LuaQuest_427515()
	local player = OwnerID()
	local questID = 427515
	local Item = 243469

	ClearBorder( player )
	AddBorderPage( player, GetQuestDetail( questID, 1 ) )
	ShowBorder( player, questID, "["..Item.."]", "ScriptBorder_Texture_Paper" )
end

-- ---------------------------------------------------------------------------
-- 427496 / 427537: defend the Icefog Camp (Leo Uluqilara, 124351)
-- Leo register 1: event running. The data has no conversation script for
-- him, so his init script starts the attack once for a player who has the
-- quest and comes near him. Waves, numbers, places and start: guess.
-- ---------------------------------------------------------------------------

function Z35_Npc124351()
	local npc = OwnerID()
	local served = {}

	WriteRoleValue( npc, EM_RoleValue_Register1, 0 )
	while true do
		Sleep( 50 )
		served = Z35_Quest427496_Check( npc, served )
	end
end

-- served: players near Leo that had their attack already; a player that
-- leaves the camp or hands in the quest is forgotten
function Z35_Quest427496_Check( npc, served )
	local present = {}
	local list = Z35_Quest427496_Defenders( npc )
	local running = ReadRoleValue( npc, EM_RoleValue_Register1 ) ~= 0

	for i = 1, #list, 1 do
		if running == true or served[ list[i] ] == true then
			present[ list[i] ] = true
		elseif CheckDistance( npc, list[i], 150 ) == true then
			present[ list[i] ] = true
			running = true
			WriteRoleValue( npc, EM_RoleValue_Register1, 1 )
			CallPlot( npc, "Z35_Quest427496_EventStart" )
		end
	end
	return present
end

-- conversation version with the official option text; only used if 124351
-- gets this function as its conversation script
function Z35_Npc124351SK()
	local player = OwnerID()

	if CheckAcceptQuest( player, 427496 ) == true or CheckAcceptQuest( player, 427537 ) == true then
		AddSpeakOption( player, TargetID(), "[Z35_QUEST427496_EVENTOPTION]", "Z35_Quest427496_EventAgain", 0 )
	end
	LoadQuestOption( player )
end

function Z35_Quest427496_EventAgain()
	local player = OwnerID()
	local npc = TargetID()

	CloseSpeak( player )
	if ReadRoleValue( npc, EM_RoleValue_Register1 ) == 0 then
		WriteRoleValue( npc, EM_RoleValue_Register1, 1 )
		CallPlot( npc, "Z35_Quest427496_EventStart" )
	else
		Z35_Message( player, "[Z35_QUEST427496_EVENTRUN]", C_Red )
	end
end

function Z35_Quest427496_Defenders( npc )
	local list = Z35_QuestPlayers( npc, 500, 427496 )
	local daily = Z35_QuestPlayers( npc, 500, 427537 )
	for i = 1, #daily, 1 do
		table.insert( list, daily[i] )
	end
	return list
end

function Z35_Quest427496_Tell( npc, text )
	local list = Z35_Quest427496_Defenders( npc )
	for i = 1, #list, 1 do
		ScriptMessage( list[i], list[i], 0, text, 0 )
		ScriptMessage( list[i], list[i], 2, text, C_LightGreen )
	end
end

-- edge of the camp, east of Leo; one of each quest enemy
function Z35_Quest427496_CreateWave( npc )
	local org = { 109359, 109360, 109361 }
	local pos = { { -1120, 217, 1440 }, { -1160, 215, 1480 }, { -1160, 213, 1560 } }
	local list = Z35_Quest427496_Defenders( npc )
	local mob = {}

	for i = 1, 3, 1 do
		mob[i] = CreateObj( org[i], pos[i][1], pos[i][2], pos[i][3], 180, 1 )
		MoveToFlagEnabled( mob[i], false )
		WriteRoleValue( mob[i], EM_RoleValue_LiveTime, 240 )
		AddToPartition( mob[i], ReadRoleValue( npc, EM_RoleValue_RoomID ) )
		if #list > 0 then
			SetAttack( mob[i], list[ DW_Rand( #list ) ] )
		end
	end
	return mob
end

function Z35_Quest427496_Alive( mob )
	local alive = 0
	for i = 1, #mob, 1 do
		if CheckID( mob[i] ) == true and ReadRoleValue( mob[i], EM_RoleValue_IsDead ) ~= 1 then
			alive = alive + 1
		end
	end
	return alive
end

function Z35_Quest427496_Remove( mob )
	for i = 1, #mob, 1 do
		if CheckID( mob[i] ) == true then
			DelObj( mob[i] )
		end
	end
end

function Z35_Quest427496_EventStart()
	local npc = OwnerID()
	local win = true

	Z35_Quest427496_Tell( npc, "[Z35_QUEST427496_EVENTBEGIN]" )
	Sleep( 40 )
	for wave = 1, 3, 1 do
		local mob = Z35_Quest427496_CreateWave( npc )
		local time = 0
		Z35_Quest427496_Tell( npc, "[Z35_QUEST427496_EVENTNOTE"..wave.."]" )
		while Z35_Quest427496_Alive( mob ) > 0 do
			Sleep( 20 )
			time = time + 2
			-- nobody left to defend the camp, or the wave takes too long
			if time >= 180 or #Z35_Quest427496_Defenders( npc ) == 0 then
				win = false
				break
			end
		end
		-- leave the bodies for looting when the wave was beaten
		if win == true then
			Sleep( 50 )
		end
		Z35_Quest427496_Remove( mob )
		if win == false then
			break
		end
	end
	if win == true then
		Z35_Quest427496_Tell( npc, "[Z35_QUEST427496_EVENTEND]" )
	end
	WriteRoleValue( npc, EM_RoleValue_Register1, 0 )
end

-- ---------------------------------------------------------------------------
-- 427499 / 427522: Fluctuation Sensor (item 243457)
-- ---------------------------------------------------------------------------

-- key item for the region the player stands in, 0 = outside
function Z35_Item243457_KeyItem( player )
	local x = ReadRoleValue( player, EM_RoleValue_X )
	local y = ReadRoleValue( player, EM_RoleValue_Y )
	local z = ReadRoleValue( player, EM_RoleValue_Z )

	if ReadRoleValue( player, EM_RoleValue_ZoneID ) ~= 35 then
		return 0
	end
	if CheckMapID( x, y, z, 21 ) == true then	-- Korris Uplands and sub regions
		return 549401
	end
	if CheckMapID( x, y, z, 11 ) == true then	-- Korris Lowlands and sub regions
		return 549402
	end
	return 0
end

function LuaS_243457_CHECK()
	local player = OwnerID()
	local keyItem = 0

	if CheckAcceptQuest( player, 427499 ) == true or CheckAcceptQuest( player, 427522 ) == true then
		keyItem = Z35_Item243457_KeyItem( player )
	end
	if keyItem == 0 then
		Z35_Message( player, "[Z35_QUEST427499_02]", C_Red )
		return false
	end
	if CheckFlag( player, keyItem ) == true then
		Z35_Message( player, "[Z35_QUEST427499_01]", C_LightGreen )
		return false
	end
	return true
end

function LuaS_243457_USE()
	local player = OwnerID()

	Z35_Message( player, "[Z35_QUEST427499_03]", C_LightGreen )
	BeginCastBarEvent( player, player, "[Z35_QUEST427499_06]", 100, ruFUSION_ACTORSTATE_CRAFTING_BEGIN, ruFUSION_ACTORSTATE_CRAFTING_END, 0, "LuaS_243457_USEEnd" )
end

function LuaS_243457_USEEnd( player, CheckStatus )
	local keyItem = 0

	EndCastBar( player, CheckStatus )
	if CheckStatus > 0 and ( CheckAcceptQuest( player, 427499 ) == true or CheckAcceptQuest( player, 427522 ) == true ) then
		keyItem = Z35_Item243457_KeyItem( player )
	end
	if keyItem ~= 0 then
		SetFlag( player, keyItem, 1 )
		Z35_Message( player, "[Z35_QUEST427499_04]", C_LightGreen )
	else
		Z35_Message( player, "[Z35_QUEST427499_05]", C_Red )
	end
end

-- ---------------------------------------------------------------------------
-- portals between the Gray Citadel (zone 34) and Korris (zone 35)
-- Walking in changes the zone; range and arrival points: guess.
-- ---------------------------------------------------------------------------

function Z35_PortalGo( zone, x, y, z, dir )
	local player = OwnerID()
	-- same condition as the display of the portal in the client
	if CheckAcceptQuest( player, 427386 ) == false and CheckCompleteQuest( player, 427386 ) == false then
		return
	end
	if ChangeZone( player, zone, 0, x, y, z, dir ) == false then
		ScriptMessage( player, player, 0, "[WARRING_ZONE_NOT_OPEN]", 0 )
	end
end

function Z35_NPC124257_Initial()	-- Korris Transport Portal (zone 34)
	SetPlot( OwnerID(), "range", "Z35_NPC124257_Range", 30 )
end

function Z35_NPC124257_Range()
	Z35_PortalGo( 35, -2320, -26, -880, 325 )
end

function Z35_NPC124401_Initial()	-- Gray Citadel Transport Portal (zone 35)
	SetPlot( OwnerID(), "range", "Z35_NPC124401_Range", 30 )
end

function Z35_NPC124401_Range()
	Z35_PortalGo( 34, -4270, 525, -2965, 350 )
end
