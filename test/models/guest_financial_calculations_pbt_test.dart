import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// Helper function to generate random test data
final _random = Random();

/// Generate a random guest with random payments
Guest _generateRandomGuest() {
  final id = 'test-${_random.nextInt(100000)}';
  final startDate = DateTime(
    2024,
    1 + _random.nextInt(12),
    1 + _random.nextInt(28),
  );
  
  // Generate end date 1-24 months after start
  final monthsToAdd = 1 + _random.nextInt(24);
  final endDate = DateTime(
    startDate.year + (monthsToAdd ~/ 12),
    startDate.month + (monthsToAdd % 12),
    startDate.day,
  );
  
  final monthlyRent = 500 + _random.nextDouble() * 4500; // 500-5000
  final numPayments = _random.nextInt(10); // 0-9 payments
  
  final payments = List.generate(numPayments, (index) {
    return PaymentRecord(
      id: 'payment-$id-$index',
      guestId: id,
      amount: 100 + _random.nextDouble() * 2000, // 100-2100
      paidAt: DateTime(
        startDate.year,
        startDate.month + index,
        1 + _random.nextInt(28),
      ),
      method: ['Cash', 'Bank Transfer', 'Card'][_random.nextInt(3)],
    );
  });
  
  return Guest(
    id: id,
    fullName: 'Test Guest $id',
    apartment: 'Apt ${_random.nextInt(100)}',
    phoneNumber: '${_random.nextInt(1000000000)}',
    contractStart: startDate,
    contractEnd: endDate,
    monthlyRent: monthlyRent,
    securityDeposit: 500 + _random.nextDouble() * 1500,
    payments: payments,
  );
}

/// Calculate expected contract value manually
double _calculateExpectedContractValue(DateTime start, DateTime end, double monthlyRent) {
  final yearDiff = end.year - start.year;
  final monthDiff = end.month - start.month;
  var months = yearDiff * 12 + monthDiff;
  if (end.day >= start.day) months += 1;
  return monthlyRent * (months > 0 ? months : 1);
}

/// Property-Based Testing for Guest Financial Calculations
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the guest financial calculations, running each property test
/// with 100+ iterations to ensure correctness across a wide range of inputs.

void main() {
  group('Guest Financial Calculations Property-Based Tests', () {
    /// **Feature: guest-card-crud, Property 2: Financial calculations are correct**
    /// 
    /// For any guest with payment records, the displayed total paid amount should
    /// equal the sum of all payment amounts, and the outstanding balance should
    /// equal the contract value minus total paid (or zero if fully paid).
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Total paid equals sum of all payments', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random guest with random payments
        final guest = _generateRandomGuest();

        // Property: Total paid should equal the sum of all payment amounts
        final expectedTotalPaid = guest.payments.fold<double>(
          0,
          (sum, payment) => sum + payment.amount,
        );
        
        expect(guest.totalPaid, equals(expectedTotalPaid),
            reason: 'Iteration $i: Total paid should equal sum of all payments');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Outstanding balance calculation**
    /// 
    /// Outstanding balance should be contract value minus total paid, or zero if overpaid.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Outstanding balance is contract value minus total paid', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random guest
        final guest = _generateRandomGuest();

        // Calculate expected contract value
        final contractValue = _calculateExpectedContractValue(
          guest.contractStart,
          guest.contractEnd,
          guest.monthlyRent,
        );

        // Property: Outstanding balance should be max(0, contractValue - totalPaid)
        final expectedBalance = contractValue > guest.totalPaid
            ? contractValue - guest.totalPaid
            : 0.0;
        
        expect(guest.outstandingBalance, equals(expectedBalance),
            reason: 'Iteration $i: Outstanding balance should be contract value minus total paid (or 0)');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Outstanding balance is never negative**
    /// 
    /// Even with overpayment, outstanding balance should never be negative.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Outstanding balance is never negative', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a random guest
        final guest = _generateRandomGuest();

        // Property: Outstanding balance should never be negative
        expect(guest.outstandingBalance >= 0, isTrue,
            reason: 'Iteration $i: Outstanding balance should never be negative');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Total paid with no payments is zero**
    /// 
    /// Guests with no payments should have total paid of zero.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Total paid with no payments is zero', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest with no payments
        final startDate = DateTime(2024, 1 + _random.nextInt(12), 1);
        final endDate = startDate.add(Duration(days: 30 + _random.nextInt(335)));
        
        final guest = Guest(
          id: 'test-$i',
          fullName: 'Test Guest $i',
          apartment: 'Apt $i',
          phoneNumber: '1234567890',
          contractStart: startDate,
          contractEnd: endDate,
          monthlyRent: 1000 + _random.nextDouble() * 4000,
          securityDeposit: 500,
          payments: [], // No payments
        );

        // Property: Total paid should be zero
        expect(guest.totalPaid, equals(0),
            reason: 'Iteration $i: Total paid with no payments should be zero');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Adding payment increases total paid**
    /// 
    /// Adding a payment should increase total paid by the payment amount.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Adding payment increases total paid', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest
        final guest = _generateRandomGuest();
        final originalTotalPaid = guest.totalPaid;

        // Add a new payment
        final newPaymentAmount = 100 + _random.nextDouble() * 1000;
        final newPayment = PaymentRecord(
          id: 'new-payment-$i',
          guestId: guest.id,
          amount: newPaymentAmount,
          paidAt: DateTime.now(),
          method: 'Cash',
        );

        final updatedGuest = guest.copyWith(
          payments: [...guest.payments, newPayment],
        );

        // Property: Total paid should increase by the new payment amount
        expect(updatedGuest.totalPaid, equals(originalTotalPaid + newPaymentAmount),
            reason: 'Iteration $i: Adding payment should increase total paid by payment amount');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Adding payment decreases outstanding balance**
    /// 
    /// Adding a payment should decrease outstanding balance (unless already zero).
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Adding payment decreases or maintains outstanding balance', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest
        final guest = _generateRandomGuest();
        final originalBalance = guest.outstandingBalance;

        // Add a new payment
        final newPaymentAmount = 100 + _random.nextDouble() * 1000;
        final newPayment = PaymentRecord(
          id: 'new-payment-$i',
          guestId: guest.id,
          amount: newPaymentAmount,
          paidAt: DateTime.now(),
          method: 'Cash',
        );

        final updatedGuest = guest.copyWith(
          payments: [...guest.payments, newPayment],
        );

        // Property: Outstanding balance should decrease or stay at zero
        expect(updatedGuest.outstandingBalance <= originalBalance, isTrue,
            reason: 'Iteration $i: Adding payment should decrease or maintain outstanding balance');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Zero rent means zero outstanding balance**
    /// 
    /// Guests with zero monthly rent should have zero outstanding balance.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Zero rent means zero outstanding balance', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest with zero rent
        final startDate = DateTime(2024, 1 + _random.nextInt(12), 1);
        final endDate = startDate.add(Duration(days: 30 + _random.nextInt(335)));
        
        final guest = Guest(
          id: 'test-$i',
          fullName: 'Test Guest $i',
          apartment: 'Apt $i',
          phoneNumber: '1234567890',
          contractStart: startDate,
          contractEnd: endDate,
          monthlyRent: 0, // Zero rent
          securityDeposit: 500,
          payments: [],
        );

        // Property: Outstanding balance should be zero
        expect(guest.outstandingBalance, equals(0),
            reason: 'Iteration $i: Zero rent should result in zero outstanding balance');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Full payment means zero outstanding balance**
    /// 
    /// When total paid equals contract value, outstanding balance should be zero.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Full payment means zero outstanding balance', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest
        final startDate = DateTime(2024, 1 + _random.nextInt(12), 1);
        final monthsToAdd = 1 + _random.nextInt(12);
        final endDate = DateTime(
          startDate.year,
          startDate.month + monthsToAdd,
          startDate.day,
        );
        final monthlyRent = 1000 + _random.nextDouble() * 2000;
        
        final guest = Guest(
          id: 'test-$i',
          fullName: 'Test Guest $i',
          apartment: 'Apt $i',
          phoneNumber: '1234567890',
          contractStart: startDate,
          contractEnd: endDate,
          monthlyRent: monthlyRent,
          securityDeposit: 500,
          payments: [],
        );

        // Calculate contract value
        final contractValue = _calculateExpectedContractValue(
          startDate,
          endDate,
          monthlyRent,
        );

        // Create payment equal to contract value
        final fullPayment = PaymentRecord(
          id: 'payment-$i',
          guestId: guest.id,
          amount: contractValue,
          paidAt: DateTime.now(),
          method: 'Bank Transfer',
        );

        final paidGuest = guest.copyWith(payments: [fullPayment]);

        // Property: Outstanding balance should be zero
        expect(paidGuest.outstandingBalance, equals(0),
            reason: 'Iteration $i: Full payment should result in zero outstanding balance');
      }
    });

    /// **Feature: guest-card-crud, Property 2: Overpayment results in zero outstanding balance**
    /// 
    /// When total paid exceeds contract value, outstanding balance should be zero.
    /// 
    /// **Validates: Requirements 1.4, 6.3**
    test('Property 2: Overpayment results in zero outstanding balance', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Generate a guest
        final startDate = DateTime(2024, 1 + _random.nextInt(12), 1);
        final monthsToAdd = 1 + _random.nextInt(12);
        final endDate = DateTime(
          startDate.year,
          startDate.month + monthsToAdd,
          startDate.day,
        );
        final monthlyRent = 1000 + _random.nextDouble() * 2000;
        
        final guest = Guest(
          id: 'test-$i',
          fullName: 'Test Guest $i',
          apartment: 'Apt $i',
          phoneNumber: '1234567890',
          contractStart: startDate,
          contractEnd: endDate,
          monthlyRent: monthlyRent,
          securityDeposit: 500,
          payments: [],
        );

        // Calculate contract value and overpay
        final contractValue = _calculateExpectedContractValue(
          startDate,
          endDate,
          monthlyRent,
        );
        final overpaymentAmount = contractValue + 100 + _random.nextDouble() * 1000;

        // Create overpayment
        final overpayment = PaymentRecord(
          id: 'payment-$i',
          guestId: guest.id,
          amount: overpaymentAmount,
          paidAt: DateTime.now(),
          method: 'Bank Transfer',
        );

        final overpaidGuest = guest.copyWith(payments: [overpayment]);

        // Property: Outstanding balance should be zero (not negative)
        expect(overpaidGuest.outstandingBalance, equals(0),
            reason: 'Iteration $i: Overpayment should result in zero outstanding balance');
      }
    });
  });
}
