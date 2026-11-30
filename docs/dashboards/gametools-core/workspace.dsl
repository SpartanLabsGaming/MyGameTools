// gametools-core — C4 model as code (Structurizr DSL).
// Source of truth for the structure shown on docs/dashboards/gametools-core/. The board's C4 tab is rendered from this file.
// As-is at MyGameTools master 25959c5 (2026-11-23), gametools-core 5.1.0. Code is authoritative on any conflict.
workspace "MyGameTools" "GameTools, a Kotlin/JVM engine layer for 2D multiplayer games, published to Maven Central from one Gradle build." {

    !identifiers hierarchical

    model {
        dev          = person "Game developer" "Builds a game server or game on the library: subclasses the object hierarchy, owns and ticks a World, subscribes to its events."
        generaltools = softwareSystem "GeneralTools" "Spartan Laboratories' shared utilities: the Point, Square, Dimensions and Color types the object model is built on; every module's api dependency at 2.2.0." "External"

        gametools = softwareSystem "MyGameTools" "The GameTools modules, published under io.github.spartanlabsgaming, and the build that makes them." {
            core = container "gametools-core" "The engine's object model and simulation: game objects with stats and buffs, a World that owns, numbers and ticks them in a seeded order, a typed event bus, pluggable spatial indexes, an opt-in loop and an opt-in system registry." "Kotlin/JVM library · 5.1.0" {

                // ---- public surface ----
                worldtype   = component "World" "Owns every GameObject; numbers it with an EntityId; reconciles its spatial index, rebuilds its id index and ticks every object in a fixed order; publishes on its EventBus; hosts installed WorldSystems." "final class" "Public"
                systems     = component "WorldSystem seam" "WorldSystem and AbstractWorldSystem: opt-in per-frame or event-driven behaviour bound to one World for life; CoreSystemSlot and CoreWorldSystemSlot (PHYSICS, ZONE); MissingWorldSystemException. Experimental." "interface · abstract class · sealed slot" "Public"
                events      = component "EventBus" "Synchronous, single-threaded publish and subscribe for GameEvents, in subscription order; a re-entrant publish is queued; a throwing listener is logged." "final class · open GameEvent interface" "Public"
                loop        = component "SimulationLoop" "Opt-in fixed-timestep driver: one daemon thread calling World.tick() at LoopSettings.tickRateHz with a bounded catch-up; advance() for a caller's own loop." "final class" "Public"
                rng         = component "RandomSource" "The seeded source of every random choice the engine makes; SeededRandom over kotlin.random.Random." "interface · final class" "Public"
                spatial     = component "Spatial indexes" "SpatialIndex, maintained incrementally; QuadtreeSpatialIndex (World's default) over the point-region Quadtree; UniformGrid of fixed cells." "interface · 3 final classes" "Public"
                space       = component "Space" "The bounded-playfield port a World optionally holds: bounds, contains, isWalkable. World.tick() never consults it." "interface" "Public"
                objects     = component "Game-object hierarchy" "GameObject, VisibleObject, Actor and Alive: position, drawing, movement and combat, each layer adding one concern; AttackIntent." "abstract and open classes" "Public"
                projectiles = component "Projectiles" "Projectile, HomingProjectile and DirectionalProjectile: Actors that travel and damage an Alive on contact, using a spatial index as their broad phase." "abstract and final classes" "Public"
                orders      = component "Movement and Intent" "Movement, the sealed set of movement strategies; Intent, a unit's standing order, with Idle and Move." "sealed class · abstract class" "Public"
                stats       = component "Stats" "ModularStat, CombinedStat, StatMod and Moddable: a value reshaped by named additive and multiplicative mods, and a current and max pair." "classes · interface" "Public"
                buffs       = component "Buffs and capabilities" "Buff, a timed effect that applies StatMods and suppresses Capabilities; Capability and CoreCapability (MOVE, ATTACK)." "open class · interface · enum" "Public"
                player      = component "Player" "A game-domain owner of a roster of Alive actors, kept in step with Alive.owner." "final class" "Public"
                experience  = component "ExperienceReceiver" "Experience accrual toward levels, with DefaultExperienceReceiver; not wired to Alive or Player." "interface · final class" "Public,Standalone"
                identity    = component "EntityId" "A World's stable, never reused handle for one object; serializes as its bare Long." "value class · serializer" "Public"
                snapshots   = component "Snapshots" "The serializable world-state copies: DrawableSnapshot (sealed) and its Visible, Actor and Alive kinds; GameObject, Buff, CombinedStat and Color snapshots." "@Serializable data classes" "Public"
                geometry    = component "Geometry snapshots" "PointSnapshot, DimensionsSnapshot and TwoDoublesSnapshot: serializable copies of GeneralTools' geometry values." "@Serializable data classes" "Public"
                markers     = component "Stability markers" "ExperimentalGameToolsApi, an opt-in gate at ERROR level, and SupportedExtension, documentary only." "annotation classes" "Public"

                // ---- internals ----
                registry    = component "Installed-system registry" "One record per install that passed its checks, kept in step order: tier 1 by slot order, then tier 2 in install order." "private class in World" "Internal"
                reconcile   = component "IndexedPosition" "Where the spatial index last placed each VisibleObject, a value copy, so one tick moves only what moved." "internal data class" "Internal"
            }
            net      = container "gametools-net" "The UDP GameServer on WebTools: the name handshake, input and typed ClientCommands applied to a World." "Kotlin/JVM library · 5.1.0"
            world    = container "gametools-world" "The bounded map and its zones: TiledMap implements Space; ZoneIndex is the zone WorldSystem." "Kotlin/JVM library · 5.1.0 · unreleased"
            umbrella = container "gametools" "The umbrella artifact: no source; re-exports the three modules through api." "Kotlin/JVM library · 5.1.0"
            build    = container "Gradle build" "Builds, tests and publishes every module from one place." "Gradle 9.7.1"
        }

        // People and systems
        dev -> gametools.core "Builds a game server or game on"
        dev -> gametools.core.worldtype "Constructs with a seed; add(); calls tick() once per frame, or lets SimulationLoop do it"
        dev -> gametools.core.objects "Subclasses; overrides onUpdate() and the combat hooks"
        dev -> gametools.core.events "Subscribes listeners"
        dev -> gametools.core.loop "Starts and stops (opt-in)"
        dev -> gametools.core.systems "Implements or extends, opted in; installs on a World"

        // The World and what it owns
        gametools.core.loop -> gametools.core.worldtype "Calls tick(), then onTick, at tickRateHz on gametools-sim-loop"
        gametools.core.worldtype -> gametools.core.objects "Owns; ticks each, in insertion order, over a snapshot"
        gametools.core.worldtype -> gametools.core.identity "Numbers each object it acquires, from 1"
        gametools.core.worldtype -> gametools.core.spatial "Reconciles incrementally at the start of each tick"
        gametools.core.worldtype -> gametools.core.reconcile "Records the last indexed position in"
        gametools.core.worldtype -> gametools.core.events "Owns one; publishes EntitySpawned and EntityRemoved"
        gametools.core.worldtype -> gametools.core.rng "Owns one, seeded from its seed"
        gametools.core.worldtype -> gametools.core.space "Holds an optional one; never consults it"
        gametools.core.worldtype -> gametools.core.registry "Keeps installed systems in step order in"
        gametools.core.worldtype -> gametools.core.systems "Installs, uninstalls, finds by role and steps"
        gametools.core.systems -> gametools.core.worldtype "Serves exactly one, for life"
        gametools.core.systems -> gametools.core.markers "Gated by ExperimentalGameToolsApi"

        // The object model
        gametools.core.objects -> gametools.core.stats "Exposes its stats by name"
        gametools.core.objects -> gametools.core.buffs "Applies, ages and prunes"
        gametools.core.buffs -> gametools.core.stats "Applies and removes StatMods on"
        gametools.core.objects -> gametools.core.orders "Moves under a Movement; issues Intents"
        gametools.core.objects -> gametools.core.events "Publishes combat, death and intent events"
        gametools.core.objects -> gametools.core.rng "Rolls evasion on World.rng"
        gametools.core.objects -> gametools.core.player "Kept in step with Alive.owner"
        gametools.core.projectiles -> gametools.core.objects "Extend Actor; damage an Alive on contact"
        gametools.core.projectiles -> gametools.core.spatial "Query nearby objects as their broad phase"
        gametools.core.snapshots -> gametools.core.objects "Copy the networkable state of"
        gametools.core.snapshots -> gametools.core.identity "Carry the object's EntityId"
        gametools.core.snapshots -> gametools.core.geometry "Embed"

        // Outside the module
        gametools.core -> generaltools "api dependency at 2.2.0: Point, Square, Dimensions, Color"
        gametools.core.objects -> generaltools "Built on Point, Square, Dimensions and Color"
        gametools.core.geometry -> generaltools "Copy Point, Dimensions and TwoDoubles"
        gametools.net -> gametools.core "api dependency: applies ClientCommands to a World by EntityId and Intent; broadcasts snapshots"
        gametools.world -> gametools.core "api dependency: TiledMap implements Space; ZoneIndex extends AbstractWorldSystem on the ZONE slot"
        gametools.umbrella -> gametools.core "Re-exports through api; folds its sources and API reference"
        gametools.build -> gametools.core "Builds, tests by set and publishes"
    }

    views {
        systemContext gametools "Context" "MyGameTools and who touches it." {
            include *
            autoLayout lr
        }

        container gametools "Containers" "The modules of the repository and the build." {
            include *
            autoLayout lr
        }

        component gametools.core "Components" "gametools-core as built at master 25959c5." {
            include *
            autoLayout tb
        }

        dynamic gametools.core "Tick" "One frame driven by SimulationLoop, as built." {
            gametools.core.loop -> gametools.core.worldtype "tick(): tickCount++"
            gametools.core.worldtype -> gametools.core.spatial "insert or move each VisibleObject that is new or moved"
            gametools.core.worldtype -> gametools.core.events "EntitySpawned for each object seen for the first time"
            gametools.core.worldtype -> gametools.core.objects "tick() each owned object, in insertion order, over a snapshot"
            gametools.core.objects -> gametools.core.events "AttackLanded, DamageDealt, EntityDied, as they happen"
            gametools.core.worldtype -> gametools.core.events "EntityRemoved for each object dropped from removeList"
            gametools.core.loop -> gametools.core.worldtype "onTick(tickCount), for example stepSystems()"
            gametools.core.worldtype -> gametools.core.systems "step() each installed system: tier 1 by slot, then tier 2"
            autoLayout lr
        }

        styles {
            element "Person"          { shape person  background #08427b color #ffffff }
            element "Software System" { background #1168bd color #ffffff }
            element "External"        { background #999999 color #ffffff }
            element "Container"       { background #438dd5 color #ffffff }
            element "Component"       { background #85bbf0 color #000000 }
            element "Internal"        { background #c6dcf5 color #000000 }
            element "Standalone"      { background #eeeeee color #000000 border dotted }
            element "Planned"         { background #ffffff color #666666 border dashed opacity 60 }
        }
    }
}
