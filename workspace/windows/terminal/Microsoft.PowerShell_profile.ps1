# =============================================================================
# PowerShell Profile
# =============================================================================


# -----------------------------------------------------------------------------
# Oh My Posh
# Initializes Oh My Posh using the custom Kushal theme.
# -----------------------------------------------------------------------------

$poshTheme = Join-Path $HOME '.config\oh-my-posh\kushal.omp.json'
if ((Get-Command oh-my-posh -ErrorAction SilentlyContinue) -and (Test-Path $poshTheme)) {
    oh-my-posh init pwsh --config $poshTheme | Invoke-Expression
}


# -----------------------------------------------------------------------------
# cls
# Clears the terminal screen and displays system information using Winfetch.
#
# Usage:
#   cls
# -----------------------------------------------------------------------------

Remove-Item Alias:cls

function cls {
    Clear-Host
    winfetch
}


# -----------------------------------------------------------------------------
# focus
# Closes all open application windows while keeping the current terminal alive.
#
# File Explorer windows are closed without terminating explorer.exe, so the
# Windows desktop, taskbar, and Start menu remain available.
#
# The following terminal processes are preserved:
#   - Windows PowerShell (powershell.exe)
#   - PowerShell 7+ (pwsh.exe)
#   - Windows Terminal (WindowsTerminal.exe)
#
# Applications are asked to close normally, so programs may still prompt you
# to save unsaved work.
#
# Usage:
#   focus
# -----------------------------------------------------------------------------

function focus {
    # Close all File Explorer windows without terminating explorer.exe
    (New-Object -ComObject Shell.Application).Windows() |
        ForEach-Object {
            [void]$_.Quit()
        }

    # Close all visible applications except the terminal
    Get-Process |
        Where-Object {
            $_.MainWindowHandle -ne 0 -and
            $_.ProcessName -ne 'explorer' -and
            $_.ProcessName -ne 'powershell' -and
            $_.ProcessName -ne 'pwsh' -and
            $_.ProcessName -ne 'WindowsTerminal'
        } |
        ForEach-Object {
            [void]$_.CloseMainWindow()
        }
}


# -----------------------------------------------------------------------------
# nuke
# Closes all open application windows, including the current terminal.
#
# File Explorer windows are closed without terminating explorer.exe, so the
# Windows desktop, taskbar, and Start menu remain available.
#
# Unlike "focus", this function does NOT preserve PowerShell or Windows
# Terminal. Running it will therefore close the terminal that executed it.
#
# Applications are asked to close normally, so programs may still prompt you
# to save unsaved work.
#
# Usage:
#   nuke
# -----------------------------------------------------------------------------

function nuke {
    # Close all File Explorer windows without terminating explorer.exe
    (New-Object -ComObject Shell.Application).Windows() |
        ForEach-Object {
            [void]$_.Quit()
        }

    # Close all visible applications
    Get-Process |
        Where-Object {
            $_.MainWindowHandle -ne 0 -and
            $_.ProcessName -ne 'explorer'
        } |
        ForEach-Object {
            [void]$_.CloseMainWindow()
        }
}


# -----------------------------------------------------------------------------
# admin
#
# Reopens Windows Terminal as administrator and closes the current session.
#
# Options:
# -h, --here    Opens the elevated terminal in the current directory.
#
# Usage:
# admin
# admin -h
# admin --here
# -----------------------------------------------------------------------------

function admin {
    param(
        [Alias("h")]
        [switch]$Here
    )

    if ($Here) {
        Start-Process wt.exe -Verb RunAs -ArgumentList "-d", "`"$PWD`""
    }
    else {
        Start-Process wt.exe -Verb RunAs
    }

    exit
}


# -----------------------------------------------------------------------------
# Winfetch
# Displays system information when PowerShell starts.
#
# Winfetch is skipped when PowerShell is running inside Visual Studio Code
# to avoid unnecessary output in VS Code's integrated terminal.
# -----------------------------------------------------------------------------

if (-not ($env:TERM_PROGRAM -eq "vscode")) {
    & winfetch
}
