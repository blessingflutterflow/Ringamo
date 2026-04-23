import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:twilio_voice/twilio_voice.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class TwilioService {
  static const String _tokenUrl = 'https://ringamo.vercel.app/api/token';

  static Future<bool> registerDevice(String identity) async {
    try {
      // FCM token is optional — only needed for incoming calls
      String fcmToken = '';
      try {
        fcmToken = await FirebaseMessaging.instance.getToken() ?? '';
      } catch (_) {}

      final response = await http.post(
        Uri.parse(_tokenUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'identity': identity}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final twilioToken = data['token'] as String;

        // Request required permissions before registering phone account
        await TwilioVoice.instance.requestReadPhoneStatePermission();
        await TwilioVoice.instance.requestReadPhoneNumbersPermission();
        await TwilioVoice.instance.requestCallPhonePermission();

        await TwilioVoice.instance.setTokens(accessToken: twilioToken, deviceToken: fcmToken);
        await TwilioVoice.instance.registerPhoneAccount();
        print("✅ Twilio registered. FCM: ${fcmToken.isNotEmpty ? 'yes' : 'skipped'}");
        return true;
      } else {
        print("❌ Token fetch failed: ${response.statusCode} ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Error registering Twilio device: $e");
      return false;
    }
  }

  static Future<void> makeCall(String to) async {
    // You can pass a caller ID here if needed, or handle it via TwiML
    await TwilioVoice.instance.call.place(to: to, from: 'RingaMo Client');
  }

  static Future<void> hangUp() async {
    await TwilioVoice.instance.call.hangUp();
  }

  static Future<void> toggleMute(bool isMuted) async {
    await TwilioVoice.instance.call.toggleMute(isMuted);
  }

  static Future<void> toggleSpeaker(bool isSpeaker) async {
    await TwilioVoice.instance.call.toggleSpeaker(isSpeaker);
  }

  static Future<void> sendDigits(String digits) async {
    await TwilioVoice.instance.call.sendDigits(digits);
  }
}
