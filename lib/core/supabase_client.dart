import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// INI KEY ANON KAMU YANG BARUSAN KIRIM (SUDAH BENAR!)
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpvbGNhZ2RkdnZtYW9kb2FvZmZmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4MjA0MTUsImV4cCI6MjA3OTM5NjQxNX0.FdopChU4U1CJ-ciNGXOxcWWzwc887TWCZCV2kNCURw8';

Future<void> initSupabase() async {
  await Supabase.initialize(
    url: 'https://zolcagddvvmaodoaofff.supabase.co',
    anonKey: supabaseAnonKey,
    debug: kDebugMode,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce, // WAJIB BUAT ANDROID/iOS + GOOGLE LOGIN
    ),
  );

  // Cek langsung setelah initialize
  final session = Supabase.instance.client.auth.currentSession;
  if (session != null) {
    debugPrint('SUDAH LOGIN: ${session.user.email}');
  } else {
    debugPrint('Belum login');
  }
}

// Client buat dipake di seluruh aplikasi
final supabase = Supabase.instance.client;
