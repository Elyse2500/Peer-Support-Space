import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/peer_support_repository.dart';
import '../models/user_model.dart';
import '../models/room_model.dart';
import '../providers/app_state_provider.dart';
import '../widgets/crisis_banner.dart';
import '../widgets/anonymous_avatar.dart';
import 'room_posts_screen.dart';
import 'create_post_screen.dart';
import 'listener_queue_screen.dart';
import 'listener_dashboard_screen.dart';
import 'listener_verification_screen.dart';
import 'admin_moderation_logs_screen.dart';
import 'auth/login_screen.dart';
import 'auth/signup_screen.dart';

class HomeScreen extends StatefulWidget {
  final PeerSupportRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppUser? _user;
  List<TopicRoom> _rooms = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final user = await widget.repository.getCurrentUser();
      final rooms = await widget.repository.getRooms();
      if (!mounted) return;
      setState(() {
        _user = user;
        _rooms = rooms;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load support rooms: $e';
        _isLoading = false;
      });
    }
  }

  IconData _getRoomIcon(String iconName) {
    switch (iconName) {
      case 'psychology':
        return Icons.psychology;
      case 'family_restroom':
        return Icons.family_restroom;
      case 'school':
        return Icons.school;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      default:
        return Icons.favorite;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final activeUser = appState.currentUser ?? _user;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Peer Support Space'),
            elevation: 0,
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadData,
                tooltip: 'Refresh',
              ),
            ],
          ),
          drawer: _buildDrawer(activeUser),
          body: _buildBody(activeUser),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final postCreated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreatePostScreen(
                    repository: widget.repository,
                    rooms: _rooms,
                  ),
                ),
              );
              if (postCreated == true) {
                _loadData();
              }
            },
            icon: const Icon(Icons.edit),
            label: const Text('Post Struggle'),
          ),
        );
      },
    );
  }

  Widget _buildBody(AppUser? activeUser) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading support rooms...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                onPressed: _loadData,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CrisisBanner(),
        if (activeUser != null) _buildUserStatusHeader(activeUser),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Topic Rooms',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${_rooms.length} rooms',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
              ),
            ],
          ),
        ),
        Expanded(
          child: _rooms.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                  itemCount: _rooms.length,
                  itemBuilder: (context, index) {
                    final room = _rooms[index];
                    return _buildRoomCard(room);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.forum_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text(
            'No support rooms available yet.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text('Check back soon for new community rooms.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildUserStatusHeader(AppUser user) {
    final color = Theme.of(context).primaryColor;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          AnonymousAvatar(
            avatarIndex: user.avatarIndex,
            handle: user.anonymousHandle,
            radius: 22,
            isVerifiedListener: user.isVerifiedListener,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.anonymousHandle,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      user.isAdmin
                          ? Icons.admin_panel_settings
                          : user.isVerifiedListener
                              ? Icons.verified_user
                              : Icons.person,
                      size: 13,
                      color: user.isAdmin
                          ? Colors.deepPurple
                          : user.isVerifiedListener
                              ? Colors.teal
                              : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      user.isVerifiedListener
                          ? (user.isAdmin ? 'Admin / Listener' : 'Verified Peer Listener')
                          : 'Peer Member',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!user.isVerifiedListener)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Colors.teal.shade700,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              onPressed: () async {
                final verified = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListenerVerificationScreen(
                      repository: widget.repository,
                    ),
                  ),
                );
                if (verified == true) _loadData();
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Become Listener', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(TopicRoom room) {
    final roomColor = Color(room.colorValue);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RoomPostsScreen(
                repository: widget.repository,
                room: room,
              ),
            ),
          );
        },
        child: Row(
          children: [
            Container(
              width: 6,
              height: 80,
              color: roomColor,
            ),
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: roomColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_getRoomIcon(room.iconName), color: roomColor, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      room.description,
                      style: TextStyle(fontSize: 12.5, color: Colors.grey.shade800, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${room.postCount}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  Text('posts', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(AppUser? user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Peer Support Space',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.anonymousHandle ?? 'Anonymous Peer',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Topic Rooms'),
            onTap: () => Navigator.pop(context),
          ),
          if (user != null && user.isVerifiedListener) ...[
            const Divider(),
            const Padding(
              padding: EdgeInsets.only(left: 16, top: 8, bottom: 4),
              child: Text(
                'LISTENER TOOLS',
                style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.queue, color: Colors.teal),
              title: const Text('Unanswered Queue'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListenerQueueScreen(repository: widget.repository),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.teal),
              title: const Text('Listener Dashboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListenerDashboardScreen(repository: widget.repository),
                  ),
                );
              },
            ),
          ],
          if (user != null && user.isAdmin) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: Colors.deepPurple),
              title: const Text('Admin Moderation Logs'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminModerationLogsScreen(repository: widget.repository),
                  ),
                );
              },
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.login, color: Colors.blue),
            title: const Text('Account Sign In / Switch'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_add, color: Colors.green),
            title: const Text('Create Account'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SignUpScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Log Out'),
            onTap: () async {
              Navigator.pop(context);
              final appState = Provider.of<AppStateProvider>(context, listen: false);
              await appState.signOut();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out successfully.')),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
