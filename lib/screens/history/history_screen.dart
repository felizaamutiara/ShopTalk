
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/history_model.dart';
import '../../services/history_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<History> histories = [];
  bool isLoading = true;
  String? errorMessage;

  final Color primaryColor = const Color(0xFFE88778);

  @override
  void initState() {
    super.initState();
    loadHistories();
  }

  Future<void> loadHistories() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await HistoryService.getHistories();

      if (!mounted) return;

      setState(() {
        histories = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return '-';

    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID')
        .format(date.toLocal());
  }

  IconData getActivityIcon(String activity) {
    switch (activity.toLowerCase()) {
      case 'login':
        return Icons.login;
      case 'logout':
        return Icons.logout;
      case 'register':
        return Icons.person_add_alt_1;
      default:
        return Icons.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        title: const Text(
          'Riwayat Aktivitas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFFF8F5),
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: loadHistories,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return ListView(
        children: [
          const SizedBox(height: 150),
          const Icon(Icons.error_outline, size: 55, color: Colors.red),
          const SizedBox(height: 12),
          const Center(child: Text('Gagal memuat riwayat')),
          const SizedBox(height: 8),
          Center(child: Text(errorMessage!)),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: loadHistories,
              child: const Text('Coba Lagi'),
            ),
          ),
        ],
      );
    }

    if (histories.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 150),
          Icon(
            Icons.history,
            size: 65,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Center(
            child: Text(
              'Belum ada riwayat aktivitas.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: histories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final history = histories[index];

        return Card(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFFCE0D9),
              child: Icon(
                getActivityIcon(history.activity),
                color: primaryColor,
              ),
            ),
            title: Text(
              history.activity.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(history.description),
                  const SizedBox(height: 5),
                  Text(
                    formatDate(history.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryDetailScreen(
                    historyId: history.id,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class HistoryDetailScreen extends StatefulWidget {
  final int historyId;

  const HistoryDetailScreen({
    super.key,
    required this.historyId,
  });

  @override
  State<HistoryDetailScreen> createState() =>
      _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  History? history;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  Future<void> loadDetail() async {
    try {
      final result = await HistoryService.getHistoryDetail(
        widget.historyId,
      );

      if (!mounted) return;

      setState(() {
        history = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        title: const Text('Detail Riwayat'),
        backgroundColor: const Color(0xFFFFF8F5),
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : errorMessage != null
                ? Text('Gagal memuat detail: $errorMessage')
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              history!.activity.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 25),
                            const Text(
                              'Deskripsi',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(history!.description),
                            const SizedBox(height: 18),
                            const Text(
                              'Tanggal Aktivitas',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              history!.createdAt == null
                                  ? '-'
                                  : DateFormat(
                                      'dd MMMM yyyy, HH:mm',
                                      'id_ID',
                                    ).format(
                                      history!.createdAt!.toLocal(),
                                    ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Metadata',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              history!.metadata?.toString() ?? '-',
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Receipt',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              history!.receipt?.toString() ?? '-',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }
}
