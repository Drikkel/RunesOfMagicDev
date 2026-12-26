import re,sys,collections
for p in sys.argv[1:]:
    s=open(p,encoding='latin1').read()
    s=re.sub(r'--\[\[.*?\]\]','',s,flags=re.S)
    s=re.sub(r'"(\\.|[^"\\\n])*"|\'(\\.|[^\'\\\n])*\'',lambda m:'""',s); s=re.sub(r'--[^\n]*','',s)
    d=collections.defaultdict(collections.Counter)
    for m in re.finditer(r'[A-Za-z_]\w*',s): d[m[0].lower()][m[0]]+=1
    for k,v in d.items():
        if len(v)>1: print(p.split('/')[-1],dict(v))
