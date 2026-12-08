$ErrorActionPreference = "SilentlyContinue"
$gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name })
$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
$bytes = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
$ram = 0
if ($bytes) { $ram = [int][math]::Round($bytes / 1GB) }
$gpuText = ($gpus | Where-Object { $_ }) -join " | "

$npu = @()
try {
    # Jen REALNÁ AI zařízení: word boundary + konkrétní názvy.
    # Holý substring "NPU|Neural" falešně spál na starých PC -> INTEL_AI
    # -> zbytečně se stahoval OpenVINO i bez AI grafiky.
    $npu = @(Get-PnpDevice -PresentOnly | Where-Object {
        $_.FriendlyName -match "\bNPU\b|AI Boost|Neural Processing|Neural Compute|Ryzen AI|AI Engine"
    })
} catch {
    $npu = @()
}
$npuNames = (@($npu | ForEach-Object { $_.FriendlyName.Trim() } | Select-Object -Unique) -join " | ")

$profile = "INTEL"
if ($gpuText -match "NVIDIA") {
    $profile = "NVIDIA"
} elseif ($gpuText -match "Radeon|AMD") {
    $profile = "AMD"
} elseif ($cpu -match "Nova Lake" -or $gpuText -match "Arc\s*\(TM\)|Arc\s*A[0-9]|Intel\(R\)\s*Arc" -or $npu.Count -gt 0) {
    $profile = "INTEL_AI"
}

[Console]::Error.WriteLine("Procesor: $cpu")
[Console]::Error.WriteLine("Grafika: $gpuText")
[Console]::Error.WriteLine("Pamet: $ram GB")
[Console]::Error.WriteLine("AI zarizeni: $(if ($npuNames) { $npuNames } else { '(zadne)' })")
[Console]::Error.WriteLine("Profil: $profile")
# stdout: jeden radek "PROFIL RAM_GB" — bat si precte oba tokeny
Write-Output "$profile $ram"
