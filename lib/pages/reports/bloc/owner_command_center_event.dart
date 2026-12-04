import 'package:equatable/equatable.dart';

/// Events for [OwnerCommandCenterBloc].
sealed class OwnerCommandCenterEvent extends Equatable {
  const OwnerCommandCenterEvent();

  @override
  List<Object?> get props => [];
}

class OwnerCommandCenterStarted extends OwnerCommandCenterEvent {
  const OwnerCommandCenterStarted({
    this.branchId,
    required this.isSupervisor,
  });

  final String? branchId;
  final bool isSupervisor;

  @override
  List<Object?> get props => [branchId, isSupervisor];
}

class OwnerCommandCenterRefreshed extends OwnerCommandCenterEvent {
  const OwnerCommandCenterRefreshed();
}

class OwnerCommandCenterBranchChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterBranchChanged(this.branchId);

  final String? branchId;

  @override
  List<Object?> get props => [branchId];
}

class OwnerCommandCenterPeriodChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterPeriodChanged({
    required this.period,
    this.startDate,
    this.endDate,
  });

  final String period;
  final String? startDate;
  final String? endDate;

  @override
  List<Object?> get props => [period, startDate, endDate];
}

class OwnerCommandCenterMinAgeDaysChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterMinAgeDaysChanged(this.minAgeDays);

  final int minAgeDays;

  @override
  List<Object?> get props => [minAgeDays];
}

class OwnerCommandCenterAgingPageChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterAgingPageChanged(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

class OwnerCommandCenterAtRiskPageChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterAtRiskPageChanged(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

class OwnerCommandCenterSupplierPageChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterSupplierPageChanged(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

class OwnerCommandCenterAuditEventTypeChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterAuditEventTypeChanged(this.eventType);

  final String? eventType;

  @override
  List<Object?> get props => [eventType];
}

class OwnerCommandCenterAuditPageChanged extends OwnerCommandCenterEvent {
  const OwnerCommandCenterAuditPageChanged(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

class OwnerCommandCenterErrorCleared extends OwnerCommandCenterEvent {
  const OwnerCommandCenterErrorCleared();
}
