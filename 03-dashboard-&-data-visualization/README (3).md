# ☕ Rumwala — Dashboard Penjualan Coffee Shop

Dashboard Power BI untuk memantau performa bisnis dan produk Rumwala, periode **Januari–November 2026**.

**Tools:** PostgreSQL · Power BI · Power Query · DAX

## Pertanyaan Bisnis
1. Bagaimana tren revenue dan transaksi dari waktu ke waktu?
2. Produk dan kategori apa yang paling berkontribusi, dan mana yang perlu dievaluasi?
3. Kapan dan lewat kanal apa pelanggan paling banyak memesan?

## Ringkasan KPI
| Total Revenue | Transaksi | Item Terjual | Average Order Value |
|---|---|---|---|
| Rp55.056.000 | 1.365 | 2.706 | ±Rp40.334 |

## Isi Dashboard
- **Business Performance:** KPI utama, tren transaksi bulanan, pola per hari, komposisi tipe order, serta filter tanggal, tipe order, dan metode pembayaran.
- **Product Performance:** menu terlaris, kontribusi Signature Coffee, produk teratas dan terbawah, penjualan per kategori, serta tabel detail menu.

## Insight Utama
- **Signature Coffee menyumbang 71,5% revenue**, seluruhnya dari enam varian Kopi Susu. Ini kekuatan sekaligus risiko ketergantungan.
- **Offline 56,0%** dari revenue, sedangkan GoFood 27,1% dan ShopeeFood 16,8%.
- **Minggu paling ramai**, sekitar 20% dari seluruh transaksi.
- **52% transaksi terjadi pukul 17.00–21.59.**
- Revenue tertinggi pada Januari (Rp6,34 juta) dan terendah pada Maret (Rp3,94 juta).
- V60 dan Japanese (Manual Brew) memiliki penjualan paling rendah.

![Revenue bulanan](images/revenue_bulanan.png)
![Top 10 produk](images/top10_produk.png)
![Transaksi per jam](images/jam_ramai.png)

*Grafik di atas dibuat ulang dari data model untuk README, bukan tangkapan layar dashboard.*

## Rekomendasi
- Pastikan stok bahan dan jumlah staf cukup pada hari Minggu dan sore–malam.
- Coba paket bundling Kopi Susu dengan menu yang penjualannya rendah.
- Evaluasi biaya dan margin Manual Brew sebelum memutuskan mempertahankannya. Data ini belum memuat biaya.

## Data Model
`order_details` (2.368 baris) terhubung ke `orders` (1.365) melalui `order_id`, dan ke `master_menu` (23) melalui `item_id`.

## Struktur Repository
```
dashboard/rumwala.pbix   file Power BI
dax/measures.dax         daftar measure
images/                  grafik pendukung
```

## Cara Membuka
Unduh `dashboard/rumwala.pbix` lalu buka dengan Power BI Desktop. Data sudah tersimpan di dalam file. Untuk *refresh*, diperlukan database PostgreSQL `rumwala`.
