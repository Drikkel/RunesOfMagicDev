-- BossForge fight 1843: Nex of Enoch - Sun Temple of Eternal Sleep (Hard), zone 184
-- Own fight (the original server script is not public). NPC, texts of the helpers and spells are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1843] = {
	name = "Nex of Enoch",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 660,
	enrageBuff = 505224,
	enrageText = "Nex of Enoch goes berserk!",
	buffLimit = { [626002] = 8 },
	cleanup = { buffs = { 626002 } },
	pool = {
		gap = 3,
		list = {
			{ id = 852019, every = 4, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 851763, every = 8, first = 5, target = "random", from = 1, to = 0, n = 1 },
			{ id = 495907, every = 9, first = 6, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "yell", text = "The roots of Enoch will devour you!" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 28, first = 14,
			actions = {
				{ t = "say", kind = "center", text = "Forest orbs are growing beneath your feet!" },
				{ t = "hazard", id = 852021, lv = 0, warn = 2, pct = 15, n = 2, dur = 12, step = 2, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 75, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Kamikaze herbs sprout from the ground!" },
				{ t = "summon", id = 109597, n = 3, r = 140, where = "around", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 50, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Everlasting Life! Destroy the Saos grass to break the protection!" },
				{ t = "immune", mode = "adds", text = "The protection of the Nex is broken!" },
				{ t = "summon", id = 109598, n = 3, r = 150, where = "around", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 25, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Kamikaze herbs and spores everywhere!" },
				{ t = "summon", id = 109597, n = 2, r = 140, where = "around", attack = true },
				{ t = "summon", id = 109596, n = 2, r = 170, where = "around", attack = true },
				{ t = "hazard", id = 852021, lv = 0, warn = 2, pct = 15, n = 3, dur = 14, step = 2, where = "target", target = "random" }
			} }
	}
}
function BossForge_1843() BossForge_Run(1843) end
