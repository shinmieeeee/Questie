class Subject {
  int id;
  String code;
  String name;
  int color;

  Subject(this.id, this.code, this.name, this.color);

  String get shortCode => code.length >= 2 ? code.substring(0, 2) : code;

  Map<String, dynamic> row(String uid) => {
    'id': id,
    'owner_id': uid,
    'code': code,
    'name': name,
    'color': color,
  };

  factory Subject.fromRow(Map<String, dynamic> m) => Subject(
    m['id'] as int,
    m['code'] as String,
    m['name'] as String,
    m['color'] as int,
  );
}