import bpy,sys
from pathlib import Path
sys.path.insert(0,r'E:\CIV5MOD\00_tools\30_src\Blender53_Civ5')
from civ5_pipeline import io_import_nb2,io_export_br2
p=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\ArleighBurke_VisualOptimization_V3')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
result=io_import_nb2.do_import(str(p/'ArleighBurke_optimized.nb2'))
if result:raise RuntimeError(result)
mesh=[o for o in bpy.data.objects if o.type=='MESH'][0]
mesh.name='ddg83#M#M'
mesh.data.name=mesh.name
print('CHECK',len(mesh.data.vertices),len(mesh.data.polygons),len([o for o in bpy.data.objects if o.type=='ARMATURE']))
bpy.ops.wm.save_as_mainfile(filepath=str(p/'ArleighBurke_optimized.blend'))
io_export_br2.do_export(str(p/'ArleighBurke_optimized.br2'))

