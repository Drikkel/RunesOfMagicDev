-- 3. Chassizzene Nex --------------------------------------------------------------------------
-- Spider webs hold a player until the web is destroyed. Complete Toxicity leaves poison pools behind the player.
-- Overload Energy charges one player: the others have to get away. Poison Fog comes at 75 / 50 / 25 percent.

-- cast by the charged player on friends: hits the others within 120, never the charged player
function z38_boss3_skill_OverloadE_Check()
	local owner = OwnerID();
	local target = TargetID();

	if target == owner or Z254_PlayerAlive( target ) == false or Z254_Exists( owner ) == false then
		return false;
	end
	return Z254_Between( owner , target ) <= 120;
end

function Z254_B3_Web( st )
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];
	local webs = { 109827 , 109828 , 109829 };

	if player == nil or CheckBuff( player , 626016 ) == true then
		return;
	end
	-- somebody alone is free after 5 seconds, in a group after 12 at the latest
	local limit = 12;
	if table.getn( Z254_Players( st , true ) ) < 2 then
		limit = 5;
	end
	Z254_SayAt( st , 626016 , player );
	CastSpellLv( st.boss , st.boss , 491748 , 0 );
	local web = Z254_Create( st , webs[ st.diff ] , ReadRoleValue( player , EM_RoleValue_X ) ,
		ReadRoleValue( player , EM_RoleValue_Z ) , limit + 3 );
	if web == nil then
		return;
	end
	SetModeEx( web , EM_SetModeType_Mark , true );
	SetModeEx( web , EM_SetModeType_Fight , true );
	SetModeEx( web , EM_SetModeType_Strikback , false );
	SetModeEx( web , EM_SetModeType_Searchenemy , false );
	SetModeEx( web , EM_SetModeType_Move , false );
	SetRoleCamp( web , "Monster" );
	AddToPartition( web , st.room );
	AddBuff( player , 626016 , 0 , limit + 2 );
	st.data.webs = st.data.webs or {};
	table.insert( st.data.webs , { web = web , player = player , dbid = st.seen[ player ] , t = st.t + limit } );
end

-- every second: webs that are gone, and the pools of Complete Toxicity
function Z254_B3_Tick( st )
	local rest = {};

	for _ , w in ipairs( st.data.webs or {} ) do
		if Z254_Alive( w.web ) == false or st.t >= w.t or Z254_PlayerAlive( w.player ) == false then
			Z254_Del( st , w.web );
			if CheckID( w.player ) == true and ReadRoleValue( w.player , EM_RoleValue_DBID ) == w.dbid then
				CancelBuff( w.player , 626016 );
			end
		else
			table.insert( rest , w );
		end
	end
	st.data.webs = rest;

	st.data.pools = st.data.pools or {};
	for _ , player in ipairs( Z254_Players( st , true ) ) do
		if CheckBuff( player , 626014 ) == true and table.getn( st.data.pools ) < 24 then
			local x , z = Z254_Inside( st , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
			local pool = Z254_Helper( st , 109830 , x , z , 20 );
			if pool ~= nil then
				table.insert( st.data.pools , { obj = pool , t = st.t + 12 , hit = st.t + 2 } );
			end
		end
	end
	rest = {};
	for _ , pool in ipairs( st.data.pools ) do
		if st.t >= pool.t or Z254_Exists( pool.obj ) == false then
			Z254_Del( st , pool.obj );
		else
			if st.t >= pool.hit then
				pool.hit = st.t + 2;
				SysCastSpellLv( pool.obj , pool.obj , 491758 , st.num.lv );
			end
			table.insert( rest , pool );
		end
	end
	st.data.pools = rest;
end

function Z254_B3_Wire( st )
	CastSpellLv( st.boss , st.boss , 491752 , 0 );
	for _ , player in ipairs( Z254_Pick( st , 1 , nil ) ) do
		Z254_SayAt( st , 626012 , player );
		AddBuff( player , 626012 , 0 , 10 );
	end
end

function Z254_B3_Toxic( st )
	local n = math.max( 1 , st.num.targets - 1 );

	CastSpellLv( st.boss , st.boss , 491757 , 0 );
	for _ , player in ipairs( Z254_Pick( st , n , Z254_Tank( st ) ) ) do
		Z254_SayAt( st , 626014 , player );
		AddBuff( player , 626014 , 0 , 10 );
	end
end

function Z254_B3_Overload( st )
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];

	if player == nil then
		return;
	end
	local dbid = st.seen[ player ];
	Z254_SayAt( st , 491751 , player );
	CastSpellLv( st.boss , st.boss , 491750 , 0 );
	Z254_After( st , 6 , function( s )
		if Z254_PlayerAlive( player ) == true and Z254_Here( s , player , dbid ) == true then
			SysCastSpellLv( player , player , 491751 , math.min( s.num.lv , 1 ) );
		end
	end );
end

-- vortex under the players: six quick hits, leave it at once
function Z254_B3_Vortex( st )
	Z254_SaySkill( st , 491754 );
	CastSpellLv( st.boss , st.boss , 491753 , 0 );
	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		Z254_GroundAt( st , 109830 , player , 3 , 491754 , 0 , function( s , obj )
			Z254_After( s , 4 , function( s2 ) Z254_Del( s2 , obj ); end );
		end );
	end
end

-- Poison Fog monsters: each one makes its surroundings poisonous every 8 seconds until it is dead (60 s at most)
function Z254_B3_Fog( st )
	Z254_SaySkill( st , 109834 );
	CastSpellLv( st.boss , st.boss , 491755 , 0 );
	for i = 1 , math.min( 3 , st.num.adds ) do
		local x , z = Z254_Point( st , 90 , 170 );
		local fog = Z254_Add( st , 109834 , x , z , 60 );
		if fog ~= nil then
			Z254_After( st , 4 , function( s ) Z254_B3_FogHit( s , fog ); end );
		end
	end
	if st.gate > 3 then
		Z254_Frenzy( st );
	end
end

function Z254_B3_FogHit( st , fog )
	if Z254_Alive( fog ) == false then
		return;
	end
	SysCastSpellLv( fog , fog , 491756 , 0 );
	Z254_After( st , 8 , function( s ) Z254_B3_FogHit( s , fog ); end );
end

function Z254_B3_Death( st )
	for _ , player in ipairs( Z254_Players( st , true ) ) do
		local hp = ReadRoleValue( player , EM_RoleValue_HP ) * 100 / math.max( 1 , ReadRoleValue( player , EM_RoleValue_MaxHP ) );
		if hp < 25 and CheckBuff( player , 626016 ) == true then
			Z254_Title( player , 530274 );
		end
	end
end

Z254_B3 = {
	text = "107008" , radius = 180 , buffs = { 626012 , 626013 , 626014 , 626016 } ,
	tick = Z254_B3_Tick , dead = Z254_B3_Death ,
	gates = { { 75 , Z254_B3_Fog } , { 50 , Z254_B3_Fog } , { 25 , Z254_B3_Fog } } ,
	skills = {
		{ first = 22 , every = 36 , f = Z254_B3_Overload } ,
		{ first = 6 , every = 26 , f = Z254_B3_Web } ,
		{ first = 14 , every = 30 , f = Z254_B3_Toxic } ,
		{ first = 10 , every = 16 , f = Z254_B3_Vortex } ,
		{ first = 30 , every = 28 , f = Z254_B3_Wire }
	}
};
