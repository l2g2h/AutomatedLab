function Get-LabCommand
{
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param
    (
        [Parameter(Position = 0)]
        [SupportsWildcards()]
        [string[]]
        $Name = '*',

        [SupportsWildcards()]
        [string[]]
        $Module = 'AutomatedLab*',

        [switch]
        $IncludeHelperModule,

        [switch]
        $NoSynopsis
    )

    $moduleFilter = @($Module)
    if ($IncludeHelperModule)
    {
        $moduleFilter += 'HostsFile', 'PSLog', 'PSFileTransfer'
    }

    $commands = Get-Command -Module $moduleFilter -Name $Name -CommandType Function, Cmdlet -ErrorAction SilentlyContinue |
        Sort-Object -Property ModuleName, Name -Unique

    foreach ($command in $commands)
    {
        $synopsis = $null
        if (-not $NoSynopsis)
        {
            $synopsis = (Get-Help -Name $command.Name -ErrorAction SilentlyContinue | Select-Object -First 1).Synopsis
            # Without help content, Get-Help returns the syntax as synopsis
            if ($synopsis -and $synopsis.Trim().StartsWith($command.Name))
            {
                $synopsis = $null
            }
            if ($synopsis)
            {
                $synopsis = $synopsis.Trim()
            }
        }

        [pscustomobject]@{
            PSTypeName = 'AutomatedLab.CommandOverview'
            Name       = $command.Name
            Module     = $command.ModuleName
            Synopsis   = $synopsis
        }
    }
}
