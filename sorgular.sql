-- BLP 105 / BLP 1005 - Odev 2, Bolum 1
-- Ad Soyad: Semih SABUNCU
-- Veritabani: robot_fleet
-- Kaynak veri: ders reposundaki data/robot_fleet.sql
-- Not: Yorumlardaki beklenen sayilar seed dosyasindaki kayitlardan turetilmistir;
-- PostgreSQL'de calistirip kendi sonuc tablonla son kez dogrula.

-- Soru 1: Her robotun adi, operator adi ve operator telefonu (INNER JOIN)
SELECT
    r.name AS robot_name,
    o.operator_name,
    o.phone AS operator_phone
FROM robots AS r
INNER JOIN operators AS o
    ON r.operator_name = o.operator_name
ORDER BY r.id;

-- Yorum: INNER JOIN iki tabloda da eslesen operator adi bulunan 9 robotu getirir;
-- operatoru NULL olan Mars-03 eslesme bulamadigi icin listede yer almaz.

-- Soru 2: Ayni liste, butun robotlar gorunsun (LEFT JOIN)
SELECT
    r.name AS robot_name,
    o.operator_name,
    o.phone AS operator_phone
FROM robots AS r
LEFT JOIN operators AS o
    ON r.operator_name = o.operator_name
ORDER BY r.id;

-- Yorum: LEFT JOIN robots tablosundaki 10 robotun tamamini getirir;
-- Mars-03 satirinda operator adi ve telefon NULL kalir. Boylece Soru 1'e gore
-- kaybolan robotun Mars-03 oldugu gorulur.

-- Soru 3: Hic gorev almamis robotlarin adi ve modeli
SELECT
    r.name AS robot_name,
    r.model
FROM robots AS r
LEFT JOIN missions AS m
    ON r.id = m.robot_id
WHERE m.id IS NULL
ORDER BY r.id;

-- Yorum: Sonuc 4 satirdir: Kartal-02, Atlas-03, Mars-03 ve Kartal-04;
-- LEFT JOIN sonrasinda gorev anahtari NULL olan robotlar gorev almamistir.

-- Soru 4a: JOIN ile hesaplanan toplam batarya (gorevi olan robotlar)
SELECT
    SUM(r.battery_level) AS joined_battery_total
FROM robots AS r
INNER JOIN missions AS m
    ON r.id = m.robot_id;

-- Soru 4b: JOIN kullanmadan dogru toplam
SELECT
    SUM(r.battery_level) AS distinct_robot_battery_total
FROM robots AS r
WHERE EXISTS (
    SELECT 1
    FROM missions AS m
    WHERE m.robot_id = r.id
);

-- Yorum: Seed verisine gore JOIN toplamı 700, dogru robot bazli toplam 262'dir.
-- Fan-out nedeniyle 1, 3 ve 8 numarali robotlar 3'er; 5 ve 6 numarali robotlar
-- 2'ser kez toplama girer. Her gorev satiri robotun bataryasini yeniden sayar.

-- Soru 5: Robot basina gorev sayisi; count(*) ve count(m.id) yan yana
SELECT
    r.id,
    r.name AS robot_name,
    COUNT(*) AS count_star,
    COUNT(m.id) AS mission_count
FROM robots AS r
LEFT JOIN missions AS m
    ON r.id = m.robot_id
GROUP BY r.id, r.name
ORDER BY r.id;

-- Yorum: Gorevi olmayan 4, 7, 9 ve 10 numarali robotlarda COUNT(*) 1,
-- COUNT(m.id) ise 0 olur. COUNT(*) NULL ile eslesmeyen LEFT JOIN satirini da
-- saydigi icin gorev adedi icin COUNT(m.id) dogru secimdir.
