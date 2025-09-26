import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/trainer_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/services/api_service.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    Future.microtask(() => context.read<TrainerProvider>().fetchBookings(auth.currentUser!.id));
  }

  Future<void> _rescheduleDialog(BuildContext context, int bookingId, int userId) async {
    DateTime? date;
    TimeOfDay? time;
    final now = DateTime.now();
    date = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 60)), initialDate: now.add(const Duration(days: 1)));
    if (date == null) return;
    time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (time == null) return;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final tp = context.read<TrainerProvider>();
    final res = await tp.reschedule(bookingId: bookingId, userId: userId, newDateTime: dt);
    if (!mounted) return;
    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jadwal berhasil diubah')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengubah jadwal')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TrainerProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Saya')),
      body: tp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tp.bookings.isEmpty
              ? const Center(child: Text('Belum ada booking'))
              : ListView.separated(
                  itemCount: tp.bookings.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final b = tp.bookings[i];
                    return ListTile(
                      leading: const Icon(Icons.event_rounded),
                      title: Text('Booking #${b.id}'),
                      subtitle: Text('Trainer ID: ${b.trainerId}\nWaktu: ${MockApiService.fmt(b.dateTime)}'),
                      isThreeLine: true,
                      trailing: Wrap(spacing: 8, children: [
                        IconButton(
                          tooltip: 'Ubah waktu',
                          onPressed: () => _rescheduleDialog(context, b.id, auth.currentUser!.id),
                          icon: const Icon(Icons.schedule),
                        ),
                        IconButton(
                          tooltip: 'Batalkan',
                          onPressed: () async {
                            final ok = await context.read<TrainerProvider>().cancelBooking(bookingId: b.id, userId: auth.currentUser!.id);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Booking dibatalkan' : 'Gagal membatalkan')));
                          },
                          icon: const Icon(Icons.delete_forever_rounded),
                        ),
                      ]),
                    );
                  },
                ),
    );
  }
}
