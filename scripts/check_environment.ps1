# فحص أدوات التطوير المطلوبة لمشروع متحف في جيبك على Windows.
# هذا السكريبت يقرأ الإصدارات فقط ولا يثبت البرامج أو يغير إعدادات الجهاز.

$ErrorActionPreference = 'Continue'

function Show-ToolVersion {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Command,
        [string[]]$Arguments = @('--version')
    )

    Write-Host "`n[$Name]" -ForegroundColor Cyan
    $cmd = Get-Command $Command -ErrorAction SilentlyContinue
    if (-not $cmd) {
        Write-Host "غير موجود في PATH: $Command" -ForegroundColor Yellow
        return
    }

    Write-Host "المسار: $($cmd.Source)" -ForegroundColor DarkGray
    & $Command @Arguments
}

Write-Host '============================================' -ForegroundColor Cyan
Write-Host ' Museum In Your Pocket - Environment Check' -ForegroundColor Cyan
Write-Host ' Windows / PowerShell' -ForegroundColor Cyan
Write-Host '============================================' -ForegroundColor Cyan

Show-ToolVersion -Name 'Flutter' -Command 'flutter' -Arguments @('--version')
Show-ToolVersion -Name 'Dart' -Command 'dart' -Arguments @('--version')
Show-ToolVersion -Name '.NET SDK' -Command 'dotnet' -Arguments @('--list-sdks')
Show-ToolVersion -Name 'Android Debug Bridge' -Command 'adb' -Arguments @('version')

Write-Host "`n[Android SDK Environment]" -ForegroundColor Cyan
if ($env:ANDROID_HOME) { Write-Host "ANDROID_HOME=$env:ANDROID_HOME" }
else { Write-Host 'ANDROID_HOME غير مضبوط.' -ForegroundColor Yellow }
if ($env:ANDROID_SDK_ROOT) { Write-Host "ANDROID_SDK_ROOT=$env:ANDROID_SDK_ROOT" }
else { Write-Host 'ANDROID_SDK_ROOT غير مضبوط (قد يكون Android Studio يدير المسار).' -ForegroundColor Yellow }

Write-Host "`n[Flutter Doctor]" -ForegroundColor Cyan
if (Get-Command flutter -ErrorAction SilentlyContinue) {
    flutter doctor -v
} else {
    Write-Host 'تخطّي flutter doctor لأن Flutter غير موجود في PATH.' -ForegroundColor Yellow
}

Write-Host "`nانتهى الفحص. أرسل كامل المخرجات لتحديد أي إعداد ناقص." -ForegroundColor Green
