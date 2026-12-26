import sys,struct,re,collections
sys.path.insert(0,'agent_zones')
from wdb import W
w=W('C:/Runewaker/Resource/wdb/dungeon/dgn_solarmuse_alter.wdb')
R=collections.defaultdict(list)
for k,e in w.idx('worldEntityContainer_EntityDescriptor').items():
    d=w.get(e);m=re.search(rb'(model\\[\x20-\x7e]+\.ros)',d,re.I)
    # Schluss: ... scale3 quat4 pos3 radius? 4
    f=struct.unpack('<%df'%11,d[-56:-12]) if len(d)>60 else ()
    t=struct.unpack('<5f',d[-32:-12]) if len(d)>32 else ()
    R[m.group(1).decode().split('\\',2)[-1] if m else '?'].append(tuple(round(v) for v in t[:3]) if all(abs(x)<1e7 for x in t[:4]) else t)
for k in sorted(R):
    if re.search(r'robot|altar|dark_|tent|flag|door|gate|statue|stairs|tower|hoard|vessel|cage|base_01|fire_pillar|throne|crystal|bridge|elves',k):print(len(R[k]),k,R[k][:12])
print(sorted(k for k in R if len(R[k])<=2))
