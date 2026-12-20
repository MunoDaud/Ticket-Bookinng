import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'models/ticket.dart';
import 'services/auth_service.dart';
import 'services/booking_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const TicketBookingApp());
}

class TicketBookingApp extends StatefulWidget {
  final AuthService? authService;
  final BookingStore? bookingStore;

  const TicketBookingApp({super.key, this.authService, this.bookingStore});

  @override
  State<TicketBookingApp> createState() => _TicketBookingAppState();
}

class _TicketBookingAppState extends State<TicketBookingApp> {
  late final AuthService _authService =
      widget.authService ?? FirebaseAuthService();
  late final BookingStore _bookingStore =
      widget.bookingStore ?? FirestoreBookingStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ticket Booking',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A35F4)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE5E8F2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE5E8F2)),
          ),
        ),
      ),
      home: _AuthGate(authService: _authService, bookingStore: _bookingStore),
    );
  }
}

const kPrimary = Color(0xFF4A35F4);
const kDark = Color(0xFF17154A);

class TicketBookingLogo extends StatelessWidget {
  final double size;

  const TicketBookingLogo({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.confirmation_number_rounded,
            size: size * 0.7,
            color: kPrimary,
          ),
          Positioned(
            right: size * 0.07,
            bottom: size * 0.07,
            child: Container(
              width: size * 0.34,
              height: size * 0.34,
              decoration: const BoxDecoration(
                color: Color(0xFF25C78A),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, size: size * 0.25, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  final AuthService authService;
  final BookingStore bookingStore;

  const _AuthGate({required this.authService, required this.bookingStore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: authService.authStateChanges,
      initialData: authService.currentUser,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Unable to check your sign-in status. Try again.'),
            ),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return WelcomeScreen(authService: authService, store: bookingStore);
        }
        return HomeScreen(
          user: user,
          authService: authService,
          store: bookingStore,
        );
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  final AuthService authService;
  final BookingStore store;

  const WelcomeScreen({
    super.key,
    required this.authService,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5C55F5),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/welcome_airplane.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x180C0A2E),
                              Color(0x0017154A),
                              Color(0xCC17154A),
                            ],
                            stops: [0, 0.4, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TicketBookingLogo(size: 32),
                              SizedBox(width: 9),
                              Text(
                                'TicketBooking',
                                style: TextStyle(
                                  color: kDark,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 22,
                        right: 22,
                        bottom: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Your next journey\nstarts in the clouds',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                height: 1.08,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 9),
                            Text(
                              'FLIGHTS  •  TRAINS  •  BUSES  •  CARS',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Your Journey, Our Priority',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kDark,
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Plan your trip and book every ride in one place.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF77798A), fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LoginScreen(
                                authService: authService,
                                store: store,
                              ),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Get Started',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded, size: 19),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> fields;
  final GlobalKey<FormState> formKey;
  final String action;
  final String footer;
  final String footerAction;
  final bool isLoading;
  final VoidCallback onAction;
  final VoidCallback onFooter;
  final VoidCallback onGoogle;
  final VoidCallback onApple;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.formKey,
    required this.action,
    required this.footer,
    required this.footerAction,
    this.isLoading = false,
    required this.onAction,
    required this.onFooter,
    required this.onGoogle,
    required this.onApple,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 260,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF756BFF), Color(0xFF3925D8)],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(58),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -80,
                      right: -40,
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                            width: 28,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            child: const Icon(
                              Icons.flight_takeoff,
                              color: Colors.white,
                              size: 29,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                child: Column(
                  children: [
                    Form(
                      key: formKey,
                      child: Column(children: fields),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 54,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : onAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                action,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    if (action == 'Login') ...[
                      const SizedBox(height: 22),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: Color(0xFFE7E8F0))),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'or continue with',
                              style: TextStyle(
                                color: Color(0xFF77798A),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Color(0xFFE7E8F0))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SocialButton(
                              provider: 'Google',
                              onPressed: onGoogle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SocialButton(
                              provider: 'Apple',
                              onPressed: onApple,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          footer,
                          style: const TextStyle(
                            color: Color(0xFF686A7A),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: onFooter,
                          child: Text(
                            footerAction,
                            style: const TextStyle(
                              color: kPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SocialButton extends StatelessWidget {
  final String provider;
  final VoidCallback onPressed;

  const SocialButton({
    super.key,
    required this.provider,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isGoogle = provider == 'Google';
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: isGoogle
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CustomPaint(painter: _GoogleLogoPainter()),
            )
          : const SizedBox(
              width: 20,
              height: 20,
              child: CustomPaint(painter: _AppleLogoPainter()),
            ),
      label: Text(
        provider,
        style: const TextStyle(color: kDark, fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFE3E5ED)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.39;
    const colors = [
      Color(0xFF4285F4),
      Color(0xFF34A853),
      Color(0xFFFBBC05),
      Color(0xFFEA4335),
    ];
    const starts = [-0.52, 1.05, 2.62, 4.19];
    for (var i = 0; i < colors.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.18
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        starts[i],
        1.48,
        false,
        paint,
      );
    }
    final bar = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = size.width * 0.17
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(size.width * 0.94, center.dy),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AppleLogoPainter extends CustomPainter {
  const _AppleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final body = Path()
      ..moveTo(size.width * 0.5, size.height * 0.31)
      ..cubicTo(
        size.width * 0.34,
        size.height * 0.31,
        size.width * 0.25,
        size.height * 0.2,
        size.width * 0.13,
        size.height * 0.28,
      )
      ..cubicTo(
        size.width * 0.02,
        size.height * 0.37,
        size.width * 0.1,
        size.height * 0.66,
        size.width * 0.23,
        size.height * 0.84,
      )
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.96,
        size.width * 0.39,
        size.height * 0.89,
        size.width * 0.51,
        size.height * 0.89,
      )
      ..cubicTo(
        size.width * 0.62,
        size.height * 0.89,
        size.width * 0.69,
        size.height * 0.96,
        size.width * 0.78,
        size.height * 0.84,
      )
      ..cubicTo(
        size.width * 0.9,
        size.height * 0.67,
        size.width * 0.98,
        size.height * 0.4,
        size.width * 0.84,
        size.height * 0.29,
      )
      ..cubicTo(
        size.width * 0.73,
        size.height * 0.21,
        size.width * 0.62,
        size.height * 0.31,
        size.width * 0.5,
        size.height * 0.31,
      )
      ..close();
    canvas.drawPath(body, paint);

    final leaf = Path()
      ..moveTo(size.width * 0.52, size.height * 0.23)
      ..cubicTo(
        size.width * 0.52,
        size.height * 0.1,
        size.width * 0.64,
        size.height * 0.03,
        size.width * 0.78,
        size.height * 0.04,
      )
      ..cubicTo(
        size.width * 0.77,
        size.height * 0.17,
        size.width * 0.67,
        size.height * 0.25,
        size.width * 0.52,
        size.height * 0.23,
      )
      ..close();
    canvas.drawPath(leaf, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LoginScreen extends StatefulWidget {
  final AuthService authService;
  final BookingStore store;

  const LoginScreen({
    super.key,
    required this.authService,
    required this.store,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.authService.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSocialNotice(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$provider sign-in is not configured yet.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome Back!',
      subtitle: 'Sign in to continue your journey',
      formKey: _formKey,
      action: 'Login',
      isLoading: _isLoading,
      footer: "Don't have an account?",
      footerAction: 'Register',
      onAction: _login,
      onFooter: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RegisterScreen(
            authService: widget.authService,
            store: widget.store,
          ),
        ),
      ),
      onGoogle: () => _showSocialNotice('Google'),
      onApple: () => _showSocialNotice('Apple'),
      fields: [
        _AuthField(
          icon: Icons.mail_outline,
          hint: 'Email Address',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        const SizedBox(height: 14),
        _AuthField(
          icon: Icons.lock_outline,
          hint: 'Password',
          controller: _passwordController,
          obscure: true,
          validator: (value) => value == null || value.length < 6
              ? 'Password must be at least 6 characters'
              : null,
        ),
      ],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  final AuthService authService;
  final BookingStore store;

  const RegisterScreen({
    super.key,
    required this.authService,
    required this.store,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.authService.createUserWithEmailAndPassword(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create Account',
      subtitle: 'Join us for a better travel experience',
      formKey: _formKey,
      action: 'Register',
      isLoading: _isLoading,
      footer: 'Already have an account?',
      footerAction: 'Login',
      onAction: _register,
      onFooter: () => Navigator.pop(context),
      onGoogle: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google sign-in is not configured yet.')),
      ),
      onApple: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Apple sign-in is not configured yet.')),
      ),
      fields: [
        _AuthField(
          icon: Icons.person_outline,
          hint: 'Full Name',
          controller: _nameController,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Enter your full name'
              : null,
        ),
        const SizedBox(height: 12),
        _AuthField(
          icon: Icons.mail_outline,
          hint: 'Email Address',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        const SizedBox(height: 12),
        _AuthField(
          icon: Icons.lock_outline,
          hint: 'Password',
          controller: _passwordController,
          obscure: true,
          validator: (value) => value == null || value.length < 6
              ? 'Password must be at least 6 characters'
              : null,
        ),
        const SizedBox(height: 12),
        _AuthField(
          icon: Icons.lock_outline,
          hint: 'Confirm Password',
          controller: _confirmPasswordController,
          obscure: true,
          validator: (value) => value != _passwordController.text
              ? 'Passwords do not match'
              : null,
        ),
      ],
    );
  }
}

String? _validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Enter your email address';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
    return 'Enter a valid email address';
  }
  return null;
}

class _AuthField extends StatelessWidget {
  final IconData icon;
  final String hint;
  final bool obscure;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?) validator;

  const _AuthField({
    required this.icon,
    required this.hint,
    required this.controller,
    required this.validator,
    this.keyboardType,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: kPrimary),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFFAFAFD),
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        errorMaxLines: 2,
        suffixIcon: obscure
            ? const Icon(
                Icons.visibility_outlined,
                color: Color(0xFF77798A),
                size: 19,
              )
            : null,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final AppUser user;
  final AuthService authService;
  final BookingStore store;

  const HomeScreen({
    super.key,
    required this.user,
    required this.authService,
    required this.store,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  int _selectedTab = 0;
  TransportCategory _category = TransportCategory.flights;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) => setState(() => _selectedTab = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(widget.user.displayName ?? 'Muna'),
                accountEmail: Text(widget.user.email ?? ''),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: kPrimary, size: 32),
                ),
                decoration: BoxDecoration(color: kPrimary),
              ),
              _drawerItem(Icons.home_outlined, 'Home', 0),
              _drawerItem(Icons.confirmation_number_outlined, 'My Tickets', 1),
              _drawerItem(Icons.person_outline, 'Profile', 2),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Help'),
                onTap: () {
                  Navigator.pop(context);
                  showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Help'),
                      content: const Text(
                        'Choose a travel category, search for a destination, '
                        'and book a ticket. Your bookings appear in My Tickets.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Got it'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _HomeTab(
            user: widget.user,
            store: widget.store,
            category: _category,
            searchController: _searchController,
            onCategoryTap: _openCategory,
            onShowTickets: _showTickets,
            onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          MyTicketsScreen(
            user: widget.user,
            store: widget.store,
            onBrowse: () => _selectTab(0),
          ),
          ProfileScreen(
            user: widget.user,
            authService: widget.authService,
            store: widget.store,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: _selectTab,
        selectedItemColor: kPrimary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'My Tickets',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon, color: _selectedTab == index ? kPrimary : null),
      title: Text(title),
      selected: _selectedTab == index,
      onTap: () {
        Navigator.pop(context);
        _selectTab(index);
      },
    );
  }

  void _openCategory(TransportCategory category) {
    setState(() => _category = category);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TravelSearchScreen(
          category: category,
          user: widget.user,
          store: widget.store,
          initialDestination: _searchController.text.trim(),
          onShowTickets: _showTickets,
        ),
      ),
    );
  }

  void _showTickets() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _selectTab(1);
  }
}

class _HomeTab extends StatelessWidget {
  final AppUser user;
  final BookingStore store;
  final TransportCategory category;
  final TextEditingController searchController;
  final ValueChanged<TransportCategory> onCategoryTap;
  final VoidCallback onShowTickets;
  final VoidCallback onOpenDrawer;

  const _HomeTab({
    required this.user,
    required this.store,
    required this.category,
    required this.searchController,
    required this.onCategoryTap,
    required this.onShowTickets,
    required this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 500;
          final heroHeight = (constraints.maxHeight * (compact ? 0.42 : 0.39))
              .clamp(compact ? 125.0 : 210.0, 310.0)
              .toDouble();
          return Column(
            children: [
              SizedBox(height: heroHeight, child: _buildHero(context)),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7F8FC),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: compact
                      ? SingleChildScrollView(
                          child: _buildHomeContent(
                            context,
                            includeSearch: true,
                          ),
                        )
                      : Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: _buildHomeContent(
                                  context,
                                  includeSearch: false,
                                ),
                              ),
                            ),
                            _buildSearchButton(context),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHomeContent(
    BuildContext context, {
    required bool includeSearch,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Row(
            children: [
              for (final item in TransportCategory.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _TransportButton(
                      icon: item.icon,
                      label: item.label,
                      selected: item == category,
                      onTap: () => onCategoryTap(item),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Popular Destinations',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => DestinationListScreen(
                      user: user,
                      category: category,
                      store: store,
                      onShowTickets: onShowTickets,
                    ),
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: kPrimary,
                  padding: EdgeInsets.zero,
                ),
                child: const Text(
                  'See All  →',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 120,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: _destinationsFor(category).length,
            separatorBuilder: (_, _) => const SizedBox(width: 11),
            itemBuilder: (context, index) {
              final destination = _destinationsFor(category)[index];
              return _DestinationCard(
                name: destination.name,
                price: destination.price,
                color: destination.color,
                onTap: () => _showDestinationSheet(
                  context,
                  destination,
                  category,
                  user,
                  store,
                  onShowTickets,
                ),
              );
            },
          ),
        ),
        if (includeSearch) _buildSearchButton(context),
      ],
    );
  }

  Widget _buildSearchButton(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
    child: SizedBox(
      height: 48,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _openSearch(context),
        icon: const Icon(Icons.search_rounded),
        label: Text(category.actionLabel),
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    ),
  );

  Widget _buildHero(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/welcome_airplane.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (context, error, stackTrace) => const ColoredBox(
            color: Color(0xFF73BDF7),
            child: Icon(Icons.flight_rounded, color: Colors.white, size: 72),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x4D102E58), Color(0x00102E58), Color(0xCC102E58)],
              stops: [0, 0.42, 1],
            ),
          ),
        ),
        Positioned(
          top: 4,
          left: 12,
          right: 12,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Open menu',
                onPressed: onOpenDrawer,
                icon: const Icon(Icons.menu, color: Colors.white),
              ),
              const Expanded(
                child: Text(
                  'Ticket Booking',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Color(0x66000000), blurRadius: 8)],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => _showNotifications(context),
                icon: const Icon(Icons.notifications_none, color: Colors.white),
              ),
            ],
          ),
        ),
        Positioned(
          left: 22,
          right: 20,
          bottom: 76,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${user.displayName ?? 'Muna'} 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Color(0x66000000), blurRadius: 8)],
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Where do you want to go?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Color(0x66000000), blurRadius: 6)],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 12,
          child: SizedBox(
            height: 52,
            child: TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _openSearch(context),
              decoration: InputDecoration(
                hintText: category.searchHint,
                prefixIcon: const Icon(Icons.search, color: kPrimary),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TravelSearchScreen(
          category: category,
          user: user,
          store: store,
          initialDestination: searchController.text.trim(),
          onShowTickets: onShowTickets,
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: Color(0xFFEEEFFF),
                  child: Icon(Icons.confirmation_number, color: kPrimary),
                ),
                title: Text('Your travel updates will appear here.'),
                subtitle: Text('You are all caught up.'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TravelSearchScreen extends StatefulWidget {
  final TransportCategory category;
  final AppUser user;
  final BookingStore store;
  final String initialDestination;
  final VoidCallback onShowTickets;

  const TravelSearchScreen({
    super.key,
    required this.category,
    required this.user,
    required this.store,
    required this.onShowTickets,
    this.initialDestination = '',
  });

  @override
  State<TravelSearchScreen> createState() => _TravelSearchScreenState();
}

class _TravelSearchScreenState extends State<TravelSearchScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  late DateTime _travelDate;
  String? _selectedVehicle;

  bool get _isCarRental => widget.category == TransportCategory.cars;

  @override
  void initState() {
    super.initState();
    _fromController = TextEditingController(text: 'Mogadishu');
    _toController = TextEditingController(text: widget.initialDestination);
    _travelDate = DateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 7)),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.category) {
      TransportCategory.flights => 'Flight Tickets',
      TransportCategory.train => 'Train Tickets',
      TransportCategory.buses => 'Bus Tickets',
      TransportCategory.cars => 'Car Rentals',
    };
    final headline = switch (widget.category) {
      TransportCategory.flights => 'Book Flight Tickets',
      TransportCategory.train => 'Book Train Tickets',
      TransportCategory.buses => 'Book Bus Tickets',
      TransportCategory.cars => 'Rent a Car',
    };
    final subtitle = switch (widget.category) {
      TransportCategory.flights => 'Find the best flights for your journey',
      TransportCategory.train => 'Travel comfortably by train',
      TransportCategory.buses => 'Travel across the country',
      TransportCategory.cars => 'Choose a car and drive your way',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 148,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF766BFF), Color(0xFF3825D7)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 20,
                      top: 16,
                      child: Icon(
                        widget.category.icon,
                        color: Colors.white.withValues(alpha: 0.2),
                        size: 106,
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 20,
                      right: 110,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            headline,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x10000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _locationField(
                        controller: _fromController,
                        label: _isCarRental ? 'Pick-up Location' : 'From',
                        hint: _isCarRental
                            ? 'Select pick-up location'
                            : 'Select departure station or city',
                        icon: _isCarRental
                            ? Icons.location_on_outlined
                            : widget.category.icon,
                        validator: (value) => _requiredLocation(value, 'start'),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        heightFactor: 0.8,
                        child: IconButton(
                          tooltip: 'Swap locations',
                          onPressed: () {
                            final from = _fromController.text;
                            _fromController.text = _toController.text;
                            _toController.text = from;
                          },
                          icon: const Icon(
                            Icons.swap_vert_circle,
                            color: kPrimary,
                            size: 30,
                          ),
                        ),
                      ),
                      _locationField(
                        controller: _toController,
                        label: _isCarRental ? 'Drop-off Location' : 'To',
                        hint: _isCarRental
                            ? 'Select drop-off location'
                            : 'Select arrival station or city',
                        icon: Icons.location_on_outlined,
                        validator: (value) {
                          final requiredError = _requiredLocation(value, 'end');
                          if (requiredError != null) return requiredError;
                          if (value!.trim().toLowerCase() ==
                              _fromController.text.trim().toLowerCase()) {
                            return 'Choose a different destination';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: _selectDate,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          foregroundColor: kDark,
                          side: const BorderSide(color: Color(0xFFE5E8F2)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              color: kPrimary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${_isCarRental ? 'Pick-up Date' : 'Departure Date'}'
                                '  •  ${_formatTravelDate(_travelDate)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.edit_calendar_outlined,
                              color: kPrimary,
                              size: 19,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _search,
                          icon: const Icon(Icons.search),
                          label: Text(widget.category.actionLabel),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    _isCarRental
                        ? 'Popular Cars'
                        : widget.category == TransportCategory.flights
                        ? 'Popular Destinations'
                        : 'Popular Routes',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _seeAll,
                    style: TextButton.styleFrom(
                      foregroundColor: kPrimary,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'See All  →',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              if (_isCarRental)
                for (final car in _optionsFor(TransportCategory.cars))
                  _PopularTravelCard(
                    title: car.name,
                    subtitle: '${car.code} • ${car.price}',
                    icon: Icons.directions_car,
                    selected: _selectedVehicle == car.name,
                    onTap: () => setState(() => _selectedVehicle = car.name),
                  )
              else
                for (final destination in _destinationsFor(widget.category))
                  _PopularTravelCard(
                    title:
                        '${_fromController.text.trim().isEmpty ? 'Mogadishu' : _fromController.text.trim()} → ${destination.name}',
                    subtitle:
                        '${_durationFor(widget.category)} • From ${destination.price}',
                    icon: widget.category.icon,
                    onTap: () =>
                        setState(() => _toController.text = destination.name),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: kPrimary),
        filled: true,
        fillColor: const Color(0xFFFAFAFD),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: 12,
        ),
        errorMaxLines: 2,
      ),
    );
  }

  String? _requiredLocation(String? value, String endpoint) =>
      value == null || value.trim().isEmpty
      ? 'Enter a ${endpoint == 'start' ? 'departure' : 'destination'} location'
      : null;

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _travelDate.isBefore(today) ? today : _travelDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme
              .copyWith(primary: kPrimary),
        ),
        child: child!,
      ),
    );
    if (selected != null) setState(() => _travelDate = selected);
  }

  void _search() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(
          category: widget.category,
          query: _toController.text.trim(),
          origin: _fromController.text.trim(),
          destination: _toController.text.trim(),
          travelDate: _travelDate,
          selectedVehicle: _selectedVehicle,
          user: widget.user,
          store: widget.store,
          onShowTickets: widget.onShowTickets,
        ),
      ),
    );
  }

  void _seeAll() {
    if (_isCarRental) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ResultsScreen(
            category: widget.category,
            query: _toController.text.trim(),
            origin: _fromController.text.trim(),
            destination: _toController.text.trim(),
            travelDate: _travelDate,
            user: widget.user,
            store: widget.store,
            onShowTickets: widget.onShowTickets,
          ),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DestinationListScreen(
          user: widget.user,
          category: widget.category,
          store: widget.store,
          onShowTickets: widget.onShowTickets,
        ),
      ),
    );
  }

  String _durationFor(TransportCategory category) => switch (category) {
    TransportCategory.flights => 'Direct route',
    TransportCategory.train => '5h 15m',
    TransportCategory.buses => '6h 00m',
    TransportCategory.cars => 'Self drive',
  };
}

class _PopularTravelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PopularTravelCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? const Color(0xFFF0EEFF) : Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEEEFFF),
          child: Icon(icon, color: kPrimary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.chevron_right,
          color: kPrimary,
        ),
      ),
    );
  }
}

class MyTicketsScreen extends StatefulWidget {
  final AppUser user;
  final BookingStore store;
  final VoidCallback onBrowse;

  const MyTicketsScreen({
    super.key,
    required this.user,
    required this.store,
    required this.onBrowse,
  });

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  bool _showPast = false;
  late Stream<List<Ticket>> _ticketStream;

  @override
  void initState() {
    super.initState();
    _ticketStream = widget.store.watchTickets(widget.user.uid);
  }

  void _retryLoadingTickets() {
    setState(() {
      _ticketStream = widget.store.watchTickets(widget.user.uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            TicketBookingLogo(size: 30),
            SizedBox(width: 10),
            Text('My Tickets'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Upcoming')),
                ButtonSegment(value: true, label: Text('Past')),
              ],
              selected: {_showPast},
              onSelectionChanged: (selection) =>
                  setState(() => _showPast = selection.first),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Ticket>>(
              stream: _ticketStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_outlined,
                            color: Color(0xFF77798A),
                            size: 44,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Unable to load tickets. Check your connection and try again.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _retryLoadingTickets,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final today = DateUtils.dateOnly(DateTime.now());
                final tickets = (snapshot.data ?? const <Ticket>[]).where((
                  ticket,
                ) {
                  final travelDay = DateUtils.dateOnly(ticket.travelDate);
                  return _showPast
                      ? travelDay.isBefore(today)
                      : !travelDay.isBefore(today);
                }).toList();
                if (tickets.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showPast
                                ? Icons.history
                                : Icons.confirmation_number_outlined,
                            size: 62,
                            color: const Color(0xFFB7B8C7),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _showPast
                                ? 'No past bookings yet'
                                : 'No upcoming bookings',
                            style: const TextStyle(
                              color: kDark,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your booked tickets will show up here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF77798A)),
                          ),
                          if (!_showPast) ...[
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: widget.onBrowse,
                              icon: const Icon(Icons.search),
                              label: const Text('Find a trip'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  itemBuilder: (context, index) =>
                      _TicketCard(ticket: tickets[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final AppUser user;
  final AuthService authService;
  final BookingStore store;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.authService,
    required this.store,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _emailUpdatesEnabled = false;
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await widget.authService.signOut();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFEEEFFF),
                    child: Icon(Icons.person, color: kPrimary, size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user.displayName ?? 'Muna',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: kDark,
                          ),
                        ),
                        Text(widget.user.email ?? ''),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit profile',
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile editing is not available yet.'),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, color: kPrimary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<Ticket>>(
            stream: widget.store.watchTickets(widget.user.uid),
            builder: (context, snapshot) => Card(
              child: ListTile(
                leading: const Icon(Icons.history, color: kPrimary),
                title: const Text('Booking history'),
                subtitle: Text(
                  snapshot.hasError
                      ? 'Booking history unavailable'
                      : '${snapshot.data?.length ?? 0} bookings',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final home = context
                      .findAncestorStateOfType<_HomeScreenState>();
                  home?._selectTab(1);
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              'Preferences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Push notifications'),
                  value: _notificationsEnabled,
                  onChanged: (value) =>
                      setState(() => _notificationsEnabled = value),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.email_outlined),
                  title: const Text('Email updates'),
                  value: _emailUpdatesEnabled,
                  onChanged: (value) =>
                      setState(() => _emailUpdatesEnabled = value),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: kPrimary),
                    title: const Text('Sign out'),
                    trailing: _isSigningOut
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: _isSigningOut ? null : _signOut,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final Ticket ticket;

  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEEEFFF),
          child: Icon(ticket.category.icon, color: kPrimary),
        ),
        title: Text(
          ticket.destination,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${ticket.category.label} • ${ticket.reference}\n'
          '${ticket.travelDate.day}/${ticket.travelDate.month}/${ticket.travelDate.year}',
        ),
        isThreeLine: true,
        trailing: Text(
          ticket.price,
          style: const TextStyle(
            color: kPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('${ticket.destination} ticket'),
            content: Text(
              '${ticket.category.label}\n${ticket.reference}\n${ticket.price}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Destination {
  final String name;
  final String price;
  final Color color;

  const Destination(this.name, this.price, this.color);
}

String _formatTravelDate(DateTime date) =>
    '${_monthName(date.month)} ${date.day}, ${date.year}';

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

const List<Destination> _destinations = [
  Destination('Dubai', '\$450', Color(0xFF75A5CF)),
  Destination('Istanbul', '\$420', Color(0xFFE0A76B)),
  Destination('Hargeisa', '\$15', Color(0xFF82B59A)),
  Destination('Bosaso', '\$20', Color(0xFFD19B6D)),
  Destination('Kismayo', '\$18', Color(0xFF789BC2)),
];

List<Destination> _destinationsFor(TransportCategory category) =>
    category == TransportCategory.flights
    ? _destinations.take(2).toList(growable: false)
    : _destinations.skip(2).toList(growable: false);

void _showDestinationSheet(
  BuildContext context,
  Destination destination,
  TransportCategory category,
  AppUser user,
  BookingStore store,
  VoidCallback onShowTickets,
) {
  var isBooking = false;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: destination.color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.location_city,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Popular ${category.label.toLowerCase()} destination',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Travel to ${destination.name} from ${destination.price}.',
                style: const TextStyle(color: Color(0xFF666879)),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isBooking
                      ? null
                      : () async {
                          setSheetState(() => isBooking = true);
                          final ticket = await _saveBooking(
                            context,
                            store,
                            user,
                            destination,
                            category,
                          );
                          if (ticket == null) {
                            if (sheetContext.mounted) {
                              setSheetState(() => isBooking = false);
                            }
                            return;
                          }
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${ticket.destination} ticket added to My Tickets.',
                              ),
                              action: SnackBarAction(
                                label: 'View',
                                onPressed: onShowTickets,
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                  ),
                  child: isBooking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Book Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<Ticket?> _saveBooking(
  BuildContext context,
  BookingStore store,
  AppUser user,
  Destination destination,
  TransportCategory category, {
  String? price,
  DateTime? travelDate,
}) async {
  try {
    return await store.addTicket(
      uid: user.uid,
      destination: destination.name,
      category: category,
      price: price ?? destination.price,
      travelDate: travelDate,
    );
  } catch (error) {
    debugPrint('Booking save failed: $error');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save your booking. Check your connection and try again.',
          ),
        ),
      );
    }
    return null;
  }
}

class DestinationListScreen extends StatefulWidget {
  final AppUser user;
  final TransportCategory category;
  final BookingStore store;
  final VoidCallback onShowTickets;

  const DestinationListScreen({
    super.key,
    required this.user,
    required this.category,
    required this.store,
    required this.onShowTickets,
  });

  @override
  State<DestinationListScreen> createState() => _DestinationListScreenState();
}

class _DestinationListScreenState extends State<DestinationListScreen> {
  String? _bookingDestination;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Text('Popular Destinations'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final destination in _destinationsFor(widget.category))
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: destination.color,
                  child: const Icon(Icons.location_city, color: Colors.white),
                ),
                title: Text(destination.name),
                subtitle: Text(
                  '${destination.price} • ${widget.category.label}',
                ),
                trailing: ElevatedButton(
                  onPressed: _bookingDestination == null
                      ? () => _bookDestination(destination)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                  ),
                  child: _bookingDestination == destination.name
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Book Now'),
                ),
                onTap: () => _showDestinationSheet(
                  context,
                  destination,
                  widget.category,
                  widget.user,
                  widget.store,
                  widget.onShowTickets,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _bookDestination(Destination destination) async {
    setState(() => _bookingDestination = destination.name);
    try {
      final ticket = await _saveBooking(
        context,
        widget.store,
        widget.user,
        destination,
        widget.category,
      );
      if (ticket == null || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${ticket.destination} ticket added to My Tickets.'),
          action: SnackBarAction(
            label: 'View',
            onPressed: widget.onShowTickets,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _bookingDestination = null);
    }
  }
}

class _TransportButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TransportButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          height: 70,
          decoration: BoxDecoration(
            color: selected ? kPrimary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? Colors.white : kDark, size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : kDark,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  final String name;
  final String price;
  final Color color;
  final VoidCallback onTap;

  const _DestinationCard({
    required this.name,
    required this.price,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 176,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _destinationPhoto(name),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: color,
                    child: const Icon(
                      Icons.landscape_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xD9000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 11,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        price,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _destinationPhoto(String name) => switch (name.toLowerCase()) {
  'dubai' => 'assets/images/destination_dubai.jpg',
  'istanbul' => 'assets/images/destination_istanbul.jpg',
  'paris' => 'assets/images/destination_paris.jpg',
  _ => 'assets/images/destination_dubai.jpg',
};

class ResultsScreen extends StatelessWidget {
  final TransportCategory category;
  final String query;
  final String origin;
  final String destination;
  final DateTime travelDate;
  final String? selectedVehicle;
  final AppUser user;
  final BookingStore store;
  final VoidCallback onShowTickets;

  const ResultsScreen({
    super.key,
    required this.category,
    required this.query,
    required this.origin,
    required this.destination,
    required this.travelDate,
    this.selectedVehicle,
    required this.user,
    required this.store,
    required this.onShowTickets,
  });

  @override
  Widget build(BuildContext context) {
    final filteredDestinations = _destinationsFor(category)
        .where(
          (destination) =>
              query.isEmpty ||
              destination.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    final options = _optionsFor(category)
        .where(
          (option) => selectedVehicle == null || option.name == selectedVehicle,
        )
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: Text(
          category.resultsLabel,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Search details',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Search details'),
                content: Text(
                  '${category.label}: $origin → $destination\n'
                  'Date: ${_formatTravelDate(travelDate)}\n'
                  '${selectedVehicle == null ? 'Showing all available options.' : 'Vehicle: $selectedVehicle'}',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const Text(
                      'From',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Flexible(
                      child: Text(
                        origin,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(Icons.arrow_forward, color: kPrimary, size: 18),
                    Flexible(
                      child: Text(
                        destination,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${category.label} • ${_formatTravelDate(travelDate)}',
                  style: const TextStyle(color: Color(0xFF77798A)),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredDestinations.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Text(
                        'No destinations match your search. Try Dubai or Istanbul.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      for (final destination in filteredDestinations)
                        for (final option in options)
                          _FlightCard(
                            airline: option.name,
                            code: option.code,
                            time: option.time,
                            duration: option.duration,
                            price: option.price ?? destination.price,
                            color: option.color,
                            icon: category.icon,
                            onBook: () async {
                              final ticket = await _saveBooking(
                                context,
                                store,
                                user,
                                destination,
                                category,
                                price: option.price ?? destination.price,
                                travelDate: travelDate,
                              );
                              if (ticket == null || !context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ConfirmationScreen(
                                    ticket: ticket,
                                    onShowTickets: onShowTickets,
                                  ),
                                ),
                              );
                            },
                          ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _TravelOption {
  final String name;
  final String code;
  final String time;
  final String duration;
  final Color color;
  final String? price;

  const _TravelOption(
    this.name,
    this.code,
    this.time,
    this.duration,
    this.color, [
    this.price,
  ]);
}

List<_TravelOption> _optionsFor(TransportCategory category) {
  return switch (category) {
    TransportCategory.flights => const [
      _TravelOption(
        'Emirates',
        'EK721',
        '08:00 AM - 12:30 PM',
        '4h 30m',
        Color(0xFFD80000),
      ),
      _TravelOption(
        'QATAR',
        'QR657',
        '09:20 AM - 01:50 PM',
        '4h 30m',
        Color(0xFF701D4B),
      ),
      _TravelOption(
        'flydubai',
        'FZ102',
        '10:30 AM - 02:20 PM',
        '3h 50m',
        Color(0xFFFF6A00),
      ),
    ],
    TransportCategory.train => const [
      _TravelOption(
        'Express Rail',
        'ER204',
        '08:00 AM - 01:15 PM',
        '5h 15m',
        Color(0xFF298B62),
      ),
      _TravelOption(
        'CityLink',
        'CL118',
        '10:30 AM - 03:45 PM',
        '5h 15m',
        Color(0xFF4169A1),
      ),
    ],
    TransportCategory.buses => const [
      _TravelOption(
        'Travel Coach',
        'TC310',
        '07:30 AM - 04:00 PM',
        '8h 30m',
        Color(0xFFCC7733),
      ),
      _TravelOption(
        'InterCity',
        'IC206',
        '09:00 AM - 05:30 PM',
        '8h 30m',
        Color(0xFF4169A1),
      ),
    ],
    TransportCategory.cars => const [
      _TravelOption(
        'Toyota Corolla',
        'Compact • From \$40/day',
        'Pickup from 08:00 AM',
        'Automatic • Self drive',
        Color(0xFF6D5BD0),
        '\$40/day',
      ),
      _TravelOption(
        'Toyota Land Cruiser',
        'SUV • From \$80/day',
        'Pickup from 09:00 AM',
        'Automatic • 7 seats',
        Color(0xFF4169A1),
        '\$80/day',
      ),
      _TravelOption(
        'Hyundai Elantra',
        'Sedan • From \$35/day',
        'Pickup from 10:00 AM',
        'Automatic • Self drive',
        Color(0xFF4169A1),
        '\$35/day',
      ),
    ],
  };
}

class _FlightCard extends StatefulWidget {
  final String airline;
  final String code;
  final String time;
  final String duration;
  final String price;
  final Color color;
  final IconData icon;
  final Future<void> Function() onBook;

  const _FlightCard({
    required this.airline,
    required this.code,
    required this.time,
    required this.duration,
    required this.price,
    required this.color,
    required this.icon,
    required this.onBook,
  });

  @override
  State<_FlightCard> createState() => _FlightCardState();
}

class _FlightCardState extends State<_FlightCard> {
  bool _isBooking = false;

  Future<void> _book() async {
    setState(() => _isBooking = true);
    try {
      await widget.onBook();
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(widget.icon, color: widget.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.airline,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(widget.code, style: const TextStyle(fontSize: 11)),
                const SizedBox(height: 3),
                Text(
                  widget.time,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  widget.duration,
                  style: const TextStyle(fontSize: 10, color: kPrimary),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                widget.price,
                style: const TextStyle(
                  color: kPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  onPressed: _isBooking ? null : _book,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isBooking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Book Now', style: TextStyle(fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ConfirmationScreen extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onShowTickets;

  const ConfirmationScreen({
    super.key,
    required this.ticket,
    required this.onShowTickets,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            TicketBookingLogo(size: 30),
            SizedBox(width: 10),
            Text(
              'Booking Confirmation',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 180,
                height: 150,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEEFFF),
                  shape: BoxShape.circle,
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.confirmation_number, color: kPrimary, size: 110),
                    Positioned(
                      right: 25,
                      bottom: 25,
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Color(0xFF25C78A),
                        child: Icon(Icons.check, color: Colors.white, size: 32),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Booking Confirmed!',
                style: TextStyle(
                  fontSize: 23,
                  color: kDark,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your ticket has been booked successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Booking Reference',
                      style: TextStyle(fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.reference,
                      style: const TextStyle(
                        fontSize: 16,
                        color: kDark,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TicketDetail(
                      icon: ticket.category.icon,
                      text: 'Mogadishu  →  ${ticket.destination}',
                    ),
                    const SizedBox(height: 10),
                    _TicketDetail(
                      icon: Icons.calendar_today,
                      text:
                          '${ticket.travelDate.day}/${ticket.travelDate.month}/${ticket.travelDate.year}',
                    ),
                    const SizedBox(height: 10),
                    _TicketDetail(
                      icon: Icons.payments_outlined,
                      text: ticket.price,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Ticket details'),
                      content: Text(
                        '${ticket.category.label} to ${ticket.destination}\n'
                        'Reference: ${ticket.reference}\n'
                        'Price: ${ticket.price}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('View Ticket'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                    onShowTickets();
                  },
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: const Text('View My Tickets'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimary,
                    side: const BorderSide(color: kPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketDetail extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TicketDetail({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: kPrimary, size: 18),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
