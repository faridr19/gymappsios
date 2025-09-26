import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/training_provider.dart';
import '../../providers/auth_provider.dart';

class TrainingListScreen extends StatefulWidget {
  const TrainingListScreen({super.key});

  @override
  State<TrainingListScreen> createState() => _TrainingListScreenState();
}

class _TrainingListScreenState extends State<TrainingListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TrainingProvider>().fetchTrainings());
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TrainingProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Training')),
      body: tp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: tp.trainings.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final t = tp.trainings[i];
                final date = '${t.startAt.day}/${t.startAt.month} '
                    '${t.startAt.hour.toString().padLeft(2, '0')}:${t.startAt.minute.toString().padLeft(2, '0')}';
                return ListTile(
                  leading: const Icon(Icons.fitness_center_rounded),
                  title: Text(t.title),
                  subtitle: Text('${t.trainerName} • $date\nKuota: ${t.joinedCount}/${t.capacity}'),
                  isThreeLine: true,
                  trailing: FilledButton.tonal(
                    onPressed: tp.isLoading ? null : () async {
                      final ok = await context.read<TrainingProvider>().join(t.id, auth.currentUser!.id);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ok ? 'Berhasil join' : 'Gagal join (mungkin penuh)')),
                      );
                    },
                    child: const Text('Join'),
                  ),
                );
              },
            ),
    );
  }
}
