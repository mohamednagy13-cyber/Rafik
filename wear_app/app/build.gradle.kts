import java.util.Properties

plugins {
    id("com.android.application")
}

val phoneApp = rootProject.file("../flutter_app")

// "4.3.0+22" in the phone app's pubspec.yaml.
val phoneVersion = File(phoneApp, "pubspec.yaml").readLines()
    .first { it.startsWith("version:") }
    .substringAfter(":").trim()

// The watch app must be signed with the phone app's key, or the two cannot talk.
val keystoreProperties = Properties()
val keystorePropertiesFile = File(phoneApp, "android/key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.umrahduas.umrah_duas"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // The same application as the phone app, for another kind of device.
        applicationId = "com.umrahduas.umrah_duas"
        minSdk = 30 // Wear OS 3
        targetSdk = 35
        versionName = phoneVersion.substringBefore("+")
        // Play needs a different code for each bundle of one application.
        versionCode = 100_000 + phoneVersion.substringAfter("+").toInt()
    }

    bundle {
        // The language comes from the phone app, not from the watch.
        language {
            enableSplit = false
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            // Relative paths in key.properties start at the phone's app module.
            storeFile = keystoreProperties.getProperty("storeFile")
                ?.let { File(phoneApp, "android/app").resolve(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (keystorePropertiesFile.exists()) "release" else "debug",
            )
        }
    }
}

/** Copies files the phone app owns, so that both apps are built from one copy. */
abstract class CopyFromPhone : DefaultTask() {
    @get:Internal
    abstract val phoneDir: DirectoryProperty

    @get:Input
    abstract val patterns: ListProperty<String>

    @get:InputFiles
    @get:PathSensitive(PathSensitivity.RELATIVE)
    val sources: FileTree
        get() = phoneDir.get().asFileTree.matching { include(patterns.get()) }

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @get:Inject
    abstract val files: FileSystemOperations

    @TaskAction
    fun copy() {
        files.sync {
            from(sources)
            into(outputDir)
        }
    }
}

val phoneMain = File(phoneApp, "android/app/src/main")

val copyPhoneKotlin = tasks.register<CopyFromPhone>("copyPhoneKotlin") {
    phoneDir.set(File(phoneMain, "kotlin"))
    patterns.set(listOf("**/PrayerTimeEngine.kt", "**/AppLanguage.kt"))
}

val copyPhoneRes = tasks.register<CopyFromPhone>("copyPhoneRes") {
    phoneDir.set(File(phoneMain, "res"))
    patterns.set(
        listOf(
            "values*/strings.xml",
            "drawable/ic_launcher_*.xml",
            "mipmap-*/ic_launcher.*",
            "drawable-*/ic_launcher_foreground.png",
        ),
    )
}

androidComponents {
    onVariants { variant ->
        variant.sources.kotlin
            ?.addGeneratedSourceDirectory(copyPhoneKotlin, CopyFromPhone::outputDir)
        variant.sources.res
            ?.addGeneratedSourceDirectory(copyPhoneRes, CopyFromPhone::outputDir)
    }
}

dependencies {
    implementation("androidx.activity:activity:1.9.3")
    implementation("androidx.core:core:1.13.1")
    implementation("androidx.wear:wear:1.3.0")
    implementation("androidx.wear:wear-ongoing:1.0.0")
    implementation("com.google.android.gms:play-services-wearable:19.0.0")
    testImplementation("junit:junit:4.13.2")
}
