#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Position=0)][ValidateSet('install','tick','status','uninstall','taskxml')][string]$Action = 'status',
    [Parameter(Position=1)][ValidateRange(60,86400)][int]$IntervalSeconds = 600,
    [string]$Repo = (Split-Path -Parent $PSScriptRoot),
    [string]$StateRoot = (Join-Path $env:LOCALAPPDATA 'npartners\git-autopilot'),
    [string]$GitPath,
    [switch]$NoNotify
)
$ErrorActionPreference = 'Stop'
$Repo = [IO.Path]::GetFullPath($Repo).TrimEnd('\','/')
$sha = [Security.Cryptography.SHA256]::Create()
try { $key = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($Repo.ToLowerInvariant())))).Replace('-','').Substring(0,16) }
finally { $sha.Dispose() }
$StateDir = Join-Path $StateRoot $key
$TaskName = 'npartners-Git-Autopilot-' + $key
$statusPath = Join-Path $StateDir 'status.json'
$marker = Join-Path $StateDir 'conflict-notified'
$lockHandle = $null

function Quote-Arg([string]$Value) {
    # Windows CommandLineToArgvW quoting; never invoke a command shell.
    return '"' + [regex]::Replace([regex]::Replace($Value, '(\\*)"', '$1$1\"'), '(\\+)$', '$1$1') + '"'
}

function Invoke-Git([string[]]$GitArgs) {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $script:GitPath
    $psi.Arguments = ((@('-C', $Repo) + $GitArgs | ForEach-Object { Quote-Arg $_ }) -join ' ')
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
    $psi.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'
    $psi.EnvironmentVariables['GCM_INTERACTIVE'] = 'Never'
    $psi.EnvironmentVariables['GIT_SSH_COMMAND'] = 'ssh -o BatchMode=yes -o ConnectTimeout=15'
    $psi.EnvironmentVariables['GIT_EDITOR'] = 'false'
    $psi.EnvironmentVariables['GIT_SEQUENCE_EDITOR'] = 'false'
    $p = New-Object Diagnostics.Process
    $p.StartInfo = $psi
    try {
        [void]$p.Start()
        $out = $p.StandardOutput.ReadToEndAsync()
        $err = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit(120000)) {
            # Kill the process tree, including credential helpers, before releasing the lock.
            $kill = New-Object Diagnostics.ProcessStartInfo
            $kill.FileName = Join-Path $env:SystemRoot 'System32\taskkill.exe'
            $kill.Arguments = '/PID ' + $p.Id + ' /T /F'
            $kill.UseShellExecute = $false
            $kill.CreateNoWindow = $true
            $killer = [Diagnostics.Process]::Start($kill)
            $killer.WaitForExit()
            $killer.Dispose()
            $p.WaitForExit()
            throw 'Git timed out after 120 seconds. Inspect repository state before retrying.'
        }
        return [pscustomobject]@{ Code=$p.ExitCode; Text=$out.Result.Trim(); Error=$err.Result.Trim() }
    } finally { $p.Dispose() }
}

function Save-Status([string]$Result, [string]$Message) {
    $lastSuccess = $null
    if (Test-Path -LiteralPath $statusPath) {
        try { $lastSuccess = (Get-Content -Raw -LiteralPath $statusPath | ConvertFrom-Json).last_success } catch {}
    }
    $now = [DateTimeOffset]::Now.ToString('o')
    if ($Result -eq 'success') { $lastSuccess = $now }
    $state = [ordered]@{repo=$Repo; result=$Result; message=$Message; last_run=$now; last_success=$lastSuccess}
    $json = $state | ConvertTo-Json
    $tmp = Join-Path $StateDir 'status.tmp'
    [IO.File]::WriteAllText($tmp, $json, (New-Object Text.UTF8Encoding($false)))
    Move-Item -LiteralPath $tmp -Destination $statusPath -Force
    Write-Output $json
}

function Notify-Conflict {
    if (Test-Path -LiteralPath $marker) { return }
    [IO.File]::WriteAllText($marker, [DateTimeOffset]::Now.ToString('o'))
    if ($NoNotify) { return }
    try {
        Add-Type -AssemblyName System.Windows.Forms
        Add-Type -AssemblyName System.Drawing
        $icon = New-Object System.Windows.Forms.NotifyIcon
        try {
            $icon.Icon = [Drawing.SystemIcons]::Warning
            $icon.Visible = $true
            $icon.ShowBalloonTip(8000, 'Git Autopilot', 'Git conflict: ask your coding agent to resolve Git Autopilot conflicts. See autopilot status.', [Windows.Forms.ToolTipIcon]::Warning)
            Start-Sleep -Seconds 8
        } finally { $icon.Dispose() }
    } catch { } # The persistent status is authoritative when notifications are disabled.
}

function Get-GitBlock {
    $unmerged = Invoke-Git @('diff','--name-only','--diff-filter=U')
    if ($unmerged.Code -ne 0) { throw 'Cannot inspect unresolved files.' }
    if ($unmerged.Text) { return 'conflict' }
    foreach ($item in @('rebase-merge','rebase-apply','MERGE_HEAD','CHERRY_PICK_HEAD','REVERT_HEAD','BISECT_LOG','sequencer','index.lock')) {
        $path = Invoke-Git @('rev-parse','--git-path',$item)
        if ($path.Code -ne 0) { throw 'Cannot inspect Git operation state.' }
        $full = $path.Text
        if (-not [IO.Path]::IsPathRooted($full)) { $full = Join-Path $Repo $full }
        if (Test-Path -LiteralPath $full) { return $item }
    }
    return $null
}

function Get-TaskXml {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $engine = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $argsList = @('-NoProfile','-NonInteractive','-WindowStyle','Hidden','-ExecutionPolicy','Bypass','-File',$PSCommandPath,'tick','-Repo',$Repo,'-StateRoot',$StateRoot,'-GitPath',$GitPath)
    $arguments = ($argsList | ForEach-Object { Quote-Arg $_ }) -join ' '
    $escape = { param($v) [Security.SecurityElement]::Escape([string]$v) }
    $start = (Get-Date).AddMinutes(1).ToString('yyyy-MM-ddTHH:mm:ss')
    # No Duration means indefinite repetition. Also run at user logon.
    return @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Description>Two-way sync for $(& $escape $Repo). Commits all local changes and pushes to origin/main.</Description></RegistrationInfo>
  <Triggers>
    <TimeTrigger><Repetition><Interval>PT${IntervalSeconds}S</Interval><StopAtDurationEnd>false</StopAtDurationEnd></Repetition><StartBoundary>$start</StartBoundary><Enabled>true</Enabled></TimeTrigger>
    <LogonTrigger><Enabled>true</Enabled><UserId>$(& $escape $identity)</UserId></LogonTrigger>
  </Triggers>
  <Principals><Principal id="Author"><UserId>$(& $escape $identity)</UserId><LogonType>InteractiveToken</LogonType><RunLevel>LeastPrivilege</RunLevel></Principal></Principals>
  <Settings><MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy><DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries><StopIfGoingOnBatteries>false</StopIfGoingOnBatteries><StartWhenAvailable>true</StartWhenAvailable><Enabled>true</Enabled><Hidden>true</Hidden><ExecutionTimeLimit>PT10M</ExecutionTimeLimit></Settings>
  <Actions Context="Author"><Exec><Command>$(& $escape $engine)</Command><Arguments>$(& $escape $arguments)</Arguments><WorkingDirectory>$(& $escape $Repo)</WorkingDirectory></Exec></Actions>
</Task>
"@
}

try {
    if ($Action -eq 'status') {
        $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        $info = if ($task) { Get-ScheduledTaskInfo -TaskName $TaskName } else { $null }
        $saved = if (Test-Path -LiteralPath $statusPath) { Get-Content -Raw -LiteralPath $statusPath | ConvertFrom-Json } else { $null }
        [ordered]@{task=$TaskName; installed=[bool]$task; task_state=[string]$task.State; repo=$Repo;
            interval=$(if ($task) { @($task.Triggers | ForEach-Object {$_.Repetition.Interval} | Where-Object {$_}) } else {$null});
            next_run=$info.NextRunTime; last_task_result=$info.LastTaskResult; last_tick=$saved} | ConvertTo-Json -Depth 5
        exit 0
    }
    if ($Action -eq 'uninstall') {
        $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        if ($task) {
            # Do not stop a running pull. Removing the schedule lets that invocation finish.
            Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        }
        Write-Output "Removed schedule $TaskName. Existing run, if any, may finish. State retained: $StateDir"
        exit 0
    }
    if (-not $GitPath) { $GitPath = (Get-Command git.exe -ErrorAction Stop).Source }
    $GitPath = (Resolve-Path -LiteralPath $GitPath).Path
    $root = Invoke-Git @('rev-parse','--show-toplevel')
    if ($root.Code -ne 0 -or [IO.Path]::GetFullPath($root.Text).TrimEnd('\','/') -ine $Repo) {
        throw 'Repo must be the root of a non-bare Git working tree.'
    }
    if ($Action -eq 'taskxml') { Get-TaskXml; exit 0 }
    New-Item -ItemType Directory -Force -Path $StateDir | Out-Null
    try { $lockHandle = [IO.File]::Open((Join-Path $StateDir 'tick.lock'), 'OpenOrCreate', 'ReadWrite', 'None') }
    catch [IO.IOException] { Write-Output 'Another Autopilot invocation is running; skipped.'; exit 0 }
    if ($Action -eq 'install') {
        $access = Invoke-Git @('ls-remote','--exit-code','origin','refs/heads/main')
        if ($access.Code -ne 0) { throw 'Cannot read origin/main without prompting. Authenticate with Git first.' }
        Register-ScheduledTask -TaskName $TaskName -Xml (Get-TaskXml) -Force | Out-Null
        Write-Output "Installed $TaskName every $IntervalSeconds seconds while signed in. First run within one minute."
        exit 0
    }
    $block = Get-GitBlock
    if ($block) {
        if ($block -eq 'conflict' -or $block -like 'rebase-*') { Notify-Conflict }
        Save-Status 'blocked' "Git operation requires attention: $block. Ask your coding agent to resolve it."
        exit 1
    }
    $branch = Invoke-Git @('symbolic-ref','--short','HEAD')
    if ($branch.Code -ne 0 -or $branch.Text -ne 'main') {
        Save-Status 'skipped' 'Current branch is not main; no sync performed.'
        exit 0
    }
    if (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker }
    # 1) Commit every local change.
    $changes = Invoke-Git @('status','--porcelain')
    if ($changes.Code -ne 0) { throw 'Cannot inspect working tree.' }
    if ($changes.Text) {
        $add = Invoke-Git @('add','-A')
        if ($add.Code -ne 0) {
            Save-Status 'error' 'Staging local changes failed.'
            exit 1
        }
        $msg = 'autopilot: ' + $env:COMPUTERNAME + ' ' + [DateTimeOffset]::Now.ToString('yyyy-MM-ddTHH:mm:sszzz')
        $commit = Invoke-Git @('commit','-m',$msg)
        if ($commit.Code -ne 0) {
            Save-Status 'error' 'Auto-commit failed. Check git user.name and user.email.'
            exit 1
        }
    }
    # 2) Rebase local commits onto origin/main.
    $pull = Invoke-Git @('-c','credential.interactive=false','pull','--rebase','--autostash','origin','main')
    $block = Get-GitBlock
    if ($block) {
        Notify-Conflict
        Save-Status 'blocked' "Pull left a conflict or Git operation: $block. Ask your coding agent to resolve it."
        exit 1
    }
    if ($pull.Code -ne 0) {
        # Do not persist remote command output: it can contain credential-bearing URLs.
        Save-Status 'error' 'Pull failed. Check network and Git authentication; run git pull --rebase --autostash origin main manually for diagnostics.'
        exit 1
    }
    # 3) Push commits that origin/main does not have yet.
    $ahead = Invoke-Git @('rev-list','--count','origin/main..HEAD')
    if ($ahead.Code -eq 0 -and [int]$ahead.Text -gt 0) {
        $push = Invoke-Git @('-c','credential.interactive=false','push','origin','main')
        if ($push.Code -ne 0) {
            # Do not persist remote command output: it can contain credential-bearing URLs.
            Save-Status 'error' 'Push failed. Check network and Git authentication; the next run retries.'
            exit 1
        }
    }
    Save-Status 'success' 'Committed local changes, pulled origin/main, and pushed.'
    exit 0
} catch {
    # Fixed message avoids logging credentials or remote URLs from nested exceptions.
    $message = 'Git Autopilot failed. Check Git installation, repository path, authentication, and Task Scheduler permissions.'
    if ($lockHandle) { Save-Status 'error' $message } else { Write-Error $message -ErrorAction Continue }
    exit 1
} finally {
    if ($lockHandle) { $lockHandle.Dispose() }
}
