import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../providers/auth_controller.dart';
import '../widgets/auth_scaffold.dart';

/// `POST /auth/register`, followed by an automatic `POST /auth/login`.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  String? _formError;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _formError = null;
      _fieldErrors = const {};
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
            fullName: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );
      // Router redirects to /home once authenticated.
    } on ValidationException catch (e) {
      setState(() {
        _fieldErrors = e.fieldErrors;
        _formError = e.fieldErrors.isEmpty ? e.message : null;
      });
    } on BadRequestException catch (e) {
      // e.g. "Email already registered"
      setState(() {
        if (e.message.toLowerCase().contains('email')) {
          _fieldErrors = {'email': e.message};
        } else {
          _formError = e.message;
        }
      });
    } on AppException catch (e) {
      setState(() => _formError = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: 'Create your account',
      subtitle: 'Track your progress across Engineering Mathematics topics.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (_formError != null) ...[
                FormErrorBanner(message: _formError!),
                const SizedBox(height: AppSpacing.md),
              ],
              AppTextField(
                label: 'Full name',
                hint: 'e.g. NAME',
                controller: _nameController,
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                validator: Validators.fullName,
                errorText: _fieldErrors['full_name'],
                enabled: !_isLoading,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Email',
                hint: 'you@college.edu',
                controller: _emailController,
                prefixIcon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                errorText: _fieldErrors['email'],
                enabled: !_isLoading,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Password',
                hint: 'At least 8 characters',
                controller: _passwordController,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword,
                errorText: _fieldErrors['password'],
                enabled: !_isLoading,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Confirm password',
                hint: 'Re-enter your password',
                controller: _confirmController,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator:
                    Validators.confirmPassword(() => _passwordController.text),
                enabled: !_isLoading,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Create account',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
      footer: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Already have an account?',
              style: Theme.of(context).textTheme.bodyMedium),
          TextButton(
            onPressed: _isLoading
                ? null
                : () => context.canPop()
                    ? context.pop()
                    : context.go(Routes.login),
            child: const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}
