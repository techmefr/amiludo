import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Workspace/domain/gateways/workspace_gateway.dart';

class SaveTableTimersUseCase {
  SaveTableTimersUseCase(this._workspace);
  final WorkspaceGateway _workspace;
  Future<void> call(TableTimers timers) =>
      _workspace.save(_workspace.current.copyWith(tableTimers: timers));
}
