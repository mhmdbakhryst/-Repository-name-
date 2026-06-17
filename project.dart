class Project {
  final int? id;
  final String name;
  final String activity;
  final String address;
  final String phone;
  final String? logoPath;
  final String templateColor;
  final String templateStyle;
  final DateTime createdAt;

  Project({
    this.id,
    required this.name,
    required this.activity,
    required this.address,
    required this.phone,
    this.logoPath,
    this.templateColor = 'blue',
    this.templateStyle = 'classic',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'activity': activity,
      'address': address,
      'phone': phone,
      'logo_path': logoPath,
      'template_color': templateColor,
      'template_style': templateStyle,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'],
      name: map['name'],
      activity: map['activity'],
      address: map['address'],
      phone: map['phone'],
      logoPath: map['logo_path'],
      templateColor: map['template_color'] ?? 'blue',
      templateStyle: map['template_style'] ?? 'classic',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Project copyWith({
    int? id,
    String? name,
    String? activity,
    String? address,
    String? phone,
    String? logoPath,
    String? templateColor,
    String? templateStyle,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      activity: activity ?? this.activity,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      logoPath: logoPath ?? this.logoPath,
      templateColor: templateColor ?? this.templateColor,
      templateStyle: templateStyle ?? this.templateStyle,
      createdAt: createdAt,
    );
  }
}
