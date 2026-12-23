import '../domain/address.dart';
import '../domain/claim.dart';

/// Local time [offset] days from today.
DateTime seedDay(int offset, [int hour = 9, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, hour, minute);
}

const seedAddresses = [
  Address(
    id: 'a1',
    name: 'Alex Morgan',
    street: '27 Juniper Lane',
    town: 'Maple Heights',
    postcode: 'MH4 2QT',
    phone: '555 0123',
    isHome: true,
  ),
  Address(
    id: 'a2',
    name: 'Marta Lindqvist',
    street: '5 Lighthouse Road',
    town: 'Coldwater',
    postcode: 'CW1 9LR',
    phone: '555 0148',
  ),
  Address(
    id: 'a3',
    name: 'Devon Achebe',
    street: '112 Mill Terrace',
    town: 'Linwood',
    postcode: 'LW2 7TE',
  ),
  Address(
    id: 'a4',
    name: 'Aunt Rosalind',
    street: '9 Orchard Close',
    town: 'Linwood',
    postcode: 'LW5 1OC',
    phone: '555 0170',
  ),
  Address(
    id: 'a5',
    name: 'Hale & Partners',
    street: '40 Exchange Square',
    town: 'Eastbrook',
    postcode: 'EB1 0XS',
    phone: '555 0199',
  ),
  Address(
    id: 'a6',
    name: 'Portside Tech returns',
    street: 'Unit 6, Dockside Park',
    town: 'Port Alder',
    postcode: 'PA8 6DP',
  ),
];

List<Claim> seedClaims() => [
  Claim(
    id: 'c1',
    shipmentId: 'p9',
    kind: ClaimKind.late,
    amountCents: 500,
    description: 'Arrived three days after the date on the label.',
    status: ClaimStatus.approved,
    createdAt: seedDay(-9, 10),
    answer: 'The delay is confirmed. The refund reaches you in five days.',
  ),
  Claim(
    id: 'c2',
    shipmentId: 'p6',
    kind: ClaimKind.damaged,
    amountCents: 4500,
    description: 'The box was crushed and two keycaps are broken.',
    status: ClaimStatus.reviewing,
    createdAt: seedDay(-1, 16, 30),
  ),
  Claim(
    id: 'c3',
    shipmentId: 'p18',
    kind: ClaimKind.damaged,
    amountCents: 2000,
    description: 'One pole was bent.',
    status: ClaimStatus.declined,
    createdAt: seedDay(-80, 12),
    answer: 'The photos do not show transport damage.',
  ),
];
