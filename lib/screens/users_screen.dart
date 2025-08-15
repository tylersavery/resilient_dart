import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resilient_dart/models/user.dart';
import 'package:resilient_dart/repositories/user_repository.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  Future<void> _handleReload(BuildContext context) async {
    await context.read<UserRepository>().loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _handleReload(context),
        label: const Text("Reload"),
        icon: Icon(Icons.refresh),
      ),
      body: Consumer<UserRepository>(
        builder: (context, repo, _) {
          if (repo.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (repo.error != null && repo.users.isEmpty) {
            return _ErrorState(
              message: repo.error!,
              onRetry: () => _handleReload(context),
            );
          }

          return Column(
            children: [
              if (repo.error != null)
                MaterialBanner(
                  content: Text(repo.error!),
                  actions: [
                    TextButton(
                      onPressed: () => _handleReload(context),
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _handleReload(context),
                  child: ListView.separated(
                    separatorBuilder: (_, __) => const Divider(height: 0),

                    itemCount: repo.users.length,
                    itemBuilder: (context, index) {
                      return _UserTile(user: repo.users[index]);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final User user;
  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(user.name.isNotEmpty ? user.name[0] : '?'),
      ),
      title: Text(user.name),
      subtitle: Text(user.email),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 120),
        Icon(Icons.people_outline, size: 48),
        SizedBox(height: 12),
        Center(child: Text('No users yet. Pull to refresh.')),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
