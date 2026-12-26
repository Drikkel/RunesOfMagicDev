-- Zone 37 (Vortis): server functions of the zone quests.
-- Written new from the quest texts, the client functions and the zone 34 scripts.
-- Texts: only official keys (SC_Z37_..., Z37_QUEST..., one shared Z34_QUEST key).

----------------------------------------------------------------------
-- helpers
----------------------------------------------------------------------

-- message in the chat window and in the middle of the screen, only for this player
function Z37_Message( player, key, color )
	ScriptMessage( player, player, 0, "["..key.."]", 0 )
	ScriptMessage( player, player, 1, "["..key.."]", color )
end

-- true if one of the two quests is in the quest book (second one = daily version)
function Z37_HasQuest( player, quest1, quest2 )
	return CheckAcceptQuest( player, quest1 ) == true or CheckAcceptQuest( player, quest2 ) == true
end

-- message for quest tools that are used without the quest (zone 34 uses this key for all its tools)
function Z37_NotNeeded( player )
	Z37_Message( player, "Z34_QUEST427407_01", C_Red )
end

-- is an object with this template id near the player?
function Z37_IsNear( player, orgid, range )
	local list = SearchRangeNPC( player, range )
	for i = 0, #list, 1 do
		if list[i] == nil or list[i] == -1 then
			break
		end
		if ReadRoleValue( list[i], EM_RoleValue_OrgID ) == orgid then
			return true
		end
	end
	return false
end

-- current opponent of the player (nil = nobody); second value: it is the wanted one and alive
function Z37_Opponent( player, orgid )
	local mob = ReadRoleValue( player, EM_RoleValue_AttackTargetID )
	if mob == nil or mob == 0 or CheckID( mob ) ~= true then
		return nil, false
	end
	if ReadRoleValue( mob, EM_RoleValue_OrgID ) ~= orgid or ReadRoleValue( mob, EM_RoleValue_IsDead ) == 1 then
		return mob, false
	end
	return mob, true
end

-- time in 1/10 seconds
function Z37_BeginCast( player, key, time, endfunc )
	BeginCastBarEvent( player, player, "["..key.."]", time, ruFUSION_ACTORSTATE_CRAFTING_BEGIN, ruFUSION_ACTORSTATE_CRAFTING_END, 0, endfunc )
end

----------------------------------------------------------------------
-- 427641 A Solution to the Water Problem
-- The official buff 626392 "looking for water" runs 5 minutes; when it is over the quest is done.
----------------------------------------------------------------------

function Z37_Quest427641_GiveBuff()
	local player = TargetID()
	if CheckBuff( player, 626392 ) ~= true then
		AddBuff( player, 626392, 0, 300 )
	end
	CallPlot( player, "Z37_Quest427641_Wait", player )
	return true
end

-- gives the quest flag if the quest is open and the buff is over
function Z37_Quest427641_Finish( player )
	if CheckAcceptQuest( player, 427641 ) == true and CheckFlag( player, 549516 ) == false
	and CheckBuff( player, 626392 ) == false then
		SetFlag( player, 549516, 1 )
	end
end

function Z37_Quest427641_Wait( player )
	for i = 1, 160, 1 do
		Sleep( 20 )
		if CheckID( player ) ~= true or CheckAcceptQuest( player, 427641 ) ~= true then
			return
		end
		if CheckBuff( player, 626392 ) == false then
			break
		end
	end
	Z37_Quest427641_Finish( player )
end

-- AutoPlot of Kerley Hill 124497: a relog or zone change stops the waiting function above,
-- so the quest is also finished when the player comes back to him without the buff
function Z37_NPC124497_Init()
	SetPlot( OwnerID(), "range", "Z37_NPC124497_Range", 100 )
end

function Z37_NPC124497_Range()
	Z37_Quest427641_Finish( OwnerID() )
	return true
end

----------------------------------------------------------------------
-- Aydan Highlander leaves after these quests were accepted.
-- The client hides him by the flag; the quest deletes the flag when it is done or given up.
----------------------------------------------------------------------

function Quest427645_Accept()
	SetFlag( TargetID(), 549779, 1 )
end

function Quest427647_Accept()
	SetFlag( TargetID(), 549780, 1 )
end

function Quest427648_Accept()
	SetFlag( TargetID(), 549791, 1 )
end

function Quest427656_Accept()
	SetFlag( TargetID(), 549792, 1 )
end

----------------------------------------------------------------------
-- 427646 The Magic Circle on the Mountain Pass
----------------------------------------------------------------------

function Z37_NPC124563_ClickBefore()
	local player = OwnerID()
	return CheckAcceptQuest( player, 427646 ) == true and CheckFlag( player, 549517 ) == false
end

function Z37_NPC124563_ClickAfter()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427646 ) == true and CheckFlag( player, 549517 ) == false then
		SetFlag( player, 549517, 1 )
		CallPlot( player, "Z37_Quest427646_Voice", player )
	end
	return true
end

-- the warning voice; the flag is already given here, so a logout does not matter
function Z37_Quest427646_Voice( player )
	Z37_Message( player, "Z37_QUEST427646_01", C_LightGreen )
	Sleep( 25 )
	Z37_Message( player, "Z37_QUEST427646_02", C_Red )
	Sleep( 30 )
	Z37_Message( player, "Z37_QUEST427646_03", C_Red )
	Sleep( 40 )
	Z37_Message( player, "Z37_QUEST427646_04", C_LightGreen )
	Sleep( 40 )
	Z37_Message( player, "Z37_QUEST427646_05", C_LightGreen )
end

----------------------------------------------------------------------
-- Click quests that count a hidden kill object. "return true" lets the engine hide or lock
-- the object and bring it back after its revive time.
----------------------------------------------------------------------

-- 427653 Protection of the Resonance Stone Devices
function Z37_NPC124565_ClickBefore()
	return CheckAcceptQuest( OwnerID(), 427653 ) == true
end

function Z37_NPC124565_ClickAfter()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427653 ) == true then
		DW_QietKillOne( player, 109675 )
	end
	return true
end

-- 427666 Remove the Protection Crystals
function Z37_NPC124566_ClickBefore()
	return CheckAcceptQuest( OwnerID(), 427666 ) == true
end

function Z37_NPC124566_ClickAfter()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427666 ) == true then
		DW_QietKillOne( player, 109676 )
	end
	return true
end

-- 427699 Barricades in the Necropolis, 427731 daily version
function Z37_NPC124571_ClickBefore()
	return Z37_HasQuest( OwnerID(), 427699, 427731 )
end

function Z37_NPC124571_ClickAfter()
	local player = OwnerID()
	if Z37_HasQuest( player, 427699, 427731 ) == true then
		DW_QietKillOne( player, 109677 )
	end
	return true
end

----------------------------------------------------------------------
-- 427689 Attack of the Yasheedees: init of Ida Marten (same as Z34_Npc124187).
-- The quest itself is a normal kill quest.
----------------------------------------------------------------------

function Z37_Npc124546()
	local npc = OwnerID()
	WriteRoleValue( npc, EM_RoleValue_Register1, 0 )
	WriteRoleValue( npc, EM_RoleValue_Register2, 0 )
end

----------------------------------------------------------------------
-- 427670 Prevent the Soul Requiem: Aydan Highlander in the Necropolis.
-- 549523 = Minas killed in the Tomb of Souls. The quest note allows to finish by talking only.
----------------------------------------------------------------------

function Z37_NPC124530SK_00()
	local player = OwnerID()
	local npc = TargetID()
	if CheckAcceptQuest( player, 427670 ) == true and CheckFlag( player, 549514 ) == false then
		if CheckFlag( player, 549523 ) == true then
			AddSpeakOption( player, npc, "[SC_Z37_Q427670_02]", "Z37_NPC124530SK_01", 0 )
		else
			AddSpeakOption( player, npc, "[SC_Z37_Q427670_01]", "Z37_NPC124530SK_01", 0 )
		end
	end
	LoadQuestOption( player )
end

function Z37_NPC124530SK_01()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427670 ) == true and CheckFlag( player, 549514 ) == false then
		SetFlag( player, 549514, 1 )
	end
	LoadQuestOption( player )
end

----------------------------------------------------------------------
-- 243510 Magic Pipette (427660): blood of Lakon while fighting him
----------------------------------------------------------------------

function LuaS_243510_CHECK()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427660 ) ~= true then
		Z37_NotNeeded( player )
		return false
	end
	if CountBodyItem( player, 243534 ) >= 1 then
		Z37_Message( player, "Z37_QUEST427660_01", C_LightGreen )
		return false
	end
	local mob, good = Z37_Opponent( player, 109669 )
	if mob == nil then
		Z37_Message( player, "Z37_QUEST427660_05", C_Red )
		return false
	end
	if good == false then
		Z37_Message( player, "Z37_QUEST427660_06", C_Red )
		return false
	end
	return true
end

function LuaS_243510_USE()
	Z37_BeginCast( OwnerID(), "Z37_QUEST427660_04", 10, "LuaS_243510_USEEnd" )
end

function LuaS_243510_USEEnd( player, status )
	EndCastBar( player, status )
	local mob, good = Z37_Opponent( player, 109669 )
	if status > 0 and good == true and CheckAcceptQuest( player, 427660 ) == true and CountBodyItem( player, 243534 ) < 1 then
		GiveBodyItem( player, 243534, 1 )
		Z37_Message( player, "Z37_QUEST427660_02", C_LightGreen )
	else
		Z37_Message( player, "Z37_QUEST427660_03", C_Red )
	end
end

----------------------------------------------------------------------
-- 243512 Draconian Sleeping Potion (427664): Lakon gets the official buff 626394 "light sleep"
-- for a minute (he can neither attack nor be hurt), so the player can pass
----------------------------------------------------------------------

function LuaS_243512_CHECK()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427664 ) ~= true then
		Z37_NotNeeded( player )
		return false
	end
	local mob, good = Z37_Opponent( player, 109669 )
	if mob == nil then
		Z37_Message( player, "Z37_QUEST427664_05", C_Red )
		return false
	end
	if good == false then
		Z37_Message( player, "Z37_QUEST427664_06", C_Red )
		return false
	end
	return true
end

function LuaS_243512_USE()
	Z37_BeginCast( OwnerID(), "Z37_QUEST427664_04", 10, "LuaS_243512_USEEnd" )
end

function LuaS_243512_USEEnd( player, status )
	EndCastBar( player, status )
	local mob, good = Z37_Opponent( player, 109669 )
	if status > 0 and good == true and CheckAcceptQuest( player, 427664 ) == true then
		SetFlag( player, 549518, 1 )
		Z37_Message( player, "Z37_QUEST427664_02", C_LightGreen )
		if CheckBuff( mob, 626394 ) ~= true then
			AddBuff( mob, 626394, 0, 60 )
		end
		SetStopAttack( mob )
	else
		Z37_Message( player, "Z37_QUEST427664_03", C_Red )
	end
end

----------------------------------------------------------------------
-- 243535 Soulcatcher (427668): catch 5 Nonsentient Soul Corpora
----------------------------------------------------------------------

function LuaS_243535_CHECK()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427668 ) ~= true then
		Z37_NotNeeded( player )
		return false
	end
	if CountBodyItem( player, 243513 ) >= 5 then
		Z37_Message( player, "Z37_QUEST427668_01", C_LightGreen )
		return false
	end
	local mob, good = Z37_Opponent( player, 109664 )
	if mob == nil then
		Z37_Message( player, "Z37_QUEST427668_05", C_Red )
		return false
	end
	if good == false then
		Z37_Message( player, "Z37_QUEST427668_06", C_Red )
		return false
	end
	return true
end

function LuaS_243535_USE()
	Z37_BeginCast( OwnerID(), "Z37_QUEST427668_04", 10, "LuaS_243535_USEEnd" )
end

function LuaS_243535_USEEnd( player, status )
	EndCastBar( player, status )
	local mob, good = Z37_Opponent( player, 109664 )
	if status > 0 and good == true and CheckAcceptQuest( player, 427668 ) == true and CountBodyItem( player, 243513 ) < 5 then
		GiveBodyItem( player, 243513, 1 )
		Z37_Message( player, "Z37_QUEST427668_02", C_LightGreen )
		CallPlot( mob, "LuaFunc_ResetObj", mob )
	else
		Z37_Message( player, "Z37_QUEST427668_03", C_Red )
	end
end

----------------------------------------------------------------------
-- 243533 Fluctuation Sensor (427669): four places in the Necropolis
----------------------------------------------------------------------

-- flag of the place where the player stands and that is still missing;
-- second value: number of places that are still missing
function Z37_Quest427669_Place( player )
	local place = { 124573, 124574, 124575, 124576 }
	local flag = { 549519, 549520, 549521, 549522 }
	local found = nil
	local missing = 0
	for i = 1, 4, 1 do
		if CheckFlag( player, flag[i] ) == false then
			missing = missing + 1
			if found == nil and Z37_IsNear( player, place[i], 100 ) == true then
				found = flag[i]
			end
		end
	end
	return found, missing
end

function LuaS_243533_CHECK()
	local player = OwnerID()
	if CheckAcceptQuest( player, 427669 ) ~= true then
		Z37_NotNeeded( player )
		return false
	end
	local found, missing = Z37_Quest427669_Place( player )
	if missing == 0 then
		Z37_Message( player, "Z37_QUEST427669_01", C_LightGreen )
		return false
	end
	if found == nil then
		Z37_Message( player, "Z37_QUEST427669_03", C_Red )
		return false
	end
	return true
end

function LuaS_243533_USE()
	Z37_BeginCast( OwnerID(), "Z37_QUEST427669_04", 50, "LuaS_243533_USEEnd" )
end

function LuaS_243533_USEEnd( player, status )
	EndCastBar( player, status )
	if status <= 0 or CheckAcceptQuest( player, 427669 ) ~= true then
		return
	end
	local found, missing = Z37_Quest427669_Place( player )
	if found == nil then
		Z37_Message( player, "Z37_QUEST427669_03", C_Red )
		return
	end
	SetFlag( player, found, 1 )
	Z37_Message( player, "Z37_QUEST427669_05", C_LightGreen )
	if missing == 1 then
		-- last place: 549553 lets the client show Aydan Highlander (124530, giver of 427670)
		-- as soon as this quest is handed in; quest 427671 deletes the flag
		SetFlag( player, 549553, 1 )
	end
end

----------------------------------------------------------------------
-- 243519 Sketch Pad and 243520 Rune Analyzer (427683, daily 427709): at the Magic Circle 124563
----------------------------------------------------------------------

function Z37_Quest427683_Check( player, flag, keydone, keynothing )
	if Z37_HasQuest( player, 427683, 427709 ) ~= true then
		Z37_NotNeeded( player )
		return false
	end
	if CheckFlag( player, flag ) == true then
		Z37_Message( player, keydone, C_LightGreen )
		return false
	end
	if Z37_IsNear( player, 124563, 100 ) ~= true then
		Z37_Message( player, keynothing, C_Red )
		return false
	end
	return true
end

function Z37_Quest427683_End( player, status, flag, keydone )
	EndCastBar( player, status )
	if status > 0 and Z37_HasQuest( player, 427683, 427709 ) == true then
		SetFlag( player, flag, 1 )
		Z37_Message( player, keydone, C_LightGreen )
	end
end

function LuaS_243519_CHECK()
	return Z37_Quest427683_Check( OwnerID(), 549524, "Z37_QUEST427683_01", "Z37_QUEST427683_03" )
end

function LuaS_243519_USE()
	local player = OwnerID()
	Z37_Message( player, "Z37_QUEST427683_05", C_LightGreen )
	Z37_BeginCast( player, "Z37_QUEST427683_04", 50, "LuaS_243519_USEEnd" )
end

function LuaS_243519_USEEnd( player, status )
	Z37_Quest427683_End( player, status, 549524, "Z37_QUEST427683_01" )
end

function LuaS_243520_CHECK()
	return Z37_Quest427683_Check( OwnerID(), 549525, "Z37_QUEST427683_06", "Z37_QUEST427683_08" )
end

function LuaS_243520_USE()
	local player = OwnerID()
	Z37_Message( player, "Z37_QUEST427683_10", C_LightGreen )
	Z37_BeginCast( player, "Z37_QUEST427683_09", 50, "LuaS_243520_USEEnd" )
end

function LuaS_243520_USEEnd( player, status )
	Z37_Quest427683_End( player, status, 549525, "Z37_QUEST427683_06" )
end

----------------------------------------------------------------------
-- 243530 Energy Pressure Vessel (427703, daily 427719): at object 124578 in the Tomb of Souls
----------------------------------------------------------------------

function LuaS_243530_CHECK()
	local player = OwnerID()
	if Z37_HasQuest( player, 427703, 427719 ) ~= true then
		Z37_NotNeeded( player )
		return false
	end
	if CountBodyItem( player, 243531 ) >= 1 then
		Z37_Message( player, "Z37_QUEST427703_01", C_LightGreen )
		return false
	end
	if Z37_IsNear( player, 124578, 100 ) ~= true then
		Z37_Message( player, "Z37_QUEST427703_03", C_Red )
		return false
	end
	return true
end

function LuaS_243530_USE()
	Z37_BeginCast( OwnerID(), "Z37_QUEST427703_04", 50, "LuaS_243530_USEEnd" )
end

function LuaS_243530_USEEnd( player, status )
	EndCastBar( player, status )
	if status > 0 and Z37_HasQuest( player, 427703, 427719 ) == true and CountBodyItem( player, 243531 ) < 1 then
		GiveBodyItem( player, 243531, 1 )
		Z37_Message( player, "Z37_QUEST427703_05", C_LightGreen )
	end
end

----------------------------------------------------------------------
-- 243532 Key: offers quest 427705 (same as LuaQuest_427416)
----------------------------------------------------------------------

function LuaQuest_427705()
	local player = OwnerID()
	ClearBorder( player )
	AddBorderPage( player, GetQuestDetail( 427705, 1 ) )
	ShowBorder( player, 427705, "[243532]", "ScriptBorder_Texture_Paper" )
end

-- ---------------------------------------------------------------------------
-- portals between the Gray Citadel (zone 34) and Halfmoon Camp (zone 37)
-- arrival points and range: guess
-- ---------------------------------------------------------------------------

function Z37_NPC124259_Initial()	-- Vortis portal in zone 34
	SetPlot( OwnerID(), "touch", "Z37_NPC124259_Touch", 40 )
end

function Z37_NPC124259_Touch()
	local player = OwnerID()
	-- the client shows the portal as soon as quest 427578 is done
	if CheckCompleteQuest( player, 427578 ) == false then
		ScriptMessage( player, player, 0, "[SC_Q427268_16]", C_Red )
		return
	end
	if ChangeZone( player, 37, 0, -80, 366, -3680, 180 ) ~= true then
		ScriptMessage( player, player, 0, "[WARRING_ZONE_NOT_OPEN]", 0 )
	end
end

function Z37_NPC124659_Initial()	-- Gray Citadel portal in zone 37
	SetPlot( OwnerID(), "touch", "Z37_NPC124659_Touch", 40 )
end

function Z37_NPC124659_Touch()
	local player = OwnerID()
	if ChangeZone( player, 34, 0, -4260, 524, -3050, 0 ) ~= true then
		ScriptMessage( player, player, 0, "[WARRING_ZONE_NOT_OPEN]", 0 )
	end
end
