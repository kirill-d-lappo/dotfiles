# --- fzf ---

& {
  if (-Not (Test-CommandExists fzf)) {
    return
  }

  # --- Общие опции fzf ---
  $fzfOpts = @(
    '--height 40%'
    '--layout=reverse'
    '--border'
    '--info=inline'
    '--bind shift-up:preview-page-up,shift-down:preview-page-down'
  )

  if (Test-CommandExists bat) {
    $fzfOpts += "--preview 'bat --color=always --style=numbers --line-range=:500 {}'"
  }

  # Сохранить существующие опции (например, машинно-специфичные)
  $existingOpts = $env:FZF_DEFAULT_OPTS
  $env:FZF_DEFAULT_OPTS = (@($existingOpts) + $fzfOpts | Where-Object { $_ }) -join ' '

  # --- Источник файлов: fd (уважает .gitignore) ---
  if (Test-CommandExists fd) {
    $fdFiles = 'fd --type f --hidden --follow --exclude .git'
    $fdDirs = 'fd --type d --hidden --follow --exclude .git'

    $env:FZF_DEFAULT_COMMAND = $fdFiles
    $env:FZF_CTRL_T_COMMAND = $fdFiles
    $env:FZF_ALT_C_COMMAND = $fdDirs

    if (Test-CommandExists bat) {
      $env:FZF_CTRL_T_OPTS = '--preview "bat --color=always --style=numbers --line-range=:500 {}"'
    }
    if (Test-CommandExists eza) {
      $env:FZF_ALT_C_OPTS = '--preview "eza --tree --level=2 --color=always {}"'
    }
  }

  # --- История команд (Ctrl+R) ---
  # PSReadLine сам предоставляет Ctrl+R; fzf может заменить его, если настроен.
  # Оставляем историю на PSReadLine, чтобы не конфликтовать.
}
