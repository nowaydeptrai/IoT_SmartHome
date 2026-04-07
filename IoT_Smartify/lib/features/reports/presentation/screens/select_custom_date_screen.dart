import 'package:flutter/material.dart';

class SelectCustomDateScreen extends StatelessWidget {
  const SelectCustomDateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgOverlay = Color(0xFF6F7785);
    const textColor = Color(0xFF232323);
    const subTextColor = Color(0xFFB9B9BF);
    const dividerColor = Color(0xFFE9E9ED);

    final days = [
      ['27', true],
      ['28', true],
      ['29', true],
      ['30', true],
      ['1', false],
      ['2', false],
      ['3', false],
      ['4', false],
      ['5', false],
      ['6', false],
      ['7', false],
      ['8', false],
      ['9', false],
      ['10', false],
      ['11', false],
      ['12', false],
      ['13', false],
      ['14', false],
      ['15', false],
      ['16', false],
      ['17', false],
      ['18', false],
      ['19', false],
      ['20', false],
      ['21', false],
      ['22', false],
      ['23', false],
      ['24', false],
      ['25', false],
      ['26', false],
      ['27', false],
      ['28', false],
      ['29', false],
      ['30', false],
      ['31', false],
    ];

    return Scaffold(
      backgroundColor: bgOverlay.withOpacity(0.72),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 56),
            const Text(
              'Select Custom Date',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.chevron_left_rounded),
                          splashRadius: 20,
                        ),
                        const Expanded(
                          child: Text(
                            'December 2024',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.chevron_right_rounded),
                          splashRadius: 20,
                        ),
                      ],
                    ),
                    const Divider(color: dividerColor, height: 16),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _WeekDayLabel('Mo'),
                        _WeekDayLabel('Tu'),
                        _WeekDayLabel('We'),
                        _WeekDayLabel('Th'),
                        _WeekDayLabel('Fr'),
                        _WeekDayLabel('Sa'),
                        _WeekDayLabel('Su'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: days.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (context, index) {
                        final day = days[index][0] as String;
                        final isMuted = days[index][1] as bool;

                        return InkWell(
                          onTap: () => Navigator.pop(context, day),
                          borderRadius: BorderRadius.circular(10),
                          child: Center(
                            child: Text(
                              day,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: isMuted ? subTextColor : textColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDayLabel extends StatelessWidget {
  final String text;

  const _WeekDayLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Color(0xFF232323),
      ),
    );
  }
}