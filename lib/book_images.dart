// Mapping antara nama buku dan URL gambar
class BookImages {
  static final Map<String, String> images = {
    'Belajar Flutter': 'assets/images/bljr flutter.jpg',
    'Algoritma Pemrograman': 'assets/images/ap.jpg',
    'Matematika Diskrit': 'assets/images/mat.jpg',
    'Sejarah Indonesia': 'assets/images/sejarah indonesia.jpg',
    'Bahasa Inggris': 'assets/images/inggris.jpg',
  };

  static String getImageUrl(String title) {
    return images[title] ??
        'https://via.placeholder.com/300x400/E0E0E0/616161?text=${Uri.encodeComponent(title)}';
  }
}
