import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final service = SupabaseService();
  await service.initialize();
  runApp(AdminApp(service: service));
}
