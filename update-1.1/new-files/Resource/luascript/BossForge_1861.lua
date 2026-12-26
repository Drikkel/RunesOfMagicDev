-- BossForge fight 1861: Golem Guardian - Sun Temple of Eternal Sleep (Easy), zone 186
-- Own fight (the original server script is not public), derived from fight 1841 (hard) with milder numbers.
-- NPC, adds, spells and the texts LUA_109486_AI_... are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1861] = {
	name = "Golem Guardian",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 900,
	enrageBuff = 505224,
	enrageText = "[LUA_109486_AI_BOSSFRENZY]",
	pool = {
		gap = 4,
		list = {
			{ id = 852153, every = 7, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852154, every = 20, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852004, every = 15, first = 5, target = "random", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109486_AI_FIGHTBEGIN]" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 36, first = 14,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109486_AI_SWIRL]" },
				{ t = "say", kind = "center", text = "Energy discharge in 3 seconds! Get away from the Golem!" },
				{ t = "hazard", id = 0, warn = 3, dur = 1, step = 1, pct = 12, where = "around" },
				{ t = "wait", sec = 3 },
				{ t = "cast", id = 852154, lv = 0, target = "self" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 70, seq = 2,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109486_AI_THROW]" },
				{ t = "say", kind = "center", text = "The Golem is shielded! Destroy the 2 energy spheres!" },
				{ t = "cast", id = 852213, lv = 0, target = "self" },
				{ t = "immune", mode = "adds", text = "[LUA_109486_AI_CASTINGSTONE]" },
				{ t = "summon", id = 109591, n = 2, r = 45, where = "target", target = "target", still = true }
			} },
		{ when = "every", chance = 100, phase = 0, value = 14, first = 5, seq = 2, loop = true,
			actions = {
				{ t = "hazard", id = 852154, lv = 0, n = 1, warn = 3, dur = 5, step = 2, pct = 6, where = "target", target = "random" }
			} },
		-- time limit: a stage that waits for dead adds never lasts longer
		{ when = "every", chance = 100, phase = 0, value = 60, first = 60, seq = 2, loop = true, conds = { { t = "c_adds", op = ">", num = 0 }, { t = "c_once" } },
			actions = {
				{ t = "say", kind = "center", text = "The energy spheres burn out!" },
				{ t = "killadds" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 40, seq = 3,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109486_AI_CRUSHED]" },
				{ t = "say", kind = "center", text = "The Golem Guardian overloads! Leave the burning circles!" },
				{ t = "scale", pct = 115 },
				{ t = "hazard", id = 852154, lv = 0, n = 1, warn = 3, dur = 8, step = 2, pct = 6, where = "target", target = "random" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 12, first = 6, seq = 3, loop = true,
			actions = {
				{ t = "hazard", id = 852154, lv = 0, n = 1, warn = 3, dur = 6, step = 2, pct = 6, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 15, seq = 4,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109486_AI_THROW]" },
				{ t = "say", kind = "center", text = "Emergency protocol! Destroy the 2 energy spheres!" },
				{ t = "immune", mode = "adds", text = "[LUA_109486_AI_CASTINGSTONE]" },
				{ t = "summon", id = 109591, n = 2, r = 45, where = "target", target = "target", still = true }
			} },
		{ when = "every", chance = 100, phase = 0, value = 14, first = 5, seq = 4, loop = true,
			actions = {
				{ t = "hazard", id = 852154, lv = 0, n = 1, warn = 3, dur = 5, step = 2, pct = 6, where = "target", target = "random" }
			} },
		-- time limit: a stage that waits for dead adds never lasts longer
		{ when = "every", chance = 100, phase = 0, value = 60, first = 60, seq = 4, loop = true, conds = { { t = "c_adds", op = ">", num = 0 }, { t = "c_once" } },
			actions = {
				{ t = "say", kind = "center", text = "The energy spheres burn out!" },
				{ t = "killadds" }
			} },
		{ when = "reset", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109486_AI_BOSSWIN]" }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109486_AI_BOSSDEAD]" }
			} }
	}
}
function BossForge_1861() BossForge_Run(1861) end
