#Requires -RunAsAdministrator
param(
    [string]$Server = "192.168.5.253",
    [string]$Hostname = $env:COMPUTERNAME,
    [string]$ListenPort = "10050",
    [int]$PortalPort = 3071
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$msiName = "zabbix_agent-windows-amd64.msi"
$msiPath = Join-Path $env:TEMP $msiName
$localUrl = "http://${Server}:${PortalPort}/files/${msiName}"
$cdnUrl = "https://cdn.zabbix.com/zabbix/binaries/stable/7.0/latest/zabbix_agent-7.0-latest-windows-amd64-openssl.msi"

function Get-Msi([string]$Url, [string]$OutFile) {
    if (Test-Path $OutFile) { Remove-Item $OutFile -Force }
    Invoke-WebRequest -Uri $Url -OutFile $OutFile -UseBasicParsing
}

function Test-ValidMsi([string]$Path) {
    if (-not (Test-Path $Path)) { return $false }
    $item = Get-Item $Path
    if ($item.Length -lt 1MB) { return $false }
    $b = [IO.File]::ReadAllBytes($Path)[0..3]
    return ($b[0] -eq 0xD0 -and $b[1] -eq 0xCF -and $b[2] -eq 0x11 -and $b[3] -eq 0xE0)
}

Write-Host "Zabbix Agent install"
Write-Host "  Server   : $Server"
Write-Host "  Hostname : $Hostname"
Write-Host "  Port     : $ListenPort"
Write-Host ""

Write-Host "Downloading MSI from local portal..."
Write-Host "  $localUrl"
try {
    Get-Msi $localUrl $msiPath
} catch {
    Write-Host "Local portal failed, trying CDN..."
    Get-Msi $cdnUrl $msiPath
}

if (-not (Test-ValidMsi $msiPath)) {
    throw "Downloaded file is not a valid MSI (corrupt/incomplete). This causes msiexec 1620."
}
Write-Host ("OK: {0:N0} bytes" -f (Get-Item $msiPath).Length)

Write-Host "Installing..."
$msiArgs = @(
    "/i", "`"$msiPath`"",
    "/qn",
    "/norestart",
    "SERVER=$Server",
    "SERVERACTIVE=$Server",
    "HOSTNAME=$Hostname",
    "LISTENPORT=$ListenPort",
    "ENABLEPATH=1"
)
$proc = Start-Process msiexec.exe -ArgumentList $msiArgs -Wait -PassThru
if ($proc.ExitCode -ne 0 -and $proc.ExitCode -ne 3010) {
    throw "msiexec failed with exit code $($proc.ExitCode)"
}

try {
    if (-not (Get-NetFirewallRule -DisplayName "Zabbix Agent" -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName "Zabbix Agent" -Direction Inbound -Protocol TCP -LocalPort $ListenPort -Action Allow | Out-Null
        Write-Host "Firewall rule added for TCP $ListenPort"
    }
} catch {
    Write-Host "Warning: could not add firewall rule: $_"
}

$svc = Get-Service -Name "Zabbix Agent" -ErrorAction SilentlyContinue
if ($svc) {
    Restart-Service "Zabbix Agent" -Force
    Write-Host "Service status: $((Get-Service 'Zabbix Agent').Status)"
}

Write-Host ""
Write-Host "Done."
Write-Host "Next: in Zabbix UI create host"
Write-Host "  Host name : $Hostname"
Write-Host "  Agent IP  : <IP of this PC>"
Write-Host "  Port      : $ListenPort"
Write-Host "  Template  : Windows by Zabbix agent"
