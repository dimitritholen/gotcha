param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Agents = @('claude', 'codex', 'pi')
)
$ErrorActionPreference = 'Stop'

$repo = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
$block = @(
    '<!-- gotchas:start -->'
    '## Gotchas'
    '- Before working with a tool or library, check the table in the `gotchas` skill and read the matching file.'
    '- When you hit a non-obvious pitfall, or I state a fixed convention, add it to the `gotchas` skill (not to auto-memory) and tell me.'
    '<!-- gotchas:end -->'
)

function Link($target, $path) {
    New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
    if (Test-Path -LiteralPath $path) {
        $item = Get-Item -LiteralPath $path -Force
        if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "$path exists and is not a link; move it away and rerun"
        }
        [IO.Directory]::Delete($path, $false)
    }
    New-Item -ItemType Junction -Path $path -Target $target | Out-Null
    Write-Output "linked $path -> $target"
}

function WriteBlock($path) {
    New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
    $text = if (Test-Path -LiteralPath $path) { [IO.File]::ReadAllText($path) } else { '' }
    $nl = if ($text -match "`r`n" -or $text -eq '') { "`r`n" } else { "`n" }
    $new = $block -join $nl
    $hasStart = $text.Contains('<!-- gotchas:start -->')
    if ($hasStart -and $text -notmatch '(?s)<!-- gotchas:start -->.*<!-- gotchas:end -->') {
        throw "$path has <!-- gotchas:start --> without <!-- gotchas:end --> after it; fix it by hand and rerun"
    }
    if ($hasStart) {
        $text = [regex]::Replace($text, '(?s)<!-- gotchas:start -->.*?<!-- gotchas:end -->', { param($m) $new })
        Write-Output "updated gotchas block in $path"
    } else {
        if ($text -ne '' -and -not $text.EndsWith("`n")) { $text += $nl }
        if ($text -ne '') { $text += $nl }
        $text += $new + $nl
        Write-Output "added gotchas block to $path"
    }
    [IO.File]::WriteAllText($path, $text, $utf8)
}

Link $repo (Join-Path $env:USERPROFILE '.agents\skills\gotchas')
foreach ($agent in $Agents) {
    switch ($agent) {
        'claude' {
            Link $repo (Join-Path $env:USERPROFILE '.claude\skills\gotchas')
            WriteBlock (Join-Path $env:USERPROFILE '.claude\CLAUDE.md')
        }
        'codex' { WriteBlock (Join-Path $env:USERPROFILE '.codex\AGENTS.md') }
        'pi' { WriteBlock (Join-Path $env:USERPROFILE '.pi\agent\AGENTS.md') }
        default { throw "unknown agent: $agent (use claude, codex, pi)" }
    }
}
