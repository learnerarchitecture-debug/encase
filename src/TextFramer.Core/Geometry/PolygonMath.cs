using System;
using System.Collections.Generic;

namespace TextFramer.Core.Geometry
{
    public static class PolygonMath
    {
        public const double Epsilon = 1e-9;

        public static double SignedArea(IList<Point2> points)
        {
            if (points == null || points.Count < 3)
            {
                return 0.0;
            }

            double area = 0.0;
            for (int i = 0; i < points.Count; i++)
            {
                Point2 a = points[i];
                Point2 b = points[(i + 1) % points.Count];
                area += (a.X * b.Y) - (b.X * a.Y);
            }

            return area * 0.5;
        }

        public static bool IsPointInsideOrOnBoundary(IList<Point2> polygon, Point2 point, double tolerance)
        {
            if (polygon == null || polygon.Count < 3)
            {
                return false;
            }

            if (DistanceToBoundary(polygon, point) <= tolerance)
            {
                return true;
            }

            bool inside = false;
            int j = polygon.Count - 1;
            for (int i = 0; i < polygon.Count; i++)
            {
                Point2 pi = polygon[i];
                Point2 pj = polygon[j];

                bool crosses = ((pi.Y > point.Y) != (pj.Y > point.Y)) &&
                               (point.X < ((pj.X - pi.X) * (point.Y - pi.Y) / (pj.Y - pi.Y)) + pi.X);
                if (crosses)
                {
                    inside = !inside;
                }

                j = i;
            }

            return inside;
        }

        public static double DistanceToBoundary(IList<Point2> polygon, Point2 point)
        {
            if (polygon == null || polygon.Count == 0)
            {
                return double.MaxValue;
            }

            double best = double.MaxValue;
            for (int i = 0; i < polygon.Count; i++)
            {
                Point2 a = polygon[i];
                Point2 b = polygon[(i + 1) % polygon.Count];
                best = Math.Min(best, DistanceToSegment(point, a, b));
            }

            return best;
        }

        public static double DistanceToSegment(Point2 point, Point2 a, Point2 b)
        {
            double dx = b.X - a.X;
            double dy = b.Y - a.Y;
            double lengthSquared = (dx * dx) + (dy * dy);

            if (lengthSquared <= Epsilon)
            {
                return Point2.Distance(point, a);
            }

            double t = (((point.X - a.X) * dx) + ((point.Y - a.Y) * dy)) / lengthSquared;
            if (t < 0.0)
            {
                t = 0.0;
            }
            else if (t > 1.0)
            {
                t = 1.0;
            }

            Point2 projection = new Point2(a.X + (t * dx), a.Y + (t * dy));
            return Point2.Distance(point, projection);
        }

        public static double Clamp(double value, double min, double max)
        {
            if (value < min)
            {
                return min;
            }

            if (value > max)
            {
                return max;
            }

            return value;
        }

        public static double NormalizeAngle(double radians)
        {
            while (radians > Math.PI)
            {
                radians -= Math.PI * 2.0;
            }

            while (radians < -Math.PI)
            {
                radians += Math.PI * 2.0;
            }

            return radians;
        }

        public static List<Point2> CleanClosedPolygon(IEnumerable<Point2> points)
        {
            List<Point2> cleaned = new List<Point2>();
            if (points == null)
            {
                return cleaned;
            }

            foreach (Point2 point in points)
            {
                if (cleaned.Count == 0 || Point2.Distance(cleaned[cleaned.Count - 1], point) > 1e-8)
                {
                    cleaned.Add(point);
                }
            }

            if (cleaned.Count > 2 && Point2.Distance(cleaned[0], cleaned[cleaned.Count - 1]) <= 1e-8)
            {
                cleaned.RemoveAt(cleaned.Count - 1);
            }

            return cleaned;
        }
    }
}
