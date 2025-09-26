import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/trainer_provider.dart';
import '../../providers/auth_provider.dart';

class BookingScreen extends StatefulWidget {
  final int trainerId;
  final String trainerName;
  const BookingScreen({super.key, required this.trainerId, required this.trainerName});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _date;
  TimeOfDay? _time;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TrainerProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Booking: ${widget.trainerName}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Tanggal'),
            subtitle: Text(_date == null ? 'Pilih tanggal' : '${_date!.day}/${_date!.month}/${_date!.year}'),
            trailing: OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today), label: const Text('Pilih')),
          ),
          const Divider(),
          ListTile(
            title: const Text('Jam'),
            subtitle: Text(_time == null ? 'Pilih jam' : _time!.format(context)),
            trailing: OutlinedButton.icon(onPressed: _pickTime, icon: const Icon(Icons.schedule), label: const Text('Pilih')),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: tp.isLoading
                ? null
                : () async {
                    if (_date == null || _time == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan pilih tanggal & jam')));
                      return;
                    }
                    final dt = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
                    final res = await tp.bookTrainer(userId: auth.currentUser!.id, trainerId: widget.trainerId, dateTime: dt);
                    if (!mounted) return;
                    if (res != null) {
                      showDialog(
                        context: context,
                        builder: (_) => const AlertDialog(title: Text('Sukses'), content: Text('Booking berhasil!')),
                      ).then((_) => Navigator.of(context).pop());
                    } else {
                      showDialog(context: context, builder: (_) => const AlertDialog(title: Text('Gagal'), content: Text('Terjadi kesalahan')));
                    }
                  },
            child: tp.isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Konfirmasi Booking'),
          ),
        ],
      ),
    );
  }
}
