# Roblox Outdoor Basketball Court & Festival Night Concert Venue

Proyek map Roblox Studio terpadu yang menggabungkan **Lapangan Basket Outdoor (Streetball / Silicon PU Court)** dengan **Panggung Festival Konser Megah (ClearlyDev Festival Style)** di bawah suasana malam bulan purnama alami (*Clear Moonlit Night*).

Semua aset, pencahayaan, dan tata letak telah dioptimasi agar rapi, aman dari script berbahaya, dan nyaman dimainkan di berbagai perangkat (termasuk *low-end devices*).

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

### 2. Otomasi Jadwal Lampu Panggung (*Dual Server & Client Architecture*)
- **Script Controller**:
  - **Server-side**: `Workspace.ConcertStage.StageLightingSchedule` (mengatur atribut global `StageLightsOn` dan status dasar stage part).
  - **Client-side Animation**: `StarterPlayer.StarterPlayerScripts.StageLightShow` (mengontrol seluruh pergerakan dinamis beam moving heads, spotlight lenses, disco ball rays, visualizer LED panels, dan fog emitters di setiap frame render).
- **Mati Pagi Hari (Pukul 06:00)**:
  - Tepat pada pukul **06:00** waktu game (`ClockTime = 6.00`), sistem pencahayaan panggung dan venue otomatis **MATI**.
  - `StageLightShow` otomatis mematikan semua *SpotLight*, menyembunyikan sinar volumetrik (*BeamCore* & *BeamHalo* transparansi 1.0), mengubah material lensa menjadi plastik gelap redup, mematikan bola disko dan pantulan sinarnya, meredupkan panel LED panggung, serta mematikan pendaran lis barikade kuning. Server controller juga mematikan lampu jalan dan floodlight venue.
- **Menyala Sore/Malam Hari (Pukul 17:42)**:
  - Tepat pada pukul **17:42** waktu game (`ClockTime = 17.70`), seluruh tata lampu panggung otomatis **MENYALA** dan beranimasi penuh dengan warna berputar menyambut malam festival konser.
- **Cara Uji Coba di Roblox Studio**:
  - Script Roblox berjalan saat mode **Play (F5)** atau **Run (F8)**.
  - Saat bermain (*Play mode*), sebelum pukul 06:00 (malam/dini hari) lampu menyala. Begitu memasuki pukul 06:00 s/d 17:42 lampu otomatis mati padam.
  - Ubah waktu ke pukul 17:42 atau malam hari melalui UI jam di atas layar (atau tekan tombol `1` / gunakan remote `DNC_SetTime`) untuk melihat lampu dan sinar panggung langsung menyala dan beranimasi seketika.

### 3. Tangga Akses & Barikade Keamanan (*Access & Crowd Control*)
- **Tangga Depan Panggung**: 5 anak tangga tengah dengan pegangan tangan besi (*handrail*) dan strip keselamatan anti-slip kuning neon.
- **Tangga Samping Sayap (*Sideways Wing Stairs*)**: 2 unit tangga di sayap kiri dan kanan panggung yang menghadap dan turun menyamping (*sideways* sepanjang sumbu X) lengkap dengan *handrail* ganda dan lis kuning.
- **Barikade Konser Depan (*Stage Crowd Barricade*)**: Barikade pembatas panggung sepanjang 180 stud dengan akses jalan terbuka selebar 10 stud di ujung paling kiri dan kanan dekat pagar perimeter.
- **Lis Lampu Kuning Pagar Stage (*Stage Barricade Yellow LED Strip*)**:
  - Diambil dari **Creator Store** (*LED line*, Asset ID: `11173792680`).
  - Terbentang rapi sepanjang 180 stud di bagian depan pagar/barikade panggung menghadap area lapangan.
  - Modul lampu neon kuning hangat (*warm golden yellow*) dengan lis rim emas continuous dan pendaran cahaya lembut ke arah lantai.

### 4. Lapangan Basket Outdoor (*Creator Store Regulation Hoops*)
- **Lantai Silicon PU Dua Warna**: Permukaan lapangan outdoor dengan kombinasi hijau (*vivid green*) dan merah terakota (*terracotta key lane & border*) serta garis marka putih presisi.
- **Ring Basket Resmi Creator Store (*Outdoor Standing Basketball Hoops*)**:
  - Model: `Basketball Hoop (Standing)` karya **Pulsarnova** (Asset ID: `829830744`).
  - **Tinggi Regulasi 10 Kaki**: Tinggi rim 10 kaki sesungguhnya (*life-sized 10 ft rim height* / ~11.15 stud dari lantai), proporsional sempurna dengan avatar karakter Roblox.
  - **Papan Pantul Kaca Transparan (*Tempered Glass Backboard*)**: Dilengkapi garis tepi putih (*white border outline*) dan kotak target bidik (*inner target square*) presisi.
  - **Ring Breakaway Oranye & Jaring Bersih**: Ring baja oranye dengan pegas redam kejut (*springbox*) dan jaring rajut putih rapi (*braided net*) tanpa bola yang tersangkut.
  - **Tiang Cantilever Baja & Bantalan Pelindung**: Rangka baja hitam kokoh dengan bantalan pengaman tiang (*protective pole padding*) hitam beraksen lis kuning neon venue.
  - **Presisi Sumbu Lapangan**: Kedua ring diposisikan simetris tepat pada sumbu tengah area tembakan bebas (*key lane* di `Z = 30.0`), tiang berada di luar garis *baseline* sehingga pemain leluasa berlari dan melakukan *layup/dunk*.

### 5. Sistem Pencahayaan (Roblox Creator Store)
- **Lampu Jalan / Taman Klasik (*Venue Street Lamps*)**:
  - Diambil dari Creator Store (*FREE Park Lamp Post - Low Poly*, Asset ID: `80571451992936`).
  - Tiang lampu bergaya lentera klasik hitam elegan dengan bohlam neon berpijar kuning hangat (*warm PointLight*).
  - Sebanyak 8 unit diposisikan secara presisi di sepanjang jalur pejalan kaki (*walkway*) dan area santai (*lounge*) di luar garis lapangan basket sehingga **tidak menghalangi permainan**.
- **Lampu Sorot Stadion (*Stadium Floodlight Towers*)**:
  - Diambil dari Creator Store (*Stadium Light Floodlight Pole*, Asset ID: `114148587965801`), dibersihkan sepenuhnya dari script berbahaya.
  - 4 Menara tiang lampu sorot tinggi di 4 sudut luar arena dengan 4 panel *SpotLight* kuat menerangi seluruh venue secara merata.
- **Lampu Area Spawn & Gerbang Masuk**:
  - Tetap dipertahankan orisinal di luar gerbang utama (`StreeetLamp` & `EntranceBollard`) untuk menyambut pemain saat pertama kali masuk.

### 6. Suasana Malam Alami (*Clear Moonlit Night Atmosphere*)
- **Bulan Purnama Besar**: Diameter sudut bulan diperbesar (`MoonAngularSize = 22`) menerangi arena secara alami tepat di atas area ring basket.
- **Pencahayaan Natural Bersih & Kering**:
  - Warna ambient malam keperakan lembut (`OutdoorAmbient = 65, 75, 100`, `Brightness = 1.3`).
  - Permukaan lantai dan lapangan bersih dan kering (`Reflectance = 0`), bebas cuaca hujan maupun genangan air.
  - Kabut malam lembut di kejauhan (`Atmosphere Haze = 2.0`, `Density = 0.28`).
- **Pagar Keliling Berlis Lampu**: Pagar keliling 200x200 stud dengan strip LED neon kuning hangat di sepanjang rel atas pagar.

---

## 📁 Struktur Direktori Repository

```text
roblox-night-concert-basketball/
├── place/
│   └── Auralis_FestivalVenue.rbxl   # File binary project Roblox Studio (.rbxl)
├── src/
│   ├── client/
│   │   ├── StageLightShow.client.luau        # Animasi lampu panggung, moving heads, beams, LED, disco ball
│   │   └── ClockClient.client.luau           # Client UI jam, cuaca, & sync waktu
│   ├── server/
│   │   ├── StageLightingSchedule.server.luau # Otomasi jadwal lampu (06:00 OFF, 17:42 ON)
│   │   └── DayNightServer.server.luau         # Siklus waktu 24 jam & remote controller
│   └── BuildEnvironment.luau                 # Script Luau konfigurasi lingkungan & sinkronisasi venue
├── .gitignore                                 # Filter file sementara Roblox/OS
└── README.md                                  # Dokumentasi lengkap proyek
```

---

## 🚀 Cara Menggunakan & Menjalankan

### Opsi A: Membuka File Place Langsung di Roblox Studio
1. Buka aplikasi **Roblox Studio**.
2. Klik **File** > **Open from Disk...**
3. Pilih file `place/Auralis_FestivalVenue.rbxl`.
4. Seluruh venue festival konser, jadwal otomasi lampu panggung, lapangan basket, tata cahaya, dan panggung sudah langsung siap dimainkan atau diedit.

### Opsi B: Sinkronisasi Tata Cahaya & Lingkungan via Command Bar
Jika Anda ingin menerapkan ulang konfigurasi tata cahaya malam cerah dan pembersihan cuaca ke place lain:
1. Buka place target di **Roblox Studio**.
2. Buka tab **View** > aktifkan **Command Bar**.
3. Buka file `src/BuildEnvironment.luau`, salin seluruh kodenya, tempel (*paste*) ke Command Bar, lalu tekan **Enter**.

---

## 📌 Catatan Versi & Status
- **Roblox Cloud Place ID**: `127890182229967` (Place: *Auralis*, Universe: `10776916530`)
- **Cloud Version**: Version 65 (Tersimpan aman di Roblox Cloud)
