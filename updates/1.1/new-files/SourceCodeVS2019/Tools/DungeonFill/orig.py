"""Compares every row the four world zones use with the official file, cell by cell."""
import sys,re,struct,collections,pickle
B,A=sys.argv[1:3];sys.path.insert(0,B+'/scripts');from tri import T
sys.path[:0]=[B+'/rel/pkg/files/dev/SourceCodeVS2019/Tools/OfficialData/sql'];import romlib
L='C:/Runewaker/Resource/data/'
st=pickle.load(open(B+'/rec/out/tab.pkl','rb'))
F=['questdetailobject','questnpcobject','npcobject','itemobject','weaponobject','armorobject','treasureobject','cardobject','recipeobject','suitobject','titleobject','addpowerobject','magicobject','magiccollectobject','shopobject']
o={f:T(A+f+'.db') for f in F};l={f:T(L+f+'.db') for f in F};own={}
for f in F:
    for g in l[f].rows:own[g]=f
ids=set()
for z in(35,36,37,38):
    for f in('npc.tsv','qnpc.tsv'):ids|={int(r.split('\t')[0]) for r in open(f'{B}/zn/z{z}/{f}',encoding='utf8').readlines()[1:]}
    ids|={int(x) for x in re.findall(r'^### (\d+)',open(f'{B}/zn/z{z}/quests.txt',encoding='utf8').read(),re.M)}
new=set(ids)
while new:      # follow all references: rewards, quest items, loot tables, loot
    n=set()
    for g in new:
        f=own.get(g)
        if not f or f in('magicobject','magiccollectobject'):continue
        r=l[f].rows[g]
        for (v,) in struct.iter_unpack('<i',r[4:len(r)//4*4]):
            if v>100000 and v in own and v not in ids:n.add(v)
    ids|=n;new=n
for f in F:
    G=[g for g in ids if own.get(g)==f];C=st[f+'.db'][0];bad=collections.defaultdict(list);gone=[];c={q:k for k,q in l[f].cols.items()}
    for g in G:
        if g not in o[f].rows:gone.append(g);continue
        a,b=o[f].rows[g],l[f].rows[g]
        for q,p,w in C:
            if b[q:q+w]!=a[p:p+w]:bad[c.get(q,q)].append(g)
    print(f'{f:20} geprueft {len(G):6} nicht offiziell {len(gone)} {gone[:6]} abweichende Felder',{k:(len(v),v[:4]) for k,v in bad.items()})
json=__import__('json');json.dump(sorted(ids),open(B+'/zn/ids.json','w'))
