using System;
using System.Windows.Forms;

namespace MarinaApp
{
    internal static class Program
    {
        [STAThread]
        private static void Main(string[] args)
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            string start = "panel";
            if (args != null && args.Length > 0)
            {
                start = args[0].TrimStart('-');
                if (start.StartsWith("tab=", StringComparison.OrdinalIgnoreCase))
                    start = start.Substring(4);
            }

            Application.Run(new MainForm(start));
        }
    }
}
