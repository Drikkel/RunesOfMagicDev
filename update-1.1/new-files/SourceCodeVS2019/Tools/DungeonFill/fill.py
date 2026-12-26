"""Places monsters, quest NPCs and quest objects of a world zone around their official positions.
Density and spacing follow the finished zones 33 and 34. Usage: fill.py ZONE FOLDER"""
import sys,math,random,collections,re,os,csv
z=int(sys.argv[1]);B=sys.argv[2];random.seed(z);G=40
rd=lambda p:[l.rstrip('\n').split('\t') for l in open(p,encoding='utf8')]
N=[tuple(map(float,l.split())) for l in open(f'{B}/nodes{z}.txt')]
grid=collections.defaultdict(list)
for i,n in enumerate(N):grid[round(n[0]/G),round(n[2]/G)].append(i)
adj=[[j for a in(-1,0,1) for b in(-1,0,1) if a or b for j in grid.get((round(n[0]/G)+a,round(n[2]/G)+b),()) if abs(N[j][1]-n[1])<=36] for n in N]
floor={}
for l in open(f'{B}/nav{z}.log',encoding='latin1'):
    m=re.match(r'Punkt (\d+) y (-?\d+) Boden (\w+) (-?[\d.]+)',l)
    if m and m[3]=='ja' and abs(float(m[4])-int(m[2]))<15:floor[int(m[1])]=float(m[4])
wet=lambda i:N[i][6]>20
fit=lambda j,i:N[j][7]==0 and (wet(i) or not wet(j))    # no dead zones, under water only when the official place is
d2=lambda a,b:math.hypot(a[0]-b[0],a[1]-b[1])
def cells(x,zz,r):
    k=int(r//G)+1;cx,cz=round(x/G),round(zz/G)
    for a in range(-k,k+1):
        for b in range(-k,k+1):yield from grid.get((cx+a,cz+b),())
def near(x,y,zz):
    c=[i for i in cells(x,zz,160) if abs(N[i][1]-y)<80];return min(c,key=lambda i:d2(N[i][::2],(x,zz))+abs(N[i][1]-y)*.5) if c else None
def reach(s,mx):   # walking distance on the floor grid
    import heapq
    d={s:0};h=[(0,s)]
    while h:
        c,i=heapq.heappop(h)
        if c>d[i]:continue
        for j in adj[i]:
            e=c+math.dist(N[i][:3],N[j][:3])
            if e<mx and e<d.get(j,1e9):d[j]=e;heapq.heappush(h,(e,j))
    return d
def face(x,zz,tx,tz):return round(math.degrees(math.atan2(-(tz-zz),tx-x))%360,1)
npc=[r for r in rd(f'{B}/z{z}/npc.tsv')[1:]];q=[r for r in rd(f'{B}/z{z}/qnpc.tsv')[1:]]
SP={}   # special placements of the zone check
if os.path.exists(f'{B}/out/spawn_{z}.tsv'):
    for r in rd(f'{B}/out/spawn_{z}.tsv'):
        if r and r[0].strip().isdigit():SP.setdefault(int(r[0]),[]).append((r+['']*7)[:7])
have=collections.Counter({int(r[0]):int(r[13]) for r in npc});have.update({int(r[0]):int(r[11]) for r in q})
old=[]
if os.path.exists(f'{B}/old{z}.txt'):old=[tuple(l.strip().split('|')) for l in open(f'{B}/old{z}.txt') if l.strip()]
pos={int(r[0]):tuple(map(float,r[10:13])) for r in npc};pos.update({int(r[0]):tuple(map(float,r[8:11])) for r in q})
name={int(r[0]):r[1] for r in npc+q}
isobjx={};mode={int(r[0]):int(r[4]) for r in q};isobj={int(r[0]):r[5]=='1' for r in q}
for l in open(f'{B}/questmodes.txt'):   # also objects without an official zone
    a=l.strip().split('|')
    if len(a)==3 and int(a[0]) not in mode:mode[int(a[0])]=int(a[1]);isobjx.setdefault(int(a[0]),a[2]=='1')
people=[pos[g][::2] for g in isobj if not isobj[g]]
people+=[pos[int(r[0])][::2] for r in npc if r[7]=='5']
need=collections.Counter()
cur={}
for l in open(f'{B}/z{z}/quests.txt',encoding='utf8'):   # how many objects of a kind a quest needs
    if l.startswith('###'):cur={}
    m=re.match(r'  (i\w+?)(\d*)=(\d+)',l)
    if m:cur[m[1],m[2] or '1']=int(m[3])
    if l.startswith('  szquest_desc'):
        for (k,i),v in cur.items():
            if k=='iprocess_clicktogetitem_objid':
                it=cur.get(('iprocess_clicktogetitem_getitem',i));n=next((cur.get(('irequest_itemval',j),1) for (kk,j),vv in cur.items() if kk=='irequest_itemid' and vv==it),1)
                need[v]=max(need[v],n)
            if k=='irequest_killid':need[v]=max(need[v],cur.get(('irequest_killval',i),1))
out=[];taken=[(float(r[1]),float(r[3])) for r in old]
def put(g,x,y,zz,dr,why,script='',md=None):
    md=md or (69140539 if g in {int(r[0]) for r in npc} or g not in mode else 67764283 if not isobj.get(g,isobjx.get(g)) else 17301567 if mode[g] in(0,8) and g not in isobj or mode[g]==8 else 17301563)
    out.append((g,md,round(x,2),round(y,2),round(zz,2),dr,script,why));taken.append((x,zz))
def centre(x,zz,g):
    c=[p for k,p in((k,pos[k][::2]) for k in isobj if not isobj[k] and k!=g) if 1<d2(p,(x,zz))<350]
    if c:return face(x,zz,sum(p[0] for p in c)/len(c),sum(p[1] for p in c)/len(c))
    c=[N[i] for i in cells(x,zz,200) if d2(N[i][::2],(x,zz))<200]
    if c:return face(x,zz,sum(p[0] for p in c)/len(c),sum(p[2] for p in c)/len(c))
    return round(random.uniform(0,360),1)
skip=set();warn=[]
def special(g):
    """(count, script) or None = do not place"""
    c,s=None,''
    for r in SP.get(g,()):
        s=r[2].strip() or s
        if r[3].strip():continue
        c=int(r[1] or 1)
    return c,s
for g,L in SP.items():      # own positions
    for r in L:
        if r[3].strip() and int(r[1] or 1)>0:
            x,y,zz=float(r[3]),float(r[4] or 0),float(r[5]);i=near(x,y,zz);n=int(r[1] or 1)
            if i is None:warn.append(f'{g} own position without floor {x} {y} {zz}');yy=y
            else:yy=N[i][1]
            put(g,x,yy,zz,centre(x,zz,g),'special',r[2].strip());pts=[(x,zz)];c=sorted(((e,j) for j,e in (reach(i,600) if i is not None else {}).items()))
            for e,j in c:
                if len(pts)>=n:break
                p=N[j][::2]
                if len(adj[j])>=6 and fit(j,i) and all(d2(p,u)>=60 for u in pts):put(g,*N[j][:3],round(random.uniform(0,360),1),'special',r[2].strip());pts.append(p)
            skip.add(g) if special(g)[0] is None else None
# 1. people and objects exactly at their official place
def spot(g):
    x,y,zz=pos[g];return x,floor.get(g,y),zz
for r in q:
    g=int(r[0]);c,s=special(g)
    if g in skip or c==0 or have[g]:continue
    if not any(pos[g]):warn.append(f'{g} {name[g]} has no position');continue
    x,y,zz=spot(g);put(g,x,y,zz,centre(x,zz,g),'npc' if not isobj[g] else 'object',s)
    if isobj[g]:
        n=c if c is not None else 1 if need[g]<=1 else min(14,round(need[g]*1.6)+1);i=near(x,y,zz)
        if n>1 and i is not None:
            D=reach(i,900);C=[j for j in D if len(adj[j])>=6 and fit(j,i)];random.shuffle(C);pts=[(x,zz)]
            for lim,gap in((450,110),(700,90),(900,60)):
                for j in C:
                    if len(pts)>=n:break
                    p=N[j][::2]
                    if D[j]<=lim and all(d2(p,u)>=gap for u in pts) and all(d2(p,u)>=45 for u in taken):put(g,*N[j][:3],round(random.uniform(0,360),1),'object',s);pts.append(p)
        elif n>1:warn.append(f'{g} {name[g]} needs {n}, no floor')
        if n>1 and i is not None and len(pts)<n:warn.append(f'{g} {name[g]} {len(pts)} of {n}')
# 2. monsters
cen={int(r[0]):pos[int(r[0])] for r in npc if any(pos[int(r[0])])}
plan=[]
for r in npc:
    g=int(r[0]);c,s=special(g)
    if g in skip or c==0 or have[g]:continue
    if g not in cen:warn.append(f'{g} {name[g]} has no position');continue
    elite=int(r[4])>0;friend=r[7]=='5';named=elite and (' ' not in name[g] or need[g]==1 or int(r[4])==3)
    n=c if c is not None else 1 if friend or named else 3 if elite else 8
    if c is None and need[g]>1 and not named and not friend:n=max(n,min(10,need[g]) if not elite else min(5,need[g]))
    plan.append((n,g,elite,int(r[8]),s,friend))
for n,g,el,sr,s,fr in sorted(plan):x,y,zz=spot(g);put(g,x,y,zz,centre(x,zz,g) if fr else round(random.uniform(0,360),1),'official',s)
mobs=[(o[2],o[4]) for o in out if o[0] in cen]+[(float(r[1]),float(r[3])) for r in old if int(r[0]) in pos and int(r[0]) not in isobj]
def crowd(p,cap):   # like the original zones: only few others within 300
    c=[u for u in mobs if d2(u,p)<300];return len(c)<=cap and all(sum(d2(u,v)<300 for v in mobs)-1<=cap+1 for u in c)
J=[]
for n,g,el,sr,s,fr in sorted(plan):
    if n<2:continue
    x,y,zz=spot(g);i=near(x,y,zz);pts=[(x,zz)]
    if i is None:warn.append(f'{g} {name[g]} no floor at the official place');continue
    D=reach(i,2200);home=N[i][5];C=[]
    lone=min([d2(p,(x,zz)) for p in people] or [1e9]);keep=min(300 if sr else 160,max(60,lone*.8))
    for j,e in D.items():
        p=N[j][::2]
        if len(adj[j])<7 or not fit(j,i):continue
        o=min((d2(p,cen[k][::2]) for k in cen if k!=g),default=1e9)
        cost=e if n<=4 and special(g)[0] else e/(1600 if not el else 900)+(0.35 if N[j][5]!=home else 0)+0.45*max(0,e-o)/600+random.uniform(0,.5);C.append((cost,j))
    C.sort()
    J.append(dict(n=n,g=g,s=s,keep=keep,pts=pts,C=C,lv=0,at=0,lim=((300 if el else 260,190,3),(240 if el else 210,160,4),(200,130,5),(150,110,6))))
while True:      # in turns, so that types which share a small area all get their part
    busy=False
    for t in J:
        while len(t['pts'])<t['n'] and t['lv']<4:
            if t['at']>=len(t['C']):t['at']=0;t['lv']+=1;continue
            j=t['C'][t['at']][1];t['at']+=1;p=(N[j][0],N[j][2]);same,al,cap=t['lim'][t['lv']]
            if all(d2(p,u)>=same for u in t['pts']) and all(d2(p,u)>=al for u in taken) and all(d2(p,u)>=t['keep'] for u in people) and crowd(p,cap):
                put(t['g'],*N[j][:3],round(random.uniform(0,360),1),'monster',t['s']);t['pts'].append(p);mobs.append(p);busy=True;break
    if not busy:break
for t in J:
    if len(t['pts'])<t['n']:warn.append(f"{t['g']} {name[t['g']]} {len(t['pts'])} of {t['n']}")
with open(f'{B}/out/place_{z}.tsv','w',newline='\n') as f:
    for o in out:f.write('\t'.join(map(str,o))+'\n')
c=collections.Counter(o[7] for o in out);print(z,len(out),dict(c),'types',len({o[0] for o in out}));print('\n'.join(warn))
ids=[o for o in out if o[7] in('monster','official')];nn=sorted(min(math.dist((a[2],a[4]),(b[2],b[4])) for b in ids if b is not a) for a in ids)
print('distance to the next monster 10/50/90 %:',[round(nn[int(len(nn)*k)]) for k in(.1,.5,.9)])
w=[(o[0],name.get(o[0],''),o[7]) for o in out for i in [near(o[2],o[3],o[4])] if i is not None and wet(i)]
print('under water',len(w),collections.Counter(w).most_common(12))
