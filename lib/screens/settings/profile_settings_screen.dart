import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../core/services/auth_service.dart';
import '../../widgets/common/tay_background_glow.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;

  XFile? _avatarFile;
  Uint8List? _avatarBytes;
  bool _isModified = false;
  bool _isLoading = false;

  late String _originalName;
  late String _originalBio;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    _originalName = app.user?['name'] ?? 'User';
    _originalBio = app.user?['bio'] ?? '';

    _nameController = TextEditingController(text: _originalName);
    _bioController = TextEditingController(text: _originalBio);

    _nameController.addListener(_checkModification);
    _bioController.addListener(_checkModification);
  }

  void _checkModification() {
    setState(() {
      _isModified = _nameController.text != _originalName ||
          _bioController.text != _originalBio ||
          _avatarBytes != null;
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _avatarFile = pickedFile;
        _avatarBytes = bytes;
        _isModified = true;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_isModified || _isLoading) return;

    setState(() => _isLoading = true);

    final app = context.read<AppState>();

    final updatedUser = await AuthService.updateProfile(
      name: _nameController.text != _originalName ? _nameController.text : null,
      bio: _bioController.text != _originalBio ? _bioController.text : null,
      avatarBytes: _avatarBytes,
      avatarFilename: _avatarFile?.name,
    );

    setState(() => _isLoading = false);

    if (updatedUser != null && mounted) {
      // Re-initialize app to fetch updated user state
      await app.init();
      setState(() {
        _originalName = _nameController.text;
        _originalBio = _bioController.text;
        _avatarFile = null;
        _avatarBytes = null;
        _isModified = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.t('Profile updated successfully'))),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    ImageProvider? avatarImage;
    if (_avatarBytes != null) {
      avatarImage = MemoryImage(_avatarBytes!);
    } else if (app.user?['avatar'] != null) {
      avatarImage = NetworkImage(app.user!['avatar']);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          app.t('Edit profile'),
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          if (_isModified)
            Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 8, bottom: 8),
              child: TextButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A).withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(color: Color(0xFF60A5FA), strokeWidth: 2),
                      )
                    : Text(
                        app.t('Save'),
                        style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w600),
                      ),
              ),
            ),
        ],
      ),
      body: TayBackgroundGlow(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Avatar
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF2A2A2D),
                          border: Border.all(color: Colors.white.withOpacity(0.1), width: 2),
                          image: avatarImage != null ? DecorationImage(
                            image: avatarImage,
                            fit: BoxFit.cover,
                          ) : null,
                        ),
                        child: avatarImage == null ? const Icon(Icons.person_rounded, size: 50, color: Colors.white54) : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1E3A8A),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Form fields card
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text('Name', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ),
                      TextField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                      const Divider(color: Color(0xFF2C2C2E), height: 1, thickness: 1, indent: 16),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text('Bio', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ),
                      TextField(
                        controller: _bioController,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        decoration: InputDecoration(
                          hintText: 'Briefly introduce yourself...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Disclaimer
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '*Avatar and name can be modified up to 10 times within 30 days',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
