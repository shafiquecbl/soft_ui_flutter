import 'dart:io' show Platform;

String get executableName =>
    Platform.resolvedExecutable.split(Platform.pathSeparator).last;
