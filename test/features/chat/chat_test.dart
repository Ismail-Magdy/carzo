import 'dart:async';

import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/features/chat/data/models/chat_message.dart';
import 'package:carzo/features/chat/data/repos/chat_repo.dart';
import 'package:carzo/features/chat/manager/chat_cubit.dart';
import 'package:carzo/features/chat/manager/chat_state.dart';
import 'package:carzo/features/chat/presentation/screens/chat_screen.dart';
import 'package:carzo/features/chat/presentation/screens/help_support_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers with [reply] (or [error]); [gate] holds the answer back.
class _FakeChatRepo extends ChatRepo {
  _FakeChatRepo() : super(null);

  final String reply = 'Hello there! How can I help you today?';
  String? error;
  Completer<void>? gate;
  final List<(List<ChatMessage>, String)> calls = [];

  @override
  Future<ApiResult<String>> sendMessage(
    List<ChatMessage> history,
    String text,
  ) async {
    calls.add((history, text));
    await gate?.future;
    return error == null
        ? ApiResult.success(reply)
        : ApiResult.failure(ApiErrorModel(message: error));
  }
}

Widget _app(Widget home, {Route<dynamic>? Function(RouteSettings)? routes}) =>
    ScreenUtilInit(
      designSize: const Size(366, 815),
      builder: (_, _) => MaterialApp(home: home, onGenerateRoute: routes),
    );

void main() {
  group('ChatRepo', () {
    test('without a key it explains the chat is not set up', () async {
      final repo = ChatRepo(null);

      final result = await repo.sendMessage(const [], 'Hello');

      expect(repo.isConfigured, isFalse);
      expect(
        result.when(success: (_) => null, failure: (e) => e.message),
        ChatRepo.notConfiguredMessage,
      );
    });

    test('the test build has no key compiled in', () {
      expect(ChatRepo.fromEnvironment().isConfigured, isFalse);
    });
  });

  group('ChatCubit', () {
    test('adds the message, waits, then adds the reply', () async {
      final repo = _FakeChatRepo()..gate = Completer<void>();
      final cubit = ChatCubit(repo);

      final sending = cubit.send('  Hello. ');
      expect(cubit.state.isSending, isTrue);
      expect(cubit.state.messages, [
        const ChatMessage(text: 'Hello.', isUser: true),
      ]);

      repo.gate!.complete();
      await sending;

      expect(cubit.state.isSending, isFalse);
      expect(cubit.state.messages.last.text, repo.reply);
      expect(cubit.state.messages.last.isUser, isFalse);
    });

    test('earlier messages are sent as history', () async {
      final repo = _FakeChatRepo();
      final cubit = ChatCubit(repo);

      await cubit.send('Hello.');
      await cubit.send('Compare BMW X1 and X3');

      final (history, text) = repo.calls.last;
      expect(text, 'Compare BMW X1 and X3');
      expect(history.map((m) => m.isUser), [true, false]);
    });

    test('a failure becomes an error bubble', () async {
      final repo = _FakeChatRepo()..error = 'Sorry, something went wrong.';
      final cubit = ChatCubit(repo);

      await cubit.send('Hello.');

      final last = cubit.state.messages.last;
      expect(last.isError, isTrue);
      expect(last.text, 'Sorry, something went wrong.');
    });

    test('blank messages and taps while waiting are ignored', () async {
      final repo = _FakeChatRepo()..gate = Completer<void>();
      final cubit = ChatCubit(repo);

      await cubit.send('   ');
      expect(cubit.state, const ChatState());

      final first = cubit.send('Hello.');
      await cubit.send('Again');
      repo.gate!.complete();
      await first;

      expect(repo.calls, hasLength(1));
    });
  });

  group('ChatScreen', () {
    testWidgets('shows both options; Help Support Chat opens the chat', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final opened = <String?>[];

      await tester.pumpWidget(
        _app(
          const ChatScreen(),
          routes: (settings) {
            opened.add(settings.name);
            return MaterialPageRoute(builder: (_) => const SizedBox());
          },
        ),
      );

      expect(find.text('Help Support Chat'), findsOneWidget);
      expect(find.text('Customer Service Center'), findsOneWidget);

      await tester.tap(find.text('Help Support Chat'));
      await tester.pumpAndSettle();
      expect(opened, [Routes.helpSupportChatScreen]);
    });
  });

  group('HelpSupportChatScreen', () {
    Future<_FakeChatRepo> pumpChat(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1098, 2445);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final repo = _FakeChatRepo()..gate = Completer<void>();
      final cubit = ChatCubit(repo);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: const HelpSupportChatScreen(),
          ),
        ),
      );
      return repo;
    }

    testWidgets('sending shows the bubble, a spinner, then the reply', (
      tester,
    ) async {
      final repo = await pumpChat(tester);

      expect(find.text('Write your message...'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Hello.');
      await tester.tap(find.byTooltip('Send'));
      await tester.pump();

      expect(find.text('Hello.'), findsOneWidget);
      expect(find.byKey(const Key('chat_sending')), findsOneWidget);
      // The field is cleared for the next message.
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );

      repo.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.text(repo.reply), findsOneWidget);
      expect(find.byKey(const Key('chat_sending')), findsNothing);
    });

    testWidgets('the keyboard send action sends too', (tester) async {
      final repo = await pumpChat(tester);
      repo.gate!.complete();

      await tester.enterText(find.byType(TextField), 'Hi');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(repo.calls.single.$2, 'Hi');
    });
  });
}
