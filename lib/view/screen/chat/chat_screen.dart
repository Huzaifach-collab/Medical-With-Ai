// ignore_for_file: unused_field

import 'dart:developer';

import 'package:dr_ai/controller/chat/chat_cubit.dart';
import 'package:dr_ai/core/router/routes.dart';
import 'package:dr_ai/core/utils/constant/image.dart';
import 'package:dr_ai/core/utils/helper/custom_dialog.dart';
import 'package:dr_ai/core/utils/helper/extention.dart';
import 'package:dr_ai/core/utils/helper/scaffold_snakbar.dart';
import 'package:dr_ai/core/utils/theme/color.dart';
import 'package:dr_ai/data/source/local/chat_message_model.dart';
import 'package:dr_ai/view/widget/chat_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';

import '../../../controller/validation/formvalidation_cubit.dart';

class ChatScreen extends StatelessWidget {
  final bool embedded;
  final bool showAppBar;

  const ChatScreen({super.key, this.embedded = false, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final content = const _ChatContent();
    if (embedded) return content;
    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: const Text('Doctor AI Chat'),
              actions: const [_ChatMenuButton()],
            )
          : null,
      body: content,
    );
  }
}

class _ChatContent extends StatefulWidget {
  const _ChatContent();

  @override
  State<_ChatContent> createState() => _ChatContentState();
}

class _ChatContentState extends State<_ChatContent> {
  bool _isSenderLoading = false;
  bool _isReceiverLoading = false;
  bool _isChatDeletingLoading = false;
  bool _isButtonVisible = false;
  List<ChatMessageModel> _chatMessageModel = [];
  late TextEditingController _txtController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _getMessages();
    _txtController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      final isAtBottom = _scrollController.position.pixels <= 100;
      if (!isAtBottom) {
        if (!_isButtonVisible) {
          setState(() => _isButtonVisible = true);
        }
      } else if (_isButtonVisible) {
        setState(() => _isButtonVisible = false);
      }
    });
  }

  @override
  void dispose() {
    _txtController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_txtController.text.trim().isNotEmpty) {
      context.read<ChatCubit>().sendMessage(message: _txtController.text);
      _txtController.clear();
    }
  }

  void _getMessages() async {
    if (_chatMessageModel.isEmpty) {
      await context.read<ChatCubit>().initHive();
    }
  }

  void _navigateToVoiceScreen() {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, RouteManager.voice);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatCubit, ChatState>(
      listener: (context, state) {
        if (state is ChatSenderLoading) {
          setState(() {
            _isSenderLoading = true;
          });
        }
        if (state is ChatSendSuccess) {
          _isSenderLoading = false;
        }
        if (state is ChatReceiverLoading) {
          _isReceiverLoading = true;
        }
        if (state is ChatReceiveSuccess) {
          _isReceiverLoading = false;
          _chatMessageModel = state.response;
          _scrollToEnd();
        }
        if (state is ChatFailure) {
          _isSenderLoading = false;
          _isReceiverLoading = false;
          customSnackBar(context, state.message, ColorManager.error);
        }
        if (state is ChatDeletingLoading) {
          _isChatDeletingLoading = true;
        }
        if (state is ChatDeleteSuccess) {
          _isChatDeletingLoading = false;
          customSnackBar(context, 'Chat History Deleted Successfully.', ColorManager.green, 1);
        }
        if (state is ChatDeleteFailure) {
          _isChatDeletingLoading = false;
          customSnackBar(context, state.message ?? 'Failed to delete chat history.', ColorManager.error);
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: _chatMessageModel.isEmpty
                      ? _buildEmptyChatBackgroud(context)
                      : _isChatDeletingLoading
                          ? _buildLoadingIndicator()
                          : _buildMessages(),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14, left: 14, top: 5, bottom: 10),
                    child: _buildChatTextField(context),
                  ),
                ),
              ],
            ),
            if (_isButtonVisible)
              Positioned(
                right: 16,
                bottom: 80,
                child: FloatingActionButton.small(
                  splashColor: ColorManager.white.withOpacity(0.3),
                  elevation: 2,
                  onPressed: _scrollToEnd,
                  backgroundColor: ColorManager.green,
                  child: const Icon(
                    Icons.keyboard_double_arrow_down_rounded,
                    color: ColorManager.white,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return Align(
      alignment: Alignment.center,
      child: Container(
        alignment: Alignment.center,
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          color: ColorManager.green.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: SizedBox(
          width: 25.w,
          height: 25.w,
          child: const CircularProgressIndicator(
            strokeCap: StrokeCap.round,
            color: ColorManager.white,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChatBackgroud(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            ImageManager.chatIcon,
            width: 100.w,
            height: 100.h,
            color: ColorManager.green,
          ),
          Gap(16.h),
          Text('Start Chatting With Dr. AI', style: context.textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      itemCount: _chatMessageModel.length + (_isReceiverLoading ? 1 : 0),
      reverse: true,
      itemBuilder: (context, index) {
        if (_isReceiverLoading && index == 0) {
          return const ChatBubbleForLoading();
        }
        final chatIndex = _isReceiverLoading ? index - 1 : index;
        final chatMessage = _chatMessageModel[chatIndex];
        return chatMessage.isUser
            ? ChatBubbleForGuest(message: chatMessage.message)
            : ChatBubbleForDrAi(message: chatMessage.message, time: chatMessage.timeTamp);
      },
    );
  }

  Widget _buildChatTextField(BuildContext context) {
    final cubit = context.bloc<ValidationCubit>();
    return TextField(
      minLines: 1,
      maxLines: 4,
      onChanged: (text) {
        if (text.length == 1) {
          setState(() {});
          log('onChanged');
        }
      },
      style: context.textTheme.bodySmall?.copyWith(color: ColorManager.black),
      cursorColor: ColorManager.green,
      controller: _txtController,
      textDirection: cubit.getFieldDirection(_txtController.text),
      onSubmitted: (_) => _sendMessage(),
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        hintText: 'Write Your Message..',
        suffixIcon: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: _navigateToVoiceScreen,
              icon: SvgPicture.asset(ImageManager.recordIcon),
              tooltip: 'Voice chat',
            ),
            IconButton(
              onPressed: _isSenderLoading ? null : _sendMessage,
              icon: const Icon(
                Icons.send,
                color: ColorManager.green,
                size: 25,
              ),
            ),
          ],
        ),
        enabledBorder: context.inputDecoration.border,
        focusedBorder: context.inputDecoration.border,
      ),
    );
  }

  void _scrollToEnd() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 700),
        curve: Curves.fastOutSlowIn,
      );
    }
  }
}

class _ChatMenuButton extends StatelessWidget {
  const _ChatMenuButton();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      padding: EdgeInsets.zero,
      onSelected: (value) {
        if (value == 'delete') {
          context.read<ChatCubit>().deleteAllMessages();
        }
      },
      offset: const Offset(0, 40),
      color: ColorManager.white,
      itemBuilder: (BuildContext context) {
        return [
          PopupMenuItem<String>(
            height: 28.h,
            value: 'delete',
            child: Text(
              'Clear Chat History',
              style: context.textTheme.bodySmall?.copyWith(color: ColorManager.black),
            ),
          ),
        ];
      },
    );
  }
}
