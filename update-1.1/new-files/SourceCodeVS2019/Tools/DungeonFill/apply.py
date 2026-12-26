"""Writes insert + undo SQL for the placements of the world zones. apply.py FOLDER TARGET TAG zones..."""
import sys,os,shutil
B,O,A,*Z=sys.argv[1:];os.makedirs(O+'/alt',exist_ok=True)
L=[]
for z in Z:
    for l in open(f'{B}/out/place_{z}.tsv'):
        g,m,x,y,zz,d,s,w,*own=l.rstrip('\n').split('\t');Q=own[0] if own else z;assert len(s)<=31,s
        L.append(f"({g},{m},{Q},{x},{y},{zz},{d},'{s}')")
with open(O+'/1_einfuegen.sql','w',newline='\r\n') as f:
    f.write(f"set nocount on; set xact_abort on;\nif exists(select 1 from NPCData where CreateAccount='{A}') begin raiserror('schon eingefuegt',16,1); return end\nbegin tran;\ncreate table #p(i int identity primary key,g int,m int,z int,x real,y real,zz real,d real,s varchar(31) collate database_default);\n")
    for i in range(0,len(L),900):f.write('insert #p(g,m,z,x,y,zz,d,s) values\n'+',\n'.join(L[i:i+900])+';\n')
    f.write("""declare @b int=(select max(DBID) from NPCData with(tablockx));
insert NPCData(IsDelflag,DBID,OrgObjID,CreateTime,DestroyTime,Mode,RoleName,RoleNameBAK,ZoneID,RoomID,X,Y,Z,Dir,LiveTime,OwnerDBID,PID,PlotClassName,AutoPlot,QuestID,CreateAccount,DestroyAccount,vX,vY,vZ)
select 0,@b+i,g,getdate(),'19000101',m,'','',z,0,x,y,zz,d,-1,0,0,'',s,0,'@@A','',0,1,0 from #p;
select z,count(*) n from #p group by z; commit;\n""".replace("@@A",A))
open(O+'/2_zurueck.sql','w',newline='\r\n').write("set nocount on; set xact_abort on; delete NPCData where CreateAccount='"+A+"'; select @@rowcount;\n")
print(len(L))
