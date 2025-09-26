import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              auth.logout();
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final cross = constraints.maxWidth >= 900 ? 3 : constraints.maxWidth >= 600 ? 2 : 1;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.count(
              crossAxisCount: cross,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _HomeCard(
                  color: Colors.green,
                  icon: Icons.person_search_rounded,
                  title: 'Booking Trainer',
                  subtitle: 'Pilih pelatih & jadwalkan',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.trainers),
                ),
                _HomeCard(
                  color: Colors.blue,
                  icon: Icons.event_available_rounded,
                  title: 'Jadwal Saya',
                  subtitle: 'Lihat semua booking',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.bookings),
                ),
                _HomeCard(
                  color: Colors.purple,
                  icon: Icons.fitness_center_rounded,
                  title: 'Daftar Training',
                  subtitle: 'Program dari trainer',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.trainings),
                ),
                _HomeCard(
                  color: Colors.teal,
                  icon: Icons.library_books_outlined,
                  title: 'Training Saya',
                  subtitle: 'Lihat yang kamu ikuti',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.myTrainings),
                ),
                _HomeCard(
                  color: Colors.orange,
                  icon: Icons.account_circle_rounded,
                  title: user == null ? 'Profil' : user.fullName,
                  subtitle: user?.email ?? 'Akun',
                  onTap: () {},
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _HomeCard({required this.color, required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color.withOpacity(.12), color.withOpacity(.03)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: color.withOpacity(.2), child: Icon(icon, color: color)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(subtitle),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
