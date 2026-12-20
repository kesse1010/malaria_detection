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

// THE "ONCE AND FOR ALL" FIX: Unify JVM Target to 17 across all Java and Kotlin tasks
subprojects {
    tasks.configureEach {
        // 1. Force Java compiler tasks to 17
        if (this.javaClass.name.contains("JavaCompile")) {
            try {
                val setSource = this.javaClass.getMethod("setSourceCompatibility", String::class.java)
                val setTarget = this.javaClass.getMethod("setTargetCompatibility", String::class.java)
                setSource.invoke(this, "17")
                setTarget.invoke(this, "17")
            } catch (e: Exception) {
                try {
                    // Fallback for different method signatures
                    val setSource = this.javaClass.getMethod("setSourceCompatibility", Any::class.java)
                    val setTarget = this.javaClass.getMethod("setTargetCompatibility", Any::class.java)
                    setSource.invoke(this, "17")
                    setTarget.invoke(this, "17")
                } catch (e2: Exception) {}
            }
        }

        // 2. Force Kotlin compiler tasks to 17 (Handles both Kotlin 1.x and 2.x)
        if (this.javaClass.name.contains("KotlinCompile")) {
            try {
                // Try modern Kotlin 2.x style (compilerOptions.jvmTarget)
                val getCompilerOptions = this.javaClass.getMethod("getCompilerOptions")
                val compilerOptions = getCompilerOptions.invoke(this)
                val getJvmTarget = compilerOptions.javaClass.getMethod("getJvmTarget")
                val jvmTargetProperty = getJvmTarget.invoke(compilerOptions)
                
                // Get JvmTarget.JVM_17 enum safely
                val jvmTargetClass = Class.forName("org.jetbrains.kotlin.gradle.dsl.JvmTarget")
                val jvm17 = jvmTargetClass.getField("JVM_17").get(null)
                
                // Set the property value (works on Property<JvmTarget>)
                val setMethod = jvmTargetProperty.javaClass.getMethod("set", Any::class.java)
                setMethod.invoke(jvmTargetProperty, jvm17)
            } catch (e: Exception) {
                try {
                    // Fallback for older Kotlin 1.x plugins (kotlinOptions.jvmTarget)
                    val getKotlinOptions = this.javaClass.getMethod("getKotlinOptions")
                    val kotlinOptions = getKotlinOptions.invoke(this)
                    val setJvmTarget = kotlinOptions.javaClass.getMethod("setJvmTarget", String::class.java)
                    setJvmTarget.invoke(kotlinOptions, "17")
                } catch (e2: Exception) {}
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
