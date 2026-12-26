-- Tomb of Souls, zones 187 (hard), 188 (normal), 189 (easy): the five boss fights.
-- The official server scripts are not available. Official: NPCs, adds, helper objects, skills, buffs, speech texts and
-- the z37_boss... function names. GUESSED: order, times, HP limits, numbers of adds, positions.
-- Z187_Boss_Init is the AutoPlot of every placed boss; the NPC id tells the fight and the difficulty.
-- One loop per boss (a step every 0.5 s). A step never sleeps: everything later goes through Z187_After.

Z187_State = Z187_State or {};		-- [ boss ] = fight
Z187_Circle = Z187_Circle or {};	-- [ soul sacrifice circle ] = Minas
Z187_KawakOf = Z187_KawakOf or {};	-- [ Kawak ] = Minas
Z187_Ending = Z187_Ending or {};	-- [ Kawak ] = the won fight
Z187_DoorLast = Z187_DoorLast or {};	-- [ player ] = time of the last door

-- [ boss id ] = { fight , difficulty 1 hard / 2 normal / 3 easy }
Z187_Boss = {
	[ 109015 ] = { 1 , 1 } , [ 109025 ] = { 1 , 2 } , [ 109083 ] = { 1 , 3 } ,
	[ 109016 ] = { 2 , 1 } , [ 109026 ] = { 2 , 2 } , [ 109084 ] = { 2 , 3 } ,
	[ 109018 ] = { 3 , 1 } , [ 109028 ] = { 3 , 2 } , [ 109086 ] = { 3 , 3 } ,
	[ 109021 ] = { 4 , 1 } , [ 109031 ] = { 4 , 2 } , [ 109089 ] = { 4 , 3 } ,
	[ 109023 ] = { 5 , 1 } , [ 109033 ] = { 5 , 2 } , [ 109189 ] = { 5 , 3 }
};

-- official NPCs per difficulty
Z187_Npc = {
	{ dungbeetle = 109219 , eater = 109218 , ghost = 109017 , spider = 109019 , scorpion = 109020 , phantom = 109022 ,
		kawak = 109024 , chest = 100001 } ,
	{ dungbeetle = 109221 , eater = 109220 , ghost = 109027 , spider = 109029 , scorpion = 109030 , phantom = 109032 ,
		kawak = 109034 , chest = 100312 } ,
	{ dungbeetle = 109223 , eater = 109222 , ghost = 109085 , spider = 109087 , scorpion = 109088 , phantom = 109090 ,
		kawak = 109190 , chest = 102023 }
};

-- numbers per difficulty: skill level of the HP percent skills, group size of adds / targets, enrage in seconds
Z187_Num = {
	{ lv = 1 , adds = 3 , targets = 3 , enrage = 480 } ,
	{ lv = 0 , adds = 2 , targets = 2 , enrage = 600 } ,
	{ lv = 0 , adds = 2 , targets = 1 , enrage = 720 }
};

-- boss rooms: where players can stand. r = round room, else a rectangle
Z187_Room = {
	{ x1 = -480 , x2 = -260 , z1 = 1880 , z2 = 2400 , y = 425.6 , cx = -360 , cz = 2200 } ,
	{ x1 = 710 , x2 = 1100 , z1 = 1510 , z2 = 1780 , y = 464.5 , cx = 960 , cz = 1640 } ,
	{ x1 = 2030 , x2 = 2610 , z1 = 910 , z2 = 1490 , y = 435 , cx = 2320 , cz = 1200 , r = 270 } ,
	{ x1 = 3260 , x2 = 3610 , z1 = 1940 , z2 = 2580 , y = 257.5 , cx = 3440 , cz = 2240 } ,
	{ x1 = 5600 , x2 = 5860 , z1 = 2820 , z2 = 3140 , y = 411.3 , cx = 5760 , cz = 2980 }
};

-- small helpers -------------------------------------------------------------------------------

function Z187_Exists( obj )
	return obj ~= nil and obj ~= false and obj > 0 and CheckID( obj ) == true;
end

function Z187_Alive( obj )
	return Z187_Exists( obj ) == true and ReadRoleValue( obj , EM_RoleValue_IsDead ) ~= 1;
end

function Z187_PlayerAlive( obj )
	return Z187_Alive( obj ) == true and ReadRoleValue( obj , EM_RoleValue_IsPlayer ) == 1;
end

function Z187_Dist( obj , x , z )
	local dx = ReadRoleValue( obj , EM_RoleValue_X ) - x;
	local dz = ReadRoleValue( obj , EM_RoleValue_Z ) - z;
	return math.sqrt( dx * dx + dz * dz );
end

-- the player who was in the fight is still himself and in this room
function Z187_Here( st , player , dbid )
	return CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid
		and math.fmod( ReadRoleValue( player , EM_RoleValue_ZoneID ) , 1000 ) == st.zone
		and ReadRoleValue( player , EM_RoleValue_RoomID ) == st.room;
end

-- players of the fight; alive = only living ones near the boss room
function Z187_Players( st , alive )
	local list = {};

	for player , dbid in pairs( st.seen ) do
		if Z187_Here( st , player , dbid ) == true and ( alive ~= true
			or ( Z187_PlayerAlive( player ) == true and Z187_Dist( player , st.area.cx , st.area.cz ) < 700 ) ) then
			table.insert( list , player );
		end
	end
	return list;
end

-- up to n random living players; spare = left out if there is anybody else
function Z187_Pick( st , n , spare )
	local pool = {};
	local list = {};

	for _ , player in ipairs( Z187_Players( st , true ) ) do
		if player ~= spare then
			table.insert( pool , player );
		end
	end
	if table.getn( pool ) == 0 and Z187_PlayerAlive( spare ) == true then
		table.insert( pool , spare );
	end
	while table.getn( list ) < n and table.getn( pool ) > 0 do
		table.insert( list , table.remove( pool , DW_Rand( table.getn( pool ) ) ) );
	end
	return list;
end

function Z187_Tank( st )
	local tank = ReadRoleValue( st.boss , EM_RoleValue_AttackTargetID );

	if Z187_PlayerAlive( tank ) == true then
		return tank;
	end
	return Z187_Pick( st , 1 )[ 1 ];
end

function Z187_Say( st , text )
	for _ , player in ipairs( Z187_Players( st , false ) ) do
		ScriptMessage( st.boss , player , 2 , text , 0 );
		ScriptMessage( st.boss , player , 0 , text , 0 );
	end
end

-- "Boss: skill!" from the official names, where no official speech exists
function Z187_SaySkill( st , skill )
	Z187_Say( st , "["..st.org.."]: [" ..skill.."]!" );
end

-- a point inside the room of the boss
function Z187_Inside( st , x , z )
	local a = st.area;

	if a.r ~= nil then
		local dx = x - a.cx;
		local dz = z - a.cz;
		local len = math.sqrt( dx * dx + dz * dz );
		if len > a.r then
			x = a.cx + dx * a.r / len;
			z = a.cz + dz * a.r / len;
		end
		return x , z;
	end
	return math.max( a.x1 , math.min( a.x2 , x ) ) , math.max( a.z1 , math.min( a.z2 , z ) );
end

-- random point at a distance of the boss, inside the room
function Z187_Point( st , min , max )
	local angle = math.rad( DW_Rand( 360 ) );
	local range = min + DW_Rand( math.max( 1 , max - min ) );

	return Z187_Inside( st , ReadRoleValue( st.boss , EM_RoleValue_X ) + math.cos( angle ) * range ,
		ReadRoleValue( st.boss , EM_RoleValue_Z ) + math.sin( angle ) * range );
end

function Z187_Create( st , org , x , z , live )
	local y = GetHeight( x , st.area.y + 5 , z );

	-- the floor of every boss room is flat: anything else is a wall top or a hole
	if y == nil or math.abs( y - st.area.y ) > 25 then
		y = st.area.y;
	end
	local obj = CreateObj( org , x , y , z , 0 , 1 );
	if obj == nil or obj <= 0 then
		return nil;
	end
	SetModeEx( obj , EM_SetModeType_Revive , false );
	if live ~= nil then
		WriteRoleValue( obj , EM_RoleValue_LiveTime , live );
	end
	table.insert( st.objs , { obj , org } );
	return obj;
end

function Z187_Passive( obj )
	SetModeEx( obj , EM_SetModeType_Fight , false );
	SetModeEx( obj , EM_SetModeType_Strikback , false );
	SetModeEx( obj , EM_SetModeType_Searchenemy , false );
	MoveToFlagEnabled( obj , false );
end

-- invisible caster for ground effects; aura = buff that shows the place
function Z187_Helper( st , org , x , z , live , aura )
	local obj = Z187_Create( st , org , x , z , live );

	if obj == nil then
		return nil;
	end
	Z187_Passive( obj );
	SetModeEx( obj , EM_SetModeType_Mark , false );
	SetModeEx( obj , EM_SetModeType_ShowRoleHead , false );
	SetRoleCamp( obj , "Monster" );
	AddToPartition( obj , st.room );
	if aura ~= nil then
		AddBuff( obj , aura , 0 , -1 );
	end
	return obj;
end

-- monster that attacks a random player
function Z187_Add( st , org , x , z )
	local obj = Z187_Create( st , org , x , z , 180 );

	if obj == nil then
		return nil;
	end
	MoveToFlagEnabled( obj , false );
	AddToPartition( obj , st.room );
	local player = Z187_Pick( st , 1 )[ 1 ];
	if player ~= nil then
		SetAttack( obj , player );
	end
	return obj;
end

function Z187_Del( obj )
	if Z187_Exists( obj ) == true then
		DelObj( obj );
	end
end

-- does something later in the same fight (seconds)
function Z187_After( st , sec , func )
	table.insert( st.later , { t = st.t + sec , f = func } );
end

-- a spell with cast time: nothing else is cast until it is over
function Z187_Cast( st , target , skill , lv , sec )
	st.busy = st.t + sec;
	CastSpellLv( st.boss , target , skill , lv );
end

-- number of stacks of a buff, 0 = not there
function Z187_Stack( obj , buff )
	if CheckBuff( obj , buff ) == false then
		return 0;
	end
	for i = 0 , BuffCount( obj ) - 1 do
		if BuffInfo( obj , i , EM_BuffInfoType_BuffID ) == buff then
			return BuffInfo( obj , i , EM_BuffInfoType_Power ) + 1;
		end
	end
	return 0;
end

function Z187_SetStack( obj , buff , n )
	if CheckBuff( obj , buff ) == true then
		CancelBuff( obj , buff );
	end
	if n > 0 then
		AddBuff( obj , buff , math.min( n , 10 ) - 1 , -1 );
	end
end

-- boss out of the fight (talk, phantoms, sandstorm). hold = the empty hate list is no lost fight
function Z187_Hold( st , on , hidden )
	local boss = st.boss;

	st.hold = on;
	SetModeEx( boss , EM_SetModeType_Fight , not on );
	SetModeEx( boss , EM_SetModeType_Strikback , not on );
	SetModeEx( boss , EM_SetModeType_Searchenemy , not on );
	SetModeEx( boss , EM_SetModeType_Move , not on );
	SetModeEx( boss , EM_SetModeType_Show , not ( on and hidden == true ) );
	SetModeEx( boss , EM_SetModeType_Mark , not ( on and hidden == true ) );
	if on == true then
		SetStopAttack( boss );
		ClearHateList( boss , -1 );
	elseif st.fight == true then
		local player = Z187_Pick( st , 1 )[ 1 ];
		if player ~= nil then
			SetAttack( boss , player );
		end
	end
end

-- main loop ------------------------------------------------------------------------------------

function Z187_Boss_Init()
	local boss = OwnerID();
	local org = ReadRoleValue( boss , EM_RoleValue_OrgID );
	local info = Z187_Boss[ org ];

	if info == nil then
		return;
	end
	local st = { boss = boss , org = org , kind = info[ 1 ] , diff = info[ 2 ] , num = Z187_Num[ info[ 2 ] ] ,
		npc = Z187_Npc[ info[ 2 ] ] , area = Z187_Room[ info[ 1 ] ] , def = Z187_Fight[ info[ 1 ] ] };
	st.room = ReadRoleValue( boss , EM_RoleValue_RoomID );
	st.zone = math.fmod( ReadRoleValue( boss , EM_RoleValue_ZoneID ) , 1000 );
	st.x = ReadRoleValue( boss , EM_RoleValue_X );
	st.y = ReadRoleValue( boss , EM_RoleValue_Y );
	st.z = ReadRoleValue( boss , EM_RoleValue_Z );
	st.dir = ReadRoleValue( boss , EM_RoleValue_Dir );
	st.objs = {};
	Z187_Clear( st );
	Z187_State[ boss ] = st;
	LockHP( boss , 0 , "" );
	MoveToFlagEnabled( boss , false );
	SetPlot( boss , "dead" , "Z187_Boss_Dead" , 0 );
	if st.def.init ~= nil then
		st.def.init( st );
	end

	while CheckID( boss ) == true and Z187_State[ boss ] == st do
		if ReadRoleValue( boss , EM_RoleValue_IsDead ) ~= 1 then
			-- an error may never freeze the fight or leave the boss with locked HP
			local ok , err = pcall( Z187_Step , st );
			if ok ~= true then
				DebugLog( 2 , "Z187 boss "..org.." error: "..string.gsub( tostring( err ) , "%%" , "" ) );
				LockHP( boss , 0 , "" );
				st.gate = 99;
				st.talked = true;
				st.data.phantoms = nil;
				if st.hold == true then
					Z187_Hold( st , false );
				end
			end
		end
		Sleep( 5 );
	end
end

function Z187_Clear( st )
	st.seen = {};
	st.later = {};
	st.fight = false;
	st.hold = false;
	st.t = 0;
	st.busy = 0;
	st.empty = 0;
	st.gate = 1;
	st.next = {};
	st.data = {};
end

function Z187_Step( st )
	local boss = st.boss;
	local count = HateListCount( boss );

	st.t = st.t + 0.5;
	for i = 0 , count - 1 do
		local id = HateListInfo( boss , i , EM_HateListInfoType_GItemID );
		if Z187_PlayerAlive( id ) == true then
			st.seen[ id ] = ReadRoleValue( id , EM_RoleValue_DBID );
		end
	end

	if st.fight == false then
		if st.def.idle ~= nil then
			st.def.idle( st );
		end
		if count > 0 and st.hold == false then
			Z187_Begin( st );
		end
		return;
	end

	-- lost: nobody alive (2 s), or nobody on the hate list (5 s)
	if table.getn( Z187_Players( st , true ) ) == 0 then
		st.empty = st.empty + 2.5;
	elseif count == 0 and st.hold == false then
		st.empty = st.empty + 1;
	else
		st.empty = 0;
	end
	if st.empty >= 10 then
		Z187_Reset( st );
		return;
	end

	-- things that were planned
	local i = 1;
	while i <= table.getn( st.later ) do
		if st.later[ i ].t <= st.t then
			table.remove( st.later , i ).f( st );
			if st.fight == false then
				return;
			end
		else
			i = i + 1;
		end
	end

	-- HP limits: the HP cannot fall below the next one before its phase has started
	if st.hold == false and st.t >= st.busy then
		local gate = st.def.gates[ st.gate ];
		if gate ~= nil then
			local lock = Z187_LockValue( st );
			if ReadRoleValue( boss , EM_RoleValue_HP ) <= lock + 1 then
				st.gate = st.gate + 1;
				Z187_Lock( st );
				gate[ 2 ]( st );
				return;
			end
		end
	end

	if st.enraged ~= true and st.t >= st.num.enrage then
		st.enraged = true;
		Z187_Say( st , "[LUA_"..st.def.text.."_AI_BOSSFRENZY]" );
		AddBuff( boss , 505224 , 0 , -1 );
	end
	if st.def.tick ~= nil then
		st.def.tick( st );
	end

	-- one skill at a time, the first one that is due
	if st.hold == false and st.t >= st.busy then
		for k , skill in ipairs( st.def.skills ) do
			if st.t >= st.next[ k ] then
				st.next[ k ] = st.t + skill.every;
				st.busy = st.t + 1.5;
				skill.f( st );
				break;
			end
		end
	end
end

function Z187_LockValue( st )
	return math.floor( ReadRoleValue( st.boss , EM_RoleValue_MaxHP ) * st.def.gates[ st.gate ][ 1 ] / 100 );
end

function Z187_Lock( st )
	if st.def.gates[ st.gate ] ~= nil then
		LockHP( st.boss , Z187_LockValue( st ) , "Z187_LockEvent" );
	else
		LockHP( st.boss , 0 , "" );
	end
end

function Z187_LockEvent()
	-- the loop sees the limit within half a second
end

function Z187_Begin( st )
	st.fight = true;
	st.t = 0;
	st.busy = 2;
	st.empty = 0;
	for k , skill in ipairs( st.def.skills ) do
		st.next[ k ] = skill.first;
	end
	Z187_Lock( st );
	Z187_Say( st , "[LUA_"..st.def.text.."_AI_FIGHTBEGIN]" );
	if st.def.begin ~= nil then
		st.def.begin( st );
	end
end

-- removes adds, helpers and debuffs
function Z187_Clean( st )
	for _ , entry in ipairs( st.objs ) do
		Z187_Circle[ entry[ 1 ] ] = nil;
		Z187_KawakOf[ entry[ 1 ] ] = nil;
		-- the number of an object that is long gone can belong to another one now
		if CheckID( entry[ 1 ] ) == true and ReadRoleValue( entry[ 1 ] , EM_RoleValue_OrgID ) == entry[ 2 ] then
			DelObj( entry[ 1 ] );
		end
	end
	st.objs = {};
	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid then
			for _ , buff in ipairs( { 625984 , 625987 , 625963 , 625978 , 625976 , 625917 } ) do
				if CheckBuff( player , buff ) == true then
					CancelBuff( player , buff );
				end
			end
		end
	end
end

function Z187_Reset( st )
	local boss = st.boss;

	Z187_Say( st , "[LUA_"..st.def.text.."_AI_BOSSWIN]" );
	LockHP( boss , 0 , "" );
	Z187_Clean( st );
	Z187_Clear( st );
	st.enraged = nil;
	MagicInterrupt( boss );
	SetStopAttack( boss );
	ClearHateList( boss , -1 );
	CancelBuff( boss , 505224 );
	CancelBuff( boss , 625974 );
	Z187_Hold( st , false );
	SetPos( boss , st.x , st.y , st.z , st.dir );
	WriteRoleValue( boss , EM_RoleValue_HP , ReadRoleValue( boss , EM_RoleValue_MaxHP ) );
	if st.def.init ~= nil then
		st.def.init( st );
	end
end

function Z187_Boss_Dead()
	local boss = OwnerID();
	local st = Z187_State[ boss ];

	if st == nil then
		return true;
	end
	Z187_State[ boss ] = nil;
	st.fight = false;
	Z187_Say( st , "[LUA_"..st.def.text.."_AI_BOSSDEAD]" );
	LockHP( boss , 0 , "" );
	Z187_Clean( st );
	if st.def.dead ~= nil then
		st.def.dead( st );
	end
	return true;
end

-- 1. Yanamorsi ---------------------------------------------------------------------------------
-- Dung beetles roll balls to the giant ball. With 10 stacks it bursts in the whole room. Kill the beetles on the way.

function Z187_Ball_Begin( st )
	local ball = Z187_Create( st , 109193 , -360 , 2390 );

	if ball ~= nil then
		Z187_Passive( ball );
		SetModeEx( ball , EM_SetModeType_Move , false );
		AddToPartition( ball , st.room );
	end
	st.data.ball = ball;
	st.data.stack = 0;
	st.data.rolls = {};
	st.data.eaters = {};
end

-- Dung Ball Toss: at the place of a player, a beetle comes for every ball
function Z187_Ball_Toss( st )
	Z187_Cast( st , st.boss , 852038 , 0 , 2 );
	Z187_SaySkill( st , 852038 );
	Z187_After( st , 1.5 , function( s )
		local list = Z187_Pick( s , s.num.targets , nil );
		for k = 1 , s.num.adds do
			local x , z = Z187_Point( s , 120 , 260 );
			local player = list[ k ];
			if player ~= nil then
				SysCastSpellLv( s.boss , player , 852039 , 0 );
				x = ReadRoleValue( player , EM_RoleValue_X );
				z = ReadRoleValue( player , EM_RoleValue_Z );
			end
			-- not next to the giant ball
			x , z = Z187_Inside( s , x , math.min( z , 2240 ) );
			Z187_Ball_New( s , x , z );
		end
	end );
end

function Z187_Ball_New( st , x , z )
	local bloody = st.gate > 2;	-- below 50 %: bloody balls count twice
	local org = 109191;

	if bloody == true then
		org = 109192;
	end
	local ball = Z187_Create( st , org , x , z , 60 );
	local beetle = Z187_Create( st , st.npc.dungbeetle , x , z - 15 , 60 );
	if ball ~= nil then
		Z187_Passive( ball );
		AddToPartition( ball , st.room );
	end
	if beetle ~= nil then
		SetModeEx( beetle , EM_SetModeType_Strikback , false );
		SetModeEx( beetle , EM_SetModeType_Searchenemy , false );
		MoveToFlagEnabled( beetle , false );
		AddToPartition( beetle , st.room );
		table.insert( st.data.rolls , { ball = ball , beetle = beetle , start = st.t + 5 , bloody = bloody } );
	end
end

function Z187_Ball_Tick( st )
	local d = st.data;

	if math.fmod( st.t , 1 ) ~= 0 then
		return;
	end
	for i = table.getn( d.rolls ) , 1 , -1 do
		local roll = d.rolls[ i ];
		if Z187_Alive( roll.beetle ) == false then
			Z187_Del( roll.ball );
			table.remove( d.rolls , i );
		elseif Z187_Dist( roll.beetle , -360 , 2390 ) < 50 then
			Z187_Del( roll.ball );
			Z187_Del( roll.beetle );
			table.remove( d.rolls , i );
			d.stack = d.stack + 1;
			if roll.bloody == true then
				d.stack = d.stack + 1;
			end
			if Z187_Exists( d.ball ) == true then
				Z187_SetStack( d.ball , 625981 , d.stack );
				SetModelScale( d.ball , 1 + math.min( d.stack , 10 ) * 0.1 );
			end
		elseif st.t >= roll.start then
			Move( roll.beetle , -360 , st.area.y , 2375 );
			if Z187_Exists( roll.ball ) == true then
				Move( roll.ball , -360 , st.area.y , 2390 );
			end
		end
	end
	if d.stack >= 10 and st.t >= st.busy then
		d.stack = 0;
		Z187_Say( st , "[LUA_109015_AI_BALLBURST]" );
		Z187_Cast( st , st.boss , 852040 , st.num.lv , 3 );
		if Z187_Exists( d.ball ) == true then
			Z187_SetStack( d.ball , 625981 , 0 );
			SetModelScale( d.ball , 1 );
		end
	end
	-- Flesh Gnawer of the carnivorous beetles
	if math.fmod( st.t , 5 ) == 0 then
		for _ , obj in ipairs( d.eaters ) do
			Z187_AddSkill( obj , 852036 );
		end
	end
end

-- an add uses its skill on its target, if that is close enough
function Z187_AddSkill( obj , skill )
	if Z187_Alive( obj ) == false then
		return;
	end
	local target = ReadRoleValue( obj , EM_RoleValue_AttackTargetID );
	if Z187_PlayerAlive( target ) == true and GetDistance( obj , target ) < 60 then
		CastSpellLv( obj , target , skill , 0 );
	end
end

function Z187_Ball_Wave( st )
	Z187_SaySkill( st , 852036 );
	for k = 1 , st.num.adds + 1 do
		local x , z = Z187_Point( st , 80 , 200 );
		local obj = Z187_Add( st , st.npc.eater , x , z );
		if obj ~= nil then
			table.insert( st.data.eaters , obj );
		end
	end
end

-- Poison Fog around the boss
function Z187_Ball_Fog( st )
	Z187_SaySkill( st , 852037 );
	Z187_After( st , 2 , function( s )
		Z187_Cast( s , s.boss , 852037 , s.num.lv , 1.5 );
	end );
end

-- 2. Karver Shattertooth -----------------------------------------------------------------------
-- Every living Tomb Dead Spirit protects him by 9 %. Earth Plow runs away from him in lines.

function Z187_Karver_Begin( st )
	st.data.ghosts = {};
	st.data.stack = 0;
	st.data.storms = {};
	st.data.lines = {};
end

function Z187_Karver_Strike( st )
	local tank = Z187_Tank( st );

	if tank ~= nil then
		Z187_Cast( st , tank , 852058 , 0 , 1.5 );
	end
end

function Z187_Karver_Chop( st )
	Z187_Cast( st , st.boss , 852059 , 0 , 1.5 );
end

function Z187_Karver_Storm( st )
	Z187_SaySkill( st , 852060 );
	Z187_Cast( st , st.boss , 852060 , 0 , 2 );
	Z187_After( st , 1.5 , function( s )
		for k = 1 , s.num.targets + 1 do
			local x , z = Z187_Point( s , 110 , 200 );
			local obj = Z187_Helper( s , 101663 , x , z , 14 , 625966 );
			if obj ~= nil then
				table.insert( s.data.storms , { obj = obj , from = s.t + 2 , to = s.t + 12 } );
			end
		end
	end );
end

function Z187_Karver_Plow( st )
	Z187_Say( st , "[LUA_109016_AI_SHAKEEARTH]" );
	Z187_Cast( st , st.boss , 852031 , 0 , 4 );
	Z187_After( st , 2 , function( s )
		local x = ReadRoleValue( s.boss , EM_RoleValue_X );
		local z = ReadRoleValue( s.boss , EM_RoleValue_Z );
		local n = 3 + s.num.adds;
		local first = DW_Rand( 360 );
		SysCastSpellLv( s.boss , s.boss , 852033 , 0 );
		s.data.hit = {};
		for k = 1 , n do
			local angle = math.rad( first + k * 360 / n );
			local obj = Z187_Helper( s , 104449 , x , z , 8 );
			if obj ~= nil then
				table.insert( s.data.lines , { obj = obj , x = x , z = z , dx = math.cos( angle ) , dz = math.sin( angle ) ,
					way = 50 , to = s.t + 6 } );
			end
		end
	end );
end

-- a wave goes on by 40 every half second; the same wave hits nobody twice
function Z187_Karver_Line( st , line )
	local x = line.x + line.dx * line.way;
	local z = line.z + line.dz * line.way;
	local ix , iz = Z187_Inside( st , x , z );
	local hit = false;

	if Z187_Exists( line.obj ) == false or st.t >= line.to or math.abs( ix - x ) + math.abs( iz - z ) > 40 then
		return false;
	end
	SetPos( line.obj , x , st.area.y , z , 0 );
	for _ , player in ipairs( Z187_Players( st , true ) ) do
		if st.data.hit[ player ] == nil and Z187_Dist( player , x , z ) < 45 then
			st.data.hit[ player ] = true;
			hit = true;
		end
	end
	if hit == true then
		SysCastSpellLv( line.obj , line.obj , 852032 , st.num.lv );
		return false;
	end
	-- shows the wave without a hit
	PlayMotion( line.obj , ruFUSION_ACTORSTATE_CAST_SP01 );
	line.way = line.way + 40;
	return true;
end

function Z187_Karver_Summon( st )
	Z187_Say( st , "[LUA_109016_AI_SUMMONDEAD]" );
	Z187_Cast( st , st.boss , 852034 , 0 , 3 );
	Z187_After( st , 2 , function( s )
		for k = 1 , s.num.adds do
			local x , z = Z187_Point( s , 80 , 160 );
			local obj = Z187_Add( s , s.npc.ghost , x , z );
			if obj ~= nil then
				table.insert( s.data.ghosts , obj );
			end
		end
	end );
end

function Z187_Karver_Tick( st )
	local d = st.data;

	for i = table.getn( d.lines ) , 1 , -1 do
		if Z187_Karver_Line( st , d.lines[ i ] ) == false then
			Z187_After( st , 1 , Z187_DelLater( d.lines[ i ].obj ) );
			table.remove( d.lines , i );
		end
	end
	if math.fmod( st.t , 1 ) ~= 0 then
		return;
	end
	for i = table.getn( d.storms ) , 1 , -1 do
		local storm = d.storms[ i ];
		if Z187_Exists( storm.obj ) == false or st.t >= storm.to then
			Z187_Del( storm.obj );
			table.remove( d.storms , i );
		elseif st.t >= storm.from then
			SysCastSpellLv( storm.obj , storm.obj , 852061 , 0 );
			if math.fmod( st.t , 3 ) == 0 then
				local x , z = Z187_Point( st , 40 , 220 );
				Move( storm.obj , x , st.area.y , z );
			end
		end
	end
	local n = 0;
	for i = table.getn( d.ghosts ) , 1 , -1 do
		if Z187_Alive( d.ghosts[ i ] ) == true then
			n = n + 1;
			if math.fmod( st.t + i , 6 ) == 0 then
				Z187_AddSkill( d.ghosts[ i ] , 852035 );
			end
		else
			table.remove( d.ghosts , i );
		end
	end
	-- never more than 63 % protection
	n = math.min( n , 7 );
	if n ~= d.stack then
		d.stack = n;
		Z187_SetStack( st.boss , 625974 , n );
	end
end

function Z187_DelLater( obj )
	return function()
		Z187_Del( obj );
	end
end

-- 3. Nex of Vortis -----------------------------------------------------------------------------
-- Bite poisons, Pincer Cut makes the poison splash. Quicksand: 10 stacks and the player sinks.

function Z187_Nex_Begin( st )
	st.data.sand = {};
	st.data.stack = {};
end

function Z187_Nex_Bite( st )
	local tank = Z187_Tank( st );

	if tank ~= nil then
		Z187_Cast( st , tank , 852050 , 0 , 1 );
	end
end

function Z187_Nex_Cut( st )
	local tank = Z187_Tank( st );

	if tank ~= nil then
		Z187_Cast( st , tank , 852051 , 0 , 1.5 );
	end
end

-- official name, end of Pincer Cut (625988): OwnerID = Nex, TargetID = the player who was cut
function z37_boss3_skill_clip( result )
	local boss = OwnerID();
	local target = TargetID();

	if Z187_State[ boss ] ~= nil and Z187_PlayerAlive( target ) == true and CheckBuff( target , 625987 ) == true then
		CallPlot( boss , "Z187_Nex_Splash" , boss , target );
	end
end

function Z187_Nex_Splash( boss , target )
	Sleep( 1 );
	local st = Z187_State[ boss ];
	if st == nil or st.fight == false or Z187_PlayerAlive( target ) == false then
		return;
	end
	local n = Z187_Stack( target , 625987 );
	if n == 0 then
		return;
	end
	CancelBuff( target , 625987 );
	for _ , player in ipairs( Z187_Players( st , true ) ) do
		if player == target or GetDistance( player , target ) < 100 then
			SysCastSpellLv( boss , player , 852052 , n - 1 );
		end
	end
end

-- sand trap below players: 3 seconds later it devours who is still there, then quicksand stays
function Z187_Nex_Trap( st )
	Z187_SaySkill( st , 852054 );
	for _ , player in ipairs( Z187_Pick( st , st.num.targets ) ) do
		local x , z = Z187_Inside( st , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
		local obj = Z187_Helper( st , 101528 , x , z , 22 , 625997 );
		if obj ~= nil then
			table.insert( st.data.sand , { obj = obj , x = x , z = z , open = st.t + 3 , to = st.t + 18 } );
		end
	end
end

function Z187_Nex_Scorpions( st )
	Z187_SaySkill( st , 852055 );
	Z187_Cast( st , st.boss , 852055 , 0 , 2 );
	for k = 1 , st.num.adds + 1 do
		local x , z = Z187_Point( st , 120 , 200 );
		local org = st.npc.spider;
		if k == 1 then
			org = st.npc.scorpion;
		end
		Z187_Add( st , org , x , z );
	end
end

-- hidden in the sandstorm: eruptions follow the players for 12 seconds
function Z187_Nex_Hide( st )
	Z187_Say( st , "[LUA_109018_AI_SANDSTORM]" );
	Z187_Hold( st , true , true );
	for k = 0 , 3 do
		Z187_After( st , 1 + k * 2.5 , function( s )
			for _ , player in ipairs( Z187_Pick( s , s.num.targets ) ) do
				local x , z = Z187_Inside( s , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
				local obj = Z187_Helper( s , 101528 , x , z , 5 , 625966 );
				if obj ~= nil then
					Z187_After( s , 2 , function( s2 )
						if Z187_Exists( obj ) == true then
							SysCastSpellLv( obj , obj , 852053 , s2.num.lv );
							Z187_After( s2 , 1 , Z187_DelLater( obj ) );
						end
					end );
				end
			end
		end );
	end
	Z187_After( st , 12 , function( s )
		SetPos( s.boss , s.x , s.y , s.z , s.dir );
		Z187_Hold( s , false );
		SysCastSpellLv( s.boss , s.boss , 852053 , s.num.lv );
	end );
end

function Z187_Nex_Tick( st )
	local d = st.data;

	if math.fmod( st.t , 1 ) ~= 0 then
		return;
	end
	for i = table.getn( d.sand ) , 1 , -1 do
		local sand = d.sand[ i ];
		if Z187_Exists( sand.obj ) == false or st.t >= sand.to then
			Z187_Del( sand.obj );
			table.remove( d.sand , i );
		elseif sand.done ~= true and st.t >= sand.open then
			sand.done = true;
			SysCastSpellLv( sand.obj , sand.obj , 852054 , 0 );
		end
	end
	for _ , player in ipairs( Z187_Players( st , true ) ) do
		local inside = false;
		for _ , sand in ipairs( d.sand ) do
			if Z187_Dist( player , sand.x , sand.z ) < 50 then
				inside = true;
			end
		end
		local n = d.stack[ player ] or 0;
		if inside == true then
			n = n + 1;
			if n >= 10 then
				n = 0;
				SysCastSpellLv( st.boss , player , 852049 , 0 );
			end
			d.stack[ player ] = n;
			Z187_SetStack( player , 625984 , n );
		elseif n > 0 then
			-- out of the sand: two stacks less every second
			n = math.max( 0 , n - 2 );
			d.stack[ player ] = n;
			Z187_SetStack( player , 625984 , n );
		end
	end
end

-- 4. Phantom Anubis ----------------------------------------------------------------------------

function Z187_Anubis_Begin( st )
	st.data.orbs = {};
	st.data.vortex = {};
end

-- Soul Rush: a ball flies from Anubis through a player to the wall
function Z187_Anubis_Rush( st )
	local player = Z187_Pick( st , 1 , Z187_Tank( st ) )[ 1 ];

	if player == nil then
		return;
	end
	Z187_Cast( st , st.boss , 851929 , 0 , 2 );
	local x = ReadRoleValue( st.boss , EM_RoleValue_X );
	local z = ReadRoleValue( st.boss , EM_RoleValue_Z );
	local dx = ReadRoleValue( player , EM_RoleValue_X ) - x;
	local dz = ReadRoleValue( player , EM_RoleValue_Z ) - z;
	local len = math.max( 1 , math.sqrt( dx * dx + dz * dz ) );
	Z187_After( st , 1 , function( s )
		local obj = Z187_Helper( s , 107035 , x , z , 6 , 625919 );
		if obj ~= nil then
			table.insert( s.data.orbs , { obj = obj , x = x , z = z , dx = dx / len , dz = dz / len , way = 0 , hit = {} } );
		end
	end );
end

function Z187_Anubis_Vortex( st )
	local player = Z187_Pick( st , 1 )[ 1 ];

	if player == nil then
		return;
	end
	Z187_Cast( st , player , 851931 , 0 , 2 );
	Z187_After( st , 2 , function( s )
		local x , z = Z187_Point( s , 60 , 160 );
		local obj = Z187_Helper( s , 107036 , x , z , 16 , 625932 );
		if obj ~= nil then
			table.insert( s.data.vortex , { obj = obj , from = s.t + 2 , to = s.t + 13 } );
		end
	end );
end

function Z187_Anubis_Zone( st )
	Z187_SaySkill( st , 851933 );
	for _ , player in ipairs( Z187_Pick( st , st.num.targets + 1 ) ) do
		Z187_Anubis_Place( st , 107037 , 625923 , ReadRoleValue( player , EM_RoleValue_X ) ,
			ReadRoleValue( player , EM_RoleValue_Z ) , function( s , obj )
				SysCastSpellLv( obj , obj , 851933 , s.num.lv );
			end );
	end
end

-- a light burns every player who is still within 120 after 3 seconds
function Z187_Anubis_Light( st )
	Z187_SaySkill( st , 852016 );
	Z187_Cast( st , st.boss , 852016 , 0 , 2.5 );
	for k = 1 , 2 do
		local x , z = Z187_Point( st , 60 , 220 );
		Z187_Anubis_Place( st , 107038 , 625925 , x , z , function( s , obj )
			for _ , player in ipairs( Z187_Players( s , true ) ) do
				if Z187_Dist( player , x , z ) < 120 then
					SysCastSpellLv( obj , player , 852018 , s.num.lv );
				end
			end
		end );
	end
end

function Z187_Anubis_Place( st , org , aura , x , z , func )
	x , z = Z187_Inside( st , x , z );
	local obj = Z187_Helper( st , org , x , z , 7 , aura );
	if obj == nil then
		return;
	end
	Z187_After( st , 3 , function( s )
		if Z187_Exists( obj ) == true then
			func( s , obj );
			Z187_After( s , 1 , Z187_DelLater( obj ) );
		end
	end );
end

-- Call of Death: all players are pulled to him, 3 seconds later everybody within 150 dies
function Z187_Anubis_Call( st )
	Z187_Say( st , "[LUA_109021_AI_CALLS]" );
	st.busy = st.t + 9;
	Z187_After( st , 2 , function( s )
		SetPos( s.boss , s.area.cx , s.area.y , s.area.cz , s.dir );
		CastSpellLv( s.boss , s.boss , 852042 , 0 );
		for i , player in ipairs( Z187_Players( s , true ) ) do
			local angle = math.rad( i * 137 );
			SetPos( player , s.area.cx + math.cos( angle ) * 80 , s.area.y + 2 , s.area.cz + math.sin( angle ) * 80 ,
				ReadRoleValue( player , EM_RoleValue_Dir ) );
		end
	end );
	Z187_After( st , 3 , function( s )
		Z187_Cast( s , s.boss , 852043 , 0 , 4 );
	end );
end

-- Phantom mode: only the death of the true phantom ends it early
function Z187_Anubis_Phantoms( st )
	local n = st.num.adds + 2;

	Z187_Say( st , "[LUA_109021_AI_PHANTOM_CAST]" );
	SetPos( st.boss , st.area.cx , st.area.y , st.area.cz , st.dir );
	Z187_Hold( st , true );
	SysCastSpellLv( st.boss , st.boss , 852044 , 0 );
	st.data.phantoms = {};
	st.data.phantomend = st.t + 60;
	for k = 1 , n do
		local angle = math.rad( k * 360 / n );
		local x , z = Z187_Inside( st , st.area.cx + math.cos( angle ) * 130 , st.area.cz + math.sin( angle ) * 130 );
		local obj = Z187_Add( st , st.npc.phantom , x , z );
		if obj ~= nil then
			table.insert( st.data.phantoms , obj );
		end
	end
	if table.getn( st.data.phantoms ) > 0 then
		st.data.real = st.data.phantoms[ DW_Rand( table.getn( st.data.phantoms ) ) ];
	else
		st.data.phantomend = st.t;
	end
end

function Z187_Anubis_PhantomTick( st )
	local d = st.data;

	if d.phantoms == nil then
		return;
	end
	local over = st.t >= d.phantomend;
	for i = table.getn( d.phantoms ) , 1 , -1 do
		local obj = d.phantoms[ i ];
		if Z187_Alive( obj ) == false then
			table.remove( d.phantoms , i );
			if obj == d.real then
				over = true;
				Z187_Say( st , "[LUA_109021_AI_PHANTOM_TRUE]" );
			elseif over == false then
				Z187_Say( st , "[LUA_109021_AI_PHANTOM_FALSE]" );
			end
		elseif math.fmod( st.t + i * 2 , 10 ) == 0 then
			-- Phantom Shadow: appears behind a player
			local player = Z187_Pick( st , 1 )[ 1 ];
			if player ~= nil then
				SysCastSpellLv( obj , player , 852045 , 0 );
				SetAttack( obj , player );
			end
		end
	end
	if over == true then
		for _ , obj in ipairs( d.phantoms ) do
			if Z187_Exists( obj ) == true then
				Z187_Del( obj );
			end
		end
		d.phantoms = nil;
		d.real = nil;
		Z187_Hold( st , false );
		st.busy = st.t + 2;
	end
end

function Z187_Anubis_Tick( st )
	local d = st.data;

	for i = table.getn( d.orbs ) , 1 , -1 do
		local orb = d.orbs[ i ];
		orb.way = orb.way + 60;
		local x = orb.x + orb.dx * orb.way;
		local z = orb.z + orb.dz * orb.way;
		local ix , iz = Z187_Inside( st , x , z );
		if Z187_Exists( orb.obj ) == false or math.abs( ix - x ) + math.abs( iz - z ) > 30 or orb.way > 700 then
			Z187_Del( orb.obj );
			table.remove( d.orbs , i );
		else
			MoveDirect( orb.obj , x , st.area.y , z );
			for _ , player in ipairs( Z187_Players( st , true ) ) do
				if orb.hit[ player ] == nil and Z187_Dist( player , x , z ) < 40 then
					orb.hit[ player ] = true;
					SysCastSpellLv( orb.obj , player , 851930 , 0 );
				end
			end
		end
	end
	Z187_Anubis_PhantomTick( st );
	if math.fmod( st.t , 1 ) ~= 0 then
		return;
	end
	for i = table.getn( d.vortex ) , 1 , -1 do
		local vortex = d.vortex[ i ];
		if Z187_Exists( vortex.obj ) == false or st.t >= vortex.to then
			Z187_Del( vortex.obj );
			table.remove( d.vortex , i );
		elseif st.t >= vortex.from then
			local best , range = nil , 9999;
			SysCastSpellLv( vortex.obj , vortex.obj , 851932 , 0 );
			for _ , player in ipairs( Z187_Players( st , true ) ) do
				local way = GetDistance( vortex.obj , player );
				if way < range then
					best , range = player , way;
				end
			end
			if best ~= nil then
				local x , z = Z187_Inside( st , ReadRoleValue( best , EM_RoleValue_X ) , ReadRoleValue( best , EM_RoleValue_Z ) );
				Move( vortex.obj , x , st.area.y , z );
			end
		end
	end
end

-- 5. Minas and Kawak Angerfang -----------------------------------------------------------------

function Z187_Minas_Init( st )
	if CheckBuff( st.boss , 625885 ) == false then
		AddBuff( st.boss , 625885 , 0 , -1 );
	end
	-- he waits for the talk
	if st.talked ~= true then
		Z187_Hold( st , true );
	end
end

function Z187_Minas_Kawak( st )
	local x , z = Z187_Inside( st , 5840 , 3060 );
	local kawak = Z187_Create( st , st.npc.kawak , x , z );

	if kawak ~= nil then
		Z187_Passive( kawak );
		SetModeEx( kawak , EM_SetModeType_Move , false );
		AddToPartition( kawak , st.room );
		FaceObj( kawak , st.boss );
		Z187_KawakOf[ kawak ] = st.boss;
	end
	st.kawak = kawak;
end

-- the official talk when the first player comes near, once per dungeon run
function Z187_Minas_Idle( st )
	if st.talked == true or math.fmod( st.t , 1 ) ~= 0 then
		return;
	end
	local near = {};
	for _ , player in pairs( SearchRangePlayer( st.boss , 280 ) ) do
		if player ~= -1 and Z187_PlayerAlive( player ) == true then
			st.seen[ player ] = ReadRoleValue( player , EM_RoleValue_DBID );
			table.insert( near , player );
		end
	end
	if st.talk == nil then
		if table.getn( near ) == 0 then
			return;
		end
		st.talk = 0;
		st.talktime = st.t;
	end
	if st.t >= st.talktime then
		st.talk = st.talk + 1;
		st.talktime = st.t + 4;
		if st.talk <= 6 then
			if st.talk == 4 then
				Z187_Minas_Kawak( st );
			end
			Z187_Say( st , "[LUA_109023_AI_OPENINGTALK_"..st.talk.."]" );
		else
			st.talked = true;
			Z187_Hold( st , false );
			if near[ 1 ] ~= nil then
				SetAttack( st.boss , near[ 1 ] );
			end
		end
	end
end

function Z187_Minas_Begin( st )
	st.data.pulse = 0;
	st.data.healed = {};
	if Z187_Exists( st.kawak ) == false then
		Z187_Minas_Kawak( st );
	end
end

function Z187_Minas_Blow( st )
	local tank = Z187_Tank( st );

	if tank ~= nil then
		Z187_Cast( st , tank , 851912 , 0 , 1 );
	end
end

function Z187_Minas_Seal( st )
	local tank = Z187_Tank( st );

	if tank ~= nil then
		Z187_Cast( st , tank , 851913 , 0 , 1 );
	end
end

-- official name, end of Irontooth Seal (625916): a sacrifice circle opens below the player
function z37_boss5_skill_625916_end( result )
	local boss = OwnerID();

	if Z187_State[ boss ] ~= nil and Z187_PlayerAlive( TargetID() ) == true then
		CallPlot( boss , "Z187_Minas_SealCircle" , boss , TargetID() );
	end
end

function Z187_Minas_SealCircle( boss , player )
	Sleep( 1 );
	local st = Z187_State[ boss ];
	if st ~= nil and st.fight == true and Z187_PlayerAlive( player ) == true then
		Z187_Minas_Circle( st , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
	end
end

-- circle on the ground: 10 seconds later 50 % of the HP of everybody inside, and it heals Minas
function Z187_Minas_Circle( st , x , z )
	x , z = Z187_Inside( st , x , z );
	local obj = Z187_Helper( st , 109224 , x , z , 14 );
	if obj == nil then
		return;
	end
	AddBuff( obj , 625911 , 0 , 10 );
	Z187_Circle[ obj ] = st.boss;
	Z187_After( st , 10 , function( s )
		if Z187_Exists( obj ) == true then
			SysCastSpellLv( obj , obj , 851910 , s.num.lv );
			Z187_After( s , 1.5 , function()
				Z187_Circle[ obj ] = nil;
				Z187_Del( obj );
			end );
		end
	end );
end

-- official name, end of Soul Sacrifice (625912): OwnerID = the circle, TargetID = one player who was hit
function z37_boss5_skill_625912_end( result )
	local boss = Z187_Circle[ OwnerID() ];

	if boss ~= nil and Z187_State[ boss ] ~= nil and ReadRoleValue( TargetID() , EM_RoleValue_IsPlayer ) == 1 then
		CallPlot( boss , "Z187_Minas_Heal" , boss , TargetID() );
	end
end

function Z187_Minas_Heal( boss , player )
	Sleep( 1 );
	local st = Z187_State[ boss ];
	if st ~= nil and st.fight == true and Z187_Alive( boss ) == true then
		-- several circles at once: every player heals him only once, else a slow group never wins
		if st.data.healed[ player ] ~= nil and st.t - st.data.healed[ player ] < 5 then
			return;
		end
		st.data.healed[ player ] = st.t;
		-- 2 % of his HP. Cast by himself, the healing needs a friendly caster
		SysCastSpellLv( boss , boss , 851911 , 0 );
	end
end

function Z187_Minas_Sacrifice( st )
	Z187_SaySkill( st , 851927 );
	Z187_Cast( st , st.boss , 851927 , 0 , 11 );
	for _ , player in ipairs( Z187_Pick( st , st.num.targets + 1 ) ) do
		Z187_Minas_Circle( st , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
	end
	for k = 1 , st.num.adds + 1 do
		local x , z = Z187_Point( st , 50 , 170 );
		Z187_Minas_Circle( st , x , z );
	end
end

-- Soul Drift kills everybody after 5 seconds, except who stands next to Kawak
function Z187_Minas_Drift( st )
	if Z187_Exists( st.kawak ) == false then
		Z187_Minas_Kawak( st );
	end
	Z187_Say( st , "[LUA_109023_AI_TOOTHGUARD]" );
	st.busy = st.t + 10;
	Z187_After( st , 2 , function( s )
		CastSpellLv( s.boss , s.boss , 851879 , 0 );
	end );
	Z187_After( st , 3.5 , function( s )
		if Z187_Exists( s.kawak ) == true then
			CastSpellLv( s.kawak , s.kawak , 851926 , 0 );
		end
	end );
	-- the cast of Kawak can fail: the protection comes anyway
	Z187_After( st , 6 , function( s )
		if Z187_Exists( s.kawak ) == true then
			Z187_Minas_Protect( s.kawak );
		end
	end );
end

-- official name, end of Angerfang Protection (625917), cast by Kawak on himself
function z37_boss5_skill_625917_end( result )
	local kawak = OwnerID();

	if Z187_KawakOf[ kawak ] ~= nil and TargetID() == kawak then
		CallPlot( kawak , "Z187_Minas_ProtectPlot" , kawak );
	end
end

function Z187_Minas_ProtectPlot( kawak )
	Sleep( 1 );
	Z187_Minas_Protect( kawak );
end

function Z187_Minas_Protect( kawak )
	local boss = Z187_KawakOf[ kawak ];

	if boss == nil or Z187_State[ boss ] == nil or Z187_Exists( kawak ) == false then
		return;
	end
	for _ , player in ipairs( Z187_Players( Z187_State[ boss ] , true ) ) do
		if GetDistance( kawak , player ) <= 80 then
			AddBuff( player , 625917 , 0 , 5 );
		end
	end
end

-- official name, check of Soul Drift (625910): false = this player is not hit
function z37_boss5_skill_625910_check()
	return CheckBuff( TargetID() , 625917 ) == false;
end

-- last phase: the Soul Requiem gets stronger with every pulse
function Z187_Minas_Requiem( st )
	Z187_Say( st , "[LUA_109023_AI_SOULFUNERAL]" );
	st.data.requiem = st.t + 3;
end

function Z187_Minas_Tick( st )
	local d = st.data;

	if d.requiem ~= nil and st.t >= d.requiem then
		d.requiem = st.t + 8;
		SysCastSpellLv( st.boss , st.boss , 851886 , math.min( 4 , math.floor( d.pulse / 4 ) ) );
		d.pulse = d.pulse + 1;
	end
end

function Z187_Minas_Dead( st )
	local x = ReadRoleValue( st.boss , EM_RoleValue_X );
	local z = ReadRoleValue( st.boss , EM_RoleValue_Z );

	x , z = Z187_Inside( st , x , z );
	-- the official chest holds the loot of Minas; it has its own touch script
	local chest = Z187_Create( st , st.npc.chest , x , z , 1800 );
	if chest ~= nil then
		Z187_Passive( chest );
		SetModeEx( chest , EM_SetModeType_Move , false );
		AddToPartition( chest , st.room );
	end
	Z187_Minas_Kawak( st );
	if Z187_Exists( st.kawak ) == true then
		WriteRoleValue( st.kawak , EM_RoleValue_LiveTime , 30 );
		Z187_Ending[ st.kawak ] = st;	-- a plot gets only numbers and texts
		CallPlot( st.kawak , "Z187_Minas_Ending" , st.kawak );
	end
	st.objs = {};
end

function Z187_Minas_Ending( kawak )
	local st = Z187_Ending[ kawak ];

	Z187_Ending[ kawak ] = nil;
	Z187_KawakOf[ kawak ] = nil;
	for k = 1 , 2 do
		Sleep( 40 );
		for _ , player in ipairs( Z187_Players( st , false ) ) do
			ScriptMessage( kawak , player , 2 , "[LUA_109023_AI_ENDINGTALK_"..k.."]" , 0 );
			ScriptMessage( kawak , player , 0 , "[LUA_109023_AI_ENDINGTALK_"..k.."]" , 0 );
		end
	end
	Sleep( 60 );
	Z187_Del( kawak );
end

-- the fights -----------------------------------------------------------------------------------
-- gates = { HP percent , function } ; skills: first = seconds after the start, every = pause, order = priority

Z187_Fight = {
	{ text = 109015 , begin = Z187_Ball_Begin , tick = Z187_Ball_Tick ,
		gates = { { 75 , Z187_Ball_Wave } , { 50 , Z187_Ball_Wave } , { 25 , Z187_Ball_Wave } } ,
		skills = { { first = 6 , every = 14 , f = Z187_Ball_Toss } , { first = 12 , every = 17 , f = Z187_Ball_Fog } } } ,
	{ text = 109016 , begin = Z187_Karver_Begin , tick = Z187_Karver_Tick ,
		gates = { { 80 , Z187_Karver_Summon } , { 60 , Z187_Karver_Summon } , { 40 , Z187_Karver_Summon } , { 20 , Z187_Karver_Summon } } ,
		skills = { { first = 18 , every = 26 , f = Z187_Karver_Plow } , { first = 28 , every = 33 , f = Z187_Karver_Storm } ,
			{ first = 8 , every = 11 , f = Z187_Karver_Chop } , { first = 4 , every = 7 , f = Z187_Karver_Strike } } } ,
	{ text = 109018 , begin = Z187_Nex_Begin , tick = Z187_Nex_Tick ,
		gates = { { 85 , Z187_Nex_Scorpions } , { 70 , Z187_Nex_Hide } , { 55 , Z187_Nex_Scorpions } , { 40 , Z187_Nex_Hide } ,
			{ 25 , Z187_Nex_Scorpions } , { 15 , Z187_Nex_Hide } } ,
		skills = { { first = 12 , every = 20 , f = Z187_Nex_Trap } , { first = 10 , every = 15 , f = Z187_Nex_Cut } ,
			{ first = 3 , every = 5 , f = Z187_Nex_Bite } } } ,
	{ text = 109021 , begin = Z187_Anubis_Begin , tick = Z187_Anubis_Tick ,
		gates = { { 70 , Z187_Anubis_Phantoms } , { 35 , Z187_Anubis_Phantoms } } ,
		skills = { { first = 30 , every = 50 , f = Z187_Anubis_Call } , { first = 14 , every = 22 , f = Z187_Anubis_Zone } ,
			{ first = 20 , every = 27 , f = Z187_Anubis_Light } , { first = 9 , every = 24 , f = Z187_Anubis_Vortex } ,
			{ first = 4 , every = 10 , f = Z187_Anubis_Rush } } } ,
	{ text = 109023 , init = Z187_Minas_Init , idle = Z187_Minas_Idle , begin = Z187_Minas_Begin , tick = Z187_Minas_Tick ,
		dead = Z187_Minas_Dead , gates = { { 30 , Z187_Minas_Requiem } } ,
		skills = { { first = 35 , every = 50 , f = Z187_Minas_Drift } , { first = 15 , every = 45 , f = Z187_Minas_Sacrifice } ,
			{ first = 8 , every = 17 , f = Z187_Minas_Seal } , { first = 3 , every = 6 , f = Z187_Minas_Blow } } }
};

-- way in and out -------------------------------------------------------------------------------
-- names like the finished dungeons (ZONE_33_1_BOSS_IN_1 ...). The official places are not public.

-- a door has two triggers (collision and range): only the first one within 5 s counts
function Z187_DoorOnce( player )
	local now = GetTickCount();
	local last = Z187_DoorLast[ player ];

	if last ~= nil and now >= last and now - last < 5000 then
		return false;
	end
	Z187_DoorLast[ player ] = now;
	return true;
end

function ZONE_37_BOSS_IN_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_37_BOSS_IN_2" , 1 );
	SetPlot( OwnerID() , "range" , "ZONE_37_BOSS_IN_2" , 70 );
end

function ZONE_37_BOSS_IN_2()	-- hard , normal , easy , X , Y , Z , Dir
	if Z187_DoorOnce( OwnerID() ) == true then
		All_ZONE_BOSS_IN123( 187 , 188 , 189 , -680 , 427 , 440 , 270 );
	end
end

function ZONE_37_BOSS_OUT_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_37_BOSS_OUT_2" , 0 );
	SetPlot( OwnerID() , "range" , "ZONE_37_BOSS_OUT_2" , 70 );
end

function ZONE_37_BOSS_OUT_2()
	local player = OwnerID();

	if Z187_DoorOnce( player ) == true and ChangeZone( player , 37 , 0 , 1870 , 277 , 1885 , 180 ) ~= true then
		ScriptMessage( player , player , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
	end
end
