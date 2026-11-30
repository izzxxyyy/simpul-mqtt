import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The connection shown in the panels (wide layout). Not necessarily the
/// one that is connected.
final selectedConnectionIdProvider =
    NotifierProvider<SelectedConnection, int?>(SelectedConnection.new);

class SelectedConnection extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}
