class Employee {
  final int? id;
  final String code;       // e.g., BD03177, JK03320, etc.
  final String branchId;   // e.g., BDG, JKT, etc.
  final String name;
  final String currentPosition; // 'EPC' | 'EPD' | 'GEPD'
  final int managerId;

  const Employee({
    this.id,
    required this.code,
    required this.branchId,
    required this.name,
    required this.currentPosition,
    required this.managerId,
  });

  Employee copyWith({
    int? id,
    String? code,
    String? branchId,
    String? name,
    String? currentPosition,
    int? managerId,
  }) {
    return Employee(
      id: id ?? this.id,
      code: code ?? this.code,
      branchId: branchId ?? this.branchId,
      name: name ?? this.name,
      currentPosition: currentPosition ?? this.currentPosition,
      managerId: managerId ?? this.managerId,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'code': code,
    'branch_id': branchId,
    'name': name,
    'current_position': currentPosition,
    'manager_id': managerId,
  };

  static Employee fromMap(Map<String, Object?> map) => Employee(
    id: map['id'] as int?,
    code: (map['code'] as String?) ?? '',
    branchId: (map['branch_id'] as String?) ?? '',
    name: map['name'] as String,
    currentPosition: map['current_position'] as String,
    managerId: map['manager_id'] as int,
  );
}