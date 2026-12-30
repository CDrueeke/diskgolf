# Quellen der Materialien

Alle Scans stammen von [Poly Haven](https://polyhaven.com) und stehen unter CC0 (frei nutzbar, auch kommerziell, ohne Namensnennung).

| Im Spiel | Vorlage |
|---|---|
| Wiese | `leafy_grass`, `sparse_grass`, `grass_medium_01` |
| Waldboden | `forest_leaves_02`, `forest_leaves_03` |
| Kies, Fels, Gebirge | `gravel_ground_01`, `mossy_rock`, `aerial_rocks_02` |
| Abschlag, Schild | `concrete_floor_02` (entsättigt), `rough_wood` |
| Rinde | `fir_tree_01`, `bark_brown_02`, `jolcham_oak_bark_01` |
| Fichtenäste | aus den Zweigen von `fir_tree_01` zusammengesetzt |
| Laubäste | aus den Blättern von `island_tree_02` zusammengesetzt |
| Unterholz | `fern_02`, `shrub_03`, `dandelion_01`, `celandine_01` |
| Moosfelsen, Totholz | `rock_moss_set_01`, `rock_moss_set_02`, `tree_stump_01`, `dead_tree_trunk` |
| Himmel | `kloofendal_48d_partly_cloudy_puresky` |

Die Skripte in `werkzeuge/` bereiten die Scans auf, siehe [CONTRIBUTING.md](../CONTRIBUTING.md). Die Rohdaten liegen nicht im Repository.

Alles Übrige ist selbst erzeugt: Baumgerüste, Gelände, Wasser, Korb und Scheiben entstehen im Code, `ground`, `water_n`, `sign` und `disc0` bis `disc2` in `werkzeuge/flaechen.py`, die Geräusche in `werkzeuge/toene.py`.
