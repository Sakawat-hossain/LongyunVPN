param(
    [Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)]
    [string[]]$Paths
)

$ErrorActionPreference = 'Stop'

$certB64 = $env:WINDOWS_CERT_BASE64
$pfxPathEnv = $env:WINDOWS_SIGN_PFX
$certPassword = $env:WINDOWS_CERT_PASSWORD

if ([string]::IsNullOrWhiteSpace($certB64) -and [string]::IsNullOrWhiteSpace($pfxPathEnv)) {
    exit 0
}

$signtool = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin\*\*\signtool.exe" -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match '\\(x64|arm64)\\' } |
    Select-Object -Last 1

if (-not $signtool) {
    throw "signtool.exe not found under Windows Kits 10 while WINDOWS_CERT_BASE64 / WINDOWS_SIGN_PFX is set."
}

$tempPfx = $null
try {
    if (-not [string]::IsNullOrWhiteSpace($certB64)) {
        $tempPfx = Join-Path ([IO.Path]::GetTempPath()) ("longyun-sign-" + [Guid]::NewGuid().ToString("N") + ".pfx")
        [IO.File]::WriteAllBytes($tempPfx, [Convert]::FromBase64String($certB64))
        $pfxToUse = $tempPfx
    } else {
        $pfxToUse = $pfxPathEnv
    }

    foreach ($target in $Paths) {
        if (-not (Test-Path -LiteralPath $target)) {
            throw "Binary to sign does not exist: $target"
        }
        $args = @('sign', '/f', $pfxToUse)
        if (-not [string]::IsNullOrEmpty($certPassword)) {
            $args += @('/p', $certPassword)
        }
        $args += @('/tr', 'http://timestamp.digicert.com', '/td', 'sha256', '/fd', 'sha256', $target)

        & $signtool.FullName @args
        if ($LASTEXITCODE -ne 0) {
            throw "signtool.exe failed for '$target' with exit code $LASTEXITCODE"
        }
    }
} finally {
    if ($tempPfx -and (Test-Path -LiteralPath $tempPfx)) {
        Remove-Item -LiteralPath $tempPfx -Force -ErrorAction SilentlyContinue
    }
}
