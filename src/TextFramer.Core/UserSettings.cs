using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;

namespace TextFramer.Core
{
    /// <summary>
    /// Stores the last-used style under %APPDATA%\TextFramer\settings.ini.
    /// No registry access is required and no CAD API is used.
    /// </summary>
    public static class UserSettings
    {
        private const string FileName = "settings.ini";

        public static string SettingsDirectory
        {
            get
            {
                string appData = Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData);
                if (string.IsNullOrEmpty(appData))
                {
                    appData = Path.GetTempPath();
                }

                return Path.Combine(appData, "TextFramer");
            }
        }

        public static string SettingsPath
        {
            get { return Path.Combine(SettingsDirectory, FileName); }
        }

        public static FrameStyle Load()
        {
            FrameStyle style = FrameStyle.CreateDefault();
            try
            {
                string path = SettingsPath;
                if (!File.Exists(path))
                {
                    return style;
                }

                Dictionary<string, string> values = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
                string[] lines = File.ReadAllLines(path, Encoding.UTF8);
                for (int i = 0; i < lines.Length; i++)
                {
                    string line = lines[i];
                    if (string.IsNullOrEmpty(line) || line.StartsWith("#", StringComparison.Ordinal))
                    {
                        continue;
                    }

                    int separator = line.IndexOf('=');
                    if (separator <= 0)
                    {
                        continue;
                    }

                    string key = line.Substring(0, separator).Trim();
                    string value = line.Substring(separator + 1).Trim();
                    values[key] = value;
                }

                string text;
                int intValue;
                double doubleValue;

                if (values.TryGetValue("Shape", out text) &&
                    int.TryParse(text, NumberStyles.Integer, CultureInfo.InvariantCulture, out intValue) &&
                    Enum.IsDefined(typeof(FrameShape), intValue))
                {
                    style.Shape = (FrameShape)intValue;
                }

                if (values.TryGetValue("PaddingFactor", out text) &&
                    double.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out doubleValue))
                {
                    style.PaddingFactor = doubleValue;
                }

                if (values.TryGetValue("ShapeAmount", out text) &&
                    double.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out doubleValue))
                {
                    style.ShapeAmount = doubleValue;
                }

                if (values.TryGetValue("MatchTextRotation", out text))
                {
                    style.MatchTextRotation = text != "0";
                }

                if (values.TryGetValue("ColorIndex", out text) &&
                    int.TryParse(text, NumberStyles.Integer, CultureInfo.InvariantCulture, out intValue))
                {
                    style.ColorIndex = intValue;
                }

                if (values.TryGetValue("LineWeightMm", out text) &&
                    double.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out doubleValue))
                {
                    style.LineWeightMm = doubleValue;
                }

                if (values.TryGetValue("UseTextLayer", out text))
                {
                    style.UseTextLayer = text != "0";
                }

                if (values.TryGetValue("FrameLayer", out text) && !string.IsNullOrEmpty(text))
                {
                    style.FrameLayer = text;
                }

                style.Normalize();
                return style;
            }
            catch
            {
                return FrameStyle.CreateDefault();
            }
        }

        public static void Save(FrameStyle style)
        {
            if (style == null)
            {
                return;
            }

            try
            {
                FrameStyle normalized = style.Clone();
                normalized.Normalize();
                Directory.CreateDirectory(SettingsDirectory);

                StringBuilder builder = new StringBuilder();
                builder.AppendLine("# Text Framer settings");
                builder.AppendLine("Shape=" + ((int)normalized.Shape).ToString(CultureInfo.InvariantCulture));
                builder.AppendLine("PaddingFactor=" + normalized.PaddingFactor.ToString("R", CultureInfo.InvariantCulture));
                builder.AppendLine("ShapeAmount=" + normalized.ShapeAmount.ToString("R", CultureInfo.InvariantCulture));
                builder.AppendLine("MatchTextRotation=" + (normalized.MatchTextRotation ? "1" : "0"));
                builder.AppendLine("ColorIndex=" + normalized.ColorIndex.ToString(CultureInfo.InvariantCulture));
                builder.AppendLine("LineWeightMm=" + normalized.LineWeightMm.ToString("R", CultureInfo.InvariantCulture));
                builder.AppendLine("UseTextLayer=" + (normalized.UseTextLayer ? "1" : "0"));
                builder.AppendLine("FrameLayer=" + (normalized.FrameLayer ?? "TEXT-FRAME"));
                File.WriteAllText(SettingsPath, builder.ToString(), Encoding.UTF8);
            }
            catch
            {
                // Settings are a convenience; a read-only profile must never break the command.
            }
        }
    }
}
