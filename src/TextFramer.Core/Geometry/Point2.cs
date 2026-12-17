using System;

namespace TextFramer.Core.Geometry
{
    /// <summary>
    /// A lightweight, CAD-independent 2D point. Coordinates are in drawing units.
    /// </summary>
    public struct Point2
    {
        public readonly double X;
        public readonly double Y;

        public Point2(double x, double y)
        {
            X = x;
            Y = y;
        }

        public static Point2 Zero
        {
            get { return new Point2(0.0, 0.0); }
        }

        public double Length
        {
            get { return Math.Sqrt((X * X) + (Y * Y)); }
        }

        public Point2 Rotate(double radians)
        {
            double c = Math.Cos(radians);
            double s = Math.Sin(radians);
            return new Point2((X * c) - (Y * s), (X * s) + (Y * c));
        }

        public Point2 Add(Point2 other)
        {
            return new Point2(X + other.X, Y + other.Y);
        }

        public Point2 Subtract(Point2 other)
        {
            return new Point2(X - other.X, Y - other.Y);
        }

        public Point2 Scale(double factor)
        {
            return new Point2(X * factor, Y * factor);
        }

        public static double Distance(Point2 a, Point2 b)
        {
            double dx = a.X - b.X;
            double dy = a.Y - b.Y;
            return Math.Sqrt((dx * dx) + (dy * dy));
        }

        public static Point2 operator +(Point2 a, Point2 b)
        {
            return new Point2(a.X + b.X, a.Y + b.Y);
        }

        public static Point2 operator -(Point2 a, Point2 b)
        {
            return new Point2(a.X - b.X, a.Y - b.Y);
        }

        public static Point2 operator *(Point2 a, double factor)
        {
            return new Point2(a.X * factor, a.Y * factor);
        }

        public override string ToString()
        {
            return X.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture) + ", " +
                   Y.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture);
        }
    }
}
