using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

namespace TextFramer.UI.Controls
{
    public sealed class RoundedButton : Button
    {
        private bool _hover;
        private bool _pressed;

        public int CornerRadius { get; set; }
        public Color FillColor { get; set; }
        public Color HoverColor { get; set; }
        public Color PressedColor { get; set; }
        public Color BorderColor { get; set; }
        public int BorderWidth { get; set; }
        public Color TextColor { get; set; }

        public RoundedButton()
        {
            SetStyle(
                ControlStyles.UserPaint |
                ControlStyles.AllPaintingInWmPaint |
                ControlStyles.OptimizedDoubleBuffer |
                ControlStyles.ResizeRedraw |
                ControlStyles.SupportsTransparentBackColor,
                true);

            FlatStyle = FlatStyle.Flat;
            FlatAppearance.BorderSize = 0;
            UseVisualStyleBackColor = false;
            BackColor = Color.Transparent;
            CornerRadius = 10;
            FillColor = Theme.Accent;
            HoverColor = Theme.AccentDark;
            PressedColor = Color.FromArgb(22, 82, 174);
            BorderColor = Color.Transparent;
            BorderWidth = 0;
            TextColor = Color.White;
            Cursor = Cursors.Hand;
            Font = Theme.Font(9.5f, FontStyle.Bold);
        }

        protected override void OnMouseEnter(EventArgs e)
        {
            _hover = true;
            Invalidate();
            base.OnMouseEnter(e);
        }

        protected override void OnMouseLeave(EventArgs e)
        {
            _hover = false;
            _pressed = false;
            Invalidate();
            base.OnMouseLeave(e);
        }

        protected override void OnMouseDown(MouseEventArgs mevent)
        {
            if (mevent.Button == MouseButtons.Left)
            {
                _pressed = true;
                Invalidate();
            }

            base.OnMouseDown(mevent);
        }

        protected override void OnMouseUp(MouseEventArgs mevent)
        {
            _pressed = false;
            Invalidate();
            base.OnMouseUp(mevent);
        }

        protected override void OnEnabledChanged(EventArgs e)
        {
            Invalidate();
            base.OnEnabledChanged(e);
        }

        protected override void OnPaint(PaintEventArgs pevent)
        {
            Graphics graphics = pevent.Graphics;
            graphics.SmoothingMode = SmoothingMode.AntiAlias;

            Color fill = FillColor;
            if (!Enabled)
            {
                fill = Color.FromArgb(200, 208, 220);
            }
            else if (_pressed)
            {
                fill = PressedColor;
            }
            else if (_hover)
            {
                fill = HoverColor;
            }

            RectangleF bounds = new RectangleF(0.5f, 0.5f, Width - 1.0f, Height - 1.0f);
            using (GraphicsPath path = Theme.RoundedRect(bounds, CornerRadius))
            using (SolidBrush brush = new SolidBrush(fill))
            {
                graphics.FillPath(brush, path);
                if (BorderWidth > 0)
                {
                    using (Pen pen = new Pen(BorderColor, BorderWidth))
                    {
                        graphics.DrawPath(pen, path);
                    }
                }
            }

            Color textColor = Enabled ? TextColor : Color.White;
            TextRenderer.DrawText(
                graphics,
                Text,
                Font,
                ClientRectangle,
                textColor,
                TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis);

            if (Focused && ShowFocusCues)
            {
                Rectangle focus = new Rectangle(6, 6, Width - 12, Height - 12);
                ControlPaint.DrawFocusRectangle(graphics, focus, textColor, fill);
            }
        }
    }
}
