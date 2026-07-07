import 'package:flutter/material.dart';
import 'app_router.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void redirectToLogin() {
  appRouter.go('/login');
}

