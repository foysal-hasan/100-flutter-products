import '../domain/library.dart';
import '../domain/people.dart';
import '../domain/ticket.dart';

const seedMacros = [
  Macro(
    id: 'm1',
    title: 'Ask for a screenshot',
    body:
        'Hi {customer},\n\nThanks for reporting this. Could you send a '
        'screenshot of the page, including the address bar? That lets us find '
        'the exact request in our logs.\n\n{agent}',
    topic: Topic.technical,
    statusAfter: TicketStatus.pending,
    uses: 48,
  ),
  Macro(
    id: 'm2',
    title: 'Refund on its way',
    body:
        'Hi {customer},\n\nI have refunded the charge from {ticket}. It reaches '
        'your account in three to five working days.\n\nSorry for the trouble,'
        '\n{agent}',
    topic: Topic.billing,
    statusAfter: TicketStatus.solved,
    uses: 31,
  ),
  Macro(
    id: 'm3',
    title: 'Password reset steps',
    body:
        'Hi {customer},\n\nPlease open the sign-in page, choose "Forgot '
        'password" and use the address this message was sent to. The link works '
        'for one hour.\n\n{agent}',
    topic: Topic.account,
    statusAfter: TicketStatus.pending,
    uses: 67,
  ),
  Macro(
    id: 'm4',
    title: 'Passed to engineering',
    body:
        'Hi {customer},\n\nI reproduced the problem and passed it to our '
        'engineers. I will write again on {ticket} as soon as there is news.'
        '\n\n{agent}',
    topic: Topic.technical,
    uses: 22,
  ),
  Macro(
    id: 'm5',
    title: 'Thanks for the idea',
    body:
        'Hi {customer},\n\nGreat suggestion. I added your vote to the request '
        'in our roadmap and will let you know if we build it.\n\n{agent}',
    topic: Topic.feedback,
    statusAfter: TicketStatus.solved,
    uses: 19,
  ),
  Macro(
    id: 'm6',
    title: 'Checking in',
    body:
        'Hi {customer},\n\nDid the last message solve it? If I do not hear '
        'back within three days I will close {ticket}. You can reply any time '
        'to reopen it.\n\n{agent}',
    statusAfter: TicketStatus.pending,
    uses: 54,
  ),
];

List<Article> seedArticles() {
  final now = DateTime.now();
  Article article(
    int number,
    String title,
    Topic topic,
    String author,
    int days,
    int helpful,
    int unhelpful,
    String body, {
    bool published = true,
  }) => Article(
    id: 'k$number',
    title: title,
    body: body,
    topic: topic,
    authorId: author,
    updatedAt: now.subtract(Duration(days: days)),
    published: published,
    helpful: helpful,
    unhelpful: unhelpful,
  );
  return [
    article(
      1,
      'Reset a password when the email never arrives',
      Topic.account,
      'a4',
      21,
      142,
      11,
      'Check the spam folder first. Company mail filters often hold the '
          'message for a few minutes.\n\nIf nothing arrives after ten minutes, '
          'ask the customer to confirm the address on their profile. A typo in '
          'the address is the most common cause.\n\nWorkspace owners can also '
          'send a new invitation from Members, which sets a new password.',
    ),
    article(
      2,
      'Why a checkout payment fails with error 502',
      Topic.technical,
      'a2',
      6,
      58,
      4,
      'Error 502 means the payment provider did not answer in time. The card '
          'was not charged.\n\nAsk the customer to wait five minutes and try '
          'once more. Repeated attempts within a minute are blocked.\n\nIf more '
          'than one customer reports it, open an urgent ticket for the '
          'technical team.',
    ),
    article(
      3,
      'Correct the VAT number on an invoice',
      Topic.billing,
      'a3',
      48,
      77,
      9,
      'Open Billing, choose Company details and save the new VAT number. New '
          'invoices use it at once.\n\nIssued invoices cannot be edited. Create '
          'a credit note and reissue the invoice instead.',
    ),
    article(
      4,
      'Export large projects without a timeout',
      Topic.technical,
      'a2',
      204,
      33,
      21,
      'Exports over 50,000 rows run in the background. The download link '
          'arrives by email.\n\nAn export that stays at 99 percent is usually '
          'waiting for an attachment. Turn off "Include files" and start again.',
    ),
    article(
      5,
      'Add or change a workspace owner',
      Topic.account,
      'a4',
      15,
      64,
      3,
      'Owners can promote any member from Members, then Role, then Owner. '
          'A workspace can have up to five owners.\n\nThe last owner cannot '
          'leave. Promote someone else first.',
    ),
    article(
      6,
      'Switch between monthly and annual billing',
      Topic.billing,
      'a6',
      33,
      51,
      6,
      'The switch takes effect at once. Unused days of the current month are '
          'credited to the annual invoice.\n\nAnnual plans can be cancelled at '
          'any time and stay active until the end of the paid year.',
    ),
    article(
      7,
      'Verify webhook signatures and handle retries',
      Topic.technical,
      'a1',
      74,
      12,
      19,
      'Every event has an id. Store it and ignore an id you have seen before; '
          'a retry carries the same id.\n\nReturn status 200 within five '
          'seconds. Slow answers are retried up to six times.',
    ),
    article(
      8,
      'Set up single sign-on',
      Topic.account,
      'a1',
      3,
      0,
      0,
      'Draft. Covers the identity provider settings, the test connection and '
          'how to recover when the sign-in page loops.',
      published: false,
    ),
  ];
}
