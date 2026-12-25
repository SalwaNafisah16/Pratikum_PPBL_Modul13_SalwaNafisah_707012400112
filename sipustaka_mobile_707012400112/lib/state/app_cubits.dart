import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../models/loan.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/local_db.dart';

class AuthState {
  const AuthState({this.user, this.loading = false, this.message});
  final User? user;
  final bool loading;
  final String? message;
  bool get isLoggedIn => user != null;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.api, this.db) : super(const AuthState());
  final ApiService api;
  final LocalDb db;
  Future<void> restore() async {
    emit(AuthState(user: await db.getUser()));
  }

  Future<void> login(String email, String password) async {
    emit(AuthState(user: state.user, loading: true));
    try {
      emit(AuthState(user: await api.login(email, password)));
    } on ApiException catch (e) {
      emit(AuthState(user: state.user, message: e.message));
    }
  }

  Future<void> register(String name, String email, String password) async {
    emit(AuthState(user: state.user, loading: true));
    try {
      await api.register(name, email, password);
      emit(
        AuthState(
          user: state.user,
          message: 'Registrasi berhasil. Silakan login.',
        ),
      );
    } on ApiException catch (e) {
      emit(AuthState(user: state.user, message: e.message));
    }
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      await db.clearSession();
    }
    emit(const AuthState());
  }
}

class BookState {
  const BookState({
    this.books = const [],
    this.loading = false,
    this.offline = false,
    this.message,
    this.syncedAt,
  });
  final List<Book> books;
  final bool loading, offline;
  final String? message, syncedAt;
}

class BookCubit extends Cubit<BookState> {
  BookCubit(this.api, this.db) : super(const BookState());
  final ApiService api;
  final LocalDb db;
  Future<void> load({bool sync = true}) async {
    final cached = await db.readBooks();
    emit(
      BookState(
        books: cached,
        loading: cached.isEmpty,
        syncedAt: await db.getMeta('books_synced_at'),
      ),
    );
    if (!sync) return;
    try {
      final rows = await api.fetchBooks();
      await db.cacheBooks(rows);
      emit(
        BookState(books: rows, syncedAt: await db.getMeta('books_synced_at')),
      );
    } on ApiException catch (e) {
      emit(
        BookState(
          books: cached,
          offline: e.statusCode == 0,
          message: cached.isEmpty ? e.message : null,
          syncedAt: await db.getMeta('books_synced_at'),
        ),
      );
    }
  }

  Future<void> save({
    int? id,
    required Map<String, String> fields,
    String? filePath,
  }) async {
    await api.saveBook(id: id, fields: fields, filePath: filePath);
    await load();
  }

  Future<void> delete(int id) async {
    await api.deleteBook(id);
    await load();
  }
}

class LoanState {
  const LoanState({
    this.loans = const [],
    this.loading = false,
    this.offline = false,
    this.message,
  });
  final List<Loan> loans;
  final bool loading, offline;
  final String? message;
}

class LoanCubit extends Cubit<LoanState> {
  LoanCubit(this.api, this.db) : super(const LoanState());
  final ApiService api;
  final LocalDb db;
  Future<void> load({bool sync = true}) async {
    final cached = await db.readLoans();
    emit(LoanState(loans: cached, loading: cached.isEmpty));
    if (!sync) return;
    try {
      final rows = await api.fetchLoans();
      await db.cacheLoans(rows);
      emit(LoanState(loans: rows));
    } on ApiException catch (e) {
      emit(
        LoanState(
          loans: cached,
          offline: e.statusCode == 0,
          message: cached.isEmpty ? e.message : null,
        ),
      );
    }
  }

  Future<void> borrow(int bookId) async {
    await api.borrow(bookId);
    await load();
  }

  Future<void> returnLoan(int id) async {
    await api.returnLoan(id);
    await load();
  }

  Future<void> delete(int id) async {
    await api.deleteLoan(id);
    await load();
  }
}

class ThemeCubit extends Cubit<bool> {
  ThemeCubit(this.db) : super(false);
  final LocalDb db;
  Future<void> restore() async =>
      emit(await db.getSetting('theme_mode') == 'dark');
  Future<void> toggle() async {
    final value = !state;
    await db.setSetting('theme_mode', value ? 'dark' : 'light');
    emit(value);
  }
}

class ConnectivityState {
  const ConnectivityState(this.online);
  final bool online;
}

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(this.books, this.loans)
    : super(const ConnectivityState(true)) {
    _sub = Connectivity().onConnectivityChanged.listen(_update);
    refresh();
  }
  final BookCubit books;
  final LoanCubit loans;
  late final StreamSubscription<List<ConnectivityResult>> _sub;
  Future<void> refresh() async =>
      _update(await Connectivity().checkConnectivity());
  void _update(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    final wasOffline = !state.online;
    emit(ConnectivityState(online));
    if (online && wasOffline) {
      books.load();
      loans.load();
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
