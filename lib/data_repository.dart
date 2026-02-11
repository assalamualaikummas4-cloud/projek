import 'dart:async';
import 'book_images.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  String title;
  String author;
  bool available;
  String imageUrl;
  Map<String, String>? metadata;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.available = true,
    this.imageUrl = '',
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'available': available,
    'imageUrl': imageUrl,
    'metadata': metadata,
  };

  factory Book.fromJson(String id, Map<String, dynamic> json) => Book(
    id: id,
    title: json['title'] as String? ?? '',
    author: json['author'] as String? ?? '',
    available: json['available'] as bool? ?? true,
    imageUrl: json['imageUrl'] as String? ?? '',
    metadata: (json['metadata'] as Map<String, dynamic>?)
        ?.cast<String, String>(),
  );
}

class Member {
  final String id;
  String username;
  String password;
  String role; // 'Admin' or 'User'

  Member({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'role': role,
  };

  factory Member.fromJson(String id, Map<String, dynamic> json) => Member(
    id: id,
    username: json['username'] as String? ?? '',
    password: json['password'] as String? ?? '',
    role: json['role'] as String? ?? 'User',
  );
}

class TransactionRecord {
  final String id;
  final String memberId;
  final String bookId;
  final String type; // 'borrow' or 'return'
  final DateTime date;

  TransactionRecord({
    required this.id,
    required this.memberId,
    required this.bookId,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'memberId': memberId,
    'bookId': bookId,
    'type': type,
    'date': date,
  };

  factory TransactionRecord.fromJson(String id, Map<String, dynamic> json) =>
      TransactionRecord(
        id: id,
        memberId: json['memberId'] as String? ?? '',
        bookId: json['bookId'] as String? ?? '',
        type: json['type'] as String? ?? 'borrow',
        date: (json['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

class DataRepository {
  DataRepository._internal();
  static final DataRepository instance = DataRepository._internal();

  FirebaseFirestore? _firestore;
  bool _firebaseInitialized = false;
  bool _listening = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _booksSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _membersSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _txSub;

  void _ensureFirestoreInitialized() {
    if (!_firebaseInitialized) {
      try {
        _firestore = FirebaseFirestore.instance;
        _firebaseInitialized = true;
        print('✅ Firestore initialized successfully');
        _startListeners();
      } catch (e) {
        print('⚠️  Unable to initialize Firestore: $e');
        _firestore = null;
        _firebaseInitialized = false; // Allow retry on next attempt
      }
    }
  }

  void _startListeners() {
    if (_listening || _firestore == null) return;
    _listening = true;

    try {
      _booksSub = _firestore!
          .collection(booksCollection)
          .snapshots()
          .listen(
            (snap) {
              _booksCache = snap.docs
                  .map((d) => Book.fromJson(d.id, d.data()))
                  .toList();
              print(
                '🔁 Books cache updated from Firestore (${_booksCache.length})',
              );
            },
            onError: (e) {
              print('Books listener error: $e');
            },
          );

      _membersSub = _firestore!
          .collection(membersCollection)
          .snapshots()
          .listen(
            (snap) {
              _membersCache = snap.docs
                  .map((d) => Member.fromJson(d.id, d.data()))
                  .toList();
              print(
                '🔁 Members cache updated from Firestore (${_membersCache.length})',
              );
            },
            onError: (e) {
              print('Members listener error: $e');
            },
          );

      _txSub = _firestore!
          .collection(transactionsCollection)
          .snapshots()
          .listen(
            (snap) {
              _transactionsCache = snap.docs
                  .map((d) => TransactionRecord.fromJson(d.id, d.data()))
                  .toList();
              print(
                '🔁 Transactions cache updated from Firestore (${_transactionsCache.length})',
              );
            },
            onError: (e) {
              print('Transactions listener error: $e');
            },
          );
    } catch (e) {
      print('Error starting listeners: $e');
    }
  }

  final String booksCollection = 'books';
  final String membersCollection = 'members';
  final String transactionsCollection = 'transactions';

  List<Book> _booksCache = [];
  List<Member> _membersCache = [];
  List<TransactionRecord> _transactionsCache = [];

  List<Book> get books => _booksCache;
  List<Member> get members => _membersCache;
  List<TransactionRecord> get transactions => _transactionsCache;

  Future<void> initializeWithLocalData() async {
    // Initialize with local dummy data as fallback
    if (_membersCache.isEmpty) {
      _membersCache = [
        Member(id: '1', username: 'admin', password: 'admin', role: 'Admin'),
        Member(id: '2', username: 'siswa', password: 'siswa', role: 'User'),
      ];
    }

    if (_booksCache.isEmpty) {
      _booksCache = [
        Book(
          id: '1',
          title: 'Belajar Flutter',
          author: 'Bu Dewi A',
          imageUrl: BookImages.getImageUrl('Belajar Flutter'),
        ),
        Book(
          id: '2',
          title: 'Algoritma Pemrograman',
          author: 'Pak Budi B',
          imageUrl: BookImages.getImageUrl('Algoritma Pemrograman'),
        ),
        Book(
          id: '3',
          title: 'Matematika Diskrit',
          author: 'Pak Sindom S',
          imageUrl: BookImages.getImageUrl('Matematika Diskrit'),
        ),
        Book(
          id: '4',
          title: 'Sejarah Indonesia',
          author: 'Pak Joko J',
          imageUrl: BookImages.getImageUrl('Sejarah Indonesia'),
        ),
        Book(
          id: '5',
          title: 'Bahasa Inggris',
          author: 'Pak Andi A',
          imageUrl: BookImages.getImageUrl('Bahasa Inggris'),
        ),
      ];
    }
  }

  Future<void> initSampleData() async {
    _ensureFirestoreInitialized();
    if (_firestore == null) return;

    try {
      // Check if data already exists
      final membersSnap = await _firestore!.collection(membersCollection).get();
      if (membersSnap.docs.isEmpty) {
        await addMember('admin', 'admin', 'Admin');
        await addMember('siswa', 'siswa', 'User');
      }

      final booksSnap = await _firestore!.collection(booksCollection).get();
      if (booksSnap.docs.isEmpty) {
        await addBook('Belajar Flutter', 'Bu Dewi A');
        await addBook('Algoritma Pemrograman', 'Pak Budi B');
        await addBook('Matematika Diskrit', 'Pak Sindom S');
        await addBook('Sejarah Indonesia', 'Pak Joko J');
        await addBook('Bahasa Inggris', 'Pak Andi A');
      }

      await loadAllData();
    } catch (e) {
      print('Error in initSampleData: $e');
    }
  }

  Future<void> loadAllData() async {
    _ensureFirestoreInitialized();
    if (_firestore == null) return;

    try {
      await Future.wait([loadBooks(), loadMembers(), loadTransactions()]);
    } catch (e) {
      print('Error loading data: $e');
    }
  }

  Future<void> loadBooks() async {
    _ensureFirestoreInitialized();
    if (_firestore == null) return;

    try {
      final snapshot = await _firestore!.collection(booksCollection).get();
      _booksCache = snapshot.docs
          .map((doc) => Book.fromJson(doc.id, doc.data()))
          .toList();
    } catch (e) {
      print('Error loading books: $e');
    }
  }

  Future<void> loadMembers() async {
    _ensureFirestoreInitialized();
    if (_firestore == null) return;

    try {
      final snapshot = await _firestore!.collection(membersCollection).get();
      _membersCache = snapshot.docs
          .map((doc) => Member.fromJson(doc.id, doc.data()))
          .toList();
    } catch (e) {
      print('Error loading members: $e');
    }
  }

  Future<void> loadTransactions() async {
    _ensureFirestoreInitialized();
    if (_firestore == null) return;

    try {
      final snapshot = await _firestore!
          .collection(transactionsCollection)
          .get();
      _transactionsCache = snapshot.docs
          .map((doc) => TransactionRecord.fromJson(doc.id, doc.data()))
          .toList();
    } catch (e) {
      print('Error loading transactions: $e');
    }
  }

  Future<Book> addBook(String title, String author) async {
    _ensureFirestoreInitialized();

    final imageUrl = BookImages.getImageUrl(title);
    Book book = Book(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      author: author,
      imageUrl: imageUrl,
    );

    if (_firestore != null) {
      try {
        final docRef = await _firestore!.collection(booksCollection).add({
          'title': title,
          'author': author,
          'available': true,
          'imageUrl': imageUrl,
        });
        book = Book(
          id: docRef.id,
          title: title,
          author: author,
          imageUrl: imageUrl,
        );
      } catch (e) {
        print('Error adding book to Firebase: $e');
      }
    }

    _booksCache.add(book);
    return book;
  }

  Future<void> updateBook(Book updated) async {
    _ensureFirestoreInitialized();

    if (_firestore != null) {
      try {
        await _firestore!
            .collection(booksCollection)
            .doc(updated.id)
            .set(updated.toJson());
      } catch (e) {
        print('Error updating book in Firebase: $e');
      }
    }

    final idx = _booksCache.indexWhere((b) => b.id == updated.id);
    if (idx >= 0) _booksCache[idx] = updated;
  }

  Future<void> deleteBook(String id) async {
    _ensureFirestoreInitialized();

    if (_firestore != null) {
      try {
        await _firestore!.collection(booksCollection).doc(id).delete();
      } catch (e) {
        print('Error deleting book from Firebase: $e');
      }
    }

    _booksCache.removeWhere((b) => b.id == id);
  }

  Future<Member> addMember(
    String username,
    String password,
    String role,
  ) async {
    _ensureFirestoreInitialized();

    Member member = Member(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      username: username,
      password: password,
      role: role,
    );

    if (_firestore != null) {
      try {
        final docRef = await _firestore!.collection(membersCollection).add({
          'username': username,
          'password': password,
          'role': role,
        });
        member = Member(
          id: docRef.id,
          username: username,
          password: password,
          role: role,
        );
      } catch (e) {
        print('Error adding member to Firebase: $e');
      }
    }

    _membersCache.add(member);
    return member;
  }

  Future<void> updateMember(Member updated) async {
    _ensureFirestoreInitialized();

    if (_firestore != null) {
      try {
        await _firestore!
            .collection(membersCollection)
            .doc(updated.id)
            .set(updated.toJson());
      } catch (e) {
        print('Error updating member in Firebase: $e');
      }
    }

    final idx = _membersCache.indexWhere((m) => m.id == updated.id);
    if (idx >= 0) _membersCache[idx] = updated;
  }

  Future<void> deleteMember(String id) async {
    _ensureFirestoreInitialized();

    if (_firestore != null) {
      try {
        await _firestore!.collection(membersCollection).doc(id).delete();
      } catch (e) {
        print('Error deleting member from Firebase: $e');
      }
    }

    _membersCache.removeWhere((m) => m.id == id);
  }

  Member? authenticate(String username, String password) {
    try {
      final uname = username.trim().toLowerCase();
      return _membersCache.firstWhere(
        (m) =>
            m.username.trim().toLowerCase() == uname && m.password == password,
      );
    } catch (_) {
      return null;
    }
  }

  Future<TransactionRecord> borrowBook(String memberId, String bookId) async {
    _ensureFirestoreInitialized();

    final book = _booksCache.firstWhere(
      (b) => b.id == bookId,
      orElse: () => throw Exception('Buku tidak ditemukan'),
    );
    book.available = false;
    await updateBook(book);

    TransactionRecord tx = TransactionRecord(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      memberId: memberId,
      bookId: bookId,
      type: 'borrow',
      date: DateTime.now(),
    );

    if (_firestore != null) {
      try {
        final docRef = await _firestore!
            .collection(transactionsCollection)
            .add({
              'memberId': memberId,
              'bookId': bookId,
              'type': 'borrow',
              'date': FieldValue.serverTimestamp(),
            });
        tx = TransactionRecord(
          id: docRef.id,
          memberId: memberId,
          bookId: bookId,
          type: 'borrow',
          date: DateTime.now(),
        );
      } catch (e) {
        print('Error recording borrow transaction: $e');
      }
    }

    _transactionsCache.add(tx);
    return tx;
  }

  Future<TransactionRecord> returnBook(String memberId, String bookId) async {
    _ensureFirestoreInitialized();

    final book = _booksCache.firstWhere(
      (b) => b.id == bookId,
      orElse: () => throw Exception('Buku tidak ditemukan'),
    );
    book.available = true;
    await updateBook(book);

    TransactionRecord tx = TransactionRecord(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      memberId: memberId,
      bookId: bookId,
      type: 'return',
      date: DateTime.now(),
    );

    if (_firestore != null) {
      try {
        final docRef = await _firestore!
            .collection(transactionsCollection)
            .add({
              'memberId': memberId,
              'bookId': bookId,
              'type': 'return',
              'date': FieldValue.serverTimestamp(),
            });
        tx = TransactionRecord(
          id: docRef.id,
          memberId: memberId,
          bookId: bookId,
          type: 'return',
          date: DateTime.now(),
        );
      } catch (e) {
        print('Error recording return transaction: $e');
      }
    }

    _transactionsCache.add(tx);
    return tx;
  }

  List<Book> borrowedBy(String memberId) {
    final borrowedIds = _transactionsCache
        .where((t) => t.memberId == memberId && t.type == 'borrow')
        .map((t) => t.bookId)
        .toSet();
    final returnedIds = _transactionsCache
        .where((t) => t.memberId == memberId && t.type == 'return')
        .map((t) => t.bookId)
        .toSet();
    final current = borrowedIds.difference(returnedIds);
    return _booksCache.where((b) => current.contains(b.id)).toList();
  }
}
