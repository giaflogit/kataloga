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
  String get statusHave => 'I have it';

  @override
  String get statusNotMine => 'Borrowed & read';

  @override
  String get statusGone => 'Gone';

  @override
  String get fieldStatus => 'Status';

  @override
  String get statusTitle => 'Item status';

  @override
  String get statusHaveHint => 'It\'s at home and has a place on the shelves';

  @override
  String get statusNotMineHint =>
      'Read but not yours: borrowed from a friend or the library';

  @override
  String get statusGoneHint => 'You no longer have it: given away, sold, lost…';

  @override
  String get statusWishlistHint => 'You don\'t have it but would like to';

  @override
  String statusLeavesShelf(String place) {
    return 'It will leave its place in $place.';
  }

  @override
  String get statusNoPlace =>
      '“Borrowed & read” and “Gone” items have no place on the shelves.';

  @override
  String get fieldBorrowedFrom => 'Borrowed from';

  @override
  String get borrowedFromHelper =>
      'For example “City library” or a friend\'s name';

  @override
  String borrowedFromLine(String from) {
    return 'Borrowed from $from';
  }

  @override
  String get fieldGoneHow => 'How';

  @override
  String get fieldGoneOn => 'Gone on';

  @override
  String get fieldGoneTo => 'To whom';

  @override
  String get goneToHelper => 'The person, shop or charity';

  @override
  String get goneHowNotSaid => 'Not given';

  @override
  String get goneGift => 'Given away';

  @override
  String get goneSold => 'Sold';

  @override
  String get goneSwapped => 'Swapped';

  @override
  String get goneDonated => 'Donated';

  @override
  String get goneLost => 'Lost';

  @override
  String get goneNotReturned => 'Lent and never returned';

  @override
  String get goneOther => 'Other';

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
  String get titleStillSearching =>
      'Still looking up the details: wait, or type the title yourself';

  @override
  String get unsavedTitle => 'Not saved yet';

  @override
  String get unsavedNew =>
      'If you leave now, this volume won\'t be added to your library.';

  @override
  String get unsavedChanges => 'If you leave now, your changes will be lost.';

  @override
  String get leaveWithoutSaving => 'Leave without saving';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String saveFailed(String error) {
    return 'Couldn\'t save: $error';
  }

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
  String get importFromOtherApp => 'Import books';

  @override
  String get findMissingCovers => 'Find missing covers';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsEmpty =>
      'Once you have added some books, here you\'ll see how many you have, how many you have read, and which authors, genres and languages are the most common.';

  @override
  String get statsHome => 'At home';

  @override
  String get statsBooks => 'Books';

  @override
  String get statsMagazines => 'Magazines';

  @override
  String get statsRead => 'Read';

  @override
  String get statsToRead => 'To read';

  @override
  String get statsPages => 'Pages read';

  @override
  String get statsLoaned => 'On loan';

  @override
  String statsOverdue(int count) {
    return '$count overdue';
  }

  @override
  String get statsEveryone => 'Everyone';

  @override
  String get statsReading => 'Reading';

  @override
  String get statsPerYear => 'Read per year';

  @override
  String statsNoDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are marked as read without a date.',
      one: '1 is marked as read without a date.',
    );
    return '$_temp0';
  }

  @override
  String get statsRatings => 'Ratings';

  @override
  String statsStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String statsAverage(String value) {
    return 'Average rating: $value';
  }

  @override
  String get statsCollection => 'The items you have at home';

  @override
  String get statsAuthors => 'Most common authors';

  @override
  String get statsGenres => 'Genres';

  @override
  String get statsLanguages => 'Languages';

  @override
  String get statsPublishers => 'Most common publishers';

  @override
  String get statsDecades => 'Years of publication';

  @override
  String statsDecade(String from, String to) {
    return '$from-$to';
  }

  @override
  String statsBefore(String year) {
    return 'Before $year';
  }

  @override
  String get statsPlaces => 'Where they are';

  @override
  String get statsNotSaid => 'Not given';

  @override
  String get statsOthers => 'Others';

  @override
  String get statsSpent => 'Spent on purchases';

  @override
  String statsSpentNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $count items with a price.',
      one: 'From 1 item with a price.',
    );
    return '$_temp0';
  }

  @override
  String statsBar(String label, int count, int percent) {
    return '$label: $count ($percent%)';
  }

  @override
  String get photoTitle => 'Arrange books from a photo';

  @override
  String get photoIntro =>
      'To give your books a place without moving them one by one: take a photo of a shelf, an AI assistant writes the list of the books it sees, and Katáloga finds them among yours and puts them in that order.';

  @override
  String get photoStep1 => 'Take a photo of the shelf';

  @override
  String get photoStep1Text =>
      'Close and straight on, with readable spines. A few shelves at a time work best.';

  @override
  String get photoStep2 =>
      'Give the photo to an AI assistant, with this request';

  @override
  String get photoStep2Text =>
      'Use the one you prefer, as long as it can read images.';

  @override
  String get photoPrivacy =>
      'You send the photo to that service yourself, under its terms: Katáloga neither receives it nor sends it. Check that no people, documents or other personal things can be seen in it.';

  @override
  String get photoCopyPrompt => 'Copy the request';

  @override
  String get photoPromptCopied =>
      'Request copied: paste it into the AI assistant together with the photo.';

  @override
  String get photoShowPrompt => 'Read the request';

  @override
  String get photoStep3 => 'Bring the list back here';

  @override
  String get photoStep3Text =>
      'The file it made for you (.csv or .xlsx), or the text of its reply.';

  @override
  String get photoPrompt =>
      'I\'m sending you a photo of a bookshelf. Write the list of the books you can see in a CSV or Excel file I can download; if you can\'t create files, write the CSV in a text block.\n\nOne row per book, with these columns:\nshelf,position,title,author,publisher,series,isbn,isbn_reliability,notes\n\n- shelf: 1 is the highest one in the photo, then 2, 3 and so on.\n- position: 1 is the first book on the left; start again from 1 on each shelf.\n- author: first name and last name; if there is more than one, separate them with a semicolon.\n- Only write what you can read in the photo. Leave what you can\'t read empty and say so in the notes: don\'t guess, and don\'t add books you can\'t see.\n- isbn: only if you find it now in an online catalogue, never from memory. In isbn_reliability write High if title, author and publisher match, otherwise To check.\n- In the CSV, separate the columns with a comma and put the text in double quotes.';

  @override
  String get photoReviewTitle => 'Books in the photo';

  @override
  String get photoWhere => 'Where are these books?';

  @override
  String photoGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books',
      one: '1 book',
    );
    return '$_temp0';
  }

  @override
  String photoShelfNumber(String number) {
    return 'Shelf $number in the photo';
  }

  @override
  String photoShelfOther(String name) {
    return 'In the photo: $name';
  }

  @override
  String get photoShelfOnly => 'The books in the photo';

  @override
  String get photoChoosePlace => 'Choose the shelf';

  @override
  String get photoSure => 'Recognised';

  @override
  String get photoUnsure => 'To check';

  @override
  String get photoUnsureText =>
      'They look like one of your books, but I\'m not sure. Tap a row to choose the right one.';

  @override
  String get photoMissing => 'Not in your library';

  @override
  String get photoMissingText =>
      'If you select them, I\'ll add them with the details from the list. If you already have one, tap the row and point to it.';

  @override
  String photoInList(String title) {
    return 'In the photo: $title';
  }

  @override
  String photoInListAt(String title, String where) {
    return 'In the photo: $title ($where)';
  }

  @override
  String photoPosition(String shelf, int position) {
    return 'shelf $shelf, place $position';
  }

  @override
  String photoPositionNamed(String shelf, int position) {
    return '$shelf, place $position';
  }

  @override
  String photoNowIn(String place) {
    return 'Now in: $place';
  }

  @override
  String get photoHere => 'Already in its place';

  @override
  String photoReorder(int from, int to) {
    return 'On this shelf, from place $from to place $to';
  }

  @override
  String photoReorders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count change place on their shelf.',
      one: '1 changes place on its shelf.',
    );
    return '$_temp0';
  }

  @override
  String get photoLeft => 'On the shelf, but not in the photo';

  @override
  String get photoLeftText =>
      'They stay there, to the right of the others. If a spine couldn\'t be read, you can drag the book into place later.';

  @override
  String photoUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books in the photo have no title: they couldn\'t be read.',
      one: 'One book in the photo has no title: it couldn\'t be read.',
    );
    return '$_temp0';
  }

  @override
  String get photoNoPlace => 'No place yet';

  @override
  String get photoNew => 'To be added';

  @override
  String photoStatusNow(String status) {
    return 'Now “$status”: it becomes “I have it”';
  }

  @override
  String get photoChoose => 'Which book is it?';

  @override
  String get photoChooseSearch => 'Search your books';

  @override
  String get photoNotMine => 'It isn\'t in my library';

  @override
  String get photoNothing => 'No book found.';

  @override
  String photoArrange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arrange $count books',
      one: 'Arrange 1 book',
      zero: 'Choose the books to arrange',
    );
    return '$_temp0';
  }

  @override
  String photoMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are now in another place and will move.',
      one: '1 is now in another place and will move.',
    );
    return '$_temp0';
  }

  @override
  String photoAdds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are new and will be added.',
      one: '1 is new and will be added.',
    );
    return '$_temp0';
  }

  @override
  String photoDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books are in their place.',
      one: '1 book is in its place.',
    );
    return '$_temp0';
  }

  @override
  String get photoOnlyPosition =>
      'For books you already have, only the place changes.';

  @override
  String get privacy => 'Privacy';

  @override
  String get syncTitle => 'Cloud sync';

  @override
  String get saveBackup => 'Save a backup';

  @override
  String get restoreBackup => 'Restore from a backup';

  @override
  String get libraryTab => 'Books';

  @override
  String get shelvesTab => 'Bookcases';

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
  String get filterRead => 'Read';

  @override
  String get filterNotMine => 'Borrowed & read';

  @override
  String get filterGone => 'Gone';

  @override
  String get scrollLeft => 'More filters on the left';

  @override
  String get scrollRight => 'More filters on the right';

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
  String get feedbackMenu => 'Feedback';

  @override
  String get feedbackIntro =>
      'Do you have an idea, is something not working, or would you like to import your books from another app? Write it here.';

  @override
  String get feedbackIdea => 'An idea';

  @override
  String get feedbackProblem => 'A problem';

  @override
  String get feedbackImport => 'Import from another app';

  @override
  String get feedbackIdeaHint => 'What would you like to find in Katáloga?';

  @override
  String get feedbackProblemHint => 'What were you doing, and what happened?';

  @override
  String get feedbackImportHint =>
      'What kind of file does the app export (for example CSV)? There is no need to attach it: if it is needed, the author will ask you.';

  @override
  String get feedbackAppName => 'Name of the app';

  @override
  String get feedbackFromApp => 'Android app';

  @override
  String get feedbackFromSite => 'website';

  @override
  String feedbackAdded(String line) {
    return 'At the end of the message Katáloga adds only: “$line”.';
  }

  @override
  String get feedbackHow =>
      'Your mail app opens with the message already written: you read it again and send it yourself. The author of Katáloga sees your email address, and so can answer you. Your library is not sent. See ⋮ › Privacy.';

  @override
  String get feedbackOpenMail => 'Open mail';

  @override
  String get feedbackCopy => 'Copy the message';

  @override
  String get feedbackCopied =>
      'Message and address copied: paste them into a new email.';

  @override
  String get feedbackNoMailApp =>
      'I can\'t find a mail app: copy the message and paste it into a new email.';

  @override
  String get feedbackReport => 'Report it';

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
  String get gunTitle => 'Scan and keep going';

  @override
  String get gunSubtitle =>
      'With a USB or Bluetooth barcode scanner: one book after another, without touching the screen';

  @override
  String get gunIntro =>
      'Scan the barcodes one after another: each book saves itself, and its details arrive from the catalogues while you move on to the next one.';

  @override
  String get gunIntroOff =>
      'Scan the barcodes one after another: each book saves itself. The online search in the catalogues is off, so only the ISBN is saved and you fill in the rest. To turn it on: ⋮ › Privacy.';

  @override
  String get gunField => 'ISBN code';

  @override
  String get gunFieldHelper =>
      'The scanner types here. You can also type it yourself and press Enter.';

  @override
  String get gunPlace => 'Put the books in';

  @override
  String get gunPlaceNone => 'No place: choose it later';

  @override
  String gunSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved',
      one: '1 saved',
    );
    return '$_temp0';
  }

  @override
  String gunToComplete(int count) {
    return '$count to complete';
  }

  @override
  String get gunSearching => 'Searching the catalogues…';

  @override
  String get gunNotFound => 'Not in the catalogues: fill it in yourself';

  @override
  String get gunOffline => 'The catalogues are not answering: try again later';

  @override
  String get gunOff => 'Only the ISBN was saved: fill it in yourself';

  @override
  String get gunMagazine => 'It\'s a magazine: add the issue number';

  @override
  String get gunAlready => 'You already have it: not added';

  @override
  String gunOther(String status) {
    return 'Already here, but as “$status”';
  }

  @override
  String get gunNowHave => 'I have it now';

  @override
  String get gunWrong => 'This isn\'t a book code';

  @override
  String get gunAddCopy => 'Add another copy';

  @override
  String get gunComplete => 'Complete';

  @override
  String get gunRetry => 'Search again';

  @override
  String get gunRemove => 'Remove from the library';

  @override
  String gunRemoved(String title) {
    return '\"$title\" is no longer in your library.';
  }

  @override
  String gunPlaceholder(String isbn) {
    return 'To be completed (ISBN $isbn)';
  }

  @override
  String gunPlaceholderMagazine(String issn) {
    return 'Magazine to be completed (ISSN $issn)';
  }

  @override
  String get fillByHand => 'Fill in by hand';

  @override
  String get addPrivacyNote =>
      'In the request to the catalogues (SBN, Google Books, Open Library) I only put the ISBN, never your library, and I send it through the Katáloga proxy, so the catalogues do not see your IP address. Details in';

  @override
  String get onlineLookupSwitch => 'Online search in the catalogues';

  @override
  String get onlineLookupOnHint =>
      'On: with the ISBN I look up the book\'s details in the catalogues, through the Katáloga proxy. Turning it off withdraws your consent.';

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
      'With the online search Katáloga fills in the record for you, by looking up the book in the SBN catalogue, Google Books and Open Library, through the Katáloga proxy.\n• In the request it puts only the ISBN, never your library.\n• The catalogues only see the proxy, not your IP address.\n• The proxy does not store the requests.\nThe search stays off until you turn it on. You can change your mind at any time with the switch in ⋮ › Privacy.';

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
  String backupDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Backup downloaded: $_temp0. You\'ll find it among your browser\'s downloads (usually in the Downloads folder): keep a copy outside this device too.';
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
  String get backupWebOnly =>
      'On the website, even if you install it as an app, your library is kept only in this browser\'s storage: if you clear your browsing data, use a private window or switch browser or computer, it won\'t be there.';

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
      'This backup is in a format the web version cannot read. Import it from the Android app.';

  @override
  String importDatabaseError(String error) {
    return 'Cannot read the database: $error';
  }

  @override
  String get importJsonInvalid => 'The JSON file is not valid.';

  @override
  String get importJsonEmpty => 'The JSON file has no books in it.';

  @override
  String get importCsvUnknown =>
      'I can\'t find a list of books in this file: it needs at least a column called “Title”.';

  @override
  String get importCsvEmpty => 'This file has no books in it.';

  @override
  String get importOldExcel =>
      'Katáloga cannot read old .xls Excel files or password-protected ones. Open it in Excel or LibreOffice and save it as .xlsx or .csv.';

  @override
  String get importExcelDamaged =>
      'This Excel file is damaged and cannot be read.';

  @override
  String get importUnknownFile =>
      'This file is not a list of books that Katáloga can read.';

  @override
  String get importReadingTag => 'currently reading';

  @override
  String get csvYes => 'yes';

  @override
  String get csvNo => 'no';

  @override
  String get csvFileWord => 'list';

  @override
  String handylibConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count books from HandyLib?',
      one: 'Import 1 book from HandyLib?',
    );
    return '$_temp0';
  }

  @override
  String get handylibConfirmIntro =>
      'This is how Katáloga handles HandyLib data. You will also find these explanations in the Guide, under “Importing from HandyLib”.';

  @override
  String get handylibRules =>
      '• Each row of the file becomes a book. Title, subtitle, publisher, format, pages, language, ISBN, summary and genre go into the fields with the same name.\n• Authors: HandyLib writes them as \"Last, First\", separated by \";\". Katáloga writes them as \"First Last\": \"Rossi, Anna; Bianchi, Marco\" become two authors, \"Anna Rossi\" and \"Marco Bianchi\".\n• Series and volume become a single series, with the number after a comma, for example \"Series, 12\". This way \"Duplicate\" can move on to the next volume.\n• Publication date: a full date becomes year-month-day, for example \"2019-05-02\"; a year on its own stays as it is.\n• The other dates (added, read, loans) are read in the format chosen in HandyLib, which is written in the file itself (for example month/day/year).\n• Rating: HandyLib uses decimals, Katáloga whole stars, so the rating is rounded: 4.1 becomes 4 stars, 4.5 becomes 5.\n• Tags: \"#essays #gardens\" become the tags \"essays\" and \"gardens\", without the \"#\".\n• Read: the book is marked as read if HandyLib marks it as read or it has a date when you finished reading it, which becomes the read date.\n• Position: the location (\"Location\" column) and the shelf (\"BookShelf\" column) become places in “Bookcases”, one inside the other, for example \"Study › Shelf A\"; if there is only one, it becomes a place of its own. You can then move them into the right room or piece of furniture.\n• Loans: a book you had lent is marked as lent, to the same person and with the same return date; a book you had borrowed is marked “Borrowed & read”, with the person\'s name in “Borrowed from”; the return date and the position it had in HandyLib go into the notes.\n• Anything without a field of its own in Katáloga goes into the book\'s notes, one item per line: comments, the page you had reached, when you started reading, favourite, price, edition, contributors, Dewey classification, internal barcode.\n• Not imported: covers (the file only has links to the sites HandyLib took them from, and the photos stay on the device), links to online shops and HandyLib\'s settings. You can look for the covers afterwards with ⋮ › Find missing covers.\n• Books you already have (same ISBN, or same title and authors) are not added a second time: you can import the same file again without creating duplicates.';

  @override
  String get importConfirm => 'Import';

  @override
  String get exportCsv => 'Export a list';

  @override
  String get exportText =>
      'I\'ll save a CSV file with the written details of all your items: title, authors, ISBN, location, reads, loans, purchases, notes. You can open it with Excel, LibreOffice or Google Sheets, and import it again.\n\nCovers, colours and furniture don\'t fit in it: for a copy of everything use ⋮ › Save a backup.\n\nThe file also contains people\'s names (readers, owners, loans), the places in your home, the prices and your notes: keep that in mind before giving it to others. To show your books to someone there is ⋮ › Share your library.';

  @override
  String get exportSave => 'Save the list';

  @override
  String get exportWhere => 'Where to save the list';

  @override
  String exportSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'List saved: $count items.',
      one: 'List saved: 1 item.',
    );
    return '$_temp0';
  }

  @override
  String exportDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'List downloaded: $count items. You\'ll find it among your browser\'s downloads.',
      one: 'List downloaded: 1 item. You\'ll find it among your browser\'s downloads.',
    );
    return '$_temp0';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportEmpty => 'There are no items to export yet.';

  @override
  String get shareTitle => 'Share your library';

  @override
  String get shareShelves => 'Bookshelf';

  @override
  String get shareCovers => 'Covers';

  @override
  String get shareCatalog => 'Catalogue';

  @override
  String get shareCatalogHint =>
      'After this page, the books with cover, title, author, publisher and year.';

  @override
  String get shareWhich => 'Which books';

  @override
  String shareHome(int count) {
    return 'At home ($count)';
  }

  @override
  String shareRead(int count) {
    return 'Read ($count)';
  }

  @override
  String shareFavourites(int count) {
    return 'Favourites, 4 or 5 stars ($count)';
  }

  @override
  String shareWished(int count) {
    return 'Wishlist ($count)';
  }

  @override
  String shareChosen(int count) {
    return 'Chosen by me ($count)';
  }

  @override
  String get shareChoose => 'I\'ll choose them…';

  @override
  String get shareChooseTitle => 'Choose the books';

  @override
  String shareChooseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use $count books',
      one: 'Use 1 book',
      zero: 'Choose at least one book',
    );
    return '$_temp0';
  }

  @override
  String get shareNameLabel => 'Title';

  @override
  String get shareNameHome => 'My library';

  @override
  String get shareNameRead => 'Books I have read';

  @override
  String get shareNameFavourites => 'My favourite books';

  @override
  String get shareNameWished => 'My wishlist';

  @override
  String get shareNameChosen => 'My books';

  @override
  String get shareCount => 'Show how many there are';

  @override
  String get shareOrder => 'Sorted by';

  @override
  String get shareByAuthor => 'Author';

  @override
  String get shareByTitle => 'Title';

  @override
  String get shareByColor => 'Colour';

  @override
  String get shareShape => 'Format';

  @override
  String get sharePortrait => 'Portrait';

  @override
  String get shareStory => 'Story, full screen';

  @override
  String get shareMore => 'Also show in the catalogue';

  @override
  String get shareMoreRating => 'Rating';

  @override
  String get shareMorePlace => 'Place at home';

  @override
  String get shareMoreNotes => 'Notes';

  @override
  String get shareMoreLoans => 'Loans';

  @override
  String get shareMorePrices => 'Prices';

  @override
  String get shareMoreOff => 'They stay out unless you choose them.';

  @override
  String get shareMoreOn => 'Whoever receives the catalogue will see them.';

  @override
  String shareHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books do not fit. Choose fewer, or use the PDF catalogue.',
      one: 'One book does not fit. Choose fewer, or use the PDF catalogue.',
    );
    return '$_temp0';
  }

  @override
  String get shareNobody => 'No books to show: choose at least one.';

  @override
  String get shareEmpty => 'There are no items to share yet.';

  @override
  String get sharePrivacy =>
      'It is made on this device and Katáloga does not receive it. You decide who to send it to.';

  @override
  String get shareRights =>
      'Covers belong to publishers and authors: use them to talk about your books, not to sell.';

  @override
  String get shareAction => 'Share';

  @override
  String get shareCreate => 'Create the catalogue';

  @override
  String shareCreating(int done, int total) {
    return 'Preparing the catalogue: $done of $total';
  }

  @override
  String get shareReady => 'The catalogue is ready';

  @override
  String shareReadyText(String books, String size) {
    return '$books, in a PDF file of $size.';
  }

  @override
  String shareSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String shareDownloaded(String name) {
    return 'Downloaded: $name. You will find it in your browser\'s downloads.';
  }

  @override
  String shareFailed(String error) {
    return 'I could not create the file: $error';
  }

  @override
  String get bulkShare => 'Share';

  @override
  String get bulkShareHint => 'A picture or a PDF catalogue of these items';

  @override
  String get importIntro =>
      'Add to your library the books you already have in another app, an Excel sheet or a list. You check them before they are saved.';

  @override
  String get importFileTitle => 'Choose a file';

  @override
  String get importFileFormats =>
      'Exports from Goodreads, LibraryThing and HandyLib (.csv), Excel (.xlsx) or .csv lists with at least a “Title” column, Katáloga\'s own CSV list, and backups of some other apps (.zip, .sqlite, .json).';

  @override
  String get importPasteTitle => 'Paste a list';

  @override
  String get importPasteText =>
      'For example copied from a spreadsheet or from an AI assistant\'s reply. The first row must have the column names.';

  @override
  String get importPasteHint => 'Paste the list here';

  @override
  String get importPhotoTitle => 'Start from a photo of the shelf';

  @override
  String get importPhotoText =>
      'An AI assistant of your choice reads the spines and writes the list; you bring it back here.';

  @override
  String get importContinue => 'Continue';

  @override
  String get listTitle => 'Check the list';

  @override
  String listFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books in the list',
      one: '1 book in the list',
    );
    return '$_temp0';
  }

  @override
  String get listGoodreads =>
      'Reads, ratings, reviews (in the notes) and Goodreads shelves (as tags) come along too. Goodreads doesn\'t say which books you actually own: the ones you have read come in as “I have it”. If you don\'t own some of them, you can change the status later, even for many at once.';

  @override
  String get listLibraryThing =>
      'Reads, ratings, tags, purchases and loans come along too. Books in the “Wishlist” collection go to your wishlist, and those in “Read but unowned” come in as “Borrowed & read”.';

  @override
  String get listOwn =>
      'This list was saved by Katáloga. Here you can add books: the ones already there don\'t change. To get everything back as it was, covers and furniture included, use ⋮ › Restore from a backup.';

  @override
  String get listOther =>
      'I recognised the columns by their names. Check that titles and authors are in the right place.';

  @override
  String listUnknownColumns(String names) {
    return 'Columns I don\'t know and won\'t import: $names.';
  }

  @override
  String listUntitled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows without a title were skipped.',
      one: '1 row without a title was skipped.',
    );
    return '$_temp0';
  }

  @override
  String listWrongIsbns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ISBNs are not valid and are not imported',
      one: '1 ISBN is not valid and is not imported',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'books are',
      one: 'book is',
    );
    return '$_temp0; the $_temp1.';
  }

  @override
  String listWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count books that are “to-read” on Goodreads',
      one: 'The book that is “to-read” on Goodreads',
    );
    return '$_temp0';
  }

  @override
  String listIsbnToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use the $count ISBNs to be checked too',
      one: 'Use the ISBN to be checked too',
    );
    return '$_temp0';
  }

  @override
  String get listIsbnToCheckText =>
      'The list itself says they are not certain. If you leave this off, you\'ll find them in the book\'s notes.';

  @override
  String listIsbnNote(String isbn) {
    return 'ISBN to check: $isbn';
  }

  @override
  String get listPlace => 'Where to put them';

  @override
  String get listPlaceAsListed => 'As written in the list';

  @override
  String get listAll => 'All';

  @override
  String get listAlready => 'Already in your library';

  @override
  String get listTwice => 'Repeated in the list';

  @override
  String listAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count books',
      one: 'Add 1 book',
      zero: 'Choose the books to add',
    );
    return '$_temp0';
  }

  @override
  String listAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books added.',
      one: '1 book added.',
    );
    return '$_temp0';
  }

  @override
  String handylibVolume(String number) {
    return 'Volume $number';
  }

  @override
  String handylibPageRead(int page) {
    return 'Read up to page $page';
  }

  @override
  String handylibStarted(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Started reading on $dateString';
  }

  @override
  String get handylibFavorite => 'Favourite';

  @override
  String handylibPrice(String price) {
    return 'Price: $price';
  }

  @override
  String handylibEdition(String edition) {
    return 'Edition: $edition';
  }

  @override
  String handylibContributors(String names) {
    return 'Contributors: $names';
  }

  @override
  String handylibDdc(String code) {
    return 'Dewey classification: $code';
  }

  @override
  String handylibBarcode(String code) {
    return 'Internal barcode: $code';
  }

  @override
  String handylibPlace(String place) {
    return 'Position in HandyLib: $place';
  }

  @override
  String handylibReturnBy(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'To be returned by $dateString';
  }

  @override
  String get privacyOpening => 'Your privacy is essential to Katáloga!';

  @override
  String get privacyCommitment =>
      'The controller has worked to offer a service designed from the start to protect your privacy (\"privacy by design\" and \"by default\") and to process only the data that is strictly necessary (data minimisation): no account is needed; your library stays on your device; online search stays off until you turn it on; searches go through the Katáloga proxy, which is needed for technical reasons and has been set up not to keep the content of the searches and not to show your IP address to the catalogues; Google Drive is used only if you connect it; and the code of Katáloga and of its proxy is public, so anyone can check how it works.';

  @override
  String get privacyIntro =>
      'Katáloga requires no registration or account, shows no ads and collects no statistics about the people who use it. The data controller (Gianmarco Florio, author of Katáloga) does not keep any data about the people who use it, apart from a technical log that Cloudflare keeps for 31 days (see \"The Katáloga proxy\"), and does not use it to profile anyone. On the controller\'s side there are only two possible kinds of processing: the technical transit of ISBN searches through the proxy, **only if they are turned on** (see \"The Katáloga proxy\"), and any messages you write to the controller. Your library stays on this device, in the backup files, CSV lists, pictures and PDF catalogues you save or share and, if you connect it, in your Google Drive. The Android app is excluded from Android\'s automatic backup to your Google account.';

  @override
  String get privacyIsbnTitle => 'ISBN search';

  @override
  String get privacyIsbn =>
      'The ISBN search is optional and stays off until you give your consent: the first time it would be needed, Katáloga asks you, and you can turn it on or off whenever you like with the switch at the top of this page. When it is off, you type in the book\'s details. When it is on, and only when you look up a book, Katáloga searches for its details (title, authors, publisher, cover…) in three public catalogues: the SBN catalogue of Italian libraries (ICCU, in Italy), Google Books (Google, United States) and Open Library (Internet Archive, United States). In the request it puts only the ISBN, never your library.\nFrom the Android app and from the website, **every request to the catalogues goes through the proxy**, including those for the covers: the catalogues see the request coming from the proxy and **do not see your IP address** or any other data that could identify you. Each one processes the requests under its own privacy policy. If the proxy does not answer, the app never asks the catalogues directly.\nKatáloga is not meant for children under 14, and children under 14 cannot give consent to the online search on their own.';

  @override
  String get privacyBridgeTitle => 'The Katáloga proxy';

  @override
  String get privacyBridge =>
      'The proxy is a small service on Cloudflare run by the controller, and is used **for every ISBN search, and only for that**. Only this reaches it: the search (the ISBN or data derived from it, such as the cover address), your IP address and a few technical details of the request (for example the version of the app or of the browser). The data **is not stored** by the proxy and is not used for any other purpose. Cloudflare does, however, automatically keep a technical log of every request (date and time, IP address, country, the catalogue queried and some technical data about the connection), but **not the book searched for**: according to Cloudflare it deletes itself after 31 days, and it cannot be turned off. The controller looks at it only for technical problems or abuse of the proxy.\nLegal basis: for the search, your consent (GDPR Art. 6(1)(a)), which you can withdraw at any time by turning off the switch at the top of this page, without affecting the searches made before; for the security of the proxy, including the technical log, the controller\'s legitimate interest (Art. 6(1)(f)), which you can object to (Art. 21): since it is part of how the proxy works, in practice objecting means leaving the online search off and filling in by hand. Your choice is saved only on your device, with date and time, and you can change it whenever you like in ⋮ › Privacy.\nCloudflare processes the data on the controller\'s behalf, as a processor, and for the security of its own network as an independent controller (cloudflare.com/privacypolicy), also outside the European Union. The proxy\'s code is public: github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge';

  @override
  String get privacyDrive =>
      'If you connect Google Drive, your library is copied to your Drive, in a \"Katáloga\" folder, and Katáloga can only see the files it creates. The data goes straight from the device to your Drive and is processed by Google under its privacy policy (policies.google.com/privacy): the controller neither receives nor sees it. You can disconnect Drive whenever you like. On the website, Google\'s sign-in script is downloaded only if you open the sync page or if sync is turned on.';

  @override
  String get privacySiteTitle => 'Website, browser and camera';

  @override
  String get privacySite =>
      'The website and the app files are hosted by GitHub, which sees the IP address of whoever opens them and logs it for the security of its own service, as an independent controller. When you open the website, the browser contacts only GitHub.\nOn the website, Katáloga uses the browser\'s storage only to work (your library, your settings and your Drive access): it is strictly necessary, so no consent is needed. It uses no cookies of its own and no tracking tools; the only cookies may be those of the Google sign-in, if you use sync.\nThe camera is only used to read the barcode, right on the device: the images are not saved or sent to anyone.';

  @override
  String get privacyEmailTitle => 'If you write to the controller';

  @override
  String get privacyEmail =>
      'Your email address and message are used only to answer you and, if you send a suggestion or a report, to improve Katáloga; giving your name is optional. Legal basis: for requests about your rights, the legal obligation to answer (GDPR Art. 6(1)(c)); for other questions, suggestions and reports, the legitimate interest in answering and in improving Katáloga (Art. 6(1)(f)). Messages stay in the controller\'s Gmail inbox (Google processes them as the email service provider) and are deleted within 2 years of the request being closed, to be able to show that you were answered in case of disputes.';

  @override
  String get privacyRightsTitle => 'Your rights';

  @override
  String get privacyRights =>
      'You manage your library yourself: you can view, change, export or delete it at any time from the app. The controller does not receive it, so cannot do this for you. To exercise your rights under the GDPR (access, rectification, erasure, restriction, portability and objection: Articles 15-21) or for privacy questions, write to giaflogit@gmail.com: the controller answers within one month (extendable in the cases provided by law). Since the controller keeps no data that identifies you, it may not be possible to recognise you among the people who made a search: in that case the rights of Articles 15-20 apply only if you provide information that allows you to be identified, for example your IP address and the day of the search (Art. 11). You can also lodge a complaint with the Italian data protection authority, the Garante per la protezione dei dati personali (garanteprivacy.it), or with the supervisory authority of the country where you live.\nFull privacy notice, with the date of the last update and all earlier versions: github.com/giaflogit/kataloga/blob/main/PRIVACY.md';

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
  String get fieldLoanDue => 'Due back by';

  @override
  String get loanDueNeedsName => 'Enter who you lent it to, or clear the date.';

  @override
  String loanUntil(String who, String date) {
    return '$who · due $date';
  }

  @override
  String loanLate(String who, String date) {
    return '$who · overdue ($date)';
  }

  @override
  String loanDueOn(String date) {
    return 'Due back by $date';
  }

  @override
  String loanLateDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: 'It was due back yesterday',
    );
    return '$_temp0';
  }

  @override
  String loanDueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: 'Due back tomorrow',
      zero: 'Due back today',
    );
    return '$_temp0';
  }

  @override
  String get loanNoDue => 'No return date: you can add one with “Edit”.';

  @override
  String get loanReturned => 'Returned';

  @override
  String loanReturnedDone(String title) {
    return '\"$title\" is no longer on loan.';
  }

  @override
  String overdueLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books you lent are overdue.',
      one: 'A book you lent is overdue.',
    );
    return '$_temp0';
  }

  @override
  String get overdueShow => 'Show';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get changeCover => 'Change cover';

  @override
  String get addCover => 'Add cover';

  @override
  String get deleteCover => 'Remove cover';

  @override
  String get restoreCover => 'Put the cover back';

  @override
  String get coverDeletedOnSave =>
      'The cover is removed when you save. You can add another one whenever you like.';

  @override
  String get purchaseSection => 'Purchase';

  @override
  String get fieldPurchasePrice => 'Purchase price';

  @override
  String get fieldPurchaseDate => 'Purchase date';

  @override
  String get fieldPurchaseStore => 'Shop';

  @override
  String get purchaseStoreHelper => 'Where you bought it, online too';

  @override
  String get invalidPrice => 'Enter an amount, for example 12.50';

  @override
  String get currency => 'Currency';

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
  String get describeHomeTitle => 'Describe your home';

  @override
  String get describeHomeText =>
      'Add the rooms, then the furniture in each room and the shelves in each piece of furniture. That way you will know exactly where every book is.';

  @override
  String get tapShelfCloseUp => 'Tap a shelf to see it up close.';

  @override
  String get shelfMeasuresButton => 'Shelf measurements and positions';

  @override
  String shelfMeasures(String name, String width, String height) {
    return '$name: $width cm wide, $height cm clear height';
  }

  @override
  String shelfMeasuresWidth(String name, String width) {
    return '$name: $width cm wide';
  }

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
  String get shelvesViewList => 'List';

  @override
  String get shelvesViewHouse => 'Whole house';

  @override
  String get shelvesViewRoom => 'Whole room';

  @override
  String get shelvesViewHelp =>
      'All furniture drawn to the same scale. Tap a shelf or a drawer to see it up close, or the name of a piece of furniture to open it.';

  @override
  String get notDrawn => 'Not drawn';

  @override
  String get emptyShelf => 'Still empty';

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
    return 'The shelves you removed hold $items: they will stay in this piece of furniture, but without a specific shelf.';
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
  String get bulkPurchase => 'Purchase details';

  @override
  String get bulkPurchaseHint => 'Same shop, date or price for all';

  @override
  String get bulkPurchaseHelp =>
      'Fill in only what you want to change: whatever you leave empty stays as it is in each item.';

  @override
  String get bulkPurchaseClear => 'Clear the purchase details from all';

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
  String get bulkStatus => 'Change status';

  @override
  String get bulkStatusHint => 'I have it, Borrowed & read, Gone or Wishlist';

  @override
  String get bulkStatusDetails =>
      'What you write applies to all the chosen items. Those with a place on the shelves leave it.';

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
  String get coversAllPresent => 'All items already have a cover.';

  @override
  String coversNoIsbn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items have no cover',
      one: '1 item has no cover',
    );
    return '$_temp0, but none has a valid ISBN, which is needed to look for it online. You can add it by hand: open the item, tap “Edit” and then “Add cover”.';
  }

  @override
  String get coversOffNotice =>
      'Online search in the catalogues is off: to look for covers, turn it on with the switch in ⋮ › Privacy.';

  @override
  String get coversConfirmTitle => 'Look for missing covers?';

  @override
  String coversConfirmText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books with an ISBN have no cover',
      one: '1 book with an ISBN has no cover',
    );
    return '$_temp0: Katáloga will look for it online, one book at a time, first in Open Library and then, if needed, in Google Books.';
  }

  @override
  String coversConfirmSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more items without a cover have',
      one: 'One more item without a cover has',
    );
    return '$_temp0 no valid ISBN: for those, add the cover by hand from the item.';
  }

  @override
  String coversConfirmRules(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'about $minutes minutes',
      one: 'about a minute',
    );
    return '• The covers you already have are never changed.\n• At the end you see the covers found and choose which ones to save.\n• It will take $_temp0: keep Katáloga open. You can stop whenever you like.';
  }

  @override
  String get coversStart => 'Look for covers';

  @override
  String get coversProgressTitle => 'Looking for covers';

  @override
  String coversProgress(int done, int total) {
    return 'Searched: $done of $total';
  }

  @override
  String coversFoundSoFar(int found) {
    return 'Covers found: $found';
  }

  @override
  String get coversStopping => 'Stopping after this book…';

  @override
  String coversResultTitle(int found) {
    String _temp0 = intl.Intl.pluralLogic(
      found,
      locale: localeName,
      other: '$found covers found',
      one: '1 cover found',
      zero: 'No covers found',
    );
    return '$_temp0';
  }

  @override
  String coversSearched(int searched, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      searched,
      locale: localeName,
      other: 'Searched $searched books',
      one: 'Searched 1 book',
    );
    return '$_temp0 out of $total.';
  }

  @override
  String coversNotFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For $count books the catalogues have no cover yet',
      one: 'For 1 book the catalogues have no cover yet',
    );
    return '$_temp0: you can try again later on.';
  }

  @override
  String coversUnreachable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For $count books a catalogue didn\'t answer',
      one: 'For 1 book a catalogue didn\'t answer',
    );
    return '$_temp0: try again later.';
  }

  @override
  String get coversOffline =>
      'The search stopped because the network or the Katáloga proxy isn\'t answering. Try again later.';

  @override
  String get coversReviewHint =>
      'Tap any wrong covers to leave them out: only the ticked ones are saved.';

  @override
  String coversSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count covers',
      one: 'Save 1 cover',
      zero: 'Save',
    );
    return '$_temp0';
  }

  @override
  String get coversDiscard => 'Don\'t save';

  @override
  String coversSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count covers saved.',
      one: '1 cover saved.',
      zero: 'No covers saved.',
    );
    return '$_temp0';
  }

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

  @override
  String get guideTab => 'Guide';

  @override
  String get guideIntro =>
      'Katáloga helps you catalogue the books and magazines you have at home and always know where they are: room, piece of furniture, shelf and position on the shelf.';

  @override
  String get guideIntroHint =>
      'Type above what you want to know, in your own words, or tap a topic to read how it works.';

  @override
  String get guideSearchHint => 'Search the Guide';

  @override
  String get guideSearchBest => 'The best match';

  @override
  String get guideSearchOthers => 'Other paragraphs that may help';

  @override
  String get guideSearchWhole => 'Read the whole topic';

  @override
  String get guideSearchLess => 'Show only the paragraph';

  @override
  String guideSearchNothing(String query) {
    return 'I can\'t find a paragraph in the Guide for “$query”.';
  }

  @override
  String get guideSearchNothingHint =>
      'Try other words, or tap the X to see all the topics. If an explanation is missing, tell the author:';

  @override
  String get guideStartTitle => 'Getting started';

  @override
  String get guideStart =>
      'Katáloga has four sections, at the bottom (on wide screens, on the left):\n• “Books”: the list of all your books and magazines, with search, filters and the choice of view;\n• “Bookcases”: the rooms, furniture and shelves of your home, with the bookcases drawn to scale and the books on them;\n• “Readers”: optional, for a library shared at home (whose each book is and who has read it);\n• “Guide”: this guide. In the box at the top you can search for an explanation in your own words; what you type stays on the device.\n\nAt the top of “Books” there are the flags to change language and the ⋮ menu, with backup, sync, importing books, statistics, privacy and version information. If you turn on sync, a cloud next to them shows its status.\n\nYou can start from the books or from the bookcases: missing places can also be created while you add a book.\n\nYour data stays on this device: save a backup often (see “Backup and restore”).';

  @override
  String get guideAddTitle => 'Adding a book or magazine';

  @override
  String get guideAdd =>
      'In “Books” tap “Add”, at the bottom right, and choose how:\n• “Scan the barcode”: point the camera at the barcode, usually on the back;\n• “Type the ISBN”: type the digits printed under the barcode or in the first pages (13, or 10 in older books);\n• “Scan and keep going”: with a USB or Bluetooth barcode scanner, for many books in a row (see “Many books in a row with a barcode scanner”);\n• “Fill in by hand”: type the details yourself.\n\nWith the ISBN, if online search is on, Katáloga looks the book up in the catalogues as soon as the ISBN is complete and fills in title, authors, publisher, year, cover and, when it finds them, the sizes (see “Online search in the catalogues”). Check the details and press “Save”: the only required field is the title.\n\nAfter a book scanned with the camera, tap “Scan another” to go straight to the next one: that way cataloguing a stack of books is quicker.\n\nIf you already have the same book, Katáloga tells you before you save; you can still add another copy if you want.';

  @override
  String get guideGunTitle => 'Many books in a row with a barcode scanner';

  @override
  String get guideGun =>
      'If you have a USB or Bluetooth barcode scanner, the kind that looks like a gun, connect it to your device. Then in “Books” tap “Add” and choose “Scan and keep going”.\n\nScan the codes one after another: each book saves itself, and while you move on to the next one its details arrive from the catalogues, if online search is on. The box is always ready for the next code, without touching the screen.\n\nIf you choose a shelf in “Put the books in”, the books go there in a row, from left to right, in the order you scan them.\n• If a book is already there it is not added: with “Add another copy” you can record it anyway.\n• If the catalogues don\'t know it, the book stays saved with only its code: tap “Complete” and fill in the rest, now or later. In the list you can find it by searching for “to be completed”.\n• For a magazine only the name is saved: add the issue number by hand, because the barcode doesn\'t say it.\n• With the bin you remove a book scanned by mistake.';

  @override
  String get guideOnlineTitle => 'Online search in the catalogues';

  @override
  String get guideOnline =>
      'To fill in a book from its ISBN, Katáloga looks it up in the SBN catalogue of Italian libraries, in Google Books and in Open Library. It puts only the ISBN in the request, never your library. Which requests go through the Katáloga proxy, and who sees your IP address, is explained in ⋮ › Privacy.\n\nOnline search stays off until you give your consent: the first time it would be needed, Katáloga asks you. If you answer “No, I\'ll fill it in by hand”, the barcode only fills in the ISBN and you type the rest. You can turn it on or off at any time with the “Online search in the catalogues” switch at the top of ⋮ › Privacy.\n\nIf a catalogue doesn\'t answer, Katáloga tells you: you can tap “Try again” or fill in the details by hand. In an item you have already saved, the magnifying glass next to the ISBN searches again and fills in only the empty fields, without touching the ones you have written.';

  @override
  String get guideCoversTitle => 'Finding missing covers';

  @override
  String get guideCovers =>
      'If you have items without a cover, for example typed in by hand or imported from another app, choose ⋮ › Find missing covers: Katáloga looks online for the cover of each one, using its ISBN.\n• It only looks for items that don\'t have a cover yet and have a valid ISBN: the covers you already have are never changed. For items without an ISBN, add the cover by hand from the item (see “Editing an item”).\n• It looks up one book at a time, first in Open Library and then, if needed, in Google Books. Online search must be on (see “Online search in the catalogues”).\n• With many books it takes a few minutes: keep Katáloga open. You can tap “Stop” whenever you like.\n• At the end you see the covers found: tap any wrong ones to leave them out, then tap “Save”. On the shelves, the spine takes the colour of the new cover, unless you chose one yourself.\n\nCatalogues grow over time: if a cover isn\'t there today, you can try again later on.';

  @override
  String get guideMagazinesTitle => 'Magazines';

  @override
  String get guideMagazines =>
      'For a magazine choose “Magazine” at the top of the form: the fields become magazine name, issue number, issue date, ISSN, cover title or theme, and publisher.\n\nIf you scan a magazine\'s barcode with the camera (it starts with 977), Katáloga recognises it as a magazine. If you already have another issue of the same magazine, it copies its name, publisher, language, format and genre: you only need to add the issue number and date. There is no catalogue search for magazines.\n\nTo add the next issue of a magazine you already have, use “Duplicate” (see “Duplicating an item, for series”).';

  @override
  String get guideItemTitle => 'An item\'s page';

  @override
  String get guideItem =>
      'Tap a book or magazine in the list to open its page (on wide screens it opens next to the list). Here you can:\n• rate it from 1 to 5 stars (tap the same star again to remove the rating);\n• mark whether you have read it, by tapping “To read” or “Read”, and when, with “Add the date”;\n• change its status: “I have it”, “Borrowed & read”, “Gone” or “Wishlist” (see “Books borrowed, gone and wished for”);\n• see where it is: the room › furniture › shelf path, the position counting from the left, the drawing of the bookcase with the item highlighted and the spines on its shelf. Tap another spine to open that item;\n• change its place with “Move” (or “Set”, if it has no place yet).\n\nRating, read and status are saved immediately. At the bottom of the page there are “Edit”, “Duplicate” and “Delete”.';

  @override
  String get guideEditTitle => 'Editing an item';

  @override
  String get guideEdit =>
      'Tap “Edit” on an item\'s page. Besides title, authors, publisher and the other details of the book, you can set:\n• the “Status”, just below “Book” and “Magazine”: “I have it”, “Borrowed & read” (with “Borrowed from”), “Gone” (with how, when and to whom) or “Wishlist”;\n• “Series” and “Genre”;\n• tags, free labels like “to give away” or “signed”: type the tag and press Enter; Katáloga suggests the ones you have already used;\n• “Where it is”: tap “Choose” and go down room › furniture › shelf; if a place doesn\'t exist yet, you can create it there;\n• “Position on the shelf”, counting from the left: if you leave it empty, the item goes at the end;\n• height, thickness and spine colour (see “Spines, sizes and colours”);\n• “Lent to”: the name of the person who has borrowed the book, shown in the list and in the “On loan” filter, with the date in “Due back by” if you like (see “Lending a book and getting it back”);\n• “Purchase”: purchase price, purchase date and shop (online too), all optional. Change the currency by tapping the symbol next to the price, pick the date from the calendar; for the shop Katáloga suggests the ones you have already entered;\n• description, notes and cover: with “Add cover” you choose a picture from your device; with “Remove cover” you take it away (it goes when you press “Save”, and until then you can put it back).\n\nPress “Save” at the top to confirm, or the X to leave without saving.';

  @override
  String get guideDuplicateTitle => 'Duplicating an item, for series';

  @override
  String get guideDuplicate =>
      'To quickly add the volumes of a series or of a work in several volumes, open the page of one volume and tap “Duplicate”. A new item opens, already filled in with the shared details: title, authors, publisher, year, language, format, series, genre, tags, place, sizes, spine colour, purchase details and status (for example “Borrowed & read”, with “Borrowed from”). On the shelf it goes right after the original.\n\nIf the title or the series contains a volume number, like “vol. 3”, “no. 12” or “Book II”, or a number after a comma at the end of the series (“Classics, 12”), it moves on to the next one by itself; in a magazine the issue number moves on.\n\nISBN, subtitle, cover, pages, description, notes, rating, read, loan and, for magazines, the issue date are left empty. Type or scan the ISBN of the new volume: with online search on, title, authors and year come from the catalogue. After saving, “Duplicate again” prepares the next volume straight away.';

  @override
  String get guideStatusTitle => 'Books borrowed, gone and wished for';

  @override
  String get guideStatus =>
      'Every item has a status. You choose it in the form, just below “Book” and “Magazine”, or on the item\'s page, by tapping the button with the status:\n• “I have it”: the normal status, for the items you have at home;\n• “Borrowed & read”: a book you have read but isn\'t yours, for example borrowed from the library or a friend. Choosing it also marks it as read (if you haven\'t finished it yet, tap “Read” to remove that). In “Borrowed from” you can write who or where it comes from;\n• “Gone”: an item you no longer have. You can say how it went (given away, sold, swapped, donated, lost, lent and never returned, other), when and to whom;\n• “Wishlist”: an item you don\'t have but would like.\n\n“Borrowed & read” and “Gone” items are not on the shelves: if you choose one of these for an item that had a place, it leaves it. If instead you move an item that is borrowed or gone onto a shelf, it goes back to “I have it”.\n\n“All” and the number of items also include borrowed and gone items (not the wishlist); to see only those, use the “Borrowed & read” and “Gone” filters. The “Read” filter shows everything you have read, yours, borrowed or gone: it is the catalogue of your reading.\n\nTo add a book borrowed from the library, scan its barcode as usual, then tap “Borrowed & read” in the form before saving. “Scan another” prepares the next book with the same status and the same “Borrowed from”: handy for a pile of library books. If you buy it later, change the status to “I have it” and set its place.';

  @override
  String get guideLoansTitle => 'Lending a book and getting it back';

  @override
  String get guideLoans =>
      'When you lend a book, tap “Edit” on its page and type the name in “Lent to”. If you like, also choose a date in “Due back by”.\n\nThe name and the date are shown in the list and on the book\'s page. Once the date has passed, the book is marked in red, a notice appears at the top of “Books” and among the filters there is “Overdue”, which shows only those books. You see the notice when you open Katáloga: it doesn\'t send notifications.\n\nWhen the book comes back, tap “Returned” on its page. You find all the books you have lent with the “On loan” filter.';

  @override
  String get guideSearchTitle => 'Searching and filtering';

  @override
  String get guideSearch =>
      'In the search box at the top of “Books”, type one or more words: Katáloga searches title, subtitle, issue number, authors, publisher, ISBN, ISSN, series, genre, tags, notes, shop, “Borrowed from” and “To whom”, and shows the items that contain all the words. The X clears the box.\n\nBelow the search box there are the filters, on a single row: if they don\'t all fit, an arrow appears on the edge; tap it, or drag the row sideways, to see the others.\n• “All”: all items, including those borrowed and gone, except those on the wishlist;\n• “Books” and “Magazines”: the same, only books or only magazines;\n• “To read”: those not yet marked as read, yours or borrowed;\n• “Read”: all those you have read, yours, borrowed or gone;\n• “On loan”: those lent to someone; if the return date of any has passed, “Overdue” appears next to it;\n• “Wishlist”: the wishlist;\n• “Borrowed & read” and “Gone”: see “Books borrowed, gone and wished for”.\n\nIf you use tags, the “Tags” button shows only the items with the tag you choose; tap the X on the tag to remove the filter. Search, filters and tags can be used together.';

  @override
  String get guideBulkTitle => 'Editing several items at once';

  @override
  String get guideBulk =>
      'In “Books” tap “Select”, or press and hold an item, then tap the items you want. “Select all” picks all those you see in the list, so you can search or filter first. Then tap “Edit” at the bottom and choose what to do:\n• “Move to a shelf or place”: the items go at the right end, in the order you picked them;\n• “Share”: a picture or a PDF catalogue of those items, see “Sharing your library: pictures and PDF catalogue”;\n• “Spine colour” and “Height and thickness”;\n• “Look up sizes in the catalogues”, for books with an ISBN but no height;\n• “Purchase details”: the same shop, date or price for all of them (whatever you leave empty doesn\'t change), or “Clear the purchase details from all”;\n• “Add a tag” or “Remove a tag”;\n• “Change status”: “I have it”, “Borrowed & read”, “Gone” or “Wishlist”, for example to mark a box of books you gave away as gone;\n• “Mark as read” or “Mark as to read”;\n• “Delete”, which cannot be undone.\n\nTo stop selecting, tap the X at the top (or press Esc).';

  @override
  String get guideStatsTitle => 'Statistics: how many books you have and read';

  @override
  String get guideStats =>
      'In ⋮ › Statistics you see how many items you have at home, how many you have read and how many are to be read, on loan or on your wishlist. Below are the books read each year, your ratings and, for the items at home, the most common genres, authors and publishers, the languages, the years of publication, the rooms they are in and what you spent on purchases.\n\nA book counts in a year if it has a reading date: you choose it on the book\'s page with “Add the date”, or it comes with an import. If the library belongs to more than one person, tap a name to see only what that person has read.\n\nThe sums are done on your device and go nowhere.';

  @override
  String get guidePlacesTitle =>
      'Describing your home: rooms, furniture and shelves';

  @override
  String get guidePlaces =>
      'In the “Bookcases” section you go down level by level: room › furniture › shelf. The “Add” button adds what fits where you are: rooms first (“Add room”), then the furniture in each room. On a small screen it is at the bottom right; on a large screen it is at the top, next to the title, and there is also the dashed box at the end of the list.\n\nAt the top of “Bookcases”, and inside each room, choose how to see your places: “List”, or “Whole house” (“Whole room” inside a room), with the furniture of each room drawn side by side, all to the same scale. Tap a shelf to see it up close, or the name of a piece of furniture to open it. Your choice is saved on this device.\n\nWhen you add a piece of furniture, choose what it is by tapping its drawing:\n• “Bookcase”: a piece of furniture with columns and shelves; set how many columns and shelves it has, and its rough measurements;\n• “Wall shelves”: shelves hung on a wall, with no furniture around them;\n• “Shelving unit”, “Desk”, “Bedside table”, “Wardrobe”, “Sideboard”, “Display cabinet”, “Chest of drawers”, “Trunk” and “Magazine rack”: each has its own shape; set its rough measurements and how many shelves, compartments, drawers or pockets it has;\n• “Other”: a box or another place, with no drawing.\n\nIn this furniture your items are where you really keep them: on top of the desk or the bedside table, in a compartment, inside the trunk or in a drawer, which opens in the drawing when there is something in it. In a magazine rack you see the magazines from the front, with their covers.\n\nA piece of furniture you already have can change shape: open it and tap “Type of furniture”, under the drawing or in the ⋮ menu next to the name, choose what it is and tap “Draw it like this”. Your items stay: from top to bottom, the previous shelves become the parts of the new drawing. That is also where you change how many drawers, shelves or pockets it has.\n\nTo switch from wall shelves to a bookcase, or from a bookcase to wall shelves, choose the other one in “Type of furniture”, or at the top of “Shelf measurements and positions”: the shelves, their measurements and the books stay as they are, only the furniture drawn around them changes.\n\nIf some items are in the furniture but in none of its parts, they don\'t show in the drawing: the furniture\'s page tells you, and with one tap you put them in the first part.\n\nYou can type the name or tap a ready-made one (Living room, Study, Bedroom…); if there is already a place with that name, Katáloga adds a number. For furniture with a drawing the name is already filled in (“Bookcase”, “Desk”, “Desk 2”…): you can keep it and go on, or type over it.\n\nFor bookcases and wall shelves the measurements screen opens straight away: for each shelf its width, the clear height above it and its position (from the left or from the right, and from the floor), in centimetres. The shelf you are typing in is highlighted in the drawing. You can add or remove shelves and, for a corner bookcase, “Add a corner side”. You can change the measurements whenever you like with “Shelf measurements and positions”; for other furniture the button is called “Furniture measurements” and, when you change the width and height, the parts adapt.\n\nShelves get a name automatically: “Shelf 1”, “Shelf 2”… from top to bottom, or “On top”, “Drawer 1”, “Compartment 1” or “Pocket 1” in other furniture. In the same measurements screen you can give each shelf a name of your own, all at once, in the “Name (optional)” field; if you leave it empty the automatic name stays.\n\nTo change a place\'s name tap the name at the top of the page, or the pencil next to it. The ⋮ menu next to the name also lets you change its measurements (or draw it, if it\'s an “Other”), choose its colours and delete it. Deleting a place also deletes the places inside it; the items that were there move to the place above, or are left without a place if you delete a room. The path under the title takes you back to the levels above.';

  @override
  String get guideBookcaseTitle =>
      'The bookcase drawing and the shelf close-up';

  @override
  String get guideBookcase =>
      'When you open a bookcase or a set of wall shelves you see its drawing to scale, with the spines of the items on the shelves. In a corner bookcase you can switch between the corner as it is and the sides opened out, next to each other. Tap a spine to open the item, or a shelf to see it up close.\n\nWith “Colours”, under the drawing, you choose the colours of the furniture: the frame (sides, top and base), the shelves, the back panel and, for wall shelves, the shelves and the wall behind them. Tap a colour and the drawing changes straight away; “Other colour…” lets you choose any colour and “Restore the original colours” goes back to the usual ones. The colours apply to that piece of furniture, are saved with “Save” and reach your other devices with sync.\n\nIn the shelf close-up, under the drawing of the bookcase with the shelf highlighted, you see its measurements: width and clear height above it (for a wall shelf with nothing above, only the width). You see the same measurements when you choose a book\'s shelf in “Edit”. Then come the spines in a row, the shelf settings and the “From left to right” list. The settings are:\n• “Full shelf”: turn it on if the books you have recorded really take up the whole width of the shelf. In the drawing the spines widen to fill it, and Katáloga learns how thick your books are: the calibration is then used in the drawing of every shelf;\n• “Books aligned”: left, centre or right.';

  @override
  String get guideMoveTitle => 'Moving books by dragging';

  @override
  String get guideMove =>
      'You can change the order of the books, and move them from one shelf to another, by dragging them: with a finger, press and hold the book for a moment and then move it; with a mouse, just grab it and move it.\n• On the same shelf: in the shelf close-up, drag a spine, or a row of the “From left to right” list, to where it should go. From the dots on the right of a row you can drag straight away, with a finger too.\n• To another shelf: in the bookcase drawing, drag the spine onto the new shelf; from the shelf close-up, drag it onto the drawing at the top.\n\nWhen a book changes shelf, “Undo” appears, to put it back where it was. To move many books together, see “Editing several items at once”, and to put them in the order of a photo see “Arranging books from a photo of the shelf”; to take one to another piece of furniture or another room, use “Move” on its page.';

  @override
  String get guideSpinesTitle => 'Spines, sizes and colours';

  @override
  String get guideSpines =>
      'In the drawings each spine is as tall and as thick as the real book. If the sizes are unknown, Katáloga estimates them: the height is the same for all books (21 cm, 28 for magazines) and the thickness depends on the number of pages, if you know it. You can type the sizes yourself under “Edit” (height and thickness in centimetres), or they come from the catalogues with the ISBN search. For books you already have, use “Look up sizes in the catalogues” (see “Editing several items at once”).\n\nIf there is a cover, the spine colour is taken from it (“Automatic”). You can choose another one under “Edit”, in “Spine colour”, or for several items at once.';

  @override
  String get guideBackupTitle => 'Backup and restore';

  @override
  String get guideBackup =>
      'Your data is stored on this device. To avoid losing it, save a backup often with ⋮ › Save a backup: it\'s a .zip file with all the books, magazines, places and covers. Choose where to save it (on the website, the browser puts it among your downloads) and keep a copy off the device too, for example on a USB stick or in the cloud. When there are changes not yet saved in a backup, a reminder with a “Save backup” button appears at the top of “Books”: it goes away as soon as the backup is saved.\n\nTo go back to a backup use ⋮ › Restore from a backup and choose the .zip file. Katáloga shows you what it contains and asks you to confirm, because restoring replaces everything currently in the app.\n\nWith a backup you can also move your library to another device, or from the website to the Android app and back. Android\'s automatic backup does not copy Katáloga: to move to a new device, use a Katáloga backup or sync with Google Drive.';

  @override
  String get guideExportTitle => 'Exporting a list as CSV, for Excel';

  @override
  String get guideExport =>
      'With ⋮ › Export a list you save a CSV file with the written details of all your items, one row each: title, authors, publisher, ISBN, place, status, reads, ratings, loans, purchases, notes and the other fields. You can open it with Excel, LibreOffice or Google Sheets, to print it, count or search in your own way.\n\nYou can import the same file again with ⋮ › Import books. Importing adds the books that are missing, but doesn\'t change the ones that are already there.\n\nA list is not a backup: covers, colours and drawn furniture are not in it. To be sure not to lose anything use ⋮ › Save a backup. The file also contains your notes, the prices, the places in your home and people\'s names (readers, owners, loans): keep that in mind before giving it to others. To show your books to someone there is ⋮ › Share your library.';

  @override
  String get guideShareTitle =>
      'Sharing your library: pictures and PDF catalogue';

  @override
  String get guideShare =>
      'With ⋮ › Share your library you make something nice to send to your friends. At the top choose what:\n• “Bookshelf”: a picture with the spines of your books in a drawn bookcase;\n• “Covers”: a picture with all the covers side by side;\n• “Catalogue”: a PDF file to browse or print, with the cover, title, author, publisher and year of each item.\n\nBelow, choose which books to show: the ones at home, the ones you have read, your favourites, your wishlist, or “I\'ll choose them…”. You can change the title, the order (also by colour, in the pictures) and the format. The preview is exactly the picture you will send. If you have many books, they won\'t all fit in one picture: Katáloga tells you how many are left out.\n\n“Share” opens the apps on your device, for example messages or email; “Save” keeps the file for you. Where the browser cannot share files, there is only “Save”.\n\nThe pictures only show the books. In the catalogue, rating, place at home, notes, loans and prices stay out until you choose them, and readers and owners are never there. Everything is made on your device and Katáloga does not receive it. Covers belong to publishers and authors: use them to talk about your books, not to sell.';

  @override
  String get guideSyncTitle => 'Sync with Google Drive';

  @override
  String get guideSync =>
      'To have the same library on all your devices, open ⋮ › Cloud sync and tap “Connect Google Drive”: choose your Google account and allow access to the files created by Katáloga. The library is copied to your Drive, in a “Katáloga” folder; Katáloga can\'t see your other files.\n\nFrom then on it syncs by itself: when it opens, a few seconds after each change and when you come back to the app. The cloud at the top of “Books” shows whether everything is synced; tapping it opens the sync page. In the browser Google asks for confirmation once an hour: when needed, the cloud changes colour and you just tap it.\n\nOn your other devices connect the same Google account. If there is already a different library there, Katáloga asks whether to merge the two (recommended), use the one in your Drive or the one on the device. If you change the same book on two devices, the changes are merged. If many items that are on the device are missing from the Drive, Katáloga asks you what to do before removing them.\n\nYou can disconnect Drive whenever you like, from the same page: the books stay both on the device and in your Drive.';

  @override
  String get guideImportTitle => 'Importing books from another app or a list';

  @override
  String get guideImport =>
      'If you already have a list of your books, in another app or in an Excel sheet, choose ⋮ › Import books (or the button shown when the library is empty). You can choose a file, paste a list or start from a photo (see “Arranging books from a photo of the shelf”).\n\nKatáloga can read:\n• the Goodreads export (.csv file): reads, ratings, reviews and shelves, which become tags, come along too. For “to-read” books you choose whether they go to your wishlist;\n• the LibraryThing export (tab-delimited text or .csv): collections, ratings, tags, purchases and loans come along too;\n• the CSV export of HandyLib: see “Importing from HandyLib”;\n• an Excel sheet (.xlsx) or a CSV file made by you or by another app: all it needs is a row with the column names and a “Title” column. The other columns, such as author, publisher, ISBN, year, series, genre, notes or rating, are recognised by their names;\n• Katáloga\'s own CSV list: see “Exporting a list as CSV, for Excel”;\n• the Bibliophilia backup (.zip or .sqlite file) and its recovered data (.json).\n\nBefore the books in a list are added you see them all and choose which ones to keep: the ones you already have are marked and left out, unless you select them. With “Where to put them” they go straight to the right place. If you picked the wrong file, tap “Undo” right afterwards.\n\nAn ISBN with wrong digits is not imported. If the list itself says that some need checking, you choose whether to use them; if not, you\'ll find them in the notes.\n\nIf Katáloga cannot read a file it tells you, and with “Report it” you can ask for that format to be added. Some backups can only be imported from the Android app and not from the website. For a Katáloga backup use ⋮ › Restore from a backup instead.';

  @override
  String get guidePhotoTitle => 'Arranging books from a photo of the shelf';

  @override
  String get guidePhoto =>
      'If your books are already in Katáloga but have no place, or are in a different order, you can arrange them all at once starting from a photo. Katáloga doesn\'t read photos itself: an AI assistant of your choice does, and writes the list of the books; you bring the list back to Katáloga.\n• Choose ⋮ › Arrange books from a photo, or the same item in the ⋮ menu next to the name of a piece of furniture or a shelf: that way the place is already chosen.\n• Take a photo of the shelf, with readable spines. If the furniture has several columns, take one photo per column.\n• Tap “Copy the request”, paste it into the AI assistant together with the photo and wait for the list.\n• Bring the list back with “Choose a file” or “Paste a list”.\n\nThen you tell Katáloga where those books are. Shelf 1 in the photo is the highest one: choose which of yours it is, and the ones below are matched by themselves, going down. If a match isn\'t right, tap it and change it.\n\nBefore anything moves you see the books that were recognised, the ones to check and the ones that aren\'t in your library, which you can add. Tap a row to say which book it is. With “Arrange” the books go onto the shelves in the order of the photo: for the ones you already have, only the place changes. Books on the shelf that aren\'t in the photo stay there, to the right of the others. “Undo” puts everything back as it was.\n\nYou send the photo to the AI assistant yourself, under that service\'s terms: Katáloga neither receives it nor sends it. Before sending it, check that no people, documents or other personal things can be seen. An assistant can make mistakes: check the books before confirming.';

  @override
  String get guideHandyLibTitle => 'Importing from HandyLib';

  @override
  String get guideHandyLib =>
      'You can bring all your books from HandyLib into Katáloga. In HandyLib, export your library as a CSV file (Katáloga cannot read HandyLib\'s own backup); then in Katáloga choose ⋮ › Import books and pick the .csv file. Before importing, Katáloga tells you how many books it found and reminds you how it handles them:';

  @override
  String get guideLanguageTitle => 'Language';

  @override
  String get guideLanguage =>
      'Katáloga is in Italian and English, and usually follows your device\'s language. To change it, tap one of the flags at the top of “Books”, or open ⋮ › Language, where you can also go back to “Same as the device”. The choice applies only to the device you make it on.';

  @override
  String get guideDevicesTitle => 'Website, Android app and computer';

  @override
  String get guideDevices =>
      'Katáloga works as an Android app and as a website, https://giaflogit.github.io/kataloga/, with the same features. From the browser menu you can add the website to your home screen or install it as an app. On the website your data is stored in the browser\'s memory: if you clear it, the library disappears, so save a backup often there too.\n\nEach device, and each browser, has its own library: to have the same one everywhere use sync with Google Drive, or a backup and a restore.\n\nOn wide screens (tablets, Chromebooks, computers) the list and the item\'s page sit side by side and the sections are on the left. With a mouse, books can be dragged straight away, without holding. From the keyboard: Ctrl+F to search, Ctrl+N to add an item, Esc to stop selecting.';

  @override
  String get guideInfoTitle => 'Privacy, legal notice and contacts';

  @override
  String get guideInfo =>
      'In the ⋮ menu of “Books” you will also find:\n• ⋮ › Privacy: what data Katáloga uses and who sees it, with the online search switch;\n• ⋮ › Legal notice: the disclaimer of warranty and the limits of liability;\n• ⋮ › Feedback: to send an idea, report a problem or ask to import your books from another app;\n• ⋮ › About and version: the version number (useful if you report a problem), the source code and the licences.\n\n⋮ › Feedback prepares the message and opens it in your mail app: you read it again and send it yourself. If you prefer, write directly to giaflogit@gmail.com.';

  @override
  String sideWallShelfName(String side, String index) {
    return 'Side $side, shelf $index';
  }

  @override
  String get colorsButton => 'Colours';

  @override
  String colorsOf(String name) {
    return 'Colours of \"$name\"';
  }

  @override
  String get colorsHelp =>
      'Tap a colour: the drawing changes straight away. The colours apply to this piece of furniture and are saved with “Save”.';

  @override
  String get colorPartFrame => 'Frame';

  @override
  String get colorPartFrameHelp =>
      'Sides, top, base and the dividers between columns';

  @override
  String get colorPartShelves => 'Shelves';

  @override
  String get colorPartBack => 'Back panel';

  @override
  String get colorPartWallShelves => 'Wall shelves';

  @override
  String get colorPartWall => 'Wall';

  @override
  String get colorPartWallHelp => 'The wall behind the shelves';

  @override
  String get colorOriginal => 'Original';

  @override
  String get colorSameAsFrame => 'Same as the frame';

  @override
  String get colorOther => 'Other colour…';

  @override
  String get colorsReset => 'Restore the original colours';

  @override
  String get colorPickerTitle => 'Choose a colour';

  @override
  String get colorHue => 'Hue';

  @override
  String get colorSaturation => 'Intensity';

  @override
  String get colorBrightness => 'Brightness';

  @override
  String get colorCode => 'Colour code';

  @override
  String get colorCodeError => 'Enter a code like #6B4423';

  @override
  String get colorWalnut => 'Walnut';

  @override
  String get colorWenge => 'Wenge';

  @override
  String get colorCherry => 'Cherry';

  @override
  String get colorOak => 'Oak';

  @override
  String get colorLightOak => 'Light oak';

  @override
  String get colorBirch => 'Birch';

  @override
  String get colorLightGrey => 'Light grey';

  @override
  String get colorSage => 'Sage green';

  @override
  String get colorIvory => 'Ivory';

  @override
  String get colorPearlGrey => 'Pearl grey';

  @override
  String get colorDove => 'Taupe';

  @override
  String get colorPaleYellow => 'Pale yellow';

  @override
  String get colorOldRose => 'Old rose';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorNightBlue => 'Midnight blue';

  @override
  String get shelfNameField => 'Name (optional)';

  @override
  String shelfNameAutoHelp(String name) {
    return 'If you leave it empty: “$name”';
  }

  @override
  String get placeSuggestionsLabel => 'Or tap a name:';

  @override
  String placeSuggestions(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'Living room|Study|Bedroom|Kids\' room|Guest room|Entrance|Hallway|Kitchen|Dining room|Attic|Den|Cellar|Garage|Office',
      'furniture': 'Bookcase|Big bookcase|Small bookcase|Wall shelves|Shelving unit|Desk|Bedside table|Wardrobe|Sideboard|Display cabinet|Chest of drawers|Trunk|Magazine rack',
      'other':
          'Top shelf|Middle shelf|Bottom shelf|Drawer|Left door|Right door|Box',
    });
    return '$_temp0';
  }

  @override
  String get defaultBookcaseName => 'Bookcase';

  @override
  String get defaultWallShelvesName => 'Wall shelves';

  @override
  String get peopleMenu => 'Readers';

  @override
  String get peopleIntro =>
      'If the library belongs to more than one person, for example a couple or a family, write the readers\' names here. On each volume\'s page you can then say, if you like, whose it is and who has read it, with the date.\n\nIt\'s all optional: while the list is empty, the rest of Katáloga stays as it is.';

  @override
  String get peoplePrivacy =>
      'The names stay in your library, like those in “Lent to”: on the device, in the backups you save and, if you connect it, in your Google Drive. They never go to the online catalogues.';

  @override
  String get peopleSyncHint =>
      'To have the same library on everyone\'s devices, connect ⋮ › Cloud sync with the same Google account.';

  @override
  String get peopleEmpty =>
      'No readers yet: the library belongs to one person.';

  @override
  String get peopleAdd => 'Add a reader';

  @override
  String get peopleName => 'Name';

  @override
  String get peopleNameHint => 'For example “Anna” or “Grandma Pia”';

  @override
  String get peopleRename => 'Rename';

  @override
  String get peopleRenameHint => 'The name changes in all volumes too.';

  @override
  String get peopleRemove => 'Remove from the list';

  @override
  String peopleRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get peopleRemoveText =>
      'The name will be removed from the list and from all volumes (“Belongs to” and “Read by”). The volumes stay in the library.';

  @override
  String peopleExists(String name) {
    return '$name is already in the list.';
  }

  @override
  String peopleCounts(int owned, int read) {
    return 'Theirs: $owned · Read: $read';
  }

  @override
  String get fieldOwners => 'Belongs to';

  @override
  String get fieldReadBy => 'Read by';

  @override
  String get householdSection => 'Whose it is and who has read it';

  @override
  String get ownersHelper =>
      'None chosen: not specified. You can choose more than one person.';

  @override
  String get readByHelper =>
      'Tap who has read it and, if you like, choose when. The volume counts as “Read” if at least one person has read it.';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get readNobodySaid => 'Marked as read, without saying by whom.';

  @override
  String get filterPeople => 'Readers';

  @override
  String get peopleFilterTitle => 'Show only the volumes';

  @override
  String filterOwnedBy(String name) {
    return 'Belonging to $name';
  }

  @override
  String filterReadBy(String name) {
    return 'Read by $name';
  }

  @override
  String filterNotReadBy(String name) {
    return 'Not yet read by $name';
  }

  @override
  String get bulkOwners => 'Belongs to';

  @override
  String get bulkOwnersHint => 'The same person (or people) for all';

  @override
  String get bulkReadBy => 'Read by';

  @override
  String get bulkReadByHint => 'Add or remove a person who has read them';

  @override
  String bulkOwnersTitle(int count) {
    return 'Whose are the $count chosen volumes?';
  }

  @override
  String bulkReadByTitle(int count) {
    return 'Who has read the $count chosen volumes?';
  }

  @override
  String bulkReadByAdd(String name) {
    return 'Mark as read by $name';
  }

  @override
  String bulkReadByRemove(String name) {
    return 'Remove $name from “Read by”';
  }

  @override
  String get guidePeopleTitle => 'Shared library: the readers';

  @override
  String get guidePeople =>
      'If the library at home belongs to more than one person, open the “Readers” section and write their names. It\'s optional: while the list is empty nothing changes.\n\nWith at least one reader:\n• each volume\'s page shows “Belongs to” (one or more people, or nobody if you don\'t want to say) and “Read by”, with a button for each reader: tap it to mark that they have read it, then “Add the date” if you want to say when. The volume counts as “Read” if at least one person has read it;\n• the edit form has the section “Whose it is and who has read it”, with each person\'s reading date;\n• in “Books” the “Readers” button shows only one person\'s volumes, those they have read or those they haven\'t read yet;\n• in “Editing several items at once” you can set whose they are or who has read them, for all the chosen ones.\n\nIn the “Readers” section you can rename a reader (the name changes in the volumes too) or remove them (they disappear from the volumes, which stay in the library).\n\nTo have the same library on everyone\'s devices, connect ⋮ › Cloud sync with the same Google account. The names stay in the library: on the device, in backups and in your Google Drive, never in the online catalogues.';

  @override
  String get readersTab => 'Readers';

  @override
  String readByOn(String name, String date) {
    return '$name, $date';
  }

  @override
  String readByDate(String name) {
    return 'Read by $name on';
  }

  @override
  String get readByNoDate => 'when? (optional)';

  @override
  String readMarked(String name) {
    return 'Marked as read by $name.';
  }

  @override
  String get readAddDate => 'Add the date';

  @override
  String readNobodySaidOn(String date) {
    return 'Marked as read on $date, without saying by whom.';
  }

  @override
  String get viewButton => 'View';

  @override
  String get viewTitle => 'How do you want to see the books?';

  @override
  String get viewList => 'List';

  @override
  String get viewRows => 'With covers';

  @override
  String get viewCompact => 'Compact';

  @override
  String get viewTable => 'Table';

  @override
  String get viewGrid => 'Covers';

  @override
  String get viewSort => 'Sort by';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortAuthor => 'Author';

  @override
  String get sortYear => 'Year';

  @override
  String get sortAdded => 'Date added';

  @override
  String get sortReverse => 'Reverse order';

  @override
  String get viewDetail => 'Book page';

  @override
  String get detailRight => 'On the right';

  @override
  String get detailBottom => 'Below';

  @override
  String get detailFull => 'Full screen';

  @override
  String get viewDetailHint =>
      'On wide screens, like a computer. With “On the right” and “Below” you can also drag the border between the list and the page to give more room to one or the other.';

  @override
  String get viewDeviceNote => 'The choice applies only to this device.';

  @override
  String get colTitle => 'Title';

  @override
  String get colAuthor => 'Author';

  @override
  String get colPublisher => 'Publisher';

  @override
  String get colYear => 'Year';

  @override
  String get colPlace => 'Place';

  @override
  String get resizeTooltip => 'Drag to widen or narrow';

  @override
  String get guideViewTitle => 'Choosing how to see the books';

  @override
  String get guideView =>
      'In “Books” tap “View” to choose:\n• the list: “With covers” (as before), “Compact” (one line per book, to see more of them), “Table” (columns with title, author, publisher, year, place and, if there are readers, who has read it: tap a column name to sort) or “Covers” (a grid of covers);\n• the order: by title, author, year or date added, also reversed;\n• where the book page opens on wide screens: “On the right”, “Below” or “Full screen”, so the list uses the whole window.\n\nWith the page on the right or below you can drag the border between the list and the page. The choices apply only to the device you make them on.';

  @override
  String furnitureName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bookcase': 'Bookcase',
      'wall': 'Wall shelves',
      'shelving': 'Shelving unit',
      'desk': 'Desk',
      'nightstand': 'Bedside table',
      'wardrobe': 'Wardrobe',
      'sideboard': 'Sideboard',
      'cabinet': 'Display cabinet',
      'drawers': 'Chest of drawers',
      'chest': 'Trunk',
      'magazineRack': 'Magazine rack',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get chooseFurniture => 'What is it?';

  @override
  String get furnitureTypeButton => 'Type of furniture';

  @override
  String get furnitureTypeHelp =>
      'Your items stay: from top to bottom, the previous shelves become the parts of the new drawing. The measurements of each part start again from the ones you enter here.';

  @override
  String get furnitureAlready =>
      'It is already drawn like this. To add or change shelves use “Shelf measurements and positions”.';

  @override
  String get furnitureKeepsShelves =>
      'Shelves, measurements and books stay as they are: only the drawing changes, with or without the frame around them.';

  @override
  String looseItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'These $count items are in this piece of furniture, but not on a shelf or in another part of it, so they are not in the drawing.',
      one: 'This item is in this piece of furniture, but not on a shelf or in another part of it, so it is not in the drawing.',
    );
    return '$_temp0';
  }

  @override
  String looseItemsPlace(String part) {
    return 'Put in “$part”';
  }

  @override
  String get drawLikeThis => 'Draw it like this';

  @override
  String get drawFurniture => 'Draw this piece of furniture';

  @override
  String get furnitureMeasures => 'Furniture measurements';

  @override
  String get furnitureRoughHelp =>
      'Rough measurements: the drawing changes as you type. Later, with “Furniture measurements”, you can give each part its own measurements and name.';

  @override
  String get perColumnHelp =>
      'Compartments, shelves and drawers are counted for each column.';

  @override
  String get drawersField => 'Drawers';

  @override
  String get pocketsField => 'Pockets';

  @override
  String get compartmentsField => 'Compartments';

  @override
  String get deskDrawersLeft => 'On the left';

  @override
  String get deskDrawersRight => 'On the right';

  @override
  String get deskDrawersBoth => 'On both sides';

  @override
  String get partTop => 'On top';

  @override
  String get partDrawer => 'Drawer';

  @override
  String get partPocket => 'Pocket';

  @override
  String get partInside => 'Inside';

  @override
  String get partCompartment => 'Compartment';

  @override
  String partsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get tapPartCloseUp =>
      'Tap a part of the furniture to see it up close.';

  @override
  String get tapPartWhere =>
      'Tap the part of the furniture where it is, in the drawing or in the list.';

  @override
  String get furnitureEditorHelp =>
      'When you change the width and height of the furniture, its parts adapt. Then each part can have its own measurements, in centimetres; the one you are editing is highlighted in the drawing. To add or remove drawers, shelves or pockets use “Type of furniture”.';

  @override
  String get colorPartFurnitureHelp => 'Frame, doors, drawers and top';

  @override
  String get deskDrawersLabel => 'Where the drawers are';
}
