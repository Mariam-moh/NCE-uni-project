# NCE — تشغيل المشروع من مسار إنجليزي (Gradle لا يعمل مع مسارات عربية)
$ErrorActionPreference = "Stop"

$src = $PSScriptRoot
$dst = "C:\NCE-main"

Write-Host "Syncing project to $dst ..."
robocopy $src $dst /MIR /XD build .dart_tool .gradle /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null

$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
Set-Location $dst

flutter pub get
flutter run @args
