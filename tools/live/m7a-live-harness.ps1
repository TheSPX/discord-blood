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
    $attempt = 0
    while ($true) {
        try {
            return Invoke-RestMethod @params
        } catch {
            $resp = $_.Exception.Response
            if ($null -ne $resp -and [int]$resp.StatusCode -eq 429 -and $attempt -lt 5) {
                $waitSeconds = 1.0
                $retryHeader = $resp.Headers["Retry-After"]
                if (-not [string]::IsNullOrWhiteSpace($retryHeader)) {
                    [double]$parsed = 0
                    if ([double]::TryParse($retryHeader, [ref]$parsed)) { $waitSeconds = $parsed }
                } else {
                    try {
                        $stream = $resp.GetResponseStream()
                        $reader = New-Object System.IO.StreamReader($stream)
                        $bodyText = $reader.ReadToEnd()
                        $bodyJson = $bodyText | ConvertFrom-Json
                        if ($null -ne $bodyJson.retry_after) { $waitSeconds = [double]$bodyJson.retry_after }
                    } catch { }
                }
                if ($waitSeconds -lt 0.25) { $waitSeconds = 0.25 }
                if ($waitSeconds -gt 30.0) { $waitSeconds = 30.0 }
                $sleepMs = [int]([math]::Ceiling($waitSeconds * 1000.0) + 250.0)
                Write-Output "Discord 429 received; waiting $sleepMs ms before retry $($attempt + 1)/5 (no retry beyond bound)."
                Start-Sleep -Milliseconds $sleepMs
                $attempt += 1
                continue
            }
            throw
        }
    }
}

function Invoke-DiscordList([string]$Path) {
    $raw = Invoke-Discord -Method Get -Path $Path
    $out = @()
    foreach ($item in @($raw)) {
        if ($item -is [System.Array]) {
            foreach ($sub in $item) { $out += $sub }
        } else {
            $out += $item
        }
    }
    return $out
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
    $commands = Invoke-DiscordList "/applications/$app/guilds/$guild/commands"
    $channels = Invoke-DiscordList "/guilds/$guild/channels"
    $roles = Invoke-DiscordList "/guilds/$guild/roles"
    $members = @()
    try {
        $members = Invoke-DiscordList "/guilds/$guild/members?limit=1000"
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

function Get-CategoryId {
    return Require-EnvValue "BOT_AUTHORIZED_CATEGORY_ID"
}

function Verify-Context {
    $app = Require-EnvValue "DISCORD_APPLICATION_ID"
    $guild = Require-EnvValue "BOT_GUILD_ID"
    $category = Get-CategoryId
    $me = Invoke-Discord -Method Get -Path "/users/@me"
    $g = Invoke-Discord -Method Get -Path "/guilds/$guild"
    $c = Invoke-Discord -Method Get -Path "/channels/$category"
    if ([string]$g.id -ne $guild) { throw "Guild lookup did not match BOT_GUILD_ID" }
    if ([string]$c.guild_id -ne $guild) { throw "Authorized category does not belong to BOT_GUILD_ID" }
    if ([int]$c.type -ne 4) { throw "BOT_AUTHORIZED_CATEGORY_ID is not a Discord category channel" }
    return [pscustomobject]@{
        bot_username = [string]$me.username
        bot_id_matches_application = ([string]$me.id -eq $app)
        guild_name = [string]$g.name
        category_name = [string]$c.name
    }
}

function New-TestChannel([string]$Guild, [string]$Category, [string]$Name, [string]$Topic) {
    $body = @{ name = $Name; type = 0; parent_id = $Category; topic = $Topic }
    return Invoke-Discord -Method Post -Path "/guilds/$Guild/channels" -Body $body
}

function Get-BotBinary {
    $binary = Require-EnvValue "BLOOD_BOT_BINARY"
    if (-not (Test-Path -LiteralPath $binary)) { throw "BLOOD_BOT_BINARY does not exist: $binary" }
    return $binary
}

function Set-BotManifestEnv([object]$Manifest, [string]$Mode) {
    $env:BOT_MODE = $Mode
    $env:BOT_GUILD_ID = Require-EnvValue "BOT_GUILD_ID"
    $env:BOT_INTERACTION_CHANNEL_ID = [string]$Manifest.interaction_channel_id
    $env:BOT_ANNOUNCEMENT_CHANNEL_ID = [string]$Manifest.announcement_channel_id
    $env:BOT_TICKET_CATEGORY_ID = [string]$Manifest.category_id
    $env:BOT_WELCOME_ENABLED = "false"
}

function Invoke-BotInspect([object]$Manifest) {
    $binary = Get-BotBinary
    $oldMode = $env:BOT_MODE
    try {
        Set-BotManifestEnv $Manifest "inspect"
        $env:BOT_DRY_RUN = "true"
        $env:BOT_AUTOMATION_ENABLED = "false"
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
    $manifest = Read-Manifest $Dir
    $outPath = Join-Path $Dir "$Label.out"
    $errPath = Join-Path $Dir "$Label.err"
    $statePath = Join-Path $Dir "$Label-state.json"
    $logPath = Join-Path $Dir "$Label.log.jsonl"
    Set-BotManifestEnv $manifest "run"
    $env:BOT_DRY_RUN = "false"
    $env:BOT_RUNTIME_CONFIG = "true"
    $env:BOT_STATE_PATH = $statePath
    $env:BOT_LOG_PATH = $logPath
    $env:BOT_LOG_ASYNC_QUEUE_CAPACITY = "1024"
    $env:BOT_LOG_MAX_BYTES = "262144"
    $env:BOT_LOG_MAX_FILES = "3"
    $env:BOT_ANNOUNCEMENT_INTERVAL_MS = "60000"
    $env:BOT_ANNOUNCEMENT_INITIAL_DELAY_MS = "5000"
    $env:BOT_ANNOUNCEMENT_TEXT = "M7A stability announcement; mentions disabled."
    $env:BOT_AUTOMATION_ENABLED = "true"
    $process = Start-Process -FilePath $binary -WorkingDirectory (Split-Path $binary -Parent) -RedirectStandardOutput $outPath -RedirectStandardError $errPath -PassThru
    Set-Content -LiteralPath (Join-Path $Dir "$Label.pid") -Value $process.Id -Encoding ASCII
    try {
        Write-Output "Started $Label pid=$($process.Id) for $Minutes minute(s). Output: $outPath"
        if ($WaitForEnter) {
            Read-Host "Perform the guided Discord interactions in #$($manifest.interaction_channel_name), then press Enter to stop the bot gracefully" | Out-Null
        } elseif ($Minutes -gt 0) {
            $deadline = (Get-Date).AddMinutes($Minutes)
            while ((Get-Date) -lt $deadline -and -not $process.HasExited) { Start-Sleep -Seconds 5 }
        }
    } finally {
        if (-not $process.HasExited) {
            try { Send-CtrlC $process.Id } catch { Write-Output "Ctrl-C send failed: $($_.Exception.Message)" }
        }
        $waitMs = 0
        while (-not $process.HasExited -and $waitMs -lt 30000) { Start-Sleep -Milliseconds 500; $waitMs += 500 }
        if (-not $process.HasExited) {
            Write-Output "Bot process $($process.Id) did not exit after Ctrl-C; forcing stop to avoid a leftover process."
            Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
            $process.WaitForExit(5000) | Out-Null
        }
    }
    Write-Output "Bot exited code=$($process.ExitCode). Output: $outPath Log: $logPath"
}

$dir = Get-RunDirectory
switch ($Mode) {
    "preflight" {
        $missing = @()
        foreach ($name in @("DISCORD_BOT_TOKEN", "DISCORD_APPLICATION_ID", "BOT_GUILD_ID", "BOT_AUTHORIZED_CATEGORY_ID", "BLOOD_BOT_BINARY")) {
            if ($null -eq (Get-EnvValue $name)) { $missing += $name }
        }
        if ($missing.Count -gt 0) { throw ("Missing environment variables: " + ($missing -join ", ")) }
        $binary = Get-BotBinary
        $context = Verify-Context
        $summary = [pscustomobject]@{
            run_dir = $dir
            token_present = ($null -ne (Get-EnvValue "DISCORD_BOT_TOKEN"))
            application_id_present = ($null -ne (Get-EnvValue "DISCORD_APPLICATION_ID"))
            guild_id_present = ($null -ne (Get-EnvValue "BOT_GUILD_ID"))
            category_id_present = ($null -ne (Get-EnvValue "BOT_AUTHORIZED_CATEGORY_ID"))
            bot_username = $context.bot_username
            bot_id_matches_application = $context.bot_id_matches_application
            guild_name = $context.guild_name
            category_name = $context.category_name
            bot_binary = $binary
            blood_available = ($null -ne (Get-Command blood -ErrorAction SilentlyContinue))
            authenticated_readonly_checks_performed = $true
        }
        $summary | ConvertTo-Json -Depth 10
    }
    "prepare" {
        $manifestPath = Join-Path $dir "manifest.json"
        if ((Test-Path -LiteralPath $manifestPath) -and -not $Force) { throw "Manifest already exists in $dir; use a new RunDir or -Force." }
        $context = Verify-Context
        $guild = Require-EnvValue "BOT_GUILD_ID"
        $category = Get-CategoryId
        $baseline = Get-Baseline
        $baselinePath = Join-Path $dir "baseline.json"
        $baseline | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $baselinePath -Encoding UTF8
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $interName = "m7a-interaction-$stamp"
        $announceName = "m7a-announce-$stamp"
        $manifest = [pscustomobject]@{
            run_dir = $dir
            baseline_file = $baselinePath
            category_id = $category
            category_name = $context.category_name
            interaction_channel_id = ""
            interaction_channel_name = $interName
            announcement_channel_id = ""
            announcement_channel_name = $announceName
            created_commands = @()
            created_channels = @()
            notes = "Only delete IDs listed in created_commands/created_channels (plus discovered ticket channels inside the authorized category) during cleanup."
        }
        Save-Manifest $dir $manifest
        try {
            $inter = New-TestChannel $guild $category $interName "blood-m7a-live interaction test channel; created by harness $stamp"
            $manifest.interaction_channel_id = [string]$inter.id
            $manifest.created_channels = @($manifest.created_channels) + [pscustomobject]@{ id = [string]$inter.id; name = [string]$inter.name; kind = "interaction" }
            Save-Manifest $dir $manifest
            $announce = New-TestChannel $guild $category $announceName "blood-m7a-live announcement test channel; created by harness $stamp"
            $manifest.announcement_channel_id = [string]$announce.id
            $manifest.created_channels = @($manifest.created_channels) + [pscustomobject]@{ id = [string]$announce.id; name = [string]$announce.name; kind = "announcement" }
            Save-Manifest $dir $manifest
        } catch {
            foreach ($ch in @($manifest.created_channels)) {
                try { Invoke-Discord -Method Delete -Path "/channels/$($ch.id)" | Out-Null } catch { }
            }
            throw
        }
        Write-Output "Prepared baseline: commands=$($baseline.commands.Count) channels=$($baseline.channels.Count) roles=$($baseline.roles.Count) members=$($baseline.members.Count)"
        Write-Output "Authorized category: $($context.category_name)"
        Write-Output "Created temporary interaction channel: #$interName"
        Write-Output "Created temporary announcement channel: #$announceName"
        Write-Output "Baseline: $baselinePath"
        Write-Output "Manifest: $manifestPath"
    }
    "register" {
        $manifest = Read-Manifest $dir
        $context = Verify-Context
        $app = Require-EnvValue "DISCORD_APPLICATION_ID"
        $guild = Require-EnvValue "BOT_GUILD_ID"
        $inspect = Invoke-BotInspect $manifest
        $desired = @($inspect.commands)
        $existing = Invoke-DiscordList "/applications/$app/guilds/$guild/commands"
        $created = @($manifest.created_commands)
        foreach ($command in $desired) {
            $same = @($existing | Where-Object { $_.name -eq $command.name -and [int]$_.type -eq [int]$command.type })
            if ($same.Count -gt 0) { continue }
            $createdBody = Invoke-Discord -Method Post -Path "/applications/$app/guilds/$guild/commands" -Body $command
            $created += [pscustomobject]@{ id = [string]$createdBody.id; name = [string]$createdBody.name; type = [int]$createdBody.type }
            $manifest.created_commands = $created
            Save-Manifest $dir $manifest
            Write-Output "Created test command: $($createdBody.name)"
            Start-Sleep -Milliseconds 350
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
        foreach ($pidFile in @(Get-ChildItem -LiteralPath $dir -Filter "*.pid" -ErrorAction SilentlyContinue)) {
            $pidValue = [int](Get-Content -LiteralPath $pidFile.FullName -Raw)
            $proc = Get-Process -Id $pidValue -ErrorAction SilentlyContinue
            if ($null -ne $proc) {
                Write-Output "Stopping leftover bot process from $($pidFile.Name)"
                try { Send-CtrlC $pidValue } catch { }
                if (-not $proc.WaitForExit(10000)) { Stop-Process -Id $pidValue -Force -ErrorAction SilentlyContinue }
            }
        }
        $baseline = Get-Content -LiteralPath $manifest.baseline_file -Raw | ConvertFrom-Json
        $baselineChannelIds = @($baseline.channels | ForEach-Object { [string]$_.id })
        $currentChannels = Invoke-DiscordList "/guilds/$guild/channels"
        $recordedChannelIds = @($manifest.created_channels | ForEach-Object { [string]$_.id })
        $discovered = @()
        foreach ($ch in $currentChannels) {
            $id = [string]$ch.id
            if ($baselineChannelIds -contains $id) { continue }
            if ($recordedChannelIds -contains $id) { continue }
            if ([string]$ch.parent_id -ne [string]$manifest.category_id) { continue }
            $topic = [string]$ch.topic
            $name = [string]$ch.name
            if ($topic.StartsWith("blood-guild-bot ticket ") -or $name.StartsWith("m7a-")) {
                $discovered += [pscustomobject]@{ id = $id; name = $name; kind = "discovered-ticket" }
            }
        }
        if ($discovered.Count -gt 0) {
            $manifest.created_channels = @($manifest.created_channels) + $discovered
            Save-Manifest $dir $manifest
        }
        foreach ($command in @($manifest.created_commands)) {
            try {
                Invoke-Discord -Method Delete -Path "/applications/$app/guilds/$guild/commands/$($command.id)" | Out-Null
                Write-Output "Deleted test command: $($command.name)"
            } catch {
                Write-Output "Failed to delete test command id=$($command.id): $($_.Exception.Message)"
            }
        }
        foreach ($channel in @($manifest.created_channels)) {
            try {
                Invoke-Discord -Method Delete -Path "/channels/$($channel.id)" | Out-Null
                Write-Output "Deleted test channel: $($channel.name) ($($channel.kind))"
            } catch {
                Write-Output "Failed to delete test channel id=$($channel.id): $($_.Exception.Message)"
            }
        }
        $after = Get-Baseline
        $baselineCommandIds = @($baseline.commands | ForEach-Object { [string]$_.id })
        $afterCommandIds = @($after.commands | ForEach-Object { [string]$_.id })
        $missingCommands = @($baselineCommandIds | Where-Object { $afterCommandIds -notcontains $_ })
        $extraCommands = @($afterCommandIds | Where-Object { $baselineCommandIds -notcontains $_ })
        $afterChannelIds = @($after.channels | ForEach-Object { [string]$_.id })
        $missingChannels = @($baselineChannelIds | Where-Object { $afterChannelIds -notcontains $_ })
        $extraChannels = @($afterChannelIds | Where-Object { $baselineChannelIds -notcontains $_ })
        $baselineRoleIds = @($baseline.roles | ForEach-Object { [string]$_.id })
        $afterRoleIds = @($after.roles | ForEach-Object { [string]$_.id })
        $missingRoles = @($baselineRoleIds | Where-Object { $afterRoleIds -notcontains $_ })
        $extraRoles = @($afterRoleIds | Where-Object { $baselineRoleIds -notcontains $_ })
        $missingMembers = 0
        if (@($baseline.members).Count -gt 0) {
            $baselineMemberIds = @($baseline.members | ForEach-Object { [string]$_.id })
            $afterMemberIds = @($after.members | ForEach-Object { [string]$_.id })
            $missingMembers = @($baselineMemberIds | Where-Object { $afterMemberIds -notcontains $_ }).Count
        }
        Write-Output "Cleanup comparison: missing_commands=$($missingCommands.Count) extra_commands=$($extraCommands.Count) missing_channels=$($missingChannels.Count) extra_channels=$($extraChannels.Count) missing_roles=$($missingRoles.Count) extra_roles=$($extraRoles.Count) missing_members=$missingMembers"
        $leftoverProcesses = @()
        foreach ($pidFile in @(Get-ChildItem -LiteralPath $dir -Filter "*.pid" -ErrorAction SilentlyContinue)) {
            $pidValue = [int](Get-Content -LiteralPath $pidFile.FullName -Raw)
            if ($null -ne (Get-Process -Id $pidValue -ErrorAction SilentlyContinue)) { $leftoverProcesses += $pidValue }
        }
        Write-Output "Leftover recorded bot processes: $($leftoverProcesses.Count)"
        if ($missingCommands.Count -gt 0 -or $extraCommands.Count -gt 0 -or $missingChannels.Count -gt 0 -or $extraChannels.Count -gt 0 -or $missingRoles.Count -gt 0 -or $extraRoles.Count -gt 0 -or $missingMembers -gt 0 -or $leftoverProcesses.Count -gt 0) {
            Write-Output "WARNING: baseline or process differences detected; inspect before claiming cleanup complete."
        }
    }
    "report" {
        $manifest = Read-Manifest $dir
        $allFiles = @(Get-ChildItem -LiteralPath $dir -File -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Extension -notin @(".png",".jpg",".zip",".gz",".exe",".pdb") })
        $allText = ""
        foreach ($file in $allFiles) {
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
            evidence_files = @($allFiles | ForEach-Object { $_.FullName })
            token_hits = $tokenHits
            created_commands = @($manifest.created_commands).Count
            created_channels = @($manifest.created_channels).Count
        }
        $summary | ConvertTo-Json -Depth 10
        if ($tokenHits -ne 0) { throw "Token hits found in evidence; stop and redact/clean before reporting." }
    }
}
