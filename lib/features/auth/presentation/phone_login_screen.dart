import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/country_data.dart';
import 'auth_providers.dart';
import 'auth_widgets.dart';

/// Phone-number sign-in: number entry, then the 6-digit SMS verification code.
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  late CountryInfo _country;
  bool _codeSent = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final currency = ref.read(appCurrencyProvider);
    _country = CountryCatalog.byCode(currency.countryCode);
    Future.microtask(() {
      if (mounted) ref.read(authControllerProvider.notifier).clearMessages();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String get _fullPhone {
    final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final trimmed = digits.startsWith('0') ? digits.substring(1) : digits;
    return '${_country.dial}$trimmed';
  }

  bool get _phoneLooksValid {
    final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 6 && digits.length <= 14;
  }

  Future<void> _sendCode() async {
    final strings = ref.read(appStringsProvider);
    if (!_phoneLooksValid) {
      setState(() => _localError = strings.t('phone_invalid'));
      return;
    }
    setState(() => _localError = null);
    final ok =
        await ref.read(authControllerProvider.notifier).sendPhoneOtp(_fullPhone);
    if (ok && mounted) setState(() => _codeSent = true);
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.length < 4) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .verifyPhoneOtp(_fullPhone, code);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final auth = ref.watch(authControllerProvider);

    final remoteError = auth.errorMessage == null
        ? null
        : (auth.errorMessage == AuthController.notConfiguredCode
            ? strings.t('not_configured')
            : auth.errorMessage);
    final error = _localError ?? remoteError;

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AuthBackdrop(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AuthPalette.ink,
                            ),
                            onPressed: () {
                              if (_codeSent) {
                                setState(() => _codeSent = false);
                              } else {
                                context.go(AppRoutes.login);
                              }
                            },
                          ),
                          const Spacer(),
                          const AuthLanguageButton(),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: AuthPalette.cta,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(
                          _codeSent
                              ? Icons.sms_rounded
                              : Icons.phone_iphone_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _codeSent
                            ? strings.t('code_title')
                            : strings.t('phone_title'),
                        style: const TextStyle(
                          color: AuthPalette.ink,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (_codeSent) ...[
                        const SizedBox(height: 6),
                        Text(
                          _fullPhone,
                          style: const TextStyle(
                            color: AuthPalette.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      if (error != null) ...[
                        AuthErrorBanner(message: error),
                        const SizedBox(height: 14),
                      ],
                      if (!_codeSent) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CountryDialPicker(
                              value: _country,
                              onChanged: (c) => setState(() => _country = c),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9 ]'),
                                  ),
                                ],
                                style: const TextStyle(
                                  color: AuthPalette.ink,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: authFieldDecoration(
                                  hint: '1711 000000',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        AuthPrimaryButton(
                          label: strings.t('send_code'),
                          icon: Icons.send_rounded,
                          isLoading: auth.isLoading,
                          onPressed: _sendCode,
                        ),
                      ] else ...[
                        TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            color: AuthPalette.ink,
                            fontSize: 28,
                            letterSpacing: 10,
                            fontWeight: FontWeight.w900,
                          ),
                          decoration:
                              authFieldDecoration(hint: '••••••').copyWith(
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 22),
                        AuthPrimaryButton(
                          label: strings.t('verify'),
                          icon: Icons.verified_rounded,
                          isLoading: auth.isLoading,
                          onPressed: _verify,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: auth.isLoading ? null : _sendCode,
                          child: Text(
                            strings.t('send_code'),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryDialPicker extends StatelessWidget {
  const _CountryDialPicker({required this.value, required this.onChanged});

  final CountryInfo value;
  final ValueChanged<CountryInfo> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AuthPalette.field,
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value.code,
          dropdownColor: Colors.white,
          menuMaxHeight: 360,
          icon: const Icon(Icons.expand_more_rounded, color: AuthPalette.muted),
          selectedItemBuilder: (context) => [
            for (final c in CountryCatalog.all)
              Center(
                child: Text(
                  '${c.flag} ${c.dial}',
                  style: const TextStyle(
                    color: AuthPalette.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
          ],
          items: [
            for (final c in CountryCatalog.all)
              DropdownMenuItem<String>(
                value: c.code,
                child: Text(
                  '${c.flag}  ${c.name} (${c.dial})',
                  style: const TextStyle(color: AuthPalette.ink),
                ),
              ),
          ],
          onChanged: (code) {
            if (code != null) onChanged(CountryCatalog.byCode(code));
          },
        ),
      ),
    );
  }
}
