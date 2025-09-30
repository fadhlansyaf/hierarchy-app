import 'package:flutter/material.dart';
import '../data/employee_dao.dart';
import '../models/employee.dart';
import '../widgets/employee_form.dart';

class CreateEmployeeScreen extends StatelessWidget {
  const CreateEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: EmployeeForm(
                  allowedPositions: const {'EPC'}, // only EPC can be created
                  onSaved: (e) async {
                    await EmployeeDao().insert(e);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('EPC created')));
                    }
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}