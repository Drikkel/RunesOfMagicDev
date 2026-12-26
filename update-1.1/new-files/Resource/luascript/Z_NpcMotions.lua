-- Idle poses for placed NPCs. The names are used by official placements; the bodies are new.

function SetMotion_SitChair()
	SetDefIdleMotion( OwnerID() , ruFUSION_MIME_SIT_CHAIR_LOOP );
end

function SetMotion_Crouch()
	SetDefIdleMotion( OwnerID() , ruFUSION_MIME_CROUCH_LOOP );
end

function SetMotion_Crafting()
	SetDefIdleMotion( OwnerID() , ruFUSION_MIME_CRAFTING_LOOP );
end

function SetMotion_Sleep()
	SetDefIdleMotion( OwnerID() , ruFUSION_MIME_SLEEP_LOOP );
end

function SetMotion_Death()
	SetDefIdleMotion( OwnerID() , ruFUSION_MIME_DEATH_LOOP );
end

