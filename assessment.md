# Weekly Test

Batch    : 37
Talent   : Bagus Dzikri Hidayat
Materi   : Test Database - SQL 
Waktu    : 50 Menit

### Soal 1

```md
Untuk tabel products, alangkah baik kolom discontinued dengan tipe data Integer diganti dengan kolom product_status dengan tipe data Enum yang memuat data 'active', 'out_of_stock', 'phased_out', 'discontinued' dan 'archived'
```

### Soal 2

```md
1) Tabel order_items dengan product_information, karena suatu produk bisa saja masuk menjadi lebih dari satu item dalam suatu order dari setiap employee
2) Tabel inventories dengan product_information dan warehouses, karena setiap warehouse bisa menyimpan lebih dari satu produk
```

### Soal 3

```sql
SELECT p.product_name, 
SUM(o.quantity) AS quantity,
SUM(o.unit_price) AS price,
SUM(o.quantity * o.unit_price) AS subtotal
FROM oe.product_information p
JOIN oe.order_items o ON o.product_id = p.product_id
AND o.order_id = 5
GROUP BY p.product_name;
```

### Soal 4

```sql
SELECT country_id, COUNT(*) AS jumlah_pelanggan
FROM oe.customers
GROUP BY country_id
ORDER BY jumlah_pelanggan DESC;
```

### Soal 5

```sql
SELECT c.customer_id, 
CONCAT(c.cust_first_name, ' ', c.cust_last_name) AS customer_name,
c.country_id, 
COUNT(o.order_id) AS jumlah_order,
SUM(o.order_total) AS total_belanja
FROM oe.customers c 
JOIN oe.orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, customer_name, c.country_id
ORDER BY total_belanja DESC;
```