Push-Location $PSScriptRoot
try {
    $executablePath = Join-Path $PWD 'whenup.exe'
    if (-not (Test-Path -LiteralPath $executablePath -PathType Leaf)) {
        throw 'whenup.exe was not found. Run build.ps1 first.'
    }

    $stream = [IO.File]::OpenRead($executablePath)
    try {
        $reader = [IO.BinaryReader]::new($stream)
        if ($reader.ReadUInt16() -ne 0x5A4D) {
            throw 'whenup.exe is not a valid Windows executable.'
        }
        $stream.Position = 0x3C
        $peOffset = $reader.ReadInt32()
        $stream.Position = $peOffset
        if ($reader.ReadUInt32() -ne 0x00004550) {
            throw 'whenup.exe has an invalid PE header.'
        }
        $machine = $reader.ReadUInt16()
    }
    finally {
        $stream.Dispose()
    }

    $architecture = if ($machine -eq 0x8664) {
        'x64'
    } elseif ($machine -eq 0xAA64) {
        'arm64'
    } else {
        throw "whenup.exe uses unsupported PE machine type 0x$($machine.ToString('X4'))."
    }

    $releaseDirectory = Join-Path $PWD 'release'
    New-Item -ItemType Directory -Force -Path $releaseDirectory | Out-Null
    $archivePath = Join-Path $releaseDirectory "whenup-win-$architecture.zip"
    Compress-Archive -LiteralPath $executablePath -DestinationPath $archivePath -Force
    Write-Output "Created $archivePath"
}
finally {
    Pop-Location
}
