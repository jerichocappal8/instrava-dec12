// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/cart_model.dart';
import 'screens/splash_screen.dart';

void main() => runApp(const InstruvaApp());

class InstruvaApp extends StatelessWidget {
  const InstruvaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAEFB2);

    return ChangeNotifierProvider<CartModel>(
      create: (_) => CartModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Instruva',
        theme: ThemeData(
          fontFamily: 'InstruvaFont',
          scaffoldBackgroundColor: backgroundColor,
          appBarTheme:
              const AppBarTheme(backgroundColor: backgroundColor, elevation: 0),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
