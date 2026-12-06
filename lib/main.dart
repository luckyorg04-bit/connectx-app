import 'package:connectx/models/user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'chat_screen.dart';
import 'login.dart';
import 'main_screen.dart';
import 'new_chat_screen.dart';
import 'group_chat_screen.dart';
import 'group_call_screen.dart';
import 'services/notification_service.dart';
import 'call_screen.dart';
import 'app_navigator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  if (FirebaseAuth.instance.currentUser != null) {
    await NotificationService.initialize();
  }
  runApp(const MyApp(user: null));
}

const title = "ConnectX";
User1? _user;
String currentRoute = "";

class MyApp extends StatelessWidget {
  final User1? user;

  const MyApp({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    _user = user;
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      builder: (context, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final pending = pendingCallArguments;
          if (pending != null && FirebaseAuth.instance.currentUser != null) {
            pendingCallArguments = null;
            openIncomingCall(pending);
          }
          final pendingChatUid = pendingDirectChatUid;
          if (pendingChatUid != null && FirebaseAuth.instance.currentUser != null) {
            pendingDirectChatUid = null;
            openDirectChat(pendingChatUid);
          }
        });
        return child ?? const SizedBox.shrink();
      },
      debugShowCheckedModeBanner: false,
      title: 'ConnectX',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      initialRoute: _user != null
          ? "/chat"
          : FirebaseAuth.instance.currentUser != null
              ? '/main'
              : '/login',
      routes: {
        '/login': (context) => const AuthPage(),
        '/main': (context) => const MainScreen(),
        '/chat': (context) => const ChatScreen(),
        '/group': (context) => const GroupChatScreen(),
        '/group-call': (context) => const GroupCallScreen(),
        '/call': (context) => const CallScreen(),
        "/main/new": (context) => const NewChatScreen(),
      },
      onGenerateInitialRoutes: (String initialRouteName) {
        if (initialRouteName == "/chat") {
          return [
            MaterialPageRoute(
              settings: RouteSettings(name: "/chat", arguments: _user),
              builder: (BuildContext context) => const ChatScreen(),
            )
          ];
        }
        return [
          MaterialPageRoute(
            settings: RouteSettings(name: initialRouteName),
            builder: (BuildContext context) => initialRouteName == "/main"
                ? const MainScreen()
                : const AuthPage(),
          )
        ];
      },
    );
  }
}

ThemeData _buildTheme(Brightness brightness) {
  const primary = Color(0xFF087F83);
  const accent = Color(0xFF18A79F);
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: brightness,
    primary: primary,
    secondary: accent,
    surface: isDark ? const Color(0xFF17252C) : Colors.white,
    background: isDark ? const Color(0xFF101B21) : const Color(0xFFF7F9FA),
  );

  final fieldFill = isDark ? const Color(0xFF202C33) : const Color(0xFFF1F4F5);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? const Color(0xFF101B21) : const Color(0xFFF7F9FA),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF17252C) : primary,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))),
    ),
    dividerColor: isDark ? const Color(0xFF26343B) : const Color(0xFFE7ECEE),
    cardColor: isDark ? const Color(0xFF17252C) : Colors.white,
    chipTheme: ChipThemeData(
      backgroundColor: fieldFill,
      selectedColor: isDark ? const Color(0xFF174E50) : const Color(0xFFD9F2EF),
      disabledColor: fieldFill,
      labelStyle: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF52646A), fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(color: primary, fontWeight: FontWeight.w700),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      side: BorderSide(color: isDark ? const Color(0xFF31434B) : const Color(0xFFE3E9EB)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? const Color(0xFF2C3B42) : const Color(0xFFE5EAEC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? const Color(0xFF26363D) : const Color(0xFF20343A),
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: isDark ? const Color(0xFF17252C) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}
