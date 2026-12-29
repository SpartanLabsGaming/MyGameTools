/* board.js: board.json as a script, written by plan/scripts/embed.js beside the board for its live view (plan/RULES.md §1). Do not edit: edit board.json and re-embed. */
window.dashboardLive&&window.dashboardLive("board",
{
  "schema": "work-board/1",
  "repo": "SpartanLabsGaming/MyGameTools",
  "generated": "2026-12-29T20:40:26Z",
  "asOf": "2026-12-29",
  "tree": {
    "ref": "master",
    "sha": "85cdfcb"
  },
  "links": {
    "repoBoard": "../dashboards/index.html"
  },
  "systems": [
    {
      "slug": "mygametools",
      "name": "MyGameTools",
      "slot": 0,
      "top": "MyGameTools",
      "status": "built",
      "board": "docs/dashboards/index.html"
    },
    {
      "slug": "gametools-world",
      "name": "gametools-world",
      "slot": 3,
      "top": "gametools-world",
      "status": "built",
      "board": "docs/dashboards/gametools-world/index.html"
    },
    {
      "slug": "gametools-net",
      "name": "gametools-net",
      "slot": 2,
      "top": "gametools-net",
      "status": "built",
      "board": "docs/dashboards/gametools-net/index.html"
    },
    {
      "slug": "gradle-build",
      "name": "Gradle build",
      "slot": 5,
      "top": "Gradle build",
      "status": "built",
      "board": "docs/dashboards/gradle-build/index.html"
    },
    {
      "slug": "gametools",
      "name": "gametools",
      "slot": 4,
      "top": "gametools",
      "status": "built",
      "board": null
    },
    {
      "slug": "gametools-core",
      "name": "gametools-core",
      "slot": 1,
      "top": "gametools-core",
      "status": "built",
      "board": "docs/dashboards/gametools-core/index.html"
    }
  ],
  "groups": [
    {
      "key": "166",
      "issue": 166,
      "title": "The new wire format and a client-side session: release 7.0.0 (tracking)",
      "board": null
    },
    {
      "key": "other",
      "issue": null,
      "title": "Other runs, oldest first",
      "board": null
    }
  ],
  "rows": [
    {
      "issue": 166,
      "title": "The new wire format and a client-side session: release 7.0.0 (tracking)",
      "state": "OPEN",
      "created": "2026-12-25",
      "parent": null,
      "waitsOn": [
        {
          "issue": 165,
          "state": "OPEN",
          "build": "blocking",
          "locality": "local-repository"
        }
      ],
      "blocks": [
        {
          "issue": 22,
          "repo": "SpartanLaboratories/SpartanGraphics",
          "state": "OPEN",
          "hold": "blocks"
        },
        {
          "issue": 13,
          "repo": "SpartanLabsGaming/MyGameClient",
          "state": "OPEN",
          "hold": "blocks"
        },
        {
          "issue": 19,
          "repo": "SpartanLabsGaming/MyGameServer",
          "state": "OPEN",
          "hold": "blocks"
        }
      ],
      "board": null,
      "folder": null,
      "branch": null,
      "system": "mygametools",
      "step": null,
      "detail": "",
      "qa": [],
      "status": "not-started",
      "tracker": {
        "branch": null,
        "pr": null
      },
      "active": false,
      "landed": null,
      "reconciliation": null,
      "systemName": "MyGameTools",
      "run": null,
      "group": "166",
      "order": 0
    },
    {
      "issue": 165,
      "title": "GameTools on GeneralTools 3: release 6.0.0",
      "state": "OPEN",
      "created": "2026-12-25",
      "parent": null,
      "waitsOn": [
        {
          "issue": 7,
          "repo": "SpartanLaboratories/GeneralTools",
          "state": "OPEN",
          "build": "blocking",
          "locality": "local-parent-org"
        }
      ],
      "blocks": [
        {
          "issue": 124,
          "state": "OPEN",
          "hold": "blocks"
        },
        {
          "issue": 22,
          "repo": "SpartanLaboratories/SpartanGraphics",
          "state": "OPEN",
          "hold": "blocks"
        },
        {
          "issue": 166,
          "state": "OPEN",
          "hold": "blocks"
        },
        {
          "issue": 11,
          "repo": "SpartanLabsGaming/MyGameClient",
          "state": "OPEN",
          "hold": "blocks"
        }
      ],
      "board": null,
      "folder": null,
      "branch": null,
      "system": "mygametools",
      "step": null,
      "detail": "",
      "qa": [],
      "status": "not-started",
      "tracker": {
        "branch": null,
        "pr": null
      },
      "active": false,
      "landed": null,
      "reconciliation": null,
      "systemName": "MyGameTools",
      "run": null,
      "group": "other",
      "order": 0
    }
  ],
  "roadmap": [
    {
      "issue": 86,
      "title": "Phase 1: Map & space (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 46,
          "title": "Phase 1: bounded tiled map model (terrain, static geometry, spawn points)",
          "state": "CLOSED",
          "stateReason": "COMPLETED"
        },
        {
          "issue": 47,
          "title": "Phase 1: zones / chunks — map partition + entity↔zone index",
          "state": "CLOSED",
          "stateReason": "COMPLETED"
        },
        {
          "issue": 48,
          "title": "Phase 1: spatial-index rework — SpatialIndex interface, incremental update, uniform grid",
          "state": "CLOSED",
          "stateReason": "COMPLETED"
        },
        {
          "issue": 49,
          "title": "Phase 1: physics — motion integration + collision resolution (push-out / slide)",
          "state": "OPEN"
        },
        {
          "issue": 50,
          "title": "Phase 1: vision / line-of-sight — sight radius, terrain occlusion, per-team vision",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 87,
      "title": "World Systems: opt-in per-World system registry (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 76,
          "title": "World Systems Stage 1: WorldSystem core mechanism (opt-in per-World system registry)",
          "state": "CLOSED",
          "stateReason": "COMPLETED"
        },
        {
          "issue": 77,
          "title": "World Systems Stage 2: wrap ZoneIndex as a WorldSystem",
          "state": "CLOSED",
          "stateReason": "COMPLETED"
        },
        {
          "issue": 78,
          "title": "World Systems Stage 3: ExperienceSystem (event-driven XP granting on death)",
          "state": "OPEN"
        },
        {
          "issue": 79,
          "title": "World Systems Stage 4: graduate WorldSystem from Experimental to @SupportedExtension",
          "state": "OPEN"
        },
        {
          "issue": 80,
          "title": "World Systems Stage 5: physics WorldSystem adapter",
          "state": "CLOSED",
          "stateReason": "NOT_PLANNED"
        }
      ]
    },
    {
      "issue": 91,
      "title": "Phase 2: Rich combat (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 71,
          "title": "Combat Package",
          "state": "OPEN"
        },
        {
          "issue": 92,
          "title": "Phase 2: damage types, resistance, armor, and critical hits",
          "state": "OPEN"
        },
        {
          "issue": 93,
          "title": "Phase 2: threat and aggro table",
          "state": "OPEN"
        },
        {
          "issue": 94,
          "title": "Phase 2: death and respawn lifecycle",
          "state": "OPEN"
        },
        {
          "issue": 95,
          "title": "Phase 2: kill-credit resolution and pluggable leveling",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 96,
      "title": "Phase 3: Authoritative networking (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 31,
          "title": "Typed, library-owned client->server command protocol (ClientCommand)",
          "state": "CLOSED",
          "stateReason": "COMPLETED"
        },
        {
          "issue": 97,
          "title": "Phase 3: SnapshotCodec seam",
          "state": "OPEN"
        },
        {
          "issue": 98,
          "title": "Phase 3: stable-ID delta protocol",
          "state": "OPEN"
        },
        {
          "issue": 99,
          "title": "Phase 3: action-map input",
          "state": "OPEN"
        },
        {
          "issue": 100,
          "title": "Phase 3: authoritative input application",
          "state": "OPEN"
        },
        {
          "issue": 101,
          "title": "Phase 3: per-player interest filtering",
          "state": "OPEN"
        },
        {
          "issue": 102,
          "title": "Phase 3: gametools-session module",
          "state": "OPEN"
        },
        {
          "issue": 103,
          "title": "Phase 3: GameServer rework",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 104,
      "title": "Phase 4: AI & pathfinding (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 105,
          "title": "Phase 4: NavProvider and tile-grid A*",
          "state": "OPEN"
        },
        {
          "issue": 106,
          "title": "Phase 4: flow-field generator",
          "state": "OPEN"
        },
        {
          "issue": 107,
          "title": "Phase 4: path following for Actor movement",
          "state": "OPEN"
        },
        {
          "issue": 108,
          "title": "Phase 4: aggro and target-selection helpers",
          "state": "OPEN"
        },
        {
          "issue": 109,
          "title": "Phase 4: WanderIntent and Creep archetype",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 110,
      "title": "Phase 5: Persistence & persistent world (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 111,
          "title": "Phase 5: PlayerStore and SnapshotStore ports",
          "state": "OPEN"
        },
        {
          "issue": 112,
          "title": "Phase 5: zone save and load",
          "state": "OPEN"
        },
        {
          "issue": 115,
          "title": "Phase 5: session resume state restore",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 116,
      "title": "Phase 6: Abilities & items (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 117,
          "title": "Phase 6: abilities system",
          "state": "OPEN"
        },
        {
          "issue": 118,
          "title": "Phase 6: items and inventory system",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 119,
      "title": "Phase 7: Scale hardening (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 120,
          "title": "Phase 7: in-process simulation sharding",
          "state": "OPEN"
        },
        {
          "issue": 121,
          "title": "Phase 7: binary codec and delta-compression tuning",
          "state": "OPEN"
        },
        {
          "issue": 122,
          "title": "Phase 7: medium-target non-functional tests",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 128,
      "title": "Post-roadmap exploratory ideas (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 129,
          "title": "Exploratory: simulation profiler",
          "state": "OPEN"
        }
      ]
    },
    {
      "issue": 166,
      "title": "The new wire format and a client-side session: release 7.0.0 (tracking)",
      "state": "OPEN",
      "board": null,
      "items": [
        {
          "issue": 124,
          "title": "Adopt webtools-udp 2.0.0 in gametools-net",
          "state": "OPEN"
        },
        {
          "issue": 132,
          "title": "Client-side session in gametools-net: a counterpart to GameServer",
          "state": "OPEN"
        }
      ]
    }
  ],
  "unscheduled": [
    {
      "issue": 168,
      "title": "A class diagram in the world system core plan lacks its opening line and is not drawn",
      "labels": [],
      "created": "2026-12-29",
      "system": null,
      "unassigned": true
    },
    {
      "issue": 165,
      "title": "GameTools on GeneralTools 3: release 6.0.0",
      "labels": [],
      "created": "2026-12-25",
      "system": "mygametools"
    },
    {
      "issue": 164,
      "title": "Review the openness of gametools-world's public surface",
      "labels": [],
      "created": "2026-12-25",
      "system": "gametools-world"
    },
    {
      "issue": 163,
      "title": "Stop does not halt a unit whose destination was assigned directly",
      "labels": [],
      "created": "2026-12-25",
      "system": "gametools-net"
    },
    {
      "issue": 162,
      "title": "Move the build onto the build framework",
      "labels": [],
      "created": "2026-12-25",
      "system": "gradle-build"
    },
    {
      "issue": 157,
      "title": "The published POM's SCM connection uses git://, which GitHub no longer serves",
      "labels": [],
      "created": "2026-12-23",
      "system": "gradle-build"
    },
    {
      "issue": 156,
      "title": "Record the system type and adoption state of each system",
      "labels": [],
      "created": "2026-12-13",
      "system": null,
      "unassigned": true
    },
    {
      "issue": 154,
      "title": "README: three statements no longer match the code (spatial index upkeep, the Tech Stack's modules, the server example's thread)",
      "labels": [
        "documentation",
        "type: docs"
      ],
      "created": "2026-11-30",
      "system": "mygametools"
    },
    {
      "issue": 153,
      "title": "Umbrella artifact: the POM description and both jar guards still cover only gametools-core and gametools-net",
      "labels": [
        "type: bug",
        "area: build"
      ],
      "created": "2026-11-30",
      "system": "gametools"
    },
    {
      "issue": 152,
      "title": "SimulationLoop: an exception from World.tick() or onTick ends the loop thread while isRunning stays true",
      "labels": [
        "type: bug"
      ],
      "created": "2026-11-30",
      "system": "gametools-core"
    },
    {
      "issue": 151,
      "title": "GameServer: refusing a handshake that arrives before construction finishes throws on the listener thread",
      "labels": [
        "type: bug",
        "area: networking"
      ],
      "created": "2026-11-30",
      "system": "gametools-net"
    },
    {
      "issue": 150,
      "title": "GameServerRobustnessTest fails on a change that touches no code",
      "labels": [
        "type: bug",
        "area: networking"
      ],
      "created": "2026-11-30",
      "system": "gametools-net"
    },
    {
      "issue": 147,
      "title": "Set a Java floor apart from the toolchain",
      "labels": [],
      "created": "2026-11-21",
      "system": "gradle-build"
    },
    {
      "issue": 146,
      "title": "Log through kotlin-logging instead of slf4j directly",
      "labels": [],
      "created": "2026-11-21",
      "system": "mygametools"
    },
    {
      "issue": 145,
      "title": "release.yml creates a GitHub release on a pushed v* tag, colliding with the release made when a version is published",
      "labels": [
        "type: bug"
      ],
      "created": "2026-11-18",
      "system": null,
      "unassigned": true
    },
    {
      "issue": 142,
      "title": "pages.yml grants pages: write and id-token: write to the build job that runs Gradle",
      "labels": [],
      "created": "2026-11-09",
      "system": null,
      "unassigned": true
    },
    {
      "issue": 133,
      "title": "Define test Level 1 as process-only and add a selective Level-5 testing.uat level",
      "labels": [
        "type: feature",
        "area: build"
      ],
      "created": "2026-10-08",
      "system": "gradle-build"
    },
    {
      "issue": 127,
      "title": "docs(kdoc): fix pre-existing unresolved KDoc links in gametools-core",
      "labels": [
        "type: docs",
        "area: gameobjects",
        "area: spatial"
      ],
      "created": "2026-09-28",
      "system": "gametools-core"
    },
    {
      "issue": 82,
      "title": "Alive.die() relocates a RESPAWN actor before publishing EntityDied",
      "labels": [
        "type: bug",
        "priority: p1",
        "area: gameobjects"
      ],
      "created": "2026-09-22",
      "system": "gametools-core"
    },
    {
      "issue": 81,
      "title": "Projectile damage bypasses Alive.takeDamage, breaking kill credit",
      "labels": [
        "type: bug",
        "priority: p1",
        "area: gameobjects"
      ],
      "created": "2026-09-22",
      "system": "gametools-core"
    },
    {
      "issue": 67,
      "title": "Add IntentSource abstraction for pluggable actor behavior (input/network/AI)",
      "labels": [
        "type: feature"
      ],
      "created": "2026-09-18",
      "system": "gametools-core"
    }
  ],
  "issues": [
    {
      "issue": 1,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-03",
      "closedAt": "2026-09-06",
      "title": "Add Alive.cancelAttack() to allow breaking off an in-progress attack"
    },
    {
      "issue": 2,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-03",
      "closedAt": "2026-09-06",
      "title": "Alive keeps attacking a target that has died or been removed"
    },
    {
      "issue": 3,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-03",
      "closedAt": "2026-09-06",
      "title": "Broadcast snapshots have no stable identity; clients must address objects by list position"
    },
    {
      "issue": 14,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-04",
      "closedAt": "2026-09-04",
      "title": "Upgrade to WebTools 2.0.0b (NAT-traversal handshake)"
    },
    {
      "issue": 18,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-04",
      "closedAt": "2026-09-04",
      "title": "Upgrade to WebTools 2.0.0c (single-socket NAT-traversable data path)"
    },
    {
      "issue": 21,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-05",
      "closedAt": "2026-09-06",
      "title": "Typed event bus for domain events (Phase 0)"
    },
    {
      "issue": 22,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-05",
      "closedAt": "2026-09-06",
      "title": "Deterministic tick: seed the simulation RNG (Phase 0)"
    },
    {
      "issue": 23,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-05",
      "closedAt": "2026-09-06",
      "title": "Opt-in fixed-timestep SimulationLoop (Phase 0)"
    },
    {
      "issue": 31,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-06",
      "closedAt": "2026-09-07"
    },
    {
      "issue": 32,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-06",
      "closedAt": "2026-09-06",
      "title": "Split into gametools-core / gametools-net / umbrella artifact"
    },
    {
      "issue": 39,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-07",
      "closedAt": "2026-09-07",
      "title": "applyTo: a movement command should call off a pending attack (or expose the policy)"
    },
    {
      "issue": 40,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-07",
      "closedAt": "2026-09-08",
      "title": "5.0.0 umbrella `gametools` publishes an empty -sources.jar"
    },
    {
      "issue": 42,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-07",
      "closedAt": "2026-09-12",
      "title": "Model a unit's standing order as a first-class Intent on Actor"
    },
    {
      "issue": 46,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-08",
      "closedAt": "2026-09-13"
    },
    {
      "issue": 47,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-08",
      "closedAt": "2026-09-16"
    },
    {
      "issue": 48,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-08",
      "closedAt": "2026-09-13"
    },
    {
      "issue": 49,
      "state": "OPEN",
      "created": "2026-09-08"
    },
    {
      "issue": 50,
      "state": "OPEN",
      "created": "2026-09-08"
    },
    {
      "issue": 63,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-13",
      "closedAt": "2026-09-13",
      "title": "Actor.nearby, DirectionalProjectile, HomingProjectile hard-coded to Quadtree instead of SpatialIndex"
    },
    {
      "issue": 67,
      "state": "OPEN",
      "created": "2026-09-18"
    },
    {
      "issue": 71,
      "state": "OPEN",
      "created": "2026-09-18"
    },
    {
      "issue": 72,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-19",
      "closedAt": "2026-09-20",
      "title": "API openness review due for gametools-net and gametools-world closed surfaces"
    },
    {
      "issue": 76,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-22",
      "closedAt": "2026-09-28"
    },
    {
      "issue": 77,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-22",
      "closedAt": "2026-10-09"
    },
    {
      "issue": 78,
      "state": "OPEN",
      "created": "2026-09-22"
    },
    {
      "issue": 79,
      "state": "OPEN",
      "created": "2026-09-22"
    },
    {
      "issue": 80,
      "state": "CLOSED",
      "stateReason": "NOT_PLANNED",
      "created": "2026-09-22",
      "closedAt": "2026-10-09"
    },
    {
      "issue": 81,
      "state": "OPEN",
      "created": "2026-09-22"
    },
    {
      "issue": 82,
      "state": "OPEN",
      "created": "2026-09-22"
    },
    {
      "issue": 86,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 87,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 90,
      "state": "CLOSED",
      "stateReason": "COMPLETED",
      "created": "2026-09-24",
      "closedAt": "2026-12-25",
      "closed": true,
      "title": "Phase 0: Foundations (tracking)"
    },
    {
      "issue": 91,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 92,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 93,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 94,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 95,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 96,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 97,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 98,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 99,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 100,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 101,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 102,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 103,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 104,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 105,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 106,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 107,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 108,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 109,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 110,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 111,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 112,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 115,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 116,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 117,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 118,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 119,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 120,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 121,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 122,
      "state": "OPEN",
      "created": "2026-09-24"
    },
    {
      "issue": 124,
      "state": "OPEN",
      "created": "2026-09-28"
    },
    {
      "issue": 127,
      "state": "OPEN",
      "created": "2026-09-28"
    },
    {
      "issue": 128,
      "state": "OPEN",
      "created": "2026-09-28"
    },
    {
      "issue": 129,
      "state": "OPEN",
      "created": "2026-09-28"
    },
    {
      "issue": 132,
      "state": "OPEN",
      "created": "2026-10-07"
    },
    {
      "issue": 133,
      "state": "OPEN",
      "created": "2026-10-08"
    },
    {
      "issue": 142,
      "state": "OPEN",
      "created": "2026-11-09"
    },
    {
      "issue": 145,
      "state": "OPEN",
      "created": "2026-11-18"
    },
    {
      "issue": 146,
      "state": "OPEN",
      "created": "2026-11-21"
    },
    {
      "issue": 147,
      "state": "OPEN",
      "created": "2026-11-21"
    },
    {
      "issue": 150,
      "state": "OPEN",
      "created": "2026-11-30"
    },
    {
      "issue": 151,
      "state": "OPEN",
      "created": "2026-11-30"
    },
    {
      "issue": 152,
      "state": "OPEN",
      "created": "2026-11-30"
    },
    {
      "issue": 153,
      "state": "OPEN",
      "created": "2026-11-30"
    },
    {
      "issue": 154,
      "state": "OPEN",
      "created": "2026-11-30"
    },
    {
      "issue": 156,
      "state": "OPEN",
      "created": "2026-12-13"
    },
    {
      "issue": 157,
      "state": "OPEN",
      "created": "2026-12-23"
    },
    {
      "issue": 162,
      "state": "OPEN",
      "created": "2026-12-25"
    },
    {
      "issue": 163,
      "state": "OPEN",
      "created": "2026-12-25"
    },
    {
      "issue": 164,
      "state": "OPEN",
      "created": "2026-12-25"
    },
    {
      "issue": 165,
      "state": "OPEN",
      "created": "2026-12-25"
    },
    {
      "issue": 166,
      "state": "OPEN",
      "created": "2026-12-25"
    },
    {
      "issue": 168,
      "state": "OPEN",
      "created": "2026-12-29"
    }
  ]
}
);
