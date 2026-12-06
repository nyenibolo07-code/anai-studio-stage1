# Serah Terima Source AnAI Tahap 1

## Isi Tahap 1

- Dashboard AnAI bertema gelap dengan tata letak desktop dan ponsel.
- Kerangka navigasi untuk AI Video Editor, AI Photo Editor, Template Viral, Editing Academy, Project Saya, dan Pengaturan.
- Judul per kata dan elemen masuk bertahap memakai GSAP ScrollTrigger.
- Animasi pembuka dan umpan balik hover memakai Motion.
- Scroll halus memakai Lenis dan mengikuti preferensi reduced motion.
- Ilustrasi dashboard tersedia di `outputs/anai-stage1-dashboard.png`.

## Peta source

- `app/page.tsx` membuka halaman Dashboard.
- `components/dashboard.tsx` memuat kerangka navigasi dan bagian dashboard.
- `components/scroll-motion.tsx` mengatur animasi judul serta reveal saat scroll.
- `components/smooth-scroll-provider.tsx` menghubungkan Lenis dan ScrollTrigger.
- `app/globals.css` memuat tema, layout responsif, dan animasi visual.
- `package.json` mencatat dependensi dan perintah proyek.

## Cara menjalankan

Gunakan Node.js 18.18 atau lebih baru, lalu jalankan `npm install` dan `npm run dev` dari folder proyek. Tampilan dan animasi belum dijalankan langsung di browser pada lingkungan penyusunan ini.

## Batas tahap

Tahap 1 adalah kerangka UI. Editor AI yang benar-benar memproses media, unggah file, penyimpanan proyek, ekspor, dan pengaturan yang tersimpan belum diimplementasikan. Untuk Tahap 2, gunakan pesan yang dipin sebagai spesifikasi dan kembangkan bagian-bagian tersebut di atas kerangka ini.

Folder `sources/` tidak disertakan karena merupakan referensi tersinkron dan bersifat read-only.
