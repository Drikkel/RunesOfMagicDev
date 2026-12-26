-- Mirror World IV (zones 224, 225, 226): Shreck, Moony, Vestin.
-- Needs Z221_MirrorWorld3.lua (fight frame, exit portals).
-- Official: names of the functions, NPCs, skills, buffs, checks, text SC_100324_MOBATTACK.
-- BEHAVIOUR GUESSED: when and how the skills are used (order, times, HP limits).

-- AutoPlot of Shreck and Vestin: they have no official begin script, so they watch themselves
function Z224_Watch( boss , start )
	while CheckID( boss ) == true do
		if Z221_Alive( boss ) == true and HateListCount( boss ) > 0 then
			-- does nothing while the fight is running
			start();
		end
		Sleep( 10 );
	end
end

-- 224 Shreck ------------------------------------------------------------------------------------
-- Stinger Clash (pushes away), Reverse Sting around him, Gravel Attack: small stones fall on marked
-- places. Big stones stay lying. Every 45 seconds the great stone storm (499882, deadly, 5 seconds
-- cast): only behind a big stone, as seen from him, one is safe. The stones break then.

function Z224_Shreck_Initial()
	Z224_Watch( OwnerID() , Z224_Shreck_Start );
end

function Z224_Shreck_Start()
	local st = Z221_Start( Z224_Shreck_Second );

	if st ~= nil then
		st.storm = 40;
	end
end

-- check of 500357 / 500358, falling stones: only players
function MirrorWorld_IV_1_Stone_Check()
	return Z221_PlayerAlive( TargetID() );
end

-- check of 500644, stone storm: only players that do not stand behind a big stone
function MirrorWorld_IV_1_Boss_SkillCheck()
	local boss = OwnerID();
	local target = TargetID();
	local st = Z221_Fights[ boss ];

	if Z221_PlayerAlive( target ) == false then
		return false;
	end
	if st ~= nil and Z224_Shreck_Hidden( st , target ) == true then
		return false;
	end
	return true;
end

-- close to a stone and the stone is nearer to the boss than the player
function Z224_Shreck_Hidden( st , player )
	local own = GetDistance( st.boss , player );

	for _ , o in ipairs( st.objs ) do
		if o.org == 112084 and CheckID( o.id ) == true and ReadRoleValue( o.id , EM_RoleValue_OrgID ) == 112084
			and GetDistance( o.id , player ) <= 50 and GetDistance( o.id , st.boss ) < own then
			return true;
		end
	end
	return false;
end

function Z224_Shreck_Second( st )
	local boss = st.boss;

	-- the storm is over: the stones break
	if st.stormend ~= nil then
		if st.time >= st.stormend then
			st.stormend = nil;
			for _ , o in ipairs( st.objs ) do
				if o.org == 112084 then
					Z221_Remove( o.id , 112084 );
				end
			end
		end
		return;
	end
	if Z221_Busy( st ) == true then
		return;
	end
	if st.time >= st.storm then
		-- there has to be a place to hide
		if Z221_Count( st , 112084 ) == 0 then
			Z224_Shreck_BigStone( st );
			st.storm = st.time + 5;
			return;
		end
		st.storm = st.time + 45;
		st.stormend = st.time + 7;
		Z221_Say( st , "A storm of stones! Hide behind a big boulder!" );
		Z221_Cast( st , boss , 499882 );
		return;
	end
	-- once at half life: he shakes the ground, everybody falls down
	if st.phase == 1 and Z221_Percent( boss ) <= 50 then
		st.phase = 2;
		Z221_Say( st , "[100313]: [500558]!" );
		Z221_Cast( st , boss , 499880 );
		return;
	end
	-- nothing big shortly before the storm
	if st.storm - st.time > 6 then
		if Z221_Due( st , "big" , 16 , 22 ) == true then
			Z221_Say( st , "[100313]: [112084]!" );
			Z221_Cast( st , boss , 851584 );
			Z224_Shreck_BigStone( st );
			return;
		elseif Z221_Due( st , "gravel" , 9 , 15 ) == true then
			local n = 3;
			if st.phase == 2 then
				n = 5;
			end
			Z221_Say( st , "[100313]: [851584]!" );
			Z221_Cast( st , boss , 851584 );
			local player = Z221_Pick( st );
			if player ~= nil then
				Z221_ZoneAt( st , player , 107071 , 626303 , 3 , 499559 , 1 , 1 );
				for i = 2 , n do
					local x , y , z = Z221_Around( player , 45 , i * 90 );
					Z221_Zone( st , 107071 , 626303 , x , y , z , 3 , 499559 , 1 , 1 );
				end
			end
			return;
		elseif Z221_Due( st , "sting" , 20 , 20 ) == true then
			Z221_Announce( st , boss , 490308 , 2 );
			return;
		end
	end
	if Z221_Due( st , "clash" , 5 , 8 ) == true then
		Z221_Cast( st , Z221_Target( st ) , 490307 );
	end
end

function Z224_Shreck_BigStone( st )
	local mark = Z221_ZoneAt( st , Z221_Pick( st ) , 107071 , 626303 , 3 , 499881 , 1 , 2 );

	if mark ~= nil then
		CallPlot( mark , "Z224_Shreck_StoneLies" , mark , st.boss );
	end
end

-- the big stone stays where it fell; at most three
function Z224_Shreck_StoneLies( mark , boss )
	Sleep( 31 );
	local st = Z221_Fights[ boss ];

	if st == nil or CheckID( mark ) == false or Z221_Count( st , 112084 ) >= 3 then
		return;
	end
	local x , y , z = Z221_Pos( mark );
	local stone = Z221_Create( st , 112084 , x , y , z , 120 , false );
	if stone ~= nil then
		SetModeEx( stone , EM_SetModeType_Obstruct , false );
	end
end

-- 225 Moony -------------------------------------------------------------------------------------
-- Bites open the armor. Phantom wolves come out of the moonlight; as long as one of them lives,
-- Moonshadow Frenzy (announced 6 seconds before) makes the whole pack strong for 10 seconds.

function MirrorWorld_IV_2_Boss_InitLua()
	Z221_Start( MirrorWorld_IV_2_Second , {} , { 500329 } );
end

function MirrorWorld_IV_2_Boss_Clear()
	Z221_EndAttack();
end

function MirrorWorld_IV_2_Boss_Dead()
	return YoYo_MirrorWorld_ShowExport( 2 );
end

function MirrorWorld_IV_2_Second( st )
	local boss = st.boss;
	local percent = Z221_Percent( boss );

	if st.frenzy ~= nil and st.time >= st.frenzy then
		if Z221_Count( st , 105095 ) == 0 then
			st.frenzy = nil;
		elseif Z221_Busy( st ) == false then
			st.frenzy = nil;
			Z221_Say( st , "[100322]: [500329]!" );
			Z221_Cast( st , boss , 499929 );
			return;
		end
	end
	if Z221_Busy( st ) == true then
		return;
	end
	-- the phantoms after the summoning spell
	if st.pack ~= nil then
		for i = 1 , st.pack do
			if Z221_Count( st , 105095 ) < 6 then
				Z221_AddFighter( st , 105095 , 90 , i * 360 / st.pack , 90 );
			end
		end
		st.pack = nil;
		return;
	end
	-- 60 and 30 percent: the pack comes at once
	if ( st.phase == 1 and percent <= 60 ) or ( st.phase == 2 and percent <= 30 ) then
		st.phase = st.phase + 1;
		st.pack = 3;
		st.due.wolves = st.time + 35;
		st.due.frenzy = st.time + 12;
		Z221_Cast( st , boss , 499928 );
	elseif Z221_Due( st , "wolves" , 10 , 35 ) == true then
		st.pack = 2;
		Z221_Cast( st , boss , 499928 );
	elseif st.frenzy == nil and Z221_Due( st , "frenzy" , 22 , 35 ) == true then
		if Z221_Count( st , 105095 ) > 0 then
			Z221_Say( st , "The phantom wolves call the moon. Kill them before [100322] goes mad!" );
			st.frenzy = st.time + 6;
		end
	elseif st.phase >= 2 and Z221_Due( st , "moon" , 8 , 14 ) == true then
		-- crescent moon in front of him
		Z221_Announce( st , boss , 490135 , 2 );
	elseif Z221_Due( st , "bite" , 3 , 4 ) == true then
		Z221_Cast( st , Z221_Target( st ) , 499927 );
	end
end

-- 226 Vestin ------------------------------------------------------------------------------------
-- He stands still in his gallery with six bound Punishers. At the beginning, at 70 and at 40 percent
-- he takes the Rune of Invincibility and lets two of them loose; the rune breaks when both are dead,
-- at the latest after 90 seconds. Without the rune he heals and strengthens himself and the others.

function Z224_Vestin_Initial()
	Z224_Watch( OwnerID() , Z224_Vestin_Start );
end

function Z224_Vestin_Start()
	local st = Z221_Start( Z224_Vestin_Second , {} , { 500367 , 501533 } );

	if st == nil then
		return;
	end
	st.phase = 0;
	st.bound = {};
	for i , org in ipairs( { 104073 , 104075 , 104074 , 104073 , 104074 , 104075 } ) do
		local x , y , z = Z221_Around( st.boss , 100 , i * 60 );
		local obj = Z221_Create( st , org , x , y , z , 3600 , false );
		if obj ~= nil then
			table.insert( st.bound , { id = obj , org = org } );
		end
	end
end

function Z224_Vestin_Second( st )
	local boss = st.boss;
	local percent = Z221_Percent( boss );

	if st.rune ~= nil then
		local left = 0;
		for _ , o in ipairs( st.loose ) do
			if Z221_Alive( o.id ) == true then
				left = left + 1;
			end
		end
		if left == 0 or st.time >= st.rune then
			st.rune = nil;
			LockHP( boss , 0 , "Z221_Nothing" );
			CancelBuff( boss , 500367 );
			st.due.heal = st.time + 20;
			return;
		end
		if Z221_Busy( st ) == false and Z221_Due( st , "boost" , 15 , 25 ) == true then
			Z221_Say( st , "[100324]: [501533]!" );
			Z221_Cast( st , boss , 491689 );
		end
		return;
	end

	if ( st.phase == 0 ) or ( st.phase == 1 and percent <= 70 ) or ( st.phase == 2 and percent <= 40 ) then
		st.phase = st.phase + 1;
		st.rune = st.time + 90;
		st.loose = {};
		MagicInterrupt( boss );
		AddBuff( boss , 500367 , 0 , 95 );
		-- "unable to deal damage directly": his life cannot go below the present value
		LockHP( boss , math.max( ReadRoleValue( boss , EM_RoleValue_HP ) , 1 ) , "Z221_Nothing" );
		Z221_Say( st , "[SC_100324_MOBATTACK]" );
		for i = 1 , 2 do
			local o = table.remove( st.bound , 1 );
			if o ~= nil and Z221_Alive( o.id ) == true then
				table.insert( st.loose , o );
				Z224_Vestin_Loose( st , o );
			end
		end
		return;
	end
	if Z221_Busy( st ) == true then
		return;
	end
	if Z221_Due( st , "heal" , 20 , 35 ) == true then
		-- the healing can be interrupted like every spell with a cast time
		Z221_Say( st , "[100324] is healing himself and his Punishers! Interrupt him!" );
		Z221_Cast( st , boss , 491688 );
	elseif Z221_Due( st , "boost" , 15 , 25 ) == true then
		Z221_Say( st , "[100324]: [501533]!" );
		Z221_Cast( st , boss , 491689 );
	end
end

function Z224_Vestin_Loose( st , o )
	SetModeEx( o.id , EM_SetModeType_Mark , true );
	SetModeEx( o.id , EM_SetModeType_ShowRoleHead , true );
	SetModeEx( o.id , EM_SetModeType_Fight , true );
	SetModeEx( o.id , EM_SetModeType_Strikback , true );
	SetModeEx( o.id , EM_SetModeType_Searchenemy , true );
	SetModeEx( o.id , EM_SetModeType_Move , true );
	local player = Z221_Pick( st );
	if player ~= nil then
		SetAttack( o.id , player );
	end
	CallPlot( o.id , "Z224_Vestin_Punisher" , o.id , o.org );
end

-- 104073 Giant Armored: less damage, throws. 104074 Chaos: knocks down, fear. 104075 Blades: cuts.
function Z224_Vestin_Punisher( obj , org )
	local time = 0;

	Sleep( 10 );
	if org == 104073 and Z221_Alive( obj ) == true then
		CastSpellLv( obj , obj , 491690 , 0 );
	end
	while Z221_Alive( obj ) == true do
		Sleep( 10 );
		time = time + 1;
		local target = ReadRoleValue( obj , EM_RoleValue_AttackTargetID );
		if Z221_PlayerAlive( target ) == true and ReadRoleValue( obj , EM_RoleValue_SpellMagicID ) <= 0 then
			if org == 104073 then
				if math.fmod( time , 5 ) == 0 then
					CastSpellLv( obj , target , 491691 , 0 );
				end
			elseif org == 104074 then
				if math.fmod( time , 22 ) == 0 then
					CastSpellLv( obj , obj , 491693 , 0 );
				elseif math.fmod( time , 12 ) == 0 then
					CastSpellLv( obj , obj , 491692 , 0 );
				end
			elseif math.fmod( time , 14 ) == 0 then
				CastSpellLv( obj , obj , 491695 , 0 );
			elseif math.fmod( time , 5 ) == 0 then
				CastSpellLv( obj , target , 491694 , 0 );
			end
		end
	end
end
