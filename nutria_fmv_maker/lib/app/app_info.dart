// Version and links shown in the About window and Help menu.

const kAppName = 'Nutria FMV Maker';
const kAppVersion = '0.3';
const kAppVersionSuffix = '-alpha';

final kGitHubUrl = Uri.parse('https://github.com/k-pasta/Nutria_FMV_Maker');
final kDocumentationUrl = Uri.parse('https://nutria.rigascg.com/docs/');

/// The pages of the documentation the Maker links to: each area of the
/// window has one, opened from the end of its right-click menu.
enum DocPage {
  menuBar('maker/menu-bar/'),
  storyGraph('maker/story-graph/'),
  screenDesigner('maker/screen-designer/'),
  graphInspector('maker/inspector/'),
  designerInspector('maker/screen-designer/inspector/'),
  importedMedia('maker/sections/imported-media/'),
  variables('maker/sections/variables/'),
  music('maker/sections/music/'),
  project('maker/sections/project/'),
  defaults('maker/sections/defaults/'),
  preferences('maker/sections/preferences/'),
  design('maker/sections/design/'),
  statusBar('maker/status-bar/'),
  exporting('maker/exporting/');

  const DocPage(this.path);

  /// Where the page is, under [kDocumentationUrl].
  final String path;

  Uri get url => kDocumentationUrl.resolve(path);
}
