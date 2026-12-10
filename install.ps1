param(
    [string]$Dir = (Join-Path $env:USERPROFILE '.gotchas'),
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Agents = @('claude', 'codex', 'pi')
)
$ErrorActionPreference = 'Stop'

$repo = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
$block = @(
    '<!-- gotchas:start -->'
    '## Gotchas'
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
    if ($hasStart -and -not $text.Contains('<!-- gotchas:end -->')) {
        throw "$path has <!-- gotchas:start --> without <!-- gotchas:end -->; fix it by hand and rerun"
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

New-Item -ItemType Directory -Force -Path $Dir | Out-Null
$Dir = (Resolve-Path -LiteralPath $Dir).Path
$skill = Join-Path $Dir 'SKILL.md'
if (-not (Test-Path -LiteralPath $skill)) {
    Copy-Item (Join-Path $repo 'core\skill-template.md') $skill
    Write-Output "created $skill"
}
Link (Join-Path $repo 'core') (Join-Path $Dir 'core')
$ignore = Join-Path $Dir '.gitignore'
$lines = if (Test-Path -LiteralPath $ignore) { [IO.File]::ReadAllLines($ignore) } else { @() }
if ($lines -notcontains 'core') {
    [IO.File]::AppendAllText($ignore, "core`n", $utf8)
    Write-Output "ignored core in $ignore"
}

Link $Dir (Join-Path $env:USERPROFILE '.agents\skills\gotchas')
foreach ($agent in $Agents) {
    switch ($agent) {
        'claude' {
            Link $Dir (Join-Path $env:USERPROFILE '.claude\skills\gotchas')
            WriteBlock (Join-Path $env:USERPROFILE '.claude\CLAUDE.md')
        }
        'codex' { WriteBlock (Join-Path $env:USERPROFILE '.codex\AGENTS.md') }
        'pi' { WriteBlock (Join-Path $env:USERPROFILE '.pi\agent\AGENTS.md') }
        default { throw "unknown agent: $agent (use claude, codex, pi)" }
    }
}
