import 'package:dr_ai/core/router/routes.dart';
import 'package:dr_ai/core/utils/constant/image.dart';
import 'package:dr_ai/core/utils/helper/extention.dart';
import 'package:dr_ai/core/utils/theme/color.dart';
import 'package:dr_ai/view/screen/medicine/medicine_reminder_screen.dart';
import 'package:dr_ai/view/widget/custom_button.dart';
import 'package:dr_ai/view/widget/medical_tip_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../controller/medical_tips/medical_tips_cubit.dart';
import '../../widget/contact_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            children: [
              Gap(32.h),
              _buildAssistantCard(context),
              Gap(32.h),
              BlocProvider(
                create: (context) => MedicalTipsCubit(),
                child: const MedicalTipCard(),
              ),
              Gap(32.h),
              _buidContactsCard(),
              Gap(32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssistantCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: ColorManager.grey.withOpacity(0.3), width: 0.5),
      ),
      color: ColorManager.white.withOpacity(0.9),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr AI Assistant',
                    style: context.textTheme.displayLarge
                        ?.copyWith(fontSize: 16.sp),
                  ),
                  Gap(12.h),
                  Text(
                    'Chat with the Groq-powered medical assistant or upload a PDF report for analysis from one combined screen.',
                    style: context.textTheme.bodySmall,
                  ),
                  Gap(18.h),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      CustomButton(
                        size: Size(context.width * 0.34, 47),
                        title: 'Open Chatbot',
                        onPressed: () =>
                            Navigator.pushNamed(context, RouteManager.chat),
                      ),
                    ],
                  ),
                  Gap(12.h),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MedicineReminderScreen()),
                      );
                    },
                    child: const Text('Medicine Reminder'),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Image.asset(ImageManager.robotIcon),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buidContactsCard() {
    return const Row(
      children: [
        ContactCard(
          image: ImageManager.ambulanceIcon,
          title: 'Ambulance',
          number: '1122',
          color: ColorManager.green,
        ),
        ContactCard(
          image: ImageManager.policeIcon,
          title: 'Emergency',
          number: '15',
          color: ColorManager.darkBlue,
        ),
        ContactCard(
          image: ImageManager.firefightingIcon,
          title: 'Firefighting',
          number: '180',
          color: ColorManager.orange,
        ),
      ],
    );
  }
}
