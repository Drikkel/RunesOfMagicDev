import collections,math,json,random
random.seed(184)
G=40
N=[tuple(map(float,l.split())) for l in open('nodes.txt')]
grid=collections.defaultdict(list)
for i,n in enumerate(N):grid[(round(n[0]/G),round(n[2]/G))].append(i)
adj=[[] for _ in N]
for i,n in enumerate(N):
    k=(round(n[0]/G),round(n[2]/G))
    for a in(-1,0,1):
        for b in(-1,0,1):
            if a or b:
                for j in grid.get((k[0]+a,k[1]+b),()):
                    if abs(N[j][1]-n[1])<=36:adj[i].append(j)
def near(x,z,y=None):return min(range(len(N)),key=lambda i:(N[i][0]-x)**2+(N[i][2]-z)**2+(0 if y is None else (N[i][1]-y)**2))
def bfs(s):
    d={s:0};q=collections.deque([s]);par={s:None}
    while q:
        c=q.popleft()
        for j in adj[c]:
            if j not in d:d[j]=d[c]+math.dist(N[c][:3],N[j][:3]);par[j]=c;q.append(j)
    return d,par
ent=near(-40,-3400,498);D,P=bfs(ent)
bosses=[(109486,'Golem Guardian',-2993,-556),(109487,'Darkfang',-1570,2064),(109488,'Nex of Enoch',1200,550),(109489,'Sunlight',2440,1060),(109490,'Kadnis',1810,3980)]
def way(t):
    r=[];
    while t is not None:r.append(t);t=P[t]
    return r[::-1]
def dirto(x,z,tx,tz):return round(math.degrees(math.atan2(-(tz-z),tx-x))%360,1)
out=[];B=[]
print('Eingang',N[ent][:3])
for g,nm,x,z in bosses:
    i=near(x,z);w=way(i);fr=N[w[max(0,len(w)-8)]]
    n=N[i];B.append((n[0],n[2]));out.append((g,n[0],round(n[1],1),n[2],dirto(n[0],n[2],fr[0],fr[2]),'boss'));print(nm,n[:3],'Weg',round(D[i]),'Freiraum',len([1 for q in N if math.dist((q[0],q[2]),(n[0],n[2]))<250 and abs(q[1]-n[1])<40]))
print('erreichbar',len(D),'von',len(N))
off=json.load(open('off.json'))
packs=[]
def ok(i):return len(adj[i])>=8
def group(cx,cz,cy,types,lead=None,ly=None):
    c=near(cx,cz,cy);w=way(c);fr=N[w[max(0,len(w)-6)]];face=dirto(cx,cz,fr[0],fr[2])
    if lead:out.append((lead,cx,ly,cz,face,'offiziell'))
    cand=[j for j in range(len(N)) if 38<=math.dist((N[j][0],N[j][2]),(cx,cz))<=85 and abs(N[j][1]-N[c][1])<30 and len(adj[j])>=6]
    random.shuffle(cand);use=[]
    for j in cand:
        if len(use)==len(types):break
        if all(math.dist((N[j][0],N[j][2]),(N[u][0],N[u][2]))>=50 for u in use) and all(math.dist((N[j][0],N[j][2]),(o[1],o[3]))>=36 for o in out):use.append(j)
    if not lead and c not in use and types:use=[c]+use[:len(types)-1]
    for t,j in zip(types,use):out.append((t,N[j][0],round(N[j][1],1),N[j][2],round((face+random.uniform(-25,25))%360,1),'gruppe'))
    packs.append((cx,cz))
S=[109502,109503,109501];A=[109505,109506,109507];F=[109512,109514,109508,109515,109513];J=[109509,109510,109511]
def theme(z,x,d):
    if z<-2300:return random.choice([A,A,F[:4]])
    if z<-900 and x<0:return random.choice([[109502,109518,109516],A,F])
    if x<-2300:return F
    if x<-700:return [109504,109502,109503]
    if x<700:return J+[109515]
    if z<200:return [109508,109512,109511,109509]
    if z>2600:return [109504,109502,109503,109501]
    return J+[109502,109503]
for g,x,y,z in off:
    if min(math.dist((x,z),p) for p in packs)<130 if packs else False: # Nachbar einer vorhandenen Gruppe: nur sie selbst
        out.append((g,x,y,z,0,'offiziell'));continue
    if math.dist((x,z),(N[ent][0],N[ent][2]))<260:t=[]
    else:
        th=[q for q in theme(z,x,0) if q!=g] or S;t=random.sample(th,min(2,len(th)))
    group(x,z,y,t,g,y)
# Weg zum Endboss + Seitenbereiche auffuellen
order=sorted((i for i in D if ok(i)),key=lambda i:D[i])
for i in order:
    n=N[i]
    if n[0]>880 and n[2]<-2300:continue           # Aussenmulde
    if math.dist((n[0],n[2]),(N[ent][0],N[ent][2]))<450:continue
    if min(math.dist((n[0],n[2]),b) for b in B)<(430):continue
    if n[1]<0:continue
    if any(math.dist((n[0],n[2]),p)<430 for p in packs):continue
    th=theme(n[2],n[0],0);group(n[0],n[2],n[1],random.sample(th,min(3,len(th))))
c=collections.Counter(o[5] for o in out);print(c,'Gruppen',len(packs),'gesamt',len(out))
bad=[o for o in out if min(math.dist((o[1],o[3]),(N[j][0],N[j][2]))+abs(o[2]-N[j][1]) for j in D)>45];print('nicht erreichbar',bad)
m=min((math.dist(a[1:4:2],b[1:4:2]),a[0],b[0]) for i,a in enumerate(out) for b in out[i+1:]);print('kleinster Abstand',m)
print(collections.Counter(o[0] for o in out))
json.dump(out,open('platz.json','w'))
open('pseed.txt','w').write('\n'.join('%d %g %g %g'%(o[0],o[1],o[2],o[3]) for o in out))
