import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/training_provider.dart';
import '../../providers/auth_provider.dart';

class MyTrainingsScreen extends StatefulWidget {
  const MyTrainingsScreen({super.key});

  @override
  State<MyTrainingsScreen> createState() => _MyTrainingsScreenState();
}

class _MyTrainingsScreenState extends State<MyTrainingsScreen> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    Future.microtask(() => context.read<TrainingProvider>().fetchMyTrainings(auth.currentUser!.id));
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TrainingProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Training Saya')),
      body: tp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tp.myTrainings.isEmpty
              ? const Center(child: Text('Belum mengikuti training'))
              : ListView.separated(
                  itemCount: tp.myTrainings.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final t = tp.myTrainings[i];
                    final date = '${t.startAt.day}/${t.startAt.month} '
                        '${t.startAt.hour.toString().padLeft(2, '0')}:${t.startAt.minute.toString().padLeft(2, '0')}';
                    return ListTile(
                      leading: const Icon(Icons.class_outlined),
                      title: Text(t.title),
                      subtitle: Text('${t.trainerName} • $date'),
                      trailing: OutlinedButton(
                        onPressed: tp.isLoading ? null : () async {
                          final ok = await tp.leave(t.id, auth.currentUser!.id);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(ok ? 'Berhasil keluar' : 'Gagal keluar')),
                          );
                        },
                        child: const Text('Keluar'),
                      ),
                    );
                  },
                ),
    );
  }
}
