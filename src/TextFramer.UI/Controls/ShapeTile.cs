using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;
using TextFramer.Core;
using TextFramer.Core.Geometry;

namespace TextFramer.UI.Controls
{
    public sealed class ShapeTile : Control
    {
        private bool _hover;
        private bool _selected;
        private double _amount;

        public FrameShape Shape { get; private set; }
        public string ShapeName { get; private set; }

        public event EventHandler ShapeSelected;

        public bool Selected
        {
            get { return _selected; }
            set
            {
                if (_selected != value)
                {
                    _selected = value;
                    Invalidate();
                }
            }
        }

        public double Amount
        {
            get { return _amount; }
            set
            {
                if (Math.Abs(_amount - value) > 0.001)
                {
                    _amount = value;
                    Invalidate();
                }
            }
        }

        public ShapeTile(FrameShape shape, string shapeName)
        {
            SetStyle(
                ControlStyles.UserPaint |
                ControlStyles.AllPaintingInWmPaint |
                ControlStyles.OptimizedDoubleBuffer |
                ControlStyles.ResizeRedraw,
                true);

            Shape = shape;
            ShapeName = shapeName;
            _amount = 35.0;
            BackColor = Theme.Surface;
            Cursor = Cursors.Hand;
            TabStop = true;
            AccessibleRole = AccessibleRole.PushButton;
            AccessibleName = shapeName + " frame shape";
            Font = Theme.Font(8.0f);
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
            Invalidate();
            base.OnMouseLeave(e);
        }

        protected override void OnClick(EventArgs e)
        {
            base.OnClick(e);
            if (ShapeSelected != null)
            {
                ShapeSelected(this, EventArgs.Empty);
            }
        }

        protected override void OnKeyDown(KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Space || e.KeyCode == Keys.Enter)
            {
                OnClick(EventArgs.Empty);
                e.Handled = true;
                return;
            }

            base.OnKeyDown(e);
        }

        protected override void OnGotFocus(EventArgs e)
        {
            Invalidate();
            base.OnGotFocus(e);
        }

        protected override void OnLostFocus(EventArgs e)
        {
            Invalidate();
            base.OnLostFocus(e);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics graphics = e.Graphics;
            graphics.SmoothingMode = SmoothingMode.AntiAlias;
            graphics.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit;

            RectangleF bounds = new RectangleF(0.5f, 0.5f, Width - 1.0f, Height - 1.0f);
            Color fill = Theme.Surface;
            Color border = Theme.Border;
            if (_selected)
            {
                fill = Theme.AccentSoft;
                border = Theme.Accent;
            }
            else if (_hover)
            {
                fill = Color.FromArgb(248, 250, 254);
                border = Color.FromArgb(177, 198, 229);
            }

            using (GraphicsPath path = Theme.RoundedRect(bounds, 9.0f))
            using (SolidBrush brush = new SolidBrush(fill))
            using (Pen pen = new Pen(border, _selected ? 1.6f : 1.0f))
            {
                graphics.FillPath(brush, path);
                graphics.DrawPath(pen, path);
            }

            DrawShapeIcon(graphics);

            using (Font labelFont = Theme.Font(7.9f, _selected ? FontStyle.Bold : FontStyle.Regular))
            using (SolidBrush labelBrush = new SolidBrush(_selected ? Theme.AccentDark : Theme.Text))
            {
                Rectangle labelRect = new Rectangle(2, Height - 23, Width - 4, 18);
                StringFormat format = new StringFormat();
                format.Alignment = StringAlignment.Center;
                format.LineAlignment = StringAlignment.Center;
                format.Trimming = StringTrimming.EllipsisCharacter;
                graphics.DrawString(ShapeName, labelFont, labelBrush, labelRect, format);
                format.Dispose();
            }

            if (_selected)
            {
                using (SolidBrush dot = new SolidBrush(Theme.Accent))
                {
                    graphics.FillEllipse(dot, Width - 13.0f, 7.0f, 6.0f, 6.0f);
                }
            }

            if (Focused)
            {
                using (Pen focus = new Pen(Theme.Accent, 1.0f))
                {
                    focus.DashStyle = DashStyle.Dot;
                    graphics.DrawRectangle(focus, 4, 4, Width - 9, Height - 9);
                }
            }
        }

        private void DrawShapeIcon(Graphics graphics)
        {
            RectangleF iconArea = new RectangleF(10.0f, 8.0f, Width - 20.0f, Height - 31.0f);
            IList<Point2> points = FrameLayoutEngine.BuildPreview(34.0, 17.0, 5.0, Shape, _amount);
            if (points == null || points.Count < 3)
            {
                return;
            }

            Bounds2 bounds = Bounds2.FromPoints(points);
            if (bounds.Width <= 0.0 || bounds.Height <= 0.0)
            {
                return;
            }

            float scale = Math.Min(iconArea.Width / (float)bounds.Width, iconArea.Height / (float)bounds.Height);
            float offsetX = iconArea.Left + ((iconArea.Width - ((float)bounds.Width * scale)) * 0.5f);
            float offsetY = iconArea.Top + ((iconArea.Height - ((float)bounds.Height * scale)) * 0.5f);

            PointF[] pathPoints = new PointF[points.Count];
            for (int i = 0; i < points.Count; i++)
            {
                pathPoints[i] = new PointF(
                    offsetX + (float)((points[i].X - bounds.MinX) * scale),
                    offsetY + (float)((bounds.MaxY - points[i].Y) * scale));
            }

            Color lineColor = _selected ? Theme.AccentDark : Color.FromArgb(94, 109, 130);
            using (SolidBrush fill = new SolidBrush(_selected ? Color.FromArgb(26, Theme.Accent) : Color.FromArgb(8, Theme.Text)))
            using (Pen pen = new Pen(lineColor, 1.6f))
            {
                pen.LineJoin = LineJoin.Round;
                graphics.FillPolygon(fill, pathPoints);
                graphics.DrawPolygon(pen, pathPoints);
            }
        }
    }
}
