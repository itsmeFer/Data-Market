import 'package:flutter/material.dart';
import '../api/api_client.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _api = ApiClient.instance;
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return const Center(child: Text('Tidak ada user'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final u = users[index] as Map<String, dynamic>;
              final username = u['username']?.toString() ?? 'No username';
              final email = u['email']?.toString() ?? '-';
              final role = u['role']?.toString() ?? '-';

              return Card(
                child: ListTile(
                  title: Text(username),
                  subtitle: Text('$email\nRole: $role'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
