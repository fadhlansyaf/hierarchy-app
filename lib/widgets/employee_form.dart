import 'package:flutter/material.dart';
import '../data/employee_dao.dart';
import '../models/employee.dart';

class EmployeeForm extends StatefulWidget {
  final Employee? initial;
  final Future<void> Function(Employee) onSaved;
  final Set<String> allowedPositions; // e.g., {'EPC'}

  const EmployeeForm({
    super.key,
    this.initial,
    required this.onSaved,
    this.allowedPositions = const {'EPC'},
  });

  @override
  State<EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends State<EmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _branch = TextEditingController();

  late String _position; // constrained by allowedPositions
  int? _managerId;

  final _dao = EmployeeDao();
  List<Employee> _managerChoices = [];

  @override
  void initState() {
    super.initState();
    _position = widget.allowedPositions.first;
    _initFromInitial();
    _loadManagers();
  }

  void _initFromInitial() {
    final e = widget.initial;
    if (e != null) {
      _code.text = e.code;
      _name.text = e.name;
      _branch.text = e.branchId;
      _position = widget.allowedPositions.contains(e.currentPosition) ? e.currentPosition : widget.allowedPositions.first;
      _managerId = e.managerId;
    }
  }

  Future<void> _loadManagers() async {
    final list = await _dao.managersForDropdown(forPosition: _position);
    if (!mounted) return;
    setState(() => _managerChoices = list);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_position == 'GEPD') {
      // Not used in this UI, but keep logic consistent
      final e = Employee(
        code: _code.text.trim(),
        branchId: _branch.text.trim(),
        name: _name.text.trim(),
        currentPosition: _position,
        managerId: 0,
      );
      await widget.onSaved(e);
      return;
    }

    if (_managerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please choose a Manager')));
      return;
    }

    final e = Employee(
      id: widget.initial?.id,
      code: _code.text.trim(),
      branchId: _branch.text.trim(),
      name: _name.text.trim(),
      currentPosition: _position,
      managerId: _managerId!,
    );
    await widget.onSaved(e);
  }

  @override
  Widget build(BuildContext context) {
    final positionItems = widget.allowedPositions.map((p) {
      final label = p == 'EPC' ? 'EPC (Member)' : p == 'EPD' ? 'EPD (Manager)' : 'GEPD (Top Manager)';
      return DropdownMenuItem(value: p, child: Text(label));
    }).toList();

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.initial == null ? 'Create Employee' : 'Edit Employee',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _code,
              decoration: const InputDecoration(labelText: 'Code (mm_rep_id)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _branch,
              decoration: const InputDecoration(labelText: 'Branch Code (m_branch_id)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _position,
              items: positionItems,
              onChanged: (v) async {
                setState(() {
                  _position = v!;
                  _managerId = null;
                });
                await _loadManagers();
              },
              decoration: const InputDecoration(labelText: 'Position'),
            ),
            const SizedBox(height: 12),
            if (_position != 'GEPD')
              DropdownButtonFormField<int>(
                value: _managerId,
                items: _managerChoices
                    .map((m) => DropdownMenuItem(
                  value: m.id,
                  child: Text('${m.name} (${m.code}) - ${m.currentPosition}'),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _managerId = v),
                decoration: const InputDecoration(labelText: 'Manager'),
                validator: (v) => v == null ? 'Please choose a Manager' : null,
              )
            else
              const Row(
                children: [
                  Icon(Icons.info_outline, size: 18),
                  SizedBox(width: 8),
                  Expanded(child: Text('GEPD will be self-managed (manager = self).')),
                ],
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                const SizedBox(width: 8),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            )
          ],
        ),
      ),
    );
  }
}