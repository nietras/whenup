Push-Location $PSScriptRoot
try {
    @('whenup.exe', 'whenup.obj', 'whenup.pdb', 'whenup.res') |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
        Remove-Item -Force
}
finally {
    Pop-Location
}
