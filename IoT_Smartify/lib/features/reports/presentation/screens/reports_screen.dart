import 'package:flutter/material.dart';
import '../widgets/report_bar_chart_item.dart';
import '../widgets/report_device_card.dart';
import '../widgets/report_summary_card.dart';
import 'device_report_detail_screen.dart';
import 'select_custom_date_screen.dart';
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String selectedRange = 'Last 6 Months';

  final List<ReportChartData> chartData = const [
    ReportChartData(label: 'Jul', value: 78, isSelected: false),
    ReportChartData(label: 'Aug', value: 72, isSelected: false),
    ReportChartData(label: 'Sept', value: 88, isSelected: false),
    ReportChartData(label: 'Oct', value: 66, isSelected: true),
    ReportChartData(label: 'Nov', value: 96, isSelected: false),
    ReportChartData(label: 'Dec', value: 70, isSelected: false),
  ];

  final List<ReportDeviceSummary> devices = const [
    ReportDeviceSummary(
      name: 'Smart Lamp',
      kwh: '184.69',
      cost: '\$27.70',
      countText: '12 devices',
      imagePath: 'assets/images/devices/smart_lamp.png',
    ),
    ReportDeviceSummary(
      name: 'Smart V1 CCTV',
      kwh: '125.73',
      cost: '\$18.86',
      countText: '3 devices',
      imagePath: 'assets/images/devices/cctv_v1.jpg',
    ),
    ReportDeviceSummary(
      name: 'Smart Camera',
      kwh: '106.45',
      cost: '\$15.97',
      countText: '4 devices',
      imagePath: 'assets/images/devices/webcam.jpg',
    ),
    ReportDeviceSummary(
      name: 'Smart Speaker',
      kwh: '98.24',
      cost: '\$14.74',
      countText: '2 devices',
      imagePath: 'assets/images/devices/speaker.jpg',
    ),
  ];

  void _openRangeMenu() async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
    Overlay.of(context).context.findRenderObject() as RenderBox;

    final result = await showMenu<String>(
      context: context,
      color: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      position: RelativeRect.fromRect(
        Rect.fromPoints(
          button.localToGlobal(const Offset(220, 180), ancestor: overlay),
          button.localToGlobal(const Offset(360, 220), ancestor: overlay),
        ),
        Offset.zero & overlay.size,
      ),
      items: const [
        PopupMenuItem(value: 'Today', child: Text('Today')),
        PopupMenuItem(value: 'This Week', child: Text('This Week')),
        PopupMenuItem(value: 'Last month', child: Text('Last month')),
        PopupMenuItem(value: 'Last 3 months', child: Text('Last 3 months')),
        PopupMenuItem(value: 'Last 6 Months', child: Text('Last 6 months')),
        PopupMenuItem(value: 'This year', child: Text('This year')),
        PopupMenuItem(value: 'Last year', child: Text('Last year')),
        PopupMenuItem(value: 'All time', child: Text('All time')),
        PopupMenuItem(value: 'Custom range..', child: Text('Custom range..')),
      ],
    );

    if (result == null) return;

    if (result == 'Custom range..') {
      final pickedDay = await Navigator.push(
        context,
        PageRouteBuilder(
          opaque: false,
          pageBuilder: (_, __, ___) => const SelectCustomDateScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      );

      if (pickedDay != null) {
        setState(() {
          selectedRange = 'Custom range';
        });
      }
      return;
    }

    setState(() {
      selectedRange = result;
    });
  }

  void _openDeviceDetail(BuildContext context, ReportDeviceSummary device) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceReportDetailScreen(
          title: device.name,
          imagePath: device.imagePath,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F5F7);
    const cardColor = Colors.white;
    const primaryBlue = Color(0xFF4964F2);
    const lightBlue = Color(0xFF8393F6);
    const orange = Color(0xFFFFA128);
    const textColor = Color(0xFF232323);
    const dividerColor = Color(0xFFE9E9ED);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Text(
                          'My Home',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: textColor,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.calendar_today_outlined),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: const [
                  Expanded(
                    child: ReportSummaryCard(
                      icon: Icons.bolt_rounded,
                      iconBg: orange,
                      title: 'This month',
                      value: '825.40',
                      unit: 'kWh',
                      amount: '\$123.81',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ReportSummaryCard(
                      icon: Icons.electrical_services_rounded,
                      iconBg: primaryBlue,
                      title: 'Previous month',
                      value: '958.75',
                      unit: 'kWh',
                      amount: '\$143.81',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Statistics',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: _openRangeMenu,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFDADAE0),
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  selectedRange,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: dividerColor, height: 1),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 190,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: chartData.map((item) {
                          return Expanded(
                            child: ReportBarChartItem(
                              label: item.label,
                              value: item.value,
                              isSelected: item.isSelected,
                              primaryBlue: primaryBlue,
                              lightBlue: lightBlue,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Devices',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: devices.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.14,
                ),
                itemBuilder: (context, index) {
                  final item = devices[index];
                  return ReportDeviceCard(
                    item: item,
                    onTap: () => _openDeviceDetail(context, item),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}