# Last Hearth — POC-Plan (Vertical Slice)

**Status:** Arbeitsdokument. Haken setzen, wenn ein Schritt verifiziert läuft.
**Ziel:** Spielbarer Vertical-Slice-POC gemäß `architecture.md` §17 — 2 Nächte, 2 Türme, 2 Gegner-Varianten, Shop mit Reroll, Day/Night-Loop.
**Bezug:** Jede Phase referenziert den passenden Abschnitt in `architecture.md` (A§x) und `gamedesign.md` (G§x).

---

## Spielweiten-Fundament

- **Basis-Auflösung:** 480×270 (skaliert 4× auf 1080p, 8× auf 4K)
- **Tile-Größe:** 32×32 px
- **Hero-Sprite-Richtwert:** 24×32 px (Kopf oben, Füße am Tile-Grund)
- **Renderer:** Forward+ (bereits gesetzt)

## Fortschritts-Übersicht

- [x] **Phase 0** — Projekt-Konfiguration
- [x] **Phase 1** — Autoloads & Grundgerüst
- [x] **Phase 2** — Resource-Klassen-Skelett
- [x] **Phase 3** — Komponenten-Bibliothek
- [x] **Phase 4** — Welt & Kamera
- [x] **Phase 5** — Held-Bewegung (ohne Waffe)
- [x] **Phase 6** — Schwert & Hero-Combat
- [x] **Phase 7** — Erster Gegner (Goblin)
- [x] **Phase 8** — Haus
- [x] **Phase 9** — Bau-Slots & SlotManager
- [x] **Phase 10** — Erster Turm (Bogenturm)
- [x] **Phase 11** — WaveDirector & Nacht 1
- [x] **Phase 12** — Day/Night-State-Machine
- [x] **Phase 13** — HUD, Gold-Drops & Pickup
- [x] **Phase 14** — Shop (minimal: Turm + Reroll)
- [x] **Phase 15** — Zweiter Turm (Frost-Totem) + Upgrade-Pfad
- [x] **Phase 16** — Zweite Gegner-Variante (Elite-Goblin)
- [x] **Phase 17** — Nacht 2 + Modifier-Hook
- [x] **Phase 18** — Game-Over / Victory
- [x] **Phase 19** — Polish-Pass

---

## Phase 0 — Projekt-Konfiguration

**Ziel:** Pixel-Perfect-Setup, Input-Map, Window-Stretch. Alles im `Project Settings`-Dialog, kein Code.
_Bezug: G§11 (Art Direction), A§2 (Ordner existieren bereits)._

- [x] Display/Window: `viewport_width=480`, `viewport_height=270`
- [x] Display/Window: `window_width_override=1920`, `window_height_override=1080`
- [x] Display/Window/Stretch: `mode=canvas_items`, `aspect=keep`, `scale_mode=integer`
- [x] Rendering/Textures/Canvas Textures: `default_texture_filter=Nearest`
- [x] Input Map anlegen: `move_up` (W / ↑), `move_down` (S / ↓), `move_left` (A / ←), `move_right` (D / →), `attack` (Left Mouse / Space), `dash` (Shift), `interact` (E), `debug_start_night` (N — nur für Phase 11–12)
- [x] Physics/2D: `layer_names` → 1=World, 2=Hero, 3=Enemy, 4=HeroHurtbox, 5=EnemyHurtbox, 6=Pickup, 7=TowerRange
- [x] Application/Config: `name="Last Hearth"` setzen (aktuell noch „zelda-survivor-td")

**Spielbar-Check:** Play drücken → leeres Fenster in korrekter Auflösung, skaliert sauber, keine Input-Warnungen in Konsole.

---

## Phase 1 — Autoloads & Grundgerüst

**Ziel:** Die sechs Autoloads aus A§3 existieren als leere Hüllen. Bootstrap → `Main.tscn` → `GameWorld.tscn`.
_Bezug: A§3, A§4._

- [x] `scripts/core/event_bus.gd` — `class_name EventBusSingleton extends Node`, alle Signals aus A§4 deklariert, **kein** State
- [x] `scripts/core/game_state.gd` — hält `current_night: int`, `phase: Phase` (Enum DAY/NIGHT), `is_game_over: bool`
- [x] `scripts/core/economy.gd` — `gold: int`, `add(amount, source)`, `can_afford(cost)`, `spend(amount, reason)`, lauscht auf `enemy_died`
- [x] `scripts/core/data_registry.gd` — scannt `res://data/**/*.tres` und indiziert per `id`. Erstmal leer, wird in Phase 2 befüllt
- [x] `scripts/core/scene_router.gd` — `goto(main|game|game_over)`
- [x] `scripts/core/audio_manager.gd` — Stub, Signatur steht (`play_sfx(id)`)
- [x] Alle sechs in `Project Settings → AutoLoad` eintragen (Reihenfolge: DataRegistry → EventBus → GameState → Economy → AudioManager → SceneRouter)
- [x] `scenes/main/Main.tscn` — Node mit `main.gd`, ruft `SceneRouter.goto("game")`
- [x] `scenes/game/GameWorld.tscn` — leere Node2D, Hauptszene
- [x] `Project Settings → Run → Main Scene = Main.tscn`

**Spielbar-Check:** Play → Konsole zeigt „EventBus ready, GameState ready, …". GameWorld ist leer, kein Crash.

---

## Phase 2 — Resource-Klassen-Skelett

**Ziel:** Alle Custom-Resource-Klassen existieren mit ihren `@export`s, leer. Noch keine `.tres`-Instanzen.
_Bezug: A§5, A§6._

- [x] `scripts/resources/weapon_data.gd` (`class_name WeaponData extends Resource`) — Felder aus A§5.1
- [x] `scripts/resources/weapon_upgrade_level.gd`
- [x] `scripts/resources/tower_data.gd` + `tower_level_data.gd` — Felder aus A§5.2
- [x] `scripts/resources/enemy_data.gd` — Felder aus A§5.3
- [x] `scripts/resources/faction_data.gd`
- [x] `scripts/resources/night_plan.gd` + `scheduled_wave.gd` + `wave_pattern.gd` — A§5.4
- [x] `scripts/resources/night_modifier_data.gd`
- [x] `scripts/resources/shop_pool.gd`
- [x] `scripts/resources/targeting_strategy.gd` (Base) + erste Strategien `target_closest.gd`, `target_first_in_range.gd` — A§6
- [x] `scripts/resources/movement_strategy.gd` (Base) + `straight_line.gd`
- [x] `scripts/resources/projectile_behavior.gd` (Base) + `linear.gd`

**Spielbar-Check:** Im Editor → Rechtsklick in `data/` → „New Resource" zeigt alle eigenen Resource-Typen an.

---

## Phase 3 — Komponenten-Bibliothek

**Ziel:** Wiederverwendbare Components, die in Hero, Enemy, House stecken werden. Jede als eigene kleine Scene + Script.
_Bezug: A§7, A§8, G§4._

- [x] `scenes/components/HealthComponent.tscn` + Script: `max_hp`, `hp`, `take_damage(amount, source)`, Signals `hp_changed`, `died`
- [x] `scenes/components/HitboxComponent.tscn` (Area2D) — empfängt Schaden, leitet an HealthComponent
- [x] `scenes/components/HurtboxComponent.tscn` (Area2D) — teilt Schaden aus, `damage`-Export
- [x] `scripts/state_machines/state_machine.gd` + `state.gd` (Base) — generisch, A§13
- [x] `scenes/components/MovementComponent.tscn` + Script — 8-Wege-Input, `speed`-Export, Dash-API (`try_dash()`), I-Frames via Signal an Hitbox
- [x] `scenes/components/PickupMagnetComponent.tscn` (Area2D) — zieht `pickup`-Gruppe-Nodes an

**Spielbar-Check:** Test-Scene: zwei Nodes mit Hitbox+Hurtbox, bei Überlappung loggt Hitbox den Schaden.

---

## Phase 4 — Welt & Kamera

**Ziel:** Spielfeld-Grundriss, damit der Held sich in etwas Sichtbarem bewegt.
_Bezug: A§2 (scenes/world), G§5 (Haus als Zentrum)._

- [x] `scenes/world/Map.tscn` — TileMapLayer mit 60×34 Tiles Gras-Placeholder (einfaches Pattern, Platzhalter-Sprite reicht)
- [x] Weltgröße in GameWorld: ca. 60×34 Tiles (1920×1088 px), Kamera-Limits setzen
- [x] Map in `GameWorld.tscn` einhängen

**Spielbar-Check:** Play → grüne Fläche sichtbar, richtige Skalierung.

---

## Phase 5 — Held-Bewegung (ohne Waffe)

**Ziel:** Held auf der Map, bewegt sich, dashet, Kamera folgt.
_Bezug: A§7, G§4._

- [x] `scenes/hero/Hero.tscn` — `CharacterBody2D` mit Sprite-Placeholder (32×32 Quadrat reicht)
- [x] Child-Nodes: HealthComponent, HitboxComponent, MovementComponent, WeaponHolder (leer), `Camera2D` (current, pixel-snap)
- [x] `scripts/state_machines/hero/` → States: `IDLE`, `MOVING`, `DASHING`, `HURT`, `DEAD`
- [x] StateMachine an Hero hängen, Startstate IDLE
- [x] Hero-Instanz in GameWorld platzieren

**Spielbar-Check:** Play → Held bewegt sich mit WASD, dashet mit Shift (sichtbar durch kurzen Speed-Spike), Kamera folgt.

---

## Phase 6 — Schwert & Hero-Combat

**Ziel:** Schwert als eigene Waffen-Scene, vom WeaponHolder instanziiert. Attack-Pattern „MeleeSwing".
_Bezug: A§5.1, A§7, G§4._

- [x] `data/weapons/sword_basic.tres` (WeaponData) — Base-Damage, Rate, Range, Knockback
- [x] `scenes/hero/Sword.tscn` — Node2D mit Sprite + HurtboxComponent (aktiv nur während Swing-Frames)
- [x] `scripts/components/weapon_holder.gd` — `equip(weapon_data)`, instanziiert `weapon_scene`, free't die alte
- [x] Hero-StateMachine: neuer State `ATTACKING`, triggert Swing-Animation
- [x] Starter-Equip: Hero `_ready()` → `DataRegistry.get_weapon("sword_basic")` → `weapon_holder.equip(data)`

**Spielbar-Check:** Play → `attack` löst sichtbaren Swing aus. Noch kein Gegner zum Treffen — zum Testen: temporäre Dummy-Node mit HealthComponent + Hitbox in die Map, Schaden erscheint in Konsole.

---

## Phase 7 — Erster Gegner (Goblin)

**Ziel:** Eine `BaseEnemy.tscn`, parametrisiert via `EnemyData`. Läuft auf den Helden zu, greift an, stirbt.
_Bezug: A§8, G§9._

- [x] `data/factions/goblins.tres` (FactionData)
- [x] `data/enemies/goblin_basic.tres` (EnemyData) — HP 30, Speed 50, Contact-Damage 10, Gold-Drop (1,3), Targeting=closest-hero, Movement=straight-line
- [x] `scenes/enemies/BaseEnemy.tscn` — `CharacterBody2D` + Sprite + HealthComponent + HitboxComponent + HurtboxComponent + EnemyMovementComponent + LootComponent
- [x] `scripts/state_machines/enemy/` → States `SEEKING`, `ATTACKING`, `DYING`
- [x] `enemy.gd`: `configure(data: EnemyData)` überträgt Werte auf Components beim Spawn
- [x] Temporär: Debug-Key spawned einen Goblin an Maus-Position (wird in Phase 11 ersetzt)

**Spielbar-Check:** Play → Goblin läuft auf Held zu. Schwert tötet ihn. Held wird bei Kontakt verletzt. Gold-Drop noch ohne Pickup (nur Konsole).

---

## Phase 8 — Haus

**Ziel:** Zentrales Gebäude mit HP, Gegner priorisieren es, wenn näher.
_Bezug: A§9, G§5._

- [x] `scenes/house/House.tscn` — `StaticBody2D` + Sprite (drei Damage-Stufen optional, erstmal eine) + HealthComponent + HurtboxComponent
- [x] Targeting für Enemies erweitern: „näher von Held und Haus" (neue Strategy `target_closest_priority`)
- [x] House-Script: `died` → `EventBus.house_destroyed`
- [x] Haus zentral in GameWorld platzieren

**Spielbar-Check:** Goblin läuft aufs Haus zu, wenn Held weiter weg ist. Haus verliert HP, zerstört sich, Konsole: „house_destroyed".

---

## Phase 9 — Bau-Slots & SlotManager

**Ziel:** 6 feste Slots um das Haus, je nach State highlightet, klickbar im Tag-Modus.
_Bezug: A§9, G§6._

- [x] `scenes/world/BuildSlot.tscn` — Area2D + Sprite (leer/belegt) + Highlight-Sprite + Script `build_slot.gd`
- [x] `build_slot.gd`: `state: EMPTY|OCCUPIED`, `current_tower`, `place(tower_data, level=1)`, `remove()`, `upgrade()`
- [x] 6 Slot-Instanzen um das Haus herum platzieren (Hexagonal-Pattern, Abstand ~3 Tiles)
- [x] `scripts/systems/slot_manager.gd` (Node in GameWorld) — hält Array aller Slots, Signal `slot_clicked`
- [x] Highlight sichtbar nur während `phase == DAY`

**Spielbar-Check:** Am Tag sind Slot-Outlines sichtbar. Interaktion mit `E` auf einem leeren Slot loggt „slot X selected". Phase-Switch noch nicht da — temporär `phase=DAY` hartkodieren.

---

## Phase 10 — Erster Turm (Bogenturm)

**Ziel:** Turm auf Slot platzieren (per Debug-Button), schießt automatisch auf nächsten Gegner.
_Bezug: A§10._

- [x] `data/towers/arrow_tower.tres` (TowerData) — Cost 50, 2 Levels
- [x] `scenes/towers/BaseTower.tscn` — Node2D + Sprite + RangeArea (Area2D+CollisionShape) + TargetingComponent + WeaponComponent + UpgradeComponent
- [x] `scenes/projectiles/BaseProjectile.tscn` — Area2D + Sprite + `projectile_behavior.gd` (Linear), kollidiert mit Enemy-Hurtbox
- [x] TargetingComponent nutzt `TargetClosest`-Strategy, Kandidaten = Enemies in RangeArea
- [x] WeaponComponent: Cooldown-Timer, bei Fire → `BaseProjectile` instanziieren
- [x] Object-Pool für Projektile (A§8 Hinweis: ab POC) — einfaches Pool-Script in `scripts/systems/pool.gd`
- [x] Debug-Button: platziert Bogenturm auf ausgewähltem Slot

**Spielbar-Check:** Interaktion mit leerem Slot platziert testweise den Bogenturm. Turm auf Slot → schießt auf nahe Goblins, trifft, tötet. Turm-Range-Kreis sichtbar (Debug-Draw ok).

---

## Phase 11 — WaveDirector & Nacht 1

**Ziel:** Strukturierter Gegner-Spawn via NightPlan, nicht mehr Debug-Spawn.
_Bezug: A§12, G§3, G§9._

- [x] `data/waves/wave_north_goblins_10.tres` (WavePattern) — aktuell 2 Goblins aus Nord-Spawnzone, 0.5s Intervall
- [x] `data/waves/night_1.tres` (NightPlan) — Fraktion=goblins, 3 ScheduledWaves (N, O, W), kein Boss, kein Modifier
- [x] 4 Spawn-Zone-Marker in GameWorld (N/O/S/W)
- [x] `scripts/systems/wave_director.gd` (Node in GameWorld) — lauscht auf `night_started`, arbeitet `waves` ab, emittiert `night_ended` wenn alle Gegner weg
- [x] Object-Pool auch für Enemies (BaseEnemy-Pool, `acquire(data, pos)`, `release()`)
- [x] Debug-Key `N` → `EventBus.night_started.emit(1, night_1)`

**Spielbar-Check:** Taste N → Goblins spawnen gestaffelt aus drei Richtungen. Wenn alle tot, Konsole: „night_ended victory".

---

## Phase 12 — Day/Night-State-Machine

**Ziel:** Sauberer Flow DAY ⇄ NIGHT via Controller, nicht mehr Debug-Keys.
_Bezug: A§13._

- [x] `scripts/systems/day_night_controller.gd` (Node in GameWorld), nutzt generische StateMachine aus Phase 3
- [x] States: `DayState`, `NightState`, `GameOverState`
- [x] `DayState.enter`: Slot-Highlights an, ShopScreen öffnen (Stub reicht erstmal), „Start Night"-Button aktiv
- [x] `NightState.enter`: Slot-Highlights aus, WaveDirector startet mit aktuellem NightPlan
- [x] Transitions: Button → night_started ; WaveDirector.night_ended → day_started (mit GameState.current_night++) ; hero_died / house_destroyed → GameOverState

**Spielbar-Check:** Spielstart → DAY, Button „Start Night" sichtbar. Klick → Nacht läuft. Alle Gegner tot → zurück in DAY, Night-Counter auf 2.

---

## Phase 13 — HUD, Gold-Drops & Pickup

**Ziel:** Spieler sieht Hero-HP, House-HP, Gold, Nacht-Counter. Gold-Drops sind echt einsammelbar.
_Bezug: A§15, G§8._

- [x] `scenes/pickups/GoldPickup.tscn` — Area2D + Sprite, Gruppe „pickup", `value: int`-Export
- [x] LootComponent spawnt GoldPickups aus `EnemyData.gold_drop`
- [x] PickupMagnetComponent des Helden zieht Pickups bei Nähe an, bei Kontakt → `Economy.add(value, self)`
- [x] `scenes/ui/HUD.tscn` — CanvasLayer mit Hero-HP-Bar, House-HP-Bar, Gold-Label, Night-Label
- [x] HUD hört auf EventBus-Signals und auf HealthComponent-Signals der zwei Entitäten

**Spielbar-Check:** Gegner töten → Gold-Münzen fallen → Held sammelt ein → HUD-Zahl steigt. HP-Bars reagieren korrekt auf Schaden.

---

## Phase 14 — Shop (minimal)

**Ziel:** Am Tag Shop offen: 1 Turm-Angebot, Reroll. Shop besitzt Input; Kauf schließt Shop → Build-Ghost → Slot-Platzierung per Interaktion.
_Bezug: A§14, G§8._

- [x] `data/shop_pools/default_pool.tres` (ShopPool) — enthält `arrow_tower` mit Gewicht 1
- [x] `scripts/systems/shop_service.gd` (Node in GameWorld) — `roll()`, `purchase(offer_index)`, `reroll(cost)`
- [x] `scenes/ui/ShopScreen.tscn` — 2 Offer-Buttons + Reroll-Button, zeigt Gold
- [x] Purchase → Shop schließt → `tower_placement_started` (Event) → GameWorld aktiviert Build-Ghost → leeren Slot betreten + `E` → `SlotManager.place()` → Economy zieht ab
- [x] Reroll kostet 5 Gold, neues `ShopService.roll()`
- [x] Während Shop/Placement ist `Start Night` blockiert; Hero bewegt sich nur im Placement-Modus

**Spielbar-Check:** Tag startet mit z. B. 50 Gold → Shop-Angebot zeigt Bogenturm → Kauf per `E` → Shop schließt → Ghost schwebt über Hero → leeren Slot betreten + `E` platziert Turm → Gold -50 → Nachtstart ist wieder möglich. Nacht startet mit Turm, der aktiv feuert.

---

## Phase 15 — Zweiter Turm (Frost-Totem) + Upgrade-Pfad

**Ziel:** Zweiter Turm-Typ beweist, dass die Architektur ohne Code-Änderungen skaliert. Upgrade-Logik zentralisiert.
_Bezug: A§10, A§11, G§7._

- [x] `data/towers/frost_totem.tres` — CC-Turm, kein Damage, RangeArea slowt Enemies (neue Component `AuraComponent` oder `SlowField`)
- [x] `AuraComponent`: Enemy-Movement-Modifier on-enter / on-exit
- [x] Arrow-Tower Level 2 in `arrow_tower.tres` definieren (mehr Damage, mehr Range)
- [x] `scripts/systems/upgrade_service.gd` (Node in GameWorld) — `upgrade_tower(slot)` ist _der einzige_ Weg Upgrades anzuwenden
- [x] Shop-Pool erweitert: Bogenturm, Frost-Totem, „Upgrade Bogenturm"-Option (nur wenn mindestens einer gebaut)

**Spielbar-Check:** Frost-Totem gebaut → Gegner in Radius sichtbar langsamer (Speed-Multiplier). Bogenturm-Upgrade via Shop → Turm-Sprite/Stats ändern sich.

---

## Phase 16 — Zweite Gegner-Variante (Elite-Goblin)

**Ziel:** Zweite Variante beweist Data-driven-Ansatz.
_Bezug: A§5.3, G§9._

- [x] `data/enemies/goblin_elite.tres` — HP 120, Damage 25, Gold-Drop (5,10), größerer Sprite-Scale
- [x] Neue WavePattern `wave_elites_2.tres` — 2 Elite-Goblins
- [x] Keine Code-Änderung in `BaseEnemy` nötig — `EnemyData.sprite_scale` ergänzt, damit Varianten weiter über dieselbe Scene laufen

**Spielbar-Check:** [x] Debug-Spawn eines Elite-Goblins → sichtbar größer, deutlich mehr HP, mehr Gold.

---

## Phase 17 — Nacht 2 + Modifier-Hook

**Ziel:** Zweite Nacht nutzt Elite + ersten Modifier. Beweist Wiederholbarkeit.
_Bezug: A§12, G§9._

- [x] `data/modifiers/blood_moon.tres` (NightModifierData) — +50% HP, ×2 Gold-Drop
- [x] `night_modifier_data.gd` bekommt `apply_to_enemy(data: EnemyData) -> EnemyData` (oder applied-per-spawn-hook)
- [x] `data/waves/night_2.tres` — 4 ScheduledWaves (mehr Goblins + 2 Elite-Waves), Modifier=blood_moon
- [x] WaveDirector wendet Modifier beim Spawn an
- [x] `SeasonPlan` rudimentär: nach night_ended von Nacht 1 → Nacht 2 laden; nach Nacht 2 → Victory

**Spielbar-Check:** [x] Zwei Nächte spielbar in Folge, Nacht 2 fühlbar härter, mehr Gold-Drop.

---

## Phase 18 — Game-Over / Victory

**Ziel:** Klarer End-Zustand sichtbar.
_Bezug: A§13, G§3._

- [x] `scenes/ui/GameOverScreen.tscn` — Grund anzeigen („Held gefallen" / „Haus zerstört"), Button „Neustart"
- [x] `scenes/ui/VictoryScreen.tscn` — Button „Neu"
- [x] `SceneRouter.goto("game")` startet Run frisch (Economy reset, GameState reset)

**Spielbar-Check:** [x] Held auf 0 HP → Game Over, Neustart funktioniert. Zwei Nächte überlebt → Victory Screen.

---

## Phase 19 — Polish-Pass

**Ziel:** Das was den POC *fühlen* lässt wie ein Spiel — nicht nur funktionieren.
_Bezug: G§2, G§11._

- [x] Damage Numbers bei Treffern (kleiner flying text, 0.4s)
- [x] Kurze Hit-Freeze (0.05s) bei Held-Treffer auf Gegner
- [x] Knockback korrekt hookupen (nutzt bereits `WeaponData.knockback`)
- [x] Screenshake bei Haus-Treffer
- [x] SFX-Hooks (Sword-Swing, Enemy-Death, Gold-Pickup) via AudioManager, Placeholder-Sounds reichen
- [x] Opening-Fade-In mit GDD-Zitat (G§11) beim ersten Run-Start

**Spielbar-Check:** [x] POC fühlt sich wie ein spielbares Mini-Spiel an, nicht wie eine Tech-Demo.

---

## Danach (außerhalb POC-Scope)

Aus `architecture.md` §17 als „Out-of-Scope, aber Architektur muss passen":

- Bogen / Magie / Schild — Inhalte, kein Code
- Weitere Fraktionen (Untote, Flyer) — Inhalte + ggf. neue Movement-Strategy (Flyer)
- Held-Level-Ups mit Pool — UpgradeService erweitern
- Sekundär-Items — Hero-Slot-System aktivieren
- Save/Load — GameState + SlotManager + Hero serialisierbar machen
- Meta-Unlocks zwischen Saisons

Diese kommen **nach** spielbarem Vertical Slice, nicht parallel.
