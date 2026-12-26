-- BossForge fight 1852: Darkfang - Sun Temple of Eternal Sleep (Normal), zone 185
-- Own fight (the original server script is not public), derived from fight 1842 (hard) with milder numbers.
-- NPC, adds, spells and the texts LUA_109487_AI_... are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1852] = {
	name = "Darkfang",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 720,
	enrageBuff = 505224,
	enrageText = "[LUA_109487_AI_BOSSFRENZY]",
	pool = {
		gap = 3,
		list = {
			{ id = 852201, every = 6, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852210, every = 8, first = 4, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852206, every = 28, first = 12, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852203, every = 20, first = 9, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109487_AI_FIGHTBEGIN]" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 24, first = 15,
			actions = {
				{ t = "leap", id = 852204, lv = 0, target = "farthest" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 65, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Shadow Hunt! Darkfang disappears and calls his hunters!" },
				{ t = "summon", id = 109521, n = 2, r = 60, where = "target", target = "target", attack = true },
				{ t = "vanish", mode = "adds", sec = 45, text = "Darkfang leaps out of the shadows!" }
			} },
		-- time limit: a stage that waits for dead adds never lasts longer
		{ when = "every", chance = 100, phase = 0, value = 60, first = 60, seq = 2, loop = true, conds = { { t = "c_adds", op = ">", num = 0 }, { t = "c_once" } },
			actions = {
				{ t = "say", kind = "center", text = "The hunters flee!" },
				{ t = "killadds" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 35, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Shadow Hunt! Darkfang disappears and calls his hunters!" },
				{ t = "summon", id = 109521, n = 2, r = 60, where = "target", target = "target", attack = true },
				{ t = "summon", id = 109520, n = 1, r = 40, where = "target", target = "target", attack = true },
				{ t = "vanish", mode = "adds", sec = 45, text = "Darkfang leaps out of the shadows!" }
			} },
		-- time limit: a stage that waits for dead adds never lasts longer
		{ when = "every", chance = 100, phase = 0, value = 60, first = 60, seq = 3, loop = true, conds = { { t = "c_adds", op = ">", num = 0 }, { t = "c_once" } },
			actions = {
				{ t = "say", kind = "center", text = "The hunters flee!" },
				{ t = "killadds" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 22, first = 8, seq = 3, loop = true,
			actions = {
				{ t = "say", kind = "center", text = "Darkfang is after someone in the group! Heal the target!" },
				{ t = "cast", id = 852207, lv = 0, target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 15, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Darkfang falls into a blood frenzy!" },
				{ t = "cast", id = 852202, lv = 0, target = "self" }
			} },
		{ when = "reset", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109487_AI_BOSSWIN]" }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109487_AI_BOSSDEAD]" }
			} }
	}
}
function BossForge_1852() BossForge_Run(1852) end
