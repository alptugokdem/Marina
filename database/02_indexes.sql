/* =====================================================================
   MarinaDB - 02_indexes.sql
   PK disi NONCLUSTERED index'ler (3 tablo uzerinde toplam 8 index)
   - Tekneler    : TekneAdi, SahipID, TekneTipi
   - Sozlesmeler : TekneID, BaglamaYeriID, Durum
   - BakimIsleri : TekneID, Durum
   ===================================================================== */

USE MarinaDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ---------- TEKNELER (3) ---------- */
CREATE NONCLUSTERED INDEX IX_Tekneler_TekneAdi
    ON dbo.Tekneler (TekneAdi)
    INCLUDE (SahipID, BoyMetre, Durum, Aktif);

CREATE NONCLUSTERED INDEX IX_Tekneler_SahipID
    ON dbo.Tekneler (SahipID)
    INCLUDE (TekneAdi, RuhsatNo, Durum);

CREATE NONCLUSTERED INDEX IX_Tekneler_TekneTipi
    ON dbo.Tekneler (TekneTipi)
    INCLUDE (TekneAdi, BoyMetre);
GO

/* ---------- SOZLESMELER (3) ---------- */
CREATE NONCLUSTERED INDEX IX_Sozlesmeler_TekneID
    ON dbo.Sozlesmeler (TekneID)
    INCLUDE (BaglamaYeriID, SezonID, Durum, Ucret);

CREATE NONCLUSTERED INDEX IX_Sozlesmeler_BaglamaYeriID
    ON dbo.Sozlesmeler (BaglamaYeriID)
    INCLUDE (BaslangicTarihi, BitisTarihi, Durum);

CREATE NONCLUSTERED INDEX IX_Sozlesmeler_Durum
    ON dbo.Sozlesmeler (Durum)
    INCLUDE (BaslangicTarihi, BitisTarihi, Ucret, OdenenTutar);
GO

/* ---------- BAKIM ISLERI (2) ---------- */
CREATE NONCLUSTERED INDEX IX_BakimIsleri_TekneID
    ON dbo.BakimIsleri (TekneID)
    INCLUDE (BakimTuruID, Durum, BaslangicTarihi, Tutar);

CREATE NONCLUSTERED INDEX IX_BakimIsleri_Durum
    ON dbo.BakimIsleri (Durum)
    INCLUDE (BaslangicTarihi, BitisTarihi, Tutar);
GO

/* Dogrulama ciktisi */
SELECT OBJECT_NAME(i.object_id) AS Tablo,
       i.name AS IndexAdi,
       STUFF((
           SELECT N', ' + c.name
           FROM sys.index_columns ic
           JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
           WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.is_included_column = 0
           ORDER BY ic.key_ordinal
           FOR XML PATH(N''), TYPE
       ).value(N'.', N'NVARCHAR(MAX)'), 1, 2, N'') AS AnahtarSutunlar
FROM sys.indexes i
WHERE i.name LIKE N'IX[_]%'
  AND i.object_id IN (OBJECT_ID(N'dbo.Tekneler'), OBJECT_ID(N'dbo.Sozlesmeler'), OBJECT_ID(N'dbo.BakimIsleri'))
ORDER BY Tablo, IndexAdi;
GO
