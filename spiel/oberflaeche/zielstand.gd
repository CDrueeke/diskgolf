# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 CDrueeke
class_name Zielstand
extends RefCounted
## Alles, was die Zielanzeige für ein Bild wissen muss.

var hand: Wurfhand
var runde: Runde
## Spieler, der an der Reihe ist.
var am_zug: Spieler
## Nummer des bevorstehenden Wurfs, Strafwürfe mitgezählt.
var wurfnummer := 1
var korb := Vector3.ZERO
## Entfernung zum Korb in Metern.
var abstand := 0.0
var wind := Vector3.ZERO
## Ort des Korbs im Bild, (-1, -1) wenn er hinter der Kamera liegt.
var korb_im_bild := Vector2(-1, -1)
