import 'data_repository.dart';

void main() {
  final repo = DataRepository.instance;
  repo.initSampleData();

  print('=== TESTING IMAGE URLS ===');
  for (var book in repo.books) {
    print('Book: ${book.title}');
    print('ImageUrl: ${book.imageUrl}');
    print('---');
  }
}
