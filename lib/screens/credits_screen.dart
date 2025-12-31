import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../constants/colors.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('credits'.tr()),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              'project_team'.tr(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('member_of_project_team'.tr()),
            Text('member1'.tr()),
            Text('member2'.tr()),
            Text('member3'.tr()),
            const SizedBox(height: 20),
            Text(
              'contact'.tr(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('emails_and_phones'.tr()),

            const SizedBox(height: 8),
            Text('email1'.tr()),
            Text('phone1'.tr()),

            const SizedBox(height: 8),
            Text('email2'.tr()),
            Text('phone2'.tr()),
            
            const SizedBox(height: 8),
            Text('email3'.tr()),
            Text('phone3'.tr()),
          ],
        ),
      ),
    );
  }
}
