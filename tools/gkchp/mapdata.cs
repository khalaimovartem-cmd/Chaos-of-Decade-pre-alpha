using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;

public static class MapData
{
    public static int W, H;
    public static int[] ProvAt;                 // province id per pixel
    public static Dictionary<int, int> StateOfProv = new Dictionary<int, int>();
    public static Dictionary<int, string> OwnerOfState = new Dictionary<int, string>();
    public static Dictionary<int, string> NameOfState = new Dictionary<int, string>();

    public static void Load(string bmpPath, string defPath, string statesDir)
    {
        var colorToProv = new Dictionary<int, int>();
        foreach (var line in File.ReadAllLines(defPath))
        {
            var p = line.Split(';');
            int id, r, g, b;
            if (p.Length < 4 || !int.TryParse(p[0], out id) || !int.TryParse(p[1], out r) || !int.TryParse(p[2], out g) || !int.TryParse(p[3], out b)) continue;
            colorToProv[(r << 16) | (g << 8) | b] = id;
        }
        foreach (var f in Directory.GetFiles(statesDir, "*.txt"))
        {
            var t = File.ReadAllText(f);
            var mId = Regex.Match(t, @"\bid\s*=\s*(\d+)");
            if (!mId.Success) continue;
            int sid = int.Parse(mId.Groups[1].Value);
            var mOwner = Regex.Match(t, @"\bowner\s*=\s*(\w+)");
            if (mOwner.Success) OwnerOfState[sid] = mOwner.Groups[1].Value;
            var mProv = Regex.Match(t, @"provinces\s*=\s*\{([^}]*)\}");
            if (mProv.Success)
                foreach (var tok in mProv.Groups[1].Value.Split(new[] { ' ', '\t', '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries))
                { int pid; if (int.TryParse(tok, out pid)) StateOfProv[pid] = sid; }
            NameOfState[sid] = Path.GetFileNameWithoutExtension(f);
        }
        using (var bmp = new Bitmap(bmpPath))
        {
            W = bmp.Width; H = bmp.Height;
            var data = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
            var row = new byte[data.Stride];
            ProvAt = new int[W * H];
            for (int y = 0; y < H; y++)
            {
                Marshal.Copy(IntPtr.Add(data.Scan0, y * data.Stride), row, 0, data.Stride);
                for (int x = 0; x < W; x++)
                {
                    int key = (row[x * 3 + 2] << 16) | (row[x * 3 + 1] << 8) | row[x * 3];
                    int pid; ProvAt[y * W + x] = colorToProv.TryGetValue(key, out pid) ? pid : 0;
                }
            }
            bmp.UnlockBits(data);
        }
    }

    public static int StateAt(int x, int y)
    {
        int p = ProvAt[y * W + x]; int s;
        return (p != 0 && StateOfProv.TryGetValue(p, out s)) ? s : 0;
    }

    // Per-state pixel statistics for the given owners.
    public static string Survey(string owners)
    {
        var set = new HashSet<string>(owners.Split(','));
        var sum = new Dictionary<int, long[]>();
        for (int y = 0; y < H; y++)
            for (int x = 0; x < W; x++)
            {
                int s = StateAt(x, y); string o;
                if (s == 0 || !OwnerOfState.TryGetValue(s, out o) || !set.Contains(o)) continue;
                long[] a;
                if (!sum.TryGetValue(s, out a)) { a = new long[] { 0, 0, 0, int.MaxValue, 0, int.MaxValue, 0 }; sum[s] = a; }
                a[0]++; a[1] += x; a[2] += y;
                a[3] = Math.Min(a[3], x); a[4] = Math.Max(a[4], x); a[5] = Math.Min(a[5], y); a[6] = Math.Max(a[6], y);
            }
        var sb = new System.Text.StringBuilder();
        foreach (var kv in sum.OrderBy(k => k.Value[1] / k.Value[0]))
        {
            var a = kv.Value;
            sb.AppendLine(string.Format("{0}\t{1}\t{2}\t{3}\t{4}\tx{5}-{6}\ty{7}-{8}\t{9}", kv.Key, OwnerOfState[kv.Key], a[1] / a[0], a[2] / a[0], a[0], a[3], a[4], a[5], a[6], NameOfState[kv.Key]));
        }
        return sb.ToString();
    }
}
