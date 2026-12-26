-- Mirror World V (zones 227, 228, 229): Tatuin, Ardes, Garsit.
-- Needs Z221_MirrorWorld3.lua (fight frame, exit portals).
-- Official: names of the functions, NPCs, skills, buffs, checks.
-- BEHAVIOUR GUESSED: when and how the skills are used (order, times, HP limits).

-- 227 Tatuin ------------------------------------------------------------------------------------
-- Tidal Explosions break out of the ground under the players (3 seconds warning). He retreats into his
-- shell (Solid: slow, almost no damage from players); a Tidal Explosion that hits him breaks the
-- shell, otherwise it opens after 30 seconds. Below 30 percent two explosions at a time.

function MirrorWorld_V_1_Boss_InitLua()
	Z221_Start( Z227_Tatuin_Second , {} , { 500901 } );
end

function MirrorWorld_V_1_Boss_Clear()
	Z221_EndAttack();
end

function MirrorWorld_V_1_Boss_Dead()
	return YoYo_MirrorWorld_ShowExport( 1 );
end

function Z227_Tatuin_Second( st )
	local boss = st.boss;
	local percent = Z221_Percent( boss );
	local every = 14;
	local shell = CheckBuff( boss , 500901 );

	if st.shell == true and shell == false then
		st.shell = false;
		st.due.shell = st.time + 30;
	end
	if st.shell ~= true and Z221_Due( st , "shell" , 20 , 60 ) == true then
		st.shell = true;
		AddBuff( boss , 500901 , 0 , 30 );
		Z221_Say( st , "[107437] hides in his shell. Lure him into a Tidal Explosion!" );
		st.due.tide = st.time + 2;
		return;
	end
	if st.shell == true then
		every = 6;
	elseif percent <= 30 then
		every = 9;
	end
	if Z221_Due( st , "tide" , 7 , every ) == true then
		Z221_Say( st , "[107437]: [494547]!" );
		Z227_Tatuin_Tide( st , Z221_Target( st ) );
		if percent <= 30 then
			local target = Z221_Target( st );
			if target ~= nil then
				local x , y , z = Z221_Around( target , 80 , DW_Rand( 360 ) );
				local obj = Z221_Zone( st , 100644 , 509896 , x , y , z , 3 , 494547 , 1 , 2 );
				if obj ~= nil then
					CallPlot( obj , "Z227_Tatuin_Break" , obj , boss );
				end
			end
		end
	end
	-- below 60 percent a chain of three explosions follows the farthest player
	if percent <= 60 and st.shell ~= true and Z221_Due( st , "chain" , 5 , 32 ) == true then
		st.chain = 3;
	end
	if st.chain ~= nil and math.fmod( st.time , 2 ) == 0 then
		st.chain = st.chain - 1;
		Z227_Tatuin_Tide( st , Z221_Farthest( st ) );
		if st.chain <= 0 then
			st.chain = nil;
		end
	end
end

function Z227_Tatuin_Tide( st , player )
	local obj = Z221_ZoneAt( st , player , 100644 , 509896 , 3 , 494547 , 1 , 2 );

	if obj ~= nil then
		CallPlot( obj , "Z227_Tatuin_Break" , obj , st.boss );
	end
end

-- at the moment of the explosion: the boss within 60 loses his shell
function Z227_Tatuin_Break( obj , boss )
	Sleep( 31 );
	if CheckID( obj ) == true and Z221_Alive( boss ) == true and CheckBuff( boss , 500901 ) == true
		and GetDistance( obj , boss ) <= 60 then
		CancelBuff( boss , 500901 );
	end
end

-- 228 Ardes -------------------------------------------------------------------------------------
-- Rage Attack and the hits of the Rampant Ents stack Root Snare; the 20th level holds the player for 10
-- seconds. Forest Orbs hurt around them. Everlasting Life heals all Ents every 3 seconds, so kill the
-- summoned ones quickly. At 50 and 25 percent a ring of orbs and three Ents.

function MirrorWorld_V_2_Boss_InitLua()
	local st = Z221_Start( Z227_Ardes_Second , { 626002 , 626003 } , { 625998 } );

	if st ~= nil then
		AddBuff( st.boss , 625998 , 0 , -1 );
	end
end

function MirrorWorld_V_2_Boss_Clear()
	Z221_EndAttack();
end

function MirrorWorld_V_2_Boss_Dead()
	return YoYo_MirrorWorld_ShowExport( 2 );
end

-- after each level of 626002 (power 0 = level 1): must not sleep or change buffs here
function MirrorWorld_V_2_FixedCheck( result )
	local target = TargetID();

	if Z221_PlayerAlive( target ) == false then
		return true;
	end
	for i = 0 , BuffCount( target ) - 1 do
		if BuffInfo( target , i , EM_BuffInfoType_BuffID ) == 626002 then
			if BuffInfo( target , i , EM_BuffInfoType_Power ) >= 19 then
				CallPlot( target , "Z227_Ardes_Hold" , target );
			end
			break;
		end
	end
	return true;
end

function Z227_Ardes_Hold( player )
	Sleep( 1 );
	if Z221_PlayerAlive( player ) == true and CheckBuff( player , 626002 ) == true then
		CancelBuff( player , 626002 );
		AddBuff( player , 626003 , 0 , 10 );
	end
end

function Z227_Ardes_Second( st )
	local boss = st.boss;
	local percent = Z221_Percent( boss );

	if Z221_Busy( st ) == true then
		return;
	end
	if st.orb ~= nil then
		-- the orbs after the spell
		local n = st.orb;
		st.orb = nil;
		if n == 1 then
			Z221_ZoneAt( st , Z221_Pick( st ) , 100878 , 626005 , 2 , 852021 , 10 , 2 );
		else
			for i = 1 , n do
				local x , y , z = Z221_Around( boss , 110 , i * 360 / n );
				Z221_Zone( st , 100878 , 626005 , x , y , z , 2 , 852021 , 10 , 2 );
			end
		end
		return;
	end
	if st.ents ~= nil then
		for i = 1 , st.ents do
			if Z221_Count( st , 100879 ) < 4 then
				local ent = Z221_AddFighter( st , 100879 , 120 , DW_Rand( 360 ) , 90 );
				if ent ~= nil then
					AddBuff( ent , 626000 , 0 , -1 );
				end
			end
		end
		st.ents = nil;
		return;
	end
	if ( st.phase == 1 and percent <= 50 ) or ( st.phase == 2 and percent <= 25 ) then
		st.phase = st.phase + 1;
		st.orb = 5;
		st.ents = 3;
		st.due.ents = st.time + 40;
		Z221_Say( st , "[104425]: [852020]! [852022]!" );
		Z221_Cast( st , boss , 852020 );
	elseif Z221_Due( st , "ents" , 14 , 40 ) == true then
		st.ents = 2;
		Z221_Say( st , "[104425] calls Rampant Ents. Kill them before he heals them!" );
		Z221_Cast( st , boss , 852022 );
	elseif Z221_Due( st , "orb" , 7 , 13 ) == true then
		st.orb = 1;
		Z221_Say( st , "[104425]: [852020]!" );
		Z221_Cast( st , boss , 852020 );
	elseif Z221_Due( st , "rage" , 3 , 3 ) == true then
		Z221_Cast( st , Z221_Target( st ) , 852019 );
	end
end

-- 229 Garsit ------------------------------------------------------------------------------------
-- A Torn Soul appears under a player and breaks open 4 seconds later: damage and Erosion for players, 40
-- percent of the life of every Deep Sea Nightmare close to it. The Nightmares frighten all around them:
-- lure them onto the Torn Souls or into the Torn Soul Slash around the captain.

function MirrorWorld_V_3_Boss_InitLua()
	Z221_Start( Z227_Garsit_Second , { 500888 } );
end

function MirrorWorld_V_3_Boss_Clear()
	Z221_EndAttack();
end

function MirrorWorld_V_3_Boss_Dead()
	return YoYo_MirrorWorld_ShowExport( 3 );
end

-- check of 500885 / 500886 / 500888: players only
function MirrorWorld_V_3_CheckPlayer()
	return Z221_PlayerAlive( TargetID() );
end

-- check of 500887: the summoned Nightmares only
function MirrorWorld_V_3_CheckMobs()
	local target = TargetID();

	return Z221_Alive( target ) == true and ReadRoleValue( target , EM_RoleValue_OrgID ) == 103020;
end

function Z227_Garsit_Second( st )
	local boss = st.boss;
	local percent = Z221_Percent( boss );

	if Z221_Busy( st ) == true then
		return;
	end
	if st.souls ~= nil then
		local player = Z221_Pick( st );
		if player ~= nil then
			Z221_ZoneAt( st , player , 102123 , 626303 , 4 , 499919 , 1 , 1 );
			for i = 2 , st.souls do
				local x , y , z = Z221_Around( player , 70 , i * 120 );
				Z221_Zone( st , 102123 , 626303 , x , y , z , 4 , 499919 , 1 , 1 );
			end
		end
		st.souls = nil;
		return;
	end
	if st.mares ~= nil then
		for i = 1 , st.mares do
			if Z221_Count( st , 103020 ) < 4 then
				Z221_AddFighter( st , 103020 , 110 , DW_Rand( 360 ) , 120 );
			end
		end
		st.mares = nil;
		return;
	end
	if ( st.phase == 1 and percent <= 60 ) or ( st.phase == 2 and percent <= 30 ) then
		-- 60 and 30 percent: three Nightmares at once
		st.phase = st.phase + 1;
		st.mares = 3;
		st.due.mares = st.time + 45;
		Z221_Say( st , "[104378]: [499921]!" );
		Z221_Cast( st , boss , 499921 );
	elseif Z221_Due( st , "mares" , 10 , 45 ) == true then
		st.mares = 2;
		Z221_Say( st , "Deep Sea Nightmares rise. Lure them onto the Torn Souls!" );
		Z221_Cast( st , boss , 499921 );
	elseif Z221_Due( st , "slash" , 16 , 16 ) == true then
		Z221_Announce( st , boss , 499920 , 2 );
	elseif Z221_Due( st , "soul" , 5 , 11 ) == true then
		st.souls = 1;
		if percent <= 30 then
			st.souls = 3;
		end
		Z221_Say( st , "[104378]: [499918]!" );
		Z221_Cast( st , boss , 499918 );
	end
end
