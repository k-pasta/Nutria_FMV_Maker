import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('the order: as written, media/<name>, <name>, the absolute path', () {
    expect(fmvMediaCandidates('clips/a.mp4', r'C:\s'), [
      r'C:\s\clips\a.mp4',
      r'C:\s\media\a.mp4',
      r'C:\s\a.mp4',
    ]);
    expect(fmvMediaCandidates(r'D:\old\b.mp4', r'C:\s'), [
      r'C:\s\media\b.mp4',
      r'C:\s\b.mp4',
      r'D:\old\b.mp4',
    ]);
  });

  test('separators, dots and roots', () {
    expect(fmvMediaCandidates(r'..\x\c.mp4', '/home/me/story/').first,
        '/home/me/x/c.mp4');
    expect(fmvMediaCandidates('./c.mp4', r'\server\share').first,
        r'\server\share\c.mp4');
    expect(fmvMediaCandidates('/abs/c.mp4', '/s').last, '/abs/c.mp4');
  });
}
