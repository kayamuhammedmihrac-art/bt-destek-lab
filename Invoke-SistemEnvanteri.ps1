<#
.SYNOPSIS
    Windows bilgisayarlar icin temel sistem envanteri toplar ve istege bagli olarak CSV/HTML raporu uretir.

.DESCRIPTION
    BT destek ve helpdesk gorevlerinde ilk kontrol icin kullanilabilecek bir envanter betigidir.
    Isletim sistemi, donanim, disk, ag yapilandirmasi, kritik servisler ve son guncellemeleri listeler.

.EXAMPLE
    .\Invoke-SistemEnvanteri.ps1

.EXAMPLE
    .\Invoke-SistemEnvanteri.ps1 -OutputCsv .\cikti\envanter.csv -OutputHtml .\cikti\envanter.html
#>
[CmdletBinding()]
param(
    [string]$OutputCsv = "",
    [string]$OutputHtml = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$script:BulguListesi = New-Object System.Collections.Generic.List[object]

function Add-Bulgu {
    param(
        [Parameter(Mandatory = $true)][string]$Kategori,
        [Parameter(Mandatory = $true)][string]$Oge,
        [AllowEmptyString()][string]$Deger
    )

    $script:BulguListesi.Add([pscustomobject]@{
        Kategori = $Kategori
        Oge      = $Oge
        Deger    = $Deger
    }) | Out-Null
}

function Format-Tarih {
    param($Tarih)

    if ($null -eq $Tarih) { return "Bilinmiyor" }
    try { return ([datetime]$Tarih).ToString("yyyy-MM-dd HH:mm") }
    catch { return [string]$Tarih }
}

# Genel bilgiler
try {
    Add-Bulgu "Genel" "Bilgisayar Adi" $env:COMPUTERNAME
    Add-Bulgu "Genel" "Kullanici" ("{0}\{1}" -f $env:USERDOMAIN, $env:USERNAME)
    Add-Bulgu "Genel" "Rapor Tarihi" (Get-Date -Format "yyyy-MM-dd HH:mm")
} catch {
    Add-Bulgu "Hata" "Genel Bilgi" $_.Exception.Message
}

# Isletim sistemi
try {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    Add-Bulgu "Isletim Sistemi" "Ad" ([string]$os.Caption)
    Add-Bulgu "Isletim Sistemi" "Surum" ([string]$os.Version)
    Add-Bulgu "Isletim Sistemi" "Mimari" ([string]$os.OSArchitecture)
    Add-Bulgu "Isletim Sistemi" "Son Acilis" (Format-Tarih $os.LastBootUpTime)
    Add-Bulgu "Isletim Sistemi" "Kurulum Tarihi" (Format-Tarih $os.InstallDate)
} catch {
    Add-Bulgu "Hata" "Isletim Sistemi" $_.Exception.Message
}

# Donanim
try {
    $cs = Get-CimInstance -ClassName Win32_ComputerSystem
    $cpu = @(Get-CimInstance -ClassName Win32_Processor)[0]
    $ramGb = [math]::Round(($cs.TotalPhysicalMemory / 1GB), 2)
    $bosRamGb = [math]::Round(($os.FreePhysicalMemory / 1MB), 2)

    Add-Bulgu "Donanim" "Uretici / Model" ("{0} / {1}" -f $cs.Manufacturer, $cs.Model)
    Add-Bulgu "Donanim" "CPU" ([string]$cpu.Name).Trim()
    Add-Bulgu "Donanim" "Cekirdek / Mantiksal Islemci" ("{0} / {1}" -f $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors)
    Add-Bulgu "Donanim" "RAM (Toplam GB)" ([string]$ramGb)
    Add-Bulgu "Donanim" "RAM (Bos GB)" ([string]$bosRamGb)
} catch {
    Add-Bulgu "Hata" "Donanim" $_.Exception.Message
}

# Diskler
try {
    $diskler = @(Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType = 3")
    foreach ($disk in $diskler) {
        $toplamGb = 0
        $bosGb = 0
        $bosYuzde = 0

        if ($disk.Size -gt 0) {
            $toplamGb = [math]::Round(($disk.Size / 1GB), 1)
            $bosGb = [math]::Round(($disk.FreeSpace / 1GB), 1)
            $bosYuzde = [math]::Round((($disk.FreeSpace / $disk.Size) * 100), 1)
        }

        $diskAdi = "{0} ({1})" -f $disk.DeviceID, $disk.FileSystem
        $diskDeger = "Toplam {0} GB | Bos {1} GB | Bos oran %{2}" -f $toplamGb, $bosGb, $bosYuzde
        Add-Bulgu "Disk" $diskAdi $diskDeger
    }
} catch {
    Add-Bulgu "Hata" "Disk" $_.Exception.Message
}

# Ag yapilandirmasi
try {
    $profiller = @(Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.NetAdapter.Status -eq "Up" })
    foreach ($profil in $profiller) {
        $ipv4 = @($profil.IPv4Address | ForEach-Object { $_.IPAddress }) -join ", "
        $gateway = @($profil.IPv4DefaultGateway | ForEach-Object { $_.NextHop }) -join ", "
        $dns = @($profil.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | ForEach-Object { $_.ServerAddresses }) -join ", "

        if ([string]::IsNullOrWhiteSpace($ipv4)) { $ipv4 = "IPv4 yok" }
        if ([string]::IsNullOrWhiteSpace($gateway)) { $gateway = "Yok" }
        if ([string]::IsNullOrWhiteSpace($dns)) { $dns = "Belirtilmemis" }

        Add-Bulgu "Ag" ("{0} - IPv4" -f $profil.InterfaceAlias) $ipv4
        Add-Bulgu "Ag" ("{0} - Gateway" -f $profil.InterfaceAlias) $gateway
        Add-Bulgu "Ag" ("{0} - DNS" -f $profil.InterfaceAlias) $dns
    }
} catch {
    Add-Bulgu "Hata" "Ag" $_.Exception.Message
}

# Kritik servisler
foreach ($servisAdi in @("Spooler", "Dhcp", "Dnscache", "LanmanWorkstation", "WSearch")) {
    try {
        $servis = Get-Service -Name $servisAdi -ErrorAction SilentlyContinue
        if ($null -eq $servis) {
            Add-Bulgu "Servis" $servisAdi "Bulunamadi"
        } else {
            Add-Bulgu "Servis" $servisAdi ("{0} | Baslangic: {1}" -f $servis.Status, $servis.StartType)
        }
    } catch {
        Add-Bulgu "Hata" ("Servis: {0}" -f $servisAdi) $_.Exception.Message
    }
}

# Son guncellemeler
try {
    $yamalar = @(Get-HotFix -ErrorAction SilentlyContinue | Sort-Object -Property InstalledOn -Descending | Select-Object -First 5)
    foreach ($yama in $yamalar) {
        Add-Bulgu "Guncelleme" ("Yama: {0}" -f $yama.HotFixID) (Format-Tarih $yama.InstalledOn)
    }
} catch {
    Add-Bulgu "Hata" "Guncellemeler" $_.Exception.Message
}

# Konsol ciktisi
$script:BulguListesi | Format-Table -Property Kategori, Oge, Deger -AutoSize
Write-Host ("Toplam {0} bulgu toplandi." -f $script:BulguListesi.Count)

# CSV ciktisi
if (-not [string]::IsNullOrWhiteSpace($OutputCsv)) {
    $csvKlasoru = Split-Path -Parent $OutputCsv
    if ($csvKlasoru -and -not (Test-Path -Path $csvKlasoru)) {
        New-Item -ItemType Directory -Path $csvKlasoru -Force | Out-Null
    }
    $script:BulguListesi | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
    Write-Host ("CSV yazildi: {0}" -f (Resolve-Path -Path $OutputCsv).Path)
}

# HTML ciktisi
if (-not [string]::IsNullOrWhiteSpace($OutputHtml)) {
    $htmlKlasoru = Split-Path -Parent $OutputHtml
    if ($htmlKlasoru -and -not (Test-Path -Path $htmlKlasoru)) {
        New-Item -ItemType Directory -Path $htmlKlasoru -Force | Out-Null
    }

    $satirlar = New-Object System.Text.StringBuilder
    foreach ($bulgu in $script:BulguListesi) {
        $kategori = [System.Net.WebUtility]::HtmlEncode([string]$bulgu.Kategori)
        $oge = [System.Net.WebUtility]::HtmlEncode([string]$bulgu.Oge)
        $deger = [System.Net.WebUtility]::HtmlEncode([string]$bulgu.Deger)
        [void]$satirlar.AppendLine("<tr><td>$kategori</td><td>$oge</td><td>$deger</td></tr>")
    }

    $raporTarihi = [System.Net.WebUtility]::HtmlEncode((Get-Date -Format "yyyy-MM-dd HH:mm"))
    $html = @"
<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sistem Envanteri</title>
<style>
  body { font-family: Segoe UI, Arial, sans-serif; margin: 24px; color: #1f2933; background: #f7f9fc; }
  h1 { margin: 0 0 4px; font-size: 24px; }
  p { margin: 0 0 18px; color: #52606d; }
  table { width: 100%; border-collapse: collapse; background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,.08); }
  th, td { padding: 10px 12px; border-bottom: 1px solid #e4e7eb; text-align: left; vertical-align: top; }
  th { background: #102a43; color: #fff; font-size: 13px; }
  tr:nth-child(even) td { background: #f8fafc; }
  td:first-child { width: 150px; font-weight: 600; white-space: nowrap; }
  td:nth-child(2) { width: 260px; }
</style>
</head>
<body>
<h1>Sistem Envanteri</h1>
<p>Rapor tarihi: $raporTarihi | Toplam bulgu: $($script:BulguListesi.Count)</p>
<table>
<thead><tr><th>Kategori</th><th>Oge</th><th>Deger</th></tr></thead>
<tbody>
$($satirlar.ToString())
</tbody>
</table>
</body>
</html>
"@

    Set-Content -Path $OutputHtml -Value $html -Encoding UTF8
    Write-Host ("HTML yazildi: {0}" -f (Resolve-Path -Path $OutputHtml).Path)
}
