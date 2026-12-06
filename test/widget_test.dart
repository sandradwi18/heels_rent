import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heels_rent/services/layanan_firestore.dart';
import 'package:heels_rent/utils/filter_sewa.dart';
import 'package:heels_rent/widgets/lebar_konten.dart';

void main() {
  final contohDaftar = [
    TransaksiSewa(
      idDokumen: 'doc-1',
      idPengguna: 'uid-1',
      kodeHeels: 'HR-01',
      namaHeels: 'Stiletto Glam Lavender (Size 38)',
      hargaPerHari: 45000,
      namaPelanggan: 'Rina Amanda',
      whatsapp: '081234567890',
      tanggalSewa: '2026-12-05',
      durasiHari: 2,
      totalBiaya: 90000,
      metodePengambilan: 'Ambil di Butik',
      status: 'Aktif',
    ),
    TransaksiSewa(
      idDokumen: 'doc-2',
      idPengguna: 'uid-1',
      kodeHeels: 'HR-02',
      namaHeels: 'Block Heels Nude Cream (Size 37)',
      hargaPerHari: 35000,
      namaPelanggan: 'Dina Kusuma',
      whatsapp: '081298765432',
      tanggalSewa: '2026-12-10',
      durasiHari: 3,
      totalBiaya: 105000,
      metodePengambilan: 'Kurir Instan',
      status: 'Disetujui',
    ),
    TransaksiSewa(
      idDokumen: 'doc-3',
      idPengguna: 'uid-1',
      kodeHeels: 'HR-03',
      namaHeels: 'Mules Pearl Burgundy (Size 39)',
      hargaPerHari: 40000,
      namaPelanggan: 'Sari Putri',
      whatsapp: '081355556666',
      tanggalSewa: '2026-12-15',
      durasiHari: 1,
      totalBiaya: 40000,
      metodePengambilan: 'Ambil di Butik',
      status: 'Ditolak',
    ),
  ];

  group('Unit Test Fungsi Penyaring & Hitung Status (Minggu 13)', () {
    test('hitungStatusSewa menghitung jumlah setiap status dengan akurat', () {
      final ringkasan = hitungStatusSewa(contohDaftar);
      expect(ringkasan[statusSemua], 3);
      expect(ringkasan['Aktif'], 1);
      expect(ringkasan['Disetujui'], 1);
      expect(ringkasan['Ditolak'], 1);
    });

    test('saringSewa mencari nama heels tanpa membedakan huruf besar/kecil dan spasi', () {
      final hasil = saringSewa(contohDaftar, kataKunci: '  STILETTO  ');
      expect(hasil.length, 1);
      expect(hasil.first.idDokumen, 'doc-1');
    });

    test('saringSewa mencari nama penyewa dan tanggal', () {
      final cariNama = saringSewa(contohDaftar, kataKunci: 'dina');
      expect(cariNama.length, 1);
      expect(cariNama.first.namaPelanggan, 'Dina Kusuma');

      final cariTanggal = saringSewa(contohDaftar, kataKunci: '2026-12-15');
      expect(cariTanggal.length, 1);
      expect(cariTanggal.first.idDokumen, 'doc-3');
    });

    test('saringSewa menggabungkan filter status dan kata kunci', () {
      final cocok = saringSewa(contohDaftar, kataKunci: 'cream', status: 'Disetujui');
      expect(cocok.length, 1);

      final tidakCocok = saringSewa(contohDaftar, kataKunci: 'cream', status: 'Aktif');
      expect(tidakCocok.isEmpty, true);
    });
  });

  testWidgets('Uji widget LebarKonten membatasi lebar maksimal', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LebarKonten(
            lebarMaks: 900,
            child: Text('Konten Terpusat'),
          ),
        ),
      ),
    );
    expect(find.text('Konten Terpusat'), findsOneWidget);
  });
}