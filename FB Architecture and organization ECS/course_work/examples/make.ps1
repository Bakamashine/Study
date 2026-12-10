param(
[switch] $Clear,
[switch] $BDebug,
[switch] $Run

)

function build_asm {
         param([System.IO.FileInfo] $asm_file)
         
         if (Test-Path $asm_file.FullName) {
             $outExe = Join-Path $asm_file.DirectoryName ($asm_file.Name + ".exe")
             $objFile = Join-Path $asm_file.DirectoryName "asm.obj"
             if (-not $BDebug) {
            nasm -f win64 $asm_file.FullName -o $objFile
            gcc $objFile -o $outExe
             }
             else {
            nasm -g -f win64 $asm_file.FullName -o $objFile
            gcc -g $objFile -o $outExe
             }
            Remove-Item $objFile -ErrorAction SilentlyContinue
         } else {
           Write-Warning "$($asm_file.Name) doesn't exist"
         }
}

function build_c {
         param ([System.IO.FileInfo] $c_file)
         if (Test-Path $c_file.FullName) {
             $outExe = Join-Path $c_file.DirectoryName ($c_file.Name + ".exe")
             if ($BDebug) {
            gcc $c_file.FullName -o $outExe
            } else {
            gcc -g $c_file.FullName -o $outExe
}
         } else {
           Write-Warning "$($c_file.Name) doesn't exist"
         }
}

$workDir = if ($PSScriptRoot) { $PSScriptRoot } else { Get-Location }

if ($Clear) {
    Remove-Item (Join-Path $workDir "*.exe"), (Join-Path $workDir "*.obj"), (Join-Path $workDir "*.txt") -ErrorAction SilentlyContinue
    return
}


$allowed_ext = @(".nasm", ".c")
foreach ($file in Get-ChildItem -Path $workDir -File) {
    $st = 1
    foreach ($ext in $allowed_ext) {
        if ($file.Extension -eq $ext) {
            $st = 0;
            break
        }
    }
    if ($st) {
        continue
    }
    Write-Host "File: $($file.Name)"
    $ext = $file.Extension
    if ($ext -eq ".ps1") {
        continue
    }

    if ($ext -eq ".c") {
        build_c $file
    }
    elseif ($ext -eq ".nasm") {
        build_asm $file
    }

    if ($Run) {
        [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

        $exePath = Join-Path $file.DirectoryName ($file.Name + ".exe")
        $time = Measure-Command {
            $script:output = & $exePath 2>&1
            $script:exitCode = $LASTEXITCODE
        }

        $output_file = Join-Path $file.DirectoryName ($file.Name + ".txt")
        if (Test-Path $output_file) {
            Remove-Item $output_file -Force
        }
        $text = @(
            $script:output
            "----------------------------"
            "Exit code: $script:exitCode"
            "Execution time: $($time.TotalMilliseconds) ms"
        ) | ForEach-Object { $_.ToString() }
        $text = ($text -join "`n") + "`n"
        [System.IO.File]::WriteAllText($output_file, $text, (New-Object System.Text.UTF8Encoding($false)))
    }
}

