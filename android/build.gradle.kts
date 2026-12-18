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

subprojects {
    val projectDrive = project.projectDir.absolutePath.substringBefore(":")
    val rootBuildDrive = newBuildDir.asFile.absolutePath.substringBefore(":")
    
    if (projectDrive.equals(rootBuildDrive, ignoreCase = true)) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    } else {
        // Keep build dir on the same drive to avoid AGP generateDebugUnitTestConfig crash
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
