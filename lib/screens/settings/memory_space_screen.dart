import 'package:flutter/material.dart';
import '../../widgets/common/tay_background_glow.dart';

class MemorySpaceScreen extends StatefulWidget {
  const MemorySpaceScreen({super.key});

  @override
  State<MemorySpaceScreen> createState() => _MemorySpaceScreenState();
}

class _MemorySpaceScreenState extends State<MemorySpaceScreen> {
  bool _isMemoryEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: TayBackgroundGlow(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.psychology_rounded, color: Color(0xFF60A5FA), size: 28),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Memory Space',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Allow TayAI to save your preferences and reference past chats across conversations',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF8E8E93), fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Memory',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                          Switch(
                            value: _isMemoryEnabled,
                            onChanged: (val) {
                              setState(() {
                                _isMemoryEnabled = val;
                              });
                            },
                            activeColor: Colors.white,
                            activeTrackColor: const Color(0xFF3B82F6),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFF3A3A3C),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Memories will appear here',
                  style: TextStyle(color: Color(0xFF5E5E60), fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
