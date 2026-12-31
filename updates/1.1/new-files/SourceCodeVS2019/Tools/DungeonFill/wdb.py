import struct,re,sys
class W:
    def __init__(s,f):
        s.f=open(f,'rb');h=s.f.read(28);p,n,a=struct.unpack('<iii',h[16:28]);s.t={}
        s.f.seek(p);b=s.f.read(272*n)
        for i in range(n):
            r=b[i*272:i*272+272];nm=r[:256].split(b'\0')[0].decode('latin1');s.t[nm]=struct.unpack('<iiii',r[256:])
    def idx(s,nm):
        k,p,n,a=s.t[nm];s.f.seek(p);b=s.f.read((k+12)*n);d={}
        for i in range(n):
            r=b[i*(k+12):(i+1)*(k+12)];d.setdefault(r[:k],struct.unpack('<iii',r[k:]))
        return d
    def get(s,e): s.f.seek(e[0]);return s.f.read(e[1])
def zones(w):
    out={}
    if 'world_zone_descriptors' not in w.t:return None
    for k,e in w.idx('world_zone_descriptors').items():
        z=struct.unpack('<i',k)[0];d=w.get(e);p=-1;hit=None
        while True:
            p=d.find(k,p+1)
            if p<0 or p>200:break
            n=struct.unpack('<i',d[p+4:p+8])[0]
            if 0<n<80 and d[p+8+n-1:p+8+n]==b'\0' and all(31<c<127 for c in d[p+8:p+7+n]):
                q=p+8+n;ver=struct.unpack('<i',d[16:20])[0];par=struct.unpack('<i',d[p-4:p])[0]
                if ver>3:q+=4
                hit=(par,d[p+8:p+7+n].decode(),tuple(round(v,1) for v in struct.unpack('<3f',d[q:q+12])));break
        out[z]=hit or ('?',len(d))
    return out
if __name__=='__main__':
    for f in sys.argv[1:]:
        try:w=W(f)
        except Exception as x: print(f,'ERR',x);continue
        z=zones(w);print('##',f.split('/')[-1],{k:v[2] for k,v in w.t.items()} if len(sys.argv)<4 else '')
        print('  ',z if z is None or len(z)<12 else list(z.items())[:12], len(z or ()))
