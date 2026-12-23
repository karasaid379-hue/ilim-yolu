import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Üç derleme politikası (docs/15-yayin.md). ILIM_DERLEME ortam değişkeni:
//   (boş)    yerel: debug imzası (`flutter run --release` dahil)
//   deneme   yapay içerik, `.deneme` kimliği, depo dışındaki test anahtarı
//   yayin    gerçek yayın: upload key zorunlu, yoksa derleme durur
// deneme ve yayin kiplerini tool/yayin_derle.sh kurar.
fun ortam(ad: String): String =
    providers.environmentVariable(ad).orNull?.trim().orEmpty()

val ilimDerleme = ortam("ILIM_DERLEME")
if (ilimDerleme !in setOf("", "deneme", "yayin")) {
    throw GradleException("ILIM_DERLEME yalnız 'deneme' ya da 'yayin' olabilir")
}

// Flutter, --dart-define değerlerini base64 ve virgülle geçirir.
val dartTanimlari: List<String>? =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.filter { it.isNotEmpty() }
        ?.map { String(Base64.getDecoder().decode(it)) }
if (dartTanimlari != null) {
    // Deneme paketini kabul eden derleme sabiti yalnız deneme kimliğiyle çıkar.
    val denemeTanimi = "ILIM_DENEME=true" in dartTanimlari
    if (denemeTanimi != (ilimDerleme == "deneme")) {
        throw GradleException(
            "ILIM_DENEME tanımı ile ILIM_DERLEME=deneme birlikte verilmeli " +
                "(yalnız tool/yayin_derle.sh --deneme)",
        )
    }
}

// Değerler günlüğe yazılmaz; eksik olanın yalnız adı söylenir.
fun imzaDegeri(ad: String): String =
    ortam(ad).ifEmpty { throw GradleException("İmza için $ad gerekli; debug imzasına düşülmez") }

// Flutter'ın kendi kütüphaneleri yalnız hedef ABI'ler için paketlenir; eklentiler
// (ör. jni) bütün ABI'leri getirir. Yarım ABI klasörü kalmasın diye hedef
// dışındakiler paketten çıkarılır.
val abiler = mapOf(
    "android-arm" to "armeabi-v7a",
    "android-arm64" to "arm64-v8a",
    "android-x64" to "x86_64",
)
val paketlenenAbiler: Set<String> =
    (project.findProperty("target-platform") as String?)
        ?.split(",")
        ?.mapNotNull { abiler[it.trim()] }
        ?.toSet()
        ?.ifEmpty { null }
        ?: abiler.values.toSet()

android {
    namespace = "org.ilimyolu.ilim_yolu"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "org.ilimyolu.ilim_yolu"
        if (ilimDerleme == "deneme") {
            applicationIdSuffix = ".deneme"
        }
        // Açık sabit (A7): değişiklik bilinçli olsun; tool/manifest_kontrol.sh denetler.
        minSdk = 24
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (ilimDerleme.isNotEmpty()) {
            create("ilim") {
                val on = if (ilimDerleme == "yayin") "ILIM_UPLOAD" else "ILIM_DENEME"
                // Yalnız paketleme görevleri imza ister; yardımcı görevler
                // (manifest, bundletool sınıf yolu) anahtarsız koşabilir.
                if (dartTanimlari != null) {
                    storeFile = file(imzaDegeri("${on}_KEYSTORE"))
                    storePassword = imzaDegeri("${on}_KEYSTORE_PASSWORD")
                    keyAlias = imzaDegeri("${on}_KEY_ALIAS")
                    keyPassword = imzaDegeri("${on}_KEY_PASSWORD")
                }
            }
        }
    }

    buildTypes {
        release {
            // Yerelde debug imzası: `flutter run --release` çalışsın. Yayın ve
            // deneme kiplerinde debug imzasına düşülmez.
            signingConfig = signingConfigs.getByName(if (ilimDerleme.isEmpty()) "debug" else "ilim")
        }
    }

    if (ilimDerleme == "deneme") {
        sourceSets.getByName("release").manifest.srcFile("src/deneme/AndroidManifest.xml")
    }

    packaging {
        jniLibs {
            excludes +=
                (setOf("armeabi-v7a", "arm64-v8a", "x86_64", "x86", "riscv64") - paketlenenAbiler)
                    .map { "lib/$it/**" }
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

// tool/16kb_kontrol.sh ve tool/yayin_denetle.sh: AGP'nin kendi sınıf yükleyicisindeki
// (yani Gradle önbelleğinden zaten çözülmüş) bundletool sınıf yolunu yazar. Ayrı
// indirme ve ayrı sürüm seçimi yoktur.
tasks.register("ilimBundletoolSinifYolu") {
    val cikti = providers.gradleProperty("ilimCikti")
    doLast {
        val yukleyici =
            Class.forName("com.android.tools.build.bundletool.BundleToolMain").classLoader
                as java.net.URLClassLoader
        file(cikti.get()).writeText(
            yukleyici.urLs.joinToString("\n") { File(it.toURI()).absolutePath },
        )
    }
}
