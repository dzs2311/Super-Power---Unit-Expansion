using System;using System.IO;using System.Linq;using System.Collections.Generic;using System.Globalization;using System.Reflection;using System.Windows.Forms;
using Firaxis.Framework;using Firaxis.Framework.Granny;using NexusBuddy;using NexusBuddy.GrannyWrappers;using NexusBuddy.GrannyInfos;
class WriteVisual {
 static float F(string s){return float.Parse(s,CultureInfo.InvariantCulture);}
 static string[] Split(string s){return s.Split(new[]{' ','\t'},StringSplitOptions.RemoveEmptyEntries);}
 static float Dist(float[] a,float[] b){return a.Zip(b,(x,y)=>Math.Abs(x-y)).Max();}
 static string Key(string[] s){return string.Join("|",s.Skip(6).Take(8));}
 static string Bones(IGrannyFile f){return string.Join("|",f.Models[0].Skeleton.Bones.Select(x=>x.Name+":"+x.ParentIndex));}
 static string Mats(IGrannyFile f){return string.Join("|",f.Materials.Select(x=>x.Name+":"+x.ShaderSet));}
 static void EqualMesh(GrannyMeshInfo a,GrannyMeshInfo b){if(a.vertices.Count!=b.vertices.Count||a.triangles.Count!=b.triangles.Count||!a.boneBindings.SequenceEqual(b.boneBindings))throw new Exception("unchanged mesh metadata differs");for(int i=0;i<a.vertices.Count;i++){var x=a.vertices[i];var y=b.vertices[i];if(Dist(x.position,y.position)>.0001f||Dist(x.normal,y.normal)>.0001f||Dist(x.uv,y.uv)>.00001f||!x.boneWeights.SequenceEqual(y.boneWeights)||!x.boneIndices.SequenceEqual(y.boneIndices))throw new Exception("unchanged mesh vertex differs "+i);}for(int i=0;i<a.triangles.Count;i++)if(!a.triangles[i].SequenceEqual(b.triangles[i]))throw new Exception("unchanged mesh triangle differs");}
 static string[] ReadMesh(string path,int mi){var a=File.ReadAllLines(path);int off=4;for(int j=0;j<=mi;j++){int start=off;int n=int.Parse(a[off+1]);off+=2+n;int nn=int.Parse(a[off]);off+=1+nn;int nf=int.Parse(a[off]);off+=1+nf;if(j==mi)return a.Take(4).Concat(a.Skip(start).Take(off-start)).ToArray();}throw new Exception("missing mesh");}
 [STAThread]static void Main(string[] a){try{
 string tmp=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"_tmp");Directory.CreateDirectory(tmp);Environment.SetEnvironmentVariable("TEMP",tmp);Environment.SetEnvironmentVariable("TMP",tmp);
 Available.Startup("Civ5");Context.Add(new GrannyContext());Context.Add(new ProjectConfig());var ctx=Context.Get<GrannyContext>();var form=new NexusBuddyApplicationForm();NexusBuddyApplicationForm.form=form;ctx.LoadStringDatabase(a[4]);
 var file=form.openFileAction(a[0]);NexusBuddyApplicationForm.loadedFile=file;if(file.Meshes.Count!=1||file.Models.Count!=1)throw new Exception("unexpected original structure");
 string bones=Bones(file),mats=Mats(file);string[] meshNames=file.Meshes.Select(x=>x.Name).ToArray();var origOthers=new int[]{}.ToDictionary(j=>file.Meshes[j].Name,j=>new GrannyMeshWrapper(file.Meshes[j]).getMeshInfo());var sizes=new Dictionary<int,int[]>();List<GrannyVertexInfo> sourceReference=null,expectedUV=null;int[] cornerMap=null;int[] wanted={9718};foreach(int mi in new[]{0}){var body=file.Meshes[mi];var wrapper=new GrannyMeshWrapper(body);var info=wrapper.getMeshInfo();var orig=ReadMesh(a[1],mi);int on=int.Parse(orig[5]);if(on!=info.vertices.Count||info.bytesPerVertex!=40||wrapper.getNumIndices16()!=0||wrapper.getNumIndices()!=info.triangles.Count*3)throw new Exception("original layout mismatch");
 var sourceverts=info.vertices.ToList();var sourcetris=info.triangles.Select(x=>(int[])x.Clone()).ToList();
 var lines=ReadMesh(a[2],mi);int n=int.Parse(lines[5]),nn=int.Parse(lines[6+n]),t=int.Parse(lines[7+n+nn]);if(n!=nn||t!=wanted[mi]||t!=sourcetris.Count)throw new Exception("invalid candidate body");
 var ids=File.ReadAllLines(a[5]).Select(int.Parse).ToArray();if(ids.Length!=n||ids.Any(x=>x<0||x>=on))throw new Exception("invalid UV source mapping");
 var vv=new List<GrannyVertexInfo>();var tt=new List<int[]>();
 for(int k=0;k<n;k++){string[] s=Split(lines[6+k]);var x=sourceverts[ids[k]];if(Dist(x.position,s.Skip(1).Take(3).Select(F).ToArray())>.002f)throw new Exception("original corner position mismatch");
  vv.Add(new GrannyVertexInfo(){position=(float[])x.position.Clone(),normal=(float[])x.normal.Clone(),uv=s.Skip(4).Take(2).Select(F).ToArray(),boneWeights=(int[])x.boneWeights.Clone(),boneIndices=(int[])x.boneIndices.Clone()});
 }
 for(int k=0;k<t;k++){var f=Split(lines[8+n+nn+k]).Skip(1).Take(3).Select(int.Parse).ToArray();if(f.Any(x=>x<0||x>=n)||!f.Select(x=>ids[x]).SequenceEqual(sourcetris[k]))throw new Exception("triangle corner correspondence changed");tt.Add(f);}
 sourceReference=sourceverts;cornerMap=ids;expectedUV=vv; info.vertices=vv;info.triangles=tt;var ty=wrapper.GetType();var flags=BindingFlags.Instance|BindingFlags.NonPublic;ty.GetMethod("writeVertices",flags).Invoke(wrapper,new object[]{info,false,false});ty.GetMethod("writeTriangles",flags).Invoke(wrapper,new object[]{tt,false});
 sizes[mi]=new[]{n,t}; }
 var saved=form.saveAsAction(file,a[3],false);
 if(saved.Meshes.Count!=1||Bones(saved)!=bones||Mats(saved)!=mats||!meshNames.SequenceEqual(saved.Meshes.Select(x=>x.Name)))throw new Exception("file metadata changed");
 foreach(var kv in sizes){var chk=new GrannyMeshWrapper(saved.Meshes[kv.Key]).getMeshInfo();if(chk.vertices.Count!=kv.Value[0]||chk.triangles.Count!=kv.Value[1])throw new Exception("body count mismatch");for(int i=0;i<chk.vertices.Count;i++){var x=sourceReference[cornerMap[i]];var y=chk.vertices[i];if(!x.position.SequenceEqual(y.position)||!x.normal.SequenceEqual(y.normal)||!x.boneWeights.SequenceEqual(y.boneWeights)||!x.boneIndices.SequenceEqual(y.boneIndices)||Dist(y.uv,expectedUV[i].uv)>.000001f)throw new Exception("vertex correspondence changed "+i);}Console.WriteLine("verified mesh "+kv.Key+" "+chk.vertices.Count+" "+chk.triangles.Count+" exact original positions, normals, bone weights and indices");}foreach(var m in origOthers)EqualMesh(m.Value,new GrannyMeshWrapper(saved.Meshes.Single(x=>x.Name==m.Key)).getMeshInfo());
 Console.WriteLine("VERIFIED original skeleton hierarchy and material names unchanged");
 }catch(Exception ex){Console.WriteLine(ex);Environment.Exit(1);}}
}




