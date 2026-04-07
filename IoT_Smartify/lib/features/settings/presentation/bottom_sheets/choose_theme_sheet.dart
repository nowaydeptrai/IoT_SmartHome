import 'package:flutter/material.dart';

Future<String?> showChooseThemeSheet(
  BuildContext context, {
  required String currentTheme,
}) async {
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: false,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return _ChooseThemeSheetBody(currentTheme: currentTheme);
    },
  );
  return result;
}

class ChooseThemeSheet extends StatelessWidget {
  const ChooseThemeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _ChooseThemeSheetBody extends StatefulWidget {
  final String currentTheme;

  const _ChooseThemeSheetBody({required this.currentTheme});

  @override
  State<_ChooseThemeSheetBody> createState() => _ChooseThemeSheetBodyState();
}

class _ChooseThemeSheetBodyState extends State<_ChooseThemeSheetBody> {
  late String _selectedTheme;

  static const _themes = <String>[
    'System Default',
    'Light',
    'Dark',
  ];

  @override
  void initState() {
    super.initState();
    _selectedTheme = _themes.contains(widget.currentTheme) ? widget.currentTheme : 'System Default';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Choose Theme',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
          ),
          const SizedBox(height: 10),
          for (final theme in _themes)
            RadioListTile<String>(
              value: theme,
              groupValue: _selectedTheme,
              onChanged: (v) {
                if (v == null) return;
                setState(() => _selectedTheme = v);
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(
                theme,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
              ),
              activeColor: const Color(0xFF246BFD),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      side: const BorderSide(color: Colors.black12, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(_selectedTheme),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF246BFD),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    child: const Text('OK'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

