import 'package:flutter/material.dart';

class AppLanguageScreen extends StatelessWidget {
  final String currentLanguage;

  const AppLanguageScreen({
    super.key,
    required this.currentLanguage,
  });

  @override
  Widget build(BuildContext context) {
    const languages = <String>[
      'English (US)',
      'English (UK)',
      'Mandarin',
      'Spanish',
      'Hindi',
      'French',
      'Arabic',
      'Russian',
      'Japanese',
    ];

    const flagAssets = <String, String>{
      'English (US)': 'assets/images/flags/us.jpg',
      'English (UK)': 'assets/images/flags/uk.png',
      'Mandarin': 'assets/images/flags/cn.png',
      'Spanish': 'assets/images/flags/es.jpg',
      'Hindi': 'assets/images/flags/in.png',
      'French': 'assets/images/flags/fr.png',
      'Arabic': 'assets/images/flags/ae.png',
      'Russian': 'assets/images/flags/ru.png',
      'Japanese': 'assets/images/flags/jp.png',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        centerTitle: true,
        title: const Text(
          'App Language',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          itemCount: languages.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final language = languages[i];
            final selected = language == currentLanguage;
            final flagPath = flagAssets[language];
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).pop(language),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      if (flagPath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Image.asset(
                            flagPath,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(0xFFE5E7EB),
                          child: Icon(
                            Icons.flag_outlined,
                            size: 14,
                            color: Colors.black45,
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          language,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF246BFD),
                          size: 20,
                        )
                      else
                        const SizedBox(width: 20, height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

