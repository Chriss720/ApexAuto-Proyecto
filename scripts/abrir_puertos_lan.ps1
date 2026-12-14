<#
.SYNOPSIS
  Abre los puertos TCP 8000-8003 en el Firewall de Windows para la prueba LAN entre compañeros
  y muestra la dirección IP local de esta computadora.

.EXAMPLE
  # Ejecutar en PowerShell como Administrador:
  powershell -ExecutionPolicy Bypass -File .\scripts\abrir_puertos_lan.ps1
#>

$puertos = @(
    @{ Puerto = 8000; Nombre = "ApexAuto-Gateway-8000" },
    @{ Puerto = 8001; Nombre = "ApexAuto-Pedidos-8001" },
    @{ Puerto = 8002; Nombre = "ApexAuto-Recomendar-8002" },
    @{ Puerto = 8003; Nombre = "ApexAuto-Asistente-8003" }
)

$esAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $esAdmin) {
    Write-Warning "Este script necesita ejecutarse en PowerShell como Administrador para abrir los puertos del Firewall."
} else {
    foreach ($item in $puertos) {
        $existe = Get-NetFirewallRule -DisplayName $item.Nombre -ErrorAction SilentlyContinue
        if ($existe) {
            Remove-NetFirewallRule -DisplayName $item.Nombre -ErrorAction SilentlyContinue
        }
        New-NetFirewallRule `
            -DisplayName $item.Nombre `
            -Direction Inbound `
            -Protocol TCP `
            -LocalPort $item.Puerto `
            -Action Allow `
            -Profile Any | Out-Null
        Write-Host "[OK] Puerto TCP $($item.Puerto) abierto ($($item.Nombre))" -ForegroundColor Green
    }
}

Write-Host "`n=== Direcciones IPv4 activas de esta computadora ===" -ForegroundColor Cyan
Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254.*" -and $_.InterfaceAlias -notlike "*vEthernet*" -and $_.InterfaceAlias -notlike "*WSL*" } |
    Select-Object InterfaceAlias, IPAddress |
    Format-Table -AutoSize
