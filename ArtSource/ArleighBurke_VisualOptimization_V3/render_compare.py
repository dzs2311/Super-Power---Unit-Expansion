from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
root=Path(r'D:\Civ5Projects\Units\UnitExpansion')
p=root/'Super Power - Unit Expansion'/'Art'/'Units'/'General'/'8-Information'/'VLS'
out=root/'ArtSource'/'ArleighBurke_VisualOptimization_V3'
texture=np.asarray(Image.open(p/'ArleighBurkeDDG83_diff.dds').convert('RGB'))
def read(path):
 a=path.read_text().splitlines();nv=int(a[5]);nn=int(a[6+nv]);nf=int(a[7+nv+nn]);v=np.array([list(map(float,s.split()[1:6])) for s in a[6:6+nv]]);f=np.array([list(map(int,s.split()[1:4])) for s in a[8+nv+nn:8+nv+nn+nf]]);return v,f
orig=read(p/'arleighburkeddg83_vls_fwd.nb2')
v2=read(root/'ArtSource'/'ArleighBurke_VisualOptimization_V2'/'ArleighBurke_optimized.nb2')
v3=read(out/'ArleighBurke_optimized.nb2')
center=(orig[0][:,:3].max(0)+orig[0][:,:3].min(0))/2
W,H=1050,430
def render(data,d):
 v,f=data;xyz=v[:,:3]-center;uv=v[:,3:5];d=np.array(d,dtype=float);d/=np.linalg.norm(d);r=np.cross([0,0,1],d);r/=np.linalg.norm(r);up=np.cross(d,r)
 q=np.column_stack([xyz@r,xyz@up,xyz@d]);q0=np.column_stack([(orig[0][:,:3]-center)@r,(orig[0][:,:3]-center)@up]);s=min((W-80)/np.ptp(q0[:,0]),(H-25)/np.ptp(q0[:,1]));xy=q[:,:2]*s;xy[:,1]*=-1;ref=q0.copy()*s;ref[:,1]*=-1;xy+=np.array([W,H])/2-(ref.max(0)+ref.min(0))/2
 bg=np.full((H,W,3),[21,29,42],np.uint8);zb=np.full((H,W),-np.inf);norm=np.cross(xyz[f[:,1]]-xyz[f[:,0]],xyz[f[:,2]]-xyz[f[:,0]]);norm/=np.maximum(np.linalg.norm(norm,axis=1)[:,None],1e-12);light=np.array([.3,-.5,.85]);light/=np.linalg.norm(light);sh=.55+.45*np.abs(norm@light)
 for i,idx in enumerate(f):
  a,b,c=xy[idx]; x0=max(0,int(np.floor(min(a[0],b[0],c[0]))));x1=min(W-1,int(np.ceil(max(a[0],b[0],c[0]))));y0=max(0,int(np.floor(min(a[1],b[1],c[1]))));y1=min(H-1,int(np.ceil(max(a[1],b[1],c[1]))));de=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
  if x0>x1 or y0>y1 or abs(de)<1e-8:continue
  yy,xx=np.ogrid[y0:y1+1,x0:x1+1]; w0=((b[1]-c[1])*(xx+.5-c[0])+(c[0]-b[0])*(yy+.5-c[1]))/de;w1=((c[1]-a[1])*(xx+.5-c[0])+(a[0]-c[0])*(yy+.5-c[1]))/de;w2=1-w0-w1;z=w0*q[idx[0],2]+w1*q[idx[1],2]+w2*q[idx[2],2];sl=np.s_[y0:y1+1,x0:x1+1];mask=(w0>=-1e-7)&(w1>=-1e-7)&(w2>=-1e-7)&(z>zb[sl])
  if not mask.any():continue
  zb[sl][mask]=z[mask]
  u=w0*uv[idx[0],0]+w1*uv[idx[1],0]+w2*uv[idx[2],0];v=w0*uv[idx[0],1]+w1*uv[idx[1],1]+w2*uv[idx[2],1]
  ti=np.clip((u[mask]*(texture.shape[1]-1)).astype(int),0,texture.shape[1]-1);tj=np.clip((v[mask]*(texture.shape[0]-1)).astype(int),0,texture.shape[0]-1);bg[sl][mask]=np.clip(texture[tj,ti].astype(float)*sh[i]+6,0,255).astype(np.uint8)
 return Image.fromarray(bg)
views=[[1,-.55,.65],[-1,.45,.55]]
canvas=Image.new('RGB',(W*2,H*3+80),(21,29,42));draw=ImageDraw.Draw(canvas);font=ImageFont.truetype(r'C:\Windows\Fonts\segoeui.ttf',28);title=ImageFont.truetype(r'C:\Windows\Fonts\segoeuib.ttf',36)
draw.text((40,12),'CIV V | VISUAL COMPARISON - THREE VERSIONS',font=title,fill=(224,233,244))
for row,(label,data) in enumerate([('Original - 29,499 triangles',orig),('V2 - 5,063 triangles',v2),('V3 - 8,137 triangles',v3)]):
 for col,d in enumerate(views):canvas.paste(render(data,d),(col*W,70+row*H))
 draw=ImageDraw.Draw(canvas);draw.text((36,72+row*H),label,font=font,fill=(190,225,224))
canvas.save(out/'V3_Comparison.png')
print(out/'V3_Comparison.png')
