import 'package:contacts/core/utils/app_assets.dart';
import 'package:contacts/core/utils/app_color.dart';
import 'package:flutter/material.dart';

class EmptyContactsWidget extends StatelessWidget {
  const EmptyContactsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            AppAssets.emptyContacts,
            width: 240,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          const Text(
            'There is No Contacts Added Here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.gold,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
