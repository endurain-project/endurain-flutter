allprojects {
    repositories {
        // Flutter's engine artifacts (io.flutter) are only published to the
        // repository the Flutter Gradle plugin adds after these. Excluding the
        // group keeps Gradle from asking Google and Maven Central for them on
        // every build once its 24-hour "not found" cache expires; a rate-limit
        // reply (429) from either would otherwise fail the whole build.
        google {
            content { excludeGroup("io.flutter") }
        }
        mavenCentral {
            content { excludeGroup("io.flutter") }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
