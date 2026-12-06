import '../services/layanan_firestore.dart';

const String statusSemua = 'Semua';

const List<String> daftarFilterStatus = [
  statusSemua,
  'Menunggu',
  'Disetujui',
  'Barang Dikirim',
  'Ditolak',
];

Map<String, int> hitungStatusSewa(List<TransaksiSewa> daftar) {
  final hasil = <String, int>{
    'Menunggu': 0,
    'Disetujui': 0,
    'Barang Dikirim': 0,
    'Ditolak': 0,
  };

  for (final item in daftar) {
    final kunciStatus = item.status.isEmpty ? 'Menunggu' : item.status;
    hasil[kunciStatus] = (hasil[kunciStatus] ?? 0) + 1;
  }

  hasil[statusSemua] = daftar.length;
  return hasil;
}

List<TransaksiSewa> saringSewa(
  List<TransaksiSewa> daftar, {
  String kataKunci = '',
  String status = statusSemua,
}) {
  final kunci = kataKunci.trim().toLowerCase();

  return daftar.where((item) {
    final cocokStatus = status == statusSemua ||
        item.status.toLowerCase() == status.toLowerCase();
    if (!cocokStatus) return false;

    if (kunci.isEmpty) return true;

    return item.namaHeels.toLowerCase().contains(kunci) ||
        item.namaPelanggan.toLowerCase().contains(kunci) ||
        item.tanggalSewa.toLowerCase().contains(kunci) ||
        item.metodePengambilan.toLowerCase().contains(kunci);
  }).toList();
}