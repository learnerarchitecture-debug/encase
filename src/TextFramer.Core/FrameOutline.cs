using System.Collections.Generic;
using TextFramer.Core.Geometry;

namespace TextFramer.Core
{
    /// <summary>
    /// The generated frame. Points are in world coordinates and are ready to be
    /// written to a closed lightweight polyline.
    /// </summary>
    public sealed class FrameOutline
    {
        public FrameShape Shape { get; private set; }
        public IList<Point2> Points { get; private set; }
        public IList<Point2> LocalPoints { get; private set; }
        public Point2 Center { get; private set; }
        public double Rotation { get; private set; }
        public double Padding { get; private set; }
        public double LocalWidth { get; private set; }
        public double LocalHeight { get; private set; }

        public FrameOutline(
            FrameShape shape,
            IList<Point2> localPoints,
            IList<Point2> worldPoints,
            Point2 center,
            double rotation,
            double padding,
            double localWidth,
            double localHeight)
        {
            Shape = shape;
            LocalPoints = localPoints;
            Points = worldPoints;
            Center = center;
            Rotation = rotation;
            Padding = padding;
            LocalWidth = localWidth;
            LocalHeight = localHeight;
        }

        public Bounds2 GetBounds()
        {
            return Bounds2.FromPoints(Points);
        }
    }
}
