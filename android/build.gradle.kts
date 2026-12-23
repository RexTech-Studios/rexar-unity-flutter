allprojects {
    repositories {
        google()
        mavenCentral()
        // Lets unityLibrary find its local .aar files (ARCore, ARPresto, ...).
        flatDir {
            dirs(file("${rootProject.projectDir}/unityLibrary/libs"))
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
    if (project.name == "unityLibrary") {
        // Unity regenerates proguard-unity.txt with -ignorewarnings, which AGP 9+ rejects
        // in consumerProguardFiles. Strip it automatically so re-exports don't break builds.
        afterEvaluate {
            val proguardFile = project.file("proguard-unity.txt")
            if (proguardFile.exists()) {
                val lines = proguardFile.readLines()
                val filtered = lines.filterNot { it.trim() == "-ignorewarnings" }
                if (filtered.size != lines.size) {
                    proguardFile.writeText(filtered.joinToString("\n") + "\n")
                }
            }
        }
    }
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
