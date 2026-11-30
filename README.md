[![CI](https://github.com/gingabvx/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/gingabvx/myportofolio_mobile/actions/workflows/main.yaml)

Nama : Rama

NPM : 2506606490

Kelas : PBP D


## Instruksi Setup Menjalankan Proyek
Untuk run proyek aplikasi mobile Flutter ini secara lokal, lakukan langkah-langkah berikut:
1. Pull versi terbaru atau clone repositori ini.
2. Buka terminal dan arahkan ke dalam root direktori proyek (`myportofolio_mobile`).
3. Pastikan Flutter SDK sudah terinstal dan terdaftar di PATH, lalu cek dengan command: `flutter doctor`
4. Unduh seluruh dependensi proyek dengan command: `flutter pub get`
5. Hasilkan berkas `*.g.dart` (model `@JsonSerializable`) dengan command: `dart run build_runner build --delete-conflicting-outputs`. Berkas `*.g.dart` sengaja di-`.gitignore`, jadi langkah ini wajib dijalankan setelah clone dan setiap kali model diubah.
6. Siapkan backend Django: clone dan jalankan repositori backend (https://github.com/gingabvx/myportofolio) dengan `python manage.py runserver`, atau pakai backend yang sudah di-deploy di https://narendra-rama51-myportofolio.pws.cs.ui.ac.id. Operasi baca (daftar dan detail Projects serta Academic) bersifat publik, sedangkan operasi tulis memerlukan login (token) dengan akun pemilik portofolio.
7. Cek kebersihan kode dengan command: `flutter analyze` (harus menampilkan "No issues found!") dan jalankan pengujian dengan `flutter test`
8. Jalankan aplikasi di Google Chrome dengan command: `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000`
9. Untuk menjalankan di Android Emulator atau perangkat fisik (USB Debugging aktif), pastikan perangkat terdeteksi lewat `flutter devices`, lalu jalankan: `flutter run` (default memakai `http://10.0.2.2:8000`, yaitu localhost komputer dari emulator). Untuk memakai backend yang sudah di-deploy: `flutter run --dart-define=API_BASE_URL=https://narendra-rama51-myportofolio.pws.cs.ui.ac.id`
10. Saat aplikasi berjalan, tekan `r` di terminal untuk Hot Reload atau `R` untuk Hot Restart.

CI/CD: workflow GitHub Actions (`.github/workflows/main.yaml`) menjalankan `very_good_workflows` lalu membangun APK release yang bisa diunduh sebagai artefak `app-release-apk`. Alamat backend pada APK diambil dari variabel repositori `API_BASE_URL` (Settings > Secrets and variables > Actions > Variables) dan memakai URL backend yang sudah di-deploy jika variabel itu belum diisi.

### Tugas 7

1. Widget tree adalah susunan widget berbentuk pohon. Di Flutter hampir semua tampilan adalah widget dan sebuah widget bisa berisi widget lain. Widget yang membungkus disebut parent dan yang dibungkus disebut child. Di proyek ini, akarnya adalah `MaterialApp` yang punya child `MyHomePage`, lalu `Scaffold`, lalu `AppBar` dan `Padding` yang berisi `Column`, dan seterusnya sampai ke `InfoCard` dan `ItemCard`. Parent yang memberi batas ukuran dan menentukan posisi child-nya, sedangkan data diturunkan dari parent ke child lewat konstruktor, contohnya `InfoCard(title: 'NPM', content: npm)`. Kalau ada yang perlu berubah, Flutter hanya membangun ulang bagian pohon yang terkait.

2. Widget yang saya gunakan di proyek ini:
   - `MyApp`: widget root buatan sendiri yang mengembalikan `MaterialApp`.
   - `MaterialApp`: pembungkus aplikasi bergaya Material, mengatur tema dan halaman awal (`home`).
   - `MyHomePage`: halaman menu utama yang merakit seluruh tampilan.
   - `Scaffold`: kerangka dasar halaman (AppBar, body, dan tempat SnackBar muncul).
   - `AppBar`: bar judul di bagian atas halaman.
   - `Text`: menampilkan teks seperti judul kartu, isi kartu, pesan sambutan, dan nama tombol.
   - `Padding`: memberi jarak di sekeliling child, juga dipakai sebagai spasi kecil antara ikon dan teks.
   - `Column`: menyusun child secara vertikal.
   - `Row`: menyusun tiga `InfoCard` secara horizontal.
   - `SizedBox`: memberi jarak kosong dengan ukuran tetap.
   - `Center`: menaruh child di tengah.
   - `GridView.count`: menampilkan tombol dalam kisi 3 kolom.
   - `InfoCard`: widget reusable buatan sendiri untuk kartu NPM, Name, dan Class.
   - `Card`: kartu ber-elevasi yang menjadi dasar `InfoCard`.
   - `Container`: kotak yang mengatur lebar dan padding di dalam `InfoCard` dan `ItemCard`.
   - `ItemCard`: widget reusable buatan sendiri untuk tombol aksi.
   - `Material`: permukaan yang memberi warna latar (`item.color`) dan sudut membulat pada `ItemCard`.
   - `InkWell`: area yang bisa ditekan dengan efek ripple dan menjalankan `onTap`.
   - `Icon`: menampilkan ikon pada tombol.
   - `ScaffoldMessenger` dan `SnackBar`: menampilkan pesan singkat di bawah layar saat tombol ditekan.

   `ItemHomepage` bukan widget, tapi kelas model yang menyimpan nama, ikon, dan warna tiap tombol.

3. `MaterialApp` berfungsi menyiapkan hal-hal yang dibutuhkan aplikasi bergaya Material Design, seperti tema (`ThemeData` dan `colorScheme`), navigasi antarhalaman, `MediaQuery`, dan `ScaffoldMessenger` yang dipakai oleh `SnackBar`. Lewat properti `home` kita menentukan halaman pertama yang tampil, yaitu `MyHomePage`. Widget seperti `Scaffold`, `AppBar`, `Card`, dan `SnackBar` mengambil tema dan konteks dari widget di atasnya. Karena itu `MaterialApp` ditaruh sebagai root supaya semua widget di bawahnya bisa mengakses tema dan navigasi yang sama.

4. `StatelessWidget` adalah widget yang tampilannya hanya bergantung pada data yang diterimanya dan tidak punya state yang berubah. `StatefulWidget` punya objek `State` yang bertahan antar-rebuild, dan tampilannya diperbarui dengan `setState()`. Kita memilih `StatelessWidget` untuk tampilan yang statis, seperti `MyHomePage`, `InfoCard`, dan `ItemCard` di proyek ini karena datanya tetap. Kita memakai `StatefulWidget` kalau ada data lokal yang berubah dan memengaruhi tampilan, contohnya counter bawaan Flutter yang angkanya bertambah saat tombol ditekan, isian form, atau animasi.

5. `BuildContext` adalah penanda posisi sebuah widget di dalam widget tree. Dengan context, sebuah widget bisa mencari data atau widget di atasnya (ancestor), misalnya lewat `Theme.of(context)`, `MediaQuery.of(context)`, dan `ScaffoldMessenger.of(context)`. Context ini diberikan Flutter sebagai parameter di method `build(BuildContext context)`. Di proyek ini, `MyHomePage` memakai `Theme.of(context).colorScheme.primary` untuk warna `AppBar`, `InfoCard` memakai `MediaQuery.of(context).size.width / 3.5` untuk lebar kartu, dan `ItemCard` memakai `ScaffoldMessenger.of(context)` untuk menampilkan `SnackBar`.

6. Hot reload memasukkan kode Dart yang baru ke aplikasi yang sedang berjalan lalu membangun ulang tampilannya, dan state aplikasi tetap dipertahankan sehingga prosesnya sangat cepat. Hot restart memuat ulang seluruh kode dan menjalankan `main()` dari awal sehingga state hilang, tapi masih lebih cepat daripada menjalankan ulang aplikasi. Kita tidak bisa hanya mengandalkan hot reload ketika mengubah `main()`, variabel global atau static, `initState`, atau mengubah `StatefulWidget` menjadi `StatelessWidget` (seperti yang dilakukan di Tutorial 08) karena butuh hot restart. Full restart (stop lalu `flutter run` lagi) diperlukan ketika mengubah `pubspec.yaml` (dependensi atau aset) atau konfigurasi native seperti `AndroidManifest.xml` dan Gradle.


#### Disclosure AI
Saya menggunakan Claude AI untuk membantu dalam pembuatan dokumentasi di README.md, terutama dalam pembuatan instruksi untuk menjalankan projek ini di lokal.
https://claude.ai/share/044cf670-3a92-4bc6-a097-09955270dcf0

### Tugas 8

1. Navigator.push() digunakan untuk membuka halaman baru tanpa menghapus halaman sebelumnya sehingga pengguna masih bisa kembali memakai tombol back. Sementara itu, pushReplacement() mengganti halaman yang sedang dibuka dan pop() menutup halaman untuk kembali ke halaman sebelumnya. Dalam implementasi saya, push() digunakan untuk membuka formulir, sedangkan pushReplacement() digunakan pada menu Home di drawer agar halaman tidak menumpuk.

2. Scaffold berfungsi sebagai kerangka utama setiap halaman yang terdiri dari appBar, drawer, dan body. Saya menggunakan LeftDrawer yang sama di setiap halaman agar navigasi tetap konsisten. Selain itu, saya menggunakan tema Colors.indigo pada beberapa komponen agar warna aplikasi tetap seragam.

3. Formulir disusun menggunakan Form, SingleChildScrollView, dan Column. Saya menggunakan Padding dan SizedBox untuk mengatur jarak antarfield agar lebih rapi. Sementara itu, SingleChildScrollView digunakan agar seluruh formulir tetap bisa diakses dengan scroll ketika ukuran layar menyempit atau keyboard muncul.

4. GlobalKey<FormState> digunakan untuk mengakses kondisi formulir sehingga tombol Simpan bisa menjalankan validate() dan reset(). Setiap field memiliki validator untuk memastikan input sesuai ketentuan. Contohnya, Urutan harus berada di rentang 0-999, URL harus diawali http:// atau https://, dan Nama Institusi tidak boleh kosong atau hanya berisi spasi. Hal ini diperlukan karena pengaturan keyboard saja belum cukup untuk memastikan input yang dimasukkan valid.

#### Disclosure AI
Saya menggunakan claude untuk membantu saya dalam pengerjaan tugas 8 ini. Claude membantu dalam pembuatan step-by-step general apa yang harus saya lakukan untuk mengintegrasi form dari web ke mobile app. Selain itu, Claude juga memberikan syntax2/logic baru yang akan saya gunakan (validator baru, showDatePicker(), readOnly: true + onTap, dll). 

### Tugas 9

1. @JsonSerializable(fieldRename: FieldRename.snake) membantu menyamakan nama field Dart dengan key dari Django REST Framework, seperti starCount menjadi star_count. Field server seperti id dan jumlah bintang juga tidak ikut dikirim saat POST. Dengan begitu, model Academic mengurangi risiko salah menulis key yang baru ketahuan saat aplikasi berjalan.

2. Future daftar akademik disimpan di initState() supaya Flutter tidak mengirim request baru setiap kali halaman di-build ulang. Kalau request gagal, ApiException membawa status dan pesan error, jadi aplikasi bisa membedakan masalah seperti token tidak valid dan server yang tidak bisa diakses.

3. Aplikasi Flutter memakai TokenAuthentication dengan mengirim token lewat header Authorization. Sementara itu, SessionAuthentication tetap dipakai untuk halaman web Django yang menggunakan cookie dan CSRF. Jadi, aplikasi mobile dan web bisa memakai cara autentikasi yang sesuai.

4. Workflow CI menjalankan pembuatan file hasil build_runner, format, analisis, dan test sebelum membangun APK. File *.g.dart tidak disimpan di Git karena bisa dibuat ulang dari model. APK dibuat setelah pemeriksaan berhasil, lalu diunggah sebagai artefak yang bisa diunduh.

#### Disclosure AI
Saya menggunakan claude untuk membantu saya dalam pengerjaan tugas 9 ini. Claude membantu dalam pembuatan step-by-step general apa yang harus saya lakukan untuk menyamai apa yang sudah saya buat di tutorial dengan model Academid di django yang belum di implement di mobile app saya. 
https://claude.ai/share/7936d51b-0d60-4b7f-991d-a4bf2ca60b41