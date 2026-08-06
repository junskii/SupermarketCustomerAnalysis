# Analisis Pelanggan Supermarket

Memprediksi pelanggan supermarket mana yang akan menerima kampanye pemasaran,
dan mengubahnya menjadi segmentasi yang bisa ditindaklanjuti.

**Stack:** Python · pandas · scikit-learn · scipy · seaborn

---

## Ringkasan Eksekutif

Sebuah supermarket menjalankan lima kampanye pemasaran plus satu kampanye
pilot akhir (`Response`), dan hanya **15%** pelanggan yang merespons. Setelah
membersihkan beberapa masalah kualitas data (usia mustahil, satu baris income
typo, kategori status pernikahan yang tidak valid), analisis ini menemukan
bahwa **keterlibatan kampanye sebelumnya** (`TotalCampaignsAccepted`) adalah
sinyal tunggal terkuat untuk memprediksi respons — jauh lebih kuat daripada
pendapatan atau usia. Model Logistic Regression dan Random Forest sama-sama
mencapai **ROC-AUC ~0,87–0,88** pada data uji yang belum pernah dilihat
model. Segmentasi K-Means menemukan satu kelompok kecil pelanggan
(**High-Value Loyal**, ~9% dari total) yang merespons pada tingkat **3,6×
lipat** dari rata-rata — target utama untuk kampanye berikutnya. Rekomendasi:
gunakan skor probabilitas model untuk menentukan prioritas kontak, bukan
aturan satu variabel, dan validasi estimasi uplift lewat A/B test sebelum
diklaim sebagai hasil pasti.

## Latar Belakang

Sebuah supermarket menjalankan lima kampanye pemasaran ditambah satu kampanye
pilot akhir (`Response`). Hanya sekitar 15% pelanggan merespons. Pertanyaan
bisnisnya:

1. *Karakteristik pelanggan apa yang berkorelasi dengan penerimaan kampanye?*
2. *Bisakah kita memprediksi probabilitas penerimaan per pelanggan?*
3. *Apakah ada segmen pelanggan berbeda yang perlu diperlakukan secara berbeda?*

## Dataset

- **Sumber:** [Marketing Campaign dataset (Kaggle)](https://www.kaggle.com/datasets/imakash3011/customer-personality-analysis)
- **Shape (mentah):** 2.240 baris × 29 kolom
- **Shape (setelah dibersihkan):** 2.212 baris × 27 kolom
- **Target:** `Response` (1 = menerima kampanye terakhir, 0 = tidak)
- **Proporsi kelas positif:** 15,05%

## Masalah Kualitas Data yang Ditemukan dan Diperbaiki

| Masalah | Tindakan |
|---|---|
| 3 pelanggan dengan `Year_Birth` ∈ {1893, 1899, 1900} (usia tersirat 114–121) | Dihapus |
| 1 pelanggan dengan `Income = 666.666` (typo) | Dihapus |
| Nilai `Marital_Status` `Absurd`, `YOLO`, `Alone` (7 baris) | Digabung jadi `Other` |
| Kolom konstan `Z_CostContact`, `Z_Revenue` | Dihapus |
| 24 nilai `Income` kosong (~1%) | Dihapus |
| Referensi snapshot `Dt_Customer` menghasilkan `Tenure_Years = 0` → `CLV = inf` | Snapshot dipindah ke `max(Dt_Customer) + 30 hari`; `CLV` dibatasi minimum 0,25 tahun |

## Metodologi

1. **Pembersihan** — satu pipeline linear, tanpa re-assignment berulang.
2. **Rekayasa fitur** — `Age`, `Children`, `TotalSpending`,
   `TotalPurchases`, `AvgTransactionValue`, `Tenure_Years`, `CLV`,
   `TotalCampaignsAccepted`, fitur bauran kanal.
3. **EDA** — distribusi univariat + perbandingan responder vs non-responder.
4. **Statistik inferensial** — uji-T Welch untuk tiap variabel numerik,
   Cohen's *d* untuk effect size, Chi-Square + Cramér's *V* untuk variabel
   kategorikal.
5. **Modeling** — Logistic Regression + Random Forest, split stratified,
   cross-validation 5-fold, hyperparameter tuning (`GridSearchCV`),
   dievaluasi dengan ROC-AUC dan PR-AUC (bukan akurasi).
6. **Segmentasi** — K-Means pada fitur perilaku yang distandardisasi, `k`
   dipilih lewat elbow + silhouette.

## Temuan Utama

### Prediktor signifikan untuk `Response` (diurutkan berdasarkan Cohen's *d*)

| Variabel | Cohen's *d* | Efek | Rata-rata responder | Rata-rata non-responder |
|---|---:|---|---:|---:|
| `TotalCampaignsAccepted` | **1,32** | Large | 0,99 | 0,18 |
| `TotalSpending` | 0,77 | Medium | \$986 | \$540 |
| `MntWines` | 0,71 | Medium | \$503 | \$270 |
| `MntMeatProducts` | 0,68 | Medium | \$294 | \$145 |
| `NumCatalogPurchases` | 0,63 | Medium | 4,20 | 2,40 |
| `Recency` | −0,57 | Medium | 35,3 hari | 51,5 hari |
| `TotalPurchases` | 0,46 | Small | 15,4 | 12,1 |
| `Income` | 0,46 | Small | \$60.210 | \$50.497 |
| `CLV` | 0,29 | Small | \$1.049 | \$732 |

**Tidak signifikan:** `Age`, `NumWebVisitsMonth`.

### Tingkat respons per kategori

- **Education:** PhD 21,0% › Master 15,3% › Graduation 13,6% › 2n Cycle 11,1% › Basic 3,7%
- **Marital_Status:** Widow 23,7% › Single 22,6% › Divorced 20,8% › Married 11,4% › Together 10,5%

### Performa model prediktif

Cross-validation 5-fold stratified pada data train (lebih dapat diandalkan
daripada satu kali split):

| Model | CV ROC-AUC | CV PR-AUC |
|---|---:|---:|
| Logistic Regression | 0,897 ± 0,014 | 0,650 ± 0,046 |
| Random Forest | 0,897 ± 0,025 | 0,650 ± 0,076 |

`GridSearchCV` (mengoptimalkan PR-AUC) memilih `C=0.1` untuk Logistic
Regression dan `n_estimators=200, max_depth=10, min_samples_leaf=5` untuk
Random Forest — tapi di data test holdout, model hasil tuning tampil
**dalam batas noise dibanding parameter default** (perubahan ROC-AUC:
−0,002 sampai −0,004; PR-AUC: −0,005 sampai −0,013). Kesimpulan jujurnya:
parameter default yang dipilih manual sudah cukup dekat dengan optimal untuk
ukuran dataset ini; tuning tetap layak dicoba tapi jangan diasumsikan pasti
membantu.

| Model (tuned, holdout 25%) | ROC-AUC | PR-AUC | Recall (kelas positif) |
|---|---:|---:|---:|
| Logistic Regression | **0,883** | 0,578 | 0,759 |
| Random Forest | 0,874 | **0,597** | 0,542 |

PR-AUC lebih relevan daripada akurasi di sini karena kelas positif langka:
model yang selalu menjawab "tidak" akan dapat skor akurasi 85% tapi tidak
berguna sama sekali.

### Segmen pelanggan (K-Means, k = 4)

| Segmen | Ukuran | Income | TotalSpending | Kampanye sebelumnya | Tingkat respons |
|---|---:|---:|---:|---:|---:|
| **High-Value Loyal** | 202 | \$80rb | \$1.640 | 1,97 | **54,5%** |
| Established Spenders | 765 | \$69rb | \$1.055 | 0,17 | 12,3% |
| Web-Active Budget | 588 | \$34rb | \$209 | 0,11 | 16,0% |
| Low-Engagement | 657 | \$39rb | \$125 | 0,11 | 5,3% |

Segmen terkecil merespons pada **3,6× tingkat baseline** — di situlah budget
kampanye sebaiknya diprioritaskan.

## Rekomendasi

1. **Prioritaskan kontak berdasarkan skor kemungkinan merespons, bukan
   aturan tunggal seperti "income tinggi saja".** Tiap pelanggan bisa diberi
   skor kemungkinan merespons kampanye berikutnya. Hubungi dulu 10%
   pelanggan dengan skor tertinggi — cara ini menangkap lebih banyak calon
   responden per rupiah budget kampanye dibanding menyasar berdasarkan satu
   kriteria demografis saja.
2. **Riwayat keterlibatan adalah sinyal terkuat — jadikan dasar program
   loyalitas.** Pelanggan yang pernah menerima tawaran kampanye sebelumnya
   jauh lebih mungkin merespons lagi. Buat jalur komunikasi atau program
   loyalitas khusus untuk pelanggan yang sudah pernah merespons — mereka
   adalah investasi dengan hasil paling tinggi.
3. **Fokuskan budget ke segmen High-Value Loyal, kurangi ke segmen
   Low-Engagement.** Segmen High-Value Loyal (~9% pelanggan) merespons
   3,6× lebih tinggi dari rata-rata — jadikan target utama kampanye
   berikutnya. Segmen Low-Engagement (tingkat respons ~5%) sebaiknya
   dikeluarkan dari kampanye massal untuk menghemat budget, atau diberi
   penawaran reaktivasi yang berbeda (misalnya promo comeback), bukan
   kampanye standar.
4. **Uji dulu sebelum mengklaim hasil.** Sebelum benar-benar mengubah
   strategi kampanye berdasarkan temuan ini, validasi dulu lewat uji A/B
   skala kecil (misalnya coba di satu wilayah dulu) — supaya kenaikan
   respons yang diklaim benar-benar terbukti karena strategi baru, bukan
   kebetulan.

## Struktur Repo

```
SupermarketCustomerAnalysis/
├── data/
│   ├── SupermarketCustomers.csv           # data mentah (tab-separated)
│   └── Supermarket Customers Data Dictionary.pdf
├── notebooks/
│   └── SupermarketCustomer.ipynb          # analisis utama (jalankan top-to-bottom)
├── requirements.txt
├── .pre-commit-config.yaml
├── .gitignore
├── README.md
└── LEARNING_ROADMAP.md                    # rencana belajar pribadi
```

## Cara Menjalankan

```bash
pip install -r requirements.txt
jupyter notebook notebooks/SupermarketCustomer.ipynb
```

CSV-nya **tab-separated** (`sep="\t"`). Notebook dirancang untuk dijalankan
top-to-bottom dalam satu kali jalan dan menghasilkan
`data/cleaned_supermarket_data.csv` berisi fitur hasil rekayasa dan label
segmen.

## Keterbatasan

- Seluruh tanggal pendaftaran pelanggan berada dalam rentang satu tahun, jadi
  variasi `Tenure_Years` cukup terbatas.
- Target `Response` mencerminkan satu kampanye pada satu titik waktu; belum
  tentu berlaku sama untuk kampanye lain — perlu divalidasi dengan data baru
  sebelum dipakai untuk keputusan produksi.
- Segmentasi di sini bersifat deskriptif, bukan kausal — segmen merespons
  *secara berbeda*, tapi belum dibuktikan bahwa menyasar segmen tertentu
  benar-benar menyebabkan peningkatan respons.
- Tidak ada koreksi multiple-testing pada uji statistik; dengan ~13 uji dan
  alpha 0,05, ada kemungkinan kecil satu-dua hasil "signifikan" muncul karena
  kebetulan.
- Hyperparameter tuning tidak mengalahkan parameter default pada ukuran
  dataset ini (~1.700 baris train); jangan asumsikan `GridSearchCV` selalu
  membantu.

## Lisensi

Untuk keperluan edukasi.
