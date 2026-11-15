# Roblox Outdoor Basketball Court & Night Concert Venue

Proyek map Roblox berupa arena terpadu **Lapangan Basket Outdoor**, **Panggung Konser Malam Hari (*Night Concert Stage*)**, **Pagar Keliling Berlis Lampu Kuning**, serta sistem tata pencahayaan atmosfer malam yang sejuk dan tidak menyilaukan.

---

## 🌟 Fitur Utama
1. **Atmosfer Malam Hari (*Night Atmosphere*)**:
   - `ClockTime = 21.2` (pukul 21:12 malam).
   - Efek *Bloom* lembut dan *Atmosphere Glare* diredam sehingga nyaman di mata.
   - Skybox malam pekat natural dengan pencahayaan seimbang.

2. **Lapangan Basket Outdoor (*Streetball Style*)**:
   - Lapangan dua warna (Navy & Red border) dengan garis batas, garis tengah, lingkaran tengah, dan area *key / free-throw*.
   - 2 Unit tiang ring basket baja lengkap dengan papan pantul akrilik kaca, bingkai, dan jaring.

3. **Panggung Konser (*Concert Stage*)**:
   - Platform kayu hitam dengan rangka *scaffolding truss* baja 4 tiang penyangga dan kanopi.
   - Layar LED backdrop raksasa warna ungu gelap.
   - Menara *Line-Array Speakers* gantung di kiri-kanan serta jajaran *subwoofer* di lantai.
   - Meja DJ booth lengkap dengan mixer audio dan laptop neon.
   - Lampu panggung multi-warna serta efek *Laser Sky Beam* vertikal yang elegan.
   - **Tangga Depan Panggung**: 5 anak tangga dengan pegangan tangan besi (*handrail*) dan lis anti-selip kuning.
   - **Pembatas Besi (*Crowd Barricade*)**: Barikade konser di depan panggung dengan celah lorong lebih dari 15 stud di sisi kanan dan kiri untuk akses panggung.

4. **Lampu Jalan & Lis Pagar Kuning**:
   - **10 Unit Lampu Jalan Tiang Besi**: Memancarkan cahaya kuning hangat di luar gerbang, samping lapangan basket, dan dekat panggung.
   - **Lis LED Strip Kuning Pagar**: Berpendar di sepanjang rel atas pagar keliling 200x200 stud.

5. **Gerbang & Spawn Luar**:
   - Gerbang masuk megah dengan plang neon cyan.
   - Titik *SpawnLocation* di luar gerbang beralaskan trotoar aspal dan lampu *bollard*.

---

## 📁 Struktur Direktori
```text
roblox-night-concert-basketball/
├── src/
│   └── BuildEnvironment.luau   # Script generator prosedural Luau
├── place/
│   └── (Simpan file .rbxl / .rbxlx proyek Anda di sini)
├── .gitignore
└── README.md
```

---

## 🚀 Cara Menjalankan di Roblox Studio
1. Buka **Roblox Studio** dan buat proyek baru (misalnya template **Baseplate**).
2. Buka tab **View** > aktifkan **Command Bar**.
3. Salin isi dari `src/BuildEnvironment.luau` lalu tempel (*paste*) ke dalam Command Bar dan tekan **Enter**.
4. Seluruh map akan langsung terbangun otomatis di dalam `Workspace`.
