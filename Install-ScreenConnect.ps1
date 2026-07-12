<#
.SYNOPSIS
    Downloads or installs ScreenConnect on the local machine.

.DESCRIPTION
    This script can download the ScreenConnect MSI from a direct URL, from a configuration file, or from manual instance/device parameters.
    It can optionally download the MSI without installing it, save the file to a custom location, and create detection registry keys after a successful installation.

.PARAMETER MsiURL
    URL of the ScreenConnect MSI file to download and install. This is used when you want to provide the download source directly.

.PARAMETER ConfigJsonFile
    Path to a JSON configuration file that contains the ScreenConnect download settings. If omitted, the script will look for a config.json file in the same directory as the script.

.PARAMETER Instance
    Specific ScreenConnect instance name.

.PARAMETER DeviceName
    Specific device name. If omitted, the device hostname will be used.

.PARAMETER Company
    Specific company name.

.PARAMETER Site
    Specific site name.

.PARAMETER Department
    Specific department name.

.PARAMETER DeviceType
    Specific device type.

.PARAMETER DownloadOnly
    Downloads the MSI only and does not install it.

.PARAMETER DownloadPath
    Folder path or full .msi file path where the downloaded MSI should be saved. If a folder is provided, the file will be saved as ScreenConnect.msi inside that folder.

.PARAMETER DetectionMethodRegistryKeys
    Creates detection registry keys for Intune or MECM after a successful installation. These keys are not created for download-only runs or failed installs.

.EXAMPLE
    .\Install-ScreenConnect.ps1
    Downloads and installs ScreenConnect using the default settings from a config.json file in the script directory.

.EXAMPLE
    .\Install-ScreenConnect.ps1 -MsiURL "https://example.com/ScreenConnect.msi" -DownloadOnly
    Downloads the MSI file only without installing it.

.EXAMPLE
    .\Install-ScreenConnect.ps1 -MsiURL "https://example.com/ScreenConnect.msi" -DownloadPath "C:\Temp"
    Downloads and installs ScreenConnect and saves the MSI to C:\Temp as ScreenConnect.msi.

.EXAMPLE
    .\Install-ScreenConnect.ps1 -ConfigJsonFile "C:\path\to\config.json"
    Downloads and installs ScreenConnect using the settings from the specified JSON file.

.EXAMPLE
    .\Install-ScreenConnect.ps1 -ConfigJsonFile "C:\path\to\config.json" -DownloadOnly -DownloadPath "C:\Downloads"
    Downloads the MSI using the configured URL and saves it to C:\Downloads without installing it.

.EXAMPLE
    .\Install-ScreenConnect.ps1 -Instance "example" -DeviceName "device01" -Company "Contoso" -Site "Main" -Department "IT" -DeviceType "Laptop"
    Downloads and installs ScreenConnect using the supplied manual parameters.

.EXAMPLE
    .\Install-ScreenConnect.ps1 -MsiURL "https://example.com/ScreenConnect.msi" -DetectionMethodRegistryKeys
    Downloads and installs ScreenConnect and creates the detection registry keys after a successful install.

.NOTES
    Created By        : Antony Bragg
    Creation Date     : 15/06/2026
    Last Updated By   : Antony Bragg
    Last Updated      : 12/07/2026
    Script Version    : 1.0.0
    Template Version  : 3.0.1

.LINK
    GitHub Repository : https://github.com/captainqwerty/Install-ScreenConnect
    Documentation     : https://github.com/captainqwerty/Install-ScreenConnect/blob/main/README.md
    Change Log        : https://github.com/captainqwerty/Install-ScreenConnect/blob/main/CHANGELOG.md
    
#>

#-----[ Script Parameters ]-----#

[CmdletBinding(DefaultParameterSetName = 'MsiUrl')]
param (
    [Parameter(ParameterSetName = 'Installer', Mandatory = $true, HelpMessage = "Location of pre-downloaded ScreenConnect MSI file.")]
    [ValidateScript({
            if (-not (Test-Path -Path $_ -PathType Leaf)) {
                throw "Installer path does not exist: $_"
            }
            if (-not $_.ToLower().EndsWith('.msi')) {
                throw "Installer path must point to an .msi file: $_"
            }
            return $true
        })]
    [string]$Installer,

    [Parameter(ParameterSetName = 'MsiUrl', Mandatory = $true, HelpMessage = "URL of the ScreenConnect MSI file to download and install.")]
    [ValidateNotNullOrEmpty()]
    [string]$MsiURL,

    [Parameter(ParameterSetName = 'Config', Mandatory = $true, HelpMessage = "Specific configuration file.")]
    [ValidateNotNullOrEmpty()]
    [string]$ConfigJsonFile,

    [Parameter(ParameterSetName = 'Manual', Mandatory = $true, HelpMessage = "Specific Instance Name")]
    [ValidateNotNullOrEmpty()]
    [string]$Instance,

    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Specific Device Name")]
    [ValidateNotNullOrEmpty()]
    [string]$DeviceName,

    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Specific Company Name")]
    [ValidateNotNullOrEmpty()]
    [string]$Company,

    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Specific Site Name")]
    [ValidateNotNullOrEmpty()]
    [string]$Site,

    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Specific Department Name")]
    [ValidateNotNullOrEmpty()]
    [string]$Department,

    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Specific Device Type")]
    [ValidateNotNullOrEmpty()]
    [string]$DeviceType,

    [Parameter(ParameterSetName = 'MsiUrl', Mandatory = $false, HelpMessage = "Downloads the MSI only, does not install it.")]
    [Parameter(ParameterSetName = 'Config', Mandatory = $false, HelpMessage = "Downloads the MSI only, does not install it.")]
    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Downloads the MSI only, does not install it.")]
    [Parameter(ParameterSetName = 'DownloadOnly', Mandatory = $false, HelpMessage = "Downloads the MSI only, does not install it.")]
    [switch]$DownloadOnly,

    [Parameter(ParameterSetName = 'MsiUrl', Mandatory = $false, HelpMessage = "Folder or file path where the MSI should be saved. Defaults to the script directory.")]
    [Parameter(ParameterSetName = 'Config', Mandatory = $false, HelpMessage = "Folder or file path where the MSI should be saved. Defaults to the script directory.")]
    [Parameter(ParameterSetName = 'Manual', Mandatory = $false, HelpMessage = "Folder or file path where the MSI should be saved. Defaults to the script directory.")]
    [Parameter(ParameterSetName = 'DownloadOnly', Mandatory = $false, HelpMessage = "Folder or file path where the MSI should be saved. Defaults to the script directory.")]
    [ValidateNotNullOrEmpty()]
    [string]$DownloadPath = $PSScriptRoot,

    [Parameter(Mandatory = $false, HelpMessage = "Creates registry keys for detection method use with Intune and MECM. Note: This will not create the registry keys if the installation is not successful or -DownloadOnly is used.")]
    [switch]$DetectionMethodRegistryKeys
)

#-----[ Configuration ]-----#

$version = "1.0.0"

#-----[ Functions ]-----#

function Stop-ScreenConnectService {
    try {
        $service = Get-Service "ScreenConnect Client*" -ErrorAction Stop
        if ($service.Status -eq 'Running') {
            Write-Verbose "Stopping ScreenConnect service..."
            Stop-Service -Name $service.Name -Force -ErrorAction Stop
            Write-Verbose "ScreenConnect service stopped."
        }
    } catch {
        Write-Verbose "ScreenConnect service not found or already stopped. Continuing..."
    }
}

function Add-RegistryKey {
    [CmdletBinding()]
    param (
        [string]$KeyPath,
        [string]$ValueName,
        [string]$ValueData
    )

    if (-not (Test-Path -Path $KeyPath)) {
        New-Item -Path $KeyPath -Force | Out-Null
    }

    if (Get-ItemProperty -Path $KeyPath -Name $ValueName -ErrorAction SilentlyContinue) {
        Set-ItemProperty -Path $KeyPath -Name $ValueName -Value $ValueData -Force
    }
    else {
        New-ItemProperty -Path $KeyPath -Name $ValueName -Value $ValueData -PropertyType String -Force | Out-Null
    }
}

#-----[ Execution ]-----#

if (-not $DownloadOnly) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)

    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Error "This script must be run as Administrator unless you use -DownloadOnly."
        exit 1
    }
}

if ($PSCmdlet.ParameterSetName -eq 'Installer') {
    Write-Verbose "Using provided installer path: $Installer"
    try {
        Stop-ScreenConnectService

        Start-Process msiexec.exe -ArgumentList '/I', $Installer, '/qn' -Wait

        if ($DetectionMethodRegistryKeys) {
            $KeyPath = "HKLM:\Software\$Instance\ScreenConnect"
            $ValueName = "Version"
            $ValueData = "$version"

            Add-RegistryKey -KeyPath $KeyPath -ValueName $ValueName -ValueData $ValueData
        }
    } catch {
        Write-Error "Failed to start installation process. Error: $_"
        exit 1
    }

    exit 0
}

$downloadDirectory = Split-Path -Path $DownloadPath -Parent
if ([System.IO.Path]::GetExtension($DownloadPath) -eq '.msi') {
    $downloadFile = $DownloadPath
} else {
    if (-not $downloadDirectory) {
        $downloadDirectory = $DownloadPath
    }

    if (-not (Test-Path -LiteralPath $downloadDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $downloadDirectory -Force | Out-Null
    }

    $downloadFile = Join-Path $downloadDirectory 'ScreenConnect.msi'
}

switch ($PSCmdlet.ParameterSetName) {
    'MsiUrl' {
        Write-Verbose "Using provided MSI URL: $MsiURL"
        $finalURL = $MsiURL
    }
    'Config' {
        Write-Verbose "Using provided configuration file: $ConfigJsonFile"

        try {
            if (-Not (Test-Path -Path $ConfigJsonFile)) {
                throw "Configuration file not found at path: $ConfigJsonFile"
            }

            $data = Get-Content $ConfigJsonFile -Raw | ConvertFrom-Json
        } catch {
            Write-Error $_.Exception.Message
            exit 1
        }

        $baseURL = "https://$($data.Instance).screenconnect.com/Bin/ScreenConnect.ClientSetup.msi?e=Access&y=Guest"
        $defaultQueryString = $data.DefaultScreenConnectQueryString
        $finalURL = $baseURL + $defaultQueryString

        foreach ($mapping in @($data.ScreenConnectDownloadMappings)) {
            if ($env:COMPUTERNAME -like $mapping.Pattern) {
                $finalURL = $baseURL + $mapping.QueryString
                break
            }
        }
    }
    'Manual' {
        $finalURL = "https://$($Instance).screenconnect.com/Bin/ScreenConnect.ClientSetup.msi?e=Access&y=Guest"

        if ($DeviceName) { $finalURL += "&t=$DeviceName" }
        $finalURL += "&c=$Company&c=$Site&c=$Department&c=$DeviceType&c=&c=&c=&c="
    }
    default {
        Write-Error "Select one of the supported parameter sets: -MsiURL, -ConfigJsonFile, or the manual instance/device fields."
        exit 1
    }
}

Write-Verbose "Using ScreenConnect download URL: $finalURL"
try { 
    Invoke-WebRequest -Uri $finalURL -OutFile $downloadFile
} catch {
    Write-Error "Failed to download ScreenConnect MSI from URL: $finalURL. Error: $_"
    exit 1
}

if($DownloadOnly) {
    Write-Host "Download completed. MSI saved to: $downloadFile" -ForegroundColor Green
    exit 0
} 

Write-Verbose "Download completed. Starting installation..."
try {
    Stop-ScreenConnectService

    $installProcess = Start-Process msiexec.exe -ArgumentList '/I', $downloadFile, '/qn' -Wait -PassThru

    if ($installProcess.ExitCode -ne 0) {
        throw "msiexec exited with code $($installProcess.ExitCode)."
    }

    Write-Verbose "ScreenConnect installation completed. Starting the service..."
    Get-Service "ScreenConnect Client*" | Start-Service

    if ($DetectionMethodRegistryKeys) {
        $KeyPath = "HKLM:\Software\$Instance\ScreenConnect"
        $ValueName = "Version"
        $ValueData = "$version"

        if (-not (Test-Path -Path $KeyPath)) {
            New-Item -Path $KeyPath -Force | Out-Null
        }

        if (Get-ItemProperty -Path $KeyPath -Name $ValueName -ErrorAction SilentlyContinue) {
            Set-ItemProperty -Path $KeyPath -Name $ValueName -Value $ValueData -Force
        }
        else {
            New-ItemProperty -Path $KeyPath -Name $ValueName -Value $ValueData -PropertyType String -Force | Out-Null
        }
    }
} catch {
    Write-Verbose "Installation failed. Attempting to start the ScreenConnect service if it still exists..."
    Get-Service "ScreenConnect Client*" | Start-Service
    Write-Error "Failed to start installation process. Error: $_"
    exit 1
}