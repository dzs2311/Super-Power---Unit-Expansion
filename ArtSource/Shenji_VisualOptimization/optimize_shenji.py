from pathlib import Path
from collections import defaultdict
import bpy,json
from mathutils import Vector
from mathutils.bvhtree import BVHTree
p=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\Shenji_LowPolyFace_V2\shenji_lowface_v2.nb2');out=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\Shenji_VisualOptimization')
a=p.read_text().splitlines();i=4;ms=[]
for j in range(int(a[3].split()[1])):
 name=a[i];n=int(a[i+1]);v=[x.split() for x in a[i+2:i+2+n]];i+=2+n;nn=int(a[i]);norm=[x.split() for x in a[i+1:i+1+nn]];i+=1+nn;t=int(a[i]);tr=[x.split() for x in a[i+1:i+1+t]];i+=1+t;ms.append((name,v,norm,tr))
tail=a[i:];name,vr,nr,fr=ms[0];v=[tuple(map(float,r[1:4])) for r in vr];uv=[tuple(map(float,r[4:6])) for r in vr];f=[tuple(map(int,r[1:4])) for r in fr];weights=[[(int(s[i]),float(s[i+1])) for i in range(6,14,2) if float(s[i+1])>0] for s in vr]
keys=[tuple(round(x,4) for x in q) for q in v];u={k:i for i,k in enumerate(dict.fromkeys(keys))};weld=[u[k] for k in keys];parent=list(range(len(u)))
def rt(i):
 while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
 return i
for ff in f:
 x,y,z=(weld[j] for j in ff);parent[rt(y)]=rt(x);parent[rt(z)]=rt(x)
g=defaultdict(list)
for i,ff in enumerate(f):g[rt(weld[ff[0]])].append(i)
groups=list(g.values())
# Individual visual regions. Keep the approved face/eyes, hands and small original components unchanged.
targets={5:150,7:90,3:110,8:90,9:90,6:44,26:42,2:760,1:420,0:400,22:160,23:160,30:220,39:124,34:72,36:64,38:50}
V=[];N=[];F=[];vm={};nm={}
def cv(j):
 if j not in vm:vm[j]=len(V);V.append(vr[j])
 return vm[j]
def cn(j):
 if j not in nm:nm[j]=len(N);N.append(nr[j])
 return nm[j]
def append_original(fs):
 for i in fs:
  r=fr[i];F.append([r[0]]+[str(cv(int(j))) for j in r[1:4]]+[str(cn(int(j))) for j in r[4:7]]+[r[7]])
def bary(pos,a,b,c):
 u=b-a;w=c-a;r=pos-a;d00=u.dot(u);d01=u.dot(w);d11=w.dot(w);d20=r.dot(u);d21=r.dot(w);den=d00*d11-d01*d01
 if abs(den)<1e-12:return [1.,0.,0.]
 x=(d11*d20-d01*d21)/den;y=(d00*d21-d01*d20)/den;ans=[max(0,1-x-y),max(0,x),max(0,y)];tot=sum(ans);return [q/tot for q in ans]
def skin(pos,source_bvh,sourcefaces,sourceverts):
 loc,norm,idx,dist=source_bvh.find_nearest(Vector(pos));ff=sourcefaces[idx];coords=[Vector(v[j]) for j in ff];factors=bary(loc,*coords);acc=defaultdict(float)
 for j,a in zip(ff,factors):
  for bid,w in weights[j]:acc[bid]+=w*a
 pairs=sorted(acc.items(),key=lambda q:q[1],reverse=True)[:4];tot=sum(w for _,w in pairs)
 if not tot:raise RuntimeError('empty weights')
 pairs=[(b,w/tot) for b,w in pairs];pairs+= [(pairs[0][0],0.)]*(4-len(pairs))
 return [x for b,w in pairs for x in (str(b),'%.8f'%w)]
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False);stats=[]
for cid,fs in enumerate(groups):
 if cid not in targets:append_original(fs);continue
 target=targets[cid];ids=list(dict.fromkeys(j for i in fs for j in f[i]));local={};coords=[];polys=[];faceuv=[];origfaces=[];seen=set()
 for fi in fs:
  ff=[]
  for j in f[fi]:
   k=weld[j]
   if k not in local:local[k]=len(coords);coords.append(v[j])
   ff.append(local[k])
  k=tuple(sorted(ff))
  if len(set(ff))<3 or k in seen:continue
  seen.add(k);polys.append(ff);faceuv.append([uv[j] for j in f[fi]]);origfaces.append(f[fi])
 source_bvh=BVHTree.FromPolygons([Vector(x) for x in coords],polys,all_triangles=True)
 lo=[min(x[k] for x in coords) for k in range(3)];hi=[max(x[k] for x in coords) for k in range(3)]
 # Visually sensitive small trim and bending garments use separate surface-deviation tolerances.
 tol=.65 if cid in (5,6,7,8,9,3,26) else .78
 accept=None
 for retry in range(4):
  budget=min(len(polys),round(target*(1.4**retry)))
  if budget>=len(polys)*.98:break
  m=bpy.data.meshes.new('region');m.from_pydata(coords,[],polys);m.update();layer=m.uv_layers.new()
  for poly,ucs in zip(m.polygons,faceuv):
   poly.use_smooth=True
   for li,u1 in zip(poly.loop_indices,ucs):layer.data[li].uv=u1
  ob=bpy.data.objects.new('region',m);bpy.context.scene.collection.objects.link(ob);bpy.context.view_layer.objects.active=ob;ob.select_set(True);mod=ob.modifiers.new('Shape-preserving reduction','DECIMATE');mod.decimate_type='COLLAPSE';mod.ratio=min(.99,budget/len(polys));mod.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier=mod.name);m=ob.data;m.calc_loop_triangles();m.update();aft=len(m.loop_triangles);newcoords=[tuple(x.co) for x in m.vertices];newfaces=[tuple(t.vertices) for t in m.loop_triangles]
  bbox=max(max(abs(min(x[k] for x in newcoords)-lo[k]),abs(max(x[k] for x in newcoords)-hi[k])) for k in range(3)) if newcoords else 1e9
  good=aft>0 and aft<len(fs) and bbox<=tol*2
  if good:
   dest_bvh=BVHTree.FromPolygons([Vector(x) for x in newcoords],newfaces,all_triangles=True)
   ds=sorted([dest_bvh.find_nearest(Vector(x))[3] for x in coords]+[source_bvh.find_nearest(Vector(x))[3] for x in newcoords])
   good=bool(ds) and ds[int(.95*(len(ds)-1))]<=tol and max(ds)<=tol*2.2
  if good:accept=(ob,m,aft);break
  bpy.data.objects.remove(ob,do_unlink=True)
  if m.users==0:bpy.data.meshes.remove(m)
 if accept is None:append_original(fs);continue
 ob,m,aft=accept;layer=m.uv_layers.active.data;cache={};skin_cache={}
 for tri in m.loop_triangles:
  idx=[]
  for li in tri.loops:
   loop=m.loops[li];pos=tuple(m.vertices[loop.vertex_index].co);tex=tuple(layer[li].uv);norm=tuple(m.corner_normals[li].vector);key=(loop.vertex_index,tuple(round(x,6) for x in (*tex,*norm)))
   if loop.vertex_index not in skin_cache:skin_cache[loop.vertex_index]=skin(pos,source_bvh,origfaces,coords)
   if key not in cache:cache[key]=(len(V),len(N));V.append(['0']+['%.8f'%x for x in (*pos,*tex)]+skin_cache[loop.vertex_index]);N.append(['%.8f'%x for x in norm])
   idx.append(cache[key])
  F.append(['0']+[str(x[0]) for x in idx]+[str(x[1]) for x in idx]+['1'])
 stats.append([cid,len(fs),aft]);bpy.data.objects.remove(ob,do_unlink=True)
 if m.users==0:bpy.data.meshes.remove(m)
lines=a[:4]
for n,vv,nn,ff in [(name,V,N,F),ms[1]]:
 lines += [n,str(len(vv))]+[' '.join(x) for x in vv]+[str(len(nn))]+[' '.join(x) for x in nn]+[str(len(ff))]+[' '.join(x) for x in ff]
lines+=tail;(out/'shenji_visual_optimized.nb2').write_text('\n'.join(lines)+'\n')
report={'body_before':len(fr),'body_after':len(F),'attachment_triangles':len(ms[1][3]),'total':len(F)+len(ms[1][3]),'body_vertices':len(V),'regions':stats};(out/'visual_stats.json').write_text(json.dumps(report,indent=2));print(report)

