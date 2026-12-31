-- BossForge fight 1844: Sunlight - Sun Temple of Eternal Sleep (Hard), zone 184
-- Own fight (the original server script is not public). NPC, texts of the helpers and spells are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1844] = {
	name = "Sunlight",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 660,
	enrageBuff = 505224,
	enrageText = "Sunlight goes berserk!",
	-- Light and fire stones as in the original fight of Lithoman (03197): the light spell hands out the Stone of Holy Light,
	-- which removes Searing Consumption; the fire spell hands out the Stone of Flames, which removes the seal.
	buffLimit = { [626159] = 3, [626156] = 3, [626155] = 40, [626158] = 40 },
	cleanup = { buffs = { 626155, 626156, 626157, 626158, 626159, 626160 }, items = { 243279, 243280 } },
	pool = {
		gap = 3,
		list = {
			{ id = 852153, every = 5, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852246, every = 13, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852176, every = 17, first = 11, target = "self", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "yell", text = "By the light of the sun, you will go no further!" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 60, first = 8,
			actions = {
				{ t = "say", kind = "center", text = "Redemption! Whoever is hit gets a Stone of Holy Light - keep it!" },
				{ t = "cast", id = 852178, lv = 0, target = "self" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 60, first = 22,
			actions = {
				{ t = "say", kind = "center", text = "Searing Consumption! No defense: use the Stone of Holy Light!" },
				{ t = "cast", id = 852173, lv = 0, target = "self" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 60, first = 37,
			actions = {
				{ t = "say", kind = "center", text = "Fire Rain! Whoever is hit gets a Stone of Flames - keep it!" },
				{ t = "cast", id = 852174, lv = 0, target = "self" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 60, first = 51,
			actions = {
				{ t = "say", kind = "center", text = "Seal of Unconditionality! No attack power: use the Stone of Flames!" },
				{ t = "cast", id = 852177, lv = 0, target = "self" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 70, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Light Reflection! Sunlight shields himself!" },
				{ t = "cast", id = 852124, lv = 0, target = "self" },
				{ t = "hazard", id = 852246, lv = 0, warn = 2, pct = 15, n = 2, dur = 10, step = 3, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 45, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Crescent Moon! Keep away from the blades of light!" },
				{ t = "hazard", id = 852246, lv = 0, warn = 2, pct = 15, n = 3, dur = 15, step = 3, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 20, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Sunlight gives everything! Leave the burning circles!" },
				{ t = "hazard", id = 852246, lv = 0, warn = 2, pct = 15, n = 3, dur = 15, step = 3, where = "target", target = "random" }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "yell", text = "So you came to free us ... forgive me!" }
			} }
	}
}
function BossForge_1844() BossForge_Run(1844) end
