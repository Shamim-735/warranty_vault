$ErrorActionPreference = "Stop"

# 0. Generate Android/Web platform folders automatically if this is a fresh unzip
if (-not (Test-Path "android")) {
  flutter create . --project-name warranty_vault --org com.warrantyvault
}

# 1. Disable Kotlin incremental cache across drives (D:\ vs F:\)
$gradleProps = "android\gradle.properties"
if (Test-Path $gradleProps) {
  $gp = [System.IO.File]::ReadAllText($gradleProps)
  if ($gp -notmatch "kotlin\.incremental=false") {
    $gp = $gp.TrimEnd() + "`nkotlin.incremental=false`n"
    [System.IO.File]::WriteAllText($gradleProps, $gp, (New-Object System.Text.UTF8Encoding $false))
  }
}

# 2. ProGuard keep rules for ML Kit Text Recognition (prevents R8 from stripping OCR classes in release APK)
$rules = @"
# Keep Google ML Kit Text Recognition & plugin bridge classes
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_bundled_common.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class com.google_mlkit_commons.** { *; }

# Suppress warnings for optional unused CJK/Devanagari script packs & Play Core deferred components
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.play.core.**
"@
[System.IO.File]::WriteAllText("android\app\proguard-rules.pro", $rules, (New-Object System.Text.UTF8Encoding $false))

# 3. Wire proguard-rules.pro in android/app/build.gradle.kts
$gradleFile = "android\app\build.gradle.kts"
if (Test-Path $gradleFile) {
  $g = [System.IO.File]::ReadAllText($gradleFile)
  if ($g -notmatch "proguard-rules\.pro") {
    $g = $g -replace '(release\s*\{)', "`$1`n            proguardFiles(getDefaultProguardFile(`"proguard-android-optimize.txt`"), `"proguard-rules.pro`")"
    [System.IO.File]::WriteAllText($gradleFile, $g, (New-Object System.Text.UTF8Encoding $false))
  }
}

# 4. Set installed Android app name to WarrantyVault, add USE_BIOMETRIC & ML Kit OCR model metadata
$manifest = "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifest) {
  $m = [System.IO.File]::ReadAllText($manifest)
  $m = $m -replace 'android:label="[^"]*"', 'android:label="WarrantyVault"'
  if ($m -notmatch "USE_BIOMETRIC") {
    $m = $m -replace '(<manifest[^>]*>)', "`$1`n    <uses-permission android:name=`"android.permission.USE_BIOMETRIC`"/>"
  }
  if ($m -notmatch "com\.google\.mlkit\.vision\.DEPENDENCIES") {
    $m = $m -replace '(</application>)', "        <meta-data android:name=`"com.google.mlkit.vision.DEPENDENCIES`" android:value=`"ocr`" />`n    `$1"
  }
  [System.IO.File]::WriteAllText($manifest, $m, (New-Object System.Text.UTF8Encoding $false))
}

# 5. Ensure MainActivity.kt extends FlutterFragmentActivity (required for fingerprint lock)
$mainActivities = Get-ChildItem -Path "android\app\src\main\kotlin" -Filter "MainActivity.kt" -Recurse -ErrorAction SilentlyContinue
foreach ($file in $mainActivities) {
  $kt = [System.IO.File]::ReadAllText($file.FullName)
  if ($kt -match "FlutterActivity") {
    $kt = $kt -replace "io\.flutter\.embedding\.android\.FlutterActivity", "io.flutter.embedding.android.FlutterFragmentActivity"
    $kt = $kt -replace ":\s*FlutterActivity\(\)", ": FlutterFragmentActivity()"
    [System.IO.File]::WriteAllText($file.FullName, $kt, (New-Object System.Text.UTF8Encoding $false))
  }
}

flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "WarrantyVault-v1.0.apk" -Force
Write-Host "`nDONE! Your APK is ready: WarrantyVault-v1.0.apk" -ForegroundColor Green
