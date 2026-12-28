# Jawaban Soal (Pertemuan 7–13)
## P7
1. push menumpuk halaman baru; pushReplacement mengganti halaman sekarang, jadi tidak bisa kembali ke sana.
2. Saat halaman sering dipanggil dari banyak tempat, agar rute terpusat.
3. Lewat constructor: DetailPage(product: p), atau arguments pada pushNamed.
4. Agar resource dan listener dilepas, mencegah kebocoran memori.
5. Tidak. build bisa dipanggil berkali-kali, misalnya setelah setState atau perubahan tema/ukuran layar.
## P8
1. Data yang memengaruhi tampilan dan bisa berubah.
2. setState menandai widget "dirty" sehingga build dijalankan lagi.
3. Local dipakai satu widget; shared dipakai banyak widget/halaman.
4. notifyListeners memberi tahu pendengar Provider; Obx membangun ulang saat nilai reaktif GetX berubah; BlocBuilder membangun ulang saat state Bloc berubah.
5. setState: sederhana, sulit dibagi. Provider: mudah berbagi state, perlu boilerplate. GetX: ringkas, alurnya kurang eksplisit. Bloc: terstruktur, kode banyak.

Refleksi: versi Provider lebih panjang (ada class Counter), tetapi logika terpisah dari UI, mudah diuji dan dibagi. Untuk counter kecil, setState sudah cukup.
## P9
1. Request dikirim klien; response adalah balasan server.
2. Body respons gagal bisa berbeda formatnya sehingga parsing salah atau crash.
3. Membuat objek Product dari Map JSON.
4. Serialization: objek ke JSON. Deserialization: JSON ke objek.
5. Lewat variabel loading dan error: spinner, pesan + tombol coba lagi, atau daftar.
## P10
1. Saat operasi idempoten (GET, PUT, DELETE) dan gagal sementara (timeout, 503). POST berisiko data ganda kecuali ada idempotency key.
2. Anggap sukses, jangan parse body, perbarui UI.

Status code yang diharapkan (cocokkan dengan log saat uji): GET 200, POST 201, PUT 200, DELETE 200, PUT ke produk baru 404.
## P11
1. Hanya key-value; tidak ada relasi, query, atau transaksi.
2. Sama dengan P9 no. 4.
3. Selalu untuk token asli (access/refresh); penyimpanan biasa tidak terenkripsi.
4. Coba refresh token; jika gagal atau logout, hapus token dan data sesi lalu ke halaman login.
5. Simpan data, tutup paksa aplikasi, buka lagi, data masih ada.
## P12
1. Authentication: siapa kamu. Authorization: apa yang boleh kamu lakukan.
2. Tidak. JWT umumnya hanya ditandatangani; payload bisa dibaca. Yang terenkripsi adalah JWE.
3. Access token untuk mengakses API (umur pendek); refresh token untuk meminta access token baru.
4. 401: belum/gagal terautentikasi. 403: dikenali tetapi tidak berhak.
5. Aplikasi klien bisa dimodifikasi atau dilewati dengan memanggil API langsung.
6. Token, data profil di memori, cache sensitif.
## P13
1. Pengguna paham alasannya (kontekstual) dan lebih mungkin mengizinkan.
2. Local dibuat aplikasi di perangkat; push dikirim server lewat layanan seperti FCM.
3. Beda sensor, sinyal GPS/Wi-Fi/seluler, lingkungan, dan pengaturan akurasi.
4. Cek status lagi, tampilkan pesan, arahkan ke Settings, jangan crash.
5. Pengguna bisa menolak atau mencabut izin kapan saja.
