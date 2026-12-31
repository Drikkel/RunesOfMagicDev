-- 1. Czerkonis --------------------------------------------------------------------------------
-- Telekinesis drops rocks that stay. Who stands beside a rock is not thrown down by the Ground Tremor, but the tremor
-- breaks the rocks and every one of them bursts two seconds later. The wolftooth staff destroys rocks as well.

-- official check of Fallen, Rock Strike and Aftershock: living players only; Fallen of the tremor not beside a rock
function z38_boss1_rockObj_Down_Check()
	local owner = OwnerID();
	local target = TargetID();

	if Z254_PlayerAlive( target ) == false then
		return false;
	end
	local st = Z254_State[ owner ];
	if st ~= nil and st.data.shelter ~= nil then
		for _ , rock in ipairs( st.data.shelter ) do
			if Z254_Exists( rock ) == true and Z254_Between( target , rock ) <= 45 then
				return false;
			end
		end
	end
	return true;
end

-- the rocks that still stand
function Z254_B1_Rocks( st )
	local list = {};

	for _ , rock in ipairs( st.data.rocks or {} ) do
		if Z254_Exists( rock ) == true then
			table.insert( list , rock );
		end
	end
	st.data.rocks = list;
	return list;
end

function Z254_B1_Punch( st )
	local tank = Z254_Tank( st );

	if tank ~= nil then
		CastSpellLv( st.boss , tank , 852309 , st.num.lv );
	end
end

function Z254_B1_Fist( st )
	Z254_SaySkill( st , 852310 );
	CastSpellLv( st.boss , st.boss , 852310 , 0 );
	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		Z254_GroundAt( st , 109808 , player , 3 , 852315 , st.num.lv );
	end
end

-- rocks fall on players and into the room; at most six stand
function Z254_B1_Rock( st )
	Z254_SaySkill( st , 852311 );
	CastSpellLv( st.boss , st.boss , 852311 , 0 );
	local rocks = Z254_B1_Rocks( st );
	local places = {};

	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		table.insert( places , { ReadRoleValue( player , EM_RoleValue_X ) , ReadRoleValue( player , EM_RoleValue_Z ) } );
	end
	while table.getn( places ) < 3 do
		local x , z = Z254_Point( st , 80 , 180 );
		table.insert( places , { x , z } );
	end
	for _ , place in ipairs( places ) do
		Z254_B1_Drop( st , place[ 1 ] , place[ 2 ] );
	end
	while table.getn( rocks ) > 3 do
		Z254_Del( st , table.remove( rocks , 1 ) );
	end
end

function Z254_B1_Drop( st , x , z )
	x , z = Z254_Inside( st , x , z );
	local ring = Z254_Helper( st , 108322 , x , z , 6 );

	Z254_After( st , 3 , function( s )
		Z254_Del( s , ring );
		local rock = Z254_Helper( s , 109809 , x , z , 120 );
		if rock ~= nil then
			SysCastSpellLv( rock , rock , 852316 , s.num.lv );
			s.data.rocks = s.data.rocks or {};
			table.insert( s.data.rocks , rock );
		end
	end );
end

-- the staff hits one player hard and breaks the rocks close to the place
function Z254_B1_Staff( st )
	local player = Z254_Pick( st , 1 , Z254_Tank( st ) )[ 1 ];

	if player == nil then
		return;
	end
	Z254_SayAt( st , 852314 , player );
	CastSpellLv( st.boss , st.boss , 852314 , 0 );
	Z254_GroundAt( st , 109807 , player , 4 , 852322 , 0 , function( s , staff )
		for _ , rock in ipairs( Z254_B1_Rocks( s ) ) do
			if Z254_Between( rock , staff ) <= 60 then
				Z254_B1_Break( s , rock );
			end
		end
		Z254_After( s , 2 , function( s2 ) Z254_Del( s2 , staff ); end );
	end );
end

-- a breaking rock: small hit around it at once, two seconds later the Aftershock
function Z254_B1_Break( st , rock )
	local x = ReadRoleValue( rock , EM_RoleValue_X );
	local z = ReadRoleValue( rock , EM_RoleValue_Z );

	SysCastSpellLv( rock , rock , 852318 , st.num.lv );
	Z254_After( st , 1 , function( s ) Z254_Del( s , rock ); end );
	Z254_Ground( st , 109810 , x , z , 2 , 852320 , 0 );
end

function Z254_B1_Shock( st )
	Z254_SaySkill( st , 852312 );
	CastSpellLv( st.boss , st.boss , 852312 , 0 );
	Z254_After( st , 3 , function( s )
		SysCastSpellLv( s.boss , s.boss , 852317 , s.num.lv );
	end );
end

function Z254_B1_Tremor( st )
	-- never without a chance: rocks first, if none stands
	if table.getn( Z254_B1_Rocks( st ) ) == 0 then
		Z254_B1_Rock( st );
		st.busy = st.t + 12;
		Z254_After( st , 5 , Z254_B1_TremorCast );
	else
		st.busy = st.t + 8;
		Z254_B1_TremorCast( st );
	end
end

function Z254_B1_TremorCast( st )
	Z254_SaySkill( st , 852313 );
	Z254_Say( st , "Stand beside a rock and leave it at once when it breaks!" );
	CastSpellLv( st.boss , st.boss , 852313 , 0 );
	Z254_After( st , 5 , function( s )
		s.data.shelter = Z254_B1_Rocks( s );
		SysCastSpellLv( s.boss , s.boss , 852319 , 0 );
		Z254_After( s , 1 , function( s2 )
			s2.data.shelter = nil;
			for _ , rock in ipairs( Z254_B1_Rocks( s2 ) ) do
				Z254_B1_Break( s2 , rock );
			end
			s2.data.rocks = {};
		end );
	end );
end

function Z254_B1_Death( st )
	local stacks = Z254_Stack( st.boss , 625963 );

	for _ , player in ipairs( Z254_Players( st , false ) ) do
		if math.max( stacks , Z254_Stack( player , 625963 ) ) >= 7 then
			Z254_Title( player , 530272 );
		end
		-- Lightning Round: the time for the title of the last boss, hard only
		if st.diff == 1 then
			AddBuff( player , 626518 , 0 , -1 );
		end
	end
end

Z254_B1 = {
	text = "107004" , radius = 220 , buffs = { 625963 , 626410 } ,
	dead = Z254_B1_Death ,
	gates = { { 70 , Z254_B1_Tremor } , { 45 , Z254_B1_Tremor } , { 25 , function( st ) Z254_Frenzy( st ); end } } ,
	skills = {
		{ first = 40 , every = 50 , f = Z254_B1_Tremor } ,
		{ first = 14 , every = 35 , f = Z254_B1_Rock } ,
		{ first = 28 , every = 32 , f = Z254_B1_Staff } ,
		{ first = 8 , every = 20 , f = Z254_B1_Fist } ,
		{ first = 20 , every = 25 , f = Z254_B1_Shock } ,
		{ first = 4 , every = 6 , f = Z254_B1_Punch }
	}
};
