class Task {
  final int ID;
  String title;
  String description;
  bool completionStatus;

  Task({required this.ID,required this.title,
  this.description = '', this.completionStatus = false});

  Map<String, dynamic> toJson() => {
    'id': ID,
    'title': title,
    'description': description,
    'isCompleted': completionStatus,
    };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    ID: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    completionStatus: json['isCompleted'] ?? json['completionStatus'] ?? false,
  );

}
