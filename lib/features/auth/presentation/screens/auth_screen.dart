import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/auth/presentation/controllers/auth_controller.dart';
import 'package:safe_place/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:safe_place/shared/widgets/safe_place_logo.dart';

enum AuthMode { signIn, signUp }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController(text: 'demo@safeplace.app');
  final _passwordController = TextEditingController(text: 'SafePlace123');
  AuthMode _mode = AuthMode.signIn;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final didAuthenticate = switch (_mode) {
      AuthMode.signIn => await widget.authController.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      ),
      AuthMode.signUp => await widget.authController.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      ),
    };

    if (!mounted || !didAuthenticate) {
      return;
    }

    Navigator.of(context).pop();
  }

  void _changeMode(AuthMode mode) {
    if (_mode == mode) {
      return;
    }

    setState(() {
      _mode = mode;
      widget.authController.clearError();

      if (mode == AuthMode.signUp) {
        _emailController.clear();
        _passwordController.clear();
      } else {
        _nameController.clear();
        _emailController.text = 'demo@safeplace.app';
        _passwordController.text = 'SafePlace123';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.authBackgroundTop,
              AppColors.authBackgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: widget.authController,
            builder: (context, _) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            tooltip: 'Volver al mapa',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const SafePlaceLogo(),
                        const SizedBox(height: 18),
                        Text(
                          'Crea tu cuenta o entra para guardar historial y reportes.',
                          style: theme.textTheme.displaySmall,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Puedes cerrar esta ventana y seguir usando el mapa como invitado.',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 20),
                        AuthFormCard(
                          formKey: _formKey,
                          authMode: _mode,
                          isSubmitting: widget.authController.isSubmitting,
                          errorMessage: widget.authController.errorMessage,
                          nameController: _nameController,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          onModeChanged: _changeMode,
                          onSubmit: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
