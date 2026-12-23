# Chatterbox

A messenger for plans that actually get made: chats, polls, places and scheduled messages in one place.

## Features

**Messaging**
- Direct and group chats with read receipts, typing state, replies, mentions and reactions
- Edit within 15 minutes and delete for everyone within an hour; delete for yourself with undo
- Polls with single or several answers that the author can close
- Photos, places and contact cards; forward to up to five chats; pin a message to the top of a chat
- Drafts, disappearing messages (one hour to 90 days) and scheduled messages

**Finding things**
- Search across every chat with filters for photos, places, polls, stars and your own messages; results open at the message
- Starred messages, shared photos and places per chat, message info with per-person reactions
- Activity inbox for mentions, replies and reactions

**People and groups**
- Contacts with favourites, private nicknames and notes, groups in common
- Groups with a description, admins, member management and automatic hand-over when the last admin leaves
- Pin, archive (swipe), mute for a period, mark as unread

**Safety**
- Message requests: strangers wait outside the main list and do not see whether you read them
- Block, mute and report people, groups or single messages; review and undo everything in Safety

**Preferences**
- Message text size, double-tap reaction, read receipts, message requests, default message lifetime, light and dark mode

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_chats.png" alt="Chats" width="200"><br><sub>Chats</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_direct_chat.png" alt="Direct chat" width="200"><br><sub>Direct chat</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_group_chat.png" alt="Group chat" width="200"><br><sub>Group chat</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_message_actions.png" alt="Message actions" width="200"><br><sub>Message actions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_message_info.png" alt="Message info" width="200"><br><sub>Message info</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_forward.png" alt="Forward" width="200"><br><sub>Forward</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_new_poll.png" alt="New poll" width="200"><br><sub>New poll</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_schedule_message.png" alt="Schedule message" width="200"><br><sub>Schedule message</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_photo_library.png" alt="Photo library" width="200"><br><sub>Photo library</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_photo.png" alt="Photo" width="200"><br><sub>Photo</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_group_info.png" alt="Group info" width="200"><br><sub>Group info</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_shared_media.png" alt="Shared media" width="200"><br><sub>Shared media</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_new_group.png" alt="New group" width="200"><br><sub>New group</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_requests.png" alt="Requests" width="200"><br><sub>Requests</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_request_decision.png" alt="Request decision" width="200"><br><sub>Request decision</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_people.png" alt="People" width="200"><br><sub>People</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_contact.png" alt="Contact" width="200"><br><sub>Contact</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_new_contact.png" alt="New contact" width="200"><br><sub>New contact</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_you.png" alt="You" width="200"><br><sub>You</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_starred.png" alt="Starred" width="200"><br><sub>Starred</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_scheduled.png" alt="Scheduled" width="200"><br><sub>Scheduled</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_report.png" alt="Report" width="200"><br><sub>Report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_safety.png" alt="Safety" width="200"><br><sub>Safety</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_chat_dark.png" alt="Chat dark" width="200"><br><sub>Chat dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_chats_dark.png" alt="Chats dark" width="200"><br><sub>Chats dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you).

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         messages, polls, groups, search, activity, scheduling and safety rules
  data/           JSON mappers and demo records
  presentation/
    cubits/       messenger, scheduler, chat settings
    pages/        one file per screen
    safety/       block, mute and report flows
    widgets/      bubbles, composer, chat rows, artwork
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/contacts` | `id, name, handle, about, nickname, note, isOnline, lastSeen, isFavorite, isSaved` |
| `/conversations` | `id, memberIds, isGroup, title, description, adminIds, messages, isPinned, isArchived, isRequest, isMarkedUnread, hasLeft, draft, disappearAfterMinutes, pinnedMessageId` |
| `messages` (nested) | `id, authorId, sentAt, text, status, reactions, replyToId, editedAt, expiresAt, attachment, poll, isDeleted, isStarred, isForwarded, isSystem` |
| `/scheduled` | `id, chatId, text, sendAt` |
| `/safety` | `id, kind (block, mute, report), targetId, targetName, createdAt, until, reason, note` |

The signed-in user has the id `me` inside conversations. Each collection supports `GET`, `POST`,
`PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens
every screen on two phone sizes.

## Limitations

- Other people are simulated: receipts, typing and answers are scripted on the device.
- There is no push service. Scheduled messages go out while the app is open, or the next time it opens.
- Photos come from a painted demo library, and places from a fixed list. The camera, gallery and GPS are not used.
- Reports are stored but nobody reviews them. There is no end-to-end encryption and there are no calls.
