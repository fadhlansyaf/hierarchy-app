import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';
import '../data/employee_dao.dart';
import '../data/app_database.dart';
import '../models/app_user.dart';

class ReportScreen extends StatefulWidget {
  final AppUser user;
  const ReportScreen({super.key, required this.user});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _dao = EmployeeDao();
  final ScrollController _vCtrl = ScrollController();
  final ScrollController _hCtrl = ScrollController();
  late Future<List<Map<String, Object?>>> _rows;

  @override
  void initState() {
    super.initState();
    _rows = _dao.reportRows();
  }

  @override
  void dispose() {
    _vCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _rows = _dao.reportRows());
  }

  Future<void> _exportExcel() async {
    final data = await _dao.reportRows();
    final excel = Excel.createExcel();
    final sheet = excel.sheets[excel.getDefaultSheet()]!;
    sheet.appendRow(['m_mst_gepd', 'NameGEPD', 'm_mst_epd', 'NameEPD', 'm_branch_id', 'm_name']);
    for (final r in data) {
      sheet.appendRow([
        (r['m_mst_gepd'] ?? '') as String,
        (r['NameGEPD'] ?? '') as String,
        (r['m_mst_epd'] ?? '') as String,
        (r['NameEPD'] ?? '') as String,
        (r['m_branch_id'] ?? '') as String,
        (r['m_name'] ?? '') as String,
      ]);
    }
    final bytes = Uint8List.fromList(excel.save()!);
    try {
      final savedPath = await FileSaver.instance.saveAs(
        name: 'hierarchy_report',
        bytes: bytes,
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(savedPath != null && savedPath.isNotEmpty ? 'Saved to: $savedPath' : 'Save cancelled.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    }
  }

  Future<void> _resetData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset data'),
        content: const Text('Restore employees/managers to initial seed?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirm == true) {
      await AppDatabase.instance.resetEmployeesToSeed();
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data reset to initial seed.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<Map<String, Object?>>>(
        future: _rows,
        builder: (context, snapshot) {
          final loading = snapshot.connectionState != ConnectionState.done;
          final error = snapshot.hasError ? snapshot.error.toString() : null;
          final rows = snapshot.data ?? const <Map<String, Object?>>[];
          final screenWidth = MediaQuery.of(context).size.width;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Scrollbar(
              controller: _vCtrl,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _vCtrl,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: loading ? null : _resetData,
                          icon: const Icon(Icons.restore),
                          label: const Text('Reset Data'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: loading ? null : _exportExcel,
                          icon: const Icon(Icons.download),
                          label: const Text('Export Excel'),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (loading) const LinearProgressIndicator(),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(error, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 8),

                    // Dual-axis scrollable DataTable
                    rows.isEmpty
                        ? const SizedBox(
                            height: 240,
                            child: Center(child: Text('No data')),
                          )
                        : Scrollbar(
                            controller: _hCtrl,
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              controller: _hCtrl,
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minWidth: screenWidth),
                                child: SingleChildScrollView(
                                  child: DataTable(
                                    columns: const [
                                      DataColumn(label: Text('m_mst_gepd')),
                                      DataColumn(label: Text('NameGEPD')),
                                      DataColumn(label: Text('m_mst_epd')),
                                      DataColumn(label: Text('NameEPD')),
                                      DataColumn(label: Text('m_branch_id')),
                                      DataColumn(label: Text('m_name')),
                                    ],
                                    rows: rows
                                        .map(
                                          (r) => DataRow(
                                            cells: [
                                              DataCell(Text((r['m_mst_gepd'] ?? '') as String)),
                                              DataCell(Text((r['NameGEPD'] ?? '') as String)),
                                              DataCell(Text((r['m_mst_epd'] ?? '') as String)),
                                              DataCell(Text((r['NameEPD'] ?? '') as String)),
                                              DataCell(Text((r['m_branch_id'] ?? '') as String)),
                                              DataCell(Text((r['m_name'] ?? '') as String)),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}