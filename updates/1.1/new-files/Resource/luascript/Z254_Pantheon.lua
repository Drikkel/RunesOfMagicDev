-- New Pantheon, zones 254 (hard), 255 (normal), 256 (easy): common part of the five boss fights.
-- The official server scripts are not available. Official: NPCs, adds, helper objects, skills, buffs, speech texts and
-- the Dor_Z254_... / z38_boss... function names. GUESSED: order, times, HP limits, numbers of adds, positions.
-- Z254_Boss_Init is the AutoPlot of every placed boss; the NPC id tells the fight and the difficulty.
-- One loop per boss, one step per second. A step never sleeps: everything later goes through Z254_After, so a reset
-- or the death of the boss cancels all of it.

Z254_State = Z254_State or {};		-- [ boss ] = fight
Z254_Owner = Z254_Owner or {};		-- [ object of a fight ] = boss

-- [ boss id ] = { fight , difficulty 1 hard / 2 normal / 3 easy }
Z254_Boss = {
	[ 107004 ] = { 1 , 1 } , [ 107013 ] = { 1 , 2 } , [ 107022 ] = { 1 , 3 } ,
	[ 107006 ] = { 2 , 1 } , [ 107015 ] = { 2 , 2 } , [ 107024 ] = { 2 , 3 } ,
	[ 107008 ] = { 3 , 1 } , [ 107017 ] = { 3 , 2 } , [ 107026 ] = { 3 , 3 } ,
	[ 107005 ] = { 4 , 1 } , [ 107018 ] = { 4 , 2 } , [ 107027 ] = { 4 , 3 } ,
	[ 107012 ] = { 5 , 1 } , [ 107021 ] = { 5 , 2 } , [ 107030 ] = { 5 , 3 }
};

-- numbers per difficulty: skill level, players per skill, adds per wave, highest number of adds, shield stacks,
-- and the official NPCs of the difficulty
Z254_Num = {
	{ lv = 2 , targets = 3 , adds = 4 , most = 8 , shield = 40 , enrage = 480 ,
		snakes = { 107019 , 107020 , 107023 , 107028 } , form = 626411 , ghost = 106994 , chest = 107000 } ,
	{ lv = 1 , targets = 2 , adds = 3 , most = 6 , shield = 30 , enrage = 600 ,
		snakes = { 107029 , 109814 , 109811 , 109812 } , form = 626412 , ghost = 106995 , chest = 107001 } ,
	{ lv = 0 , targets = 1 , adds = 2 , most = 4 , shield = 20 , enrage = 720 ,
		snakes = { 109813 , 109814 , 109815 , 109816 } , form = 626413 , ghost = 106996 , chest = 107002 }
};

-- small helpers -------------------------------------------------------------------------------

function Z254_Exists( obj )
	return obj ~= nil and obj ~= false and obj > 0 and CheckID( obj ) == true;
end

function Z254_Alive( obj )
	return Z254_Exists( obj ) == true and ReadRoleValue( obj , EM_RoleValue_IsDead ) ~= 1;
end

function Z254_PlayerAlive( obj )
	return Z254_Alive( obj ) == true and ReadRoleValue( obj , EM_RoleValue_IsPlayer ) == 1;
end

function Z254_Dist( obj , x , z )
	local dx = ReadRoleValue( obj , EM_RoleValue_X ) - x;
	local dz = ReadRoleValue( obj , EM_RoleValue_Z ) - z;
	return math.sqrt( dx * dx + dz * dz );
end

function Z254_Between( a , b )
	return Z254_Dist( a , ReadRoleValue( b , EM_RoleValue_X ) , ReadRoleValue( b , EM_RoleValue_Z ) );
end

-- the player who was in the fight is still himself and in this dungeon
function Z254_Here( st , player , dbid )
	return CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid
		and math.fmod( ReadRoleValue( player , EM_RoleValue_ZoneID ) , 1000 ) == st.zone
		and ReadRoleValue( player , EM_RoleValue_RoomID ) == st.room;
end

-- players of the fight; alive = only living ones near the boss room
function Z254_Players( st , alive )
	local list = {};

	for player , dbid in pairs( st.seen ) do
		if Z254_Here( st , player , dbid ) == true and ( alive ~= true
			or ( Z254_PlayerAlive( player ) == true and Z254_Dist( player , st.x , st.z ) < 700 ) ) then
			table.insert( list , player );
		end
	end
	return list;
end

-- up to n random living players; spare = left out if there is anybody else
function Z254_Pick( st , n , spare )
	local pool = {};
	local list = {};

	for _ , player in ipairs( Z254_Players( st , true ) ) do
		if player ~= spare then
			table.insert( pool , player );
		end
	end
	if table.getn( pool ) == 0 and spare ~= nil and Z254_PlayerAlive( spare ) == true then
		table.insert( pool , spare );
	end
	while table.getn( list ) < n and table.getn( pool ) > 0 do
		table.insert( list , table.remove( pool , DW_Rand( table.getn( pool ) ) ) );
	end
	return list;
end

function Z254_Tank( st )
	local tank = ReadRoleValue( st.boss , EM_RoleValue_AttackTargetID );

	if Z254_PlayerAlive( tank ) == true then
		return tank;
	end
	return Z254_Pick( st , 1 )[ 1 ];
end

function Z254_Say( st , text )
	for _ , player in ipairs( Z254_Players( st , false ) ) do
		ScriptMessage( st.boss , player , 2 , text , 0 );
		ScriptMessage( st.boss , player , 0 , text , 0 );
	end
end

-- "Boss: skill!" from the official names, where no official speech exists
function Z254_SaySkill( st , skill )
	Z254_Say( st , "["..st.org.."]: ["..skill.."]!" );
end

-- the same with the name of the player who has to do something, and a warning line for this player
function Z254_SayAt( st , skill , player )
	Z254_Say( st , "["..st.org.."]: ["..skill.."] - "..GetName( player ).."!" );
	ScriptMessage( st.boss , player , 1 , "["..skill.."]!" , 0 );
end

-- a point of the round boss room
function Z254_Inside( st , x , z )
	local dx = x - st.x;
	local dz = z - st.z;
	local len = math.sqrt( dx * dx + dz * dz );

	if len > st.def.radius then
		x = st.x + dx * st.def.radius / len;
		z = st.z + dz * st.def.radius / len;
	end
	return x , z;
end

-- random point at a distance of the room's middle
function Z254_Point( st , min , max )
	local angle = math.rad( DW_Rand( 360 ) );
	local range = min + DW_Rand( math.max( 1 , max - min ) );

	return Z254_Inside( st , st.x + math.cos( angle ) * range , st.z + math.sin( angle ) * range );
end

-- objects -------------------------------------------------------------------------------------

function Z254_Create( st , org , x , z , live )
	local y = GetHeight( x , st.y + 5 , z );

	-- the floor of every boss room is flat: anything else is a wall top or a hole
	if y == nil or math.abs( y - st.y ) > 25 then
		y = st.y;
	end
	local obj = CreateObj( org , x , y , z , 0 , 1 );
	if obj == nil or obj <= 0 then
		return nil;
	end
	SetModeEx( obj , EM_SetModeType_Revive , false );
	WriteRoleValue( obj , EM_RoleValue_LiveTime , live );
	st.objs[ obj ] = true;
	Z254_Owner[ obj ] = st.boss;
	return obj;
end

-- object that cannot be fought: caster of ground effects, rocks, circles
function Z254_Helper( st , org , x , z , live )
	local obj = Z254_Create( st , org , x , z , live );

	if obj == nil then
		return nil;
	end
	SetModeEx( obj , EM_SetModeType_Fight , false );
	SetModeEx( obj , EM_SetModeType_Strikback , false );
	SetModeEx( obj , EM_SetModeType_Searchenemy , false );
	SetModeEx( obj , EM_SetModeType_Move , false );
	SetModeEx( obj , EM_SetModeType_Mark , false );
	SetModeEx( obj , EM_SetModeType_ShowRoleHead , false );
	SetRoleCamp( obj , "Monster" );
	AddToPartition( obj , st.room );
	return obj;
end

-- monster that attacks a random player
function Z254_Add( st , org , x , z , live )
	local obj = Z254_Create( st , org , x , z , live );

	if obj == nil then
		return nil;
	end
	SetModeEx( obj , EM_SetModeType_Mark , true );
	SetModeEx( obj , EM_SetModeType_Fight , true );
	SetModeEx( obj , EM_SetModeType_Strikback , true );
	SetModeEx( obj , EM_SetModeType_Searchenemy , true );
	SetModeEx( obj , EM_SetModeType_Move , true );
	SetRoleCamp( obj , "Monster" );
	MoveToFlagEnabled( obj , false );
	AddToPartition( obj , st.room );
	local player = Z254_Pick( st , 1 )[ 1 ];
	if player ~= nil then
		SetAttack( obj , player );
	end
	return obj;
end

function Z254_Del( st , obj )
	if obj == nil then
		return;
	end
	st.objs[ obj ] = nil;
	Z254_Owner[ obj ] = nil;
	if Z254_Exists( obj ) == true then
		DelObj( obj );
	end
end

-- how many monsters of a list still live
function Z254_Count( list )
	local n = 0;

	for _ , obj in ipairs( list ) do
		if Z254_Alive( obj ) == true then
			n = n + 1;
		end
	end
	return n;
end

-- does something later in the same fight (seconds)
function Z254_After( st , sec , func )
	table.insert( st.later , { t = st.t + sec , f = func } );
end

-- the usual ground hit: burning circle and object at the place, sec seconds later the skill, then func( st , object )
function Z254_Ground( st , org , x , z , sec , skill , lv , func )
	x , z = Z254_Inside( st , x , z );
	local ring = Z254_Helper( st , 108322 , x , z , sec + 3 );
	local obj = Z254_Helper( st , org , x , z , sec + 60 );

	Z254_After( st , sec , function( s )
		Z254_Del( s , ring );
		if Z254_Exists( obj ) == true then
			SysCastSpellLv( obj , obj , skill , lv );
			if func ~= nil then
				func( s , obj );
			else
				Z254_After( s , 2 , function( s2 ) Z254_Del( s2 , obj ); end );
			end
		end
	end );
	return obj;
end

-- the same at the feet of a player
function Z254_GroundAt( st , org , player , sec , skill , lv , func )
	return Z254_Ground( st , org , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) ,
		sec , skill , lv , func );
end

-- number of stacks of a buff, 0 = not there
function Z254_Stack( obj , buff )
	for i = 0 , BuffCount( obj ) - 1 do
		if BuffInfo( obj , i , EM_BuffInfoType_BuffID ) == buff then
			return BuffInfo( obj , i , EM_BuffInfoType_Power ) + 1;
		end
	end
	return 0;
end

-- main loop ------------------------------------------------------------------------------------

function Z254_Boss_Init()
	local boss = OwnerID();
	local org = ReadRoleValue( boss , EM_RoleValue_OrgID );
	local info = Z254_Boss[ org ];

	if info == nil then
		return;
	end
	local st = { boss = boss , org = org , num = Z254_Num[ info[ 2 ] ] , diff = info[ 2 ] , def = Z254_Fight( info[ 1 ] ) };
	st.room = ReadRoleValue( boss , EM_RoleValue_RoomID );
	st.zone = math.fmod( ReadRoleValue( boss , EM_RoleValue_ZoneID ) , 1000 );
	st.x = ReadRoleValue( boss , EM_RoleValue_X );
	st.y = ReadRoleValue( boss , EM_RoleValue_Y );
	st.z = ReadRoleValue( boss , EM_RoleValue_Z );
	st.dir = ReadRoleValue( boss , EM_RoleValue_Dir );
	st.objs = {};
	Z254_Clear( st );
	Z254_State[ boss ] = st;
	LockHP( boss , 0 , "" );
	MoveToFlagEnabled( boss , false );
	SetPlot( boss , "dead" , "Z254_Boss_Dead" , 0 );

	while CheckID( boss ) == true and Z254_State[ boss ] == st do
		if ReadRoleValue( boss , EM_RoleValue_IsDead ) ~= 1 then
			-- an error may never freeze the fight or leave the boss with locked HP
			local ok , err = pcall( Z254_Step , st );
			if ok ~= true then
				DebugLog( 2 , "Z254 boss "..org.." error: "..string.gsub( tostring( err ) , "%%" , "" ) );
				LockHP( boss , 0 , "" );
				st.gate = 99;
			end
		end
		Sleep( 10 );
	end
end

function Z254_Fight( kind )
	if kind == 1 then
		return Z254_B1;
	elseif kind == 2 then
		return Z254_B2;
	elseif kind == 3 then
		return Z254_B3;
	elseif kind == 4 then
		return Z254_B4;
	end
	return Z254_B5;
end

function Z254_Clear( st )
	st.seen = {};
	st.later = {};
	st.fight = false;
	st.t = 0;
	st.busy = 0;
	st.empty = 0;
	st.gate = 1;
	st.next = {};
	st.data = {};
	st.frenzy = false;
end

function Z254_Step( st )
	local boss = st.boss;
	local count = HateListCount( boss );

	st.t = st.t + 1;
	st.died = false;
	for i = 0 , count - 1 do
		local id = HateListInfo( boss , i , EM_HateListInfoType_GItemID );
		if Z254_PlayerAlive( id ) == true then
			st.seen[ id ] = ReadRoleValue( id , EM_RoleValue_DBID );
		end
	end

	if st.fight == false then
		if count > 0 then
			Z254_Begin( st );
		elseif st.def.idle ~= nil then
			st.def.idle( st );
		end
		return;
	end

	-- lost: nobody alive, nobody on the hate list or the boss pulled out of his room, each for 3 seconds
	if count == 0 or table.getn( Z254_Players( st , true ) ) == 0 or Z254_Dist( boss , st.x , st.z ) > 600 then
		st.empty = st.empty + 1;
		if st.empty >= 3 then
			Z254_Reset( st );
			return;
		end
	else
		st.empty = 0;
	end

	-- things that were planned
	local due = {};
	local rest = {};
	for _ , plan in ipairs( st.later ) do
		if plan.t <= st.t then
			table.insert( due , plan );
		else
			table.insert( rest , plan );
		end
	end
	st.later = rest;
	for _ , plan in ipairs( due ) do
		plan.f( st );
	end

	-- HP limits: the HP cannot fall below the next one before its phase has started
	local gate = st.def.gates[ st.gate ];
	if gate ~= nil and st.t >= st.busy and ReadRoleValue( boss , EM_RoleValue_HP ) <= Z254_LockValue( st ) + 1 then
		st.gate = st.gate + 1;
		Z254_Lock( st );
		st.busy = st.t + 2;
		gate[ 2 ]( st );
		return;
	end

	if st.frenzy == false and st.t >= st.num.enrage then
		Z254_Frenzy( st );
	end
	if st.def.tick ~= nil then
		st.def.tick( st );
	end

	-- one skill at a time, the first one that is due
	if st.t >= st.busy then
		for k , skill in ipairs( st.def.skills ) do
			if st.t >= st.next[ k ] then
				st.next[ k ] = st.t + skill.every;
				st.busy = st.t + 2;
				skill.f( st );
				break;
			end
		end
	end
end

function Z254_LockValue( st )
	return math.floor( ReadRoleValue( st.boss , EM_RoleValue_MaxHP ) * st.def.gates[ st.gate ][ 1 ] / 100 );
end

function Z254_Lock( st )
	if st.def.gates[ st.gate ] ~= nil then
		LockHP( st.boss , Z254_LockValue( st ) , "Z254_LockEvent" );
	else
		LockHP( st.boss , 0 , "" );
	end
end

function Z254_LockEvent()
	-- the loop sees the limit within a second
end

-- last phase or time over: +50 percent damage
function Z254_Frenzy( st )
	if st.frenzy == true then
		return;
	end
	st.frenzy = true;
	Z254_Say( st , "[LUA_"..st.def.text.."_AI_BOSSFRENZY]" );
	AddBuff( st.boss , 626407 , 0 , -1 );
end

-- the boss's own buffs of a fight
function Z254_BossBuffs( boss )
	for _ , buff in ipairs( { 626407 , 500706 , 626411 , 626412 , 626413 } ) do
		if CheckBuff( boss , buff ) == true then
			CancelBuff( boss , buff );
		end
	end
end

function Z254_Begin( st )
	Z254_BossBuffs( st.boss );
	st.fight = true;
	st.t = 0;
	st.busy = 2;
	st.empty = 0;
	st.later = {};
	st.data = {};
	for k , skill in ipairs( st.def.skills ) do
		st.next[ k ] = skill.first;
	end
	Z254_Lock( st );
	Z254_Say( st , "[LUA_"..st.def.text.."_AI_FIGHTBEGIN]" );
end

-- removes adds, helpers and debuffs
function Z254_Clean( st )
	for obj , _ in pairs( st.objs ) do
		Z254_Owner[ obj ] = nil;
		if Z254_Exists( obj ) == true then
			DelObj( obj );
		end
	end
	st.objs = {};
	st.later = {};
	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid then
			for _ , buff in ipairs( st.def.buffs ) do
				if CheckBuff( player , buff ) == true then
					CancelBuff( player , buff );
				end
			end
		end
	end
end

function Z254_Reset( st )
	local boss = st.boss;

	Z254_Say( st , "[LUA_"..st.def.text.."_AI_BOSSWIN]" );
	LockHP( boss , 0 , "" );
	Z254_Clean( st );
	Z254_Clear( st );
	MagicInterrupt( boss );
	SetStopAttack( boss );
	ClearHateList( boss , -1 );
	Z254_BossBuffs( boss );
	-- the reset can come in the middle of a skill that holds him
	SetModeEx( boss , EM_SetModeType_Move , true );
	SetPos( boss , st.x , st.y , st.z , st.dir );
	WriteRoleValue( boss , EM_RoleValue_HP , ReadRoleValue( boss , EM_RoleValue_MaxHP ) );
end

-- death: called by the plot of the boss and by the official function of the hard bosses; only the first call counts
function Z254_Boss_Dead()
	local boss = OwnerID();
	local st = Z254_State[ boss ];

	if st == nil or st.died == true then
		return true;
	end
	st.died = true;
	st.fight = false;
	-- killed before the first second of the fight was over
	if Z254_PlayerAlive( TargetID() ) == true then
		st.seen[ TargetID() ] = ReadRoleValue( TargetID() , EM_RoleValue_DBID );
	end
	LockHP( boss , 0 , "" );
	if st.def.silent ~= true then
		Z254_Say( st , "[LUA_"..st.def.text.."_AI_BOSSDEAD]" );
	end
	-- titles look at the buffs of the players, so before the cleaning
	if st.def.dead ~= nil then
		local ok , err = pcall( st.def.dead , st );
		if ok ~= true then
			DebugLog( 2 , "Z254 boss "..st.org.." death error: "..string.gsub( tostring( err ) , "%%" , "" ) );
		end
	end
	Z254_Clean( st );
	Z254_Clear( st );
	return true;
end

-- title items, once per player
function Z254_Title( player , title )
	if CountBodyItem( player , title ) == 0 then
		GiveBodyItem( player , title , 1 );
	end
end

-- official death functions of the hard bosses
function Dor_Z254_boss1_Dead()
	return Z254_Boss_Dead();
end

function Dor_Z254_boss3_Dead()
	return Z254_Boss_Dead();
end

function Dor_Z254_boss4_Dead()
	return Z254_Boss_Dead();
end

function Dor_Z254_boss5_Dead()
	return Z254_Boss_Dead();
end

-- checks run inside the spell calculation: OwnerID = caster, TargetID = one target, false = no effect on it.
-- Nothing in them may sleep, cast or change buffs.
