using System;
using System.Collections.Generic;
using TextFramer.Core.Geometry;

namespace TextFramer.Core
{
    public static class FrameLayoutEngine
    {
        /// <summary>
        /// Builds a frame around a text target using the supplied style.
        /// </summary>
        public static FrameOutline Build(FrameTarget target, FrameStyle style)
        {
            if (target == null)
            {
                throw new ArgumentNullException("target");
            }

            FrameStyle effectiveStyle = (style ?? FrameStyle.CreateDefault()).Clone();
            effectiveStyle.Normalize();

            double rotation = effectiveStyle.MatchTextRotation
                ? PolygonMath.NormalizeAngle(target.Rotation)
                : 0.0;

            double localWidth = target.WorldWidth;
            double localHeight = target.WorldHeight;

            if (effectiveStyle.MatchTextRotation)
            {
                RotatedBoundsSolver.Solve(target.WorldWidth, target.WorldHeight, rotation, out localWidth, out localHeight);
            }

            if (localWidth <= 1e-9)
            {
                localWidth = Math.Max(target.WorldWidth, 1e-9);
            }

            if (localHeight <= 1e-9)
            {
                localHeight = Math.Max(target.WorldHeight, 1e-9);
            }

            double textHeight = target.TextHeight;
            if (textHeight <= 1e-9)
            {
                textHeight = Math.Max(localHeight, Math.Max(localWidth * 0.25, 0.1));
            }

            double padding = Math.Max(0.0, effectiveStyle.PaddingFactor * textHeight);
            List<Point2> localPoints = FrameShapes.Build(
                effectiveStyle.Shape,
                localWidth,
                localHeight,
                padding,
                effectiveStyle.ShapeAmount);

            List<Point2> worldPoints = new List<Point2>(localPoints.Count);
            for (int i = 0; i < localPoints.Count; i++)
            {
                Point2 rotated = localPoints[i].Rotate(rotation);
                worldPoints.Add(rotated.Add(target.Center));
            }

            return new FrameOutline(
                effectiveStyle.Shape,
                localPoints,
                worldPoints,
                target.Center,
                rotation,
                padding,
                localWidth,
                localHeight);
        }

        /// <summary>
        /// Builds a centered preview outline in screen pixels. No CAD objects are involved.
        /// </summary>
        public static IList<Point2> BuildPreview(
            double textWidth,
            double textHeight,
            double padding,
            FrameShape shape,
            double shapeAmount)
        {
            return FrameShapes.Build(shape, textWidth, textHeight, padding, shapeAmount);
        }
    }
}
