using System;
using System.Drawing;
using System.Drawing.Drawing2D;

namespace TextFramer.UI
{
    internal static class Theme
    {
        public static readonly Color Background = Color.FromArgb(244, 246, 250);
        public static readonly Color Surface = Color.White;
        public static readonly Color Header = Color.FromArgb(15, 28, 47);
        public static readonly Color HeaderEnd = Color.FromArgb(26, 48, 79);
        public static readonly Color Accent = Color.FromArgb(45, 127, 249);
        public static readonly Color AccentDark = Color.FromArgb(31, 102, 214);
        public static readonly Color AccentSoft = Color.FromArgb(232, 241, 255);
        public static readonly Color Text = Color.FromArgb(24, 35, 52);
        public static readonly Color Muted = Color.FromArgb(108, 120, 139);
        public static readonly Color Border = Color.FromArgb(220, 227, 237);
        public static readonly Color PreviewBackground = Color.FromArgb(13, 23, 38);
        public static readonly Color PreviewBackgroundEnd = Color.FromArgb(22, 40, 65);
        public static readonly Color PreviewGrid = Color.FromArgb(34, 54, 80);
        public static readonly Color PreviewText = Color.FromArgb(236, 243, 255);
        public static readonly Color Success = Color.FromArgb(22, 163, 74);
        public static readonly Color SuccessSoft = Color.FromArgb(226, 248, 234);
        public static readonly Color InfoSoft = Color.FromArgb(235, 244, 255);
        public static readonly Color InfoText = Color.FromArgb(29, 78, 216);

        public static Font Font(float size)
        {
            return new Font("Segoe UI", size, FontStyle.Regular, GraphicsUnit.Point);
        }

        public static Font Font(float size, FontStyle style)
        {
            return new Font("Segoe UI", size, style, GraphicsUnit.Point);
        }

        public static GraphicsPath RoundedRect(RectangleF bounds, float radius)
        {
            GraphicsPath path = new GraphicsPath();
            float diameter = Math.Min(radius * 2.0f, Math.Min(bounds.Width, bounds.Height));
            if (diameter <= 0.1f)
            {
                path.AddRectangle(bounds);
                return path;
            }

            RectangleF arc = new RectangleF(bounds.X, bounds.Y, diameter, diameter);
            path.AddArc(arc, 180.0f, 90.0f);
            arc.X = bounds.Right - diameter;
            path.AddArc(arc, 270.0f, 90.0f);
            arc.Y = bounds.Bottom - diameter;
            path.AddArc(arc, 0.0f, 90.0f);
            arc.X = bounds.Left;
            path.AddArc(arc, 90.0f, 90.0f);
            path.CloseFigure();
            return path;
        }

        public static Color ColorForAci(int aci)
        {
            switch (aci)
            {
                case 1:
                    return Color.FromArgb(235, 68, 68);
                case 2:
                    return Color.FromArgb(248, 196, 38);
                case 3:
                    return Color.FromArgb(55, 179, 98);
                case 4:
                    return Color.FromArgb(29, 181, 197);
                case 5:
                    return Color.FromArgb(58, 134, 238);
                case 6:
                    return Color.FromArgb(214, 73, 161);
                case 7:
                    return Color.FromArgb(242, 246, 252);
                case 8:
                    return Color.FromArgb(137, 148, 166);
                case 9:
                    return Color.FromArgb(184, 193, 206);
                default:
                    return Color.FromArgb(91, 169, 255);
            }
        }

        public static Color WithAlpha(Color color, int alpha)
        {
            return Color.FromArgb(Math.Max(0, Math.Min(255, alpha)), color.R, color.G, color.B);
        }
    }
}
