import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { stream ->
        keystoreProperties.load(stream)
    }
}

fun keystoreValue(key: String): String = (keystoreProperties.getProperty(key) ?: "").trim()

val hasReleaseSigning =
    keystoreValue("storeFile").isNotEmpty() &&
    keystoreValue("storePassword").isNotEmpty() &&
    keystoreValue("keyAlias").isNotEmpty() &&
    keystoreValue("keyPassword").isNotEmpty()

val luminousApplicationId = "com.devluo.luminous"
val jpushAppKey = providers.gradleProperty("JPUSH_APP_KEY")
    .orElse(providers.environmentVariable("JPUSH_APP_KEY"))
    .orElse("")
// App Links 深链域名，与 Dart 侧 LUMINOUS_DEEP_LINK_HOST 保持一致。
// 未提供时用占位域名：assetlinks.json 未就绪，Android 会退回自定义 scheme。
val deepLinkHost = providers.gradleProperty("DEEP_LINK_HOST")
    .orElse(providers.environmentVariable("DEEP_LINK_HOST"))
    .orElse("luminous.invalid")
// 自定义 scheme 兜底，与 Dart 侧 LUMINOUS_DEEP_LINK_SCHEME 保持一致。
// 留空时退化为与 applicationId 同构的反向域名 scheme。
val deepLinkScheme = providers.gradleProperty("DEEP_LINK_SCHEME")
    .orElse(providers.environmentVariable("DEEP_LINK_SCHEME"))
    .orElse(luminousApplicationId)

android {
    namespace = "com.devluo.luminous"
    // permission_handler_android 13.x 的 AAR 声明了 minCompileSdk=37，低于它的
    // 直接失败（:app:checkReleaseAarMetadata）。Flutter 3.50 的默认值是 36，
    // 所以取两者较大值：插件再往上抬也不用再改这里，Flutter 升到 37+ 后本行
    // 自然失效于 maxOf 的另一侧。
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = luminousApplicationId
        manifestPlaceholders["JPUSH_PKGNAME"] = luminousApplicationId
        manifestPlaceholders["JPUSH_APPKEY"] = jpushAppKey.get()
        manifestPlaceholders["JPUSH_CHANNEL"] = "developer-default"
        manifestPlaceholders["deepLinkHost"] = deepLinkHost.get()
        manifestPlaceholders["deepLinkScheme"] = deepLinkScheme.get()
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // ABI selection belongs to the Flutter tool, never to `abiFilters` here:
        //  - fat APK: the Flutter Gradle plugin clears `abiFilters` and installs its
        //    own PLATFORM_ABI_LIST, so a value declared here is overwritten anyway;
        //  - `--split-per-abi`: a non-empty `abiFilters` conflicts with the ABI
        //    splits configuration (see `configureAbis` in FlutterPlugin.kt, whose
        //    comment warns that abiFilters "would break builds when
        //    --splits-per-abi is used due to conflicting configuration").
        // Build per-ABI APKs with `flutter build apk --release --split-per-abi`,
        // optionally narrowing the set with `--target-platform android-arm64`.
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(keystoreValue("storeFile"))
                storePassword = keystoreValue("storePassword")
                keyAlias = keystoreValue("keyAlias")
                keyPassword = keystoreValue("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Keep local release runnable; use real release key when key.properties is provided.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // NOTE: no ABI pruning here, and no packagingOptions block either.
            // `variant.packaging.jniLibs.excludes` is variant-scoped, not
            // output-scoped: with `--split-per-abi` it applies to every split APK of
            // the variant, so excluding `lib/x86_64/**` deleted the x86_64 split's own
            // libflutter.so/libapp.so and shipped an APK containing no Flutter engine
            // at all ("Could not find 'libflutter.so'. Looked for: [x86_64,
            // arm64-v8a], but only found: []", crash in MainActivity.onCreate).
            // ABI selection is owned by the Flutter tool: fat APK by default,
            // per-ABI APKs via `--split-per-abi`.
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.core:core-splashscreen:1.0.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
