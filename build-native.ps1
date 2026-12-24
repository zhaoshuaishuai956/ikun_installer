param([ValidateSet('2612','1847')]$Version='2612',[string]$Sources="$PSScriptRoot\..\plugins",[string]$Root,[string[]]$Only)
$ErrorActionPreference='Stop'
if(!$Root){$Root=if($Version -eq '2612'){"$env:ProgramFiles\Siemens\DC 2612"}else{"$env:ProgramFiles\Siemens\NX 1847"}}
$ug="$Root\UGOPEN"
if((Get-Item "$Root\NXBIN\ugraf.exe").VersionInfo.FileMajorPart -ne [int]$Version -or !(Test-Path "$ug\uf.h")){throw "Wrong SDK $Root"}
$vs=& "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
cmd.exe /d /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && set" | ForEach-Object {if($_ -match '^([^=]+)=(.*)$'){Set-Item "Env:$($Matches[1])" $Matches[2]}}
$out="$PSScriptRoot\out\$Version"
$Sources=(Resolve-Path $Sources).Path
[array]$extra=if($Version -eq "2612"){"libnxopencppcore.lib"}else{@()}
$defines=if($Version -eq '2612'){'/DIKUN_DC2612'}else{'/DIKUN_NX1847'}
$failed=@()
foreach($n in @((Get-Content "$PSScriptRoot\plugins.json" -Raw|ConvertFrom-Json).plugins.repo + 'ikun_updater')){
 if($Only -and $n -notin $Only){continue}
 $p="$Sources\$n"
 if($n -eq 'ikun_updater'){$p="$PSScriptRoot\nxplugin"}
 $obj=New-Item -ItemType Directory -Force "$out\obj\$n"
 $cpp=@((Get-ChildItem "$p\*.cpp" -Exclude 'test_*').FullName)
 if($n -eq 'MultiEntityNester'){$cpp+=@('Raster','Packer','NestApi','ExtSolve','PackGravity','PackCavity')|ForEach-Object {"$p\src\nest\$_.cpp"}}
 Push-Location $obj.FullName
 try{
 Write-Host "$Version $n"
 & cl.exe /nologo /LD /MP4 /EHsc /MD /O2 /std:c++17 $defines /DNDEBUG /utf-8 /DWIN32 /D_WINDOWS /D_CRT_SECURE_NO_WARNINGS /I"$ug" /I"$p\src\nest" @cpp /link /OUT:"$n.dll" /LIBPATH:"$ug" @extra libufun.lib libnxopencpp.lib libnxopenuicpp.lib libnxopencpp_features.lib libnxopencpp_geometricutilities.lib libnxopencpp_annotations.lib libnxopencpp_tooling.lib libugopenint.lib user32.lib gdi32.lib comctl32.lib shell32.lib advapi32.lib *> build.log
 if($LASTEXITCODE){$failed+=$n; Get-Content build.log -Tail 3}
 }finally{Pop-Location}
}
if($failed){throw "Failed $failed"}
