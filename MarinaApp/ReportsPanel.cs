using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Text;
using System.Windows.Forms;

namespace MarinaApp
{
    /// <summary>Özel rapor ekranı: 7 rapor prosedürünü butonlarla çalıştırır.</summary>
    public class ReportsPanel : UserControl
    {
        private readonly DataGridView _grid = new DataGridView();
        private readonly Label _lblStatus = new Label();
        private readonly Dictionary<string, Button> _buttons = new Dictionary<string, Button>();
        private string _currentProc;
        private string _currentTitle;

        private static readonly CultureInfo Tr = CultureInfo.GetCultureInfo("tr-TR");

        private static readonly Dictionary<string, string> HeaderMap = new Dictionary<string, string>
        {
            { "BakimTuruID", "No" }, { "TurAdi", "Bakım Türü" }, { "BirimFiyat", "Birim Fiyat (TL)" },
            { "TahminiSureGun", "Süre (Gün)" }, { "Aciklama", "Açıklama" }, { "IsSayisi", "İş Sayısı" },
            { "SahipID", "No" }, { "SahipAdSoyad", "Tekne Sahibi" }, { "Email", "E-Posta" }, { "Sehir", "Şehir" },
            { "TekneSayisi", "Tekne" }, { "SozlesmeSayisi", "Sözleşme" }, { "OdemeSayisi", "Ödeme" }, { "ToplamOdeme", "Toplam Ödeme (TL)" },
            { "Yil", "Yıl" }, { "Ay", "Ay" }, { "Tahsilat", "Tahsilat (TL)" },
            { "IskeleID", "No" }, { "IskeleAdi", "İskele" }, { "ToplamYer", "Toplam Yer" }, { "DoluYer", "Dolu" },
            { "BosYer", "Boş" }, { "BakimdaYer", "Bakımda" }, { "DolulukOrani", "Doluluk Oranı" },
            { "TamamlananIs", "Tamamlanan" }, { "ToplamGelir", "Toplam Gelir (TL)" },
            { "TuketimTuru", "Tüketim Türü" }, { "KayitSayisi", "Kayıt Sayısı" }, { "ToplamMiktar", "Toplam Miktar" },
            { "OrtalamaBirimFiyat", "Ort. Birim Fiyat (TL)" }, { "ToplamTutar", "Toplam Tutar (TL)" },
            { "PersonelID", "No" }, { "PersonelAdSoyad", "Personel" }, { "Gorev", "Görev" }, { "Aktif", "Aktif" },
            { "AcikIsSayisi", "Açık İş" }, { "ToplamBakimTutari", "Bakım Tutarı (TL)" }
        };

        private static readonly string[][] Reports =
        {
            new[] { "En Pahalı Bakım Türü", "usp_Rapor_EnPahaliBakimTuru" },
            new[] { "En Çok Ödeme Yapan", "usp_Rapor_EnCokOdemeYapanSahip" },
            new[] { "Aylık Tahsilat", "usp_Rapor_AylikTahsilat" },
            new[] { "İskele Doluluk", "usp_Rapor_IskeleDoluluk" },
            new[] { "Bakım Türü Geliri", "usp_Rapor_BakimTuruGelir" },
            new[] { "Tüketim Dağılımı", "usp_Rapor_TuketimDagilimi" },
            new[] { "Personel İş Yükü", "usp_Rapor_PersonelIsYuku" }
        };

        public ReportsPanel()
        {
            BackColor = Ui.Surface;
            Padding = new Padding(24, 14, 24, 12);
            Font = Ui.FontRegular;
            BuildUi();
            Load += (s, e) =>
            {
                if (_currentProc == null) ShowReport(Reports[0][1], Reports[0][0]);
            };
        }

        private void BuildUi()
        {
            var header = new Panel { Dock = DockStyle.Top, Height = 68, BackColor = Ui.Surface };
            header.Controls.Add(new Label
            {
                Text = "Raporlar",
                Font = Ui.FontTitle,
                ForeColor = Ui.TextDark,
                AutoSize = true,
                Location = new Point(0, 0)
            });
            header.Controls.Add(new Label
            {
                Text = "Özel sorgular stored procedure olarak çalışır  |  bakım türü, tahsilat, doluluk, tüketim ve personel iş yükü analizleri",
                Font = Ui.FontSubtitle,
                ForeColor = Ui.TextMuted,
                AutoSize = true,
                Location = new Point(2, 36)
            });

            /* Aktif raporun tablosu CSV olarak kaydedilir (Excel'de Türkçe karakterler bozulmasın diye UTF-8 BOM). */
            var btnExport = Ui.MakeButton("Dışa Aktar (CSV)", Color.FromArgb(100, 116, 139), 160);
            btnExport.Anchor = AnchorStyles.Top | AnchorStyles.Right;
            btnExport.Location = new Point(header.Width - btnExport.Width - 4, 8);
            btnExport.Click += (s, e) => ExportCsv();
            header.Controls.Add(btnExport);

            var buttonPanel = new FlowLayoutPanel
            {
                Dock = DockStyle.Top,
                Height = 94,
                BackColor = Ui.Surface,
                WrapContents = true,
                FlowDirection = FlowDirection.LeftToRight,
                Padding = new Padding(0, 4, 0, 0)
            };

            var font = new Font("Segoe UI", 9.5f, FontStyle.Bold);
            foreach (var report in Reports)
            {
                string title = report[0];
                string proc = report[1];
                var button = new Button
                {
                    Text = title,
                    Font = font,
                    Height = 36,
                    Width = TextRenderer.MeasureText(title, font).Width + 30,
                    FlatStyle = FlatStyle.Flat,
                    BackColor = Color.White,
                    ForeColor = Ui.TextDark,
                    Cursor = Cursors.Hand,
                    Margin = new Padding(0, 0, 8, 8),
                    TabStop = false
                };
                button.FlatAppearance.BorderSize = 1;
                button.FlatAppearance.BorderColor = Color.FromArgb(203, 213, 225);
                button.FlatAppearance.MouseOverBackColor = Color.FromArgb(240, 253, 250);
                button.Click += (s, e) => ShowReport(proc, title);
                _buttons[proc] = button;
                buttonPanel.Controls.Add(button);
            }

            Ui.StyleGrid(_grid);
            _grid.Dock = DockStyle.Fill;
            _grid.CellFormatting += Grid_CellFormatting;

            _lblStatus.Dock = DockStyle.Bottom;
            _lblStatus.Height = 28;
            _lblStatus.TextAlign = ContentAlignment.MiddleLeft;
            _lblStatus.ForeColor = Ui.TextMuted;
            _lblStatus.Font = new Font("Segoe UI", 9f);
            _lblStatus.Text = "Rapor seçin...";

            Controls.Add(_grid);
            Controls.Add(_lblStatus);
            Controls.Add(buttonPanel);
            Controls.Add(header);
        }

        private void ShowReport(string proc, string title)
        {
            try
            {
                Cursor = Cursors.WaitCursor;
                _currentProc = proc;
                _currentTitle = title;
                foreach (var kv in _buttons)
                {
                    bool active = kv.Key == proc;
                    kv.Value.BackColor = active ? Ui.Primary : Color.White;
                    kv.Value.ForeColor = active ? Color.White : Ui.TextDark;
                    kv.Value.FlatAppearance.BorderSize = active ? 0 : 1;
                    kv.Value.FlatAppearance.MouseOverBackColor = active ? Ui.Primary : Color.FromArgb(240, 253, 250);
                }

                DataTable data = DbHelper.GetTable(proc);
                _grid.DataSource = data;
                ReplaceCheckBoxColumns();
                ApplyFormatting();
                _lblStatus.Text = title + "  |  " + data.Rows.Count + " satır  |  " + proc;
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Rapor çalıştırılamadı:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                Cursor = Cursors.Default;
            }
        }

        /* Aktif raporu noktalı virgülle ayrılmış CSV olarak kaydeder.
           Dosya UTF-8 BOM ile yazılır; Excel Türkçe karakterleri doğru gösterir. */
        private void ExportCsv()
        {
            var data = _grid.DataSource as DataTable;
            if (data == null || data.Rows.Count == 0)
            {
                MessageBox.Show(FindForm(), "Dışa aktarılacak rapor bulunmuyor.", "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            using (var dialog = new SaveFileDialog())
            {
                dialog.Title = "Raporu CSV olarak kaydet";
                dialog.Filter = "CSV dosyası (*.csv)|*.csv";
                dialog.FileName = FileNameFor(_currentTitle);
                if (dialog.ShowDialog(FindForm()) != DialogResult.OK) return;

                try
                {
                    var sb = new StringBuilder();

                    bool firstColumn = true;
                    foreach (DataGridViewColumn column in _grid.Columns)
                    {
                        if (!column.Visible) continue;
                        if (!firstColumn) sb.Append(';');
                        firstColumn = false;
                        sb.Append(Quote(column.HeaderText));
                    }
                    sb.AppendLine();

                    foreach (DataGridViewRow row in _grid.Rows)
                    {
                        if (row.IsNewRow) continue;
                        firstColumn = true;
                        foreach (DataGridViewColumn column in _grid.Columns)
                        {
                            if (!column.Visible) continue;
                            if (!firstColumn) sb.Append(';');
                            firstColumn = false;
                            object value = row.Cells[column.Index].FormattedValue;
                            sb.Append(Quote(Convert.ToString(value, Tr)));
                        }
                        sb.AppendLine();
                    }

                    File.WriteAllText(dialog.FileName, sb.ToString(), new UTF8Encoding(true));
                    _lblStatus.Text = "Dışa aktarıldı: " + Path.GetFileName(dialog.FileName) +
                                      "  |  " + data.Rows.Count + " satır";
                }
                catch (Exception ex)
                {
                    MessageBox.Show(FindForm(), "Dosya kaydedilemedi:\n\n" + ex.Message, "MarinaDB",
                        MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

        private static string FileNameFor(string title)
        {
            string name = string.IsNullOrWhiteSpace(title) ? "rapor" : title.Trim();
            foreach (char ch in Path.GetInvalidFileNameChars())
                name = name.Replace(ch, '-');
            return name + " " + DateTime.Now.ToString("yyyy-MM-dd") + ".csv";
        }

        private static string Quote(string value)
        {
            if (string.IsNullOrEmpty(value)) return string.Empty;
            if (value.IndexOfAny(new[] { ';', '"', '\n', '\r' }) < 0) return value;
            return "\"" + value.Replace("\"", "\"\"") + "\"";
        }

        private void Grid_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0 || e.ColumnIndex < 0) return;
            string column = _grid.Columns[e.ColumnIndex].Name;
            object value = e.Value;
            if (value == null || value == DBNull.Value) return;

            if (value is bool)
            {
                bool b = (bool)value;
                if (column == "Aktif") { e.Value = b ? "Aktif" : "Pasif"; e.FormattingApplied = true; }
                return;
            }

            string text = value as string;
            if (text != null && (column == "Durum" || column == "TuketimTuru"))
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

            if (column.Contains("Fiyat") || column.Contains("Tutar") || column == "Tahsilat" ||
                column == "ToplamGelir" || column == "ToplamOdeme" || column == "ToplamBakimTutari")
            {
                e.Value = Convert.ToDecimal(value).ToString("N2", Tr);
                e.FormattingApplied = true;
            }
        }

        /* CheckBox sütunları metin olarak ("Aktif"/"Pasif") gösterilebilmesi için
           aynı ada sahip metin sütunlarıyla değiştirilir. Aksi halde CellFormatting
           içinde bool sütuna string yazılınca FormatException oluşur. */
        private void ReplaceCheckBoxColumns()
        {
            for (int i = _grid.Columns.Count - 1; i >= 0; i--)
            {
                var old = _grid.Columns[i] as DataGridViewCheckBoxColumn;
                if (old == null) continue;

                var textCol = new DataGridViewTextBoxColumn
                {
                    Name = old.Name,
                    HeaderText = old.HeaderText,
                    DataPropertyName = old.DataPropertyName,
                    ReadOnly = true,
                    Visible = true,
                    SortMode = DataGridViewColumnSortMode.NotSortable
                };
                _grid.Columns.RemoveAt(i);
                _grid.Columns.Insert(i, textCol);
            }
        }

        private void ApplyFormatting()
        {
            if (_grid.Columns.Count > 0)
                _grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            foreach (DataGridViewColumn col in _grid.Columns)
            {
                string n = col.Name;
                if (n.Contains("Fiyat") || n.Contains("Tutar") || n == "Tahsilat" || n == "ToplamGelir" ||
                    n == "ToplamOdeme" || n == "ToplamBakimTutari" || n == "DolulukOrani")
                {
                    col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                    col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
                if (n == "Yil" || n == "Ay" || n == "OdemeSayisi" || n == "TekneSayisi" || n == "SozlesmeSayisi" ||
                    n == "IsSayisi" || n == "TamamlananIs" || n == "ToplamYer" || n == "DoluYer" || n == "BosYer" ||
                    n == "BakimdaYer" || n == "KayitSayisi" || n == "AcikIsSayisi" || n == "TahminiSureGun" ||
                    n.EndsWith("ID"))
                {
                    col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                    col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
                string header;
                if (HeaderMap.TryGetValue(n, out header)) col.HeaderText = header;
                col.FillWeight = WeightFor(n);
            }
        }

        private static float WeightFor(string n)
        {
            switch (n)
            {
                case "BakimTuruID":
                case "SahipID":
                case "PersonelID":
                case "IskeleID": return 56f;
                case "TurAdi": return 185f;
                case "Aciklama": return 310f;
                case "SahipAdSoyad": return 150f;
                case "Email": return 200f;
                case "IskeleAdi": return 160f;
                case "Gorev": return 160f;
                case "PersonelAdSoyad": return 155f;
                case "TuketimTuru": return 120f;
                case "BirimFiyat": return 100f;
                case "TahminiSureGun": return 88f;
                case "IsSayisi":
                case "TamamlananIs":
                case "AcikIsSayisi":
                case "KayitSayisi": return 88f;
                case "OdemeSayisi": return 100f;
                case "ToplamGelir":
                case "ToplamOdeme":
                case "ToplamBakimTutari":
                case "Tahsilat":
                case "ToplamTutar": return 120f;
                case "ToplamMiktar":
                case "OrtalamaBirimFiyat": return 105f;
                case "Yil": return 65f;
                case "Ay": return 55f;
                case "TekneSayisi":
                case "SozlesmeSayisi":
                case "ToplamYer":
                case "DoluYer":
                case "BosYer":
                case "BakimdaYer": return 78f;
                case "DolulukOrani": return 95f;
                case "Sehir": return 85f;
                case "Aktif": return 65f;
                default: return 95f;
            }
        }
    }
}
