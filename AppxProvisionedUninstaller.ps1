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

# Get all AppxProvisionedPackages
$AppxProvisionedPackages = Get-AppxProvisionedPackage -Online

# Create an array to store the new objects
$ArrayAppxProvisionedPackages = @()

# Loop through each package in $AppxProvisionedPackages
foreach ($package in $AppxProvisionedPackages) {
  # Check if the package's name exists in the hashtable, if not, set its name to empty
  If ($DisplayNameTable.ContainsKey($package.DisplayName)) {
    $AppDisplayName = $DisplayNameTable[$package.DisplayName]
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
  $ArrayAppxProvisionedPackages += New-Object PSObject -Property @{
    'Display name' = $AppDisplayName
    'Publisher name' = $AppPublisherName
    'Full package name' = $package.PackageName
    'Install location' = $package.InstallLocation
    Architecture = $package.Architecture
  }
}


# Save a list of packages to uninstall to a variable, selecting them using Out-GridView
$SortedAppxProvisionedUninstall = $ArrayAppxProvisionedPackages | Select-Object 'Display name', 'Publisher name', 'Full package name', 'Install location', Architecture | Sort-Object -Property 'Display Name'
$AppxProvisionedToUninstall = $SortedAppxProvisionedUninstall | Out-GridView -Title "Select provisioned apps to uninstall and then press OK." -PassThru

# Create a log of packages that were set to be uninstalled, and time of running the script
[Environment]::NewLine + [Environment]::NewLine + (Get-Date).ToString("yyyy-MM-dd HH:mm:ss") | Out-File -Append -Encoding utf8 -FilePath $PSScriptRoot\UninstallProvisionedLog.txt
Add-Content -Path $PSScriptRoot\UninstallProvisionedLog.txt -Encoding utf8 -Value 'List of applications which were set to be uninstalled: '
$AppxProvisionedToUninstall | Out-File -Append -Encoding utf8 -FilePath $PSScriptRoot\UninstallProvisionedLog.txt

# Uninstall selected packages, create a log of packages that failed
foreach ($package in $AppxProvisionedToUninstall) {
  try {
    Remove-AppxProvisionedPackage -Online -PackageName $package.'Full package name'
  } catch {
    $exception = [Environment]::NewLine + $_.Exception.Message
    Write-Host $exception
    Out-File -Append -InputObject $exception -Encoding utf8 -FilePath $PSScriptRoot\UninstallProvisionedLog.txt
  }
}

Write-Host
Write-Host 'Done.'
Pause
Exit