' Launches the ZV-E10M2 webcam relay tray app with no console window.
' Double-click this file, or place a shortcut to it in shell:startup.
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
root = fso.GetParentFolderName(WScript.ScriptFullName)
pythonw = root & "\.venv\Scripts\pythonw.exe"
script = root & "\relay\tray_app.py"
sh.CurrentDirectory = root
sh.Run """" & pythonw & """ """ & script & """", 0, False
