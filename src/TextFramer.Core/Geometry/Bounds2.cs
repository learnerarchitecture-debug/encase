using System;
using System.Collections.Generic;

namespace TextFramer.Core.Geometry
{
    /// <summary>
    /// Axis-aligned bounds helper used by the preview and tests.
    /// </summary>
    public struct Bounds2
    {
        public double MinX;
        public double MinY;
        public double MaxX;
        public double MaxY;

        public Bounds2(double minX, double minY, double maxX, double maxY)
        {
            MinX = minX;
            MinY = minY;
            MaxX = maxX;
            MaxY = maxY;
        }

        public double Width
        {
            get { return MaxX - MinX; }
        }

        public double Height
        {
            get { return MaxY - MinY; }
        }

        public Point2 Center
        {
            get { return new Point2((MinX + MaxX) * 0.5, (MinY + MaxY) * 0.5); }
        }

        public static Bounds2 FromPoints(IList<Point2> points)
        {
            if (points == null || points.Count == 0)
            {
                return new Bounds2(0.0, 0.0, 0.0, 0.0);
            }

            double minX = points[0].X;
            double minY = points[0].Y;
            double maxX = points[0].X;
            double maxY = points[0].Y;

            for (int i = 1; i < points.Count; i++)
            {
                minX = Math.Min(minX, points[i].X);
                minY = Math.Min(minY, points[i].Y);
                maxX = Math.Max(maxX, points[i].X);
                maxY = Math.Max(maxY, points[i].Y);
            }

            return new Bounds2(minX, minY, maxX, maxY);
        }
    }
}
