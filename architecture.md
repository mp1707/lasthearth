# Last Hearth — Architecture Plan

**Status:** Fundament für den Vertical-Slice-POC in Godot 4.
**Zweck:** Das *Wie* der Implementierung festlegen — so dass der POC schnell steht und spätere Erweiterungen (mehr Türme, Gegner, Waffen, Modifier, Biome) ohne Umbauten funktionieren.

Begleitdokument zu [gamedesign.md](gamedesign.md). Dort steht das *Was* und *Warum*, hier das *Wie*.

---

## 1. Leitprinzipien

Diese sechs Prinzipien sind die Entscheidungsgrundlage, wann immer bei der Implementierung Wahlmöglichkeiten auftreten.

1. **Data-driven vor code-driven.** Jede neue Waffe, jeder neue Turm, jeder neue Gegner ist eine `.tres`-Resource — kein neuer Code. Verhalten wird über Parameter in Resources gesteuert, Spezial-Mechaniken über kleine austauschbare Strategy-Objekte (siehe Abschnitt 6).
2. **Scene-Komposition vor Vererbung.** Eine Entität ist eine Scene, die aus kleinen wiederverwendbaren Child-Nodes zusammengesteckt wird (`HealthComponent`, `HitboxComponent`, `MovementComponent`, …). Kein tiefer Klassen-Baum.
3. **Signal-basierte Kommunikation.** Systeme reden über Signals, nicht über direkte Node-Referenzen. Ein zentraler `EventBus`-Autoload für cross-cutting Events (Gegner gestorben, Nacht beendet, Gold verdient).
4. **Autoloads nur für echte Global-State-Systeme.** Game State, Economy, EventBus — nicht mehr. Alles andere lebt in der Scene.
5. **State-Machines explizit.** Day/Night, Hero-Actions, Enemy-AI, Tower-Lifecycle — jede dieser Flow-Logiken ist eine klar benannte State-Machine, keine verstreuten `if`-Ketten.
6. **Scope-Disziplin für den POC.** Alles, was in Abschnitt 14 nicht als *POC-Scope* markiert ist, wird bewusst aufgeschoben — aber die Systeme werden so gebaut, dass diese Features später *hinzugefügt*, nicht *eingefügt* werden.

---

## 2. Projektstruktur

```
res://
├── project.godot
├── gamedesign.md
├── architecture.md
│
├── assets/                     # Roh-Assets (Sprites, Audio, Fonts)
│   ├── sprites/
│   ├── audio/
│   └── fonts/
│
├── data/                       # Alle .tres-Resources (Inhalte)
│   ├── weapons/                # WeaponData.tres
│   ├── towers/                 # TowerData.tres (inkl. Upgrade-Stufen)
│   ├── enemies/                # EnemyData.tres
│   ├── factions/               # FactionData.tres
│   ├── items/                  # SecondaryItemData.tres
│   ├── modifiers/              # NightModifierData.tres
│   ├── waves/                  # WavePatternData.tres, NightPlan.tres
│   └── shop_pools/             # ShopPool.tres
│
├── scripts/                    # Pure GDScript ohne .tscn
│   ├── core/                   # Autoloads, EventBus, GameState, Economy
│   ├── resources/              # Custom Resource-Klassen (WeaponData, …)
│   ├── components/             # Wiederverwendbare Component-Scripts
│   ├── state_machines/         # Generic StateMachine + States
│   ├── systems/                # WaveDirector, ShopService, UpgradeService
│   └── utils/                  # Math, Helpers, Constants
│
├── scenes/
│   ├── main/                   # Main.tscn, Bootstrap
│   ├── game/                   # GameWorld.tscn, DayNightController
│   ├── hero/                   # Hero.tscn + Hero-Child-Scenes
│   ├── house/                  # House.tscn
│   ├── towers/                 # BaseTower.tscn + spezifische Varianten
│   ├── enemies/                # BaseEnemy.tscn + Fraktions-Varianten
│   ├── projectiles/            # BaseProjectile.tscn
│   ├── pickups/                # GoldPickup.tscn, XPGem.tscn
│   ├── components/             # HealthComponent.tscn, HitboxComponent.tscn
│   ├── ui/                     # HUD, ShopScreen, UpgradeChoice, GameOver
│   └── world/                  # Map, BuildSlot.tscn, TileSet
│
└── tests/                      # GUT-Tests (optional, aber empfohlen)
```

**Benennungs-Konventionen**

- Scene-Dateien: `PascalCase.tscn`, Resource-Dateien: `snake_case.tres`.
- Scripts: `snake_case.gd` (Godot-Konvention).
- Klassen-Register über `class_name`, um global als Typ verfügbar zu sein (`class_name WeaponData`).
- Signals: Verb in Vergangenheit (`enemy_died`, `night_ended`, `gold_earned`).

---

## 3. Autoloads (Singletons) — absichtlich minimal

Nur *echte* globale Dienste werden Autoload. Jeder zusätzliche Autoload ist eine bewusste Entscheidung.

| Autoload | Verantwortung | Darf hören | Darf senden |
|----------|---------------|------------|-------------|
| `EventBus` | Zentraler Signal-Hub, zustandslos | — | alle Events |
| `GameState` | Laufende Run-Daten (Nacht-Nr., Saison, HP, Tag/Nacht) | EventBus | state-Change-Events |
| `Economy` | Gold-Konto, Ausgaben/Einnahmen | EventBus (`enemy_died`, `item_purchased`) | `gold_changed` |
| `DataRegistry` | Lädt alle `.tres` aus `data/` und indiziert nach ID | — | — |
| `SceneRouter` | Transitions zwischen Main-Menu / Game / GameOver | — | — |
| `AudioManager` | SFX- und Music-Playback | EventBus | — |

**Nicht Autoload:** Wave-Director, Shop-Service, Slot-Manager, Upgrade-Service. Diese leben in der `GameWorld`-Scene und werden bei Run-Ende garbage-collected — sauberer als Autoloads, die mit zurückgesetztem State neu gestartet werden müssen.

---

## 4. Der EventBus — Kommunikations-Rückgrat

Ein einziger Autoload (`scripts/core/event_bus.gd`), der nur Signals deklariert. Kein State, keine Logik.

```gdscript
class_name EventBusSingleton extends Node

# Combat
signal enemy_spawned(enemy: Node)
signal enemy_died(enemy: Node, killer: Node)
signal damage_dealt(target: Node, amount: float, source: Node)

# Economy
signal gold_earned(amount: int, source: Node)
signal gold_spent(amount: int, reason: String)
signal gold_changed(new_total: int)

# Flow
signal night_started(night_number: int, plan: NightPlan)
signal night_ended(night_number: int, outcome: StringName) # "victory" | "defeat"
signal day_started(night_number: int)
signal shop_opened()
signal shop_closed()

# Build
signal slot_selected(slot: BuildSlot)
signal tower_placed(slot: BuildSlot, tower: Node)
signal tower_sold(slot: BuildSlot, refund: int)
signal tower_upgraded(slot: BuildSlot, new_level: int)

# Hero
signal hero_leveled(new_level: int)
signal hero_weapon_changed(weapon: WeaponData)
signal hero_died()
signal house_destroyed()
```

**Regeln für den Bus:**

- Domänen-Events, nicht UI-Events. (Buttons reden lokal mit ihrem Screen.)
- Payload enthält, was Empfänger brauchen, ohne dass sie nachgucken müssen.
- Ein Event ist eine *Tatsache*, kein Befehl. `enemy_died` statt `kill_enemy`.
- Wer das Event auslöst, ist egal — das entkoppelt Sender und Empfänger.

---

## 5. Resource-Klassen — die Daten-Schicht

Jede Inhalts-Kategorie hat eine eigene Custom Resource. Designer (auch du) erstellst neue Inhalte im Inspector, nie im Code.

### 5.1 `WeaponData`

```gdscript
class_name WeaponData extends Resource

@export var id: StringName
@export var display_name: String
@export var icon: Texture2D
@export var weapon_scene: PackedScene  # instanziiertes Verhalten
@export var base_damage: float
@export var attack_rate: float          # Angriffe/Sek.
@export var range: float
@export var knockback: float
@export_group("Upgrade")
@export var upgrade_levels: Array[WeaponUpgradeLevel]
```

### 5.2 `TowerData`

```gdscript
class_name TowerData extends Resource

@export var id: StringName
@export var display_name: String
@export var category: TowerCategory    # Enum: DAMAGE, CC, UTILITY, TERRAFORM, RITUAL
@export var icon: Texture2D
@export var tower_scene: PackedScene
@export var cost: int
@export var refund_ratio: float = 0.5
@export var levels: Array[TowerLevelData]  # Stufe 1..N mit Stats + Scene-Override
```

### 5.3 `EnemyData`

```gdscript
class_name EnemyData extends Resource

@export var id: StringName
@export var faction: StringName
@export var variant: EnemyVariant      # NORMAL, ELITE, MINIBOSS
@export var enemy_scene: PackedScene
@export var max_hp: float
@export var move_speed: float
@export var contact_damage: float
@export var gold_drop: Vector2i        # min, max
@export var xp_drop: int
@export_group("Presentation")
@export var sprite_texture: Texture2D  # optionaler Sprite-Override pro Variante
@export var sprite_scale: Vector2      # sichtbare Varianten, ohne neue Enemy-Scene
@export_group("Behavior")
@export var targeting: TargetingStrategy  # Resource, siehe 6
@export var abilities: Array[EnemyAbility]
```

### 5.4 `NightPlan` und `WavePattern`

Ein `NightPlan` beschreibt eine komplette Nacht: Fraktion, Modifier, Liste von Wave-Patterns mit Timing. Ein `WavePattern` ist eine wiederverwendbare Spawn-Regel (z. B. „30× Goblin in 5 Sekunden aus Norden").

```gdscript
class_name NightPlan extends Resource

@export var night_number: int
@export var primary_faction: FactionData
@export var modifier: NightModifierData
@export var waves: Array[ScheduledWave]  # {wave: WavePattern, start_time: float}
@export var boss: EnemyData  # optional
```

Das erlaubt später beliebig komplexe Nacht-Kompositionen, ohne Code anzufassen.

### 5.5 Weitere

- `SecondaryItemData` — Held-Slot-Items (Bomben, Dash-Variante, …).
- `NightModifierData` — Blutmond, Nebel, Schwarm.
- `FactionData` — Fraktions-Meta (Farb-Palette, Standard-Gegner-Pool).
- `ShopPool` — gewichtete Listen für die Shop-Angebots-Generierung.

**Alle Resources werden beim Spielstart von `DataRegistry` eingelesen** (`res://data/**/*.tres`) und in Dictionaries indiziert. Gameplay-Code referenziert Inhalte nur per `id`, nie per direktem `preload`.

---

## 6. Strategy-Resources für Verhalten

Nicht jedes Verhalten passt in Parameter. Statt das in `if`-Ketten in einer Mega-Funktion zu erschlagen, nutzen wir austauschbare *Behavior-Resources* — kleine Resource-Klassen mit einer virtuellen Methode.

**Beispiel Targeting:**

```gdscript
class_name TargetingStrategy extends Resource
func pick_target(from: Node2D, candidates: Array) -> Node2D:
    return null  # override

class_name TargetClosest extends TargetingStrategy
func pick_target(from, candidates):
    # Implementierung
```

Gleiches Muster für:

- **Tower Targeting** (`ClosestToHouse`, `LowestHP`, `FirstInRange`, `Strongest`).
- **Enemy Movement** (`StraightLine`, `FlankHouse`, `SwarmFlocking`, `FlyOverWalls`).
- **Projectile Behavior** (`Linear`, `Homing`, `Arcing`, `Piercing`).
- **Weapon Attack Pattern** (`MeleeSwing`, `ChargedSlash`, `SpinAttack`, `ArrowShot`).

Neuer Verhaltenstyp = neue `.gd`-Klasse mit Resource-Base + `.tres` im `data/`-Ordner. Kein Umbau von Bestand.

---

## 7. Der Held — Komponenten-basiert

Der Hero ist eine Scene, die aus kleinen Components besteht. Jede Component ist ein eigener Node mit eigenem Script, der ein klar umrissenes Stück Verhalten kapselt.

```
Hero (CharacterBody2D)
├── Sprite2D
├── AnimationPlayer
├── HealthComponent
├── HitboxComponent            # nimmt Schaden von Enemy-Hurtboxen
├── MovementComponent          # 8-Wege + Dash mit I-Frames
├── WeaponHolder               # hält aktuelle Waffe als Child-Scene
├── SecondaryItemSlots         # 2–3 aktivierbare Items
├── ExperienceComponent        # optional für V1
├── PickupMagnetComponent      # zieht Gold/XP an
└── StateMachine               # IDLE, MOVING, ATTACKING, DASHING, HURT, DEAD
```

**Warum Components?** Jede Component ist isoliert testbar, wiederverwendbar (Gegner nutzt dieselbe `HealthComponent`!), und das Inspector-Setup macht klar, was eine Entität kann, ohne in Scripts zu lesen.

**Waffen-Wechsel:** `WeaponHolder` akzeptiert eine `WeaponData`, instanziiert deren `weapon_scene` als Child, free'd die alte. Waffen sind selbst kleine Scenes (`Sword.tscn`, `Bow.tscn`), die ihre Attack-Pattern-Strategy anwenden.

---

## 8. Gegner — dieselbe Komponenten-Logik, aber leichter

```
BaseEnemy (CharacterBody2D)
├── Sprite2D
├── HealthComponent
├── HitboxComponent
├── HurtboxComponent           # fügt Spieler/Haus Schaden zu
├── EnemyMovementComponent     # wendet MovementStrategy an
├── LootComponent              # dropped Gold+XP via EnemyData.gold_drop
└── AIStateMachine             # SEEKING, ATTACKING, STUNNED, DYING
```

**Performance-kritisch** (dreistellige Gegnerzahlen):

- **Kein per-Frame-Pathfinding.** Ziel-Auswahl alle N Frames, Bewegung dazwischen linear interpoliert.
- **Flocking/Separation nur im Umkreis** — via `Area2D`, nicht gegen alle Gegner.
- **Object-Pooling** für Gegner *und* Projektile ab POC. Erspart später einen Rewrite.
- Eine einzige `BaseEnemy.tscn`, die per `EnemyData` in `_ready()` konfiguriert wird — keine zehn fast-identische Scenes.

---

## 9. Haus und Bau-Slots

### Haus

```
House (StaticBody2D)
├── Sprite2D (mit Damage-Varianten)
├── HealthComponent            # selber Component wie Hero
└── HurtboxComponent           # nimmt Gegner-Kontaktschaden
```

Signalisiert beim Tod `EventBus.house_destroyed` → `GameState` triggert Defeat.

### BuildSlot

Vordefinierte `BuildSlot`-Nodes im Level. Jeder Slot kennt seinen Zustand und seinen aktuellen Turm.

```
BuildSlot (Area2D)
├── Sprite2D (leer / belegt)
├── SlotHighlight (visible nur im Tag-Modus)
└── script: build_slot.gd
    - state: EMPTY | OCCUPIED
    - current_tower: Node (oder null)
    - place(tower_data, level=1)
    - remove() -> refund
    - upgrade()
```

Der `SlotManager` (Node in `GameWorld`) hält ein Array aller Slots, serialisiert ihren Zustand für Save/Load, und vermittelt Shop → Slot-Platzierung (Ghost-Preview, Click zum Bestätigen).

**Warum feste Slots als Scene-Nodes?** Keine Pathfinding-Validierung nötig, Positions im Editor platzierbar, Erweiterung per Duplicate-&-Move. Slot-Anzahl/-Verteilung ist eine Design-Entscheidung im Editor, nicht im Code.

---

## 10. Türme

```
BaseTower (Node2D)
├── Sprite2D
├── RangeArea (Area2D)
│   └── CollisionShape2D (Kreis = range)
├── TargetingComponent         # wendet TargetingStrategy an
├── WeaponComponent            # feuert Projectile via Cooldown-Timer
└── UpgradeComponent           # hält aktuelle Stufe, wendet TowerLevelData an
```

**Turm-Varianten** sind meist *nicht* neue Scenes, sondern dieselbe `BaseTower.tscn` mit anderer `TowerData`. Erst wenn ein Turm fundamental anderes Verhalten braucht (z. B. Aura-Turm, Beschwörer, Mauer), kriegt er eine eigene Scene, die dieselben Verträge erfüllt (hat RangeArea + reagiert auf Place/Upgrade/Sell).

**Turm-Upgrade** = `UpgradeComponent.apply_level(tower_data.levels[n])`: tauscht Sprite, passt Range/Damage/Cooldown an, ggf. neue Strategy-Resource. Nie einen Turm neu instanziieren, um ihn upzugraden.

---

## 11. Waffen- und Upgrade-System

Waffen teilen sich dieselbe Upgrade-Logik wie Türme: ein `WeaponUpgradeLevel` ist eine Resource, die Stats und optional Strategy-Overrides enthält.

**Zentraler `UpgradeService`** (Node in `GameWorld`):

- Held-Level-Ups: zieht drei Optionen aus einem Pool, präsentiert sie per UI, wendet gewählte an.
- Waffen-Upgrades aus dem Shop: findet aktive Waffe und hebt ihre `current_level` an.
- Turm-Upgrades aus dem Shop: delegiert an den selektierten Slot.

Der Service ist *der einzige* Ort, der Upgrades anwendet — verhindert, dass verstreute Stellen Stats modifizieren.

---

## 12. Wave-/Nacht-System

### Hierarchie

- **SeasonPlan** — Liste von `NightPlan`s, die eine Saison ausmachen.
- **NightPlan** — beschreibt eine einzelne Nacht (s. 5.4).
- **WavePattern** — Spawn-Rezept (welcher Gegner, wie viele, wo, in welchem Tempo).

### WaveDirector

Ein Node in `GameWorld`, der beim `night_started`-Event den aktuellen `NightPlan` übernimmt und Welle für Welle abarbeitet. Er:

- spawnt Gegner aus dem Pool an definierten Spawn-Zonen am Map-Rand,
- wendet die Modifier der Nacht auf Spawn-Parameter an (Blutmond → +50% HP usw.),
- zählt lebende Gegner und emittiert `night_ended` wenn alles weg.

Modifier sind *Resource* + *kleine Apply-Funktion*. So wird ein neuer Modifier eine neue `.gd`-Klasse, keine Wave-Director-Änderung.

---

## 13. Tag/Nacht — die oberste State-Machine

Zwei Zustände, saubere Transitions — das ist das Skelett des Gameplay-Loops.

```
         ┌──────────────────────────────────────┐
         │                                      │
         ▼                                      │
    ┌──────────┐   night_started   ┌──────────┐ │
    │   DAY    │ ───────────────▶  │  NIGHT   │ │
    │          │                   │          │ │
    │  Shop    │   night_ended     │ Horde    │ │
    │  Build   │ ◀──── victory ─── │ spawning │ │
    └──────────┘                   └──────────┘ │
         │                              │       │
         │ hero_died / house_destroyed  │       │
         └──────────────▶ GAME OVER ◀───┘       │
                                                │
                                                │
```

- **DAY-Entry:** Shop öffnen (`ShopService.roll()`), Bau-Slots highlighten, „Start Night"-Button aktivieren.
- **NIGHT-Entry:** Shop schließen, Modifier anwenden, WaveDirector starten.
- **Transition-Garantien:** Keine Szene wird ausgetauscht, nur UI und aktive Controller. Spielwelt bleibt persistent.

Implementiert als `DayNightController` mit generischer `StateMachine`-Base in `scripts/state_machines/`.

---

## 14. Shop-System

Ein `ShopService` liest `ShopPool`-Resources und würfelt ein Angebot.

**Angebots-Struktur pro Tag:**

- 1–2 Türme/Turm-Upgrades,
- 1–2 Waffen/Waffen-Upgrades oder Held-Items,
- 1 Reparatur/Heilung,
- 1 Reroll-Option.

**Pools sind Resources,** d. h. Gewichtung und Inhalte sind im Editor tweakbar. Fraktions- und Nacht-basierte Filter sind erweiterbar (z. B. Flyer-Nacht bald → Anti-Air-Turm kriegt höheres Gewicht).

**Kauf-Flow:**

1. Spieler klickt Angebot → `ShopService.purchase(offer_index)`.
2. Service prüft `Economy.can_afford(cost)`, zieht ab.
3. Service entscheidet per Typ: Waffe → an Hero übergeben; Turm → Build-Modus aktivieren (`EventBus.tower_placement_started`); Item → Hero-Slot füllen; Upgrade → `UpgradeService`.
4. Erfolg → `EventBus.item_purchased(offer)` → UI aktualisiert.

Der Shop kennt *nicht*, wo Gegenstände landen — er delegiert konsequent.

---

## 15. UI-Schicht

Getrennt nach Lebensdauer:

- **HUD** (persistent): HP-Balken Held, HP-Balken Haus, Gold, Nacht-Counter, Wellen-Progress.
- **Screens** (zustandsgebunden): ShopScreen, UpgradeChoiceScreen, GameOverScreen.
- **World-UI** (in-Game): Slot-Highlights, Damage-Numbers, Turm-Tooltips.

UI hört auf den EventBus, **UI schickt nie Gameplay-Events direkt.** Ein Shop-Button ruft `ShopService.purchase()` auf, nicht `EventBus.emit(...)` — der Service entscheidet, was als Event rausgeht.

---

## 16. Save-/Load-Skizze (Post-POC, aber jetzt schon einplanen)

Weil Run-Zustand rein in Nodes und Resources liegt, ist Serialisierung eine Frage des „wer fragt wen nach seinem State":

- `GameState` serialisiert seinen eigenen State (Nacht-Nr., HP-Werte, Gold).
- `SlotManager` serialisiert pro Slot: `{id, tower_data.id, level}`.
- `Hero` serialisiert: `{weapon_id, weapon_level, items: [...], hp, pos}`.
- Alles referenziert Inhalte per `StringName`-ID, nie per Resource-Pfad.

Heißt: Save = JSON-Dump der Top-Level-Dicts. Load = Registry-Lookup + Rekonstruktion. Wichtig ist nur, dass **wir jetzt schon Inhalte per ID ansprechen, nicht per direktem `preload("res://…")` in Gameplay-Code**.

---

## 17. Vertical-Slice-Scope — was der POC konkret beweist

Ziel des POCs: *Ein vollständiger Core Loop mit zwei Nächten.* Nicht mehr, nicht weniger.

**In-Scope:**

- 1 Held mit Schwert (Melee, eine Attack-Pattern) + Dash.
- 1 Haus mit HP-Bar, Damage-Reaktion.
- 4–6 Build-Slots auf einer Test-Map.
- 2 Turm-Typen (z. B. Bogenturm + Frost-Totem) mit je einer Upgrade-Stufe.
- 1 Gegnerfraktion mit 2 Varianten (Standard + Elite).
- WaveDirector mit 2 hart verdrahteten `NightPlan`-Resources (Nacht 1 leicht, Nacht 2 schwerer).
- Gold-Drops + Pickup + Economy-HUD.
- Shop mit 4 Slots, Reroll, Kauf-Flow für Turm+Upgrade.
- Tag/Nacht-Transition mit manuellem „Start Night"-Button.
- Defeat-Screen bei Held- oder Haus-Tod; Victory-Screen nach Nacht 2.

**Out-of-Scope für den POC, aber Architektur muss passen:**

- Bogen, Magie, Schild (Waffen-Framework steht, Inhalte fehlen).
- Weitere Fraktionen und Modifier (Resources liegen vor, keine gemacht).
- Held-Level-Ups (Service steht, keine Pools).
- Meta-Unlocks zwischen Saisons.
- Sekundär-Items (Slots im Hero existieren, keine Items definiert).
- Fallen, Teleporter.

**Raus-gehalten aus dem POC:**

- Polished Art (Placeholder-Sprites reichen).
- Sound-Balance (einfachste Hooks).
- Save/Load (Architektur erlaubt es, POC implementiert es nicht).

---

## 18. Implementations-Reihenfolge (empfohlen)

1. **Grundgerüst:** Autoloads anlegen (EventBus, GameState, Economy, DataRegistry), leere `GameWorld.tscn`, Bootstrap.
2. **Resource-Klassen:** Alle `class_name …Data extends Resource` anlegen (ohne Inhalt). Hero-Components-Scripts mit Interfaces.
3. **Hero-Vertical-Slice:** Hero mit Schwert, Dash, kollidiert mit einem Dummy-Gegner, HP-Bar.
4. **Gegner + Wave:** `BaseEnemy` + `EnemyData`, WaveDirector mit einer Welle, Gold-Drops.
5. **Haus + Slots:** House mit HP, 4 Slots auf der Map, manuelles Platzieren per Debug-Button.
6. **Turm:** Ein Bogenturm, der automatisch schießt.
7. **Day/Night-State-Machine:** Nacht-Start, Nacht-Ende bei leerem Feld, Tag-Phase.
8. **Shop:** Service + Screen, Kauf → Build-Preview → Platzierung.
9. **Upgrade-Pfad:** Turm-Upgrade, Hero-Waffen-Upgrade.
10. **Zweite Nacht + Modifier-Hook:** beweist, dass alles wiederholbar ist.

Jeder Schritt endet mit einem Moment, in dem man im Editor *Play* drückt und etwas Sinnvolles passiert.

---

## 19. Anti-Patterns, die wir explizit vermeiden

- **`get_node("../../../Foo")`-Pfadgefrickel.** Entweder Signals oder exports.
- **Fette Autoloads mit Gameplay-Logik.** Autoloads sind Services, keine Controller.
- **Inhalte als hart-codierte Enums oder Dictionaries.** Immer Resources.
- **Tower/Enemy-Scenes per Vererbung.** Lieber Composition + Data.
- **UI, die direkt Gameplay-State ändert.** UI ruft Services, Services emittieren Events, Welt reagiert.
- **Zufälliges `preload("res://data/...")`.** Alles über `DataRegistry.get(id)`.
- **Ein Mega-`GameManager`-Autoload.** Aufgeteilt wie in Abschnitt 3.

---

**Ende des Dokuments.** Dieses Dokument wird bei größeren Architektur-Entscheidungen ergänzt — so wie die GDD bei Design-Entscheidungen wächst. Kleine Abweichungen (eine Signal-Umbenennung, ein neuer Component) brauchen kein Update; strukturelle Änderungen schon.
