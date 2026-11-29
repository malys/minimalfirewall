using System.Runtime.CompilerServices;
using System.Text.Json;
using MinimalFirewall;

internal static class WslChecks
{
    internal static void Run()
    {
        FirewallRuntime.Initialize(service: false);
        string? decision = null;
        TimeSpan duration = default;
        var pending = new PendingConnectionViewModel
        {
            AppPath = "/usr/bin/synthetic",
            Direction = "Outgoing",
            WslReply = (choice, time) => { decision = choice; duration = time; }
        };
        var payload = new ProcessPendingConnectionPayload { PendingConnection = pending, Decision = "Allow", Duration = TimeSpan.FromMinutes(2) };
        var task = new FirewallTask(FirewallTaskType.ProcessPendingConnection, payload);
        Assert(BackgroundFirewallTaskService.IsLocalWslDecision(task), "WSL decisions must bypass Windows elevation and remote dispatch.");
        Assert(!BackgroundFirewallTaskService.IsLocalWslDecision(new(FirewallTaskType.CreateAdvancedRule, payload)), "Only WSL pending decisions may bypass the Windows writer gate.");
        var serialized = ServiceRequest.FromTask(task).Payload.GetProperty(nameof(ProcessPendingConnectionPayload.PendingConnection));
        Assert(!serialized.TryGetProperty(nameof(PendingConnectionViewModel.WslReply), out _), "Never serialize a local WSL callback over the SYSTEM pipe.");
        // This local branch needs no Windows services. An uninitialized instance detects accidental field or COM access.
        var actions = (FirewallActionsService)RuntimeHelpers.GetUninitializedObject(typeof(FirewallActionsService));
        actions.ProcessPendingConnection(pending, payload.Decision, payload.Duration);
        Assert(decision == "Allow" && duration == payload.Duration, "Reply to opensnitchd under a non-owner session without Windows mutations.");
        var settings = new AppSettings();
        settings.ApplyMachinePolicy(new MachinePolicy { AutoCleanUpOrphanedRules = true });
        Assert(MachinePolicy.Contains(nameof(AppSettings.AutoCleanUpOrphanedRules)) && MachinePolicy.Read(settings).AutoCleanUpOrphanedRules,
            "Automatic Windows cleanup must follow the shared service policy.");
    }

    private static void Assert(bool condition, string message)
    {
        if (!condition) throw new InvalidOperationException(message);
    }
}