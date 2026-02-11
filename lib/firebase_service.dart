import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // For future auth features
import 'data_repository.dart';

// Firebase Service untuk mengelola data Firestore
class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // FirebaseAuth _auth tersedia untuk future authentication features

  // ==================== AUTHENTICATION ====================

  // Login user
  Future<Member?> login(String username, String password) async {
    try {
      // Cari user di Firestore berdasarkan username
      final snapshot = await _firestore
          .collection('members')
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return Member(
          id: doc.id,
          username: doc['username'],
          password: doc['password'],
          role: doc['role'],
        );
      }
      return null;
    } catch (e) {
      print('Error login: $e');
      return null;
    }
  }

  // Register user baru
  Future<bool> register(String username, String password, String role) async {
    try {
      await _firestore.collection('members').add({
        'username': username,
        'password': password,
        'role': role,
        'createdAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error register: $e');
      return false;
    }
  }

  // ==================== BOOKS ====================

  // Dapatkan semua buku dari Firestore
  Future<List<Book>> getAllBooks() async {
    try {
      final snapshot = await _firestore.collection('books').get();
      final books = snapshot.docs.map((doc) {
        return Book(
          id: doc.id,
          title: doc['title'],
          author: doc['author'],
          available: doc['available'] ?? true,
          imageUrl: doc['imageUrl'] ?? '',
          metadata: Map<String, String>.from(doc['metadata'] ?? {}),
        );
      }).toList();
      return books;
    } catch (e) {
      print('Error getting books: $e');
      return [];
    }
  }

  // Tambah buku baru
  Future<bool> addBook(String title, String author, String imageUrl) async {
    try {
      await _firestore.collection('books').add({
        'title': title,
        'author': author,
        'available': true,
        'imageUrl': imageUrl,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error adding book: $e');
      return false;
    }
  }

  // Tambah buku dengan metadata lengkap
  Future<bool> addBookWithMetadata({
    required String title,
    required String author,
    String isbn = '',
    String category = '',
    String description = '',
    String imageUrl = '',
  }) async {
    try {
      await _firestore.collection('books').add({
        'title': title,
        'author': author,
        'isbn': isbn,
        'category': category,
        'description': description,
        'available': true,
        'imageUrl': imageUrl,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
      print('✓ Buku "$title" berhasil ditambahkan ke Firestore');
      return true;
    } catch (e) {
      print('Error adding book with metadata: $e');
      return false;
    }
  }

  // Update buku
  Future<bool> updateBook(String bookId, String title, String author) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'title': title,
        'author': author,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error updating book: $e');
      return false;
    }
  }

  // Hapus buku
  Future<bool> deleteBook(String bookId) async {
    try {
      await _firestore.collection('books').doc(bookId).delete();
      return true;
    } catch (e) {
      print('Error deleting book: $e');
      return false;
    }
  }

  // ==================== MEMBERS ====================

  // Dapatkan semua anggota
  Future<List<Member>> getAllMembers() async {
    try {
      final snapshot = await _firestore.collection('members').get();
      final members = snapshot.docs.map((doc) {
        return Member(
          id: doc.id,
          username: doc['username'],
          password: doc['password'],
          role: doc['role'],
        );
      }).toList();
      return members;
    } catch (e) {
      print('Error getting members: $e');
      return [];
    }
  }

  // Update anggota
  Future<bool> updateMember(
    String memberId,
    String username,
    String password,
    String role,
  ) async {
    try {
      await _firestore.collection('members').doc(memberId).update({
        'username': username,
        'password': password,
        'role': role,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error updating member: $e');
      return false;
    }
  }

  // Hapus anggota
  Future<bool> deleteMember(String memberId) async {
    try {
      await _firestore.collection('members').doc(memberId).delete();
      return true;
    } catch (e) {
      print('Error deleting member: $e');
      return false;
    }
  }

  // ==================== TRANSACTIONS ====================

  // Catat peminjaman buku
  Future<bool> borrowBook(int memberId, int bookId) async {
    try {
      await _firestore.collection('transactions').add({
        'memberId': memberId,
        'bookId': bookId,
        'type': 'borrow',
        'date': Timestamp.now(),
      });

      // Update status ketersediaan buku
      final booksSnapshot = await _firestore
          .collection('books')
          .where('id', isEqualTo: bookId)
          .limit(1)
          .get();

      if (booksSnapshot.docs.isNotEmpty) {
        await _firestore
            .collection('books')
            .doc(booksSnapshot.docs.first.id)
            .update({'available': false});
      }

      return true;
    } catch (e) {
      print('Error borrowing book: $e');
      return false;
    }
  }

  // Catat pengembalian buku
  Future<bool> returnBook(int memberId, int bookId) async {
    try {
      await _firestore.collection('transactions').add({
        'memberId': memberId,
        'bookId': bookId,
        'type': 'return',
        'date': Timestamp.now(),
      });

      // Update status ketersediaan buku
      final booksSnapshot = await _firestore
          .collection('books')
          .where('id', isEqualTo: bookId)
          .limit(1)
          .get();

      if (booksSnapshot.docs.isNotEmpty) {
        await _firestore
            .collection('books')
            .doc(booksSnapshot.docs.first.id)
            .update({'available': true});
      }

      return true;
    } catch (e) {
      print('Error returning book: $e');
      return false;
    }
  }

  // Dapatkan semua transaksi
  Future<List<TransactionRecord>> getAllTransactions() async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .orderBy('date', descending: true)
          .get();

      final transactions = snapshot.docs.map((doc) {
        return TransactionRecord(
          id: doc.id,
          memberId: doc['memberId'],
          bookId: doc['bookId'],
          type: doc['type'],
          date: (doc['date'] as Timestamp).toDate(),
        );
      }).toList();

      return transactions;
    } catch (e) {
      print('Error getting transactions: $e');
      return [];
    }
  }

  // ==================== SYNC DATA ====================

  // Sync data dari Firestore ke DataRepository
  Future<void> syncDataToRepository(DataRepository repo) async {
    try {
      final books = await getAllBooks();
      final members = await getAllMembers();
      final transactions = await getAllTransactions();

      // Clear dan populate
      repo.books.clear();
      repo.members.clear();
      repo.transactions.clear();

      repo.books.addAll(books);
      repo.members.addAll(members);
      repo.transactions.addAll(transactions);

      print('Data synced successfully');
    } catch (e) {
      print('Error syncing data: $e');
    }
  }
}
