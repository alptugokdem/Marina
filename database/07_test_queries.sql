/* =====================================================================
   MarinaDB - 07_test_queries.sql
   Rapor + trigger + is kurali dogrulama scripti.
   Yikici testler TRANSACTION icinde calisir ve ROLLBACK edilir;
   bu yuzden ornek veri degismeden kalir.
   ===================================================================== */

USE MarinaDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

PRINT '================ 1) EN PAHALI BAKIM TURU ================';
EXEC dbo.usp_Rapor_EnPahaliBakimTuru;

PRINT '================ 2) EN COK ODEME YAPAN TEKNE SAHIBI ================';
EXEC dbo.usp_Rapor_EnCokOdemeYapanSahip;

PRINT '================ 3) AYLIK TAHSILAT TRENDI ================';
EXEC dbo.usp_Rapor_AylikTahsilat;

PRINT '================ 4) ISKELE DOLULUK ORANI ================';
EXEC dbo.usp_Rapor_IskeleDoluluk;

PRINT '================ 5) BAKIM TURU BAZINDA GELIR ================';
EXEC dbo.usp_Rapor_BakimTuruGelir;

PRINT '================ 6) YAKIT / SU / ELEKTRIK DAGILIMI ================';
EXEC dbo.usp_Rapor_TuketimDagilimi;

PRINT '================ 7) PERSONEL IS YUKU ================';
EXEC dbo.usp_Rapor_PersonelIsYuku;
GO

PRINT '================ 8) INSTEAD OF DELETE (soft delete) ================';
BEGIN TRANSACTION;
    SELECT SahipID, Ad, Soyad, Aktif AS SilmeOncesiAktif FROM dbo.TekneSahipleri WHERE SahipID = 10;

    EXEC dbo.usp_TekneSahipleri_Sil @SahipID = 10;

    SELECT SahipID, Ad, Soyad, Aktif AS SilmeSonrasiAktif FROM dbo.TekneSahipleri WHERE SahipID = 10;
    SELECT TOP (1) SahipID, IslemTipi, Aciklama
    FROM dbo.SahipLog ORDER BY LogID DESC;
ROLLBACK TRANSACTION;
GO

PRINT '================ 9) SOZLESME + ILK ODEME (tek transaction) ================';
BEGIN TRANSACTION;
    SELECT TekneID, TekneAdi, Durum AS SozlesmeOncesiTekneDurumu FROM dbo.Tekneler WHERE TekneID = 3;
    SELECT BaglamaYeriID, YerKodu, Durum AS SozlesmeOncesiYerDurumu FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = 12;

    EXEC dbo.usp_Sozlesme_Olustur
        @TekneID = 3, @BaglamaYeriID = 12, @SezonID = 4,
        @BaslangicTarihi = '2027-04-01', @BitisTarihi = '2027-09-30', @Ucret = 30000.00,
        @Notlar = N'2027 yaz sezonu test sozlesmesi',
        @IlkOdemeTutari = 15000.00, @OdemeYontemi = N'Havale';

    SELECT TekneID, TekneAdi, Durum AS SozlesmeSonrasiTekneDurumu FROM dbo.Tekneler WHERE TekneID = 3;
    SELECT BaglamaYeriID, YerKodu, Durum AS SozlesmeSonrasiYerDurumu FROM dbo.BaglamaYerleri WHERE BaglamaYeriID = 12;
    SELECT SozlesmeID, Ucret, OdenenTutar, Durum FROM dbo.Sozlesmeler WHERE SozlesmeID = 17;
    SELECT TOP (1) SozlesmeID, IslemTipi, Aciklama FROM dbo.SozlesmeLog ORDER BY LogID DESC;
    SELECT TOP (1) OdemeID, SozlesmeID, IslemTipi, Aciklama FROM dbo.OdemeLog ORDER BY LogID DESC;
ROLLBACK TRANSACTION;
GO

PRINT '================ 10) FAZLA ODEME ENGELI (51010) ================';
BEGIN TRANSACTION;
    SELECT SozlesmeID, Ucret, OdenenTutar AS OncekiOdenen FROM dbo.Sozlesmeler WHERE SozlesmeID = 9;
    BEGIN TRY
        EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 9, @Tutar = 99999.00, @OdemeYontemi = N'Havale', @OdemeDurumu = N'Odendi';
        PRINT N'HATA: fazla odeme engellenmedi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
    SELECT SozlesmeID, Ucret, OdenenTutar AS SonrakiOdenen FROM dbo.Sozlesmeler WHERE SozlesmeID = 9;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 11) AKTIF SOZLESME CAKISMASI ENGELI (51002) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_Sozlesme_Olustur
            @TekneID = 5, @BaglamaYeriID = 12, @SezonID = 3,
            @BaslangicTarihi = '2026-12-01', @BitisTarihi = '2027-05-31', @Ucret = 50000.00;
        PRINT N'HATA: cakisan aktif sozlesme engellenmedi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
    SELECT COUNT(*) AS Tekne5AktifSozlesmeSayisi FROM dbo.Sozlesmeler WHERE TekneID = 5 AND Durum = N'Aktif';
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 12) TEKNE BOYU / YER KAPASITESI ENGELI (51001) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_Sozlesme_Olustur
            @TekneID = 13, @BaglamaYeriID = 5, @SezonID = 4,
            @BaslangicTarihi = '2027-04-01', @BitisTarihi = '2027-09-30', @Ucret = 40000.00;
        PRINT N'HATA: kapasite kontrolu engellemedi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 13) ODEME TRIGGER (UPDATE + DELETE -> OdenenTutar) ================';
BEGIN TRANSACTION;
    SELECT SozlesmeID, OdenenTutar AS Sozlesme7Baslangic FROM dbo.Sozlesmeler WHERE SozlesmeID = 7;
    SELECT SozlesmeID, OdenenTutar AS Sozlesme13Baslangic FROM dbo.Sozlesmeler WHERE SozlesmeID = 13;

    /* 10 numarali odeme (Sozlesme 7, 26000 TL) iade edilir */
    EXEC dbo.usp_Odemeler_Guncelle
        @OdemeID = 10, @SozlesmeID = 7, @Tutar = 26000.00,
        @OdemeYontemi = N'Online', @OdemeDurumu = N'Iade';
    SELECT SozlesmeID, OdenenTutar AS Sozlesme7IadeSonrasi FROM dbo.Sozlesmeler WHERE SozlesmeID = 7;

    /* 25 numarali odeme (Sozlesme 13, 21000 TL) silinir */
    EXEC dbo.usp_Odemeler_Sil @OdemeID = 25;
    SELECT SozlesmeID, OdenenTutar AS Sozlesme13SilmeSonrasi FROM dbo.Sozlesmeler WHERE SozlesmeID = 13;

    SELECT TOP (2) OdemeID, SozlesmeID, IslemTipi, Aciklama FROM dbo.OdemeLog ORDER BY LogID DESC;
ROLLBACK TRANSACTION;
GO

PRINT '================ 14) BAKIM TRIGGER + TAMAMLAMA ================';
BEGIN TRANSACTION;
    SELECT TekneID, TekneAdi, Durum AS Tekne7Once FROM dbo.Tekneler WHERE TekneID = 7;
    SELECT TekneID, TekneAdi, Durum AS Tekne2Once FROM dbo.Tekneler WHERE TekneID = 2;

    /* Devam eden bakim tamamlanir -> Tekne 7 tekrar Bagli olur */
    EXEC dbo.usp_BakimIsleri_Tamamla @BakimID = 2;
    SELECT TekneID, TekneAdi, Durum AS Tekne7Sonra FROM dbo.Tekneler WHERE TekneID = 7;

    /* Yeni Planlandi bakim -> Tekne 2 Bakimda olur */
    EXEC dbo.usp_BakimIsleri_Ekle
        @TekneID = 2, @BakimTuruID = 3, @PersonelID = 4,
        @BaslangicTarihi = '2026-12-18', @Tutar = 6500.00, @Durum = N'Planlandi',
        @Aciklama = N'Test bakim isi';
    SELECT TekneID, TekneAdi, Durum AS Tekne2Sonra FROM dbo.Tekneler WHERE TekneID = 2;

    SELECT TOP (2) BakimID, IslemTipi, Aciklama FROM dbo.BakimLog ORDER BY LogID DESC;
ROLLBACK TRANSACTION;
GO

PRINT '================ 15) ODEMESI OLAN SOZLESME IPTAL EDILEMEZ (51004) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_Sozlesmeler_Guncelle
            @SozlesmeID = 9, @TekneID = 7, @BaglamaYeriID = 11, @SezonID = 3,
            @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31',
            @Ucret = 54000.00, @Durum = N'Iptal', @Notlar = N'Ozel yelkenli baglama';
        PRINT N'HATA: odemesi olan sozlesme iptal edilebildi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
    SELECT SozlesmeID, Durum FROM dbo.Sozlesmeler WHERE SozlesmeID = 9;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 17) COKLU SATIRDA CAKISAN AKTIF SOZLESME ENGELI (51002) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        UPDATE dbo.Sozlesmeler
        SET TekneID = 10, BaglamaYeriID = 8, BaslangicTarihi = '2026-05-15',
            BitisTarihi = '2026-09-15', Durum = N'Aktif'
        WHERE SozlesmeID IN (4, 6);
        PRINT N'HATA: coklu guncellemede cakisma engellenmedi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 18) SOZLESME UCRETI ODENEN TUTARIN ALTINA DUSURULEMEZ (51010) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_Sozlesmeler_Guncelle
            @SozlesmeID = 9, @TekneID = 7, @BaglamaYeriID = 11, @SezonID = 3,
            @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31',
            @Ucret = 10000.00, @Durum = N'Aktif', @Notlar = N'Ozel yelkenli baglama';
        PRINT N'HATA: odenen tutarin altina ucret dusurulebildi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 19) IPTAL SOZLESMEYE ODEME TASINAMAZ (51011) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_Odemeler_Guncelle
            @OdemeID = 26, @SozlesmeID = 4, @Tutar = 26000.00,
            @OdemeYontemi = N'Havale', @OdemeDurumu = N'Bekliyor';
        PRINT N'HATA: iptal sozlesmeye odeme tasinabildi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 20) AKTIF SOZLESMELI YERIN MAKSIMUM BOYU DUSURULEMEZ (51001) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_BaglamaYerleri_Guncelle
            @BaglamaYeriID = 1, @IskeleID = 1, @YerKodu = N'M-01',
            @MaksimumBoy = 5.00, @GunlukUcret = 650.00, @Durum = N'Dolu';
        PRINT N'HATA: aktif sozlesmeli teknenin boyundan kucuk maksimum boy verilebildi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 21) AKTIF SOZLESMELI TEKNENIN BOYU BUYUTULEMEZ (51001) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_Tekneler_Guncelle
            @TekneID = 1, @SahipID = 1, @TekneAdi = N'Mavi Ruzgar', @RuhsatNo = N'TR-34-1001',
            @TekneTipi = N'Yelkenli', @BoyMetre = 30.00, @UretimYili = 2015, @Aktif = 1;
        PRINT N'HATA: aktif sozlesmeli baglama yerinin maksimum boyunu asan tekne boyu verilebildi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 22) TAMAMLANAN BAKIMDA BITIS TARIHI ZORUNLU (50029) ================';
BEGIN TRANSACTION;
    BEGIN TRY
        EXEC dbo.usp_BakimIsleri_Guncelle
            @BakimID = 7, @TekneID = 10, @BakimTuruID = 3, @PersonelID = 4,
            @BaslangicTarihi = '2026-12-14', @BitisTarihi = NULL, @Tutar = 6500.00,
            @Durum = N'Tamamlandi', @Aciklama = NULL;
        PRINT N'HATA: bitis tarihi olmadan bakim Tamamlandi yapilabildi!';
    END TRY
    BEGIN CATCH
        PRINT N'Beklenen hata yakalandi: ' + ERROR_MESSAGE();
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT '================ 23) NESNE SAYILARI ================';
SELECT 'Tablo' AS Nesne, COUNT(*) AS Adet FROM sys.tables WHERE is_ms_shipped = 0 AND schema_id = SCHEMA_ID('dbo')
UNION ALL
SELECT 'Stored Procedure', COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0 AND schema_id = SCHEMA_ID('dbo')
UNION ALL
SELECT 'Trigger', COUNT(*) FROM sys.triggers WHERE parent_id IS NOT NULL AND is_ms_shipped = 0
UNION ALL
SELECT 'View', COUNT(*) FROM sys.views WHERE is_ms_shipped = 0 AND schema_id = SCHEMA_ID('dbo')
UNION ALL
SELECT 'PK disi index (IX_)', COUNT(*) FROM sys.indexes WHERE name LIKE 'IX[_]%' AND OBJECT_SCHEMA_NAME(object_id) = 'dbo';

PRINT 'Testler tamamlandi.';
GO
