---
external help file: AutomatedLabCore-help.xml
Module Name: AutomatedLabCore
online version: https://automatedlab.org/en/latest/AutomatedLabCore/en-us/Get-LabCommand
schema: 2.0.0
---

# Get-LabCommand

## SYNOPSIS
List the commands of AutomatedLab with a short description

## SYNTAX

```
Get-LabCommand [[-Name] <String[]>] [-Module <String[]>] [-IncludeHelperModule] [-NoSynopsis]
 [<CommonParameters>]
```

## DESCRIPTION
The module AutomatedLab does not export commands itself, they are exported by the modules it depends on.
Get-LabCommand lists the commands of all AutomatedLab modules with their module and synopsis, to make it
easier to discover what is available.

## EXAMPLES

### Example 1
```powershell
Get-LabCommand
```

Lists all commands of the AutomatedLab modules

### Example 2
```powershell
Get-LabCommand -Name *Certificate*
```

Lists all commands that deal with certificates

### Example 3
```powershell
Get-LabCommand -Module AutomatedLabDefinition -NoSynopsis
```

Lists the commands of one module without reading the help content, which is faster

## PARAMETERS

### -Name
The name of the commands to list. Wildcards are supported.

```yaml
Type: String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 0
Default value: *
Accept pipeline input: False
Accept wildcard characters: True
```

### -Module
The modules to list commands of. Wildcards are supported.

```yaml
Type: String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: AutomatedLab*
Accept pipeline input: False
Accept wildcard characters: True
```

### -IncludeHelperModule
Also list the commands of the helper modules HostsFile, PSLog and PSFileTransfer

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -NoSynopsis
Do not read the synopsis from the help content

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### None

## OUTPUTS

### System.Management.Automation.PSCustomObject

## NOTES

## RELATED LINKS
