import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/application_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/user_provider.dart';
import 'providers/cv_provider.dart';
import 'screens/home_screen.dart';
import 'screens/applications_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const JobTrackerApp());
}

class JobTrackerApp extends StatelessWidget {
  const JobTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // User provider for authentication
        ChangeNotifierProvider(create: (_) => UserProvider()),

        // Theme provider for dark mode
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        // Application provider for state management
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),

        // Notification provider for state management
        ChangeNotifierProvider(create: (_) => NotificationProvider()),

        // CV tracking provider for state management
        ChangeNotifierProvider(create: (_) => CVProvider()),
      ],
      child: Consumer2<ThemeProvider, UserProvider>(
        builder: (context, themeProvider, userProvider, _) {
          // Show loading screen while theme or user is loading
          if (themeProvider.isLoading || userProvider.isLoading) {
            return const MaterialApp(
              home: Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            );
          }

          return MaterialApp(
            title: 'Job Tracker',
            debugShowCheckedModeBanner: false,

            // Theme configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,

            // Show login screen if not logged in, otherwise show home screen
            home: userProvider.isLoggedIn ? const HomeScreen() : const LoginScreen(),

            // Routes
            routes: {
              '/home': (context) => const HomeScreen(),
              '/applications': (context) => const ApplicationsScreen(),
              '/notifications': (context) => const NotificationsScreen(),
              '/dashboard': (context) => const DashboardScreen(),
            },
          );
        },
      ),
    );
  }
}
