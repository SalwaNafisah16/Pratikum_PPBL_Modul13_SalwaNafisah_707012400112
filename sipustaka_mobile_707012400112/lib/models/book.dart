class Book {
  const Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.stok,
    this.coverUrl,
  });
  final int id;
  final String judul, penulis, penerbit;
  final int tahunTerbit, stok;
  final String? coverUrl;

  factory Book.fromJson(Map<String, dynamic> j) => Book(
    id: _i(j['id']),
    judul: '${j['judul'] ?? ''}',
    penulis: '${j['penulis'] ?? ''}',
    penerbit: '${j['penerbit'] ?? ''}',
    tahunTerbit: _i(j['tahun_terbit']),
    stok: _i(j['stok']),
    coverUrl: (j['cover_url'] ?? j['cover'])?.toString(),
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'judul': judul,
    'penulis': penulis,
    'penerbit': penerbit,
    'tahun_terbit': tahunTerbit,
    'stok': stok,
    'cover_url': coverUrl,
  };
  factory Book.fromMap(Map<String, dynamic> map) => Book.fromJson(map);
  static int _i(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
}
