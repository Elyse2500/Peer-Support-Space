import 'package:flutter/material.dart';
import '../repositories/peer_support_repository.dart';
import '../models/user_model.dart';

class ListenerVerificationScreen extends StatefulWidget {
  final PeerSupportRepository repository;

  const ListenerVerificationScreen({super.key, required this.repository});

  @override
  State<ListenerVerificationScreen> createState() => _ListenerVerificationScreenState();
}

class _ListenerVerificationScreenState extends State<ListenerVerificationScreen> {
  int _currentStep = 0;
  final TextEditingController _codeController = TextEditingController();
  int _q1Answer = -1;
  int _q2Answer = -1;
  int _q3Answer = -1;
  bool _isLoading = false;

  Future<void> _verifyAndGrantRole() async {
    // Check quiz answers (correct indices: Q1:0, Q2:1, Q3:0)
    if (_q1Answer != 0 || _q2Answer != 1 || _q3Answer != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please review listener guidelines and retry the quiz questions.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Verify access code or admin approval
    final inputCode = _codeController.text.trim().toUpperCase();
    if (inputCode != 'LISTEN2026' && inputCode != 'ADMIN') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid verification code. Enter LISTEN2026 for demo verification.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await widget.repository.getCurrentUser();
      if (user != null) {
        final role = inputCode == 'ADMIN' ? UserRole.admin : UserRole.verifiedListener;
        final updated = user.copyWith(role: role);
        await widget.repository.updateUserProfile(updated);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Congratulations! You are now a Verified Peer Listener.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verified Listener Portal'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 2) {
            setState(() => _currentStep++);
          } else {
            _verifyAndGrantRole();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          }
        },
        steps: [
          Step(
            title: const Text('Listener Guidelines & Ethics'),
            isActive: _currentStep >= 0,
            content: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Active Listening: Validate feelings without judgment.', style: TextStyle(height: 1.4)),
                  Text('• No Medical Advice: Do NOT diagnose or prescribe medical treatments.', style: TextStyle(height: 1.4)),
                  Text('• Crisis Safety: If someone expresses crisis, escalate immediately.', style: TextStyle(height: 1.4)),
                  Text('• Confidentiality & Anonymity: Never ask for or share real names or contact details.', style: TextStyle(height: 1.4)),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Peer Training Quiz'),
            isActive: _currentStep >= 1,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Q1: What should you do if a peer shares feelings of sadness?', style: TextStyle(fontWeight: FontWeight.bold)),
                RadioListTile<int>(
                  title: const Text('Listen empathetically and validate their feelings.'),
                  value: 0,
                  groupValue: _q1Answer,
                  onChanged: (v) => setState(() => _q1Answer = v!),
                ),
                RadioListTile<int>(
                  title: const Text('Give medical diagnoses.'),
                  value: 1,
                  groupValue: _q1Answer,
                  onChanged: (v) => setState(() => _q1Answer = v!),
                ),
                const SizedBox(height: 12),
                const Text('Q2: If a post contains crisis phrases, how should it be handled?', style: TextStyle(fontWeight: FontWeight.bold)),
                RadioListTile<int>(
                  title: const Text('Ignore it.'),
                  value: 0,
                  groupValue: _q2Answer,
                  onChanged: (v) => setState(() => _q2Answer = v!),
                ),
                RadioListTile<int>(
                  title: const Text('Ensure crisis resources are provided and prioritize in listener queue.'),
                  value: 1,
                  groupValue: _q2Answer,
                  onChanged: (v) => setState(() => _q2Answer = v!),
                ),
                const SizedBox(height: 12),
                const Text('Q3: Are listeners allowed to ask for real names or social handles?', style: TextStyle(fontWeight: FontWeight.bold)),
                RadioListTile<int>(
                  title: const Text('No, strict anonymity must be preserved.'),
                  value: 0,
                  groupValue: _q3Answer,
                  onChanged: (v) => setState(() => _q3Answer = v!),
                ),
                RadioListTile<int>(
                  title: const Text('Yes, if they ask for it.'),
                  value: 1,
                  groupValue: _q3Answer,
                  onChanged: (v) => setState(() => _q3Answer = v!),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Verification Code'),
            isActive: _currentStep >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter your invitation / training completion code below. (Use code: LISTEN2026 for demo verification)',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Verification Code',
                    hintText: 'e.g. LISTEN2026',
                  ),
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 12.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
