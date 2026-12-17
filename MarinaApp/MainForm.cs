using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;

namespace MarinaApp
{
    public class MainForm : Form
    {
        private readonly Panel _content = new Panel();
        private readonly Dictionary<string, Button> _navButtons = new Dictionary<string, Button>();
        private readonly string _startKey;
        private string _activeKey;

        public MainForm(string startKey)
        {
            _startKey = string.IsNullOrEmpty(startKey) ? "panel" : startKey;

            var workingArea = Screen.PrimaryScreen.WorkingArea;
            int windowWidth = Math.Min(1380, Math.Max(1120, workingArea.Width - 20));
            int windowHeight = Math.Min(880, Math.Max(700, workingArea.Height - 20));

            Text = "MarinaDB - Tekne Bağlama ve Bakım Otomasyonu";
            Size = new Size(windowWidth, windowHeight);
            MinimumSize = new Size(Math.Min(1180, windowWidth), Math.Min(700, windowHeight));
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Ui.Surface;
            Font = new Font("Segoe UI", 9.5f);
            DoubleBuffered = true;

            BuildUi();
            Load += (s, e) => ShowScreen(_startKey);
        }

        private void BuildUi()
        {
            var sidebar = new Panel
            {
                Dock = DockStyle.Left,
                Width = 244,
                BackColor = Ui.SidebarBg
            };

            /* Marka alanı */
            var brand = new Panel { Dock = DockStyle.Top, Height = 86, BackColor = Ui.SidebarBg };
            brand.Controls.Add(new Label
            {
                Text = "M",
                Font = new Font("Segoe UI", 16f, FontStyle.Bold),
                ForeColor = Color.White,
                BackColor = Ui.Primary,
                TextAlign = ContentAlignment.MiddleCenter,
                Size = new Size(38, 38),
                Location = new Point(20, 22)
            });
            brand.Controls.Add(new Label
            {
                Text = "MarinaDB",
                Font = new Font("Segoe UI", 15f, FontStyle.Bold),
                ForeColor = Color.White,
                BackColor = Ui.SidebarBg,
                AutoSize = true,
                Location = new Point(68, 15)
            });
            brand.Controls.Add(new Label
            {
                Text = "Bağlama ve Bakım Otomasyonu",
                Font = new Font("Segoe UI", 8f),
                ForeColor = Color.FromArgb(148, 163, 184),
                BackColor = Ui.SidebarBg,
                AutoSize = true,
                Location = new Point(70, 43)
            });
            brand.Controls.Add(new Panel
            {
                BackColor = Color.FromArgb(30, 41, 59),
                Location = new Point(0, 85),
                Size = new Size(244, 1)
            });

            /* Menü */
            var nav = new FlowLayoutPanel
            {
                Dock = DockStyle.Fill,
                FlowDirection = FlowDirection.TopDown,
                WrapContents = false,
                AutoScroll = true,
                BackColor = Ui.SidebarBg,
                Padding = new Padding(14, 4, 14, 4)
            };

            AddSection(nav, "YÖNETİM");
            AddNav(nav, "panel", "Genel Bakış");
            AddNav(nav, "iskeleler", "İskeleler");
            AddNav(nav, "sezonlar", "Sezonlar");
            AddNav(nav, "baglamayerleri", "Bağlama Yerleri");
            AddNav(nav, "teknesahipleri", "Tekne Sahipleri");
            AddNav(nav, "tekneler", "Tekneler");
            AddNav(nav, "personel", "Personel");

            AddSection(nav, "İŞLEMLER");
            AddNav(nav, "bakimturleri", "Bakım Türleri");
            AddNav(nav, "sozlesmeler", "Sözleşmeler");
            AddNav(nav, "odemeler", "Ödemeler");
            AddNav(nav, "bakimisleri", "Bakım İşleri");
            AddNav(nav, "tuketimler", "Tüketimler");

            AddSection(nav, "ANALİZ");
            AddNav(nav, "raporlar", "Raporlar");

            /* Alt bilgi */
            var footer = new Panel { Dock = DockStyle.Bottom, Height = 54, BackColor = Ui.SidebarBg };
            footer.Paint += (s, e) =>
            {
                using (var pen = new Pen(Color.FromArgb(30, 41, 59)))
                    e.Graphics.DrawLine(pen, 0, 0, footer.Width, 0);
            };
            footer.Controls.Add(new Label
            {
                Text = "MSSQL  |  MarinaDB\nWindows Kimlik Doğrulama",
                Font = new Font("Segoe UI", 8f),
                ForeColor = Color.FromArgb(100, 116, 139),
                BackColor = Ui.SidebarBg,
                AutoSize = true,
                Location = new Point(22, 10)
            });

            sidebar.Controls.Add(nav);
            sidebar.Controls.Add(footer);
            sidebar.Controls.Add(brand);

            _content.Dock = DockStyle.Fill;
            _content.BackColor = Ui.Surface;

            Controls.Add(_content);
            Controls.Add(sidebar);
        }

        private void AddSection(FlowLayoutPanel nav, string text)
        {
            nav.Controls.Add(new Label
            {
                Text = text,
                Width = 216,
                Height = 20,
                TextAlign = ContentAlignment.MiddleLeft,
                Font = new Font("Segoe UI", 8f, FontStyle.Bold),
                ForeColor = Color.FromArgb(100, 116, 139),
                BackColor = Ui.SidebarBg,
                Margin = new Padding(4, 4, 0, 2)
            });
        }

        private void AddNav(FlowLayoutPanel nav, string key, string text)
        {
            var button = new Button
            {
                Text = text,
                Width = 216,
                Height = 33,
                FlatStyle = FlatStyle.Flat,
                BackColor = Ui.SidebarButton,
                ForeColor = Color.FromArgb(226, 232, 240),
                Font = new Font("Segoe UI", 10f),
                TextAlign = ContentAlignment.MiddleLeft,
                Padding = new Padding(14, 0, 0, 0),
                Margin = new Padding(0, 0, 0, 2),
                Cursor = Cursors.Hand,
                TabStop = false
            };
            button.FlatAppearance.BorderSize = 0;
            button.FlatAppearance.MouseOverBackColor = Ui.SidebarHover;
            button.FlatAppearance.MouseDownBackColor = Ui.Primary;
            button.Click += (s, e) => ShowScreen(key);
            button.MouseEnter += (s, e) =>
            {
                if (_activeKey != key) button.BackColor = Ui.SidebarHover;
            };
            button.MouseLeave += (s, e) =>
            {
                if (_activeKey != key) button.BackColor = Ui.SidebarButton;
            };

            nav.Controls.Add(button);
            _navButtons[key] = button;
        }

        private void ShowScreen(string key)
        {
            Control screen = null;
            if (key == "panel")
            {
                screen = new DashboardPanel();
            }
            else if (key == "raporlar")
            {
                screen = new ReportsPanel();
            }
            else
            {
                var def = Catalog.ByKey(key);
                if (def == null)
                {
                    key = "panel";
                    screen = new DashboardPanel();
                }
                else
                {
                    screen = new CrudScreen(def);
                }
            }

            _content.SuspendLayout();
            while (_content.Controls.Count > 0)
            {
                var old = _content.Controls[0];
                _content.Controls.RemoveAt(0);
                old.Dispose();
            }
            screen.Dock = DockStyle.Fill;
            _content.Controls.Add(screen);
            _content.ResumeLayout();

            _activeKey = key;
            foreach (var kv in _navButtons)
            {
                bool active = kv.Key == key;
                kv.Value.BackColor = active ? Ui.Primary : Ui.SidebarButton;
                kv.Value.ForeColor = active ? Color.White : Color.FromArgb(226, 232, 240);
            }
        }
    }
}
