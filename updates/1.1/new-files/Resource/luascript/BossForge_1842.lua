-- BossForge fight 1842: Darkfang - Sun Temple of Eternal Sleep (Hard), zone 184
-- Own fight (the original server script is not public). NPC, texts of the helpers and spells are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[1842] = {
	name = "Darkfang",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = 600,
	enrageBuff = 505224,
	enrageText = "Darkfang goes berserk!",
	pool = {
		gap = 3,
		list = {
			{ id = 852201, every = 5, first = 2, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852210, every = 7, first = 4, target = "target", from = 1, to = 0, n = 1 },
			{ id = 852206, every = 24, first = 12, target = "self", from = 1, to = 0, n = 1 },
			{ id = 852203, every = 16, first = 9, target = "target", from = 1, to = 0, n = 1 }
		}
	},
	rules = {
		{ when = "pull", chance = 100, phase = 0, seq = 1,
			actions = {
				{ t = "say", kind = "yell", text = "Rrraah! Fresh prey!" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 20, first = 15,
			actions = {
				{ t = "leap", id = 852204, lv = 0, target = "farthest" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 65, seq = 2,
			actions = {
				{ t = "say", kind = "center", text = "Shadow Hunt! Darkfang disappears and calls his hunters!" },
				{ t = "summon", id = 109506, n = 2, r = 120, where = "around", attack = true },
				{ t = "vanish", mode = "adds", sec = 45, text = "Darkfang leaps out of the shadows!" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 35, seq = 3,
			actions = {
				{ t = "say", kind = "center", text = "Shadow Hunt! Darkfang disappears and calls his hunters!" },
				{ t = "summon", id = 109506, n = 2, r = 120, where = "around", attack = true },
				{ t = "summon", id = 109505, n = 1, r = 90, where = "around", attack = true },
				{ t = "vanish", mode = "adds", sec = 45, text = "Darkfang leaps out of the shadows!" }
			} },
		{ when = "every", chance = 100, phase = 0, value = 18, first = 8, seq = 3, loop = true,
			actions = {
				{ t = "say", kind = "target", text = "Darkfang is after you!", target = "random" },
				{ t = "cast", id = 852207, lv = 0, target = "random" }
			} },
		{ when = "hp", chance = 100, phase = 0, value = 15, seq = 4,
			actions = {
				{ t = "say", kind = "center", text = "Darkfang falls into a blood frenzy!" },
				{ t = "cast", id = 852202, lv = 0, target = "self" }
			} }
	}
}
function BossForge_1842() BossForge_Run(1842) end
