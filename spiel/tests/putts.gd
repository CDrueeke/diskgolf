extends SceneTree
## Trefferquote beim Putten mit der Streuung der Einstellung "Realistisch", gezielt auf die beste Kraft und Hoehe.
func _init()->void:
 var w := Welt.new(); root.add_child(w); w.baue(); var K := w.korb_pos; seed(3)
 for links in [false,true]:
  for m in [3.0,5.0,8.0,11.0]:
   var L := Vector3(K.x+m*.2,0,K.z+m*.98); L.y=w.boden(L.x,L.z); var r0 := atan2(K.x-L.x,L.z-K.z); var dr := 1.0 if links else -1.0
   var ab := func(r:float)->Vector3: return L+Vector3(cos(r)*.28*(-1 if links else 1),1.18,sin(r)*.28*(-1 if links else 1))+Vector3(sin(r),0,-cos(r))*.5
   var gut := []
   for k in range(4,20): for h in range(0,10): for q in range(-6,7):
    var r := r0+q*.015; if Flug.rechne(w,ab.call(r),2,Flug.tempo(2,k/20.0,true),r,h*.05,0,Vector3.ZERO,0.0,0.0,dr).ende=="korb": gut.append(Vector3(k,h,q))
   # Ziel mit den meisten Treffern in der Nachbarschaft
   var best := Vector3.ZERO; var zahl := -1
   for a in gut: var n := gut.filter(func(b): return absf(a.x-b.x)<=1 and absf(a.y-b.y)<=1 and absf(a.z-b.z)<=2).size(); if n>zahl: zahl=n; best=a
   var rein := 0; var k0 := best.x/20
   for i in 100:
    var r := r0+best.z*.015+randfn(0,.008+.018*k0); if Flug.rechne(w,ab.call(r),2,Flug.tempo(2,k0,true)*(1+randfn(0,.015)),r,best.y*.05+randfn(0,.005+.010*k0),randfn(0,.03),Vector3.ZERO,0.0,randfn(0,.012),dr).ende=="korb": rein+=1
   print("links " if links else "rechts ",m," m: ",rein," % bei Kraft ",k0," Winkel ",best.y*.05," Versatz ",best.z*.015)
 quit()
