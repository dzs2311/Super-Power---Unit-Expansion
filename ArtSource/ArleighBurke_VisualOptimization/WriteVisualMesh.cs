using System;using System.IO;using System.Linq;using System.Collections.Generic;using System.Globalization;using System.Reflection;
using Firaxis.Framework;using Firaxis.Framework.Granny;using NexusBuddy.GrannyWrappers;using NexusBuddy.GrannyInfos;
class Program {
 static float F(string s){return float.Parse(s,CultureInfo.InvariantCulture);}
 static string[] Split(string s){return s.Split(new[]{' ','\t'},StringSplitOptions.RemoveEmptyEntries);}
 static string Key(string[] s){return string.Join("|",s.Skip(6).Take(8));}
 static float Dist(float[] a,float[] b){return a.Zip(b,(x,y)=>Math.Abs(x-y)).Max();}
 static string BoneNames(IGrannyFile f){return string.Join("|",f.Models[0].Skeleton.Bones.Select(x=>x.Name));}
 static string Mats(IGrannyFile f){return string.Join("|",f.Materials.Select(x=>x.Name));}
 [STAThread]static void Main(string[] a){try{
 Available.Startup("Civ5");Context.Add(new GrannyContext());Context.Add(new ProjectConfig());var c=Context.Get<GrannyContext>();c.LoadStringDatabase(a[4]);
 var file=c.LoadGrannyFile(a[0]);var wrapper=new GrannyMeshWrapper(file.Meshes[0]);var info=wrapper.getMeshInfo();
 if(file.Meshes.Count!=1||file.Models.Count!=1||info.bytesPerVertex!=40||wrapper.getNumIndices16()!=0||wrapper.getNumIndices()!=info.triangles.Count*3)throw new Exception("unexpected original layout");
 string boneNames=BoneNames(file),mats=Mats(file),meshName=info.name;var bindings=info.boneBindings.ToArray();var orig=File.ReadAllLines(a[1]);int origN=int.Parse(orig[5]);if(origN!=info.vertices.Count)throw new Exception("NB2 vertex count mismatch");
 var profiles=new Dictionary<string,GrannyVertexInfo>();
 for(int i=0;i<origN;i++){var s=Split(orig[6+i]);var v=info.vertices[i];if(Dist(v.position,s.Skip(1).Take(3).Select(F).ToArray())>.002f||Dist(v.uv,s.Skip(4).Take(2).Select(F).ToArray())>.00001f)throw new Exception("original NB2 mismatch "+i);
 string k=Key(s);if(!profiles.ContainsKey(k))profiles.Add(k,v);
 else if(!profiles[k].boneWeights.SequenceEqual(v.boneWeights)||!profiles[k].boneIndices.SequenceEqual(v.boneIndices)){
  // Identical positive weight binding is sufficient; zero-weight indices are irrelevant.
  for(int j=0;j<4;j++)if(profiles[k].boneWeights[j]!=v.boneWeights[j]||(v.boneWeights[j]>0&&profiles[k].boneIndices[j]!=v.boneIndices[j]))throw new Exception("ambiguous bone profile "+i);
 }}
 var lines=File.ReadAllLines(a[2]);int n=int.Parse(lines[5]),normN=int.Parse(lines[6+n]),triN=int.Parse(lines[7+n+normN]);if(n!=normN||triN<1||n<1)throw new Exception("candidate invalid");
 var verts=new List<GrannyVertexInfo>();var tris=new List<int[]>();
 for(int i=0;i<n;i++){var s=Split(lines[6+i]);var norm=Split(lines[7+n+i]);var b=profiles[Key(s)];verts.Add(new GrannyVertexInfo(){position=s.Skip(1).Take(3).Select(F).ToArray(),uv=s.Skip(4).Take(2).Select(F).ToArray(),normal=norm.Select(F).ToArray(),boneWeights=(int[])b.boneWeights.Clone(),boneIndices=(int[])b.boneIndices.Clone()});}
 for(int i=0;i<triN;i++){var t=Split(lines[8+n+normN+i]).Skip(1).Take(3).Select(int.Parse).ToArray();if(t.Any(x=>x<0||x>=n))throw new Exception("bad triangle index");tris.Add(t);}
 info.vertices=verts;info.triangles=tris;
 var flags=BindingFlags.Instance|BindingFlags.NonPublic;var ty=wrapper.GetType();
 ty.GetMethod("writeVertices",flags).Invoke(wrapper,new object[]{info,false,false});
 ty.GetMethod("writeTriangles",flags).Invoke(wrapper,new object[]{tris,false});
 file.Filename=a[3];file.Source="Tool";file.Save();Console.WriteLine("saved candidate");
 var reload=c.LoadGrannyFile(a[3]);var w2=new GrannyMeshWrapper(reload.Meshes[0]);var i2=w2.getMeshInfo();
 if(reload.Meshes.Count!=1||reload.Models.Count!=1||i2.vertices.Count!=n||i2.triangles.Count!=triN||BoneNames(reload)!=boneNames||Mats(reload)!=mats||i2.name!=meshName||!i2.boneBindings.SequenceEqual(bindings))throw new Exception("reload metadata mismatch");
 for(int i=0;i<n;i++)if(Dist(i2.vertices[i].position,verts[i].position)>.0001f||Dist(i2.vertices[i].uv,verts[i].uv)>.00001f||Dist(i2.vertices[i].normal,verts[i].normal)>.00001f||!i2.vertices[i].boneWeights.SequenceEqual(verts[i].boneWeights)||!i2.vertices[i].boneIndices.SequenceEqual(verts[i].boneIndices))throw new Exception("reload vertex mismatch "+i);
 for(int i=0;i<triN;i++)if(!i2.triangles[i].SequenceEqual(tris[i]))throw new Exception("reload face mismatch");
 Console.WriteLine("VERIFIED GR2 reloaded: vertices="+n+" triangles="+triN+" bones="+reload.Models[0].Skeleton.Bones.Count+" mesh bindings="+i2.boneBindings.Count+" materials="+reload.Materials.Count+" original profiles="+profiles.Count+" file size="+new FileInfo(a[3]).Length);
 }catch(Exception ex){Console.WriteLine(ex);Environment.Exit(1);}}
}
