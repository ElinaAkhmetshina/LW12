class NoteItem {
  final String id;
  final String title;
  final String dateText;
  final bool isCompleted;

  const NoteItem({
    required this.id,
    required this.title,
    required this.dateText,
    this.isCompleted = false,
  });

  factory NoteItem.create(String title) {
    final now = DateTime.now();
    return NoteItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      dateText: _formatDate(now),
    );
  }

  NoteItem copyWith({String? title, bool? isCompleted}) {
    return NoteItem(
      id: id,
      title: title ?? this.title,
      dateText: dateText,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'dateText': dateText,
    'isCompleted': isCompleted,
  };

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Untitled note',
      dateText: json['dateText']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true,
    );
  }

  static String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, ${twoDigits(d.hour)}:${twoDigits(d.minute)}';
  }
}