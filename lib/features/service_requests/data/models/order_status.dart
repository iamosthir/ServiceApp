/// Service-request lifecycle states as the Hirfli backend serialises
/// them. The API returns lowercase snake_case strings — keep [apiValue]
/// in sync with the `status` enum on the Laravel side.
///
/// Flow:
/// pending → accepted → on_the_way → arrived → in_progress → completed
///        ↘ rejected
///        ↘ cancelled  (any pre-completed step)
enum OrderStatus {
  pending,
  accepted,
  onTheWay,
  arrived,
  inProgress,
  completed,
  cancelled,
  rejected;

  String get apiValue => switch (this) {
        OrderStatus.pending => 'pending',
        OrderStatus.accepted => 'accepted',
        OrderStatus.onTheWay => 'on_the_way',
        OrderStatus.arrived => 'arrived',
        OrderStatus.inProgress => 'in_progress',
        OrderStatus.completed => 'completed',
        OrderStatus.cancelled => 'cancelled',
        OrderStatus.rejected => 'rejected',
      };

  static OrderStatus? tryParse(String? value) {
    return switch (value) {
      'pending' => OrderStatus.pending,
      'accepted' => OrderStatus.accepted,
      'on_the_way' => OrderStatus.onTheWay,
      'arrived' => OrderStatus.arrived,
      'in_progress' => OrderStatus.inProgress,
      'completed' => OrderStatus.completed,
      'cancelled' => OrderStatus.cancelled,
      'rejected' => OrderStatus.rejected,
      _ => null,
    };
  }

  /// True when the order is still in flight (post-acceptance, pre-completion).
  bool get isActive => switch (this) {
        OrderStatus.accepted ||
        OrderStatus.onTheWay ||
        OrderStatus.arrived ||
        OrderStatus.inProgress =>
          true,
        _ => false,
      };

  /// True when the order has reached a terminal state.
  bool get isFinal => switch (this) {
        OrderStatus.completed ||
        OrderStatus.cancelled ||
        OrderStatus.rejected =>
          true,
        _ => false,
      };

  bool get isPending => this == OrderStatus.pending;
  bool get isCompleted => this == OrderStatus.completed;
  bool get isCancelled => this == OrderStatus.cancelled;
  bool get isRejected => this == OrderStatus.rejected;
}
