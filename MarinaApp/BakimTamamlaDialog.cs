using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Windows.Forms;

namespace MarinaApp
{
    /// <summary>
    /// Seçili bakım işini bitiş tarihiyle tamamlar.
    /// Kaydetme işlemi usp_BakimIsleri_Tamamla stored procedure'ünü çağırır.
    /// </summary>
    public class BakimTamamlaDialog : Form
    {
        private readonly int _bakimID;
        private readonly DateTimePicker _dtBitis = new DateTimePicker();

        public BakimTamamlaDialog(int bakimID, string ozet, DateTime baslangicTarihi)
        {
            _bakimID = bakimID;

            Text = "Bakımı Tamamla";
            Font = new Font("Segoe UI", 9.5f);
            BackColor = Color.White;
            StartPosition = FormStartPosition.CenterParent;
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            ShowInTaskbar = false;
            ClientSize = new Size(560, 300);

            var header = new Panel { Dock = DockStyle.Top, Height = 78, BackColor = Ui.SidebarBg };
            header.Controls.Add(new Label
            {
                Text = "Bakımı Tamamla",
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 14f, FontStyle.Bold),
                AutoSize = true,
                Location = new Point(22, 14)
            });
            header.Controls.Add(new Label
            {
                Text = "Bakım İşleri  |  usp_BakimIsleri_Tamamla",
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

            var btnSave = Ui.MakeButton("Tamamla", Ui.Primary, 130);
            btnSave.Anchor = AnchorStyles.Top | AnchorStyles.Right;
            btnSave.Location = new Point(footer.Width - 264, 15);
            btnSave.Click += Complete_Click;

            footer.Controls.Add(btnCancel);
            footer.Controls.Add(btnSave);
            CancelButton = btnCancel;

            var body = new Panel { Dock = DockStyle.Fill, BackColor = Color.White, Padding = new Padding(24, 16, 24, 8) };

            body.Controls.Add(new Label
            {
                Text = ozet,
                Font = new Font("Segoe UI", 10.5f, FontStyle.Bold),
                ForeColor = Ui.TextDark,
                AutoSize = false,
                AutoEllipsis = true,
                Size = new Size(512, 26),
                Location = new Point(24, 18)
            });

            body.Controls.Add(new Label
            {
                Text = "İşlem, bakımı Tamamlandı durumuna alır; teknenin durumu trigger ile güncellenir.",
                Font = new Font("Segoe UI", 8.5f),
                ForeColor = Ui.TextMuted,
                AutoSize = false,
                Size = new Size(512, 36),
                Location = new Point(24, 48)
            });

            body.Controls.Add(new Label
            {
                Text = "Bitiş Tarihi",
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                ForeColor = Ui.TextMuted,
                AutoSize = true,
                Location = new Point(24, 102)
            });

            _dtBitis.Format = DateTimePickerFormat.Custom;
            _dtBitis.CustomFormat = "dd.MM.yyyy";
            _dtBitis.Font = new Font("Segoe UI", 10f);
            _dtBitis.Location = new Point(160, 96);
            _dtBitis.Size = new Size(376, 27);
            _dtBitis.MinDate = baslangicTarihi.Date;
            _dtBitis.Value = DateTime.Today < baslangicTarihi.Date ? baslangicTarihi.Date : DateTime.Today;
            body.Controls.Add(_dtBitis);

            Controls.Add(body);
            Controls.Add(footer);
            Controls.Add(header);
        }

        private void Complete_Click(object sender, EventArgs e)
        {
            try
            {
                DbHelper.GetTable("usp_BakimIsleri_Tamamla",
                    new SqlParameter("@BakimID", _bakimID),
                    new SqlParameter("@BitisTarihi", _dtBitis.Value.Date));

                DialogResult = DialogResult.OK;
                Close();
            }
            catch (SqlException ex)
            {
                MessageBox.Show(this, "Bakım tamamlanamadı:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (Exception ex)
            {
                MessageBox.Show(this, "Beklenmeyen hata:\n\n" + ex.Message, "MarinaDB",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
