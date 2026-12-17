using System;

namespace TextFramer.Core
{
    /// <summary>
    /// Converts the axis-aligned world extents of a rotated text object into a
    /// tighter local text box. This keeps rotated frames from becoming needlessly
    /// oversized at common angles.
    /// </summary>
    public static class RotatedBoundsSolver
    {
        public static void Solve(double worldWidth, double worldHeight, double rotation, out double localWidth, out double localHeight)
        {
            double c = Math.Abs(Math.Cos(rotation));
            double s = Math.Abs(Math.Sin(rotation));
            double determinant = (c * c) - (s * s);

            if (Math.Abs(determinant) > 0.08)
            {
                double width = ((worldWidth * c) - (worldHeight * s)) / determinant;
                double height = ((worldHeight * c) - (worldWidth * s)) / determinant;

                if (width > 0.0 && height > 0.0)
                {
                    localWidth = width;
                    localHeight = height;
                    return;
                }
            }

            // At (or very near) 45 degrees the system is singular. Projecting the
            // AABB onto the text axes is conservative and always encloses the text.
            localWidth = (worldWidth * c) + (worldHeight * s);
            localHeight = (worldWidth * s) + (worldHeight * c);
        }
    }
}
