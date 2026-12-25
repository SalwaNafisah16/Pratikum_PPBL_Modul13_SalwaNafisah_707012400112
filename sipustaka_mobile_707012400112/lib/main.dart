import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'models/book.dart';
import 'services/api_service.dart';
import 'services/local_db.dart';
import 'state/app_cubits.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = LocalDb.instance;
  final api = ApiService(db: db);
  final auth = AuthCubit(api, db)..restore();
  final books = BookCubit(api, db)..load();
  final loans = LoanCubit(api, db);
  final theme = ThemeCubit(db)..restore();
  final connectivity = ConnectivityCubit(books, loans);
  runApp(
    SiPustakaApp(
      api: api,
      auth: auth,
      books: books,
      loans: loans,
      theme: theme,
      connectivity: connectivity,
    ),
  );
}

class SiPustakaApp extends StatelessWidget {
  const SiPustakaApp({
    super.key,
    required this.api,
    required this.auth,
    required this.books,
    required this.loans,
    required this.theme,
    required this.connectivity,
  });
  final ApiService api;
  final AuthCubit auth;
  final BookCubit books;
  final LoanCubit loans;
  final ThemeCubit theme;
  final ConnectivityCubit connectivity;
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      RepositoryProvider.value(value: api),
      BlocProvider.value(value: auth),
      BlocProvider.value(value: books),
      BlocProvider.value(value: loans),
      BlocProvider.value(value: theme),
      BlocProvider.value(value: connectivity),
    ],
    child: BlocBuilder<ThemeCubit, bool>(
      builder: (context, dark) => MaterialApp(
        title: 'SiPustaka',
        debugShowCheckedModeBanner: false,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xff7853df),
          scaffoldBackgroundColor: const Color(0xfff7f6fc),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xfff7f6fc),
            surfaceTintColor: Colors.transparent,
            titleTextStyle: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xff242331),
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 1.5,
            shadowColor: Colors.black.withValues(alpha: .08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xffe8e4f2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xff7853df),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xff7853df).withValues(alpha: .14),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w800
                    : FontWeight.w500,
              ),
            ),
          ),
          dialogTheme: DialogThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          popupMenuTheme: PopupMenuThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xffad94ff),
          brightness: Brightness.dark,
          useMaterial3: true,
          cardTheme: CardThemeData(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          ),
          dialogTheme: DialogThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        home: const HomePage(),
      ),
    ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    return Scaffold(
      body: SafeArea(
        child: tab == 0
            ? _Catalog(onLoans: () => setState(() => tab = 1))
            : const Column(
                children: [
                  _SyncBar(),
                  Expanded(child: _LoansPage()),
                ],
              ),
      ),
      floatingActionButton: tab == 0 && auth.isLoggedIn
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Tambah buku'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) {
          setState(() => tab = v);
          if (v == 1 && auth.isLoggedIn) context.read<LoanCubit>().load();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Katalog'),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Peminjaman',
          ),
        ],
      ),
    );
  }
}

class _SyncBar extends StatelessWidget {
  const _SyncBar();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ConnectivityCubit, ConnectivityState>(
        builder: (context, c) => BlocBuilder<BookCubit, BookState>(
          builder: (context, b) {
            final stamp = b.syncedAt == null
                ? ''
                : ' • Sinkron ${_time(b.syncedAt!)}';
            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: Row(
                children: [
                  Icon(
                    c.online ? Icons.cloud_done : Icons.cloud_off,
                    size: 17,
                    color: c.online ? Colors.teal : Colors.orange,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      '${c.online ? 'Online' : 'Offline'}$stamp',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.online ? Colors.teal : Colors.orange,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sinkronkan',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      context.read<BookCubit>().load();
                      if (context.read<AuthCubit>().state.isLoggedIn) {
                        context.read<LoanCubit>().load();
                      }
                    },
                    icon: const Icon(Icons.sync, size: 19),
                  ),
                  IconButton(
                    tooltip: 'Ganti tema',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => context.read<ThemeCubit>().toggle(),
                    icon: Icon(
                      context.watch<ThemeCubit>().state
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
}

String _time(String s) {
  final d = DateTime.tryParse(s)?.toLocal();
  return d == null
      ? s
      : '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.onLoans});
  final VoidCallback onLoans;
  @override
  Widget build(BuildContext context) => BlocBuilder<BookCubit, BookState>(
    builder: (context, state) {
      return RefreshIndicator(
        onRefresh: () => context.read<BookCubit>().load(),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            _ReaderHeader(
              userName: context.watch<AuthCubit>().state.user?.name,
              onLoans: onLoans,
            ),
            const _SyncBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: _LibraryStat(
                      icon: Icons.menu_book_rounded,
                      value: '${state.books.length}',
                      label: 'Total Buku',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _LibraryStat(
                      icon: Icons.inventory_2_outlined,
                      value:
                          '${state.books.fold<int>(0, (sum, b) => sum + b.stok)}',
                      label: 'Stok Tersedia',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
              child: Text(
                'Koleksi Terbaru 📚',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (state.loading && state.books.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.books.isEmpty)
              _Empty(
                message: state.message ?? 'Belum ada buku di katalog.',
                onRetry: () => context.read<BookCubit>().load(),
              )
            else
              ...state.books.map(
                (b) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 9),
                  child: Card(
                    elevation: 1.5,
                    shadowColor: Colors.black.withValues(alpha: .08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      leading: _cover(context, b, 48),
                      title: Text(
                        b.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          '${b.penulis}\n${b.tahunTerbit} • Stok ${b.stok}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookDetailPage(book: b),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _ReaderHeader extends StatelessWidget {
  const _ReaderHeader({required this.userName, required this.onLoans});
  final String? userName;
  final VoidCallback onLoans;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final name = userName?.split(' ').first ?? 'Pecinta Buku';
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 8),
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff6754e8), Color(0xffa64fe8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $name 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Yuk baca dan temukan inspirasi hari ini',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (auth.user == null)
                IconButton.filledTonal(
                  tooltip: 'Login',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: .22),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _authDialog(context),
                  icon: const Icon(Icons.login_rounded),
                )
              else
                PopupMenuButton<String>(
                  tooltip: 'Menu akun',
                  onSelected: (v) {
                    if (v == 'logout') context.read<AuthCubit>().logout();
                    if (v == 'loans') {
                      context.read<LoanCubit>().load();
                      onLoans();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'loans',
                      child: Text('Peminjaman ${auth.user!.name}'),
                    ),
                    const PopupMenuItem(value: 'logout', child: Text('Logout')),
                  ],
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Text(
                      name.characters.first.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xff7853df),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 19),
          const Text(
            'Ruang nyaman untuk menemukan bacaan favoritmu.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LibraryStat extends StatelessWidget {
  const _LibraryStat({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class BookDetailPage extends StatelessWidget {
  const BookDetailPage({super.key, required this.book});
  final Book book;
  @override
  Widget build(BuildContext context) {
    final logged = context.read<AuthCubit>().state.isLoggedIn;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          if (logged)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'edit') {
                  await _openForm(context, book);
                } else if (v == 'delete') {
                  await _deleteBook(context, book);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff6754e8), Color(0xffa64fe8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: _cover(context, book, 70),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KOLEKSI SIPUSTAKA',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        book.judul,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        book.penulis,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Informasi Buku',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _line('Penulis', book.penulis),
                  _line('Penerbit', book.penerbit),
                  _line('Tahun terbit', '${book.tahunTerbit}'),
                  _line('Stok', '${book.stok}'),
                ],
              ),
            ),
          ),
          if (logged) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: book.stok <= 0
                  ? null
                  : () async {
                      try {
                        await context.read<LoanCubit>().borrow(book.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Permintaan peminjaman berhasil.'),
                            ),
                          );
                          Navigator.pop(context);
                        }
                      } on ApiException catch (e) {
                        if (context.mounted) _error(context, e.message);
                      }
                    },
              icon: const Icon(Icons.bookmark_add_rounded),
              label: const Text('Pinjam buku'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}

Widget _cover(BuildContext context, Book b, double size) => ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: Image.network(
    context.read<ApiService>().coverUrl(b),
    width: size,
    height: size * 1.25,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => Container(
      width: size,
      height: size * 1.25,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.menu_book_rounded,
        size: 30,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  ),
);

Future<void> _openForm(BuildContext context, [Book? book]) async {
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => BookFormPage(book: book)),
  );
}

Future<void> _deleteBook(BuildContext context, Book book) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Hapus buku?'),
      content: Text('Hapus “${book.judul}”?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return;
  try {
    await context.read<BookCubit>().delete(book.id);
    if (context.mounted) Navigator.pop(context);
  } on ApiException catch (e) {
    if (context.mounted) _error(context, e.message);
  }
}

class BookFormPage extends StatefulWidget {
  const BookFormPage({super.key, this.book});
  final Book? book;
  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final form = GlobalKey<FormState>();
  late final fields = [
    TextEditingController(text: widget.book?.judul),
    TextEditingController(text: widget.book?.penulis),
    TextEditingController(text: widget.book?.penerbit),
    TextEditingController(text: widget.book?.tahunTerbit.toString()),
    TextEditingController(text: widget.book?.stok.toString()),
  ];
  String? filePath;
  bool saving = false;
  @override
  void dispose() {
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png'],
    );
    final path = result?.files.single.path;
    if (path == null) return;
    if (!mounted) return;
    if (!await context.read<ApiService>().validCover(path)) {
      if (!mounted) return;
      if (mounted) {
        _error(context, 'Sampul harus JPG/JPEG/PNG dan maksimal 2 MB.');
      }
      return;
    }
    setState(() => filePath = path);
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await context.read<BookCubit>().save(
        id: widget.book?.id,
        fields: {
          'judul': fields[0].text.trim(),
          'penulis': fields[1].text.trim(),
          'penerbit': fields[2].text.trim(),
          'tahun_terbit': fields[3].text.trim(),
          'stok': fields[4].text.trim(),
        },
        filePath: filePath,
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) _error(context, e.message);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.book == null ? 'Tambah Buku' : 'Ubah Buku'),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff6754e8), Color(0xffa64fe8)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.auto_stories_rounded, color: Colors.white),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.book == null ? 'Buku baru' : 'Perbarui koleksi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Isi detail buku yang akan ditampilkan di katalog.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < fields.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: fields[i],
                keyboardType: i > 2 ? TextInputType.number : TextInputType.text,
                decoration: InputDecoration(
                  labelText: [
                    'Judul',
                    'Penulis',
                    'Penerbit',
                    'Tahun terbit',
                    'Stok',
                  ][i],
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                  if (i > 2 && int.tryParse(v) == null) return 'Masukkan angka';
                  if (i == 4 && (int.tryParse(v) ?? -1) < 0) {
                    return 'Stok tidak boleh negatif';
                  }
                  return null;
                },
              ),
            ),
          FilledButton.tonalIcon(
            onPressed: pick,
            icon: const Icon(Icons.image_outlined),
            label: Text(
              filePath == null
                  ? 'Pilih sampul (maks. 2 MB)'
                  : filePath!.split(Platform.pathSeparator).last,
            ),
          ),
          if (filePath != null)
            Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(top: 12),
              child: Image.file(
                File(filePath!),
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: saving ? null : save,
            icon: saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
            label: saving
                ? const Text('Menyimpan...')
                : const Text('Simpan Buku'),
          ),
        ],
      ),
    ),
  );
}

class _LoansPage extends StatelessWidget {
  const _LoansPage();

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthCubit>().state.isLoggedIn;
    if (!loggedIn) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const _SectionBanner(
            title: 'Peminjaman',
            subtitle: 'Pantau buku yang sedang kamu baca.',
            icon: Icons.bookmark_added_rounded,
          ),
          const SizedBox(height: 20),
          _Empty(
            message: 'Login untuk melihat peminjaman.',
            onRetry: () => _authDialog(context),
          ),
        ],
      );
    }
    return BlocBuilder<LoanCubit, LoanState>(
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: () => context.read<LoanCubit>().load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const _SectionBanner(
                title: 'Peminjaman',
                subtitle: 'Pantau buku yang sedang kamu baca.',
                icon: Icons.bookmark_added_rounded,
              ),
              const SizedBox(height: 18),
              if (state.loans.isEmpty)
                _Empty(
                  message: state.message ?? 'Belum ada peminjaman.',
                  onRetry: () => context.read<LoanCubit>().load(),
                )
              else
                ...state.loans.map((loan) {
                  final title = loan.book?.judul ?? 'Buku #${loan.bookId}';
                  final returned = loan.status == 'Dikembalikan';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Pinjam: ${loan.tanggalPinjam}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: returned
                                        ? Colors.teal.withValues(alpha: .12)
                                        : const Color(0xff8d6ae9)
                                              .withValues(alpha: .12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    loan.status,
                                    style: TextStyle(
                                      color: returned
                                          ? Colors.teal
                                          : const Color(0xff7853df),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (v) async {
                              try {
                                if (v == 'return') {
                                  await context.read<LoanCubit>().returnLoan(
                                    loan.id,
                                  );
                                } else if (v == 'delete') {
                                  await context.read<LoanCubit>().delete(
                                    loan.id,
                                  );
                                }
                              } on ApiException catch (e) {
                                if (context.mounted) _error(context, e.message);
                              }
                            },
                            itemBuilder: (_) => [
                              if (!returned)
                                const PopupMenuItem(
                                  value: 'return',
                                  child: Text('Tandai dikembalikan'),
                                ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus peminjaman'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _SectionBanner extends StatelessWidget {
  const _SectionBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xff6754e8), Color(0xffa64fe8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 23,
          backgroundColor: Colors.white24,
          child: Icon(icon, color: Colors.white),
        ),
      ],
    ),
  );
}

Future<void> _authDialog(BuildContext context) async {
  await showDialog<void>(context: context, builder: (_) => const _AuthDialog());
}

class _AuthDialog extends StatefulWidget {
  const _AuthDialog();
  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool register = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final cubit = context.read<AuthCubit>();
    if (register) {
      await cubit.register(name.text.trim(), email.text.trim(), password.text);
    } else {
      await cubit.login(email.text.trim(), password.text);
    }
    if (!mounted) return;
    final s = cubit.state;
    if (s.isLoggedIn) {
      Navigator.pop(context);
    } else if (register && s.message == 'Registrasi berhasil. Silakan login.') {
      setState(() => register = false);
      _error(context, s.message!);
    } else if (s.message != null) {
      _error(context, s.message!);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    titlePadding: EdgeInsets.zero,
    contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
    title: Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff6754e8), Color(0xffa64fe8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.white24,
            child: Icon(Icons.menu_book_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  register ? 'Buat akun' : 'Selamat datang',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  register
                      ? 'Gabung bersama pembaca SiPustaka.'
                      : 'Login ke SiPustaka',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    content: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (register)
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
          if (register) const SizedBox(height: 10),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => setState(() {
          register = !register;
        }),
        child: Text(register ? 'Login' : 'Daftar akun'),
      ),
      FilledButton(
        onPressed: submit,
        child: Text(register ? 'Daftar' : 'Login'),
      ),
    ],
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 30,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void _error(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
