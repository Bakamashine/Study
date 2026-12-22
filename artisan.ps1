<#
.SYNOPSIS
    Helper script for creating and building lab LaTeX projects.

.DESCRIPTION
    -CreateLatexProject scaffolds a new project from Programs\texstyles.
    -AllBuildLatexProject builds an existing project with make and merges
    main.pdf with title.pdf.

.PARAMETER Help
    Displays help and exits without validating any paths.

.PARAMETER ClearDirectory
    Reserved for future use; currently does nothing.

.PARAMETER CreateLatexProject
    Create a new LaTeX project under -Directory.

.PARAMETER AllBuildLatexProject
    Build and merge an existing LaTeX project in -Directory.

.PARAMETER Directory
    Existing directory to work in. Required by -CreateLatexProject and
    -AllBuildLatexProject.

.PARAMETER LabNumber
    Lab number; the new project directory is named '<LabNumber>lab'.

.PARAMETER Workname
    New project directory name. Required when -LabNumber is not supplied.

.PARAMETER Debug
    Print debug messages.

.PARAMETER Format
    Format example files (NASM, C, C++, TeX).

.EXAMPLE
    .\artisan.ps1 -Help

.EXAMPLE
    .\artisan.ps1 -CreateLatexProject -Directory 'D:\Projects\Study' -LabNumber 2

.EXAMPLE
    .\artisan.ps1 -AllBuildLatexProject -Directory 'D:\Projects\Study\2lab'

.NOTES
    Use Get-Help .\artisan.ps1 -Full for the same information.
#>
param(
    [Alias('h')]
    [switch]$Help,
    [switch]$ClearDirectory,
    [switch]$CreateLatexProject,
    [switch]$AllBuildLatexProject,
    [string]$Directory,
    [string]$LabNumber,
    [string]$Workname,
    [switch]$Debug,
    [Alias('f')]
    [switch]$Format,
    [switch]$GetPathScript
)


function Write-DebugMsg {
    param([string]$Message)
    if ($Debug) {
        Write-Host "[debug] $Message"
    }
}

function checkIsNotExists {
  [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    Write-DebugMsg "checking path: $Path"
    if (-not (Test-Path -Path $Path)) {
        throw "The path '$Path' does not exist."
    }
    Write-DebugMsg "path exists: $Path"
    return $Path
}

function Show-Help {
    Write-Host @'
artisan.ps1 - helper for lab LaTeX projects

Usage:
  .\artisan.ps1 [-Help] [-CreateLatexProject | -AllBuildLatexProject]
                [-ClearDirectory] [-Directory <path>]
                [-LabNumber <n> | -Workname <name>] [-Debug] [-Format]

Parameters:
  -Help, -h                 Show this help and exit.
  -CreateLatexProject       Create a new LaTeX project in -Directory from
                            Programs\texstyles.
  -AllBuildLatexProject     Run make in an existing project and merge
                            main.pdf with title.pdf into merged.pdf.
  -ClearDirectory           Reserved for future use; currently does nothing.
  -Directory <path>         Existing directory to work in; required by
                            -CreateLatexProject and -AllBuildLatexProject.
  -LabNumber <n>            Lab number; new project directory is '<n>lab'.
  -Workname <name>          New project directory name; required when
                            -LabNumber is omitted.
  -Debug                    Print debug messages.
  -Format                   Format example files (NASM, C, C++, TeX).
  -GetPathScript            Script path
Examples:
  .\artisan.ps1 -Help
  .\artisan.ps1 -CreateLatexProject -Directory 'D:\Projects\Study' -LabNumber 2
  .\artisan.ps1 -CreateLatexProject -Directory 'D:\Projects\Study' -Workname 'My lab'
  .\artisan.ps1 -AllBuildLatexProject -Directory 'D:\Projects\Study\2lab'
  .\artisan.ps1 -Format

'@

    return
}

if ($Help) {
    Show-Help
    return
}

if ($GetPathScript) {
    Write-Host $PSScriptRoot
    return $PSScriptRoot
}

$programsDir = Join-Path $PSScriptRoot 'Programs'
$compiledDir = Join-Path $programsDir 'Compiled'
$pdfMergerDir = Join-Path $compiledDir "PdfMerger"
$pdfMergerExe = Join-Path $pdfMergerDir 'PdfMerger.exe'
$texStylesDir = Join-Path $programsDir "texstyles"
$formattersDir = Join-Path $programsDir 'Formatters'
$texFormatter = Join-Path $formattersDir 'tex-fmt.exe'
$nasmFormatter = Join-Path $formattersDir 'nasmfmt.exe'
$clangFormatConfig = Join-Path $formattersDir '.clang-format'

Write-DebugMsg "programsDir: $programsDir"
Write-DebugMsg "compiledDir: $compiledDir"
Write-DebugMsg "pdfMergerExe: $pdfMergerExe"
Write-DebugMsg "formattersDir: $formattersDir"
Write-DebugMsg "texFormatter: $texFormatter"
Write-DebugMsg "nasmFormatter: $nasmFormatter"
Write-DebugMsg "clangFormatConfig: $clangFormatConfig"

#checkIsNotExists $programsDir
#checkIsNotExists $compiledDir
#checkIsNotExists $pdfMergerExe

if ($AllBuildLatexProject) {
    Write-DebugMsg 'AllBuildLatexProject started.'
    if (-not $Directory) {
        throw '-Directory is required for -AllBuildLatexProject.'
    }
    Write-DebugMsg "Directory: $Directory"
    checkIsNotExists $Directory
    $mainFile = Join-Path $Directory "main.tex"
    $gostStyle = Join-Path $Directory "gost.sty"
    Write-DebugMsg "mainFile: $mainFile"
    Write-DebugMsg "gostStyle: $gostStyle"
    if ((Test-Path $mainFile) -and (Test-Path $gostStyle)) {
        Write-DebugMsg "running make in $Directory"
        Set-Location $Directory
        try {
            make
            if ($LASTEXITCODE -ne 0) {
                # throw "Makefile returned $LASTEXITCODE with error"
                & "./make.ps1"
            }
        } finally {
            Pop-Location
        }
        Write-DebugMsg 'make finished successfully.'

        Set-Location $PSScriptRoot 
        $mainPdf = Join-Path $Directory "main.pdf"
        $titlePdf = Join-Path $Directory "title.pdf"
        checkIsNotExists $mainPdf
        checkIsNotExists $titlePdf
        Write-DebugMsg "merging '$mainPdf' and '$titlePdf'"
        # & $pdfMergerExe "$mainPdf" "$titlePdf"
        & $pdfMergerExe "$titlePdf" "$mainPdf"
        if ($LASTEXITCODE -ne 0) {
            throw "PDF Merger failed. Exit code: $LASTEXITCODE"
        }
        Write-DebugMsg 'PDF merge finished successfully.'
        $outputPdf = Join-Path $pdfMergerDir "merged.pdf"
        if (-not (Test-Path $outputPdf)) {
            $outputPdf = Join-Path $PSScriptRoot "merged.pdf"
        }
        Write-DebugMsg "copying '$outputPdf' to '$Directory'"
        Copy-Item $outputPdf $Directory -Force
        Write-DebugMsg 'AllBuildLatexProject finished.'
    } else {
        Write-DebugMsg 'main.tex or gost.sty not found; skipping build.'
    }
}

if ($CreateLatexProject) {
    Write-DebugMsg 'CreateLatexProject started.'
    if (-not $Directory) {
        throw '-Directory is required for -CreateLatexProject.'
    }
    Write-DebugMsg "Directory: $Directory"
    checkIsNotExists $Directory
    $newDir = $null
    if (-not $LabNumber) {
        if (-not $Workname) {
            throw '-Workname is required when -LabNumber is omitted.'
        }
        $newDir = Join-Path $Directory $Workname
    } else {
        $newDir = Join-Path $Directory ($LabNumber + "lab")
    }
    Write-DebugMsg "newDir: $newDir"

    Write-DebugMsg "creating directory '$newDir'"
    New-Item -ItemType Directory $newDir

    $requiredFiles = @("gost.sty", "main.tex", "Makefile", "img")
    foreach ($file in $requiredFiles) {
        $filePath = Join-Path $texStylesDir $file
        checkIsNotExists $filePath
        Write-DebugMsg "copying '$filePath' to '$newDir'"
        Copy-Item -Recurse $filePath $newDir
    }
    Write-DebugMsg 'CreateLatexProject finished.'

    #$gostFile = Join-Path $texStylesDir "gost.sty"
    #$mainFile = Join-Path $texStylesDir "main.tex"
    #$makefile = Join-Path $texStylesDir "Makefile"
    #$images = Join-Path $texStylesDir "img"
    #checkIsNotExists $mainFile
    #checkIsNotExists $gostFile
    #checkIsNotExists $makefile
    #Copy-Item $mainFile $newDir
    #Copy-item $gostFile $newDir
    #Copy-Item $makefile $newDir
    #Copy-Item -Recurse $images $newDir 
}

if ($Format) {
    Write-DebugMsg 'Format started.'
    $nasm_files = Get-ChildItem -Recurse -File -Include *.asm
    $c_files = Get-ChildItem -Recurse -File -Include *.cpp, *.h, *.c, *.hpp
    $tex_files = Get-ChildItem -Recurse -File -Include *.tex, *.sty
    Write-DebugMsg "nasm files: $(@($nasm_files).Count)"
    Write-DebugMsg "c files: $(@($c_files).Count)"
    Write-DebugMsg "tex files: $(@($tex_files).Count)"

    foreach ($nasm_file in $nasm_files) {
        Write-DebugMsg "formatting '$($nasm_file.FullName)'"
        & $nasmFormatter $nasm_file.FullName
        Write-DebugMsg "nasmfmt exit code: $LASTEXITCODE"
    }
    foreach ($c_file in $c_files) {
        Write-DebugMsg "formatting '$($c_file.FullName)'"
        clang-format.exe -i "-style=file:$clangFormatConfig" $c_file.FullName
        Write-DebugMsg "clang-format exit code: $LASTEXITCODE"
    }
    foreach ($tex_file in $tex_files) {
        Write-DebugMsg "formatting '$($tex_file.FullName)'"
        & $texFormatter $tex_file.FullName
        Write-DebugMsg "tex-fmt exit code: $LASTEXITCODE"
    }
    Write-DebugMsg 'Format finished.'
}
