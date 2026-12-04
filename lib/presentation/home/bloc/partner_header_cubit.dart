import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth_failure.dart';
import '../../../domain/entities/worker_status.dart';
import '../../../domain/usecases/get_worker_profile.dart';

part 'partner_header_cubit.freezed.dart';

/// Who is signed in, for the Home brand card: name, home area, and where they
/// stand with ops.
///
/// A failed read is not an error the card shows — it falls back to a greeting
/// with no name. The one failure that matters is [AuthFailure.sessionExpired],
/// which the shell turns into a trip to login.
@freezed
abstract class PartnerHeaderState with _$PartnerHeaderState {
  const factory PartnerHeaderState({
    @Default(true) bool loading,

    /// Trimmed, and null rather than empty — the server sends `null` before
    /// onboarding sets it.
    String? name,

    /// Server-supplied label for the home area. Null before onboarding.
    String? areaLabel,

    /// Null until the profile has been read. The server's value, rendered as
    /// sent — an unknown status is never shown as verified.
    WorkerStatus? status,

    AuthFailure? failure,
  }) = _PartnerHeaderState;
}

@injectable
class PartnerHeaderCubit extends Cubit<PartnerHeaderState> {
  PartnerHeaderCubit(this._getProfile) : super(const PartnerHeaderState());

  final GetWorkerProfile _getProfile;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failure: null));
    try {
      final profile = await _getProfile();
      if (isClosed) return;
      emit(
        PartnerHeaderState(
          loading: false,
          name: _blankToNull(profile.name),
          areaLabel: _blankToNull(profile.homeAreaLabel),
          status: profile.status,
        ),
      );
    } on AuthException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: error.failure));
    }
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
