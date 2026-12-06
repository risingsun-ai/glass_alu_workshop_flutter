import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 3.1 paginated jobs controller wrapping [GlassAluApiClient.cuttingFloor].
class CuttingJobsQueueCubit extends PaginatedResourceCubit<CuttingJobSummaryDto> {
  CuttingJobsQueueCubit(
    GlassAluApiClient client, {
    String? branchId,
    String? salesOrderId,
  }) : super(
          initialFilters: {
            if (salesOrderId != null && salesOrderId.isNotEmpty)
              'sales_order_id': salesOrderId,
          },
          fetcher: (query, filters) => client.cuttingFloor.listCuttingJobs(
            page: query,
            branchId: (filters['branch_id'] as String?) ?? branchId,
            salesOrderId: filters['sales_order_id'] as String?,
            status: filters['status'] as String?,
          ),
        );
}

class CreateCuttingJobState extends Equatable {
  const CreateCuttingJobState({
    this.materials = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.createdJobId,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<MaterialDto> materials;
  final bool isLoading;
  final bool isSubmitting;
  final String? createdJobId;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  CreateCuttingJobState copyWith({
    List<MaterialDto>? materials,
    bool? isLoading,
    bool? isSubmitting,
    String? createdJobId,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return CreateCuttingJobState(
      materials: materials ?? this.materials,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdJobId: createdJobId ?? this.createdJobId,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        materials,
        isLoading,
        isSubmitting,
        createdJobId,
        feedbackMessage,
        feedbackSeverity,
      ];
}

class CreateCuttingJobCubit extends Cubit<CreateCuttingJobState> {
  CreateCuttingJobCubit(this._client) : super(const CreateCuttingJobState());

  final GlassAluApiClient _client;

  Future<void> loadMaterials() async {
    emit(state.copyWith(isLoading: true));
    try {
      final resp = await _client.inventoryProcurement.listMaterials(
        page: const PageFilterQuery(limit: 100),
      );
      emit(state.copyWith(materials: resp.data, isLoading: false));
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
    }
  }

  Future<void> createJob(CreateJobRequest request) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final resp = await _client.cuttingFloor.createCuttingJob(request);
      final id = resp.data.jobId;
      emit(
        state.copyWith(
          isSubmitting: false,
          createdJobId: id,
          feedbackMessage: resp.message,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
    }
  }
}
