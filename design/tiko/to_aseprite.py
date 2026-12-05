"""Convert TIKO's PNG faces (3x3-pixel blocks) into native-size Aseprite files.
Each file has two layers: 'body' (outline, antenna, feet - shared) and 'face' (the expression).
usage: python3 to_aseprite.py <assets/tiko dir> <out dir>"""
import os, struct, sys, zlib
from collections import Counter, deque
from PIL import Image

SRC, OUT = sys.argv[1], sys.argv[2]
FACES = ['front','happy','chad','smug','sad','sleepy','lockin','sideeye','eyebrow','panic','rage','skull']
T=(0,0,0,0)
PAL = [T,(13,13,13,255),(255,255,255,255),(154,154,154,255),(232,88,79,255),(255,194,194,255),
       (90,169,255,255),(255,216,77,255),(214,40,40,255)]
PAL_NAMES=['transparent','ink','white','grey','antenna red','blush pink','tear blue','yellow','vein red']
ANT=(232,88,79,255)

def quant(c):
    if c[3]<128: return T
    return min(PAL[1:], key=lambda p: sum((a-b)**2 for a,b in zip(p[:3],c[:3])))

def native(im):
    """3x3 blocks -> 1 pixel (majority colour), grid aligned to the antenna, best y offset."""
    W,H=im.size; p=im.load()
    red=[(x,y) for y in range(min(H,80)) for x in range(W) if p[x,y]==ANT]
    ox=min(x for x,_ in red)%3
    best=None
    for oy in (0,):   # same rows for every face, so the body lines up exactly
        w,h=(W-ox)//3,(H-oy)//3
        out=Image.new('RGBA',(w,h)); o=out.load(); bad=0
        for j in range(h):
            for i in range(w):
                cs=[quant(p[ox+3*i+a,oy+3*j+b]) for a in range(3) for b in range(3)]
                c,n=Counter(cs).most_common(1)[0]; o[i,j]=c; bad+=9-n
        if best is None or bad<best[0]: best=(bad,out,oy)
    return best[1], ox, best[2], best[0]/(W*H)

def antenna(im):
    p=im.load(); W,H=im.size
    pts=[(x,y) for y in range(min(H,25)) for x in range(W) if p[x,y]==ANT]   # antenna tip only
    return min(x for x,_ in pts), min(y for _,y in pts)

# body = front with the inside of the head wiped white
front=Image.open(f'{SRC}/front.png').convert('RGBA'); fp=front.load(); W,H=front.size
inside=set(); q=deque([(215,300)])
while q:
    x,y=q.popleft()
    if (x,y) in inside or not(0<=x<W and 0<=y<H): continue
    r,g,b,a=fp[x,y]
    if (a<200 or min(r,g,b)<120) and not (200<y<360 and 50<=x<=398): continue
    inside.add((x,y)); q.extend([(x+1,y),(x-1,y),(x,y+1),(x,y-1)])
bodyfull=front.copy(); bp=bodyfull.load()
for (x,y) in inside: bp[x,y]=(255,255,255,255)
body,_,_,_=native(bodyfull); bax,bay=antenna(body)

faces={}
for n in FACES:
    im,ox,oy,err=native(Image.open(f'{SRC}/{n}.png').convert('RGBA'))
    faces[n]=(im,antenna(im))
    print(f'{n:8s} {im.size[0]}x{im.size[1]}  grid offset ({ox},{oy})  block mismatch {err:.1%}')

def split(n, bx, by):
    """face layer = pixels that differ from the body placed at (bx,by)."""
    im,_=faces[n]; p=im.load(); w,h=im.size
    face=Image.new('RGBA',(w,h),T); f=face.load(); bp=body.load(); bw,bh=body.size; conflict=0
    for y in range(h):
        for x in range(w):
            u,v=x-bx,y-by
            b=bp[u,v] if 0<=u<bw and 0<=v<bh else T
            if p[x,y]!=b:
                if p[x,y]==T: conflict+=1
                f[x,y]=p[x,y]
    return face, conflict

# ---------- Aseprite writer (spec: github.com/aseprite/aseprite/blob/main/docs/ase-file-specs.md) ----------
def s_(t): b=t.encode(); return struct.pack('<H',len(b))+b
def chunk(typ,data): return struct.pack('<IH',len(data)+6,typ)+data
def layer(name): return chunk(0x2004, struct.pack('<HHHHHHB3s',3,0,0,0,0,0,255,b'\0'*3)+s_(name))
def palette():
    d=struct.pack('<III8s',len(PAL),0,len(PAL)-1,b'\0'*8)
    for c,nm in zip(PAL,PAL_NAMES): d+=struct.pack('<HBBBB',1,*c)+s_(nm)
    return chunk(0x2019,d)
def cel(li,im,x0,y0):
    bb=im.getbbox()
    if not bb: return b''
    c=im.crop(bb); w,h=c.size
    raw=b''.join(struct.pack('<4B',*px) for px in (c.getpixel((i,j)) for j in range(h) for i in range(w)))
    return chunk(0x2005, struct.pack('<HhhBHh5sHH',li,x0+bb[0],y0+bb[1],255,2,0,b'\0'*5,w,h)+zlib.compress(raw,9))
def linked(li,x,y,frame): return chunk(0x2005, struct.pack('<HhhBHh5sH',li,x,y,255,1,0,b'\0'*5,frame))
def tags(names):
    d=struct.pack('<H8s',len(names),b'\0'*8)
    for i,n in enumerate(names): d+=struct.pack('<HHBH6s3sB',i,i,0,0,b'\0'*6,b'\xff\xe2\x7a',0)+s_(n)
    return chunk(0x2018,d)
def frame(chunks,ms=400):
    body=b''.join(chunks); n=len([c for c in chunks if c])
    return struct.pack('<IHHH2sI',len(body)+16,0xF1FA,min(n,0xFFFF),ms,b'\0\0',n)+body
def write(path,w,h,frames):
    data=b''.join(frames)
    hdr=struct.pack('<IHHHHHIHII4sHBBhhHH84s',128+len(data),0xA5E0,len(frames),w,h,32,1,100,0,0,
                    b'\0'*4,len(PAL),1,1,0,0,16,16,b'\0'*84)
    assert len(hdr)==128
    open(path,'wb').write(hdr+data)

os.makedirs(OUT,exist_ok=True)
for n in FACES:
    im,(ax,ay)=faces[n]; bx,by=ax-bax,ay-bay
    face,conf=split(n,bx,by)
    if conf: print(f'  {n}: {conf} body pixels removed by this face; this face keeps its own full drawing')
    bodylayer=Image.new('RGBA',im.size,T)
    if not conf: bodylayer.alpha_composite(body,(bx,by))
    else: face=im
    write(f'{OUT}/{n}.aseprite',*im.size,[frame([layer('body'),layer('face'),palette(),
          cel(0,bodylayer,0,0),cel(1,face,0,0)])])

# one file with every face as a frame (tagged by name); the body cel is linked, so editing it changes all frames
A=(max(faces[n][1][0] for n in FACES), max(faces[n][1][1] for n in FACES))
CW=max(A[0]-faces[n][1][0]+faces[n][0].size[0] for n in FACES)
CH=max(A[1]-faces[n][1][1]+faces[n][0].size[1] for n in FACES)
BX,BY=A[0]-bax,A[1]-bay
frames=[]
for i,n in enumerate(FACES):
    im,(ax,ay)=faces[n]; dx,dy=A[0]-ax,A[1]-ay
    face,conf=split(n,bx:=ax-bax,by:=ay-bay)
    if conf: face=im  # draws its own body; the shared body stays underneath
    ch=[layer('body'),layer('face'),palette(),tags(FACES)] if i==0 else []
    bb=body.getbbox()
    ch+= [cel(0,body,BX,BY) if i==0 else linked(0,BX+bb[0],BY+bb[1],0), cel(1,face,dx,dy)]
    frames.append(frame(ch))
write(f'{OUT}/TIKO_all_faces.aseprite',CW,CH,frames)
print('canvas for all faces:',CW,CH)
