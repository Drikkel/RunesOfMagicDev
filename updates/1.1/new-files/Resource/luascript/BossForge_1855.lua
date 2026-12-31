-- BossForge fight 1855: Kadnis - Sun Temple of Eternal Sleep (Normal), zone 185
-- Own fight (the original server script is not public), derived from fight 1845 (hard) with milder numbers.
-- NPC, adds, spells and the texts LUA_109490_AI_... are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1855] = {
	name = "Kadnis",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 900,
	enrageBuff = 505224,
	enrageText = "[LUA_109490_AI_BOSSFRENZY]",
	buffLimit = { [626224] = 20 },
	cleanup = { buffs = { 626224, 626086, 626087 } },
	pool = {
		gap = 3,
		list = {
			{ id = 852146, every = 6, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852209, every = 9, first = 4, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852113, every = 22, first = 10, target = "target", from = 1, to = 0, n = 1 },
			{ id = 851775, every = 18, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852112, every = 30, first = 16, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109490_AI_FIGHTBEGIN]" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 50, first = 25, conds = { { t = "c_adds", op = "<", num = 4 } },
			actions = {
				{ t = "say", kind = "center", text = "Kadnis scatters her seed!" },
				{ t = "summon", id = 106496, n = 2, r = 60, where = "target", target = "target", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 80, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Germination, first stage: the spores awaken!" },
				{ t = "summon", id = 106495, n = 3, r = 60, where = "target", target = "target", attack = true },
				{ t = "hazard", id = 852021, lv = 0, n = 2, warn = 3, dur = 10, step = 2, pct = 10, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 55, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Germination, second stage: destroy the seedlings to break her protection!" },
				{ t = "immune", mode = "adds", text = "Kadnis is vulnerable again!" },
				{ t = "summon", id = 109599, n = 3, r = 60, where = "target", target = "target", attack = true },
				{ t = "summon", id = 109522, n = 1, r = 40, where = "target", target = "target", attack = true }
			} },
		-- time limit: a stage that waits for dead adds never lasts longer
		{ when = "every", chance = 100, phase = 0, value = 75, first = 75, seq = 3, loop = true, conds = { { t = "c_adds", op = ">", num = 0 }, { t = "c_once" } },
			actions = {
				{ t = "say", kind = "center", text = "The seedlings wither!" },
				{ t = "killadds" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 30, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Germination, third stage: Evil Torment! Heal up now!" },
				{ t = "wait", sec = 4 },
				{ t = "cast", id = 852242, lv = 0, target = "self" },
				{ t = "hazard", id = 852021, lv = 0, n = 2, warn = 3, dur = 12, step = 2, pct = 10, where = "target", target = "random" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 50, first = 35, seq = 4, loop = true,
			actions = {
				{ t = "say", kind = "center", text = "Evil Torment! Heal up now!" },
				{ t = "wait", sec = 3 },
				{ t = "cast", id = 852242, lv = 0, target = "self" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 10, seq = 5,
			actions = {
				{ t = "say", kind = "center", text = "No! The germination must not fail!" },
				{ t = "cast", id = 852202, lv = 0, target = "self" },
				{ t = "summon", id = 106496, n = 2, r = 60, where = "target", target = "target", attack = true }
			} },
		{ when = "reset", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109490_AI_BOSSWIN]" }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109490_AI_BOSSDEAD]" }
			} }
	}
}
function BossForge_1855() BossForge_Run(1855) end
