// gametools-world — C4 model as code (Structurizr DSL).
// Source of truth for the structure shown on docs/dashboards/gametools-world/. The board's C4 tab is rendered from this file.
// As-is at MyGameTools master 25959c5 (2026-11-23), gametools-world 5.1.0, unreleased. Code is authoritative on any conflict.
workspace "MyGameTools" "GameTools, a Kotlin/JVM engine layer for 2D multiplayer games, built by one Gradle build." {

    !identifiers hierarchical

    model {
        dev = person "Game developer" "Builds a game server or game on the library: loads a map, assigns it to a World, partitions it into zones and installs the zone system."
        generaltools = softwareSystem "GeneralTools" "Spartan Laboratories' shared utilities: the Point, Square, Dimensions and CenteredBox geometry every module uses." "External"

        gametools = softwareSystem "MyGameTools" "GameTools: Kotlin/JVM library modules under io.github.spartanlabsgaming, built by one Gradle build." {
            core     = container "gametools-core" "The object model and simulation: World with its optional Space, its WorldSystem registry and its event bus." "Kotlin/JVM library · 5.1.0"
            net      = container "gametools-net" "The UDP GameServer and the typed client command protocol." "Kotlin/JVM library · 5.1.0"
            umbrella = container "gametools" "The umbrella artifact: no source; re-exports every module through api." "Kotlin/JVM library · 5.1.0"
            build    = container "Gradle build" "Builds, tests and publishes every module from one place." "Gradle 9.7.1 · Kotlin 2.2.0"
            world    = container "gametools-world" "The bounded tiled map and its zones on gametools-core's World: TiledMap and the MapDefinition JSON format, ZoneGrid, and ZoneIndex, the zone WorldSystem." "Kotlin/JVM library · 5.1.0 · unreleased" {

                // ---- public surface: the map (com.spartanlabs.gaming.world.map) ----
                tiledmap   = component "TiledMap" "The bounded, tiled playfield and the framework's Space implementation: bounds, contains, isWalkable, tileAt, terrainAt, spawnPoint, addSpawnPoint. World space is y-down." "final class · implements Space" "Public"
                terrain    = component "TerrainLayer" "A widthTiles x heightTiles grid of TerrainTypes, a flat row-major list of indices into a shared palette; terrainAt(TileIndex) returns a Result." "final class · TerrainType, TileIndex" "Public"
                geometry   = component "StaticGeometry" "The map's obstacle boxes, every one a GeneralTools CenteredBox; blocksPoint(point)." "final class" "Public"
                spawns     = component "SpawnPoint" "A named location on the map, with an optional facing and team; looked up by name." "data class" "Public"
                mapfail    = component "Map lookup failures" "OutOfGridException and MissingSpawnPointException: stackless, returned inside Result.failure by terrainAt and spawnPoint." "final exception classes" "Public"
                loader     = component "MapLoader" "Builds a TiledMap from a MapDefinition or its JSON text, returning a Result; no file IO; unknown JSON keys are dropped." "object" "Public"
                definition = component "MapDefinition" "The pure-data, @Serializable description of a map: tiles, terrain palette, obstacles and spawn points, with their snapshot types and toDomain() conversions." "data classes · @Serializable" "Public"

                // ---- public surface: the zones (com.spartanlabs.gaming.world.zone) ----
                grid       = component "ZoneGrid" "A static, uniform columns x rows partition of a Space's bounds into named Zones, copied at construction; zoneAt(point, clamped)." "final class" "Public"
                zone       = component "Zone" "One named, axis-aligned cell of a ZoneGrid; its identity is its name, column and row, never its bounds." "data class" "Public"
                pointfail  = component "UnzonedPointException" "The failure of an unclamped zoneAt for a point outside the grid; stackless, returned inside Result.failure." "final exception class" "Public"
                zoneindex  = component "ZoneIndex" "The zone system: a WorldSystem on the ZONE slot that recomputes every owned entity's zone on each step and publishes EntityChangedZone; zoneOf, entitiesIn. One World for life." "final class · extends AbstractWorldSystem · @ExperimentalGameToolsApi" "Public"
                changed    = component "EntityChangedZone" "The GameEvent ZoneIndex publishes on World.events when an entity enters, crosses between or leaves zones." "data class · GameEvent" "Public"
                entityfail = component "UnzonedEntityException" "The failure of zoneOf for an entity the last step placed in no zone; stackless, returned inside Result.failure." "final exception class · @ExperimentalGameToolsApi" "Public"

                // ---- planned, not built (drawn dashed and faded; only Planned is dashed) ----
                physics    = component "Physics" "Planned: PhysicsSystem, itself the physics WorldSystem on the PHYSICS slot, stepping before ZoneIndex; Shape, PhysicsBody, Contact, the CollisionResolver seam and its default resolver. Not in the tree at this commit." "planned · com.spartanlabs.gaming.world.physics" "Public,Planned"
            }
        }

        // People and systems
        dev -> gametools.world "Builds a game's map and zones on"
        dev -> gametools.world.loader "Hands map JSON text, or a MapDefinition, to fromJson / fromDefinition"
        dev -> gametools.world.grid "Constructs over the map: ZoneGrid(space, columns, rows)"
        dev -> gametools.world.zoneindex "Installs on its World; reads zoneOf / entitiesIn"

        // Modules
        gametools.world -> gametools.core "api dependency: builds on World, Space, WorldSystem and the event bus"
        gametools.world -> generaltools "api dependency 2.2.0: Point, Square, Dimensions, CenteredBox"
        gametools.umbrella -> gametools.world "Re-exports through api"

        // The map
        gametools.world.loader -> gametools.world.definition "Decodes JSON into, ignoring unknown keys"
        gametools.world.loader -> gametools.world.tiledmap "Builds, inside a Result"
        gametools.world.tiledmap -> gametools.world.terrain "Owns; terrainAt delegates to it"
        gametools.world.tiledmap -> gametools.world.geometry "Owns; isWalkable asks blocksPoint"
        gametools.world.tiledmap -> gametools.world.spawns "Owns the spawn-point registry"
        gametools.world.tiledmap -> gametools.world.mapfail "Returns inside Result.failure"
        gametools.world.tiledmap -> gametools.core "Implements Space; assigned to World.space"

        // The zones
        gametools.world.grid -> gametools.core "Reads Space.bounds once, at construction"
        gametools.world.grid -> gametools.world.zone "Partitions the bounds into"
        gametools.world.grid -> gametools.world.pointfail "Returns inside Result.failure, when clamped = false"
        gametools.world.zoneindex -> gametools.world.grid "Tracks entities against: zoneAt(location, clamped = false)"
        gametools.world.zoneindex -> gametools.world.changed "Publishes on World.events"
        gametools.world.zoneindex -> gametools.world.entityfail "Returns inside Result.failure from zoneOf"
        gametools.world.zoneindex -> gametools.core "Extends AbstractWorldSystem; claims CoreWorldSystemSlot.ZONE; stepped by World.stepSystems"

        // Planned
        gametools.world.physics -> gametools.core "Will extend AbstractWorldSystem and claim CoreWorldSystemSlot.PHYSICS, stepping before ZoneIndex (planned)"
        gametools.world.physics -> gametools.world.tiledmap "Will read its bounds, static geometry and terrain (planned)"
    }

    views {
        systemContext gametools "Context" "MyGameTools and who touches gametools-world." {
            include *
            autoLayout lr
        }

        container gametools "Containers" "The systems of the repository around gametools-world." {
            include *
            autoLayout lr
        }

        component gametools.world "Components" "gametools-world as built at 25959c5; the planned physics part is drawn dashed." {
            include *
            autoLayout tb
        }

        dynamic gametools.world "ZoneStep" "One frame's zone step, as built at 25959c5." {
            dev -> gametools.core "world.tick(), then world.stepSystems(), once per frame"
            gametools.core -> gametools.world.zoneindex "step(): the ZONE slot, after any PHYSICS-slot system"
            gametools.world.zoneindex -> gametools.world.grid "zoneAt(location, clamped = false) for each numbered entity, over a snapshot of World.gameObjects"
            gametools.world.zoneindex -> gametools.world.changed "EntityChangedZone(entity, from, to) for each entity whose zone changed"
            gametools.world.zoneindex -> gametools.core "world.events.publish: owned entities first, in World.gameObjects order, then those that left the World"
            gametools.core -> dev "Each listener runs synchronously, on the thread driving the World"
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
