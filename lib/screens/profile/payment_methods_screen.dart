import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';
import '../../utils/app_strings.dart';
import '../../widgets/app_background.dart';
import '../../widgets/option_tile.dart';
import '../../widgets/screen_header.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final current = settings.defaultPayment;

    void choose(String method) {
      settings.setDefaultPayment(method);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Default payment method saved'))),
      );
    }

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(title: tr('Payment methods')),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
              child: Column(
                children: [
                  OptionTile(
                    title: tr('Credit card'),
                    icon: Icons.credit_card,
                    selected: current == 'card',
                    onTap: () => choose('card'),
                  ),
                  OptionTile(
                    title: tr('Apple Pay'),
                    icon: Icons.apple,
                    selected: current == 'apple',
                    onTap: () => choose('apple'),
                  ),
                  OptionTile(
                    title: tr('Cash payment at the clinic'),
                    icon: Icons.payments_outlined,
                    selected: current == 'cash',
                    onTap: () => choose('cash'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
