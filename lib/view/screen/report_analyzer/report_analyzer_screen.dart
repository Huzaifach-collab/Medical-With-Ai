import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/utils/helper/extention.dart';
import '../../../core/utils/theme/color.dart';
import '../../../data/source/remote/medical_report_analyzer_service.dart';
import '../../widget/custom_button.dart';

class ReportAnalyzerScreen extends StatelessWidget {
  final bool embedded;
  final bool showAppBar;

  const ReportAnalyzerScreen({super.key, this.embedded = false, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final content = const _ReportAnalyzerContent();
    if (embedded) return content;
    return Scaffold(
      appBar: showAppBar ? AppBar(title: const Text('Medical Report Analyzer')) : null,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: content,
    );
  }
}

class _ReportAnalyzerContent extends StatefulWidget {
  const _ReportAnalyzerContent();

  @override
  State<_ReportAnalyzerContent> createState() => _ReportAnalyzerContentState();
}

class _ReportAnalyzerContentState extends State<_ReportAnalyzerContent> {
  Uint8List? _pdfBytes;
  String? _fileName;
  String? _analysis;
  String? _error;
  bool _isPicking = false;
  bool _isAnalyzing = false;

  Future<void> _pickPdf() async {
    try {
      setState(() {
        _isPicking = true;
        _error = null;
      });

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        withData: true,
        allowMultiple: false,
      );

      if (!mounted) return;

      if (result == null || result.files.isEmpty) {
        setState(() => _isPicking = false);
        return;
      }

      final file = result.files.single;
      if (file.bytes == null || file.bytes!.isEmpty) {
        setState(() {
          _isPicking = false;
          _error = 'Unable to read the selected PDF. Please choose another file.';
        });
        return;
      }

      setState(() {
        _pdfBytes = file.bytes;
        _fileName = file.name;
        _analysis = null;
        _error = null;
        _isPicking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPicking = false;
        _error = 'PDF selection failed. Please try again.';
      });
    }
  }

  Future<void> _analyzePdf() async {
    if (_pdfBytes == null || _fileName == null) {
      setState(() => _error = 'Please upload a PDF medical report first.');
      return;
    }

    try {
      setState(() {
        _isAnalyzing = true;
        _analysis = null;
        _error = null;
      });

      final result = await MedicalReportAnalyzerService.analyzePdf(
        pdfBytes: _pdfBytes!,
        fileName: _fileName!,
      );

      if (!mounted) return;
      setState(() {
        _analysis = result;
        _isAnalyzing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildIntroCard(context),
              Gap(18.h),
              _buildUploadCard(context),
              if (_error != null) ...[
                Gap(18.h),
                _buildErrorCard(),
              ],
              if (_analysis != null) ...[
                Gap(18.h),
                _buildResultCard(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntroCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ColorManager.grey.withOpacity(0.25), width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upload your lab or medical report PDF and let Dr AI explain it in simple language.',
              style: context.textTheme.displayLarge?.copyWith(fontSize: 17.sp),
            ),
            Gap(10.h),
            Text(
              'This feature runs on Flutter Web. It reads text from your PDF and sends the extracted report content to Groq for explanation.',
              style: context.textTheme.bodySmall,
            ),
            Gap(8.h),
            Text(
              'Important: This is only an educational explanation, not a final diagnosis or a replacement for a qualified doctor.',
              style: context.textTheme.bodySmall?.copyWith(
                color: ColorManager.darkBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ColorManager.grey.withOpacity(0.25), width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                CustomButton(
                  size: const Size(170, 46),
                  title: _isPicking ? 'Selecting...' : 'Upload PDF',
                  isDisabled: _isPicking || _isAnalyzing,
                  onPressed: _pickPdf,
                ),
                CustomButton(
                  size: const Size(170, 46),
                  title: _isAnalyzing ? 'Analyzing...' : 'Analyze Report',
                  isDisabled: _isAnalyzing || _pdfBytes == null || _isPicking,
                  onPressed: _analyzePdf,
                  backgroundColor: ColorManager.darkBlue,
                ),
              ],
            ),
            Gap(16.h),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ColorManager.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ColorManager.grey.withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.picture_as_pdf_rounded,
                    color: _fileName == null ? ColorManager.grey : ColorManager.green,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _fileName == null ? 'No PDF selected yet.' : 'Selected file: $_fileName',
                      style: context.textTheme.bodySmall?.copyWith(color: ColorManager.black),
                    ),
                  ),
                ],
              ),
            ),
            if (_isAnalyzing) ...[
              Gap(18.h),
              const Center(child: CircularProgressIndicator(color: ColorManager.green)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffFFF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorManager.error.withOpacity(0.4)),
      ),
      child: Text(
        _error ?? '',
        style: const TextStyle(color: ColorManager.error, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ColorManager.grey.withOpacity(0.25), width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI Report Analysis',
              style: context.textTheme.displayLarge?.copyWith(fontSize: 17.sp),
            ),
            Gap(12.h),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.theme.cardColor.withOpacity(0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ColorManager.grey.withOpacity(0.25)),
              ),
              child: SelectableText(
                _analysis ?? '',
                style: context.textTheme.bodySmall?.copyWith(height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
