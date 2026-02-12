import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(CallMeMaybe());

class CallMeMaybe extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: CallScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CallScreen extends StatefulWidget {
  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts tts = FlutterTts();

  bool listening = false;
  String assistant = "Hi, I'm here with you. Whenever you're ready, talk to me.";
  String risk = "";

  speak(text) async {
    await tts.setSpeechRate(0.9);
    await tts.setPitch(1.0);
    await tts.speak(text);
  }

  analyze(String text) async {
    var res = await http.post(
      Uri.parse("http://10.0.2.2:8000/analyze"), // Android Emulator
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"text": text}),
    );

    var data = jsonDecode(res.body);
    assistant = data["reply"];
    risk = data["risk"];

    if (risk == "high risk") {
      Future.delayed(Duration(seconds: 2), () {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("⚠️ You're Not Alone"),
            content: Text(
              "I care about your safety. Please reach someone you trust.\n\nSupport: YOUR NUMBER HERE",
            ),
          ),
        );
      });
    }

    setState(() {});
    speak(assistant);
  }

  startListening() async {
    bool ok = await speech.initialize();
    if (!ok) return;

    setState(() => listening = true);

    speech.listen(onResult: (val) {
      if (val.finalResult) {
        listening = false;
        analyze(val.recognizedWords);
      }
    });
  }

  stopListening() {
    speech.stop();
    setState(() => listening = false);
  }

  @override
  void initState() {
    super.initState();
    speak(assistant);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("CallMeMaybe",
                style: TextStyle(color: Colors.white, fontSize: 28)),
            SizedBox(height: 20),

            Text(
              assistant,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.greenAccent, fontSize: 18),
            ),

            SizedBox(height: 60),

            GestureDetector(
              onTap: listening ? stopListening : startListening,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.green,
                child: Icon(
                  listening ? Icons.mic : Icons.mic_none,
                  size: 45,
                  color: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 15),

            Text(
              listening ? "Listening..." : "Tap to Talk",
              style: TextStyle(color: Colors.white),
            )
          ],
        ),
      ),
    );
  }
}
