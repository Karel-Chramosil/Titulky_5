# Instalace VB-Audio Virtual Cable (virtualni kabel) + modulu AudioDeviceCmdlets.
# Oboji se musi nainstalovat, bez nich "Cist CZ" (cteni titulku) nejde:
#  - VB-CABLE dodava zarizeni "CABLE In 16 Ch" / "CABLE Output" (ovladac, UAC),
#  - AudioDeviceCmdlets je PowerShell modul, bez nejde prepinat vychazi zarizeni.
# Navratove kody: 0 = kabel je (nebo se uspesne nainstaloval), 1 = problem s kabelem.
# (Soubor zustava ASCII bez diacritickych, kvuli cteni v PowerShell 5.1.)
$ErrorActionPreference = "Continue"

function Test-CableInstalled {
  $dev = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
    Where-Object { $_.FriendlyName -match "VB-Audio|CABLE\s+(In|Input|Out|Output)" }
  return [bool]$dev
}

function Test-CmdletsInstalled {
  return [bool](Get-Module -ListAvailable -Name AudioDeviceCmdlets -ErrorAction SilentlyContinue)
}

$cableOk = Test-CableInstalled
if ($cableOk) {
  Write-Host "VB-Audio Virtual Cable: uz je nainstalovan."
} else {
  Write-Host "Instaluji VB-Audio Virtual Cable (virtualni kabel)..."

  # Najdi aktualni URL balicku na stranach vb-audio.com (fallback: pack 46)
  $Url = $null
  try {
    $page = (Invoke-WebRequest -Uri "https://vb-audio.com/Cable/" -UseBasicParsing -TimeoutSec 30).Content
    $nums = [regex]::Matches($page, "VBCABLE_Driver_Pack(\d+)\.zip") |
      ForEach-Object { [int]$_.Groups[1].Value } | Sort-Object -Unique
    if ($nums) { $Url = "https://download.vb-audio.com/Download_CABLE/VBCABLE_Driver_Pack$($nums[-1]).zip" }
  } catch { }
  if (-not $Url) { $Url = "https://download.vb-audio.com/Download_CABLE/VBCABLE_Driver_Pack46.zip" }
  Write-Host "Stahuji: $Url"

  $zip = Join-Path $env:TEMP "VBCABLE_Driver_Pack.zip"
  try {
    Invoke-WebRequest -Uri $Url -OutFile $zip -UseBasicParsing -TimeoutSec 120
  } catch {
    Write-Warning "Stahani selhalo: $($_.Exception.Message)"
  }
  if (Test-Path $zip) {
    $dst = Join-Path $env:TEMP "VBCABLE_pack"
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
    try {
      Expand-Archive -Path $zip -DestinationPath $dst -Force
    } catch {
      Write-Warning "Rozbaleni balicku selhalo: $($_.Exception.Message)"
    }
    $setup = Join-Path $dst "VBCABLE_Setup_x64.exe"
    if (-not (Test-Path $setup)) { $setup = Join-Path $dst "VBCABLE_Setup.exe" }
    if (Test-Path $setup) {
      Write-Host "Spoustim instalaci kabelu (UAC)..."
      try {
        Start-Process -FilePath $setup -Verb RunAs -Wait
      } catch {
        Write-Warning "Instalaci se nepodarilo spustit: $($_.Exception.Message)"
      }
    } else {
      Write-Warning "Instalator VBCABLE_Setup nebyl v balicku nalezen."
    }
  }

  # Pockej, nez se zarizeni objevi (az 120 s)
  for ($i = 0; $i -lt 24; $i++) {
    Start-Sleep -Seconds 5
    if (Test-CableInstalled) {
      Write-Host "VB-Audio Virtual Cable: uspesne nainstalovan."
      $cableOk = $true
      break
    }
  }
}

# AudioDeviceCmdlets - bez nejde prepinat vychazi zarizeni (switch_to_cable).
if (-not (Test-CmdletsInstalled)) {
  Write-Host "Instaluji modul PowerShellu AudioDeviceCmdlets..."
  try {
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser -ErrorAction SilentlyContinue | Out-Null
    Install-Module -Name AudioDeviceCmdlets -Scope CurrentUser -Force -ErrorAction Stop
    Write-Host "AudioDeviceCmdlets: nainstalovan."
  } catch {
    Write-Warning "Modul AudioDeviceCmdlets se nepodarilo nainstalovat: $($_.Exception.Message)"
    Write-Warning "Zkuste manualne: Install-Module AudioDeviceCmdlets -Scope CurrentUser"
  }
}

if ($cableOk) { exit 0 }
Write-Warning "Zarizeni VB-Audio se po installi neobjevilo. Zkuste to manualne: https://vb-audio.com/Cable/"
exit 1
