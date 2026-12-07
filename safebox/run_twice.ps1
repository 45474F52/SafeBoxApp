flutter build windows --debug
$exe = ".\build\windows\x64\runner\Debug\safebox.exe"
$env:SAFEBOX_INSTANCE='A'; Start-Process $exe
$env:SAFEBOX_INSTANCE='B'; Start-Process $exe
# $env:SAFEBOX_INSTANCE='C'; Start-Process $exe