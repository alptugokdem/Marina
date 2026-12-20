using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Windows.Forms;

namespace MarinaApp
{
    /// <summary>
    /// Bir tablo için liste + arama + ekle/düzenle/sil ekranı.
    /// Tüm işlemler ilgili stored procedure'lere parametreli olarak gider.
    /// </summary>
    public class CrudScreen : UserControl
    {
        private readonly TableDef _def;
        private readonly DataGridView _grid = new DataGridView();
        private readonly TextBox _txtSearch = new TextBox();
        private readonly Label _lblStatus = new Label();
        private readonly Label _lblTitle = new Label();
        private readonly Button _btnEdit;
        private readonly Button _btnDelete;
        private readonly Button _btnNew;
        private readonly Button _btnSozlesme;
        private readonly Button _btnBakimTamamla;
        private readonly Panel _header = new Panel();
        private readonly Panel _toolbar = new Panel();

        private static readonly Dictionary<string, string> HeaderMap = new Dictionary<string, string>
        {
            { "IskeleID", "No" }, { "IskeleAdi", "İskele Adı" }, { "Aciklama", "Açıklama" },
            { "YerSayisi", "Yer Sayısı" }, { "DoluYerSayisi", "Dolu Yer" },
            { "SezonID", "No" }, { "SezonAdi", "Sezon" }, { "BaslangicTarihi", "Başlangıç" },
            { "BitisTarihi", "Bitiş" }, { "SozlesmeSayisi", "Sözleşme" },
            { "BaglamaYeriID", "No" }, { "YerKodu", "Yer Kodu" }, { "MaksimumBoy", "Maks. Boy (m)" },
            { "GunlukUcret", "Günlük Ücret (TL)" }, { "Durum", "Durum" }, { "AktifSozlesmeSayisi", "Aktif Sözleşme" },
            { "SahipID", "No" }, { "Ad", "Ad" }, { "Soyad", "Soyad" }, { "AdSoyad", "Ad Soyad" },
            { "Email", "E-Posta" }, { "Telefon", "Telefon" }, { "Sehir", "Şehir" }, { "KayitTarihi", "Kayıt Tarihi" },
            { "TekneSayisi", "Tekne" }, { "Aktif", "Aktif" },
            { "TekneID", "No" }, { "SahipAdSoyad", "Sahip" }, { "TekneAdi", "Tekne" }, { "RuhsatNo", "Ruhsat No" },
            { "TekneTipi", "Tekne Tipi" }, { "BoyMetre", "Boy (m)" }, { "UretimYili", "Üretim Yılı" }, { "BakimSayisi", "Bakım" },
            { "PersonelID", "No" }, { "Gorev", "Görev" },
            { "BakimTuruID", "No" }, { "TurAdi", "Bakım Türü" }, { "BirimFiyat", "Birim Fiyat (TL)" },
            { "TahminiSureGun", "Süre (Gün)" }, { "IsSayisi", "İş Sayısı" },
            { "SozlesmeID", "Sözleşme" }, { "Ucret", "Ücret (TL)" }, { "OdenenTutar", "Ödenen (TL)" }, { "KalanTutar", "Kalan (TL)" },
            { "OdemeID", "No" }, { "Tutar", "Tutar (TL)" }, { "OdemeYontemi", "Yöntem" }, { "OdemeDurumu", "Durum" },
            { "FaturaNo", "Fatura No" }, { "OdemeTarihi", "Ödeme Tarihi" },
            { "BakimID", "No" }, { "BakimTuruAdi", "Bakım Türü" }, { "PersonelAdSoyad", "Personel" },
            { "TuketimID", "No" }, { "TuketimTuru", "Tür" }, { "Miktar", "Miktar" }, { "TuketimTarihi", "Tarih" }
        };

        public CrudScreen(TableDef def)
        {
            _def = def;
            BackColor = Ui.Surface;
            Padding = new Padding(24, 16, 24, 12);
            Font = Ui.FontRegular;

            /* -------- Başlık -------- */
            _header.Dock = DockStyle.Top;
            _header.Height = 68;
            _header.BackColor = Ui.Surface;
            _lblTitle.Text = def.Title;
            _lblTitle.Font = Ui.FontTitle;
            _lblTitle.ForeColor = Ui.TextDark;
            _lblTitle.AutoSize = true;
            _lblTitle.Location = new Point(0, 0);
            var subtitle = new Label
            {
                Text = "Listeleme, arama, ekleme, güncelleme ve silme işlemleri stored procedure ile yapılır.",
                Font = Ui.FontSubtitle,
                ForeColor = Ui.TextMuted,
                AutoSize = true,
                Location = new Point(2, 36)
            };
            _header.Controls.Add(_lblTitle);
            _header.Controls.Add(subtitle);

            /* Sözleşme + ilk ödeme tek transaction'da usp_Sozlesme_Olustur ile oluşturulur. */
            if (def.Key == "sozlesmeler")
            {
                _btnSozlesme = Ui.MakeButton("Sözleşme Oluştur", Ui.Primary, 170);
                _btnSozlesme.Anchor = AnchorStyles.Top | AnchorStyles.Right;
                _btnSozlesme.Location = new Point(_header.Width - _btnSozlesme.Width - 4, 8);
                _btnSozlesme.Click += (s, e) => CreateContract();
                _header.Controls.Add(_btnSozlesme);
            }
            else if (def.Key == "bakimisleri")
            {
                _btnBakimTamamla = Ui.MakeButton("Bakımı Tamamla", Ui.Primary, 170);
                _btnBakimTamamla.Anchor = AnchorStyles.Top | AnchorStyles.Right;
                _btnBakimTamamla.Location = new Point(_header.Width - _btnBakimTamamla.Width - 4, 8);
                _btnBakimTamamla.Enabled = false;
                _btnBakimTamamla.BackColor = Color.FromArgb(203, 213, 225);
                _btnBakimTamamla.Click += (s, e) => CompleteMaintenance();
                _header.Controls.Add(_btnBakimTamamla);
            }

            /* -------- Araç çubuğu -------- */
            _toolbar.Dock = DockStyle.Top;
            _toolbar.Height = 56;
            _toolbar.BackColor = Ui.Surface;

            var lblSearch = new Label
            {
                Text = "Ara:",
                AutoSize = true,
                Font = Ui.FontBold,
                ForeColor = Ui.TextMuted,
                Location = new Point(2, 17)
            };
            _txtSearch.Location = new Point(44, 11);
            _txtSearch.Width = 300;
            _txtSearch.Font = new Font("Segoe UI", 10f);
            _txtSearch.BorderStyle = BorderStyle.FixedSingle;
            _txtSearch.KeyDown += (s, e) =>
            {
                if (e.KeyCode == Keys.Enter)
                {
                    e.SuppressKeyPress = true;
                    LoadData();
                }
            };

            var btnSearch = Ui.MakeButton("Ara", Ui.Primary, 76);
            btnSearch.Location = new Point(352, 8);
            btnSearch.Click += (s, e) => LoadData();

            var btnClear = Ui.MakeButton("Temizle", Color.FromArgb(100, 116, 139), 92);
            btnClear.Location = new Point(436, 8);
            btnClear.Click += (s, e) => { _txtSearch.Text = string.Empty; LoadData(); };

            var btnRefresh = Ui.MakeButton("Yenile", Color.FromArgb(71, 85, 105), 88);
            btnRefresh.Click += (s, e) => LoadData();

            _btnNew = Ui.MakeButton("+ Yeni Kayıt", Ui.Primary, 130);
            _btnNew.Click += (s, e) => NewRecord();

            _btnEdit = Ui.MakeButton("Düzenle", Ui.Warning, 100);
            _btnEdit.Click += (s, e) => EditSelected();

            _btnDelete = Ui.MakeButton("Sil", Ui.Danger, 80);
            _btnDelete.Click += (s, e) => DeleteSelected();

            _toolbar.Controls.Add(lblSearch);
            _toolbar.Controls.Add(_txtSearch);
            _toolbar.Controls.Add(btnSearch);
            _toolbar.Controls.Add(btnClear);
            _toolbar.Controls.Add(btnRefresh);
            _toolbar.Controls.Add(_btnNew);
            _toolbar.Controls.Add(_btnEdit);
            _toolbar.Controls.Add(_btnDelete);
            _toolbar.Resize += (s, e) => LayoutToolbar();
            _toolbar.HandleCreated += (s, e) => LayoutToolbar();

            /* -------- Grid -------- */
            _grid.Dock = DockStyle.Fill;
            Ui.StyleGrid(_grid);
            _grid.SelectionChanged += (s, e) => UpdateButtons();
            _grid.CellDoubleClick += (s, e) =>
            {
                if (e.RowIndex >= 0) EditSelected();
            };
            _grid.CellFormatting += Grid_CellFormatting;
            _grid.DataBindingComplete += (s, e) => ApplyColumnFormatting();

            /* -------- Durum çubuğu -------- */
            _lblStatus.Dock = DockStyle.Bottom;
            _lblStatus.Height = 28;
            _lblStatus.TextAlign = ContentAlignment.MiddleLeft;
            _lblStatus.ForeColor = Ui.TextMuted;
            _lblStatus.Font = new Font("Segoe UI", 9f);
            _lblStatus.Text = "Yükleniyor...";

            Controls.Add(_grid);
            Controls.Add(_lblStatus);
            Controls.Add(_toolbar);
            Controls.Add(_header);

            Load += (s, e) => { LayoutToolbar(); LoadData(); };
        }

        private void LayoutToolbar()
        {
            int right = _toolbar.Width - 6;
            var buttons = new[] { _btnDelete, _btnEdit, _btnNew };
            foreach (var b in buttons)
            {
                if (b == null) continue;
                b.Location = new Point(right - b.Width, 8);
                b.Anchor = AnchorStyles.Top | AnchorStyles.Right;
                right -= b.Width + 8;
            }
            // Yenile butonu arama alanının yanında, sabit konumda
            Control refresh = null;
            foreach (Control c in _toolbar.Controls)
                if (c is Button && ((Button)c).Text == "Yenile") refresh = c;
            if (refresh != null)
            {
                refresh.Location = new Point(536, 8);
                refresh.Anchor = AnchorStyles.Top | AnchorStyles.Left;
            }
        }

        private void UpdateButtons()
        {
            bool hasRow = _grid.CurrentRow != null;
            _btnEdit.Enabled = hasRow;
            _btnDelete.Enabled = hasRow;
            if (!hasRow)
            {
                _btnEdit.BackColor = Color.FromArgb(203, 213, 225);
                _btnDelete.BackColor = Color.FromArgb(203, 213, 225);
            }
            else
            {
                _btnEdit.BackColor = Ui.Warning;
                _btnDelete.BackColor = Ui.Danger;
            }

            if (_btnBakimTamamla != null)
            {
                string durum = Convert.ToString(SelectedCell("Durum"));
                bool acik = durum == "Planlandi" || durum == "DevamEdiyor";
                _btnBakimTamamla.Enabled = acik;
                _btnBakimTamamla.BackColor = acik ? Ui.Primary : Color.FromArgb(203, 213, 225);
            }
        }

        public void LoadData()
        {
            try
            {
                Cursor = Cursors.WaitCursor;
                string search = _txtSearch.Text.Trim();
                object searchValue = search.Length == 0 ? (object)DBNull.Value : search;
                DataTable data = DbHelper.GetTable(_def.ListProc, new SqlParameter("@Arama", searchValue));
                _grid.DataSource = data;
                ApplyColumnFormatting();

                _lblStatus.Text = data.Rows.Count + " kayıt  |  " + _def.ListProc +
                    (search.Length > 0 ? "  |  arama: \"" + search + "\"" : string.Empty);
                UpdateButtons();
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Kayıtlar yüklenemedi:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                Cursor = Cursors.Default;
            }
        }

        private void ApplyColumnFormatting()
        {
            if (_grid.Columns.Count == 0) return;
            _grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;

            /* CheckBox sütunları metin olarak ("Aktif"/"Pasif") gösterilebilmesi için
               aynı ada sahip metin sütunlarıyla değiştirilir. */
            for (int i = _grid.Columns.Count - 1; i >= 0; i--)
            {
                var old = _grid.Columns[i] as DataGridViewCheckBoxColumn;
                if (old == null) continue;
                bool isVisible = _def.GridColumns == null || Array.IndexOf(_def.GridColumns, old.Name) >= 0;
                if (!isVisible) continue;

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

            foreach (DataGridViewColumn col in _grid.Columns)
            {
                bool visible = false;
                if (_def.GridColumns != null)
                {
                    foreach (var name in _def.GridColumns)
                        if (name == col.Name) { visible = true; break; }
                }
                else visible = true;
                col.Visible = visible;
                if (!visible) continue;

                string n = col.Name;
                if (n.Contains("Fiyat") || n.Contains("Tutar") || n == "Ucret" || n == "GunlukUcret")
                {
                    col.DefaultCellStyle.Format = "N2";
                    col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                    col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
                if (n == "MaksimumBoy" || n == "BoyMetre")
                {
                    col.DefaultCellStyle.Format = "N2";
                    col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                    col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
                if (n.EndsWith("ID") || n == "Adet" || n == "StokMiktari" || n == "KritikStok" ||
                    n == "SadakatPuani" || n == "SiparisSayisi" || n == "KalemSayisi" ||
                    n == "Miktar" || n == "UretimYili" || n == "TahminiSureGun" ||
                    n == "YerSayisi" || n == "DoluYerSayisi" || n == "TekneSayisi" ||
                    n == "AktifSozlesmeSayisi" || n == "BakimSayisi" || n == "IsSayisi" ||
                    n == "SozlesmeSayisi")
                {
                    col.DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleRight;
                    col.HeaderCell.Style.Alignment = DataGridViewContentAlignment.MiddleRight;
                }
                if (n == "BaslangicTarihi" || n == "BitisTarihi")
                    col.DefaultCellStyle.Format = "dd.MM.yyyy";
                if (n == "OdemeTarihi" || n == "TuketimTarihi" || n == "KayitTarihi" || n == "SozlesmeTarihi")
                    col.DefaultCellStyle.Format = "dd.MM.yyyy HH:mm";

                string header;
                if (HeaderMap.TryGetValue(n, out header)) col.HeaderText = header;
                col.FillWeight = WeightFor(n);
            }
        }

        private static float WeightFor(string n)
        {
            switch (n)
            {
                case "SozlesmeID": return 76f;
                case "IskeleID":
                case "SezonID":
                case "BaglamaYeriID":
                case "SahipID":
                case "TekneID":
                case "PersonelID":
                case "BakimTuruID":
                case "OdemeID":
                case "BakimID":
                case "TuketimID": return 58f;
                case "SezonAdi":
                case "IskeleAdi": return 150f;
                case "TurAdi": return 175f;
                case "AdSoyad": return 145f;
                case "SahipAdSoyad": return 116f;
                case "TekneAdi": return 125f;
                case "Email": return 195f;
                case "Aciklama": return 250f;
                case "BakimTuruAdi": return 178f;
                case "PersonelAdSoyad": return 112f;
                case "Gorev": return 150f;
                case "RuhsatNo": return 108f;
                case "TekneTipi": return 98f;
                case "FaturaNo": return 138f;
                case "OdemeYontemi":
                case "OdemeDurumu":
                case "TuketimTuru": return 82f;
                case "YerKodu": return 74f;
                case "BaslangicTarihi":
                case "BitisTarihi": return 88f;
                case "OdemeTarihi":
                case "TuketimTarihi": return 102f;
                case "Durum": return 96f;
                case "Aktif": return 64f;
                case "YerSayisi":
                case "DoluYerSayisi":
                case "TekneSayisi":
                case "BakimSayisi":
                case "IsSayisi":
                case "SozlesmeSayisi":
                case "AktifSozlesmeSayisi":
                case "TahminiSureGun": return 84f;
                case "MaksimumBoy":
                case "BoyMetre":
                case "UretimYili":
                case "Miktar": return 80f;
                case "BirimFiyat": return 94f;
                case "Tutar":
                case "Ucret":
                case "OdenenTutar":
                case "KalanTutar":
                case "GunlukUcret": return 90f;
                default: return 95f;
            }
        }

        private void Grid_CellFormatting(object sender, DataGridViewCellFormattingEventArgs e)
        {
            if (e.RowIndex < 0 || e.ColumnIndex < 0) return;
            string column = _grid.Columns[e.ColumnIndex].Name;
            object value = e.Value;

            if (value is bool)
            {
                bool b = (bool)value;
                if (column == "Aktif") { e.Value = b ? "Aktif" : "Pasif"; e.FormattingApplied = true; return; }
                if (column == "Varsayilan") { e.Value = b ? "Evet" : "Hayır"; e.FormattingApplied = true; return; }
            }

            string text = value as string;
            if (text == null) return;
            if (column == "Durum" || column == "OdemeDurumu" || column == "OdemeYontemi" ||
                column == "TuketimTuru" || column == "TekneTipi" || column == "StokDurumu")
            {
                e.Value = Ui.DisplayCode(text);
                e.FormattingApplied = true;
            }
        }

        private int? SelectedKey()
        {
            if (_grid.CurrentRow == null) return null;
            DataGridViewCell cell;
            try { cell = _grid.CurrentRow.Cells[_def.KeyField]; }
            catch { return null; }
            if (cell == null || cell.Value == null || cell.Value == DBNull.Value) return null;
            return Convert.ToInt32(cell.Value);
        }

        private object SelectedCell(string columnName)
        {
            if (_grid.CurrentRow == null) return null;
            try { return _grid.CurrentRow.Cells[columnName].Value; }
            catch { return null; }
        }

        private void CreateContract()
        {
            try
            {
                using (var dlg = new SozlesmeOlusturDialog())
                {
                    if (dlg.ShowDialog(FindForm()) != DialogResult.OK) return;
                    LoadData();
                    string info = "Sözleşme #" + dlg.CreatedSozlesmeID + " oluşturuldu";
                    if (dlg.CreatedOdemeID.HasValue)
                        info += "  |  ilk ödeme #" + dlg.CreatedOdemeID.Value;
                    _lblStatus.Text = info + "  |  usp_Sozlesme_Olustur";
                }
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Sözleşme ekranı açılamadı:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void CompleteMaintenance()
        {
            int? key = SelectedKey();
            if (!key.HasValue) return;

            string ozet = "Bakım #" + key.Value;
            object tekne = SelectedCell("TekneAdi");
            object tur = SelectedCell("BakimTuruAdi");
            if (tekne != null && tekne != DBNull.Value) ozet += "  |  " + tekne;
            if (tur != null && tur != DBNull.Value) ozet += " - " + tur;

            DateTime baslangic = DateTime.Today;
            object bas = SelectedCell("BaslangicTarihi");
            if (bas != null && bas != DBNull.Value) baslangic = Convert.ToDateTime(bas);

            try
            {
                using (var dlg = new BakimTamamlaDialog(key.Value, ozet, baslangic))
                {
                    if (dlg.ShowDialog(FindForm()) != DialogResult.OK) return;
                    LoadData();
                    _lblStatus.Text = "Bakım #" + key.Value + " tamamlandı  |  usp_BakimIsleri_Tamamla";
                }
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Bakım tamamlama ekranı açılamadı:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void NewRecord()
        {
            try
            {
                using (var dlg = new CrudDialog(_def, null, false))
                {
                    if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
                    {
                        LoadData();
                        _lblStatus.Text = "Yeni kayıt eklendi  |  " + _def.InsertProc;
                    }
                }
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Form açılamadı:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void EditSelected()
        {
            int? key = SelectedKey();
            if (!key.HasValue) return;
            try
            {
                DataTable detail = DbHelper.GetTable(_def.GetProc, new SqlParameter("@" + _def.KeyField, key.Value));
                if (detail.Rows.Count == 0)
                {
                    MessageBox.Show(FindForm(), "Kayıt bulunamadı.", "MarinaDB",
                        MessageBoxButtons.OK, MessageBoxIcon.Information);
                    LoadData();
                    return;
                }
                using (var dlg = new CrudDialog(_def, detail.Rows[0], true))
                {
                    if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
                    {
                        LoadData();
                        _lblStatus.Text = "Kayıt güncellendi  |  " + _def.UpdateProc;
                    }
                }
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Kayıt açılamadı:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void DeleteSelected()
        {
            int? key = SelectedKey();
            if (!key.HasValue) return;

            string warning = _def.Key == "teknesahipleri"
                ? "Tekne sahibi fiziksel olarak silinmez; INSTEAD OF DELETE trigger'ı ile pasife alınır (soft delete).\n\nDevam edilsin mi?"
                : "Bu kaydı silmek istediğinize emin misiniz?";

            var answer = MessageBox.Show(FindForm(),
                warning + "\n\n" + _def.Title + " #" + key.Value,
                "Silme Onayı", MessageBoxButtons.YesNo, MessageBoxIcon.Question, MessageBoxDefaultButton.Button2);
            if (answer != DialogResult.Yes) return;

            try
            {
                DbHelper.GetTable(_def.DeleteProc, new SqlParameter("@" + _def.KeyField, key.Value));
                LoadData();
                _lblStatus.Text = (_def.Key == "teknesahipleri"
                    ? "Tekne sahibi pasife alındı (soft delete)  |  "
                    : "Kayıt silindi  |  ") + _def.DeleteProc;
            }
            catch (SqlException ex)
            {
                MessageBox.Show(FindForm(), "Silme işlemi başarısız:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }
    }
}
