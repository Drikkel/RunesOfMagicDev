-- BossForge fight 1865: Kadnis - Sun Temple of Eternal Sleep (Easy), zone 186
-- Own fight (the original server script is not public), derived from fight 1845 (hard) with milder numbers.
-- NPC, adds, spells and the texts LUA_109490_AI_... are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1865] = {
	name = "Kadnis",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 1080,
	enrageBuff = 505224,
	enrageText = "[LUA_109490_AI_BOSSFRENZY]",
	buffLimit = { [626224] = 15 },
	cleanup = { buffs = { 626224, 626086, 626087 } },
	pool = {
		gap = 4,
		list = {
			{ id = 852146, every = 7, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852209, every = 11, first = 4, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852113, every = 28, first = 10, target = "target", from = 1, to = 0, n = 1 },
			{ id = 851775, every = 22, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852112, every = 40, first = 16, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109490_AI_FIGHTBEGIN]" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 60, first = 25, conds = { { t = "c_adds", op = "<", num = 4 } },
			actions = {
				{ t = "say", kind = "center", text = "Kadnis scatters her seed!" },
				{ t = "summon", id = 109601, n = 1, r = 60, where = "target", target = "target", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 80, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Germination, first stage: the spores awaken!" },
				{ t = "summon", id = 109600, n = 2, r = 60, where = "target", target = "target", attack = true },
				{ t = "hazard", id = 852021, lv = 0, n = 1, warn = 3, dur = 8, step = 2, pct = 6, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 55, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Germination, second stage: destroy the seedlings to break her protection!" },
				{ t = "immune", mode = "adds", text = "Kadnis is vulnerable again!" },
				{ t = "summon", id = 109602, n = 2, r = 60, where = "target", target = "target", attack = true }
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
				{ t = "php", target = "all", pct = -30 },
				{ t = "buff", id = 626224, lv = 0, dur = 15, target = "all" },
				{ t = "hazard", id = 852021, lv = 0, n = 1, warn = 3, dur = 8, step = 2, pct = 6, where = "target", target = "random" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 60, first = 35, seq = 4, loop = true,
			actions = {
				{ t = "say", kind = "center", text = "Evil Torment! Heal up now!" },
				{ t = "wait", sec = 3 },
				{ t = "php", target = "all", pct = -30 },
				{ t = "buff", id = 626224, lv = 0, dur = 15, target = "all" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 10, seq = 5,
			actions = {
				{ t = "say", kind = "center", text = "No! The germination must not fail!" },
				{ t = "cast", id = 852202, lv = 0, target = "self" },
				{ t = "summon", id = 109601, n = 1, r = 60, where = "target", target = "target", attack = true }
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
function BossForge_1865() BossForge_Run(1865) end
