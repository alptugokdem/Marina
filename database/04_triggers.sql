/* =====================================================================
   MarinaDB - 04_triggers.sql
   Trigger'lar (10 adet):
     1-3) Sozlesmeler     : INSERT / UPDATE / DELETE
          - SozlesmeLog'a denetim kaydi
          - BaglamaYerleri.Durum (Dolu/Bos) ve Tekneler.Durum (Bagli/Bosta/Bakimda)
          - Tekne boyu <= baglama yeri maksimum boyu
          - Ayni tekne / baglama yeri icin aktif sozlesme tarih cakismasi engeli
          - Odendi odemesi olan sozlesme iptal edilemez
          - Sozlesme ucreti odenen tutarin altina dusurulemez
     4-6) Odemeler        : INSERT / UPDATE / DELETE
          - OdemeLog'a denetim kaydi
          - Sozlesmeler.OdenenTutar = Odendi odemelerin toplami
          - Sozlesme ucretini asan odeme engeli
          - Iptal sozlesmeye odeme eklenemez / tasinamaz / Odendi yapilamaz
     7-9) BakimIsleri     : INSERT / UPDATE / DELETE
          - BakimLog'a denetim kaydi
          - Acik bakim isi olan tekne Bakimda, aktif sozlesmesi olan Bagli, digerleri Bosta
     10)  TekneSahipleri  : INSTEAD OF DELETE (soft delete + SahipLog)
   ===================================================================== */

USE MarinaDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================
   1) SOZLESMELER TRIGGER'LARI
   ===================================================================== */
CREATE OR ALTER TRIGGER dbo.trg_Sozlesmeler_Insert
ON dbo.Sozlesmeler
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    /* Tekne, baglama yerinin maksimum boyunu asmamali */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Tekneler t ON t.TekneID = i.TekneID
        JOIN dbo.BaglamaYerleri b ON b.BaglamaYeriID = i.BaglamaYeriID
        WHERE t.BoyMetre > b.MaksimumBoy
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51001, N'Tekne boyu baglama yerinin maksimum boyunu asiyor.', 1;
    END

    /* Ayni tekne icin aktif sozlesme tarih cakismasi */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Sozlesmeler z ON z.TekneID = i.TekneID AND z.Durum = N'Aktif'
        WHERE i.Durum = N'Aktif'
          AND z.SozlesmeID <> i.SozlesmeID
          AND z.BaslangicTarihi <= i.BitisTarihi
          AND i.BaslangicTarihi <= z.BitisTarihi
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51002, N'Bu tekne icin tarihleri cakisan baska bir aktif sozlesme var.', 1;
    END

    /* Ayni baglama yeri icin aktif sozlesme tarih cakismasi */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Sozlesmeler z ON z.BaglamaYeriID = i.BaglamaYeriID AND z.Durum = N'Aktif'
        WHERE i.Durum = N'Aktif'
          AND z.SozlesmeID <> i.SozlesmeID
          AND z.BaslangicTarihi <= i.BitisTarihi
          AND i.BaslangicTarihi <= z.BitisTarihi
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51003, N'Bu baglama yeri icin tarihleri cakisan baska bir aktif sozlesme var.', 1;
    END

    INSERT INTO dbo.SozlesmeLog (SozlesmeID, IslemTipi, Aciklama)
    SELECT i.SozlesmeID, 'INSERT',
           CONCAT(N'Yeni sozlesme #', i.SozlesmeID, N': tekne #', i.TekneID,
                  N', baglama yeri #', i.BaglamaYeriID, N', sezon #', i.SezonID,
                  N', ucret ', CAST(i.Ucret AS NVARCHAR(30)), N' TL, durum ', i.Durum)
    FROM inserted i;

    /* Baglama yeri durumu: aktif sozlesme varsa Dolu */
    UPDATE b
    SET b.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.BaglamaYeriID = b.BaglamaYeriID AND z.Durum = N'Aktif') THEN N'Dolu'
                      WHEN b.Durum = N'Bakimda' THEN N'Bakimda'
                      ELSE N'Bos'
                  END
    FROM dbo.BaglamaYerleri b
    WHERE b.BaglamaYeriID IN (SELECT BaglamaYeriID FROM inserted);

    /* Tekne durumu: acik bakim > aktif sozlesme > bosta */
    UPDATE t
    SET t.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.BakimIsleri bk
                                   WHERE bk.TekneID = t.TekneID AND bk.Durum IN (N'Planlandi', N'DevamEdiyor')) THEN N'Bakimda'
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') THEN N'Bagli'
                      ELSE N'Bosta'
                  END
    FROM dbo.Tekneler t
    WHERE t.TekneID IN (SELECT TekneID FROM inserted);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_Sozlesmeler_Update
ON dbo.Sozlesmeler
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    /* Yalnizca OdenenTutar degistiyse (Odeme trigger'i) is yapma */
    IF NOT UPDATE(TekneID) AND NOT UPDATE(BaglamaYeriID) AND NOT UPDATE(SezonID)
       AND NOT UPDATE(BaslangicTarihi) AND NOT UPDATE(BitisTarihi) AND NOT UPDATE(Ucret)
       AND NOT UPDATE(Durum) AND NOT UPDATE(Notlar)
        RETURN;

    /* Tekne boyu kontrolu */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Tekneler t ON t.TekneID = i.TekneID
        JOIN dbo.BaglamaYerleri b ON b.BaglamaYeriID = i.BaglamaYeriID
        WHERE t.BoyMetre > b.MaksimumBoy
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51001, N'Tekne boyu baglama yerinin maksimum boyunu asiyor.', 1;
    END

    /* Ayni tekne icin aktif sozlesme cakismasi (guncellenen diger satirlar dahil) */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Sozlesmeler z ON z.TekneID = i.TekneID AND z.Durum = N'Aktif'
        WHERE i.Durum = N'Aktif'
          AND z.SozlesmeID <> i.SozlesmeID
          AND z.BaslangicTarihi <= i.BitisTarihi
          AND i.BaslangicTarihi <= z.BitisTarihi
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51002, N'Bu tekne icin tarihleri cakisan baska bir aktif sozlesme var.', 1;
    END

    /* Ayni baglama yeri icin aktif sozlesme cakismasi (guncellenen diger satirlar dahil) */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Sozlesmeler z ON z.BaglamaYeriID = i.BaglamaYeriID AND z.Durum = N'Aktif'
        WHERE i.Durum = N'Aktif'
          AND z.SozlesmeID <> i.SozlesmeID
          AND z.BaslangicTarihi <= i.BitisTarihi
          AND i.BaslangicTarihi <= z.BitisTarihi
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51003, N'Bu baglama yeri icin tarihleri cakisan baska bir aktif sozlesme var.', 1;
    END

    /* Odendi odemesi olan sozlesme dogrudan iptal edilemez (once iade edilmeli) */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON d.SozlesmeID = i.SozlesmeID
        WHERE i.Durum = N'Iptal'
          AND d.Durum <> N'Iptal'
          AND EXISTS (SELECT 1 FROM dbo.Odemeler o
                      WHERE o.SozlesmeID = i.SozlesmeID AND o.OdemeDurumu = N'Odendi')
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51004, N'Odendi odemesi bulunan sozlesme iptal edilemez; once odemeyi Iade yapin.', 1;
    END

    /* Sozlesme ucreti, odenmis tutarin altina dusurulemez */
    IF EXISTS (SELECT 1 FROM inserted WHERE OdenenTutar > Ucret)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51010, N'Odenen toplam tutar sozlesme ucretini asiyor.', 1;
    END

    INSERT INTO dbo.SozlesmeLog (SozlesmeID, IslemTipi, Aciklama)
    SELECT i.SozlesmeID, 'UPDATE',
           CONCAT(N'Sozlesme #', i.SozlesmeID, N' guncellendi: tekne #', i.TekneID,
                  N', baglama yeri #', i.BaglamaYeriID, N', ', CONVERT(CHAR(10), i.BaslangicTarihi, 120),
                  N' - ', CONVERT(CHAR(10), i.BitisTarihi, 120),
                  N', ucret ', CAST(i.Ucret AS NVARCHAR(30)), N' TL, durum ', i.Durum)
    FROM inserted i;

    /* Eski ve yeni baglama yerlerinin durumunu yeniden hesapla */
    UPDATE b
    SET b.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.BaglamaYeriID = b.BaglamaYeriID AND z.Durum = N'Aktif') THEN N'Dolu'
                      WHEN b.Durum = N'Bakimda' THEN N'Bakimda'
                      ELSE N'Bos'
                  END
    FROM dbo.BaglamaYerleri b
    WHERE b.BaglamaYeriID IN (SELECT BaglamaYeriID FROM inserted
                              UNION
                              SELECT BaglamaYeriID FROM deleted);

    /* Eski ve yeni teknelerin durumunu yeniden hesapla */
    UPDATE t
    SET t.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.BakimIsleri bk
                                   WHERE bk.TekneID = t.TekneID AND bk.Durum IN (N'Planlandi', N'DevamEdiyor')) THEN N'Bakimda'
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') THEN N'Bagli'
                      ELSE N'Bosta'
                  END
    FROM dbo.Tekneler t
    WHERE t.TekneID IN (SELECT TekneID FROM inserted
                        UNION
                        SELECT TekneID FROM deleted);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_Sozlesmeler_Delete
ON dbo.Sozlesmeler
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.SozlesmeLog (SozlesmeID, IslemTipi, Aciklama)
    SELECT d.SozlesmeID, 'DELETE',
           CONCAT(N'Sozlesme #', d.SozlesmeID, N' silindi: tekne #', d.TekneID,
                  N', baglama yeri #', d.BaglamaYeriID, N', ucret ',
                  CAST(d.Ucret AS NVARCHAR(30)), N' TL, durum ', d.Durum)
    FROM deleted d;

    /* Silinen sozlesmelerin yeri ve teknesi icin durum yeniden hesaplanir */
    UPDATE b
    SET b.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.BaglamaYeriID = b.BaglamaYeriID AND z.Durum = N'Aktif') THEN N'Dolu'
                      WHEN b.Durum = N'Bakimda' THEN N'Bakimda'
                      ELSE N'Bos'
                  END
    FROM dbo.BaglamaYerleri b
    WHERE b.BaglamaYeriID IN (SELECT BaglamaYeriID FROM deleted);

    UPDATE t
    SET t.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.BakimIsleri bk
                                   WHERE bk.TekneID = t.TekneID AND bk.Durum IN (N'Planlandi', N'DevamEdiyor')) THEN N'Bakimda'
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') THEN N'Bagli'
                      ELSE N'Bosta'
                  END
    FROM dbo.Tekneler t
    WHERE t.TekneID IN (SELECT TekneID FROM deleted);
END
GO

/* =====================================================================
   2) ODEMELER TRIGGER'LARI
      OdenenTutar = yalnizca OdemeDurumu = 'Odendi' olan odemelerin toplami
   ===================================================================== */
CREATE OR ALTER TRIGGER dbo.trg_Odemeler_Insert
ON dbo.Odemeler
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    /* Iptal edilmis sozlesmeye odeme girilemez */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Sozlesmeler z ON z.SozlesmeID = i.SozlesmeID
        WHERE z.Durum = N'Iptal'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51011, N'Iptal edilmis sozlesmeye odeme kaydi eklenemez.', 1;
    END

    /* Odenen toplam, sozlesme ucretini asamaz */
    IF EXISTS (
        SELECT 1
        FROM dbo.Odemeler o
        JOIN dbo.Sozlesmeler z ON z.SozlesmeID = o.SozlesmeID
        WHERE o.SozlesmeID IN (SELECT SozlesmeID FROM inserted)
          AND o.OdemeDurumu = N'Odendi'
        GROUP BY o.SozlesmeID, z.Ucret
        HAVING SUM(o.Tutar) > z.Ucret
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51010, N'Odenen toplam tutar sozlesme ucretini asiyor.', 1;
    END

    INSERT INTO dbo.OdemeLog (OdemeID, SozlesmeID, IslemTipi, Aciklama)
    SELECT i.OdemeID, i.SozlesmeID, 'INSERT',
           CONCAT(N'Yeni odeme #', i.OdemeID, N': sozlesme #', i.SozlesmeID,
                  N', tutar ', CAST(i.Tutar AS NVARCHAR(30)), N' TL, yontem ', i.OdemeYontemi,
                  N', durum ', i.OdemeDurumu, N', fatura ', i.FaturaNo)
    FROM inserted i;

    UPDATE z
    SET z.OdenenTutar = ISNULL((SELECT SUM(o.Tutar) FROM dbo.Odemeler o
                                WHERE o.SozlesmeID = z.SozlesmeID AND o.OdemeDurumu = N'Odendi'), 0)
    FROM dbo.Sozlesmeler z
    WHERE z.SozlesmeID IN (SELECT SozlesmeID FROM inserted);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_Odemeler_Update
ON dbo.Odemeler
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    /* Iptal edilmis sozlesmeye odeme tasinamaz veya Odendi yapilamaz */
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON d.OdemeID = i.OdemeID
        JOIN dbo.Sozlesmeler z ON z.SozlesmeID = i.SozlesmeID
        WHERE z.Durum = N'Iptal'
          AND (i.OdemeDurumu = N'Odendi' OR i.SozlesmeID <> d.SozlesmeID)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51011, N'Iptal edilmis sozlesmeye odeme tasinamaz veya odeme Odendi yapilamaz.', 1;
    END

    /* Odenen toplam, sozlesme ucretini asamaz (yeni sozlesme hedefi uzerinden) */
    IF EXISTS (
        SELECT 1
        FROM dbo.Odemeler o
        JOIN dbo.Sozlesmeler z ON z.SozlesmeID = o.SozlesmeID
        WHERE o.SozlesmeID IN (SELECT SozlesmeID FROM inserted)
          AND o.OdemeDurumu = N'Odendi'
        GROUP BY o.SozlesmeID, z.Ucret
        HAVING SUM(o.Tutar) > z.Ucret
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51010, N'Odenen toplam tutar sozlesme ucretini asiyor.', 1;
    END

    INSERT INTO dbo.OdemeLog (OdemeID, SozlesmeID, IslemTipi, Aciklama)
    SELECT i.OdemeID, i.SozlesmeID, 'UPDATE',
           CONCAT(N'Odeme #', i.OdemeID, N' guncellendi: sozlesme #', i.SozlesmeID,
                  N', tutar ', CAST(i.Tutar AS NVARCHAR(30)), N' TL, yontem ', i.OdemeYontemi,
                  N', durum ', i.OdemeDurumu)
    FROM inserted i;

    /* Odeme baska bir sozlesmeye tasindiysa eski sozlesme de yeniden hesaplanir */
    UPDATE z
    SET z.OdenenTutar = ISNULL((SELECT SUM(o.Tutar) FROM dbo.Odemeler o
                                WHERE o.SozlesmeID = z.SozlesmeID AND o.OdemeDurumu = N'Odendi'), 0)
    FROM dbo.Sozlesmeler z
    WHERE z.SozlesmeID IN (SELECT SozlesmeID FROM inserted
                           UNION
                           SELECT SozlesmeID FROM deleted);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_Odemeler_Delete
ON dbo.Odemeler
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.OdemeLog (OdemeID, SozlesmeID, IslemTipi, Aciklama)
    SELECT d.OdemeID, d.SozlesmeID, 'DELETE',
           CONCAT(N'Odeme #', d.OdemeID, N' silindi: sozlesme #', d.SozlesmeID,
                  N', tutar ', CAST(d.Tutar AS NVARCHAR(30)), N' TL, durum ', d.OdemeDurumu,
                  N', fatura ', d.FaturaNo)
    FROM deleted d;

    UPDATE z
    SET z.OdenenTutar = ISNULL((SELECT SUM(o.Tutar) FROM dbo.Odemeler o
                                WHERE o.SozlesmeID = z.SozlesmeID AND o.OdemeDurumu = N'Odendi'), 0)
    FROM dbo.Sozlesmeler z
    WHERE z.SozlesmeID IN (SELECT SozlesmeID FROM deleted);
END
GO

/* =====================================================================
   3) BAKIM ISLERI TRIGGER'LARI
      Acik bakim (Planlandi / DevamEdiyor) tekneyi 'Bakimda' yapar
   ===================================================================== */
CREATE OR ALTER TRIGGER dbo.trg_BakimIsleri_Insert
ON dbo.BakimIsleri
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BakimLog (BakimID, IslemTipi, Aciklama)
    SELECT i.BakimID, 'INSERT',
           CONCAT(N'Yeni bakim isi #', i.BakimID, N': tekne #', i.TekneID,
                  N', bakim turu #', i.BakimTuruID, N', tutar ',
                  CAST(i.Tutar AS NVARCHAR(30)), N' TL, durum ', i.Durum)
    FROM inserted i;

    UPDATE t
    SET t.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.BakimIsleri bk
                                   WHERE bk.TekneID = t.TekneID AND bk.Durum IN (N'Planlandi', N'DevamEdiyor')) THEN N'Bakimda'
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') THEN N'Bagli'
                      ELSE N'Bosta'
                  END
    FROM dbo.Tekneler t
    WHERE t.TekneID IN (SELECT TekneID FROM inserted);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_BakimIsleri_Update
ON dbo.BakimIsleri
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BakimLog (BakimID, IslemTipi, Aciklama)
    SELECT i.BakimID, 'UPDATE',
           CONCAT(N'Bakim isi #', i.BakimID, N' guncellendi: tekne #', i.TekneID,
                  N', tutar ', CAST(i.Tutar AS NVARCHAR(30)), N' TL, durum ', i.Durum)
    FROM inserted i;

    UPDATE t
    SET t.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.BakimIsleri bk
                                   WHERE bk.TekneID = t.TekneID AND bk.Durum IN (N'Planlandi', N'DevamEdiyor')) THEN N'Bakimda'
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') THEN N'Bagli'
                      ELSE N'Bosta'
                  END
    FROM dbo.Tekneler t
    WHERE t.TekneID IN (SELECT TekneID FROM inserted
                        UNION
                        SELECT TekneID FROM deleted);
END
GO

CREATE OR ALTER TRIGGER dbo.trg_BakimIsleri_Delete
ON dbo.BakimIsleri
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BakimLog (BakimID, IslemTipi, Aciklama)
    SELECT d.BakimID, 'DELETE',
           CONCAT(N'Bakim isi #', d.BakimID, N' silindi: tekne #', d.TekneID,
                  N', tutar ', CAST(d.Tutar AS NVARCHAR(30)), N' TL, durum ', d.Durum)
    FROM deleted d;

    UPDATE t
    SET t.Durum = CASE
                      WHEN EXISTS (SELECT 1 FROM dbo.BakimIsleri bk
                                   WHERE bk.TekneID = t.TekneID AND bk.Durum IN (N'Planlandi', N'DevamEdiyor')) THEN N'Bakimda'
                      WHEN EXISTS (SELECT 1 FROM dbo.Sozlesmeler z
                                   WHERE z.TekneID = t.TekneID AND z.Durum = N'Aktif') THEN N'Bagli'
                      ELSE N'Bosta'
                  END
    FROM dbo.Tekneler t
    WHERE t.TekneID IN (SELECT TekneID FROM deleted);
END
GO

/* =====================================================================
   4) INSTEAD OF DELETE - TEKNE SAHIPLERI (soft delete)
      Fiziksel silme yerine Aktif = 0 yapilir ve SahipLog'a yazilir.
   ===================================================================== */
CREATE OR ALTER TRIGGER dbo.trg_TekneSahipleri_InsteadOfDelete
ON dbo.TekneSahipleri
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE s
    SET s.Aktif = 0
    FROM dbo.TekneSahipleri s
    JOIN deleted d ON d.SahipID = s.SahipID;

    INSERT INTO dbo.SahipLog (SahipID, IslemTipi, Aciklama)
    SELECT d.SahipID, 'SOFT_DELETE',
           CONCAT(N'Fiziksel silme yerine tekne sahibi pasife alindi: ',
                  d.Ad, N' ', d.Soyad, N' (INSTEAD OF DELETE).')
    FROM deleted d;
END
GO

/* =====================================================================
   Dogrulama
   ===================================================================== */
SELECT t.name AS TriggerAdi,
       OBJECT_NAME(t.parent_id) AS Tablo,
       CASE WHEN t.is_instead_of_trigger = 1 THEN 'INSTEAD OF' ELSE 'AFTER' END AS Tur,
       STRING_AGG(te.type_desc, ', ') AS Olaylar
FROM sys.triggers t
JOIN sys.trigger_events te ON te.object_id = t.object_id
WHERE t.parent_id IS NOT NULL AND t.is_ms_shipped = 0
GROUP BY t.name, t.parent_id, t.is_instead_of_trigger
ORDER BY Tablo, TriggerAdi;
GO

PRINT '10 trigger basariyla olusturuldu.';
GO
