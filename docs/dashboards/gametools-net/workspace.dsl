// gametools-net — C4 model as code (Structurizr DSL).
// Source of truth for the structure shown on docs/dashboards/gametools-net/. The board's C4 tab is rendered from this file.
// As-is at MyGameTools master 25959c5 (2026-11-23), gametools-net 5.1.0. Code is authoritative on any conflict.
workspace "MyGameTools" "GameTools, a Kotlin/JVM engine layer for 2D multiplayer games, built as published modules by one Gradle build." {

    !identifiers hierarchical

    model {
        dev          = person "Game developer" "Builds a game server or game on the library: constructs a GameServer with its callbacks, applies the commands it decodes, broadcasts world state."
        client       = softwareSystem "Game client" "The remote process on the other side of GameServer's UDP session: it handshakes, keeps its NAT mapping warm and sends INPUT and COMMAND datagrams." "External"
        webtools     = softwareSystem "WebTools" "Spartan Laboratories' networking library; gametools-net's api dependency at 2.0.0c: MultiConnectionUDPServer, Connection, the common socket and its threads." "External"
        generaltools = softwareSystem "GeneralTools" "Spartan Laboratories' shared utilities; every module's api dependency at 2.2.0 (geometry such as Point)." "External"

        gametools = softwareSystem "MyGameTools" "GameTools: game objects, stats, spatial indexing, a map and zones, and UDP networking, as published Kotlin/JVM modules." {
            core     = container "gametools-core" "The object model and simulation: World, EntityId, Actor, Alive, their intents, and the DrawableSnapshot types." "Kotlin/JVM library · 5.1.0"
            umbrella = container "gametools" "The umbrella artifact: no source of its own; re-exports every module through api." "Kotlin/JVM library · 5.1.0"
            net      = container "gametools-net" "The UDP GameServer on WebTools' MultiConnectionUDPServer: admission onto one shared socket, INPUT decoded to MouseAction, COMMAND decoded to typed ClientCommands applied to a World." "Kotlin/JVM library · 5.1.0" {

                // ---- public surface ----
                server  = component "GameServer" "Extends MultiConnectionUDPServer: admits at most maxConnections players, routes each datagram by its first token to the game's callbacks, broadcasts STATE, pushes, disconnects, shuts down." "final class" "Public"
                mouse   = component "MouseAction" "The INPUT payload: a mouse MOVE, PRESS or RELEASE in window pixels (MouseActionType)." "@Serializable data class · enum" "Public"
                command = component "ClientCommand" "The open marker interface of a client-to-server order; a game implements it for its own @Serializable commands." "interface" "Public"
                standard = component "Standard commands" "MoveTo, MoveDir, Follow, Stop, Attack and StopAttack, each addressing objects by EntityId, serialized as gametools.*." "@Serializable data classes" "Public"
                codec   = component "ClientCommandCodec" "Encodes and decodes the COMMAND <json> envelope with StandardClientCommands plus the game's own SerializersModule." "class · val StandardClientCommands" "Public"
                applier = component "applyTo" "ClientCommand.applyTo(World): resolves a standard command's EntityIds and issues the Intent it names, returning an ApplyResult; no authorization." "extension function · sealed ApplyResult" "Public"

                // ---- internals ----
                players = component "Player table" "The admitted players by the name they handshook with: written on WebTools' listener thread, read from the caller's." "private ConcurrentHashMap" "Internal"
                router  = component "Verb dispatch" "dispatch and decodeInput: the first token of each datagram picks INPUT, COMMAND or the raw callback; a malformed payload is logged and dropped." "private functions" "Internal"
            }
        }

        // People and systems
        dev -> gametools.net "Builds a game server on"
        dev -> gametools.net.server "Constructs with maxConnections and callbacks; broadcast, push, disconnect, shutDown"
        dev -> gametools.net.codec "Builds one per protocol version, with its own commands registered"
        dev -> gametools.net.command "Implements for its own @Serializable commands"
        dev -> gametools.net.applier "Calls after its own authorization"
        gametools.net.router -> dev "Calls onPlayerMessage, onPlayerInput and onCommand on mcups-dispatch"

        // The wire
        client -> gametools.net.server "Iam <name>, KA, INPUT, COMMAND and other text, UDP port 9998"
        gametools.net.server -> client "REGISTERED, STATE broadcasts and pushes, over the one shared socket"

        // Inside gametools-net
        gametools.net.server -> gametools.net.players "Owns"
        gametools.net.server -> gametools.net.router "Binds as each admitted player's handler"
        gametools.net.router -> gametools.net.mouse "Decodes INPUT into"
        gametools.net.router -> gametools.net.codec "Decodes COMMAND with, when one is supplied"
        gametools.net.codec -> gametools.net.standard "Registers, keyed by @SerialName"
        gametools.net.standard -> gametools.net.command "Implement"
        gametools.net.applier -> gametools.net.standard "Carries out"

        // Dependencies
        gametools.net -> gametools.core "api dependency"
        gametools.net -> webtools "api dependency at 2.0.0c"
        gametools.net -> generaltools "api dependency at 2.2.0"
        gametools.net.server -> webtools "Extends MultiConnectionUDPServer; runs on its listener and dispatch threads"
        gametools.net.server -> gametools.core "Snapshots VisibleObjects as DrawableSnapshots for STATE"
        gametools.net.applier -> gametools.core "Resolves EntityIds through World.byId; issues Move or AttackIntent"
        gametools.umbrella -> gametools.net "Re-exports through api"
    }

    views {
        systemContext gametools "Context" "MyGameTools and who touches gametools-net." {
            include *
            autoLayout lr
        }

        container gametools "Containers" "gametools-net among the modules it touches." {
            include *
            autoLayout lr
        }

        component gametools.net "Components" "gametools-net as built at master 25959c5." {
            include *
            autoLayout tb
        }

        dynamic gametools.net "CommandRoundTrip" "A typed command from a client to the World and the state back out, as built." {
            client -> gametools.net.server "COMMAND <json>, received on WebTools' listener thread and handed to mcups-dispatch"
            gametools.net.server -> gametools.net.router "dispatch(playerName, message) on mcups-dispatch"
            gametools.net.router -> gametools.net.codec "decode(payload)"
            gametools.net.router -> dev "onCommand(playerName, command)"
            dev -> gametools.net.applier "command.applyTo(world), after its own authorization"
            gametools.net.applier -> gametools.core "World.byId; actor.issue(Move or AttackIntent)"
            dev -> gametools.net.server "broadcast(visibleObjects), from the game's thread"
            gametools.net.server -> client "STATE <json> to each admitted player"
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
