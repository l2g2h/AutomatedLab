<#
Deploy ConfigurationManager 2509 (current branch baseline) in a lab

Version 2509 has no pre-configured download address, because the evaluation media requires a registration:
https://www.microsoft.com/en-us/evalcenter/download-microsoft-endpoint-configuration-manager

Before running this script, either
- download the media and extract it (e.g. with 7-Zip) to "$labSources\SoftwarePackages\CM-2509-CB",
  so that "$labSources\SoftwarePackages\CM-2509-CB\SMSSETUP\BIN\X64\setup.exe" exists, or
- register a download address:
  Set-PSFConfig -Module AutomatedLab -Name ConfigurationManagerUrl2509CB -Value '<Uri>' -PassThru | Register-PSFConfig

Configuration Manager 2309 and newer require the Microsoft ODBC Driver 18 for SQL Server. The role installs it
on the site server and on the SQL server of the lab.
#>
param
(
    # Lab Name
    [string]
    $LabName = 'cm2509',

    # Hypervisor to use
    [ValidateSet('Azure', 'HyperV')]
    [string]
    $Engine = 'HyperV',

    # Domain FQDn
    [string]
    $DomainName = 'contoso.com',

    # Path to SQL 2022, leave empty to auto-select
    [string]
    $SqlServerIsoPath,

    # Azure region, if used
    [string]
    $AzureRegionDisplayName = 'west europe',

    # Azure subscription name. Leave empty to use current subscription
    [string]
    $AzureSubscriptionName,

    # OS Name, refer to Get-LabAvailableOperatingSystem to select
    [string]
    $OSName = 'Windows Server 2025 Datacenter Evaluation (Desktop Experience)'
)

if ($Engine -eq 'Azure' -and -not $AzureSubscriptionName)
{
    Write-ScreenInfo -Type Warning -Message "No Azure subscription selected. Using '$($(Get-AzContext).Subscription.Name)'"
}

New-LabDefinition -Name $LabName -DefaultVirtualizationEngine $Engine

if ($Engine -eq 'Azure')
{
    Add-LabAzureSubscription -DefaultLocationName $AzureRegionDisplayName -SubscriptionName $AzureSubscriptionName
}

if (-not $SqlServerIsoPath)
{
    $iso = Get-ChildItem -File -Filter *SQL*2022* -Path "$(Get-LabSourcesLocation -Local)\ISOs"
    if (-not $iso)
    {
        Write-Error -Message 'No SQL server ISO available.'
        return
    }

    $SqlServerIsoPath = $iso.Fullname
    
    if ($Engine -eq 'Azure')
    {
        $SqlServerIsoPath = $SqlServerIsoPath.Replace((Get-LabSourcesLocation -Local), $labSources)
    }
}

Add-LabIsoImageDefinition -Path $SqlServerIsoPath -Name SQLServer2022
if ($Engine -eq 'Azure')
{
    Sync-LabAzureLabSources -Filter ([IO.Path]::GetFileName($SqlServerIsoPath)) -Verbose
}

Add-LabDomainDefinition -Name $DomainName -AdminUser install -AdminPassword Somepass1
Set-LabInstallationCredential -Username install -Password Somepass1

$PSDefaultParameterValues = @{
    'Add-LabMachineDefinition:Memory'          = 4GB
    'Add-LabMachineDefinition:OperatingSystem' = $OSName
    'Add-LabMachineDefinition:DomainName'      = $DomainName
}

Add-LabMachineDefinition -Name CMDC01 -Roles RootDC, CaRoot

$dbRole = Get-LabMachineRoleDefinition -Role SQLServer2022 -Properties @{
    Collation = 'SQL_Latin1_General_CP1_CI_AS'
}
Add-LabMachineDefinition -Name CMDB01 -Roles $dbRole

<#
For possible Syntax, refer to Get-LabMachineRoleDefinition -Role ConfigurationManager -Syntax
Valid CM roles need to be passed as a single (!) comma-separated string in Roles property, for example:
 Get-LabMachineRoleDefinition -Role ConfigurationManager -Properties @{
    Roles = 'Reporting Services Point,Endpoint Protection Point'
}
Valid roles: None,Management Point,Distribution Point,Software Update Point,Reporting Services Point,Endpoint Protection Point
#>
$cmRole = Get-LabMachineRoleDefinition -Role ConfigurationManager -Properties @{
    Version = '2509'
}
Add-LabMachineDefinition -Name CMCM01 -Roles $cmRole

Install-Lab
