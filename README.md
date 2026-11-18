# Auralis: Outdoor Basketball Court & Festival Night Concert Venue

Proyek map Roblox Studio terpadu yang menggabungkan **Lapangan Basket Outdoor (Streetball / Silicon PU Court)** dengan **Panggung Festival Konser Megah (ClearlyDev Festival Style)** di bawah suasana malam konser festival yang memukau.

Semua aset, pencahayaan, UI inventori, sistem level, dan performa panggung telah dikalibrasi agar rapi, aman, realistis, dan optimal di berbagai perangkat (termasuk *mobile* dan *low-end devices*).

---

## 🌟 Fitur Utama Proyek

### 1. Layar LED Ticker Berjalan (*Scrolling Marquee Display*)
- **Teks Berjalan Seamless**: Menampilkan tulisan berjalan **`• Selamat datang AURALISM • Selamat datang AURALISM •`** yang bergeser ke kiri secara halus dan mulus (*infinite loop 60 FPS*) tanpa jeda atau patahan.
- **3 Titik Layar Sinkron**:
  1. **Header Atap Panggung Depan (*Stage Front Roof Header*)**: Membentang 100 stud di fascia atas panggung, terlihat jelas dan megah dari seluruh area lapangan basket maupun titik spawn.
  2. **Meja Depan DJ (*DJ Booth Front Desk Panel*)**: Panel display futuristik di bagian depan meja DJ, berada tepat di bawah lengkungan arch portal dan bar visualizer warna-warni.
  3. **Bibir Depan Panggung (*Stage Front Apron Ribbon*)**: Layar ribbon horizontal sepanjang 68 stud di bibir depan dek panggung menghadap penonton.
- **Visual LED Emissif**: Menggunakan `SurfaceGui` berteknologi emissif (`LightInfluence = 0` dan `Brightness = 3.0`) dengan frame hitam metalik dan lis neon pendar yang berubah dinamis mengikuti ritme palet warna konser.

### 2. Tata Cahaya Halus & Efek Sentrong Volumetrik Realistis
- **Sentrong Alami (*Volumetric Light Beams*)**:
  - Garis-garis balok silinder neon padat yang kaku telah digantikan dengan 32 unit objek `Beam` panggung volumetrik berteknologi **Additive Blending (`LightEmission = 1`)** dan tekstur gradasi ber-alpha halus (`rbxassetid://2382169264`).
  - Efek sinar kerucut memudar secara bertahap ke udara malam (*Transparency: 0.40 di pangkal lensa $\rightarrow$ 0.78 di tengah $\rightarrow$ 1.0 di ujung kerucut*), menghasilkan efek *haze/god rays* konser nyata tanpa memotong pandangan pemain.
- **Pencahayaan Moving Heads & SpotLight**:
  - Menggunakan `SpotLight` berdispersi alami (Angle 46°, Brightness 2.2, Range 65 studs) yang menyinari lantai dan area panggung secara proporsional.
  - Lensa lampu berpendar lembut (`Neon` dengan transparansi optik) tanpa silau berlebih.
- **Bola Disko Gantung (*Suspended Mirror Disco Ball*)**: Tergantung presisi di tengah panggung dengan rotasi halus dan pendaran `PointLight` ambient yang berkilau di udara malam.
- **Jadwal Otomatis Pagi / Malam**:
  - **Mati Pagi Hari (Pukul 06:00)**: Seluruh lampu sorot, sentrong, moving heads, dan layar marquee otomatis padam saat matahari terbit.
  - **Menyala Sore/Malam (Pukul 17:42)**: Seluruh tata lampu dan layar panggung otomatis menyala dan menari dinamis menyambut malam festival.
  - **Waktu Awal Game**: Disetel ke pukul **20:00 (malam festival)** agar atmosfer konser langsung aktif saat pemain bergabung.
- **Penghapusan Efek Lingkaran Spawn**: Efek ForceField lingkaran cahaya putih saat pemain spawn telah dihilangkan bersih (`Duration = 0` + auto-destroy).

### 3. UI Inventori Dock Minimalis & Animasi Tas
- **Desain Modern Minimalis**: Terletak di tengah bawah layar dengan gaya charcoal transparan berestetika tinggi (ikon popcorn telah dihilangkan).
- **Default Ter-Hide**: Inventori otomatis dalam kondisi ter-hide saat pemain pertama kali masuk game.
- **Animasi Buka/Tutup (*Collapse & Expand*)**:
  - Saat ditutup (klik tombol mata 👁), slot inventori berkumpul secara dinamis ke tengah dan diringkas menjadi satu icon tas minimalis di tengah bawah layar.
  - Saat dibuka (klik tombol tas 🎒), slot kembali memekar mulus ke posisi horizontal aslinya.
- **Interaksi Hover & Mobile Touch**:
  - Tombol tas ter-hide berwarna normal transparan saat *idle*.
  - Ketika kursor mouse diarahkan (*hover*) atau tombol disentuh (*mobile touch/tap*), tombol tas seketika berubah warna menjadi **MERAH**.
  - Warna kembali ke tema normal saat kursor bergeser menjauh.
- **Proteksi Hotkey 1, 2, 3**: Hotkey pemanggil item otomatis diblokir saat inventori dalam kondisi ter-hide, sehingga pemain harus membuka inventori terlebih dahulu sebelum dapat mengeluarkan item.

### 4. Sistem Level Durasi Bermain & Nametag Kepala
- **Progresi Waktu Bermain**: Level bertambah **1 level setiap 10 menit (600 detik)** bermain di dalam map tanpa ada batas level (*infinite level progression*).
- **Penyimpanan Permanen (Roblox DataStore)**:
  - Waktu bermain dan level pemain tersimpan otomatis secara permanen ke `DataStoreService` (`PlayerLevelPlaytime_v2`).
  - Tidak reset ketika pemain keluar atau server berganti.
  - Menggunakan `UpdateAsync` dengan retry loop 3x, auto-save periodik setiap 30 detik, dan handler `BindToClose` untuk pencegahan kehilangan data saat server shutdown.
- **Nametag Billboard Di Atas Kepala**:
  - Menampilkan nama akun pemain secara jelas di atas kepala karakter.
  - Dilengkapi label status VIP dan Level saat ini: `[NamaPlayer]` baris pertama, dan `VIP | LVL [X]` baris kedua.

### 5. Karakter & Kalibrasi Pergerakan
- **Kecepatan Berjalan Proporsional**: Kecepatan default berjalan diatur ke **0.8x** (12.8 studs/detik) untuk pergerakan realistis dan santai di venue konser.
- **Stabilisasi Aksesoris Dual Glowstick**: Skrip pengubah kecepatan bawaan glowstick telah dinonaktifkan sehingga kecepatan jalan tetap konstan di 12.8 studs/detik saat memegang glowstick neon.
- **Kamera Third-Person Terkunci**: Jarak zoom kamera dibatasi proporsional (`MinZoomDistance = 8`, `MaxZoomDistance = 35 studs`).

---

## 📁 Struktur Berkas Proyek

```text
roblox-night-concert-basketball/
├── place/
│   └── Auralis_FestivalVenue.rbxl          # File map tempat Roblox Studio
├── src/
│   ├── client/
│   │   ├── StageLightShow.client.luau      # Tata lampu panggung, sentrong volumetrik & marquee ticker
│   │   ├── InventoryUI.client.luau         # UI inventori dock, animasi tas & proteksi hotkey
│   │   ├── ClockClient.client.luau         # Sinkronisasi jam & UI waktu client
│   │   └── MaterialFootsteps.client.luau   # Efek suara langkah kaki sesuai material tanah
│   ├── server/
│   │   ├── LevelAndNametagSystem.server.luau # Sistem level waktu (10 mnt), DataStore & nametag
│   │   ├── DayNightServer.server.luau      # Siklus server siang & malam
│   │   └── StageLightingSchedule.server.luau # Controller jadwal global lampu panggung
│   └── BuildEnvironment.luau               # Skrip pembangun geometri arena & panggung
├── InventoryUI.lua                         # Standalone script UI inventori (mudah di-copy)
├── LevelAndNametagSystem.lua               # Standalone script level & nametag (mudah di-copy)
├── MaterialFootsteps.lua                   # Standalone script suara langkah
├── push_to_github.bat                      # Script otomatis 1-klik upload ke GitHub (CMD)
├── upload_to_github.ps1                    # Script otomatis upload ke GitHub (PowerShell)
├── .gitignore                              # Konfigurasi pengabaian file sampah & cache
└── README.md                               # Dokumentasi lengkap proyek
```

---

## 🚀 Panduan Mengunggah ke GitHub

### Cara 1: Menggunakan Script Otomatis (Paling Mudah)
1. Buka folder proyek di Windows Explorer:
   `C:\Users\Haidar\.gemini\antigravity\scratch\roblox-night-concert-basketball`
2. Klik ganda berkas **`push_to_github.bat`**.
3. Jika Git belum terpasang, script akan otomatis menawarkan instalasi via `winget` (cukup tekan `Y`).
4. Masukkan pesan commit dan URL repository GitHub Anda saat diminta.
5. Selesai! Seluruh proyek akan langsung ter-upload ke branch `main`.

---

### Cara 2: Menggunakan PowerShell
Buka PowerShell di dalam folder proyek, lalu jalankan:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\upload_to_github.ps1
```

---

### Cara 3: Menggunakan Command Line Manual Git
Jika Anda lebih suka menjalankan perintah git satu per satu di terminal:

```bash
# 1. Inisialisasi git repository
git init
git branch -M main

# 2. Tambahkan semua berkas ke git staging
git add .

# 3. Buat commit pertama
git commit -m "Initial commit: Auralis Concert Venue with Marquee LED, Volumetric Lights, Inventory Dock and Level System"

# 4. Hubungkan ke repository GitHub Anda (ganti URL di bawah dengan repository Anda)
git remote add origin https://github.com/username/nama-repository-anda.git

# 5. Unggah ke GitHub
git push -u origin main
```

---

### Cara 4: Menggunakan GitHub Desktop (Tanpa Terminal)
1. Unduh dan buka **[GitHub Desktop](https://desktop.github.com/)**.
2. Pilih menu **File** > **Add Local Repository...** (atau tekan `Ctrl + O`).
3. Pilih folder:
   `C:\Users\Haidar\.gemini\antigravity\scratch\roblox-night-concert-basketball`
4. Jika muncul peringatan *"This directory does not appear to be a Git repository"*, klik **create a repository**.
5. Klik **Publish repository** di bagian atas untuk mengunggahnya langsung ke akun GitHub Anda.

---

## ⚙️ Persyaratan Sistem & Catatan Developer

1. **Enable Studio Access to API Services (DataStore)**:
   - Agar sistem level dapat menyimpan data saat sesi uji coba di Studio, aktifkan opsi API di:
     `Home` > `Game Settings` > `Security` > centang **Enable Studio Access to API Services** > klik `Save`.
2. **Roblox Studio Version Persistence**:
   - Seluruh perubahan panggung, sentrong volumetrik, dan layar teks berjalan telah tersimpan di **Roblox Cloud (Team Create Version 96)**.
   - Anda juga dapat memperbarui file lokal `.rbxl` kapan saja melalui `File` > `Save to File As...`.
