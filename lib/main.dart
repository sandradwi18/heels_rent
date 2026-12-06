import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'services/layanan_firestore.dart';
import 'widgets/lebar_konten.dart';
import 'utils/filter_sewa.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HeelsRentWebApp());
}

class HeelsRentWebApp extends StatelessWidget {
  const HeelsRentWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HeelsRent Web Portal',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6D4C8C),
          primary: const Color(0xFF6D4C8C),
          surface: const Color(0xFFFAF7F2),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF7F2),
      ),
      home: const CekStatusLogin(),
    );
  }
}

class CekStatusLogin extends StatelessWidget {
  const CekStatusLogin({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return const WebDashboardShell();
        }
        return const MasukPage();
      },
    );
  }
}

class MasukPage extends StatefulWidget {
  const MasukPage({super.key});

  @override
  State<MasukPage> createState() => _MasukPageState();
}

class _MasukPageState extends State<MasukPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiController = TextEditingController();
  final _layanan = LayananFirestore();

  String _peranDipilih = 'pelanggan';
  bool _modeDaftar = false;
  bool _sedangMemuat = false;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiController.dispose();
    super.dispose();
  }

  String _terjemahkanError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Password terlalu lemah, minimal 6 karakter';
      case 'invalid-email':
        return 'Format email belum benar';
      default:
        return 'Terjadi kesalahan autentikasi ($code)';
    }
  }

  Future<void> _kirimForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangMemuat = true);

    try {
      if (_modeDaftar) {
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (credential.user != null) {
          await credential.user!.updateDisplayName(_namaController.text.trim());
          await credential.user!.reload();
          await _layanan.pastikanProfilPengguna(
            credential.user!,
            namaInput: _namaController.text.trim(),
            peranInput: _peranDipilih,
          );
        }
      } else {
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (credential.user != null) {
          await _layanan.pastikanProfilPengguna(credential.user!);
        }
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_terjemahkanError(e.code)),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          width: 420,
        ),
      );
    } finally {
      if (mounted) setState(() => _sedangMemuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xFFE8DDF2),
                        child: Icon(Icons.diamond_outlined, size: 30, color: Color(0xFF6D4C8C)),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'HeelsRent Web Portal',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2D2235)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _modeDaftar ? 'Buat Akun Baru (Multi-Role)' : 'Masuk ke Sistem Manajemen',
                        style: const TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      const SizedBox(height: 24),
                      if (_modeDaftar) ...[
                        TextFormField(
                          controller: _namaController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama Pengguna',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().length < 3) ? 'Nama minimal 3 karakter' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _peranDipilih,
                          decoration: const InputDecoration(
                            labelText: 'Peran Akun (Role)',
                            prefixIcon: Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'pelanggan', child: Text('Pelanggan (Penyewa)')),
                            DropdownMenuItem(value: 'admin', child: Text('Admin (Pengelola Butik)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _peranDipilih = val);
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || !v.contains('@')) ? 'Format email belum benar' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.length < 6) ? 'Password minimal 6 karakter' : null,
                      ),
                      if (_modeDaftar) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _konfirmasiController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Ulangi Password',
                            prefixIcon: Icon(Icons.lock_reset),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v != _passwordController.text) ? 'Password tidak sama' : null,
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6D4C8C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _sedangMemuat ? null : _kirimForm,
                          child: _sedangMemuat
                              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : Text(_modeDaftar ? 'Daftar' : 'Masuk', style: const TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: _sedangMemuat
                            ? null
                            : () {
                                _formKey.currentState?.reset();
                                setState(() => _modeDaftar = !_modeDaftar);
                              },
                        child: Text(
                          _modeDaftar ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar',
                          style: const TextStyle(color: Color(0xFF6D4C8C), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WebDashboardShell extends StatefulWidget {
  const WebDashboardShell({super.key});

  @override
  State<WebDashboardShell> createState() => _WebDashboardShellState();
}

class _WebDashboardShellState extends State<WebDashboardShell> {
  int _selectedIndex = 0;
  final _layanan = LayananFirestore();

  @override
  void initState() {
    super.initState();
    _inisialisasiDataFirestore();
  }

  Future<void> _inisialisasiDataFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _layanan.pastikanProfilPengguna(user);
    }
    await _layanan.isiHeelsAwalJikaKosong();
  }

  void _bukaKatalog() => setState(() => _selectedIndex = 1);
  void _bukaRiwayat() => setState(() => _selectedIndex = 2);

  Future<void> _prosesPilihDanSewa(HeelsItem item) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => WebFormSewaPage(item: item)),
    );
    if (tersimpan == true) _bukaRiwayat();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final lebarLayar = MediaQuery.of(context).size.width;
    final isWide = lebarLayar >= 600;

    return StreamBuilder<String>(
      stream: _layanan.streamPeranPengguna(user.uid),
      builder: (context, peranSnap) {
        final peran = peranSnap.data ?? 'pelanggan';
        final isAdmin = peran == 'admin';

        final List<Widget> halaman = [
          WebBerandaView(
            uid: user.uid,
            peran: peran,
            layanan: _layanan,
            onKeKatalog: _bukaKatalog,
            onKeRiwayat: _bukaRiwayat,
          ),
          WebKatalogView(
            peran: peran,
            layanan: _layanan,
            onSewaDipilih: _prosesPilihDanSewa,
          ),
          WebSewaAktifView(
            uid: user.uid,
            peran: peran,
            layanan: _layanan,
            onKeKatalog: _bukaKatalog,
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF6D4C8C),
            foregroundColor: Colors.white,
            elevation: 2,
            title: Row(
              children: [
                const Icon(Icons.diamond_outlined, size: 22),
                const SizedBox(width: 8),
                const Text('HeelsRent', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isAdmin ? Colors.amber.shade700 : Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAdmin ? 'ADMIN' : 'PELANGGAN',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
            actions: [
              if (isWide)
                StreamBuilder<String>(
                  stream: _layanan.streamNamaPengguna(user.uid),
                  builder: (context, snap) {
                    final nama = snap.data ?? user.displayName ?? user.email ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Center(child: Text(nama, style: const TextStyle(fontSize: 13, color: Colors.white70))),
                    );
                  },
                ),
              IconButton(
                tooltip: 'Keluar',
                icon: const Icon(Icons.logout),
                onPressed: () => FirebaseAuth.instance.signOut(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      extended: lebarLayar > 1050,
                      backgroundColor: Colors.white,
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                      indicatorColor: const Color(0xFFE8DDF2),
                      selectedIconTheme: const IconThemeData(color: Color(0xFF6D4C8C)),
                      selectedLabelTextStyle: const TextStyle(color: Color(0xFF6D4C8C), fontWeight: FontWeight.bold),
                      destinations: [
                        const NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Beranda')),
                        const NavigationRailDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: Text('Katalog Heels')),
                        NavigationRailDestination(
                          icon: const Icon(Icons.assignment_turned_in_outlined),
                          selectedIcon: const Icon(Icons.assignment_turned_in),
                          label: Text(isAdmin ? 'Kelola Pesanan' : 'Sewa Saya'),
                        ),
                      ],
                    ),
                    const VerticalDivider(thickness: 1, width: 1),
                    Expanded(child: LebarKonten(lebarMaks: 1000, child: halaman[_selectedIndex])),
                  ],
                )
              : LebarKonten(lebarMaks: 1000, child: halaman[_selectedIndex]),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  indicatorColor: const Color(0xFFE8DDF2),
                  destinations: [
                    const NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Beranda'),
                    const NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'Katalog'),
                    NavigationDestination(
                      icon: const Icon(Icons.assignment_turned_in_outlined),
                      selectedIcon: const Icon(Icons.assignment_turned_in),
                      label: isAdmin ? 'Pesanan' : 'Sewa Saya',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class WebBerandaView extends StatelessWidget {
  final String uid;
  final String peran;
  final LayananFirestore layanan;
  final VoidCallback onKeKatalog;
  final VoidCallback onKeRiwayat;

  const WebBerandaView({
    super.key,
    required this.uid,
    required this.peran,
    required this.layanan,
    required this.onKeKatalog,
    required this.onKeRiwayat,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isAdmin = peran == 'admin';

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder<String>(
            stream: layanan.streamNamaPengguna(uid),
            builder: (context, snap) {
              final nama = snap.data ?? 'Pengguna';
              return Text(
                'Halo, $nama!',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D2235)),
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD8B4FE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user, color: Color(0xFF6D4C8C), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isAdmin ? 'Mode Pengelola Butik (Admin)' : 'Panduan Alur Penyewaan',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF581C87)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isAdmin
                      ? 'Anda dapat memantau seluruh pesanan penyewaan dari semua pelanggan dan menyetujui atau menolak pengajuan sewa.'
                      : 'Langkah 1: Pilih unit di Katalog Heels → Langkah 2: Isi jadwal & data penyewa → Langkah 3: Pantau persetujuan di Sewa Saya.',
                  style: const TextStyle(fontSize: 13.5, color: Colors.black87),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          StreamBuilder<List<TransaksiSewa>>(
            stream: layanan.streamSewaBerdasarkanPeran(uid, peran),
            builder: (context, snapSewa) {
              final daftarSewa = snapSewa.data ?? [];
              final ringkasan = hitungStatusSewa(daftarSewa);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAdmin ? 'Ringkasan Seluruh Pesanan Masuk' : 'Ringkasan Status Penyewaan Saya',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D2235)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _buildStatusCard('Menunggu', ringkasan['Menunggu'] ?? 0, Colors.orange.shade800)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatusCard('Disetujui', ringkasan['Disetujui'] ?? 0, Colors.green.shade700)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatusCard('Dikirim', ringkasan['Barang Dikirim'] ?? 0, Colors.blue.shade700)),
                      const SizedBox(width: 10), 
                      Expanded(child: _buildStatusCard('Ditolak', ringkasan['Ditolak'] ?? 0, Colors.red.shade700)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Total ${ringkasan[statusSemua] ?? 0} transaksi tercatat', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6D4C8C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: isAdmin ? onKeRiwayat : onKeKatalog,
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                isAdmin ? 'Verifikasi Pesanan Masuk' : 'Mulai Penyewaan (Pilih Unit di Katalog)',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String label, int angka, Color warna) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        child: Column(
          children: [
            Text('$angka', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: warna)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class WebKatalogView extends StatelessWidget {
  final String peran;
  final LayananFirestore layanan;
  final void Function(HeelsItem) onSewaDipilih;

  const WebKatalogView({
    super.key,
    required this.peran,
    required this.layanan,
    required this.onSewaDipilih,
  });

  bool get _isAdmin => peran == 'admin';

  Future<void> _bukaFormHeels(BuildContext context, {HeelsItem? itemEdit}) async {
    await showDialog(
      context: context,
      builder: (ctx) => WebFormHeelsDialog(layanan: layanan, itemEdit: itemEdit),
    );
  }

  Future<void> _konfirmasiHapusHeels(BuildContext context, HeelsItem item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Varian Heels?'),
        content: Text('Unit "${item.nama} (${item.kode})" akan dihapus permanen dari katalog.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;
    await layanan.hapusHeels(item.kode);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Unit ${item.nama} berhasil dihapus dari katalog.'),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildGambarHeels(String url) {
    if (url.trim().isEmpty) {
      return Container(
        height: 185,
        width: double.infinity,
        color: const Color(0xFFF3E8FF),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.diamond_outlined, size: 42, color: Color(0xFF6D4C8C)),
            SizedBox(height: 6),
            Text('Foto belum tersedia', style: TextStyle(fontSize: 12, color: Color(0xFF6D4C8C))),
          ],
        ),
      );
    }

    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 36, 12, 8),
      child: Image.network(
        url.trim(),
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        },
        errorBuilder: (context, error, stackTrace) {
          return const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image_outlined, size: 36, color: Colors.black38),
              SizedBox(height: 4),
              Text('Gambar tidak dapat dimuat', style: TextStyle(fontSize: 11.5, color: Colors.black45)),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text('Katalog Koleksi Sepatu Heels', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              if (_isAdmin)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D4C8C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _bukaFormHeels(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Varian'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<List<HeelsItem>>(
              stream: layanan.streamDaftarHeels(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('Belum ada koleksi sepatu heels di katalog.'));
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final duaKolom = constraints.maxWidth >= 680;
                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: duaKolom ? 2 : 1,
                        mainAxisExtent: 365,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          color: Colors.white,
                          elevation: 2,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  _buildGambarHeels(item.gambarUrl),
                                  Positioned(
                                    top: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: const Color(0xFFE8DDF2), borderRadius: BorderRadius.circular(6)),
                                      child: Text(item.kode, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6D4C8C), fontSize: 12)),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: item.tersedia ? Colors.green.shade50 : Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item.tersedia ? 'Tersedia' : 'Tidak Tersedia',
                                        style: TextStyle(
                                          color: item.tersedia ? Colors.green.shade700 : Colors.red.shade700,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 4),
                                          Text('Ukuran: ${item.size}  •  Tinggi Hak: ${item.tinggiHak}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Rp ${item.hargaPerHari}/hari', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF6D4C8C))),
                                          if (_isAdmin)
                                            Row(
                                              children: [
                                                IconButton(
                                                  tooltip: 'Ubah Varian',
                                                  icon: const Icon(Icons.edit_outlined, color: Color(0xFF6D4C8C)),
                                                  onPressed: () => _bukaFormHeels(context, itemEdit: item),
                                                ),
                                                IconButton(
                                                  tooltip: 'Hapus Varian',
                                                  icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                                                  onPressed: () => _konfirmasiHapusHeels(context, item),
                                                ),
                                              ],
                                            )
                                          else
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: item.tersedia ? const Color(0xFF6D4C8C) : Colors.grey.shade300,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              ),
                                              onPressed: item.tersedia ? () => onSewaDipilih(item) : null,
                                              child: const Text('Sewa Unit'),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class WebFormHeelsDialog extends StatefulWidget {
  final LayananFirestore layanan;
  final HeelsItem? itemEdit;

  const WebFormHeelsDialog({super.key, required this.layanan, this.itemEdit});

  @override
  State<WebFormHeelsDialog> createState() => _WebFormHeelsDialogState();
}

class _WebFormHeelsDialogState extends State<WebFormHeelsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _sizeController = TextEditingController();
  final _tinggiHakController = TextEditingController();
  final _hargaController = TextEditingController();
  final _gambarUrlController = TextEditingController();
  bool _tersedia = true;
  bool _sedangMenyimpan = false;

  bool get _modeEdit => widget.itemEdit != null;

  @override
  void initState() {
    super.initState();
    if (_modeEdit) {
      final e = widget.itemEdit!;
      _kodeController.text = e.kode;
      _namaController.text = e.nama;
      _sizeController.text = e.size.toString();
      _tinggiHakController.text = e.tinggiHak;
      _hargaController.text = e.hargaPerHari.toString();
      _gambarUrlController.text = e.gambarUrl;
      _tersedia = e.tersedia;
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _sizeController.dispose();
    _tinggiHakController.dispose();
    _hargaController.dispose();
    _gambarUrlController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangMenyimpan = true);

    try {
      final itemBaru = HeelsItem(
        kode: _kodeController.text.trim().toUpperCase(),
        nama: _namaController.text.trim(),
        size: int.parse(_sizeController.text.trim()),
        tinggiHak: _tinggiHakController.text.trim(),
        hargaPerHari: int.parse(_hargaController.text.trim()),
        tersedia: _tersedia,
        gambarUrl: _gambarUrlController.text.trim(),
      );

      if (_modeEdit) {
        await widget.layanan.ubahHeels(itemBaru);
      } else {
        await widget.layanan.tambahHeelsBaru(itemBaru);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_modeEdit ? 'Varian heels berhasil diperbarui!' : 'Varian heels baru berhasil ditambahkan!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on OperasiDitolakException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan), backgroundColor: Colors.red.shade700, behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan katalog: $e'), backgroundColor: Colors.red.shade700, behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _sedangMenyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_modeEdit ? 'Ubah Varian Sepatu Heels' : 'Tambah Varian Sepatu Heels'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _kodeController,
                  enabled: !_modeEdit,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Kode Unit (contoh: HR-07) *', border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Kode unit wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama Model Heels *', border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.trim().length < 3) ? 'Nama model minimal 3 karakter' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _sizeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Ukuran (Size) *', border: OutlineInputBorder()),
                        validator: (v) {
                          final s = int.tryParse(v?.trim() ?? '');
                          return (s == null || s < 34 || s > 44) ? 'Size 34–44' : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _tinggiHakController,
                        decoration: const InputDecoration(labelText: 'Tinggi Hak (cth: 8 cm) *', border: OutlineInputBorder()),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga Sewa per Hari (Rp) *', border: OutlineInputBorder()),
                  validator: (v) {
                    final h = int.tryParse(v?.trim() ?? '');
                    return (h == null || h <= 0) ? 'Masukkan nominal harga valid' : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _gambarUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Link URL Gambar Sepatu (Opsional)',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.image_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final uri = Uri.tryParse(v.trim());
                    if (uri == null || !uri.hasScheme || !uri.host.contains('.')) {
                      return 'Format URL gambar harus diawali http:// atau https://';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Status Unit Tersedia untuk Disewa'),
                  value: _tersedia,
                  activeThumbColor: const Color(0xFF6D4C8C),
                  onChanged: (val) => setState(() => _tersedia = val),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sedangMenyimpan ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6D4C8C), foregroundColor: Colors.white),
          onPressed: _sedangMenyimpan ? null : _simpan,
          child: Text(_sedangMenyimpan ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    );
  }
}

class WebFormSewaPage extends StatefulWidget {
  final HeelsItem? item;
  final TransaksiSewa? sewaAwal;

  const WebFormSewaPage({super.key, this.item, this.sewaAwal});

  @override
  State<WebFormSewaPage> createState() => _WebFormSewaPageState();
}

class _WebFormSewaPageState extends State<WebFormSewaPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _waController = TextEditingController();
  final _tanggalController = TextEditingController();
  final _durasiController = TextEditingController();
  final _layanan = LayananFirestore();

  String _metodePengambilan = 'Ambil di Butik';
  bool _sedangMenyimpan = false;

  bool get _modeUbah => widget.sewaAwal != null;

  @override
  void initState() {
    super.initState();
    if (_modeUbah) {
      final awal = widget.sewaAwal!;
      _namaController.text = awal.namaPelanggan;
      _waController.text = awal.whatsapp;
      _tanggalController.text = awal.tanggalSewa;
      _durasiController.text = awal.durasiHari.toString();
      _metodePengambilan = awal.metodePengambilan;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _waController.dispose();
    _tanggalController.dispose();
    _durasiController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: sekarang,
      firstDate: sekarang,
      lastDate: DateTime(sekarang.year + 1),
    );
    if (hasil != null) {
      final bln = hasil.month.toString().padLeft(2, '0');
      final tgl = hasil.day.toString().padLeft(2, '0');
      setState(() => _tanggalController.text = '${hasil.year}-$bln-$tgl');
    }
  }

  Future<void> _prosesSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangMenyimpan = true);

    try {
      final int durasi = int.parse(_durasiController.text.trim());
      if (_modeUbah) {
        await _layanan.ubahSewa(
          sewaLama: widget.sewaAwal!,
          namaPelanggan: _namaController.text.trim(),
          whatsapp: _waController.text.trim(),
          tanggalSewa: _tanggalController.text.trim(),
          durasiHari: durasi,
          metodePengambilan: _metodePengambilan,
        );
      } else {
        await _layanan.tambahSewaBaru(
          item: widget.item!,
          namaPelanggan: _namaController.text.trim(),
          whatsapp: _waController.text.trim(),
          tanggalSewa: _tanggalController.text.trim(),
          durasiHari: durasi,
          metodePengambilan: _metodePengambilan,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_modeUbah ? 'Perubahan berhasil disimpan!' : 'Pengajuan sewa berhasil dikirim!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on JadwalBentrokException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan), backgroundColor: Colors.red.shade700, behavior: SnackBarBehavior.floating),
      );
    } on OperasiDitolakException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan), backgroundColor: Colors.red.shade700, behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim ke Firestore: $e'), backgroundColor: Colors.red.shade700, behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _sedangMenyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final namaUnit = _modeUbah ? widget.sewaAwal!.namaHeels : '${widget.item!.nama} (Size ${widget.item!.size})';
    final hargaUnit = _modeUbah ? widget.sewaAwal!.hargaPerHari : widget.item!.hargaPerHari;

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Transaksi' : 'Formulir Penyewaan', style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6D4C8C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: LebarKonten(
        lebarMaks: 640,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            color: Colors.white,
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(namaUnit, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF581C87)))),
                          Text('Rp $hargaUnit/hari', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6D4C8C))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _namaController,
                      decoration: const InputDecoration(labelText: 'Nama Lengkap Penyewa *', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().length < 3) ? 'Nama minimal 3 karakter' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _waController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Nomor WhatsApp Aktif *', prefixIcon: Icon(Icons.phone_android), border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().length < 10 || int.tryParse(v.trim()) == null) ? 'Nomor WA minimal 10 digit angka' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _tanggalController,
                      readOnly: true,
                      onTap: _pilihTanggal,
                      decoration: const InputDecoration(labelText: 'Tanggal Mulai Sewa *', prefixIcon: Icon(Icons.event), border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.isEmpty) ? 'Tanggal sewa wajib dipilih' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _durasiController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Durasi Sewa (Hari) *', prefixIcon: Icon(Icons.calendar_today), border: OutlineInputBorder()),
                      validator: (v) {
                        final h = int.tryParse(v?.trim() ?? '');
                        return (h == null || h <= 0 || h > 14) ? 'Isi 1 sampai 14 hari' : null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _metodePengambilan,
                      decoration: const InputDecoration(labelText: 'Metode Pengambilan', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'Ambil di Butik', child: Text('Ambil di Butik')),
                        DropdownMenuItem(value: 'Kurir Instan', child: Text('Kurir Instan')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _metodePengambilan = val);
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6D4C8C), foregroundColor: Colors.white),
                        onPressed: _sedangMenyimpan ? null : _prosesSubmit,
                        icon: const Icon(Icons.save),
                        label: Text(_sedangMenyimpan ? 'Menyimpan...' : (_modeUbah ? 'Simpan Perubahan' : 'Kirim Pengajuan Sewa')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WebSewaAktifView extends StatefulWidget {
  final String uid;
  final String peran;
  final LayananFirestore layanan;
  final VoidCallback onKeKatalog;

  const WebSewaAktifView({
    super.key,
    required this.uid,
    required this.peran,
    required this.layanan,
    required this.onKeKatalog,
  });

  @override
  State<WebSewaAktifView> createState() => _WebSewaAktifViewState();
}

class _WebSewaAktifViewState extends State<WebSewaAktifView> {
  final _cariController = TextEditingController();
  String _kataKunci = '';
  String _statusDipilih = statusSemua;

  bool get _isAdmin => widget.peran == 'admin';

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  Future<void> _konfirmasiDanHapus(BuildContext context, TransaksiSewa item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi sewa?'),
        content: Text('Penyewaan ${item.namaHeels} atas nama ${item.namaPelanggan} akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;
    await widget.layanan.hapusSewa(item.idDokumen, isAdmin: _isAdmin);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Transaksi berhasil dihapus.'), backgroundColor: Colors.green.shade700, behavior: SnackBarBehavior.floating),
    );
  }

  Widget _buildKartuTransaksi(BuildContext context, TransaksiSewa item) {
    final isKurir = item.metodePengambilan == 'Kurir Instan';

    Color warnaStatus = Colors.orange.shade800;
    Color bgStatus = Colors.orange.shade50;
    if (item.status == 'Disetujui') {
      warnaStatus = Colors.green.shade800;
      bgStatus = Colors.green.shade50;
    } else if (item.status == 'Barang Dikirim') {
      warnaStatus = Colors.blue.shade800;
      bgStatus = Colors.blue.shade50;
    } else if (item.status == 'Ditolak') {
      warnaStatus = Colors.red.shade800;
      bgStatus = Colors.red.shade50;
    }

    return Card(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(item.namaHeels, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: bgStatus, borderRadius: BorderRadius.circular(6)),
                  child: Text(item.status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: warnaStatus)),
                ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  onSelected: (aksi) async {
                    if (aksi == 'setujui') {
                      await widget.layanan.ubahStatusOlehAdmin(item.idDokumen, 'Disetujui');
                    } else if (aksi == 'kirim') {
                      await widget.layanan.ubahStatusOlehAdmin(item.idDokumen, 'Barang Dikirim');
                    } else if (aksi == 'tolak') {
                      await widget.layanan.ubahStatusOlehAdmin(item.idDokumen, 'Ditolak');
                    } else if (aksi == 'ubah') {
                      Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => WebFormSewaPage(sewaAwal: item)));
                    } else if (aksi == 'hapus') {
                      _konfirmasiDanHapus(context, item);
                    }
                  },
                  itemBuilder: (context) => [
                    if (_isAdmin) ...[
                      if (isKurir)
                        const PopupMenuItem(
                          value: 'kirim',
                          child: Row(
                            children: [
                              Icon(Icons.local_shipping_outlined, size: 18, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Kirim Barang'),
                            ],
                          ),
                        )
                      else
                        const PopupMenuItem(
                          value: 'setujui',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Setujui Pesanan'),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'tolak',
                        child: Row(children: [Icon(Icons.cancel_outlined, size: 18, color: Colors.orange), SizedBox(width: 8), Text('Tolak Pesanan')]),
                      ),
                      const PopupMenuDivider(),
                    ],
                    if (!_isAdmin)
                      PopupMenuItem(
                        value: 'ubah',
                        enabled: item.bisaDiubah,
                        child: const Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Ubah')]),
                      ),
                    PopupMenuItem(
                      value: 'hapus',
                      enabled: _isAdmin || item.bisaDiubah,
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: (_isAdmin || item.bisaDiubah) ? Colors.red : Colors.grey),
                          const SizedBox(width: 8),
                          Text('Hapus', style: TextStyle(color: (_isAdmin || item.bisaDiubah) ? Colors.red : Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text('Penyewa: ${item.namaPelanggan} • WA: ${item.whatsapp}', style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
            Row(
              children: [
                Icon(
                  isKurir ? Icons.local_shipping_outlined : Icons.storefront_outlined,
                  size: 15,
                  color: isKurir ? Colors.blue.shade700 : const Color(0xFF6D4C8C),
                ),
                const SizedBox(width: 5),
                Text(
                  'Pengambilan: ${item.metodePengambilan}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isKurir ? Colors.blue.shade800 : const Color(0xFF6D4C8C),
                  ),
                ),
              ],
            ),
            Text('Tgl: ${item.tanggalSewa} • ${item.durasiHari} Hari • Rp ${item.totalBiaya}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      child: StreamBuilder<List<TransaksiSewa>>(
        stream: widget.layanan.streamSewaBerdasarkanPeran(widget.uid, widget.peran),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final semuaSewa = snapshot.data ?? [];
          final jumlahPerStatus = hitungStatusSewa(semuaSewa);
          final hasilSaringan = saringSewa(semuaSewa, kataKunci: _kataKunci, status: _statusDipilih);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_isAdmin ? 'Kelola & Verifikasi Semua Pesanan' : 'Riwayat Penyewaan Saya', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: _cariController,
                onChanged: (v) => setState(() => _kataKunci = v),
                decoration: InputDecoration(
                  hintText: 'Cari nama heels, penyewa, atau tanggal...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in daftarFilterStatus)
                    FilterChip(
                      label: Text('$s (${jumlahPerStatus[s] ?? 0})'),
                      selected: _statusDipilih == s,
                      selectedColor: const Color(0xFFE8DDF2),
                      onSelected: (_) => setState(() => _statusDipilih = s),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: semuaSewa.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.inbox_outlined, size: 72, color: Colors.black26),
                            const SizedBox(height: 14),
                            const Text('Belum Ada Data Penyewaan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black54)),
                            const SizedBox(height: 16),
                            if (!_isAdmin)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6D4C8C), foregroundColor: Colors.white),
                                onPressed: widget.onKeKatalog,
                                child: const Text('Pilih Unit di Katalog'),
                              ),
                          ],
                        ),
                      )
                    : hasilSaringan.isEmpty
                        ? const Center(child: Text('Tidak ada transaksi yang cocok dengan kata kunci / filter status.'))
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              if (constraints.maxWidth >= 860) {
                                return GridView.builder(
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisExtent: 172,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                                  itemCount: hasilSaringan.length,
                                  itemBuilder: (context, index) => _buildKartuTransaksi(context, hasilSaringan[index]),
                                );
                              }
                              return ListView.separated(
                                itemCount: hasilSaringan.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 10),
                                itemBuilder: (context, index) => _buildKartuTransaksi(context, hasilSaringan[index]),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}