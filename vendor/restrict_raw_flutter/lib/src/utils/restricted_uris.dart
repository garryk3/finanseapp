/// Library URI prefixes whose design-system widgets and colors are restricted
/// outside of designated directories.
///
/// Extends the original `package:flutter/` check with the standalone design
/// package used by the app (`shadcn_flutter`, stage 22): raw widgets are
/// imported from `shadcn_flutter`, and the rules must keep matching it.
const List<String> restrictedLibraryUriPrefixes = <String>[
  'package:flutter/',
  'package:shadcn_flutter/',
];

/// Whether [libraryUri] belongs to a restricted design library.
bool isRestrictedLibraryUri(String libraryUri) => restrictedLibraryUriPrefixes
    .any((String prefix) => libraryUri.startsWith(prefix));

/// Whether an import URI (e.g. `package:shadcn_flutter/shadcn_flutter.dart`)
/// pulls a restricted design library into a compilation unit.
bool isRestrictedImportUri(String importUri) => restrictedLibraryUriPrefixes
    .any((String prefix) => importUri.startsWith(prefix));
