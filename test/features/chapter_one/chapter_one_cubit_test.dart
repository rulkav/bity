import 'package:flutter_bloc_project_starter/features/chapter_one/chapter_one.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chapter saves the terminal checkpoint', () async {
    final InMemoryChapterOneRepository repository =
        InMemoryChapterOneRepository();
    final ChapterOneCubit cubit = ChapterOneCubit(repository);
    await cubit.load();
    cubit.startTerminal();
    cubit.showTerminalPuzzle();
    expect(await cubit.submitEqualityAnswer(7), isTrue);
    expect(cubit.state.stage, ChapterStage.searchReady);
    expect(repository.data.stage, ChapterStage.searchReady);
    await cubit.close();
  });
}
