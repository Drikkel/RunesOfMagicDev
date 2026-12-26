import re,sys,glob,os
src,dst=sys.argv[1:3]; os.makedirs(dst,exist_ok=True)
tok=re.compile(r'--\[\[.*?\]\]|--[^\n]*|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|\[\[.*?\]\]|[A-Za-z_]\w*',re.S)
for p in glob.glob(src+'/BossForge_*.lua'):
    s=open(p,encoding='latin1',newline='').read()
    s=tok.sub(lambda m:m[0] if m[0][0] in '-"\'[' else m[0].lower(),s)
    open(dst+'/'+os.path.basename(p),'w',encoding='latin1',newline='').write(s)
t=open('C:/RunesOfMagicDev/SourceCodeVS2019/Tools/DungeonFill/test.lua',encoding='latin1').read()
t=t.replace('C:/Runewaker/Resource/LuaScript/BossForge_Runtime.lua',dst+'/BossForge_Runtime.lua').replace('dofile("BossForge_"..id..".lua")',f'dofile("{dst}/BossForge_"..id..".lua")')
t=t.replace('local waits=0','function PlayMotion()end\nsetmetatable(_G,{__index=function(t,k) if type(k)~="string" then return end k=k:lower() for n,v in pairs(t) do if type(n)=="string" and n:lower()==k then return v end end end})\nlocal waits=0')
t=t.replace('o.org~=105651','o.org~=105651 and o.org~=108322')
open(dst+'/test.lua','w',encoding='latin1').write(t)
