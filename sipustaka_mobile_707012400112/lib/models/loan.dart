import 'dart:convert';

import 'book.dart';

class Loan {
  const Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
    this.book,
  });
  final int id, bookId, userId;
  final String tanggalPinjam, status;
  final String? tanggalKembali;
  final Book? book;

  factory Loan.fromJson(Map<String, dynamic> j) => Loan(
    id: _i(j['id']),
    bookId: _i(j['book_id']),
    userId: _i(j['user_id']),
    tanggalPinjam: '${j['tanggal_pinjam'] ?? ''}',
    tanggalKembali: j['tanggal_kembali']?.toString(),
    status: '${j['status'] ?? 'Dipinjam'}',
    book: j['book'] is Map<String, dynamic> ? Book.fromJson(j['book']) : null,
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'book_id': bookId,
    'user_id': userId,
    'tanggal_pinjam': tanggalPinjam,
    'tanggal_kembali': tanggalKembali,
    'status': status,
    'book_json': book == null ? null : jsonEncode(book!.toMap()),
  };
  factory Loan.fromMap(Map<String, dynamic> map) {
    final bookJson = map['book_json'];
    return Loan.fromJson({
      ...map,
      if (bookJson is String && bookJson.isNotEmpty)
        'book': jsonDecode(bookJson),
    });
  }
  static int _i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
}
