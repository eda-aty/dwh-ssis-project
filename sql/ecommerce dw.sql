SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'staging'
ORDER BY
    table_name,
    ordinal_position;

---pk/fk ilikisi için kontrol edelim
SELECT
    conrelid::regclass AS tablo,
    conname AS constraint_adi,
    pg_get_constraintdef(oid) AS kural
FROM pg_constraint
WHERE contype IN ('p', 'f')
  AND connamespace = 'staging'::regnamespace
ORDER BY tablo, constraint_adi;
    
    --satır sayılarını kontrol edelim

SELECT 'users' AS tablo, COUNT(*) AS satir_sayisi
FROM staging.users

UNION ALL

SELECT 'orders', COUNT(*)
FROM staging.orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM staging.order_items

UNION ALL

SELECT 'products', COUNT(*)
FROM staging.products;

---4. Adım: Müşteri – sipariş ilişkisini doğrulama
SELECT
    COUNT(*) AS toplam_siparis,
    COUNT(DISTINCT o.user_id) AS farkli_musteri,
    COUNT(*) FILTER (
        WHERE o.user_id IS NULL
    ) AS bos_musteri_id,
    COUNT(*) FILTER (
        WHERE u.user_id IS NULL
    ) AS eslesmeyen_musteri
FROM staging.orders o
LEFT JOIN staging.users u
    ON o.user_id = u.user_id;
---5. Adım: Orders – Order Items ilişkisini kontrol edelim
SELECT
    COUNT(*) AS toplam_siparis_kalemi,
    COUNT(DISTINCT oi.order_id) AS farkli_siparis,
    COUNT(*) FILTER (
        WHERE oi.order_id IS NULL
    ) AS bos_siparis_id,
    COUNT(*) FILTER (
        WHERE o.order_id IS NULL
    ) AS eslesmeyen_siparis
FROM staging.order_items oi
LEFT JOIN staging.orders o
    ON oi.order_id = o.order_id;

    ---6. Adım: Order Items – Products ilişkisi

    SELECT
    COUNT(*) AS toplam_siparis_kalemi,
    COUNT(DISTINCT oi.product_id) AS farkli_urun,
    COUNT(*) FILTER (
        WHERE oi.product_id IS NULL
    ) AS bos_urun_id,
    COUNT(*) FILTER (
        WHERE p.product_id IS NULL
    ) AS eslesmeyen_urun
FROM staging.order_items oi
LEFT JOIN staging.products p
    ON oi.product_id = p.product_id;

    ---7. Adım: DimDate için tarih alanlarını inceleyelim

    SELECT
    COUNT(*) AS toplam_siparis,
    COUNT(created_at) AS dolu_created_at,
    COUNT(delivered_at) AS dolu_delivered_at,
    MIN(created_at) AS ilk_siparis_tarihi,
    MAX(created_at) AS son_siparis_tarihi,
    MIN(delivered_at) AS ilk_teslimat_tarihi,
    MAX(delivered_at) AS son_teslimat_tarihi
FROM staging.orders;

---
SELECT
    'users' AS tablo,
    COUNT(*) AS toplam_kayit,
    COUNT(user_id) AS dolu_id,
    COUNT(DISTINCT user_id) AS benzersiz_id,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS bos_id,
    COUNT(user_id) - COUNT(DISTINCT user_id) AS tekrar_id
FROM staging.users

UNION ALL

SELECT
    'orders',
    COUNT(*),
    COUNT(order_id),
    COUNT(DISTINCT order_id),
    COUNT(*) FILTER (WHERE order_id IS NULL),
    COUNT(order_id) - COUNT(DISTINCT order_id)
FROM staging.orders

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    COUNT(item_id),
    COUNT(DISTINCT item_id),
    COUNT(*) FILTER (WHERE item_id IS NULL),
    COUNT(item_id) - COUNT(DISTINCT item_id)
FROM staging.order_items

UNION ALL

SELECT
    'products',
    COUNT(*),
    COUNT(product_id),
    COUNT(DISTINCT product_id),
    COUNT(*) FILTER (WHERE product_id IS NULL),
    COUNT(product_id) - COUNT(DISTINCT product_id)
FROM staging.products;

---

SELECT *
FROM staging.users
LIMIT 10;

--Adım 1: Kolonları gönder
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'staging'  AND table_name IN ('orders', 'order_items', 'products')
ORDER BY table_name, ordinal_position;

---Adım 2: Ders 2, kendi tablolarınla

---En yeni 10 siparişi listele

SELECT order_id,
created_at
 FROM staging.orders
 where delivered_at IS NOT NULL
 order by delivered_at DESC
 LIMIT 10;

--Sipariş durumlarına göre kaç sipariş olduğunu bul.
---ve Yalnızca 100'den fazla siparişi olan durumları göster.

select 
status,
count(*)as total_orders
from staging.orders
group by 1
having count(*) >= 100

---Her müşterinin kaç siparişi olduğunu bul. En çok sipariş veren 10 müşteriyi liste

select 
u.user_id,
u.first_name,
count(o.order_id) as total_orders
from staging.orders o
join staging.users u on o.user_id = u.user_id
group by 1,2
order by total_orders desc
limit 10

--- Hiç sipariş vermeyen müşterileri listeleyelim

SELECT
    u.user_id,
    u.first_name
FROM staging.users u
LEFT JOIN staging.orders o
    ON u.user_id = o.user_id
WHERE o.order_id IS NULL;

--  Müşteri ve sipariş bilgilerini birleştirme
--- İş sorusu: Türkiye'deki müşterilerin verdiği siparişleri listelemek istiyoruz.
SELECT
    u.first_name,
    u.country,
    o.order_id,
    o.created_at,
    o.status
FROM staging.users u
JOIN staging.orders o
    ON u.user_id = o.user_id
WHERE u.country = 'Türkiye'
ORDER BY o.created_at DESC
LIMIT 20;


-- Ülkeye göre kullanıcı sayısı nedir?

SELECT country, 
COUNT(*) AS kullanici_sayisi
FROM staging.users
GROUP BY country
ORDER BY kullanici_sayisi DESC;

---Hangi ülkeden kaç sipariş verilmiş? En fazla sipariş veren ülkeler hangileri?

SELECT country, 
COUNT(*) AS total_orders
FROM staging.users
GROUP BY country
ORDER BY 2 DESC;

-- Cinsiyete göre ortalama yaş nasıl?

SELECT gender, ROUND(AVG(age), 1) AS ortalama_yas
FROM users
GROUP BY gender;

-- 2025'te ay ay sipariş sayısı(where ile tarih aralığı filtrelemesi)

SELECT DATE_TRUNC('month', created_at) AS ay, COUNT(*) AS siparis_sayisi
FROM staging.orders
WHERE created_at >= '2025-01-01' AND created_at < '2026-01-01'
GROUP BY 1
ORDER BY 1;

-- Teslim edilmemiş siparişler kaç adettir?(239 çıkmalı)

SELECT COUNT(*) FROM orders WHERE delivered_at IS NULL;

-- Ülkeye göre sipariş sayısı (JOIN)

SELECT u.country, COUNT(*) AS siparis_sayisi
FROM orders o
JOIN users u ON u.user_id = o.user_id
GROUP BY u.country
ORDER BY siparis_sayisi DESC;

-- En az 50 siparişi olan ülkeler (HAVING)
SELECT u.country, COUNT(*) AS siparis_sayisi
FROM orders o
JOIN users u ON u.user_id = o.user_id
GROUP BY u.country
HAVING COUNT(*) >= 50;


--- En fazla satış tutarı oluşturan 10 müşteri hangileri?

  SELECT
    u.user_id,
    u.first_name,
    SUM(oi.sale_price * oi.quantity) AS total_spent
FROM staging.users u
JOIN staging.orders o
    ON u.user_id = o.user_id
JOIN staging.order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    u.user_id,
    u.first_name
ORDER BY total_spent DESC
LIMIT 10;
----
SELECT
    u.user_id,
    u.first_name,
    SUM(oi.sale_price * oi.quantity) AS total_spent
FROM staging.users u
JOIN staging.orders o
    ON u.user_id = o.user_id
JOIN staging.order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    u.user_id,
    u.first_name
ORDER BY total_spent DESC
LIMIT 10;


    select * from staging.orders o
    select * from staging.order_items 


---MODÜL 1: Ders 1 ödevi, PK ve FK ekleme
-- PRIMARY KEY CONSTRAINTS
-- FOREIGN KEY CONSTRAINTS

ALTER TABLE staging.orders
ADD CONSTRAINT fk_orders_users
FOREIGN KEY (user_id)
REFERENCES staging.users(user_id);

ALTER TABLE staging.order_items
ADD CONSTRAINT fk_order_items_orders
FOREIGN KEY (order_id)
REFERENCES staging.orders(order_id);

ALTER TABLE staging.order_items
ADD CONSTRAINT fk_order_items_products
FOREIGN KEY (product_id)
REFERENCES staging.products(product_id);

---  Bunları çalıştırdıktan sonra Ders 1'deki gibi bilerek bozmayı dene.
---  Olmayan bir user_id ile sipariş eklemeyi deneyip hata aldığını gör; 
---  BEGIN; ... ROLLBACK; içinde yaparsan veri değişmez.
---- Bir hata alırsan ya da kolon adların farklıysa mesajı olduğu gibi gönder.
---  Kolon listesinin görüntüsüyle birlikte Ders 3'e (CTE, window function)
---  ve CSV aktarımına geçeriz.

--- Foreign Key kontrolü

SELECT
    c.conname AS kisit_adi,
    c.conrelid::regclass AS kaynak_tablo,
    c.confrelid::regclass AS referans_tablo,
    pg_get_constraintdef(c.oid) AS kural
FROM pg_constraint c
WHERE c.contype = 'f'
  AND c.connamespace = 'staging'::regnamespace
ORDER BY c.conname;


