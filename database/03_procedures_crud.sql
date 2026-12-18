/* =====================================================================
   MarinaDB - 03_procedures_crud.sql
   CRUD stored procedure'lari: 11 tablo x 5 = 55 CRUD proseduru
   + 2 islem proseduru (usp_Sozlesme_Olustur, usp_BakimIsleri_Tamamla)
   Tum veri islemleri yalnizca bu prosedurler uzerinden yapilir.
   ===================================================================== */

USE MarinaDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================
   1) ISKELELER
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Iskeleler_Ekle
    @IskeleAdi  NVARCHAR(50),
    @Aciklama   NVARCHAR(200) = NULL,
    @Aktif      BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @IskeleAdi IS NULL OR LTRIM(RTRIM(@IskeleAdi)) = N''
            THROW 50001, N'Iskele adi bos olamaz.', 1;

        INSERT INTO dbo.Iskeleler (IskeleAdi, Aciklama, Aktif)
        VALUES (LTRIM(RTRIM(@IskeleAdi)), NULLIF(LTRIM(RTRIM(@Aciklama)), N''), ISNULL(@Aktif, 1));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS IskeleID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Iskeleler_Guncelle
    @IskeleID   INT,
    @IskeleAdi  NVARCHAR(50),
    @Aciklama   NVARCHAR(200) = NULL,
    @Aktif      BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Iskeleler WHERE IskeleID = @IskeleID)
            THROW 50002, N'Iskele kaydi bulunamadi.', 1;
        IF @IskeleAdi IS NULL OR LTRIM(RTRIM(@IskeleAdi)) = N''
            THROW 50001, N'Iskele adi bos olamaz.', 1;

        UPDATE dbo.Iskeleler
        SET IskeleAdi = LTRIM(RTRIM(@IskeleAdi)),
            Aciklama  = NULLIF(LTRIM(RTRIM(@Aciklama)), N''),
            Aktif     = ISNULL(@Aktif, 1)
        WHERE IskeleID = @IskeleID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Iskeleler_Sil
    @IskeleID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Iskeleler WHERE IskeleID = @IskeleID)
            THROW 50002, N'Iskele kaydi bulunamadi.', 1;

        DELETE FROM dbo.Iskeleler WHERE IskeleID = @IskeleID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Iskeleler_Listele
    @Arama NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.IskeleID,
           i.IskeleAdi,
           i.Aciklama,
           i.Aktif,
           (SELECT COUNT(*) FROM dbo.BaglamaYerleri b WHERE b.IskeleID = i.IskeleID) AS YerSayisi,
           (SELECT COUNT(*) FROM dbo.BaglamaYerleri b WHERE b.IskeleID = i.IskeleID AND b.Durum = N'Dolu') AS DoluYerSayisi
    FROM dbo.Iskeleler i
    WHERE @Arama IS NULL OR i.IskeleAdi LIKE N'%' + @Arama + N'%'
    ORDER BY i.IskeleAdi;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Iskeleler_Getir
    @IskeleID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IskeleID, IskeleAdi, Aciklama, Aktif
    FROM dbo.Iskeleler
    WHERE IskeleID = @IskeleID;
END
GO

/* =====================================================================
   2) SEZONLAR
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Sezonlar_Ekle
    @SezonAdi        NVARCHAR(40),
    @BaslangicTarihi DATE,
    @BitisTarihi     DATE,
    @Aktif           BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @SezonAdi IS NULL OR LTRIM(RTRIM(@SezonAdi)) = N''
            THROW 50001, N'Sezon adi bos olamaz.', 1;
        IF @BaslangicTarihi IS NULL OR @BitisTarihi IS NULL
            THROW 50001, N'Sezon baslangic ve bitis tarihleri zorunludur.', 1;
        IF @BitisTarihi <= @BaslangicTarihi
            THROW 50010, N'Bitis tarihi baslangic tarihinden sonra olmalidir.', 1;

        INSERT INTO dbo.Sezonlar (SezonAdi, BaslangicTarihi, BitisTarihi, Aktif)
        VALUES (LTRIM(RTRIM(@SezonAdi)), @BaslangicTarihi, @BitisTarihi, ISNULL(@Aktif, 1));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS SezonID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sezonlar_Guncelle
    @SezonID         INT,
    @SezonAdi        NVARCHAR(40),
    @BaslangicTarihi DATE,
    @BitisTarihi     DATE,
    @Aktif           BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Sezonlar WHERE SezonID = @SezonID)
            THROW 50002, N'Sezon kaydi bulunamadi.', 1;
        IF @SezonAdi IS NULL OR LTRIM(RTRIM(@SezonAdi)) = N''
            THROW 50001, N'Sezon adi bos olamaz.', 1;
        IF @BaslangicTarihi IS NULL OR @BitisTarihi IS NULL OR @BitisTarihi <= @BaslangicTarihi
            THROW 50010, N'Bitis tarihi baslangic tarihinden sonra olmalidir.', 1;

        UPDATE dbo.Sezonlar
        SET SezonAdi        = LTRIM(RTRIM(@SezonAdi)),
            BaslangicTarihi = @BaslangicTarihi,
            BitisTarihi     = @BitisTarihi,
            Aktif           = ISNULL(@Aktif, 1)
        WHERE SezonID = @SezonID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sezonlar_Sil
    @SezonID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Sezonlar WHERE SezonID = @SezonID)
            THROW 50002, N'Sezon kaydi bulunamadi.', 1;

        DELETE FROM dbo.Sezonlar WHERE SezonID = @SezonID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sezonlar_Listele
    @Arama NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SezonID,
           s.SezonAdi,
           s.BaslangicTarihi,
           s.BitisTarihi,
           s.Aktif,
           (SELECT COUNT(*) FROM dbo.Sozlesmeler z WHERE z.SezonID = s.SezonID) AS SozlesmeSayisi
    FROM dbo.Sezonlar s
    WHERE @Arama IS NULL OR s.SezonAdi LIKE N'%' + @Arama + N'%'
    ORDER BY s.BaslangicTarihi DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sezonlar_Getir
    @SezonID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SezonID, SezonAdi, BaslangicTarihi, BitisTarihi, Aktif
    FROM dbo.Sezonlar
    WHERE SezonID = @SezonID;
END
GO

/* =====================================================================
   3) BAGLAMA YERLERI
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_BaglamaYerleri_Ekle
    @IskeleID    INT,
    @YerKodu     NVARCHAR(10),
    @MaksimumBoy DECIMAL(5,2),
    @GunlukUcret DECIMAL(10,2),
    @Durum       NVARCHAR(10) = N'Bos'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @YerKodu IS NULL OR LTRIM(RTRIM(@YerKodu)) = N''
            THROW 50001, N'Yer kodu bos olamaz.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Iskeleler WHERE IskeleID = @IskeleID)
            THROW 50003, N'Iskele kaydi bulunamadi.', 1;
        IF @MaksimumBoy IS NULL OR @MaksimumBoy <= 0 OR @MaksimumBoy > 100
            THROW 50011, N'Maksimum boy 0 ile 100 metre arasinda olmalidir.', 1;
        IF @GunlukUcret IS NULL OR @GunlukUcret < 0
            THROW 50012, N'Gunluk ucret negatif olamaz.', 1;
        IF @Durum IS NULL OR @Durum NOT IN (N'Bos', N'Dolu', N'Bakimda')
            THROW 50013, N'Gecersiz baglama yeri durumu.', 1;

        INSERT INTO dbo.BaglamaYerleri (IskeleID, YerKodu, MaksimumBoy, GunlukUcret, Durum)
        VALUES (@IskeleID, LTRIM(RTRIM(@YerKodu)), @MaksimumBoy, @GunlukUcret, @Durum);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS BaglamaYeriID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BaglamaYerleri_Guncelle
    @BaglamaYeriID INT,
    @IskeleID      INT,
    @YerKodu       NVARCHAR(10),
    @MaksimumBoy   DECIMAL(5,2),
    @GunlukUcret   DECIMAL(10,2),
    @Durum         NVARCHAR(10) = N'Bos'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = @BaglamaYeriID)
            THROW 50002, N'Baglama yeri kaydi bulunamadi.', 1;
        IF @YerKodu IS NULL OR LTRIM(RTRIM(@YerKodu)) = N''
            THROW 50001, N'Yer kodu bos olamaz.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Iskeleler WHERE IskeleID = @IskeleID)
            THROW 50003, N'Iskele kaydi bulunamadi.', 1;
        IF @MaksimumBoy IS NULL OR @MaksimumBoy <= 0 OR @MaksimumBoy > 100
            THROW 50011, N'Maksimum boy 0 ile 100 metre arasinda olmalidir.', 1;
        IF @GunlukUcret IS NULL OR @GunlukUcret < 0
            THROW 50012, N'Gunluk ucret negatif olamaz.', 1;
        IF @Durum IS NULL OR @Durum NOT IN (N'Bos', N'Dolu', N'Bakimda')
            THROW 50013, N'Gecersiz baglama yeri durumu.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE BaglamaYeriID = @BaglamaYeriID AND Durum = N'Aktif')
           AND @Durum <> N'Dolu'
            THROW 50014, N'Aktif sozlesmesi olan baglama yeri yalnizca Dolu durumunda kalabilir.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                   JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
                   WHERE z.BaglamaYeriID = @BaglamaYeriID AND z.Durum = N'Aktif'
                     AND t.BoyMetre > @MaksimumBoy)
            THROW 51001, N'Bu baglama yerindeki aktif sozlesmeli teknenin boyu yeni maksimum boyu asiyor.', 1;

        UPDATE dbo.BaglamaYerleri
        SET IskeleID    = @IskeleID,
            YerKodu     = LTRIM(RTRIM(@YerKodu)),
            MaksimumBoy = @MaksimumBoy,
            GunlukUcret = @GunlukUcret,
            Durum       = @Durum
        WHERE BaglamaYeriID = @BaglamaYeriID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BaglamaYerleri_Sil
    @BaglamaYeriID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = @BaglamaYeriID)
            THROW 50002, N'Baglama yeri kaydi bulunamadi.', 1;

        DELETE FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = @BaglamaYeriID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BaglamaYerleri_Listele
    @Arama NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.BaglamaYeriID,
           b.IskeleID,
           i.IskeleAdi,
           b.YerKodu,
           b.MaksimumBoy,
           b.GunlukUcret,
           b.Durum,
           (SELECT COUNT(*) FROM dbo.Sozlesmeler s
            WHERE s.BaglamaYeriID = b.BaglamaYeriID AND s.Durum = N'Aktif') AS AktifSozlesmeSayisi
    FROM dbo.BaglamaYerleri b
    JOIN dbo.Iskeleler i ON i.IskeleID = b.IskeleID
    WHERE @Arama IS NULL
       OR b.YerKodu LIKE N'%' + @Arama + N'%'
       OR i.IskeleAdi LIKE N'%' + @Arama + N'%'
    ORDER BY i.IskeleAdi, b.YerKodu;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BaglamaYerleri_Getir
    @BaglamaYeriID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BaglamaYeriID, IskeleID, YerKodu, MaksimumBoy, GunlukUcret, Durum
    FROM dbo.BaglamaYerleri
    WHERE BaglamaYeriID = @BaglamaYeriID;
END
GO

/* =====================================================================
   4) TEKNE SAHIPLERI
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_TekneSahipleri_Ekle
    @Ad       NVARCHAR(50),
    @Soyad    NVARCHAR(50),
    @Email    NVARCHAR(150),
    @Telefon  NVARCHAR(20) = NULL,
    @Sehir    NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @Ad IS NULL OR LTRIM(RTRIM(@Ad)) = N'' OR @Soyad IS NULL OR LTRIM(RTRIM(@Soyad)) = N''
            THROW 50001, N'Ad ve soyad bos olamaz.', 1;
        IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = N'' OR CHARINDEX(N'@', @Email) < 2
            THROW 50004, N'Gecerli bir e-posta adresi girin.', 1;

        INSERT INTO dbo.TekneSahipleri (Ad, Soyad, Email, Telefon, Sehir)
        VALUES (LTRIM(RTRIM(@Ad)), LTRIM(RTRIM(@Soyad)), LTRIM(RTRIM(@Email)),
                NULLIF(LTRIM(RTRIM(@Telefon)), N''), NULLIF(LTRIM(RTRIM(@Sehir)), N''));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS SahipID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_TekneSahipleri_Guncelle
    @SahipID  INT,
    @Ad       NVARCHAR(50),
    @Soyad    NVARCHAR(50),
    @Email    NVARCHAR(150),
    @Telefon  NVARCHAR(20) = NULL,
    @Sehir    NVARCHAR(50) = NULL,
    @Aktif    BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TekneSahipleri WHERE SahipID = @SahipID)
            THROW 50002, N'Tekne sahibi kaydi bulunamadi.', 1;
        IF @Ad IS NULL OR LTRIM(RTRIM(@Ad)) = N'' OR @Soyad IS NULL OR LTRIM(RTRIM(@Soyad)) = N''
            THROW 50001, N'Ad ve soyad bos olamaz.', 1;
        IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = N'' OR CHARINDEX(N'@', @Email) < 2
            THROW 50004, N'Gecerli bir e-posta adresi girin.', 1;

        UPDATE dbo.TekneSahipleri
        SET Ad      = LTRIM(RTRIM(@Ad)),
            Soyad   = LTRIM(RTRIM(@Soyad)),
            Email   = LTRIM(RTRIM(@Email)),
            Telefon = NULLIF(LTRIM(RTRIM(@Telefon)), N''),
            Sehir   = NULLIF(LTRIM(RTRIM(@Sehir)), N''),
            Aktif   = ISNULL(@Aktif, 1)
        WHERE SahipID = @SahipID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_TekneSahipleri_Sil
    @SahipID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TekneSahipleri WHERE SahipID = @SahipID)
            THROW 50002, N'Tekne sahibi kaydi bulunamadi.', 1;

        /* INSTEAD OF DELETE trigger'i fiziksel silme yerine Aktif = 0 yapar. */
        DELETE FROM dbo.TekneSahipleri WHERE SahipID = @SahipID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_TekneSahipleri_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SahipID,
           s.Ad,
           s.Soyad,
           s.Ad + N' ' + s.Soyad AS AdSoyad,
           s.Email,
           s.Telefon,
           s.Sehir,
           s.KayitTarihi,
           s.Aktif,
           (SELECT COUNT(*) FROM dbo.Tekneler t WHERE t.SahipID = s.SahipID) AS TekneSayisi,
           (SELECT COUNT(*) FROM dbo.Sozlesmeler z
            JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
            WHERE t.SahipID = s.SahipID AND z.Durum = N'Aktif') AS AktifSozlesmeSayisi
    FROM dbo.TekneSahipleri s
    WHERE @Arama IS NULL
       OR s.Ad LIKE N'%' + @Arama + N'%'
       OR s.Soyad LIKE N'%' + @Arama + N'%'
       OR s.Email LIKE N'%' + @Arama + N'%'
       OR s.Telefon LIKE N'%' + @Arama + N'%'
       OR s.Sehir LIKE N'%' + @Arama + N'%'
    ORDER BY s.Ad, s.Soyad;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_TekneSahipleri_Getir
    @SahipID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SahipID, Ad, Soyad, Email, Telefon, Sehir, KayitTarihi, Aktif
    FROM dbo.TekneSahipleri
    WHERE SahipID = @SahipID;
END
GO

/* =====================================================================
   5) TEKNELER
   Durum alani trigger'lar tarafindan hesaplanir; Ekle/Guncelle parametresi degildir.
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Tekneler_Ekle
    @SahipID    INT,
    @TekneAdi   NVARCHAR(80),
    @RuhsatNo   NVARCHAR(30),
    @TekneTipi  NVARCHAR(15),
    @BoyMetre   DECIMAL(5,2),
    @UretimYili INT = NULL,
    @Aktif      BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @TekneAdi IS NULL OR LTRIM(RTRIM(@TekneAdi)) = N''
            THROW 50001, N'Tekne adi bos olamaz.', 1;
        IF @RuhsatNo IS NULL OR LTRIM(RTRIM(@RuhsatNo)) = N''
            THROW 50001, N'Ruhsat numarasi bos olamaz.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.TekneSahipleri WHERE SahipID = @SahipID)
            THROW 50003, N'Tekne sahibi kaydi bulunamadi.', 1;
        IF @TekneTipi IS NULL OR @TekneTipi NOT IN (N'Yelkenli', N'Motorlu', N'Katamaran', N'SuratTeknesi', N'Gulet')
            THROW 50015, N'Gecersiz tekne tipi.', 1;
        IF @BoyMetre IS NULL OR @BoyMetre <= 0 OR @BoyMetre > 80
            THROW 50016, N'Tekne boyu 0 ile 80 metre arasinda olmalidir.', 1;
        IF @UretimYili IS NOT NULL AND (@UretimYili < 1950 OR @UretimYili > 2030)
            THROW 50017, N'Uretim yili 1950 ile 2030 arasinda olmalidir.', 1;

        INSERT INTO dbo.Tekneler (SahipID, TekneAdi, RuhsatNo, TekneTipi, BoyMetre, UretimYili, Aktif)
        VALUES (@SahipID, LTRIM(RTRIM(@TekneAdi)), LTRIM(RTRIM(@RuhsatNo)), @TekneTipi,
                @BoyMetre, @UretimYili, ISNULL(@Aktif, 1));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS TekneID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tekneler_Guncelle
    @TekneID    INT,
    @SahipID    INT,
    @TekneAdi   NVARCHAR(80),
    @RuhsatNo   NVARCHAR(30),
    @TekneTipi  NVARCHAR(15),
    @BoyMetre   DECIMAL(5,2),
    @UretimYili INT = NULL,
    @Aktif      BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Tekneler WHERE TekneID = @TekneID)
            THROW 50002, N'Tekne kaydi bulunamadi.', 1;
        IF @TekneAdi IS NULL OR LTRIM(RTRIM(@TekneAdi)) = N''
            THROW 50001, N'Tekne adi bos olamaz.', 1;
        IF @RuhsatNo IS NULL OR LTRIM(RTRIM(@RuhsatNo)) = N''
            THROW 50001, N'Ruhsat numarasi bos olamaz.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.TekneSahipleri WHERE SahipID = @SahipID)
            THROW 50003, N'Tekne sahibi kaydi bulunamadi.', 1;
        IF @TekneTipi IS NULL OR @TekneTipi NOT IN (N'Yelkenli', N'Motorlu', N'Katamaran', N'SuratTeknesi', N'Gulet')
            THROW 50015, N'Gecersiz tekne tipi.', 1;
        IF @BoyMetre IS NULL OR @BoyMetre <= 0 OR @BoyMetre > 80
            THROW 50016, N'Tekne boyu 0 ile 80 metre arasinda olmalidir.', 1;
        IF @UretimYili IS NOT NULL AND (@UretimYili < 1950 OR @UretimYili > 2030)
            THROW 50017, N'Uretim yili 1950 ile 2030 arasinda olmalidir.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                   JOIN dbo.BaglamaYerleri b ON b.BaglamaYeriID = z.BaglamaYeriID
                   WHERE z.TekneID = @TekneID AND z.Durum = N'Aktif'
                     AND @BoyMetre > b.MaksimumBoy)
            THROW 51001, N'Tekne boyu, aktif sozlesmesi bulunan baglama yerinin maksimum boyunu asiyor.', 1;

        UPDATE dbo.Tekneler
        SET SahipID    = @SahipID,
            TekneAdi   = LTRIM(RTRIM(@TekneAdi)),
            RuhsatNo   = LTRIM(RTRIM(@RuhsatNo)),
            TekneTipi  = @TekneTipi,
            BoyMetre   = @BoyMetre,
            UretimYili = @UretimYili,
            Aktif      = ISNULL(@Aktif, 1)
        WHERE TekneID = @TekneID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tekneler_Sil
    @TekneID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Tekneler WHERE TekneID = @TekneID)
            THROW 50002, N'Tekne kaydi bulunamadi.', 1;

        DELETE FROM dbo.Tekneler WHERE TekneID = @TekneID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tekneler_Listele
    @Arama NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.TekneID,
           t.SahipID,
           s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
           t.TekneAdi,
           t.RuhsatNo,
           t.TekneTipi,
           t.BoyMetre,
           t.UretimYili,
           t.Durum,
           t.Aktif,
           (SELECT COUNT(*) FROM dbo.BakimIsleri b WHERE b.TekneID = t.TekneID) AS BakimSayisi
    FROM dbo.Tekneler t
    JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
    WHERE @Arama IS NULL
       OR t.TekneAdi LIKE N'%' + @Arama + N'%'
       OR t.RuhsatNo LIKE N'%' + @Arama + N'%'
       OR s.Ad LIKE N'%' + @Arama + N'%'
       OR s.Soyad LIKE N'%' + @Arama + N'%'
    ORDER BY t.TekneAdi;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tekneler_Getir
    @TekneID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TekneID, SahipID, TekneAdi, RuhsatNo, TekneTipi, BoyMetre, UretimYili, Durum, Aktif
    FROM dbo.Tekneler
    WHERE TekneID = @TekneID;
END
GO

/* =====================================================================
   6) PERSONEL
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Personel_Ekle
    @AdSoyad  NVARCHAR(80),
    @Gorev    NVARCHAR(40),
    @Telefon  NVARCHAR(20) = NULL,
    @Aktif    BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @AdSoyad IS NULL OR LTRIM(RTRIM(@AdSoyad)) = N''
            THROW 50001, N'Personel adi bos olamaz.', 1;
        IF @Gorev IS NULL OR LTRIM(RTRIM(@Gorev)) = N''
            THROW 50001, N'Gorev bos olamaz.', 1;

        INSERT INTO dbo.Personel (AdSoyad, Gorev, Telefon, Aktif)
        VALUES (LTRIM(RTRIM(@AdSoyad)), LTRIM(RTRIM(@Gorev)), NULLIF(LTRIM(RTRIM(@Telefon)), N''), ISNULL(@Aktif, 1));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS PersonelID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Personel_Guncelle
    @PersonelID INT,
    @AdSoyad    NVARCHAR(80),
    @Gorev      NVARCHAR(40),
    @Telefon    NVARCHAR(20) = NULL,
    @Aktif      BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Personel WHERE PersonelID = @PersonelID)
            THROW 50002, N'Personel kaydi bulunamadi.', 1;
        IF @AdSoyad IS NULL OR LTRIM(RTRIM(@AdSoyad)) = N''
            THROW 50001, N'Personel adi bos olamaz.', 1;
        IF @Gorev IS NULL OR LTRIM(RTRIM(@Gorev)) = N''
            THROW 50001, N'Gorev bos olamaz.', 1;

        UPDATE dbo.Personel
        SET AdSoyad = LTRIM(RTRIM(@AdSoyad)),
            Gorev   = LTRIM(RTRIM(@Gorev)),
            Telefon = NULLIF(LTRIM(RTRIM(@Telefon)), N''),
            Aktif   = ISNULL(@Aktif, 1)
        WHERE PersonelID = @PersonelID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Personel_Sil
    @PersonelID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Personel WHERE PersonelID = @PersonelID)
            THROW 50002, N'Personel kaydi bulunamadi.', 1;

        DELETE FROM dbo.Personel WHERE PersonelID = @PersonelID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Personel_Listele
    @Arama NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PersonelID,
           p.AdSoyad,
           p.Gorev,
           p.Telefon,
           p.Aktif,
           (SELECT COUNT(*) FROM dbo.BakimIsleri b WHERE b.PersonelID = p.PersonelID) AS BakimSayisi
    FROM dbo.Personel p
    WHERE @Arama IS NULL
       OR p.AdSoyad LIKE N'%' + @Arama + N'%'
       OR p.Gorev LIKE N'%' + @Arama + N'%'
    ORDER BY p.AdSoyad;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Personel_Getir
    @PersonelID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PersonelID, AdSoyad, Gorev, Telefon, Aktif
    FROM dbo.Personel
    WHERE PersonelID = @PersonelID;
END
GO

/* =====================================================================
   7) BAKIM TURLERI (bakim / cekek hizmet katalogu)
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_BakimTurleri_Ekle
    @TurAdi         NVARCHAR(60),
    @BirimFiyat     DECIMAL(12,2),
    @TahminiSureGun INT = 1,
    @Aciklama       NVARCHAR(250) = NULL,
    @Aktif          BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @TurAdi IS NULL OR LTRIM(RTRIM(@TurAdi)) = N''
            THROW 50001, N'Bakim turu adi bos olamaz.', 1;
        IF @BirimFiyat IS NULL OR @BirimFiyat < 0
            THROW 50018, N'Birim fiyat negatif olamaz.', 1;
        IF @TahminiSureGun IS NULL OR @TahminiSureGun <= 0
            THROW 50019, N'Tahmini sure en az 1 gun olmalidir.', 1;

        INSERT INTO dbo.BakimTurleri (TurAdi, BirimFiyat, TahminiSureGun, Aciklama, Aktif)
        VALUES (LTRIM(RTRIM(@TurAdi)), @BirimFiyat, @TahminiSureGun,
                NULLIF(LTRIM(RTRIM(@Aciklama)), N''), ISNULL(@Aktif, 1));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS BakimTuruID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimTurleri_Guncelle
    @BakimTuruID    INT,
    @TurAdi         NVARCHAR(60),
    @BirimFiyat     DECIMAL(12,2),
    @TahminiSureGun INT = 1,
    @Aciklama       NVARCHAR(250) = NULL,
    @Aktif          BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.BakimTurleri WHERE BakimTuruID = @BakimTuruID)
            THROW 50002, N'Bakim turu kaydi bulunamadi.', 1;
        IF @TurAdi IS NULL OR LTRIM(RTRIM(@TurAdi)) = N''
            THROW 50001, N'Bakim turu adi bos olamaz.', 1;
        IF @BirimFiyat IS NULL OR @BirimFiyat < 0
            THROW 50018, N'Birim fiyat negatif olamaz.', 1;
        IF @TahminiSureGun IS NULL OR @TahminiSureGun <= 0
            THROW 50019, N'Tahmini sure en az 1 gun olmalidir.', 1;

        UPDATE dbo.BakimTurleri
        SET TurAdi         = LTRIM(RTRIM(@TurAdi)),
            BirimFiyat     = @BirimFiyat,
            TahminiSureGun = @TahminiSureGun,
            Aciklama       = NULLIF(LTRIM(RTRIM(@Aciklama)), N''),
            Aktif          = ISNULL(@Aktif, 1)
        WHERE BakimTuruID = @BakimTuruID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimTurleri_Sil
    @BakimTuruID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.BakimTurleri WHERE BakimTuruID = @BakimTuruID)
            THROW 50002, N'Bakim turu kaydi bulunamadi.', 1;

        DELETE FROM dbo.BakimTurleri WHERE BakimTuruID = @BakimTuruID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimTurleri_Listele
    @Arama NVARCHAR(60) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT bt.BakimTuruID,
           bt.TurAdi,
           bt.BirimFiyat,
           bt.TahminiSureGun,
           bt.Aciklama,
           bt.Aktif,
           (SELECT COUNT(*) FROM dbo.BakimIsleri b WHERE b.BakimTuruID = bt.BakimTuruID) AS IsSayisi
    FROM dbo.BakimTurleri bt
    WHERE @Arama IS NULL
       OR bt.TurAdi LIKE N'%' + @Arama + N'%'
       OR bt.Aciklama LIKE N'%' + @Arama + N'%'
    ORDER BY bt.BirimFiyat DESC, bt.TurAdi;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimTurleri_Getir
    @BakimTuruID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BakimTuruID, TurAdi, BirimFiyat, TahminiSureGun, Aciklama, Aktif
    FROM dbo.BakimTurleri
    WHERE BakimTuruID = @BakimTuruID;
END
GO

/* =====================================================================
   8) SOZLESMELER
   OdenenTutar alani Odemeler trigger'i ile; BaglamaYerleri.Durum ve
   Tekneler.Durum alanlari Sozlesmeler trigger'lari ile guncellenir.
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Sozlesmeler_Ekle
    @TekneID         INT,
    @BaglamaYeriID   INT,
    @SezonID         INT,
    @BaslangicTarihi DATE,
    @BitisTarihi     DATE,
    @Ucret           DECIMAL(12,2),
    @Durum           NVARCHAR(10) = N'Aktif',
    @Notlar          NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Tekneler WHERE TekneID = @TekneID)
            THROW 50003, N'Tekne kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = @BaglamaYeriID)
            THROW 50003, N'Baglama yeri kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Sezonlar WHERE SezonID = @SezonID)
            THROW 50003, N'Sezon kaydi bulunamadi.', 1;
        IF @BaslangicTarihi IS NULL OR @BitisTarihi IS NULL OR @BitisTarihi < @BaslangicTarihi
            THROW 50010, N'Bitis tarihi baslangic tarihinden once olamaz.', 1;
        IF @Ucret IS NULL OR @Ucret < 0
            THROW 50012, N'Sozlesme ucreti negatif olamaz.', 1;
        IF @Durum IS NULL OR @Durum NOT IN (N'Aktif', N'Kapali', N'Iptal')
            THROW 50020, N'Gecersiz sozlesme durumu.', 1;

        INSERT INTO dbo.Sozlesmeler (TekneID, BaglamaYeriID, SezonID, BaslangicTarihi, BitisTarihi, Ucret, Durum, Notlar)
        VALUES (@TekneID, @BaglamaYeriID, @SezonID, @BaslangicTarihi, @BitisTarihi, @Ucret,
                @Durum, NULLIF(LTRIM(RTRIM(@Notlar)), N''));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS SozlesmeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sozlesmeler_Guncelle
    @SozlesmeID      INT,
    @TekneID         INT,
    @BaglamaYeriID   INT,
    @SezonID         INT,
    @BaslangicTarihi DATE,
    @BitisTarihi     DATE,
    @Ucret           DECIMAL(12,2),
    @Durum           NVARCHAR(10) = N'Aktif',
    @Notlar          NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID)
            THROW 50002, N'Sozlesme kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Tekneler WHERE TekneID = @TekneID)
            THROW 50003, N'Tekne kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = @BaglamaYeriID)
            THROW 50003, N'Baglama yeri kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Sezonlar WHERE SezonID = @SezonID)
            THROW 50003, N'Sezon kaydi bulunamadi.', 1;
        IF @BaslangicTarihi IS NULL OR @BitisTarihi IS NULL OR @BitisTarihi < @BaslangicTarihi
            THROW 50010, N'Bitis tarihi baslangic tarihinden once olamaz.', 1;
        IF @Ucret IS NULL OR @Ucret < 0
            THROW 50012, N'Sozlesme ucreti negatif olamaz.', 1;
        IF @Durum IS NULL OR @Durum NOT IN (N'Aktif', N'Kapali', N'Iptal')
            THROW 50020, N'Gecersiz sozlesme durumu.', 1;
        IF EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID AND OdenenTutar > @Ucret)
            THROW 51010, N'Odenen toplam tutar sozlesme ucretini asiyor.', 1;

        UPDATE dbo.Sozlesmeler
        SET TekneID         = @TekneID,
            BaglamaYeriID   = @BaglamaYeriID,
            SezonID         = @SezonID,
            BaslangicTarihi = @BaslangicTarihi,
            BitisTarihi     = @BitisTarihi,
            Ucret           = @Ucret,
            Durum           = @Durum,
            Notlar          = NULLIF(LTRIM(RTRIM(@Notlar)), N'')
        WHERE SozlesmeID = @SozlesmeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sozlesmeler_Sil
    @SozlesmeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID)
            THROW 50002, N'Sozlesme kaydi bulunamadi.', 1;

        DELETE FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sozlesmeler_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT z.SozlesmeID,
           z.TekneID,
           t.TekneAdi,
           t.RuhsatNo,
           t.SahipID,
           s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
           z.BaglamaYeriID,
           b.YerKodu,
           i.IskeleAdi,
           z.SezonID,
           sz.SezonAdi,
           z.SozlesmeTarihi,
           z.BaslangicTarihi,
           z.BitisTarihi,
           z.Ucret,
           z.OdenenTutar,
           CAST(z.Ucret - z.OdenenTutar AS DECIMAL(12,2)) AS KalanTutar,
           z.Durum,
           z.Notlar
    FROM dbo.Sozlesmeler z
    JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
    JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
    JOIN dbo.BaglamaYerleri b ON b.BaglamaYeriID = z.BaglamaYeriID
    JOIN dbo.Iskeleler i ON i.IskeleID = b.IskeleID
    JOIN dbo.Sezonlar sz ON sz.SezonID = z.SezonID
    WHERE @Arama IS NULL
       OR t.TekneAdi LIKE N'%' + @Arama + N'%'
       OR s.Ad LIKE N'%' + @Arama + N'%'
       OR s.Soyad LIKE N'%' + @Arama + N'%'
       OR b.YerKodu LIKE N'%' + @Arama + N'%'
       OR sz.SezonAdi LIKE N'%' + @Arama + N'%'
    ORDER BY z.SozlesmeID DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Sozlesmeler_Getir
    @SozlesmeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SozlesmeID, TekneID, BaglamaYeriID, SezonID, SozlesmeTarihi,
           BaslangicTarihi, BitisTarihi, Ucret, OdenenTutar, Durum, Notlar
    FROM dbo.Sozlesmeler
    WHERE SozlesmeID = @SozlesmeID;
END
GO

/* =====================================================================
   9) ODEMELER
   FaturaNo bos gonderilirse FTR-YYYYMMDD-XXXXXX bicimiyle uretilir.
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Odemeler_Ekle
    @SozlesmeID   INT,
    @Tutar        DECIMAL(12,2),
    @OdemeYontemi NVARCHAR(20),
    @OdemeDurumu  NVARCHAR(10) = N'Odendi',
    @FaturaNo     NVARCHAR(30) = NULL,
    @OdemeTarihi  DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID)
            THROW 50003, N'Sozlesme kaydi bulunamadi.', 1;
        IF @Tutar IS NULL OR @Tutar <= 0
            THROW 50021, N'Odeme tutari sifirdan buyuk olmalidir.', 1;
        IF @OdemeYontemi IS NULL OR @OdemeYontemi NOT IN (N'Nakit', N'KrediKarti', N'Havale', N'Online')
            THROW 50022, N'Gecersiz odeme yontemi.', 1;
        IF @OdemeDurumu IS NULL OR @OdemeDurumu NOT IN (N'Bekliyor', N'Odendi', N'Iade')
            THROW 50023, N'Gecersiz odeme durumu.', 1;

        IF @FaturaNo IS NULL OR LTRIM(RTRIM(@FaturaNo)) = N''
            SET @FaturaNo = N'FTR-' + CONVERT(CHAR(8), SYSDATETIME(), 112) + N'-' +
                            UPPER(RIGHT(CONVERT(NVARCHAR(36), NEWID()), 6));
        ELSE
            SET @FaturaNo = LTRIM(RTRIM(@FaturaNo));

        INSERT INTO dbo.Odemeler (SozlesmeID, OdemeTarihi, Tutar, OdemeYontemi, OdemeDurumu, FaturaNo)
        VALUES (@SozlesmeID, ISNULL(@OdemeTarihi, SYSDATETIME()), @Tutar, @OdemeYontemi, @OdemeDurumu, @FaturaNo);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS OdemeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Odemeler_Guncelle
    @OdemeID      INT,
    @SozlesmeID   INT,
    @Tutar        DECIMAL(12,2),
    @OdemeYontemi NVARCHAR(20),
    @OdemeDurumu  NVARCHAR(10) = N'Odendi',
    @FaturaNo     NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @OdemeID)
            THROW 50002, N'Odeme kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID)
            THROW 50003, N'Sozlesme kaydi bulunamadi.', 1;
        IF @Tutar IS NULL OR @Tutar <= 0
            THROW 50021, N'Odeme tutari sifirdan buyuk olmalidir.', 1;
        IF @OdemeYontemi IS NULL OR @OdemeYontemi NOT IN (N'Nakit', N'KrediKarti', N'Havale', N'Online')
            THROW 50022, N'Gecersiz odeme yontemi.', 1;
        IF @OdemeDurumu IS NULL OR @OdemeDurumu NOT IN (N'Bekliyor', N'Odendi', N'Iade')
            THROW 50023, N'Gecersiz odeme durumu.', 1;

        UPDATE dbo.Odemeler
        SET SozlesmeID   = @SozlesmeID,
            Tutar        = @Tutar,
            OdemeYontemi = @OdemeYontemi,
            OdemeDurumu  = @OdemeDurumu,
            FaturaNo     = COALESCE(NULLIF(LTRIM(RTRIM(@FaturaNo)), N''), FaturaNo)
        WHERE OdemeID = @OdemeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Odemeler_Sil
    @OdemeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Odemeler WHERE OdemeID = @OdemeID)
            THROW 50002, N'Odeme kaydi bulunamadi.', 1;

        DELETE FROM dbo.Odemeler WHERE OdemeID = @OdemeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Odemeler_Listele
    @Arama NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.OdemeID,
           o.SozlesmeID,
           t.TekneAdi,
           s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
           o.OdemeTarihi,
           o.Tutar,
           o.OdemeYontemi,
           o.OdemeDurumu,
           o.FaturaNo
    FROM dbo.Odemeler o
    JOIN dbo.Sozlesmeler z ON z.SozlesmeID = o.SozlesmeID
    JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
    JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
    WHERE @Arama IS NULL
       OR s.Ad LIKE N'%' + @Arama + N'%'
       OR s.Soyad LIKE N'%' + @Arama + N'%'
       OR t.TekneAdi LIKE N'%' + @Arama + N'%'
       OR o.FaturaNo LIKE N'%' + @Arama + N'%'
       OR o.OdemeYontemi LIKE N'%' + @Arama + N'%'
    ORDER BY o.OdemeID DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Odemeler_Getir
    @OdemeID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT OdemeID, SozlesmeID, OdemeTarihi, Tutar, OdemeYontemi, OdemeDurumu, FaturaNo
    FROM dbo.Odemeler
    WHERE OdemeID = @OdemeID;
END
GO

/* =====================================================================
   10) BAKIM ISLERI (cekek / bakim / onarim is emirleri)
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_BakimIsleri_Ekle
    @TekneID         INT,
    @BakimTuruID     INT,
    @PersonelID      INT = NULL,
    @BaslangicTarihi DATE,
    @BitisTarihi     DATE = NULL,
    @Tutar           DECIMAL(12,2),
    @Durum           NVARCHAR(15) = N'Planlandi',
    @Aciklama        NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Tekneler WHERE TekneID = @TekneID)
            THROW 50003, N'Tekne kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.BakimTurleri WHERE BakimTuruID = @BakimTuruID)
            THROW 50003, N'Bakim turu kaydi bulunamadi.', 1;
        IF @PersonelID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Personel WHERE PersonelID = @PersonelID)
            THROW 50003, N'Personel kaydi bulunamadi.', 1;
        IF @BaslangicTarihi IS NULL
            THROW 50001, N'Baslangic tarihi zorunludur.', 1;
        IF @BitisTarihi IS NOT NULL AND @BitisTarihi < @BaslangicTarihi
            THROW 50010, N'Bitis tarihi baslangic tarihinden once olamaz.', 1;
        IF @Tutar IS NULL OR @Tutar < 0
            THROW 50024, N'Bakim tutari negatif olamaz.', 1;
        IF @Durum IS NULL OR @Durum NOT IN (N'Planlandi', N'DevamEdiyor', N'Tamamlandi', N'Iptal')
            THROW 50025, N'Gecersiz bakim durumu.', 1;
        IF @Durum = N'Tamamlandi' AND @BitisTarihi IS NULL
            THROW 50029, N'Tamamlanan bakim isinin bitis tarihi zorunludur.', 1;

        INSERT INTO dbo.BakimIsleri (TekneID, BakimTuruID, PersonelID, BaslangicTarihi, BitisTarihi, Tutar, Durum, Aciklama)
        VALUES (@TekneID, @BakimTuruID, @PersonelID, @BaslangicTarihi, @BitisTarihi, @Tutar, @Durum,
                NULLIF(LTRIM(RTRIM(@Aciklama)), N''));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS BakimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimIsleri_Guncelle
    @BakimID         INT,
    @TekneID         INT,
    @BakimTuruID     INT,
    @PersonelID      INT = NULL,
    @BaslangicTarihi DATE,
    @BitisTarihi     DATE = NULL,
    @Tutar           DECIMAL(12,2),
    @Durum           NVARCHAR(15) = N'Planlandi',
    @Aciklama        NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.BakimIsleri WHERE BakimID = @BakimID)
            THROW 50002, N'Bakim isi kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Tekneler WHERE TekneID = @TekneID)
            THROW 50003, N'Tekne kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.BakimTurleri WHERE BakimTuruID = @BakimTuruID)
            THROW 50003, N'Bakim turu kaydi bulunamadi.', 1;
        IF @PersonelID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Personel WHERE PersonelID = @PersonelID)
            THROW 50003, N'Personel kaydi bulunamadi.', 1;
        IF @BaslangicTarihi IS NULL
            THROW 50001, N'Baslangic tarihi zorunludur.', 1;
        IF @BitisTarihi IS NOT NULL AND @BitisTarihi < @BaslangicTarihi
            THROW 50010, N'Bitis tarihi baslangic tarihinden once olamaz.', 1;
        IF @Tutar IS NULL OR @Tutar < 0
            THROW 50024, N'Bakim tutari negatif olamaz.', 1;
        IF @Durum IS NULL OR @Durum NOT IN (N'Planlandi', N'DevamEdiyor', N'Tamamlandi', N'Iptal')
            THROW 50025, N'Gecersiz bakim durumu.', 1;
        IF @Durum = N'Tamamlandi' AND @BitisTarihi IS NULL
            THROW 50029, N'Tamamlanan bakim isinin bitis tarihi zorunludur.', 1;

        UPDATE dbo.BakimIsleri
        SET TekneID         = @TekneID,
            BakimTuruID     = @BakimTuruID,
            PersonelID      = @PersonelID,
            BaslangicTarihi = @BaslangicTarihi,
            BitisTarihi     = @BitisTarihi,
            Tutar           = @Tutar,
            Durum           = @Durum,
            Aciklama        = NULLIF(LTRIM(RTRIM(@Aciklama)), N'')
        WHERE BakimID = @BakimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimIsleri_Sil
    @BakimID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.BakimIsleri WHERE BakimID = @BakimID)
            THROW 50002, N'Bakim isi kaydi bulunamadi.', 1;

        DELETE FROM dbo.BakimIsleri WHERE BakimID = @BakimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimIsleri_Listele
    @Arama NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.BakimID,
           b.TekneID,
           t.TekneAdi,
           s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
           b.BakimTuruID,
           bt.TurAdi AS BakimTuruAdi,
           b.PersonelID,
           p.AdSoyad AS PersonelAdSoyad,
           b.BaslangicTarihi,
           b.BitisTarihi,
           b.Tutar,
           b.Durum,
           b.Aciklama
    FROM dbo.BakimIsleri b
    JOIN dbo.Tekneler t ON t.TekneID = b.TekneID
    JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
    JOIN dbo.BakimTurleri bt ON bt.BakimTuruID = b.BakimTuruID
    LEFT JOIN dbo.Personel p ON p.PersonelID = b.PersonelID
    WHERE @Arama IS NULL
       OR t.TekneAdi LIKE N'%' + @Arama + N'%'
       OR bt.TurAdi LIKE N'%' + @Arama + N'%'
       OR b.Durum LIKE N'%' + @Arama + N'%'
       OR p.AdSoyad LIKE N'%' + @Arama + N'%'
       OR b.Aciklama LIKE N'%' + @Arama + N'%'
    ORDER BY b.BakimID DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BakimIsleri_Getir
    @BakimID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BakimID, TekneID, BakimTuruID, PersonelID, BaslangicTarihi, BitisTarihi, Tutar, Durum, Aciklama
    FROM dbo.BakimIsleri
    WHERE BakimID = @BakimID;
END
GO

/* =====================================================================
   11) TUKETIMLER (yakit / su / elektrik sarfiyatlari)
   ===================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_Tuketimler_Ekle
    @SozlesmeID    INT,
    @TuketimTuru   NVARCHAR(10),
    @Miktar        DECIMAL(10,2),
    @BirimFiyat    DECIMAL(10,2),
    @TuketimTarihi DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID)
            THROW 50003, N'Sozlesme kaydi bulunamadi.', 1;
        IF @TuketimTuru IS NULL OR @TuketimTuru NOT IN (N'Yakit', N'Su', N'Elektrik')
            THROW 50026, N'Gecersiz tuketim turu.', 1;
        IF @Miktar IS NULL OR @Miktar <= 0
            THROW 50027, N'Tuketim miktari sifirdan buyuk olmalidir.', 1;
        IF @BirimFiyat IS NULL OR @BirimFiyat < 0
            THROW 50028, N'Birim fiyat negatif olamaz.', 1;

        INSERT INTO dbo.Tuketimler (SozlesmeID, TuketimTuru, Miktar, BirimFiyat, TuketimTarihi)
        VALUES (@SozlesmeID, @TuketimTuru, @Miktar, @BirimFiyat, ISNULL(@TuketimTarihi, SYSDATETIME()));

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS TuketimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tuketimler_Guncelle
    @TuketimID     INT,
    @SozlesmeID    INT,
    @TuketimTuru   NVARCHAR(10),
    @Miktar        DECIMAL(10,2),
    @BirimFiyat    DECIMAL(10,2),
    @TuketimTarihi DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Tuketimler WHERE TuketimID = @TuketimID)
            THROW 50002, N'Tuketim kaydi bulunamadi.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Sozlesmeler WHERE SozlesmeID = @SozlesmeID)
            THROW 50003, N'Sozlesme kaydi bulunamadi.', 1;
        IF @TuketimTuru IS NULL OR @TuketimTuru NOT IN (N'Yakit', N'Su', N'Elektrik')
            THROW 50026, N'Gecersiz tuketim turu.', 1;
        IF @Miktar IS NULL OR @Miktar <= 0
            THROW 50027, N'Tuketim miktari sifirdan buyuk olmalidir.', 1;
        IF @BirimFiyat IS NULL OR @BirimFiyat < 0
            THROW 50028, N'Birim fiyat negatif olamaz.', 1;

        UPDATE dbo.Tuketimler
        SET SozlesmeID    = @SozlesmeID,
            TuketimTuru   = @TuketimTuru,
            Miktar        = @Miktar,
            BirimFiyat    = @BirimFiyat,
            TuketimTarihi = COALESCE(@TuketimTarihi, TuketimTarihi)
        WHERE TuketimID = @TuketimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tuketimler_Sil
    @TuketimID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Tuketimler WHERE TuketimID = @TuketimID)
            THROW 50002, N'Tuketim kaydi bulunamadi.', 1;

        DELETE FROM dbo.Tuketimler WHERE TuketimID = @TuketimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tuketimler_Listele
    @Arama NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT tk.TuketimID,
           tk.SozlesmeID,
           t.TekneAdi,
           s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
           tk.TuketimTuru,
           tk.Miktar,
           tk.BirimFiyat,
           tk.Tutar,
           tk.TuketimTarihi
    FROM dbo.Tuketimler tk
    JOIN dbo.Sozlesmeler z ON z.SozlesmeID = tk.SozlesmeID
    JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
    JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
    WHERE @Arama IS NULL
       OR t.TekneAdi LIKE N'%' + @Arama + N'%'
       OR s.Ad LIKE N'%' + @Arama + N'%'
       OR s.Soyad LIKE N'%' + @Arama + N'%'
       OR tk.TuketimTuru LIKE N'%' + @Arama + N'%'
    ORDER BY tk.TuketimID DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_Tuketimler_Getir
    @TuketimID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TuketimID, SozlesmeID, TuketimTuru, Miktar, BirimFiyat, Tutar, TuketimTarihi
    FROM dbo.Tuketimler
    WHERE TuketimID = @TuketimID;
END
GO

/* =====================================================================
   12) ISLEM PROSEDURLERI
   ===================================================================== */

/* Sozlesme + istege bagli ilk odeme tek transaction'da.
   Kapasite / aktif sozlesme cakismasi / fazla odeme kontrolleri
   trigger'lar tarafindan yapilir; hata olursa tum islem geri alinir. */
CREATE OR ALTER PROCEDURE dbo.usp_Sozlesme_Olustur
    @TekneID          INT,
    @BaglamaYeriID    INT,
    @SezonID          INT,
    @BaslangicTarihi  DATE,
    @BitisTarihi      DATE,
    @Ucret            DECIMAL(12,2),
    @Notlar           NVARCHAR(300) = NULL,
    @IlkOdemeTutari   DECIMAL(12,2) = NULL,
    @OdemeYontemi     NVARCHAR(20) = N'KrediKarti'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @SozlesmeID INT = NULL,
            @OdemeID     INT = NULL,
            @FaturaNo    NVARCHAR(30) = NULL;

    BEGIN TRY
        IF @IlkOdemeTutari IS NOT NULL AND @IlkOdemeTutari <= 0
            THROW 50021, N'Istege bagli ilk odeme tutari sifirdan buyuk olmalidir.', 1;

        BEGIN TRANSACTION;

        INSERT INTO dbo.Sozlesmeler
            (TekneID, BaglamaYeriID, SezonID, BaslangicTarihi, BitisTarihi, Ucret, Notlar)
        VALUES
            (@TekneID, @BaglamaYeriID, @SezonID, @BaslangicTarihi, @BitisTarihi, @Ucret,
             NULLIF(LTRIM(RTRIM(@Notlar)), N''));

        SET @SozlesmeID = CAST(SCOPE_IDENTITY() AS INT);

        IF @IlkOdemeTutari IS NOT NULL
        BEGIN
            SET @FaturaNo = N'FTR-' + CONVERT(CHAR(8), SYSDATETIME(), 112) + N'-' +
                            UPPER(RIGHT(CONVERT(NVARCHAR(36), NEWID()), 6));

            INSERT INTO dbo.Odemeler (SozlesmeID, Tutar, OdemeYontemi, OdemeDurumu, FaturaNo)
            VALUES (@SozlesmeID, @IlkOdemeTutari, ISNULL(@OdemeYontemi, N'KrediKarti'), N'Odendi', @FaturaNo);

            SET @OdemeID = CAST(SCOPE_IDENTITY() AS INT);
        END

        COMMIT TRANSACTION;

        SELECT @SozlesmeID AS SozlesmeID, @OdemeID AS OdemeID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/* Acik bakim isini tamamlar; Tekne.Durum trigger tarafindan guncellenir. */
CREATE OR ALTER PROCEDURE dbo.usp_BakimIsleri_Tamamla
    @BakimID     INT,
    @BitisTarihi DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        DECLARE @Durum NVARCHAR(15), @Baslangic DATE;

        SELECT @Durum = Durum, @Baslangic = BaslangicTarihi
        FROM dbo.BakimIsleri
        WHERE BakimID = @BakimID;

        IF @Durum IS NULL
            THROW 50002, N'Bakim isi kaydi bulunamadi.', 1;
        IF @Durum IN (N'Tamamlandi', N'Iptal')
            THROW 50030, N'Yalnizca Planlandi veya DevamEdiyor durumundaki bakim isleri tamamlanabilir.', 1;

        SET @BitisTarihi = ISNULL(@BitisTarihi, CAST(SYSDATETIME() AS DATE));
        IF @BitisTarihi < @Baslangic
            THROW 50010, N'Bitis tarihi baslangic tarihinden once olamaz.', 1;

        UPDATE dbo.BakimIsleri
        SET Durum = N'Tamamlandi',
            BitisTarihi = @BitisTarihi
        WHERE BakimID = @BakimID;

        SELECT BakimID, TekneID, BakimTuruID, PersonelID, BaslangicTarihi, BitisTarihi, Tutar, Durum, Aciklama
        FROM dbo.BakimIsleri
        WHERE BakimID = @BakimID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* Dogrulama ciktisi */
SELECT COUNT(*) AS CrudProseduru
FROM sys.procedures
WHERE schema_id = SCHEMA_ID(N'dbo')
  AND name LIKE N'usp[_]%'
  AND (name LIKE N'%[_]Ekle' OR name LIKE N'%[_]Guncelle' OR name LIKE N'%[_]Sil'
       OR name LIKE N'%[_]Listele' OR name LIKE N'%[_]Getir');

SELECT name AS IslemProseduru
FROM sys.procedures
WHERE schema_id = SCHEMA_ID(N'dbo')
  AND name IN (N'usp_Sozlesme_Olustur', N'usp_BakimIsleri_Tamamla')
ORDER BY name;
GO

PRINT '55 CRUD + 2 islem proseduru basariyla olusturuldu.';
GO
