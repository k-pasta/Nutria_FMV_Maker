// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get boardImportedMedia => 'Médias Importés';

  @override
  String get libraryLargeThumbnails => 'Grandes miniatures';

  @override
  String get libraryThumbnails => 'Miniatures moyennes';

  @override
  String get librarySmallThumbnails => 'Petites miniatures';

  @override
  String get libraryListWithThumbnails => 'Liste avec miniatures';

  @override
  String get libraryList => 'Liste';

  @override
  String get librarySortDateAdded => 'Trier par date d’ajout';

  @override
  String get librarySortName => 'Trier par nom';

  @override
  String get librarySortType => 'Trier par type';

  @override
  String get libraryGroupNone => 'Ne pas grouper';

  @override
  String get libraryGroupKind => 'Grouper par genre';

  @override
  String get libraryGroupFileType => 'Grouper par type de fichier';

  @override
  String get fileLocateMissing => 'Localiser les fichiers manquants…';

  @override
  String get fileImportTwine => 'Importer une histoire Twine… (bêta)';

  @override
  String get twineNotImported => 'Non importé (à vérifier) :';

  @override
  String twineMissingPassage(String passage) {
    return 'Un lien vers « $passage », un passage que l’histoire n’a pas';
  }

  @override
  String get notifyTwineNotAStory =>
      'Ce fichier n’est pas une histoire Twine (Twee, ou HTML publié par Twine).';

  @override
  String notifyTwineImported(int count) {
    return '$count passages importés.';
  }

  @override
  String notifyTwineImportedNotes(int count, int notes) {
    return '$count passages importés ; $notes éléments n’ont pas été compris (voir les commentaires sur les nœuds).';
  }

  @override
  String get mediaFindMissing => 'Trouver le fichier manquant…';

  @override
  String get mediaReplace => 'Remplacer…';

  @override
  String tooltipMissingFile(String path) {
    return 'Introuvable : $path';
  }

  @override
  String get missingFilesTitle => 'Fichiers manquants';

  @override
  String get missingFilesMessage =>
      'Ces fichiers sont introuvables. Ils ont peut-être été déplacés ou renommés.';

  @override
  String get missingFilesNone => 'Tous les fichiers ont été trouvés.';

  @override
  String get missingFilesLocate => 'Chercher dans un dossier…';

  @override
  String notifyLocatedFiles(int found, int total) {
    return '$found fichiers manquants sur $total trouvés';
  }

  @override
  String get notifyNoMissingFiles => 'Aucun fichier ne manque';

  @override
  String notifyFileNameDiffers(String name) {
    return 'Le fichier choisi porte un autre nom : $name';
  }

  @override
  String get mediaUnlinkSubtitles => 'Délier les sous-titres';

  @override
  String tooltipHasSubtitles(String name) {
    return 'Sous-titres : $name';
  }

  @override
  String notifySubtitlesLonger(String time) {
    return 'Les sous-titres continuent $time après la fin de la vidéo';
  }

  @override
  String previewLinkedTo(String name) {
    return 'Liés à $name';
  }

  @override
  String get previewUnreadable => 'Ce fichier est illisible.';

  @override
  String get previewNoCues =>
      'Aucun sous-titre n’a été trouvé dans ce fichier.';

  @override
  String get previewFontSample =>
      'Portez ce vieux whisky au juge blond qui fume';

  @override
  String get prefAutoLinkSubtitles => 'Lier les sous-titres par nom';

  @override
  String get mediaKindVideo => 'Vidéos';

  @override
  String get mediaKindAudio => 'Audio';

  @override
  String get mediaKindImage => 'Images';

  @override
  String get mediaKindSubtitle => 'Sous-titres';

  @override
  String get mediaKindFont => 'Polices';

  @override
  String get boardPreferences => 'Préférences';

  @override
  String get boardProjectSettings => 'Valeurs par défaut';

  @override
  String get boardProject => 'Projet';

  @override
  String get projectInformation => 'Informations';

  @override
  String get projectLanguages => 'Langues';

  @override
  String get projectAddLanguage => 'Ajouter une langue…';

  @override
  String get projectMainLanguage => 'Principale';

  @override
  String get projectMakeMain => 'Définir comme langue principale';

  @override
  String get projectRemoveLanguage => 'Retirer cette langue';

  @override
  String get projectLanguagesNote =>
      'La première est la langue principale. S\'il y en a plusieurs, lier des sous-titres demande leur langue.';

  @override
  String get projectIcon => 'Icône du jeu';

  @override
  String get projectIconNone => 'L\'icône de Nutria';

  @override
  String get projectIconNote =>
      'L\'icône de l\'histoire exportée comme jeu. Les images carrées rendent le mieux.';

  @override
  String get projectVoting => 'Vote du public';

  @override
  String get votingAllow => 'Vote depuis les téléphones';

  @override
  String get votingNote =>
      'Le Player ouvre une salle sur internet ; le public la rejoint avec un code ou un QR code et vote sur les réponses depuis ses téléphones. L\'hôte est la personne qui lance l\'histoire sur l\'ordinateur.';

  @override
  String get votingWait => 'Laisser le temps de voter';

  @override
  String get votingWaitNote =>
      'Pas de minuteur : chaque vidéo à réponses attend à sa fin que la réponse soit décidée.';

  @override
  String get votingDecision => 'Décision';

  @override
  String get votingDecisionEveryone => 'Quand tous ont voté';

  @override
  String get votingDecisionHost => 'L\'hôte choisit';

  @override
  String get votingDecisionHostEnds => 'Quand l\'hôte y met fin';

  @override
  String get votingDecisionNoteEveryone =>
      'La réponse la plus votée est prise dès que tous les téléphones de la salle ont voté (ou à la fin du temps). L\'hôte peut toujours choisir.';

  @override
  String get votingDecisionNoteHost =>
      'Les votes s\'affichent sur les réponses ; l\'hôte choisit la réponse.';

  @override
  String get votingDecisionNoteHostEnds =>
      'L\'hôte termine chaque vote (Entrée, ou le bouton à l\'écran) ; la réponse la plus votée est prise.';

  @override
  String get votingTies => 'Égalités réglées par';

  @override
  String get votingTiesAutomatic => 'Réponse par défaut';

  @override
  String get votingTiesHost => 'L\'hôte';

  @override
  String get votingTiesNote =>
      'Une égalité (ou un vote sans votant) va à la sélection par défaut du nœud parmi les réponses à égalité, ou l\'hôte en choisit une.';

  @override
  String get projectRemoveIcon => 'Utiliser l\'icône de Nutria';

  @override
  String get projectOverview => 'Aperçu';

  @override
  String get projectProblems => 'Problèmes';

  @override
  String get projectNoProblems =>
      'Aucun dans la partie de l’histoire que l’origine atteint.';

  @override
  String get projectNodes => 'Nœuds';

  @override
  String projectNodeCounts(int total, int main, int inactive) {
    return '$total ($main dans la branche principale, $inactive hors d’atteinte)';
  }

  @override
  String projectWay(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos',
      one: '1 vidéo',
    );
    return '$time · $_temp0';
  }

  @override
  String get issueMissingVideo => 'Pas de vidéo';

  @override
  String get issueUnconnectedChoice => 'Une réponse écrite ne mène nulle part';

  @override
  String get issueInvalidLogic => 'Une logique qui ne peut pas s’exécuter';

  @override
  String get issueSingleChoice =>
      'Une seule réponse (« Autoriser les évidences » est désactivé)';

  @override
  String get nodeUntitled => 'Nœud sans nom';

  @override
  String dialogExportProblems(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problèmes',
      one: 'Un problème',
    );
    return '$_temp0 dans la partie de l’histoire que l’origine atteint :\n$list\n\nExporter quand même ?';
  }

  @override
  String get dialogExportAnyway => 'Exporter quand même';

  @override
  String get exportHow => 'Comment exporter l\'histoire ?';

  @override
  String get exportHelp => 'Les façons d\'exporter, en détail (documentation)';

  @override
  String get exportGameUnavailable => 'Pas inclus dans cette copie du Maker';

  @override
  String docsHelpOn(String area) {
    return 'Aide : $area';
  }

  @override
  String get docsMenuBar => 'Barre de menus';

  @override
  String get docsStoryGraph => 'Graphe de l\'histoire';

  @override
  String get docsScreenDesigner => 'Conception des écrans';

  @override
  String get docsInspector => 'Inspecteur';

  @override
  String get docsStatusBar => 'Barre d\'état';

  @override
  String get docsExporting => 'Exportation';

  @override
  String get exportFolder => '.fmv + médias';

  @override
  String get exportFolderDetail =>
      'Un dossier avec les réglages du projet et tous les médias utilisés';

  @override
  String get exportRelative => '.fmv';

  @override
  String get exportRelativeDetail => 'Les réglages du projet seulement';

  @override
  String get exportBundle => '.fmvpack';

  @override
  String get exportBundleDetail =>
      'Un seul fichier regroupant les réglages du projet et les médias';

  @override
  String get exportGame => '.exe';

  @override
  String get exportGameDetail =>
      'Un dossier avec un lecteur autonome et les médias';

  @override
  String get exportGameNoRuntime =>
      'Cette copie du Maker n\'inclut pas le runtime du Player, à partir duquel les jeux sont faits.';

  @override
  String get exportGameZip => 'Compresser dans un fichier .zip';

  @override
  String notifyGameExported(String name) {
    return 'Jeu exporté : $name';
  }

  @override
  String get notifyGameBrandFailed =>
      'Jeu exporté, mais son icône ou son nom n\'a pas pu être écrit dans son programme';

  @override
  String exportProgress(Object percent) {
    return 'Exportation… $percent %';
  }

  @override
  String notifyExportMissing(Object count) {
    return 'Exporté, mais $count fichiers introuvables ont été laissés de côté';
  }

  @override
  String get editSelectOutsideMain =>
      'Sélectionner les nœuds hors de la branche principale';

  @override
  String get projectFile => 'Fichier';

  @override
  String get projectFilesUsed => 'Fichiers utilisés';

  @override
  String projectFilesSize(int count, String size) {
    return '$count · $size';
  }

  @override
  String projectUnreadable(int count) {
    return '$count des fichiers utilisés sont illisibles : la taille réelle est plus grande.';
  }

  @override
  String get projectShortest => 'Parcours le plus court';

  @override
  String get projectLongest => 'Parcours le plus long';

  @override
  String get projectNoEnding => 'Pas de fin';

  @override
  String get projectLoops => 'Sans limite (boucles)';

  @override
  String get projectReading => 'Lecture…';

  @override
  String get projectLengthNote =>
      'Les parcours comptent les vidéos du début à une fin, pas le temps des choix.';

  @override
  String projectUnknownLengths(int count) {
    return '$count vidéos de durée inconnue comptent pour 0:00.';
  }

  @override
  String get defaultsFirstColor => 'Couleur 1 et couleurs sans les leurs';

  @override
  String defaultsColor(int number) {
    return 'Couleur $number';
  }

  @override
  String tooltipAddColorDefaults(int number) {
    return 'Ajouter des valeurs par défaut pour la couleur $number';
  }

  @override
  String tooltipRemoveColorDefaults(int number) {
    return 'Supprimer les valeurs par défaut de la couleur $number';
  }

  @override
  String get variablesEmpty =>
      'Aucune variable pour l’instant. Ajoutez-en une avec +.';

  @override
  String get variableDefaultName => 'variable';

  @override
  String get variableName => 'Nom';

  @override
  String get variableNameError =>
      'Les noms doivent être uniques, commencer par une lettre, ne contenir que des lettres, chiffres, - et _, et ne pas être un mot des expressions (and, or, is…)';

  @override
  String get variableNameRejected =>
      'Les noms de variables commencent par une lettre et ne contiennent que des lettres, chiffres, - et _';

  @override
  String get variableMin => 'Minimum (vide : sans limite)';

  @override
  String get variableMax => 'Maximum (vide : sans limite)';

  @override
  String get variableInitialValue => 'Valeur initiale';

  @override
  String get variableTypeBool => 'Booléen';

  @override
  String get variableTypeText => 'Texte';

  @override
  String get variableTypeNumber => 'Nombre';

  @override
  String get variableTypeList => 'Liste';

  @override
  String get variableListItems => 'Éléments, séparés par des virgules';

  @override
  String get variableInitialText => 'Texte initial';

  @override
  String get logicTextHint => 'Texte (\$nom affiche une variable)';

  @override
  String get textVariablesHint =>
      'Tapez \$nom dans n\'importe quel texte de l\'histoire (questions, réponses, textes des écrans) pour afficher la valeur d\'une variable ; \$\$ écrit un \$.';

  @override
  String get variableType => 'Type';

  @override
  String get variableTrue => 'Vrai';

  @override
  String get variableFalse => 'Faux';

  @override
  String get tooltipAddVariable => 'Ajouter une variable';

  @override
  String get tooltipDeleteVariable => 'Supprimer la variable';

  @override
  String get boardVariables => 'Variables';

  @override
  String get contextBranchingVideoNode => 'Vidéo Ramifié';

  @override
  String get contextChangeVariable => 'Modifier une variable';

  @override
  String get contextCompare => 'Comparer';

  @override
  String get logicTitleSet => 'Définir la variable';

  @override
  String get logicTitleIncrement => 'Incrémenter';

  @override
  String get logicTitleDecrement => 'Décrémenter';

  @override
  String get logicTitleToggle => 'Inverser';

  @override
  String get logicTitleAbsolute => 'Valeur absolue';

  @override
  String get logicTitleChange => 'Modifier une variable';

  @override
  String get logicTitleCompare => 'Comparer';

  @override
  String get logicOpSet => 'Définir';

  @override
  String get logicOpAdd => 'Ajouter';

  @override
  String get logicOpSubtract => 'Soustraire';

  @override
  String get logicOpMultiply => 'Multiplier';

  @override
  String get logicOpDivide => 'Diviser';

  @override
  String get logicOpPower => 'Puissance';

  @override
  String get logicOpAbsolute => 'Absolue';

  @override
  String get logicOpToggle => 'Inverser';

  @override
  String get logicOpAnd => 'Et';

  @override
  String get logicOpOr => 'Ou';

  @override
  String get logicOpXor => 'Ou exclusif';

  @override
  String get logicOpAddItem => 'Ajouter un élément';

  @override
  String get logicOpRemoveItem => 'Retirer un élément';

  @override
  String get logicOpClear => 'Vider';

  @override
  String get logicPickVariable => 'Choisir une variable…';

  @override
  String get logicMissingVariable => 'Variable supprimée';

  @override
  String get logicSearchVariables => 'Rechercher…';

  @override
  String get logicNewValueHint => 'Nouvelle valeur…';

  @override
  String get logicByValueHint => 'De…';

  @override
  String get logicValueHint => 'Valeur…';

  @override
  String get logicExpressionHint => 'ex. coins > 3 and has_key';

  @override
  String get logicAddCondition => 'Ajouter une condition';

  @override
  String get logicRemoveCondition => 'Retirer cette condition';

  @override
  String get logicMatchAll => 'Toutes';

  @override
  String get logicMatchAny => 'Une suffit';

  @override
  String get logicTrue => 'Vrai';

  @override
  String get logicFalse => 'Faux';

  @override
  String get logicOnlyVariable => 'Seulement le nom d\'une variable ici';

  @override
  String get logicPlainTextTip =>
      'Texte simple : \$nom affiche une variable. Mettez le texte entre guillemets, ou commencez par une fonction, pour en faire une expression.';

  @override
  String get logicOneValue =>
      'Une seule valeur ici : un nombre, un mot, \"un texte\" ou une variable. Pour plus, utilisez l\'onglet Script.';

  @override
  String get logicModeSimple => 'Simple';

  @override
  String get logicModeScript => 'Script';

  @override
  String get logicModeSimpleTip => 'Des lignes de variable, signe et valeur';

  @override
  String get logicModeScriptTip => 'Une expression, écrite librement';

  @override
  String logicProblemUnknownFunction(String name) {
    return 'Il n’y a pas de fonction appelée $name.';
  }

  @override
  String logicProblemArguments(String name) {
    return '$name ne prend pas autant de valeurs.';
  }

  @override
  String get musicTrack => 'Musique';

  @override
  String get boardMusic => 'Musique';

  @override
  String get musicKeep => 'Garder ce qui joue';

  @override
  String get musicVolume => 'Volume (%)';

  @override
  String get musicFadeIn => 'Fondu d\'entrée (s)';

  @override
  String get musicScreen => 'Musique';

  @override
  String get musicFile => 'Fichier';

  @override
  String get musicTrackName => 'Nom du morceau';

  @override
  String get musicTrackDelete =>
      'Supprimer le morceau (les nœuds qui le jouaient gardent ce qui joue)';

  @override
  String get tooltipAddMusicTrack => 'Nouveau morceau';

  @override
  String musicTrackDefaultName(Object n) {
    return 'Morceau $n';
  }

  @override
  String get musicTracksHint =>
      'La musique de fond de l\'histoire. Chaque nœud vidéo choisit un morceau dans ses réglages (ou par les valeurs par défaut de sa couleur) : le même morceau que celui qui joue continue, un autre morceau se fond, Aucun éteint la musique, et Garder laisse continuer ce qui joue. Déposez un fichier audio sur un nœud pour créer et choisir son morceau.';

  @override
  String get musicEndsWhen => 'Se termine';

  @override
  String get musicEndTrack => 'Fin du morceau';

  @override
  String get musicEndChoices => 'Choix affichés';

  @override
  String get musicEndVideo => 'Fin de la vidéo';

  @override
  String get musicEndLater => 'Autre musique';

  @override
  String get musicLoop => 'En boucle';

  @override
  String get musicFadeOut => 'Fondu';

  @override
  String get musicPauseWithVideo => 'Pause avec la vidéo';

  @override
  String get musicPause => 'Musique de pause';

  @override
  String get musicPauseFadeOut => 'Fondu de la pause';

  @override
  String get musicMenu => 'Musique du menu';

  @override
  String get musicPauseMenu => 'Musique du menu pause';

  @override
  String get musicRemove => 'Retirer cette musique';

  @override
  String get musicNone => 'Aucune';

  @override
  String get musicNoAudio =>
      'Aucun audio importé. Importez des fichiers audio dans Médias Importés.';

  @override
  String get musicPlayPreview => 'Écouter dans l\'inspecteur';

  @override
  String get musicLoopNeverEnds =>
      'Un morceau en boucle ne s’arrête pas seul : il joue jusqu’à une autre musique.';

  @override
  String get musicDropAsMusic => 'Musique avec la vidéo';

  @override
  String get musicDropAsPause => 'Musique de pause (pendant le choix)';

  @override
  String get viewStoryGraph => 'Graphe de l’histoire';

  @override
  String get viewScreens => 'Écrans';

  @override
  String get screenTitle => 'Titre';

  @override
  String get screenDescription => 'Description';

  @override
  String get screenStart => 'Commencer';

  @override
  String get screenLoad => 'Charger';

  @override
  String get screenSettings => 'Paramètres';

  @override
  String get screenCredits => 'Crédits';

  @override
  String get screenQuit => 'Quitter';

  @override
  String get screenQuestion => 'Question';

  @override
  String get screenChoices => 'Réponses';

  @override
  String get screenTimer => 'Minuteur';

  @override
  String get screenResume => 'Reprendre';

  @override
  String get screenSave => 'Sauvegarder';

  @override
  String get screenMainMenu => 'Menu principal';

  @override
  String get screenKindMenu => 'Menu principal';

  @override
  String get screenKindChoice => 'Écran des choix';

  @override
  String get screenKindPause => 'Menu pause';

  @override
  String get screenScreens => 'Écrans';

  @override
  String get screenStyles => 'Styles';

  @override
  String get screenNewStyle => 'Nouveau style';

  @override
  String screenNewStyleName(int number) {
    return 'Style $number';
  }

  @override
  String screenStyleUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
      zero: 'inutilisé',
    );
    return '$_temp0';
  }

  @override
  String get screenDeleteStyle => 'Supprimer ce style';

  @override
  String get screenRenameHint => 'Nom du style';

  @override
  String get screenPresets => 'Dispositions prédéfinies';

  @override
  String get screenPresetClassicMenu => 'Classique';

  @override
  String get screenPresetCenteredMenu => 'Centrée';

  @override
  String get screenPresetSideMenu => 'Sur le côté';

  @override
  String get screenPresetBottomChoices => 'Réponses en bas';

  @override
  String get screenPresetSideChoices => 'Réponses sur le côté';

  @override
  String get screenPresetClassicPause => 'Classique';

  @override
  String get screenPresetCornerPause => 'Dans le coin';

  @override
  String screenReplaceLayout(String name) {
    return 'Remplacer les éléments de cet écran par la disposition « $name » ? Vous pourrez l\'annuler.';
  }

  @override
  String get screenReplace => 'Remplacer';

  @override
  String get screenVideoBehind => 'La vidéo est derrière cet écran';

  @override
  String get screenPreviewAnswers => 'Réponses';

  @override
  String get screenPreviewLong => 'Réponses longues';

  @override
  String get screenPreviewQuestion => 'Avec une question';

  @override
  String get screenAnswersShort => 'Courtes';

  @override
  String get screenAnswersLong => 'Longues';

  @override
  String get screenWithQuestion => 'Question';

  @override
  String get screenNoQuestion => 'Sans question';

  @override
  String get screenWithVotes => 'Votes';

  @override
  String get screenNoVotes => 'Sans votes';

  @override
  String screenSampleAnswer(int number) {
    return 'Réponse $number';
  }

  @override
  String screenSampleLongAnswer(int number) {
    return 'Réponse $number, assez longue pour tenir sur deux lignes';
  }

  @override
  String get screenSampleQuestion => 'Quelle porte ouvres-tu ?';

  @override
  String get screenGap => 'Espacement';

  @override
  String get screenSwitchToDesigner => 'Conception des écrans (Ctrl+2)';

  @override
  String get screenSwitchToGraph => 'Graphe de l\'histoire (Ctrl+1)';

  @override
  String get screenDesign => 'Conception';

  @override
  String get screenStyleHint =>
      'Cliquez sur un style de la liste pour le modifier, ou sur un élément de l\'écran pour le modifier avec son style.';

  @override
  String get screenPickColor => 'Choisir une couleur';

  @override
  String get screenDropBackground =>
      'Déposez ici une image ou une vidéo pour le fond';

  @override
  String get screenBackground => 'Fond';

  @override
  String get screenNoBackground => 'Aucun fond';

  @override
  String get screenRemoveBackground => 'Retirer le fond';

  @override
  String get screenRemoveElement => 'Retirer cet élément';

  @override
  String get screenTextHint => 'Texte propre (sinon par défaut)…';

  @override
  String get screenPreviewTextHint => 'Texte d\'aperçu (sinon par défaut)…';

  @override
  String get screenWidth => 'Largeur';

  @override
  String get screenStyle => 'Style';

  @override
  String screenStyleNote(String name) {
    return 'Les changements ci-dessous valent pour tous les éléments au style $name.';
  }

  @override
  String get screenTextSize => 'Taille du texte';

  @override
  String get screenBold => 'Gras';

  @override
  String get screenDefaultFont => 'Police par défaut';

  @override
  String get screenTextColor => 'Couleur du texte';

  @override
  String get screenBackColor => 'Couleur du fond';

  @override
  String get screenBackOpacity => 'Opacité du fond';

  @override
  String get screenRoundness => 'Arrondi';

  @override
  String get screenPadding => 'Marge';

  @override
  String get screenSelectHint =>
      'Cliquez sur un élément pour le modifier. Faites glisser les éléments pour les déplacer ; ils s’alignent au centre et entre eux.';

  @override
  String get screenKindEndChoice => 'Écran de choix en pause';

  @override
  String get screenKindSettings => 'Écran des paramètres';

  @override
  String get screenKindSaves => 'Écran des sauvegardes';

  @override
  String get screenKindSubtitles => 'Sous-titres';

  @override
  String get screenCaption => 'Sous-titres';

  @override
  String get screenSampleCaption => 'Voici l\'allure des *sous-titres*.';

  @override
  String get screenPresetClassicSubtitles => 'En bas';

  @override
  String get screenKindEndChoiceHint =>
      'Affiché sur la dernière image quand une vidéo attend une réponse (Pause à la fin).';

  @override
  String get screenBack => 'Retour';

  @override
  String get screenVolume => 'Volume';

  @override
  String get screenSubtitles => 'Sous-titres';

  @override
  String get screenFullScreen => 'Plein écran';

  @override
  String get screenSaves => 'Parties sauvegardées';

  @override
  String get screenOn => 'Oui';

  @override
  String get screenOff => 'Non';

  @override
  String get screenNoSaves => 'Aucune sauvegarde';

  @override
  String get screenSampleSave => 'Sauvegarde, aujourd’hui 21:14';

  @override
  String get screenPresetRowChoices => 'Réponses en ligne';

  @override
  String get screenPresetSplitChoices => 'Écran partagé';

  @override
  String get screenPresetPieChoices => 'Camembert';

  @override
  String get screenPresetStackedChoices => 'Bandes empilées';

  @override
  String get screenPresetClassicSettings => 'Paramètres classiques';

  @override
  String get screenPresetClassicSaves => 'Sauvegardes classiques';

  @override
  String get screenNewChoiceScreen => 'Nouvel écran de choix';

  @override
  String get screenNewCreditsScreen => 'Nouvel écran de générique';

  @override
  String get screenKindCredits => 'Générique';

  @override
  String get screenPresetClassicCredits => 'Titre et Retour';

  @override
  String get screenCreditsOpens => 'Ouvre';

  @override
  String get screenCreditsNothing =>
      'Rien encore : choisissez une vidéo ou un écran de générique';

  @override
  String get issueCreditsUnlinked =>
      'Le bouton Générique n\'ouvre rien (liez une vidéo ou un écran de générique)';

  @override
  String get screenNewEndChoiceScreen => 'Nouvel écran de choix en pause';

  @override
  String screenNewScreenName(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get screenRename => 'Renommer';

  @override
  String get screenDeleteScreen => 'Supprimer l’écran';

  @override
  String get screenNotUsed => 'inutilisé';

  @override
  String get screenNameHint => 'Nom de l’écran';

  @override
  String get screenRequiredElement =>
      'Cet écran en a besoin : il ne peut pas être retiré.';

  @override
  String get screenLayout => 'Disposition';

  @override
  String get screenLayoutVertical => 'Les unes sous les autres';

  @override
  String get screenLayoutHorizontal => 'Côte à côte';

  @override
  String get screenLayoutColumns => 'Plein écran, en colonnes';

  @override
  String get screenLayoutRows => 'Plein écran, en bandes';

  @override
  String get screenLayoutRadial => 'Plein écran, en camembert';

  @override
  String get screenTimerMode => 'Se vide';

  @override
  String get screenTimerToStart => 'Vers la gauche';

  @override
  String get screenTimerToMiddle => 'Vers le milieu';

  @override
  String get screenTimerFromMiddle => 'Depuis le milieu';

  @override
  String get screenThickness => 'Épaisseur';

  @override
  String get screenBarColor => 'Couleur de la barre';

  @override
  String get screenTrackColor => 'Couleur du fond de la barre';

  @override
  String get screenBlur => 'Flou';

  @override
  String get screenFont => 'Police';

  @override
  String get screenBuiltInFonts => 'Polices fournies avec Nutria FMV';

  @override
  String get screenImportedFonts => 'Polices importées';

  @override
  String get screenFullScreenPreview =>
      'Aperçu dans la fenêtre (Échap pour fermer)';

  @override
  String get screenPlayback =>
      'Lire les réponses comme le spectateur les voit, dès leur apparition (choisir à la souris, avec les flèches et Entrée, ou de 1 à 9)';

  @override
  String get screenStopPlayback => 'Arrêter la lecture';

  @override
  String get screenRealFullScreenPreview =>
      'Aperçu en plein écran (Échap pour fermer)';

  @override
  String get screenBackdropNode => 'Nœud sélectionné';

  @override
  String get screenPreviewSettings => 'Réglages de l’aperçu';

  @override
  String get screenPercentNote =>
      'Les nombres sont des pourcentages de l’écran : les largeurs de sa largeur, les autres tailles de sa hauteur.';

  @override
  String get screenText => 'Texte';

  @override
  String get screenImage => 'Image';

  @override
  String get screenPicture => 'Fichier image';

  @override
  String get screenNoPicture => 'Aucune';

  @override
  String get screenBackdrop => 'Derrière';

  @override
  String get screenBackdropNone => 'Couleur unie';

  @override
  String get screenBackdropFrame => 'Image du lecteur vidéo';

  @override
  String get screenBackdropFrameMissing =>
      'ouvrez le concepteur pendant que le lecteur affiche une vidéo';

  @override
  String get screenBackdropNodeMissing =>
      'sélectionnez d\'abord un nœud vidéo dans le graphe de l\'histoire';

  @override
  String get screenOverlayNote =>
      'Sur un écran de choix, l’arrière-plan passe devant la vidéo : une image avec des parties transparentes peut l’encadrer.';

  @override
  String get screenFadeIn => 'Fondu d’entrée (s)';

  @override
  String get screenFadeInNote =>
      'Quand une vidéo attend une réponse sans temps de choix avant sa fin, le fondu commence aussi longtemps avant la fin.';

  @override
  String get screenFadeOut => 'Fondu de sortie (s)';

  @override
  String get screenEntrance => 'Entrée';

  @override
  String get screenEntranceFade => 'En fondu';

  @override
  String get screenEntranceSlideUp => 'En montant';

  @override
  String get screenEntranceZoom => 'En grandissant';

  @override
  String get screenEffect => 'Effet';

  @override
  String get screenEffects => 'Effets (appliqués de haut en bas)';

  @override
  String get screenAddEffect => 'Ajouter un effet';

  @override
  String get screenEffectAmount => 'Intensité';

  @override
  String get screenEffectToggle => 'Activer ou désactiver';

  @override
  String get screenEffectRemove => 'Retirer l\'effet';

  @override
  String get screenEffectNone => 'Aucun';

  @override
  String get screenEffectDarken => 'Assombrir la vidéo';

  @override
  String get screenEffectBlur => 'Flouter la vidéo';

  @override
  String get screenEffectVignette => 'Bords sombres';

  @override
  String get screenEffectPulse => 'Les réponses respirent';

  @override
  String get screenEffectGlitch => 'Parasites';

  @override
  String get screenEffectWiggle => 'Les réponses bougent';

  @override
  String get screenEffectThrob => 'Battement';

  @override
  String screenEffectSpeed(Object bpm) {
    return 'Vitesse : $bpm BPM';
  }

  @override
  String get screenRotation => 'Rotation (°)';

  @override
  String get overrideChoiceScreen => 'Écran de choix';

  @override
  String get overrideEndChoiceScreen => 'Écran de choix en pause';

  @override
  String get logicProblemNoVariable => 'Choisissez une variable.';

  @override
  String get logicProblemUnknownVariable => 'Cette variable a été supprimée.';

  @override
  String get logicProblemWrongOperation =>
      'Ne s’applique pas à ce type de variable.';

  @override
  String get logicProblemNoConditions => 'Ajoutez une condition.';

  @override
  String get logicProblemEmpty => 'Entrez une valeur. Sinon, rien ne change.';

  @override
  String get logicProblemExpression =>
      'Valeur illisible ou du mauvais type (nombre ou vrai/faux).';

  @override
  String logicProblemUnknownName(String name) {
    return 'Il n’y a pas de variable nommée $name.';
  }

  @override
  String get prefAllowNoBrainers => 'Questions à une Réponse';

  @override
  String get prefAllowNoBrainersNote =>
      'Les nœuds à embranchements peuvent n\'offrir qu\'une réponse.';

  @override
  String get prefGroupAppearance => 'Apparence';

  @override
  String get prefGroupCanvas => 'Canevas';

  @override
  String get prefGroupStory => 'Logique de l\'Histoire';

  @override
  String get prefGroupMedia => 'Médias';

  @override
  String get notifyExportSingleChoice =>
      'Exporté, mais certaines questions n\'ont qu\'une réponse. Autorisez-les dans Préférences > Questions à une Réponse.';

  @override
  String get notifyExportLogicIssues =>
      'Certains nœuds logiques ont des problèmes ; le Player les ignorera';

  @override
  String get contextSimpleVideoNode => 'Vidéo Simple';

  @override
  String get dialogUnsavedChanges =>
      'Enregistrer les modifications de ce projet ?';

  @override
  String get dialogSave => 'Enregistrer';

  @override
  String get dialogDontSave => 'Ne pas enregistrer';

  @override
  String get essentialsCancel => 'Annuler';

  @override
  String get editDeleteSelectedNodes => 'Supprimer les Nœuds Sélectionnés';

  @override
  String get editDisconnectNodes => 'Déconnecter les nœuds sélectionnés';

  @override
  String get editRenameNode => 'Renommer le nœud';

  @override
  String get nodeRename => 'Renommer';

  @override
  String get contextComment => 'Commentaire';

  @override
  String get nodeAddComment => 'Ajouter un commentaire';

  @override
  String get commentEdit => 'Modifier le commentaire';

  @override
  String get commentDetach => 'Détacher du nœud';

  @override
  String get commentHint => 'Commentaire…';

  @override
  String get nodeRenameHint => 'Nom du nœud';

  @override
  String get nodeOriginDefaultName => 'Nœud d\'origine';

  @override
  String get nodeQuestion => 'Question';

  @override
  String get nodeQuestionHint => 'Question';

  @override
  String get editRedo => 'Rétablir';

  @override
  String get editCopy => 'Copier';

  @override
  String get editCut => 'Couper';

  @override
  String get windowMinimize => 'Réduire';

  @override
  String get windowMaximize => 'Agrandir';

  @override
  String get windowRestore => 'Restaurer';

  @override
  String get windowClose => 'Fermer';

  @override
  String get editPaste => 'Coller';

  @override
  String get editDuplicate => 'Dupliquer';

  @override
  String get editSelectAll => 'Tout sélectionner';

  @override
  String get editCollapseAll => 'Replier tous les nœuds';

  @override
  String get editToggleGridSnapping =>
      'Activer/Désactiver l\'Alignement sur la Grille';

  @override
  String get editUndo => 'Annuler';

  @override
  String get essentialsNo => 'Non';

  @override
  String get essentialsYes => 'Oui';

  @override
  String get fileExit => 'Quitter';

  @override
  String get fileExportProject => 'Exporter le projet';

  @override
  String get fileLoadProject => 'Charger un Projet';

  @override
  String get fileNewProject => 'Nouveau Projet';

  @override
  String get fileSaveProject => 'Enregistrer le Projet';

  @override
  String get fileSaveProjectAs => 'Enregistrer le Projet sous...';

  @override
  String get helpAbout => 'À propos de Nutria FMV Maker';

  @override
  String get helpDocumentation => 'Documentation';

  @override
  String get helpGithub => 'Github';

  @override
  String get infoProjectDescription =>
      '«Nutria FMV Maker» est un projet Flutter gratuit/open-source en cours de réalisation qui vise à rendre plus accessible le processus de création d\'expériences cinématographiques interactives. Il est publié sous licence GPLv3.';

  @override
  String get menuBarEdit => 'Édition';

  @override
  String get menuBarFile => 'Fichier';

  @override
  String get menuBarHelp => 'Aide';

  @override
  String get menuBarView => 'Affichage';

  @override
  String get menuBarPlay => 'Lecture';

  @override
  String get playFromStart => 'Lire depuis le début';

  @override
  String get playFromSelected => 'Lire depuis le nœud sélectionné';

  @override
  String get nodePlayFromHere => 'Lire à partir d\'ici';

  @override
  String get nodeMakeConditional => 'Rendre la réponse conditionnelle';

  @override
  String get nodeRemoveCondition => 'Retirer la condition';

  @override
  String get choiceConditionHint => 'Proposée quand… (ex. coins > 2)';

  @override
  String get choiceConditionTooltip =>
      'La réponse n\'est proposée que si ceci est vrai. Variables, and/or/not et visited(\"nom du nœud\")';

  @override
  String logicProblemUnknownNode(String name) {
    return 'Aucun nœud ne s\'appelle « $name » (ou plusieurs)';
  }

  @override
  String get playStop => 'Arrêter (Échap)';

  @override
  String get playRestart => 'Rejouer';

  @override
  String get playFullScreen => 'Plein écran (F11)';

  @override
  String get playHideInfo => 'Masquer le nœud et les variables';

  @override
  String get playShowInfo => 'Afficher le nœud et les variables';

  @override
  String get playMainMenu => 'Menu principal';

  @override
  String get playNoVariables => 'Aucune variable';

  @override
  String get notifyNothingToPlay =>
      'Rien à lire : reliez un nœud au nœud d\'origine.';

  @override
  String get fileOpenRecent => 'Projets récents';

  @override
  String get fileNoRecent => 'Aucun projet récent';

  @override
  String get fileClearRecent => 'Effacer la liste';

  @override
  String notifyRecentMissing(String fileName) {
    return '$fileName n\'a pas pu être ouvert : il a été retiré des projets récents.';
  }

  @override
  String get nodeConvertToBranching => 'Convertir en Νœud Ramifié';

  @override
  String get nodeConvertToSimple => 'Convertir en Νœud Vidéo Simple';

  @override
  String get nodeNoVideo => 'Aucune vidéo';

  @override
  String get nodeThumbnailError => 'Pas de miniature';

  @override
  String notifyExportWarnings(int count) {
    return 'Exporté avec $count avertissements (vidéos manquantes ou choix non connectés)';
  }

  @override
  String notifyExported(String fileName) {
    return 'Exporté : $fileName';
  }

  @override
  String notifyFileError(String path) {
    return 'Impossible d\'accéder à $path';
  }

  @override
  String get notifyInvalidProject => 'Fichier de projet non valide';

  @override
  String get notifyNewerProject =>
      'Ce projet a été créé avec une version plus récente de Nutria FMV Maker';

  @override
  String get notifyOldProject =>
      'Ce projet a été créé avec une version plus ancienne et ne peut pas être ouvert';

  @override
  String notifySaved(String fileName) {
    return 'Enregistré : $fileName';
  }

  @override
  String get originProjectDescription => 'Description du projet';

  @override
  String get originProjectTitle => 'Titre du projet';

  @override
  String get overrideDefaultSelection => 'Choix par Défaut';

  @override
  String get overrideDefaultSelection_First => 'Premier';

  @override
  String get overrideDefaultSelection_Last => 'Dernier';

  @override
  String get overrideDefaultSelection_LastSelected => 'Dernier Choix';

  @override
  String get overrideDefaultSelection_Random => 'Aléatoire';

  @override
  String get overrideDefaultSelection_Specified => 'Choix Spécifié';

  @override
  String get overridePauseOnEnd => 'Pause à la Fin';

  @override
  String get overrideSelectionTime => 'Temps de sélection';

  @override
  String get overrideShowTimer => 'Afficher la Minuterie';

  @override
  String get overrideShowQuestion => 'Afficher la question';

  @override
  String get overrideVideoFit => 'Ajustement Vidéo';

  @override
  String get overrideVideoFit_Fill => 'Remplir';

  @override
  String get overrideVideoFit_FillHeight => 'Remplir la Hauteur';

  @override
  String get overrideVideoFit_FillWidth => 'Remplir la Largeur';

  @override
  String get overrideVideoFit_Fit => 'Ajuster';

  @override
  String get overrideVideoFit_Stretch => 'Étirer';

  @override
  String get prefDefaultNodeType => 'Nouveaux nœuds vidéo';

  @override
  String get prefGridSize => 'Taille de la grille';

  @override
  String get prefGridSnapping => 'Aimanter à la grille';

  @override
  String get prefNoodleCurved => 'Courbes';

  @override
  String get prefNoodleStraight => 'Droites';

  @override
  String get prefNoodleStyle => 'Connexions';

  @override
  String get statusUnsavedFile => 'Fichier non enregistré';

  @override
  String get statusShowNotifications => 'Afficher toutes les notifications…';

  @override
  String get statusNotificationsTitle => 'Notifications';

  @override
  String get statusNoNotifications => 'Aucune notification pour l’instant.';

  @override
  String get videoMetadataDateCreated => 'Date de creation';

  @override
  String get videoMetadataDuration => 'Durée';

  @override
  String get videoMetadataFilePath => 'Chemin d\'accès';

  @override
  String get videoMetadataFileSize => 'Taille du fichier';

  @override
  String get videoMetadataFilename => 'Nom de fichier';

  @override
  String get videoMetadataFrameRate => 'Images par seconde';

  @override
  String get videoMetadataNamesBytes => 'Octets';

  @override
  String get videoMetadataNamesFps => 'IPS ';

  @override
  String get videoMetadataNamesGigabytes => 'Go';

  @override
  String get videoMetadataNamesKilobytes => 'Ko';

  @override
  String get videoMetadataNamesMegabytes => 'Mo';

  @override
  String get videoMetadataResolution => 'Résolution';

  @override
  String get videoNodeChoice => 'Choix';

  @override
  String get viewCustomTheme => 'Thème personnalisé';

  @override
  String get viewDarkTheme => 'Thème sombre';

  @override
  String get viewLanguage => 'Langue';

  @override
  String get viewLightTheme => 'Thème clair';

  @override
  String get viewProperties => 'Section Propriétés';

  @override
  String get viewFrameAll => 'Cadrer tous les nœuds';

  @override
  String get viewFrameSelected => 'Cadrer les nœuds sélectionnés';

  @override
  String get viewTheme => 'Thème';

  @override
  String get viewVideoPlayer => 'Section Inspecteur';

  @override
  String get imageDimensions => 'Dimensions';

  @override
  String get imageChannels => 'Canaux';

  @override
  String get imageChannelsGray => 'Niveaux de gris';

  @override
  String get imageChannelsGrayAlpha => 'Niveaux de gris + alpha';

  @override
  String get imageChannelsIndexed => 'Indexé (palette)';

  @override
  String get filterAllFiles => 'Tous les fichiers';

  @override
  String get filterSupportedFiles => 'Fichiers pris en charge';

  @override
  String get filterVideoFiles => 'Fichiers vidéo';

  @override
  String get filterAudioFiles => 'Fichiers audio';

  @override
  String get filterImageFiles => 'Fichiers image';

  @override
  String get filterSubtitleFiles => 'Fichiers de sous-titres';

  @override
  String get filterFontFiles => 'Fichiers de police';

  @override
  String get editPlayPause => 'Lecture / pause de la vidéo';

  @override
  String get tooltipPickVideo => 'Choisir une vidéo';

  @override
  String get tooltipNodeSettings => 'Réglages du nœud';

  @override
  String get tooltipImportVideos => 'Importer des médias';

  @override
  String get tooltipBack5 => 'Reculer de 5 secondes (Ctrl+←)';

  @override
  String get tooltipPlayPause => 'Lecture / pause (Espace)';

  @override
  String get tooltipForward5 => 'Avancer de 5 secondes (Ctrl+→)';

  @override
  String get tooltipChoicesFromHere =>
      'Afficher les choix à partir de ce moment';

  @override
  String get tooltipVolume => 'Volume (Ctrl+↑ / Ctrl+↓)';

  @override
  String get tooltipShowLeftPanel => 'Afficher le panneau latéral (T)';

  @override
  String get tooltipShowRightPanel => 'Afficher l\'inspecteur (N)';

  @override
  String get tooltipResetOverride => 'Utiliser le réglage du projet';

  @override
  String tooltipNodeColor(int number) {
    return 'Couleur $number';
  }
}
