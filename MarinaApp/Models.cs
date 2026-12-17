using System;

namespace MarinaApp
{
    public enum FieldKind
    {
        Text,
        Integer,
        Decimal,
        Date,
        Bool,
        Combo,
        Lookup
    }

    /// <summary>Tek bir form alanı ve stored procedure parametresi tanımı.</summary>
    public class FieldDef
    {
        public string Name;
        public string Label;
        public FieldKind Kind;
        public bool Nullable;
        public bool IsKey;
        public bool SendOnInsert = true;
        public bool SendOnUpdate = true;
        public bool Multiline;
        public string DefaultValue;

        // Combo (sabit liste)
        public string[] Items;

        // Lookup (veritabanından doldurulan combo)
        public string LookupProc;
        public string LookupValueMember;
        public string[] LookupDisplayMembers;

        public FieldDef(string name, string label, FieldKind kind)
        {
            Name = name;
            Label = label;
            Kind = kind;
        }

        public FieldDef AsNullable() { Nullable = true; return this; }
        public FieldDef AsKey() { IsKey = true; SendOnInsert = false; SendOnUpdate = false; return this; }
        public FieldDef NoInsert() { SendOnInsert = false; return this; }
        public FieldDef NoUpdate() { SendOnUpdate = false; return this; }
        public FieldDef WithDefault(string value) { DefaultValue = value; return this; }
        public FieldDef AsMultiline() { Multiline = true; return this; }
        public FieldDef WithItems(params string[] items) { Items = items; return this; }
        public FieldDef WithLookup(string proc, string valueMember, params string[] displayMembers)
        {
            LookupProc = proc;
            LookupValueMember = valueMember;
            LookupDisplayMembers = displayMembers;
            return this;
        }
    }

    /// <summary>Bir tablonun ekran ve stored procedure eşlemesi.</summary>
    public class TableDef
    {
        public string Key;
        public string Title;
        public string ListProc;
        public string GetProc;
        public string InsertProc;
        public string UpdateProc;
        public string DeleteProc;
        public string KeyField;
        public FieldDef[] Fields;
        public string[] GridColumns;
        public string SearchHint;

        public FieldDef Field(string name)
        {
            foreach (var f in Fields)
                if (f.Name == name) return f;
            return null;
        }
    }

    /// <summary>On bir tablonun alan ve prosedür tanımları (MarinaDB).</summary>
    public static class Catalog
    {
        public static readonly TableDef[] Tables =
        {
            Iskeleler(),
            Sezonlar(),
            BaglamaYerleri(),
            TekneSahipleri(),
            Tekneler(),
            Personel(),
            BakimTurleri(),
            Sozlesmeler(),
            Odemeler(),
            BakimIsleri(),
            Tuketimler()
        };

        public static TableDef ByKey(string key)
        {
            foreach (var t in Tables)
                if (t.Key == key) return t;
            return null;
        }

        private static TableDef Iskeleler()
        {
            return new TableDef
            {
                Key = "iskeleler",
                Title = "İskeleler",
                KeyField = "IskeleID",
                ListProc = "usp_Iskeleler_Listele",
                GetProc = "usp_Iskeleler_Getir",
                InsertProc = "usp_Iskeleler_Ekle",
                UpdateProc = "usp_Iskeleler_Guncelle",
                DeleteProc = "usp_Iskeleler_Sil",
                SearchHint = "İskele adı ara...",
                Fields = new[]
                {
                    new FieldDef("IskeleID", "İskele No", FieldKind.Integer).AsKey(),
                    new FieldDef("IskeleAdi", "İskele Adı", FieldKind.Text),
                    new FieldDef("Aciklama", "Açıklama", FieldKind.Text).AsNullable().AsMultiline(),
                    new FieldDef("Aktif", "Aktif", FieldKind.Bool).WithDefault("true")
                },
                GridColumns = new[] { "IskeleID", "IskeleAdi", "Aciklama", "YerSayisi", "DoluYerSayisi", "Aktif" }
            };
        }

        private static TableDef Sezonlar()
        {
            return new TableDef
            {
                Key = "sezonlar",
                Title = "Sezonlar",
                KeyField = "SezonID",
                ListProc = "usp_Sezonlar_Listele",
                GetProc = "usp_Sezonlar_Getir",
                InsertProc = "usp_Sezonlar_Ekle",
                UpdateProc = "usp_Sezonlar_Guncelle",
                DeleteProc = "usp_Sezonlar_Sil",
                SearchHint = "Sezon adı ara...",
                Fields = new[]
                {
                    new FieldDef("SezonID", "Sezon No", FieldKind.Integer).AsKey(),
                    new FieldDef("SezonAdi", "Sezon Adı", FieldKind.Text),
                    new FieldDef("BaslangicTarihi", "Başlangıç Tarihi", FieldKind.Date),
                    new FieldDef("BitisTarihi", "Bitiş Tarihi", FieldKind.Date),
                    new FieldDef("Aktif", "Aktif", FieldKind.Bool).WithDefault("true")
                },
                GridColumns = new[] { "SezonID", "SezonAdi", "BaslangicTarihi", "BitisTarihi", "SozlesmeSayisi", "Aktif" }
            };
        }

        private static TableDef BaglamaYerleri()
        {
            return new TableDef
            {
                Key = "baglamayerleri",
                Title = "Bağlama Yerleri",
                KeyField = "BaglamaYeriID",
                ListProc = "usp_BaglamaYerleri_Listele",
                GetProc = "usp_BaglamaYerleri_Getir",
                InsertProc = "usp_BaglamaYerleri_Ekle",
                UpdateProc = "usp_BaglamaYerleri_Guncelle",
                DeleteProc = "usp_BaglamaYerleri_Sil",
                SearchHint = "Yer kodu veya iskele adı ara...",
                Fields = new[]
                {
                    new FieldDef("BaglamaYeriID", "Bağlama Yeri No", FieldKind.Integer).AsKey(),
                    new FieldDef("IskeleID", "İskele", FieldKind.Lookup)
                        .WithLookup("usp_Iskeleler_Listele", "IskeleID", "IskeleAdi"),
                    new FieldDef("YerKodu", "Yer Kodu", FieldKind.Text),
                    new FieldDef("MaksimumBoy", "Maksimum Boy (m)", FieldKind.Decimal).WithDefault("15"),
                    new FieldDef("GunlukUcret", "Günlük Ücret (TL)", FieldKind.Decimal).WithDefault("500"),
                    new FieldDef("Durum", "Durum", FieldKind.Combo)
                        .WithItems("Bos", "Dolu", "Bakimda").WithDefault("Bos")
                },
                GridColumns = new[] { "BaglamaYeriID", "IskeleAdi", "YerKodu", "MaksimumBoy", "GunlukUcret", "Durum", "AktifSozlesmeSayisi" }
            };
        }

        private static TableDef TekneSahipleri()
        {
            return new TableDef
            {
                Key = "teknesahipleri",
                Title = "Tekne Sahipleri",
                KeyField = "SahipID",
                ListProc = "usp_TekneSahipleri_Listele",
                GetProc = "usp_TekneSahipleri_Getir",
                InsertProc = "usp_TekneSahipleri_Ekle",
                UpdateProc = "usp_TekneSahipleri_Guncelle",
                DeleteProc = "usp_TekneSahipleri_Sil",
                SearchHint = "Ad, soyad, e-posta, telefon veya şehir ara...",
                Fields = new[]
                {
                    new FieldDef("SahipID", "Sahip No", FieldKind.Integer).AsKey(),
                    new FieldDef("Ad", "Ad", FieldKind.Text),
                    new FieldDef("Soyad", "Soyad", FieldKind.Text),
                    new FieldDef("Email", "E-posta", FieldKind.Text),
                    new FieldDef("Telefon", "Telefon", FieldKind.Text).AsNullable(),
                    new FieldDef("Sehir", "Şehir", FieldKind.Text).AsNullable(),
                    new FieldDef("Aktif", "Aktif", FieldKind.Bool).WithDefault("true").NoInsert()
                },
                GridColumns = new[] { "SahipID", "AdSoyad", "Email", "Telefon", "Sehir", "TekneSayisi", "AktifSozlesmeSayisi", "Aktif" }
            };
        }

        private static TableDef Tekneler()
        {
            return new TableDef
            {
                Key = "tekneler",
                Title = "Tekneler",
                KeyField = "TekneID",
                ListProc = "usp_Tekneler_Listele",
                GetProc = "usp_Tekneler_Getir",
                InsertProc = "usp_Tekneler_Ekle",
                UpdateProc = "usp_Tekneler_Guncelle",
                DeleteProc = "usp_Tekneler_Sil",
                SearchHint = "Tekne adı, ruhsat no veya sahip adı ara...",
                Fields = new[]
                {
                    new FieldDef("TekneID", "Tekne No", FieldKind.Integer).AsKey(),
                    new FieldDef("SahipID", "Tekne Sahibi", FieldKind.Lookup)
                        .WithLookup("usp_TekneSahipleri_Listele", "SahipID", "AdSoyad"),
                    new FieldDef("TekneAdi", "Tekne Adı", FieldKind.Text),
                    new FieldDef("RuhsatNo", "Ruhsat No", FieldKind.Text),
                    new FieldDef("TekneTipi", "Tekne Tipi", FieldKind.Combo)
                        .WithItems("Yelkenli", "Motorlu", "Katamaran", "SuratTeknesi", "Gulet").WithDefault("Yelkenli"),
                    new FieldDef("BoyMetre", "Boy (m)", FieldKind.Decimal).WithDefault("10"),
                    new FieldDef("UretimYili", "Üretim Yılı", FieldKind.Integer).AsNullable(),
                    new FieldDef("Aktif", "Aktif", FieldKind.Bool).WithDefault("true")
                },
                GridColumns = new[] { "TekneID", "SahipAdSoyad", "TekneAdi", "RuhsatNo", "TekneTipi", "BoyMetre", "UretimYili", "Durum", "Aktif" }
            };
        }

        private static TableDef Personel()
        {
            return new TableDef
            {
                Key = "personel",
                Title = "Personel",
                KeyField = "PersonelID",
                ListProc = "usp_Personel_Listele",
                GetProc = "usp_Personel_Getir",
                InsertProc = "usp_Personel_Ekle",
                UpdateProc = "usp_Personel_Guncelle",
                DeleteProc = "usp_Personel_Sil",
                SearchHint = "Ad soyad veya görev ara...",
                Fields = new[]
                {
                    new FieldDef("PersonelID", "Personel No", FieldKind.Integer).AsKey(),
                    new FieldDef("AdSoyad", "Ad Soyad", FieldKind.Text),
                    new FieldDef("Gorev", "Görev", FieldKind.Text),
                    new FieldDef("Telefon", "Telefon", FieldKind.Text).AsNullable(),
                    new FieldDef("Aktif", "Aktif", FieldKind.Bool).WithDefault("true")
                },
                GridColumns = new[] { "PersonelID", "AdSoyad", "Gorev", "Telefon", "Aktif", "BakimSayisi" }
            };
        }

        private static TableDef BakimTurleri()
        {
            return new TableDef
            {
                Key = "bakimturleri",
                Title = "Bakım Türleri",
                KeyField = "BakimTuruID",
                ListProc = "usp_BakimTurleri_Listele",
                GetProc = "usp_BakimTurleri_Getir",
                InsertProc = "usp_BakimTurleri_Ekle",
                UpdateProc = "usp_BakimTurleri_Guncelle",
                DeleteProc = "usp_BakimTurleri_Sil",
                SearchHint = "Bakım türü veya açıklama ara...",
                Fields = new[]
                {
                    new FieldDef("BakimTuruID", "Bakım Türü No", FieldKind.Integer).AsKey(),
                    new FieldDef("TurAdi", "Tür Adı", FieldKind.Text),
                    new FieldDef("BirimFiyat", "Birim Fiyat (TL)", FieldKind.Decimal).WithDefault("0"),
                    new FieldDef("TahminiSureGun", "Tahmini Süre (gün)", FieldKind.Integer).WithDefault("1"),
                    new FieldDef("Aciklama", "Açıklama", FieldKind.Text).AsNullable().AsMultiline(),
                    new FieldDef("Aktif", "Aktif", FieldKind.Bool).WithDefault("true")
                },
                GridColumns = new[] { "BakimTuruID", "TurAdi", "BirimFiyat", "TahminiSureGun", "Aciklama", "IsSayisi", "Aktif" }
            };
        }

        private static TableDef Sozlesmeler()
        {
            return new TableDef
            {
                Key = "sozlesmeler",
                Title = "Sözleşmeler",
                KeyField = "SozlesmeID",
                ListProc = "usp_Sozlesmeler_Listele",
                GetProc = "usp_Sozlesmeler_Getir",
                InsertProc = "usp_Sozlesmeler_Ekle",
                UpdateProc = "usp_Sozlesmeler_Guncelle",
                DeleteProc = "usp_Sozlesmeler_Sil",
                SearchHint = "Tekne, sahip, yer kodu veya sezon ara...",
                Fields = new[]
                {
                    new FieldDef("SozlesmeID", "Sözleşme No", FieldKind.Integer).AsKey(),
                    new FieldDef("TekneID", "Tekne", FieldKind.Lookup)
                        .WithLookup("usp_Tekneler_Listele", "TekneID", "TekneAdi"),
                    new FieldDef("BaglamaYeriID", "Bağlama Yeri", FieldKind.Lookup)
                        .WithLookup("usp_BaglamaYerleri_Listele", "BaglamaYeriID", "YerKodu", "IskeleAdi"),
                    new FieldDef("SezonID", "Sezon", FieldKind.Lookup)
                        .WithLookup("usp_Sezonlar_Listele", "SezonID", "SezonAdi"),
                    new FieldDef("BaslangicTarihi", "Başlangıç Tarihi", FieldKind.Date),
                    new FieldDef("BitisTarihi", "Bitiş Tarihi", FieldKind.Date),
                    new FieldDef("Ucret", "Sözleşme Ücreti (TL)", FieldKind.Decimal).WithDefault("0"),
                    new FieldDef("Durum", "Durum", FieldKind.Combo)
                        .WithItems("Aktif", "Kapali", "Iptal").WithDefault("Aktif"),
                    new FieldDef("Notlar", "Notlar", FieldKind.Text).AsNullable().AsMultiline()
                },
                GridColumns = new[] { "SozlesmeID", "SahipAdSoyad", "TekneAdi", "YerKodu", "SezonAdi", "BaslangicTarihi", "BitisTarihi", "Ucret", "OdenenTutar", "KalanTutar", "Durum" }
            };
        }

        private static TableDef Odemeler()
        {
            return new TableDef
            {
                Key = "odemeler",
                Title = "Ödemeler",
                KeyField = "OdemeID",
                ListProc = "usp_Odemeler_Listele",
                GetProc = "usp_Odemeler_Getir",
                InsertProc = "usp_Odemeler_Ekle",
                UpdateProc = "usp_Odemeler_Guncelle",
                DeleteProc = "usp_Odemeler_Sil",
                SearchHint = "Sahip, tekne, fatura no veya ödeme yöntemi ara...",
                Fields = new[]
                {
                    new FieldDef("OdemeID", "Ödeme No", FieldKind.Integer).AsKey(),
                    new FieldDef("SozlesmeID", "Sözleşme", FieldKind.Lookup)
                        .WithLookup("usp_Sozlesmeler_Listele", "SozlesmeID", "TekneAdi"),
                    new FieldDef("Tutar", "Tutar (TL)", FieldKind.Decimal).WithDefault("0"),
                    new FieldDef("OdemeYontemi", "Ödeme Yöntemi", FieldKind.Combo)
                        .WithItems("KrediKarti", "Havale", "Nakit", "Online").WithDefault("KrediKarti"),
                    new FieldDef("OdemeDurumu", "Ödeme Durumu", FieldKind.Combo)
                        .WithItems("Odendi", "Bekliyor", "Iade").WithDefault("Odendi"),
                    new FieldDef("FaturaNo", "Fatura No (boş = otomatik)", FieldKind.Text).AsNullable(),
                    new FieldDef("OdemeTarihi", "Ödeme Tarihi (boş = şimdi)", FieldKind.Date).AsNullable().NoUpdate()
                },
                GridColumns = new[] { "OdemeID", "SozlesmeID", "TekneAdi", "SahipAdSoyad", "OdemeTarihi", "Tutar", "OdemeYontemi", "OdemeDurumu", "FaturaNo" }
            };
        }

        private static TableDef BakimIsleri()
        {
            return new TableDef
            {
                Key = "bakimisleri",
                Title = "Bakım İşleri",
                KeyField = "BakimID",
                ListProc = "usp_BakimIsleri_Listele",
                GetProc = "usp_BakimIsleri_Getir",
                InsertProc = "usp_BakimIsleri_Ekle",
                UpdateProc = "usp_BakimIsleri_Guncelle",
                DeleteProc = "usp_BakimIsleri_Sil",
                SearchHint = "Tekne, bakım türü, personel veya durum ara...",
                Fields = new[]
                {
                    new FieldDef("BakimID", "Bakım No", FieldKind.Integer).AsKey(),
                    new FieldDef("TekneID", "Tekne", FieldKind.Lookup)
                        .WithLookup("usp_Tekneler_Listele", "TekneID", "TekneAdi"),
                    new FieldDef("BakimTuruID", "Bakım Türü", FieldKind.Lookup)
                        .WithLookup("usp_BakimTurleri_Listele", "BakimTuruID", "TurAdi"),
                    new FieldDef("PersonelID", "Personel (opsiyonel)", FieldKind.Lookup).AsNullable()
                        .WithLookup("usp_Personel_Listele", "PersonelID", "AdSoyad"),
                    new FieldDef("BaslangicTarihi", "Başlangıç Tarihi", FieldKind.Date),
                    new FieldDef("BitisTarihi", "Bitiş Tarihi (opsiyonel)", FieldKind.Date).AsNullable(),
                    new FieldDef("Tutar", "Tutar (TL)", FieldKind.Decimal).WithDefault("0"),
                    new FieldDef("Durum", "Durum", FieldKind.Combo)
                        .WithItems("Planlandi", "DevamEdiyor", "Tamamlandi", "Iptal").WithDefault("Planlandi"),
                    new FieldDef("Aciklama", "Açıklama", FieldKind.Text).AsNullable().AsMultiline()
                },
                GridColumns = new[] { "BakimID", "TekneAdi", "SahipAdSoyad", "BakimTuruAdi", "PersonelAdSoyad", "BaslangicTarihi", "BitisTarihi", "Tutar", "Durum" }
            };
        }

        private static TableDef Tuketimler()
        {
            return new TableDef
            {
                Key = "tuketimler",
                Title = "Tüketimler",
                KeyField = "TuketimID",
                ListProc = "usp_Tuketimler_Listele",
                GetProc = "usp_Tuketimler_Getir",
                InsertProc = "usp_Tuketimler_Ekle",
                UpdateProc = "usp_Tuketimler_Guncelle",
                DeleteProc = "usp_Tuketimler_Sil",
                SearchHint = "Tekne, sahip veya tüketim türü ara...",
                Fields = new[]
                {
                    new FieldDef("TuketimID", "Tüketim No", FieldKind.Integer).AsKey(),
                    new FieldDef("SozlesmeID", "Sözleşme", FieldKind.Lookup)
                        .WithLookup("usp_Sozlesmeler_Listele", "SozlesmeID", "TekneAdi"),
                    new FieldDef("TuketimTuru", "Tüketim Türü", FieldKind.Combo)
                        .WithItems("Yakit", "Su", "Elektrik").WithDefault("Yakit"),
                    new FieldDef("Miktar", "Miktar", FieldKind.Decimal).WithDefault("0"),
                    new FieldDef("BirimFiyat", "Birim Fiyat (TL)", FieldKind.Decimal).WithDefault("0"),
                    new FieldDef("TuketimTarihi", "Tüketim Tarihi (boş = şimdi)", FieldKind.Date).AsNullable()
                },
                GridColumns = new[] { "TuketimID", "SozlesmeID", "TekneAdi", "SahipAdSoyad", "TuketimTuru", "Miktar", "BirimFiyat", "Tutar", "TuketimTarihi" }
            };
        }
    }
}
