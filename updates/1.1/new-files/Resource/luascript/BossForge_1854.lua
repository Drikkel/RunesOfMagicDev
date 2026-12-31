-- BossForge fight 1854: Sunlight - Sun Temple of Eternal Sleep (Normal), zone 185
-- Own fight (the original server script is not public), derived from fight 1844 (hard) with milder numbers.
-- NPC, adds, spells and the texts LUA_109489_AI_... are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1854] = {
	name = "Sunlight",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 780,
	enrageBuff = 505224,
	enrageText = "[LUA_109489_AI_BOSSFRENZY]",
	buffLimit = { [626159] = 3, [626156] = 3, [626155] = 30, [626158] = 30 },
	cleanup = { buffs = { 626155, 626156, 626157, 626158, 626159, 626160 }, items = { 243279, 243280 } },
	pool = {
		gap = 3,
		list = {
			{ id = 852153, every = 6, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852246, every = 15, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852176, every = 20, first = 11, target = "self", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109489_AI_FIGHTBEGIN]" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 76, first = 10,
			actions = {
				{ t = "say", kind = "center", text = "Redemption! Whoever is hit gets a Stone of Holy Light - keep it!" },
				{ t = "cast", id = 852178, lv = 0, target = "self" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 76, first = 28,
			actions = {
				{ t = "say", kind = "center", text = "Searing Consumption! No defense: use the Stone of Holy Light!" },
				{ t = "cast", id = 852173, lv = 0, target = "self" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 76, first = 47,
			actions = {
				{ t = "say", kind = "center", text = "Fire Rain! Whoever is hit gets a Stone of Flames - keep it!" },
				{ t = "cast", id = 852174, lv = 0, target = "self" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 76, first = 65,
			actions = {
				{ t = "say", kind = "center", text = "Seal of Unconditionality! No attack power: use the Stone of Flames!" },
				{ t = "cast", id = 852177, lv = 0, target = "self" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 70, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Light Reflection! Sunlight shields himself!" },
				{ t = "cast", id = 852124, lv = 0, target = "self" },
				{ t = "hazard", id = 852246, lv = 0, n = 2, warn = 3, dur = 8, step = 3, pct = 10, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 45, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Crescent Moon! Keep away from the blades of light!" },
				{ t = "hazard", id = 852246, lv = 0, n = 2, warn = 3, dur = 12, step = 3, pct = 10, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 20, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Sunlight gives everything! Leave the burning circles!" },
				{ t = "hazard", id = 852246, lv = 0, n = 3, warn = 3, dur = 12, step = 3, pct = 10, where = "target", target = "random" }
			} },
		{ when = "reset", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "chat", text = "[LUA_109489_AI_BOSSWIN]" }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "center", text = "[LUA_109489_AI_BOSSDEAD]" }
			} }
	}
}
function BossForge_1854() BossForge_Run(1854) end
