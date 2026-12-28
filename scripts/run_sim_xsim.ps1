# Script chay mo phong doc lap khoi iir_ip bang Vivado XSim (Windows PowerShell)
param(
    [string]$VivadoBin = "D:\2025.2\Vivado\bin"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$simWork = Join-Path $PSScriptRoot "_xsim_work"
New-Item -ItemType Directory -Force -Path $simWork | Out-Null
Set-Location $simWork

& "$VivadoBin\xvlog.bat" `
    "$root\arty_iir_sys.srcs\iir_ip_1_0\hdl\iir_ip_slave_lite_v1_0_S00_AXI.v" `
    "$root\arty_iir_sys.srcs\iir_ip_1_0\hdl\iir_ip.v" `
    "$root\arty_iir_sys.srcs\sim_1\tb_iir_ip.v"

& "$VivadoBin\xelab.bat" tb_iir_ip -s tb_iir_ip_sim
& "$VivadoBin\xsim.bat" tb_iir_ip_sim -runall
