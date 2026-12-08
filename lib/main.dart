import 'package:material_ui/material_ui.dart';
import 'package:store/app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ljaxvekurhefhyrajmdq.supabase.co',
    // ignore: deprecated_member_use
    anonKey: 'sb_publishable_nXmSZa3MIcFImi2HgEMdYw_yo_e91gA',
  );
  runApp(const Store());
}