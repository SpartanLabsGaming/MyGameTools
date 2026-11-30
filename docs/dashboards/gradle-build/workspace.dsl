// gradle-build — the Gradle build: C4 model as code (Structurizr DSL). Source of truth for the structure shown on the board beside it.
// As-is at MyGameTools master 25959c5 (2026-11-23): Gradle 9.7.1, the settings with the foojay toolchain resolver 1.0.0, the root project that aggregates the modules' Dokka 2.2.0 reference, and the included build-logic build with its two convention plugins, its five set-selected test tasks and the game server's port lock. The build has no version and publishes nothing of its own. Code is authoritative on any conflict.
workspace "MyGameTools" "GameTools, a Kotlin/JVM engine layer for 2D multiplayer games, published to Maven Central and built by one Gradle build." {

    !identifiers hierarchical

    model {
        maintainer = person "Maintainer" "Builds, tests and publishes the modules with the Gradle wrapper; publishing to Maven Central is run by hand."
        central = softwareSystem "Maven Central" "Hosts the io.github.spartanlabsgaming artifacts and serves the build's dependencies and plugin markers." "External"
        portal = softwareSystem "Gradle Plugin Portal" "Serves the foojay settings plugin and, with Maven Central, the plugins the settings and build-logic resolve." "External"
        actions = softwareSystem "GitHub Actions" "Runs the repository's three workflows: ci.yml on a push or pull request to master, release.yml on a v* tag, pages.yml on a push to master." "External"
        generaltools = softwareSystem "GeneralTools" "Spartan Laboratories' shared utilities; every module's api dependency at 2.2.0, put there by the convention plugin." "External"

        gametools = softwareSystem "MyGameTools" "GameTools, published to Maven Central as the gametools umbrella, gametools-core and gametools-net, with gametools-world new and unreleased." {
            core = container "gametools-core" "The object model and simulation. Its build file applies gametools.published-library, sets its coordinates at 5.1.0 and opts its own test compilation into ExperimentalGameToolsApi." "Kotlin/JVM library · 5.1.0"
            net = container "gametools-net" "The UDP GameServer. Its build file applies gametools.published-library, adds gametools-core and WebTools 2.0.0c as api and sets its coordinates at 5.1.0." "Kotlin/JVM library · 5.1.0"
            world = container "gametools-world" "The map and its zones. Its build file applies gametools.published-library, adds gametools-core as api, sets its coordinates at 5.1.0 and opts its own test compilation into ExperimentalGameToolsApi." "Kotlin/JVM library · 5.1.0 unreleased"
            umbrella = container "gametools" "The umbrella: no source. Its build file applies gametools.published-library, re-exports the three modules through api, folds their sources and Dokka pages into its own jars and adds two jar guards to check." "Kotlin/JVM artifact · 5.1.0"

            build = container "Gradle build" "Builds, tests and publishes every module: the wrapper, the settings, the root project that aggregates the API reference, and the included build-logic build with its convention plugins. Publishes nothing of its own." "Gradle 9.7.1 · Kotlin 2.2.0 · Java toolchain 23" "Internal" {
                // ---- what a module build file or a maintainer uses: the plugin ids, the set tasks, the reference ----
                kotlinLibrary = component "gametools.kotlin-library" "Applies java-library, Kotlin/JVM 2.2.0 and the serialization plugin on the Java 23 toolchain; GeneralTools 2.2.0, kotlinx-serialization-json 1.7.3 and slf4j-api 2.0.16 as api; kotlin-test and logback-classic 1.5.18 for tests; test on the JUnit Platform with the port lock; the five set tasks." "precompiled script plugin" "Public"
                publishedLibrary = component "gametools.published-library" "Applies gametools.kotlin-library, Dokka 2.2.0 and vanniktech maven-publish 0.36.0: publishToMavenCentral, signAllPublications, a sources jar and a javadoc jar of the module's Dokka output, the shared POM and the Dokka theme. Each module adds its own coordinates and POM name." "precompiled script plugin" "Public"
                setTasks = component "Set tasks" "componentTest, integrationTest, deterministicTest, e2eTest and nonfunctionalTest over each module's test source set, each selecting com.spartanlabs.gaming.testing.<set>.* and passing when nothing matches; none is part of check." "Gradle Test tasks" "Public"
                apiDocs = component "API reference" "Dokka 2.2.0 in its V2 plugin mode on each published module, whose output is its javadoc jar; the root project aggregates gametools-core, gametools-net and gametools-world into one publication, themed with the repository's stylesheet and logos." "Dokka · Gradle tasks · build output" "Public"

                // ---- internals ----
                wrapper = component "Gradle wrapper" "gradlew, gradlew.bat and gradle/wrapper pin Gradle 9.7.1 and validate the distribution URL." "Gradle 9.7.1" "Internal"
                gradleProps = component "gradle.properties" "Sets the official Kotlin code style and opts into Dokka's V2 Gradle plugin mode, with its warning off." "Gradle properties" "Internal"
                settings = component "settings.gradle.kts" "Names the Kotlin, serialization and Dokka plugin versions once, applies foojay-resolver-convention 1.0.0, resolves dependencies from Maven Central, names the root project MyGameTools, includes build-logic and the four modules." "Gradle Kotlin DSL" "Internal"
                root = component "build.gradle.kts" "Holds no source: applies the two Kotlin plugins with apply false, so Dokka shares their plugin classloader, and Dokka, which aggregates the three content modules under the module name GameTools." "Gradle Kotlin DSL" "Internal"
                logicBuild = component "build-logic build" "An included kotlin-dsl build: four plugin markers at literal versions, JUnit 5.11.4 and Gradle TestKit for its tests, its integrationTest task and a test task that excludes the TestKit classes." "Gradle included build · unpublished" "Internal"
                portsLock = component "GameServerPortsLock" "A single-permit build service, registered once per build as gameServerPortsLock: every task that starts a GameServer uses it, so Gradle runs no two of them at once." "Gradle BuildService · Kotlin · default package" "Internal"
                testkit = component "TestKit tests" "UmbrellaArtifactAggregationTest and UmbrellaVerifyTaskContractTest in gametools.testing.integration: a nested build of the real repository's umbrella and module jars, and throwaway projects that prove the umbrella's two guards fail." "test sources · Gradle TestKit" "Internal"
            }
        }

        // ---- as built ----
        maintainer -> gametools.build.wrapper "Runs ./gradlew build, a set task, dokkaGeneratePublicationHtml and, by hand, publishAndReleaseToMavenCentral"
        maintainer -> gametools.build.testkit "Runs ./gradlew :build-logic:integrationTest"
        actions -> gametools.build.wrapper "ci.yml's five jobs, release.yml's verify job and pages.yml run ./gradlew on JDK 23"
        gametools.build.wrapper -> gametools.build.settings "Starts Gradle 9.7.1 on the settings"
        gametools.build.gradleProps -> gametools.build.apiDocs "Puts Dokka in its V2 plugin mode"
        gametools.build.settings -> gametools.build.logicBuild "includeBuild(build-logic)"
        gametools.build.settings -> portal "Resolves foojay-resolver-convention 1.0.0 and the plugin versions it names"
        gametools.build.settings -> gametools.core "Includes"
        gametools.build.settings -> gametools.net "Includes"
        gametools.build.settings -> gametools.world "Includes"
        gametools.build.settings -> gametools.umbrella "Includes"
        gametools.build.logicBuild -> central "Resolves its plugin markers and test libraries from Maven Central and the Plugin Portal"
        gametools.build.logicBuild -> gametools.build.kotlinLibrary "Compiles, with its plugin markers on the classpath"
        gametools.build.logicBuild -> gametools.build.publishedLibrary "Compiles"
        gametools.build.logicBuild -> gametools.build.portsLock "Compiles"
        gametools.build.logicBuild -> gametools.build.testkit "Registers integrationTest for them; test excludes their package"
        gametools.build.publishedLibrary -> gametools.build.kotlinLibrary "Applies"
        gametools.build.kotlinLibrary -> gametools.build.setTasks "Registers the five set tasks over the test source set"
        gametools.build.kotlinLibrary -> gametools.build.portsLock "Registers gameServerPortsLock, one permit; test uses it"
        gametools.build.setTasks -> gametools.build.portsLock "integrationTest, e2eTest and nonfunctionalTest use it"
        gametools.build.kotlinLibrary -> generaltools "Puts GeneralTools 2.2.0 on every module's api"
        gametools.build.publishedLibrary -> central "Publishes signed artifacts: publishToMavenCentral, signAllPublications"
        gametools.build.publishedLibrary -> gametools.build.apiDocs "Applies Dokka to each module; its output is the javadoc jar"
        gametools.build.root -> gametools.build.apiDocs "Aggregates gametools-core, gametools-net and gametools-world"
        gametools.build.publishedLibrary -> gametools.core "Configures: applied by id in its plugins block"
        gametools.build.publishedLibrary -> gametools.net "Configures: applied by id in its plugins block"
        gametools.build.publishedLibrary -> gametools.world "Configures: applied by id in its plugins block"
        gametools.build.publishedLibrary -> gametools.umbrella "Configures: applied by id in its plugins block"
        gametools.build.testkit -> gametools.umbrella "Builds its jars and runs its two guards in a nested build of the repository"
        actions -> gametools.build.apiDocs "pages.yml deploys the aggregated reference at /api/ of the project site"
    }

    views {
        systemContext gametools "Context" "MyGameTools, its maintainer and the services the build reaches." {
            include *
            autoLayout lr
        }
        container gametools "Containers" "The four modules and the Gradle build that configures them." {
            include *
            autoLayout lr
        }
        component gametools.build "Components" "The Gradle build as built at 25959c5." {
            include *
            autoLayout tb
        }
        dynamic gametools.build "SetTaskRun" "How ./gradlew integrationTest configures and runs a module's set task, as built at 25959c5." {
            maintainer -> gametools.build.wrapper "./gradlew integrationTest"
            gametools.build.wrapper -> gametools.build.settings "Gradle 9.7.1 evaluates the settings"
            gametools.build.settings -> gametools.build.logicBuild "includeBuild(build-logic), compiled on first use"
            gametools.build.publishedLibrary -> gametools.net "plugins { id(gametools.published-library) }"
            gametools.build.publishedLibrary -> gametools.build.kotlinLibrary "applies Kotlin/JVM, toolchain 23 and the shared api"
            gametools.build.kotlinLibrary -> gametools.build.setTasks "registers componentTest … nonfunctionalTest"
            gametools.build.setTasks -> gametools.build.portsLock "integrationTest takes the one permit"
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
