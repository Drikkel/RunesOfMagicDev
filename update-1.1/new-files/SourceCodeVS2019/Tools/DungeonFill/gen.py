S=lambda t,k='center':'{ t = "say", kind = "%s", text = "%s" }'%(k,t)
def cast(i,tg='target',**k):return '{ t = "cast", id = %d, lv = 0, target = "%s"%s }'%(i,tg,''.join(', %s = %s'%(a,b) for a,b in k.items()))
def summ(i,n,r=120):return '{ t = "summon", id = %d, n = %d, r = %d, where = "around", attack = true }'%(i,n,r)
def haz(i,n,dur,step,tg='random'):return '{ t = "hazard", id = %d, lv = 0, n = %d, dur = %d, step = %d, where = "target", target = "%s" }'%(i,n,dur,step,tg)
wait=lambda s:'{ t = "wait", sec = %d }'%s
def rule(when,acts,**k):return '\t\t{ when = "%s", chance = 100, phase = 0%s,\n\t\t\tactions = {\n%s\n\t\t\t} }'%(when,''.join(', %s = %s'%(a,b) for a,b in k.items()),',\n'.join('\t\t\t\t'+a for a in acts))
def P(i,every,first,tg='target',fr=1,n=1):return '\t\t\t{ id = %d, every = %d, first = %d, target = "%s", from = %d, to = 0, n = %d }'%(i,every,first,tg,fr,n)
F={}
F[1841]=('Golem Guardian',600,[P(852153,5,2),P(852154,14,8,'self'),P(852004,10,5,'random')],[
 rule('pull',[S('Intruders detected. Protective protocol started.','yell')],seq=1),
 rule('every',[S('Energy discharge! Spread out!'),wait(3),cast(852005,'self')],value=30,first=20),
 rule('hp',[S('Armor plates locked. Energy sphere unstable!'),cast(852213,'self'),haz(852154,2,12,3)],value=70,seq=2),
 rule('hp',[S('The Golem Guardian overloads! Leave the marked areas!'),haz(852154,3,16,2),'{ t = "scale", pct = 120 }'],value=40,seq=3),
 rule('every',[haz(852154,2,8,2)],value=25,first=12,seq=3,loop='true'),
 rule('hp',[S('Emergency protocol: total discharge!'),wait(3),cast(852005,'self')],value=15,seq=4)])
F[1842]=('Darkfang',600,[P(852201,5,2),P(852210,7,4),P(852206,24,12,'self'),P(852203,16,9)],[
 rule('pull',[S('Rrraah! Fresh prey!','yell')],seq=1),
 rule('every',['{ t = "leap", id = 852204, lv = 0, target = "farthest" }'],value=20,first=15),
 rule('hp',[S('Shadow Hunt! Darkfang disappears and calls his hunters!'),summ(109506,2),'{ t = "vanish", mode = "adds", sec = 45, text = "Darkfang leaps out of the shadows!" }'],value=65,seq=2),
 rule('hp',[S('Shadow Hunt! Darkfang disappears and calls his hunters!'),summ(109506,2),summ(109505,1,90),'{ t = "vanish", mode = "adds", sec = 45, text = "Darkfang leaps out of the shadows!" }'],value=35,seq=3),
 rule('every',[S('Darkfang is after you!','target').replace(' }',', target = "random" }'),cast(852207,'random')],value=18,first=8,seq=3,loop='true'),
 rule('hp',[S('Darkfang falls into a blood frenzy!'),cast(852202,'self')],value=15,seq=4)])
F[1843]=('Nex of Enoch',660,[P(852019,4,2,'target'),P(851763,8,5,'random'),P(495907,9,6)],[
 rule('pull',[S('The roots of Enoch will devour you!','yell')],seq=1),
 rule('every',[S('Forest orbs are growing beneath your feet!'),haz(852021,2,12,2)],value=28,first=14),
 rule('hp',[S('Kamikaze herbs sprout from the ground!'),summ(109597,3,140)],value=75,seq=2),
 rule('hp',[S('Everlasting Life! Destroy the Saos grass to break the protection!'),'{ t = "immune", mode = "adds", text = "The protection of the Nex is broken!" }',summ(109598,3,150)],value=50,seq=3),
 rule('hp',[S('Kamikaze herbs and spores everywhere!'),summ(109597,2,140),summ(109596,2,170),haz(852021,3,14,2)],value=25,seq=4)])
F[1844]=('Sunlight',660,[P(852153,5,2),P(852246,13,8,'self'),P(852176,17,11,'self')],[
 rule('pull',[S('By the light of the sun, you will go no further!','yell')],seq=1),
 rule('every',[S('Redemption! Two of you will be judged!'),cast(852178,'self')],value=32,first=18),
 rule('hp',[S('Light Reflection! Sunlight shields himself!'),cast(852124,'self'),haz(852246,2,10,3)],value=70,seq=2),
 rule('hp',[S('Crescent Moon! Keep away from the blades of light!'),haz(852246,3,15,3)],value=45,seq=3),
 rule('hp',[S('Seal of Unconditionality!'),wait(3),cast(852177,'self'),haz(852246,3,15,3)],value=20,seq=4),
 rule('death',[S('So you came to free us ... forgive me!','yell')])])
F[1845]=('Kadnis',780,[P(852146,5,2),P(852209,7,4),P(852113,18,10),P(851775,15,8,'self'),P(852112,24,16)],[
 rule('pull',[S('You are too late! The seed has long since been sown!','yell')],seq=1),
 rule('every',[S('Kadnis scatters her seed!'),summ(109597,2,150)],value=45,first=25),
 rule('hp',[S('Germination, first stage: the spores awaken!'),summ(109596,3,150),haz(852021,2,12,2)],value=80,seq=2),
 rule('hp',[S('Germination, second stage: destroy the seedlings to break her protection!'),'{ t = "immune", mode = "adds", text = "Kadnis is vulnerable again!" }',summ(109598,3,160),summ(109507,1,110)],value=55,seq=3),
 rule('hp',[S('Germination, third stage: Evil Torment!'),wait(4),cast(852242,'self'),haz(852021,3,14,2)],value=30,seq=4),
 rule('every',[S('Evil Torment! Interrupt or heal!'),wait(3),cast(852242,'self')],value=40,first=30,seq=4,loop='true'),
 rule('hp',[S('No! The germination must not fail!'),cast(852202,'self'),summ(109597,2,130)],value=10,seq=5),
 rule('death',[S('Enoch ... will ... bloom ...','yell')])])
import os
for i,(n,en,pool,rules) in F.items():
    t='''-- BossForge fight %d: %s - Sun Temple of Eternal Sleep (Hard), zone 184
-- Own fight (the original server script is not public). NPC, texts of the helpers and spells are official.
BossForge_Defs = BossForge_Defs or {}
BossForge_Defs[%d] = {
	name = "%s",
	enemy = true,
	healOnReset = true,
	despawnOnReset = true,
	despawnOnDeath = true,
	enrage = %d,
	enrageBuff = 505224,
	enrageText = "%s goes berserk!",
	pool = {
		gap = 3,
		list = {
%s
		}
	},
	rules = {
%s
	}
}
function BossForge_%d() BossForge_Run(%d) end
'''%(i,n,i,n,en,n,',\n'.join(pool),',\n'.join(rules),i,i)
    open('BossForge_%d.lua'%i,'w',newline='\n',encoding='ascii').write(t)
