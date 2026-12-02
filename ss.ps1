# Works on Windows PowerShell 5.1 and PowerShell 7+
$IsPS7 = $PSVersionTable.PSVersion.Major -ge 7

# ── Privilege check ───────────────────────────────────────────────────────────
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'This script requires Administrator privileges.' -ForegroundColor Red
    Write-Host 'Please re-run from an elevated PowerShell session.' -ForegroundColor Yellow
    exit 1
}

$ProgressPreference = 'SilentlyContinue'

# ── Required Assemblies & Connection Optimizations ───────────────────────────
Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue
Add-Type -AssemblyName System.IO.Compression -ErrorAction SilentlyContinue
Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue

try {
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]'Tls12, Tls13'
} catch {
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
}
[System.Net.ServicePointManager]::DefaultConnectionLimit = 64
[System.Net.ServicePointManager]::Expect100Continue = $false
[System.Net.ServicePointManager]::UseNagleAlgorithm = $false

# ── ANSI palette ──────────────────────────────────────────────────────────────
$e = [char]27

$Blue        = "${e}[38;2;80;160;255m"
$LtBlue      = "${e}[38;2;120;190;255m"
$DkBlue      = "${e}[38;2;40;100;200m"
$Cyan        = "${e}[38;2;100;220;230m"
$Gold        = "${e}[38;2;255;215;0m"
$Orange      = "${e}[38;2;255;140;0m"
$DkOrange    = "${e}[38;2;200;90;10m"
$Gray        = "${e}[38;2;155;155;155m"

$Green       = "${e}[38;2;80;220;80m"
$Red         = "${e}[91m"

$Reset       = "${e}[0m"
$Bold        = "${e}[1m"

# ── Tool groups ───────────────────────────────────────────────────────────────
$Groups = [ordered]@{
    'Spokwn' = @(
        'https://github.com/spokwn/JournalTrace/releases/latest/download/JournalTrace.exe'
        'https://github.com/spokwn/PathsParser/releases/latest/download/PathsParser.exe'
        'https://github.com/spokwn/BAM-parser/releases/latest/download/BAMParser.exe'
        'https://github.com/spokwn/prefetch-parser/releases/latest/download/PrefetchParser.exe'
        'https://github.com/spokwn/pcasvc-executed/releases/download/v0.8.7/PcaSvcExecuted.exe'
        'https://github.com/spokwn/ActivitiesCache-execution/releases/download/v0.6.5/ActivitiesCacheParser.exe'
        'https://github.com/spokwn/Replaceparser/releases/latest/download/Replaceparser.exe'
        'https://github.com/spokwn/BamDeletedKeys/releases/latest/download/BamDeletedKeys.exe'
        'https://github.com/spokwn/Tool/releases/latest/download/espouken.exe'
        'https://github.com/spokwn/KernelLiveDumpTool/releases/download/v1.1/KernelLiveDumpTool.exe'
    )
    'Orbdiff' = @(
        'https://github.com/Orbdiff/USNJournal_CLI/releases/download/v1.0/Journal_CLI.exe'
        'https://github.com/Orbdiff/Fileless/releases/download/v1.3/fileless.exe'
        'https://github.com/Orbdiff/StringsParser/releases/download/v1.2.1b/stringsparser.1.2.1b.exe'
        'https://github.com/Orbdiff/PrefetchView/releases/download/v1.6.8/pv++.exe'
        'https://github.com/Orbdiff/BAMReveal/releases/download/v1.3.1/BAMReveal.exe'
        'https://github.com/Orbdiff/MFT-HardLink/releases/download/v1.2/HardLink.exe'
        'https://github.com/Orbdiff/AmcacheParser/releases/download/v1.0/AmcacheParser.exe'
        'https://github.com/Orbdiff/UserAssistView/releases/download/v1.0/UserAssistView.exe'
        'https://github.com/Orbdiff/USBDetector/releases/download/v1.1/USBDetector.exe'
        'https://github.com/Orbdiff/PFTrace/releases/download/v1.0.1/PFTrace.exe'
        'https://github.com/Orbdiff/JARParser/releases/download/v1.2/JARParser.exe'
        'https://github.com/Orbdiff/InjGen/releases/download/fork/InjGen.exe'
    )
    'MeowTools/Tonynoh' = @(
        'https://github.com/MeowTonynoh/MeowClientFucker/releases/download/V1.1/MeowClientFucker.exe'
        'https://github.com/MeowTonynoh/MeowResolver/releases/latest/download/MeowResolver.exe'
        'https://github.com/MeowTonynoh/MeowDoomsdayFucker/releases/latest/download/MeowDoomsdayFucker.exe'
        'https://github.com/MeowTonynoh/MeowImportsChecker/releases/download/MeowImportsChecker/MeowImportsChecker.exe'
    )
    'Nirsoft' = @(
        'https://www.nirsoft.net/utils/winprefetchview-x64.zip'
        'https://www.nirsoft.net/utils/lastactivityview.zip'
        'https://www.nirsoft.net/utils/executedprogramslist.zip'
        'https://www.nirsoft.net/utils/userassistview.zip'
        'https://www.nirsoft.net/utils/alternatestreamview-x64.zip'
        'https://www.nirsoft.net/utils/hashmyfiles-x64.zip'
        'https://www.nirsoft.net/utils/jumplistsview.zip'
        'https://www.nirsoft.net/utils/opensavefilesview-x64.zip'
        'https://www.nirsoft.net/utils/usbdeview-x64.zip'
        'https://www.nirsoft.net/utils/turnedontimesview.zip'
        'https://www.nirsoft.net/utils/regscanner-x64.zip'
        'https://www.nirsoft.net/utils/browserdownloadsview-x64.zip'
        'https://www.nirsoft.net/utils/driverview-x64.zip'
        'https://www.nirsoft.net/utils/fileaccesserrorview-x64.zip'
        'https://www.nirsoft.net/utils/previousfilesrecovery-x64.zip'
        'https://www.nirsoft.net/utils/recentfilesview.zip'
        'https://www.nirsoft.net/utils/shellbagsview.zip'
        'https://www.nirsoft.net/utils/taskschedulerview-x64.zip'
        'https://www.nirsoft.net/utils/uninstallview-x64.zip'
        'https://www.nirsoft.net/utils/usbdrivelog.zip'
    )
    'Eric Zimmerman' = @(
        'https://download.ericzimmermanstools.com/net/PECmd.zip'
        'https://download.ericzimmermanstools.com/net/MFTExplorer.zip'
        'https://download.ericzimmermanstools.com/net/JLECmd.zip'
        'https://download.ericzimmermanstools.com/net/SrumECmd.zip'
        'https://download.ericzimmermanstools.com/net/bstrings.zip'
        'https://download.ericzimmermanstools.com/net/RecentFileCacheParser.zip'
        'https://download.ericzimmermanstools.com/net/RegistryExplorer.zip'
        'https://download.ericzimmermanstools.com/net/JumpListExplorer.zip'
        'https://download.ericzimmermanstools.com/net/ShellBagsExplorer.zip'
        'https://download.ericzimmermanstools.com/net/TimelineExplorer.zip'
        'https://download.ericzimmermanstools.com/net/AmcacheParser.zip'
        'https://download.ericzimmermanstools.com/net9/MFTECmd.zip'
        'https://builds.dotnet.microsoft.com/dotnet/Sdk/9.0.308/dotnet-sdk-9.0.308-win-x64.exe'
    )
    'Generic Tools' = @(
        'https://github.com/winsiderss/si-builds/releases/download/4.0.26245.218/systeminformer-build-canary-setup.exe'
        'https://www.voidtools.com/Everything-1.4.1.1029.x64-Setup.exe'
        'https://www.dropbox.com/scl/fi/q428cz9l0uq50bg3azh57/AccessData_FTK_Imager_4.7.1.exe?rlkey=o6w5ot98zb3wpo12n4rlwowhb&st=230sgk3i&dl=1'
        'https://github.com/horsicq/DIE-engine/releases/download/3.10/die_win64_portable_3.10_x64.zip'
        'https://github.com/Yamato-Security/hayabusa/releases/download/v4.1.0/hayabusa-4.1.0-win-x64.zip'
        'https://storage.googleapis.com/mfi-files/free_tools/MagnetRAMCapture/MRCv120.exe'
        'https://github.com/sadreck/Spartacus/releases/download/v2.2.2/Spartacus-v2.2.2-x64.zip'
        'https://github.com/TheCruZ/BootViewer/releases/download/v1.1.1/BootViewer-amd64.exe'
        'https://github.com/deathmarine/Luyten/releases/download/v0.5.4_Rebuilt_with_Latest_depenencies/luyten-0.5.4.exe'
        'https://github.com/zedoonvm1/MarsPixelDumpAnalyzer/releases/download/Dev/MarsPixelDumpAnalyzer.exe'
        'https://github.com/Sorted1/StormSS-Fuser-Finder/releases/download/Main/Storm.Fuser.Finder.zip'
        'https://github.com/piespeas/MSC-Event-Viewer/releases/download/BETA/Event.Viewer.MSC.exe'
    )
    'Vigil' = @(
        'https://github.com/Inkenal/RegistryScanner/releases/latest/download/VigilsRegistryScanner.exe'
        'https://github.com/Inkenal/TaskParser/releases/latest/download/VigilsTaskParser.exe'
    )
    'Detect.ac' = @(
        'https://detect.ac/tool/Autoruns++'
        'https://detect.ac/tool/StringExplorer++'
        'https://detect.ac/tool/WinPrefetchView++'
        'https://detect.ac/tool/SRUMExplorer++'
        'https://detect.ac/tool/PowerShellParser++'
        'https://detect.ac/tool/MFTExplorer++'
        'https://detect.ac/tool/JournalTrace++'
        'https://detect.ac/tool/CrashedFileViewer++'
        'https://detect.ac/tool/BamParser++'
        'https://detect.ac/tool/AmcacheParser++'
        'https://detect.ac/tool/BrowserDownloadsView++'
        'https://detect.ac/tool/Collector++'
        'https://detect.ac/tool/ToolsDownloader++'
    )
}

# ── Helpers ───────────────────────────────────────────────────────────────────
function Get-NextSSFolder {
    $i = 1
    while (Test-Path "C:\ss$i") { $i++ }
    return "C:\ss$i"
}

# Read a line from the actual console, not the $input pipeline. Launching the
# script via `irm ... | iex` leaves PowerShell's stdin closed, which makes
# Read-Host return "" immediately instead of waiting for the user. Opening
# CONIN$ with the Win32 API bypasses any stdin redirection.
if (-not ('SsTools.ConsoleIO' -as [type])) {
    Add-Type -Namespace SsTools -Name ConsoleIO -MemberDefinition @'
        [System.Runtime.InteropServices.DllImport("kernel32.dll", SetLastError=true, CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
        static extern System.IntPtr CreateFileW(string lpFileName, uint dwDesiredAccess,
            uint dwShareMode, System.IntPtr lpSecurityAttributes, uint dwCreationDisposition,
            uint dwFlagsAndAttributes, System.IntPtr hTemplateFile);

        [System.Runtime.InteropServices.DllImport("kernel32.dll", SetLastError=true, CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
        static extern bool ReadConsoleW(System.IntPtr hConsoleInput, System.Text.StringBuilder lpBuffer,
            uint nNumberOfCharsToRead, out uint lpNumberOfCharsRead, System.IntPtr pInputControl);

        [System.Runtime.InteropServices.DllImport("kernel32.dll", SetLastError=true)]
        static extern bool CloseHandle(System.IntPtr hObject);

        public static string ReadLine()
        {
            System.IntPtr h = CreateFileW("CONIN$", 0xC0000000, 3, System.IntPtr.Zero, 3, 0, System.IntPtr.Zero);
            if (h == new System.IntPtr(-1)) return null;
            try
            {
                System.Text.StringBuilder sb = new System.Text.StringBuilder(1024);
                uint read;
                if (!ReadConsoleW(h, sb, 1024, out read, System.IntPtr.Zero)) return null;
                string s = sb.ToString(0, (int)read);
                return s.TrimEnd('\r', '\n');
            }
            finally { CloseHandle(h); }
        }
'@
}

function Read-ConsoleLine {
    param([string]$Prompt)
    # When stdin is a real TTY, Read-Host works fine and draws its own prompt.
    # Only reach for CONIN$ when stdin is redirected (the irm|iex case), so we
    # don't end up printing the prompt twice.
    if (-not [Console]::IsInputRedirected) {
        return (Read-Host $Prompt)
    }
    Write-Host -NoNewline "${Prompt}: "
    try {
        $line = [SsTools.ConsoleIO]::ReadLine()
        if ($null -ne $line) { return $line }
    } catch {}
    return ''
}

# ── Native download engine ────────────────────────────────────────────────────
$FastDlSource = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

public static class FastDl
{
    public sealed class Result { public string Url; public string Name; public bool Ok; }

    const long SegMin = 8L * 1024 * 1024;
    const int  Segs   = 4;

    public static Task<Result> Run(HttpClient c, string url, string dir, int buf)
    {
        return Task.Run(() => Do(c, url, dir, buf));
    }

    static string Clean(string n)
    {
        foreach (char ch in Path.GetInvalidFileNameChars()) n = n.Replace(ch, '_');
        return n;
    }

    static string NameFromUrl(string url, HttpResponseMessage r)
    {
        if (r != null)
        {
            var cd = r.Content.Headers.ContentDisposition;
            if (cd != null && !string.IsNullOrWhiteSpace(cd.FileName)) return Clean(cd.FileName.Trim('"'));
            var uri = r.RequestMessage != null ? r.RequestMessage.RequestUri : null;
            if (uri != null)
            {
                string n = Uri.UnescapeDataString(Path.GetFileName(uri.AbsolutePath));
                if (!string.IsNullOrWhiteSpace(n) && Path.HasExtension(n)) return Clean(n);
            }
        }
        if (Regex.IsMatch(url, @"/ToolsDownloader\+\+$")) return "ToolsDownloader++.exe";
        if (Regex.IsMatch(url, @"/[A-Za-z0-9_\-]+\+\+$"))
        {
            string tail = Regex.Match(url, @"/([A-Za-z0-9_\-]+\+\+)$").Groups[1].Value;
            if (!string.IsNullOrEmpty(tail)) return Clean(tail + ".exe");
        }
        return Clean(Uri.UnescapeDataString(Path.GetFileName(new Uri(url).AbsolutePath)));
    }

    static async Task<Result> Do(HttpClient c, string url, string dir, int buf)
    {
        string name;
        try { name = NameFromUrl(url, null); } catch { name = url; }
        if (string.IsNullOrWhiteSpace(name)) return new Result { Url = url, Name = url, Ok = false };

        for (int attempt = 1; attempt <= 3; attempt++)
        {
            string dest = null;
            string extractDir = null;
            bool isZip = false;
            try
            {
                using (var resp = await c.GetAsync(url, HttpCompletionOption.ResponseHeadersRead).ConfigureAwait(false))
                {
                    resp.EnsureSuccessStatusCode();

                    string better = NameFromUrl(url, resp);
                    if (!string.IsNullOrWhiteSpace(better)) name = better;

                    isZip = name.EndsWith(".zip", StringComparison.OrdinalIgnoreCase);
                    string baseName = Path.GetFileNameWithoutExtension(name);
                    string ext = Path.GetExtension(name);
                    long len = resp.Content.Headers.ContentLength.HasValue ? resp.Content.Headers.ContentLength.Value : -1;

                    bool ranges = false;
                    foreach (string u in resp.Headers.AcceptRanges)
                        if (string.Equals(u, "bytes", StringComparison.OrdinalIgnoreCase)) ranges = true;
                    bool seg = attempt == 1 && ranges && len >= SegMin && resp.Content.Headers.ContentEncoding.Count == 0;

                    FileStream fs = null;
                    for (int n = 1; fs == null; n++)
                    {
                        if (n > 1000) throw new IOException("cannot allocate file name");
                        string suf = n == 1 ? "" : "_" + n;
                        string cand = Path.Combine(dir, baseName + suf + ext);
                        string cdir = Path.Combine(dir, baseName + suf);
                        if (isZip && Directory.Exists(cdir)) continue;
                        try
                        {
                            fs = new FileStream(cand, FileMode.CreateNew, FileAccess.Write, FileShare.ReadWrite,
                                                4096, FileOptions.Asynchronous | FileOptions.SequentialScan);
                            dest = cand;
                            extractDir = cdir;
                        }
                        catch (IOException)
                        {
                            if (!File.Exists(cand)) throw;
                        }
                    }

                    using (fs)
                    {
                        if (len > 0) fs.SetLength(len);
                        if (seg)
                        {
                            resp.Dispose();
                            await Segmented(c, url, dest, len, buf).ConfigureAwait(false);
                        }
                        else
                        {
                            using (var ns = await resp.Content.ReadAsStreamAsync().ConfigureAwait(false))
                                await ns.CopyToAsync(fs, buf).ConfigureAwait(false);
                            if (len > 0 && fs.Length != fs.Position) fs.SetLength(fs.Position);
                        }
                    }
                }

                if (isZip)
                {
                    string z = dest, d = extractDir;
                    await Task.Run(() => Extract(z, d)).ConfigureAwait(false);
                    File.Delete(dest);
                    dest = null;
                }
                return new Result { Url = url, Name = name, Ok = true };
            }
            catch
            {
                try { if (dest != null && File.Exists(dest)) File.Delete(dest); } catch { }
                try { if (isZip && extractDir != null && Directory.Exists(extractDir)) Directory.Delete(extractDir, true); } catch { }
            }
            if (attempt < 3) await Task.Delay(400 * attempt).ConfigureAwait(false);
        }
        return new Result { Url = url, Name = name, Ok = false };
    }

    static async Task Segmented(HttpClient c, string url, string path, long len, int buf)
    {
        long chunk = (len + Segs - 1) / Segs;
        var tasks = new List<Task<long>>();
        for (int i = 0; i < Segs; i++)
        {
            long from = i * chunk;
            long to = Math.Min(len, from + chunk) - 1;
            if (from > to) break;
            tasks.Add(Seg(c, url, path, from, to, buf));
        }
        long total = 0;
        foreach (long t in await Task.WhenAll(tasks).ConfigureAwait(false)) total += t;
        if (total != len) throw new IOException("size mismatch");
    }

    static async Task<long> Seg(HttpClient c, string url, string path, long from, long to, int buf)
    {
        using (var req = new HttpRequestMessage(HttpMethod.Get, url))
        {
            req.Headers.Range = new RangeHeaderValue(from, to);
            using (var r = await c.SendAsync(req, HttpCompletionOption.ResponseHeadersRead).ConfigureAwait(false))
            {
                if (r.StatusCode != HttpStatusCode.PartialContent) throw new IOException("range not honoured");
                using (var s = await r.Content.ReadAsStreamAsync().ConfigureAwait(false))
                using (var o = new FileStream(path, FileMode.Open, FileAccess.Write, FileShare.ReadWrite,
                                              4096, FileOptions.Asynchronous))
                {
                    o.Seek(from, SeekOrigin.Begin);
                    var b = new byte[buf];
                    long pos = from;
                    int n;
                    while ((n = await s.ReadAsync(b, 0, b.Length).ConfigureAwait(false)) > 0)
                    {
                        await o.WriteAsync(b, 0, n).ConfigureAwait(false);
                        pos += n;
                    }
                    return pos - from;
                }
            }
        }
    }

    static void Extract(string zip, string dir)
    {
        try { ZipFile.ExtractToDirectory(zip, dir); return; } catch { }

        if (Directory.Exists(dir)) Directory.Delete(dir, true);
        Directory.CreateDirectory(dir);
        string root = Path.GetFullPath(dir + Path.DirectorySeparatorChar);
        using (var a = ZipFile.OpenRead(zip))
        {
            foreach (var e in a.Entries)
            {
                string p = Path.GetFullPath(Path.Combine(dir, e.FullName));
                if (!p.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue;
                if (e.FullName.EndsWith("/") || e.FullName.EndsWith("\\")) { Directory.CreateDirectory(p); continue; }
                Directory.CreateDirectory(Path.GetDirectoryName(p));
                e.ExtractToFile(p, true);
            }
        }
    }
}
'@

if ($IsPS7) {
    $refs = @(
        'System.Net.Http', 'System.Net.Primitives', 'System.IO.Compression', 'System.IO.Compression.ZipFile',
        'System.Collections', 'System.Text.RegularExpressions', 'System.Threading.Tasks', 'System.Memory',
        'System.Runtime', 'System.Runtime.InteropServices', 'Microsoft.Win32.Primitives', 'System.Linq'
    )
} else {
    $refs = @('System.Net.Http', 'System.IO.Compression', 'System.IO.Compression.FileSystem')
}

try {
    Add-Type -TypeDefinition $FastDlSource -ReferencedAssemblies $refs -ErrorAction Stop
} catch {
    Write-Host "  Failed to compile download engine: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# ── Shared HTTP client ───────────────────────────────────────────────────────
if ($IsPS7) {
    $HttpHandler = [System.Net.Http.SocketsHttpHandler]::new()
    $HttpHandler.PooledConnectionLifetime       = [TimeSpan]::FromMinutes(5)
    $HttpHandler.EnableMultipleHttp2Connections = $true
    $HttpHandler.AutomaticDecompression         = [System.Net.DecompressionMethods]'GZip, Deflate, Brotli'
    $HttpHandler.ConnectTimeout                 = [TimeSpan]::FromSeconds(15)
    $HttpHandler.InitialHttp2StreamWindowSize   = 16MB
    $HttpHandler.MaxConnectionsPerServer        = 64
} else {
    $HttpHandler = New-Object System.Net.Http.HttpClientHandler
    $HttpHandler.AutomaticDecompression = [System.Net.DecompressionMethods]'GZip, Deflate'
    $HttpHandler.AllowAutoRedirect      = $true
}

$HttpClient = New-Object System.Net.Http.HttpClient($HttpHandler)
$HttpClient.Timeout = [TimeSpan]::FromMinutes(10)
if ($IsPS7) {
    $HttpClient.DefaultRequestVersion = [Version]'2.0'
    $HttpClient.DefaultVersionPolicy  = [System.Net.Http.HttpVersionPolicy]::RequestVersionOrLower
}
$HttpClient.DefaultRequestHeaders.UserAgent.ParseAdd('ssTools-Downloader/2.0')

$BufferSize = 1048576

# Pre-warm DNS + TCP + TLS
$warmHosts = @($Groups.Values | ForEach-Object { $_ } | ForEach-Object { ([System.Uri]$_).GetLeftPart('Authority') }) +
             'https://objects.githubusercontent.com', 'https://release-assets.githubusercontent.com' | Select-Object -Unique
foreach ($h in $warmHosts) {
    try {
        $req = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Head, $h)
        [void]$HttpClient.SendAsync($req, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead)
    } catch {}
}

# ── Group downloader ─────────────────────────────────────────────────────────
function Invoke-GroupDownload {
    param(
        [string[]]$Urls,
        [string]$GroupFolder,
        [System.Collections.Generic.List[string]]$FailedList
    )

    $tasks = New-Object 'System.Collections.Generic.List[System.Threading.Tasks.Task]'
    $urlOf = @{}
    foreach ($u in $Urls) {
        $t = [FastDl]::Run($HttpClient, $u, $GroupFolder, $BufferSize)
        $urlOf[$t.Id] = $u
        $tasks.Add($t)
    }

    while ($tasks.Count -gt 0) {
        $i = [System.Threading.Tasks.Task]::WaitAny($tasks.ToArray())
        $t = $tasks[$i]
        $tasks.RemoveAt($i)
        $url = $urlOf[$t.Id]
        $r = $null
        try { $r = $t.Result } catch {}
        if ($r -and $r.Ok) {
            Write-Host "    ${DkBlue}↓ ${Blue}$($r.Name)${Reset} ${Green}✓${Reset}"
        } else {
            $name = if ($r) { $r.Name } else { $url }
            Write-Host "    ${DkBlue}↓ ${Blue}$name${Reset} ${Red}✗${Reset}"
            $FailedList.Add($url)
        }
    }
}

function Show-Banner {
    Clear-Host
    Write-Host ""
    Write-Host "${Blue}${Bold}   ███████╗███████╗    ████████╗ ██████╗  ██████╗ ██╗     ███████╗${Reset}"
    Write-Host "${Blue}${Bold}   ██╔════╝██╔════╝    ╚══██╔══╝██╔═══██╗██╔═══██╗██║     ██╔════╝${Reset}"
    Write-Host "${LtBlue}${Bold}   ███████╗███████╗       ██║   ██║   ██║██║   ██║██║     ███████╗${Reset}"
    Write-Host "${LtBlue}${Bold}   ╚════██║╚════██║       ██║   ██║   ██║██║   ██║██║     ╚════██║${Reset}"
    Write-Host "${DkBlue}${Bold}   ███████║███████║       ██║   ╚██████╔╝╚██████╔╝███████╗███████║${Reset}"
    Write-Host "${DkBlue}${Bold}   ╚══════╝╚══════╝       ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚══════╝${Reset}"
    Write-Host ""
    Write-Host "${Gray}                  SS Tool-Downloader  •  Made By Vain${Reset}"
    Write-Host "${Gray}                     @dramatic1987 on dc for errors${Reset}"
    Write-Host "${DkBlue}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${Reset}"
    Write-Host ""
}

# ── Recorder killer ───────────────────────────────────────────────────────────
# Only target known standalone recorders by name. Never touch GPU driver host
# processes (nvcontainer, NVDisplay.Container, radeonsoftware, ...) — killing
# them crashes the display driver and black-screens the machine. Never scan
# module lists either — DWM and other critical system processes legitimately
# load Windows.Graphics.Capture.dll / nvencodeapi, and force-killing DWM kills
# the desktop.
$forbiddenProcesses = @(
    "obs","obs32","obs64","obs-browser-page",
    "streamlabs","streamlabs obs",
    "camtasia","camtasiastudio",
    "bandicam",
    "xsplit","xsplit.core","xsplit.broadcaster",
    "fraps","action","dxtory","sharex","screenrec","flashback","bdcam",
    "gamebar","xboxgamebar","gamebarpresencewriter","broadcastdvr","broadcastdvrserver"
)

foreach ($procName in $forbiddenProcesses) {
    Get-Process -Name $procName -ErrorAction SilentlyContinue |
        Stop-Process -Force -ErrorAction SilentlyContinue
}

# ── Main ──────────────────────────────────────────────────────────────────────
Show-Banner

$ssFolder   = Get-NextSSFolder
$totalTools = ($Groups.Values | ForEach-Object { $_.Count } | Measure-Object -Sum).Sum

Write-Host "  ${Blue}Output folder  ${LtBlue}$ssFolder${Reset}"
Write-Host "  ${Blue}Total tools    ${LtBlue}$totalTools${Reset} ${Gray}across $($Groups.Count) groups${Reset}"
Write-Host ""

# ── Download mode prompt ──────────────────────────────────────────────────────
Write-Host "  ${LtBlue}Download mode:${Reset}"
Write-Host ""
Write-Host "    ${DkBlue}[A]${Blue}  All tools ${Gray}($totalTools files)${Reset}"
Write-Host "    ${DkBlue}[B]${Blue}  Choose specific groups${Reset}"
Write-Host ""
$mode = (Read-ConsoleLine "  >").Trim().ToUpper()

[string[]]$selectedNames = @()

if ($mode -eq 'A' -or $mode -eq '1') {
    $selectedNames = @($Groups.Keys)
} elseif ($mode -eq 'B' -or $mode -eq '2') {
    Write-Host ""
    $groupKeys = @($Groups.Keys)
    Write-Host "  ${LtBlue}Available groups:${Reset}"
    Write-Host ""
    for ($i = 0; $i -lt $groupKeys.Count; $i++) {
        $cnt = $Groups[$groupKeys[$i]].Count
        Write-Host "    ${DkBlue}[$($i + 1)]${Blue} $($groupKeys[$i]) ${Gray}($cnt tools)${Reset}"
    }
    Write-Host ""
    Write-Host "  ${LtBlue}Enter group numbers separated by commas ${Gray}(e.g. 1,3,5)${LtBlue}:${Reset}"
    $raw = (Read-ConsoleLine "  >").Trim()

    foreach ($part in ($raw -split ',')) {
        $part = $part.Trim()
        if ($part -match '^\d+$') {
            $idx = [int]$part - 1
            if ($idx -ge 0 -and $idx -lt $groupKeys.Count) {
                $selectedNames += $groupKeys[$idx]
            }
        }
    }

    if ($selectedNames.Count -eq 0) {
        Write-Host ""
        Write-Host "  ${Red}No valid groups selected. Exiting.${Reset}"
        exit 0
    }
} else {
    Write-Host ""
    Write-Host "  ${Red}Invalid choice. Exiting.${Reset}"
    exit 0
}

# ── Confirmation ──────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "  ${LtBlue}Selected groups:${Reset}"
Write-Host ""
$totalSelected = 0
foreach ($name in $selectedNames) {
    $cnt = $Groups[$name].Count
    $totalSelected += $cnt
    Write-Host "    ${Blue}• $name ${Gray}($cnt tools)${Reset}"
}
Write-Host ""
Write-Host "  ${LtBlue}Files to download: ${Blue}$totalSelected${Reset}"
Write-Host ""
$confirm = (Read-ConsoleLine "  ${LtBlue}Proceed? [Y/N]  >${Reset}").Trim().ToUpper()
if ($confirm -ne 'Y') {
    Write-Host ""
    Write-Host "  ${Red}Aborted.${Reset}"
    exit 0
}

# ── Setup output folder + AV exclusion ───────────────────────────────────────
Write-Host ""
Write-Host "  ${Blue}Creating ${LtBlue}$ssFolder${Blue}...${Reset}" -NoNewline
$null = New-Item -ItemType Directory -Path $ssFolder -Force
Write-Host " ${Green}✓${Reset}"

Write-Host "  ${Blue}Adding Windows Defender exclusion...${Reset}" -NoNewline
if (-not (Get-Command -Name 'Add-MpPreference' -ErrorAction SilentlyContinue)) {
    Write-Host " ${Gray}skipped (Defender not present)${Reset}"
} else {
    try {
        Add-MpPreference -ExclusionPath $ssFolder -ErrorAction Stop
        Write-Host " ${Green}✓${Reset}"
    } catch {
        Write-Host " ${Red}✗ (non-fatal — $_)${Reset}"
    }
}

# ── Download ──────────────────────────────────────────────────────────────────
$failed = New-Object 'System.Collections.Generic.List[string]'

foreach ($groupName in $selectedNames) {
    $urls     = $Groups[$groupName]
    $groupDir = Join-Path $ssFolder $groupName
    $null = New-Item -ItemType Directory -Path $groupDir -Force

    Write-Host ""
    Write-Host "  ${LtBlue}━━━ $groupName ${Gray}($($urls.Count) tools)${Reset}"
    Write-Host ""

    Invoke-GroupDownload -Urls $urls -GroupFolder $groupDir -FailedList $failed
}

$HttpClient.Dispose()
$HttpHandler.Dispose()

# ── Rename detect.ac tools that arrived without .exe extension ───────────────
$noExtTools = Get-ChildItem -Path $ssFolder -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.BaseName -match '\+\+$' -and $_.Extension -eq '' }

foreach ($tool in $noExtTools) {
    $newName = $tool.Name + '.exe'
    try {
        Rename-Item -LiteralPath $tool.FullName -NewName $newName -Force -ErrorAction Stop
        Write-Host "  ${Green}✓ Renamed $($tool.Name) -> $newName${Reset}"
    } catch {
        Write-Host "  ${Red}✗ Failed to rename $($tool.Name): $($_.Exception.Message)${Reset}"
    }
}

# ── Summary ───────────────────────────────────────────────────────────────────
$succeeded = $totalSelected - $failed.Count

Write-Host ""
Write-Host "  ${DkBlue}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${Reset}"
Write-Host "  ${Green}✓ Downloaded : $succeeded / $totalSelected${Reset}"

if ($failed.Count -gt 0) {
    Write-Host "  ${Red}✗ Failed     : $($failed.Count)${Reset}"
    Write-Host ""
    Write-Host "  ${Red}Failed URLs:${Reset}"

    foreach ($f in $failed) {
        Write-Host "    ${Gray}$f${Reset}"
    }
}

Write-Host ""
Write-Host "  ${Blue}Tools saved to ${LtBlue}$ssFolder${Reset}"
Write-Host "  ${DkBlue}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${Reset}"
Write-Host ""
