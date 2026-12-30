# Description

The resource is used to manage SMB Server Settings.

## Requirements

Windows Server 2012 or newer.

## Auto disconnect time-out

Which parameters can be used depends on the operating system. The resource
throws an exception if `Set-SmbServerConfiguration` does not have the parameter.

- Windows Server 2022 and older: `AutoDisconnectTimeout`.
- Windows Server 2025: `AutoDisconnectTimeoutInMinutesV1` and
  `AutoDisconnectTimeoutInSecondsV2`.
