using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.Windows.Forms;

namespace MarinaApp
{
    /// <summary>Genel bakış ekranı: özet kartları, son sözleşmeler, öne çıkanlar ve iskele doluluk özeti.</summary>
    public class DashboardPanel : UserControl
    {
        private readonly Label _lblTekne = new Label();
        private readonly Label _lblSozlesme = new Label();
        private readonly Label _lblTahsilat = new Label();
        private readonly Label _lblBakimda = new Label();
        private readonly Label _lblTopBakim = new Label();
        private readonly Label _lblTopBakimDetay = new Label();
        private readonly Label _lblTopSahip = new Label();
        private readonly Label _lblTopSahipDetay = new Label();
        private readonly DataGridView _gridSozlesme = new DataGridView();
        private readonly DataGridView _gridDoluluk = new DataGridView();

        private static readonly CultureInfo Tr = CultureInfo.GetCultureInfo("tr-TR");

        public DashboardPanel()
        {
            BackColor = Ui.Surface;
            Padding = new Padding(24, 14, 24, 16);
            Font = Ui.FontRegular;
            BuildUi();
            Load += (s, e) => LoadDashboard();
        }

        private void BuildUi()
        {
            var root = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                ColumnCount = 1,
                RowCount = 3,
                BackColor = Ui.Surface,
                Margin = new Padding(0)
            };
            root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f));
            root.RowStyles.Add(new RowStyle(SizeType.Absolute, 66f));
            root.RowStyles.Add(new RowStyle(SizeType.Absolute, 132f));
            root.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));

            /* Başlık */
            var header = new Panel { Dock = DockStyle.Fill, BackColor = Ui.Surface };
            header.Controls.Add(new Label
            {
                Text = "Genel Bakış",
                Font = Ui.FontTitle,
                ForeColor = Ui.TextDark,
                AutoSize = true,
                Location = new Point(0, 0)
            });
            header.Controls.Add(new Label
            {
                Text = "MarinaDB canlı özeti  |  bağlama, sözleşme, tahsilat ve bakım verileri stored procedure çağrılarıyla okunur",
                Font = Ui.FontSubtitle,
                ForeColor = Ui.TextMuted,
                AutoSize = true,
                Location = new Point(2, 36)
            });
            root.Controls.Add(header, 0, 0);

            /* Özet kartları */
            var cards = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                ColumnCount = 4,
                RowCount = 1,
                BackColor = Ui.Surface,
                Margin = new Padding(0)
            };
            for (int i = 0; i < 4; i++) cards.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 25f));
            cards.Controls.Add(StatCard("KAYITLI TEKNE", _lblTekne, Ui.Primary), 0, 0);
            cards.Controls.Add(StatCard("AKTİF SÖZLEŞME", _lblSozlesme, Ui.Success), 1, 0);
            cards.Controls.Add(StatCard("TAHSİL EDİLEN", _lblTahsilat, Ui.Warning), 2, 0);
            cards.Controls.Add(StatCard("BAKIMDAKİ TEKNE", _lblBakimda, Color.FromArgb(124, 58, 237)), 3, 0);
            root.Controls.Add(cards, 0, 1);

            /* Alt içerik */
            var content = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                ColumnCount = 2,
                RowCount = 1,
                BackColor = Ui.Surface,
                Margin = new Padding(0)
            };
            content.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 56f));
            content.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 44f));

            var leftCard = CardWithGrid("Son Sözleşmeler", _gridSozlesme);
            leftCard.Margin = new Padding(0, 14, 14, 0);
            content.Controls.Add(leftCard, 0, 0);

            var right = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                ColumnCount = 1,
                RowCount = 3,
                BackColor = Ui.Surface,
                Margin = new Padding(0, 14, 0, 0)
            };
            right.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f));
            right.RowStyles.Add(new RowStyle(SizeType.Absolute, 100f));
            right.RowStyles.Add(new RowStyle(SizeType.Absolute, 100f));
            right.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));

            var bakimCard = InfoCard("EN PAHALI BAKIM TÜRÜ", _lblTopBakim, _lblTopBakimDetay, Ui.Primary);
            bakimCard.Margin = new Padding(0, 0, 0, 10);
            right.Controls.Add(bakimCard, 0, 0);

            var sahipCard = InfoCard("EN ÇOK ÖDEME YAPAN TEKNE SAHİBİ", _lblTopSahip, _lblTopSahipDetay, Ui.Success);
            sahipCard.Margin = new Padding(0, 0, 0, 10);
            right.Controls.Add(sahipCard, 0, 1);

            var dolulukCard = CardWithGrid("İskele Doluluk Özeti", _gridDoluluk);
            dolulukCard.Margin = new Padding(0, 0, 0, 0);
            right.Controls.Add(dolulukCard, 0, 2);

            content.Controls.Add(right, 1, 0);
            root.Controls.Add(content, 0, 2);
            Controls.Add(root);
        }

        private Panel StatCard(string title, Label valueLabel, Color accent)
        {
            var p = new Panel { BackColor = Color.White, Dock = DockStyle.Fill, Margin = new Padding(0, 0, 14, 0) };
            var strip = new Panel { BackColor = accent, Dock = DockStyle.Left, Width = 6 };

            var lblTitle = new Label
            {
                Text = title,
                AutoSize = true,
                ForeColor = Ui.TextMuted,
                Font = new Font("Segoe UI", 8.5f, FontStyle.Bold),
                Location = new Point(22, 20),
                BackColor = Color.White
            };

            valueLabel.Text = "-";
            valueLabel.AutoSize = true;
            valueLabel.ForeColor = Ui.TextDark;
            valueLabel.Font = new Font("Segoe UI", 20f, FontStyle.Bold);
            valueLabel.Location = new Point(20, 46);
            valueLabel.BackColor = Color.White;

            p.Controls.Add(valueLabel);
            p.Controls.Add(lblTitle);
            p.Controls.Add(strip);
            return p;
        }

        private Panel InfoCard(string title, Label valueLabel, Label detailLabel, Color accent)
        {
            var p = new Panel { BackColor = Color.White, Dock = DockStyle.Fill };
            var strip = new Panel { BackColor = accent, Dock = DockStyle.Left, Width = 6 };

            var lblTitle = new Label
            {
                Text = title,
                AutoSize = true,
                ForeColor = Ui.TextMuted,
                Font = new Font("Segoe UI", 8.5f, FontStyle.Bold),
                Location = new Point(22, 12),
                BackColor = Color.White
            };

            valueLabel.AutoSize = true;
            valueLabel.Font = new Font("Segoe UI", 13f, FontStyle.Bold);
            valueLabel.ForeColor = Ui.TextDark;
            valueLabel.Location = new Point(20, 32);
            valueLabel.BackColor = Color.White;
            valueLabel.Text = "-";

            detailLabel.AutoSize = true;
            detailLabel.Font = new Font("Segoe UI", 8.5f);
            detailLabel.ForeColor = Ui.TextMuted;
            detailLabel.Location = new Point(22, 62);
            detailLabel.BackColor = Color.White;
            detailLabel.Text = string.Empty;

            p.Controls.Add(detailLabel);
            p.Controls.Add(valueLabel);
            p.Controls.Add(lblTitle);
            p.Controls.Add(strip);
            return p;
        }

        private Panel CardWithGrid(string title, DataGridView grid)
        {
            var p = new Panel { BackColor = Color.White, Dock = DockStyle.Fill, Padding = new Padding(16, 10, 16, 12) };

            var layout = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                ColumnCount = 1,
                RowCount = 2,
                BackColor = Color.White,
                Margin = new Padding(0)
            };
            layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f));
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 34f));
            layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));

            var lbl = new Label
            {
                Text = title,
                Font = new Font("Segoe UI", 11f, FontStyle.Bold),
                ForeColor = Ui.TextDark,
                AutoSize = true,
                Anchor = AnchorStyles.Left,
                BackColor = Color.White
            };

            Ui.StyleGrid(grid);
            grid.Dock = DockStyle.Fill;
            grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            grid.ColumnHeadersHeight = 32;
            grid.RowTemplate.Height = 30;
            grid.DefaultCellStyle.Font = new Font("Segoe UI", 8.5f);
            grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 8.5f, FontStyle.Bold);
            grid.CellFormatting += Grid_CellFormatting;

            layout.Controls.Add(lbl, 0, 0);
            layout.Controls.Add(grid, 0, 1);
            p.Controls.Add(layout);
            return p;
        }

        private void Grid_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0 || e.ColumnIndex < 0) return;
            var grid = (DataGridView)sender;
            string column = grid.Columns[e.ColumnIndex].Name;
            object value = e.Value;
            if (value == null || value == DBNull.Value) return;

            string text = value as string;
            if (text != null && (column == "Durum" || column == "TekneTipi" || column == "OdemeDurumu" || column == "OdemeYontemi"))
            {
                e.Value = Ui.DisplayCode(text);
                e.FormattingApplied = true;
                return;
            }

            if (column == "DolulukOrani")
            {
                e.Value = Convert.ToDecimal(value).ToString("N2", Tr) + "%";
                e.FormattingApplied = true;
                return;
            }

            if (column == "Ucret" || column == "OdenenTutar" || column == "ToplamTutar" || column == "Tutar")
            {
                e.Value = Convert.ToDecimal(value).ToString("N2", Tr);
                e.FormattingApplied = true;
            }
        }

        private void LoadDashboard()
        {
            try
            {
                Cursor = Cursors.WaitCursor;

                var tekneler = DbHelper.GetTable("usp_Tekneler_Listele");
                var sozlesmeler = DbHelper.GetTable("usp_Sozlesmeler_Listele");
                var odemeler = DbHelper.GetTable("usp_Odemeler_Listele");

                int aktifSozlesme = 0;
                foreach (DataRow r in sozlesmeler.Rows)
                    if (Convert.ToString(r["Durum"]) == "Aktif") aktifSozlesme++;

                decimal tahsilat = 0m;
                foreach (DataRow r in odemeler.Rows)
                    if (Convert.ToString(r["OdemeDurumu"]) == "Odendi")
                        tahsilat += Convert.ToDecimal(r["Tutar"]);

                int bakimda = 0;
                foreach (DataRow r in tekneler.Rows)
                    if (Convert.ToString(r["Durum"]) == "Bakimda") bakimda++;

                _lblTekne.Text = Ui.Number(tekneler.Rows.Count);
                _lblSozlesme.Text = Ui.Number(aktifSozlesme);
                _lblTahsilat.Text = tahsilat.ToString("N0", Tr) + " TL";
                _lblBakimda.Text = Ui.Number(bakimda);

                var enPahali = DbHelper.GetTable("usp_Rapor_EnPahaliBakimTuru");
                if (enPahali.Rows.Count > 0)
                {
                    var r = enPahali.Rows[0];
                    _lblTopBakim.Text = Convert.ToString(r["TurAdi"]);
                    _lblTopBakimDetay.Text = Ui.Money(r["BirimFiyat"]) + "   |   " +
                        r["TahminiSureGun"] + " gün   |   " + r["IsSayisi"] + " bakım işi";
                }
                else
                {
                    _lblTopBakim.Text = "Kayıt yok";
                    _lblTopBakimDetay.Text = string.Empty;
                }

                var enCok = DbHelper.GetTable("usp_Rapor_EnCokOdemeYapanSahip");
                if (enCok.Rows.Count > 0)
                {
                    var r = enCok.Rows[0];
                    _lblTopSahip.Text = Convert.ToString(r["SahipAdSoyad"]);
                    _lblTopSahipDetay.Text = Ui.Money(r["ToplamOdeme"]) + "   |   " +
                        r["OdemeSayisi"] + " ödeme   |   " + r["SozlesmeSayisi"] + " sözleşme";
                }
                else
                {
                    _lblTopSahip.Text = "Kayıt yok";
                    _lblTopSahipDetay.Text = string.Empty;
                }

                /* Son 11 sözleşme */
                var son = sozlesmeler.Clone();
                for (int i = 0; i < sozlesmeler.Rows.Count && i < 11; i++)
                    son.ImportRow(sozlesmeler.Rows[i]);
                _gridSozlesme.DataSource = son;
                ConfigureGridColumns(_gridSozlesme,
                    new[] { "SozlesmeID", "TekneAdi", "SahipAdSoyad", "YerKodu", "Ucret", "Durum" },
                    new[] { 0.09f, 0.24f, 0.23f, 0.11f, 0.17f, 0.16f });
                _gridSozlesme.Columns["SozlesmeID"].HeaderText = "No";
                _gridSozlesme.Columns["TekneAdi"].HeaderText = "Tekne";
                _gridSozlesme.Columns["SahipAdSoyad"].HeaderText = "Sahip";
                _gridSozlesme.Columns["YerKodu"].HeaderText = "Yer";
                _gridSozlesme.Columns["Ucret"].HeaderText = "Ücret (TL)";
                _gridSozlesme.Columns["Durum"].HeaderText = "Durum";

                /* İskele doluluk özeti */
                var doluluk = DbHelper.GetTable("usp_Rapor_IskeleDoluluk");
                _gridDoluluk.DataSource = doluluk;
                ConfigureGridColumns(_gridDoluluk,
                    new[] { "IskeleAdi", "DoluYer", "ToplamYer", "BakimdaYer", "DolulukOrani" },
                    new[] { 0.34f, 0.15f, 0.16f, 0.16f, 0.19f });
                _gridDoluluk.Columns["IskeleAdi"].HeaderText = "İskele";
                _gridDoluluk.Columns["DoluYer"].HeaderText = "Dolu";
                _gridDoluluk.Columns["ToplamYer"].HeaderText = "Toplam";
                _gridDoluluk.Columns["BakimdaYer"].HeaderText = "Bakımda";
                _gridDoluluk.Columns["DolulukOrani"].HeaderText = "Doluluk";
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Panel verileri yüklenemedi:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                Cursor = Cursors.Default;
            }
        }

        private void ConfigureGridColumns(DataGridView grid, string[] visibleColumns, float[] weights)
        {
            if (grid.Columns.Count == 0) return;
            foreach (DataGridViewColumn col in grid.Columns)
            {
                bool show = false;
                int index = -1;
                for (int i = 0; i < visibleColumns.Length; i++)
                {
                    if (visibleColumns[i] == col.Name) { show = true; index = i; break; }
                }
                col.Visible = show;
                if (show)
                {
                    if (index >= 0 && index < weights.Length) col.FillWeight = weights[index] * 100f;
                    if (col.Name == "SozlesmeID" || col.Name == "Ucret" || col.Name == "DoluYer" ||
                        col.Name == "ToplamYer" || col.Name == "BakimdaYer" || col.Name == "DolulukOrani")
                        col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
            }
        }
    }
}
