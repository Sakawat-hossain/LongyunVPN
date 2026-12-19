allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

val newBuildRoot = newBuildDir.asFile.toPath().toAbsolutePath().normalize().root

subprojects {
    val projectRoot = project.projectDir.toPath().toAbsolutePath().normalize().root

    if (projectRoot != null &&
        newBuildRoot != null &&
        projectRoot.toString().equals(newBuildRoot.toString(), ignoreCase = true)
    ) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    } else {
        // Keep build dir on the same drive to avoid AGP generateDebugUnitTestConfig crash
        // when pub-cache plugins live on a different Windows drive (e.g. C:\ vs D:\).
        val fallbackBuildDir = project.layout.projectDirectory.dir("build")
        project.layout.buildDirectory.value(fallbackBuildDir)

        project.ext.set("kotlin.incremental", false)
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
