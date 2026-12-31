-- 5. Zhargos' Experimental Body ---------------------------------------------------------------
-- Chaos Flux, Untread Path and Catastrophic Storm are places to leave. Relic Ghosts have to die within 30 seconds, or
-- his rage throws everybody down. Dark Barrier: other players have to click it away. He heals himself at 70 / 40.

-- speech when the first player comes near, once until the next life of the boss
function Z254_B5_Idle( st )
	if st.talk == true then
		return;
	end
	local list = SearchRangePlayer( st.boss , 300 );

	for _ , player in pairs( list ) do
		if Z254_PlayerAlive( player ) == true then
			st.talk = true;
			ScriptMessage( st.boss , player , 2 , "[LUA_107012_AI_OPENINGTALK]" , 0 );
			ScriptMessage( st.boss , player , 0 , "[LUA_107012_AI_OPENINGTALK]" , 0 );
		end
	end
end

function Z254_B5_Arrow( st )
	CastSpellLv( st.boss , st.boss , 490429 , 0 );
	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		SysCastSpellLv( st.boss , player , 490430 , st.num.lv );
	end
end

-- 5 seconds cast, then the places flare up three times
function Z254_B5_Chaos( st )
	st.busy = st.t + 6;
	Z254_Say( st , "[LUA_107012_AI_CHAOS]" );
	CastSpellLv( st.boss , st.boss , 490439 , 0 );
	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		Z254_GroundAt( st , 106993 , player , 5 , 490440 , 0 , Z254_B5_Flux );
	end
	local x , z = Z254_Point( st , 40 , 160 );
	Z254_Ground( st , 106993 , x , z , 5 , 490440 , 0 , Z254_B5_Flux );
end

function Z254_B5_Flux( st , flux )
	local x = ReadRoleValue( flux , EM_RoleValue_X );
	local z = ReadRoleValue( flux , EM_RoleValue_Z );
	local ring = Z254_Helper( st , 108322 , x , z , 9 );

	for i = 1 , 2 do
		local last = i == 2;
		Z254_After( st , i * 3 , function( s )
			if Z254_Exists( flux ) == true then
				SysCastSpellLv( flux , flux , 490440 , 0 );
			end
			if last == true then
				Z254_Del( s , flux );
				Z254_Del( s , ring );
			end
		end );
	end
end

function Z254_B5_Ghosts( st )
	local ghosts = {};

	Z254_Say( st , "[LUA_107012_AI_DESTROY]" );
	for i = 1 , math.max( 2 , st.num.adds - 1 ) do
		local x , z = Z254_Point( st , 80 , 170 );
		local ghost = Z254_Add( st , st.num.ghost , x , z , 90 );
		if ghost ~= nil then
			table.insert( ghosts , ghost );
		end
	end
	Z254_After( st , 26 , function( s )
		if Z254_Count( ghosts ) > 0 then
			Z254_Say( s , "[LUA_107012_AI_ANGRY]" );
		end
	end );
	Z254_After( st , 30 , function( s )
		if Z254_Count( ghosts ) > 0 then
			SysCastSpellLv( s.boss , s.boss , 492353 , 0 );
		end
	end );
end

-- a shadow follows the player for 8 seconds: every place he stood on hits two seconds later
function Z254_B5_Path( st )
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];

	if player == nil then
		return;
	end
	local dbid = st.seen[ player ];
	Z254_Say( st , "[LUA_107012_AI_PATH]" );
	ScriptMessage( st.boss , player , 1 , "[491340]!" , 0 );
	CastSpellLv( st.boss , st.boss , 491340 , 0 );
	for i = 1 , 8 do
		Z254_After( st , i , function( s )
			if Z254_PlayerAlive( player ) == true and Z254_Here( s , player , dbid ) == true then
				Z254_GroundAt( s , 106997 , player , 2 , 491342 , s.num.lv );
			end
		end );
	end
end

function Z254_B5_Storm( st )
	Z254_Say( st , "[LUA_107012_AI_STORM]" );
	for i = 1 , st.num.targets + 1 do
		local x , z = Z254_Point( st , 30 , 170 );
		local ring = Z254_Helper( st , 108322 , x , z , 15 );
		local storm = Z254_Helper( st , 106998 , x , z , 15 );
		for k = 1 , 5 do
			local last = k == 5;
			Z254_After( st , 2 + k * 2 , function( s )
				if Z254_Exists( storm ) == true then
					SysCastSpellLv( storm , storm , 490279 , 0 );
				end
				if last == true then
					Z254_Del( s , storm );
					Z254_Del( s , ring );
				end
			end );
		end
	end
end

function Z254_B5_Heal( st )
	st.busy = st.t + 6;
	Z254_SaySkill( st , 490320 );
	CastSpellLv( st.boss , st.boss , 490320 , 0 );
	Z254_After( st , 5 , function( s )
		local tank = Z254_Tank( s );
		Z254_Say( s , "[LUA_107012_AI_HPUP]" );
		SysCastSpellLv( s.boss , s.boss , 490322 , 0 );
		if tank ~= nil then
			SysCastSpellLv( s.boss , tank , 490321 , 0 );
		end
	end );
end

-- Dark Barrier ---------------------------------------------------------------------------------
-- needs three different helpers, or all others if the group is smaller. Nobody alone is locked. Open after 25 seconds.

function Z254_B5_Lock( st )
	local all = table.getn( Z254_Players( st , true ) );
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];

	if all < 2 or player == nil or st.data.lock ~= nil then
		return;
	end
	local cage = Z254_Create( st , 106999 , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) , 30 );
	if cage == nil then
		return;
	end
	Z254_Say( st , "[LUA_107012_AI_LOCK]" );
	CastSpellLv( st.boss , st.boss , 491447 , 0 );
	SetModeEx( cage , EM_SetModeType_Fight , false );
	SetModeEx( cage , EM_SetModeType_Strikback , false );
	SetModeEx( cage , EM_SetModeType_Searchenemy , false );
	SetModeEx( cage , EM_SetModeType_Move , false );
	SetModeEx( cage , EM_SetModeType_Mark , true );
	SetPlot( cage , "touch" , "Z254_B5_Click" , 60 );
	AddToPartition( cage , st.room );
	AddBuff( player , 500703 , 0 , 27 );
	st.data.lock = { cage = cage , player = player , dbid = st.seen[ player ] , need = math.min( 3 , all - 1 ) ,
		by = {} , n = 0 , t = st.t + 25 };
end

-- OwnerID = the player who clicks, TargetID = the barrier
function Z254_B5_Click()
	local player = OwnerID();
	local st = Z254_State[ Z254_Owner[ TargetID() ] or 0 ];
	local lock = nil;

	if st ~= nil then
		lock = st.data.lock;
	end
	if lock == nil or lock.cage ~= TargetID() or lock.n >= lock.need or Z254_PlayerAlive( player ) == false then
		return;
	end
	local text = "";
	if CheckBuff( player , 500703 ) == true then
		text = "[LUA_107012_AI_UNLOCKLOCKED]";
	elseif lock.by[ player ] == true then
		text = "[LUA_107012_AI_UNLOCKALREADY]";
	else
		lock.by[ player ] = true;
		lock.n = lock.n + 1;
		text = "[LUA_107012_AI_UNLOCKOK_"..math.max( 1 , 3 - ( lock.need - lock.n ) ).."]";
	end
	ScriptMessage( player , player , 1 , text , 0 );
	ScriptMessage( player , player , 0 , text , 0 );
end

function Z254_B5_Tick( st )
	local lock = st.data.lock;

	if lock == nil then
		return;
	end
	-- helpers may die or leave: never more than are there
	local others = table.getn( Z254_Players( st , true ) ) - 1;
	if lock.n >= math.min( lock.need , math.max( others , 0 ) ) or st.t >= lock.t or Z254_PlayerAlive( lock.player ) == false then
		st.data.lock = nil;
		Z254_Del( st , lock.cage );
		if CheckID( lock.player ) == true and ReadRoleValue( lock.player , EM_RoleValue_DBID ) == lock.dbid then
			CancelBuff( lock.player , 500703 );
		end
	end
end

-- end ------------------------------------------------------------------------------------------

function Z254_B5_Death( st )
	local x , z = Z254_Inside( st , st.x , st.z + 40 );
	local chest = CreateObj( st.num.chest , x , st.y , z , st.dir , 1 );

	st.talk = false;
	if chest ~= nil and chest > 0 then
		-- the official chest sets its own click function; not part of the cleaning, gone after 30 minutes
		SetModeEx( chest , EM_SetModeType_Revive , false );
		WriteRoleValue( chest , EM_RoleValue_LiveTime , 1800 );
		AddToPartition( chest , st.room );
	end
	for _ , player in ipairs( Z254_Players( st , false ) ) do
		Z254_Title( player , 530240 );
		if st.diff == 1 and CheckBuff( player , 626518 ) == true then
			Z254_Title( player , 530271 );
			CancelBuff( player , 626518 );
		end
		CallPlot( player , "Z254_B5_Ending" , player );
	end
end

function Z254_B5_Ending( player )
	for i = 1 , 3 do
		if CheckID( player ) == false then
			return;
		end
		ScriptMessage( player , player , 2 , "[LUA_107012_AI_ENDINGTALK_"..i.."]" , 0 );
		ScriptMessage( player , player , 0 , "[LUA_107012_AI_ENDINGTALK_"..i.."]" , 0 );
		Sleep( 40 );
	end
end

Z254_B5 = {
	text = "107012" , silent = true , radius = 180 , buffs = { 500700 , 500703 } ,
	tick = Z254_B5_Tick , idle = Z254_B5_Idle , dead = Z254_B5_Death ,
	gates = { { 70 , Z254_B5_Heal } , { 40 , Z254_B5_Heal } , { 20 , function( st ) Z254_Frenzy( st ); end } } ,
	skills = {
		{ first = 20 , every = 60 , f = Z254_B5_Ghosts } ,
		{ first = 34 , every = 50 , f = Z254_B5_Lock } ,
		{ first = 12 , every = 32 , f = Z254_B5_Chaos } ,
		{ first = 26 , every = 34 , f = Z254_B5_Path } ,
		{ first = 42 , every = 44 , f = Z254_B5_Storm } ,
		{ first = 5 , every = 8 , f = Z254_B5_Arrow }
	}
};
