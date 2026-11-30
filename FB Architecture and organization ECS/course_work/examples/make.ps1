function build_asm {
         param([System.IO.FileInfo] $asm_file)
         if (Test-Path $asm_file) {
            nasm -f win64 $asm_file  -o asm.obj
            gcc asm.obj -o ($asm_file.ToString() + ".exe")
            del asm.obj
         } else {
           Write-Warning "$asm_file_name.asm doesn't exists"
         }
}

function build_c {
         param ([string] $c_file_name)
         if (Test-Path $c_file_name) {
            gcc "$c_file_name.c" -o "$c_file_name.c.exe"
         } else {
           Write-Warning "$c_file_name.c doesn't exists"
         }
}

foreach ($file in Get-ChildItem) {
    Write-Host "File: $file"
    $ext = $file.Extension
    if ($ext -eq ".ps1") {
        continue
    }

    if ($ext -eq ".c") {
        build_c $file.BaseName
    }
    elseif ($ext -eq ".asm") {
        build_asm $file
    }
}