class_name Runde extends RefCounted
## Eine Bahn mit 1 bis 8 Spielern am selben Rechner. Reihenfolge nach Wettkampfregel:
## am Abschlag der Reihe nach, danach wirft immer, wer am weitesten vom Korb entfernt liegt.
const MAX := 8
const FARBEN := [Color("ff6a2e"),Color("3fa7ff"),Color("ffd23f"),Color("e0529c"),Color("5fd38d"),Color("b58cff"),Color("f4f4f0"),Color("39d0d0")]
var spieler := []
func _init(namen:Array,abschlag:Vector3)->void:
 for i in namen.size(): spieler.append({name=namen[i].name,links=namen[i].links,farbe=FARBEN[i%MAX],lage=abschlag,wuerfe=0,strafen=0,weiteste=0.0,fertig=false,nr=i})
static func weg(a:Vector3,b:Vector3)->float: return Vector2(a.x-b.x,a.z-b.z).length()
static func zahl_wuerfe(s:Dictionary)->int: return s.wuerfe+s.strafen
## Wer ist dran? -1, wenn alle eingelocht haben.
func naechster(korb:Vector3)->int:
 for i in spieler.size(): if spieler[i].wuerfe==0: return i
 var w := -1; var weit := -1.0
 for i in spieler.size(): if not spieler[i].fertig and weg(spieler[i].lage,korb)>weit: weit=weg(spieler[i].lage,korb); w=i
 return w
## Traegt einen Wurf ein. Wasser und Aus: ein Strafwurf, weiter von der alten Lage.
func werte(i:int,ende:String,ziel:Vector3)->void:
 var s:Dictionary=spieler[i]; s.wuerfe+=1
 match ende:
  "korb": s.fertig=true
  "liegt": s.weiteste=maxf(s.weiteste,weg(s.lage,ziel)); s.lage=ziel
  _: s.strafen+=1
## Rangliste als [Platz, Spieler], gleiche Wurfzahl teilt sich den Platz.
func rang()->Array:
 var l := spieler.duplicate(); l.sort_custom(func(a,b): return zahl_wuerfe(a)<zahl_wuerfe(b) or (zahl_wuerfe(a)==zahl_wuerfe(b) and a.nr<b.nr)); var o := []
 for i in l.size(): o.append([o[i-1][0] if i>0 and zahl_wuerfe(l[i])==zahl_wuerfe(l[i-1]) else i+1,l[i]])
 return o
