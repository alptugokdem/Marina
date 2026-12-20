# MarinaDB - Tekne Bağlama ve Bakım Otomasyonu

MarinaDB, kıyı kasabalarında veya marinalarda teknelerin bağlama yerlerini, sezonluk sözleşmelerini, ödemelerini, yakıt/su/elektrik tüketimlerini ve bakım işlerini takip etmek için hazırlanmış bir otomasyondur. Veri Tabanı Yönetim Sistemleri dersi final projesi olarak SQL Server ve C# (WinForms) ile geliştirilmiştir.

## Proje Hakkında

Sistemde iskeleler ve bu iskelelere bağlı bağlama yerleri bulunur. Tekne sahipleri, ellerindeki tekneler için sezon bazlı sözleşme yapar. Sözleşmelere ödemeler işlenir; tekne bağlı olduğu süre boyunca yakıt, su ve elektrik tüketimleri girilir. Çekek ve bakım işleri de bakım türü ve personel bilgisiyle birlikte takip edilir.

Veritabanında 11 çalışma tablosu ve 4 log tablosu olmak üzere toplam 15 tablo vardır. Ekleme, güncelleme, silme ve listeleme işlemlerinin tamamı stored procedure'ler ile yapılır. Tablolar 3N kurallarına uygun tasarlanmıştır.

## Özellikler

1. İskele, bağlama yeri, sezon, tekne sahibi, tekne ve personel kayıtlarının yönetimi.
2. Sezonluk sözleşme oluşturma; istenirse ilk ödeme aynı anda tek transaction içinde eklenir.
3. Sözleşmelere ödeme ekleme, güncelleme, silme ve iade işlemleri. Fatura numarası boş bırakılırsa `FTR-YYYYMMDD-XXXXXX` biçiminde otomatik üretilir.
4. Sözleşmeye bağlı yakıt, su ve elektrik tüketimi kaydı. Tutar, miktar ile birim fiyatın çarpımı olarak veritabanında hesaplanır.
5. Bakım türleri, bakım işleri ve personel görevlendirmesi. Açık bakım işi olan tekne otomatik olarak "Bakimda" durumuna geçer. Bakım İşleri ekranındaki "Bakımı Tamamla" butonu ile iş, bitiş tarihi seçilerek Tamamlandı yapılır.
6. Tekne sahibi silinmek istendiğinde kayıt fiziksel olarak silinmez, `Aktif = 0` yapılır ve log tablosuna yazılır (INSTEAD OF DELETE).
7. Teknelerin ve bağlama yerlerinin durumları sözleşme ve bakım hareketlerine göre trigger'larla güncellenir. Tamamlanan bakım işlerinde bitiş tarihi zorunludur.
8. Özel raporlarla en pahalı bakım türü, en çok ödeme yapan tekne sahibi, aylık tahsilat, iskele doluluk oranı gibi sorgular alınabilir. Rapor ekranındaki "Dışa Aktar (CSV)" butonu ile açık rapor, noktalı virgülle ayrılmış CSV dosyası olarak kaydedilir.
9. C# WinForms arayüzü ile tüm tablolar için listeleme, arama, ekleme, güncelleme ve silme ekranları ve rapor ekranı.

## Tablolar

| Tablo | Açıklama |
|---|---|
| Iskeleler | Marina iskeleleri |
| Sezonlar | Sözleşmelerin bağlı olduğu sezonlar |
| BaglamaYerleri | İskelelere ait bağlama yerleri (palamar/slip) |
| TekneSahipleri | Tekne sahipleri |
| Tekneler | Tekne sahiplerine ait tekneler |
| Personel | Marina personeli |
| BakimTurleri | Bakım hizmetleri ve birim fiyatları |
| Sozlesmeler | Tekne, bağlama yeri ve sezon sözleşmeleri |
| Odemeler | Sözleşmelere ait ödeme kayıtları |
| BakimIsleri | Çekek, bakım ve onarım işleri |
| Tuketimler | Sözleşmeye bağlı yakıt, su ve elektrik tüketimleri |
| SozlesmeLog | Sözleşme trigger'larının yazdığı log kayıtları |
| OdemeLog | Ödeme trigger'larının yazdığı log kayıtları |
| BakimLog | Bakım trigger'larının yazdığı log kayıtları |
| SahipLog | Tekne sahibi silme (soft delete) kayıtları |

Log tablolarında bilerek foreign key yoktur; silinen veya pasife alınan kayıtların geçmişi de saklanmak istenir.

## İlişkiler

- Bir iskelede birden fazla bağlama yeri olabilir. (Iskeleler 1 - N BaglamaYerleri)
- Bir tekne sahibinin birden fazla teknesi olabilir. (TekneSahipleri 1 - N Tekneler)
- Bir teknenin farklı sezonlarda birden fazla sözleşmesi olabilir. (Tekneler 1 - N Sozlesmeler)
- Bir bağlama yeri farklı dönemlerde birden fazla sözleşmede kullanılabilir. (BaglamaYerleri 1 - N Sozlesmeler)
- Bir sezona ait birden fazla sözleşme olabilir. (Sezonlar 1 - N Sozlesmeler)
- Bir sözleşmeye birden fazla ödeme yapılabilir. (Sozlesmeler 1 - N Odemeler)
- Bir sözleşmeye ait birden fazla tüketim kaydı olabilir. (Sozlesmeler 1 - N Tuketimler)
- Bir tekne için birden fazla bakım işi açılabilir. (Tekneler 1 - N BakimIsleri)
- Bir bakım türünde birden fazla bakım işi olabilir. (BakimTurleri 1 - N BakimIsleri)
- Bir personel birden fazla bakım işinde görev alabilir. (Personel 1 - N BakimIsleri, personel alanı boş bırakılabilir)

## ER Diyagramı

![ER Diyagramı](docs/er-diagram.png)

## Kullanılan Teknolojiler

- Microsoft SQL Server 2025
- SQL Server Management Studio (SSMS)
- C# (.NET Framework 4.7.2, WinForms)
- Visual Studio 2022

## Stored Procedure'ler (CRUD)

Her tablo için ekle, güncelle, sil, listele ve getir prosedürleri vardır. Listeleme prosedürleri `@Arama` parametresiyle arama yapabilir; getir prosedürleri düzenleme formunu doldurmak için tek kayıt döndürür.

| Tablo | Listele | Ekle | Güncelle | Sil |
|---|---|---|---|---|
| Iskeleler | usp_Iskeleler_Listele | usp_Iskeleler_Ekle | usp_Iskeleler_Guncelle | usp_Iskeleler_Sil |
| Sezonlar | usp_Sezonlar_Listele | usp_Sezonlar_Ekle | usp_Sezonlar_Guncelle | usp_Sezonlar_Sil |
| BaglamaYerleri | usp_BaglamaYerleri_Listele | usp_BaglamaYerleri_Ekle | usp_BaglamaYerleri_Guncelle | usp_BaglamaYerleri_Sil |
| TekneSahipleri | usp_TekneSahipleri_Listele | usp_TekneSahipleri_Ekle | usp_TekneSahipleri_Guncelle | usp_TekneSahipleri_Sil |
| Tekneler | usp_Tekneler_Listele | usp_Tekneler_Ekle | usp_Tekneler_Guncelle | usp_Tekneler_Sil |
| Personel | usp_Personel_Listele | usp_Personel_Ekle | usp_Personel_Guncelle | usp_Personel_Sil |
| BakimTurleri | usp_BakimTurleri_Listele | usp_BakimTurleri_Ekle | usp_BakimTurleri_Guncelle | usp_BakimTurleri_Sil |
| Sozlesmeler | usp_Sozlesmeler_Listele | usp_Sozlesmeler_Ekle | usp_Sozlesmeler_Guncelle | usp_Sozlesmeler_Sil |
| Odemeler | usp_Odemeler_Listele | usp_Odemeler_Ekle | usp_Odemeler_Guncelle | usp_Odemeler_Sil |
| BakimIsleri | usp_BakimIsleri_Listele | usp_BakimIsleri_Ekle | usp_BakimIsleri_Guncelle | usp_BakimIsleri_Sil |
| Tuketimler | usp_Tuketimler_Listele | usp_Tuketimler_Ekle | usp_Tuketimler_Guncelle | usp_Tuketimler_Sil |

Bunlara ek olarak her tablo için birer `usp_<Tablo>_Getir` prosedürü ve iki işlem prosedürü vardır:

| Procedure | Açıklama |
|---|---|
| usp_Sozlesme_Olustur | Sözleşmeyi ve isteğe bağlı ilk ödemeyi tek transaction içinde oluşturur |
| usp_BakimIsleri_Tamamla | Planlandı veya DevamEdiyor durumundaki bakım işini Tamamlandı yapar |

## Trigger'lar

- `trg_Sozlesmeler_Insert`, `trg_Sozlesmeler_Update`, `trg_Sozlesmeler_Delete`: Sözleşme hareketlerini SozlesmeLog tablosuna yazar. Tekne boyu bağlama yerinin maksimum boyunu aşamaz (51001). Aynı tekne için (51002) veya aynı bağlama yeri için (51003) tarihleri çakışan ikinci bir aktif sözleşme açılamaz. Ödemesi yapılmış sözleşme iptal edilemez (51004). Sözleşme ücreti ödenen tutarın altına düşürülemez (51010). Bağlama yeri ve tekne durumlarını aktif sözleşmeye göre günceller.
- `trg_Odemeler_Insert`, `trg_Odemeler_Update`, `trg_Odemeler_Delete`: Ödeme hareketlerini OdemeLog tablosuna yazar. Sözleşmenin ödenen tutarını, durumu "Odendi" olan ödemelerin toplamından yeniden hesaplar. Ödenen toplam sözleşme ücretini aşamaz (51010). İptal edilmiş sözleşmeye ödeme eklenemez, ödeme taşınamaz veya ödeme "Odendi" yapılamaz (51011).
- `trg_BakimIsleri_Insert`, `trg_BakimIsleri_Update`, `trg_BakimIsleri_Delete`: Bakım hareketlerini BakimLog tablosuna yazar. Açık bakım işi varsa tekneyi "Bakimda", yoksa aktif sözleşmesi varsa "Bagli", o da yoksa "Bosta" durumuna alır.
- `trg_TekneSahipleri_InsteadOfDelete`: Tekne sahibi silinmek istendiğinde satırı silmez, `Aktif = 0` yapar ve SahipLog tablosuna SOFT_DELETE kaydı yazar.

## Index'ler

PK dışında 3 tablo üzerinde toplam 8 nonclustered index vardır:

- Tekneler: `IX_Tekneler_TekneAdi`, `IX_Tekneler_SahipID`, `IX_Tekneler_TekneTipi`
- Sozlesmeler: `IX_Sozlesmeler_TekneID`, `IX_Sozlesmeler_BaglamaYeriID`, `IX_Sozlesmeler_Durum`
- BakimIsleri: `IX_BakimIsleri_TekneID`, `IX_BakimIsleri_Durum`

## View'lar

- `vw_AktifSozlesmeler`: Aktif sözleşmeler, tekne, sahip, bağlama yeri, iskele, sezon ve kalan tutar bilgisiyle birlikte.
- `vw_TekneDetay`: Tekne ve sahip bilgisi, aktif sözleşme ve bakım sayıları, toplam bakım ve tüketim tutarları.
- `vw_BakimOzet`: Bakım işleri; tekne, sahip, bakım türü ve personel adlarıyla birlikte.
- `vw_TahsilatOzet`: Sözleşme bazında ödenen/kalan tutar, ödeme sayısı ve son ödeme tarihi.

## Özel Sorgular (Raporlar)

| Procedure | Açıklama |
|---|---|
| usp_Rapor_EnPahaliBakimTuru | En pahalı bakım türünü getirir (eşit fiyatlılar dahil) |
| usp_Rapor_EnCokOdemeYapanSahip | En çok ödeme yapan tekne sahibini getirir |
| usp_Rapor_AylikTahsilat | Aylara göre tahsilat toplamını getirir, yıl parametresi opsiyoneldir |
| usp_Rapor_IskeleDoluluk | İskelelerin dolu, boş ve bakımdaki yer sayıları ile doluluk oranını getirir |
| usp_Rapor_BakimTuruGelir | Bakım türlerine göre iş sayısı ve toplam geliri getirir |
| usp_Rapor_TuketimDagilimi | Yakıt, su ve elektrik tüketimlerinin toplam miktar ve tutarlarını getirir |
| usp_Rapor_PersonelIsYuku | Personelin iş sayısı, açık iş sayısı ve toplam bakım tutarını getirir |

## Uygulama

`MarinaApp` klasöründeki C# WinForms projesidir. Sol menüden 11 tablonun ekranına, Genel Bakış ekranına ve raporlara geçilir. Kayıt formlarındaki alanlar `Models.cs` içindeki tablo tanımlarından dinamik olarak oluşturulur; foreign key alanları ilgili tablonun listesinden combo box ile seçilir. Tüm veritabanı işlemleri stored procedure çağrılarıyla yapılır.

Bağlantı cümlesi `MarinaApp/DbHelper.cs` içindedir:

```csharp
Data Source=localhost;Initial Catalog=MarinaDB;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=10;
```

SQL Server örnek adınız farklıysa `Data Source` kısmını ona göre değiştirmeniz yeterlidir.

## Dosyalar

| Dosya | Açıklama |
|---|---|
| `database/01_schema.sql` | MarinaDB veritabanını ve 15 tabloyu oluşturur |
| `database/02_indexes.sql` | PK dışı index'leri oluşturur |
| `database/03_procedures_crud.sql` | 55 CRUD ve 2 işlem prosedürünü oluşturur |
| `database/04_triggers.sql` | 10 trigger'ı oluşturur |
| `database/05_views_reports.sql` | 4 view ve 7 rapor prosedürünü oluşturur |
| `database/06_seed_data.sql` | Örnek verileri ekler |
| `database/07_test_queries.sql` | Rapor ve trigger test sorgularını içerir |
| `MarinaApp/` | C# WinForms uygulaması |
| `docs/er-diagram.png` | ER diyagramı |
| `docs/er-diagram.mmd` | ER diyagramının Mermaid kaynağı |

## Kurulum

1. `database/01_schema.sql` dosyasını SQL Server'da çalıştırın. `MarinaDB` veritabanı ve tablolar oluşur.
2. Ardından `database/02_indexes.sql`, `database/03_procedures_crud.sql`, `database/04_triggers.sql`, `database/05_views_reports.sql` ve `database/06_seed_data.sql` dosyalarını sırayla çalıştırın.

Script'leri SSMS üzerinden açıp çalıştırabileceğiniz gibi `sqlcmd` ile de çalıştırabilirsiniz:

```bat
sqlcmd -S localhost -E -C -b -f 65001 -i database\01_schema.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\02_indexes.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\03_procedures_crud.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\04_triggers.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\05_views_reports.sql
sqlcmd -S localhost -E -C -b -f 65001 -i database\06_seed_data.sql
```

Test sorgularını çalıştırmak için:

```bat
sqlcmd -S localhost -E -C -b -f 65001 -i database\07_test_queries.sql -W -s "|"
```

Uygulamayı çalıştırmak için `MarinaApp\MarinaApp.csproj` dosyasını Visual Studio ile açıp derleyebilir veya hazır derlenmiş `MarinaApp\bin\Release\MarinaApp.exe` dosyasını çalıştırabilirsiniz. Projeyi başka bir bilgisayarda ilk kez derleyecekseniz Visual Studio'nun .NET Framework 4.7.2 geliştirici paketine ihtiyacı olur.

## Örnek Veriler

`06_seed_data.sql` içinde 3 iskele, 12 bağlama yeri, 4 sezon, 10 tekne sahibi, 14 tekne, 5 personel, 8 bakım türü, 16 sözleşme, 28 ödeme, 13 bakım işi ve 19 tüketim kaydı vardır. Ödemelerin toplamı 629.000,00 TL'dir. Veriler stored procedure'ler çağrılarak eklenir, böylece trigger'lar ve iş kuralları seed sırasında da çalışır.

Not: Veritabanı diyagramı `docs/er-diagram.png` olarak eklenmiştir.
