using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Windows.Forms;
using TextFramer.Core;
using TextFramer.Core.Geometry;
using FrameStyle = TextFramer.Core.FrameStyle;

namespace TextFramer.UI.Controls
{
    public sealed class FramePreviewControl : Control
    {
        private FrameStyle _style;
        private string _sampleText;
        private int _selectionCount;
        private double _textHeight;

        public FramePreviewControl()
        {
            SetStyle(
                ControlStyles.UserPaint |
                ControlStyles.AllPaintingInWmPaint |
                ControlStyles.OptimizedDoubleBuffer |
                ControlStyles.ResizeRedraw,
                true);

            _style = FrameStyle.CreateDefault();
            _sampleText = "ROOM 101";
            _selectionCount = 1;
            _textHeight = 1.0;
            BackColor = Theme.PreviewBackground;
            MinimumSize = new Size(320, 300);
        }

        public void SetPreview(FrameStyle style, string sampleText, int selectionCount, double textHeight)
        {
            _style = (style ?? FrameStyle.CreateDefault()).Clone();
            _style.Normalize();
            _sampleText = string.IsNullOrEmpty(sampleText) ? "ROOM 101" : sampleText;
            _selectionCount = selectionCount;
            _textHeight = textHeight;
            Invalidate();
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics graphics = e.Graphics;
            graphics.SmoothingMode = SmoothingMode.AntiAlias;
            graphics.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            graphics.Clear(Parent == null ? Theme.Background : Parent.BackColor);

            RectangleF card = new RectangleF(0.5f, 0.5f, Width - 1.0f, Height - 1.0f);
            using (GraphicsPath cardPath = Theme.RoundedRect(card, 16.0f))
            {
                GraphicsState state = graphics.Save();
                graphics.SetClip(cardPath);

                using (LinearGradientBrush background = new LinearGradientBrush(
                    card,
                    Theme.PreviewBackground,
                    Theme.PreviewBackgroundEnd,
                    LinearGradientMode.ForwardDiagonal))
                {
                    graphics.FillRectangle(background, card);
                }

                using (SolidBrush glow = new SolidBrush(Color.FromArgb(15, Theme.Accent)))
                {
                    graphics.FillEllipse(glow, Width * 0.25f, Height * 0.25f, Width * 0.75f, Height * 0.75f);
                }

                DrawGrid(graphics);
                DrawHeader(graphics);
                DrawSample(graphics);
                DrawFooter(graphics);

                graphics.Restore(state);
                using (Pen border = new Pen(Color.FromArgb(44, 255, 255, 255), 1.0f))
                {
                    graphics.DrawPath(border, cardPath);
                }
            }
        }

        private void DrawGrid(Graphics graphics)
        {
            using (SolidBrush dot = new SolidBrush(Theme.PreviewGrid))
            {
                for (int x = 20; x < Width; x += 26)
                {
                    for (int y = 70; y < Height - 60; y += 26)
                    {
                        graphics.FillRectangle(dot, x, y, 1.2f, 1.2f);
                    }
                }
            }
        }

        private void DrawHeader(Graphics graphics)
        {
            using (Font labelFont = Theme.Font(7.7f, FontStyle.Bold))
            using (SolidBrush labelBrush = new SolidBrush(Color.FromArgb(143, 170, 207)))
            {
                graphics.DrawString("LIVE PREVIEW", labelFont, labelBrush, new PointF(24.0f, 20.0f));
            }

            string selectionText = _selectionCount <= 1
                ? "1 text object"
                : string.Format("{0} text objects", _selectionCount);

            using (Font countFont = Theme.Font(8.2f))
            using (SolidBrush countBrush = new SolidBrush(Color.FromArgb(190, 211, 239)))
            {
                graphics.DrawString(selectionText, countFont, countBrush, new PointF(24.0f, 40.0f));
            }

            RectangleF chip = new RectangleF(Width - 118.0f, 20.0f, 94.0f, 24.0f);
            using (GraphicsPath chipPath = Theme.RoundedRect(chip, 12.0f))
            using (SolidBrush chipFill = new SolidBrush(Color.FromArgb(24, 255, 255, 255)))
            using (Pen chipBorder = new Pen(Color.FromArgb(38, 255, 255, 255), 1.0f))
            {
                graphics.FillPath(chipFill, chipPath);
                graphics.DrawPath(chipBorder, chipPath);
            }

            using (SolidBrush dot = new SolidBrush(Theme.Success))
            {
                graphics.FillEllipse(dot, chip.Left + 10.0f, chip.Top + 9.0f, 6.0f, 6.0f);
            }

            using (Font chipFont = Theme.Font(7.2f, FontStyle.Bold))
            {
                TextRenderer.DrawText(
                    graphics,
                    "AUTO-FIT",
                    chipFont,
                    new Rectangle((int)chip.Left + 21, (int)chip.Top, (int)chip.Width - 24, (int)chip.Height),
                    Color.FromArgb(195, 234, 212),
                    TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine);
            }
        }

        private void DrawSample(Graphics graphics)
        {
            string text = NormalizeSampleText(_sampleText);
            RectangleF area = new RectangleF(30.0f, 76.0f, Width - 60.0f, Height - 148.0f);
            if (area.Width <= 20.0f || area.Height <= 20.0f)
            {
                return;
            }

            using (Font sampleFont = new Font("Arial", 29.0f, FontStyle.Regular, GraphicsUnit.Pixel))
            using (StringFormat measureFormat = new StringFormat(StringFormat.GenericTypographic))
            {
                SizeF textSize = graphics.MeasureString(text, sampleFont, 1000, measureFormat);
                if (textSize.Width < 4.0f)
                {
                    textSize.Width = 4.0f;
                }

                if (textSize.Height < 4.0f)
                {
                    textSize.Height = 4.0f;
                }

                float textWidth = textSize.Width + 8.0f;
                float textHeight = textSize.Height + 3.0f;

                double fontHeight = sampleFont.GetHeight(graphics);
                double padding = _style.PaddingFactor * fontHeight;
                IList<Point2> localPoints = FrameLayoutEngine.BuildPreview(
                    textWidth,
                    textHeight,
                    padding,
                    _style.Shape,
                    _style.ShapeAmount);

                Bounds2 bounds = Bounds2.FromPoints(localPoints);
                if (bounds.Width <= 0.0 || bounds.Height <= 0.0)
                {
                    return;
                }

                float scale = Math.Min(
                    1.0f,
                    Math.Min(
                        (area.Width * 0.88f) / (float)bounds.Width,
                        (area.Height * 0.88f) / (float)bounds.Height));

                float centerX = area.Left + (area.Width * 0.5f);
                float centerY = area.Top + (area.Height * 0.5f);

                GraphicsState state = graphics.Save();
                graphics.TranslateTransform(centerX, centerY);
                graphics.ScaleTransform(scale, scale);

                PointF[] framePoints = new PointF[localPoints.Count];
                for (int i = 0; i < localPoints.Count; i++)
                {
                    framePoints[i] = new PointF((float)localPoints[i].X, (float)localPoints[i].Y);
                }

                Color frameColor = Theme.ColorForAci(_style.ColorIndex);
                if (_style.ColorIndex == 256)
                {
                    frameColor = Color.FromArgb(91, 169, 255);
                }

                using (SolidBrush fill = new SolidBrush(Color.FromArgb(17, frameColor)))
                {
                    graphics.FillPolygon(fill, framePoints);
                }

                using (Pen glow = new Pen(Color.FromArgb(50, frameColor), 8.0f))
                {
                    glow.LineJoin = LineJoin.Round;
                    graphics.DrawPolygon(glow, framePoints);
                }

                float lineWidth = 2.1f;
                if (_style.LineWeightMm > 0.0)
                {
                    lineWidth = Math.Max(1.4f, Math.Min(3.2f, 1.2f + ((float)_style.LineWeightMm * 1.7f)));
                }

                using (Pen framePen = new Pen(frameColor, lineWidth))
                {
                    framePen.LineJoin = LineJoin.Round;
                    graphics.DrawPolygon(framePen, framePoints);
                }

                using (SolidBrush textShadow = new SolidBrush(Color.FromArgb(80, 0, 0, 0)))
                using (SolidBrush textBrush = new SolidBrush(Theme.PreviewText))
                using (StringFormat textFormat = new StringFormat(StringFormat.GenericTypographic))
                {
                    // Draw with the same typographic metrics used by MeasureString.
                    // The default StringFormat adds side padding and clips to the
                    // layout rectangle, which cut the last glyph off the sample.
                    textFormat.Alignment = StringAlignment.Center;
                    textFormat.LineAlignment = StringAlignment.Center;
                    RectangleF textRect = new RectangleF(
                        (-textWidth * 0.5f) + 1.0f,
                        (-textHeight * 0.5f) + 1.5f,
                        textWidth,
                        textHeight);
                    graphics.DrawString(text, sampleFont, textShadow, textRect, textFormat);
                    textRect.X -= 1.0f;
                    textRect.Y -= 1.5f;
                    graphics.DrawString(text, sampleFont, textBrush, textRect, textFormat);
                }

                graphics.Restore(state);
            }
        }

        private void DrawFooter(Graphics graphics)
        {
            float y = Height - 48.0f;
            using (Pen separator = new Pen(Color.FromArgb(36, 255, 255, 255), 1.0f))
            {
                graphics.DrawLine(separator, 24.0f, y - 14.0f, Width - 24.0f, y - 14.0f);
            }

            string paddingText = "PADDING " +
                _style.PaddingFactor.ToString("0.00", System.Globalization.CultureInfo.InvariantCulture) +
                "x TEXT HEIGHT";

            using (Font footerFont = Theme.Font(7.4f, FontStyle.Bold))
            using (SolidBrush footerBrush = new SolidBrush(Color.FromArgb(135, 160, 194)))
            {
                graphics.DrawString(paddingText, footerFont, footerBrush, new PointF(24.0f, y));
            }

            if (Width > 470)
            {
                const string linkedText = "LINKED TO TEXT";
                using (Font footerFont = Theme.Font(7.4f, FontStyle.Bold))
                {
                    Size textSize = TextRenderer.MeasureText(linkedText, footerFont);
                    int x = Width - textSize.Width - 42;
                    using (SolidBrush dot = new SolidBrush(Theme.Success))
                    {
                        graphics.FillEllipse(dot, x - 11.0f, y + 3.0f, 5.0f, 5.0f);
                    }

                    using (SolidBrush footerBrush = new SolidBrush(Color.FromArgb(152, 205, 170)))
                    {
                        graphics.DrawString(linkedText, footerFont, footerBrush, new PointF(x, y));
                    }
                }
            }
        }

        private static string NormalizeSampleText(string text)
        {
            if (string.IsNullOrEmpty(text))
            {
                return "ROOM 101";
            }

            string normalized = text.Replace('\r', ' ').Replace('\n', ' ').Replace('\t', ' ').Trim();
            while (normalized.IndexOf("  ", StringComparison.Ordinal) >= 0)
            {
                normalized = normalized.Replace("  ", " ");
            }

            if (normalized.Length > 34)
            {
                normalized = normalized.Substring(0, 33) + "...";
            }

            return normalized;
        }
    }
}
