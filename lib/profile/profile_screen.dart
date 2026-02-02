import 'package:flutter/material.dart';
import '../core/api/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoading = true;
  Map<String, dynamic>? user;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => isLoading = true);

    final response = await ApiService.get("/users/profile");

    if (response != null && response["success"] == true) {
      setState(() {
        user = response["user"];
        isLoading = false;
      });
    } else {
      setState(() {
        user = null;
        isLoading = false;
      });
    }
  }

  /// 🔁 Navigate & refresh on return
  Future<void> _navigateAndRefresh(String route) async {
    await Navigator.pushNamed(context, route);
    _loadProfile(); // refresh profile after coming back
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? const Center(child: Text("Unable to load profile"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // ===== PROFILE HEADER =====
                      Center(
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 45,
                              child: Icon(Icons.person, size: 45),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              user!["name"] ?? "",
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(user!["email"] ?? ""),
                            const SizedBox(height: 2),
                            Text(user!["mobile"] ?? ""),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ===== BASIC DETAILS =====
                      Card(
                        child: Column(
                          children: [
                            _infoTile("Email", user!["email"]),
                            _infoTile("Mobile", user!["mobile"]),
                            _infoTile("Status", user!["status"]),
                            if (user!["flatNo"] != null)
                              _infoTile("Flat No", user!["flatNo"]),
                            if (user!["society"] != null)
                              _infoTile(
                                "Society",
                                user!["society"]["name"],
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ===== ACCOUNT ACTIONS =====
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.email),
                              title: const Text("Change Email"),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: () =>
                                  _navigateAndRefresh("/change-email"),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.phone),
                              title: const Text("Change Phone Number"),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: () =>
                                  _navigateAndRefresh("/change-mobile"),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ===== LOGOUT =====
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              "/",
                              (route) => false,
                            );
                          },
                          child: const Text("Logout"),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _infoTile(String label, String? value) {
    return ListTile(
      title: Text(label),
      trailing: Text(
        value ?? "-",
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}
