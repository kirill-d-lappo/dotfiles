# Entrypoint for PowerShell profile settings
# It is loaded in corresponding $PROFILE file

# --- Утилита: задать переменную на уровне User, подтянуть в текущую сессию ---

Set-PSDebug -Trace 0

# Общие вспомогательные утилиты
. "$PSScriptRoot/PowerShell.Helpers.ps1"

# --- XDG (Linux-like) ---
Set-UserEnvVar 'XDG_CONFIG_HOME' "$HOME\.config"
Set-UserEnvVar 'XDG_DATA_HOME'   "$HOME\.local\share"
Set-UserEnvVar 'XDG_BIN_HOME'    "$HOME\.local\bin"

# --- Persistent CLI переменные ---
Set-UserEnvVar 'EDITOR'    'micro'
Set-UserEnvVar 'PAGER'     'bat'      # флаги — в ~/.config/bat/config
Set-UserEnvVar 'GIT_PAGER' 'delta'    # флаги — в ~/.gitconfig

# --- PowerShell update check ---
if (-not $env:POWERSHELL_UPDATECHECK) {
  [Environment]::SetEnvironmentVariable('POWERSHELL_UPDATECHECK', 'Off', 'User')
  $env:POWERSHELL_UPDATECHECK = 'Off'
}

# --- Кодировка для нативных утилит ---
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# --- Загрузка модулей ---
. "$PSScriptRoot/PowerShell.UserFunctions.ps1"
. "$PSScriptRoot/PowerShell.AliasRemoval.ps1"

if ($IsWindows) {
  . "$PSScriptRoot/PowerShell.CoreUtils.ps1"
}

. "$PSScriptRoot/PowerShell.Utils.ps1"

# Performance issue at startup
# . "$PSScriptRoot/PowerShell.Autocompletions.ps1"

# --- PSReadLine ---
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -HistorySearchCursorMovesToEnd:$false
Set-PSReadLineOption -MaximumHistoryCount 100

Set-PSReadLineKeyHandler -Key Tab       -Function Complete
Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key Ctrl+d    -Function DeleteCharOrExit

Set-PSDebug -Trace 0
