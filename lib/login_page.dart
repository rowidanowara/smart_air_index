import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _auth = FirebaseAuth.instance;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        // ✅ تسجيل الدخول
        UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (!userCredential.user!.emailVerified) {
          await _showVerifyDialog(userCredential.user!);
          await _auth.signOut();
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم تسجيل الدخول بنجاح')),
        );
        Navigator.pop(context);

      } else {
        // ✅ إنشاء حساب جديد
        UserCredential userCredential =
        await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        await userCredential.user!.sendEmailVerification();

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              '📨 تم إرسال رسالة تأكيد إلى بريدك الإلكتروني، يرجى التحقق قبل تسجيل الدخول.'),
          duration: Duration(seconds: 5),
        ));

        setState(() => _isLogin = true);
      }
    } on FirebaseAuthException catch (e) {
      String message = 'حدث خطأ، حاول مرة أخرى';
      if (e.code == 'user-not-found') message = '🚫 المستخدم غير موجود';
      if (e.code == 'wrong-password') message = '❌ كلمة المرور غير صحيحة';
      if (e.code == 'email-already-in-use') message = '📧 البريد مستخدم بالفعل';
      if (e.code == 'invalid-email') message = '❗ البريد غير صالح';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _showVerifyDialog(User user) async {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("تأكيد البريد الإلكتروني"),
        content: const Text(
            "بريدك الإلكتروني غير مُفعّل بعد.\nرجاءً تحقق من البريد واضغط على الرابط لتفعيل الحساب."),
        actions: [
          TextButton(
            child: const Text("إعادة إرسال"),
            onPressed: () async {
              await user.sendEmailVerification();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('📨 تم إرسال رسالة تأكيد جديدة'),
              ));
            },
          ),
          TextButton(
            child: const Text("إغلاق"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'تسجيل الدخول' : 'إنشاء حساب'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور'),
            ),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _submit,
              child: Text(_isLogin ? 'تسجيل الدخول' : 'إنشاء حساب'),
            ),
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(_isLogin
                  ? 'ليس لديك حساب؟ أنشئ حساب جديد'
                  : 'لديك حساب؟ سجل الدخول'),
            ),
          ],
        ),
      ),
    );
  }
}
