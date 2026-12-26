-- World boss Zhargos (107003) in the Entity Chamber, zone 257.
-- The official server script is not available. Official: NPCs, skills, buffs, texts and the reward
-- named in the text. BEHAVIOUR GUESSED: when and how they are used (order, times, HP limits).
-- Z38_W_Boss_Initial is the AutoPlot of the placed boss.

-- fight state per boss: seen[ player ] = DBID of everybody who was in the fight
Z38_W_BossState = Z38_W_BossState or {};
-- DBIDs that got the reward since the zone was started
Z38_W_BossRewarded = Z38_W_BossRewarded or {};

-- checks of the official skills --------------------------------------------------------------
-- called by the server: OwnerID = caster, TargetID = one target, false = no effect on it.
-- They run inside the spell calculation: nothing here may sleep, cast or change buffs directly.

function Z38_W_BossAlive( obj )
	if obj == nil or obj <= 0 or CheckID( obj ) == false then
		return false;
	end
	return ReadRoleValue( obj , EM_RoleValue_IsDead ) ~= 1;
end

function Z38_W_BossPlayerAlive( obj )
	if Z38_W_BossAlive( obj ) == false then
		return false;
	end
	return ReadRoleValue( obj , EM_RoleValue_IsPlayer ) == 1;
end

-- 497765 Soul Sacrifice: cast by the sacrificed player, hits everybody on the player's side
function Z38_W_boss_skill_sacrifice()
	return Z38_W_BossPlayerAlive( OwnerID() );
end

-- 500821 Curse of the Soulless: the 10th stack becomes Slave of the Soulless (500822)
function Z38_W_boss_skill_curse_check()
	local target = TargetID();

	if Z38_W_BossPlayerAlive( target ) == false or CheckBuff( target , 500822 ) == true then
		return false;
	end
	for i = 0 , BuffCount( target ) - 1 do
		if BuffInfo( target , i , EM_BuffInfoType_BuffID ) == 500821 then
			-- power 0 = one stack
			if BuffInfo( target , i , EM_BuffInfoType_Power ) >= 8 then
				CallPlot( target , "Z38_W_BossMakeSlave" , target );
				return false;
			end
			break;
		end
	end
	return true;
end

function Z38_W_BossMakeSlave( player )
	Sleep( 1 );
	if Z38_W_BossPlayerAlive( player ) == true and CheckBuff( player , 500822 ) == false then
		CancelBuff( player , 500821 );
		AddBuff( player , 500822 , 0 , -1 );
	end
end

-- 500823, damage of a slave to friends nearby: not to the slave itself
function Z38_W_boss_skill_servant_check()
	local owner = OwnerID();

	-- the buff has no end of its own: remove it if the player has left the zone
	if ReadRoleValue( owner , EM_RoleValue_IsPlayer ) == 1 and Z38_W_BossInZone( owner ) == false then
		CallPlot( owner , "Z38_W_BossFreeSlave" , owner );
		return false;
	end
	return Z38_W_BossOther();
end

function Z38_W_BossFreeSlave( player )
	Sleep( 1 );
	CancelBuff( player , 500822 );
end

-- 503448 Hysteria of Doom, when Fear of Doom was not removed: not to the feared player itself
function Z38_W_boss_skill_confusion_check()
	return Z38_W_BossOther();
end

-- target is another living player
function Z38_W_BossOther()
	local target = TargetID();

	if target == OwnerID() then
		return false;
	end
	return Z38_W_BossPlayerAlive( target );
end

-- 509958 Soul Sacrifice around the boss: every player hit gives him life (491642)
function Z38_W_boss_skill_509958_end( result )
	local owner = OwnerID();

	if ReadRoleValue( TargetID() , EM_RoleValue_IsPlayer ) == 1 and Z38_W_BossState[ owner ] ~= nil then
		CallPlot( owner , "Z38_W_BossDrain" , owner );
	end
end

function Z38_W_BossDrain( boss )
	Sleep( 1 );
	if Z38_W_BossAlive( boss ) == true then
		SysCastSpellLv( boss , boss , 491642 , 0 );
	end
end

-- helpers ------------------------------------------------------------------------------------

function Z38_W_BossInZone( player )
	return math.fmod( ReadRoleValue( player , EM_RoleValue_ZoneID ) , 1000 ) == 257;
end

-- players of the fight that are still here; alive = only living ones
function Z38_W_BossPlayers( st , alive )
	local list = {};

	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid
			and Z38_W_BossInZone( player ) == true
			and ( alive == false or Z38_W_BossPlayerAlive( player ) == true ) then
			table.insert( list , player );
		end
	end
	return list;
end

-- up to n random players; spare = left out if there is anybody else
function Z38_W_BossPick( st , n , spare )
	local pool = {};
	local list = {};

	for _ , player in ipairs( Z38_W_BossPlayers( st , true ) ) do
		if player ~= spare then
			table.insert( pool , player );
		end
	end
	if table.getn( pool ) == 0 and Z38_W_BossPlayerAlive( spare ) == true then
		table.insert( pool , spare );
	end
	while table.getn( list ) < n and table.getn( pool ) > 0 do
		table.insert( list , table.remove( pool , DW_Rand( table.getn( pool ) ) ) );
	end
	return list;
end

function Z38_W_BossSay( st , text )
	for _ , player in ipairs( Z38_W_BossPlayers( st , false ) ) do
		ScriptMessage( st.boss , player , 2 , text , 0 );
		ScriptMessage( st.boss , player , 0 , text , 0 );
	end
end

function Z38_W_BossMode( boss , on )
	SetModeEx( boss , EM_SetModeType_Fight , on );
	SetModeEx( boss , EM_SetModeType_Strikback , on );
	SetModeEx( boss , EM_SetModeType_Searchenemy , on );
	SetModeEx( boss , EM_SetModeType_Move , on );
end

function Z38_W_BossClean( st )
	for player , dbid in pairs( st.seen ) do
		if CheckID( player ) == true and ReadRoleValue( player , EM_RoleValue_DBID ) == dbid then
			CancelBuff( player , 503447 );
			CancelBuff( player , 500821 );
			CancelBuff( player , 500822 );
		end
	end
	if st.general ~= nil and CheckID( st.general ) == true then
		DelObj( st.general );
	end
	st.general = nil;
end

-- main loop ----------------------------------------------------------------------------------

function Z38_W_Boss_Initial()
	local boss = OwnerID();
	local st = { boss = boss , seen = {} , fight = false , empty = 0 };

	Z38_W_BossState[ boss ] = st;
	st.x = ReadRoleValue( boss , EM_RoleValue_X );
	st.y = ReadRoleValue( boss , EM_RoleValue_Y );
	st.z = ReadRoleValue( boss , EM_RoleValue_Z );
	st.dir = ReadRoleValue( boss , EM_RoleValue_Dir );
	st.room = ReadRoleValue( boss , EM_RoleValue_RoomID );
	SetPlot( boss , "dead" , "Z38_W_Boss_Dead" , 0 );
	-- Soulless One: normal attacks put Curse of the Soulless on the target
	AddBuff( boss , 500820 , 0 , -1 );

	while CheckID( boss ) == true and Z38_W_BossState[ boss ] == st do
		if ReadRoleValue( boss , EM_RoleValue_IsDead ) ~= 1 then
			Z38_W_BossSecond( st );
		end
		Sleep( 10 );
	end
end

function Z38_W_BossSecond( st )
	local boss = st.boss;
	local count = HateListCount( boss );

	for i = 0 , count - 1 do
		local id = HateListInfo( boss , i , EM_HateListInfoType_GItemID );
		if Z38_W_BossPlayerAlive( id ) == true then
			st.seen[ id ] = ReadRoleValue( id , EM_RoleValue_DBID );
		end
	end

	if st.fight == false then
		if count > 0 then
			st.fight = true;
			st.empty = 0;
			st.time = 0;
			st.hall = 0;
			st.offer = 0;
			Z38_W_BossSay( st , "[LUA_107003_AI_FIGHTBEGIN]" );
		end
		return;
	end

	-- nobody left for 3 seconds: the fight is lost
	if count > 0 then
		st.empty = 0;
	else
		st.empty = st.empty + 1;
		if st.empty >= 3 then
			Z38_W_BossReset( st );
		end
		return;
	end

	st.time = st.time + 1;

	-- the four Halls of Oblivion at 80 / 60 / 40 / 20 percent
	local maxhp = ReadRoleValue( boss , EM_RoleValue_MaxHP );
	local percent = ReadRoleValue( boss , EM_RoleValue_HP ) * 100 / math.max( maxhp , 1 );
	if st.hall < 4 and st.sacrifice == nil and percent <= 80 - st.hall * 20 then
		st.hall = st.hall + 1;
		Z38_W_BossHall( st , percent );
		return;
	end

	if st.sacrifice ~= nil then
		if st.time >= st.sacrifice then
			Z38_W_BossSacrificeEnd( st );
		end
		return;
	end
	if math.fmod( st.time , 50 ) == 0 then
		Z38_W_BossSacrifice( st );
	elseif math.fmod( st.time , 35 ) == 0 then
		Z38_W_BossSay( st , "[LUA_107003_AI_PANIC]" );
		for _ , player in ipairs( Z38_W_BossPick( st , 1 , ReadRoleValue( boss , EM_RoleValue_AttackTargetID ) ) ) do
			AddBuff( player , 503447 , 0 , 5 );
		end
	elseif math.fmod( st.time , 20 ) == 0 then
		Z38_W_BossSay( st , "[LUA_107003_AI_DESTROY]" );
		for _ , player in ipairs( Z38_W_BossPick( st , 3 , nil ) ) do
			Z38_W_BossStone( st , player );
		end
	end
end

function Z38_W_BossReset( st )
	local boss = st.boss;

	Z38_W_BossSay( st , "[LUA_107003_AI_BOSSWIN]" );
	Z38_W_BossClean( st );
	st.seen = {};
	st.fight = false;
	st.sacrifice = nil;
	Z38_W_BossMode( boss , true );
	SetPos( boss , st.x , st.y , st.z , st.dir );
	WriteRoleValue( boss , EM_RoleValue_HP , ReadRoleValue( boss , EM_RoleValue_MaxHP ) );
	if CheckBuff( boss , 500820 ) == false then
		AddBuff( boss , 500820 , 0 , -1 );
	end
end

-- skills -------------------------------------------------------------------------------------

-- Soul Sacrifice: 10 seconds cast. The first time the named player shares the grave with all
-- (497765), the second time it hits everybody close to the boss and heals him (491641), and so on
function Z38_W_BossSacrifice( st )
	local player = Z38_W_BossPick( st , 1 , ReadRoleValue( st.boss , EM_RoleValue_AttackTargetID ) )[ 1 ];

	if player == nil then
		return;
	end
	st.offer = st.offer + 1;
	st.offered = player;
	st.sacrifice = st.time + 11;
	Z38_W_BossSay( st , "[LUA_107003_AI_SACRIFICE][$SETVAR1="..GetName( player ).."]" );
	CastSpellLv( st.boss , st.boss , 491643 , 0 );
end

function Z38_W_BossSacrificeEnd( st )
	local player = st.offered;

	st.sacrifice = nil;
	st.offered = nil;
	if math.fmod( st.offer , 2 ) == 0 then
		SysCastSpellLv( st.boss , st.boss , 491641 , 0 );
	elseif Z38_W_BossPlayerAlive( player ) == true and Z38_W_BossInZone( player ) == true then
		SysCastSpellLv( player , player , 497765 , 0 );
	end
end

-- Otherworldly Flying Stones: shadow on the ground, 3 seconds later the hit around it
function Z38_W_BossStone( st , player )
	local stone = CreateObj( 109824 , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Y ) ,
		ReadRoleValue( player , EM_RoleValue_Z ) , 0 , 1 );

	if stone == nil or stone <= 0 then
		return;
	end
	SetModeEx( stone , EM_SetModeType_Mark , false );
	SetModeEx( stone , EM_SetModeType_Fight , false );
	SetModeEx( stone , EM_SetModeType_Strikback , false );
	SetModeEx( stone , EM_SetModeType_Searchenemy , false );
	SetModeEx( stone , EM_SetModeType_Move , false );
	SetRoleCamp( stone , "Monster" );
	WriteRoleValue( stone , EM_RoleValue_LiveTime , 6 );
	AddToPartition( stone , st.room );
	CallPlot( stone , "Z38_W_BossStoneFall" , stone );
end

function Z38_W_BossStoneFall( stone )
	Sleep( 30 );
	SysCastSpellLv( stone , stone , 497751 , 0 );
	Sleep( 10 );
	DelObj( stone );
end

-- Halls of Oblivion --------------------------------------------------------------------------
-- all living players are taken to one hall and fight one of the four generals there.
-- They come back when the general is dead (or after 5 minutes at the latest).

function Z38_W_BossHall( st , percent )
	local boss = st.boss;
	local halls = {
		{ 109818 , 2076.4 , 1048 , -397.4 } ,
		{ 109819 , 1816.8 , 1045 , 2434.3 } ,
		{ 109820 , -1807.8 , 1048 , 2554.5 } ,
		{ 109821 , -1702.9 , 1045 , -428.7 }
	};
	local hall = halls[ st.hall ];
	local list = Z38_W_BossPlayers( st , true );
	local general = CreateObj( hall[ 1 ] , hall[ 2 ] , hall[ 3 ] , hall[ 4 ] , 0 , 1 );

	if general == nil or general <= 0 then
		return;
	end
	Z38_W_BossSay( st , "[LUA_107003_AI_TELEPORT_1]" );
	Z38_W_BossMode( boss , false );
	ClearHateList( boss , -1 );

	st.general = general;
	SetModeEx( general , EM_SetModeType_Revive , false );
	AddToPartition( general , st.room );
	for i , player in ipairs( list ) do
		CancelBuff( player , 503447 );
		SetPos( player , hall[ 2 ] + 60 , hall[ 3 ] , hall[ 4 ] + math.fmod( i , 7 ) * 15 - 45 , 0 );
	end
	Sleep( 30 );

	-- fight against the general
	local time = 0;
	local fighters = list;
	while time < 300 and CheckID( boss ) == true and Z38_W_BossAlive( general ) == true do
		fighters = {};
		for _ , player in ipairs( list ) do
			if Z38_W_BossPlayerAlive( player ) == true and Z38_W_BossInZone( player ) == true then
				table.insert( fighters , player );
			end
		end
		if table.getn( fighters ) == 0 then
			break;
		end
		if HateListCount( general ) == 0 then
			SetAttack( general , fighters[ 1 ] );
		end
		Sleep( 10 );
		time = time + 1;
	end

	if CheckID( general ) == true then
		DelObj( general );
	end
	st.general = nil;
	if CheckID( boss ) == false then
		return;
	end

	-- back to Zhargos
	SetPos( boss , st.x , st.y , st.z , st.dir );
	WriteRoleValue( boss , EM_RoleValue_HP , math.floor( ReadRoleValue( boss , EM_RoleValue_MaxHP ) * percent / 100 ) );
	Z38_W_BossMode( boss , true );
	fighters = {};
	for i , player in ipairs( list ) do
		if Z38_W_BossPlayerAlive( player ) == true and Z38_W_BossInZone( player ) == true then
			table.insert( fighters , player );
			SetPos( player , st.x - 100 , st.y , st.z + math.fmod( i , 7 ) * 15 - 45 , 0 );
		end
	end
	if table.getn( fighters ) > 0 then
		Z38_W_BossSay( st , "[LUA_107003_AI_TELEPORT_2]" );
		Sleep( 30 );
		for _ , player in ipairs( fighters ) do
			if Z38_W_BossPlayerAlive( player ) == true and Z38_W_BossInZone( player ) == true then
				SetAttack( boss , player );
			end
		end
	end
	st.empty = 0;
end

-- death --------------------------------------------------------------------------------------

function Z38_W_Boss_Dead()
	local st = Z38_W_BossState[ OwnerID() ];

	if st == nil or st.fight == false then
		return true;
	end
	st.fight = false;
	Z38_W_BossSay( st , "[LUA_107003_AI_BOSSDEAD]" );
	Z38_W_BossClean( st );
	-- the reward named in the official text: 1x Proof of Myth
	for _ , player in ipairs( Z38_W_BossPlayers( st , false ) ) do
		local dbid = ReadRoleValue( player , EM_RoleValue_DBID );
		local text = "[LUA_107003_AI_RECEIVED]";
		if Z38_W_BossRewarded[ dbid ] == nil then
			Z38_W_BossRewarded[ dbid ] = true;
			GiveBodyItem( player , 201288 , 1 );
			text = "[LUA_107003_AI_REWARD]";
		end
		ScriptMessage( player , player , 1 , text , 0 );
		ScriptMessage( player , player , 0 , text , 0 );
	end
	st.seen = {};
	return true;
end
