-- BossForge fight 1863: Nex of Enoch - Sun Temple of Eternal Sleep (Easy), zone 186
-- Own fight (the original server script is not public), derived from fight 1843 (hard) with milder numbers.
-- NPC, adds, spells and the texts LUA_109488_AI_... are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1863] = {
	name = "Nex of Enoch",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 960,
	enrageBuff = 505224,
	enrageText = "[LUA_109488_AI_BOSSFRENZY]",
	buffLimit = { [626002] = 4 },
	cleanup = { buffs = { 626002 } },
	pool = {
		gap = 4,
		list = {
			{ id = 852019, every = 6, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 851763, every = 12, first = 5, target = "random", from = 1, to = 0, n = 1 },
			{ id = 495907, every = 14, first = 6, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109488_AI_FIGHTBEGIN]" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 40, first = 14,
			actions = {
				{ t = "say", kind = "center", text = "Forest orbs are growing beneath your feet!" },
				{ t = "hazard", id = 852021, lv = 0, n = 1, warn = 3, dur = 8, step = 2, pct = 6, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 75, seq = 2,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109488_AI_IRRIGATION]" },
				{ t = "say", kind = "center", text = "Kamikaze herbs sprout from the ground!" },
				{ t = "summon", id = 109601, n = 2, r = 60, where = "target", target = "target", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 50, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Everlasting Life! Destroy the Saos grass to break the protection!" },
				{ t = "immune", mode = "adds", text = "The protection of the Nex is broken!" },
				{ t = "summon", id = 109602, n = 2, r = 60, where = "target", target = "target", attack = true }
			} },
		-- time limit: a stage that waits for dead adds never lasts longer
		{ when = "every", chance = 100, phase = 0, value = 75, first = 75, seq = 3, loop = true, conds = { { t = "c_adds", op = ">", num = 0 }, { t = "c_once" } },
			actions = {
				{ t = "say", kind = "center", text = "The Saos grass withers!" },
				{ t = "killadds" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 25, seq = 4,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109488_AI_METABOLISM]" },
				{ t = "say", kind = "center", text = "Herbs and spores everywhere!" },
				{ t = "summon", id = 109601, n = 1, r = 60, where = "target", target = "target", attack = true },
				{ t = "summon", id = 109600, n = 1, r = 80, where = "target", target = "target", attack = true },
				{ t = "hazard", id = 852021, lv = 0, n = 1, warn = 3, dur = 8, step = 2, pct = 6, where = "target", target = "random" }
			} },
		{ when = "reset", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109488_AI_BOSSWIN]" }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109488_AI_BOSSDEAD]" }
			} }
	}
}
function BossForge_1863() BossForge_Run(1863) end
