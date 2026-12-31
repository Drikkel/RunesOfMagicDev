#include <winsock2.h>
#include <windows.h>
#include "../../../Libraries/Rune Engine/Rune/Rune.h"
#include "../../../Libraries/Rune Engine/Rune/Rune Engine NULL.h"
#define private public
#define protected public
#include "../../../Libraries/Rune Engine/Rune/Fusion/RuFusion_Trekker.h"
#undef private
#undef protected
#include <stdio.h>
#include <math.h>
#include <vector>
#include <map>
#include <deque>
#include "RoleData/ObjectDataClass.h"
#include "RoleData/RoleDataEx.h"
static LONG WINAPI ex(EXCEPTION_POINTERS*e){printf("ABSTURZ %08lx\n",e->ExceptionRecord->ExceptionCode);fflush(stdout);ExitProcess(3);return 0;}
struct N{float x,y,z;int d,src;};
static int run(){
 const char*p=getenv("NAV_DATA");if(!p)return 0;SetUnhandledExceptionFilter(ex);DWORD t0=GetTickCount();
 ObjectDataClass::InitRuneEngine(p);g_ruResourceManager->LoadPackageFile("fdb\\model.fdb");
 CRuFusion_Trekker*T=ruNEW CRuFusion_Trekker(getenv("NAV_MAP"));
 float x0=1e9f,z0=1e9f,x1=-1e9f,z1=-1e9f;{FILE*f=fopen(getenv("NAV_SEED"),"r");int i;float a,b,c;while(fscanf(f,"%d %f %f %f",&i,&a,&b,&c)==4){x0=min(x0,a);x1=max(x1,a);z0=min(z0,c);z1=max(z1,c);}fclose(f);}
 const float MR=getenv("NAV_MARGIN")?(float)atof(getenv("NAV_MARGIN")):2000.f;const int ST=getenv("NAV_STEPS")?atoi(getenv("NAV_STEPS")):1000000;
 CRuAABB b(CRuVector3(x0-MR,-20000,z0-MR),CRuVector3(x1+MR,20000,z1+MR));T->PreLoad(b);
 printf("geladen %lu ms\n",GetTickCount()-t0);fflush(stdout);
 const float G=(float)atof(getenv("NAV_GRID"));
 std::vector<N> v;std::multimap<std::pair<int,int>,int> M;std::deque<int> q;
 auto floorAt=[&](float x,float y,float z,float up,float dn,float&o){ // Boden von oben
   float r;CRuVector3 a(x,y+up,z);/* nach unten */
   if(!T->FindRestingHeight(a,up+dn,r))return false; if(r>a.m_y+0.01f)return false; if(r<y-dn)return false;o=r;return true;};
 auto add=[&](float x,float y,float z,int d,int s){int i=(int)lroundf(x/G),k=(int)lroundf(z/G);auto R=M.equal_range({i,k});for(auto I=R.first;I!=R.second;++I)if(fabsf(v[I->second].y-y)<25)return;
   v.push_back({x,y,z,d,s});M.insert({{i,k},(int)v.size()-1});q.push_back((int)v.size()-1);};
 FILE*f=fopen(getenv("NAV_SEED"),"r");float x,y,z;int sid,si=0;std::vector<int> seedNode;
 std::vector<N> seeds;while(fscanf(f,"%d %f %f %f",&sid,&x,&y,&z)==4)seeds.push_back({x,y,z,sid,0});fclose(f);
 for(auto&s:seeds){float o;bool ok=floorAt(s.x,s.y,s.z,40,120,o);char zn[128];const char*zz=T->FindZoneName(CRuVector3(s.x,ok?o+5:s.y,s.z));
   printf("Punkt %d y %.0f Boden %s %.1f Raum %s\n",s.d,s.y,ok?"ja":"NEIN",ok?o:0.f,zz?zz:"-");
   if(ok){float gx=lroundf(s.x/G)*G,gz=lroundf(s.z/G)*G,g; if(floorAt(gx,o,gz,40,80,g)&&T->IsPathClear(CRuVector3(s.x,o+15,s.z),CRuVector3(gx,g+15,gz),FALSE))add(gx,g,gz,0,s.d);
    while(!q.empty()){int c=q.front();q.pop_front();N n=v[c];if(v.size()>1500000)break;if(n.d>=ST)continue;
     for(int a=0;a<8;a++){static const int dx[]={1,-1,0,0,1,1,-1,-1},dz[]={0,0,1,-1,1,-1,1,-1};float nx=n.x+dx[a]*G,nz=n.z+dz[a]*G,ny;
      if(!floorAt(nx,n.y,nz,20,40,ny))continue;float len=G*(a<4?1.f:1.414f);if(fabsf(ny-n.y)>len*1.2f)continue;
      if(!T->IsPathClear(CRuVector3(n.x,n.y+12,n.z),CRuVector3(nx,ny+12,nz),FALSE))continue;
      if(!T->IsPathClear(CRuVector3(nx,ny+3,nz),CRuVector3(nx,ny+28,nz),FALSE))continue;
      add(nx,ny,nz,n.d+1,n.src);}}}}
 f=fopen(getenv("NAV_OUT"),"w");for(auto&n:v){CRuCollisionQuery_Segment_Nearest W;W.m_colSegment=CRuSegment3(CRuVector3(n.x,n.y+1,n.z),CRuVector3(n.x,n.y+3000,n.z));W.m_exclusionMask=~0x00200000;W.m_ignoreBackface=FALSE;W.m_positiveHit=FALSE;W.m_collisionT=FLT_MAX;T->m_terrain->QueryCollision(&W);
  CRuVector3 p(n.x,n.y+5,n.z);fprintf(f,"%.1f %.2f %.1f %d %d %d %.0f %d %d\n",n.x,n.y,n.z,n.d,n.src,T->FindZoneID(p),W.m_positiveHit?W.m_collisionPoint.m_y-n.y:0.f,T->IsDeadZone(p)?1:0,T->IsSafeZone(p)?1:0);}fclose(f);
 printf("Knoten %zu, %lu ms\n",v.size(),GetTickCount()-t0);fflush(stdout);ExitProcess(0);return 0;}
#pragma section(".CRT$XCY",long,read)
extern "C" __declspec(allocate(".CRT$XCY")) int(*lt_p)()=run;
