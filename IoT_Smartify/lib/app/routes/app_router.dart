import 'package:flutter/material.dart';
import 'route_names.dart';

import '../presentation/screens/main_shell_screen.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/walkthrough_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/sign_up_loading_screen.dart';
import '../../features/auth/presentation/screens/sign_up_country_screen.dart';
import '../../features/auth/presentation/screens/sign_up_home_name_screen.dart';
import '../../features/auth/presentation/screens/sign_up_rooms_screen.dart';
import '../../features/auth/presentation/screens/sign_up_location_permission_screen.dart';
import '../../features/auth/presentation/screens/sign_up_location_screen.dart';
import '../../features/auth/presentation/screens/sign_up_success_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_in_loading_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_success_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/devices/presentation/screens/devices_screen.dart';
import '../../features/devices/presentation/screens/add_device_screen.dart';
import '../../features/devices/presentation/screens/provision_qr_screen.dart';
import '../../features/devices/presentation/screens/wifi_setup_screen.dart';
import '../../features/devices/presentation/screens/provisioning_progress_screen.dart';
import '../../features/devices/presentation/screens/manual_add_device_screen.dart';
import '../../features/devices/presentation/screens/device_connect_screen.dart';
import '../../features/devices/presentation/screens/device_pairing_progress_screen.dart';
import '../../features/devices/presentation/screens/device_connected_screen.dart';
import '../../features/devices/presentation/screens/device_scan_qr_screen.dart';

import '../../features/scenes/presentation/screens/scenes_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/home/presentation/screens/category_detail_screen.dart';
import '../../features/home/presentation/screens/home_selector_screen.dart';
import '../../features/devices/presentation/screens/smart_lamp_control_screen.dart';
import '../../features/devices/presentation/screens/cctv_control_screen.dart';
import '../../features/devices/presentation/screens/speaker_control_screen.dart';
import '../../features/devices/presentation/screens/ac_control_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';

import '../../features/devices/presentation/screens/device_enter_setup_code_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.mainShell:
        return MaterialPageRoute(
          builder: (_) => const MainShellScreen(),
          settings: settings,
        );

      case RouteNames.auth:
        return MaterialPageRoute(
          builder: (_) => const AuthScreen(),
          settings: settings,
        );

      case RouteNames.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case RouteNames.walkthrough:
        return MaterialPageRoute(
          builder: (_) => const WalkthroughScreen(),
          settings: settings,
        );

      case RouteNames.welcome:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
          settings: settings,
        );

      case RouteNames.signUp:
        return MaterialPageRoute(
          builder: (_) => const SignUpScreen(),
          settings: settings,
        );

      case RouteNames.signUpLoading:
        return MaterialPageRoute(
          builder: (_) => const SignUpLoadingScreen(),
          settings: settings,
        );

      case RouteNames.signUpCountry:
        return MaterialPageRoute(
          builder: (_) => const SignUpCountryScreen(),
          settings: settings,
        );

      case RouteNames.signUpHomeName:
        return MaterialPageRoute(
          builder: (_) => const SignUpHomeNameScreen(),
          settings: settings,
        );

      case RouteNames.signUpRooms:
        return MaterialPageRoute(
          builder: (_) => const SignUpRoomsScreen(),
          settings: settings,
        );

      case RouteNames.signUpLocationPermission:
        return MaterialPageRoute(
          builder: (_) => const SignUpLocationPermissionScreen(),
          settings: settings,
        );

      case RouteNames.signUpLocation:
        return MaterialPageRoute(
          builder: (_) => const SignUpLocationScreen(),
          settings: settings,
        );

      case RouteNames.signUpSuccess:
        return MaterialPageRoute(
          builder: (_) => const SignUpSuccessScreen(),
          settings: settings,
        );

      case RouteNames.signIn:
        return MaterialPageRoute(
          builder: (_) => const SignInScreen(),
          settings: settings,
        );

      case RouteNames.signInLoading:
        return MaterialPageRoute(
          builder: (_) => const SignInLoadingScreen(),
          settings: settings,
        );

      case RouteNames.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );

      case RouteNames.otpVerification:
        return MaterialPageRoute(
          builder: (_) => const OtpVerificationScreen(),
          settings: settings,
        );

      case RouteNames.resetPassword:
        return MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
          settings: settings,
        );

      case RouteNames.resetPasswordSuccess:
        return MaterialPageRoute(
          builder: (_) => const ResetPasswordSuccessScreen(),
          settings: settings,
        );

      case RouteNames.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      case RouteNames.devices:
        return MaterialPageRoute(
          builder: (_) => const DevicesScreen(),
          settings: settings,
        );

      case RouteNames.addDevice:
        return MaterialPageRoute(
          builder: (_) => const AddDeviceScreen(),
          settings: settings,
        );

      case RouteNames.provisionQr:
        return MaterialPageRoute(
          builder: (_) => const ProvisionQrScreen(),
          settings: settings,
        );
 
      case RouteNames.wifiSetup:
        return MaterialPageRoute(
          builder: (_) => const WifiSetupScreen(),
          settings: settings,
        );
 
      case RouteNames.provisioningProgress:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ProvisioningProgressScreen(
            ssid: args['ssid'],
            password: args['password'],
          ),
          settings: settings,
        );

      case RouteNames.manualAddDevice:
        return MaterialPageRoute(
          builder: (_) => const ManualAddDeviceScreen(),
          settings: settings,
        );

      case RouteNames.deviceConnect:
        return MaterialPageRoute(
          builder: (_) => const DeviceConnectScreen(),
          settings: settings,
        );

      case RouteNames.devicePairingProgress:
        return MaterialPageRoute(
          builder: (_) => const DevicePairingProgressScreen(),
          settings: settings,
        );

      case RouteNames.deviceConnected:
        return MaterialPageRoute(
          builder: (_) => const DeviceConnectedScreen(),
          settings: settings,
        );

      case RouteNames.deviceScanQr:
        return MaterialPageRoute(
          builder: (_) => const DeviceScanQrScreen(),
          settings: settings,
        );

      case RouteNames.scenes:
        return MaterialPageRoute(
          builder: (_) => const ScenesScreen(),
          settings: settings,
        );

      case RouteNames.reports:
        return MaterialPageRoute(
          builder: (_) => const ReportsScreen(),
          settings: settings,
        );

      case RouteNames.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );

      case RouteNames.category:
        return MaterialPageRoute(
          builder: (_) => const CategoryDetailScreen(),
          settings: settings,
        );

      case RouteNames.deviceControlLamp:
        return MaterialPageRoute(
          builder: (_) => const SmartLampControlScreen(),
          settings: settings,
        );

      case RouteNames.deviceControlCctv:
        return MaterialPageRoute(
          builder: (_) => const CctvControlScreen(),
          settings: settings,
        );

      case RouteNames.deviceControlSpeaker:
        return MaterialPageRoute(
          builder: (_) => const SpeakerControlScreen(),
          settings: settings,
        );

      case RouteNames.deviceControlAc:
        return MaterialPageRoute(
          builder: (_) => const AcControlScreen(),
          settings: settings,
        );

      case RouteNames.homeSelector:
        return MaterialPageRoute(
          builder: (_) => const HomeSelectorScreen(),
          settings: settings,
        );

      case RouteNames.notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      case RouteNames.chat:
        return MaterialPageRoute(
          builder: (_) => const ChatScreen(),
          settings: settings,
        );
      case RouteNames.deviceEnterSetupCode:
        return MaterialPageRoute(
          builder: (_) => const DeviceEnterSetupCodeScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Page not found')),
          ),
        );
    }
  }
}