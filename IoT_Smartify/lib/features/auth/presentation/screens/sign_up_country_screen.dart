import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../models/auth_demo_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_progress_header.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_style.dart';

class SignUpCountryScreen extends StatefulWidget {
  const SignUpCountryScreen({super.key});

  @override
  State<SignUpCountryScreen> createState() => _SignUpCountryScreenState();
}

class _SignUpCountryScreenState extends State<SignUpCountryScreen> {
  final _search = TextEditingController();
  String? _selected;

  static const List<_CountryItem> _allCountries = [
    _CountryItem('United Arab Emirates', 'assets/images/flags/ae.png'),
    _CountryItem('China', 'assets/images/flags/cn.png'),
    _CountryItem('Spain', 'assets/images/flags/es.jpg'),
    _CountryItem('France', 'assets/images/flags/fr.png'),
    _CountryItem('India', 'assets/images/flags/in.png'),
    _CountryItem('Japan', 'assets/images/flags/jp.png'),
    _CountryItem('Russia', 'assets/images/flags/ru.png'),
    _CountryItem('United Kingdom', 'assets/images/flags/uk.png'),
    _CountryItem('United States of America', 'assets/images/flags/us.jpg'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_CountryItem> _filteredCountries(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return _allCountries;
    if (query.contains('united')) {
      return _allCountries
          .where((c) =>
              c.name == 'United Arab Emirates' ||
              c.name == 'United Kingdom' ||
              c.name == 'United States of America')
          .toList(growable: false);
    }
    return _allCountries
        .where((c) => c.name.toLowerCase().contains(query))
        .toList(growable: false);
  }

  void _goNext({required bool skipped}) {
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    final next = skipped ? incoming : incoming.copyWith(selectedCountry: _selected);
    Navigator.of(context).pushReplacementNamed(RouteNames.signUpHomeName, arguments: next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);
    final items = _filteredCountries(_search.text);

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthProgressHeader(currentStep: 1, totalSteps: 4),
              const SizedBox(height: 18),
              RichText(
                text: TextSpan(
                  style: AuthStyle.title(context),
                  children: [
                    const TextSpan(text: 'Select '),
                    TextSpan(
                      text: 'Country',
                      style: AuthStyle.title(context).copyWith(color: primary),
                    ),
                    const TextSpan(text: ' of Origin'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose your country to personalize your experience.',
                style: AuthStyle.subtitle(context),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _search,
                label: 'Search',
                hintText: 'Type “United”',
                prefix: const Icon(Icons.search_rounded),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final selected = item.name == _selected;
                    return InkWell(
                      onTap: () => setState(() => _selected = item.name),
                      borderRadius: BorderRadius.circular(18),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: selected
                              ? primary.withValues(alpha: 0.10)
                              : AuthStyle.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? primary.withValues(alpha: 0.55)
                                : AuthStyle.subtleBorder,
                          ),
                        ),
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          leading: _FlagCircle(assetPath: item.assetPath),
                          title: Text(
                            item.name,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AuthStyle.darkText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: selected
                              ? Icon(Icons.check_circle, color: primary)
                              : Icon(
                                  Icons.chevron_right_rounded,
                                  color: AuthStyle.mutedText.withValues(alpha: 0.9),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AuthSecondaryButton(
                      label: 'Skip',
                      onPressed: () => _goNext(skipped: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AuthPrimaryButton(
                      label: 'Continue',
                      onPressed: _selected == null ? null : () => _goNext(skipped: false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryItem {
  final String name;
  final String assetPath;
  const _CountryItem(this.name, this.assetPath);
}

class _FlagCircle extends StatelessWidget {
  final String assetPath;
  const _FlagCircle({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        assetPath,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        // These assets exist in-repo; keep a safe fallback to avoid runtime crash
        // if an asset is misconfigured.
        errorBuilder: (context, error, stackTrace) =>
            const SizedBox(width: 36, height: 36),
      ),
    );
  }
}

