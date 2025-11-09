import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/product_list_screen.dart';
import 'providers/cart_provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    
    return ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: MaterialApp(
        title: 'Ecommerce App',
        theme: ThemeData(
          primaryColor: Color(0xFF6A8A9B),
          scaffoldBackgroundColor: Color(0xFFF5F5F5),
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: Color(0xFF6A8A9B),
            secondary: Color(0xFF9DB5C0),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: Color(0xFFF5F5F5),
            foregroundColor: Color(0xFF333333),
            elevation: 0,
          ),
          cardTheme: CardTheme(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6A8A9B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            ),
          ),
          textTheme: TextTheme(
            headlineMedium: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF333333)),
            headlineSmall: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF333333)),
            titleLarge: TextStyle(color: Color(0xFF6A8A9B), fontWeight: FontWeight.bold),
          ),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: ProductListScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}