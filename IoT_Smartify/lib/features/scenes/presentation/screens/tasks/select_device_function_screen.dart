import 'package:flutter/material.dart';

import '../../../data/models/device_asset_item.dart';

class SelectDeviceFunctionScreen extends StatefulWidget {
  final DeviceAssetItem device;

  const SelectDeviceFunctionScreen({
    super.key,
    required this.device,
  });

  @override
  State<SelectDeviceFunctionScreen> createState() =>
      _SelectDeviceFunctionScreenState();
}

class _SelectDeviceFunctionScreenState
    extends State<SelectDeviceFunctionScreen> {
  late String _selectedFunction;

  @override
  void initState() {
    super.initState();
    _selectedFunction = widget.device.functions.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Select Function'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _handleOk,
            child: const Text('OK'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.02),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      widget.device.imagePath,
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          widget.device.fallbackIcon,
                          size: 72,
                          color: Colors.black54,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.device.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.device.room,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 22),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Function',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...widget.device.functions.map(
                      (function) => RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: function,
                    groupValue: _selectedFunction,
                    title: Text(function),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedFunction = value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleOk() {
    Navigator.pop(
      context,
      {
        'deviceName': widget.device.name,
        'room': widget.device.room,
        'function': _selectedFunction,
        'imagePath': widget.device.imagePath,
      },
    );
  }
}