If (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  # Relaunch as an elevated process:
  Start-Process powershell.exe "-File",('"{0}"' -f $MyInvocation.MyCommand.Path) -Verb RunAs
  Exit
}


# Create a new PackageManager object
$PackageManager = [Windows.Management.Deployment.PackageManager, Windows.Web, ContentType = WindowsRuntime]::new()

# Get all packages
$AppxName = $PackageManager.FindPackages()

# Create a hashtable to store the DisplayName for each package
$DisplayNameTable = @{}

# Loop through each package in $AppxName
foreach ($package in $AppxName) {
  # Get the DisplayName of the package
  $DisplayName = $package.DisplayName

  # Store the DisplayName in the hashtable
  $DisplayNameTable[$package.Id.Name] = $DisplayName
}

# Create a hashtable to store the PublisherDisplayName for each package
$PublisherNameTable = @{}

# Loop through each package in $AppxName
foreach ($package in $AppxName) {
  # Get the PublisherDisplayName of the package
  $PublisherName = $package.PublisherDisplayName

  # Store the PublisherDisplayName in the hashtable
  $PublisherNameTable[$package.Id.PublisherId] = $PublisherName
}

# Get all AppxPackages
$AppxPackages = Get-AppxPackage -AllUsers

# Create an array to store the new objects
$ArrayAppxPackages = @()

# Loop through each package in $AppxPackages
foreach ($package in $AppxPackages) {
  # Check if the package's name exists in the hashtable, if not, set its name to empty
  If ($DisplayNameTable.ContainsKey($package.Name)) {
    $AppDisplayName = $DisplayNameTable[$package.Name]
  } Else {
    $AppDisplayName = ''
  }
  # Check if the package's publisher id exists in the hashtable, if not, set its publisher name to empty
  If ($PublisherNameTable.ContainsKey($package.PublisherId)) {
    $AppPublisherName = $PublisherNameTable[$package.PublisherId]
  } Else {
    $AppPublisherName = ''
  }

  # Create a new object with the DisplayName and other properties
  $ArrayAppxPackages += New-Object PSObject -Property @{
    'Display name' = $AppDisplayName
    'Publisher name' = $AppPublisherName
    'Full package name' = $package.PackageFullName
    'Non-removable policy' = $package.NonRemovable
    'Is a framework' = $package.IsFramework
    Dependencies = $package.Dependencies
    'Install location' = $package.InstallLocation
    Architecture = $package.Architecture
  }
}


# Save a list of packages to uninstall to a variable, selecting them using Out-GridView
$SortedAppxUninstall = $ArrayAppxPackages | Select-Object 'Display name', 'Publisher name', 'Full package name', 'Non-removable policy', 'Is a framework', Dependencies, 'Install location', Architecture | Sort-Object -Property 'Non-removable policy'
$AppxToUninstall = $SortedAppxUninstall | Out-GridView -Title "Select apps to uninstall and then press OK." -PassThru

# Create a log of packages that were set to be uninstalled, and time of running the script
[Environment]::NewLine + [Environment]::NewLine + (Get-Date).ToString("yyyy-MM-dd HH:mm:ss") | Out-File -Append -Encoding utf8 -FilePath $PSScriptRoot\UninstallLog.txt
Add-Content -Path $PSScriptRoot\uninstallLog.txt -Encoding utf8 -Value 'List of applications which were set to be uninstalled: '
$AppxToUninstall | Out-File -Append -Encoding utf8 -FilePath $PSScriptRoot\UninstallLog.txt

# Uninstall selected packages, create a log of packages that failed
foreach ($package in $AppxToUninstall) {
  try {
    $package.'Full package name' | Remove-AppxPackage -AllUsers
  } catch {
    $exception = [Environment]::NewLine + $_.Exception.Message
    Write-Host $exception
    Out-File -Append -InputObject $exception -Encoding utf8 -FilePath $PSScriptRoot\UninstallLog.txt
  }
}

Write-Host
Write-Host 'Done.'
Pause
Exit