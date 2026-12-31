-- Sun Temple of Eternal Sleep: way in (zone 36, Enoch) and way out (zones 184 hard, 185 normal, 186 easy).
-- Same names and calls as the official dungeons of zones 23 - 33 (ZONE_<zone>_BOSS_IN_1 ...). The official script and
-- its coordinates are not public; the places come from the two temple gates in the maps and from the zone data.

Z36_SunTempleLast = Z36_SunTempleLast or {};

-- a door has two triggers (collision and range): only the first one within 5 s counts
function Z36_SunTempleOnce( player )
	local now = GetTickCount();
	local last = Z36_SunTempleLast[ player ];
	if last ~= nil and now >= last and now - last < 5000 then
		return false;
	end
	Z36_SunTempleLast[ player ] = now;
	return true;
end

function ZONE_36_BOSS_IN_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_36_BOSS_IN_2" , 1 );
	SetPlot( OwnerID() , "range" , "ZONE_36_BOSS_IN_2" , 60 );
end

function ZONE_36_BOSS_IN_2()	-- order: hard, normal, easy, X, Y, Z, Dir
	if Z36_SunTempleOnce( OwnerID() ) == true then
		All_ZONE_BOSS_IN123( 184 , 185 , 186 , -149 , 613 , -3570 , 270 );
	end
end

function ZONE_36_BOSS_OUT_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_36_BOSS_OUT_2" , 0 );
	SetPlot( OwnerID() , "range" , "ZONE_36_BOSS_OUT_2" , 60 );
end

function ZONE_36_BOSS_OUT_2()	-- the place in front of the temple gate
	local player = OwnerID();
	if Z36_SunTempleOnce( player ) == true then
		if ChangeZone( player , 36 , 0 , -885 , 333 , -2781 , 210 ) ~= true then
			ScriptMessage( player , player , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
		end
	end
end
