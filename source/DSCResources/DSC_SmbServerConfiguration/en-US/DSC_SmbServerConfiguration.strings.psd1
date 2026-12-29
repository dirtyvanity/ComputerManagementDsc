# Localized resources for WindowsOptionalFeature

ConvertFrom-StringData @'
    GetTargetResourceMessage = Getting the current state of the SMB Server.
    TestTargetResourceMessage = Determining if the SMB Server is in the desired state.
    EvaluatingProperties = Evaluating the '{0}' property of the SMB Server. Current value '{1}'. Requested value '{2}'.
    UpdatingProperties = Updating properties on the SMB Server.
    AutoDisconnectTimeoutNotSupported = The parameter 'AutoDisconnectTimeout' is not supported on Windows Server 2025. Use the parameters 'AutoDisconnectTimeoutInMinutesV1' and 'AutoDisconnectTimeoutInSecondsV2' instead.
    AutoDisconnectTimeoutVersionNotSupported = The parameter '{0}' is only supported on Windows Server 2025. Use the parameter 'AutoDisconnectTimeout' instead.
'@
