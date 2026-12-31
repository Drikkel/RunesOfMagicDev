-- New Pantheon: way in (zone 38, Chassizz) and way out (zones 254 hard, 255 normal, 256 easy), and the way out of the
-- Entity Chamber (zone 257).
-- Same names and calls as the official dungeons of zones 23 - 33 (ZONE_<zone>_BOSS_IN_1 ...). The official script and
-- its coordinates are not public. The arrival points outside are the tombstone points of the official zone data.

Z254_DoorLast = Z254_DoorLast or {};

-- a door has two triggers (collision and range): only the first one within 5 seconds counts
function Z254_DoorOnce( player )
	local now = GetTickCount();
	local last = Z254_DoorLast[ player ];

	if last ~= nil and now >= last and now - last < 5000 then
		return false;
	end
	Z254_DoorLast[ player ] = now;
	return true;
end

function Z254_DoorOut( player , zone , x , y , z , dir )
	if Z254_DoorOnce( player ) == true and ChangeZone( player , zone , 0 , x , y , z , dir ) ~= true then
		ScriptMessage( player , player , 0 , "[WARRING_ZONE_NOT_OPEN]" , 0 );
	end
end

function ZONE_38_BOSS_IN_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_38_BOSS_IN_2" , 1 );
	SetPlot( OwnerID() , "range" , "ZONE_38_BOSS_IN_2" , 70 );
end

function ZONE_38_BOSS_IN_2()	-- hard , normal , easy , X , Y , Z , Dir
	if Z254_DoorOnce( OwnerID() ) == true then
		All_ZONE_BOSS_IN123( 254 , 255 , 256 , -5560 , 2452 , 1740 , 270 );
	end
end

function ZONE_38_BOSS_OUT_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_38_BOSS_OUT_2" , 0 );
	SetPlot( OwnerID() , "range" , "ZONE_38_BOSS_OUT_2" , 70 );
end

function ZONE_38_BOSS_OUT_2()
	Z254_DoorOut( OwnerID() , 38 , 5457 , 228 , 2365 , 143 );
end

function ZONE_257_BOSS_OUT_1()
	SetPlot( OwnerID() , "Collision" , "ZONE_257_BOSS_OUT_2" , 0 );
	SetPlot( OwnerID() , "range" , "ZONE_257_BOSS_OUT_2" , 70 );
end

function ZONE_257_BOSS_OUT_2()
	Z254_DoorOut( OwnerID() , 38 , 3948 , -138 , -3145 , 90 );
end
