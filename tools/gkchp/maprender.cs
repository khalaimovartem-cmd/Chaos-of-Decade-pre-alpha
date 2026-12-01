using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

// Renders the RSFSR macroregion map for the Russian opposition GUI from the game's
// own province bitmap, so the shapes follow the real map of the mod.
public static class MapRender
{
    public static int OutW, OutH, X0, X1, Y0, Y1, Wrap;
    public static byte[] Major;          // majority region per output pixel (0 = none)
    public static float[,] Cov;          // coverage [region, pixel]
    public static byte[] Sea;            // 1 sea, 2 foreign land, 0 RSFSR
    public static int[] BX0 = new int[9], BX1 = new int[9], BY0 = new int[9], BY1 = new int[9];
    public static double[] CX = new double[9], CY = new double[9];

    public static void Build(Dictionary<int, int> regionOfState, HashSet<int> seaProvinces, int outW, int outH, int wrapBelow)
    {
        OutW = outW; OutH = outH; Wrap = wrapBelow;
        int W = MapData.W, H = MapData.H;
        // Bounds of the RSFSR, with the Chukotka tip past the date line moved east.
        X0 = int.MaxValue; X1 = int.MinValue; Y0 = int.MaxValue; Y1 = int.MinValue;
        for (int y = 0; y < H; y++)
            for (int x = 0; x < W; x++)
            {
                int s = MapData.StateAt(x, y);
                if (s == 0 || !regionOfState.ContainsKey(s)) continue;
                int ux = x < wrapBelow ? x + W : x;
                X0 = Math.Min(X0, ux); X1 = Math.Max(X1, ux); Y0 = Math.Min(Y0, y); Y1 = Math.Max(Y1, y);
            }
        X0 -= 6; X1 += 6; Y1 += 6; if (Y0 > 0) Y0 = Math.Max(0, Y0 - 6);
        int sw = X1 - X0 + 1, sh = Y1 - Y0 + 1;
        Major = new byte[OutW * OutH];
        Cov = new float[9, OutW * OutH];
        Sea = new byte[OutW * OutH];
        var cnt = new int[9];
        for (int r = 0; r < 9; r++) { BX0[r] = int.MaxValue; BY0[r] = int.MaxValue; BX1[r] = -1; BY1[r] = -1; }
        var sumX = new double[9]; var sumY = new double[9]; var n = new double[9];
        for (int ty = 0; ty < OutH; ty++)
            for (int tx = 0; tx < OutW; tx++)
            {
                int sx0 = X0 + (int)((long)tx * sw / OutW), sx1 = X0 + (int)((long)(tx + 1) * sw / OutW);
                int sy0 = Y0 + (int)((long)ty * sh / OutH), sy1 = Y0 + (int)((long)(ty + 1) * sh / OutH);
                Array.Clear(cnt, 0, 9); int total = 0, sea = 0, foreign = 0;
                for (int sy = sy0; sy < Math.Max(sy1, sy0 + 1); sy++)
                    for (int sx = sx0; sx < Math.Max(sx1, sx0 + 1); sx++)
                    {
                        int x = sx >= W ? sx - W : sx; if (sy >= H) continue;
                        total++;
                        int p = MapData.ProvAt[sy * W + x];
                        int s = MapData.StateAt(x, sy); int r;
                        if (s != 0 && regionOfState.TryGetValue(s, out r)) cnt[r]++;
                        else if (seaProvinces.Contains(p) || p == 0) sea++;
                        else foreign++;
                    }
                int idx = ty * OutW + tx, best = 0, bestN = 0, own = 0;
                for (int r = 1; r < 9; r++) { own += cnt[r]; if (cnt[r] > bestN) { bestN = cnt[r]; best = r; } }
                for (int r = 1; r < 9; r++) Cov[r, idx] = total > 0 ? (float)cnt[r] / total : 0f;
                if (own * 2 >= total && best > 0)
                {
                    Major[idx] = (byte)best;
                    BX0[best] = Math.Min(BX0[best], tx); BX1[best] = Math.Max(BX1[best], tx);
                    BY0[best] = Math.Min(BY0[best], ty); BY1[best] = Math.Max(BY1[best], ty);
                    sumX[best] += tx; sumY[best] += ty; n[best]++;
                }
                Sea[idx] = (byte)(own * 2 >= total ? 0 : (sea >= foreign ? 1 : 2));
            }
        for (int r = 1; r < 9; r++) { CX[r] = sumX[r] / Math.Max(1, n[r]); CY[r] = sumY[r] / Math.Max(1, n[r]); }
    }

    static bool IsEdge(int r, int tx, int ty)
    {
        int[] dx = { 1, -1, 0, 0 }, dy = { 0, 0, 1, -1 };
        for (int k = 0; k < 4; k++)
        {
            int x = tx + dx[k], y = ty + dy[k];
            if (x < 0 || y < 0 || x >= OutW || y >= OutH) return true;
            if (Major[y * OutW + x] != r) return true;
        }
        return false;
    }

    static Color Shade(Color c, double f) { return Color.FromArgb(c.A, Clamp(c.R * f), Clamp(c.G * f), Clamp(c.B * f)); }
    static int Clamp(double v) { return Math.Max(0, Math.Min(255, (int)Math.Round(v))); }

    // Background: sea, foreign land and an unfilled RSFSR silhouette.
    public static Bitmap Background(Color sea, Color land, Color own, int seed)
    {
        var b = new Bitmap(OutW, OutH, PixelFormat.Format32bppArgb);
        var rnd = new Random(seed);
        for (int ty = 0; ty < OutH; ty++)
            for (int tx = 0; tx < OutW; tx++)
            {
                int i = ty * OutW + tx;
                Color c = Sea[i] == 1 ? sea : (Sea[i] == 2 ? land : own);
                int v = rnd.Next(-4, 5);
                b.SetPixel(tx, ty, Color.FromArgb(255, Clamp(c.R + v), Clamp(c.G + v), Clamp(c.B + v)));
            }
        return b;
    }

    // Region fill in one colour, cropped to the region's box. Edge pixels are darker
    // so neighbouring regions stay distinct; alpha follows coverage for clean outlines.
    public static Bitmap Fill(int r, Color col, int seed)
    {
        int w = BX1[r] - BX0[r] + 1, h = BY1[r] - BY0[r] + 1;
        var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        var rnd = new Random(seed);
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                int tx = x + BX0[r], ty = y + BY0[r], i = ty * OutW + tx;
                float a = Cov[r, i];
                if (Major[i] == r) a = 1f;
                if (a < 0.2f) { b.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0)); continue; }
                Color c = Major[i] == r && IsEdge(r, tx, ty) ? Shade(col, 0.55) : col;
                int v = rnd.Next(-6, 7);
                b.SetPixel(x, y, Color.FromArgb(Clamp(255 * a), Clamp(c.R + v), Clamp(c.G + v), Clamp(c.B + v)));
            }
        return b;
    }

    // Selection overlay: bright outline and a light wash over the region.
    public static Bitmap Selection(int r, Color line)
    {
        int w = BX1[r] - BX0[r] + 1, h = BY1[r] - BY0[r] + 1;
        var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                int tx = x + BX0[r], ty = y + BY0[r], i = ty * OutW + tx;
                if (Major[i] != r) { b.SetPixel(x, y, Color.FromArgb(0, 0, 0, 0)); continue; }
                bool edge = IsEdge(r, tx, ty);
                bool near = false;
                if (!edge) for (int k = -1; k <= 1 && !near; k++) for (int m = -1; m <= 1 && !near; m++) { int xx = tx + k, yy = ty + m; if (xx >= 0 && yy >= 0 && xx < OutW && yy < OutH && IsEdge(r, xx, yy) && Major[yy * OutW + xx] == r) near = true; }
                if (edge) b.SetPixel(x, y, Color.FromArgb(255, line));
                else if (near) b.SetPixel(x, y, Color.FromArgb(150, line));
                else b.SetPixel(x, y, Color.FromArgb(46, 255, 255, 255));
            }
        return b;
    }
}
