import 'package:material_ui/material_ui.dart';

enum AppTab {
  home('Home', Icons.home_outlined),
  report('Report', Icons.bar_chart_rounded),
  add('Add', Icons.add_box_outlined),
  divides('Divides', Icons.donut_large_rounded),
  settings('Settings', Icons.settings_outlined);

  const AppTab(this.label, this.icon);
  final String label;
  final IconData icon;
}
