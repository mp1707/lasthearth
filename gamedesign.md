# Last Hearth — Game Design Document

**Status:** Design-Fundament für Prototyp-Entwicklung in Godot 4
**Zweck dieses Dokuments:** Das Spielkonzept, seine Genre-Mischung und die Kern-Systeme so klar zu umreißen, dass die Entwicklungsarbeit (inkl. Claude Code als Coding-Partner) einen gemeinsamen Kontext hat. Dies ist *keine* Implementierungs-Anleitung — es beschreibt das *Was* und das *Warum*, nicht das exakte *Wie*.

---

## 1. High-Level-Konzept

Last Hearth ist ein Top-Down-Action-Roguelite, der drei etablierte Genres zu einem neuen Hybrid verwebt. Der Spieler verteidigt als einzelner Held seine Heimat gegen Horden, die in Nachtwellen aus allen Richtungen angreifen. Tagsüber wird aufgerüstet, nachts wird gekämpft.

**Die drei Genre-Bausteine:**

**Zelda-artiger Action-Combat (A Link to the Past als Referenz).** Der Held bewegt sich frei auf dem Spielfeld, greift aktiv mit Schwert und später Bogen und Magie an, blockt mit Schild, rollt/dasht. Einzelne Treffer zählen, Timing matters, der Spieler ist nicht passiv.

**Vampire-Survivors-artige Arena.** Großes offenes Spielfeld, Horden von Gegnern strömen aus allen Richtungen auf Held und Haus zu. Viele Gegner gleichzeitig auf dem Bildschirm, nicht dutzendweise sondern hundertweise. Der Druck ist systemisch, nicht choreographiert.

**Tower-Defense mit festem Bauraster.** Rund um das Haus existieren vordefinierte Bauplätze (ca. 12–16 Slots). Der Spieler platziert und upgraded Türme, die in der Nacht automatisch feuern und unterstützen. Keine freie Platzierung, keine Stadt, keine Ressourcen-Ketten — nur Verteidigungs-Strukturen um das Haus. Später im Scope: Fallen, die tagsüber ausgelegt werden, und Teleporter für schnelle Mobilität.

**Die Verwebung ist der Pitch.** Jeder einzelne Baustein ist bewiesen, aber die Kombination aller drei gibt es in dieser Form auf Steam bisher nicht. Das Spiel fühlt sich an wie Zelda kurz vor Sonnenuntergang in einer Welt, in der die Nacht buchstäblich tötet.

---

## 2. Kern-Fantasie

*"Dies ist mein Haus. Sie kommen heute Nacht. Ich bleibe."*

Der emotionale Kern ist **Ortsbindung gegen Bedrohung**. Der Spieler verteidigt nicht einen abstrakten HP-Balken, sondern einen konkreten, sichtbaren Ort, den er selbst ausgerüstet hat. Jede verlorene Mauer, jeder zerstörte Turm ist ein sichtbarer Schaden an etwas, das Arbeit gekostet hat.

Der Gegenpol zu lauten, chaotischen Survivors-Ablegern: Last Hearth ist still, reduziert, meditativ in den Tagen — und präzise gefährlich in den Nächten.

---

## 3. Core Loop

**Tagphase (ca. 3–5 Minuten Spielzeit):**

- Vorschau auf die kommende Nacht (welche Gegner-Fraktion, welcher Nacht-Modifier)
- Shop besuchen: zufälliges Angebot aus Turmoptionen, Turm-Upgrades, Waffen, Waffen-Upgrades, Sekundär-Items
- Gold (aus Gegner-Drops der vorigen Nacht) ausgeben
- Türme platzieren, entfernen, upgraden auf den festen Slots ums Haus
- Held-Ausrüstung wechseln
- Nacht manuell einleiten wenn bereit

**Nachtphase (ca. 5–10 Minuten Spielzeit):**

- Horden strömen aus allen Himmelsrichtungen auf das Spielfeld
- Gegner priorisieren Held oder Haus, je nachdem was näher ist
- Türme feuern und wirken automatisch in ihrer Reichweite
- Held kämpft aktiv: Lücken schließen, Eliten abfangen, Prioritäten umschalten
- Gegner droppen Gold, das im Feld liegt und eingesammelt wird (oder automatisch nach Nacht-Ende)
- Nacht endet wenn alle Wellen besiegt sind

**Failure-Bedingungen:**

- Held-HP auf 0 → Saison verloren
- Haus-HP auf 0 → Saison verloren

**Nach der Nacht:** Zurück zur Tagphase. Eine Saison besteht aus 10–14 Nächten (genauer Wert wird im Playtest austariert). Wird eine Saison überlebt, gilt sie als gewonnen und Meta-Unlocks schalten für die nächste Saison frei. Wird sie verloren, Reset.

---

## 4. Der Spieler — Held-Mechaniken

**Bewegung:** 4- oder 8-Wege-Bewegung, Dash/Roll als kurze Bewegungs-Erweiterung mit I-Frames.

**Waffen-System:** Der Held trägt eine Primärwaffe aktiv. Waffen werden nicht durch Beute gefunden, sondern durch Gebäude-Fortschritt freigeschaltet.

- **Schwert (Startwaffe):** Melee, kurze Reichweite, schnell, hoher Burst-Schaden pro Treffer. Verschiedene Angriffsmuster möglich (Standard-Schwung, Charge-Slash, Spin-Attack als Anlehnung an ALttP).
- **Schild:** Kann passiv Projektile blocken oder aktiv gehoben werden, um in eine Richtung zu blocken. Schild ist ab Start verfügbar oder wird sehr früh freigeschaltet.
- **Bogen (freigeschaltet durch Gebäude):** Ranged, mittlere Reichweite, mittlerer Schaden. Ermöglicht schnelles Reagieren auf entfernte Bedrohungen am anderen Ende der Map.
- **Magie (freigeschaltet durch Gebäude, später):** AOE-Attacken mit Aufladung oder Cooldown. Hoher Impact, aber taktische Kosten — siehe offene Fragen.

**Waffen-Wechsel:** Der Held wechselt zwischen freigeschalteten Waffen per Hotkey. Eine Waffe aktiv zur Zeit.

**Sekundär-Items (Slot-System):** Bis zu 2–3 Slots für Zusatz-Items, die im Shop oder durch Level-Ups erworben werden. Beispiele: Dash-Variante, Element-Enchantment fürs Schwert, beschwörbarer Begleiter, Bomben. Diese Items erzeugen Build-Diversität ohne ein festes Klassen-System.

**Held-HP und Level:**

- Held startet mit begrenzten HP, Heilung über Zeit ist nicht automatisch
- Gegner droppen Gold und (optional, zu entscheiden) XP-Gems
- Held-Level erhöht Grundwerte leicht und bietet bei Level-Up eine Wahl aus mehreren Upgrades (ähnlich Survivors: „mehr Geschwindigkeit" vs. „mehr Schwert-Schaden" vs. „Dash-Cooldown reduziert")

---

## 5. Das Haus — Passiver Anker

Das Haus ist ein einzelnes zentrales Gebäude mit eigenen HP, das nicht selbst kämpft. Es ist das Spawn-Zentrum für den Helden und das Ziel der Gegner, wenn der Held nicht näher ist.

**Haus-HP** können möglicherweise im Shop repariert oder permanent erhöht werden (Upgrade-Pfad). Das Haus selbst wird nicht verschoben oder verändert — es ist der fixe Orientierungspunkt der ganzen Erfahrung.

**Visuell** ist das Haus das emotionale Zentrum des Spielfelds. Schaden am Haus sollte sichtbar sein (rissige Mauern, kaputtes Dach, aber das Haus wird nicht komplett zerstört visualisiert bis zur Niederlage).

---

## 6. Bauraster — Feste Slots

Um das Haus sind ca. 12–16 feste Slots platziert — vordefinierte Bauplätze, kein freies Terrain-Building. Diese Slots sind in verschiedenen Distanzen und Richtungen vom Haus verteilt, sodass sie unterschiedliche taktische Abdeckung bieten (nah am Haus = letzte Verteidigungslinie, weiter entfernt = Vorwärts-Verteidigung).

**Auf einem Slot kann jeweils ein Turm platziert werden.** Türme können entfernt werden (mit ggf. reduzierter Gold-Rückerstattung) und durch einen anderen Turm ersetzt werden. Türme können upgraded werden (mehrere Stufen, z. B. drei Ausbaustufen pro Turm-Typ).

**Warum feste Slots statt freier Platzierung:** massive Scope-Reduktion. Keine Pathing-Probleme, keine Grid-Validierung, keine "was wenn der Spieler eine Sackgasse baut"-Edge-Cases. Klare taktische Entscheidungen statt Optimierungs-Tyrannei. Fokus liegt auf *welchen Turm wo* statt auf *wie baue ich das Layout*.

**Erweiterung später im Scope:**

- **Fallen** (tagsüber platzierbar, einmal-Verwendung, auf Boden direkt statt auf Slot): Stachelfallen, Sprengfallen, Lockköder.
- **Teleporter** (installierbar an bestimmten Slots): ermöglichen schnelle Mobilität des Helden zwischen zwei Punkten auf der Map. Kritisch für große Maps, wenn der Held zwei Fronten abdecken muss.

---

## 7. Turm-Taxonomie

Türme sind nicht nur Damage-Dealer, sondern erfüllen fünf Funktions-Klassen. Diese Klassen-Struktur ist die Quelle der Build-Diversität.

- **Damage** — Türme, die offensive Schaden austeilen. Beispiele: Bogenturm (mittel, schnell), Ballista (hoch, langsam, lange Range).
- **Crowd Control** — Türme, die Gegner kontrollieren statt zu töten. Beispiele: Frost-Totem (slowt Gegner in Radius), Spott-Totem (zieht Aggro).
- **Utility** — Türme, die andere Systeme unterstützen. Beispiele: Brunnen (heilt Held in Radius), Späher (erhöht Range benachbarter Türme).
- **Terraforming** — Türme, die die Map verändern. Beispiele: Mauer (blockiert Gegner-Pfad, zwingt Umwege). Für V1 nur die simple Form.
- **Ritual / Progression** — Türme mit speziellen Funktionen. Beispiele: Schmiede (schaltet Bogen für den Helden frei), Zauberturm (schaltet Magie frei), Opferstein (einmalige große Explosion, zerstört sich selbst).

**V1-Zielumfang:** 6–8 Türme insgesamt, abgedeckt über mindestens drei dieser Klassen. Nicht jede Klasse muss von Anfang an vertreten sein — Damage, CC und Progression-Gates sind essenziell.

**Build-Diversität entsteht durch Synergien**, nicht durch Anzahl. Beispiele möglicher Archetypen:

- **Frost-Core:** Mehrere Frost-Totems slowen Gegner massiv, der Held räumt die Langsamen mit dem Schwert ab.
- **Sniper-Festung:** Späher + Ballisten kombiniert mit Bogen-Held für reine Range-Kontrolle.
- **Labyrinth-Engineer:** Mauern leiten Gegner durch Killzonen, wenig Offense nötig.
- **Aggro-Tank:** Spott-Totem zieht Aggro auf sich, Damage-Türme räumen auf, Held fängt Ausreißer.

---

## 8. Ökonomie und Progression

**Eine einzige Ressource: Gold.** Gegner droppen Gold, das eingesammelt wird. Keine Holz-/Stein-/Essenz-Ketten, keine Ressourcen-Produktionsgebäude. Eine Währung, klare Entscheidungen.

**Shop-System (Balatro-inspiriert):** Am Anfang jeder Tagphase öffnet der Shop mit einem zufälligen Angebot. Typische Shop-Slots könnten sein:

- 1–2 Türme oder Turm-Upgrades
- 1–2 Waffen-Upgrades oder Sekundär-Items für den Helden
- 1 Heilung / Haus-Reparatur
- Reroll-Option gegen Gold

Die Zufälligkeit des Angebots zwingt zu Anpassung. Der Spieler kann nicht jede Saison den gleichen Build spielen — er muss mit dem arbeiten, was verfügbar ist, und das mit seiner Strategie verweben.

**Gold-Einnahme:** pro Gegner-Kill, plus Bonus für Nacht-Sieg.

**Beispiel-Progressionsbogen über eine Saison (14 Nächte):**

- **Nacht 1–3:** Nur Schwert, 1–2 einfache Türme (z. B. Bogenturm), überschaubare Gegnerzahlen
- **Nacht 4–6:** Schmiede wird verfügbar → Bogen freigeschaltet. Erste CC-Türme auftauchend im Shop. Gegner-Mix wird komplexer.
- **Nacht 7–9:** Zauberturm wird verfügbar → Magie freigeschaltet. Mittlere Dichte an Türmen, erste Fraktions-Mischnächte.
- **Nacht 10–12:** Vollausgebaute Festung möglich, härtere Nacht-Modifier, Eliten in Wellen.
- **Nacht 13–14:** Saison-Climax, Boss-artige Wellen, Test aller Systeme gemeinsam.

Das ist ein *mögliches* Beispiel, keine feste Vorgabe — der genaue Kurve kommt aus Playtests.

---

## 9. Gegner — Fraktionen und Modifier

**Fraktionen** sind Gruppen von Gegnertypen mit charakteristischem Profil. Jede Nacht hat eine dominante Fraktion (Spieler bekommt Vorschau am Tag).

**V1-Zielumfang: 3 Fraktionen**, die strategische Gegensätze abdecken:

- **Untote:** langsam, HP-stark, tanky. Frost ist gegen sie schwächer (sie sind schon langsam), dafür brechen sie Mauern.
- **Goblin-Horde:** schnell, fragil, in großen Zahlen. Frost ist gegen sie stark. Hohe Volumen-Herausforderung.
- **Flyer:** fliegen über Mauern, ignorieren Labyrinthe, benötigen Ranged-Antwort. Fordern Bogen und Anti-Air-Türme.

Jede Fraktion hat 2–3 Gegner-Varianten (Standard, Elite, ggf. Miniboss).

**Nacht-Modifier** werden zusätzlich zur Fraktion aufgelegt und variieren die Bedingungen:

- **Blutmond:** Gegner haben 50% mehr HP, droppen doppelt Gold
- **Nebel:** Turm-Sichtweite halbiert
- **Sturm:** Projektile leicht abgelenkt
- **Schwarm:** 3× so viele Gegner, alle schwächer
- **Champion-Nacht:** weniger Gegner, aber alle Elite

**Kombinatorik:** 3 Fraktionen × 5 Modifier = 15 Basis-Nacht-Typen, die zusammen mit Spielerbau und Ausrüstung tausende konkrete Spielsituationen erzeugen. Der Kontext pro Nacht ändert sich, die Festung nicht automatisch — das ist die Spannungs-Quelle.

---

## 10. Rolle des Helden in der Nacht

Eine bewusste Design-Entscheidung, die sich durch alle Systeme zieht: **Der Held ist nicht der Haupt-Damage-Output.** Das sind die Türme. Der Held ist der **Entscheidungshebel**:

- Eliten abfangen, bevor sie die Turmlinie durchbrechen
- Lücken schließen, wo die Verteidigung dünn ist
- Prioritäten umschalten durch Positionierung und Aggro-Zug
- Rettungsfenster erzeugen (Heilen, Schild, gezielte AOE)

Türme ohne Held: verlieren gegen Eliten und gezielte Angriffe. Held ohne Türme: wird von schieren Zahlen überrollt. Beide zusammen: eine Chance.

---

## 11. Art Direction

**Technisch:** 16–32px Pixel-Art, klar definierte Palette (bereits begonnen), schwarze oder selektive Outlines, top-down-Perspektive.

**Emotional:** Einsamkeit, Heimat, stille Spannung. Reduzierter Hintergrund, viel Leerraum, Fokus auf Charakter- und Gebäude-Silhouetten.

**Referenzen:** A Link to the Past (Combat-Feel), Kingdom: Two Crowns (Stille und Silhouette), Hyper Light Drifter (Farb-Disziplin), Brotato (Top-Down-Lesbarkeit).

**Art-Pipeline:** Eigene Sprites in Aseprite, Zukauf von itch.io wo sinnvoll.

**Opening-Moment:** Schwarzer Bildschirm, weißer Text *"It's getting dark. They are coming. It's dangerous to go alone — take this."*, Schwert wird übergeben, Fade-in auf das Haus. Setzt den Ton für die gesamte Erfahrung.

---

## 12. Offene Design-Fragen

Bewusst nicht vorab gelöst — werden im Prototyp validiert:

- **Magie-Kosten-Modell.** Zeit-Aufladung, Ressource, HP, oder Friendly Fire? Alle vier haben Design-Konsequenzen.
- **Genaue Held-vs-Turm-Balance.** Der Entscheidungshebel-Ansatz ist die Richtung, aber der Sweet Spot braucht Playtest-Tuning.
- **Saison-Länge.** 10–14 Nächte als Startwert, exakte Zahl kommt aus Playtests.
- **XP-System für den Helden vs. reine Gold-Ökonomie.** Könnte beides parallel, oder Gold übernimmt auch XP-Funktion.
- **Heilung zwischen Nächten.** Automatische Voll-Heilung, Shop-Heilung, oder Heilung nur durch bestimmte Türme/Items?
- **Reroll-Mechaniken im Shop.** Wie teuer, wie häufig?

---

## 13. Technik-Hinweise für Godot-Implementierung

**Engine:** Godot 4, GDScript.

**Grobe Architektur-Richtung** (nur als Kontext, nicht als Vorgabe):

- **Scene-basierte Komposition** für Gegner, Türme, Projektile — jede Entität als eigene Scene, die über Exports konfigurierbar ist.
- **Signal-basierte Kommunikation** zwischen Systemen (Gegner stirbt → Gold-Drop-Signal → Gold-Manager → UI-Update).
- **Wave-Manager** als zentraler Controller für die Nachtphase, der Spawns triggert basierend auf Fraktion + Modifier.
- **Slot-System für Bauplätze** als Grid oder Array von Slot-Nodes, die Zustand (belegt / leer / Turm-Typ / Upgrade-Stufe) halten.
- **Shop-System** als eigenständiges Modul, das aus Pool-Definitionen (Turm-Pool, Waffen-Pool, Item-Pool) zufällig Angebote zieht.
- **Day/Night-State-Machine** als oberste Kontrollschicht, die zwischen Tag-Szene und Nacht-Szene wechselt.

**Performance-Hinweise:** Gegner-Zahlen im dreistelligen Bereich müssen flüssig laufen. Godot 4 ist dafür ausreichend, aber Gegner-Logik sollte lean bleiben (keine Pathfinding-Bäume pro Frame pro Gegner — einfache Zielverfolgung, ggf. Flocking-Vereinfachungen).

**Modding- / Erweiterungs-Freundlichkeit:** Türme, Gegner, Items sollten als Data-Resources (Godot Resource-Klassen) definiert sein, sodass neue Inhalte später ohne Code-Änderung hinzugefügt werden können.

---

## 14. Scope-Grenzen für Version 1

**Drin für V1:**
- 1 Biom / Map-Typ
- 3 Gegner-Fraktionen
- 6–8 Türme
- 3 Waffen (Schwert, Bogen, Magie)
- 1 Schild
- 6–8 Sekundär-Items
- 5 Nacht-Modifier
- 1 Saison-Kampagne (10–14 Nächte)
- Shop-System mit Reroll
- Feste Slots für Türme, einfache Mauern
- Meta-Unlock-System zwischen Saisons (minimal)

**Bewusst draußen für V1** (Post-Launch oder späterer Prototyp):
- Fallen und Teleporter
- Weitere Biome
- Komplexes Terraforming (Gräben, freie Mauer-Platzierung)
- Mehrere Held-Klassen
- Narrativer Story-Bogen über NPCs
- Co-op / Multiplayer

---

**Ende des Dokuments.** Dieses GDD soll als lebendiges Referenz-Dokument dienen — Änderungen aus Playtests werden ergänzt, nicht gelöscht.
