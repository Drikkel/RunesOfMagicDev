-- 2. Lady Timata ------------------------------------------------------------------------------
-- She calls her snakes in waves. Unstable Areas burst under the players. At 75 / 50 / 25 percent she becomes a snake:
-- who looks at her when the gaze comes takes half of the HP, who turns away does not.

-- the Unstable Area hits living players only
function z38_boss2_spaceObj_Check()
	return Z254_PlayerAlive( TargetID() );
end

-- gaze: only players who look at her (less than 90 degrees)
function z38_boss2_SnakeCharm_Check()
	local owner = OwnerID();
	local target = TargetID();

	if Z254_PlayerAlive( target ) == false then
		return false;
	end
	local dx = ReadRoleValue( owner , EM_RoleValue_X ) - ReadRoleValue( target , EM_RoleValue_X );
	local dz = ReadRoleValue( owner , EM_RoleValue_Z ) - ReadRoleValue( target , EM_RoleValue_Z );
	local turn = math.abs( math.fmod( CalDir( dx , dz ) - ReadRoleValue( target , EM_RoleValue_Dir ) , 360 ) );
	if turn > 180 then
		turn = 360 - turn;
	end
	return turn < 90;
end

function Z254_B2_Snakes( st )
	local list = {};

	for _ , snake in ipairs( st.data.snakes or {} ) do
		if Z254_Alive( snake ) == true then
			table.insert( list , snake );
		end
	end
	st.data.snakes = list;
	CastSpellLv( st.boss , st.boss , 491742 , 0 );
	for i = 1 , st.num.adds do
		if table.getn( list ) < st.num.most then
			local x , z = Z254_Point( st , 120 , 200 );
			local snake = Z254_Add( st , st.num.snakes[ math.fmod( i - 1 , 4 ) + 1 ] , x , z , 120 );
			if snake ~= nil then
				SetPlot( snake , "dead" , "Dor_Z254_boss2_107019_OnDead" , 0 );
				table.insert( list , snake );
			end
		end
	end
end

-- hard: every killed snake is a stack of Totally Sick on the players of the fight.
-- Plot and official reference may both call it: a snake counts once.
function Dor_Z254_boss2_107019_OnDead()
	local snake = OwnerID();
	local boss = Z254_Owner[ snake ];

	if boss == nil or Z254_State[ boss ] == nil then
		return true;
	end
	Z254_Owner[ snake ] = nil;
	local st = Z254_State[ boss ];
	if st.fight == true and st.diff == 1 then
		for _ , player in ipairs( Z254_Players( st , true ) ) do
			AddBuff( player , 626519 , 0 , -1 );
		end
	end
	return true;
end

function Z254_B2_Area( st )
	Z254_SaySkill( st , 109817 );
	CastSpellLv( st.boss , st.boss , 491741 , 0 );
	for _ , player in ipairs( Z254_Pick( st , st.num.targets , nil ) ) do
		Z254_GroundAt( st , 109817 , player , 4 , 491744 , st.num.lv );
	end
	for i = 1 , 2 do
		local x , z = Z254_Point( st , 20 , 200 );
		Z254_Ground( st , 109817 , x , z , 4 , 491744 , st.num.lv );
	end
end

function Z254_B2_Bite( st )
	local tank = Z254_Tank( st );

	if tank ~= nil then
		CastSpellLv( st.boss , tank , 491740 , st.num.lv );
	end
end

-- snake form for 20 seconds with two gazes
function Z254_B2_Form( st )
	st.busy = st.t + 20;
	AddBuff( st.boss , st.num.form , 0 , -1 );
	SysCastSpellLv( st.boss , st.boss , 491743 , st.num.lv );
	Z254_B2_Gaze( st );
	Z254_After( st , 10 , Z254_B2_Gaze );
	Z254_After( st , 19 , function( s )
		CancelBuff( s.boss , s.num.form );
		if s.gate > 3 then
			Z254_Frenzy( s );
		end
	end );
end

function Z254_B2_Gaze( st )
	Z254_Say( st , "Do not look at ["..st.org.."]! Turn away!" );
	Z254_After( st , 5 , function( s )
		SysCastSpellLv( s.boss , s.boss , 491745 , 0 );
	end );
end

function Z254_B2_Death( st )
	for _ , buff in ipairs( { 626411 , 626412 , 626413 } ) do
		if CheckBuff( st.boss , buff ) == true then
			CancelBuff( st.boss , buff );
		end
	end
end

Z254_B2 = {
	text = "107006" , radius = 320 , buffs = { 625950 , 626414 , 626415 , 626420 } ,
	dead = Z254_B2_Death ,
	gates = { { 75 , Z254_B2_Form } , { 50 , Z254_B2_Form } , { 25 , Z254_B2_Form } } ,
	skills = {
		{ first = 5 , every = 30 , f = Z254_B2_Snakes } ,
		{ first = 14 , every = 18 , f = Z254_B2_Area } ,
		{ first = 8 , every = 7 , f = Z254_B2_Bite }
	}
};
