using System;
using System.Collections.Generic;
using System.Globalization;
using TextFramer.Core;
using TextFramer.Core.Geometry;

namespace TextFramer.Core.Tests
{
    internal static class Program
    {
        private static int _failures;

        private static void Main()
        {
            Console.WriteLine("TextFramer core tests");
            Console.WriteLine("---------------------");

            TestBounds();
            TestRectanglePadding();
            TestPaddingScalesWithTextHeight();
            TestAllShapes();
            TestRotatedSolver();
            TestEllipseContainsTextCorners();
            TestCircleContainsTextCorners();
            TestPillContainsTextCorners();
            TestLinkCodecRoundTrip();
            TestLinkXDataLength();
            TestLinkCodecRejectsBadData();
            TestStyleNormalization();
            TestShapeCatalog();
            TestPreview();
            TestNullTarget();

            Console.WriteLine();
            if (_failures == 0)
            {
                Console.WriteLine("All tests passed.");
                Environment.ExitCode = 0;
            }
            else
            {
                Console.WriteLine(_failures + " test(s) failed.");
                Environment.ExitCode = 1;
            }
        }

        private static void TestBounds()
        {
            List<Point2> points = new List<Point2>();
            points.Add(new Point2(-2.0, -3.0));
            points.Add(new Point2(4.0, 1.0));
            Bounds2 bounds = Bounds2.FromPoints(points);
            Check(Near(bounds.MinX, -2.0), "bounds min x");
            Check(Near(bounds.MinY, -3.0), "bounds min y");
            Check(Near(bounds.MaxX, 4.0), "bounds max x");
            Check(Near(bounds.MaxY, 1.0), "bounds max y");
            Check(Near(bounds.Width, 6.0), "bounds width");
            Check(Near(bounds.Height, 4.0), "bounds height");
            Check(Near(bounds.Center.X, 1.0) && Near(bounds.Center.Y, -1.0), "bounds center");
        }

        private static void TestRectanglePadding()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = FrameShape.Rectangle;
            style.PaddingFactor = 0.4;
            style.MatchTextRotation = true;

            FrameTarget target = new FrameTarget("TEST", 100.0, 10.0, 2.5, 0.0, new Point2(10.0, 20.0));
            FrameOutline outline = FrameLayoutEngine.Build(target, style);
            Bounds2 bounds = outline.GetBounds();

            Check(outline.Points.Count == 4, "rectangle has four vertices");
            Check(Near(outline.Padding, 1.0), "rectangle padding = factor * text height");
            Check(Near(bounds.Width, 102.0), "rectangle width includes padding");
            Check(Near(bounds.Height, 12.0), "rectangle height includes padding");
            Check(Near(bounds.Center.X, 10.0) && Near(bounds.Center.Y, 20.0), "rectangle is centered on text");
            Check(Math.Abs(PolygonMath.SignedArea(outline.LocalPoints)) > 1.0, "rectangle has area");
        }

        private static void TestPaddingScalesWithTextHeight()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = FrameShape.Rectangle;
            style.PaddingFactor = 0.4;

            FrameTarget small = new FrameTarget("SMALL", 40.0, 4.0, 2.0, 0.0, Point2.Zero);
            FrameTarget large = new FrameTarget("LARGE", 40.0, 4.0, 8.0, 0.0, Point2.Zero);

            FrameOutline smallOutline = FrameLayoutEngine.Build(small, style);
            FrameOutline largeOutline = FrameLayoutEngine.Build(large, style);

            Check(Near(smallOutline.Padding, 0.8), "small text padding");
            Check(Near(largeOutline.Padding, 3.2), "large text padding");
            Check(Near(largeOutline.GetBounds().Width - smallOutline.GetBounds().Width, 4.8), "frame grows with text height");
        }

        private static void TestAllShapes()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.PaddingFactor = 0.35;
            style.ShapeAmount = 40.0;

            FrameTarget target = new FrameTarget("SHAPE TEST", 60.0, 20.0, 2.0, 0.25, new Point2(3.0, 4.0));

            for (int i = 0; i < ShapeCatalog.All.Count; i++)
            {
                ShapeInfo info = ShapeCatalog.All[i];
                style.Shape = info.Shape;
                FrameOutline outline = FrameLayoutEngine.Build(target, style);

                Check(outline.Points.Count >= 3, info.Name + " has at least three vertices");
                Check(AllFinite(outline.Points), info.Name + " vertices are finite");
                Check(Math.Abs(PolygonMath.SignedArea(outline.Points)) > 1e-6, info.Name + " has non-zero area");
                Check(Near(outline.Center.X, 3.0) && Near(outline.Center.Y, 4.0), info.Name + " keeps the text center");
            }
        }

        private static void TestRotatedSolver()
        {
            double width;
            double height;

            RotatedBoundsSolver.Solve(100.0, 10.0, 0.0, out width, out height);
            Check(Near(width, 100.0) && Near(height, 10.0), "rotation 0 keeps local size");

            RotatedBoundsSolver.Solve(100.0, 10.0, Math.PI * 0.5, out width, out height);
            Check(Near(width, 10.0) && Near(height, 100.0), "rotation 90 swaps local size");

            RotatedBoundsSolver.Solve(100.0, 10.0, Math.PI * 0.25, out width, out height);
            Check(width > 0.0 && height > 0.0, "rotation 45 returns a positive box");
        }

        private static void TestEllipseContainsTextCorners()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = FrameShape.Ellipse;
            style.PaddingFactor = 0.35;

            FrameTarget target = new FrameTarget("WIDE TEXT", 100.0, 10.0, 2.0, 0.0, Point2.Zero);
            FrameOutline outline = FrameLayoutEngine.Build(target, style);

            Check(ContainsCorner(outline.LocalPoints, 50.0, 5.0), "ellipse contains top-right text corner");
            Check(ContainsCorner(outline.LocalPoints, -50.0, 5.0), "ellipse contains top-left text corner");
            Check(ContainsCorner(outline.LocalPoints, 50.0, -5.0), "ellipse contains bottom-right text corner");
            Check(ContainsCorner(outline.LocalPoints, -50.0, -5.0), "ellipse contains bottom-left text corner");
        }

        private static void TestCircleContainsTextCorners()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = FrameShape.Circle;
            style.PaddingFactor = 0.35;

            FrameTarget target = new FrameTarget("WIDE TEXT", 100.0, 10.0, 2.0, 0.0, Point2.Zero);
            FrameOutline outline = FrameLayoutEngine.Build(target, style);

            Check(ContainsCorner(outline.LocalPoints, 50.0, 5.0), "circle contains top-right text corner");
            Check(ContainsCorner(outline.LocalPoints, -50.0, 5.0), "circle contains top-left text corner");
        }

        private static void TestPillContainsTextCorners()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = FrameShape.Pill;
            style.PaddingFactor = 0.05;

            FrameTarget target = new FrameTarget("WIDE TEXT", 100.0, 10.0, 2.0, 0.0, Point2.Zero);
            FrameOutline outline = FrameLayoutEngine.Build(target, style);

            Check(ContainsCorner(outline.LocalPoints, 50.0, 5.0), "pill contains top-right text corner at low padding");
            Check(ContainsCorner(outline.LocalPoints, -50.0, 5.0), "pill contains top-left text corner at low padding");
            Check(ContainsCorner(outline.LocalPoints, 50.0, -5.0), "pill contains bottom-right text corner at low padding");
            Check(ContainsCorner(outline.LocalPoints, -50.0, -5.0), "pill contains bottom-left text corner at low padding");
        }

        private static void TestLinkCodecRoundTrip()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = FrameShape.Cloud;
            style.PaddingFactor = 0.42;
            style.ShapeAmount = 55.0;
            style.MatchTextRotation = false;
            style.ColorIndex = 5;
            style.LineWeightMm = 0.35;
            style.UseTextLayer = false;
            style.FrameLayer = "A|B";

            TextFrameLink link = new TextFrameLink("1A2B", style);
            string encoded = FrameLinkCodec.EncodeTextLink(link);

            TextFrameLink parsed;
            Check(FrameLinkCodec.TryParseTextLink(encoded, out parsed), "link decodes");
            Check(parsed.FrameHandle == "1A2B", "link frame handle round-trips");
            Check(parsed.Style.Shape == FrameShape.Cloud, "link shape round-trips");
            Check(Near(parsed.Style.PaddingFactor, 0.42), "link padding round-trips");
            Check(Near(parsed.Style.ShapeAmount, 55.0), "link amount round-trips");
            Check(parsed.Style.MatchTextRotation == false, "link rotation flag round-trips");
            Check(parsed.Style.ColorIndex == 5, "link color round-trips");
            Check(Near(parsed.Style.LineWeightMm, 0.35), "link line weight round-trips");
            Check(parsed.Style.UseTextLayer == false, "link layer flag round-trips");
            Check(parsed.Style.FrameLayer == "A_B", "link layer name is sanitized");
        }

        private static void TestLinkXDataLength()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.UseTextLayer = false;
            style.FrameLayer = new string('L', 300);

            TextFrameLink link = new TextFrameLink("FFFFFFFFFFFFFFFF", style);
            string encoded = FrameLinkCodec.EncodeTextLink(link);

            Check(style.FrameLayer.Length == 300, "encoding does not mutate the source style");
            Check(encoded.Length <= 255, "encoded link fits the XData limit (" + encoded.Length + " chars)");

            TextFrameLink parsed;
            Check(FrameLinkCodec.TryParseTextLink(encoded, out parsed), "link with a long layer decodes");
            Check(parsed.Style.FrameLayer.Length == FrameStyle.MaxLayerNameLength, "decoded layer is capped");
        }

        private static void TestLinkCodecRejectsBadData()
        {
            TextFrameLink link;
            Check(!FrameLinkCodec.TryParseTextLink(null, out link), "null link rejected");
            Check(!FrameLinkCodec.TryParseTextLink("", out link), "empty link rejected");
            Check(!FrameLinkCodec.TryParseTextLink("T1|ABC|99|0.3|30|1|256|-1|1|LAYER", out link), "bad shape rejected");
            Check(!FrameLinkCodec.TryParseTextLink("T2|ABC|0|0.3|30|1|256|-1|1|LAYER", out link), "bad version rejected");
        }

        private static void TestStyleNormalization()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            style.PaddingFactor = -2.0;
            style.ShapeAmount = 500.0;
            style.ColorIndex = 999;
            style.LineWeightMm = 9.0;
            style.FrameLayer = "   ";
            style.Normalize();

            Check(Near(style.PaddingFactor, 0.0), "padding clamps at zero");
            Check(Near(style.ShapeAmount, 100.0), "shape amount clamps at 100");
            Check(style.ColorIndex == 256, "invalid color becomes ByLayer");
            Check(Near(style.LineWeightMm, 2.11), "line weight clamps to the heaviest CAD weight");
            Check(style.FrameLayer == "TEXT-FRAME", "empty layer falls back to TEXT-FRAME");
        }

        private static void TestShapeCatalog()
        {
            Check(ShapeCatalog.All.Count == 8, "eight frame shapes are available");
            List<FrameShape> seen = new List<FrameShape>();
            for (int i = 0; i < ShapeCatalog.All.Count; i++)
            {
                FrameShape shape = ShapeCatalog.All[i].Shape;
                Check(!seen.Contains(shape), "shape " + shape + " appears once");
                seen.Add(shape);
                Check(ShapeCatalog.Get(shape).Shape == shape, "shape lookup returns " + shape);
            }
        }

        private static void TestPreview()
        {
            IList<Point2> preview = FrameLayoutEngine.BuildPreview(100.0, 30.0, 5.0, FrameShape.RoundedRectangle, 30.0);
            Check(preview != null && preview.Count >= 4, "preview outline is generated");
            Check(AllFinite(preview), "preview vertices are finite");
        }

        private static void TestNullTarget()
        {
            bool threw = false;
            try
            {
                FrameLayoutEngine.Build(null, FrameStyle.CreateDefault());
            }
            catch (ArgumentNullException)
            {
                threw = true;
            }

            Check(threw, "null target is rejected");
        }

        private static bool ContainsCorner(IList<Point2> polygon, double x, double y)
        {
            return PolygonMath.IsPointInsideOrOnBoundary(polygon, new Point2(x, y), 0.2);
        }

        private static bool AllFinite(IList<Point2> points)
        {
            for (int i = 0; i < points.Count; i++)
            {
                if (double.IsNaN(points[i].X) || double.IsInfinity(points[i].X) ||
                    double.IsNaN(points[i].Y) || double.IsInfinity(points[i].Y))
                {
                    return false;
                }
            }

            return true;
        }

        private static bool Near(double value, double expected)
        {
            return Math.Abs(value - expected) <= 1e-6;
        }

        private static void Check(bool condition, string message)
        {
            if (condition)
            {
                Console.WriteLine("ok   " + message);
            }
            else
            {
                _failures++;
                Console.WriteLine("FAIL " + message);
            }
        }
    }
}
