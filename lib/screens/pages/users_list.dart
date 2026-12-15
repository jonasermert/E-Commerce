import 'package:ecommerce/screens/user_profile.dart';
import 'package:ecommerce/screens/widgets/custom_app_bar.dart';
import 'package:ecommerce/screens/widgets/users_card.dart';
import 'package:ecommerce/screens/widgets/users_solid_card.dart';
import 'package:ecommerce/services/services.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class UsersList extends StatefulWidget {
  const UsersList({super.key});

  @override
  State<UsersList> createState() => UsersListState();
}

class UsersListState extends State<UsersList> {
  List<dynamic> users = [];
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    if (_failed) setState(() => _failed = false);
    try {
      final fetched = await EcommerceServices().fetchUsers();
      if (!mounted) return;
      setState(() {
        users = fetched;
        _failed = users.isEmpty;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Users"),
      body: _failed
          ? Center(
              child: OutlinedButton(
                onPressed: _fetchUsers,
                child: const Text('Users unavailable. Try again'),
              ),
            )
          : users.isEmpty
          ? Skeletonizer(
              enabled: true,
              child: GridView.builder(
                itemCount: 6,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  return const UsersSolidCard();
                },
              ),
            )
          : GridView.builder(
              itemCount: users.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final user = users[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserProfile(user: user),
                      ),
                    );
                  },
                  child: UsersCard(user: user),
                );
              },
            ),
    );
  }
}
