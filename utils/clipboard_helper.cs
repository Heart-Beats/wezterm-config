// clipboard_helper.exe — 剪贴板探测助手（Windows）
//
// 由 config/bindings.lua 的 smart_paste 调用，一次性判断剪贴板类型并输出：
//   FILES:<路径1>\n<路径2>...  资源管理器复制的文件/文件夹
//   IMAGE:<路径>               截图等位图，已存为 PNG
//   TEXT                       其他情况，交由 wezterm 走标准粘贴
//
// 输出固定为 UTF-8：PowerShell 重定向时会退回 OEM 代码页(GBK)，
// 导致含中文的路径变成非法 UTF-8，wezterm 的 SendString 会直接报错。
//
// 编译（无需安装任何工具，用系统自带的 .NET Framework 编译器）：
//   utils/build_clipboard_helper.cmd

using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Text;
using System.Windows.Forms;

internal static class ClipboardHelper
{
    // 仅保留最新的一张图片，历史缓存在每次保存前清理
    private const string ImageDirName = "temp_images";
    private const string ImagePrefix = "clipboard_";

    [STAThread]
    private static int Main(string[] args)
    {
        string output;

        try
        {
            string files = TryGetFiles();
            if (files != null)
            {
                output = "FILES:" + files;
            }
            else
            {
                string image = TryGetImage(ResolveConfigDir(args));
                output = image != null ? "IMAGE:" + image : "TEXT";
            }
        }
        catch (Exception)
        {
            // 探测失败不应阻断粘贴，回退到标准文本粘贴
            output = "TEXT";
        }

        WriteUtf8(output);
        return 0;
    }

    /// <summary>
    /// 直接向 stdout 写 UTF-8 字节。不走 Console.Write：stdout 被重定向时
    /// 控制台编码会退回 OEM 代码页(GBK)，含中文的路径会变成非法 UTF-8，
    /// 导致 wezterm 的 SendString 报错而粘贴不出任何内容。
    /// </summary>
    private static void WriteUtf8(string text)
    {
        byte[] bytes = new UTF8Encoding(false).GetBytes(text);
        using (Stream stdout = Console.OpenStandardOutput())
        {
            stdout.Write(bytes, 0, bytes.Length);
            stdout.Flush();
        }
    }

    /// <summary>资源管理器复制的文件，多个路径以 \n 分隔。没有则返回 null。</summary>
    private static string TryGetFiles()
    {
        if (!Clipboard.ContainsFileDropList())
        {
            return null;
        }

        var list = Clipboard.GetFileDropList();
        if (list == null || list.Count == 0)
        {
            return null;
        }

        var paths = new List<string>(list.Count);
        foreach (string path in list)
        {
            if (!string.IsNullOrEmpty(path))
            {
                paths.Add(path);
            }
        }

        return paths.Count == 0 ? null : string.Join("\n", paths.ToArray());
    }

    /// <summary>把剪贴板位图存成 PNG 并返回绝对路径。没有图片则返回 null。</summary>
    private static string TryGetImage(string configDir)
    {
        if (!Clipboard.ContainsImage())
        {
            return null;
        }

        using (Image image = Clipboard.GetImage())
        {
            if (image == null)
            {
                return null;
            }

            string dir = Path.Combine(configDir, ImageDirName);
            Directory.CreateDirectory(dir);
            PurgeOldImages(dir);

            // 时间戳保证文件名唯一，避免旧图仍被占用时写入失败
            string name = ImagePrefix + DateTime.Now.ToString("yyyyMMdd_HHmmss_fff") + ".png";
            string target = Path.Combine(dir, name);
            image.Save(target, ImageFormat.Png);
            return target;
        }
    }

    /// <summary>清理历史缓存图片，失败（例如文件被占用）时静默跳过。</summary>
    private static void PurgeOldImages(string dir)
    {
        foreach (string old in Directory.GetFiles(dir, ImagePrefix + "*.png"))
        {
            try
            {
                File.Delete(old);
            }
            catch (IOException)
            {
            }
            catch (UnauthorizedAccessException)
            {
            }
        }
    }

    /// <summary>
    /// 图片的存放位置。优先用 bindings.lua 传入的 wezterm.config_dir，
    /// 未传入时退回到 exe 所在目录的上一级（即仓库根目录）。
    /// </summary>
    private static string ResolveConfigDir(string[] args)
    {
        if (args.Length > 0 && !string.IsNullOrEmpty(args[0]))
        {
            return args[0];
        }

        string exeDir = Path.GetDirectoryName(Application.ExecutablePath);
        return Path.GetFullPath(Path.Combine(exeDir, ".."));
    }
}
