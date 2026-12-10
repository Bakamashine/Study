param(
    [switch] $ClearAllOutput,
    [Alias('WihoutPdf')]
    [switch] $WithoutPdf,
    [string] $PythonPath
)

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
    # Prefer the bundled embedded Python, then a working interpreter from PATH.
    # The Microsoft Store 'python.exe' alias is not a real interpreter, so test it.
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
Write-Host "Building latex project..."
for ($i=0; $i -lt 3;$i++) {
    xelatex -interaction=nonstopmode --shell-escape main.tex
}
