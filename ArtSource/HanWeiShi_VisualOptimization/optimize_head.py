from pathlib import Path
from collections import defaultdict
import bpy, json
from mathutils import Vector
from mathutils.kdtree import KDTree
p=Path(r'C:\Users\excal\AppData\Local\Temp\Civ5_HanWeiShi_Preview\han_weishi.nb2'); out=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\HanWeiShi_VisualOptimization')
a=p.read_text().splitlines(); i=4; meshes=[]
for j in range(int(a[3].split()[1])):
 name=a[i];n=int(a[i+1]);v=[x.split() for x in a[i+2:i+2+n]];i+=2+n;nn=int(a[i]);norm=[x.split() for x in a[i+1:i+1+nn]];i+=1+nn;t=int(a[i]);tr=[x.split() for x in a[i+1:i+1+t]];i+=1+t;meshes.append((name,v,norm,tr))
tail=a[i:];name,vr,nr,fr=meshes[1];v=[tuple(map(float,r[1:4])) for r in vr];uv=[tuple(map(float,r[4:6])) for r in vr];f=[tuple(map(int,r[1:4])) for r in fr]
keys=[tuple(round(x,4) for x in q) for q in v];u={k:i for i,k in enumerate(dict.fromkeys(keys))};weld=[u[k] for k in keys];parent=list(range(len(u)))
def rt(i):
 while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
 return i
for ff in f:
 x,y,z=(weld[j] for j in ff);parent[rt(y)]=rt(x);parent[rt(z)]=rt(x)
g=defaultdict(list)
for j,ff in enumerate(f):g[rt(weld[ff[0]])].append(j)
groups=list(g.values());selected={0:16,1:16,2:14,3:24,4:24,5:280};removed={i for j in selected for i in groups[j]}
V=[];N=[];F=[];vm={};nm={}
def cv(j):
 if j not in vm:vm[j]=len(V);V.append(vr[j])
 return vm[j]
def cn(j):
 if j not in nm:nm[j]=len(N);N.append(nr[j])
 return nm[j]
for i,r in enumerate(fr):
 if i in removed:continue
 F.append([r[0]]+[str(cv(int(j))) for j in r[1:4]]+[str(cn(int(j))) for j in r[4:7]]+[r[7]])
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False);result=[]
for cid,target in selected.items():
 fs=groups[cid];ids=list(dict.fromkeys(j for i in fs for j in f[i]));local={};coords=[];polys=[];faceuv=[];seen=set()
 for fi in fs:
  ff=[]
  for j in f[fi]:
   k=weld[j]
   if k not in local:local[k]=len(coords);coords.append(v[j])
   ff.append(local[k])
  canonical=tuple(sorted(ff))
  if len(set(ff))<3 or canonical in seen:continue
  seen.add(canonical);polys.append(ff);faceuv.append([uv[j] for j in f[fi]])
 m=bpy.data.meshes.new('facepart');m.from_pydata(coords,[],polys);m.update();uvl=m.uv_layers.new()
 for poly,ucs in zip(m.polygons,faceuv):
  poly.use_smooth=True
  for li,u1 in zip(poly.loop_indices,ucs):uvl.data[li].uv=u1
 ob=bpy.data.objects.new('facepart',m);bpy.context.scene.collection.objects.link(ob);bpy.context.view_layer.objects.active=ob;ob.select_set(True);mod=ob.modifiers.new('Civ5-style low-poly face','DECIMATE');mod.decimate_type='COLLAPSE';mod.ratio=min(.99,target/len(polys));mod.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier=mod.name);m=ob.data;m.calc_loop_triangles();m.update()
 kd=KDTree(len(ids))
 for j,k in enumerate(ids):kd.insert(Vector(v[k]),j)
 kd.balance(); uvdata=m.uv_layers.active.data;cache={}
 for tt in m.loop_triangles:
  idx=[]
  for li in tt.loops:
   loop=m.loops[li];pos=tuple(m.vertices[loop.vertex_index].co);tex=tuple(uvdata[li].uv);norm=tuple(m.corner_normals[li].vector);nearest=ids[kd.find(Vector(pos))[1]];weights=vr[nearest][6:14];key=tuple(round(x,6) for x in (*pos,*tex,*norm))+tuple(weights)
   if key not in cache:cache[key]=(len(V),len(N));V.append(['0']+['%.8f'%x for x in (*pos,*tex)]+weights);N.append(['%.8f'%x for x in norm])
   idx.append(cache[key])
  F.append(['0']+[str(x[0]) for x in idx]+[str(x[1]) for x in idx]+['1'])
 result.append((cid,len(fs),len(m.loop_triangles)));bpy.data.objects.remove(ob,do_unlink=True)
 if m.users==0:bpy.data.meshes.remove(m)
lines=a[:4]
for n,vv,nn,ff in [meshes[0],(name,V,N,F)]+meshes[2:]:
 lines+=[n,str(len(vv))]+[' '.join(x) for x in vv]+[str(len(nn))]+[' '.join(x) for x in nn]+[str(len(ff))]+[' '.join(x) for x in ff]
lines+=tail;(out/'han_weishi_lowface.nb2').write_text('\n'.join(lines)+'\n')
print('face detail',result,'body',len(fr),'->',len(F),'total',len(F)+sum(len(m[3]) for j,m in enumerate(meshes) if j!=1),'vertices',len(V))
(out/'stats.json').write_text(json.dumps({'face_regions':result,'body_triangles':len(F),'total_triangles':len(F)+sum(len(m[3]) for j,m in enumerate(meshes) if j!=1),'body_vertices':len(V)},indent=2))

