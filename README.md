# Tugas Flutter P7–P14
Satu aplikasi, menu per pertemuan. API: dummyjson.com (login: emilys / emilyspass).

## Dapat APK tanpa install Flutter
1. Buat repo GitHub baru, upload SEMUA isi folder ini (termasuk folder .github).
2. Tab Actions > Build APK > tunggu selesai > unduh artifact "apk".

## Atau di laptop
    flutter create --platforms=android --project-name tugas_flutter .
    python tool/setup.py      (hapus test/widget_test.dart)
    flutter pub get
    flutter test
    flutter run               atau: flutter build apk --release

## Uji instalasi APK
Salin APK ke HP, izinkan "instal aplikasi tidak dikenal", instal, lalu coba tiap menu (termasuk mode pesawat dan izin ditolak).
