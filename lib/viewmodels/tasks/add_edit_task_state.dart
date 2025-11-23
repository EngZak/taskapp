class AddEditTaskState {
  bool saving;
  bool success;
  String? error;

  AddEditTaskState({
    required this.saving,
    required this.success,
    required this.error,
  });

  factory AddEditTaskState.initial() => AddEditTaskState(
    saving: false,
    success: false,
    error: null,
  );

  AddEditTaskState copyWith({
    bool? saving,
    bool? success,
    String? error,
  }) {
    return AddEditTaskState(
      saving: saving ?? this.saving,
      success: success ?? this.success,
      error: error,
    );
  }
}
