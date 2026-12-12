/// Standard result of every repository / cubit action.
class ReturnResult {
  final bool state;
  final String message;

  const ReturnResult({required this.state, required this.message});
}
