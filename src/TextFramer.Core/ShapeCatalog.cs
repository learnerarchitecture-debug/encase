using System.Collections.Generic;

namespace TextFramer.Core
{
    public sealed class ShapeInfo
    {
        public FrameShape Shape { get; private set; }
        public string Name { get; private set; }
        public string Description { get; private set; }
        public bool UsesAmount { get; private set; }
        public string AmountLabel { get; private set; }

        public ShapeInfo(FrameShape shape, string name, string description, bool usesAmount, string amountLabel)
        {
            Shape = shape;
            Name = name;
            Description = description;
            UsesAmount = usesAmount;
            AmountLabel = amountLabel;
        }
    }

    public static class ShapeCatalog
    {
        private static readonly ShapeInfo[] Items = new ShapeInfo[]
        {
            new ShapeInfo(FrameShape.Rectangle, "Rectangle", "Clean box around the text.", false, ""),
            new ShapeInfo(FrameShape.RoundedRectangle, "Rounded", "Soft corners with a live corner radius.", true, "Corner radius"),
            new ShapeInfo(FrameShape.ChamferedRectangle, "Chamfer", "Cut corners for a technical look.", true, "Chamfer size"),
            new ShapeInfo(FrameShape.Pill, "Pill", "Fully rounded ends for labels and tags.", false, ""),
            new ShapeInfo(FrameShape.Ellipse, "Ellipse", "Oval frame that follows the text aspect ratio.", false, ""),
            new ShapeInfo(FrameShape.Circle, "Circle", "Circular badge around the whole text.", false, ""),
            new ShapeInfo(FrameShape.Tag, "Tag", "Pointed label shape with adjustable ends.", true, "Point depth"),
            new ShapeInfo(FrameShape.Cloud, "Cloud", "Scalloped revision-cloud outline.", true, "Scallop size")
        };

        public static IList<ShapeInfo> All
        {
            get { return Items; }
        }

        public static ShapeInfo Get(FrameShape shape)
        {
            for (int i = 0; i < Items.Length; i++)
            {
                if (Items[i].Shape == shape)
                {
                    return Items[i];
                }
            }

            return Items[0];
        }
    }
}
