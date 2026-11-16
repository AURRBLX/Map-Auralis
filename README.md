# Roblox Outdoor Basketball Court & Festival Night Concert Venue

Proyek map Roblox berupa arena terpadu **Lapangan Basket Outdoor**, **Panggung Festival Konser Megah (ClearlyDev Festival Style)**, **Bulan Besar & Tata Cahaya Malam Alami**, **Pagar Keliling Berlis Lampu Kuning**, serta sistem tata pencahayaan sejuk dan nyaman di mata.

---

## 🌟 Fitur Utama Terbaru
1. **Panggung Festival Megah (Festival Stage Kit)**:
   - **Rangka Box-Truss Putih/Perak**: 4 menara truss tinggi dengan balok atap X-cross ganda.
   - **Bola Disko Gantung Raksasa (*Suspended Mirror Disco Ball*)**: Menggantung di tengah panggung dengan pantulan cahaya berkilau.
   - **Portal Lengkung Retro Rainbow**: Backdrop lengkung dengan garis warna retro TV pattern (Merah, Oranye, Kuning, Hijau, Cyan, Biru, Magenta).
   - **Dual Screen Matrix LED Digital**: Panel matriks visualizer LED kotak-kotak biru/cyan di sisi kiri dan kanan.
   - **Meja Konsol DJ Putih Melengkung Modern**: Konsol DJ putih futuristik lengkap dengan CDJ, mixer, dan laptop.
   - **Tenda Festival Putih (Canopy Tent)**: Tenda kanopi acara di sisi panggung untuk kru/VIP.
   - **Audio & Lighting Rig**: Menara speaker gantung (*Line Array*), barisan *subwoofer* depan, monitor lantai, serta lampu *moving heads*.

2. **Bulan Besar & Cahaya Malam Alami (*Moonlight Atmosphere*)**:
   - Bulan purnama besar di langit malam (`MoonAngularSize = 22`).
   - Cahaya bulan lembut keperakan (`Brightness = 1.3`, `OutdoorAmbient` sejuk) menerangi arena dengan natural.
   - Efek kabut malam dan haze lembut di kejauhan.

3. **Lapangan Basket Outdoor (*Streetball Style*)**:
   - Lapangan dua warna (Navy & Red border) dengan garis batas, garis tengah, lingkaran tengah, dan area *key / free-throw*.
   - 2 Unit tiang ring basket baja lengkap dengan papan pantul akrilik kaca, bingkai, dan jaring.

4. **Fasilitas Akses & Keamanan**:
   - **Tangga Depan Panggung**: 5 anak tangga dengan pegangan tangan besi (*handrail*).
   - **Pembatas Besi (*Crowd Barricade*)**: Barikade konser dengan celah akses >15 stud di sisi kanan dan kiri.
   - **Lampu Jalan & Lis Kuning Pagar**: 10 unit tiang lampu jalan kuning hangat + strip LED kuning di sepanjang rel pagar 200x200 stud.
   - **Spawn Luar**: Titik spawn pemain berada di luar gerbang utama dengan trotoar aspal dan lampu tiang.

---

## 📁 Struktur Direktori
```text
roblox-night-concert-basketball/
├── src/
│   └── BuildEnvironment.luau   # Script generator prosedural Luau versi festival terbaru
├── place/
│   └── (Simpan file .rbxl / .rbxlx proyek Anda di sini)
├── .gitignore
└── README.md
```

---

## 🚀 Cara Menjalankan di Roblox Studio
1. Buka **Roblox Studio** dan buat/buka place.
2. Buka tab **View** > aktifkan **Command Bar**.
3. Salin seluruh isi file `src/BuildEnvironment.luau` lalu tempel (*paste*) ke Command Bar dan tekan **Enter**.
4. Seluruh map akan langsung terbangun otomatis di dalam `Workspace`.
