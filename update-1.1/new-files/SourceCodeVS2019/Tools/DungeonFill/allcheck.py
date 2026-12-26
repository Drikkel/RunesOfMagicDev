import re,glob,sys,subprocess,os,collections
R='C:/Runewaker/Resource/luascript/';new=sys.argv[1:]
strip=lambda t:re.sub(r'"(?:\\.|[^"\\\n])*"',' "" ',re.sub(r'--[^\n]*','',re.sub(r'--\[\[.*?\]\]','',t,flags=re.S)))
defs=collections.defaultdict(set);called=set();glob_=set()
for f in glob.glob(R+'*.lua'):
    if os.path.basename(f) in map(os.path.basename,new):continue
    t=strip(open(f,'rb').read().decode('latin1')).lower()
    for m in re.finditer(r'\bfunction\s+([\w.:]+)',t):defs[m[1]].add(os.path.basename(f))
    called|=set(re.findall(r'(\w+)\s*\(',t));glob_|=set(re.findall(r'\b(\w+)\b',t))
nd=collections.defaultdict(list)
for f in new:
    raw=open(f,encoding='utf8').read();t=strip(raw).lower()
    for m in re.finditer(r'\bfunction\s+([\w.:]+)',t):nd[m[1]].append(os.path.basename(f))
for k,v in nd.items():
    if len(v)>1 or k in defs:print('DOUBLE',k,v,defs.get(k))
kw=set('if and or not while for function return elseif then until in do end local'.split())
for f in new:
    raw=open(f,encoding='utf8').read();t=strip(raw).lower();loc=set(re.findall(r'local\s+function\s+(\w+)',t))
    for w in sorted(set(re.findall(r'(?<![.\w:])(\w+)\s*\(',t))-kw-loc):
        if w not in nd and w not in defs:print('not in lua:',os.path.basename(f),w,'used by others' if w in called else 'NEVER USED ELSEWHERE')
    for w in sorted(set(re.findall(r'\b((?:em_|rufusion_|c_)\w+)\b',t))):
        if w not in glob_:print('unknown constant',os.path.basename(f),w)
    for s in sorted(set(re.findall(r'"((?:Lua|Z\d\d|Npc)_\w+)"',raw,re.I))):
        if s.lower() not in nd and s.lower() not in defs and not re.search(r'EVENT|QUEST|_Q\d|FAYT',s):print('string name?',os.path.basename(f),s)
