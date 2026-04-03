import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/auth/presentation/screens/auth_screen.dart';
import 'package:safe_place/shared/widgets/safe_place_primary_button.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';
import 'package:safe_place/shared/widgets/safe_place_text_field.dart';

class AuthFormCard extends StatelessWidget {
  const AuthFormCard({
    super.key,
    required this.formKey,
    required this.authMode,
    required this.isSubmitting,
    required this.errorMessage,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.onModeChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final AuthMode authMode;
  final bool isSubmitting;
  final String? errorMessage;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final ValueChanged<AuthMode> onModeChanged;
  final VoidCallback onSubmit;

  bool get _isSignUp => authMode == AuthMode.signUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafePlaceSurfaceCard(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acceso a Safe Place', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              _isSignUp
                  ? 'Crea una cuenta de prueba para el flujo inicial. Luego la conectaremos a Supabase Auth.'
                  : 'Entra con la cuenta demo o con un usuario creado desde esta misma app.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            _AuthModeSwitch(
              currentMode: authMode,
              onModeChanged: onModeChanged,
            ),
            const SizedBox(height: 18),
            if (_isSignUp) ...[
              SafePlaceTextField(
                fieldKey: const Key('register-name-field'),
                controller: nameController,
                label: 'Nombre',
                hint: 'Ej. Denni',
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Ingresa un nombre valido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
            ],
            SafePlaceTextField(
              fieldKey: const Key('auth-email-field'),
              controller: emailController,
              label: 'Correo',
              hint: 'nombre@correo.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty ||
                    !email.contains('@') ||
                    !email.contains('.')) {
                  return 'Ingresa un correo valido.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            SafePlaceTextField(
              fieldKey: const Key('auth-password-field'),
              controller: passwordController,
              label: 'Contrasena',
              hint: _isSignUp ? 'Minimo 8 caracteres' : 'Tu contrasena',
              obscureText: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => onSubmit(),
              validator: (value) {
                if ((value ?? '').trim().length < 8) {
                  return 'Usa al menos 8 caracteres.';
                }
                return null;
              },
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 14),
              Text(
                errorMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SafePlacePrimaryButton(
              buttonKey: const Key('auth-submit-button'),
              label: _isSignUp ? 'Crear cuenta' : 'Entrar',
              isLoading: isSubmitting,
              onPressed: onSubmit,
            ),
            const SizedBox(height: 14),
            Text(
              _isSignUp
                  ? 'Siguiente paso: persistir usuarios reales con Supabase.'
                  : 'Cuenta demo: demo@safeplace.app / SafePlace123',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthModeSwitch extends StatelessWidget {
  const _AuthModeSwitch({
    required this.currentMode,
    required this.onModeChanged,
  });

  final AuthMode currentMode;
  final ValueChanged<AuthMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceInteractive,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: 'Entrar',
              isActive: currentMode == AuthMode.signIn,
              onTap: () => onModeChanged(AuthMode.signIn),
            ),
          ),
          Expanded(
            child: _ModeButton(
              label: 'Registrarse',
              isActive: currentMode == AuthMode.signUp,
              onTap: () => onModeChanged(AuthMode.signUp),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isActive ? theme.colorScheme.primary : AppColors.clear,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isActive ? AppColors.white : null,
          ),
        ),
      ),
    );
  }
}
