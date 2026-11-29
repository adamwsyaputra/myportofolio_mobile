# MyPortfolio Mobile - Adam Wahyu Syaputra

[![CI](https://github.com/adamwsyaputra/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/adamwsyaputra/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi mobile portofolio pribadi berbasis **Flutter** yang terintegrasi dengan backend **Django REST Framework** untuk mata kuliah **Pemrograman Berbasis Platform CSGE602022** di Fakultas Ilmu Komputer, Universitas Indonesia pada Semester Gasal 2026/2027.

* **Nama**: Adam Wahyu Syaputra
* **NPM**: 2506534964
* **Kelas**: PBP D
* **Backend Django Repository**: [github.com/adamwsyaputra/myportofolio](https://github.com/adamwsyaputra/myportofolio)
* **Deployed API URL**: [https://adam-wahyu51-myportofolio.pws.cs.ui.ac.id/](https://adam-wahyu51-myportofolio.pws.cs.ui.ac.id/)

---

## Tech Stack

* **Framework**: Flutter
* **Bahasa Pemrograman**: Dart
* **UI System**: Material Design 3 lewat package `material_ui`
* **State Management & Networking**: `provider` dan `http`
* **JSON Serialization**: `json_annotation`, `json_serializable`, dan `build_runner`
* **Backend API**: Django REST Framework dengan `TokenAuthentication`
* **CI/CD**: GitHub Actions dengan `very_good_workflows` dan release APK build

---

## Struktur Proyek & Fitur

Aplikasi saat ini mencakup halaman beranda portofolio dengan kartu `Login` atau `Logout` dinamis, navigation drawer `LeftDrawer`, autentikasi token lewat `LoginScreen`, `AuthState`, dan `ensureLoggedIn(context)`, daftar dan detail publik untuk proyek maupun pengalaman lewat `ProjectListScreen`, `ProjectDetailScreen`, `ExperienceListScreen`, dan `ExperienceDetailScreen`, serta operasi tambah, ubah, dan hapus terautentikasi untuk `Experience` dan tambah `Project` lewat `ApiClient` dengan model `@JsonSerializable`. File `*.g.dart` di-generate otomatis oleh `build_runner` dan tidak disimpan di Git.

```text
lib/
├── config.dart
├── main.dart
├── models/
│   ├── experience.dart
│   └── project.dart
├── screens/
│   ├── experience_detail_screen.dart
│   ├── experience_form.dart
│   ├── experience_list_screen.dart
│   ├── login_screen.dart
│   ├── menu.dart
│   ├── project_detail_screen.dart
│   ├── project_form.dart
│   └── project_list_screen.dart
├── services/
│   ├── api_client.dart
│   └── auth_state.dart
├── utils/
│   └── form_validators.dart
└── widgets/
    ├── auth_guard.dart
    ├── left_drawer.dart
    └── project_card.dart
test/
├── api_client_test.dart
└── widget_test.dart
```

---

## Setup Instructions

Instruksi berikut dapat diikuti untuk menjalankan aplikasi ini secara lokal dan menghubungkannya ke backend Django REST Framework:

### 1. Clone Repository
```bash
git clone https://github.com/adamwsyaputra/myportofolio_mobile.git
cd myportofolio_mobile
```

### 2. Siapkan Backend Django
Clone dan jalankan repository backend Django di [github.com/adamwsyaputra/myportofolio](https://github.com/adamwsyaputra/myportofolio) secara lokal dengan migrasi terbaru dan server di port `8000`, atau langsung arahkan `API_BASE_URL` ke deployment PWS di `https://adam-wahyu51-myportofolio.pws.cs.ui.ac.id`.
```bash
python manage.py migrate
python manage.py runserver
```

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Generate Kode JSON Serialization
Karena file `*.g.dart` di-ignore oleh Git, jalankan perintah berikut sebelum menjalankan atau menguji aplikasi:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 5. Jalankan Aplikasi
Untuk menjalankan pada Android emulator yang memakai nilai default `API_BASE_URL` ke `http://10.0.2.2:8000`:
```bash
flutter run
```
Untuk menjalankan di browser Chrome yang terhubung ke backend Django lokal:
```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```
Untuk menghubungkan langsung ke backend produksi di PWS:
```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://adam-wahyu51-myportofolio.pws.cs.ui.ac.id
```

### 6. Pemeriksaan Format, Analisis, dan Pengujian
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

---

## Weekly Progress Tracker

- [x] **Minggu 7**
  - [x] Tutorial 08: Basic Flutter
  - [x] Individual Assignment 7: Basic Flutter
- [x] **Minggu 8**
  - [x] Tutorial 09: Flutter Navigation & Input Form
  - [x] Individual Assignment 8: Flutter Navigation & Input Form
- [x] **Minggu 9**
  - [x] Tutorial 10: Django-Flutter Authentication & Integration
  - [x] Individual Assignment 9: Django-Flutter Authentication & Integration

---

### Assignment 7

#### 1. Widget Tree dan Cara Kerja Hubungan Parent dengan Child
Widget tree di Flutter adalah struktur hierarki berbentuk pohon yang menggambarkan bagaimana seluruh widget disusun untuk membentuk tampilan aplikasi di layar. Dalam hubungan parent dan child, widget yang berada di atas berperan sebagai parent yang membungkus, mengatur ukuran, menentukan posisi, serta meneruskan konfigurasi ke widget child di bawahnya. Ada parent yang hanya punya satu child lewat properti `child` seperti `Scaffold`, `SingleChildScrollView`, `Padding`, `Center`, `Card`, `Container`, `Material`, dan `InkWell`, serta ada parent yang menampung banyak child sekaligus lewat properti `children` seperti `Column`, `Row`, dan `GridView.count`. Misalnya di proyek ini, `MyApp` menjadi root widget yang membungkus `MaterialApp`, lalu di dalamnya ada `MyHomePage` yang menyusun `Scaffold`, `AppBar`, `Row` berisi tiga `InfoCard`, serta `GridView.count` berisi tiga `ItemCard`.

---

#### 2. Daftar Widget yang Digunakan beserta Fungsinya
* **`MyApp`**: Widget kustom paling atas bertipe `StatelessWidget` yang menginisialisasi aplikasi dan membungkus `MaterialApp`.
* **`MaterialApp`**: Widget utama yang menyediakan konfigurasi tema Material Design, judul aplikasi, serta halaman awal melalui properti `home`.
* **`MyHomePage`**: Widget halaman utama aplikasi yang menampilkan kartu informasi pemilik portofolio dan menu tombol aksi.
* **`Scaffold`**: Kerangka dasar struktur halaman visual Material Design yang menyediakan tempat untuk `appBar`, `body`, dan area tampilnya `SnackBar`.
* **`AppBar`**: Baris navigasi di bagian paling atas layar yang menampilkan judul aplikasi `MyPortfolio`.
* **`SingleChildScrollView`**: Membungkus isi body halaman supaya tampilan tetap bisa di-scroll jika tinggi konten melebihi ukuran layar.
* **`Padding`**: Memberikan jarak kosong di sekeliling widget child supaya elemen tidak menempel langsung ke tepi layar atau elemen lain.
* **`Column`**: Menyusun daftar widget `children` secara vertikal dari atas ke bawah.
* **`Row`**: Menyusun daftar widget `children` secara horizontal dari kiri ke kanan, dipakai untuk menyejajarkan tiga `InfoCard`.
* **`SizedBox`**: Memberikan jarak vertikal atau horizontal dengan ukuran tetap antar widget.
* **`Center`**: Menempatkan widget child tepat di posisi tengah dari ruang yang tersedia.
* **`Text`**: Menampilkan tulisan di layar seperti nama, NPM, kelas, sambutan, dan label tombol.
* **`GridView.count`**: Menyusun daftar `ItemCard` dalam bentuk grid dengan jumlah kolom tetap sebanyak 3 kolom.
* **`InfoCard`**: Widget kustom `StatelessWidget` untuk menampilkan satu kotak informasi identitas pemilik portofolio yang terdiri dari judul dan isi.
* **`Card`**: Panel dengan sudut membulat dan bayangan tipis `elevation` untuk membungkus tampilan `InfoCard`.
* **`Container`**: Widget pembungkus serbaguna untuk mengatur lebar, `padding`, dan tata letak isi di dalam `InfoCard` maupun `ItemCard`.
* **`ItemCard`**: Widget kustom `StatelessWidget` yang merepresentasikan kartu tombol aksi dengan warna, ikon, dan teks dari objek `ItemHomepage`.
* **`Material`**: Memberikan latar warna `item.color` dan bentuk sudut membulat `borderRadius` sekaligus menjadi kanvas tempat munculnya efek sentuhan dari `InkWell`.
* **`InkWell`**: Menangkap interaksi ketukan user lewat `onTap` dan menampilkan animasi ripple effect saat kartu ditekan.
* **`Icon`**: Menampilkan ikon visual dari `Icons` di bagian atas teks pada setiap `ItemCard`.
* **`ScaffoldMessenger`**: Mengelola antrean tampilan `SnackBar` pada `Scaffold` yang sedang aktif, termasuk menyembunyikan `SnackBar` sebelumnya lewat `hideCurrentSnackBar` dan memunculkan yang baru lewat `showSnackBar`.
* **`SnackBar`**: Pesan pop-up melayang di bagian bawah layar yang memberi tahu tombol mana yang baru saja ditekan oleh user.

---

#### 3. Tujuan Penggunaan `MaterialApp` sebagai Root Widget
`MaterialApp` berfungsi menyediakan fondasi dan layanan standar yang dibutuhkan oleh aplikasi bergaya Material Design, mulai dari pengaturan tema warna `ThemeData`, sistem navigasi antar halaman `Navigator`, lokalisasi, sampai `ScaffoldMessenger` untuk menampilkan notifikasi `SnackBar`. Widget ini hampir selalu dipasang sebagai root widget karena banyak widget turunan di Flutter seperti `Scaffold`, `AppBar`, `Card`, `InkWell`, dan `Text` bergantung pada data tema dan konfigurasi yang disediakan oleh `MaterialApp` di atasnya pada widget tree. Tanpa `MaterialApp` di posisi root, kita harus mengatur arah teks `Directionality`, tema, dan navigator satu per satu secara manual.

---

#### 4. Perbedaan `StatelessWidget` dan `StatefulWidget` serta Kapan Dipakai
`StatelessWidget` adalah widget yang bersifat immutable atau tidak memiliki state internal yang berubah selama widget tersebut tampil di layar, sehingga tampilannya hanya bergantung pada data yang dikirim lewat constructor saat pertama kali dibuat. Sebaliknya, `StatefulWidget` adalah widget yang memiliki objek `State` terpisah yang bersifat mutable, sehingga tampilannya dapat diperbarui kapan saja saat aplikasi berjalan dengan memanggil fungsi `setState` untuk memicu proses rebuild. Kita memilih `StatelessWidget` ketika membuat komponen yang sifatnya menampilkan data statis atau langsung menjalankan aksi tanpa mengubah data di dalam dirinya sendiri, seperti `MyHomePage`, `InfoCard`, dan `ItemCard` pada Tugas 7 ini. Kita baru membutuhkan `StatefulWidget` ketika tampilan widget harus berubah secara dinamis mengikuti interaksi user atau perubahan data, misalnya pada halaman form input, fitur filter pencarian, checkbox, atau halaman yang memuat data dari API.

---

#### 5. Pengertian `BuildContext`, Kenapa Penting, dan Cara Penggunaannya di Method `build`
`BuildContext` adalah objek yang merepresentasikan posisi atau alamat suatu widget di dalam widget tree. Objek ini sangat penting karena setiap widget di Flutter membutuhkan `BuildContext` untuk mencari dan mengakses data maupun layanan milik widget parent atau ancestor yang berada di atasnya pada pohon widget. Di dalam method `build`, parameter `context` kita teruskan ke method pencarian bawaan Flutter seperti `Theme.of` pada `AppBar` untuk mengambil warna `primary` dari tema aplikasi, `MediaQuery.of` pada `InfoCard` untuk membaca lebar layar perangkat supaya lebar ketiga kartu proporsional, serta `ScaffoldMessenger.of` di dalam `onTap` pada `ItemCard` untuk menemukan `Scaffold` terdekat dan menampilkan `SnackBar`.

---

#### 6. Konsep Hot Reload vs Hot Restart serta Kapan Harus Memakai Hot Restart atau Full Restart
`Hot reload` bekerja dengan cara menyuntikkan perubahan kode terbaru langsung ke dalam Dart Virtual Machine yang sedang berjalan lalu membangun ulang widget tree tanpa menghapus state aplikasi yang sedang aktif, sehingga perubahan tampilan UI bisa langsung terlihat dalam hitungan milidetik. Sementara itu, `hot restart` menjalankan ulang aplikasi dari fungsi `main` dan mengatur ulang seluruh state kembali ke nilai awal. Kita tidak bisa mengandalkan `hot reload` dan harus memakai `hot restart` ketika kita mengubah nilai variabel di level class seperti daftar `items` atau atribut `npm` dan `nama` pada `MyHomePage`, mengubah fungsi `main`, atau mengubah isi `initState`, karena `hot reload` masih menyimpan instance state lama di memori. Adapun `full restart` harus dilakukan ketika kita menambah package baru di `pubspec.yaml`, mengubah konfigurasi aset, atau mengubah kode native di folder Android dan iOS yang membutuhkan proses kompilasi ulang dari awal.

---

### Pengungkapan Penggunaan AI

* **Alat yang Digunakan**: AI(Gemini) digunakan sebagai teman diskusi dan konsultasi konsep dasar Flutter seperti cara kerja widget tree, pengaturan warna pada `Material` dan `InkWell`, serta pencegahan overflow pada layout. Pembuatan kode aplikasi dikerjakan dengan melanjutkan struktur dari Tutorial 08 dan debugging dibantu oleh Antigravity.

#### Analisis Keterbatasan AI & Perbaikan Manual
* **Pengaturan Scroll pada `GridView.count`**: Saat berkonsultasi mengenai penambahan `SingleChildScrollView` pada `body` supaya halaman tidak mengalami bottom overflow di layar kecil, saran awal sempat lupa mengatur `primary: false` pada `GridView.count` sehingga berpotensi bentrok antara scroll milik `SingleChildScrollView` dengan scroll bawaan `GridView`. Saya sesuaikan secara manual dengan mengubah `primary: false` dan `shrinkWrap: true` pada `GridView.count` di `lib/menu.dart`.
* **Penyesuaian Widget Test**: Berkas bawaan `test/widget_test.dart` dari hasil inisialisasi proyek Flutter masih menguji aplikasi counter bawaan yang mencari angka `0` dan ikon tambah, sehingga gagal saat dijalankan pada aplikasi portofolio. Saya perbarui isi `test/widget_test.dart` secara manual untuk menguji keberadaan teks identitas pada `InfoCard`, ketiga tombol `ItemCard`, serta munculnya `SnackBar` saat tombol ditekan.

---

### Tugas 8

#### 1. Perbedaan `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`
`Navigator` di Flutter mengelola halaman sebagai tumpukan route atau stack. `Navigator.push()` menambahkan halaman baru di atas halaman yang sedang aktif sehingga halaman sebelumnya tetap tersimpan di bawahnya, sedangkan `Navigator.pushReplacement()` mengganti route paling atas saja dengan halaman baru tanpa membersihkan seluruh stack di bawahnya. Sementara itu, `Navigator.pop()` menghapus route atau dialog paling atas dari stack dan menampilkan halaman tepat di bawahnya. Pada proyek ini, kartu aksi di `ItemCard` memakai `Navigator.push()` untuk membuka `ProjectFormPage` dan `ExperienceFormPage` supaya user bisa kembali ke `MyHomePage` lewat tombol Back perangkat. Di `LeftDrawer`, opsi `Home` memakai `Navigator.pushReplacement()` menuju `MyHomePage` untuk langsung mengganti halaman form yang sedang aktif, sehingga halaman form dibuang dari stack dan user tidak kembali ke form saat menekan Back.

---

#### 2. Peran `Scaffold`, `AppBar`, dan `Drawer` untuk Konsistensi Halaman serta Contoh Warna Tema
Memasang `Scaffold`, `AppBar`, dan komponen `LeftDrawer` yang sama di setiap halaman membuat struktur dasar aplikasi tetap seragam, di mana header selalu berada di atas, menu navigasi selalu muncul dari sisi kiri, dan area konten utama punya ruang yang terpisah rapi. Dengan susunan ini, user tidak bingung saat berpindah antara `MyHomePage`, `ProjectFormPage`, dan `ExperienceFormPage` karena pola navigasi dan posisinya selalu sama. Untuk menjaga konsistensi warna, kita mengambil warna utama dari `Theme.of(context).colorScheme.primary` yang berasal dari `ColorScheme.fromSeed` di `MyApp`, lalu memakainya bersama di `backgroundColor` milik `AppBar` pada `MyHomePage`, `ProjectFormPage`, dan `ExperienceFormPage`, di `DrawerHeader` pada `LeftDrawer`, serta pada tombol `Save` dan `Simpan`.

---

#### 3. Pemilihan Layout Form serta Peran Spacing dan Scroll saat Layar Terbatas
Pada `ExperienceFormPage`, seluruh input disusun secara vertikal memakai `Column` di dalam `SingleChildScrollView` dengan properti `padding: const EdgeInsets.all(16.0)` untuk jarak tepi dan widget `SizedBox` untuk jarak antar field, berbeda dengan `ProjectFormPage` dan `MyHomePage` yang memakai widget `Padding` terpisah. Tata letak satu kolom vertikal dipilih supaya label, kolom input, dan pesan error mudah dibaca dari atas ke bawah pada layar HP yang sempit. Properti `padding` dan `SizedBox` menjaga tiap input tidak saling menempel sehingga area sentuhnya jelas dan nyaman ditekan. Ketika ukuran layar terbatas, toggle `Sedang Berlangsung` dimatikan sehingga field `Tanggal Selesai` muncul, atau saat keyboard virtual terbuka, `SingleChildScrollView` mencegah terjadinya bottom overflow dan memastikan seluruh input serta tombol `Simpan` tetap bisa di-scroll dan ditekan.

---

#### 4. Peran `GlobalKey<FormState>`, `validator`, dan `validate()` serta Alasan Jenis Input dan Keyboard Saja Belum Cukup
`GlobalKey<FormState>` berperan sebagai pengenal unik yang menghubungkan widget `Form` dengan state internalnya agar kita bisa memicu pengecekan form dari tombol `Simpan`. Properti `validator` pada tiap `TextFormField` dan `FormField` berisi aturan pengecekan yang mengembalikan teks pesan error jika gagal atau `null` jika valid. Saat tombol `Simpan` ditekan, `_formKey.currentState!.validate()` menjalankan seluruh `validator` di dalam form dan mengembalikan nilai `bool`, yaitu `true` kalau semua validator mengembalikan `null` dan `false` kalau ada yang gagal, sehingga `AlertDialog` hanya dibuka ketika hasilnya `true`. Contoh nilai yang ditolak di form kita adalah input spasi saja seperti `"   "` pada `Judul Pengalaman`, teks `"bukan-url"` pada `URL Thumbnail`, atau `Tanggal Selesai` yang lebih awal dari `Tanggal Mulai`. Memilih tipe keyboard seperti `keyboardType: TextInputType.url` saja belum cukup karena hanya mengatur layout tombol virtual di perangkat mobile, tidak berpengaruh di Chrome desktop, dan tidak mencegah user mengetik spasi atau melakukan copy-paste URL sembarangan. Begitu juga memilih jenis widget input seperti `showDatePicker()` atau `maxLength` hanya membatasi format dasar input, tapi tidak bisa menegakkan aturan bisnis seperti melarang teks wajib yang kosong atau memastikan urutan `Tanggal Selesai` tidak sebelum `Tanggal Mulai` tanpa `validator`.

---

#### Pengungkapan Penggunaan AI Tugas 8

* **Alat yang Digunakan**: Antigravity digunakan untuk membantu merancang rencana implementasi `ExperienceFormPage`, mengekstrak helper validasi di `lib/utils/form_validators.dart`, menghubungkan navigasi `LeftDrawer` dan `ItemCard`, serta menyusun dan memperbaiki widget test di `test/widget_test.dart`.
* **Strategi Prompting**: Meminta perencanaan struktur file dan pembagian commit terlebih dahulu sebelum menulis kode, lalu mengeksekusi perubahan secara bertahap per fitur sambil memverifikasi setiap tahap lewat `flutter analyze` dan `flutter test`.

#### Log Prompting Tugas 8

**Prompt 1:**
> Sekarang waktunya tugas 8. Apa aja requirements nya, planning aja dulu

**Respons AI:**
> Berikut adalah rencana lengkap (planning saja dulu) untuk mengerjakan Tugas 8 agar memenuhi seluruh checklist dan mengincar nilai 4.0 tanpa *overcomplicated*.
>
> **1. Apa Saja yang Harus Dilakukan di Tugas 8**
> * **Halaman Formulir Baru di `lib/screens/`**:
>   * Membuat halaman formulir baru sebagai `StatefulWidget` menggunakan `Form` dan `GlobalKey<FormState>` untuk salah satu bagian portofolio kustom Anda (bukan `Project`).
>   * Minimal 3 input yang sesuai tipe data modelnya, dilengkapi validasi (menolak kosong / hanya spasi, memeriksa batas panjang, format URL, atau urutan tanggal jika ada).
>   * Menggunakan `Scaffold` dan `AppBar` dengan tema yang konsisten dengan halaman utama, serta dibungkus widget penggulir (`SingleChildScrollView`) agar tetap bisa diakses di layar sempit atau saat keyboard muncul.
> * **Navigasi dari Halaman Utama & `LeftDrawer`**:
>   * Menambahkan kartu aksi baru di halaman utama (`lib/screens/menu.dart`) yang membuka formulir baru menggunakan `Navigator.push()` (supaya bisa kembali lewat tombol Back).
>   * Menambahkan opsi baru di `LeftDrawer` (`lib/widgets/left_drawer.dart`) dengan tetap mempertahankan opsi *Home* dan *Add Project*, lalu memasang `LeftDrawer` yang sama di halaman formulir baru.
> * **Validasi & Dialog Ringkasan**:
>   * Tombol **Simpan** memanggil `_formKey.currentState!.validate()`. Jika tidak valid, tampilkan pesan kesalahan di kolom terkait.
>   * Jika seluruh input valid, tampilkan ringkasan seluruh isian di `AlertDialog` melalui `showDialog()` dengan tombol `OK` / `Tutup` untuk menutup dialog dan mereset form.
> * **Kualitas Kode, Pengujian, & Dokumentasi**:
>   * `flutter analyze` bersih (`No issues found!`) dan pengujian berjalan baik.
>   * Memperbarui `README.md` dengan bagian `### Tugas 8` (4 pertanyaan reflektif) + AI Disclosure tanpa menghapus jawaban Assignment 7.
>
> **2. Rancangan Teknis & Strategi Nilai 4.0 (Tetap Simpel)**
>
> Dari dua model kustom di backend Django Anda (`Experience` dan `Skill`), saya merekomendasikan `Experience` (`lib/screens/experience_form.dart`) karena atributnya secara alami cocok dengan seluruh tipe input & validasi yang dicontohkan di soal:
>
> | Field Model Experience | Widget Input di Flutter | Aturan Validasi |
> | :--- | :--- | :--- |
> | `title` (`max_length=255`) | `TextFormField` | Wajib diisi, bukan hanya spasi, maks. 255 karakter |
> | `category` (6 pilihan) | `DropdownButtonFormField<String>` | `Full-Time`, `Part-Time`, `Internship`, `Research`, `Volunteer`, `Freelance` (pakai `initialValue`) |
> | `description` | `TextFormField` (`maxLines: 4`) | Wajib diisi, bukan hanya spasi |
> | `thumbnail` (URL opsional) | `TextFormField` (`TextInputType.url`) | Boleh kosong; jika diisi wajib URL valid (`http://` atau `https://`) |
> | `is_ongoing` | `SwitchListTile` | Default `true`; jika dimatikan (`false`), pemilih Tanggal Selesai otomatis muncul |
> | `started_at` & `ended_at` | `FormField<DateTime>` + `showDatePicker()` | Tanggal mulai wajib dipilih; jika `!is_ongoing`, tanggal selesai wajib dipilih dan tidak boleh sebelum tanggal mulai |
>
> **Poin ekstra yang simpel untuk mengincar nilai 4.0:**
> * **Code Quality (4.0)**: Memisahkan helper validasi ke `lib/utils/form_validators.dart` agar bersih/modular, menambahkan docstrings (`///`) informatif, serta menyelaraskan warna `AppBar` dan `DrawerHeader` memakai `Theme.of(context).colorScheme.primary` (konsisten lintas semua halaman, sekaligus langsung jadi bukti konkret untuk Pertanyaan Reflektif #2).
> * **Functionality & UX (4.0)**: Integrasi `showDatePicker()` di dalam `FormField<DateTime>` (sehingga pesan error tanggal ikut muncul saat tekan **Simpan**), toggle dinamis `SwitchListTile` untuk status Ongoing, dan validasi URL.
> * **Automated Testing**: Memperluas `test/widget_test.dart` untuk menguji navigasi dari kartu & drawer, penolakan input tidak valid, serta munculnya `AlertDialog` ringkasan saat input valid.

#### Analisis Keterbatasan AI & Perbaikan Manual Tugas 8
* **Overflow pada `DrawerHeader` di `LeftDrawer`**: Saat pengujian widget drawer Tugas 8 dijalankan, ditemukan error `RenderFlex overflowed by 78 pixels` pada `Column` di dalam `DrawerHeader` karena ukuran teks judul 30 dan subtitle 15 bawaan dari implementasi Tutorial 09 melebihi tinggi tetap `DrawerHeader`. Ukuran font disesuaikan menjadi 20 dan 13 dengan `MainAxisAlignment.center` supaya aman di layar sempit maupun lingkungan test.
* **Sinkronisasi Scroll dan Floating `SnackBar` pada Widget Test**: Pengujian awal di `test/widget_test.dart` sempat gagal karena `tester.ensureVisible()` tidak otomatis menjalankan `pumpAndSettle()` sehingga koordinat sentuhan masih membaca posisi scroll lama, serta floating `SnackBar` navigasi dari halaman utama sempat menutupi tombol `Simpan`. Test diperbaiki dengan menambahkan helper `_scrollAndTap` yang selalu menjalankan `pumpAndSettle()` setelah scroll dan menyembunyikan `SnackBar` navigasi sebelum interaksi tombol form.
* **Overflow `InfoCard` pada Layar HP Sempit**: Pengujian widget awal dari AI hanya memakai ukuran layar default sehingga bug layout pada layar HP sempat terlewat. Saat aplikasi diuji langsung di Chrome pada viewport `390x844`, muncul error `RenderFlex overflowed by 0.245 pixels on the right` pada `Row` ketiga `InfoCard` di `lib/screens/menu.dart` karena lebar kartu sebelumnya masih dihitung lewat `MediaQuery.of(context).size.width / 3.5` tanpa memperhitungkan margin bawaan `Card`, membuat angka NPM ikut terpotong dan tinggi kartu tidak rata. Saya perbaiki dengan membungkus ketiga `InfoCard` memakai `Expanded` di dalam `IntrinsicHeight` dan `Row` dengan `CrossAxisAlignment.stretch`, menghapus lebar fixed tersebut, menyesuaikan padding dan ukuran font kartu serta `childAspectRatio: 1.2` pada `GridView.count`, lalu menambahkan widget test khusus viewport `360x800` di `test/widget_test.dart` supaya masalah overflow serupa langsung tertangkap saat pengujian.

---

### Assignment 9

#### 1. Penggunaan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` dibanding Raw `Map<String, dynamic>`
Memakai `@JsonSerializable(fieldRename: FieldRename.snake)` memberi jaminan tipe data yang kuat sejak waktu kompilasi dan otomatis menerjemahkan penamaan field `camelCase` di Dart seperti `isOngoing` atau `vouchCount` menjadi `snake_case` seperti `is_ongoing` atau `vouch_count` sesuai kontrak Django REST Framework, sehingga widget tidak perlu merakit `Map<String, dynamic>` mentah yang rawan salah ketik key atau salah tipe data sampai baru ketahuan saat runtime. Sementara itu, `@JsonKey(includeToJson: false)` memastikan field read-only yang dikelola server seperti `id`, `categoryDisplay`, `startedAt`, `endedAt`, `vouchCount`, `isVouched`, dan `vouchedByNames` tetap terbaca saat `Experience.fromJson()` tetapi tidak ikut dikirim keluar lewat `toJson()`. Pada model `Experience`, pola ini mencegah silent bug ketika payload `POST` atau `PATCH` di `ApiClient` secara tidak sengaja mengirim key `isOngoing: false` alih-alih `is_ongoing` sehingga diabaikan oleh `ExperienceSerializer` dan tersimpan memakai nilai default `is_ongoing` bernilai `true`, sekaligus menjaga payload tetap bersih tanpa mengirim field read-only seperti `id: null` dan `started_at`.

---

#### 2. Alasan Inisialisasi `Future` di `initState()` bukan di `build()` serta Alasan `ApiClient` Melempar `ApiException`
Method `build()` di Flutter bisa dipanggil ulang berkali-kali setiap kali state berubah, tema atau widget parent diperbarui, maupun saat ukuran layar berubah. Jika pemanggilan `context.read<ApiClient>().getExperiences()` ditaruh langsung di dalam `build()`, setiap rebuild akan membuat objek `Future` baru yang memicu request HTTP `GET` berulang-ulang tanpa henti, membuat indikator loading berkedip terus, dan membebani server. Dengan menyimpannya ke `_experiencesFuture` di dalam `initState()` pada `ExperienceListScreen`, pengambilan data awal hanya terjadi sekali saat halaman dibuka dan baru diulang secara sadar saat user menarik `RefreshIndicator` atau menekan tombol `Retry` lewat `_reload()`. Untuk penanganan error di `ApiClient`, melempar `ApiException` yang membawa `statusCode` dan `message` jauh lebih baik daripada mengembalikan `null` pada response non-2xx karena nilai `null` menyamarkan penyebab kegagalan dan mudah tertukar dengan kondisi data kosong. Dengan `ApiException`, `FutureBuilder` otomatis menangkap error lewat `snapshot.hasError` untuk menampilkan pesan gagal dan tombol `Retry`, sementara `ExperienceFormPage` dan `ProjectFormPage` bisa membedakan error validasi `400`, izin akses `403`, atau error server `500` dari masalah token lewat `e.isAuthFailure` untuk status `401` maupun `403` invalid token, lalu menghapus sesi di `AuthState` dan mengarahkan user login ulang.

---

#### 3. Perbandingan `SessionAuthentication` Django dengan `TokenAuthentication` DRF serta Alasan Keduanya Dipakai Bersama
`SessionAuthentication` mengandalkan cookie `sessionid` yang dikelola otomatis oleh browser pada setiap request web dan mewajibkan header `X-CSRFToken` pada operasi yang mengubah data agar aman dari serangan CSRF. Sebaliknya, `TokenAuthentication` tidak bergantung pada cookie session maupun CSRF token karena client menukar username dan password ke `/api/v1/auth/token/` untuk mendapatkan string token, lalu mengirimkan header `Authorization: Token <key>` secara eksplisit di setiap request terautentikasi. Aplikasi `myportofolio_mobile` memilih `TokenAuthentication` karena `package:http` di Flutter adalah HTTP client biasa yang tidak otomatis menyimpan cookie dan mengelola token CSRF seperti browser, sekaligus menjaga alur autentikasi tetap konsisten di Android, emulator, maupun Flutter Web. Di sisi backend Django, `SessionAuthentication` tetap diaktifkan bersamaan supaya halaman web portofolio yang memakai AJAX Fetch API dari Tutorial 07, halaman Django Admin, dan browsable API DRF di browser tetap berfungsi normal.

---

#### 4. Peran Job `build` dan `build_apk` di `.github/workflows/main.yaml` serta Alasan File `*.g.dart` Di-gitignore
Di dalam `.github/workflows/main.yaml`, job `build` memanggil reusable workflow `flutter_package.yml@v2` dari `very_good_workflows` sebagai gerbang kualitas otomatis setiap kali ada push ke `main` atau pull request. Di balik layar, `very_good_workflows` memasang dependencies, menjalankan langkah `setup` yaitu `dart run build_runner build --delete-conflicting-outputs`, mengecek kerapian format lewat `dart format`, menjalankan pemeriksaan statis lewat `flutter analyze`, dan mengeksekusi seluruh automated test lewat `flutter test` dengan perhitungan coverage yang mengecualikan `**/*.g.dart`. Setelah job `build` sukses karena adanya ketergantungan `needs: build`, job `build_apk` berjalan di runner Ubuntu memakai Java 17 dan Flutter stable untuk menjalankan `flutter build apk --release` lalu mengunggah `app-release.apk` sebagai artifact `app-release-apk` yang bisa diunduh. File `*.g.dart` dimasukkan ke `.gitignore` dan dikecualikan di `analysis_options.yaml` karena merupakan kode turunan hasil generate otomatis oleh `build_runner`, bukan source code manual, sehingga mengecualikannya menjaga diff Git tetap bersih, menghindari merge conflict yang tidak perlu, dan mencegah kode generated tidak sinkron dengan model aslinya. CI tetap bisa menganalisis dan membangun aplikasi karena baik job `build` maupun `build_apk` menjalankan `dart run build_runner build --delete-conflicting-outputs` secara langsung sebelum `flutter analyze`, `flutter test`, dan `flutter build apk --release`.

---

#### Pengungkapan Penggunaan AI Tugas 9

* **Alat yang Digunakan**: Antigravity digunakan untuk membantu merencanakan struktur integrasi `Experience` dan pembagian commit berkala, menyusun implementasi model `@JsonSerializable`, method CRUD di `ApiClient`, halaman list, detail, dan form, serta menyusun unit test `MockClient` dan widget test.
* **Strategi Prompting**: Meminta perencanaan arsitektur dan pembagian commit terlebih dahulu sebelum menulis kode, lalu mengerjakan implementasi secara bertahap per lapisan mulai dari model, service API, tampilan layar, navigasi, hingga automated test sambil menjalankan `dart format`, `flutter analyze`, dan `flutter test` di setiap tahap.

#### Log Prompting Tugas 9

**Prompt 1:**
> Sekarang coba planning dulu buat assignment-9 seperti biasa.

**Respons AI:**
> Berikut rencana lengkap (**planning saja dulu**) untuk mengerjakan **Individual Assignment 9** agar mencapai **nilai 4.0** di semua rubrik secara rapi dan bertahap.
>
> **1. Temuan Penting Sebelum Implementasi (Mencegah Bug Integrasi)**
> 1. **Format `category` pada `ExperienceSerializer` (Wajib Lowercase Slug)**:
>    * Di `ExperienceFormPage` (`lib/screens/experience_form.dart`) dari Tugas 8, pilihan dropdown sebelumnya bernilai `'Full-Time'`, `'Part-Time'`, `'Internship'`, dst.
>    * Padahal `ExperienceSerializer` (`main/serializers.py`, model Django `Experience.EXPERIENCE_CHOICES`) mensyaratkan slug huruf kecil: `'full-time'`, `'part-time'`, `'internship'`, `'research'`, `'volunteer'`, `'freelance'`. Jika dikirim `'Full-Time'`, backend akan menolak dengan `400 Bad Request`.
>    * **Solusi**: Memakai mapping slug → label tampilan (`'full-time': 'Full-Time'`) di dropdown agar UI tetap rapi dan payload sesuai DRF.
> 2. **Penyelarasan Field `Experience` dengan DRF**:
>    * Field yang dikirim saat `POST`/`PATCH`: `title`, `description`, `category`, `thumbnail` (opsional, default `''`), `is_ongoing` (boolean).
>    * Field *read-only* dari server (`@JsonKey(includeToJson: false)`): `id`, `category_display`, `started_at`, `ended_at`, `vouch_count`, `is_vouched`, `vouched_by_names`.
>    * Karena `started_at` (`auto_now_add=True`) dan `ended_at` (diatur otomatis dari `is_ongoing`) bersifat *read-only* di serializer Django, kita selaraskan `ExperienceFormPage` ke field serializer tersebut (sama seperti Tutorial 10 menyelaraskan `ProjectFormPage` ke `ProjectSerializer`).
> 3. **Penanganan Token Dihapus (`401` / `Invalid token`)**:
>    * Karena backend Django mendahulukan `SessionAuthentication` agar seluruh test `403` dari Tugas 6 tetap lulus, saat token dihapus di Django Admin backend bisa mengembalikan `401` atau `403` dengan detail `"Invalid token."`.
>    * Pada Flutter, kita akan menangani **`e.statusCode == 401` maupun `e.statusCode == 403` yang berisi `"Invalid token"`** dengan membersihkan sesi (`AuthState.logout()`) dan memunculkan kembali `LoginScreen` sesuai *Testing Tip* di soal.
>
> **2. Rencana Perubahan & Fitur Ekstra (Target Nilai 4.0)**
>
> Selain memenuhi seluruh checklist wajib (Model `@JsonSerializable`, public `GET` List + Detail, auth-guarded `POST` Form, dan CI/CD hijau + badge), kita tambahkan dua fitur bernilai tinggi dari rubrik **4.0** yang tetap simpel:
> * **Edit (`PATCH`) & Delete (`DELETE`) terautentikasi** untuk `Experience` langsung dari `ExperienceDetailScreen` (Edit memakai ulang `ExperienceFormPage` agar tidak duplikasi kode, Delete dilengkapi konfirmasi `AlertDialog` dan otomatis me-refresh list).
> * **Unit Test `ApiClient` & `AuthState` dengan `MockClient`** (`test/api_client_test.dart`) + pembaruan `test/widget_test.dart` (menguji List/Detail/Create/Edit/Delete/401 `Experience` dan memastikan CI `very_good_workflows` tetap hijau 100%).
>
> **Struktur file baru/diubah di `myportofolio_mobile`:**
> ```text
> lib/
> ├── models/
> │   └── experience.dart               [BARU] @JsonSerializable(fieldRename: FieldRename.snake) + build_runner
> ├── services/
> │   └── api_client.dart               [UBAH] tambah getExperiences, createExperience, updateExperience, deleteExperience
> ├── screens/
> │   ├── experience_list_screen.dart   [BARU] FutureBuilder (initState) + RefreshIndicator + loading/error/empty states
> │   ├── experience_detail_screen.dart [BARU] detail seluruh field + tombol Edit (PATCH) & Delete (DELETE) ber-guard
> │   ├── experience_form.dart          [UBAH] selaraskan field DRF + auth guard + POST/PATCH + 401 handling
> │   └── menu.dart                     [UBAH] tambah kartu aksi "Lihat Pengalaman" (atau arahkan jelas ke ExperienceListScreen)
> └── widgets/
>     ├── left_drawer.dart              [UBAH] tambah "View Experience" & guard "Add Experience" dengan ensureLoggedIn
>     └── project_card.dart             [UBAH] navigasi "Lihat Pengalaman" -> ExperienceListScreen & guard "Tambah Pengalaman"
> test/
> ├── api_client_test.dart              [BARU] unit test MockClient untuk ApiClient & AuthState
> └── widget_test.dart                  [UBAH] tambah widget test Experience (List, Detail, Create, Edit, Delete, 401)
> README.md                             [UBAH] CI badge, setup build_runner & API_BASE_URL, link backend Django, ### Assignment 9 + AI Disclosure
> ```
>
> Kabari saya jika rencana di atas sudah cocok (atau ada penyesuaian), dan seperti biasa dokumentasi `README.md` bisa anda kerjakan setelah seluruh kode & test beres!

#### Analisis Keterbatasan AI & Perbaikan Manual Tugas 9
* **Kegagalan `build_apk` di GitHub Actions karena Versi AGP dan Gradle**: Konfigurasi awal workflow CI sempat gagal saat menjalankan `flutter build apk --release` di GitHub Actions karena runner Flutter stable menolak Android Gradle Plugin versi `9.1.0` dan memberi peringatan pada Gradle `9.3.1`. Masalah ini diperbaiki dengan menaikkan AGP ke `9.3.3` di `android/settings.gradle.kts`, memperbarui Gradle wrapper ke `9.5.0` di `android/gradle/wrapper/gradle-wrapper.properties`, serta menambahkan langkah setup Java 17 di `.github/workflows/main.yaml`.
* **Perbedaan Status `403` dan `401` untuk Token yang Dicabut di DRF**: Karena backend Django meletakkan `SessionAuthentication` sebelum `TokenAuthentication` agar pengujian akses anonim `403` dari Tugas 6 tetap lolos, token yang dihapus di Django Admin mengembalikan status `403` dengan pesan `Invalid token.` alih-alih `401`. Pengecekan awal yang hanya memeriksa `statusCode == 401` tidak menangkap kasus tersebut, sehingga diperbaiki lewat getter `ApiException.isAuthFailure` di `lib/services/api_client.dart` agar menangani `401` maupun `403` dengan pesan invalid token.
* **Loading Spinner Tetap Berputar di Balik `AlertDialog` Form**: Pada implementasi awal `ProjectFormPage`, pemanggilan `await showDialog()` berada di dalam blok `try` sebelum `finally` mengubah `_isSubmitting` menjadi `false`, sehingga spinner di tombol simpan terus berputar selama dialog terbuka dan memicu timeout `pumpAndSettle()` saat pengujian widget. Status `_isSubmitting` disesuaikan agar direset sebelum dialog ditampilkan di `ProjectFormPage` maupun `ExperienceFormPage`.
* **Penyesuaian Kartu `Login` dan `Logout` Menjadi Dinamis**: Pada susunan awal beranda, tombol `Login` dan `Logout` tampil bersamaan secara statis sehingga terasa kurang wajar baik saat belum login maupun sudah login. Tata letak di `lib/screens/menu.dart` diperbaiki agar tetap simetris dengan grid 2x2 untuk menu portofolio dan satu kartu `Login` atau `Logout` dinamis di bawahnya yang otomatis mengikuti `AuthState.isLoggedIn`.
