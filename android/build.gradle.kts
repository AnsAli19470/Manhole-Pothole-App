plugins {
  // ...

  // Add the dependency for the Google services Gradle plugin
  id("com.google.gms.google-services") version "4.4.4" apply false

}
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Fix: inject missing namespace for any plugin that doesn't declare one.
// Required by AGP 8.x+ — affects older pub.dev packages like tflite_flutter.
subprojects {
    afterEvaluate {
        val androidExt = extensions.findByType(com.android.build.gradle.BaseExtension::class.java)
        if (androidExt != null && androidExt.namespace == null) {
            androidExt.namespace = group.toString().ifEmpty { name }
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
