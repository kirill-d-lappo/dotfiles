

function Resolve-StarhipExec {
  # Helper: returns the first path that exists, or $null
  function Get-FirstExistingPath {
    param([string[]]$Paths)

    foreach ($p in $Paths) {
      if (Test-Path -LiteralPath $p -PathType Leaf) {
        return $p
      }
    }

    return $null
  }

  # 1. Try hardcoded paths first
  $candidates = @(
    "C:\Users\klappo\OneDrive\.local\bin\starship.exe",
    "C:\Program Files\starship\bin\starship.exe"
  )
  $exePath = Get-FirstExistingPath -Paths $candidates

  # 2. If not found, fall back to get command
  if (-not $exePath) {
    $cmd = Test-CommandExists starship -ErrorAction SilentlyContinue
    if ($cmd) {
      $exePath = $cmd.Source   # Full path to the executable
    }
  }

  # 3. If still not found, throw an error
  if (-not $exePath) {
    throw "Can't detect location of starship.exe"
  }

  return $exePath
}

# kubectl completion powershell > ./PowerShell.Utils.Kubectl.ps1
if (Test-CommandExists kubectl) {
  Import-LocalScript 'PowerShell.Utils.Kubectl.ps1'
}

# bat --completion ps1 > ./PowerShell.Utils.Bat.ps1
if (Test-CommandExists bat) {
  Import-LocalScript 'PowerShell.Utils.Bat.ps1'
  function cat { bat --color=auto @args }
}

# starship init powershell --print-full-init > ./PowerShell.Utils.Starship.ps1
# replace path to starship with Resolve-StarshipExec value
# starship completions powershell > ./PowerShell.Autocompletions.Starship.ps1
if (Test-CommandExists starship) {
  Import-LocalScript 'PowerShell.Utils.Starship.ps1'
}

# zoxide init powershell --cmd cd > ./PowerShell.Utils.Zoxide.ps1
# zoxide init powershell --cmd cd > ./PowerShell.Autocompletions.Zoxide.ps1
if (Test-CommandExists zoxide) {
  Import-LocalScript 'PowerShell.Utils.Zoxide.ps1'
}
# Invoke-Expression (& { (zoxide init powershell --cmd cd | Out-String) })

# Fuzzy finder settings
if (Test-CommandExists fzf) {
  Import-LocalScript 'PowerShell.Utils.Fzf.ps1'
}

if (Test-CommandExists "eza") {
  function ls { eza --color=auto --icons --group-directories-first @args }
}
