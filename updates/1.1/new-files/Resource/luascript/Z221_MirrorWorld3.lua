-- Mirror World III (zones 221, 222, 223) and the parts shared by all mirror worlds from 215 on:
-- fight frame, exit portals, reset item, chests, way in for tests.
-- The official server scripts are not available. Official: names of the functions, NPCs, skills,
-- buffs, checks. BEHAVIOUR GUESSED: when and how the skills are used (order, times, HP limits).

-- way in: mirror_x/y/z of the zone objects (the same values the mirror world window uses)
Z221_MirrorEntry = {
	[ 215 ] = { -3058 , 850 , -641 } ,
	[ 216 ] = { 539 , 860 , -1538 } ,
	[ 217 ] = { 8320 , 1150 , -2402 } ,
	[ 218 ] = { -1347 , 400 , -2208 } ,
	[ 219 ] = { -1372 , 592 , 1373 } ,
	[ 220 ] = { 3900 , 132 , 1224 } ,
	[ 221 ] = { -2767 , 435 , -934 } ,
	[ 222 ] = { 3183 , 472 , -946 } ,
	[ 223 ] = { 8698 , 704 , -648 } ,
	[ 224 ] = { 871 , 470 , -1440 } ,
	[ 225 ] = { 800 , 467 , 5895 } ,
	[ 226 ] = { 7195 , 660 , 6900 } ,
	[ 227 ] = { 1965 , 604 , -3684 } ,
	[ 228 ] = { 8406 , 61 , -2354 } ,
	[ 229 ] = { -10568 , 801 , -1545 } ,
};

-- running fights: [ boss ] = state
Z221_Fights = Z221_Fights or {};
-- exit portal objects per boss
Z221_Exits = Z221_Exits or {};

-- small helpers -------------------------------------------------------------------------------

function Z221_Alive( obj )
	if obj == nil or obj <= 0 or CheckID( obj ) == false then
		return false;
	end
	return ReadRoleValue( obj , EM_RoleValue_IsDead ) ~= 1;
end

function Z221_PlayerAlive( obj )
	if Z221_Alive( obj ) == false then
		return false;
	end
	return ReadRoleValue( obj , EM_RoleValue_IsPlayer ) == 1;
end

function Z221_Percent( obj )
	return ReadRoleValue( obj , EM_RoleValue_HP ) * 100 / math.max( ReadRoleValue( obj , EM_RoleValue_MaxHP ) , 1 );
end

function Z221_ZoneOf( obj )
	return math.fmod( ReadRoleValue( obj , EM_RoleValue_ZoneID ) , 1000 );
end

function Z221_Pos( obj )
	return ReadRoleValue( obj , EM_RoleValue_X ) , ReadRoleValue( obj , EM_RoleValue_Y ) , ReadRoleValue( obj , EM_RoleValue_Z );
end

-- floor point near x y z; bx by bz is a point known to be good, used if there is no floor
function Z221_Floor( x , z , bx , by , bz )
	local y = GetHeight( x , by , z );

	if y == nil or math.abs( y - by ) > 60 then
		return bx , by , bz;
	end
	return x , y , z;
end

-- point on the floor around an object
function Z221_Around( obj , dist , angle )
	local x , y , z = Z221_Pos( obj );
	local rad = math.rad( angle );

	return Z221_Floor( x + dist * math.cos( rad ) , z + dist * math.sin( rad ) , x , y , z );
end

-- fight frame ---------------------------------------------------------------------------------
-- st: boss, org, room, home, time (seconds), seen (players), objs (adds and objects),
-- pbuffs / bbuffs (buffs to remove from players / boss at the end), due (timers), next (announced)

-- called from luaevent_beginattack: must not sleep
function Z221_Start( tick , pbuffs , bbuffs )
	local boss = OwnerID();
	local old = Z221_Fights[ boss ];

	if old ~= nil then
		if GetSystime( 0 ) - old.beat < 5 then
			return nil;
		end
		Z221_Clean( old );
	end
	local st = { boss = boss , org = ReadRoleValue( boss , EM_RoleValue_OrgID ) , room = ReadRoleValue( boss , EM_RoleValue_RoomID ) ,
		tick = tick , pbuffs = pbuffs or {} , bbuffs = bbuffs or {} , time = 0 , empty = 0 , phase = 1 ,
		seen = {} , objs = {} , due = {} , beat = GetSystime( 0 ) };
	st.x , st.y , st.z = Z221_Pos( boss );
	st.dir = ReadRoleValue( boss , EM_RoleValue_Dir );
	Z221_Fights[ boss ] = st;
	Z221_See( st , TargetID() );
	CallPlot( boss , "Z221_Loop" , boss );
	return st;
end

function Z221_See( st , player )
	if Z221_PlayerAlive( player ) == true then
		st.seen[ player ] = ReadRoleValue( player , EM_RoleValue_DBID );
	end
end

function Z221_Loop( boss )
	local st = Z221_Fights[ boss ];

	Sleep( 10 );
	while st ~= nil and Z221_Fights[ boss ] == st do
		if Z221_Alive( boss ) == false then
			Z221_Stop( st , false );
			return;
		end
		st.beat = GetSystime( 0 );
		st.time = st.time + 1;

		local count = HateListCount( boss );
		for i = 0 , count - 1 do
			Z221_See( st , HateListInfo( boss , i , EM_HateListInfoType_GItemID ) );
		end
		-- nobody left for 3 seconds: the fight is lost
		if count > 0 then
			st.empty = 0;
			Z221_Second( st );
		else
			st.empty = st.empty + 1;
			if st.empty >= 3 then
				Z221_Stop( st , true );
				return;
			end
		end
		Sleep( 10 );
	end
end

function Z221_Second( st )
	local n = st.next;

	if n ~= nil then
		-- an announced skill is waiting
		if st.time < n.time then
			return;
		end
		if Z221_Busy( st ) == true and st.time < n.time + 5 then
			return;
		end
		st.next = nil;
		local target = n.target;
		if target ~= st.boss and Z221_PlayerAlive( target ) == false then
			target = Z221_Pick( st );
		end
		if target ~= nil then
			CastSpellLv( st.boss , target , n.magic , 0 );
		end
		return;
	end
	st.tick( st );
end

function Z221_Clean( st )
	for _ , o in ipairs( st.objs ) do
		-- the id may belong to something else by now
		if CheckID( o.id ) == true and ReadRoleValue( o.id , EM_RoleValue_OrgID ) == o.org then
			DelObj( o.id );
		end
	end
	st.objs = {};
	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid then
			for _ , buff in ipairs( st.pbuffs ) do
				CancelBuff( player , buff );
			end
		end
	end
end

-- reset = players lost or left: the boss is ready for the next try
function Z221_Stop( st , reset )
	local boss = st.boss;

	if Z221_Fights[ boss ] ~= st then
		return;
	end
	Z221_Fights[ boss ] = nil;
	Z221_Clean( st );
	if CheckID( boss ) == false then
		return;
	end
	LockHP( boss , 0 , "Z221_Nothing" );
	for _ , buff in ipairs( st.bbuffs ) do
		CancelBuff( boss , buff );
	end
	if reset == true and Z221_Alive( boss ) == true then
		MagicInterrupt( boss );
		SetPos( boss , st.x , st.y , st.z , st.dir );
		WriteRoleValue( boss , EM_RoleValue_HP , ReadRoleValue( boss , EM_RoleValue_MaxHP ) );
	end
end

function Z221_Nothing()
	return true;
end

-- called from luaevent_endattack: must not sleep
function Z221_EndAttack()
	local boss = OwnerID();

	if Z221_Fights[ boss ] ~= nil then
		CallPlot( boss , "Z221_EndLater" , boss );
	end
end

function Z221_EndLater( boss )
	local st = Z221_Fights[ boss ];

	Sleep( 5 );
	if st ~= nil and Z221_Fights[ boss ] == st and Z221_Alive( boss ) == true and HateListCount( boss ) == 0 then
		Z221_Stop( st , true );
	end
end

-- called from the death scripts: must not sleep
function Z221_BossDead()
	local st = Z221_Fights[ OwnerID() ];

	if st ~= nil then
		Z221_Stop( st , false );
	end
	return true;
end

-- players of the fight that are still here and alive
function Z221_Players( st )
	local list = {};
	local zone = Z221_ZoneOf( st.boss );

	for player , dbid in pairs( st.seen ) do
		if Z221_PlayerAlive( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid
			and Z221_ZoneOf( player ) == zone and ReadRoleValue( player , EM_RoleValue_RoomID ) == st.room then
			table.insert( list , player );
		end
	end
	return list;
end

function Z221_Pick( st )
	local list = Z221_Players( st );

	if table.getn( list ) == 0 then
		return nil;
	end
	return list[ DW_Rand( table.getn( list ) ) ];
end

-- the player with the greatest distance to the boss
function Z221_Farthest( st )
	local best , bestdist;

	for _ , player in ipairs( Z221_Players( st ) ) do
		local dist = GetDistance( st.boss , player );
		if best == nil or dist > bestdist then
			best = player;
			bestdist = dist;
		end
	end
	return best;
end

function Z221_Target( st )
	local target = ReadRoleValue( st.boss , EM_RoleValue_AttackTargetID );

	if Z221_PlayerAlive( target ) == true then
		return target;
	end
	return Z221_Pick( st );
end

function Z221_Say( st , text )
	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid then
			ScriptMessage( st.boss , player , 2 , text , 0 );
			ScriptMessage( st.boss , player , 0 , text , 0 );
		end
	end
end

function Z221_Busy( st )
	return ReadRoleValue( st.boss , EM_RoleValue_SpellMagicID ) > 0;
end

-- timer: true every "every" seconds, the first time after "first" seconds
function Z221_Due( st , name , first , every )
	if st.due[ name ] == nil then
		st.due[ name ] = st.time + first;
	end
	if st.time < st.due[ name ] then
		return false;
	end
	st.due[ name ] = st.time + every;
	return true;
end

function Z221_Cast( st , target , magic )
	if target == nil then
		return false;
	end
	return CastSpellLv( st.boss , target , magic , 0 );
end

-- name the skill, cast it some seconds later
function Z221_Announce( st , target , magic , delay , text )
	if target == nil then
		return;
	end
	Z221_Say( st , text or "["..st.org.."]: ["..magic.."]!" );
	st.next = { time = st.time + delay , target = target , magic = magic };
end

-- creates an add or object of the fight; removed at the end of the fight, at the latest after live seconds
function Z221_Create( st , org , x , y , z , live , fighter )
	local obj = CreateObj( org , x , y , z , 0 , 1 );

	if obj == nil or obj <= 0 then
		return nil;
	end
	if fighter == false then
		Z221_Passive( obj );
	end
	WriteRoleValue( obj , EM_RoleValue_LiveTime , live );
	SetRoleCamp( obj , "Monster" );
	AddToPartition( obj , st.room );
	table.insert( st.objs , { id = obj , org = org } );
	return obj;
end

function Z221_Passive( obj )
	SetModeEx( obj , EM_SetModeType_Mark , false );
	SetModeEx( obj , EM_SetModeType_ShowRoleHead , false );
	SetModeEx( obj , EM_SetModeType_Fight , false );
	SetModeEx( obj , EM_SetModeType_Strikback , false );
	SetModeEx( obj , EM_SetModeType_Searchenemy , false );
	SetModeEx( obj , EM_SetModeType_Move , false );
end

-- fighting add next to the boss that goes for a player
function Z221_AddFighter( st , org , dist , angle , live )
	local x , y , z = Z221_Around( st.boss , dist , angle );
	local obj = Z221_Create( st , org , x , y , z , live , true );

	if obj ~= nil then
		local player = Z221_Pick( st );
		if player ~= nil then
			SetAttack( obj , player );
		end
	end
	return obj;
end

-- number of living adds of a kind
function Z221_Count( st , org )
	local n = 0;

	for _ , o in ipairs( st.objs ) do
		if o.org == org and Z221_Alive( o.id ) == true and ReadRoleValue( o.id , EM_RoleValue_OrgID ) == org then
			n = n + 1;
		end
	end
	return n;
end

function Z221_Remove( obj , org )
	if CheckID( obj ) == true and ReadRoleValue( obj , EM_RoleValue_OrgID ) == org then
		DelObj( obj );
	end
end

-- invisible object on the ground: shown by a buff, after "delay" seconds it casts "magic" around itself
-- "count" times, every "every" seconds
function Z221_Zone( st , org , buff , x , y , z , delay , magic , count , every )
	local obj = Z221_Create( st , org , x , y , z , delay + count * every + 5 , false );

	if obj ~= nil then
		AddBuff( obj , buff , 0 , -1 );
		CallPlot( obj , "Z221_ZoneRun" , obj , org , delay , magic , count , every );
	end
	return obj;
end

function Z221_ZoneRun( obj , org , delay , magic , count , every )
	Sleep( delay * 10 );
	for i = 1 , count do
		if CheckID( obj ) == false then
			return;
		end
		SysCastSpellLv( obj , obj , magic , 0 );
		Sleep( every * 10 );
	end
	Z221_Remove( obj , org );
end

function Z221_ZoneAt( st , player , org , buff , delay , magic , count , every )
	if player == nil then
		return nil;
	end
	local x , y , z = Z221_Pos( player );
	return Z221_Zone( st , org , buff , x , y , z , delay , magic , count , every );
end

-- way out -------------------------------------------------------------------------------------

-- AutoPlot of the portals at the entrance (official name, was missing)
function ZONE_MIRRORWORLD_OUTDOOR_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_MIRRORWORLD_OUTDOOR_2" , 0 );
end

-- a player walks into the portal: back to the mirror place, the same point as the older worlds
function ZONE_MIRRORWORLD_OUTDOOR_2()
	local player = OwnerID();

	if ReadRoleValue( player , EM_RoleValue_IsPlayer ) ~= 1 then
		return;
	end
	if ChangeZone( player , 2 , 0 , 5795 , 50 , -2930 , 0 ) == false then
		ScriptMessage( player , player , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
	end
end

-- death script of the bosses; part 1 / 2 / 3 of the world = colour of the portal
function YoYo_MirrorWorld_ShowExport( part )
	local boss = OwnerID();
	local room = ReadRoleValue( boss , EM_RoleValue_RoomID );
	local portals = { 106138 , 106144 , 105946 };

	Z221_BossDead();
	-- a second death of the same boss replaces the portal
	for _ , o in ipairs( Z221_Exits[ boss ] or {} ) do
		Z221_Remove( o.id , o.org );
	end
	local x , y , z = Z221_Around( boss , 60 , ReadRoleValue( boss , EM_RoleValue_Dir ) + 180 );
	local list = {};
	for _ , p in ipairs( { { 102671 , 0 } , { portals[ part ] or 105946 , 45 } } ) do
		local obj = CreateObj( p[ 1 ] , x , y + p[ 2 ] , z , 0 , 1 );
		if obj ~= nil and obj > 0 then
			Z221_Passive( obj );
			SetModeEx( obj , EM_SetModeType_Gravity , false );
			SetModeEx( obj , EM_SetModeType_Obstruct , false );
			AddToPartition( obj , room );
			table.insert( list , { id = obj , org = p[ 1 ] } );
			if p[ 2 ] > 0 then
				SetPlot( obj , "Collision" , "ZONE_MIRRORWORLD_OUTDOOR_2" , 0 );
			end
		end
	end
	Z221_Exits[ boss ] = list;

	local players = SearchRangePlayer( boss , 1000 );
	local i = 0;
	while players[ i ] ~= nil and players[ i ] ~= -1 do
		ScriptMessage( boss , players[ i ] , 2 , "[SC_MIRRORWORLD_SHOWEXPORT]" , 0 );
		ScriptMessage( boss , players[ i ] , 0 , "[SC_MIRRORWORLD_SHOWEXPORT]" , 0 );
		i = i + 1;
	end
	return true;
end

-- way in --------------------------------------------------------------------------------------
-- officially the mirror world window does this. For tests: /gm ? pcall Z221_MirrorEnter(221)

function Z221_MirrorEnter( zone )
	local player = OwnerID();
	local pos = Z221_MirrorEntry[ zone ];

	if pos == nil or ReadRoleValue( player , EM_RoleValue_IsPlayer ) ~= 1 then
		return false;
	end
	if ChangeZone( player , zone , -1 , pos[ 1 ] , pos[ 2 ] , pos[ 3 ] , 0 ) == false then
		ScriptMessage( player , player , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
		return false;
	end
	return true;
end

-- item 201772: gives back the three entries per day of every mirror world
-- 1500 = week instance counters of the player (no Lua name for it), 3 = full
function YoYo_MirrorWorld_Reset( mode )
	local player = OwnerID();

	if mode == "CHECK" then
		for i = 0 , 4 do
			if ReadRoleValue( player , 1500 + i ) < 3 then
				return true;
			end
		end
		ScriptMessage( player , player , 1 , "[SYS_WEEKINSTANCE_RESET_FAIL]" , 0 );
		return false;
	end
	if WeekInstancesReset() == true then
		ScriptMessage( player , player , 1 , "[SYS_WEEKINSTANCE_RESET_OK]" , 0 );
		return true;
	end
	ScriptMessage( player , player , 1 , "[SYS_WEEKINSTANCE_RESET_FAIL]" , 0 );
	return false;
end

-- chests --------------------------------------------------------------------------------------
-- like the older worlds: 5 Mysterious Chests (104529) at random places. AutoPlot of 105984

Z221_ChestPos = {
	[ 221 ] = { { -2320 , 432 , -840 } , { -2240 , 426.7 , -560 } , { -2080 , 443.2 , -200 } , { -1160 , 424 , -560 } , { -1200 , 461.8 , -160 } , { -960 , 429.9 , -880 } , { -1360 , 458.5 , -880 } , { -1640 , 503.8 , -1000 } , { -1040 , 451.5 , -1400 } , { -2080 , 451.2 , -1000 } } ,
	[ 222 ] = { { 3440 , 472.9 , -1160 } , { 3440 , 472.9 , -720 } , { 3640 , 482.7 , -1320 } , { 3600 , 501.6 , -560 } , { 3840 , 484.2 , -560 } , { 3640 , 483.1 , -1600 } , { 4040 , 472.9 , -880 } , { 4040 , 472.7 , -280 } , { 4240 , 472.7 , -1480 } , { 4360 , 473 , -640 } } ,
	[ 223 ] = { { 8560 , 704.2 , -800 } , { 8520 , 711.2 , -480 } , { 8840 , 711.2 , -480 } , { 8600 , 803.4 , -1040 } , { 8600 , 942.5 , -1360 } , { 9400 , 723.5 , -760 } , { 8760 , 1015.5 , -1800 } , { 9640 , 708 , 40 } , { 9680 , 704.2 , 320 } , { 8680 , 704.2 , 320 } } ,
	[ 224 ] = { { 640 , 469.4 , -1520 } , { 640 , 470.4 , -1200 } , { 960 , 469.4 , -1120 } , { 1520 , 470.4 , -1320 } , { 640 , 470.4 , -880 } , { 640 , 474.9 , -640 } , { 720 , 470.4 , -320 } , { 1000 , 486.7 , -160 } , { 800 , 470.4 , 40 } , { 1760 , 469.4 , -120 } } ,
	[ 225 ] = { { 920 , 467.5 , 6080 } , { 1280 , 467.5 , 5720 } , { 1240 , 467.5 , 6080 } , { 680 , 477 , 6560 } , { 1600 , 480.3 , 5760 } , { 0 , 467.5 , 6560 } , { 1880 , 475.1 , 6280 } , { 320 , 477 , 6200 } , { 2120 , 467.5 , 6360 } , { 320 , 473.4 , 5960 } } ,
	[ 226 ] = { { 7000 , 666.3 , 6680 } , { 7400 , 659.9 , 6680 } , { 7000 , 659.9 , 6280 } , { 6840 , 671.5 , 5960 } , { 6520 , 671.5 , 6120 } , { 6520 , 658.9 , 6440 } , { 6800 , 659.9 , 6360 } , { 6520 , 658.9 , 6680 } , { 6840 , 671.5 , 6920 } , { 6520 , 671.5 , 7080 } } ,
	[ 227 ] = { { 1840 , 604.5 , -3280 } , { 2080 , 610.1 , -2440 } , { 1520 , 738.2 , -2240 } , { 1800 , 738.2 , -2520 } , { 1920 , 738.2 , -2240 } , { 1120 , 739.7 , -2400 } , { 1000 , 730.4 , -1960 } , { 1360 , 730.4 , -1920 } , { 1400 , 730.4 , -1720 } , { 1840 , 736.8 , -1600 } } ,
	[ 228 ] = { { 8280 , 61.3 , -2520 } , { 8560 , 61.3 , -2520 } , { 8160 , 74.9 , -2160 } , { 8600 , 61.3 , -2040 } , { 7880 , 61.3 , -2480 } , { 8960 , 61.3 , -2520 } , { 8240 , 61.3 , -1680 } , { 7520 , 79.5 , -1600 } , { 7520 , 80.2 , -800 } , { 7320 , 73.1 , 0 } } ,
	[ 229 ] = { { -10440 , 804.8 , -1800 } , { -10320 , 816.4 , -1520 } , { -10880 , 786.2 , -1200 } , { -10080 , 836.9 , -1840 } , { -11040 , 758.2 , -1560 } , { -11160 , 782.1 , -1160 } , { -11360 , 729.1 , -1360 } , { -11440 , 728.9 , -1680 } , { -11960 , 859.2 , -920 } , { -12160 , 834.9 , -1640 } } ,
};

function Z221_ChestControl()
	local control = OwnerID();
	local room = ReadRoleValue( control , EM_RoleValue_RoomID );
	local free = {};

	for _ , pos in ipairs( Z221_ChestPos[ Z221_ZoneOf( control ) ] or {} ) do
		table.insert( free , pos );
	end
	Sleep( 10 );
	for n = 1 , 5 do
		if table.getn( free ) == 0 then
			break;
		end
		local pos = table.remove( free , DW_Rand( table.getn( free ) ) );
		local chest = CreateObj( 104529 , pos[ 1 ] , pos[ 2 ] , pos[ 3 ] , 0 , 1 );
		if chest ~= nil and chest > 0 then
			SetModeEx( chest , EM_SetModeType_Searchenemy , false );
			SetModeEx( chest , EM_SetModeType_Fight , false );
			SetModeEx( chest , EM_SetModeType_Move , false );
			SetModeEx( chest , EM_SetModeType_Strikback , false );
			AddToPartition( chest , room );
			BeginPlot( chest , "sasa_104529_Treasure" , 0 );
		end
	end
end

-- 221 Alis --------------------------------------------------------------------------------------
-- Shred stacks bleeding, Wild Charge goes to the farthest player, Power Blow is announced (step out
-- of the front). At 60 and 30 percent: rage, three charges in a row and a Power Blow.

function MirrorWorld_100043_InitLua()
	Z221_Start( MirrorWorld_100043_Second );
end

function MirrorWorld_100043_Second( st )
	local percent = Z221_Percent( st.boss );
	local fast = 0;

	if Z221_Busy( st ) == true then
		return;
	end
	if ( st.phase == 1 and percent <= 60 ) or ( st.phase == 2 and percent <= 30 ) then
		st.phase = st.phase + 1;
		st.charges = 3;
		Z221_Say( st , "[100043]: [493051]!" );
		return;
	end
	if st.charges ~= nil then
		if math.fmod( st.time , 2 ) == 0 then
			st.charges = st.charges - 1;
			Z221_Cast( st , Z221_Pick( st ) , 493051 );
			if st.charges <= 0 then
				st.charges = nil;
				Z221_Announce( st , st.boss , 493050 , 2 );
			end
		end
		return;
	end
	if st.phase >= 3 then
		fast = 4;
	end
	if Z221_Due( st , "blow" , 12 , 18 - fast ) == true then
		Z221_Announce( st , st.boss , 493050 , 2 );
	elseif Z221_Due( st , "charge" , 6 , 15 - fast ) == true then
		Z221_Cast( st , Z221_Farthest( st ) , 493051 );
	elseif Z221_Due( st , "shred" , 3 , 3 ) == true then
		Z221_Cast( st , Z221_Target( st ) , 493052 );
	end
end

-- 222 Forensa -----------------------------------------------------------------------------------
-- light and shadow in turn: the Holy Fount heals him, the Shadow Altar hurts everybody. After 15
-- seconds he starts the big spell of that side (5 seconds); destroying the object stops it.
-- Below 35 percent both stand at the same time.

function MirrorWorld_100050_InitLua()
	Z221_Start( MirrorWorld_100050_Second );
end

function MirrorWorld_100050_Clear()
	Z221_EndAttack();
end

function MirrorWorld_100050_Dead()
	return YoYo_MirrorWorld_ShowExport( 2 );
end

function MirrorWorld_100050_Second( st )
	local boss = st.boss;

	-- the object of the running big spell is gone: stop the spell
	if st.big ~= nil then
		if Z221_Alive( st.big.obj ) == false then
			MagicInterrupt( boss );
			st.big = nil;
		elseif st.time >= st.big.time then
			SysCastSpellLv( boss , boss , st.big.effect , 0 );
			Z221_Remove( st.big.obj , st.big.org );
			st.big = nil;
		end
		return;
	end
	if Z221_Busy( st ) == true then
		return;
	end
	-- the summoning spell is over: here is the object
	if st.summon ~= nil then
		for _ , org in ipairs( st.summon ) do
			local x , y , z = Z221_Around( boss , 110 , DW_Rand( 360 ) );
			local obj = Z221_Create( st , org , x , y , z , 60 , false );
			if obj ~= nil then
				-- can be attacked, does nothing by itself
				SetModeEx( obj , EM_SetModeType_Mark , true );
				SetModeEx( obj , EM_SetModeType_Fight , true );
				SetModeEx( obj , EM_SetModeType_ShowRoleHead , true );
				CallPlot( obj , "MirrorWorld_100050_Pulse" , obj , org );
				st[ org ] = { obj = obj , org = org , time = st.time + 15 };
			end
		end
		st.summon = nil;
		return;
	end
	for _ , org in ipairs( { 100084 , 100085 } ) do
		local o = st[ org ];
		if o ~= nil and Z221_Alive( o.obj ) == false then
			st[ org ] = nil;
		elseif o ~= nil and st.time >= o.time then
			st[ org ] = nil;
			o.time = st.time + 5;
			if org == 100084 then
				o.effect = 499915;
				Z221_Say( st , "Destroy the Holy Fount before its light heals [100050]!" );
				Z221_Cast( st , boss , 490090 );
			else
				o.effect = 499916;
				Z221_Say( st , "Destroy the Shadow Altar before the darkness strikes everyone!" );
				Z221_Cast( st , boss , 490091 );
			end
			st.big = o;
			return;
		end
	end
	if st[ 100084 ] == nil and st[ 100085 ] == nil and Z221_Due( st , "summon" , 8 , 30 ) == true then
		if Z221_Percent( boss ) <= 35 then
			st.summon = { 100084 , 100085 };
			Z221_Say( st , "[100050]: [490057]! [490058]!" );
			Z221_Cast( st , boss , 490058 );
		elseif st.shadow == true then
			st.shadow = false;
			st.summon = { 100085 };
			Z221_Say( st , "[100050]: [490058]!" );
			Z221_Cast( st , boss , 490058 );
		else
			st.shadow = true;
			st.summon = { 100084 };
			Z221_Say( st , "[100050]: [490057]!" );
			Z221_Cast( st , boss , 490057 );
		end
	elseif Z221_Due( st , "arrow" , 4 , 6 ) == true then
		if st[ 100085 ] ~= nil then
			Z221_Cast( st , Z221_Pick( st ) , 490056 );
		else
			Z221_Cast( st , Z221_Pick( st ) , 490055 );
		end
	end
end

-- fount: 1 percent healing, altar: 2 percent damage, every 3 seconds
function MirrorWorld_100050_Pulse( obj , org )
	local magic = 490093;

	if org == 100084 then
		magic = 490092;
	end
	for i = 1 , 20 do
		Sleep( 30 );
		if Z221_Alive( obj ) == false then
			return;
		end
		SysCastSpellLv( obj , obj , magic , 0 );
	end
end

-- 223 Shados ------------------------------------------------------------------------------------
-- The players get High / Middle / Low Block (buff 500309). He names his next blow, the matching block
-- stops it. One blow, below 66 percent two and below 33 percent three different ones in a row.

function MirrorWorld_100263_InitLua()
	Z221_Start( MirrorWorld_100263_Second , { 500309 , 500250 , 500251 , 500252 } );
end

-- check of 500268 / 500298 / 500306: no effect on a target with the matching block
function MirrorWorld_100263_SkillCheck( kind )
	return CheckBuff( TargetID() , 500249 + kind ) ~= true;
end

function MirrorWorld_100263_Second( st )
	for _ , player in ipairs( Z221_Players( st ) ) do
		if CheckBuff( player , 500309 ) == false then
			AddBuff( player , 500309 , 0 , 600 );
		end
	end
	if st.told ~= true then
		st.told = true;
		Z221_Say( st , "[100263] names every blow. Answer with the matching block!" );
	end
	if Z221_Busy( st ) == true then
		return;
	end
	if st.series == nil then
		if Z221_Due( st , "blow" , 5 , 10 ) == false then
			return;
		end
		local percent = Z221_Percent( st.boss );
		local all = { 493073 , 493074 , 493075 };
		local n = 1;
		if percent <= 33 then
			n = 3;
		elseif percent <= 66 then
			n = 2;
		end
		st.series = {};
		for i = 1 , n do
			table.insert( st.series , table.remove( all , DW_Rand( table.getn( all ) ) ) );
		end
		st.blow = st.time;
	end
	-- 6 seconds between two blows: the blocks have 5 seconds of cooldown in common
	if st.time >= st.blow then
		st.blow = st.time + 6;
		Z221_Announce( st , Z221_Target( st ) , table.remove( st.series , 1 ) , 2 );
		if table.getn( st.series ) == 0 then
			st.series = nil;
			st.due.blow = st.time + 10;
		end
	end
end

-- portal in Varanas (zone 2), beside the place where the mirror worlds let the players out. NEW, not official:
-- officially only the mirror world window leads in, and the server refuses zones 220-235 there.
Z221_GateOpen = Z221_GateOpen or {};
Z221_GateList = {
	{ 221 , "III" , 100043 } , { 222 , "III" , 100050 } , { 223 , "III" , 100263 } ,
	{ 224 , "IV" , 100313 } , { 225 , "IV" , 100322 } , { 226 , "IV" , 100324 } ,
	{ 227 , "V" , 107437 } , { 228 , "V" , 104425 } , { 229 , "V" , 104378 }
};

function Z221_MirrorGate_Init()
	SetPlot( OwnerID() , "range" , "Z221_MirrorGate_Range" , 60 );
end

function Z221_MirrorGate_Range()
	local player = OwnerID();
	local now = GetTickCount();
	local last = Z221_GateOpen[ player ];

	if ReadRoleValue( player , EM_RoleValue_IsPlayer ) ~= 1 then
		return;
	end
	if last ~= nil and now >= last and now - last < 3000 then
		return;
	end
	Z221_GateOpen[ player ] = now;
	BeginPlot( player , "Z221_MirrorGate_Dialog" , 0 );
end

function Z221_MirrorGate_Dialog()
	local player = OwnerID();

	DialogCreate( player , EM_LuaDialogType_Select , "Mirror World" );
	for _ , gate in ipairs( Z221_GateList ) do
		DialogSelectStr( player , "Mirror World "..gate[ 2 ]..": ["..gate[ 3 ].."]" );
	end
	DialogSelectStr( player , "[SC_CANCEL]" );
	if DialogSendOpen( player ) == false then
		ScriptMessage( player , player , 1 , "[SYS_FIXEQ_DATA_ERROR]" , 0 );
		return;
	end
	local choice = Hsiang_GetDialogResoult( player );
	DialogClose( player );
	local gate = Z221_GateList[ choice + 1 ];
	-- still at the gate? the window can stay open for ten minutes
	if gate ~= nil and ReadRoleValue( player , EM_RoleValue_ZoneID ) == 2 and ReadRoleValue( player , EM_RoleValue_IsDead ) ~= 1 then
		Z221_MirrorEnter( gate[ 1 ] );
	end
end
