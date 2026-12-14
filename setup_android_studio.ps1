flutter create . --project-name warranty_vault --org com.warrantyvault

# 1. Disable Kotlin incremental cache across drives (D:\ vs F:\)
$gradleProps = Join-Path (Get-Location) "android\gradle.properties"
if (Test-Path $gradleProps) {
  $content = [System.IO.File]::ReadAllText($gradleProps)
  if ($content -notmatch "kotlin\.incremental=false") {
    $content = $content.TrimEnd() + "`nkotlin.incremental=false`n"
    [System.IO.File]::WriteAllText($gradleProps, $content, (New-Object System.Text.UTF8Encoding $false))
  }
}

# 2. Configure MainActivity.kt to extend FlutterFragmentActivity (required by local_auth)
$mainActivities = Get-ChildItem -Path "android\app\src\main\kotlin" -Filter "MainActivity.kt" -Recurse -ErrorAction SilentlyContinue
foreach ($file in $mainActivities) {
  $kt = [System.IO.File]::ReadAllText($file.FullName)
  if ($kt -match "FlutterActivity") {
    $kt = $kt -replace "io\.flutter\.embedding\.android\.FlutterActivity", "io.flutter.embedding.android.FlutterFragmentActivity"
    $kt = $kt -replace ":\s*FlutterActivity\(\)", ": FlutterFragmentActivity()"
    [System.IO.File]::WriteAllText($file.FullName, $kt, (New-Object System.Text.UTF8Encoding $false))
  }
}

# 3. Add USE_BIOMETRIC permission to AndroidManifest.xml
$manifestPath = Join-Path (Get-Location) "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifestPath) {
  $xml = [System.IO.File]::ReadAllText($manifestPath)
  if ($xml -notmatch "USE_BIOMETRIC") {
    $xml = $xml -replace "(<manifest[^>]*>)", "`$1`n    <uses-permission android:name=`"android.permission.USE_BIOMETRIC`"/>"
    [System.IO.File]::WriteAllText($manifestPath, $xml, (New-Object System.Text.UTF8Encoding $false))
  }
}

flutter pub get
dart run flutter_launcher_icons
