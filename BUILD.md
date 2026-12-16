# Building ShopRefresh

Use PowerShell 7 and a .NET SDK with the .NET 6 targeting pack. Follow the manual installation prerequisites in [README.md](README.md) and launch once to generate BepInEx interop references. Close the game. Set `$root` to the BepInEx directory containing core, plugins and interop.

```powershell
dotnet build ShopRefresh.csproj -c Release "-p:BepRoot=$root"
./Test.ps1
./Write-Packages.ps1 -Dll ./bin/Release/net6.0/ShopRefresh.dll -Version 1.0.0 -OutputDirectory ./artifacts
./Get-ReleaseNotes.ps1 -Version 1.0.0
```

GitHub Actions runs the shop source against simulated game and networking interfaces and checks the changelog. Release DLLs require local game references. Keep game libraries and local configuration out of the repository.
