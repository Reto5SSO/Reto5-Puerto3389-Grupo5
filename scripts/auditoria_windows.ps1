<#
.SYNOPSIS Recolector de estado local de Windows Server para evidencia del Reto 5.
.DESCRIPTION Solo consulta estado y escribe una carpeta nueva. No cambia reglas, servicios, directivas ni valores del Registro.
#>
$ErrorActionPreference='Continue'
$stamp=Get-Date -Format 'yyyyMMdd_HHmmss'
$dir=Join-Path $PSScriptRoot ("auditoria_windows_{0}_{1}" -f $env:COMPUTERNAME,$stamp)
New-Item -ItemType Directory -Path $dir -ErrorAction Stop | Out-Null
function Save-Text([string]$Name,[scriptblock]$Query) {
  try { (& $Query 2>&1 | Out-String -Width 240) | Set-Content -LiteralPath (Join-Path $dir $Name) -Encoding utf8 }
  catch { $_ | Out-String | Set-Content -LiteralPath (Join-Path $dir $Name) -Encoding utf8 }
}
Save-Text '00_sistema.txt' { Get-CimInstance Win32_OperatingSystem | Select-Object CSName,Caption,Version,LastBootUpTime }
Save-Text '01_firewall_perfiles.txt' { Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction,DefaultOutboundAction,AllowInboundRules,AllowLocalFirewallRules,NotifyOnListen }
try {
  $rules=Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -ErrorAction Stop
  $rows=foreach($rule in $rules){
    $portFilters=@(Get-NetFirewallPortFilter -AssociatedNetFirewallRule $rule -ErrorAction SilentlyContinue)
    $addressFilters=@(Get-NetFirewallAddressFilter -AssociatedNetFirewallRule $rule -ErrorAction SilentlyContinue)
    if($portFilters.Count -eq 0){$portFilters=@($null)}
    if($addressFilters.Count -eq 0){$addressFilters=@($null)}
    foreach($pf in $portFilters){foreach($af in $addressFilters){
      [pscustomobject]@{
        DisplayName=$rule.DisplayName;DisplayGroup=$rule.DisplayGroup;Enabled=$rule.Enabled
        Profile=$rule.Profile;Direction=$rule.Direction;Action=$rule.Action
        Protocol=if($pf){$pf.Protocol}else{''};LocalPort=if($pf){$pf.LocalPort}else{''};RemotePort=if($pf){$pf.RemotePort}else{''}
        LocalAddress=if($af){$af.LocalAddress}else{''};RemoteAddress=if($af){$af.RemoteAddress}else{''}
        PolicyStoreSourceType=$rule.PolicyStoreSourceType;PolicyStoreSource=$rule.PolicyStoreSource
      }
    }}
  }
  $rows | Export-Csv -LiteralPath (Join-Path $dir '02_reglas_activas.csv') -NoTypeInformation -Encoding UTF8
} catch { $_ | Out-String | Set-Content -LiteralPath (Join-Path $dir '02_reglas_activas_error.txt') -Encoding utf8 }
try {
  Get-NetTCPConnection -State Listen -ErrorAction Stop | ForEach-Object {
    $c=$_; $p=Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
    [pscustomobject]@{Address=$c.LocalAddress;Port=$c.LocalPort;PID=$c.OwningProcess;Process=if($p){$p.ProcessName}else{'unknown'}}
  } | Sort-Object Port,Address | Export-Csv -LiteralPath (Join-Path $dir '03_tcp_escucha.csv') -NoTypeInformation -Encoding UTF8
} catch { $_ | Out-String | Set-Content -LiteralPath (Join-Path $dir '03_tcp_escucha_error.txt') -Encoding utf8 }
Save-Text '04_rdp_nla.txt' {
  $rdp=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -ErrorAction SilentlyContinue
  $nla=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -ErrorAction SilentlyContinue
  [pscustomobject]@{RDP_Deshabilitado=($rdp.fDenyTSConnections -eq 1);NLA_Requerida=($nla.UserAuthentication -eq 1)}
}
Save-Text '05_servicios_relevantes.txt' { Get-Service -Name Spooler,TermService,WinRM -ErrorAction SilentlyContinue | Select-Object Name,Status,StartType }
Save-Text '06_smb.txt' { if(Get-Command Get-SmbServerConfiguration -ErrorAction SilentlyContinue){Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol,EnableSMB2Protocol,RequireSecuritySignature,EnableSecuritySignature}else{'Cmdlet SMB no disponible'} }
Save-Text '07_gpo_equipo.txt' { gpresult.exe /scope computer /r }
Get-ChildItem -LiteralPath $dir -File | Get-FileHash -Algorithm SHA256 |
  Select-Object @{n='SHA256';e={$_.Hash}},@{n='Archivo';e={Split-Path $_.Path -Leaf}} |
  Export-Csv -LiteralPath (Join-Path $dir 'SHA256SUMS.csv') -NoTypeInformation -Encoding UTF8
Write-Host "Evidencia guardada en: $dir"
Write-Warning 'Revisa y redacta IP, nombres internos y detalles de directiva antes de compartir los resultados.'
