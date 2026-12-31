import sys,struct,zlib,collections,colorsys
import numpy as np
S=0.17;X0,X1,Z0,Z1=-4400,3600,-4400,4400
W,H=int((X1-X0)*S),int((Z1-Z0)*S);im=np.full((H,W,3),18,np.uint8)
def px(x,z):return int((x-X0)*S),int((Z1-z)*S)
N=[tuple(map(float,l.split())) for l in open('nodes.txt')]
print(collections.Counter(int(n[4]) for n in N),collections.Counter(int(n[5]) for n in N))
ys=[n[1] for n in N];lo,hi=min(ys),max(ys);print('y',lo,hi,'x',min(n[0] for n in N),max(n[0] for n in N),'z',min(n[2] for n in N),max(n[2] for n in N))
src=sorted({int(n[4]) for n in N})
for x,y,z,d,s,zo in N:
    a,b=px(x,z);t=(y-lo)/(hi-lo);c=colorsys.hsv_to_rgb(src.index(int(s))*0.17%1,0.6,0.35+0.6*t)
    if 0<=a<W-6 and 0<=b<H-6:im[max(b-3,0):b+4,max(a-3,0):a+4]=[int(v*255) for v in c]
F={'0':'757','1':'262','2':'717','3':'717','4':'551','5':'747','6':'757','7':'711','8':'757','9':'757'}
D={'0':'111101101101111','1':'010110010010111','2':'111001111100111','3':'111001111001111','4':'101101111001001','5':'111100111001111','6':'111100111101111','7':'111001001001001','8':'111101111101111','9':'111101111001111','-':'000000111000000'}
def txt(s,a,b,c,k=2):
    for ch in s:
        g=D[ch]
        for r in range(5):
            for q in range(3):
                if g[r*3+q]=='1':im[b+r*k:b+r*k+k,a+q*k:a+q*k+k]=c
        a+=4*k
for l in open(sys.argv[1]):
    i,x,y,z=l.split()[:4];a,b=px(float(x),float(z));im[b-4:b+5,a-4:a+5]=[255,255,255];txt(i[-3:],a+7,b-5,[255,255,0])
for g in range(-4000,3001,1000):
    a,b=px(g,Z1);txt(str(g),min(a,W-50),4,[120,200,255]);im[:,a]=im[:,a]//2+30
    a,b=px(X0,g);txt(str(g),2,b+2,[120,200,255]);im[b,:]=im[b,:]//2+30
raw=b''.join(b'\0'+im[r].tobytes() for r in range(H));ch=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
open(sys.argv[2],'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',W,H,8,2,0,0,0))+ch(b'IDAT',zlib.compress(raw))+ch(b'IEND',b''))
