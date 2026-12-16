import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://ocgrwcmbqzmtjxihgzkw.supabase.co';
const supabasePublishableKey = 'PASTE_sb_publishable_ePpTFjIwkGOiBfhXrxMtBw_J21yBlId';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabasePublishableKey,
  );
  runApp(const SohbaApp());
}

final supabase = Supabase.instance.client;

class SohbaApp extends StatelessWidget {
  const SohbaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SOHBA - صحبة',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101010),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD6AD55),
          secondary: Color(0xFF36C6B0),
          surface: Color(0xFF1C1C1C),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF242424),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;
        if (session == null) return const AuthPage();
        return const HomePage();
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final fullName = TextEditingController();
  bool isLogin = true;
  bool busy = false;
  String message = '';

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    fullName.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final mail = email.text.trim();
      final pass = password.text;
      if (mail.isEmpty || pass.length < 6) {
        throw const AuthException('اكتب البريد وكلمة مرور من 6 أحرف على الأقل.');
      }
      if (isLogin) {
        await supabase.auth.signInWithPassword(email: mail, password: pass);
      } else {
        await supabase.auth.signUp(
          email: mail,
          password: pass,
          data: {'full_name': fullName.text.trim()},
        );
        if (mounted) {
          setState(() {
            message = 'تم إنشاء الطلب. لو تأكيد البريد مفعّل، افتح رسالة التأكيد ثم سجّل الدخول.';
            isLogin = true;
          });
        }
      }
    } on AuthException catch (e) {
      setState(() => message = e.message);
    } catch (e) {
      setState(() => message = 'حصل خطأ: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.chat_bubble_rounded, color: Color(0xFFD6AD55), size: 64),
                  const SizedBox(height: 12),
                  const Text('SOHBA', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFFD6AD55), letterSpacing: 3)),
                  const Text('صُحبة', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, color: Color(0xFF36C6B0), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 32),
                  Text(isLogin ? 'تسجيل الدخول' : 'إنشاء حساب جديد',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  if (!isLogin) ...[
                    TextField(controller: fullName, decoration: const InputDecoration(labelText: 'الاسم')),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'كلمة المرور'),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD6AD55),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: Text(busy ? 'جارٍ التنفيذ...' : (isLogin ? 'دخول' : 'إنشاء الحساب')),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => setState(() {
                      isLogin = !isLogin;
                      message = '';
                    }),
                    child: Text(isLogin ? 'ليس لديك حساب؟ أنشئ حسابًا' : 'لديك حساب؟ سجّل الدخول'),
                  ),
                  if (message.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(message, textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF36C6B0))),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOHBA | صحبة', style: TextStyle(color: Color(0xFFD6AD55))),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: () async => supabase.auth.signOut(),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xFFD6AD55), size: 56),
              const SizedBox(height: 16),
              const Text('أهلًا بك في صحبة', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(user?.email ?? '', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              const Text(
                'تم تسجيل الدخول بنجاح. هذه نسخة تأسيسية: واجهة الحساب وتسجيل الدخول جاهزان للربط، أما المحادثات والمكالمات والإشعارات فسيتم بناؤها في المراحل التالية.',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.6, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
