import 'package:flutter/material.dart';

class DefaultWallet {
  const DefaultWallet({
    required this.name,
    required this.type,
    required this.icon,
    required this.colorValue,
  });

  final String name;
  final String type;
  final IconData icon;
  final int colorValue;
}

const List<DefaultWallet> defaultIndonesiaWallets = <DefaultWallet>[
  DefaultWallet(name: 'Cash', type: 'cash', icon: Icons.payments_outlined, colorValue: 0xFF5F7A61),
  DefaultWallet(name: 'BCA', type: 'bank', icon: Icons.account_balance_outlined, colorValue: 0xFF003D7C),
  DefaultWallet(name: 'BRI', type: 'bank', icon: Icons.account_balance_outlined, colorValue: 0xFF002F70),
  DefaultWallet(name: 'Mandiri', type: 'bank', icon: Icons.account_balance_outlined, colorValue: 0xFF003D79),
  DefaultWallet(name: 'BNI', type: 'bank', icon: Icons.account_balance_outlined, colorValue: 0xFFEF7C00),
  DefaultWallet(name: 'GoPay', type: 'ewallet', icon: Icons.wallet_outlined, colorValue: 0xFF00A3D9),
  DefaultWallet(name: 'OVO', type: 'ewallet', icon: Icons.wallet_outlined, colorValue: 0xFF4C2A86),
  DefaultWallet(name: 'DANA', type: 'ewallet', icon: Icons.wallet_outlined, colorValue: 0xFF118EEA),
  DefaultWallet(name: 'ShopeePay', type: 'ewallet', icon: Icons.wallet_outlined, colorValue: 0xFFEE4D2D),
  DefaultWallet(name: 'Kartu Kredit', type: 'credit_card', icon: Icons.credit_card_outlined, colorValue: 0xFF3A3833),
];
