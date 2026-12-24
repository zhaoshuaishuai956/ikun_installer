using System.Diagnostics;
using Microsoft.Win32;

namespace ikun_installer;

internal static class HostTarget
{
    internal static int Major { get; private set; } = 1847;
    internal static bool IsDc => Major == 2612;
    internal static string Label => IsDc ? "DC 2612" : "NX 1847";
    internal static string Key => IsDc ? @"Software\ikun_tools_DC2612" : @"Software\ikun_tools";
    internal static string Prefix => IsDc ? "IKUN_DC2612_" : "IKUN_";
    internal static string Tag => IsDc ? "latest-dc2612" : "latest";
    internal static string Arguments => $"--host {Major}";
    internal static string Payload => $"ikun_installer.Host{Major}.";
    internal static string DefaultDir => IsDc
        ? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), "ikun tools DC2612")
        : @"D:\Program Files\ikun tools";

    internal static void Select(int major)
    {
        if (major is not (1847 or 2612)) throw new ArgumentOutOfRangeException(nameof(major));
        Major = major;
    }

    // Pre-unification DLLs invoke the installed EXE without a host argument.
    internal static int LegacyCaller()
    {
        Select(2612);
        var dc = Path.GetFullPath(AppConfig.InstallDir);
        return string.Equals(Path.TrimEndingDirectorySeparator(dc),
            Path.GetDirectoryName(Environment.ProcessPath), StringComparison.OrdinalIgnoreCase) ? 2612 : 1847;
    }


    internal static bool Matches(string? root)
    {
        if (string.IsNullOrWhiteSpace(root) || !Path.IsPathFullyQualified(root)) return false;
        try
        {
            var exe = Path.Combine(root, "NXBIN", "ugraf.exe");
            return Directory.Exists(Path.Combine(root, "UGII", "menus")) && File.Exists(exe)
                && FileVersionInfo.GetVersionInfo(exe).FileMajorPart == Major;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException or System.ComponentModel.Win32Exception)
        {
            return false;
        }
    }

    internal static IEnumerable<string?> Candidates()
    {
        yield return Environment.GetEnvironmentVariable("UGII_BASE_DIR");
        var ugii = Environment.GetEnvironmentVariable("UGII_ROOT_DIR");
        if (!string.IsNullOrWhiteSpace(ugii))
            yield return Path.GetDirectoryName(Path.TrimEndingDirectorySeparator(ugii));
        foreach (var prefix in new[] { @"SOFTWARE", @"SOFTWARE\WOW6432Node" })
        foreach (var product in new[] { "NX", "DC" })
        {
            string? path = null;
            try
            {
                using var key = Registry.LocalMachine.OpenSubKey($@"{prefix}\Siemens\{product}\{Major}");
                path = key?.GetValue("INSTALLDIR") as string;
            }
            catch (UnauthorizedAccessException) { }
            yield return path;
        }
        foreach (var drive in new[] { "C", "D", "E" })
        foreach (var folder in new[] { Label, Label.Replace(" ", "") })
        {
            yield return $@"{drive}:\Program Files\Siemens\{folder}";
            yield return $@"{drive}:\Siemens\{folder}";
        }
    }
}
