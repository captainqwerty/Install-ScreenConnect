<!-- ReadMe Template: 2.0.2 -->
<div id="top"></div>

<div align="center">

<h1><b>Install-ScreenConnect</b></h1>
  <p>
    Download and install the ScreenConnect client MSI from a URL, config file, or manual instance settings.
    <br />
    <a href="https://github.com/captainqwerty/Install-ScreenConnect/releases">Releases</a> -
    <a href="https://github.com/captainqwerty/Install-ScreenConnect/issues">Report Bug</a> -
    <a href="https://github.com/captainqwerty/Install-ScreenConnect/blob/main/CHANGELOG.md">Change Log</a>
  </p>
</div>

<!-- ABOUT THE PROJECT -->
## About The Project

This PowerShell script downloads the ScreenConnect Client MSI and installs it on the local machine. It supports three ways to generate the download URL:

- directly from a supplied MSI URL
- from the included config.json file
- from manually provided instance and device metadata

It also includes a download-only mode for preparing installers without running the MSI, support for saving the MSI to a custom folder or full file path, and an optional detection-method registry-key feature for Intune or MECM scenarios.

### Features

* Downloads the ScreenConnect MSI and saves it as ScreenConnect.msi unless a custom path is supplied
* Supports URL, config-driven, and manual installation modes
* Uses machine-name patterns from config.json for environment-specific query strings
* Supports -DownloadOnly to skip installation and keep the MSI file only
* Supports -DownloadPath to save the MSI to a custom folder or specific .msi path
* Supports -DetectionMethodRegistryKeys to create registry detection values for Intune/MECM after a successful install
* Checks for an existing ScreenConnect service before installation

<p align="right">(<a href="#top">Back to top</a>)</p>

<!-- GETTING STARTED -->
## Getting Started

### Prerequisites

* Windows machine with PowerShell available
* Internet access to download the MSI file
* Administrator rights when installing the MSI (unless you use -DownloadOnly)
* The script folder containing config.json if you plan to use the config-based option

### Quick Start

1. Open PowerShell as Administrator if you want to install the MSI.
2. Navigate to the script folder.
3. Run one of the examples below.

<!-- USAGE EXAMPLES -->
## Usage

### Option 1: Use the included configuration file

```PowerShell
.\Install-ScreenConnect.ps1 -ConfigJsonFile .\config.json
```

### Option 2: Provide the MSI URL directly

```PowerShell
.\Install-ScreenConnect.ps1 -MsiURL "https://example.com/ScreenConnect.ClientSetup.msi"
```

### Option 3: Download the MSI only

```PowerShell
.\Install-ScreenConnect.ps1 -ConfigJsonFile .\config.json -DownloadOnly
```

### Option 4: Save the MSI to a custom location

```PowerShell
.\Install-ScreenConnect.ps1 -MsiURL "https://example.com/ScreenConnect.ClientSetup.msi" -DownloadPath "C:\Temp"
```

### Option 5: Use manual instance settings

```PowerShell
.\Install-ScreenConnect.ps1 -Instance "example" -Company "Contoso" -Site "Main" -Department "IT" -DeviceType "Laptop"
```

### Option 6: Create detection registry keys after installation

```PowerShell
.\Install-ScreenConnect.ps1 -MsiURL "https://example.com/ScreenConnect.ClientSetup.msi" -DetectionMethodRegistryKeys
```

### Notes

* By default, the MSI is saved as ScreenConnect.msi in the same folder as the script unless you use -DownloadPath.
* If -DownloadPath is a folder, the script saves the file there as ScreenConnect.msi.
* If -DownloadPath is a full .msi file path, the script uses that exact output path.
* The config.json file contains the default instance and hostname-based mappings used by the installer.
* If the script detects an existing ScreenConnect service, it will stop it before continuing.
* The -DetectionMethodRegistryKeys switch writes a simple version value under HKLM:\Software\<Instance>\ScreenConnect for detection workflows after a successful install only.

<!-- CONTRIBUTING -->
## Contributing

Contributions are welcome. If you would like to improve the script, please fork the repository, create a feature branch, and submit a pull request.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/YourImprovement`)
3. Commit your Changes (`git commit -m 'Add some improvement'`)
4. Push to the Branch (`git push origin feature/YourImprovement`)
5. Open a Pull Request

<p align="right">(<a href="#top">Back to top</a>)</p>

<!-- ACKNOWLEDGMENTS -->
## Acknowledgments

* [Othneildrew's Best-README-Template](https://github.com/othneildrew/Best-README-Template)

<p align="right">(<a href="#top">Back to top</a>)</p>