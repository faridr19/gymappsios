import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/trainer_provider.dart';
import '../../routes/routes.dart';

class TrainerListScreen extends StatefulWidget {
  const TrainerListScreen({super.key});

  @override
  State<TrainerListScreen> createState() => _TrainerListScreenState();
}

class _TrainerListScreenState extends State<TrainerListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TrainerProvider>().fetchTrainers());
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TrainerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Trainer')),
      body: tp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: tp.trainers.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final t = tp.trainers[i];
                return ListTile(
                  leading: CircleAvatar(child: Text(t.name.substring(0, 1))),
                  title: Text(t.name),
                  subtitle: Text('${t.specialty} • ⭐️ ${t.rating.toStringAsFixed(1)}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Rp ${t.pricePerSession}'),
                      const SizedBox(height: 4),
                      FilledButton.tonal(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.booking,
                            arguments: {'trainerId': t.id, 'trainerName': t.name},
                          );
                        },
                        child: const Text('Booking'),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
