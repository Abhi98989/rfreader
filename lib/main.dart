import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: StudentRFIDReader(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class StudentRFIDReader extends StatefulWidget {
  const StudentRFIDReader({super.key});

  @override
  State<StudentRFIDReader> createState() => _StudentRFIDReaderState();
}

class _StudentRFIDReaderState extends State<StudentRFIDReader> {
  String _studentId = "Tap the button and scan your card";

  /// Start NFC scanning
  Future<void> _startNfcScan() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      setState(() => _studentId = "❌ NFC not supported on this device");
      return;
    }

    setState(() => _studentId = "📡 Waiting for card...");

    NfcManager.instance.startSession(
      pollingOptions: NfcPollingOption.values.toSet(), // Add this line
      onDiscovered: (NfcTag tag) async {
        try {
          debugPrint("🔍 Full Tag Data: ${tag.data}");

          // Try nfca identifier first
          final identifier = tag.data['nfca']?['identifier'];

          if (identifier != null && identifier is List<int>) {
            String uid = identifier
                .map((e) => e.toRadixString(16).padLeft(2, '0'))
                .join(":");
            setState(() => _studentId = "✅ Card UID: $uid");
          } else {
            setState(
              () => _studentId =
                  "⚠️ Card detected, but UID not found.\nSee logs for full tag data.",
            );
          }
        } catch (e) {
          setState(() => _studentId = "❌ Error: $e");
        }

        NfcManager.instance.stopSession();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student RFID Reader")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _studentId,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _startNfcScan,
              icon: const Icon(Icons.nfc),
              label: const Text("Scan Card"),
            ),
          ],
        ),
      ),
    );
  }
}
