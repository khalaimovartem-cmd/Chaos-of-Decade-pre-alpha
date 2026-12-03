// Bakes a smooth elevation code for the Chaos of Decade "paper map" into the alpha
// channel of map/terrain/colormap_rgb_cityemissivemask_a.dds.
//
// The alpha normally holds the night city-lights mask. Our pdxmap.shader reads it
// instead as elevation: 0 = sea level, 1 = highest peak, on a softened square-root scale so
// the plains get as many contour lines as the mountains. The shader draws the
// contour lines itself (anti-aliased, one screen pixel wide at any zoom) and takes
// the hillshade from the normal map. RGB (the terrain colour tint) is kept as is.
//
// Works for any map: it reads the heightmap size and the base colormap size.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;

public static class Relief
{
    // Heightmap value of the sea surface (WATER_HEIGHT 9.5 in constants.fxh).
    const float SEA = 95f;

    public static string Bake(string heightmapBmp, string baseDds, string outDds, string previewPng, int blur)
    {
        int W, H;
        float[] h = ReadHeightmap(heightmapBmp, out W, out H);

        // The heightmap has 8-bit steps; without blurring every step becomes a
        // jagged contour on the plains.
        float[] hs = h;
        for (int k = 0; k < 2; k++) hs = BoxBlur(hs, W, H, blur);

        // sqrt(dh + 4) - 2: square-root scale, but not infinitely steep at the coast,
        // so the lines do not pile up along every shoreline.
        double top = Math.Sqrt(255 - SEA + 4) - 2;
        float[] elev = new float[W * H];
        for (int i = 0; i < W * H; i++)
            elev[i] = (float)((Math.Sqrt(Math.Max(hs[i] - SEA, 0) + 4) - 2) / top);

        byte[] dds = File.ReadAllBytes(baseDds);
        int ch = BitConverter.ToInt32(dds, 12), cw = BitConverter.ToInt32(dds, 16);
        int pfFlags = BitConverter.ToInt32(dds, 80), bits = BitConverter.ToInt32(dds, 88);
        if ((pfFlags & 0x4) != 0 || bits != 32) throw new Exception("Base colormap must be an uncompressed 32-bit DDS");
        uint aMask = BitConverter.ToUInt32(dds, 104);
        int aByte = aMask == 0xFF000000u ? 3 : aMask == 0xFFu ? 0 : aMask == 0xFF00u ? 1 : 2;

        byte[] px = new byte[cw * ch * 4];
        Buffer.BlockCopy(dds, 128, px, 0, px.Length);
        for (int y = 0; y < ch; y++)
        {
            int y0 = y * H / ch, y1 = Math.Max(y0 + 1, (y + 1) * H / ch);
            for (int x = 0; x < cw; x++)
            {
                int x0 = x * W / cw, x1 = Math.Max(x0 + 1, (x + 1) * W / cw);
                double s = 0; int n = 0;
                for (int yy = y0; yy < y1; yy++) for (int xx = x0; xx < x1; xx++) { s += elev[yy * W + xx]; n++; }
                px[(y * cw + x) * 4 + aByte] = (byte)Math.Round(Math.Min(1.0, s / n) * 255);
            }
        }

        WriteDdsWithMips(dds, px, cw, ch, outDds);
        if (!string.IsNullOrEmpty(previewPng)) SavePreview(px, cw, ch, aByte, previewPng);
        return string.Format("heightmap {0}x{1} -> colormap {2}x{3}, alpha in byte {4}", W, H, cw, ch, aByte);
    }

    // 8-bit palettised or 24-bit BMP -> grey values, rows top-down (north first).
    static float[] ReadHeightmap(string path, out int W, out int H)
    {
        byte[] b = File.ReadAllBytes(path);
        int off = BitConverter.ToInt32(b, 10);
        W = BitConverter.ToInt32(b, 18);
        int hh = BitConverter.ToInt32(b, 22);
        int bpp = BitConverter.ToInt16(b, 28);
        bool bottomUp = hh > 0; H = Math.Abs(hh);
        int stride = (W * bpp / 8 + 3) & ~3;
        float[] pal = new float[256];
        if (bpp == 8)
        {
            int palOff = 14 + BitConverter.ToInt32(b, 14);
            for (int i = 0; i < 256; i++) pal[i] = palOff + i * 4 + 2 < off ? b[palOff + i * 4 + 2] : i;
        }
        float[] h = new float[W * H];
        for (int y = 0; y < H; y++)
        {
            int row = off + (bottomUp ? H - 1 - y : y) * stride;
            for (int x = 0; x < W; x++)
                h[y * W + x] = bpp == 8 ? pal[b[row + x]] : b[row + x * (bpp / 8) + 2];
        }
        return h;
    }

    static float[] BoxBlur(float[] src, int W, int H, int r)
    {
        float[] tmp = new float[W * H], dst = new float[W * H];
        for (int y = 0; y < H; y++)
            for (int x = 0; x < W; x++)
            {
                float s = 0;
                for (int k = -r; k <= r; k++) s += src[y * W + ((x + k + W) % W)];
                tmp[y * W + x] = s / (2 * r + 1);
            }
        for (int y = 0; y < H; y++)
            for (int x = 0; x < W; x++)
            {
                float s = 0;
                for (int k = -r; k <= r; k++) s += tmp[Math.Min(H - 1, Math.Max(0, y + k)) * W + x];
                dst[y * W + x] = s / (2 * r + 1);
            }
        return dst;
    }

    static void WriteDdsWithMips(byte[] baseHeader, byte[] top, int w, int h, string outPath)
    {
        var levels = new List<byte[]>();
        levels.Add(top);
        int lw = w, lh = h;
        byte[] cur = top;
        while (lw > 1 || lh > 1)
        {
            int nw = Math.Max(1, lw / 2), nh = Math.Max(1, lh / 2);
            byte[] nxt = new byte[nw * nh * 4];
            for (int y = 0; y < nh; y++)
                for (int x = 0; x < nw; x++)
                    for (int c = 0; c < 4; c++)
                    {
                        int s = 0, n = 0;
                        for (int dy = 0; dy < 2; dy++) for (int dx = 0; dx < 2; dx++)
                        {
                            int sx = Math.Min(lw - 1, x * 2 + dx), sy = Math.Min(lh - 1, y * 2 + dy);
                            s += cur[(sy * lw + sx) * 4 + c]; n++;
                        }
                        nxt[(y * nw + x) * 4 + c] = (byte)((s + n / 2) / n);
                    }
            levels.Add(nxt); cur = nxt; lw = nw; lh = nh;
        }
        byte[] hdr = new byte[128];
        Buffer.BlockCopy(baseHeader, 0, hdr, 0, 128);
        BitConverter.GetBytes(0x1 | 0x2 | 0x4 | 0x8 | 0x1000 | 0x20000).CopyTo(hdr, 8); // CAPS HEIGHT WIDTH PITCH PIXELFORMAT MIPMAPCOUNT
        BitConverter.GetBytes(h).CopyTo(hdr, 12);
        BitConverter.GetBytes(w).CopyTo(hdr, 16);
        BitConverter.GetBytes(w * 4).CopyTo(hdr, 20);
        BitConverter.GetBytes(levels.Count).CopyTo(hdr, 28);
        BitConverter.GetBytes(0x1000 | 0x8 | 0x400000).CopyTo(hdr, 108);                // TEXTURE COMPLEX MIPMAP
        using (var fs = File.Create(outPath))
        {
            fs.Write(hdr, 0, 128);
            foreach (var l in levels) fs.Write(l, 0, l.Length);
        }
    }

    // Grey elevation with the contour lines the shader would draw at the default step (8).
    static void SavePreview(byte[] px, int w, int h, int aByte, string path)
    {
        using (var bmp = new Bitmap(w, h, PixelFormat.Format24bppRgb))
        {
            var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format24bppRgb);
            byte[] o = new byte[d.Stride * h];
            for (int y = 0; y < h; y++)
                for (int x = 0; x < w; x++)
                {
                    int a = px[(y * w + x) * 4 + aByte];
                    int ar = x + 1 < w ? px[(y * w + x + 1) * 4 + aByte] : a;
                    int ad = y + 1 < h ? px[((y + 1) * w + x) * 4 + aByte] : a;
                    bool line = a > 12 && ((a + 4) / 8 != (ar + 4) / 8 || (a + 4) / 8 != (ad + 4) / 8);
                    byte v = (byte)(a == 0 ? 40 : line ? 230 : 70 + a / 2);
                    int oi = y * d.Stride + x * 3;
                    o[oi] = o[oi + 1] = o[oi + 2] = v;
                }
            System.Runtime.InteropServices.Marshal.Copy(o, 0, d.Scan0, o.Length);
            bmp.UnlockBits(d);
            bmp.Save(path, ImageFormat.Png);
        }
    }
}
