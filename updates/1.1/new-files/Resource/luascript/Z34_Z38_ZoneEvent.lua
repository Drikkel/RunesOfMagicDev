-- Zone events of zones 34, 35, 37 and 38 (zone 36 has its own in Z36_Quests.lua).
-- The zone server calls LuaFunc_InitZone_<zone> at start. Without it the daily
-- quests (Lua_ZonePE_3th_GetScore) stop with an error and leave the quest NPC locked.
-- Numbers as in the original zone 33; texts are the official ones of each zone.
function Lua_ZonePE_Z34to38_Set( zone )
	local key = "SC_Z"..zone.."_EVENT_"
	local setting = {}

	ZonePE_3th_Global = setting
	ZonePE_3th_BonusTop = {}
	ZonePE_3th_JoinList = {}

	setting["MapID"] = 10000 + zone
	setting["MaxScore"] = 6000
	setting["ExCha_Ratio"] = 100
	setting["ExCha_Max"] = 10
	setting["ItemID"] = EM_RoleValue_EnergyJusticeCoin
	setting["ExBonus"] = { 25, 20, 15, 10, 5 }
	setting["Shop"] = {}
	setting["PE_Name"] = key.."NAME"
	setting["PE_Desc"] = key.."NAMEDES"
	setting["PH_Name"] = { key.."RESET", key.."STATE" }
	setting["PH_Desc"] = { key.."RESET_DESC", key.."STATE_DESC" }
	setting["OB_Name"] = key.."CON"
	setting["OB_Desc"] = key.."CONDESC"
	setting["StartMsg"] = "[SC_ZONE_PE_3TH_ST1START]"
	setting["FailMsg"] = "[SC_ZONE_PE_3TH_FAIL]"
	setting["EndMsg"] = "[SC_ZONE_PE_3TH_ST1OVER]"
	setting["BonusMsg"] = "[SC_ZONE_PE_3TH_NAMELIST]"
	setting["RankMsg"] = "[SC_ZONE_PE_3TH_NAMELIST_ALL]"
	Lua_ZonePE_3th_PESet()
end

function LuaFunc_InitZone_34( RoomID )
	Lua_ZonePE_Z34to38_Set( 34 )
end

function LuaFunc_InitZone_35( RoomID )
	Lua_ZonePE_Z34to38_Set( 35 )
end

function LuaFunc_InitZone_37( RoomID )
	Lua_ZonePE_Z34to38_Set( 37 )
end

function LuaFunc_InitZone_38( RoomID )
	Lua_ZonePE_Z34to38_Set( 38 )
end
