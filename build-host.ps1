param(
    [ValidateSet('2612','1847')][string]$Version='2612',
    [string]$Sources="$PSScriptRoot\..\plugins",
    [string]$Root,
    [switch]$ReuseNative
)
$ErrorActionPreference='Stop'
if (!$ReuseNative) {
    & "$PSScriptRoot\build-native.ps1" -Version $Version -Sources $Sources -Root $Root
}
$label=if ($Version -eq '2612') {'DC2612'} else {'NX1847'}
$out="$PSScriptRoot\out\$Version"
$payload=New-Item -ItemType Directory "$out\payload-$([guid]::NewGuid().ToString('N'))"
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
$dest="$PSScriptRoot\..\release\$label"
dotnet publish "$PSScriptRoot\ikun_installer.csproj" -c Release -o $dest "-p:HostVersion=$Version" "-p:NativePayload=$payload" -p:NuGetAudit=false -p:EnableCompressionInSingleFile=true
if ($LASTEXITCODE) {throw 'Publish failed'}
$exe="$dest\ikun_installer.exe"
$report="$out\verify.txt"
$process=Start-Process -FilePath $exe -ArgumentList '--verify' -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $report
if ($process.ExitCode) {throw "Verification failed $report"}
$lines=Get-Content $report
if ($lines[0] -ne $Version) {throw 'Wrong target'}
foreach ($file in Get-ChildItem $payload,$startup -File) {
    $hash=(Get-FileHash $file.FullName).Hash
    if ("$hash $($file.Name)" -notin $lines) {throw "Resource mismatch $file"}
}
Get-FileHash $exe
