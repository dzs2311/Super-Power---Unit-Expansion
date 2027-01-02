from pathlib import Path
import bpy,sys
sys.path.insert(0,r'E:\CIV5MOD\00_tools\30_src\Blender53_Civ5')
from civ5_pipeline import io_import_nb2
p=Path(r'D:\Civ5Projects\Units\UnitExpansion\ArtSource\Praetorian_VisualOptimization')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
r=io_import_nb2.do_import(str(p/'_verify'/'praetorian_visual_candidate.nb2'))
if r:raise RuntimeError(r)
bpy.ops.wm.save_as_mainfile(filepath=str(p/'praetorian_visual_optimized.blend'))
