import 'package:flutter/material.dart';
import 'login_page.dart';

class DashboardPage extends StatelessWidget {
  final String role;

  const DashboardPage({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard $role"),
        backgroundColor: role == 'Admin' ? Colors.red : const Color.fromARGB(255, 3, 128, 80),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text(
          "Selamat Datang $role di Perpustakaan",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: role == 'Admin' ? Colors.red : const Color.fromARGB(255, 2, 102, 77),
          ),
        ),
      ),
    );
  }
}
