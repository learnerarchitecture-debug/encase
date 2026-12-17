using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Windows.Forms;

namespace TextFramer.UI.Controls
{
    public sealed class HeaderPanel : Panel
    {
        public string Title { get; set; }
        public string Subtitle { get; set; }
        public string BadgeText { get; set; }

        public HeaderPanel()
        {
            SetStyle(
                ControlStyles.UserPaint |
                ControlStyles.AllPaintingInWmPaint |
                ControlStyles.OptimizedDoubleBuffer |
                ControlStyles.ResizeRedraw,
                true);

            Title = "Text Framer";
            Subtitle = "Smart annotation frames";
            BadgeText = "AUTO-FIT ON";
            BackColor = Theme.Header;
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics graphics = e.Graphics;
            graphics.SmoothingMode = SmoothingMode.AntiAlias;
            graphics.TextRenderingHint = TextRenderingHint.ClearTypeGridFit;

            using (LinearGradientBrush background = new LinearGradientBrush(
                ClientRectangle,
                Theme.Header,
                Theme.HeaderEnd,
                LinearGradientMode.Horizontal))
            {
                graphics.FillRectangle(background, ClientRectangle);
            }

            using (SolidBrush glow = new SolidBrush(Color.FromArgb(20, Theme.Accent)))
            {
                graphics.FillEllipse(glow, Width - 290, -120, 360, 360);
                graphics.FillEllipse(glow, Width - 140, 40, 210, 210);
            }

            using (Pen line = new Pen(Color.FromArgb(32, 255, 255, 255), 1.0f))
            {
                graphics.DrawLine(line, 0, Height - 1, Width, Height - 1);
            }

            using (Font titleFont = Theme.Font(20.0f, FontStyle.Bold))
            using (SolidBrush titleBrush = new SolidBrush(Color.White))
            {
                graphics.DrawString(Title, titleFont, titleBrush, new PointF(28.0f, 18.0f));
            }

            using (Font subtitleFont = Theme.Font(9.5f))
            using (SolidBrush subtitleBrush = new SolidBrush(Color.FromArgb(186, 205, 232)))
            {
                graphics.DrawString(Subtitle, subtitleFont, subtitleBrush, new PointF(30.0f, 51.0f));
            }

            DrawBadge(graphics);
        }

        private void DrawBadge(Graphics graphics)
        {
            string text = BadgeText ?? string.Empty;
            if (text.Length == 0)
            {
                return;
            }

            using (Font badgeFont = Theme.Font(8.0f, FontStyle.Bold))
            {
                Size textSize = TextRenderer.MeasureText(text, badgeFont);
                int width = textSize.Width + 38;
                int height = 28;
                RectangleF badge = new RectangleF(Width - width - 28, 28, width, height);

                using (GraphicsPath path = Theme.RoundedRect(badge, 14.0f))
                using (SolidBrush fill = new SolidBrush(Color.FromArgb(30, 255, 255, 255)))
                using (Pen border = new Pen(Color.FromArgb(48, 255, 255, 255), 1.0f))
                {
                    graphics.FillPath(fill, path);
                    graphics.DrawPath(border, path);
                }

                using (SolidBrush dot = new SolidBrush(Theme.Success))
                {
                    graphics.FillEllipse(dot, badge.Left + 12.0f, badge.Top + 10.0f, 8.0f, 8.0f);
                }

                TextRenderer.DrawText(
                    graphics,
                    text,
                    badgeFont,
                    new Rectangle((int)badge.Left + 26, (int)badge.Top, width - 30, height),
                    Color.FromArgb(218, 239, 227),
                    TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine);
            }
        }
    }
}
