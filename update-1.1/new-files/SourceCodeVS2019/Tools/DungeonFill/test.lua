-- Server-Attrappe: Boss 1, Spieler 100..105
local now,objs,nextid,log,lock,owner,target=0,{},1000,{},{},0,0
for _,n in ipairs{"HP","MaxHP","X","Y","Z","Dir","RoomID","IsDead","AttackTargetID","LockHP"} do _G["EM_RoleValue_"..n]=n end
for _,n in ipairs{"Fight","Show","Mark","Move","Strikback","Searchenemy","ShowRoleHead","HideName"} do _G["EM_SetModeType_"..n]=n end
EM_HateListInfoType_GItemID="g"
local function new(id,org,hp)objs[id]={org=org,HP=hp,MaxHP=hp,X=0,Y=0,Z=0,Dir=0,RoomID=1,IsDead=0,AttackTargetID=100,LockHP=0,mode={},buffs={}} return id end
local errs,cnt,says,maxadds={}, {},{},0
local function c(k)cnt[k]=(cnt[k] or 0)+1 end
function OwnerID()return owner end function TargetID()return target end
function CheckID(i)return objs[i]~=nil end
function ReadRoleValue(i,k)assert(objs[i],"kein obj "..tostring(i));return objs[i][k]end
function WriteRoleValue(i,k,v)objs[i][k]=v end
fight=false
function HateListCount(b)return fight and 6 or 0 end function HateListInfo(b,i)return 100+i end
function DW_Rand(n)return math.random(1,n)end
function CreateObj(o,x,y,z)assert(type(o)=="number" and x==x);nextid=nextid+1;new(nextid,o,1000);objs[nextid].X=x;objs[nextid].Z=z;return nextid end
function AddToPartition(o)c("spawn"..objs[o].org)end function DelObj(o)objs[o]=nil end
function SetAttack()end function SetPlot(o,a,n)assert(_G[n],n)end function SetRoleCamp()end function SetPos()end function AdjustFaceDir()end function MagicInterrupt()end
function SetModeEx(o,m,v)assert(m);objs[o].mode[m]=v end
function CastSpellLV(a,b,id)assert(objs[a] and objs[b]);c("cast"..id)end function SysCastSpellLV(a,b,id)assert(objs[a] and objs[b]);c("sys"..id)end
function AddBuff(t,id)c("buff"..id);return true end function CancelBuff()end function CheckBuff()return false end
function ScriptMessage(a,b,k,t)assert(#t<200);says[#says+1]=string.format("%4d s %3d %% %s",now,objs[1] and objs[1].HP/objs[1].MaxHP*100 or 0,t)end
function Yell(a,t)ScriptMessage(a,0,0,t)end
function SetModelScale()end function GetDistance()return 50 end function GetTickCount()return now*1000 end function SetNpcDbSpells()end
function LockHP(b,v,p)objs[b].LockHP=v;lock.p=p end function GetName()return "x"end function CountBodyItem()return 0 end
function DebugLog(l,s)if s:find("err")or s:find("failed")or s:find("error")or s:find("gates:")then errs[#errs+1]=s end end
function SearchRangePlayer()return{}end
function KillID()end function ClearHateList()end
local waits=0
function Sleep()coroutine.yield()end
dofile("C:/Runewaker/Resource/LuaScript/BossForge_Runtime.lua")
for id=1841,1845 do
 dofile("BossForge_"..id..".lua")
 for lauf=1,2 do -- 1 = normal, 2 = Abbruch bei 50 % und Neustart
  objs={};cnt={};says={};now=0;fight=false;new(1,0,1000000);for p=100,105 do new(p,0,50000)end;owner=1
  local co=coroutine.create(_G["BossForge_"..id]);local function tick()now=now+1;owner=1;local ok,e=coroutine.resume(co);assert(ok,e)end
  tick();tick();fight=true;local gate={};local dead=false;local kills=0
  for s=1,900 do tick()
   local n=0;for k,o in pairs(objs)do if k>1000 and o.org~=105651 then n=n+1 end end;maxadds=math.max(maxadds,n)
   if s%12==0 then for k,o in pairs(objs)do if k>1000 and o.org~=105651 then o.IsDead=1;kills=kills+1 end end end
   local b=objs[1]
   if b.mode.Fight~=false then local h=b.HP-3300;if b.LockHP>0 and h<=b.LockHP then h=b.LockHP;b.HP=h;owner,target=1,100;_G[lock.p]()else b.HP=h end end
   if lauf==2 and b.HP<500000 then fight=false;tick();tick();local adds=0;for k in pairs(objs)do if k>1000 then adds=adds+1 end end;assert(b.HP==b.MaxHP and adds==0 and b.LockHP==0,"Reset "..id.." adds "..adds);print(id,"Reset ok");break end
   if b.HP<=0 then owner=1;assert(BossForge_Dead()==true);dead=true;b.IsDead=1;break end
  end
  if lauf==1 then assert(dead,"nicht gestorben "..id.." HP "..objs[1].HP);print("== "..id.." tot nach "..now.." s, Fehler "..#errs);for _,x in ipairs(says)do print("  "..x)end
   local t={};for k,v in pairs(cnt)do t[#t+1]=k.."x"..v end;table.sort(t);print("  "..table.concat(t," "))end
 end
end
for _,e in ipairs(errs)do print("ERR",e)end;print("max adds",maxadds,"Fehler gesamt",#errs)
