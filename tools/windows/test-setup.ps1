$ErrorActionPreference = 'Stop'
$kb = Join-Path $env:RUNNER_TEMP 'Mock KB'
$source = Join-Path $env:RUNNER_TEMP 'StockMan seed'
$project = Join-Path $kb 'projects\stockman'
$repo = Join-Path $project 'repo'
$launcher = Join-Path $project 'Start-StockMan.local.ps1'
$url = 'https://github.com/GerritSt/StockMan.git'
function Assert-StockManTest($Result, $Description) {
    if (!$Result) { throw $Description }
    Write-Host "Passed $Description"
}
function Invoke-TestGit([string]$Directory, [string[]]$Arguments) {
    $result = & git -C $Directory @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Test git failed at $Arguments" }
    return $result
}
function Expect-StockManStop($Pattern) {
    try { & $launcher -PrepareOnly } catch {
        Assert-StockManTest ($_.Exception.Message -like $Pattern) $Pattern
        return
    }
    throw "Expected a safe stop for $Pattern"
}
$env:GIT_AUTHOR_NAME = $env:GIT_COMMITTER_NAME = 'Test'
$env:GIT_AUTHOR_EMAIL = $env:GIT_COMMITTER_EMAIL = 'test@example.invalid'
$null = New-Item -ItemType Directory -Path $project, "$source\stockman"
Copy-Item "$PSScriptRoot\Start-StockMan.local.ps1" $launcher
Invoke-TestGit $source @('init','-b','main')
Set-Content "$source\stockman\.env.example" 'dummy'
Set-Content "$source\.gitignore" '.env'
Invoke-TestGit $source @('add','.')
Invoke-TestGit $source @('commit','-m','baseline')
$baseline = Invoke-TestGit $source @('rev-parse','HEAD')
Invoke-TestGit $source @('switch','-c','development')
Set-Content "$source\StockMan.code-workspace" '{}'
Invoke-TestGit $source @('add','.')
Invoke-TestGit $source @('commit','-m','workspace')
Invoke-TestGit $kb @('init','-b','main')
Invoke-TestGit $kb @('config','-f','.gitmodules','submodule.stockman.path','projects/stockman/repo')
Invoke-TestGit $kb @('config','-f','.gitmodules','submodule.stockman.url',$url)
Invoke-TestGit $kb @('add','.gitmodules')
Invoke-TestGit $kb @('update-index','--add','--cacheinfo',"160000,$baseline,projects/stockman/repo")
Invoke-TestGit $kb @('commit','-m','private parent')
# Redirect the test process to a temporary local repository. No user Git settings change.
$env:GIT_CONFIG_COUNT = '2'
$env:GIT_CONFIG_KEY_0 = "url.$($source.Replace('\','/')).insteadOf"
$env:GIT_CONFIG_VALUE_0 = $url
$env:GIT_CONFIG_KEY_1 = 'protocol.file.allow'
$env:GIT_CONFIG_VALUE_1 = 'always'
$null = New-Item -ItemType Directory -Path $repo
Set-Content "$repo\manual.txt" 'unique'
Expect-StockManStop '*no Git checkout*'
Move-Item -LiteralPath "$repo\manual.txt" -Destination "$project\manual.txt"
& $launcher -PrepareOnly
Assert-StockManTest ((Invoke-TestGit $repo @('branch','--show-current')) -eq 'development') 'initial checkout'
Assert-StockManTest ((Get-Content "$repo\stockman\.env") -eq 'dummy') 'example creation'
Set-Content "$repo\stockman\.env" 'kept'
Set-Content "$source\new.md" 'new work'
Invoke-TestGit $source @('add','.')
Invoke-TestGit $source @('commit','-m','advance')
& $launcher -PrepareOnly
Assert-StockManTest (Test-Path "$repo\new.md") 'fast forward'
Assert-StockManTest ((Get-Content "$repo\stockman\.env") -eq 'kept') 'preserved settings'
Assert-StockManTest ((Invoke-TestGit $kb @('rev-parse',':projects/stockman/repo')) -eq $baseline) 'preserved KB pin'
Invoke-TestGit $repo @('switch','-c','feature/work')
Expect-StockManStop '*Another branch*'
Set-Content "$repo\new.md" 'local edit'
Expect-StockManStop '*Local changes*'
& $launcher -PrepareOnly -SkipUpdate
Assert-StockManTest ((Get-Content "$repo\new.md") -eq 'local edit') 'kept feature edits'
Assert-StockManTest ((Invoke-TestGit $repo @('branch','--show-current')) -eq 'feature/work') 'kept feature branch'
