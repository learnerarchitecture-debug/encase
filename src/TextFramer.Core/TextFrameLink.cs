using System;
using System.Collections.Generic;
using System.Globalization;

namespace TextFramer.Core
{
    /// <summary>
    /// Persistent link stored on a text object. The frame handle points at the
    /// polyline that belongs to this text; the style is copied onto the text so
    /// automatic updates can rebuild the frame without any external database.
    /// </summary>
    public sealed class TextFrameLink
    {
        public string FrameHandle { get; set; }
        public FrameStyle Style { get; set; }

        public TextFrameLink()
        {
            FrameHandle = string.Empty;
            Style = FrameStyle.CreateDefault();
        }

        public TextFrameLink(string frameHandle, FrameStyle style)
        {
            FrameHandle = frameHandle ?? string.Empty;
            Style = (style ?? FrameStyle.CreateDefault()).Clone();
        }
    }

    public static class FrameLinkCodec
    {
        public const string TextAppName = "TEXTFRAMER";
        public const string FrameAppName = "TEXTFRAMER_FRAME";

        public static string EncodeTextLink(TextFrameLink link)
        {
            if (link == null)
            {
                throw new ArgumentNullException("link");
            }

            FrameStyle style = (link.Style ?? FrameStyle.CreateDefault()).Clone();
            style.Normalize();
            string layer = (style.FrameLayer ?? "TEXT-FRAME").Replace('|', '_').Replace('\r', '_').Replace('\n', '_');

            return string.Join("|", new string[]
            {
                "T1",
                link.FrameHandle ?? string.Empty,
                ((int)style.Shape).ToString(CultureInfo.InvariantCulture),
                style.PaddingFactor.ToString("R", CultureInfo.InvariantCulture),
                style.ShapeAmount.ToString("R", CultureInfo.InvariantCulture),
                style.MatchTextRotation ? "1" : "0",
                style.ColorIndex.ToString(CultureInfo.InvariantCulture),
                style.LineWeightMm.ToString("R", CultureInfo.InvariantCulture),
                style.UseTextLayer ? "1" : "0",
                layer
            });
        }

        public static bool TryParseTextLink(string data, out TextFrameLink link)
        {
            link = null;
            if (string.IsNullOrEmpty(data))
            {
                return false;
            }

            string[] parts = data.Split('|');
            if (parts.Length < 10 || parts[0] != "T1")
            {
                return false;
            }

            int shapeValue;
            int colorValue;
            double padding;
            double amount;
            double lineWeight;
            if (!int.TryParse(parts[2], NumberStyles.Integer, CultureInfo.InvariantCulture, out shapeValue) ||
                !double.TryParse(parts[3], NumberStyles.Float, CultureInfo.InvariantCulture, out padding) ||
                !double.TryParse(parts[4], NumberStyles.Float, CultureInfo.InvariantCulture, out amount) ||
                !int.TryParse(parts[6], NumberStyles.Integer, CultureInfo.InvariantCulture, out colorValue) ||
                !double.TryParse(parts[7], NumberStyles.Float, CultureInfo.InvariantCulture, out lineWeight))
            {
                return false;
            }

            if (!Enum.IsDefined(typeof(FrameShape), shapeValue))
            {
                return false;
            }

            FrameStyle style = FrameStyle.CreateDefault();
            style.Shape = (FrameShape)shapeValue;
            style.PaddingFactor = padding;
            style.ShapeAmount = amount;
            style.MatchTextRotation = parts[5] != "0";
            style.ColorIndex = colorValue;
            style.LineWeightMm = lineWeight;
            style.UseTextLayer = parts[8] != "0";
            style.FrameLayer = parts[9];
            style.Normalize();

            link = new TextFrameLink(parts[1], style);
            return true;
        }

        public static string EncodeFrameOwner(string textHandle)
        {
            return "F1|" + (textHandle ?? string.Empty);
        }

        public static bool TryParseFrameOwner(string data, out string textHandle)
        {
            textHandle = string.Empty;
            if (string.IsNullOrEmpty(data))
            {
                return false;
            }

            string[] parts = data.Split('|');
            if (parts.Length < 2 || parts[0] != "F1")
            {
                return false;
            }

            textHandle = parts[1] ?? string.Empty;
            return true;
        }
    }
}
