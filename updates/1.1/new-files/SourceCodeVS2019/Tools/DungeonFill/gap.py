import collections
N=[tuple(map(float,l.split())) for l in open('nodes.txt')]
C=collections.defaultdict(list)
for n in N:C[int(n[4])].append(n)
ks=list(C)
for i,a in enumerate(ks):
    for b in ks[i+1:]:
        best=min(((p[0]-q[0])**2+(p[2]-q[2])**2+(p[1]-q[1])**2,p,q) for p in C[a] for q in C[b] if abs(p[0]-q[0])+abs(p[2]-q[2])<900) if any(abs(p[0]-q[0])+abs(p[2]-q[2])<900 for p in C[a][::7] for q in C[b][::7]) else None
        if best:print(a,b,round(best[0]**.5),best[1][:3],best[2][:3])
for k in ks:print(k,len(C[k]),[ (min(n[i] for n in C[k]),max(n[i] for n in C[k])) for i in range(3)])
