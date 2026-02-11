import 'package:flutter/material.dart';
import 'data_repository.dart';
import 'login_page.dart';

// Helper untuk format tanggal agar rapi
String formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";

class UserDashboard extends StatefulWidget {
  final Member user; // Pastikan class Member sudah diimport
  const UserDashboard({super.key, required this.user});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Perpustakaan Digital',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _selectedIndex == 0
                ? BorrowBooksPage(user: widget.user)
                : ReturnBooksPage(user: widget.user),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue[800],
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_rounded),
            label: 'Jelajah',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_rounded),
            label: 'Buku Saya',
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      decoration: BoxDecoration(
        color: Colors.blue[800],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 35,
            ),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selamat datang,',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Text(
                widget.user.username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget Item Buku yang sudah mendukung tampilan tanggal
Widget _buildBookItem({
  required Book book,
  required Widget actionWidget,
  String? loanDate,
  String? dueDate,
}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 95,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: book.imageUrl.isNotEmpty
                  ? (book.imageUrl.startsWith('http')
                        ? Image.network(
                            book.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.book_rounded,
                              color: Colors.blue,
                              size: 40,
                            ),
                          )
                        : Image.asset(
                            book.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.book_rounded,
                              color: Colors.blue,
                              size: 40,
                            ),
                          ))
                  : const Icon(
                      Icons.book_rounded,
                      color: Colors.blue,
                      size: 40,
                    ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    book.author,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),

                  // Jika ada tanggal, tampilkan detailnya
                  if (dueDate != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Pinjam: $loanDate',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.history_toggle_off_rounded,
                          size: 12,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tenggat: $dueDate',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Spacer(),
                  Align(alignment: Alignment.bottomRight, child: actionWidget),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class BorrowBooksPage extends StatefulWidget {
  final Member user;
  const BorrowBooksPage({super.key, required this.user});

  @override
  State<BorrowBooksPage> createState() => _BorrowBooksPageState();
}

class _BorrowBooksPageState extends State<BorrowBooksPage> {
  String _query = '';
  final repo = DataRepository.instance;

  Future<void> _selectAndBorrow(Book book) async {
    try {
      // 1. Pilih Tanggal Pinjam
      DateTime? loanDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 30)),
        helpText: "Pilih Tanggal Pinjam",
      );

      if (loanDate == null) return;

      // 2. Pilih Tanggal Kembali
      DateTime? returnDate = await showDatePicker(
        context: context,
        initialDate: loanDate.add(const Duration(days: 7)),
        firstDate: loanDate.add(const Duration(days: 1)),
        lastDate: loanDate.add(const Duration(days: 60)),
        helpText: "Pilih Tanggal Kembali",
      );

      if (returnDate == null) return;

      // 3. Eksekusi Pinjam & Simpan Metadata
      await repo.borrowBook(widget.user.id, book.id);
      book.metadata = {
        'loanDate': formatDate(loanDate),
        'dueDate': formatDate(returnDate),
      };

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Berhasil meminjam sampai ${formatDate(returnDate)}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('Error during borrow: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredBooks = repo.books
        .where(
          (b) =>
              b.available &&
              b.title.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari judul buku...',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: filteredBooks.isEmpty
              ? const Center(child: Text('Buku tidak tersedia'))
              : ListView.builder(
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, i) {
                    final book = filteredBooks[i];
                    return _buildBookItem(
                      book: book,
                      actionWidget: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _selectAndBorrow(book),
                        child: const Text(
                          'Pinjam',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class ReturnBooksPage extends StatefulWidget {
  final Member user;
  const ReturnBooksPage({super.key, required this.user});

  @override
  State<ReturnBooksPage> createState() => _ReturnBooksPageState();
}

class _ReturnBooksPageState extends State<ReturnBooksPage> {
  final repo = DataRepository.instance;

  @override
  Widget build(BuildContext context) {
    final myBooks = repo.borrowedBy(widget.user.id);

    if (myBooks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_books_rounded, size: 80, color: Colors.grey),
            SizedBox(height: 10),
            Text(
              'Belum ada buku yang dipinjam.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: myBooks.length,
      itemBuilder: (context, i) {
        final book = myBooks[i];
        return _buildBookItem(
          book: book,
          loanDate: book.metadata?['loanDate'] ?? '-',
          dueDate: book.metadata?['dueDate'] ?? '-',
          actionWidget: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              try {
                await repo.returnBook(widget.user.id, book.id);
                book.metadata = null; // Hapus metadata saat dikembalikan
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Berhasil mengembalikan buku'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                print('Error during return: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Kembalikan',
              style: TextStyle(color: Colors.red),
            ),
          ),
        );
      },
    );
  }
}
