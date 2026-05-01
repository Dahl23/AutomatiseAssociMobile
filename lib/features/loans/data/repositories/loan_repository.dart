import 'package:hive/hive.dart';

import '../../domain/entities/loan.dart';
import '../../domain/entities/repayment.dart';
import '../models/loan_model.dart';
import '../models/repayment_model.dart';

class LoanRepository {
  const LoanRepository({required Box loansBox, required Box repaymentsBox})
    : _loansBox = loansBox,
      _repaymentsBox = repaymentsBox;

  final Box _loansBox;
  final Box _repaymentsBox;

  List<Loan> getLoans() {
    final loans = _loansBox.values
        .map((value) => LoanModel.fromMap(_readMap(value)))
        .toList();
    loans.sort((a, b) => b.date.compareTo(a.date));
    return loans;
  }

  List<Loan> getLoansByMember(String memberId) {
    return getLoans().where((loan) => loan.memberId == memberId).toList();
  }

  Future<void> saveLoan(Loan loan) {
    return _loansBox.put(loan.id, LoanModel.fromEntity(loan).toMap());
  }

  Future<void> deleteLoan(String loanId) async {
    await _loansBox.delete(loanId);
    await deleteRepaymentsByLoan(loanId);
  }

  List<Repayment> getRepayments() {
    final repayments = _repaymentsBox.values
        .map((value) => RepaymentModel.fromMap(_readMap(value)))
        .toList();
    repayments.sort((a, b) => b.date.compareTo(a.date));
    return repayments;
  }

  List<Repayment> getRepaymentsByLoan(String loanId) {
    return getRepayments()
        .where((repayment) => repayment.loanId == loanId)
        .toList();
  }

  Future<void> saveRepayment(Repayment repayment) {
    return _repaymentsBox.put(
      repayment.id,
      RepaymentModel.fromEntity(repayment).toMap(),
    );
  }

  Future<void> deleteRepayment(String repaymentId) {
    return _repaymentsBox.delete(repaymentId);
  }

  Future<void> deleteRepaymentsByLoan(String loanId) async {
    final ids = getRepaymentsByLoan(loanId).map((repayment) => repayment.id);
    await Future.wait(ids.map(_repaymentsBox.delete));
  }

  Future<void> deleteByMember(String memberId) async {
    final loans = getLoansByMember(memberId);
    await Future.wait(loans.map((loan) => deleteLoan(loan.id)));
  }

  Map<String, dynamic> _readMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }
}
