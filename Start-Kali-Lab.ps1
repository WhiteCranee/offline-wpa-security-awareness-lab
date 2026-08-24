param(
    [string]$Distro = 'Kali-WPA-Lab'
)

$ErrorActionPreference = 'Stop'
$windowsLabPath = Split-Path -Parent $MyInvocation.MyCommand.Path

wsl.exe -d $Distro --cd $windowsLabPath -- kex --win -s
exit $LASTEXITCODE
