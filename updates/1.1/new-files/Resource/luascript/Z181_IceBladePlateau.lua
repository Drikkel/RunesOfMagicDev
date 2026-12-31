-- Ice Blade Plateau, zones 181 (hard), 182 (normal), 183 (easy): five boss fights and the way in and out.
-- The official server scripts are not available. Official: NPCs, spells, buffs, boss texts, function names.
-- GUESSED: when and how they are used (order, times, HP limits, numbers).
-- Start of a fight: luaevent_beginattack of the boss row. End: luaevent_ondead, or a reset without players.
-- The loop runs once a second. Everything inside a step runs in pcall and never sleeps, so no error can
-- stop a fight; every phase has a time limit.

-- running fights: boss object -> fight
Z181_State = Z181_State or {};
-- spawned helpers: object -> fight
Z181_Owner = Z181_Owner or {};
-- fight definitions, filled below
Z181_Defs = {};

-- boss rows: which fight and which difficulty (1 easy, 2 normal, 3 hard)
Z181_Bosses = {
	[100032] = { "fost" , 3 } , [100037] = { "fost" , 2 } , [100045] = { "fost" , 1 } ,
	[100033] = { "kulu" , 3 } , [100038] = { "kulu" , 2 } , [100046] = { "kulu" , 1 } ,
	[100034] = { "saiji" , 3 } , [100039] = { "saiji" , 2 } , [100047] = { "saiji" , 1 } ,
	[100035] = { "sibela" , 3 } , [100040] = { "sibela" , 2 } , [100048] = { "sibela" , 1 } ,
	[100036] = { "nastak" , 3 } , [100041] = { "nastak" , 2 } , [100049] = { "nastak" , 1 }
};

-- helpers --------------------------------------------------------------------------------------

function Z181_Alive( obj )
	if obj == nil or obj <= 0 or CheckID( obj ) == false then
		return false;
	end
	return ReadRoleValue( obj , EM_RoleValue_IsDead ) ~= 1;
end

function Z181_PlayerAlive( obj )
	return Z181_Alive( obj ) == true and ReadRoleValue( obj , EM_RoleValue_IsPlayer ) == 1;
end

-- distance on the ground
function Z181_Dist( obj , x , z )
	local dx = ReadRoleValue( obj , EM_RoleValue_X ) - x;
	local dz = ReadRoleValue( obj , EM_RoleValue_Z ) - z;

	return math.sqrt( dx * dx + dz * dz );
end

-- the same person is still here (object numbers are used again)
function Z181_Here( st , player )
	return CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == st.seen[ player ]
		and ReadRoleValue( player , EM_RoleValue_ZoneID ) == st.zone
		and ReadRoleValue( player , EM_RoleValue_RoomID ) == st.room;
end

-- players of this fight; alive = only the living ones near the boss
function Z181_Players( st , alive )
	local list = {};

	for player , dbid in pairs( st.seen ) do
		if Z181_Here( st , player ) == true
			and ( alive == false or ( Z181_PlayerAlive( player ) == true and Z181_Dist( player , st.x , st.z ) < 1000 ) ) then
			table.insert( list , player );
		end
	end
	return list;
end

function Z181_Tank( st )
	local target = ReadRoleValue( st.boss , EM_RoleValue_AttackTargetID );

	if Z181_PlayerAlive( target ) == true then
		return target;
	end
	return Z181_Players( st , true )[ 1 ];
end

-- up to n random living players; spare is only taken if there is nobody else
function Z181_Pick( st , n , spare )
	local pool = {};
	local list = {};

	for _ , player in ipairs( Z181_Players( st , true ) ) do
		if player ~= spare then
			table.insert( pool , player );
		end
	end
	if table.getn( pool ) == 0 and Z181_PlayerAlive( spare ) == true then
		table.insert( pool , spare );
	end
	while table.getn( list ) < n and table.getn( pool ) > 0 do
		table.insert( list , table.remove( pool , DW_Rand( table.getn( pool ) ) ) );
	end
	return list;
end

function Z181_Say( st , text )
	for _ , player in ipairs( Z181_Players( st , false ) ) do
		ScriptMessage( st.boss , player , 2 , text , 0 );
		ScriptMessage( st.boss , player , 0 , text , 0 );
	end
end

-- official boss text with up to two names
function Z181_Text( st , key , name1 , name2 )
	local text = "[LUA_"..( 100031 + st.def.index ).."_AI_"..key.."]";

	if name1 ~= nil then
		text = text.."[$SETVAR1="..name1.."]";
	end
	if name2 ~= nil then
		text = text.."[$SETVAR2="..name2.."]";
	end
	Z181_Say( st , text );
end

-- warning made of official names only: "Boss: Player: Spell!" in the language of the client
function Z181_Warn( st , id , player )
	local text = "["..st.org.."]: ";

	if player ~= nil then
		text = text..GetName( player )..": ";
	end
	Z181_Say( st , text.."["..id.."]!" );
end

-- hit without a cast
function Z181_Hit( st , target , spell )
	SysCastSpellLv( st.boss , target , spell , 0 );
end

-- hit with cast bar / animation
function Z181_Cast( st , target , spell )
	if CastSpellLv( st.boss , target , spell , 0 ) ~= true then
		SysCastSpellLv( st.boss , target , spell , 0 );
	end
end

-- takes percent of the maximum HP, never kills
function Z181_Hurt( player , percent )
	local hp = ReadRoleValue( player , EM_RoleValue_HP );

	WriteRoleValue( player , EM_RoleValue_HP ,
		math.max( 1 , math.floor( hp - ReadRoleValue( player , EM_RoleValue_MaxHP ) * percent / 100 ) ) );
end

function Z181_Stacks( obj , buff )
	for i = 0 , BuffCount( obj ) - 1 do
		if BuffInfo( obj , i , EM_BuffInfoType_BuffID ) == buff then
			-- power 0 = one stack
			return BuffInfo( obj , i , EM_BuffInfoType_Power ) + 1;
		end
	end
	return 0;
end

-- floor height next to a known height
function Z181_Floor( x , y , z )
	local floor = GetHeight( x , y + 10 , z );

	if floor == nil or math.abs( floor - y ) > 60 then
		return y;
	end
	return floor;
end

-- creates a helper. kind: "show" = only to be seen, "stand" = can be attacked, does nothing,
-- "fight" = normal monster
function Z181_Spawn( st , id , x , y , z , live , kind )
	local obj = CreateObj( id , x , Z181_Floor( x , y , z ) , z , 0 , 1 );
	local fight = kind == "fight";
	local target = kind ~= "show";

	if obj == nil or obj <= 0 then
		return nil;
	end
	SetModeEx( obj , EM_SetModeType_Revive , false );
	SetModeEx( obj , EM_SetModeType_Obstruct , false );
	SetModeEx( obj , EM_SetModeType_Mark , target );
	SetModeEx( obj , EM_SetModeType_HideName , not target );
	SetModeEx( obj , EM_SetModeType_NotShowHPMP , not target );
	SetModeEx( obj , EM_SetModeType_Fight , target );
	SetModeEx( obj , EM_SetModeType_Strikback , fight );
	SetModeEx( obj , EM_SetModeType_Searchenemy , fight );
	SetModeEx( obj , EM_SetModeType_Move , fight );
	SetRoleCamp( obj , "Monster" );
	WriteRoleValue( obj , EM_RoleValue_LiveTime , live );
	AddToPartition( obj , st.room );
	st.adds[ obj ] = id;
	Z181_Owner[ obj ] = st;
	return obj;
end

function Z181_Remove( st , obj )
	local id = st.adds[ obj ];

	st.adds[ obj ] = nil;
	Z181_Owner[ obj ] = nil;
	-- object numbers are used again: only remove what is still our helper
	if CheckID( obj ) == true and ReadRoleValue( obj , EM_RoleValue_OrgID ) == id then
		DelObj( obj );
	end
end

-- number of living helpers of one kind
function Z181_Count( list )
	local n = 0;

	for obj , _ in pairs( list ) do
		if Z181_Alive( obj ) == true then
			n = n + 1;
		else
			list[ obj ] = nil;
		end
	end
	return n;
end

-- place on a circle around the home of the boss
function Z181_Around( st , radius , part )
	return st.x + radius * math.cos( part * 2 * math.pi ) , st.z + radius * math.sin( part * 2 * math.pi );
end

-- a ring of n visible balls
function Z181_Ring( st , id , x , y , z , radius , n , live )
	for i = 1 , n do
		local a = i * 2 * math.pi / n;
		Z181_Spawn( st , id , x + radius * math.cos( a ) , y , z + radius * math.sin( a ) , live , "show" );
	end
end

-- a mark under a player; sec seconds later func( st , mark ) is called, then the mark is removed
function Z181_Mark( st , player , id , sec , func )
	local mark = Z181_Spawn( st , id , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Y ) ,
		ReadRoleValue( player , EM_RoleValue_Z ) , sec + 3 , "show" );

	if mark ~= nil then
		Z181_Later( st , sec , function( fight )
			if CheckID( mark ) == true then
				func( fight , mark );
				Z181_Remove( fight , mark );
			end
		end );
	end
end

function Z181_Later( st , sec , func )
	table.insert( st.later , { time = st.time + sec , func = func } );
end

-- true when the skill is due. At least 3 seconds between two skills
function Z181_Due( st , key , first , every )
	if st.due[ key ] == nil then
		st.due[ key ] = first;
	end
	if st.time < st.due[ key ] or st.time < st.gap then
		return false;
	end
	st.due[ key ] = st.time + every;
	st.gap = st.time + 3;
	return true;
end

-- boss stands still at home / may move again
function Z181_Hold( st , on )
	if on == true then
		SetPos( st.boss , st.x , st.y , st.z , st.dir );
	end
	SetModeEx( st.boss , EM_SetModeType_Move , not on );
end

-- no hit takes the boss below the next phase limit
function Z181_LockNext( st )
	local limit = st.def.gates[ st.gate + 1 ];
	local hp = 0;

	if limit ~= nil then
		hp = math.floor( ReadRoleValue( st.boss , EM_RoleValue_MaxHP ) * limit / 100 );
	end
	st.lock = hp;
	LockHP( st.boss , hp , "" );
end

-- fight ----------------------------------------------------------------------------------------

-- called by the server the moment the boss starts to attack; must not sleep
function Z181_FightBegin()
	local boss = OwnerID();
	local player = TargetID();
	local org = ReadRoleValue( boss , EM_RoleValue_OrgID );
	local entry = Z181_Bosses[ org ];
	local st = Z181_State[ boss ];

	if entry == nil or Z181_Alive( boss ) == false then
		return true;
	end
	if st ~= nil then
		if math.abs( GetTickCount() - st.last ) < 10000 then
			return true;
		end
		-- the loop of the old fight is gone (scripts reloaded): start again
		pcall( Z181_Clean , st );
		LockHP( boss , 0 , "" );
		SetModeEx( boss , EM_SetModeType_Move , true );
	end
	st = {
		last = GetTickCount() , boss = boss , org = org , def = Z181_Defs[ entry[ 1 ] ] , level = entry[ 2 ] ,
		seen = {} , adds = {} , later = {} , due = {} , time = 0 , gap = 0 , empty = 0 , gate = 0 , lock = 0 ,
		x = ReadRoleValue( boss , EM_RoleValue_X ) , y = ReadRoleValue( boss , EM_RoleValue_Y ) ,
		z = ReadRoleValue( boss , EM_RoleValue_Z ) , dir = ReadRoleValue( boss , EM_RoleValue_Dir ) ,
		room = ReadRoleValue( boss , EM_RoleValue_RoomID ) , zone = ReadRoleValue( boss , EM_RoleValue_ZoneID )
	};
	Z181_State[ boss ] = st;
	if Z181_PlayerAlive( player ) == true then
		st.seen[ player ] = ReadRoleValue( player , EM_RoleValue_DBID );
	end
	-- at once: a very strong hit in the first second must not skip the phases
	Z181_LockNext( st );
	CallPlot( boss , "Z181_FightLoop" , boss );
	return true;
end

function Z181_Error( st , text )
	local clean = string.gsub( tostring( text ) , "%%" , "" );

	DebugLog( 2 , "Z181 fight "..st.org..": "..clean );
end

function Z181_FightLoop( boss )
	local st = Z181_State[ boss ];

	Sleep( 5 );
	if st == nil or CheckID( boss ) == false then
		return;
	end
	pcall( Z181_See , st );
	Z181_Text( st , "FIGHTBEGIN" );
	while Z181_State[ boss ] == st and CheckID( boss ) == true and ReadRoleValue( boss , EM_RoleValue_IsDead ) ~= 1 do
		local good , text = pcall( Z181_Second , st );
		if good == false then
			Z181_Error( st , text );
		end
		Sleep( 10 );
	end
end

-- everybody who fights or stands in the boss room belongs to the fight. Returns the number of enemies
function Z181_See( st )
	local enemies = 0;
	local near = SearchRangePlayer( st.boss , 400 );

	for i = 0 , HateListCount( st.boss ) - 1 do
		local id = HateListInfo( st.boss , i , EM_HateListInfoType_GItemID );
		if Z181_PlayerAlive( id ) == true then
			st.seen[ id ] = ReadRoleValue( id , EM_RoleValue_DBID );
			enemies = enemies + 1;
		end
	end
	for i = 0 , table.getn( near ) do
		if near[ i ] ~= nil and near[ i ] ~= -1 and Z181_PlayerAlive( near[ i ] ) == true then
			st.seen[ near[ i ] ] = ReadRoleValue( near[ i ] , EM_RoleValue_DBID );
		end
	end
	return enemies;
end

function Z181_Second( st )
	local boss = st.boss;

	st.time = st.time + 1;
	st.last = GetTickCount();
	if Z181_See( st ) > 0 then
		st.empty = 0;
	else
		st.empty = st.empty + 1;
	end
	-- lost: nobody left for 4 seconds, or the boss was pulled out of his room
	if st.empty >= 4 or Z181_Dist( boss , st.x , st.z ) > 750 then
		Z181_Reset( st );
		return;
	end

	-- planned steps
	local now = {};
	for i = table.getn( st.later ) , 1 , -1 do
		if st.later[ i ].time <= st.time then
			table.insert( now , 1 , table.remove( st.later , i ) );
		end
	end
	for _ , step in ipairs( now ) do
		local good , text = pcall( step.func , st );
		if good == false then
			Z181_Error( st , text );
		end
	end
	-- helpers whose time is over
	for obj , id in pairs( st.adds ) do
		if CheckID( obj ) == false then
			st.adds[ obj ] = nil;
			Z181_Owner[ obj ] = nil;
		end
	end

	if st.time == 600 then
		-- 10 minutes: same frenzy buff as in zone 184
		Z181_Text( st , "BOSSFRENZY" );
		AddBuff( boss , 505224 , 0 , -1 );
	end
	if st.def.always ~= nil then
		st.def.always( st );
	end

	if st.phase ~= nil then
		if st.time >= st.phase.stop or st.phase.step( st , st.phase ) == true then
			Z181_PhaseEnd( st );
		end
		return;
	end
	-- everybody is dead: wait for the reset
	if Z181_Players( st , true )[ 1 ] == nil then
		return;
	end
	if st.def.gates[ st.gate + 1 ] ~= nil and ReadRoleValue( boss , EM_RoleValue_HP ) <= st.lock + 1 then
		st.gate = st.gate + 1;
		-- first the limit, so that an error in the phase cannot leave the boss locked for ever
		st.phase = { stop = st.time + 30 , step = function() return true end };
		st.def.phase( st , st.gate );
		return;
	end
	st.def.tick( st );
end

function Z181_PhaseEnd( st )
	local phase = st.phase;

	st.phase = nil;
	st.gap = st.time + 3;
	Z181_LockNext( st );
	Z181_Hold( st , false );
	if phase.finish ~= nil then
		phase.finish( st , phase );
	end
end

function Z181_Clean( st )
	Z181_State[ st.boss ] = nil;
	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid then
			for _ , buff in ipairs( st.def.buffs ) do
				CancelBuff( player , buff );
			end
		end
	end
	local list = {};
	for obj , _ in pairs( st.adds ) do
		table.insert( list , obj );
	end
	for _ , obj in ipairs( list ) do
		Z181_Remove( st , obj );
	end
	st.later = {};
	st.phase = nil;
end

function Z181_Reset( st )
	local boss = st.boss;

	Z181_Text( st , "BOSSWIN" );
	Z181_Clean( st );
	LockHP( boss , 0 , "" );
	MagicInterrupt( boss );
	CancelBuff( boss , 505224 );
	CancelBuff( boss , 626313 );
	CancelBuff( boss , 626334 );
	CancelBuff( boss , 626365 );
	ClearHateList( boss , -1 );
	SetStopAttack( boss );
	SetModeEx( boss , EM_SetModeType_Move , true );
	SetPos( boss , st.x , st.y , st.z , st.dir );
	WriteRoleValue( boss , EM_RoleValue_HP , ReadRoleValue( boss , EM_RoleValue_MaxHP ) );
end

-- called by the server when the boss dies; must not sleep. true = he really dies
function Z181_FightDead()
	local boss = OwnerID();
	local st = Z181_State[ boss ];

	if st == nil then
		return true;
	end
	pcall( Z181_See , st );
	pcall( Z181_Text , st , "BOSSDEAD" );
	if st.def.dead ~= nil then
		pcall( st.def.dead , st );
	end
	LockHP( boss , 0 , "" );
	pcall( Z181_Clean , st );
	Z181_State[ boss ] = nil;
	return true;
end

-- 1. Fursthor, Frozen Mirror -------------------------------------------------------------------
-- Ice Lance on the tank. Icicles fall on marked places and stay. Ice Prison: a player is frozen until
-- the prison is destroyed. 75 / 50 / 25 %: Frozen Earth hits everybody until all icicles are destroyed.

function Instance_Z35_Fost_Fight()
	return Z181_FightBegin();
end

function Instance_Z35_Fost_Dead()
	return Z181_FightDead();
end

function Z181_FostIcicle( st , x , y , z )
	if st.icicles == nil then
		st.icicles = {};
	end
	if Z181_Count( st.icicles ) >= 6 then
		return;
	end
	local obj = Z181_Spawn( st , ( { 109415 , 109413 , 109405 } )[ st.level ] , x , y , z , 120 , "stand" );
	if obj ~= nil then
		st.icicles[ obj ] = true;
	end
end

-- a marked icicle comes down
function Z181_FostFall( st , mark )
	local x , y , z = ReadRoleValue( mark , EM_RoleValue_X ) , ReadRoleValue( mark , EM_RoleValue_Y ) , ReadRoleValue( mark , EM_RoleValue_Z );

	Z181_Hit( st , mark , 497818 );
	for _ , player in ipairs( Z181_Players( st , true ) ) do
		if Z181_Dist( player , x , z ) <= 35 then
			Z181_Hit( st , player , 497816 );
		end
	end
	Z181_FostIcicle( st , x , y , z );
end

function Z181_FostPrison( st )
	local alone = table.getn( Z181_Players( st , true ) ) < 2;
	local time = 12;

	if alone == true then
		time = 4;
	end
	if st.prisons == nil then
		st.prisons = {};
	end
	for _ , player in ipairs( Z181_Pick( st , math.max( 1 , st.level - 1 ) , Z181_Tank( st ) ) ) do
		local x , y , z = ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Y ) , ReadRoleValue( player , EM_RoleValue_Z );
		local prison = Z181_Spawn( st , ( { 109416 , 109414 , 109402 } )[ st.level ] , x , y , z , time + 5 , "stand" );
		if prison ~= nil then
			Z181_Text( st , "ICEPRISON" , GetName( player ) );
			Z181_Hit( st , player , 497824 );
			AddBuff( player , 623189 , 0 , time );
			st.prisons[ prison ] = player;
			Z181_Later( st , time , function( fight )
				if fight.prisons[ prison ] ~= nil then
					Z181_FostFree( fight , prison );
					Z181_Remove( fight , prison );
					-- nobody helped: Execution on hard, Frozen Soul otherwise
					if alone == false and Z181_PlayerAlive( player ) == true and Z181_Here( fight , player ) == true then
						if fight.level == 3 then
							Z181_Hit( fight , player , 497802 );
						else
							Z181_Hit( fight , player , 497816 );
						end
					end
				end
			end );
		end
	end
end

function Z181_FostFree( st , prison )
	local player = st.prisons[ prison ];

	st.prisons[ prison ] = nil;
	if player ~= nil and CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == st.seen[ player ] then
		CancelBuff( player , 623189 );
	end
end

function Z35_Fost_IcePrisonDead()
	local prison = OwnerID();
	local st = Z181_Owner[ prison ];

	if st ~= nil and st.prisons ~= nil then
		Z181_FostFree( st , prison );
	end
	Z181_Forget( prison );
	return true;
end

function Z35_Fost_IcicleDead()
	Z181_Forget( OwnerID() );
	return true;
end

-- a helper died by itself: the engine removes the object
function Z181_Forget( obj )
	local st = Z181_Owner[ obj ];

	if st ~= nil then
		st.adds[ obj ] = nil;
		if st.icicles ~= nil then
			st.icicles[ obj ] = nil;
		end
		if st.springs ~= nil then
			st.springs[ obj ] = nil;
		end
	end
	Z181_Owner[ obj ] = nil;
end

-- ice balls of the Frozen Earth: follow a player slowly and burst when they touch him
function Z181_FostBall( st , player )
	local x , z = Z181_Around( st , 60 , DW_Rand( 100 ) / 100 );
	local ball = Z181_Spawn( st , 109411 , x , st.y , z , 16 , "show" );

	if ball ~= nil then
		SetModeEx( ball , EM_SetModeType_Move , true );
		WriteRoleValue( ball , EM_RoleValue_IsWalk , 0 );
		SetFollow( ball , player );
		st.phase.balls[ ball ] = true;
	end
end

function Z181_FostBurst( st , ball )
	local x , z = ReadRoleValue( ball , EM_RoleValue_X ) , ReadRoleValue( ball , EM_RoleValue_Z );

	for _ , player in ipairs( Z181_Players( st , true ) ) do
		if Z181_Dist( player , x , z ) <= 40 then
			Z181_Hit( st , player , 497801 );
			Z181_Hit( st , player , 497816 );
		end
	end
end

function Z35_Fost_FrozenEarthDead()
	local ball = OwnerID();
	local st = Z181_Owner[ ball ];

	if st ~= nil then
		pcall( Z181_FostBurst , st , ball );
	end
	Z181_Forget( ball );
	return true;
end

Z181_Defs.fost = {
	index = 1 , gates = { 75 , 50 , 25 } , buffs = { 623189 } ,
	tick = function( st )
		if Z181_Due( st , "prison" , 14 , 30 ) == true then
			Z181_FostPrison( st );
		elseif Z181_Due( st , "icicle" , 8 , 17 ) == true then
			Z181_Warn( st , 109405 );
			for _ , player in ipairs( Z181_Pick( st , st.level , nil ) ) do
				Z181_Mark( st , player , 109403 , 3 , Z181_FostFall );
			end
		elseif Z181_Due( st , "lance" , 4 , 7 ) == true then
			Z181_Cast( st , Z181_Tank( st ) , 497825 );
		end
	end ,
	phase = function( st , gate )
		st.phase = { stop = st.time + 16 , balls = {} , first = st.time + 3 ,
			step = function( fight , phase )
				local left = Z181_Count( fight.icicles );
				if left == 0 then
					return true;
				end
				if fight.time >= phase.first then
					for _ , player in ipairs( Z181_Players( fight , true ) ) do
						Z181_Hit( fight , player , 497801 );
					end
				end
				local burst = {};
				for ball , _ in pairs( phase.balls ) do
					if CheckID( ball ) == false then
						phase.balls[ ball ] = nil;
					else
						for _ , player in ipairs( Z181_Players( fight , true ) ) do
							if GetDistance( ball , player ) <= 25 then
								table.insert( burst , ball );
								break;
							end
						end
					end
				end
				for _ , ball in ipairs( burst ) do
					phase.balls[ ball ] = nil;
					Z181_FostBurst( fight , ball );
					Z181_Remove( fight , ball );
				end
				return false;
			end ,
			finish = function( fight , phase )
				MagicInterrupt( fight.boss );
				for ball , _ in pairs( phase.balls ) do
					Z181_Remove( fight , ball );
				end
			end
		};
		Z181_Hold( st , true );
		Z181_Text( st , "FROZENEARTH" );
		Z181_Warn( st , 109405 );
		Z181_Hit( st , st.boss , 497800 );
		if st.icicles == nil then
			st.icicles = {};
		end
		local turn = DW_Rand( 100 ) / 100;
		for i = Z181_Count( st.icicles ) + 1 , st.level + 1 do
			local x , z = Z181_Around( st , 110 , turn + i / ( st.level + 1 ) );
			Z181_FostIcicle( st , x , st.y , z );
		end
		if gate >= 2 then
			for _ , player in ipairs( Z181_Pick( st , st.level , nil ) ) do
				Z181_FostBall( st , player );
			end
		end
	end
};

-- 2. Nex of Korris, Maelstrom ------------------------------------------------------------------
-- Penetrating Thorn (tank, stacks Assimilation), Slime Spray (10 % and blind), Rock Thrust on marked places,
-- Nibbles (three bites that heal him). 75 / 45 / 20 %: tentacle creatures; one or two players are controlled
-- and get the skill Brain Smite, which destroys the creatures. Too slow: Coup de Grace (50 %).

function instance_Z35_Kulu_Fight()
	return Z181_FightBegin();
end

function instance_Z35_Kulu_Dead()
	return Z181_FightDead();
end

function Z181_IsTentacle( obj )
	local org = ReadRoleValue( obj , EM_RoleValue_OrgID );

	return org == 109417 or org == 109418 or org == 109419;
end

-- Brain Smite, 100000 damage: only to the tentacle creatures
function MagicBase_626337_Check()
	return Z181_Alive( TargetID() ) == true and Z181_IsTentacle( TargetID() );
end

-- Brain Smite, 20 % healing: only to players
function MagicBase_626338_Check()
	return Z181_PlayerAlive( TargetID() );
end

Z181_Defs.kulu = {
	index = 2 , gates = { 75 , 45 , 20 } , buffs = { 626352 , 626327 , 626331 } ,
	tick = function( st )
		if st.bites ~= nil and st.bites > 0 then
			st.bites = st.bites - 1;
			Z181_Hit( st , Z181_Tank( st ) , 499149 );
			if st.bites == 0 then
				CancelBuff( st.boss , 626334 );
			end
		elseif Z181_Due( st , "nibbles" , 20 , 33 ) == true then
			Z181_Warn( st , 626334 );
			AddBuff( st.boss , 626334 , 0 , 6 );
			st.bites = 3;
		elseif Z181_Due( st , "rock" , 13 , 21 ) == true then
			Z181_Warn( st , 499155 );
			for _ , player in ipairs( Z181_Players( st , true ) ) do
				Z181_Mark( st , player , 109404 , 3 , function( fight , mark )
					for _ , other in ipairs( Z181_Players( fight , true ) ) do
						if Z181_Dist( other , ReadRoleValue( mark , EM_RoleValue_X ) , ReadRoleValue( mark , EM_RoleValue_Z ) ) <= 30 then
							for i = 1 , 3 do
								Z181_Hit( fight , other , 499155 );
							end
						end
					end
				end );
			end
		elseif Z181_Due( st , "spray" , 8 , 15 ) == true then
			for _ , player in ipairs( Z181_Pick( st , st.level , Z181_Tank( st ) ) ) do
				Z181_Hit( st , player , 499147 );
			end
		elseif Z181_Due( st , "thorn" , 4 , 9 ) == true then
			Z181_Cast( st , Z181_Tank( st ) , 499146 );
		end
	end ,
	phase = function( st , gate )
		st.bites = 0;
		CancelBuff( st.boss , 626334 );
		st.phase = { stop = st.time + 30 , list = {} , slaves = {} ,
			step = function( fight , phase )
				return Z181_Count( phase.list ) == 0;
			end ,
			finish = function( fight , phase )
				for _ , player in ipairs( phase.slaves ) do
					if CheckID( player ) == true then
						CancelBuff( player , 626352 );
					end
				end
				if Z181_Count( phase.list ) > 0 then
					Z181_Warn( fight , 499152 );
					Z181_Hit( fight , fight.boss , 499152 );
					for obj , _ in pairs( phase.list ) do
						Z181_Remove( fight , obj );
					end
				end
				-- the thorns start again from zero
				for _ , player in ipairs( Z181_Players( fight , true ) ) do
					CancelBuff( player , 626327 );
				end
			end
		};
		Z181_Hold( st , true );
		Z181_Warn( st , 109417 );
		local turn = DW_Rand( 100 ) / 100;
		for i = 1 , st.level + 1 do
			local x , z = Z181_Around( st , 120 , turn + i / ( st.level + 1 ) );
			local obj = Z181_Spawn( st , ( { 109419 , 109418 , 109417 } )[ st.level ] , x , st.y , z , 40 , "fight" );
			if obj ~= nil then
				st.phase.list[ obj ] = true;
				local target = Z181_Pick( st , 1 , nil )[ 1 ];
				if target ~= nil then
					SetAttack( obj , target );
				end
			end
		end
		st.phase.slaves = Z181_Pick( st , math.max( 1 , st.level - 1 ) , Z181_Tank( st ) );
		for _ , player in ipairs( st.phase.slaves ) do
			Z181_Warn( st , 626352 , player );
			AddBuff( player , 626352 , 0 , 30 );
			ScriptMessage( st.boss , player , 2 , "[499153] > [109417]" , 0 );
			ScriptMessage( st.boss , player , 0 , "[499153] > [109417]" , 0 );
		end
	end
};

-- 3. Zeyj, Eye of Wrath ------------------------------------------------------------------------
-- Close Encounters with Chaos on the tank. Shocked Stare: the marked player explodes after 6 seconds, away from the others!
-- Prison area: who is inside stays inside (Verdict of Departure), who is outside stays outside (Verdict of
-- Prohibition). 70 / 40 / 15 %: Storm of Nature in three waves with marked places.

function Instance_Z35_Saiji_Fight()
	return Z181_FightBegin();
end

function Instance_Z35_Saiji_Dead()
	return Z181_FightDead();
end

-- 509406 hits a player: his 6 seconds start. Runs inside the spell calculation, so only plan the rest
function MagicBase_509406_EndUse( result )
	local st = Z181_State[ OwnerID() ];
	local player = TargetID();

	if st == nil or Z181_PlayerAlive( player ) == false then
		return;
	end
	Z181_Later( st , 6 , function( fight )
		if Z181_PlayerAlive( player ) == true and fight.seen[ player ] ~= nil and Z181_Here( fight , player ) == true then
			Z181_Hit( fight , player , 491872 );
		end
	end );
end

function Z181_SaijiArea( st )
	local player = Z181_Pick( st , 1 , Z181_Tank( st ) )[ 1 ];
	local x , y , z = ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Y ) , ReadRoleValue( player , EM_RoleValue_Z );

	Z181_Text( st , "IMPRISONAREA" , GetName( player ) );
	Z181_Ring( st , 109404 , x , y , z , 80 , 10 , 13 );
	-- 2 seconds to decide, then the border is closed for 10 seconds
	st.area = { x = x , z = z , from = st.time + 2 , stop = st.time + 12 };
end

function Z181_SaijiAreaStep( st )
	local area = st.area;

	if area == nil or st.time < area.from then
		return;
	end
	if area.inside == nil then
		area.inside = {};
		for _ , player in ipairs( Z181_Players( st , true ) ) do
			area.inside[ player ] = Z181_Dist( player , area.x , area.z ) <= 80;
		end
		return;
	end
	for _ , player in ipairs( Z181_Players( st , true ) ) do
		local inside = Z181_Dist( player , area.x , area.z ) <= 80;
		if area.inside[ player ] == true and inside == false then
			Z181_Hit( st , player , 491874 );
		elseif area.inside[ player ] == false and inside == true then
			Z181_Hit( st , player , 491873 );
		end
		area.inside[ player ] = inside;
	end
	if st.time >= area.stop then
		st.area = nil;
	end
end

Z181_Defs.saiji = {
	index = 3 , gates = { 70 , 40 , 15 } , buffs = { 509406 } ,
	always = Z181_SaijiAreaStep ,
	tick = function( st )
		if st.area == nil and Z181_Due( st , "area" , 22 , 36 ) == true then
			Z181_SaijiArea( st );
		elseif Z181_Due( st , "stare" , 11 , 19 ) == true then
			for _ , player in ipairs( Z181_Pick( st , math.max( 1 , st.level - 1 ) , Z181_Tank( st ) ) ) do
				Z181_Warn( st , 509406 , player );
				Z181_Hit( st , player , 491871 );
			end
		elseif Z181_Due( st , "chaos" , 5 , 11 ) == true then
			Z181_Cast( st , Z181_Tank( st ) , 491876 );
		end
	end ,
	phase = function( st , gate )
		st.phase = { stop = st.time + 18 , next = st.time ,
			step = function( fight , phase )
				if fight.time >= phase.next and fight.time <= phase.stop - 5 then
					phase.next = fight.time + 6;
					Z181_Warn( fight , 491877 );
					Z181_Cast( fight , fight.boss , 491877 );
					for _ , player in ipairs( Z181_Pick( fight , fight.level + 1 , nil ) ) do
						Z181_Mark( fight , player , 109404 , 3 , function( now , mark )
							Z181_Hit( now , mark , 491876 );
						end );
					end
				end
				return false;
			end
		};
		Z181_Hold( st , true );
		Z181_Text( st , "VIENTIANESTORM" );
	end
};

-- 4. Cibel, Court of Mediation -----------------------------------------------------------------
-- Arrow of Mediation leaves a sphere that hurts everybody close to it. Death Toll: 8 seconds, the player needs
-- company or dies. Confident: a player hits his friends. Circle: inside or outside is safe.
-- 50 %: phantoms. Destroy the ones marked "Kill It" / "It Must Not Live",
-- leave the others alone.

function z181_Sibela_Fight()
	return Z181_FightBegin();
end

function z181_Sibela_Dead()
	return Z181_FightDead();
end

-- called for the arrow (caster = Cibel) and for the energy of the sphere (caster = sphere)
function magicBase_626357_End( result )
	local caster = OwnerID();
	local player = TargetID();
	local st = Z181_State[ caster ];

	if Z181_PlayerAlive( player ) == false then
		return;
	end
	if st ~= nil then
		local x , y , z = ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Y ) , ReadRoleValue( player , EM_RoleValue_Z );
		Z181_Later( st , 1 , function( fight )
			local ball = Z181_Spawn( fight , 109591 , x , y , z , 12 , "show" );
			if ball ~= nil then
				fight.balls = fight.balls or {};
				fight.balls[ ball ] = { stop = fight.time + 8 , hits = 0 };
			end
		end );
		return;
	end
	st = Z181_Owner[ caster ];
	if st ~= nil and st.balls ~= nil and st.balls[ caster ] ~= nil then
		st.balls[ caster ].hits = st.balls[ caster ].hits + 1;
	end
end

-- Death Toll has hit: 8 seconds to find company
function magicBase_626358_End( result )
	local st = Z181_State[ OwnerID() ];
	local player = TargetID();

	if st == nil or Z181_PlayerAlive( player ) == false then
		return;
	end
	Z181_Later( st , 8 , function( fight )
		if Z181_PlayerAlive( player ) == false or fight.seen[ player ] == nil or Z181_Here( fight , player ) == false then
			return;
		end
		local all = Z181_Players( fight , true );
		local need = math.min( 2 , table.getn( all ) - 1 );
		local with = 0;
		for _ , other in ipairs( all ) do
			if other ~= player and GetDistance( other , player ) <= 50 then
				with = with + 1;
			end
		end
		CancelBuff( player , 626358 );
		if with < need then
			if fight.level == 3 then
				Z181_Hit( fight , player , 499159 );
			else
				Z181_Hurt( player , 30 + fight.level * 15 );
			end
		end
	end );
end

-- Revolt Strike of a Confident player: hits other players only, and only in a running fight
function magicBase_626356_Check()
	local target = TargetID();

	return target ~= OwnerID() and Z181_PlayerAlive( target );
end

function Z181_SibelaBalls( st )
	if st.balls == nil then
		return;
	end
	local old = {};
	for ball , info in pairs( st.balls ) do
		if CheckID( ball ) == false or st.time >= info.stop or info.hits >= 2 + st.level * 2 then
			table.insert( old , ball );
		elseif math.fmod( st.time , 2 ) == 0 then
			SysCastSpellLv( ball , ball , 499167 , 0 );
		end
	end
	for _ , ball in ipairs( old ) do
		st.balls[ ball ] = nil;
		Z181_Remove( st , ball );
	end
end

function Z181_SibelaCircle( st )
	local inside = DW_Rand( 2 ) == 1;
	local buff = 626344;

	-- two names for the same order: "Safety in the Circle" or "Danger Outside the Circle" ...
	if inside == true then
		buff = 626345;
		if st.level > 1 and DW_Rand( 2 ) == 1 then
			buff = 626346;
		end
	elseif st.level > 1 and DW_Rand( 2 ) == 1 then
		buff = 626347;
	end
	Z181_Ring( st , 109403 , st.x , st.y , st.z , 90 , 14 , 8 );
	Z181_Warn( st , buff );
	for _ , player in ipairs( Z181_Players( st , true ) ) do
		AddBuff( player , buff , 0 , 7 );
	end
	Z181_Later( st , 7 , function( fight )
		for _ , player in ipairs( Z181_Players( fight , true ) ) do
			local isin = Z181_Dist( player , fight.x , fight.z ) <= 92;
			CancelBuff( player , buff );
			if isin ~= inside then
				Z181_Hit( fight , player , 499171 );
				Z181_Hurt( player , 20 + fight.level * 15 );
			end
		end
	end );
end

-- 109592-109594
function z181_IllusionSibela_Dead()
	local phantom = OwnerID();
	local st = Z181_Owner[ phantom ];

	if st ~= nil and st.phase ~= nil and st.phase.phantoms ~= nil and st.phase.phantoms[ phantom ] ~= nil then
		local kill = st.phase.phantoms[ phantom ];
		st.phase.phantoms[ phantom ] = nil;
		if kill == false then
			-- the wrong one
			pcall( function()
				Z181_Warn( st , 626348 );
				Z181_Hit( st , st.boss , 499169 );
				for _ , player in ipairs( Z181_Players( st , true ) ) do
					Z181_Hurt( player , 10 + st.level * 10 );
				end
			end );
		end
	end
	Z181_Forget( phantom );
	return true;
end

Z181_Defs.sibela = {
	index = 4 , gates = { 50 } ,
	buffs = { 626358 , 626342 , 626344 , 626345 , 626346 , 626347 } ,
	always = Z181_SibelaBalls ,
	tick = function( st )
		if Z181_Due( st , "circle" , 34 , 47 ) == true then
			Z181_SibelaCircle( st );
		elseif Z181_Due( st , "toll" , 14 , 27 ) == true then
			local player = Z181_Pick( st , 1 , Z181_Tank( st ) )[ 1 ];
			Z181_Text( st , "DEATHCOUNTDOWN" , GetName( player ) );
			Z181_Cast( st , player , 499158 );
		elseif Z181_Due( st , "confident" , 24 , 41 ) == true then
			local player = Z181_Pick( st , 1 , Z181_Tank( st ) )[ 1 ];
			local time = 8;
			if table.getn( Z181_Players( st , true ) ) < 2 then
				time = 3;
			end
			Z181_Warn( st , 626342 , player );
			AddBuff( player , 626342 , 0 , time );
		elseif Z181_Due( st , "arrow" , 5 , 9 ) == true then
			local player = Z181_Pick( st , 1 , nil )[ 1 ];
			Z181_Cast( st , player , 497826 );
			Z181_Later( st , 2 , function( fight )
				if Z181_PlayerAlive( player ) == true and Z181_Here( fight , player ) == true then
					Z181_Hit( fight , player , 499157 );
				end
			end );
		end
	end ,
	phase = function( st , gate )
		st.phase = { stop = st.time + 45 , phantoms = {} ,
			step = function( fight , phase )
				local left = 0;
				for phantom , kill in pairs( phase.phantoms ) do
					if Z181_Alive( phantom ) == false then
						phase.phantoms[ phantom ] = nil;
					elseif kill == true then
						left = left + 1;
						if math.fmod( fight.time , 6 ) == 0 then
							-- Illusory Alliance: 2 % life for Cibel
							SysCastSpellLv( phantom , fight.boss , 499169 , 0 );
						end
					end
				end
				return left == 0;
			end ,
			finish = function( fight , phase )
				local list = {};
				for phantom , _ in pairs( phase.phantoms ) do
					table.insert( list , phantom );
				end
				for _ , phantom in ipairs( list ) do
					phase.phantoms[ phantom ] = nil;
					Z181_Remove( fight , phantom );
				end
				CancelBuff( fight.boss , 626313 );
				-- Arcane Shadows: "a fantastic opportunity", she stands still for 8 seconds
				AddBuff( fight.boss , 626365 , 0 , 8 );
				SetModeEx( fight.boss , EM_SetModeType_Move , false );
				fight.gap = fight.time + 8;
				Z181_Later( fight , 8 , function( now )
					SetModeEx( now.boss , EM_SetModeType_Move , true );
				end );
			end
		};
		if gate == 1 then
			Z181_Text( st , "SECONDSTAGE" );
		end
		MagicInterrupt( st.boss );
		Z181_Hold( st , true );
		AddBuff( st.boss , 626313 , 0 , 46 );
		Z181_Warn( st , 109592 );
		local n = 2 + math.min( st.level , 2 );
		local turn = DW_Rand( n );
		for i = 1 , n do
			local x , z = Z181_Around( st , 120 , i / n );
			local phantom = Z181_Spawn( st , ( { 109594 , 109593 , 109592 } )[ st.level ] , x , st.y , z , 60 , "stand" );
			if phantom ~= nil then
				local kill = math.fmod( i + turn , n ) < 2;
				local mark = 626348;
				if kill == true then
					mark = 626349;
				end
				if st.level > 1 and DW_Rand( 2 ) == 1 then
					-- 626350 It Must Not Live, 626351 May It Live
					mark = 626351;
					if kill == true then
						mark = 626350;
					end
				end
				AddBuff( phantom , mark , 0 , -1 );
				-- the official phantom has as much life as Cibel herself: shortened for a phase of 45 seconds
				WriteRoleValue( phantom , EM_RoleValue_HP , math.floor( ReadRoleValue( phantom , EM_RoleValue_MaxHP ) / 12 ) );
				st.phase.phantoms[ phantom ] = kill;
			end
		end
	end
};

-- 5. Nasqtas, Chaos Altar ----------------------------------------------------------------------
-- Shock of Broken Souls on the tank. Flood of the Dead stacks (damage over time); Dilation of Darkness removes it,
-- but with 4 or more stacks it expands to everybody close. Devil's Spring follows a player and explodes when it
-- reaches him: destroy it or run. Nobody may enter the altar or leave the court.
-- 70 / 40 / 15 %: darkness around Nasqtas in three waves and more springs.

function Instance_Z35_Nastak_Fight()
	return Z181_FightBegin();
end

function Instance_Z35_Nastak_Dead()
	return Z181_FightDead();
end

-- 109406 / 109408 / 109409 destroyed in time: nothing more happens
function Z181_DevilSpawnSource_Dead()
	Z181_Forget( OwnerID() );
	return true;
end

function Z181_NastakSprings( st , n )
	local list = Z181_Pick( st , n , nil );

	if table.getn( list ) == 0 then
		return;
	end
	if st.springs == nil then
		st.springs = {};
	end
	if list[ 2 ] ~= nil then
		Z181_Text( st , "DEVILSPAWN_2" , GetName( list[ 1 ] ) , GetName( list[ 2 ] ) );
	else
		Z181_Text( st , "DEVILSPAWN_1" , GetName( list[ 1 ] ) );
	end
	for _ , player in ipairs( list ) do
		-- on the far side of the court, at least 150 away from the player
		local x , z = Z181_Around( st , 150 , DW_Rand( 100 ) / 100 );
		if Z181_Dist( player , x , z ) < 150 then
			x , z = 2 * st.x - x , 2 * st.z - z;
		end
		local spring = Z181_Spawn( st , ( { 109409 , 109408 , 109406 } )[ st.level ] , x , st.y , z , 30 , "stand" );
		if spring ~= nil then
			SetModeEx( spring , EM_SetModeType_Move , true );
			WriteRoleValue( spring , EM_RoleValue_IsWalk , 0 );
			SetFollow( spring , player );
			st.springs[ spring ] = { player = player , stop = st.time + 25 };
		end
	end
end

function Z181_NastakSpringStep( st )
	local hit = {};

	if st.springs == nil then
		return;
	end
	for spring , info in pairs( st.springs ) do
		if Z181_Alive( spring ) == false then
			st.springs[ spring ] = nil;
		elseif Z181_PlayerAlive( info.player ) == false or Z181_Here( st , info.player ) == false or st.time >= info.stop then
			hit[ spring ] = false;
		elseif GetDistance( spring , info.player ) <= 30 then
			hit[ spring ] = true;
		end
	end
	for spring , touch in pairs( hit ) do
		local x , y , z = ReadRoleValue( spring , EM_RoleValue_X ) , ReadRoleValue( spring , EM_RoleValue_Y ) , ReadRoleValue( spring , EM_RoleValue_Z );
		st.springs[ spring ] = nil;
		if touch == true then
			Z181_Hit( st , spring , 492936 );
		end
		Z181_Remove( st , spring );
		if touch == true then
			-- Spring of Misfortune: shoots for 8 seconds at the nearest player
			local stone = Z181_Spawn( st , 109407 , x , y , z , 11 , "show" );
			if stone ~= nil then
				for i = 1 , 4 do
					Z181_Later( st , i * 2 , function( fight )
						local near = nil;
						for _ , player in ipairs( Z181_Players( fight , true ) ) do
							if near == nil or Z181_Dist( player , x , z ) < Z181_Dist( near , x , z ) then
								near = player;
							end
						end
						if near ~= nil and CheckID( stone ) == true and Z181_Dist( near , x , z ) <= 200 then
							Z181_Hit( fight , near , 491887 );
						end
						if i == 4 then
							Z181_Remove( fight , stone );
						end
					end );
				end
			end
		end
	end
end

-- nobody may leave the court or climb the altar: warning, then a shock every 3 seconds
function Z181_NastakRange( st )
	if st.outside == nil then
		st.outside = {};
	end
	for _ , player in ipairs( Z181_Players( st , true ) ) do
		if Z181_Dist( player , st.x , st.z ) > 620 or ReadRoleValue( player , EM_RoleValue_Y ) > st.y + 60 then
			if st.outside[ player ] == nil then
				st.outside[ player ] = st.time + 4;
				Z181_Text( st , "OUTOFRANGE" , GetName( player ) );
			elseif st.time >= st.outside[ player ] then
				st.outside[ player ] = st.time + 3;
				Z181_Hit( st , player , 492958 );
			end
		else
			st.outside[ player ] = nil;
		end
	end
end

function Z181_NastakDark( st , player )
	local stacks = Z181_Stacks( player , 623164 );

	Z181_Hit( st , player , 492950 );
	CancelBuff( player , 623164 );
	if stacks >= 4 then
		for _ , other in ipairs( Z181_Players( st , true ) ) do
			if other ~= player and GetDistance( other , player ) <= 70 then
				Z181_Hit( st , other , 493045 );
			end
		end
	end
end

Z181_Defs.nastak = {
	index = 5 , gates = { 70 , 40 , 15 } , buffs = { 623164 } ,
	always = function( st )
		Z181_NastakSpringStep( st );
		Z181_NastakRange( st );
	end ,
	tick = function( st )
		if Z181_Due( st , "spring" , 20 , 31 ) == true then
			Z181_NastakSprings( st , math.max( 1 , st.level - 1 ) );
		elseif Z181_Due( st , "dark" , 15 , 24 ) == true then
			local player = Z181_Pick( st , 1 , nil )[ 1 ];
			Z181_Warn( st , 492950 , player );
			Z181_Later( st , 4 , function( fight )
				if Z181_PlayerAlive( player ) == true and Z181_Here( fight , player ) == true then
					Z181_NastakDark( fight , player );
				end
			end );
		elseif Z181_Due( st , "flood" , 7 , 11 ) == true then
			for _ , player in ipairs( Z181_Pick( st , st.level , nil ) ) do
				Z181_Hit( st , player , 491883 );
			end
		elseif Z181_Due( st , "shock" , 4 , 8 ) == true then
			Z181_Cast( st , Z181_Tank( st ) , 492958 );
		end
	end ,
	phase = function( st , gate )
		st.phase = { stop = st.time + 17 , next = st.time + 1 , wave = 0 ,
			step = function( fight , phase )
				if fight.time < phase.next then
					return false;
				end
				if phase.wave >= 3 then
					return true;
				end
				phase.wave = phase.wave + 1;
				phase.next = fight.time + 5;
				Z181_Warn( fight , 493045 );
				Z181_Ring( fight , 109404 , fight.x , fight.y , fight.z , 90 , 12 , 4 );
				Z181_Later( fight , 4 , function( now )
					Z181_Hit( now , now.boss , 491885 );
					for _ , player in ipairs( Z181_Players( now , true ) ) do
						if Z181_Dist( player , now.x , now.z ) <= 92 then
							Z181_NastakDark( now , player );
						end
					end
				end );
				return false;
			end
		};
		Z181_Hold( st , true );
		Z181_NastakSprings( st , st.level );
	end ,
	-- quest 427482: key item "Eliminate Nasqtas" (the item 243469 comes from the official quest row)
	dead = function( st )
		for _ , player in ipairs( Z181_Players( st , false ) ) do
			if CheckAcceptQuest( player , 427482 ) == true and CheckFlag( player , 549397 ) == false then
				SetFlag( player , 549397 , 1 );
			end
		end
	end
};

-- way in and out ---------------------------------------------------------------------------------
-- named and built like the official ZONE_33_1_BOSS_IN/OUT. Hard 181, normal 182, easy 183: the difficulty
-- set in the client or by the party decides.

-- two triggers (collision and range): only the first one within 5 seconds counts

Z181_DoorLast = Z181_DoorLast or {};

function Z181_DoorOnce( player )
	local now = GetTickCount();
	local last = Z181_DoorLast[ player ];

	if last ~= nil and now >= last and now - last < 5000 then
		return false;
	end
	Z181_DoorLast[ player ] = now;
	return true;
end

function ZONE_35_BOSS_IN_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_35_BOSS_IN_2" , 1 );
	SetPlot( OwnerID() , "range" , "ZONE_35_BOSS_IN_2" , 70 );
end

function ZONE_35_BOSS_IN_2()
	if Z181_DoorOnce( OwnerID() ) == true then
		All_ZONE_BOSS_IN123( 181 , 182 , 183 , 6680 , 3 , 5320 , 243 );
	end
end

function ZONE_35_BOSS_OUT_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_35_BOSS_OUT_2" , 0 );
	SetPlot( OwnerID() , "range" , "ZONE_35_BOSS_OUT_2" , 70 );
end

function ZONE_35_BOSS_OUT_2()
	if Z181_DoorOnce( OwnerID() ) == true and ChangeZone( OwnerID() , 35 , 0 , -4490 , 545 , 4273 , 287 ) ~= true then
		ScriptMessage( OwnerID() , OwnerID() , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
	end
end
