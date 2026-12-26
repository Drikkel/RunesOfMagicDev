-- Zone 38 (Chassizz / Zacehs island): quest objects, quest talk and portals.
-- The quest table calls ClickBefore when a player starts to use an object (true = go on)
-- and ClickAfter when the bar is full (true = success). On success the server itself gives
-- the item or key item of the quest row and resets the object, so nothing of that is done here.

-- helpers ------------------------------------------------------------------------------------

-- true if the player has the quest (or its daily version, second id may be nil)
function Z38_HasQuest( player , quest1 , quest2 )
	if CheckAcceptQuest( player , quest1 ) == true then
		return true;
	end
	if quest2 ~= nil and CheckAcceptQuest( player , quest2 ) == true then
		return true;
	end
	return false;
end

-- may the object be used? item = quest item that is needed for it (nil = none)
function Z38_ClickCheck( quest1 , quest2 , item )
	local player = OwnerID();

	if Z38_HasQuest( player , quest1 , quest2 ) == false then
		return false;
	end
	if item ~= nil and CountBodyItem( player , item ) < 1 then
		return false;
	end
	return true;
end

-- object was used: item = one piece is used up (nil = none), counter = hidden kill target (nil = none)
function Z38_ClickDone( quest1 , quest2 , item , counter )
	local player = OwnerID();

	if Z38_ClickCheck( quest1 , quest2 , item ) == false then
		return false;
	end
	if item ~= nil then
		DelBodyItem( player , item , 1 );
	end
	if counter ~= nil then
		DW_QietKillOne( player , counter );
	end
	return true;
end

-- quest objects ------------------------------------------------------------------------------

-- Magical Defense Device, quest 427737
function Z38_NPC124641_ClickBefore()
	return Z38_ClickCheck( 427737 , nil , nil );
end

function Z38_NPC124641_ClickAfter()
	return Z38_ClickDone( 427737 , nil , nil , 109688 );
end

-- Spatial Fissure, quest 427740: one tincture closes one fissure
function Z38_NPC124642_ClickBefore()
	return Z38_ClickCheck( 427740 , nil , 243536 );
end

function Z38_NPC124642_ClickAfter()
	return Z38_ClickDone( 427740 , nil , 243536 , 109689 );
end

-- Crystal Transmitter, quest 427748
function Z38_NPC124643_ClickBefore()
	return Z38_ClickCheck( 427748 , nil , nil );
end

function Z38_NPC124643_ClickAfter()
	return Z38_ClickDone( 427748 , nil , nil , 109690 );
end

-- Cooling Crystal, quest 427752
function Z38_NPC124644_ClickBefore()
	return Z38_ClickCheck( 427752 , nil , nil );
end

function Z38_NPC124644_ClickAfter()
	return Z38_ClickDone( 427752 , nil , nil , 109756 );
end

-- Protective Barricade, quest 427756
function Z38_NPC124645_ClickBefore()
	return Z38_ClickCheck( 427756 , nil , nil );
end

function Z38_NPC124645_ClickAfter()
	return Z38_ClickDone( 427756 , nil , nil , 109757 );
end

-- Supply Materials, quest 427758
function Z38_NPC124646_ClickBefore()
	return Z38_ClickCheck( 427758 , nil , nil );
end

function Z38_NPC124646_ClickAfter()
	return Z38_ClickDone( 427758 , nil , nil , 109758 );
end

-- Flame Altar, quest 427762
function Z38_NPC124648_ClickBefore()
	return Z38_ClickCheck( 427762 , nil , nil );
end

function Z38_NPC124648_ClickAfter()
	return Z38_ClickDone( 427762 , nil , nil , 109759 );
end

-- Huge Shattered Sword, quests 427774 / 427803: Transfer Rune (removed by the quest at the end)
function Z38_NPC124649_ClickBefore()
	return Z38_ClickCheck( 427774 , 427803 , 243541 );
end

function Z38_NPC124649_ClickAfter()
	return Z38_ClickCheck( 427774 , 427803 , 243541 );
end

-- Glowing Magma, quests 427782 / 427809: one Cool Bottle for one portion
function Z38_NPC124652_ClickBefore()
	return Z38_ClickCheck( 427782 , 427809 , 243550 );
end

function Z38_NPC124652_ClickAfter()
	return Z38_ClickDone( 427782 , 427809 , 243550 , nil );
end

-- Combat Equipment, quests 427797 / 427828
function Z38_NPC124653_ClickBefore()
	return Z38_ClickCheck( 427797 , 427828 , nil );
end

function Z38_NPC124653_ClickAfter()
	return Z38_ClickDone( 427797 , 427828 , nil , 109761 );
end

-- Powerful Rune Energy (New Pantheon), quests 427798 / 427815: Secret Rune Book
function Z38_NPC124654_ClickBefore()
	return Z38_ClickCheck( 427798 , 427815 , 243562 );
end

function Z38_NPC124654_ClickAfter()
	return Z38_ClickCheck( 427798 , 427815 , 243562 );
end

-- Gunpowder Keg, quests 427789 / 427822: one Condensation Potion for one keg
function Z38_NPC124657_ClickBefore()
	return Z38_ClickCheck( 427789 , 427822 , 243556 );
end

function Z38_NPC124657_ClickAfter()
	return Z38_ClickDone( 427789 , 427822 , 243556 , 109760 );
end

-- Ruined City Gates, quests 427794 / 427814: Replication Scroll
function Z38_NPC124658_ClickBefore()
	return Z38_ClickCheck( 427794 , 427814 , 243558 );
end

function Z38_NPC124658_ClickAfter()
	return Z38_ClickCheck( 427794 , 427814 , 243558 );
end

-- quest talk ---------------------------------------------------------------------------------

-- Kerley Hill (Celestial Spire), quest 427767: key item 549515 completes the quest.
-- 549555 is given by the server for Zhargos' Experimental Body in the New Pantheon.
-- The quest text also allows to finish it without the dungeon by talking to him once more.
function Z38_NPC124598SK_00()
	local player = OwnerID();
	local npc = TargetID();

	if CheckAcceptQuest( player , 427767 ) == true and CheckFlag( player , 549515 ) == false then
		if CheckFlag( player , 549555 ) == true then
			AddSpeakOption( player , npc , "[SC_Z38_Q427767_02]" , "Z38_NPC124598SK_01" , 0 );
		else
			AddSpeakOption( player , npc , "[SC_Z38_Q427767_01]" , "Z38_NPC124598SK_01" , 0 );
		end
	end

	LoadQuestOption( player );
end

function Z38_NPC124598SK_01()
	local player = OwnerID();

	if CheckAcceptQuest( player , 427767 ) == true and CheckFlag( player , 549515 ) == false then
		SetFlag( player , 549515 , 1 );
	end

	LoadQuestOption( player );
end

-- init of the injured Aydan Highlander (124582, also 124600 in the New Pantheon): sits
function SetMotion_Sit()
	SetDefIdleMotion( OwnerID() , ruFUSION_MIME_SIT_LOOP );
end

-- portals ------------------------------------------------------------------------------------

function Z38_PortalInit( plot )
	local portal = OwnerID();

	SetModeEx( portal , EM_SetModeType_Mark , true );	-- can be clicked
	SetPlot( portal , "touch" , plot , 60 );
end

-- true if the quest was accepted or done, else a message for the player
function Z38_PortalCheck( player , quest , onlydone )
	if CheckCompleteQuest( player , quest ) == true then
		return true;
	end
	if onlydone == false and CheckAcceptQuest( player , quest ) == true then
		return true;
	end
	ScriptMessage( player , player , 0 , "[Z38_WORLD_DUNGEON_NOT_COMPLETED]" , 0 );
	ScriptMessage( player , player , 1 , "[Z38_WORLD_DUNGEON_NOT_COMPLETED]" , 0 );
	return false;
end

-- Scorching Sun Camp -> Doomhold (visible since quest 427759)
function Z38_NPC124609_Initial()
	Z38_PortalInit( "Z38_NPC124609_Touch" );
end

function Z38_NPC124609_Touch()
	local player = OwnerID();

	if Z38_PortalCheck( player , 427759 , false ) == true then
		ChangeZone( player , 38 , 0 , 2440 , 212 , 1715 , 315 );
	end
end

-- Doomhold -> Scorching Sun Camp
function Z38_NPC124647_Initial()
	Z38_PortalInit( "Z38_NPC124647_Touch" );
end

function Z38_NPC124647_Touch()
	local player = OwnerID();

	if Z38_PortalCheck( player , 427759 , false ) == true then
		ChangeZone( player , 38 , 0 , 2410 , 1 , -2950 , 0 );
	end
end

-- Gray Citadel (zone 34) -> Dawning Encampment (visible since quest 427671)
function Z38_NPC124260_Initial()
	Z38_PortalInit( "Z38_NPC124260_Touch" );
end

function Z38_NPC124260_Touch()
	local player = OwnerID();

	if Z38_PortalCheck( player , 427671 , false ) == true then
		ChangeZone( player , 38 , 0 , 235 , -237 , -4035 , 230 );
	end
end

-- Dawning Encampment -> Gray Citadel (zone 34), beside the Chassizz portal
function Z38_NPC124667_Initial()
	Z38_PortalInit( "Z38_NPC124667_Touch" );
end

function Z38_NPC124667_Touch()
	ChangeZone( OwnerID() , 34 , 0 , -4255 , 524 , -2815 , 0 );
end

-- world boss: Entity Chamber (zone 257), visible and usable when quest 427767 is done.
-- The object row has no init function, so this one is set as AutoPlot of the placement.
-- Room -1 = the server picks the room (zone 257 has one shared room for all players).
function Z38_NPC110346_Initial()
	Z38_PortalInit( "Z38_NPC110346_Touch" );
end

function Z38_NPC110346_Touch()
	local player = OwnerID();

	if Z38_PortalCheck( player , 427767 , true ) == true then
		ChangeZone( player , 257 , -1 , -600 , 1071 , 1200 , 0 );
	end
end

-- item 243564 Rune Fragment: a click offers quest 427800 ----------------------------------------
-- (same as the server's own LuaQuest_427416)
function LuaQuest_427800()
	local player = OwnerID();
	local quest = 427800;

	ClearBorder( player );
	AddBorderPage( player , GetQuestDetail( quest , 1 ) );
	ShowBorder( player , quest , "[243564]" , "ScriptBorder_Texture_Paper" );
end
