import 'package:flutter/material.dart';
import 'package:ovulla/features/chatbot/models/ovulla_chat_message.dart';
import 'package:ovulla/features/chatbot/widgets/chat_input_bar.dart';
import 'package:ovulla/features/chatbot/widgets/chat_message_bubble.dart';
import 'package:ovulla/features/chatbot/widgets/chat_top_bar.dart';

class OvullaChatbotScreen extends StatefulWidget {
  final Widget? mascotWidget;
  final Future<String> Function(String userMessage)? onSendMessage;

  const OvullaChatbotScreen({
    super.key,
    this.mascotWidget,
    this.onSendMessage,
  });

  @override
  State<OvullaChatbotScreen> createState() => _OvullaChatbotScreenState();
}

class _OvullaChatbotScreenState extends State<OvullaChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<OvullaChatMessage> _messages = [
    OvullaChatMessage(
      id: 'welcome-1',
      sender: ChatSender.ovulla,
      text:
          'Hai! Aku Ovulla. Ada yang mau kamu tanyakan soal siklus atau kontrasepsi hari ini?',
      timestamp: DateTime.now(),
    ),
  ];

  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    final userMsg = OvullaChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sender: ChatSender.user,
      text: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _controller.clear();
      _isSending = true;
    });
    _scrollToBottom();

    String replyText;
    if (widget.onSendMessage != null) {
      replyText = await widget.onSendMessage!(text);
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      replyText =
          'Catatan tersimpan. Untuk jadwal rutin atau perubahan siklus, pastikan tetap konsisten ya.';
    }

    if (!mounted) return;
    setState(() {
      _messages.add(
        OvullaChatMessage(
          id: '${DateTime.now().microsecondsSinceEpoch}-bot',
          sender: ChatSender.ovulla,
          text: replyText,
          timestamp: DateTime.now(),
        ),
      );
      _isSending = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Latar biru muda polos
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFADD8FF), Color(0xFFE8F4FF)],
          ),
        ),
        child: SafeArea(
          top: false, // status bar ditangani ChatTopBar
          bottom: false,
          child: Column(
            children: [
              const ChatTopBar(),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) => ChatMessageBubble(
                    message: _messages[index],
                    mascotWidget: widget.mascotWidget,
                  ),
                ),
              ),
              ChatInputBar(
                controller: _controller,
                enabled: !_isSending,
                onSend: _handleSend,
              ),
            ],
          ),
        ),
      ),
    );
  }
}