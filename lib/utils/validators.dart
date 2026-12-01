class Validators {
  static String? title(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Title is required';
    }
    if (value.trim().length < 3) {
      return 'Title must be at least 3 characters';
    }
    return null;
  }

  static String? body(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Note content is required';
    }
    return null;
  }
}
