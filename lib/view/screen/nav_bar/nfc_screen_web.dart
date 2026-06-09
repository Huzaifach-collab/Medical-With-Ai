import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/utils/theme/color.dart';

class NFCScreen extends StatelessWidget {
  final String? id;
  const NFCScreen({super.key, this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.nfc_rounded, size: 72.sp, color: ColorManager.green),
              Gap(16.h),
              Text(
                'NFC scanning is available on Android and iOS only.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Gap(10.h),
              Text(
                'The web version of Dr AI keeps the rest of the app working, but NFC-based medical record scanning is not supported by browsers.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
