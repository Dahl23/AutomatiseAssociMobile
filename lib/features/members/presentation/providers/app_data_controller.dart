import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../attendance/data/repositories/attendance_repository.dart';
import '../../../attendance/domain/entities/attendance.dart';
import '../../../contributions/data/repositories/contribution_repository.dart';
import '../../../contributions/domain/entities/contribution.dart';
import '../../../fines/data/repositories/fine_repository.dart';
import '../../../fines/domain/entities/fine.dart';
import '../../../loans/data/repositories/loan_repository.dart';
import '../../../loans/domain/entities/loan.dart';
import '../../../loans/domain/entities/repayment.dart';
import '../../../meetings/data/repositories/meeting_repository.dart';
import '../../../meetings/domain/entities/meeting.dart';
import '../../data/repositories/member_repository.dart';
import '../../domain/entities/member.dart';

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  return MemberRepository(ref.watch(appLocalDatabaseProvider).membersBox);
});

final contributionRepositoryProvider = Provider<ContributionRepository>((ref) {
  return ContributionRepository(
    ref.watch(appLocalDatabaseProvider).contributionsBox,
  );
});

final loanRepositoryProvider = Provider<LoanRepository>((ref) {
  final database = ref.watch(appLocalDatabaseProvider);
  return LoanRepository(
    loansBox: database.loansBox,
    repaymentsBox: database.repaymentsBox,
  );
});

final meetingRepositoryProvider = Provider<MeetingRepository>((ref) {
  return MeetingRepository(ref.watch(appLocalDatabaseProvider).meetingsBox);
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(
    ref.watch(appLocalDatabaseProvider).attendancesBox,
  );
});

final fineRepositoryProvider = Provider<FineRepository>((ref) {
  return FineRepository(ref.watch(appLocalDatabaseProvider).finesBox);
});

final appDataControllerProvider = ChangeNotifierProvider<AppDataController>((
  ref,
) {
  final controller = AppDataController(
    membersRepository: ref.watch(memberRepositoryProvider),
    contributionsRepository: ref.watch(contributionRepositoryProvider),
    loanRepository: ref.watch(loanRepositoryProvider),
    meetingRepository: ref.watch(meetingRepositoryProvider),
    attendanceRepository: ref.watch(attendanceRepositoryProvider),
    fineRepository: ref.watch(fineRepositoryProvider),
  );
  controller.load();
  return controller;
});

class AppDataController extends ChangeNotifier {
  AppDataController({
    required MemberRepository membersRepository,
    required ContributionRepository contributionsRepository,
    required LoanRepository loanRepository,
    required MeetingRepository meetingRepository,
    required AttendanceRepository attendanceRepository,
    required FineRepository fineRepository,
    IdGenerator? idGenerator,
  }) : _membersRepository = membersRepository,
       _contributionsRepository = contributionsRepository,
       _loanRepository = loanRepository,
       _meetingRepository = meetingRepository,
       _attendanceRepository = attendanceRepository,
       _fineRepository = fineRepository,
       _idGenerator = idGenerator ?? IdGenerator();

  final MemberRepository _membersRepository;
  final ContributionRepository _contributionsRepository;
  final LoanRepository _loanRepository;
  final MeetingRepository _meetingRepository;
  final AttendanceRepository _attendanceRepository;
  final FineRepository _fineRepository;
  final IdGenerator _idGenerator;

  bool _isLoading = true;
  List<Member> _members = const [];
  List<Contribution> _contributions = const [];
  List<Loan> _loans = const [];
  List<Repayment> _repayments = const [];
  List<Meeting> _meetings = const [];
  List<Attendance> _attendances = const [];
  List<Fine> _fines = const [];

  bool get isLoading => _isLoading;
  List<Member> get members => _members;
  List<Contribution> get contributions => _contributions;
  List<Loan> get loans => _loans;
  List<Repayment> get repayments => _repayments;
  List<Meeting> get meetings => _meetings;
  List<Attendance> get attendances => _attendances;
  List<Fine> get fines => _fines;

  double get totalContributions {
    return _contributions.fold(0, (total, item) => total + item.amount);
  }

  double get totalLoaned {
    return _loans.fold(0, (total, item) => total + item.amount);
  }

  double get totalRepaid {
    return _repayments.fold(0, (total, item) => total + item.amount);
  }

  double get totalFinesPaid {
    return _fines
        .where((fine) => fine.isPaid)
        .fold(0, (total, item) => total + item.amount);
  }

  double get totalFinesUnpaid {
    return _fines
        .where((fine) => !fine.isPaid)
        .fold(0, (total, item) => total + item.amount);
  }

  int get absenceCount {
    return _attendances
        .where((attendance) => attendance.status == AttendanceStatus.absent)
        .length;
  }

  int get lateCount {
    return _attendances
        .where((attendance) => attendance.status == AttendanceStatus.late)
        .length;
  }

  double get outstandingLoans {
    return _loans.fold(0, (total, loan) => total + remainingForLoan(loan.id));
  }

  double get estimatedCash {
    return totalContributions + totalFinesPaid - totalLoaned + totalRepaid;
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _members = _membersRepository.getAll();
    _contributions = _contributionsRepository.getAll();
    _loans = _loanRepository.getLoans();
    _repayments = _loanRepository.getRepayments();
    _meetings = _meetingRepository.getAll();
    _attendances = _attendanceRepository.getAll();
    _fines = _fineRepository.getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addMember({
    required String name,
    required String phone,
    required DateTime createdAt,
    String? photoPath,
  }) async {
    final member = Member(
      id: _idGenerator.next(),
      name: name.trim(),
      phone: phone.trim(),
      createdAt: createdAt,
      photoPath: photoPath,
    );
    await _membersRepository.save(member);
    await load();
  }

  Future<void> updateMember(Member member) async {
    await _membersRepository.save(member);
    await load();
  }

  Future<void> deleteMember(String memberId) async {
    await _contributionsRepository.deleteByMember(memberId);
    await _loanRepository.deleteByMember(memberId);
    await _attendanceRepository.deleteByMember(memberId);
    await _fineRepository.deleteByMember(memberId);
    await _membersRepository.delete(memberId);
    await load();
  }

  Future<void> addContribution({
    required String memberId,
    required double amount,
    required DateTime date,
    String? comment,
  }) async {
    _ensurePositiveAmount(amount);
    final contribution = Contribution(
      id: _idGenerator.next(),
      memberId: memberId,
      amount: amount,
      date: date,
      comment: _blankToNull(comment),
    );
    await _contributionsRepository.save(contribution);
    await load();
  }

  Future<void> updateContribution(Contribution contribution) async {
    _ensurePositiveAmount(contribution.amount);
    await _contributionsRepository.save(contribution);
    await load();
  }

  Future<void> deleteContribution(String contributionId) async {
    await _contributionsRepository.delete(contributionId);
    await load();
  }

  Future<void> addLoan({
    required String memberId,
    required double amount,
    required DateTime date,
    int? durationMonths,
    String? comment,
  }) async {
    _ensurePositiveAmount(amount);
    final loan = Loan(
      id: _idGenerator.next(),
      memberId: memberId,
      amount: amount,
      date: date,
      status: LoanStatus.inProgress,
      durationMonths: durationMonths,
      comment: _blankToNull(comment),
    );
    await _loanRepository.saveLoan(loan);
    await load();
  }

  Future<void> updateLoan(Loan loan) async {
    _ensurePositiveAmount(loan.amount);
    final status = _statusForLoan(loan, _repaymentsForLoanFromCache(loan.id));
    await _loanRepository.saveLoan(loan.copyWith(status: status));
    await load();
  }

  Future<void> deleteLoan(String loanId) async {
    await _loanRepository.deleteLoan(loanId);
    await load();
  }

  Future<void> addRepayment({
    required String loanId,
    required double amount,
    required DateTime date,
  }) async {
    _ensurePositiveAmount(amount);
    final loan = loanById(loanId);
    if (loan == null) {
      throw const AppException('Credit introuvable.');
    }

    final remaining = remainingForLoan(loanId);
    if (amount > remaining) {
      throw const AppException('Le remboursement depasse le solde restant.');
    }

    final repayment = Repayment(
      id: _idGenerator.next(),
      loanId: loanId,
      amount: amount,
      date: date,
    );
    await _loanRepository.saveRepayment(repayment);
    await _refreshLoanStatus(loan);
    await load();
  }

  Future<void> deleteRepayment(Repayment repayment) async {
    await _loanRepository.deleteRepayment(repayment.id);
    final loan = loanById(repayment.loanId);
    if (loan != null) {
      await _refreshLoanStatus(loan);
    }
    await load();
  }

  Future<void> addMeeting({
    required DateTime date,
    String expectedTime = '12:00',
  }) async {
    final meeting = Meeting(
      id: _idGenerator.next(),
      date: date,
      expectedTime: expectedTime.trim().isEmpty ? '12:00' : expectedTime.trim(),
    );
    await _meetingRepository.save(meeting);
    await load();
  }

  Future<void> updateMeeting(Meeting meeting) async {
    await _meetingRepository.save(meeting);
    await load();
  }

  Future<void> deleteMeeting(String meetingId) async {
    await _attendanceRepository.deleteByMeeting(meetingId);
    await _fineRepository.deleteByMeeting(meetingId);
    await _meetingRepository.delete(meetingId);
    await load();
  }

  Future<void> validateAttendance({
    required Meeting meeting,
    required List<AttendanceInput> inputs,
  }) async {
    if (inputs.isEmpty) {
      throw const AppException('Aucun membre a valider.');
    }

    final existingAttendances = attendancesForMeeting(meeting.id);
    final existingIds = {
      for (final attendance in existingAttendances)
        attendance.memberId: attendance.id,
    };
    final existingPaidFines = {
      for (final fine in finesForMeeting(meeting.id))
        '${fine.memberId}:${fine.type.storageValue}': fine.isPaid,
    };

    await _attendanceRepository.deleteByMeeting(meeting.id);
    await _fineRepository.deleteByMeeting(meeting.id);

    final attendances = inputs.map((input) {
      return Attendance(
        id: existingIds[input.memberId] ?? _idGenerator.next(),
        memberId: input.memberId,
        meetingId: meeting.id,
        status: input.status,
        contributed: input.contributed,
      );
    }).toList();

    final fines = <Fine>[];
    for (final input in inputs) {
      final type = switch (input.status) {
        AttendanceStatus.late => FineType.late,
        AttendanceStatus.absent => FineType.absence,
        AttendanceStatus.present => null,
      };
      if (type == null) {
        continue;
      }

      final amount = type == FineType.late
          ? Fine.lateAmount
          : Fine.absenceAmount;
      final key = '${input.memberId}:${type.storageValue}';
      fines.add(
        Fine(
          id: _idGenerator.next(),
          memberId: input.memberId,
          meetingId: meeting.id,
          type: type,
          amount: amount,
          date: meeting.date,
          isPaid: existingPaidFines[key] ?? false,
        ),
      );
    }

    await _attendanceRepository.saveAll(attendances);
    if (fines.isNotEmpty) {
      await _fineRepository.saveAll(fines);
    }
    await load();
  }

  Future<void> markFinePaid(String fineId, {required bool isPaid}) async {
    final fine = fineById(fineId);
    if (fine == null) {
      throw const AppException('Amende introuvable.');
    }
    await _fineRepository.save(fine.copyWith(isPaid: isPaid));
    await load();
  }

  Member? memberById(String id) {
    for (final member in _members) {
      if (member.id == id) {
        return member;
      }
    }
    return null;
  }

  Loan? loanById(String id) {
    for (final loan in _loans) {
      if (loan.id == id) {
        return loan;
      }
    }
    return null;
  }

  Meeting? meetingById(String id) {
    for (final meeting in _meetings) {
      if (meeting.id == id) {
        return meeting;
      }
    }
    return null;
  }

  Fine? fineById(String id) {
    for (final fine in _fines) {
      if (fine.id == id) {
        return fine;
      }
    }
    return null;
  }

  String memberName(String memberId) {
    return memberById(memberId)?.name ?? 'Membre supprime';
  }

  List<Contribution> contributionsForMember(String memberId) {
    return _contributions
        .where((contribution) => contribution.memberId == memberId)
        .toList();
  }

  List<Loan> loansForMember(String memberId) {
    return _loans.where((loan) => loan.memberId == memberId).toList();
  }

  List<Repayment> repaymentsForLoan(String loanId) {
    return _repaymentsForLoanFromCache(loanId);
  }

  List<Repayment> repaymentsForMember(String memberId) {
    final loanIds = loansForMember(memberId).map((loan) => loan.id).toSet();
    return _repayments
        .where((repayment) => loanIds.contains(repayment.loanId))
        .toList();
  }

  List<Attendance> attendancesForMeeting(String meetingId) {
    final result = _attendances
        .where((attendance) => attendance.meetingId == meetingId)
        .toList();
    result.sort(
      (a, b) => memberName(a.memberId).compareTo(memberName(b.memberId)),
    );
    return result;
  }

  List<Attendance> attendancesForMember(String memberId) {
    return _attendances
        .where((attendance) => attendance.memberId == memberId)
        .toList();
  }

  List<Fine> finesForMeeting(String meetingId) {
    return _fines.where((fine) => fine.meetingId == meetingId).toList();
  }

  List<Fine> finesForMember(String memberId) {
    return _fines.where((fine) => fine.memberId == memberId).toList();
  }

  double totalFinesForMember(String memberId) {
    return finesForMember(
      memberId,
    ).fold(0, (total, item) => total + item.amount);
  }

  double paidFinesForMember(String memberId) {
    return finesForMember(memberId)
        .where((fine) => fine.isPaid)
        .fold(0, (total, item) => total + item.amount);
  }

  double unpaidFinesForMember(String memberId) {
    return finesForMember(memberId)
        .where((fine) => !fine.isPaid)
        .fold(0, (total, item) => total + item.amount);
  }

  int absenceCountForMember(String memberId) {
    return attendancesForMember(memberId)
        .where((attendance) => attendance.status == AttendanceStatus.absent)
        .length;
  }

  int lateCountForMember(String memberId) {
    return attendancesForMember(
      memberId,
    ).where((attendance) => attendance.status == AttendanceStatus.late).length;
  }

  double totalContributedForMember(String memberId) {
    return contributionsForMember(
      memberId,
    ).fold(0, (total, item) => total + item.amount);
  }

  double totalBorrowedForMember(String memberId) {
    return loansForMember(
      memberId,
    ).fold(0, (total, item) => total + item.amount);
  }

  double totalRepaidForMember(String memberId) {
    return repaymentsForMember(
      memberId,
    ).fold(0, (total, item) => total + item.amount);
  }

  double remainingForMember(String memberId) {
    return loansForMember(
      memberId,
    ).fold(0, (total, loan) => total + remainingForLoan(loan.id));
  }

  double remainingForLoan(String loanId) {
    final loan = loanById(loanId);
    if (loan == null) {
      return 0;
    }
    final repaid = repaymentsForLoan(
      loanId,
    ).fold(0.0, (total, repayment) => total + repayment.amount);
    final remaining = loan.amount - repaid;
    return remaining < 0 ? 0 : remaining;
  }

  List<RecentActivity> recentActivities({int limit = 8}) {
    final activities = <RecentActivity>[
      ..._contributions.map(
        (item) => RecentActivity(
          title: 'Cotisation',
          subtitle: memberName(item.memberId),
          amount: item.amount,
          date: item.date,
          kind: RecentActivityKind.contribution,
        ),
      ),
      ..._loans.map(
        (item) => RecentActivity(
          title: 'Credit',
          subtitle: memberName(item.memberId),
          amount: item.amount,
          date: item.date,
          kind: RecentActivityKind.loan,
        ),
      ),
      ..._repayments.map((item) {
        final loan = loanById(item.loanId);
        return RecentActivity(
          title: 'Remboursement',
          subtitle: loan == null
              ? 'Credit supprime'
              : memberName(loan.memberId),
          amount: item.amount,
          date: item.date,
          kind: RecentActivityKind.repayment,
        );
      }),
      ..._fines.map(
        (item) => RecentActivity(
          title: item.isPaid ? 'Amende payee' : 'Amende',
          subtitle: '${memberName(item.memberId)} - ${item.type.label}',
          amount: item.amount,
          date: item.date,
          kind: RecentActivityKind.fine,
        ),
      ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return activities.take(limit).toList();
  }

  Future<void> _refreshLoanStatus(Loan loan) async {
    final repayments = _loanRepository.getRepaymentsByLoan(loan.id);
    final status = _statusForLoan(loan, repayments);
    await _loanRepository.saveLoan(loan.copyWith(status: status));
  }

  LoanStatus _statusForLoan(Loan loan, List<Repayment> repayments) {
    final totalPaid = repayments.fold(
      0.0,
      (total, item) => total + item.amount,
    );
    return totalPaid >= loan.amount ? LoanStatus.paid : LoanStatus.inProgress;
  }

  List<Repayment> _repaymentsForLoanFromCache(String loanId) {
    return _repayments
        .where((repayment) => repayment.loanId == loanId)
        .toList();
  }

  void _ensurePositiveAmount(double amount) {
    if (amount <= 0) {
      throw const AppException('Le montant doit etre superieur a zero.');
    }
  }

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class AttendanceInput {
  const AttendanceInput({
    required this.memberId,
    required this.status,
    required this.contributed,
  });

  final String memberId;
  final AttendanceStatus status;
  final bool contributed;
}

enum RecentActivityKind { contribution, loan, repayment, fine }

class RecentActivity {
  const RecentActivity({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.kind,
  });

  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;
  final RecentActivityKind kind;
}
