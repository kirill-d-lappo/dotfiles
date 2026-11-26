# --- Утилита: задать переменную на уровне User, подтянуть в текущую сессию ---
function Set-UserEnvVar {
  param(
    [Parameter(Mandatory, Position = 0)] [string]$Name,
    [Parameter(Mandatory, Position = 1)] [string]$Value
  )
  $current = [Environment]::GetEnvironmentVariable($Name, 'User')

  if (-not $current) {
    [Environment]::SetEnvironmentVariable($Name, $Value, 'User')
    $current = $Value
  }

  Set-Item -Path "env:$Name" -Value $current
}

# Хелпер: подгружает файл, только если он существует.
# Полезно при первом клоне dotfiles, когда сгенерированных файлов ещё нет.
function Import-LocalScript {
  param([Parameter(Mandatory, Position = 0)][string]$Name)
  $path = Join-Path $PSScriptRoot $Name
  if (Test-Path $path) {
    . $path
  }
}

$script:__cmdCache = @{}

# Cross-platform PATH separator
$pathSep = [System.IO.Path]::PathSeparator   # ';' on Windows, ':' on Unix

$script:__searchDirs = [System.Collections.Generic.List[string]]::new()
foreach ($d in $env:PATH.Split($pathSep, [StringSplitOptions]::RemoveEmptyEntries)) {
  if ([System.IO.Directory]::Exists($d)) {
    $script:__searchDirs.Add($d)
  }
}

# Extensions to try (in order). On Linux, the bare name (no extension) is what matters.
if ($IsWindows) {
  $script:__searchExts = @('', '.com', '.exe', '.bat', '.cmd', '.ps1')
}
else {
  # Linux/macOS: extensionless binaries; .ps1 not useful on PATH
  $script:__searchExts = @('', '.exe')  # .exe as fallback for e.g. wine tools or portable binaries
}

function Test-CommandExists {
  param([string]$Command)

  if ($script:__cmdCache.ContainsKey($Command)) {
    return $script:__cmdCache[$Command]
  }

  foreach ($dir in $script:__searchDirs) {
    foreach ($ext in $script:__searchExts) {
      $source = [System.IO.Path]::Combine($dir, $Command + $ext)

      if ([System.IO.File]::Exists($source)) {

        # On Unix, verify it's executable
        if (-not $IsWindows -and $ext -eq '') {

          # check exec bit
          try {
            $mode = [System.IO.File]::GetUnixFileMode($source)
            $execBits = [System.IO.UnixFileMode]::UserExecute -bor
            [System.IO.UnixFileMode]::GroupExecute -bor
            [System.IO.UnixFileMode]::OtherExecute

            if (($mode -band $execBits) -eq 0) {
              continue  # not executable, keep looking
            }
          }
          catch {
            # fallback — treat as executable if we can't check
          }
        }

        $result = @{ Source = $source }
        $script:__cmdCache[$Command] = $result

        return $result
      }
    }
  }

  $script:__cmdCache[$Command] = $null
  return $null
}