"""Run in Blender after opening TaborActions.blend."""
import bpy, numpy as np, json
from pathlib import Path
root=Path(bpy.data.filepath).parent
s=bpy.context.scene;rig=bpy.data.objects['Tabor']
acts={a['ec']:a for a in bpy.data.actions if 'ec' in a}
assert len(acts)==34
assert all(im.packed_file for im in bpy.data.images if im.source=='FILE')
assert not any('cannon' in ob.name.lower() for ob in s.objects)
def activate(e):
 rig.animation_data.action=acts[e];rig.animation_data.action_slot=acts[e].slots[0]
def frame(n):
 s.frame_set(n)
 return np.stack([np.array(b.matrix) for b in rig.pose.bones])
def coords(name):
 ob=bpy.data.objects[name].evaluated_get(bpy.context.evaluated_depsgraph_get())
 v=np.empty(len(ob.data.vertices)*3,'f')
 ob.data.vertices.foreach_get('co',v)
 return v.reshape(-1,3)
starts={};ends={};report=[];cnt=0
for e,a in sorted(acts.items()):
 activate(e)
 first,last=map(int,a.frame_range)
 assert first==1 and last==1+round(a['seconds']*24),(a.name,first,last)
 for n in range(first,last+1):
  m=frame(n);cnt+=1
  assert np.isfinite(m).all() and abs(m[:,:3,3]).max()<12,(e,n)
  if n==1:starts[e]=m
  if n==last:ends[e]=m
  if e in (1100,2100,1160,1180,1520,1540,1560,1620,1200,1220,2200,2220,1000,1400,2000):
   panel=np.array(rig.pose.bones['TaborPanel'].matrix)
   deck=np.array(rig.pose.bones['TaborDeck'].matrix)
   angle=np.arccos(np.clip((np.trace((np.linalg.inv(deck)@panel)[:3,:3])-1)/2,-1,1))
   assert abs(angle-(0 if e in (1000,1400,2000) else 2.12))<.003,(e,n,angle)
  if e in (1200,2200,1220,2220) and n==last:
   v=[coords(k) for k in ['TaborBow','TaborShot','Crossbowman_Good','Musketman']]
   assert all(abs(q[:,2].min())<.01 for q in v)
   assert np.linalg.norm(v[0].mean(0)-v[1].mean(0))>1
   print('LANDING',e,[np.round(q.mean(0),2).tolist() for q in v])
 markers={m.name:m.frame for m in a.pose_markers}
 if e in (1100,2100,1160,1180,1140):assert markers['Bolt']!=markers['Musket']
 report.append(dict(action=a.name,ec=e,seconds=a['seconds'],frames=last,markers=markers))
joins=[(1000,1500),(1500,1520),(1520,1540),(1540,1520),(1520,1560),(1560,1620),(1520,1580),(1580,1000),(1000,1600),(1600,1620),(1620,1100),(1100,2100),(2100,1160),(1160,1180),(1180,1640),(1640,1000),(1400,1440),(1440,1000),(1400,2440),(2440,2000),(1280,1285),(1285,1290),(1290,1000),(1200,1220),(2200,2220),(1000,1800),(1800,1000),(1120,1140),(1140,1620),(1000,1040),(1040,1000),(1000,1020),(1020,2000),(2000,2040),(2040,2000),(2000,2020),(2020,1000)]
for a,b in joins:assert abs(ends[a]-starts[b]).max()<.002,(a,b,abs(ends[a]-starts[b]).max())
print('PASS',cnt,len(joins))
(root/'actions.json').write_text(json.dumps(report,indent=2))
