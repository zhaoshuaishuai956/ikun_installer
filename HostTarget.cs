using System.Diagnostics;
using Microsoft.Win32;

namespace ikun_installer;

internal static class HostTarget
{
#if IKUN_DC2612
    internal const int Major = 2612;
    internal const string Label = "DC 2612";
    internal const string Key = @"Software\ikun_tools_DC2612";
    internal const string Prefix = "IKUN_DC2612_";
    internal const string Tag = "latest-dc2612";
    internal static string DefaultDir => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), "ikun tools DC2612");
#else
    internal const int Major = 1847;
    internal const string Label = "NX 1847";
    internal const string Key = @"Software\ikun_tools";
    internal const string Prefix = "IKUN_";
    internal const string Tag = "latest";
    internal static string DefaultDir => @"D:\Program Files\ikun tools";
#endif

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
