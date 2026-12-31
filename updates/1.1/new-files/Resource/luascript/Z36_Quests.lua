-- Zone 36, Enoch: server side quest functions.
-- Written new from the official quest texts, text keys and client scripts.
-- "guess" marks behaviour for which no official source is available.
-- Click functions: OwnerID() = player, TargetID() = clicked object. They run without Sleep.
-- After "return true" in a ClickAfter function the engine gives the quest item
-- and takes the object away until its revive time is over.

---------------------------------------------------------------- helpers

-- player exists and has accepted one of the two quests ( first quest / repeatable quest )
function Z36_HasQuest( player, QuestID1, QuestID2 )
	if player == nil or CheckID( player ) == false then
		return false;
	end
	if CheckAcceptQuest( player, QuestID1 ) == true then
		return true;
	end
	if QuestID2 ~= nil and CheckAcceptQuest( player, QuestID2 ) == true then
		return true;
	end
	return false;
end

-- players around an object who have accepted the quest
function Z36_QuestPlayers( obj, Range, QuestID )
	local List = {};
	local Found = SearchRangePlayer( obj, Range );
	if Found == nil then
		return List;
	end
	for i = 0, #Found, 1 do
		if Z36_HasQuest( Found[ i ], QuestID ) == true then
			table.insert( List, Found[ i ] );
		end
	end
	return List;
end

function Z36_Message( player, Text, Color )
	ScriptMessage( player, player, 0, Text, 0 );
	ScriptMessage( player, player, 1, Text, Color );
end

-- one quest item is used up, a missing one never blocks the quest
function Z36_UseUpItem( player, Item )
	if CountBodyItem( player, Item ) >= 1 then
		DelBodyItem( player, Item, 1 );
	end
end

-- guess: fire on a destroyed object, same effect as the equipment crates of zone 34
function Z36_Burn( obj )
	if CheckID( obj ) == true then
		local x = ReadRoleValue( obj, EM_RoleValue_X );
		local y = ReadRoleValue( obj, EM_RoleValue_Y );
		local z = ReadRoleValue( obj, EM_RoleValue_Z );
		SysCastSpellLv_Pos( obj, x, y, z, 852288, 3 );
	end
end

---------------------------------------------------------------- zone start, zone event

-- called by the zone server at the start ( name from the zone data )
function LuaFunc_InitZone_36( RoomID )
	Lua_ZonePE_Z36_Set();
end

-- Without this the repeatable quests ( Lua_ZonePE_3th_GetScore ) stop with an error
-- and leave the quest NPC locked. guess: same numbers as zone 33. Texts of zone 36.
function Lua_ZonePE_Z36_Set()
	Lua_ZonePE_Z36_Global();
	Lua_ZonePE_3th_PESet();
end

function Lua_ZonePE_Z36_Global()
	ZonePE_3th_Global = {};
	ZonePE_3th_BonusTop = {};
	ZonePE_3th_JoinList = {};
	local Setting = ZonePE_3th_Global;

	Setting["MapID"] = 10036;
	Setting["MaxScore"] = 6000;
	Setting["ExCha_Ratio"] = 100;
	Setting["ExCha_Max"] = 10;
	Setting["ItemID"] = EM_RoleValue_EnergyJusticeCoin;
	Setting["ExBonus"] = { 25, 20, 15, 10, 5 };
	Setting["Shop"] = {};

	Setting["PE_Name"] = "SC_Z36_EVENT_NAME";
	Setting["PE_Desc"] = "SC_Z36_EVENT_NAMEDES";
	Setting["PH_Name"] = { "SC_Z36_EVENT_RESET", "SC_Z36_EVENT_STATE" };
	Setting["PH_Desc"] = { "SC_Z36_EVENT_RESET_DESC", "SC_Z36_EVENT_STATE_DESC" };
	Setting["OB_Name"] = "SC_Z36_EVENT_CON";
	Setting["OB_Desc"] = "SC_Z36_EVENT_CONDESC";

	Setting["StartMsg"] = "[SC_ZONE_PE_3TH_ST1START]";
	Setting["FailMsg"] = "[SC_ZONE_PE_3TH_FAIL]";
	Setting["EndMsg"] = "[SC_ZONE_PE_3TH_ST1OVER]";
	Setting["BonusMsg"] = "[SC_ZONE_PE_3TH_NAMELIST]";
	Setting["RankMsg"] = "[SC_ZONE_PE_3TH_NAMELIST_ALL]";
end

---------------------------------------------------------------- transport portals ( guess: arrival points )

-- 124258: Enoch portal in the Gray Citadel ( zone 34 )
function Z36_NPC124258_Initial()
	SetPlot( OwnerID(), "touch", "Z36_NPC124258_Touch", 40 );
end

function Z36_NPC124258_Touch()
	local player = OwnerID();
	-- the client shows the portal from quest 427483 on
	if Z36_HasQuest( player, 427483, 427484 ) == true or
	CheckCompleteQuest( player, 427483 ) == true or
	CheckCompleteQuest( player, 427484 ) == true then
		if ChangeZone( player, 36, 0, 1640, 545, 4400, 90 ) ~= true then
			ScriptMessage( player, player, 0, "[WARRING_ZONE_NOT_OPEN]", 0 );
		end
	else
		Z36_Message( player, "[SC_Q427268_16]", C_Red );
	end
end

-- 124501: Gray Citadel portal in the Nebula Camp ( zone 36 )
function Z36_NPC124501_Initial()
	SetPlot( OwnerID(), "touch", "Z36_NPC124501_Touch", 40 );
end

function Z36_NPC124501_Touch()
	local player = OwnerID();
	if ChangeZone( player, 34, 0, -4286, 525, -2847, 0 ) ~= true then
		ScriptMessage( player, player, 0, "[WARRING_ZONE_NOT_OPEN]", 0 );
	end
end

---------------------------------------------------------------- 427555 Passing Time

-- "@" function: OwnerID() = Aydan Highlander, TargetID() = player
function Z36_Quest427555_GiveBuff()
	local player = TargetID();
	if CheckID( player ) == true then
		BeginPlot( player, "Z36_Quest427555_Wait", 0 );
	end
end

-- guess: 30 seconds; the official buff is not known, so there is none
function Z36_Quest427555_Wait()
	local player = OwnerID();
	Sleep( 300 );
	if Z36_HasQuest( player, 427555 ) == true and CheckFlag( player, 549482 ) == false then
		SetFlag( player, 549482, 1 );
	end
end

-- 124475 Aydan Highlander: whoever logged out or changed the zone while waiting starts again here
function Z36_Npc124475()
	SetPlot( OwnerID(), "range", "Z36_Npc124475_Range", 100 );
end

function Z36_Npc124475_Range()
	local player = OwnerID();
	if Z36_HasQuest( player, 427555 ) == true and CheckFlag( player, 549482 ) == false then
		BeginPlot( player, "Z36_Quest427555_Wait", 0 );
	end
end

---------------------------------------------------------------- 427564 / 427571 crystals

function Z36_NPC124450_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427564 );
end

function Z36_NPC124450_ClickAfter()
	return Z36_HasQuest( OwnerID(), 427564 );
end

function Z36_NPC124455_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427571 );
end

function Z36_NPC124455_ClickAfter()
	return Z36_HasQuest( OwnerID(), 427571 );
end

-- 109479 Kadnis, dead event ( OwnerID() = Kadnis ). Behaviour guessed:
-- her voice after the death of the doppelganger, for everybody near with the quest
function Npc_109479_Dead()
	local List = Z36_QuestPlayers( OwnerID(), 400, 427571 );
	for i = 1, #List, 1 do
		BeginPlot( List[ i ], "Z36_Quest427571_Voice", 0 );
	end
	return true;
end

function Z36_Quest427571_Voice()
	local player = OwnerID();
	for i = 1, 5, 1 do
		Sleep( 30 );
		if CheckID( player ) == false then
			return;
		end
		Z36_Message( player, "[Z36_QUEST427571_0"..i.."]", 0 );
	end
end

---------------------------------------------------------------- 427569 Liberating the Angren

function Z36_NPC124452_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427569 );
end

function Z36_NPC124452_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427569 ) == false then
		return false;
	end
	DW_QietKillOne( player, 109607 );
	Z36_UseUpItem( player, 243486 );
	return true;
end

---------------------------------------------------------------- 427570 Corrupting Magic Generators

function Z36_NPC124453_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427570 );
end

function Z36_NPC124453_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427570 ) == false then
		return false;
	end
	DW_QietKillOne( player, 109608 );
	return true;
end

---------------------------------------------------------------- 427588 / 427628 Unknown Devices

function Z36_NPC124456_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427588, 427628 );
end

function Z36_NPC124456_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427588, 427628 ) == false then
		return false;
	end
	DW_QietKillOne( player, 109379 );
	Z36_Burn( TargetID() );
	return true;
end

---------------------------------------------------------------- 427591 / 427618 Swamp Mud

function Z36_NPC124457_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427591, 427618 );
end

function Z36_NPC124457_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427591, 427618 ) == false then
		return false;
	end
	Z36_UseUpItem( player, 243493 );
	return true;
end

---------------------------------------------------------------- 427593 / 427630 Tabernaculi

function Z36_NPC124458_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427593, 427630 );
end

function Z36_NPC124458_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427593, 427630 ) == false then
		return false;
	end
	DW_QietKillOne( player, 109380 );
	Z36_UseUpItem( player, 243495 );
	return true;
end

---------------------------------------------------------------- 427606 / 427635 Supplies

function Z36_NPC124462_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427606, 427635 );
end

function Z36_NPC124462_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427606, 427635 ) == false then
		return false;
	end
	DW_QietKillOne( player, 109609 );
	Z36_Burn( TargetID() );
	return true;
end

---------------------------------------------------------------- 427608 / 427637 Decay Generators

function Z36_NPC124464_ClickBefore()
	return Z36_HasQuest( OwnerID(), 427608, 427637 );
end

function Z36_NPC124464_ClickAfter()
	local player = OwnerID();
	if Z36_HasQuest( player, 427608, 427637 ) == false then
		return false;
	end
	DW_QietKillOne( player, 109611 );
	return true;
end

---------------------------------------------------------------- 427576 Protector of the Demon Bastion

-- 109481 Demon Priest, begin of the fight ( OwnerID() = priest ). Behaviour guessed.
function Npc_109481_Fight()
	NpcSay( OwnerID(), "[Z36_QUEST427576_01]" );
	return true;
end

-- 109481 Demon Priest, dead event ( OwnerID() = priest ). Behaviour guessed:
-- last words, then Cibel appears for players with the quest, speaks and disappears
function Npc_109481_Dead()
	local mob = OwnerID();
	NpcSay( mob, "[Z36_QUEST427576_02]" );
	local List = Z36_QuestPlayers( mob, 400, 427576 );
	if #List > 0 then
		local x, y, z, dir = DW_Location( mob );
		local Cibel = CreateObj( 109376, x, y, z, dir, 1 );
		if Cibel ~= nil and CheckID( Cibel ) == true then
			SetModeEx( Cibel, EM_SetModeType_Save, false );
			SetModeEx( Cibel, EM_SetModeType_Fight, false );
			SetModeEx( Cibel, EM_SetModeType_Strikback, false );
			SetModeEx( Cibel, EM_SetModeType_Searchenemy, false );
			SetModeEx( Cibel, EM_SetModeType_Move, false );
			SetModeEx( Cibel, EM_SetModeType_Revive, false );
			WriteRoleValue( Cibel, EM_RoleValue_LiveTime, 40 );
			AddToPartition( Cibel, ReadRoleValue( mob, EM_RoleValue_RoomID ) );
			AdjustFaceDir( Cibel, List[ 1 ], 0 );
			BeginPlot( Cibel, "Z36_Quest427576_Cibel", 0 );
		end
	end
	return true;
end

function Z36_Quest427576_Cibel()
	local Cibel = OwnerID();
	Sleep( 20 );
	for i = 3, 5, 1 do
		NpcSay( Cibel, "[Z36_QUEST427576_0"..i.."]" );
		Sleep( 40 );
	end
	local List = Z36_QuestPlayers( Cibel, 400, 427576 );
	for i = 1, #List, 1 do
		Z36_Message( List[ i ], "[Z36_QUEST427576_06]", 0 );
	end
	DelObj( Cibel );
end

---------------------------------------------------------------- 427577 Prevent the Germination Ceremony

-- 124493 Aydan Highlander: OwnerID() = player, TargetID() = Aydan
-- The quest text allows both ways: win in the Sun Temple or just talk to him once more.
function Z36_NPC124493SK_00()
	local player = OwnerID();
	local npc = TargetID();
	if Z36_HasQuest( player, 427577 ) == true and CheckFlag( player, 549513 ) == false then
		if CheckFlag( player, 549478 ) == true then
			AddSpeakOption( player, npc, "[SC_Z36_Q427577_02]", "Z36_NPC124493SK_01", 0 );
		else
			AddSpeakOption( player, npc, "[SC_Z36_Q427577_01]", "Z36_NPC124493SK_01", 0 );
		end
	end
	LoadQuestOption( player );
end

function Z36_NPC124493SK_01()
	local player = OwnerID();
	if Z36_HasQuest( player, 427577 ) == true and CheckFlag( player, 549513 ) == false then
		SetFlag( player, 549513, 1 );
	end
	LoadQuestOption( player );
end

---------------------------------------------------------------- 427598 Help defend the Posts

-- 124433 Yarl Kokusu: event registers, same as his counterparts in zone 34
function Z36_Npc124433()
	local npc = OwnerID();
	WriteRoleValue( npc, EM_RoleValue_Register1, 0 );
	WriteRoleValue( npc, EM_RoleValue_Register2, 0 );
end

---------------------------------------------------------------- 427604 / 427624 Trap ( item 243503 )

-- the Mutated Demon Weed the player is fighting, or 0; Report: tell the player what is wrong
function Z36_TrapTarget( player, Report )
	local Target = ReadRoleValue( player, EM_RoleValue_AttackTargetID );
	local Text = nil;
	if Target == nil or Target == 0 or CheckID( Target ) == false then
		Text = "[Z36_QUEST427604_05]";
	elseif ReadRoleValue( Target, EM_RoleValue_OrgID ) ~= 109466 then
		Text = "[Z36_QUEST427604_06]";
	elseif ReadRoleValue( Target, EM_RoleValue_IsDead ) == 1 or ReadRoleValue( Target, EM_RoleValue_Register1 ) == 1 then
		Text = "[Z36_QUEST427604_03]";		-- dead or already caught by somebody
	end
	if Text == nil then
		return Target;
	end
	if Report == true then
		Z36_Message( player, Text, C_Red );
	end
	return 0;
end

function LuaS_243503_CHECK()
	local player = OwnerID();
	if Z36_HasQuest( player, 427604, 427624 ) == false then
		Z36_Message( player, "[Z34_QUEST427407_01]", C_Red );
		return false;
	end
	if CountBodyItem( player, 243504 ) >= 6 then
		Z36_Message( player, "[Z36_QUEST427604_01]", C_LightGreen );
		return false;
	end
	return Z36_TrapTarget( player, true ) ~= 0;
end

function LuaS_243503_USE()
	local player = OwnerID();
	BeginCastBarEvent( player, player, "[Z36_QUEST427604_04]", 10, ruFUSION_ACTORSTATE_CRAFTING_BEGIN, ruFUSION_ACTORSTATE_CRAFTING_END, 0, "LuaS_243503_USEEnd" );
	return true;
end

function LuaS_243503_USEEnd( player, CheckStatus )
	EndCastBar( player, CheckStatus );
	local Target = 0;
	if CheckStatus > 0 and Z36_HasQuest( player, 427604, 427624 ) == true and CountBodyItem( player, 243504 ) < 6 then
		Target = Z36_TrapTarget( player, false );
	end
	if Target == 0 then
		Z36_Message( player, "[Z36_QUEST427604_03]", C_Red );
		return;
	end
	WriteRoleValue( Target, EM_RoleValue_Register1, 1 );
	BeginPlot( Target, "Z36_TrapReset", 0 );
	GiveBodyItem( player, 243504, 1 );
	Z36_Message( player, "[Z36_QUEST427604_02]", C_LightGreen );
end

-- the caught plant goes away and comes back after its revive time
function Z36_TrapReset()
	local mob = OwnerID();
	LuaFunc_ResetObj( mob );
	WriteRoleValue( mob, EM_RoleValue_Register1, 0 );
end

---------------------------------------------------------------- quests that start from an item

-- 243496 Amulet of Sorlen
function LuaQuest_427595()
	Z36_ShowItemQuest( 427595, 243496 );
end

-- 243507 Soft Body Part
function LuaQuest_427610()
	Z36_ShowItemQuest( 427610, 243507 );
end

function Z36_ShowItemQuest( QuestID, Item )
	local player = OwnerID();
	ClearBorder( player );
	AddBorderPage( player, GetQuestDetail( QuestID, 1 ) );
	ShowBorder( player, QuestID, "["..Item.."]", "ScriptBorder_Texture_Paper" );
end
