[CmdletBinding()]
param(
    [string]$QtDir,
    [string]$MinGWDir
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path -Parent $PSScriptRoot
$buildDir = Join-Path $projectDir 'build-package'

function Get-CacheValue {
    param([string]$Name)

    foreach ($directory in @('build-package', 'build-release', 'build')) {
        $cache = Join-Path $projectDir "$directory/CMakeCache.txt"
        if (Test-Path -LiteralPath $cache) {
            $match = Select-String -LiteralPath $cache -Pattern "^$([regex]::Escape($Name)):[^=]+=(.+)$" |
                Select-Object -First 1
            if ($match) {
                return $match.Matches[0].Groups[1].Value
            }
        }
    }
}

function Get-ToolPath {
    param([string]$Name)

    $command = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($command) {
        return $command.Source
    }
}

function Invoke-Tool {
    param([string]$Program, [string[]]$Arguments)

    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Program failed (exit code $LASTEXITCODE)."
    }
}

if (-not $QtDir) {
    $cachedQt = Get-CacheValue 'Qt6_DIR'
    if ($cachedQt -and (Test-Path -LiteralPath $cachedQt)) {
        $QtDir = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $cachedQt))
    } else {
        $deployTool = Get-ToolPath 'windeployqt.exe'
        if ($deployTool) {
            $QtDir = Split-Path -Parent (Split-Path -Parent $deployTool)
        }
    }
}

if (-not $MinGWDir) {
    $compiler = Get-CacheValue 'CMAKE_CXX_COMPILER'
    if (-not $compiler -or -not (Test-Path -LiteralPath $compiler)) {
        $compiler = Get-ToolPath 'g++.exe'
    }
    if ($compiler) {
        $MinGWDir = Split-Path -Parent (Split-Path -Parent $compiler)
    }
}

if (-not $QtDir -or -not $MinGWDir) {
    throw 'Cannot locate the Qt/MinGW kit. Pass -QtDir and -MinGWDir explicitly (see README.md).'
}

$QtDir = (Resolve-Path -LiteralPath $QtDir).ProviderPath
$MinGWDir = (Resolve-Path -LiteralPath $MinGWDir).ProviderPath
$qtBin = Join-Path $QtDir 'bin'
$compilerBin = Join-Path $MinGWDir 'bin'
$deployTool = Join-Path $qtBin 'windeployqt.exe'
$compiler = Join-Path $compilerBin 'g++.exe'

foreach ($tool in @($deployTool, $compiler)) {
    if (-not (Test-Path -LiteralPath $tool -PathType Leaf)) {
        throw "Required tool not found: $tool"
    }
}

$originalPath = $env:Path
try {
    $env:Path = "$qtBin;$compilerBin;$originalPath"
    $cmake = Get-ToolPath 'cmake.exe'
    $ninja = Get-ToolPath 'ninja.exe'
    if (-not $cmake -or -not $ninja) {
        throw 'CMake and Ninja must be available on PATH. Run from a Qt development terminal.'
    }

    # CMake stores these values in generated scripts; use forward slashes.
    $cmakeQtDir = $QtDir.Replace('\', '/')
    $cmakeCompiler = $compiler.Replace('\', '/')
    $cmakeNinja = $ninja.Replace('\', '/')

    Write-Host "Qt:    $QtDir"
    Write-Host "MinGW: $MinGWDir"
    Write-Host '[1/4] Configure Release build'
    Invoke-Tool -Program $cmake -Arguments @(
        '-S', $projectDir, '-B', $buildDir, '-G', 'Ninja',
        '-DCMAKE_BUILD_TYPE=Release', "-DCMAKE_MAKE_PROGRAM=$cmakeNinja",
        "-DCMAKE_PREFIX_PATH=$cmakeQtDir", "-DQt6_DIR=$cmakeQtDir/lib/cmake/Qt6",
        "-DCMAKE_CXX_COMPILER=$cmakeCompiler"
    )

    Write-Host '[2/4] Build'
    Invoke-Tool -Program $cmake -Arguments @('--build', $buildDir, '--parallel', '2')

    # Use a new directory each time to avoid mixing old and new deployment files.
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    $packageName = "Tetris-$stamp"
    $outputDir = Join-Path $projectDir 'out'
    $packageDir = Join-Path $outputDir $packageName
    $archive = Join-Path $outputDir "$packageName.zip"
    New-Item -ItemType Directory -Path $packageDir | Out-Null
    $executable = Join-Path $packageDir 'apptetris-qml.exe'
    Copy-Item -LiteralPath (Join-Path $buildDir 'apptetris-qml.exe') -Destination $executable

    Write-Host '[3/4] Deploy Qt dependencies'
    Invoke-Tool -Program $deployTool -Arguments @(
        '--release', '--compiler-runtime', '--qmldir', (Join-Path $projectDir 'qml'), $executable
    )
    foreach ($name in @('LICENSE', 'README.md')) {
        Copy-Item -LiteralPath (Join-Path $projectDir $name) -Destination $packageDir
    }

    Write-Host '[4/4] Create ZIP'
    Compress-Archive -LiteralPath $packageDir -DestinationPath $archive
    Write-Host "Done. Application: $executable"
    Write-Host "Release archive: $archive"
} finally {
    $env:Path = $originalPath
}
