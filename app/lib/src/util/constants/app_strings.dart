abstract class CommonStrings {
  static const appName = 'Hakito';
  static const tagline = 'Haƙƙi · Ikike · Ẹ̀tọ́';
  static const continueLabel = 'Continue';
  static const done = 'Done';
  static const notLegalAdvice =
      'An explanation of the decision, not legal advice.';
  static const tryAgain = 'Try again';
  static const comingSoon = 'Coming soon';
}

abstract class SplashStrings {
  static const headline = 'Know what the court decided about work like yours.';
  static const body =
      'Short, plain explanations of National Industrial Court judgments, in English, Pidgin, Yorùbá, Igbo and Hausa.';
  static const getStarted = 'Get started';
  static const footer = ['Free', 'Works offline', 'Not legal advice'];
}

abstract class OnboardingStrings {
  static const languageTitle = 'Which language do you read best?';
  static const languageBody = 'You can change this later in Settings.';
  static const languageNote =
      "Some cards are still being translated. If one isn't ready in your language, you'll see it in English, with a note.";

  static const promiseTitle = 'Before you start';
  static const willHeading = 'Hakito will';
  static const wontHeading = "Hakito won't";
  static const will = [
    'Tell you who went to court, what they asked for, and what the judge decided.',
    "Show you the court's own words, so you can check us.",
    'Keep what you paste on your phone. Nothing is uploaded.',
  ];
  static const wont = [
    'Tell you what to do in your own case. A lawyer or your union can.',
    'Always be right. It can make mistakes, so check the source.',
  ];
  static const accept =
      "I understand this explains court decisions and isn't legal advice.";
  static const acceptError = 'Tick the box first.';

  static const offlineTitle = 'No data?\nIt still works.';
  static const offlineBody = 'Hakito comes in two parts.';
  static const libraryPart = 'The library';
  static const libraryPartTag = 'on your phone now';
  static const libraryPartBody =
      'Judgments explained and checked by people. Needs no data, ever.';
  static const explainerPart = 'The explainer';
  static const explainerPartTag = 'coming soon';
  static const explainerPartBody =
      "Paste any NICN judgment and get a card. It's still being trained, and will be a one-time download.";
  static const wifiOnly = 'Download it on Wi-Fi only';
  static const startReading = 'Start reading';
}

abstract class LibraryStrings {
  static const title = 'What the court decided';
  static const subtitle =
      'Labour judgments from the National Industrial Court, in plain words.';
  static const searchHint = 'Sacked, salary, pension, a company…';
  static const filterAll = 'All';
  static const filterWon = 'Won';
  static const filterPartly = 'Partly';
  static const filterLost = 'Lost';
  static const filterNotDecided = 'Not decided';
  static String noResults(String query) => 'No judgments match “$query”';
  static const noResultsBody =
      'Try one word, like “salary”, or clear the filter.';
  static const clearSearch = 'Clear search';
  static const emptyFilter = 'No judgments with this result yet';
  static const loadError = "The library couldn't be opened";
  static const loadErrorBody =
      'Close Hakito and open it again. If it keeps happening, reinstall the app.';
}

abstract class CardStrings {
  static const back = 'Library';
  static const checkedByPerson = 'Checked by a person';
  static const whoWentToCourt = 'Who went to court';
  static const whatTheyAskedFor = 'What they asked for';
  static const decision = 'What the court decided';
  static const amount = 'Amount';
  static const why = 'Why';
  static const whatItMeans = 'What this means for workers';
  static const showSources = 'Read the court’s own words ↓';
  static const hideSources = 'Hide the court’s words ↑';
  static const fullJudgment = 'Full judgment';
  static const fullJudgmentNote = ' on the court’s website';
  static const notFound = "This card couldn't be found";
  static const couldNotOpen = "Couldn't open the court's website.";
  static const notFoundBody =
      'It may have been removed in an update. Go back to the library.';
  static String shownInEnglish(String language) =>
      "This card isn't in $language yet, so it's shown in English.";
  static const against = 'against';
}

abstract class OutcomeStrings {
  static const workerWon = 'The worker won';
  static const workerPartlyWon = 'The worker partly won';
  static const workerLost = 'The worker lost';
  static const notDecided = 'Case not decided';
  static const claimantWon = 'The claimant won';
  static const claimantPartlyWon = 'The claimant partly won';
  static const claimantLost = 'The claimant lost';
}

abstract class ExplainStrings {
  static const title = 'Explain a judgment';
  static const subtitle =
      "Paste the full text from the court's website. It never leaves your phone.";
  static const fieldLabel = 'Judgment text';
  static const hint =
      'Paste here, starting from “IN THE NATIONAL INDUSTRIAL COURT OF NIGERIA”';
  static const paste = 'Paste';
  static const clear = 'Clear';
  static String words(int n) => '$n words';
  static const looksLikeJudgment = ' · looks like a judgment';
  static const explainInPrefix = 'Explain it in ';
  static const explainButton = 'Explain this judgment';

  static const comingSoonTitle = 'The explainer is still being trained';
  static const comingSoonBody =
      "You can paste and check a judgment now. Explaining it will work once the model is ready, and the library already works offline.";

  static const needModelTitle = 'One download first';
  static const needModelBody =
      'Explaining needs the explainer on your phone. Tap the button below to get it.';
  static const readyOffline = 'Explainer ready, offline';
  static const errorEmpty = 'Paste a judgment first.';
  static String errorTooShort(int n) =>
      "That's only $n words, too short for a whole judgment. Paste all of it, down to the judge's name at the end.";
  static const errorNotJudgment =
      "This doesn't look like a National Industrial Court judgment. Check you copied it from the top.";
  static const warnRuling =
      'This looks like a ruling, not a final judgment. A ruling decides one question during a case, so the card may say less.';
}

abstract class SettingsStrings {
  static const title = 'Settings';
  static const reading = 'Reading';
  static const language = 'Language';
  static const theme = 'Theme';
  static const themeAuto = 'Auto';
  static const themeLight = 'Light';
  static const themeDark = 'Dark';
  static const textSize = 'Text size';
  static const textSizeValue = 'Phone setting';
  static const explainer = 'Explainer';
  static const explainerStatus = 'Explainer';
  static const explainerUnavailable = 'Coming soon';
  static const explainerNotInstalled = 'Not installed';
  static const explainerInstalled = 'Installed';
  static String explainerDownloading(int percent) => 'Downloading $percent%';
  static const explainerPaused = 'Paused';
  static const explainerFailed = 'Stopped';
  static const remove = 'Remove';
  static const wifiOnly = 'Wi-Fi downloads only';
  static const explainerFoot =
      'When the explainer is ready, it downloads once and then works offline.';
  static const yourData = 'Your data';
  static const noAccount = 'No account needed';
  static const privacyFoot =
      'Everything stays on this phone. No account, no tracking.';
  static const help = 'Help';
  static const legalHelp = 'Where to get legal help';
  static const legalHelpSoon =
      'A list of checked legal-aid contacts is coming soon.';
  static const howToRead = 'How to read a card';
  static const about = 'About Hakito';
  static const aboutBody =
      'Hakito explains National Industrial Court of Nigeria judgments in plain words. Built on the NaijaLabourCards dataset. It is not legal advice.';
}

abstract class NavStrings {
  static const library = 'Library';
  static const explain = 'Explain';
  static const settings = 'Settings';
}

abstract class ModelStrings {
  static const back = 'Back';
  static const getting = 'Getting the explainer';
  static const paused = 'Download paused';
  static const ready = 'The explainer is ready.';
  static const notInstalledTitle = 'Get the explainer';
  static const unavailableTitle = "The explainer isn't ready yet";
  static const unavailableBody =
      "It's still being trained. When it's ready, it downloads once and then works with no data.";
  static const onceOnly =
      'You only do this once. Afterwards, explaining works with no data.';
  static const statusDownloading = 'Downloading…';
  static const statusPreparing = 'Getting the file ready…';
  static const statusPaused = 'Paused';
  static const statusDone = 'Done';
  static const statusNotStarted = 'Not started';
  static const size = 'Size';
  static const sizeUnknown = 'Shown when ready';
  static const wifiOnly = 'Wi-Fi downloads only';
  static const on = 'On';
  static const off = 'Off';
  static const leaveNote =
      'You can leave this screen and keep reading. If the connection drops, it stops safely and you can try again. A half-finished file is never used.';
  static const start = 'Download';
  static const pause = 'Pause';
  static const resume = 'Resume';
  static const cancel = 'Cancel';
  static const keepReading = 'Keep reading the library';
  static const explainNow = 'Explain a judgment';
  static const previewNote =
      'Preview: this download is simulated. The real explainer is still being trained.';

  static const offlineTitle = "You're offline";
  static const offlineBody =
      'Connect and try again. The library works without data.';
  static const stoppedTitle = 'The download stopped';
  static const stoppedBody =
      'The connection dropped. Nothing broken was kept, so it’s safe to try again.';
  static const noSpaceTitle = 'Not enough space on this phone';
  static const noSpaceBody =
      'Remove some videos or apps you don’t use, then try again.';
  static const wifiTitle = 'Waiting for Wi-Fi';
  static const wifiBody =
      "You're on mobile data. Join Wi-Fi, or turn off “Wi-Fi downloads only” in Settings.";
  static const tryAgain = 'Try again';
}

abstract class RunStrings {
  static const working = 'Explaining your judgment…';
  static const done = 'Your card is ready';
  static const note =
      'This happens on your phone, with no data. It can take a minute or two. Keep Hakito open.';
  static const steps = [
    'Finding the parts that matter',
    'Reading what the court decided',
    'Writing your card',
    'Checking names, amounts and quotes against the text',
  ];
  static const cancel = 'Cancel';
  static const seeCard = 'See your card';
  static const failedTitle = 'Something went wrong while explaining';
  static const failedBody =
      'This sometimes happens with very long judgments, or when the phone runs low on memory. Close other apps and try again.';
}

abstract class ResultStrings {
  static const back = 'Explain';
  static const madeOnPhone = 'Made on your phone · not checked';
  static const checkTitle = 'Check this before you rely on it';
  static String amountNotFound(String amount) =>
      "$amount isn't anywhere in the text you pasted. The explainer may have got it wrong.";
  static const quoteNotFound =
      "A quote on this card isn't word for word in your text.";
  static const missingReasons =
      "The explainer couldn't find all three reasons.";
  static String figureNotFound(String figure) =>
      "$figure appears on this card but not in the text you pasted. The explainer may have got it wrong.";
  static const allChecked =
      'Every figure and quote on this card is in your text. The explainer can still mix up who owes what, or what was granted, so check it against the judgment before you rely on it.';
  static const explainAgain = 'Explain again';
  static String timing(double s) =>
      'Explained on this phone in ${s.round()} seconds, with no internet.';
  static const report = 'Report a mistake';
  static const reportSoon =
      "Reporting isn't set up yet. Note the suit number and tell your lecturer or the Hakito team.";
  static const previewNote =
      'Preview: the real explainer is still being trained, so this shows a library card and checks it against your text.';
}
