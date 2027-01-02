from pathlib import Path
from collections import defaultdict, Counter
import bpy, json, math
from mathutils import Vector
src=Path(r'D:\Civ5Projects\Units\UnitExpansion\Super Power - Unit Expansion\Art\Units\General\8-Information\VLS\arleighburkeddg83_vls_fwd.nb2')
out=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\ArleighBurke_VisualOptimization_V2')
a=src.read_text().splitlines(); nv=int(a[5]); nn=int(a[6+nv]); nf=int(a[7+nv+nn])
vr=[s.split() for s in a[6:6+nv]]; nr=[s.split() for s in a[7+nv:7+nv+nn]]; fr=[s.split() for s in a[8+nv+nn:8+nv+nn+nf]]
v=[tuple(float(x) for x in s[1:4]) for s in vr]; uv=[tuple(float(x) for x in s[4:6]) for s in vr]; normals=[tuple(map(float,s)) for s in nr]; faces=[tuple(map(int,s[1:4])) for s in fr]
weights=[tuple((int(s[i]),round(float(s[i+1]),6)) for i in range(6,14,2) if float(s[i+1])>0) for s in vr]
keys=[(tuple(round(x,4) for x in p),w) for p,w in zip(v,weights)]
uid={k:i for i,k in enumerate(dict.fromkeys(keys))}; weld=[uid[k] for k in keys]; parent=list(range(len(uid)))
def root(i):
 while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
 return i
for f in faces:
 x,y,z=(weld[i] for i in f);parent[root(y)]=root(x);parent[root(z)]=root(x)
groups=defaultdict(list)
for j,f in enumerate(faces):groups[root(weld[f[0]])].append(j)
length=max(max(p[k] for p in v)-min(p[k] for p in v) for k in range(3))
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
V=[];N=[];F=[];stats=[];outmap={}
def add_vert(pos,uvv,norm,wraw):
 key=tuple(round(x,6) for x in (*pos,*uvv,*norm))+tuple(wraw)
 if key not in outmap:
  outmap[key]=len(V); V.append('0 '+' '.join('%.8f'%x for x in (*pos,*uvv))+' '+' '.join(wraw));N.append(' '.join('%.8f'%x for x in norm))
 return outmap[key]
def append_original(fs):
 for fi in fs:
  f=faces[fi]; ids=[add_vert(v[i],uv[i],normals[int(fr[fi][4+j])],vr[i][6:14]) for j,i in enumerate(f)]
  F.append(ids)
def append_proxy(vs):
 # Tiny visual props: keep the island envelope and its texture / rigid binding,
 # but represent geometry that is subpixel in normal game view with a simple box.
 lo=[min(v[i][k] for i in vs) for k in range(3)];hi=[max(v[i][k] for i in vs) for k in range(3)]
 dims=[hi[k]-lo[k] for k in range(3)]; wraw=vr[vs[0]][6:14]
 if min(dims)<max(dims)*.035:
  thin=dims.index(min(dims)); axes=[k for k in range(3) if k!=thin]; mid=(lo[thin]+hi[thin])/2
  pts=[]
  for i,j in [(0,0),(1,0),(1,1),(0,1)]:
   xyz=[0.0]*3;xyz[thin]=mid;xyz[axes[0]]=(lo,hi)[i][axes[0]];xyz[axes[1]]=(lo,hi)[j][axes[1]];pts.append(tuple(xyz))
  faces_proxy=[(0,1,2),(0,2,3),(2,1,0),(3,2,0)]
 else:
  pts=[(x,y,z) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])]
  faces_proxy=[(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]
 for ff in faces_proxy:
  aa,bb,cc=[Vector(pts[i]) for i in ff];n=(bb-aa).cross(cc-aa)
  if n.length<1e-9:continue
  n.normalize(); ids=[]
  for i in ff:
   p=pts[i];near=min(vs,key=lambda j:sum((v[j][k]-p[k])**2 for k in range(3)));ids.append(add_vert(p,uv[near],tuple(n),wraw))
  F.append(ids)
 return len(faces_proxy)
for comp, fs in enumerate(groups.values()):
 before=len(fs); vs=list(dict.fromkeys(i for j in fs for i in faces[j])); span=max(max(v[i][k] for i in vs)-min(v[i][k] for i in vs) for k in range(3))/length
 rigid=len({weights[i] for i in vs})==1
 # Preserve all large structural shapes and every mixed-weight / low-density island.
 if not rigid or before<10 or (span>=.22 and before<800):
  append_original(fs);continue
 # Selective, density-based simplification only on small individual islands.
 if span<.006: ratio=.035
 elif span<.015: ratio=.055
 elif span<.03: ratio=.052
 elif span<.05: ratio=.13
 elif span<.08:ratio=.18
 elif span<.15:ratio=.27
 else:ratio=.36
 target=max(4 if span<.008 else 6 if span<.03 else 10 if span<.08 else 18,round(before*ratio))
 if before-target<4:append_original(fs);continue
 local={};coords=[];polys=[];faceuv=[];seen=set()
 for fi in fs:
  ids=[]
  for i in faces[fi]:
   k=weld[i]
   if k not in local:local[k]=len(coords);coords.append(v[i])
   ids.append(local[k])
  canon=tuple(sorted(ids))
  if len(set(ids))<3 or canon in seen:continue
  seen.add(canon);polys.append(ids);faceuv.append([uv[i] for i in faces[fi]])
 if len(polys)<target:append_original(fs);continue
 m=bpy.data.meshes.new('island');m.from_pydata(coords,[],polys);m.update();layer=m.uv_layers.new()
 for poly,ucs in zip(m.polygons,faceuv):
  poly.use_smooth=True
  for li, u in zip(poly.loop_indices,ucs):layer.data[li].uv=u
 ob=bpy.data.objects.new('island',m);bpy.context.scene.collection.objects.link(ob)
 bpy.context.view_layer.objects.active=ob;ob.select_set(True)
 mod=ob.modifiers.new('Selective geometry reduction','DECIMATE');mod.decimate_type='COLLAPSE';mod.ratio=min(.99,target/len(polys));mod.use_collapse_triangulate=True
 bpy.ops.object.modifier_apply(modifier=mod.name)
 m=ob.data;m.calc_loop_triangles();m.update()
 aft=len(m.loop_triangles)
 # Guard against disappearance, implausibly low counts, or loss of the component bounding envelope.
 oldmins=[min(x[k] for x in coords) for k in range(3)];oldmaxs=[max(x[k] for x in coords) for k in range(3)];newcoords=[tuple(x.co) for x in m.vertices]
 error=max(max(abs(min(x[k] for x in newcoords)-oldmins[k]),abs(max(x[k] for x in newcoords)-oldmaxs[k])) for k in range(3)) if newcoords else 1e9
 if aft<4 or aft>=before or error>max(1.0,span*length*.33):
  if span<.018 and before>=24:
   newn=append_proxy(vs);stats.append([comp,before,newn,round(span,5)])
  else:append_original(fs)
 else:
  layer=m.uv_layers.active.data; wraw=vr[vs[0]][6:14]
  for tri in m.loop_triangles:
   ids=[]
   for li in tri.loops:
    loop=m.loops[li];pos=m.vertices[loop.vertex_index].co;normal=m.corner_normals[li].vector
    ids.append(add_vert(tuple(pos),tuple(layer[li].uv),tuple(normal),wraw))
   F.append(ids)
  stats.append([comp,before,aft,round(span,5)])
 bpy.data.objects.remove(ob,do_unlink=True)
 if m.users==0:bpy.data.meshes.remove(m)
suffix=a[8+nv+nn+nf:];lines=a[:5]+[str(len(V))]+V+[str(len(N))]+N+[str(len(F))]+['0 %d %d %d %d %d %d 1'%(f[0],f[1],f[2],f[0],f[1],f[2]) for f in F]+suffix
candidate=out/'ArleighBurke_optimized.nb2';candidate.write_text('\n'.join(lines)+'\n',encoding='utf-8')
report={'before_vertices':nv,'before_triangles':nf,'after_vertices':len(V),'after_triangles':len(F),'islands':len(groups),'optimized_islands':len(stats),'details':stats}
(out/'optimization_stats.json').write_text(json.dumps(report,indent=2))
print('OPTIMIZED',report['before_triangles'],report['after_triangles'],report['optimized_islands'],report['after_vertices'])



