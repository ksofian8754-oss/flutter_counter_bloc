import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_counter_bloc/login/bloc/login_bloc.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF8FAFC),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF374151), Color(0xFF6B7280)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.10),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.flutter_dash,
                      size: 35,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'BLoC Cubit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      if (state is LoginSuccess) {
                        final data = state.login.data?.user;
                        return _UserInfo(
                          icon: Icons.person,
                          text: data?.username ?? 'User',
                        );
                      }
                      return const _UserInfo(
                        icon: Icons.error_outline,
                        text: 'Unauthorized',
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _DrawerItem(
              icon: Icons.home_rounded,
              title: 'Home',
              subtitle: 'Halaman utama',
              route: '/home',
            ),
            _DrawerItem(
              icon: Icons.calculate_rounded,
              title: 'Counter',
              subtitle: 'Latihan cubit counter',
              route: '/counter',
            ),
            _DrawerItem(
              icon: Icons.people_alt_rounded,
              title: 'User',
              subtitle: 'Pengguna aplikasi',
              route: '/counter',
            ),
            _DrawerItem(
              icon: Icons.newspaper_rounded,
              title: 'Post List',
              subtitle: 'Data post',
              route: '/posts',
            ),
            _DrawerItem(
              icon: Icons.category_rounded,
              title: 'Category',
              subtitle: 'CRUD category',
              route: '/category',
            ),
            _DrawerItem(
              icon: Icons.inventory_2_rounded,
              title: 'Product',
              subtitle: 'CRUD product',
              route: '/product',
            ),
            const SizedBox(height: 8),
            const Divider(),
            _DrawerItem(
              icon: Icons.account_circle_rounded,
              title: 'Profile',
              subtitle: 'Melihat halaman profile',
              route: '/profile',
            ),
            _DrawerItem(
              icon: Icons.logout_rounded,
              title: 'Logout',
              subtitle: 'Keluar dari aplikasi',
              route: '/login',
            ),
          ],
        ),
      ),
    );
  }
}

class _UserInfo extends StatelessWidget {
  final IconData icon;
  final String text;
  const _UserInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white70),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: const Color(0xFF4B5563)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }
}
