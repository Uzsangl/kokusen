# 1枚のスプライトシートを、緑の背景を抜いてコマに切り分ける。
# 使い方: python3 slice.py <シート> <列> <行> <基準のコマ> <出力の頭> [マスの大きさ 横ずらし 縦ずらし 体の大きさの倍率]
# 基準のコマ(img/dot/kaji_b_1.webp)と同じ足の位置・背丈にそろえる。scipy が要る(pip install scipy)
import sys
from PIL import Image
import numpy as np
from scipy import ndimage
src,cols,rows,refp,outp=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],sys.argv[5]
CW,OX,OY=(int(sys.argv[6]),int(sys.argv[7]),int(sys.argv[8])) if len(sys.argv)>8 else (None,0,0)
im=np.array(Image.open(src).convert('RGB')).astype(float); H,W,_=im.shape
r,g,b=im[...,0],im[...,1],im[...,2]; mx=np.maximum(r,b); ex=np.clip(g-mx,0,255)
a=np.clip(1-ex/235,0,1); a[ex<18]=1
key=np.array([0,255,0.]); aa=np.maximum(a,1e-3)[...,None]; col=np.clip((im-(1-aa)*key)/aa,0,255)
solid=a>0.05; lab,n=ndimage.label(solid); sz=ndimage.sum(np.ones_like(solid),lab,range(1,n+1)); a=a*np.isin(lab,1+np.where(sz>40)[0])
cw,ch=W/cols,H/rows; frames=[]
for row in range(rows):
  for c in range(cols):
    x0,x1=round(c*cw),round((c+1)*cw);y0,y1=round(row*ch),round((row+1)*ch)
    o=np.zeros((y1-y0,x1-x0,4),np.uint8);o[...,:3]=col[y0:y1,x0:x1];o[...,3]=(a[y0:y1,x0:x1]*255).astype(np.uint8);frames.append(Image.fromarray(o))
R=Image.open(refp); CW=CW or R.size[0]; ref=np.array(R)[...,3]>40; ry=np.where(ref.any(1))[0]; rx=np.where(ref.any(0))[0]
f0=np.array(frames[0])[...,3]>40; fy=np.where(f0.any(1))[0]; fx=np.where(f0.any(0))[0]
s=(ry.max()-ry.min())/(fy.max()-fy.min())*(float(sys.argv[9]) if len(sys.argv)>9 else 1); rcx=(rx.min()+rx.max())/2+OX; fcx=(fx.min()+fx.max())/2
print('scale',round(s,3),'frames',len(frames))
for i,f in enumerate(frames):
  fw,fh=f.size; sf=f.resize((round(fw*s),round(fh*s)),Image.LANCZOS)
  out=Image.new('RGBA',(CW,CW),(0,0,0,0)); out.paste(sf,(round(rcx-fcx*s),round(ry.max()+OY-fy.max()*s)),sf)
  out.save(f'{outp}{i+1}.webp','WEBP',quality=90,alpha_quality=100,method=6)
