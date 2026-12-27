<h1>
  Minimal Firewall — working fork
  <a href="https://github.com/deminimis/minimalfirewall">
    <img src="https://github.com/deminimis/minimalfirewall/blob/main/assets/logo1.png" alt="Logo" width="100" height="100">
  </a>
</h1>

This is [malys's working fork](https://github.com/malys/minimalfirewall) of [Minimal Firewall by deminimis](https://github.com/deminimis/minimalfirewall). The original project provides the Windows Firewall frontend; this fork brings together development features and fixes for testing and daily use.

**The default branch is `local/integration`.** It combines the changes listed below. These changes may still be under review upstream; this branch and its builds are not official upstream releases.

- **Try this fork:** download the [latest integration prerelease](https://github.com/malys/minimalfirewall/releases/tag/integration-latest). It is rebuilt when `local/integration` changes. See [integration signing](docs/integration-signing.md) for the fork's signing certificate and verification instructions.
- **Install or update with [mise](https://mise.jdx.dev):** `mise use -g github:malys/minimalfirewall`, then `mise upgrade github:malys/minimalfirewall`. Start it with `MinimalFirewall`. Settings stay in `%LocalAppData%\MinimalFirewall` across updates. If you use the Windows service, close Minimal Firewall after an update and run `MinimalFirewall --install-service` in an administrator terminal: the service keeps its own protected copy.
- **Use the official release:** visit [deminimis/minimalfirewall](https://github.com/deminimis/minimalfirewall/releases). The WinGet package below installs the official project, not this fork.

## Features added in this fork

- **Applications view:** group rules by executable, search by name or path, filter applications, inspect individual rules and reported blocked attempts, and allow, block, or edit rules from one place. See [Applications behavior and scope](docs/applications-view.md).
- **Dashboard overview:** see a compact summary of firewall state and pending activity above the connection list.
- **Live Connections tools:** filter connections, refresh on demand, inspect connection and process properties, and mark closed connections.
- **More useful connection alerts:** inspect executable description, product, company, user, parent process, command line, and remote endpoint when available. Search online explicitly with Google, Bing, or DuckDuckGo, also from Applications.
- **Scoped popup decisions:** allow local-network access only, create a rule for the blocked address and port, or choose how long to ignore repeated alerts. Permanent allowance of an unsigned application asks for confirmation.
- **Tray actions and shortcuts:** allow an application from the tray, use global hotkeys, or block all traffic from the tray menu.
- **Policy checks and cleanup:** verify allowed applications for file changes on demand, optionally clean up orphaned rules at startup, and monitor the Secure Profile setting.
- **Optional Windows service:** keep monitoring and policy tasks running without an open UI, with per-session interfaces and shared policy storage. Portable elevated operation remains available. See [service installation and recovery](docs/service-session-architecture.md).
- **WSL 2 filtering through OpenSnitch:** decide per Linux program, manage WSL applications and rules alongside Windows entries, inspect WSL live connections, and create wildcard rules from alerts. Setup guidance shows the next missing prerequisite. This currently requires OpenSnitch **1.5.x** in the **default WSL distro**; unknown programs prompt while Lockdown Mode is on. See [WSL setup and limitations](docs/wsl-opensnitch.md).
- **UI and integration fixes:** persistent column preferences, layouts that keep controls accessible at larger text sizes, and fixes for shutdown, rule matching, wildcard limits, and service memory use.

The sections below describe the underlying application, its core features, and how to build it. [Screenshots of the fork](#screenshots) show several additions in action.

## About Minimal Firewall

Minimal Firewall enhances the built-in Windows Firewall to block all unknown network connections by default, giving you complete control. It prompts you for action when an application tries to connect, allowing you to mitigate malware, stop unwanted telemetry, and prevent data leaks. With Minimal Firewall, no application "phones home" without your explicit permission.

Unlike most other Firewall programs, Minimal Firewall acts as a frontend, avoiding enlarging your computer's attack surface by playing around with lower levels of the WFP. Minimal Firewall also has an audit feature to examine new rules added to Windows Firewall. When you use a WFP app, it acts as a filter on top of Windows Firewall. The problem is that Microsoft sets varying levels of importance to its firewall rules (e.g. those changed in group  policy editor or related to Windows Defender may have higher importance). So if the filter and Windows Firewall rules conflict, it's not clear which one supercedes the other. Minimal Firewall avoids this by working directly with Windows Firewall without having to shut off this key part of your Windows security. 

### 💾 Download the official upstream version [here](https://github.com/deminimis/minimalfirewall/releases)
<br>
or install with <b>Winget</b> (<i>may be a version behind while waiting to be approved</i>: <pre><code>winget install Deminimis.MinimalFirewall</code></pre>
</br>

#### Prerequisites
Install the [.NET 10 Desktop Runtime](https://dotnet.microsoft.com/en-us/download/dotnet/10.0) that matches your build: x64 for the standard download, or Arm64 for a native ARM64 build. The runtime is also available via Winget: `winget install Microsoft.DotNet.DesktopRuntime.10`.

## User Guide

The program is designed to be intuitive. For a concise user guide, see the [wiki](https://github.com/deminimis/minimalfirewall/wiki/Minimal-Firewall-User-Guide).

If Windows Update stalls or an app can't connect in Lockdown Mode, check **Applications → Reported blocked attempts (session)** even if you saw no popup. See [Troubleshoot a blocked connection](docs/applications-view.md#troubleshoot-a-blocked-connection) to find the Windows rule or filter that blocked it.

## Core Features

- **Lockdown Mode:** The heart of Minimal Firewall. When enabled, it configures the Windows Firewall to block all outbound connections that don't have an explicit "Allow" rule. 
    
- **Real-Time Connection Alerts:** Get instant notifications when a blocked program attempts network access. Choose between interactive pop-ups for immediate action or silent, in-app alerts on the dashboard to review later.
    
- **Simple & Advanced Rule Creation:**
    
    - **Program Rules:** Allow or block applications with a single click.
        
    - **Advanced Rules:** Create detailed rules based on protocol (TCP/UDP/ICMP), local/remote ports, IP addresses, services, and network profiles (Domain, Private, Public).

- **Firewall Auditing & History Log:** The Audit tab serves as an active ledger of all firewall changes on your system. 
    - **Active Interception:** Minimal Firewall tracks exactly how new rules are handled with a dedicated "Intervention" column. 
    - **Smart OS Handling:** Windows "Allow" rules are automatically disabled to prevent unauthorized bypasses, while explicit OS "Block" rules are safely retained (this behavior is customizable in settings).
    - **Visual Ledger:** Rules are intuitively color-coded based on the action taken: Gray for auto-handled Microsoft rules, Green for allowed connections, and Red for blocked rules.
    - **Batch Management:** Select multiple entries to allow, disable, or delete rules in bulk.
    
- **Live Traffic Monitoring:** The "Live Connections" tab displays all active TCP connections on your system in real-time with optimized polling, showing which process is connected to which remote address.
    
- **File-Path Wildcard Rules:** Easily manage applications that update frequently, such as web browsers, by creating rules that apply to executables within a specific folder. These wildcards apply only to executable file paths, not to domain names. Updates to the wildcard list are reflected immediately.

- **Domain Name Filtering:** Block or allow specific, fully qualified hostnames, such as example.com or api.example.com. Since Windows Firewall only understands IP addresses, Minimal Firewall resolves each hostname to its current IP addresses and creates the corresponding Windows Firewall rules. A lightweight, configurable background timer checks for DNS changes and updates the underlying IP rules when necessary. Domain wildcards such as *.example.com are not currently supported; each hostname must be added separately.

- **Rule Import & Export**: Save your entire rule configuration (including advanced and wildcard rules) to a single JSON file. This is perfect for backups or migrating your setup to a new computer. Paths are made portable using environment variables (%LOCALAPPDATA%, etc.) for easy sharing. You can choose to either add imported rules to your existing set or completely replace them.

- **Trust Publishers/Digital Certificates**: Automatically allow applications signed with a trusted digital certificate. You can also manage your own list of trusted publishers to automatically allow any software they create.
    
- **Light & Dark Themes:** A clean, modern user interface that's easy on the eyes, day or night, with DPI scaling support for multi-monitor setups.
    
- **100% Local and Private:** Minimal Firewall contains no telemetry and keeps data on this computer. Portable configuration stays beside the executable; per-user UI data uses `%LocalAppData%\MinimalFirewall`, and shared service policy uses `%ProgramData%\MinimalFirewall`. Actual rules remain in Windows Firewall. Certificate checks can contact certificate authorities when automatic trust is enabled.
    
- **Portable or service-backed:** Run an elevated portable instance, or install the optional SYSTEM service from Settings for per-session UIs and monitoring without an open UI. All rules remain native Windows Firewall rules; no custom driver is installed. See [service installation and recovery](docs/service-session-architecture.md).
    



## Why Use Minimal Firewall?

Minimal Firewall offers a secure and integrated approach by managing the native Windows Firewall, eliminating the need for custom drivers or risky system modifications.

|Feature|Minimal Firewall|TinyWall|SimpleWall|Fort Firewall|
|---|---|---|---|---|
|**Size**|~2MB|~2MB|~1MB|~6MB|
|**Portability**|✅|❌|✅|✅|
|**Requires Core Isolation Off?**|No|No|No|Yes|
|**Connection Alerts**|✅|❌|✅|✅|
|**Advanced Rule Editor**|✅|❌|✅|✅|
|**Domain Name Blocking**|✅|✅|✅|❌| 
|**Firewall Change Auditing**|✅|❌|❌|❌|
|**Open Source**|✅|✅|✅|✅|
|**Avoids low-level filters**|✅|✅|❌|❌|



## Screenshots

These captures show the fork's controls with synthetic demonstration data, not real connection history. Some show individual controls rather than the full application window.

### Applications

Search executables and inspect their rules and reported blocked attempts.

![Applications view in dark theme with demonstration applications](docs/screenshots/issue-176/applications-dark.png)

### Dashboard overview

![Dashboard with the overview summary and demonstration connections](docs/screenshots/fork/dashboard-overview.png)

### Live Connections

![Live Connections with filters and demonstration connections](docs/screenshots/fork/live-connections.png)

### Connection alerts

Create an endpoint rule directly from a blocked-connection alert.

![Connection alert offering a rule for the blocked address and port](docs/screenshots/fork/endpoint-popup.png)

### WSL setup

![Guided setup for missing OpenSnitch prerequisites](docs/screenshots/fork/wsl-setup.png)

### WSL rules

![Rules view containing demonstration Windows and WSL rules](docs/screenshots/fork/wsl-rules.png)




## FAQ

1. **Do I need to keep the app running?**
    
    - Native firewall rules persist after exit. With the service installed, blocked-event handling, wildcard/regexp application, DNS refresh, temporary-rule expiration, and firewall auditing continue without an open UI. Without the service, keep an elevated portable instance running for these background functions. Domain-name rules do not support wildcards.
  
2. **How do I completely uninstall Minimal Firewall?**

    - If installed, uninstall the service from Settings before removing the executable. Uninstalling preserves Windows Firewall rules and policy data. UI preferences live in `%LocalAppData%\MinimalFirewall`; shared service policy lives in `%ProgramData%\MinimalFirewall`. Delete retained data separately when no longer needed. To clean up firewall rules, Settings offers "Delete all Minimal Firewall rules" (app-created rules only) and "Revert Windows Firewall" (the entire firewall configuration).
  
3. **Does this work with other antivirus or security software?**

   - Minimal Firewall manages Windows rules through the official `NetFwTypeLib` COM library and installs no custom Windows kernel driver. The optional Windows service runs monitoring and policy tasks. Optional per-program WSL filtering uses OpenSnitch inside Linux; see its setup requirements above.

4. **Can I filter programs running inside WSL?**

   - Windows Firewall cannot see processes inside a WSL 2 virtual machine, so allowing WSL allows every Linux program. Minimal Firewall can instead act as the user interface for [OpenSnitch](https://github.com/evilsocket/opensnitch) running in each WSL distro. Minimal Firewall does not install OpenSnitch, but guides you through each missing step; see the [setup guide](docs/wsl-opensnitch.md).

     Then enable "Filter WSL programs (OpenSnitch)" in Settings. If a prerequisite is missing, Minimal Firewall says which one. Wildcard rules work too, with folders such as `\\wsl.localhost\Ubuntu\home\me\*`; their protocol, remote port and remote address limits are checked for each connection. While Lockdown Mode is on, a new Linux program that connects out appears in the normal popup and dashboard list, one at a time per distro (see the [limits](docs/wsl-opensnitch.md#limits)); while it is off, programs without a saved Block rule connect without a prompt; Allow and Block save an OpenSnitch rule in `/etc/opensnitchd/rules`. Nothing listens on a Windows port: the bridge talks to Minimal Firewall through `wsl.exe`. While the setting is on, the filtered distros stay running. When Minimal Firewall is closed, OpenSnitch applies its own `DefaultAction` (allow by default). Anyone with root inside the distro can stop OpenSnitch, so this is not a security boundary.

     Every WSL 2 distro can be filtered. They share one network, so each needs its own OpenSnitch limited to its own programs; Minimal Firewall gives the command for it. A distro you choose not to filter connects without a prompt.

## Security by Default

By leveraging the battle-tested Windows Defender Firewall, Minimal Firewall avoids reinventing the wheel. It uses documented Microsoft APIs to ensure stability and security.

- **Optional Service:** Native Windows Firewall rules persist without the application. Install the service for background monitoring and policy tasks without an open UI, or keep an elevated portable instance running.
    
- **No Telemetry:** Domain rules require DNS resolution, and certificate checks can contact certificate authorities when automatic trust is enabled. Search online opens the selected search engine only when clicked.
    
- **Auditing:** Allows you to see if other applications silently add or change rules in the Windows Firewall.
    

### Secure Rule Creation

- Follows Microsoft's [best practices](https://support.microsoft.com/en-us/windows/risks-of-allowing-apps-through-windows-firewall-654559af-3f54-3dcf-349f-71ccd90bcc5c) for firewall management by favoring application-based rules over risky port-based rules.
    
- Rules are program-specific, tied to an executable's path or a UWP app's Package Family Name, preventing malicious programs from impersonating an allowed app on the same port.
    

## Technical Architecture

Minimal Firewall is a **Windows Forms** application written in **C#** on the **.NET 10** platform. It serves as a user-friendly management layer for the native **Windows Firewall with Advanced Security**.

- **Core Interaction:** It uses the `NetFwTypeLib` COM Interop library to interact with the `INetFwPolicy2` interface, which is the standard API for managing Windows Firewall rules and policies.
    
- **Connection Alerting:** It listens for Event ID `5157` ("The Windows Filtering Platform has blocked a connection") in the Windows Security event log. This is a native, efficient way to detect blocked connection attempts without a custom driver.
    
- **Auditing:** It watches the registry key where Windows stores the local firewall rules (`RegNotifyChangeKeyValue`), allowing it to detect when other processes modify the firewall ruleset without polling. It maintains a complete local cache to accurately track rule history and changes.
    
- **Live Traffic:** The live connection monitor uses the `GetExtendedTcpTable` function from `iphlpapi.dll` to retrieve a list of active TCP connections and their associated Process IDs.

- - **Domain Resolution:** For domain-based rules, the application resolves each configured hostname to its current IP addresses. A thread-safe background timer checks for DNS changes at user-defined intervals and translates the results into standard IP-based Windows Firewall rules. Only exact hostnames can be resolved; wildcard domain patterns such as *.example.com are not supported.
    
- **Performance:** The UI utilizes double buffering for smooth data grid rendering and optimized polling for live connections to minimize CPU usage.
    
- **No Drivers:** It does not use any custom kernel drivers, relying entirely on documented Windows APIs for maximum stability and security.


## Special Thanks
For dark theme, Minimal Firewall uses a modified version of [Dark-Mode-Forms](https://github.com/BlueMystical/Dark-Mode-Forms). 
    

## Contributing

Contributions are welcome! Please submit an issue, a discussion, or a pull request. Feel free to drop a question or discussion in the discussions tab. 


## Build Instructions

#### Prerequisites
* Visual Studio Community 2026
  * When installing Visual Studio, make sure you select the ".NET desktop development" workload (which includes Windows Forms).

#### Build with mise (Windows)
Install [mise](https://mise.jdx.dev/) and Visual Studio 2026 or Build Tools with the .NET desktop development workload. From the repository root, run:

```powershell
mise trust
mise install
mise run build
```

This installs the .NET 10 SDK and builds Release/x64. The task finds Visual Studio MSBuild on PATH or through `vswhere`. Full-framework MSBuild is required to generate the Windows Firewall COM reference; `dotnet build` cannot perform that step.

To publish a native Windows ARM64 build, run `mise run publish-arm64`. The single-file executable is written to `artifacts/publish-arm64/MinimalFirewall.exe` and requires the ARM64 .NET 10 Desktop Runtime.

#### Step 1: Clone this repo
* When you open up Visual Studio, click clone the repo if you haven't already.

#### Step 2: Open the .sln
* Open the `.sln`. It should now build correctly. If not, go to the next steps.

_____

#### Step 3: Install Dependencies
* Once the project is open, right-click on the "Solution 'MinimalFirewall'" in the Solution Explorer and select "Restore NuGet Packages".
  * If that doesn't work, go to Tools > NuGet Package Manager > Manage NuGet Packages for Solution.... Install the following two packages:
    * Microsoft.Extensions.Caching.Memory
    * System.Management

#### Step 4: Check the COM Reference
* In Solution Explorer, expand the MinimalFirewall project, then expand Dependencies > COM. You should see NetFwTypeLib. If it has a yellow warning icon, right-click it and select "Remove". Then, right-click on Dependencies and select Add COM Reference....In the list, find and check the box for "NetFwTypeLib". 

#### Step 5: Build
* In Configuration Manager, select x64 or ARM64 and build.




### Thanks to
@shewolf56
@Hanatarou

## License

Minimal Firewall is licensed under the GNU Affero General Public License v3 (AGPL v3). The original project's credits and license remain applicable to this fork. For commercial or proprietary licensing of the original project, contact the upstream author.
