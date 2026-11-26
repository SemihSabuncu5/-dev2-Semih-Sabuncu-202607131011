## Veri Modeli

Bu ERD, vize raporundaki `deliveries_cleaned`, `sensor_summaries`, `ratings` ve
`delay_predictions` adaylarini iliskisel tasarima donusturur. Kurye ve arac
bilgileri ayri tablolara alinarak tekrar eden tanimlayici veriler teslimat
satirlarinda tutulmaz. Bu, hedef modeldir; mevcut Zomato CSV'si tum sensor,
gecikme tahmini ve rol bazli puanlama alanlarini saglamaz.

```mermaid
erDiagram
    COURIERS ||--o{ DELIVERIES : "kurye teslimat yapar"
    VEHICLES ||--o{ DELIVERIES : "arac kullanilir"
    DELIVERIES ||--o{ SENSOR_SUMMARIES : "sensor ozeti olusur"
    DELIVERIES ||--o{ DELAY_PREDICTIONS : "gecikme tahmini uretilir"
    DELIVERIES ||--o{ RATINGS : "insan puani alir"

    COURIERS {
        bigint courier_id PK
        varchar courier_code
    }
    VEHICLES {
        bigint vehicle_id PK
        varchar vehicle_type
        varchar vehicle_condition
    }
    DELIVERIES {
        bigint delivery_id PK
        bigint courier_id FK
        bigint vehicle_id FK
        timestamp order_datetime
        timestamp pickup_datetime
        integer planned_duration_min
        integer actual_duration_min
        varchar road_traffic_density
        varchar weather_conditions
    }
    SENSOR_SUMMARIES {
        bigint sensor_summary_id PK
        bigint delivery_id FK
        numeric avg_speed
        numeric max_acceleration
        numeric gps_distance_km
        timestamptz measured_at
    }
    DELAY_PREDICTIONS {
        bigint prediction_id PK
        bigint delivery_id FK
        varchar model_version
        boolean is_delayed
        timestamptz predicted_at
    }
    RATINGS {
        bigint rating_id PK
        bigint delivery_id FK
        varchar rater_role
        smallint score_1_5
        timestamptz rated_at
    }
```

### Iliski ve katilim aciklamalari

- Bir kurye sifir veya cok teslimat yapabilir; her teslimat tam olarak bir kuryeye aittir (1-N, teslimat tarafinda zorunlu).
- Bir arac sifir veya cok teslimatta kullanilabilir; her teslimat kaydinda bir arac secilir (1-N, teslimat tarafinda zorunlu).
- Bir teslimat sifir veya cok sensor ozeti uretebilir; her sensor ozeti tam olarak bir teslimata aittir (1-N, sensor ozeti tarafinda zorunlu).
- Bir teslimat sifir veya cok gecikme tahmini alabilir; her tahmin tam olarak bir teslimata aittir (1-N, tahmin tarafinda zorunlu).
- Bir teslimat sifir veya cok insan puani alabilir; her puan tam olarak bir teslimata aittir (1-N, puan tarafinda zorunlu).

### Normalizasyon notu

| Form | Somut ornek ve gerekce |
|---|---|
| 1NF | `ratings.score_1_5` ve `rater_role` tekil degerlerdir; bir hucreye birden fazla puan veya rol listesi yazilmaz. Her puan ayri satirdir. |
| 2NF | `deliveries` tablosunun birincil anahtari tek sutunlu `delivery_id` oldugu icin diger alanlar anahtarin tamamina baglidir; bilesik anahtarin bir parcasina bagimlilik yoktur. |
| 3NF | `courier_code` gibi kurye tanimlayicilari `deliveries` icinde tekrarlanmaz; `courier_id` ile `couriers` tablosunda tutulur. Benzer sekilde arac turu/durumu `vehicles` tablosundadir. Boylece kurye veya arac ozellikleri teslimat anahtari uzerinden gecisli bagimlilik yaratmaz. |

### Tasarim kararinin siniri

Mevcut CSV'de kurye puani bulunsa da bu puan gecikme kararina yonelik surucu/yonetici dogrulamasi olarak tanimlanmamistir. Ayrica gercek ivmeolcer telemetrisi, planlanan sure ve sistem gecikme bayragi yoktur. Bu nedenle ERD senaryonun ileride kurulacak hedef modelidir; mevcut CSV'den bu alanlar varmis gibi veri uretilmemistir.

### Iki JOIN sorusu

1. **Soru:** Her teslimatin kurye kodunu ve gerceklesen teslimat suresini listele.  
   **Birlesme:** `deliveries.courier_id = couriers.courier_id`  
   **JOIN:** `INNER JOIN`; yalnizca gecerli bir kuryeye bagli teslimatlari listelemek icin.

2. **Soru:** Henuz insan puani almamis teslimatlari ve teslimat tarihlerini bul.  
   **Birlesme:** `deliveries.delivery_id = ratings.delivery_id`  
   **JOIN:** `LEFT JOIN`; tum teslimatlar korunur, `ratings.rating_id IS NULL` kosuluyla eslesmeyenler secilir.
