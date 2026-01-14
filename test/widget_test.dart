import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uas_oka_notepad/login_page.dart';

void main() {
  testWidgets('Cek tampilan halaman login saat pertama kali dibuka', (WidgetTester tester) async {
    // 1. Inisialisasi mock SharedPreferences untuk testing
    // Kita set 'isLoggedIn' ke false agar aplikasi menampilkan halaman Login
    SharedPreferences.setMockInitialValues({'isLoggedIn': false});

    // 2. Jalankan aplikasi (Kita jalankan MaterialApp-nya)
    // Karena di main.dart kita langsung runApp(MaterialApp(...)), 
    // di sini kita buat wrapper sederhana agar bisa di-test
    await tester.pumpWidget(const MaterialApp(
      home: LoginPage(),
    ));

    // 3. Verifikasi apakah teks "Login Daily Notes" ada di layar
    expect(find.text('Login Daily Notes'), findsOneWidget);

    // 4. Verifikasi apakah ada TextField untuk Username dan Password
    expect(find.byType(TextField), findsNWidgets(2));

    // 5. Verifikasi apakah ada tombol LOGIN
    expect(find.widgetWithText(ElevatedButton, 'LOGIN'), findsOneWidget);
    
    print("Test Berhasil: Halaman Login muncul dengan benar.");
  });
}