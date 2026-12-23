import '../domain/people.dart';
import '../domain/ticket.dart';
import 'seed_solved_tickets.dart';
import 'ticket_script.dart';

List<Ticket> seedTickets() => [
  buildTicket(
    4826,
    0.4,
    13,
    Priority.high,
    Topic.billing,
    Channel.chat,
    '',
    'Charged for ten seats, we use six',
    [
      '0>c>Our December invoice lists ten seats. Four people left in October. '
          'Can you correct it before it is paid on Friday?',
    ],
    tags: ['invoice', 'seats'],
  ),
  buildTicket(
    4825,
    1.1,
    14,
    Priority.normal,
    Topic.account,
    Channel.web,
    '',
    'Invite link says it has expired',
    ['0>c>I invited two colleagues this morning and both links are expired.'],
    tags: ['invites'],
  ),
  buildTicket(
    4824,
    2.9,
    1,
    Priority.urgent,
    Topic.technical,
    Channel.phone,
    'a1',
    'Checkout fails with error 502',
    [
      '0>c>Every card payment has failed since this morning. We are losing '
          'orders and the shop team cannot work around it.',
      '14>r>Hi Priya, I can see the failed requests. I am working on this now '
          'and will update you within the hour.',
      '31>n>Payment provider confirms timeouts in one region. Status page says '
          'recovery in progress.',
      '96>c>Two payments went through, then it failed again. Any news?',
    ],
    tags: ['payments', 'outage'],
  ),
  buildTicket(
    4823,
    5.2,
    2,
    Priority.high,
    Topic.account,
    Channel.email,
    '',
    'Cannot reset my password',
    [
      '0>c>The reset email never arrives. I checked the spam folder too. I '
          'need the job sheets for tomorrow.',
    ],
    tags: ['login'],
  ),
  buildTicket(
    4822,
    9,
    3,
    Priority.normal,
    Topic.billing,
    Channel.email,
    'a3',
    'Invoice shows the wrong VAT number',
    [
      '0>c>Please reissue invoice 2209 with our updated VAT number.',
      '40>r>Hello Lena, happy to help. Could you confirm the new number in '
          'writing? I will then issue a credit note and a new invoice.',
      '41>p',
    ],
    tags: ['invoice', 'vat'],
  ),
  buildTicket(
    4821,
    11,
    4,
    Priority.high,
    Topic.technical,
    Channel.web,
    'a1',
    'Export stuck at 99 percent',
    [
      '0>c>The CSV export has been at 99 percent for two hours. We need it for '
          'the monthly customs report.',
      '70>r>Hi Diego, please turn off "Include files" and start the export '
          'again. Does it finish then?',
      '71>p',
      '185>c>It finished without files, thank you. But we do need the files '
          'as well.',
    ],
    tags: ['export'],
  ),
  buildTicket(
    4820,
    20,
    5,
    Priority.low,
    Topic.account,
    Channel.email,
    'a4',
    'Add a second workspace owner',
    [
      '0>c>How do I give my colleague owner access?',
      '95>r>Hi Sana, open Members, choose your colleague and set the role to '
          'Owner. A workspace can have five owners.',
    ],
  ),
  buildTicket(
    4819,
    26,
    6,
    Priority.normal,
    Topic.technical,
    Channel.email,
    'a1',
    'Webhook retries arrive twice',
    [
      '0>c>We receive each retry event two times. Our stock count is off.',
      '55>r>Hi Noah, each retry has the same event id. Could you check whether '
          'both copies carry the same id?',
      '56>p',
    ],
    tags: ['webhooks', 'api'],
  ),
  buildTicket(
    4818,
    29,
    7,
    Priority.normal,
    Topic.technical,
    Channel.chat,
    'a2',
    'Mobile app logs me out daily',
    [
      '0>c>I need to sign in every morning on Android.',
      '30>r>Hi Grace, which app version do you see under Settings?',
      '31>p',
    ],
    tags: ['android', 'login'],
  ),
  buildTicket(
    4817,
    31,
    8,
    Priority.low,
    Topic.billing,
    Channel.email,
    'a6',
    'Request for annual billing',
    [
      '0>c>Can we switch to annual billing in the middle of a month?',
      '120>r>Hi Tomas, yes. Unused days are credited to the annual invoice. '
          'Shall I switch it for you?',
    ],
  ),
  buildTicket(
    4816,
    33,
    12,
    Priority.high,
    Topic.account,
    Channel.phone,
    'a4',
    'New hires are missing from the directory',
    [
      '0>c>Nine people who started on Monday do not show up.',
      '25>r>Hi Marek, the directory sync paused after a token expired. I have '
          'restarted it.',
      '26>n>Sync token expires every 90 days. Suggest a reminder feature.',
    ],
    tags: ['sync', 'sso'],
  ),
  buildTicket(
    4815,
    46,
    11,
    Priority.low,
    Topic.feedback,
    Channel.web,
    'a5',
    'Please add a print layout',
    ['0>c>Printing a project cuts off the last column.'],
    tags: ['idea'],
  ),
  ...solvedTickets(),
];
