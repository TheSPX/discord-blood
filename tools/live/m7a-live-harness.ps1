param(
    [Parameter(Position = 0)]
    [ValidateSet("preflight", "prepare", "register", "stability", "guided", "cleanup", "report")]
    [string]$Mode = "preflight",
    [int]$StabilityMinutes = 30,
    [string]$RunDir = "",
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$ApiBase = "https://discord.com/api/v10"

function Get-EnvValue([string]$Name) {
    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) { return $null }
    return $value.Trim()
}

function Require-EnvValue([string]$Name) {
    $value = Get-EnvValue $Name
    if ($null -eq $value) { throw "Missing required environment variable: $Name" }
    return $value
}

function Get-RunDirectory {
    if (-not [string]::IsNullOrWhiteSpace($RunDir)) {
        if (-not (Test-Path -LiteralPath $RunDir)) { New-Item -ItemType Directory -Path $RunDir -Force | Out-Null }
        return (Resolve-Path -LiteralPath $RunDir).Path
    }
    $candidate = Join-Path $env:TEMP ("blood-m7a-live-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
    New-Item -ItemType Directory -Path $candidate -Force | Out-Null
    return $candidate
}

function Invoke-Discord {
    param(
        [Parameter(Mandatory = $true)][string]$Method,
        [Parameter(Mandatory = $true)][string]$Path,
        [AllowNull()][object]$Body = $null
    )
    $token = Require-EnvValue "DISCORD_BOT_TOKEN"
    $headers = @{
        Authorization = "Bot $token"
        "User-Agent" = "discord-blood-m7a-live-harness/0.16.0"
    }
    $params = @{
        Method = $Method
        Uri = "$ApiBase$Path"
        Headers = $headers
        ErrorAction = "Stop"
    }
    if ($null -ne $Body) {
        $params["ContentType"] = "application/json"
        $params["Body"] = ($Body | ConvertTo-Json -Depth 30 -Compress)
    }
    return Invoke-RestMethod @params
}

function Read-Manifest([string]$Dir) {
    $path = Join-Path $Dir "manifest.json"
    if (-not (Test-Path -LiteralPath $path)) { throw "No manifest found in $Dir. Run prepare first." }
    return Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
}

function Save-Manifest([string]$Dir, [object]$Manifest) {
    $path = Join-Path $Dir "manifest.json"
    $Manifest | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $path -Encoding UTF8
}

function Get-Baseline {
    $app = Require-EnvValue "DISCORD_APPLICATION_ID"
    $guild = Require-EnvValue "BOT_GUILD_ID"
    $commands = @(Invoke-Discord -Method Get -Path "/applications/$app/guilds/$guild/commands")
    $channels = @(Invoke-Discord -Method Get -Path "/guilds/$guild/channels")
    $roles = @(Invoke-Discord -Method Get -Path "/guilds/$guild/roles")
    $members = @()
    try {
        $members = @(Invoke-Discord -Method Get -Path "/guilds/$guild/members?limit=1000")
    } catch {
        $members = @()
    }
    return [pscustomobject]@{
        captured_at = (Get-Date).ToString("o")
        guild_id = $guild
        commands = @($commands | ForEach-Object { [pscustomobject]@{ id = $_.id; name = $_.name; type = $_.type } })
        channels = @($channels | ForEach-Object { [pscustomobject]@{ id = $_.id; name = $_.name; type = $_.type; parent_id = $_.parent_id } })
        roles = @($roles | ForEach-Object { [pscustomobject]@{ id = $_.id; name = $_.name; position = $_.position } })
        members = @($members | ForEach-Object { [pscustomobject]@{ id = $_.user.id; roles = @($_.roles) } })
    }
}

function Get-BotBinary {
    $binary = Require-EnvValue "BLOOD_BOT_BINARY"
    if (-not (Test-Path -LiteralPath $binary)) { throw "BLOOD_BOT_BINARY does not exist: $binary" }
    return $binary
}

function Invoke-BotInspect {
    $binary = Get-BotBinary
    $oldMode = $env:BOT_MODE
    try {
        $env:BOT_MODE = "inspect"
        $raw = & $binary 2>$null
        $text = ($raw | Out-String).Trim()
        if ([string]::IsNullOrWhiteSpace($text)) { throw "Bot inspect returned no output" }
        return $text | ConvertFrom-Json
    } finally {
        if ($null -eq $oldMode) { Remove-Item Env:BOT_MODE -ErrorAction SilentlyContinue } else { $env:BOT_MODE = $oldMode }
    }
}

function Send-CtrlC([int]$TargetPid) {
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public class M7ACtrlC {
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool FreeConsole();
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool AttachConsole(uint dwProcessId);
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool GenerateConsoleCtrlEvent(uint dwCtrlEvent, uint dwProcessGroupId);
}
"@
    [M7ACtrlC]::FreeConsole() | Out-Null
    if (-not [M7ACtrlC]::AttachConsole([uint32]$TargetPid)) { throw "Could not attach console to bot process $TargetPid" }
    $sent = [M7ACtrlC]::GenerateConsoleCtrlEvent(0, 0)
    Start-Sleep -Milliseconds 500
    if (-not $sent) { throw "Could not send Ctrl-C to bot process $TargetPid" }
}

function Start-BotSession([string]$Dir, [string]$Label, [int]$Minutes, [switch]$WaitForEnter) {
    $binary = Get-BotBinary
    $outPath = Join-Path $Dir "$Label.out"
    $errPath = Join-Path $Dir "$Label.err"
    $statePath = Join-Path $Dir "$Label-state.json"
    $logPath = Join-Path $Dir "$Label.log.jsonl"
    $env:BOT_MODE = "run"
    $env:BOT_DRY_RUN = "false"
    $env:BOT_RUNTIME_CONFIG = "true"
    $env:BOT_STATE_PATH = $statePath
    $env:BOT_LOG_PATH = $logPath
    $env:BOT_LOG_ASYNC_QUEUE_CAPACITY = "1024"
    $env:BOT_LOG_MAX_BYTES = "262144"
    $env:BOT_LOG_MAX_FILES = "3"
    $env:BOT_ANNOUNCEMENT_INTERVAL_MS = "60000"
    $env:BOT_ANNOUNCEMENT_INITIAL_DELAY_MS = "5000"
    $env:BOT_AUTOMATION_ENABLED = "true"
    if ($null -eq (Get-EnvValue "BOT_WELCOME_ENABLED")) { $env:BOT_WELCOME_ENABLED = "false" }
    $process = Start-Process -FilePath $binary -WorkingDirectory (Split-Path $binary -Parent) -RedirectStandardOutput $outPath -RedirectStandardError $errPath -PassThru
    Set-Content -LiteralPath (Join-Path $Dir "$Label.pid") -Value $process.Id -Encoding ASCII
    Write-Output "Started $Label pid=$($process.Id) for $Minutes minute(s). Output: $outPath"
    if ($WaitForEnter) {
        Read-Host "Perform the guided Discord interactions, then press Enter to stop the bot gracefully" | Out-Null
    } elseif ($Minutes -gt 0) {
        $deadline = (Get-Date).AddMinutes($Minutes)
        while ((Get-Date) -lt $deadline -and -not $process.HasExited) { Start-Sleep -Seconds 5 }
    }
    if (-not $process.HasExited) { Send-CtrlC $process.Id }
    $waitMs = 0
    while (-not $process.HasExited -and $waitMs -lt 30000) { Start-Sleep -Milliseconds 500; $waitMs += 500 }
    if (-not $process.HasExited) { throw "Bot process $($process.Id) did not exit after Ctrl-C; inspect output and stop manually if needed." }
    Write-Output "Bot exited code=$($process.ExitCode). Output: $outPath Log: $logPath"
}

$dir = Get-RunDirectory
switch ($Mode) {
    "preflight" {
        $missing = @()
        foreach ($name in @("DISCORD_BOT_TOKEN", "DISCORD_APPLICATION_ID", "BOT_GUILD_ID", "BOT_INTERACTION_CHANNEL_ID", "BLOOD_BOT_BINARY")) {
            if ($null -eq (Get-EnvValue $name)) { $missing += $name }
        }
        if ($missing.Count -gt 0) { throw ("Missing environment variables: " + ($missing -join ", ")) }
        $binary = Get-BotBinary
        $summary = [pscustomobject]@{
            run_dir = $dir
            token_present = ($null -ne (Get-EnvValue "DISCORD_BOT_TOKEN"))
            application_id_present = ($null -ne (Get-EnvValue "DISCORD_APPLICATION_ID"))
            guild_id_present = ($null -ne (Get-EnvValue "BOT_GUILD_ID"))
            interaction_channel_present = ($null -ne (Get-EnvValue "BOT_INTERACTION_CHANNEL_ID"))
            bot_binary = $binary
            blood_available = ($null -ne (Get-Command blood -ErrorAction SilentlyContinue))
            authenticated_operations_performed = $false
        }
        $summary | ConvertTo-Json -Depth 10
    }
    "prepare" {
        $manifestPath = Join-Path $dir "manifest.json"
        if ((Test-Path -LiteralPath $manifestPath) -and -not $Force) { throw "Manifest already exists in $dir; use a new RunDir or -Force." }
        $baseline = Get-Baseline
        $baselinePath = Join-Path $dir "baseline.json"
        $baseline | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $baselinePath -Encoding UTF8
        $manifest = [pscustomobject]@{
            run_dir = $dir
            baseline_file = $baselinePath
            created_commands = @()
            created_channels = @()
            notes = "Only delete IDs listed in created_commands/created_channels during cleanup."
        }
        Save-Manifest $dir $manifest
        Write-Output "Prepared baseline: commands=$($baseline.commands.Count) channels=$($baseline.channels.Count) roles=$($baseline.roles.Count) members=$($baseline.members.Count)"
        Write-Output "Baseline: $baselinePath"
        Write-Output "Manifest: $manifestPath"
    }
    "register" {
        $manifest = Read-Manifest $dir
        $app = Require-EnvValue "DISCORD_APPLICATION_ID"
        $guild = Require-EnvValue "BOT_GUILD_ID"
        $inspect = Invoke-BotInspect
        $desired = @($inspect.commands)
        $existing = @(Invoke-Discord -Method Get -Path "/applications/$app/guilds/$guild/commands")
        $created = @($manifest.created_commands)
        foreach ($command in $desired) {
            $same = @($existing | Where-Object { $_.name -eq $command.name -and [int]$_.type -eq [int]$command.type })
            if ($same.Count -gt 0) { continue }
            $createdBody = Invoke-Discord -Method Post -Path "/applications/$app/guilds/$guild/commands" -Body $command
            $created += [pscustomobject]@{ id = $createdBody.id; name = $createdBody.name; type = $createdBody.type }
            Write-Output "Created test command: $($createdBody.name) id=$($createdBody.id)"
        }
        $manifest.created_commands = $created
        Save-Manifest $dir $manifest
        Write-Output "Register complete. Created-by-harness command count: $($created.Count)"
    }
    "stability" {
        Start-BotSession $dir "stability" $StabilityMinutes
    }
    "guided" {
        Write-Output "Guided checklist:"
        Write-Output "  /help, /about, /runtime-status"
        Write-Output "  /sdk-echo (public/private + repeat for cooldown)"
        Write-Output "  /sdk-admin cache show (admin and non-admin)"
        Write-Output "  /sdk-confirm (Confirm/Cancel, owner binding)"
        Write-Output "  /panel (Refresh, select, Feedback modal, Close)"
        Write-Output "  /ticket-open, duplicate attempt, /ticket-close, ownership denial"
        Write-Output "  /warn (non-destructive), /warnings, /audit, /config-show"
        Write-Output "  Restart once and verify persistent state; no destructive moderation."
        Start-BotSession $dir "guided" 0 -WaitForEnter
    }
    "cleanup" {
        $manifest = Read-Manifest $dir
        $app = Require-EnvValue "DISCORD_APPLICATION_ID"
        $guild = Require-EnvValue "BOT_GUILD_ID"
        foreach ($command in @($manifest.created_commands)) {
            try {
                Invoke-Discord -Method Delete -Path "/applications/$app/guilds/$guild/commands/$($command.id)" | Out-Null
                Write-Output "Deleted test command: $($command.name) id=$($command.id)"
            } catch {
                Write-Output "Failed to delete test command id=$($command.id): $($_.Exception.Message)"
            }
        }
        foreach ($channel in @($manifest.created_channels)) {
            try {
                Invoke-Discord -Method Delete -Path "/channels/$($channel.id)" | Out-Null
                Write-Output "Deleted test channel id=$($channel.id)"
            } catch {
                Write-Output "Failed to delete test channel id=$($channel.id): $($_.Exception.Message)"
            }
        }
        $baseline = Get-Content -LiteralPath $manifest.baseline_file -Raw | ConvertFrom-Json
        $after = Get-Baseline
        $baselineCommandIds = @($baseline.commands | ForEach-Object { $_.id })
        $afterCommandIds = @($after.commands | ForEach-Object { $_.id })
        $missingCommands = @($baselineCommandIds | Where-Object { $afterCommandIds -notcontains $_ })
        $baselineChannelIds = @($baseline.channels | ForEach-Object { $_.id })
        $afterChannelIds = @($after.channels | ForEach-Object { $_.id })
        $missingChannels = @($baselineChannelIds | Where-Object { $afterChannelIds -notcontains $_ })
        $baselineRoleIds = @($baseline.roles | ForEach-Object { $_.id })
        $afterRoleIds = @($after.roles | ForEach-Object { $_.id })
        $missingRoles = @($baselineRoleIds | Where-Object { $afterRoleIds -notcontains $_ })
        Write-Output "Cleanup comparison: missing_commands=$($missingCommands.Count) missing_channels=$($missingChannels.Count) missing_roles=$($missingRoles.Count)"
        if ($missingCommands.Count -gt 0 -or $missingChannels.Count -gt 0 -or $missingRoles.Count -gt 0) {
            Write-Output "WARNING: baseline differences detected; inspect before claiming cleanup complete."
        }
    }
    "report" {
        $manifest = Read-Manifest $dir
        $outFiles = @(Get-ChildItem -LiteralPath $dir -Filter "*.out" -ErrorAction SilentlyContinue)
        $logFiles = @(Get-ChildItem -LiteralPath $dir -Filter "*.log.jsonl" -ErrorAction SilentlyContinue)
        $allText = ""
        foreach ($file in @($outFiles + $logFiles)) {
            $allText += (Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue)
        }
        $token = Get-EnvValue "DISCORD_BOT_TOKEN"
        $tokenHits = 0
        if ($null -ne $token -and $token.Length -gt 0) {
            $tokenHits = ([regex]::Matches($allText, [regex]::Escape($token))).Count
        }
        $summary = [pscustomobject]@{
            run_dir = $dir
            manifest = (Join-Path $dir "manifest.json")
            baseline = $manifest.baseline_file
            output_files = @($outFiles | ForEach-Object { $_.FullName })
            log_files = @($logFiles | ForEach-Object { $_.FullName })
            token_hits = $tokenHits
            created_commands = @($manifest.created_commands).Count
            created_channels = @($manifest.created_channels).Count
        }
        $summary | ConvertTo-Json -Depth 10
        if ($tokenHits -ne 0) { throw "Token hits found in evidence; stop and redact/clean before reporting." }
    }
}
