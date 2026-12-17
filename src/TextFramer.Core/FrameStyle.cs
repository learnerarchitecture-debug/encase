using System;
using TextFramer.Core.Geometry;

namespace TextFramer.Core
{
    /// <summary>
    /// Persistent frame appearance and sizing settings.
    /// Padding is expressed as a multiple of the text height, which is what makes
    /// every frame scale automatically when the text size changes.
    /// </summary>
    public sealed class FrameStyle
    {
        // XData strings are limited to 255 characters. The serialized link adds
        // about 90 characters of handles and numbers, so keep the stored layer
        // name short enough that the whole link always fits.
        public const int MaxLayerNameLength = 128;

        public FrameShape Shape { get; set; }
        public double PaddingFactor { get; set; }
        public double ShapeAmount { get; set; }
        public bool MatchTextRotation { get; set; }
        public int ColorIndex { get; set; }
        public double LineWeightMm { get; set; }
        public bool UseTextLayer { get; set; }
        public string FrameLayer { get; set; }

        public FrameStyle()
        {
            Shape = FrameShape.Rectangle;
            PaddingFactor = 0.35;
            ShapeAmount = 35.0;
            MatchTextRotation = true;
            ColorIndex = 256;
            LineWeightMm = -1.0;
            UseTextLayer = true;
            FrameLayer = "TEXT-FRAME";
        }

        public static FrameStyle CreateDefault()
        {
            return new FrameStyle();
        }

        public FrameStyle Clone()
        {
            FrameStyle copy = new FrameStyle();
            copy.Shape = Shape;
            copy.PaddingFactor = PaddingFactor;
            copy.ShapeAmount = ShapeAmount;
            copy.MatchTextRotation = MatchTextRotation;
            copy.ColorIndex = ColorIndex;
            copy.LineWeightMm = LineWeightMm;
            copy.UseTextLayer = UseTextLayer;
            copy.FrameLayer = FrameLayer;
            return copy;
        }

        public void Normalize()
        {
            if (!Enum.IsDefined(typeof(FrameShape), Shape))
            {
                Shape = FrameShape.Rectangle;
            }

            PaddingFactor = PolygonMath.Clamp(PaddingFactor, 0.0, 5.0);
            ShapeAmount = PolygonMath.Clamp(ShapeAmount, 0.0, 100.0);

            if (ColorIndex < 1 || ColorIndex > 256)
            {
                ColorIndex = 256;
            }

            if (LineWeightMm < 0.0)
            {
                LineWeightMm = -1.0;
            }
            else
            {
                LineWeightMm = PolygonMath.Clamp(LineWeightMm, 0.0, 2.11);
            }

            if (string.IsNullOrEmpty(FrameLayer))
            {
                FrameLayer = "TEXT-FRAME";
            }
            else
            {
                FrameLayer = FrameLayer.Trim();
                if (FrameLayer.Length == 0)
                {
                    FrameLayer = "TEXT-FRAME";
                }
                else if (FrameLayer.Length > MaxLayerNameLength)
                {
                    FrameLayer = FrameLayer.Substring(0, MaxLayerNameLength).TrimEnd();
                }
            }
        }
    }
}
