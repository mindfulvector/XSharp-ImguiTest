# Check for GLFW files
Get-ChildItem -Path "$env:USERPROFILE\.nuget\packages" -Directory |
    Where-Object { $_.Name -like '*glfw*' } |
    Select-Object FullName

# Check downloaded nupkg files
Get-ChildItem -Path "C:\Sources\ImguiTest\Nuget" -Recurse |
    Where-Object { $_.Name -like '*glfw*' } |
    Select-Object FullName
