// MyGameTools — C4 model as code (Structurizr DSL): the repository's five systems and how they interact. Source of truth for the repository state board beside it.
// As-is at MyGameTools master 25959c5 (2026-11-23), gametools-core, gametools-net, gametools-world and the gametools umbrella 5.1.0 (gametools-world unreleased). Code is authoritative on any conflict.
workspace "MyGameTools" "GameTools, a Kotlin/JVM engine layer for 2D multiplayer games, published to Maven Central from one Gradle build." {

    !identifiers hierarchical

    model {
        dev          = person "Game developer" "Builds a game server or game on the library: depends on the umbrella, or on gametools-core alone, with gametools-net on top for a server."
        maintainer   = person "Maintainer" "Builds, tests and publishes the modules with the Gradle wrapper; publishing to Maven Central is run by hand."
        client       = softwareSystem "Game client" "The remote process on the other side of GameServer's UDP session: it handshakes, keeps its NAT mapping warm and sends INPUT and COMMAND datagrams." "External"
        webtools     = softwareSystem "WebTools" "Spartan Laboratories' networking library; gametools-net's api dependency at 2.0.0c: MultiConnectionUDPServer, Connection, the common socket and its threads." "External"
        generaltools = softwareSystem "GeneralTools" "Spartan Laboratories' shared utilities; every module's api dependency at 2.2.0, put there by the convention plugin." "External"
        central      = softwareSystem "Maven Central" "Hosts the io.github.spartanlabsgaming artifacts and serves the build's dependencies and plugin markers." "External"
        portal       = softwareSystem "Gradle Plugin Portal" "Serves the foojay settings plugin and, with Maven Central, the plugins the settings and build-logic resolve." "External"
        actions      = softwareSystem "GitHub Actions" "Runs the repository's three workflows: ci.yml on a push or pull request to master, release.yml on a v* tag, pages.yml on a push to master." "External"

        gametools = softwareSystem "MyGameTools" "GameTools, published to Maven Central as the gametools umbrella, gametools-core and gametools-net, with gametools-world new and unreleased, and the build that makes them." {
            core     = container "gametools-core" "The engine's object model and simulation: game objects with stats and buffs, a World that owns, numbers and ticks them in a seeded order, a typed event bus, pluggable spatial indexes, an opt-in loop and an opt-in system registry." "Kotlin/JVM library · 5.1.0"
            net      = container "gametools-net" "The UDP GameServer on WebTools: the name handshake onto one shared socket, INPUT decoded to MouseAction, COMMAND decoded to typed ClientCommands applied to a World." "Kotlin/JVM library · 5.1.0"
            world    = container "gametools-world" "The bounded tiled map and its zones on gametools-core's World: TiledMap and the MapDefinition JSON format, ZoneGrid, and ZoneIndex, the zone WorldSystem." "Kotlin/JVM library · 5.1.0 · unreleased"
            umbrella = container "gametools" "The umbrella artifact: no source of its own; re-exports the three modules through api and folds their sources and Dokka pages into its own jars." "Kotlin/JVM artifact · 5.1.0"
            build    = container "Gradle build" "Builds, tests and publishes every module: the wrapper, the settings, the root project that aggregates the API reference, and the included build-logic build with its convention plugins. Publishes nothing of its own." "Gradle 9.7.1 · Kotlin 2.2.0 · Java toolchain 23" "Internal"
        }

        // People and outside parties
        dev -> gametools.umbrella "Depends on io.github.spartanlabsgaming:gametools: the whole framework on one line"
        dev -> gametools.core "Builds a game server or game on"
        dev -> gametools.net "Builds a game server on"
        dev -> gametools.world "Builds a game's map and zones on"
        maintainer -> gametools.build "Runs ./gradlew build, a set task, dokkaGeneratePublicationHtml and, by hand, publishAndReleaseToMavenCentral"
        actions -> gametools.build "ci.yml's five jobs, release.yml's verify job and pages.yml run ./gradlew on JDK 23"
        actions -> gametools.build "pages.yml deploys the aggregated reference at /api/ of the project site"
        client -> gametools.net "Iam <name>, KA, INPUT, COMMAND and other text, UDP port 9998"
        gametools.net -> client "REGISTERED, STATE broadcasts and pushes, over the one shared socket"
        gametools.net -> dev "Calls onPlayerMessage, onPlayerInput and onCommand on mcups-dispatch"

        // Between the systems
        gametools.net -> gametools.core "api dependency: applies ClientCommands to a World by EntityId and Intent; broadcasts snapshots"
        gametools.world -> gametools.core "api dependency: TiledMap implements Space; ZoneIndex extends AbstractWorldSystem on the ZONE slot"
        gametools.core -> gametools.world "World.stepSystems() steps ZoneIndex, once installed on the World"
        gametools.umbrella -> gametools.core "Re-exports through api; folds its sources and API reference"
        gametools.umbrella -> gametools.net "Re-exports through api"
        gametools.umbrella -> gametools.world "Re-exports through api"
        gametools.build -> gametools.core "Builds, tests by set and publishes"
        gametools.build -> gametools.net "Builds, tests by set and publishes"
        gametools.build -> gametools.world "Builds, tests by set and publishes"
        gametools.build -> gametools.umbrella "Builds and publishes; build-logic's TestKit tests build its jars and run its two guards"

        // Outside the repository
        gametools.net -> webtools "api dependency at 2.0.0c"
        gametools.core -> generaltools "api dependency at 2.2.0: Point, Square, Dimensions, Color"
        gametools.net -> generaltools "api dependency at 2.2.0"
        gametools.world -> generaltools "api dependency 2.2.0: Point, Square, Dimensions, CenteredBox"
        gametools.build -> central "Publishes signed artifacts: publishToMavenCentral, signAllPublications"
        gametools.build -> portal "Resolves foojay-resolver-convention 1.0.0 and the plugin versions it names"
    }

    views {
        systemContext gametools "Context" "MyGameTools and who touches it." {
            include *
            autoLayout lr
        }

        container gametools "Containers" "The five systems of the repository." {
            include *
            autoLayout lr
        }

        dynamic gametools "CommandRoundTrip" "A typed command from a game client through gametools-net into a World, the World's tick and zone step, and the state back out, as built." {
            client -> gametools.net "COMMAND <json>, received on WebTools' listener thread and handed to mcups-dispatch"
            gametools.net -> dev "onCommand(playerName, command), decoded by ClientCommandCodec"
            dev -> gametools.net "command.applyTo(world), after its own authorization"
            gametools.net -> gametools.core "World.byId; actor.issue(Move or AttackIntent)"
            dev -> gametools.core "world.tick(), then world.stepSystems()"
            gametools.core -> gametools.world "ZoneIndex.step(): EntityChangedZone for each entity that changed zone"
            dev -> gametools.net "broadcast(visibleObjects), from the game's thread"
            gametools.net -> client "STATE <json> to each admitted player"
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
