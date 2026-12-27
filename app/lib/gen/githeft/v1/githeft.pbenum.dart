// This is a generated file - do not edit.
//
// Generated from githeft/v1/githeft.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class AuthType extends $pb.ProtobufEnum {
  static const AuthType AUTH_TYPE_UNSPECIFIED =
      AuthType._(0, _omitEnumNames ? '' : 'AUTH_TYPE_UNSPECIFIED');
  static const AuthType AUTH_TYPE_NONE =
      AuthType._(1, _omitEnumNames ? '' : 'AUTH_TYPE_NONE');
  static const AuthType AUTH_TYPE_SSH =
      AuthType._(2, _omitEnumNames ? '' : 'AUTH_TYPE_SSH');
  static const AuthType AUTH_TYPE_HTTPS =
      AuthType._(3, _omitEnumNames ? '' : 'AUTH_TYPE_HTTPS');

  static const $core.List<AuthType> values = <AuthType>[
    AUTH_TYPE_UNSPECIFIED,
    AUTH_TYPE_NONE,
    AUTH_TYPE_SSH,
    AUTH_TYPE_HTTPS,
  ];

  static final $core.List<AuthType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static AuthType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const AuthType._(super.value, super.name);
}

class TitleFrom extends $pb.ProtobufEnum {
  static const TitleFrom TITLE_FROM_UNSPECIFIED =
      TitleFrom._(0, _omitEnumNames ? '' : 'TITLE_FROM_UNSPECIFIED');

  /// The first "# Heading", else the front matter title, else the file name.
  static const TitleFrom TITLE_FROM_HEADING =
      TitleFrom._(1, _omitEnumNames ? '' : 'TITLE_FROM_HEADING');

  /// The front matter title, else the first heading, else the file name.
  static const TitleFrom TITLE_FROM_FRONT_MATTER =
      TitleFrom._(2, _omitEnumNames ? '' : 'TITLE_FROM_FRONT_MATTER');
  static const TitleFrom TITLE_FROM_FILE_NAME =
      TitleFrom._(3, _omitEnumNames ? '' : 'TITLE_FROM_FILE_NAME');

  static const $core.List<TitleFrom> values = <TitleFrom>[
    TITLE_FROM_UNSPECIFIED,
    TITLE_FROM_HEADING,
    TITLE_FROM_FRONT_MATTER,
    TITLE_FROM_FILE_NAME,
  ];

  static final $core.List<TitleFrom?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static TitleFrom? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const TitleFrom._(super.value, super.name);
}

class DateFormat extends $pb.ProtobufEnum {
  static const DateFormat DATE_FORMAT_UNSPECIFIED =
      DateFormat._(0, _omitEnumNames ? '' : 'DATE_FORMAT_UNSPECIFIED');

  /// 2026-08-26T19:27:20
  static const DateFormat DATE_FORMAT_ISO8601 =
      DateFormat._(1, _omitEnumNames ? '' : 'DATE_FORMAT_ISO8601');

  /// 2026-08-26T19:27:20+02:00
  static const DateFormat DATE_FORMAT_ISO8601_ZONE =
      DateFormat._(2, _omitEnumNames ? '' : 'DATE_FORMAT_ISO8601_ZONE');

  /// Seconds since 1970.
  static const DateFormat DATE_FORMAT_UNIX =
      DateFormat._(3, _omitEnumNames ? '' : 'DATE_FORMAT_UNIX');
  static const DateFormat DATE_FORMAT_UNIX_MS =
      DateFormat._(4, _omitEnumNames ? '' : 'DATE_FORMAT_UNIX_MS');

  /// 2026-08-26
  static const DateFormat DATE_FORMAT_DATE =
      DateFormat._(5, _omitEnumNames ? '' : 'DATE_FORMAT_DATE');

  /// No dates; the file's modification time stands in.
  static const DateFormat DATE_FORMAT_NONE =
      DateFormat._(6, _omitEnumNames ? '' : 'DATE_FORMAT_NONE');

  static const $core.List<DateFormat> values = <DateFormat>[
    DATE_FORMAT_UNSPECIFIED,
    DATE_FORMAT_ISO8601,
    DATE_FORMAT_ISO8601_ZONE,
    DATE_FORMAT_UNIX,
    DATE_FORMAT_UNIX_MS,
    DATE_FORMAT_DATE,
    DATE_FORMAT_NONE,
  ];

  static final $core.List<DateFormat?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 6);
  static DateFormat? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DateFormat._(super.value, super.name);
}

class NewNoteName extends $pb.ProtobufEnum {
  static const NewNoteName NEW_NOTE_NAME_UNSPECIFIED =
      NewNoteName._(0, _omitEnumNames ? '' : 'NEW_NOTE_NAME_UNSPECIFIED');

  /// From the first heading or line, falling back to the date.
  static const NewNoteName NEW_NOTE_NAME_TITLE =
      NewNoteName._(1, _omitEnumNames ? '' : 'NEW_NOTE_NAME_TITLE');

  /// 20260826T192720.md
  static const NewNoteName NEW_NOTE_NAME_DATE_TIME =
      NewNoteName._(2, _omitEnumNames ? '' : 'NEW_NOTE_NAME_DATE_TIME');

  static const $core.List<NewNoteName> values = <NewNoteName>[
    NEW_NOTE_NAME_UNSPECIFIED,
    NEW_NOTE_NAME_TITLE,
    NEW_NOTE_NAME_DATE_TIME,
  ];

  static final $core.List<NewNoteName?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static NewNoteName? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const NewNoteName._(super.value, super.name);
}

class SshKeyType extends $pb.ProtobufEnum {
  static const SshKeyType SSH_KEY_TYPE_UNSPECIFIED =
      SshKeyType._(0, _omitEnumNames ? '' : 'SSH_KEY_TYPE_UNSPECIFIED');
  static const SshKeyType SSH_KEY_TYPE_ED25519 =
      SshKeyType._(1, _omitEnumNames ? '' : 'SSH_KEY_TYPE_ED25519');
  static const SshKeyType SSH_KEY_TYPE_RSA =
      SshKeyType._(2, _omitEnumNames ? '' : 'SSH_KEY_TYPE_RSA');

  static const $core.List<SshKeyType> values = <SshKeyType>[
    SSH_KEY_TYPE_UNSPECIFIED,
    SSH_KEY_TYPE_ED25519,
    SSH_KEY_TYPE_RSA,
  ];

  static final $core.List<SshKeyType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static SshKeyType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SshKeyType._(super.value, super.name);
}

/// Which editor a note opens in; front matter "type: Checklist" or
/// "type: Journal", as GitJournal writes it.
class NoteType extends $pb.ProtobufEnum {
  static const NoteType NOTE_TYPE_UNSPECIFIED =
      NoteType._(0, _omitEnumNames ? '' : 'NOTE_TYPE_UNSPECIFIED');
  static const NoteType NOTE_TYPE_MARKDOWN =
      NoteType._(1, _omitEnumNames ? '' : 'NOTE_TYPE_MARKDOWN');
  static const NoteType NOTE_TYPE_CHECKLIST =
      NoteType._(2, _omitEnumNames ? '' : 'NOTE_TYPE_CHECKLIST');

  /// Dated entry without a title, named by date and time.
  static const NoteType NOTE_TYPE_JOURNAL =
      NoteType._(3, _omitEnumNames ? '' : 'NOTE_TYPE_JOURNAL');

  static const $core.List<NoteType> values = <NoteType>[
    NOTE_TYPE_UNSPECIFIED,
    NOTE_TYPE_MARKDOWN,
    NOTE_TYPE_CHECKLIST,
    NOTE_TYPE_JOURNAL,
  ];

  static final $core.List<NoteType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static NoteType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const NoteType._(super.value, super.name);
}

class SortOrder extends $pb.ProtobufEnum {
  static const SortOrder SORT_ORDER_UNSPECIFIED =
      SortOrder._(0, _omitEnumNames ? '' : 'SORT_ORDER_UNSPECIFIED');
  static const SortOrder SORT_ORDER_MODIFIED_DESC =
      SortOrder._(1, _omitEnumNames ? '' : 'SORT_ORDER_MODIFIED_DESC');
  static const SortOrder SORT_ORDER_CREATED_DESC =
      SortOrder._(2, _omitEnumNames ? '' : 'SORT_ORDER_CREATED_DESC');
  static const SortOrder SORT_ORDER_TITLE_ASC =
      SortOrder._(3, _omitEnumNames ? '' : 'SORT_ORDER_TITLE_ASC');
  static const SortOrder SORT_ORDER_PATH_ASC =
      SortOrder._(4, _omitEnumNames ? '' : 'SORT_ORDER_PATH_ASC');

  static const $core.List<SortOrder> values = <SortOrder>[
    SORT_ORDER_UNSPECIFIED,
    SORT_ORDER_MODIFIED_DESC,
    SORT_ORDER_CREATED_DESC,
    SORT_ORDER_TITLE_ASC,
    SORT_ORDER_PATH_ASC,
  ];

  static final $core.List<SortOrder?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static SortOrder? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SortOrder._(super.value, super.name);
}

class ArchiveFilter extends $pb.ProtobufEnum {
  /// Without the archived notes.
  static const ArchiveFilter ARCHIVE_FILTER_UNSPECIFIED =
      ArchiveFilter._(0, _omitEnumNames ? '' : 'ARCHIVE_FILTER_UNSPECIFIED');

  /// Only the archived notes.
  static const ArchiveFilter ARCHIVE_FILTER_ONLY =
      ArchiveFilter._(1, _omitEnumNames ? '' : 'ARCHIVE_FILTER_ONLY');

  /// All notes.
  static const ArchiveFilter ARCHIVE_FILTER_INCLUDE =
      ArchiveFilter._(2, _omitEnumNames ? '' : 'ARCHIVE_FILTER_INCLUDE');

  static const $core.List<ArchiveFilter> values = <ArchiveFilter>[
    ARCHIVE_FILTER_UNSPECIFIED,
    ARCHIVE_FILTER_ONLY,
    ARCHIVE_FILTER_INCLUDE,
  ];

  static final $core.List<ArchiveFilter?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static ArchiveFilter? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ArchiveFilter._(super.value, super.name);
}

class HostKind extends $pb.ProtobufEnum {
  static const HostKind HOST_KIND_UNSPECIFIED =
      HostKind._(0, _omitEnumNames ? '' : 'HOST_KIND_UNSPECIFIED');
  static const HostKind HOST_KIND_GITHUB =
      HostKind._(1, _omitEnumNames ? '' : 'HOST_KIND_GITHUB');
  static const HostKind HOST_KIND_GITLAB =
      HostKind._(2, _omitEnumNames ? '' : 'HOST_KIND_GITLAB');

  /// Gitea and Forgejo, e.g. codeberg.org.
  static const HostKind HOST_KIND_GITEA =
      HostKind._(3, _omitEnumNames ? '' : 'HOST_KIND_GITEA');

  static const $core.List<HostKind> values = <HostKind>[
    HOST_KIND_UNSPECIFIED,
    HOST_KIND_GITHUB,
    HOST_KIND_GITLAB,
    HOST_KIND_GITEA,
  ];

  static final $core.List<HostKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static HostKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const HostKind._(super.value, super.name);
}

class ConflictChunkKind extends $pb.ProtobufEnum {
  static const ConflictChunkKind CONFLICT_CHUNK_KIND_UNSPECIFIED =
      ConflictChunkKind._(
          0, _omitEnumNames ? '' : 'CONFLICT_CHUNK_KIND_UNSPECIFIED');

  /// Lines both have.
  static const ConflictChunkKind CONFLICT_CHUNK_KIND_SAME =
      ConflictChunkKind._(1, _omitEnumNames ? '' : 'CONFLICT_CHUNK_KIND_SAME');

  /// Only the note (path) changed these lines.
  static const ConflictChunkKind CONFLICT_CHUNK_KIND_OURS =
      ConflictChunkKind._(2, _omitEnumNames ? '' : 'CONFLICT_CHUNK_KIND_OURS');

  /// Only the other version (other_path) changed them.
  static const ConflictChunkKind CONFLICT_CHUNK_KIND_THEIRS =
      ConflictChunkKind._(
          3, _omitEnumNames ? '' : 'CONFLICT_CHUNK_KIND_THEIRS');

  /// Both changed them differently, or no base is known.
  static const ConflictChunkKind CONFLICT_CHUNK_KIND_CONFLICT =
      ConflictChunkKind._(
          4, _omitEnumNames ? '' : 'CONFLICT_CHUNK_KIND_CONFLICT');

  static const $core.List<ConflictChunkKind> values = <ConflictChunkKind>[
    CONFLICT_CHUNK_KIND_UNSPECIFIED,
    CONFLICT_CHUNK_KIND_SAME,
    CONFLICT_CHUNK_KIND_OURS,
    CONFLICT_CHUNK_KIND_THEIRS,
    CONFLICT_CHUNK_KIND_CONFLICT,
  ];

  static final $core.List<ConflictChunkKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static ConflictChunkKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ConflictChunkKind._(super.value, super.name);
}

class SyncState extends $pb.ProtobufEnum {
  static const SyncState SYNC_STATE_UNSPECIFIED =
      SyncState._(0, _omitEnumNames ? '' : 'SYNC_STATE_UNSPECIFIED');
  static const SyncState SYNC_STATE_IDLE =
      SyncState._(1, _omitEnumNames ? '' : 'SYNC_STATE_IDLE');
  static const SyncState SYNC_STATE_SYNCING =
      SyncState._(2, _omitEnumNames ? '' : 'SYNC_STATE_SYNCING');
  static const SyncState SYNC_STATE_ERROR =
      SyncState._(3, _omitEnumNames ? '' : 'SYNC_STATE_ERROR');

  /// No remote configured.
  static const SyncState SYNC_STATE_LOCAL_ONLY =
      SyncState._(4, _omitEnumNames ? '' : 'SYNC_STATE_LOCAL_ONLY');

  static const $core.List<SyncState> values = <SyncState>[
    SYNC_STATE_UNSPECIFIED,
    SYNC_STATE_IDLE,
    SYNC_STATE_SYNCING,
    SYNC_STATE_ERROR,
    SYNC_STATE_LOCAL_ONLY,
  ];

  static final $core.List<SyncState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static SyncState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SyncState._(super.value, super.name);
}

class ImportResult extends $pb.ProtobufEnum {
  static const ImportResult IMPORT_RESULT_UNSPECIFIED =
      ImportResult._(0, _omitEnumNames ? '' : 'IMPORT_RESULT_UNSPECIFIED');

  /// Existed here already and got the exported settings.
  static const ImportResult IMPORT_RESULT_UPDATED =
      ImportResult._(1, _omitEnumNames ? '' : 'IMPORT_RESULT_UPDATED');

  /// Cloned from its remote.
  static const ImportResult IMPORT_RESULT_CLONED =
      ImportResult._(2, _omitEnumNames ? '' : 'IMPORT_RESULT_CLONED');

  /// Its folder exists here and was opened in place.
  static const ImportResult IMPORT_RESULT_OPENED =
      ImportResult._(3, _omitEnumNames ? '' : 'IMPORT_RESULT_OPENED');
  static const ImportResult IMPORT_RESULT_SKIPPED =
      ImportResult._(4, _omitEnumNames ? '' : 'IMPORT_RESULT_SKIPPED');
  static const ImportResult IMPORT_RESULT_FAILED =
      ImportResult._(5, _omitEnumNames ? '' : 'IMPORT_RESULT_FAILED');

  static const $core.List<ImportResult> values = <ImportResult>[
    IMPORT_RESULT_UNSPECIFIED,
    IMPORT_RESULT_UPDATED,
    IMPORT_RESULT_CLONED,
    IMPORT_RESULT_OPENED,
    IMPORT_RESULT_SKIPPED,
    IMPORT_RESULT_FAILED,
  ];

  static final $core.List<ImportResult?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static ImportResult? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ImportResult._(super.value, super.name);
}

class CommitOrigin extends $pb.ProtobufEnum {
  static const CommitOrigin COMMIT_ORIGIN_UNSPECIFIED =
      CommitOrigin._(0, _omitEnumNames ? '' : 'COMMIT_ORIGIN_UNSPECIFIED');

  /// Made by Githeft as notes changed, synced, merged or were restored. It
  /// names itself the committer; older commits are told by their messages.
  static const CommitOrigin COMMIT_ORIGIN_APP =
      CommitOrigin._(1, _omitEnumNames ? '' : 'COMMIT_ORIGIN_APP');

  /// Made by hand, outside Githeft.
  static const CommitOrigin COMMIT_ORIGIN_MANUAL =
      CommitOrigin._(2, _omitEnumNames ? '' : 'COMMIT_ORIGIN_MANUAL');

  static const $core.List<CommitOrigin> values = <CommitOrigin>[
    COMMIT_ORIGIN_UNSPECIFIED,
    COMMIT_ORIGIN_APP,
    COMMIT_ORIGIN_MANUAL,
  ];

  static final $core.List<CommitOrigin?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static CommitOrigin? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const CommitOrigin._(super.value, super.name);
}

class ChangeType extends $pb.ProtobufEnum {
  static const ChangeType CHANGE_TYPE_UNSPECIFIED =
      ChangeType._(0, _omitEnumNames ? '' : 'CHANGE_TYPE_UNSPECIFIED');
  static const ChangeType CHANGE_TYPE_ADDED =
      ChangeType._(1, _omitEnumNames ? '' : 'CHANGE_TYPE_ADDED');
  static const ChangeType CHANGE_TYPE_MODIFIED =
      ChangeType._(2, _omitEnumNames ? '' : 'CHANGE_TYPE_MODIFIED');
  static const ChangeType CHANGE_TYPE_DELETED =
      ChangeType._(3, _omitEnumNames ? '' : 'CHANGE_TYPE_DELETED');
  static const ChangeType CHANGE_TYPE_RENAMED =
      ChangeType._(4, _omitEnumNames ? '' : 'CHANGE_TYPE_RENAMED');

  static const $core.List<ChangeType> values = <ChangeType>[
    CHANGE_TYPE_UNSPECIFIED,
    CHANGE_TYPE_ADDED,
    CHANGE_TYPE_MODIFIED,
    CHANGE_TYPE_DELETED,
    CHANGE_TYPE_RENAMED,
  ];

  static final $core.List<ChangeType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static ChangeType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ChangeType._(super.value, super.name);
}

class DiffLineKind extends $pb.ProtobufEnum {
  static const DiffLineKind DIFF_LINE_KIND_UNSPECIFIED =
      DiffLineKind._(0, _omitEnumNames ? '' : 'DIFF_LINE_KIND_UNSPECIFIED');
  static const DiffLineKind DIFF_LINE_KIND_SAME =
      DiffLineKind._(1, _omitEnumNames ? '' : 'DIFF_LINE_KIND_SAME');
  static const DiffLineKind DIFF_LINE_KIND_ADDED =
      DiffLineKind._(2, _omitEnumNames ? '' : 'DIFF_LINE_KIND_ADDED');
  static const DiffLineKind DIFF_LINE_KIND_REMOVED =
      DiffLineKind._(3, _omitEnumNames ? '' : 'DIFF_LINE_KIND_REMOVED');

  /// Unchanged lines left out; skipped says how many.
  static const DiffLineKind DIFF_LINE_KIND_SKIPPED =
      DiffLineKind._(4, _omitEnumNames ? '' : 'DIFF_LINE_KIND_SKIPPED');

  static const $core.List<DiffLineKind> values = <DiffLineKind>[
    DIFF_LINE_KIND_UNSPECIFIED,
    DIFF_LINE_KIND_SAME,
    DIFF_LINE_KIND_ADDED,
    DIFF_LINE_KIND_REMOVED,
    DIFF_LINE_KIND_SKIPPED,
  ];

  static final $core.List<DiffLineKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static DiffLineKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DiffLineKind._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
