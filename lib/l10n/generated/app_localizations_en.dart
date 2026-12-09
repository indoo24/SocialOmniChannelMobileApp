// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

  @override
  String get newActivityBannerTitle => 'New activity';

  @override
  String get tabChannels => 'Channels';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabSecurity => 'Security';

  @override
  String get tabAssignment => 'Routing';

  @override
  String get signOutDialogTitle => 'Sign out?';

  @override
  String get signOutDialogMessage =>
      'You will stop receiving new conversations on this device.';

  @override
  String get cancel => 'Cancel';

  @override
  String get signOut => 'Sign out';

  @override
  String get availabilitySectionTitle => 'AVAILABILITY';

  @override
  String get availabilityHint =>
      'Only ONLINE receives automatically assigned conversations.';

  @override
  String get availabilityOnline => 'Online';

  @override
  String get availabilityAway => 'Away';

  @override
  String get availabilityOnBreak => 'On break';

  @override
  String get availabilityOffline => 'Offline';

  @override
  String get organizationLabel => 'Organization';

  @override
  String visibilityLabel(String scope) {
    return 'Visibility: $scope';
  }

  @override
  String get preferencesSectionTitle => 'PREFERENCES';

  @override
  String get securitySectionTitle => 'SECURITY';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordHint => 'At least 10 characters';

  @override
  String get passwordChangedMessage => 'Password changed';

  @override
  String get updatePasswordButton => 'Update password';

  @override
  String get sessionInfoTitle => 'How your session works';

  @override
  String get sessionInfoBody =>
      'This app signs in with an httpOnly session cookie, the same credential the web client uses. Platform tokens for Meta and WhatsApp stay encrypted on the server and are never sent to this device.';

  @override
  String get noChannelsTitle => 'No channels connected';

  @override
  String get noChannelsMessage => 'No channels recorded for this customer yet.';

  @override
  String get channelStatusConnected => 'Connected';

  @override
  String get channelStatusDegraded => 'Degraded';

  @override
  String get channelStatusError => 'Error';

  @override
  String get channelStatusDisconnected => 'Disconnected';

  @override
  String get channelStatusPending => 'Pending setup';

  @override
  String channelConversationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
    );
    return '$_temp0';
  }

  @override
  String get muteChannelAction => 'Mute';

  @override
  String get unmuteChannelAction => 'Unmute';

  @override
  String get testChannelAction => 'Test';

  @override
  String get channelMutedLabel => 'Muted';

  @override
  String channelMutedByLabel(String name) {
    return 'Muted by $name';
  }

  @override
  String get hideChannelAction => 'Hide';

  @override
  String get showChannelAction => 'Show';

  @override
  String hiddenChannelsSectionTitle(int count) {
    return 'Hidden ($count)';
  }

  @override
  String get disconnectChannelAction => 'Disconnect';

  @override
  String get reconnectChannelAction => 'Reconnect';

  @override
  String get checkStatusChannelAction => 'Check status';

  @override
  String get connectAnotherNumberAction => 'Connect another number';

  @override
  String get connectAnotherAccountAction => 'Connect another account';

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String channelIdentifierLabel(String value) {
    return 'ID: $value';
  }

  @override
  String channelConnectedLabel(String when) {
    return 'Connected $when';
  }

  @override
  String channelLastActivityLabel(String when) {
    return 'Last activity $when';
  }

  @override
  String get channelNoActivityLabel => 'No activity yet';

  @override
  String disconnectChannelDialogTitle(String channel) {
    return 'Disconnect $channel?';
  }

  @override
  String get disconnectChannelDialogBody =>
      'This removes the stored credential. The conversation history stays, but no new messages can be sent or received on this channel until it\'s reconnected.';

  @override
  String channelDisconnectedSnackbar(String channel) {
    return '$channel disconnected.';
  }

  @override
  String get deleteChannelAction => 'Delete';

  @override
  String deleteChannelDialogTitle(String channel) {
    return 'Delete $channel?';
  }

  @override
  String get deleteChannelDialogBody =>
      'This will permanently remove the disconnected account from your connected channels.';

  @override
  String channelDeletedSnackbar(String channel) {
    return '$channel removed.';
  }

  @override
  String get openingBrowserMessage => 'Opening browser…';

  @override
  String get couldNotOpenBrowserError =>
      'Couldn\'t open the browser for this connection.';

  @override
  String get manageFromWebOnlyAction => 'Manage from web';

  @override
  String get manageFromWebOnlyHint =>
      'This action is only available from the web app.';

  @override
  String get updateTokenAction => 'Update token';

  @override
  String get updateTokenSheetTitle => 'Update access token';

  @override
  String get updateTokenSheetDescription =>
      'Replace this number\'s access token if it expired or was regenerated in the Meta dashboard.';

  @override
  String get otherWaysToConnectSection => 'Other ways to connect';

  @override
  String get addAnotherNumberAction => 'Add another number';

  @override
  String get addAnotherNumberHint => 'via phone number ID and access token';

  @override
  String get addAnotherNumberSheetTitle => 'Add a WhatsApp number';

  @override
  String get useInstagramTokenAction => 'Use Instagram token';

  @override
  String get useInstagramTokenSheetTitle => 'Connect with an Instagram token';

  @override
  String get useInstagramTokenSheetDescription =>
      'Paste an Instagram user token generated from Meta\'s dashboard. This attaches the account the token identifies.';

  @override
  String get manageFacebookPagesAction => 'Manage Facebook Pages';

  @override
  String get phoneNumberIdFieldLabel => 'Phone number ID';

  @override
  String get accessTokenFieldLabel => 'Access token';

  @override
  String get wabaIdFieldLabel => 'WhatsApp Business Account ID';

  @override
  String get wabaIdFieldOptionalHint =>
      'Optional — derived from the token when left blank.';

  @override
  String get instagramTokenFieldLabel => 'Instagram access token';

  @override
  String get fieldRequiredError => 'This field is required.';

  @override
  String channelConnectedSnackbar(String channel) {
    return '$channel connected.';
  }

  @override
  String get channelTokenUpdatedSnackbar => 'Access token updated.';

  @override
  String get connectAction => 'Connect';

  @override
  String get updateAction => 'Update';

  @override
  String get channelStatusNotConnected => 'Not connected';

  @override
  String get channelStatusComingSoon => 'Coming soon';

  @override
  String get connectWhatsAppAction => 'Connect WhatsApp';

  @override
  String get connectInstagramAction => 'Connect Instagram';

  @override
  String get connectTikTokAction => 'Connect TikTok';

  @override
  String get enterDetailsManuallyAction => 'Enter details manually';

  @override
  String get viaManualTokenHint => 'via phone number ID and access token';

  @override
  String get legacyViaPageHint => 'Legacy — via a linked Facebook Page';

  @override
  String get tiktokComingSoon => 'TikTok integration will be available soon.';

  @override
  String get adminOnlyConnectChannels =>
      'Only an administrator can connect channels.';

  @override
  String get channelDescWhatsApp =>
      'Receive and reply to WhatsApp messages sent to your business number.';

  @override
  String get channelDescFacebook =>
      'Receive and reply to messages sent to your Facebook Page.';

  @override
  String get channelDescInstagram =>
      'Receive and reply to DMs. Connects either through a linked Facebook Page, or directly with an Instagram Login token.';

  @override
  String get channelDescTiktok =>
      'Reply to TikTok direct messages from the shared inbox.';

  @override
  String get noConnectionTitle => 'No connection';

  @override
  String get genericErrorTitle => 'Something went wrong';

  @override
  String get genericErrorFallbackMessage => 'Please try again.';

  @override
  String get loginInvalidCredentialsError =>
      'Invalid email or password. Please check your credentials and try again.';

  @override
  String get retryButton => 'Try again';

  @override
  String get commonSave => 'Save';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonCloseSearch => 'Close search';

  @override
  String get timeNow => 'now';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navEmployees => 'Employees';

  @override
  String get navTeams => 'Teams';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navTemplates => 'Templates';

  @override
  String get navSettings => 'Settings';

  @override
  String get noAccessTitle => 'You don\'t have access';

  @override
  String noAccessMessage(String section) {
    return 'Your role does not include $section. Ask an administrator if you need it.';
  }

  @override
  String get reconnecting => 'Reconnecting…';

  @override
  String get notFoundTitle => 'Not found';

  @override
  String get notFoundMessage => 'That screen does not exist.';

  @override
  String get backToInbox => 'Back to inbox';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Use your Scenario employee account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@company.com';

  @override
  String get emailValidationError => 'Enter your email address.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordValidationError => 'Enter your password.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get searchConversationsHint => 'Search conversations...';

  @override
  String get inboxScrollToTop => 'Scroll to top';

  @override
  String get inboxLoadMoreFailed => 'Couldn\'t load more conversations';

  @override
  String get inboxNewActivity => 'New activity';

  @override
  String get filtersTooltip => 'Filters';

  @override
  String get noConversationsTitle => 'No conversations yet';

  @override
  String get noConversationsMessage =>
      'New customer messages will appear here as they arrive.';

  @override
  String get noFilterMatchesTitle => 'Nothing matches those filters';

  @override
  String get noFilterMatchesMessage => 'Try widening or clearing the filters.';

  @override
  String noSearchResultsTitle(String query) {
    return 'No results for “$query”';
  }

  @override
  String get noSearchResultsMessage =>
      'Try a different name, number or keyword.';

  @override
  String get clearSearchButton => 'Clear search';

  @override
  String get clearFiltersButton => 'Clear filters';

  @override
  String get channelsAndAccountsTitle => 'Channels & accounts';

  @override
  String get allChannelsFilter => 'All channels';

  @override
  String get channelFilterTooltip => 'Filter by channel';

  @override
  String get accountFilterTooltip => 'Filter by account';

  @override
  String accountsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String unreadMessagesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String assignedToSemantics(String name) {
    return 'Assigned to $name';
  }

  @override
  String employeeInboxBanner(String name) {
    return 'Conversations assigned to $name';
  }

  @override
  String get employeeInboxClear => 'Clear employee filter';

  @override
  String employeeInboxEmptyTitle(String name) {
    return 'No conversations assigned to $name';
  }

  @override
  String get employeeInboxEmptyMessage =>
      'Conversations assigned to this employee that you can see will appear here.';

  @override
  String get noMessagesYetPreview => 'No messages yet';

  @override
  String get unassignedBadge => 'Unassigned';

  @override
  String get youBadge => 'You';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get clearAll => 'Clear all';

  @override
  String get allFilter => 'All';

  @override
  String get mineFilter => 'Mine';

  @override
  String get openFilter => 'Open';

  @override
  String get assignmentSection => 'Assignment';

  @override
  String get assignedToMeFilter => 'Assigned to me';

  @override
  String get unassignedFilter => 'Unassigned';

  @override
  String get unreadFilter => 'Unread';

  @override
  String get statusSection => 'Status';

  @override
  String get prioritySection => 'Priority';

  @override
  String get categorySection => 'Category';

  @override
  String get channelSection => 'Channel';

  @override
  String get showResultsButton => 'Show results';

  @override
  String get statusNew => 'New';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusWaitingCustomer => 'Waiting on customer';

  @override
  String get statusWaitingInternal => 'Waiting internally';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get statusClosed => 'Closed';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityLow => 'Low';

  @override
  String get providerWhatsapp => 'WhatsApp';

  @override
  String get providerFacebook => 'Messenger';

  @override
  String get providerInstagram => 'Instagram';

  @override
  String get providerTiktok => 'TikTok';

  @override
  String get providerSandbox => 'Sandbox';

  @override
  String get actionsTitle => 'Actions';

  @override
  String get assignToMe => 'Assign to me';

  @override
  String get assignedToYouMessage => 'Assigned to you';

  @override
  String get unassignAction => 'Unassign';

  @override
  String get unassignedMessage => 'Unassigned';

  @override
  String get assignAction => 'Assign';

  @override
  String get assignSheetTitle => 'Assign';

  @override
  String get releaseToQueueAction => 'Release to the queue';

  @override
  String get releasedToQueueMessage => 'Released to the queue';

  @override
  String get assignSearchEmployeeHint => 'Search employee…';

  @override
  String assignedToEmployeeMessage(String name) {
    return 'Assigned to $name';
  }

  @override
  String get assignNoEmployeesFound => 'No employees found';

  @override
  String get assignCurrentAssigneeLabel => 'Current assignee';

  @override
  String get statusUpdatedMessage => 'Status updated';

  @override
  String get priorityUpdatedMessage => 'Priority updated';

  @override
  String get categoryUpdatedMessage => 'Category updated';

  @override
  String get categoryNoneOption => 'Uncategorized';

  @override
  String get noPermissionToChange =>
      'You do not have permission to change this conversation.';

  @override
  String get conversationHistoryAction => 'View history';

  @override
  String get conversationHistoryTitle => 'History';

  @override
  String get conversationHistoryEmpty => 'No activity recorded yet.';

  @override
  String get conversionsAction => 'Conversions';

  @override
  String get conversionsEmpty => 'Nothing reported to Meta yet.';

  @override
  String get reportConversionAction => 'Report now';

  @override
  String conversionsTruncatedNote(int shown, int total) {
    return 'Showing the most recent $shown of $total.';
  }

  @override
  String get internalNotesAction => 'Internal notes';

  @override
  String get internalNotesTitle => 'Internal notes';

  @override
  String get internalNotesEmpty => 'No internal notes yet.';

  @override
  String get internalNoteInputHint => 'Add a note for your team…';

  @override
  String get addNoteAction => 'Add note';

  @override
  String get replyTab => 'Reply';

  @override
  String get internalNoteTab => 'Internal note';

  @override
  String get templateTab => 'Template';

  @override
  String get notVisibleToCustomer => 'Not visible to customer';

  @override
  String get notSentToCustomer => 'Not sent to the customer';

  @override
  String get saveNote => 'Save note';

  @override
  String get approvedTemplate => 'Approved template';

  @override
  String get chooseTemplate => 'Choose a template…';

  @override
  String get sendTemplate => 'Send template';

  @override
  String get conversationFallbackTitle => 'Conversation';

  @override
  String get customerDetailsTooltip => 'Customer details';

  @override
  String get actionsTooltip => 'Actions';

  @override
  String get ordersTooltip => 'Orders and customer details';

  @override
  String get intelligenceTooltip => 'Conversation intelligence';

  @override
  String get followUpTooltip => 'Follow up';

  @override
  String get markFollowUpTitle => 'Follow up';

  @override
  String get editFollowUpTitle => 'Edit follow-up';

  @override
  String get followUpSwitchLabel => 'Mark as follow-up';

  @override
  String get followUpDateLabel => 'Follow-up date';

  @override
  String get noFollowUpDate => 'No date set';

  @override
  String get clearDate => 'Clear date';

  @override
  String get removeFollowUp => 'Remove follow-up';

  @override
  String get saveFollowUp => 'Save';

  @override
  String get followUpUpdatedMessage => 'Follow-up updated';

  @override
  String get followUpClearedMessage => 'Follow-up removed';

  @override
  String get selectDate => 'Select date';

  @override
  String get loadingConversation => 'Loading conversation…';

  @override
  String get noMessagesYetTitle => 'No messages yet';

  @override
  String get noMessagesYetMessage => 'This conversation has no history.';

  @override
  String get writeReplyHint => 'Write a reply…';

  @override
  String get readOnlyLabel => 'Read only';

  @override
  String get attachmentTooltip => 'Attach';

  @override
  String get attachDocumentAction => 'Document';

  @override
  String get attachFromGalleryAction => 'Photo from gallery';

  @override
  String get attachFromCameraAction => 'Take photo';

  @override
  String get removeAttachmentTooltip => 'Remove attachment';

  @override
  String get attachmentUploadingLabel => 'Uploading…';

  @override
  String uploadingAttachmentsProgress(int current, int total) {
    return 'Uploading $current of $total…';
  }

  @override
  String get attachmentLimitReached =>
      'You can attach up to 10 files per message.';

  @override
  String get attachmentPartialUploadError =>
      'Some files couldn\'t be uploaded. Please try again.';

  @override
  String get attachmentUploadFailedError =>
      'Couldn\'t upload that file. Please try again.';

  @override
  String get attachmentTooLargeError => 'That file is too large to send.';

  @override
  String get cancelUploadTooltip => 'Cancel upload';

  @override
  String get retryUploadTooltip => 'Retry upload';

  @override
  String get attachmentUploadFailedLabel => 'Upload failed';

  @override
  String get attachmentUploadedLabel => 'Uploaded';

  @override
  String attachmentUploadPercent(int percent) {
    return '$percent%';
  }

  @override
  String get attachmentPermissionDeniedError =>
      'Permission was denied. Enable it in your device settings to attach photos.';

  @override
  String get recordVoiceTooltip => 'Record a voice message';

  @override
  String recordingLabel(String duration) {
    return 'Recording $duration';
  }

  @override
  String get cancelRecordingTooltip => 'Cancel recording';

  @override
  String get stopRecordingTooltip => 'Stop and send';

  @override
  String get microphonePermissionDeniedError =>
      'Microphone access was denied. Enable it in your device settings to record a voice message.';

  @override
  String get recordingFailedError =>
      'Couldn\'t start recording. Please try again.';

  @override
  String get voiceMessageLabel => 'Voice message';

  @override
  String get voiceNoteLabel => 'Voice note';

  @override
  String get playbackSpeedTooltip => 'Playback speed';

  @override
  String get recordingText => 'Recording';

  @override
  String get playVoiceMessageTooltip => 'Play voice message';

  @override
  String get pauseVoiceMessageTooltip => 'Pause voice message';

  @override
  String get voiceMessagePlaybackFailedError =>
      'Couldn\'t play this voice message.';

  @override
  String get imageLoadFailedLabel => 'Couldn\'t load image';

  @override
  String get notDeliveredFallback => 'Not delivered.';

  @override
  String get discardAction => 'Discard';

  @override
  String get retryMessageAction => 'Retry';

  @override
  String get deleteMessageAction => 'Delete message';

  @override
  String get deleteMessageConfirmTitle => 'Delete this message?';

  @override
  String get deleteMessageConfirmBody =>
      'This removes it from the timeline for everyone. It does not unsend it on the platform — the customer still has it.';

  @override
  String get deleteMessageReasonLabel => 'Reason (optional)';

  @override
  String get deleteMessageDeletedSnackbar => 'Message deleted';

  @override
  String get replyMessageAction => 'Reply';

  @override
  String get copyMessageAction => 'Copy';

  @override
  String get messageCopiedSnackbar => 'Copied';

  @override
  String replyingToLabel(String name) {
    return 'Replying to $name';
  }

  @override
  String get cancelReplyTooltip => 'Cancel reply';

  @override
  String get quotedMessageDeletedLabel => 'This message was deleted';

  @override
  String get quotedMessageUnavailableLabel => 'Original message unavailable';

  @override
  String get conversationSourceFromAd => 'Came from a Meta ad';

  @override
  String get conversationSourceFromPost => 'Came from a Meta post';

  @override
  String get conversationSourceUnknown => 'Source not reported';

  @override
  String conversationSourceOnPlatform(String platform) {
    return 'on $platform';
  }

  @override
  String get conversationSourceTitle => 'Source';

  @override
  String get conversationSourceMostRecent => 'Most recent';

  @override
  String conversationSourceSeenOn(String date) {
    return 'Seen $date';
  }

  @override
  String get conversationSourceShortcut => 'Conversation source';

  @override
  String get conversationSourceJumpTo => 'Go to the conversation source';

  @override
  String get conversationSourceOpenAd =>
      'Open the original advertisement on Meta';

  @override
  String get conversationSourceOpenPost => 'Open the original post on Meta';

  @override
  String get conversationSourceAdImage => 'Advertisement image';

  @override
  String get markAsReadAction => 'Mark as read';

  @override
  String get markAsReadFailed =>
      'Couldn\'t mark this conversation as read. Try again.';

  @override
  String get markAsHandledAction => 'Mark as handled';

  @override
  String get markedAsHandled => 'Marked as handled';

  @override
  String get markAsHandledStale =>
      'The customer has sent a new message. The conversation has been updated.';

  @override
  String get markAsHandledFailed =>
      'Couldn\'t mark this conversation as handled. Try again.';

  @override
  String get swipeMarkAsReplied => 'Mark as replied';

  @override
  String get mobileDevicesTitle => 'Mobile devices';

  @override
  String mobileDevicesUsage(int used, int limit) {
    return '$used of $limit authorized';
  }

  @override
  String get mobileDevicesNotEnforced => 'limit not yet enforced here';

  @override
  String get mobileDevicesEmptyTitle => 'No mobile devices';

  @override
  String get mobileDevicesEmptyBody =>
      'A device appears here the first time it signs in to the Scenario app.';

  @override
  String get mobileDevicesLoading => 'Loading mobile devices';

  @override
  String get mobileDevicesLoadFailed => 'Couldn\'t load mobile devices.';

  @override
  String get mobileDevicesOwnHint =>
      'Signing a device out ends its app session immediately. Browser sessions are unaffected.';

  @override
  String get mobileDeviceUnnamed => 'Unnamed device';

  @override
  String get mobileDeviceAuthorized => 'Authorized';

  @override
  String get mobileDeviceNotAuthorized => 'Not authorized';

  @override
  String get mobileDeviceRevokedBadge => 'Revoked';

  @override
  String get mobileDeviceThisDevice => 'This device';

  @override
  String mobileDeviceLastActive(String when) {
    return 'last active $when';
  }

  @override
  String get mobileDeviceNeverActive => 'never active';

  @override
  String get mobileDeviceRevokeAction => 'Sign out';

  @override
  String mobileDeviceRevokeTooltip(String name) {
    return 'Sign out $name';
  }

  @override
  String get mobileDeviceRevokeConfirmTitle => 'Sign out this device?';

  @override
  String mobileDeviceRevokeConfirmBody(String name) {
    return '$name will be signed out of the Scenario app and stop receiving notifications. Browser sessions are unaffected.';
  }

  @override
  String get mobileDeviceRevokeCurrentConfirmBody =>
      'This is the device you\'re using now. You\'ll be signed out of the app right away.';

  @override
  String get mobileDeviceRevoked => 'Device signed out';

  @override
  String mobileDeviceSessionsEnded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mobile sessions ended.',
      one: '1 mobile session ended.',
      zero: 'No mobile session was active.',
    );
    return '$_temp0';
  }

  @override
  String get mobileDeviceRevokeFailed => 'Couldn\'t sign this device out.';

  @override
  String get photoMessageLabel => 'Photo';

  @override
  String get photosMessageLabel => 'Photos';

  @override
  String get videoMessageLabel => 'Video';

  @override
  String get documentMessageLabel => 'Document';

  @override
  String get attachmentMessageLabel => 'Attachment';

  @override
  String get attachmentsMessageLabel => 'Attachments';

  @override
  String sentFromPlatformLabel(String provider) {
    return 'Sent from $provider';
  }

  @override
  String get customerTitle => 'Customer';

  @override
  String get conversationSectionTitle => 'Conversation';

  @override
  String get categoryFieldLabel => 'Category';

  @override
  String get assignedToFieldLabel => 'Assigned to';

  @override
  String get teamFieldLabel => 'Team';

  @override
  String get channelFieldLabel => 'Channel';

  @override
  String get messagesFieldLabel => 'Messages';

  @override
  String get startedFieldLabel => 'Started';

  @override
  String get lastMessageFieldLabel => 'Last message';

  @override
  String get claimedByFieldLabel => 'Claimed by';

  @override
  String get firstResponseFieldLabel => 'First response';

  @override
  String get resolvedFieldLabel => 'Resolved at';

  @override
  String get lastAgentMessageFieldLabel => 'Last agent message';

  @override
  String get customerSectionTitle => 'Customer';

  @override
  String get lifecycleFieldLabel => 'Lifecycle';

  @override
  String get intelligenceSectionTitle => 'Intelligence';

  @override
  String get stageFieldLabel => 'Stage';

  @override
  String get leadScoreFieldLabel => 'Lead score';

  @override
  String get purchaseFieldLabel => 'Purchase';

  @override
  String get reviewFieldLabel => 'Review';

  @override
  String get needsHumanReviewValue => 'Needs human review';

  @override
  String dashboardGreeting(String name) {
    return 'Hi $name';
  }

  @override
  String get conversationsSectionTitle => 'Conversations';

  @override
  String get openMetric => 'Open';

  @override
  String get waitingMetric => 'Waiting';

  @override
  String get resolvedTodayMetric => 'Resolved today';

  @override
  String get customerIntelligenceSectionTitle => 'Customer intelligence';

  @override
  String get qualifiedLeadsMetric => 'Qualified leads';

  @override
  String get hotLeadsMetric => 'Hot leads';

  @override
  String get purchaseClaimsMetric => 'Purchase claims';

  @override
  String get purchaseClaimsHint => 'Said they ordered. Not verified.';

  @override
  String get confirmedMetric => 'Confirmed';

  @override
  String get confirmedHint => 'Checked by an employee.';

  @override
  String reviewNeededMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations need review',
      one: '1 conversation needs review',
    );
    return '$_temp0';
  }

  @override
  String get reviewNeededDescription =>
      'A customer claimed a purchase. Scenario cannot verify payments — check your records and confirm.';

  @override
  String get checkInboxButton => 'Check Inbox';

  @override
  String get myLast14DaysTitle => 'Your last 14 days';

  @override
  String get teamWorkloadTitle => 'Team workload';

  @override
  String onlineAgentsSuffix(int count) {
    return '$count online';
  }

  @override
  String get nothingAssignedMessage => 'Nothing assigned right now.';

  @override
  String get recentActivityTitle => 'Recent activity';

  @override
  String get openInboxButton => 'Open inbox';

  @override
  String get noRecentActivityMessage => 'No recent activity yet.';

  @override
  String get stageNewLead => 'New lead';

  @override
  String get stageQualifiedLead => 'Qualified lead';

  @override
  String get stageHotLead => 'Hot lead';

  @override
  String get stagePurchaseIntent => 'Purchase intent';

  @override
  String get stagePurchased => 'Purchased';

  @override
  String get stageLost => 'Lost';

  @override
  String get stageDisqualified => 'Disqualified';

  @override
  String get profileDetailsSectionTitle => 'Personal details';

  @override
  String get jobTitleFieldLabel => 'Job title';

  @override
  String get saveProfileButton => 'Save profile';

  @override
  String get profileUpdatedSnackbar => 'Profile updated';

  @override
  String get profileFirstNameRequiredError => 'First name cannot be empty.';

  @override
  String get autoAssignmentTitle => 'Automatic conversation assignment';

  @override
  String get autoAssignmentDescription =>
      'Automatically routes incoming conversations to available agents based on workload and schedule. Affects new allocatable work only.';

  @override
  String get autoAssignmentStatusActive => 'Active';

  @override
  String get autoAssignmentStatusInactive => 'Disabled';

  @override
  String get autoAssignmentToggleLabel => 'Enable automatic assignment';

  @override
  String get workloadWindowTitle => 'Distribution workload period';

  @override
  String get workloadWindowHint =>
      'Conversations go to the employee who has received the fewest during the selected period — whether they were newly assigned or transferred to them, and regardless of read or reply status.';

  @override
  String get workloadWindowNote =>
      'This is not the number of conversations an employee currently holds. Work they were given earlier than the period no longer counts against them.';

  @override
  String get workloadWindowLastHour => 'Last hour';

  @override
  String get workloadWindowLast24Hours => 'Last 24 hours';

  @override
  String get workloadWindowLast7Days => 'Last 7 days';

  @override
  String get workloadWindowLast30Days => 'Last 30 days';

  @override
  String get workloadWindowSaved => 'Workload period saved';

  @override
  String get workloadPreviewTitle => 'Received during this period';

  @override
  String get workloadPreviewHint =>
      'Live figures, counted the way the allocator counts them. The next conversation goes to the top of this list.';

  @override
  String get workloadPreviewEmpty =>
      'No employee has received a conversation during this period yet.';

  @override
  String workloadPreviewReceived(int n) {
    return '$n received';
  }

  @override
  String get workloadPreviewNotReceiving => 'Not receiving work';

  @override
  String workloadPreviewHeld(int n) {
    return '$n currently held';
  }

  @override
  String get workloadPreviewLoadFailed => 'Couldn\'t load the live figures.';

  @override
  String get channelResponsibilityTitle => 'Channel responsibility';

  @override
  String get channelResponsibilityDescription =>
      'Choose who is offered new conversations from each channel. A rule for one specific account takes precedence over a rule for all accounts, and an employee\'s own rules take precedence over their team\'s.';

  @override
  String get channelResponsibilityAccessNote =>
      'This decides who receives new conversations, not who can see them. Everyone keeps the access their role gives them.';

  @override
  String get channelResponsibilityEditNote =>
      'Team rules are set in each team\'s form on the Teams page. Which channels an employee handles is set in their form on the Employees page.';

  @override
  String get channelResponsibilityEmpty => 'No responsibility rules yet.';

  @override
  String channelResponsibilityAllAccounts(String provider) {
    return 'All $provider accounts';
  }

  @override
  String channelResponsibilityAccountRule(String provider, String account) {
    return '$provider account · $account';
  }

  @override
  String channelResponsibilityTeamPrefix(String name) {
    return 'Team $name';
  }

  @override
  String get channelResponsibilityRetired => 'Retired';

  @override
  String get channelResponsibilityEditInTeams => 'Edit in Teams';

  @override
  String get channelResponsibilityFallbackTitle =>
      'When nobody responsible is available';

  @override
  String get channelResponsibilityFallbackDescription =>
      'The conversation goes to the rest of the organization, so no customer is left without an owner.';

  @override
  String get channelResponsibilityOfferToEveryone => 'Offer to everyone else';

  @override
  String get channelResponsibilityLeaveUnassigned => 'Leave unassigned';

  @override
  String get channelResponsibilityFallbackSaved => 'Fallback behavior updated';

  @override
  String get defaultChatCapacityTitle => 'Default chat capacity';

  @override
  String get defaultChatCapacityDescription =>
      'Maximum open conversations assigned to an agent at one time.';

  @override
  String get maxOpenChatsFieldLabel => 'Max open chats';

  @override
  String get maxOpenChatsInvalidError => 'Enter a valid number greater than 0.';

  @override
  String get saveCapacityAction => 'Save capacity';

  @override
  String get timezoneTitle => 'Time zone';

  @override
  String get timezoneDescription =>
      'Organization-level time zone. Changing this reinterprets existing schedules without rewriting them.';

  @override
  String get timezoneFieldLabel => 'Select time zone';

  @override
  String get saveTimezoneAction => 'Save time zone';

  @override
  String get assignmentPolicyUpdatedSnackbar => 'Routing settings updated';

  @override
  String get routingPolicyLoadFailed => 'Couldn\'t load routing settings.';

  @override
  String get routingPermissionDenied =>
      'You don\'t have permission to manage routing settings.';

  @override
  String openUnreadSummary(int open, int unread) {
    return '$open open · $unread unread';
  }

  @override
  String openSummary(int open) {
    return '$open open';
  }

  @override
  String get analyticsInfoBanner =>
      'Computed live from the conversation database. Historical trends need a metrics rollup.';

  @override
  String get volumeByChannelTitle => 'Volume by channel';

  @override
  String get noConversationsRecorded => 'No conversations recorded yet.';

  @override
  String get leadPipelineTitle => 'Lead pipeline';

  @override
  String get qualifiedMetric => 'Qualified';

  @override
  String get avgScoreMetric => 'Avg score';

  @override
  String get awaitingReviewMetric => 'Awaiting review';

  @override
  String get purchaseEvidenceTitle => 'Purchase evidence';

  @override
  String get unverifiedClaimsLabel => 'Unverified customer claims';

  @override
  String get unverifiedClaimsNote =>
      'Customers who said they ordered or paid. Scenario has no payment data and cannot verify these.';

  @override
  String get employeeConfirmedLabel => 'Employee-confirmed';

  @override
  String employeeConfirmedNoteWithCount(int count) {
    return 'A team member checked their own records. $count today.';
  }

  @override
  String get employeeConfirmedNote =>
      'A team member checked their own records and confirmed.';

  @override
  String get scopedToVisibleConversations =>
      'Scoped to the conversations you can see.';

  @override
  String get employeePerformanceTitle => 'Employee performance';

  @override
  String get nobodyHandledMessage =>
      'Nobody handled a conversation in this window.';

  @override
  String totalOpenSuffix(int total, int open) {
    return '$total total · $open open';
  }

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get phoneFieldLabel => 'Phone';

  @override
  String get locationFieldLabel => 'Location';

  @override
  String get firstSeenFieldLabel => 'First seen';

  @override
  String get lastSeenFieldLabel => 'Last seen';

  @override
  String get confirmedPurchasesFieldLabel => 'Confirmed purchases';

  @override
  String get confirmedPurchasesSubtitle =>
      'Verified by an employee, not by a payment system.';

  @override
  String get customerNotesFieldLabel => 'Notes';

  @override
  String get recordedDetailsSectionTitle => 'Recorded details';

  @override
  String get conversationsCapsSectionTitle => 'CONVERSATIONS';

  @override
  String get noVisibleConversations => 'No conversations you can see.';

  @override
  String get channelsCapsSectionTitle => 'CHANNELS';

  @override
  String get knownFactsCapsSectionTitle => 'KNOWN FACTS';

  @override
  String get knownFactsSectionSubtitle =>
      'Extracted from conversations. Confidence shown per fact.';

  @override
  String get noKnownFactsMessage => 'Nothing known yet.';

  @override
  String get ordersCapsSectionTitle => 'ORDERS';

  @override
  String get noOrdersForCustomerMessage =>
      'No orders recorded for this customer yet.';

  @override
  String get searchCustomersHint => 'Search name, email, phone or handle';

  @override
  String get noCustomersTitle => 'No customers';

  @override
  String get noCustomersMessage =>
      'Customers appear the first time they message you.';

  @override
  String chatCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '1 chat',
    );
    return '$_temp0';
  }

  @override
  String get searchEmployeesHint => 'Search by name or email';

  @override
  String get onlineNowFilter => 'Online now';

  @override
  String get employeeFilterAllRoles => 'All roles';

  @override
  String get employeeFilterAllTeams => 'All teams';

  @override
  String get employeeFilterAllStatus => 'All';

  @override
  String get employeeFilterActive => 'Active';

  @override
  String get employeeFilterInactive => 'Inactive';

  @override
  String get employeeFilterReset => 'Reset filters';

  @override
  String totalCountSuffix(int total) {
    return '$total total';
  }

  @override
  String get nobodyOnlineTitle => 'Nobody is online';

  @override
  String get turnOffFilterMessage => 'Turn off the filter to see everyone.';

  @override
  String get noEmployeesFoundTitle => 'No employees found';

  @override
  String get tryDifferentSearchMessage => 'Try a different search term.';

  @override
  String get inactiveBadge => 'Inactive';

  @override
  String get noTeamsTitle => 'No teams yet';

  @override
  String get noTeamsMessage =>
      'Teams group agents so conversations can be routed and monitored together.';

  @override
  String memberCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String ledByLabel(String names) {
    return 'Led by $names';
  }

  @override
  String get suggestedFromChatTitle => 'Suggested from this chat';

  @override
  String get suggestedFromChatDescription =>
      'Read out of the conversation automatically. Nothing here is saved to the customer until you accept it.';

  @override
  String get customerDetailsTitle => 'Customer details';

  @override
  String get nothingRecordedMessage =>
      'Nothing recorded yet. Anything the customer shares — an address, a phone number — can be saved here.';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get orderButton => 'Order';

  @override
  String get noOrdersRecordedMessage =>
      'No orders recorded from this conversation.';

  @override
  String get contactSectionTitle => 'Contact';

  @override
  String get contactEditButton => 'Edit';

  @override
  String get customerDataTitle => 'Customer data';

  @override
  String get customerDataDetailButton => 'Detail';

  @override
  String get customerDataEmpty => 'No customer details recorded yet.';

  @override
  String customerDataMoreCount(int count) {
    return '+$count more';
  }

  @override
  String get employeeSourceBadge => 'Employee';

  @override
  String get autoSourceBadge => 'Auto';

  @override
  String get saveToCustomerTooltip => 'Save to the customer';

  @override
  String get dismissSuggestionTooltip =>
      'Dismiss — it won\'t be suggested again';

  @override
  String confidenceLabel(int percent) {
    return '$percent% confidence';
  }

  @override
  String get tapToCorrectHint => 'tap to correct';

  @override
  String confidenceWithCorrectHintLabel(int percent) {
    return '$percent% confidence · tap to correct';
  }

  @override
  String get savedToCustomerMessage => 'Saved to the customer';

  @override
  String get suggestionDismissedMessage => 'Suggestion dismissed';

  @override
  String get recordDetailDialogTitle => 'Record a customer detail';

  @override
  String get recordDetailDescription =>
      'Something the customer shared — an address, a phone number, a preference.';

  @override
  String get detailFieldLabel => 'Detail';

  @override
  String get detailFieldHint => 'address';

  @override
  String get valueFieldLabel => 'Value';

  @override
  String get valueFieldHint => '12 Nile St, Giza';

  @override
  String get removeLineTooltip => 'Remove line';

  @override
  String get atLeastOneProductError => 'Enter at least one product name.';

  @override
  String get validPriceError => 'Enter a valid price.';

  @override
  String get detailRequiredError => 'Enter both detail and value.';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get orderConfirmedMessage => 'Order confirmed';

  @override
  String get cancelOrderTooltip => 'Cancel this order';

  @override
  String get orderCancelledMessage => 'Order cancelled';

  @override
  String get cancelOrderConfirmTitle => 'Cancel this order?';

  @override
  String get cancelOrderConfirmBody =>
      'This won\'t be counted as a sale. You can\'t undo this from here.';

  @override
  String get keepOrderAction => 'Keep order';

  @override
  String get notCountedAsSaleMessage =>
      'Not counted as a sale until someone confirms it.';

  @override
  String confirmedByMessage(String name) {
    return 'Confirmed by $name';
  }

  @override
  String get confirmedByUnknownEmployee => 'an employee';

  @override
  String orderedAtLabel(String date) {
    return 'Ordered $date';
  }

  @override
  String recordedByMessage(String name) {
    return 'Recorded by $name';
  }

  @override
  String get recordOrderDialogTitle => 'Record an order';

  @override
  String get orderComposerDescription =>
      'What the customer asked for. Scenario has no payment data, so this is a record of the conversation, not a receipt.';

  @override
  String get productFieldLabel => 'Product';

  @override
  String get qtyFieldLabel => 'Qty';

  @override
  String get priceFieldLabel => 'Price';

  @override
  String get addLineButton => 'Add line';

  @override
  String get totalLabel => 'Total';

  @override
  String get recordOrderButton => 'Record an order';

  @override
  String get orderRecordedMessage =>
      'Order recorded. Confirm it once you\'ve checked your own records.';

  @override
  String get customFieldsSectionTitle => 'Custom fields';

  @override
  String get customFieldsEditTitle => 'Edit custom fields';

  @override
  String get customFieldsEditTooltip => 'Edit custom fields';

  @override
  String get customFieldsSaved => 'Custom fields saved';

  @override
  String get customFieldYes => 'Yes';

  @override
  String get customFieldNo => 'No';

  @override
  String get customFieldNotSet => 'Not set';

  @override
  String get customFieldRequired => 'This field is required.';

  @override
  String get customFieldPickDate => 'Choose a date';

  @override
  String get customFieldPickDateTime => 'Choose a date and time';

  @override
  String get customFieldClear => 'Clear';

  @override
  String get customerFieldFilterButton => 'Filter by field';

  @override
  String get customerFieldFilterTitle => 'Filter by field';

  @override
  String get customerFieldFilterNoFields =>
      'No custom fields are set up for this organization.';

  @override
  String get customerFieldFilterFieldLabel => 'Field';

  @override
  String get customerFieldFilterValueLabel => 'Value';

  @override
  String get customerFieldFilterFromLabel => 'From';

  @override
  String get customerFieldFilterToLabel => 'To';

  @override
  String get customerFieldFilterReset => 'Reset';

  @override
  String get customerFieldFilterSelectFieldError => 'Choose a field first.';

  @override
  String get customerFieldFilterEnterValueError =>
      'Enter a value to filter by.';

  @override
  String get customerFieldFilterSelectValueError =>
      'Choose a value to filter by.';

  @override
  String get customerFieldFilterInvalidRange =>
      '\"From\" must be before \"To\".';

  @override
  String get customerFieldFilterNoResults =>
      'No customers match this field filter.';

  @override
  String get orderDeliverySectionTitle => 'Delivery details (optional)';

  @override
  String get orderRecipientNameLabel => 'Recipient name';

  @override
  String get orderRecipientPhoneLabel => 'Recipient phone';

  @override
  String get orderAddressLabel => 'Address';

  @override
  String get orderGovernorateLabel => 'Governorate';

  @override
  String get orderCityLabel => 'City / area';

  @override
  String get orderDeliveryNotesLabel => 'Delivery notes';

  @override
  String get orderSubtotalLabel => 'Subtotal';

  @override
  String get orderDiscountLabel => 'Discount';

  @override
  String get orderShippingLabel => 'Shipping';

  @override
  String get orderFulfilmentLabel => 'Fulfilment';

  @override
  String orderFulfilmentValue(String status) {
    return 'Fulfilment: $status';
  }

  @override
  String get orderFulfilmentUpdatedMessage => 'Fulfilment updated';

  @override
  String orderDeliveryDue(String date) {
    return 'Delivery expected $date';
  }

  @override
  String orderFollowUpValue(String name) {
    return 'Follow-up: $name';
  }

  @override
  String orderCancellationReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get fulfilmentNew => 'New';

  @override
  String get fulfilmentProcessing => 'Processing';

  @override
  String get fulfilmentPacking => 'Packing';

  @override
  String get fulfilmentShipped => 'Shipped';

  @override
  String get fulfilmentDelivered => 'Delivered';

  @override
  String get fulfilmentOnHold => 'On hold';

  @override
  String get fulfilmentCancelled => 'Cancelled';

  @override
  String get paymentMethodCashOnDelivery => 'Cash on delivery';

  @override
  String get paymentMethodBankTransfer => 'Bank transfer';

  @override
  String get paymentMethodCard => 'Card';

  @override
  String get paymentMethodWallet => 'Mobile wallet';

  @override
  String get paymentMethodOther => 'Other';

  @override
  String get paymentStatusUnpaid => 'Not paid';

  @override
  String get paymentStatusPartiallyPaid => 'Partly paid (reported)';

  @override
  String get paymentStatusPaid => 'Paid (reported)';

  @override
  String get paymentStatusRefunded => 'Refunded (reported)';

  @override
  String get avgResponseLabel => 'Avg response';

  @override
  String repliesCountedHint(int count, String median) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
    );
    return '$_temp0 · median $median';
  }

  @override
  String get noRepliesYetHint => 'No replies yet';

  @override
  String get noBaselineRecorded => 'No baseline recorded';

  @override
  String get customersLabel => 'Customers';

  @override
  String messagesSentHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0 sent';
  }

  @override
  String get confirmedOrdersLabel => 'Confirmed orders';

  @override
  String confirmedOrderValueHint(String amount, String currency) {
    return '$amount $currency';
  }

  @override
  String recordedNoneConfirmedHint(int count) {
    return '$count recorded, none confirmed';
  }

  @override
  String get byPlatformSectionTitle => 'BY PLATFORM';

  @override
  String handledFootnote(int count) {
    return '$count handled';
  }

  @override
  String resolvedFootnote(int count) {
    return '$count resolved';
  }

  @override
  String firstReplyFootnote(String duration) {
    return 'First reply $duration';
  }

  @override
  String get hoursSectionTitle => 'HOURS';

  @override
  String get hoursNotRecorded => 'Not recorded for this period.';

  @override
  String adherenceBadge(int percent) {
    return '$percent% adherence';
  }

  @override
  String get onlineHoursLabel => 'Online';

  @override
  String get scheduledHoursLabel => 'Scheduled';

  @override
  String get noShiftsSetMessage => 'No shifts set';

  @override
  String msgCustomersHint(int messages, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return '$messages msg · $_temp0';
  }

  @override
  String get misconfiguredTitle => 'No API host configured';

  @override
  String get misconfiguredMessage =>
      'Build with --dart-define=SCENARIO_API_HOST=host:port';

  @override
  String get editAction => 'Edit';

  @override
  String get deactivateAction => 'Deactivate';

  @override
  String get editCustomerTitle => 'Edit customer';

  @override
  String get customerUpdatedSnackbar => 'Customer updated';

  @override
  String get displayNameFieldLabel => 'Display name';

  @override
  String get cityFieldLabel => 'City';

  @override
  String get countryFieldLabel => 'Country';

  @override
  String get tagsFieldLabel => 'Tags';

  @override
  String get addEmployeeTitle => 'Add employee';

  @override
  String get editEmployeeTitle => 'Edit employee';

  @override
  String get employeeAddedSnackbar => 'Employee added';

  @override
  String get employeeUpdatedSnackbar => 'Employee updated';

  @override
  String get employeeFormRequiredFieldsError =>
      'Enter an email, first name and last name.';

  @override
  String get employeeFormPasswordRequiredError =>
      'Enter a password for the new employee.';

  @override
  String get firstNameFieldLabel => 'First name';

  @override
  String get lastNameFieldLabel => 'Last name';

  @override
  String get roleFieldLabel => 'Role';

  @override
  String get employeeTitleFieldLabel => 'Title';

  @override
  String get avatarUrlFieldLabel => 'Avatar URL';

  @override
  String get newPasswordOptionalFieldLabel =>
      'New password (leave blank to keep current)';

  @override
  String get activeFieldLabel => 'Active';

  @override
  String get teamsFieldLabel => 'Teams';

  @override
  String get teamsLoadFailedMessage => 'Couldn\'t load teams.';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleSupervisor => 'Supervisor';

  @override
  String get roleTeamLeader => 'Team leader';

  @override
  String get roleQa => 'QA';

  @override
  String get roleAgent => 'Agent';

  @override
  String get deactivateEmployeeConfirmTitle => 'Deactivate employee?';

  @override
  String deactivateEmployeeConfirmBody(String name) {
    return '$name will no longer be able to sign in or receive conversations. Their history and past conversations are kept.';
  }

  @override
  String employeeDeactivatedSnackbar(String name) {
    return '$name deactivated';
  }

  @override
  String get addTeamTitle => 'Add team';

  @override
  String get editTeamTitle => 'Edit team';

  @override
  String get teamAddedSnackbar => 'Team added';

  @override
  String get teamUpdatedSnackbar => 'Team updated';

  @override
  String get addTeamNameRequiredError => 'Enter a team name.';

  @override
  String get teamNameFieldLabel => 'Team name';

  @override
  String get descriptionFieldLabel => 'Description';

  @override
  String get colorFieldLabel => 'Color';

  @override
  String get leadersFieldLabel => 'Leaders';

  @override
  String get membersFieldLabel => 'Members';

  @override
  String get employeesLoadFailedMessage => 'Couldn\'t load employees.';

  @override
  String get teamResponsibilitiesTitle => 'Channel responsibilities';

  @override
  String get teamResponsibilitiesDescription =>
      'Choose which channels or accounts this team should receive new conversations from.';

  @override
  String get teamResponsibilityNone => 'No responsibility';

  @override
  String get teamResponsibilitiesLoadFailedMessage =>
      'Couldn\'t load this team\'s channel responsibilities, so they can\'t be changed right now. Your other changes still save.';

  @override
  String get deactivateTeamConfirmTitle => 'Deactivate team?';

  @override
  String deactivateTeamConfirmBody(String name) {
    return '$name will no longer be available for routing conversations. Existing conversations and assignment history are kept.';
  }

  @override
  String teamDeactivatedSnackbar(String name) {
    return '$name deactivated';
  }

  @override
  String get rerunAnalysisTooltip => 'Re-run analysis';

  @override
  String get loadingIntelligenceLabel => 'Loading intelligence…';

  @override
  String get notAnalyzedYetTitle => 'Not analyzed yet';

  @override
  String get notAnalyzedYetMessage =>
      'This conversation has no intelligence read yet. It appears once the analyzer runs, automatically or on demand.';

  @override
  String get runAnalysisButton => 'Run analysis';

  @override
  String get reviewBannerDefaultReason =>
      'This conversation needs a human look.';

  @override
  String get intelligenceSummaryLabel => 'Summary';

  @override
  String get suggestedNextStepLabel => 'Suggested next step';

  @override
  String get interestedInLabel => 'Interested in';

  @override
  String get buyingSignalsLabel => 'Buying signals';

  @override
  String get objectionsLabel => 'Objections';

  @override
  String lastAnalyzedLabel(String when) {
    return 'Last analyzed $when';
  }

  @override
  String get resetToAiButton => 'Reset to AI';

  @override
  String get setScoreByHandTooltip => 'Set score by hand';

  @override
  String get handedBackToAnalyzerMessage => 'Handed back to the analyzer';

  @override
  String get leadScoreUpdatedMessage => 'Lead score updated';

  @override
  String get setLeadScoreDialogTitle => 'Set the lead score';

  @override
  String get leadScoreRangeFieldLabel => 'Score (0–100)';

  @override
  String get leadScoreFieldHelper => 'This overrides the analyzer\'s number.';

  @override
  String setByEmployeeLabel(String name) {
    return 'Set by $name';
  }

  @override
  String get aiGeneratedLabel => 'AI-generated';

  @override
  String analyzerOwnReadLabel(int score) {
    return 'Analyzer\'s own read: $score';
  }

  @override
  String get unconfirmedPurchaseClaimLabel => 'Unconfirmed purchase claim';

  @override
  String get confirmPurchaseDialogTitle => 'Confirm this purchase?';

  @override
  String get rejectPurchaseDialogTitle => 'Reject this claim?';

  @override
  String get noteOptionalLabel => 'Note (optional)';

  @override
  String get notYetButton => 'Not yet';

  @override
  String get purchaseConfirmedMessage => 'Purchase confirmed';

  @override
  String get purchaseNotConfirmedMessage => 'Recorded as not confirmed';

  @override
  String get purchaseHistoryTitle => 'Purchase confirmation history';

  @override
  String get purchaseHistoryLoadError => 'Could not load the history.';

  @override
  String get purchaseHistoryEmpty => 'No rulings recorded yet.';

  @override
  String get notConfirmedBadge => 'Not confirmed';

  @override
  String get anEmployeeLabel => 'An employee';

  @override
  String intelligenceDisclaimer(String version) {
    return 'Generated from conversation text by $version. Treat this as a suggestion — verify before acting.';
  }

  @override
  String get intelligenceTheAnalyzer => 'the analyzer';

  @override
  String showSignalsBehindScore(int count) {
    return 'Show the $count signals behind this score';
  }

  @override
  String hideSignalsBehindScore(int count) {
    return 'Hide the $count signals behind this score';
  }

  @override
  String scoreOverriddenDetail(
    int score,
    String name,
    String when,
    int autoScore,
  ) {
    return 'Set to $score by $name on $when. The analyzer scores this $autoScore.';
  }

  @override
  String get autoScoreAction => 'Auto';

  @override
  String get metaScoreAction => 'Meta';

  @override
  String returnToAutoScoreTooltip(int score) {
    return 'Return to the analyzer\'s score of $score';
  }

  @override
  String get sendStageToMetaTooltip => 'Report stage conversion to Meta';

  @override
  String get purchaseStatusLabel => 'Purchase status';

  @override
  String get confidenceFieldLabel => 'Confidence';

  @override
  String get sentimentFieldLabel => 'Sentiment';

  @override
  String get intentFieldLabel => 'Intent';

  @override
  String get urgencyFieldLabel => 'Urgency';

  @override
  String get noneValue => 'None';

  @override
  String get noBuyingSignalsMessage => 'No buying signals detected yet';

  @override
  String get recommendedNextActionTitle => 'Recommended next action';

  @override
  String get templatesTitle => 'Message templates';

  @override
  String get templatesSubtitle =>
      'Pre-approved WhatsApp messages you can send outside the 24-hour window.';

  @override
  String get wabaAccountLabel => 'WhatsApp Business account';

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates on this account',
      one: '1 template on this account',
    );
    return '$_temp0';
  }

  @override
  String get refreshAction => 'Refresh';

  @override
  String get createTemplateAction => 'Create template';

  @override
  String get templateNameLabel => 'Name';

  @override
  String get templateCategoryLabel => 'Category';

  @override
  String get templateLanguageLabel => 'Language';

  @override
  String get templateStatusLabel => 'Status';

  @override
  String get templateMetaIdLabel => 'Meta ID';

  @override
  String get noTemplatesFound => 'No templates found';

  @override
  String get noTemplatesMessage =>
      'No message templates have been created for this WhatsApp Business account.';

  @override
  String get noWabaAccounts => 'No WhatsApp accounts connected';

  @override
  String get noWabaAccountsMessage =>
      'Connect a WhatsApp Business account in Settings to manage message templates.';

  @override
  String get createTemplateTitle => 'Create message template';

  @override
  String get createTemplateSubtitle =>
      'Submit a new WhatsApp message template for Meta review.';

  @override
  String get templateNameHelper =>
      'Lowercase letters, numbers, and underscores only';

  @override
  String get templateBodyLabel => 'Message body';

  @override
  String get templateBodyHint =>
      'Enter the template message text. You can include variables.';

  @override
  String get submitForReviewAction => 'Submit for review';

  @override
  String get templateSubmittedSnackbar => 'Template submitted for review';

  @override
  String get templateInvalidNameError =>
      'Template name must use lowercase letters, numbers and underscores only.';

  @override
  String get templateEmptyBodyError => 'Template body cannot be empty.';

  @override
  String templateRejectedReason(String reason) {
    return 'Rejection reason: $reason';
  }

  @override
  String templateUnsupportedNotice(String components) {
    return 'Unsupported components: $components';
  }

  @override
  String get sendTemplateAction => 'Send';

  @override
  String sendTemplateSheetTitle(String name) {
    return 'Send \"$name\"';
  }

  @override
  String sendTemplateSheetSubtitle(String account) {
    return 'From $account. This opens a conversation if there isn\'t one already.';
  }

  @override
  String get sendTemplateRecipientLabel => 'Recipient';

  @override
  String get sendTemplateExistingCustomer => 'Existing customer';

  @override
  String get sendTemplateNewPhone => 'New phone number';

  @override
  String get sendTemplateCustomerSearchHint =>
      'Search by name, phone or email...';

  @override
  String get sendTemplateNoCustomersFound => 'No customers match that search.';

  @override
  String get sendTemplateNoPhoneOnFile => 'No phone number on file';

  @override
  String get sendTemplatePhoneLabel => 'Phone number';

  @override
  String get sendTemplatePhoneHelper =>
      'Include the country code. A number starting with 0 is refused rather than guessed at — the customer is created automatically if they are new.';

  @override
  String get sendTemplatePreviewLabel => 'PREVIEW';

  @override
  String sendTemplateSentSnackbar(String name) {
    return 'Template sent to $name';
  }

  @override
  String get loadingTemplates => 'Loading templates…';

  @override
  String get noTemplatesAvailable => 'No templates available';

  @override
  String groupedConversationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
    );
    return '$_temp0';
  }

  @override
  String get selectConversationTitle => 'Select conversation';

  @override
  String get selectConversationSubtitle =>
      'Available WhatsApp conversations for this customer';

  @override
  String get switchConversationAction => 'Switch conversation';

  @override
  String get openConversationAction => 'Open';

  @override
  String get currentConversationBadge => 'Current';

  @override
  String get whatsappConversationsGroupTitle => 'WhatsApp conversations';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'Nothing needs your attention.';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsAllRead => 'All notifications marked read';

  @override
  String get notificationsOpenConversation => 'Open conversation';

  @override
  String notificationsUnreadLabel(String count) {
    return 'Notifications, $count unread';
  }

  @override
  String notificationsOccurrences(String count) {
    return '×$count';
  }

  @override
  String notificationsFallbackAssignment(String name) {
    return 'Assigned to $name by fallback routing, because nobody was fully available. Please review.';
  }

  @override
  String notificationsEmployeeReassignment(String count, String name) {
    return '$count conversations moved after $name was deactivated.';
  }

  @override
  String notificationsSomeCouldNotBePlaced(String count) {
    return '$count could not be placed and are now unassigned.';
  }

  @override
  String get notificationsNoUsableEmployee =>
      'A conversation could not be assigned — no service employee is usable.';

  @override
  String get reasonOutsideWorkingHours => 'Outside working hours';

  @override
  String get reasonScheduleException => 'On leave';

  @override
  String get reasonNotOnline => 'Not online';

  @override
  String get reasonStaleHeartbeat => 'Not reachable';

  @override
  String get reasonAtCapacity => 'At capacity';

  @override
  String get reasonNoSchedule => 'No schedule';

  @override
  String get whatsappWindowClosedTitle =>
      'The WhatsApp customer-service window has closed.';

  @override
  String whatsappWindowClosedDetail(String name) {
    return 'More than 24 hours have passed since $name last wrote, so Meta will reject a free-text message. Send an approved template to continue the conversation.';
  }

  @override
  String get conversationClosedNotice =>
      'This conversation is closed. Reopen it before replying.';

  @override
  String get useTemplateAction => 'Send a template';

  @override
  String get templateSentSnackbar => 'Template sent';

  @override
  String get reassignAfterTitle => 'Reassign unanswered conversation after';

  @override
  String get reassignAfterHint =>
      'If the assigned agent does not reply within this period, OmniChannel will try to reassign the conversation to another available agent.';

  @override
  String get reassignAfterRestart =>
      'The timer restarts after each reassignment.';

  @override
  String get reassignAfterRange => 'Between 1 and 1440 minutes.';

  @override
  String get reassignAfterUnit => 'minutes';

  @override
  String get reassignSaved => 'Reassignment time saved';

  @override
  String get reassignInvalidRangeError => 'Must be between 1 and 1440 minutes.';

  @override
  String get stickyOwnershipTitle =>
      'Keep conversations with the same employee';

  @override
  String get stickyOwnershipHint =>
      'Once an employee has answered a customer, the conversation stays with that employee even if the customer returns later, or the employee is offline or busy. Turn this off to let the timeout above reassign a conversation the owner has not answered.';

  @override
  String get stickyOwnershipOn => 'On';

  @override
  String get stickyOwnershipOff => 'Off';

  @override
  String get stickyOwnershipSaved => 'Ownership setting saved';

  @override
  String get maxHopsTitle => 'Maximum unanswered reassignments';

  @override
  String get maxHopsHint =>
      'A safety limit. It counts only reassignments made before anyone has answered the customer — once an employee replies, the count starts again. When the limit is reached the conversation stops being passed on and stays with its current employee.';

  @override
  String get maxHopsRange => 'Between 1 and 20.';

  @override
  String get maxHopsSaved => 'Reassignment limit saved';

  @override
  String get maxHopsInvalidRangeError => 'Must be between 1 and 20.';

  @override
  String get saveAction => 'Save';

  @override
  String get automaticAllocationTitle => 'Automatic allocation';

  @override
  String get automaticAllocationDescription =>
      'Used by the routing engine to decide whether this person can receive a new conversation right now.';

  @override
  String get chatCapacityFieldTitle => 'Chat capacity';

  @override
  String get chatCapacityOrgDefaultPlaceholder => 'Organization default';

  @override
  String get chatCapacityFieldDescription =>
      'How many open conversations this person may hold at once. Leave empty to follow the organization default, so a later change to that default still reaches them. Zero means they receive nothing.';

  @override
  String get chatCapacityInvalidRangeError =>
      'Capacity must be between 0 and 200.';

  @override
  String get routingChannelScopeTitle => 'Channel scope';

  @override
  String get routingChannelScopeDescription =>
      'A hard limit on which channels this person can be assigned or routed conversations from. Narrowing this never removes conversations they already own.';

  @override
  String get routingChannelScopeAll => 'All channels';

  @override
  String get routingChannelScopeSelected => 'Selected channels';

  @override
  String get routingChannelScopeRequiredError => 'Choose at least one channel.';

  @override
  String get workingHoursTitle => 'Working hours';

  @override
  String workingHoursTimezoneHelper(String timezone) {
    return 'Working hours are interpreted in: $timezone';
  }

  @override
  String get dayNotWorking => 'Not working';

  @override
  String get noWorkingHoursWarning =>
      'No hours set — this employee will not receive automatically assigned conversations. That is deliberate: unset never means always available.';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get editWorkingHoursTitle => 'Edit working hours';

  @override
  String get addIntervalAction => 'Add interval';

  @override
  String get startTimeLabel => 'Start';

  @override
  String get endTimeLabel => 'End';

  @override
  String get invalidIntervalStartBeforeEnd =>
      'Start time must be before end time';

  @override
  String get overlappingIntervalsError => 'Intervals cannot overlap';

  @override
  String get invalidTimeFormatError => 'Time must be in HH:MM format';

  @override
  String get clearDayHoursAction => 'Clear all hours';

  @override
  String get dateFilterToday => 'Today';

  @override
  String get dateFilterYesterday => 'Yesterday';

  @override
  String get dateFilterLast3Days => 'Last 3 days';

  @override
  String get dateFilterLast7Days => 'Last 7 days';

  @override
  String get dateFilterLast30Days => 'Last 30 days';

  @override
  String get dateFilterThisMonth => 'This month';

  @override
  String get dateFilterLastMonth => 'Last month';

  @override
  String get dateFilterCustomRange => 'Custom range';

  @override
  String get dateFilterFrom => 'From';

  @override
  String get dateFilterTo => 'To';

  @override
  String get dateFilterApply => 'Apply';

  @override
  String get dateFilterInvalidRange => 'Invalid date range';

  @override
  String get dateFilterRangeExceedsLimit => 'Date range cannot exceed 366 days';

  @override
  String get dateFilterPlaceholder => 'mm/dd/yyyy';

  @override
  String get dateFilterTitle => 'Date range';

  @override
  String get connectWhatsAppSubtitle =>
      'You will finish signing in on Meta\'s own page. Nothing to copy or paste.';

  @override
  String get whatsappOptionExistingTitle =>
      'I already use this number in WhatsApp Business';

  @override
  String get whatsappOptionExistingDesc =>
      'Keep using the WhatsApp Business app on your phone exactly as you do now. Messages will appear here as well, and the chat history comes across.';

  @override
  String get whatsappOptionExistingButton => 'Use my existing number';

  @override
  String get whatsappOptionNewTitle => 'I want to set up a new number';

  @override
  String get whatsappOptionNewDesc =>
      'Add a number that is not on WhatsApp yet, or one you are ready to move over. You will confirm it with a code from Meta.';

  @override
  String get whatsappOptionNewButton => 'Set up a new number';

  @override
  String get allAccountsFilter => 'All accounts';

  @override
  String accountFilterFor(String provider) {
    return '$provider account';
  }

  @override
  String get setAvailabilityTitle => 'Set availability';

  @override
  String availabilityChanged(String status) {
    return 'You are now $status.';
  }

  @override
  String get availabilityFailed => 'Could not update availability';

  @override
  String get userAccountMenuTooltip => 'User account';

  @override
  String get resolveConversationTooltip => 'Resolve conversation';

  @override
  String get conversationResolvedTooltip => 'Conversation resolved';

  @override
  String get statusUpdateFailedMessage =>
      'Couldn\'t update status. Please try again.';

  @override
  String get savedRepliesTitle => 'Saved replies';

  @override
  String get savedRepliesTooltip => 'Insert a saved reply';

  @override
  String get savedRepliesSearchHint => 'Search saved replies';

  @override
  String get savedRepliesLoading => 'Loading saved replies…';

  @override
  String get savedRepliesEmpty => 'No saved replies yet.';

  @override
  String get savedRepliesNoMatch => 'No saved reply matches your search.';

  @override
  String get savedReplyScopePersonal => 'Personal';

  @override
  String get savedReplyScopeTeam => 'Team';

  @override
  String get savedReplyScopeOrganization => 'Everyone';

  @override
  String get tiktokSharedPost => 'Shared a TikTok post';

  @override
  String get tiktokOpenOnTikTok => 'Open on TikTok';

  @override
  String tiktokQuestionCard(String title) {
    return 'Question card: $title';
  }

  @override
  String get tiktokQuestionCardUntitled => 'Question card';

  @override
  String get tiktokUnsupportedContent =>
      'This TikTok message can’t be shown here. Open the conversation in TikTok to see it.';

  @override
  String get deliveryErrorChannelUnavailable =>
      'TikTok is not available to you yet. The message was not sent.';

  @override
  String get deliveryErrorTiktokTokenInvalid =>
      'TikTok no longer accepts this account’s authorization. Ask an administrator to reconnect TikTok.';

  @override
  String get deliveryErrorTiktokPermissionDenied =>
      'TikTok refused this action for this account. Ask an administrator to check the TikTok connection.';

  @override
  String get deliveryErrorTiktokInvalidRequest =>
      'TikTok could not accept this message. It was not sent.';

  @override
  String get deliveryErrorTiktokMessagingLimit =>
      'TikTok’s reply limit for this conversation has been reached. The message was not sent.';

  @override
  String get deliveryErrorTiktokRateLimited =>
      'TikTok was busy and the message could not be sent after several tries. Try again.';

  @override
  String get deliveryErrorTiktokNotEligible =>
      'TikTok does not allow Business Messaging for this account. The message was not sent.';

  @override
  String get deliveryErrorTiktokUnavailable =>
      'TikTok had a temporary problem. The message was not sent; try again.';

  @override
  String get deliveryErrorTiktokMediaRejected =>
      'TikTok could not accept this file.';

  @override
  String get deliveryErrorTiktokUnknownError =>
      'TikTok refused this message. It was not sent.';

  @override
  String get deliveryErrorTiktokNotReady =>
      'This TikTok connection is not ready to send messages. Ask an administrator to check it.';

  @override
  String get deliveryErrorTiktokNoCustomerMessage =>
      'TikTok only lets a business message a customer who has written first. The message was not sent.';

  @override
  String get tiktokLimitReachedNotice =>
      'TikTok’s reply limit for this conversation has been reached.';

  @override
  String get tiktokLimitReachedDetail =>
      'You can send again as soon as the customer writes back.';

  @override
  String get tiktokNoCustomerMessageNotice =>
      'TikTok only lets a business message a customer who has written first.';

  @override
  String tiktokMessagesRemaining(int count) {
    return 'TikTok allows $count more messages until the customer replies.';
  }

  @override
  String get tiktokRegionNotice =>
      'TikTok Business Messaging is available for all Business Accounts except those signed up in the US, the European Economic Area, Switzerland and the UK. Personal accounts cannot be connected.';

  @override
  String get tiktokReadinessNotChecked =>
      'Not verified. Reconnect this account to check that TikTok allows Business Messaging for it.';

  @override
  String get tiktokReadinessUnknown =>
      'Connected, but TikTok could not confirm Business Messaging yet. Reconnect later to check again.';

  @override
  String get tiktokReadinessMissingScopes =>
      'TikTok did not grant every permission Business Messaging needs. Reconnect and approve all of them.';

  @override
  String get tiktokReadinessNotEligible =>
      'TikTok does not allow Business Messaging for this account. Accounts signed up in the US, the EEA, Switzerland or the UK may not be eligible.';

  @override
  String get tiktokReadinessPermissionDenied =>
      'TikTok refused Business Messaging for this account. Check that it is a Business Account.';

  @override
  String get tiktokReadinessTokenInvalid =>
      'TikTok no longer accepts this authorization. Reconnect TikTok.';

  @override
  String tiktokReadinessReference(String reference) {
    return 'TikTok reference: $reference';
  }

  @override
  String historyClaimedByReplying(String name) {
    return '$name took this conversation by replying';
  }

  @override
  String historyClaimedOwnerRestored(String name) {
    return 'Returned to $name, who had already taken this conversation';
  }

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String get updateAvailableBody =>
      'A new version of Scenario is available. Update now to get the latest improvements.';

  @override
  String get updateNowAction => 'Update now';

  @override
  String get updateLaterAction => 'Later';

  @override
  String get updateReadyTitle => 'Update ready to install';

  @override
  String get updateReadyBody =>
      'The new version of Scenario has been downloaded. Restart the app to finish installing it.';

  @override
  String get updateRestartAction => 'Restart';

  @override
  String historyFallbackAssigned(String name) {
    return 'Assigned to $name (fallback)';
  }

  @override
  String historyFallbackReasonsLabel(String reasons) {
    return 'Reason: $reasons';
  }

  @override
  String historyRerouted(String previousName, String name) {
    return 'Rerouted from $previousName to $name';
  }

  @override
  String historyReleasedFrom(String previousName) {
    return 'Released from $previousName back to the queue';
  }

  @override
  String get tabCustomerFields => 'Customer fields';

  @override
  String get customerFieldsPermissionDenied =>
      'You don\'t have permission to view customer fields.';

  @override
  String get customerFieldsTabTitle => 'Customer fields';

  @override
  String get customerFieldsTabDescription =>
      'These fields are stored on every customer record and can be filled in from a customer\'s profile. Only authorized admins can add, edit, reorder or disable them.';

  @override
  String get addFieldAction => 'Add field';

  @override
  String get noCustomerFieldsTitle => 'No custom fields yet';

  @override
  String get noCustomerFieldsMessage =>
      'Add a field to start collecting it on customer profiles.';

  @override
  String customerFieldKeyLabel(String key) {
    return 'Key: $key';
  }

  @override
  String get customerFieldDisabledBadge => 'Disabled';

  @override
  String get moveFieldUpAction => 'Move up';

  @override
  String get moveFieldDownAction => 'Move down';

  @override
  String get enableFieldAction => 'Enable';

  @override
  String get disableFieldAction => 'Disable';

  @override
  String get customerFieldEnabledSnackbar => 'Field enabled';

  @override
  String get customerFieldDisabledSnackbar => 'Field disabled';

  @override
  String get customerFieldReorderedSnackbar => 'Field order updated';

  @override
  String get addFieldTitle => 'Add field';

  @override
  String get editFieldTitle => 'Edit field';

  @override
  String get fieldLabelFieldLabel => 'Label';

  @override
  String get fieldLabelRequiredError => 'Enter a label.';

  @override
  String get fieldKeyFieldLabel => 'Key';

  @override
  String get fieldKeyHelperTextGenerated =>
      'Generated automatically from the label.';

  @override
  String get fieldKeyHelperTextFixed =>
      'The key cannot be changed after the field is created.';

  @override
  String get fieldKeyInvalidError =>
      'Use only English letters, numbers and underscores.';

  @override
  String get fieldTypeFieldLabel => 'Type';

  @override
  String get fieldRequiredToggleLabel => 'Required';

  @override
  String get fieldRequiredToggleHelper =>
      'A required field cannot be saved empty.';

  @override
  String get fieldHelpTextFieldLabel => 'Help text';

  @override
  String get fieldHelpTextFieldHint =>
      'Optional guidance shown under the field';

  @override
  String get fieldPlaceholderFieldLabel => 'Placeholder';

  @override
  String get fieldPlaceholderFieldHint =>
      'Optional example text shown inside the field';

  @override
  String get fieldAddedSnackbar => 'Field added';

  @override
  String get fieldUpdatedSnackbar => 'Field updated';

  @override
  String get fieldTypeText => 'Text';

  @override
  String get fieldTypeLongText => 'Long text';

  @override
  String get fieldTypeNumber => 'Whole number';

  @override
  String get fieldTypeDecimal => 'Decimal number';

  @override
  String get fieldTypeDate => 'Date';

  @override
  String get fieldTypeDatetime => 'Date & time';

  @override
  String get fieldTypeBoolean => 'Yes / No';

  @override
  String get fieldTypeSelect => 'Single choice';

  @override
  String get fieldTypeMultiSelect => 'Multiple choice';

  @override
  String get fieldTypePhone => 'Phone';

  @override
  String get fieldTypeEmail => 'Email';

  @override
  String get tabSavedReplies => 'Saved replies';

  @override
  String get savedRepliesPermissionDenied =>
      'You don\'t have permission to view saved replies.';

  @override
  String get savedRepliesTabDescription =>
      'Reusable text you insert into the reply box and edit before sending. These are not WhatsApp templates and do not need Meta approval.';

  @override
  String get newSavedReplyAction => 'New saved reply';

  @override
  String get noSavedRepliesTitle => 'No saved replies yet.';

  @override
  String get noSavedRepliesMessage =>
      'Add a saved reply to reuse it from the composer.';

  @override
  String get savedReplyDisabledBadge => 'Disabled';

  @override
  String savedReplyShortcutLabel(String shortcut) {
    return 'Shortcut: /$shortcut';
  }

  @override
  String savedReplyCategoryLabel(String category) {
    return 'Category: $category';
  }

  @override
  String get addSavedReplyTitle => 'New saved reply';

  @override
  String get editSavedReplyTitle => 'Edit saved reply';

  @override
  String get savedReplyTitleFieldLabel => 'Title';

  @override
  String get savedReplyTitleRequiredError => 'Enter a title.';

  @override
  String get savedReplyShortcutFieldLabel => 'Shortcut';

  @override
  String get savedReplyShortcutFieldHint => '/thanks';

  @override
  String get savedReplyShortcutHelperText =>
      'Optional. Type / followed by the shortcut in the reply box to insert it.';

  @override
  String get savedReplyCategoryFieldLabel => 'Category';

  @override
  String get savedReplyScopeFieldLabel => 'Who can use it';

  @override
  String get savedReplyBodyFieldLabel => 'Text';

  @override
  String get savedReplyBodyRequiredError => 'Enter the reply text.';

  @override
  String savedReplyBodyHelperText(String customerToken, String agentToken) {
    return 'Use $customerToken or $agentToken to fill in names when the reply is inserted.';
  }

  @override
  String get savedReplyAddedSnackbar => 'Saved reply added';

  @override
  String get savedReplyUpdatedSnackbar => 'Saved reply updated';

  @override
  String get deleteSavedReplyAction => 'Delete';

  @override
  String get deleteSavedReplyConfirmTitle => 'Delete saved reply?';

  @override
  String deleteSavedReplyConfirmBody(String title) {
    return '\"$title\" will no longer be available to insert. This cannot be undone from here.';
  }

  @override
  String get savedReplyDeletedSnackbar => 'Saved reply deleted';

  @override
  String get exportCsvAction => 'Export CSV';

  @override
  String get exportRateLimitedMessage =>
      'Too many exports in the last minute. Please wait and try again.';

  @override
  String get exportFailedMessage =>
      'The export could not be completed. Please try again.';

  @override
  String get csvExportSuccessMessage => 'CSV exported successfully';

  @override
  String get openFileAction => 'Open';

  @override
  String get downloadAttachmentAction => 'Download';

  @override
  String get downloadingAttachmentMessage => 'Downloading…';

  @override
  String attachmentDownloadSuccess(String path) {
    return 'Saved to $path';
  }

  @override
  String get attachmentDownloadError =>
      'Couldn\'t download attachment. Please try again.';

  @override
  String get imageSavedToGallery => 'Image saved to gallery';

  @override
  String get imageSaveFailed =>
      'Couldn\'t save the image to the gallery. Please try again.';

  @override
  String get imageSaveUnsupported =>
      'This file isn\'t an image that can be saved to the gallery.';

  @override
  String get imageSavePermissionDenied =>
      'Allow storage access to save images to the gallery.';

  @override
  String get imageDownloadFailed =>
      'Couldn\'t download the image. Please try again.';

  @override
  String get noAppToOpenFileError => 'No application found to open this file.';

  @override
  String get shareCsvAction => 'Share CSV';

  @override
  String get tabMoreSettings => 'More';

  @override
  String get exportDataSectionTitle => 'Export data';

  @override
  String get exportDataSectionDescription =>
      'Export your application data as CSV files.';

  @override
  String get exportConversationsCsvAction => 'Export conversations CSV';

  @override
  String get exportCustomersCsvAction => 'Export customers CSV';

  @override
  String get exportConversationsSubtitle =>
      'Export all conversations as a CSV file.';

  @override
  String get exportCustomersSubtitle => 'Export all customers as a CSV file.';

  @override
  String get exportActionLabel => 'Export';

  @override
  String get saveContactAction => 'Add to contacts';

  @override
  String get saveContactNoPhone => 'This customer has no phone number to save.';

  @override
  String get saveContactSaved => 'Contact saved.';

  @override
  String get saveContactUnavailable =>
      'Contacts can\'t be opened on this device.';

  @override
  String get callAction => 'Call';

  @override
  String get callNoPhone => 'This customer has no phone number to call.';

  @override
  String get callInvalidPhone => 'This phone number can\'t be dialed.';

  @override
  String get callUnavailable =>
      'The phone app can\'t be opened on this device.';

  @override
  String get forwardMessageAction => 'Forward';

  @override
  String get forwardSheetTitle => 'Forward to';

  @override
  String get forwardChooseHint =>
      'Choose the conversation to send this message to.';

  @override
  String get forwardSearchHint => 'Search conversations or customers';

  @override
  String get forwardNoResults => 'No conversations found.';

  @override
  String get forwardMoreHint =>
      'Showing the first results. Search to narrow them down.';

  @override
  String forwardToNamed(String name) {
    return 'Forward to $name';
  }

  @override
  String get forwardConfirmTitle => 'Forward this message?';

  @override
  String forwardConfirmBody(String name, String channel) {
    return 'It will be sent to $name on $channel.';
  }

  @override
  String forwardAttachmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '1 attachment',
    );
    return '$_temp0';
  }

  @override
  String get forwardingInProgress => 'Forwarding…';

  @override
  String forwardedToMessage(String name) {
    return 'Forwarded to $name.';
  }

  @override
  String get forwardBlockedSystem => 'System messages can\'t be forwarded.';

  @override
  String get forwardBlockedNotSent => 'This message hasn\'t been sent yet.';

  @override
  String get forwardBlockedUnsupported =>
      'This kind of message can\'t be forwarded.';

  @override
  String get forwardBlockedNothing =>
      'There\'s nothing in this message to forward.';

  @override
  String get forwardAttachmentUnavailable =>
      'An attachment in this message isn\'t available to forward.';

  @override
  String get forwardFailedMessage =>
      'Couldn\'t forward the message. Check your connection and try again.';

  @override
  String get forwardDestinationRefusedMessage =>
      'That conversation can\'t receive this message right now.';

  @override
  String get forwardPermissionDeniedMessage =>
      'You don\'t have permission to send to that conversation.';

  @override
  String get forwardDestinationGoneMessage =>
      'That conversation isn\'t available any more.';

  @override
  String get forwardTooManyMessage =>
      'Too many messages sent. Wait a moment and try again.';

  @override
  String get forwardEligibilityHint =>
      'Closed conversations and WhatsApp chats past the 24-hour window are hidden. Whether a conversation can receive this message is checked again before it is sent.';

  @override
  String forwardHiddenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count conversations hidden: they can\'t receive messages right now.',
      one: '1 conversation hidden: it can\'t receive messages right now.',
    );
    return '$_temp0';
  }

  @override
  String get forwardNoEligible =>
      'No conversations are currently eligible to receive messages.';

  @override
  String get forwardDestinationClosedMessage => 'That conversation is closed.';

  @override
  String get forwardWindowClosedMessage =>
      'WhatsApp\'s 24-hour window for that customer has ended. A free-form message can\'t be sent until they write again.';

  @override
  String get forwardPlatformLimitMessage =>
      'That conversation isn\'t accepting more messages right now.';

  @override
  String get forwardNoMediaMessage =>
      'That conversation\'s channel can\'t receive attachments.';

  @override
  String get savedRepliesAllCategories => 'All';

  @override
  String get savedRepliesUncategorized => 'Uncategorized';

  @override
  String get conversationResolvedSnackbar => 'Conversation resolved';

  @override
  String get resolveAction => 'Resolve';

  @override
  String get undoAction => 'Undo';

  @override
  String get conversationReopenedSnackbar => 'Conversation reopened';

  @override
  String get resolveUndoFailedMessage =>
      'Couldn\'t undo. The conversation is still resolved.';

  @override
  String get appProductName => 'Scenario Omni Channel';

  @override
  String get loginTagline => 'Manage all your conversations in one place.';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get appearanceModeLabel => 'Light or dark';

  @override
  String get colorThemeLabel => 'Colour theme';

  @override
  String get colorThemeOceanBlue => 'Ocean Blue';

  @override
  String get colorThemeOceanBlueDescription => 'The original Scenario look.';

  @override
  String get colorThemeEmerald => 'Emerald';

  @override
  String get colorThemeEmeraldDescription => 'Calm green accents.';

  @override
  String get colorThemeRoyalPurple => 'Royal Purple';

  @override
  String get colorThemeRoyalPurpleDescription => 'Rich violet accents.';

  @override
  String get colorThemeGraphiteOrange => 'Graphite Orange';

  @override
  String get colorThemeGraphiteOrangeDescription =>
      'Neutral greys with orange highlights.';

  @override
  String get pinConversationAction => 'Pin conversation';

  @override
  String get unpinConversationAction => 'Unpin conversation';

  @override
  String get pinnedIndicator => 'Pinned';

  @override
  String get conversationPinnedMessage => 'Conversation pinned';

  @override
  String get conversationUnpinnedMessage => 'Conversation unpinned';

  @override
  String get pinLimitReachedMessage =>
      'You\'ve reached the maximum number of pinned conversations.';

  @override
  String get conversationUnavailableMessage =>
      'This conversation is no longer available.';

  @override
  String get pinPermissionDeniedMessage =>
      'You don\'t have permission to pin conversations.';

  @override
  String get pinRequestFailedMessage =>
      'Couldn\'t update the pin. Please try again.';

  @override
  String get requestReviewAction => 'Request review';

  @override
  String get changeReviewerAction => 'Change reviewer';

  @override
  String get withdrawReviewAction => 'Withdraw review';

  @override
  String get completeReviewAction => 'Mark review complete';

  @override
  String get reviewSectionTitle => 'Review';

  @override
  String reviewWithReviewer(String name) {
    return 'Reviewer: $name';
  }

  @override
  String get reviewReviewerLabel => 'Reviewer';

  @override
  String get reviewRequestedByLabel => 'Requested by';

  @override
  String get reviewRequestedAtLabel => 'Requested';

  @override
  String get reviewStatusLabel => 'Status';

  @override
  String get reviewNoteLabel => 'Note';

  @override
  String get reviewStatusPending => 'Pending';

  @override
  String get reviewExplanation =>
      'A colleague looks over this conversation. It stays assigned as it is, and you can keep replying.';

  @override
  String get reviewChooseReviewerHint =>
      'Choose a colleague who can review conversations.';

  @override
  String get reviewNoteHint => 'What should the reviewer look at?';

  @override
  String get reviewSubmitButton => 'Send request';

  @override
  String get reviewReviewerRequired => 'Choose a reviewer.';

  @override
  String get reviewNoColleaguesFound => 'No colleagues found.';

  @override
  String get reviewNoEligibleReviewers =>
      'No one can be asked to review this conversation right now.';

  @override
  String get reviewCurrentReviewerLabel => 'Current reviewer';

  @override
  String reviewRequestedMessage(String name) {
    return 'Review requested from $name';
  }

  @override
  String reviewerChangedMessage(String name) {
    return 'Reviewer changed to $name';
  }

  @override
  String get reviewWithdrawnMessage => 'Review withdrawn';

  @override
  String get reviewCompletedMessage => 'Review completed';

  @override
  String get withdrawReviewConfirmTitle => 'Withdraw this review?';

  @override
  String get withdrawReviewConfirmMessage =>
      'The reviewer will no longer be asked to look at this conversation.';

  @override
  String get reviewReviewerNotEligibleMessage =>
      'This person can\'t be asked to review this conversation.';

  @override
  String get reviewPermissionDeniedMessage =>
      'You don\'t have permission to do this.';

  @override
  String get reviewNotPendingMessage =>
      'There\'s no review pending on this conversation.';

  @override
  String get reviewRequestFailedMessage =>
      'Couldn\'t update the review. Please try again.';

  @override
  String get needsReviewFilter => 'Need review';

  @override
  String reviewsWaitingForYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations are waiting for your review',
      one: 'A conversation is waiting for your review',
    );
    return '$_temp0';
  }

  @override
  String get resolvedFilter => 'Resolved';

  @override
  String get noReviewsWaitingTitle => 'Nothing to review';

  @override
  String get noReviewsWaitingMessage =>
      'Conversations colleagues ask you to review will appear here.';

  @override
  String get startupOfflineTitle => 'No internet connection';

  @override
  String get startupOfflineMessage =>
      'Make sure Wi-Fi or mobile data is on, then try again.';

  @override
  String get startupUnreachableTitle => 'Can\'t reach the server';

  @override
  String get startupUnreachableMessage =>
      'You\'re connected to a network, but the server can\'t be reached. The network may not have internet access, or the server may be temporarily unavailable.';

  @override
  String get startupServerErrorTitle => 'The server isn\'t responding';

  @override
  String get startupServerErrorMessage =>
      'The problem is on our side, not your connection. Please try again in a moment.';

  @override
  String get startupRetryButton => 'Try again';

  @override
  String get startupRetryingButton => 'Trying again…';

  @override
  String get startupStillOffline =>
      'Still no connection. Check Wi-Fi or mobile data.';

  @override
  String get startupStillUnreachable => 'Still can\'t reach the server.';

  @override
  String get startupStillServerError => 'The server still isn\'t responding.';

  @override
  String get startupAutoRetryHint =>
      'We\'ll try again automatically when you\'re back online.';

  @override
  String get startupSessionKeptHint => 'You\'re still signed in.';

  @override
  String get savedReplyCategoriesTitle => 'Categories';

  @override
  String get savedReplyCategoriesHint =>
      'Drag or use the arrows to set the order replies are grouped in.';

  @override
  String get savedReplyCategoriesEmpty => 'No categories yet. Add one below.';

  @override
  String get savedReplyCategoriesLoadFailed => 'Couldn\'t load the categories.';

  @override
  String get savedReplyCategoryNameHint => 'New category name';

  @override
  String get savedReplyCategoryNameLabel => 'Category name';

  @override
  String get savedReplyCategoryAddAction => 'Add';

  @override
  String get savedReplyCategoryNameRequired => 'Enter a category name.';

  @override
  String get savedReplyCategoryDuplicate =>
      'A category with this name already exists.';

  @override
  String get savedReplyCategoryAdded => 'Category added';

  @override
  String get savedReplyCategoryRenamed => 'Category renamed';

  @override
  String get savedReplyCategoryDeleted =>
      'Category deleted. Its replies are now uncategorized.';

  @override
  String get savedReplyCategoryOrderFailed => 'Couldn\'t save the new order.';

  @override
  String get savedReplyCategoryRequestFailed =>
      'Couldn\'t save the change. Please try again.';

  @override
  String get savedReplyCategoryNoPermission =>
      'You don\'t have permission to manage categories.';

  @override
  String get savedReplyCategoryRenameTitle => 'Rename category';

  @override
  String get savedReplyCategoryRenameAction => 'Rename';

  @override
  String get savedReplyCategoryDeleteAction => 'Delete';

  @override
  String savedReplyCategoryDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String savedReplyCategoryDeleteWithReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count saved replies will move to Uncategorized.',
      one: 'Its 1 saved reply will move to Uncategorized.',
    );
    return '$_temp0 The replies themselves are not deleted.';
  }

  @override
  String get savedReplyCategoryDeleteEmpty =>
      'This category has no saved replies.';

  @override
  String savedReplyCategoryReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
      zero: 'No replies',
    );
    return '$_temp0';
  }

  @override
  String get savedReplyCategoryMoveUp => 'Move up';

  @override
  String get savedReplyCategoryMoveDown => 'Move down';

  @override
  String get savedReplyCategoryDragHint => 'Drag to reorder';

  @override
  String get savedReplyNoCategoryOption => 'No category';

  @override
  String get savedReplySectionEmpty => 'No saved replies in this category yet.';

  @override
  String get savedReplyMediaNotSupportedOnChannel =>
      'The text was added, but this channel doesn\'t accept files, so the saved reply\'s file wasn\'t attached.';

  @override
  String get savedReplyFilePickFailed =>
      'Couldn\'t open that file. Try another one.';

  @override
  String get savedReplyAttachmentLabel => 'Attachment (optional)';

  @override
  String get savedReplyAttachImage => 'Image';

  @override
  String get savedReplyAttachVideo => 'Video';

  @override
  String get savedReplyAttachAudio => 'Audio';

  @override
  String get savedReplyAttachFile => 'File';

  @override
  String get savedReplyRecordVoice => 'Record';

  @override
  String get savedReplyAttachmentHint =>
      'One file per reply: an image, video, audio, document or voice message.';

  @override
  String get savedReplyAttachmentReplaceHint =>
      'Choosing another file replaces this one.';

  @override
  String get savedReplyVoiceMessageLabel => 'Voice message';

  @override
  String get savedReplyFileUploadFailedReason =>
      'Check your connection and try again.';

  @override
  String savedReplyFileNotSaved(String reason) {
    return 'The reply\'s text was saved, but its file wasn\'t. $reason Tap Save to try the file again.';
  }

  @override
  String get savedReplyUploadCancelled =>
      'Upload cancelled. The reply\'s text was saved; tap Save to upload the file again.';

  @override
  String get tabAiKnowledge => 'AI & Knowledge';

  @override
  String get aiNotAvailableTitle => 'AI knowledge isn\'t available';

  @override
  String get aiNotAvailableMessage =>
      'Your organization isn\'t in the AI knowledge pilot, or you no longer have access to it.';

  @override
  String get aiKnowledgeBasesTitle => 'Knowledge bases';

  @override
  String get aiKnowledgeBasesHint =>
      'A named collection of what the AI is allowed to answer from.';

  @override
  String get aiNewKnowledgeBase => 'New knowledge base';

  @override
  String get aiEditKnowledgeBase => 'Edit knowledge base';

  @override
  String get aiKnowledgeBaseName => 'Name';

  @override
  String get aiKnowledgeBaseNamePlaceholder => 'Store policies';

  @override
  String get aiKnowledgeBaseDescription => 'Description';

  @override
  String get aiKnowledgeBaseDescriptionPlaceholder =>
      'What this collection covers';

  @override
  String get aiKnowledgeBaseNameRequired => 'Enter a name.';

  @override
  String get aiCreateKnowledgeBase => 'Create';

  @override
  String get aiNoKnowledgeBases =>
      'No knowledge base yet. Create one to start adding knowledge.';

  @override
  String aiKnowledgeBaseReadyCount(int ready, int total) {
    return '$ready of $total ready';
  }

  @override
  String get aiActivate => 'Activate';

  @override
  String get aiDeactivate => 'Deactivate';

  @override
  String get aiInactive => 'Inactive';

  @override
  String get aiDeleteKnowledgeBase => 'Delete knowledge base';

  @override
  String aiDeleteKnowledgeBaseConfirm(String name) {
    return 'Delete \"$name\" and everything in it? This cannot be undone.';
  }

  @override
  String get aiKnowledgeBaseDeleted => 'Knowledge base deleted.';

  @override
  String get aiKnowledgeBaseSaved => 'Knowledge base saved.';

  @override
  String get aiSourcesTitle => 'Knowledge';

  @override
  String get aiSourcesHint =>
      'What an answer may be grounded in. Nothing else is used.';

  @override
  String get aiAddQa => 'Add question & answer';

  @override
  String get aiAddText => 'Add text';

  @override
  String get aiEditQa => 'Edit question & answer';

  @override
  String get aiEditText => 'Edit text';

  @override
  String get aiQuestion => 'Question';

  @override
  String get aiQuestionPlaceholder => 'What is the return period?';

  @override
  String get aiAnswer => 'Answer';

  @override
  String get aiAnswerPlaceholder =>
      'Returns are accepted within 14 days with a receipt.';

  @override
  String get aiAnswerHint =>
      'Your words are used as written. The AI never rewrites them.';

  @override
  String get aiSourceTitle => 'Title';

  @override
  String get aiSourceTitleOptional => 'Title (optional)';

  @override
  String get aiSourceTitlePlaceholder => 'Shipping policy';

  @override
  String get aiContent => 'Content';

  @override
  String get aiContentPlaceholder => 'Cairo delivery takes 1–2 business days…';

  @override
  String get aiQuestionRequired => 'Enter the question.';

  @override
  String get aiAnswerRequired => 'Enter the answer.';

  @override
  String get aiTitleRequired => 'Enter a title.';

  @override
  String get aiContentRequired => 'Enter the content.';

  @override
  String get aiSourceSaved => 'Saved. It will be used once indexing finishes.';

  @override
  String get aiReindex => 'Re-index';

  @override
  String get aiReindexQueued => 'Re-indexing started.';

  @override
  String get aiDeleteSource => 'Delete knowledge';

  @override
  String aiDeleteSourceConfirm(String title) {
    return 'Delete \"$title\"? It will stop being used immediately.';
  }

  @override
  String get aiSourceDeleted => 'Knowledge deleted.';

  @override
  String get aiNoSources =>
      'Nothing here yet. Add a question and answer, or a block of text.';

  @override
  String get aiTypeQa => 'Q&A';

  @override
  String get aiTypeText => 'Text';

  @override
  String aiChunkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String aiIndexedAt(String date) {
    return 'Indexed $date';
  }

  @override
  String get aiStatusPending => 'Waiting';

  @override
  String get aiStatusIndexing => 'Indexing…';

  @override
  String get aiStatusReady => 'Ready';

  @override
  String get aiStatusFailed => 'Failed';

  @override
  String get aiStatusFailedHint =>
      'This knowledge is not being used. Re-index to try again.';

  @override
  String get aiPlaygroundTitle => 'Test your knowledge base';

  @override
  String get aiPlaygroundHint =>
      'Ask what a customer might ask. The answer comes only from the selected knowledge base.';

  @override
  String get aiAskPlaceholder => 'What is the return period?';

  @override
  String get aiAsk => 'Ask';

  @override
  String get aiAsking => 'Asking…';

  @override
  String get aiQuestionEmpty => 'Type a question first.';

  @override
  String aiQuestionTooLong(int max) {
    return 'Keep the question under $max characters.';
  }

  @override
  String get aiNoKnowledgeBaseToAsk =>
      'Create a knowledge base before testing it.';

  @override
  String get aiAnswerHeading => 'Answer';

  @override
  String get aiSourcesUsed => 'Sources used';

  @override
  String get aiNoCitations => 'No sources';

  @override
  String get aiNotInKb => 'Not in the knowledge base';

  @override
  String get aiNotInKbHint =>
      'The knowledge base does not support an answer to this. That is the correct result — add the knowledge if a customer would ask it.';

  @override
  String get aiAnswerFailed => 'Could not get an answer';

  @override
  String get aiAnswerFailedHint =>
      'The AI provider could not answer this time. Try again in a moment.';

  @override
  String aiUnknownAnswerStatus(String status) {
    return 'The server returned a result this app doesn\'t recognize ($status).';
  }

  @override
  String get aiConflictTitle => 'Conflicting information in the knowledge base';

  @override
  String get aiConflictHint =>
      'Two or more sources would answer this differently. Correct one of them.';

  @override
  String get aiConflictSources => 'Sources that disagree';

  @override
  String aiRetrieved(int count) {
    return 'What was found ($count)';
  }

  @override
  String get aiRetrievedHint =>
      'Every candidate considered, with how closely it matched.';

  @override
  String aiScore(String score) {
    return 'Match $score';
  }

  @override
  String aiStats(int ms, int tokens, String model) {
    return '$ms ms · $tokens tokens · $model';
  }

  @override
  String aiRetrievalStats(int ms) {
    return 'Retrieval $ms ms';
  }

  @override
  String get aiErrorThrottled =>
      'You\'ve asked 30 questions in the last minute, the limit. Wait a moment and try again.';

  @override
  String get aiErrorForbidden =>
      'You don\'t have permission to manage AI knowledge.';

  @override
  String get aiErrorNotFound =>
      'This knowledge base no longer exists, or AI isn\'t enabled for your organization.';

  @override
  String get aiConflictsTitle => 'Knowledge conflicts';

  @override
  String get aiConflictsBlurb =>
      'These answer the same question differently. Automatic replies are blocked until one of each pair is corrected or switched off.';

  @override
  String get aiAssistTitle => 'AI Agent Assist';

  @override
  String get aiAssistHint =>
      'Lets an agent ask the AI for a draft reply. The agent always decides whether to send it.';

  @override
  String get aiAssistUnsupported => 'Not available for this channel yet';

  @override
  String get aiAssistNoConnections => 'No channels connected.';

  @override
  String aiAssistModeLabel(String channel) {
    return 'AI mode for $channel';
  }

  @override
  String get aiModeOff => 'Off';

  @override
  String get aiModeSuggest => 'Suggest';

  @override
  String get aiModeAuto => 'Automatic';

  @override
  String get aiModeAutoWarning =>
      'Customers will receive replies written by the AI. Read the readiness checks before turning this on.';

  @override
  String get aiModeSaved => 'AI mode updated.';

  @override
  String get aiBlockedBy => 'Blocked by';

  @override
  String get aiAutoBlockedBy => 'Automatic replies blocked by';

  @override
  String get aiWorthKnowing => 'Worth knowing';

  @override
  String aiWhatIsIndexed(int ready, int chunks) {
    return '$ready source(s) indexed, $chunks searchable extract(s)';
  }

  @override
  String get aiReasonNoKnowledgeBase => 'No knowledge base has been created';

  @override
  String get aiReasonNoReadyChunks => 'Nothing has been indexed yet';

  @override
  String get aiReasonIndexingIncomplete =>
      'Some sources are still being indexed';

  @override
  String get aiReasonIndexingFailed => 'Some sources failed to index';

  @override
  String get aiReasonNoProvider => 'No AI provider is configured';

  @override
  String get aiReasonNoHandoffRoute =>
      'Nobody is available to receive a handed-off conversation';

  @override
  String get aiReasonUnsupportedChannel =>
      'This channel is not available for AI in this release';

  @override
  String get aiReasonConnectionInactive =>
      'This channel is disconnected or archived';

  @override
  String get aiReasonConnectionUnhealthy =>
      'The platform has reported a problem with this channel';

  @override
  String get aiReasonKbConflicts =>
      'Two active sources answer the same question differently';

  @override
  String get aiReasonOrganizationNotEnabled =>
      'AI is not enabled for this organization';

  @override
  String get aiReasonOrganizationAiDisabled =>
      'AI is switched off for this organization';

  @override
  String get aiReasonOrganizationAutoDisabled =>
      'Automatic replies are switched off for this organization';

  @override
  String get aiUsageTitle => 'Usage';

  @override
  String get aiUsageRequests => 'Questions';

  @override
  String get aiUsageAnswered => 'Answered';

  @override
  String get aiUsageNotInKb => 'Not in KB';

  @override
  String get aiUsageTokens => 'Tokens';

  @override
  String get searchMatchYouPrefix => 'You: ';

  @override
  String get aiActivityTitle => 'AI activity';

  @override
  String get aiPolicyTitle => 'AI policy';

  @override
  String get aiPolicySubtitle =>
      'Organization switches, daily budgets and rollout';

  @override
  String aiWindowHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count hours',
      one: 'Last hour',
    );
    return '$_temp0';
  }

  @override
  String get aiActivityQuiet => 'No AI activity in this window.';

  @override
  String get aiSectionVolume => 'Volume and outcome';

  @override
  String get aiSectionRates => 'Rates';

  @override
  String get aiSectionReasons => 'Why it declined or handed off';

  @override
  String get aiSectionSuggestions => 'Suggestions';

  @override
  String get aiSectionPerformance => 'Cost and performance';

  @override
  String get aiSectionOperations => 'Operational events';

  @override
  String get aiSectionConnections => 'Channels by mode';

  @override
  String get aiMetricOpportunities => 'Messages considered';

  @override
  String get aiMetricSent => 'Replied automatically';

  @override
  String get aiMetricHandedOff => 'Handed to a person';

  @override
  String get aiMetricRefused => 'Declined';

  @override
  String get aiMetricDuplicates => 'Duplicates suppressed';

  @override
  String get aiMetricCoalesced => 'Messages answered together';

  @override
  String get aiMetricHandoffRate => 'Handoff rate';

  @override
  String get aiMetricSendRate => 'Automatic reply rate';

  @override
  String get aiMetricVerbatimRate => 'Sent without edits';

  @override
  String aiMetricVerbatimHint(int unchanged, int total) {
    return '$unchanged of $total drafts';
  }

  @override
  String get aiMetricSuggestions => 'Suggestions';

  @override
  String get aiMetricSuggestionsUsed => 'Used';

  @override
  String get aiMetricSuggestionsDiscarded => 'Discarded';

  @override
  String get aiMetricSuggestionsRegenerated => 'Regenerated';

  @override
  String get aiMetricSentUnchanged => 'Sent unchanged';

  @override
  String get aiMetricSentEdited => 'Sent edited';

  @override
  String get aiMetricTokens => 'Tokens used';

  @override
  String get aiMetricRequests => 'Provider requests';

  @override
  String get aiMetricAverageDuration => 'Average response time';

  @override
  String get aiMetricAverageRetrieval => 'Average retrieval time';

  @override
  String get aiMetricSlowestDuration => 'Slowest response';

  @override
  String get aiMetricHumanTakeovers => 'Human takeovers';

  @override
  String get aiMetricDeliveryFailures => 'Delivery failures';

  @override
  String get aiMetricConversationsPaused => 'Conversations paused';

  @override
  String get aiDeclineNotInKb => 'Not in the knowledge base';

  @override
  String get aiDeclineConflicts => 'Sources disagree';

  @override
  String get aiDeclineRestrictedTopics => 'Restricted topic';

  @override
  String get aiDeclineGroundingTooLow => 'Evidence too weak';

  @override
  String get aiDeclineUngroundedNumbers => 'Unsupported figure';

  @override
  String get aiDeclineCustomerRequestedHuman => 'Customer asked for a person';

  @override
  String get aiDeclineOutsideServiceWindow => 'Reply window closed';

  @override
  String get aiDeclineAttachmentRequired => 'A file needs reviewing';

  @override
  String get aiDeclineMaxAutoTurns => 'Automatic reply limit reached';

  @override
  String get aiDeclineBudgetExhausted => 'Usage limit reached';

  @override
  String get aiDeclineProviderUnavailable => 'AI provider unavailable';

  @override
  String get aiDeclineSendFailed => 'Sending failed';

  @override
  String get aiNoDeclines => 'Nothing declined or handed off in this window.';

  @override
  String get aiUsageInputTokens => 'Input tokens';

  @override
  String get aiUsageOutputTokens => 'Output tokens';

  @override
  String get aiUsageErrors => 'Errors';

  @override
  String get aiUsageByModel => 'Requests by model';

  @override
  String get aiUsageNoModels => 'No model was used in this period.';

  @override
  String get aiPolicyOrganizationTitle => 'Organization';

  @override
  String get aiPolicyAiEnabled => 'AI enabled';

  @override
  String get aiPolicyAiEnabledHint =>
      'Turning this off stops every AI feature for this organization immediately.';

  @override
  String get aiPolicyAutoSendEnabled => 'Automatic replies enabled';

  @override
  String get aiPolicyAutoSendEnabledHint =>
      'Turning this off stops automatic replies but keeps AI suggestions working — the switch to use during an incident.';

  @override
  String get aiPolicyDailyRequestLimit => 'Daily request limit';

  @override
  String get aiPolicyDailyTokenLimit => 'Daily token limit';

  @override
  String aiPolicyLimitHint(int max) {
    return '0 to $max. 0 switches the feature off.';
  }

  @override
  String aiPolicyLimitInvalid(int max) {
    return 'Enter a whole number from 0 to $max.';
  }

  @override
  String get aiPolicyRollout => 'Rollout';

  @override
  String get aiPolicyRolloutHint =>
      'How closely this organization is being watched. It grants nothing — each channel still has to be switched on.';

  @override
  String get aiRolloutInternal => 'Internal';

  @override
  String get aiRolloutPilot => 'Pilot';

  @override
  String get aiRolloutLimited => 'Limited';

  @override
  String get aiRolloutGeneral => 'General';

  @override
  String get aiPolicySaved => 'AI policy saved.';

  @override
  String get aiUnsavedTitle => 'Discard changes?';

  @override
  String get aiUnsavedBody => 'Your changes haven\'t been saved.';

  @override
  String get aiUnsavedDiscard => 'Discard';

  @override
  String get aiUnsavedKeepEditing => 'Keep editing';

  @override
  String get aiChannelDailyCap => 'Most automatic replies per day';

  @override
  String aiChannelDailyCapHint(int min, int max) {
    return 'A ceiling for this channel, for cost and incidents. $min to $max.';
  }

  @override
  String aiChannelNumberInvalid(int min, int max) {
    return 'Enter a whole number from $min to $max.';
  }

  @override
  String get aiChannelResume => 'When the AI is allowed back in';

  @override
  String get aiResumeAsk => 'Ask about the latest unanswered message';

  @override
  String get aiResumeWait => 'Wait for the customer\'s next message';

  @override
  String get aiChannelGrounding => 'Evidence needed for an automatic reply';

  @override
  String get aiGroundingStrict => 'Strict';

  @override
  String get aiGroundingStrictHint =>
      'Answers only on a clear match: more handoffs, fewer wrong replies.';

  @override
  String get aiGroundingBalanced => 'Balanced';

  @override
  String get aiGroundingBalancedHint =>
      'The recommended default, and what the pilot runs on.';

  @override
  String get aiGroundingFlexible => 'Flexible';

  @override
  String get aiGroundingFlexibleHint =>
      'Accepts weaker matches, as long as a knowledge source is cited.';

  @override
  String get aiGroundingRecommended => 'Recommended';

  @override
  String aiGroundingFloor(String floor) {
    return 'Current threshold: $floor. A reply with no supporting source is never sent.';
  }

  @override
  String get aiChannelTopics => 'Topics that always go to a person';

  @override
  String get aiChannelLockedTopicsHint =>
      'These are always on and can\'t be switched off. You can add your own below.';

  @override
  String get aiChannelAddTopic => 'Add topic';

  @override
  String get aiChannelTopicPlaceholder => 'e.g. warranty';

  @override
  String aiChannelRemoveTopic(String topic) {
    return 'Remove $topic';
  }

  @override
  String aiChannelTopicTooLong(int max) {
    return 'Keep a topic under $max characters.';
  }

  @override
  String get aiChannelTopicDuplicate => 'That topic is already listed.';

  @override
  String aiChannelTooManyTopics(int max) {
    return 'Up to $max topics.';
  }

  @override
  String get aiChannelHandoffRules => 'What hands a conversation to a person';

  @override
  String get aiHandoffAlwaysOn => 'Always on';

  @override
  String get aiChannelSaved => 'Channel settings saved.';

  @override
  String get aiGroundingShowFloor => 'Show the threshold';

  @override
  String get aiTabOverview => 'Overview';

  @override
  String get aiTabKnowledge => 'Knowledge Base';

  @override
  String get aiTabAgent => 'AI Agent & Automatic Replies';

  @override
  String get aiTabPlayground => 'AI Playground';

  @override
  String get aiTabActivity => 'Activity & Usage';

  @override
  String get aiOverviewHint =>
      'What the AI is set to do, what it can answer from, and what it did. Every number here opens the page that changes it.';

  @override
  String get aiKnowledgeTabHint =>
      'What the AI is allowed to answer from. Nothing outside this is used.';

  @override
  String get aiAgentTabHint =>
      'Which channels may draft a reply, which may send one unattended, and what they do when there is no answer.';

  @override
  String get aiPlaygroundTabHint =>
      'Ask a question the way a customer would and see exactly what the AI would say, and why.';

  @override
  String get aiActivityTabHint =>
      'What the AI did, why it declined, and what it cost. Counts and rates only — no message text is kept here.';

  @override
  String get aiStatusHeading => 'Status';

  @override
  String get aiStatusOn => 'On';

  @override
  String get aiStatusOff => 'Off';

  @override
  String get aiStatusOffHint =>
      'Nothing drafts and nothing sends while this is off.';

  @override
  String get aiDefaultPolicy => 'Default automatic reply';

  @override
  String get aiDefaultPolicyHint =>
      'What a channel does unless it says otherwise.';

  @override
  String get aiChannelsHeading => 'Channels';

  @override
  String get aiChannelsAuto => 'Replying automatically';

  @override
  String get aiChannelsSuggest => 'Drafting for an agent';

  @override
  String get aiChannelsOff => 'Off';

  @override
  String get aiKnowledgeHeading => 'Knowledge';

  @override
  String aiKnowledgeReady(int ready, int total) {
    return '$ready of $total sources ready';
  }

  @override
  String aiKnowledgeChunks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indexed extracts',
      one: '1 indexed extract',
    );
    return '$_temp0';
  }

  @override
  String aiKnowledgeBasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count knowledge bases',
      one: '1 knowledge base',
    );
    return '$_temp0';
  }

  @override
  String get aiKnowledgeNone => 'Nothing added yet';

  @override
  String get aiBehaviourHeading => 'Last 24 hours';

  @override
  String get aiSentAutomatically => 'Sent automatically';

  @override
  String get aiKbAnswered => 'Answered from knowledge';

  @override
  String get aiFallbacks => 'Holding replies';

  @override
  String aiFallbackRateHint(String rate) {
    return '$rate of what was sent answered nothing.';
  }

  @override
  String get aiQuiet => 'Nothing yet';

  @override
  String get aiWarningsHeading => 'Worth your attention';

  @override
  String get aiNothingToReport => 'Nothing needs your attention.';

  @override
  String get aiWarnAiOff =>
      'AI is switched off for this organization, so nothing below runs.';

  @override
  String get aiWarnNoBase =>
      'There is no knowledge base, so every question is handed to a person.';

  @override
  String get aiWarnNothingIndexed =>
      'Nothing has finished indexing, so there is nothing to answer from.';

  @override
  String aiWarnFailedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources failed to index and are being used for nothing.',
      one: '1 source failed to index and is being used for nothing.',
    );
    return '$_temp0';
  }

  @override
  String aiWarnConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs of sources answer the same question differently.',
      one: '1 pair of sources answers the same question differently.',
    );
    return '$_temp0';
  }

  @override
  String get aiWarnAllOff =>
      'No channel has AI switched on, so these numbers will stay at zero.';

  @override
  String get aiWarnPolicyOff =>
      'Automatic replies are off by default, so no channel sends unattended.';

  @override
  String aiWarnHighFallbacks(String rate) {
    return '$rate of automatic replies answered nothing. That is a knowledge gap, not a setting.';
  }

  @override
  String aiWarnChannel(String channel, String reason) {
    return '$channel: $reason';
  }

  @override
  String get aiGoToKnowledge => 'Open Knowledge Base';

  @override
  String get aiGoToAgent => 'Open AI Agent';

  @override
  String get aiGoToActivity => 'Open Activity';

  @override
  String get aiOrganizationSettings => 'Organization settings';

  @override
  String get aiAutoRepliesHeading => 'Automatic AI replies';

  @override
  String get aiAutoRepliesDefaultHint =>
      'The default for every channel. A channel or a single conversation can override it.';

  @override
  String get aiReplyPolicyOff => 'Off';

  @override
  String get aiReplyPolicyKnowledgeOnly => 'Knowledge only';

  @override
  String get aiReplyPolicyAlwaysReply => 'Always reply';

  @override
  String get aiReplyPolicyOffHint =>
      'The AI will not reply automatically. Agents can still use AI Suggest where it is available.';

  @override
  String get aiReplyPolicyKnowledgeOnlyHint =>
      'Reply automatically only when the knowledge base reliably supports the answer.';

  @override
  String get aiReplyPolicyAlwaysReplyHint =>
      'Reply whenever automatic replying is allowed. If the knowledge base cannot answer, send a safe holding message and hand the conversation to the team.';

  @override
  String get aiFallbackInstructionsLabel =>
      'When the knowledge base cannot answer';

  @override
  String get aiFallbackInstructionsPlaceholder =>
      'Apologise briefly and tell the customer the team will review their request.';

  @override
  String get aiFallbackInstructionsHint =>
      'Tone and follow-up wording only. The AI will not state a business fact here — no policy, price, period or amount — whatever these instructions ask for.';

  @override
  String get aiFallbackHandsOffHint =>
      'A holding message always hands the conversation to a person, so the follow-up it promises actually happens.';

  @override
  String get aiConnectionPolicyLabel => 'Automatic replies';

  @override
  String get aiReplyPolicyUseDefault => 'Use default';

  @override
  String aiReplyPolicyInheritedValue(String value) {
    return 'Using the organization default: $value.';
  }

  @override
  String get aiReplyPolicyOverridden => 'Overridden for this channel.';

  @override
  String aiReplyPolicyInactive(String mode) {
    return 'Automatic replies are inactive because this channel is in $mode mode.';
  }

  @override
  String get aiCardReplies => 'What it replies with';

  @override
  String get aiCardAdvanced => 'Limits & safety';

  @override
  String get aiCardAdvancedHint =>
      'How much evidence an answer needs, restricted topics, and what hands a conversation to a person.';

  @override
  String aiCardEffective(String value) {
    return 'In effect: $value';
  }

  @override
  String get aiReadyForAuto => 'Ready for automatic replies';

  @override
  String get aiReadyForSuggest => 'Ready for suggestions';

  @override
  String get aiNotReady => 'Not ready';

  @override
  String get aiHandoffTurnOn => 'Turn on';

  @override
  String get aiHandoffTurnOff => 'Turn off';

  @override
  String get aiGroundingNever =>
      'No setting lets the AI state a business fact without a knowledge-base source behind it.';

  @override
  String get aiPlaygroundBase => 'Knowledge base';

  @override
  String get aiSectionReplies => 'What it replied with';

  @override
  String get aiConversationalReplies => 'Greetings & small talk';

  @override
  String get aiConversationalRepliesHint =>
      'No knowledge base, no provider call.';

  @override
  String aiUsageWindow(int count) {
    return 'This organization, last $count days.';
  }

  @override
  String aiUsageDays(int count) {
    return '$count days';
  }

  @override
  String aiUsageSince(String date) {
    return 'Since $date';
  }

  @override
  String get aiHistoryTitle => 'Change history';

  @override
  String get aiHistoryEmpty => 'No AI settings have been changed yet.';

  @override
  String aiHistoryChangedBy(String who) {
    return 'by $who';
  }

  @override
  String get aiHistoryChangedBySystem => 'by an operator command';

  @override
  String aiHistorySource(String source) {
    return 'Source: $source';
  }

  @override
  String aiHistoryConversation(int id) {
    return 'Conversation #$id';
  }

  @override
  String get aiConvoHandled => 'AI answered';

  @override
  String get aiConvoPausedHere => 'AI is paused for this conversation';

  @override
  String get aiConvoPaused => 'AI paused';

  @override
  String aiConvoPausedBecause(String reason) {
    return 'AI paused — $reason';
  }

  @override
  String get aiConvoResume => 'Resume AI';

  @override
  String get aiConvoResumeAndAnswer => 'Resume & answer latest';

  @override
  String get aiConvoResumed => 'The AI may answer this conversation again';

  @override
  String get aiConvoAnswering =>
      'The AI may answer again, and is answering the latest message.';

  @override
  String get aiConvoPolicyLine => 'AI auto';

  @override
  String aiConvoInheritedFrom(String source) {
    return 'inherited from $source';
  }

  @override
  String get aiConvoOverride => 'set for this conversation';

  @override
  String get aiConvoSourceOrganization => 'the organization default';

  @override
  String get aiConvoChangePolicy =>
      'Change automatic replies for this conversation';

  @override
  String aiConvoUseDefaultWithValue(String value) {
    return 'Use default ($value)';
  }

  @override
  String get aiConvoPolicySaved =>
      'Automatic replies updated for this conversation.';

  @override
  String get aiConvoUnavailable => 'AI isn\'t available for this conversation.';

  @override
  String get aiAnswerLatestHumanAnswered =>
      'A colleague has already answered the latest message, so the AI will not reply to it. Resuming lets it answer the next one.';

  @override
  String get aiAnswerLatestAiAnswered =>
      'The AI has already answered the latest message.';

  @override
  String get aiAnswerLatestAlreadySent =>
      'A reply has already gone out for the latest message.';

  @override
  String get aiAnswerLatestNoQuestion =>
      'There is no customer message waiting for an answer.';

  @override
  String get aiAnswerLatestStillRunning =>
      'The AI is still deciding about this message.';

  @override
  String get aiAnswerLatestNotAuto =>
      'This channel is set to suggestions only, so the AI cannot answer on its own here.';

  @override
  String get aiAnswerLatestPolicyRefused =>
      'The AI is not allowed to answer this message yet — the reason above explains why.';

  @override
  String get aiHandoffNotInKb => 'the knowledge base could not answer';

  @override
  String get aiHandoffConflictingKnowledge => 'two sources disagreed';

  @override
  String get aiHandoffAttachment => 'someone needs to look at a file';

  @override
  String get aiHandoffCustomerRequestedHuman =>
      'the customer asked for a person';

  @override
  String get aiHandoffRestrictedTopic => 'the topic needs a person';

  @override
  String get aiHandoffUngroundedNumber =>
      'the answer would have carried an unsupported figure';

  @override
  String get aiHandoffMaxAutoTurns =>
      'the automatic reply limit was reached (retired)';

  @override
  String get aiHandoffHumanTakeover => 'a colleague took over';

  @override
  String get aiHandoffOutsideServiceWindow => 'the reply window has closed';

  @override
  String get aiHandoffBudgetExhausted => 'the usage limit was reached';

  @override
  String get aiHandoffProviderFailure => 'the AI provider could not be reached';

  @override
  String get aiHandoffKbNotReady => 'the knowledge base is not ready';

  @override
  String get aiHandoffRepeatedFailure => 'several attempts produced no answer';

  @override
  String get distributionMethodTitle => 'Distribution method';

  @override
  String get distributionMethodHint =>
      'How the next conversation is chosen from the employees who are allowed to take it. Eligibility, channel access and responsibility rules are unaffected — this only decides the order among them.';

  @override
  String get distributionRecentWorkload => 'Recent workload';

  @override
  String get distributionRecentWorkloadHint =>
      'Balances new conversations on how many each employee received during the selected period.';

  @override
  String get distributionRoundRobin => 'Round robin';

  @override
  String get distributionRoundRobinHint =>
      'Hands new conversations to each eligible employee in turn. No period is involved, so time passing never resets the order.';

  @override
  String get distributionSaved => 'Distribution method saved';

  @override
  String get rotationTitle => 'Rotation order';

  @override
  String get rotationHint =>
      'Whose turn is next, oldest first. The period above is not used in this mode.';

  @override
  String rotationAccount(String name) {
    return 'Rotation for $name';
  }

  @override
  String get rotationNever => 'No turn taken yet';

  @override
  String get rotationNext => 'Next in turn';

  @override
  String rotationBehind(int count) {
    return '$count ahead in turn';
  }

  @override
  String rotationReceivedInfo(int count) {
    return '$count received (not used for ordering)';
  }

  @override
  String get rotationEmpty => 'Nobody can receive conversations right now.';

  @override
  String get dashboardRotationTitle => 'Turn order';

  @override
  String get dashboardRotationInactive =>
      'Round robin isn\'t in use: new conversations go by recent workload, so this order doesn\'t decide who gets them.';

  @override
  String get dashboardOpenRouting => 'Open routing settings';

  @override
  String get dashboardRotationViewAll => 'View full order';

  @override
  String get intelligenceLeadScoreTitle => 'Lead score';

  @override
  String get possiblePurchaseTitle => 'Possible purchase detected';

  @override
  String purchaseClaimSaysOrdered(String name) {
    return '$name says they have placed an order. Scenario has no access to payment records, so this is unverified.';
  }

  @override
  String purchaseClaimSaysPaid(String name) {
    return '$name says they have paid. Scenario has no access to payment records, so this is unverified.';
  }

  @override
  String get theCustomerLabel => 'The customer';

  @override
  String get markSoldTooltip => 'Sold';

  @override
  String get confirmPurchaseForbiddenMessage =>
      'You don\'t have permission to confirm purchases.';

  @override
  String get confirmPurchaseAction => 'Confirm purchase';

  @override
  String get purchaseNotePlaceholder =>
      'Optional note (e.g. how you verified it)';

  @override
  String get confirmingRecordsHint =>
      'Confirming records your name and the time. It does not charge or verify any payment.';

  @override
  String get needsConfirmRightsMessage =>
      'An employee with confirmation rights needs to review this claim.';

  @override
  String purchaseConfirmedBy(String name) {
    return 'Confirmed by $name.';
  }

  @override
  String purchaseConfirmedByOn(String name, String when) {
    return 'Confirmed by $name on $when.';
  }

  @override
  String get stageLead => 'Lead';

  @override
  String get stageUncertain => 'Uncertain';

  @override
  String get purchaseStatusIntentDetected => 'Intent detected';

  @override
  String get purchaseStatusSaysOrdered => 'Says ordered';

  @override
  String get purchaseStatusSaysPaid => 'Says paid';

  @override
  String get purchaseStatusAgentConfirmed => 'Confirmed by employee';

  @override
  String get purchaseStatusCancelled => 'Cancelled';

  @override
  String get purchaseStatusRefundMentioned => 'Refund mentioned';

  @override
  String get sentimentPositive => 'Positive';

  @override
  String get sentimentNeutral => 'Neutral';

  @override
  String get sentimentNegative => 'Negative';

  @override
  String get sentimentMixed => 'Mixed';

  @override
  String get levelLow => 'Low';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHigh => 'High';

  @override
  String get needsReplyFilter => 'Needs reply';

  @override
  String needsReplyCountSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations need a reply',
      one: '1 conversation needs a reply',
    );
    return '$_temp0';
  }

  @override
  String tabCountSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
    );
    return '$_temp0';
  }

  @override
  String get needsReplySortLabel => 'Sort conversations';

  @override
  String get inboxSortLongestWaiting => 'Longest waiting';

  @override
  String get inboxSortNewest => 'Newest';

  @override
  String get inboxDateAllTime => 'All time';

  @override
  String get inboxDateLast30Days => 'Last 30 days';

  @override
  String get inboxDateCustom => 'Custom range';

  @override
  String get inboxDateInvalidRange =>
      'The start date must not be after the end date.';

  @override
  String waitingFor(String duration) {
    return 'Waiting $duration';
  }

  @override
  String get needsReplyEmptyTitle => 'Nobody is waiting for a reply';

  @override
  String get needsReplyEmptyMessage =>
      'Every customer who wrote has had an answer.';

  @override
  String get conversationNoLongerAvailable =>
      'This conversation is no longer available to you.';

  @override
  String get teamWorkloadEmployee => 'Employee';

  @override
  String get teamWorkloadReceived => 'Received';

  @override
  String get teamWorkloadEmptyTitle => 'Nothing assigned';

  @override
  String get teamWorkloadEmptyHint =>
      'Conversations assigned to agents will show up here.';

  @override
  String get notificationChannelMessagesName => 'Customer messages';

  @override
  String get notificationChannelMessagesDescription =>
      'New messages from customers in your conversations';

  @override
  String get notificationChannelUpdatesName => 'Conversation updates';

  @override
  String get notificationChannelUpdatesDescription =>
      'Assignments, review requests and other conversation activity';

  @override
  String notificationNewMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String notificationFromConversations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $count conversations',
      one: 'From 1 conversation',
    );
    return '$_temp0';
  }

  @override
  String notificationLatestFrom(String name) {
    return 'Latest: $name';
  }

  @override
  String get notificationNewMessageTitle => 'New message';

  @override
  String get notificationUnknownCustomer => 'Customer';

  @override
  String get notificationSelfName => 'You';

  @override
  String get notificationPreviewsLabel => 'Message previews in notifications';

  @override
  String get notificationPreviewsHint =>
      'When off, notifications only say that a new message arrived — no customer name or message text.';

  @override
  String get teamWorkloadReceivedTooltip =>
      'Conversations handed to this employee during the selected window, from the assignment history. A later reassignment never changes it.';

  @override
  String get teamWorkloadReplied => 'Replied';

  @override
  String get teamWorkloadRepliedTooltip =>
      'Of the conversations handed to this employee in the selected window, how many they themselves answered. An automatic reply, a colleague\'s reply, or a message sent from WhatsApp\'s own app does not count.';

  @override
  String get teamWorkloadSaleCompleted => 'Sold';

  @override
  String get teamWorkloadSaleCompletedTooltip =>
      'Of the conversations handed to this employee in the selected window, how many ended in a confirmed sale. Credited to whoever was holding the conversation when the sale was recorded, not to whoever pressed the button.';

  @override
  String teamWorkloadRowSemantics(
    String name,
    String received,
    String replied,
    String sales,
  ) {
    return '$name: $received received, $replied replied, $sales sales';
  }

  @override
  String galleryCounter(String current, String all) {
    return '$current / $all';
  }

  @override
  String galleryCounterMore(String current, String all) {
    return '$current / $all+';
  }

  @override
  String galleryCounterSemantics(String current, String all) {
    return 'Image $current of $all';
  }

  @override
  String galleryCounterMoreSemantics(String current, String all) {
    return 'Image $current of at least $all';
  }

  @override
  String get galleryPreviousImage => 'Previous image';

  @override
  String get galleryNextImage => 'Next image';

  @override
  String get galleryLoadingEarlier => 'Loading earlier images…';

  @override
  String get galleryEarlierFailed => 'Couldn\'t load earlier images.';

  @override
  String get galleryImageFailed => 'Couldn\'t load this image.';

  @override
  String get galleryRotateImage => 'Rotate image';

  @override
  String get galleryImageTitle => 'Image attachment';

  @override
  String get galleryFromCustomer => 'From the customer';

  @override
  String get galleryFromTeam => 'From the team';

  @override
  String galleryFromSender(String name) {
    return 'From $name';
  }

  @override
  String get attachContactAction => 'Contact';

  @override
  String get contactShareTitle => 'Share contact';

  @override
  String get contactSendAction => 'Send';

  @override
  String get contactChangeAction => 'Change';

  @override
  String get contactNoPhone => 'This contact has no phone number to share.';

  @override
  String get contactPickerUnavailable => 'Couldn\'t open your contacts.';

  @override
  String get contactMessageLabel => 'Contact';

  @override
  String get contactCopyNumberAction => 'Copy number';

  @override
  String get contactNumberCopied => 'Number copied';

  @override
  String get phoneTypeMobile => 'Mobile';

  @override
  String get phoneTypeHome => 'Home';

  @override
  String get phoneTypeWork => 'Work';

  @override
  String get phoneTypeMain => 'Main';

  @override
  String get dateFilterLastHour => 'Last hour';

  @override
  String get dateFilterLast24Hours => 'Last 24 hours';

  @override
  String get dashboardPeriodUpdating => 'Updating for the selected period';

  @override
  String get dashboardPeriodFailed =>
      'Couldn\'t load this period. The figures below are from the previous selection.';

  @override
  String teamWorkloadPeriod(String period) {
    return 'Period: $period';
  }

  @override
  String get transferTeamAction => 'Transfer to team';

  @override
  String get transferTeamTitle => 'Transfer conversation to another team';

  @override
  String get transferTeamBody =>
      'Responsibility moves to the receiving team: the current assignee is released, and the conversation is assigned inside that team automatically.';

  @override
  String get transferTeamField => 'Team';

  @override
  String get transferTeamPlaceholder => 'Choose a team';

  @override
  String transferTeamUnstaffed(String name) {
    return '$name · no members';
  }

  @override
  String get transferTeamNote => 'Note (optional)';

  @override
  String get transferTeamNoteHint => 'What the receiving team needs to know';

  @override
  String get transferTeamSubmit => 'Transfer';

  @override
  String transferTeamDone(String team) {
    return 'Transferred to $team';
  }

  @override
  String get transferTeamNoTeams =>
      'There is no other active team to transfer to.';

  @override
  String get transferTeamLoadFailed => 'Couldn\'t load the teams.';

  @override
  String transferTeamCurrent(String team) {
    return 'Current team: $team';
  }

  @override
  String get transferTeamNoCurrent => 'No team yet';

  @override
  String conversationTeamSemantics(String team) {
    return 'Team: $team';
  }

  @override
  String get historyTeamTransferred => 'Transferred to another team';

  @override
  String get teamLeadersLabel => 'Leaders';

  @override
  String get deactivateTeamAction => 'Deactivate team';

  @override
  String get reactivateTeamAction => 'Reactivate team';

  @override
  String teamReactivatedSnackbar(String name) {
    return '$name reactivated';
  }

  @override
  String teamMoreMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more members',
      one: 'and 1 more member',
    );
    return '$_temp0';
  }

  @override
  String get teamFormRoutingNote =>
      'Teams organise people and set what a team leader can see. A team\'s channel responsibilities decide which new conversations it is offered first; they never change who can see a conversation.';

  @override
  String get teamFormInfoSection => 'Team details';

  @override
  String get teamFormNamePlaceholder => 'Arabic Customer Service';

  @override
  String get teamFormDescriptionPlaceholder => 'What this team handles';

  @override
  String get teamFormLanguageHelper => 'Language code, e.g. ar or en';

  @override
  String get teamFormColorPickerTitle => 'Team colour';

  @override
  String get teamFormColorHexLabel => 'Hex code';

  @override
  String get teamFormColorInvalid =>
      'Enter a colour as # followed by six hex digits.';

  @override
  String teamFormColorSwatch(String hex) {
    return 'Colour $hex';
  }

  @override
  String get teamFormColorApply => 'Use colour';

  @override
  String teamFormMembersSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String teamFormLeadersSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leaders',
      one: '1 leader',
    );
    return '$_temp0';
  }

  @override
  String get teamFormMembersHint =>
      'Tick the people in this team. Tap Leader to make someone a team leader.';

  @override
  String get teamFormLeaderToggle => 'Leader';

  @override
  String teamFormMakeLeader(String name) {
    return 'Make $name a leader';
  }

  @override
  String teamFormRemoveLeader(String name) {
    return 'Remove $name as leader';
  }

  @override
  String get teamFormSearchPeople => 'Search people';

  @override
  String teamFormNoPersonMatch(String query) {
    return 'No one matches “$query”.';
  }

  @override
  String get teamFormNoEmployees => 'No active employees yet.';

  @override
  String get teamFormCreateAction => 'Create team';

  @override
  String get teamFormSaveChangesAction => 'Save changes';

  @override
  String get teamFormFixFields => 'Please fix the highlighted fields.';

  @override
  String get teamResponsibilityNotVisibility =>
      'This only decides who is offered new conversations first. It does not change who can see conversations.';

  @override
  String teamResponsibilityAllOf(String accounts) {
    return 'All $accounts';
  }

  @override
  String teamResponsibilitySelectedOf(String accounts) {
    return 'Selected $accounts';
  }

  @override
  String teamResponsibilitySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts selected',
      one: '1 account selected',
    );
    return '$_temp0';
  }

  @override
  String get teamAccountsWhatsapp => 'WhatsApp numbers';

  @override
  String get teamAccountsFacebook => 'Facebook Pages';

  @override
  String get teamAccountsInstagram => 'Instagram accounts';

  @override
  String get teamAccountsTiktok => 'TikTok accounts';

  @override
  String get teamResponsibilityIncludesFuture =>
      'Includes accounts connected later.';

  @override
  String get teamResponsibilityModeLabel => 'Mode';

  @override
  String get teamResponsibilityFlexible => 'Flexible';

  @override
  String get teamResponsibilityStrict => 'Strict';

  @override
  String get teamResponsibilityFlexibleHint =>
      'The people named here are offered the conversation first. If none of them can take it, your routing settings decide who else may.';

  @override
  String get teamResponsibilityStrictHint =>
      'Work on this account never leaves the people named here. If none of them can take a conversation it stays unassigned.';

  @override
  String teamResponsibilityNoAccounts(String accounts) {
    return 'No $accounts connected yet.';
  }

  @override
  String get teamResponsibilitySearchAccounts => 'Search accounts';

  @override
  String teamResponsibilityNoAccountMatch(String query) {
    return 'No account matches “$query”.';
  }

  @override
  String get teamResponsibilityNotConnected => 'Not connected';

  @override
  String teamResponsibilityChooseAccount(String provider) {
    return 'Choose at least one account for $provider, or pick another option.';
  }

  @override
  String teamResponsibilityRedundantRules(String providers) {
    return 'This team also has rules for individual $providers accounts that “All accounts” already covers. Saving a change to its responsibilities removes them.';
  }

  @override
  String get teamResponsibilityAccountsLoadFailed =>
      'Couldn\'t load the connected accounts.';

  @override
  String get aiSuggestAction => 'AI Suggest';

  @override
  String get aiSuggestGenerating => 'Generating suggestion…';

  @override
  String get aiSuggestFailed => 'Couldn\'t create a suggestion';

  @override
  String get aiSuggestRegenerate => 'Regenerate';

  @override
  String get aiSuggestNotSentHint => 'Nothing is sent until you press Send.';

  @override
  String get aiSuggestStale =>
      'The conversation has moved on — regenerate the suggestion';

  @override
  String get aiSuggestReady => 'A suggestion is ready.';

  @override
  String get aiSuggestUse => 'Use reply';

  @override
  String get aiSuggestUnavailable =>
      'AI suggestions aren\'t available for this conversation.';

  @override
  String get aiSuggestEmpty =>
      'The AI didn\'t return a usable reply. Your text is unchanged.';

  @override
  String get aiSuggestNotInKb => 'No reliable answer in the knowledge base';

  @override
  String get aiSuggestNotInKbHint =>
      'Nothing here answers this. Write the reply yourself, or add the knowledge so next time it can.';

  @override
  String get aiSuggestAttachmentNeeded =>
      'AI suggestion unavailable — this message needs an attachment reviewed';

  @override
  String get aiSuggestNoCustomerMessage => 'Nothing to reply to yet';

  @override
  String get aiSuggestNoKnowledgeBase =>
      'No knowledge base has been set up yet';

  @override
  String get aiSuggestConflict =>
      'Conflicting information in the knowledge base';

  @override
  String get aiSuggestConflictHint =>
      'Two or more sources would answer this differently. Nothing is suggested until one of them is corrected.';

  @override
  String aiSuggestConflictSources(String sources) {
    return 'Sources that disagree: $sources';
  }

  @override
  String get aiSuggestReplaceTitle => 'Replace what you have written?';

  @override
  String get aiSuggestReplaceBody =>
      'Your reply box already has text. Replace it with the suggestion, or add the suggestion below it.';

  @override
  String get aiSuggestKeepMine => 'Keep mine';

  @override
  String get aiSuggestAddBelow => 'Add below';

  @override
  String get aiSuggestReplace => 'Replace';

  @override
  String get aiSuggestDiscard => 'Discard';

  @override
  String get aiSuggestHeading => 'AI suggestion';

  @override
  String conversationHeaderPhoneSemantics(String phone) {
    return 'Phone $phone';
  }

  @override
  String conversationHeaderChannelSemantics(String channel) {
    return 'Channel: $channel';
  }

  @override
  String conversationHeaderAccountSemantics(String account) {
    return 'Account: $account';
  }

  @override
  String get teamAssignTitle => 'Assignment';

  @override
  String get teamAssignBody =>
      'A conversation belongs to a team. The employee is whoever is working it inside that team.';

  @override
  String get teamAssignTeamLabel => 'Team';

  @override
  String get teamAssignTeamPlaceholder => 'Choose a team';

  @override
  String teamAssignSystemTeamOption(String team) {
    return '$team — all employees';
  }

  @override
  String get teamAssignNoTeams => 'No active teams yet.';

  @override
  String get teamAssignLoadFailed => 'Couldn\'t load the teams.';

  @override
  String get teamAssignTeamChangeNote =>
      'Changing the team releases the current employee and their claim.';

  @override
  String get teamAssignWho => 'Employee';

  @override
  String get teamAssignEmployeePlaceholder => 'Choose an employee';

  @override
  String teamAssignEmptyTeam(String team) {
    return '$team has nobody who can be assigned work yet.';
  }

  @override
  String get teamAssignModeEmployee => 'Assign to a specific employee';

  @override
  String get teamAssignModeAuto =>
      'Auto assign — let routing choose inside this team';

  @override
  String get teamAssignModeUnassigned => 'Leave unassigned';

  @override
  String get teamAssignUnassignedHint =>
      'The team keeps the conversation. Unassigning an employee does not remove it from the team.';

  @override
  String get teamAssignNote => 'Note (optional)';

  @override
  String get teamAssignSubmit => 'Save assignment';

  @override
  String get teamAssignFailed => 'Could not change the assignment.';

  @override
  String get teamAssignChooseTeam => 'Choose a team first.';

  @override
  String get teamAssignChooseEmployee =>
      'Choose an employee, or pick auto assign.';

  @override
  String get teamAssignChange => 'Change assignment';

  @override
  String teamAssignResultAssigned(String team, String name) {
    return 'Assignment saved — $team, $name';
  }

  @override
  String teamAssignResultUnassigned(String team) {
    return 'Assignment saved — $team, unassigned';
  }

  @override
  String get unassignEmployeeAction => 'Unassign employee';

  @override
  String unassignEmployeeStays(String team) {
    return 'Stays with $team';
  }

  @override
  String unassignEmployeeDone(String team) {
    return 'Unassigned — the conversation stays with $team';
  }

  @override
  String teamUnassignedBadge(String team) {
    return '$team · Unassigned';
  }

  @override
  String get conversationHeaderUnassigned => 'Unassigned';

  @override
  String get conversationHeaderNoTeam => 'No team';

  @override
  String transferTeamDoneAssigned(String team, String name) {
    return 'Transferred to $team — assigned to $name';
  }

  @override
  String transferTeamDoneUnassigned(String team) {
    return 'Transferred to $team — waiting for someone in the team';
  }

  @override
  String get systemTeamBadge => 'System';

  @override
  String get systemTeamMembers => 'All eligible employees';

  @override
  String get systemTeamNote =>
      'Managed automatically. Every eligible employee belongs to it, and it owns the accounts no team is explicitly responsible for.';

  @override
  String get teamImpactTitle => 'This will reassign work';

  @override
  String teamImpactAffected(int count, String team) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count active conversations in $team are assigned to the people being removed.',
      one:
          '1 active conversation in $team is assigned to the people being removed.',
    );
    return '$_temp0';
  }

  @override
  String teamImpactRedistribute(int count) {
    return '$count can be redistributed now.';
  }

  @override
  String teamImpactStranded(int count, String team) {
    return '$count will remain unassigned in $team because no eligible replacement exists.';
  }

  @override
  String teamImpactUnstaffed(String team, int count) {
    return 'This change leaves $team with no employee who can be assigned work. Its $count active conversations stay with the team, unassigned.';
  }

  @override
  String teamImpactStays(String team) {
    return 'The conversations stay with $team. They never follow an employee to another team.';
  }

  @override
  String get teamImpactConfirm => 'Save and redistribute';

  @override
  String get markersSectionTitle => 'Markers';

  @override
  String get markersSectionHint =>
      'These label the conversation for a team\'s workflow. They do not change the conversation\'s status.';

  @override
  String get markersEveryone => 'Everyone';

  @override
  String get markersAdd => 'Add marker';

  @override
  String get markersPickerTitle => 'Add a marker';

  @override
  String get markersPickerEmpty => 'No markers available to you yet.';

  @override
  String get markersApplied => 'Marker applied.';

  @override
  String get markersRemoved => 'Marker removed.';

  @override
  String markersRemoveOne(String label) {
    return 'Remove $label';
  }

  @override
  String get markersArchived => 'Archived marker';

  @override
  String get markersFailed => 'Could not update the marker.';

  @override
  String get markersForbidden =>
      'You don\'t have permission to change markers.';

  @override
  String get markersLoadFailed => 'Couldn\'t load the markers.';

  @override
  String markerChipSemantics(String label) {
    return 'Marker: $label';
  }

  @override
  String primaryMarkerApplied(String label) {
    return '$label — applied';
  }

  @override
  String primaryMarkerNotApplied(String label) {
    return '$label — not applied';
  }

  @override
  String markerHistoryApplied(String label) {
    return 'Marker applied: “$label”';
  }

  @override
  String markerHistoryRemoved(String label) {
    return 'Marker removed: “$label”';
  }

  @override
  String get confirmSaleActionHint =>
      'Records the customer\'s purchase. It does not change the conversation\'s status.';

  @override
  String get entryTeamsTitle => 'Incoming routing';

  @override
  String get entryTeamsBody =>
      'Where a message arriving on each account is sent. An account can feed several teams; each conversation still belongs to one.';

  @override
  String get entryTeamsNewOnly =>
      'This changes where new conversations enter. Conversations that already exist keep their team.';

  @override
  String get entryTeamsLive => 'Live';

  @override
  String get entryTeamsNotLive => 'Not live';

  @override
  String get entryTeamsNotConfigured => 'Not configured';

  @override
  String entryTeamsNotConfiguredHint(String team) {
    return 'Nothing routes this account. Its conversations go to $team until you choose one.';
  }

  @override
  String entryTeamsNotConfiguredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts are not configured',
      one: '1 account is not configured',
    );
    return '$_temp0';
  }

  @override
  String get entryTeamsInherited => 'From the channel rule';

  @override
  String get entryTeamsExplicit => 'Set here';

  @override
  String get entryTeamsInheritHint =>
      'Follows the channel\'s rule, or the system team when no rule covers it.';

  @override
  String get entryTeamsSaved => 'Entry team updated';

  @override
  String get entryTeamsSaveFailed => 'Could not change the entry team.';

  @override
  String get entryTeamsNoConnections => 'No connected accounts yet.';

  @override
  String get entryTeamsLoadFailed => 'Could not load the incoming routing.';

  @override
  String get entryTeamsRoutableNone =>
      'Nobody can be assigned work in this team';

  @override
  String get entryTeamsSystemTeamNote =>
      'System team — every eligible employee';

  @override
  String get entryTeamsNotAvailable =>
      'Incoming routing isn\'t available for your account.';

  @override
  String get entryTeamsForbidden =>
      'You don\'t have permission to change incoming routing.';

  @override
  String get teamIncomingLabel => 'Incoming';

  @override
  String teamIncomingAccountSemantics(String channel, String account) {
    return '$channel account: $account';
  }

  @override
  String teamIncomingMoreSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more accounts',
      one: '1 more account',
    );
    return '$_temp0';
  }

  @override
  String get entryTeamsReceivingTeams => 'Receiving teams';

  @override
  String entryTeamsTeamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teams',
      one: '1 team',
    );
    return '$_temp0';
  }

  @override
  String entryTeamsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teams will receive new conversations',
      one: '1 team will receive new conversations',
    );
    return '$_temp0';
  }

  @override
  String get entryTeamsInheritedCaption =>
      'Chosen by the channel\'s rule. Pick teams here to set this account\'s own.';

  @override
  String entryTeamsInheritedChip(String team) {
    return '$team — from the channel rule';
  }

  @override
  String entryTeamsSelectedChip(String team) {
    return '$team — receives new conversations';
  }

  @override
  String get customStatesSection => 'Custom states';

  @override
  String get customStateCreateAction => 'Create custom state';

  @override
  String get customStateCreateTitle => 'New conversation state';

  @override
  String get customStateCreateBody =>
      'A word your team uses for this kind of conversation.';

  @override
  String get customStateName => 'Name';

  @override
  String get customStateNameRequired => 'Give the state a name.';

  @override
  String get customStateBaseStatus => 'Behaves as';

  @override
  String get customStateBaseStatusHint =>
      'The built-in status this state stands for. It decides what the system does — SLAs, inbox counts, routing — and cannot be changed afterwards.';

  @override
  String get customStateColor => 'Colour';

  @override
  String customStateColorOption(String color) {
    return 'Colour $color';
  }

  @override
  String get customStatePreview => 'Preview';

  @override
  String get customStatePreviewPlaceholder => 'Your state';

  @override
  String get customStateCreate => 'Create and apply';

  @override
  String get customStateCreating => 'Creating…';

  @override
  String get customStateCreateFailed => 'The state could not be created.';

  @override
  String get customStateManage => 'Manage';

  @override
  String get customStateManageTitle => 'Conversation states';

  @override
  String get customStateManageBody =>
      'Your own words for where a conversation stands. Each one sits over a built-in status, which is what the rest of the system keeps reading.';

  @override
  String get customStatesEmpty => 'No custom states yet.';

  @override
  String get customStateEditTitle => 'Edit state';

  @override
  String get customStateEditAction => 'Edit';

  @override
  String get customStateSaved => 'Saved.';

  @override
  String get customStateUpdateFailed => 'That change could not be saved.';

  @override
  String get customStateArchive => 'Archive';

  @override
  String customStateArchiveTitle(String label) {
    return 'Archive “$label”?';
  }

  @override
  String get customStateArchiveExplained =>
      'Archiving keeps the state on the conversations already in it and stops it being offered for new ones.';

  @override
  String get customStateArchived => 'State archived.';

  @override
  String customStateInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
      zero: 'Not in use',
    );
    return '$_temp0';
  }

  @override
  String get customStatesLoadFailed => 'Couldn\'t load the custom states.';

  @override
  String get customStateForbidden =>
      'You don\'t have permission to manage conversation states.';

  @override
  String get customersSearchHint => 'Search customers by name or phone';

  @override
  String get customersSearchClear => 'Clear search';

  @override
  String get lifecycleUnknown => 'Unknown';

  @override
  String get lifecycleNewCustomer => 'New customer';

  @override
  String get lifecycleProspect => 'Prospect';

  @override
  String get lifecycleExistingCustomer => 'Existing customer';

  @override
  String get lifecycleRepeatBuyer => 'Repeat buyer';

  @override
  String get customerQuickCopy => 'Copy number';

  @override
  String get customerQuickEdit => 'Edit';

  @override
  String get customerSectionBasic => 'Basic information';

  @override
  String get customerSectionChannels => 'Channels';

  @override
  String get customerSectionInsights => 'Customer insights';

  @override
  String get customerSectionPurchases => 'Purchases & orders';

  @override
  String get customerSectionConversations => 'Conversations';

  @override
  String get customerNoContactDetails => 'No contact details yet.';

  @override
  String get moreTabTeamMarkers => 'Team markers';

  @override
  String get statesLifecycleNote =>
      'These change the conversation\'s actual status — whether it is open, waiting or finished.';

  @override
  String get statesSystemSection => 'Built-in states';

  @override
  String get statesCustomSection => 'Your states';

  @override
  String get statesAddState => 'Add state';

  @override
  String get statesShowArchived => 'Show archived';

  @override
  String get statesHideArchived => 'Hide archived';

  @override
  String get statesHide => 'Hide';

  @override
  String get statesShow => 'Show';

  @override
  String get statesHidden => 'Hidden';

  @override
  String get statesRename => 'Rename';

  @override
  String statesRenameTitle(String name) {
    return 'Rename “$name”';
  }

  @override
  String statesDefaultName(String name) {
    return 'Default: $name';
  }

  @override
  String get statesRestoreDefaultName => 'Restore default name';

  @override
  String get statesSystemExplained =>
      'Hiding a built-in state removes it from the status menus. It keeps working everywhere else — conversations already in it keep it, automations still use it, and reports still count it. One way to finish a conversation and one way to reopen one must stay visible.';

  @override
  String get statesRenameExplained =>
      'Renaming a built-in state changes only the word your team reads. The conversation keeps the same underlying status, so SLAs, routing, filters and reports are unaffected, and other organizations keep their own names.';

  @override
  String get statesRestore => 'Restore';

  @override
  String get statesArchived => 'Archived';

  @override
  String get statesEmpty =>
      'No custom states yet. Create one from a conversation\'s status menu, or here.';

  @override
  String get statesCreate => 'Create';

  @override
  String get statesResolveSection => 'Who may resolve';

  @override
  String get statesResolveBody =>
      'By default anyone who can change a status may finish a conversation. Choose teams to allow it only for conversations those teams own — it is always the owning team, never the team of whoever is working on it.';

  @override
  String get statesResolveNoRestriction => 'No restriction';

  @override
  String get statesResolveNoRestrictionBody =>
      'Every team may finish a conversation, subject to the usual role permissions.';

  @override
  String get statesResolveRestrictedBody =>
      'Only conversations owned by the selected teams can be resolved or closed. Reopening is never restricted, and conversations with no owning team are unaffected.';

  @override
  String get statesResolveGlobalTeam => 'Global';

  @override
  String get statesResolveArchivedTeam => 'Archived';

  @override
  String get statesResolveClear => 'Remove restriction';

  @override
  String get markersShowArchived => 'Show archived';

  @override
  String get markersHideArchived => 'Hide archived';

  @override
  String get markersArchivedNote =>
      'Archived markers stay on the conversations wearing them and stay in the history. They are not offered for new conversations, and the name is free to use again.';

  @override
  String get markersEmpty => 'No markers yet.';

  @override
  String get markersEmptyHint =>
      'Add one to let a team classify the conversations it works on.';

  @override
  String get markersPrimaryBadge => 'Main button';

  @override
  String markersInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
    );
    return '$_temp0';
  }

  @override
  String get markersInUseNone => 'Not used yet';

  @override
  String get markersCreateTitle => 'New marker';

  @override
  String get markersCreateBody =>
      'A word one of your teams uses to classify a conversation.';

  @override
  String get markersEditTitle => 'Edit marker';

  @override
  String get markersNamePlaceholder => 'Sale completed';

  @override
  String get markersNameRequired => 'Give the marker a name.';

  @override
  String get markersScopeLabel => 'Who uses it';

  @override
  String get markersScopeTeam => 'One team';

  @override
  String get markersTeamRequired => 'Choose a team.';

  @override
  String get markersTeamPlaceholder => 'Select a team';

  @override
  String get markersPrimaryLabel =>
      'Show as the main conversation button for this team';

  @override
  String get markersPrimaryLabelGlobal =>
      'Use as the default conversation button';

  @override
  String get markersPrimaryHint =>
      'One per team. Choosing a new one replaces the current main button for that team.';

  @override
  String get markersCreated => 'Marker added.';

  @override
  String get markersUpdated => 'Marker saved.';

  @override
  String get markersArchivedToast => 'Marker archived.';

  @override
  String get markersRestoredToast => 'Marker restored.';

  @override
  String get markersNoTeamsForScope => 'No active teams yet.';

  @override
  String get teamWorkflowTitle => 'Team workflow';

  @override
  String get teamWorkflowSubtitle =>
      'Built from recorded team ownership, never from who owns a conversation today. Each figure counts the conversations a team was given in this window.';

  @override
  String get teamWorkflowCoverageComplete =>
      'Every conversation in this window has a recorded team.';

  @override
  String teamWorkflowCoveragePartial(int count, int total, String label) {
    return '$count of $total conversations in this window have no recorded team. They are reported as $label rather than assigned to anybody.';
  }

  @override
  String teamWorkflowHistoryFrom(String date) {
    return 'Team history starts $date.';
  }

  @override
  String get teamWorkflowNoHistory =>
      'No team ownership has been recorded yet, so there is nothing to report.';

  @override
  String get teamWorkflowEmpty => 'No team activity in this window.';

  @override
  String get teamWorkflowTeamsTitle => 'Team performance';

  @override
  String get teamWorkflowReceived => 'Received';

  @override
  String get teamWorkflowReplied => 'Replied';

  @override
  String get teamWorkflowResolved => 'Resolved';

  @override
  String get teamWorkflowMarked => 'Marked';

  @override
  String get teamWorkflowTransferredAway => 'Handed on';

  @override
  String get teamWorkflowCustomers => 'Customers';

  @override
  String get teamWorkflowChannels => 'Channel to team';

  @override
  String get teamWorkflowChannelsHint =>
      'Where each channel\'s conversations entered the workflow.';

  @override
  String get teamWorkflowMarkers => 'Markers used';

  @override
  String get teamWorkflowMarkersHint =>
      'Grouped by the label recorded at the time, so renaming a marker does not rewrite the past.';

  @override
  String teamWorkflowMarkerApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Applied $count times',
      one: 'Applied once',
    );
    return '$_temp0';
  }

  @override
  String get teamWorkflowTransitions => 'Handoffs between teams';

  @override
  String teamWorkflowTransitionSemantics(String from, String to, int count) {
    return '$from to $to: $count';
  }

  @override
  String get teamWorkflowResolution => 'Resolution';

  @override
  String get teamWorkflowUndone => 'Undone';

  @override
  String get teamWorkflowReopened => 'Reopened';

  @override
  String get teamWorkflowResolutionHint =>
      'Undone and reopened are counted separately: one says the resolve was a mistake, the other that the customer came back.';

  @override
  String get teamWorkflowNothingRecorded => 'Nothing recorded in this window.';

  @override
  String get loginDeviceLimitReachedError =>
      'This account has reached its authorized device limit. Please contact your administrator to authorize another device or revoke an existing device.';

  @override
  String get receivedBreakdownTitle => 'Received breakdown';

  @override
  String receivedBreakdownFor(String name, String n) {
    return 'Received breakdown for $name: $n';
  }

  @override
  String get receivedBreakdownStill => 'Still assigned to employee';

  @override
  String get receivedBreakdownElsewhere => 'Reassigned to another employee';

  @override
  String get receivedBreakdownUnassigned => 'Currently unassigned';

  @override
  String get receivedBreakdownTotal => 'Received in this period';

  @override
  String get receivedBreakdownHint =>
      'Received is a count of hand-overs during the selected period, so some of them may no longer be in this employee\'s inbox.';

  @override
  String get repliedBreakdownTitle => 'Received & reply breakdown';

  @override
  String repliedBreakdownFor(String name, String n) {
    return 'Received and reply breakdown for $name: $n replied';
  }

  @override
  String repliedBreakdownOutOf(String n) {
    return 'Out of $n received conversations:';
  }

  @override
  String get repliedBreakdownPersonally => 'Personally replied by employee';

  @override
  String get repliedBreakdownOfUnreplied =>
      'Of those not personally replied to:';

  @override
  String get repliedBreakdownNeedsTheirReply => 'Still needs their reply';

  @override
  String get repliedBreakdownElsewhere => 'Reassigned to another employee';

  @override
  String get repliedBreakdownUnassigned => 'Currently unassigned';

  @override
  String get repliedBreakdownExpired => 'Reply window expired';

  @override
  String get repliedBreakdownHandled => 'Handled without their reply';

  @override
  String get repliedBreakdownHandledAcknowledged =>
      'marked as needing no reply';

  @override
  String get repliedBreakdownHandledReplied => 'a reply was already sent';

  @override
  String get repliedBreakdownHandledClosed => 'closed, or nothing was waiting';

  @override
  String get repliedBreakdownLiveNow =>
      'Currently needing a reply now within this cohort';

  @override
  String get repliedBreakdownLiveHint =>
      'A live count, so it can include conversations the employee already replied to once — the customer has written again since.';
}
