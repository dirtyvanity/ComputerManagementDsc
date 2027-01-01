<#
    .SYNOPSIS
        Unit test for DSC_SmbServerConfiguration DSC resource.

    .NOTES
#>

# Suppressing this rule because Script Analyzer does not understand Pester's syntax.
[System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '')]
param ()

BeforeDiscovery {
    try
    {
        if (-not (Get-Module -Name 'DscResource.Test'))
        {
            # Assumes dependencies has been resolved, so if this module is not available, run 'noop' task.
            if (-not (Get-Module -Name 'DscResource.Test' -ListAvailable))
            {
                # Redirect all streams to $null, except the error stream (stream 2)
                & "$PSScriptRoot/../../build.ps1" -Tasks 'noop' 2>&1 4>&1 5>&1 6>&1 > $null
            }

            # If the dependencies has not been resolved, this will throw an error.
            Import-Module -Name 'DscResource.Test' -Force -ErrorAction 'Stop'
        }
    }
    catch [System.IO.FileNotFoundException]
    {
        throw 'DscResource.Test module dependency not found. Please run ".\build.ps1 -ResolveDependency -Tasks build" first.'
    }
}

BeforeAll {
    $script:dscModuleName = 'ComputerManagementDsc'
    $script:dscResourceName = 'DSC_SmbServerConfiguration'

    $script:testEnvironment = Initialize-TestEnvironment `
        -DSCModuleName $script:dscModuleName `
        -DSCResourceName $script:dscResourceName `
        -ResourceType 'Mof' `
        -TestType 'Unit'

    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '..\TestHelpers\CommonTestHelper.psm1')

    $PSDefaultParameterValues['InModuleScope:ModuleName'] = $script:dscResourceName
    $PSDefaultParameterValues['Mock:ModuleName'] = $script:dscResourceName
    $PSDefaultParameterValues['Should:ModuleName'] = $script:dscResourceName

    $script:stubWindowsServer2022 = {
        <#
            .SYNOPSIS
                Stub for Set-SmbServerConfiguration on Windows Server 2022 and older.

            .DESCRIPTION
                Has the parameters of Windows Server 2022 and older that the tests use, so the
                tests do not depend on the operating system they run on.

            .PARAMETER AutoDisconnectTimeout
                Specifies the auto disconnect time-out.

            .PARAMETER EnableSMB1Protocol
                Specifies whether the SMB1 protocol is enabled.

            .PARAMETER Confirm
                Specifies whether to ask for confirmation.

            .EXAMPLE
                Set-SmbServerConfiguration -AutoDisconnectTimeout 15 -Confirm:$false
        #>
        function script:Set-SmbServerConfiguration
        {
            [CmdletBinding()]
            [OutputType()]
            param
            (
                [Parameter()]
                [System.UInt32]
                $AutoDisconnectTimeout,

                [Parameter()]
                [System.Boolean]
                $EnableSMB1Protocol,

                [Parameter()]
                [System.Management.Automation.SwitchParameter]
                $Confirm
            )

            return
        }
    }

    $script:stubWindowsServer2025 = {
        <#
            .SYNOPSIS
                Stub for Set-SmbServerConfiguration on Windows Server 2025.

            .DESCRIPTION
                Has the parameters of Windows Server 2025 that the tests use, so the
                tests do not depend on the operating system they run on.

            .PARAMETER AutoDisconnectTimeoutInMinutesV1
                Specifies the auto disconnect time-out V1, in minutes.

            .PARAMETER AutoDisconnectTimeoutInSecondsV2
                Specifies the auto disconnect time-out V2, in seconds.

            .PARAMETER EnableSMB1Protocol
                Specifies whether the SMB1 protocol is enabled.

            .PARAMETER Confirm
                Specifies whether to ask for confirmation.

            .EXAMPLE
                Set-SmbServerConfiguration -AutoDisconnectTimeoutInMinutesV1 15 -Confirm:$false
        #>
        function script:Set-SmbServerConfiguration
        {
            [CmdletBinding()]
            [OutputType()]
            param
            (
                [Parameter()]
                [System.UInt32]
                $AutoDisconnectTimeoutInMinutesV1,

                [Parameter()]
                [System.UInt32]
                $AutoDisconnectTimeoutInSecondsV2,

                [Parameter()]
                [System.Boolean]
                $EnableSMB1Protocol,

                [Parameter()]
                [System.Management.Automation.SwitchParameter]
                $Confirm
            )

            return
        }
    }
}

AfterAll {
    $PSDefaultParameterValues.Remove('InModuleScope:ModuleName')
    $PSDefaultParameterValues.Remove('Mock:ModuleName')
    $PSDefaultParameterValues.Remove('Should:ModuleName')

    Restore-TestEnvironment -TestEnvironment $script:testEnvironment

    # Unload the module being tested so that it doesn't impact any other tests.
    Get-Module -Name $script:dscResourceName -All | Remove-Module -Force

    # Remove module common test helper.
    Get-Module -Name 'CommonTestHelper' -All | Remove-Module -Force
}

Describe 'DSC_SmbServerConfiguration\Get-TargetResource' -Tag 'Get' {
    Context 'When getting the Target Resource information' {
        It 'Should get the current SMB server configuration state' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $SmbServerConfiguration = Get-TargetResource -IsSingleInstance Yes

                $SmbServerConfiguration.EnableSMB1Protocol | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AnnounceComment | Should -BeOfType String
                $SmbServerConfiguration.AnnounceServer | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AsynchronousCredits | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AuditSmb1Access | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AutoShareServer | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.AutoShareWorkstation | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.CachedOpenLimit | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.DurableHandleV2TimeoutInSeconds | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableAuthenticateUserSharing | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableDownlevelTimewarp | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableForcedLogoff | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableLeasing | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableMultiChannel | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableOplocks | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableSecuritySignature | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableSMB2Protocol | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EnableStrictNameChecking | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.EncryptData | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.IrpStackSize | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.KeepAliveTime | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxChannelPerSession | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxMpxCount | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxSessionPerConnection | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxThreadsPerQueue | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.MaxWorkItems | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.NullSessionPipes | Should -BeOfType String
                $SmbServerConfiguration.NullSessionShares | Should -BeOfType String
                $SmbServerConfiguration.OplockBreakWait | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.PendingClientTimeoutInSeconds | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.RejectUnencryptedAccess | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.RequireSecuritySignature | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ServerHidden | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.Smb2CreditsMax | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.Smb2CreditsMin | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.SmbServerNameHardeningLevel | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.TreatHostAsStableStorage | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateAliasNotCircular | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateShareScope | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateShareScopeNotAliased | Should -Not -BeNullOrEmpty
                $SmbServerConfiguration.ValidateTargetName | Should -Not -BeNullOrEmpty
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns the property AutoDisconnectTimeout' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeout = [System.UInt32] 15
                    EnableSMB1Protocol    = $false
                }
            }
        }

        It 'Should return AutoDisconnectTimeout and $null for the parameters of Windows Server 2025' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $result = Get-TargetResource -IsSingleInstance 'Yes'

                $result.AutoDisconnectTimeout | Should -Be 15
                $result.EnableSMB1Protocol | Should -BeFalse
                $result.ContainsKey('AutoDisconnectTimeoutInMinutesV1') | Should -BeTrue
                $result.AutoDisconnectTimeoutInMinutesV1 | Should -BeNullOrEmpty
                $result.ContainsKey('AutoDisconnectTimeoutInSecondsV2') | Should -BeTrue
                $result.AutoDisconnectTimeoutInSecondsV2 | Should -BeNullOrEmpty
            }
        }
    }

    Context 'When Get-SmbServerConfiguration returns the properties of Windows Server 2025' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeoutInMinutesV1 = [System.UInt32] 0
                    AutoDisconnectTimeoutInSecondsV2 = [System.UInt32] 900
                    EnableSMB1Protocol               = $false
                }
            }
        }

        It 'Should return both values unchanged and $null for AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $result = Get-TargetResource -IsSingleInstance 'Yes'

                $result.AutoDisconnectTimeoutInMinutesV1 | Should -BeExactly 0
                $result.AutoDisconnectTimeoutInSecondsV2 | Should -BeExactly 900
                $result.EnableSMB1Protocol | Should -BeFalse
                $result.ContainsKey('AutoDisconnectTimeout') | Should -BeTrue
                $result.AutoDisconnectTimeout | Should -BeNullOrEmpty
            }
        }
    }
}

Describe 'DSC_SmbServerConfiguration\Test-TargetResource' -Tag 'Test' {
    Context 'When the SMB Server is in the desired state' {
        BeforeAll {
            Mock -CommandName Assert-AutoDisconnectTimeoutParameter

            Mock -CommandName Get-SmbServerConfiguration {
                return @{
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }
            }
        }

        It 'Should return true' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $fullParams = @{
                    IsSingleInstance                = 'Yes'
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }

                $TestEnvironmentResult = Test-TargetResource @fullParams
                $TestEnvironmentResult | Should -BeTrue
            }
        }
    }

    Context 'When the SMB Server is not in the desired state' {
        BeforeDiscovery {
            $testCases = @(
                @{
                    smbSetting = 'AnnounceComment'
                    newValue   = 'Test String'
                }
                @{
                    smbSetting = 'AnnounceServer'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AsynchronousCredits'
                    newValue   = 32
                }
                @{
                    smbSetting = 'AuditSmb1Access'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AutoDisconnectTimeout'
                    newValue   = 30
                }
                @{
                    smbSetting = 'AutoShareServer'
                    newValue   = $false
                }
                @{
                    smbSetting = 'AutoShareWorkstation'
                    newValue   = $false
                }
                @{
                    smbSetting = 'CachedOpenLimit'
                    newValue   = 20
                }
                @{
                    smbSetting = 'DurableHandleV2TimeoutInSeconds'
                    newValue   = 360
                }
                @{
                    smbSetting = 'EnableAuthenticateUserSharing'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableDownlevelTimewarp'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableForcedLogoff'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableLeasing'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableMultiChannel'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableOplocks'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB1Protocol'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB2Protocol'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableStrictNameChecking'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EncryptData'
                    newValue   = $true
                }
                @{
                    smbSetting = 'IrpStackSize'
                    newValue   = 30
                }
                @{
                    smbSetting = 'KeepAliveTime'
                    newValue   = 4
                }
                @{
                    smbSetting = 'MaxChannelPerSession'
                    newValue   = 16
                }
                @{
                    smbSetting = 'MaxMpxCount'
                    newValue   = 25
                }
                @{
                    smbSetting = 'MaxSessionPerConnection'
                    newValue   = 16000
                }
                @{
                    smbSetting = 'MaxThreadsPerQueue'
                    newValue   = 10
                }
                @{
                    smbSetting = 'MaxWorkItems'
                    newValue   = 2
                }
                @{
                    smbSetting = 'NullSessionPipes'
                    newValue   = 'TestPipe'
                }
                @{
                    smbSetting = 'NullSessionShares'
                    newValue   = 'TestShare'
                }
                @{
                    smbSetting = 'OplockBreakWait'
                    newValue   = 60
                }
                @{
                    smbSetting = 'PendingClientTimeoutInSeconds'
                    newValue   = 240
                }
                @{
                    smbSetting = 'RejectUnencryptedAccess'
                    newValue   = $false
                }
                @{
                    smbSetting = 'RequireSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ServerHidden'
                    newValue   = $false
                }
                @{
                    smbSetting = 'Smb2CreditsMax'
                    newValue   = 1024
                }
                @{
                    smbSetting = 'Smb2CreditsMin'
                    newValue   = 256
                }
                @{
                    smbSetting = 'SmbServerNameHardeningLevel'
                    newValue   = 1
                }
                @{
                    smbSetting = 'TreatHostAsStableStorage'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ValidateAliasNotCircular'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScope'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScopeNotAliased'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateTargetName'
                    newValue   = $false
                }
            )
        }

        BeforeAll {
            Mock -CommandName Assert-AutoDisconnectTimeoutParameter

            Mock -CommandName Get-SmbServerConfiguration {
                return @{
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }
            }
        }
        It 'Should return false when <smbSetting> setting changes are required' -TestCases $testCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                Set-StrictMode -Version 1.0

                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $smbSetting      = $newValue
                }

                $TestEnvironmentResult = Test-TargetResource @caseParams
                $TestEnvironmentResult | Should -BeFalse
            }
        }
    }

    Context 'When Set-SmbServerConfiguration is not available and no auto disconnect time-out is specified' {
        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    EnableSMB1Protocol = $true
                }
            }

            Mock -CommandName Get-Command -ParameterFilter {
                $Name -eq 'Set-SmbServerConfiguration'
            } -MockWith {
                throw 'The term Set-SmbServerConfiguration is not recognized.'
            }
        }

        It 'Should return true without looking for Set-SmbServerConfiguration' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                Test-TargetResource -IsSingleInstance 'Yes' -EnableSMB1Protocol $true | Should -BeTrue
            }

            Should -Invoke -CommandName Get-Command -ParameterFilter {
                $Name -eq 'Set-SmbServerConfiguration'
            } -Exactly -Times 0 -Scope It
        }
    }

    Context 'When Set-SmbServerConfiguration has the parameters of Windows Server 2022 and older' {
        BeforeDiscovery {
            $timeoutTestCases = @(
                @{
                    value    = 15
                    expected = $true
                }
                @{
                    value    = 30
                    expected = $false
                }
            )

            $unsupportedParameterTestCases = @(
                @{
                    parameterName = 'AutoDisconnectTimeoutInMinutesV1'
                }
                @{
                    parameterName = 'AutoDisconnectTimeoutInSecondsV2'
                }
            )
        }

        BeforeAll {
            InModuleScope -ScriptBlock $script:stubWindowsServer2022

            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeout = [System.UInt32] 15
                }
            }
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should return <expected> for AutoDisconnectTimeout <value>' -ForEach $timeoutTestCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                Set-StrictMode -Version 1.0

                Test-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout $value | Should -Be $expected
            }
        }

        It 'Should throw the correct error for <parameterName>' -ForEach $unsupportedParameterTestCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $parameterName   = 0
                }

                $errorMessage = $script:localizedData.AutoDisconnectTimeoutVersionNotSupported -f $parameterName
                $errorMessage | Should -Not -BeNullOrEmpty

                {
                    Set-StrictMode -Version 1.0

                    Test-TargetResource @caseParams
                } | Should -Throw -ExpectedMessage ($errorMessage + '*')
            }
        }
    }

    Context 'When Set-SmbServerConfiguration has the parameters of Windows Server 2025' {
        BeforeDiscovery {
            $timeoutTestCases = @(
                @{
                    minutes  = 0
                    seconds  = 900
                    expected = $true
                }
                @{
                    minutes  = 15
                    seconds  = 900
                    expected = $false
                }
                @{
                    minutes  = 0
                    seconds  = 0
                    expected = $false
                }
            )
        }

        BeforeAll {
            InModuleScope -ScriptBlock $script:stubWindowsServer2025

            Mock -CommandName Get-SmbServerConfiguration -MockWith {
                return [PSCustomObject] @{
                    AutoDisconnectTimeoutInMinutesV1 = [System.UInt32] 0
                    AutoDisconnectTimeoutInSecondsV2 = [System.UInt32] 900
                }
            }
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should return <expected> for <minutes> minutes and <seconds> seconds' -ForEach $timeoutTestCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                $caseParams = @{
                    IsSingleInstance                 = 'Yes'
                    AutoDisconnectTimeoutInMinutesV1 = $minutes
                    AutoDisconnectTimeoutInSecondsV2 = $seconds
                }

                Set-StrictMode -Version 1.0

                Test-TargetResource @caseParams | Should -Be $expected
            }
        }

        It 'Should throw the correct error for AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                $errorMessage = $script:localizedData.AutoDisconnectTimeoutNotSupported
                $errorMessage | Should -Not -BeNullOrEmpty

                {
                    Set-StrictMode -Version 1.0

                    Test-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 0
                } | Should -Throw -ExpectedMessage ($errorMessage + '*')
            }
        }
    }
}

Describe 'DSC_SmbServerConfiguration\Set-TargetResource' -Tag 'Set' {
    Context 'When configuration is required' {
        BeforeDiscovery {
            $testCases = @(
                @{
                    smbSetting = 'AnnounceComment'
                    newValue   = 'Test String'
                }
                @{
                    smbSetting = 'AnnounceServer'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AsynchronousCredits'
                    newValue   = 32
                }
                @{
                    smbSetting = 'AuditSmb1Access'
                    newValue   = $true
                }
                @{
                    smbSetting = 'AutoShareServer'
                    newValue   = $false
                }
                @{
                    smbSetting = 'AutoShareWorkstation'
                    newValue   = $false
                }
                @{
                    smbSetting = 'CachedOpenLimit'
                    newValue   = 20
                }
                @{
                    smbSetting = 'DurableHandleV2TimeoutInSeconds'
                    newValue   = 360
                }
                @{
                    smbSetting = 'EnableAuthenticateUserSharing'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableDownlevelTimewarp'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableForcedLogoff'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableLeasing'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableMultiChannel'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableOplocks'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB1Protocol'
                    newValue   = $true
                }
                @{
                    smbSetting = 'EnableSMB2Protocol'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EnableStrictNameChecking'
                    newValue   = $false
                }
                @{
                    smbSetting = 'EncryptData'
                    newValue   = $true
                }
                @{
                    smbSetting = 'IrpStackSize'
                    newValue   = 30
                }
                @{
                    smbSetting = 'KeepAliveTime'
                    newValue   = 4
                }
                @{
                    smbSetting = 'MaxChannelPerSession'
                    newValue   = 16
                }
                @{
                    smbSetting = 'MaxMpxCount'
                    newValue   = 25
                }
                @{
                    smbSetting = 'MaxSessionPerConnection'
                    newValue   = 16000
                }
                @{
                    smbSetting = 'MaxThreadsPerQueue'
                    newValue   = 10
                }
                @{
                    smbSetting = 'MaxWorkItems'
                    newValue   = 2
                }
                @{
                    smbSetting = 'NullSessionPipes'
                    newValue   = 'TestPipe'
                }
                @{
                    smbSetting = 'NullSessionShares'
                    newValue   = 'TestShare'
                }
                @{
                    smbSetting = 'OplockBreakWait'
                    newValue   = 60
                }
                @{
                    smbSetting = 'PendingClientTimeoutInSeconds'
                    newValue   = 240
                }
                @{
                    smbSetting = 'RejectUnencryptedAccess'
                    newValue   = $false
                }
                @{
                    smbSetting = 'RequireSecuritySignature'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ServerHidden'
                    newValue   = $false
                }
                @{
                    smbSetting = 'Smb2CreditsMax'
                    newValue   = 1024
                }
                @{
                    smbSetting = 'Smb2CreditsMin'
                    newValue   = 256
                }
                @{
                    smbSetting = 'SmbServerNameHardeningLevel'
                    newValue   = 1
                }
                @{
                    smbSetting = 'TreatHostAsStableStorage'
                    newValue   = $true
                }
                @{
                    smbSetting = 'ValidateAliasNotCircular'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScope'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateShareScopeNotAliased'
                    newValue   = $false
                }
                @{
                    smbSetting = 'ValidateTargetName'
                    newValue   = $false
                }
            )
        }

        BeforeAll {
            Mock -CommandName Get-SmbServerConfiguration {
                return @{
                    AnnounceComment                 = ''
                    AnnounceServer                  = $false
                    AsynchronousCredits             = 64
                    AuditSmb1Access                 = $false
                    AutoDisconnectTimeout           = 15
                    AutoShareServer                 = $true
                    AutoShareWorkstation            = $true
                    CachedOpenLimit                 = 10
                    DurableHandleV2TimeoutInSeconds = 180
                    EnableAuthenticateUserSharing   = $false
                    EnableDownlevelTimewarp         = $false
                    EnableForcedLogoff              = $true
                    EnableLeasing                   = $true
                    EnableMultiChannel              = $true
                    EnableOplocks                   = $true
                    EnableSecuritySignature         = $false
                    EnableSMB1Protocol              = $false
                    EnableSMB2Protocol              = $true
                    EnableStrictNameChecking        = $true
                    EncryptData                     = $false
                    IrpStackSize                    = 15
                    KeepAliveTime                   = 2
                    MaxChannelPerSession            = 32
                    MaxMpxCount                     = 50
                    MaxSessionPerConnection         = 16384
                    MaxThreadsPerQueue              = 20
                    MaxWorkItems                    = 1
                    NullSessionPipes                = ''
                    NullSessionShares               = ''
                    OplockBreakWait                 = 35
                    PendingClientTimeoutInSeconds   = 120
                    RejectUnencryptedAccess         = $true
                    RequireSecuritySignature        = $false
                    ServerHidden                    = $true
                    Smb2CreditsMax                  = 2048
                    Smb2CreditsMin                  = 128
                    SmbServerNameHardeningLevel     = 0
                    TreatHostAsStableStorage        = $false
                    ValidateAliasNotCircular        = $true
                    ValidateShareScope              = $true
                    ValidateShareScopeNotAliased    = $true
                    ValidateTargetName              = $true
                }
            }

            Mock -CommandName Set-SmbServerConfiguration
        }

        It 'Runs the Set-SmbServerConfiguration cmdlet when the <smbSetting> needs to be changed' -TestCases $testCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                Set-StrictMode -Version 1.0

                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $smbSetting      = $newValue
                }

                Set-TargetResource @caseParams
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -Times 1 -Scope It
        }
    }

    Context 'When Set-SmbServerConfiguration has the parameters of Windows Server 2022 and older' {
        BeforeDiscovery {
            $unsupportedParameterTestCases = @(
                @{
                    parameterName = 'AutoDisconnectTimeoutInMinutesV1'
                }
                @{
                    parameterName = 'AutoDisconnectTimeoutInSecondsV2'
                }
            )
        }

        BeforeAll {
            InModuleScope -ScriptBlock $script:stubWindowsServer2022

            Mock -CommandName Set-SmbServerConfiguration
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should call Set-SmbServerConfiguration with the parameter AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 30 -EnableSMB1Protocol $false
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $AutoDisconnectTimeout -eq 30 -and $EnableSMB1Protocol -eq $false
            } -Exactly -Times 1 -Scope It
        }

        It 'Should throw the correct error for <parameterName>' -ForEach $unsupportedParameterTestCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $parameterName   = 0
                }

                $errorMessage = $script:localizedData.AutoDisconnectTimeoutVersionNotSupported -f $parameterName
                $errorMessage | Should -Not -BeNullOrEmpty

                {
                    Set-StrictMode -Version 1.0

                    Set-TargetResource @caseParams
                } | Should -Throw -ExpectedMessage ($errorMessage + '*')
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -Exactly -Times 0 -Scope It
        }
    }

    Context 'When Set-SmbServerConfiguration has the parameters of Windows Server 2025' {
        BeforeDiscovery {
            $parameterTestCases = @(
                @{
                    parameterName      = 'AutoDisconnectTimeoutInMinutesV1'
                    otherParameterName = 'AutoDisconnectTimeoutInSecondsV2'
                }
                @{
                    parameterName      = 'AutoDisconnectTimeoutInSecondsV2'
                    otherParameterName = 'AutoDisconnectTimeoutInMinutesV1'
                }
            )
        }

        BeforeAll {
            InModuleScope -ScriptBlock $script:stubWindowsServer2025

            Mock -CommandName Set-SmbServerConfiguration
        }

        AfterAll {
            InModuleScope -ScriptBlock {
                Remove-Item -Path 'function:Set-SmbServerConfiguration' -Force
            }
        }

        It 'Should call Set-SmbServerConfiguration with only <parameterName>' -ForEach $parameterTestCases {
            InModuleScope -Parameters $_ -ScriptBlock {
                $caseParams = @{
                    IsSingleInstance = 'Yes'
                    $parameterName   = 0
                }

                Set-StrictMode -Version 1.0

                $null = Set-TargetResource @caseParams
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $PesterBoundParameters.ContainsKey($parameterName) -and
                $PesterBoundParameters[$parameterName] -eq 0 -and
                -not $PesterBoundParameters.ContainsKey($otherParameterName)
            } -Exactly -Times 1 -Scope It
        }

        It 'Should call Set-SmbServerConfiguration with both parameters' {
            InModuleScope -ScriptBlock {
                Set-StrictMode -Version 1.0

                $null = Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeoutInMinutesV1 20 -AutoDisconnectTimeoutInSecondsV2 900
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -ParameterFilter {
                $AutoDisconnectTimeoutInMinutesV1 -eq 20 -and $AutoDisconnectTimeoutInSecondsV2 -eq 900
            } -Exactly -Times 1 -Scope It
        }

        It 'Should throw the correct error for AutoDisconnectTimeout' {
            InModuleScope -ScriptBlock {
                $errorMessage = $script:localizedData.AutoDisconnectTimeoutNotSupported
                $errorMessage | Should -Not -BeNullOrEmpty

                {
                    Set-StrictMode -Version 1.0

                    Set-TargetResource -IsSingleInstance 'Yes' -AutoDisconnectTimeout 0
                } | Should -Throw -ExpectedMessage ($errorMessage + '*')
            }

            Should -Invoke -CommandName Set-SmbServerConfiguration -Exactly -Times 0 -Scope It
        }
    }
}
