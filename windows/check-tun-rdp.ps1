<#
.SYNOPSIS
  Read-only diagnostic script for Windows 10/11 TUN virtual adapter, DNS, proxy, and RDP (3389) route conflicts.
.DESCRIPTION
  Inspects active TUN/VPN adapters, default routes, RFC1918 private routes, system HTTP proxy settings,
  and potential conflicting enterprise VPN clients without making any system changes.
#>
[CmdletBinding()]
param()

Write-Host "=== 1. Active Virtual / TUN / VPN Adapters ===" -ForegroundColor Cyan
Get-NetAdapter | Where-Object {
  $_.Status -eq 'Up' -and ($_.InterfaceDescription -match 'Wintun|TUN|TAP|WireGuard|OpenVPN|AnyConnect|EasyConnect|Sangfor|GlobalProtect|sing-box|Clash')
} | Format-Table Name, InterfaceDescription, ifIndex, LinkSpeed -AutoSize

Write-Host "=== 2. IPv4 Default Routes (0.0.0.0/0) ===" -ForegroundColor Cyan
Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
  Sort-Object RouteMetric |
  Format-Table ifIndex, InterfaceAlias, NextHop, RouteMetric, InterfaceMetric -AutoSize

Write-Host "=== 3. Private Subnet Routes (10/8, 172.16/12, 192.168/16) ===" -ForegroundColor Cyan
Get-NetRoute -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {
  $_.DestinationPrefix -match '^(10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|192\.168\.)' -and $_.DestinationPrefix -ne '192.168.0.0/16'
} | Select-Object -First 20 ifIndex, InterfaceAlias, DestinationPrefix, NextHop, RouteMetric | Format-Table -AutoSize

Write-Host "=== 4. Windows System Proxy (WinINET) ===" -ForegroundColor Cyan
$inet = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
[PSCustomObject]@{
  ProxyEnable   = $inet.ProxyEnable
  ProxyServer   = $inet.ProxyServer
  ProxyOverride = $inet.ProxyOverride
  AutoConfigURL = $inet.AutoConfigURL
} | Format-List

Write-Host "=== 5. Potentially Conflicting VPN / Proxy Processes ===" -ForegroundColor Cyan
$suspects = @('EasyConnect','SangforCSClient','vpnagent','vpnui','PanGPA','clash-verge','mihomo','sing-box','v2rayN','xray','wireguard')
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $suspects -contains $_.ProcessName }
if ($running) {
  $running | Format-Table ProcessName, Id, Path -AutoSize
} else {
  Write-Host "No common conflicting VPN/proxy processes detected."
}

Write-Host "=== 6. Local RDP (TCP 3389) Listening Status ===" -ForegroundColor Cyan
Get-NetTCPConnection -LocalPort 3389 -State Listen -ErrorAction SilentlyContinue |
  Format-Table LocalAddress, LocalPort, OwningProcess -AutoSize
