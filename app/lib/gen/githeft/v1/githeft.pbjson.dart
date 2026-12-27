// This is a generated file - do not edit.
//
// Generated from githeft/v1/githeft.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use authTypeDescriptor instead')
const AuthType$json = {
  '1': 'AuthType',
  '2': [
    {'1': 'AUTH_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'AUTH_TYPE_NONE', '2': 1},
    {'1': 'AUTH_TYPE_SSH', '2': 2},
    {'1': 'AUTH_TYPE_HTTPS', '2': 3},
  ],
};

/// Descriptor for `AuthType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List authTypeDescriptor = $convert.base64Decode(
    'CghBdXRoVHlwZRIZChVBVVRIX1RZUEVfVU5TUEVDSUZJRUQQABISCg5BVVRIX1RZUEVfTk9ORR'
    'ABEhEKDUFVVEhfVFlQRV9TU0gQAhITCg9BVVRIX1RZUEVfSFRUUFMQAw==');

@$core.Deprecated('Use titleFromDescriptor instead')
const TitleFrom$json = {
  '1': 'TitleFrom',
  '2': [
    {'1': 'TITLE_FROM_UNSPECIFIED', '2': 0},
    {'1': 'TITLE_FROM_HEADING', '2': 1},
    {'1': 'TITLE_FROM_FRONT_MATTER', '2': 2},
    {'1': 'TITLE_FROM_FILE_NAME', '2': 3},
  ],
};

/// Descriptor for `TitleFrom`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List titleFromDescriptor = $convert.base64Decode(
    'CglUaXRsZUZyb20SGgoWVElUTEVfRlJPTV9VTlNQRUNJRklFRBAAEhYKElRJVExFX0ZST01fSE'
    'VBRElORxABEhsKF1RJVExFX0ZST01fRlJPTlRfTUFUVEVSEAISGAoUVElUTEVfRlJPTV9GSUxF'
    'X05BTUUQAw==');

@$core.Deprecated('Use dateFormatDescriptor instead')
const DateFormat$json = {
  '1': 'DateFormat',
  '2': [
    {'1': 'DATE_FORMAT_UNSPECIFIED', '2': 0},
    {'1': 'DATE_FORMAT_ISO8601', '2': 1},
    {'1': 'DATE_FORMAT_ISO8601_ZONE', '2': 2},
    {'1': 'DATE_FORMAT_UNIX', '2': 3},
    {'1': 'DATE_FORMAT_UNIX_MS', '2': 4},
    {'1': 'DATE_FORMAT_DATE', '2': 5},
    {'1': 'DATE_FORMAT_NONE', '2': 6},
  ],
};

/// Descriptor for `DateFormat`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List dateFormatDescriptor = $convert.base64Decode(
    'CgpEYXRlRm9ybWF0EhsKF0RBVEVfRk9STUFUX1VOU1BFQ0lGSUVEEAASFwoTREFURV9GT1JNQV'
    'RfSVNPODYwMRABEhwKGERBVEVfRk9STUFUX0lTTzg2MDFfWk9ORRACEhQKEERBVEVfRk9STUFU'
    'X1VOSVgQAxIXChNEQVRFX0ZPUk1BVF9VTklYX01TEAQSFAoQREFURV9GT1JNQVRfREFURRAFEh'
    'QKEERBVEVfRk9STUFUX05PTkUQBg==');

@$core.Deprecated('Use newNoteNameDescriptor instead')
const NewNoteName$json = {
  '1': 'NewNoteName',
  '2': [
    {'1': 'NEW_NOTE_NAME_UNSPECIFIED', '2': 0},
    {'1': 'NEW_NOTE_NAME_TITLE', '2': 1},
    {'1': 'NEW_NOTE_NAME_DATE_TIME', '2': 2},
  ],
};

/// Descriptor for `NewNoteName`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List newNoteNameDescriptor = $convert.base64Decode(
    'CgtOZXdOb3RlTmFtZRIdChlORVdfTk9URV9OQU1FX1VOU1BFQ0lGSUVEEAASFwoTTkVXX05PVE'
    'VfTkFNRV9USVRMRRABEhsKF05FV19OT1RFX05BTUVfREFURV9USU1FEAI=');

@$core.Deprecated('Use sshKeyTypeDescriptor instead')
const SshKeyType$json = {
  '1': 'SshKeyType',
  '2': [
    {'1': 'SSH_KEY_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'SSH_KEY_TYPE_ED25519', '2': 1},
    {'1': 'SSH_KEY_TYPE_RSA', '2': 2},
  ],
};

/// Descriptor for `SshKeyType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List sshKeyTypeDescriptor = $convert.base64Decode(
    'CgpTc2hLZXlUeXBlEhwKGFNTSF9LRVlfVFlQRV9VTlNQRUNJRklFRBAAEhgKFFNTSF9LRVlfVF'
    'lQRV9FRDI1NTE5EAESFAoQU1NIX0tFWV9UWVBFX1JTQRAC');

@$core.Deprecated('Use noteTypeDescriptor instead')
const NoteType$json = {
  '1': 'NoteType',
  '2': [
    {'1': 'NOTE_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'NOTE_TYPE_MARKDOWN', '2': 1},
    {'1': 'NOTE_TYPE_CHECKLIST', '2': 2},
    {'1': 'NOTE_TYPE_JOURNAL', '2': 3},
  ],
};

/// Descriptor for `NoteType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List noteTypeDescriptor = $convert.base64Decode(
    'CghOb3RlVHlwZRIZChVOT1RFX1RZUEVfVU5TUEVDSUZJRUQQABIWChJOT1RFX1RZUEVfTUFSS0'
    'RPV04QARIXChNOT1RFX1RZUEVfQ0hFQ0tMSVNUEAISFQoRTk9URV9UWVBFX0pPVVJOQUwQAw==');

@$core.Deprecated('Use sortOrderDescriptor instead')
const SortOrder$json = {
  '1': 'SortOrder',
  '2': [
    {'1': 'SORT_ORDER_UNSPECIFIED', '2': 0},
    {'1': 'SORT_ORDER_MODIFIED_DESC', '2': 1},
    {'1': 'SORT_ORDER_CREATED_DESC', '2': 2},
    {'1': 'SORT_ORDER_TITLE_ASC', '2': 3},
    {'1': 'SORT_ORDER_PATH_ASC', '2': 4},
  ],
};

/// Descriptor for `SortOrder`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List sortOrderDescriptor = $convert.base64Decode(
    'CglTb3J0T3JkZXISGgoWU09SVF9PUkRFUl9VTlNQRUNJRklFRBAAEhwKGFNPUlRfT1JERVJfTU'
    '9ESUZJRURfREVTQxABEhsKF1NPUlRfT1JERVJfQ1JFQVRFRF9ERVNDEAISGAoUU09SVF9PUkRF'
    'Ul9USVRMRV9BU0MQAxIXChNTT1JUX09SREVSX1BBVEhfQVNDEAQ=');

@$core.Deprecated('Use archiveFilterDescriptor instead')
const ArchiveFilter$json = {
  '1': 'ArchiveFilter',
  '2': [
    {'1': 'ARCHIVE_FILTER_UNSPECIFIED', '2': 0},
    {'1': 'ARCHIVE_FILTER_ONLY', '2': 1},
    {'1': 'ARCHIVE_FILTER_INCLUDE', '2': 2},
  ],
};

/// Descriptor for `ArchiveFilter`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List archiveFilterDescriptor = $convert.base64Decode(
    'Cg1BcmNoaXZlRmlsdGVyEh4KGkFSQ0hJVkVfRklMVEVSX1VOU1BFQ0lGSUVEEAASFwoTQVJDSE'
    'lWRV9GSUxURVJfT05MWRABEhoKFkFSQ0hJVkVfRklMVEVSX0lOQ0xVREUQAg==');

@$core.Deprecated('Use hostKindDescriptor instead')
const HostKind$json = {
  '1': 'HostKind',
  '2': [
    {'1': 'HOST_KIND_UNSPECIFIED', '2': 0},
    {'1': 'HOST_KIND_GITHUB', '2': 1},
    {'1': 'HOST_KIND_GITLAB', '2': 2},
    {'1': 'HOST_KIND_GITEA', '2': 3},
  ],
};

/// Descriptor for `HostKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List hostKindDescriptor = $convert.base64Decode(
    'CghIb3N0S2luZBIZChVIT1NUX0tJTkRfVU5TUEVDSUZJRUQQABIUChBIT1NUX0tJTkRfR0lUSF'
    'VCEAESFAoQSE9TVF9LSU5EX0dJVExBQhACEhMKD0hPU1RfS0lORF9HSVRFQRAD');

@$core.Deprecated('Use conflictChunkKindDescriptor instead')
const ConflictChunkKind$json = {
  '1': 'ConflictChunkKind',
  '2': [
    {'1': 'CONFLICT_CHUNK_KIND_UNSPECIFIED', '2': 0},
    {'1': 'CONFLICT_CHUNK_KIND_SAME', '2': 1},
    {'1': 'CONFLICT_CHUNK_KIND_OURS', '2': 2},
    {'1': 'CONFLICT_CHUNK_KIND_THEIRS', '2': 3},
    {'1': 'CONFLICT_CHUNK_KIND_CONFLICT', '2': 4},
  ],
};

/// Descriptor for `ConflictChunkKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List conflictChunkKindDescriptor = $convert.base64Decode(
    'ChFDb25mbGljdENodW5rS2luZBIjCh9DT05GTElDVF9DSFVOS19LSU5EX1VOU1BFQ0lGSUVEEA'
    'ASHAoYQ09ORkxJQ1RfQ0hVTktfS0lORF9TQU1FEAESHAoYQ09ORkxJQ1RfQ0hVTktfS0lORF9P'
    'VVJTEAISHgoaQ09ORkxJQ1RfQ0hVTktfS0lORF9USEVJUlMQAxIgChxDT05GTElDVF9DSFVOS1'
    '9LSU5EX0NPTkZMSUNUEAQ=');

@$core.Deprecated('Use syncStateDescriptor instead')
const SyncState$json = {
  '1': 'SyncState',
  '2': [
    {'1': 'SYNC_STATE_UNSPECIFIED', '2': 0},
    {'1': 'SYNC_STATE_IDLE', '2': 1},
    {'1': 'SYNC_STATE_SYNCING', '2': 2},
    {'1': 'SYNC_STATE_ERROR', '2': 3},
    {'1': 'SYNC_STATE_LOCAL_ONLY', '2': 4},
  ],
};

/// Descriptor for `SyncState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List syncStateDescriptor = $convert.base64Decode(
    'CglTeW5jU3RhdGUSGgoWU1lOQ19TVEFURV9VTlNQRUNJRklFRBAAEhMKD1NZTkNfU1RBVEVfSU'
    'RMRRABEhYKElNZTkNfU1RBVEVfU1lOQ0lORxACEhQKEFNZTkNfU1RBVEVfRVJST1IQAxIZChVT'
    'WU5DX1NUQVRFX0xPQ0FMX09OTFkQBA==');

@$core.Deprecated('Use importResultDescriptor instead')
const ImportResult$json = {
  '1': 'ImportResult',
  '2': [
    {'1': 'IMPORT_RESULT_UNSPECIFIED', '2': 0},
    {'1': 'IMPORT_RESULT_UPDATED', '2': 1},
    {'1': 'IMPORT_RESULT_CLONED', '2': 2},
    {'1': 'IMPORT_RESULT_OPENED', '2': 3},
    {'1': 'IMPORT_RESULT_SKIPPED', '2': 4},
    {'1': 'IMPORT_RESULT_FAILED', '2': 5},
  ],
};

/// Descriptor for `ImportResult`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List importResultDescriptor = $convert.base64Decode(
    'CgxJbXBvcnRSZXN1bHQSHQoZSU1QT1JUX1JFU1VMVF9VTlNQRUNJRklFRBAAEhkKFUlNUE9SVF'
    '9SRVNVTFRfVVBEQVRFRBABEhgKFElNUE9SVF9SRVNVTFRfQ0xPTkVEEAISGAoUSU1QT1JUX1JF'
    'U1VMVF9PUEVORUQQAxIZChVJTVBPUlRfUkVTVUxUX1NLSVBQRUQQBBIYChRJTVBPUlRfUkVTVU'
    'xUX0ZBSUxFRBAF');

@$core.Deprecated('Use commitOriginDescriptor instead')
const CommitOrigin$json = {
  '1': 'CommitOrigin',
  '2': [
    {'1': 'COMMIT_ORIGIN_UNSPECIFIED', '2': 0},
    {'1': 'COMMIT_ORIGIN_APP', '2': 1},
    {'1': 'COMMIT_ORIGIN_MANUAL', '2': 2},
  ],
};

/// Descriptor for `CommitOrigin`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List commitOriginDescriptor = $convert.base64Decode(
    'CgxDb21taXRPcmlnaW4SHQoZQ09NTUlUX09SSUdJTl9VTlNQRUNJRklFRBAAEhUKEUNPTU1JVF'
    '9PUklHSU5fQVBQEAESGAoUQ09NTUlUX09SSUdJTl9NQU5VQUwQAg==');

@$core.Deprecated('Use changeTypeDescriptor instead')
const ChangeType$json = {
  '1': 'ChangeType',
  '2': [
    {'1': 'CHANGE_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'CHANGE_TYPE_ADDED', '2': 1},
    {'1': 'CHANGE_TYPE_MODIFIED', '2': 2},
    {'1': 'CHANGE_TYPE_DELETED', '2': 3},
    {'1': 'CHANGE_TYPE_RENAMED', '2': 4},
  ],
};

/// Descriptor for `ChangeType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List changeTypeDescriptor = $convert.base64Decode(
    'CgpDaGFuZ2VUeXBlEhsKF0NIQU5HRV9UWVBFX1VOU1BFQ0lGSUVEEAASFQoRQ0hBTkdFX1RZUE'
    'VfQURERUQQARIYChRDSEFOR0VfVFlQRV9NT0RJRklFRBACEhcKE0NIQU5HRV9UWVBFX0RFTEVU'
    'RUQQAxIXChNDSEFOR0VfVFlQRV9SRU5BTUVEEAQ=');

@$core.Deprecated('Use diffLineKindDescriptor instead')
const DiffLineKind$json = {
  '1': 'DiffLineKind',
  '2': [
    {'1': 'DIFF_LINE_KIND_UNSPECIFIED', '2': 0},
    {'1': 'DIFF_LINE_KIND_SAME', '2': 1},
    {'1': 'DIFF_LINE_KIND_ADDED', '2': 2},
    {'1': 'DIFF_LINE_KIND_REMOVED', '2': 3},
    {'1': 'DIFF_LINE_KIND_SKIPPED', '2': 4},
  ],
};

/// Descriptor for `DiffLineKind`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List diffLineKindDescriptor = $convert.base64Decode(
    'CgxEaWZmTGluZUtpbmQSHgoaRElGRl9MSU5FX0tJTkRfVU5TUEVDSUZJRUQQABIXChNESUZGX0'
    'xJTkVfS0lORF9TQU1FEAESGAoURElGRl9MSU5FX0tJTkRfQURERUQQAhIaChZESUZGX0xJTkVf'
    'S0lORF9SRU1PVkVEEAMSGgoWRElGRl9MSU5FX0tJTkRfU0tJUFBFRBAE');

@$core.Deprecated('Use remoteDescriptor instead')
const Remote$json = {
  '1': 'Remote',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {
      '1': 'auth_type',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.AuthType',
      '10': 'authType'
    },
    {'1': 'ssh_key_id', '3': 3, '4': 1, '5': 9, '10': 'sshKeyId'},
    {'1': 'username', '3': 4, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password', '3': 5, '4': 1, '5': 9, '10': 'password'},
    {'1': 'password_stored', '3': 6, '4': 1, '5': 8, '10': 'passwordStored'},
    {'1': 'branch', '3': 7, '4': 1, '5': 9, '10': 'branch'},
  ],
};

/// Descriptor for `Remote`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List remoteDescriptor = $convert.base64Decode(
    'CgZSZW1vdGUSEAoDdXJsGAEgASgJUgN1cmwSMQoJYXV0aF90eXBlGAIgASgOMhQuZ2l0aGVmdC'
    '52MS5BdXRoVHlwZVIIYXV0aFR5cGUSHAoKc3NoX2tleV9pZBgDIAEoCVIIc3NoS2V5SWQSGgoI'
    'dXNlcm5hbWUYBCABKAlSCHVzZXJuYW1lEhoKCHBhc3N3b3JkGAUgASgJUghwYXNzd29yZBInCg'
    '9wYXNzd29yZF9zdG9yZWQYBiABKAhSDnBhc3N3b3JkU3RvcmVkEhYKBmJyYW5jaBgHIAEoCVIG'
    'YnJhbmNo');

@$core.Deprecated('Use authorDescriptor instead')
const Author$json = {
  '1': 'Author',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `Author`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List authorDescriptor = $convert.base64Decode(
    'CgZBdXRob3ISEgoEbmFtZRgBIAEoCVIEbmFtZRIUCgVlbWFpbBgCIAEoCVIFZW1haWw=');

@$core.Deprecated('Use notebookDescriptor instead')
const Notebook$json = {
  '1': 'Notebook',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'path', '3': 3, '4': 1, '5': 9, '10': 'path'},
    {
      '1': 'remote',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Remote',
      '10': 'remote'
    },
    {
      '1': 'mirrors',
      '3': 16,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Remote',
      '10': 'mirrors'
    },
    {
      '1': 'author',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Author',
      '10': 'author'
    },
    {'1': 'auto_sync', '3': 6, '4': 1, '5': 8, '10': 'autoSync'},
    {
      '1': 'new_note_name',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.NewNoteName',
      '10': 'newNoteName'
    },
    {'1': 'default_folder', '3': 8, '4': 1, '5': 9, '10': 'defaultFolder'},
    {'1': 'note_extensions', '3': 9, '4': 3, '5': 9, '10': 'noteExtensions'},
    {
      '1': 'title_from',
      '3': 10,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.TitleFrom',
      '10': 'titleFrom'
    },
    {
      '1': 'front_matter',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.FrontMatter',
      '10': 'frontMatter'
    },
    {'1': 'web_url', '3': 12, '4': 1, '5': 9, '10': 'webUrl'},
    {'1': 'web_name', '3': 13, '4': 1, '5': 9, '10': 'webName'},
    {
      '1': 'settings_on_device',
      '3': 14,
      '4': 1,
      '5': 8,
      '10': 'settingsOnDevice'
    },
    {
      '1': 'has_shared_settings',
      '3': 15,
      '4': 1,
      '5': 8,
      '10': 'hasSharedSettings'
    },
    {'1': 'squash_commits', '3': 17, '4': 1, '5': 8, '10': 'squashCommits'},
  ],
};

/// Descriptor for `Notebook`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notebookDescriptor = $convert.base64Decode(
    'CghOb3RlYm9vaxIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZRISCgRwYXRoGA'
    'MgASgJUgRwYXRoEioKBnJlbW90ZRgEIAEoCzISLmdpdGhlZnQudjEuUmVtb3RlUgZyZW1vdGUS'
    'LAoHbWlycm9ycxgQIAMoCzISLmdpdGhlZnQudjEuUmVtb3RlUgdtaXJyb3JzEioKBmF1dGhvch'
    'gFIAEoCzISLmdpdGhlZnQudjEuQXV0aG9yUgZhdXRob3ISGwoJYXV0b19zeW5jGAYgASgIUghh'
    'dXRvU3luYxI7Cg1uZXdfbm90ZV9uYW1lGAcgASgOMhcuZ2l0aGVmdC52MS5OZXdOb3RlTmFtZV'
    'ILbmV3Tm90ZU5hbWUSJQoOZGVmYXVsdF9mb2xkZXIYCCABKAlSDWRlZmF1bHRGb2xkZXISJwoP'
    'bm90ZV9leHRlbnNpb25zGAkgAygJUg5ub3RlRXh0ZW5zaW9ucxI0Cgp0aXRsZV9mcm9tGAogAS'
    'gOMhUuZ2l0aGVmdC52MS5UaXRsZUZyb21SCXRpdGxlRnJvbRI6Cgxmcm9udF9tYXR0ZXIYCyAB'
    'KAsyFy5naXRoZWZ0LnYxLkZyb250TWF0dGVyUgtmcm9udE1hdHRlchIXCgd3ZWJfdXJsGAwgAS'
    'gJUgZ3ZWJVcmwSGQoId2ViX25hbWUYDSABKAlSB3dlYk5hbWUSLAoSc2V0dGluZ3Nfb25fZGV2'
    'aWNlGA4gASgIUhBzZXR0aW5nc09uRGV2aWNlEi4KE2hhc19zaGFyZWRfc2V0dGluZ3MYDyABKA'
    'hSEWhhc1NoYXJlZFNldHRpbmdzEiUKDnNxdWFzaF9jb21taXRzGBEgASgIUg1zcXVhc2hDb21t'
    'aXRz');

@$core.Deprecated('Use frontMatterDescriptor instead')
const FrontMatter$json = {
  '1': 'FrontMatter',
  '2': [
    {'1': 'disabled', '3': 1, '4': 1, '5': 8, '10': 'disabled'},
    {'1': 'created_key', '3': 2, '4': 1, '5': 9, '10': 'createdKey'},
    {'1': 'modified_key', '3': 3, '4': 1, '5': 9, '10': 'modifiedKey'},
    {'1': 'tags_key', '3': 4, '4': 1, '5': 9, '10': 'tagsKey'},
    {
      '1': 'date_format',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.DateFormat',
      '10': 'dateFormat'
    },
    {'1': 'extra', '3': 6, '4': 1, '5': 9, '10': 'extra'},
  ],
};

/// Descriptor for `FrontMatter`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List frontMatterDescriptor = $convert.base64Decode(
    'CgtGcm9udE1hdHRlchIaCghkaXNhYmxlZBgBIAEoCFIIZGlzYWJsZWQSHwoLY3JlYXRlZF9rZX'
    'kYAiABKAlSCmNyZWF0ZWRLZXkSIQoMbW9kaWZpZWRfa2V5GAMgASgJUgttb2RpZmllZEtleRIZ'
    'Cgh0YWdzX2tleRgEIAEoCVIHdGFnc0tleRI3CgtkYXRlX2Zvcm1hdBgFIAEoDjIWLmdpdGhlZn'
    'QudjEuRGF0ZUZvcm1hdFIKZGF0ZUZvcm1hdBIUCgVleHRyYRgGIAEoCVIFZXh0cmE=');

@$core.Deprecated('Use listNotebooksRequestDescriptor instead')
const ListNotebooksRequest$json = {
  '1': 'ListNotebooksRequest',
};

/// Descriptor for `ListNotebooksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listNotebooksRequestDescriptor =
    $convert.base64Decode('ChRMaXN0Tm90ZWJvb2tzUmVxdWVzdA==');

@$core.Deprecated('Use listNotebooksResponseDescriptor instead')
const ListNotebooksResponse$json = {
  '1': 'ListNotebooksResponse',
  '2': [
    {
      '1': 'notebooks',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Notebook',
      '10': 'notebooks'
    },
  ],
};

/// Descriptor for `ListNotebooksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listNotebooksResponseDescriptor = $convert.base64Decode(
    'ChVMaXN0Tm90ZWJvb2tzUmVzcG9uc2USMgoJbm90ZWJvb2tzGAEgAygLMhQuZ2l0aGVmdC52MS'
    '5Ob3RlYm9va1IJbm90ZWJvb2tz');

@$core.Deprecated('Use createNotebookRequestDescriptor instead')
const CreateNotebookRequest$json = {
  '1': 'CreateNotebookRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'empty', '3': 2, '4': 1, '5': 8, '9': 0, '10': 'empty'},
    {
      '1': 'clone_remote',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Remote',
      '9': 0,
      '10': 'cloneRemote'
    },
    {
      '1': 'existing_path',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'existingPath'
    },
    {
      '1': 'author',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Author',
      '10': 'author'
    },
    {
      '1': 'remote',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Remote',
      '10': 'remote'
    },
    {'1': 'target_path', '3': 7, '4': 1, '5': 9, '10': 'targetPath'},
    {'1': 'clone_depth', '3': 8, '4': 1, '5': 5, '10': 'cloneDepth'},
  ],
  '8': [
    {'1': 'source'},
  ],
};

/// Descriptor for `CreateNotebookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createNotebookRequestDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVOb3RlYm9va1JlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRIWCgVlbXB0eRgCIA'
    'EoCEgAUgVlbXB0eRI3CgxjbG9uZV9yZW1vdGUYAyABKAsyEi5naXRoZWZ0LnYxLlJlbW90ZUgA'
    'UgtjbG9uZVJlbW90ZRIlCg1leGlzdGluZ19wYXRoGAQgASgJSABSDGV4aXN0aW5nUGF0aBIqCg'
    'ZhdXRob3IYBSABKAsyEi5naXRoZWZ0LnYxLkF1dGhvclIGYXV0aG9yEioKBnJlbW90ZRgGIAEo'
    'CzISLmdpdGhlZnQudjEuUmVtb3RlUgZyZW1vdGUSHwoLdGFyZ2V0X3BhdGgYByABKAlSCnRhcm'
    'dldFBhdGgSHwoLY2xvbmVfZGVwdGgYCCABKAVSCmNsb25lRGVwdGhCCAoGc291cmNl');

@$core.Deprecated('Use updateNotebookRequestDescriptor instead')
const UpdateNotebookRequest$json = {
  '1': 'UpdateNotebookRequest',
  '2': [
    {
      '1': 'notebook',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Notebook',
      '10': 'notebook'
    },
    {
      '1': 'replace_shared_settings',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'replaceSharedSettings'
    },
  ],
};

/// Descriptor for `UpdateNotebookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateNotebookRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVOb3RlYm9va1JlcXVlc3QSMAoIbm90ZWJvb2sYASABKAsyFC5naXRoZWZ0LnYxLk'
    '5vdGVib29rUghub3RlYm9vaxI2ChdyZXBsYWNlX3NoYXJlZF9zZXR0aW5ncxgCIAEoCFIVcmVw'
    'bGFjZVNoYXJlZFNldHRpbmdz');

@$core.Deprecated('Use deleteNotebookRequestDescriptor instead')
const DeleteNotebookRequest$json = {
  '1': 'DeleteNotebookRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'delete_files', '3': 2, '4': 1, '5': 8, '10': 'deleteFiles'},
  ],
};

/// Descriptor for `DeleteNotebookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteNotebookRequestDescriptor = $convert.base64Decode(
    'ChVEZWxldGVOb3RlYm9va1JlcXVlc3QSDgoCaWQYASABKAlSAmlkEiEKDGRlbGV0ZV9maWxlcx'
    'gCIAEoCFILZGVsZXRlRmlsZXM=');

@$core.Deprecated('Use deleteNotebookResponseDescriptor instead')
const DeleteNotebookResponse$json = {
  '1': 'DeleteNotebookResponse',
};

/// Descriptor for `DeleteNotebookResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteNotebookResponseDescriptor =
    $convert.base64Decode('ChZEZWxldGVOb3RlYm9va1Jlc3BvbnNl');

@$core.Deprecated('Use sshKeyDescriptor instead')
const SshKey$json = {
  '1': 'SshKey',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'type',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.SshKeyType',
      '10': 'type'
    },
    {'1': 'public_key', '3': 3, '4': 1, '5': 9, '10': 'publicKey'},
    {'1': 'fingerprint', '3': 4, '4': 1, '5': 9, '10': 'fingerprint'},
    {'1': 'name', '3': 5, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SshKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sshKeyDescriptor = $convert.base64Decode(
    'CgZTc2hLZXkSDgoCaWQYASABKAlSAmlkEioKBHR5cGUYAiABKA4yFi5naXRoZWZ0LnYxLlNzaE'
    'tleVR5cGVSBHR5cGUSHQoKcHVibGljX2tleRgDIAEoCVIJcHVibGljS2V5EiAKC2ZpbmdlcnBy'
    'aW50GAQgASgJUgtmaW5nZXJwcmludBISCgRuYW1lGAUgASgJUgRuYW1l');

@$core.Deprecated('Use generateSshKeyRequestDescriptor instead')
const GenerateSshKeyRequest$json = {
  '1': 'GenerateSshKeyRequest',
  '2': [
    {
      '1': 'type',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.SshKeyType',
      '10': 'type'
    },
    {'1': 'comment', '3': 2, '4': 1, '5': 9, '10': 'comment'},
  ],
};

/// Descriptor for `GenerateSshKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List generateSshKeyRequestDescriptor = $convert.base64Decode(
    'ChVHZW5lcmF0ZVNzaEtleVJlcXVlc3QSKgoEdHlwZRgBIAEoDjIWLmdpdGhlZnQudjEuU3NoS2'
    'V5VHlwZVIEdHlwZRIYCgdjb21tZW50GAIgASgJUgdjb21tZW50');

@$core.Deprecated('Use importSshKeyRequestDescriptor instead')
const ImportSshKeyRequest$json = {
  '1': 'ImportSshKeyRequest',
  '2': [
    {'1': 'private_key', '3': 1, '4': 1, '5': 9, '10': 'privateKey'},
    {'1': 'passphrase', '3': 2, '4': 1, '5': 9, '10': 'passphrase'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `ImportSshKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importSshKeyRequestDescriptor = $convert.base64Decode(
    'ChNJbXBvcnRTc2hLZXlSZXF1ZXN0Eh8KC3ByaXZhdGVfa2V5GAEgASgJUgpwcml2YXRlS2V5Eh'
    '4KCnBhc3NwaHJhc2UYAiABKAlSCnBhc3NwaHJhc2USEgoEbmFtZRgDIAEoCVIEbmFtZQ==');

@$core.Deprecated('Use getSshKeyRequestDescriptor instead')
const GetSshKeyRequest$json = {
  '1': 'GetSshKeyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetSshKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSshKeyRequestDescriptor =
    $convert.base64Decode('ChBHZXRTc2hLZXlSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use listSshKeysRequestDescriptor instead')
const ListSshKeysRequest$json = {
  '1': 'ListSshKeysRequest',
};

/// Descriptor for `ListSshKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSshKeysRequestDescriptor =
    $convert.base64Decode('ChJMaXN0U3NoS2V5c1JlcXVlc3Q=');

@$core.Deprecated('Use listSshKeysResponseDescriptor instead')
const ListSshKeysResponse$json = {
  '1': 'ListSshKeysResponse',
  '2': [
    {
      '1': 'keys',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.SshKey',
      '10': 'keys'
    },
  ],
};

/// Descriptor for `ListSshKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSshKeysResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0U3NoS2V5c1Jlc3BvbnNlEiYKBGtleXMYASADKAsyEi5naXRoZWZ0LnYxLlNzaEtleV'
    'IEa2V5cw==');

@$core.Deprecated('Use renameSshKeyRequestDescriptor instead')
const RenameSshKeyRequest$json = {
  '1': 'RenameSshKeyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `RenameSshKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameSshKeyRequestDescriptor = $convert.base64Decode(
    'ChNSZW5hbWVTc2hLZXlSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW'
    '1l');

@$core.Deprecated('Use deleteSshKeyRequestDescriptor instead')
const DeleteSshKeyRequest$json = {
  '1': 'DeleteSshKeyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteSshKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteSshKeyRequestDescriptor = $convert
    .base64Decode('ChNEZWxldGVTc2hLZXlSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use deleteSshKeyResponseDescriptor instead')
const DeleteSshKeyResponse$json = {
  '1': 'DeleteSshKeyResponse',
};

/// Descriptor for `DeleteSshKeyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteSshKeyResponseDescriptor =
    $convert.base64Decode('ChREZWxldGVTc2hLZXlSZXNwb25zZQ==');

@$core.Deprecated('Use listHostKeysRequestDescriptor instead')
const ListHostKeysRequest$json = {
  '1': 'ListHostKeysRequest',
};

/// Descriptor for `ListHostKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listHostKeysRequestDescriptor =
    $convert.base64Decode('ChNMaXN0SG9zdEtleXNSZXF1ZXN0');

@$core.Deprecated('Use hostKeyDescriptor instead')
const HostKey$json = {
  '1': 'HostKey',
  '2': [
    {'1': 'host', '3': 1, '4': 1, '5': 9, '10': 'host'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'fingerprint', '3': 3, '4': 1, '5': 9, '10': 'fingerprint'},
  ],
};

/// Descriptor for `HostKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostKeyDescriptor = $convert.base64Decode(
    'CgdIb3N0S2V5EhIKBGhvc3QYASABKAlSBGhvc3QSEgoEdHlwZRgCIAEoCVIEdHlwZRIgCgtmaW'
    '5nZXJwcmludBgDIAEoCVILZmluZ2VycHJpbnQ=');

@$core.Deprecated('Use listHostKeysResponseDescriptor instead')
const ListHostKeysResponse$json = {
  '1': 'ListHostKeysResponse',
  '2': [
    {
      '1': 'keys',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.HostKey',
      '10': 'keys'
    },
  ],
};

/// Descriptor for `ListHostKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listHostKeysResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0SG9zdEtleXNSZXNwb25zZRInCgRrZXlzGAEgAygLMhMuZ2l0aGVmdC52MS5Ib3N0S2'
    'V5UgRrZXlz');

@$core.Deprecated('Use testRemoteRequestDescriptor instead')
const TestRemoteRequest$json = {
  '1': 'TestRemoteRequest',
  '2': [
    {
      '1': 'remote',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Remote',
      '10': 'remote'
    },
    {'1': 'notebook_id', '3': 2, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `TestRemoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testRemoteRequestDescriptor = $convert.base64Decode(
    'ChFUZXN0UmVtb3RlUmVxdWVzdBIqCgZyZW1vdGUYASABKAsyEi5naXRoZWZ0LnYxLlJlbW90ZV'
    'IGcmVtb3RlEh8KC25vdGVib29rX2lkGAIgASgJUgpub3RlYm9va0lk');

@$core.Deprecated('Use testRemoteResponseDescriptor instead')
const TestRemoteResponse$json = {
  '1': 'TestRemoteResponse',
  '2': [
    {'1': 'branches', '3': 1, '4': 3, '5': 9, '10': 'branches'},
    {'1': 'default_branch', '3': 2, '4': 1, '5': 9, '10': 'defaultBranch'},
  ],
};

/// Descriptor for `TestRemoteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testRemoteResponseDescriptor = $convert.base64Decode(
    'ChJUZXN0UmVtb3RlUmVzcG9uc2USGgoIYnJhbmNoZXMYASADKAlSCGJyYW5jaGVzEiUKDmRlZm'
    'F1bHRfYnJhbmNoGAIgASgJUg1kZWZhdWx0QnJhbmNo');

@$core.Deprecated('Use forgetHostKeyRequestDescriptor instead')
const ForgetHostKeyRequest$json = {
  '1': 'ForgetHostKeyRequest',
  '2': [
    {'1': 'host', '3': 1, '4': 1, '5': 9, '10': 'host'},
  ],
};

/// Descriptor for `ForgetHostKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List forgetHostKeyRequestDescriptor = $convert
    .base64Decode('ChRGb3JnZXRIb3N0S2V5UmVxdWVzdBISCgRob3N0GAEgASgJUgRob3N0');

@$core.Deprecated('Use forgetHostKeyResponseDescriptor instead')
const ForgetHostKeyResponse$json = {
  '1': 'ForgetHostKeyResponse',
};

/// Descriptor for `ForgetHostKeyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List forgetHostKeyResponseDescriptor =
    $convert.base64Decode('ChVGb3JnZXRIb3N0S2V5UmVzcG9uc2U=');

@$core.Deprecated('Use noteSummaryDescriptor instead')
const NoteSummary$json = {
  '1': 'NoteSummary',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
    {'1': 'tags', '3': 4, '4': 3, '5': 9, '10': 'tags'},
    {'1': 'created', '3': 5, '4': 1, '5': 3, '10': 'created'},
    {'1': 'modified', '3': 6, '4': 1, '5': 3, '10': 'modified'},
    {'1': 'conflict', '3': 7, '4': 1, '5': 8, '10': 'conflict'},
    {'1': 'pinned', '3': 8, '4': 1, '5': 8, '10': 'pinned'},
    {
      '1': 'type',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.NoteType',
      '10': 'type'
    },
    {'1': 'archived', '3': 10, '4': 1, '5': 8, '10': 'archived'},
    {'1': 'color', '3': 11, '4': 1, '5': 9, '10': 'color'},
    {
      '1': 'reminder',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Reminder',
      '10': 'reminder'
    },
    {'1': 'ignored', '3': 13, '4': 1, '5': 8, '10': 'ignored'},
  ],
};

/// Descriptor for `NoteSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noteSummaryDescriptor = $convert.base64Decode(
    'CgtOb3RlU3VtbWFyeRISCgRwYXRoGAEgASgJUgRwYXRoEhQKBXRpdGxlGAIgASgJUgV0aXRsZR'
    'IYCgdleGNlcnB0GAMgASgJUgdleGNlcnB0EhIKBHRhZ3MYBCADKAlSBHRhZ3MSGAoHY3JlYXRl'
    'ZBgFIAEoA1IHY3JlYXRlZBIaCghtb2RpZmllZBgGIAEoA1IIbW9kaWZpZWQSGgoIY29uZmxpY3'
    'QYByABKAhSCGNvbmZsaWN0EhYKBnBpbm5lZBgIIAEoCFIGcGlubmVkEigKBHR5cGUYCSABKA4y'
    'FC5naXRoZWZ0LnYxLk5vdGVUeXBlUgR0eXBlEhoKCGFyY2hpdmVkGAogASgIUghhcmNoaXZlZB'
    'IUCgVjb2xvchgLIAEoCVIFY29sb3ISMAoIcmVtaW5kZXIYDCABKAsyFC5naXRoZWZ0LnYxLlJl'
    'bWluZGVyUghyZW1pbmRlchIYCgdpZ25vcmVkGA0gASgIUgdpZ25vcmVk');

@$core.Deprecated('Use reminderDescriptor instead')
const Reminder$json = {
  '1': 'Reminder',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {'1': 'year', '3': 2, '4': 1, '5': 5, '10': 'year'},
    {'1': 'month', '3': 3, '4': 1, '5': 5, '10': 'month'},
    {'1': 'day', '3': 4, '4': 1, '5': 5, '10': 'day'},
    {'1': 'hour', '3': 5, '4': 1, '5': 5, '10': 'hour'},
    {'1': 'minute', '3': 6, '4': 1, '5': 5, '10': 'minute'},
    {'1': 'has_zone', '3': 7, '4': 1, '5': 8, '10': 'hasZone'},
    {'1': 'utc_offset', '3': 8, '4': 1, '5': 5, '10': 'utcOffset'},
    {'1': 'every', '3': 9, '4': 1, '5': 5, '10': 'every'},
    {'1': 'unit', '3': 10, '4': 1, '5': 9, '10': 'unit'},
    {'1': 'weekdays', '3': 11, '4': 1, '5': 8, '10': 'weekdays'},
  ],
};

/// Descriptor for `Reminder`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reminderDescriptor = $convert.base64Decode(
    'CghSZW1pbmRlchISCgR0ZXh0GAEgASgJUgR0ZXh0EhIKBHllYXIYAiABKAVSBHllYXISFAoFbW'
    '9udGgYAyABKAVSBW1vbnRoEhAKA2RheRgEIAEoBVIDZGF5EhIKBGhvdXIYBSABKAVSBGhvdXIS'
    'FgoGbWludXRlGAYgASgFUgZtaW51dGUSGQoIaGFzX3pvbmUYByABKAhSB2hhc1pvbmUSHQoKdX'
    'RjX29mZnNldBgIIAEoBVIJdXRjT2Zmc2V0EhQKBWV2ZXJ5GAkgASgFUgVldmVyeRISCgR1bml0'
    'GAogASgJUgR1bml0EhoKCHdlZWtkYXlzGAsgASgIUgh3ZWVrZGF5cw==');

@$core.Deprecated('Use folderDescriptor instead')
const Folder$json = {
  '1': 'Folder',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'note_count', '3': 2, '4': 1, '5': 5, '10': 'noteCount'},
    {'1': 'ignored', '3': 3, '4': 1, '5': 8, '10': 'ignored'},
  ],
};

/// Descriptor for `Folder`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List folderDescriptor = $convert.base64Decode(
    'CgZGb2xkZXISEgoEcGF0aBgBIAEoCVIEcGF0aBIdCgpub3RlX2NvdW50GAIgASgFUglub3RlQ2'
    '91bnQSGAoHaWdub3JlZBgDIAEoCFIHaWdub3JlZA==');

@$core.Deprecated('Use listNotesRequestDescriptor instead')
const ListNotesRequest$json = {
  '1': 'ListNotesRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'folder', '3': 2, '4': 1, '5': 9, '10': 'folder'},
    {'1': 'recursive', '3': 3, '4': 1, '5': 8, '10': 'recursive'},
    {'1': 'query', '3': 4, '4': 1, '5': 9, '10': 'query'},
    {'1': 'tag', '3': 5, '4': 1, '5': 9, '10': 'tag'},
    {
      '1': 'sort',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.SortOrder',
      '10': 'sort'
    },
    {'1': 'reverse', '3': 7, '4': 1, '5': 8, '10': 'reverse'},
    {
      '1': 'archived',
      '3': 8,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.ArchiveFilter',
      '10': 'archived'
    },
    {'1': 'hidden', '3': 9, '4': 1, '5': 8, '10': 'hidden'},
  ],
};

/// Descriptor for `ListNotesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listNotesRequestDescriptor = $convert.base64Decode(
    'ChBMaXN0Tm90ZXNSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEhYKBm'
    'ZvbGRlchgCIAEoCVIGZm9sZGVyEhwKCXJlY3Vyc2l2ZRgDIAEoCFIJcmVjdXJzaXZlEhQKBXF1'
    'ZXJ5GAQgASgJUgVxdWVyeRIQCgN0YWcYBSABKAlSA3RhZxIpCgRzb3J0GAYgASgOMhUuZ2l0aG'
    'VmdC52MS5Tb3J0T3JkZXJSBHNvcnQSGAoHcmV2ZXJzZRgHIAEoCFIHcmV2ZXJzZRI1CghhcmNo'
    'aXZlZBgIIAEoDjIZLmdpdGhlZnQudjEuQXJjaGl2ZUZpbHRlclIIYXJjaGl2ZWQSFgoGaGlkZG'
    'VuGAkgASgIUgZoaWRkZW4=');

@$core.Deprecated('Use listNotesResponseDescriptor instead')
const ListNotesResponse$json = {
  '1': 'ListNotesResponse',
  '2': [
    {
      '1': 'notes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.NoteSummary',
      '10': 'notes'
    },
    {
      '1': 'folders',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Folder',
      '10': 'folders'
    },
    {
      '1': 'files',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.FileInfo',
      '10': 'files'
    },
    {'1': 'folder_note', '3': 4, '4': 1, '5': 9, '10': 'folderNote'},
  ],
};

/// Descriptor for `ListNotesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listNotesResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0Tm90ZXNSZXNwb25zZRItCgVub3RlcxgBIAMoCzIXLmdpdGhlZnQudjEuTm90ZVN1bW'
    '1hcnlSBW5vdGVzEiwKB2ZvbGRlcnMYAiADKAsyEi5naXRoZWZ0LnYxLkZvbGRlclIHZm9sZGVy'
    'cxIqCgVmaWxlcxgDIAMoCzIULmdpdGhlZnQudjEuRmlsZUluZm9SBWZpbGVzEh8KC2ZvbGRlcl'
    '9ub3RlGAQgASgJUgpmb2xkZXJOb3Rl');

@$core.Deprecated('Use fileInfoDescriptor instead')
const FileInfo$json = {
  '1': 'FileInfo',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'size', '3': 2, '4': 1, '5': 3, '10': 'size'},
    {'1': 'ignored', '3': 3, '4': 1, '5': 8, '10': 'ignored'},
  ],
};

/// Descriptor for `FileInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileInfoDescriptor = $convert.base64Decode(
    'CghGaWxlSW5mbxISCgRwYXRoGAEgASgJUgRwYXRoEhIKBHNpemUYAiABKANSBHNpemUSGAoHaW'
    'dub3JlZBgDIAEoCFIHaWdub3JlZA==');

@$core.Deprecated('Use noteDescriptor instead')
const Note$json = {
  '1': 'Note',
  '2': [
    {
      '1': 'summary',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.NoteSummary',
      '10': 'summary'
    },
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
    {'1': 'raw', '3': 3, '4': 1, '5': 9, '10': 'raw'},
    {'1': 'revision', '3': 4, '4': 1, '5': 9, '10': 'revision'},
    {'1': 'front_matter_tags', '3': 5, '4': 3, '5': 9, '10': 'frontMatterTags'},
    {'1': 'web_url', '3': 6, '4': 1, '5': 9, '10': 'webUrl'},
    {'1': 'conflict_copies', '3': 7, '4': 3, '5': 9, '10': 'conflictCopies'},
    {'1': 'conflict_of', '3': 8, '4': 1, '5': 9, '10': 'conflictOf'},
    {
      '1': 'editor',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.EditorSettings',
      '10': 'editor'
    },
  ],
};

/// Descriptor for `Note`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noteDescriptor = $convert.base64Decode(
    'CgROb3RlEjEKB3N1bW1hcnkYASABKAsyFy5naXRoZWZ0LnYxLk5vdGVTdW1tYXJ5UgdzdW1tYX'
    'J5EhIKBGJvZHkYAiABKAlSBGJvZHkSEAoDcmF3GAMgASgJUgNyYXcSGgoIcmV2aXNpb24YBCAB'
    'KAlSCHJldmlzaW9uEioKEWZyb250X21hdHRlcl90YWdzGAUgAygJUg9mcm9udE1hdHRlclRhZ3'
    'MSFwoHd2ViX3VybBgGIAEoCVIGd2ViVXJsEicKD2NvbmZsaWN0X2NvcGllcxgHIAMoCVIOY29u'
    'ZmxpY3RDb3BpZXMSHwoLY29uZmxpY3Rfb2YYCCABKAlSCmNvbmZsaWN0T2YSMgoGZWRpdG9yGA'
    'kgASgLMhouZ2l0aGVmdC52MS5FZGl0b3JTZXR0aW5nc1IGZWRpdG9y');

@$core.Deprecated('Use editorSettingsDescriptor instead')
const EditorSettings$json = {
  '1': 'EditorSettings',
  '2': [
    {
      '1': 'align_tables',
      '3': 1,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'alignTables',
      '17': true
    },
    {
      '1': 'format_on_save',
      '3': 2,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'formatOnSave',
      '17': true
    },
    {
      '1': 'list_marker',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'listMarker',
      '17': true
    },
    {
      '1': 'trim_trailing_whitespace',
      '3': 4,
      '4': 1,
      '5': 8,
      '9': 3,
      '10': 'trimTrailingWhitespace',
      '17': true
    },
    {
      '1': 'final_newline',
      '3': 5,
      '4': 1,
      '5': 8,
      '9': 4,
      '10': 'finalNewline',
      '17': true
    },
    {
      '1': 'indent_with_tabs',
      '3': 6,
      '4': 1,
      '5': 8,
      '9': 5,
      '10': 'indentWithTabs',
      '17': true
    },
    {
      '1': 'indent_size',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 6,
      '10': 'indentSize',
      '17': true
    },
  ],
  '8': [
    {'1': '_align_tables'},
    {'1': '_format_on_save'},
    {'1': '_list_marker'},
    {'1': '_trim_trailing_whitespace'},
    {'1': '_final_newline'},
    {'1': '_indent_with_tabs'},
    {'1': '_indent_size'},
  ],
};

/// Descriptor for `EditorSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List editorSettingsDescriptor = $convert.base64Decode(
    'Cg5FZGl0b3JTZXR0aW5ncxImCgxhbGlnbl90YWJsZXMYASABKAhIAFILYWxpZ25UYWJsZXOIAQ'
    'ESKQoOZm9ybWF0X29uX3NhdmUYAiABKAhIAVIMZm9ybWF0T25TYXZliAEBEiQKC2xpc3RfbWFy'
    'a2VyGAMgASgJSAJSCmxpc3RNYXJrZXKIAQESPQoYdHJpbV90cmFpbGluZ193aGl0ZXNwYWNlGA'
    'QgASgISANSFnRyaW1UcmFpbGluZ1doaXRlc3BhY2WIAQESKAoNZmluYWxfbmV3bGluZRgFIAEo'
    'CEgEUgxmaW5hbE5ld2xpbmWIAQESLQoQaW5kZW50X3dpdGhfdGFicxgGIAEoCEgFUg5pbmRlbn'
    'RXaXRoVGFic4gBARIkCgtpbmRlbnRfc2l6ZRgHIAEoBUgGUgppbmRlbnRTaXpliAEBQg8KDV9h'
    'bGlnbl90YWJsZXNCEQoPX2Zvcm1hdF9vbl9zYXZlQg4KDF9saXN0X21hcmtlckIbChlfdHJpbV'
    '90cmFpbGluZ193aGl0ZXNwYWNlQhAKDl9maW5hbF9uZXdsaW5lQhMKEV9pbmRlbnRfd2l0aF90'
    'YWJzQg4KDF9pbmRlbnRfc2l6ZQ==');

@$core.Deprecated('Use folderSettingsDescriptor instead')
const FolderSettings$json = {
  '1': 'FolderSettings',
  '2': [
    {
      '1': 'new_note_name',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.NewNoteName',
      '9': 0,
      '10': 'newNoteName',
      '17': true
    },
    {
      '1': 'title_from',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.TitleFrom',
      '9': 1,
      '10': 'titleFrom',
      '17': true
    },
    {
      '1': 'front_matter_disabled',
      '3': 3,
      '4': 1,
      '5': 8,
      '9': 2,
      '10': 'frontMatterDisabled',
      '17': true
    },
    {
      '1': 'created_key',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 3,
      '10': 'createdKey',
      '17': true
    },
    {
      '1': 'modified_key',
      '3': 5,
      '4': 1,
      '5': 9,
      '9': 4,
      '10': 'modifiedKey',
      '17': true
    },
    {
      '1': 'tags_key',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 5,
      '10': 'tagsKey',
      '17': true
    },
    {
      '1': 'date_format',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.DateFormat',
      '9': 6,
      '10': 'dateFormat',
      '17': true
    },
    {
      '1': 'extra_front_matter',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 7,
      '10': 'extraFrontMatter',
      '17': true
    },
    {
      '1': 'editor',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.EditorSettings',
      '10': 'editor'
    },
  ],
  '8': [
    {'1': '_new_note_name'},
    {'1': '_title_from'},
    {'1': '_front_matter_disabled'},
    {'1': '_created_key'},
    {'1': '_modified_key'},
    {'1': '_tags_key'},
    {'1': '_date_format'},
    {'1': '_extra_front_matter'},
  ],
};

/// Descriptor for `FolderSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List folderSettingsDescriptor = $convert.base64Decode(
    'Cg5Gb2xkZXJTZXR0aW5ncxJACg1uZXdfbm90ZV9uYW1lGAEgASgOMhcuZ2l0aGVmdC52MS5OZX'
    'dOb3RlTmFtZUgAUgtuZXdOb3RlTmFtZYgBARI5Cgp0aXRsZV9mcm9tGAIgASgOMhUuZ2l0aGVm'
    'dC52MS5UaXRsZUZyb21IAVIJdGl0bGVGcm9tiAEBEjcKFWZyb250X21hdHRlcl9kaXNhYmxlZB'
    'gDIAEoCEgCUhNmcm9udE1hdHRlckRpc2FibGVkiAEBEiQKC2NyZWF0ZWRfa2V5GAQgASgJSANS'
    'CmNyZWF0ZWRLZXmIAQESJgoMbW9kaWZpZWRfa2V5GAUgASgJSARSC21vZGlmaWVkS2V5iAEBEh'
    '4KCHRhZ3Nfa2V5GAYgASgJSAVSB3RhZ3NLZXmIAQESPAoLZGF0ZV9mb3JtYXQYByABKA4yFi5n'
    'aXRoZWZ0LnYxLkRhdGVGb3JtYXRIBlIKZGF0ZUZvcm1hdIgBARIxChJleHRyYV9mcm9udF9tYX'
    'R0ZXIYCCABKAlIB1IQZXh0cmFGcm9udE1hdHRlcogBARIyCgZlZGl0b3IYCSABKAsyGi5naXRo'
    'ZWZ0LnYxLkVkaXRvclNldHRpbmdzUgZlZGl0b3JCEAoOX25ld19ub3RlX25hbWVCDQoLX3RpdG'
    'xlX2Zyb21CGAoWX2Zyb250X21hdHRlcl9kaXNhYmxlZEIOCgxfY3JlYXRlZF9rZXlCDwoNX21v'
    'ZGlmaWVkX2tleUILCglfdGFnc19rZXlCDgoMX2RhdGVfZm9ybWF0QhUKE19leHRyYV9mcm9udF'
    '9tYXR0ZXI=');

@$core.Deprecated('Use getFolderSettingsRequestDescriptor instead')
const GetFolderSettingsRequest$json = {
  '1': 'GetFolderSettingsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'folder', '3': 2, '4': 1, '5': 9, '10': 'folder'},
  ],
};

/// Descriptor for `GetFolderSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFolderSettingsRequestDescriptor =
    $convert.base64Decode(
        'ChhHZXRGb2xkZXJTZXR0aW5nc1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib2'
        '9rSWQSFgoGZm9sZGVyGAIgASgJUgZmb2xkZXI=');

@$core.Deprecated('Use getFolderSettingsResponseDescriptor instead')
const GetFolderSettingsResponse$json = {
  '1': 'GetFolderSettingsResponse',
  '2': [
    {
      '1': 'own',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.FolderSettings',
      '10': 'own'
    },
    {
      '1': 'inherited',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.FolderSettings',
      '10': 'inherited'
    },
    {
      '1': 'inherited_from',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.GetFolderSettingsResponse.InheritedFromEntry',
      '10': 'inheritedFrom'
    },
  ],
  '3': [GetFolderSettingsResponse_InheritedFromEntry$json],
};

@$core.Deprecated('Use getFolderSettingsResponseDescriptor instead')
const GetFolderSettingsResponse_InheritedFromEntry$json = {
  '1': 'InheritedFromEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `GetFolderSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFolderSettingsResponseDescriptor = $convert.base64Decode(
    'ChlHZXRGb2xkZXJTZXR0aW5nc1Jlc3BvbnNlEiwKA293bhgBIAEoCzIaLmdpdGhlZnQudjEuRm'
    '9sZGVyU2V0dGluZ3NSA293bhI4Cglpbmhlcml0ZWQYAiABKAsyGi5naXRoZWZ0LnYxLkZvbGRl'
    'clNldHRpbmdzUglpbmhlcml0ZWQSXwoOaW5oZXJpdGVkX2Zyb20YAyADKAsyOC5naXRoZWZ0Ln'
    'YxLkdldEZvbGRlclNldHRpbmdzUmVzcG9uc2UuSW5oZXJpdGVkRnJvbUVudHJ5Ug1pbmhlcml0'
    'ZWRGcm9tGkAKEkluaGVyaXRlZEZyb21FbnRyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZR'
    'gCIAEoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use getSettingsFileRequestDescriptor instead')
const GetSettingsFileRequest$json = {
  '1': 'GetSettingsFileRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'folder', '3': 2, '4': 1, '5': 9, '10': 'folder'},
  ],
};

/// Descriptor for `GetSettingsFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSettingsFileRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRTZXR0aW5nc0ZpbGVSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0'
        'lkEhYKBmZvbGRlchgCIAEoCVIGZm9sZGVy');

@$core.Deprecated('Use saveSettingsFileRequestDescriptor instead')
const SaveSettingsFileRequest$json = {
  '1': 'SaveSettingsFileRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'folder', '3': 2, '4': 1, '5': 9, '10': 'folder'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `SaveSettingsFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveSettingsFileRequestDescriptor =
    $convert.base64Decode(
        'ChdTYXZlU2V0dGluZ3NGaWxlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2'
        'tJZBIWCgZmb2xkZXIYAiABKAlSBmZvbGRlchISCgR0ZXh0GAMgASgJUgR0ZXh0');

@$core.Deprecated('Use checkSettingsFileRequestDescriptor instead')
const CheckSettingsFileRequest$json = {
  '1': 'CheckSettingsFileRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'folder', '3': 2, '4': 1, '5': 9, '10': 'folder'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `CheckSettingsFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkSettingsFileRequestDescriptor =
    $convert.base64Decode(
        'ChhDaGVja1NldHRpbmdzRmlsZVJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib2'
        '9rSWQSFgoGZm9sZGVyGAIgASgJUgZmb2xkZXISEgoEdGV4dBgDIAEoCVIEdGV4dA==');

@$core.Deprecated('Use settingsFileDescriptor instead')
const SettingsFile$json = {
  '1': 'SettingsFile',
  '2': [
    {'1': 'folder', '3': 1, '4': 1, '5': 9, '10': 'folder'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '10': 'text'},
    {'1': 'exists', '3': 4, '4': 1, '5': 8, '10': 'exists'},
    {
      '1': 'problems',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.SettingsProblem',
      '10': 'problems'
    },
    {
      '1': 'keys',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.SettingsKey',
      '10': 'keys'
    },
  ],
};

/// Descriptor for `SettingsFile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List settingsFileDescriptor = $convert.base64Decode(
    'CgxTZXR0aW5nc0ZpbGUSFgoGZm9sZGVyGAEgASgJUgZmb2xkZXISEgoEcGF0aBgCIAEoCVIEcG'
    'F0aBISCgR0ZXh0GAMgASgJUgR0ZXh0EhYKBmV4aXN0cxgEIAEoCFIGZXhpc3RzEjcKCHByb2Js'
    'ZW1zGAUgAygLMhsuZ2l0aGVmdC52MS5TZXR0aW5nc1Byb2JsZW1SCHByb2JsZW1zEisKBGtleX'
    'MYBiADKAsyFy5naXRoZWZ0LnYxLlNldHRpbmdzS2V5UgRrZXlz');

@$core.Deprecated('Use settingsProblemDescriptor instead')
const SettingsProblem$json = {
  '1': 'SettingsProblem',
  '2': [
    {'1': 'line', '3': 1, '4': 1, '5': 5, '10': 'line'},
    {'1': 'key', '3': 2, '4': 1, '5': 9, '10': 'key'},
    {'1': 'message', '3': 3, '4': 1, '5': 9, '10': 'message'},
    {'1': 'fatal', '3': 4, '4': 1, '5': 8, '10': 'fatal'},
  ],
};

/// Descriptor for `SettingsProblem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List settingsProblemDescriptor = $convert.base64Decode(
    'Cg9TZXR0aW5nc1Byb2JsZW0SEgoEbGluZRgBIAEoBVIEbGluZRIQCgNrZXkYAiABKAlSA2tleR'
    'IYCgdtZXNzYWdlGAMgASgJUgdtZXNzYWdlEhQKBWZhdGFsGAQgASgIUgVmYXRhbA==');

@$core.Deprecated('Use settingsKeyDescriptor instead')
const SettingsKey$json = {
  '1': 'SettingsKey',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'section', '3': 2, '4': 1, '5': 8, '10': 'section'},
    {'1': 'help', '3': 3, '4': 1, '5': 9, '10': 'help'},
    {'1': 'values', '3': 4, '4': 3, '5': 9, '10': 'values'},
    {'1': 'default_value', '3': 5, '4': 1, '5': 9, '10': 'defaultValue'},
    {'1': 'example', '3': 6, '4': 1, '5': 9, '10': 'example'},
    {'1': 'root_only', '3': 7, '4': 1, '5': 8, '10': 'rootOnly'},
  ],
};

/// Descriptor for `SettingsKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List settingsKeyDescriptor = $convert.base64Decode(
    'CgtTZXR0aW5nc0tleRIQCgNrZXkYASABKAlSA2tleRIYCgdzZWN0aW9uGAIgASgIUgdzZWN0aW'
    '9uEhIKBGhlbHAYAyABKAlSBGhlbHASFgoGdmFsdWVzGAQgAygJUgZ2YWx1ZXMSIwoNZGVmYXVs'
    'dF92YWx1ZRgFIAEoCVIMZGVmYXVsdFZhbHVlEhgKB2V4YW1wbGUYBiABKAlSB2V4YW1wbGUSGw'
    'oJcm9vdF9vbmx5GAcgASgIUghyb290T25seQ==');

@$core.Deprecated('Use setFolderSettingsRequestDescriptor instead')
const SetFolderSettingsRequest$json = {
  '1': 'SetFolderSettingsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'folder', '3': 2, '4': 1, '5': 9, '10': 'folder'},
    {
      '1': 'settings',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.FolderSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `SetFolderSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setFolderSettingsRequestDescriptor = $convert.base64Decode(
    'ChhTZXRGb2xkZXJTZXR0aW5nc1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib2'
    '9rSWQSFgoGZm9sZGVyGAIgASgJUgZmb2xkZXISNgoIc2V0dGluZ3MYAyABKAsyGi5naXRoZWZ0'
    'LnYxLkZvbGRlclNldHRpbmdzUghzZXR0aW5ncw==');

@$core.Deprecated('Use getNoteRequestDescriptor instead')
const GetNoteRequest$json = {
  '1': 'GetNoteRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `GetNoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getNoteRequestDescriptor = $convert.base64Decode(
    'Cg5HZXROb3RlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBISCgRwYX'
    'RoGAIgASgJUgRwYXRo');

@$core.Deprecated('Use saveNoteRequestDescriptor instead')
const SaveNoteRequest$json = {
  '1': 'SaveNoteRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'folder', '3': 3, '4': 1, '5': 9, '10': 'folder'},
    {'1': 'content', '3': 4, '4': 1, '5': 9, '10': 'content'},
    {'1': 'raw', '3': 5, '4': 1, '5': 8, '10': 'raw'},
    {'1': 'base_revision', '3': 6, '4': 1, '5': 9, '10': 'baseRevision'},
    {'1': 'base_content', '3': 7, '4': 1, '5': 9, '10': 'baseContent'},
    {
      '1': 'tags',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.TagList',
      '10': 'tags'
    },
    {
      '1': 'type',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.NoteType',
      '10': 'type'
    },
  ],
};

/// Descriptor for `SaveNoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveNoteRequestDescriptor = $convert.base64Decode(
    'Cg9TYXZlTm90ZVJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEgoEcG'
    'F0aBgCIAEoCVIEcGF0aBIWCgZmb2xkZXIYAyABKAlSBmZvbGRlchIYCgdjb250ZW50GAQgASgJ'
    'Ugdjb250ZW50EhAKA3JhdxgFIAEoCFIDcmF3EiMKDWJhc2VfcmV2aXNpb24YBiABKAlSDGJhc2'
    'VSZXZpc2lvbhIhCgxiYXNlX2NvbnRlbnQYByABKAlSC2Jhc2VDb250ZW50EicKBHRhZ3MYCCAB'
    'KAsyEy5naXRoZWZ0LnYxLlRhZ0xpc3RSBHRhZ3MSKAoEdHlwZRgJIAEoDjIULmdpdGhlZnQudj'
    'EuTm90ZVR5cGVSBHR5cGU=');

@$core.Deprecated('Use updateNoteMetaRequestDescriptor instead')
const UpdateNoteMetaRequest$json = {
  '1': 'UpdateNoteMetaRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'pinned', '3': 3, '4': 1, '5': 8, '9': 0, '10': 'pinned', '17': true},
    {
      '1': 'type',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.NoteType',
      '9': 1,
      '10': 'type',
      '17': true
    },
    {
      '1': 'archived',
      '3': 5,
      '4': 1,
      '5': 8,
      '9': 2,
      '10': 'archived',
      '17': true
    },
    {'1': 'color', '3': 6, '4': 1, '5': 9, '9': 3, '10': 'color', '17': true},
    {'1': 'remind', '3': 7, '4': 1, '5': 9, '9': 4, '10': 'remind', '17': true},
  ],
  '8': [
    {'1': '_pinned'},
    {'1': '_type'},
    {'1': '_archived'},
    {'1': '_color'},
    {'1': '_remind'},
  ],
};

/// Descriptor for `UpdateNoteMetaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateNoteMetaRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVOb3RlTWV0YVJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSW'
    'QSEgoEcGF0aBgCIAEoCVIEcGF0aBIbCgZwaW5uZWQYAyABKAhIAFIGcGlubmVkiAEBEi0KBHR5'
    'cGUYBCABKA4yFC5naXRoZWZ0LnYxLk5vdGVUeXBlSAFSBHR5cGWIAQESHwoIYXJjaGl2ZWQYBS'
    'ABKAhIAlIIYXJjaGl2ZWSIAQESGQoFY29sb3IYBiABKAlIA1IFY29sb3KIAQESGwoGcmVtaW5k'
    'GAcgASgJSARSBnJlbWluZIgBAUIJCgdfcGlubmVkQgcKBV90eXBlQgsKCV9hcmNoaXZlZEIICg'
    'ZfY29sb3JCCQoHX3JlbWluZA==');

@$core.Deprecated('Use addAttachmentRequestDescriptor instead')
const AddAttachmentRequest$json = {
  '1': 'AddAttachmentRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'note_path', '3': 2, '4': 1, '5': 9, '10': 'notePath'},
    {'1': 'folder', '3': 3, '4': 1, '5': 9, '10': 'folder'},
    {'1': 'file_name', '3': 4, '4': 1, '5': 9, '10': 'fileName'},
    {'1': 'data', '3': 5, '4': 1, '5': 12, '10': 'data'},
    {'1': 'keep_name', '3': 6, '4': 1, '5': 8, '10': 'keepName'},
  ],
};

/// Descriptor for `AddAttachmentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addAttachmentRequestDescriptor = $convert.base64Decode(
    'ChRBZGRBdHRhY2htZW50UmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZB'
    'IbCglub3RlX3BhdGgYAiABKAlSCG5vdGVQYXRoEhYKBmZvbGRlchgDIAEoCVIGZm9sZGVyEhsK'
    'CWZpbGVfbmFtZRgEIAEoCVIIZmlsZU5hbWUSEgoEZGF0YRgFIAEoDFIEZGF0YRIbCglrZWVwX2'
    '5hbWUYBiABKAhSCGtlZXBOYW1l');

@$core.Deprecated('Use addAttachmentResponseDescriptor instead')
const AddAttachmentResponse$json = {
  '1': 'AddAttachmentResponse',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'markdown', '3': 2, '4': 1, '5': 9, '10': 'markdown'},
  ],
};

/// Descriptor for `AddAttachmentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addAttachmentResponseDescriptor = $convert.base64Decode(
    'ChVBZGRBdHRhY2htZW50UmVzcG9uc2USEgoEcGF0aBgBIAEoCVIEcGF0aBIaCghtYXJrZG93bh'
    'gCIAEoCVIIbWFya2Rvd24=');

@$core.Deprecated('Use getFileRequestDescriptor instead')
const GetFileRequest$json = {
  '1': 'GetFileRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'commit', '3': 3, '4': 1, '5': 9, '10': 'commit'},
    {'1': 'editor', '3': 4, '4': 1, '5': 8, '10': 'editor'},
  ],
};

/// Descriptor for `GetFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFileRequestDescriptor = $convert.base64Decode(
    'Cg5HZXRGaWxlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBISCgRwYX'
    'RoGAIgASgJUgRwYXRoEhYKBmNvbW1pdBgDIAEoCVIGY29tbWl0EhYKBmVkaXRvchgEIAEoCFIG'
    'ZWRpdG9y');

@$core.Deprecated('Use getFileResponseDescriptor instead')
const GetFileResponse$json = {
  '1': 'GetFileResponse',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'mime_type', '3': 2, '4': 1, '5': 9, '10': 'mimeType'},
    {'1': 'revision', '3': 3, '4': 1, '5': 9, '10': 'revision'},
    {
      '1': 'editor',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.EditorSettings',
      '10': 'editor'
    },
  ],
};

/// Descriptor for `GetFileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFileResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRGaWxlUmVzcG9uc2USEgoEZGF0YRgBIAEoDFIEZGF0YRIbCgltaW1lX3R5cGUYAiABKA'
    'lSCG1pbWVUeXBlEhoKCHJldmlzaW9uGAMgASgJUghyZXZpc2lvbhIyCgZlZGl0b3IYBCABKAsy'
    'Gi5naXRoZWZ0LnYxLkVkaXRvclNldHRpbmdzUgZlZGl0b3I=');

@$core.Deprecated('Use saveFileRequestDescriptor instead')
const SaveFileRequest$json = {
  '1': 'SaveFileRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '10': 'text'},
    {'1': 'base_revision', '3': 4, '4': 1, '5': 9, '10': 'baseRevision'},
    {'1': 'base_text', '3': 5, '4': 1, '5': 9, '10': 'baseText'},
  ],
};

/// Descriptor for `SaveFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveFileRequestDescriptor = $convert.base64Decode(
    'Cg9TYXZlRmlsZVJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEgoEcG'
    'F0aBgCIAEoCVIEcGF0aBISCgR0ZXh0GAMgASgJUgR0ZXh0EiMKDWJhc2VfcmV2aXNpb24YBCAB'
    'KAlSDGJhc2VSZXZpc2lvbhIbCgliYXNlX3RleHQYBSABKAlSCGJhc2VUZXh0');

@$core.Deprecated('Use saveFileResponseDescriptor instead')
const SaveFileResponse$json = {
  '1': 'SaveFileResponse',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {'1': 'revision', '3': 2, '4': 1, '5': 9, '10': 'revision'},
    {'1': 'conflict_copy', '3': 3, '4': 1, '5': 9, '10': 'conflictCopy'},
  ],
};

/// Descriptor for `SaveFileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveFileResponseDescriptor = $convert.base64Decode(
    'ChBTYXZlRmlsZVJlc3BvbnNlEhIKBHRleHQYASABKAlSBHRleHQSGgoIcmV2aXNpb24YAiABKA'
    'lSCHJldmlzaW9uEiMKDWNvbmZsaWN0X2NvcHkYAyABKAlSDGNvbmZsaWN0Q29weQ==');

@$core.Deprecated('Use resolveLinkRequestDescriptor instead')
const ResolveLinkRequest$json = {
  '1': 'ResolveLinkRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'from_path', '3': 2, '4': 1, '5': 9, '10': 'fromPath'},
    {'1': 'target', '3': 3, '4': 1, '5': 9, '10': 'target'},
  ],
};

/// Descriptor for `ResolveLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveLinkRequestDescriptor = $convert.base64Decode(
    'ChJSZXNvbHZlTGlua1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSGw'
    'oJZnJvbV9wYXRoGAIgASgJUghmcm9tUGF0aBIWCgZ0YXJnZXQYAyABKAlSBnRhcmdldA==');

@$core.Deprecated('Use resolveLinkResponseDescriptor instead')
const ResolveLinkResponse$json = {
  '1': 'ResolveLinkResponse',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'file', '3': 2, '4': 1, '5': 9, '10': 'file'},
  ],
};

/// Descriptor for `ResolveLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveLinkResponseDescriptor = $convert.base64Decode(
    'ChNSZXNvbHZlTGlua1Jlc3BvbnNlEhIKBHBhdGgYASABKAlSBHBhdGgSEgoEZmlsZRgCIAEoCV'
    'IEZmlsZQ==');

@$core.Deprecated('Use getBacklinksRequestDescriptor instead')
const GetBacklinksRequest$json = {
  '1': 'GetBacklinksRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `GetBacklinksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBacklinksRequestDescriptor = $convert.base64Decode(
    'ChNHZXRCYWNrbGlua3NSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBHBhdGgYAiABKAlSBHBhdGg=');

@$core.Deprecated('Use getBacklinksResponseDescriptor instead')
const GetBacklinksResponse$json = {
  '1': 'GetBacklinksResponse',
  '2': [
    {
      '1': 'notes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.NoteSummary',
      '10': 'notes'
    },
  ],
};

/// Descriptor for `GetBacklinksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBacklinksResponseDescriptor = $convert.base64Decode(
    'ChRHZXRCYWNrbGlua3NSZXNwb25zZRItCgVub3RlcxgBIAMoCzIXLmdpdGhlZnQudjEuTm90ZV'
    'N1bW1hcnlSBW5vdGVz');

@$core.Deprecated('Use getBrokenLinksRequestDescriptor instead')
const GetBrokenLinksRequest$json = {
  '1': 'GetBrokenLinksRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'text', '17': true},
  ],
  '8': [
    {'1': '_text'},
  ],
};

/// Descriptor for `GetBrokenLinksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBrokenLinksRequestDescriptor = $convert.base64Decode(
    'ChVHZXRCcm9rZW5MaW5rc1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSW'
    'QSEgoEcGF0aBgCIAEoCVIEcGF0aBIXCgR0ZXh0GAMgASgJSABSBHRleHSIAQFCBwoFX3RleHQ=');

@$core.Deprecated('Use brokenLinkDescriptor instead')
const BrokenLink$json = {
  '1': 'BrokenLink',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'line', '3': 2, '4': 1, '5': 5, '10': 'line'},
    {'1': 'start', '3': 3, '4': 1, '5': 5, '10': 'start'},
    {'1': 'end', '3': 4, '4': 1, '5': 5, '10': 'end'},
    {'1': 'target', '3': 5, '4': 1, '5': 9, '10': 'target'},
    {'1': 'reason', '3': 6, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'line_text', '3': 7, '4': 1, '5': 9, '10': 'lineText'},
  ],
};

/// Descriptor for `BrokenLink`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List brokenLinkDescriptor = $convert.base64Decode(
    'CgpCcm9rZW5MaW5rEhIKBHBhdGgYASABKAlSBHBhdGgSEgoEbGluZRgCIAEoBVIEbGluZRIUCg'
    'VzdGFydBgDIAEoBVIFc3RhcnQSEAoDZW5kGAQgASgFUgNlbmQSFgoGdGFyZ2V0GAUgASgJUgZ0'
    'YXJnZXQSFgoGcmVhc29uGAYgASgJUgZyZWFzb24SGwoJbGluZV90ZXh0GAcgASgJUghsaW5lVG'
    'V4dA==');

@$core.Deprecated('Use getBrokenLinksResponseDescriptor instead')
const GetBrokenLinksResponse$json = {
  '1': 'GetBrokenLinksResponse',
  '2': [
    {
      '1': 'links',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.BrokenLink',
      '10': 'links'
    },
  ],
};

/// Descriptor for `GetBrokenLinksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBrokenLinksResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRCcm9rZW5MaW5rc1Jlc3BvbnNlEiwKBWxpbmtzGAEgAygLMhYuZ2l0aGVmdC52MS5Ccm'
        '9rZW5MaW5rUgVsaW5rcw==');

@$core.Deprecated('Use getMarkdownProblemsRequestDescriptor instead')
const GetMarkdownProblemsRequest$json = {
  '1': 'GetMarkdownProblemsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'text', '17': true},
  ],
  '8': [
    {'1': '_text'},
  ],
};

/// Descriptor for `GetMarkdownProblemsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMarkdownProblemsRequestDescriptor =
    $convert.base64Decode(
        'ChpHZXRNYXJrZG93blByb2JsZW1zUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZW'
        'Jvb2tJZBISCgRwYXRoGAIgASgJUgRwYXRoEhcKBHRleHQYAyABKAlIAFIEdGV4dIgBAUIHCgVf'
        'dGV4dA==');

@$core.Deprecated('Use markdownProblemDescriptor instead')
const MarkdownProblem$json = {
  '1': 'MarkdownProblem',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'line', '3': 2, '4': 1, '5': 5, '10': 'line'},
    {'1': 'start', '3': 3, '4': 1, '5': 5, '10': 'start'},
    {'1': 'end', '3': 4, '4': 1, '5': 5, '10': 'end'},
    {'1': 'rule', '3': 5, '4': 1, '5': 9, '10': 'rule'},
    {'1': 'alias', '3': 6, '4': 1, '5': 9, '10': 'alias'},
    {'1': 'message', '3': 7, '4': 1, '5': 9, '10': 'message'},
    {'1': 'line_text', '3': 8, '4': 1, '5': 9, '10': 'lineText'},
    {
      '1': 'fix',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.MarkdownFix',
      '9': 0,
      '10': 'fix',
      '17': true
    },
  ],
  '8': [
    {'1': '_fix'},
  ],
};

/// Descriptor for `MarkdownProblem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markdownProblemDescriptor = $convert.base64Decode(
    'Cg9NYXJrZG93blByb2JsZW0SEgoEcGF0aBgBIAEoCVIEcGF0aBISCgRsaW5lGAIgASgFUgRsaW'
    '5lEhQKBXN0YXJ0GAMgASgFUgVzdGFydBIQCgNlbmQYBCABKAVSA2VuZBISCgRydWxlGAUgASgJ'
    'UgRydWxlEhQKBWFsaWFzGAYgASgJUgVhbGlhcxIYCgdtZXNzYWdlGAcgASgJUgdtZXNzYWdlEh'
    'sKCWxpbmVfdGV4dBgIIAEoCVIIbGluZVRleHQSLgoDZml4GAkgASgLMhcuZ2l0aGVmdC52MS5N'
    'YXJrZG93bkZpeEgAUgNmaXiIAQFCBgoEX2ZpeA==');

@$core.Deprecated('Use markdownFixDescriptor instead')
const MarkdownFix$json = {
  '1': 'MarkdownFix',
  '2': [
    {'1': 'start', '3': 1, '4': 1, '5': 5, '10': 'start'},
    {'1': 'end', '3': 2, '4': 1, '5': 5, '10': 'end'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '10': 'text'},
    {'1': 'title', '3': 4, '4': 1, '5': 9, '10': 'title'},
  ],
};

/// Descriptor for `MarkdownFix`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markdownFixDescriptor = $convert.base64Decode(
    'CgtNYXJrZG93bkZpeBIUCgVzdGFydBgBIAEoBVIFc3RhcnQSEAoDZW5kGAIgASgFUgNlbmQSEg'
    'oEdGV4dBgDIAEoCVIEdGV4dBIUCgV0aXRsZRgEIAEoCVIFdGl0bGU=');

@$core.Deprecated('Use getMarkdownProblemsResponseDescriptor instead')
const GetMarkdownProblemsResponse$json = {
  '1': 'GetMarkdownProblemsResponse',
  '2': [
    {
      '1': 'problems',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.MarkdownProblem',
      '10': 'problems'
    },
    {'1': 'config', '3': 2, '4': 1, '5': 9, '10': 'config'},
    {'1': 'config_error', '3': 3, '4': 1, '5': 9, '10': 'configError'},
  ],
};

/// Descriptor for `GetMarkdownProblemsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMarkdownProblemsResponseDescriptor =
    $convert.base64Decode(
        'ChtHZXRNYXJrZG93blByb2JsZW1zUmVzcG9uc2USNwoIcHJvYmxlbXMYASADKAsyGy5naXRoZW'
        'Z0LnYxLk1hcmtkb3duUHJvYmxlbVIIcHJvYmxlbXMSFgoGY29uZmlnGAIgASgJUgZjb25maWcS'
        'IQoMY29uZmlnX2Vycm9yGAMgASgJUgtjb25maWdFcnJvcg==');

@$core.Deprecated('Use listLinkTargetsRequestDescriptor instead')
const ListLinkTargetsRequest$json = {
  '1': 'ListLinkTargetsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `ListLinkTargetsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listLinkTargetsRequestDescriptor =
    $convert.base64Decode(
        'ChZMaXN0TGlua1RhcmdldHNSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0'
        'lk');

@$core.Deprecated('Use linkTargetDescriptor instead')
const LinkTarget$json = {
  '1': 'LinkTarget',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'note', '3': 3, '4': 1, '5': 8, '10': 'note'},
  ],
};

/// Descriptor for `LinkTarget`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkTargetDescriptor = $convert.base64Decode(
    'CgpMaW5rVGFyZ2V0EhIKBHBhdGgYASABKAlSBHBhdGgSFAoFdGl0bGUYAiABKAlSBXRpdGxlEh'
    'IKBG5vdGUYAyABKAhSBG5vdGU=');

@$core.Deprecated('Use listLinkTargetsResponseDescriptor instead')
const ListLinkTargetsResponse$json = {
  '1': 'ListLinkTargetsResponse',
  '2': [
    {
      '1': 'targets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.LinkTarget',
      '10': 'targets'
    },
  ],
};

/// Descriptor for `ListLinkTargetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listLinkTargetsResponseDescriptor =
    $convert.base64Decode(
        'ChdMaXN0TGlua1RhcmdldHNSZXNwb25zZRIwCgd0YXJnZXRzGAEgAygLMhYuZ2l0aGVmdC52MS'
        '5MaW5rVGFyZ2V0Ugd0YXJnZXRz');

@$core.Deprecated('Use checkSpellingRequestDescriptor instead')
const CheckSpellingRequest$json = {
  '1': 'CheckSpellingRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'text', '3': 3, '4': 1, '5': 9, '10': 'text'},
    {'1': 'languages', '3': 4, '4': 3, '5': 9, '10': 'languages'},
  ],
};

/// Descriptor for `CheckSpellingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkSpellingRequestDescriptor = $convert.base64Decode(
    'ChRDaGVja1NwZWxsaW5nUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZB'
    'ISCgRwYXRoGAIgASgJUgRwYXRoEhIKBHRleHQYAyABKAlSBHRleHQSHAoJbGFuZ3VhZ2VzGAQg'
    'AygJUglsYW5ndWFnZXM=');

@$core.Deprecated('Use misspellingDescriptor instead')
const Misspelling$json = {
  '1': 'Misspelling',
  '2': [
    {'1': 'start', '3': 1, '4': 1, '5': 5, '10': 'start'},
    {'1': 'end', '3': 2, '4': 1, '5': 5, '10': 'end'},
    {'1': 'word', '3': 3, '4': 1, '5': 9, '10': 'word'},
  ],
};

/// Descriptor for `Misspelling`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List misspellingDescriptor = $convert.base64Decode(
    'CgtNaXNzcGVsbGluZxIUCgVzdGFydBgBIAEoBVIFc3RhcnQSEAoDZW5kGAIgASgFUgNlbmQSEg'
    'oEd29yZBgDIAEoCVIEd29yZA==');

@$core.Deprecated('Use checkSpellingResponseDescriptor instead')
const CheckSpellingResponse$json = {
  '1': 'CheckSpellingResponse',
  '2': [
    {
      '1': 'words',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Misspelling',
      '10': 'words'
    },
    {'1': 'languages', '3': 2, '4': 3, '5': 9, '10': 'languages'},
    {'1': 'missing', '3': 3, '4': 3, '5': 9, '10': 'missing'},
    {'1': 'off', '3': 4, '4': 1, '5': 8, '10': 'off'},
  ],
};

/// Descriptor for `CheckSpellingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkSpellingResponseDescriptor = $convert.base64Decode(
    'ChVDaGVja1NwZWxsaW5nUmVzcG9uc2USLQoFd29yZHMYASADKAsyFy5naXRoZWZ0LnYxLk1pc3'
    'NwZWxsaW5nUgV3b3JkcxIcCglsYW5ndWFnZXMYAiADKAlSCWxhbmd1YWdlcxIYCgdtaXNzaW5n'
    'GAMgAygJUgdtaXNzaW5nEhAKA29mZhgEIAEoCFIDb2Zm');

@$core.Deprecated('Use suggestSpellingRequestDescriptor instead')
const SuggestSpellingRequest$json = {
  '1': 'SuggestSpellingRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'word', '3': 3, '4': 1, '5': 9, '10': 'word'},
    {'1': 'languages', '3': 4, '4': 3, '5': 9, '10': 'languages'},
    {'1': 'text', '3': 5, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `SuggestSpellingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List suggestSpellingRequestDescriptor = $convert.base64Decode(
    'ChZTdWdnZXN0U3BlbGxpbmdSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0'
    'lkEhIKBHBhdGgYAiABKAlSBHBhdGgSEgoEd29yZBgDIAEoCVIEd29yZBIcCglsYW5ndWFnZXMY'
    'BCADKAlSCWxhbmd1YWdlcxISCgR0ZXh0GAUgASgJUgR0ZXh0');

@$core.Deprecated('Use suggestSpellingResponseDescriptor instead')
const SuggestSpellingResponse$json = {
  '1': 'SuggestSpellingResponse',
  '2': [
    {'1': 'suggestions', '3': 1, '4': 3, '5': 9, '10': 'suggestions'},
  ],
};

/// Descriptor for `SuggestSpellingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List suggestSpellingResponseDescriptor =
    $convert.base64Decode(
        'ChdTdWdnZXN0U3BlbGxpbmdSZXNwb25zZRIgCgtzdWdnZXN0aW9ucxgBIAMoCVILc3VnZ2VzdG'
        'lvbnM=');

@$core.Deprecated('Use addWordRequestDescriptor instead')
const AddWordRequest$json = {
  '1': 'AddWordRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'word', '3': 2, '4': 1, '5': 9, '10': 'word'},
    {'1': 'remove', '3': 3, '4': 1, '5': 8, '10': 'remove'},
  ],
};

/// Descriptor for `AddWordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addWordRequestDescriptor = $convert.base64Decode(
    'Cg5BZGRXb3JkUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBISCgR3b3'
    'JkGAIgASgJUgR3b3JkEhYKBnJlbW92ZRgDIAEoCFIGcmVtb3Zl');

@$core.Deprecated('Use addWordResponseDescriptor instead')
const AddWordResponse$json = {
  '1': 'AddWordResponse',
  '2': [
    {'1': 'words', '3': 1, '4': 3, '5': 9, '10': 'words'},
  ],
};

/// Descriptor for `AddWordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addWordResponseDescriptor = $convert
    .base64Decode('Cg9BZGRXb3JkUmVzcG9uc2USFAoFd29yZHMYASADKAlSBXdvcmRz');

@$core.Deprecated('Use listDictionariesRequestDescriptor instead')
const ListDictionariesRequest$json = {
  '1': 'ListDictionariesRequest',
};

/// Descriptor for `ListDictionariesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDictionariesRequestDescriptor =
    $convert.base64Decode('ChdMaXN0RGljdGlvbmFyaWVzUmVxdWVzdA==');

@$core.Deprecated('Use dictionaryDescriptor instead')
const Dictionary$json = {
  '1': 'Dictionary',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'installed', '3': 3, '4': 1, '5': 8, '10': 'installed'},
    {'1': 'bundled', '3': 4, '4': 1, '5': 8, '10': 'bundled'},
    {'1': 'size', '3': 5, '4': 1, '5': 3, '10': 'size'},
  ],
};

/// Descriptor for `Dictionary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dictionaryDescriptor = $convert.base64Decode(
    'CgpEaWN0aW9uYXJ5EhIKBGNvZGUYASABKAlSBGNvZGUSEgoEbmFtZRgCIAEoCVIEbmFtZRIcCg'
    'lpbnN0YWxsZWQYAyABKAhSCWluc3RhbGxlZBIYCgdidW5kbGVkGAQgASgIUgdidW5kbGVkEhIK'
    'BHNpemUYBSABKANSBHNpemU=');

@$core.Deprecated('Use listDictionariesResponseDescriptor instead')
const ListDictionariesResponse$json = {
  '1': 'ListDictionariesResponse',
  '2': [
    {
      '1': 'dictionaries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Dictionary',
      '10': 'dictionaries'
    },
  ],
};

/// Descriptor for `ListDictionariesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDictionariesResponseDescriptor =
    $convert.base64Decode(
        'ChhMaXN0RGljdGlvbmFyaWVzUmVzcG9uc2USOgoMZGljdGlvbmFyaWVzGAEgAygLMhYuZ2l0aG'
        'VmdC52MS5EaWN0aW9uYXJ5UgxkaWN0aW9uYXJpZXM=');

@$core.Deprecated('Use installDictionaryRequestDescriptor instead')
const InstallDictionaryRequest$json = {
  '1': 'InstallDictionaryRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `InstallDictionaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List installDictionaryRequestDescriptor =
    $convert.base64Decode(
        'ChhJbnN0YWxsRGljdGlvbmFyeVJlcXVlc3QSEgoEY29kZRgBIAEoCVIEY29kZQ==');

@$core.Deprecated('Use removeDictionaryRequestDescriptor instead')
const RemoveDictionaryRequest$json = {
  '1': 'RemoveDictionaryRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `RemoveDictionaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeDictionaryRequestDescriptor =
    $convert.base64Decode(
        'ChdSZW1vdmVEaWN0aW9uYXJ5UmVxdWVzdBISCgRjb2RlGAEgASgJUgRjb2Rl');

@$core.Deprecated('Use removeDictionaryResponseDescriptor instead')
const RemoveDictionaryResponse$json = {
  '1': 'RemoveDictionaryResponse',
};

/// Descriptor for `RemoveDictionaryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeDictionaryResponseDescriptor =
    $convert.base64Decode('ChhSZW1vdmVEaWN0aW9uYXJ5UmVzcG9uc2U=');

@$core.Deprecated('Use getLinkGraphRequestDescriptor instead')
const GetLinkGraphRequest$json = {
  '1': 'GetLinkGraphRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `GetLinkGraphRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getLinkGraphRequestDescriptor = $convert.base64Decode(
    'ChNHZXRMaW5rR3JhcGhSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lk');

@$core.Deprecated('Use linkGraphDescriptor instead')
const LinkGraph$json = {
  '1': 'LinkGraph',
  '2': [
    {
      '1': 'notes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.NoteSummary',
      '10': 'notes'
    },
    {
      '1': 'links',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.GraphLink',
      '10': 'links'
    },
  ],
};

/// Descriptor for `LinkGraph`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkGraphDescriptor = $convert.base64Decode(
    'CglMaW5rR3JhcGgSLQoFbm90ZXMYASADKAsyFy5naXRoZWZ0LnYxLk5vdGVTdW1tYXJ5UgVub3'
    'RlcxIrCgVsaW5rcxgCIAMoCzIVLmdpdGhlZnQudjEuR3JhcGhMaW5rUgVsaW5rcw==');

@$core.Deprecated('Use graphLinkDescriptor instead')
const GraphLink$json = {
  '1': 'GraphLink',
  '2': [
    {'1': 'from', '3': 1, '4': 1, '5': 5, '10': 'from'},
    {'1': 'to', '3': 2, '4': 1, '5': 5, '10': 'to'},
  ],
};

/// Descriptor for `GraphLink`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List graphLinkDescriptor = $convert.base64Decode(
    'CglHcmFwaExpbmsSEgoEZnJvbRgBIAEoBVIEZnJvbRIOCgJ0bxgCIAEoBVICdG8=');

@$core.Deprecated('Use hostAccountDescriptor instead')
const HostAccount$json = {
  '1': 'HostAccount',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.HostKind',
      '10': 'kind'
    },
    {'1': 'base_url', '3': 2, '4': 1, '5': 9, '10': 'baseUrl'},
    {'1': 'token', '3': 3, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `HostAccount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostAccountDescriptor = $convert.base64Decode(
    'CgtIb3N0QWNjb3VudBIoCgRraW5kGAEgASgOMhQuZ2l0aGVmdC52MS5Ib3N0S2luZFIEa2luZB'
    'IZCghiYXNlX3VybBgCIAEoCVIHYmFzZVVybBIUCgV0b2tlbhgDIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use hostRepoDescriptor instead')
const HostRepo$json = {
  '1': 'HostRepo',
  '2': [
    {'1': 'full_name', '3': 1, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'ssh_url', '3': 2, '4': 1, '5': 9, '10': 'sshUrl'},
    {'1': 'https_url', '3': 3, '4': 1, '5': 9, '10': 'httpsUrl'},
    {'1': 'private', '3': 4, '4': 1, '5': 8, '10': 'private'},
    {'1': 'description', '3': 5, '4': 1, '5': 9, '10': 'description'},
    {'1': 'updated', '3': 6, '4': 1, '5': 3, '10': 'updated'},
  ],
};

/// Descriptor for `HostRepo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostRepoDescriptor = $convert.base64Decode(
    'CghIb3N0UmVwbxIbCglmdWxsX25hbWUYASABKAlSCGZ1bGxOYW1lEhcKB3NzaF91cmwYAiABKA'
    'lSBnNzaFVybBIbCglodHRwc191cmwYAyABKAlSCGh0dHBzVXJsEhgKB3ByaXZhdGUYBCABKAhS'
    'B3ByaXZhdGUSIAoLZGVzY3JpcHRpb24YBSABKAlSC2Rlc2NyaXB0aW9uEhgKB3VwZGF0ZWQYBi'
    'ABKANSB3VwZGF0ZWQ=');

@$core.Deprecated('Use hostInfoRequestDescriptor instead')
const HostInfoRequest$json = {
  '1': 'HostInfoRequest',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.HostKind',
      '10': 'kind'
    },
    {'1': 'base_url', '3': 2, '4': 1, '5': 9, '10': 'baseUrl'},
  ],
};

/// Descriptor for `HostInfoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostInfoRequestDescriptor = $convert.base64Decode(
    'Cg9Ib3N0SW5mb1JlcXVlc3QSKAoEa2luZBgBIAEoDjIULmdpdGhlZnQudjEuSG9zdEtpbmRSBG'
    'tpbmQSGQoIYmFzZV91cmwYAiABKAlSB2Jhc2VVcmw=');

@$core.Deprecated('Use hostInfoResponseDescriptor instead')
const HostInfoResponse$json = {
  '1': 'HostInfoResponse',
  '2': [
    {'1': 'device_login', '3': 1, '4': 1, '5': 8, '10': 'deviceLogin'},
    {'1': 'token_url', '3': 2, '4': 1, '5': 9, '10': 'tokenUrl'},
    {'1': 'token_hint', '3': 3, '4': 1, '5': 9, '10': 'tokenHint'},
  ],
};

/// Descriptor for `HostInfoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostInfoResponseDescriptor = $convert.base64Decode(
    'ChBIb3N0SW5mb1Jlc3BvbnNlEiEKDGRldmljZV9sb2dpbhgBIAEoCFILZGV2aWNlTG9naW4SGw'
    'oJdG9rZW5fdXJsGAIgASgJUgh0b2tlblVybBIdCgp0b2tlbl9oaW50GAMgASgJUgl0b2tlbkhp'
    'bnQ=');

@$core.Deprecated('Use hostLoginStartRequestDescriptor instead')
const HostLoginStartRequest$json = {
  '1': 'HostLoginStartRequest',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.HostKind',
      '10': 'kind'
    },
    {'1': 'base_url', '3': 2, '4': 1, '5': 9, '10': 'baseUrl'},
  ],
};

/// Descriptor for `HostLoginStartRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostLoginStartRequestDescriptor = $convert.base64Decode(
    'ChVIb3N0TG9naW5TdGFydFJlcXVlc3QSKAoEa2luZBgBIAEoDjIULmdpdGhlZnQudjEuSG9zdE'
    'tpbmRSBGtpbmQSGQoIYmFzZV91cmwYAiABKAlSB2Jhc2VVcmw=');

@$core.Deprecated('Use hostLoginStartResponseDescriptor instead')
const HostLoginStartResponse$json = {
  '1': 'HostLoginStartResponse',
  '2': [
    {'1': 'device_code', '3': 1, '4': 1, '5': 9, '10': 'deviceCode'},
    {'1': 'user_code', '3': 2, '4': 1, '5': 9, '10': 'userCode'},
    {'1': 'verification_url', '3': 3, '4': 1, '5': 9, '10': 'verificationUrl'},
    {'1': 'interval', '3': 4, '4': 1, '5': 5, '10': 'interval'},
    {'1': 'expires_in', '3': 5, '4': 1, '5': 5, '10': 'expiresIn'},
  ],
};

/// Descriptor for `HostLoginStartResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostLoginStartResponseDescriptor = $convert.base64Decode(
    'ChZIb3N0TG9naW5TdGFydFJlc3BvbnNlEh8KC2RldmljZV9jb2RlGAEgASgJUgpkZXZpY2VDb2'
    'RlEhsKCXVzZXJfY29kZRgCIAEoCVIIdXNlckNvZGUSKQoQdmVyaWZpY2F0aW9uX3VybBgDIAEo'
    'CVIPdmVyaWZpY2F0aW9uVXJsEhoKCGludGVydmFsGAQgASgFUghpbnRlcnZhbBIdCgpleHBpcm'
    'VzX2luGAUgASgFUglleHBpcmVzSW4=');

@$core.Deprecated('Use hostLoginPollRequestDescriptor instead')
const HostLoginPollRequest$json = {
  '1': 'HostLoginPollRequest',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.HostKind',
      '10': 'kind'
    },
    {'1': 'base_url', '3': 2, '4': 1, '5': 9, '10': 'baseUrl'},
    {'1': 'device_code', '3': 3, '4': 1, '5': 9, '10': 'deviceCode'},
  ],
};

/// Descriptor for `HostLoginPollRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostLoginPollRequestDescriptor = $convert.base64Decode(
    'ChRIb3N0TG9naW5Qb2xsUmVxdWVzdBIoCgRraW5kGAEgASgOMhQuZ2l0aGVmdC52MS5Ib3N0S2'
    'luZFIEa2luZBIZCghiYXNlX3VybBgCIAEoCVIHYmFzZVVybBIfCgtkZXZpY2VfY29kZRgDIAEo'
    'CVIKZGV2aWNlQ29kZQ==');

@$core.Deprecated('Use hostLoginPollResponseDescriptor instead')
const HostLoginPollResponse$json = {
  '1': 'HostLoginPollResponse',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {'1': 'pending', '3': 2, '4': 1, '5': 8, '10': 'pending'},
    {'1': 'interval', '3': 3, '4': 1, '5': 5, '10': 'interval'},
  ],
};

/// Descriptor for `HostLoginPollResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostLoginPollResponseDescriptor = $convert.base64Decode(
    'ChVIb3N0TG9naW5Qb2xsUmVzcG9uc2USFAoFdG9rZW4YASABKAlSBXRva2VuEhgKB3BlbmRpbm'
    'cYAiABKAhSB3BlbmRpbmcSGgoIaW50ZXJ2YWwYAyABKAVSCGludGVydmFs');

@$core.Deprecated('Use hostListReposRequestDescriptor instead')
const HostListReposRequest$json = {
  '1': 'HostListReposRequest',
  '2': [
    {
      '1': 'account',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.HostAccount',
      '10': 'account'
    },
  ],
};

/// Descriptor for `HostListReposRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostListReposRequestDescriptor = $convert.base64Decode(
    'ChRIb3N0TGlzdFJlcG9zUmVxdWVzdBIxCgdhY2NvdW50GAEgASgLMhcuZ2l0aGVmdC52MS5Ib3'
    'N0QWNjb3VudFIHYWNjb3VudA==');

@$core.Deprecated('Use hostListReposResponseDescriptor instead')
const HostListReposResponse$json = {
  '1': 'HostListReposResponse',
  '2': [
    {
      '1': 'repos',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.HostRepo',
      '10': 'repos'
    },
    {'1': 'user', '3': 2, '4': 1, '5': 9, '10': 'user'},
  ],
};

/// Descriptor for `HostListReposResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostListReposResponseDescriptor = $convert.base64Decode(
    'ChVIb3N0TGlzdFJlcG9zUmVzcG9uc2USKgoFcmVwb3MYASADKAsyFC5naXRoZWZ0LnYxLkhvc3'
    'RSZXBvUgVyZXBvcxISCgR1c2VyGAIgASgJUgR1c2Vy');

@$core.Deprecated('Use hostCreateRepoRequestDescriptor instead')
const HostCreateRepoRequest$json = {
  '1': 'HostCreateRepoRequest',
  '2': [
    {
      '1': 'account',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.HostAccount',
      '10': 'account'
    },
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'private', '3': 3, '4': 1, '5': 8, '10': 'private'},
  ],
};

/// Descriptor for `HostCreateRepoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostCreateRepoRequestDescriptor = $convert.base64Decode(
    'ChVIb3N0Q3JlYXRlUmVwb1JlcXVlc3QSMQoHYWNjb3VudBgBIAEoCzIXLmdpdGhlZnQudjEuSG'
    '9zdEFjY291bnRSB2FjY291bnQSEgoEbmFtZRgCIAEoCVIEbmFtZRIYCgdwcml2YXRlGAMgASgI'
    'Ugdwcml2YXRl');

@$core.Deprecated('Use hostAddDeployKeyRequestDescriptor instead')
const HostAddDeployKeyRequest$json = {
  '1': 'HostAddDeployKeyRequest',
  '2': [
    {
      '1': 'account',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.HostAccount',
      '10': 'account'
    },
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'public_key', '3': 4, '4': 1, '5': 9, '10': 'publicKey'},
  ],
};

/// Descriptor for `HostAddDeployKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostAddDeployKeyRequestDescriptor = $convert.base64Decode(
    'ChdIb3N0QWRkRGVwbG95S2V5UmVxdWVzdBIxCgdhY2NvdW50GAEgASgLMhcuZ2l0aGVmdC52MS'
    '5Ib3N0QWNjb3VudFIHYWNjb3VudBIbCglmdWxsX25hbWUYAiABKAlSCGZ1bGxOYW1lEhQKBXRp'
    'dGxlGAMgASgJUgV0aXRsZRIdCgpwdWJsaWNfa2V5GAQgASgJUglwdWJsaWNLZXk=');

@$core.Deprecated('Use hostAddDeployKeyResponseDescriptor instead')
const HostAddDeployKeyResponse$json = {
  '1': 'HostAddDeployKeyResponse',
};

/// Descriptor for `HostAddDeployKeyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hostAddDeployKeyResponseDescriptor =
    $convert.base64Decode('ChhIb3N0QWRkRGVwbG95S2V5UmVzcG9uc2U=');

@$core.Deprecated('Use tagListDescriptor instead')
const TagList$json = {
  '1': 'TagList',
  '2': [
    {'1': 'tags', '3': 1, '4': 3, '5': 9, '10': 'tags'},
  ],
};

/// Descriptor for `TagList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tagListDescriptor =
    $convert.base64Decode('CgdUYWdMaXN0EhIKBHRhZ3MYASADKAlSBHRhZ3M=');

@$core.Deprecated('Use saveNoteResponseDescriptor instead')
const SaveNoteResponse$json = {
  '1': 'SaveNoteResponse',
  '2': [
    {
      '1': 'note',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Note',
      '10': 'note'
    },
    {'1': 'conflict_copy', '3': 2, '4': 1, '5': 9, '10': 'conflictCopy'},
  ],
};

/// Descriptor for `SaveNoteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveNoteResponseDescriptor = $convert.base64Decode(
    'ChBTYXZlTm90ZVJlc3BvbnNlEiQKBG5vdGUYASABKAsyEC5naXRoZWZ0LnYxLk5vdGVSBG5vdG'
    'USIwoNY29uZmxpY3RfY29weRgCIAEoCVIMY29uZmxpY3RDb3B5');

@$core.Deprecated('Use renameNoteRequestDescriptor instead')
const RenameNoteRequest$json = {
  '1': 'RenameNoteRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'new_path', '3': 3, '4': 1, '5': 9, '10': 'newPath'},
  ],
};

/// Descriptor for `RenameNoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameNoteRequestDescriptor = $convert.base64Decode(
    'ChFSZW5hbWVOb3RlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBISCg'
    'RwYXRoGAIgASgJUgRwYXRoEhkKCG5ld19wYXRoGAMgASgJUgduZXdQYXRo');

@$core.Deprecated('Use renameNoteResponseDescriptor instead')
const RenameNoteResponse$json = {
  '1': 'RenameNoteResponse',
  '2': [
    {
      '1': 'note',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Note',
      '10': 'note'
    },
    {'1': 'relinked', '3': 2, '4': 3, '5': 9, '10': 'relinked'},
  ],
};

/// Descriptor for `RenameNoteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameNoteResponseDescriptor = $convert.base64Decode(
    'ChJSZW5hbWVOb3RlUmVzcG9uc2USJAoEbm90ZRgBIAEoCzIQLmdpdGhlZnQudjEuTm90ZVIEbm'
    '90ZRIaCghyZWxpbmtlZBgCIAMoCVIIcmVsaW5rZWQ=');

@$core.Deprecated('Use deleteNoteRequestDescriptor instead')
const DeleteNoteRequest$json = {
  '1': 'DeleteNoteRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'paths', '3': 3, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `DeleteNoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteNoteRequestDescriptor = $convert.base64Decode(
    'ChFEZWxldGVOb3RlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBISCg'
    'RwYXRoGAIgASgJUgRwYXRoEhQKBXBhdGhzGAMgAygJUgVwYXRocw==');

@$core.Deprecated('Use deleteNoteResponseDescriptor instead')
const DeleteNoteResponse$json = {
  '1': 'DeleteNoteResponse',
  '2': [
    {'1': 'trash_paths', '3': 2, '4': 3, '5': 9, '10': 'trashPaths'},
  ],
  '9': [
    {'1': 1, '2': 2},
  ],
};

/// Descriptor for `DeleteNoteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteNoteResponseDescriptor = $convert.base64Decode(
    'ChJEZWxldGVOb3RlUmVzcG9uc2USHwoLdHJhc2hfcGF0aHMYAiADKAlSCnRyYXNoUGF0aHNKBA'
    'gBEAI=');

@$core.Deprecated('Use moveNotesRequestDescriptor instead')
const MoveNotesRequest$json = {
  '1': 'MoveNotesRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'folder', '3': 3, '4': 1, '5': 9, '10': 'folder'},
  ],
};

/// Descriptor for `MoveNotesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moveNotesRequestDescriptor = $convert.base64Decode(
    'ChBNb3ZlTm90ZXNSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEhQKBX'
    'BhdGhzGAIgAygJUgVwYXRocxIWCgZmb2xkZXIYAyABKAlSBmZvbGRlcg==');

@$core.Deprecated('Use moveNotesResponseDescriptor instead')
const MoveNotesResponse$json = {
  '1': 'MoveNotesResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'relinked', '3': 2, '4': 3, '5': 9, '10': 'relinked'},
  ],
};

/// Descriptor for `MoveNotesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moveNotesResponseDescriptor = $convert.base64Decode(
    'ChFNb3ZlTm90ZXNSZXNwb25zZRIUCgVwYXRocxgBIAMoCVIFcGF0aHMSGgoIcmVsaW5rZWQYAi'
    'ADKAlSCHJlbGlua2Vk');

@$core.Deprecated('Use renameFolderRequestDescriptor instead')
const RenameFolderRequest$json = {
  '1': 'RenameFolderRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'new_path', '3': 3, '4': 1, '5': 9, '10': 'newPath'},
  ],
};

/// Descriptor for `RenameFolderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameFolderRequestDescriptor = $convert.base64Decode(
    'ChNSZW5hbWVGb2xkZXJSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBHBhdGgYAiABKAlSBHBhdGgSGQoIbmV3X3BhdGgYAyABKAlSB25ld1BhdGg=');

@$core.Deprecated('Use renameFolderResponseDescriptor instead')
const RenameFolderResponse$json = {
  '1': 'RenameFolderResponse',
  '2': [
    {'1': 'relinked', '3': 1, '4': 3, '5': 9, '10': 'relinked'},
  ],
};

/// Descriptor for `RenameFolderResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameFolderResponseDescriptor =
    $convert.base64Decode(
        'ChRSZW5hbWVGb2xkZXJSZXNwb25zZRIaCghyZWxpbmtlZBgBIAMoCVIIcmVsaW5rZWQ=');

@$core.Deprecated('Use deleteFolderRequestDescriptor instead')
const DeleteFolderRequest$json = {
  '1': 'DeleteFolderRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `DeleteFolderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteFolderRequestDescriptor = $convert.base64Decode(
    'ChNEZWxldGVGb2xkZXJSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBHBhdGgYAiABKAlSBHBhdGg=');

@$core.Deprecated('Use deleteFolderResponseDescriptor instead')
const DeleteFolderResponse$json = {
  '1': 'DeleteFolderResponse',
  '2': [
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'trash_paths', '3': 3, '4': 3, '5': 9, '10': 'trashPaths'},
  ],
  '9': [
    {'1': 1, '2': 2},
  ],
};

/// Descriptor for `DeleteFolderResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteFolderResponseDescriptor = $convert.base64Decode(
    'ChREZWxldGVGb2xkZXJSZXNwb25zZRIUCgVwYXRocxgCIAMoCVIFcGF0aHMSHwoLdHJhc2hfcG'
    'F0aHMYAyADKAlSCnRyYXNoUGF0aHNKBAgBEAI=');

@$core.Deprecated('Use listTrashRequestDescriptor instead')
const ListTrashRequest$json = {
  '1': 'ListTrashRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `ListTrashRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTrashRequestDescriptor = $convert.base64Decode(
    'ChBMaXN0VHJhc2hSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lk');

@$core.Deprecated('Use trashItemDescriptor instead')
const TrashItem$json = {
  '1': 'TrashItem',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
    {'1': 'note', '3': 4, '4': 1, '5': 8, '10': 'note'},
    {'1': 'deleted', '3': 5, '4': 1, '5': 3, '10': 'deleted'},
    {'1': 'size', '3': 6, '4': 1, '5': 3, '10': 'size'},
  ],
};

/// Descriptor for `TrashItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List trashItemDescriptor = $convert.base64Decode(
    'CglUcmFzaEl0ZW0SEgoEcGF0aBgBIAEoCVIEcGF0aBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSGA'
    'oHZXhjZXJwdBgDIAEoCVIHZXhjZXJwdBISCgRub3RlGAQgASgIUgRub3RlEhgKB2RlbGV0ZWQY'
    'BSABKANSB2RlbGV0ZWQSEgoEc2l6ZRgGIAEoA1IEc2l6ZQ==');

@$core.Deprecated('Use listTrashResponseDescriptor instead')
const ListTrashResponse$json = {
  '1': 'ListTrashResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.TrashItem',
      '10': 'items'
    },
  ],
};

/// Descriptor for `ListTrashResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTrashResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0VHJhc2hSZXNwb25zZRIrCgVpdGVtcxgBIAMoCzIVLmdpdGhlZnQudjEuVHJhc2hJdG'
    'VtUgVpdGVtcw==');

@$core.Deprecated('Use restoreTrashRequestDescriptor instead')
const RestoreTrashRequest$json = {
  '1': 'RestoreTrashRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `RestoreTrashRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreTrashRequestDescriptor = $convert.base64Decode(
    'ChNSZXN0b3JlVHJhc2hSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'QKBXBhdGhzGAIgAygJUgVwYXRocw==');

@$core.Deprecated('Use restoreTrashResponseDescriptor instead')
const RestoreTrashResponse$json = {
  '1': 'RestoreTrashResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `RestoreTrashResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreTrashResponseDescriptor =
    $convert.base64Decode(
        'ChRSZXN0b3JlVHJhc2hSZXNwb25zZRIUCgVwYXRocxgBIAMoCVIFcGF0aHM=');

@$core.Deprecated('Use deleteTrashRequestDescriptor instead')
const DeleteTrashRequest$json = {
  '1': 'DeleteTrashRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'all', '3': 3, '4': 1, '5': 8, '10': 'all'},
  ],
};

/// Descriptor for `DeleteTrashRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTrashRequestDescriptor = $convert.base64Decode(
    'ChJEZWxldGVUcmFzaFJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSFA'
    'oFcGF0aHMYAiADKAlSBXBhdGhzEhAKA2FsbBgDIAEoCFIDYWxs');

@$core.Deprecated('Use deleteTrashResponseDescriptor instead')
const DeleteTrashResponse$json = {
  '1': 'DeleteTrashResponse',
};

/// Descriptor for `DeleteTrashResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTrashResponseDescriptor =
    $convert.base64Decode('ChNEZWxldGVUcmFzaFJlc3BvbnNl');

@$core.Deprecated('Use exportZipRequestDescriptor instead')
const ExportZipRequest$json = {
  '1': 'ExportZipRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `ExportZipRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportZipRequestDescriptor = $convert.base64Decode(
    'ChBFeHBvcnRaaXBSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lk');

@$core.Deprecated('Use exportZipResponseDescriptor instead')
const ExportZipResponse$json = {
  '1': 'ExportZipResponse',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'file_name', '3': 2, '4': 1, '5': 9, '10': 'fileName'},
  ],
};

/// Descriptor for `ExportZipResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportZipResponseDescriptor = $convert.base64Decode(
    'ChFFeHBvcnRaaXBSZXNwb25zZRISCgRkYXRhGAEgASgMUgRkYXRhEhsKCWZpbGVfbmFtZRgCIA'
    'EoCVIIZmlsZU5hbWU=');

@$core.Deprecated('Use createFolderRequestDescriptor instead')
const CreateFolderRequest$json = {
  '1': 'CreateFolderRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `CreateFolderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createFolderRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVGb2xkZXJSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBHBhdGgYAiABKAlSBHBhdGg=');

@$core.Deprecated('Use createFolderResponseDescriptor instead')
const CreateFolderResponse$json = {
  '1': 'CreateFolderResponse',
};

/// Descriptor for `CreateFolderResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createFolderResponseDescriptor =
    $convert.base64Decode('ChRDcmVhdGVGb2xkZXJSZXNwb25zZQ==');

@$core.Deprecated('Use listTagsRequestDescriptor instead')
const ListTagsRequest$json = {
  '1': 'ListTagsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `ListTagsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTagsRequestDescriptor = $convert.base64Decode(
    'Cg9MaXN0VGFnc1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQ=');

@$core.Deprecated('Use tagDescriptor instead')
const Tag$json = {
  '1': 'Tag',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'note_count', '3': 2, '4': 1, '5': 5, '10': 'noteCount'},
    {'1': 'color', '3': 3, '4': 1, '5': 9, '10': 'color'},
  ],
};

/// Descriptor for `Tag`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tagDescriptor = $convert.base64Decode(
    'CgNUYWcSEgoEbmFtZRgBIAEoCVIEbmFtZRIdCgpub3RlX2NvdW50GAIgASgFUglub3RlQ291bn'
    'QSFAoFY29sb3IYAyABKAlSBWNvbG9y');

@$core.Deprecated('Use listTagsResponseDescriptor instead')
const ListTagsResponse$json = {
  '1': 'ListTagsResponse',
  '2': [
    {
      '1': 'tags',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Tag',
      '10': 'tags'
    },
  ],
};

/// Descriptor for `ListTagsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTagsResponseDescriptor = $convert.base64Decode(
    'ChBMaXN0VGFnc1Jlc3BvbnNlEiMKBHRhZ3MYASADKAsyDy5naXRoZWZ0LnYxLlRhZ1IEdGFncw'
    '==');

@$core.Deprecated('Use renameTagRequestDescriptor instead')
const RenameTagRequest$json = {
  '1': 'RenameTagRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'tag', '3': 2, '4': 1, '5': 9, '10': 'tag'},
    {'1': 'new_name', '3': 3, '4': 1, '5': 9, '10': 'newName'},
  ],
};

/// Descriptor for `RenameTagRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameTagRequestDescriptor = $convert.base64Decode(
    'ChBSZW5hbWVUYWdSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEhAKA3'
    'RhZxgCIAEoCVIDdGFnEhkKCG5ld19uYW1lGAMgASgJUgduZXdOYW1l');

@$core.Deprecated('Use renameTagResponseDescriptor instead')
const RenameTagResponse$json = {
  '1': 'RenameTagResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `RenameTagResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameTagResponseDescriptor = $convert
    .base64Decode('ChFSZW5hbWVUYWdSZXNwb25zZRIUCgVwYXRocxgBIAMoCVIFcGF0aHM=');

@$core.Deprecated('Use deleteTagRequestDescriptor instead')
const DeleteTagRequest$json = {
  '1': 'DeleteTagRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'tag', '3': 2, '4': 1, '5': 9, '10': 'tag'},
  ],
};

/// Descriptor for `DeleteTagRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTagRequestDescriptor = $convert.base64Decode(
    'ChBEZWxldGVUYWdSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEhAKA3'
    'RhZxgCIAEoCVIDdGFn');

@$core.Deprecated('Use deleteTagResponseDescriptor instead')
const DeleteTagResponse$json = {
  '1': 'DeleteTagResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `DeleteTagResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTagResponseDescriptor = $convert
    .base64Decode('ChFEZWxldGVUYWdSZXNwb25zZRIUCgVwYXRocxgBIAMoCVIFcGF0aHM=');

@$core.Deprecated('Use setTagColorRequestDescriptor instead')
const SetTagColorRequest$json = {
  '1': 'SetTagColorRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'tag', '3': 2, '4': 1, '5': 9, '10': 'tag'},
    {'1': 'color', '3': 3, '4': 1, '5': 9, '10': 'color'},
  ],
};

/// Descriptor for `SetTagColorRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setTagColorRequestDescriptor = $convert.base64Decode(
    'ChJTZXRUYWdDb2xvclJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEA'
    'oDdGFnGAIgASgJUgN0YWcSFAoFY29sb3IYAyABKAlSBWNvbG9y');

@$core.Deprecated('Use setTagColorResponseDescriptor instead')
const SetTagColorResponse$json = {
  '1': 'SetTagColorResponse',
};

/// Descriptor for `SetTagColorResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setTagColorResponseDescriptor =
    $convert.base64Decode('ChNTZXRUYWdDb2xvclJlc3BvbnNl');

@$core.Deprecated('Use compareNotesRequestDescriptor instead')
const CompareNotesRequest$json = {
  '1': 'CompareNotesRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'other_path', '3': 3, '4': 1, '5': 9, '10': 'otherPath'},
  ],
};

/// Descriptor for `CompareNotesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List compareNotesRequestDescriptor = $convert.base64Decode(
    'ChNDb21wYXJlTm90ZXNSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBHBhdGgYAiABKAlSBHBhdGgSHQoKb3RoZXJfcGF0aBgDIAEoCVIJb3RoZXJQYXRo');

@$core.Deprecated('Use compareNotesResponseDescriptor instead')
const CompareNotesResponse$json = {
  '1': 'CompareNotesResponse',
  '2': [
    {
      '1': 'chunks',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.ConflictChunk',
      '10': 'chunks'
    },
    {'1': 'has_base', '3': 3, '4': 1, '5': 8, '10': 'hasBase'},
  ],
  '9': [
    {'1': 1, '2': 2},
  ],
};

/// Descriptor for `CompareNotesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List compareNotesResponseDescriptor = $convert.base64Decode(
    'ChRDb21wYXJlTm90ZXNSZXNwb25zZRIxCgZjaHVua3MYAiADKAsyGS5naXRoZWZ0LnYxLkNvbm'
    'ZsaWN0Q2h1bmtSBmNodW5rcxIZCghoYXNfYmFzZRgDIAEoCFIHaGFzQmFzZUoECAEQAg==');

@$core.Deprecated('Use conflictChunkDescriptor instead')
const ConflictChunk$json = {
  '1': 'ConflictChunk',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.ConflictChunkKind',
      '10': 'kind'
    },
    {'1': 'base', '3': 2, '4': 3, '5': 9, '10': 'base'},
    {'1': 'ours', '3': 3, '4': 3, '5': 9, '10': 'ours'},
    {'1': 'theirs', '3': 4, '4': 3, '5': 9, '10': 'theirs'},
  ],
};

/// Descriptor for `ConflictChunk`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List conflictChunkDescriptor = $convert.base64Decode(
    'Cg1Db25mbGljdENodW5rEjEKBGtpbmQYASABKA4yHS5naXRoZWZ0LnYxLkNvbmZsaWN0Q2h1bm'
    'tLaW5kUgRraW5kEhIKBGJhc2UYAiADKAlSBGJhc2USEgoEb3VycxgDIAMoCVIEb3VycxIWCgZ0'
    'aGVpcnMYBCADKAlSBnRoZWlycw==');

@$core.Deprecated('Use resolveConflictRequestDescriptor instead')
const ResolveConflictRequest$json = {
  '1': 'ResolveConflictRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'copy_path', '3': 3, '4': 1, '5': 9, '10': 'copyPath'},
    {'1': 'content', '3': 4, '4': 1, '5': 9, '10': 'content'},
  ],
};

/// Descriptor for `ResolveConflictRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveConflictRequestDescriptor = $convert.base64Decode(
    'ChZSZXNvbHZlQ29uZmxpY3RSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0'
    'lkEhIKBHBhdGgYAiABKAlSBHBhdGgSGwoJY29weV9wYXRoGAMgASgJUghjb3B5UGF0aBIYCgdj'
    'b250ZW50GAQgASgJUgdjb250ZW50');

@$core.Deprecated('Use namedFileDescriptor instead')
const NamedFile$json = {
  '1': 'NamedFile',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'data', '3': 2, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `NamedFile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List namedFileDescriptor = $convert.base64Decode(
    'CglOYW1lZEZpbGUSEgoEbmFtZRgBIAEoCVIEbmFtZRISCgRkYXRhGAIgASgMUgRkYXRh');

@$core.Deprecated('Use importKeepRequestDescriptor instead')
const ImportKeepRequest$json = {
  '1': 'ImportKeepRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {
      '1': 'files',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.NamedFile',
      '10': 'files'
    },
    {'1': 'folder', '3': 3, '4': 1, '5': 9, '10': 'folder'},
  ],
};

/// Descriptor for `ImportKeepRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importKeepRequestDescriptor = $convert.base64Decode(
    'ChFJbXBvcnRLZWVwUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBIrCg'
    'VmaWxlcxgCIAMoCzIVLmdpdGhlZnQudjEuTmFtZWRGaWxlUgVmaWxlcxIWCgZmb2xkZXIYAyAB'
    'KAlSBmZvbGRlcg==');

@$core.Deprecated('Use importKeepResponseDescriptor instead')
const ImportKeepResponse$json = {
  '1': 'ImportKeepResponse',
  '2': [
    {'1': 'imported', '3': 1, '4': 1, '5': 5, '10': 'imported'},
    {'1': 'trashed', '3': 2, '4': 1, '5': 5, '10': 'trashed'},
    {'1': 'attachments', '3': 3, '4': 1, '5': 5, '10': 'attachments'},
    {'1': 'problems', '3': 4, '4': 3, '5': 9, '10': 'problems'},
  ],
};

/// Descriptor for `ImportKeepResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importKeepResponseDescriptor = $convert.base64Decode(
    'ChJJbXBvcnRLZWVwUmVzcG9uc2USGgoIaW1wb3J0ZWQYASABKAVSCGltcG9ydGVkEhgKB3RyYX'
    'NoZWQYAiABKAVSB3RyYXNoZWQSIAoLYXR0YWNobWVudHMYAyABKAVSC2F0dGFjaG1lbnRzEhoK'
    'CHByb2JsZW1zGAQgAygJUghwcm9ibGVtcw==');

@$core.Deprecated('Use getLinkPreviewRequestDescriptor instead')
const GetLinkPreviewRequest$json = {
  '1': 'GetLinkPreviewRequest',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
  ],
};

/// Descriptor for `GetLinkPreviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getLinkPreviewRequestDescriptor = $convert
    .base64Decode('ChVHZXRMaW5rUHJldmlld1JlcXVlc3QSEAoDdXJsGAEgASgJUgN1cmw=');

@$core.Deprecated('Use linkPreviewDescriptor instead')
const LinkPreview$json = {
  '1': 'LinkPreview',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'site_name', '3': 4, '4': 1, '5': 9, '10': 'siteName'},
    {'1': 'image', '3': 5, '4': 1, '5': 12, '10': 'image'},
    {'1': 'image_mime_type', '3': 6, '4': 1, '5': 9, '10': 'imageMimeType'},
  ],
};

/// Descriptor for `LinkPreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkPreviewDescriptor = $convert.base64Decode(
    'CgtMaW5rUHJldmlldxIQCgN1cmwYASABKAlSA3VybBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSIA'
    'oLZGVzY3JpcHRpb24YAyABKAlSC2Rlc2NyaXB0aW9uEhsKCXNpdGVfbmFtZRgEIAEoCVIIc2l0'
    'ZU5hbWUSFAoFaW1hZ2UYBSABKAxSBWltYWdlEiYKD2ltYWdlX21pbWVfdHlwZRgGIAEoCVINaW'
    '1hZ2VNaW1lVHlwZQ==');

@$core.Deprecated('Use takeShareRequestDescriptor instead')
const TakeShareRequest$json = {
  '1': 'TakeShareRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `TakeShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List takeShareRequestDescriptor =
    $convert.base64Decode('ChBUYWtlU2hhcmVSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use takeShareResponseDescriptor instead')
const TakeShareResponse$json = {
  '1': 'TakeShareResponse',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'text', '3': 2, '4': 1, '5': 9, '10': 'text'},
    {
      '1': 'files',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.NamedFile',
      '10': 'files'
    },
  ],
};

/// Descriptor for `TakeShareResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List takeShareResponseDescriptor = $convert.base64Decode(
    'ChFUYWtlU2hhcmVSZXNwb25zZRIUCgV0aXRsZRgBIAEoCVIFdGl0bGUSEgoEdGV4dBgCIAEoCV'
    'IEdGV4dBIrCgVmaWxlcxgDIAMoCzIVLmdpdGhlZnQudjEuTmFtZWRGaWxlUgVmaWxlcw==');

@$core.Deprecated('Use syncRequestDescriptor instead')
const SyncRequest$json = {
  '1': 'SyncRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `SyncRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncRequestDescriptor = $convert.base64Decode(
    'CgtTeW5jUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZA==');

@$core.Deprecated('Use syncAllRequestDescriptor instead')
const SyncAllRequest$json = {
  '1': 'SyncAllRequest',
};

/// Descriptor for `SyncAllRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncAllRequestDescriptor =
    $convert.base64Decode('Cg5TeW5jQWxsUmVxdWVzdA==');

@$core.Deprecated('Use syncAllResponseDescriptor instead')
const SyncAllResponse$json = {
  '1': 'SyncAllResponse',
  '2': [
    {
      '1': 'statuses',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.SyncAllResponse.StatusesEntry',
      '10': 'statuses'
    },
  ],
  '3': [SyncAllResponse_StatusesEntry$json],
};

@$core.Deprecated('Use syncAllResponseDescriptor instead')
const SyncAllResponse_StatusesEntry$json = {
  '1': 'StatusesEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.SyncStatus',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `SyncAllResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncAllResponseDescriptor = $convert.base64Decode(
    'Cg9TeW5jQWxsUmVzcG9uc2USRQoIc3RhdHVzZXMYASADKAsyKS5naXRoZWZ0LnYxLlN5bmNBbG'
    'xSZXNwb25zZS5TdGF0dXNlc0VudHJ5UghzdGF0dXNlcxpTCg1TdGF0dXNlc0VudHJ5EhAKA2tl'
    'eRgBIAEoCVIDa2V5EiwKBXZhbHVlGAIgASgLMhYuZ2l0aGVmdC52MS5TeW5jU3RhdHVzUgV2YW'
    'x1ZToCOAE=');

@$core.Deprecated('Use getSyncStatusRequestDescriptor instead')
const GetSyncStatusRequest$json = {
  '1': 'GetSyncStatusRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `GetSyncStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSyncStatusRequestDescriptor = $convert.base64Decode(
    'ChRHZXRTeW5jU3RhdHVzUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZA'
    '==');

@$core.Deprecated('Use syncStatusDescriptor instead')
const SyncStatus$json = {
  '1': 'SyncStatus',
  '2': [
    {
      '1': 'state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.SyncState',
      '10': 'state'
    },
    {'1': 'last_sync', '3': 2, '4': 1, '5': 3, '10': 'lastSync'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
    {'1': 'ahead', '3': 4, '4': 1, '5': 5, '10': 'ahead'},
    {'1': 'pending_changes', '3': 5, '4': 1, '5': 5, '10': 'pendingChanges'},
    {'1': 'changed_paths', '3': 6, '4': 3, '5': 9, '10': 'changedPaths'},
    {'1': 'conflicts', '3': 7, '4': 3, '5': 9, '10': 'conflicts'},
    {
      '1': 'checked_out',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'checkedOut'
    },
    {'1': 'branch', '3': 9, '4': 1, '5': 9, '10': 'branch'},
    {'1': 'behind', '3': 10, '4': 1, '5': 5, '10': 'behind'},
    {
      '1': 'mirrors',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.MirrorStatus',
      '10': 'mirrors'
    },
  ],
};

/// Descriptor for `SyncStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncStatusDescriptor = $convert.base64Decode(
    'CgpTeW5jU3RhdHVzEisKBXN0YXRlGAEgASgOMhUuZ2l0aGVmdC52MS5TeW5jU3RhdGVSBXN0YX'
    'RlEhsKCWxhc3Rfc3luYxgCIAEoA1IIbGFzdFN5bmMSFAoFZXJyb3IYAyABKAlSBWVycm9yEhQK'
    'BWFoZWFkGAQgASgFUgVhaGVhZBInCg9wZW5kaW5nX2NoYW5nZXMYBSABKAVSDnBlbmRpbmdDaG'
    'FuZ2VzEiMKDWNoYW5nZWRfcGF0aHMYBiADKAlSDGNoYW5nZWRQYXRocxIcCgljb25mbGljdHMY'
    'ByADKAlSCWNvbmZsaWN0cxIzCgtjaGVja2VkX291dBgIIAEoCzISLmdpdGhlZnQudjEuQ29tbW'
    'l0UgpjaGVja2VkT3V0EhYKBmJyYW5jaBgJIAEoCVIGYnJhbmNoEhYKBmJlaGluZBgKIAEoBVIG'
    'YmVoaW5kEjIKB21pcnJvcnMYCyADKAsyGC5naXRoZWZ0LnYxLk1pcnJvclN0YXR1c1IHbWlycm'
    '9ycw==');

@$core.Deprecated('Use mirrorStatusDescriptor instead')
const MirrorStatus$json = {
  '1': 'MirrorStatus',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'last_push', '3': 2, '4': 1, '5': 3, '10': 'lastPush'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `MirrorStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mirrorStatusDescriptor = $convert.base64Decode(
    'CgxNaXJyb3JTdGF0dXMSEAoDdXJsGAEgASgJUgN1cmwSGwoJbGFzdF9wdXNoGAIgASgDUghsYX'
    'N0UHVzaBIUCgVlcnJvchgDIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use getStorageRequestDescriptor instead')
const GetStorageRequest$json = {
  '1': 'GetStorageRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `GetStorageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getStorageRequestDescriptor = $convert.base64Decode(
    'ChFHZXRTdG9yYWdlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZA==');

@$core.Deprecated('Use compactNotebookRequestDescriptor instead')
const CompactNotebookRequest$json = {
  '1': 'CompactNotebookRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `CompactNotebookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List compactNotebookRequestDescriptor =
    $convert.base64Decode(
        'ChZDb21wYWN0Tm90ZWJvb2tSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0'
        'lk');

@$core.Deprecated('Use notebookStorageDescriptor instead')
const NotebookStorage$json = {
  '1': 'NotebookStorage',
  '2': [
    {'1': 'files', '3': 1, '4': 1, '5': 3, '10': 'files'},
    {'1': 'history', '3': 2, '4': 1, '5': 3, '10': 'history'},
    {'1': 'loose', '3': 3, '4': 1, '5': 3, '10': 'loose'},
    {'1': 'loose_objects', '3': 4, '4': 1, '5': 5, '10': 'looseObjects'},
    {'1': 'packed', '3': 5, '4': 1, '5': 3, '10': 'packed'},
    {'1': 'packs', '3': 6, '4': 1, '5': 5, '10': 'packs'},
    {'1': 'compact', '3': 7, '4': 1, '5': 8, '10': 'compact'},
  ],
};

/// Descriptor for `NotebookStorage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notebookStorageDescriptor = $convert.base64Decode(
    'Cg9Ob3RlYm9va1N0b3JhZ2USFAoFZmlsZXMYASABKANSBWZpbGVzEhgKB2hpc3RvcnkYAiABKA'
    'NSB2hpc3RvcnkSFAoFbG9vc2UYAyABKANSBWxvb3NlEiMKDWxvb3NlX29iamVjdHMYBCABKAVS'
    'DGxvb3NlT2JqZWN0cxIWCgZwYWNrZWQYBSABKANSBnBhY2tlZBIUCgVwYWNrcxgGIAEoBVIFcG'
    'Fja3MSGAoHY29tcGFjdBgHIAEoCFIHY29tcGFjdA==');

@$core.Deprecated('Use getSyncPreviewRequestDescriptor instead')
const GetSyncPreviewRequest$json = {
  '1': 'GetSyncPreviewRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'fetch', '3': 2, '4': 1, '5': 8, '10': 'fetch'},
  ],
};

/// Descriptor for `GetSyncPreviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSyncPreviewRequestDescriptor = $convert.base64Decode(
    'ChVHZXRTeW5jUHJldmlld1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSW'
    'QSFAoFZmV0Y2gYAiABKAhSBWZldGNo');

@$core.Deprecated('Use syncPreviewDescriptor instead')
const SyncPreview$json = {
  '1': 'SyncPreview',
  '2': [
    {
      '1': 'pending',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.FileChange',
      '10': 'pending'
    },
    {
      '1': 'outgoing',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'outgoing'
    },
    {
      '1': 'incoming',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'incoming'
    },
    {'1': 'more_outgoing', '3': 4, '4': 1, '5': 8, '10': 'moreOutgoing'},
    {'1': 'more_incoming', '3': 5, '4': 1, '5': 8, '10': 'moreIncoming'},
    {'1': 'fetch_error', '3': 6, '4': 1, '5': 9, '10': 'fetchError'},
  ],
};

/// Descriptor for `SyncPreview`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncPreviewDescriptor = $convert.base64Decode(
    'CgtTeW5jUHJldmlldxIwCgdwZW5kaW5nGAEgAygLMhYuZ2l0aGVmdC52MS5GaWxlQ2hhbmdlUg'
    'dwZW5kaW5nEi4KCG91dGdvaW5nGAIgAygLMhIuZ2l0aGVmdC52MS5Db21taXRSCG91dGdvaW5n'
    'Ei4KCGluY29taW5nGAMgAygLMhIuZ2l0aGVmdC52MS5Db21taXRSCGluY29taW5nEiMKDW1vcm'
    'Vfb3V0Z29pbmcYBCABKAhSDG1vcmVPdXRnb2luZxIjCg1tb3JlX2luY29taW5nGAUgASgIUgxt'
    'b3JlSW5jb21pbmcSHwoLZmV0Y2hfZXJyb3IYBiABKAlSCmZldGNoRXJyb3I=');

@$core.Deprecated('Use exportSettingsRequestDescriptor instead')
const ExportSettingsRequest$json = {
  '1': 'ExportSettingsRequest',
  '2': [
    {'1': 'include_secrets', '3': 1, '4': 1, '5': 8, '10': 'includeSecrets'},
    {
      '1': 'app',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.ExportSettingsRequest.AppEntry',
      '10': 'app'
    },
  ],
  '3': [ExportSettingsRequest_AppEntry$json],
};

@$core.Deprecated('Use exportSettingsRequestDescriptor instead')
const ExportSettingsRequest_AppEntry$json = {
  '1': 'AppEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `ExportSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportSettingsRequestDescriptor = $convert.base64Decode(
    'ChVFeHBvcnRTZXR0aW5nc1JlcXVlc3QSJwoPaW5jbHVkZV9zZWNyZXRzGAEgASgIUg5pbmNsdW'
    'RlU2VjcmV0cxI8CgNhcHAYAiADKAsyKi5naXRoZWZ0LnYxLkV4cG9ydFNldHRpbmdzUmVxdWVz'
    'dC5BcHBFbnRyeVIDYXBwGjYKCEFwcEVudHJ5EhAKA2tleRgBIAEoCVIDa2V5EhQKBXZhbHVlGA'
    'IgASgJUgV2YWx1ZToCOAE=');

@$core.Deprecated('Use exportSettingsResponseDescriptor instead')
const ExportSettingsResponse$json = {
  '1': 'ExportSettingsResponse',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'file_name', '3': 2, '4': 1, '5': 9, '10': 'fileName'},
  ],
};

/// Descriptor for `ExportSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChZFeHBvcnRTZXR0aW5nc1Jlc3BvbnNlEhIKBGRhdGEYASABKAxSBGRhdGESGwoJZmlsZV9uYW'
        '1lGAIgASgJUghmaWxlTmFtZQ==');

@$core.Deprecated('Use importSettingsRequestDescriptor instead')
const ImportSettingsRequest$json = {
  '1': 'ImportSettingsRequest',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `ImportSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importSettingsRequestDescriptor =
    $convert.base64Decode(
        'ChVJbXBvcnRTZXR0aW5nc1JlcXVlc3QSEgoEZGF0YRgBIAEoDFIEZGF0YQ==');

@$core.Deprecated('Use importedNotebookDescriptor instead')
const ImportedNotebook$json = {
  '1': 'ImportedNotebook',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'result',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.ImportResult',
      '10': 'result'
    },
    {'1': 'message', '3': 3, '4': 1, '5': 9, '10': 'message'},
    {'1': 'notebook_id', '3': 4, '4': 1, '5': 9, '10': 'notebookId'},
  ],
};

/// Descriptor for `ImportedNotebook`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importedNotebookDescriptor = $convert.base64Decode(
    'ChBJbXBvcnRlZE5vdGVib29rEhIKBG5hbWUYASABKAlSBG5hbWUSMAoGcmVzdWx0GAIgASgOMh'
    'guZ2l0aGVmdC52MS5JbXBvcnRSZXN1bHRSBnJlc3VsdBIYCgdtZXNzYWdlGAMgASgJUgdtZXNz'
    'YWdlEh8KC25vdGVib29rX2lkGAQgASgJUgpub3RlYm9va0lk');

@$core.Deprecated('Use importSettingsResponseDescriptor instead')
const ImportSettingsResponse$json = {
  '1': 'ImportSettingsResponse',
  '2': [
    {
      '1': 'notebooks',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.ImportedNotebook',
      '10': 'notebooks'
    },
    {'1': 'keys_added', '3': 2, '4': 1, '5': 5, '10': 'keysAdded'},
    {'1': 'had_secrets', '3': 3, '4': 1, '5': 8, '10': 'hadSecrets'},
    {
      '1': 'app',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.ImportSettingsResponse.AppEntry',
      '10': 'app'
    },
  ],
  '3': [ImportSettingsResponse_AppEntry$json],
};

@$core.Deprecated('Use importSettingsResponseDescriptor instead')
const ImportSettingsResponse_AppEntry$json = {
  '1': 'AppEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `ImportSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importSettingsResponseDescriptor = $convert.base64Decode(
    'ChZJbXBvcnRTZXR0aW5nc1Jlc3BvbnNlEjoKCW5vdGVib29rcxgBIAMoCzIcLmdpdGhlZnQudj'
    'EuSW1wb3J0ZWROb3RlYm9va1IJbm90ZWJvb2tzEh0KCmtleXNfYWRkZWQYAiABKAVSCWtleXNB'
    'ZGRlZBIfCgtoYWRfc2VjcmV0cxgDIAEoCFIKaGFkU2VjcmV0cxI9CgNhcHAYBCADKAsyKy5naX'
    'RoZWZ0LnYxLkltcG9ydFNldHRpbmdzUmVzcG9uc2UuQXBwRW50cnlSA2FwcBo2CghBcHBFbnRy'
    'eRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZRgCIAEoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use commitDescriptor instead')
const Commit$json = {
  '1': 'Commit',
  '2': [
    {'1': 'hash', '3': 1, '4': 1, '5': 9, '10': 'hash'},
    {'1': 'subject', '3': 2, '4': 1, '5': 9, '10': 'subject'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {
      '1': 'author',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Author',
      '10': 'author'
    },
    {'1': 'time', '3': 5, '4': 1, '5': 3, '10': 'time'},
    {'1': 'parents', '3': 6, '4': 3, '5': 9, '10': 'parents'},
    {'1': 'local', '3': 7, '4': 1, '5': 8, '10': 'local'},
    {'1': 'web_url', '3': 8, '4': 1, '5': 9, '10': 'webUrl'},
    {'1': 'additions', '3': 9, '4': 1, '5': 5, '10': 'additions'},
    {'1': 'deletions', '3': 10, '4': 1, '5': 5, '10': 'deletions'},
    {'1': 'files', '3': 11, '4': 1, '5': 5, '10': 'files'},
    {'1': 'path', '3': 12, '4': 1, '5': 9, '10': 'path'},
    {
      '1': 'origin',
      '3': 13,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.CommitOrigin',
      '10': 'origin'
    },
    {
      '1': 'committer',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Author',
      '10': 'committer'
    },
  ],
};

/// Descriptor for `Commit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List commitDescriptor = $convert.base64Decode(
    'CgZDb21taXQSEgoEaGFzaBgBIAEoCVIEaGFzaBIYCgdzdWJqZWN0GAIgASgJUgdzdWJqZWN0Eh'
    'IKBGJvZHkYAyABKAlSBGJvZHkSKgoGYXV0aG9yGAQgASgLMhIuZ2l0aGVmdC52MS5BdXRob3JS'
    'BmF1dGhvchISCgR0aW1lGAUgASgDUgR0aW1lEhgKB3BhcmVudHMYBiADKAlSB3BhcmVudHMSFA'
    'oFbG9jYWwYByABKAhSBWxvY2FsEhcKB3dlYl91cmwYCCABKAlSBndlYlVybBIcCglhZGRpdGlv'
    'bnMYCSABKAVSCWFkZGl0aW9ucxIcCglkZWxldGlvbnMYCiABKAVSCWRlbGV0aW9ucxIUCgVmaW'
    'xlcxgLIAEoBVIFZmlsZXMSEgoEcGF0aBgMIAEoCVIEcGF0aBIwCgZvcmlnaW4YDSABKA4yGC5n'
    'aXRoZWZ0LnYxLkNvbW1pdE9yaWdpblIGb3JpZ2luEjAKCWNvbW1pdHRlchgOIAEoCzISLmdpdG'
    'hlZnQudjEuQXV0aG9yUgljb21taXR0ZXI=');

@$core.Deprecated('Use blameRequestDescriptor instead')
const BlameRequest$json = {
  '1': 'BlameRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `BlameRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List blameRequestDescriptor = $convert.base64Decode(
    'CgxCbGFtZVJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEgoEcGF0aB'
    'gCIAEoCVIEcGF0aA==');

@$core.Deprecated('Use blameResponseDescriptor instead')
const BlameResponse$json = {
  '1': 'BlameResponse',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {
      '1': 'runs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.BlameRun',
      '10': 'runs'
    },
    {
      '1': 'commits',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'commits'
    },
    {'1': 'cut_off', '3': 4, '4': 1, '5': 8, '10': 'cutOff'},
  ],
};

/// Descriptor for `BlameResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List blameResponseDescriptor = $convert.base64Decode(
    'Cg1CbGFtZVJlc3BvbnNlEhIKBHRleHQYASABKAlSBHRleHQSKAoEcnVucxgCIAMoCzIULmdpdG'
    'hlZnQudjEuQmxhbWVSdW5SBHJ1bnMSLAoHY29tbWl0cxgDIAMoCzISLmdpdGhlZnQudjEuQ29t'
    'bWl0Ugdjb21taXRzEhcKB2N1dF9vZmYYBCABKAhSBmN1dE9mZg==');

@$core.Deprecated('Use blameRunDescriptor instead')
const BlameRun$json = {
  '1': 'BlameRun',
  '2': [
    {'1': 'line', '3': 1, '4': 1, '5': 5, '10': 'line'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {'1': 'commit', '3': 3, '4': 1, '5': 5, '10': 'commit'},
    {'1': 'path', '3': 4, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `BlameRun`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List blameRunDescriptor = $convert.base64Decode(
    'CghCbGFtZVJ1bhISCgRsaW5lGAEgASgFUgRsaW5lEhQKBWNvdW50GAIgASgFUgVjb3VudBIWCg'
    'Zjb21taXQYAyABKAVSBmNvbW1pdBISCgRwYXRoGAQgASgJUgRwYXRo');

@$core.Deprecated('Use listCommitsRequestDescriptor instead')
const ListCommitsRequest$json = {
  '1': 'ListCommitsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'offset', '3': 3, '4': 1, '5': 5, '10': 'offset'},
    {'1': 'limit', '3': 4, '4': 1, '5': 5, '10': 'limit'},
    {
      '1': 'origin',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.CommitOrigin',
      '10': 'origin'
    },
  ],
};

/// Descriptor for `ListCommitsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listCommitsRequestDescriptor = $convert.base64Decode(
    'ChJMaXN0Q29tbWl0c1JlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEg'
    'oEcGF0aBgCIAEoCVIEcGF0aBIWCgZvZmZzZXQYAyABKAVSBm9mZnNldBIUCgVsaW1pdBgEIAEo'
    'BVIFbGltaXQSMAoGb3JpZ2luGAUgASgOMhguZ2l0aGVmdC52MS5Db21taXRPcmlnaW5SBm9yaW'
    'dpbg==');

@$core.Deprecated('Use listCommitsResponseDescriptor instead')
const ListCommitsResponse$json = {
  '1': 'ListCommitsResponse',
  '2': [
    {
      '1': 'commits',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'commits'
    },
    {'1': 'more', '3': 2, '4': 1, '5': 8, '10': 'more'},
    {'1': 'shallow', '3': 3, '4': 1, '5': 8, '10': 'shallow'},
  ],
};

/// Descriptor for `ListCommitsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listCommitsResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0Q29tbWl0c1Jlc3BvbnNlEiwKB2NvbW1pdHMYASADKAsyEi5naXRoZWZ0LnYxLkNvbW'
    '1pdFIHY29tbWl0cxISCgRtb3JlGAIgASgIUgRtb3JlEhgKB3NoYWxsb3cYAyABKAhSB3NoYWxs'
    'b3c=');

@$core.Deprecated('Use fetchHistoryRequestDescriptor instead')
const FetchHistoryRequest$json = {
  '1': 'FetchHistoryRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'commits', '3': 2, '4': 1, '5': 5, '10': 'commits'},
  ],
};

/// Descriptor for `FetchHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchHistoryRequestDescriptor = $convert.base64Decode(
    'ChNGZXRjaEhpc3RvcnlSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'gKB2NvbW1pdHMYAiABKAVSB2NvbW1pdHM=');

@$core.Deprecated('Use fetchHistoryResponseDescriptor instead')
const FetchHistoryResponse$json = {
  '1': 'FetchHistoryResponse',
  '2': [
    {'1': 'shallow', '3': 1, '4': 1, '5': 8, '10': 'shallow'},
  ],
};

/// Descriptor for `FetchHistoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fetchHistoryResponseDescriptor =
    $convert.base64Decode(
        'ChRGZXRjaEhpc3RvcnlSZXNwb25zZRIYCgdzaGFsbG93GAEgASgIUgdzaGFsbG93');

@$core.Deprecated('Use fileChangeDescriptor instead')
const FileChange$json = {
  '1': 'FileChange',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'old_path', '3': 2, '4': 1, '5': 9, '10': 'oldPath'},
    {
      '1': 'type',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.ChangeType',
      '10': 'type'
    },
    {'1': 'additions', '3': 4, '4': 1, '5': 5, '10': 'additions'},
    {'1': 'deletions', '3': 5, '4': 1, '5': 5, '10': 'deletions'},
    {'1': 'binary', '3': 6, '4': 1, '5': 8, '10': 'binary'},
    {'1': 'web_url', '3': 7, '4': 1, '5': 9, '10': 'webUrl'},
  ],
};

/// Descriptor for `FileChange`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fileChangeDescriptor = $convert.base64Decode(
    'CgpGaWxlQ2hhbmdlEhIKBHBhdGgYASABKAlSBHBhdGgSGQoIb2xkX3BhdGgYAiABKAlSB29sZF'
    'BhdGgSKgoEdHlwZRgDIAEoDjIWLmdpdGhlZnQudjEuQ2hhbmdlVHlwZVIEdHlwZRIcCglhZGRp'
    'dGlvbnMYBCABKAVSCWFkZGl0aW9ucxIcCglkZWxldGlvbnMYBSABKAVSCWRlbGV0aW9ucxIWCg'
    'ZiaW5hcnkYBiABKAhSBmJpbmFyeRIXCgd3ZWJfdXJsGAcgASgJUgZ3ZWJVcmw=');

@$core.Deprecated('Use getCommitRequestDescriptor instead')
const GetCommitRequest$json = {
  '1': 'GetCommitRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'hash', '3': 2, '4': 1, '5': 9, '10': 'hash'},
  ],
};

/// Descriptor for `GetCommitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCommitRequestDescriptor = $convert.base64Decode(
    'ChBHZXRDb21taXRSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEhIKBG'
    'hhc2gYAiABKAlSBGhhc2g=');

@$core.Deprecated('Use getCommitResponseDescriptor instead')
const GetCommitResponse$json = {
  '1': 'GetCommitResponse',
  '2': [
    {
      '1': 'commit',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'commit'
    },
    {
      '1': 'files',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.FileChange',
      '10': 'files'
    },
  ],
};

/// Descriptor for `GetCommitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCommitResponseDescriptor = $convert.base64Decode(
    'ChFHZXRDb21taXRSZXNwb25zZRIqCgZjb21taXQYASABKAsyEi5naXRoZWZ0LnYxLkNvbW1pdF'
    'IGY29tbWl0EiwKBWZpbGVzGAIgAygLMhYuZ2l0aGVmdC52MS5GaWxlQ2hhbmdlUgVmaWxlcw==');

@$core.Deprecated('Use getFileDiffRequestDescriptor instead')
const GetFileDiffRequest$json = {
  '1': 'GetFileDiffRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'hash', '3': 2, '4': 1, '5': 9, '10': 'hash'},
    {'1': 'path', '3': 3, '4': 1, '5': 9, '10': 'path'},
    {'1': 'whole_file', '3': 4, '4': 1, '5': 8, '10': 'wholeFile'},
    {'1': 'from', '3': 5, '4': 1, '5': 9, '10': 'from'},
    {'1': 'old_path', '3': 6, '4': 1, '5': 9, '10': 'oldPath'},
  ],
};

/// Descriptor for `GetFileDiffRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFileDiffRequestDescriptor = $convert.base64Decode(
    'ChJHZXRGaWxlRGlmZlJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEg'
    'oEaGFzaBgCIAEoCVIEaGFzaBISCgRwYXRoGAMgASgJUgRwYXRoEh0KCndob2xlX2ZpbGUYBCAB'
    'KAhSCXdob2xlRmlsZRISCgRmcm9tGAUgASgJUgRmcm9tEhkKCG9sZF9wYXRoGAYgASgJUgdvbG'
    'RQYXRo');

@$core.Deprecated('Use diffLineDescriptor instead')
const DiffLine$json = {
  '1': 'DiffLine',
  '2': [
    {
      '1': 'kind',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.githeft.v1.DiffLineKind',
      '10': 'kind'
    },
    {'1': 'old_line', '3': 2, '4': 1, '5': 5, '10': 'oldLine'},
    {'1': 'new_line', '3': 3, '4': 1, '5': 5, '10': 'newLine'},
    {'1': 'text', '3': 4, '4': 1, '5': 9, '10': 'text'},
    {'1': 'skipped', '3': 5, '4': 1, '5': 5, '10': 'skipped'},
  ],
};

/// Descriptor for `DiffLine`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List diffLineDescriptor = $convert.base64Decode(
    'CghEaWZmTGluZRIsCgRraW5kGAEgASgOMhguZ2l0aGVmdC52MS5EaWZmTGluZUtpbmRSBGtpbm'
    'QSGQoIb2xkX2xpbmUYAiABKAVSB29sZExpbmUSGQoIbmV3X2xpbmUYAyABKAVSB25ld0xpbmUS'
    'EgoEdGV4dBgEIAEoCVIEdGV4dBIYCgdza2lwcGVkGAUgASgFUgdza2lwcGVk');

@$core.Deprecated('Use getFileDiffResponseDescriptor instead')
const GetFileDiffResponse$json = {
  '1': 'GetFileDiffResponse',
  '2': [
    {
      '1': 'change',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.FileChange',
      '10': 'change'
    },
    {
      '1': 'lines',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.DiffLine',
      '10': 'lines'
    },
  ],
};

/// Descriptor for `GetFileDiffResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFileDiffResponseDescriptor = $convert.base64Decode(
    'ChNHZXRGaWxlRGlmZlJlc3BvbnNlEi4KBmNoYW5nZRgBIAEoCzIWLmdpdGhlZnQudjEuRmlsZU'
    'NoYW5nZVIGY2hhbmdlEioKBWxpbmVzGAIgAygLMhQuZ2l0aGVmdC52MS5EaWZmTGluZVIFbGlu'
    'ZXM=');

@$core.Deprecated('Use checkoutRequestDescriptor instead')
const CheckoutRequest$json = {
  '1': 'CheckoutRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'hash', '3': 2, '4': 1, '5': 9, '10': 'hash'},
  ],
};

/// Descriptor for `CheckoutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkoutRequestDescriptor = $convert.base64Decode(
    'Cg9DaGVja291dFJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEgoEaG'
    'FzaBgCIAEoCVIEaGFzaA==');

@$core.Deprecated('Use checkoutResponseDescriptor instead')
const CheckoutResponse$json = {
  '1': 'CheckoutResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.SyncStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `CheckoutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkoutResponseDescriptor = $convert.base64Decode(
    'ChBDaGVja291dFJlc3BvbnNlEi4KBnN0YXR1cxgBIAEoCzIWLmdpdGhlZnQudjEuU3luY1N0YX'
    'R1c1IGc3RhdHVz');

@$core.Deprecated('Use restoreRequestDescriptor instead')
const RestoreRequest$json = {
  '1': 'RestoreRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'hash', '3': 2, '4': 1, '5': 9, '10': 'hash'},
    {'1': 'paths', '3': 3, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'to_path', '3': 4, '4': 1, '5': 9, '10': 'toPath'},
  ],
};

/// Descriptor for `RestoreRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreRequestDescriptor = $convert.base64Decode(
    'Cg5SZXN0b3JlUmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZBISCgRoYX'
    'NoGAIgASgJUgRoYXNoEhQKBXBhdGhzGAMgAygJUgVwYXRocxIXCgd0b19wYXRoGAQgASgJUgZ0'
    'b1BhdGg=');

@$core.Deprecated('Use restoreResponseDescriptor instead')
const RestoreResponse$json = {
  '1': 'RestoreResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `RestoreResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreResponseDescriptor = $convert
    .base64Decode('Cg9SZXN0b3JlUmVzcG9uc2USFAoFcGF0aHMYASADKAlSBXBhdGhz');

@$core.Deprecated('Use compareVersionsRequestDescriptor instead')
const CompareVersionsRequest$json = {
  '1': 'CompareVersionsRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'from', '3': 2, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 3, '4': 1, '5': 9, '10': 'to'},
  ],
};

/// Descriptor for `CompareVersionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List compareVersionsRequestDescriptor =
    $convert.base64Decode(
        'ChZDb21wYXJlVmVyc2lvbnNSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0'
        'lkEhIKBGZyb20YAiABKAlSBGZyb20SDgoCdG8YAyABKAlSAnRv');

@$core.Deprecated('Use compareVersionsResponseDescriptor instead')
const CompareVersionsResponse$json = {
  '1': 'CompareVersionsResponse',
  '2': [
    {
      '1': 'from',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'from'
    },
    {'1': 'to', '3': 2, '4': 1, '5': 11, '6': '.githeft.v1.Commit', '10': 'to'},
    {
      '1': 'files',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.FileChange',
      '10': 'files'
    },
    {
      '1': 'only_from',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'onlyFrom'
    },
    {'1': 'more_only_from', '3': 5, '4': 1, '5': 8, '10': 'moreOnlyFrom'},
    {
      '1': 'only_to',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'onlyTo'
    },
    {'1': 'more_only_to', '3': 7, '4': 1, '5': 8, '10': 'moreOnlyTo'},
  ],
};

/// Descriptor for `CompareVersionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List compareVersionsResponseDescriptor = $convert.base64Decode(
    'ChdDb21wYXJlVmVyc2lvbnNSZXNwb25zZRImCgRmcm9tGAEgASgLMhIuZ2l0aGVmdC52MS5Db2'
    '1taXRSBGZyb20SIgoCdG8YAiABKAsyEi5naXRoZWZ0LnYxLkNvbW1pdFICdG8SLAoFZmlsZXMY'
    'AyADKAsyFi5naXRoZWZ0LnYxLkZpbGVDaGFuZ2VSBWZpbGVzEi8KCW9ubHlfZnJvbRgEIAMoCz'
    'ISLmdpdGhlZnQudjEuQ29tbWl0Ughvbmx5RnJvbRIkCg5tb3JlX29ubHlfZnJvbRgFIAEoCFIM'
    'bW9yZU9ubHlGcm9tEisKB29ubHlfdG8YBiADKAsyEi5naXRoZWZ0LnYxLkNvbW1pdFIGb25seV'
    'RvEiAKDG1vcmVfb25seV90bxgHIAEoCFIKbW9yZU9ubHlUbw==');

@$core.Deprecated('Use searchHistoryRequestDescriptor instead')
const SearchHistoryRequest$json = {
  '1': 'SearchHistoryRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '10': 'query'},
    {'1': 'path', '3': 3, '4': 1, '5': 9, '10': 'path'},
    {'1': 'offset', '3': 4, '4': 1, '5': 5, '10': 'offset'},
  ],
};

/// Descriptor for `SearchHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchHistoryRequestDescriptor = $convert.base64Decode(
    'ChRTZWFyY2hIaXN0b3J5UmVxdWVzdBIfCgtub3RlYm9va19pZBgBIAEoCVIKbm90ZWJvb2tJZB'
    'IUCgVxdWVyeRgCIAEoCVIFcXVlcnkSEgoEcGF0aBgDIAEoCVIEcGF0aBIWCgZvZmZzZXQYBCAB'
    'KAVSBm9mZnNldA==');

@$core.Deprecated('Use searchHistoryResponseDescriptor instead')
const SearchHistoryResponse$json = {
  '1': 'SearchHistoryResponse',
  '2': [
    {
      '1': 'matches',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.HistoryMatch',
      '10': 'matches'
    },
    {'1': 'next_offset', '3': 2, '4': 1, '5': 5, '10': 'nextOffset'},
    {'1': 'more', '3': 3, '4': 1, '5': 8, '10': 'more'},
  ],
};

/// Descriptor for `SearchHistoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchHistoryResponseDescriptor = $convert.base64Decode(
    'ChVTZWFyY2hIaXN0b3J5UmVzcG9uc2USMgoHbWF0Y2hlcxgBIAMoCzIYLmdpdGhlZnQudjEuSG'
    'lzdG9yeU1hdGNoUgdtYXRjaGVzEh8KC25leHRfb2Zmc2V0GAIgASgFUgpuZXh0T2Zmc2V0EhIK'
    'BG1vcmUYAyABKAhSBG1vcmU=');

@$core.Deprecated('Use historyMatchDescriptor instead')
const HistoryMatch$json = {
  '1': 'HistoryMatch',
  '2': [
    {
      '1': 'commit',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'commit'
    },
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'before', '3': 3, '4': 1, '5': 5, '10': 'before'},
    {'1': 'after', '3': 4, '4': 1, '5': 5, '10': 'after'},
    {'1': 'line', '3': 5, '4': 1, '5': 9, '10': 'line'},
  ],
};

/// Descriptor for `HistoryMatch`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List historyMatchDescriptor = $convert.base64Decode(
    'CgxIaXN0b3J5TWF0Y2gSKgoGY29tbWl0GAEgASgLMhIuZ2l0aGVmdC52MS5Db21taXRSBmNvbW'
    '1pdBISCgRwYXRoGAIgASgJUgRwYXRoEhYKBmJlZm9yZRgDIAEoBVIGYmVmb3JlEhQKBWFmdGVy'
    'GAQgASgFUgVhZnRlchISCgRsaW5lGAUgASgJUgRsaW5l');

@$core.Deprecated('Use revertCommitRequestDescriptor instead')
const RevertCommitRequest$json = {
  '1': 'RevertCommitRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'hash', '3': 2, '4': 1, '5': 9, '10': 'hash'},
  ],
};

/// Descriptor for `RevertCommitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revertCommitRequestDescriptor = $convert.base64Decode(
    'ChNSZXZlcnRDb21taXRSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBGhhc2gYAiABKAlSBGhhc2g=');

@$core.Deprecated('Use revertCommitResponseDescriptor instead')
const RevertCommitResponse$json = {
  '1': 'RevertCommitResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `RevertCommitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revertCommitResponseDescriptor =
    $convert.base64Decode(
        'ChRSZXZlcnRDb21taXRSZXNwb25zZRIUCgVwYXRocxgBIAMoCVIFcGF0aHM=');

@$core.Deprecated('Use listBranchesRequestDescriptor instead')
const ListBranchesRequest$json = {
  '1': 'ListBranchesRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'fetch', '3': 2, '4': 1, '5': 8, '10': 'fetch'},
  ],
};

/// Descriptor for `ListBranchesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBranchesRequestDescriptor = $convert.base64Decode(
    'ChNMaXN0QnJhbmNoZXNSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'QKBWZldGNoGAIgASgIUgVmZXRjaA==');

@$core.Deprecated('Use branchDescriptor instead')
const Branch$json = {
  '1': 'Branch',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'current', '3': 2, '4': 1, '5': 8, '10': 'current'},
    {'1': 'local', '3': 3, '4': 1, '5': 8, '10': 'local'},
    {'1': 'remote', '3': 4, '4': 1, '5': 8, '10': 'remote'},
    {
      '1': 'tip',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.Commit',
      '10': 'tip'
    },
    {'1': 'ahead', '3': 6, '4': 1, '5': 5, '10': 'ahead'},
    {'1': 'behind', '3': 7, '4': 1, '5': 5, '10': 'behind'},
  ],
};

/// Descriptor for `Branch`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List branchDescriptor = $convert.base64Decode(
    'CgZCcmFuY2gSEgoEbmFtZRgBIAEoCVIEbmFtZRIYCgdjdXJyZW50GAIgASgIUgdjdXJyZW50Eh'
    'QKBWxvY2FsGAMgASgIUgVsb2NhbBIWCgZyZW1vdGUYBCABKAhSBnJlbW90ZRIkCgN0aXAYBSAB'
    'KAsyEi5naXRoZWZ0LnYxLkNvbW1pdFIDdGlwEhQKBWFoZWFkGAYgASgFUgVhaGVhZBIWCgZiZW'
    'hpbmQYByABKAVSBmJlaGluZA==');

@$core.Deprecated('Use listBranchesResponseDescriptor instead')
const ListBranchesResponse$json = {
  '1': 'ListBranchesResponse',
  '2': [
    {
      '1': 'branches',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.githeft.v1.Branch',
      '10': 'branches'
    },
    {'1': 'fetch_error', '3': 2, '4': 1, '5': 9, '10': 'fetchError'},
  ],
};

/// Descriptor for `ListBranchesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBranchesResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0QnJhbmNoZXNSZXNwb25zZRIuCghicmFuY2hlcxgBIAMoCzISLmdpdGhlZnQudjEuQn'
    'JhbmNoUghicmFuY2hlcxIfCgtmZXRjaF9lcnJvchgCIAEoCVIKZmV0Y2hFcnJvcg==');

@$core.Deprecated('Use switchBranchRequestDescriptor instead')
const SwitchBranchRequest$json = {
  '1': 'SwitchBranchRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'create_missing', '3': 3, '4': 1, '5': 8, '10': 'createMissing'},
  ],
};

/// Descriptor for `SwitchBranchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List switchBranchRequestDescriptor = $convert.base64Decode(
    'ChNTd2l0Y2hCcmFuY2hSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBG5hbWUYAiABKAlSBG5hbWUSJQoOY3JlYXRlX21pc3NpbmcYAyABKAhSDWNyZWF0ZU1pc3Np'
    'bmc=');

@$core.Deprecated('Use switchBranchResponseDescriptor instead')
const SwitchBranchResponse$json = {
  '1': 'SwitchBranchResponse',
  '2': [
    {'1': 'paths', '3': 1, '4': 3, '5': 9, '10': 'paths'},
    {
      '1': 'status',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.SyncStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `SwitchBranchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List switchBranchResponseDescriptor = $convert.base64Decode(
    'ChRTd2l0Y2hCcmFuY2hSZXNwb25zZRIUCgVwYXRocxgBIAMoCVIFcGF0aHMSLgoGc3RhdHVzGA'
    'IgASgLMhYuZ2l0aGVmdC52MS5TeW5jU3RhdHVzUgZzdGF0dXM=');

@$core.Deprecated('Use mergeBranchRequestDescriptor instead')
const MergeBranchRequest$json = {
  '1': 'MergeBranchRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `MergeBranchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mergeBranchRequestDescriptor = $convert.base64Decode(
    'ChJNZXJnZUJyYW5jaFJlcXVlc3QSHwoLbm90ZWJvb2tfaWQYASABKAlSCm5vdGVib29rSWQSEg'
    'oEbmFtZRgCIAEoCVIEbmFtZQ==');

@$core.Deprecated('Use mergeBranchResponseDescriptor instead')
const MergeBranchResponse$json = {
  '1': 'MergeBranchResponse',
  '2': [
    {'1': 'changed_paths', '3': 1, '4': 3, '5': 9, '10': 'changedPaths'},
    {'1': 'conflicts', '3': 2, '4': 3, '5': 9, '10': 'conflicts'},
    {
      '1': 'status',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.SyncStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `MergeBranchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mergeBranchResponseDescriptor = $convert.base64Decode(
    'ChNNZXJnZUJyYW5jaFJlc3BvbnNlEiMKDWNoYW5nZWRfcGF0aHMYASADKAlSDGNoYW5nZWRQYX'
    'RocxIcCgljb25mbGljdHMYAiADKAlSCWNvbmZsaWN0cxIuCgZzdGF0dXMYAyABKAsyFi5naXRo'
    'ZWZ0LnYxLlN5bmNTdGF0dXNSBnN0YXR1cw==');

@$core.Deprecated('Use renameBranchRequestDescriptor instead')
const RenameBranchRequest$json = {
  '1': 'RenameBranchRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'new_name', '3': 3, '4': 1, '5': 9, '10': 'newName'},
    {'1': 'remote', '3': 4, '4': 1, '5': 8, '10': 'remote'},
  ],
};

/// Descriptor for `RenameBranchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameBranchRequestDescriptor = $convert.base64Decode(
    'ChNSZW5hbWVCcmFuY2hSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBG5hbWUYAiABKAlSBG5hbWUSGQoIbmV3X25hbWUYAyABKAlSB25ld05hbWUSFgoGcmVtb3Rl'
    'GAQgASgIUgZyZW1vdGU=');

@$core.Deprecated('Use renameBranchResponseDescriptor instead')
const RenameBranchResponse$json = {
  '1': 'RenameBranchResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.githeft.v1.SyncStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `RenameBranchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List renameBranchResponseDescriptor = $convert.base64Decode(
    'ChRSZW5hbWVCcmFuY2hSZXNwb25zZRIuCgZzdGF0dXMYASABKAsyFi5naXRoZWZ0LnYxLlN5bm'
    'NTdGF0dXNSBnN0YXR1cw==');

@$core.Deprecated('Use deleteBranchRequestDescriptor instead')
const DeleteBranchRequest$json = {
  '1': 'DeleteBranchRequest',
  '2': [
    {'1': 'notebook_id', '3': 1, '4': 1, '5': 9, '10': 'notebookId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'remote', '3': 3, '4': 1, '5': 8, '10': 'remote'},
  ],
};

/// Descriptor for `DeleteBranchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteBranchRequestDescriptor = $convert.base64Decode(
    'ChNEZWxldGVCcmFuY2hSZXF1ZXN0Eh8KC25vdGVib29rX2lkGAEgASgJUgpub3RlYm9va0lkEh'
    'IKBG5hbWUYAiABKAlSBG5hbWUSFgoGcmVtb3RlGAMgASgIUgZyZW1vdGU=');

@$core.Deprecated('Use deleteBranchResponseDescriptor instead')
const DeleteBranchResponse$json = {
  '1': 'DeleteBranchResponse',
};

/// Descriptor for `DeleteBranchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteBranchResponseDescriptor =
    $convert.base64Decode('ChREZWxldGVCcmFuY2hSZXNwb25zZQ==');
