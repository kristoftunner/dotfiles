# Puts the given files on the Windows clipboard as a file-drop list, so they
# can be pasted in Explorer and other apps. Called from yazi's keymap.toml.
# Needs Windows PowerShell 5.1 (powershell.exe): pwsh 7 dropped Set-Clipboard -Path.
if ($args.Count -gt 0) {
    Set-Clipboard -LiteralPath $args
}
