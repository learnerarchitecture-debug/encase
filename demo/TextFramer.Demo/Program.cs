using System;
using System.IO;
using System.Windows.Forms;
using TextFramer.Core;
using TextFramer.UI;
using FrameStyle = TextFramer.Core.FrameStyle;

namespace TextFramer.Demo
{
    internal static class Program
    {
        private static string LogPath
        {
            get { return Path.Combine(Path.GetTempPath(), "TextFramer.Demo.log"); }
        }

        [STAThread]
        private static void Main()
        {
            try
            {
                File.WriteAllText(LogPath, "start" + Environment.NewLine);
                Application.EnableVisualStyles();
                Application.SetCompatibleTextRenderingDefault(false);
                Application.ThreadException += delegate(object sender, System.Threading.ThreadExceptionEventArgs e)
                {
                    File.AppendAllText(LogPath, "thread exception: " + e.Exception + Environment.NewLine);
                };

                FrameStyle style = UserSettings.Load();
                File.AppendAllText(LogPath, "style loaded" + Environment.NewLine);
                using (FrameOptionsForm form = new FrameOptionsForm(style, "ROOM 101 - OFFICE", 3, 2.5))
                {
                    File.AppendAllText(LogPath, "form created" + Environment.NewLine);
                    form.Shown += delegate
                    {
                        File.AppendAllText(LogPath, "form shown" + Environment.NewLine);
                    };
                    Application.Run(form);
                    File.AppendAllText(LogPath, "form closed" + Environment.NewLine);
                }
            }
            catch (Exception ex)
            {
                File.AppendAllText(LogPath, "fatal: " + ex + Environment.NewLine);
                throw;
            }
        }
    }
}

