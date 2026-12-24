param(
    [string]$DcRoot,
    [string]$Sources="$PSScriptRoot\..\plugins",
    [string]$NxRoot,
    [switch]$ReuseNative
)
$ErrorActionPreference='Stop'
foreach ($Version in '2612','1847') {
$Root=if($Version -eq '2612'){$DcRoot}else{$NxRoot}
if (!$ReuseNative) {
    & "$PSScriptRoot\build-native.ps1" -Version $Version -Sources $Sources -Root $Root
}

$out="$PSScriptRoot\out\$Version"
$payload=New-Item -ItemType Directory -Force "$PSScriptRoot\out\payload\$Version"
$projects=(Get-Content "$PSScriptRoot\plugins.json" -Raw|ConvertFrom-Json).plugins.repo
foreach ($name in $projects + 'ikun_updater') {
    Copy-Item -LiteralPath "$out\obj\$name\$name.dll" -Destination $payload
    if ($name -ne 'ikun_updater') {
        Copy-Item -LiteralPath "$Sources\$name\$name.dlx" -Destination $payload
    }
}
foreach ($file in 'single_line_text\slfont.dat','plate_dwg_export\dxfdwg_export.def','type_layout\type_layout_dxfdwg_export.def','type_layout\type_layout_guide.bmp') {
    Copy-Item -LiteralPath "$Sources\$file" -Destination $payload
}
$startup="$PSScriptRoot\DeployResources\startup"
foreach ($line in Get-Content "$startup\custom.men") {
    if ($line -match '^\s*(ACTIONS|BITMAP)\s+(\S+)') {
        $dir=if ($Matches[1] -eq 'ACTIONS') {$payload} else {$startup}
        if (!(Test-Path "$dir\$($Matches[2])")) {throw "Missing $line"}
    }
}
if ((Get-ChildItem $payload -File).Count -ne 21) {throw "Unexpected payload $payload"}
}
$dest="$PSScriptRoot\..\release"
dotnet publish "$PSScriptRoot\ikun_installer.csproj" -c Release -o $dest -p:NuGetAudit=false
if ($LASTEXITCODE) {throw 'Publish failed'}
$exe="$dest\ikun_installer.exe"
foreach ($Version in '2612','1847') {
$payload="$PSScriptRoot\out\payload\$Version"
$report="$PSScriptRoot\out\$Version\verify.txt"
$process=Start-Process -FilePath $exe -ArgumentList "--verify --host $Version" -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $report
if ($process.ExitCode) {throw "Verification failed $report"}
$lines=Get-Content $report
if ($lines[0] -ne $Version) {throw 'Wrong target'}
foreach ($file in Get-ChildItem $payload,$startup -File) {
    $hash=(Get-FileHash $file.FullName).Hash
    if ("$hash $($file.Name)" -notin $lines) {throw "Resource mismatch $file"}
}
}
Get-FileHash $exe
