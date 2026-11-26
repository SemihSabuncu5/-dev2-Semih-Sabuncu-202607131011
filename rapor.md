# Odev 2 Raporu

**Odev no:** 2  
**Hafta:** 6-7  
**Tarih:** 27 / 11 / 2026  
**Ad Soyad:** Semih SABUNCU  
**Ogrenci No:** 202607131011  
**Program:** Yapay Zeka Operatorlugu (YZO)  
**Kullandigim veritabani:** `robot_fleet` (Bolum 1); kendi proje ERD'si lojistik teslimat senaryosu  
**PR baglantisi:** Teslimden once acilan PR URL'si eklenecek  
**Commit sayisi:** Gercek commit sayisi teslimden once yazilacak (en az 3)

## 1. Fan-out: JOIN toplamindaki sisme

Dersin `robot_fleet` ornek verisinde gorevli robotlarin batarya seviyeleri JOIN ile toplandiginda toplam 700 gorunur; robotlari bir kez sayan dogru toplam ise 262'dir. Fark, bir robotun her gorev satirinda yeniden yer almasindan kaynaklanir: 1, 3 ve 8 numarali robotlar uc kez; 5 ve 6 numarali robotlar iki kez sayilir. Gercek bir operasyon raporunda bu hata batarya kapasitesini veya eldeki kaynak miktarini oldugundan yuksek gostererek yanlis planlama ve kapasite kararlarina yol acabilir.

> Bu degerler ders reposundaki `robot_fleet.sql` ornek kayitlarindan sorgu mantigiyla hesaplanmistir. Raporu teslim etmeden once iki sorguyu PostgreSQL'de calistirip ekrandaki degerlerle dogrula.

## 2. En zor ERD karari

En cok dusundugum karar, insan puanlarini teslimat tablosunda tek bir puan sutunu olarak tutmak yerine ayri bir `ratings` tablosuna ayirmakti. Tek sutunlu tasarim, ayni teslimati hem surucunun hem yoneticinin degerlendirdigi durumda rollerin ve birden fazla puanin kaybolmasina neden olur. Bu nedenle `rating_id` birincil anahtari, `delivery_id` yabanci anahtari, `rater_role`, `score_1_5` ve `rated_at` alanlariyla ayri tabloyu sectim. Boylece bir teslimatin sifir veya cok puani olabilir; her puan yalnizca bir teslimata baglanir. Mevcut veri setindeki kurye puaninin gecikme kararina yonelik insan dogrulamasi olmadigini da model siniri olarak belirttim.

## 3. Yapay zeka kullanim beyani

| Soru / bolum | Arac | Ne sordum (ozet) | Nasil dogrulanacak |
|---|---|---|---|
| Bolum 1 | OpenAI ChatGPT | JOIN, LEFT JOIN, fan-out ve COUNT farki icin SQL taslagi | Dersin `robot_fleet.sql` dosyasiyla karsilastirip PostgreSQL'de calistirarak |
| Bolum 2 | OpenAI ChatGPT | Lojistik projesi icin ERD, normalizasyon ve JOIN senaryolari | Vize raporundaki tablo adaylari ve veri sinirlariyla karsilastirarak |
| Bolum 3 | OpenAI ChatGPT | Rapor metnini duzenleme | Sorgu sonuclari ve kendi tasarim kararimla son kontrol yaparak |

**Not:** Bu rapor taslagindaki sayisal sorgu sonuclari ve PR/commit bilgileri, gercek calistirma ve GitHub tesliminden sonra son kez kontrol edilmelidir.
