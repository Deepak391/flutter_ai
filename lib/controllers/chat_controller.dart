import 'package:get/get.dart';
import 'package:new_ai_app/models/message_model.dart';
import 'package:new_ai_app/services/ai_service.dart';
import 'package:new_ai_app/services/speech_service.dart';
import 'package:new_ai_app/services/storage_service.dart';

class ChatController extends GetxController {
  final AIService _aiService = AIService();
  final SpeechService _speechService = SpeechService();
  final StorageService _storageService = StorageService();

  final RxList<Message> messages = <Message>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isListening = false.obs;
  final RxBool isSpeaking = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await _speechService.initialize();
    messages.value = await _storageService.loadMessages();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    messages.add(userMessage);
    isLoading.value = true;

    await _storageService.saveMessages(messages);

    try {
      final response = await _aiService.getAIResponse(text, messages);

      final aiMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      );

      messages.add(aiMessage);
      await _storageService.saveMessages(messages);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to get AI response',
        snackPosition: SnackPosition.BOTTOM,
      );
    }

    isLoading.value = false;
  }

  Future<void> startVoiceInput() async {
    isListening.value = true;

    final text = await _speechService.startListening();
    print(text);

    isListening.value = false;

    if (text != null && text.isNotEmpty) {
      await sendMessage(text);
    }
  }

  Future<void> speakMessage(String text) async {
    isSpeaking.value = true;
    await _speechService.speak(text);
    isSpeaking.value = false;
  }

  Future<void> stopSpeaking() async {
    await _speechService.stop();
    isSpeaking.value = false;
  }

  Future<void> clearChat() async {
    messages.clear();
    await _storageService.clearMessages();
  }

  @override
  void onClose() {
    _speechService.stop();
    super.onClose();
  }
}
