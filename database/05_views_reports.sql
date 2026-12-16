/* =====================================================================
   MarinaDB - 05_views_reports.sql
   4 view + 7 ozel rapor stored procedure
   ===================================================================== */

USE MarinaDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================
   VIEW'LAR
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_AktifSozlesmeler
AS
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
       z.BaslangicTarihi,
       z.BitisTarihi,
       z.Ucret,
       z.OdenenTutar,
       CAST(z.Ucret - z.OdenenTutar AS DECIMAL(12,2)) AS KalanTutar,
       z.Durum
FROM dbo.Sozlesmeler z
JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
JOIN dbo.BaglamaYerleri b ON b.BaglamaYeriID = z.BaglamaYeriID
JOIN dbo.Iskeleler i ON i.IskeleID = b.IskeleID
JOIN dbo.Sezonlar sz ON sz.SezonID = z.SezonID
WHERE z.Durum = N'Aktif';
GO

CREATE OR ALTER VIEW dbo.vw_TekneDetay
AS
SELECT t.TekneID,
       t.TekneAdi,
       t.RuhsatNo,
       t.TekneTipi,
       t.BoyMetre,
       t.UretimYili,
       t.Durum,
       t.Aktif,
       s.SahipID,
       s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
       s.Email,
       s.Sehir,
       (SELECT COUNT(*) FROM dbo.Sozlesmeler z
        WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') AS AktifSozlesmeSayisi,
       (SELECT COUNT(*) FROM dbo.BakimIsleri b
        WHERE b.TekneID = t.TekneID) AS BakimSayisi,
       ISNULL((SELECT SUM(b.Tutar) FROM dbo.BakimIsleri b
               WHERE b.TekneID = t.TekneID AND b.Durum = N'Tamamlandi'), 0) AS ToplamBakimTutari,
       ISNULL((SELECT SUM(tk.Tutar) FROM dbo.Tuketimler tk
               JOIN dbo.Sozlesmeler z ON z.SozlesmeID = tk.SozlesmeID
               WHERE z.TekneID = t.TekneID), 0) AS ToplamTuketimTutari
FROM dbo.Tekneler t
JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID;
GO

CREATE OR ALTER VIEW dbo.vw_BakimOzet
AS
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
LEFT JOIN dbo.Personel p ON p.PersonelID = b.PersonelID;
GO

CREATE OR ALTER VIEW dbo.vw_TahsilatOzet
AS
SELECT z.SozlesmeID,
       t.TekneAdi,
       s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
       sz.SezonAdi,
       z.Ucret,
       z.OdenenTutar,
       CAST(z.Ucret - z.OdenenTutar AS DECIMAL(12,2)) AS KalanTutar,
       (SELECT COUNT(*) FROM dbo.Odemeler o
        WHERE o.SozlesmeID = z.SozlesmeID AND o.OdemeDurumu = N'Odendi') AS OdemeSayisi,
       (SELECT MAX(o.OdemeTarihi) FROM dbo.Odemeler o
        WHERE o.SozlesmeID = z.SozlesmeID AND o.OdemeDurumu = N'Odendi') AS SonOdemeTarihi,
       z.Durum
FROM dbo.Sozlesmeler z
JOIN dbo.Tekneler t ON t.TekneID = z.TekneID
JOIN dbo.TekneSahipleri s ON s.SahipID = t.SahipID
JOIN dbo.Sezonlar sz ON sz.SezonID = z.SezonID;
GO

/* =====================================================================
   OZEL RAPOR SORGULARI
   ===================================================================== */

/* 1) En pahali bakim turu (esit fiyatli birden fazla tur varsa hepsi) */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_EnPahaliBakimTuru
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 WITH TIES
           bt.BakimTuruID,
           bt.TurAdi,
           bt.BirimFiyat,
           bt.TahminiSureGun,
           bt.Aciklama,
           (SELECT COUNT(*) FROM dbo.BakimIsleri b WHERE b.BakimTuruID = bt.BakimTuruID) AS IsSayisi
    FROM dbo.BakimTurleri bt
    WHERE bt.Aktif = 1
    ORDER BY bt.BirimFiyat DESC;
END
GO

/* 2) En cok odeme yapan tekne sahibi (toplam tahsilat) */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_EnCokOdemeYapanSahip
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 WITH TIES
           s.SahipID,
           s.Ad + N' ' + s.Soyad AS SahipAdSoyad,
           s.Email,
           s.Sehir,
           COUNT(DISTINCT t.TekneID) AS TekneSayisi,
           COUNT(DISTINCT o.SozlesmeID) AS SozlesmeSayisi,
           COUNT(*) AS OdemeSayisi,
           CAST(SUM(o.Tutar) AS DECIMAL(18,2)) AS ToplamOdeme
    FROM dbo.TekneSahipleri s
    JOIN dbo.Tekneler t ON t.SahipID = s.SahipID
    JOIN dbo.Sozlesmeler z ON z.TekneID = t.TekneID
    JOIN dbo.Odemeler o ON o.SozlesmeID = z.SozlesmeID
    WHERE o.OdemeDurumu = N'Odendi'
    GROUP BY s.SahipID, s.Ad, s.Soyad, s.Email, s.Sehir
    ORDER BY SUM(o.Tutar) DESC;
END
GO

/* 3) Aylik tahsilat trendi (yalnizca Odendi odemeler) */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_AylikTahsilat
    @Yil INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT YEAR(o.OdemeTarihi) AS Yil,
           MONTH(o.OdemeTarihi) AS Ay,
           COUNT(*) AS OdemeSayisi,
           CAST(SUM(o.Tutar) AS DECIMAL(18,2)) AS Tahsilat
    FROM dbo.Odemeler o
    WHERE o.OdemeDurumu = N'Odendi'
      AND (@Yil IS NULL OR YEAR(o.OdemeTarihi) = @Yil)
    GROUP BY YEAR(o.OdemeTarihi), MONTH(o.OdemeTarihi)
    ORDER BY Yil, Ay;
END
GO

/* 4) Iskele bazinda baglama yeri doluluk orani */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_IskeleDoluluk
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.IskeleID,
           i.IskeleAdi,
           COUNT(b.BaglamaYeriID) AS ToplamYer,
           SUM(CASE WHEN b.Durum = N'Dolu' THEN 1 ELSE 0 END) AS DoluYer,
           SUM(CASE WHEN b.Durum = N'Bos' THEN 1 ELSE 0 END) AS BosYer,
           SUM(CASE WHEN b.Durum = N'Bakimda' THEN 1 ELSE 0 END) AS BakimdaYer,
           CAST(SUM(CASE WHEN b.Durum = N'Dolu' THEN 1 ELSE 0 END) * 100.0
                / NULLIF(COUNT(b.BaglamaYeriID), 0) AS DECIMAL(5,2)) AS DolulukOrani
    FROM dbo.Iskeleler i
    LEFT JOIN dbo.BaglamaYerleri b ON b.IskeleID = i.IskeleID
    GROUP BY i.IskeleID, i.IskeleAdi
    ORDER BY DolulukOrani DESC, i.IskeleAdi;
END
GO

/* 5) Bakim turu bazinda tamamlanan is ve gelir */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_BakimTuruGelir
AS
BEGIN
    SET NOCOUNT ON;
    SELECT bt.BakimTuruID,
           bt.TurAdi,
           bt.BirimFiyat,
           COUNT(b.BakimID) AS IsSayisi,
           SUM(CASE WHEN b.Durum = N'Tamamlandi' THEN 1 ELSE 0 END) AS TamamlananIs,
           CAST(ISNULL(SUM(CASE WHEN b.Durum = N'Tamamlandi' THEN b.Tutar ELSE 0 END), 0) AS DECIMAL(18,2)) AS ToplamGelir
    FROM dbo.BakimTurleri bt
    LEFT JOIN dbo.BakimIsleri b ON b.BakimTuruID = bt.BakimTuruID AND b.Durum <> N'Iptal'
    GROUP BY bt.BakimTuruID, bt.TurAdi, bt.BirimFiyat
    ORDER BY ToplamGelir DESC, bt.TurAdi;
END
GO

/* 6) Yakit / su / elektrik tuketim dagilimi */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_TuketimDagilimi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT tk.TuketimTuru,
           COUNT(*) AS KayitSayisi,
           CAST(SUM(tk.Miktar) AS DECIMAL(18,2)) AS ToplamMiktar,
           CAST(AVG(tk.BirimFiyat) AS DECIMAL(18,2)) AS OrtalamaBirimFiyat,
           CAST(SUM(tk.Tutar) AS DECIMAL(18,2)) AS ToplamTutar
    FROM dbo.Tuketimler tk
    GROUP BY tk.TuketimTuru
    ORDER BY ToplamTutar DESC;
END
GO

/* 7) Personel bazinda bakim is yuku */
CREATE OR ALTER PROCEDURE dbo.usp_Rapor_PersonelIsYuku
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PersonelID,
           p.AdSoyad AS PersonelAdSoyad,
           p.Gorev,
           p.Aktif,
           COUNT(b.BakimID) AS IsSayisi,
           SUM(CASE WHEN b.Durum IN (N'Planlandi', N'DevamEdiyor') THEN 1 ELSE 0 END) AS AcikIsSayisi,
           SUM(CASE WHEN b.Durum = N'Tamamlandi' THEN 1 ELSE 0 END) AS TamamlananIs,
           CAST(ISNULL(SUM(CASE WHEN b.Durum = N'Tamamlandi' THEN b.Tutar ELSE 0 END), 0) AS DECIMAL(18,2)) AS ToplamBakimTutari
    FROM dbo.Personel p
    LEFT JOIN dbo.BakimIsleri b ON b.PersonelID = p.PersonelID
    GROUP BY p.PersonelID, p.AdSoyad, p.Gorev, p.Aktif
    ORDER BY IsSayisi DESC, p.AdSoyad;
END
GO

PRINT '4 view + 7 rapor proseduru basariyla olusturuldu.';
GO
