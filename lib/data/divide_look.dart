import 'package:material_ui/material_ui.dart';

/// Icons a divide can have. The names are saved, so never rename or remove
/// one; adding more is fine.
enum DivideIcon {
  wallet('Wallet', Icons.account_balance_wallet_outlined),
  bus('Bus', Icons.directions_bus_outlined),
  train('Train', Icons.train_outlined),
  car('Car', Icons.directions_car_outlined),
  bike('Motorbike', Icons.two_wheeler_rounded),
  fuel('Fuel', Icons.local_gas_station_outlined),
  food('Food', Icons.restaurant_rounded),
  groceries('Groceries', Icons.shopping_cart_outlined),
  coffee('Coffee', Icons.local_cafe_outlined),
  home('House', Icons.home_outlined),
  bills('Bills', Icons.receipt_long_outlined),
  electricity('Electricity', Icons.bolt_rounded),
  water('Water', Icons.water_drop_outlined),
  phone('Phone', Icons.smartphone_rounded),
  internet('Internet', Icons.wifi_rounded),
  savings('Savings', Icons.savings_outlined),
  bank('Bank', Icons.account_balance_outlined),
  health('Health', Icons.medical_services_outlined),
  fitness('Fitness', Icons.fitness_center_rounded),
  education('Education', Icons.school_outlined),
  family('Family', Icons.family_restroom_rounded),
  pets('Pets', Icons.pets_rounded),
  clothes('Clothes', Icons.checkroom_rounded),
  shopping('Shopping', Icons.shopping_bag_outlined),
  gift('Gift', Icons.card_giftcard_rounded),
  giving('Giving', Icons.favorite_outline_rounded),
  travel('Travel', Icons.flight_rounded),
  movies('Movies', Icons.movie_outlined),
  games('Games', Icons.sports_esports_outlined),
  work('Work', Icons.work_outline_rounded);

  const DivideIcon(this.label, this.data);
  final String label;
  final IconData data;
}

/// Colours a divide can have, dark enough for a white icon. The names are
/// saved, so never rename or remove one.
enum DivideColour {
  orange('Orange', Color(0xFFF0622A)),
  blue('Blue', Color(0xFF2F74E0)),
  green('Green', Color(0xFF2B8F56)),
  purple('Purple', Color(0xFF8250DF)),
  teal('Teal', Color(0xFF14878F)),
  pink('Pink', Color(0xFFD6418A)),
  gold('Gold', Color(0xFFB07A0C)),
  red('Red', Color(0xFFCB3A3A)),
  brown('Brown', Color(0xFF8A5A44)),
  grey('Grey', Color(0xFF66707C));

  const DivideColour(this.label, this.color);
  final String label;
  final Color color;
}
