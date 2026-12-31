-- BossForge fight 1841: Golem Guardian - Sun Temple of Eternal Sleep (Hard), zone 184
-- Own fight (the original server script is not public). NPC, texts of the helpers and spells are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1841] = {
	name = "Golem Guardian",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 600,
	enrageBuff = 505224,
	enrageText = "Golem Guardian goes berserk!",
	pool = {
		gap = 3,
		list = {
			{ id = 852153, every = 5, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852154, every = 14, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852004, every = 10, first = 5, target = "random", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "yell", text = "Intruders detected. Protective protocol started." }
			} },
		-- discharge around the Golem: the circle shows it 3 s before
		{ when = "every", chance = 100, phase = 0, value = 25, first = 12,
			actions = {
				{ t = "say", kind = "center", text = "Energy discharge in 3 seconds! Get away from the Golem!" },
				{ t = "hazard", id = 0, warn = 3, dur = 1, step = 1, pct = 30, where = "around" },
				{ t = "wait", sec = 3 },
				{ t = "cast", id = 852005, lv = 0, target = "self" }
			} },
		-- 70 %: the spheres feed the shield
		{ when = "hp", chance = 100, phase = 0, value = 70, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "The Golem is shielded! Destroy the 3 energy spheres!" },
				{ t = "cast", id = 852213, lv = 0, target = "self" },
				{ t = "immune", mode = "adds", text = "The shield is broken! Attack the Golem!" },
				{ t = "summon", id = 109591, n = 3, r = 45, where = "target", target = "target", still = true }
			} },
		{ when = "every", chance = 100, phase = 0, value = 9, first = 4, seq = 2, loop = true,
			actions = {
				{ t = "hazard", id = 852154, lv = 0, n = 1, warn = 2, dur = 5, step = 2, pct = 15, where = "target", target = "random" }
			} },
		-- 40 %: overload
		{ when = "hp", chance = 100, phase = 0, value = 40, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "The Golem Guardian overloads! Leave the burning circles!" },
				{ t = "scale", pct = 130 },
				{ t = "cast", id = 852155, lv = 0, target = "self" },
				{ t = "hazard", id = 852154, lv = 0, n = 3, warn = 2, dur = 10, step = 2, pct = 15, where = "target", target = "random" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 7, first = 5, seq = 3, loop = true,
			actions = {
				{ t = "hazard", id = 852154, lv = 0, n = 2, warn = 2, dur = 8, step = 2, pct = 15, where = "target", target = "random" }
			} },
		-- 15 %: last shield
		{ when = "hp", chance = 100, phase = 0, value = 15, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Emergency protocol! Destroy the 4 energy spheres!" },
				{ t = "immune", mode = "adds", text = "The shield is broken! Finish the Golem!" },
				{ t = "summon", id = 109591, n = 4, r = 45, where = "target", target = "target", still = true }
			} },
		{ when = "every", chance = 100, phase = 0, value = 8, first = 4, seq = 4, loop = true,
			actions = {
				{ t = "hazard", id = 852154, lv = 0, n = 2, warn = 2, dur = 6, step = 2, pct = 15, where = "target", target = "random" }
			} }
	}
}
function BossForge_1841() BossForge_Run(1841) end
