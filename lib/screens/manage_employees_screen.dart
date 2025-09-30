import 'package:flutter/material.dart';
import '../data/employee_dao.dart';
import '../models/employee.dart';
import '../widgets/employee_form.dart';

class ManageEmployeesScreen extends StatefulWidget {
  const ManageEmployeesScreen({super.key});

  @override
  State<ManageEmployeesScreen> createState() => _ManageEmployeesScreenState();
}

class _ManageEmployeesScreenState extends State<ManageEmployeesScreen> {
  final _dao = EmployeeDao();
  late Future<List<Employee>> _epcsFuture;
  late Future<List<Employee>> _mgrsFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _epcsFuture = _dao.epcs();
    _mgrsFuture = _dao.managers();
    setState(() {});
  }

  Future<void> _addEpc() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        child: EmployeeForm(
          allowedPositions: const {'EPC'},
          onSaved: (e) async {
            await _dao.insert(e);
            if (context.mounted) Navigator.of(context).pop(true);
          },
        ),
      ),
    );
    if (ok == true) _reload();
  }

  Future<void> _editEpc(Employee e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        child: EmployeeForm(
          initial: e,
          allowedPositions: const {'EPC'},
          onSaved: (v) async {
            await _dao.update(v.copyWith(id: e.id));
            if (context.mounted) Navigator.of(context).pop(true);
          },
        ),
      ),
    );
    if (ok == true) _reload();
  }

  Future<void> _deleteEpc(Employee e) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete EPC'),
        content: Text('Delete ${e.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _dao.delete(e.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted ${e.name}')));
        }
        _reload();
      } catch (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err.toString())));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DefaultTabController(
        length: 2,
        child: SingleChildScrollView( // page-level vertical scroll
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 32),
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Employees (EPC)'),
                    Tab(text: 'Managers (EPD & GEPD)'),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 600, // make inner views independently scrollable
                  child: TabBarView(
                    children: [
                      // --- EPC TAB (CRUD) ---
                      Column(
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text('Employees (EPC)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                              FilledButton.icon(
                                onPressed: _addEpc,
                                icon: const Icon(Icons.add),
                                label: const Text('Add EPC'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: FutureBuilder<List<Employee>>(
                              future: _epcsFuture,
                              builder: (context, snapshot) {
                                final loading = snapshot.connectionState != ConnectionState.done;
                                final items = snapshot.data ?? const <Employee>[];
                                return Column(
                                  children: [
                                    if (loading) const LinearProgressIndicator(),
                                    const SizedBox(height: 8),
                                    Expanded(
                                      child: ListView.separated(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        itemCount: items.length,
                                        separatorBuilder: (_, __) => const Divider(height: 1),
                                        itemBuilder: (context, i) {
                                          final e = items[i];
                                          return ListTile(
                                            title: Text('${e.name} (${e.code})'),
                                            subtitle: Text('EPC • mgr_id: ${e.managerId} • branch: ${e.branchId}'),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(onPressed: () => _editEpc(e), icon: const Icon(Icons.edit)),
                                                IconButton(onPressed: () => _deleteEpc(e), icon: const Icon(Icons.delete)),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      // --- MANAGERS TAB (READ-ONLY) ---
                      FutureBuilder<List<Employee>>(
                        future: _mgrsFuture,
                        builder: (context, snapshot) {
                          final loading = snapshot.connectionState != ConnectionState.done;
                          final items = snapshot.data ?? const <Employee>[];
                          return Column(
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Managers (EPD & GEPD)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(height: 8),
                              if (loading) const LinearProgressIndicator(),
                              const SizedBox(height: 8),
                              Expanded(
                                child: ListView.separated(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: items.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1),
                                  itemBuilder: (context, i) {
                                    final m = items[i];
                                    return ListTile(
                                      title: Text('${m.name} (${m.code})'),
                                      subtitle: Text('${m.currentPosition} • branch: ${m.branchId} • manager_id: ${m.managerId}'),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text('Managers are uneditable and undeletable from this screen.',
                                  style: TextStyle(color: Colors.black54)),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}