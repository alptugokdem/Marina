/* =====================================================================
   MarinaDB - 06_seed_data.sql
   Ornek veri (tum CRUD islemleri stored procedure'lar uzerinden):
     3 iskele, 4 sezon, 12 baglama yeri, 10 tekne sahibi, 14 tekne,
     5 personel, 8 bakim turu, 16 sozlesme, 28 odeme (27 Odendi + 1 Bekliyor),
     13 bakim isi, 19 yakit/su/elektrik tuketim kaydi.
   Tarihler: sezonlar 2025 Kis - 2027 Yaz; odemeler Ekim-Aralik 2026.
   ===================================================================== */

USE MarinaDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

/* ------------------------- ISKELELER ------------------------- */
EXEC dbo.usp_Iskeleler_Ekle @IskeleAdi = N'Merkez Iskele',  @Aciklama = N'Ana rihtim, yelkenli ve katamaran baglama alani';
EXEC dbo.usp_Iskeleler_Ekle @IskeleAdi = N'Balikci Iskelesi', @Aciklama = N'Kucuk motorlu tekneler ve gunubirlik baglama';
EXEC dbo.usp_Iskeleler_Ekle @IskeleAdi = N'Misafir Iskelesi', @Aciklama = N'Gulet ve buyuk tekneler icin misafir baglama alani';
GO

/* ------------------------- SEZONLAR ------------------------- */
EXEC dbo.usp_Sezonlar_Ekle @SezonAdi = N'2025 Kis Sezonu', @BaslangicTarihi = '2025-10-01', @BitisTarihi = '2026-03-31';
EXEC dbo.usp_Sezonlar_Ekle @SezonAdi = N'2026 Yaz Sezonu', @BaslangicTarihi = '2026-05-01', @BitisTarihi = '2026-09-30';
EXEC dbo.usp_Sezonlar_Ekle @SezonAdi = N'2026 Kis Sezonu', @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31';
EXEC dbo.usp_Sezonlar_Ekle @SezonAdi = N'2027 Yaz Sezonu', @BaslangicTarihi = '2027-04-01', @BitisTarihi = '2027-09-30';
GO

/* ------------------------- BAGLAMA YERLERI -------------------------
   Merkez: M-01..M-04, Balikci: B-01..B-04, Misafir: G-01..G-04 */
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 1, @YerKodu = N'M-01', @MaksimumBoy = 25.00, @GunlukUcret = 650.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 1, @YerKodu = N'M-02', @MaksimumBoy = 20.00, @GunlukUcret = 550.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 1, @YerKodu = N'M-03', @MaksimumBoy = 30.00, @GunlukUcret = 800.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 1, @YerKodu = N'M-04', @MaksimumBoy = 18.00, @GunlukUcret = 480.00;

EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 2, @YerKodu = N'B-01', @MaksimumBoy = 12.00, @GunlukUcret = 280.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 2, @YerKodu = N'B-02', @MaksimumBoy = 14.00, @GunlukUcret = 320.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 2, @YerKodu = N'B-03', @MaksimumBoy = 10.00, @GunlukUcret = 220.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 2, @YerKodu = N'B-04', @MaksimumBoy = 16.00, @GunlukUcret = 380.00;

EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 3, @YerKodu = N'G-01', @MaksimumBoy = 40.00, @GunlukUcret = 1250.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 3, @YerKodu = N'G-02', @MaksimumBoy = 35.00, @GunlukUcret = 1050.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 3, @YerKodu = N'G-03', @MaksimumBoy = 28.00, @GunlukUcret = 750.00;
EXEC dbo.usp_BaglamaYerleri_Ekle @IskeleID = 3, @YerKodu = N'G-04', @MaksimumBoy = 15.00, @GunlukUcret = 400.00;
GO

/* ------------------------- TEKNE SAHIPLERI ------------------------- */
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Ahmet',  @Soyad = N'Yilmaz', @Email = N'ahmet.yilmaz@denizmail.com', @Telefon = N'05321001001', @Sehir = N'Istanbul';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Ayse',   @Soyad = N'Demir',  @Email = N'ayse.demir@denizmail.com',  @Telefon = N'05321001002', @Sehir = N'Izmir';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Mehmet', @Soyad = N'Kaya',   @Email = N'mehmet.kaya@denizmail.com', @Telefon = N'05321001003', @Sehir = N'Mugla';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Zeynep', @Soyad = N'Celik',  @Email = N'zeynep.celik@denizmail.com',@Telefon = N'05321001004', @Sehir = N'Istanbul';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Can',    @Soyad = N'Aydin',  @Email = N'can.aydin@denizmail.com',   @Telefon = N'05321001005', @Sehir = N'Antalya';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Elif',   @Soyad = N'Arslan', @Email = N'elif.arslan@denizmail.com', @Telefon = N'05321001006', @Sehir = N'Izmir';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Burak',  @Soyad = N'Dogan',  @Email = N'burak.dogan@denizmail.com', @Telefon = N'05321001007', @Sehir = N'Bodrum';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Selin',  @Soyad = N'Koc',    @Email = N'selin.koc@denizmail.com',   @Telefon = N'05321001008', @Sehir = N'Istanbul';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Emre',   @Soyad = N'Yildiz', @Email = N'emre.yildiz@denizmail.com', @Telefon = N'05321001009', @Sehir = N'Fethiye';
EXEC dbo.usp_TekneSahipleri_Ekle @Ad = N'Deniz',  @Soyad = N'Polat',  @Email = N'deniz.polat@denizmail.com', @Telefon = N'05321001010', @Sehir = N'Marmaris';
GO

/* ------------------------- TEKNELER -------------------------
   Durum alani baslangicta Bosta'dir; sozlesme ve bakim trigger'lari gunceller. */
EXEC dbo.usp_Tekneler_Ekle @SahipID = 1,  @TekneAdi = N'Mavi Ruzgar',   @RuhsatNo = N'TR-34-1001', @TekneTipi = N'Yelkenli',     @BoyMetre = 11.50, @UretimYili = 2015;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 1,  @TekneAdi = N'Deniz Yildizi', @RuhsatNo = N'TR-34-1002', @TekneTipi = N'Motorlu',      @BoyMetre = 9.80,  @UretimYili = 2018;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 2,  @TekneAdi = N'Poyraz',        @RuhsatNo = N'TR-35-1003', @TekneTipi = N'Yelkenli',     @BoyMetre = 12.00, @UretimYili = 2012;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 2,  @TekneAdi = N'Ege Guzeli',    @RuhsatNo = N'TR-35-1004', @TekneTipi = N'Gulet',        @BoyMetre = 24.00, @UretimYili = 2008;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 3,  @TekneAdi = N'Mercan',        @RuhsatNo = N'TR-48-1005', @TekneTipi = N'Katamaran',    @BoyMetre = 14.20, @UretimYili = 2020;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 3,  @TekneAdi = N'Kaptan Kaya',   @RuhsatNo = N'TR-48-1006', @TekneTipi = N'Motorlu',      @BoyMetre = 10.50, @UretimYili = 2016;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 4,  @TekneAdi = N'Beyaz Marti',   @RuhsatNo = N'TR-34-1007', @TekneTipi = N'Yelkenli',     @BoyMetre = 10.00, @UretimYili = 2014;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 5,  @TekneAdi = N'Lodos',        @RuhsatNo = N'TR-07-1008', @TekneTipi = N'SuratTeknesi', @BoyMetre = 13.50, @UretimYili = 2022;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 5,  @TekneAdi = N'Meltem',       @RuhsatNo = N'TR-07-1009', @TekneTipi = N'Motorlu',      @BoyMetre = 8.50,  @UretimYili = 2019;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 6,  @TekneAdi = N'Inci',         @RuhsatNo = N'TR-35-1010', @TekneTipi = N'Yelkenli',     @BoyMetre = 11.20, @UretimYili = 2011;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 7,  @TekneAdi = N'Yakamoz',      @RuhsatNo = N'TR-48-1011', @TekneTipi = N'Motorlu',      @BoyMetre = 9.20,  @UretimYili = 2017;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 8,  @TekneAdi = N'Ruzgarin Kizi',@RuhsatNo = N'TR-34-1012', @TekneTipi = N'Katamaran',    @BoyMetre = 15.00, @UretimYili = 2021;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 9,  @TekneAdi = N'Derya',        @RuhsatNo = N'TR-48-1013', @TekneTipi = N'Gulet',        @BoyMetre = 26.00, @UretimYili = 2006;
EXEC dbo.usp_Tekneler_Ekle @SahipID = 10, @TekneAdi = N'Firtina',      @RuhsatNo = N'TR-48-1014', @TekneTipi = N'SuratTeknesi', @BoyMetre = 12.80, @UretimYili = 2023;
GO

/* ------------------------- PERSONEL ------------------------- */
EXEC dbo.usp_Personel_Ekle @AdSoyad = N'Kemal Aksoy',  @Gorev = N'Iskele Sefi',          @Telefon = N'05331002001';
EXEC dbo.usp_Personel_Ekle @AdSoyad = N'Sevgi Erdem',  @Gorev = N'Tekniker',             @Telefon = N'05331002002';
EXEC dbo.usp_Personel_Ekle @AdSoyad = N'Onur Tekin',   @Gorev = N'Bakim Ustasi',         @Telefon = N'05331002003';
EXEC dbo.usp_Personel_Ekle @AdSoyad = N'Fatma Koc',    @Gorev = N'Elektrik Teknisyeni',  @Telefon = N'05331002004';
EXEC dbo.usp_Personel_Ekle @AdSoyad = N'Hakan Ozturk', @Gorev = N'Bakim Ustasi',         @Telefon = N'05331002005';
GO

/* ------------------------- BAKIM TURLERI -------------------------
   En pahali tur: Motor Bakimi ve Revizyon (22000.00 TL) */
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Karina Temizligi ve Boya',       @BirimFiyat = 14500.00, @TahminiSureGun = 3, @Aciklama = N'Cekekte govde temizligi, zemin astari ve zehirli boya uygulamasi';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Motor Bakimi ve Revizyon',       @BirimFiyat = 22000.00, @TahminiSureGun = 5, @Aciklama = N'Motor yagi, filtreler, impeller ve genel revizyon islemleri';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Elektrik Tesisati Kontrolu',     @BirimFiyat = 6500.00,  @TahminiSureGun = 1, @Aciklama = N'Akue, alternator, pano ve kablo baglantilari kontrolu';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Yelken ve Arma Bakimi',          @BirimFiyat = 9800.00,  @TahminiSureGun = 2, @Aciklama = N'Yelken donanimi, halat ve direk arma kontrolu';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Zincir ve Palamar Bakimi',       @BirimFiyat = 3200.00,  @TahminiSureGun = 1, @Aciklama = N'Zincir temizligi, pas sokucu ve palamar yenileme';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Tatli Su Sistemi Bakimi',        @BirimFiyat = 4800.00,  @TahminiSureGun = 2, @Aciklama = N'Tatli su tanki, pompa ve filtre bakimi';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Navigasyon Cihazlari Guncelleme',@BirimFiyat = 5400.00,  @TahminiSureGun = 1, @Aciklama = N'Chartplotter, AIS ve otopilot yazilim guncellemeleri';
EXEC dbo.usp_BakimTurleri_Ekle @TurAdi = N'Kislamaya Hazirlik',             @BirimFiyat = 12500.00, @TahminiSureGun = 4, @Aciklama = N'Branda montaji, donma korumasi ve kis bakim paketi';
GO

/* =====================================================================
   SOZLESMELER
   Once gecmis sezon sozlesmeleri (Kapali / Iptal), sonra 2026 Kis
   sezonunda 10 aktif sozlesme. Aktif sozlesmeler farkli tekne ve
   farkli baglama yerlerine aittir.
   ===================================================================== */
/* Gecmis sezon sozlesmeleri */
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 3,  @BaglamaYeriID = 2,  @SezonID = 2, @BaslangicTarihi = '2026-05-01', @BitisTarihi = '2026-09-30', @Ucret = 38500.00, @Durum = N'Kapali', @Notlar = N'2026 yaz sezonu erken kayit';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 4,  @BaglamaYeriID = 9,  @SezonID = 2, @BaslangicTarihi = '2026-05-01', @BitisTarihi = '2026-09-30', @Ucret = 96000.00, @Durum = N'Kapali', @Notlar = N'Gulet tam sezon baglama';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 8,  @BaglamaYeriID = 3,  @SezonID = 2, @BaslangicTarihi = '2026-05-01', @BitisTarihi = '2026-09-30', @Ucret = 62000.00, @Durum = N'Kapali', @Notlar = N'Surat teknesi yaz sezonu';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 10, @BaglamaYeriID = 8,  @SezonID = 2, @BaslangicTarihi = '2026-05-15', @BitisTarihi = '2026-09-15', @Ucret = 18500.00, @Durum = N'Iptal',  @Notlar = N'Tekne satildigi icin iptal edildi';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 11, @BaglamaYeriID = 6,  @SezonID = 1, @BaslangicTarihi = '2025-10-01', @BitisTarihi = '2026-03-31', @Ucret = 22000.00, @Durum = N'Kapali', @Notlar = N'2025 kis sezonu';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 14, @BaglamaYeriID = 12, @SezonID = 2, @BaslangicTarihi = '2026-06-01', @BitisTarihi = '2026-09-15', @Ucret = 21000.00, @Durum = N'Iptal',  @Notlar = N'Musteri vazgecti';

/* 2026 Kis sezonu aktif sozlesmeleri */
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 1,  @BaglamaYeriID = 1,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 78000.00, @Durum = N'Aktif', @Notlar = N'Kis sezonu yillik baglama';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 5,  @BaglamaYeriID = 3,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 86000.00, @Durum = N'Aktif', @Notlar = N'Katamaran kis sezonu';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 7,  @BaglamaYeriID = 11, @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 54000.00, @Durum = N'Aktif', @Notlar = N'Ozel yelkenli baglama';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 12, @BaglamaYeriID = 10, @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 72000.00, @Durum = N'Aktif', @Notlar = N'Misafir iskelesi katamaran';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 13, @BaglamaYeriID = 9,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 94500.00, @Durum = N'Aktif', @Notlar = N'Gulet kis sezonu';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 6,  @BaglamaYeriID = 8,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 28000.00, @Durum = N'Aktif', @Notlar = N'Balikci iskelesi motorlu tekne';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 9,  @BaglamaYeriID = 5,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 21000.00, @Durum = N'Aktif', @Notlar = N'Kucuk tekne kis sezonu';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 10, @BaglamaYeriID = 4,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 52000.00, @Durum = N'Aktif', @Notlar = N'Yeni sezon baglama';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 11, @BaglamaYeriID = 6,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 38000.00, @Durum = N'Aktif', @Notlar = N'Kis sezonu yenileme';
EXEC dbo.usp_Sozlesmeler_Ekle @TekneID = 2,  @BaglamaYeriID = 7,  @SezonID = 3, @BaslangicTarihi = '2026-10-01', @BitisTarihi = '2027-03-31', @Ucret = 26000.00, @Durum = N'Aktif', @Notlar = N'Balikci iskelesi son yer';
GO

/* =====================================================================
   ODEMELER (usp_Odemeler_Ekle)
   Her sozlesmenin OdenenTutar alani trigger tarafindan hesaplanir.
   ===================================================================== */
/* Sozlesme 1: 38500 / 38500 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 1,  @Tutar = 20000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-05T10:15:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 1,  @Tutar = 18500.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-12T14:20:00';
/* Sozlesme 2: 96000 / 96000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 2,  @Tutar = 40000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-08T09:30:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 2,  @Tutar = 30000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-20T11:45:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 2,  @Tutar = 26000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-05T16:10:00';
/* Sozlesme 3: 62000 / 62000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 3,  @Tutar = 31000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-14T13:00:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 3,  @Tutar = 31000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-25T15:30:00';
/* Sozlesme 5: 22000 / 22000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 5,  @Tutar = 12000.00, @OdemeYontemi = N'Nakit',      @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-22T10:05:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 5,  @Tutar = 10000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-03T12:40:00';
/* Sozlesme 7: 65000 / 78000 (kalan 13000) */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 7,  @Tutar = 26000.00, @OdemeYontemi = N'Online',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-03T09:10:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 7,  @Tutar = 26000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-05T10:50:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 7,  @Tutar = 13000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-10T17:00:00';
/* Sozlesme 8: 86000 / 86000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 8,  @Tutar = 30000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-06T14:00:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 8,  @Tutar = 30000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-08T11:20:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 8,  @Tutar = 26000.00, @OdemeYontemi = N'Online',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-12T15:45:00';
/* Sozlesme 9: 36000 / 54000 (kalan 18000) */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 9,  @Tutar = 18000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-11T10:30:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 9,  @Tutar = 18000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-15T13:15:00';
/* Sozlesme 10: 48000 / 72000 (kalan 24000) */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 10, @Tutar = 24000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-20T09:50:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 10, @Tutar = 24000.00, @OdemeYontemi = N'Online',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-01T14:25:00';
/* Sozlesme 11: 94500 / 94500 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 11, @Tutar = 31500.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-10-02T09:00:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 11, @Tutar = 31500.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-02T11:10:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 11, @Tutar = 31500.00, @OdemeYontemi = N'Online',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-02T16:05:00';
/* Sozlesme 12: 28000 / 28000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 12, @Tutar = 14000.00, @OdemeYontemi = N'Nakit',      @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-10T10:00:00';
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 12, @Tutar = 14000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-15T14:30:00';
/* Sozlesme 13: 21000 / 21000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 13, @Tutar = 21000.00, @OdemeYontemi = N'Online',     @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-12-08T11:35:00';
/* Sozlesme 14: 26000 Bekliyor (OdenenTutar = 0) */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 14, @Tutar = 26000.00, @OdemeYontemi = N'Havale',     @OdemeDurumu = N'Bekliyor', @OdemeTarihi = '2026-12-16T09:20:00';
/* Sozlesme 15: 19000 / 38000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 15, @Tutar = 19000.00, @OdemeYontemi = N'KrediKarti', @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-18T15:00:00';
/* Sozlesme 16: 13000 / 26000 */
EXEC dbo.usp_Odemeler_Ekle @SozlesmeID = 16, @Tutar = 13000.00, @OdemeYontemi = N'Nakit',      @OdemeDurumu = N'Odendi', @OdemeTarihi = '2026-11-22T10:45:00';
GO

/* =====================================================================
   BAKIM ISLERI (cekek / bakim / onarim is emirleri)
   Trigger'lar Tekneler.Durum alanini gunceller.
   ===================================================================== */
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 5,  @BakimTuruID = 2, @PersonelID = 2, @BaslangicTarihi = '2026-11-10', @BitisTarihi = '2026-11-14', @Tutar = 23500.00, @Durum = N'Tamamlandi',   @Aciklama = N'Motor periyodik bakimi ve filtre degisimi';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 7,  @BakimTuruID = 4, @PersonelID = 3, @BaslangicTarihi = '2026-12-10', @BitisTarihi = NULL,         @Tutar = 10500.00, @Durum = N'DevamEdiyor',  @Aciklama = N'Yelken ve arma gozden gecirme';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 13, @BakimTuruID = 5, @PersonelID = 1, @BaslangicTarihi = '2026-10-15', @BitisTarihi = '2026-10-16', @Tutar = 3400.00,  @Durum = N'Tamamlandi',   @Aciklama = N'Zincir temizligi ve palamar yenileme';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 3,  @BakimTuruID = 1, @PersonelID = 3, @BaslangicTarihi = '2026-06-10', @BitisTarihi = '2026-06-15', @Tutar = 15500.00, @Durum = N'Tamamlandi',   @Aciklama = N'Sezon oncesi karina boyasi';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 4,  @BakimTuruID = 1, @PersonelID = 5, @BaslangicTarihi = '2026-05-20', @BitisTarihi = '2026-05-28', @Tutar = 17200.00, @Durum = N'Tamamlandi',   @Aciklama = N'Gulet karina bakimi ve boya';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 8,  @BakimTuruID = 2, @PersonelID = 2, @BaslangicTarihi = '2026-07-01', @BitisTarihi = '2026-07-05', @Tutar = 22000.00, @Durum = N'Tamamlandi',   @Aciklama = N'Motor revizyonu';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 10, @BakimTuruID = 3, @PersonelID = 4, @BaslangicTarihi = '2026-12-14', @BitisTarihi = NULL,         @Tutar = 6500.00,  @Durum = N'Planlandi',    @Aciklama = N'Elektrik panosu ve kablo kontrolu';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 14, @BakimTuruID = 8, @PersonelID = 5, @BaslangicTarihi = '2026-12-05', @BitisTarihi = NULL,         @Tutar = 12500.00, @Durum = N'DevamEdiyor',  @Aciklama = N'Kislamaya hazirlik ve branda montaji';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 12, @BakimTuruID = 7, @PersonelID = 2, @BaslangicTarihi = '2026-11-20', @BitisTarihi = '2026-11-20', @Tutar = 5400.00,  @Durum = N'Tamamlandi',   @Aciklama = N'Navigasyon cihazlari yazilim guncellemesi';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 9,  @BakimTuruID = 6, @PersonelID = 4, @BaslangicTarihi = '2026-11-02', @BitisTarihi = '2026-11-03', @Tutar = 4800.00,  @Durum = N'Tamamlandi',   @Aciklama = N'Tatli su tanki ve pompa bakimi';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 6,  @BakimTuruID = 5, @PersonelID = 1, @BaslangicTarihi = '2026-12-01', @BitisTarihi = '2026-12-02', @Tutar = 3200.00,  @Durum = N'Tamamlandi',   @Aciklama = N'Palamar ve zincir bakimi';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 11, @BakimTuruID = 6, @PersonelID = 4, @BaslangicTarihi = '2026-12-16', @BitisTarihi = NULL,         @Tutar = 4800.00,  @Durum = N'Iptal',        @Aciklama = N'Musteri talebiyle iptal edildi';
EXEC dbo.usp_BakimIsleri_Ekle @TekneID = 1,  @BakimTuruID = 8, @PersonelID = 5, @BaslangicTarihi = '2026-10-20', @BitisTarihi = '2026-10-24', @Tutar = 13500.00, @Durum = N'Tamamlandi',   @Aciklama = N'Kislamaya hazirlik bakimi';
GO

/* =====================================================================
   TUKETIMLER (yakit / su / elektrik sarfiyatlari)
   Tutar alani PERSISTED hesaplanmis sutundur: Miktar * BirimFiyat
   ===================================================================== */
/* Sozlesme 7 - Mavi Ruzgar */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 7,  @TuketimTuru = N'Yakit',    @Miktar = 320.00, @BirimFiyat = 48.50, @TuketimTarihi = '2026-10-15T08:30:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 7,  @TuketimTuru = N'Su',       @Miktar = 18.00,  @BirimFiyat = 35.00, @TuketimTarihi = '2026-10-28T10:00:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 7,  @TuketimTuru = N'Elektrik', @Miktar = 210.00, @BirimFiyat = 8.20,  @TuketimTarihi = '2026-11-18T09:15:00';
/* Sozlesme 8 - Mercan */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 8,  @TuketimTuru = N'Yakit',    @Miktar = 280.00, @BirimFiyat = 47.00, @TuketimTarihi = '2026-10-19T11:00:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 8,  @TuketimTuru = N'Su',       @Miktar = 12.00,  @BirimFiyat = 32.00, @TuketimTarihi = '2026-11-11T14:20:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 8,  @TuketimTuru = N'Elektrik', @Miktar = 150.00, @BirimFiyat = 8.00,  @TuketimTarihi = '2026-12-09T10:40:00';
/* Sozlesme 9 - Beyaz Marti */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 9,  @TuketimTuru = N'Elektrik', @Miktar = 95.00,  @BirimFiyat = 7.90,  @TuketimTarihi = '2026-10-25T16:00:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 9,  @TuketimTuru = N'Su',       @Miktar = 8.00,   @BirimFiyat = 30.00, @TuketimTarihi = '2026-11-21T12:10:00';
/* Sozlesme 10 - Ruzgarin Kizi */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 10, @TuketimTuru = N'Yakit',    @Miktar = 190.00, @BirimFiyat = 46.50, @TuketimTarihi = '2026-10-30T09:45:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 10, @TuketimTuru = N'Elektrik', @Miktar = 120.00, @BirimFiyat = 8.10,  @TuketimTarihi = '2026-12-04T15:00:00';
/* Sozlesme 11 - Derya (buyuk gulet) */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 11, @TuketimTuru = N'Yakit',    @Miktar = 900.00, @BirimFiyat = 45.00, @TuketimTarihi = '2026-10-12T08:00:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 11, @TuketimTuru = N'Su',       @Miktar = 60.00,  @BirimFiyat = 30.00, @TuketimTarihi = '2026-11-16T10:30:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 11, @TuketimTuru = N'Elektrik', @Miktar = 480.00, @BirimFiyat = 9.00,  @TuketimTarihi = '2026-12-13T11:20:00';
/* Sozlesme 12 - Kaptan Kaya */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 12, @TuketimTuru = N'Yakit',    @Miktar = 140.00, @BirimFiyat = 46.00, @TuketimTarihi = '2026-11-27T09:30:00';
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 12, @TuketimTuru = N'Su',       @Miktar = 6.00,   @BirimFiyat = 32.00, @TuketimTarihi = '2026-12-07T13:50:00';
/* Sozlesme 13 - Meltem */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 13, @TuketimTuru = N'Yakit',    @Miktar = 110.00, @BirimFiyat = 47.50, @TuketimTarihi = '2026-11-29T10:15:00';
/* Sozlesme 14 - Inci */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 14, @TuketimTuru = N'Su',       @Miktar = 7.00,   @BirimFiyat = 33.00, @TuketimTarihi = '2026-12-06T14:40:00';
/* Sozlesme 15 - Yakamoz */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 15, @TuketimTuru = N'Elektrik', @Miktar = 70.00,  @BirimFiyat = 7.80,  @TuketimTarihi = '2026-12-11T12:05:00';
/* Sozlesme 16 - Deniz Yildizi */
EXEC dbo.usp_Tuketimler_Ekle @SozlesmeID = 16, @TuketimTuru = N'Yakit',    @Miktar = 85.00,  @BirimFiyat = 48.00, @TuketimTarihi = '2026-12-16T15:30:00';
GO

/* M-02 baglama yeri bakima alinir (aktif sozlesmesi yok, durum raporu cesitlenir) */
EXEC dbo.usp_BaglamaYerleri_Guncelle
    @BaglamaYeriID = 2, @IskeleID = 1, @YerKodu = N'M-02',
    @MaksimumBoy = 20.00, @GunlukUcret = 550.00, @Durum = N'Bakimda';
GO

/* =====================================================================
   OZET DOGRULAMA
   ===================================================================== */
SELECT 'Iskeleler' AS Tablo, COUNT(*) AS Adet FROM dbo.Iskeleler
UNION ALL SELECT 'Sezonlar', COUNT(*) FROM dbo.Sezonlar
UNION ALL SELECT 'BaglamaYerleri', COUNT(*) FROM dbo.BaglamaYerleri
UNION ALL SELECT 'TekneSahipleri', COUNT(*) FROM dbo.TekneSahipleri
UNION ALL SELECT 'Tekneler', COUNT(*) FROM dbo.Tekneler
UNION ALL SELECT 'Personel', COUNT(*) FROM dbo.Personel
UNION ALL SELECT 'BakimTurleri', COUNT(*) FROM dbo.BakimTurleri
UNION ALL SELECT 'Sozlesmeler', COUNT(*) FROM dbo.Sozlesmeler
UNION ALL SELECT 'Odemeler', COUNT(*) FROM dbo.Odemeler
UNION ALL SELECT 'BakimIsleri', COUNT(*) FROM dbo.BakimIsleri
UNION ALL SELECT 'Tuketimler', COUNT(*) FROM dbo.Tuketimler
UNION ALL SELECT 'SozlesmeLog', COUNT(*) FROM dbo.SozlesmeLog
UNION ALL SELECT 'OdemeLog', COUNT(*) FROM dbo.OdemeLog
UNION ALL SELECT 'BakimLog', COUNT(*) FROM dbo.BakimLog
UNION ALL SELECT 'SahipLog', COUNT(*) FROM dbo.SahipLog;

/* OdenenTutar tutarliligi (0 satir donmeli) */
SELECT z.SozlesmeID, z.Ucret, z.OdenenTutar,
       ISNULL(SUM(CASE WHEN o.OdemeDurumu = N'Odendi' THEN o.Tutar ELSE 0 END), 0) AS Hesaplanan
FROM dbo.Sozlesmeler z
LEFT JOIN dbo.Odemeler o ON o.SozlesmeID = z.SozlesmeID
GROUP BY z.SozlesmeID, z.Ucret, z.OdenenTutar
HAVING z.OdenenTutar <> ISNULL(SUM(CASE WHEN o.OdemeDurumu = N'Odendi' THEN o.Tutar ELSE 0 END), 0);

/* Tekne ve baglama yeri durum ozeti */
SELECT Durum, COUNT(*) AS TekneSayisi FROM dbo.Tekneler GROUP BY Durum ORDER BY Durum;
SELECT Durum, COUNT(*) AS YerSayisi FROM dbo.BaglamaYerleri GROUP BY Durum ORDER BY Durum;
GO

PRINT 'Ornek veriler basariyla yuklendi.';
GO
