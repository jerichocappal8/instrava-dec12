import 'package:flutter/material.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Search',
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF2D3142)),
      ),
      body: const Center(
        child: Text(
          'Search something...',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF2D3142),
          ),
        ),
      ),
    );
  }
}
