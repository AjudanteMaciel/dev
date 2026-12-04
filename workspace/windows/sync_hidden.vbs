Set files = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")
workspace = files.GetParentFolderName(files.GetParentFolderName(WScript.ScriptFullName))
script = files.BuildPath(workspace, "sync.ps1")
command = "pwsh.exe -NoProfile -File " & Chr(34) & script & Chr(34) & " -Mode Pull"
shell.Run command, 0, True
