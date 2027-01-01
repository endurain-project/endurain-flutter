import 'package:endurain/app.dart';
import 'package:endurain/app/app_services.dart';
import 'package:endurain/app/widgets/app_bottom_nav.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/features/auth/screens/login_screen.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive_text_form_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Drives the real [App] through its screens, as a user would.
///
/// `pumpAndSettle` is avoided throughout: it never settles while the map
/// animates.
class AppDriver {
  AppDriver(this.tester, this.services);

  final WidgetTester tester;
  final AppServices services;

  /// The app's texts, resolved below `Localizations`; the root [App] element
  /// sits above it.
  AppLocalizations get l10n =>
      AppLocalizations.of(tester.element(find.byType(AppBottomNav).first))!;

  /// Opens the app, which starts signed out in guest mode on the home shell.
  Future<void> open() async {
    _answerNotificationPrompt();
    await tester.pumpWidget(App(services: services));
    await pumpUntil(find.byType(AppBottomNav));
  }

  /// Signs in through Settings to the server at [address].
  Future<void> signIn(String address) async {
    final l10n = this.l10n;
    await openTab(l10n.settingsTab);
    await tapText(l10n.signInConnectServer);
    await pumpUntil(find.byType(AdaptiveTextFormField));
    // The login route is still sliding in on iOS; taps would miss until it
    // lands.
    await tester.pump(const Duration(seconds: 1));

    // Server step: the fake server speaks plain HTTP, so switch the protocol.
    await _selectHttp();
    await tester.enterText(find.byType(AdaptiveTextFormField), address);
    await tester.tap(find.text(l10n.next));
    await tapText(l10n.warnHttpServerUrlConfirm);

    // Credentials step. The screen title is also "Login", so wait for an
    // element only this step shows.
    await pumpUntil(find.text(l10n.showPassword));
    final fields = find.byType(AdaptiveTextFormField);
    await tester.enterText(fields.at(0), 'athlete');
    await tester.enterText(fields.at(1), 'correct-horse');
    // Submit from the keyboard, as a user would. With the keyboard up on a
    // fresh install the Login button can be scrolled out of the widget tree, so
    // tapping it is unreliable. The password field's "done" action runs login.
    await tester.testTextInput.receiveAction(TextInputAction.done);

    // The login screen is replaced by the signed-in shell. Wait for the screen
    // itself, not its fields: the form is swapped for a spinner as soon as
    // login starts, long before the session has been stored.
    await pumpUntil(find.byType(LoginScreen), present: false);
  }

  Future<void> openTab(String label) => tapText(label);

  /// Waits for [text] and taps where it was last shown.
  Future<void> tapText(String text) async {
    await pumpUntil(find.text(text).hitTestable());
    await tester.tap(find.text(text).hitTestable().last);
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Pumps frames until [finder] is (or, with [present] false, is no longer)
  /// found.
  Future<void> pumpUntil(Finder finder, {bool present = true}) => pumpUntilTrue(
    () => finder.evaluate().isNotEmpty == present,
    '$finder to be ${present ? 'shown' : 'hidden'}',
  );

  /// Pumps frames until [condition] holds; [description] names it on failure.
  Future<void> pumpUntilTrue(
    bool Function() condition,
    String description, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        throw TestFailure('Timed out waiting for $description');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> _selectHttp() async {
    // iOS shows both protocols in a segmented control. Elsewhere only the
    // selected protocol is visible until the dropdown is opened. Matching by
    // text avoids depending on the dropdown's widget type, which comes from the
    // `material_ui` package rather than `flutter/material.dart`.
    //
    // After an earlier sign-in the screen starts with that server's protocol,
    // so HTTP may already be the one shown; tapping it would open the menu.
    if (find.text('HTTPS').evaluate().isEmpty) {
      return;
    }
    if (find.text('HTTP').evaluate().isEmpty) {
      await tester.tap(find.text('HTTPS'));
      await tester.pump(const Duration(milliseconds: 500));
    }
    // An open dropdown also lists the selected value; take the menu's item.
    await tester.tap(find.text('HTTP').last);
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Declines the system's notification prompt before the first recording. A
  /// test cannot tap it, and no simulator command answers it. Every other
  /// recorder call reaches the native side.
  void _answerNotificationPrompt() {
    const codec = StandardMethodCodec();
    const channel = NativeActivityRecorderChannelContract.methodChannelName;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler(channel, (message) async {
      final call = codec.decodeMethodCall(message);
      if (call.method ==
          NativeActivityRecorderChannelContract.requestNotificationPermission) {
        return codec.encodeSuccessEnvelope(false);
      }
      return messenger.delegate.send(channel, message);
    });
    addTearDown(() => messenger.setMockMessageHandler(channel, null));
  }
}
