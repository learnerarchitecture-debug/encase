using System;
using System.Collections.Generic;
using TextFramer.Core.Geometry;

namespace TextFramer.Core
{
    /// <summary>
    /// Creates the local, centered outline for each supported shape.
    /// All returned polygons are closed by the consumer, not by duplicating the
    /// first point at the end.
    /// </summary>
    internal static class FrameShapes
    {
        private const double TwoPi = Math.PI * 2.0;
        private const double RoundedCornerFactor = 3.4142135623730951; // 1 / (1 - 1/sqrt(2))

        public static List<Point2> Build(FrameShape shape, double innerWidth, double innerHeight, double padding, double amount)
        {
            double innerHalfWidth = Math.Max(innerWidth, 1e-9) * 0.5;
            double innerHalfHeight = Math.Max(innerHeight, 1e-9) * 0.5;
            double pad = Math.Max(0.0, padding);
            double halfWidth = innerHalfWidth + pad;
            double halfHeight = innerHalfHeight + pad;
            double normalizedAmount = PolygonMath.Clamp(amount, 0.0, 100.0) / 100.0;

            List<Point2> points;
            switch (shape)
            {
                case FrameShape.RoundedRectangle:
                    points = BuildRoundedRectangle(halfWidth, halfHeight, pad, normalizedAmount);
                    break;
                case FrameShape.ChamferedRectangle:
                    points = BuildChamferedRectangle(halfWidth, halfHeight, pad, normalizedAmount);
                    break;
                case FrameShape.Pill:
                    // A full stadium can cut the corners of a wide text box when
                    // the padding is small. Use the rounded-rectangle builder at
                    // maximum radius: it is a true pill when the padding allows,
                    // and caps the radius so the text stays enclosed otherwise.
                    points = BuildRoundedRectangle(halfWidth, halfHeight, pad, 1.0);
                    break;
                case FrameShape.Ellipse:
                    points = BuildEllipse(innerHalfWidth, innerHalfHeight, pad);
                    break;
                case FrameShape.Circle:
                    points = BuildCircle(innerHalfWidth, innerHalfHeight, pad);
                    break;
                case FrameShape.Tag:
                    points = BuildTag(halfWidth, halfHeight, innerHalfWidth, innerHalfHeight, pad, normalizedAmount);
                    break;
                case FrameShape.Cloud:
                    points = BuildCloud(halfWidth, halfHeight, normalizedAmount);
                    break;
                default:
                    points = BuildRectangle(halfWidth, halfHeight);
                    break;
            }

            return PolygonMath.CleanClosedPolygon(points);
        }

        private static List<Point2> BuildRectangle(double halfWidth, double halfHeight)
        {
            return new List<Point2>
            {
                new Point2(-halfWidth, -halfHeight),
                new Point2(halfWidth, -halfHeight),
                new Point2(halfWidth, halfHeight),
                new Point2(-halfWidth, halfHeight)
            };
        }

        private static List<Point2> BuildRoundedRectangle(double halfWidth, double halfHeight, double padding, double amount)
        {
            double maximumRadius = Math.Min(halfWidth, halfHeight);
            if (padding > 0.0)
            {
                // This cap guarantees the rounded corners never cut through the
                // text's own bounding rectangle.
                maximumRadius = Math.Min(maximumRadius, padding * RoundedCornerFactor);
            }
            else
            {
                maximumRadius = 0.0;
            }

            double radius = Math.Min(maximumRadius, Math.Min(halfWidth, halfHeight) * amount);
            if (radius <= 1e-9)
            {
                return BuildRectangle(halfWidth, halfHeight);
            }

            List<Point2> points = new List<Point2>();
            points.Add(new Point2(-halfWidth + radius, -halfHeight));
            points.Add(new Point2(halfWidth - radius, -halfHeight));
            AppendArc(points, new Point2(halfWidth - radius, -halfHeight + radius), radius, -Math.PI * 0.5, 0.0, 8);
            points.Add(new Point2(halfWidth, halfHeight - radius));
            AppendArc(points, new Point2(halfWidth - radius, halfHeight - radius), radius, 0.0, Math.PI * 0.5, 8);
            points.Add(new Point2(-halfWidth + radius, halfHeight));
            AppendArc(points, new Point2(-halfWidth + radius, halfHeight - radius), radius, Math.PI * 0.5, Math.PI, 8);
            points.Add(new Point2(-halfWidth, -halfHeight + radius));
            AppendArc(points, new Point2(-halfWidth + radius, -halfHeight + radius), radius, Math.PI, Math.PI * 1.5, 8);
            return points;
        }

        private static List<Point2> BuildChamferedRectangle(double halfWidth, double halfHeight, double padding, double amount)
        {
            double maximumChamfer = Math.Min(halfWidth, halfHeight);
            if (padding > 0.0)
            {
                maximumChamfer = Math.Min(maximumChamfer, padding * 2.0);
            }
            else
            {
                maximumChamfer = 0.0;
            }

            double chamfer = Math.Min(maximumChamfer, Math.Min(halfWidth, halfHeight) * amount);
            if (chamfer <= 1e-9)
            {
                return BuildRectangle(halfWidth, halfHeight);
            }

            return new List<Point2>
            {
                new Point2(-halfWidth + chamfer, -halfHeight),
                new Point2(halfWidth - chamfer, -halfHeight),
                new Point2(halfWidth, -halfHeight + chamfer),
                new Point2(halfWidth, halfHeight - chamfer),
                new Point2(halfWidth - chamfer, halfHeight),
                new Point2(-halfWidth + chamfer, halfHeight),
                new Point2(-halfWidth, halfHeight - chamfer),
                new Point2(-halfWidth, -halfHeight + chamfer)
            };
        }

        private static List<Point2> BuildEllipse(double innerHalfWidth, double innerHalfHeight, double padding)
        {
            double halfWidth = innerHalfWidth + padding;
            double halfHeight = innerHalfHeight + padding;

            // An ellipse with those axes can still clip the corners of the text
            // box. Grow both axes uniformly until the box corners are inside.
            if (halfWidth > 1e-9 && halfHeight > 1e-9)
            {
                double x = innerHalfWidth / halfWidth;
                double y = innerHalfHeight / halfHeight;
                double required = Math.Sqrt((x * x) + (y * y));
                if (required > 1.0)
                {
                    halfWidth *= required;
                    halfHeight *= required;
                }
            }

            const int segments = 72;
            List<Point2> points = new List<Point2>(segments);
            for (int i = 0; i < segments; i++)
            {
                double angle = (TwoPi * i) / segments;
                points.Add(new Point2(halfWidth * Math.Cos(angle), halfHeight * Math.Sin(angle)));
            }

            return points;
        }

        private static List<Point2> BuildCircle(double innerHalfWidth, double innerHalfHeight, double padding)
        {
            double radius = Math.Sqrt((innerHalfWidth * innerHalfWidth) + (innerHalfHeight * innerHalfHeight)) + padding;
            const int segments = 72;
            List<Point2> points = new List<Point2>(segments);
            for (int i = 0; i < segments; i++)
            {
                double angle = (TwoPi * i) / segments;
                points.Add(new Point2(radius * Math.Cos(angle), radius * Math.Sin(angle)));
            }

            return points;
        }

        private static List<Point2> BuildTag(
            double halfWidth,
            double halfHeight,
            double innerHalfWidth,
            double innerHalfHeight,
            double padding,
            double amount)
        {
            double desiredInset = Math.Min(halfHeight, halfWidth * 0.5) * amount;
            double maximumInset = halfWidth * 0.45;

            if (padding > 0.0 && innerHalfHeight > 1e-9)
            {
                // Keep the slanted ends outside the text corners.
                maximumInset = Math.Min(maximumInset, (halfHeight * padding) / innerHalfHeight);
            }
            else
            {
                maximumInset = 0.0;
            }

            maximumInset = Math.Min(maximumInset, halfHeight * 0.95);
            double inset = Math.Min(desiredInset, maximumInset);
            if (inset <= 1e-9)
            {
                return BuildRectangle(halfWidth, halfHeight);
            }

            return new List<Point2>
            {
                new Point2(-halfWidth, 0.0),
                new Point2(-halfWidth + inset, -halfHeight),
                new Point2(halfWidth - inset, -halfHeight),
                new Point2(halfWidth, 0.0),
                new Point2(halfWidth - inset, halfHeight),
                new Point2(-halfWidth + inset, halfHeight)
            };
        }

        private static List<Point2> BuildCloud(double halfWidth, double halfHeight, double amount)
        {
            double minimumDimension = Math.Min(halfWidth, halfHeight) * 2.0;
            double targetBumpLength = minimumDimension * (0.22 + (0.28 * amount));
            if (targetBumpLength <= 1e-9)
            {
                targetBumpLength = Math.Max(minimumDimension * 0.2, 1e-6);
            }

            List<Point2> points = new List<Point2>();
            points.Add(new Point2(-halfWidth, -halfHeight));

            AddCloudEdge(points, new Point2(-halfWidth, -halfHeight), new Point2(halfWidth, -halfHeight),
                new Point2(0.0, -1.0), targetBumpLength);
            AddCloudEdge(points, new Point2(halfWidth, -halfHeight), new Point2(halfWidth, halfHeight),
                new Point2(1.0, 0.0), targetBumpLength);
            AddCloudEdge(points, new Point2(halfWidth, halfHeight), new Point2(-halfWidth, halfHeight),
                new Point2(0.0, 1.0), targetBumpLength);
            AddCloudEdge(points, new Point2(-halfWidth, halfHeight), new Point2(-halfWidth, -halfHeight),
                new Point2(-1.0, 0.0), targetBumpLength);

            return points;
        }

        private static void AddCloudEdge(List<Point2> points, Point2 start, Point2 end, Point2 outward, double targetBumpLength)
        {
            double edgeLength = Point2.Distance(start, end);
            int count = (int)Math.Round(edgeLength / Math.Max(targetBumpLength, 1e-6));
            if (count < 2)
            {
                count = 2;
            }
            else if (count > 9)
            {
                count = 9;
            }

            for (int i = 0; i < count; i++)
            {
                double t0 = (double)i / count;
                double t1 = (double)(i + 1) / count;
                Point2 segmentStart = new Point2(
                    start.X + ((end.X - start.X) * t0),
                    start.Y + ((end.Y - start.Y) * t0));
                Point2 segmentEnd = new Point2(
                    start.X + ((end.X - start.X) * t1),
                    start.Y + ((end.Y - start.Y) * t1));

                AppendScallop(points, segmentStart, segmentEnd, outward, 7);
            }
        }

        private static void AppendScallop(List<Point2> points, Point2 start, Point2 end, Point2 outward, int segments)
        {
            Point2 center = new Point2((start.X + end.X) * 0.5, (start.Y + end.Y) * 0.5);
            double radius = Point2.Distance(start, end) * 0.5;
            if (radius <= 1e-9)
            {
                return;
            }

            double startAngle = Math.Atan2(start.Y - center.Y, start.X - center.X);
            double endAngle = Math.Atan2(end.Y - center.Y, end.X - center.X);
            double counterClockwiseDelta = NormalizePositive(endAngle - startAngle);
            double midpointAngle = startAngle + (counterClockwiseDelta * 0.5);
            Point2 midpointDirection = new Point2(Math.Cos(midpointAngle), Math.Sin(midpointAngle));

            bool counterClockwise = ((midpointDirection.X * outward.X) + (midpointDirection.Y * outward.Y)) >= 0.0;
            double delta = counterClockwise ? counterClockwiseDelta : -NormalizePositive(startAngle - endAngle);

            for (int i = 1; i <= segments; i++)
            {
                double angle = startAngle + (delta * ((double)i / segments));
                points.Add(new Point2(
                    center.X + (radius * Math.Cos(angle)),
                    center.Y + (radius * Math.Sin(angle))));
            }
        }

        private static void AppendArc(List<Point2> points, Point2 center, double radius, double startAngle, double endAngle, int segments)
        {
            for (int i = 1; i <= segments; i++)
            {
                double angle = startAngle + ((endAngle - startAngle) * ((double)i / segments));
                points.Add(new Point2(
                    center.X + (radius * Math.Cos(angle)),
                    center.Y + (radius * Math.Sin(angle))));
            }
        }

        private static double NormalizePositive(double radians)
        {
            while (radians < 0.0)
            {
                radians += TwoPi;
            }

            while (radians >= TwoPi)
            {
                radians -= TwoPi;
            }

            return radians;
        }
    }
}
