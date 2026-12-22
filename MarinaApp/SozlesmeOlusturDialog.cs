using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.Windows.Forms;

namespace MarinaApp
{
    /// <summary>
    /// Sözleşme + isteğe bağlı ilk ödemeyi tek transaction'da oluşturan form.
    /// Kaydetme işlemi usp_Sozlesme_Olustur stored procedure'ünü çağırır.
    /// </summary>
    public class SozlesmeOlusturDialog : Form
    {
        private readonly ComboBox _cmbTekne = new ComboBox();
        private readonly ComboBox _cmbYer = new ComboBox();
        private readonly ComboBox _cmbSezon = new ComboBox();
        private readonly DateTimePicker _dtBaslangic = new DateTimePicker();
        private readonly DateTimePicker _dtBitis = new DateTimePicker();
        private readonly NumericUpDown _numUcret = new NumericUpDown();
        private readonly TextBox _txtNotlar = new TextBox();
        private readonly TextBox _txtIlkOdeme = new TextBox();
        private readonly ComboBox _cmbOdemeYontemi = new ComboBox();

        public int CreatedSozlesmeID { get; private set; }
        public int? CreatedOdemeID { get; private set; }

        public SozlesmeOlusturDialog()
        {
            Text = "Sözleşme Oluştur";
            Font = new Font("Segoe UI", 9.5f);
            BackColor = Color.White;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ShowInTaskbar = false;
            ClientSize = new Size(640, 668);

            BindLookup(_cmbTekne, "TekneID");
            BindLookup(_cmbYer, "BaglamaYeriID");
            BindLookup(_cmbSezon, "SezonID");
            BuildUi();
        }

        private static void BindLookup(ComboBox combo, string fieldName)
        {
            var field = Catalog.ByKey("sozlesmeler").Field(fieldName);
            combo.DropDownStyle = ComboBoxStyle.DropDownList;
            combo.Font = new Font("Segoe UI", 10f);
            combo.Dock = DockStyle.Fill;
            combo.DataSource = DbHelper.LoadLookup(field);
            combo.DisplayMember = "Gorunen";
            combo.ValueMember = field.LookupValueMember;
        }

        private void BuildUi()
        {
            var header = new Panel { Dock = DockStyle.Top, Height = 78, BackColor = Ui.SidebarBg };
            header.Controls.Add(new Label
            {
                Text = "Sözleşme Oluştur",
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 14f, FontStyle.Bold),
                AutoSize = true,
                Location = new Point(22, 14)
            });
            header.Controls.Add(new Label
            {
                Text = "Sözleşmeler  |  usp_Sozlesme_Olustur  |  ilk ödeme isteğe bağlı",
                ForeColor = Color.FromArgb(148, 163, 184),
                Font = new Font("Segoe UI", 9f),
                AutoSize = true,
                Location = new Point(24, 46)
            });

            var footer = new Panel { Dock = DockStyle.Bottom, Height = 66, BackColor = Color.White };
            footer.Paint += (s, e) =>
            {
                using (var pen = new Pen(Ui.BorderColor))
                    e.Graphics.DrawLine(pen, 0, 0, footer.Width, 0);
            };

            var btnCancel = Ui.MakeButton("Vazgeç", Color.FromArgb(100, 116, 139), 100);
            btnCancel.Anchor = AnchorStyles.Top | AnchorStyles.Right;
            btnCancel.Location = new Point(footer.Width - 122, 15);
            btnCancel.Click += (s, e) => { DialogResult = DialogResult.Cancel; Close(); };

            var btnSave = Ui.MakeButton("Oluştur", Ui.Primary, 130);
            btnSave.Anchor = AnchorStyles.Top | AnchorStyles.Right;
            btnSave.Location = new Point(footer.Width - 264, 15);
            btnSave.Click += Create_Click;

            footer.Controls.Add(btnCancel);
            footer.Controls.Add(btnSave);
            CancelButton = btnCancel;

            var table = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                AutoScroll = true,
                ColumnCount = 2,
                Padding = new Padding(24, 16, 24, 12),
                BackColor = Color.White
            };
            table.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 190f));
            table.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f));

            ConfigureInputs();

            int row = 0;
            AddRow(table, ref row, "Tekne", _cmbTekne);
            AddRow(table, ref row, "Bağlama Yeri", _cmbYer);
            AddRow(table, ref row, "Sezon", _cmbSezon);
            AddRow(table, ref row, "Başlangıç Tarihi", _dtBaslangic);
            AddRow(table, ref row, "Bitiş Tarihi", _dtBitis);
            AddRow(table, ref row, "Sözleşme Ücreti (TL)", _numUcret);
            AddRow(table, ref row, "Notlar", _txtNotlar);

            /* İlk ödeme bölümü */
            var lblSection = new Label
            {
                Text = "İLK ÖDEME (İSTEĞE BAĞLI)",
                AutoSize = true,
                Font = new Font("Segoe UI", 9f, FontStyle.Bold),
                ForeColor = Ui.Primary,
                Margin = new Padding(0, 14, 0, 4)
            };
            table.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            table.Controls.Add(lblSection, 0, row);
            table.SetColumnSpan(lblSection, 2);
            row++;

            AddRow(table, ref row, "İlk Ödeme Tutarı (TL)", _txtIlkOdeme);
            AddRow(table, ref row, "Ödeme Yöntemi", _cmbOdemeYontemi);

            var hint = new Label
            {
                Text = "Tutar boş bırakılırsa yalnızca sözleşme oluşturulur; ilk ödeme aynı işlemde kaydedilir.",
                AutoSize = true,
                Font = new Font("Segoe UI", 8.5f),
                ForeColor = Ui.TextMuted,
                Margin = new Padding(0, 4, 0, 4)
            };
            table.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            table.Controls.Add(hint, 0, row);
            table.SetColumnSpan(hint, 2);
            row++;

            /* Artan dikey alanı boş bir satır emsin. */
            table.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));
            var spacer = new Panel { Dock = DockStyle.Fill, Margin = Padding.Empty };
            table.Controls.Add(spacer, 0, row);
            table.SetColumnSpan(spacer, 2);

            Controls.Add(table);
            Controls.Add(footer);
            Controls.Add(header);
        }

        private void ConfigureInputs()
        {
            var inputFont = new Font("Segoe UI", 10f);

            _dtBaslangic.Format = DateTimePickerFormat.Custom;
            _dtBaslangic.CustomFormat = "dd.MM.yyyy";
            _dtBaslangic.Font = inputFont;
            _dtBaslangic.Dock = DockStyle.Fill;
            _dtBaslangic.Value = DateTime.Today;

            _dtBitis.Format = DateTimePickerFormat.Custom;
            _dtBitis.CustomFormat = "dd.MM.yyyy";
            _dtBitis.Font = inputFont;
            _dtBitis.Dock = DockStyle.Fill;
            _dtBitis.Value = DateTime.Today.AddMonths(6);

            _numUcret.Minimum = 0M;
            _numUcret.Maximum = 999999999999M;
            _numUcret.DecimalPlaces = 2;
            _numUcret.ThousandsSeparator = true;
            _numUcret.Increment = 100M;
            _numUcret.Font = inputFont;
            _numUcret.Dock = DockStyle.Fill;
            _numUcret.TextAlign = HorizontalAlignment.Right;

            _txtNotlar.Multiline = true;
            _txtNotlar.Height = 58;
            _txtNotlar.ScrollBars = ScrollBars.Vertical;
            _txtNotlar.BorderStyle = BorderStyle.FixedSingle;
            _txtNotlar.Font = inputFont;
            _txtNotlar.Dock = DockStyle.Fill;

            _txtIlkOdeme.BorderStyle = BorderStyle.FixedSingle;
            _txtIlkOdeme.Font = inputFont;
            _txtIlkOdeme.Dock = DockStyle.Fill;
            _txtIlkOdeme.TextAlign = HorizontalAlignment.Right;
            _txtIlkOdeme.TextChanged += (s, e) => UpdatePaymentMethodState();

            _cmbOdemeYontemi.DropDownStyle = ComboBoxStyle.DropDownList;
            _cmbOdemeYontemi.Font = inputFont;
            _cmbOdemeYontemi.Dock = DockStyle.Fill;
            _cmbOdemeYontemi.Items.AddRange(new object[] { "KrediKarti", "Havale", "Nakit", "Online" });
            _cmbOdemeYontemi.SelectedIndex = 0;
            UpdatePaymentMethodState();
        }

        private void UpdatePaymentMethodState()
        {
            _cmbOdemeYontemi.Enabled = _txtIlkOdeme.Text.Trim().Length > 0;
        }

        private static void AddRow(TableLayoutPanel table, ref int row, string labelText, Control input)
        {
            table.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            var label = new Label
            {
                Text = labelText,
                AutoSize = true,
                Anchor = AnchorStyles.Left,
                ForeColor = Ui.TextMuted,
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                Margin = new Padding(0, 9, 10, 9)
            };
            table.Controls.Add(label, 0, row);
            table.Controls.Add(input, 1, row);
            if (input is TextBox && ((TextBox)input).Multiline)
                input.Margin = new Padding(0, 4, 0, 6);
            else
                input.Margin = new Padding(0, 6, 0, 6);
            row++;
        }

        private void Create_Click(object sender, EventArgs e)
        {
            try
            {
                int tekneId = SelectedId(_cmbTekne, "Tekne");
                int yerId = SelectedId(_cmbYer, "Bağlama Yeri");
                int sezonId = SelectedId(_cmbSezon, "Sezon");

                if (_dtBitis.Value.Date < _dtBaslangic.Value.Date)
                    throw new ApplicationException("Bitiş tarihi başlangıç tarihinden önce olamaz.");

                decimal? ilkOdeme = null;
                string yontem = null;
                string raw = _txtIlkOdeme.Text.Trim();
                if (raw.Length > 0)
                {
                    decimal parsed;
                    if (!decimal.TryParse(raw.Replace(",", "."), NumberStyles.Any, CultureInfo.InvariantCulture, out parsed) || parsed <= 0)
                        throw new ApplicationException("İlk ödeme tutarı sıfırdan büyük geçerli bir sayı olmalıdır.");
                    ilkOdeme = parsed;
                    yontem = Convert.ToString(_cmbOdemeYontemi.SelectedItem);
                }

                string notlar = _txtNotlar.Text.Trim();
                var parameters = new List<SqlParameter>
                {
                    new SqlParameter("@TekneID", tekneId),
                    new SqlParameter("@BaglamaYeriID", yerId),
                    new SqlParameter("@SezonID", sezonId),
                    new SqlParameter("@BaslangicTarihi", _dtBaslangic.Value.Date),
                    new SqlParameter("@BitisTarihi", _dtBitis.Value.Date),
                    new SqlParameter("@Ucret", _numUcret.Value),
                    new SqlParameter("@Notlar", notlar.Length == 0 ? (object)DBNull.Value : notlar),
                    new SqlParameter("@IlkOdemeTutari", ilkOdeme.HasValue ? (object)ilkOdeme.Value : DBNull.Value),
                    new SqlParameter("@OdemeYontemi", yontem == null ? (object)DBNull.Value : yontem)
                };

                DataTable result = DbHelper.GetTable("usp_Sozlesme_Olustur", parameters.ToArray());
                if (result.Rows.Count > 0)
                {
                    CreatedSozlesmeID = Convert.ToInt32(result.Rows[0]["SozlesmeID"]);
                    object odeme = result.Rows[0]["OdemeID"];
                    CreatedOdemeID = odeme == null || odeme == DBNull.Value ? (int?)null : Convert.ToInt32(odeme);
                }

                DialogResult = DialogResult.OK;
                Close();
            }
            catch (ApplicationException ex)
            {
                MessageBox.Show(this, ex.Message, "Eksik / Hatalı Bilgi", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (SqlException ex)
            {
                MessageBox.Show(this, "Sözleşme oluşturulamadı:\n\n" + ex.Message, "MarinaDB", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (Exception ex)
            {
                MessageBox.Show(this, "Beklenmeyen hata:\n\n" + ex.Message, "MarinaDB", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private static int SelectedId(ComboBox combo, string label)
        {
            object value = combo.SelectedValue;
            int id;
            if (value == null || value == DBNull.Value || !int.TryParse(value.ToString(), out id) || id <= 0)
                throw new ApplicationException(label + " seçilmelidir.");
            return id;
        }
    }
}
