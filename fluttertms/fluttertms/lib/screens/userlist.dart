import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({Key? key}) : super(key: key);

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).fetchUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User List'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).fetchUsers();
            },
          )
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<UserModel> users = authProvider.users;

          if (users.isEmpty) {
            return Center(
              child: Card(
                margin: const EdgeInsets.all(20),
                elevation: 4,
                color: Colors.blue[50],
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No users found.',
                    style: TextStyle(fontSize: 18, color: Colors.blueGrey),
                  ),
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: SingleChildScrollView(
                      child: DataTable(
                        columnSpacing: 40,
                        headingRowColor:
                            MaterialStateProperty.all(Colors.teal[100]),
                        headingTextStyle: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.black),
                        dataTextStyle: const TextStyle(color: Colors.black87),
                        columns: const [
                          DataColumn(
                              label: Center(child: Text('ID')),
                              numeric: true),
                          DataColumn(label: Center(child: Text('Username'))),
                          DataColumn(label: Center(child: Text('Email'))),
                          DataColumn(label: Center(child: Text('Role'))),
                        ],
                        rows: users
                            .map(
                              (user) => DataRow(
                                cells: [
                                  DataCell(Center(
                                      child: Text(user.id.toString()))),
                                  DataCell(Center(child: Text(user.username))),
                                  DataCell(Center(child: Text(user.email))),
                                  DataCell(Center(child: Text(user.role))),
                                ],
                                onSelectChanged: (selected) {
                                  if (selected ?? false) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Selected ${user.username}'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
