from pathlib import Path
from collections import defaultdict
import numpy as np, math, json
from PIL import Image, ImageDraw, ImageFilter
p=Path(r'C:\Users\excal\AppData\Local\Temp\Civ5_Shenji_Preview');out=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\Shenji_LowPolyFace')
def parse(path):
 a=path.read_text().splitlines();i=4;ms=[]
 for j in range(int(a[3].split()[1])):
  name=a[i];n=int(a[i+1]);v=[x.split() for x in a[i+2:i+2+n]];i+=2+n;m=int(a[i]);norm=[x.split() for x in a[i+1:i+1+m]];i+=1+m;t=int(a[i]);tr=[x.split() for x in a[i+1:i+1+t]];i+=1+t;ms.append((name,v,norm,tr))
 return a[:4],ms,a[i:]
h,ms,tail=parse(p/'shenji_armor09_v2.nb2');_,dms,_=parse(p/'VanillaHeads'/'u_chinese_chukonu.nb2')
name,vr,nr,fr=ms[0];v=np.array([[float(x) for x in r[1:4]] for r in vr]);uv=np.array([[float(x) for x in r[4:6]] for r in vr]);f=[tuple(map(int,r[1:4])) for r in fr]
u={k:i for i,k in enumerate(dict.fromkeys(tuple(np.round(q,4)) for q in v))};weld=[u[tuple(np.round(q,4))] for q in v];parent=list(range(len(u)))
def rt(i):
 while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
 return i
for ff in f:
 x,y,z=(weld[i] for i in ff);parent[rt(y)]=rt(x);parent[rt(z)]=rt(x)
g=defaultdict(list)
for i,ff in enumerate(f):g[rt(weld[ff[0]])].append(i)
groups=list(g.values());remove=set(groups[24]+groups[31]+groups[32]);face_ids=sorted({j for i in groups[24] for j in f[i]});facev=v[face_ids];lo=facev.min(0);hi=facev.max(0)
_,dv,dn,df=dms[0];dxyz=np.array([[float(x) for x in r[1:4]] for r in dv]);duv=np.array([[float(x) for x in r[4:6]] for r in dv]);dw=[sum(float(s[i+1]) for i in range(6,14,2) if int(s[i]) in (22,23)) for s in dv]
dsel=[r for r in df if min(dw[int(j)] for j in r[1:4])>.5]
ids=sorted({int(j) for r in dsel for j in r[1:4]});sel=dxyz[ids]
# Fit the original-game low-poly head inside the existing helmet and original head-neck envelope.
scl=(hi-lo)/(sel.max(0)-sel.min(0));dnew=(dxyz-sel.min(0))*scl+lo
# Use a verified unused UV rectangle, retaining all other texture coordinates.
im=Image.open(p/'shenji_armor09_v2_diff.dds').convert('RGBA');W,H=im.size;don=Image.open(p/'VanillaHeads'/'u_chinese_chukonu_diff.dds').convert('RGBA');DW,DH=don.size
bounds=duv[ids];xy=np.floor(bounds.min(0)*[DW,DH]).astype(int)-2;end=np.ceil(bounds.max(0)*[DW,DH]).astype(int)+2;xy=np.maximum(0,xy);end=np.minimum([DW,DH],end)
pw=int(end[0]-xy[0]);ph=int(end[1]-xy[1]);pw+=pw%2;ph+=ph%2;end=xy+[pw,ph]
mask=Image.new('L',(W,H));draw=ImageDraw.Draw(mask)
for i,ff in enumerate(f):
 if i in remove:continue
 draw.polygon([(float(uv[j,0]*W),float(uv[j,1]*H)) for j in ff],fill=255)
mask=mask.filter(ImageFilter.MaxFilter(9));m=np.asarray(mask)>0;cs=np.pad(m.astype(np.int32).cumsum(0).cumsum(1),((1,0),(1,0)))
choices=[]
for y in range(4,H-ph-4,4):
 for x in range(4,W-pw-4,4):
  s=cs[y+ph,x+pw]-cs[y,x+pw]-cs[y+ph,x]+cs[y,x]
  if s==0:choices.append(((x+pw/2-(.64*W))**2+(y+ph/2-(.82*H))**2,x,y))
if not choices:raise RuntimeError('No safely unused texture patch')
_,X,Y=min(choices);box=tuple(map(int,(*xy,*end)))
crop=don.crop(box);im.paste(crop,(X,Y));im.save(out/'shenji_lowface_diff.png')
sref=Image.open(p/'shenji_armor09_v2_sref.dds').convert('RGBA');sd=Image.open(p/'VanillaHeads'/'u_chinese_chukonu_sref.dds').convert('RGBA');sd=sd.resize((DW,DH),Image.BILINEAR);sref.paste(sd.crop(box).resize((pw//2,ph//2),Image.BILINEAR),(X//2,Y//2));sref.save(out/'shenji_lowface_sref.png')
# preserve all nonface geometry, normals and rig weights; new head inherits the closest old head skin weights.
V=[];N=[];F=[];vm={};nm={}
def cv(j):
 if j not in vm:vm[j]=len(V);V.append(vr[j])
 return vm[j]
def cn(j):
 if j not in nm:nm[j]=len(N);N.append(nr[j])
 return nm[j]
for i,r in enumerate(fr):
 if i in remove:continue
 F.append([r[0]]+[str(cv(int(j))) for j in r[1:4]]+[str(cn(int(j))) for j in r[4:7]]+[r[7]])
dm={};dnm={}
for j in ids:
 pos=dnew[j];u1=(duv[j]*[DW,DH]-xy+[X,Y])/[W,H];near=face_ids[int(np.argmin(np.sum((facev-pos)**2,axis=1)))];dm[j]=len(V);V.append(['0']+['%.8f'%x for x in (*pos,*u1)]+vr[near][6:14])
def dnormal(j):
 if j not in dnm:
  q=np.array([float(x) for x in dn[j]])/scl;q/=max(1e-12,np.linalg.norm(q));dnm[j]=len(N);N.append(['%.8f'%x for x in q])
 return dnm[j]
for r in dsel:F.append([r[0]]+[str(dm[int(j)]) for j in r[1:4]]+[str(dnormal(int(j))) for j in r[4:7]]+[r[7]])
newms=[(name,V,N,F),ms[1]]
newtail=[s.replace('shenji_armor09_v2_diff.dds','shenji_lowface_diff.dds').replace('shenji_armor09_v2_sref.dds','shenji_lowface_sref.dds') for s in tail]
lines=h[:]
for n,vv,nn,ff in newms:lines+=[n,str(len(vv))]+[' '.join(r) for r in vv]+[str(len(nn))]+[' '.join(r) for r in nn]+[str(len(ff))]+[' '.join(r) for r in ff]
lines+=newtail;(out/'shenji_lowface.nb2').write_text('\n'.join(lines)+'\n')
stats={'original_body':len(fr),'removed_face_and_eye':len(remove),'inserted_vanilla_head':len(dsel),'new_body':len(F),'new_total':len(F)+len(ms[1][3]),'vertices':len(V),'texture_patch':[X,Y,pw,ph],'donor':'u_chinese_chukonu','original_face_bbox':[list(lo),list(hi)]}
(out/'face_test_stats.json').write_text(json.dumps(stats,indent=2));print(json.dumps(stats))
