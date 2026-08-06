# Roadmap Belajar Data Analyst — 2026

Rencana belajar pribadi untuk membawa portofolio ini dari level *bootcamp*
ke level *siap kerja*. Diurutkan berdasarkan dampaknya ke deskripsi
pekerjaan Data Analyst tipikal 2026.

---

## 1. SQL

Belum ada implementasi SQL di repo ini. Sebelumnya sempat ada folder `sql/`
(pakai DuckDB), tapi dihapus karena isinya dibuat lewat sesi AI, bukan hasil
belajar sendiri — daripada punya kode yang tidak bisa dijelaskan saat
interview, lebih baik dibangun ulang dari nol saat sudah benar-benar
menguasainya. Rencana:

- **Latihan dulu di soal nyata**, bukan langsung ke data sendiri:
  [DataLemur](https://datalemur.com), [StrataScratch](https://www.stratascratch.com),
  LeetCode database. Target 30 soal medium+ sebelum mulai melamar kerja.
- **Topik lanjutan:** recursive CTE, `LAG`/`LEAD`, `PERCENTILE_CONT`,
  pivot/unpivot, query optimization (`EXPLAIN`).
- **Baru setelah itu**, tulis ulang analisis project ini dalam SQL murni
  (DuckDB atau Postgres) — dengan tangan sendiri, supaya setiap query bisa
  dijelaskan baris demi baris kalau ditanya di interview.

## 2. Statistik — lebih dari sekadar p-value

Sudah dipakai Cohen's *d* dan Cramér's *V* untuk effect size (bagus).
Selanjutnya:

- **Asumsi tiap uji** yang dijalankan — tulis di markdown *sebelum*
  menjalankan ujinya. (Ini akan ditanya di interview.)
- **Uji non-parametrik** (Mann-Whitney, Kruskal-Wallis) untuk data yang
  miring (skewed) — pelajari dulu konsepnya sebelum dipakai di project ini.
- **Koreksi multiple-testing** (Bonferroni, Benjamini–Hochberg) — kapan
  perlu dipakai dan kenapa.
- **A/B testing**: sample size, power, MDE, jebakan sequential testing.
  Baca: Kohavi, Tang & Xu, *Trustworthy Online Controlled Experiments*.

## 3. ML untuk analyst

Sudah ada klasifikasi (Logistic Regression + Random Forest) dan clustering
(K-Means) di portofolio ini, lengkap dengan cross-validation dan
hyperparameter tuning. **Penting:** pastikan kamu benar-benar bisa jelaskan
tiap bagian ini kalau ditanya — kenapa Logistic Regression vs Random Forest,
apa itu ROC-AUC/PR-AUC, kenapa `class_weight="balanced"`, apa yang dilakukan
`GridSearchCV`. Selanjutnya:

- **Model interpretation** (SHAP dan sejenisnya) — sengaja belum dipakai di
  project ini sampai benar-benar dipahami. Pelajari konsepnya dulu secara
  terpisah sebelum ditambahkan ke portofolio.
- **Kalibrasi probabilitas** — apakah probabilitas yang diprediksi model
  benar-benar cocok dengan tingkat kejadian yang diamati? Topik lanjutan,
  pelajari setelah percaya diri dengan ROC-AUC/PR-AUC.
- **Imbalanced learning**: saat ini cuma pakai `class_weight="balanced"`.
  Coba pelajari SMOTE dan bandingkan — termasuk kapan *sebaiknya tidak*
  dipakai.
- **Satu project regresi**: prediksi outcome kontinu (harga, demand,
  churn-time). Saat ini baru ada satu project klasifikasi.

## 4. Visualisasi & BI

Chart di notebook sudah cukup fungsional. Kerja produksi butuh lebih dari itu.

- **Dashboard**: bangun satu dashboard Tableau Public atau Power BI
  sungguhan dari dataset ini, dan tautkan link yang benar-benar aktif di
  README — bukan cuma badge.
- **Pemilihan chart**: baca Cole Knaflic, *Storytelling with Data* — kapan
  pakai chart apa, apa yang perlu dibuang.
- **Plotly / Altair**: chart interaktif di dalam notebook untuk stakeholder.

## 5. Storytelling

Recruiter biasanya cuma menghabiskan ~30 detik untuk satu portofolio. Setiap
project butuh:

- ~~Ringkasan eksekutif satu paragraf di atas~~ ✅ sudah ada — apa datanya,
  jadi apa (so what), aksi apa selanjutnya (now what).
- **Temuan dengan angka**, bukan kata sifat. "Decile teratas merespons pada
  3,6× baseline" lebih baik daripada "segmen bernilai tinggi merespons jauh
  lebih banyak".
- ~~Bagian keterbatasan yang jujur~~ ✅ sudah ada — cara tercepat untuk
  terlihat senior.

## 6. Kerapian engineering (engineering hygiene)

- ~~Reproducibility: `requirements.txt`, versi di-pin, satu perintah untuk
  jalan.~~ ✅ sudah ada — semua package di-pin ke versi yang sudah diuji.
- ~~Struktur folder: `data/`, `notebooks/`.~~ ✅ sudah ada.
- ~~Pre-commit hooks: `ruff`.~~ ✅ sudah ada (`.pre-commit-config.yaml`).
  **Sengaja tidak pakai `nbstripout`**: itu akan menghapus output notebook
  sebelum commit, artinya chart dan hasil analisis tidak akan terlihat saat
  orang membuka notebook di GitHub — trade-off yang buruk untuk portofolio
  yang memang dibuat untuk *dibaca*, bukan cuma dijalankan.
- **Version control**: commit yang bermakna, branch per fitur, deskripsi PR
  yang menjelaskan *kenapa*, bukan cuma *apa*.
- **Virtual environment**: `venv` atau `uv` — jangan pernah `pip install` ke
  system lagi.

## 7. Keragaman domain

Recruiter mencari *range*. Setelah project ini (retail/marketing), bangun
satu project di masing-masing dua domain lain:

- **Finance / fraud** — class imbalance plus regulatory framing.
- **Operations / logistics** — time series dan forecasting.
- **Product analytics** — funnel analysis, cohort retention, A/B test readout.

## 8. Komunikasi & soft skill

- **Baca ulang** analisismu keras-keras dalam bahasa yang sederhana. Kalau
  ada kalimat yang isinya jargon kosong, tulis ulang.
- **Latihan mock interview** dengan teman atau lewat [Pramp](https://pramp.com).
- **Tulis satu blog post pendek** per project — walau cuma di Medium/dev.to.
  Kebiasaan menulis memaksa kita berpikir lebih jelas.

---

## Jadwal 90 hari yang disarankan

| Minggu | Fokus | Deliverable |
|---|---|---|
| 1–2 | Dasar SQL + window function | 20 soal terselesaikan di DataLemur |
| 3–4 | Implementasikan ulang project ini dalam SQL, dengan tangan sendiri | Query SQL yang bisa kamu jelaskan sepenuhnya |
| 5–6 | Teori A/B testing + project A/B simulasi | Notebook + tulisan |
| 7–8 | Project forecasting time-series (dataset baru) | Repo dengan README, model, dashboard |
| 9–10 | Bangun dashboard Tableau/Power BI sungguhan di dataset ini | Link aktif di README |
| 11–12 | Poles ketiga project: storytelling, README, blog post | Tiga portofolio siap dipakai melamar |

## Pendapat jujur

Bagian modeling (Logistic Regression, Random Forest, cross-validation,
hyperparameter tuning) dan segmentasi (K-Means) di project ini sudah cukup
matang secara teknis — tapi kamu sendiri yang perlu memastikan bisa
menjelaskan semuanya dengan lancar, karena itu yang akan ditanya di
interview, bukan cuma "bisa jalan atau tidak". SHAP, kalibrasi probabilitas,
dan SQL companion sengaja **belum** ditambahkan lagi sampai benar-benar
dipelajari dan dikuasai — lebih baik portofolio yang lebih sederhana tapi
100% bisa dipertanggungjawabkan, daripada yang canggih tapi rapuh saat
ditanya lebih dalam.

Gap terbesar yang tersisa: **dashboard interaktif sungguhan** (Tableau
Public atau Power BI) dengan link aktif di README, dan **implementasi SQL**
yang dikerjakan sendiri dari nol.
