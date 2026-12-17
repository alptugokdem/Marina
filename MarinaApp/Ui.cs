using System;
using System.Drawing;
using System.Globalization;
using System.Windows.Forms;

namespace MarinaApp
{
    /// <summary>Uygulama genelinde ortak renk, font ve kontrol yardımcıları.</summary>
    public static class Ui
    {
        public static readonly Color SidebarBg = Color.FromArgb(15, 23, 42);
        public static readonly Color SidebarButton = Color.FromArgb(30, 41, 59);
        public static readonly Color SidebarHover = Color.FromArgb(51, 65, 85);
        public static readonly Color Primary = Color.FromArgb(13, 148, 136);
        public static readonly Color PrimaryHover = Color.FromArgb(15, 118, 110);
        public static readonly Color Surface = Color.FromArgb(248, 250, 252);
        public static readonly Color CardBg = Color.White;
        public static readonly Color TextDark = Color.FromArgb(15, 23, 42);
        public static readonly Color TextMuted = Color.FromArgb(100, 116, 139);
        public static readonly Color BorderColor = Color.FromArgb(226, 232, 240);
        public static readonly Color Danger = Color.FromArgb(220, 38, 38);
        public static readonly Color Warning = Color.FromArgb(217, 119, 6);
        public static readonly Color Success = Color.FromArgb(22, 163, 74);

        public static readonly Font FontRegular = new Font("Segoe UI", 9.5f, FontStyle.Regular);
        public static readonly Font FontBold = new Font("Segoe UI", 9.5f, FontStyle.Bold);
        public static readonly Font FontTitle = new Font("Segoe UI", 18f, FontStyle.Bold);
        public static readonly Font FontSubtitle = new Font("Segoe UI", 9.5f, FontStyle.Regular);

        public static Label MakeLabel(string text, float size, FontStyle style, Color color)
        {
            return new Label
            {
                Text = text,
                AutoSize = true,
                Font = new Font("Segoe UI", size, style),
                ForeColor = color,
                BackColor = Color.Transparent
            };
        }

        public static Button MakeButton(string text, Color backColor, int width = 0)
        {
            var font = new Font("Segoe UI", 9.5f, FontStyle.Bold);
            var b = new Button
            {
                Text = text,
                BackColor = backColor,
                ForeColor = Color.White,
                FlatStyle = FlatStyle.Flat,
                Font = font,
                Height = 36,
                Cursor = Cursors.Hand,
                TabStop = false,
                AutoSize = false
            };
            b.FlatAppearance.BorderSize = 0;
            b.FlatAppearance.MouseOverBackColor = ControlPaint.Dark(backColor, 0.08f);
            b.FlatAppearance.MouseDownBackColor = ControlPaint.Dark(backColor, 0.18f);
            if (width > 0)
            {
                b.Width = width;
            }
            else
            {
                b.Width = TextRenderer.MeasureText(text, font).Width + 30;
            }
            return b;
        }

        public static void StyleGrid(DataGridView g)
        {
            g.BackgroundColor = CardBg;
            g.BorderStyle = BorderStyle.None;
            g.CellBorderStyle = DataGridViewCellBorderStyle.SingleHorizontal;
            g.GridColor = BorderColor;
            g.EnableHeadersVisualStyles = false;
            g.ColumnHeadersDefaultCellStyle.BackColor = Color.FromArgb(30, 41, 59);
            g.ColumnHeadersDefaultCellStyle.ForeColor = Color.White;
            g.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
            g.ColumnHeadersDefaultCellStyle.SelectionBackColor = Color.FromArgb(30, 41, 59);
            g.ColumnHeadersDefaultCellStyle.SelectionForeColor = Color.White;
            g.ColumnHeadersDefaultCellStyle.Padding = new Padding(6, 0, 6, 0);
            g.ColumnHeadersHeight = 38;
            g.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
            g.ColumnHeadersBorderStyle = DataGridViewHeaderBorderStyle.None;
            g.DefaultCellStyle.Font = new Font("Segoe UI", 9.5f, FontStyle.Regular);
            g.DefaultCellStyle.ForeColor = TextDark;
            g.DefaultCellStyle.BackColor = Color.White;
            g.DefaultCellStyle.SelectionBackColor = Color.FromArgb(204, 251, 241);
            g.DefaultCellStyle.SelectionForeColor = TextDark;
            g.DefaultCellStyle.Padding = new Padding(6, 0, 6, 0);
            g.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(248, 250, 252);
            g.RowTemplate.Height = 34;
            g.RowHeadersVisible = false;
            g.AllowUserToAddRows = false;
            g.AllowUserToDeleteRows = false;
            g.AllowUserToResizeRows = false;
            g.AllowUserToOrderColumns = false;
            g.ReadOnly = true;
            g.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            g.MultiSelect = false;
            g.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.DisplayedCells;
            g.AutoSizeRowsMode = DataGridViewAutoSizeRowsMode.None;
            g.ShowCellToolTips = true;
        }

        public static string Money(object value)
        {
            if (value == null || value == DBNull.Value) return "-";
            return Convert.ToDecimal(value).ToString("N2", CultureInfo.GetCultureInfo("tr-TR")) + " TL";
        }

        public static string Number(object value)
        {
            if (value == null || value == DBNull.Value) return "0";
            return Convert.ToDecimal(value).ToString("N0", CultureInfo.GetCultureInfo("tr-TR"));
        }

        /// <summary>Veritabanındaki ASCII kod değerlerini Türkçe görünen metne çevirir.</summary>
        public static string DisplayCode(string value)
        {
            if (value == null) return string.Empty;
            switch (value)
            {
                case "Bos": return "Boş";
                case "Dolu": return "Dolu";
                case "Bakimda": return "Bakımda";
                case "Bagli": return "Bağlı";
                case "Bosta": return "Boşta";
                case "Kapali": return "Kapalı";
                case "Iptal": return "İptal";
                case "SuratTeknesi": return "Sürat Teknesi";
                case "Planlandi": return "Planlandı";
                case "DevamEdiyor": return "Devam Ediyor";
                case "Tamamlandi": return "Tamamlandı";
                case "Odendi": return "Ödendi";
                case "Iade": return "İade";
                case "KrediKarti": return "Kredi Kartı";
                case "Yakit": return "Yakıt";
                default: return value;
            }
        }

        public static Panel MakeCard(Control content, Padding padding)
        {
            var p = new Panel { BackColor = CardBg, Dock = DockStyle.Fill, Padding = padding };
            p.Controls.Add(content);
            return p;
        }
    }
}
