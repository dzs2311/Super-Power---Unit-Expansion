import json,numpy as np
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
p=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\YuLinQi_VisualOptimization_V2')
tex=[np.asarray(Image.open(p/t).convert('RGB')) for t in ['1h_spear_quiang_upgraded_base_colour.dds','sg_swordb.dds','qibingjx.dds','ep_horse_armour_02_a_base_colour.dds','generic_head_09_beard_01_skin_base_colour.dds','tiejiama.dds','zhajia.dds']]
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


def head(path):
 a=path.read_text().splitlines();i=4
 for j in range(7):
  name=a[i];nv=int(a[i+1]);vr=[s.split() for s in a[i+2:i+2+nv]];v=np.array([list(map(float,s[1:4])) for s in vr]);uv=np.array([[float(s[4]),1-float(s[5])] for s in vr]);i+=2+nv;nn=int(a[i]);i+=1+nn;t=int(a[i]);f=np.array([list(map(int,s.split()[1:4])) for s in a[i+1:i+1+t]]);i+=1+t
  if j==4:
   ff=f[np.max(np.abs(v[f,0]),axis=1)<13];ids,inv=np.unique(ff,return_inverse=True)
   return (v[ids][:,[0,2,1]]*np.array([1,-1,1]),inv.reshape(ff.shape),uv[ff])
src=Path(r'D:\Civ5Projects\Units\UnitExpansion\Super Power - Unit Expansion\Art\Units\Policy\02-Honor\YuLinQi\yulinqi.nb2')
v1=p.parent/'YuLinQi_VisualOptimization'/'_verify'/'yulinqi_visual_candidate.nb2'
v2=p/'yulinqi_visual_optimized.nb2'
canvas=Image.new('RGB',(1500,1020),(21,29,42));draw=ImageDraw.Draw(canvas);title=ImageFont.truetype(r'C:\Windows\Fonts\segoeuib.ttf',35);font=ImageFont.truetype(r'C:\Windows\Fonts\segoeui.ttf',24)
draw.text((28,15),'CIV V / YULIN GUARD - FACE LOD COMPARISON',font=title,fill=(223,232,241))
for col,(label,path) in enumerate([('Original | 4,082 faces',src),('V1 | 929 faces',v1),('V2 | 383 faces',v2)]):
 h=head(path);meshes=[None]*7;meshes[4]=h
 x=col*500
 draw.text((x+30,70),label,font=font,fill=(156,202,208))
 canvas.paste(render([4],[.24,-1,.07],500,460,False),(x,110))
 canvas.paste(render([4],[.24,-1,.07],500,405,True),(x,575))
draw=ImageDraw.Draw(canvas);draw.text((28,985),'Face only, helmet hidden. The two hands and all other mesh regions are unchanged from V1.',font=font,fill=(158,180,193))
canvas.save(p/'YuLinQi_Face_V2.png')
