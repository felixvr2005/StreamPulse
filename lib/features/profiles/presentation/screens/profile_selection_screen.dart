import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../data/models/user_profile.dart';
import '../providers/profile_providers.dart';

class ProfileSelectionScreen extends ConsumerStatefulWidget {
  const ProfileSelectionScreen({super.key});

  @override
  ConsumerState<ProfileSelectionScreen> createState() =>
      _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState
    extends ConsumerState<ProfileSelectionScreen> {
  bool _isManaging = false;

  void _selectProfile(UserProfile profile) {
    ref.read(currentProfileProvider.notifier).selectProfile(profile);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _confirmDeleteProfile(UserProfile profile, int totalCount) {
    if (totalCount <= 1) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text(
            '¿Reiniciar perfil "${profile.name}"?',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Al ser el único perfil activo, se borrarán todos sus favoritos e historial de reproducción, dejándolo completamente nuevo.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ref.read(profilesProvider.notifier).deleteProfile(profile.profileId);
                await ref.read(profilesProvider.notifier).addProfile(
                      name: 'Principal',
                      avatarColor: 0xFFE50914,
                      isKidsMode: false,
                    );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Perfil reiniciado a cero con éxito'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('Reiniciar a Cero', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          '¿Eliminar perfil "${profile.name}"?',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Esta acción borrará el perfil junto con su historial de reproducción y favoritos.',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(profilesProvider.notifier).deleteProfile(profile.profileId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Perfil "${profile.name}" eliminado'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddProfileDialog() {
    final nameController = TextEditingController();
    int selectedColor = 0xFFE50914; // Netflix Red
    bool isKids = false;

    final avatarColors = [
      0xFFE50914, // Rojo
      0xFF1E88E5, // Azul
      0xFF43A047, // Verde
      0xFFFB8C00, // Naranja
      0xFF8E24AA, // Púrpura
      0xFF00ACC1, // Cian
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Añadir Perfil',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Nombre del perfil',
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF2A2A2A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Color de avatar:',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: avatarColors.map((color) {
                  final isChosen = selectedColor == color;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = color),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isChosen ? Colors.white : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: isKids,
                    activeColor: AppTheme.primary,
                    onChanged: (val) =>
                        setDialogState(() => isKids = val ?? false),
                  ),
                  const Text(
                    '¿Perfil Infantil (Kids)?',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child:
                  const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  ref.read(profilesProvider.notifier).addProfile(
                        name: name,
                        avatarColor: selectedColor,
                        isKidsMode: isKids,
                      );
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Guardar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profilesAsync = ref.watch(profilesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'STREAMPULSE',
          style: TextStyle(
            color: AppTheme.primary,
            fontWeight: FontWeight.w900,
            fontSize: 22,
            letterSpacing: 2.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isManaging = !_isManaging),
            child: Text(
              _isManaging ? 'Listo' : 'Administrar',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '¿Quién está viendo ahora?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              profilesAsync.when(
                loading: () => const CircularProgressIndicator(
                  color: AppTheme.primary,
                ),
                error: (err, _) => Text(
                  'Error cargando perfiles: $err',
                  style: const TextStyle(color: Colors.white70),
                ),
                data: (profiles) {
                  return Column(
                    children: [
                      Wrap(
                        spacing: 28,
                        runSpacing: 28,
                        alignment: WrapAlignment.center,
                        children: [
                          // Perfiles existentes
                          ...profiles.map(
                              (p) => _buildProfileItem(p, profiles.length)),

                          // Botón Añadir Perfil
                          if (!_isManaging && profiles.length < 5)
                            _buildAddProfileButton(),
                        ],
                      ),
                      const SizedBox(height: 36),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () =>
                            setState(() => _isManaging = !_isManaging),
                        icon: Icon(
                          _isManaging ? Icons.check : Icons.edit,
                          size: 18,
                        ),
                        label: Text(
                          _isManaging ? 'Listo' : 'Administrar Perfiles',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileItem(UserProfile profile, int totalProfiles) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            InkWell(
              onTap: () {
                if (_isManaging) {
                  _confirmDeleteProfile(profile, totalProfiles);
                } else {
                  _selectProfile(profile);
                }
              },
              onLongPress: () {
                _confirmDeleteProfile(profile, totalProfiles);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  color: Color(profile.avatarColor),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    profile.name.isNotEmpty
                        ? profile.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            if (_isManaging)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 38),
                    ),
                  ),
                ),
              ),
            if (profile.isKidsMode)
              Positioned(
                bottom: 4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'KIDS',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          profile.name,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildAddProfileButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _showAddProfileDialog,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 95,
            height: 95,
            decoration: BoxDecoration(
              color: const Color(0xFF222222),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24, width: 1.5),
            ),
            child: const Center(
              child: Icon(Icons.add, color: Colors.white70, size: 44),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Añadir Perfil',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ],
    );
  }
}
