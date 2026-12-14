
# ============================================================
# Test-OpenPorts.ps1
# Auditoria de puertos y Firewall - Windows Server
# Solo lectura: no modifica configuraciones.
# ============================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "Continue"

$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$OutputDir = Join-Path $PSScriptRoot "Auditoria_Windows_$Timestamp"

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

$Report = Join-Path $OutputDir "Reporte_Auditoria_Windows.txt"

Start-Transcript -Path $Report -Force

Write-Host "`n=== AUDITORIA DE SEGURIDAD WINDOWS ===" -ForegroundColor Cyan

Write-Host "`n[1] Informacion del sistema"

Get-ComputerInfo |
    Select-Object CsName, WindowsProductName, WindowsVersion, OsBuildNumber |
    Format-List

Write-Host "`n[2] Perfiles del Firewall"

$Profiles = Get-NetFirewallProfile

$Profiles |
    Select-Object Name, Enabled, DefaultInboundAction,
                  DefaultOutboundAction |
    Format-Table -AutoSize

$Profiles |
    Export-Csv "$OutputDir\Firewall_Perfiles.csv" -NoTypeInformation -Encoding UTF8

Write-Host "`n[3] Puertos TCP en escucha"

$TCP = Get-NetTCPConnection -State Listen |
    ForEach-Object {
        $Connection = $_
        $Process = Get-Process -Id $Connection.OwningProcess -ErrorAction SilentlyContinue

        [PSCustomObject]@{
            Protocol = "TCP"
            Address  = $Connection.LocalAddress
            Port     = $Connection.LocalPort
            PID      = $Connection.OwningProcess
            Process  = $Process.ProcessName
        }
    } |
    Sort-Object Port, Address

$TCP | Format-Table -AutoSize
$TCP | Export-Csv "$OutputDir\Puertos_TCP.csv" -NoTypeInformation -Encoding UTF8

Write-Host "`n[4] Puertos UDP asociados"

$UDP = Get-NetUDPEndpoint |
    ForEach-Object {
        $Endpoint = $_
        $Process = Get-Process -Id $Endpoint.OwningProcess -ErrorAction SilentlyContinue

        [PSCustomObject]@{
            Protocol = "UDP"
            Address  = $Endpoint.LocalAddress
            Port     = $Endpoint.LocalPort
            PID      = $Endpoint.OwningProcess
            Process  = $Process.ProcessName
        }
    } |
    Sort-Object Port, Address

$UDP | Format-Table -AutoSize
$UDP | Export-Csv "$OutputDir\Puertos_UDP.csv" -NoTypeInformation -Encoding UTF8

Write-Host "`n[5] Reglas de entrada habilitadas con accion ALLOW"

$Rules = Get-NetFirewallRule -PolicyStore ActiveStore `
    -Direction Inbound -Enabled True -Action Allow

$RuleDetails = foreach ($Rule in $Rules) {

    $PortFilter = $Rule | Get-NetFirewallPortFilter
    $AddressFilter = $Rule | Get-NetFirewallAddressFilter

    [PSCustomObject]@{
        Name          = $Rule.DisplayName
        Profile       = $Rule.Profile
        Protocol      = $PortFilter.Protocol -join ","
        LocalPort     = $PortFilter.LocalPort -join ","
        RemotePort    = $PortFilter.RemotePort -join ","
        LocalAddress  = $AddressFilter.LocalAddress -join ","
        RemoteAddress = $AddressFilter.RemoteAddress -join ","
        Action        = $Rule.Action
        Enabled       = $Rule.Enabled
    }
}

$RuleDetails |
    Export-Csv "$OutputDir\Firewall_Reglas_Entrada_ALLOW.csv" `
    -NoTypeInformation -Encoding UTF8

$RuleDetails | Format-Table Name, Protocol, LocalPort, Profile -AutoSize

Write-Host "`n[6] Resumen"

Write-Host "TCP en escucha: $($TCP.Count)"
Write-Host "Endpoints UDP: $($UDP.Count)"
Write-Host "Reglas inbound ALLOW habilitadas: $($RuleDetails.Count)"

Write-Host "`nResultados guardados en: $OutputDir" -ForegroundColor Green

Stop-Transcript

Write-Host "`nAuditoria finalizada." -ForegroundColor Green
