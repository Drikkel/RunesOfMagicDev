import sys,struct,zlib,pickle
import numpy as np
z=int(sys.argv[1]);B=sys.argv[2];F=2
R={35:(-7485,6450,7492,-4793),36:(-7065,6195,6735,-4155),37:(-7680,5302,6180,-5070),38:(-5745,4470,7680,-5595)}[z]
TL=pickle.load(open(B+'/tiles.pkl','rb'));im=np.zeros((768,1024,3),np.uint8)
for i in range(1,13):
    H,d=TL[z,i];a=np.frombuffer(d[:262144],np.uint8).reshape(256,256,4)[:,:,2::-1];r,c=(i-1)//4,(i-1)%4;im[r*256:r*256+256,c*256:c*256+256]=a
im=im.repeat(F,0).repeat(F,1);sx=1024*F/(R[2]-R[0]);sz=768*F/(R[1]-R[3])
P=[l.rstrip('\n').split('\t') for l in open(f'{B}/out/place_{z}.tsv')]
if z==35:P+=[(p[0],0,*p[1:4],0,'','old') for p in(l.strip().split('|') for l in open(B+'/old35.txt') if l.strip())]
C={'monster':[255,40,40],'official':[255,200,0],'npc':[60,160,255],'object':[255,255,255],'special':[255,60,255],'old':[0,255,120]}
xs=[];ys=[]
for p in P:
    a,b=int((float(p[2])-R[0])*sx),int((R[1]-float(p[4]))*sz);xs.append(a);ys.append(b)
    im[b-3:b+4,a-3:a+4]=0;im[b-2:b+3,a-2:a+3]=C[p[7]]
im=im[max(0,min(ys)-60):max(ys)+60,max(0,min(xs)-60):max(xs)+60];H,W=im.shape[:2]
ch=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
open(f'{B}/over{z}.png','wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',W,H,8,2,0,0,0))+ch(b'IDAT',zlib.compress(b''.join(b'\0'+im[r].tobytes() for r in range(H))))+ch(b'IEND',b''));print(z,W,H)
