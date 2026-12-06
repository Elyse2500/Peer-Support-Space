import 'package:flutter/material.dart';
import '../repositories/peer_support_repository.dart';
import '../models/user_model.dart';
import 'home_screen.dart';

class OnboardingDisclaimerScreen extends StatefulWidget {
  final PeerSupportRepository repository;

  const OnboardingDisclaimerScreen({super.key, required this.repository});

  @override
  State<OnboardingDisclaimerScreen> createState() => _OnboardingDisclaimerScreenState();
}

class _OnboardingDisclaimerScreenState extends State<OnboardingDisclaimerScreen> {
  bool _agreedToTerms = false;
  bool _isLoading = false;
  String _generatedHandle = '';

  @override
  void initState() {
    super.initState();
    _generatedHandle = AppUser.generateAnonymousHandle();
  }

  Future<void> _completeOnboarding() async {
    if (!_agreedToTerms) return;
    setState(() => _isLoading = true);

    try {
      final currentUser = await widget.repository.getCurrentUser();
      if (currentUser != null) {
        final updatedUser = currentUser.copyWith(anonymousHandle: _generatedHandle);
        await widget.repository.updateUserProfile(updatedUser);
      } else {
        final user = await widget.repository.signInAnonymously();
        final updatedUser = user.copyWith(anonymousHandle: _generatedHandle);
        await widget.repository.updateUserProfile(updatedUser);
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(repository: widget.repository),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.connect_without_contact,
                      size: 32,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Peer Support Space',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'You are not alone in this.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(
                        icon: Icons.security,
                        title: '100% Anonymous Identity',
                        description:
                            'No real names or personal data are collected or shown. Your assigned handle is:',
                        extraChild: Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.teal.shade200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.face, size: 18, color: Colors.teal.shade700),
                              const SizedBox(width: 8),
                              Text(
                                _generatedHandle,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal.shade900,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.refresh, size: 18),
                                onPressed: () {
                                  setState(() {
                                    _generatedHandle = AppUser.generateAnonymousHandle();
                                  });
                                },
                                tooltip: 'Regenerate handle',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoCard(
                        icon: Icons.shield,
                        title: 'AI Moderation & Safety',
                        description:
                            'Every post and reply is analyzed by AI before publishing. Bullying and harassment are blocked. Crisis words immediately bring up emergency resources.',
                      ),
                      const SizedBox(height: 16),
                      _buildInfoCard(
                        icon: Icons.medical_services_outlined,
                        title: 'Important Disclaimer',
                        description:
                            'Peer Support Space offers empathetic peer support from trained youth listeners. It is NOT a substitute for professional mental healthcare, therapy, or emergency services.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _agreedToTerms,
                    onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                  ),
                  const Expanded(
                    child: Text(
                      'I understand that this is peer support (not emergency care) and agree to community guidelines.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: (_agreedToTerms && !_isLoading) ? _completeOnboarding : null,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Enter Safe Space',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
    Widget? extraChild,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Theme.of(context).primaryColor),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
          ),
          if (extraChild case final child?) child,
        ],
      ),
    );
  }
}
