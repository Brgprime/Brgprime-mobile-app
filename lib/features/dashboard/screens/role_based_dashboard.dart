import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/constants/app_constants.dart';
import 'agent_dashboard.dart';
import 'dashboard_screen.dart';

class RoleBasedDashboard extends StatelessWidget {
  const RoleBasedDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userRole = userProvider.currentUserRole;
    final isLoading = userProvider.isLoading;

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (userRole == UserRole.agent) {
      return const AgentDashboard();
    } else if (userRole == UserRole.renter || userRole == UserRole.buyer) {
      return const DashboardScreen();
    } else {
      // Default fallback
      return const DashboardScreen();
    }
  }
}
