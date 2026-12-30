"""Bereitet die CC0-Scans von Poly Haven fuer das Spiel auf (siehe ../QUELLEN.md).
Aufruf: python3 aufbereiten.py <ordner mit Rohdaten>   Erwartet r/ (Flaechen, 2K), z/ (Pflanzen) und himmel.hdr"""
import sys,math,random,cv2,numpy as np
from pathlib import Path
R=Path(sys.argv[1]); O=Path(__file__).parent.parent/'tex'; random.seed(8); S=2048
IMP='''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://tex/%s.webp"

[params]

compress/mode=2
compress/high_quality=false
compress/normal_map=%d
mipmaps/generate=true
detect_3d/compress_to=0
'''
def lies(p): i=cv2.imread(str(R/p)); assert i is not None,p; return i.astype(np.float32)
def save(n,a,q=90):
    cv2.imwrite(str(O/f'{n}.webp'),np.clip(a,0,255).astype(np.uint8),[cv2.IMWRITE_WEBP_QUALITY,q]); (O/f'{n}.webp.import').write_text(IMP%(n,1 if n.endswith('_n') else 2))
# --- Flaechen: Umgebungsverdeckung anteilig in die Farbe rechnen
for n,a,g in [('gras_a','leafy_grass',2048),('gras_b','sparse_grass',2048),('wald_a','forest_leaves_02',2048),('wald_b','forest_leaves_03',2048),('kies','gravel_ground_01',1024),('beton','concrete_floor_02',1024),('fels','mossy_rock',2048),('rinde_laub','bark_brown_02',1024),('rinde_moos','jolcham_oak_bark_01',1024),('gebirge','aerial_rocks_02',2048),('holz','rough_wood',1024)]:
    d=lies(f'r/{a}__Diffuse.jpg'); ao=lies(f'r/{a}__arm.jpg')[...,2:3]/255; m=lies(f'r/{a}__nor_gl.jpg'); hw=(g,int(g*d.shape[0]/d.shape[1])); f=lambda x: cv2.resize(x,hw,interpolation=cv2.INTER_AREA)
    if n=='beton': d=d*.35+d.mean(2,keepdims=True)*.65+38
    save(n,f(d*(.4+.6*ao))); save(n+'_n',f(m),92)
d=lies('r/fir_tree_01__bark_diff.jpg'); save('rinde_fichte',cv2.resize(d*1.15,(1024,1024),interpolation=cv2.INTER_AREA)); save('rinde_fichte_n',cv2.resize(lies('r/fir_tree_01__bark_nor_gl.jpg'),(1024,1024),interpolation=cv2.INTER_AREA),92)
# --- Zusammengesetzte Aeste
class Bild:
    def __init__(s,w=S,h=S): s.c=np.zeros((h,w,3),np.float32); s.a=np.zeros((h,w),np.float32); s.n=np.zeros((h,w,3),np.float32); s.n[:]=(255,128,128)
    def kleb(s,sp,x,y,w,k,hell=1.0,ton=(1,1,1),spiegel=False):
        """Setzt Sprite sp mit dem Stielansatz auf (x,y); w ist die Wuchsrichtung im Bogenmass (0 = nach oben)."""
        c,al,n,(fx,fy)=sp
        if spiegel: c=c[:,::-1]; al=al[:,::-1]; n=n[:,::-1].copy(); n[...,2]=255-n[...,2]; fx=c.shape[1]-fx
        r=math.hypot(*al.shape)*k+3; x0,x1=max(0,int(x-r)),min(s.a.shape[1],int(x+r)); y0,y1=max(0,int(y-r)),min(s.a.shape[0],int(y+r))
        if x1<=x0 or y1<=y0: return
        co,si=math.cos(w)*k,math.sin(w)*k; M=np.float32([[co,-si,x-x0-(co*fx-si*fy)],[si,co,y-y0-(si*fx+co*fy)]]); sz=(x1-x0,y1-y0); fl=cv2.INTER_AREA if k<.5 else cv2.INTER_LINEAR
        # Vor starkem Verkleinern glaetten, sonst flimmern Nadeln
        g=lambda q: cv2.warpAffine(cv2.GaussianBlur(q,(0,0),max(.01,.32/k-.2)) if k<.8 else q,M,sz,flags=cv2.INTER_LINEAR)
        ca,aa,na=g(c*al[...,None]),g(al),g(n); aa=np.clip(aa*1.15,0,1); ca=ca/np.maximum(g(al),1e-3)[...,None]*hell*np.float32(ton)
        nx,ny=na[...,2]-128,na[...,1]-128; cw,sw=math.cos(w),math.sin(w); na=np.dstack([na[...,0],128+(-nx*sw+ny*cw),128+(nx*cw+ny*sw)])
        m=aa[...,None]; q=(slice(y0,y1),slice(x0,x1)); s.c[q]=s.c[q]*(1-m)+ca*m; s.n[q]=s.n[q]*(1-m)+na*m; s.a[q]=s.a[q]*(1-aa)+aa
    def ast(s,p,q,b0,farbe):
        for i in range(24):
            t=i/24; a=[p[j]+(q[j]-p[j])*t for j in(0,1)]; b=[p[j]+(q[j]-p[j])*(t+1/24) for j in(0,1)]; w=max(1,int(b0*(1-.75*t)))
            cv2.line(s.c,tuple(map(int,a)),tuple(map(int,b)),farbe,w,cv2.LINE_AA); cv2.line(s.a,tuple(map(int,a)),tuple(map(int,b)),1.0,w,cv2.LINE_AA)
    def raus(s,n):
        c=s.c*(s.a>.02)[...,None]; w=(s.a>.02).astype(np.float32); f=c.copy(); g=w.copy()
        for r in (2,5,12,30,80,200): # Farbe in transparente Bereiche ziehen, damit Mipmaps keine Saeume zeigen
            b=cv2.GaussianBlur(c,(0,0),r); bw=cv2.GaussianBlur(w,(0,0),r); m=(g<.5)&(bw>.004); f[m]=b[m]/bw[m][...,None]; g[m]=1
        f[g<.5]=c[w>0].mean(0); save(n,np.dstack([f,s.a*255]),90); save(n+'_n',s.n,92)
def sprite(p,x,y,w,h,fuss=None,schwelle=True,nah=1):
    d,a,n=[lies(f'z/{p[0]}__{k}.jpg')[y:y+h,x:x+w] for k in p[1:]]; a=a[...,0]/255
    if schwelle: # nur die groesste zusammenhaengende Form behalten
        l,_num=cv2.connectedComponents(cv2.dilate((a>.35).astype(np.uint8),np.ones((nah,nah))))[::-1]; z=np.bincount(l.ravel()); z[0]=0; m=cv2.dilate((l==z.argmax()).astype(np.uint8),np.ones((5,5))); a=a*m
    if fuss is None: yy,xx=np.nonzero(a>.4); u=yy.max(); fuss=(float(np.median(xx[yy>u-8])),float(u))
    return d,a,n,fuss
ZW=('fir_tree_01','twig_diff','twig_alpha','twig_nor_gl'); zweige=[sprite(ZW,*q) for q in [(1332,78,593,681),(383,91,499,551),(621,815,703,777),(1294,922,671,782)]]
b=Bild(); L=S*.93; x0=S/2
def fichte(x,y,w,L,tiefe):
    X,Y=x+math.sin(w)*L,y-math.cos(w)*L; b.ast((x,y),(X,Y),16 if tiefe else 7,(48,62,78)); n=int(L/(74 if tiefe else 62)); T=[]
    for i in range(n):
        t=(i+.6)/n; px,py=x+(X-x)*t,y+(Y-y)*t
        for s in(-1,1):
            if tiefe and .04<t<.86: T.append((px,py,w+s*random.uniform(.72,.95),L*.44*(1-t)**.75*random.uniform(.8,1.1)))
            else: b.kleb(random.choice(zweige),px,py,w+s*random.uniform(.45,.8),random.uniform(.17,.25),random.uniform(.75,1.15),spiegel=random.random()<.5)
    for a in T: fichte(*a,0)
    b.kleb(random.choice(zweige),X-math.sin(w)*30,Y+math.cos(w)*30,w,.26,1.15)
fichte(x0,S-16,0,L*.93,1); b.raus('ast_fichte')
BL=('island_tree_02','leaves_diff','leaves_alpha','leaves_nor_gl'); B=[sprite(BL,*q) for q in [(30,38,271,1011),(334,38,360,768),(1056,98,277,648),(441,1178,289,870),(32,1286,344,762)]]
# Der lange Stiel des ersten Blatts stoert beim Setzen
B[0]=(*B[0][:3],(150.,760.))
def klein(sp,k): c,al,n,(x,y)=sp; f=lambda q: cv2.resize(q,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); return f(c),f(al),f(n),(x*k,y*k)
def laub(name,k0,ton,dichte):
    global b; b=Bild(); P=[]; v=k0*1.2; Bk=[klein(q,v) for q in B]
    def zweig(x,y,w,L,t):
        n=13
        for i in range(n):
            w+=random.uniform(-.15,.15); X,Y=x+math.sin(w)*L/n,y-math.cos(w)*L/n; b.ast((x,y),(X,Y),(3,7,14)[t],(44,58,74)); x,y=X,Y
            if t and i in(1,2,3,4,5,6,7,8,9,10) and random.random()<(.9 if t>1 else .5): zweig(x,y,w+random.choice((-1,1))*random.uniform(.5,1.05),L*.54,t-1)
            if t<2:
                for s in(-1,1):
                    if random.random()<dichte: P.append((x,y,w+s*random.uniform(.45,1.3)))
    zweig(S/2,S-20,0,S*.66,2); random.shuffle(P)
    for i,(x,y,w) in enumerate(P):
        if 150<x<S-150 and y>170: h=random.uniform(.72,1.12)*(.72+.34*i/len(P)); b.kleb(random.choice(Bk),x,y,w,k0/v*random.uniform(.75,1.15),h,ton,random.random()<.5)
    print(name,len(P)); b.raus(name)
laub('laub_a',.135,(.72,1.0,.74),.95); laub('laub_b',.11,(.62,1.08,.86),.95)
# --- Grasbueschel nebeneinander: 4 Felder je 512 x 512
G=('grass_medium_01','Diffuse','Alpha','nor_gl'); K=[(397,1516,590,318),(485,1816,544,190),(1177,1762,444,236),(1195,1546,455,205)]; b=Bild(2048,512)
for i,q in enumerate(K): d,a,n,_=sprite(G,*q,fuss=(0,0),nah=7); k=min(500/q[2],500/q[3]); b.kleb((d,a,n,(q[2]/2,q[3]-1)),256+i*512,511,0,k)
b.raus('grasbueschel')
# --- Modelltexturen: Farbe mit Transparenz
for n,a in [('farn','fern_02'),('loewenzahn','dandelion_01'),('scharbockskraut','celandine_01'),('staude','shrub_03')]:
    d=lies(f'z/{a}__Diffuse.jpg'); al=lies(f'z/{a}__Alpha.jpg')[...,:1]; save(n,cv2.resize(np.dstack([d,al]),(1024,1024),interpolation=cv2.INTER_AREA)); save(n+'_n',cv2.resize(lies(f'z/{a}__nor_gl.jpg'),(1024,1024),interpolation=cv2.INTER_AREA),92)
for n,a in [('moosfels_a','rock_moss_set_01'),('moosfels_b','rock_moss_set_02'),('stumpf','tree_stump_01'),('totholz','dead_tree_trunk')]: save(n,lies(f'z/{a}__Diffuse.jpg')); save(n+'_n',lies(f'z/{a}__nor_gl.jpg'),92)
