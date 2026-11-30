<div align="center">

<img src="docs/brand/spartan-gaming-logo.png" alt="Spartan Gaming" width="140">

# GameTools

**A batteries-included Kotlin engine layer for 2D multiplayer games — game objects, stats, spatial indexing, and UDP networking, out of the box.**

[![CI](https://github.com/SpartanLabsGaming/MyGameTools/actions/workflows/ci.yml/badge.svg)](https://github.com/SpartanLabsGaming/MyGameTools/actions/workflows/ci.yml)
[![Maven Central](https://img.shields.io/maven-central/v/io.github.spartanlabsgaming/gametools?label=Maven%20Central&color=a3182a)](https://central.sonatype.com/artifact/io.github.spartanlabsgaming/gametools)
[![Kotlin](https://img.shields.io/badge/Kotlin-2.2.0-7F52FF?logo=kotlin&logoColor=white)](https://kotlinlang.org)
[![License](https://img.shields.io/badge/License-Apache%202.0-brightgreen.svg)](http://www.apache.org/licenses/LICENSE-2.0.txt)
[![Docs](https://img.shields.io/badge/docs-Dokka-b87333)](https://spartanlabsgaming.github.io/MyGameTools/api/)
[![Website](https://img.shields.io/badge/website-GitHub%20Pages-a3182a)](https://spartanlabsgaming.github.io/MyGameTools/)

</div>

---

## 📖 Overview

**GameTools** is a Kotlin/JVM library that supplies the reusable plumbing every simple 2D game engine needs so you can spend your time on gameplay instead of infrastructure. It is published to Maven Central as three coordinates — the **`gametools`** umbrella (everything, one dependency line), **`gametools-core`** (the object model, stats, spatial index, event bus and deterministic simulation — no networking), and **`gametools-net`** (the UDP `GameServer`, which depends on `gametools-core`):

- A **game-object hierarchy** — position, rendering, movement, combat, and ownership — built as small, composable layers rather than one giant class.
- A **stat system** (`ModularStat` / `CombinedStat` / `StatMod`) for buffs, debuffs, and resource bars (health, mana, stamina...) with proper additive/multiplicative stacking.
- A **quadtree spatial index** for fast proximity queries, used internally for collision and homing behavior.
- A **UDP `GameServer`** built on top of Spartan Laboratories' `WebTools`, handling client handshakes, a single shared multiplexed socket, input decoding, and JSON world-state broadcast.
- **Serializable snapshots** for every drawable object, ready to send over the wire as JSON.

It's the framework that powers Spartan Laboratories' own game projects, extracted so it can be reused (and improved) independently.

---

## 🧱 Architecture

```mermaid
classDiagram
    class GameObject {
        +Point location
        +Boolean active
        +tick()
        #onUpdate()
    }
    class VisibleObject {
        +Square area
        +Color color
        +String texture
        +Double angle
        +List~VisibleObject~ subObjects
        +collidesWith(other) Boolean
    }
    class Actor {
        +Movement movement
        +Point destination
        +Double speed
        +Boolean hasSettled
    }
    class Alive {
        +CombinedStat health
        +ModularStat damage
        +ModularStat attackSpeed
        +ModularStat evasion
        +Player owner
        +Faction faction
    }
    class Projectile {
        +Double damage
        #dealDamageTo(target)
    }
    class HomingProjectile
    class DirectionalProjectile
    class Player {
        +String name
        +List~Alive~ ownedAlives
        +own(alive)
        +disown(alive)
    }
    class World {
        +List~GameObject~ gameObjects
        +SpatialIndex spatialIndex
        +tick()
        +systemOf(role)
    }
    class WorldSystem {
        <<interface>>
        +World world
        +onInstalled()
        +onUninstalled()
        +step()
        +CoreSystemSlot coreSlot
        +KClass uniqueRole
    }
    class AbstractWorldSystem {
        <<abstract>>
        +World world
    }
    class Space {
        <<interface>>
        +Square bounds
        +contains(point) Boolean
        +isWalkable(point) Boolean
    }
    class TiledMap
    class SpatialIndex~E~ {
        +insert(x, y, element)
        +move(fromX, fromY, toX, toY, element)
        +queryBox(...)
        +queryRadius(...)
        +clear()
    }
    class Quadtree~N,E~ {
        +insert(x, y, element)
        +query(...)
        +clear()
    }
    class GameServer {
        +Int maxConnections
        +broadcast(snapshot)
        +onPlayerInput
        +onPlayerMessage
    }

    GameObject <|-- VisibleObject
    VisibleObject <|-- Actor
    Actor <|-- Alive
    Actor <|-- Projectile
    Projectile <|-- HomingProjectile
    Projectile <|-- DirectionalProjectile
    World "1" o-- "*" GameObject
    World "1" *-- "1" SpatialIndex
    World "1" o-- "0..1" Space
    World "1" o-- "*" WorldSystem
    AbstractWorldSystem ..|> WorldSystem
    WorldSystem "*" --> "1" World : serves exactly one
    TiledMap ..|> Space
    Quadtree ..|> SpatialIndex : (via QuadtreeSpatialIndex)
    Player "1" o-- "*" Alive
    GameServer ..> VisibleObject : broadcasts snapshots of
```

**Layering, top to bottom:**

| Layer | Type | Responsibility |
|---|---|---|
| `GameObject` | abstract | Position + active flag + the `tick()` lifecycle hook every entity shares |
| `VisibleObject` | open | Adds rendering: area, color, texture, angle, and nested `subObjects` (health bars, nameplates) |
| `Actor` | open | Adds movement via a pluggable `Movement` strategy (`Targeting`, `Persistent`, fixed-angle, homing) |
| `Alive` | open | Adds combat: health, damage, attack timing/range/speed, evasion, faction, and `Player` ownership |
| `Projectile` / `HomingProjectile` / `DirectionalProjectile` | open/final | Travel-and-hit entities: home in on one target, or pierce in a straight line |
| `Player` | final | Owns a roster of `Alive` actors and tracks which are still living |
| `World` | final | Owns every `GameObject`, reconciles its pluggable `spatialIndex` and rebuilds the `EntityId` index each frame, drives the tick loop, publishes lifecycle/combat `GameEvent`s on its `EventBus`, hosts opt-in installed `WorldSystem`s — each bound to it for life — and finds one by role with `systemOf` (Experimental) |
| `EventBus` | final | Synchronous, single-threaded `GameEvent` publish/subscribe, delivered in order with per-listener fault isolation |
| `SimulationLoop` | final | Opt-in fixed-timestep driver for a `World` — a daemon thread calling `tick()` at a live-tunable rate; nothing depends on it |
| `WorldSystem` | interface | Opt-in, per-frame or event-driven add-on behaviour for a `World` (Experimental): a system serves exactly one `World` (`system.world`); `World.installSystem` binds it and calls `onInstalled()`, a driver calls `World.stepSystems` (`step()`), `uninstallSystem` calls `onUninstalled()`; it may declare a `uniqueRole` so `World` rejects a second system holding it; built-in systems claim a library-reserved `CoreSystemSlot` and step first, everything else steps after them in install order |
| `AbstractWorldSystem` | abstract | The ready-made base class that holds a `WorldSystem`'s `World` binding and fails clearly if `world` is read before install (Experimental) |
| `SpatialIndex<E>` | interface | Broad-phase index over positioned elements, maintained incrementally as elements move, join, or leave |
| `Quadtree<N, E>` | generic | Point-region spatial index for fast broad-phase proximity queries |
| `UniformGrid<E>` | generic | `SpatialIndex` backed by a uniform grid of fixed-size cells — `O(1)` amortised update, suited to a roughly uniform-density field |
| `QuadtreeSpatialIndex<E>` | generic | `SpatialIndex` wrapping a `Quadtree` — `World`'s default, reproducing its exact query semantics |
| `GameServer` | final | UDP transport: handshakes, a single shared multiplexed socket, input decoding, JSON broadcast |

### Modules

The library is split across published Maven coordinates. Depend on the umbrella for
everything, or on `gametools-core` alone when you don't need the server.

| Module | Coordinate | Contains | Depends on |
|---|---|---|---|
| **core** | `io.github.spartanlabsgaming:gametools-core` | `com.spartanlabs.gaming.{gameobjects,spatial,event,simulation,annotation}.*` — the object hierarchy, stats & buffs, `SpatialIndex`, `Quadtree`, `UniformGrid`, `QuadtreeSpatialIndex`, `Space`, `EntityId`, `World`, `WorldSystem` and `AbstractWorldSystem` (both Experimental), `MissingWorldSystemException` (Experimental), `EventBus`, `SimulationLoop`, and the `@SupportedExtension` / `@ExperimentalGameToolsApi` API-stability markers — plus `com.spartanlabs.geometry.serializations.*` (the `@Serializable` geometry DTOs) | — |
| **net** | `io.github.spartanlabsgaming:gametools-net` | `com.spartanlabs.gaming.networking.*` — `GameServer`, the `MouseAction` wire type, and the `.command.*` typed `ClientCommand` protocol | `gametools-core` |
| **world** | `io.github.spartanlabsgaming:gametools-world` | Phase 1 in progress (issues [#46](https://github.com/SpartanLabsGaming/MyGameTools/issues/46)–[#50](https://github.com/SpartanLabsGaming/MyGameTools/issues/50)) — `com.spartanlabs.gaming.world.map.*`: `TiledMap` (the `Space` implementation), `TerrainLayer`/`TerrainType`, `TileIndex`, `StaticGeometry`, `SpawnPoint`, `MissingSpawnPointException` and `OutOfGridException` (the failures its keyed lookups return), and the `MapDefinition`/`MapLoader` JSON file format (#46, #77); `com.spartanlabs.gaming.world.zone.*`: `Zone`, `ZoneGrid`, `UnzonedPointException` (the failure of an unclamped `zoneAt`), `ZoneIndex` (the zone `WorldSystem`, Experimental), `UnzonedEntityException` (Experimental), `EntityChangedZone` (#47, #77); physics and vision are still to come | `gametools-core` |
| **umbrella** | `io.github.spartanlabsgaming:gametools` | no source; re-exports every module via `api` so one dependency line pulls the whole framework, exactly as the pre-4.0.0 `GameTools` artifact did | `gametools-core`, `gametools-net`, `gametools-world` |

---

## ✨ Features

### 🕹️ Game Objects
- **Composable entity hierarchy** — `GameObject → VisibleObject → Actor → Alive`, each layer adding exactly one concern (position, rendering, movement, combat).
- **Pluggable movement strategies** via the `Movement` sealed class: chase-and-stop (`Targeting`), chase-and-keep-chasing (`Persistent`), fixed-heading travel, or homing on another object.
- **Projectiles** that either chase a single target (`HomingProjectile`) or pierce everything along a straight line for a limited lifetime (`DirectionalProjectile`).
- **Attack lifecycle** — `Alive.issueAttack(target)` starts a chase-and-swing loop; `Alive.cancelAttack()` breaks it off (keeping the current destination) so a unit can be retreated or reassigned mid-fight; and the loop ends itself, via `onAttackEnded`, the moment the target dies or leaves the world.
- **Standing orders** — `Actor.intent` tracks what a unit was told to do (`Idle` by default), alongside `movement` tracking how it is doing it. `Actor.issue(Intent)` installs a new order and always tears down the previous one first, so orders are mutually exclusive by construction; `Actor.clearIntent()` returns to `Idle`. GameTools ships `Idle`, `Move`, and (on `Alive`) `AttackIntent`; a consumer adds its own the same way it adds a `ClientCommand`. `GameEvent.IntentIssued` / `IntentCleared` report every change on the world bus.
- **Ownership model** — `Player` and `Alive.owner` are kept in sync automatically; an actor lives on at most one roster at a time.
- **Leveling** — `ExperienceReceiver.receiveExperience(experience)` accrues experience toward `nextLevelXPRequired`; `DefaultExperienceReceiver` uses `10 + level^2` and loops the deposit across as many thresholds as it crosses, so several small deposits or one large one both level up correctly. Not yet wired to `Alive`/`Player` — a standalone accrual mechanism a consumer opts into.
- **Stable entity identity** — every object a `World` owns gets an `EntityId`, assigned in acquisition order and never reused. `World.byId(id)` resolves it (and returns `null` once it is gone — exactly the signal a command handler wants), and every `DrawableSnapshot` carries that `id` so clients track objects across frames instead of by list position.
- **Typed event bus** — `World.events` publishes a `GameEvent` stream (`EntitySpawned`, `EntityRemoved`, `AttackIssued`, `AttackLanded`, `DamageDealt`, `EntityDied`, …) so networking, scoring, or AI can react to what the simulation does without being wired into the code that does it. Synchronous, in-order, single-threaded; a throwing listener is isolated.
- **Deterministic tick** — every random choice the engine makes goes through a seeded `RandomSource` (`World(seed)` / `World.rng`), so a fixed seed and a fixed input sequence reproduce the run exactly. `World.tickCount` counts frames. The seed is logged on construction; pin it to replay a failure.
- **Opt-in fixed-timestep loop** — `SimulationLoop` drives `World.tick()` on a daemon thread at a live-tunable `LoopSettings.tickRateHz`, with a bounded catch-up after a stall. Purely a convenience: nothing in the engine depends on it, `World.tick()` stays callable directly, and `SimulationLoop.advance()` lets you drive the timestep from your own loop.
- **Opt-in installed systems** (Experimental) — a `WorldSystem` adds per-frame or event-driven behaviour to a `World` without subclassing it: extend `AbstractWorldSystem` (or implement `WorldSystem` and supply `world` yourself) and override `onInstalled()` / `step()` / `onUninstalled()` as needed — no hook takes a `World`; a system reads `this.world` — then `World.installSystem(it)` and call `World.stepSystems()` once per frame from your own driver, e.g. `SimulationLoop(world, onTick = { world.stepSystems() })` — `World.tick()` never calls it. `installSystem` checks first (already installed, binding, core slot, role), then binds the system to that `World`, records it and only then calls `onInstalled()`; if that throws, the install is rolled back and the exception reaches you unchanged. A system serves exactly one `World` for life: `uninstallSystem` (which calls `onUninstalled()`) keeps the binding, so re-install it only on the same `World`; another `World` needs another instance. A system may declare a `uniqueRole`, and `World` rejects a second installed system holding the same one; `World.systemOf(role)` — or `world.systemOf<T>()` — returns the installed system that declared it as a `Result`, a failure carrying a `MissingWorldSystemException` (which names the role) if none did (unwrap a peer you cannot do without with `getOrThrow()` in `onInstalled()`, and the install is rolled back when it is missing). Built-in systems claim a library-reserved `CoreSystemSlot` (`CoreWorldSystemSlot.PHYSICS`, then `ZONE`; `gametools-world`'s `ZoneIndex` is the first shipped one, claiming `ZONE`) and always step first, in that order, whatever order they were installed in; your own systems step after them, in install order. Experimental: opt in with `@OptIn(ExperimentalGameToolsApi::class)` or the `-opt-in=com.spartanlabs.gaming.annotation.ExperimentalGameToolsApi` compiler flag — the shape may change incompatibly in a Feature release until it graduates.
- **Serializable snapshots** (`DrawableSnapshot`) for every visible object and its nested sub-objects, each tagged with its `EntityId`, ready to JSON-encode and ship to clients.

### 📊 Stat System
- `ModularStat` — a `Double` reshaped by any number of named `StatMod`s (additive or multiplicative, with configurable stacking rules), so it drops in anywhere a plain number is expected.
- `CombinedStat` — a current/max pair (health, mana, stamina) that rescales `current` proportionally whenever the modified `max` changes, so buffs to a stat's ceiling don't waste or destroy the current value.

### 🗺️ Spatial Indexing
- A generic **point-region `Quadtree<N, E>`** used as the broad phase for collision and homing lookups — rebuilt once per frame by `World.tick()` so every object's own tick sees a consistent index.

### 🗺️ Map & Space
- `com.spartanlabs.gaming.gameobjects.Space` — the bounded-playfield port a `World` optionally accepts (`World.space`, `null` by default): `bounds`, `contains(point)`, `isWalkable(point)`. Purely descriptive - `World.tick()` never consults it; a system that wants to enforce it (movement, physics, pathfinding) queries `space` itself.
- `gametools-world`'s `TiledMap` is the standard `Space` implementation: a `terrain` grid (`TerrainLayer`/`TerrainType`, walkability + a movement cost and height/vision hook for later phases), `staticGeometry` AABB obstacles (`StaticGeometry`, over GeneralTools' `CenteredBox`), and named `SpawnPoint`s (`tileAt`, `terrainAt`, `spawnPoint(name)`, `addSpawnPoint`; `terrainAt(point)` and `spawnPoint(name)` return a `Result` — a failure carrying `OutOfGridException` for a point off the grid, or `MissingSpawnPointException` for an unknown name). The engine's world space is **y-down** throughout: the origin `(0, 0)` is a map's top-left corner and `y` grows downward.
- `MapDefinition` is a pure, `@Serializable` JSON payload (flat, row-major tiles - the same shape as Tiled's own TMX layer format); `MapLoader.fromJson` / `fromDefinition` build a `TiledMap` from it, returning `Result` for malformed or structurally invalid input. `MapLoader` does no file IO - a caller reads the file/asset and hands the text (or a decoded `MapDefinition`) to it.
- `com.spartanlabs.gaming.world.zone` partitions any `Space` into a static, uniform grid of named `Zone`s (`ZoneGrid(space, columns, rows)`, `zoneAt(point, clamped)` — with `clamped = false`, a point outside the grid is a failure carrying `UnzonedPointException`). `ZoneIndex(grid)` (Experimental) is the zone system: install it on the `World` with `installSystem` and it tracks which zone each `World`-owned object falls in from the tier-1 `ZONE` slot on every `stepSystems()` call (after any physics system), publishing `EntityChangedZone` on `World.events` for every entering, crossing, or leaving transition; installing publishes nothing, and there is no separate refresh call. Read it on the index you installed — `zoneOf(entityId)` returns a `Result<Zone>`, a failure carrying `UnzonedEntityException` when the entity is in no zone, and `entitiesIn(zone)` a `Set`, empty when nobody is there — or, from code that holds only the `World`, get the index with `world.systemOf<ZoneIndex>()` (or `world.systemOf(ZoneIndex::class)`) — a `Result` that is a failure if none is installed. One `ZoneIndex` per `World`, for life (another `World` needs another `ZoneIndex`; one `ZoneGrid` can back both). Using `ZoneIndex`, including its reads, needs the same opt-in as the installed systems above. This is the seam Phase 3 interest filtering and Phase 5 zone save/load build on.

### 🌐 Networking
- `GameServer`, built on Spartan Laboratories' `WebTools` `MultiConnectionUDPServer`: handles the `Iam <name>` handshake, replies with the bare token `REGISTERED`, and multiplexes every player's traffic - application data, broadcasts, and keepalives - over one shared socket (NAT-traversable end to end as of WebTools 2.0.0c), decodes `INPUT` datagrams into structured `MouseAction` events and `COMMAND` datagrams into typed `ClientCommand`s, routes everything else to your own callback, and enforces a configurable max player count. Callers are responsible for sending a bare `KA` token on that same socket roughly every 20s to keep their NAT mapping warm.
- **Typed command protocol** (`com.spartanlabs.gaming.networking.command`) — the client→server direction is library-owned, the way `DrawableSnapshot` owns server→client. `ClientCommand` is an open, `@Serializable` marker interface; GameTools ships six standard commands wired to mechanisms that already exist on `Actor` / `Alive` — `MoveTo`, `MoveDir`, `Follow`, `Stop`, `Attack`, `StopAttack` — all addressing objects by `EntityId`. `ClientCommandCodec` carries them over a `COMMAND <json>` envelope; `ClientCommand.applyTo(World)` resolves the ids and issues the `Intent` the command names (leaving authorization to you) — since issuing an intent always clears whatever was previously active, a movement command calling off an actor's pending attack falls out of that generally, rather than being a special case. A game registers its own commands in a `SerializersModule` handed to the codec.
- `MouseAction` — a serializable, typed representation of mouse `MOVE` / `PRESS` / `RELEASE` events in window pixel coordinates.

### 🧮 Geometry Serialization
- Drop-in `@Serializable` snapshot types (`PointSnapshot`, `DimensionsSnapshot`, `TwoDoublesSnapshot`) for encoding geometry values to JSON alongside game state.

---

## 📦 Installation

GameTools is published to **Maven Central** as three coordinates. Most projects want the
**`gametools`** umbrella — one line, the whole framework. Take **`gametools-core`** instead
if you only need the simulation side and not the UDP server; add **`gametools-net`** on top
if you later do.

**Gradle (Kotlin DSL)**
```kotlin
dependencies {
    implementation("io.github.spartanlabsgaming:gametools:5.1.0")          // everything
    // — or, à la carte —
    // implementation("io.github.spartanlabsgaming:gametools-core:5.1.0")  // no networking
    // implementation("io.github.spartanlabsgaming:gametools-net:5.1.0")   // GameServer (pulls in -core)
}
```

**Gradle (Groovy DSL)**
```groovy
dependencies {
    implementation 'io.github.spartanlabsgaming:gametools:5.1.0'
}
```

**Maven**
```xml
<dependency>
    <groupId>io.github.spartanlabsgaming</groupId>
    <artifactId>gametools</artifactId>
    <version>5.1.0</version>
</dependency>
```

> **Sources & docs.** The `gametools` umbrella's `-sources.jar` and `-javadoc.jar` bundle the
> Kotlin sources and combined Dokka API docs of *both* `gametools-core` and `gametools-net`,
> so IDE "Go to declaration" and quick-doc resolve through the single umbrella coordinate.
> (Releases before this one shipped empty sources/javadoc jars — see
> [#40](https://github.com/SpartanLabsGaming/MyGameTools/issues/40).)

> **Upgrading from `3.x`?** The single `io.github.spartanlabsgaming:GameTools` artifact is
> replaced by `io.github.spartanlabsgaming:gametools` (note the lowercase id) as of `4.0.0`.
> Swap the one dependency line; the umbrella's transitive contents are unchanged, so no
> imports move. See [CHANGELOG.md](CHANGELOG.md).
>
> GameTools transitively brings in Spartan Laboratories' [`WebTools`](https://github.com/SpartanLaboratories) (networking) and [`GeneralTools`](https://github.com/SpartanLaboratories) (shared utilities like `Color`), plus `kotlinx-serialization-json` and the `slf4j-api` logging facade — bring your own slf4j implementation (Logback, etc.) to see log output.

---

## 🚀 Quick Start

```kotlin
import com.spartanlabs.gaming.gameobjects.*
import com.spartanlabs.geometry.Point
import com.spartanlabs.geometry.Dimensions

// 1. Set up a world and a player
val world = World()
val player = Player("Spartak")

// 2. Spawn a unit
val hero = Alive(
    location = Point(x = 100.0, y = 100.0),
    dimensions = Dimensions(width = 40.0, height = 40.0),
    maxHealth = 250.0
)
player.own(hero)
world.gameObjects += hero

// 3. Buff a stat
hero.damage.applyMod(StatMod(name = "sword-of-power", value = 0.25, type = StatMod.Type.MULTIPLICATIVE))

// 4. Send it somewhere
hero.destination = Point(x = 400.0, y = 250.0)

// 5. Advance the simulation — call this once per frame
world.tick()
```

### Standing up a server

```kotlin
import com.spartanlabs.gaming.networking.GameServer
import com.spartanlabs.gaming.networking.command.ClientCommandCodec
import com.spartanlabs.gaming.networking.command.applyTo

val commands = ClientCommandCodec()   // + a SerializersModule for your own ClientCommand types

val server = GameServer(
    maxConnections = 8,
    onPlayerInput = { playerName, input ->
        println("$playerName -> $input")
    },
    onPlayerMessage = { playerName, message ->
        println("$playerName says: $message")
    },
    commandCodec = commands,
    onCommand = { playerName, command ->
        // authorize first — applyTo() does not — then run the mechanism the command names
        if (playerOwns(playerName, command)) command.applyTo(world)
    }
)

// Broadcast the current world state to every connected client, once per tick
// server.broadcast(DrawableSnapshot.from(someVisibleObject))
```

---

## 🧪 Testing

Tests are organized into **named test sets** under `com.spartanlabs.gaming.testing.<set>`, each independently runnable so CI can gate them separately. Every module carries its own test tree, one package per set; each Gradle task below fans out across all modules:

| Gradle task | Set | Scope |
|---|---|---|
| `componentTest` | component | Isolated component / business-logic tests |
| `integrationTest` | integration | Integration & external-interface tests (binds real UDP ports) |
| `deterministicTest` | deterministic | Pure-logic input/output and law-based tests |
| `e2eTest` | e2e | Full client↔server round-trip tests (binds real UDP ports) |
| `nonfunctionalTest` | nonfunctional | Scalability & robustness tests (binds real UDP ports) |

```bash
./gradlew test              # run everything
./gradlew componentTest     # just the fast, isolated tests
./gradlew integrationTest   # networking integration tests
```

Because a `GameServer` binds a fixed common UDP port, any test task that starts one acquires a shared, single-permit Gradle build service so port-binding tasks never run concurrently.

The `build-logic` convention plugins carry their own integration check that drives
the real Gradle build through Gradle TestKit, verifying the `gametools` umbrella's
`-sources.jar` / `-javadoc.jar` aggregate both modules. It is an included build, so the
`:build-logic:` prefix is required and it is not part of `./gradlew build`:

    ./gradlew :build-logic:integrationTest

---

## 🛠️ Building & Documentation

```bash
./gradlew build     # compile + test
./gradlew dokkaGeneratePublicationHtml   # generate API docs (Dokka)
```

API documentation is generated with [Dokka](https://kotlinlang.org/docs/dokka-introduction.html) and published as the Javadoc artifact alongside each Maven Central release.

- **State boards:** [`docs/dashboards/`](docs/dashboards/) — what each system is and does, as built; start at the [repository state board](docs/dashboards/index.html).
- **Plans:** [`docs/plans/`](docs/plans/) — the planning documents of each issue, one folder per issue.

### Project website

The landing page and the browsable API reference live at
**<https://spartanlabsgaming.github.io/MyGameTools/>** — `/` is the site, `/api/` is the full
Dokka publication for every module. The page source is [`website/`](website/) (plain HTML/CSS/JS,
no site generator); [`.github/workflows/pages.yml`](.github/workflows/pages.yml) regenerates the
Dokka docs and redeploys both on every push to `master`. See [`website/README.md`](website/README.md)
for how to preview it locally.

---

## 📚 Tech Stack

| | |
|---|---|
| **Language** | Kotlin 2.2.0 (JVM) |
| **Serialization** | kotlinx.serialization (JSON) |
| **Logging** | slf4j API (bring your own binding) |
| **Testing** | JUnit 5 |
| **Docs** | Dokka |
| **Build** | Gradle multi-module — `gametools-core`, `gametools-net`, `gametools` umbrella; shared config in `build-logic/` convention plugins |
| **Publishing** | Vanniktech Maven Publish → Maven Central (three coordinates) |
| **Dependencies** | [WebTools](https://github.com/SpartanLaboratories) · [GeneralTools](https://github.com/SpartanLaboratories) |

---

## 🤝 Contributing

Development workflow, branching model, commit conventions, and the release process are in
[CONTRIBUTING.md](CONTRIBUTING.md). Release history is in [CHANGELOG.md](CHANGELOG.md).

---

## 📄 License

Licensed under the **Apache License, Version 2.0**. See [LICENSE](LICENSE) for details.

---

## 👤 Author

Built by **[Spartak Singh](https://github.com/SpaSinghOut)** under [Spartan Laboratories](https://github.com/SpartanLaboratories).

<p align="center">
  <a href="https://github.com/SpartanLaboratories"><img src="docs/brand/spartan-laboratories-logo.png" alt="Spartan Laboratories" width="56"></a><br>
  <sub>Spartan Gaming is a Spartan Laboratories company</sub>
</p>
