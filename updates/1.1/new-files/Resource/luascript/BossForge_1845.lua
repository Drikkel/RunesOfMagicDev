-- BossForge fight 1845: Kadnis - Sun Temple of Eternal Sleep (Hard), zone 184
-- Own fight (the original server script is not public). NPC, texts of the helpers and spells are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1845] = {
	name = "Kadnis",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 780,
	enrageBuff = 505224,
	enrageText = "Kadnis goes berserk!",
	-- Evil Torment lowers the maximum HP without an end of its own
	buffLimit = { [626224] = 30 },
	cleanup = { buffs = { 626224, 626086, 626087 } },
	pool = {
		gap = 3,
		list = {
			{ id = 852146, every = 5, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852209, every = 7, first = 4, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852113, every = 18, first = 10, target = "target", from = 1, to = 0, n = 1 },
			{ id = 851775, every = 15, first = 8, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852112, every = 24, first = 16, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "yell", text = "You are too late! The seed has long since been sown!" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 45, first = 25,
			actions = {
				{ t = "say", kind = "center", text = "Kadnis scatters her seed!" },
				{ t = "summon", id = 109597, n = 2, r = 150, where = "around", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 80, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Germination, first stage: the spores awaken!" },
				{ t = "summon", id = 109596, n = 3, r = 150, where = "around", attack = true },
				{ t = "hazard", id = 852021, lv = 0, warn = 2, pct = 15, n = 2, dur = 12, step = 2, where = "target", target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 55, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Germination, second stage: destroy the seedlings to break her protection!" },
				{ t = "immune", mode = "adds", text = "Kadnis is vulnerable again!" },
				{ t = "summon", id = 109598, n = 3, r = 160, where = "around", attack = true },
				{ t = "summon", id = 109507, n = 1, r = 110, where = "around", attack = true }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 30, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Germination, third stage: Evil Torment! Heal up now!" },
				{ t = "wait", sec = 4 },
				{ t = "cast", id = 852242, lv = 0, target = "self" },
				{ t = "hazard", id = 852021, lv = 0, warn = 2, pct = 15, n = 3, dur = 14, step = 2, where = "target", target = "random" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 40, first = 30, seq = 4, loop = true,
			actions = {
				{ t = "say", kind = "center", text = "Evil Torment! Heal up now!" },
				{ t = "wait", sec = 3 },
				{ t = "cast", id = 852242, lv = 0, target = "self" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 10, seq = 5,
			actions = {
				{ t = "say", kind = "center", text = "No! The germination must not fail!" },
				{ t = "cast", id = 852202, lv = 0, target = "self" },
				{ t = "summon", id = 109597, n = 2, r = 130, where = "around", attack = true }
			} },
		{ when = "death", chance = 100, phase = 0,
			actions = {
				{ t = "say", kind = "yell", text = "Enoch ... will ... bloom ..." }
			} }
	}
}
function BossForge_1845() BossForge_Run(1845) end
