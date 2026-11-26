# https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-windows?view=azure-cli-latest&pivots=winget#enable-tab-completion-in-powershell
# copy script from description, they don't provide cli command to generate it
if (Test-CommandExists az) {
  Import-LocalScript 'PowerShell.Autocompletions.AzureCli.ps1'
}

# kubectl completion powershell > ./PowerShell.Autocompletions.Kubectl.ps1
if (Test-CommandExists kubectl) {
  Import-LocalScript 'PowerShell.Autocompletions.Kubectl.ps1'
}

# bat --completion ps1 > ./PowerShell.Autocompletions.Bat.ps1
if (Test-CommandExists bat) {
  Import-LocalScript 'PowerShell.Autocompletions.Bat.ps1'
}

# starship init powershell --print-full-init > ./PowerShell.Utils.Starship.ps1
# starship completions powershell > ./PowerShell.Autocompletions.Starship.ps1
if (Test-CommandExists starship) {
  Import-LocalScript 'PowerShell.Autocompletions.Starship.ps1'
}

