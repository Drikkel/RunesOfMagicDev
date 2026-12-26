import sys,os,struct,re,collections,subprocess,json
B=sys.argv[1];sys.path[:0]=[B+'/scripts',B+'/rel/pkg/files/dev/SourceCodeVS2019/Tools/OfficialData/sql'];from tri import T
import romlib
D='C:/Runewaker/Resource/data/';L='C:/Runewaker/Resource/'
F=dict(npc='npcobject',qnpc='questnpcobject',quest='questdetailobject',item='itemobject',tre='treasureobject',weapon='weaponobject',armor='armorobject',key='keyitemobject',img='imageobject')
t={k:T(D+v+'.db') for k,v in F.items()}
S={}
for l in('eneu','de'):S[l]={(k if isinstance(k,str) else k.decode('cp1252','replace')):v.decode('utf8','replace') for k,v in romlib.strings(D+f'string_{l}.db')}
I=lambda k,g,c:struct.unpack_from('<i',t[k].rows[g],t[k].cols[c])[0]
Fl=lambda k,g,c:struct.unpack_from('<f',t[k].rows[g],t[k].cols[c])[0]
def X(k,g,c):
    r=t[k].rows[g];return r[t[k].cols[c]:t[k].cols[c]+64].split(b'\0')[0].decode('latin1')
nm=lambda g,s='name':S['eneu'].get(f'Sys{g}_{s}','')
de=lambda g,s='name':S['de'].get(f'Sys{g}_{s}','')
sql=lambda q,db='ROM_GlobalDB':[l.split('|') for l in subprocess.run(['sqlcmd','-E','-S','tcp:127.0.0.1,1433','-d',db,'-W','-h-1','-s|','-Q','set nocount on;'+q],capture_output=True).stdout.decode('cp1252').replace('\r','').split('\n') if l]
# all lua functions on the server / client
fn=collections.defaultdict(list);lua={}
for side in('luascript','cliluascript'):
    for f in sorted(os.listdir(L+side)):
        if f.endswith('.lua'):
            d=open(L+side+'/'+f,'rb').read().decode('latin1')
            for m in re.finditer(r'^\s*function\s+([\w.:]+)\s*\(',d,re.M):fn[m[1].lower()].append((side,f,d.count('\n',0,m.start())+1))
            lua[side,f]=d
def where(n):
    a=fn.get(n.lower(),[]);return ('S' if any(x[0]=='luascript' for x in a) else '-')+('C' if any(x[0]=='cliluascript' for x in a) else '-')
WD={z:m for a,m in {(181,182,183):"dgn_frostsaber_upland",(184,185,186):"dgn_solarmuse_alter",(187,188,189):"dgn_dead_soul_tomb",(221,222,223):"dgn_mirror_world_03",(224,225,226):"dgn_mirror_world_04",(227,228,229):"dgn_mirror_world_05",(254,):"dgn_pantheon",(257,):"dgn_corpus_haven"}.items() for z in a}
sys.path.insert(0,'C:/RunesOfMagicDev/SourceCodeVS2019/Tools/DungeonFill')
qn=collections.defaultdict(list)
for g in t['qnpc'].rows:
    for i in range(1,21):
        v=I('qnpc',g,f'iquestid{i}')
        if v>0:qn[v].append(g)
missing=collections.defaultdict(set)
def exp(z,out):
    os.makedirs(out,exist_ok=True)
    npc=[g for g in t['npc'].rows if I('npc',g,'zoneid')==z];q=[g for g in t['qnpc'].rows if I('qnpc',g,'zoneid')==z]
    placed=collections.Counter(int(r[0]) for r in sql(f'select OrgObjID from NPCData where ZoneID={z} and IsDelflag=0'))
    zq=set()
    for g in q:
        for i in range(1,21):
            v=I('qnpc',g,f'iquestid{i}')
            if v>0:zq.add(v)
    with open(out+'/npc.tsv','w',encoding='utf8') as f:
        f.write('guid\tname\tname_de\tlevel\trank(sex)\tnpcmode\trace\tcamp\tsearchrange\trevive\tx\ty\tz\tplaced\tdrops(id:rate)\tkillgroup\tlua\n')
        for g in npc:
            dr=' '.join(f"{I('npc',g,f'dropid{i}')}:{I('npc',g,f'droprate{i}')}" for i in range(1,16) if I('npc',g,f'dropid{i}'))
            lu=' '.join(f"{c}={X('npc',g,c)}[{where(re.split(r'[( ]',X('npc',g,c))[0])}]" for c in('szluainitscript','szluadisplayscript','luaevent_beginattack','luaevent_ondead','luaevent_onkill','luaevent_endattack') if X('npc',g,c))
            for m in re.findall(r'=([\w]+)\S*\[(-.)\]',lu):missing[z].add(m[0])
            f.write('\t'.join(map(str,(g,nm(g),de(g),I('npc',g,'level'),I('npc',g,'sex'),I('npc',g,'npcmode'),I('npc',g,'race'),I('npc',g,'campid'),I('npc',g,'searchrange'),I('npc',g,'revivetime'),I('npc',g,'x'),I('npc',g,'y'),I('npc',g,'z'),placed[g],dr,I('npc',g,'killgroupid'),lu)))+'\n')
    with open(out+'/qnpc.tsv','w',encoding='utf8') as f:
        f.write('guid\tname\tname_de\ttitle\tnpcmode\tiquestmode(0 npc,1 object)\tobjtype\trevive\tx\ty\tz\tplaced\tquests\tinit\tscript\tdisplay\n')
        for g in q:
            qs=','.join(str(I('qnpc',g,f'iquestid{i}')) for i in range(1,21) if I('qnpc',g,f'iquestid{i}')>0);L3=[]
            for c in('szluainitscript','szluascript','szluadisplayscript'):
                x=X('qnpc',g,c);w=where(re.split(r'[( ]',x)[0]) if x else '';L3.append(f'{x}[{w}]' if x else '')
                if x and (w[0]=='-' if c!='szluadisplayscript' else w=='--'):missing[z].add(x)
            f.write('\t'.join(map(str,(g,nm(g),de(g),nm(g,'titlename'),I('qnpc',g,'npcmode'),I('qnpc',g,'iquestmode'),I('qnpc',g,'iquestobjtype'),I('qnpc',g,'revivetime'),I('qnpc',g,'x'),I('qnpc',g,'y'),I('qnpc',g,'z'),placed[g],qs,*L3)))+'\n')
    QC=[c for c in t['quest'].cols if c.startswith(('i','sz')) and c not in('imageid','islock')]
    need=set();ref=set()
    with open(out+'/quests.txt','w',encoding='utf8') as f:
        for v in sorted(zq):
            if v not in t['quest'].rows:f.write(f'### {v} FEHLT\n');continue
            f.write(f"### {v} {nm(v)} | giver/completer candidates: "+', '.join(f"{g} {nm(g)} (zone {I('qnpc',g,'zoneid')})" for g in qn[v])+'\n')
            for c in sorted(QC,key=lambda c:t['quest'].cols[c]):
                if c.startswith('sz'):
                    x=X('quest',v,c) if c.startswith('szscript') else ''
                    if x:
                        w=where(re.split(r'[( ]',x.lstrip('@'))[0]);f.write(f'  {c}={x}[{w}]\n')
                        if w[0]=='-':missing[z].add(x)
                    continue
                a=I('quest',v,c)
                if a in(0,1,100) and not c.startswith(('irequest','ireward_item','ireward_exp','iprocess_clicktogetitem_objid')) or a==0 or re.search('val\d+$',c) and a==1 and not I('quest',v,re.sub(r'val(\d+)$',r'id\1',c) if re.sub(r'val(\d+)$',r'id\1',c) in t['quest'].cols else c)>1:continue
                n=f' "{nm(a)}"' if a>99999 else '';f.write(f'  {c}={a}{n}\n')
                if re.match(r'irequest_itemid|iaccept_itemid',c):need.add(a)
                if re.match(r'irequest_killid|iprocess_.*_objid|iquestlinknpc',c):ref.add(a)
            for k in('szquest_desc','szquest_accept_detail','szquest_uncomplete_detail','szquest_complete_detail'):
                x=nm(v,k)
                if x:f.write(f'  {k}: {x}\n'.replace('\r','').replace('\\n',' '))
    with open(out+'/refs.txt','w',encoding='utf8') as f:
        f.write('objects that quests refer to (kill / click / link)\n')
        for g in sorted(ref):
            k='npc' if g in t['npc'].rows else 'qnpc' if g in t['qnpc'].rows else None
            f.write(f"{g}\t{nm(g)}\t{k}\t{'zone '+str(I(k,g,'zoneid')) if k else ''}\tpos {[I(k,g,c) for c in 'xyz'] if k else ''}\tplaced here {placed[g]}\n")
        f.write('\nquest items\n')
        for g in sorted(need):
            k=next((k for k in('item','weapon','armor') if g in t[k].rows),None);l=''
            if k:l=' '.join(f'{c}={X(k,g,c)}' for c in t[k].cols if 'lua' in c and X(k,g,c))
            f.write(f"{g}\t{nm(g)}\t{k}\t{l}\n")
    # client functions of this zone, original text
    with open(out+'/client.lua','w',encoding='utf8') as f:
        for (side,fl),d in lua.items():
            if side!='cliluascript' or not re.search(r'function\s+Z%d_'%z,d):continue
            d=open(L+side+'/'+fl,'rb').read().decode('cp950','replace')
            f.write(f'-- ===== {fl}\n')
            for m in re.finditer(r'^function\s+Z%d_.*?^end'%z,d,re.M|re.S):f.write(m[0].replace('\r','')+'\n')
    # texts
    with open(out+'/texts.txt','w',encoding='utf8') as f:
        for k,v in sorted(S['eneu'].items()):
            if re.match(r'(SC_|SAY_|SYS_)?_?(Z|ZONE_?)%d_'%z,k,re.I) or f'_Z{z}_' in k.upper() or f'Z{z}_' in k.upper():f.write(f'{k}\t{v}\n')
    open(out+'/missing_lua.txt','w').write('\n'.join(sorted(missing[z]))+'\n')
    import wdb
    w=wdb.W(L+f'wdb/dungeon/{WD[z]}.wdb');zz=wdb.zones(w)
    with open(out+'/regions.txt','w') as f:
        for k,v in sorted(zz.items()):f.write(f'{k}\t{v}\n')
    print(z,'npc',len(npc),'qnpc',len(q),'quests',len(zq),'missing lua',sorted(missing[z]))
for z in WD:exp(z,f'{B}/dn/z{z}')
