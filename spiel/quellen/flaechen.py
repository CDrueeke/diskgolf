"""Erzeugt prozedurale Texturen nach quellen/tex. Das Spiel nutzt davon ground, water_n, sign und disc0 bis disc2 (als WebP in ../tex)."""
import numpy as np, math, random
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
O=Path(__file__).parent/"tex"; O.mkdir(exist_ok=True); rng=np.random.default_rng(4); random.seed(4)
def noise(n,beta,ax=1.0,ay=1.0):
    fx=np.fft.fftfreq(n)[None,:]*n*ax; fy=np.fft.fftfreq(n)[:,None]*n*ay
    f=np.sqrt(fx**2+fy**2); f[0,0]=1
    s=np.fft.fft2(rng.standard_normal((n,n)))/f**beta; s[0,0]=0
    r=np.real(np.fft.ifft2(s)); r=(r-r.mean())/r.std(); return r
def norm01(a): return np.clip((a+2.5)/5,0,1)
def normal(h,s):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s; dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s
    l=np.sqrt(dx**2+dy**2+1); return np.stack([(-dx/l+1)/2,(dy/l+1)/2,(1/l+1)/2],-1)
def save(a,n): Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).save(O/n)
def mix(a,b,t): return np.array(a)*(1-t[...,None])+np.array(b)*t[...,None]
N=1024
# Rinde
h=noise(N,1.1,.22,1.0)*.8+noise(N,.8,.5,1)*.35; cr=np.clip(1-np.abs(h)*1.6,0,1)
save(mix((.30,.24,.185),(.085,.065,.05),cr)*(.85+.3*norm01(noise(N,1)))[...,None],"bark.png"); save(normal(h-cr*1.2,.8),"bark_n.png")
b=noise(N,.95,1,.12)*np.clip(norm01(noise(N,1.2))*1.7,0,1.4); d=np.clip((b-1.0)*2.5,0,1)
save(mix((.80,.78,.73),(.10,.09,.08),d)*(.86+.22*norm01(noise(N,1.1)))[...,None],"birch.png")
# Boden: R grob, G fein, B Koernung
save(np.stack([norm01(noise(N,1.5)),norm01(noise(N,.9)),norm01(noise(N,.25))],-1),"ground.png")
g=noise(N,.7); save(normal(g,.35),"ground_n.png")
g=noise(N,1.7); save(normal(g,1.6),"water_n.png")
r=noise(N,1.3); save(mix((.36,.35,.32),(.55,.53,.49),norm01(r))*(.7+.5*norm01(noise(N,.6)))[...,None],"rock.png"); save(normal(r,1.3),"rock_n.png")
def finish(im,name):
    a=np.asarray(im).astype(float); base=a.copy(); al=a[...,3:]/255
    acc=a[...,:3]*al; w=al.copy()
    for rad in (3,9,30,90):
        m=np.dstack([np.asarray(Image.fromarray((acc[...,i]).clip(0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(rad))) for i in range(3)]).astype(float)
        ww=np.asarray(Image.fromarray((w[...,0]*255).astype('uint8')).filter(ImageFilter.GaussianBlur(rad))).astype(float)[...,None]/255
        fill=ww>.02; col=np.where(fill,m/np.maximum(ww,.02),0); need=(w<.02)&fill
        acc=np.where(need,col,acc); w=np.where(need,1,w)
    out=np.dstack([acc.clip(0,255),base[...,3]]).astype('uint8'); Image.fromarray(out,'RGBA').save(O/name)
S=2048
def leaf(d,x,y,a,L,W,c):
    p=[];q=[]
    for i in range(13):
        t=i/12; w=W*math.sin(math.pi*t**.8)**.85
        px=x+math.cos(a)*L*t; py=y+math.sin(a)*L*t; nx,ny=-math.sin(a),math.cos(a)
        p.append((px+nx*w,py+ny*w)); q.append((px-nx*w,py-ny*w))
    e=(x+math.cos(a)*L,y+math.sin(a)*L); dk=tuple(int(v*.82) for v in c)
    d.polygon(p+[(x,y)],fill=c+(255,)); d.polygon(q+[(x,y)],fill=dk+(255,))
    d.line([(x,y),e],fill=tuple(min(255,int(v*1.3)) for v in c)+(255,),width=3)
def cluster(name,cols):
    im=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(im)
    def twig(x,y,a,L,dep):
        n=9; pts=[(x,y)]
        for i in range(n):
            a+=random.uniform(-.16,.16); x+=math.cos(a)*L/n; y+=math.sin(a)*L/n; pts.append((x,y))
            if dep>0 and i in(1,2,4,5,7): twig(x,y,a+random.choice((-1,1))*random.uniform(.5,1.0),L*.55,dep-1)
            if dep<2:
                for s in(-1,1):
                    c=random.choice(cols); v=random.uniform(.75,1.15)
                    leaves.append((x,y,a+s*random.uniform(.5,1.2),random.uniform(95,150),random.uniform(30,44),tuple(min(255,int(k*v)) for k in c)))
        d.line(pts,fill=(62,48,34,255),width=5+dep*5)
    leaves=[]; twig(S/2,S-30,-math.pi/2,S*.74,2)
    random.shuffle(leaves)
    for l in leaves:
        if 130<l[0]<S-130 and 130<l[1]: leaf(d,*l)
    finish(im.resize((1024,1024),Image.LANCZOS),name)
cluster("leaf_green.png",[(82,112,38),(96,124,44),(70,100,34),(112,136,52)])
cluster("leaf_autumn.png",[(196,120,30),(210,146,42),(176,82,28),(150,130,44),(206,96,30)])
def frond(name,cols,dens,ln):
    im=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(im)
    def tw(x,y,a,L,dep):
        n=int(L/dens); x0,y0=x,y
        for i in range(n):
            t=i/n; x+=math.cos(a)*L/n; y+=math.sin(a)*L/n; a+=random.uniform(-.012,.012)
            for s in(-1,1):
                aa=a+s*random.uniform(.55,.95); l=ln*random.uniform(.7,1.1)*(1-.45*t); c=random.choice(cols); v=random.uniform(.65,1.2)
                d.line([(x,y),(x+math.cos(aa)*l,y+math.sin(aa)*l)],fill=tuple(min(255,int(k*v)) for k in c)+(255,),width=7)
            if dep and i%max(1,int(n/15))==2:
                for s in(-1,1): tw(x,y,a+s*random.uniform(.75,.95),L*.47*(1-t*.86),dep-1)
        d.line([(x0,y0),(x,y)],fill=(74,54,36,255),width=6+dep*5)
    tw(S/2,S-20,-math.pi/2,S*.93,1); finish(im.resize((1024,1024),Image.LANCZOS),name)
frond("spruce.png",[(38,66,36),(48,78,42),(30,56,34),(60,90,48)],11,62)
def fern(name):
    im=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(im); y=S-20
    for i in range(30):
        t=i/30; y=S-20-t*S*.95; L=S*.42*math.sin(math.pi*(.10+.90*t)**.6)*(1 if t>.08 else .4)
        for s in(-1,1):
            for j in range(int(L/22)):
                u=j*22/max(L,1); x=S/2+s*j*22; yy=y-u*L*.32; w=44*(1-u)**.7+8; v=random.uniform(.8,1.15)
                for q in(-1,1): leaf(d,x,yy,q*math.pi/2+s*-.4*q,w,11,tuple(int(k*v) for k in (74,112,42)))
    d.line([(S/2,S),(S/2,40)],fill=(90,110,50,255),width=12); finish(im.resize((1024,1024),Image.LANCZOS),name)
fern("fern.png")
# Scheibenpraegungen (eigene Motive)
def stamp(name,base,ink,kind):
    im=Image.new('RGB',(S,S),base); d=ImageDraw.Draw(im); c=S/2
    def ring(r,w): d.ellipse([c-r,c-r,c+r,c+r],outline=ink,width=w)
    if kind==0:
        for i in range(9):
            pts=[(c-560+k*28,c-250+i*62+math.sin(k/40*6.28+i*.45)*70*(1-i*.05)) for k in range(41)]
            d.line(pts,fill=ink,width=26-i*2,joint='curve')
        ring(660,14)
    if kind==1:
        for i in range(24):
            a=i*math.tau/24; r0,r1=250,600 if i%2 else 470
            d.polygon([(c+math.cos(a-.05)*r0,c+math.sin(a-.05)*r0),(c+math.cos(a+.05)*r0,c+math.sin(a+.05)*r0),(c+math.cos(a)*r1,c+math.sin(a)*r1)],fill=ink)
        d.ellipse([c-200,c-200,c+200,c+200],fill=ink)
    if kind==2:
        d.polygon([(c-560,c+280),(c-170,c-330),(c+30,c-20),(c+170,c-200),(c+560,c+280)],fill=ink)
        d.polygon([(c-170,c-330),(c-270,c-175),(c-190,c-120),(c-120,c-190),(c-75,c-165)],fill=base); ring(690,18)
    im.save(O/name)
stamp("disc0.png",(226,74,30),(250,236,214),0); stamp("disc1.png",(236,196,40),(34,42,60),1); stamp("disc2.png",(44,132,190),(240,246,250),2)
im=Image.new('RGB',(900,1200),(24,58,44)); d=ImageDraw.Draw(im)
d.polygon([(330,1010),(300,700),(360,420),(520,190),(640,210),(620,420),(560,700),(520,1010)],fill=(120,160,82)); d.ellipse([110,440,330,800],fill=(86,146,176)); d.line([(430,960),(440,640),(570,270)],fill=(255,255,255),width=9); d.ellipse([540,240,600,300],fill=(240,190,40)); d.rectangle([395,950,465,1040],fill=(210,210,205))
from PIL import ImageFont
F="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
try: d.text((60,50),"4",font=ImageFont.truetype(F,190),fill=(255,255,255)); d.text((60,1080),"PAR 3   97 m",font=ImageFont.truetype(F,64),fill=(255,255,255))
except OSError: pass
im.save(O/"sign.png")
