if ($IsLinux) {
  . "$PSScriptRoot/PowerShell.UserFunctions.Linux.ps1"
}

if ($IsWindows) {
  . "$PSScriptRoot/PowerShell.UserFunctions.Windows.ps1"
}

#region Common functions

# ls → eza (если есть), иначе fallback на Get-ChildItem
if (Test-CommandExists eza -ErrorAction SilentlyContinue) {
  function ll { eza -l --group-directories-first --git $args }
  function la { eza -la --group-directories-first --git $args }
  function lt { eza --tree --level=2 --group-directories-first $args }
}
else {
  function ll { Get-ChildItem -Force $args | Format-Table }
  function la { Get-ChildItem -Force $args }
}

function Show-Jwt {
  param(
    [Parameter(ValueFromPipeline)]
    [string]$Jwt
  )
  process {
    $Jwt | jq -R 'split(".") | .[0],.[1] | @base64d | fromjson'
  }
}

function clb {
  # Удаляет слитые локальные ветки, кроме защищённых.
  # ^...$ — полное совпадение, чтобы 'main' не матчил 'domain-feature'.
  $protected = '^(master|main|dev|develop|release/.*)$'
  git branch --merged |
  Where-Object { $_ -notmatch '^\*' -and $_.Trim() -notmatch $protected } |
  ForEach-Object { git branch -d $_.Trim() }
}

function q { exit }
function qqqq { exit }


function load {
  param(
    [Parameter(Mandatory, Position = 0)]
    [string]$Path,

    [Alias("verify")]
    [switch]$ShouldVerifyPath
  )
  if (-not $ShouldVerifyPath -or (Test-Path $Path)) {
    . $Path
  }
}

#endregion Common functions
