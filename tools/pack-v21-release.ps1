[CmdletBinding()]
param(
    [string] $X64Input = "build/v2-x86-x64-only-static/upx.exe",
    [string] $X86Input = "build/v2-i686-x86-x64-only-static/upx.exe",
    [string] $OutputDirectory = "dist/V2.1-x86-x64-small-LZMA"
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot

function Resolve-RepoPath([string] $Path) {
    if ([System.IO.Path]::IsPathRooted($Path)) {
        return [System.IO.Path]::GetFullPath($Path)
    }
    return [System.IO.Path]::GetFullPath((Join-Path $repoRoot $Path))
}

function Invoke-Upx([string] $Executable, [string[]] $Arguments) {
    & $Executable @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "UPX failed with exit code ${LASTEXITCODE}: $Executable $($Arguments -join ' ')"
    }
}

$x64 = Resolve-RepoPath $X64Input
$x86 = Resolve-RepoPath $X86Input
$output = Resolve-RepoPath $OutputDirectory

foreach ($input in @($x64, $x86)) {
    if (-not (Test-Path -LiteralPath $input -PathType Leaf)) {
        throw "Input executable not found: $input"
    }
    $version = (& $input --version-short | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $version -notmatch [regex]::Escape("V2.1")) {
        throw "Input does not report a successful V2.1 version: $input"
    }
}

New-Item -ItemType Directory -Path $output -Force | Out-Null
$releaseFiles = @(
    @{ Input = $x64; Name = "upx-x64.exe" },
    @{ Input = $x86; Name = "upx-x86.exe" }
)

foreach ($item in $releaseFiles) {
    $target = Join-Path $output $item.Name
    $temp = Join-Path $output (".{0}.{1}.tmp.exe" -f $item.Name, [guid]::NewGuid())
    try {
        Invoke-Upx $item.Input @("--small", "--lzma", "-o", $temp, $item.Input)
        Invoke-Upx $item.Input @("-t", $temp)
        $version = (& $temp --version-short | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $version -notmatch [regex]::Escape("V2.1")) {
            throw "Packed executable failed its version smoke check: $temp"
        }
        Move-Item -LiteralPath $temp -Destination $target -Force
    } finally {
        if (Test-Path -LiteralPath $temp) {
            Remove-Item -LiteralPath $temp
        }
    }
}

$checksums = Get-ChildItem -LiteralPath $output -Filter "upx-*.exe" |
    Sort-Object Name |
    ForEach-Object {
        "{0}  {1}" -f (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash.ToLowerInvariant(), $_.Name
    }
[System.IO.File]::WriteAllText(
    (Join-Path $output "SHA256SUMS.txt"),
    ([string]::Join("`n", $checksums) + "`n"),
    [System.Text.Encoding]::ASCII
)

Get-ChildItem -LiteralPath $output -Filter "upx-*.exe" |
    Select-Object Name, Length
