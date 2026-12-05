"""Split TIKO_all_faces.aseprite (one face per tagged frame) into one .aseprite per face, keeping the body/face layers."""
import struct, zlib, sys, os
from PIL import Image
src,out=sys.argv[1],sys.argv[2]
# reuse the writer from to_aseprite.py
code=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'to_aseprite.py')).read()
w_start=code.index('# ---------- Aseprite writer'); w_end=code.index('os.makedirs(OUT')
g={'struct':struct,'zlib':zlib}
exec(code[code.index('T=(0,0,0,0)'):code.index('def quant')],g); exec(code[w_start:w_end],g)
b=open(src,'rb').read(); nf,W,H=struct.unpack_from('<HHH',b,6)
off=128; layers=[]; tags=[]; frames=[]
for fi in range(nf):
    fsize,_,old,_,_,n=struct.unpack_from('<IHHH2sI',b,off); n=n or old; p=off+16; cels={}
    for _ in range(n):
        csz,ct=struct.unpack_from('<IH',b,p); d=b[p+6:p+csz]
        if ct==0x2004: ln,=struct.unpack_from('<H',d,16); layers.append(d[18:18+ln].decode())
        elif ct==0x2005:
            li,x,y,op,typ,z=struct.unpack_from('<HhhBHh',d,0)
            if typ in (0,2):
                cw,chh=struct.unpack_from('<HH',d,16); raw=d[20:]
                if typ==2: raw=zlib.decompress(raw)
                cels[li]=(x,y,Image.frombytes('RGBA',(cw,chh),raw[:cw*chh*4]))
            elif typ==1: cels[li]=('link',struct.unpack_from('<H',d,16)[0])
        elif ct==0x2018:
            nt,=struct.unpack_from('<H',d,0); q=10
            for _ in range(nt):
                fr,to=struct.unpack_from('<HH',d,q); q+=17; ln,=struct.unpack_from('<H',d,q)
                tags.append((d[q+2:q+2+ln].decode(),fr)); q+=2+ln
        p+=csz
    frames.append(cels); off+=fsize
FILE={'raised brow':'raised_brow','dissapointed':'disappointed'}
for name,fr in tags:
    cels={li:(frames[c[1]][li] if c[0]=='link' else c) for li,c in frames[fr].items()}
    full=Image.new('RGBA',(W,H))
    for li in sorted(cels): x,y,im=cels[li]; full.alpha_composite(im,(x,y))
    x0,y0,x1,y1=full.getbbox()
    chunks=[g['layer'](n) for n in layers]+[g['palette']()]
    for li in sorted(cels):
        x,y,im=cels[li]; chunks.append(g['cel'](li,im,x-x0,y-y0))
    fn=FILE.get(name,name.replace(' ','_'))
    g['write'](f'{out}/{fn}.aseprite',x1-x0,y1-y0,[g['frame'](chunks)]); print(fn,(x1-x0,y1-y0))
