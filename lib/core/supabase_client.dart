import 'package:flutter/foundation.dart'; // WAJIB! biar debugPrint jalan
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> initSupabase() async {
  await Supabase.initialize(
    url: 'https://zolcagddvvmaodoaofff.supabase.co',
    anonKey: 'PUBLIC-ANON-KEY-KAMU',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  // INI BOLEH DITULIS DI SINI karena masih di dalam fungsi async
  final session = Supabase.instance.client.auth.currentSession;
  if (session != null) {
    if (kDebugMode) {
      debugPrint('Session sudah ada: ${session.user?.email}');
    }
  }
}

// Client supabase yang dipakai di seluruh aplikasi
final supabase = Supabase.instance.client;
