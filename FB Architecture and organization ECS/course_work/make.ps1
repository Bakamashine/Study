param(
    [switch] $ClearAllOutput,
    [Alias('WihoutPdf')]
    [switch] $WithoutPdf,
    [string] $PythonPath
)

$artisan = "../../artisan.ps1"

$base_path = & "$artisan" -GetPathScript
Write-Host "Base path project: $base_path"
$magic_app_path = Join-Path $base_path "Programs" "Compiled" "ImageMagick" "magick.exe"


if ($ClearAllOutput) {
    if (-not $WithoutPdf) {
        Remove-Item -ErrorAction SilentlyContinue *.log, *.aux, *.out, *.pdf
    }
    else {
        Remove-Item -ErrorAction SilentlyContinue *.log, *.aux, *.out
    }
    return
}

function Test-Python {
    param([string] $Path)
    if (-not $Path -or -not (Test-Path $Path -PathType Leaf)) {
        return $false
    }
    try {
        $null = & $Path -c "import sys" 2>$null
        return ($LASTEXITCODE -eq 0)
    }
    catch {
        return $false
    }
}

$embeddedPython = Join-Path $PSScriptRoot 'python/python.exe'

if (-not $PythonPath) {
    if (Test-Python $embeddedPython) {
        $PythonPath = $embeddedPython
    }
    else {
        $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if ($pythonCommand -and (Test-Python $pythonCommand.Source)) {
            $PythonPath = $pythonCommand.Source
        }
        else {
            $pyLauncher = Get-Command py -ErrorAction SilentlyContinue
            if ($pyLauncher) {
                $candidate = (& $pyLauncher.Source -3 -c "import sys; print(sys.executable)" 2>$null | Select-Object -First 1)
                if (Test-Python $candidate) {
                    $PythonPath = $candidate
                }
            }
        }
    }
}

if ($PythonPath) {
    $pythonDir = if (Test-Path $PythonPath -PathType Container) { $PythonPath } else { Split-Path $PythonPath -Parent }
    Write-Host "Python path: $pythonDir"
    $env:Path = "$pythonDir;$pythonDir\Scripts;$env:Path"
}


Write-Host "Building examples..."
& ".\examples\make.ps1" -Run
Write-Host "-------------------------------------------------------------"
Write-Host "Building svg objects..."

$svgFiles = Get-ChildItem "svg" -File -Include *.svg -Recurse
Write-Host "All svg files: "
Write-Host $svgFiles
foreach  ($file in $svgFiles) {
    # & $magic_app_path -density 300 -background white -alpha remove -alpha off $file.FullName (Join-Path "img" "$file.png")
    # & $magic_app_path -density 300 -background white -flatten $file.FullName (Join-Path "img" "$file.png")
    & $magic_app_path -density 300 $file.FullName (Join-Path $PSScriptRoot "img" ($file.BaseName + ".png"))
}
# magick -density 300 -background white -alpha remove -alpha off $outSvg $outJpg

Write-Host "-------------------------------------------------------------"
Write-Host "Building latex project..."
for ($i=0; $i -lt 3;$i++) {
    xelatex -interaction=nonstopmode --shell-escape main.tex
}
