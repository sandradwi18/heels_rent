import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JadwalBentrokException implements Exception {
  final String pesan;
  JadwalBentrokException(this.pesan);
}

class OperasiDitolakException implements Exception {
  final String pesan;
  OperasiDitolakException(this.pesan);
}

class HeelsItem {
  final String kode;
  final String nama;
  final int size;
  final String tinggiHak;
  final int hargaPerHari;
  final bool tersedia;
  final String gambarUrl;

  const HeelsItem({
    required this.kode,
    required this.nama,
    required this.size,
    required this.tinggiHak,
    required this.hargaPerHari,
    required this.tersedia,
    this.gambarUrl = '',
  });

  Map<String, dynamic> toMap() => {
        'kode': kode,
        'nama': nama,
        'size': size,
        'tinggi_hak': tinggiHak,
        'harga_per_hari': hargaPerHari,
        'tersedia': tersedia,
        'gambar_url': gambarUrl,
      };

  factory HeelsItem.fromMap(Map<String, dynamic> map) => HeelsItem(
        kode: map['kode'] ?? '',
        nama: map['nama'] ?? '',
        size: (map['size'] ?? 38) as int,
        tinggiHak: map['tinggi_hak'] ?? '',
        hargaPerHari: (map['harga_per_hari'] ?? 0) as int,
        tersedia: (map['tersedia'] ?? true) as bool,
        gambarUrl: map['gambar_url'] ?? '',
      );
}

class TransaksiSewa {
  final String idDokumen;
  final String idPengguna;
  final String kodeHeels;
  final String namaHeels;
  final int hargaPerHari;
  final String namaPelanggan;
  final String whatsapp;
  final String tanggalSewa;
  final int durasiHari;
  final int totalBiaya;
  final String metodePengambilan;
  final String status;
  final Timestamp? dibuatPada;

  TransaksiSewa({
    required this.idDokumen,
    required this.idPengguna,
    required this.kodeHeels,
    required this.namaHeels,
    required this.hargaPerHari,
    required this.namaPelanggan,
    required this.whatsapp,
    required this.tanggalSewa,
    required this.durasiHari,
    required this.totalBiaya,
    required this.metodePengambilan,
    required this.status,
    this.dibuatPada,
  });

  bool get bisaDiubah => status == 'Menunggu';

  factory TransaksiSewa.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final durasi = (d['durasi_hari'] ?? 1) as int;
    final total = (d['total_biaya'] ?? 0) as int;
    final hargaSatuan = (d['harga_per_hari'] as int?) ?? (durasi > 0 ? (total ~/ durasi) : 0);

    return TransaksiSewa(
      idDokumen: doc.id,
      idPengguna: d['id_pengguna'] ?? '',
      kodeHeels: d['kode_heels'] ?? '',
      namaHeels: d['nama_heels'] ?? '',
      hargaPerHari: hargaSatuan,
      namaPelanggan: d['nama_pelanggan'] ?? '',
      whatsapp: d['whatsapp'] ?? '',
      tanggalSewa: d['tanggal_sewa'] ?? '',
      durasiHari: durasi,
      totalBiaya: total,
      metodePengambilan: d['metode_pengambilan'] ?? 'Ambil di Butik',
      status: d['status'] ?? 'Menunggu',
      dibuatPada: d['dibuat_pada'] as Timestamp?,
    );
  }
}

class LayananFirestore {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const List<HeelsItem> _daftarHeelsAwal = [
    HeelsItem(
      kode: 'HR-01',
      nama: 'Stiletto Glam Lavender',
      size: 38,
      tinggiHak: '9 cm',
      hargaPerHari: 45000,
      tersedia: true,
      gambarUrl: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=600',
    ),
    HeelsItem(
      kode: 'HR-02',
      nama: 'Block Heels Nude Cream',
      size: 37,
      tinggiHak: '5 cm',
      hargaPerHari: 35000,
      tersedia: true,
      gambarUrl: 'https://images.unsplash.com/photo-1515347619252-60a4bf4fff4f?w=600',
    ),
    HeelsItem(
      kode: 'HR-03',
      nama: 'Mules Pearl Burgundy',
      size: 39,
      tinggiHak: '7 cm',
      hargaPerHari: 40000,
      tersedia: true,
      gambarUrl: 'https://images.unsplash.com/photo-1535043934128-cf0b28d52f95?w=600',
    ),
    HeelsItem(
      kode: 'HR-04',
      nama: 'Pointed Toe Silver Sparkle',
      size: 38,
      tinggiHak: '10 cm',
      hargaPerHari: 50000,
      tersedia: false,
      gambarUrl: 'https://images.unsplash.com/photo-1562273138-f46be4ebdf33?w=600',
    ),
    HeelsItem(
      kode: 'HR-05',
      nama: 'Slingback Satin Champagne',
      size: 36,
      tinggiHak: '6 cm',
      hargaPerHari: 38000,
      tersedia: true,
      gambarUrl: 'https://images.unsplash.com/photo-1596703263926-eb0762ee17e4?w=600',
    ),
    HeelsItem(
      kode: 'HR-06',
      nama: 'Platform Velvet Midnight',
      size: 40,
      tinggiHak: '11 cm',
      hargaPerHari: 55000,
      tersedia: true,
      gambarUrl: 'https://images.unsplash.com/photo-1581101767113-1677fc2beaa8?w=600',
    ),
  ];

  Future<void> pastikanProfilPengguna(
    User user, {
    String? namaInput,
    String? peranInput,
  }) async {
    final docRef = _db.collection('users').doc(user.uid);
    final snap = await docRef.get();
    if (!snap.exists) {
      final nama = (namaInput != null && namaInput.trim().isNotEmpty)
          ? namaInput.trim()
          : (user.displayName ?? user.email?.split('@').first ?? 'Pengguna');
      await docRef.set({
        'id_pengguna': user.uid,
        'nama_lengkap': nama,
        'email': user.email ?? '',
        'peran': peranInput ?? 'pelanggan',
        'dibuat_pada': FieldValue.serverTimestamp(),
      });
    } else if (peranInput != null) {
      await docRef.update({
        if (namaInput != null && namaInput.trim().isNotEmpty) 'nama_lengkap': namaInput.trim(),
        'peran': peranInput,
      });
    }
  }

  Stream<String> streamNamaPengguna(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return doc.data()!['nama_lengkap'] ?? 'Pengguna';
      }
      return 'Pengguna';
    });
  }

  Stream<String> streamPeranPengguna(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return doc.data()!['peran'] ?? 'pelanggan';
      }
      return 'pelanggan';
    });
  }

  Future<void> isiHeelsAwalJikaKosong() async {
    final snap = await _db.collection('heels').get();
    if (snap.docs.isEmpty) {
      final batch = _db.batch();
      for (final h in _daftarHeelsAwal) {
        batch.set(_db.collection('heels').doc(h.kode), h.toMap());
      }
      await batch.commit();
      return;
    }

    // Lengkapi gambar_url untuk unit awal jika field gambar_url belum terisi
    final batch = _db.batch();
    bool adaPembaruan = false;
    for (final doc in snap.docs) {
      final data = doc.data();
      final urlSaatIni = (data['gambar_url'] ?? '').toString().trim();
      if (urlSaatIni.isEmpty) {
        final cocokAwal = _daftarHeelsAwal.where((h) => h.kode == doc.id);
        if (cocokAwal.isNotEmpty) {
          batch.update(doc.reference, {'gambar_url': cocokAwal.first.gambarUrl});
          adaPembaruan = true;
        }
      }
    }
    if (adaPembaruan) {
      await batch.commit();
    }
  }

  Stream<List<HeelsItem>> streamDaftarHeels() {
    return _db.collection('heels').snapshots().map((snap) {
      final list = snap.docs.map((d) => HeelsItem.fromMap(d.data())).toList();
      list.sort((a, b) => a.kode.compareTo(b.kode));
      return list;
    });
  }

  Future<void> tambahHeelsBaru(HeelsItem item) async {
    final docRef = _db.collection('heels').doc(item.kode.trim().toUpperCase());
    final cek = await docRef.get();
    if (cek.exists) {
      throw OperasiDitolakException('Kode unit "${item.kode}" sudah terdaftar di katalog.');
    }
    await docRef.set(item.toMap());
  }

  Future<void> ubahHeels(HeelsItem item) async {
    await _db.collection('heels').doc(item.kode).update({
      'nama': item.nama,
      'size': item.size,
      'tinggi_hak': item.tinggiHak,
      'harga_per_hari': item.hargaPerHari,
      'tersedia': item.tersedia,
      'gambar_url': item.gambarUrl,
    });
  }

  Future<void> hapusHeels(String kode) async {
    await _db.collection('heels').doc(kode).delete();
  }

  void _pastikanBolehDiubah({
    required Map<String, dynamic> data,
    required String uidAktif,
    required String aksi,
  }) {
    if (data['id_pengguna'] != uidAktif) {
      throw OperasiDitolakException('Akses ditolak: Anda bukan pemilik transaksi ini.');
    }
    if (data['status'] != 'Menunggu') {
      throw OperasiDitolakException(
        'Transaksi dengan status "${data['status']}" sudah terkunci dan tidak dapat $aksi.',
      );
    }
  }

  Future<void> _pastikanTidakBentrok({
    required String kodeHeels,
    required String namaHeels,
    required String tanggalSewa,
    String? abaikanIdDokumen,
  }) async {
    final cekTanggal = await _db
        .collection('rentals')
        .where('tanggal_sewa', isEqualTo: tanggalSewa)
        .get();

    final bentrok = cekTanggal.docs.any((doc) {
      if (doc.id == abaikanIdDokumen) return false;
      final d = doc.data();
      return d['kode_heels'] == kodeHeels && d['status'] != 'Ditolak';
    });

    if (bentrok) {
      throw JadwalBentrokException(
        '$namaHeels sudah dipesan pada tanggal $tanggalSewa.',
      );
    }
  }

  Future<void> tambahSewaBaru({
    required HeelsItem item,
    required String namaPelanggan,
    required String whatsapp,
    required String tanggalSewa,
    required int durasiHari,
    required String metodePengambilan,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw OperasiDitolakException('Sesi login tidak ditemukan.');

    await _pastikanTidakBentrok(
      kodeHeels: item.kode,
      namaHeels: item.nama,
      tanggalSewa: tanggalSewa,
    );

    final totalBiaya = durasiHari * item.hargaPerHari;

    await _db.collection('rentals').add({
      'id_pengguna': uid,
      'kode_heels': item.kode,
      'nama_heels': '${item.nama} (Size ${item.size})',
      'harga_per_hari': item.hargaPerHari,
      'nama_pelanggan': namaPelanggan,
      'whatsapp': whatsapp,
      'tanggal_sewa': tanggalSewa,
      'durasi_hari': durasiHari,
      'total_biaya': totalBiaya,
      'metode_pengambilan': metodePengambilan,
      'status': 'Menunggu',
      'dibuat_pada': FieldValue.serverTimestamp(),
    });
  }

  Future<void> ubahSewa({
    required TransaksiSewa sewaLama,
    required String namaPelanggan,
    required String whatsapp,
    required String tanggalSewa,
    required int durasiHari,
    required String metodePengambilan,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw OperasiDitolakException('Sesi login tidak ditemukan.');

    final docRef = _db.collection('rentals').doc(sewaLama.idDokumen);
    final snap = await docRef.get();
    if (!snap.exists || snap.data() == null) {
      throw OperasiDitolakException('Data transaksi tidak ditemukan.');
    }

    _pastikanBolehDiubah(data: snap.data()!, uidAktif: uid, aksi: 'diubah');

    await _pastikanTidakBentrok(
      kodeHeels: sewaLama.kodeHeels,
      namaHeels: sewaLama.namaHeels,
      tanggalSewa: tanggalSewa,
      abaikanIdDokumen: sewaLama.idDokumen,
    );

    final totalBiayaBaru = durasiHari * sewaLama.hargaPerHari;

    await docRef.update({
      'nama_pelanggan': namaPelanggan,
      'whatsapp': whatsapp,
      'tanggal_sewa': tanggalSewa,
      'durasi_hari': durasiHari,
      'total_biaya': totalBiayaBaru,
      'metode_pengambilan': metodePengambilan,
      'diubah_pada': FieldValue.serverTimestamp(),
    });
  }

  Future<void> ubahStatusOlehAdmin(String idDokumen, String statusBaru) async {
    await _db.collection('rentals').doc(idDokumen).update({
      'status': statusBaru,
      'diverifikasi_pada': FieldValue.serverTimestamp(),
    });
  }

  Future<void> hapusSewa(String idDokumen, {bool isAdmin = false}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw OperasiDitolakException('Sesi login tidak ditemukan.');

    final docRef = _db.collection('rentals').doc(idDokumen);
    final snap = await docRef.get();
    if (!snap.exists || snap.data() == null) {
      throw OperasiDitolakException('Data transaksi sudah tidak ada.');
    }

    if (!isAdmin) {
      _pastikanBolehDiubah(data: snap.data()!, uidAktif: uid, aksi: 'dihapus');
    }

    await docRef.delete();
  }

  Stream<List<TransaksiSewa>> streamSewaBerdasarkanPeran(String uid, String peran) {
    final Query query = (peran == 'admin')
        ? _db.collection('rentals')
        : _db.collection('rentals').where('id_pengguna', isEqualTo: uid);

    return query.snapshots().map((snap) {
      final list = snap.docs.map((d) => TransaksiSewa.fromFirestore(d)).toList();
      list.sort((a, b) {
        final tA = a.dibuatPada?.millisecondsSinceEpoch ?? 0;
        final tB = b.dibuatPada?.millisecondsSinceEpoch ?? 0;
        return tB.compareTo(tA);
      });
      return list;
    });
  }
}