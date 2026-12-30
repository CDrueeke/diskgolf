extends SceneTree
## godot --headless --path . --script quellen/modelle.gd -- <ordner m/>  Macht aus glTF-Scans Netze mit Detailstufen.
## [Name, Quelle, Netznummern, Dreiecke hoechstens]
const L := [["farn","fern_02",[0,1,2,3]],["loewenzahn","dandelion_01",[2,3,4]],["scharbockskraut","celandine_01",[0,1,4]],["staude","shrub_03",[0,1,2,3]],["moosfels_a","rock_moss_set_01",[0,1,2,3,4,5]],["moosfels_b","rock_moss_set_02",[0,1,2,3,4,5,6]],["stumpf","tree_stump_01",[0]],["totholz","dead_tree_trunk",[0]]]
func _init()->void:
 var D := OS.get_cmdline_user_args()[0]
 for e in L:
  var doc := GLTFDocument.new(); var st := GLTFState.new(); var err := doc.append_from_file("%s/%s/%s.gltf"%[D,e[1],e[1]],st,8); if err: print("FEHLER ",e[1]); continue
  var k := 0; var M := st.get_meshes()
  for i in e[2]:
   var im:ImporterMesh=M[i].mesh; var a := im.get_surface_arrays(0); var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]; var box := AABB(v[0],Vector3.ZERO)
   for p in v: box=box.expand(p)
   # Mittig auf den Boden stellen
   var u := Vector3(box.get_center().x,box.position.y,box.get_center().z)
   if e[0] in ["farn","loewenzahn","scharbockskraut","staude"]: u=Vector3(box.get_center().x,maxf(box.position.y,-.02),box.get_center().z)
   for j in v.size(): v[j]-=u
   a[Mesh.ARRAY_VERTEX]=v; a[Mesh.ARRAY_TEX_UV2]=null; a[Mesh.ARRAY_COLOR]=null; var n := ImporterMesh.new(); n.add_surface(Mesh.PRIMITIVE_TRIANGLES,a); n.generate_lods(25,60,[]); var m := n.get_mesh()
   ResourceSaver.save(m,"res://modelle/%s_%d.res"%[e[0],k],ResourceSaver.FLAG_COMPRESS); print(e[0],"_",k," ",(a[Mesh.ARRAY_INDEX] as PackedInt32Array).size()/3," Dreiecke, ",n.get_surface_lod_count(0)," Stufen, Groesse ",box.size.snappedf(.01)); k+=1
 quit()
