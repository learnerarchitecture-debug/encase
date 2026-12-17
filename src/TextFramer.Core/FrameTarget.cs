using TextFramer.Core.Geometry;

namespace TextFramer.Core
{
    /// <summary>
    /// The host-independent text measurement passed to the layout engine.
    /// WorldWidth/WorldHeight are the axis-aligned extents reported by CAD.
    /// </summary>
    public sealed class FrameTarget
    {
        public string Text { get; set; }
        public double WorldWidth { get; set; }
        public double WorldHeight { get; set; }
        public double TextHeight { get; set; }
        public double Rotation { get; set; }
        public Point2 Center { get; set; }
        public double Elevation { get; set; }

        public FrameTarget()
        {
            Text = string.Empty;
            Center = Point2.Zero;
        }

        public FrameTarget(string text, double worldWidth, double worldHeight, double textHeight, double rotation, Point2 center)
        {
            Text = text;
            WorldWidth = worldWidth;
            WorldHeight = worldHeight;
            TextHeight = textHeight;
            Rotation = rotation;
            Center = center;
        }
    }
}
