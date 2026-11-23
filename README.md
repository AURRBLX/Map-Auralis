# Auralis: Outdoor Basketball Court & Festival Night Concert Venue

Proyek map Roblox Studio terpadu yang menggabungkan **Lapangan Basket Outdoor (Streetball / Silicon PU Court)** dengan **Panggung Festival Konser Megah (ClearlyDev Festival Style)** di bawah suasana malam konser festival yang memukau.

Semua aset, pencahayaan, UI inventori, sistem level, dan performa panggung telah dikalibrasi agar rapi, aman, realistis, dan optimal di berbagai perangkat (termasuk *mobile* dan *low-end devices*).

---

## 🌟 Fitur Utama Proyek

### 1. Waktu Game Realtime & Kustomisasi Jam In-Game (1:1 Realtime Progression)
- **100% Realtime 1:1**: Waktu di dalam game berjalan presisi 1:1 (1 menit di dunia nyata = 1 menit di dalam game) tanpa percepatan buatan, baik saat mengikuti waktu nyata IP maupun saat waktu kustom dipilih!
- **Kustomisasi Waktu Bebas (Time Settings Modal)**:
  - Pemain dapat mengklik atau menekan kapsul jam digital di bagian atas layar untuk membuka panel **"Pengaturan Waktu Map"**.
  - **Tombol Preset 1-Klik**:
    - ☀️ **Siang (12:00)** — Suasana siang cerah untuk bermain basket santai.
    - 🌇 **Senja / Sunset (17:45)** — Suasana langit jingga dramatis menyambut malam.
    - 🌙 **Malam Konser (22:00)** — Suasana malam festival megah dengan lampu panggung dan sentrong menyala penuh.
    - 🌅 **Fajar (06:00)** — Suasana matahari terbit yang tenang.
    - 🌍 **Waktu Nyata (IP)** — Sinkronisasi otomatis kembali ke jam lokal perangkat & zona IP pemain.
  - **Slider & Input Manual Jam Interaktif**:
    - **Slider Track & Knob Tetap Ada**: Pemain tetap dapat menggeser bar slider secara visual dan mulus dari 00:00 hingga 23:59.
    - **Input Manual Teks (TextBox)**: Di samping label judul slider, terdapat kotak input teks modern (`JJ:MM`) yang memungkinkan pemain mengetik jam secara langsung (mendukung format `14:30`, `14.30`, `14 30`, `1430`, maupun `14`).
    - **Sinkronisasi Otomatis 2 Arah**: Mengetik jam manual langsung menggeser posisi slider bar ke waktu yang diketik, dan sebaliknya menggeser slider bar atau memilih preset tombol otomatis memperbarui teks di dalam kotak input. Input yang tidak valid akan otomatis kembali ke waktu yang sedang berjalan tanpa error.
  - **Switch Cuaca Hujan, Langit Mendung & Kabut Realistis (Creator Store Assets)**:
    - Dilengkapi sakelar toggle interaktif di dalam menu waktu (`TimeSettingsModal`).
    - **Kabut & Mist Volumetrik Realistis (Rainy Fog)**:
      - Saat hujan turun, atmosfer map perlahan berubah menjadi berkabut tebal dan syahdu (`Lighting.FogEnd` berkurang halus dari 100,000 menjadi 300, `Lighting.FogStart = 20`, `Lighting.FogColor = Color3.fromRGB(112, 122, 136)`, serta `Atmosphere.Haze` naik ke 4.0).
      - Saat hujan dimatikan, kabut berangsur-angsur memudar dan kembali jernih alami (`Lighting.FogEnd = 100000`).
    - **Pop-Up Peringatan Performa Interaktif**:
      - Saat pemain menyalakan switch hujan untuk pertama kali, muncul modal peringatan performa (**⚠️ Peringatan Performa**) yang menginformasikan bahwa partikel hujan, kabut, dan audio 3D memerlukan kinerja ekstra pada perangkat tertentu.
      - **Tombol Konfirmasi**: Pemain dapat memilih **Tidak** (sakelar batal menyala dan tetap OFF) atau **Ya, Nyalakan** (sakelar menyala dan transisi hujan dimulai).
      - **Opsi "Jangan tampilkan lagi"**: Pemain dapat mencentang checkbox ini agar pop-up peringatan performa tidak muncul lagi di masa mendatang.
    - **Transisi ON Berproses (Cinematic Staged Transition)**:
      1. *Tahap 1 (Awan Mendung Berkumpul)*: Langit mulai berawan mendung secara perlahan, suasana sejuk dan berkabut, pencahayaan meredup halus (belum ada hujan).
      2. *Tahap 2 (Rintik-Rintik Gerimis)*: Rintik gerimis mulai turun perlahan, cipratan kecil muncul di tanah, audio hujan lebat terdengar samar dari kejauhan.
      3. *Tahap 3 (Hujan Deras Penuh)*: Hujan menderas lebat menyelimuti pandangan, cipratan air ramai di lantai/tanah, volume audio penuh mantap, langit mendung tebal (*Overcast Sky*), dan kabut tebal merata.
    - **Transisi OFF Berproses (Smooth Clearing)**:
      1. *Tahap 1 (Mereda)*: Hujan deras berkurang kembali menjadi rintik-rintik ringan, volume audio mengecil.
      2. *Tahap 2 (Rintik Berhenti)*: Partikel rintik hujan dan cipratan tanah berhenti, audio memudar (*fade out*).
      3. *Tahap 3 (Mendung & Kabut Menghilang)*: Awan tebal menipis secara bertahap, kabut terangkat kembali ke jarak 100,000, skybox kembali ke langit cerah normal, dan pencahayaan kembali terang alami.
    - **Aset Creator Store Resmi**:
      - Skybox Overcast (*Creator Store ID 137070862891533*)
      - Partikel Rintik Hujan & Percikan Tanah (*Creator Store ID 8465072117*)
      - Audio Hujan Looping SFX (*Creator Store ID 9112853563*)
      - Audio Gemuruh & Gluduk Petir (*ProSoundEffects & Creator Store: 9120018411, 9120018695, 4961240438, 9120021539, 9126099928, 6734393210*)
    - **Sistem Gluduk (Sambaran Halilintar Tajam) & Gemuruh (Atmospheric Thunder Rumble)**:
      - **Audio Multi-Variant Realistis**: Menggunakan 6 variasi audio resolusi tinggi resmi dari Creator Store dan *ProSoundEffects*, dibagi menjadi kategori:
        - *Gemuruh (Distant / Rolling Thunder)*: Suara guntur berat dan bergaung panjang di langit kejauhan.
        - *Gluduk (Sharp Booming Strikes & Cracks)*: Dentuman halilintar dekat dengan retakan (*crack*) tajam yang menggelegar.
      - **Efek Kilatan Petir Ganda Sinematik (*Dual-Pulse Lightning Flash*)**:
        - Menggunakan `ColorCorrectionEffect` terisolasi (`LightningFlashEffect` di `Lighting`).
        - *Gluduk*: Memancarkan kilatan tajam berdenyut 2 kali cepat (*double flash spike*, Brightness +0.48, Contrast +0.28) tepat sebelum suara ledakan halilintar terdengar.
        - *Gemuruh*: Memancarkan pendaran halus *sheet-lightning* lembut di balik awan tebal.
      - **Efek Getaran Kamera (*Micro Camera Rumble*)**:
        - Sambaran gluduk keras menghasilkan impuls getaran kamera organik (`Humanoid.CameraOffset`) selama ~0.4 detik yang meredam halus, memberikan sensasi bobot dan kedekatan sambaran petir tanpa mengganggu kontrol pandangan pemain.
      - **Simulasi Jarak Kecepatan Suara (*Speed of Sound Delay*)**:
        - Kilatan kilat terlihat seketika (kecepatan cahaya), disusul suara gemuruh petir dengan jeda realistis 0.8s – 1.8s sesuai jarak petir di atmosfer.
      - **Siklus Storm Dinamis**:
        - Dimulai dengan 1 kali gemuruh pembuka saat awan mendung mulai berkumpul (tahap 1).
        - Saat hujan gerimis dan lebat berlangsung, siklus petir berputar otomatis setiap 10–19 detik secara acak (kombinasi 60% gemuruh jauh dan 40% gluduk dekat).
      - **Manajemen Audio & Pembersihan Total (*Clean Garbage Collection*)**:
        - Terkelola di dalam `SoundService.ThunderSoundGroup` dengan volume terkalibrasi proporsional.
        - Begitu cuaca hujan dimatikan (OFF), seluruh audio petir yang sedang aktif langsung berhenti dan dihancurkan, serta offset kamera dikembalikan ke `(0, 0, 0)` secara instan.
    - **Otomatisasi Nyala Lampu Saat Hujan (Daytime Rain Light Activation)**:
      - Di waktu siang (06:00 - 17:42) yang normalnya lampu taman, lampu jalan, lampu sorot lapangan basket, dan lampu panggung MATI, ketika **mode hujan dinyalakan**, seluruh lampu venue dan panggung secara otomatis **MENYALA** menyinari kabut dan suasana mendung gelap.
      - Begitu mode hujan dimatikan di siang hari, lampu-lampu tersebut otomatis kembali **MATI** mengikuti siklus siang cerah alami.
      - Di waktu malam (17:42 - 06:00), seluruh lampu tetap menyala normal baik saat hujan maupun cerah.
  - **Kemajuan Realtime Kontinu**: Setelah waktu dipilih, jam tidak berhenti diam, melainkan terus bergerak maju secara realtime 1:1!
- **Deteksi Regional & Timezone Otomatis**:
  - Menggunakan API `DateTime.now():ToLocalTime()` dan `LocalizationService:GetCountryRegionCode()` untuk membaca zona waktu lokal dan regional IP perangkat masing-masing pemain secara akurat.
  - Untuk wilayah Indonesia, otomatis mengenali dan menampilkan label resmi:
    - **WIB (UTC+7)** — Waktu Indonesia Barat
    - **WITA (UTC+8)** — Waktu Indonesia Tengah
    - **WIT (UTC+9)** — Waktu Indonesia Timur
  - Untuk pemain internasional, otomatis mendeteksi zona global (SGT, JST, GMT, CET, EST, PST, dsb).
- **Pencahayaan Client-Side Realistis**:
  - `Lighting.ClockTime` diatur di client sehingga posisi matahari, bulan, fajar (*sunrise*), siang (*daylight*), senja (*sunset*), dan malam berbintang (*night*) 100% cocok dengan pilihan waktu masing-masing pemain tanpa saling mengganggu.
- **UI Jam Digital Realtime Atas Layar**:
  - Kapsul jam modern di bagian atas layar menampilkan waktu digital akurat `HH:MM:SS`, ikon cuaca/fase hari (☀️/🌙/🌅/🌇), dan badge zona waktu pemain (`[WIB]` atau `[Kustom]`).

### 2. Layar LED Ticker Berjalan (*Scrolling Marquee Display*)
- **Teks Berjalan Seamless**: Menampilkan tulisan berjalan **`• Selamat datang AURALISM • Selamat datang AURALISM •`** yang bergeser ke kiri secara halus dan mulus (*infinite loop 60 FPS*) tanpa jeda atau patahan.
- **3 Titik Layar Sinkron**:
  1. **Header Atap Panggung Depan (*Stage Front Roof Header*)**: Membentang 100 stud di fascia atas panggung, terlihat jelas dan megah dari seluruh area lapangan basket maupun titik spawn.
  2. **Meja Depan DJ (*DJ Booth Front Desk Panel*)**: Panel display futuristik di bagian depan meja DJ, berada tepat di bawah lengkungan arch portal dan bar visualizer warna-warni.
  3. **Bibir Depan Panggung (*Stage Front Apron Ribbon*)**: Layar ribbon horizontal sepanjang 68 stud di bibir depan dek panggung menghadap penonton.
- **Visual LED Emissif**: Menggunakan `SurfaceGui` berteknologi emissif (`LightInfluence = 0` dan `Brightness = 3.0`) dengan frame hitam metalik dan lis neon pendar yang berubah dinamis mengikuti ritme palet warna konser.

### 3. Tata Cahaya Halus, Cincin Neon Backdrop Melengkung Ultra-Halus & Efek Sentrong Volumetrik
- **Cincin Neon Backdrop Melengkung Ultra-Halus (Anti-Patah / Tanpa Garis Poligonal)**:
  - Silinder primitif bawaan Roblox beresolusi rendah (24-facet polygon) yang sebelumnya menghasilkan tepian kasar, bergaris patah-patah, dan sambungan bersudut kaku telah diganti sepenuhnya.
  - Dilengkapi 3 lapis cincin konsentris neon melengkung halus (**Outer Ring** 96 segmen, **Middle Ring** 80 segmen, dan **Inner Ring** 64 segmen) dengan sambungan bola halus (*ball joints*) tanpa sudut patahan sama sekali.
  - Cincin berpendar lembut (*breathing neon glow*) mengikuti siklus palet warna konser (Cyan $\rightarrow$ Sky Blue $\rightarrow$ Magenta/Violet).
- **Dynamic Audio Equalizer Bar Visualizer**:
  - Bilah visualizer audio di tengah portal memiliki ujung kapsul membulat halus (`UICorner`) dengan border glow putih lembut.
  - Masing-masing bar dianimasikan bergerak dinamis di 60 FPS pada skrip client (`StageLightShow.client.luau`) mensimulasikan frekuensi ritme musik festival EDM (bass, mid, treble) yang hidup.
- **Sentrong Alami (*Volumetric Light Beams*)**:
  - Garis-garis balok silinder neon padat yang kaku telah digantikan dengan 32 unit objek `Beam` panggung volumetrik berteknologi **Additive Blending (`LightEmission = 1`)** dan tekstur gradasi ber-alpha halus (`rbxassetid://2382169264`).
  - Efek sinar kerucut memudar secara bertahap ke udara malam (*Transparency: 0.40 di pangkal lensa $\rightarrow$ 0.78 di tengah $\rightarrow$ 1.0 di ujung kerucut*), menghasilkan efek *haze/god rays* konser nyata tanpa memotong pandangan pemain.
- **Pencahayaan Moving Heads & SpotLight**:
  - Menggunakan `SpotLight` berdispersi alami (Angle 46°, Brightness 2.2, Range 65 studs) yang menyinari lantai dan area panggung secara proporsional.
  - Lensa lampu berpendar lembut (`Neon` dengan transparansi optik) tanpa silau berlebih.
- **Bola Disko Gantung (*Suspended Mirror Disco Ball*)**: Tergantung presisi di tengah panggung dengan rotasi halus dan pendaran `PointLight` ambient yang berkilau di udara malam.
- **Jadwal Otomatis Pagi / Malam**:
  - **Mati Pagi Hari (Pukul 06:00)**: Seluruh lampu sorot, sentrong, moving heads, cincin backdrop, equalizer, dan layar marquee otomatis padam saat matahari terbit di wilayah pemain.
  - **Menyala Sore/Malam (Pukul 17:42)**: Seluruh tata lampu dan layar panggung otomatis menyala dan menari dinamis menyambut malam festival.
- **Penghapusan Efek Lingkaran Spawn**: Efek ForceField lingkaran cahaya putih saat pemain spawn telah dihilangkan bersih (`Duration = 0` + auto-destroy).

### 4. UI Inventori Dock Minimalis & Animasi Tas (4 Slot dengan Bola Basket)
- **Desain Modern Minimalis**: Terletak di tengah bawah layar dengan gaya charcoal transparan berestetika tinggi (ikon popcorn telah dihilangkan).
- **Default Ter-Hide**: Inventori otomatis dalam kondisi ter-hide saat pemain pertama kali masuk game.
- **Animasi Buka/Tutup (*Collapse & Expand*)**:
  - Saat ditutup (klik tombol mata 👁), slot inventori berkumpul secara dinamis ke tengah dan diringkas menjadi satu icon tas minimalis di tengah bawah layar.
  - Saat dibuka (klik tombol tas 🎒), dock memekar mulus dengan lebar 380px menampilkan 4 slot item.
- **Interaksi Hover & Mobile Touch**:
  - Tombol tas ter-hide berwarna normal transparan saat *idle*.
  - Ketika kursor mouse diarahkan (*hover*) atau tombol disentuh (*mobile touch/tap*), tombol tas seketika berubah warna menjadi **MERAH**.
  - Warna kembali ke tema normal saat kursor bergeser menjauh.
- **4 Slot Aksesoris & Olahraga Lengkap (Hotkey 1-4)**:
  - 🏀 **Slot 1 (Hotkey 1)**: **Bola Basket** (dapat dipegang dan ditembak ke ring).
  - 🎈 **Slot 2 (Hotkey 2)**: **Balon Pesta**.
  - ✨ **Slot 3 (Hotkey 3)**: **Dual Glowstick Neon Konser**.
  - 📋 **Slot 4 (Hotkey 4)**: **Papan Kayu Custom**.

### 5. Sistem Bola Basket Personal di Inventory & Auto-Return 12 Detik
- **Bola Basket di Inventory Setiap Pemain**:
  - Bola basket tidak lagi berceceran di area spawn; kini setiap pemain otomatis memiliki tool **"Bola Basket"** di inventory masing-masing.
- **Mekanika Menembak (Power Bar & Aiming)**:
  - Saat tool Bola Basket di-equip, pemain cukup menahan klik kiri (PC) atau menahan tap layar (Mobile) untuk mengisi indikator **Power Bar**.
  - Lepaskan untuk menembak bola ke arah sudut pandang kamera (*camera aim*) dengan kurva parabola dan putaran *backspin* realistis.
- **Fitur Auto-Return 12 Detik (Otomatis Kembali ke Inventory)**:
  - Ketika bola dilempar ke lapangan dan **ditinggal lebih dari 12 detik**, bola fisik akan otomatis memudar halus (*smooth fade out*) dan **kembali secara otomatis ke dalam inventory pemain**!
  - Pemain juga dapat mengambil kembali bola lebih cepat sebelum 12 detik dengan menyentuhnya atau menekan prompt interaksi *"Ambil Bola"*.
- **Deteksi Gol & Efek Skor (+2 GOAL!)**:
  - Kedua ring basket dilengkapi sensor gol yang akurat (`ScoreSensor`).
  - Ketika bola melewati bibir ring dari atas, pemilik bola secara otomatis mendapatkan **+2 Points** pada *leaderstats* dan memunculkan efek teks melayang hijau neon `+2 GOAL! 🏀` di atas ring.

### 5. Sistem Level Durasi Bermain & Nametag Kepala
- **Progresi Waktu Bermain**: Level bertambah **1 level setiap 10 menit (600 detik)** bermain di dalam map tanpa ada batas level (*infinite level progression*).
- **Penyimpanan Permanen (Roblox DataStore)**:
  - Waktu bermain dan level pemain tersimpan otomatis secara permanen ke `DataStoreService` (`PlayerLevelPlaytime_v2`).
  - Tidak reset ketika pemain keluar atau server berganti.
  - Menggunakan `UpdateAsync` dengan retry loop 3x, auto-save periodik setiap 30 detik, dan handler `BindToClose` untuk pencegahan kehilangan data saat server shutdown.
- **Nametag Billboard Di Atas Kepala**:
  - Menampilkan nama akun pemain secara jelas di atas kepala karakter.
  - Dilengkapi label status VIP dan Level saat ini: `[NamaPlayer]` baris pertama, dan `VIP | LVL [X]` baris kedua.

### 6. Karakter & Kalibrasi Pergerakan
- **Kecepatan Berjalan Proporsional**: Kecepatan default berjalan diatur ke **0.8x** (12.8 studs/detik) untuk pergerakan realistis dan santai di venue konser.
- **Stabilisasi Aksesoris Dual Glowstick**: Skrip pengubah kecepatan bawaan glowstick telah dinonaktifkan sehingga kecepatan jalan tetap konstan di 12.8 studs/detik saat memegang glowstick neon.
- **Kamera Third-Person Terkunci**: Jarak zoom kamera dibatasi proporsional (`MinZoomDistance = 8`, `MaxZoomDistance = 35 studs`).

### 7. Sistem Anti-AFK 24/7 (Bebas AFK Tanpa Terputus Server)
- **Mengatasi Batas 20 Menit Idle Roblox**:
  - Dilengkapi arsitektur perlindungan ganda (**Dual-Layer Anti-Idle Protection**) agar pemain dapat AFK selama mungkin sesuai keinginan tanpa pernah terputus dari permainan:
    1. **Lapisan 1 (Virtual Input Simulation)**: Skrip client mendengarkan event engine `Player.Idled` dan menyimulasikan interaksi klik controller virtual (`VirtualUser`) secara senyap di background untuk me-reset idle timer seketika di tempat.
    2. **Lapisan 2 (Silent Watchdog Reconnect Loop via TeleportService)**: Watchdog inaktivitas mendeteksi jika tidak ada input fisik selama 18 menit (sebelum batas 20 menit Roblox tercapai). Server secara mulus me-refresh sesi pemain ke server yang sama, menyimpan koordinat posisi 3D (`CFrame`), level, dan status AFK tanpa memunculkan popup yang menutupi layar.
- **Status Badge AFK Responsif & Bebas Bug**:
  - Tombol **AFK** di inventori dock dapat diaktifkan kapan saja secara manual.
  - Menampilkan badge melayang elegan di bawah jam: `💤 Mode AFK Aktif • Anti-Kick 24/7`.
  - **Auto-Exit Instan**: Pemain dapat keluar dari mode AFK secara otomatis hanya dengan menggerakkan karakter (WASD di PC, virtual joystick/thumbstick di Mobile, lompat, atau menekan tombol `✕` langsung di badge).
  - Pop-up toast pengingat yang sebelumnya menutupi jam kini telah dihilangkan bersih sehingga layar selalu rapi dan bersih.

### 8. UI Pop-Up Panduan Fitur Map (Welcome Feature Overview)
- **Otomatis Muncul Saat Baru Spawn**: Begitu pemain baru pertama kali spawn di map, layar akan meredup halus dan menampilkan pop-up dialog modern berdesain *Dark Glassmorphism* dengan border pendar neon cyan.
- **Daftar 6 Fitur Utama Map**:
  1. ⏰ **Waktu Realtime & Kustomisasi Jam**: Waktu 1:1 realtime, klik jam di atas layar untuk mengubah suasana (Siang, Senja, Malam Konser, Fajar, Slider Bebas).
  2. 🎤 **Panggung Festival Megah**: Moving heads dinamis, laser sentrong volumetrik, cincin neon melengkung halus, dan visualizer equalizer audio musik.
  3. 🏀 **Lapangan Basket Outdoor**: Lapangan streetball silicon PU dengan ring basket neon dan bola basket interaktif.
  4. ⭐ **Sistem Level Waktu Bermain**: Naik 1 Level setiap 10 menit bermain dengan penyimpanan permanen DataStore & nametag overhead.
  5. 🎒 **Inventori Dock & Aksesoris**: Buka tas di bawah layar untuk menggunakan Glowstick Neon, Balon Pesta, dan Papan Kayu Custom.
  6. 💤 **Anti-AFK 24/7 (Bebas Kick)**: Bebas AFK tanpa batas waktu tanpa takut terputus oleh batasan 20 menit idle Roblox.
- **Animasi Close Super Fluid (Menyusut ke Arah Tanda ✕)**:
  - Ketika tombol **"Mulai Bermain! 🚀"** atau tombol **"✕"** diklik, kartu modal tidak sekadar memudar, melainkan **menyusut dan mengecil secara dinamis langsung menuju titik koordinat tanda silang ✕** menggunakan kurva `EasingStyle.Back` (*snappy shrink into X*) yang sangat halus dan memuaskan.
  - Skala dimensi kartu otomatis menyesuaikan ukuran layar perangkat (**PC, Tablet, maupun Mobile Smartphone**).
- **Tombol Menu Fitur di Pojok Kanan Atas**:
  - Tombol pembuka panduan **`✨ Menu Fitur`** kini diposisikan rapi di **pojok kanan atas layar**, sehingga tampilan sisi kiri tetap leluasa dan pemain dapat membuka kembali jendela panduan ini kapan saja dengan sekali klik.

### 9. UI Profil & Interaksi Pemain Interaktif (Hangout Card Sesuai 2 Referensi Gambar)
- **Desain Ringkas & Scrollable (Gabungan Sempurna 2 Gambar Referensi)**:
  - Menu berukuran ringkas (`265x345 px`) dengan latar kaca gelap elegan (*dark translucent glass*), sudut membulat (*rounded corners* 18px), dan garis tepi putih halus (*UIStroke*).
  - Dilengkapi efek **Highlight Kontur Putih Bersih** (`Highlight` AlwaysOnTop) di sekeliling tubuh karakter pemain target saat menu terbuka (persis seperti visual di gambar referensi).
- **Pinned Header Bersih & Animasi Fluid Shrink into ✕**:
  - ✕ **Tombol Tutup (Close)**: Tombol silang elegan di pojok kanan atas dengan efek sorot (*hover*) dan animasi tekan (*press feedback*).
  - 🎯 **Animasi Fluid Menutup ke Arah Tanda ✕**: Ketika tombol ✕ diklik, modal tidak sekadar menghilang atau memudar biasa, melainkan **menyusut dan meluncur langsung menuju titik koordinat tanda silang ✕** (*snappy fluid shrink into close button* menggunakan `EasingStyle.Back`), memberikan transisi yang sangat mulus dan memuaskan.
  - 👁️ **Header Bersih Tanpa Ikon Mata**: Ikon mata di sisi kiri telah dihilangkan sepenuhnya sehingga bagian atas kartu tampak lebih rapi, minimalis, dan terfokus.
- **Tampilan Bagian Atas Profil (Scroll Atas)**:
  - 🧍 **Foto Avatar Full-Body Resmi Berpose**: Menampilkan pose 3D avatar asli karakter (`rbxthumb://type=Avatar&id=...&w=420&h=420`) berlatar transparan bersih di tengah kartu.
  - 🏷️ **DisplayName & @Username**: Nama tampilan dicetak tebal putih dan `@username` abu-abu elegan di bawahnya.
  - 👥 **Statistik Koneksi & Pengikut**: Menampilkan ringkasan status pertemanan/koneksi `[X] Koneksi • 0 Pengikut • 0 Pengikut`.
  - ❤️ **Tombol Suka Interaktif (`[Count] Suka`)**:
    - Tombol kapsul interaktif bersanding di sebelah nama pemain.
    - Dilengkapi ikon hati merah ❤️ yang berdenyut (*heartbeat tween*) saat diklik.
    - Sinkronisasi realtime ke server melalui `LikePlayerRemote` dan atribut `ProfileLikes` dengan proteksi cooldown anti-spam.
- **Tampilan Bagian Bawah Menu (Scroll Bawah)**:
  - 📝 **Kotak Status Bio**: Kartu bio melengkung menampilkan status default `"Belum ada bio."` atau bio kustom pemain jika diatur.
  - **5 Tombol Aksi Vertikal**:
    1. 🏃 **Bawa**: Menggendong atau membawa pemain terdekat (jarak < 14 stud) menggunakan `WeldConstraint`, dengan sistem lepas instan saat melompat atau diklik kembali.
    2. 🕺 **Sinkron Tarian**: Mendeteksi animasi tarian target pemain secara otomatis dan menyinkronkan gerakan tarian karakter lokal secara presisi.
    3. ➕ **Teman**: Mengirimkan permintaan pertemanan resmi Roblox langsung ke pemain bersangkutan (`PromptSendFriendRequest`).
    4. 💬 **Chat Pribadi**: Memberikan panduan cepat dan format bisikan pribadi (`/w @Username`) langsung ke kolom chat.
    5. 👁️‍🗨️ **Sembunyikan Avatar**: Menyembunyikan karakter dan nametag pemain target secara lokal jika menghalangi pandangan (dapat ditampilkan kembali dengan tombol yang sama).
- **Deteksi Interaktif 3D Multiplatform**: Bekerja mulus melalui klik mouse (PC) maupun sentuhan tap (Mobile / Tablet).

### 10. Menu Settings & Commands Terpadu (Hangout Settings Sesuai Referensi Gambar)
- **Top-Right Navigation Bar & Animasi Dropdown Menjulur Bouncing**:
  - Tombol **`Menu`** (berubah menjadi **`✕ Menu`** saat dibuka) berdampingan rapi dengan tombol **`Info!`** di pojok kanan atas layar.
  - **Animasi Buka-Tutup Menjulur (Downward Rollout with Bounce)**:
    - **Saat Terbuka**: Menu menjulur turun ke bawah dari ketinggian 0 ke 210 px dengan efek bouncing elastis (`Enum.EasingStyle.Back, Enum.EasingDirection.Out`), menampilkan item menu secara bertahap dan memikat (`ClipsDescendants = true`).
    - **Saat Ditutup**: Menu menjulur kembali dari bawah ke atas menyusut ke ketinggian 0 (`Enum.EasingStyle.Quad, Enum.EasingDirection.In`) sebelum disembunyikan.
  - Membuka dropdown vertikal berisi navigasi cepat dengan urutan terstruktur (`LayoutOrder`):
    - 1. ⚙ **Settings**: Membuka / menutup panel pengaturan dan perintah utama (dengan efek frosted blur sinematik dan animasi pop-in elastis).
    - 2. 🎵 **Music**: Membuka / menutup GUI Sistem Musik Venue (Now Playing, Playlist lagu resmi).
    - 3. 🏬 **Shop**: Toko item dan gamepass.
    - 4. 👕 **Clothing**: Akses kustomisasi pakaian dan avatar.
    - 5. 🌐 **Server**: Menampilkan statistik server (jumlah pemain, wilayah, status FPS).
    - 6. ⬡ **Support**: Menampilkan informasi bantuan dan komunitas.
- **Panel Utama SETTINGS (Animasi Bouncing Pop-in, Latar Gelap Elegan & Blur Sinematik)**:
  - 🎭 **Animasi Buka-Tutup Fluid & Elastis**: Menggunakan kombinasi `UIScale` (skala 0.82 -> 1.0) dan offset posisi dengan easing `Back, Out` saat terbuka (efek pop bouncing modern), serta menyusut halus (`Quad, In`) saat ditutup.
  - 🌫️ **Efek Blur Background Sinematik (`Lighting.SettingsBlur`)**: Saat menu Settings dibuka, latar belakang dunia 3D game secara otomatis di-blur secara halus dan sinematik (`BlurEffect.Size = 20`) dengan transisi *fade-in*. Ketika menu ditutup (baik via tombol `X` maupun klik di luar modal), efek blur memudar kembali secara bertahap ke `0` (`BlurEffect.Enabled = false`), membuat tampilan UI fokus, elegan, dan estetik.
  - 🔒 **Carry Permission**: Tombol pil interaktif dengan opsi `[EVERYONE]` / `[FRIENDS]` / `[NO ONE]` yang tersinkronisasi langsung ke server (`PlayerInteractionServer`), melindungi pemain dari digendong tanpa izin.
  - 💬 **Bubble chats**: Sakelar toggle halus ON/OFF untuk menampilkan atau menyembunyikan gelembung chat.
  - 🎵 **Community BG**: Sakelar toggle ON/OFF untuk mengatur audio/musik latar panggung festival.
  - 👤 **Hide Name**: Sakelar toggle ON/OFF untuk menyembunyikan nametag overhead semua pemain secara lokal.
  - 📷 **Kamera Game Default**: Menggunakan sudut pandang orang ketiga standar (*Third-Person Orbital Camera*) bebas di belakang karakter pemain dengan kemampuan zoom fleksibel (0.5 – 128 stud). Opsi pemilihan POV pada menu setting telah dihilangkan agar tampilan menu lebih rapi dan fokus.
  - ⚡ **GRAPHICS MODE (Low, Med, High, Ultra - Simulasi Ray Tracing)**: Segmented bar 4 opsi terurut rapi dari kiri ke kanan: `[Low | Med | High | Ultra]`. Mode grafis default disetel ke **Med (Seimbang)** sesuai standar visual & performa map:
    - **Low**: Menonaktifkan efek SSAO (`SSAO_Effect.Enabled = false`), mematikan bayangan global (`GlobalShadows = false`), Bloom/SunRays/DoF mati, dan menonaktifkan partikel untuk FPS maksimal pada perangkat spesifikasi rendah (*low-end*).
    - **Med**: Efek SSAO aktif dengan intensitas seimbang / dikurangi sedikit (`Contrast = 0.08`, `Brightness = -0.01`, `ShadowSoftness = 0.20`, `EnvironmentDiffuseScale = 0.7`) menjaga oklusi sudut objek tetap memiliki kedalaman realistis sekaligus gameplay tetap ringan & lancar (pilihan *default*).
    - **High**: Efek grafis SSAO penuh dan mendalam (`Contrast = 0.16`, `Brightness = -0.02`, `Saturation = 0.04`, `ShadowSoftness = 0.05` untuk bayangan kontak crevice yang tajam & presisi), `DepthOfField` sinematik aktif, dan seluruh partikel aktif penuh untuk visual ultra-realistis.
    - **Ultra (Simulasi Ray Tracing / RTX Look)**: Visual tingkat tertinggi yang meniru karakteristik *Ray Tracing / RTGI*:
      - **RTGI & Deep Crevice Occlusion**: `SSAO_Effect` ditingkatkan ke `Contrast = 0.22`, `Brightness = -0.02`, `Saturation = 0.05` menghasilkan penyerapan cahaya dan oklusi ambien mendalam di sudut-sudut objek & bangunan.
      - **Razor-Sharp Contact Shadows**: `Lighting.ShadowSoftness = 0.0` menghasilkan proyeksi bayangan kontak yang tajam dan presisi seperti ray-traced shadow.
      - **Optical Lens Bokeh (Depth of Field)**: `DepthOfField` sinematik (`FarIntensity = 0.16`, `FocusDistance = 25`, `InFocusRadius = 45`) dengan ketajaman penuh pada avatar pemain di latar depan.
      - **Optical Lens Flare & Anamorphic Streak**: Dilengkapi sistem *Optical Lens Flare* dinamis (`UltraLensFlareGui`) dengan garis pendaran *Anamorphic Flare Streak* horizontal dan *starburst core* optik yang menyala memukau saat kamera diarahkan ke sumber cahaya langit (matahari/bulan) serta terlindung secara akurat dari rintangan (*line-of-sight raycast obstruction*).
      - **Emissive Light Glare & Volumetric SunRays**: `Bloom.Intensity = 0.52` (`Size = 18`, `Threshold = 1.20`) untuk pendaran cahaya neon panggung & lampu sorot konser yang berkilau tajam dan kaya warna tanpa memutihkan (*bleaching*) pemandangan atau menyilaukan mata, serta `SunRays` optik aktif (`Intensity = 0.35`, `Spread = 0.85`) memancarkan sinar volumetric god-rays sinematik.
  - 💾 **Penyimpanan Permanen Pengaturan Pemain (DataStoreService)**:
    - Seluruh preferensi pemain (Carry Permission, Bubble chats, Community BG, Hide Name, Graphics Mode, status "Jangan tampilkan lagi" peringatan performa, status hujan & waktu kustom) disimpan secara permanen di server melalui DataStore `PlayerUserSettings_v1`.
    - Ketika pemain keluar dari map/game (*leave game*), pengaturan terakhir **TIDAK AKAN DI-RESET** dan akan otomatis dimuat kembali saat bergabung kembali (*rejoin*).
  - *(Catatan: Bagian Time Sync dan AFK Rejoin dihilangkan dari menu ini sesuai permintaan karena sudah memiliki sistem otomatis bawaan)*.
- **Panel Utama COMMANDS**:
  - 🔄 **Reload avatar (/re)**: Tombol `[/RE (REFRESH)]` untuk mereload karakter secara mulus tanpa kehilangan posisi bermain.
  - 🕺 **Sync dance**: Tombol `[/SYNC]` untuk otomatis mendeteksi dan menyelaraskan gerakan tarian pemain lain di sekitar.

### 11. GUI Sistem Musik Venue Auralis (Modern High-End DJ Player Style)
- **Desain Mewah Bergaya DJ Modern (AURALIS)**:
  - Mengadopsi tata letak antarmuka modern terinspirasi oleh player DJ profesional (*dark charcoal obsidian theme* `#0c0e14`, ukuran `710 x 450 px`, sudut rounded halus `UICorner = 16`, tanpa garis anomali di atas modal, lis border elegan).
  - **Identitas Eksklusif Pojok Kiri Atas**: Bertuliskan **`AURALIS`** dalam tipografi tebal (*GothamBold* putih bersih).
  - **Animasi Buka-Tutup Bouncing Pop-in**: Dilengkapi animasi transisi `UIScale` (0.82 -> 1.0) dengan easing `Back, Out` saat dibuka dan shrink-fade saat ditutup untuk pengalaman interaksi yang fluid dan elastis.
  - **Tombol Aksi Pojok Kanan Atas**: Tombol melingkar `🔄` (Sinkronisasi / Refresh state server) dan `X` (Tutup modal halus dengan animasi spring/fade).
  - **Sisi Kiri — Turntable Vinyl & Radial Spectrum Visualizer**:
    - **Piringan Hitam (*Vinyl Turntable*)**: Piringan hitam konsentris dengan alur lekukan vinyl (*grooves*) dan label tengah berputar mulus 360 derajat saat audio sedang diputar.
    - **Radial Equalizer Visualizer (44 Bilah Melingkar 360°)**: 44 bilah spektrum audio berdenyut dinamis mengelilingi piringan vinyl secara melingkar mengikuti ritme gelombang frekuensi audio DJ secara realtime di 60 FPS.
    - **Cincin Progres Berpendar (*Cyan Progress Ring*)**: Lingkaran luar cyan yang melingkari turntable sebagai indikator visual posisi musik.
    - **Penghitung Waktu Nyata (*Live Time Counter*)**: Menampilkan durasi berjalan presisi `MM:SS / MM:SS` (misal `1:07 / 3:24`) yang tersinkronisasi langsung dengan `GlobalVenueMusic.TimePosition`.
    - **Metadata Lagu**: Judul lagu tebal putih bersih (*e.g. digidi digidi hey stay in my rom dj remix*) dan subjudul genre/artis (*e.g. DJ Remix / Dugem • by DistrokidOfficial*).
    - **Tombol Kontrol Pemutar**:
      - `◀◀` **Tombol Rewind / Previous Track (Menggantikan Tombol Loop)**:
        - Jika lagu telah berjalan lebih dari 3 detik (`TimePosition > 3`), menekan tombol ini akan me-rewind waktu lagu kembali ke awal (detik 0:00).
        - Jika lagu masih berada di awal (`TimePosition <= 3`), menekan tombol ini akan melompat ke lagu sebelumnya di playlist secara mulus.
      - **Tombol Play/Pause Melingkar Glowing**: Tombol bulat utama di tengah dengan lis cyan menyala untuk play/pause seketika.
      - `▶▶` **Lagu Berikutnya (Next Track)**: Melompat ke lagu berikutnya di playlist.
    - **Slider Volume Interaktif**:
      - Ikon speaker `🔊`, track progress putih/cyan, dan knob bulat yang dapat diklik maupun digeser (*drag*) bebas untuk mengatur volume lokal dari 0% hingga 100%.
  - **Sisi Kanan — Antrean Lagu "UP NEXT"**:
    - Header berhiaskan ikon hati `❤️`, judul **`UP NEXT`**, dan pill badge jumlah lagu aktif `(6/20)`.
    - Kartu-kartu antrean lagu berdesain elegan lengkap dengan badge nomor urut, judul, nama artis, genre, dan tombol putar instan `[▶]`.
    - Dilengkapi pesan *Empty State* otomatis: *Nothing queued / Add something from Browse* apabila antrean kosong.
  - **Floating Pill Dock Bawah Layar**:
    - Dock melayang berbentuk pil kompak di bagian bawah dengan 2 tab navigasi:
      1. **`[ HOME ]`**: Tampilan utama split-view pemutar vinyl, visualizer, kontrol, dan daftar antrean *UP NEXT*.
      2. **`[ BROWSE ]`**: Katalog lengkap seluruh pustaka lagu dengan kotak pencarian (*Search Bar*) instan untuk memfilter lagu berdasarkan judul, artis, maupun genre dugem.
    - *(Catatan: Fitur penambahan musik langsung secara in-game telah dihilangkan sepenuhnya demi keamanan dan kerapian playlist venue; seluruh musik dikelola langsung oleh developer di skrip backend)*.
  - **Integrasi Menu Dropdown**:
    - Terhubung langsung dengan tombol `🎵 Music` di dropdown **Menu Fitur** pojok kanan atas, serta dapat dibuka/tutup secara fluid dengan backdrop gelap sinematik.

---

### 12. Peningkatan Visual Anti-Silau (Calibrated Bloom) & Kontrol Dual Glowstick
- **Penyempurnaan Efek Bloom & Tata Cahaya Panggung (Anti-Silau / Anti-Glare Terkalibrasi)**:
  - Mengurangi sedikit intensitas efek bloom dari konfigurasi sebelumnya agar panggung konser dan lampu sorot tetap menyala terang benderang dan bercahaya estetik tanpa menimbulkan silau berlebih yang memutihkan pandangan:
    - *Med*: `Intensity = 0.30`, `Size = 13`, `Threshold = 1.45` (dikurangi sedikit dari sebelumnya 0.35/14/1.40).
    - *High*: `Intensity = 0.30`, `Size = 13`, `Threshold = 1.45` (dikurangi sedikit dari sebelumnya 0.35/14/1.40).
    - *Ultra*: `Intensity = 0.52`, `Size = 18`, `Threshold = 1.20` (dikurangi sedikit dari sebelumnya 0.75/22/0.95 agar tidak menyilaukan mata namun tetap mempertahankan kilau spektakuler simulasi ray tracing).
- **Pencahayaan Dual Glowstick yang Tetap Terang & Bersinar**:
  - `PointLight` pada kedua pegangan glowstick disetel ke `Brightness = 2.0` dan `Range = 10 stud` (`Shadows = false`).
  - Menghasilkan pendaran cahaya terang yang menyorot lantai dan lingkungan sekitar tangan pemain secara memukau tanpa menutupi avatar atau menyilaukan kamera.
- **Pemisahan Pemicu Ganti Warna Glowstick (Hotkey `3`)**:
  - **Klik / Sentuh Layar Didecouple**: `tool.Activated` dilepas sehingga menyentuh atau mengklik layar untuk menggerakkan kamera, melompat, atau berinteraksi tidak akan lagi mengganti warna glowstick secara tidak sengaja.
  - **Pergantian Warna Eksklusif via Hotkey `3`**: Glowstick kini hanya berganti warna apabila menekan tombol keyboard **`3`** (atau `Numpad 3` / tombol slot 3 di dock) secara berkala saat sedang dipegang.
  - **Siklus 7 Warna Neon Konser**:
    1. *Kuning Emas Tanpanama* (Default elegan)
    2. *Neon Cyan / Biru Muda*
    3. *Neon Magenta / Pink*
    4. *Neon Lime Green*
    5. *Neon Purple*
    6. *Neon Orange*
    7. *Neon Pure White*
  - **Kontrol Lepas / Unequip Cepat**: Pemain dapat melepas glowstick ke backpack kapan saja dengan menekan tombol **`0`** atau **`Backspace`**, melakukan double-tap cepat pada slot 3, atau memilih tool lain (1, 2, atau 4).

---

## 📁 Struktur Berkas Proyek

```text
roblox-night-concert-basketball/
├── place/
│   └── Auralis_FestivalVenue.rbxl          # File map tempat Roblox Studio
├── src/
│   ├── client/
│   │   ├── ClockClient.client.luau         # Sistem waktu realtime lokal & timezone IP
│   │   ├── StageLightShow.client.luau      # Tata lampu panggung, sentrong volumetrik & marquee ticker
│   │   ├── InventoryUI.client.luau         # UI inventori dock, animasi tas & proteksi hotkey
│   │   ├── AntiAFKClient.client.luau       # Proteksi anti-disconnect AFK 24/7 & badge status
│   │   ├── BasketballClient.client.luau    # Kontrol lempar bola basket & charging power bar
│   │   ├── WelcomePopupClient.client.luau  # Pop-up panduan fitur map saat pemain baru spawn (Info!)
│   │   ├── PlayerProfileClient.client.luau # UI profil pemain interaktif saat karakter diklik / ditekan
│   │   ├── SettingsMenuClient.client.luau  # Menu Settings & Commands terpadu (Settings, Music, Shop, Clothing, Server, Support)
│   │   ├── MusicSystemClient.client.luau   # GUI Sistem Musik Auralis, Turntable Vinyl, Rewind, & Up Next Queue
│   │   └── MaterialFootsteps.client.luau   # Efek suara langkah kaki sesuai material tanah
│   ├── server/
│   │   ├── BasketballSystem.server.luau    # Sistem bola basket inventory, sensor gol & auto-return 12s
│   │   ├── DayNightServer.server.luau      # Server status cuaca & realtime 1:1
│   │   ├── LevelAndNametagSystem.server.luau # Sistem level waktu (10 mnt), DataStore & nametag
│   │   ├── UserSettingsServer.server.luau  # Sistem penyimpanan DataStore permanen pengaturan user
│   │   ├── MusicSystemServer.server.luau   # Server handler playlist musik venue, auto-advance, rewind & sync
│   │   ├── AntiAFKServer.server.luau       # Controller auto-refresh sesi & pemulihan posisi AFK
│   │   ├── StageLightingSchedule.server.luau # Controller jadwal global lampu panggung
│   │   └── PlayerInteractionServer.server.luau # Handler interaksi pemain (Bawa/Gendong, Like, & Reload Avatar)
│   └── BuildEnvironment.luau               # Skrip pembangun geometri arena & panggung
├── default.project.json                    # Konfigurasi sync Rojo untuk Roblox Studio
├── InventoryUI.lua                         # Standalone script UI inventori (mudah di-copy)
├── LevelAndNametagSystem.lua               # Standalone script level & nametag (mudah di-copy)
├── PlayerProfileClient.lua                 # Standalone script profil & interaksi pemain
├── SettingsMenuClient.lua                  # Standalone script menu Settings & Commands
├── MusicSystemClient.lua                   # Standalone script UI pemutar musik Auralis
├── MusicSystemServer.lua                   # Standalone script server musik venue
├── WelcomePopupClient.lua                  # Standalone script panduan selamat datang
├── MaterialFootsteps.lua                   # Standalone script suara langkah
├── push_to_github.bat                      # Script 1-klik Windows CMD untuk upload otomatis ke GitHub
└── upload_to_github.ps1                    # Script 1-klik PowerShell untuk upload otomatis ke GitHub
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
```bash
git init
git branch -M main
git add .
git commit -m "feat: Realtime timezone sync, Anti-AFK 24/7, Marquee LED, Volumetric Lights, Inventory Dock"
git remote add origin https://github.com/username/nama-repository-anda.git
git push -u origin main
```
