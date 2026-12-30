"""Himmel: Sonne auf die Lichtrichtung des Spiels drehen und ihren Kern daempfen (das Sonnenlicht kommt aus der Szene)."""
import cv2,numpy as np,sys,math
from pathlib import Path
a=cv2.imread(sys.argv[1],cv2.IMREAD_UNCHANGED); h,w=a.shape[:2]; l=cv2.GaussianBlur(a.sum(2),(0,0),4); y,x=np.unravel_index(l.argmax(),l.shape)
print('Sonnenhoehe %.1f Grad'%(90-180*y/h)); ziel=(-138/360+.5)*w; a=np.roll(a,int(round(ziel-x)),1); a=np.minimum(a,12.0)
r=a[int(h*.47):int(h*.495)].mean((0,1)); print('Horizont RGB',r[::-1].round(3),'Zenit',a[:h//6].mean((0,1))[::-1].round(3)); O=Path(__file__).parent.parent/'tex'; cv2.imwrite(str(O/'himmel.hdr'),a)
(O/'himmel.hdr.import').write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://tex/himmel.hdr"\n\n[params]\n\ncompress/mode=2\ncompress/hdr_compression=1\nmipmaps/generate=false\ndetect_3d/compress_to=0\n')
