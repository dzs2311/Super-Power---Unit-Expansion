import json,numpy as np
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
p=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\IronCavalry_VisualOptimization')
data=json.loads((p/'original_rest.json').read_text()); tex=[np.asarray(Image.open(p/t).convert('RGB')) for t in ['0.warhorse_beiwei_b.dds','1.charger_iron_cavalry.dds','2.szj_armor.dds','3.szj_cloth.dds','4.sg_swordb.dds','5.szj_hand.dds','6.szj_helmet.dds','7.Halberdier_China.dds','8.szj_pibo.dds']]
meshes=[(np.array(m['vertices'])[:,[0,2,1]]*np.array([1,-1,1]),np.array([t[0] for t in m['triangles']]),np.array([t[1] for t in m['triangles']])) for m in data]
def render(ids,d,W,H,wire=False):
 allv=np.concatenate([meshes[i][0] for i in ids]);center=(allv.min(0)+allv.max(0))/2;d=np.array(d,dtype=float);d/=np.linalg.norm(d);r=np.cross([0,0,1],d);r/=np.linalg.norm(r);up=np.cross(d,r)
 a0=allv-center;ref=np.column_stack([a0@r,a0@up]);scale=min((W-34)/max(1,np.ptp(ref[:,0])),(H-40)/max(1,np.ptp(ref[:,1])));ref[:,1]*=-1;shift=np.array([W,H])/2-(ref.max(0)+ref.min(0))*scale/2
 bg=np.full((H,W,3),[21,29,42],np.uint8);zb=np.full((H,W),-np.inf)
 for mi in ids:
  v,f,uv=meshes[mi];xyz=v-center;q=np.column_stack([xyz@r,xyz@up,xyz@d]);xy=q[:,:2]*scale;xy[:,1]*=-1;xy+=shift
  norm=np.cross(xyz[f[:,1]]-xyz[f[:,0]],xyz[f[:,2]]-xyz[f[:,0]]);norm/=np.maximum(np.linalg.norm(norm,axis=1)[:,None],1e-12);light=np.array([.2,-.5,.87]);light/=np.linalg.norm(light);sh=.63+.37*np.abs(norm@light);texture=tex[mi]
  for i,idx in enumerate(f):
   a,b,c=xy[idx];x0=max(0,int(np.floor(min(a[0],b[0],c[0]))));x1=min(W-1,int(np.ceil(max(a[0],b[0],c[0]))));y0=max(0,int(np.floor(min(a[1],b[1],c[1]))));y1=min(H-1,int(np.ceil(max(a[1],b[1],c[1]))));den=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
   if x0>x1 or y0>y1 or abs(den)<1e-8:continue
   yy,xx=np.ogrid[y0:y1+1,x0:x1+1];w0=((b[1]-c[1])*(xx+.5-c[0])+(c[0]-b[0])*(yy+.5-c[1]))/den;w1=((c[1]-a[1])*(xx+.5-c[0])+(a[0]-c[0])*(yy+.5-c[1]))/den;w2=1-w0-w1;z=w0*q[idx[0],2]+w1*q[idx[1],2]+w2*q[idx[2],2];sl=np.s_[y0:y1+1,x0:x1+1];mask=(w0>=-1e-7)&(w1>=-1e-7)&(w2>=-1e-7)&(z>zb[sl])
   if not mask.any():continue
   zb[sl][mask]=z[mask]
   if wire:
    dist=np.minimum(np.minimum(w0*abs(den)/max(np.linalg.norm(b-c),1e-8),w1*abs(den)/max(np.linalg.norm(a-c),1e-8)),w2*abs(den)/max(np.linalg.norm(a-b),1e-8));bg[sl][mask]=np.where((dist[mask]<.7)[:,None],np.array([92,231,218]),np.array([31,71,88]))
   else:
    u=w0*uv[i,0,0]+w1*uv[i,1,0]+w2*uv[i,2,0];vv=w0*uv[i,0,1]+w1*uv[i,1,1]+w2*uv[i,2,1];ti=np.clip((u[mask]*(texture.shape[1]-1)).astype(int),0,texture.shape[1]-1);tj=np.clip(((1-vv[mask])*(texture.shape[0]-1)).astype(int),0,texture.shape[0]-1);bg[sl][mask]=np.clip(texture[tj,ti].astype(float)*sh[i]+8,0,255).astype(np.uint8)
 return Image.fromarray(bg)

canvas=Image.new('RGB',(1600,980),(21,29,42));draw=ImageDraw.Draw(canvas);title=ImageFont.truetype(r'C:\Windows\Fonts\segoeuib.ttf',35);font=ImageFont.truetype(r'C:\Windows\Fonts\segoeui.ttf',24)
draw.text((28,15),'CIV V / IRON CAVALRY - BIND POSE COMPARISON',font=title,fill=(223,232,241))
for row,label,count in [(0,'Original','9,265'),(1,'Optimized','6,229')]:
 data=json.loads((p/(label.lower()+'_rest.json')).read_text());meshes=[(np.array(m['vertices'])[:,[0,2,1]]*np.array([1,-1,1]),np.array([t[0] for t in m['triangles']]),np.array([t[1] for t in m['triangles']])) for m in data]
 y=85+row*417
 draw.text((20,y),label+' | '+count+' triangles',font=font,fill=(156,202,208))
 for x,ids,d,wire,w in [(0,[2,3,5,6,7,8],[.25,-1,.12],False,350),(350,[2,3,5,6,7,8],[-.3,1,.12],False,350),(700,[0,1],[1,-.25,.13],False,480),(1180,[2,3,5,6,7,8],[.25,-1,.12],True,420)]:
  canvas.paste(render(ids,d,w,365,wire),(x,y+30))
draw=ImageDraw.Draw(canvas)
draw.text((28,925),'Original bind layout: rider and horse shown separately. No animation or skin deformation.',font=font,fill=(158,180,193))
canvas.save(p/'IronCavalry_Bind_Comparison.png')

