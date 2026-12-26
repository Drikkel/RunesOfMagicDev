-- 4. Nekdar -----------------------------------------------------------------------------------
-- He changes his weapon every 30 seconds: sword (bleeding, blades that split up), hammer (pulls everybody to him, run out
-- of the circle before the blow), polearm (stab that jumps to players nearby, charge with demon shadows).
-- Magic Knight Shield: up to 100 stacks of defence, one less with every hit.

-- the hidden marker buff given by a hit: the same skill hits a player only once a second
function z38_boss4_checkInvalid( buff )
	local target = TargetID();

	if Z254_PlayerAlive( target ) == false then
		return false;
	end
	return CheckBuff( target , buff ) == false;
end

-- called after the effect, so the marker can be given here
function z38_boss4_giveInvalid( buff )
	local target = TargetID();

	if Z254_PlayerAlive( target ) == true then
		AddBuff( target , buff , 0 , 1 );
	end
end

-- Soul Stab only hits living players, each hit feeds the shield
function z38_boss4_skill_soulStab_check()
	return Z254_PlayerAlive( TargetID() );
end

function z38_boss4_skill_soulStab()
	local boss = Z254_Owner[ OwnerID() ] or OwnerID();
	local st = Z254_State[ boss ];

	if st ~= nil and st.fight == true then
		st.data.fed = ( st.data.fed or 0 ) + 1;
	end
end

-- Combo Stab: from the first target to up to two (easy: one) other players close to it
function z38_boss4_skill_stab_chain()
	local st = Z254_State[ OwnerID() ];

	if st ~= nil and st.fight == true and st.data.stab == nil then
		st.data.stab = TargetID();
	end
end

function Z254_B4_Shield( st , n )
	local stacks = math.min( 100 , Z254_Stack( st.boss , 500706 ) + n );

	if CheckBuff( st.boss , 500706 ) == true then
		CancelBuff( st.boss , 500706 );
	end
	-- power 0 = one stack
	AddBuff( st.boss , 500706 , stacks - 1 , -1 );
end

function Z254_B4_Tick( st )
	local d = st.data;

	-- the parts of the official functions that must not run inside the spell calculation
	if d.fed ~= nil then
		Z254_B4_Shield( st , d.fed * 10 );
		d.fed = nil;
	end
	if d.stab ~= nil then
		local first = d.stab;
		d.stab = nil;
		if Z254_PlayerAlive( first ) == true then
			local n = 0;
			for _ , player in ipairs( Z254_Pick( st , 12 , first ) ) do
				if player ~= first and n < math.min( 2 , st.num.targets ) and Z254_Between( first , player ) <= 60 then
					n = n + 1;
					SysCastSpellLv( st.boss , player , 491286 , st.num.lv );
				end
			end
		end
	end

	if d.change == nil or ( st.t >= d.change and st.t >= st.busy ) then
		d.weapon = math.fmod( d.weapon or 0 , 3 ) + 1;
		d.change = st.t + 30;
		d.special = st.t + 8;
		st.busy = st.t + 2;
		Z254_Say( st , "[LUA_107005_AI_WEAPON_"..d.weapon.."]" );
	elseif st.t >= d.special and st.t >= st.busy then
		d.special = st.t + 14;
		if d.weapon == 1 then
			Z254_B4_Blades( st );
		elseif d.weapon == 2 then
			Z254_B4_Pull( st );
		else
			Z254_B4_Charge( st );
		end
	end
end

function Z254_B4_Hit( st )
	local tank = Z254_Tank( st );

	if tank == nil then
		return;
	end
	if st.data.weapon == 1 then
		st.data.arc = ( st.data.arc or 0 ) + 1;
		if math.fmod( st.data.arc , 3 ) == 0 then
			Z254_SaySkill( st , 490453 );
			CastSpellLv( st.boss , st.boss , 490453 , st.num.lv );
		else
			CastSpellLv( st.boss , tank , 490452 , st.num.lv );
		end
	elseif st.data.weapon == 3 then
		st.data.stab = nil;
		CastSpellLv( st.boss , tank , 491285 , st.num.lv );
	end
end

-- a powerful blade at every chosen player, it splits into two normal ones and these into two weak ones
function Z254_B4_Blades( st )
	st.busy = st.t + 4;
	Z254_Say( st , "[LUA_107005_AI_FLYEDGE]" );
	CastSpellLv( st.boss , st.boss , 490455 , 0 );
	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		Z254_GroundAt( st , 107009 , player , 3 , 490456 , st.num.lv , function( s , blade )
			Z254_B4_Split( s , blade , 107010 , 490458 , 70 , true );
		end );
	end
end

function Z254_B4_Split( st , blade , org , skill , range , again )
	local x = ReadRoleValue( blade , EM_RoleValue_X );
	local z = ReadRoleValue( blade , EM_RoleValue_Z );
	local angle = DW_Rand( 360 );

	Z254_Del( st , blade );
	for i = 0 , 1 do
		local a = math.rad( angle + i * 180 );
		local func = nil;
		if again == true then
			func = function( s , part ) Z254_B4_Split( s , part , 107011 , 490459 , 45 , false ); end;
		end
		Z254_Ground( st , org , x + math.cos( a ) * range , z + math.sin( a ) * range , 2 , skill , st.num.lv , func );
	end
end

function Z254_B4_Pull( st )
	local boss = st.boss;
	local x = ReadRoleValue( boss , EM_RoleValue_X );
	local z = ReadRoleValue( boss , EM_RoleValue_Z );

	st.busy = st.t + 7;
	Z254_Say( st , "[LUA_107005_AI_PULL]" );
	CastSpellLv( boss , boss , 491161 , 0 );
	for i , player in ipairs( Z254_Players( st , true ) ) do
		local a = math.rad( i * 50 );
		SetPos( player , x + math.cos( a ) * 25 , ReadRoleValue( boss , EM_RoleValue_Y ) , z + math.sin( a ) * 25 ,
			ReadRoleValue( player , EM_RoleValue_Dir ) );
	end
	SetModeEx( boss , EM_SetModeType_Move , false );
	Z254_Helper( st , 108322 , x , z , 6 );
	Z254_After( st , 2 , function( s )
		-- cast time 2 seconds, deadly within 100
		Z254_SaySkill( s , 491162 );
		CastSpellLv( s.boss , s.boss , 491162 , 0 );
	end );
	Z254_After( st , 5 , function( s ) SetModeEx( s.boss , EM_SetModeType_Move , true ); end );
end

-- the way of the charge: three demon shadows between him and the target, then he stands there
function Z254_B4_Charge( st )
	local boss = st.boss;
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];

	if player == nil then
		return;
	end
	st.busy = st.t + 7;
	Z254_Say( st , "[LUA_107005_AI_CHARGE]" );
	CastSpellLv( boss , boss , 491149 , 0 );
	SetModeEx( boss , EM_SetModeType_Move , false );
	local bx = ReadRoleValue( boss , EM_RoleValue_X );
	local bz = ReadRoleValue( boss , EM_RoleValue_Z );
	local px , pz = Z254_Inside( st , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
	local last = nil;
	for i = 1 , 3 do
		last = Z254_Ground( st , 107014 , bx + ( px - bx ) * i / 3 , bz + ( pz - bz ) * i / 3 , 3 , 491293 , st.num.lv , Z254_B4_Shadow );
	end
	Z254_After( st , 3 , function( s )
		if Z254_Exists( last ) == true then
			SetPos( s.boss , ReadRoleValue( last , EM_RoleValue_X ) , ReadRoleValue( last , EM_RoleValue_Y ) ,
				ReadRoleValue( last , EM_RoleValue_Z ) , ReadRoleValue( s.boss , EM_RoleValue_Dir ) );
		end
		SetModeEx( s.boss , EM_SetModeType_Move , true );
	end );
end

-- the shadow stays for a moment with Shadow Corrosion
function Z254_B4_Shadow( st , shadow )
	for i = 1 , 2 do
		local last = i == 2;
		Z254_After( st , i * 2 , function( s )
			if Z254_Exists( shadow ) == true then
				SysCastSpellLv( shadow , shadow , 491294 , 0 );
			end
			if last == true then
				Z254_Del( s , shadow );
			end
		end );
	end
end

function Z254_B4_Knight( st )
	Z254_Say( st , "[LUA_107005_AI_SHIELD]" );
	CastSpellLv( st.boss , st.boss , 493024 , 0 );
	Z254_After( st , 1 , function( s ) Z254_B4_Shield( s , s.num.shield ); end );
end

-- the Soulstealer comes to a player: who is still within 60 after 4 seconds is hit and feeds the shield
function Z254_B4_Soul( st )
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];

	if player == nil then
		return;
	end
	Z254_SayAt( st , 493077 , player );
	local x , z = Z254_Inside( st , ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) );
	local ring = Z254_Helper( st , 108322 , x , z , 8 );
	local soul = Z254_Helper( st , 107035 , x , z , 10 );
	Z254_After( st , 4 , function( s )
		Z254_Del( s , ring );
		if Z254_Exists( soul ) == true then
			for _ , p in ipairs( Z254_Players( s , true ) ) do
				if Z254_Between( soul , p ) <= 60 then
					SysCastSpellLv( soul , p , 493077 , s.num.lv );
				end
			end
		end
	end );
	Z254_After( st , 6 , function( s ) Z254_Del( s , soul ); end );
end

function Z254_B4_Death( st )
	local stacks = Z254_Stack( st.boss , 500706 );

	SetModeEx( st.boss , EM_SetModeType_Move , true );
	for _ , player in ipairs( Z254_Players( st , false ) ) do
		Z254_Title( player , 530239 );
		if stacks > 90 then
			Z254_Title( player , 530277 );
		end
	end
end

Z254_B4 = {
	text = "107005" , radius = 320 , buffs = { 500709 , 500728 , 500748 , 500749 , 500772 , 500774 } ,
	tick = Z254_B4_Tick , dead = Z254_B4_Death ,
	gates = { { 70 , Z254_B4_Knight } , { 40 , Z254_B4_Knight } , { 20 , function( st ) Z254_Frenzy( st ); end } } ,
	skills = {
		{ first = 25 , every = 45 , f = Z254_B4_Knight } ,
		{ first = 18 , every = 26 , f = Z254_B4_Soul } ,
		{ first = 4 , every = 5 , f = Z254_B4_Hit }
	}
};
