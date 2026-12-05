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

if (-not $PythonPath) {
    $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
    if ($pythonCommand) {
        $PythonPath = $pythonCommand.Source
    }
    else {
        $pyLauncher = Get-Command py -ErrorAction SilentlyContinue
        if ($pyLauncher) {
            $PythonPath = (& $pyLauncher.Source -3 -c "import sys; print(sys.executable)" 2>$null | Select-Object -First 1)
        }
    }

    if (-not $PythonPath -and (Test-Path "$PSScriptRoot/../../python/python.exe")) {
        $PythonPath = (Resolve-Path "$PSScriptRoot/../../python/python.exe").Path
    }
}

if ($PythonPath) {
    $pythonDir = if (Test-Path $PythonPath -PathType Container) { $PythonPath } else { Split-Path $PythonPath -Parent }
    $env:Path = "$pythonDir;$pythonDir\Scripts;$env:Path"
}

xelatex -interaction=nonstopmode --shell-escape main.tex
