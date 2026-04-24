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
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    plugins.withId("com.android.application") {
        configureAndroidProject(project)
    }
    plugins.withId("com.android.library") {
        configureAndroidProject(project)
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

fun configureAndroidProject(project: Project) {
    val android = project.extensions.getByType<com.android.build.gradle.BaseExtension>()
    android.compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
