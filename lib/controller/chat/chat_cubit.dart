import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import '../../core/utils/constant/ai_content.dart';
import '../../data/source/local/chat_message_model.dart';
import '../../data/source/remote/ai_webservices.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  Box<ChatMessageModel>? _messagesBox;

  ChatCubit() : super(ChatInitial());

  Future<void> openMessagesBox() async {
    try {
      _messagesBox = await Hive.openBox<ChatMessageModel>(
        'chat_history_${FirebaseAuth.instance.currentUser?.uid ?? 'guest'}',
      );
    } on HiveError catch (err) {
      log(err.message.toString());
    }
  }

  Future<void> initHive() async {
    try {
      await openMessagesBox();
      startListeningToMessages();
    } on HiveError catch (err) {
      log(err.message.toString());
    }
  }

  void startListeningToMessages() {
    try {
      final messages = _messagesBox?.values.toList().reversed.toList() ?? [];
      emit(ChatReceiveSuccess(response: messages));
      _messagesBox?.watch().listen((event) {
        final updatedMessages = _messagesBox?.values.toList().reversed.toList() ?? [];
        emit(ChatReceiveSuccess(response: updatedMessages));
      });
    } on HiveError catch (err) {
      log(err.message.toString());
    }
  }

  Future<void> sendMessage({required String message}) async {
    emit(ChatSenderLoading());
    try {
      final chatMessageModel = ChatMessageModel(
        isUser: true,
        message: message.trim(),
        timeTamp: dateTimeFormatter(),
      );
      await _messagesBox?.add(chatMessageModel);
      emit(ChatSendSuccess());
      await Future.delayed(const Duration(milliseconds: 250));
      emit(ChatReceiverLoading());

      final conversationMessages = _buildGroqMessages();
      final response = await GenerativeAiWebService.postData(messages: conversationMessages);
      await _messagesBox?.add(ChatMessageModel(
        isUser: false,
        message: response ?? 'No response received.',
        timeTamp: dateTimeFormatter(),
      ));
      emit(ChatSendSuccess());
    } on HiveError catch (err) {
      emit(ChatFailure(message: err.message.toString()));
    } catch (e) {
      emit(ChatFailure(message: e.toString()));
    }
  }

  Future<void> sendMessageAndWaitForResponse({required String message}) async {
    await sendMessage(message: message);
  }

  List<Map<String, String>> _buildGroqMessages() {
    final messages = <Map<String, String>>[];
    messages.add({
      'role': 'system',
      'content': AiConstantsContent.prompts().join('\n'),
    });

    for (final msg in _messagesBox?.values.toList() ?? <ChatMessageModel>[]) {
      messages.add({
        'role': msg.isUser ? 'user' : 'assistant',
        'content': msg.message,
      });
    }
    return messages;
  }

  Future<void> deleteAllMessages() async {
    emit(ChatDeletingLoading());
    try {
      await _messagesBox?.clear();
      emit(ChatDeleteSuccess());
    } on HiveError catch (err) {
      log(err.message.toString());
      emit(ChatDeleteFailure(message: 'Failed to delete chat history: $err'));
    }
  }

  String dateTimeFormatter() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd hh:mm a');
    return formatter.format(now);
  }
}
