-- GM-Skill (2026-12-25): /gm ? pcall gm20  schaltet die Extra-Leiste mit dem 20-Prozent-Skill an und aus
-- Buff 636473 -> Skill 872443 -> Effekt 636472
function gm20()
	local Player = OwnerID()
	if CheckBuff( Player , 636473 ) == true then
		CancelBuff( Player , 636473 )
		ScriptMessage( Player , Player , 1 , "GM-Skill aus" , 0 )
	else
		AddBuff( Player , 636473 , 0 , -1 )
		ScriptMessage( Player , Player , 1 , "GM-Skill an" , 0 )
	end
end
