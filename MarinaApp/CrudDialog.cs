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
    /// Tablo tanımına göre dinamik olarak oluşturulan ekle/düzenle formu.
    /// Kaydetme işlemi ilgili Ekle veya Guncelle stored procedure'ünü çağırır.
    /// </summary>
    public class CrudDialog : Form
    {
        private readonly TableDef _def;
        private readonly bool _isEdit;
        private readonly DataRow _row;
        private readonly Dictionary<string, Control> _inputs = new Dictionary<string, Control>();
        private readonly string _keyText = string.Empty;

        public CrudDialog(TableDef def, DataRow row, bool isEdit)
        {
            _def = def;
            _isEdit = isEdit;
            _row = row;

            /* Düzenlenen kaydın numarası başlıkta gösterilir; kayıt Getir prosedüründen gelir. */
            if (_isEdit && row != null && row.Table.Columns.Contains(def.KeyField))
            {
                object keyValue = row[def.KeyField];
                if (keyValue != null && keyValue != DBNull.Value)
                    _keyText = " #" + Convert.ToString(keyValue);
            }

            Text = (_isEdit ? "Kayıt Düzenle" : "Yeni Kayıt") + " - " + def.Title + _keyText;
            Font = new Font("Segoe UI", 9.5f);
            BackColor = Color.White;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ShowInTaskbar = false;
            ClientSize = new Size(620, 620);

            BuildUi();
        }

        private void BuildUi()
        {
            var header = new Panel { Dock = DockStyle.Top, Height = 78, BackColor = Ui.SidebarBg };
            header.Controls.Add(new Label
            {
                Text = (_isEdit ? "Kaydı Düzenle" : "Yeni Kayıt Ekle") + _keyText,
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 14f, FontStyle.Bold),
                AutoSize = true,
                Location = new Point(22, 14)
            });
            header.Controls.Add(new Label
            {
                Text = _def.Title + "  |  " +
                       (_isEdit ? _def.GetProc + " → " + _def.UpdateProc : _def.InsertProc),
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

            var btnSave = Ui.MakeButton(_isEdit ? "Güncelle" : "Kaydet", Ui.Primary, 130);
            btnSave.Anchor = AnchorStyles.Top | AnchorStyles.Right;
            btnSave.Location = new Point(footer.Width - 264, 15);
            btnSave.Click += Save_Click;

            footer.Controls.Add(btnCancel);
            footer.Controls.Add(btnSave);
            CancelButton = btnCancel;

            var table = new TableLayoutPanel
            {
                Dock = DockStyle.Fill,
                AutoScroll = true,
                ColumnCount = 2,
                Padding = new Padding(24, 18, 24, 12),
                BackColor = Color.White
            };
            table.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 180f));
            table.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100f));

            int rowIndex = 0;
            foreach (var field in _def.Fields)
            {
                if (field.IsKey)
                {
                    if (!_isEdit) continue;
                }
                else
                {
                    /* Bu modda stored procedure'e gönderilmeyen alanları gizle. */
                    if (_isEdit && !field.SendOnUpdate) continue;
                    if (!_isEdit && !field.SendOnInsert) continue;
                }

                table.RowStyles.Add(new RowStyle(SizeType.AutoSize));
                var label = new Label
                {
                    Text = field.Label,
                    AutoSize = true,
                    Anchor = AnchorStyles.Left,
                    ForeColor = Ui.TextMuted,
                    Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                    Margin = new Padding(0, 9, 10, 9)
                };
                table.Controls.Add(label, 0, rowIndex);

                Control input;
                if (field.IsKey)
                {
                    input = new TextBox
                    {
                        ReadOnly = true,
                        TabStop = false,
                        Text = Convert.ToString(_row[field.Name]),
                        BackColor = Color.FromArgb(241, 245, 249),
                        BorderStyle = BorderStyle.FixedSingle,
                        Dock = DockStyle.Fill,
                        Margin = new Padding(0, 6, 0, 6)
                    };
                }
                else
                {
                    input = CreateInput(field);
                    if (input is TextBox && ((TextBox)input).Multiline)
                        input.Margin = new Padding(0, 4, 0, 6);
                    else if (input is CheckBox)
                        input.Margin = new Padding(0, 9, 0, 6);
                    else
                        input.Margin = new Padding(0, 6, 0, 6);

                    if (_isEdit && _row != null)
                        SetValue(field, input, _row[field.Name]);
                    else
                        SetDefault(field, input);

                    _inputs[field.Name] = input;
                }

                table.Controls.Add(input, 1, rowIndex);
                rowIndex++;
            }

            /* Artan dikey alanı boş bir satır emsin; alan satırları gereksiz uzamasın. */
            table.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));
            var spacer = new Panel { Dock = DockStyle.Fill, Margin = Padding.Empty };
            table.Controls.Add(spacer, 0, rowIndex);
            table.SetColumnSpan(spacer, 2);

            Controls.Add(table);
            Controls.Add(footer);
            Controls.Add(header);
        }

        private Control CreateInput(FieldDef field)
        {
            var font = new Font("Segoe UI", 10f);
            switch (field.Kind)
            {
                case FieldKind.Text:
                {
                    var tb = new TextBox
                    {
                        BorderStyle = BorderStyle.FixedSingle,
                        Font = font,
                        Dock = DockStyle.Fill
                    };
                    if (field.Multiline)
                    {
                        tb.Multiline = true;
                        tb.Height = 62;
                        tb.ScrollBars = ScrollBars.Vertical;
                    }
                    return tb;
                }
                case FieldKind.Integer:
                {
                    if (field.Nullable)
                    {
                        return new TextBox
                        {
                            BorderStyle = BorderStyle.FixedSingle,
                            Font = font,
                            Dock = DockStyle.Fill,
                            TextAlign = HorizontalAlignment.Right
                        };
                    }
                    return new NumericUpDown
                    {
                        Minimum = -2147483648M,
                        Maximum = 2147483647M,
                        DecimalPlaces = 0,
                        ThousandsSeparator = true,
                        Font = font,
                        Dock = DockStyle.Fill
                    };
                }
                case FieldKind.Decimal:
                {
                    if (field.Nullable)
                    {
                        return new TextBox
                        {
                            BorderStyle = BorderStyle.FixedSingle,
                            Font = font,
                            Dock = DockStyle.Fill,
                            TextAlign = HorizontalAlignment.Right
                        };
                    }
                    return new NumericUpDown
                    {
                        Minimum = 0M,
                        Maximum = 999999999999M,
                        DecimalPlaces = 2,
                        ThousandsSeparator = true,
                        Increment = 1M,
                        Font = font,
                        Dock = DockStyle.Fill,
                        TextAlign = HorizontalAlignment.Right
                    };
                }
                case FieldKind.Date:
                {
                    return new DateTimePicker
                    {
                        Format = DateTimePickerFormat.Custom,
                        CustomFormat = "dd.MM.yyyy",
                        ShowCheckBox = field.Nullable,
                        Font = font,
                        Dock = DockStyle.Fill
                    };
                }
                case FieldKind.Bool:
                {
                    return new CheckBox
                    {
                        AutoSize = true,
                        BackColor = Color.White,
                        Font = font,
                        Margin = new Padding(0, 9, 0, 6)
                    };
                }
                case FieldKind.Combo:
                {
                    var combo = new ComboBox
                    {
                        DropDownStyle = ComboBoxStyle.DropDownList,
                        Font = font,
                        Dock = DockStyle.Fill
                    };
                    if (field.Items != null) combo.Items.AddRange(field.Items);
                    return combo;
                }
                case FieldKind.Lookup:
                {
                    var combo = new ComboBox
                    {
                        DropDownStyle = ComboBoxStyle.DropDownList,
                        Font = font,
                        Dock = DockStyle.Fill
                    };
                    var lookupTable = DbHelper.LoadLookup(field);
                    if (field.Nullable)
                    {
                        /* "Seçilmedi" satırı için DBNull yerine 0 anahtarı kullanılır;
                           böylece SelectedIndex = 0 güvenli çalışır. */
                        var blank = lookupTable.NewRow();
                        blank[field.LookupValueMember] = 0;
                        blank["Gorunen"] = "(Seçilmedi)";
                        lookupTable.Rows.InsertAt(blank, 0);
                    }
                    combo.DataSource = lookupTable;
                    combo.DisplayMember = "Gorunen";
                    combo.ValueMember = field.LookupValueMember;
                    return combo;
                }
                default:
                    return new TextBox { Dock = DockStyle.Fill };
            }
        }

        private void SetDefault(FieldDef field, Control input)
        {
            switch (field.Kind)
            {
                case FieldKind.Text:
                    ((TextBox)input).Text = field.DefaultValue ?? string.Empty;
                    break;
                case FieldKind.Integer:
                    if (field.Nullable)
                    {
                        ((TextBox)input).Text = field.DefaultValue ?? string.Empty;
                    }
                    else
                    {
                        var n = (NumericUpDown)input;
                        decimal v;
                        n.Value = decimal.TryParse(field.DefaultValue, out v) ? v : 0M;
                    }
                    break;
                case FieldKind.Decimal:
                    if (field.Nullable)
                        ((TextBox)input).Text = field.DefaultValue ?? string.Empty;
                    else
                    {
                        var n = (NumericUpDown)input;
                        decimal v;
                        n.Value = decimal.TryParse(field.DefaultValue, out v) ? v : 0M;
                    }
                    break;
                case FieldKind.Date:
                {
                    var dtp = (DateTimePicker)input;
                    if (field.Nullable)
                    {
                        dtp.Checked = false;
                    }
                    else
                    {
                        dtp.Checked = true;
                        dtp.Value = DateTime.Today;
                    }
                    break;
                }
                case FieldKind.Bool:
                    ((CheckBox)input).Checked = string.Equals(field.DefaultValue, "true", StringComparison.OrdinalIgnoreCase);
                    break;
                case FieldKind.Combo:
                {
                    var combo = (ComboBox)input;
                    if (!string.IsNullOrEmpty(field.DefaultValue))
                        combo.SelectedItem = field.DefaultValue;
                    if (combo.SelectedIndex < 0 && combo.Items.Count > 0)
                        combo.SelectedIndex = 0;
                    break;
                }
                case FieldKind.Lookup:
                {
                    var combo = (ComboBox)input;
                    if (field.Nullable)
                        combo.SelectedIndex = 0;
                    else if (combo.Items.Count > 0)
                        combo.SelectedIndex = 0;
                    break;
                }
            }
        }

        private void SetValue(FieldDef field, Control input, object value)
        {
            bool isNull = value == null || value == DBNull.Value;
            switch (field.Kind)
            {
                case FieldKind.Text:
                    ((TextBox)input).Text = isNull ? string.Empty : Convert.ToString(value);
                    break;
                case FieldKind.Integer:
                    if (field.Nullable)
                        ((TextBox)input).Text = isNull ? string.Empty : Convert.ToInt32(value).ToString(CultureInfo.InvariantCulture);
                    else
                        ((NumericUpDown)input).Value = isNull ? 0M : Convert.ToDecimal(value);
                    break;
                case FieldKind.Decimal:
                    if (field.Nullable)
                        ((TextBox)input).Text = isNull ? string.Empty : Convert.ToDecimal(value).ToString("0.##", CultureInfo.InvariantCulture);
                    else
                        ((NumericUpDown)input).Value = isNull ? 0M : Convert.ToDecimal(value);
                    break;
                case FieldKind.Date:
                {
                    var dtp = (DateTimePicker)input;
                    if (field.Nullable)
                    {
                        dtp.Checked = !isNull;
                        if (!isNull) dtp.Value = Convert.ToDateTime(value);
                    }
                    else
                    {
                        dtp.Value = isNull ? DateTime.Today : Convert.ToDateTime(value);
                    }
                    break;
                }
                case FieldKind.Bool:
                    ((CheckBox)input).Checked = !isNull && Convert.ToBoolean(value);
                    break;
                case FieldKind.Combo:
                {
                    var combo = (ComboBox)input;
                    combo.SelectedItem = isNull ? null : Convert.ToString(value);
                    if (combo.SelectedIndex < 0 && combo.Items.Count > 0) combo.SelectedIndex = 0;
                    break;
                }
                case FieldKind.Lookup:
                {
                    var combo = (ComboBox)input;
                    if (isNull)
                    {
                        if (field.Nullable) combo.SelectedIndex = 0;
                        else combo.SelectedIndex = combo.Items.Count > 0 ? 0 : -1;
                    }
                    else
                    {
                        try
                        {
                            int id = Convert.ToInt32(value);
                            if (field.Nullable && id == 0) combo.SelectedIndex = 0;
                            else combo.SelectedValue = id;
                            if (combo.SelectedIndex < 0) combo.SelectedIndex = combo.Items.Count > 0 ? 0 : -1;
                        }
                        catch
                        {
                            combo.SelectedIndex = combo.Items.Count > 0 ? 0 : -1;
                        }
                    }
                    break;
                }
            }
        }

        private object GetValue(FieldDef field)
        {
            var input = _inputs[field.Name];
            switch (field.Kind)
            {
                case FieldKind.Text:
                {
                    var text = ((TextBox)input).Text.Trim();
                    if (text.Length == 0)
                        return field.Nullable ? (object)DBNull.Value : string.Empty;
                    return text;
                }
                case FieldKind.Integer:
                    if (field.Nullable)
                    {
                        var text = ((TextBox)input).Text.Trim();
                        if (text.Length == 0) return DBNull.Value;
                        int parsed;
                        if (!int.TryParse(text, NumberStyles.Integer, CultureInfo.InvariantCulture, out parsed))
                            throw new ApplicationException(field.Label + " için geçerli bir tam sayı girin.");
                        return parsed;
                    }
                    return (int)((NumericUpDown)input).Value;
                case FieldKind.Decimal:
                    if (field.Nullable)
                    {
                        var text = ((TextBox)input).Text.Trim();
                        if (text.Length == 0) return DBNull.Value;
                        decimal parsed;
                        var normalized = text.Replace(",", ".");
                        if (!decimal.TryParse(normalized, NumberStyles.Any, CultureInfo.InvariantCulture, out parsed))
                            throw new ApplicationException(field.Label + " için geçerli bir sayı girin.");
                        return parsed;
                    }
                    return ((NumericUpDown)input).Value;
                case FieldKind.Date:
                {
                    var dtp = (DateTimePicker)input;
                    if (field.Nullable) return dtp.Checked ? (object)dtp.Value.Date : DBNull.Value;
                    return dtp.Value.Date;
                }
                case FieldKind.Bool:
                    return ((CheckBox)input).Checked;
                case FieldKind.Combo:
                    return ((ComboBox)input).SelectedItem;
                case FieldKind.Lookup:
                {
                    var selected = ((ComboBox)input).SelectedValue;
                    if (selected == null || selected == DBNull.Value) return DBNull.Value;
                    int id = Convert.ToInt32(selected);
                    if (field.Nullable && id == 0) return DBNull.Value;
                    return id;
                }
            }
            return DBNull.Value;
        }

        private void Save_Click(object sender, EventArgs e)
        {
            try
            {
                var parameters = new List<SqlParameter>();
                if (_isEdit)
                {
                    int keyValue = Convert.ToInt32(_row[_def.KeyField]);
                    parameters.Add(new SqlParameter(_def.KeyField, keyValue));
                }

                foreach (var field in _def.Fields)
                {
                    if (field.IsKey) continue;
                    if (_isEdit && !field.SendOnUpdate) continue;
                    if (!_isEdit && !field.SendOnInsert) continue;
                    parameters.Add(new SqlParameter(field.Name, GetValue(field)));
                }

                string proc = _isEdit ? _def.UpdateProc : _def.InsertProc;
                DbHelper.GetTable(proc, parameters.ToArray());

                DialogResult = DialogResult.OK;
                Close();
            }
            catch (ApplicationException ex)
            {
                MessageBox.Show(this, ex.Message, "Eksik / Hatalı Bilgi", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (SqlException ex)
            {
                MessageBox.Show(this, "İşlem başarısız:\n\n" + ex.Message, "MarinaDB", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (Exception ex)
            {
                MessageBox.Show(this, "Beklenmeyen hata:\n\n" + ex.Message, "MarinaDB", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
