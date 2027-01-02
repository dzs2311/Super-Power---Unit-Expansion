import sys,json,bpy
from pathlib import Path
sys.path.insert(0,r'E:\CIV5MOD\00_tools\30_src\Blender53_Civ5')
from civ5_pipeline import io_import_nb2,io_import_na2
p=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\HanWeiShi_VisualOptimization')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
r=io_import_nb2.do_import(str(p/'_verify'/'han_weishi_visual_candidate.nb2'))
if r:raise RuntimeError(r)
bpy.ops.wm.save_as_mainfile(filepath=str(p/'han_weishi_visual_optimized.blend'))
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];bpy.context.view_layer.objects.active=arm
r=io_import_na2.import_na2(str(next(p.glob('*.na2'))))
if r:raise RuntimeError(r)
sc=bpy.context.scene;sc.frame_set(10);bpy.context.view_layer.update();dep=bpy.context.evaluated_depsgraph_get();data=[]
for o in bpy.data.objects:
 if o.type!='MESH':continue
 ev=o.evaluated_get(dep);me=ev.to_mesh();me.calc_loop_triangles();uv=me.uv_layers.active.data;verts=[list(ev.matrix_world @ x.co) for x in me.vertices];tris=[[list(t.vertices),[list(uv[l].uv) for l in t.loops]] for t in me.loop_triangles]
 data.append({'name':o.name,'vertices':verts,'triangles':tris})
 print(o.name,len(verts),len(tris),[max(x[k] for x in verts)-min(x[k] for x in verts) for k in range(3)])
 ev.to_mesh_clear()
(p/'posed.json').write_text(json.dumps(data))



