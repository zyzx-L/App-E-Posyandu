import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ROUTES
import 'package:myapp/features/routes/app_routes.dart';

// AUTH PAGES
import 'package:myapp/features/auth/pages/welcome_page.dart';
import 'package:myapp/features/auth/pages/login_page.dart';
import 'package:myapp/features/auth/pages/signup_page.dart';
import 'package:myapp/features/auth/pages/role_page.dart';

// HOME
import 'package:myapp/features/bidan/pages/home_bidan_page.dart';
import 'package:myapp/features/orangtua/pages/home_orangtua_page.dart';

// FEATURES
import 'package:myapp/features/anak/pages/data_anak_page.dart';
import 'package:myapp/features/anak/pages/jadwal_imunisasi_page.dart';
import 'package:myapp/features/kms/pages/kms_page.dart';
import 'package:myapp/features/konsultasi/pages/chat_inbox_page.dart';
import 'package:myapp/features/antrian/pages/antrian_page.dart';
import 'package:myapp/features/stok_vitamin/pages/stok_vitamin_page.dart';
import 'package:myapp/features/edukasi/pages/edukasi_page.dart';

// PROFILE & SETTINGS
import 'package:myapp/features/orangtua/pages/profile_orangtua_page.dart';
import 'package:myapp/features/bidan/pages/profile_bidan_page.dart';
import 'package:myapp/features/settings/pages/settings_page.dart';
import 'package:myapp/features/settings/pages/laporan_masalah_page.dart';
import 'package:myapp/features/settings/pages/notification_page.dart';
import 'package:myapp/features/settings/pages/about_eposyandu_page.dart';
import 'package:myapp/features/profile/pages/edit_profile_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zolcagddvvmaodoaofff.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpvbGNhZ2RkdnZtYW9kb2FvZmZmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4MjA0MTUsImV4cCI6MjA3OTM5NjQxNX0.FdopChU4U1CJ-ciNGXOxcWWzwc887TWCZCV2kNCURw8',

    // Supabase v2.x --- Session otomatis tersimpan di Web
    // persistSession: true (DEFAULT)
    // autoRefreshToken: true (DEFAULT)
    // localStorage: bawaan Web (DEFAULT)
  );

  runApp(const EPosyanduApp());
}

class EPosyanduApp extends StatelessWidget {
  const EPosyanduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Posyandu',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false,
      ),
      initialRoute: AppRoutes.welcome,
      routes: {
        AppRoutes.welcome: (_) => const WelcomePage(),
        AppRoutes.login: (_) => const LoginPage(),
        AppRoutes.signup: (_) => const SignupPage(),
        AppRoutes.role: (_) => const RoleSelectionPage(),

        // HOME
        AppRoutes.homeBidan: (_) => const HomeBidanPage(),
        AppRoutes.homeOrangtua: (_) => const HomeOrangTuaPage(),

        // FEATURES
        AppRoutes.dataAnak: (_) => const DataAnakPage(),
        AppRoutes.kms: (_) => const KMSPage(),
        AppRoutes.jadwalImunisasi: (_) => const JadwalImunisasiPage(),
        AppRoutes.chat: (_) => const ChatInboxPage(),
        AppRoutes.antrian: (_) => const AntrianPage(),
        AppRoutes.stokVitamin: (_) => const StokVitaminPage(),
        AppRoutes.edukasi: (_) => const EdukasiPage(),

        // PROFILE & SETTINGS
        AppRoutes.profileOrangtua: (_) => const ProfileOrangTuaPage(),
        AppRoutes.profileBidan: (_) => const ProfileBidanPage(),
        AppRoutes.editProfile: (_) => const EditProfilePage(),
        AppRoutes.settings: (_) => const SettingsPage(),
        AppRoutes.laporMasalah: (_) => const LaporMasalahPage(),
        AppRoutes.notifications: (_) => const NotificationPage(),
        AppRoutes.about: (_) => const AboutEPosyanduPage(),
      },
    );
  }
}
