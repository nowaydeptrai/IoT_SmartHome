import 'package:flutter/material.dart';
import '../../../../core/state/session_manager.dart';
import '../../data/user_api_service.dart';
import '../../data/models/user_profile_model.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _birthdateController;

  String _gender = 'Male';
  bool _isLoading = true;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController(text: '+1 111 467 378 399');
    _birthdateController = TextEditingController(text: '12/25/1995');
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final userId = SessionManager.currentUserId;
    if (userId != null) {
      final profile = await UserApiService.getCurrentUser(userId);
      if (profile != null && mounted) {
        setState(() {
          _nameController.text = profile.fullName;
          _emailController.text = profile.email;
          _avatarUrl = profile.avatarUrl;
          _isLoading = false;
        });
        return;
      }
    }
    if (mounted) {
      setState(() {
        _nameController.text = 'Andrew Ainsley';
        _emailController.text = 'andrew.ainsley@yourdomain.com';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthdateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fieldTextStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF111827),
        );

    Widget fieldLabel(String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
        ),
      );
    }

    BoxDecoration fieldDecoration() {
      return BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        toolbarHeight: 52,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        centerTitle: true,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: SafeArea(
        child: _isLoading 
            ? const Center(child: CircularProgressIndicator()) 
            : ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const SizedBox(height: 8),
            // Avatar
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                        ? NetworkImage(_avatarUrl!) as ImageProvider
                        : const AssetImage('assets/images/avatars/andrew.jpg'),
                    backgroundColor: const Color(0xFFE5E7EB),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFF246BFD),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.edit, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Full Name
            fieldLabel('Full Name'),
            Container(
              decoration: fieldDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _nameController,
                style: fieldTextStyle,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: 20),

            // Email
            fieldLabel('Email'),
            Container(
              decoration: fieldDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  prefixIcon: const Icon(Icons.mail_outline_rounded, size: 18, color: Color(0xFF6B7280)),
                  prefixIconConstraints: const BoxConstraints(minWidth: 38),
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: 20),

            // Phone Number
            fieldLabel('Phone Number'),
            Container(
              decoration: fieldDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Image.asset(
                      'assets/images/flags/us.jpg',
                      width: 22,
                      height: 16,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF6B7280)),
                  const SizedBox(width: 8),
                  const SizedBox(
                    height: 18,
                    child: VerticalDivider(width: 1, thickness: 1, color: Color(0xFFD1D5DB)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: fieldTextStyle,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Gender
            fieldLabel('Gender'),
            Container(
              decoration: fieldDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _gender,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Color(0xFF6B7280)),
                  style: fieldTextStyle,
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _gender = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Birthdate
            fieldLabel('Birthdate'),
            Container(
              decoration: fieldDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _birthdateController,
                readOnly: true,
                style: fieldTextStyle,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  suffixIcon: const Icon(Icons.calendar_month_outlined, size: 18, color: Color(0xFF6B7280)),
                  suffixIconConstraints: const BoxConstraints(minWidth: 38),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
