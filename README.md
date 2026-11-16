# Roblox Outdoor Basketball Court & Festival Night Concert Venue

Proyek map Roblox Studio terpadu yang menggabungkan **Lapangan Basket Outdoor (Streetball / Silicon PU Court)** dengan **Panggung Festival Konser Megah (ClearlyDev Festival Style)** di bawah suasana malam bulan purnama alami (*Clear Moonlit Night*).

Semua aset, pencahayaan, dan tata letak telah dioptimasi agar ringan, rapi, dan nyaman dimainkan di berbagai perangkat (termasuk *low-end devices*).

---

## 🌟 Fitur Utama Proyek

### 1. Panggung Festival Megah (*Festival Stage Rig*)
- **Rangka Truss Perak/Putih Kokoh**: 4 menara box truss tinggi dengan struktur balok atap X-cross ganda.
- **Bola Disko Gantung Raksasa (*Suspended Mirror Disco Ball*)**: Tergantung presisi di tengah panggung dengan pantulan cahaya berkilau.
- **Portal Lengkung Retro Rainbow**: Backdrop lengkung dengan garis spektrum warna retro TV pattern (Merah, Oranye, Kuning, Hijau, Cyan, Biru, Magenta).
- **Dual Screen Matrix LED Digital**: Panel matriks visualizer LED kotak-kotak biru/cyan di sisi kiri dan kanan panggung.
- **Meja Konsol DJ Putih Melengkung Modern**: Konsol DJ putih futuristik minimalis lengkap dengan CDJ, mixer, dan laptop performa.
- **Tenda Festival Kru / VIP (*Canopy Tent*)**: Tenda kanopi acara putih di sisi samping panggung.
- **Sistem Tata Suara & Lighting**: Menara speaker gantung ganda (*Line Array*), barisan *subwoofer* depan, monitor panggung, serta jajaran lampu panggung *moving heads*.
- **Efek Asap Panggung Ringan (*Optimized Low-Density Smoke/Haze*)**: Asap panggung telah dikalibrasi agar tetap memberikan atmosfer konser tanpa membebani performa perangkat (*potato/low-end friendly*).

### 2. Tangga Akses & Barikade Keamanan (*Access & Crowd Control*)
- **Tangga Depan Panggung**: 5 anak tangga tengah dengan pegangan tangan besi (*handrail*) dan strip keselamatan anti-slip kuning neon.
- **Tangga Samping Sayap (*Sideways Wing Stairs*)**: 2 unit tangga di sayap kiri dan kanan panggung yang menghadap dan turun menyamping (*sideways* sepanjang sumbu X) lengkap dengan *handrail* ganda dan lis kuning.
- **Barikade Konser Depan (*Stage Crowd Barricade*)**: Barikade pembatas panggung sepanjang 180 stud dengan akses jalan terbuka selebar 10 stud di ujung paling kiri dan kanan dekat pagar perimeter.

### 3. Lapangan Basket Outdoor (*Decathlon B900 NBA Style*)
- **Lantai Silicon PU Dua Warna**: Permukaan lapangan outdoor dengan kombinasi hijau (*vivid green*) dan merah terakota (*terracotta key lane & border*) serta garis marka putih presisi.
- **Ring Basket Decathlon Tarmak B900 NBA**:
  - Tiang penopang baja hitam kokoh dengan sistem lengan *cantilever*.
  - Tabung silinder gas-spring pneumatik dengan tuas rilis merah (*height adjustment mechanism*).
  - Papan pantul akrilik bening melengkung (*rounded acrylic backboard*) dengan lis dan target bidik putih.
  - Ring basket breakaway baja oranye dengan pegas redam kejut dan jaring putih bersih (*bersih tanpa bola statis yang tersangkut*).

### 4. Suasana Malam Alami (*Clear Moonlit Night Atmosphere*)
- **Bulan Purnama Besar**: Diameter sudut bulan diperbesar (`MoonAngularSize = 22`) menerangi arena secara alami.
- **Pencahayaan Natural Bersih & Kering**:
  - Warna ambient malam keperakan lembut (`OutdoorAmbient = 65, 75, 100`, `Brightness = 1.3`).
  - Permukaan lantai dan lapangan bersih dan kering (`Reflectance = 0`), bebas cuaca hujan maupun genangan air.
  - Kabut malam lembut di kejauhan (`Atmosphere Haze = 2.0`, `Density = 0.28`).
- **Pagar Keliling & Lampu Jalan**:
  - Pagar keliling 200x200 stud dengan strip LED neon kuning hangat di sepanjang rel atas pagar.
  - Barisan tiang lampu jalan klasik dengan lentera berpijar kuning hangat di sepanjang area jalan.
  - Titik spawn pemain berada di luar gerbang utama dengan trotoar paving dan pembatas bollard.

---

## 📁 Struktur Direktori Repository

```text
roblox-night-concert-basketball/
├── place/
│   └── Auralis_FestivalVenue.rbxl   # File binary project Roblox Studio (.rbxl)
├── src/
│   └── BuildEnvironment.luau        # Script Luau konfigurasi lingkungan & sinkronisasi venue
├── .gitignore                       # Filter file sementara Roblox/OS
└── README.md                        # Dokumentasi lengkap proyek
```

---

## 🚀 Cara Menggunakan & Menjalankan

### Opsi A: Membuka File Place Langsung di Roblox Studio
1. Buka aplikasi **Roblox Studio**.
2. Klik **File** > **Open from Disk...**
3. Pilih file `place/Auralis_FestivalVenue.rbxl`.
4. Seluruh venue festival konser, lapangan basket, tata cahaya, dan panggung sudah langsung siap dimainkan atau diedit.

### Opsi B: Sinkronisasi Tata Cahaya & Lingkungan via Command Bar
Jika Anda ingin menerapkan ulang konfigurasi tata cahaya malam cerah dan pembersihan cuaca ke place lain:
1. Buka place target di **Roblox Studio**.
2. Buka tab **View** > aktifkan **Command Bar**.
3. Buka file `src/BuildEnvironment.luau`, salin seluruh kodenya, tempel (*paste*) ke Command Bar, lalu tekan **Enter**.

---

## 📌 Catatan Versi & Status
- **Roblox Cloud Place ID**: `127890182229967` (Place: *Auralis*, Universe: `10776916530`)
- **Cloud Version**: Version 42 (Tersimpan aman di Roblox Cloud)
