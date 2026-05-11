import 'package:flutter/material.dart';

class DefaultCategory {
  const DefaultCategory({
    required this.name,
    required this.icon,
    required this.colorValue,
  });
  final String name;
  final IconData icon;
  final int colorValue;
}

const List<DefaultCategory> defaultCategories = <DefaultCategory>[
  DefaultCategory(name: 'Makan & Minum', icon: Icons.restaurant_outlined, colorValue: 0xFFC97B5B),
  DefaultCategory(name: 'Transport', icon: Icons.directions_car_outlined, colorValue: 0xFF5F7A61),
  DefaultCategory(name: 'Belanja Bulanan', icon: Icons.shopping_basket_outlined, colorValue: 0xFFD4A24C),
  DefaultCategory(name: 'Shopping', icon: Icons.shopping_bag_outlined, colorValue: 0xFFE8A584),
  DefaultCategory(name: 'Tagihan', icon: Icons.receipt_long_outlined, colorValue: 0xFF6B8AAB),
  DefaultCategory(name: 'Hiburan', icon: Icons.movie_outlined, colorValue: 0xFF9DBA9F),
  DefaultCategory(name: 'Kesehatan', icon: Icons.local_hospital_outlined, colorValue: 0xFFA8534A),
  DefaultCategory(name: 'Keluarga', icon: Icons.family_restroom_outlined, colorValue: 0xFFC97B5B),
  DefaultCategory(name: 'Lainnya', icon: Icons.category_outlined, colorValue: 0xFF7D7670),
];
