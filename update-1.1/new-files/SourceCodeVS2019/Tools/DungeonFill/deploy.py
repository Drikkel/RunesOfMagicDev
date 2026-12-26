"""deploy.py check|live NAME TAG placefile:zone,... luafiles,... refsfile|-   Puts one instance group live with backup + undo."""
import sys,os,subprocess,shutil,filecmp
S=os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace('\\','/')
sys.path[:0]=[S+'/scripts',S+'/rel/pkg/files/dev/SourceCodeVS2019/Tools/OfficialData/sql']
from tri import T
mode,name,tag,places,luas,refs=sys.argv[1:7]
O=S+'/dn/out/';R='C:/Runewaker/Resource/';B=f'C:/Runewaker/_Sicherung-{name}'
def cmd(db,*a):
    r=subprocess.run(['sqlcmd','-E','-b','-S','tcp:127.0.0.1,1433','-d',db,'-W',*a],capture_output=True,cwd=B if os.path.isdir(B) else None);o=(r.stdout+r.stderr).decode('cp1252').replace('\r','')
    if r.returncode:sys.exit('SQL error: '+o)
    return o
assert not os.path.exists(B),'backup folder exists';luas=[l for l in luas.split(',') if l]
for l in luas:assert not os.path.exists(R+'luascript/'+l),l+' already live'
L=[]
for p in places.split(','):
    f,z=p.split(':')
    for l in open(O+f,encoding='ascii'):
        if not l.strip():continue
        g,m,x,y,zz,d,s,w,*_=l.rstrip('\n').split('\t');assert len(s)<=31,s;L.append(f"({int(g)},{int(m)},{z},{float(x)},{float(y)},{float(zz)},{float(d)},'{s}')")
ref={}
if refs!='-':
    for l in open(O+refs):
        if l.strip():t,g,c,v=l.rstrip('\n').split('\t')[:4];ref.setdefault(t.lower(),[]).append((int(g),c.lower(),v))
assert int(cmd('ROM_GlobalDB','-h-1','-Q',f"set nocount on;select count(*) from NPCData where CreateAccount='{tag}'"))==0
new={}
for t,rs in ref.items():
    src=R+f'data/{t}.db';k=T(src);raw=bytearray(open(src,'rb').read());cs=sorted(k.cols.items(),key=lambda x:x[1])
    for g,c,v in rs:
        row=bytes(k.rows[g]);a=k.cols[c];nx=min([y for _,y in cs if y>a]);assert row[a]==0 and nx-a>len(v),(g,c,row[a:nx])
        i=raw.find(row);assert raw.count(row)==1,(g,raw.count(row));raw[i+a:i+a+len(v)]=v.encode()
        k.rows[g]=raw[i:i+len(row)]
        cur=cmd('ObjectData','-h-1','-Q',f"set nocount on;select count(*) from {t}db where guid={g} and isnull({c},'')=''").strip();assert cur=='1',(g,c,cur)
    tmp=S+f'/dn/{t}_new.db';open(tmp,'wb').write(raw);n=T(tmp);o=T(src);ch=sorted(g for g in n.rows if bytes(n.rows[g])!=bytes(o.rows[g]));assert ch==sorted({g for g,_,_ in rs}) and len(raw)==os.path.getsize(src);new[t]=tmp;print(t,'changed',ch)
print('placements',len(L),'lua',luas)
if mode!='live':sys.exit('check ok, nothing written')
os.makedirs(B)
w=lambda f,s:open(B+'/'+f,'w',newline='\r\n').write(s)
s=f"set nocount on; set xact_abort on;\nif exists(select 1 from NPCData where CreateAccount='{tag}') begin raiserror('schon eingefuegt',16,1); return end\nbegin tran;\ncreate table #p(i int identity primary key,g int,m int,z int,x real,y real,zz real,d real,s varchar(31) collate database_default);\n"
for i in range(0,len(L),900):s+='insert #p(g,m,z,x,y,zz,d,s) values\n'+',\n'.join(L[i:i+900])+';\n'
s+=f"""declare @b int=(select max(DBID) from NPCData with(tablockx));
insert NPCData(IsDelflag,DBID,OrgObjID,CreateTime,DestroyTime,Mode,RoleName,RoleNameBAK,ZoneID,RoomID,X,Y,Z,Dir,LiveTime,OwnerDBID,PID,PlotClassName,AutoPlot,QuestID,CreateAccount,DestroyAccount,vX,vY,vZ)
select 0,@b+i,g,getdate(),'19000101',m,'','',z,0,x,y,zz,d,-1,0,0,'',s,0,'{tag}','',0,1,0 from #p;
select z,count(*) n from #p group by z; commit;\n"""
w('1_einfuegen.sql',s);w('2_zurueck.sql',f"set nocount on; set xact_abort on; delete NPCData where CreateAccount='{tag}'; select @@rowcount;\n")
c=f'@echo off\nrem Nimmt "{name}" zurueck. Vorher Zonen und Client schliessen. Mehrere Ordner: immer den neuesten zuerst.\nsqlcmd -E -b -S tcp:127.0.0.1,1433 -d ROM_GlobalDB -i "%~dp02_zurueck.sql"\nif errorlevel 1 (echo FEHLER - nichts geloescht & pause & exit /b 1)\n'
if ref:
    u=[(t,*x) for t,rs in ref.items() for x in rs]
    w('3_skriptnamen.sql','set nocount on; set xact_abort on; begin tran;\n'+''.join(f"update {t}db set {c_}='{v}' where guid={g} and isnull({c_},'')='';if @@rowcount<>1 throw 50000,'{g}',1;\n" for t,g,c_,v in u)+'commit;\n')
    w('4_skriptnamen_zurueck.sql','set nocount on; set xact_abort on; begin tran;\n'+''.join(f"update {t}db set {c_}='' where guid={g};\n" for t,g,c_,v in u)+'commit;\n')
    c+='sqlcmd -E -b -S tcp:127.0.0.1,1433 -d ObjectData -i "%~dp04_skriptnamen_zurueck.sql"\nif errorlevel 1 (echo FEHLER bei den Skriptnamen & pause & exit /b 1)\n'
    for t in ref:
        shutil.copy2(R+f'data/{t}.db',B);c+=f'copy /y "%~dp0{t}.db" "C:\\Runewaker\\Resource\\data\\{t}.db"\nif errorlevel 1 (echo FEHLER - {t}.db ist noch geoeffnet & pause & exit /b 1)\n'
for l in luas:c+=f'if exist "C:\\Runewaker\\Resource\\luascript\\{l}" del "C:\\Runewaker\\Resource\\luascript\\{l}"\n'
w('Zurueck.cmd',c+'echo Fertig.\npause\n')
for t,f in new.items():
    shutil.copyfile(f,R+f'data/{t}.db');assert filecmp.cmp(f,R+f'data/{t}.db',False)
if ref:cmd('ObjectData','-i','3_skriptnamen.sql')
for l in luas:shutil.copy2(O+l,R+'luascript/'+l)
print(cmd('ROM_GlobalDB','-i','1_einfuegen.sql'),'LIVE',B)
