# Smart Lamp - Android Build Guide

## 🚀 Quick Start

### Run in Debug Mode
```bash
flutter run
```

### Build APK (Debug)
```bash
flutter build apk --debug
```

### Build APK (Release)
```bash
flutter build apk --release
```

### Build App Bundle (untuk Play Store)
```bash
flutter build appbundle --release
```

---

## 📱 Android Requirements

### Minimum Requirements
- **Android Version:** 5.0 (API 21) atau lebih tinggi
- **Storage:** ~50 MB
- **Internet:** Diperlukan untuk koneksi MQTT

### Recommended
- **Android Version:** 8.0 (API 26) atau lebih tinggi
- **RAM:** 2 GB atau lebih

---

## ✅ Permissions yang Digunakan

Aplikasi memerlukan permissions berikut (sudah dikonfigurasi di AndroidManifest.xml):

1. **INTERNET** - Untuk koneksi MQTT ke broker
2. **ACCESS_NETWORK_STATE** - Untuk cek status koneksi
3. **WAKE_LOCK** - Untuk keep-alive MQTT connection

---

## 🔧 Build Configuration

### Gradle Settings (build.gradle.kts)

```kotlin
android {
    compileSdk = 34
    
    defaultConfig {
        applicationId = "com.example.smartlamp"
        minSdk = 21          // Android 5.0+
        targetSdk = 34       // Android 14
        versionCode = 1
        versionName = "1.0.0"
        multiDexEnabled = true
    }
}
```

### AndroidManifest.xml

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    
    <application
        android:label="Smart Lamp"
        android:usesCleartextTraffic="true">
        ...
    </application>
</manifest>
```

---

## 📦 Install APK

### Via USB Cable (ADB)
```bash
# Enable USB Debugging di Android
# Connect phone via USB
flutter install
```

### Via File Manager
1. Build APK: `flutter build apk --release`
2. APK location: `build/app/outputs/flutter-apk/app-release.apk`
3. Copy ke phone
4. Install (enable "Install from Unknown Sources")

---

## 🐛 Troubleshooting

### Error: "Cleartext HTTP traffic not permitted"
**Solution:** Sudah ditambahkan `android:usesCleartextTraffic="true"` di AndroidManifest.xml

### Error: "Permission denied for INTERNET"
**Solution:** Pastikan `<uses-permission android:name="android.permission.INTERNET" />` ada di AndroidManifest.xml

### Error: "Failed to connect to MQTT broker"
**Checklist:**
- [ ] Internet connected di Android
- [ ] Firewall tidak block port 1883
- [ ] Broker `broker.hivemq.com` accessible
- [ ] Coba ping broker dari browser

### App crash on startup
**Solution:**
```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

### Gradle build error
**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter run
```

---

## 🔐 Release Build (Signed APK)

### Generate Keystore
```bash
keytool -genkey -v -keystore smartlamp-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias smartlamp
```

### Configure Signing (android/key.properties)
```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=smartlamp
storeFile=path/to/smartlamp-keystore.jks
```

### Update build.gradle.kts
```kotlin
// Load keystore
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
    
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```

### Build Signed APK
```bash
flutter build apk --release
```

---

## 📊 APK Size Optimization

### Current optimizations:
- ✅ Proguard enabled for minification
- ✅ Resource shrinking enabled
- ✅ Split APKs by ABI

### Build split APKs (smaller size):
```bash
flutter build apk --split-per-abi
```

Output:
- `app-armeabi-v7a-release.apk` (~20 MB) - untuk kebanyakan Android
- `app-arm64-v8a-release.apk` (~22 MB) - untuk Android 64-bit
- `app-x86_64-release.apk` (~25 MB) - untuk emulator

---

## 🧪 Testing

### Debug Mode
```bash
flutter run --debug
```
- Hot reload enabled
- Debug info available
- Larger APK size

### Profile Mode
```bash
flutter run --profile
```
- Performance testing
- No debug overhead
- Still debuggable

### Release Mode
```bash
flutter run --release
```
- Full optimizations
- No debugging
- Production performance

---

## 📱 Device Compatibility

### Tested Devices
- ✅ Android 5.0 - 14 (API 21-34)
- ✅ Phone & Tablet
- ✅ ARM & ARM64 architecture

### Known Issues
- ⚠️ Android 4.x tidak didukung (min API 21)
- ⚠️ Emulator x86 perlu system image with Google APIs

---

## 🌐 Network Requirements

### MQTT Broker
- **Default:** broker.hivemq.com:1883
- **Protocol:** TCP (non-SSL)
- **Firewall:** Port 1883 harus open

### ESP32 Requirements
- ESP32 dan Android harus bisa akses broker yang sama
- Bisa di network berbeda (public broker)
- Atau sama network (local broker)

---

## 📄 App Info

- **Package Name:** com.example.smartlamp
- **Version:** 1.0.0
- **Target SDK:** Android 14 (API 34)
- **Min SDK:** Android 5.0 (API 21)

---

## 🔗 Useful Commands

```bash
# Check connected devices
flutter devices
adb devices

# Install to specific device
flutter install -d <device-id>

# Check app logs
flutter logs
adb logcat | grep flutter

# Uninstall app
adb uninstall com.example.smartlamp

# Clear app data
adb shell pm clear com.example.smartlamp

# Take screenshot
adb shell screencap -p /sdcard/screen.png
adb pull /sdcard/screen.png
```

---

## 📞 Support

Jika ada masalah:
1. Check `flutter doctor`
2. Check Android SDK installed
3. Check USB debugging enabled
4. Try `flutter clean && flutter pub get`
5. Check logcat for errors: `adb logcat`

**Happy Building! 📱✨**
