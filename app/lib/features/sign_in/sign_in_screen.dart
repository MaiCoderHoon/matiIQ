import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/profile.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/motion/entrance.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

/// Phone sign in with a one-time code. Demo mode sends nothing and accepts
/// [demoSignInCode]; the farmer can also go on as a guest.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  /// After sign in: back where the farmer came from (Settings), or on to the
  /// profile during first run.
  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  void _sendCode(AppLocalizations l10n) {
    if (_phone.text.length != 10) {
      setState(() => _error = l10n.signInPhoneError);
      return;
    }
    setState(() {
      _codeSent = true;
      _error = null;
    });
  }

  void _verify(AppLocalizations l10n) {
    if (_code.text != demoSignInCode) {
      setState(() => _error = l10n.signInCodeError);
      return;
    }
    ref.read(signedInPhoneProvider.notifier).state = _phone.text;
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const BrandAppBar(showBell: false),
      body: BandedList(
        band: TitleBand(
          title: l10n.signInTitle,
          subtitle: l10n.signInSubtitle,
          art: BandArt.village,
        ),
        children: [
          if (!_codeSent)
            Entrance(
              key: const ValueKey('phone-step'),
              offset: const Offset(-60, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('sign-in-phone'),
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.signInPhoneLabel,
                      prefixText: '+91 ',
                      errorText: _error,
                    ),
                    onSubmitted: (_) => _sendCode(l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => _sendCode(l10n),
                    child: Text(l10n.signInSendCode),
                  ),
                ],
              ),
            )
          else
            Entrance(
              key: const ValueKey('code-step'),
              offset: const Offset(60, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.signInCodeSent(_phone.text), style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.sageSoft,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.signInDemoHint,
                            style: text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    key: const Key('sign-in-code'),
                    controller: _code,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.signInCodeLabel,
                      errorText: _error,
                    ),
                    onSubmitted: (_) => _verify(l10n),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => _verify(l10n),
                    child: Text(l10n.signInVerify),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(
                        AppSizes.primaryControl,
                      ),
                    ),
                    onPressed: () => setState(() {
                      _codeSent = false;
                      _code.clear();
                      _error = null;
                    }),
                    child: Text(l10n.signInChangeNumber),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            key: const Key('sign-in-guest'),
            onPressed: _leave,
            child: Text(l10n.signInGuest),
          ),
        ],
      ),
    );
  }
}
