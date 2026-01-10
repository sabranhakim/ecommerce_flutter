import 'package:ecommerce_flutter/services/cart_service.dart'; // Import CartService
import 'package:ecommerce_flutter/user/services/auth_service.dart';
import 'package:ecommerce_flutter/user/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'screens/product_list_screen.dart';
import 'user/screens/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>(create: (_) => AuthService()),
        Provider<UserService>(create: (_) => UserService()),
        ChangeNotifierProvider<CartService>(create: (_) => CartService()), // Add CartService
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF26A69A); // Teal 400
    const Color accentColor = Color(0xFFFFC107); // Amber
    const Color scaffoldBackgroundColor = Color(0xFFF7F9F9);
    const Color textColor = Color(0xFF37474F); // Blue Grey 800

    final textTheme = Theme.of(context).textTheme;

    return MaterialApp(
      title: 'Ecommerce App',
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: scaffoldBackgroundColor,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: primaryColor,
          secondary: accentColor,
          onPrimary: Colors.white,
          onSecondary: Colors.black,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: scaffoldBackgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          iconTheme: const IconThemeData(color: primaryColor),
          titleTextStyle: GoogleFonts.montserrat(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: CardTheme(
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            textStyle: GoogleFonts.lato(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 16,
          ),
          labelStyle: const TextStyle(color: textColor),
        ),
        textTheme: GoogleFonts.latoTextTheme(textTheme).copyWith(
          headlineMedium: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: textColor,
            height: 1.2,
          ),
          headlineSmall: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
          titleLarge: GoogleFonts.montserrat(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(color: textColor.withOpacity(0.8)),
          bodyMedium: TextStyle(color: textColor.withOpacity(0.6)),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: FutureBuilder(
        future: Provider.of<AuthService>(context, listen: false).tryAutoLogin(),
        builder: (ctx, authResultSnapshot) {
          if (authResultSnapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (authResultSnapshot.data == true) {
            return ProductListScreen();
          }
          return LoginScreen();
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
