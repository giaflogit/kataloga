// Copyright (C) 2026 Gianmarco Florio
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of Katáloga.
//
// Katáloga is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// Katáloga is distributed in the hope that it will be useful, but WITHOUT ANY
// WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
// A PARTICULAR PURPOSE. See the GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License along with
// Katáloga. If not, see <https://www.gnu.org/licenses/>.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String linkCopied(String address) {
    return 'Can\'t open the link: $address copied';
  }

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get rename => 'Rename';

  @override
  String get more => 'More';

  @override
  String get back => 'Back';

  @override
  String get tryAgain => 'Try again';

  @override
  String get next => 'Next';

  @override
  String get add => 'Add';

  @override
  String get choose => 'Choose';

  @override
  String get change => 'Change';

  @override
  String get name => 'Name';

  @override
  String get book => 'Book';

  @override
  String get magazine => 'Magazine';

  @override
  String get read => 'Read';

  @override
  String get toRead => 'To read';

  @override
  String get wishlist => 'Wishlist';

  @override
  String volumes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String places(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String lentTo(String name) {
    return 'Lent to $name';
  }

  @override
  String fromLeft(String position) {
    return '$position from the left';
  }

  @override
  String positionTitle(String position, String title) {
    return '$position from the left: $title';
  }

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String get requiredField => 'Required field';

  @override
  String rangeError(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String get whereItIs => 'Where it is';

  @override
  String get scanBarcode => 'Scan the barcode';

  @override
  String get addBookOrMagazine => 'Add a book or a magazine';

  @override
  String get importFromOtherApp => 'Import from another app';

  @override
  String get privacy => 'Privacy';

  @override
  String get syncTitle => 'Cloud sync';

  @override
  String get saveBackup => 'Save a backup';

  @override
  String get restoreBackup => 'Restore from a backup';

  @override
  String get libraryTab => 'Library';

  @override
  String get shelvesTab => 'Shelves';

  @override
  String issueTitle(String title, String number) {
    return '$title no. $number';
  }

  @override
  String shelfName(String index) {
    return 'Shelf $index';
  }

  @override
  String sideShelfName(String side, String index) {
    return 'Side $side, shelf $index';
  }

  @override
  String get untitled => '(untitled)';

  @override
  String get filterAll => 'All';

  @override
  String get filterBooks => 'Books';

  @override
  String get filterMagazines => 'Magazines';

  @override
  String get filterLoaned => 'On loan';

  @override
  String get filterWishlist => 'Wishlist';

  @override
  String addedToLibrary(String title) {
    return '\"$title\" is in your library';
  }

  @override
  String get scanAnother => 'Scan another';

  @override
  String get tagFilterTitle => 'Show only items with the tag';

  @override
  String get addTooltip => 'Add (Ctrl+N)';

  @override
  String get selectItem => 'Select a book or a magazine';

  @override
  String get myLibrary => 'My library';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get versionDevelopment => 'development';

  @override
  String get versionTestChannel => 'test';

  @override
  String get aboutLegalese =>
      'A project by Gianmarco Florio.\nSuggestions and reports: giaflogit@gmail.com\n\nCopyright © 2026 Gianmarco Florio.\nFree software, GNU GPL version 3 license, provided without any warranty: see ⋮ › Legal notice.\nSource code: github.com/giaflogit/kataloga';

  @override
  String get aboutMenu => 'About and version';

  @override
  String get languageMenu => 'Language';

  @override
  String itemsAndVersion(int count, String version) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · version $version';
  }

  @override
  String get searchHint => 'Search title, author, ISBN (Ctrl+F)';

  @override
  String get clear => 'Clear';

  @override
  String get removeFilter => 'Remove filter';

  @override
  String get tags => 'Tags';

  @override
  String get noResults => 'No results';

  @override
  String get noLocation => 'No location set';

  @override
  String get emptyLibraryTitle => 'Your library is empty';

  @override
  String get emptyLibraryText =>
      'Add a book or a magazine, or import your data from another app.';

  @override
  String get languageTitle => 'App language';

  @override
  String get languageDevice => 'Same as the device';

  @override
  String languageDeviceNow(String language) {
    return 'Now: $language';
  }

  @override
  String get scanBarcodeSubtitle =>
      'With the camera: I\'ll look up the details in online catalogues';

  @override
  String get typeIsbn => 'Type the ISBN';

  @override
  String get typeIsbnSubtitle =>
      'The digits under the barcode, or on the first pages';

  @override
  String get fillByHand => 'Fill in by hand';

  @override
  String get addPrivacyNote =>
      'In the request to the catalogues (SBN, Google Books, Open Library) I only put the ISBN, never your library. Who also sees your IP address is explained in';

  @override
  String get onlineLookupSwitch => 'Online search in the catalogues';

  @override
  String get onlineLookupOnHint =>
      'On: with the ISBN I look up the book\'s details in the catalogues, also through the Katáloga proxy. Turning it off withdraws your consent.';

  @override
  String get onlineLookupOffHint =>
      'Off: Katáloga contacts neither the proxy nor the catalogues. The barcode only fills in the ISBN, you type the rest. Turning it on gives your consent to the online search described below.';

  @override
  String get onlineLookupOffNotice =>
      'The online search in the catalogues is off (⋮ › Privacy): fill in the fields by hand.';

  @override
  String get scanBarcodeSubtitleOff =>
      'With the camera: reads only the ISBN, because the online search is off';

  @override
  String get addPrivacyNoteOff =>
      'The online search in the catalogues is off. To turn it on:';

  @override
  String get consentTitle => 'Look up the book\'s details online?';

  @override
  String get consentText =>
      'With the online search Katáloga fills in the record for you, by looking up the book in the SBN catalogue, Google Books and Open Library, partly through the Katáloga proxy.\n• In the request it puts only the ISBN, never your library.\n• Catalogues reached straight from your device also see your IP address; those reached through the proxy do not.\n• The proxy does not store the requests.\nThe search stays off until you turn it on. You can change your mind at any time with the switch in ⋮ › Privacy.';

  @override
  String get consentDetails => 'Read the privacy notice';

  @override
  String get consentNo => 'No, I\'ll fill it in by hand';

  @override
  String get consentYes => 'Turn on online search';

  @override
  String consentNotice(String button) {
    return 'By pressing \"$button\" you consent to the processing of data described in the privacy notice.';
  }

  @override
  String get backupWhere => 'Where to save the backup';

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Backup saved: $_temp0. Keep a copy outside this device too.';
  }

  @override
  String backupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get restoreChoose => 'Choose a Katáloga backup';

  @override
  String get restoreTitle => 'Restore this backup?';

  @override
  String restoreContains(String items, String places) {
    return 'The backup contains $items and $places.';
  }

  @override
  String restoreContainsDated(String date, String items, String places) {
    return 'The backup from $date contains $items and $places.';
  }

  @override
  String restoreReplaces(String items) {
    return 'What is in Katáloga now ($items) will be replaced.';
  }

  @override
  String get restore => 'Restore';

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count items.',
      one: 'Restored 1 item.',
    );
    return '$_temp0';
  }

  @override
  String restoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get backupNever => 'You haven\'t saved a backup yet.';

  @override
  String backupLast(String date) {
    return 'Last backup on $date: there are new changes.';
  }

  @override
  String get saveBackupShort => 'Save backup';

  @override
  String get backupNotKataloga => 'This file is not a Katáloga backup.';

  @override
  String get backupDamaged => 'The backup is damaged and cannot be read.';

  @override
  String get backupTooNew =>
      'This backup comes from a newer version of Katáloga: update the app and try again.';

  @override
  String get importChoose => 'Choose the file to import';

  @override
  String get importRunning => 'Importing…';

  @override
  String get importIsBackup =>
      'This is a Katáloga backup: use \"Restore from a backup\".';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count items.',
      one: 'Imported 1 item.',
    );
    return '$_temp0';
  }

  @override
  String importDoneSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count items',
      one: 'Imported 1 item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped were already there',
      one: '1 was already there',
    );
    return '$_temp0 ($_temp1).';
  }

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get importNoDatabase => 'The .zip file has no database to import.';

  @override
  String get importUnknownDatabase =>
      'This database is not a backup that Katáloga can read.';

  @override
  String get importWebUnsupported =>
      'This backup is in a format the web version cannot read. Import it from the Android app, or use the biblioteca_recuperata.zip file.';

  @override
  String importDatabaseError(String error) {
    return 'Cannot read the database: $error';
  }

  @override
  String get importJsonInvalid => 'The JSON file is not valid.';

  @override
  String get importJsonEmpty => 'The JSON file has no books in it.';

  @override
  String get privacyOpening => 'Your privacy is essential to Katáloga!';

  @override
  String get privacyIntro =>
      'Katáloga requires no registration or account, shows no ads and uses no statistics. The data controller (Gianmarco Florio, author of Katáloga) does not keep any data about the people who use it and does not use it to profile anyone. On the controller\'s side there are only two possible kinds of processing: the technical transit of ISBN searches through the proxy, **only if they are turned on** (see \"The Katáloga proxy\"), and any messages you write to the controller. Your library stays on this device, in the backup files you save and, if you connect it, in your Google Drive.';

  @override
  String get privacyDrive =>
      'If you connect Google Drive, your library is copied to your Drive, in a \"Katáloga\" folder. Katáloga can only see the files it creates, not your other files. Your books are kept in Google\'s service, under its terms and privacy policy: the controller neither receives nor sees them, and Katáloga does not send them to anyone else. You can disconnect Drive whenever you like. On the website, Google\'s sign-in script is downloaded only when you open the sync page or if sync is turned on. The cookies it may use serve the Google sign-in you ask for: they are strictly necessary for that service, so no separate consent is needed. Google manages them under its own privacy policy; Katáloga does not read or use them.';

  @override
  String get privacyIsbnTitle => 'ISBN search';

  @override
  String get privacyIsbn =>
      'The ISBN search is optional and stays off until you give your consent: the first time it would be needed, Katáloga asks you, and you can turn it on or off at any time with the switch at the top of this page. When it is off, you type in the book\'s details. When you look up a book, Katáloga searches for it in these public catalogues, to get the title, authors, publisher and cover:\n• SBN catalogue of Italian libraries (ICCU, opac.sbn.it)\n• Google Books (Google)\n• Open Library (Internet Archive)\nThe search only starts when you ask for it.';

  @override
  String get privacyCatalogDataTitle => 'What the catalogues receive';

  @override
  String get privacyCatalogData =>
      'In the request Katáloga puts only the ISBN of the book you look up, never the contents of your library.\nWhen the request goes **straight from your device**, the catalogue also sees, as with any website, your **IP address** and the technical data of the request: from the Android app, the app\'s name and version; from the website, the type of browser, the preferred language and the website\'s address. When it goes **through the proxy** (see \"The Katáloga proxy\") instead, the catalogue only sees the proxy, not you.\n\n**Search from the Android app**\n• SBN catalogue: ISBN and your IP\n• Google Books: only the ISBN (through the proxy)\n• Open Library: ISBN and your IP\n• cover: your IP (to whoever hosts it: Google or Open Library)\n\n**Search from the website**\n• SBN catalogue: only the ISBN (through the proxy)\n• Google Books: only the ISBN (through the proxy)\n• Open Library: ISBN and your IP\n• cover: nothing of yours (through the proxy)\n\nWhere \"your IP\" appears, the catalogue also receives the technical data of the request: from the Android app, the app\'s name and version; from the website, the type of browser, the preferred language and the website\'s address.';

  @override
  String get privacyCatalogUseTitle => 'How they process this data';

  @override
  String get privacyCatalogUse =>
      'Each catalogue uses the requests it receives as an independent controller, under its own privacy policy (for example Google\'s: policies.google.com/privacy). The SBN catalogue is run in Italy. Google and the Internet Archive (Open Library) are based in the United States and may process the data there too: the controller has no control over these transfers.';

  @override
  String get privacyCameraTitle => 'Camera';

  @override
  String get privacyCamera =>
      'It is only used to read the barcode, right on the device. The images are not saved or sent to anyone.';

  @override
  String get privacyBridgeTitle => 'The Katáloga proxy';

  @override
  String get privacyBridge =>
      'The proxy is a small service on Cloudflare (kataloga-ponte.giaflogit.workers.dev) and is used **for every ISBN search, and only for that**: from the Android app for the Google Books part of the search; from the website for searches in the SBN catalogue and in Google Books and to download the cover. If the proxy does not answer, that part of the search gives no results: the app does not ask the catalogues directly. Only this reaches the proxy: the search (the ISBN or, depending on the case, the SBN record code or the cover address, both derived from it), the IP address and the technical data of the request (from the Android app, the app\'s name and version; from the website, the type of browser, the preferred language and the website\'s address). The data passes through the Cloudflare instance the controller created for this purpose but **is not stored** by the proxy: the controller does not keep or look at request logs, and Cloudflare\'s Workers Logs are turned off. Legal basis: for the transit of data, your consent (GDPR Art. 6(1)(a)), which you give by turning on the online search and can withdraw at any time by turning off the switch at the top of this page, without affecting the searches made before (Art. 7(3)); for the security of the proxy and its key, the controller\'s legitimate interest (Art. 6(1)(f)), which you can object to (Art. 21). Your choice, with date and time, the date of the privacy notice and the app version, is saved only on this device, and you can show it yourself: the controller keeps no record of consents, so as not to collect data about the people who use Katáloga. The data is not used for any other purpose. Cloudflare processes it on the controller\'s behalf, as a processor; to protect its own network it acts instead as an independent controller and may keep technical data, also outside the European Union, under its privacy policy (cloudflare.com/privacypolicy). According to Cloudflare, the statistics it shows the controller are aggregate (number of requests and approximate geographic area). The catalogues the proxy queries (SBN, Google Books and, for covers on the website, Open Library) receive only the search, and not the IP address or the other technical data of whoever searches: to them the request comes from the proxy. The proxy\'s source code is published on GitHub: github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge';

  @override
  String get privacyHostingTitle => 'Website and downloads';

  @override
  String get privacyHosting =>
      'The website and the app files are hosted by GitHub, which like any hosting service sees the IP address of whoever opens them. The website\'s fonts too, including those for emoji and other alphabets, come from the website itself and not from Google Fonts.';

  @override
  String get privacyStorageTitle => 'Browser storage and cookies';

  @override
  String get privacyStorage =>
      'On the website, Katáloga uses the browser\'s storage only to work: your library, your settings, your Drive access if you use it and a copy of the website so it opens without a connection too. It uses no cookies of its own and no tracking tools; the only cookies may be those of the Google sign-in, and only if you use sync.';

  @override
  String get privacySecurityTitle => 'Security, children and changes';

  @override
  String get privacySecurity =>
      'All connections use HTTPS. The Google Books key is kept only in the proxy, never in the app, and the proxy is configured to accept only the searches Katáloga needs. There are no accounts, and for Drive Katáloga asks for the narrowest permission. Katáloga is not meant for children under 14, and children under 14 cannot give consent to the online search on their own. Today the controller keeps no personal data, apart from the messages received; if the controller ever needed to keep any other data, this notice would be updated first and the app would say so. In case of a data breach the controller would notify the Garante within 72 hours and, if the risk is high, the people concerned too. This notice may change: the date of the last update is in the full notice, and earlier versions are at github.com/giaflogit/kataloga/commits/main/PRIVACY.md';

  @override
  String get privacyRightsTitle => 'Controller and your rights';

  @override
  String get privacyRights =>
      'Data controller: Gianmarco Florio, author of Katáloga. The data you enter in Katáloga stays on your device (and, if you choose, in your Google Drive): you manage it, and you can view, change, export or delete it at any time from the app. The controller does not receive or keep this data. To exercise your rights under the GDPR (Articles 15-21, including the right to object to the part based on legitimate interest; you withdraw your consent to the online search yourself, with the switch at the top of this page) or for privacy questions, write to giaflogit@gmail.com: the controller answers within one month (extendable in the cases provided by law). Since the proxy\'s data is not kept, the controller may not be able to identify you: in that case the rights of Articles 15-20 do not apply, unless you provide information that allows you to be identified (Art. 11). If you write to the controller, your email address and message are used only to answer you: they stay in the controller\'s Gmail inbox (and so also in Google\'s services) and are deleted within 2 years of the request being closed. You can also lodge a complaint with the Italian data protection authority, the Garante per la protezione dei dati personali (garanteprivacy.it), or with the supervisory authority of the country where you live. Full privacy notice: github.com/giaflogit/kataloga/blob/main/PRIVACY.md';

  @override
  String get notFound => 'Not found';

  @override
  String get fieldIssue => 'Issue';

  @override
  String get fieldPublisher => 'Publisher';

  @override
  String get fieldIssueDateShort => 'Issue date';

  @override
  String get fieldPublishedShort => 'Published';

  @override
  String get fieldPages => 'Pages';

  @override
  String get fieldLanguage => 'Language';

  @override
  String get fieldFormat => 'Format';

  @override
  String get fieldSeries => 'Series';

  @override
  String get fieldGenre => 'Genre';

  @override
  String get fieldReadOn => 'Read on';

  @override
  String get fieldAddedOn => 'Added on';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get deleteItemTitle => 'Delete?';

  @override
  String deleteItemText(String title) {
    return '\"$title\" will be removed from your library.';
  }

  @override
  String get placeSet => 'Set';

  @override
  String get placeMove => 'Move';

  @override
  String get noLocationYet => 'No location set yet.';

  @override
  String ratingOf(int n) {
    return '$n out of 5';
  }

  @override
  String removeTag(String tag) {
    return 'Remove \"$tag\"';
  }

  @override
  String get addTag => 'Add a tag';

  @override
  String get addTagHelper =>
      'E.g. \"to give away\", \"cooking\", \"signed\". Press Enter to confirm';

  @override
  String get newMagazine => 'New magazine';

  @override
  String get newBook => 'New book';

  @override
  String get editMagazine => 'Edit magazine';

  @override
  String get editBook => 'Edit book';

  @override
  String get fieldMagazineTitle => 'Magazine name';

  @override
  String get fieldIssueNumber => 'Issue number';

  @override
  String get fieldIssueDate => 'Issue date';

  @override
  String get fieldCoverTitle => 'Cover title or theme';

  @override
  String get isbnHelper =>
      'Type it or scan the barcode: I\'ll look up the details in online catalogues';

  @override
  String get isbnHelperOff =>
      'Type it or scan the barcode (the online search is off)';

  @override
  String get searchCatalogsTooltip =>
      'Search the online catalogues and fill in the empty fields';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldSubtitle => 'Subtitle';

  @override
  String get fieldAuthors => 'Authors';

  @override
  String get authorsHelper => 'Separate several authors with commas';

  @override
  String get fieldYear => 'Year published';

  @override
  String get placeNotSet => 'Not set';

  @override
  String get placeNotSetHint =>
      'Choose the room, the piece of furniture and the shelf, or create them here';

  @override
  String get fieldPosition => 'Position on the shelf';

  @override
  String get positionHelper =>
      'Counting from the left; leave it empty to put it at the end';

  @override
  String get fieldLentTo => 'Lent to';

  @override
  String get changeCover => 'Change cover';

  @override
  String get addCover => 'Add cover';

  @override
  String get isbnIsMagazine =>
      'This is a magazine code: choose \"Magazine\" above';

  @override
  String get isbnInvalidDigits => 'Invalid code: check the digits';

  @override
  String get isbnInvalid =>
      'The ISBN is not valid: check the digits (there are 13, or 10 in older books).';

  @override
  String get catalogsNothingToAdd => 'The catalogues have nothing to add';

  @override
  String filledFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filled in $count empty fields',
      one: 'Filled in 1 empty field',
    );
    return '$_temp0: check and save';
  }

  @override
  String get notAnImage => 'This file doesn\'t look like an image';

  @override
  String alreadyHaveBook(String title) {
    return 'You already have this book: \"$title\".';
  }

  @override
  String alreadyHaveCopies(int count) {
    return 'You already have $count copies of this book.';
  }

  @override
  String get searchingCatalogs => 'Searching the online catalogues…';

  @override
  String dataFoundIn(String sources) {
    return 'Details found in $sources. Check them and press Save.';
  }

  @override
  String get catalogsOffline =>
      'I can\'t reach the online catalogues: are you offline? You can try again or fill in by hand.';

  @override
  String get isbnNotFound =>
      'This ISBN is not in the online catalogues: please fill in the fields yourself.';

  @override
  String isbnNotFoundSomeOffline(int count, String catalogs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'These didn\'t answer',
      one: 'This one didn\'t answer',
    );
    return 'I didn\'t find it in the other catalogues. $_temp0: $catalogs. You can try again or fill in the fields yourself.';
  }

  @override
  String get catalogSbn => 'the SBN catalogue of Italian libraries';

  @override
  String get sbnOnlyInApp =>
      'From the website I can\'t search the SBN catalogue of Italian libraries: the Android app searches it too.';

  @override
  String get scanHintBook => 'Point the camera at the book\'s barcode';

  @override
  String get scanHintMagazine => 'Point the camera at the magazine\'s barcode';

  @override
  String get scanMagazineCodeTitle => 'This is a magazine code';

  @override
  String get scanMagazineCodeText =>
      'A book needs its ISBN code, which starts with 978 or 979.';

  @override
  String get scanBookCodeTitle => 'This is a book code';

  @override
  String get scanBookCodeText =>
      'A magazine needs the code that starts with 977.';

  @override
  String get scanNotIsbnTitle => 'This is not an ISBN code';

  @override
  String get scanNotIsbnText =>
      'Look for the barcode with \"ISBN\" written above it, usually on the back.';

  @override
  String get home => 'Home';

  @override
  String get tapShelfWhere => 'Tap the shelf where it is.';

  @override
  String putIn(String name) {
    return 'Put in \"$name\"';
  }

  @override
  String newPlaceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'New room',
      'furniture': 'New piece of furniture',
      'shelf': 'New shelf',
      'other': 'New place',
    });
    return '$_temp0';
  }

  @override
  String addPlaceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'Add room',
      'furniture': 'Add furniture',
      'shelf': 'Add shelf',
      'other': 'Add place',
    });
    return '$_temp0';
  }

  @override
  String placeNameHint(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'E.g. Living room',
      'furniture': 'E.g. Big bookcase',
      'shelf': 'E.g. Shelf 3',
      'other': 'E.g. Blue box',
    });
    return '$_temp0';
  }

  @override
  String get newFurnitureHint =>
      'For example a bookcase, with its measurements';

  @override
  String get noPosition => 'No location';

  @override
  String get enterName => 'Enter a name';

  @override
  String get kindBookcase => 'Bookcase';

  @override
  String get kindWall => 'Wall shelves';

  @override
  String get kindOther => 'Other';

  @override
  String get columns => 'Columns';

  @override
  String get shelvesCountField => 'Shelves';

  @override
  String get wallShelvesCountField => 'Shelves';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get bookcaseRoughHelp =>
      'Rough measurements of the bookcase. Right after, you can give each shelf its own width, height and position, and add a corner side.';

  @override
  String get wallRoughHelp =>
      'Shelves hung on a wall, with no furniture around them. Right after, you can give each one its own width and position.';

  @override
  String get plainPlaceHelp =>
      'A piece of furniture, a box or another place, without a drawing.';

  @override
  String deletePlaceTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deletePlaceChildren => 'The places inside it will be deleted too.';

  @override
  String deletePlaceItemsNoPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count items here will be left without a location.',
      one: 'The item here will be left without a location.',
    );
    return '$_temp0';
  }

  @override
  String deletePlaceItemsMove(int count, String parent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count items here will move to \"$parent\".',
      one: 'The item here will move to \"$parent\".',
    );
    return '$_temp0';
  }

  @override
  String get bookcaseMeasures => 'Bookcase measurements';

  @override
  String get drawAsBookcase => 'Draw as a bookcase';

  @override
  String get describeHomeTitle => 'Describe your home';

  @override
  String get describeHomeText =>
      'Add the rooms, then the furniture in each room and the shelves in each piece of furniture. That way you will know exactly where every book is.';

  @override
  String get tapShelfCloseUp => 'Tap a shelf to see it up close.';

  @override
  String get shelfMeasuresButton => 'Shelf measurements and positions';

  @override
  String get leftToRight => 'From left to right';

  @override
  String get reorderHelp =>
      'To change the order, drag a book where you want it: with a finger, press and hold it for a moment; with a mouse, grab it and move it.';

  @override
  String get reorderHandleHelp =>
      'Drag a book by the dots on the right to change its place';

  @override
  String get dragToMove => 'Drag to change its place';

  @override
  String get dragSpineHint => 'Press and hold, then drag to move it';

  @override
  String get positionNotSet => 'Position not set';

  @override
  String placesInside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places inside',
      one: '1 place inside',
    );
    return '$_temp0';
  }

  @override
  String get shelvesSubtitle => 'Rooms, furniture and shelves in your home';

  @override
  String get emptyShelf => 'Empty shelf';

  @override
  String shelvesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shelves',
      one: '1 shelf',
    );
    return '$_temp0';
  }

  @override
  String cornerSides(int count) {
    return '$count corner sides';
  }

  @override
  String get sidesOpenNote =>
      'sides shown next to each other, as if the corner were opened out';

  @override
  String get viewSidesOpen => 'Show the sides opened out, next to each other';

  @override
  String get viewCorner => 'Show the corner as it is';

  @override
  String shelfFull(int percent) {
    return '$percent percent full';
  }

  @override
  String get removeShelvesTitle => 'Remove some shelves?';

  @override
  String removeShelvesText(String items) {
    return 'The shelves you removed hold $items: they will stay in the bookcase, but without a specific shelf.';
  }

  @override
  String get continueAction => 'Continue';

  @override
  String get freeHeight => 'Clear height';

  @override
  String freeHeightAuto(String value) {
    return 'Optional · now $value';
  }

  @override
  String get freeHeightHelp => 'Space above the books';

  @override
  String get freeHeightError => 'From 5 to 300, or empty';

  @override
  String wallShelfName(String index) {
    return 'Shelf $index';
  }

  @override
  String removeShelf(String index) {
    return 'Remove shelf $index';
  }

  @override
  String removeWallShelf(String index) {
    return 'Remove shelf $index';
  }

  @override
  String get fromLeftField => 'From left';

  @override
  String get fromRightField => 'From right';

  @override
  String get fromFloorField => 'From floor';

  @override
  String sideName(String index) {
    return 'Side $index';
  }

  @override
  String get overallMeasures => 'Overall measurements';

  @override
  String removeSide(String index) {
    return 'Remove side $index';
  }

  @override
  String get kindWallLong => 'Wall shelves';

  @override
  String get bookcaseWidth => 'Bookcase width';

  @override
  String get wallWidth => 'Wall width';

  @override
  String get bookcaseHeight => 'Bookcase height';

  @override
  String get wallHeight => 'Wall height';

  @override
  String get addShelf => 'Add a shelf';

  @override
  String get addWallShelf => 'Add a wall shelf';

  @override
  String measuresOf(String name) {
    return 'Measurements of \"$name\"';
  }

  @override
  String get bookcaseEditorHelp =>
      'Each shelf has its own measurements, in centimetres: the width, the clear height above it and the position (from the left or from the right, and from the floor). The shelf you are editing is highlighted in the drawing.';

  @override
  String get addCornerSide => 'Add a corner side';

  @override
  String get cornerHelp =>
      'For a corner bookcase or corner shelves: each side has its own measurements and shelves, and in the drawing the sides appear next to each other.';

  @override
  String todayAt(String time) {
    return 'today at $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'yesterday at $time';
  }

  @override
  String dateAt(String date, String time) {
    return 'on $date at $time';
  }

  @override
  String get syncing => 'Syncing…';

  @override
  String get syncTapToSync => 'Tap to sync with Google Drive';

  @override
  String get syncOfflineStatus =>
      'Offline: I\'ll sync as soon as you\'re back online';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get syncPending => 'Changes waiting to sync';

  @override
  String get syncDone => 'Synced with Google Drive';

  @override
  String get firstSyncTitle => 'There is already a library in your Drive';

  @override
  String firstSyncCounts(int remote, int local) {
    String _temp0 = intl.Intl.pluralLogic(
      remote,
      locale: localeName,
      other: 'Your Drive has $remote items',
      one: 'Your Drive has 1 item',
    );
    return '$_temp0, this device has $local. What would you like to do?';
  }

  @override
  String get firstSyncMerge => 'Merge the two (recommended)';

  @override
  String get firstSyncMergeText =>
      'A book that is in both is kept only once. Where they differ, the Drive wins.';

  @override
  String get firstSyncUseRemote => 'Use the one in your Drive';

  @override
  String firstSyncUseRemoteText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The $count items on this device are replaced by the ones in your Drive.',
      one: 'The item on this device is replaced by the ones in your Drive.',
    );
    return '$_temp0';
  }

  @override
  String get firstSyncUseLocal => 'Use the one on this device';

  @override
  String firstSyncUseLocalText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count items in your Drive are replaced by the ones here.',
      one: 'The item in your Drive is replaced by the ones here.',
    );
    return '$_temp0';
  }

  @override
  String get driveConnected =>
      'Google Drive connected: your library now syncs by itself.';

  @override
  String get disconnectTitle => 'Disconnect Google Drive?';

  @override
  String get disconnectText =>
      'Your library stops syncing. Your books stay on this device and in your Drive too, in the \"Katáloga\" folder.';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get syncIntro =>
      'Keep the same library on all your devices (smartphone, tablet, computer…), safe in your Google Drive. Your data only goes to your Drive, in a \"Katáloga\" folder: Katáloga does not see your other files, and the author neither receives nor sees your books.';

  @override
  String get syncNotAvailable =>
      'Sync with Google Drive is not active yet in this version. It will come with an update.';

  @override
  String get connectDrive => 'Connect Google Drive';

  @override
  String get connectHelp =>
      'A Google window opens: choose your account and allow access to the files created by Katáloga.';

  @override
  String get connectedAccount => 'Connected account';

  @override
  String lastSync(String when) {
    return 'Last synced $when';
  }

  @override
  String get notSyncedYet => 'Not synced yet';

  @override
  String get syncKeepOpen => 'Keep Katáloga open until it has finished.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncAutoHelp =>
      'It syncs by itself: when the app opens, a few seconds after every change and when you come back to the app. If you change the same book on two devices, the changes are merged.';

  @override
  String get syncBrowserHelp =>
      'In the browser, Google asks for confirmation once an hour: when needed, a cloud icon appears at the top for you to tap.';

  @override
  String massDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items on this device are missing from your Drive.',
      one: '1 item on this device is missing from your Drive.',
    );
    return '$_temp0';
  }

  @override
  String get massDeleteText =>
      'Maybe they were deleted on another device, or someone deleted the folder in your Drive. Before removing them here too, you decide.';

  @override
  String get massDeleteKeep => 'Keep them and put them back in your Drive';

  @override
  String get massDeleteDelete => 'Delete them here too';

  @override
  String syncMassDelete(int count) {
    return 'The cloud would delete $count items from this device: your confirmation is needed.';
  }

  @override
  String get syncCancelled => 'Sync cancelled.';

  @override
  String syncNewCount(int count) {
    return '$count new';
  }

  @override
  String syncUpdatedCount(int count) {
    return '$count updated';
  }

  @override
  String syncRemovedCount(int count) {
    return '$count removed';
  }

  @override
  String get syncUploaded => 'Changes saved to the cloud.';

  @override
  String get syncUpToDate => 'Everything is already up to date.';

  @override
  String syncFromCloud(String changes) {
    return 'From the cloud: $changes.';
  }

  @override
  String get progressPreparing => 'Preparing the data on this device…';

  @override
  String progressReading(String service) {
    return 'Reading the library in $service…';
  }

  @override
  String progressDownloadingCovers(int done, int total) {
    return 'Downloading covers: $done of $total';
  }

  @override
  String get progressUpdatingLocal => 'Updating the library on this device…';

  @override
  String progressUploadingCovers(String service, int done, int total) {
    return 'Uploading covers to $service: $done of $total';
  }

  @override
  String progressSaving(String service) {
    return 'Saving the library to $service…';
  }

  @override
  String get syncChooseFirst =>
      'There is already a library in the cloud: open cloud sync to choose what to do.';

  @override
  String syncConnectFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String syncFailedError(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get authNotActive =>
      'Sync with Google Drive is not active in this version.';

  @override
  String get authCancelled => 'Google sign-in cancelled.';

  @override
  String authFailed(String error) {
    return 'Google sign-in failed: $error';
  }

  @override
  String get authTapToSync => 'Tap to sync with Google Drive.';

  @override
  String get driveOffline =>
      'No Internet connection: I\'ll sync as soon as it\'s back.';

  @override
  String get driveAuthAgain =>
      'Google is asking again for permission to use your Drive.';

  @override
  String get driveFull =>
      'Your Google Drive is full: free up some space and try again.';

  @override
  String get driveNotEnabled =>
      'Google Drive is not enabled yet for Katáloga in the Google Cloud project.';

  @override
  String driveError(int code) {
    return 'Google Drive replied with an error ($code). Try again later.';
  }

  @override
  String get driveFileMissing =>
      'A Katáloga file in your Drive can no longer be found: try again.';

  @override
  String get driveCoversFolder => 'covers';

  @override
  String get cloudDamaged => 'The library file in the cloud is damaged.';

  @override
  String get cloudNotKataloga =>
      'The file in the cloud is not a Katáloga library.';

  @override
  String get cloudTooNew =>
      'The library in the cloud comes from a newer version of Katáloga: update the app and try again.';

  @override
  String get legalNotes => 'Legal notice';

  @override
  String get legalFirstTitle => 'Before you start';

  @override
  String get legalAccept => 'I have read and accept';

  @override
  String get legalIntro =>
      'Katáloga is free software, distributed free of charge under the GNU GPL version 3.';

  @override
  String get legalNoWarrantyTitle => 'No warranty';

  @override
  String get legalNoWarranty =>
      'The app is provided \"as is\", without warranty of any kind, express or implied: there is no guarantee that it works without errors or interruptions, or that it is fit for a particular purpose. It may contain errors and malfunctions.';

  @override
  String get legalDataTitle => 'Your data';

  @override
  String get legalData =>
      'Your data stays on your device and you are responsible for keeping it. It can be lost or damaged, for example because of an error in the app, an update, clearing the browser\'s data, uninstalling the app, a fault or loss of the device, or a sync problem. Save a backup often (⋮ › Save a backup) and keep a copy outside the device.';

  @override
  String get legalDriveTitle => 'Google Drive';

  @override
  String get legalDrive =>
      'If you turn on sync, Katáloga reads and writes in your Google Drive only its own \"Katáloga\" folder, with the library file and the covers, and cannot see your other files. The data goes directly from your device to your Drive: it is never sent to, collected or managed by the author, because it does not go through any server of the author\'s. Google\'s terms and privacy policy apply to Google Drive. More details in ⋮ › Privacy.';

  @override
  String get legalOthersTitle => 'Third-party services';

  @override
  String get legalOthers =>
      'Book details found through the ISBN search come from public catalogues run by third parties and may be incomplete or wrong: check them before saving. These catalogues and Google Drive do not depend on Katáloga and may change, stop or be discontinued at any time.';

  @override
  String get legalLiabilityTitle => 'Limitation of liability';

  @override
  String get legalLiability =>
      'To the maximum extent permitted by applicable law, the author and the contributors of Katáloga shall not be liable for any damage, direct or indirect, arising from the use of the app or the inability to use it, including loss of or damage to data, inaccurate data and malfunctions. This does not exclude or limit any liability that cannot be excluded or limited under applicable law.';

  @override
  String get legalLicenseTitle => 'License';

  @override
  String get legalLicense =>
      'The disclaimer of warranty (section 15) and the limitation of liability (section 16) of the GPLv3 also apply, interpreted according to section 17. The full license text is in the app, under ⋮ › About and version, in the list of licenses under \"Katáloga\". The source code, with the history of every change, and this notice are at github.com/giaflogit/kataloga.';

  @override
  String get legalContactTitle => 'Author and contact';

  @override
  String get legalContact =>
      'Katáloga is a project by Gianmarco Florio. For suggestions and reports, write to giaflogit@gmail.com.';

  @override
  String get shelfFullSwitch => 'Full shelf';

  @override
  String get shelfFullHelp =>
      'The recorded books take up the whole width: the drawing widens the spines to fill it, and the app learns how thick your books are.';

  @override
  String get shelfAlignLabel => 'Books aligned';

  @override
  String get alignLeft => 'Left';

  @override
  String get alignCenter => 'Centre';

  @override
  String get alignRight => 'Right';

  @override
  String calibrationThicker(int percent) {
    return 'Calibrated from full shelves: your books are on average $percent% thicker than estimated, and the drawing takes this into account on every shelf.';
  }

  @override
  String calibrationThinner(int percent) {
    return 'Calibrated from full shelves: your books are on average $percent% thinner than estimated, and the drawing takes this into account on every shelf.';
  }

  @override
  String get calibrationExact =>
      'Calibrated from full shelves: your books match the estimate.';

  @override
  String get shelfNotCalibrated =>
      'This shelf is left out of the calibration: for its width, the recorded books seem too few or too many.';

  @override
  String get onTheShelf => 'On the shelf';

  @override
  String get fieldHeightCm => 'Height (cm)';

  @override
  String get fieldThicknessCm => 'Thickness (cm)';

  @override
  String get sizeHelper => 'Optional: without them, the app uses an estimate';

  @override
  String get invalidCm => 'Enter centimetres, for example 21 or 2.5';

  @override
  String get spineColorLabel => 'Spine colour';

  @override
  String get spineColorAuto => 'Automatic';

  @override
  String get spineColorAutoHint =>
      'Automatic: taken from the cover, if there is one';

  @override
  String get fieldSize => 'Size';

  @override
  String sizeHeight(String cm) {
    return '$cm cm high';
  }

  @override
  String sizeThickness(String cm) {
    return '$cm cm thick';
  }

  @override
  String get colorWhite => 'White';

  @override
  String get colorCream => 'Cream';

  @override
  String get colorSand => 'Sand';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBurgundy => 'Burgundy';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorNavy => 'Navy blue';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorLightBlue => 'Light blue';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorDarkGreen => 'Dark green';

  @override
  String get colorOlive => 'Olive green';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorGrey => 'Grey';

  @override
  String get colorCharcoal => 'Charcoal';

  @override
  String get colorBlack => 'Black';

  @override
  String get selectItems => 'Select';

  @override
  String selectedCount(int count) {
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
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get exitSelection => 'Stop selecting';

  @override
  String get selectionHint => 'Tap the items you want, then “Edit”.';

  @override
  String get bulkEdit => 'Edit';

  @override
  String bulkTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'these $count items',
      one: 'this item',
    );
    return 'What do you want to do with $_temp0?';
  }

  @override
  String get bulkMove => 'Move to a shelf or place';

  @override
  String get bulkMoveHint =>
      'They go at the right-hand end, in the order you chose them';

  @override
  String get bulkSize => 'Height and thickness';

  @override
  String get bulkLookupSizes => 'Look up sizes in the catalogues';

  @override
  String get bulkLookupSizesHint =>
      'For books with an ISBN whose height is missing';

  @override
  String get bulkAddTag => 'Add a tag';

  @override
  String get bulkRemoveTag => 'Remove a tag';

  @override
  String get bulkMarkRead => 'Mark as read';

  @override
  String get bulkMarkUnread => 'Mark as to read';

  @override
  String bulkDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'these $count items',
      one: 'this item',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get bulkDeleteText =>
      'They are removed from the library with their covers. This cannot be undone.';

  @override
  String bulkDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items changed',
      one: '1 item changed',
    );
    return 'Done: $_temp0';
  }

  @override
  String bulkMoved(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items moved',
      one: '1 item moved',
    );
    return '$_temp0 to $place';
  }

  @override
  String bulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items deleted',
      one: '1 item deleted',
    );
    return '$_temp0';
  }

  @override
  String get bulkSizeHelp =>
      'Only the sizes you fill in change: leave empty what you don\'t want to touch.';

  @override
  String get bulkSizeClear => 'Remove the sizes (back to the estimate)';

  @override
  String get apply => 'Apply';

  @override
  String get stop => 'Stop';

  @override
  String lookupSizesProgress(int done, int total) {
    return 'Looking up sizes: $done of $total';
  }

  @override
  String lookupSizesResult(int found, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      found,
      locale: localeName,
      other: 'Sizes found for $found books',
      one: 'Sizes found for 1 book',
      zero: 'No sizes found',
    );
    return '$_temp0 (searched: $total).';
  }

  @override
  String get lookupSizesNone =>
      'None of the chosen items is a book with an ISBN and no height.';

  @override
  String get tagToRemove => 'Which tag should be removed?';

  @override
  String get dragToOtherShelfHelp =>
      'To move it to another shelf, drag it onto the drawing above.';

  @override
  String get dragBetweenShelvesHelp =>
      'To move a book to another shelf, drag it there: with a finger press and hold it for a moment, with a mouse just grab it.';

  @override
  String movedToShelf(String title, String place) {
    return '“$title” moved to $place';
  }

  @override
  String get undo => 'Undo';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get duplicateTooltip =>
      'Add another volume with the same details, for example from the same series';

  @override
  String get duplicateAgain => 'Duplicate again';

  @override
  String copyNoticeBook(String title) {
    return 'Copy of \"$title\": the shared details are already filled in. Add the new volume\'s ISBN (I\'ll look it up in the catalogs) and check the title and number.';
  }

  @override
  String copyNoticeMagazine(String title) {
    return 'Copy of \"$title\": the magazine\'s details are already filled in. Check the issue number and add the release date.';
  }
}
