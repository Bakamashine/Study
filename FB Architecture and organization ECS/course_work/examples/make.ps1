param(
[switch] $Clear,
[switch] $BDebug
)

function build_asm {
         param([System.IO.FileInfo] $asm_file)
         
         if (Test-Path $asm_file) {
             if (-not $BDebug) {
            nasm -f win64 $asm_file  -o asm.obj
            gcc asm.obj -o ($asm_file.ToString() + ".exe")
             }
             else {
            nasm -g -f win64 $asm_file  -o asm.obj
            gcc -g asm.obj -o ($asm_file.ToString() + ".exe")
             }
            del asm.obj
         } else {
           Write-Warning "$asm_file_name.nasm doesn't exists"
         }
}

function build_c {
         param ([string] $c_file)
         if (Test-Path $c_file) {
             if ($BDebug) {
            gcc $c_file -o  ($c_file + ".exe") 
            } else {
            
            gcc -g $c_file -o  ($c_file + ".exe") 
}
         } else {
           Write-Warning "$c_file_name.c doesn't exists"
         }
}

if ($Clear) {
    del *.exe, *.obj
    return
}


$allowed_ext = @(".nasm", ".c")
foreach ($file in Get-ChildItem) {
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
    Write-Host "File: $file"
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
}
