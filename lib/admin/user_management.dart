import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  final _searchController = TextEditingController();
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        supabase.from('users').select('id,name,email,role,created_at'),
        supabase
            .from('profiles')
            .select('id,full_name,avatar_url,profile_image,updated_at'),
      ]);
      final users = (results[0] as List<dynamic>).cast<Map<String, dynamic>>();
      final profiles = (results[1] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final profileById = {
        for (final profile in profiles) profile['id'].toString(): profile,
      };
      final merged = users.map((user) {
        final id = user['id'].toString();
        return {...user, 'profile': profileById[id]};
      }).toList();
      merged.sort((a, b) {
        final aName = (a['name'] ?? '').toString().toLowerCase();
        final bName = (b['name'] ?? '').toString().toLowerCase();
        return aName.compareTo(bName);
      });
      if (!mounted) return;
      setState(() {
        _users = merged;
        _applySearch();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load users: $e';
        _isLoading = false;
      });
    }
  }

  void _applySearch() {
    final query = _searchController.text.trim().toLowerCase();
    _filteredUsers = query.isEmpty
        ? List.from(_users)
        : _users.where((user) {
            final profile = user['profile'] as Map<String, dynamic>?;
            final values = [
              user['name'],
              user['email'],
              user['role'],
              profile?['full_name'],
            ];
            return values.any(
              (value) =>
                  value?.toString().toLowerCase().contains(query) == true,
            );
          }).toList();
  }

  Future<void> _setRole(Map<String, dynamic> user, String role) async {
    final currentUserId = supabase.auth.currentUser?.id;
    if (user['id'] == currentUserId) {
      _showMessage('You cannot change your own administrator role.');
      return;
    }
    try {
      await supabase.rpc(
        'set_user_role',
        params: {'target_user_id': user['id'], 'target_role': role},
      );
      await _loadUsers();
      _showMessage('${user['email']} is now $role.');
    } catch (e) {
      _showMessage('Role update failed: $e');
    }
  }

  Future<void> _editProfile(Map<String, dynamic> user) async {
    final profile = user['profile'] as Map<String, dynamic>?;
    final controller = TextEditingController(
      text: profile?['full_name']?.toString() ?? user['name']?.toString() ?? '',
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit profile name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final fullName = controller.text.trim();
      await supabase
          .from('profiles')
          .update({
            'full_name': fullName,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', user['id']);
      if (fullName.isNotEmpty) {
        await supabase
            .from('users')
            .update({'name': fullName})
            .eq('id', user['id']);
      }
      await _loadUsers();
      _showMessage('Profile updated.');
    } catch (e) {
      _showMessage('Profile update failed: $e');
    } finally {
      controller.dispose();
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          _buildHeader(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(_applySearch),
              decoration: InputDecoration(
                hintText: 'Search name, email, role...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(child: Text(_error!))
                : RefreshIndicator(
                    onRefresh: _loadUsers,
                    child: _filteredUsers.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 120),
                              Center(child: Text('No users found')),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            itemCount: _filteredUsers.length,
                            itemBuilder: (_, index) =>
                                _buildUserCard(_filteredUsers[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 25, left: 15, right: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF00A844),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Text(
            'User Management',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final profile = user['profile'] as Map<String, dynamic>?;
    final role = user['role']?.toString() ?? 'user';
    final isCurrentUser = user['id'] == supabase.auth.currentUser?.id;
    final fullName = profile?['full_name']?.toString().trim();
    final avatarUrl = profile?['avatar_url']?.toString();
    final createdAt = user['created_at']?.toString();
    String created = 'Unknown';
    if (createdAt != null) {
      try {
        created = DateFormat('dd MMM yyyy').format(DateTime.parse(createdAt));
      } catch (_) {}
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: avatarUrl?.isNotEmpty == true
                      ? NetworkImage(avatarUrl!)
                      : null,
                  child: avatarUrl?.isNotEmpty == true
                      ? null
                      : const Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName?.isNotEmpty == true
                            ? fullName!
                            : user['name']?.toString() ?? 'Unknown User',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        user['email']?.toString() ?? '',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: role == 'admin'
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.blue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: TextStyle(
                      color: role == 'admin' ? Colors.green : Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'UID: ${user['id']}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              'Created: $created',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editProfile(user),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Profile'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isCurrentUser
                        ? null
                        : () => _setRole(
                            user,
                            role == 'admin' ? 'user' : 'admin',
                          ),
                    icon: Icon(
                      role == 'admin'
                          ? Icons.remove_moderator
                          : Icons.admin_panel_settings,
                    ),
                    label: Text(role == 'admin' ? 'Make User' : 'Make Admin'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
