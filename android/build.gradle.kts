allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }

    configurations.all {
        resolutionStrategy.eachDependency {
            if (requested.group == "com.github.tangem.tangem-sdk-android") {
                useTarget(
                    mapOf(
                        "group" to "com.github.Tangem.tangem-sdk-android",
                        "name" to requested.name,
                        "version" to requested.version,
                    ),
                )
            }
        }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    if (project.projectDir.toPath().root == rootProject.projectDir.toPath().root) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }

    @Suppress("UnstableApiUsage")
    if (name == "tangem_sdk") {
        afterEvaluate {
            extensions.configure<com.android.build.gradle.LibraryExtension> {
                namespace = "com.tangem.tangem_sdk"
                // The published plugin still targets android-33; modern AndroidX
                // dependencies pull in AARs that require a newer compileSdk.
                compileSdk = 36
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
