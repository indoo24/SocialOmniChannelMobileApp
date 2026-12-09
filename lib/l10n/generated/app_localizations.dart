import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Settings screen app bar title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Fallback title for the foreground push banner, used only if the server payload carries no notification.title
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get newActivityBannerTitle;

  /// No description provided for @tabChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get tabChannels;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get tabSecurity;

  /// No description provided for @tabAssignment.
  ///
  /// In en, this message translates to:
  /// **'Routing'**
  String get tabAssignment;

  /// No description provided for @signOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutDialogTitle;

  /// No description provided for @signOutDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'You will stop receiving new conversations on this device.'**
  String get signOutDialogMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @availabilitySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'AVAILABILITY'**
  String get availabilitySectionTitle;

  /// No description provided for @availabilityHint.
  ///
  /// In en, this message translates to:
  /// **'Only ONLINE receives automatically assigned conversations.'**
  String get availabilityHint;

  /// No description provided for @availabilityOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get availabilityOnline;

  /// No description provided for @availabilityAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get availabilityAway;

  /// No description provided for @availabilityOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On break'**
  String get availabilityOnBreak;

  /// No description provided for @availabilityOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get availabilityOffline;

  /// No description provided for @organizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organizationLabel;

  /// Employee's visibility scope shown under their role
  ///
  /// In en, this message translates to:
  /// **'Visibility: {scope}'**
  String visibilityLabel(String scope);

  /// No description provided for @preferencesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferencesSectionTitle;

  /// No description provided for @securitySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'SECURITY'**
  String get securitySectionTitle;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get newPasswordHint;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChangedMessage;

  /// No description provided for @updatePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePasswordButton;

  /// No description provided for @sessionInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'How your session works'**
  String get sessionInfoTitle;

  /// No description provided for @sessionInfoBody.
  ///
  /// In en, this message translates to:
  /// **'This app signs in with an httpOnly session cookie, the same credential the web client uses. Platform tokens for Meta and WhatsApp stay encrypted on the server and are never sent to this device.'**
  String get sessionInfoBody;

  /// No description provided for @noChannelsTitle.
  ///
  /// In en, this message translates to:
  /// **'No channels connected'**
  String get noChannelsTitle;

  /// No description provided for @noChannelsMessage.
  ///
  /// In en, this message translates to:
  /// **'No channels recorded for this customer yet.'**
  String get noChannelsMessage;

  /// No description provided for @channelStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get channelStatusConnected;

  /// No description provided for @channelStatusDegraded.
  ///
  /// In en, this message translates to:
  /// **'Degraded'**
  String get channelStatusDegraded;

  /// No description provided for @channelStatusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get channelStatusError;

  /// No description provided for @channelStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get channelStatusDisconnected;

  /// No description provided for @channelStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending setup'**
  String get channelStatusPending;

  /// No description provided for @channelConversationCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation} other{{count} conversations}}'**
  String channelConversationCount(int count);

  /// No description provided for @muteChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteChannelAction;

  /// No description provided for @unmuteChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteChannelAction;

  /// No description provided for @testChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get testChannelAction;

  /// No description provided for @channelMutedLabel.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get channelMutedLabel;

  /// No description provided for @channelMutedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Muted by {name}'**
  String channelMutedByLabel(String name);

  /// No description provided for @hideChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideChannelAction;

  /// No description provided for @showChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showChannelAction;

  /// No description provided for @hiddenChannelsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden ({count})'**
  String hiddenChannelsSectionTitle(int count);

  /// No description provided for @disconnectChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectChannelAction;

  /// No description provided for @reconnectChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnectChannelAction;

  /// No description provided for @checkStatusChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get checkStatusChannelAction;

  /// No description provided for @connectAnotherNumberAction.
  ///
  /// In en, this message translates to:
  /// **'Connect another number'**
  String get connectAnotherNumberAction;

  /// No description provided for @connectAnotherAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Connect another account'**
  String get connectAnotherAccountAction;

  /// No description provided for @moreActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActionsTooltip;

  /// No description provided for @channelIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'ID: {value}'**
  String channelIdentifierLabel(String value);

  /// No description provided for @channelConnectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Connected {when}'**
  String channelConnectedLabel(String when);

  /// No description provided for @channelLastActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Last activity {when}'**
  String channelLastActivityLabel(String when);

  /// No description provided for @channelNoActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get channelNoActivityLabel;

  /// No description provided for @disconnectChannelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {channel}?'**
  String disconnectChannelDialogTitle(String channel);

  /// No description provided for @disconnectChannelDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the stored credential. The conversation history stays, but no new messages can be sent or received on this channel until it\'s reconnected.'**
  String get disconnectChannelDialogBody;

  /// No description provided for @channelDisconnectedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{channel} disconnected.'**
  String channelDisconnectedSnackbar(String channel);

  /// No description provided for @deleteChannelAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteChannelAction;

  /// No description provided for @deleteChannelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {channel}?'**
  String deleteChannelDialogTitle(String channel);

  /// No description provided for @deleteChannelDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove the disconnected account from your connected channels.'**
  String get deleteChannelDialogBody;

  /// No description provided for @channelDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{channel} removed.'**
  String channelDeletedSnackbar(String channel);

  /// No description provided for @openingBrowserMessage.
  ///
  /// In en, this message translates to:
  /// **'Opening browser…'**
  String get openingBrowserMessage;

  /// No description provided for @couldNotOpenBrowserError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser for this connection.'**
  String get couldNotOpenBrowserError;

  /// No description provided for @manageFromWebOnlyAction.
  ///
  /// In en, this message translates to:
  /// **'Manage from web'**
  String get manageFromWebOnlyAction;

  /// No description provided for @manageFromWebOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'This action is only available from the web app.'**
  String get manageFromWebOnlyHint;

  /// No description provided for @updateTokenAction.
  ///
  /// In en, this message translates to:
  /// **'Update token'**
  String get updateTokenAction;

  /// No description provided for @updateTokenSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Update access token'**
  String get updateTokenSheetTitle;

  /// No description provided for @updateTokenSheetDescription.
  ///
  /// In en, this message translates to:
  /// **'Replace this number\'s access token if it expired or was regenerated in the Meta dashboard.'**
  String get updateTokenSheetDescription;

  /// No description provided for @otherWaysToConnectSection.
  ///
  /// In en, this message translates to:
  /// **'Other ways to connect'**
  String get otherWaysToConnectSection;

  /// No description provided for @addAnotherNumberAction.
  ///
  /// In en, this message translates to:
  /// **'Add another number'**
  String get addAnotherNumberAction;

  /// No description provided for @addAnotherNumberHint.
  ///
  /// In en, this message translates to:
  /// **'via phone number ID and access token'**
  String get addAnotherNumberHint;

  /// No description provided for @addAnotherNumberSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a WhatsApp number'**
  String get addAnotherNumberSheetTitle;

  /// No description provided for @useInstagramTokenAction.
  ///
  /// In en, this message translates to:
  /// **'Use Instagram token'**
  String get useInstagramTokenAction;

  /// No description provided for @useInstagramTokenSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect with an Instagram token'**
  String get useInstagramTokenSheetTitle;

  /// No description provided for @useInstagramTokenSheetDescription.
  ///
  /// In en, this message translates to:
  /// **'Paste an Instagram user token generated from Meta\'s dashboard. This attaches the account the token identifies.'**
  String get useInstagramTokenSheetDescription;

  /// No description provided for @manageFacebookPagesAction.
  ///
  /// In en, this message translates to:
  /// **'Manage Facebook Pages'**
  String get manageFacebookPagesAction;

  /// No description provided for @phoneNumberIdFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number ID'**
  String get phoneNumberIdFieldLabel;

  /// No description provided for @accessTokenFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get accessTokenFieldLabel;

  /// No description provided for @wabaIdFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business Account ID'**
  String get wabaIdFieldLabel;

  /// No description provided for @wabaIdFieldOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — derived from the token when left blank.'**
  String get wabaIdFieldOptionalHint;

  /// No description provided for @instagramTokenFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Instagram access token'**
  String get instagramTokenFieldLabel;

  /// No description provided for @fieldRequiredError.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequiredError;

  /// No description provided for @channelConnectedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{channel} connected.'**
  String channelConnectedSnackbar(String channel);

  /// No description provided for @channelTokenUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Access token updated.'**
  String get channelTokenUpdatedSnackbar;

  /// No description provided for @connectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectAction;

  /// No description provided for @updateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// No description provided for @channelStatusNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get channelStatusNotConnected;

  /// No description provided for @channelStatusComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get channelStatusComingSoon;

  /// No description provided for @connectWhatsAppAction.
  ///
  /// In en, this message translates to:
  /// **'Connect WhatsApp'**
  String get connectWhatsAppAction;

  /// No description provided for @connectInstagramAction.
  ///
  /// In en, this message translates to:
  /// **'Connect Instagram'**
  String get connectInstagramAction;

  /// No description provided for @connectTikTokAction.
  ///
  /// In en, this message translates to:
  /// **'Connect TikTok'**
  String get connectTikTokAction;

  /// No description provided for @enterDetailsManuallyAction.
  ///
  /// In en, this message translates to:
  /// **'Enter details manually'**
  String get enterDetailsManuallyAction;

  /// No description provided for @viaManualTokenHint.
  ///
  /// In en, this message translates to:
  /// **'via phone number ID and access token'**
  String get viaManualTokenHint;

  /// No description provided for @legacyViaPageHint.
  ///
  /// In en, this message translates to:
  /// **'Legacy — via a linked Facebook Page'**
  String get legacyViaPageHint;

  /// No description provided for @tiktokComingSoon.
  ///
  /// In en, this message translates to:
  /// **'TikTok integration will be available soon.'**
  String get tiktokComingSoon;

  /// No description provided for @adminOnlyConnectChannels.
  ///
  /// In en, this message translates to:
  /// **'Only an administrator can connect channels.'**
  String get adminOnlyConnectChannels;

  /// No description provided for @channelDescWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Receive and reply to WhatsApp messages sent to your business number.'**
  String get channelDescWhatsApp;

  /// No description provided for @channelDescFacebook.
  ///
  /// In en, this message translates to:
  /// **'Receive and reply to messages sent to your Facebook Page.'**
  String get channelDescFacebook;

  /// No description provided for @channelDescInstagram.
  ///
  /// In en, this message translates to:
  /// **'Receive and reply to DMs. Connects either through a linked Facebook Page, or directly with an Instagram Login token.'**
  String get channelDescInstagram;

  /// No description provided for @channelDescTiktok.
  ///
  /// In en, this message translates to:
  /// **'Reply to TikTok direct messages from the shared inbox.'**
  String get channelDescTiktok;

  /// No description provided for @noConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnectionTitle;

  /// No description provided for @genericErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericErrorTitle;

  /// No description provided for @genericErrorFallbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get genericErrorFallbackMessage;

  /// Sign-in failed with backend code invalid_credentials. Covers wrong password, unknown address and deactivated account alike — the backend deliberately does not say which.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please check your credentials and try again.'**
  String get loginInvalidCredentialsError;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryButton;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonCloseSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get commonCloseSearch;

  /// No description provided for @timeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeNow;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get navEmployees;

  /// No description provided for @navTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get navTeams;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get navTemplates;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @noAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access'**
  String get noAccessTitle;

  /// No description provided for @noAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your role does not include {section}. Ask an administrator if you need it.'**
  String noAccessMessage(String section);

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get reconnecting;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'That screen does not exist.'**
  String get notFoundMessage;

  /// No description provided for @backToInbox.
  ///
  /// In en, this message translates to:
  /// **'Back to inbox'**
  String get backToInbox;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your Scenario employee account.'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@company.com'**
  String get emailHint;

  /// No description provided for @emailValidationError.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailValidationError;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordValidationError.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordValidationError;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inboxTitle;

  /// No description provided for @searchConversationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations...'**
  String get searchConversationsHint;

  /// Tooltip and screen-reader label of the floating button in the inbox that scrolls the list back to the first conversation
  ///
  /// In en, this message translates to:
  /// **'Scroll to top'**
  String get inboxScrollToTop;

  /// Shown at the end of the inbox list when loading the next batch failed; the conversations already loaded stay, with a Try again button next to it
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more conversations'**
  String get inboxLoadMoreFailed;

  /// Pill shown while scrolled down in the inbox when conversations changed in a way that could not be shown without moving the list; tapping it reloads the list from the top
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get inboxNewActivity;

  /// No description provided for @filtersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTooltip;

  /// No description provided for @noConversationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversationsTitle;

  /// No description provided for @noConversationsMessage.
  ///
  /// In en, this message translates to:
  /// **'New customer messages will appear here as they arrive.'**
  String get noConversationsMessage;

  /// No description provided for @noFilterMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches those filters'**
  String get noFilterMatchesTitle;

  /// No description provided for @noFilterMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'Try widening or clearing the filters.'**
  String get noFilterMatchesMessage;

  /// Inbox empty state when a search matches no conversation.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String noSearchResultsTitle(String query);

  /// Inbox empty state hint under the no-search-results title.
  ///
  /// In en, this message translates to:
  /// **'Try a different name, number or keyword.'**
  String get noSearchResultsMessage;

  /// Button that clears the inbox search query.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchButton;

  /// No description provided for @clearFiltersButton.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFiltersButton;

  /// No description provided for @channelsAndAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Channels & accounts'**
  String get channelsAndAccountsTitle;

  /// No description provided for @allChannelsFilter.
  ///
  /// In en, this message translates to:
  /// **'All channels'**
  String get allChannelsFilter;

  /// No description provided for @channelFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter by channel'**
  String get channelFilterTooltip;

  /// No description provided for @accountFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter by account'**
  String get accountFilterTooltip;

  /// No description provided for @accountsSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 account} other{{count} accounts}}'**
  String accountsSelectedCount(int count);

  /// No description provided for @unreadMessagesSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 unread message} other{{count} unread messages}}'**
  String unreadMessagesSemantics(int count);

  /// No description provided for @assignedToSemantics.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String assignedToSemantics(String name);

  /// Inbox banner while it shows only one employee's conversations, opened from the Employees screen.
  ///
  /// In en, this message translates to:
  /// **'Conversations assigned to {name}'**
  String employeeInboxBanner(String name);

  /// No description provided for @employeeInboxClear.
  ///
  /// In en, this message translates to:
  /// **'Clear employee filter'**
  String get employeeInboxClear;

  /// No description provided for @employeeInboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations assigned to {name}'**
  String employeeInboxEmptyTitle(String name);

  /// No description provided for @employeeInboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Conversations assigned to this employee that you can see will appear here.'**
  String get employeeInboxEmptyMessage;

  /// No description provided for @noMessagesYetPreview.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYetPreview;

  /// No description provided for @unassignedBadge.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedBadge;

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @mineFilter.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get mineFilter;

  /// No description provided for @openFilter.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openFilter;

  /// No description provided for @assignmentSection.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get assignmentSection;

  /// No description provided for @assignedToMeFilter.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get assignedToMeFilter;

  /// No description provided for @unassignedFilter.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedFilter;

  /// No description provided for @unreadFilter.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadFilter;

  /// No description provided for @statusSection.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusSection;

  /// No description provided for @prioritySection.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get prioritySection;

  /// No description provided for @categorySection.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categorySection;

  /// No description provided for @channelSection.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get channelSection;

  /// No description provided for @showResultsButton.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get showResultsButton;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusNew;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusWaitingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Waiting on customer'**
  String get statusWaitingCustomer;

  /// No description provided for @statusWaitingInternal.
  ///
  /// In en, this message translates to:
  /// **'Waiting internally'**
  String get statusWaitingInternal;

  /// No description provided for @statusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get statusResolved;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @providerWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get providerWhatsapp;

  /// No description provided for @providerFacebook.
  ///
  /// In en, this message translates to:
  /// **'Messenger'**
  String get providerFacebook;

  /// No description provided for @providerInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get providerInstagram;

  /// No description provided for @providerTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get providerTiktok;

  /// No description provided for @providerSandbox.
  ///
  /// In en, this message translates to:
  /// **'Sandbox'**
  String get providerSandbox;

  /// No description provided for @actionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actionsTitle;

  /// No description provided for @assignToMe.
  ///
  /// In en, this message translates to:
  /// **'Assign to me'**
  String get assignToMe;

  /// No description provided for @assignedToYouMessage.
  ///
  /// In en, this message translates to:
  /// **'Assigned to you'**
  String get assignedToYouMessage;

  /// No description provided for @unassignAction.
  ///
  /// In en, this message translates to:
  /// **'Unassign'**
  String get unassignAction;

  /// No description provided for @unassignedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedMessage;

  /// No description provided for @assignAction.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get assignAction;

  /// No description provided for @assignSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get assignSheetTitle;

  /// No description provided for @releaseToQueueAction.
  ///
  /// In en, this message translates to:
  /// **'Release to the queue'**
  String get releaseToQueueAction;

  /// No description provided for @releasedToQueueMessage.
  ///
  /// In en, this message translates to:
  /// **'Released to the queue'**
  String get releasedToQueueMessage;

  /// No description provided for @assignSearchEmployeeHint.
  ///
  /// In en, this message translates to:
  /// **'Search employee…'**
  String get assignSearchEmployeeHint;

  /// No description provided for @assignedToEmployeeMessage.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String assignedToEmployeeMessage(String name);

  /// No description provided for @assignNoEmployeesFound.
  ///
  /// In en, this message translates to:
  /// **'No employees found'**
  String get assignNoEmployeesFound;

  /// No description provided for @assignCurrentAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Current assignee'**
  String get assignCurrentAssigneeLabel;

  /// No description provided for @statusUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get statusUpdatedMessage;

  /// No description provided for @priorityUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Priority updated'**
  String get priorityUpdatedMessage;

  /// No description provided for @categoryUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Category updated'**
  String get categoryUpdatedMessage;

  /// No description provided for @categoryNoneOption.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get categoryNoneOption;

  /// No description provided for @noPermissionToChange.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to change this conversation.'**
  String get noPermissionToChange;

  /// No description provided for @conversationHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get conversationHistoryAction;

  /// No description provided for @conversationHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get conversationHistoryTitle;

  /// No description provided for @conversationHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded yet.'**
  String get conversationHistoryEmpty;

  /// No description provided for @conversionsAction.
  ///
  /// In en, this message translates to:
  /// **'Conversions'**
  String get conversionsAction;

  /// No description provided for @conversionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing reported to Meta yet.'**
  String get conversionsEmpty;

  /// No description provided for @reportConversionAction.
  ///
  /// In en, this message translates to:
  /// **'Report now'**
  String get reportConversionAction;

  /// No description provided for @conversionsTruncatedNote.
  ///
  /// In en, this message translates to:
  /// **'Showing the most recent {shown} of {total}.'**
  String conversionsTruncatedNote(int shown, int total);

  /// No description provided for @internalNotesAction.
  ///
  /// In en, this message translates to:
  /// **'Internal notes'**
  String get internalNotesAction;

  /// No description provided for @internalNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Internal notes'**
  String get internalNotesTitle;

  /// No description provided for @internalNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No internal notes yet.'**
  String get internalNotesEmpty;

  /// No description provided for @internalNoteInputHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note for your team…'**
  String get internalNoteInputHint;

  /// No description provided for @addNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNoteAction;

  /// No description provided for @replyTab.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyTab;

  /// No description provided for @internalNoteTab.
  ///
  /// In en, this message translates to:
  /// **'Internal note'**
  String get internalNoteTab;

  /// No description provided for @templateTab.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get templateTab;

  /// No description provided for @notVisibleToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Not visible to customer'**
  String get notVisibleToCustomer;

  /// No description provided for @notSentToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Not sent to the customer'**
  String get notSentToCustomer;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @approvedTemplate.
  ///
  /// In en, this message translates to:
  /// **'Approved template'**
  String get approvedTemplate;

  /// No description provided for @chooseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose a template…'**
  String get chooseTemplate;

  /// No description provided for @sendTemplate.
  ///
  /// In en, this message translates to:
  /// **'Send template'**
  String get sendTemplate;

  /// No description provided for @conversationFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversationFallbackTitle;

  /// No description provided for @customerDetailsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetailsTooltip;

  /// No description provided for @actionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actionsTooltip;

  /// No description provided for @ordersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Orders and customer details'**
  String get ordersTooltip;

  /// No description provided for @intelligenceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Conversation intelligence'**
  String get intelligenceTooltip;

  /// No description provided for @followUpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get followUpTooltip;

  /// No description provided for @markFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get markFollowUpTitle;

  /// No description provided for @editFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit follow-up'**
  String get editFollowUpTitle;

  /// No description provided for @followUpSwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark as follow-up'**
  String get followUpSwitchLabel;

  /// No description provided for @followUpDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Follow-up date'**
  String get followUpDateLabel;

  /// No description provided for @noFollowUpDate.
  ///
  /// In en, this message translates to:
  /// **'No date set'**
  String get noFollowUpDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @removeFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Remove follow-up'**
  String get removeFollowUp;

  /// No description provided for @saveFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveFollowUp;

  /// No description provided for @followUpUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Follow-up updated'**
  String get followUpUpdatedMessage;

  /// No description provided for @followUpClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'Follow-up removed'**
  String get followUpClearedMessage;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @loadingConversation.
  ///
  /// In en, this message translates to:
  /// **'Loading conversation…'**
  String get loadingConversation;

  /// No description provided for @noMessagesYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYetTitle;

  /// No description provided for @noMessagesYetMessage.
  ///
  /// In en, this message translates to:
  /// **'This conversation has no history.'**
  String get noMessagesYetMessage;

  /// No description provided for @writeReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get writeReplyHint;

  /// No description provided for @readOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get readOnlyLabel;

  /// No description provided for @attachmentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attachmentTooltip;

  /// No description provided for @attachDocumentAction.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get attachDocumentAction;

  /// No description provided for @attachFromGalleryAction.
  ///
  /// In en, this message translates to:
  /// **'Photo from gallery'**
  String get attachFromGalleryAction;

  /// No description provided for @attachFromCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get attachFromCameraAction;

  /// No description provided for @removeAttachmentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get removeAttachmentTooltip;

  /// No description provided for @attachmentUploadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get attachmentUploadingLabel;

  /// No description provided for @uploadingAttachmentsProgress.
  ///
  /// In en, this message translates to:
  /// **'Uploading {current} of {total}…'**
  String uploadingAttachmentsProgress(int current, int total);

  /// No description provided for @attachmentLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to 10 files per message.'**
  String get attachmentLimitReached;

  /// No description provided for @attachmentPartialUploadError.
  ///
  /// In en, this message translates to:
  /// **'Some files couldn\'t be uploaded. Please try again.'**
  String get attachmentPartialUploadError;

  /// No description provided for @attachmentUploadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload that file. Please try again.'**
  String get attachmentUploadFailedError;

  /// No description provided for @attachmentTooLargeError.
  ///
  /// In en, this message translates to:
  /// **'That file is too large to send.'**
  String get attachmentTooLargeError;

  /// No description provided for @cancelUploadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get cancelUploadTooltip;

  /// No description provided for @retryUploadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Retry upload'**
  String get retryUploadTooltip;

  /// No description provided for @attachmentUploadFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get attachmentUploadFailedLabel;

  /// No description provided for @attachmentUploadedLabel.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get attachmentUploadedLabel;

  /// Share of an attachment already uploaded, on its composer card.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String attachmentUploadPercent(int percent);

  /// No description provided for @attachmentPermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'Permission was denied. Enable it in your device settings to attach photos.'**
  String get attachmentPermissionDeniedError;

  /// No description provided for @recordVoiceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message'**
  String get recordVoiceTooltip;

  /// No description provided for @recordingLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording {duration}'**
  String recordingLabel(String duration);

  /// No description provided for @cancelRecordingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel recording'**
  String get cancelRecordingTooltip;

  /// No description provided for @stopRecordingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop and send'**
  String get stopRecordingTooltip;

  /// No description provided for @microphonePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was denied. Enable it in your device settings to record a voice message.'**
  String get microphonePermissionDeniedError;

  /// No description provided for @recordingFailedError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start recording. Please try again.'**
  String get recordingFailedError;

  /// No description provided for @voiceMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessageLabel;

  /// No description provided for @voiceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceNoteLabel;

  /// No description provided for @playbackSpeedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeedTooltip;

  /// No description provided for @recordingText.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recordingText;

  /// No description provided for @playVoiceMessageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Play voice message'**
  String get playVoiceMessageTooltip;

  /// No description provided for @pauseVoiceMessageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause voice message'**
  String get pauseVoiceMessageTooltip;

  /// No description provided for @voiceMessagePlaybackFailedError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this voice message.'**
  String get voiceMessagePlaybackFailedError;

  /// No description provided for @imageLoadFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load image'**
  String get imageLoadFailedLabel;

  /// No description provided for @notDeliveredFallback.
  ///
  /// In en, this message translates to:
  /// **'Not delivered.'**
  String get notDeliveredFallback;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @retryMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryMessageAction;

  /// No description provided for @deleteMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get deleteMessageAction;

  /// No description provided for @deleteMessageConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get deleteMessageConfirmTitle;

  /// No description provided for @deleteMessageConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes it from the timeline for everyone. It does not unsend it on the platform — the customer still has it.'**
  String get deleteMessageConfirmBody;

  /// No description provided for @deleteMessageReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get deleteMessageReasonLabel;

  /// No description provided for @deleteMessageDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get deleteMessageDeletedSnackbar;

  /// No description provided for @replyMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyMessageAction;

  /// No description provided for @copyMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyMessageAction;

  /// No description provided for @messageCopiedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get messageCopiedSnackbar;

  /// No description provided for @replyingToLabel.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String replyingToLabel(String name);

  /// No description provided for @cancelReplyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get cancelReplyTooltip;

  /// No description provided for @quotedMessageDeletedLabel.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get quotedMessageDeletedLabel;

  /// No description provided for @quotedMessageUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Original message unavailable'**
  String get quotedMessageUnavailableLabel;

  /// No description provided for @conversationSourceFromAd.
  ///
  /// In en, this message translates to:
  /// **'Came from a Meta ad'**
  String get conversationSourceFromAd;

  /// No description provided for @conversationSourceFromPost.
  ///
  /// In en, this message translates to:
  /// **'Came from a Meta post'**
  String get conversationSourceFromPost;

  /// No description provided for @conversationSourceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Source not reported'**
  String get conversationSourceUnknown;

  /// No description provided for @conversationSourceOnPlatform.
  ///
  /// In en, this message translates to:
  /// **'on {platform}'**
  String conversationSourceOnPlatform(String platform);

  /// No description provided for @conversationSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get conversationSourceTitle;

  /// No description provided for @conversationSourceMostRecent.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get conversationSourceMostRecent;

  /// No description provided for @conversationSourceSeenOn.
  ///
  /// In en, this message translates to:
  /// **'Seen {date}'**
  String conversationSourceSeenOn(String date);

  /// No description provided for @conversationSourceShortcut.
  ///
  /// In en, this message translates to:
  /// **'Conversation source'**
  String get conversationSourceShortcut;

  /// No description provided for @conversationSourceJumpTo.
  ///
  /// In en, this message translates to:
  /// **'Go to the conversation source'**
  String get conversationSourceJumpTo;

  /// No description provided for @conversationSourceOpenAd.
  ///
  /// In en, this message translates to:
  /// **'Open the original advertisement on Meta'**
  String get conversationSourceOpenAd;

  /// No description provided for @conversationSourceOpenPost.
  ///
  /// In en, this message translates to:
  /// **'Open the original post on Meta'**
  String get conversationSourceOpenPost;

  /// No description provided for @conversationSourceAdImage.
  ///
  /// In en, this message translates to:
  /// **'Advertisement image'**
  String get conversationSourceAdImage;

  /// No description provided for @markAsReadAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsReadAction;

  /// No description provided for @markAsReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark this conversation as read. Try again.'**
  String get markAsReadFailed;

  /// No description provided for @markAsHandledAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as handled'**
  String get markAsHandledAction;

  /// No description provided for @markedAsHandled.
  ///
  /// In en, this message translates to:
  /// **'Marked as handled'**
  String get markedAsHandled;

  /// No description provided for @markAsHandledStale.
  ///
  /// In en, this message translates to:
  /// **'The customer has sent a new message. The conversation has been updated.'**
  String get markAsHandledStale;

  /// No description provided for @markAsHandledFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark this conversation as handled. Try again.'**
  String get markAsHandledFailed;

  /// No description provided for @swipeMarkAsReplied.
  ///
  /// In en, this message translates to:
  /// **'Mark as replied'**
  String get swipeMarkAsReplied;

  /// No description provided for @mobileDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile devices'**
  String get mobileDevicesTitle;

  /// No description provided for @mobileDevicesUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} authorized'**
  String mobileDevicesUsage(int used, int limit);

  /// No description provided for @mobileDevicesNotEnforced.
  ///
  /// In en, this message translates to:
  /// **'limit not yet enforced here'**
  String get mobileDevicesNotEnforced;

  /// No description provided for @mobileDevicesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No mobile devices'**
  String get mobileDevicesEmptyTitle;

  /// No description provided for @mobileDevicesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A device appears here the first time it signs in to the Scenario app.'**
  String get mobileDevicesEmptyBody;

  /// No description provided for @mobileDevicesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading mobile devices'**
  String get mobileDevicesLoading;

  /// No description provided for @mobileDevicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load mobile devices.'**
  String get mobileDevicesLoadFailed;

  /// No description provided for @mobileDevicesOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Signing a device out ends its app session immediately. Browser sessions are unaffected.'**
  String get mobileDevicesOwnHint;

  /// No description provided for @mobileDeviceUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed device'**
  String get mobileDeviceUnnamed;

  /// No description provided for @mobileDeviceAuthorized.
  ///
  /// In en, this message translates to:
  /// **'Authorized'**
  String get mobileDeviceAuthorized;

  /// No description provided for @mobileDeviceNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'Not authorized'**
  String get mobileDeviceNotAuthorized;

  /// No description provided for @mobileDeviceRevokedBadge.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get mobileDeviceRevokedBadge;

  /// No description provided for @mobileDeviceThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get mobileDeviceThisDevice;

  /// No description provided for @mobileDeviceLastActive.
  ///
  /// In en, this message translates to:
  /// **'last active {when}'**
  String mobileDeviceLastActive(String when);

  /// No description provided for @mobileDeviceNeverActive.
  ///
  /// In en, this message translates to:
  /// **'never active'**
  String get mobileDeviceNeverActive;

  /// No description provided for @mobileDeviceRevokeAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get mobileDeviceRevokeAction;

  /// No description provided for @mobileDeviceRevokeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out {name}'**
  String mobileDeviceRevokeTooltip(String name);

  /// No description provided for @mobileDeviceRevokeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out this device?'**
  String get mobileDeviceRevokeConfirmTitle;

  /// No description provided for @mobileDeviceRevokeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be signed out of the Scenario app and stop receiving notifications. Browser sessions are unaffected.'**
  String mobileDeviceRevokeConfirmBody(String name);

  /// No description provided for @mobileDeviceRevokeCurrentConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This is the device you\'re using now. You\'ll be signed out of the app right away.'**
  String get mobileDeviceRevokeCurrentConfirmBody;

  /// No description provided for @mobileDeviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'Device signed out'**
  String get mobileDeviceRevoked;

  /// No description provided for @mobileDeviceSessionsEnded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mobile session was active.} =1{1 mobile session ended.} other{{count} mobile sessions ended.}}'**
  String mobileDeviceSessionsEnded(int count);

  /// No description provided for @mobileDeviceRevokeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign this device out.'**
  String get mobileDeviceRevokeFailed;

  /// No description provided for @photoMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoMessageLabel;

  /// No description provided for @photosMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosMessageLabel;

  /// No description provided for @videoMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoMessageLabel;

  /// No description provided for @documentMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get documentMessageLabel;

  /// No description provided for @attachmentMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachmentMessageLabel;

  /// No description provided for @attachmentsMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsMessageLabel;

  /// No description provided for @sentFromPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Sent from {provider}'**
  String sentFromPlatformLabel(String provider);

  /// No description provided for @customerTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerTitle;

  /// No description provided for @conversationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversationSectionTitle;

  /// No description provided for @categoryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryFieldLabel;

  /// No description provided for @assignedToFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignedToFieldLabel;

  /// No description provided for @teamFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamFieldLabel;

  /// No description provided for @channelFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get channelFieldLabel;

  /// No description provided for @messagesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesFieldLabel;

  /// No description provided for @startedFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get startedFieldLabel;

  /// No description provided for @lastMessageFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Last message'**
  String get lastMessageFieldLabel;

  /// No description provided for @claimedByFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Claimed by'**
  String get claimedByFieldLabel;

  /// No description provided for @firstResponseFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'First response'**
  String get firstResponseFieldLabel;

  /// No description provided for @resolvedFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolved at'**
  String get resolvedFieldLabel;

  /// No description provided for @lastAgentMessageFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Last agent message'**
  String get lastAgentMessageFieldLabel;

  /// No description provided for @customerSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerSectionTitle;

  /// No description provided for @lifecycleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle'**
  String get lifecycleFieldLabel;

  /// No description provided for @intelligenceSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get intelligenceSectionTitle;

  /// No description provided for @stageFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get stageFieldLabel;

  /// No description provided for @leadScoreFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Lead score'**
  String get leadScoreFieldLabel;

  /// No description provided for @purchaseFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchaseFieldLabel;

  /// No description provided for @reviewFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewFieldLabel;

  /// No description provided for @needsHumanReviewValue.
  ///
  /// In en, this message translates to:
  /// **'Needs human review'**
  String get needsHumanReviewValue;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @conversationsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversationsSectionTitle;

  /// No description provided for @openMetric.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openMetric;

  /// No description provided for @waitingMetric.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingMetric;

  /// No description provided for @resolvedTodayMetric.
  ///
  /// In en, this message translates to:
  /// **'Resolved today'**
  String get resolvedTodayMetric;

  /// No description provided for @customerIntelligenceSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer intelligence'**
  String get customerIntelligenceSectionTitle;

  /// No description provided for @qualifiedLeadsMetric.
  ///
  /// In en, this message translates to:
  /// **'Qualified leads'**
  String get qualifiedLeadsMetric;

  /// No description provided for @hotLeadsMetric.
  ///
  /// In en, this message translates to:
  /// **'Hot leads'**
  String get hotLeadsMetric;

  /// No description provided for @purchaseClaimsMetric.
  ///
  /// In en, this message translates to:
  /// **'Purchase claims'**
  String get purchaseClaimsMetric;

  /// No description provided for @purchaseClaimsHint.
  ///
  /// In en, this message translates to:
  /// **'Said they ordered. Not verified.'**
  String get purchaseClaimsHint;

  /// No description provided for @confirmedMetric.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmedMetric;

  /// No description provided for @confirmedHint.
  ///
  /// In en, this message translates to:
  /// **'Checked by an employee.'**
  String get confirmedHint;

  /// No description provided for @reviewNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation needs review} other{{count} conversations need review}}'**
  String reviewNeededMessage(int count);

  /// No description provided for @reviewNeededDescription.
  ///
  /// In en, this message translates to:
  /// **'A customer claimed a purchase. Scenario cannot verify payments — check your records and confirm.'**
  String get reviewNeededDescription;

  /// No description provided for @checkInboxButton.
  ///
  /// In en, this message translates to:
  /// **'Check Inbox'**
  String get checkInboxButton;

  /// No description provided for @myLast14DaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Your last 14 days'**
  String get myLast14DaysTitle;

  /// No description provided for @teamWorkloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Team workload'**
  String get teamWorkloadTitle;

  /// No description provided for @onlineAgentsSuffix.
  ///
  /// In en, this message translates to:
  /// **'{count} online'**
  String onlineAgentsSuffix(int count);

  /// No description provided for @nothingAssignedMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing assigned right now.'**
  String get nothingAssignedMessage;

  /// No description provided for @recentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivityTitle;

  /// No description provided for @openInboxButton.
  ///
  /// In en, this message translates to:
  /// **'Open inbox'**
  String get openInboxButton;

  /// No description provided for @noRecentActivityMessage.
  ///
  /// In en, this message translates to:
  /// **'No recent activity yet.'**
  String get noRecentActivityMessage;

  /// No description provided for @stageNewLead.
  ///
  /// In en, this message translates to:
  /// **'New lead'**
  String get stageNewLead;

  /// No description provided for @stageQualifiedLead.
  ///
  /// In en, this message translates to:
  /// **'Qualified lead'**
  String get stageQualifiedLead;

  /// No description provided for @stageHotLead.
  ///
  /// In en, this message translates to:
  /// **'Hot lead'**
  String get stageHotLead;

  /// No description provided for @stagePurchaseIntent.
  ///
  /// In en, this message translates to:
  /// **'Purchase intent'**
  String get stagePurchaseIntent;

  /// No description provided for @stagePurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get stagePurchased;

  /// No description provided for @stageLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get stageLost;

  /// No description provided for @stageDisqualified.
  ///
  /// In en, this message translates to:
  /// **'Disqualified'**
  String get stageDisqualified;

  /// No description provided for @profileDetailsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get profileDetailsSectionTitle;

  /// No description provided for @jobTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get jobTitleFieldLabel;

  /// No description provided for @saveProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfileButton;

  /// No description provided for @profileUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdatedSnackbar;

  /// No description provided for @profileFirstNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'First name cannot be empty.'**
  String get profileFirstNameRequiredError;

  /// No description provided for @autoAssignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic conversation assignment'**
  String get autoAssignmentTitle;

  /// No description provided for @autoAssignmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically routes incoming conversations to available agents based on workload and schedule. Affects new allocatable work only.'**
  String get autoAssignmentDescription;

  /// No description provided for @autoAssignmentStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get autoAssignmentStatusActive;

  /// No description provided for @autoAssignmentStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get autoAssignmentStatusInactive;

  /// No description provided for @autoAssignmentToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable automatic assignment'**
  String get autoAssignmentToggleLabel;

  /// No description provided for @workloadWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Distribution workload period'**
  String get workloadWindowTitle;

  /// No description provided for @workloadWindowHint.
  ///
  /// In en, this message translates to:
  /// **'Conversations go to the employee who has received the fewest during the selected period — whether they were newly assigned or transferred to them, and regardless of read or reply status.'**
  String get workloadWindowHint;

  /// No description provided for @workloadWindowNote.
  ///
  /// In en, this message translates to:
  /// **'This is not the number of conversations an employee currently holds. Work they were given earlier than the period no longer counts against them.'**
  String get workloadWindowNote;

  /// No description provided for @workloadWindowLastHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get workloadWindowLastHour;

  /// No description provided for @workloadWindowLast24Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get workloadWindowLast24Hours;

  /// No description provided for @workloadWindowLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get workloadWindowLast7Days;

  /// No description provided for @workloadWindowLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get workloadWindowLast30Days;

  /// No description provided for @workloadWindowSaved.
  ///
  /// In en, this message translates to:
  /// **'Workload period saved'**
  String get workloadWindowSaved;

  /// No description provided for @workloadPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Received during this period'**
  String get workloadPreviewTitle;

  /// No description provided for @workloadPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Live figures, counted the way the allocator counts them. The next conversation goes to the top of this list.'**
  String get workloadPreviewHint;

  /// No description provided for @workloadPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No employee has received a conversation during this period yet.'**
  String get workloadPreviewEmpty;

  /// No description provided for @workloadPreviewReceived.
  ///
  /// In en, this message translates to:
  /// **'{n} received'**
  String workloadPreviewReceived(int n);

  /// No description provided for @workloadPreviewNotReceiving.
  ///
  /// In en, this message translates to:
  /// **'Not receiving work'**
  String get workloadPreviewNotReceiving;

  /// No description provided for @workloadPreviewHeld.
  ///
  /// In en, this message translates to:
  /// **'{n} currently held'**
  String workloadPreviewHeld(int n);

  /// No description provided for @workloadPreviewLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the live figures.'**
  String get workloadPreviewLoadFailed;

  /// No description provided for @channelResponsibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel responsibility'**
  String get channelResponsibilityTitle;

  /// No description provided for @channelResponsibilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose who is offered new conversations from each channel. A rule for one specific account takes precedence over a rule for all accounts, and an employee\'s own rules take precedence over their team\'s.'**
  String get channelResponsibilityDescription;

  /// No description provided for @channelResponsibilityAccessNote.
  ///
  /// In en, this message translates to:
  /// **'This decides who receives new conversations, not who can see them. Everyone keeps the access their role gives them.'**
  String get channelResponsibilityAccessNote;

  /// No description provided for @channelResponsibilityEditNote.
  ///
  /// In en, this message translates to:
  /// **'Team rules are set in each team\'s form on the Teams page. Which channels an employee handles is set in their form on the Employees page.'**
  String get channelResponsibilityEditNote;

  /// No description provided for @channelResponsibilityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No responsibility rules yet.'**
  String get channelResponsibilityEmpty;

  /// No description provided for @channelResponsibilityAllAccounts.
  ///
  /// In en, this message translates to:
  /// **'All {provider} accounts'**
  String channelResponsibilityAllAccounts(String provider);

  /// No description provided for @channelResponsibilityAccountRule.
  ///
  /// In en, this message translates to:
  /// **'{provider} account · {account}'**
  String channelResponsibilityAccountRule(String provider, String account);

  /// No description provided for @channelResponsibilityTeamPrefix.
  ///
  /// In en, this message translates to:
  /// **'Team {name}'**
  String channelResponsibilityTeamPrefix(String name);

  /// No description provided for @channelResponsibilityRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get channelResponsibilityRetired;

  /// No description provided for @channelResponsibilityEditInTeams.
  ///
  /// In en, this message translates to:
  /// **'Edit in Teams'**
  String get channelResponsibilityEditInTeams;

  /// No description provided for @channelResponsibilityFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'When nobody responsible is available'**
  String get channelResponsibilityFallbackTitle;

  /// No description provided for @channelResponsibilityFallbackDescription.
  ///
  /// In en, this message translates to:
  /// **'The conversation goes to the rest of the organization, so no customer is left without an owner.'**
  String get channelResponsibilityFallbackDescription;

  /// No description provided for @channelResponsibilityOfferToEveryone.
  ///
  /// In en, this message translates to:
  /// **'Offer to everyone else'**
  String get channelResponsibilityOfferToEveryone;

  /// No description provided for @channelResponsibilityLeaveUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Leave unassigned'**
  String get channelResponsibilityLeaveUnassigned;

  /// No description provided for @channelResponsibilityFallbackSaved.
  ///
  /// In en, this message translates to:
  /// **'Fallback behavior updated'**
  String get channelResponsibilityFallbackSaved;

  /// No description provided for @defaultChatCapacityTitle.
  ///
  /// In en, this message translates to:
  /// **'Default chat capacity'**
  String get defaultChatCapacityTitle;

  /// No description provided for @defaultChatCapacityDescription.
  ///
  /// In en, this message translates to:
  /// **'Maximum open conversations assigned to an agent at one time.'**
  String get defaultChatCapacityDescription;

  /// No description provided for @maxOpenChatsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Max open chats'**
  String get maxOpenChatsFieldLabel;

  /// No description provided for @maxOpenChatsInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number greater than 0.'**
  String get maxOpenChatsInvalidError;

  /// No description provided for @saveCapacityAction.
  ///
  /// In en, this message translates to:
  /// **'Save capacity'**
  String get saveCapacityAction;

  /// No description provided for @timezoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timezoneTitle;

  /// No description provided for @timezoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Organization-level time zone. Changing this reinterprets existing schedules without rewriting them.'**
  String get timezoneDescription;

  /// No description provided for @timezoneFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Select time zone'**
  String get timezoneFieldLabel;

  /// No description provided for @saveTimezoneAction.
  ///
  /// In en, this message translates to:
  /// **'Save time zone'**
  String get saveTimezoneAction;

  /// No description provided for @assignmentPolicyUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Routing settings updated'**
  String get assignmentPolicyUpdatedSnackbar;

  /// No description provided for @routingPolicyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load routing settings.'**
  String get routingPolicyLoadFailed;

  /// No description provided for @routingPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to manage routing settings.'**
  String get routingPermissionDenied;

  /// No description provided for @openUnreadSummary.
  ///
  /// In en, this message translates to:
  /// **'{open} open · {unread} unread'**
  String openUnreadSummary(int open, int unread);

  /// No description provided for @openSummary.
  ///
  /// In en, this message translates to:
  /// **'{open} open'**
  String openSummary(int open);

  /// No description provided for @analyticsInfoBanner.
  ///
  /// In en, this message translates to:
  /// **'Computed live from the conversation database. Historical trends need a metrics rollup.'**
  String get analyticsInfoBanner;

  /// No description provided for @volumeByChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Volume by channel'**
  String get volumeByChannelTitle;

  /// No description provided for @noConversationsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No conversations recorded yet.'**
  String get noConversationsRecorded;

  /// No description provided for @leadPipelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Lead pipeline'**
  String get leadPipelineTitle;

  /// No description provided for @qualifiedMetric.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get qualifiedMetric;

  /// No description provided for @avgScoreMetric.
  ///
  /// In en, this message translates to:
  /// **'Avg score'**
  String get avgScoreMetric;

  /// No description provided for @awaitingReviewMetric.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get awaitingReviewMetric;

  /// No description provided for @purchaseEvidenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase evidence'**
  String get purchaseEvidenceTitle;

  /// No description provided for @unverifiedClaimsLabel.
  ///
  /// In en, this message translates to:
  /// **'Unverified customer claims'**
  String get unverifiedClaimsLabel;

  /// No description provided for @unverifiedClaimsNote.
  ///
  /// In en, this message translates to:
  /// **'Customers who said they ordered or paid. Scenario has no payment data and cannot verify these.'**
  String get unverifiedClaimsNote;

  /// No description provided for @employeeConfirmedLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee-confirmed'**
  String get employeeConfirmedLabel;

  /// No description provided for @employeeConfirmedNoteWithCount.
  ///
  /// In en, this message translates to:
  /// **'A team member checked their own records. {count} today.'**
  String employeeConfirmedNoteWithCount(int count);

  /// No description provided for @employeeConfirmedNote.
  ///
  /// In en, this message translates to:
  /// **'A team member checked their own records and confirmed.'**
  String get employeeConfirmedNote;

  /// No description provided for @scopedToVisibleConversations.
  ///
  /// In en, this message translates to:
  /// **'Scoped to the conversations you can see.'**
  String get scopedToVisibleConversations;

  /// No description provided for @employeePerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee performance'**
  String get employeePerformanceTitle;

  /// No description provided for @nobodyHandledMessage.
  ///
  /// In en, this message translates to:
  /// **'Nobody handled a conversation in this window.'**
  String get nobodyHandledMessage;

  /// No description provided for @totalOpenSuffix.
  ///
  /// In en, this message translates to:
  /// **'{total} total · {open} open'**
  String totalOpenSuffix(int total, int open);

  /// No description provided for @emailFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailFieldLabel;

  /// No description provided for @phoneFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneFieldLabel;

  /// No description provided for @locationFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationFieldLabel;

  /// No description provided for @firstSeenFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get firstSeenFieldLabel;

  /// No description provided for @lastSeenFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeenFieldLabel;

  /// No description provided for @confirmedPurchasesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirmed purchases'**
  String get confirmedPurchasesFieldLabel;

  /// No description provided for @confirmedPurchasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified by an employee, not by a payment system.'**
  String get confirmedPurchasesSubtitle;

  /// No description provided for @customerNotesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get customerNotesFieldLabel;

  /// No description provided for @recordedDetailsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded details'**
  String get recordedDetailsSectionTitle;

  /// No description provided for @conversationsCapsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'CONVERSATIONS'**
  String get conversationsCapsSectionTitle;

  /// No description provided for @noVisibleConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations you can see.'**
  String get noVisibleConversations;

  /// No description provided for @channelsCapsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'CHANNELS'**
  String get channelsCapsSectionTitle;

  /// No description provided for @knownFactsCapsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'KNOWN FACTS'**
  String get knownFactsCapsSectionTitle;

  /// No description provided for @knownFactsSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Extracted from conversations. Confidence shown per fact.'**
  String get knownFactsSectionSubtitle;

  /// No description provided for @noKnownFactsMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing known yet.'**
  String get noKnownFactsMessage;

  /// No description provided for @ordersCapsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'ORDERS'**
  String get ordersCapsSectionTitle;

  /// No description provided for @noOrdersForCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'No orders recorded for this customer yet.'**
  String get noOrdersForCustomerMessage;

  /// No description provided for @searchCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, email, phone or handle'**
  String get searchCustomersHint;

  /// No description provided for @noCustomersTitle.
  ///
  /// In en, this message translates to:
  /// **'No customers'**
  String get noCustomersTitle;

  /// No description provided for @noCustomersMessage.
  ///
  /// In en, this message translates to:
  /// **'Customers appear the first time they message you.'**
  String get noCustomersMessage;

  /// No description provided for @chatCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 chat} other{{count} chats}}'**
  String chatCountBadge(int count);

  /// No description provided for @searchEmployeesHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get searchEmployeesHint;

  /// No description provided for @onlineNowFilter.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get onlineNowFilter;

  /// No description provided for @employeeFilterAllRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get employeeFilterAllRoles;

  /// No description provided for @employeeFilterAllTeams.
  ///
  /// In en, this message translates to:
  /// **'All teams'**
  String get employeeFilterAllTeams;

  /// No description provided for @employeeFilterAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get employeeFilterAllStatus;

  /// No description provided for @employeeFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get employeeFilterActive;

  /// No description provided for @employeeFilterInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get employeeFilterInactive;

  /// No description provided for @employeeFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get employeeFilterReset;

  /// No description provided for @totalCountSuffix.
  ///
  /// In en, this message translates to:
  /// **'{total} total'**
  String totalCountSuffix(int total);

  /// No description provided for @nobodyOnlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody is online'**
  String get nobodyOnlineTitle;

  /// No description provided for @turnOffFilterMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn off the filter to see everyone.'**
  String get turnOffFilterMessage;

  /// No description provided for @noEmployeesFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No employees found'**
  String get noEmployeesFoundTitle;

  /// No description provided for @tryDifferentSearchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get tryDifferentSearchMessage;

  /// No description provided for @inactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveBadge;

  /// No description provided for @noTeamsTitle.
  ///
  /// In en, this message translates to:
  /// **'No teams yet'**
  String get noTeamsTitle;

  /// No description provided for @noTeamsMessage.
  ///
  /// In en, this message translates to:
  /// **'Teams group agents so conversations can be routed and monitored together.'**
  String get noTeamsMessage;

  /// No description provided for @memberCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 member} other{{count} members}}'**
  String memberCountBadge(int count);

  /// No description provided for @ledByLabel.
  ///
  /// In en, this message translates to:
  /// **'Led by {names}'**
  String ledByLabel(String names);

  /// No description provided for @suggestedFromChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested from this chat'**
  String get suggestedFromChatTitle;

  /// No description provided for @suggestedFromChatDescription.
  ///
  /// In en, this message translates to:
  /// **'Read out of the conversation automatically. Nothing here is saved to the customer until you accept it.'**
  String get suggestedFromChatDescription;

  /// No description provided for @customerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetailsTitle;

  /// No description provided for @nothingRecordedMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet. Anything the customer shares — an address, a phone number — can be saved here.'**
  String get nothingRecordedMessage;

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// No description provided for @orderButton.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderButton;

  /// No description provided for @noOrdersRecordedMessage.
  ///
  /// In en, this message translates to:
  /// **'No orders recorded from this conversation.'**
  String get noOrdersRecordedMessage;

  /// No description provided for @contactSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactSectionTitle;

  /// No description provided for @contactEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get contactEditButton;

  /// No description provided for @customerDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer data'**
  String get customerDataTitle;

  /// No description provided for @customerDataDetailButton.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get customerDataDetailButton;

  /// No description provided for @customerDataEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customer details recorded yet.'**
  String get customerDataEmpty;

  /// No description provided for @customerDataMoreCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String customerDataMoreCount(int count);

  /// No description provided for @employeeSourceBadge.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employeeSourceBadge;

  /// No description provided for @autoSourceBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoSourceBadge;

  /// No description provided for @saveToCustomerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save to the customer'**
  String get saveToCustomerTooltip;

  /// No description provided for @dismissSuggestionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss — it won\'t be suggested again'**
  String get dismissSuggestionTooltip;

  /// No description provided for @confidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% confidence'**
  String confidenceLabel(int percent);

  /// No description provided for @tapToCorrectHint.
  ///
  /// In en, this message translates to:
  /// **'tap to correct'**
  String get tapToCorrectHint;

  /// No description provided for @confidenceWithCorrectHintLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% confidence · tap to correct'**
  String confidenceWithCorrectHintLabel(int percent);

  /// No description provided for @savedToCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved to the customer'**
  String get savedToCustomerMessage;

  /// No description provided for @suggestionDismissedMessage.
  ///
  /// In en, this message translates to:
  /// **'Suggestion dismissed'**
  String get suggestionDismissedMessage;

  /// No description provided for @recordDetailDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a customer detail'**
  String get recordDetailDialogTitle;

  /// No description provided for @recordDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Something the customer shared — an address, a phone number, a preference.'**
  String get recordDetailDescription;

  /// No description provided for @detailFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get detailFieldLabel;

  /// No description provided for @detailFieldHint.
  ///
  /// In en, this message translates to:
  /// **'address'**
  String get detailFieldHint;

  /// No description provided for @valueFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueFieldLabel;

  /// No description provided for @valueFieldHint.
  ///
  /// In en, this message translates to:
  /// **'12 Nile St, Giza'**
  String get valueFieldHint;

  /// No description provided for @removeLineTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get removeLineTooltip;

  /// No description provided for @atLeastOneProductError.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one product name.'**
  String get atLeastOneProductError;

  /// No description provided for @validPriceError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price.'**
  String get validPriceError;

  /// No description provided for @detailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter both detail and value.'**
  String get detailRequiredError;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @orderConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get orderConfirmedMessage;

  /// No description provided for @cancelOrderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order'**
  String get cancelOrderTooltip;

  /// No description provided for @orderCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelledMessage;

  /// No description provided for @cancelOrderConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelOrderConfirmTitle;

  /// No description provided for @cancelOrderConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This won\'t be counted as a sale. You can\'t undo this from here.'**
  String get cancelOrderConfirmBody;

  /// No description provided for @keepOrderAction.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get keepOrderAction;

  /// No description provided for @notCountedAsSaleMessage.
  ///
  /// In en, this message translates to:
  /// **'Not counted as a sale until someone confirms it.'**
  String get notCountedAsSaleMessage;

  /// No description provided for @confirmedByMessage.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {name}'**
  String confirmedByMessage(String name);

  /// No description provided for @confirmedByUnknownEmployee.
  ///
  /// In en, this message translates to:
  /// **'an employee'**
  String get confirmedByUnknownEmployee;

  /// No description provided for @orderedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Ordered {date}'**
  String orderedAtLabel(String date);

  /// No description provided for @recordedByMessage.
  ///
  /// In en, this message translates to:
  /// **'Recorded by {name}'**
  String recordedByMessage(String name);

  /// No description provided for @recordOrderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Record an order'**
  String get recordOrderDialogTitle;

  /// No description provided for @orderComposerDescription.
  ///
  /// In en, this message translates to:
  /// **'What the customer asked for. Scenario has no payment data, so this is a record of the conversation, not a receipt.'**
  String get orderComposerDescription;

  /// No description provided for @productFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productFieldLabel;

  /// No description provided for @qtyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qtyFieldLabel;

  /// No description provided for @priceFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceFieldLabel;

  /// No description provided for @addLineButton.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get addLineButton;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @recordOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Record an order'**
  String get recordOrderButton;

  /// No description provided for @orderRecordedMessage.
  ///
  /// In en, this message translates to:
  /// **'Order recorded. Confirm it once you\'ve checked your own records.'**
  String get orderRecordedMessage;

  /// No description provided for @customFieldsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get customFieldsSectionTitle;

  /// No description provided for @customFieldsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit custom fields'**
  String get customFieldsEditTitle;

  /// No description provided for @customFieldsEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit custom fields'**
  String get customFieldsEditTooltip;

  /// No description provided for @customFieldsSaved.
  ///
  /// In en, this message translates to:
  /// **'Custom fields saved'**
  String get customFieldsSaved;

  /// No description provided for @customFieldYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get customFieldYes;

  /// No description provided for @customFieldNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get customFieldNo;

  /// No description provided for @customFieldNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get customFieldNotSet;

  /// No description provided for @customFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get customFieldRequired;

  /// No description provided for @customFieldPickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get customFieldPickDate;

  /// No description provided for @customFieldPickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time'**
  String get customFieldPickDateTime;

  /// No description provided for @customFieldClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get customFieldClear;

  /// No description provided for @customerFieldFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Filter by field'**
  String get customerFieldFilterButton;

  /// No description provided for @customerFieldFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by field'**
  String get customerFieldFilterTitle;

  /// No description provided for @customerFieldFilterNoFields.
  ///
  /// In en, this message translates to:
  /// **'No custom fields are set up for this organization.'**
  String get customerFieldFilterNoFields;

  /// No description provided for @customerFieldFilterFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get customerFieldFilterFieldLabel;

  /// No description provided for @customerFieldFilterValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get customerFieldFilterValueLabel;

  /// No description provided for @customerFieldFilterFromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get customerFieldFilterFromLabel;

  /// No description provided for @customerFieldFilterToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get customerFieldFilterToLabel;

  /// No description provided for @customerFieldFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get customerFieldFilterReset;

  /// No description provided for @customerFieldFilterSelectFieldError.
  ///
  /// In en, this message translates to:
  /// **'Choose a field first.'**
  String get customerFieldFilterSelectFieldError;

  /// No description provided for @customerFieldFilterEnterValueError.
  ///
  /// In en, this message translates to:
  /// **'Enter a value to filter by.'**
  String get customerFieldFilterEnterValueError;

  /// No description provided for @customerFieldFilterSelectValueError.
  ///
  /// In en, this message translates to:
  /// **'Choose a value to filter by.'**
  String get customerFieldFilterSelectValueError;

  /// No description provided for @customerFieldFilterInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'\"From\" must be before \"To\".'**
  String get customerFieldFilterInvalidRange;

  /// No description provided for @customerFieldFilterNoResults.
  ///
  /// In en, this message translates to:
  /// **'No customers match this field filter.'**
  String get customerFieldFilterNoResults;

  /// No description provided for @orderDeliverySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery details (optional)'**
  String get orderDeliverySectionTitle;

  /// No description provided for @orderRecipientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient name'**
  String get orderRecipientNameLabel;

  /// No description provided for @orderRecipientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient phone'**
  String get orderRecipientPhoneLabel;

  /// No description provided for @orderAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get orderAddressLabel;

  /// No description provided for @orderGovernorateLabel.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get orderGovernorateLabel;

  /// No description provided for @orderCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City / area'**
  String get orderCityLabel;

  /// No description provided for @orderDeliveryNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery notes'**
  String get orderDeliveryNotesLabel;

  /// No description provided for @orderSubtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get orderSubtotalLabel;

  /// No description provided for @orderDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get orderDiscountLabel;

  /// No description provided for @orderShippingLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get orderShippingLabel;

  /// No description provided for @orderFulfilmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Fulfilment'**
  String get orderFulfilmentLabel;

  /// No description provided for @orderFulfilmentValue.
  ///
  /// In en, this message translates to:
  /// **'Fulfilment: {status}'**
  String orderFulfilmentValue(String status);

  /// No description provided for @orderFulfilmentUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Fulfilment updated'**
  String get orderFulfilmentUpdatedMessage;

  /// No description provided for @orderDeliveryDue.
  ///
  /// In en, this message translates to:
  /// **'Delivery expected {date}'**
  String orderDeliveryDue(String date);

  /// No description provided for @orderFollowUpValue.
  ///
  /// In en, this message translates to:
  /// **'Follow-up: {name}'**
  String orderFollowUpValue(String name);

  /// No description provided for @orderCancellationReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String orderCancellationReason(String reason);

  /// No description provided for @fulfilmentNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get fulfilmentNew;

  /// No description provided for @fulfilmentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get fulfilmentProcessing;

  /// No description provided for @fulfilmentPacking.
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get fulfilmentPacking;

  /// No description provided for @fulfilmentShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get fulfilmentShipped;

  /// No description provided for @fulfilmentDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get fulfilmentDelivered;

  /// No description provided for @fulfilmentOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get fulfilmentOnHold;

  /// No description provided for @fulfilmentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get fulfilmentCancelled;

  /// No description provided for @paymentMethodCashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get paymentMethodCashOnDelivery;

  /// No description provided for @paymentMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get paymentMethodBankTransfer;

  /// No description provided for @paymentMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get paymentMethodWallet;

  /// No description provided for @paymentMethodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paymentMethodOther;

  /// No description provided for @paymentStatusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get paymentStatusUnpaid;

  /// No description provided for @paymentStatusPartiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partly paid (reported)'**
  String get paymentStatusPartiallyPaid;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid (reported)'**
  String get paymentStatusPaid;

  /// No description provided for @paymentStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded (reported)'**
  String get paymentStatusRefunded;

  /// No description provided for @avgResponseLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg response'**
  String get avgResponseLabel;

  /// No description provided for @repliesCountedHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 reply} other{{count} replies}} · median {median}'**
  String repliesCountedHint(int count, String median);

  /// No description provided for @noRepliesYetHint.
  ///
  /// In en, this message translates to:
  /// **'No replies yet'**
  String get noRepliesYetHint;

  /// No description provided for @noBaselineRecorded.
  ///
  /// In en, this message translates to:
  /// **'No baseline recorded'**
  String get noBaselineRecorded;

  /// No description provided for @customersLabel.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersLabel;

  /// No description provided for @messagesSentHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 message} other{{count} messages}} sent'**
  String messagesSentHint(int count);

  /// No description provided for @confirmedOrdersLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirmed orders'**
  String get confirmedOrdersLabel;

  /// No description provided for @confirmedOrderValueHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} {currency}'**
  String confirmedOrderValueHint(String amount, String currency);

  /// No description provided for @recordedNoneConfirmedHint.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded, none confirmed'**
  String recordedNoneConfirmedHint(int count);

  /// No description provided for @byPlatformSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'BY PLATFORM'**
  String get byPlatformSectionTitle;

  /// No description provided for @handledFootnote.
  ///
  /// In en, this message translates to:
  /// **'{count} handled'**
  String handledFootnote(int count);

  /// No description provided for @resolvedFootnote.
  ///
  /// In en, this message translates to:
  /// **'{count} resolved'**
  String resolvedFootnote(int count);

  /// No description provided for @firstReplyFootnote.
  ///
  /// In en, this message translates to:
  /// **'First reply {duration}'**
  String firstReplyFootnote(String duration);

  /// No description provided for @hoursSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'HOURS'**
  String get hoursSectionTitle;

  /// No description provided for @hoursNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded for this period.'**
  String get hoursNotRecorded;

  /// No description provided for @adherenceBadge.
  ///
  /// In en, this message translates to:
  /// **'{percent}% adherence'**
  String adherenceBadge(int percent);

  /// No description provided for @onlineHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineHoursLabel;

  /// No description provided for @scheduledHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduledHoursLabel;

  /// No description provided for @noShiftsSetMessage.
  ///
  /// In en, this message translates to:
  /// **'No shifts set'**
  String get noShiftsSetMessage;

  /// No description provided for @msgCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'{messages} msg · {count, plural, one{1 customer} other{{count} customers}}'**
  String msgCustomersHint(int messages, int count);

  /// No description provided for @misconfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'No API host configured'**
  String get misconfiguredTitle;

  /// No description provided for @misconfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'Build with --dart-define=SCENARIO_API_HOST=host:port'**
  String get misconfiguredMessage;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @deactivateAction.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateAction;

  /// No description provided for @editCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomerTitle;

  /// No description provided for @customerUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Customer updated'**
  String get customerUpdatedSnackbar;

  /// No description provided for @displayNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayNameFieldLabel;

  /// No description provided for @cityFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityFieldLabel;

  /// No description provided for @countryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryFieldLabel;

  /// No description provided for @tagsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsFieldLabel;

  /// No description provided for @addEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get addEmployeeTitle;

  /// No description provided for @editEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get editEmployeeTitle;

  /// No description provided for @employeeAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Employee added'**
  String get employeeAddedSnackbar;

  /// No description provided for @employeeUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Employee updated'**
  String get employeeUpdatedSnackbar;

  /// No description provided for @employeeFormRequiredFieldsError.
  ///
  /// In en, this message translates to:
  /// **'Enter an email, first name and last name.'**
  String get employeeFormRequiredFieldsError;

  /// No description provided for @employeeFormPasswordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter a password for the new employee.'**
  String get employeeFormPasswordRequiredError;

  /// No description provided for @firstNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstNameFieldLabel;

  /// No description provided for @lastNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastNameFieldLabel;

  /// No description provided for @roleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleFieldLabel;

  /// No description provided for @employeeTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get employeeTitleFieldLabel;

  /// No description provided for @avatarUrlFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar URL'**
  String get avatarUrlFieldLabel;

  /// No description provided for @newPasswordOptionalFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'New password (leave blank to keep current)'**
  String get newPasswordOptionalFieldLabel;

  /// No description provided for @activeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeFieldLabel;

  /// No description provided for @teamsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teamsFieldLabel;

  /// No description provided for @teamsLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load teams.'**
  String get teamsLoadFailedMessage;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get roleSupervisor;

  /// No description provided for @roleTeamLeader.
  ///
  /// In en, this message translates to:
  /// **'Team leader'**
  String get roleTeamLeader;

  /// No description provided for @roleQa.
  ///
  /// In en, this message translates to:
  /// **'QA'**
  String get roleQa;

  /// No description provided for @roleAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get roleAgent;

  /// No description provided for @deactivateEmployeeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate employee?'**
  String get deactivateEmployeeConfirmTitle;

  /// No description provided for @deactivateEmployeeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to sign in or receive conversations. Their history and past conversations are kept.'**
  String deactivateEmployeeConfirmBody(String name);

  /// No description provided for @employeeDeactivatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String employeeDeactivatedSnackbar(String name);

  /// No description provided for @addTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Add team'**
  String get addTeamTitle;

  /// No description provided for @editTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit team'**
  String get editTeamTitle;

  /// No description provided for @teamAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Team added'**
  String get teamAddedSnackbar;

  /// No description provided for @teamUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Team updated'**
  String get teamUpdatedSnackbar;

  /// No description provided for @addTeamNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter a team name.'**
  String get addTeamNameRequiredError;

  /// No description provided for @teamNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Team name'**
  String get teamNameFieldLabel;

  /// No description provided for @descriptionFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionFieldLabel;

  /// No description provided for @colorFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorFieldLabel;

  /// No description provided for @leadersFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Leaders'**
  String get leadersFieldLabel;

  /// No description provided for @membersFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersFieldLabel;

  /// No description provided for @employeesLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load employees.'**
  String get employeesLoadFailedMessage;

  /// Heading for the team form's channel-responsibilities section
  ///
  /// In en, this message translates to:
  /// **'Channel responsibilities'**
  String get teamResponsibilitiesTitle;

  /// Explanation text below the team responsibilities section
  ///
  /// In en, this message translates to:
  /// **'Choose which channels or accounts this team should receive new conversations from.'**
  String get teamResponsibilitiesDescription;

  /// No description provided for @teamResponsibilityNone.
  ///
  /// In en, this message translates to:
  /// **'No responsibility'**
  String get teamResponsibilityNone;

  /// No description provided for @teamResponsibilitiesLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this team\'s channel responsibilities, so they can\'t be changed right now. Your other changes still save.'**
  String get teamResponsibilitiesLoadFailedMessage;

  /// No description provided for @deactivateTeamConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate team?'**
  String get deactivateTeamConfirmTitle;

  /// No description provided for @deactivateTeamConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be available for routing conversations. Existing conversations and assignment history are kept.'**
  String deactivateTeamConfirmBody(String name);

  /// No description provided for @teamDeactivatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} deactivated'**
  String teamDeactivatedSnackbar(String name);

  /// No description provided for @rerunAnalysisTooltip.
  ///
  /// In en, this message translates to:
  /// **'Re-run analysis'**
  String get rerunAnalysisTooltip;

  /// No description provided for @loadingIntelligenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading intelligence…'**
  String get loadingIntelligenceLabel;

  /// No description provided for @notAnalyzedYetTitle.
  ///
  /// In en, this message translates to:
  /// **'Not analyzed yet'**
  String get notAnalyzedYetTitle;

  /// No description provided for @notAnalyzedYetMessage.
  ///
  /// In en, this message translates to:
  /// **'This conversation has no intelligence read yet. It appears once the analyzer runs, automatically or on demand.'**
  String get notAnalyzedYetMessage;

  /// No description provided for @runAnalysisButton.
  ///
  /// In en, this message translates to:
  /// **'Run analysis'**
  String get runAnalysisButton;

  /// No description provided for @reviewBannerDefaultReason.
  ///
  /// In en, this message translates to:
  /// **'This conversation needs a human look.'**
  String get reviewBannerDefaultReason;

  /// No description provided for @intelligenceSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get intelligenceSummaryLabel;

  /// No description provided for @suggestedNextStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested next step'**
  String get suggestedNextStepLabel;

  /// No description provided for @interestedInLabel.
  ///
  /// In en, this message translates to:
  /// **'Interested in'**
  String get interestedInLabel;

  /// No description provided for @buyingSignalsLabel.
  ///
  /// In en, this message translates to:
  /// **'Buying signals'**
  String get buyingSignalsLabel;

  /// No description provided for @objectionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Objections'**
  String get objectionsLabel;

  /// No description provided for @lastAnalyzedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last analyzed {when}'**
  String lastAnalyzedLabel(String when);

  /// No description provided for @resetToAiButton.
  ///
  /// In en, this message translates to:
  /// **'Reset to AI'**
  String get resetToAiButton;

  /// No description provided for @setScoreByHandTooltip.
  ///
  /// In en, this message translates to:
  /// **'Set score by hand'**
  String get setScoreByHandTooltip;

  /// No description provided for @handedBackToAnalyzerMessage.
  ///
  /// In en, this message translates to:
  /// **'Handed back to the analyzer'**
  String get handedBackToAnalyzerMessage;

  /// No description provided for @leadScoreUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Lead score updated'**
  String get leadScoreUpdatedMessage;

  /// No description provided for @setLeadScoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the lead score'**
  String get setLeadScoreDialogTitle;

  /// No description provided for @leadScoreRangeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Score (0–100)'**
  String get leadScoreRangeFieldLabel;

  /// No description provided for @leadScoreFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'This overrides the analyzer\'s number.'**
  String get leadScoreFieldHelper;

  /// No description provided for @setByEmployeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Set by {name}'**
  String setByEmployeeLabel(String name);

  /// No description provided for @aiGeneratedLabel.
  ///
  /// In en, this message translates to:
  /// **'AI-generated'**
  String get aiGeneratedLabel;

  /// No description provided for @analyzerOwnReadLabel.
  ///
  /// In en, this message translates to:
  /// **'Analyzer\'s own read: {score}'**
  String analyzerOwnReadLabel(int score);

  /// No description provided for @unconfirmedPurchaseClaimLabel.
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed purchase claim'**
  String get unconfirmedPurchaseClaimLabel;

  /// No description provided for @confirmPurchaseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this purchase?'**
  String get confirmPurchaseDialogTitle;

  /// No description provided for @rejectPurchaseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this claim?'**
  String get rejectPurchaseDialogTitle;

  /// No description provided for @noteOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptionalLabel;

  /// No description provided for @notYetButton.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYetButton;

  /// No description provided for @purchaseConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Purchase confirmed'**
  String get purchaseConfirmedMessage;

  /// No description provided for @purchaseNotConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Recorded as not confirmed'**
  String get purchaseNotConfirmedMessage;

  /// No description provided for @purchaseHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase confirmation history'**
  String get purchaseHistoryTitle;

  /// No description provided for @purchaseHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the history.'**
  String get purchaseHistoryLoadError;

  /// No description provided for @purchaseHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rulings recorded yet.'**
  String get purchaseHistoryEmpty;

  /// No description provided for @notConfirmedBadge.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get notConfirmedBadge;

  /// No description provided for @anEmployeeLabel.
  ///
  /// In en, this message translates to:
  /// **'An employee'**
  String get anEmployeeLabel;

  /// No description provided for @intelligenceDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Generated from conversation text by {version}. Treat this as a suggestion — verify before acting.'**
  String intelligenceDisclaimer(String version);

  /// No description provided for @intelligenceTheAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'the analyzer'**
  String get intelligenceTheAnalyzer;

  /// No description provided for @showSignalsBehindScore.
  ///
  /// In en, this message translates to:
  /// **'Show the {count} signals behind this score'**
  String showSignalsBehindScore(int count);

  /// No description provided for @hideSignalsBehindScore.
  ///
  /// In en, this message translates to:
  /// **'Hide the {count} signals behind this score'**
  String hideSignalsBehindScore(int count);

  /// No description provided for @scoreOverriddenDetail.
  ///
  /// In en, this message translates to:
  /// **'Set to {score} by {name} on {when}. The analyzer scores this {autoScore}.'**
  String scoreOverriddenDetail(
    int score,
    String name,
    String when,
    int autoScore,
  );

  /// No description provided for @autoScoreAction.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoScoreAction;

  /// No description provided for @metaScoreAction.
  ///
  /// In en, this message translates to:
  /// **'Meta'**
  String get metaScoreAction;

  /// No description provided for @returnToAutoScoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'Return to the analyzer\'s score of {score}'**
  String returnToAutoScoreTooltip(int score);

  /// No description provided for @sendStageToMetaTooltip.
  ///
  /// In en, this message translates to:
  /// **'Report stage conversion to Meta'**
  String get sendStageToMetaTooltip;

  /// No description provided for @purchaseStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase status'**
  String get purchaseStatusLabel;

  /// No description provided for @confidenceFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidenceFieldLabel;

  /// No description provided for @sentimentFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Sentiment'**
  String get sentimentFieldLabel;

  /// No description provided for @intentFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Intent'**
  String get intentFieldLabel;

  /// No description provided for @urgencyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get urgencyFieldLabel;

  /// No description provided for @noneValue.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneValue;

  /// No description provided for @noBuyingSignalsMessage.
  ///
  /// In en, this message translates to:
  /// **'No buying signals detected yet'**
  String get noBuyingSignalsMessage;

  /// No description provided for @recommendedNextActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended next action'**
  String get recommendedNextActionTitle;

  /// No description provided for @templatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Message templates'**
  String get templatesTitle;

  /// No description provided for @templatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-approved WhatsApp messages you can send outside the 24-hour window.'**
  String get templatesSubtitle;

  /// No description provided for @wabaAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business account'**
  String get wabaAccountLabel;

  /// No description provided for @templatesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 template on this account} other{{count} templates on this account}}'**
  String templatesCount(int count);

  /// No description provided for @refreshAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshAction;

  /// No description provided for @createTemplateAction.
  ///
  /// In en, this message translates to:
  /// **'Create template'**
  String get createTemplateAction;

  /// No description provided for @templateNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get templateNameLabel;

  /// No description provided for @templateCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get templateCategoryLabel;

  /// No description provided for @templateLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get templateLanguageLabel;

  /// No description provided for @templateStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get templateStatusLabel;

  /// No description provided for @templateMetaIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Meta ID'**
  String get templateMetaIdLabel;

  /// No description provided for @noTemplatesFound.
  ///
  /// In en, this message translates to:
  /// **'No templates found'**
  String get noTemplatesFound;

  /// No description provided for @noTemplatesMessage.
  ///
  /// In en, this message translates to:
  /// **'No message templates have been created for this WhatsApp Business account.'**
  String get noTemplatesMessage;

  /// No description provided for @noWabaAccounts.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp accounts connected'**
  String get noWabaAccounts;

  /// No description provided for @noWabaAccountsMessage.
  ///
  /// In en, this message translates to:
  /// **'Connect a WhatsApp Business account in Settings to manage message templates.'**
  String get noWabaAccountsMessage;

  /// No description provided for @createTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create message template'**
  String get createTemplateTitle;

  /// No description provided for @createTemplateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit a new WhatsApp message template for Meta review.'**
  String get createTemplateSubtitle;

  /// No description provided for @templateNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Lowercase letters, numbers, and underscores only'**
  String get templateNameHelper;

  /// No description provided for @templateBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Message body'**
  String get templateBodyLabel;

  /// No description provided for @templateBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the template message text. You can include variables.'**
  String get templateBodyHint;

  /// No description provided for @submitForReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get submitForReviewAction;

  /// No description provided for @templateSubmittedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Template submitted for review'**
  String get templateSubmittedSnackbar;

  /// No description provided for @templateInvalidNameError.
  ///
  /// In en, this message translates to:
  /// **'Template name must use lowercase letters, numbers and underscores only.'**
  String get templateInvalidNameError;

  /// No description provided for @templateEmptyBodyError.
  ///
  /// In en, this message translates to:
  /// **'Template body cannot be empty.'**
  String get templateEmptyBodyError;

  /// No description provided for @templateRejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason: {reason}'**
  String templateRejectedReason(String reason);

  /// No description provided for @templateUnsupportedNotice.
  ///
  /// In en, this message translates to:
  /// **'Unsupported components: {components}'**
  String templateUnsupportedNotice(String components);

  /// Button on each template row that opens the send sheet
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendTemplateAction;

  /// Title of the send-template sheet, naming the template
  ///
  /// In en, this message translates to:
  /// **'Send \"{name}\"'**
  String sendTemplateSheetTitle(String name);

  /// Subtitle naming the sending WhatsApp Business account
  ///
  /// In en, this message translates to:
  /// **'From {account}. This opens a conversation if there isn\'t one already.'**
  String sendTemplateSheetSubtitle(String account);

  /// Section label above the recipient type selector
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get sendTemplateRecipientLabel;

  /// Recipient option: pick a customer already in the system
  ///
  /// In en, this message translates to:
  /// **'Existing customer'**
  String get sendTemplateExistingCustomer;

  /// Recipient option: type a phone number by hand
  ///
  /// In en, this message translates to:
  /// **'New phone number'**
  String get sendTemplateNewPhone;

  /// Placeholder in the customer search field
  ///
  /// In en, this message translates to:
  /// **'Search by name, phone or email...'**
  String get sendTemplateCustomerSearchHint;

  /// Empty state when the customer search returns nothing
  ///
  /// In en, this message translates to:
  /// **'No customers match that search.'**
  String get sendTemplateNoCustomersFound;

  /// Shown under a customer who has no phone number stored
  ///
  /// In en, this message translates to:
  /// **'No phone number on file'**
  String get sendTemplateNoPhoneOnFile;

  /// Label for the manual phone number field
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get sendTemplatePhoneLabel;

  /// Helper text explaining the backend phone rules
  ///
  /// In en, this message translates to:
  /// **'Include the country code. A number starting with 0 is refused rather than guessed at — the customer is created automatically if they are new.'**
  String get sendTemplatePhoneHelper;

  /// Label above the template body preview
  ///
  /// In en, this message translates to:
  /// **'PREVIEW'**
  String get sendTemplatePreviewLabel;

  /// Success message after an outbound template send
  ///
  /// In en, this message translates to:
  /// **'Template sent to {name}'**
  String sendTemplateSentSnackbar(String name);

  /// No description provided for @loadingTemplates.
  ///
  /// In en, this message translates to:
  /// **'Loading templates…'**
  String get loadingTemplates;

  /// No description provided for @noTemplatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No templates available'**
  String get noTemplatesAvailable;

  /// No description provided for @groupedConversationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation} other{{count} conversations}}'**
  String groupedConversationsCount(int count);

  /// No description provided for @selectConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Select conversation'**
  String get selectConversationTitle;

  /// No description provided for @selectConversationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Available WhatsApp conversations for this customer'**
  String get selectConversationSubtitle;

  /// No description provided for @switchConversationAction.
  ///
  /// In en, this message translates to:
  /// **'Switch conversation'**
  String get switchConversationAction;

  /// No description provided for @openConversationAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openConversationAction;

  /// No description provided for @currentConversationBadge.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentConversationBadge;

  /// No description provided for @whatsappConversationsGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp conversations'**
  String get whatsappConversationsGroupTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsAllRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked read'**
  String get notificationsAllRead;

  /// No description provided for @notificationsOpenConversation.
  ///
  /// In en, this message translates to:
  /// **'Open conversation'**
  String get notificationsOpenConversation;

  /// No description provided for @notificationsUnreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String notificationsUnreadLabel(String count);

  /// No description provided for @notificationsOccurrences.
  ///
  /// In en, this message translates to:
  /// **'×{count}'**
  String notificationsOccurrences(String count);

  /// No description provided for @notificationsFallbackAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name} by fallback routing, because nobody was fully available. Please review.'**
  String notificationsFallbackAssignment(String name);

  /// No description provided for @notificationsEmployeeReassignment.
  ///
  /// In en, this message translates to:
  /// **'{count} conversations moved after {name} was deactivated.'**
  String notificationsEmployeeReassignment(String count, String name);

  /// No description provided for @notificationsSomeCouldNotBePlaced.
  ///
  /// In en, this message translates to:
  /// **'{count} could not be placed and are now unassigned.'**
  String notificationsSomeCouldNotBePlaced(String count);

  /// No description provided for @notificationsNoUsableEmployee.
  ///
  /// In en, this message translates to:
  /// **'A conversation could not be assigned — no service employee is usable.'**
  String get notificationsNoUsableEmployee;

  /// No description provided for @reasonOutsideWorkingHours.
  ///
  /// In en, this message translates to:
  /// **'Outside working hours'**
  String get reasonOutsideWorkingHours;

  /// No description provided for @reasonScheduleException.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get reasonScheduleException;

  /// No description provided for @reasonNotOnline.
  ///
  /// In en, this message translates to:
  /// **'Not online'**
  String get reasonNotOnline;

  /// No description provided for @reasonStaleHeartbeat.
  ///
  /// In en, this message translates to:
  /// **'Not reachable'**
  String get reasonStaleHeartbeat;

  /// No description provided for @reasonAtCapacity.
  ///
  /// In en, this message translates to:
  /// **'At capacity'**
  String get reasonAtCapacity;

  /// No description provided for @reasonNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No schedule'**
  String get reasonNoSchedule;

  /// Notice shown in composer when WhatsApp 24-hour customer service messaging window is closed
  ///
  /// In en, this message translates to:
  /// **'The WhatsApp customer-service window has closed.'**
  String get whatsappWindowClosedTitle;

  /// Detailed explanation of closed WhatsApp window
  ///
  /// In en, this message translates to:
  /// **'More than 24 hours have passed since {name} last wrote, so Meta will reject a free-text message. Send an approved template to continue the conversation.'**
  String whatsappWindowClosedDetail(String name);

  /// Notice shown in composer when the conversation status is closed
  ///
  /// In en, this message translates to:
  /// **'This conversation is closed. Reopen it before replying.'**
  String get conversationClosedNotice;

  /// Button to switch to template composer mode
  ///
  /// In en, this message translates to:
  /// **'Send a template'**
  String get useTemplateAction;

  /// Snackbar shown after successfully sending a template
  ///
  /// In en, this message translates to:
  /// **'Template sent'**
  String get templateSentSnackbar;

  /// Title for reassign unanswered conversation timeout setting
  ///
  /// In en, this message translates to:
  /// **'Reassign unanswered conversation after'**
  String get reassignAfterTitle;

  /// Description for reassign unanswered conversation timeout setting
  ///
  /// In en, this message translates to:
  /// **'If the assigned agent does not reply within this period, OmniChannel will try to reassign the conversation to another available agent.'**
  String get reassignAfterHint;

  /// Notice that timer restarts after each reassignment
  ///
  /// In en, this message translates to:
  /// **'The timer restarts after each reassignment.'**
  String get reassignAfterRestart;

  /// Allowed range for reassign unanswered conversation in minutes
  ///
  /// In en, this message translates to:
  /// **'Between 1 and 1440 minutes.'**
  String get reassignAfterRange;

  /// Unit label for minutes next to input
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get reassignAfterUnit;

  /// Snackbar shown after successfully saving reassignment time
  ///
  /// In en, this message translates to:
  /// **'Reassignment time saved'**
  String get reassignSaved;

  /// Validation error for reassignment timeout range
  ///
  /// In en, this message translates to:
  /// **'Must be between 1 and 1440 minutes.'**
  String get reassignInvalidRangeError;

  /// Title for sticky conversation ownership setting
  ///
  /// In en, this message translates to:
  /// **'Keep conversations with the same employee'**
  String get stickyOwnershipTitle;

  /// Description for sticky conversation ownership setting
  ///
  /// In en, this message translates to:
  /// **'Once an employee has answered a customer, the conversation stays with that employee even if the customer returns later, or the employee is offline or busy. Turn this off to let the timeout above reassign a conversation the owner has not answered.'**
  String get stickyOwnershipHint;

  /// Label for On state of sticky conversation ownership
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get stickyOwnershipOn;

  /// Label for Off state of sticky conversation ownership
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stickyOwnershipOff;

  /// Snackbar shown after saving sticky conversation ownership
  ///
  /// In en, this message translates to:
  /// **'Ownership setting saved'**
  String get stickyOwnershipSaved;

  /// Title for maximum unanswered reassignments setting
  ///
  /// In en, this message translates to:
  /// **'Maximum unanswered reassignments'**
  String get maxHopsTitle;

  /// Description for maximum unanswered reassignments setting
  ///
  /// In en, this message translates to:
  /// **'A safety limit. It counts only reassignments made before anyone has answered the customer — once an employee replies, the count starts again. When the limit is reached the conversation stops being passed on and stays with its current employee.'**
  String get maxHopsHint;

  /// Allowed range for maximum unanswered reassignments
  ///
  /// In en, this message translates to:
  /// **'Between 1 and 20.'**
  String get maxHopsRange;

  /// Snackbar shown after saving maximum unanswered reassignments
  ///
  /// In en, this message translates to:
  /// **'Reassignment limit saved'**
  String get maxHopsSaved;

  /// Validation error for maximum unanswered reassignments range
  ///
  /// In en, this message translates to:
  /// **'Must be between 1 and 20.'**
  String get maxHopsInvalidRangeError;

  /// Generic Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// Section title for employee automatic allocation
  ///
  /// In en, this message translates to:
  /// **'Automatic allocation'**
  String get automaticAllocationTitle;

  /// Description explaining how automatic allocation settings are used
  ///
  /// In en, this message translates to:
  /// **'Used by the routing engine to decide whether this person can receive a new conversation right now.'**
  String get automaticAllocationDescription;

  /// Label for the chat capacity input field
  ///
  /// In en, this message translates to:
  /// **'Chat capacity'**
  String get chatCapacityFieldTitle;

  /// Placeholder text when chat capacity uses the organization default
  ///
  /// In en, this message translates to:
  /// **'Organization default'**
  String get chatCapacityOrgDefaultPlaceholder;

  /// Explanation text below the chat capacity field
  ///
  /// In en, this message translates to:
  /// **'How many open conversations this person may hold at once. Leave empty to follow the organization default, so a later change to that default still reaches them. Zero means they receive nothing.'**
  String get chatCapacityFieldDescription;

  /// Error when chat capacity is outside the allowed 0-200 range
  ///
  /// In en, this message translates to:
  /// **'Capacity must be between 0 and 200.'**
  String get chatCapacityInvalidRangeError;

  /// Heading for the employee form's channel-scope section
  ///
  /// In en, this message translates to:
  /// **'Channel scope'**
  String get routingChannelScopeTitle;

  /// Explanation text below the channel scope section
  ///
  /// In en, this message translates to:
  /// **'A hard limit on which channels this person can be assigned or routed conversations from. Narrowing this never removes conversations they already own.'**
  String get routingChannelScopeDescription;

  /// No description provided for @routingChannelScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All channels'**
  String get routingChannelScopeAll;

  /// No description provided for @routingChannelScopeSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected channels'**
  String get routingChannelScopeSelected;

  /// Error when SELECTED scope is chosen but no provider is picked
  ///
  /// In en, this message translates to:
  /// **'Choose at least one channel.'**
  String get routingChannelScopeRequiredError;

  /// Heading for the working hours section
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHoursTitle;

  /// Helper note showing the timezone for working hours
  ///
  /// In en, this message translates to:
  /// **'Working hours are interpreted in: {timezone}'**
  String workingHoursTimezoneHelper(String timezone);

  /// Status text indicating an employee is not working on a day
  ///
  /// In en, this message translates to:
  /// **'Not working'**
  String get dayNotWorking;

  /// Warning shown when no working hours are configured for an employee
  ///
  /// In en, this message translates to:
  /// **'No hours set — this employee will not receive automatically assigned conversations. That is deliberate: unset never means always available.'**
  String get noWorkingHoursWarning;

  /// Monday weekday name
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// Tuesday weekday name
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// Wednesday weekday name
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// Thursday weekday name
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// Friday weekday name
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// Saturday weekday name
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// Sunday weekday name
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// Title for working hours interval editor
  ///
  /// In en, this message translates to:
  /// **'Edit working hours'**
  String get editWorkingHoursTitle;

  /// Button to add a working interval
  ///
  /// In en, this message translates to:
  /// **'Add interval'**
  String get addIntervalAction;

  /// Label for interval start time
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTimeLabel;

  /// Label for interval end time
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endTimeLabel;

  /// Validation error when interval start time is not before end time
  ///
  /// In en, this message translates to:
  /// **'Start time must be before end time'**
  String get invalidIntervalStartBeforeEnd;

  /// Validation error when intervals on the same day overlap
  ///
  /// In en, this message translates to:
  /// **'Intervals cannot overlap'**
  String get overlappingIntervalsError;

  /// Validation error for invalid time format
  ///
  /// In en, this message translates to:
  /// **'Time must be in HH:MM format'**
  String get invalidTimeFormatError;

  /// Action to clear all hours for a weekday
  ///
  /// In en, this message translates to:
  /// **'Clear all hours'**
  String get clearDayHoursAction;

  /// Preset date filter for today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateFilterToday;

  /// Preset date filter for the previous calendar day
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateFilterYesterday;

  /// Preset date filter for today and the two days before it
  ///
  /// In en, this message translates to:
  /// **'Last 3 days'**
  String get dateFilterLast3Days;

  /// Preset date filter for last 7 days
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dateFilterLast7Days;

  /// Preset date filter for last 30 days
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dateFilterLast30Days;

  /// Preset date filter for this month
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dateFilterThisMonth;

  /// Preset date filter for last month
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get dateFilterLastMonth;

  /// Custom date range filter option
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get dateFilterCustomRange;

  /// Label for custom date range start date
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get dateFilterFrom;

  /// Label for custom date range end date
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get dateFilterTo;

  /// Button to apply custom date filter
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get dateFilterApply;

  /// Error when from date is after to date
  ///
  /// In en, this message translates to:
  /// **'Invalid date range'**
  String get dateFilterInvalidRange;

  /// Error when custom date range exceeds 366 days
  ///
  /// In en, this message translates to:
  /// **'Date range cannot exceed 366 days'**
  String get dateFilterRangeExceedsLimit;

  /// Placeholder format for date input
  ///
  /// In en, this message translates to:
  /// **'mm/dd/yyyy'**
  String get dateFilterPlaceholder;

  /// Title for the date filter sheet
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateFilterTitle;

  /// Subtitle for Connect WhatsApp modal
  ///
  /// In en, this message translates to:
  /// **'You will finish signing in on Meta\'s own page. Nothing to copy or paste.'**
  String get connectWhatsAppSubtitle;

  /// Title for existing WhatsApp number option
  ///
  /// In en, this message translates to:
  /// **'I already use this number in WhatsApp Business'**
  String get whatsappOptionExistingTitle;

  /// Description for existing WhatsApp number option
  ///
  /// In en, this message translates to:
  /// **'Keep using the WhatsApp Business app on your phone exactly as you do now. Messages will appear here as well, and the chat history comes across.'**
  String get whatsappOptionExistingDesc;

  /// Button text for existing WhatsApp number option
  ///
  /// In en, this message translates to:
  /// **'Use my existing number'**
  String get whatsappOptionExistingButton;

  /// Title for new WhatsApp number option
  ///
  /// In en, this message translates to:
  /// **'I want to set up a new number'**
  String get whatsappOptionNewTitle;

  /// Description for new WhatsApp number option
  ///
  /// In en, this message translates to:
  /// **'Add a number that is not on WhatsApp yet, or one you are ready to move over. You will confirm it with a code from Meta.'**
  String get whatsappOptionNewDesc;

  /// Button text for new WhatsApp number option
  ///
  /// In en, this message translates to:
  /// **'Set up a new number'**
  String get whatsappOptionNewButton;

  /// Label for selecting all accounts in the platform account filter
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get allAccountsFilter;

  /// Accessibility label for platform account filter button
  ///
  /// In en, this message translates to:
  /// **'{provider} account'**
  String accountFilterFor(String provider);

  /// Section title in user menu for setting availability
  ///
  /// In en, this message translates to:
  /// **'Set availability'**
  String get setAvailabilityTitle;

  /// Snackbar notification after changing availability
  ///
  /// In en, this message translates to:
  /// **'You are now {status}.'**
  String availabilityChanged(String status);

  /// Snackbar notification when changing availability fails
  ///
  /// In en, this message translates to:
  /// **'Could not update availability'**
  String get availabilityFailed;

  /// Tooltip for user account menu button
  ///
  /// In en, this message translates to:
  /// **'User account'**
  String get userAccountMenuTooltip;

  /// Tooltip for unresolved conversation checkmark button
  ///
  /// In en, this message translates to:
  /// **'Resolve conversation'**
  String get resolveConversationTooltip;

  /// Tooltip for resolved conversation double-check button
  ///
  /// In en, this message translates to:
  /// **'Conversation resolved'**
  String get conversationResolvedTooltip;

  /// Snackbar notification when updating conversation status fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update status. Please try again.'**
  String get statusUpdateFailedMessage;

  /// No description provided for @savedRepliesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved replies'**
  String get savedRepliesTitle;

  /// No description provided for @savedRepliesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Insert a saved reply'**
  String get savedRepliesTooltip;

  /// No description provided for @savedRepliesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search saved replies'**
  String get savedRepliesSearchHint;

  /// No description provided for @savedRepliesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading saved replies…'**
  String get savedRepliesLoading;

  /// No description provided for @savedRepliesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved replies yet.'**
  String get savedRepliesEmpty;

  /// No description provided for @savedRepliesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No saved reply matches your search.'**
  String get savedRepliesNoMatch;

  /// No description provided for @savedReplyScopePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get savedReplyScopePersonal;

  /// No description provided for @savedReplyScopeTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get savedReplyScopeTeam;

  /// No description provided for @savedReplyScopeOrganization.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get savedReplyScopeOrganization;

  /// No description provided for @tiktokSharedPost.
  ///
  /// In en, this message translates to:
  /// **'Shared a TikTok post'**
  String get tiktokSharedPost;

  /// No description provided for @tiktokOpenOnTikTok.
  ///
  /// In en, this message translates to:
  /// **'Open on TikTok'**
  String get tiktokOpenOnTikTok;

  /// No description provided for @tiktokQuestionCard.
  ///
  /// In en, this message translates to:
  /// **'Question card: {title}'**
  String tiktokQuestionCard(String title);

  /// No description provided for @tiktokQuestionCardUntitled.
  ///
  /// In en, this message translates to:
  /// **'Question card'**
  String get tiktokQuestionCardUntitled;

  /// No description provided for @tiktokUnsupportedContent.
  ///
  /// In en, this message translates to:
  /// **'This TikTok message can’t be shown here. Open the conversation in TikTok to see it.'**
  String get tiktokUnsupportedContent;

  /// No description provided for @deliveryErrorChannelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'TikTok is not available to you yet. The message was not sent.'**
  String get deliveryErrorChannelUnavailable;

  /// No description provided for @deliveryErrorTiktokTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'TikTok no longer accepts this account’s authorization. Ask an administrator to reconnect TikTok.'**
  String get deliveryErrorTiktokTokenInvalid;

  /// No description provided for @deliveryErrorTiktokPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'TikTok refused this action for this account. Ask an administrator to check the TikTok connection.'**
  String get deliveryErrorTiktokPermissionDenied;

  /// No description provided for @deliveryErrorTiktokInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'TikTok could not accept this message. It was not sent.'**
  String get deliveryErrorTiktokInvalidRequest;

  /// No description provided for @deliveryErrorTiktokMessagingLimit.
  ///
  /// In en, this message translates to:
  /// **'TikTok’s reply limit for this conversation has been reached. The message was not sent.'**
  String get deliveryErrorTiktokMessagingLimit;

  /// No description provided for @deliveryErrorTiktokRateLimited.
  ///
  /// In en, this message translates to:
  /// **'TikTok was busy and the message could not be sent after several tries. Try again.'**
  String get deliveryErrorTiktokRateLimited;

  /// No description provided for @deliveryErrorTiktokNotEligible.
  ///
  /// In en, this message translates to:
  /// **'TikTok does not allow Business Messaging for this account. The message was not sent.'**
  String get deliveryErrorTiktokNotEligible;

  /// No description provided for @deliveryErrorTiktokUnavailable.
  ///
  /// In en, this message translates to:
  /// **'TikTok had a temporary problem. The message was not sent; try again.'**
  String get deliveryErrorTiktokUnavailable;

  /// No description provided for @deliveryErrorTiktokMediaRejected.
  ///
  /// In en, this message translates to:
  /// **'TikTok could not accept this file.'**
  String get deliveryErrorTiktokMediaRejected;

  /// No description provided for @deliveryErrorTiktokUnknownError.
  ///
  /// In en, this message translates to:
  /// **'TikTok refused this message. It was not sent.'**
  String get deliveryErrorTiktokUnknownError;

  /// No description provided for @deliveryErrorTiktokNotReady.
  ///
  /// In en, this message translates to:
  /// **'This TikTok connection is not ready to send messages. Ask an administrator to check it.'**
  String get deliveryErrorTiktokNotReady;

  /// No description provided for @deliveryErrorTiktokNoCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'TikTok only lets a business message a customer who has written first. The message was not sent.'**
  String get deliveryErrorTiktokNoCustomerMessage;

  /// No description provided for @tiktokLimitReachedNotice.
  ///
  /// In en, this message translates to:
  /// **'TikTok’s reply limit for this conversation has been reached.'**
  String get tiktokLimitReachedNotice;

  /// No description provided for @tiktokLimitReachedDetail.
  ///
  /// In en, this message translates to:
  /// **'You can send again as soon as the customer writes back.'**
  String get tiktokLimitReachedDetail;

  /// No description provided for @tiktokNoCustomerMessageNotice.
  ///
  /// In en, this message translates to:
  /// **'TikTok only lets a business message a customer who has written first.'**
  String get tiktokNoCustomerMessageNotice;

  /// No description provided for @tiktokMessagesRemaining.
  ///
  /// In en, this message translates to:
  /// **'TikTok allows {count} more messages until the customer replies.'**
  String tiktokMessagesRemaining(int count);

  /// No description provided for @tiktokRegionNotice.
  ///
  /// In en, this message translates to:
  /// **'TikTok Business Messaging is available for all Business Accounts except those signed up in the US, the European Economic Area, Switzerland and the UK. Personal accounts cannot be connected.'**
  String get tiktokRegionNotice;

  /// No description provided for @tiktokReadinessNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not verified. Reconnect this account to check that TikTok allows Business Messaging for it.'**
  String get tiktokReadinessNotChecked;

  /// No description provided for @tiktokReadinessUnknown.
  ///
  /// In en, this message translates to:
  /// **'Connected, but TikTok could not confirm Business Messaging yet. Reconnect later to check again.'**
  String get tiktokReadinessUnknown;

  /// No description provided for @tiktokReadinessMissingScopes.
  ///
  /// In en, this message translates to:
  /// **'TikTok did not grant every permission Business Messaging needs. Reconnect and approve all of them.'**
  String get tiktokReadinessMissingScopes;

  /// No description provided for @tiktokReadinessNotEligible.
  ///
  /// In en, this message translates to:
  /// **'TikTok does not allow Business Messaging for this account. Accounts signed up in the US, the EEA, Switzerland or the UK may not be eligible.'**
  String get tiktokReadinessNotEligible;

  /// No description provided for @tiktokReadinessPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'TikTok refused Business Messaging for this account. Check that it is a Business Account.'**
  String get tiktokReadinessPermissionDenied;

  /// No description provided for @tiktokReadinessTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'TikTok no longer accepts this authorization. Reconnect TikTok.'**
  String get tiktokReadinessTokenInvalid;

  /// No description provided for @tiktokReadinessReference.
  ///
  /// In en, this message translates to:
  /// **'TikTok reference: {reference}'**
  String tiktokReadinessReference(String reference);

  /// No description provided for @historyClaimedByReplying.
  ///
  /// In en, this message translates to:
  /// **'{name} took this conversation by replying'**
  String historyClaimedByReplying(String name);

  /// No description provided for @historyClaimedOwnerRestored.
  ///
  /// In en, this message translates to:
  /// **'Returned to {name}, who had already taken this conversation'**
  String historyClaimedOwnerRestored(String name);

  /// Title of the optional app-update dialog shown when Google Play has a newer build than the one installed
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// Body of the optional app-update dialog
  ///
  /// In en, this message translates to:
  /// **'A new version of Scenario is available. Update now to get the latest improvements.'**
  String get updateAvailableBody;

  /// Primary button of the update dialog; starts Google Play's in-app update, or opens this app's Play listing when that is unavailable
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNowAction;

  /// Dismiss button of the update dialogs; the update is optional and is offered again on a future launch
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLaterAction;

  /// Title of the dialog shown once Google Play has finished downloading an update the agent accepted
  ///
  /// In en, this message translates to:
  /// **'Update ready to install'**
  String get updateReadyTitle;

  /// Body of the update-downloaded dialog
  ///
  /// In en, this message translates to:
  /// **'The new version of Scenario has been downloaded. Restart the app to finish installing it.'**
  String get updateReadyBody;

  /// Primary button of the update-downloaded dialog; restarts the app into the new version
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get updateRestartAction;

  /// No description provided for @historyFallbackAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name} (fallback)'**
  String historyFallbackAssigned(String name);

  /// No description provided for @historyFallbackReasonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reasons}'**
  String historyFallbackReasonsLabel(String reasons);

  /// No description provided for @historyRerouted.
  ///
  /// In en, this message translates to:
  /// **'Rerouted from {previousName} to {name}'**
  String historyRerouted(String previousName, String name);

  /// No description provided for @historyReleasedFrom.
  ///
  /// In en, this message translates to:
  /// **'Released from {previousName} back to the queue'**
  String historyReleasedFrom(String previousName);

  /// No description provided for @tabCustomerFields.
  ///
  /// In en, this message translates to:
  /// **'Customer fields'**
  String get tabCustomerFields;

  /// No description provided for @customerFieldsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view customer fields.'**
  String get customerFieldsPermissionDenied;

  /// No description provided for @customerFieldsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer fields'**
  String get customerFieldsTabTitle;

  /// No description provided for @customerFieldsTabDescription.
  ///
  /// In en, this message translates to:
  /// **'These fields are stored on every customer record and can be filled in from a customer\'s profile. Only authorized admins can add, edit, reorder or disable them.'**
  String get customerFieldsTabDescription;

  /// No description provided for @addFieldAction.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get addFieldAction;

  /// No description provided for @noCustomerFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'No custom fields yet'**
  String get noCustomerFieldsTitle;

  /// No description provided for @noCustomerFieldsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a field to start collecting it on customer profiles.'**
  String get noCustomerFieldsMessage;

  /// No description provided for @customerFieldKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Key: {key}'**
  String customerFieldKeyLabel(String key);

  /// No description provided for @customerFieldDisabledBadge.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get customerFieldDisabledBadge;

  /// No description provided for @moveFieldUpAction.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveFieldUpAction;

  /// No description provided for @moveFieldDownAction.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveFieldDownAction;

  /// No description provided for @enableFieldAction.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableFieldAction;

  /// No description provided for @disableFieldAction.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disableFieldAction;

  /// No description provided for @customerFieldEnabledSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Field enabled'**
  String get customerFieldEnabledSnackbar;

  /// No description provided for @customerFieldDisabledSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Field disabled'**
  String get customerFieldDisabledSnackbar;

  /// No description provided for @customerFieldReorderedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Field order updated'**
  String get customerFieldReorderedSnackbar;

  /// No description provided for @addFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get addFieldTitle;

  /// No description provided for @editFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get editFieldTitle;

  /// No description provided for @fieldLabelFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get fieldLabelFieldLabel;

  /// No description provided for @fieldLabelRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter a label.'**
  String get fieldLabelRequiredError;

  /// No description provided for @fieldKeyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get fieldKeyFieldLabel;

  /// No description provided for @fieldKeyHelperTextGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated automatically from the label.'**
  String get fieldKeyHelperTextGenerated;

  /// No description provided for @fieldKeyHelperTextFixed.
  ///
  /// In en, this message translates to:
  /// **'The key cannot be changed after the field is created.'**
  String get fieldKeyHelperTextFixed;

  /// No description provided for @fieldKeyInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Use only English letters, numbers and underscores.'**
  String get fieldKeyInvalidError;

  /// No description provided for @fieldTypeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldTypeFieldLabel;

  /// No description provided for @fieldRequiredToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequiredToggleLabel;

  /// No description provided for @fieldRequiredToggleHelper.
  ///
  /// In en, this message translates to:
  /// **'A required field cannot be saved empty.'**
  String get fieldRequiredToggleHelper;

  /// No description provided for @fieldHelpTextFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Help text'**
  String get fieldHelpTextFieldLabel;

  /// No description provided for @fieldHelpTextFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Optional guidance shown under the field'**
  String get fieldHelpTextFieldHint;

  /// No description provided for @fieldPlaceholderFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Placeholder'**
  String get fieldPlaceholderFieldLabel;

  /// No description provided for @fieldPlaceholderFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Optional example text shown inside the field'**
  String get fieldPlaceholderFieldHint;

  /// No description provided for @fieldAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Field added'**
  String get fieldAddedSnackbar;

  /// No description provided for @fieldUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Field updated'**
  String get fieldUpdatedSnackbar;

  /// No description provided for @fieldTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get fieldTypeText;

  /// No description provided for @fieldTypeLongText.
  ///
  /// In en, this message translates to:
  /// **'Long text'**
  String get fieldTypeLongText;

  /// No description provided for @fieldTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Whole number'**
  String get fieldTypeNumber;

  /// No description provided for @fieldTypeDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal number'**
  String get fieldTypeDecimal;

  /// No description provided for @fieldTypeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldTypeDate;

  /// No description provided for @fieldTypeDatetime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get fieldTypeDatetime;

  /// No description provided for @fieldTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Yes / No'**
  String get fieldTypeBoolean;

  /// No description provided for @fieldTypeSelect.
  ///
  /// In en, this message translates to:
  /// **'Single choice'**
  String get fieldTypeSelect;

  /// No description provided for @fieldTypeMultiSelect.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get fieldTypeMultiSelect;

  /// No description provided for @fieldTypePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldTypePhone;

  /// No description provided for @fieldTypeEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldTypeEmail;

  /// No description provided for @tabSavedReplies.
  ///
  /// In en, this message translates to:
  /// **'Saved replies'**
  String get tabSavedReplies;

  /// No description provided for @savedRepliesPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view saved replies.'**
  String get savedRepliesPermissionDenied;

  /// No description provided for @savedRepliesTabDescription.
  ///
  /// In en, this message translates to:
  /// **'Reusable text you insert into the reply box and edit before sending. These are not WhatsApp templates and do not need Meta approval.'**
  String get savedRepliesTabDescription;

  /// No description provided for @newSavedReplyAction.
  ///
  /// In en, this message translates to:
  /// **'New saved reply'**
  String get newSavedReplyAction;

  /// No description provided for @noSavedRepliesTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved replies yet.'**
  String get noSavedRepliesTitle;

  /// No description provided for @noSavedRepliesMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a saved reply to reuse it from the composer.'**
  String get noSavedRepliesMessage;

  /// No description provided for @savedReplyDisabledBadge.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get savedReplyDisabledBadge;

  /// No description provided for @savedReplyShortcutLabel.
  ///
  /// In en, this message translates to:
  /// **'Shortcut: /{shortcut}'**
  String savedReplyShortcutLabel(String shortcut);

  /// No description provided for @savedReplyCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String savedReplyCategoryLabel(String category);

  /// No description provided for @addSavedReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'New saved reply'**
  String get addSavedReplyTitle;

  /// No description provided for @editSavedReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit saved reply'**
  String get editSavedReplyTitle;

  /// No description provided for @savedReplyTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get savedReplyTitleFieldLabel;

  /// No description provided for @savedReplyTitleRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get savedReplyTitleRequiredError;

  /// No description provided for @savedReplyShortcutFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Shortcut'**
  String get savedReplyShortcutFieldLabel;

  /// No description provided for @savedReplyShortcutFieldHint.
  ///
  /// In en, this message translates to:
  /// **'/thanks'**
  String get savedReplyShortcutFieldHint;

  /// No description provided for @savedReplyShortcutHelperText.
  ///
  /// In en, this message translates to:
  /// **'Optional. Type / followed by the shortcut in the reply box to insert it.'**
  String get savedReplyShortcutHelperText;

  /// No description provided for @savedReplyCategoryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get savedReplyCategoryFieldLabel;

  /// No description provided for @savedReplyScopeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Who can use it'**
  String get savedReplyScopeFieldLabel;

  /// No description provided for @savedReplyBodyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get savedReplyBodyFieldLabel;

  /// No description provided for @savedReplyBodyRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter the reply text.'**
  String get savedReplyBodyRequiredError;

  /// No description provided for @savedReplyBodyHelperText.
  ///
  /// In en, this message translates to:
  /// **'Use {customerToken} or {agentToken} to fill in names when the reply is inserted.'**
  String savedReplyBodyHelperText(String customerToken, String agentToken);

  /// No description provided for @savedReplyAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Saved reply added'**
  String get savedReplyAddedSnackbar;

  /// No description provided for @savedReplyUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Saved reply updated'**
  String get savedReplyUpdatedSnackbar;

  /// No description provided for @deleteSavedReplyAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteSavedReplyAction;

  /// No description provided for @deleteSavedReplyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete saved reply?'**
  String get deleteSavedReplyConfirmTitle;

  /// No description provided for @deleteSavedReplyConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will no longer be available to insert. This cannot be undone from here.'**
  String deleteSavedReplyConfirmBody(String title);

  /// No description provided for @savedReplyDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Saved reply deleted'**
  String get savedReplyDeletedSnackbar;

  /// No description provided for @exportCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsvAction;

  /// No description provided for @exportRateLimitedMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many exports in the last minute. Please wait and try again.'**
  String get exportRateLimitedMessage;

  /// No description provided for @exportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The export could not be completed. Please try again.'**
  String get exportFailedMessage;

  /// No description provided for @csvExportSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'CSV exported successfully'**
  String get csvExportSuccessMessage;

  /// No description provided for @openFileAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openFileAction;

  /// No description provided for @downloadAttachmentAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadAttachmentAction;

  /// No description provided for @downloadingAttachmentMessage.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloadingAttachmentMessage;

  /// No description provided for @attachmentDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String attachmentDownloadSuccess(String path);

  /// No description provided for @attachmentDownloadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download attachment. Please try again.'**
  String get attachmentDownloadError;

  /// No description provided for @imageSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Image saved to gallery'**
  String get imageSavedToGallery;

  /// No description provided for @imageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the image to the gallery. Please try again.'**
  String get imageSaveFailed;

  /// No description provided for @imageSaveUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t an image that can be saved to the gallery.'**
  String get imageSaveUnsupported;

  /// No description provided for @imageSavePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow storage access to save images to the gallery.'**
  String get imageSavePermissionDenied;

  /// No description provided for @imageDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the image. Please try again.'**
  String get imageDownloadFailed;

  /// No description provided for @noAppToOpenFileError.
  ///
  /// In en, this message translates to:
  /// **'No application found to open this file.'**
  String get noAppToOpenFileError;

  /// No description provided for @shareCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Share CSV'**
  String get shareCsvAction;

  /// No description provided for @tabMoreSettings.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMoreSettings;

  /// No description provided for @exportDataSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportDataSectionTitle;

  /// No description provided for @exportDataSectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your application data as CSV files.'**
  String get exportDataSectionDescription;

  /// No description provided for @exportConversationsCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Export conversations CSV'**
  String get exportConversationsCsvAction;

  /// No description provided for @exportCustomersCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Export customers CSV'**
  String get exportCustomersCsvAction;

  /// No description provided for @exportConversationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export all conversations as a CSV file.'**
  String get exportConversationsSubtitle;

  /// No description provided for @exportCustomersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export all customers as a CSV file.'**
  String get exportCustomersSubtitle;

  /// No description provided for @exportActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportActionLabel;

  /// Opens the phone's new-contact screen prefilled with the customer.
  ///
  /// In en, this message translates to:
  /// **'Add to contacts'**
  String get saveContactAction;

  /// Shown when Save to contacts is tapped for a customer without a phone number.
  ///
  /// In en, this message translates to:
  /// **'This customer has no phone number to save.'**
  String get saveContactNoPhone;

  /// Confirmation after the agent saved the contact in the system screen.
  ///
  /// In en, this message translates to:
  /// **'Contact saved.'**
  String get saveContactSaved;

  /// The device has no contacts screen the app can open.
  ///
  /// In en, this message translates to:
  /// **'Contacts can\'t be opened on this device.'**
  String get saveContactUnavailable;

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @callNoPhone.
  ///
  /// In en, this message translates to:
  /// **'This customer has no phone number to call.'**
  String get callNoPhone;

  /// No description provided for @callInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone number can\'t be dialed.'**
  String get callInvalidPhone;

  /// No description provided for @callUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The phone app can\'t be opened on this device.'**
  String get callUnavailable;

  /// No description provided for @forwardMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forwardMessageAction;

  /// No description provided for @forwardSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward to'**
  String get forwardSheetTitle;

  /// No description provided for @forwardChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the conversation to send this message to.'**
  String get forwardChooseHint;

  /// No description provided for @forwardSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations or customers'**
  String get forwardSearchHint;

  /// No description provided for @forwardNoResults.
  ///
  /// In en, this message translates to:
  /// **'No conversations found.'**
  String get forwardNoResults;

  /// No description provided for @forwardMoreHint.
  ///
  /// In en, this message translates to:
  /// **'Showing the first results. Search to narrow them down.'**
  String get forwardMoreHint;

  /// No description provided for @forwardToNamed.
  ///
  /// In en, this message translates to:
  /// **'Forward to {name}'**
  String forwardToNamed(String name);

  /// No description provided for @forwardConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward this message?'**
  String get forwardConfirmTitle;

  /// No description provided for @forwardConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It will be sent to {name} on {channel}.'**
  String forwardConfirmBody(String name, String channel);

  /// No description provided for @forwardAttachmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 attachment} other{{count} attachments}}'**
  String forwardAttachmentCount(int count);

  /// No description provided for @forwardingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Forwarding…'**
  String get forwardingInProgress;

  /// No description provided for @forwardedToMessage.
  ///
  /// In en, this message translates to:
  /// **'Forwarded to {name}.'**
  String forwardedToMessage(String name);

  /// No description provided for @forwardBlockedSystem.
  ///
  /// In en, this message translates to:
  /// **'System messages can\'t be forwarded.'**
  String get forwardBlockedSystem;

  /// No description provided for @forwardBlockedNotSent.
  ///
  /// In en, this message translates to:
  /// **'This message hasn\'t been sent yet.'**
  String get forwardBlockedNotSent;

  /// No description provided for @forwardBlockedUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This kind of message can\'t be forwarded.'**
  String get forwardBlockedUnsupported;

  /// No description provided for @forwardBlockedNothing.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing in this message to forward.'**
  String get forwardBlockedNothing;

  /// No description provided for @forwardAttachmentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'An attachment in this message isn\'t available to forward.'**
  String get forwardAttachmentUnavailable;

  /// No description provided for @forwardFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t forward the message. Check your connection and try again.'**
  String get forwardFailedMessage;

  /// No description provided for @forwardDestinationRefusedMessage.
  ///
  /// In en, this message translates to:
  /// **'That conversation can\'t receive this message right now.'**
  String get forwardDestinationRefusedMessage;

  /// No description provided for @forwardPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to send to that conversation.'**
  String get forwardPermissionDeniedMessage;

  /// No description provided for @forwardDestinationGoneMessage.
  ///
  /// In en, this message translates to:
  /// **'That conversation isn\'t available any more.'**
  String get forwardDestinationGoneMessage;

  /// No description provided for @forwardTooManyMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many messages sent. Wait a moment and try again.'**
  String get forwardTooManyMessage;

  /// No description provided for @forwardEligibilityHint.
  ///
  /// In en, this message translates to:
  /// **'Closed conversations and WhatsApp chats past the 24-hour window are hidden. Whether a conversation can receive this message is checked again before it is sent.'**
  String get forwardEligibilityHint;

  /// No description provided for @forwardHiddenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation hidden: it can\'t receive messages right now.} other{{count} conversations hidden: they can\'t receive messages right now.}}'**
  String forwardHiddenCount(int count);

  /// No description provided for @forwardNoEligible.
  ///
  /// In en, this message translates to:
  /// **'No conversations are currently eligible to receive messages.'**
  String get forwardNoEligible;

  /// No description provided for @forwardDestinationClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'That conversation is closed.'**
  String get forwardDestinationClosedMessage;

  /// No description provided for @forwardWindowClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp\'s 24-hour window for that customer has ended. A free-form message can\'t be sent until they write again.'**
  String get forwardWindowClosedMessage;

  /// No description provided for @forwardPlatformLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'That conversation isn\'t accepting more messages right now.'**
  String get forwardPlatformLimitMessage;

  /// No description provided for @forwardNoMediaMessage.
  ///
  /// In en, this message translates to:
  /// **'That conversation\'s channel can\'t receive attachments.'**
  String get forwardNoMediaMessage;

  /// Saved-reply picker chip showing replies of every category.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get savedRepliesAllCategories;

  /// Heading and chip for saved replies saved without a category.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get savedRepliesUncategorized;

  /// Confirmation after resolving, shown with an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Conversation resolved'**
  String get conversationResolvedSnackbar;

  /// No description provided for @resolveAction.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get resolveAction;

  /// Snack bar action that reverses the last action.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// Confirmation after Undo put a resolved conversation back.
  ///
  /// In en, this message translates to:
  /// **'Conversation reopened'**
  String get conversationReopenedSnackbar;

  /// Undo after resolving failed; the conversation stays resolved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo. The conversation is still resolved.'**
  String get resolveUndoFailedMessage;

  /// Product name on the sign-in screen. A brand name: not translated.
  ///
  /// In en, this message translates to:
  /// **'Scenario Omni Channel'**
  String get appProductName;

  /// Sign-in screen subtitle under the product name.
  ///
  /// In en, this message translates to:
  /// **'Manage all your conversations in one place.'**
  String get loginTagline;

  /// Tooltip of the eye button that reveals the password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// Tooltip of the eye button that hides the password again.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// Settings label above the System / Light / Dark choice.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get appearanceModeLabel;

  /// Settings label above the list of colour themes.
  ///
  /// In en, this message translates to:
  /// **'Colour theme'**
  String get colorThemeLabel;

  /// Colour theme name.
  ///
  /// In en, this message translates to:
  /// **'Ocean Blue'**
  String get colorThemeOceanBlue;

  /// Ocean Blue colour theme description.
  ///
  /// In en, this message translates to:
  /// **'The original Scenario look.'**
  String get colorThemeOceanBlueDescription;

  /// Colour theme name.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get colorThemeEmerald;

  /// Emerald colour theme description.
  ///
  /// In en, this message translates to:
  /// **'Calm green accents.'**
  String get colorThemeEmeraldDescription;

  /// Colour theme name.
  ///
  /// In en, this message translates to:
  /// **'Royal Purple'**
  String get colorThemeRoyalPurple;

  /// Royal Purple colour theme description.
  ///
  /// In en, this message translates to:
  /// **'Rich violet accents.'**
  String get colorThemeRoyalPurpleDescription;

  /// Colour theme name.
  ///
  /// In en, this message translates to:
  /// **'Graphite Orange'**
  String get colorThemeGraphiteOrange;

  /// Graphite Orange colour theme description.
  ///
  /// In en, this message translates to:
  /// **'Neutral greys with orange highlights.'**
  String get colorThemeGraphiteOrangeDescription;

  /// Action that pins a conversation for the signed-in employee only.
  ///
  /// In en, this message translates to:
  /// **'Pin conversation'**
  String get pinConversationAction;

  /// Action that removes the employee's pin.
  ///
  /// In en, this message translates to:
  /// **'Unpin conversation'**
  String get unpinConversationAction;

  /// Tooltip and screen-reader label of the pin shown on a pinned conversation.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedIndicator;

  /// Shown after the server confirmed a pin.
  ///
  /// In en, this message translates to:
  /// **'Conversation pinned'**
  String get conversationPinnedMessage;

  /// Shown after the server confirmed an unpin.
  ///
  /// In en, this message translates to:
  /// **'Conversation unpinned'**
  String get conversationUnpinnedMessage;

  /// The server refused a pin because the employee has pinned as many as allowed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the maximum number of pinned conversations.'**
  String get pinLimitReachedMessage;

  /// The conversation was removed or is no longer visible to the employee.
  ///
  /// In en, this message translates to:
  /// **'This conversation is no longer available.'**
  String get conversationUnavailableMessage;

  /// The server refused a pin for lack of permission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to pin conversations.'**
  String get pinPermissionDeniedMessage;

  /// A pin or unpin request failed for a network or server reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the pin. Please try again.'**
  String get pinRequestFailedMessage;

  /// Action that asks a colleague to review the conversation.
  ///
  /// In en, this message translates to:
  /// **'Request review'**
  String get requestReviewAction;

  /// Action that sends the pending review request to a different colleague.
  ///
  /// In en, this message translates to:
  /// **'Change reviewer'**
  String get changeReviewerAction;

  /// Action that withdraws the pending review request.
  ///
  /// In en, this message translates to:
  /// **'Withdraw review'**
  String get withdrawReviewAction;

  /// Action, for the reviewer (or an admin), that completes the review. It sends nothing to the customer.
  ///
  /// In en, this message translates to:
  /// **'Mark review complete'**
  String get completeReviewAction;

  /// Title of the conversation review sheet and banner.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewSectionTitle;

  /// Banner line naming the colleague asked to review.
  ///
  /// In en, this message translates to:
  /// **'Reviewer: {name}'**
  String reviewWithReviewer(String name);

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get reviewReviewerLabel;

  /// Field label: who asked for the review.
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get reviewRequestedByLabel;

  /// Field label: when the review was asked for.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get reviewRequestedAtLabel;

  /// Field label: the review status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get reviewStatusLabel;

  /// Field label: the note sent with the review request.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get reviewNoteLabel;

  /// Display name of the PENDING review status.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get reviewStatusPending;

  /// Explains, in the request sheet, that a review is not a transfer.
  ///
  /// In en, this message translates to:
  /// **'A colleague looks over this conversation. It stays assigned as it is, and you can keep replying.'**
  String get reviewExplanation;

  /// Hint above the reviewer list.
  ///
  /// In en, this message translates to:
  /// **'Choose a colleague who can review conversations.'**
  String get reviewChooseReviewerHint;

  /// Hint in the optional note field.
  ///
  /// In en, this message translates to:
  /// **'What should the reviewer look at?'**
  String get reviewNoteHint;

  /// Submits the review request.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get reviewSubmitButton;

  /// Validation: no reviewer picked.
  ///
  /// In en, this message translates to:
  /// **'Choose a reviewer.'**
  String get reviewReviewerRequired;

  /// The reviewer list is empty.
  ///
  /// In en, this message translates to:
  /// **'No colleagues found.'**
  String get reviewNoColleaguesFound;

  /// No description provided for @reviewNoEligibleReviewers.
  ///
  /// In en, this message translates to:
  /// **'No one can be asked to review this conversation right now.'**
  String get reviewNoEligibleReviewers;

  /// Marks the colleague the pending review is with.
  ///
  /// In en, this message translates to:
  /// **'Current reviewer'**
  String get reviewCurrentReviewerLabel;

  /// Shown after the server confirmed a review request.
  ///
  /// In en, this message translates to:
  /// **'Review requested from {name}'**
  String reviewRequestedMessage(String name);

  /// Shown after the server confirmed a retargeted review.
  ///
  /// In en, this message translates to:
  /// **'Reviewer changed to {name}'**
  String reviewerChangedMessage(String name);

  /// Shown after the server confirmed a withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Review withdrawn'**
  String get reviewWithdrawnMessage;

  /// Shown after the server confirmed the review is complete.
  ///
  /// In en, this message translates to:
  /// **'Review completed'**
  String get reviewCompletedMessage;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this review?'**
  String get withdrawReviewConfirmTitle;

  /// Confirmation dialog body.
  ///
  /// In en, this message translates to:
  /// **'The reviewer will no longer be asked to look at this conversation.'**
  String get withdrawReviewConfirmMessage;

  /// The server refused the chosen reviewer (400).
  ///
  /// In en, this message translates to:
  /// **'This person can\'t be asked to review this conversation.'**
  String get reviewReviewerNotEligibleMessage;

  /// The server refused a review action for lack of permission (403).
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get reviewPermissionDeniedMessage;

  /// Withdraw or complete found no pending review (409).
  ///
  /// In en, this message translates to:
  /// **'There\'s no review pending on this conversation.'**
  String get reviewNotPendingMessage;

  /// A review action failed for a network or server reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the review. Please try again.'**
  String get reviewRequestFailedMessage;

  /// Inbox quick filter: conversations whose pending review names the signed-in employee as reviewer.
  ///
  /// In en, this message translates to:
  /// **'Need review'**
  String get needsReviewFilter;

  /// Spoken label of the number on the Need review tab: how many conversations a colleague asked this employee to review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{A conversation is waiting for your review} other{{count} conversations are waiting for your review}}'**
  String reviewsWaitingForYou(int count);

  /// Inbox quick filter: resolved conversations.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get resolvedFilter;

  /// Need review tab, empty: no conversation names the employee as reviewer.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get noReviewsWaitingTitle;

  /// Need review tab, empty: what will appear here.
  ///
  /// In en, this message translates to:
  /// **'Conversations colleagues ask you to review will appear here.'**
  String get noReviewsWaitingMessage;

  /// Launch: no network interface is up.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get startupOfflineTitle;

  /// Launch, offline: what to do.
  ///
  /// In en, this message translates to:
  /// **'Make sure Wi-Fi or mobile data is on, then try again.'**
  String get startupOfflineMessage;

  /// Launch: a network is up but the server could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get startupUnreachableTitle;

  /// Launch, unreachable: what may be wrong.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected to a network, but the server can\'t be reached. The network may not have internet access, or the server may be temporarily unavailable.'**
  String get startupUnreachableMessage;

  /// Launch: the server answered with an error (5xx).
  ///
  /// In en, this message translates to:
  /// **'The server isn\'t responding'**
  String get startupServerErrorTitle;

  /// Launch, server error: what to do.
  ///
  /// In en, this message translates to:
  /// **'The problem is on our side, not your connection. Please try again in a moment.'**
  String get startupServerErrorMessage;

  /// Launch retry button.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get startupRetryButton;

  /// Launch retry button while the retry runs.
  ///
  /// In en, this message translates to:
  /// **'Trying again…'**
  String get startupRetryingButton;

  /// A requested retry found no network again.
  ///
  /// In en, this message translates to:
  /// **'Still no connection. Check Wi-Fi or mobile data.'**
  String get startupStillOffline;

  /// A requested retry could not reach the server again.
  ///
  /// In en, this message translates to:
  /// **'Still can\'t reach the server.'**
  String get startupStillUnreachable;

  /// A requested retry got a server error again.
  ///
  /// In en, this message translates to:
  /// **'The server still isn\'t responding.'**
  String get startupStillServerError;

  /// Launch, offline: an automatic retry follows the network coming back.
  ///
  /// In en, this message translates to:
  /// **'We\'ll try again automatically when you\'re back online.'**
  String get startupAutoRetryHint;

  /// Launch: the stored session was kept.
  ///
  /// In en, this message translates to:
  /// **'You\'re still signed in.'**
  String get startupSessionKeptHint;

  /// Saved replies settings: the categories panel title.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get savedReplyCategoriesTitle;

  /// Categories panel: how the order is set and what it does.
  ///
  /// In en, this message translates to:
  /// **'Drag or use the arrows to set the order replies are grouped in.'**
  String get savedReplyCategoriesHint;

  /// Categories panel: there are none.
  ///
  /// In en, this message translates to:
  /// **'No categories yet. Add one below.'**
  String get savedReplyCategoriesEmpty;

  /// Categories panel: the list failed to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the categories.'**
  String get savedReplyCategoriesLoadFailed;

  /// Categories panel: the add field hint.
  ///
  /// In en, this message translates to:
  /// **'New category name'**
  String get savedReplyCategoryNameHint;

  /// Rename dialog: the field label.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get savedReplyCategoryNameLabel;

  /// Categories panel: add button.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get savedReplyCategoryAddAction;

  /// Validation: empty name.
  ///
  /// In en, this message translates to:
  /// **'Enter a category name.'**
  String get savedReplyCategoryNameRequired;

  /// Validation: the name is taken.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists.'**
  String get savedReplyCategoryDuplicate;

  /// After the server created a category.
  ///
  /// In en, this message translates to:
  /// **'Category added'**
  String get savedReplyCategoryAdded;

  /// After the server renamed a category.
  ///
  /// In en, this message translates to:
  /// **'Category renamed'**
  String get savedReplyCategoryRenamed;

  /// After the server deleted a category.
  ///
  /// In en, this message translates to:
  /// **'Category deleted. Its replies are now uncategorized.'**
  String get savedReplyCategoryDeleted;

  /// A reorder failed; the order shown is the server's.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the new order.'**
  String get savedReplyCategoryOrderFailed;

  /// A category change failed for a network or server reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change. Please try again.'**
  String get savedReplyCategoryRequestFailed;

  /// The server refused a category change (403).
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to manage categories.'**
  String get savedReplyCategoryNoPermission;

  /// Rename dialog title.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get savedReplyCategoryRenameTitle;

  /// Category row: rename button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get savedReplyCategoryRenameAction;

  /// Category row: delete button tooltip and confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get savedReplyCategoryDeleteAction;

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String savedReplyCategoryDeleteTitle(String name);

  /// Delete confirmation: what happens to its replies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its 1 saved reply will move to Uncategorized.} other{Its {count} saved replies will move to Uncategorized.}} The replies themselves are not deleted.'**
  String savedReplyCategoryDeleteWithReplies(int count);

  /// Delete confirmation for an empty category.
  ///
  /// In en, this message translates to:
  /// **'This category has no saved replies.'**
  String get savedReplyCategoryDeleteEmpty;

  /// Category row: how many replies it holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No replies} =1{1 reply} other{{count} replies}}'**
  String savedReplyCategoryReplyCount(int count);

  /// Category row: move up.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get savedReplyCategoryMoveUp;

  /// Category row: move down.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get savedReplyCategoryMoveDown;

  /// Category row: drag handle label.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get savedReplyCategoryDragHint;

  /// Reply form: the category choice for none.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get savedReplyNoCategoryOption;

  /// Saved replies list: a category with none of your replies.
  ///
  /// In en, this message translates to:
  /// **'No saved replies in this category yet.'**
  String get savedReplySectionEmpty;

  /// Composer: a saved reply with a file, on a channel that takes no files from agents.
  ///
  /// In en, this message translates to:
  /// **'The text was added, but this channel doesn\'t accept files, so the saved reply\'s file wasn\'t attached.'**
  String get savedReplyMediaNotSupportedOnChannel;

  /// Saved reply form: a picked file could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that file. Try another one.'**
  String get savedReplyFilePickFailed;

  /// Saved reply form: attachment section label.
  ///
  /// In en, this message translates to:
  /// **'Attachment (optional)'**
  String get savedReplyAttachmentLabel;

  /// Saved reply form: pick an image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get savedReplyAttachImage;

  /// Saved reply form: pick a video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get savedReplyAttachVideo;

  /// Saved reply form: pick an audio file.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get savedReplyAttachAudio;

  /// Saved reply form: pick any file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get savedReplyAttachFile;

  /// Saved reply form: record a voice message.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get savedReplyRecordVoice;

  /// Saved reply form: what can be attached.
  ///
  /// In en, this message translates to:
  /// **'One file per reply: an image, video, audio, document or voice message.'**
  String get savedReplyAttachmentHint;

  /// Saved reply form: one file per reply.
  ///
  /// In en, this message translates to:
  /// **'Choosing another file replaces this one.'**
  String get savedReplyAttachmentReplaceHint;

  /// A recorded voice message attached to a saved reply.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get savedReplyVoiceMessageLabel;

  /// Why the file upload failed: network or server.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get savedReplyFileUploadFailedReason;

  /// Saved reply form: the text saved, the file did not.
  ///
  /// In en, this message translates to:
  /// **'The reply\'s text was saved, but its file wasn\'t. {reason} Tap Save to try the file again.'**
  String savedReplyFileNotSaved(String reason);

  /// Saved reply form: the file upload was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Upload cancelled. The reply\'s text was saved; tap Save to upload the file again.'**
  String get savedReplyUploadCancelled;

  /// No description provided for @tabAiKnowledge.
  ///
  /// In en, this message translates to:
  /// **'AI & Knowledge'**
  String get tabAiKnowledge;

  /// No description provided for @aiNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'AI knowledge isn\'t available'**
  String get aiNotAvailableTitle;

  /// No description provided for @aiNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Your organization isn\'t in the AI knowledge pilot, or you no longer have access to it.'**
  String get aiNotAvailableMessage;

  /// No description provided for @aiKnowledgeBasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Knowledge bases'**
  String get aiKnowledgeBasesTitle;

  /// No description provided for @aiKnowledgeBasesHint.
  ///
  /// In en, this message translates to:
  /// **'A named collection of what the AI is allowed to answer from.'**
  String get aiKnowledgeBasesHint;

  /// No description provided for @aiNewKnowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'New knowledge base'**
  String get aiNewKnowledgeBase;

  /// No description provided for @aiEditKnowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'Edit knowledge base'**
  String get aiEditKnowledgeBase;

  /// No description provided for @aiKnowledgeBaseName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get aiKnowledgeBaseName;

  /// No description provided for @aiKnowledgeBaseNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Store policies'**
  String get aiKnowledgeBaseNamePlaceholder;

  /// No description provided for @aiKnowledgeBaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get aiKnowledgeBaseDescription;

  /// No description provided for @aiKnowledgeBaseDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What this collection covers'**
  String get aiKnowledgeBaseDescriptionPlaceholder;

  /// No description provided for @aiKnowledgeBaseNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get aiKnowledgeBaseNameRequired;

  /// No description provided for @aiCreateKnowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get aiCreateKnowledgeBase;

  /// No description provided for @aiNoKnowledgeBases.
  ///
  /// In en, this message translates to:
  /// **'No knowledge base yet. Create one to start adding knowledge.'**
  String get aiNoKnowledgeBases;

  /// No description provided for @aiKnowledgeBaseReadyCount.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} ready'**
  String aiKnowledgeBaseReadyCount(int ready, int total);

  /// No description provided for @aiActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get aiActivate;

  /// No description provided for @aiDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get aiDeactivate;

  /// No description provided for @aiInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get aiInactive;

  /// No description provided for @aiDeleteKnowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'Delete knowledge base'**
  String get aiDeleteKnowledgeBase;

  /// No description provided for @aiDeleteKnowledgeBaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" and everything in it? This cannot be undone.'**
  String aiDeleteKnowledgeBaseConfirm(String name);

  /// No description provided for @aiKnowledgeBaseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base deleted.'**
  String get aiKnowledgeBaseDeleted;

  /// No description provided for @aiKnowledgeBaseSaved.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base saved.'**
  String get aiKnowledgeBaseSaved;

  /// No description provided for @aiSourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get aiSourcesTitle;

  /// No description provided for @aiSourcesHint.
  ///
  /// In en, this message translates to:
  /// **'What an answer may be grounded in. Nothing else is used.'**
  String get aiSourcesHint;

  /// No description provided for @aiAddQa.
  ///
  /// In en, this message translates to:
  /// **'Add question & answer'**
  String get aiAddQa;

  /// No description provided for @aiAddText.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get aiAddText;

  /// No description provided for @aiEditQa.
  ///
  /// In en, this message translates to:
  /// **'Edit question & answer'**
  String get aiEditQa;

  /// No description provided for @aiEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get aiEditText;

  /// No description provided for @aiQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get aiQuestion;

  /// No description provided for @aiQuestionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What is the return period?'**
  String get aiQuestionPlaceholder;

  /// No description provided for @aiAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get aiAnswer;

  /// No description provided for @aiAnswerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Returns are accepted within 14 days with a receipt.'**
  String get aiAnswerPlaceholder;

  /// No description provided for @aiAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Your words are used as written. The AI never rewrites them.'**
  String get aiAnswerHint;

  /// No description provided for @aiSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get aiSourceTitle;

  /// No description provided for @aiSourceTitleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get aiSourceTitleOptional;

  /// No description provided for @aiSourceTitlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Shipping policy'**
  String get aiSourceTitlePlaceholder;

  /// No description provided for @aiContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get aiContent;

  /// No description provided for @aiContentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Cairo delivery takes 1–2 business days…'**
  String get aiContentPlaceholder;

  /// No description provided for @aiQuestionRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the question.'**
  String get aiQuestionRequired;

  /// No description provided for @aiAnswerRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the answer.'**
  String get aiAnswerRequired;

  /// No description provided for @aiTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get aiTitleRequired;

  /// No description provided for @aiContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the content.'**
  String get aiContentRequired;

  /// No description provided for @aiSourceSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. It will be used once indexing finishes.'**
  String get aiSourceSaved;

  /// No description provided for @aiReindex.
  ///
  /// In en, this message translates to:
  /// **'Re-index'**
  String get aiReindex;

  /// No description provided for @aiReindexQueued.
  ///
  /// In en, this message translates to:
  /// **'Re-indexing started.'**
  String get aiReindexQueued;

  /// No description provided for @aiDeleteSource.
  ///
  /// In en, this message translates to:
  /// **'Delete knowledge'**
  String get aiDeleteSource;

  /// No description provided for @aiDeleteSourceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? It will stop being used immediately.'**
  String aiDeleteSourceConfirm(String title);

  /// No description provided for @aiSourceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Knowledge deleted.'**
  String get aiSourceDeleted;

  /// No description provided for @aiNoSources.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Add a question and answer, or a block of text.'**
  String get aiNoSources;

  /// No description provided for @aiTypeQa.
  ///
  /// In en, this message translates to:
  /// **'Q&A'**
  String get aiTypeQa;

  /// No description provided for @aiTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get aiTypeText;

  /// No description provided for @aiChunkCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 part} other{{count} parts}}'**
  String aiChunkCount(int count);

  /// No description provided for @aiIndexedAt.
  ///
  /// In en, this message translates to:
  /// **'Indexed {date}'**
  String aiIndexedAt(String date);

  /// No description provided for @aiStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get aiStatusPending;

  /// No description provided for @aiStatusIndexing.
  ///
  /// In en, this message translates to:
  /// **'Indexing…'**
  String get aiStatusIndexing;

  /// No description provided for @aiStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get aiStatusReady;

  /// No description provided for @aiStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get aiStatusFailed;

  /// No description provided for @aiStatusFailedHint.
  ///
  /// In en, this message translates to:
  /// **'This knowledge is not being used. Re-index to try again.'**
  String get aiStatusFailedHint;

  /// No description provided for @aiPlaygroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Test your knowledge base'**
  String get aiPlaygroundTitle;

  /// No description provided for @aiPlaygroundHint.
  ///
  /// In en, this message translates to:
  /// **'Ask what a customer might ask. The answer comes only from the selected knowledge base.'**
  String get aiPlaygroundHint;

  /// No description provided for @aiAskPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What is the return period?'**
  String get aiAskPlaceholder;

  /// No description provided for @aiAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get aiAsk;

  /// No description provided for @aiAsking.
  ///
  /// In en, this message translates to:
  /// **'Asking…'**
  String get aiAsking;

  /// No description provided for @aiQuestionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a question first.'**
  String get aiQuestionEmpty;

  /// No description provided for @aiQuestionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the question under {max} characters.'**
  String aiQuestionTooLong(int max);

  /// No description provided for @aiNoKnowledgeBaseToAsk.
  ///
  /// In en, this message translates to:
  /// **'Create a knowledge base before testing it.'**
  String get aiNoKnowledgeBaseToAsk;

  /// No description provided for @aiAnswerHeading.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get aiAnswerHeading;

  /// No description provided for @aiSourcesUsed.
  ///
  /// In en, this message translates to:
  /// **'Sources used'**
  String get aiSourcesUsed;

  /// No description provided for @aiNoCitations.
  ///
  /// In en, this message translates to:
  /// **'No sources'**
  String get aiNoCitations;

  /// No description provided for @aiNotInKb.
  ///
  /// In en, this message translates to:
  /// **'Not in the knowledge base'**
  String get aiNotInKb;

  /// No description provided for @aiNotInKbHint.
  ///
  /// In en, this message translates to:
  /// **'The knowledge base does not support an answer to this. That is the correct result — add the knowledge if a customer would ask it.'**
  String get aiNotInKbHint;

  /// No description provided for @aiAnswerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get an answer'**
  String get aiAnswerFailed;

  /// No description provided for @aiAnswerFailedHint.
  ///
  /// In en, this message translates to:
  /// **'The AI provider could not answer this time. Try again in a moment.'**
  String get aiAnswerFailedHint;

  /// No description provided for @aiUnknownAnswerStatus.
  ///
  /// In en, this message translates to:
  /// **'The server returned a result this app doesn\'t recognize ({status}).'**
  String aiUnknownAnswerStatus(String status);

  /// No description provided for @aiConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Conflicting information in the knowledge base'**
  String get aiConflictTitle;

  /// No description provided for @aiConflictHint.
  ///
  /// In en, this message translates to:
  /// **'Two or more sources would answer this differently. Correct one of them.'**
  String get aiConflictHint;

  /// No description provided for @aiConflictSources.
  ///
  /// In en, this message translates to:
  /// **'Sources that disagree'**
  String get aiConflictSources;

  /// No description provided for @aiRetrieved.
  ///
  /// In en, this message translates to:
  /// **'What was found ({count})'**
  String aiRetrieved(int count);

  /// No description provided for @aiRetrievedHint.
  ///
  /// In en, this message translates to:
  /// **'Every candidate considered, with how closely it matched.'**
  String get aiRetrievedHint;

  /// No description provided for @aiScore.
  ///
  /// In en, this message translates to:
  /// **'Match {score}'**
  String aiScore(String score);

  /// No description provided for @aiStats.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms · {tokens} tokens · {model}'**
  String aiStats(int ms, int tokens, String model);

  /// No description provided for @aiRetrievalStats.
  ///
  /// In en, this message translates to:
  /// **'Retrieval {ms} ms'**
  String aiRetrievalStats(int ms);

  /// No description provided for @aiErrorThrottled.
  ///
  /// In en, this message translates to:
  /// **'You\'ve asked 30 questions in the last minute, the limit. Wait a moment and try again.'**
  String get aiErrorThrottled;

  /// No description provided for @aiErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to manage AI knowledge.'**
  String get aiErrorForbidden;

  /// No description provided for @aiErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This knowledge base no longer exists, or AI isn\'t enabled for your organization.'**
  String get aiErrorNotFound;

  /// No description provided for @aiConflictsTitle.
  ///
  /// In en, this message translates to:
  /// **'Knowledge conflicts'**
  String get aiConflictsTitle;

  /// No description provided for @aiConflictsBlurb.
  ///
  /// In en, this message translates to:
  /// **'These answer the same question differently. Automatic replies are blocked until one of each pair is corrected or switched off.'**
  String get aiConflictsBlurb;

  /// No description provided for @aiAssistTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Agent Assist'**
  String get aiAssistTitle;

  /// No description provided for @aiAssistHint.
  ///
  /// In en, this message translates to:
  /// **'Lets an agent ask the AI for a draft reply. The agent always decides whether to send it.'**
  String get aiAssistHint;

  /// No description provided for @aiAssistUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not available for this channel yet'**
  String get aiAssistUnsupported;

  /// No description provided for @aiAssistNoConnections.
  ///
  /// In en, this message translates to:
  /// **'No channels connected.'**
  String get aiAssistNoConnections;

  /// No description provided for @aiAssistModeLabel.
  ///
  /// In en, this message translates to:
  /// **'AI mode for {channel}'**
  String aiAssistModeLabel(String channel);

  /// No description provided for @aiModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get aiModeOff;

  /// No description provided for @aiModeSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get aiModeSuggest;

  /// No description provided for @aiModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get aiModeAuto;

  /// No description provided for @aiModeAutoWarning.
  ///
  /// In en, this message translates to:
  /// **'Customers will receive replies written by the AI. Read the readiness checks before turning this on.'**
  String get aiModeAutoWarning;

  /// No description provided for @aiModeSaved.
  ///
  /// In en, this message translates to:
  /// **'AI mode updated.'**
  String get aiModeSaved;

  /// No description provided for @aiBlockedBy.
  ///
  /// In en, this message translates to:
  /// **'Blocked by'**
  String get aiBlockedBy;

  /// No description provided for @aiAutoBlockedBy.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies blocked by'**
  String get aiAutoBlockedBy;

  /// No description provided for @aiWorthKnowing.
  ///
  /// In en, this message translates to:
  /// **'Worth knowing'**
  String get aiWorthKnowing;

  /// No description provided for @aiWhatIsIndexed.
  ///
  /// In en, this message translates to:
  /// **'{ready} source(s) indexed, {chunks} searchable extract(s)'**
  String aiWhatIsIndexed(int ready, int chunks);

  /// No description provided for @aiReasonNoKnowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'No knowledge base has been created'**
  String get aiReasonNoKnowledgeBase;

  /// No description provided for @aiReasonNoReadyChunks.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been indexed yet'**
  String get aiReasonNoReadyChunks;

  /// No description provided for @aiReasonIndexingIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Some sources are still being indexed'**
  String get aiReasonIndexingIncomplete;

  /// No description provided for @aiReasonIndexingFailed.
  ///
  /// In en, this message translates to:
  /// **'Some sources failed to index'**
  String get aiReasonIndexingFailed;

  /// No description provided for @aiReasonNoProvider.
  ///
  /// In en, this message translates to:
  /// **'No AI provider is configured'**
  String get aiReasonNoProvider;

  /// No description provided for @aiReasonNoHandoffRoute.
  ///
  /// In en, this message translates to:
  /// **'Nobody is available to receive a handed-off conversation'**
  String get aiReasonNoHandoffRoute;

  /// No description provided for @aiReasonUnsupportedChannel.
  ///
  /// In en, this message translates to:
  /// **'This channel is not available for AI in this release'**
  String get aiReasonUnsupportedChannel;

  /// No description provided for @aiReasonConnectionInactive.
  ///
  /// In en, this message translates to:
  /// **'This channel is disconnected or archived'**
  String get aiReasonConnectionInactive;

  /// No description provided for @aiReasonConnectionUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'The platform has reported a problem with this channel'**
  String get aiReasonConnectionUnhealthy;

  /// No description provided for @aiReasonKbConflicts.
  ///
  /// In en, this message translates to:
  /// **'Two active sources answer the same question differently'**
  String get aiReasonKbConflicts;

  /// No description provided for @aiReasonOrganizationNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'AI is not enabled for this organization'**
  String get aiReasonOrganizationNotEnabled;

  /// No description provided for @aiReasonOrganizationAiDisabled.
  ///
  /// In en, this message translates to:
  /// **'AI is switched off for this organization'**
  String get aiReasonOrganizationAiDisabled;

  /// No description provided for @aiReasonOrganizationAutoDisabled.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies are switched off for this organization'**
  String get aiReasonOrganizationAutoDisabled;

  /// No description provided for @aiUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get aiUsageTitle;

  /// No description provided for @aiUsageRequests.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get aiUsageRequests;

  /// No description provided for @aiUsageAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get aiUsageAnswered;

  /// No description provided for @aiUsageNotInKb.
  ///
  /// In en, this message translates to:
  /// **'Not in KB'**
  String get aiUsageNotInKb;

  /// No description provided for @aiUsageTokens.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get aiUsageTokens;

  /// Inbox search result: before a matched message this side sent.
  ///
  /// In en, this message translates to:
  /// **'You: '**
  String get searchMatchYouPrefix;

  /// No description provided for @aiActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'AI activity'**
  String get aiActivityTitle;

  /// No description provided for @aiPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'AI policy'**
  String get aiPolicyTitle;

  /// No description provided for @aiPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organization switches, daily budgets and rollout'**
  String get aiPolicySubtitle;

  /// No description provided for @aiWindowHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last hour} other{Last {count} hours}}'**
  String aiWindowHours(int count);

  /// No description provided for @aiActivityQuiet.
  ///
  /// In en, this message translates to:
  /// **'No AI activity in this window.'**
  String get aiActivityQuiet;

  /// No description provided for @aiSectionVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume and outcome'**
  String get aiSectionVolume;

  /// No description provided for @aiSectionRates.
  ///
  /// In en, this message translates to:
  /// **'Rates'**
  String get aiSectionRates;

  /// No description provided for @aiSectionReasons.
  ///
  /// In en, this message translates to:
  /// **'Why it declined or handed off'**
  String get aiSectionReasons;

  /// No description provided for @aiSectionSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get aiSectionSuggestions;

  /// No description provided for @aiSectionPerformance.
  ///
  /// In en, this message translates to:
  /// **'Cost and performance'**
  String get aiSectionPerformance;

  /// No description provided for @aiSectionOperations.
  ///
  /// In en, this message translates to:
  /// **'Operational events'**
  String get aiSectionOperations;

  /// No description provided for @aiSectionConnections.
  ///
  /// In en, this message translates to:
  /// **'Channels by mode'**
  String get aiSectionConnections;

  /// No description provided for @aiMetricOpportunities.
  ///
  /// In en, this message translates to:
  /// **'Messages considered'**
  String get aiMetricOpportunities;

  /// No description provided for @aiMetricSent.
  ///
  /// In en, this message translates to:
  /// **'Replied automatically'**
  String get aiMetricSent;

  /// No description provided for @aiMetricHandedOff.
  ///
  /// In en, this message translates to:
  /// **'Handed to a person'**
  String get aiMetricHandedOff;

  /// No description provided for @aiMetricRefused.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get aiMetricRefused;

  /// No description provided for @aiMetricDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates suppressed'**
  String get aiMetricDuplicates;

  /// No description provided for @aiMetricCoalesced.
  ///
  /// In en, this message translates to:
  /// **'Messages answered together'**
  String get aiMetricCoalesced;

  /// No description provided for @aiMetricHandoffRate.
  ///
  /// In en, this message translates to:
  /// **'Handoff rate'**
  String get aiMetricHandoffRate;

  /// No description provided for @aiMetricSendRate.
  ///
  /// In en, this message translates to:
  /// **'Automatic reply rate'**
  String get aiMetricSendRate;

  /// No description provided for @aiMetricVerbatimRate.
  ///
  /// In en, this message translates to:
  /// **'Sent without edits'**
  String get aiMetricVerbatimRate;

  /// No description provided for @aiMetricVerbatimHint.
  ///
  /// In en, this message translates to:
  /// **'{unchanged} of {total} drafts'**
  String aiMetricVerbatimHint(int unchanged, int total);

  /// No description provided for @aiMetricSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get aiMetricSuggestions;

  /// No description provided for @aiMetricSuggestionsUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get aiMetricSuggestionsUsed;

  /// No description provided for @aiMetricSuggestionsDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Discarded'**
  String get aiMetricSuggestionsDiscarded;

  /// No description provided for @aiMetricSuggestionsRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Regenerated'**
  String get aiMetricSuggestionsRegenerated;

  /// No description provided for @aiMetricSentUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Sent unchanged'**
  String get aiMetricSentUnchanged;

  /// No description provided for @aiMetricSentEdited.
  ///
  /// In en, this message translates to:
  /// **'Sent edited'**
  String get aiMetricSentEdited;

  /// No description provided for @aiMetricTokens.
  ///
  /// In en, this message translates to:
  /// **'Tokens used'**
  String get aiMetricTokens;

  /// No description provided for @aiMetricRequests.
  ///
  /// In en, this message translates to:
  /// **'Provider requests'**
  String get aiMetricRequests;

  /// No description provided for @aiMetricAverageDuration.
  ///
  /// In en, this message translates to:
  /// **'Average response time'**
  String get aiMetricAverageDuration;

  /// No description provided for @aiMetricAverageRetrieval.
  ///
  /// In en, this message translates to:
  /// **'Average retrieval time'**
  String get aiMetricAverageRetrieval;

  /// No description provided for @aiMetricSlowestDuration.
  ///
  /// In en, this message translates to:
  /// **'Slowest response'**
  String get aiMetricSlowestDuration;

  /// No description provided for @aiMetricHumanTakeovers.
  ///
  /// In en, this message translates to:
  /// **'Human takeovers'**
  String get aiMetricHumanTakeovers;

  /// No description provided for @aiMetricDeliveryFailures.
  ///
  /// In en, this message translates to:
  /// **'Delivery failures'**
  String get aiMetricDeliveryFailures;

  /// No description provided for @aiMetricConversationsPaused.
  ///
  /// In en, this message translates to:
  /// **'Conversations paused'**
  String get aiMetricConversationsPaused;

  /// No description provided for @aiDeclineNotInKb.
  ///
  /// In en, this message translates to:
  /// **'Not in the knowledge base'**
  String get aiDeclineNotInKb;

  /// No description provided for @aiDeclineConflicts.
  ///
  /// In en, this message translates to:
  /// **'Sources disagree'**
  String get aiDeclineConflicts;

  /// No description provided for @aiDeclineRestrictedTopics.
  ///
  /// In en, this message translates to:
  /// **'Restricted topic'**
  String get aiDeclineRestrictedTopics;

  /// No description provided for @aiDeclineGroundingTooLow.
  ///
  /// In en, this message translates to:
  /// **'Evidence too weak'**
  String get aiDeclineGroundingTooLow;

  /// No description provided for @aiDeclineUngroundedNumbers.
  ///
  /// In en, this message translates to:
  /// **'Unsupported figure'**
  String get aiDeclineUngroundedNumbers;

  /// No description provided for @aiDeclineCustomerRequestedHuman.
  ///
  /// In en, this message translates to:
  /// **'Customer asked for a person'**
  String get aiDeclineCustomerRequestedHuman;

  /// No description provided for @aiDeclineOutsideServiceWindow.
  ///
  /// In en, this message translates to:
  /// **'Reply window closed'**
  String get aiDeclineOutsideServiceWindow;

  /// No description provided for @aiDeclineAttachmentRequired.
  ///
  /// In en, this message translates to:
  /// **'A file needs reviewing'**
  String get aiDeclineAttachmentRequired;

  /// No description provided for @aiDeclineMaxAutoTurns.
  ///
  /// In en, this message translates to:
  /// **'Automatic reply limit reached'**
  String get aiDeclineMaxAutoTurns;

  /// No description provided for @aiDeclineBudgetExhausted.
  ///
  /// In en, this message translates to:
  /// **'Usage limit reached'**
  String get aiDeclineBudgetExhausted;

  /// No description provided for @aiDeclineProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI provider unavailable'**
  String get aiDeclineProviderUnavailable;

  /// No description provided for @aiDeclineSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Sending failed'**
  String get aiDeclineSendFailed;

  /// No description provided for @aiNoDeclines.
  ///
  /// In en, this message translates to:
  /// **'Nothing declined or handed off in this window.'**
  String get aiNoDeclines;

  /// No description provided for @aiUsageInputTokens.
  ///
  /// In en, this message translates to:
  /// **'Input tokens'**
  String get aiUsageInputTokens;

  /// No description provided for @aiUsageOutputTokens.
  ///
  /// In en, this message translates to:
  /// **'Output tokens'**
  String get aiUsageOutputTokens;

  /// No description provided for @aiUsageErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get aiUsageErrors;

  /// No description provided for @aiUsageByModel.
  ///
  /// In en, this message translates to:
  /// **'Requests by model'**
  String get aiUsageByModel;

  /// No description provided for @aiUsageNoModels.
  ///
  /// In en, this message translates to:
  /// **'No model was used in this period.'**
  String get aiUsageNoModels;

  /// No description provided for @aiPolicyOrganizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get aiPolicyOrganizationTitle;

  /// No description provided for @aiPolicyAiEnabled.
  ///
  /// In en, this message translates to:
  /// **'AI enabled'**
  String get aiPolicyAiEnabled;

  /// No description provided for @aiPolicyAiEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Turning this off stops every AI feature for this organization immediately.'**
  String get aiPolicyAiEnabledHint;

  /// No description provided for @aiPolicyAutoSendEnabled.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies enabled'**
  String get aiPolicyAutoSendEnabled;

  /// No description provided for @aiPolicyAutoSendEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Turning this off stops automatic replies but keeps AI suggestions working — the switch to use during an incident.'**
  String get aiPolicyAutoSendEnabledHint;

  /// No description provided for @aiPolicyDailyRequestLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily request limit'**
  String get aiPolicyDailyRequestLimit;

  /// No description provided for @aiPolicyDailyTokenLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily token limit'**
  String get aiPolicyDailyTokenLimit;

  /// No description provided for @aiPolicyLimitHint.
  ///
  /// In en, this message translates to:
  /// **'0 to {max}. 0 switches the feature off.'**
  String aiPolicyLimitHint(int max);

  /// No description provided for @aiPolicyLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 0 to {max}.'**
  String aiPolicyLimitInvalid(int max);

  /// No description provided for @aiPolicyRollout.
  ///
  /// In en, this message translates to:
  /// **'Rollout'**
  String get aiPolicyRollout;

  /// No description provided for @aiPolicyRolloutHint.
  ///
  /// In en, this message translates to:
  /// **'How closely this organization is being watched. It grants nothing — each channel still has to be switched on.'**
  String get aiPolicyRolloutHint;

  /// No description provided for @aiRolloutInternal.
  ///
  /// In en, this message translates to:
  /// **'Internal'**
  String get aiRolloutInternal;

  /// No description provided for @aiRolloutPilot.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get aiRolloutPilot;

  /// No description provided for @aiRolloutLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get aiRolloutLimited;

  /// No description provided for @aiRolloutGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get aiRolloutGeneral;

  /// No description provided for @aiPolicySaved.
  ///
  /// In en, this message translates to:
  /// **'AI policy saved.'**
  String get aiPolicySaved;

  /// No description provided for @aiUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get aiUnsavedTitle;

  /// No description provided for @aiUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes haven\'t been saved.'**
  String get aiUnsavedBody;

  /// No description provided for @aiUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get aiUnsavedDiscard;

  /// No description provided for @aiUnsavedKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get aiUnsavedKeepEditing;

  /// No description provided for @aiChannelDailyCap.
  ///
  /// In en, this message translates to:
  /// **'Most automatic replies per day'**
  String get aiChannelDailyCap;

  /// No description provided for @aiChannelDailyCapHint.
  ///
  /// In en, this message translates to:
  /// **'A ceiling for this channel, for cost and incidents. {min} to {max}.'**
  String aiChannelDailyCapHint(int min, int max);

  /// No description provided for @aiChannelNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from {min} to {max}.'**
  String aiChannelNumberInvalid(int min, int max);

  /// No description provided for @aiChannelResume.
  ///
  /// In en, this message translates to:
  /// **'When the AI is allowed back in'**
  String get aiChannelResume;

  /// No description provided for @aiResumeAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask about the latest unanswered message'**
  String get aiResumeAsk;

  /// No description provided for @aiResumeWait.
  ///
  /// In en, this message translates to:
  /// **'Wait for the customer\'s next message'**
  String get aiResumeWait;

  /// No description provided for @aiChannelGrounding.
  ///
  /// In en, this message translates to:
  /// **'Evidence needed for an automatic reply'**
  String get aiChannelGrounding;

  /// No description provided for @aiGroundingStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get aiGroundingStrict;

  /// No description provided for @aiGroundingStrictHint.
  ///
  /// In en, this message translates to:
  /// **'Answers only on a clear match: more handoffs, fewer wrong replies.'**
  String get aiGroundingStrictHint;

  /// No description provided for @aiGroundingBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get aiGroundingBalanced;

  /// No description provided for @aiGroundingBalancedHint.
  ///
  /// In en, this message translates to:
  /// **'The recommended default, and what the pilot runs on.'**
  String get aiGroundingBalancedHint;

  /// No description provided for @aiGroundingFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get aiGroundingFlexible;

  /// No description provided for @aiGroundingFlexibleHint.
  ///
  /// In en, this message translates to:
  /// **'Accepts weaker matches, as long as a knowledge source is cited.'**
  String get aiGroundingFlexibleHint;

  /// No description provided for @aiGroundingRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get aiGroundingRecommended;

  /// No description provided for @aiGroundingFloor.
  ///
  /// In en, this message translates to:
  /// **'Current threshold: {floor}. A reply with no supporting source is never sent.'**
  String aiGroundingFloor(String floor);

  /// No description provided for @aiChannelTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics that always go to a person'**
  String get aiChannelTopics;

  /// No description provided for @aiChannelLockedTopicsHint.
  ///
  /// In en, this message translates to:
  /// **'These are always on and can\'t be switched off. You can add your own below.'**
  String get aiChannelLockedTopicsHint;

  /// No description provided for @aiChannelAddTopic.
  ///
  /// In en, this message translates to:
  /// **'Add topic'**
  String get aiChannelAddTopic;

  /// No description provided for @aiChannelTopicPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. warranty'**
  String get aiChannelTopicPlaceholder;

  /// No description provided for @aiChannelRemoveTopic.
  ///
  /// In en, this message translates to:
  /// **'Remove {topic}'**
  String aiChannelRemoveTopic(String topic);

  /// No description provided for @aiChannelTopicTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep a topic under {max} characters.'**
  String aiChannelTopicTooLong(int max);

  /// No description provided for @aiChannelTopicDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That topic is already listed.'**
  String get aiChannelTopicDuplicate;

  /// No description provided for @aiChannelTooManyTopics.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} topics.'**
  String aiChannelTooManyTopics(int max);

  /// No description provided for @aiChannelHandoffRules.
  ///
  /// In en, this message translates to:
  /// **'What hands a conversation to a person'**
  String get aiChannelHandoffRules;

  /// No description provided for @aiHandoffAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get aiHandoffAlwaysOn;

  /// No description provided for @aiChannelSaved.
  ///
  /// In en, this message translates to:
  /// **'Channel settings saved.'**
  String get aiChannelSaved;

  /// No description provided for @aiGroundingShowFloor.
  ///
  /// In en, this message translates to:
  /// **'Show the threshold'**
  String get aiGroundingShowFloor;

  /// No description provided for @aiTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get aiTabOverview;

  /// No description provided for @aiTabKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Base'**
  String get aiTabKnowledge;

  /// No description provided for @aiTabAgent.
  ///
  /// In en, this message translates to:
  /// **'AI Agent & Automatic Replies'**
  String get aiTabAgent;

  /// No description provided for @aiTabPlayground.
  ///
  /// In en, this message translates to:
  /// **'AI Playground'**
  String get aiTabPlayground;

  /// No description provided for @aiTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity & Usage'**
  String get aiTabActivity;

  /// No description provided for @aiOverviewHint.
  ///
  /// In en, this message translates to:
  /// **'What the AI is set to do, what it can answer from, and what it did. Every number here opens the page that changes it.'**
  String get aiOverviewHint;

  /// No description provided for @aiKnowledgeTabHint.
  ///
  /// In en, this message translates to:
  /// **'What the AI is allowed to answer from. Nothing outside this is used.'**
  String get aiKnowledgeTabHint;

  /// No description provided for @aiAgentTabHint.
  ///
  /// In en, this message translates to:
  /// **'Which channels may draft a reply, which may send one unattended, and what they do when there is no answer.'**
  String get aiAgentTabHint;

  /// No description provided for @aiPlaygroundTabHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question the way a customer would and see exactly what the AI would say, and why.'**
  String get aiPlaygroundTabHint;

  /// No description provided for @aiActivityTabHint.
  ///
  /// In en, this message translates to:
  /// **'What the AI did, why it declined, and what it cost. Counts and rates only — no message text is kept here.'**
  String get aiActivityTabHint;

  /// No description provided for @aiStatusHeading.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get aiStatusHeading;

  /// No description provided for @aiStatusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get aiStatusOn;

  /// No description provided for @aiStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get aiStatusOff;

  /// No description provided for @aiStatusOffHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing drafts and nothing sends while this is off.'**
  String get aiStatusOffHint;

  /// No description provided for @aiDefaultPolicy.
  ///
  /// In en, this message translates to:
  /// **'Default automatic reply'**
  String get aiDefaultPolicy;

  /// No description provided for @aiDefaultPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'What a channel does unless it says otherwise.'**
  String get aiDefaultPolicyHint;

  /// No description provided for @aiChannelsHeading.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get aiChannelsHeading;

  /// No description provided for @aiChannelsAuto.
  ///
  /// In en, this message translates to:
  /// **'Replying automatically'**
  String get aiChannelsAuto;

  /// No description provided for @aiChannelsSuggest.
  ///
  /// In en, this message translates to:
  /// **'Drafting for an agent'**
  String get aiChannelsSuggest;

  /// No description provided for @aiChannelsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get aiChannelsOff;

  /// No description provided for @aiKnowledgeHeading.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get aiKnowledgeHeading;

  /// No description provided for @aiKnowledgeReady.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} sources ready'**
  String aiKnowledgeReady(int ready, int total);

  /// No description provided for @aiKnowledgeChunks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 indexed extract} other{{count} indexed extracts}}'**
  String aiKnowledgeChunks(int count);

  /// No description provided for @aiKnowledgeBasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 knowledge base} other{{count} knowledge bases}}'**
  String aiKnowledgeBasesCount(int count);

  /// No description provided for @aiKnowledgeNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing added yet'**
  String get aiKnowledgeNone;

  /// No description provided for @aiBehaviourHeading.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get aiBehaviourHeading;

  /// No description provided for @aiSentAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Sent automatically'**
  String get aiSentAutomatically;

  /// No description provided for @aiKbAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered from knowledge'**
  String get aiKbAnswered;

  /// No description provided for @aiFallbacks.
  ///
  /// In en, this message translates to:
  /// **'Holding replies'**
  String get aiFallbacks;

  /// No description provided for @aiFallbackRateHint.
  ///
  /// In en, this message translates to:
  /// **'{rate} of what was sent answered nothing.'**
  String aiFallbackRateHint(String rate);

  /// No description provided for @aiQuiet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get aiQuiet;

  /// No description provided for @aiWarningsHeading.
  ///
  /// In en, this message translates to:
  /// **'Worth your attention'**
  String get aiWarningsHeading;

  /// No description provided for @aiNothingToReport.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention.'**
  String get aiNothingToReport;

  /// No description provided for @aiWarnAiOff.
  ///
  /// In en, this message translates to:
  /// **'AI is switched off for this organization, so nothing below runs.'**
  String get aiWarnAiOff;

  /// No description provided for @aiWarnNoBase.
  ///
  /// In en, this message translates to:
  /// **'There is no knowledge base, so every question is handed to a person.'**
  String get aiWarnNoBase;

  /// No description provided for @aiWarnNothingIndexed.
  ///
  /// In en, this message translates to:
  /// **'Nothing has finished indexing, so there is nothing to answer from.'**
  String get aiWarnNothingIndexed;

  /// No description provided for @aiWarnFailedSources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 source failed to index and is being used for nothing.} other{{count} sources failed to index and are being used for nothing.}}'**
  String aiWarnFailedSources(int count);

  /// No description provided for @aiWarnConflicts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pair of sources answers the same question differently.} other{{count} pairs of sources answer the same question differently.}}'**
  String aiWarnConflicts(int count);

  /// No description provided for @aiWarnAllOff.
  ///
  /// In en, this message translates to:
  /// **'No channel has AI switched on, so these numbers will stay at zero.'**
  String get aiWarnAllOff;

  /// No description provided for @aiWarnPolicyOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies are off by default, so no channel sends unattended.'**
  String get aiWarnPolicyOff;

  /// No description provided for @aiWarnHighFallbacks.
  ///
  /// In en, this message translates to:
  /// **'{rate} of automatic replies answered nothing. That is a knowledge gap, not a setting.'**
  String aiWarnHighFallbacks(String rate);

  /// No description provided for @aiWarnChannel.
  ///
  /// In en, this message translates to:
  /// **'{channel}: {reason}'**
  String aiWarnChannel(String channel, String reason);

  /// No description provided for @aiGoToKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Open Knowledge Base'**
  String get aiGoToKnowledge;

  /// No description provided for @aiGoToAgent.
  ///
  /// In en, this message translates to:
  /// **'Open AI Agent'**
  String get aiGoToAgent;

  /// No description provided for @aiGoToActivity.
  ///
  /// In en, this message translates to:
  /// **'Open Activity'**
  String get aiGoToActivity;

  /// No description provided for @aiOrganizationSettings.
  ///
  /// In en, this message translates to:
  /// **'Organization settings'**
  String get aiOrganizationSettings;

  /// No description provided for @aiAutoRepliesHeading.
  ///
  /// In en, this message translates to:
  /// **'Automatic AI replies'**
  String get aiAutoRepliesHeading;

  /// No description provided for @aiAutoRepliesDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'The default for every channel. A channel or a single conversation can override it.'**
  String get aiAutoRepliesDefaultHint;

  /// No description provided for @aiReplyPolicyOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get aiReplyPolicyOff;

  /// No description provided for @aiReplyPolicyKnowledgeOnly.
  ///
  /// In en, this message translates to:
  /// **'Knowledge only'**
  String get aiReplyPolicyKnowledgeOnly;

  /// No description provided for @aiReplyPolicyAlwaysReply.
  ///
  /// In en, this message translates to:
  /// **'Always reply'**
  String get aiReplyPolicyAlwaysReply;

  /// No description provided for @aiReplyPolicyOffHint.
  ///
  /// In en, this message translates to:
  /// **'The AI will not reply automatically. Agents can still use AI Suggest where it is available.'**
  String get aiReplyPolicyOffHint;

  /// No description provided for @aiReplyPolicyKnowledgeOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Reply automatically only when the knowledge base reliably supports the answer.'**
  String get aiReplyPolicyKnowledgeOnlyHint;

  /// No description provided for @aiReplyPolicyAlwaysReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Reply whenever automatic replying is allowed. If the knowledge base cannot answer, send a safe holding message and hand the conversation to the team.'**
  String get aiReplyPolicyAlwaysReplyHint;

  /// No description provided for @aiFallbackInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'When the knowledge base cannot answer'**
  String get aiFallbackInstructionsLabel;

  /// No description provided for @aiFallbackInstructionsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Apologise briefly and tell the customer the team will review their request.'**
  String get aiFallbackInstructionsPlaceholder;

  /// No description provided for @aiFallbackInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tone and follow-up wording only. The AI will not state a business fact here — no policy, price, period or amount — whatever these instructions ask for.'**
  String get aiFallbackInstructionsHint;

  /// No description provided for @aiFallbackHandsOffHint.
  ///
  /// In en, this message translates to:
  /// **'A holding message always hands the conversation to a person, so the follow-up it promises actually happens.'**
  String get aiFallbackHandsOffHint;

  /// No description provided for @aiConnectionPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies'**
  String get aiConnectionPolicyLabel;

  /// No description provided for @aiReplyPolicyUseDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get aiReplyPolicyUseDefault;

  /// No description provided for @aiReplyPolicyInheritedValue.
  ///
  /// In en, this message translates to:
  /// **'Using the organization default: {value}.'**
  String aiReplyPolicyInheritedValue(String value);

  /// No description provided for @aiReplyPolicyOverridden.
  ///
  /// In en, this message translates to:
  /// **'Overridden for this channel.'**
  String get aiReplyPolicyOverridden;

  /// No description provided for @aiReplyPolicyInactive.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies are inactive because this channel is in {mode} mode.'**
  String aiReplyPolicyInactive(String mode);

  /// No description provided for @aiCardReplies.
  ///
  /// In en, this message translates to:
  /// **'What it replies with'**
  String get aiCardReplies;

  /// No description provided for @aiCardAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Limits & safety'**
  String get aiCardAdvanced;

  /// No description provided for @aiCardAdvancedHint.
  ///
  /// In en, this message translates to:
  /// **'How much evidence an answer needs, restricted topics, and what hands a conversation to a person.'**
  String get aiCardAdvancedHint;

  /// No description provided for @aiCardEffective.
  ///
  /// In en, this message translates to:
  /// **'In effect: {value}'**
  String aiCardEffective(String value);

  /// No description provided for @aiReadyForAuto.
  ///
  /// In en, this message translates to:
  /// **'Ready for automatic replies'**
  String get aiReadyForAuto;

  /// No description provided for @aiReadyForSuggest.
  ///
  /// In en, this message translates to:
  /// **'Ready for suggestions'**
  String get aiReadyForSuggest;

  /// No description provided for @aiNotReady.
  ///
  /// In en, this message translates to:
  /// **'Not ready'**
  String get aiNotReady;

  /// No description provided for @aiHandoffTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get aiHandoffTurnOn;

  /// No description provided for @aiHandoffTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get aiHandoffTurnOff;

  /// No description provided for @aiGroundingNever.
  ///
  /// In en, this message translates to:
  /// **'No setting lets the AI state a business fact without a knowledge-base source behind it.'**
  String get aiGroundingNever;

  /// No description provided for @aiPlaygroundBase.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base'**
  String get aiPlaygroundBase;

  /// No description provided for @aiSectionReplies.
  ///
  /// In en, this message translates to:
  /// **'What it replied with'**
  String get aiSectionReplies;

  /// No description provided for @aiConversationalReplies.
  ///
  /// In en, this message translates to:
  /// **'Greetings & small talk'**
  String get aiConversationalReplies;

  /// No description provided for @aiConversationalRepliesHint.
  ///
  /// In en, this message translates to:
  /// **'No knowledge base, no provider call.'**
  String get aiConversationalRepliesHint;

  /// No description provided for @aiUsageWindow.
  ///
  /// In en, this message translates to:
  /// **'This organization, last {count} days.'**
  String aiUsageWindow(int count);

  /// No description provided for @aiUsageDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String aiUsageDays(int count);

  /// No description provided for @aiUsageSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String aiUsageSince(String date);

  /// No description provided for @aiHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get aiHistoryTitle;

  /// No description provided for @aiHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No AI settings have been changed yet.'**
  String get aiHistoryEmpty;

  /// No description provided for @aiHistoryChangedBy.
  ///
  /// In en, this message translates to:
  /// **'by {who}'**
  String aiHistoryChangedBy(String who);

  /// No description provided for @aiHistoryChangedBySystem.
  ///
  /// In en, this message translates to:
  /// **'by an operator command'**
  String get aiHistoryChangedBySystem;

  /// No description provided for @aiHistorySource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String aiHistorySource(String source);

  /// No description provided for @aiHistoryConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation #{id}'**
  String aiHistoryConversation(int id);

  /// No description provided for @aiConvoHandled.
  ///
  /// In en, this message translates to:
  /// **'AI answered'**
  String get aiConvoHandled;

  /// No description provided for @aiConvoPausedHere.
  ///
  /// In en, this message translates to:
  /// **'AI is paused for this conversation'**
  String get aiConvoPausedHere;

  /// No description provided for @aiConvoPaused.
  ///
  /// In en, this message translates to:
  /// **'AI paused'**
  String get aiConvoPaused;

  /// No description provided for @aiConvoPausedBecause.
  ///
  /// In en, this message translates to:
  /// **'AI paused — {reason}'**
  String aiConvoPausedBecause(String reason);

  /// No description provided for @aiConvoResume.
  ///
  /// In en, this message translates to:
  /// **'Resume AI'**
  String get aiConvoResume;

  /// No description provided for @aiConvoResumeAndAnswer.
  ///
  /// In en, this message translates to:
  /// **'Resume & answer latest'**
  String get aiConvoResumeAndAnswer;

  /// No description provided for @aiConvoResumed.
  ///
  /// In en, this message translates to:
  /// **'The AI may answer this conversation again'**
  String get aiConvoResumed;

  /// No description provided for @aiConvoAnswering.
  ///
  /// In en, this message translates to:
  /// **'The AI may answer again, and is answering the latest message.'**
  String get aiConvoAnswering;

  /// No description provided for @aiConvoPolicyLine.
  ///
  /// In en, this message translates to:
  /// **'AI auto'**
  String get aiConvoPolicyLine;

  /// No description provided for @aiConvoInheritedFrom.
  ///
  /// In en, this message translates to:
  /// **'inherited from {source}'**
  String aiConvoInheritedFrom(String source);

  /// No description provided for @aiConvoOverride.
  ///
  /// In en, this message translates to:
  /// **'set for this conversation'**
  String get aiConvoOverride;

  /// No description provided for @aiConvoSourceOrganization.
  ///
  /// In en, this message translates to:
  /// **'the organization default'**
  String get aiConvoSourceOrganization;

  /// No description provided for @aiConvoChangePolicy.
  ///
  /// In en, this message translates to:
  /// **'Change automatic replies for this conversation'**
  String get aiConvoChangePolicy;

  /// No description provided for @aiConvoUseDefaultWithValue.
  ///
  /// In en, this message translates to:
  /// **'Use default ({value})'**
  String aiConvoUseDefaultWithValue(String value);

  /// No description provided for @aiConvoPolicySaved.
  ///
  /// In en, this message translates to:
  /// **'Automatic replies updated for this conversation.'**
  String get aiConvoPolicySaved;

  /// No description provided for @aiConvoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI isn\'t available for this conversation.'**
  String get aiConvoUnavailable;

  /// No description provided for @aiAnswerLatestHumanAnswered.
  ///
  /// In en, this message translates to:
  /// **'A colleague has already answered the latest message, so the AI will not reply to it. Resuming lets it answer the next one.'**
  String get aiAnswerLatestHumanAnswered;

  /// No description provided for @aiAnswerLatestAiAnswered.
  ///
  /// In en, this message translates to:
  /// **'The AI has already answered the latest message.'**
  String get aiAnswerLatestAiAnswered;

  /// No description provided for @aiAnswerLatestAlreadySent.
  ///
  /// In en, this message translates to:
  /// **'A reply has already gone out for the latest message.'**
  String get aiAnswerLatestAlreadySent;

  /// No description provided for @aiAnswerLatestNoQuestion.
  ///
  /// In en, this message translates to:
  /// **'There is no customer message waiting for an answer.'**
  String get aiAnswerLatestNoQuestion;

  /// No description provided for @aiAnswerLatestStillRunning.
  ///
  /// In en, this message translates to:
  /// **'The AI is still deciding about this message.'**
  String get aiAnswerLatestStillRunning;

  /// No description provided for @aiAnswerLatestNotAuto.
  ///
  /// In en, this message translates to:
  /// **'This channel is set to suggestions only, so the AI cannot answer on its own here.'**
  String get aiAnswerLatestNotAuto;

  /// No description provided for @aiAnswerLatestPolicyRefused.
  ///
  /// In en, this message translates to:
  /// **'The AI is not allowed to answer this message yet — the reason above explains why.'**
  String get aiAnswerLatestPolicyRefused;

  /// No description provided for @aiHandoffNotInKb.
  ///
  /// In en, this message translates to:
  /// **'the knowledge base could not answer'**
  String get aiHandoffNotInKb;

  /// No description provided for @aiHandoffConflictingKnowledge.
  ///
  /// In en, this message translates to:
  /// **'two sources disagreed'**
  String get aiHandoffConflictingKnowledge;

  /// No description provided for @aiHandoffAttachment.
  ///
  /// In en, this message translates to:
  /// **'someone needs to look at a file'**
  String get aiHandoffAttachment;

  /// No description provided for @aiHandoffCustomerRequestedHuman.
  ///
  /// In en, this message translates to:
  /// **'the customer asked for a person'**
  String get aiHandoffCustomerRequestedHuman;

  /// No description provided for @aiHandoffRestrictedTopic.
  ///
  /// In en, this message translates to:
  /// **'the topic needs a person'**
  String get aiHandoffRestrictedTopic;

  /// No description provided for @aiHandoffUngroundedNumber.
  ///
  /// In en, this message translates to:
  /// **'the answer would have carried an unsupported figure'**
  String get aiHandoffUngroundedNumber;

  /// No description provided for @aiHandoffMaxAutoTurns.
  ///
  /// In en, this message translates to:
  /// **'the automatic reply limit was reached (retired)'**
  String get aiHandoffMaxAutoTurns;

  /// No description provided for @aiHandoffHumanTakeover.
  ///
  /// In en, this message translates to:
  /// **'a colleague took over'**
  String get aiHandoffHumanTakeover;

  /// No description provided for @aiHandoffOutsideServiceWindow.
  ///
  /// In en, this message translates to:
  /// **'the reply window has closed'**
  String get aiHandoffOutsideServiceWindow;

  /// No description provided for @aiHandoffBudgetExhausted.
  ///
  /// In en, this message translates to:
  /// **'the usage limit was reached'**
  String get aiHandoffBudgetExhausted;

  /// No description provided for @aiHandoffProviderFailure.
  ///
  /// In en, this message translates to:
  /// **'the AI provider could not be reached'**
  String get aiHandoffProviderFailure;

  /// No description provided for @aiHandoffKbNotReady.
  ///
  /// In en, this message translates to:
  /// **'the knowledge base is not ready'**
  String get aiHandoffKbNotReady;

  /// No description provided for @aiHandoffRepeatedFailure.
  ///
  /// In en, this message translates to:
  /// **'several attempts produced no answer'**
  String get aiHandoffRepeatedFailure;

  /// No description provided for @distributionMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Distribution method'**
  String get distributionMethodTitle;

  /// No description provided for @distributionMethodHint.
  ///
  /// In en, this message translates to:
  /// **'How the next conversation is chosen from the employees who are allowed to take it. Eligibility, channel access and responsibility rules are unaffected — this only decides the order among them.'**
  String get distributionMethodHint;

  /// No description provided for @distributionRecentWorkload.
  ///
  /// In en, this message translates to:
  /// **'Recent workload'**
  String get distributionRecentWorkload;

  /// No description provided for @distributionRecentWorkloadHint.
  ///
  /// In en, this message translates to:
  /// **'Balances new conversations on how many each employee received during the selected period.'**
  String get distributionRecentWorkloadHint;

  /// No description provided for @distributionRoundRobin.
  ///
  /// In en, this message translates to:
  /// **'Round robin'**
  String get distributionRoundRobin;

  /// No description provided for @distributionRoundRobinHint.
  ///
  /// In en, this message translates to:
  /// **'Hands new conversations to each eligible employee in turn. No period is involved, so time passing never resets the order.'**
  String get distributionRoundRobinHint;

  /// No description provided for @distributionSaved.
  ///
  /// In en, this message translates to:
  /// **'Distribution method saved'**
  String get distributionSaved;

  /// No description provided for @rotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Rotation order'**
  String get rotationTitle;

  /// No description provided for @rotationHint.
  ///
  /// In en, this message translates to:
  /// **'Whose turn is next, oldest first. The period above is not used in this mode.'**
  String get rotationHint;

  /// No description provided for @rotationAccount.
  ///
  /// In en, this message translates to:
  /// **'Rotation for {name}'**
  String rotationAccount(String name);

  /// No description provided for @rotationNever.
  ///
  /// In en, this message translates to:
  /// **'No turn taken yet'**
  String get rotationNever;

  /// No description provided for @rotationNext.
  ///
  /// In en, this message translates to:
  /// **'Next in turn'**
  String get rotationNext;

  /// No description provided for @rotationBehind.
  ///
  /// In en, this message translates to:
  /// **'{count} ahead in turn'**
  String rotationBehind(int count);

  /// No description provided for @rotationReceivedInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} received (not used for ordering)'**
  String rotationReceivedInfo(int count);

  /// No description provided for @rotationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody can receive conversations right now.'**
  String get rotationEmpty;

  /// No description provided for @dashboardRotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn order'**
  String get dashboardRotationTitle;

  /// No description provided for @dashboardRotationInactive.
  ///
  /// In en, this message translates to:
  /// **'Round robin isn\'t in use: new conversations go by recent workload, so this order doesn\'t decide who gets them.'**
  String get dashboardRotationInactive;

  /// No description provided for @dashboardOpenRouting.
  ///
  /// In en, this message translates to:
  /// **'Open routing settings'**
  String get dashboardOpenRouting;

  /// No description provided for @dashboardRotationViewAll.
  ///
  /// In en, this message translates to:
  /// **'View full order'**
  String get dashboardRotationViewAll;

  /// No description provided for @intelligenceLeadScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Lead score'**
  String get intelligenceLeadScoreTitle;

  /// No description provided for @possiblePurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Possible purchase detected'**
  String get possiblePurchaseTitle;

  /// No description provided for @purchaseClaimSaysOrdered.
  ///
  /// In en, this message translates to:
  /// **'{name} says they have placed an order. Scenario has no access to payment records, so this is unverified.'**
  String purchaseClaimSaysOrdered(String name);

  /// No description provided for @purchaseClaimSaysPaid.
  ///
  /// In en, this message translates to:
  /// **'{name} says they have paid. Scenario has no access to payment records, so this is unverified.'**
  String purchaseClaimSaysPaid(String name);

  /// No description provided for @theCustomerLabel.
  ///
  /// In en, this message translates to:
  /// **'The customer'**
  String get theCustomerLabel;

  /// No description provided for @markSoldTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get markSoldTooltip;

  /// No description provided for @confirmPurchaseForbiddenMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to confirm purchases.'**
  String get confirmPurchaseForbiddenMessage;

  /// No description provided for @confirmPurchaseAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm purchase'**
  String get confirmPurchaseAction;

  /// No description provided for @purchaseNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Optional note (e.g. how you verified it)'**
  String get purchaseNotePlaceholder;

  /// No description provided for @confirmingRecordsHint.
  ///
  /// In en, this message translates to:
  /// **'Confirming records your name and the time. It does not charge or verify any payment.'**
  String get confirmingRecordsHint;

  /// No description provided for @needsConfirmRightsMessage.
  ///
  /// In en, this message translates to:
  /// **'An employee with confirmation rights needs to review this claim.'**
  String get needsConfirmRightsMessage;

  /// No description provided for @purchaseConfirmedBy.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {name}.'**
  String purchaseConfirmedBy(String name);

  /// No description provided for @purchaseConfirmedByOn.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {name} on {when}.'**
  String purchaseConfirmedByOn(String name, String when);

  /// No description provided for @stageLead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get stageLead;

  /// No description provided for @stageUncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get stageUncertain;

  /// No description provided for @purchaseStatusIntentDetected.
  ///
  /// In en, this message translates to:
  /// **'Intent detected'**
  String get purchaseStatusIntentDetected;

  /// No description provided for @purchaseStatusSaysOrdered.
  ///
  /// In en, this message translates to:
  /// **'Says ordered'**
  String get purchaseStatusSaysOrdered;

  /// No description provided for @purchaseStatusSaysPaid.
  ///
  /// In en, this message translates to:
  /// **'Says paid'**
  String get purchaseStatusSaysPaid;

  /// No description provided for @purchaseStatusAgentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by employee'**
  String get purchaseStatusAgentConfirmed;

  /// No description provided for @purchaseStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get purchaseStatusCancelled;

  /// No description provided for @purchaseStatusRefundMentioned.
  ///
  /// In en, this message translates to:
  /// **'Refund mentioned'**
  String get purchaseStatusRefundMentioned;

  /// No description provided for @sentimentPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get sentimentPositive;

  /// No description provided for @sentimentNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get sentimentNeutral;

  /// No description provided for @sentimentNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get sentimentNegative;

  /// No description provided for @sentimentMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get sentimentMixed;

  /// No description provided for @levelLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get levelLow;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get levelHigh;

  /// No description provided for @needsReplyFilter.
  ///
  /// In en, this message translates to:
  /// **'Needs reply'**
  String get needsReplyFilter;

  /// No description provided for @needsReplyCountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation needs a reply} other{{count} conversations need a reply}}'**
  String needsReplyCountSemantics(int count);

  /// No description provided for @tabCountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 conversation} other{{count} conversations}}'**
  String tabCountSemantics(int count);

  /// No description provided for @needsReplySortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort conversations'**
  String get needsReplySortLabel;

  /// No description provided for @inboxSortLongestWaiting.
  ///
  /// In en, this message translates to:
  /// **'Longest waiting'**
  String get inboxSortLongestWaiting;

  /// No description provided for @inboxSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get inboxSortNewest;

  /// No description provided for @inboxDateAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get inboxDateAllTime;

  /// No description provided for @inboxDateLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get inboxDateLast30Days;

  /// No description provided for @inboxDateCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get inboxDateCustom;

  /// No description provided for @inboxDateInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'The start date must not be after the end date.'**
  String get inboxDateInvalidRange;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting {duration}'**
  String waitingFor(String duration);

  /// No description provided for @needsReplyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting for a reply'**
  String get needsReplyEmptyTitle;

  /// No description provided for @needsReplyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Every customer who wrote has had an answer.'**
  String get needsReplyEmptyMessage;

  /// No description provided for @conversationNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This conversation is no longer available to you.'**
  String get conversationNoLongerAvailable;

  /// No description provided for @teamWorkloadEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get teamWorkloadEmployee;

  /// No description provided for @teamWorkloadReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get teamWorkloadReceived;

  /// No description provided for @teamWorkloadEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing assigned'**
  String get teamWorkloadEmptyTitle;

  /// No description provided for @teamWorkloadEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Conversations assigned to agents will show up here.'**
  String get teamWorkloadEmptyHint;

  /// Android notification channel name (Settings > Apps > Scenario > Notifications) for new customer messages
  ///
  /// In en, this message translates to:
  /// **'Customer messages'**
  String get notificationChannelMessagesName;

  /// No description provided for @notificationChannelMessagesDescription.
  ///
  /// In en, this message translates to:
  /// **'New messages from customers in your conversations'**
  String get notificationChannelMessagesDescription;

  /// Android notification channel name for assignments, review requests and other non-message pushes
  ///
  /// In en, this message translates to:
  /// **'Conversation updates'**
  String get notificationChannelUpdatesName;

  /// No description provided for @notificationChannelUpdatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Assignments, review requests and other conversation activity'**
  String get notificationChannelUpdatesDescription;

  /// Title of the grouped notification shown when many conversations receive messages, and the body of a conversation notification when previews are hidden
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 new message} other{{count} new messages}}'**
  String notificationNewMessagesCount(int count);

  /// Second line of the grouped message notification
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{From 1 conversation} other{From {count} conversations}}'**
  String notificationFromConversations(int count);

  /// Grouped notification: the customer who sent the newest message
  ///
  /// In en, this message translates to:
  /// **'Latest: {name}'**
  String notificationLatestFrom(String name);

  /// Generic notification title used when message previews are hidden, and the preview text when a message has no text (e.g. an attachment)
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get notificationNewMessageTitle;

  /// Sender name in a notification when the push carried no customer name
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get notificationUnknownCustomer;

  /// The agent's own name in Android's conversation-style notification
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get notificationSelfName;

  /// No description provided for @notificationPreviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Message previews in notifications'**
  String get notificationPreviewsLabel;

  /// No description provided for @notificationPreviewsHint.
  ///
  /// In en, this message translates to:
  /// **'When off, notifications only say that a new message arrived — no customer name or message text.'**
  String get notificationPreviewsHint;

  /// No description provided for @teamWorkloadReceivedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Conversations handed to this employee during the selected window, from the assignment history. A later reassignment never changes it.'**
  String get teamWorkloadReceivedTooltip;

  /// No description provided for @teamWorkloadReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied'**
  String get teamWorkloadReplied;

  /// No description provided for @teamWorkloadRepliedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Of the conversations handed to this employee in the selected window, how many they themselves answered. An automatic reply, a colleague\'s reply, or a message sent from WhatsApp\'s own app does not count.'**
  String get teamWorkloadRepliedTooltip;

  /// No description provided for @teamWorkloadSaleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get teamWorkloadSaleCompleted;

  /// No description provided for @teamWorkloadSaleCompletedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Of the conversations handed to this employee in the selected window, how many ended in a confirmed sale. Credited to whoever was holding the conversation when the sale was recorded, not to whoever pressed the button.'**
  String get teamWorkloadSaleCompletedTooltip;

  /// No description provided for @teamWorkloadRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}: {received} received, {replied} replied, {sales} sales'**
  String teamWorkloadRowSemantics(
    String name,
    String received,
    String replied,
    String sales,
  );

  /// No description provided for @galleryCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {all}'**
  String galleryCounter(String current, String all);

  /// No description provided for @galleryCounterMore.
  ///
  /// In en, this message translates to:
  /// **'{current} / {all}+'**
  String galleryCounterMore(String current, String all);

  /// No description provided for @galleryCounterSemantics.
  ///
  /// In en, this message translates to:
  /// **'Image {current} of {all}'**
  String galleryCounterSemantics(String current, String all);

  /// No description provided for @galleryCounterMoreSemantics.
  ///
  /// In en, this message translates to:
  /// **'Image {current} of at least {all}'**
  String galleryCounterMoreSemantics(String current, String all);

  /// No description provided for @galleryPreviousImage.
  ///
  /// In en, this message translates to:
  /// **'Previous image'**
  String get galleryPreviousImage;

  /// No description provided for @galleryNextImage.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get galleryNextImage;

  /// No description provided for @galleryLoadingEarlier.
  ///
  /// In en, this message translates to:
  /// **'Loading earlier images…'**
  String get galleryLoadingEarlier;

  /// No description provided for @galleryEarlierFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load earlier images.'**
  String get galleryEarlierFailed;

  /// No description provided for @galleryImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this image.'**
  String get galleryImageFailed;

  /// No description provided for @galleryRotateImage.
  ///
  /// In en, this message translates to:
  /// **'Rotate image'**
  String get galleryRotateImage;

  /// No description provided for @galleryImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Image attachment'**
  String get galleryImageTitle;

  /// No description provided for @galleryFromCustomer.
  ///
  /// In en, this message translates to:
  /// **'From the customer'**
  String get galleryFromCustomer;

  /// No description provided for @galleryFromTeam.
  ///
  /// In en, this message translates to:
  /// **'From the team'**
  String get galleryFromTeam;

  /// No description provided for @galleryFromSender.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String galleryFromSender(String name);

  /// No description provided for @attachContactAction.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get attachContactAction;

  /// No description provided for @contactShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share contact'**
  String get contactShareTitle;

  /// No description provided for @contactSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get contactSendAction;

  /// No description provided for @contactChangeAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get contactChangeAction;

  /// No description provided for @contactNoPhone.
  ///
  /// In en, this message translates to:
  /// **'This contact has no phone number to share.'**
  String get contactNoPhone;

  /// No description provided for @contactPickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your contacts.'**
  String get contactPickerUnavailable;

  /// No description provided for @contactMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactMessageLabel;

  /// No description provided for @contactCopyNumberAction.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get contactCopyNumberAction;

  /// No description provided for @contactNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get contactNumberCopied;

  /// No description provided for @phoneTypeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get phoneTypeMobile;

  /// No description provided for @phoneTypeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get phoneTypeHome;

  /// No description provided for @phoneTypeWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get phoneTypeWork;

  /// No description provided for @phoneTypeMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get phoneTypeMain;

  /// No description provided for @dateFilterLastHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get dateFilterLastHour;

  /// No description provided for @dateFilterLast24Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get dateFilterLast24Hours;

  /// No description provided for @dashboardPeriodUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating for the selected period'**
  String get dashboardPeriodUpdating;

  /// No description provided for @dashboardPeriodFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this period. The figures below are from the previous selection.'**
  String get dashboardPeriodFailed;

  /// No description provided for @teamWorkloadPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {period}'**
  String teamWorkloadPeriod(String period);

  /// No description provided for @transferTeamAction.
  ///
  /// In en, this message translates to:
  /// **'Transfer to team'**
  String get transferTeamAction;

  /// No description provided for @transferTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer conversation to another team'**
  String get transferTeamTitle;

  /// No description provided for @transferTeamBody.
  ///
  /// In en, this message translates to:
  /// **'Responsibility moves to the receiving team: the current assignee is released, and the conversation is assigned inside that team automatically.'**
  String get transferTeamBody;

  /// No description provided for @transferTeamField.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get transferTeamField;

  /// No description provided for @transferTeamPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a team'**
  String get transferTeamPlaceholder;

  /// No description provided for @transferTeamUnstaffed.
  ///
  /// In en, this message translates to:
  /// **'{name} · no members'**
  String transferTeamUnstaffed(String name);

  /// No description provided for @transferTeamNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get transferTeamNote;

  /// No description provided for @transferTeamNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What the receiving team needs to know'**
  String get transferTeamNoteHint;

  /// No description provided for @transferTeamSubmit.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferTeamSubmit;

  /// No description provided for @transferTeamDone.
  ///
  /// In en, this message translates to:
  /// **'Transferred to {team}'**
  String transferTeamDone(String team);

  /// No description provided for @transferTeamNoTeams.
  ///
  /// In en, this message translates to:
  /// **'There is no other active team to transfer to.'**
  String get transferTeamNoTeams;

  /// No description provided for @transferTeamLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the teams.'**
  String get transferTeamLoadFailed;

  /// No description provided for @transferTeamCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current team: {team}'**
  String transferTeamCurrent(String team);

  /// No description provided for @transferTeamNoCurrent.
  ///
  /// In en, this message translates to:
  /// **'No team yet'**
  String get transferTeamNoCurrent;

  /// No description provided for @conversationTeamSemantics.
  ///
  /// In en, this message translates to:
  /// **'Team: {team}'**
  String conversationTeamSemantics(String team);

  /// No description provided for @historyTeamTransferred.
  ///
  /// In en, this message translates to:
  /// **'Transferred to another team'**
  String get historyTeamTransferred;

  /// No description provided for @teamLeadersLabel.
  ///
  /// In en, this message translates to:
  /// **'Leaders'**
  String get teamLeadersLabel;

  /// No description provided for @deactivateTeamAction.
  ///
  /// In en, this message translates to:
  /// **'Deactivate team'**
  String get deactivateTeamAction;

  /// No description provided for @reactivateTeamAction.
  ///
  /// In en, this message translates to:
  /// **'Reactivate team'**
  String get reactivateTeamAction;

  /// No description provided for @teamReactivatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} reactivated'**
  String teamReactivatedSnackbar(String name);

  /// No description provided for @teamMoreMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{and 1 more member} other{and {count} more members}}'**
  String teamMoreMembers(int count);

  /// No description provided for @teamFormRoutingNote.
  ///
  /// In en, this message translates to:
  /// **'Teams organise people and set what a team leader can see. A team\'s channel responsibilities decide which new conversations it is offered first; they never change who can see a conversation.'**
  String get teamFormRoutingNote;

  /// No description provided for @teamFormInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Team details'**
  String get teamFormInfoSection;

  /// No description provided for @teamFormNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Arabic Customer Service'**
  String get teamFormNamePlaceholder;

  /// No description provided for @teamFormDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What this team handles'**
  String get teamFormDescriptionPlaceholder;

  /// No description provided for @teamFormLanguageHelper.
  ///
  /// In en, this message translates to:
  /// **'Language code, e.g. ar or en'**
  String get teamFormLanguageHelper;

  /// No description provided for @teamFormColorPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Team colour'**
  String get teamFormColorPickerTitle;

  /// No description provided for @teamFormColorHexLabel.
  ///
  /// In en, this message translates to:
  /// **'Hex code'**
  String get teamFormColorHexLabel;

  /// No description provided for @teamFormColorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a colour as # followed by six hex digits.'**
  String get teamFormColorInvalid;

  /// No description provided for @teamFormColorSwatch.
  ///
  /// In en, this message translates to:
  /// **'Colour {hex}'**
  String teamFormColorSwatch(String hex);

  /// No description provided for @teamFormColorApply.
  ///
  /// In en, this message translates to:
  /// **'Use colour'**
  String get teamFormColorApply;

  /// No description provided for @teamFormMembersSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None selected} one{1 selected} other{{count} selected}}'**
  String teamFormMembersSelected(int count);

  /// No description provided for @teamFormLeadersSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 leader} other{{count} leaders}}'**
  String teamFormLeadersSelected(int count);

  /// No description provided for @teamFormMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the people in this team. Tap Leader to make someone a team leader.'**
  String get teamFormMembersHint;

  /// No description provided for @teamFormLeaderToggle.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get teamFormLeaderToggle;

  /// No description provided for @teamFormMakeLeader.
  ///
  /// In en, this message translates to:
  /// **'Make {name} a leader'**
  String teamFormMakeLeader(String name);

  /// No description provided for @teamFormRemoveLeader.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} as leader'**
  String teamFormRemoveLeader(String name);

  /// No description provided for @teamFormSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get teamFormSearchPeople;

  /// No description provided for @teamFormNoPersonMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches “{query}”.'**
  String teamFormNoPersonMatch(String query);

  /// No description provided for @teamFormNoEmployees.
  ///
  /// In en, this message translates to:
  /// **'No active employees yet.'**
  String get teamFormNoEmployees;

  /// No description provided for @teamFormCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get teamFormCreateAction;

  /// No description provided for @teamFormSaveChangesAction.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get teamFormSaveChangesAction;

  /// No description provided for @teamFormFixFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get teamFormFixFields;

  /// No description provided for @teamResponsibilityNotVisibility.
  ///
  /// In en, this message translates to:
  /// **'This only decides who is offered new conversations first. It does not change who can see conversations.'**
  String get teamResponsibilityNotVisibility;

  /// No description provided for @teamResponsibilityAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {accounts}'**
  String teamResponsibilityAllOf(String accounts);

  /// No description provided for @teamResponsibilitySelectedOf.
  ///
  /// In en, this message translates to:
  /// **'Selected {accounts}'**
  String teamResponsibilitySelectedOf(String accounts);

  /// No description provided for @teamResponsibilitySelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 account selected} other{{count} accounts selected}}'**
  String teamResponsibilitySelectedCount(int count);

  /// No description provided for @teamAccountsWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp numbers'**
  String get teamAccountsWhatsapp;

  /// No description provided for @teamAccountsFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook Pages'**
  String get teamAccountsFacebook;

  /// No description provided for @teamAccountsInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram accounts'**
  String get teamAccountsInstagram;

  /// No description provided for @teamAccountsTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok accounts'**
  String get teamAccountsTiktok;

  /// No description provided for @teamResponsibilityIncludesFuture.
  ///
  /// In en, this message translates to:
  /// **'Includes accounts connected later.'**
  String get teamResponsibilityIncludesFuture;

  /// No description provided for @teamResponsibilityModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get teamResponsibilityModeLabel;

  /// No description provided for @teamResponsibilityFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get teamResponsibilityFlexible;

  /// No description provided for @teamResponsibilityStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get teamResponsibilityStrict;

  /// No description provided for @teamResponsibilityFlexibleHint.
  ///
  /// In en, this message translates to:
  /// **'The people named here are offered the conversation first. If none of them can take it, your routing settings decide who else may.'**
  String get teamResponsibilityFlexibleHint;

  /// No description provided for @teamResponsibilityStrictHint.
  ///
  /// In en, this message translates to:
  /// **'Work on this account never leaves the people named here. If none of them can take a conversation it stays unassigned.'**
  String get teamResponsibilityStrictHint;

  /// No description provided for @teamResponsibilityNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No {accounts} connected yet.'**
  String teamResponsibilityNoAccounts(String accounts);

  /// No description provided for @teamResponsibilitySearchAccounts.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get teamResponsibilitySearchAccounts;

  /// No description provided for @teamResponsibilityNoAccountMatch.
  ///
  /// In en, this message translates to:
  /// **'No account matches “{query}”.'**
  String teamResponsibilityNoAccountMatch(String query);

  /// No description provided for @teamResponsibilityNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get teamResponsibilityNotConnected;

  /// No description provided for @teamResponsibilityChooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one account for {provider}, or pick another option.'**
  String teamResponsibilityChooseAccount(String provider);

  /// No description provided for @teamResponsibilityRedundantRules.
  ///
  /// In en, this message translates to:
  /// **'This team also has rules for individual {providers} accounts that “All accounts” already covers. Saving a change to its responsibilities removes them.'**
  String teamResponsibilityRedundantRules(String providers);

  /// No description provided for @teamResponsibilityAccountsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the connected accounts.'**
  String get teamResponsibilityAccountsLoadFailed;

  /// No description provided for @aiSuggestAction.
  ///
  /// In en, this message translates to:
  /// **'AI Suggest'**
  String get aiSuggestAction;

  /// No description provided for @aiSuggestGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating suggestion…'**
  String get aiSuggestGenerating;

  /// No description provided for @aiSuggestFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create a suggestion'**
  String get aiSuggestFailed;

  /// No description provided for @aiSuggestRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get aiSuggestRegenerate;

  /// No description provided for @aiSuggestNotSentHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent until you press Send.'**
  String get aiSuggestNotSentHint;

  /// No description provided for @aiSuggestStale.
  ///
  /// In en, this message translates to:
  /// **'The conversation has moved on — regenerate the suggestion'**
  String get aiSuggestStale;

  /// No description provided for @aiSuggestReady.
  ///
  /// In en, this message translates to:
  /// **'A suggestion is ready.'**
  String get aiSuggestReady;

  /// No description provided for @aiSuggestUse.
  ///
  /// In en, this message translates to:
  /// **'Use reply'**
  String get aiSuggestUse;

  /// No description provided for @aiSuggestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions aren\'t available for this conversation.'**
  String get aiSuggestUnavailable;

  /// No description provided for @aiSuggestEmpty.
  ///
  /// In en, this message translates to:
  /// **'The AI didn\'t return a usable reply. Your text is unchanged.'**
  String get aiSuggestEmpty;

  /// No description provided for @aiSuggestNotInKb.
  ///
  /// In en, this message translates to:
  /// **'No reliable answer in the knowledge base'**
  String get aiSuggestNotInKb;

  /// No description provided for @aiSuggestNotInKbHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing here answers this. Write the reply yourself, or add the knowledge so next time it can.'**
  String get aiSuggestNotInKbHint;

  /// No description provided for @aiSuggestAttachmentNeeded.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion unavailable — this message needs an attachment reviewed'**
  String get aiSuggestAttachmentNeeded;

  /// No description provided for @aiSuggestNoCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing to reply to yet'**
  String get aiSuggestNoCustomerMessage;

  /// No description provided for @aiSuggestNoKnowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'No knowledge base has been set up yet'**
  String get aiSuggestNoKnowledgeBase;

  /// No description provided for @aiSuggestConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflicting information in the knowledge base'**
  String get aiSuggestConflict;

  /// No description provided for @aiSuggestConflictHint.
  ///
  /// In en, this message translates to:
  /// **'Two or more sources would answer this differently. Nothing is suggested until one of them is corrected.'**
  String get aiSuggestConflictHint;

  /// No description provided for @aiSuggestConflictSources.
  ///
  /// In en, this message translates to:
  /// **'Sources that disagree: {sources}'**
  String aiSuggestConflictSources(String sources);

  /// No description provided for @aiSuggestReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace what you have written?'**
  String get aiSuggestReplaceTitle;

  /// No description provided for @aiSuggestReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Your reply box already has text. Replace it with the suggestion, or add the suggestion below it.'**
  String get aiSuggestReplaceBody;

  /// No description provided for @aiSuggestKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get aiSuggestKeepMine;

  /// No description provided for @aiSuggestAddBelow.
  ///
  /// In en, this message translates to:
  /// **'Add below'**
  String get aiSuggestAddBelow;

  /// No description provided for @aiSuggestReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get aiSuggestReplace;

  /// No description provided for @aiSuggestDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get aiSuggestDiscard;

  /// No description provided for @aiSuggestHeading.
  ///
  /// In en, this message translates to:
  /// **'AI suggestion'**
  String get aiSuggestHeading;

  /// No description provided for @conversationHeaderPhoneSemantics.
  ///
  /// In en, this message translates to:
  /// **'Phone {phone}'**
  String conversationHeaderPhoneSemantics(String phone);

  /// No description provided for @conversationHeaderChannelSemantics.
  ///
  /// In en, this message translates to:
  /// **'Channel: {channel}'**
  String conversationHeaderChannelSemantics(String channel);

  /// No description provided for @conversationHeaderAccountSemantics.
  ///
  /// In en, this message translates to:
  /// **'Account: {account}'**
  String conversationHeaderAccountSemantics(String account);

  /// No description provided for @teamAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get teamAssignTitle;

  /// No description provided for @teamAssignBody.
  ///
  /// In en, this message translates to:
  /// **'A conversation belongs to a team. The employee is whoever is working it inside that team.'**
  String get teamAssignBody;

  /// No description provided for @teamAssignTeamLabel.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamAssignTeamLabel;

  /// No description provided for @teamAssignTeamPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a team'**
  String get teamAssignTeamPlaceholder;

  /// No description provided for @teamAssignSystemTeamOption.
  ///
  /// In en, this message translates to:
  /// **'{team} — all employees'**
  String teamAssignSystemTeamOption(String team);

  /// No description provided for @teamAssignNoTeams.
  ///
  /// In en, this message translates to:
  /// **'No active teams yet.'**
  String get teamAssignNoTeams;

  /// No description provided for @teamAssignLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the teams.'**
  String get teamAssignLoadFailed;

  /// No description provided for @teamAssignTeamChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the team releases the current employee and their claim.'**
  String get teamAssignTeamChangeNote;

  /// No description provided for @teamAssignWho.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get teamAssignWho;

  /// No description provided for @teamAssignEmployeePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee'**
  String get teamAssignEmployeePlaceholder;

  /// No description provided for @teamAssignEmptyTeam.
  ///
  /// In en, this message translates to:
  /// **'{team} has nobody who can be assigned work yet.'**
  String teamAssignEmptyTeam(String team);

  /// No description provided for @teamAssignModeEmployee.
  ///
  /// In en, this message translates to:
  /// **'Assign to a specific employee'**
  String get teamAssignModeEmployee;

  /// No description provided for @teamAssignModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto assign — let routing choose inside this team'**
  String get teamAssignModeAuto;

  /// No description provided for @teamAssignModeUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Leave unassigned'**
  String get teamAssignModeUnassigned;

  /// No description provided for @teamAssignUnassignedHint.
  ///
  /// In en, this message translates to:
  /// **'The team keeps the conversation. Unassigning an employee does not remove it from the team.'**
  String get teamAssignUnassignedHint;

  /// No description provided for @teamAssignNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get teamAssignNote;

  /// No description provided for @teamAssignSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save assignment'**
  String get teamAssignSubmit;

  /// No description provided for @teamAssignFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the assignment.'**
  String get teamAssignFailed;

  /// No description provided for @teamAssignChooseTeam.
  ///
  /// In en, this message translates to:
  /// **'Choose a team first.'**
  String get teamAssignChooseTeam;

  /// No description provided for @teamAssignChooseEmployee.
  ///
  /// In en, this message translates to:
  /// **'Choose an employee, or pick auto assign.'**
  String get teamAssignChooseEmployee;

  /// No description provided for @teamAssignChange.
  ///
  /// In en, this message translates to:
  /// **'Change assignment'**
  String get teamAssignChange;

  /// No description provided for @teamAssignResultAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assignment saved — {team}, {name}'**
  String teamAssignResultAssigned(String team, String name);

  /// No description provided for @teamAssignResultUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Assignment saved — {team}, unassigned'**
  String teamAssignResultUnassigned(String team);

  /// No description provided for @unassignEmployeeAction.
  ///
  /// In en, this message translates to:
  /// **'Unassign employee'**
  String get unassignEmployeeAction;

  /// No description provided for @unassignEmployeeStays.
  ///
  /// In en, this message translates to:
  /// **'Stays with {team}'**
  String unassignEmployeeStays(String team);

  /// No description provided for @unassignEmployeeDone.
  ///
  /// In en, this message translates to:
  /// **'Unassigned — the conversation stays with {team}'**
  String unassignEmployeeDone(String team);

  /// No description provided for @teamUnassignedBadge.
  ///
  /// In en, this message translates to:
  /// **'{team} · Unassigned'**
  String teamUnassignedBadge(String team);

  /// No description provided for @conversationHeaderUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get conversationHeaderUnassigned;

  /// No description provided for @conversationHeaderNoTeam.
  ///
  /// In en, this message translates to:
  /// **'No team'**
  String get conversationHeaderNoTeam;

  /// No description provided for @transferTeamDoneAssigned.
  ///
  /// In en, this message translates to:
  /// **'Transferred to {team} — assigned to {name}'**
  String transferTeamDoneAssigned(String team, String name);

  /// No description provided for @transferTeamDoneUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Transferred to {team} — waiting for someone in the team'**
  String transferTeamDoneUnassigned(String team);

  /// No description provided for @systemTeamBadge.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTeamBadge;

  /// No description provided for @systemTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'All eligible employees'**
  String get systemTeamMembers;

  /// No description provided for @systemTeamNote.
  ///
  /// In en, this message translates to:
  /// **'Managed automatically. Every eligible employee belongs to it, and it owns the accounts no team is explicitly responsible for.'**
  String get systemTeamNote;

  /// No description provided for @teamImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'This will reassign work'**
  String get teamImpactTitle;

  /// No description provided for @teamImpactAffected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 active conversation in {team} is assigned to the people being removed.} other{{count} active conversations in {team} are assigned to the people being removed.}}'**
  String teamImpactAffected(int count, String team);

  /// No description provided for @teamImpactRedistribute.
  ///
  /// In en, this message translates to:
  /// **'{count} can be redistributed now.'**
  String teamImpactRedistribute(int count);

  /// No description provided for @teamImpactStranded.
  ///
  /// In en, this message translates to:
  /// **'{count} will remain unassigned in {team} because no eligible replacement exists.'**
  String teamImpactStranded(int count, String team);

  /// No description provided for @teamImpactUnstaffed.
  ///
  /// In en, this message translates to:
  /// **'This change leaves {team} with no employee who can be assigned work. Its {count} active conversations stay with the team, unassigned.'**
  String teamImpactUnstaffed(String team, int count);

  /// No description provided for @teamImpactStays.
  ///
  /// In en, this message translates to:
  /// **'The conversations stay with {team}. They never follow an employee to another team.'**
  String teamImpactStays(String team);

  /// No description provided for @teamImpactConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save and redistribute'**
  String get teamImpactConfirm;

  /// No description provided for @markersSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get markersSectionTitle;

  /// No description provided for @markersSectionHint.
  ///
  /// In en, this message translates to:
  /// **'These label the conversation for a team\'s workflow. They do not change the conversation\'s status.'**
  String get markersSectionHint;

  /// No description provided for @markersEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get markersEveryone;

  /// No description provided for @markersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add marker'**
  String get markersAdd;

  /// No description provided for @markersPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a marker'**
  String get markersPickerTitle;

  /// No description provided for @markersPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No markers available to you yet.'**
  String get markersPickerEmpty;

  /// No description provided for @markersApplied.
  ///
  /// In en, this message translates to:
  /// **'Marker applied.'**
  String get markersApplied;

  /// No description provided for @markersRemoved.
  ///
  /// In en, this message translates to:
  /// **'Marker removed.'**
  String get markersRemoved;

  /// No description provided for @markersRemoveOne.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String markersRemoveOne(String label);

  /// No description provided for @markersArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived marker'**
  String get markersArchived;

  /// No description provided for @markersFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the marker.'**
  String get markersFailed;

  /// No description provided for @markersForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to change markers.'**
  String get markersForbidden;

  /// No description provided for @markersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the markers.'**
  String get markersLoadFailed;

  /// No description provided for @markerChipSemantics.
  ///
  /// In en, this message translates to:
  /// **'Marker: {label}'**
  String markerChipSemantics(String label);

  /// No description provided for @primaryMarkerApplied.
  ///
  /// In en, this message translates to:
  /// **'{label} — applied'**
  String primaryMarkerApplied(String label);

  /// No description provided for @primaryMarkerNotApplied.
  ///
  /// In en, this message translates to:
  /// **'{label} — not applied'**
  String primaryMarkerNotApplied(String label);

  /// No description provided for @markerHistoryApplied.
  ///
  /// In en, this message translates to:
  /// **'Marker applied: “{label}”'**
  String markerHistoryApplied(String label);

  /// No description provided for @markerHistoryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Marker removed: “{label}”'**
  String markerHistoryRemoved(String label);

  /// No description provided for @confirmSaleActionHint.
  ///
  /// In en, this message translates to:
  /// **'Records the customer\'s purchase. It does not change the conversation\'s status.'**
  String get confirmSaleActionHint;

  /// No description provided for @entryTeamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming routing'**
  String get entryTeamsTitle;

  /// No description provided for @entryTeamsBody.
  ///
  /// In en, this message translates to:
  /// **'Where a message arriving on each account is sent. An account can feed several teams; each conversation still belongs to one.'**
  String get entryTeamsBody;

  /// No description provided for @entryTeamsNewOnly.
  ///
  /// In en, this message translates to:
  /// **'This changes where new conversations enter. Conversations that already exist keep their team.'**
  String get entryTeamsNewOnly;

  /// No description provided for @entryTeamsLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get entryTeamsLive;

  /// No description provided for @entryTeamsNotLive.
  ///
  /// In en, this message translates to:
  /// **'Not live'**
  String get entryTeamsNotLive;

  /// No description provided for @entryTeamsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get entryTeamsNotConfigured;

  /// No description provided for @entryTeamsNotConfiguredHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing routes this account. Its conversations go to {team} until you choose one.'**
  String entryTeamsNotConfiguredHint(String team);

  /// No description provided for @entryTeamsNotConfiguredCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account is not configured} other{{count} accounts are not configured}}'**
  String entryTeamsNotConfiguredCount(int count);

  /// No description provided for @entryTeamsInherited.
  ///
  /// In en, this message translates to:
  /// **'From the channel rule'**
  String get entryTeamsInherited;

  /// No description provided for @entryTeamsExplicit.
  ///
  /// In en, this message translates to:
  /// **'Set here'**
  String get entryTeamsExplicit;

  /// No description provided for @entryTeamsInheritHint.
  ///
  /// In en, this message translates to:
  /// **'Follows the channel\'s rule, or the system team when no rule covers it.'**
  String get entryTeamsInheritHint;

  /// No description provided for @entryTeamsSaved.
  ///
  /// In en, this message translates to:
  /// **'Entry team updated'**
  String get entryTeamsSaved;

  /// No description provided for @entryTeamsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the entry team.'**
  String get entryTeamsSaveFailed;

  /// No description provided for @entryTeamsNoConnections.
  ///
  /// In en, this message translates to:
  /// **'No connected accounts yet.'**
  String get entryTeamsNoConnections;

  /// No description provided for @entryTeamsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the incoming routing.'**
  String get entryTeamsLoadFailed;

  /// No description provided for @entryTeamsRoutableNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody can be assigned work in this team'**
  String get entryTeamsRoutableNone;

  /// No description provided for @entryTeamsSystemTeamNote.
  ///
  /// In en, this message translates to:
  /// **'System team — every eligible employee'**
  String get entryTeamsSystemTeamNote;

  /// No description provided for @entryTeamsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Incoming routing isn\'t available for your account.'**
  String get entryTeamsNotAvailable;

  /// No description provided for @entryTeamsForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to change incoming routing.'**
  String get entryTeamsForbidden;

  /// No description provided for @teamIncomingLabel.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get teamIncomingLabel;

  /// No description provided for @teamIncomingAccountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{channel} account: {account}'**
  String teamIncomingAccountSemantics(String channel, String account);

  /// No description provided for @teamIncomingMoreSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more account} other{{count} more accounts}}'**
  String teamIncomingMoreSemantics(int count);

  /// No description provided for @entryTeamsReceivingTeams.
  ///
  /// In en, this message translates to:
  /// **'Receiving teams'**
  String get entryTeamsReceivingTeams;

  /// No description provided for @entryTeamsTeamCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 team} other{{count} teams}}'**
  String entryTeamsTeamCount(int count);

  /// No description provided for @entryTeamsPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 team will receive new conversations} other{{count} teams will receive new conversations}}'**
  String entryTeamsPendingCount(int count);

  /// No description provided for @entryTeamsInheritedCaption.
  ///
  /// In en, this message translates to:
  /// **'Chosen by the channel\'s rule. Pick teams here to set this account\'s own.'**
  String get entryTeamsInheritedCaption;

  /// No description provided for @entryTeamsInheritedChip.
  ///
  /// In en, this message translates to:
  /// **'{team} — from the channel rule'**
  String entryTeamsInheritedChip(String team);

  /// No description provided for @entryTeamsSelectedChip.
  ///
  /// In en, this message translates to:
  /// **'{team} — receives new conversations'**
  String entryTeamsSelectedChip(String team);

  /// No description provided for @customStatesSection.
  ///
  /// In en, this message translates to:
  /// **'Custom states'**
  String get customStatesSection;

  /// No description provided for @customStateCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create custom state'**
  String get customStateCreateAction;

  /// No description provided for @customStateCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New conversation state'**
  String get customStateCreateTitle;

  /// No description provided for @customStateCreateBody.
  ///
  /// In en, this message translates to:
  /// **'A word your team uses for this kind of conversation.'**
  String get customStateCreateBody;

  /// No description provided for @customStateName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customStateName;

  /// No description provided for @customStateNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the state a name.'**
  String get customStateNameRequired;

  /// No description provided for @customStateBaseStatus.
  ///
  /// In en, this message translates to:
  /// **'Behaves as'**
  String get customStateBaseStatus;

  /// No description provided for @customStateBaseStatusHint.
  ///
  /// In en, this message translates to:
  /// **'The built-in status this state stands for. It decides what the system does — SLAs, inbox counts, routing — and cannot be changed afterwards.'**
  String get customStateBaseStatusHint;

  /// No description provided for @customStateColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get customStateColor;

  /// No description provided for @customStateColorOption.
  ///
  /// In en, this message translates to:
  /// **'Colour {color}'**
  String customStateColorOption(String color);

  /// No description provided for @customStatePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get customStatePreview;

  /// No description provided for @customStatePreviewPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your state'**
  String get customStatePreviewPlaceholder;

  /// No description provided for @customStateCreate.
  ///
  /// In en, this message translates to:
  /// **'Create and apply'**
  String get customStateCreate;

  /// No description provided for @customStateCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get customStateCreating;

  /// No description provided for @customStateCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'The state could not be created.'**
  String get customStateCreateFailed;

  /// No description provided for @customStateManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get customStateManage;

  /// No description provided for @customStateManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation states'**
  String get customStateManageTitle;

  /// No description provided for @customStateManageBody.
  ///
  /// In en, this message translates to:
  /// **'Your own words for where a conversation stands. Each one sits over a built-in status, which is what the rest of the system keeps reading.'**
  String get customStateManageBody;

  /// No description provided for @customStatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom states yet.'**
  String get customStatesEmpty;

  /// No description provided for @customStateEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit state'**
  String get customStateEditTitle;

  /// No description provided for @customStateEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get customStateEditAction;

  /// No description provided for @customStateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get customStateSaved;

  /// No description provided for @customStateUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'That change could not be saved.'**
  String get customStateUpdateFailed;

  /// No description provided for @customStateArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get customStateArchive;

  /// No description provided for @customStateArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive “{label}”?'**
  String customStateArchiveTitle(String label);

  /// No description provided for @customStateArchiveExplained.
  ///
  /// In en, this message translates to:
  /// **'Archiving keeps the state on the conversations already in it and stops it being offered for new ones.'**
  String get customStateArchiveExplained;

  /// No description provided for @customStateArchived.
  ///
  /// In en, this message translates to:
  /// **'State archived.'**
  String get customStateArchived;

  /// No description provided for @customStateInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not in use} =1{1 conversation} other{{count} conversations}}'**
  String customStateInUse(int count);

  /// No description provided for @customStatesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the custom states.'**
  String get customStatesLoadFailed;

  /// No description provided for @customStateForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to manage conversation states.'**
  String get customStateForbidden;

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search customers by name or phone'**
  String get customersSearchHint;

  /// No description provided for @customersSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get customersSearchClear;

  /// No description provided for @lifecycleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get lifecycleUnknown;

  /// No description provided for @lifecycleNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get lifecycleNewCustomer;

  /// No description provided for @lifecycleProspect.
  ///
  /// In en, this message translates to:
  /// **'Prospect'**
  String get lifecycleProspect;

  /// No description provided for @lifecycleExistingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Existing customer'**
  String get lifecycleExistingCustomer;

  /// No description provided for @lifecycleRepeatBuyer.
  ///
  /// In en, this message translates to:
  /// **'Repeat buyer'**
  String get lifecycleRepeatBuyer;

  /// No description provided for @customerQuickCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get customerQuickCopy;

  /// No description provided for @customerQuickEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get customerQuickEdit;

  /// No description provided for @customerSectionBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic information'**
  String get customerSectionBasic;

  /// No description provided for @customerSectionChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get customerSectionChannels;

  /// No description provided for @customerSectionInsights.
  ///
  /// In en, this message translates to:
  /// **'Customer insights'**
  String get customerSectionInsights;

  /// No description provided for @customerSectionPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases & orders'**
  String get customerSectionPurchases;

  /// No description provided for @customerSectionConversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get customerSectionConversations;

  /// No description provided for @customerNoContactDetails.
  ///
  /// In en, this message translates to:
  /// **'No contact details yet.'**
  String get customerNoContactDetails;

  /// No description provided for @moreTabTeamMarkers.
  ///
  /// In en, this message translates to:
  /// **'Team markers'**
  String get moreTabTeamMarkers;

  /// No description provided for @statesLifecycleNote.
  ///
  /// In en, this message translates to:
  /// **'These change the conversation\'s actual status — whether it is open, waiting or finished.'**
  String get statesLifecycleNote;

  /// No description provided for @statesSystemSection.
  ///
  /// In en, this message translates to:
  /// **'Built-in states'**
  String get statesSystemSection;

  /// No description provided for @statesCustomSection.
  ///
  /// In en, this message translates to:
  /// **'Your states'**
  String get statesCustomSection;

  /// No description provided for @statesAddState.
  ///
  /// In en, this message translates to:
  /// **'Add state'**
  String get statesAddState;

  /// No description provided for @statesShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get statesShowArchived;

  /// No description provided for @statesHideArchived.
  ///
  /// In en, this message translates to:
  /// **'Hide archived'**
  String get statesHideArchived;

  /// No description provided for @statesHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get statesHide;

  /// No description provided for @statesShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get statesShow;

  /// No description provided for @statesHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get statesHidden;

  /// No description provided for @statesRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get statesRename;

  /// No description provided for @statesRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename “{name}”'**
  String statesRenameTitle(String name);

  /// No description provided for @statesDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Default: {name}'**
  String statesDefaultName(String name);

  /// No description provided for @statesRestoreDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Restore default name'**
  String get statesRestoreDefaultName;

  /// No description provided for @statesSystemExplained.
  ///
  /// In en, this message translates to:
  /// **'Hiding a built-in state removes it from the status menus. It keeps working everywhere else — conversations already in it keep it, automations still use it, and reports still count it. One way to finish a conversation and one way to reopen one must stay visible.'**
  String get statesSystemExplained;

  /// No description provided for @statesRenameExplained.
  ///
  /// In en, this message translates to:
  /// **'Renaming a built-in state changes only the word your team reads. The conversation keeps the same underlying status, so SLAs, routing, filters and reports are unaffected, and other organizations keep their own names.'**
  String get statesRenameExplained;

  /// No description provided for @statesRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get statesRestore;

  /// No description provided for @statesArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statesArchived;

  /// No description provided for @statesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom states yet. Create one from a conversation\'s status menu, or here.'**
  String get statesEmpty;

  /// No description provided for @statesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get statesCreate;

  /// No description provided for @statesResolveSection.
  ///
  /// In en, this message translates to:
  /// **'Who may resolve'**
  String get statesResolveSection;

  /// No description provided for @statesResolveBody.
  ///
  /// In en, this message translates to:
  /// **'By default anyone who can change a status may finish a conversation. Choose teams to allow it only for conversations those teams own — it is always the owning team, never the team of whoever is working on it.'**
  String get statesResolveBody;

  /// No description provided for @statesResolveNoRestriction.
  ///
  /// In en, this message translates to:
  /// **'No restriction'**
  String get statesResolveNoRestriction;

  /// No description provided for @statesResolveNoRestrictionBody.
  ///
  /// In en, this message translates to:
  /// **'Every team may finish a conversation, subject to the usual role permissions.'**
  String get statesResolveNoRestrictionBody;

  /// No description provided for @statesResolveRestrictedBody.
  ///
  /// In en, this message translates to:
  /// **'Only conversations owned by the selected teams can be resolved or closed. Reopening is never restricted, and conversations with no owning team are unaffected.'**
  String get statesResolveRestrictedBody;

  /// No description provided for @statesResolveGlobalTeam.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get statesResolveGlobalTeam;

  /// No description provided for @statesResolveArchivedTeam.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statesResolveArchivedTeam;

  /// No description provided for @statesResolveClear.
  ///
  /// In en, this message translates to:
  /// **'Remove restriction'**
  String get statesResolveClear;

  /// No description provided for @markersShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get markersShowArchived;

  /// No description provided for @markersHideArchived.
  ///
  /// In en, this message translates to:
  /// **'Hide archived'**
  String get markersHideArchived;

  /// No description provided for @markersArchivedNote.
  ///
  /// In en, this message translates to:
  /// **'Archived markers stay on the conversations wearing them and stay in the history. They are not offered for new conversations, and the name is free to use again.'**
  String get markersArchivedNote;

  /// No description provided for @markersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No markers yet.'**
  String get markersEmpty;

  /// No description provided for @markersEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add one to let a team classify the conversations it works on.'**
  String get markersEmptyHint;

  /// No description provided for @markersPrimaryBadge.
  ///
  /// In en, this message translates to:
  /// **'Main button'**
  String get markersPrimaryBadge;

  /// No description provided for @markersInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 conversation} other{{count} conversations}}'**
  String markersInUse(int count);

  /// No description provided for @markersInUseNone.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get markersInUseNone;

  /// No description provided for @markersCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New marker'**
  String get markersCreateTitle;

  /// No description provided for @markersCreateBody.
  ///
  /// In en, this message translates to:
  /// **'A word one of your teams uses to classify a conversation.'**
  String get markersCreateBody;

  /// No description provided for @markersEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit marker'**
  String get markersEditTitle;

  /// No description provided for @markersNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Sale completed'**
  String get markersNamePlaceholder;

  /// No description provided for @markersNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the marker a name.'**
  String get markersNameRequired;

  /// No description provided for @markersScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Who uses it'**
  String get markersScopeLabel;

  /// No description provided for @markersScopeTeam.
  ///
  /// In en, this message translates to:
  /// **'One team'**
  String get markersScopeTeam;

  /// No description provided for @markersTeamRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a team.'**
  String get markersTeamRequired;

  /// No description provided for @markersTeamPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a team'**
  String get markersTeamPlaceholder;

  /// No description provided for @markersPrimaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Show as the main conversation button for this team'**
  String get markersPrimaryLabel;

  /// No description provided for @markersPrimaryLabelGlobal.
  ///
  /// In en, this message translates to:
  /// **'Use as the default conversation button'**
  String get markersPrimaryLabelGlobal;

  /// No description provided for @markersPrimaryHint.
  ///
  /// In en, this message translates to:
  /// **'One per team. Choosing a new one replaces the current main button for that team.'**
  String get markersPrimaryHint;

  /// No description provided for @markersCreated.
  ///
  /// In en, this message translates to:
  /// **'Marker added.'**
  String get markersCreated;

  /// No description provided for @markersUpdated.
  ///
  /// In en, this message translates to:
  /// **'Marker saved.'**
  String get markersUpdated;

  /// No description provided for @markersArchivedToast.
  ///
  /// In en, this message translates to:
  /// **'Marker archived.'**
  String get markersArchivedToast;

  /// No description provided for @markersRestoredToast.
  ///
  /// In en, this message translates to:
  /// **'Marker restored.'**
  String get markersRestoredToast;

  /// No description provided for @markersNoTeamsForScope.
  ///
  /// In en, this message translates to:
  /// **'No active teams yet.'**
  String get markersNoTeamsForScope;

  /// No description provided for @teamWorkflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Team workflow'**
  String get teamWorkflowTitle;

  /// No description provided for @teamWorkflowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Built from recorded team ownership, never from who owns a conversation today. Each figure counts the conversations a team was given in this window.'**
  String get teamWorkflowSubtitle;

  /// No description provided for @teamWorkflowCoverageComplete.
  ///
  /// In en, this message translates to:
  /// **'Every conversation in this window has a recorded team.'**
  String get teamWorkflowCoverageComplete;

  /// No description provided for @teamWorkflowCoveragePartial.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} conversations in this window have no recorded team. They are reported as {label} rather than assigned to anybody.'**
  String teamWorkflowCoveragePartial(int count, int total, String label);

  /// No description provided for @teamWorkflowHistoryFrom.
  ///
  /// In en, this message translates to:
  /// **'Team history starts {date}.'**
  String teamWorkflowHistoryFrom(String date);

  /// No description provided for @teamWorkflowNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No team ownership has been recorded yet, so there is nothing to report.'**
  String get teamWorkflowNoHistory;

  /// No description provided for @teamWorkflowEmpty.
  ///
  /// In en, this message translates to:
  /// **'No team activity in this window.'**
  String get teamWorkflowEmpty;

  /// No description provided for @teamWorkflowTeamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Team performance'**
  String get teamWorkflowTeamsTitle;

  /// No description provided for @teamWorkflowReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get teamWorkflowReceived;

  /// No description provided for @teamWorkflowReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied'**
  String get teamWorkflowReplied;

  /// No description provided for @teamWorkflowResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get teamWorkflowResolved;

  /// No description provided for @teamWorkflowMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get teamWorkflowMarked;

  /// No description provided for @teamWorkflowTransferredAway.
  ///
  /// In en, this message translates to:
  /// **'Handed on'**
  String get teamWorkflowTransferredAway;

  /// No description provided for @teamWorkflowCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get teamWorkflowCustomers;

  /// No description provided for @teamWorkflowChannels.
  ///
  /// In en, this message translates to:
  /// **'Channel to team'**
  String get teamWorkflowChannels;

  /// No description provided for @teamWorkflowChannelsHint.
  ///
  /// In en, this message translates to:
  /// **'Where each channel\'s conversations entered the workflow.'**
  String get teamWorkflowChannelsHint;

  /// No description provided for @teamWorkflowMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers used'**
  String get teamWorkflowMarkers;

  /// No description provided for @teamWorkflowMarkersHint.
  ///
  /// In en, this message translates to:
  /// **'Grouped by the label recorded at the time, so renaming a marker does not rewrite the past.'**
  String get teamWorkflowMarkersHint;

  /// No description provided for @teamWorkflowMarkerApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Applied once} other{Applied {count} times}}'**
  String teamWorkflowMarkerApplied(int count);

  /// No description provided for @teamWorkflowTransitions.
  ///
  /// In en, this message translates to:
  /// **'Handoffs between teams'**
  String get teamWorkflowTransitions;

  /// No description provided for @teamWorkflowTransitionSemantics.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}: {count}'**
  String teamWorkflowTransitionSemantics(String from, String to, int count);

  /// No description provided for @teamWorkflowResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get teamWorkflowResolution;

  /// No description provided for @teamWorkflowUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get teamWorkflowUndone;

  /// No description provided for @teamWorkflowReopened.
  ///
  /// In en, this message translates to:
  /// **'Reopened'**
  String get teamWorkflowReopened;

  /// No description provided for @teamWorkflowResolutionHint.
  ///
  /// In en, this message translates to:
  /// **'Undone and reopened are counted separately: one says the resolve was a mistake, the other that the customer came back.'**
  String get teamWorkflowResolutionHint;

  /// No description provided for @teamWorkflowNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in this window.'**
  String get teamWorkflowNothingRecorded;

  /// No description provided for @loginDeviceLimitReachedError.
  ///
  /// In en, this message translates to:
  /// **'This account has reached its authorized device limit. Please contact your administrator to authorize another device or revoke an existing device.'**
  String get loginDeviceLimitReachedError;

  /// No description provided for @receivedBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Received breakdown'**
  String get receivedBreakdownTitle;

  /// No description provided for @receivedBreakdownFor.
  ///
  /// In en, this message translates to:
  /// **'Received breakdown for {name}: {n}'**
  String receivedBreakdownFor(String name, String n);

  /// No description provided for @receivedBreakdownStill.
  ///
  /// In en, this message translates to:
  /// **'Still assigned to employee'**
  String get receivedBreakdownStill;

  /// No description provided for @receivedBreakdownElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Reassigned to another employee'**
  String get receivedBreakdownElsewhere;

  /// No description provided for @receivedBreakdownUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Currently unassigned'**
  String get receivedBreakdownUnassigned;

  /// No description provided for @receivedBreakdownTotal.
  ///
  /// In en, this message translates to:
  /// **'Received in this period'**
  String get receivedBreakdownTotal;

  /// No description provided for @receivedBreakdownHint.
  ///
  /// In en, this message translates to:
  /// **'Received is a count of hand-overs during the selected period, so some of them may no longer be in this employee\'s inbox.'**
  String get receivedBreakdownHint;

  /// No description provided for @repliedBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Received & reply breakdown'**
  String get repliedBreakdownTitle;

  /// No description provided for @repliedBreakdownFor.
  ///
  /// In en, this message translates to:
  /// **'Received and reply breakdown for {name}: {n} replied'**
  String repliedBreakdownFor(String name, String n);

  /// No description provided for @repliedBreakdownOutOf.
  ///
  /// In en, this message translates to:
  /// **'Out of {n} received conversations:'**
  String repliedBreakdownOutOf(String n);

  /// No description provided for @repliedBreakdownPersonally.
  ///
  /// In en, this message translates to:
  /// **'Personally replied by employee'**
  String get repliedBreakdownPersonally;

  /// No description provided for @repliedBreakdownOfUnreplied.
  ///
  /// In en, this message translates to:
  /// **'Of those not personally replied to:'**
  String get repliedBreakdownOfUnreplied;

  /// No description provided for @repliedBreakdownNeedsTheirReply.
  ///
  /// In en, this message translates to:
  /// **'Still needs their reply'**
  String get repliedBreakdownNeedsTheirReply;

  /// No description provided for @repliedBreakdownElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Reassigned to another employee'**
  String get repliedBreakdownElsewhere;

  /// No description provided for @repliedBreakdownUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Currently unassigned'**
  String get repliedBreakdownUnassigned;

  /// No description provided for @repliedBreakdownExpired.
  ///
  /// In en, this message translates to:
  /// **'Reply window expired'**
  String get repliedBreakdownExpired;

  /// No description provided for @repliedBreakdownHandled.
  ///
  /// In en, this message translates to:
  /// **'Handled without their reply'**
  String get repliedBreakdownHandled;

  /// No description provided for @repliedBreakdownHandledAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'marked as needing no reply'**
  String get repliedBreakdownHandledAcknowledged;

  /// No description provided for @repliedBreakdownHandledReplied.
  ///
  /// In en, this message translates to:
  /// **'a reply was already sent'**
  String get repliedBreakdownHandledReplied;

  /// No description provided for @repliedBreakdownHandledClosed.
  ///
  /// In en, this message translates to:
  /// **'closed, or nothing was waiting'**
  String get repliedBreakdownHandledClosed;

  /// No description provided for @repliedBreakdownLiveNow.
  ///
  /// In en, this message translates to:
  /// **'Currently needing a reply now within this cohort'**
  String get repliedBreakdownLiveNow;

  /// No description provided for @repliedBreakdownLiveHint.
  ///
  /// In en, this message translates to:
  /// **'A live count, so it can include conversations the employee already replied to once — the customer has written again since.'**
  String get repliedBreakdownLiveHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
