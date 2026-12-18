/* =====================================================================
   MarinaDB - 01_schema.sql
   Tekne Baglama ve Bakim Otomasyonu / Iliskisel Veritabani Semasi
   ---------------------------------------------------------------------
   Bu script MarinaDB veritabanini SIFIRDAN olusturur (varsa siler).
   15 tablo: 11 cekirdek/islem tablosu + 4 log tablosu.
   Tablolar 3N normalizasyon kurallarina uygun tasarlanmistir.
   Calistirma: sqlcmd -S localhost -E -C -i database/01_schema.sql
   ===================================================================== */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

USE master;
GO

IF DB_ID(N'MarinaDB') IS NOT NULL
BEGIN
    ALTER DATABASE MarinaDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE MarinaDB;
END
GO

CREATE DATABASE MarinaDB COLLATE Turkish_CI_AS;
GO

USE MarinaDB;
GO

SET NOCOUNT ON;
GO

/* =====================================================================
   1) ISKELELER - Marina iskeleleri (baglama yerlerinin gruplari)
   ===================================================================== */
CREATE TABLE dbo.Iskeleler (
    IskeleID    INT IDENTITY(1,1) NOT NULL,
    IskeleAdi   NVARCHAR(50)  NOT NULL,
    Aciklama    NVARCHAR(200) NULL,
    Aktif       BIT           NOT NULL CONSTRAINT DF_Iskeleler_Aktif DEFAULT (1),
    CONSTRAINT PK_Iskeleler PRIMARY KEY (IskeleID),
    CONSTRAINT UQ_Iskeleler_Adi UNIQUE (IskeleAdi)
);
GO

/* =====================================================================
   2) SEZONLAR - Sezon bazli sozlesme donemleri
   ===================================================================== */
CREATE TABLE dbo.Sezonlar (
    SezonID         INT IDENTITY(1,1) NOT NULL,
    SezonAdi        NVARCHAR(40) NOT NULL,
    BaslangicTarihi DATE         NOT NULL,
    BitisTarihi     DATE         NOT NULL,
    Aktif           BIT          NOT NULL CONSTRAINT DF_Sezonlar_Aktif DEFAULT (1),
    CONSTRAINT PK_Sezonlar PRIMARY KEY (SezonID),
    CONSTRAINT UQ_Sezonlar_Adi UNIQUE (SezonAdi),
    CONSTRAINT CK_Sezonlar_Tarih CHECK (BitisTarihi > BaslangicTarihi)
);
GO

/* =====================================================================
   3) BAGLAMA YERLERI - Iskeleye ait tekil baglama yerleri (palamar/slip)
   ===================================================================== */
CREATE TABLE dbo.BaglamaYerleri (
    BaglamaYeriID INT IDENTITY(1,1) NOT NULL,
    IskeleID      INT            NOT NULL,
    YerKodu       NVARCHAR(10)   NOT NULL,
    MaksimumBoy   DECIMAL(5,2)   NOT NULL,
    GunlukUcret   DECIMAL(10,2)  NOT NULL,
    Durum         NVARCHAR(10)   NOT NULL CONSTRAINT DF_BaglamaYerleri_Durum DEFAULT (N'Bos'),
    CONSTRAINT PK_BaglamaYerleri PRIMARY KEY (BaglamaYeriID),
    CONSTRAINT UQ_BaglamaYerleri_Kodu UNIQUE (YerKodu),
    CONSTRAINT FK_BaglamaYerleri_Iskele FOREIGN KEY (IskeleID) REFERENCES dbo.Iskeleler (IskeleID),
    CONSTRAINT CK_BaglamaYerleri_Boy CHECK (MaksimumBoy > 0 AND MaksimumBoy <= 100),
    CONSTRAINT CK_BaglamaYerleri_Ucret CHECK (GunlukUcret >= 0),
    CONSTRAINT CK_BaglamaYerleri_Durum CHECK (Durum IN (N'Bos', N'Dolu', N'Bakimda'))
);
GO

/* =====================================================================
   4) TEKNE SAHIPLERI - Tekne sahibi musteriler
   ===================================================================== */
CREATE TABLE dbo.TekneSahipleri (
    SahipID      INT IDENTITY(1,1) NOT NULL,
    Ad           NVARCHAR(50)  NOT NULL,
    Soyad        NVARCHAR(50)  NOT NULL,
    Email        NVARCHAR(150) NOT NULL,
    Telefon      NVARCHAR(20)  NULL,
    Sehir        NVARCHAR(50)  NULL,
    KayitTarihi  DATETIME2(0)  NOT NULL CONSTRAINT DF_TekneSahipleri_Kayit DEFAULT (SYSDATETIME()),
    Aktif        BIT           NOT NULL CONSTRAINT DF_TekneSahipleri_Aktif DEFAULT (1),
    CONSTRAINT PK_TekneSahipleri PRIMARY KEY (SahipID),
    CONSTRAINT UQ_TekneSahipleri_Email UNIQUE (Email)
);
GO

/* =====================================================================
   5) TEKNELER - Sahiplerine ait tekneler
   Durum alani trigger'lar tarafindan bakimi yapilan turetilmis alandir:
   Bosta / Bagli / Bakimda
   ===================================================================== */
CREATE TABLE dbo.Tekneler (
    TekneID     INT IDENTITY(1,1) NOT NULL,
    SahipID     INT           NOT NULL,
    TekneAdi    NVARCHAR(80)  NOT NULL,
    RuhsatNo    NVARCHAR(30)  NOT NULL,
    TekneTipi   NVARCHAR(15)  NOT NULL,
    BoyMetre    DECIMAL(5,2)  NOT NULL,
    UretimYili  INT           NULL,
    Durum       NVARCHAR(10)  NOT NULL CONSTRAINT DF_Tekneler_Durum DEFAULT (N'Bosta'),
    Aktif       BIT           NOT NULL CONSTRAINT DF_Tekneler_Aktif DEFAULT (1),
    CONSTRAINT PK_Tekneler PRIMARY KEY (TekneID),
    CONSTRAINT UQ_Tekneler_Ruhsat UNIQUE (RuhsatNo),
    CONSTRAINT FK_Tekneler_Sahip FOREIGN KEY (SahipID) REFERENCES dbo.TekneSahipleri (SahipID),
    CONSTRAINT CK_Tekneler_Tipi CHECK (TekneTipi IN (N'Yelkenli', N'Motorlu', N'Katamaran', N'SuratTeknesi', N'Gulet')),
    CONSTRAINT CK_Tekneler_Boy CHECK (BoyMetre > 0 AND BoyMetre <= 80),
    CONSTRAINT CK_Tekneler_Yil CHECK (UretimYili IS NULL OR (UretimYili >= 1950 AND UretimYili <= 2030)),
    CONSTRAINT CK_Tekneler_Durum CHECK (Durum IN (N'Bosta', N'Bagli', N'Bakimda'))
);
GO

/* =====================================================================
   6) PERSONEL - Marina bakim/liman personeli
   ===================================================================== */
CREATE TABLE dbo.Personel (
    PersonelID  INT IDENTITY(1,1) NOT NULL,
    AdSoyad     NVARCHAR(80) NOT NULL,
    Gorev       NVARCHAR(40) NOT NULL,
    Telefon     NVARCHAR(20) NULL,
    Aktif       BIT          NOT NULL CONSTRAINT DF_Personel_Aktif DEFAULT (1),
    CONSTRAINT PK_Personel PRIMARY KEY (PersonelID)
);
GO

/* =====================================================================
   7) BAKIM TURLERI - Cekek / bakim hizmet katalogu
   ===================================================================== */
CREATE TABLE dbo.BakimTurleri (
    BakimTuruID     INT IDENTITY(1,1) NOT NULL,
    TurAdi          NVARCHAR(60)  NOT NULL,
    BirimFiyat      DECIMAL(12,2) NOT NULL,
    TahminiSureGun  INT           NOT NULL CONSTRAINT DF_BakimTurleri_Sure DEFAULT (1),
    Aciklama        NVARCHAR(250) NULL,
    Aktif           BIT           NOT NULL CONSTRAINT DF_BakimTurleri_Aktif DEFAULT (1),
    CONSTRAINT PK_BakimTurleri PRIMARY KEY (BakimTuruID),
    CONSTRAINT UQ_BakimTurleri_Adi UNIQUE (TurAdi),
    CONSTRAINT CK_BakimTurleri_Fiyat CHECK (BirimFiyat >= 0),
    CONSTRAINT CK_BakimTurleri_Sure CHECK (TahminiSureGun > 0)
);
GO

/* =====================================================================
   8) SOZLESMELER - Sezona gore baglama sozlesmeleri
   OdenenTutar alani Odemeler trigger'lariyla bakimi yapilan turetilmis alandir.
   ===================================================================== */
CREATE TABLE dbo.Sozlesmeler (
    SozlesmeID       INT IDENTITY(1,1) NOT NULL,
    TekneID          INT           NOT NULL,
    BaglamaYeriID    INT           NOT NULL,
    SezonID          INT           NOT NULL,
    SozlesmeTarihi   DATETIME2(0)  NOT NULL CONSTRAINT DF_Sozlesmeler_Tarih DEFAULT (SYSDATETIME()),
    BaslangicTarihi  DATE          NOT NULL,
    BitisTarihi      DATE          NOT NULL,
    Ucret            DECIMAL(12,2) NOT NULL,
    OdenenTutar      DECIMAL(12,2) NOT NULL CONSTRAINT DF_Sozlesmeler_Odenen DEFAULT (0),
    Durum            NVARCHAR(10)  NOT NULL CONSTRAINT DF_Sozlesmeler_Durum DEFAULT (N'Aktif'),
    Notlar           NVARCHAR(300) NULL,
    CONSTRAINT PK_Sozlesmeler PRIMARY KEY (SozlesmeID),
    CONSTRAINT FK_Sozlesmeler_Tekne FOREIGN KEY (TekneID) REFERENCES dbo.Tekneler (TekneID),
    CONSTRAINT FK_Sozlesmeler_Yer FOREIGN KEY (BaglamaYeriID) REFERENCES dbo.BaglamaYerleri (BaglamaYeriID),
    CONSTRAINT FK_Sozlesmeler_Sezon FOREIGN KEY (SezonID) REFERENCES dbo.Sezonlar (SezonID),
    CONSTRAINT CK_Sozlesmeler_Ucret CHECK (Ucret >= 0),
    CONSTRAINT CK_Sozlesmeler_Odenen CHECK (OdenenTutar >= 0),
    CONSTRAINT CK_Sozlesmeler_OdenenUcret CHECK (OdenenTutar <= Ucret),
    CONSTRAINT CK_Sozlesmeler_Tarih CHECK (BitisTarihi >= BaslangicTarihi),
    CONSTRAINT CK_Sozlesmeler_Durum CHECK (Durum IN (N'Aktif', N'Kapali', N'Iptal'))
);
GO

/* =====================================================================
   9) ODEMELER - Sozlesmelere ait odeme / tahsilat kayitlari
   ===================================================================== */
CREATE TABLE dbo.Odemeler (
    OdemeID       INT IDENTITY(1,1) NOT NULL,
    SozlesmeID    INT           NOT NULL,
    OdemeTarihi   DATETIME2(0)  NOT NULL CONSTRAINT DF_Odemeler_Tarih DEFAULT (SYSDATETIME()),
    Tutar         DECIMAL(12,2) NOT NULL,
    OdemeYontemi  NVARCHAR(20)  NOT NULL,
    OdemeDurumu   NVARCHAR(10)  NOT NULL CONSTRAINT DF_Odemeler_Durum DEFAULT (N'Bekliyor'),
    FaturaNo      NVARCHAR(30)  NOT NULL,
    CONSTRAINT PK_Odemeler PRIMARY KEY (OdemeID),
    CONSTRAINT UQ_Odemeler_FaturaNo UNIQUE (FaturaNo),
    CONSTRAINT FK_Odemeler_Sozlesme FOREIGN KEY (SozlesmeID) REFERENCES dbo.Sozlesmeler (SozlesmeID),
    CONSTRAINT CK_Odemeler_Tutar CHECK (Tutar > 0),
    CONSTRAINT CK_Odemeler_Yontem CHECK (OdemeYontemi IN (N'Nakit', N'KrediKarti', N'Havale', N'Online')),
    CONSTRAINT CK_Odemeler_Durum CHECK (OdemeDurumu IN (N'Bekliyor', N'Odendi', N'Iade'))
);
GO

/* =====================================================================
   10) BAKIM ISLERI - Cekek / bakim / onarim is emirleri
   ===================================================================== */
CREATE TABLE dbo.BakimIsleri (
    BakimID          INT IDENTITY(1,1) NOT NULL,
    TekneID          INT           NOT NULL,
    BakimTuruID      INT           NOT NULL,
    PersonelID       INT           NULL,
    BaslangicTarihi  DATE          NOT NULL,
    BitisTarihi      DATE          NULL,
    Tutar            DECIMAL(12,2) NOT NULL,
    Durum            NVARCHAR(15)  NOT NULL CONSTRAINT DF_BakimIsleri_Durum DEFAULT (N'Planlandi'),
    Aciklama         NVARCHAR(300) NULL,
    OlusturmaTarihi  DATETIME2(0)  NOT NULL CONSTRAINT DF_BakimIsleri_Olusturma DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_BakimIsleri PRIMARY KEY (BakimID),
    CONSTRAINT FK_BakimIsleri_Tekne FOREIGN KEY (TekneID) REFERENCES dbo.Tekneler (TekneID),
    CONSTRAINT FK_BakimIsleri_Tur FOREIGN KEY (BakimTuruID) REFERENCES dbo.BakimTurleri (BakimTuruID),
    CONSTRAINT FK_BakimIsleri_Personel FOREIGN KEY (PersonelID) REFERENCES dbo.Personel (PersonelID),
    CONSTRAINT CK_BakimIsleri_Tutar CHECK (Tutar >= 0),
    CONSTRAINT CK_BakimIsleri_Tarih CHECK (BitisTarihi IS NULL OR BitisTarihi >= BaslangicTarihi),
    CONSTRAINT CK_BakimIsleri_Durum CHECK (Durum IN (N'Planlandi', N'DevamEdiyor', N'Tamamlandi', N'Iptal')),
    CONSTRAINT CK_BakimIsleri_TamamBitis CHECK (Durum <> N'Tamamlandi' OR BitisTarihi IS NOT NULL)
);
GO

/* =====================================================================
   11) TUKETIMLER - Sozlesmeye bagli yakit / su / elektrik sarfiyatlari
   Tekne bilgisi sozlesme uzerinden gelir (3N); Tutar PERSISTED hesaplanir.
   ===================================================================== */
CREATE TABLE dbo.Tuketimler (
    TuketimID      INT IDENTITY(1,1) NOT NULL,
    SozlesmeID     INT           NOT NULL,
    TuketimTuru    NVARCHAR(10)  NOT NULL,
    Miktar         DECIMAL(10,2) NOT NULL,
    BirimFiyat     DECIMAL(10,2) NOT NULL,
    Tutar          AS CONVERT(DECIMAL(12,2), Miktar * BirimFiyat) PERSISTED,
    TuketimTarihi  DATETIME2(0)  NOT NULL CONSTRAINT DF_Tuketimler_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Tuketimler PRIMARY KEY (TuketimID),
    CONSTRAINT FK_Tuketimler_Sozlesme FOREIGN KEY (SozlesmeID) REFERENCES dbo.Sozlesmeler (SozlesmeID),
    CONSTRAINT CK_Tuketimler_Tur CHECK (TuketimTuru IN (N'Yakit', N'Su', N'Elektrik')),
    CONSTRAINT CK_Tuketimler_Miktar CHECK (Miktar > 0),
    CONSTRAINT CK_Tuketimler_Fiyat CHECK (BirimFiyat >= 0)
);
GO

/* =====================================================================
   12-15) LOG TABLOLARI (trigger denetim kayitlari)
   Silme islemlerinden sonra da gecmis korunmasi icin FK baglantisi yoktur.
   ===================================================================== */
CREATE TABLE dbo.SozlesmeLog (
    LogID          INT IDENTITY(1,1) NOT NULL,
    SozlesmeID     INT          NOT NULL,
    IslemTipi      NVARCHAR(10) NOT NULL,
    Aciklama       NVARCHAR(400) NOT NULL,
    DegisimTarihi  DATETIME2(0) NOT NULL CONSTRAINT DF_SozlesmeLog_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_SozlesmeLog PRIMARY KEY (LogID)
);
GO

CREATE TABLE dbo.BakimLog (
    LogID          INT IDENTITY(1,1) NOT NULL,
    BakimID        INT          NOT NULL,
    IslemTipi      NVARCHAR(10) NOT NULL,
    Aciklama       NVARCHAR(400) NOT NULL,
    DegisimTarihi  DATETIME2(0) NOT NULL CONSTRAINT DF_BakimLog_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_BakimLog PRIMARY KEY (LogID)
);
GO

CREATE TABLE dbo.OdemeLog (
    LogID          INT IDENTITY(1,1) NOT NULL,
    OdemeID        INT          NOT NULL,
    SozlesmeID     INT          NOT NULL,
    IslemTipi      NVARCHAR(10) NOT NULL,
    Aciklama       NVARCHAR(400) NOT NULL,
    DegisimTarihi  DATETIME2(0) NOT NULL CONSTRAINT DF_OdemeLog_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_OdemeLog PRIMARY KEY (LogID)
);
GO

CREATE TABLE dbo.SahipLog (
    LogID          INT IDENTITY(1,1) NOT NULL,
    SahipID        INT          NOT NULL,
    IslemTipi      NVARCHAR(15) NOT NULL,
    Aciklama       NVARCHAR(400) NOT NULL,
    DegisimTarihi  DATETIME2(0) NOT NULL CONSTRAINT DF_SahipLog_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_SahipLog PRIMARY KEY (LogID)
);
GO

/* Dogrulama ciktisi */
PRINT N'MarinaDB olusturuldu.';
SELECT t.name AS Tablo, COUNT(c.column_id) AS SutunSayisi
FROM sys.tables t
JOIN sys.columns c ON c.object_id = t.object_id
WHERE t.schema_id = SCHEMA_ID(N'dbo') AND t.is_ms_shipped = 0
GROUP BY t.name
ORDER BY t.name;

SELECT COUNT(*) AS ToplamTablo
FROM sys.tables
WHERE is_ms_shipped = 0 AND schema_id = SCHEMA_ID(N'dbo');
GO
