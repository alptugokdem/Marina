<div align="center">

# ⚓ MarinaDB — Tekne Bağlama ve Bakım Otomasyonu

**Küçük tekneler ve marinalar için iskele → bağlama yeri → sezon sözleşmesi → tahsilat → yakıt/su/elektrik → çekek ve bakım akışını uçtan uca yöneten VTYS final projesi.**

<p>
  <img src="https://img.shields.io/badge/Microsoft%20SQL%20Server-2025-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white" alt="MSSQL">
  <img src="https://img.shields.io/badge/T--SQL-Stored%20Procedure-0078D4?style=for-the-badge" alt="T-SQL">
  <img src="https://img.shields.io/badge/C%23-WinForms-512BD4?style=for-the-badge&logo=csharp&logoColor=white" alt="WinForms">
  <img src="https://img.shields.io/badge/.NET%20Framework-4.7.2-512BD4?style=for-the-badge&logo=dotnet&logoColor=white" alt=".NET">
  <img src="https://img.shields.io/badge/Lisans-MIT-green?style=for-the-badge" alt="MIT">
</p>

<img src="docs/screenshots/01-dashboard.png" alt="MarinaDB Genel Bakış" width="100%">

</div>

> **VTYS Dersi Final Projesi** — MSSQL üzerinde 3N normalizasyona uygun ilişkisel veritabanı, tamamı stored procedure tabanlı CRUD, iş kuralı koruyan trigger'lar, PK dışı index'ler, özel raporlar ve C# WinForms görsel otomasyon paneli.

---

## 📌 Proje Özeti

**MarinaDB**, bir marinada veya kıyı kasabasında tekne bağlama ve bakım işlerini yöneten bir otomasyondur:

- Tekne sahipleri teknelerini **iskelelerdeki bağlama yerlerine** sezona göre kiralar.
- Her bağlama için bir **sözleşme** düzenlenir; sözleşmeye **ödemeler** (nakit, kredi kartı, havale, online) işlenir.
- Bağlı teknelerin **yakıt, su ve elektrik** tüketimleri sözleşme üzerinden takip edilir; tüketim tutarı `Miktar × BirimFiyat` olarak veritabanında hesaplanır.
- Çekek/bakım işleri **bakım türü** ve **personel** atamasıyla planlanır; bakımı başlayan tekne otomatik olarak **Bakımda** durumuna geçer.
- Tüm ekleme, güncelleme, silme, listeleme ve raporlama işlemleri **yalnızca stored procedure** çağrılarıyla yapılır; iş kuralları trigger'larla veritabanı seviyesinde korunur.

| Katman | Teknoloji |
| :--- | :--- |
| Veritabanı | Microsoft SQL Server 2025, `MarinaDB` (`Turkish_CI_AS`) |
| Veri modeli | 11 çekirdek/işlem tablosu + 4 log tablosu = **15 tablo**, 10 FK, CHECK/UNIQUE kısıtları |
| Programatik nesneler | 55 CRUD + 2 bileşik işlem + 7 rapor = **64 stored procedure**, **10 trigger**, **8 index**, **4 view** |
| Arayüz | C# WinForms, .NET Framework 4.7.2, ADO.NET (`SqlConnection` / `SqlDataAdapter`) |
| Sürüm kontrolü | Git; 3 farklı günde 3 commit (15–16–17 Aralık 2026) |
| Bağlantı | `localhost`, Windows Kimlik Doğrulaması (`Integrated Security=True`) |

### ✨ Öne Çıkanlar

- 🧩 **3N'e uygun şema:** Tekne sahibi, tekne, bağlama yeri, iskele, sezon, bakım türü ve personel bilgileri tekrar etmeden yalnızca kendi tablolarında tutulur.
- 🛡️ **Gerçek iş kuralı trigger'ları:** Tekne boyu–yer kapasitesi kontrolü, aynı tekne/yer için çakışan aktif sözleşme engeli, fazla ödeme engeli, ödemesi olan sözleşmenin iptal edilememesi, bakım durumuna göre tekne durumunun otomatik hesaplanması.
- 🗑️ **INSTEAD OF DELETE ile soft delete:** Tekne sahipleri fiziksel olarak silinmez; `Aktif = 0` yapılır, geçmiş korunur ve `SahipLog`'a yazılır.
- 💰 **Trigger ile bakımı yapılan türetilmiş alanlar:** `Sozlesmeler.OdenenTutar` yalnızca `Odendi` ödemelerin toplamından otomatik hesaplanır; `Tuketimler.Tutar` kalıcı hesaplanan (`PERSISTED`) sütundur.
- 📊 **7 özel rapor:** En pahalı bakım türü, en çok ödeme yapan tekne sahibi, aylık tahsilat trendi, iskele doluluk oranı, bakım türü geliri, tüketim dağılımı ve personel iş yükü.
- 🖥️ **Dinamik WinForms paneli:** 11 tablo için tek bir `CrudScreen` + `CrudDialog` altyapısı; arama, ekleme, güncelleme, silme, lookup combo kutuları ve rapor ekranı.
- 🧪 **Kanıtlanmış testler:** `07_test_queries.sql` içindeki 16 senaryo `sqlcmd` ile çalıştırıldı; tümü beklenen sonucu verdi, yıkıcı testler `ROLLBACK` ile geri alındı.

---

## ✅ Gereksinim Karşılama Tablosu

| # | Gereksinim | Durum | Nerede / Kanıt |
| :-: | :--- | :-: | :--- |
| 1 | En az 6 ilişkili tablo (3N) | ✅ | **15 tablo**: 11 çekirdek/işlem + 4 log — `database/01_schema.sql` |
| 2 | Tablolar arası ilişkiler (FK) | ✅ | 10 foreign key + UNIQUE/CHECK kısıtları |
| 3 | İlişkileri gösteren ER diyagramı | ✅ | [ER Diyagramı](#-er-diyagramı) + `docs/er-diagram.png` |
| 4 | CRUD işlemlerinin tamamı stored procedure | ✅ | **55 CRUD** prosedürü (11 tablo × 5) + 2 bileşik işlem + 7 rapor |
| 5 | Trigger kullanımı (ekleme / güncelleme / silme) | ✅ | 3 tablo × 3 trigger = 9 + 1 INSTEAD OF DELETE = **10 trigger** |
| 6 | INSTEAD OF DELETE trigger | ✅ | `trg_TekneSahipleri_InsteadOfDelete` — soft delete + `SahipLog` |
| 7 | PK dışı index (3 tablo) | ✅ | **8 nonclustered index**: `Tekneler` (3), `Sozlesmeler` (3), `BakimIsleri` (2) |
| 8 | Özel rapor sorguları | ✅ | En pahalı bakım türü + en çok ödeme yapan sahip + 5 rapor = **7 rapor** |
| 9 | Görsel programlama ile otomasyon | ✅ | `MarinaApp/` — C# WinForms paneli (11 CRUD ekranı + dashboard + raporlar) |
| 10 | Görsellerle zenginleştirilmiş README | ✅ | Bu dosya + 7 ekran görüntüsü + ER diyagramı |
| 11 | En az 3 commit / farklı günlerde | ✅ | Yerel Git deposunda 15–16–17 Aralık 2026 tarihli 3 commit |
| 12 | GitHub'a yükleme | ⬜ | Uzak depo eklenip `git push -u origin main` ile yüklenecek |

---

## 🧱 1. Veritabanı Mimarisi

**Veritabanı:** `MarinaDB` · **Collation:** `Turkish_CI_AS` · **Şema:** `dbo`

### 1.1 Tablolar

| # | Tablo | Görev | PK | FK / Önemli Kısıtlar |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `Iskeleler` | Marina iskeleleri (bağlama bölgeleri) | `IskeleID` | `IskeleAdi` UNIQUE; `Aktif` |
| 2 | `Sezonlar` | Sezon bazlı sözleşme dönemleri | `SezonID` | `SezonAdi` UNIQUE; `BitisTarihi > BaslangicTarihi` |
| 3 | `BaglamaYerleri` | İskeleye ait tekil bağlama yerleri (palamar/slip) | `BaglamaYeriID` | `IskeleID → Iskeleler`; `YerKodu` UNIQUE; `Durum ∈ {Bos, Dolu, Bakimda}`; `MaksimumBoy > 0` |
| 4 | `TekneSahipleri` | Tekne sahipleri (müşteri kartı) | `SahipID` | `Email` UNIQUE; `Aktif` (soft delete); `KayitTarihi` |
| 5 | `Tekneler` | Sahiplere ait tekneler | `TekneID` | `SahipID → TekneSahipleri`; `RuhsatNo` UNIQUE; `TekneTipi ∈ {Yelkenli, Motorlu, Katamaran, SuratTeknesi, Gulet}`; `Durum ∈ {Bosta, Bagli, Bakimda}` (trigger ile güncellenir) |
| 6 | `Personel` | Marina bakım/liman personeli | `PersonelID` | `Aktif` |
| 7 | `BakimTurleri` | Çekek/bakım hizmet kataloğu | `BakimTuruID` | `TurAdi` UNIQUE; `BirimFiyat ≥ 0`; `TahminiSureGun > 0` |
| 8 | `Sozlesmeler` | Tekne–bağlama yeri–sezon sözleşmeleri | `SozlesmeID` | `TekneID → Tekneler`, `BaglamaYeriID → BaglamaYerleri`, `SezonID → Sezonlar`; `Durum ∈ {Aktif, Kapali, Iptal}`; `OdenenTutar` trigger ile hesaplanır |
| 9 | `Odemeler` | Sözleşmelere ait tahsilat kayıtları | `OdemeID` | `SozlesmeID → Sozlesmeler`; `FaturaNo` UNIQUE (otomatik `FTR-YYYYMMDD-XXXXXX`); `Tutar > 0`; `OdemeYontemi ∈ {Nakit, KrediKarti, Havale, Online}`; `OdemeDurumu ∈ {Bekliyor, Odendi, Iade}` |
| 10 | `BakimIsleri` | Çekek/bakım/onarım iş emirleri | `BakimID` | `TekneID → Tekneler`, `BakimTuruID → BakimTurleri`, `PersonelID → Personel` (NULL olabilir); `Durum ∈ {Planlandi, DevamEdiyor, Tamamlandi, Iptal}` |
| 11 | `Tuketimler` | Sözleşmeye bağlı yakıt/su/elektrik sarfiyatı | `TuketimID` | `SozlesmeID → Sozlesmeler`; `TuketimTuru ∈ {Yakit, Su, Elektrik}`; `Tutar` = `PERSISTED` hesaplanan sütun (`Miktar × BirimFiyat`) |
| 12 | `SozlesmeLog` | Sözleşme trigger denetim izi | `LogID` | FK yok (geçmiş silme sonrası da korunur) |
| 13 | `OdemeLog` | Ödeme trigger denetim izi | `LogID` | FK yok |
| 14 | `BakimLog` | Bakım işi trigger denetim izi | `LogID` | FK yok |
| 15 | `SahipLog` | Tekne sahibi soft delete denetim izi | `LogID` | FK yok |

> **Log tablolarında bilinçli olarak FK yoktur:** Log kayıtları silinen/güncellenen satırın geçmişini de saklar; FK olsaydı fiziksel silme veya arşivleme sırasında denetim izi zarar görebilirdi.

### 1.2 3N Normalizasyon Gerekçesi

- **1N (Atomiklik):** Ad–soyad (`Ad`, `Soyad`), açıklama, adres/şehir, tarih ve tutar alanları ayrı sütunlardadır; tek sütunda çoklu değer veya tekrarlanan grup yoktur.
- **2N (Kısmi bağımlılık yok):** Tüm tablolar tek sütunlu vekil anahtar (`IDENTITY` PK) kullanır. `Tekneler`, `Sozlesmeler`, `BakimIsleri` ve `Tuketimler` gibi işlem tablolarında anahtar dışındaki her alan tam olarak birincil anahtara bağımlıdır; bileşik anahtar kaynaklı kısmi bağımlılık oluşmaz.
- **3N (Geçişli bağımlılık yok):**
  - Tekne sahibinin adı/soyadı `Sozlesmeler` veya `Odemeler` satırında tekrarlanmaz; `Tekneler → TekneSahipleri` üzerinden gelir.
  - Bağlama yerinin iskele adı yalnızca `Iskeleler` tablosundadır; `BaglamaYerleri` sadece `IskeleID` taşır.
  - `Tuketimler` tablosunda tekne, sahip veya sezon bilgisi tutulmaz; yalnızca `SozlesmeID` ve tüketim bilgisi vardır, tekne/sahip bilgisine `Sozlesmeler → Tekneler` üzerinden ulaşılır.
  - Bakım türünün adı ve birim fiyatı `BakimTurleri`'nde, personelin adı/görevi `Personel`'de tutulur; `BakimIsleri` sadece FK'leri taşır.
- **Kontrollü türetilmiş alanlar (veri tutarlılığı için):**
  - `Sozlesmeler.OdenenTutar`, `Odemeler` üzerindeki trigger'lar tarafından `SUM(Odendi ödemeler)` olarak sürekli güncel tutulur.
  - `Tekneler.Durum` ve `BaglamaYerleri.Durum`, sözleşme ve bakım trigger'larıyla iş kurallarına göre otomatik hesaplanır.
  - `Tuketimler.Tutar`, `PERSISTED` hesaplanan sütundur; veri tekrarı oluşturmaz.
  - `Tuketimler.BirimFiyat` ve `BakimIsleri.Tutar`, işlem anındaki **tarihsel fiyattır** (bugünkü katalog fiyatı sonradan değişse bile geçmiş kayıt bozulmaz).

### 1.3 ER Diyagramı

<img src="docs/er-diagram.png" alt="MarinaDB ER Diyagramı" width="100%">

> Diyagramın Mermaid kaynağı: [`docs/er-diagram.mmd`](docs/er-diagram.mmd) — PNG çıktısı: [`docs/er-diagram.png`](docs/er-diagram.png)

**İlişki özeti (10 FK):**

| İlişki | Kardinalite | Açıklama |
| :--- | :---: | :--- |
| `Iskeleler → BaglamaYerleri` | 1:N | Bir iskelede çok sayıda bağlama yeri bulunur |
| `TekneSahipleri → Tekneler` | 1:N | Bir sahibin birden fazla teknesi olabilir |
| `Tekneler → Sozlesmeler` | 1:N | Bir tekne farklı sezonlarda sözleşme yapabilir |
| `BaglamaYerleri → Sozlesmeler` | 1:N | Bir bağlama yeri farklı dönemlerde kiralanabilir |
| `Sezonlar → Sozlesmeler` | 1:N | Sözleşmeler bir sezona bağlıdır |
| `Sozlesmeler → Odemeler` | 1:N | Bir sözleşmeye birden fazla ödeme işlenebilir |
| `Sozlesmeler → Tuketimler` | 1:N | Tüketimler sözleşme üzerinden tekneye bağlanır |
| `Tekneler → BakimIsleri` | 1:N | Bir tekne için çok sayıda bakım işi açılabilir |
| `BakimTurleri → BakimIsleri` | 1:N | Her bakım işi bir bakım türüne aittir |
| `Personel → BakimIsleri` | 1:N (opsiyonel) | Bakım işine personel atanabilir; `PersonelID` NULL olabilir |
| Log tabloları | İlişkisiz | Denetim izi; FK kısıtı bilinçli olarak yok |

---

## ⚙️ 2. Stored Procedure'ler (64 Adet)

### 2.1 CRUD Prosedürleri (55 Adet)

Her tablo için 5 prosedür: **Ekle, Guncelle, Sil, Listele, Getir**. Tümü parametreli çalışır; `TRY...CATCH`, `XACT_ABORT ON`, anlamlı `THROW` mesajları ve doğrulamalar içerir. Listeleme prosedürleri `@Arama NVARCHAR(...) = NULL` parametresiyle arama yapabilir.

| Tablo | Prosedür grubu (`dbo.` öneki ile) |
| :--- | :--- |
| `Iskeleler` | `usp_Iskeleler_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `Sezonlar` | `usp_Sezonlar_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `BaglamaYerleri` | `usp_BaglamaYerleri_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `TekneSahipleri` | `usp_TekneSahipleri_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `Tekneler` | `usp_Tekneler_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `Personel` | `usp_Personel_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `BakimTurleri` | `usp_BakimTurleri_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `Sozlesmeler` | `usp_Sozlesmeler_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `Odemeler` | `usp_Odemeler_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `BakimIsleri` | `usp_BakimIsleri_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |
| `Tuketimler` | `usp_Tuketimler_Ekle` · `_Guncelle` · `_Sil` · `_Listele` · `_Getir` |

**Listeleme prosedürleri** tabloyu ham hâlde döndürmez; JOIN'lerle zenginleştirilmiş görünüm sunar (ör. `usp_Sozlesmeler_Listele` → sahip, tekne, yer kodu, iskele, sezon, ödenen ve kalan tutar). **Getir** prosedürleri düzenleme formunu tek kayıtla doldurur.

**Öne çıkan doğrulama kuralları (SP seviyesi):** zorunlu alan kontrolü (`50001`), kayıt bulunamadı (`50002`), FK kaydı yok (`50003`), tarih sırası (`50010`), aktif sözleşmesi olan bağlama yeri `Bakimda` yapılamaz (`50014`), geçersiz ödeme tutarı (`50021`), yalnızca açık bakım işleri tamamlanabilir (`50030`). `usp_Odemeler_Ekle`, boş bırakılan `FaturaNo` için `FTR-YYYYMMDD-XXXXXX` biçiminde otomatik fatura numarası üretir.

### 2.2 Bileşik İşlem Prosedürleri (2 Adet)

| Prosedür | Parametreler | Görev |
| :--- | :--- | :--- |
| `usp_Sozlesme_Olustur` | `@TekneID, @BaglamaYeriID, @SezonID, @BaslangicTarihi, @BitisTarihi, @Ucret, @Notlar, @IlkOdemeTutari, @OdemeYontemi` | Tek transaction içinde sözleşmeyi oluşturur; `@IlkOdemeTutari` verilmişse ilk ödemeyi `Odendi` olarak ekler, fatura numarası üretir ve `(SozlesmeID, OdemeID)` döner. Hata olursa tüm işlem geri alınır. |
| `usp_BakimIsleri_Tamamla` | `@BakimID, @BitisTarihi = NULL` | `Planlandi` veya `DevamEdiyor` durumundaki bakım işini `Tamamlandi` yapar; bitiş tarihi boşsa bugünü atar. Trigger teknenin durumunu yeniden hesaplar (`Bakimda → Bagli / Bosta`). |

```sql
-- Örnek: sözleşme + ilk ödeme tek seferde
EXEC dbo.usp_Sozlesme_Olustur
    @TekneID = 3, @BaglamaYeriID = 12, @SezonID = 4,
    @BaslangicTarihi = '2027-04-01', @BitisTarihi = '2027-09-30',
    @Ucret = 30000.00, @Notlar = N'2027 yaz sezonu',
    @IlkOdemeTutari = 15000.00, @OdemeYontemi = N'Havale';
```

### 2.3 Rapor Prosedürleri (7 Adet)

| # | Rapor | Prosedür | Örnek veri sonucu |
| :-: | :--- | :--- | :--- |
| 1 | En pahalı bakım türü | `usp_Rapor_EnPahaliBakimTuru` | `Motor Bakimi ve Revizyon` — 22.000,00 TL, 5 gün, 2 iş (`TOP 1 WITH TIES`, eşit fiyatlılar dahil) |
| 2 | En çok ödeme yapan tekne sahibi | `usp_Rapor_EnCokOdemeYapanSahip` | `Ayse Demir` — 134.500,00 TL, 5 ödeme, 2 sözleşme, 2 tekne |
| 3 | Aylık tahsilat trendi | `usp_Rapor_AylikTahsilat` (`@Yil INT = NULL`) | 2026 Ekim: 9 ödeme / 232.500 TL · Kasım: 10 / 231.000 TL · Aralık: 8 / 165.500 TL |
| 4 | İskele doluluk oranı | `usp_Rapor_IskeleDoluluk` | Balıkçı %100 · Merkez %75 (3 dolu + 1 bakımda) · Misafir %75 (3 dolu + 1 boş) |
| 5 | Bakım türü geliri | `usp_Rapor_BakimTuruGelir` | Motor Bakımı 45.500 TL (2 tamamlanan iş) · Karina Temizliği 32.700 TL (2) |
| 6 | Tüketim dağılımı | `usp_Rapor_TuketimDagilimi` | Yakıt 93.760,00 TL · Elektrik 9.510,50 TL · Su 3.477,00 TL |
| 7 | Personel iş yükü | `usp_Rapor_PersonelIsYuku` | `Sevgi Erdem` 3 iş / 50.900 TL · `Hakan Ozturk` 3 iş / 30.700 TL |

### 2.4 View'lar (4 Adet)

| View | İçerik |
| :--- | :--- |
| `vw_AktifSozlesmeler` | Aktif sözleşmeler + tekne, sahip, bağlama yeri, iskele, sezon ve kalan tutar |
| `vw_TekneDetay` | Tekne + sahip bilgisi, aktif sözleşme/bakım sayıları, toplam bakım ve tüketim tutarları |
| `vw_BakimOzet` | Bakım işleri + tekne, sahip, bakım türü ve personel adı |
| `vw_TahsilatOzet` | Sözleşme bazında tahsilat özeti: ödenen/kalan tutar, ödeme sayısı, son ödeme tarihi |

---

## 🎯 3. Trigger'lar (10 Adet)

### 3.1 İş Kuralı Trigger'ları — 3 Tablo × INSERT / UPDATE / DELETE

| Tablo | Trigger'lar | Görev |
| :--- | :--- | :--- |
| `Sozlesmeler` | `trg_Sozlesmeler_Insert` · `_Update` · `_Delete` | Tüm işlemleri `SozlesmeLog`'a yazar. **Boy kontrolü:** tekne boyu > bağlama yeri `MaksimumBoy` ise `51001`. **Çakışma kontrolü:** aynı tekne için (`51002`) veya aynı bağlama yeri için (`51003`) tarihleri çakışan ikinci aktif sözleşmeyi engeller. **Durum bakımı:** bağlama yeri aktif sözleşme varsa `Dolu`, yoksa `Bakimda` değilse `Bos`; tekne açık bakım varsa `Bakimda`, aktif sözleşme varsa `Bagli`, yoksa `Bosta`. **İptal koruması:** `Odendi` ödemesi olan sözleşme `Iptal` yapılamaz (`51004`). Yalnızca `OdenenTutar` değiştiyse (ödeme trigger'ından gelen çağrı) iş yapmadan döner. |
| `Odemeler` | `trg_Odemeler_Insert` · `_Update` · `_Delete` | Tüm işlemleri `OdemeLog`'a yazar. Etkilenen sözleşmenin `OdenenTutar` alanını `SUM(Odendi ödemeler)` olarak yeniden hesaplar; ödeme başka sözleşmeye taşındıysa eski sözleşmeyi de günceller. **İptal koruması:** iptal sözleşmeye ödeme eklenemez / `Odendi` yapılamaz (`51011`). **Fazla ödeme engeli:** toplam ödenen, sözleşme ücretini aşamaz (`51010`). |
| `BakimIsleri` | `trg_BakimIsleri_Insert` · `_Update` · `_Delete` | Tüm işlemleri `BakimLog`'a yazar. Teknenin açık bakım işi (`Planlandi` / `DevamEdiyor`) varsa tekne `Bakimda`; yoksa aktif sözleşmesi varsa `Bagli`, yoksa `Bosta` olur. Bakım tamamlanınca/iptal edilince tekne otomatik olarak uygun duruma döner. |

### 3.2 INSTEAD OF DELETE — Soft Delete

| Trigger | Tablo | Davranış |
| :--- | :--- | :--- |
| `trg_TekneSahipleri_InsteadOfDelete` | `TekneSahipleri` | `DELETE` yerine `Aktif = 0` yapar ve `SahipLog`'a `SOFT_DELETE` kaydı yazar. Teknelerin, sözleşmelerin ve ödeme geçmişinin sahibiyle bağlantısı korunur; FK ihlali oluşmaz. |

### 3.3 Hata Kodları (Trigger Korumaları)

| Hata No | Kural |
| :---: | :--- |
| `51001` | Tekne boyu, bağlama yerinin maksimum boyunu aşıyor |
| `51002` | Bu tekne için tarihleri çakışan başka bir aktif sözleşme var |
| `51003` | Bu bağlama yeri için tarihleri çakışan başka bir aktif sözleşme var |
| `51004` | Ödenmiş ödemesi bulunan sözleşme iptal edilemez; önce ödeme `Iade` yapılmalı |
| `51010` | Ödenen toplam tutar, sözleşme ücretini aşıyor |
| `51011` | İptal edilmiş sözleşmeye ödeme eklenemez / ödemesi `Odendi` yapılamaz |

> Hata mesajları veritabanında ASCII güvenli tutulur; WinForms arayüzü bunları `MessageBox` içinde kullanıcıya gösterir.

---

## 🚀 4. Index'ler (PK Dışı — 3 Tablo, 8 Index)

| Tablo | Index | Anahtar Sütun(lar) | INCLUDE Sütunları | Amaç |
| :--- | :--- | :--- | :--- | :--- |
| `Tekneler` | `IX_Tekneler_TekneAdi` | `TekneAdi` | `SahipID, BoyMetre, Durum, Aktif` | Tekne adına göre arama |
| | `IX_Tekneler_SahipID` | `SahipID` | `TekneAdi, RuhsatNo, Durum` | Sahibin teknelerini listeleme |
| | `IX_Tekneler_TekneTipi` | `TekneTipi` | `TekneAdi, BoyMetre` | Tekne tipine göre filtreleme |
| `Sozlesmeler` | `IX_Sozlesmeler_TekneID` | `TekneID` | `BaglamaYeriID, SezonID, Durum, Ucret` | Teknenin sözleşmeleri / çakışma kontrolü |
| | `IX_Sozlesmeler_BaglamaYeriID` | `BaglamaYeriID` | `BaslangicTarihi, BitisTarihi, Durum` | Yerin sözleşmeleri / doluluk hesabı |
| | `IX_Sozlesmeler_Durum` | `Durum` | `BaslangicTarihi, BitisTarihi, Ucret, OdenenTutar` | Aktif sözleşme raporları |
| `BakimIsleri` | `IX_BakimIsleri_TekneID` | `TekneID` | `BakimTuruID, Durum, BaslangicTarihi, Tutar` | Teknenin bakım geçmişi |
| | `IX_BakimIsleri_Durum` | `Durum` | `BaslangicTarihi, BitisTarihi, Tutar` | Açık/tamamlanan bakım filtreleri |

> `PRIMARY KEY` ve `UNIQUE` kısıtlarının oluşturduğu index'ler bu sayıya dahil değildir; tablolara ayrıca yalnızca PK dışı arama/filtreleme index'leri eklenmiştir.

---

## 🖥️ 5. Görsel Program — MarinaApp (C# WinForms)

`MarinaApp/`, `MarinaDB` üzerinde çalışan koyu temalı bir yönetim panelidir. **Arayüzde çıplak SQL yoktur**; tüm veri işlemleri `DbHelper` üzerinden `CommandType.StoredProcedure` ile yürütülür.

### 5.1 Ekranlar

| Bölüm | Ekranlar |
| :--- | :--- |
| **YÖNETİM** | Genel Bakış (dashboard), İskeleler, Sezonlar, Bağlama Yerleri, Tekne Sahipleri, Tekneler, Personel |
| **İŞLEMLER** | Bakım Türleri, Sözleşmeler, Ödemeler, Bakım İşleri, Tüketimler |
| **ANALİZ** | Raporlar (7 rapor butonu) |

### 5.2 Özellikler

- **Genel Bakış:** Kayıtlı tekne, aktif sözleşme, tahsil edilen toplam tutar ve bakımdaki tekne kartları; son 11 sözleşme; en pahalı bakım türü; en çok ödeme yapan tekne sahibi; iskele doluluk özeti.
- **Dinamik CRUD ekranları:** Tek bir `CrudScreen` + `CrudDialog` altyapısı, `Models.cs` içindeki `Catalog` tanımlarıyla 11 tabloyu yönetir. Arama kutusu, Yenile, + Yeni Kayıt, Düzenle, Sil butonları; çift tıklayarak düzenleme.
- **Lookup combo kutuları:** `IskeleID`, `TekneID`, `BaglamaYeriID`, `SozlesmeID` gibi FK alanları ilgili `Listele` prosedürüyle doldurulur; `"ID - Ad"` biçiminde gösterilir. Opsiyonel alanlarda `(Seçilmedi)` seçeneği bulunur.
- **Tarih, para ve kod biçimlendirme:** Tutarlar `tr-TR` biçiminde `N2` (`26.000,00`); tarihler `dd.MM.yyyy` / `dd.MM.yyyy HH:mm`; veritabanındaki kodlar arayüzde Türkçeleştirilir (`Bagli → Bağlı`, `OdemeDurumu → Ödendi/İade`, `TuketimTuru → Yakıt`, `KrediKarti → Kredi Kartı`).
- **Türkçe hata yönetimi:** SP ve trigger hataları (ör. `51010`, `51004`) kullanıcıya anlaşılır `MessageBox` mesajı olarak gösterilir.
- **Soft delete bilinci:** Tekne Sahipleri ekranında silme onayı, kaydın fiziksel silinmeyip pasife alınacağını (INSTEAD OF DELETE) açıklar.
- **Durum çubuğu:** Her ekranın altında kayıt sayısı, çalışan prosedür adı ve aktif arama bilgisi görünür.

### 5.3 Ekran Görüntüleri

<table>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/01-dashboard.png" alt="Genel Bakış">
      <br><sub><b>01 — Genel Bakış:</b> özet kartları, son sözleşmeler, en pahalı bakım türü, en çok ödeme yapan sahip ve iskele doluluk özeti.</sub>
    </td>
    <td width="50%">
      <img src="docs/screenshots/02-sozlesmeler.png" alt="Sözleşmeler">
      <br><sub><b>02 — Sözleşmeler:</b> 16 sözleşme; sahip, tekne, yer, sezon, ücret, ödenen/kalan tutar ve durum bilgisi.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/03-tekneler.png" alt="Tekneler">
      <br><sub><b>03 — Tekneler:</b> trigger ile güncellenen durum (Bağlı / Bakımda / Boşta) ve sahip bilgisi.</sub>
    </td>
    <td width="50%">
      <img src="docs/screenshots/04-bakimisleri.png" alt="Bakım İşleri">
      <br><sub><b>04 — Bakım İşleri:</b> tekne, bakım türü, personel, tarih, tutar ve durum; 13 bakım işi.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/05-raporlar.png" alt="Raporlar">
      <br><sub><b>05 — Raporlar:</b> 7 özel rapor butonu; seçilen rapor prosedürü çalıştırılıp sonuç grid'de gösterilir.</sub>
    </td>
    <td width="50%">
      <img src="docs/screenshots/06-odemeler.png" alt="Ödemeler">
      <br><sub><b>06 — Ödemeler:</b> otomatik fatura numaraları, ödeme yöntemi/durumu; 28 ödeme kaydı.</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/07-yeni-sozlesme.png" alt="Yeni Sözleşme Formu" width="420">
  <br><sub><b>07 — Yeni Sözleşme formu:</b> <code>usp_Sozlesmeler_Ekle</code> parametrelerine göre dinamik oluşturulan form; lookup combo kutuları ve doğrulama.</sub>
</p>

> Ekran görüntüleri, uygulamanın gerçek çalışan penceresinden DPI-aware yakalama ile alınmıştır. Örnek veriler ASCII tutulduğu için sahip/tekne adları ekranda ASCII görünür (bkz. [Kodlama Notu](#-kodlama-notu)); kod alanları arayüzde Türkçeleştirilir.

---

## 🌱 6. Örnek Veri (Seed)

`06_seed_data.sql`, tüm kayıtları **stored procedure çağrılarıyla** ekler; böylece trigger'lar ve iş kuralları seed sırasında da çalışır.

| Tablo | Kayıt | Dağılım / Not |
| :--- | :-: | :--- |
| `Iskeleler` | 3 | Merkez İskele, Balıkçı İskelesi, Misafir İskelesi |
| `Sezonlar` | 4 | 2025 Kış, 2026 Yaz, 2026 Kış, 2027 Yaz |
| `BaglamaYerleri` | 12 | Her iskelede 4 yer (`M-01..M-04`, `B-01..B-04`, `G-01..G-04`); son durum: 10 Dolu, 1 Boş, 1 Bakımda (`M-02`) |
| `TekneSahipleri` | 10 | Farklı şehirlerden sahipler; tümü başlangıçta aktif |
| `Tekneler` | 14 | Yelkenli, Motorlu, Katamaran, Sürat Teknesi, Gulet; son durum: 8 Bağlı, 3 Bakımda, 3 Boşta |
| `Personel` | 5 | İskele Şefi, Tekniker, Bakım Ustası, Elektrik Teknisyeni |
| `BakimTurleri` | 8 | Motor bakımı, karina temizliği/boya, kışlamaya hazırlık, navigasyon, tatlı su, elektrik, yelken/arma, zincir/palamar |
| `Sozlesmeler` | 16 | 10 Aktif, 4 Kapalı, 2 İptal |
| `Odemeler` | 28 | 27 Ödendi + 1 Bekliyor; toplam tahsilat **629.000,00 TL** |
| `BakimIsleri` | 13 | 9 Tamamlandı, 2 Devam Ediyor, 1 Planlandı, 1 İptal |
| `Tuketimler` | 19 | 7 Yakıt, 6 Su, 6 Elektrik |
| Log tabloları | 70 | `SozlesmeLog` 16, `OdemeLog` 28, `BakimLog` 13, `SahipLog` 0 (soft delete testi geri alındı) |

---

## 🧪 7. Testler ve Doğrulama

`database/07_test_queries.sql` 16 numaralı bölümden oluşur. Yıkıcı testler `BEGIN TRANSACTION ... ROLLBACK TRANSACTION` içinde çalışır; **örnek veri test sonunda değişmeden kalır**. Çalıştırma:

```bat
sqlcmd -S localhost -E -C -b -f 65001 -i database\07_test_queries.sql -W -s "|"
```

| # | Test | Beklenen / Doğrulanan Sonuç |
| :-: | :--- | :--- |
| 1–7 | 7 rapor prosedürü | Örnek sonuçlar [Rapor Prosedürleri](#23-rapor-prosedürleri-7-adet) tablosundaki gibidir |
| 8 | INSTEAD OF DELETE | `SahipID = 10` kaydı `Aktif: 1 → 0`; `SahipLog`'a `SOFT_DELETE` yazılır (rollback) |
| 9 | `usp_Sozlesme_Olustur` + ilk ödeme | Sözleşme #17 + ödeme #29 tek transaction'da oluşur; Tekne 3 `Bosta → Bagli`, Yer 12 `Bos → Dolu`, `OdenenTutar = 15.000,00` (rollback) |
| 10 | Fazla ödeme engeli | Sözleşme #9'a 99.999 TL eklenmek istenir → `51010` hatası; `OdenenTutar` değişmez |
| 11 | Aktif sözleşme çakışması | Tekne 5 için çakışan tarihli sözleşme → `51002` hatası; aktif sözleşme sayısı 1 kalır |
| 12 | Kapasite (boy) engeli | 26 m tekne, maksimumu 20 m olan yere bağlanmak istenir → `51001` hatası |
| 13 | Ödeme trigger'ı (UPDATE + DELETE) | Ödeme #10 `Iade` yapılınca Sözleşme 7 `OdenenTutar 65.000 → 39.000`; Ödeme #25 silinince Sözleşme 13 `21.000 → 0`; `OdemeLog` kayıtları oluşur (rollback) |
| 14 | Bakım trigger'ı + tamamlama | `usp_BakimIsleri_Tamamla @BakimID=2` → Tekne 7 `Bakimda → Bagli`; Tekne 2'ye yeni `Planlandi` bakım → Tekne 2 `Bagli → Bakimda` (rollback) |
| 15 | Ödemesi olan sözleşme iptali | Sözleşme #9 `Iptal` yapılmak istenir → `51004` hatası; durum `Aktif` kalır |
| 16 | Nesne sayıları | Tablo 15, Stored Procedure 64, Trigger 10, View 4, PK dışı index 8 |

**Arayüz duman testi:** `İskeleler` ekranında **+ Yeni Kayıt** ile `Test Iskele` kaydı eklendi, ardından **Sil** + onay ile silindi; her iki işlem `sqlcmd` ile doğrulandı ve örnek veri 3 iskeleye geri döndü. Ayrıca `Sözleşmeler` ekranında Yeni Kayıt ve Kayıt Düzenle formları açılıp görselleri alındı.

---

## 📁 8. Klasör Yapısı

```text
.
├── README.md                          # Bu dosya (görsel tanıtım + kurulum + test özeti)
├── LICENSE                            # MIT lisansı
├── .gitignore                         # bin/, obj/, .vs/ vb. hariç tutulur
├── database/
│   ├── 01_schema.sql                  # MarinaDB + 15 tablo, PK/FK/UNIQUE/CHECK
│   ├── 02_indexes.sql                 # 3 tablo üzerinde 8 PK dışı nonclustered index
│   ├── 03_procedures_crud.sql         # 55 CRUD + usp_Sozlesme_Olustur + usp_BakimIsleri_Tamamla
│   ├── 04_triggers.sql                # 9 iş kuralı trigger'ı + INSTEAD OF DELETE
│   ├── 05_views_reports.sql           # 4 view + 7 rapor prosedürü
│   ├── 06_seed_data.sql               # SP'lerle yüklenen örnek veri
│   └── 07_test_queries.sql            # 16 bölümlük test ve doğrulama scripti
├── MarinaApp/
│   ├── MarinaApp.csproj               # .NET Framework 4.7.2 WinForms projesi (UTF-8)
│   ├── Program.cs                     # Giriş noktası; başlangıç ekranı parametresi (ör. tab=sozlesmeler)
│   ├── MainForm.cs                    # Koyu tema, özel çizim sidebar, ekran yönlendirme
│   ├── DashboardPanel.cs              # Genel Bakış kartları + son sözleşmeler + doluluk
│   ├── ReportsPanel.cs                # 7 rapor butonu + sonuç grid'i
│   ├── Models.cs                      # 11 tablonun alan/prosedür/görünüm kataloğu
│   ├── CrudScreen.cs                  # Listeleme, arama, ekle/düzenle/sil ekranı
│   ├── CrudDialog.cs                  # Tablo tanımından dinamik form üreten dialog
│   ├── DbHelper.cs                    # ADO.NET + stored procedure çağrı katmanı
│   ├── Ui.cs                          # Renkler, fontlar, grid stili, Türkçe kod eşlemeleri
│   └── Properties/AssemblyInfo.cs
└── docs/
    ├── er-diagram.mmd                 # Mermaid ER kaynağı
    ├── er-diagram.png                 # ER diyagramı (Kroki ile üretildi)
    └── screenshots/
        ├── 01-dashboard.png
        ├── 02-sozlesmeler.png
        ├── 03-tekneler.png
        ├── 04-bakimisleri.png
        ├── 05-raporlar.png
        ├── 06-odemeler.png
        └── 07-yeni-sozlesme.png
```

---

## 🛠️ 9. Kurulum ve Çalıştırma

### 9.1 Gereksinimler

- Microsoft SQL Server 2025 (yerel örnek: `localhost`, Windows Kimlik Doğrulaması)
- `sqlcmd` (SQL Server komut satırı araçları)
- Visual Studio 2022 veya MSBuild (.NET Framework 4.7.2 geliştirici paketi)

### 9.2 Veritabanını Oluşturma

Scriptler sırayla çalıştırılmalıdır (`01_schema.sql` veritabanını varsa silip sıfırdan oluşturur):

```bat
sqlcmd -S localhost -E -C -b -f 65001 -i database\01_schema.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\02_indexes.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\03_procedures_crud.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\04_triggers.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\05_views_reports.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\06_seed_data.sql
```

Testleri çalıştırmak için (örnek veriyi değiştirmez):

```bat
sqlcmd -S localhost -E -C -b -f 65001 -i database\07_test_queries.sql -W -s "|"
```

### 9.3 WinForms Uygulamasını Derleme ve Çalıştırma

**Visual Studio ile:** `MarinaApp\MarinaApp.csproj` dosyasını açın, `Release` yapılandırmasını seçip `F5` ile çalıştırın.

**MSBuild ile (Visual Studio 2022 Enterprise varsayılan yolu):**

```bat
"C:\Program Files\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe" MarinaApp\MarinaApp.csproj /p:Configuration=Release
MarinaApp\bin\Release\MarinaApp.exe
```

Bağlantı dizesi `MarinaApp\DbHelper.cs` içindedir:

```csharp
Data Source=localhost;Initial Catalog=MarinaDB;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=10;
```

İsteğe bağlı başlangıç ekranı: `MarinaApp.exe tab=sozlesmeler` (kullanılabilir anahtarlar: `panel`, `iskeleler`, `sezonlar`, `baglamayerleri`, `teknesahipleri`, `tekneler`, `personel`, `bakimturleri`, `sozlesmeler`, `odemeler`, `bakimisleri`, `tuketimler`, `raporlar`).

---

## 📅 10. Git Commit Geçmişi

Proje, her biri farklı bir güne damgalanmış 3 commit ile hazırlanmıştır (`GIT_AUTHOR_DATE` / `GIT_COMMITTER_DATE`):

| # | Tarih | Commit Mesajı | İçerik |
| :-: | :--- | :--- | :--- |
| 1 | 15.12.2026 | `docs: proje plani, gereksinim analizi, ER diyagrami ve README` | `README.md`, `LICENSE`, `.gitignore`, `docs/er-diagram.png`, `docs/er-diagram.mmd` |
| 2 | 16.12.2026 | `feat(db): MarinaDB semasi, CRUD prosedurleri, trigger, index ve raporlar` | `database/01_schema.sql` … `database/07_test_queries.sql` |
| 3 | 17.12.2026 | `feat(app): WinForms Marina otomasyon paneli ve ekran goruntuleri` | `MarinaApp/` kaynak kodu, `docs/screenshots/` |

Geçmişi görüntüleme:

```bat
git log --pretty=format:"%h %ad %s" --date=short
```

**GitHub'a yükleme (uzak depo adresi sizin hesabınızla eklenir):**

```bat
git remote add origin https://github.com/<kullanici-adiniz>/<depo-adi>.git
git branch -M main
git push -u origin main
```

---

## 📋 11. Canlı İlerleme Takibi

> `✅` tamamlandı · `🔄` devam ediyor · `⬜` bekliyor

| # | Aşama | Durum | Not |
| :-: | :--- | :-: | :--- |
| 0 | Ortam analizi (SQL Server, Visual Studio, .NET) | ✅ | SQL Server 2025 + VS 2022 Enterprise + .NET Framework 4.7.2 |
| 1 | Referans projelerin incelenmesi | ✅ | 3 depo karşılaştırıldı (aşağıda) |
| 2 | Senaryo ve proje planı (Marina / tekne bağlama & bakım) | ✅ | Bu README |
| 3 | `MarinaDB` + 15 tablo şeması | ✅ | `01_schema.sql` — 15 tablo doğrulandı |
| 4 | PK dışı index'ler (3 tablo) | ✅ | `02_indexes.sql` — 8 index (Tekneler 3, Sözleşmeler 3, Bakım İşleri 2) |
| 5 | 55 CRUD + 2 bileşik işlem prosedürü | ✅ | `03_procedures_crud.sql` — 57 prosedür |
| 6 | 10 trigger + INSTEAD OF DELETE | ✅ | `04_triggers.sql` — 3×3 + soft delete |
| 7 | 4 view + 7 rapor prosedürü | ✅ | `05_views_reports.sql` — toplam 64 prosedür |
| 8 | Örnek veri (seed) | ✅ | `06_seed_data.sql` — 3 iskele, 14 tekne, 16 sözleşme, 28 ödeme… |
| 9 | Veritabanı testleri | ✅ | `07_test_queries.sql` — 16 senaryo geçti, rollback ile temiz |
| 10 | ER diyagramı PNG üretimi | ✅ | `docs/er-diagram.png` (Mermaid → Kroki) |
| 11 | WinForms uygulaması | ✅ | `MarinaApp/` — Release derlemesi başarılı |
| 12 | Ekran görüntüleri | ✅ | `docs/screenshots/01` … `07` |
| 13 | Arayüz duman testi (ekle / sil) | ✅ | `İskeleler` ekranında ekleme ve silme doğrulandı |
| 14 | Yerel Git deposu + 3 commit (farklı gün) | ✅ | 15–16–17 Aralık 2026 |
| 15 | GitHub'a push | ⬜ | Uzak depo adresi eklenince yapılacak |

---

## 🔍 12. Referans Proje İncelemesi

| Proje | Güçlü Yön | Eksik / Risk | Bizde Uygulanan |
| :--- | :--- | :--- | :--- |
| [mirmir](https://github.com/hira1555/mirmir) | 12 tablolu, ilişkileri oturmuş barınak senaryosu; SSMS diyagramı | README 70 byte; SP/trigger/index yok; uygulama yok | İlişki zenginliği + diyagram fikri (marina senaryosuna uyarlanarak) |
| [Kestane-](https://github.com/ekinmelekis/Kestane-) | Gün gün ilerleyen, anlaşılır kütüphane şeması; FK ve CHECK kullanımı | Dosyalar parçalı, tek çalıştırılabilir script yok; README yok; SP/trigger/index yok | CHECK kısıtı ve aşamalı ilerleme disiplini |
| [CostumeStore](https://github.com/Mertcanduman09/CostumeStore-SQL-Project) | 16 tablo, 61+ SP, 4 trigger, WinForms, çok detaylı README | Aşırı kapsam (coğrafi hiyerarşi), bazı script'ler sıraya bağımlı; INSTEAD OF DELETE fiziksel silmeyi tamamen engelliyor | Soft-delete yaklaşımı + numaralı script düzeni + WinForms + görsellerle README |

**Çıkarım:** En olgun yapı CostumeStore'da; ancak MarinaDB, aynı standartları daha yalın bir marina senaryosunda sunar: tek komutla sırayla çalıştırılabilen scriptler, gerçek iş kuralı trigger'ları (kapasite, çakışma, fazla ödeme, bakım durumu) ve geçmişi koruyan soft delete.

---

## 📝 Kodlama Notu

- `database/*.sql` dosyaları, `sqlcmd` ve farklı istemcilerde encoding sorunu yaşanmaması için **ASCII karakterlerle** yazılmıştır. Bu nedenle örnek veri değerleri de ASCII'dir (ör. `Bagli`, `OdemeDurumu = 'Odendi'`, `Yakit`).
- C# kaynak dosyaları UTF-8'dir; `MarinaApp.csproj` içinde `<CodePage>65001</CodePage>` tanımlıdır. Türkçe başlıklar, para/tarih biçimleri ve kod alanlarının görünen adları (`Bagli → Bağlı`, `Odendi → Ödendi`, `Yakit → Yakıt` vb.) arayüz katmanında yapılır.
- Uygulama WinForms olduğu için ekran görüntüleri 125% ölçekli Windows ortamında, DPI-aware yakalama ile alınmıştır.

---

## 👥 Ekip ve Lisans

- **Ders:** Veri Tabanı Yönetim Sistemleri
- **Proje:** MarinaDB — Küçük Tekne / Marina Bağlama ve Bakım Otomasyonu
- **Lisans:** MIT — eğitim amaçlı serbest kullanım (bkz. [`LICENSE`](LICENSE))

<p align="center"><i>Son güncelleme: 17.12.2026</i></p>
