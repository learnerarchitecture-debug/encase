using System;
using System.Collections.Generic;
using System.Drawing;

namespace TextFramer.UI
{
    public sealed class ColorOption
    {
        public string Name { get; private set; }
        public int Aci { get; private set; }
        public Color PreviewColor { get; private set; }

        public ColorOption(string name, int aci)
        {
            Name = name;
            Aci = aci;
            PreviewColor = Theme.ColorForAci(aci);
        }

        public override string ToString()
        {
            return Name;
        }
    }

    public sealed class LineWeightOption
    {
        public string Name { get; private set; }
        public double Millimeters { get; private set; }

        public LineWeightOption(string name, double millimeters)
        {
            Name = name;
            Millimeters = millimeters;
        }

        public override string ToString()
        {
            return Name;
        }
    }

    public static class CadPalette
    {
        private static readonly ColorOption[] ColorItems = new ColorOption[]
        {
            new ColorOption("By layer", 256),
            new ColorOption("White / black", 7),
            new ColorOption("Red", 1),
            new ColorOption("Yellow", 2),
            new ColorOption("Green", 3),
            new ColorOption("Cyan", 4),
            new ColorOption("Blue", 5),
            new ColorOption("Magenta", 6),
            new ColorOption("Grey", 8),
            new ColorOption("Light grey", 9)
        };

        private static readonly LineWeightOption[] LineWeightItems = new LineWeightOption[]
        {
            new LineWeightOption("By layer", -1.0),
            new LineWeightOption("0.09 mm", 0.09),
            new LineWeightOption("0.13 mm", 0.13),
            new LineWeightOption("0.15 mm", 0.15),
            new LineWeightOption("0.18 mm", 0.18),
            new LineWeightOption("0.20 mm", 0.20),
            new LineWeightOption("0.25 mm", 0.25),
            new LineWeightOption("0.30 mm", 0.30),
            new LineWeightOption("0.35 mm", 0.35),
            new LineWeightOption("0.40 mm", 0.40),
            new LineWeightOption("0.50 mm", 0.50),
            new LineWeightOption("0.60 mm", 0.60),
            new LineWeightOption("0.70 mm", 0.70),
            new LineWeightOption("0.80 mm", 0.80),
            new LineWeightOption("1.00 mm", 1.00),
            new LineWeightOption("1.20 mm", 1.20),
            new LineWeightOption("1.40 mm", 1.40),
            new LineWeightOption("2.00 mm", 2.00)
        };

        public static IList<ColorOption> Colors
        {
            get { return ColorItems; }
        }

        public static IList<LineWeightOption> LineWeights
        {
            get { return LineWeightItems; }
        }

        public static ColorOption FindColor(int aci)
        {
            for (int i = 0; i < ColorItems.Length; i++)
            {
                if (ColorItems[i].Aci == aci)
                {
                    return ColorItems[i];
                }
            }

            return ColorItems[0];
        }

        public static LineWeightOption FindLineWeight(double millimeters)
        {
            for (int i = 0; i < LineWeightItems.Length; i++)
            {
                if (Math.Abs(LineWeightItems[i].Millimeters - millimeters) < 0.001)
                {
                    return LineWeightItems[i];
                }
            }

            return LineWeightItems[0];
        }
    }
}
