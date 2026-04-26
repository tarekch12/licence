import com.android.build.api.dsl.ApplicationExtension
import com.android.build.api.dsl.LibraryExtension
import org.gradle.api.Project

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
}
subprojects {
    project.evaluationDependsOn(":app")
}

val enforcedNdkVersion = "27.0.12077973"

fun Project.enforceNdkVersion() {
    val applyNdkVersion = {
        extensions.findByType(ApplicationExtension::class.java)?.ndkVersion = enforcedNdkVersion
        extensions.findByType(LibraryExtension::class.java)?.ndkVersion = enforcedNdkVersion
    }

    if (state.executed) {
        applyNdkVersion()
    } else {
        afterEvaluate {
            applyNdkVersion()
        }
    }
}

subprojects {
    enforceNdkVersion()
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
