# Chatbot dokumen lokal - Windows + VS Code

Asumsi Windows 10/11 64-bit yang memenuhi persyaratan Docker Desktop. Nama menu dapat berubah menurut versi. Ini konfigurasi untuk satu pengguna di laptop, bukan deployment publik.

## 1. Apa yang dipasang

| Komponen | Fungsi | Cara mendapatkan |
|---|---|---|
| VS Code | Membuka folder konfigurasi dan terminal | Sudah Anda miliki |
| WSL 2 | Backend Linux untuk Docker Desktop di Windows | PowerShell Administrator: `wsl --install`, restart bila diminta |
| Docker Desktop | Menjalankan Open WebUI dan SearXNG | https://docs.docker.com/desktop/setup/install/windows-install/ |
| Ollama Windows | Menjalankan model AI secara lokal, memakai GPU yang didukung jika tersedia | https://ollama.com/download/windows |
| Qwen3 4B | Model percakapan awal | `ollama pull qwen3:4b` |
| BGE-M3 | Embedding multibahasa untuk pencarian dokumen | `ollama pull bge-m3` |
| Open WebUI | Chat, knowledge base, sitasi, penyimpanan | Diunduh oleh Docker Compose |
| SearXNG | Pencarian internet opsional | Diunduh oleh Docker Compose |

Tidak perlu memasang Python, Node.js, pip, LangChain, Chroma, atau requirements.txt secara terpisah untuk paket ini. Dependensi aplikasi dibawa image Docker. Model AI tetap perlu diunduh lewat Ollama.

Saran awal, bukan jaminan performa: RAM 16 GB untuk percobaan model 4B dan dokumen kecil; 32 GB lebih longgar untuk multitasking dan koleksi besar. RAM 8 GB terlalu sempit untuk kombinasi ini. Sediakan sekitar 25-40 GB ruang kosong untuk awal, lebih banyak jika dokumen/model bertambah. GPU membantu kecepatan tetapi CPU dapat dipakai; respons bisa lambat. Ukuran file model bukan total kebutuhan RAM.

## 2. Instalasi aplikasi

Selama instalasi dan pengunduhan awal, hubungkan internet.

1. Buka PowerShell sebagai Administrator. Periksa `wsl --version`. Jika belum terpasang, jalankan `wsl --install`, restart, lalu selesaikan inisialisasi bila diminta. Jika sudah ada, gunakan `wsl --update` bila perlu.
2. Instal Docker Desktop dari tautan di atas. Pilih backend WSL 2 dan Linux containers. Buka aplikasinya dan tunggu engine siap. Virtualization harus aktif pada BIOS/UEFI bila Docker memintanya.
3. Instal Ollama Windows dari tautan resmi. Jalankan Ollama. Jangan memilih model cloud untuk panduan ini.
4. Tutup dan buka kembali VS Code agar PATH aplikasi baru terbaca.
5. Buka terminal PowerShell di VS Code dan jalankan satu per satu:

```powershell
docker --version
docker compose version
docker info
ollama --version
```

Jika docker info gagal, selesaikan masalah Docker Desktop sebelum lanjut.

## 3. Buka paket dan unduh komponen

1. Extract ZIP ke folder lokal, misalnya `C:\AI\chatbot-local`. Jangan menjalankan dari dalam ZIP. Hindari folder sinkronisasi cloud untuk data privat.
2. VS Code > File > Open Folder > pilih folder yang berisi compose.yaml dan setup.ps1.
3. Terminal > New Terminal > pilih PowerShell. Pastikan direktori terminal adalah folder tersebut.
4. Jalankan:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

ExecutionPolicy di atas berlaku untuk proses ini, tidak mengubah kebijakan Windows secara permanen. Jika komputer dikelola kantor dan skrip diblokir kebijakan, gunakan langkah manual di bawah; jangan ubah kebijakan organisasi.

Skrip memeriksa Docker/Ollama, membuat `.env` berisi kunci acak bila belum ada, mengunduh dua model, mengunduh image Open WebUI dan SearXNG, lalu menjalankan Open WebUI saja. Internet diperlukan untuk unduhan ini. Simpan `.env` yang sama untuk penggunaan berikutnya.

Jika tidak ingin menjalankan skrip: buat `.env` sendiri dengan WEBUI_SECRET_KEY dan SEARXNG_SECRET, masing-masing nilai acak panjang yang berbeda. Lalu jalankan:

```powershell
ollama pull qwen3:4b
ollama pull bge-m3
docker compose --profile web pull
docker compose up -d
```

Periksa:

```powershell
ollama list
docker compose ps
docker compose logs --tail 80 open-webui
```

Tunggu startup selesai. Buka http://localhost:3000 di browser. Buat akun lokal pertama sebagai admin; ini bukan akun OpenAI. Simpan kredensialnya. Tidak ada kewajiban API OpenAI untuk konfigurasi ini.

## 4. Pastikan chat dan embedding lokal

Di Admin Panel / Settings > Connections, periksa koneksi Ollama:

`http://host.docker.internal:11434`

Alamat tersebut dipakai dari container, bukan localhost:11434. Pada browser laptop, API Ollama dapat diuji dengan:

```powershell
Invoke-RestMethod http://localhost:11434/api/tags
```

Pilih qwen3:4b pada model chat. Kirim pertanyaan sederhana untuk memastikan model bekerja.

Di Admin Settings > Documents, periksa:

- Embedding engine/provider: Ollama.
- Embedding model: bge-m3.
- Embedding Ollama URL bila ada: http://host.docker.internal:11434.
- Content extraction: pembaca lokal/default, tanpa API eksternal.
- Reranking: nonaktif untuk awal agar tidak memerlukan model tambahan.

Simpan pengaturan. Environment di compose adalah nilai awal; pengaturan yang sudah tersimpan di UI dapat mengalahkan perubahan environment. Jika hasil berbeda, periksa UI.

Untuk awal, coba context length / num_ctx 8192 pada pengaturan model Ollama di Open WebUI bila tersedia. Nilai lebih besar meningkatkan kebutuhan memori. Turunkan jika kehabisan RAM/VRAM. Ini saran percobaan, bukan nilai optimal semua laptop.

## 5. Upload dan pakai dokumen

1. Workspace > Knowledge > Create.
2. Buat koleksi, misalnya `Dokumen Internal`.
3. Unggah docs/sample-document.txt dari paket. Tunggu processing selesai tanpa error.
4. Di chat baru, lampirkan knowledge base dengan `#` lalu pilih koleksi tersebut. Jika cara itu berbeda pada versi Anda, gunakan menu attachment/Knowledge.
5. Pilih qwen3:4b dan tanyakan: `Berdasarkan dokumen terlampir, berapa batas peminjaman dan durasinya? Sertakan kutipan sumber.`
6. Jawaban harus sesuai contoh: tiga buku, tujuh hari kalender. Buka sitasi dan cocokkan kutipannya.
7. Tanyakan: `Berapa biaya denda per hari?` Dokumen uji tidak menyebutkannya; chatbot harus menyatakan belum menemukan informasi, bukan membuat nominal.

Untuk konfigurasi yang menggunakan native function calling / Focused Retrieval, aktifkan Builtin Tools dan kategori Knowledge Base pada model. Model harus benar-benar memanggil alat pencarian; lihat indikator aktivitas dan sitasi. Jika model kecil gagal mengambil sumber, cek pengaturan retrieval dan troubleshooting resmi. Untuk satu dokumen pendek, Full Context dapat dipakai sebagai pembanding; jangan mengirim semua koleksi besar sekaligus.

Salin SYSTEM_PROMPT.txt ke System Prompt model melalui Workspace > Models > buat/edit preset model berbasis qwen3:4b, lalu lampirkan koleksi bila tersedia. Tetap periksa model dan knowledge base yang aktif pada chat. Prompt hanya instruksi perilaku, bukan jaminan bahwa jawaban selalu benar.

Setelah uji berhasil, unggah 5-10 dokumen nyata. Pisahkan koleksi menurut topik/proyek. Gunakan nama file yang menunjukkan judul, tanggal, dan versi. Jangan terus menumpuk dokumen lama dan revisi tanpa penanda versi. Saat mengganti embedding model, reindex koleksi; indeks lama tidak otomatis kompatibel.

## 6. Format dokumen, OCR, dan halaman

Mulai dari PDF yang teksnya bisa dipilih, DOCX sederhana, TXT, atau Markdown. Pastikan hasil ekstraksi benar untuk format Anda. Tabel kompleks, rumus, grafik, dan layout dua kolom dapat terbaca keliru.

Jika PDF hanya foto/scan, lakukan OCR lokal dahulu. Salah satu jalur opsional adalah OCRmyPDF melalui WSL Ubuntu, terpisah dari pipeline utama. Di terminal Ubuntu/WSL:

```bash
sudo apt update
sudo apt install ocrmypdf tesseract-ocr-ind tesseract-ocr-eng
ocrmypdf -l ind+eng --rotate-pages --deskew /mnt/c/AI/input.pdf /mnt/c/AI/input_ocr.pdf
```

Unduh paket OCR ketika online, baru gunakan OCR offline. Sesuaikan nama file/path; simpan hasil ke file baru. Tinjau hasil OCR sebelum diunggah. Bila file sudah punya text layer, jangan memaksakan OCR ulang tanpa memeriksa isinya.

Sumber biasanya mengarah ke potongan teks/file. Nomor halaman tidak dijamin untuk semua format/pembaca. Jangan meminta AI menebak halaman. Jika nomor halaman presisi wajib, uji PDF dengan penomoran jelas dan periksa metadata hasil ekstraksi sebelum memakai sistem untuk pekerjaan final.

Untuk angka dari banyak spreadsheet atau penjumlahan semua baris, RAG saja bukan pemeriksa hitungan lengkap. Gunakan pembacaan tabel dan perhitungan deterministik terpisah bila diperlukan.

## 7. Tes tanpa internet

1. Pastikan dua model sudah muncul dalam ollama list, aplikasi sudah berjalan, dan upload pertama sudah berhasil.
2. Matikan Web Search dalam chat dan Admin Settings.
3. Putuskan Wi-Fi/kabel internet.
4. Restart Open WebUI memakai `docker compose restart open-webui` tanpa pull.
5. Buka http://localhost:3000, login, dan tanyakan dokumen yang sudah ada.
6. Unggah TXT/PDF teks baru saat masih offline. Ini memastikan pemrosesan dokumen baru juga lokal, bukan hanya indeks lama yang bekerja.
7. Periksa sitasi. Jika hanya chat biasa yang berhasil, periksa engine embedding dan ekstraksi.

Opsional: setelah semuanya siap, tambahkan `OFFLINE_MODE: "true"` pada environment Open WebUI di compose.yaml dan terapkan dengan `docker compose up -d`. Mode ini menekan unduhan/pemeriksaan tertentu, bukan firewall. Untuk jaminan jaringan terputus, lakukan pemutusan jaringan atau kontrol jaringan tersendiri. Saat ingin memakai web, hapus/ubah menjadi false dan terapkan ulang.

Anda tetap dapat membuka localhost tanpa internet karena alamat tersebut menunjuk laptop sendiri. Ollama dan Docker Desktop harus berjalan.

## 8. Aktifkan pencarian web opsional

Internet harus tersambung. Jika OFFLINE_MODE diaktifkan, ubah ke false dahulu.

```powershell
docker compose --profile web up -d
```

Buka http://localhost:8081 dan coba pencarian. Periksa respons JSON dari PowerShell:

```powershell
Invoke-RestMethod 'http://localhost:8081/search?q=Open+WebUI&format=json'
```

Di Open WebUI > Admin Settings > Web Search:

| Pengaturan | Nilai |
|---|---|
| Enable Web Search | On |
| Search engine | searxng |
| SearXNG Query URL | http://searxng:8080/search |
| Result count | 3 untuk awal |
| Concurrent requests | 2 untuk awal |

Simpan. Di chat, aktifkan Web Search lewat Integrations/Tools. Bila versi menggunakan native tools, pastikan kategori web search dan URL fetching diizinkan untuk model. Minta chatbot membuka halaman sumber, bukan hanya mengandalkan judul hasil pencarian.

Contoh pertanyaan: `Berdasarkan dokumen terlampir, jelaskan topik ini. Saya mengizinkan pencarian web untuk referensi tambahan. Pisahkan sumber dokumen dan sumber web, sertakan URL halaman yang benar-benar dibaca.`

SearXNG berjalan lokal, tetapi pencariannya meminta hasil dari layanan internet. Kueri dan URL tujuan tetap keluar dari laptop. Jangan kirim isi rahasia ke kueri. Tidak memakai model cloud tidak berarti pencarian web juga offline. Tidak perlu API pencarian berbayar untuk setup SearXNG ini, tetapi mesin pencari dapat memblokir/merate-limit sehingga hasil kosong atau gagal.

Untuk kembali ke dokumen saja, matikan Web Search dalam chat. Jika ingin mematikan layanan pencarian juga:

```powershell
docker compose --profile web stop searxng
```

## 9. Menjalankan sehari-hari

Buka Docker Desktop dan Ollama, lalu dari folder proyek:

```powershell
docker compose up -d
```

Buka http://localhost:3000. Jangan jalankan setup.ps1 setiap hari; skrip itu mengunduh/memeriksa image dan model lagi.

Perintah lain:

```powershell
docker compose ps
docker compose logs --tail 100 open-webui
docker compose --profile web logs --tail 100 searxng
docker compose --profile web stop
```

Model Ollama disimpan terpisah dari folder proyek, secara default pada profil pengguna Windows di `.ollama\models`. Data Open WebUI ada di `data\open-webui`. File yang Anda taruh di folder proyek tidak otomatis masuk knowledge base; unggah dari UI.

Backup: hentikan layanan dahulu agar database konsisten, lalu salin seluruh folder proyek (termasuk data, .env, dan searxng) ke lokasi aman. Backup model Ollama terpisah bila harus bisa dipulihkan tanpa internet. Jangan membagikan backup berisi dokumen, riwayat, dan kunci Anda.

Image memakai tag main/latest agar mudah mulai, sehingga versinya bisa berubah saat pull berikutnya. Setelah stabil, catat versi/digest lalu pin untuk reproduksibilitas. Jangan update sebelum backup. Tidak perlu menjalankan docker compose pull saat offline.

## 10. Troubleshooting

| Masalah | Yang diperiksa |
|---|---|
| docker/ollama tidak dikenali | Instal aplikasi, buka terminal VS Code baru |
| Docker daemon tidak bisa dihubungi | Buka Docker Desktop, tunggu engine ready, cek WSL dan virtualization |
| Port 3000 terpakai | Ubah mapping menjadi 127.0.0.1:3001:8080 lalu akses localhost:3001 |
| Tidak ada model di UI | Tes API Ollama, periksa Connections dan host.docker.internal:11434 |
| Connection refused dari container | Pastikan Ollama berjalan; cek firewall, jaringan Docker, dan dokumentasi koneksi resmi. Jangan membuka port ke jaringan umum sebagai percobaan awal |
| Upload gagal | Periksa log, embedding bge-m3 sudah terunduh, provider Ollama dan URL benar |
| Scan tidak terbaca | OCR dahulu dan periksa hasilnya |
| Tidak menggunakan dokumen | Lampirkan koleksi, cek tool Knowledge, tunggu indexing, uji pertanyaan spesifik |
| Kutipan benar tetapi jawaban salah | Periksa penalaran dan dokumen asli; coba model lebih kuat sesuai RAM |
| Web 403 | Pastikan formats memuat json di searxng/settings.yml dan restart SearXNG |
| Web tidak ada hasil | Tes localhost:8081; lihat log; mesin upstream mungkin memblokir |
| Respons sangat lambat | Tutup aplikasi berat, kurangi konteks, cek RAM/GPU; model 4B di CPU bisa lambat |
| Pengaturan compose tidak diterapkan | Cek pengaturan tersimpan di Admin UI; simpan perubahan di sana |

Kriteria selesai: chat lokal berjalan, upload dan pencarian dokumen baru berhasil saat offline, sumber dapat diperiksa, pertanyaan tanpa jawaban tidak menghasilkan klaim palsu, dan web opsional berhasil jika diaktifkan. Tetap verifikasi jawaban penting dengan dokumen asli.

## Referensi resmi

- https://docs.docker.com/desktop/setup/install/windows-install/
- https://docs.ollama.com/windows
- https://ollama.com/library/qwen3:4b
- https://ollama.com/library/bge-m3
- https://docs.openwebui.com/getting-started/quick-start/
- https://docs.openwebui.com/getting-started/quick-start/connect-a-provider/starting-with-ollama/
- https://docs.openwebui.com/features/workspace/knowledge/
- https://docs.openwebui.com/features/chat-conversations/rag/
- https://docs.openwebui.com/tutorials/maintenance/offline-mode/
- https://docs.openwebui.com/features/chat-conversations/web-search/providers/searxng/
- https://docs.openwebui.com/reference/env-configuration/
- https://ocrmypdf.readthedocs.io/en/latest/installation.html
