
# Appx Uninstaller

A set of PowerShell scripts for uninstalling Windows Store (UWP) applications.

## Summary

This project contains two PowerShell scripts, AppxUninstaller.ps1, which is meant for uninstalling UWP applications from all users, and AppxProvisionedUninstaller.ps1, which removes UWP applications from provisioning, meaning they will not be installed for a new user. It is useful for completely removing preinstalled UWP Windows applications, or reinstalling a broken UWP application. 

## Usage

After launching a script, you will be prompted with a window for selecting UWP apps for uninstallation. You can select multiple apps by clicking on the lines and holding CTRL. In AppxUninstaller.ps1, apps are sorted by non-removable policy, the ones which can be removed go on the top. If you wish to remove an app which has a non-removable policy, you can do so by following [this post on SuperUser](https://superuser.com/questions/1115801/unable-to-uninstall-universal-apps-through-powershell).

When the apps are uninstalled, the PowerShell window will write if there are any issues removing the apps, a log will be created in the folder where a script resides containing the list of uninstalled apps, and if something went wrong.

## Technical details

Scripts create an array with most values gathered from the PowerShell command Get-AppxPackage -allusers or Get-AppxProvisionedPackage -online, human-readable names are gathered from [Windows Runtime API](https://learn.microsoft.com/en-us/uwp/api/windows.management.deployment.packagemanager?view=winrt-26100). This array is then passed to Out-GridView.
