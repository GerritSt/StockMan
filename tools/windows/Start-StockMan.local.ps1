# Windows PowerShell 5.1 and PowerShell 7. Run from the KB project folder.
[CmdletBinding()]
param([switch]$PrepareOnly, [switch]$SkipUpdate)
$ErrorActionPreference = 'Stop'
$project = $PSScriptRoot
$kb = (Resolve-Path -LiteralPath (Join-Path $project '..\..')).Path
$relative = 'projects/stockman/repo'
$repo = Join-Path $kb $relative
$url = 'https://github.com/GerritSt/StockMan.git'
$workspace = Join-Path $repo 'StockMan.code-workspace'
function Invoke-StockManGit([string]$Directory, [string[]]$Arguments) {
    $output = & git -C $Directory @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Git stopped in $Directory ($($Arguments[0])). See the message above." }
    return $output
}
function Read-StockManGit([string[]]$Arguments) {
    Invoke-StockManGit $repo $Arguments
}

if (!(Get-Command git -ErrorAction SilentlyContinue)) { throw 'Install Git for Windows and reopen PowerShell.' }
if ((Join-Path $project 'repo') -ne $repo -or !(Test-Path -LiteralPath (Join-Path $kb '.gitmodules'))) {
    throw 'Expected the launcher in the KB under projects\stockman. Check the KB is current.'
}
$spec = Invoke-StockManGit $kb @('config','-f','.gitmodules','--get','submodule.stockman.url')
$path = Invoke-StockManGit $kb @('config','-f','.gitmodules','--get','submodule.stockman.path')
$entry = Invoke-StockManGit $kb @('ls-files','--stage','--',$relative)
if ($spec -ne $url -or $path -ne $relative -or "$entry" -notmatch '^160000 ([0-9a-f]+) 0\s') {
    throw 'The KB does not register the expected StockMan submodule. Check the KB checkout first.'
}
$pin = $Matches[1]
if ((Test-Path -LiteralPath $repo) -and ((Get-Item -LiteralPath $repo -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'The checkout is a link or junction. Inspect its destination before proceeding.'
}
if (!(Test-Path -LiteralPath (Join-Path $repo '.git'))) {
    if ($SkipUpdate) { throw 'Run once without -SkipUpdate to initialise StockMan.' }
    if ((Test-Path -LiteralPath $repo) -and (Get-ChildItem -LiteralPath $repo -Force | Select-Object -First 1)) {
        throw 'The repo folder contains files but no Git checkout. Leave them in place for review.'
    }
    $override = & git -C $kb config --local --get submodule.stockman.url
    if ($LASTEXITCODE -gt 1 -or ($override -and $override -ne $url)) { throw 'Unexpected local submodule URL.' }
    Write-Host 'Initialising the StockMan submodule...'
    Invoke-StockManGit $kb @('submodule','update','--init','--',$relative)
}
if ((Read-StockManGit @('config','--get','remote.origin.url')) -ne $url -or
    (Read-StockManGit @('rev-parse','--show-prefix'))) { throw 'Unexpected Git root or origin. Check repo before continuing.' }
$branch = Read-StockManGit @('branch','--show-current')
$head = Read-StockManGit @('rev-parse','HEAD')
$changes = Read-StockManGit @('status','--porcelain')
if (!$SkipUpdate) {
    if ($changes) { throw 'Local changes found. Open the workspace directly or use -SkipUpdate. No updates applied.' }
    if ($branch -ne 'development' -and (($branch -and $branch -ne 'main') -or $head -ne $pin)) {
        throw 'Another branch or an unpinned commit is open. Use -SkipUpdate to work on it.'
    }
    Write-Host 'Checking development for updates...'
    Read-StockManGit @('fetch','--no-recurse-submodules','origin','refs/heads/development:refs/remotes/origin/development')
    if ($branch -ne 'development') {
        & git -C $repo show-ref --verify --quiet refs/heads/development
        if ($LASTEXITCODE -eq 1) {
            Read-StockManGit @('switch','--track','-c','development','origin/development')
        } elseif ($LASTEXITCODE -eq 0) {
            Read-StockManGit @('switch','development')
        } else { throw 'Could not check development.' }
    }
    Read-StockManGit @('merge','--ff-only','--no-edit','origin/development')
}
Read-StockManGit @('status','--short','--branch')
if (!(Test-Path -LiteralPath $workspace -PathType Leaf)) { throw 'StockMan.code-workspace is missing on this branch.' }
$client = Join-Path $repo 'stockman'
$envPath = Join-Path $client '.env'
if (!(Test-Path -LiteralPath $envPath)) {
    [IO.File]::Copy((Join-Path $client '.env.example'), $envPath, $false)
}
Write-Host "Workspace ready at $workspace"
Write-Host 'The KB may show repo as modified. Keep its reviewed submodule reference unstaged.'
if ($PrepareOnly) { return }
if (!(Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw 'Flutter was not found on PATH. Add the Flutter SDK bin directory to your user Path, reopen the terminal and try again.'
}
Push-Location -LiteralPath $client
try {
    & flutter --version
    if ($LASTEXITCODE) { throw 'Flutter could not start. Check flutter doctor -v.' }
    & flutter pub get --enforce-lockfile
    if ($LASTEXITCODE) { throw 'Check flutter doctor -v and the project SDK version. Do not regenerate the lockfile.' }
    & flutter devices
    if ($LASTEXITCODE) { throw 'Check flutter doctor -v and Android USB authorisation.' }
} finally { Pop-Location }
if (Get-Command code -ErrorAction SilentlyContinue) {
    & code --new-window $workspace
    if ($LASTEXITCODE) { throw "Open $workspace directly with VS Code." }
} else { Write-Host "In VS Code use File > Open Workspace from File and select $workspace." }
Write-Host 'Install the recommended Flutter extension, select the Android phone and press F5 with StockMan - Demo.'
