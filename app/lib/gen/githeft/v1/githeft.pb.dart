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

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'githeft.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'githeft.pbenum.dart';

class Remote extends $pb.GeneratedMessage {
  factory Remote({
    $core.String? url,
    AuthType? authType,
    $core.String? sshKeyId,
    $core.String? username,
    $core.String? password,
    $core.bool? passwordStored,
    $core.String? branch,
  }) {
    final result = Remote._();
    if (url != null) result.url = url;
    if (authType != null) result.authType = authType;
    if (sshKeyId != null) result.sshKeyId = sshKeyId;
    if (username != null) result.username = username;
    if (password != null) result.password = password;
    if (passwordStored != null) result.passwordStored = passwordStored;
    if (branch != null) result.branch = branch;
    return result;
  }

  Remote._();

  factory Remote.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Remote()..mergeFromBuffer(data, registry);
  factory Remote.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Remote()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Remote',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Remote.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aE<AuthType>(2, _omitFieldNames ? '' : 'authType',
        enumValues: AuthType.values)
    ..aOS(3, _omitFieldNames ? '' : 'sshKeyId')
    ..aOS(4, _omitFieldNames ? '' : 'username')
    ..aOS(5, _omitFieldNames ? '' : 'password')
    ..aOB(6, _omitFieldNames ? '' : 'passwordStored')
    ..aOS(7, _omitFieldNames ? '' : 'branch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Remote clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Remote copyWith(void Function(Remote) updates) =>
      super.copyWith((message) => updates(message as Remote)) as Remote;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Remote() / Remote.new instead')
  static Remote create() => Remote._();
  static $pb.GeneratedMessage $_createMessage() => Remote._();
  @$core.override
  Remote createEmptyInstance() => Remote._();
  @$core.pragma('dart2js:noInline')
  static Remote getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Remote>(Remote.$_createMessage);
  static Remote? _defaultInstance;

  /// Clone URL: https://host/user/repo.git, git@host:user/repo.git,
  /// ssh://git@host:port/user/repo.git or file:///path.
  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  AuthType get authType => $_getN(1);
  @$pb.TagNumber(2)
  set authType(AuthType value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAuthType() => $_has(1);
  @$pb.TagNumber(2)
  void clearAuthType() => $_clearField(2);

  /// AUTH_TYPE_SSH: the key from GenerateSshKey or ImportSshKey.
  @$pb.TagNumber(3)
  $core.String get sshKeyId => $_getSZ(2);
  @$pb.TagNumber(3)
  set sshKeyId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSshKeyId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSshKeyId() => $_clearField(3);

  /// AUTH_TYPE_HTTPS: user name and password or access token. Responses
  /// never contain the password; password_stored tells whether one is stored.
  @$pb.TagNumber(4)
  $core.String get username => $_getSZ(3);
  @$pb.TagNumber(4)
  set username($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearUsername() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get password => $_getSZ(4);
  @$pb.TagNumber(5)
  set password($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPassword() => $_has(4);
  @$pb.TagNumber(5)
  void clearPassword() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get passwordStored => $_getBF(5);
  @$pb.TagNumber(6)
  set passwordStored($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPasswordStored() => $_has(5);
  @$pb.TagNumber(6)
  void clearPasswordStored() => $_clearField(6);

  /// Branch to clone; empty means the remote's default branch. Notebooks
  /// keep the branch they show here, and changing it switches to that branch
  /// (SwitchBranch, creating it when it does not exist).
  @$pb.TagNumber(7)
  $core.String get branch => $_getSZ(6);
  @$pb.TagNumber(7)
  set branch($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBranch() => $_has(6);
  @$pb.TagNumber(7)
  void clearBranch() => $_clearField(7);
}

class Author extends $pb.GeneratedMessage {
  factory Author({
    $core.String? name,
    $core.String? email,
  }) {
    final result = Author._();
    if (name != null) result.name = name;
    if (email != null) result.email = email;
    return result;
  }

  Author._();

  factory Author.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Author()..mergeFromBuffer(data, registry);
  factory Author.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Author()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Author',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Author.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Author clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Author copyWith(void Function(Author) updates) =>
      super.copyWith((message) => updates(message as Author)) as Author;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Author() / Author.new instead')
  static Author create() => Author._();
  static $pb.GeneratedMessage $_createMessage() => Author._();
  @$core.override
  Author createEmptyInstance() => Author._();
  @$core.pragma('dart2js:noInline')
  static Author getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Author>(Author.$_createMessage);
  static Author? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);
}

class Notebook extends $pb.GeneratedMessage {
  factory Notebook({
    $core.String? id,
    $core.String? name,
    $core.String? path,
    Remote? remote,
    Author? author,
    $core.bool? autoSync,
    NewNoteName? newNoteName,
    $core.String? defaultFolder,
    $core.Iterable<$core.String>? noteExtensions,
    TitleFrom? titleFrom,
    FrontMatter? frontMatter,
    $core.String? webUrl,
    $core.String? webName,
    $core.bool? settingsOnDevice,
    $core.bool? hasSharedSettings,
    $core.Iterable<Remote>? mirrors,
    $core.bool? squashCommits,
  }) {
    final result = Notebook._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (path != null) result.path = path;
    if (remote != null) result.remote = remote;
    if (author != null) result.author = author;
    if (autoSync != null) result.autoSync = autoSync;
    if (newNoteName != null) result.newNoteName = newNoteName;
    if (defaultFolder != null) result.defaultFolder = defaultFolder;
    if (noteExtensions != null) result.noteExtensions.addAll(noteExtensions);
    if (titleFrom != null) result.titleFrom = titleFrom;
    if (frontMatter != null) result.frontMatter = frontMatter;
    if (webUrl != null) result.webUrl = webUrl;
    if (webName != null) result.webName = webName;
    if (settingsOnDevice != null) result.settingsOnDevice = settingsOnDevice;
    if (hasSharedSettings != null) result.hasSharedSettings = hasSharedSettings;
    if (mirrors != null) result.mirrors.addAll(mirrors);
    if (squashCommits != null) result.squashCommits = squashCommits;
    return result;
  }

  Notebook._();

  factory Notebook.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Notebook()..mergeFromBuffer(data, registry);
  factory Notebook.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Notebook()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Notebook',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Notebook.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'path')
    ..aOM<Remote>(4, _omitFieldNames ? '' : 'remote',
        subBuilder: Remote.$_createMessage)
    ..aOM<Author>(5, _omitFieldNames ? '' : 'author',
        subBuilder: Author.$_createMessage)
    ..aOB(6, _omitFieldNames ? '' : 'autoSync')
    ..aE<NewNoteName>(7, _omitFieldNames ? '' : 'newNoteName',
        enumValues: NewNoteName.values)
    ..aOS(8, _omitFieldNames ? '' : 'defaultFolder')
    ..pPS(9, _omitFieldNames ? '' : 'noteExtensions')
    ..aE<TitleFrom>(10, _omitFieldNames ? '' : 'titleFrom',
        enumValues: TitleFrom.values)
    ..aOM<FrontMatter>(11, _omitFieldNames ? '' : 'frontMatter',
        subBuilder: FrontMatter.$_createMessage)
    ..aOS(12, _omitFieldNames ? '' : 'webUrl')
    ..aOS(13, _omitFieldNames ? '' : 'webName')
    ..aOB(14, _omitFieldNames ? '' : 'settingsOnDevice')
    ..aOB(15, _omitFieldNames ? '' : 'hasSharedSettings')
    ..pPM<Remote>(16, _omitFieldNames ? '' : 'mirrors',
        subBuilder: Remote.$_createMessage)
    ..aOB(17, _omitFieldNames ? '' : 'squashCommits')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Notebook clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Notebook copyWith(void Function(Notebook) updates) =>
      super.copyWith((message) => updates(message as Notebook)) as Notebook;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Notebook() / Notebook.new instead')
  static Notebook create() => Notebook._();
  static $pb.GeneratedMessage $_createMessage() => Notebook._();
  @$core.override
  Notebook createEmptyInstance() => Notebook._();
  @$core.pragma('dart2js:noInline')
  static Notebook getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Notebook>(Notebook.$_createMessage);
  static Notebook? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  /// Absolute path of the working tree.
  @$pb.TagNumber(3)
  $core.String get path => $_getSZ(2);
  @$pb.TagNumber(3)
  set path($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearPath() => $_clearField(3);

  /// Unset for a notebook that only lives on this device.
  @$pb.TagNumber(4)
  Remote get remote => $_getN(3);
  @$pb.TagNumber(4)
  set remote(Remote value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasRemote() => $_has(3);
  @$pb.TagNumber(4)
  void clearRemote() => $_clearField(4);
  @$pb.TagNumber(4)
  Remote ensureRemote() => $_ensure(3);

  @$pb.TagNumber(5)
  Author get author => $_getN(4);
  @$pb.TagNumber(5)
  set author(Author value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasAuthor() => $_has(4);
  @$pb.TagNumber(5)
  void clearAuthor() => $_clearField(5);
  @$pb.TagNumber(5)
  Author ensureAuthor() => $_ensure(4);

  /// Sync after every change and when the app starts.
  @$pb.TagNumber(6)
  $core.bool get autoSync => $_getBF(5);
  @$pb.TagNumber(6)
  set autoSync($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAutoSync() => $_has(5);
  @$pb.TagNumber(6)
  void clearAutoSync() => $_clearField(6);

  /// File name for new notes: NEW_NOTE_NAME_*.
  @$pb.TagNumber(7)
  NewNoteName get newNoteName => $_getN(6);
  @$pb.TagNumber(7)
  set newNoteName(NewNoteName value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasNewNoteName() => $_has(6);
  @$pb.TagNumber(7)
  void clearNewNoteName() => $_clearField(7);

  /// Folder new notes go into, relative to the notebook root.
  @$pb.TagNumber(8)
  $core.String get defaultFolder => $_getSZ(7);
  @$pb.TagNumber(8)
  set defaultFolder($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDefaultFolder() => $_has(7);
  @$pb.TagNumber(8)
  void clearDefaultFolder() => $_clearField(8);

  /// Extensions of the files that are notes, like ".md". Responses always
  /// have them; empty in a request means .md, .markdown and .txt. New notes
  /// get the first one.
  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get noteExtensions => $_getList(8);

  /// Where a note's title comes from.
  @$pb.TagNumber(10)
  TitleFrom get titleFrom => $_getN(9);
  @$pb.TagNumber(10)
  set titleFrom(TitleFrom value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasTitleFrom() => $_has(9);
  @$pb.TagNumber(10)
  void clearTitleFrom() => $_clearField(10);

  /// How the front matter of notes is written.
  @$pb.TagNumber(11)
  FrontMatter get frontMatter => $_getN(10);
  @$pb.TagNumber(11)
  set frontMatter(FrontMatter value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasFrontMatter() => $_has(10);
  @$pb.TagNumber(11)
  void clearFrontMatter() => $_clearField(11);
  @$pb.TagNumber(11)
  FrontMatter ensureFrontMatter() => $_ensure(10);

  /// The repository's page on its git host (GitHub, GitLab, Codeberg, …) and
  /// the host's name; empty when the remote is not on a known web host.
  @$pb.TagNumber(12)
  $core.String get webUrl => $_getSZ(11);
  @$pb.TagNumber(12)
  set webUrl($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasWebUrl() => $_has(11);
  @$pb.TagNumber(12)
  void clearWebUrl() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get webName => $_getSZ(12);
  @$pb.TagNumber(13)
  set webName($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasWebName() => $_has(12);
  @$pb.TagNumber(13)
  void clearWebName() => $_clearField(13);

  /// The note settings (new_note_name through front_matter) stay on this
  /// device. Otherwise they live in the .githeft.yaml in the notebook's root
  /// and apply on every device that syncs it. Either way, the .githeft.yaml
  /// of a folder can change them for the notes in it.
  @$pb.TagNumber(14)
  $core.bool get settingsOnDevice => $_getBF(13);
  @$pb.TagNumber(14)
  set settingsOnDevice($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasSettingsOnDevice() => $_has(13);
  @$pb.TagNumber(14)
  void clearSettingsOnDevice() => $_clearField(14);

  /// Responses: the notebook has a .githeft.yaml in its root.
  @$pb.TagNumber(15)
  $core.bool get hasSharedSettings => $_getBF(14);
  @$pb.TagNumber(15)
  set hasSharedSettings($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasHasSharedSettings() => $_has(14);
  @$pb.TagNumber(15)
  void clearHasSharedSettings() => $_clearField(15);

  /// Other remotes every sync also pushes to, as backups: copies of the
  /// notebook it does not fetch from. Their branch is unused.
  @$pb.TagNumber(16)
  $pb.PbList<Remote> get mirrors => $_getList(15);

  /// Before pushing, a sync makes the commits saved here since the last
  /// sync one commit (up to the last merge), so the history shows one
  /// change per sync rather than one per save. On unless switched off.
  @$pb.TagNumber(17)
  $core.bool get squashCommits => $_getBF(16);
  @$pb.TagNumber(17)
  set squashCommits($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasSquashCommits() => $_has(16);
  @$pb.TagNumber(17)
  void clearSquashCommits() => $_clearField(17);
}

class FrontMatter extends $pb.GeneratedMessage {
  factory FrontMatter({
    $core.bool? disabled,
    $core.String? createdKey,
    $core.String? modifiedKey,
    $core.String? tagsKey,
    DateFormat? dateFormat,
    $core.String? extra,
  }) {
    final result = FrontMatter._();
    if (disabled != null) result.disabled = disabled;
    if (createdKey != null) result.createdKey = createdKey;
    if (modifiedKey != null) result.modifiedKey = modifiedKey;
    if (tagsKey != null) result.tagsKey = tagsKey;
    if (dateFormat != null) result.dateFormat = dateFormat;
    if (extra != null) result.extra = extra;
    return result;
  }

  FrontMatter._();

  factory FrontMatter.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FrontMatter()..mergeFromBuffer(data, registry);
  factory FrontMatter.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FrontMatter()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FrontMatter',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: FrontMatter.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'disabled')
    ..aOS(2, _omitFieldNames ? '' : 'createdKey')
    ..aOS(3, _omitFieldNames ? '' : 'modifiedKey')
    ..aOS(4, _omitFieldNames ? '' : 'tagsKey')
    ..aE<DateFormat>(5, _omitFieldNames ? '' : 'dateFormat',
        enumValues: DateFormat.values)
    ..aOS(6, _omitFieldNames ? '' : 'extra')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FrontMatter clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FrontMatter copyWith(void Function(FrontMatter) updates) =>
      super.copyWith((message) => updates(message as FrontMatter))
          as FrontMatter;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FrontMatter() / FrontMatter.new instead')
  static FrontMatter create() => FrontMatter._();
  static $pb.GeneratedMessage $_createMessage() => FrontMatter._();
  @$core.override
  FrontMatter createEmptyInstance() => FrontMatter._();
  @$core.pragma('dart2js:noInline')
  static FrontMatter getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FrontMatter>(
          FrontMatter.$_createMessage);
  static FrontMatter? _defaultInstance;

  /// New notes get no front matter unless they have tags or a type.
  @$pb.TagNumber(1)
  $core.bool get disabled => $_getBF(0);
  @$pb.TagNumber(1)
  set disabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDisabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearDisabled() => $_clearField(1);

  /// Keys of the dates and tags; responses fill in the defaults created,
  /// modified and tags.
  @$pb.TagNumber(2)
  $core.String get createdKey => $_getSZ(1);
  @$pb.TagNumber(2)
  set createdKey($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCreatedKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearCreatedKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get modifiedKey => $_getSZ(2);
  @$pb.TagNumber(3)
  set modifiedKey($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasModifiedKey() => $_has(2);
  @$pb.TagNumber(3)
  void clearModifiedKey() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get tagsKey => $_getSZ(3);
  @$pb.TagNumber(4)
  set tagsKey($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTagsKey() => $_has(3);
  @$pb.TagNumber(4)
  void clearTagsKey() => $_clearField(4);

  /// How new notes get their dates. Notes keep the format they already use.
  @$pb.TagNumber(5)
  DateFormat get dateFormat => $_getN(4);
  @$pb.TagNumber(5)
  set dateFormat(DateFormat value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDateFormat() => $_has(4);
  @$pb.TagNumber(5)
  void clearDateFormat() => $_clearField(5);

  /// YAML lines every new note gets, like "author: me".
  @$pb.TagNumber(6)
  $core.String get extra => $_getSZ(5);
  @$pb.TagNumber(6)
  set extra($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasExtra() => $_has(5);
  @$pb.TagNumber(6)
  void clearExtra() => $_clearField(6);
}

class ListNotebooksRequest extends $pb.GeneratedMessage {
  factory ListNotebooksRequest() => ListNotebooksRequest._();

  ListNotebooksRequest._();

  factory ListNotebooksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotebooksRequest()..mergeFromBuffer(data, registry);
  factory ListNotebooksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotebooksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListNotebooksRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListNotebooksRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotebooksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotebooksRequest copyWith(void Function(ListNotebooksRequest) updates) =>
      super.copyWith((message) => updates(message as ListNotebooksRequest))
          as ListNotebooksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListNotebooksRequest() / ListNotebooksRequest.new instead')
  static ListNotebooksRequest create() => ListNotebooksRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListNotebooksRequest._();
  @$core.override
  ListNotebooksRequest createEmptyInstance() => ListNotebooksRequest._();
  @$core.pragma('dart2js:noInline')
  static ListNotebooksRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListNotebooksRequest>(
          ListNotebooksRequest.$_createMessage);
  static ListNotebooksRequest? _defaultInstance;
}

class ListNotebooksResponse extends $pb.GeneratedMessage {
  factory ListNotebooksResponse({
    $core.Iterable<Notebook>? notebooks,
  }) {
    final result = ListNotebooksResponse._();
    if (notebooks != null) result.notebooks.addAll(notebooks);
    return result;
  }

  ListNotebooksResponse._();

  factory ListNotebooksResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotebooksResponse()..mergeFromBuffer(data, registry);
  factory ListNotebooksResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotebooksResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListNotebooksResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListNotebooksResponse.$_createMessage)
    ..pPM<Notebook>(1, _omitFieldNames ? '' : 'notebooks',
        subBuilder: Notebook.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotebooksResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotebooksResponse copyWith(
          void Function(ListNotebooksResponse) updates) =>
      super.copyWith((message) => updates(message as ListNotebooksResponse))
          as ListNotebooksResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListNotebooksResponse() / ListNotebooksResponse.new instead')
  static ListNotebooksResponse create() => ListNotebooksResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListNotebooksResponse._();
  @$core.override
  ListNotebooksResponse createEmptyInstance() => ListNotebooksResponse._();
  @$core.pragma('dart2js:noInline')
  static ListNotebooksResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListNotebooksResponse>(
          ListNotebooksResponse.$_createMessage);
  static ListNotebooksResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Notebook> get notebooks => $_getList(0);
}

enum CreateNotebookRequest_Source { empty, cloneRemote, existingPath, notSet }

class CreateNotebookRequest extends $pb.GeneratedMessage {
  factory CreateNotebookRequest({
    $core.String? name,
    $core.bool? empty,
    Remote? cloneRemote,
    $core.String? existingPath,
    Author? author,
    Remote? remote,
    $core.String? targetPath,
    $core.int? cloneDepth,
  }) {
    final result = CreateNotebookRequest._();
    if (name != null) result.name = name;
    if (empty != null) result.empty = empty;
    if (cloneRemote != null) result.cloneRemote = cloneRemote;
    if (existingPath != null) result.existingPath = existingPath;
    if (author != null) result.author = author;
    if (remote != null) result.remote = remote;
    if (targetPath != null) result.targetPath = targetPath;
    if (cloneDepth != null) result.cloneDepth = cloneDepth;
    return result;
  }

  CreateNotebookRequest._();

  factory CreateNotebookRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateNotebookRequest()..mergeFromBuffer(data, registry);
  factory CreateNotebookRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateNotebookRequest()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, CreateNotebookRequest_Source>
      _CreateNotebookRequest_SourceByTag = {
    2: CreateNotebookRequest_Source.empty,
    3: CreateNotebookRequest_Source.cloneRemote,
    4: CreateNotebookRequest_Source.existingPath,
    0: CreateNotebookRequest_Source.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateNotebookRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CreateNotebookRequest.$_createMessage)
    ..oo(0, [2, 3, 4])
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOB(2, _omitFieldNames ? '' : 'empty')
    ..aOM<Remote>(3, _omitFieldNames ? '' : 'cloneRemote',
        subBuilder: Remote.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'existingPath')
    ..aOM<Author>(5, _omitFieldNames ? '' : 'author',
        subBuilder: Author.$_createMessage)
    ..aOM<Remote>(6, _omitFieldNames ? '' : 'remote',
        subBuilder: Remote.$_createMessage)
    ..aOS(7, _omitFieldNames ? '' : 'targetPath')
    ..aI(8, _omitFieldNames ? '' : 'cloneDepth')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateNotebookRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateNotebookRequest copyWith(
          void Function(CreateNotebookRequest) updates) =>
      super.copyWith((message) => updates(message as CreateNotebookRequest))
          as CreateNotebookRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateNotebookRequest() / CreateNotebookRequest.new instead')
  static CreateNotebookRequest create() => CreateNotebookRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateNotebookRequest._();
  @$core.override
  CreateNotebookRequest createEmptyInstance() => CreateNotebookRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateNotebookRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateNotebookRequest>(
          CreateNotebookRequest.$_createMessage);
  static CreateNotebookRequest? _defaultInstance;

  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  CreateNotebookRequest_Source whichSource() =>
      _CreateNotebookRequest_SourceByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  void clearSource() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  /// An empty repository in the app's storage, optionally with a remote to
  /// push to later.
  @$pb.TagNumber(2)
  $core.bool get empty => $_getBF(1);
  @$pb.TagNumber(2)
  set empty($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmpty() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmpty() => $_clearField(2);

  /// Clone this remote into the app's storage.
  @$pb.TagNumber(3)
  Remote get cloneRemote => $_getN(2);
  @$pb.TagNumber(3)
  set cloneRemote(Remote value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCloneRemote() => $_has(2);
  @$pb.TagNumber(3)
  void clearCloneRemote() => $_clearField(3);
  @$pb.TagNumber(3)
  Remote ensureCloneRemote() => $_ensure(2);

  /// Use an existing git working tree, e.g. in Android's shared storage
  /// (needs the all-files permission there).
  @$pb.TagNumber(4)
  $core.String get existingPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set existingPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExistingPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearExistingPath() => $_clearField(4);

  @$pb.TagNumber(5)
  Author get author => $_getN(4);
  @$pb.TagNumber(5)
  set author(Author value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasAuthor() => $_has(4);
  @$pb.TagNumber(5)
  void clearAuthor() => $_clearField(5);
  @$pb.TagNumber(5)
  Author ensureAuthor() => $_ensure(4);

  /// Remote for an empty notebook.
  @$pb.TagNumber(6)
  Remote get remote => $_getN(5);
  @$pb.TagNumber(6)
  set remote(Remote value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasRemote() => $_has(5);
  @$pb.TagNumber(6)
  void clearRemote() => $_clearField(6);
  @$pb.TagNumber(6)
  Remote ensureRemote() => $_ensure(5);

  /// For empty and cloned notebooks: put the working tree here instead of the
  /// app's storage, e.g. /storage/emulated/0/Documents/Notes. It must not
  /// exist yet or be empty.
  @$pb.TagNumber(7)
  $core.String get targetPath => $_getSZ(6);
  @$pb.TagNumber(7)
  set targetPath($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTargetPath() => $_has(6);
  @$pb.TagNumber(7)
  void clearTargetPath() => $_clearField(7);

  /// For cloned notebooks: only this many of the latest commits, for big
  /// repositories; 0 for the whole history. FetchHistory brings older ones.
  @$pb.TagNumber(8)
  $core.int get cloneDepth => $_getIZ(7);
  @$pb.TagNumber(8)
  set cloneDepth($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCloneDepth() => $_has(7);
  @$pb.TagNumber(8)
  void clearCloneDepth() => $_clearField(8);
}

class UpdateNotebookRequest extends $pb.GeneratedMessage {
  factory UpdateNotebookRequest({
    Notebook? notebook,
    $core.bool? replaceSharedSettings,
  }) {
    final result = UpdateNotebookRequest._();
    if (notebook != null) result.notebook = notebook;
    if (replaceSharedSettings != null)
      result.replaceSharedSettings = replaceSharedSettings;
    return result;
  }

  UpdateNotebookRequest._();

  factory UpdateNotebookRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateNotebookRequest()..mergeFromBuffer(data, registry);
  factory UpdateNotebookRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateNotebookRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateNotebookRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: UpdateNotebookRequest.$_createMessage)
    ..aOM<Notebook>(1, _omitFieldNames ? '' : 'notebook',
        subBuilder: Notebook.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'replaceSharedSettings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateNotebookRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateNotebookRequest copyWith(
          void Function(UpdateNotebookRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateNotebookRequest))
          as UpdateNotebookRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateNotebookRequest() / UpdateNotebookRequest.new instead')
  static UpdateNotebookRequest create() => UpdateNotebookRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateNotebookRequest._();
  @$core.override
  UpdateNotebookRequest createEmptyInstance() => UpdateNotebookRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateNotebookRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateNotebookRequest>(
          UpdateNotebookRequest.$_createMessage);
  static UpdateNotebookRequest? _defaultInstance;

  /// Fields of notebook replace the stored ones, except that an empty
  /// remote.password keeps the stored password.
  @$pb.TagNumber(1)
  Notebook get notebook => $_getN(0);
  @$pb.TagNumber(1)
  set notebook(Notebook value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebook() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebook() => $_clearField(1);
  @$pb.TagNumber(1)
  Notebook ensureNotebook() => $_ensure(0);

  /// When notebook stops keeping its note settings on this device and the
  /// notebook already has settings: true replaces them with those of the
  /// request, false takes the notebook's.
  @$pb.TagNumber(2)
  $core.bool get replaceSharedSettings => $_getBF(1);
  @$pb.TagNumber(2)
  set replaceSharedSettings($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReplaceSharedSettings() => $_has(1);
  @$pb.TagNumber(2)
  void clearReplaceSharedSettings() => $_clearField(2);
}

class DeleteNotebookRequest extends $pb.GeneratedMessage {
  factory DeleteNotebookRequest({
    $core.String? id,
    $core.bool? deleteFiles,
  }) {
    final result = DeleteNotebookRequest._();
    if (id != null) result.id = id;
    if (deleteFiles != null) result.deleteFiles = deleteFiles;
    return result;
  }

  DeleteNotebookRequest._();

  factory DeleteNotebookRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNotebookRequest()..mergeFromBuffer(data, registry);
  factory DeleteNotebookRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNotebookRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteNotebookRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteNotebookRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'deleteFiles')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNotebookRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNotebookRequest copyWith(
          void Function(DeleteNotebookRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteNotebookRequest))
          as DeleteNotebookRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteNotebookRequest() / DeleteNotebookRequest.new instead')
  static DeleteNotebookRequest create() => DeleteNotebookRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteNotebookRequest._();
  @$core.override
  DeleteNotebookRequest createEmptyInstance() => DeleteNotebookRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteNotebookRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteNotebookRequest>(
          DeleteNotebookRequest.$_createMessage);
  static DeleteNotebookRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Also delete the working tree. Only done for notebooks in the app's own
  /// storage; an existing folder that was opened is never deleted.
  @$pb.TagNumber(2)
  $core.bool get deleteFiles => $_getBF(1);
  @$pb.TagNumber(2)
  set deleteFiles($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeleteFiles() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeleteFiles() => $_clearField(2);
}

class DeleteNotebookResponse extends $pb.GeneratedMessage {
  factory DeleteNotebookResponse() => DeleteNotebookResponse._();

  DeleteNotebookResponse._();

  factory DeleteNotebookResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNotebookResponse()..mergeFromBuffer(data, registry);
  factory DeleteNotebookResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNotebookResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteNotebookResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteNotebookResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNotebookResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNotebookResponse copyWith(
          void Function(DeleteNotebookResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteNotebookResponse))
          as DeleteNotebookResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteNotebookResponse() / DeleteNotebookResponse.new instead')
  static DeleteNotebookResponse create() => DeleteNotebookResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteNotebookResponse._();
  @$core.override
  DeleteNotebookResponse createEmptyInstance() => DeleteNotebookResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteNotebookResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteNotebookResponse>(
          DeleteNotebookResponse.$_createMessage);
  static DeleteNotebookResponse? _defaultInstance;
}

class SshKey extends $pb.GeneratedMessage {
  factory SshKey({
    $core.String? id,
    SshKeyType? type,
    $core.String? publicKey,
    $core.String? fingerprint,
    $core.String? name,
  }) {
    final result = SshKey._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (publicKey != null) result.publicKey = publicKey;
    if (fingerprint != null) result.fingerprint = fingerprint;
    if (name != null) result.name = name;
    return result;
  }

  SshKey._();

  factory SshKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SshKey()..mergeFromBuffer(data, registry);
  factory SshKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SshKey()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SshKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SshKey.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aE<SshKeyType>(2, _omitFieldNames ? '' : 'type',
        enumValues: SshKeyType.values)
    ..aOS(3, _omitFieldNames ? '' : 'publicKey')
    ..aOS(4, _omitFieldNames ? '' : 'fingerprint')
    ..aOS(5, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SshKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SshKey copyWith(void Function(SshKey) updates) =>
      super.copyWith((message) => updates(message as SshKey)) as SshKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SshKey() / SshKey.new instead')
  static SshKey create() => SshKey._();
  static $pb.GeneratedMessage $_createMessage() => SshKey._();
  @$core.override
  SshKey createEmptyInstance() => SshKey._();
  @$core.pragma('dart2js:noInline')
  static SshKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SshKey>(SshKey.$_createMessage);
  static SshKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  SshKeyType get type => $_getN(1);
  @$pb.TagNumber(2)
  set type(SshKeyType value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  /// OpenSSH authorized_keys line, to add as a deploy key on the git host.
  @$pb.TagNumber(3)
  $core.String get publicKey => $_getSZ(2);
  @$pb.TagNumber(3)
  set publicKey($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPublicKey() => $_has(2);
  @$pb.TagNumber(3)
  void clearPublicKey() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get fingerprint => $_getSZ(3);
  @$pb.TagNumber(4)
  set fingerprint($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFingerprint() => $_has(3);
  @$pb.TagNumber(4)
  void clearFingerprint() => $_clearField(4);

  /// The comment of the public key, e.g. "githeft@Android"; may be empty.
  @$pb.TagNumber(5)
  $core.String get name => $_getSZ(4);
  @$pb.TagNumber(5)
  set name($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasName() => $_has(4);
  @$pb.TagNumber(5)
  void clearName() => $_clearField(5);
}

class GenerateSshKeyRequest extends $pb.GeneratedMessage {
  factory GenerateSshKeyRequest({
    SshKeyType? type,
    $core.String? comment,
  }) {
    final result = GenerateSshKeyRequest._();
    if (type != null) result.type = type;
    if (comment != null) result.comment = comment;
    return result;
  }

  GenerateSshKeyRequest._();

  factory GenerateSshKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GenerateSshKeyRequest()..mergeFromBuffer(data, registry);
  factory GenerateSshKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GenerateSshKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GenerateSshKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GenerateSshKeyRequest.$_createMessage)
    ..aE<SshKeyType>(1, _omitFieldNames ? '' : 'type',
        enumValues: SshKeyType.values)
    ..aOS(2, _omitFieldNames ? '' : 'comment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GenerateSshKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GenerateSshKeyRequest copyWith(
          void Function(GenerateSshKeyRequest) updates) =>
      super.copyWith((message) => updates(message as GenerateSshKeyRequest))
          as GenerateSshKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GenerateSshKeyRequest() / GenerateSshKeyRequest.new instead')
  static GenerateSshKeyRequest create() => GenerateSshKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => GenerateSshKeyRequest._();
  @$core.override
  GenerateSshKeyRequest createEmptyInstance() => GenerateSshKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static GenerateSshKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GenerateSshKeyRequest>(
          GenerateSshKeyRequest.$_createMessage);
  static GenerateSshKeyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  SshKeyType get type => $_getN(0);
  @$pb.TagNumber(1)
  set type(SshKeyType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  /// Ends up as the comment of the public key, e.g. "githeft@phone".
  @$pb.TagNumber(2)
  $core.String get comment => $_getSZ(1);
  @$pb.TagNumber(2)
  set comment($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasComment() => $_has(1);
  @$pb.TagNumber(2)
  void clearComment() => $_clearField(2);
}

class ImportSshKeyRequest extends $pb.GeneratedMessage {
  factory ImportSshKeyRequest({
    $core.String? privateKey,
    $core.String? passphrase,
    $core.String? name,
  }) {
    final result = ImportSshKeyRequest._();
    if (privateKey != null) result.privateKey = privateKey;
    if (passphrase != null) result.passphrase = passphrase;
    if (name != null) result.name = name;
    return result;
  }

  ImportSshKeyRequest._();

  factory ImportSshKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportSshKeyRequest()..mergeFromBuffer(data, registry);
  factory ImportSshKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportSshKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportSshKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ImportSshKeyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'privateKey')
    ..aOS(2, _omitFieldNames ? '' : 'passphrase')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportSshKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportSshKeyRequest copyWith(void Function(ImportSshKeyRequest) updates) =>
      super.copyWith((message) => updates(message as ImportSshKeyRequest))
          as ImportSshKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ImportSshKeyRequest() / ImportSshKeyRequest.new instead')
  static ImportSshKeyRequest create() => ImportSshKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => ImportSshKeyRequest._();
  @$core.override
  ImportSshKeyRequest createEmptyInstance() => ImportSshKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportSshKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportSshKeyRequest>(
          ImportSshKeyRequest.$_createMessage);
  static ImportSshKeyRequest? _defaultInstance;

  /// PEM or OpenSSH private key.
  @$pb.TagNumber(1)
  $core.String get privateKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set privateKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPrivateKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearPrivateKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get passphrase => $_getSZ(1);
  @$pb.TagNumber(2)
  set passphrase($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassphrase() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassphrase() => $_clearField(2);

  /// The key's name; a key already stored is returned as it is.
  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);
}

class GetSshKeyRequest extends $pb.GeneratedMessage {
  factory GetSshKeyRequest({
    $core.String? id,
  }) {
    final result = GetSshKeyRequest._();
    if (id != null) result.id = id;
    return result;
  }

  GetSshKeyRequest._();

  factory GetSshKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSshKeyRequest()..mergeFromBuffer(data, registry);
  factory GetSshKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSshKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSshKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetSshKeyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSshKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSshKeyRequest copyWith(void Function(GetSshKeyRequest) updates) =>
      super.copyWith((message) => updates(message as GetSshKeyRequest))
          as GetSshKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetSshKeyRequest() / GetSshKeyRequest.new instead')
  static GetSshKeyRequest create() => GetSshKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSshKeyRequest._();
  @$core.override
  GetSshKeyRequest createEmptyInstance() => GetSshKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSshKeyRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetSshKeyRequest>(
          GetSshKeyRequest.$_createMessage);
  static GetSshKeyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ListSshKeysRequest extends $pb.GeneratedMessage {
  factory ListSshKeysRequest() => ListSshKeysRequest._();

  ListSshKeysRequest._();

  factory ListSshKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSshKeysRequest()..mergeFromBuffer(data, registry);
  factory ListSshKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSshKeysRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSshKeysRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListSshKeysRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSshKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSshKeysRequest copyWith(void Function(ListSshKeysRequest) updates) =>
      super.copyWith((message) => updates(message as ListSshKeysRequest))
          as ListSshKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListSshKeysRequest() / ListSshKeysRequest.new instead')
  static ListSshKeysRequest create() => ListSshKeysRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListSshKeysRequest._();
  @$core.override
  ListSshKeysRequest createEmptyInstance() => ListSshKeysRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSshKeysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSshKeysRequest>(
          ListSshKeysRequest.$_createMessage);
  static ListSshKeysRequest? _defaultInstance;
}

class ListSshKeysResponse extends $pb.GeneratedMessage {
  factory ListSshKeysResponse({
    $core.Iterable<SshKey>? keys,
  }) {
    final result = ListSshKeysResponse._();
    if (keys != null) result.keys.addAll(keys);
    return result;
  }

  ListSshKeysResponse._();

  factory ListSshKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSshKeysResponse()..mergeFromBuffer(data, registry);
  factory ListSshKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSshKeysResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSshKeysResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListSshKeysResponse.$_createMessage)
    ..pPM<SshKey>(1, _omitFieldNames ? '' : 'keys',
        subBuilder: SshKey.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSshKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSshKeysResponse copyWith(void Function(ListSshKeysResponse) updates) =>
      super.copyWith((message) => updates(message as ListSshKeysResponse))
          as ListSshKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListSshKeysResponse() / ListSshKeysResponse.new instead')
  static ListSshKeysResponse create() => ListSshKeysResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListSshKeysResponse._();
  @$core.override
  ListSshKeysResponse createEmptyInstance() => ListSshKeysResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSshKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSshKeysResponse>(
          ListSshKeysResponse.$_createMessage);
  static ListSshKeysResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SshKey> get keys => $_getList(0);
}

class RenameSshKeyRequest extends $pb.GeneratedMessage {
  factory RenameSshKeyRequest({
    $core.String? id,
    $core.String? name,
  }) {
    final result = RenameSshKeyRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  RenameSshKeyRequest._();

  factory RenameSshKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameSshKeyRequest()..mergeFromBuffer(data, registry);
  factory RenameSshKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameSshKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameSshKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameSshKeyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameSshKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameSshKeyRequest copyWith(void Function(RenameSshKeyRequest) updates) =>
      super.copyWith((message) => updates(message as RenameSshKeyRequest))
          as RenameSshKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RenameSshKeyRequest() / RenameSshKeyRequest.new instead')
  static RenameSshKeyRequest create() => RenameSshKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameSshKeyRequest._();
  @$core.override
  RenameSshKeyRequest createEmptyInstance() => RenameSshKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameSshKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameSshKeyRequest>(
          RenameSshKeyRequest.$_createMessage);
  static RenameSshKeyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

class DeleteSshKeyRequest extends $pb.GeneratedMessage {
  factory DeleteSshKeyRequest({
    $core.String? id,
  }) {
    final result = DeleteSshKeyRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteSshKeyRequest._();

  factory DeleteSshKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteSshKeyRequest()..mergeFromBuffer(data, registry);
  factory DeleteSshKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteSshKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteSshKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteSshKeyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteSshKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteSshKeyRequest copyWith(void Function(DeleteSshKeyRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteSshKeyRequest))
          as DeleteSshKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeleteSshKeyRequest() / DeleteSshKeyRequest.new instead')
  static DeleteSshKeyRequest create() => DeleteSshKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteSshKeyRequest._();
  @$core.override
  DeleteSshKeyRequest createEmptyInstance() => DeleteSshKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteSshKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteSshKeyRequest>(
          DeleteSshKeyRequest.$_createMessage);
  static DeleteSshKeyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteSshKeyResponse extends $pb.GeneratedMessage {
  factory DeleteSshKeyResponse() => DeleteSshKeyResponse._();

  DeleteSshKeyResponse._();

  factory DeleteSshKeyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteSshKeyResponse()..mergeFromBuffer(data, registry);
  factory DeleteSshKeyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteSshKeyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteSshKeyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteSshKeyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteSshKeyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteSshKeyResponse copyWith(void Function(DeleteSshKeyResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteSshKeyResponse))
          as DeleteSshKeyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteSshKeyResponse() / DeleteSshKeyResponse.new instead')
  static DeleteSshKeyResponse create() => DeleteSshKeyResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteSshKeyResponse._();
  @$core.override
  DeleteSshKeyResponse createEmptyInstance() => DeleteSshKeyResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteSshKeyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteSshKeyResponse>(
          DeleteSshKeyResponse.$_createMessage);
  static DeleteSshKeyResponse? _defaultInstance;
}

class ListHostKeysRequest extends $pb.GeneratedMessage {
  factory ListHostKeysRequest() => ListHostKeysRequest._();

  ListHostKeysRequest._();

  factory ListHostKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHostKeysRequest()..mergeFromBuffer(data, registry);
  factory ListHostKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHostKeysRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListHostKeysRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListHostKeysRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHostKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHostKeysRequest copyWith(void Function(ListHostKeysRequest) updates) =>
      super.copyWith((message) => updates(message as ListHostKeysRequest))
          as ListHostKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListHostKeysRequest() / ListHostKeysRequest.new instead')
  static ListHostKeysRequest create() => ListHostKeysRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListHostKeysRequest._();
  @$core.override
  ListHostKeysRequest createEmptyInstance() => ListHostKeysRequest._();
  @$core.pragma('dart2js:noInline')
  static ListHostKeysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListHostKeysRequest>(
          ListHostKeysRequest.$_createMessage);
  static ListHostKeysRequest? _defaultInstance;
}

class HostKey extends $pb.GeneratedMessage {
  factory HostKey({
    $core.String? host,
    $core.String? type,
    $core.String? fingerprint,
  }) {
    final result = HostKey._();
    if (host != null) result.host = host;
    if (type != null) result.type = type;
    if (fingerprint != null) result.fingerprint = fingerprint;
    return result;
  }

  HostKey._();

  factory HostKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostKey()..mergeFromBuffer(data, registry);
  factory HostKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostKey()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostKey.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'host')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'fingerprint')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostKey copyWith(void Function(HostKey) updates) =>
      super.copyWith((message) => updates(message as HostKey)) as HostKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HostKey() / HostKey.new instead')
  static HostKey create() => HostKey._();
  static $pb.GeneratedMessage $_createMessage() => HostKey._();
  @$core.override
  HostKey createEmptyInstance() => HostKey._();
  @$core.pragma('dart2js:noInline')
  static HostKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostKey>(HostKey.$_createMessage);
  static HostKey? _defaultInstance;

  /// As known_hosts has it: example.com, or [example.com]:2222 for another
  /// port; ForgetHostKey takes it.
  @$pb.TagNumber(1)
  $core.String get host => $_getSZ(0);
  @$pb.TagNumber(1)
  set host($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHost() => $_has(0);
  @$pb.TagNumber(1)
  void clearHost() => $_clearField(1);

  /// ssh-ed25519, ssh-rsa, …
  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get fingerprint => $_getSZ(2);
  @$pb.TagNumber(3)
  set fingerprint($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFingerprint() => $_has(2);
  @$pb.TagNumber(3)
  void clearFingerprint() => $_clearField(3);
}

class ListHostKeysResponse extends $pb.GeneratedMessage {
  factory ListHostKeysResponse({
    $core.Iterable<HostKey>? keys,
  }) {
    final result = ListHostKeysResponse._();
    if (keys != null) result.keys.addAll(keys);
    return result;
  }

  ListHostKeysResponse._();

  factory ListHostKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHostKeysResponse()..mergeFromBuffer(data, registry);
  factory ListHostKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListHostKeysResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListHostKeysResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListHostKeysResponse.$_createMessage)
    ..pPM<HostKey>(1, _omitFieldNames ? '' : 'keys',
        subBuilder: HostKey.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHostKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListHostKeysResponse copyWith(void Function(ListHostKeysResponse) updates) =>
      super.copyWith((message) => updates(message as ListHostKeysResponse))
          as ListHostKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListHostKeysResponse() / ListHostKeysResponse.new instead')
  static ListHostKeysResponse create() => ListHostKeysResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListHostKeysResponse._();
  @$core.override
  ListHostKeysResponse createEmptyInstance() => ListHostKeysResponse._();
  @$core.pragma('dart2js:noInline')
  static ListHostKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListHostKeysResponse>(
          ListHostKeysResponse.$_createMessage);
  static ListHostKeysResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<HostKey> get keys => $_getList(0);
}

class TestRemoteRequest extends $pb.GeneratedMessage {
  factory TestRemoteRequest({
    Remote? remote,
    $core.String? notebookId,
  }) {
    final result = TestRemoteRequest._();
    if (remote != null) result.remote = remote;
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  TestRemoteRequest._();

  factory TestRemoteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRemoteRequest()..mergeFromBuffer(data, registry);
  factory TestRemoteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRemoteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestRemoteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: TestRemoteRequest.$_createMessage)
    ..aOM<Remote>(1, _omitFieldNames ? '' : 'remote',
        subBuilder: Remote.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRemoteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRemoteRequest copyWith(void Function(TestRemoteRequest) updates) =>
      super.copyWith((message) => updates(message as TestRemoteRequest))
          as TestRemoteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestRemoteRequest() / TestRemoteRequest.new instead')
  static TestRemoteRequest create() => TestRemoteRequest._();
  static $pb.GeneratedMessage $_createMessage() => TestRemoteRequest._();
  @$core.override
  TestRemoteRequest createEmptyInstance() => TestRemoteRequest._();
  @$core.pragma('dart2js:noInline')
  static TestRemoteRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TestRemoteRequest>(
          TestRemoteRequest.$_createMessage);
  static TestRemoteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Remote get remote => $_getN(0);
  @$pb.TagNumber(1)
  set remote(Remote value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRemote() => $_has(0);
  @$pb.TagNumber(1)
  void clearRemote() => $_clearField(1);
  @$pb.TagNumber(1)
  Remote ensureRemote() => $_ensure(0);

  /// Notebook whose stored password to use when remote.password is empty.
  @$pb.TagNumber(2)
  $core.String get notebookId => $_getSZ(1);
  @$pb.TagNumber(2)
  set notebookId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNotebookId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNotebookId() => $_clearField(2);
}

class TestRemoteResponse extends $pb.GeneratedMessage {
  factory TestRemoteResponse({
    $core.Iterable<$core.String>? branches,
    $core.String? defaultBranch,
  }) {
    final result = TestRemoteResponse._();
    if (branches != null) result.branches.addAll(branches);
    if (defaultBranch != null) result.defaultBranch = defaultBranch;
    return result;
  }

  TestRemoteResponse._();

  factory TestRemoteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRemoteResponse()..mergeFromBuffer(data, registry);
  factory TestRemoteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestRemoteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestRemoteResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: TestRemoteResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'branches')
    ..aOS(2, _omitFieldNames ? '' : 'defaultBranch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRemoteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestRemoteResponse copyWith(void Function(TestRemoteResponse) updates) =>
      super.copyWith((message) => updates(message as TestRemoteResponse))
          as TestRemoteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestRemoteResponse() / TestRemoteResponse.new instead')
  static TestRemoteResponse create() => TestRemoteResponse._();
  static $pb.GeneratedMessage $_createMessage() => TestRemoteResponse._();
  @$core.override
  TestRemoteResponse createEmptyInstance() => TestRemoteResponse._();
  @$core.pragma('dart2js:noInline')
  static TestRemoteResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestRemoteResponse>(
          TestRemoteResponse.$_createMessage);
  static TestRemoteResponse? _defaultInstance;

  /// Branches on the remote; empty for an empty repository.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get branches => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get defaultBranch => $_getSZ(1);
  @$pb.TagNumber(2)
  set defaultBranch($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDefaultBranch() => $_has(1);
  @$pb.TagNumber(2)
  void clearDefaultBranch() => $_clearField(2);
}

class ForgetHostKeyRequest extends $pb.GeneratedMessage {
  factory ForgetHostKeyRequest({
    $core.String? host,
  }) {
    final result = ForgetHostKeyRequest._();
    if (host != null) result.host = host;
    return result;
  }

  ForgetHostKeyRequest._();

  factory ForgetHostKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ForgetHostKeyRequest()..mergeFromBuffer(data, registry);
  factory ForgetHostKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ForgetHostKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ForgetHostKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ForgetHostKeyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'host')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ForgetHostKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ForgetHostKeyRequest copyWith(void Function(ForgetHostKeyRequest) updates) =>
      super.copyWith((message) => updates(message as ForgetHostKeyRequest))
          as ForgetHostKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ForgetHostKeyRequest() / ForgetHostKeyRequest.new instead')
  static ForgetHostKeyRequest create() => ForgetHostKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => ForgetHostKeyRequest._();
  @$core.override
  ForgetHostKeyRequest createEmptyInstance() => ForgetHostKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static ForgetHostKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ForgetHostKeyRequest>(
          ForgetHostKeyRequest.$_createMessage);
  static ForgetHostKeyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get host => $_getSZ(0);
  @$pb.TagNumber(1)
  set host($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHost() => $_has(0);
  @$pb.TagNumber(1)
  void clearHost() => $_clearField(1);
}

class ForgetHostKeyResponse extends $pb.GeneratedMessage {
  factory ForgetHostKeyResponse() => ForgetHostKeyResponse._();

  ForgetHostKeyResponse._();

  factory ForgetHostKeyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ForgetHostKeyResponse()..mergeFromBuffer(data, registry);
  factory ForgetHostKeyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ForgetHostKeyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ForgetHostKeyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ForgetHostKeyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ForgetHostKeyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ForgetHostKeyResponse copyWith(
          void Function(ForgetHostKeyResponse) updates) =>
      super.copyWith((message) => updates(message as ForgetHostKeyResponse))
          as ForgetHostKeyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ForgetHostKeyResponse() / ForgetHostKeyResponse.new instead')
  static ForgetHostKeyResponse create() => ForgetHostKeyResponse._();
  static $pb.GeneratedMessage $_createMessage() => ForgetHostKeyResponse._();
  @$core.override
  ForgetHostKeyResponse createEmptyInstance() => ForgetHostKeyResponse._();
  @$core.pragma('dart2js:noInline')
  static ForgetHostKeyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ForgetHostKeyResponse>(
          ForgetHostKeyResponse.$_createMessage);
  static ForgetHostKeyResponse? _defaultInstance;
}

class NoteSummary extends $pb.GeneratedMessage {
  factory NoteSummary({
    $core.String? path,
    $core.String? title,
    $core.String? excerpt,
    $core.Iterable<$core.String>? tags,
    $fixnum.Int64? created,
    $fixnum.Int64? modified,
    $core.bool? conflict,
    $core.bool? pinned,
    NoteType? type,
    $core.bool? archived,
    $core.String? color,
    Reminder? reminder,
    $core.bool? ignored,
  }) {
    final result = NoteSummary._();
    if (path != null) result.path = path;
    if (title != null) result.title = title;
    if (excerpt != null) result.excerpt = excerpt;
    if (tags != null) result.tags.addAll(tags);
    if (created != null) result.created = created;
    if (modified != null) result.modified = modified;
    if (conflict != null) result.conflict = conflict;
    if (pinned != null) result.pinned = pinned;
    if (type != null) result.type = type;
    if (archived != null) result.archived = archived;
    if (color != null) result.color = color;
    if (reminder != null) result.reminder = reminder;
    if (ignored != null) result.ignored = ignored;
    return result;
  }

  NoteSummary._();

  factory NoteSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoteSummary()..mergeFromBuffer(data, registry);
  factory NoteSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoteSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoteSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: NoteSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..pPS(4, _omitFieldNames ? '' : 'tags')
    ..aInt64(5, _omitFieldNames ? '' : 'created')
    ..aInt64(6, _omitFieldNames ? '' : 'modified')
    ..aOB(7, _omitFieldNames ? '' : 'conflict')
    ..aOB(8, _omitFieldNames ? '' : 'pinned')
    ..aE<NoteType>(9, _omitFieldNames ? '' : 'type',
        enumValues: NoteType.values)
    ..aOB(10, _omitFieldNames ? '' : 'archived')
    ..aOS(11, _omitFieldNames ? '' : 'color')
    ..aOM<Reminder>(12, _omitFieldNames ? '' : 'reminder',
        subBuilder: Reminder.$_createMessage)
    ..aOB(13, _omitFieldNames ? '' : 'ignored')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoteSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoteSummary copyWith(void Function(NoteSummary) updates) =>
      super.copyWith((message) => updates(message as NoteSummary))
          as NoteSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NoteSummary() / NoteSummary.new instead')
  static NoteSummary create() => NoteSummary._();
  static $pb.GeneratedMessage $_createMessage() => NoteSummary._();
  @$core.override
  NoteSummary createEmptyInstance() => NoteSummary._();
  @$core.pragma('dart2js:noInline')
  static NoteSummary getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NoteSummary>(
          NoteSummary.$_createMessage);
  static NoteSummary? _defaultInstance;

  /// Path relative to the notebook root, with forward slashes.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  /// Start of the body, for the list.
  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get tags => $_getList(3);

  /// Unix seconds, from the front matter or else the file's modification time.
  @$pb.TagNumber(5)
  $fixnum.Int64 get created => $_getI64(4);
  @$pb.TagNumber(5)
  set created($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreated() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreated() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get modified => $_getI64(5);
  @$pb.TagNumber(6)
  set modified($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasModified() => $_has(5);
  @$pb.TagNumber(6)
  void clearModified() => $_clearField(6);

  /// The file still has git conflict markers or is a conflict copy.
  @$pb.TagNumber(7)
  $core.bool get conflict => $_getBF(6);
  @$pb.TagNumber(7)
  set conflict($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasConflict() => $_has(6);
  @$pb.TagNumber(7)
  void clearConflict() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get pinned => $_getBF(7);
  @$pb.TagNumber(8)
  set pinned($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPinned() => $_has(7);
  @$pb.TagNumber(8)
  void clearPinned() => $_clearField(8);

  @$pb.TagNumber(9)
  NoteType get type => $_getN(8);
  @$pb.TagNumber(9)
  set type(NoteType value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasType() => $_has(8);
  @$pb.TagNumber(9)
  void clearType() => $_clearField(9);

  /// Archived notes are kept out of the way (front matter "archived: true").
  @$pb.TagNumber(10)
  $core.bool get archived => $_getBF(9);
  @$pb.TagNumber(10)
  set archived($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasArchived() => $_has(9);
  @$pb.TagNumber(10)
  void clearArchived() => $_clearField(10);

  /// The note's colour (front matter "color"), one of the names of
  /// NOTE_COLORS in the app; empty for none.
  @$pb.TagNumber(11)
  $core.String get color => $_getSZ(10);
  @$pb.TagNumber(11)
  set color($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasColor() => $_has(10);
  @$pb.TagNumber(11)
  void clearColor() => $_clearField(11);

  /// When the note reminds (front matter "remind"); unset for none or a
  /// date that cannot be read.
  @$pb.TagNumber(12)
  Reminder get reminder => $_getN(11);
  @$pb.TagNumber(12)
  set reminder(Reminder value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasReminder() => $_has(11);
  @$pb.TagNumber(12)
  void clearReminder() => $_clearField(12);
  @$pb.TagNumber(12)
  Reminder ensureReminder() => $_ensure(11);

  /// A .gitignore ignores it, so it does not sync; listed only with hidden
  /// files.
  @$pb.TagNumber(13)
  $core.bool get ignored => $_getBF(12);
  @$pb.TagNumber(13)
  set ignored($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasIgnored() => $_has(12);
  @$pb.TagNumber(13)
  void clearIgnored() => $_clearField(13);
}

/// A note's reminder, front matter "remind: 2026-12-24 09:00 every week":
/// a date (09:00 when it has no time), on the device's clock unless it
/// names a zone, and how often it repeats.
class Reminder extends $pb.GeneratedMessage {
  factory Reminder({
    $core.String? text,
    $core.int? year,
    $core.int? month,
    $core.int? day,
    $core.int? hour,
    $core.int? minute,
    $core.bool? hasZone,
    $core.int? utcOffset,
    $core.int? every,
    $core.String? unit,
    $core.bool? weekdays,
  }) {
    final result = Reminder._();
    if (text != null) result.text = text;
    if (year != null) result.year = year;
    if (month != null) result.month = month;
    if (day != null) result.day = day;
    if (hour != null) result.hour = hour;
    if (minute != null) result.minute = minute;
    if (hasZone != null) result.hasZone = hasZone;
    if (utcOffset != null) result.utcOffset = utcOffset;
    if (every != null) result.every = every;
    if (unit != null) result.unit = unit;
    if (weekdays != null) result.weekdays = weekdays;
    return result;
  }

  Reminder._();

  factory Reminder.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Reminder()..mergeFromBuffer(data, registry);
  factory Reminder.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Reminder()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Reminder',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Reminder.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..aI(2, _omitFieldNames ? '' : 'year')
    ..aI(3, _omitFieldNames ? '' : 'month')
    ..aI(4, _omitFieldNames ? '' : 'day')
    ..aI(5, _omitFieldNames ? '' : 'hour')
    ..aI(6, _omitFieldNames ? '' : 'minute')
    ..aOB(7, _omitFieldNames ? '' : 'hasZone')
    ..aI(8, _omitFieldNames ? '' : 'utcOffset')
    ..aI(9, _omitFieldNames ? '' : 'every')
    ..aOS(10, _omitFieldNames ? '' : 'unit')
    ..aOB(11, _omitFieldNames ? '' : 'weekdays')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Reminder clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Reminder copyWith(void Function(Reminder) updates) =>
      super.copyWith((message) => updates(message as Reminder)) as Reminder;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Reminder() / Reminder.new instead')
  static Reminder create() => Reminder._();
  static $pb.GeneratedMessage $_createMessage() => Reminder._();
  @$core.override
  Reminder createEmptyInstance() => Reminder._();
  @$core.pragma('dart2js:noInline')
  static Reminder getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Reminder>(Reminder.$_createMessage);
  static Reminder? _defaultInstance;

  /// The value as written.
  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get year => $_getIZ(1);
  @$pb.TagNumber(2)
  set year($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasYear() => $_has(1);
  @$pb.TagNumber(2)
  void clearYear() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get month => $_getIZ(2);
  @$pb.TagNumber(3)
  set month($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMonth() => $_has(2);
  @$pb.TagNumber(3)
  void clearMonth() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get day => $_getIZ(3);
  @$pb.TagNumber(4)
  set day($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDay() => $_has(3);
  @$pb.TagNumber(4)
  void clearDay() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get hour => $_getIZ(4);
  @$pb.TagNumber(5)
  set hour($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHour() => $_has(4);
  @$pb.TagNumber(5)
  void clearHour() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get minute => $_getIZ(5);
  @$pb.TagNumber(6)
  set minute($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMinute() => $_has(5);
  @$pb.TagNumber(6)
  void clearMinute() => $_clearField(6);

  /// The date names its zone: utc_offset is its offset in seconds.
  @$pb.TagNumber(7)
  $core.bool get hasZone => $_getBF(6);
  @$pb.TagNumber(7)
  set hasZone($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasHasZone() => $_has(6);
  @$pb.TagNumber(7)
  void clearHasZone() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get utcOffset => $_getIZ(7);
  @$pb.TagNumber(8)
  set utcOffset($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasUtcOffset() => $_has(7);
  @$pb.TagNumber(8)
  void clearUtcOffset() => $_clearField(8);

  /// Repeats every `every` units (minute, hour, day, week, month, year);
  /// 0 for once.
  @$pb.TagNumber(9)
  $core.int get every => $_getIZ(8);
  @$pb.TagNumber(9)
  set every($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasEvery() => $_has(8);
  @$pb.TagNumber(9)
  void clearEvery() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get unit => $_getSZ(9);
  @$pb.TagNumber(10)
  set unit($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasUnit() => $_has(9);
  @$pb.TagNumber(10)
  void clearUnit() => $_clearField(10);

  /// Every weekday: daily, Monday to Friday.
  @$pb.TagNumber(11)
  $core.bool get weekdays => $_getBF(10);
  @$pb.TagNumber(11)
  set weekdays($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasWeekdays() => $_has(10);
  @$pb.TagNumber(11)
  void clearWeekdays() => $_clearField(11);
}

class Folder extends $pb.GeneratedMessage {
  factory Folder({
    $core.String? path,
    $core.int? noteCount,
    $core.bool? ignored,
  }) {
    final result = Folder._();
    if (path != null) result.path = path;
    if (noteCount != null) result.noteCount = noteCount;
    if (ignored != null) result.ignored = ignored;
    return result;
  }

  Folder._();

  factory Folder.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Folder()..mergeFromBuffer(data, registry);
  factory Folder.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Folder()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Folder',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Folder.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aI(2, _omitFieldNames ? '' : 'noteCount')
    ..aOB(3, _omitFieldNames ? '' : 'ignored')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Folder clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Folder copyWith(void Function(Folder) updates) =>
      super.copyWith((message) => updates(message as Folder)) as Folder;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Folder() / Folder.new instead')
  static Folder create() => Folder._();
  static $pb.GeneratedMessage $_createMessage() => Folder._();
  @$core.override
  Folder createEmptyInstance() => Folder._();
  @$core.pragma('dart2js:noInline')
  static Folder getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Folder>(Folder.$_createMessage);
  static Folder? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get noteCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set noteCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNoteCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearNoteCount() => $_clearField(2);

  /// A .gitignore ignores it, as for NoteSummary.
  @$pb.TagNumber(3)
  $core.bool get ignored => $_getBF(2);
  @$pb.TagNumber(3)
  set ignored($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIgnored() => $_has(2);
  @$pb.TagNumber(3)
  void clearIgnored() => $_clearField(3);
}

class ListNotesRequest extends $pb.GeneratedMessage {
  factory ListNotesRequest({
    $core.String? notebookId,
    $core.String? folder,
    $core.bool? recursive,
    $core.String? query,
    $core.String? tag,
    SortOrder? sort,
    $core.bool? reverse,
    ArchiveFilter? archived,
    $core.bool? hidden,
  }) {
    final result = ListNotesRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (folder != null) result.folder = folder;
    if (recursive != null) result.recursive = recursive;
    if (query != null) result.query = query;
    if (tag != null) result.tag = tag;
    if (sort != null) result.sort = sort;
    if (reverse != null) result.reverse = reverse;
    if (archived != null) result.archived = archived;
    if (hidden != null) result.hidden = hidden;
    return result;
  }

  ListNotesRequest._();

  factory ListNotesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotesRequest()..mergeFromBuffer(data, registry);
  factory ListNotesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListNotesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListNotesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'folder')
    ..aOB(3, _omitFieldNames ? '' : 'recursive')
    ..aOS(4, _omitFieldNames ? '' : 'query')
    ..aOS(5, _omitFieldNames ? '' : 'tag')
    ..aE<SortOrder>(6, _omitFieldNames ? '' : 'sort',
        enumValues: SortOrder.values)
    ..aOB(7, _omitFieldNames ? '' : 'reverse')
    ..aE<ArchiveFilter>(8, _omitFieldNames ? '' : 'archived',
        enumValues: ArchiveFilter.values)
    ..aOB(9, _omitFieldNames ? '' : 'hidden')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotesRequest copyWith(void Function(ListNotesRequest) updates) =>
      super.copyWith((message) => updates(message as ListNotesRequest))
          as ListNotesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListNotesRequest() / ListNotesRequest.new instead')
  static ListNotesRequest create() => ListNotesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListNotesRequest._();
  @$core.override
  ListNotesRequest createEmptyInstance() => ListNotesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListNotesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListNotesRequest>(
          ListNotesRequest.$_createMessage);
  static ListNotesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Only notes in this folder ("" is the root).
  @$pb.TagNumber(2)
  $core.String get folder => $_getSZ(1);
  @$pb.TagNumber(2)
  set folder($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFolder() => $_has(1);
  @$pb.TagNumber(2)
  void clearFolder() => $_clearField(2);

  /// Include notes in subfolders.
  @$pb.TagNumber(3)
  $core.bool get recursive => $_getBF(2);
  @$pb.TagNumber(3)
  set recursive($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRecursive() => $_has(2);
  @$pb.TagNumber(3)
  void clearRecursive() => $_clearField(3);

  /// Case-insensitive search in titles, paths and bodies.
  @$pb.TagNumber(4)
  $core.String get query => $_getSZ(3);
  @$pb.TagNumber(4)
  set query($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQuery() => $_has(3);
  @$pb.TagNumber(4)
  void clearQuery() => $_clearField(4);

  /// Only notes with this tag.
  @$pb.TagNumber(5)
  $core.String get tag => $_getSZ(4);
  @$pb.TagNumber(5)
  set tag($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTag() => $_has(4);
  @$pb.TagNumber(5)
  void clearTag() => $_clearField(5);

  @$pb.TagNumber(6)
  SortOrder get sort => $_getN(5);
  @$pb.TagNumber(6)
  set sort(SortOrder value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasSort() => $_has(5);
  @$pb.TagNumber(6)
  void clearSort() => $_clearField(6);

  /// The other way round: oldest first, Z to A.
  @$pb.TagNumber(7)
  $core.bool get reverse => $_getBF(6);
  @$pb.TagNumber(7)
  set reverse($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasReverse() => $_has(6);
  @$pb.TagNumber(7)
  void clearReverse() => $_clearField(7);

  /// Whether archived notes are listed.
  @$pb.TagNumber(8)
  ArchiveFilter get archived => $_getN(7);
  @$pb.TagNumber(8)
  set archived(ArchiveFilter value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasArchived() => $_has(7);
  @$pb.TagNumber(8)
  void clearArchived() => $_clearField(8);

  /// Hidden files and folders too, those whose name starts with a dot or
  /// that a .gitignore ignores; never .git and the trash.
  @$pb.TagNumber(9)
  $core.bool get hidden => $_getBF(8);
  @$pb.TagNumber(9)
  set hidden($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasHidden() => $_has(8);
  @$pb.TagNumber(9)
  void clearHidden() => $_clearField(9);
}

class ListNotesResponse extends $pb.GeneratedMessage {
  factory ListNotesResponse({
    $core.Iterable<NoteSummary>? notes,
    $core.Iterable<Folder>? folders,
    $core.Iterable<FileInfo>? files,
    $core.String? folderNote,
  }) {
    final result = ListNotesResponse._();
    if (notes != null) result.notes.addAll(notes);
    if (folders != null) result.folders.addAll(folders);
    if (files != null) result.files.addAll(files);
    if (folderNote != null) result.folderNote = folderNote;
    return result;
  }

  ListNotesResponse._();

  factory ListNotesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotesResponse()..mergeFromBuffer(data, registry);
  factory ListNotesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListNotesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListNotesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListNotesResponse.$_createMessage)
    ..pPM<NoteSummary>(1, _omitFieldNames ? '' : 'notes',
        subBuilder: NoteSummary.$_createMessage)
    ..pPM<Folder>(2, _omitFieldNames ? '' : 'folders',
        subBuilder: Folder.$_createMessage)
    ..pPM<FileInfo>(3, _omitFieldNames ? '' : 'files',
        subBuilder: FileInfo.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'folderNote')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListNotesResponse copyWith(void Function(ListNotesResponse) updates) =>
      super.copyWith((message) => updates(message as ListNotesResponse))
          as ListNotesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListNotesResponse() / ListNotesResponse.new instead')
  static ListNotesResponse create() => ListNotesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListNotesResponse._();
  @$core.override
  ListNotesResponse createEmptyInstance() => ListNotesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListNotesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListNotesResponse>(
          ListNotesResponse.$_createMessage);
  static ListNotesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<NoteSummary> get notes => $_getList(0);

  /// Direct subfolders of the folder, or every folder when recursive.
  @$pb.TagNumber(2)
  $pb.PbList<Folder> get folders => $_getList(1);

  /// The other files in the folder (images, PDFs, …), sorted by name; only
  /// when listing one folder without search or tag.
  @$pb.TagNumber(3)
  $pb.PbList<FileInfo> get files => $_getList(2);

  /// The folder's README or index note, shown above it as on git hosts;
  /// only when listing one folder without search or tag, "" for none.
  @$pb.TagNumber(4)
  $core.String get folderNote => $_getSZ(3);
  @$pb.TagNumber(4)
  set folderNote($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFolderNote() => $_has(3);
  @$pb.TagNumber(4)
  void clearFolderNote() => $_clearField(4);
}

class FileInfo extends $pb.GeneratedMessage {
  factory FileInfo({
    $core.String? path,
    $fixnum.Int64? size,
    $core.bool? ignored,
  }) {
    final result = FileInfo._();
    if (path != null) result.path = path;
    if (size != null) result.size = size;
    if (ignored != null) result.ignored = ignored;
    return result;
  }

  FileInfo._();

  factory FileInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FileInfo()..mergeFromBuffer(data, registry);
  factory FileInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FileInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: FileInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aInt64(2, _omitFieldNames ? '' : 'size')
    ..aOB(3, _omitFieldNames ? '' : 'ignored')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileInfo copyWith(void Function(FileInfo) updates) =>
      super.copyWith((message) => updates(message as FileInfo)) as FileInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FileInfo() / FileInfo.new instead')
  static FileInfo create() => FileInfo._();
  static $pb.GeneratedMessage $_createMessage() => FileInfo._();
  @$core.override
  FileInfo createEmptyInstance() => FileInfo._();
  @$core.pragma('dart2js:noInline')
  static FileInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FileInfo>(FileInfo.$_createMessage);
  static FileInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get size => $_getI64(1);
  @$pb.TagNumber(2)
  set size($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearSize() => $_clearField(2);

  /// A .gitignore ignores it, as for NoteSummary.
  @$pb.TagNumber(3)
  $core.bool get ignored => $_getBF(2);
  @$pb.TagNumber(3)
  set ignored($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIgnored() => $_has(2);
  @$pb.TagNumber(3)
  void clearIgnored() => $_clearField(3);
}

class Note extends $pb.GeneratedMessage {
  factory Note({
    NoteSummary? summary,
    $core.String? body,
    $core.String? raw,
    $core.String? revision,
    $core.Iterable<$core.String>? frontMatterTags,
    $core.String? webUrl,
    $core.Iterable<$core.String>? conflictCopies,
    $core.String? conflictOf,
    EditorSettings? editor,
  }) {
    final result = Note._();
    if (summary != null) result.summary = summary;
    if (body != null) result.body = body;
    if (raw != null) result.raw = raw;
    if (revision != null) result.revision = revision;
    if (frontMatterTags != null) result.frontMatterTags.addAll(frontMatterTags);
    if (webUrl != null) result.webUrl = webUrl;
    if (conflictCopies != null) result.conflictCopies.addAll(conflictCopies);
    if (conflictOf != null) result.conflictOf = conflictOf;
    if (editor != null) result.editor = editor;
    return result;
  }

  Note._();

  factory Note.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Note()..mergeFromBuffer(data, registry);
  factory Note.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Note()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Note',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Note.$_createMessage)
    ..aOM<NoteSummary>(1, _omitFieldNames ? '' : 'summary',
        subBuilder: NoteSummary.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..aOS(3, _omitFieldNames ? '' : 'raw')
    ..aOS(4, _omitFieldNames ? '' : 'revision')
    ..pPS(5, _omitFieldNames ? '' : 'frontMatterTags')
    ..aOS(6, _omitFieldNames ? '' : 'webUrl')
    ..pPS(7, _omitFieldNames ? '' : 'conflictCopies')
    ..aOS(8, _omitFieldNames ? '' : 'conflictOf')
    ..aOM<EditorSettings>(9, _omitFieldNames ? '' : 'editor',
        subBuilder: EditorSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Note clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Note copyWith(void Function(Note) updates) =>
      super.copyWith((message) => updates(message as Note)) as Note;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Note() / Note.new instead')
  static Note create() => Note._();
  static $pb.GeneratedMessage $_createMessage() => Note._();
  @$core.override
  Note createEmptyInstance() => Note._();
  @$core.pragma('dart2js:noInline')
  static Note getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Note>(Note.$_createMessage);
  static Note? _defaultInstance;

  @$pb.TagNumber(1)
  NoteSummary get summary => $_getN(0);
  @$pb.TagNumber(1)
  set summary(NoteSummary value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSummary() => $_has(0);
  @$pb.TagNumber(1)
  void clearSummary() => $_clearField(1);
  @$pb.TagNumber(1)
  NoteSummary ensureSummary() => $_ensure(0);

  /// The text below the front matter.
  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);

  /// The whole file, front matter included.
  @$pb.TagNumber(3)
  $core.String get raw => $_getSZ(2);
  @$pb.TagNumber(3)
  set raw($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRaw() => $_has(2);
  @$pb.TagNumber(3)
  void clearRaw() => $_clearField(3);

  /// Changes whenever the file changes, to detect edits from a sync while
  /// the note was open.
  @$pb.TagNumber(4)
  $core.String get revision => $_getSZ(3);
  @$pb.TagNumber(4)
  set revision($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevision() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevision() => $_clearField(4);

  /// The tags in the front matter.
  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get frontMatterTags => $_getList(4);

  /// The file on the git host's web site, as last synced; empty without one.
  @$pb.TagNumber(6)
  $core.String get webUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set webUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasWebUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearWebUrl() => $_clearField(6);

  /// Conflict copies of this note next to it (note.conflict-<time>.md).
  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get conflictCopies => $_getList(6);

  /// For a conflict copy: the note it is a copy of, when that still exists.
  @$pb.TagNumber(8)
  $core.String get conflictOf => $_getSZ(7);
  @$pb.TagNumber(8)
  set conflictOf($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasConflictOf() => $_has(7);
  @$pb.TagNumber(8)
  void clearConflictOf() => $_clearField(8);

  /// How the editor writes this note.
  @$pb.TagNumber(9)
  EditorSettings get editor => $_getN(8);
  @$pb.TagNumber(9)
  set editor(EditorSettings value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasEditor() => $_has(8);
  @$pb.TagNumber(9)
  void clearEditor() => $_clearField(9);
  @$pb.TagNumber(9)
  EditorSettings ensureEditor() => $_ensure(8);
}

/// How the editor writes notes: the defaults, then .editorconfig, then the
/// .githeft.yaml files from the notebook's root down to the note's folder,
/// then the githeft: key of the note's front matter. In a FolderSettings,
/// unset fields are inherited; in a Note, unset fields leave the text as it
/// is.
class EditorSettings extends $pb.GeneratedMessage {
  factory EditorSettings({
    $core.bool? alignTables,
    $core.bool? formatOnSave,
    $core.String? listMarker,
    $core.bool? trimTrailingWhitespace,
    $core.bool? finalNewline,
    $core.bool? indentWithTabs,
    $core.int? indentSize,
  }) {
    final result = EditorSettings._();
    if (alignTables != null) result.alignTables = alignTables;
    if (formatOnSave != null) result.formatOnSave = formatOnSave;
    if (listMarker != null) result.listMarker = listMarker;
    if (trimTrailingWhitespace != null)
      result.trimTrailingWhitespace = trimTrailingWhitespace;
    if (finalNewline != null) result.finalNewline = finalNewline;
    if (indentWithTabs != null) result.indentWithTabs = indentWithTabs;
    if (indentSize != null) result.indentSize = indentSize;
    return result;
  }

  EditorSettings._();

  factory EditorSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditorSettings()..mergeFromBuffer(data, registry);
  factory EditorSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditorSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EditorSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: EditorSettings.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'alignTables')
    ..aOB(2, _omitFieldNames ? '' : 'formatOnSave')
    ..aOS(3, _omitFieldNames ? '' : 'listMarker')
    ..aOB(4, _omitFieldNames ? '' : 'trimTrailingWhitespace')
    ..aOB(5, _omitFieldNames ? '' : 'finalNewline')
    ..aOB(6, _omitFieldNames ? '' : 'indentWithTabs')
    ..aI(7, _omitFieldNames ? '' : 'indentSize')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditorSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditorSettings copyWith(void Function(EditorSettings) updates) =>
      super.copyWith((message) => updates(message as EditorSettings))
          as EditorSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EditorSettings() / EditorSettings.new instead')
  static EditorSettings create() => EditorSettings._();
  static $pb.GeneratedMessage $_createMessage() => EditorSettings._();
  @$core.override
  EditorSettings createEmptyInstance() => EditorSettings._();
  @$core.pragma('dart2js:noInline')
  static EditorSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EditorSettings>(
          EditorSettings.$_createMessage);
  static EditorSettings? _defaultInstance;

  /// Keep tables lined up while typing (default true).
  @$pb.TagNumber(1)
  $core.bool get alignTables => $_getBF(0);
  @$pb.TagNumber(1)
  set alignTables($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAlignTables() => $_has(0);
  @$pb.TagNumber(1)
  void clearAlignTables() => $_clearField(1);

  /// On saving, line up every table (with align_tables) and write bullets
  /// with list_marker.
  @$pb.TagNumber(2)
  $core.bool get formatOnSave => $_getBF(1);
  @$pb.TagNumber(2)
  set formatOnSave($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFormatOnSave() => $_has(1);
  @$pb.TagNumber(2)
  void clearFormatOnSave() => $_clearField(2);

  /// "-", "*" or "+": the bullet of new lists and, with format_on_save, of
  /// every list.
  @$pb.TagNumber(3)
  $core.String get listMarker => $_getSZ(2);
  @$pb.TagNumber(3)
  set listMarker($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasListMarker() => $_has(2);
  @$pb.TagNumber(3)
  void clearListMarker() => $_clearField(3);

  /// On saving, remove spaces at the ends of lines, except a Markdown line
  /// break.
  @$pb.TagNumber(4)
  $core.bool get trimTrailingWhitespace => $_getBF(3);
  @$pb.TagNumber(4)
  set trimTrailingWhitespace($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTrimTrailingWhitespace() => $_has(3);
  @$pb.TagNumber(4)
  void clearTrimTrailingWhitespace() => $_clearField(4);

  /// On saving, end the note with a line break (true) or without one.
  @$pb.TagNumber(5)
  $core.bool get finalNewline => $_getBF(4);
  @$pb.TagNumber(5)
  set finalNewline($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFinalNewline() => $_has(4);
  @$pb.TagNumber(5)
  void clearFinalNewline() => $_clearField(5);

  /// What Tab inserts outside lists and tables: a tab or indent_size
  /// spaces (default 4).
  @$pb.TagNumber(6)
  $core.bool get indentWithTabs => $_getBF(5);
  @$pb.TagNumber(6)
  set indentWithTabs($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIndentWithTabs() => $_has(5);
  @$pb.TagNumber(6)
  void clearIndentWithTabs() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get indentSize => $_getIZ(6);
  @$pb.TagNumber(7)
  set indentSize($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIndentSize() => $_has(6);
  @$pb.TagNumber(7)
  void clearIndentSize() => $_clearField(7);
}

/// What a .githeft.yaml sets for the notes in its folder and below. Unset
/// fields are inherited from the folders above.
class FolderSettings extends $pb.GeneratedMessage {
  factory FolderSettings({
    NewNoteName? newNoteName,
    TitleFrom? titleFrom,
    $core.bool? frontMatterDisabled,
    $core.String? createdKey,
    $core.String? modifiedKey,
    $core.String? tagsKey,
    DateFormat? dateFormat,
    $core.String? extraFrontMatter,
    EditorSettings? editor,
  }) {
    final result = FolderSettings._();
    if (newNoteName != null) result.newNoteName = newNoteName;
    if (titleFrom != null) result.titleFrom = titleFrom;
    if (frontMatterDisabled != null)
      result.frontMatterDisabled = frontMatterDisabled;
    if (createdKey != null) result.createdKey = createdKey;
    if (modifiedKey != null) result.modifiedKey = modifiedKey;
    if (tagsKey != null) result.tagsKey = tagsKey;
    if (dateFormat != null) result.dateFormat = dateFormat;
    if (extraFrontMatter != null) result.extraFrontMatter = extraFrontMatter;
    if (editor != null) result.editor = editor;
    return result;
  }

  FolderSettings._();

  factory FolderSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FolderSettings()..mergeFromBuffer(data, registry);
  factory FolderSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FolderSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FolderSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: FolderSettings.$_createMessage)
    ..aE<NewNoteName>(1, _omitFieldNames ? '' : 'newNoteName',
        enumValues: NewNoteName.values)
    ..aE<TitleFrom>(2, _omitFieldNames ? '' : 'titleFrom',
        enumValues: TitleFrom.values)
    ..aOB(3, _omitFieldNames ? '' : 'frontMatterDisabled')
    ..aOS(4, _omitFieldNames ? '' : 'createdKey')
    ..aOS(5, _omitFieldNames ? '' : 'modifiedKey')
    ..aOS(6, _omitFieldNames ? '' : 'tagsKey')
    ..aE<DateFormat>(7, _omitFieldNames ? '' : 'dateFormat',
        enumValues: DateFormat.values)
    ..aOS(8, _omitFieldNames ? '' : 'extraFrontMatter')
    ..aOM<EditorSettings>(9, _omitFieldNames ? '' : 'editor',
        subBuilder: EditorSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FolderSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FolderSettings copyWith(void Function(FolderSettings) updates) =>
      super.copyWith((message) => updates(message as FolderSettings))
          as FolderSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FolderSettings() / FolderSettings.new instead')
  static FolderSettings create() => FolderSettings._();
  static $pb.GeneratedMessage $_createMessage() => FolderSettings._();
  @$core.override
  FolderSettings createEmptyInstance() => FolderSettings._();
  @$core.pragma('dart2js:noInline')
  static FolderSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FolderSettings>(
          FolderSettings.$_createMessage);
  static FolderSettings? _defaultInstance;

  @$pb.TagNumber(1)
  NewNoteName get newNoteName => $_getN(0);
  @$pb.TagNumber(1)
  set newNoteName(NewNoteName value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasNewNoteName() => $_has(0);
  @$pb.TagNumber(1)
  void clearNewNoteName() => $_clearField(1);

  @$pb.TagNumber(2)
  TitleFrom get titleFrom => $_getN(1);
  @$pb.TagNumber(2)
  set titleFrom(TitleFrom value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasTitleFrom() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitleFrom() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get frontMatterDisabled => $_getBF(2);
  @$pb.TagNumber(3)
  set frontMatterDisabled($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFrontMatterDisabled() => $_has(2);
  @$pb.TagNumber(3)
  void clearFrontMatterDisabled() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get createdKey => $_getSZ(3);
  @$pb.TagNumber(4)
  set createdKey($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCreatedKey() => $_has(3);
  @$pb.TagNumber(4)
  void clearCreatedKey() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get modifiedKey => $_getSZ(4);
  @$pb.TagNumber(5)
  set modifiedKey($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasModifiedKey() => $_has(4);
  @$pb.TagNumber(5)
  void clearModifiedKey() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get tagsKey => $_getSZ(5);
  @$pb.TagNumber(6)
  set tagsKey($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTagsKey() => $_has(5);
  @$pb.TagNumber(6)
  void clearTagsKey() => $_clearField(6);

  @$pb.TagNumber(7)
  DateFormat get dateFormat => $_getN(6);
  @$pb.TagNumber(7)
  set dateFormat(DateFormat value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasDateFormat() => $_has(6);
  @$pb.TagNumber(7)
  void clearDateFormat() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get extraFrontMatter => $_getSZ(7);
  @$pb.TagNumber(8)
  set extraFrontMatter($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasExtraFrontMatter() => $_has(7);
  @$pb.TagNumber(8)
  void clearExtraFrontMatter() => $_clearField(8);

  @$pb.TagNumber(9)
  EditorSettings get editor => $_getN(8);
  @$pb.TagNumber(9)
  set editor(EditorSettings value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasEditor() => $_has(8);
  @$pb.TagNumber(9)
  void clearEditor() => $_clearField(9);
  @$pb.TagNumber(9)
  EditorSettings ensureEditor() => $_ensure(8);
}

class GetFolderSettingsRequest extends $pb.GeneratedMessage {
  factory GetFolderSettingsRequest({
    $core.String? notebookId,
    $core.String? folder,
  }) {
    final result = GetFolderSettingsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (folder != null) result.folder = folder;
    return result;
  }

  GetFolderSettingsRequest._();

  factory GetFolderSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFolderSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetFolderSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFolderSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFolderSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetFolderSettingsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'folder')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFolderSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFolderSettingsRequest copyWith(
          void Function(GetFolderSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as GetFolderSettingsRequest))
          as GetFolderSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetFolderSettingsRequest() / GetFolderSettingsRequest.new instead')
  static GetFolderSettingsRequest create() => GetFolderSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetFolderSettingsRequest._();
  @$core.override
  GetFolderSettingsRequest createEmptyInstance() =>
      GetFolderSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetFolderSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFolderSettingsRequest>(
          GetFolderSettingsRequest.$_createMessage);
  static GetFolderSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// "" is the notebook's root.
  @$pb.TagNumber(2)
  $core.String get folder => $_getSZ(1);
  @$pb.TagNumber(2)
  set folder($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFolder() => $_has(1);
  @$pb.TagNumber(2)
  void clearFolder() => $_clearField(2);
}

class GetFolderSettingsResponse extends $pb.GeneratedMessage {
  factory GetFolderSettingsResponse({
    FolderSettings? own,
    FolderSettings? inherited,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? inheritedFrom,
  }) {
    final result = GetFolderSettingsResponse._();
    if (own != null) result.own = own;
    if (inherited != null) result.inherited = inherited;
    if (inheritedFrom != null) result.inheritedFrom.addEntries(inheritedFrom);
    return result;
  }

  GetFolderSettingsResponse._();

  factory GetFolderSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFolderSettingsResponse()..mergeFromBuffer(data, registry);
  factory GetFolderSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFolderSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFolderSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetFolderSettingsResponse.$_createMessage)
    ..aOM<FolderSettings>(1, _omitFieldNames ? '' : 'own',
        subBuilder: FolderSettings.$_createMessage)
    ..aOM<FolderSettings>(2, _omitFieldNames ? '' : 'inherited',
        subBuilder: FolderSettings.$_createMessage)
    ..m<$core.String, $core.String>(3, _omitFieldNames ? '' : 'inheritedFrom',
        entryClassName: 'GetFolderSettingsResponse.InheritedFromEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('githeft.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFolderSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFolderSettingsResponse copyWith(
          void Function(GetFolderSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as GetFolderSettingsResponse))
          as GetFolderSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetFolderSettingsResponse() / GetFolderSettingsResponse.new instead')
  static GetFolderSettingsResponse create() => GetFolderSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetFolderSettingsResponse._();
  @$core.override
  GetFolderSettingsResponse createEmptyInstance() =>
      GetFolderSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetFolderSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFolderSettingsResponse>(
          GetFolderSettingsResponse.$_createMessage);
  static GetFolderSettingsResponse? _defaultInstance;

  /// What the folder's own .githeft.yaml sets.
  @$pb.TagNumber(1)
  FolderSettings get own => $_getN(0);
  @$pb.TagNumber(1)
  set own(FolderSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasOwn() => $_has(0);
  @$pb.TagNumber(1)
  void clearOwn() => $_clearField(1);
  @$pb.TagNumber(1)
  FolderSettings ensureOwn() => $_ensure(0);

  /// What applies without it: the defaults, .editorconfig (for a note
  /// named like a new one) and the folders above, all fields set but those
  /// of EditorSettings that leave the text as it is.
  @$pb.TagNumber(2)
  FolderSettings get inherited => $_getN(1);
  @$pb.TagNumber(2)
  set inherited(FolderSettings value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasInherited() => $_has(1);
  @$pb.TagNumber(2)
  void clearInherited() => $_clearField(2);
  @$pb.TagNumber(2)
  FolderSettings ensureInherited() => $_ensure(1);

  /// For the fields of inherited: the file that sets it, by the field's key
  /// in .githeft.yaml (like "titleFrom", "frontMatter.dateFormat",
  /// "editor.alignTables"). Missing for the defaults.
  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.String> get inheritedFrom => $_getMap(2);
}

class GetSettingsFileRequest extends $pb.GeneratedMessage {
  factory GetSettingsFileRequest({
    $core.String? notebookId,
    $core.String? folder,
  }) {
    final result = GetSettingsFileRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (folder != null) result.folder = folder;
    return result;
  }

  GetSettingsFileRequest._();

  factory GetSettingsFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSettingsFileRequest()..mergeFromBuffer(data, registry);
  factory GetSettingsFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSettingsFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSettingsFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetSettingsFileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'folder')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSettingsFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSettingsFileRequest copyWith(
          void Function(GetSettingsFileRequest) updates) =>
      super.copyWith((message) => updates(message as GetSettingsFileRequest))
          as GetSettingsFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSettingsFileRequest() / GetSettingsFileRequest.new instead')
  static GetSettingsFileRequest create() => GetSettingsFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSettingsFileRequest._();
  @$core.override
  GetSettingsFileRequest createEmptyInstance() => GetSettingsFileRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSettingsFileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSettingsFileRequest>(
          GetSettingsFileRequest.$_createMessage);
  static GetSettingsFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// "" is the notebook's root.
  @$pb.TagNumber(2)
  $core.String get folder => $_getSZ(1);
  @$pb.TagNumber(2)
  set folder($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFolder() => $_has(1);
  @$pb.TagNumber(2)
  void clearFolder() => $_clearField(2);
}

class SaveSettingsFileRequest extends $pb.GeneratedMessage {
  factory SaveSettingsFileRequest({
    $core.String? notebookId,
    $core.String? folder,
    $core.String? text,
  }) {
    final result = SaveSettingsFileRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (folder != null) result.folder = folder;
    if (text != null) result.text = text;
    return result;
  }

  SaveSettingsFileRequest._();

  factory SaveSettingsFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSettingsFileRequest()..mergeFromBuffer(data, registry);
  factory SaveSettingsFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSettingsFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveSettingsFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SaveSettingsFileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'folder')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSettingsFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSettingsFileRequest copyWith(
          void Function(SaveSettingsFileRequest) updates) =>
      super.copyWith((message) => updates(message as SaveSettingsFileRequest))
          as SaveSettingsFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveSettingsFileRequest() / SaveSettingsFileRequest.new instead')
  static SaveSettingsFileRequest create() => SaveSettingsFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveSettingsFileRequest._();
  @$core.override
  SaveSettingsFileRequest createEmptyInstance() => SaveSettingsFileRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveSettingsFileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveSettingsFileRequest>(
          SaveSettingsFileRequest.$_createMessage);
  static SaveSettingsFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get folder => $_getSZ(1);
  @$pb.TagNumber(2)
  set folder($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFolder() => $_has(1);
  @$pb.TagNumber(2)
  void clearFolder() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);
}

class CheckSettingsFileRequest extends $pb.GeneratedMessage {
  factory CheckSettingsFileRequest({
    $core.String? notebookId,
    $core.String? folder,
    $core.String? text,
  }) {
    final result = CheckSettingsFileRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (folder != null) result.folder = folder;
    if (text != null) result.text = text;
    return result;
  }

  CheckSettingsFileRequest._();

  factory CheckSettingsFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSettingsFileRequest()..mergeFromBuffer(data, registry);
  factory CheckSettingsFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSettingsFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckSettingsFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CheckSettingsFileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'folder')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSettingsFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSettingsFileRequest copyWith(
          void Function(CheckSettingsFileRequest) updates) =>
      super.copyWith((message) => updates(message as CheckSettingsFileRequest))
          as CheckSettingsFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckSettingsFileRequest() / CheckSettingsFileRequest.new instead')
  static CheckSettingsFileRequest create() => CheckSettingsFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckSettingsFileRequest._();
  @$core.override
  CheckSettingsFileRequest createEmptyInstance() =>
      CheckSettingsFileRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckSettingsFileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckSettingsFileRequest>(
          CheckSettingsFileRequest.$_createMessage);
  static CheckSettingsFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get folder => $_getSZ(1);
  @$pb.TagNumber(2)
  set folder($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFolder() => $_has(1);
  @$pb.TagNumber(2)
  void clearFolder() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);
}

class SettingsFile extends $pb.GeneratedMessage {
  factory SettingsFile({
    $core.String? folder,
    $core.String? path,
    $core.String? text,
    $core.bool? exists,
    $core.Iterable<SettingsProblem>? problems,
    $core.Iterable<SettingsKey>? keys,
  }) {
    final result = SettingsFile._();
    if (folder != null) result.folder = folder;
    if (path != null) result.path = path;
    if (text != null) result.text = text;
    if (exists != null) result.exists = exists;
    if (problems != null) result.problems.addAll(problems);
    if (keys != null) result.keys.addAll(keys);
    return result;
  }

  SettingsFile._();

  factory SettingsFile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SettingsFile()..mergeFromBuffer(data, registry);
  factory SettingsFile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SettingsFile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SettingsFile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SettingsFile.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'folder')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..aOB(4, _omitFieldNames ? '' : 'exists')
    ..pPM<SettingsProblem>(5, _omitFieldNames ? '' : 'problems',
        subBuilder: SettingsProblem.$_createMessage)
    ..pPM<SettingsKey>(6, _omitFieldNames ? '' : 'keys',
        subBuilder: SettingsKey.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsFile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsFile copyWith(void Function(SettingsFile) updates) =>
      super.copyWith((message) => updates(message as SettingsFile))
          as SettingsFile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SettingsFile() / SettingsFile.new instead')
  static SettingsFile create() => SettingsFile._();
  static $pb.GeneratedMessage $_createMessage() => SettingsFile._();
  @$core.override
  SettingsFile createEmptyInstance() => SettingsFile._();
  @$core.pragma('dart2js:noInline')
  static SettingsFile getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SettingsFile>(
          SettingsFile.$_createMessage);
  static SettingsFile? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get folder => $_getSZ(0);
  @$pb.TagNumber(1)
  set folder($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFolder() => $_has(0);
  @$pb.TagNumber(1)
  void clearFolder() => $_clearField(1);

  /// The file's path in the notebook, like "journal/.githeft.yaml".
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// The file, or a template of recommended settings when it does not
  /// exist yet.
  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get exists => $_getBF(3);
  @$pb.TagNumber(4)
  set exists($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExists() => $_has(3);
  @$pb.TagNumber(4)
  void clearExists() => $_clearField(4);

  /// What is wrong in text; saving still works unless it is no YAML.
  @$pb.TagNumber(5)
  $pb.PbList<SettingsProblem> get problems => $_getList(4);

  /// Every setting a .githeft.yaml can have, for help while typing.
  @$pb.TagNumber(6)
  $pb.PbList<SettingsKey> get keys => $_getList(5);
}

class SettingsProblem extends $pb.GeneratedMessage {
  factory SettingsProblem({
    $core.int? line,
    $core.String? key,
    $core.String? message,
    $core.bool? fatal,
  }) {
    final result = SettingsProblem._();
    if (line != null) result.line = line;
    if (key != null) result.key = key;
    if (message != null) result.message = message;
    if (fatal != null) result.fatal = fatal;
    return result;
  }

  SettingsProblem._();

  factory SettingsProblem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SettingsProblem()..mergeFromBuffer(data, registry);
  factory SettingsProblem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SettingsProblem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SettingsProblem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SettingsProblem.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'line')
    ..aOS(2, _omitFieldNames ? '' : 'key')
    ..aOS(3, _omitFieldNames ? '' : 'message')
    ..aOB(4, _omitFieldNames ? '' : 'fatal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsProblem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsProblem copyWith(void Function(SettingsProblem) updates) =>
      super.copyWith((message) => updates(message as SettingsProblem))
          as SettingsProblem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SettingsProblem() / SettingsProblem.new instead')
  static SettingsProblem create() => SettingsProblem._();
  static $pb.GeneratedMessage $_createMessage() => SettingsProblem._();
  @$core.override
  SettingsProblem createEmptyInstance() => SettingsProblem._();
  @$core.pragma('dart2js:noInline')
  static SettingsProblem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SettingsProblem>(
          SettingsProblem.$_createMessage);
  static SettingsProblem? _defaultInstance;

  /// 1-based; 0 for the whole file.
  @$pb.TagNumber(1)
  $core.int get line => $_getIZ(0);
  @$pb.TagNumber(1)
  set line($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLine() => $_has(0);
  @$pb.TagNumber(1)
  void clearLine() => $_clearField(1);

  /// The setting, like "editor.listMarker".
  @$pb.TagNumber(2)
  $core.String get key => $_getSZ(1);
  @$pb.TagNumber(2)
  set key($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get message => $_getSZ(2);
  @$pb.TagNumber(3)
  set message($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMessage() => $_has(2);
  @$pb.TagNumber(3)
  void clearMessage() => $_clearField(3);

  /// The app cannot read the file at all; it cannot be saved.
  @$pb.TagNumber(4)
  $core.bool get fatal => $_getBF(3);
  @$pb.TagNumber(4)
  set fatal($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFatal() => $_has(3);
  @$pb.TagNumber(4)
  void clearFatal() => $_clearField(4);
}

class SettingsKey extends $pb.GeneratedMessage {
  factory SettingsKey({
    $core.String? key,
    $core.bool? section,
    $core.String? help,
    $core.Iterable<$core.String>? values,
    $core.String? defaultValue,
    $core.String? example,
    $core.bool? rootOnly,
  }) {
    final result = SettingsKey._();
    if (key != null) result.key = key;
    if (section != null) result.section = section;
    if (help != null) result.help = help;
    if (values != null) result.values.addAll(values);
    if (defaultValue != null) result.defaultValue = defaultValue;
    if (example != null) result.example = example;
    if (rootOnly != null) result.rootOnly = rootOnly;
    return result;
  }

  SettingsKey._();

  factory SettingsKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SettingsKey()..mergeFromBuffer(data, registry);
  factory SettingsKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SettingsKey()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SettingsKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SettingsKey.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOB(2, _omitFieldNames ? '' : 'section')
    ..aOS(3, _omitFieldNames ? '' : 'help')
    ..pPS(4, _omitFieldNames ? '' : 'values')
    ..aOS(5, _omitFieldNames ? '' : 'defaultValue')
    ..aOS(6, _omitFieldNames ? '' : 'example')
    ..aOB(7, _omitFieldNames ? '' : 'rootOnly')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SettingsKey copyWith(void Function(SettingsKey) updates) =>
      super.copyWith((message) => updates(message as SettingsKey))
          as SettingsKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SettingsKey() / SettingsKey.new instead')
  static SettingsKey create() => SettingsKey._();
  static $pb.GeneratedMessage $_createMessage() => SettingsKey._();
  @$core.override
  SettingsKey createEmptyInstance() => SettingsKey._();
  @$core.pragma('dart2js:noInline')
  static SettingsKey getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SettingsKey>(
          SettingsKey.$_createMessage);
  static SettingsKey? _defaultInstance;

  /// Like "editor.listMarker"; a section like "editor" has settings below it.
  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get section => $_getBF(1);
  @$pb.TagNumber(2)
  set section($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSection() => $_has(1);
  @$pb.TagNumber(2)
  void clearSection() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get help => $_getSZ(2);
  @$pb.TagNumber(3)
  set help($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHelp() => $_has(2);
  @$pb.TagNumber(3)
  void clearHelp() => $_clearField(3);

  /// The values it can have, when there are few.
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get values => $_getList(3);

  /// What applies without it; empty when the text is left as it is.
  @$pb.TagNumber(5)
  $core.String get defaultValue => $_getSZ(4);
  @$pb.TagNumber(5)
  set defaultValue($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDefaultValue() => $_has(4);
  @$pb.TagNumber(5)
  void clearDefaultValue() => $_clearField(5);

  /// A recommended value, as YAML.
  @$pb.TagNumber(6)
  $core.String get example => $_getSZ(5);
  @$pb.TagNumber(6)
  set example($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasExample() => $_has(5);
  @$pb.TagNumber(6)
  void clearExample() => $_clearField(6);

  /// Only read from the notebook's root .githeft.yaml.
  @$pb.TagNumber(7)
  $core.bool get rootOnly => $_getBF(6);
  @$pb.TagNumber(7)
  set rootOnly($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRootOnly() => $_has(6);
  @$pb.TagNumber(7)
  void clearRootOnly() => $_clearField(7);
}

class SetFolderSettingsRequest extends $pb.GeneratedMessage {
  factory SetFolderSettingsRequest({
    $core.String? notebookId,
    $core.String? folder,
    FolderSettings? settings,
  }) {
    final result = SetFolderSettingsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (folder != null) result.folder = folder;
    if (settings != null) result.settings = settings;
    return result;
  }

  SetFolderSettingsRequest._();

  factory SetFolderSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFolderSettingsRequest()..mergeFromBuffer(data, registry);
  factory SetFolderSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetFolderSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetFolderSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SetFolderSettingsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'folder')
    ..aOM<FolderSettings>(3, _omitFieldNames ? '' : 'settings',
        subBuilder: FolderSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFolderSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetFolderSettingsRequest copyWith(
          void Function(SetFolderSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as SetFolderSettingsRequest))
          as SetFolderSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetFolderSettingsRequest() / SetFolderSettingsRequest.new instead')
  static SetFolderSettingsRequest create() => SetFolderSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetFolderSettingsRequest._();
  @$core.override
  SetFolderSettingsRequest createEmptyInstance() =>
      SetFolderSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetFolderSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetFolderSettingsRequest>(
          SetFolderSettingsRequest.$_createMessage);
  static SetFolderSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get folder => $_getSZ(1);
  @$pb.TagNumber(2)
  set folder($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFolder() => $_has(1);
  @$pb.TagNumber(2)
  void clearFolder() => $_clearField(2);

  /// Replaces what the folder's .githeft.yaml sets; the file goes when it
  /// sets nothing any more. For the root, only the editor settings: the
  /// others are the notebook's (UpdateNotebook).
  @$pb.TagNumber(3)
  FolderSettings get settings => $_getN(2);
  @$pb.TagNumber(3)
  set settings(FolderSettings value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSettings() => $_has(2);
  @$pb.TagNumber(3)
  void clearSettings() => $_clearField(3);
  @$pb.TagNumber(3)
  FolderSettings ensureSettings() => $_ensure(2);
}

class GetNoteRequest extends $pb.GeneratedMessage {
  factory GetNoteRequest({
    $core.String? notebookId,
    $core.String? path,
  }) {
    final result = GetNoteRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    return result;
  }

  GetNoteRequest._();

  factory GetNoteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNoteRequest()..mergeFromBuffer(data, registry);
  factory GetNoteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNoteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetNoteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetNoteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNoteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNoteRequest copyWith(void Function(GetNoteRequest) updates) =>
      super.copyWith((message) => updates(message as GetNoteRequest))
          as GetNoteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetNoteRequest() / GetNoteRequest.new instead')
  static GetNoteRequest create() => GetNoteRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetNoteRequest._();
  @$core.override
  GetNoteRequest createEmptyInstance() => GetNoteRequest._();
  @$core.pragma('dart2js:noInline')
  static GetNoteRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetNoteRequest>(
          GetNoteRequest.$_createMessage);
  static GetNoteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);
}

class SaveNoteRequest extends $pb.GeneratedMessage {
  factory SaveNoteRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? folder,
    $core.String? content,
    $core.bool? raw,
    $core.String? baseRevision,
    $core.String? baseContent,
    TagList? tags,
    NoteType? type,
  }) {
    final result = SaveNoteRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (folder != null) result.folder = folder;
    if (content != null) result.content = content;
    if (raw != null) result.raw = raw;
    if (baseRevision != null) result.baseRevision = baseRevision;
    if (baseContent != null) result.baseContent = baseContent;
    if (tags != null) result.tags = tags;
    if (type != null) result.type = type;
    return result;
  }

  SaveNoteRequest._();

  factory SaveNoteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveNoteRequest()..mergeFromBuffer(data, registry);
  factory SaveNoteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveNoteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveNoteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SaveNoteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'folder')
    ..aOS(4, _omitFieldNames ? '' : 'content')
    ..aOB(5, _omitFieldNames ? '' : 'raw')
    ..aOS(6, _omitFieldNames ? '' : 'baseRevision')
    ..aOS(7, _omitFieldNames ? '' : 'baseContent')
    ..aOM<TagList>(8, _omitFieldNames ? '' : 'tags',
        subBuilder: TagList.$_createMessage)
    ..aE<NoteType>(9, _omitFieldNames ? '' : 'type',
        enumValues: NoteType.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveNoteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveNoteRequest copyWith(void Function(SaveNoteRequest) updates) =>
      super.copyWith((message) => updates(message as SaveNoteRequest))
          as SaveNoteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveNoteRequest() / SaveNoteRequest.new instead')
  static SaveNoteRequest create() => SaveNoteRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveNoteRequest._();
  @$core.override
  SaveNoteRequest createEmptyInstance() => SaveNoteRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveNoteRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveNoteRequest>(
          SaveNoteRequest.$_createMessage);
  static SaveNoteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Empty for a new note; the core picks a name in folder.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get folder => $_getSZ(2);
  @$pb.TagNumber(3)
  set folder($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFolder() => $_has(2);
  @$pb.TagNumber(3)
  void clearFolder() => $_clearField(3);

  /// New body, or with raw set the whole file.
  @$pb.TagNumber(4)
  $core.String get content => $_getSZ(3);
  @$pb.TagNumber(4)
  set content($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContent() => $_has(3);
  @$pb.TagNumber(4)
  void clearContent() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get raw => $_getBF(4);
  @$pb.TagNumber(5)
  set raw($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRaw() => $_has(4);
  @$pb.TagNumber(5)
  void clearRaw() => $_clearField(5);

  /// For an existing note: the revision and body the editor started from.
  /// When the file changed in between, the core merges both edits.
  @$pb.TagNumber(6)
  $core.String get baseRevision => $_getSZ(5);
  @$pb.TagNumber(6)
  set baseRevision($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBaseRevision() => $_has(5);
  @$pb.TagNumber(6)
  void clearBaseRevision() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get baseContent => $_getSZ(6);
  @$pb.TagNumber(7)
  set baseContent($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBaseContent() => $_has(6);
  @$pb.TagNumber(7)
  void clearBaseContent() => $_clearField(7);

  /// Replaces the tags in the front matter when set.
  @$pb.TagNumber(8)
  TagList get tags => $_getN(7);
  @$pb.TagNumber(8)
  set tags(TagList value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasTags() => $_has(7);
  @$pb.TagNumber(8)
  void clearTags() => $_clearField(8);
  @$pb.TagNumber(8)
  TagList ensureTags() => $_ensure(7);

  /// For a new note: its editor type. Journal entries are always named by
  /// date and time.
  @$pb.TagNumber(9)
  NoteType get type => $_getN(8);
  @$pb.TagNumber(9)
  set type(NoteType value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasType() => $_has(8);
  @$pb.TagNumber(9)
  void clearType() => $_clearField(9);
}

class UpdateNoteMetaRequest extends $pb.GeneratedMessage {
  factory UpdateNoteMetaRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.bool? pinned,
    NoteType? type,
    $core.bool? archived,
    $core.String? color,
    $core.String? remind,
  }) {
    final result = UpdateNoteMetaRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (pinned != null) result.pinned = pinned;
    if (type != null) result.type = type;
    if (archived != null) result.archived = archived;
    if (color != null) result.color = color;
    if (remind != null) result.remind = remind;
    return result;
  }

  UpdateNoteMetaRequest._();

  factory UpdateNoteMetaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateNoteMetaRequest()..mergeFromBuffer(data, registry);
  factory UpdateNoteMetaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateNoteMetaRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateNoteMetaRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: UpdateNoteMetaRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOB(3, _omitFieldNames ? '' : 'pinned')
    ..aE<NoteType>(4, _omitFieldNames ? '' : 'type',
        enumValues: NoteType.values)
    ..aOB(5, _omitFieldNames ? '' : 'archived')
    ..aOS(6, _omitFieldNames ? '' : 'color')
    ..aOS(7, _omitFieldNames ? '' : 'remind')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateNoteMetaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateNoteMetaRequest copyWith(
          void Function(UpdateNoteMetaRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateNoteMetaRequest))
          as UpdateNoteMetaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateNoteMetaRequest() / UpdateNoteMetaRequest.new instead')
  static UpdateNoteMetaRequest create() => UpdateNoteMetaRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateNoteMetaRequest._();
  @$core.override
  UpdateNoteMetaRequest createEmptyInstance() => UpdateNoteMetaRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateNoteMetaRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateNoteMetaRequest>(
          UpdateNoteMetaRequest.$_createMessage);
  static UpdateNoteMetaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get pinned => $_getBF(2);
  @$pb.TagNumber(3)
  set pinned($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPinned() => $_has(2);
  @$pb.TagNumber(3)
  void clearPinned() => $_clearField(3);

  @$pb.TagNumber(4)
  NoteType get type => $_getN(3);
  @$pb.TagNumber(4)
  set type(NoteType value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasType() => $_has(3);
  @$pb.TagNumber(4)
  void clearType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get archived => $_getBF(4);
  @$pb.TagNumber(5)
  set archived($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasArchived() => $_has(4);
  @$pb.TagNumber(5)
  void clearArchived() => $_clearField(5);

  /// Empty removes the colour.
  @$pb.TagNumber(6)
  $core.String get color => $_getSZ(5);
  @$pb.TagNumber(6)
  set color($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasColor() => $_has(5);
  @$pb.TagNumber(6)
  void clearColor() => $_clearField(6);

  /// The front matter "remind" value, as Reminder.text has it; empty
  /// removes the reminder.
  @$pb.TagNumber(7)
  $core.String get remind => $_getSZ(6);
  @$pb.TagNumber(7)
  set remind($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRemind() => $_has(6);
  @$pb.TagNumber(7)
  void clearRemind() => $_clearField(7);
}

class AddAttachmentRequest extends $pb.GeneratedMessage {
  factory AddAttachmentRequest({
    $core.String? notebookId,
    $core.String? notePath,
    $core.String? folder,
    $core.String? fileName,
    $core.List<$core.int>? data,
    $core.bool? keepName,
  }) {
    final result = AddAttachmentRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (notePath != null) result.notePath = notePath;
    if (folder != null) result.folder = folder;
    if (fileName != null) result.fileName = fileName;
    if (data != null) result.data = data;
    if (keepName != null) result.keepName = keepName;
    return result;
  }

  AddAttachmentRequest._();

  factory AddAttachmentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddAttachmentRequest()..mergeFromBuffer(data, registry);
  factory AddAttachmentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddAttachmentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddAttachmentRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: AddAttachmentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'notePath')
    ..aOS(3, _omitFieldNames ? '' : 'folder')
    ..aOS(4, _omitFieldNames ? '' : 'fileName')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOB(6, _omitFieldNames ? '' : 'keepName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddAttachmentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddAttachmentRequest copyWith(void Function(AddAttachmentRequest) updates) =>
      super.copyWith((message) => updates(message as AddAttachmentRequest))
          as AddAttachmentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddAttachmentRequest() / AddAttachmentRequest.new instead')
  static AddAttachmentRequest create() => AddAttachmentRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddAttachmentRequest._();
  @$core.override
  AddAttachmentRequest createEmptyInstance() => AddAttachmentRequest._();
  @$core.pragma('dart2js:noInline')
  static AddAttachmentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddAttachmentRequest>(
          AddAttachmentRequest.$_createMessage);
  static AddAttachmentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// The note the file is for; it goes into the note's folder. For a note
  /// that is not saved yet, give its folder instead.
  @$pb.TagNumber(2)
  $core.String get notePath => $_getSZ(1);
  @$pb.TagNumber(2)
  set notePath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNotePath() => $_has(1);
  @$pb.TagNumber(2)
  void clearNotePath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get folder => $_getSZ(2);
  @$pb.TagNumber(3)
  set folder($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFolder() => $_has(2);
  @$pb.TagNumber(3)
  void clearFolder() => $_clearField(3);

  /// Original name, for the extension; the stored name gets a date.
  @$pb.TagNumber(4)
  $core.String get fileName => $_getSZ(3);
  @$pb.TagNumber(4)
  set fileName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFileName() => $_has(3);
  @$pb.TagNumber(4)
  void clearFileName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get data => $_getN(4);
  @$pb.TagNumber(5)
  set data($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasData() => $_has(4);
  @$pb.TagNumber(5)
  void clearData() => $_clearField(5);

  /// Keeps the original name (numbered if taken) and puts the file into
  /// exactly the given folder, "" being the root: a file dropped into a
  /// folder.
  @$pb.TagNumber(6)
  $core.bool get keepName => $_getBF(5);
  @$pb.TagNumber(6)
  set keepName($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasKeepName() => $_has(5);
  @$pb.TagNumber(6)
  void clearKeepName() => $_clearField(6);
}

class AddAttachmentResponse extends $pb.GeneratedMessage {
  factory AddAttachmentResponse({
    $core.String? path,
    $core.String? markdown,
  }) {
    final result = AddAttachmentResponse._();
    if (path != null) result.path = path;
    if (markdown != null) result.markdown = markdown;
    return result;
  }

  AddAttachmentResponse._();

  factory AddAttachmentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddAttachmentResponse()..mergeFromBuffer(data, registry);
  factory AddAttachmentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddAttachmentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddAttachmentResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: AddAttachmentResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'markdown')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddAttachmentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddAttachmentResponse copyWith(
          void Function(AddAttachmentResponse) updates) =>
      super.copyWith((message) => updates(message as AddAttachmentResponse))
          as AddAttachmentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddAttachmentResponse() / AddAttachmentResponse.new instead')
  static AddAttachmentResponse create() => AddAttachmentResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddAttachmentResponse._();
  @$core.override
  AddAttachmentResponse createEmptyInstance() => AddAttachmentResponse._();
  @$core.pragma('dart2js:noInline')
  static AddAttachmentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddAttachmentResponse>(
          AddAttachmentResponse.$_createMessage);
  static AddAttachmentResponse? _defaultInstance;

  /// Path in the notebook.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// Markdown to insert into the note: ![Image](./name.jpg)
  @$pb.TagNumber(2)
  $core.String get markdown => $_getSZ(1);
  @$pb.TagNumber(2)
  set markdown($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMarkdown() => $_has(1);
  @$pb.TagNumber(2)
  void clearMarkdown() => $_clearField(2);
}

class GetFileRequest extends $pb.GeneratedMessage {
  factory GetFileRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? commit,
    $core.bool? editor,
  }) {
    final result = GetFileRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (commit != null) result.commit = commit;
    if (editor != null) result.editor = editor;
    return result;
  }

  GetFileRequest._();

  factory GetFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileRequest()..mergeFromBuffer(data, registry);
  factory GetFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetFileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'commit')
    ..aOB(4, _omitFieldNames ? '' : 'editor')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileRequest copyWith(void Function(GetFileRequest) updates) =>
      super.copyWith((message) => updates(message as GetFileRequest))
          as GetFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetFileRequest() / GetFileRequest.new instead')
  static GetFileRequest create() => GetFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetFileRequest._();
  @$core.override
  GetFileRequest createEmptyInstance() => GetFileRequest._();
  @$core.pragma('dart2js:noInline')
  static GetFileRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetFileRequest>(
          GetFileRequest.$_createMessage);
  static GetFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// The file as it was at this commit instead of now.
  @$pb.TagNumber(3)
  $core.String get commit => $_getSZ(2);
  @$pb.TagNumber(3)
  set commit($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCommit() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommit() => $_clearField(3);

  /// Also the editor settings .editorconfig files give it, for editing it
  /// as text.
  @$pb.TagNumber(4)
  $core.bool get editor => $_getBF(3);
  @$pb.TagNumber(4)
  set editor($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEditor() => $_has(3);
  @$pb.TagNumber(4)
  void clearEditor() => $_clearField(4);
}

class GetFileResponse extends $pb.GeneratedMessage {
  factory GetFileResponse({
    $core.List<$core.int>? data,
    $core.String? mimeType,
    $core.String? revision,
    EditorSettings? editor,
  }) {
    final result = GetFileResponse._();
    if (data != null) result.data = data;
    if (mimeType != null) result.mimeType = mimeType;
    if (revision != null) result.revision = revision;
    if (editor != null) result.editor = editor;
    return result;
  }

  GetFileResponse._();

  factory GetFileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileResponse()..mergeFromBuffer(data, registry);
  factory GetFileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFileResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetFileResponse.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'mimeType')
    ..aOS(3, _omitFieldNames ? '' : 'revision')
    ..aOM<EditorSettings>(4, _omitFieldNames ? '' : 'editor',
        subBuilder: EditorSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileResponse copyWith(void Function(GetFileResponse) updates) =>
      super.copyWith((message) => updates(message as GetFileResponse))
          as GetFileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetFileResponse() / GetFileResponse.new instead')
  static GetFileResponse create() => GetFileResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetFileResponse._();
  @$core.override
  GetFileResponse createEmptyInstance() => GetFileResponse._();
  @$core.pragma('dart2js:noInline')
  static GetFileResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetFileResponse>(
          GetFileResponse.$_createMessage);
  static GetFileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get mimeType => $_getSZ(1);
  @$pb.TagNumber(2)
  set mimeType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMimeType() => $_has(1);
  @$pb.TagNumber(2)
  void clearMimeType() => $_clearField(2);

  /// Changes whenever the file changes, like Note.revision; empty for an
  /// older version.
  @$pb.TagNumber(3)
  $core.String get revision => $_getSZ(2);
  @$pb.TagNumber(3)
  set revision($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRevision() => $_has(2);
  @$pb.TagNumber(3)
  void clearRevision() => $_clearField(3);

  /// With GetFileRequest.editor: only what .editorconfig sets.
  @$pb.TagNumber(4)
  EditorSettings get editor => $_getN(3);
  @$pb.TagNumber(4)
  set editor(EditorSettings value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasEditor() => $_has(3);
  @$pb.TagNumber(4)
  void clearEditor() => $_clearField(4);
  @$pb.TagNumber(4)
  EditorSettings ensureEditor() => $_ensure(3);
}

class SaveFileRequest extends $pb.GeneratedMessage {
  factory SaveFileRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? text,
    $core.String? baseRevision,
    $core.String? baseText,
  }) {
    final result = SaveFileRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (text != null) result.text = text;
    if (baseRevision != null) result.baseRevision = baseRevision;
    if (baseText != null) result.baseText = baseText;
    return result;
  }

  SaveFileRequest._();

  factory SaveFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveFileRequest()..mergeFromBuffer(data, registry);
  factory SaveFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveFileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SaveFileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..aOS(4, _omitFieldNames ? '' : 'baseRevision')
    ..aOS(5, _omitFieldNames ? '' : 'baseText')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveFileRequest copyWith(void Function(SaveFileRequest) updates) =>
      super.copyWith((message) => updates(message as SaveFileRequest))
          as SaveFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveFileRequest() / SaveFileRequest.new instead')
  static SaveFileRequest create() => SaveFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveFileRequest._();
  @$core.override
  SaveFileRequest createEmptyInstance() => SaveFileRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveFileRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveFileRequest>(
          SaveFileRequest.$_createMessage);
  static SaveFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// An existing file that is no note.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);

  /// The revision and text the editor started from. When the file changed
  /// in between, the core merges both edits.
  @$pb.TagNumber(4)
  $core.String get baseRevision => $_getSZ(3);
  @$pb.TagNumber(4)
  set baseRevision($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBaseRevision() => $_has(3);
  @$pb.TagNumber(4)
  void clearBaseRevision() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get baseText => $_getSZ(4);
  @$pb.TagNumber(5)
  set baseText($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBaseText() => $_has(4);
  @$pb.TagNumber(5)
  void clearBaseText() => $_clearField(5);
}

class SaveFileResponse extends $pb.GeneratedMessage {
  factory SaveFileResponse({
    $core.String? text,
    $core.String? revision,
    $core.String? conflictCopy,
  }) {
    final result = SaveFileResponse._();
    if (text != null) result.text = text;
    if (revision != null) result.revision = revision;
    if (conflictCopy != null) result.conflictCopy = conflictCopy;
    return result;
  }

  SaveFileResponse._();

  factory SaveFileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveFileResponse()..mergeFromBuffer(data, registry);
  factory SaveFileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveFileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveFileResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SaveFileResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..aOS(2, _omitFieldNames ? '' : 'revision')
    ..aOS(3, _omitFieldNames ? '' : 'conflictCopy')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveFileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveFileResponse copyWith(void Function(SaveFileResponse) updates) =>
      super.copyWith((message) => updates(message as SaveFileResponse))
          as SaveFileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveFileResponse() / SaveFileResponse.new instead')
  static SaveFileResponse create() => SaveFileResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveFileResponse._();
  @$core.override
  SaveFileResponse createEmptyInstance() => SaveFileResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveFileResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveFileResponse>(
          SaveFileResponse.$_createMessage);
  static SaveFileResponse? _defaultInstance;

  /// The file as saved, with merged edits.
  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get revision => $_getSZ(1);
  @$pb.TagNumber(2)
  set revision($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRevision() => $_has(1);
  @$pb.TagNumber(2)
  void clearRevision() => $_clearField(2);

  /// The file had changed and the edits could not be merged line by line;
  /// the other version was saved as conflict_copy next to it.
  @$pb.TagNumber(3)
  $core.String get conflictCopy => $_getSZ(2);
  @$pb.TagNumber(3)
  set conflictCopy($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConflictCopy() => $_has(2);
  @$pb.TagNumber(3)
  void clearConflictCopy() => $_clearField(3);
}

class ResolveLinkRequest extends $pb.GeneratedMessage {
  factory ResolveLinkRequest({
    $core.String? notebookId,
    $core.String? fromPath,
    $core.String? target,
  }) {
    final result = ResolveLinkRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (fromPath != null) result.fromPath = fromPath;
    if (target != null) result.target = target;
    return result;
  }

  ResolveLinkRequest._();

  factory ResolveLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveLinkRequest()..mergeFromBuffer(data, registry);
  factory ResolveLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveLinkRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ResolveLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'fromPath')
    ..aOS(3, _omitFieldNames ? '' : 'target')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveLinkRequest copyWith(void Function(ResolveLinkRequest) updates) =>
      super.copyWith((message) => updates(message as ResolveLinkRequest))
          as ResolveLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResolveLinkRequest() / ResolveLinkRequest.new instead')
  static ResolveLinkRequest create() => ResolveLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResolveLinkRequest._();
  @$core.override
  ResolveLinkRequest createEmptyInstance() => ResolveLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveLinkRequest>(
          ResolveLinkRequest.$_createMessage);
  static ResolveLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// The note the link is in.
  @$pb.TagNumber(2)
  $core.String get fromPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set fromPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFromPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearFromPath() => $_clearField(2);

  /// "[[target]]" without brackets, or the href of a Markdown link.
  @$pb.TagNumber(3)
  $core.String get target => $_getSZ(2);
  @$pb.TagNumber(3)
  set target($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTarget() => $_has(2);
  @$pb.TagNumber(3)
  void clearTarget() => $_clearField(3);
}

class ResolveLinkResponse extends $pb.GeneratedMessage {
  factory ResolveLinkResponse({
    $core.String? path,
    $core.String? file,
  }) {
    final result = ResolveLinkResponse._();
    if (path != null) result.path = path;
    if (file != null) result.file = file;
    return result;
  }

  ResolveLinkResponse._();

  factory ResolveLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveLinkResponse()..mergeFromBuffer(data, registry);
  factory ResolveLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveLinkResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ResolveLinkResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'file')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveLinkResponse copyWith(void Function(ResolveLinkResponse) updates) =>
      super.copyWith((message) => updates(message as ResolveLinkResponse))
          as ResolveLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ResolveLinkResponse() / ResolveLinkResponse.new instead')
  static ResolveLinkResponse create() => ResolveLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResolveLinkResponse._();
  @$core.override
  ResolveLinkResponse createEmptyInstance() => ResolveLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static ResolveLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveLinkResponse>(
          ResolveLinkResponse.$_createMessage);
  static ResolveLinkResponse? _defaultInstance;

  /// Empty when no note matches.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// Without a note: the file that is no note (an image, a PDF, …) the link
  /// points to, if it exists.
  @$pb.TagNumber(2)
  $core.String get file => $_getSZ(1);
  @$pb.TagNumber(2)
  set file($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFile() => $_has(1);
  @$pb.TagNumber(2)
  void clearFile() => $_clearField(2);
}

class GetBacklinksRequest extends $pb.GeneratedMessage {
  factory GetBacklinksRequest({
    $core.String? notebookId,
    $core.String? path,
  }) {
    final result = GetBacklinksRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    return result;
  }

  GetBacklinksRequest._();

  factory GetBacklinksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBacklinksRequest()..mergeFromBuffer(data, registry);
  factory GetBacklinksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBacklinksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBacklinksRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetBacklinksRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBacklinksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBacklinksRequest copyWith(void Function(GetBacklinksRequest) updates) =>
      super.copyWith((message) => updates(message as GetBacklinksRequest))
          as GetBacklinksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetBacklinksRequest() / GetBacklinksRequest.new instead')
  static GetBacklinksRequest create() => GetBacklinksRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetBacklinksRequest._();
  @$core.override
  GetBacklinksRequest createEmptyInstance() => GetBacklinksRequest._();
  @$core.pragma('dart2js:noInline')
  static GetBacklinksRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBacklinksRequest>(
          GetBacklinksRequest.$_createMessage);
  static GetBacklinksRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);
}

class GetBacklinksResponse extends $pb.GeneratedMessage {
  factory GetBacklinksResponse({
    $core.Iterable<NoteSummary>? notes,
  }) {
    final result = GetBacklinksResponse._();
    if (notes != null) result.notes.addAll(notes);
    return result;
  }

  GetBacklinksResponse._();

  factory GetBacklinksResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBacklinksResponse()..mergeFromBuffer(data, registry);
  factory GetBacklinksResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBacklinksResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBacklinksResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetBacklinksResponse.$_createMessage)
    ..pPM<NoteSummary>(1, _omitFieldNames ? '' : 'notes',
        subBuilder: NoteSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBacklinksResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBacklinksResponse copyWith(void Function(GetBacklinksResponse) updates) =>
      super.copyWith((message) => updates(message as GetBacklinksResponse))
          as GetBacklinksResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBacklinksResponse() / GetBacklinksResponse.new instead')
  static GetBacklinksResponse create() => GetBacklinksResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetBacklinksResponse._();
  @$core.override
  GetBacklinksResponse createEmptyInstance() => GetBacklinksResponse._();
  @$core.pragma('dart2js:noInline')
  static GetBacklinksResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBacklinksResponse>(
          GetBacklinksResponse.$_createMessage);
  static GetBacklinksResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<NoteSummary> get notes => $_getList(0);
}

class GetBrokenLinksRequest extends $pb.GeneratedMessage {
  factory GetBrokenLinksRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? text,
  }) {
    final result = GetBrokenLinksRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (text != null) result.text = text;
    return result;
  }

  GetBrokenLinksRequest._();

  factory GetBrokenLinksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBrokenLinksRequest()..mergeFromBuffer(data, registry);
  factory GetBrokenLinksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBrokenLinksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBrokenLinksRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetBrokenLinksRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBrokenLinksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBrokenLinksRequest copyWith(
          void Function(GetBrokenLinksRequest) updates) =>
      super.copyWith((message) => updates(message as GetBrokenLinksRequest))
          as GetBrokenLinksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBrokenLinksRequest() / GetBrokenLinksRequest.new instead')
  static GetBrokenLinksRequest create() => GetBrokenLinksRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetBrokenLinksRequest._();
  @$core.override
  GetBrokenLinksRequest createEmptyInstance() => GetBrokenLinksRequest._();
  @$core.pragma('dart2js:noInline')
  static GetBrokenLinksRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBrokenLinksRequest>(
          GetBrokenLinksRequest.$_createMessage);
  static GetBrokenLinksRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Only the links of this note; empty for every note.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// The note's text as it is being edited, checked in place of its file.
  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);
}

class BrokenLink extends $pb.GeneratedMessage {
  factory BrokenLink({
    $core.String? path,
    $core.int? line,
    $core.int? start,
    $core.int? end,
    $core.String? target,
    $core.String? reason,
    $core.String? lineText,
  }) {
    final result = BrokenLink._();
    if (path != null) result.path = path;
    if (line != null) result.line = line;
    if (start != null) result.start = start;
    if (end != null) result.end = end;
    if (target != null) result.target = target;
    if (reason != null) result.reason = reason;
    if (lineText != null) result.lineText = lineText;
    return result;
  }

  BrokenLink._();

  factory BrokenLink.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BrokenLink()..mergeFromBuffer(data, registry);
  factory BrokenLink.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BrokenLink()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BrokenLink',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: BrokenLink.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aI(2, _omitFieldNames ? '' : 'line')
    ..aI(3, _omitFieldNames ? '' : 'start')
    ..aI(4, _omitFieldNames ? '' : 'end')
    ..aOS(5, _omitFieldNames ? '' : 'target')
    ..aOS(6, _omitFieldNames ? '' : 'reason')
    ..aOS(7, _omitFieldNames ? '' : 'lineText')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BrokenLink clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BrokenLink copyWith(void Function(BrokenLink) updates) =>
      super.copyWith((message) => updates(message as BrokenLink)) as BrokenLink;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BrokenLink() / BrokenLink.new instead')
  static BrokenLink create() => BrokenLink._();
  static $pb.GeneratedMessage $_createMessage() => BrokenLink._();
  @$core.override
  BrokenLink createEmptyInstance() => BrokenLink._();
  @$core.pragma('dart2js:noInline')
  static BrokenLink getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BrokenLink>(BrokenLink.$_createMessage);
  static BrokenLink? _defaultInstance;

  /// The note the link is in.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// The line (from 0) and where the link's destination is in it, in UTF-16
  /// code units: the target and its #heading, without |alias.
  @$pb.TagNumber(2)
  $core.int get line => $_getIZ(1);
  @$pb.TagNumber(2)
  set line($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLine() => $_has(1);
  @$pb.TagNumber(2)
  void clearLine() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get start => $_getIZ(2);
  @$pb.TagNumber(3)
  set start($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStart() => $_has(2);
  @$pb.TagNumber(3)
  void clearStart() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get end => $_getIZ(3);
  @$pb.TagNumber(4)
  set end($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEnd() => $_has(3);
  @$pb.TagNumber(4)
  void clearEnd() => $_clearField(4);

  /// The destination as written, and what is wrong with it.
  @$pb.TagNumber(5)
  $core.String get target => $_getSZ(4);
  @$pb.TagNumber(5)
  set target($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTarget() => $_has(4);
  @$pb.TagNumber(5)
  void clearTarget() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get reason => $_getSZ(5);
  @$pb.TagNumber(6)
  set reason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearReason() => $_clearField(6);

  /// The line, to show the link in its place.
  @$pb.TagNumber(7)
  $core.String get lineText => $_getSZ(6);
  @$pb.TagNumber(7)
  set lineText($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLineText() => $_has(6);
  @$pb.TagNumber(7)
  void clearLineText() => $_clearField(7);
}

class GetBrokenLinksResponse extends $pb.GeneratedMessage {
  factory GetBrokenLinksResponse({
    $core.Iterable<BrokenLink>? links,
  }) {
    final result = GetBrokenLinksResponse._();
    if (links != null) result.links.addAll(links);
    return result;
  }

  GetBrokenLinksResponse._();

  factory GetBrokenLinksResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBrokenLinksResponse()..mergeFromBuffer(data, registry);
  factory GetBrokenLinksResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBrokenLinksResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBrokenLinksResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetBrokenLinksResponse.$_createMessage)
    ..pPM<BrokenLink>(1, _omitFieldNames ? '' : 'links',
        subBuilder: BrokenLink.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBrokenLinksResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBrokenLinksResponse copyWith(
          void Function(GetBrokenLinksResponse) updates) =>
      super.copyWith((message) => updates(message as GetBrokenLinksResponse))
          as GetBrokenLinksResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBrokenLinksResponse() / GetBrokenLinksResponse.new instead')
  static GetBrokenLinksResponse create() => GetBrokenLinksResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetBrokenLinksResponse._();
  @$core.override
  GetBrokenLinksResponse createEmptyInstance() => GetBrokenLinksResponse._();
  @$core.pragma('dart2js:noInline')
  static GetBrokenLinksResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBrokenLinksResponse>(
          GetBrokenLinksResponse.$_createMessage);
  static GetBrokenLinksResponse? _defaultInstance;

  /// In the order of the notes' paths and the links in them.
  @$pb.TagNumber(1)
  $pb.PbList<BrokenLink> get links => $_getList(0);
}

class GetMarkdownProblemsRequest extends $pb.GeneratedMessage {
  factory GetMarkdownProblemsRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? text,
  }) {
    final result = GetMarkdownProblemsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (text != null) result.text = text;
    return result;
  }

  GetMarkdownProblemsRequest._();

  factory GetMarkdownProblemsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMarkdownProblemsRequest()..mergeFromBuffer(data, registry);
  factory GetMarkdownProblemsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMarkdownProblemsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMarkdownProblemsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetMarkdownProblemsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMarkdownProblemsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMarkdownProblemsRequest copyWith(
          void Function(GetMarkdownProblemsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetMarkdownProblemsRequest))
          as GetMarkdownProblemsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetMarkdownProblemsRequest() / GetMarkdownProblemsRequest.new instead')
  static GetMarkdownProblemsRequest create() => GetMarkdownProblemsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetMarkdownProblemsRequest._();
  @$core.override
  GetMarkdownProblemsRequest createEmptyInstance() =>
      GetMarkdownProblemsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetMarkdownProblemsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMarkdownProblemsRequest>(
          GetMarkdownProblemsRequest.$_createMessage);
  static GetMarkdownProblemsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Only this note; empty for every note.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// The note's text as it is being edited, checked in place of its file.
  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);
}

class MarkdownProblem extends $pb.GeneratedMessage {
  factory MarkdownProblem({
    $core.String? path,
    $core.int? line,
    $core.int? start,
    $core.int? end,
    $core.String? rule,
    $core.String? alias,
    $core.String? message,
    $core.String? lineText,
    MarkdownFix? fix,
  }) {
    final result = MarkdownProblem._();
    if (path != null) result.path = path;
    if (line != null) result.line = line;
    if (start != null) result.start = start;
    if (end != null) result.end = end;
    if (rule != null) result.rule = rule;
    if (alias != null) result.alias = alias;
    if (message != null) result.message = message;
    if (lineText != null) result.lineText = lineText;
    if (fix != null) result.fix = fix;
    return result;
  }

  MarkdownProblem._();

  factory MarkdownProblem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkdownProblem()..mergeFromBuffer(data, registry);
  factory MarkdownProblem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkdownProblem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkdownProblem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MarkdownProblem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aI(2, _omitFieldNames ? '' : 'line')
    ..aI(3, _omitFieldNames ? '' : 'start')
    ..aI(4, _omitFieldNames ? '' : 'end')
    ..aOS(5, _omitFieldNames ? '' : 'rule')
    ..aOS(6, _omitFieldNames ? '' : 'alias')
    ..aOS(7, _omitFieldNames ? '' : 'message')
    ..aOS(8, _omitFieldNames ? '' : 'lineText')
    ..aOM<MarkdownFix>(9, _omitFieldNames ? '' : 'fix',
        subBuilder: MarkdownFix.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkdownProblem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkdownProblem copyWith(void Function(MarkdownProblem) updates) =>
      super.copyWith((message) => updates(message as MarkdownProblem))
          as MarkdownProblem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MarkdownProblem() / MarkdownProblem.new instead')
  static MarkdownProblem create() => MarkdownProblem._();
  static $pb.GeneratedMessage $_createMessage() => MarkdownProblem._();
  @$core.override
  MarkdownProblem createEmptyInstance() => MarkdownProblem._();
  @$core.pragma('dart2js:noInline')
  static MarkdownProblem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MarkdownProblem>(
          MarkdownProblem.$_createMessage);
  static MarkdownProblem? _defaultInstance;

  /// The note it is in.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// The line (from 0) and where the problem is in it, in UTF-16 code
  /// units.
  @$pb.TagNumber(2)
  $core.int get line => $_getIZ(1);
  @$pb.TagNumber(2)
  set line($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLine() => $_has(1);
  @$pb.TagNumber(2)
  void clearLine() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get start => $_getIZ(2);
  @$pb.TagNumber(3)
  set start($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStart() => $_has(2);
  @$pb.TagNumber(3)
  void clearStart() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get end => $_getIZ(3);
  @$pb.TagNumber(4)
  set end($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEnd() => $_has(3);
  @$pb.TagNumber(4)
  void clearEnd() => $_clearField(4);

  /// The rule, like MD001, its name, like heading-increment, and what is
  /// wrong.
  @$pb.TagNumber(5)
  $core.String get rule => $_getSZ(4);
  @$pb.TagNumber(5)
  set rule($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRule() => $_has(4);
  @$pb.TagNumber(5)
  void clearRule() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get alias => $_getSZ(5);
  @$pb.TagNumber(6)
  set alias($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAlias() => $_has(5);
  @$pb.TagNumber(6)
  void clearAlias() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get message => $_getSZ(6);
  @$pb.TagNumber(7)
  set message($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMessage() => $_has(6);
  @$pb.TagNumber(7)
  void clearMessage() => $_clearField(7);

  /// The line, to show the problem in its place.
  @$pb.TagNumber(8)
  $core.String get lineText => $_getSZ(7);
  @$pb.TagNumber(8)
  set lineText($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLineText() => $_has(7);
  @$pb.TagNumber(8)
  void clearLineText() => $_clearField(8);

  @$pb.TagNumber(9)
  MarkdownFix get fix => $_getN(8);
  @$pb.TagNumber(9)
  set fix(MarkdownFix value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasFix() => $_has(8);
  @$pb.TagNumber(9)
  void clearFix() => $_clearField(9);
  @$pb.TagNumber(9)
  MarkdownFix ensureFix() => $_ensure(8);
}

/// An edit that mends a problem: the text to put in place of a range of the
/// note's text (in UTF-16 code units), and what it does, like "Make it
/// level 3".
class MarkdownFix extends $pb.GeneratedMessage {
  factory MarkdownFix({
    $core.int? start,
    $core.int? end,
    $core.String? text,
    $core.String? title,
  }) {
    final result = MarkdownFix._();
    if (start != null) result.start = start;
    if (end != null) result.end = end;
    if (text != null) result.text = text;
    if (title != null) result.title = title;
    return result;
  }

  MarkdownFix._();

  factory MarkdownFix.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkdownFix()..mergeFromBuffer(data, registry);
  factory MarkdownFix.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkdownFix()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkdownFix',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MarkdownFix.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'start')
    ..aI(2, _omitFieldNames ? '' : 'end')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..aOS(4, _omitFieldNames ? '' : 'title')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkdownFix clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkdownFix copyWith(void Function(MarkdownFix) updates) =>
      super.copyWith((message) => updates(message as MarkdownFix))
          as MarkdownFix;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MarkdownFix() / MarkdownFix.new instead')
  static MarkdownFix create() => MarkdownFix._();
  static $pb.GeneratedMessage $_createMessage() => MarkdownFix._();
  @$core.override
  MarkdownFix createEmptyInstance() => MarkdownFix._();
  @$core.pragma('dart2js:noInline')
  static MarkdownFix getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MarkdownFix>(
          MarkdownFix.$_createMessage);
  static MarkdownFix? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get start => $_getIZ(0);
  @$pb.TagNumber(1)
  set start($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStart() => $_has(0);
  @$pb.TagNumber(1)
  void clearStart() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get end => $_getIZ(1);
  @$pb.TagNumber(2)
  set end($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEnd() => $_has(1);
  @$pb.TagNumber(2)
  void clearEnd() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get title => $_getSZ(3);
  @$pb.TagNumber(4)
  set title($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearTitle() => $_clearField(4);
}

class GetMarkdownProblemsResponse extends $pb.GeneratedMessage {
  factory GetMarkdownProblemsResponse({
    $core.Iterable<MarkdownProblem>? problems,
    $core.String? config,
    $core.String? configError,
  }) {
    final result = GetMarkdownProblemsResponse._();
    if (problems != null) result.problems.addAll(problems);
    if (config != null) result.config = config;
    if (configError != null) result.configError = configError;
    return result;
  }

  GetMarkdownProblemsResponse._();

  factory GetMarkdownProblemsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMarkdownProblemsResponse()..mergeFromBuffer(data, registry);
  factory GetMarkdownProblemsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMarkdownProblemsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMarkdownProblemsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetMarkdownProblemsResponse.$_createMessage)
    ..pPM<MarkdownProblem>(1, _omitFieldNames ? '' : 'problems',
        subBuilder: MarkdownProblem.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'config')
    ..aOS(3, _omitFieldNames ? '' : 'configError')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMarkdownProblemsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMarkdownProblemsResponse copyWith(
          void Function(GetMarkdownProblemsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetMarkdownProblemsResponse))
          as GetMarkdownProblemsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetMarkdownProblemsResponse() / GetMarkdownProblemsResponse.new instead')
  static GetMarkdownProblemsResponse create() =>
      GetMarkdownProblemsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetMarkdownProblemsResponse._();
  @$core.override
  GetMarkdownProblemsResponse createEmptyInstance() =>
      GetMarkdownProblemsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetMarkdownProblemsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMarkdownProblemsResponse>(
          GetMarkdownProblemsResponse.$_createMessage);
  static GetMarkdownProblemsResponse? _defaultInstance;

  /// In the order of the notes' paths and the problems in them.
  @$pb.TagNumber(1)
  $pb.PbList<MarkdownProblem> get problems => $_getList(0);

  /// The configuration file the note is checked with (for one note), or
  /// empty for the built-in rules; and why it could not be read, when it
  /// could not (the built-in rules are used then).
  @$pb.TagNumber(2)
  $core.String get config => $_getSZ(1);
  @$pb.TagNumber(2)
  set config($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasConfig() => $_has(1);
  @$pb.TagNumber(2)
  void clearConfig() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get configError => $_getSZ(2);
  @$pb.TagNumber(3)
  set configError($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConfigError() => $_has(2);
  @$pb.TagNumber(3)
  void clearConfigError() => $_clearField(3);
}

class ListLinkTargetsRequest extends $pb.GeneratedMessage {
  factory ListLinkTargetsRequest({
    $core.String? notebookId,
  }) {
    final result = ListLinkTargetsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  ListLinkTargetsRequest._();

  factory ListLinkTargetsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLinkTargetsRequest()..mergeFromBuffer(data, registry);
  factory ListLinkTargetsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLinkTargetsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListLinkTargetsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListLinkTargetsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLinkTargetsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLinkTargetsRequest copyWith(
          void Function(ListLinkTargetsRequest) updates) =>
      super.copyWith((message) => updates(message as ListLinkTargetsRequest))
          as ListLinkTargetsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListLinkTargetsRequest() / ListLinkTargetsRequest.new instead')
  static ListLinkTargetsRequest create() => ListLinkTargetsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListLinkTargetsRequest._();
  @$core.override
  ListLinkTargetsRequest createEmptyInstance() => ListLinkTargetsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListLinkTargetsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListLinkTargetsRequest>(
          ListLinkTargetsRequest.$_createMessage);
  static ListLinkTargetsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class LinkTarget extends $pb.GeneratedMessage {
  factory LinkTarget({
    $core.String? path,
    $core.String? title,
    $core.bool? note,
  }) {
    final result = LinkTarget._();
    if (path != null) result.path = path;
    if (title != null) result.title = title;
    if (note != null) result.note = note;
    return result;
  }

  LinkTarget._();

  factory LinkTarget.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkTarget()..mergeFromBuffer(data, registry);
  factory LinkTarget.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkTarget()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkTarget',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: LinkTarget.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOB(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkTarget clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkTarget copyWith(void Function(LinkTarget) updates) =>
      super.copyWith((message) => updates(message as LinkTarget)) as LinkTarget;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LinkTarget() / LinkTarget.new instead')
  static LinkTarget create() => LinkTarget._();
  static $pb.GeneratedMessage $_createMessage() => LinkTarget._();
  @$core.override
  LinkTarget createEmptyInstance() => LinkTarget._();
  @$core.pragma('dart2js:noInline')
  static LinkTarget getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkTarget>(LinkTarget.$_createMessage);
  static LinkTarget? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// Notes have a title; other files do not.
  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get note => $_getBF(2);
  @$pb.TagNumber(3)
  set note($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class ListLinkTargetsResponse extends $pb.GeneratedMessage {
  factory ListLinkTargetsResponse({
    $core.Iterable<LinkTarget>? targets,
  }) {
    final result = ListLinkTargetsResponse._();
    if (targets != null) result.targets.addAll(targets);
    return result;
  }

  ListLinkTargetsResponse._();

  factory ListLinkTargetsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLinkTargetsResponse()..mergeFromBuffer(data, registry);
  factory ListLinkTargetsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLinkTargetsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListLinkTargetsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListLinkTargetsResponse.$_createMessage)
    ..pPM<LinkTarget>(1, _omitFieldNames ? '' : 'targets',
        subBuilder: LinkTarget.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLinkTargetsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLinkTargetsResponse copyWith(
          void Function(ListLinkTargetsResponse) updates) =>
      super.copyWith((message) => updates(message as ListLinkTargetsResponse))
          as ListLinkTargetsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListLinkTargetsResponse() / ListLinkTargetsResponse.new instead')
  static ListLinkTargetsResponse create() => ListLinkTargetsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListLinkTargetsResponse._();
  @$core.override
  ListLinkTargetsResponse createEmptyInstance() => ListLinkTargetsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListLinkTargetsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListLinkTargetsResponse>(
          ListLinkTargetsResponse.$_createMessage);
  static ListLinkTargetsResponse? _defaultInstance;

  /// Sorted by path.
  @$pb.TagNumber(1)
  $pb.PbList<LinkTarget> get targets => $_getList(0);
}

class CheckSpellingRequest extends $pb.GeneratedMessage {
  factory CheckSpellingRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? text,
    $core.Iterable<$core.String>? languages,
  }) {
    final result = CheckSpellingRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (text != null) result.text = text;
    if (languages != null) result.languages.addAll(languages);
    return result;
  }

  CheckSpellingRequest._();

  factory CheckSpellingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSpellingRequest()..mergeFromBuffer(data, registry);
  factory CheckSpellingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSpellingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckSpellingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CheckSpellingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'text')
    ..pPS(4, _omitFieldNames ? '' : 'languages')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSpellingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSpellingRequest copyWith(void Function(CheckSpellingRequest) updates) =>
      super.copyWith((message) => updates(message as CheckSpellingRequest))
          as CheckSpellingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckSpellingRequest() / CheckSpellingRequest.new instead')
  static CheckSpellingRequest create() => CheckSpellingRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckSpellingRequest._();
  @$core.override
  CheckSpellingRequest createEmptyInstance() => CheckSpellingRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckSpellingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckSpellingRequest>(
          CheckSpellingRequest.$_createMessage);
  static CheckSpellingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// The note, for its language (lang: in its front matter) and its
  /// folders' spelling settings; it need not exist yet.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// What to check, as the editor has it: the note with or without its
  /// front matter.
  @$pb.TagNumber(3)
  $core.String get text => $_getSZ(2);
  @$pb.TagNumber(3)
  set text($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasText() => $_has(2);
  @$pb.TagNumber(3)
  void clearText() => $_clearField(3);

  /// The languages when neither the note nor its folders name any, like
  /// en-US or de; empty for English.
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get languages => $_getList(3);
}

class Misspelling extends $pb.GeneratedMessage {
  factory Misspelling({
    $core.int? start,
    $core.int? end,
    $core.String? word,
  }) {
    final result = Misspelling._();
    if (start != null) result.start = start;
    if (end != null) result.end = end;
    if (word != null) result.word = word;
    return result;
  }

  Misspelling._();

  factory Misspelling.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Misspelling()..mergeFromBuffer(data, registry);
  factory Misspelling.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Misspelling()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Misspelling',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Misspelling.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'start')
    ..aI(2, _omitFieldNames ? '' : 'end')
    ..aOS(3, _omitFieldNames ? '' : 'word')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Misspelling clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Misspelling copyWith(void Function(Misspelling) updates) =>
      super.copyWith((message) => updates(message as Misspelling))
          as Misspelling;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Misspelling() / Misspelling.new instead')
  static Misspelling create() => Misspelling._();
  static $pb.GeneratedMessage $_createMessage() => Misspelling._();
  @$core.override
  Misspelling createEmptyInstance() => Misspelling._();
  @$core.pragma('dart2js:noInline')
  static Misspelling getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Misspelling>(
          Misspelling.$_createMessage);
  static Misspelling? _defaultInstance;

  /// Where the word is in the text, in UTF-16 code units.
  @$pb.TagNumber(1)
  $core.int get start => $_getIZ(0);
  @$pb.TagNumber(1)
  set start($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStart() => $_has(0);
  @$pb.TagNumber(1)
  void clearStart() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get end => $_getIZ(1);
  @$pb.TagNumber(2)
  set end($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEnd() => $_has(1);
  @$pb.TagNumber(2)
  void clearEnd() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get word => $_getSZ(2);
  @$pb.TagNumber(3)
  set word($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWord() => $_has(2);
  @$pb.TagNumber(3)
  void clearWord() => $_clearField(3);
}

class CheckSpellingResponse extends $pb.GeneratedMessage {
  factory CheckSpellingResponse({
    $core.Iterable<Misspelling>? words,
    $core.Iterable<$core.String>? languages,
    $core.Iterable<$core.String>? missing,
    $core.bool? off,
  }) {
    final result = CheckSpellingResponse._();
    if (words != null) result.words.addAll(words);
    if (languages != null) result.languages.addAll(languages);
    if (missing != null) result.missing.addAll(missing);
    if (off != null) result.off = off;
    return result;
  }

  CheckSpellingResponse._();

  factory CheckSpellingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSpellingResponse()..mergeFromBuffer(data, registry);
  factory CheckSpellingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckSpellingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckSpellingResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CheckSpellingResponse.$_createMessage)
    ..pPM<Misspelling>(1, _omitFieldNames ? '' : 'words',
        subBuilder: Misspelling.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'languages')
    ..pPS(3, _omitFieldNames ? '' : 'missing')
    ..aOB(4, _omitFieldNames ? '' : 'off')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSpellingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckSpellingResponse copyWith(
          void Function(CheckSpellingResponse) updates) =>
      super.copyWith((message) => updates(message as CheckSpellingResponse))
          as CheckSpellingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckSpellingResponse() / CheckSpellingResponse.new instead')
  static CheckSpellingResponse create() => CheckSpellingResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckSpellingResponse._();
  @$core.override
  CheckSpellingResponse createEmptyInstance() => CheckSpellingResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckSpellingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckSpellingResponse>(
          CheckSpellingResponse.$_createMessage);
  static CheckSpellingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Misspelling> get words => $_getList(0);

  /// The dictionaries the text was checked with, and the languages asked
  /// for that have none on the device (dictionary codes, or the language as
  /// written when there is no dictionary for it at all).
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get languages => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get missing => $_getList(2);

  /// Spelling is switched off for the note's folder (spelling.check: false).
  @$pb.TagNumber(4)
  $core.bool get off => $_getBF(3);
  @$pb.TagNumber(4)
  set off($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOff() => $_has(3);
  @$pb.TagNumber(4)
  void clearOff() => $_clearField(4);
}

class SuggestSpellingRequest extends $pb.GeneratedMessage {
  factory SuggestSpellingRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? word,
    $core.Iterable<$core.String>? languages,
    $core.String? text,
  }) {
    final result = SuggestSpellingRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (word != null) result.word = word;
    if (languages != null) result.languages.addAll(languages);
    if (text != null) result.text = text;
    return result;
  }

  SuggestSpellingRequest._();

  factory SuggestSpellingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SuggestSpellingRequest()..mergeFromBuffer(data, registry);
  factory SuggestSpellingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SuggestSpellingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SuggestSpellingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SuggestSpellingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'word')
    ..pPS(4, _omitFieldNames ? '' : 'languages')
    ..aOS(5, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SuggestSpellingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SuggestSpellingRequest copyWith(
          void Function(SuggestSpellingRequest) updates) =>
      super.copyWith((message) => updates(message as SuggestSpellingRequest))
          as SuggestSpellingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SuggestSpellingRequest() / SuggestSpellingRequest.new instead')
  static SuggestSpellingRequest create() => SuggestSpellingRequest._();
  static $pb.GeneratedMessage $_createMessage() => SuggestSpellingRequest._();
  @$core.override
  SuggestSpellingRequest createEmptyInstance() => SuggestSpellingRequest._();
  @$core.pragma('dart2js:noInline')
  static SuggestSpellingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SuggestSpellingRequest>(
          SuggestSpellingRequest.$_createMessage);
  static SuggestSpellingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get word => $_getSZ(2);
  @$pb.TagNumber(3)
  set word($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWord() => $_has(2);
  @$pb.TagNumber(3)
  void clearWord() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get languages => $_getList(3);

  /// The note's text, for its language when it has front matter.
  @$pb.TagNumber(5)
  $core.String get text => $_getSZ(4);
  @$pb.TagNumber(5)
  set text($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasText() => $_has(4);
  @$pb.TagNumber(5)
  void clearText() => $_clearField(5);
}

class SuggestSpellingResponse extends $pb.GeneratedMessage {
  factory SuggestSpellingResponse({
    $core.Iterable<$core.String>? suggestions,
  }) {
    final result = SuggestSpellingResponse._();
    if (suggestions != null) result.suggestions.addAll(suggestions);
    return result;
  }

  SuggestSpellingResponse._();

  factory SuggestSpellingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SuggestSpellingResponse()..mergeFromBuffer(data, registry);
  factory SuggestSpellingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SuggestSpellingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SuggestSpellingResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SuggestSpellingResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'suggestions')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SuggestSpellingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SuggestSpellingResponse copyWith(
          void Function(SuggestSpellingResponse) updates) =>
      super.copyWith((message) => updates(message as SuggestSpellingResponse))
          as SuggestSpellingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SuggestSpellingResponse() / SuggestSpellingResponse.new instead')
  static SuggestSpellingResponse create() => SuggestSpellingResponse._();
  static $pb.GeneratedMessage $_createMessage() => SuggestSpellingResponse._();
  @$core.override
  SuggestSpellingResponse createEmptyInstance() => SuggestSpellingResponse._();
  @$core.pragma('dart2js:noInline')
  static SuggestSpellingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SuggestSpellingResponse>(
          SuggestSpellingResponse.$_createMessage);
  static SuggestSpellingResponse? _defaultInstance;

  /// The likeliest first.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get suggestions => $_getList(0);
}

class AddWordRequest extends $pb.GeneratedMessage {
  factory AddWordRequest({
    $core.String? notebookId,
    $core.String? word,
    $core.bool? remove,
  }) {
    final result = AddWordRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (word != null) result.word = word;
    if (remove != null) result.remove = remove;
    return result;
  }

  AddWordRequest._();

  factory AddWordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddWordRequest()..mergeFromBuffer(data, registry);
  factory AddWordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddWordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddWordRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: AddWordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'word')
    ..aOB(3, _omitFieldNames ? '' : 'remove')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddWordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddWordRequest copyWith(void Function(AddWordRequest) updates) =>
      super.copyWith((message) => updates(message as AddWordRequest))
          as AddWordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddWordRequest() / AddWordRequest.new instead')
  static AddWordRequest create() => AddWordRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddWordRequest._();
  @$core.override
  AddWordRequest createEmptyInstance() => AddWordRequest._();
  @$core.pragma('dart2js:noInline')
  static AddWordRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddWordRequest>(
          AddWordRequest.$_createMessage);
  static AddWordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get word => $_getSZ(1);
  @$pb.TagNumber(2)
  set word($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWord() => $_has(1);
  @$pb.TagNumber(2)
  void clearWord() => $_clearField(2);

  /// Takes the word out again.
  @$pb.TagNumber(3)
  $core.bool get remove => $_getBF(2);
  @$pb.TagNumber(3)
  set remove($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRemove() => $_has(2);
  @$pb.TagNumber(3)
  void clearRemove() => $_clearField(3);
}

class AddWordResponse extends $pb.GeneratedMessage {
  factory AddWordResponse({
    $core.Iterable<$core.String>? words,
  }) {
    final result = AddWordResponse._();
    if (words != null) result.words.addAll(words);
    return result;
  }

  AddWordResponse._();

  factory AddWordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddWordResponse()..mergeFromBuffer(data, registry);
  factory AddWordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddWordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddWordResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: AddWordResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'words')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddWordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddWordResponse copyWith(void Function(AddWordResponse) updates) =>
      super.copyWith((message) => updates(message as AddWordResponse))
          as AddWordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddWordResponse() / AddWordResponse.new instead')
  static AddWordResponse create() => AddWordResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddWordResponse._();
  @$core.override
  AddWordResponse createEmptyInstance() => AddWordResponse._();
  @$core.pragma('dart2js:noInline')
  static AddWordResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddWordResponse>(
          AddWordResponse.$_createMessage);
  static AddWordResponse? _defaultInstance;

  /// The notebook's own words now.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get words => $_getList(0);
}

class ListDictionariesRequest extends $pb.GeneratedMessage {
  factory ListDictionariesRequest() => ListDictionariesRequest._();

  ListDictionariesRequest._();

  factory ListDictionariesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDictionariesRequest()..mergeFromBuffer(data, registry);
  factory ListDictionariesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDictionariesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDictionariesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListDictionariesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDictionariesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDictionariesRequest copyWith(
          void Function(ListDictionariesRequest) updates) =>
      super.copyWith((message) => updates(message as ListDictionariesRequest))
          as ListDictionariesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDictionariesRequest() / ListDictionariesRequest.new instead')
  static ListDictionariesRequest create() => ListDictionariesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListDictionariesRequest._();
  @$core.override
  ListDictionariesRequest createEmptyInstance() => ListDictionariesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListDictionariesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDictionariesRequest>(
          ListDictionariesRequest.$_createMessage);
  static ListDictionariesRequest? _defaultInstance;
}

class Dictionary extends $pb.GeneratedMessage {
  factory Dictionary({
    $core.String? code,
    $core.String? name,
    $core.bool? installed,
    $core.bool? bundled,
    $fixnum.Int64? size,
  }) {
    final result = Dictionary._();
    if (code != null) result.code = code;
    if (name != null) result.name = name;
    if (installed != null) result.installed = installed;
    if (bundled != null) result.bundled = bundled;
    if (size != null) result.size = size;
    return result;
  }

  Dictionary._();

  factory Dictionary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Dictionary()..mergeFromBuffer(data, registry);
  factory Dictionary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Dictionary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Dictionary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Dictionary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOB(3, _omitFieldNames ? '' : 'installed')
    ..aOB(4, _omitFieldNames ? '' : 'bundled')
    ..aInt64(5, _omitFieldNames ? '' : 'size')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Dictionary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Dictionary copyWith(void Function(Dictionary) updates) =>
      super.copyWith((message) => updates(message as Dictionary)) as Dictionary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Dictionary() / Dictionary.new instead')
  static Dictionary create() => Dictionary._();
  static $pb.GeneratedMessage $_createMessage() => Dictionary._();
  @$core.override
  Dictionary createEmptyInstance() => Dictionary._();
  @$core.pragma('dart2js:noInline')
  static Dictionary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Dictionary>(Dictionary.$_createMessage);
  static Dictionary? _defaultInstance;

  /// Like de-AT; spell.Resolve finds it for a language.
  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get installed => $_getBF(2);
  @$pb.TagNumber(3)
  set installed($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasInstalled() => $_has(2);
  @$pb.TagNumber(3)
  void clearInstalled() => $_clearField(3);

  /// Comes with the app and cannot be removed.
  @$pb.TagNumber(4)
  $core.bool get bundled => $_getBF(3);
  @$pb.TagNumber(4)
  set bundled($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBundled() => $_has(3);
  @$pb.TagNumber(4)
  void clearBundled() => $_clearField(4);

  /// Bytes on the device.
  @$pb.TagNumber(5)
  $fixnum.Int64 get size => $_getI64(4);
  @$pb.TagNumber(5)
  set size($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSize() => $_has(4);
  @$pb.TagNumber(5)
  void clearSize() => $_clearField(5);
}

class ListDictionariesResponse extends $pb.GeneratedMessage {
  factory ListDictionariesResponse({
    $core.Iterable<Dictionary>? dictionaries,
  }) {
    final result = ListDictionariesResponse._();
    if (dictionaries != null) result.dictionaries.addAll(dictionaries);
    return result;
  }

  ListDictionariesResponse._();

  factory ListDictionariesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDictionariesResponse()..mergeFromBuffer(data, registry);
  factory ListDictionariesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDictionariesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDictionariesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListDictionariesResponse.$_createMessage)
    ..pPM<Dictionary>(1, _omitFieldNames ? '' : 'dictionaries',
        subBuilder: Dictionary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDictionariesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDictionariesResponse copyWith(
          void Function(ListDictionariesResponse) updates) =>
      super.copyWith((message) => updates(message as ListDictionariesResponse))
          as ListDictionariesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDictionariesResponse() / ListDictionariesResponse.new instead')
  static ListDictionariesResponse create() => ListDictionariesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListDictionariesResponse._();
  @$core.override
  ListDictionariesResponse createEmptyInstance() =>
      ListDictionariesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListDictionariesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDictionariesResponse>(
          ListDictionariesResponse.$_createMessage);
  static ListDictionariesResponse? _defaultInstance;

  /// The installed ones first.
  @$pb.TagNumber(1)
  $pb.PbList<Dictionary> get dictionaries => $_getList(0);
}

class InstallDictionaryRequest extends $pb.GeneratedMessage {
  factory InstallDictionaryRequest({
    $core.String? code,
  }) {
    final result = InstallDictionaryRequest._();
    if (code != null) result.code = code;
    return result;
  }

  InstallDictionaryRequest._();

  factory InstallDictionaryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InstallDictionaryRequest()..mergeFromBuffer(data, registry);
  factory InstallDictionaryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InstallDictionaryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InstallDictionaryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: InstallDictionaryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InstallDictionaryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InstallDictionaryRequest copyWith(
          void Function(InstallDictionaryRequest) updates) =>
      super.copyWith((message) => updates(message as InstallDictionaryRequest))
          as InstallDictionaryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InstallDictionaryRequest() / InstallDictionaryRequest.new instead')
  static InstallDictionaryRequest create() => InstallDictionaryRequest._();
  static $pb.GeneratedMessage $_createMessage() => InstallDictionaryRequest._();
  @$core.override
  InstallDictionaryRequest createEmptyInstance() =>
      InstallDictionaryRequest._();
  @$core.pragma('dart2js:noInline')
  static InstallDictionaryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InstallDictionaryRequest>(
          InstallDictionaryRequest.$_createMessage);
  static InstallDictionaryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class RemoveDictionaryRequest extends $pb.GeneratedMessage {
  factory RemoveDictionaryRequest({
    $core.String? code,
  }) {
    final result = RemoveDictionaryRequest._();
    if (code != null) result.code = code;
    return result;
  }

  RemoveDictionaryRequest._();

  factory RemoveDictionaryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveDictionaryRequest()..mergeFromBuffer(data, registry);
  factory RemoveDictionaryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveDictionaryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveDictionaryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RemoveDictionaryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDictionaryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDictionaryRequest copyWith(
          void Function(RemoveDictionaryRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveDictionaryRequest))
          as RemoveDictionaryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveDictionaryRequest() / RemoveDictionaryRequest.new instead')
  static RemoveDictionaryRequest create() => RemoveDictionaryRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveDictionaryRequest._();
  @$core.override
  RemoveDictionaryRequest createEmptyInstance() => RemoveDictionaryRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveDictionaryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveDictionaryRequest>(
          RemoveDictionaryRequest.$_createMessage);
  static RemoveDictionaryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class RemoveDictionaryResponse extends $pb.GeneratedMessage {
  factory RemoveDictionaryResponse() => RemoveDictionaryResponse._();

  RemoveDictionaryResponse._();

  factory RemoveDictionaryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveDictionaryResponse()..mergeFromBuffer(data, registry);
  factory RemoveDictionaryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveDictionaryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveDictionaryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RemoveDictionaryResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDictionaryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDictionaryResponse copyWith(
          void Function(RemoveDictionaryResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveDictionaryResponse))
          as RemoveDictionaryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveDictionaryResponse() / RemoveDictionaryResponse.new instead')
  static RemoveDictionaryResponse create() => RemoveDictionaryResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveDictionaryResponse._();
  @$core.override
  RemoveDictionaryResponse createEmptyInstance() =>
      RemoveDictionaryResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveDictionaryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveDictionaryResponse>(
          RemoveDictionaryResponse.$_createMessage);
  static RemoveDictionaryResponse? _defaultInstance;
}

class GetLinkGraphRequest extends $pb.GeneratedMessage {
  factory GetLinkGraphRequest({
    $core.String? notebookId,
  }) {
    final result = GetLinkGraphRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  GetLinkGraphRequest._();

  factory GetLinkGraphRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLinkGraphRequest()..mergeFromBuffer(data, registry);
  factory GetLinkGraphRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLinkGraphRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetLinkGraphRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetLinkGraphRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLinkGraphRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLinkGraphRequest copyWith(void Function(GetLinkGraphRequest) updates) =>
      super.copyWith((message) => updates(message as GetLinkGraphRequest))
          as GetLinkGraphRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetLinkGraphRequest() / GetLinkGraphRequest.new instead')
  static GetLinkGraphRequest create() => GetLinkGraphRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetLinkGraphRequest._();
  @$core.override
  GetLinkGraphRequest createEmptyInstance() => GetLinkGraphRequest._();
  @$core.pragma('dart2js:noInline')
  static GetLinkGraphRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetLinkGraphRequest>(
          GetLinkGraphRequest.$_createMessage);
  static GetLinkGraphRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class LinkGraph extends $pb.GeneratedMessage {
  factory LinkGraph({
    $core.Iterable<NoteSummary>? notes,
    $core.Iterable<GraphLink>? links,
  }) {
    final result = LinkGraph._();
    if (notes != null) result.notes.addAll(notes);
    if (links != null) result.links.addAll(links);
    return result;
  }

  LinkGraph._();

  factory LinkGraph.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkGraph()..mergeFromBuffer(data, registry);
  factory LinkGraph.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkGraph()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkGraph',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: LinkGraph.$_createMessage)
    ..pPM<NoteSummary>(1, _omitFieldNames ? '' : 'notes',
        subBuilder: NoteSummary.$_createMessage)
    ..pPM<GraphLink>(2, _omitFieldNames ? '' : 'links',
        subBuilder: GraphLink.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkGraph clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkGraph copyWith(void Function(LinkGraph) updates) =>
      super.copyWith((message) => updates(message as LinkGraph)) as LinkGraph;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LinkGraph() / LinkGraph.new instead')
  static LinkGraph create() => LinkGraph._();
  static $pb.GeneratedMessage $_createMessage() => LinkGraph._();
  @$core.override
  LinkGraph createEmptyInstance() => LinkGraph._();
  @$core.pragma('dart2js:noInline')
  static LinkGraph getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkGraph>(LinkGraph.$_createMessage);
  static LinkGraph? _defaultInstance;

  /// Sorted by path.
  @$pb.TagNumber(1)
  $pb.PbList<NoteSummary> get notes => $_getList(0);

  /// Links from one note to another, each pair once, as indexes into notes.
  @$pb.TagNumber(2)
  $pb.PbList<GraphLink> get links => $_getList(1);
}

class GraphLink extends $pb.GeneratedMessage {
  factory GraphLink({
    $core.int? from,
    $core.int? to,
  }) {
    final result = GraphLink._();
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    return result;
  }

  GraphLink._();

  factory GraphLink.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GraphLink()..mergeFromBuffer(data, registry);
  factory GraphLink.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GraphLink()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GraphLink',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GraphLink.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'from')
    ..aI(2, _omitFieldNames ? '' : 'to')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GraphLink clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GraphLink copyWith(void Function(GraphLink) updates) =>
      super.copyWith((message) => updates(message as GraphLink)) as GraphLink;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GraphLink() / GraphLink.new instead')
  static GraphLink create() => GraphLink._();
  static $pb.GeneratedMessage $_createMessage() => GraphLink._();
  @$core.override
  GraphLink createEmptyInstance() => GraphLink._();
  @$core.pragma('dart2js:noInline')
  static GraphLink getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GraphLink>(GraphLink.$_createMessage);
  static GraphLink? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get from => $_getIZ(0);
  @$pb.TagNumber(1)
  set from($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrom() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrom() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get to => $_getIZ(1);
  @$pb.TagNumber(2)
  set to($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);
}

class HostAccount extends $pb.GeneratedMessage {
  factory HostAccount({
    HostKind? kind,
    $core.String? baseUrl,
    $core.String? token,
  }) {
    final result = HostAccount._();
    if (kind != null) result.kind = kind;
    if (baseUrl != null) result.baseUrl = baseUrl;
    if (token != null) result.token = token;
    return result;
  }

  HostAccount._();

  factory HostAccount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostAccount()..mergeFromBuffer(data, registry);
  factory HostAccount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostAccount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostAccount',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostAccount.$_createMessage)
    ..aE<HostKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: HostKind.values)
    ..aOS(2, _omitFieldNames ? '' : 'baseUrl')
    ..aOS(3, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostAccount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostAccount copyWith(void Function(HostAccount) updates) =>
      super.copyWith((message) => updates(message as HostAccount))
          as HostAccount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HostAccount() / HostAccount.new instead')
  static HostAccount create() => HostAccount._();
  static $pb.GeneratedMessage $_createMessage() => HostAccount._();
  @$core.override
  HostAccount createEmptyInstance() => HostAccount._();
  @$core.pragma('dart2js:noInline')
  static HostAccount getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HostAccount>(
          HostAccount.$_createMessage);
  static HostAccount? _defaultInstance;

  @$pb.TagNumber(1)
  HostKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(HostKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  /// Web address of the host; empty for github.com, gitlab.com and
  /// codeberg.org.
  @$pb.TagNumber(2)
  $core.String get baseUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set baseUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBaseUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearBaseUrl() => $_clearField(2);

  /// Access token, from HostLoginPoll or created by the user.
  @$pb.TagNumber(3)
  $core.String get token => $_getSZ(2);
  @$pb.TagNumber(3)
  set token($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasToken() => $_has(2);
  @$pb.TagNumber(3)
  void clearToken() => $_clearField(3);
}

class HostRepo extends $pb.GeneratedMessage {
  factory HostRepo({
    $core.String? fullName,
    $core.String? sshUrl,
    $core.String? httpsUrl,
    $core.bool? private,
    $core.String? description,
    $fixnum.Int64? updated,
  }) {
    final result = HostRepo._();
    if (fullName != null) result.fullName = fullName;
    if (sshUrl != null) result.sshUrl = sshUrl;
    if (httpsUrl != null) result.httpsUrl = httpsUrl;
    if (private != null) result.private = private;
    if (description != null) result.description = description;
    if (updated != null) result.updated = updated;
    return result;
  }

  HostRepo._();

  factory HostRepo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostRepo()..mergeFromBuffer(data, registry);
  factory HostRepo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostRepo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostRepo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostRepo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'fullName')
    ..aOS(2, _omitFieldNames ? '' : 'sshUrl')
    ..aOS(3, _omitFieldNames ? '' : 'httpsUrl')
    ..aOB(4, _omitFieldNames ? '' : 'private')
    ..aOS(5, _omitFieldNames ? '' : 'description')
    ..aInt64(6, _omitFieldNames ? '' : 'updated')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostRepo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostRepo copyWith(void Function(HostRepo) updates) =>
      super.copyWith((message) => updates(message as HostRepo)) as HostRepo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HostRepo() / HostRepo.new instead')
  static HostRepo create() => HostRepo._();
  static $pb.GeneratedMessage $_createMessage() => HostRepo._();
  @$core.override
  HostRepo createEmptyInstance() => HostRepo._();
  @$core.pragma('dart2js:noInline')
  static HostRepo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostRepo>(HostRepo.$_createMessage);
  static HostRepo? _defaultInstance;

  /// owner/name
  @$pb.TagNumber(1)
  $core.String get fullName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fullName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFullName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFullName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sshUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set sshUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSshUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearSshUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get httpsUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set httpsUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHttpsUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearHttpsUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get private => $_getBF(3);
  @$pb.TagNumber(4)
  set private($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPrivate() => $_has(3);
  @$pb.TagNumber(4)
  void clearPrivate() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get description => $_getSZ(4);
  @$pb.TagNumber(5)
  set description($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDescription() => $_has(4);
  @$pb.TagNumber(5)
  void clearDescription() => $_clearField(5);

  /// Unix seconds.
  @$pb.TagNumber(6)
  $fixnum.Int64 get updated => $_getI64(5);
  @$pb.TagNumber(6)
  set updated($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUpdated() => $_has(5);
  @$pb.TagNumber(6)
  void clearUpdated() => $_clearField(6);
}

class HostInfoRequest extends $pb.GeneratedMessage {
  factory HostInfoRequest({
    HostKind? kind,
    $core.String? baseUrl,
  }) {
    final result = HostInfoRequest._();
    if (kind != null) result.kind = kind;
    if (baseUrl != null) result.baseUrl = baseUrl;
    return result;
  }

  HostInfoRequest._();

  factory HostInfoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostInfoRequest()..mergeFromBuffer(data, registry);
  factory HostInfoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostInfoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostInfoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostInfoRequest.$_createMessage)
    ..aE<HostKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: HostKind.values)
    ..aOS(2, _omitFieldNames ? '' : 'baseUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostInfoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostInfoRequest copyWith(void Function(HostInfoRequest) updates) =>
      super.copyWith((message) => updates(message as HostInfoRequest))
          as HostInfoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HostInfoRequest() / HostInfoRequest.new instead')
  static HostInfoRequest create() => HostInfoRequest._();
  static $pb.GeneratedMessage $_createMessage() => HostInfoRequest._();
  @$core.override
  HostInfoRequest createEmptyInstance() => HostInfoRequest._();
  @$core.pragma('dart2js:noInline')
  static HostInfoRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HostInfoRequest>(
          HostInfoRequest.$_createMessage);
  static HostInfoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  HostKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(HostKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get baseUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set baseUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBaseUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearBaseUrl() => $_clearField(2);
}

class HostInfoResponse extends $pb.GeneratedMessage {
  factory HostInfoResponse({
    $core.bool? deviceLogin,
    $core.String? tokenUrl,
    $core.String? tokenHint,
  }) {
    final result = HostInfoResponse._();
    if (deviceLogin != null) result.deviceLogin = deviceLogin;
    if (tokenUrl != null) result.tokenUrl = tokenUrl;
    if (tokenHint != null) result.tokenHint = tokenHint;
    return result;
  }

  HostInfoResponse._();

  factory HostInfoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostInfoResponse()..mergeFromBuffer(data, registry);
  factory HostInfoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostInfoResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostInfoResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostInfoResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'deviceLogin')
    ..aOS(2, _omitFieldNames ? '' : 'tokenUrl')
    ..aOS(3, _omitFieldNames ? '' : 'tokenHint')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostInfoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostInfoResponse copyWith(void Function(HostInfoResponse) updates) =>
      super.copyWith((message) => updates(message as HostInfoResponse))
          as HostInfoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HostInfoResponse() / HostInfoResponse.new instead')
  static HostInfoResponse create() => HostInfoResponse._();
  static $pb.GeneratedMessage $_createMessage() => HostInfoResponse._();
  @$core.override
  HostInfoResponse createEmptyInstance() => HostInfoResponse._();
  @$core.pragma('dart2js:noInline')
  static HostInfoResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HostInfoResponse>(
          HostInfoResponse.$_createMessage);
  static HostInfoResponse? _defaultInstance;

  /// Signing in with a code in the browser works (an OAuth app is set up for
  /// this host); otherwise the user creates a token.
  @$pb.TagNumber(1)
  $core.bool get deviceLogin => $_getBF(0);
  @$pb.TagNumber(1)
  set deviceLogin($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceLogin() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceLogin() => $_clearField(1);

  /// Where to create an access token, with the needed scopes preselected.
  @$pb.TagNumber(2)
  $core.String get tokenUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set tokenUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTokenUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearTokenUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tokenHint => $_getSZ(2);
  @$pb.TagNumber(3)
  set tokenHint($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTokenHint() => $_has(2);
  @$pb.TagNumber(3)
  void clearTokenHint() => $_clearField(3);
}

class HostLoginStartRequest extends $pb.GeneratedMessage {
  factory HostLoginStartRequest({
    HostKind? kind,
    $core.String? baseUrl,
  }) {
    final result = HostLoginStartRequest._();
    if (kind != null) result.kind = kind;
    if (baseUrl != null) result.baseUrl = baseUrl;
    return result;
  }

  HostLoginStartRequest._();

  factory HostLoginStartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginStartRequest()..mergeFromBuffer(data, registry);
  factory HostLoginStartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginStartRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostLoginStartRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostLoginStartRequest.$_createMessage)
    ..aE<HostKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: HostKind.values)
    ..aOS(2, _omitFieldNames ? '' : 'baseUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginStartRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginStartRequest copyWith(
          void Function(HostLoginStartRequest) updates) =>
      super.copyWith((message) => updates(message as HostLoginStartRequest))
          as HostLoginStartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostLoginStartRequest() / HostLoginStartRequest.new instead')
  static HostLoginStartRequest create() => HostLoginStartRequest._();
  static $pb.GeneratedMessage $_createMessage() => HostLoginStartRequest._();
  @$core.override
  HostLoginStartRequest createEmptyInstance() => HostLoginStartRequest._();
  @$core.pragma('dart2js:noInline')
  static HostLoginStartRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostLoginStartRequest>(
          HostLoginStartRequest.$_createMessage);
  static HostLoginStartRequest? _defaultInstance;

  @$pb.TagNumber(1)
  HostKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(HostKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get baseUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set baseUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBaseUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearBaseUrl() => $_clearField(2);
}

class HostLoginStartResponse extends $pb.GeneratedMessage {
  factory HostLoginStartResponse({
    $core.String? deviceCode,
    $core.String? userCode,
    $core.String? verificationUrl,
    $core.int? interval,
    $core.int? expiresIn,
  }) {
    final result = HostLoginStartResponse._();
    if (deviceCode != null) result.deviceCode = deviceCode;
    if (userCode != null) result.userCode = userCode;
    if (verificationUrl != null) result.verificationUrl = verificationUrl;
    if (interval != null) result.interval = interval;
    if (expiresIn != null) result.expiresIn = expiresIn;
    return result;
  }

  HostLoginStartResponse._();

  factory HostLoginStartResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginStartResponse()..mergeFromBuffer(data, registry);
  factory HostLoginStartResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginStartResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostLoginStartResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostLoginStartResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deviceCode')
    ..aOS(2, _omitFieldNames ? '' : 'userCode')
    ..aOS(3, _omitFieldNames ? '' : 'verificationUrl')
    ..aI(4, _omitFieldNames ? '' : 'interval')
    ..aI(5, _omitFieldNames ? '' : 'expiresIn')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginStartResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginStartResponse copyWith(
          void Function(HostLoginStartResponse) updates) =>
      super.copyWith((message) => updates(message as HostLoginStartResponse))
          as HostLoginStartResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostLoginStartResponse() / HostLoginStartResponse.new instead')
  static HostLoginStartResponse create() => HostLoginStartResponse._();
  static $pb.GeneratedMessage $_createMessage() => HostLoginStartResponse._();
  @$core.override
  HostLoginStartResponse createEmptyInstance() => HostLoginStartResponse._();
  @$core.pragma('dart2js:noInline')
  static HostLoginStartResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostLoginStartResponse>(
          HostLoginStartResponse.$_createMessage);
  static HostLoginStartResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deviceCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set deviceCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceCode() => $_clearField(1);

  /// Code the user enters at verification_url.
  @$pb.TagNumber(2)
  $core.String get userCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set userCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get verificationUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set verificationUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVerificationUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearVerificationUrl() => $_clearField(3);

  /// Seconds between polls.
  @$pb.TagNumber(4)
  $core.int get interval => $_getIZ(3);
  @$pb.TagNumber(4)
  set interval($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasInterval() => $_has(3);
  @$pb.TagNumber(4)
  void clearInterval() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get expiresIn => $_getIZ(4);
  @$pb.TagNumber(5)
  set expiresIn($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExpiresIn() => $_has(4);
  @$pb.TagNumber(5)
  void clearExpiresIn() => $_clearField(5);
}

class HostLoginPollRequest extends $pb.GeneratedMessage {
  factory HostLoginPollRequest({
    HostKind? kind,
    $core.String? baseUrl,
    $core.String? deviceCode,
  }) {
    final result = HostLoginPollRequest._();
    if (kind != null) result.kind = kind;
    if (baseUrl != null) result.baseUrl = baseUrl;
    if (deviceCode != null) result.deviceCode = deviceCode;
    return result;
  }

  HostLoginPollRequest._();

  factory HostLoginPollRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginPollRequest()..mergeFromBuffer(data, registry);
  factory HostLoginPollRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginPollRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostLoginPollRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostLoginPollRequest.$_createMessage)
    ..aE<HostKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: HostKind.values)
    ..aOS(2, _omitFieldNames ? '' : 'baseUrl')
    ..aOS(3, _omitFieldNames ? '' : 'deviceCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginPollRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginPollRequest copyWith(void Function(HostLoginPollRequest) updates) =>
      super.copyWith((message) => updates(message as HostLoginPollRequest))
          as HostLoginPollRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostLoginPollRequest() / HostLoginPollRequest.new instead')
  static HostLoginPollRequest create() => HostLoginPollRequest._();
  static $pb.GeneratedMessage $_createMessage() => HostLoginPollRequest._();
  @$core.override
  HostLoginPollRequest createEmptyInstance() => HostLoginPollRequest._();
  @$core.pragma('dart2js:noInline')
  static HostLoginPollRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostLoginPollRequest>(
          HostLoginPollRequest.$_createMessage);
  static HostLoginPollRequest? _defaultInstance;

  @$pb.TagNumber(1)
  HostKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(HostKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get baseUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set baseUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBaseUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearBaseUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceCode => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceCode($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceCode() => $_clearField(3);
}

class HostLoginPollResponse extends $pb.GeneratedMessage {
  factory HostLoginPollResponse({
    $core.String? token,
    $core.bool? pending,
    $core.int? interval,
  }) {
    final result = HostLoginPollResponse._();
    if (token != null) result.token = token;
    if (pending != null) result.pending = pending;
    if (interval != null) result.interval = interval;
    return result;
  }

  HostLoginPollResponse._();

  factory HostLoginPollResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginPollResponse()..mergeFromBuffer(data, registry);
  factory HostLoginPollResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostLoginPollResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostLoginPollResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostLoginPollResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOB(2, _omitFieldNames ? '' : 'pending')
    ..aI(3, _omitFieldNames ? '' : 'interval')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginPollResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostLoginPollResponse copyWith(
          void Function(HostLoginPollResponse) updates) =>
      super.copyWith((message) => updates(message as HostLoginPollResponse))
          as HostLoginPollResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostLoginPollResponse() / HostLoginPollResponse.new instead')
  static HostLoginPollResponse create() => HostLoginPollResponse._();
  static $pb.GeneratedMessage $_createMessage() => HostLoginPollResponse._();
  @$core.override
  HostLoginPollResponse createEmptyInstance() => HostLoginPollResponse._();
  @$core.pragma('dart2js:noInline')
  static HostLoginPollResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostLoginPollResponse>(
          HostLoginPollResponse.$_createMessage);
  static HostLoginPollResponse? _defaultInstance;

  /// Set once the user approved.
  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  /// Still waiting for the user; poll again after interval seconds.
  @$pb.TagNumber(2)
  $core.bool get pending => $_getBF(1);
  @$pb.TagNumber(2)
  set pending($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPending() => $_has(1);
  @$pb.TagNumber(2)
  void clearPending() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get interval => $_getIZ(2);
  @$pb.TagNumber(3)
  set interval($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasInterval() => $_has(2);
  @$pb.TagNumber(3)
  void clearInterval() => $_clearField(3);
}

class HostListReposRequest extends $pb.GeneratedMessage {
  factory HostListReposRequest({
    HostAccount? account,
  }) {
    final result = HostListReposRequest._();
    if (account != null) result.account = account;
    return result;
  }

  HostListReposRequest._();

  factory HostListReposRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostListReposRequest()..mergeFromBuffer(data, registry);
  factory HostListReposRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostListReposRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostListReposRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostListReposRequest.$_createMessage)
    ..aOM<HostAccount>(1, _omitFieldNames ? '' : 'account',
        subBuilder: HostAccount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostListReposRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostListReposRequest copyWith(void Function(HostListReposRequest) updates) =>
      super.copyWith((message) => updates(message as HostListReposRequest))
          as HostListReposRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostListReposRequest() / HostListReposRequest.new instead')
  static HostListReposRequest create() => HostListReposRequest._();
  static $pb.GeneratedMessage $_createMessage() => HostListReposRequest._();
  @$core.override
  HostListReposRequest createEmptyInstance() => HostListReposRequest._();
  @$core.pragma('dart2js:noInline')
  static HostListReposRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostListReposRequest>(
          HostListReposRequest.$_createMessage);
  static HostListReposRequest? _defaultInstance;

  @$pb.TagNumber(1)
  HostAccount get account => $_getN(0);
  @$pb.TagNumber(1)
  set account(HostAccount value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAccount() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccount() => $_clearField(1);
  @$pb.TagNumber(1)
  HostAccount ensureAccount() => $_ensure(0);
}

class HostListReposResponse extends $pb.GeneratedMessage {
  factory HostListReposResponse({
    $core.Iterable<HostRepo>? repos,
    $core.String? user,
  }) {
    final result = HostListReposResponse._();
    if (repos != null) result.repos.addAll(repos);
    if (user != null) result.user = user;
    return result;
  }

  HostListReposResponse._();

  factory HostListReposResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostListReposResponse()..mergeFromBuffer(data, registry);
  factory HostListReposResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostListReposResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostListReposResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostListReposResponse.$_createMessage)
    ..pPM<HostRepo>(1, _omitFieldNames ? '' : 'repos',
        subBuilder: HostRepo.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'user')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostListReposResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostListReposResponse copyWith(
          void Function(HostListReposResponse) updates) =>
      super.copyWith((message) => updates(message as HostListReposResponse))
          as HostListReposResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostListReposResponse() / HostListReposResponse.new instead')
  static HostListReposResponse create() => HostListReposResponse._();
  static $pb.GeneratedMessage $_createMessage() => HostListReposResponse._();
  @$core.override
  HostListReposResponse createEmptyInstance() => HostListReposResponse._();
  @$core.pragma('dart2js:noInline')
  static HostListReposResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostListReposResponse>(
          HostListReposResponse.$_createMessage);
  static HostListReposResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<HostRepo> get repos => $_getList(0);

  /// The signed-in user.
  @$pb.TagNumber(2)
  $core.String get user => $_getSZ(1);
  @$pb.TagNumber(2)
  set user($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUser() => $_has(1);
  @$pb.TagNumber(2)
  void clearUser() => $_clearField(2);
}

class HostCreateRepoRequest extends $pb.GeneratedMessage {
  factory HostCreateRepoRequest({
    HostAccount? account,
    $core.String? name,
    $core.bool? private,
  }) {
    final result = HostCreateRepoRequest._();
    if (account != null) result.account = account;
    if (name != null) result.name = name;
    if (private != null) result.private = private;
    return result;
  }

  HostCreateRepoRequest._();

  factory HostCreateRepoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostCreateRepoRequest()..mergeFromBuffer(data, registry);
  factory HostCreateRepoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostCreateRepoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostCreateRepoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostCreateRepoRequest.$_createMessage)
    ..aOM<HostAccount>(1, _omitFieldNames ? '' : 'account',
        subBuilder: HostAccount.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOB(3, _omitFieldNames ? '' : 'private')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostCreateRepoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostCreateRepoRequest copyWith(
          void Function(HostCreateRepoRequest) updates) =>
      super.copyWith((message) => updates(message as HostCreateRepoRequest))
          as HostCreateRepoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostCreateRepoRequest() / HostCreateRepoRequest.new instead')
  static HostCreateRepoRequest create() => HostCreateRepoRequest._();
  static $pb.GeneratedMessage $_createMessage() => HostCreateRepoRequest._();
  @$core.override
  HostCreateRepoRequest createEmptyInstance() => HostCreateRepoRequest._();
  @$core.pragma('dart2js:noInline')
  static HostCreateRepoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostCreateRepoRequest>(
          HostCreateRepoRequest.$_createMessage);
  static HostCreateRepoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  HostAccount get account => $_getN(0);
  @$pb.TagNumber(1)
  set account(HostAccount value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAccount() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccount() => $_clearField(1);
  @$pb.TagNumber(1)
  HostAccount ensureAccount() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get private => $_getBF(2);
  @$pb.TagNumber(3)
  set private($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPrivate() => $_has(2);
  @$pb.TagNumber(3)
  void clearPrivate() => $_clearField(3);
}

class HostAddDeployKeyRequest extends $pb.GeneratedMessage {
  factory HostAddDeployKeyRequest({
    HostAccount? account,
    $core.String? fullName,
    $core.String? title,
    $core.String? publicKey,
  }) {
    final result = HostAddDeployKeyRequest._();
    if (account != null) result.account = account;
    if (fullName != null) result.fullName = fullName;
    if (title != null) result.title = title;
    if (publicKey != null) result.publicKey = publicKey;
    return result;
  }

  HostAddDeployKeyRequest._();

  factory HostAddDeployKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostAddDeployKeyRequest()..mergeFromBuffer(data, registry);
  factory HostAddDeployKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostAddDeployKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostAddDeployKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostAddDeployKeyRequest.$_createMessage)
    ..aOM<HostAccount>(1, _omitFieldNames ? '' : 'account',
        subBuilder: HostAccount.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'publicKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostAddDeployKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostAddDeployKeyRequest copyWith(
          void Function(HostAddDeployKeyRequest) updates) =>
      super.copyWith((message) => updates(message as HostAddDeployKeyRequest))
          as HostAddDeployKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostAddDeployKeyRequest() / HostAddDeployKeyRequest.new instead')
  static HostAddDeployKeyRequest create() => HostAddDeployKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => HostAddDeployKeyRequest._();
  @$core.override
  HostAddDeployKeyRequest createEmptyInstance() => HostAddDeployKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static HostAddDeployKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostAddDeployKeyRequest>(
          HostAddDeployKeyRequest.$_createMessage);
  static HostAddDeployKeyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  HostAccount get account => $_getN(0);
  @$pb.TagNumber(1)
  set account(HostAccount value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAccount() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccount() => $_clearField(1);
  @$pb.TagNumber(1)
  HostAccount ensureAccount() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get publicKey => $_getSZ(3);
  @$pb.TagNumber(4)
  set publicKey($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPublicKey() => $_has(3);
  @$pb.TagNumber(4)
  void clearPublicKey() => $_clearField(4);
}

class HostAddDeployKeyResponse extends $pb.GeneratedMessage {
  factory HostAddDeployKeyResponse() => HostAddDeployKeyResponse._();

  HostAddDeployKeyResponse._();

  factory HostAddDeployKeyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostAddDeployKeyResponse()..mergeFromBuffer(data, registry);
  factory HostAddDeployKeyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostAddDeployKeyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostAddDeployKeyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HostAddDeployKeyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostAddDeployKeyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostAddDeployKeyResponse copyWith(
          void Function(HostAddDeployKeyResponse) updates) =>
      super.copyWith((message) => updates(message as HostAddDeployKeyResponse))
          as HostAddDeployKeyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostAddDeployKeyResponse() / HostAddDeployKeyResponse.new instead')
  static HostAddDeployKeyResponse create() => HostAddDeployKeyResponse._();
  static $pb.GeneratedMessage $_createMessage() => HostAddDeployKeyResponse._();
  @$core.override
  HostAddDeployKeyResponse createEmptyInstance() =>
      HostAddDeployKeyResponse._();
  @$core.pragma('dart2js:noInline')
  static HostAddDeployKeyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostAddDeployKeyResponse>(
          HostAddDeployKeyResponse.$_createMessage);
  static HostAddDeployKeyResponse? _defaultInstance;
}

class TagList extends $pb.GeneratedMessage {
  factory TagList({
    $core.Iterable<$core.String>? tags,
  }) {
    final result = TagList._();
    if (tags != null) result.tags.addAll(tags);
    return result;
  }

  TagList._();

  factory TagList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TagList()..mergeFromBuffer(data, registry);
  factory TagList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TagList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TagList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: TagList.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'tags')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TagList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TagList copyWith(void Function(TagList) updates) =>
      super.copyWith((message) => updates(message as TagList)) as TagList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TagList() / TagList.new instead')
  static TagList create() => TagList._();
  static $pb.GeneratedMessage $_createMessage() => TagList._();
  @$core.override
  TagList createEmptyInstance() => TagList._();
  @$core.pragma('dart2js:noInline')
  static TagList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TagList>(TagList.$_createMessage);
  static TagList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get tags => $_getList(0);
}

class SaveNoteResponse extends $pb.GeneratedMessage {
  factory SaveNoteResponse({
    Note? note,
    $core.String? conflictCopy,
  }) {
    final result = SaveNoteResponse._();
    if (note != null) result.note = note;
    if (conflictCopy != null) result.conflictCopy = conflictCopy;
    return result;
  }

  SaveNoteResponse._();

  factory SaveNoteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveNoteResponse()..mergeFromBuffer(data, registry);
  factory SaveNoteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveNoteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveNoteResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SaveNoteResponse.$_createMessage)
    ..aOM<Note>(1, _omitFieldNames ? '' : 'note',
        subBuilder: Note.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'conflictCopy')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveNoteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveNoteResponse copyWith(void Function(SaveNoteResponse) updates) =>
      super.copyWith((message) => updates(message as SaveNoteResponse))
          as SaveNoteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveNoteResponse() / SaveNoteResponse.new instead')
  static SaveNoteResponse create() => SaveNoteResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveNoteResponse._();
  @$core.override
  SaveNoteResponse createEmptyInstance() => SaveNoteResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveNoteResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveNoteResponse>(
          SaveNoteResponse.$_createMessage);
  static SaveNoteResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Note get note => $_getN(0);
  @$pb.TagNumber(1)
  set note(Note value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasNote() => $_has(0);
  @$pb.TagNumber(1)
  void clearNote() => $_clearField(1);
  @$pb.TagNumber(1)
  Note ensureNote() => $_ensure(0);

  /// The file had changed and the edits could not be merged line by line; the
  /// other version was saved as conflict_copy next to it.
  @$pb.TagNumber(2)
  $core.String get conflictCopy => $_getSZ(1);
  @$pb.TagNumber(2)
  set conflictCopy($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasConflictCopy() => $_has(1);
  @$pb.TagNumber(2)
  void clearConflictCopy() => $_clearField(2);
}

class RenameNoteRequest extends $pb.GeneratedMessage {
  factory RenameNoteRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? newPath,
  }) {
    final result = RenameNoteRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (newPath != null) result.newPath = newPath;
    return result;
  }

  RenameNoteRequest._();

  factory RenameNoteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameNoteRequest()..mergeFromBuffer(data, registry);
  factory RenameNoteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameNoteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameNoteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameNoteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'newPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameNoteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameNoteRequest copyWith(void Function(RenameNoteRequest) updates) =>
      super.copyWith((message) => updates(message as RenameNoteRequest))
          as RenameNoteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RenameNoteRequest() / RenameNoteRequest.new instead')
  static RenameNoteRequest create() => RenameNoteRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameNoteRequest._();
  @$core.override
  RenameNoteRequest createEmptyInstance() => RenameNoteRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameNoteRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RenameNoteRequest>(
          RenameNoteRequest.$_createMessage);
  static RenameNoteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// New path relative to the notebook root; moves between folders too.
  @$pb.TagNumber(3)
  $core.String get newPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set newPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewPath() => $_clearField(3);
}

class RenameNoteResponse extends $pb.GeneratedMessage {
  factory RenameNoteResponse({
    Note? note,
    $core.Iterable<$core.String>? relinked,
  }) {
    final result = RenameNoteResponse._();
    if (note != null) result.note = note;
    if (relinked != null) result.relinked.addAll(relinked);
    return result;
  }

  RenameNoteResponse._();

  factory RenameNoteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameNoteResponse()..mergeFromBuffer(data, registry);
  factory RenameNoteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameNoteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameNoteResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameNoteResponse.$_createMessage)
    ..aOM<Note>(1, _omitFieldNames ? '' : 'note',
        subBuilder: Note.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'relinked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameNoteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameNoteResponse copyWith(void Function(RenameNoteResponse) updates) =>
      super.copyWith((message) => updates(message as RenameNoteResponse))
          as RenameNoteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RenameNoteResponse() / RenameNoteResponse.new instead')
  static RenameNoteResponse create() => RenameNoteResponse._();
  static $pb.GeneratedMessage $_createMessage() => RenameNoteResponse._();
  @$core.override
  RenameNoteResponse createEmptyInstance() => RenameNoteResponse._();
  @$core.pragma('dart2js:noInline')
  static RenameNoteResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameNoteResponse>(
          RenameNoteResponse.$_createMessage);
  static RenameNoteResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Note get note => $_getN(0);
  @$pb.TagNumber(1)
  set note(Note value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasNote() => $_has(0);
  @$pb.TagNumber(1)
  void clearNote() => $_clearField(1);
  @$pb.TagNumber(1)
  Note ensureNote() => $_ensure(0);

  /// Notes whose links to the moved files were updated, in the same commit:
  /// links to them, and links by path in them.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get relinked => $_getList(1);
}

class DeleteNoteRequest extends $pb.GeneratedMessage {
  factory DeleteNoteRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.Iterable<$core.String>? paths,
  }) {
    final result = DeleteNoteRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  DeleteNoteRequest._();

  factory DeleteNoteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNoteRequest()..mergeFromBuffer(data, registry);
  factory DeleteNoteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNoteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteNoteRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteNoteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..pPS(3, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNoteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNoteRequest copyWith(void Function(DeleteNoteRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteNoteRequest))
          as DeleteNoteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteNoteRequest() / DeleteNoteRequest.new instead')
  static DeleteNoteRequest create() => DeleteNoteRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteNoteRequest._();
  @$core.override
  DeleteNoteRequest createEmptyInstance() => DeleteNoteRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteNoteRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteNoteRequest>(
          DeleteNoteRequest.$_createMessage);
  static DeleteNoteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// Several at once, in one commit, instead of path.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get paths => $_getList(2);
}

class DeleteNoteResponse extends $pb.GeneratedMessage {
  factory DeleteNoteResponse({
    $core.Iterable<$core.String>? trashPaths,
  }) {
    final result = DeleteNoteResponse._();
    if (trashPaths != null) result.trashPaths.addAll(trashPaths);
    return result;
  }

  DeleteNoteResponse._();

  factory DeleteNoteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNoteResponse()..mergeFromBuffer(data, registry);
  factory DeleteNoteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteNoteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteNoteResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteNoteResponse.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'trashPaths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNoteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteNoteResponse copyWith(void Function(DeleteNoteResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteNoteResponse))
          as DeleteNoteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteNoteResponse() / DeleteNoteResponse.new instead')
  static DeleteNoteResponse create() => DeleteNoteResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteNoteResponse._();
  @$core.override
  DeleteNoteResponse createEmptyInstance() => DeleteNoteResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteNoteResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteNoteResponse>(
          DeleteNoteResponse.$_createMessage);
  static DeleteNoteResponse? _defaultInstance;

  /// Where the files are in the trash, in the order of the request; for
  /// RestoreTrash.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get trashPaths => $_getList(0);
}

class MoveNotesRequest extends $pb.GeneratedMessage {
  factory MoveNotesRequest({
    $core.String? notebookId,
    $core.Iterable<$core.String>? paths,
    $core.String? folder,
  }) {
    final result = MoveNotesRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (paths != null) result.paths.addAll(paths);
    if (folder != null) result.folder = folder;
    return result;
  }

  MoveNotesRequest._();

  factory MoveNotesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MoveNotesRequest()..mergeFromBuffer(data, registry);
  factory MoveNotesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MoveNotesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MoveNotesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MoveNotesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..aOS(3, _omitFieldNames ? '' : 'folder')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveNotesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveNotesRequest copyWith(void Function(MoveNotesRequest) updates) =>
      super.copyWith((message) => updates(message as MoveNotesRequest))
          as MoveNotesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MoveNotesRequest() / MoveNotesRequest.new instead')
  static MoveNotesRequest create() => MoveNotesRequest._();
  static $pb.GeneratedMessage $_createMessage() => MoveNotesRequest._();
  @$core.override
  MoveNotesRequest createEmptyInstance() => MoveNotesRequest._();
  @$core.pragma('dart2js:noInline')
  static MoveNotesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MoveNotesRequest>(
          MoveNotesRequest.$_createMessage);
  static MoveNotesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);

  /// Target folder, "" being the root.
  @$pb.TagNumber(3)
  $core.String get folder => $_getSZ(2);
  @$pb.TagNumber(3)
  set folder($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFolder() => $_has(2);
  @$pb.TagNumber(3)
  void clearFolder() => $_clearField(3);
}

class MoveNotesResponse extends $pb.GeneratedMessage {
  factory MoveNotesResponse({
    $core.Iterable<$core.String>? paths,
    $core.Iterable<$core.String>? relinked,
  }) {
    final result = MoveNotesResponse._();
    if (paths != null) result.paths.addAll(paths);
    if (relinked != null) result.relinked.addAll(relinked);
    return result;
  }

  MoveNotesResponse._();

  factory MoveNotesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MoveNotesResponse()..mergeFromBuffer(data, registry);
  factory MoveNotesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MoveNotesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MoveNotesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MoveNotesResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..pPS(2, _omitFieldNames ? '' : 'relinked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveNotesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveNotesResponse copyWith(void Function(MoveNotesResponse) updates) =>
      super.copyWith((message) => updates(message as MoveNotesResponse))
          as MoveNotesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MoveNotesResponse() / MoveNotesResponse.new instead')
  static MoveNotesResponse create() => MoveNotesResponse._();
  static $pb.GeneratedMessage $_createMessage() => MoveNotesResponse._();
  @$core.override
  MoveNotesResponse createEmptyInstance() => MoveNotesResponse._();
  @$core.pragma('dart2js:noInline')
  static MoveNotesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MoveNotesResponse>(
          MoveNotesResponse.$_createMessage);
  static MoveNotesResponse? _defaultInstance;

  /// The new paths, in the order of the request.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);

  /// As in RenameNoteResponse.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get relinked => $_getList(1);
}

class RenameFolderRequest extends $pb.GeneratedMessage {
  factory RenameFolderRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? newPath,
  }) {
    final result = RenameFolderRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (newPath != null) result.newPath = newPath;
    return result;
  }

  RenameFolderRequest._();

  factory RenameFolderRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameFolderRequest()..mergeFromBuffer(data, registry);
  factory RenameFolderRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameFolderRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameFolderRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameFolderRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'newPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameFolderRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameFolderRequest copyWith(void Function(RenameFolderRequest) updates) =>
      super.copyWith((message) => updates(message as RenameFolderRequest))
          as RenameFolderRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RenameFolderRequest() / RenameFolderRequest.new instead')
  static RenameFolderRequest create() => RenameFolderRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameFolderRequest._();
  @$core.override
  RenameFolderRequest createEmptyInstance() => RenameFolderRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameFolderRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameFolderRequest>(
          RenameFolderRequest.$_createMessage);
  static RenameFolderRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// New path relative to the notebook root; it must not exist yet.
  @$pb.TagNumber(3)
  $core.String get newPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set newPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewPath() => $_clearField(3);
}

class RenameFolderResponse extends $pb.GeneratedMessage {
  factory RenameFolderResponse({
    $core.Iterable<$core.String>? relinked,
  }) {
    final result = RenameFolderResponse._();
    if (relinked != null) result.relinked.addAll(relinked);
    return result;
  }

  RenameFolderResponse._();

  factory RenameFolderResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameFolderResponse()..mergeFromBuffer(data, registry);
  factory RenameFolderResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameFolderResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameFolderResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameFolderResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'relinked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameFolderResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameFolderResponse copyWith(void Function(RenameFolderResponse) updates) =>
      super.copyWith((message) => updates(message as RenameFolderResponse))
          as RenameFolderResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RenameFolderResponse() / RenameFolderResponse.new instead')
  static RenameFolderResponse create() => RenameFolderResponse._();
  static $pb.GeneratedMessage $_createMessage() => RenameFolderResponse._();
  @$core.override
  RenameFolderResponse createEmptyInstance() => RenameFolderResponse._();
  @$core.pragma('dart2js:noInline')
  static RenameFolderResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameFolderResponse>(
          RenameFolderResponse.$_createMessage);
  static RenameFolderResponse? _defaultInstance;

  /// As in RenameNoteResponse.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get relinked => $_getList(0);
}

class DeleteFolderRequest extends $pb.GeneratedMessage {
  factory DeleteFolderRequest({
    $core.String? notebookId,
    $core.String? path,
  }) {
    final result = DeleteFolderRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    return result;
  }

  DeleteFolderRequest._();

  factory DeleteFolderRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteFolderRequest()..mergeFromBuffer(data, registry);
  factory DeleteFolderRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteFolderRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteFolderRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteFolderRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteFolderRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteFolderRequest copyWith(void Function(DeleteFolderRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteFolderRequest))
          as DeleteFolderRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeleteFolderRequest() / DeleteFolderRequest.new instead')
  static DeleteFolderRequest create() => DeleteFolderRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteFolderRequest._();
  @$core.override
  DeleteFolderRequest createEmptyInstance() => DeleteFolderRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteFolderRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteFolderRequest>(
          DeleteFolderRequest.$_createMessage);
  static DeleteFolderRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);
}

class DeleteFolderResponse extends $pb.GeneratedMessage {
  factory DeleteFolderResponse({
    $core.Iterable<$core.String>? paths,
    $core.Iterable<$core.String>? trashPaths,
  }) {
    final result = DeleteFolderResponse._();
    if (paths != null) result.paths.addAll(paths);
    if (trashPaths != null) result.trashPaths.addAll(trashPaths);
    return result;
  }

  DeleteFolderResponse._();

  factory DeleteFolderResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteFolderResponse()..mergeFromBuffer(data, registry);
  factory DeleteFolderResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteFolderResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteFolderResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteFolderResponse.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..pPS(3, _omitFieldNames ? '' : 'trashPaths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteFolderResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteFolderResponse copyWith(void Function(DeleteFolderResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteFolderResponse))
          as DeleteFolderResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteFolderResponse() / DeleteFolderResponse.new instead')
  static DeleteFolderResponse create() => DeleteFolderResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteFolderResponse._();
  @$core.override
  DeleteFolderResponse createEmptyInstance() => DeleteFolderResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteFolderResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteFolderResponse>(
          DeleteFolderResponse.$_createMessage);
  static DeleteFolderResponse? _defaultInstance;

  /// The folder's files as they were, and where they are in the trash.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(0);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get trashPaths => $_getList(1);
}

class ListTrashRequest extends $pb.GeneratedMessage {
  factory ListTrashRequest({
    $core.String? notebookId,
  }) {
    final result = ListTrashRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  ListTrashRequest._();

  factory ListTrashRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTrashRequest()..mergeFromBuffer(data, registry);
  factory ListTrashRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTrashRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTrashRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListTrashRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTrashRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTrashRequest copyWith(void Function(ListTrashRequest) updates) =>
      super.copyWith((message) => updates(message as ListTrashRequest))
          as ListTrashRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListTrashRequest() / ListTrashRequest.new instead')
  static ListTrashRequest create() => ListTrashRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListTrashRequest._();
  @$core.override
  ListTrashRequest createEmptyInstance() => ListTrashRequest._();
  @$core.pragma('dart2js:noInline')
  static ListTrashRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListTrashRequest>(
          ListTrashRequest.$_createMessage);
  static ListTrashRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class TrashItem extends $pb.GeneratedMessage {
  factory TrashItem({
    $core.String? path,
    $core.String? title,
    $core.String? excerpt,
    $core.bool? note,
    $fixnum.Int64? deleted,
    $fixnum.Int64? size,
  }) {
    final result = TrashItem._();
    if (path != null) result.path = path;
    if (title != null) result.title = title;
    if (excerpt != null) result.excerpt = excerpt;
    if (note != null) result.note = note;
    if (deleted != null) result.deleted = deleted;
    if (size != null) result.size = size;
    return result;
  }

  TrashItem._();

  factory TrashItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrashItem()..mergeFromBuffer(data, registry);
  factory TrashItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TrashItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TrashItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: TrashItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..aOB(4, _omitFieldNames ? '' : 'note')
    ..aInt64(5, _omitFieldNames ? '' : 'deleted')
    ..aInt64(6, _omitFieldNames ? '' : 'size')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrashItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TrashItem copyWith(void Function(TrashItem) updates) =>
      super.copyWith((message) => updates(message as TrashItem)) as TrashItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TrashItem() / TrashItem.new instead')
  static TrashItem create() => TrashItem._();
  static $pb.GeneratedMessage $_createMessage() => TrashItem._();
  @$core.override
  TrashItem createEmptyInstance() => TrashItem._();
  @$core.pragma('dart2js:noInline')
  static TrashItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TrashItem>(TrashItem.$_createMessage);
  static TrashItem? _defaultInstance;

  /// Path in the trash, relative to .trash/; the same as where it was, unless
  /// a file of that path was in the trash already.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// Notes only: title and start of the text.
  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get note => $_getBF(3);
  @$pb.TagNumber(4)
  set note($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNote() => $_has(3);
  @$pb.TagNumber(4)
  void clearNote() => $_clearField(4);

  /// When it was deleted (Unix seconds), as far as the file's time tells.
  @$pb.TagNumber(5)
  $fixnum.Int64 get deleted => $_getI64(4);
  @$pb.TagNumber(5)
  set deleted($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDeleted() => $_has(4);
  @$pb.TagNumber(5)
  void clearDeleted() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get size => $_getI64(5);
  @$pb.TagNumber(6)
  set size($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSize() => $_has(5);
  @$pb.TagNumber(6)
  void clearSize() => $_clearField(6);
}

class ListTrashResponse extends $pb.GeneratedMessage {
  factory ListTrashResponse({
    $core.Iterable<TrashItem>? items,
  }) {
    final result = ListTrashResponse._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  ListTrashResponse._();

  factory ListTrashResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTrashResponse()..mergeFromBuffer(data, registry);
  factory ListTrashResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTrashResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTrashResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListTrashResponse.$_createMessage)
    ..pPM<TrashItem>(1, _omitFieldNames ? '' : 'items',
        subBuilder: TrashItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTrashResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTrashResponse copyWith(void Function(ListTrashResponse) updates) =>
      super.copyWith((message) => updates(message as ListTrashResponse))
          as ListTrashResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListTrashResponse() / ListTrashResponse.new instead')
  static ListTrashResponse create() => ListTrashResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListTrashResponse._();
  @$core.override
  ListTrashResponse createEmptyInstance() => ListTrashResponse._();
  @$core.pragma('dart2js:noInline')
  static ListTrashResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListTrashResponse>(
          ListTrashResponse.$_createMessage);
  static ListTrashResponse? _defaultInstance;

  /// Newest first.
  @$pb.TagNumber(1)
  $pb.PbList<TrashItem> get items => $_getList(0);
}

class RestoreTrashRequest extends $pb.GeneratedMessage {
  factory RestoreTrashRequest({
    $core.String? notebookId,
    $core.Iterable<$core.String>? paths,
  }) {
    final result = RestoreTrashRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  RestoreTrashRequest._();

  factory RestoreTrashRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreTrashRequest()..mergeFromBuffer(data, registry);
  factory RestoreTrashRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreTrashRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreTrashRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RestoreTrashRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreTrashRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreTrashRequest copyWith(void Function(RestoreTrashRequest) updates) =>
      super.copyWith((message) => updates(message as RestoreTrashRequest))
          as RestoreTrashRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RestoreTrashRequest() / RestoreTrashRequest.new instead')
  static RestoreTrashRequest create() => RestoreTrashRequest._();
  static $pb.GeneratedMessage $_createMessage() => RestoreTrashRequest._();
  @$core.override
  RestoreTrashRequest createEmptyInstance() => RestoreTrashRequest._();
  @$core.pragma('dart2js:noInline')
  static RestoreTrashRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestoreTrashRequest>(
          RestoreTrashRequest.$_createMessage);
  static RestoreTrashRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Paths in the trash.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);
}

class RestoreTrashResponse extends $pb.GeneratedMessage {
  factory RestoreTrashResponse({
    $core.Iterable<$core.String>? paths,
  }) {
    final result = RestoreTrashResponse._();
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  RestoreTrashResponse._();

  factory RestoreTrashResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreTrashResponse()..mergeFromBuffer(data, registry);
  factory RestoreTrashResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreTrashResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreTrashResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RestoreTrashResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreTrashResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreTrashResponse copyWith(void Function(RestoreTrashResponse) updates) =>
      super.copyWith((message) => updates(message as RestoreTrashResponse))
          as RestoreTrashResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RestoreTrashResponse() / RestoreTrashResponse.new instead')
  static RestoreTrashResponse create() => RestoreTrashResponse._();
  static $pb.GeneratedMessage $_createMessage() => RestoreTrashResponse._();
  @$core.override
  RestoreTrashResponse createEmptyInstance() => RestoreTrashResponse._();
  @$core.pragma('dart2js:noInline')
  static RestoreTrashResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestoreTrashResponse>(
          RestoreTrashResponse.$_createMessage);
  static RestoreTrashResponse? _defaultInstance;

  /// Where the files are now, in the order of the request; another name when
  /// a file of their path exists meanwhile.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);
}

class DeleteTrashRequest extends $pb.GeneratedMessage {
  factory DeleteTrashRequest({
    $core.String? notebookId,
    $core.Iterable<$core.String>? paths,
    $core.bool? all,
  }) {
    final result = DeleteTrashRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (paths != null) result.paths.addAll(paths);
    if (all != null) result.all = all;
    return result;
  }

  DeleteTrashRequest._();

  factory DeleteTrashRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTrashRequest()..mergeFromBuffer(data, registry);
  factory DeleteTrashRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTrashRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTrashRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteTrashRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..aOB(3, _omitFieldNames ? '' : 'all')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTrashRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTrashRequest copyWith(void Function(DeleteTrashRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteTrashRequest))
          as DeleteTrashRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteTrashRequest() / DeleteTrashRequest.new instead')
  static DeleteTrashRequest create() => DeleteTrashRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteTrashRequest._();
  @$core.override
  DeleteTrashRequest createEmptyInstance() => DeleteTrashRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteTrashRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteTrashRequest>(
          DeleteTrashRequest.$_createMessage);
  static DeleteTrashRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Paths in the trash.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);

  /// Everything in the trash.
  @$pb.TagNumber(3)
  $core.bool get all => $_getBF(2);
  @$pb.TagNumber(3)
  set all($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAll() => $_has(2);
  @$pb.TagNumber(3)
  void clearAll() => $_clearField(3);
}

class DeleteTrashResponse extends $pb.GeneratedMessage {
  factory DeleteTrashResponse() => DeleteTrashResponse._();

  DeleteTrashResponse._();

  factory DeleteTrashResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTrashResponse()..mergeFromBuffer(data, registry);
  factory DeleteTrashResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTrashResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTrashResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteTrashResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTrashResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTrashResponse copyWith(void Function(DeleteTrashResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteTrashResponse))
          as DeleteTrashResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeleteTrashResponse() / DeleteTrashResponse.new instead')
  static DeleteTrashResponse create() => DeleteTrashResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteTrashResponse._();
  @$core.override
  DeleteTrashResponse createEmptyInstance() => DeleteTrashResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteTrashResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteTrashResponse>(
          DeleteTrashResponse.$_createMessage);
  static DeleteTrashResponse? _defaultInstance;
}

class ExportZipRequest extends $pb.GeneratedMessage {
  factory ExportZipRequest({
    $core.String? notebookId,
  }) {
    final result = ExportZipRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  ExportZipRequest._();

  factory ExportZipRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportZipRequest()..mergeFromBuffer(data, registry);
  factory ExportZipRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportZipRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportZipRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ExportZipRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportZipRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportZipRequest copyWith(void Function(ExportZipRequest) updates) =>
      super.copyWith((message) => updates(message as ExportZipRequest))
          as ExportZipRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExportZipRequest() / ExportZipRequest.new instead')
  static ExportZipRequest create() => ExportZipRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExportZipRequest._();
  @$core.override
  ExportZipRequest createEmptyInstance() => ExportZipRequest._();
  @$core.pragma('dart2js:noInline')
  static ExportZipRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExportZipRequest>(
          ExportZipRequest.$_createMessage);
  static ExportZipRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class ExportZipResponse extends $pb.GeneratedMessage {
  factory ExportZipResponse({
    $core.List<$core.int>? data,
    $core.String? fileName,
  }) {
    final result = ExportZipResponse._();
    if (data != null) result.data = data;
    if (fileName != null) result.fileName = fileName;
    return result;
  }

  ExportZipResponse._();

  factory ExportZipResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportZipResponse()..mergeFromBuffer(data, registry);
  factory ExportZipResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportZipResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportZipResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ExportZipResponse.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'fileName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportZipResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportZipResponse copyWith(void Function(ExportZipResponse) updates) =>
      super.copyWith((message) => updates(message as ExportZipResponse))
          as ExportZipResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExportZipResponse() / ExportZipResponse.new instead')
  static ExportZipResponse create() => ExportZipResponse._();
  static $pb.GeneratedMessage $_createMessage() => ExportZipResponse._();
  @$core.override
  ExportZipResponse createEmptyInstance() => ExportZipResponse._();
  @$core.pragma('dart2js:noInline')
  static ExportZipResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ExportZipResponse>(
          ExportZipResponse.$_createMessage);
  static ExportZipResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fileName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fileName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileName() => $_clearField(2);
}

class CreateFolderRequest extends $pb.GeneratedMessage {
  factory CreateFolderRequest({
    $core.String? notebookId,
    $core.String? path,
  }) {
    final result = CreateFolderRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    return result;
  }

  CreateFolderRequest._();

  factory CreateFolderRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateFolderRequest()..mergeFromBuffer(data, registry);
  factory CreateFolderRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateFolderRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateFolderRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CreateFolderRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateFolderRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateFolderRequest copyWith(void Function(CreateFolderRequest) updates) =>
      super.copyWith((message) => updates(message as CreateFolderRequest))
          as CreateFolderRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateFolderRequest() / CreateFolderRequest.new instead')
  static CreateFolderRequest create() => CreateFolderRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateFolderRequest._();
  @$core.override
  CreateFolderRequest createEmptyInstance() => CreateFolderRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateFolderRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateFolderRequest>(
          CreateFolderRequest.$_createMessage);
  static CreateFolderRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);
}

class CreateFolderResponse extends $pb.GeneratedMessage {
  factory CreateFolderResponse() => CreateFolderResponse._();

  CreateFolderResponse._();

  factory CreateFolderResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateFolderResponse()..mergeFromBuffer(data, registry);
  factory CreateFolderResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateFolderResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateFolderResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CreateFolderResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateFolderResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateFolderResponse copyWith(void Function(CreateFolderResponse) updates) =>
      super.copyWith((message) => updates(message as CreateFolderResponse))
          as CreateFolderResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateFolderResponse() / CreateFolderResponse.new instead')
  static CreateFolderResponse create() => CreateFolderResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateFolderResponse._();
  @$core.override
  CreateFolderResponse createEmptyInstance() => CreateFolderResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateFolderResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateFolderResponse>(
          CreateFolderResponse.$_createMessage);
  static CreateFolderResponse? _defaultInstance;
}

class ListTagsRequest extends $pb.GeneratedMessage {
  factory ListTagsRequest({
    $core.String? notebookId,
  }) {
    final result = ListTagsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  ListTagsRequest._();

  factory ListTagsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTagsRequest()..mergeFromBuffer(data, registry);
  factory ListTagsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTagsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTagsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListTagsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTagsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTagsRequest copyWith(void Function(ListTagsRequest) updates) =>
      super.copyWith((message) => updates(message as ListTagsRequest))
          as ListTagsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListTagsRequest() / ListTagsRequest.new instead')
  static ListTagsRequest create() => ListTagsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListTagsRequest._();
  @$core.override
  ListTagsRequest createEmptyInstance() => ListTagsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListTagsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListTagsRequest>(
          ListTagsRequest.$_createMessage);
  static ListTagsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class Tag extends $pb.GeneratedMessage {
  factory Tag({
    $core.String? name,
    $core.int? noteCount,
    $core.String? color,
  }) {
    final result = Tag._();
    if (name != null) result.name = name;
    if (noteCount != null) result.noteCount = noteCount;
    if (color != null) result.color = color;
    return result;
  }

  Tag._();

  factory Tag.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Tag()..mergeFromBuffer(data, registry);
  factory Tag.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Tag()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Tag',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Tag.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aI(2, _omitFieldNames ? '' : 'noteCount')
    ..aOS(3, _omitFieldNames ? '' : 'color')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Tag clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Tag copyWith(void Function(Tag) updates) =>
      super.copyWith((message) => updates(message as Tag)) as Tag;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Tag() / Tag.new instead')
  static Tag create() => Tag._();
  static $pb.GeneratedMessage $_createMessage() => Tag._();
  @$core.override
  Tag createEmptyInstance() => Tag._();
  @$core.pragma('dart2js:noInline')
  static Tag getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Tag>(Tag.$_createMessage);
  static Tag? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get noteCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set noteCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNoteCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearNoteCount() => $_clearField(2);

  /// A colour name like the notes have; empty for none.
  @$pb.TagNumber(3)
  $core.String get color => $_getSZ(2);
  @$pb.TagNumber(3)
  set color($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasColor() => $_has(2);
  @$pb.TagNumber(3)
  void clearColor() => $_clearField(3);
}

class ListTagsResponse extends $pb.GeneratedMessage {
  factory ListTagsResponse({
    $core.Iterable<Tag>? tags,
  }) {
    final result = ListTagsResponse._();
    if (tags != null) result.tags.addAll(tags);
    return result;
  }

  ListTagsResponse._();

  factory ListTagsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTagsResponse()..mergeFromBuffer(data, registry);
  factory ListTagsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTagsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTagsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListTagsResponse.$_createMessage)
    ..pPM<Tag>(1, _omitFieldNames ? '' : 'tags',
        subBuilder: Tag.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTagsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTagsResponse copyWith(void Function(ListTagsResponse) updates) =>
      super.copyWith((message) => updates(message as ListTagsResponse))
          as ListTagsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListTagsResponse() / ListTagsResponse.new instead')
  static ListTagsResponse create() => ListTagsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListTagsResponse._();
  @$core.override
  ListTagsResponse createEmptyInstance() => ListTagsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListTagsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListTagsResponse>(
          ListTagsResponse.$_createMessage);
  static ListTagsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Tag> get tags => $_getList(0);
}

class RenameTagRequest extends $pb.GeneratedMessage {
  factory RenameTagRequest({
    $core.String? notebookId,
    $core.String? tag,
    $core.String? newName,
  }) {
    final result = RenameTagRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (tag != null) result.tag = tag;
    if (newName != null) result.newName = newName;
    return result;
  }

  RenameTagRequest._();

  factory RenameTagRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameTagRequest()..mergeFromBuffer(data, registry);
  factory RenameTagRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameTagRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameTagRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameTagRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'tag')
    ..aOS(3, _omitFieldNames ? '' : 'newName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameTagRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameTagRequest copyWith(void Function(RenameTagRequest) updates) =>
      super.copyWith((message) => updates(message as RenameTagRequest))
          as RenameTagRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RenameTagRequest() / RenameTagRequest.new instead')
  static RenameTagRequest create() => RenameTagRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameTagRequest._();
  @$core.override
  RenameTagRequest createEmptyInstance() => RenameTagRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameTagRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RenameTagRequest>(
          RenameTagRequest.$_createMessage);
  static RenameTagRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Matched ignoring case; tags below it (tag/sub) are renamed too.
  @$pb.TagNumber(2)
  $core.String get tag => $_getSZ(1);
  @$pb.TagNumber(2)
  set tag($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTag() => $_has(1);
  @$pb.TagNumber(2)
  void clearTag() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get newName => $_getSZ(2);
  @$pb.TagNumber(3)
  set newName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewName() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewName() => $_clearField(3);
}

class RenameTagResponse extends $pb.GeneratedMessage {
  factory RenameTagResponse({
    $core.Iterable<$core.String>? paths,
  }) {
    final result = RenameTagResponse._();
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  RenameTagResponse._();

  factory RenameTagResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameTagResponse()..mergeFromBuffer(data, registry);
  factory RenameTagResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameTagResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameTagResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameTagResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameTagResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameTagResponse copyWith(void Function(RenameTagResponse) updates) =>
      super.copyWith((message) => updates(message as RenameTagResponse))
          as RenameTagResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RenameTagResponse() / RenameTagResponse.new instead')
  static RenameTagResponse create() => RenameTagResponse._();
  static $pb.GeneratedMessage $_createMessage() => RenameTagResponse._();
  @$core.override
  RenameTagResponse createEmptyInstance() => RenameTagResponse._();
  @$core.pragma('dart2js:noInline')
  static RenameTagResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RenameTagResponse>(
          RenameTagResponse.$_createMessage);
  static RenameTagResponse? _defaultInstance;

  /// The notes that changed.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);
}

class DeleteTagRequest extends $pb.GeneratedMessage {
  factory DeleteTagRequest({
    $core.String? notebookId,
    $core.String? tag,
  }) {
    final result = DeleteTagRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (tag != null) result.tag = tag;
    return result;
  }

  DeleteTagRequest._();

  factory DeleteTagRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTagRequest()..mergeFromBuffer(data, registry);
  factory DeleteTagRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTagRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTagRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteTagRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'tag')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTagRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTagRequest copyWith(void Function(DeleteTagRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteTagRequest))
          as DeleteTagRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteTagRequest() / DeleteTagRequest.new instead')
  static DeleteTagRequest create() => DeleteTagRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteTagRequest._();
  @$core.override
  DeleteTagRequest createEmptyInstance() => DeleteTagRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteTagRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteTagRequest>(
          DeleteTagRequest.$_createMessage);
  static DeleteTagRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tag => $_getSZ(1);
  @$pb.TagNumber(2)
  set tag($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTag() => $_has(1);
  @$pb.TagNumber(2)
  void clearTag() => $_clearField(2);
}

class DeleteTagResponse extends $pb.GeneratedMessage {
  factory DeleteTagResponse({
    $core.Iterable<$core.String>? paths,
  }) {
    final result = DeleteTagResponse._();
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  DeleteTagResponse._();

  factory DeleteTagResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTagResponse()..mergeFromBuffer(data, registry);
  factory DeleteTagResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteTagResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTagResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteTagResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTagResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTagResponse copyWith(void Function(DeleteTagResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteTagResponse))
          as DeleteTagResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteTagResponse() / DeleteTagResponse.new instead')
  static DeleteTagResponse create() => DeleteTagResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteTagResponse._();
  @$core.override
  DeleteTagResponse createEmptyInstance() => DeleteTagResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteTagResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteTagResponse>(
          DeleteTagResponse.$_createMessage);
  static DeleteTagResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);
}

class SetTagColorRequest extends $pb.GeneratedMessage {
  factory SetTagColorRequest({
    $core.String? notebookId,
    $core.String? tag,
    $core.String? color,
  }) {
    final result = SetTagColorRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (tag != null) result.tag = tag;
    if (color != null) result.color = color;
    return result;
  }

  SetTagColorRequest._();

  factory SetTagColorRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetTagColorRequest()..mergeFromBuffer(data, registry);
  factory SetTagColorRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetTagColorRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetTagColorRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SetTagColorRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'tag')
    ..aOS(3, _omitFieldNames ? '' : 'color')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetTagColorRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetTagColorRequest copyWith(void Function(SetTagColorRequest) updates) =>
      super.copyWith((message) => updates(message as SetTagColorRequest))
          as SetTagColorRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetTagColorRequest() / SetTagColorRequest.new instead')
  static SetTagColorRequest create() => SetTagColorRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetTagColorRequest._();
  @$core.override
  SetTagColorRequest createEmptyInstance() => SetTagColorRequest._();
  @$core.pragma('dart2js:noInline')
  static SetTagColorRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetTagColorRequest>(
          SetTagColorRequest.$_createMessage);
  static SetTagColorRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tag => $_getSZ(1);
  @$pb.TagNumber(2)
  set tag($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTag() => $_has(1);
  @$pb.TagNumber(2)
  void clearTag() => $_clearField(2);

  /// Empty removes the colour.
  @$pb.TagNumber(3)
  $core.String get color => $_getSZ(2);
  @$pb.TagNumber(3)
  set color($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasColor() => $_has(2);
  @$pb.TagNumber(3)
  void clearColor() => $_clearField(3);
}

class SetTagColorResponse extends $pb.GeneratedMessage {
  factory SetTagColorResponse() => SetTagColorResponse._();

  SetTagColorResponse._();

  factory SetTagColorResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetTagColorResponse()..mergeFromBuffer(data, registry);
  factory SetTagColorResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetTagColorResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetTagColorResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SetTagColorResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetTagColorResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetTagColorResponse copyWith(void Function(SetTagColorResponse) updates) =>
      super.copyWith((message) => updates(message as SetTagColorResponse))
          as SetTagColorResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SetTagColorResponse() / SetTagColorResponse.new instead')
  static SetTagColorResponse create() => SetTagColorResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetTagColorResponse._();
  @$core.override
  SetTagColorResponse createEmptyInstance() => SetTagColorResponse._();
  @$core.pragma('dart2js:noInline')
  static SetTagColorResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetTagColorResponse>(
          SetTagColorResponse.$_createMessage);
  static SetTagColorResponse? _defaultInstance;
}

class CompareNotesRequest extends $pb.GeneratedMessage {
  factory CompareNotesRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? otherPath,
  }) {
    final result = CompareNotesRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (otherPath != null) result.otherPath = otherPath;
    return result;
  }

  CompareNotesRequest._();

  factory CompareNotesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareNotesRequest()..mergeFromBuffer(data, registry);
  factory CompareNotesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareNotesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompareNotesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CompareNotesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'otherPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareNotesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareNotesRequest copyWith(void Function(CompareNotesRequest) updates) =>
      super.copyWith((message) => updates(message as CompareNotesRequest))
          as CompareNotesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CompareNotesRequest() / CompareNotesRequest.new instead')
  static CompareNotesRequest create() => CompareNotesRequest._();
  static $pb.GeneratedMessage $_createMessage() => CompareNotesRequest._();
  @$core.override
  CompareNotesRequest createEmptyInstance() => CompareNotesRequest._();
  @$core.pragma('dart2js:noInline')
  static CompareNotesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompareNotesRequest>(
          CompareNotesRequest.$_createMessage);
  static CompareNotesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// The note, and the other version (its conflict copy). Both whole files.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get otherPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set otherPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOtherPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearOtherPath() => $_clearField(3);
}

class CompareNotesResponse extends $pb.GeneratedMessage {
  factory CompareNotesResponse({
    $core.Iterable<ConflictChunk>? chunks,
    $core.bool? hasBase,
  }) {
    final result = CompareNotesResponse._();
    if (chunks != null) result.chunks.addAll(chunks);
    if (hasBase != null) result.hasBase = hasBase;
    return result;
  }

  CompareNotesResponse._();

  factory CompareNotesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareNotesResponse()..mergeFromBuffer(data, registry);
  factory CompareNotesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareNotesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompareNotesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CompareNotesResponse.$_createMessage)
    ..pPM<ConflictChunk>(2, _omitFieldNames ? '' : 'chunks',
        subBuilder: ConflictChunk.$_createMessage)
    ..aOB(3, _omitFieldNames ? '' : 'hasBase')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareNotesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareNotesResponse copyWith(void Function(CompareNotesResponse) updates) =>
      super.copyWith((message) => updates(message as CompareNotesResponse))
          as CompareNotesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompareNotesResponse() / CompareNotesResponse.new instead')
  static CompareNotesResponse create() => CompareNotesResponse._();
  static $pb.GeneratedMessage $_createMessage() => CompareNotesResponse._();
  @$core.override
  CompareNotesResponse createEmptyInstance() => CompareNotesResponse._();
  @$core.pragma('dart2js:noInline')
  static CompareNotesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompareNotesResponse>(
          CompareNotesResponse.$_createMessage);
  static CompareNotesResponse? _defaultInstance;

  /// Both files in order, cut into the lines they share and the places they
  /// differ. Front matter keys only one side changed, tags each side added
  /// or removed and the later modified date are already in both.
  @$pb.TagNumber(2)
  $pb.PbList<ConflictChunk> get chunks => $_getList(0);

  /// The version both were edited from was found, so the chunks tell which
  /// side changed what. Without it every difference is a conflict.
  @$pb.TagNumber(3)
  $core.bool get hasBase => $_getBF(1);
  @$pb.TagNumber(3)
  set hasBase($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(3)
  $core.bool hasHasBase() => $_has(1);
  @$pb.TagNumber(3)
  void clearHasBase() => $_clearField(3);
}

class ConflictChunk extends $pb.GeneratedMessage {
  factory ConflictChunk({
    ConflictChunkKind? kind,
    $core.Iterable<$core.String>? base,
    $core.Iterable<$core.String>? ours,
    $core.Iterable<$core.String>? theirs,
  }) {
    final result = ConflictChunk._();
    if (kind != null) result.kind = kind;
    if (base != null) result.base.addAll(base);
    if (ours != null) result.ours.addAll(ours);
    if (theirs != null) result.theirs.addAll(theirs);
    return result;
  }

  ConflictChunk._();

  factory ConflictChunk.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConflictChunk()..mergeFromBuffer(data, registry);
  factory ConflictChunk.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConflictChunk()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConflictChunk',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ConflictChunk.$_createMessage)
    ..aE<ConflictChunkKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: ConflictChunkKind.values)
    ..pPS(2, _omitFieldNames ? '' : 'base')
    ..pPS(3, _omitFieldNames ? '' : 'ours')
    ..pPS(4, _omitFieldNames ? '' : 'theirs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConflictChunk clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConflictChunk copyWith(void Function(ConflictChunk) updates) =>
      super.copyWith((message) => updates(message as ConflictChunk))
          as ConflictChunk;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConflictChunk() / ConflictChunk.new instead')
  static ConflictChunk create() => ConflictChunk._();
  static $pb.GeneratedMessage $_createMessage() => ConflictChunk._();
  @$core.override
  ConflictChunk createEmptyInstance() => ConflictChunk._();
  @$core.pragma('dart2js:noInline')
  static ConflictChunk getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConflictChunk>(
          ConflictChunk.$_createMessage);
  static ConflictChunk? _defaultInstance;

  @$pb.TagNumber(1)
  ConflictChunkKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(ConflictChunkKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  /// Lines without their line breaks: the base's (with has_base), the
  /// note's and the other version's. SAME chunks have them in ours.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get base => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get ours => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get theirs => $_getList(3);
}

class ResolveConflictRequest extends $pb.GeneratedMessage {
  factory ResolveConflictRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.String? copyPath,
    $core.String? content,
  }) {
    final result = ResolveConflictRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (copyPath != null) result.copyPath = copyPath;
    if (content != null) result.content = content;
    return result;
  }

  ResolveConflictRequest._();

  factory ResolveConflictRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveConflictRequest()..mergeFromBuffer(data, registry);
  factory ResolveConflictRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveConflictRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveConflictRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ResolveConflictRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'copyPath')
    ..aOS(4, _omitFieldNames ? '' : 'content')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveConflictRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveConflictRequest copyWith(
          void Function(ResolveConflictRequest) updates) =>
      super.copyWith((message) => updates(message as ResolveConflictRequest))
          as ResolveConflictRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveConflictRequest() / ResolveConflictRequest.new instead')
  static ResolveConflictRequest create() => ResolveConflictRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResolveConflictRequest._();
  @$core.override
  ResolveConflictRequest createEmptyInstance() => ResolveConflictRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveConflictRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveConflictRequest>(
          ResolveConflictRequest.$_createMessage);
  static ResolveConflictRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// The conflict copy to delete; empty when the note itself had conflict
  /// markers.
  @$pb.TagNumber(3)
  $core.String get copyPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set copyPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCopyPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearCopyPath() => $_clearField(3);

  /// The whole file, front matter included.
  @$pb.TagNumber(4)
  $core.String get content => $_getSZ(3);
  @$pb.TagNumber(4)
  set content($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContent() => $_has(3);
  @$pb.TagNumber(4)
  void clearContent() => $_clearField(4);
}

class NamedFile extends $pb.GeneratedMessage {
  factory NamedFile({
    $core.String? name,
    $core.List<$core.int>? data,
  }) {
    final result = NamedFile._();
    if (name != null) result.name = name;
    if (data != null) result.data = data;
    return result;
  }

  NamedFile._();

  factory NamedFile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NamedFile()..mergeFromBuffer(data, registry);
  factory NamedFile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NamedFile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NamedFile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: NamedFile.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NamedFile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NamedFile copyWith(void Function(NamedFile) updates) =>
      super.copyWith((message) => updates(message as NamedFile)) as NamedFile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NamedFile() / NamedFile.new instead')
  static NamedFile create() => NamedFile._();
  static $pb.GeneratedMessage $_createMessage() => NamedFile._();
  @$core.override
  NamedFile createEmptyInstance() => NamedFile._();
  @$core.pragma('dart2js:noInline')
  static NamedFile getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NamedFile>(NamedFile.$_createMessage);
  static NamedFile? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get data => $_getN(1);
  @$pb.TagNumber(2)
  set data($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasData() => $_has(1);
  @$pb.TagNumber(2)
  void clearData() => $_clearField(2);
}

class ImportKeepRequest extends $pb.GeneratedMessage {
  factory ImportKeepRequest({
    $core.String? notebookId,
    $core.Iterable<NamedFile>? files,
    $core.String? folder,
  }) {
    final result = ImportKeepRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (files != null) result.files.addAll(files);
    if (folder != null) result.folder = folder;
    return result;
  }

  ImportKeepRequest._();

  factory ImportKeepRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportKeepRequest()..mergeFromBuffer(data, registry);
  factory ImportKeepRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportKeepRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportKeepRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ImportKeepRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..pPM<NamedFile>(2, _omitFieldNames ? '' : 'files',
        subBuilder: NamedFile.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'folder')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportKeepRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportKeepRequest copyWith(void Function(ImportKeepRequest) updates) =>
      super.copyWith((message) => updates(message as ImportKeepRequest))
          as ImportKeepRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImportKeepRequest() / ImportKeepRequest.new instead')
  static ImportKeepRequest create() => ImportKeepRequest._();
  static $pb.GeneratedMessage $_createMessage() => ImportKeepRequest._();
  @$core.override
  ImportKeepRequest createEmptyInstance() => ImportKeepRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportKeepRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ImportKeepRequest>(
          ImportKeepRequest.$_createMessage);
  static ImportKeepRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// The Takeout .zip, or the .json files of the notes with the files they
  /// attach.
  @$pb.TagNumber(2)
  $pb.PbList<NamedFile> get files => $_getList(1);

  /// Where the notes go; "" is the top folder.
  @$pb.TagNumber(3)
  $core.String get folder => $_getSZ(2);
  @$pb.TagNumber(3)
  set folder($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFolder() => $_has(2);
  @$pb.TagNumber(3)
  void clearFolder() => $_clearField(3);
}

class ImportKeepResponse extends $pb.GeneratedMessage {
  factory ImportKeepResponse({
    $core.int? imported,
    $core.int? trashed,
    $core.int? attachments,
    $core.Iterable<$core.String>? problems,
  }) {
    final result = ImportKeepResponse._();
    if (imported != null) result.imported = imported;
    if (trashed != null) result.trashed = trashed;
    if (attachments != null) result.attachments = attachments;
    if (problems != null) result.problems.addAll(problems);
    return result;
  }

  ImportKeepResponse._();

  factory ImportKeepResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportKeepResponse()..mergeFromBuffer(data, registry);
  factory ImportKeepResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportKeepResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportKeepResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ImportKeepResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'imported')
    ..aI(2, _omitFieldNames ? '' : 'trashed')
    ..aI(3, _omitFieldNames ? '' : 'attachments')
    ..pPS(4, _omitFieldNames ? '' : 'problems')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportKeepResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportKeepResponse copyWith(void Function(ImportKeepResponse) updates) =>
      super.copyWith((message) => updates(message as ImportKeepResponse))
          as ImportKeepResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImportKeepResponse() / ImportKeepResponse.new instead')
  static ImportKeepResponse create() => ImportKeepResponse._();
  static $pb.GeneratedMessage $_createMessage() => ImportKeepResponse._();
  @$core.override
  ImportKeepResponse createEmptyInstance() => ImportKeepResponse._();
  @$core.pragma('dart2js:noInline')
  static ImportKeepResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportKeepResponse>(
          ImportKeepResponse.$_createMessage);
  static ImportKeepResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get imported => $_getIZ(0);
  @$pb.TagNumber(1)
  set imported($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasImported() => $_has(0);
  @$pb.TagNumber(1)
  void clearImported() => $_clearField(1);

  /// Notes in Keep's trash are left out.
  @$pb.TagNumber(2)
  $core.int get trashed => $_getIZ(1);
  @$pb.TagNumber(2)
  set trashed($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTrashed() => $_has(1);
  @$pb.TagNumber(2)
  void clearTrashed() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get attachments => $_getIZ(2);
  @$pb.TagNumber(3)
  set attachments($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAttachments() => $_has(2);
  @$pb.TagNumber(3)
  void clearAttachments() => $_clearField(3);

  /// Notes or files that could not be read, with the reason.
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get problems => $_getList(3);
}

class GetLinkPreviewRequest extends $pb.GeneratedMessage {
  factory GetLinkPreviewRequest({
    $core.String? url,
  }) {
    final result = GetLinkPreviewRequest._();
    if (url != null) result.url = url;
    return result;
  }

  GetLinkPreviewRequest._();

  factory GetLinkPreviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLinkPreviewRequest()..mergeFromBuffer(data, registry);
  factory GetLinkPreviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLinkPreviewRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetLinkPreviewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetLinkPreviewRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLinkPreviewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLinkPreviewRequest copyWith(
          void Function(GetLinkPreviewRequest) updates) =>
      super.copyWith((message) => updates(message as GetLinkPreviewRequest))
          as GetLinkPreviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetLinkPreviewRequest() / GetLinkPreviewRequest.new instead')
  static GetLinkPreviewRequest create() => GetLinkPreviewRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetLinkPreviewRequest._();
  @$core.override
  GetLinkPreviewRequest createEmptyInstance() => GetLinkPreviewRequest._();
  @$core.pragma('dart2js:noInline')
  static GetLinkPreviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetLinkPreviewRequest>(
          GetLinkPreviewRequest.$_createMessage);
  static GetLinkPreviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);
}

class LinkPreview extends $pb.GeneratedMessage {
  factory LinkPreview({
    $core.String? url,
    $core.String? title,
    $core.String? description,
    $core.String? siteName,
    $core.List<$core.int>? image,
    $core.String? imageMimeType,
  }) {
    final result = LinkPreview._();
    if (url != null) result.url = url;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (siteName != null) result.siteName = siteName;
    if (image != null) result.image = image;
    if (imageMimeType != null) result.imageMimeType = imageMimeType;
    return result;
  }

  LinkPreview._();

  factory LinkPreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreview()..mergeFromBuffer(data, registry);
  factory LinkPreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkPreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: LinkPreview.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'siteName')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'image', $pb.PbFieldType.OY)
    ..aOS(6, _omitFieldNames ? '' : 'imageMimeType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreview copyWith(void Function(LinkPreview) updates) =>
      super.copyWith((message) => updates(message as LinkPreview))
          as LinkPreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LinkPreview() / LinkPreview.new instead')
  static LinkPreview create() => LinkPreview._();
  static $pb.GeneratedMessage $_createMessage() => LinkPreview._();
  @$core.override
  LinkPreview createEmptyInstance() => LinkPreview._();
  @$core.pragma('dart2js:noInline')
  static LinkPreview getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LinkPreview>(
          LinkPreview.$_createMessage);
  static LinkPreview? _defaultInstance;

  /// The address after redirects.
  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get siteName => $_getSZ(3);
  @$pb.TagNumber(4)
  set siteName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSiteName() => $_has(3);
  @$pb.TagNumber(4)
  void clearSiteName() => $_clearField(4);

  /// The page's preview image, when it has one and it is small enough.
  @$pb.TagNumber(5)
  $core.List<$core.int> get image => $_getN(4);
  @$pb.TagNumber(5)
  set image($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasImage() => $_has(4);
  @$pb.TagNumber(5)
  void clearImage() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get imageMimeType => $_getSZ(5);
  @$pb.TagNumber(6)
  set imageMimeType($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasImageMimeType() => $_has(5);
  @$pb.TagNumber(6)
  void clearImageMimeType() => $_clearField(6);
}

class TakeShareRequest extends $pb.GeneratedMessage {
  factory TakeShareRequest({
    $core.String? id,
  }) {
    final result = TakeShareRequest._();
    if (id != null) result.id = id;
    return result;
  }

  TakeShareRequest._();

  factory TakeShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TakeShareRequest()..mergeFromBuffer(data, registry);
  factory TakeShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TakeShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TakeShareRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: TakeShareRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TakeShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TakeShareRequest copyWith(void Function(TakeShareRequest) updates) =>
      super.copyWith((message) => updates(message as TakeShareRequest))
          as TakeShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TakeShareRequest() / TakeShareRequest.new instead')
  static TakeShareRequest create() => TakeShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => TakeShareRequest._();
  @$core.override
  TakeShareRequest createEmptyInstance() => TakeShareRequest._();
  @$core.pragma('dart2js:noInline')
  static TakeShareRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TakeShareRequest>(
          TakeShareRequest.$_createMessage);
  static TakeShareRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class TakeShareResponse extends $pb.GeneratedMessage {
  factory TakeShareResponse({
    $core.String? title,
    $core.String? text,
    $core.Iterable<NamedFile>? files,
  }) {
    final result = TakeShareResponse._();
    if (title != null) result.title = title;
    if (text != null) result.text = text;
    if (files != null) result.files.addAll(files);
    return result;
  }

  TakeShareResponse._();

  factory TakeShareResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TakeShareResponse()..mergeFromBuffer(data, registry);
  factory TakeShareResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TakeShareResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TakeShareResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: TakeShareResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..pPM<NamedFile>(3, _omitFieldNames ? '' : 'files',
        subBuilder: NamedFile.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TakeShareResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TakeShareResponse copyWith(void Function(TakeShareResponse) updates) =>
      super.copyWith((message) => updates(message as TakeShareResponse))
          as TakeShareResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TakeShareResponse() / TakeShareResponse.new instead')
  static TakeShareResponse create() => TakeShareResponse._();
  static $pb.GeneratedMessage $_createMessage() => TakeShareResponse._();
  @$core.override
  TakeShareResponse createEmptyInstance() => TakeShareResponse._();
  @$core.pragma('dart2js:noInline')
  static TakeShareResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TakeShareResponse>(
          TakeShareResponse.$_createMessage);
  static TakeShareResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<NamedFile> get files => $_getList(2);
}

class SyncRequest extends $pb.GeneratedMessage {
  factory SyncRequest({
    $core.String? notebookId,
  }) {
    final result = SyncRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  SyncRequest._();

  factory SyncRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncRequest()..mergeFromBuffer(data, registry);
  factory SyncRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SyncRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncRequest copyWith(void Function(SyncRequest) updates) =>
      super.copyWith((message) => updates(message as SyncRequest))
          as SyncRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncRequest() / SyncRequest.new instead')
  static SyncRequest create() => SyncRequest._();
  static $pb.GeneratedMessage $_createMessage() => SyncRequest._();
  @$core.override
  SyncRequest createEmptyInstance() => SyncRequest._();
  @$core.pragma('dart2js:noInline')
  static SyncRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncRequest>(
          SyncRequest.$_createMessage);
  static SyncRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class SyncAllRequest extends $pb.GeneratedMessage {
  factory SyncAllRequest() => SyncAllRequest._();

  SyncAllRequest._();

  factory SyncAllRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncAllRequest()..mergeFromBuffer(data, registry);
  factory SyncAllRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncAllRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncAllRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SyncAllRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncAllRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncAllRequest copyWith(void Function(SyncAllRequest) updates) =>
      super.copyWith((message) => updates(message as SyncAllRequest))
          as SyncAllRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncAllRequest() / SyncAllRequest.new instead')
  static SyncAllRequest create() => SyncAllRequest._();
  static $pb.GeneratedMessage $_createMessage() => SyncAllRequest._();
  @$core.override
  SyncAllRequest createEmptyInstance() => SyncAllRequest._();
  @$core.pragma('dart2js:noInline')
  static SyncAllRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncAllRequest>(
          SyncAllRequest.$_createMessage);
  static SyncAllRequest? _defaultInstance;
}

class SyncAllResponse extends $pb.GeneratedMessage {
  factory SyncAllResponse({
    $core.Iterable<$core.MapEntry<$core.String, SyncStatus>>? statuses,
  }) {
    final result = SyncAllResponse._();
    if (statuses != null) result.statuses.addEntries(statuses);
    return result;
  }

  SyncAllResponse._();

  factory SyncAllResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncAllResponse()..mergeFromBuffer(data, registry);
  factory SyncAllResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncAllResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncAllResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SyncAllResponse.$_createMessage)
    ..m<$core.String, SyncStatus>(1, _omitFieldNames ? '' : 'statuses',
        entryClassName: 'SyncAllResponse.StatusesEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: SyncStatus.$_createMessage,
        valueDefaultOrMaker: SyncStatus.getDefault,
        packageName: const $pb.PackageName('githeft.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncAllResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncAllResponse copyWith(void Function(SyncAllResponse) updates) =>
      super.copyWith((message) => updates(message as SyncAllResponse))
          as SyncAllResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncAllResponse() / SyncAllResponse.new instead')
  static SyncAllResponse create() => SyncAllResponse._();
  static $pb.GeneratedMessage $_createMessage() => SyncAllResponse._();
  @$core.override
  SyncAllResponse createEmptyInstance() => SyncAllResponse._();
  @$core.pragma('dart2js:noInline')
  static SyncAllResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncAllResponse>(
          SyncAllResponse.$_createMessage);
  static SyncAllResponse? _defaultInstance;

  /// Notebook id to its status after the sync.
  @$pb.TagNumber(1)
  $pb.PbMap<$core.String, SyncStatus> get statuses => $_getMap(0);
}

class GetSyncStatusRequest extends $pb.GeneratedMessage {
  factory GetSyncStatusRequest({
    $core.String? notebookId,
  }) {
    final result = GetSyncStatusRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  GetSyncStatusRequest._();

  factory GetSyncStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSyncStatusRequest()..mergeFromBuffer(data, registry);
  factory GetSyncStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSyncStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSyncStatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetSyncStatusRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSyncStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSyncStatusRequest copyWith(void Function(GetSyncStatusRequest) updates) =>
      super.copyWith((message) => updates(message as GetSyncStatusRequest))
          as GetSyncStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSyncStatusRequest() / GetSyncStatusRequest.new instead')
  static GetSyncStatusRequest create() => GetSyncStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSyncStatusRequest._();
  @$core.override
  GetSyncStatusRequest createEmptyInstance() => GetSyncStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSyncStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSyncStatusRequest>(
          GetSyncStatusRequest.$_createMessage);
  static GetSyncStatusRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class SyncStatus extends $pb.GeneratedMessage {
  factory SyncStatus({
    SyncState? state,
    $fixnum.Int64? lastSync,
    $core.String? error,
    $core.int? ahead,
    $core.int? pendingChanges,
    $core.Iterable<$core.String>? changedPaths,
    $core.Iterable<$core.String>? conflicts,
    Commit? checkedOut,
    $core.String? branch,
    $core.int? behind,
    $core.Iterable<MirrorStatus>? mirrors,
  }) {
    final result = SyncStatus._();
    if (state != null) result.state = state;
    if (lastSync != null) result.lastSync = lastSync;
    if (error != null) result.error = error;
    if (ahead != null) result.ahead = ahead;
    if (pendingChanges != null) result.pendingChanges = pendingChanges;
    if (changedPaths != null) result.changedPaths.addAll(changedPaths);
    if (conflicts != null) result.conflicts.addAll(conflicts);
    if (checkedOut != null) result.checkedOut = checkedOut;
    if (branch != null) result.branch = branch;
    if (behind != null) result.behind = behind;
    if (mirrors != null) result.mirrors.addAll(mirrors);
    return result;
  }

  SyncStatus._();

  factory SyncStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncStatus()..mergeFromBuffer(data, registry);
  factory SyncStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SyncStatus.$_createMessage)
    ..aE<SyncState>(1, _omitFieldNames ? '' : 'state',
        enumValues: SyncState.values)
    ..aInt64(2, _omitFieldNames ? '' : 'lastSync')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..aI(4, _omitFieldNames ? '' : 'ahead')
    ..aI(5, _omitFieldNames ? '' : 'pendingChanges')
    ..pPS(6, _omitFieldNames ? '' : 'changedPaths')
    ..pPS(7, _omitFieldNames ? '' : 'conflicts')
    ..aOM<Commit>(8, _omitFieldNames ? '' : 'checkedOut',
        subBuilder: Commit.$_createMessage)
    ..aOS(9, _omitFieldNames ? '' : 'branch')
    ..aI(10, _omitFieldNames ? '' : 'behind')
    ..pPM<MirrorStatus>(11, _omitFieldNames ? '' : 'mirrors',
        subBuilder: MirrorStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncStatus copyWith(void Function(SyncStatus) updates) =>
      super.copyWith((message) => updates(message as SyncStatus)) as SyncStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncStatus() / SyncStatus.new instead')
  static SyncStatus create() => SyncStatus._();
  static $pb.GeneratedMessage $_createMessage() => SyncStatus._();
  @$core.override
  SyncStatus createEmptyInstance() => SyncStatus._();
  @$core.pragma('dart2js:noInline')
  static SyncStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncStatus>(SyncStatus.$_createMessage);
  static SyncStatus? _defaultInstance;

  @$pb.TagNumber(1)
  SyncState get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(SyncState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  /// Unix seconds of the last successful sync; 0 when never synced.
  @$pb.TagNumber(2)
  $fixnum.Int64 get lastSync => $_getI64(1);
  @$pb.TagNumber(2)
  set lastSync($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastSync() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastSync() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);

  /// Local commits not pushed yet.
  @$pb.TagNumber(4)
  $core.int get ahead => $_getIZ(3);
  @$pb.TagNumber(4)
  set ahead($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAhead() => $_has(3);
  @$pb.TagNumber(4)
  void clearAhead() => $_clearField(4);

  /// Files with uncommitted changes.
  @$pb.TagNumber(5)
  $core.int get pendingChanges => $_getIZ(4);
  @$pb.TagNumber(5)
  set pendingChanges($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPendingChanges() => $_has(4);
  @$pb.TagNumber(5)
  void clearPendingChanges() => $_clearField(5);

  /// Notes that changed in the last sync, so the app can refresh them.
  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get changedPaths => $_getList(5);

  /// Conflict copies the last sync created.
  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get conflicts => $_getList(6);

  /// Set while an older commit is checked out (Checkout): the notebook shows
  /// that version, read only, and does not sync.
  @$pb.TagNumber(8)
  Commit get checkedOut => $_getN(7);
  @$pb.TagNumber(8)
  set checkedOut(Commit value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasCheckedOut() => $_has(7);
  @$pb.TagNumber(8)
  void clearCheckedOut() => $_clearField(8);
  @$pb.TagNumber(8)
  Commit ensureCheckedOut() => $_ensure(7);

  /// The branch the notebook shows and syncs.
  @$pb.TagNumber(9)
  $core.String get branch => $_getSZ(8);
  @$pb.TagNumber(9)
  set branch($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasBranch() => $_has(8);
  @$pb.TagNumber(9)
  void clearBranch() => $_clearField(9);

  /// Commits of the remote, as last fetched, not here yet.
  @$pb.TagNumber(10)
  $core.int get behind => $_getIZ(9);
  @$pb.TagNumber(10)
  set behind($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasBehind() => $_has(9);
  @$pb.TagNumber(10)
  void clearBehind() => $_clearField(10);

  /// How pushing to the notebook's mirrors went, in their order.
  @$pb.TagNumber(11)
  $pb.PbList<MirrorStatus> get mirrors => $_getList(10);
}

class MirrorStatus extends $pb.GeneratedMessage {
  factory MirrorStatus({
    $core.String? url,
    $fixnum.Int64? lastPush,
    $core.String? error,
  }) {
    final result = MirrorStatus._();
    if (url != null) result.url = url;
    if (lastPush != null) result.lastPush = lastPush;
    if (error != null) result.error = error;
    return result;
  }

  MirrorStatus._();

  factory MirrorStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MirrorStatus()..mergeFromBuffer(data, registry);
  factory MirrorStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MirrorStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MirrorStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MirrorStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aInt64(2, _omitFieldNames ? '' : 'lastPush')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MirrorStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MirrorStatus copyWith(void Function(MirrorStatus) updates) =>
      super.copyWith((message) => updates(message as MirrorStatus))
          as MirrorStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MirrorStatus() / MirrorStatus.new instead')
  static MirrorStatus create() => MirrorStatus._();
  static $pb.GeneratedMessage $_createMessage() => MirrorStatus._();
  @$core.override
  MirrorStatus createEmptyInstance() => MirrorStatus._();
  @$core.pragma('dart2js:noInline')
  static MirrorStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MirrorStatus>(
          MirrorStatus.$_createMessage);
  static MirrorStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

  /// Unix seconds of the last push that worked; 0 for none yet.
  @$pb.TagNumber(2)
  $fixnum.Int64 get lastPush => $_getI64(1);
  @$pb.TagNumber(2)
  set lastPush($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastPush() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastPush() => $_clearField(2);

  /// Why the last push failed; empty when it worked.
  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);
}

class GetStorageRequest extends $pb.GeneratedMessage {
  factory GetStorageRequest({
    $core.String? notebookId,
  }) {
    final result = GetStorageRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  GetStorageRequest._();

  factory GetStorageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStorageRequest()..mergeFromBuffer(data, registry);
  factory GetStorageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStorageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStorageRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetStorageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStorageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStorageRequest copyWith(void Function(GetStorageRequest) updates) =>
      super.copyWith((message) => updates(message as GetStorageRequest))
          as GetStorageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetStorageRequest() / GetStorageRequest.new instead')
  static GetStorageRequest create() => GetStorageRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetStorageRequest._();
  @$core.override
  GetStorageRequest createEmptyInstance() => GetStorageRequest._();
  @$core.pragma('dart2js:noInline')
  static GetStorageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetStorageRequest>(
          GetStorageRequest.$_createMessage);
  static GetStorageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

class CompactNotebookRequest extends $pb.GeneratedMessage {
  factory CompactNotebookRequest({
    $core.String? notebookId,
  }) {
    final result = CompactNotebookRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    return result;
  }

  CompactNotebookRequest._();

  factory CompactNotebookRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompactNotebookRequest()..mergeFromBuffer(data, registry);
  factory CompactNotebookRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompactNotebookRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompactNotebookRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CompactNotebookRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompactNotebookRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompactNotebookRequest copyWith(
          void Function(CompactNotebookRequest) updates) =>
      super.copyWith((message) => updates(message as CompactNotebookRequest))
          as CompactNotebookRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompactNotebookRequest() / CompactNotebookRequest.new instead')
  static CompactNotebookRequest create() => CompactNotebookRequest._();
  static $pb.GeneratedMessage $_createMessage() => CompactNotebookRequest._();
  @$core.override
  CompactNotebookRequest createEmptyInstance() => CompactNotebookRequest._();
  @$core.pragma('dart2js:noInline')
  static CompactNotebookRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompactNotebookRequest>(
          CompactNotebookRequest.$_createMessage);
  static CompactNotebookRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);
}

/// Sizes in bytes.
class NotebookStorage extends $pb.GeneratedMessage {
  factory NotebookStorage({
    $fixnum.Int64? files,
    $fixnum.Int64? history,
    $fixnum.Int64? loose,
    $core.int? looseObjects,
    $fixnum.Int64? packed,
    $core.int? packs,
    $core.bool? compact,
  }) {
    final result = NotebookStorage._();
    if (files != null) result.files = files;
    if (history != null) result.history = history;
    if (loose != null) result.loose = loose;
    if (looseObjects != null) result.looseObjects = looseObjects;
    if (packed != null) result.packed = packed;
    if (packs != null) result.packs = packs;
    if (compact != null) result.compact = compact;
    return result;
  }

  NotebookStorage._();

  factory NotebookStorage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotebookStorage()..mergeFromBuffer(data, registry);
  factory NotebookStorage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NotebookStorage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NotebookStorage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: NotebookStorage.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'files')
    ..aInt64(2, _omitFieldNames ? '' : 'history')
    ..aInt64(3, _omitFieldNames ? '' : 'loose')
    ..aI(4, _omitFieldNames ? '' : 'looseObjects')
    ..aInt64(5, _omitFieldNames ? '' : 'packed')
    ..aI(6, _omitFieldNames ? '' : 'packs')
    ..aOB(7, _omitFieldNames ? '' : 'compact')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotebookStorage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NotebookStorage copyWith(void Function(NotebookStorage) updates) =>
      super.copyWith((message) => updates(message as NotebookStorage))
          as NotebookStorage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NotebookStorage() / NotebookStorage.new instead')
  static NotebookStorage create() => NotebookStorage._();
  static $pb.GeneratedMessage $_createMessage() => NotebookStorage._();
  @$core.override
  NotebookStorage createEmptyInstance() => NotebookStorage._();
  @$core.pragma('dart2js:noInline')
  static NotebookStorage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NotebookStorage>(
          NotebookStorage.$_createMessage);
  static NotebookStorage? _defaultInstance;

  /// The notes and files.
  @$pb.TagNumber(1)
  $fixnum.Int64 get files => $_getI64(0);
  @$pb.TagNumber(1)
  set files($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFiles() => $_has(0);
  @$pb.TagNumber(1)
  void clearFiles() => $_clearField(1);

  /// The history, the .git folder: objects stored one by one (loose) and in
  /// packs, and the rest.
  @$pb.TagNumber(2)
  $fixnum.Int64 get history => $_getI64(1);
  @$pb.TagNumber(2)
  set history($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHistory() => $_has(1);
  @$pb.TagNumber(2)
  void clearHistory() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get loose => $_getI64(2);
  @$pb.TagNumber(3)
  set loose($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLoose() => $_has(2);
  @$pb.TagNumber(3)
  void clearLoose() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get looseObjects => $_getIZ(3);
  @$pb.TagNumber(4)
  set looseObjects($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLooseObjects() => $_has(3);
  @$pb.TagNumber(4)
  void clearLooseObjects() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get packed => $_getI64(4);
  @$pb.TagNumber(5)
  set packed($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPacked() => $_has(4);
  @$pb.TagNumber(5)
  void clearPacked() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get packs => $_getIZ(5);
  @$pb.TagNumber(6)
  set packs($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPacks() => $_has(5);
  @$pb.TagNumber(6)
  void clearPacks() => $_clearField(6);

  /// Compacting would help: many objects are stored one by one.
  @$pb.TagNumber(7)
  $core.bool get compact => $_getBF(6);
  @$pb.TagNumber(7)
  set compact($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCompact() => $_has(6);
  @$pb.TagNumber(7)
  void clearCompact() => $_clearField(7);
}

class GetSyncPreviewRequest extends $pb.GeneratedMessage {
  factory GetSyncPreviewRequest({
    $core.String? notebookId,
    $core.bool? fetch,
  }) {
    final result = GetSyncPreviewRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (fetch != null) result.fetch = fetch;
    return result;
  }

  GetSyncPreviewRequest._();

  factory GetSyncPreviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSyncPreviewRequest()..mergeFromBuffer(data, registry);
  factory GetSyncPreviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSyncPreviewRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSyncPreviewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetSyncPreviewRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOB(2, _omitFieldNames ? '' : 'fetch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSyncPreviewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSyncPreviewRequest copyWith(
          void Function(GetSyncPreviewRequest) updates) =>
      super.copyWith((message) => updates(message as GetSyncPreviewRequest))
          as GetSyncPreviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSyncPreviewRequest() / GetSyncPreviewRequest.new instead')
  static GetSyncPreviewRequest create() => GetSyncPreviewRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSyncPreviewRequest._();
  @$core.override
  GetSyncPreviewRequest createEmptyInstance() => GetSyncPreviewRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSyncPreviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSyncPreviewRequest>(
          GetSyncPreviewRequest.$_createMessage);
  static GetSyncPreviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Fetch the remote first, to see what it has now.
  @$pb.TagNumber(2)
  $core.bool get fetch => $_getBF(1);
  @$pb.TagNumber(2)
  set fetch($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFetch() => $_has(1);
  @$pb.TagNumber(2)
  void clearFetch() => $_clearField(2);
}

class SyncPreview extends $pb.GeneratedMessage {
  factory SyncPreview({
    $core.Iterable<FileChange>? pending,
    $core.Iterable<Commit>? outgoing,
    $core.Iterable<Commit>? incoming,
    $core.bool? moreOutgoing,
    $core.bool? moreIncoming,
    $core.String? fetchError,
  }) {
    final result = SyncPreview._();
    if (pending != null) result.pending.addAll(pending);
    if (outgoing != null) result.outgoing.addAll(outgoing);
    if (incoming != null) result.incoming.addAll(incoming);
    if (moreOutgoing != null) result.moreOutgoing = moreOutgoing;
    if (moreIncoming != null) result.moreIncoming = moreIncoming;
    if (fetchError != null) result.fetchError = fetchError;
    return result;
  }

  SyncPreview._();

  factory SyncPreview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncPreview()..mergeFromBuffer(data, registry);
  factory SyncPreview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncPreview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncPreview',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SyncPreview.$_createMessage)
    ..pPM<FileChange>(1, _omitFieldNames ? '' : 'pending',
        subBuilder: FileChange.$_createMessage)
    ..pPM<Commit>(2, _omitFieldNames ? '' : 'outgoing',
        subBuilder: Commit.$_createMessage)
    ..pPM<Commit>(3, _omitFieldNames ? '' : 'incoming',
        subBuilder: Commit.$_createMessage)
    ..aOB(4, _omitFieldNames ? '' : 'moreOutgoing')
    ..aOB(5, _omitFieldNames ? '' : 'moreIncoming')
    ..aOS(6, _omitFieldNames ? '' : 'fetchError')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncPreview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncPreview copyWith(void Function(SyncPreview) updates) =>
      super.copyWith((message) => updates(message as SyncPreview))
          as SyncPreview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncPreview() / SyncPreview.new instead')
  static SyncPreview create() => SyncPreview._();
  static $pb.GeneratedMessage $_createMessage() => SyncPreview._();
  @$core.override
  SyncPreview createEmptyInstance() => SyncPreview._();
  @$core.pragma('dart2js:noInline')
  static SyncPreview getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncPreview>(
          SyncPreview.$_createMessage);
  static SyncPreview? _defaultInstance;

  /// Files changed and not committed yet, sorted by path; without line
  /// counts.
  @$pb.TagNumber(1)
  $pb.PbList<FileChange> get pending => $_getList(0);

  /// Commits made here and not on the remote yet, newest first.
  @$pb.TagNumber(2)
  $pb.PbList<Commit> get outgoing => $_getList(1);

  /// Commits of the remote, as last fetched, not here yet, newest first.
  @$pb.TagNumber(3)
  $pb.PbList<Commit> get incoming => $_getList(2);

  /// More commits than listed.
  @$pb.TagNumber(4)
  $core.bool get moreOutgoing => $_getBF(3);
  @$pb.TagNumber(4)
  set moreOutgoing($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMoreOutgoing() => $_has(3);
  @$pb.TagNumber(4)
  void clearMoreOutgoing() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get moreIncoming => $_getBF(4);
  @$pb.TagNumber(5)
  set moreIncoming($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMoreIncoming() => $_has(4);
  @$pb.TagNumber(5)
  void clearMoreIncoming() => $_clearField(5);

  /// Why fetching failed, e.g. when offline; the commits coming in are the
  /// ones of the last fetch then.
  @$pb.TagNumber(6)
  $core.String get fetchError => $_getSZ(5);
  @$pb.TagNumber(6)
  set fetchError($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFetchError() => $_has(5);
  @$pb.TagNumber(6)
  void clearFetchError() => $_clearField(6);
}

class ExportSettingsRequest extends $pb.GeneratedMessage {
  factory ExportSettingsRequest({
    $core.bool? includeSecrets,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? app,
  }) {
    final result = ExportSettingsRequest._();
    if (includeSecrets != null) result.includeSecrets = includeSecrets;
    if (app != null) result.app.addEntries(app);
    return result;
  }

  ExportSettingsRequest._();

  factory ExportSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSettingsRequest()..mergeFromBuffer(data, registry);
  factory ExportSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ExportSettingsRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'includeSecrets')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'app',
        entryClassName: 'ExportSettingsRequest.AppEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('githeft.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSettingsRequest copyWith(
          void Function(ExportSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as ExportSettingsRequest))
          as ExportSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExportSettingsRequest() / ExportSettingsRequest.new instead')
  static ExportSettingsRequest create() => ExportSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExportSettingsRequest._();
  @$core.override
  ExportSettingsRequest createEmptyInstance() => ExportSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static ExportSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExportSettingsRequest>(
          ExportSettingsRequest.$_createMessage);
  static ExportSettingsRequest? _defaultInstance;

  /// Put the SSH private keys and HTTPS passwords into the file. Without
  /// them, SSH keys are exported as public keys only and are matched with
  /// keys already on the importing device.
  @$pb.TagNumber(1)
  $core.bool get includeSecrets => $_getBF(0);
  @$pb.TagNumber(1)
  set includeSecrets($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIncludeSecrets() => $_has(0);
  @$pb.TagNumber(1)
  void clearIncludeSecrets() => $_clearField(1);

  /// The app's own preferences (theme, …), stored in the file as they are.
  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get app => $_getMap(1);
}

class ExportSettingsResponse extends $pb.GeneratedMessage {
  factory ExportSettingsResponse({
    $core.List<$core.int>? data,
    $core.String? fileName,
  }) {
    final result = ExportSettingsResponse._();
    if (data != null) result.data = data;
    if (fileName != null) result.fileName = fileName;
    return result;
  }

  ExportSettingsResponse._();

  factory ExportSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSettingsResponse()..mergeFromBuffer(data, registry);
  factory ExportSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ExportSettingsResponse.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'fileName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSettingsResponse copyWith(
          void Function(ExportSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as ExportSettingsResponse))
          as ExportSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExportSettingsResponse() / ExportSettingsResponse.new instead')
  static ExportSettingsResponse create() => ExportSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ExportSettingsResponse._();
  @$core.override
  ExportSettingsResponse createEmptyInstance() => ExportSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static ExportSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExportSettingsResponse>(
          ExportSettingsResponse.$_createMessage);
  static ExportSettingsResponse? _defaultInstance;

  /// The file, JSON.
  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  /// Suggested name: githeft-settings-20261209.json
  @$pb.TagNumber(2)
  $core.String get fileName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fileName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFileName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFileName() => $_clearField(2);
}

class ImportSettingsRequest extends $pb.GeneratedMessage {
  factory ImportSettingsRequest({
    $core.List<$core.int>? data,
  }) {
    final result = ImportSettingsRequest._();
    if (data != null) result.data = data;
    return result;
  }

  ImportSettingsRequest._();

  factory ImportSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportSettingsRequest()..mergeFromBuffer(data, registry);
  factory ImportSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ImportSettingsRequest.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportSettingsRequest copyWith(
          void Function(ImportSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as ImportSettingsRequest))
          as ImportSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportSettingsRequest() / ImportSettingsRequest.new instead')
  static ImportSettingsRequest create() => ImportSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ImportSettingsRequest._();
  @$core.override
  ImportSettingsRequest createEmptyInstance() => ImportSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportSettingsRequest>(
          ImportSettingsRequest.$_createMessage);
  static ImportSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
}

class ImportedNotebook extends $pb.GeneratedMessage {
  factory ImportedNotebook({
    $core.String? name,
    ImportResult? result,
    $core.String? message,
    $core.String? notebookId,
  }) {
    final result$ = ImportedNotebook._();
    if (name != null) result$.name = name;
    if (result != null) result$.result = result;
    if (message != null) result$.message = message;
    if (notebookId != null) result$.notebookId = notebookId;
    return result$;
  }

  ImportedNotebook._();

  factory ImportedNotebook.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportedNotebook()..mergeFromBuffer(data, registry);
  factory ImportedNotebook.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportedNotebook()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportedNotebook',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ImportedNotebook.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aE<ImportResult>(2, _omitFieldNames ? '' : 'result',
        enumValues: ImportResult.values)
    ..aOS(3, _omitFieldNames ? '' : 'message')
    ..aOS(4, _omitFieldNames ? '' : 'notebookId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportedNotebook clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportedNotebook copyWith(void Function(ImportedNotebook) updates) =>
      super.copyWith((message) => updates(message as ImportedNotebook))
          as ImportedNotebook;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImportedNotebook() / ImportedNotebook.new instead')
  static ImportedNotebook create() => ImportedNotebook._();
  static $pb.GeneratedMessage $_createMessage() => ImportedNotebook._();
  @$core.override
  ImportedNotebook createEmptyInstance() => ImportedNotebook._();
  @$core.pragma('dart2js:noInline')
  static ImportedNotebook getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ImportedNotebook>(
          ImportedNotebook.$_createMessage);
  static ImportedNotebook? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  ImportResult get result => $_getN(1);
  @$pb.TagNumber(2)
  set result(ImportResult value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasResult() => $_has(1);
  @$pb.TagNumber(2)
  void clearResult() => $_clearField(2);

  /// Why it was skipped or failed.
  @$pb.TagNumber(3)
  $core.String get message => $_getSZ(2);
  @$pb.TagNumber(3)
  set message($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMessage() => $_has(2);
  @$pb.TagNumber(3)
  void clearMessage() => $_clearField(3);

  /// Set unless skipped or failed.
  @$pb.TagNumber(4)
  $core.String get notebookId => $_getSZ(3);
  @$pb.TagNumber(4)
  set notebookId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNotebookId() => $_has(3);
  @$pb.TagNumber(4)
  void clearNotebookId() => $_clearField(4);
}

class ImportSettingsResponse extends $pb.GeneratedMessage {
  factory ImportSettingsResponse({
    $core.Iterable<ImportedNotebook>? notebooks,
    $core.int? keysAdded,
    $core.bool? hadSecrets,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? app,
  }) {
    final result = ImportSettingsResponse._();
    if (notebooks != null) result.notebooks.addAll(notebooks);
    if (keysAdded != null) result.keysAdded = keysAdded;
    if (hadSecrets != null) result.hadSecrets = hadSecrets;
    if (app != null) result.app.addEntries(app);
    return result;
  }

  ImportSettingsResponse._();

  factory ImportSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportSettingsResponse()..mergeFromBuffer(data, registry);
  factory ImportSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ImportSettingsResponse.$_createMessage)
    ..pPM<ImportedNotebook>(1, _omitFieldNames ? '' : 'notebooks',
        subBuilder: ImportedNotebook.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'keysAdded')
    ..aOB(3, _omitFieldNames ? '' : 'hadSecrets')
    ..m<$core.String, $core.String>(4, _omitFieldNames ? '' : 'app',
        entryClassName: 'ImportSettingsResponse.AppEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('githeft.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportSettingsResponse copyWith(
          void Function(ImportSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as ImportSettingsResponse))
          as ImportSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportSettingsResponse() / ImportSettingsResponse.new instead')
  static ImportSettingsResponse create() => ImportSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ImportSettingsResponse._();
  @$core.override
  ImportSettingsResponse createEmptyInstance() => ImportSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static ImportSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportSettingsResponse>(
          ImportSettingsResponse.$_createMessage);
  static ImportSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ImportedNotebook> get notebooks => $_getList(0);

  /// SSH keys added to this device; keys already here are not counted.
  @$pb.TagNumber(2)
  $core.int get keysAdded => $_getIZ(1);
  @$pb.TagNumber(2)
  set keysAdded($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKeysAdded() => $_has(1);
  @$pb.TagNumber(2)
  void clearKeysAdded() => $_clearField(2);

  /// The file carried private keys and passwords.
  @$pb.TagNumber(3)
  $core.bool get hadSecrets => $_getBF(2);
  @$pb.TagNumber(3)
  set hadSecrets($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHadSecrets() => $_has(2);
  @$pb.TagNumber(3)
  void clearHadSecrets() => $_clearField(3);

  /// The app's preferences from the file, for the app to apply.
  @$pb.TagNumber(4)
  $pb.PbMap<$core.String, $core.String> get app => $_getMap(3);
}

class Commit extends $pb.GeneratedMessage {
  factory Commit({
    $core.String? hash,
    $core.String? subject,
    $core.String? body,
    Author? author,
    $fixnum.Int64? time,
    $core.Iterable<$core.String>? parents,
    $core.bool? local,
    $core.String? webUrl,
    $core.int? additions,
    $core.int? deletions,
    $core.int? files,
    $core.String? path,
    CommitOrigin? origin,
    Author? committer,
  }) {
    final result = Commit._();
    if (hash != null) result.hash = hash;
    if (subject != null) result.subject = subject;
    if (body != null) result.body = body;
    if (author != null) result.author = author;
    if (time != null) result.time = time;
    if (parents != null) result.parents.addAll(parents);
    if (local != null) result.local = local;
    if (webUrl != null) result.webUrl = webUrl;
    if (additions != null) result.additions = additions;
    if (deletions != null) result.deletions = deletions;
    if (files != null) result.files = files;
    if (path != null) result.path = path;
    if (origin != null) result.origin = origin;
    if (committer != null) result.committer = committer;
    return result;
  }

  Commit._();

  factory Commit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Commit()..mergeFromBuffer(data, registry);
  factory Commit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Commit()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Commit',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Commit.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'hash')
    ..aOS(2, _omitFieldNames ? '' : 'subject')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOM<Author>(4, _omitFieldNames ? '' : 'author',
        subBuilder: Author.$_createMessage)
    ..aInt64(5, _omitFieldNames ? '' : 'time')
    ..pPS(6, _omitFieldNames ? '' : 'parents')
    ..aOB(7, _omitFieldNames ? '' : 'local')
    ..aOS(8, _omitFieldNames ? '' : 'webUrl')
    ..aI(9, _omitFieldNames ? '' : 'additions')
    ..aI(10, _omitFieldNames ? '' : 'deletions')
    ..aI(11, _omitFieldNames ? '' : 'files')
    ..aOS(12, _omitFieldNames ? '' : 'path')
    ..aE<CommitOrigin>(13, _omitFieldNames ? '' : 'origin',
        enumValues: CommitOrigin.values)
    ..aOM<Author>(14, _omitFieldNames ? '' : 'committer',
        subBuilder: Author.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Commit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Commit copyWith(void Function(Commit) updates) =>
      super.copyWith((message) => updates(message as Commit)) as Commit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Commit() / Commit.new instead')
  static Commit create() => Commit._();
  static $pb.GeneratedMessage $_createMessage() => Commit._();
  @$core.override
  Commit createEmptyInstance() => Commit._();
  @$core.pragma('dart2js:noInline')
  static Commit getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Commit>(Commit.$_createMessage);
  static Commit? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get hash => $_getSZ(0);
  @$pb.TagNumber(1)
  set hash($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHash() => $_has(0);
  @$pb.TagNumber(1)
  void clearHash() => $_clearField(1);

  /// First line of the message, and the rest.
  @$pb.TagNumber(2)
  $core.String get subject => $_getSZ(1);
  @$pb.TagNumber(2)
  set subject($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSubject() => $_has(1);
  @$pb.TagNumber(2)
  void clearSubject() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  @$pb.TagNumber(4)
  Author get author => $_getN(3);
  @$pb.TagNumber(4)
  set author(Author value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthor() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthor() => $_clearField(4);
  @$pb.TagNumber(4)
  Author ensureAuthor() => $_ensure(3);

  /// Unix seconds, when the author made it.
  @$pb.TagNumber(5)
  $fixnum.Int64 get time => $_getI64(4);
  @$pb.TagNumber(5)
  set time($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTime() => $_has(4);
  @$pb.TagNumber(5)
  void clearTime() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get parents => $_getList(5);

  /// Made here and not synced yet.
  @$pb.TagNumber(7)
  $core.bool get local => $_getBF(6);
  @$pb.TagNumber(7)
  set local($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLocal() => $_has(6);
  @$pb.TagNumber(7)
  void clearLocal() => $_clearField(7);

  /// The commit on the git host's web site; empty without one, or when it is
  /// not synced yet.
  @$pb.TagNumber(8)
  $core.String get webUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set webUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasWebUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearWebUrl() => $_clearField(8);

  /// Lines added and removed, compared with the first parent, and the files
  /// changed; in the history of one file, that file's. Only in the list of
  /// commits and a commit's details.
  @$pb.TagNumber(9)
  $core.int get additions => $_getIZ(8);
  @$pb.TagNumber(9)
  set additions($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAdditions() => $_has(8);
  @$pb.TagNumber(9)
  void clearAdditions() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get deletions => $_getIZ(9);
  @$pb.TagNumber(10)
  set deletions($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDeletions() => $_has(9);
  @$pb.TagNumber(10)
  void clearDeletions() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get files => $_getIZ(10);
  @$pb.TagNumber(11)
  set files($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasFiles() => $_has(10);
  @$pb.TagNumber(11)
  void clearFiles() => $_clearField(11);

  /// In the history of one file, its path at this commit, which differs
  /// from the one asked for before it was renamed or moved.
  @$pb.TagNumber(12)
  $core.String get path => $_getSZ(11);
  @$pb.TagNumber(12)
  set path($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPath() => $_has(11);
  @$pb.TagNumber(12)
  void clearPath() => $_clearField(12);

  /// Whether Githeft made it, on this device or another, or someone by hand
  /// with another git tool.
  @$pb.TagNumber(13)
  CommitOrigin get origin => $_getN(12);
  @$pb.TagNumber(13)
  set origin(CommitOrigin value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasOrigin() => $_has(12);
  @$pb.TagNumber(13)
  void clearOrigin() => $_clearField(13);

  /// Who made the commit, when not the author; Githeft for its own.
  @$pb.TagNumber(14)
  Author get committer => $_getN(13);
  @$pb.TagNumber(14)
  set committer(Author value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasCommitter() => $_has(13);
  @$pb.TagNumber(14)
  void clearCommitter() => $_clearField(14);
  @$pb.TagNumber(14)
  Author ensureCommitter() => $_ensure(13);
}

class BlameRequest extends $pb.GeneratedMessage {
  factory BlameRequest({
    $core.String? notebookId,
    $core.String? path,
  }) {
    final result = BlameRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    return result;
  }

  BlameRequest._();

  factory BlameRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlameRequest()..mergeFromBuffer(data, registry);
  factory BlameRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlameRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BlameRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: BlameRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlameRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlameRequest copyWith(void Function(BlameRequest) updates) =>
      super.copyWith((message) => updates(message as BlameRequest))
          as BlameRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BlameRequest() / BlameRequest.new instead')
  static BlameRequest create() => BlameRequest._();
  static $pb.GeneratedMessage $_createMessage() => BlameRequest._();
  @$core.override
  BlameRequest createEmptyInstance() => BlameRequest._();
  @$core.pragma('dart2js:noInline')
  static BlameRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BlameRequest>(
          BlameRequest.$_createMessage);
  static BlameRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);
}

class BlameResponse extends $pb.GeneratedMessage {
  factory BlameResponse({
    $core.String? text,
    $core.Iterable<BlameRun>? runs,
    $core.Iterable<Commit>? commits,
    $core.bool? cutOff,
  }) {
    final result = BlameResponse._();
    if (text != null) result.text = text;
    if (runs != null) result.runs.addAll(runs);
    if (commits != null) result.commits.addAll(commits);
    if (cutOff != null) result.cutOff = cutOff;
    return result;
  }

  BlameResponse._();

  factory BlameResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlameResponse()..mergeFromBuffer(data, registry);
  factory BlameResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlameResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BlameResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: BlameResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..pPM<BlameRun>(2, _omitFieldNames ? '' : 'runs',
        subBuilder: BlameRun.$_createMessage)
    ..pPM<Commit>(3, _omitFieldNames ? '' : 'commits',
        subBuilder: Commit.$_createMessage)
    ..aOB(4, _omitFieldNames ? '' : 'cutOff')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlameResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlameResponse copyWith(void Function(BlameResponse) updates) =>
      super.copyWith((message) => updates(message as BlameResponse))
          as BlameResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BlameResponse() / BlameResponse.new instead')
  static BlameResponse create() => BlameResponse._();
  static $pb.GeneratedMessage $_createMessage() => BlameResponse._();
  @$core.override
  BlameResponse createEmptyInstance() => BlameResponse._();
  @$core.pragma('dart2js:noInline')
  static BlameResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BlameResponse>(
          BlameResponse.$_createMessage);
  static BlameResponse? _defaultInstance;

  /// The file as it is now, the lines the runs count.
  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  /// The lines in runs that one commit last changed, in order.
  @$pb.TagNumber(2)
  $pb.PbList<BlameRun> get runs => $_getList(1);

  /// The commits the runs name, newest first.
  @$pb.TagNumber(3)
  $pb.PbList<Commit> get commits => $_getList(2);

  /// The history on this device was cut off (a clone of only the recent
  /// commits): lines of the oldest commits may be older than them.
  @$pb.TagNumber(4)
  $core.bool get cutOff => $_getBF(3);
  @$pb.TagNumber(4)
  set cutOff($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCutOff() => $_has(3);
  @$pb.TagNumber(4)
  void clearCutOff() => $_clearField(4);
}

class BlameRun extends $pb.GeneratedMessage {
  factory BlameRun({
    $core.int? line,
    $core.int? count,
    $core.int? commit,
    $core.String? path,
  }) {
    final result = BlameRun._();
    if (line != null) result.line = line;
    if (count != null) result.count = count;
    if (commit != null) result.commit = commit;
    if (path != null) result.path = path;
    return result;
  }

  BlameRun._();

  factory BlameRun.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlameRun()..mergeFromBuffer(data, registry);
  factory BlameRun.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlameRun()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BlameRun',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: BlameRun.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'line')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aI(3, _omitFieldNames ? '' : 'commit')
    ..aOS(4, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlameRun clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlameRun copyWith(void Function(BlameRun) updates) =>
      super.copyWith((message) => updates(message as BlameRun)) as BlameRun;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BlameRun() / BlameRun.new instead')
  static BlameRun create() => BlameRun._();
  static $pb.GeneratedMessage $_createMessage() => BlameRun._();
  @$core.override
  BlameRun createEmptyInstance() => BlameRun._();
  @$core.pragma('dart2js:noInline')
  static BlameRun getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BlameRun>(BlameRun.$_createMessage);
  static BlameRun? _defaultInstance;

  /// The first line, from 0, and how many lines.
  @$pb.TagNumber(1)
  $core.int get line => $_getIZ(0);
  @$pb.TagNumber(1)
  set line($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLine() => $_has(0);
  @$pb.TagNumber(1)
  void clearLine() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  /// Index into commits; -1 for lines not committed yet.
  @$pb.TagNumber(3)
  $core.int get commit => $_getIZ(2);
  @$pb.TagNumber(3)
  set commit($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCommit() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommit() => $_clearField(3);

  /// The file's path in that commit, where it was another one.
  @$pb.TagNumber(4)
  $core.String get path => $_getSZ(3);
  @$pb.TagNumber(4)
  set path($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearPath() => $_clearField(4);
}

class ListCommitsRequest extends $pb.GeneratedMessage {
  factory ListCommitsRequest({
    $core.String? notebookId,
    $core.String? path,
    $core.int? offset,
    $core.int? limit,
    CommitOrigin? origin,
  }) {
    final result = ListCommitsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (path != null) result.path = path;
    if (offset != null) result.offset = offset;
    if (limit != null) result.limit = limit;
    if (origin != null) result.origin = origin;
    return result;
  }

  ListCommitsRequest._();

  factory ListCommitsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommitsRequest()..mergeFromBuffer(data, registry);
  factory ListCommitsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommitsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCommitsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListCommitsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aI(3, _omitFieldNames ? '' : 'offset')
    ..aI(4, _omitFieldNames ? '' : 'limit')
    ..aE<CommitOrigin>(5, _omitFieldNames ? '' : 'origin',
        enumValues: CommitOrigin.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommitsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommitsRequest copyWith(void Function(ListCommitsRequest) updates) =>
      super.copyWith((message) => updates(message as ListCommitsRequest))
          as ListCommitsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListCommitsRequest() / ListCommitsRequest.new instead')
  static ListCommitsRequest create() => ListCommitsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListCommitsRequest._();
  @$core.override
  ListCommitsRequest createEmptyInstance() => ListCommitsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListCommitsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCommitsRequest>(
          ListCommitsRequest.$_createMessage);
  static ListCommitsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Only the commits that changed this file.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// Skips that many, for the next page.
  @$pb.TagNumber(3)
  $core.int get offset => $_getIZ(2);
  @$pb.TagNumber(3)
  set offset($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOffset() => $_has(2);
  @$pb.TagNumber(3)
  void clearOffset() => $_clearField(3);

  /// At most that many; 0 means 50.
  @$pb.TagNumber(4)
  $core.int get limit => $_getIZ(3);
  @$pb.TagNumber(4)
  set limit($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLimit() => $_has(3);
  @$pb.TagNumber(4)
  void clearLimit() => $_clearField(4);

  /// Only the commits Githeft made, or only those made by hand; unspecified
  /// for all.
  @$pb.TagNumber(5)
  CommitOrigin get origin => $_getN(4);
  @$pb.TagNumber(5)
  set origin(CommitOrigin value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasOrigin() => $_has(4);
  @$pb.TagNumber(5)
  void clearOrigin() => $_clearField(5);
}

class ListCommitsResponse extends $pb.GeneratedMessage {
  factory ListCommitsResponse({
    $core.Iterable<Commit>? commits,
    $core.bool? more,
    $core.bool? shallow,
  }) {
    final result = ListCommitsResponse._();
    if (commits != null) result.commits.addAll(commits);
    if (more != null) result.more = more;
    if (shallow != null) result.shallow = shallow;
    return result;
  }

  ListCommitsResponse._();

  factory ListCommitsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommitsResponse()..mergeFromBuffer(data, registry);
  factory ListCommitsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommitsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCommitsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListCommitsResponse.$_createMessage)
    ..pPM<Commit>(1, _omitFieldNames ? '' : 'commits',
        subBuilder: Commit.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'more')
    ..aOB(3, _omitFieldNames ? '' : 'shallow')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommitsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommitsResponse copyWith(void Function(ListCommitsResponse) updates) =>
      super.copyWith((message) => updates(message as ListCommitsResponse))
          as ListCommitsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListCommitsResponse() / ListCommitsResponse.new instead')
  static ListCommitsResponse create() => ListCommitsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListCommitsResponse._();
  @$core.override
  ListCommitsResponse createEmptyInstance() => ListCommitsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListCommitsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCommitsResponse>(
          ListCommitsResponse.$_createMessage);
  static ListCommitsResponse? _defaultInstance;

  /// Newest first.
  @$pb.TagNumber(1)
  $pb.PbList<Commit> get commits => $_getList(0);

  /// There are older ones.
  @$pb.TagNumber(2)
  $core.bool get more => $_getBF(1);
  @$pb.TagNumber(2)
  set more($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMore() => $_has(1);
  @$pb.TagNumber(2)
  void clearMore() => $_clearField(2);

  /// The history on this device starts later than the remote's: it was
  /// cloned with only the latest commits. FetchHistory brings older ones.
  @$pb.TagNumber(3)
  $core.bool get shallow => $_getBF(2);
  @$pb.TagNumber(3)
  set shallow($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasShallow() => $_has(2);
  @$pb.TagNumber(3)
  void clearShallow() => $_clearField(3);
}

class FetchHistoryRequest extends $pb.GeneratedMessage {
  factory FetchHistoryRequest({
    $core.String? notebookId,
    $core.int? commits,
  }) {
    final result = FetchHistoryRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (commits != null) result.commits = commits;
    return result;
  }

  FetchHistoryRequest._();

  factory FetchHistoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchHistoryRequest()..mergeFromBuffer(data, registry);
  factory FetchHistoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchHistoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchHistoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: FetchHistoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aI(2, _omitFieldNames ? '' : 'commits')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchHistoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchHistoryRequest copyWith(void Function(FetchHistoryRequest) updates) =>
      super.copyWith((message) => updates(message as FetchHistoryRequest))
          as FetchHistoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use FetchHistoryRequest() / FetchHistoryRequest.new instead')
  static FetchHistoryRequest create() => FetchHistoryRequest._();
  static $pb.GeneratedMessage $_createMessage() => FetchHistoryRequest._();
  @$core.override
  FetchHistoryRequest createEmptyInstance() => FetchHistoryRequest._();
  @$core.pragma('dart2js:noInline')
  static FetchHistoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchHistoryRequest>(
          FetchHistoryRequest.$_createMessage);
  static FetchHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// How many older commits to bring; 0 for all of them.
  @$pb.TagNumber(2)
  $core.int get commits => $_getIZ(1);
  @$pb.TagNumber(2)
  set commits($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCommits() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommits() => $_clearField(2);
}

class FetchHistoryResponse extends $pb.GeneratedMessage {
  factory FetchHistoryResponse({
    $core.bool? shallow,
  }) {
    final result = FetchHistoryResponse._();
    if (shallow != null) result.shallow = shallow;
    return result;
  }

  FetchHistoryResponse._();

  factory FetchHistoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchHistoryResponse()..mergeFromBuffer(data, registry);
  factory FetchHistoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FetchHistoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FetchHistoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: FetchHistoryResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'shallow')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchHistoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FetchHistoryResponse copyWith(void Function(FetchHistoryResponse) updates) =>
      super.copyWith((message) => updates(message as FetchHistoryResponse))
          as FetchHistoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FetchHistoryResponse() / FetchHistoryResponse.new instead')
  static FetchHistoryResponse create() => FetchHistoryResponse._();
  static $pb.GeneratedMessage $_createMessage() => FetchHistoryResponse._();
  @$core.override
  FetchHistoryResponse createEmptyInstance() => FetchHistoryResponse._();
  @$core.pragma('dart2js:noInline')
  static FetchHistoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FetchHistoryResponse>(
          FetchHistoryResponse.$_createMessage);
  static FetchHistoryResponse? _defaultInstance;

  /// Still not all of the history is on this device.
  @$pb.TagNumber(1)
  $core.bool get shallow => $_getBF(0);
  @$pb.TagNumber(1)
  set shallow($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasShallow() => $_has(0);
  @$pb.TagNumber(1)
  void clearShallow() => $_clearField(1);
}

/// A file a commit changed, compared with its first parent.
class FileChange extends $pb.GeneratedMessage {
  factory FileChange({
    $core.String? path,
    $core.String? oldPath,
    ChangeType? type,
    $core.int? additions,
    $core.int? deletions,
    $core.bool? binary,
    $core.String? webUrl,
  }) {
    final result = FileChange._();
    if (path != null) result.path = path;
    if (oldPath != null) result.oldPath = oldPath;
    if (type != null) result.type = type;
    if (additions != null) result.additions = additions;
    if (deletions != null) result.deletions = deletions;
    if (binary != null) result.binary = binary;
    if (webUrl != null) result.webUrl = webUrl;
    return result;
  }

  FileChange._();

  factory FileChange.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FileChange()..mergeFromBuffer(data, registry);
  factory FileChange.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FileChange()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FileChange',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: FileChange.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'oldPath')
    ..aE<ChangeType>(3, _omitFieldNames ? '' : 'type',
        enumValues: ChangeType.values)
    ..aI(4, _omitFieldNames ? '' : 'additions')
    ..aI(5, _omitFieldNames ? '' : 'deletions')
    ..aOB(6, _omitFieldNames ? '' : 'binary')
    ..aOS(7, _omitFieldNames ? '' : 'webUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileChange clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FileChange copyWith(void Function(FileChange) updates) =>
      super.copyWith((message) => updates(message as FileChange)) as FileChange;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FileChange() / FileChange.new instead')
  static FileChange create() => FileChange._();
  static $pb.GeneratedMessage $_createMessage() => FileChange._();
  @$core.override
  FileChange createEmptyInstance() => FileChange._();
  @$core.pragma('dart2js:noInline')
  static FileChange getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FileChange>(FileChange.$_createMessage);
  static FileChange? _defaultInstance;

  /// The path after the commit; for a deleted file the path it had.
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// The path before a rename.
  @$pb.TagNumber(2)
  $core.String get oldPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set oldPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOldPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearOldPath() => $_clearField(2);

  @$pb.TagNumber(3)
  ChangeType get type => $_getN(2);
  @$pb.TagNumber(3)
  set type(ChangeType value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get additions => $_getIZ(3);
  @$pb.TagNumber(4)
  set additions($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAdditions() => $_has(3);
  @$pb.TagNumber(4)
  void clearAdditions() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get deletions => $_getIZ(4);
  @$pb.TagNumber(5)
  set deletions($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDeletions() => $_has(4);
  @$pb.TagNumber(5)
  void clearDeletions() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get binary => $_getBF(5);
  @$pb.TagNumber(6)
  set binary($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBinary() => $_has(5);
  @$pb.TagNumber(6)
  void clearBinary() => $_clearField(6);

  /// The file at that commit on the git host; empty for deleted files and
  /// without a host.
  @$pb.TagNumber(7)
  $core.String get webUrl => $_getSZ(6);
  @$pb.TagNumber(7)
  set webUrl($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasWebUrl() => $_has(6);
  @$pb.TagNumber(7)
  void clearWebUrl() => $_clearField(7);
}

class GetCommitRequest extends $pb.GeneratedMessage {
  factory GetCommitRequest({
    $core.String? notebookId,
    $core.String? hash,
  }) {
    final result = GetCommitRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (hash != null) result.hash = hash;
    return result;
  }

  GetCommitRequest._();

  factory GetCommitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCommitRequest()..mergeFromBuffer(data, registry);
  factory GetCommitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCommitRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetCommitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetCommitRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'hash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCommitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCommitRequest copyWith(void Function(GetCommitRequest) updates) =>
      super.copyWith((message) => updates(message as GetCommitRequest))
          as GetCommitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetCommitRequest() / GetCommitRequest.new instead')
  static GetCommitRequest create() => GetCommitRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetCommitRequest._();
  @$core.override
  GetCommitRequest createEmptyInstance() => GetCommitRequest._();
  @$core.pragma('dart2js:noInline')
  static GetCommitRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetCommitRequest>(
          GetCommitRequest.$_createMessage);
  static GetCommitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get hash => $_getSZ(1);
  @$pb.TagNumber(2)
  set hash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearHash() => $_clearField(2);
}

class GetCommitResponse extends $pb.GeneratedMessage {
  factory GetCommitResponse({
    Commit? commit,
    $core.Iterable<FileChange>? files,
  }) {
    final result = GetCommitResponse._();
    if (commit != null) result.commit = commit;
    if (files != null) result.files.addAll(files);
    return result;
  }

  GetCommitResponse._();

  factory GetCommitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCommitResponse()..mergeFromBuffer(data, registry);
  factory GetCommitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCommitResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetCommitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetCommitResponse.$_createMessage)
    ..aOM<Commit>(1, _omitFieldNames ? '' : 'commit',
        subBuilder: Commit.$_createMessage)
    ..pPM<FileChange>(2, _omitFieldNames ? '' : 'files',
        subBuilder: FileChange.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCommitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCommitResponse copyWith(void Function(GetCommitResponse) updates) =>
      super.copyWith((message) => updates(message as GetCommitResponse))
          as GetCommitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetCommitResponse() / GetCommitResponse.new instead')
  static GetCommitResponse create() => GetCommitResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetCommitResponse._();
  @$core.override
  GetCommitResponse createEmptyInstance() => GetCommitResponse._();
  @$core.pragma('dart2js:noInline')
  static GetCommitResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetCommitResponse>(
          GetCommitResponse.$_createMessage);
  static GetCommitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Commit get commit => $_getN(0);
  @$pb.TagNumber(1)
  set commit(Commit value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCommit() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommit() => $_clearField(1);
  @$pb.TagNumber(1)
  Commit ensureCommit() => $_ensure(0);

  /// Sorted by path.
  @$pb.TagNumber(2)
  $pb.PbList<FileChange> get files => $_getList(1);
}

class GetFileDiffRequest extends $pb.GeneratedMessage {
  factory GetFileDiffRequest({
    $core.String? notebookId,
    $core.String? hash,
    $core.String? path,
    $core.bool? wholeFile,
    $core.String? from,
    $core.String? oldPath,
  }) {
    final result = GetFileDiffRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (hash != null) result.hash = hash;
    if (path != null) result.path = path;
    if (wholeFile != null) result.wholeFile = wholeFile;
    if (from != null) result.from = from;
    if (oldPath != null) result.oldPath = oldPath;
    return result;
  }

  GetFileDiffRequest._();

  factory GetFileDiffRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileDiffRequest()..mergeFromBuffer(data, registry);
  factory GetFileDiffRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileDiffRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFileDiffRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetFileDiffRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'hash')
    ..aOS(3, _omitFieldNames ? '' : 'path')
    ..aOB(4, _omitFieldNames ? '' : 'wholeFile')
    ..aOS(5, _omitFieldNames ? '' : 'from')
    ..aOS(6, _omitFieldNames ? '' : 'oldPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileDiffRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileDiffRequest copyWith(void Function(GetFileDiffRequest) updates) =>
      super.copyWith((message) => updates(message as GetFileDiffRequest))
          as GetFileDiffRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetFileDiffRequest() / GetFileDiffRequest.new instead')
  static GetFileDiffRequest create() => GetFileDiffRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetFileDiffRequest._();
  @$core.override
  GetFileDiffRequest createEmptyInstance() => GetFileDiffRequest._();
  @$core.pragma('dart2js:noInline')
  static GetFileDiffRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFileDiffRequest>(
          GetFileDiffRequest.$_createMessage);
  static GetFileDiffRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get hash => $_getSZ(1);
  @$pb.TagNumber(2)
  set hash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearHash() => $_clearField(2);

  /// The path after the commit, as in FileChange.
  @$pb.TagNumber(3)
  $core.String get path => $_getSZ(2);
  @$pb.TagNumber(3)
  set path($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearPath() => $_clearField(3);

  /// All lines instead of the changes with three lines around them.
  @$pb.TagNumber(4)
  $core.bool get wholeFile => $_getBF(3);
  @$pb.TagNumber(4)
  set wholeFile($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasWholeFile() => $_has(3);
  @$pb.TagNumber(4)
  void clearWholeFile() => $_clearField(4);

  /// Compares with this version instead of the commit's first parent, as
  /// in CompareVersions; hash may be empty then for the latest version.
  @$pb.TagNumber(5)
  $core.String get from => $_getSZ(4);
  @$pb.TagNumber(5)
  set from($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFrom() => $_has(4);
  @$pb.TagNumber(5)
  void clearFrom() => $_clearField(5);

  /// With from, the file's path in that version when it was renamed or
  /// moved since, as in FileChange.
  @$pb.TagNumber(6)
  $core.String get oldPath => $_getSZ(5);
  @$pb.TagNumber(6)
  set oldPath($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOldPath() => $_has(5);
  @$pb.TagNumber(6)
  void clearOldPath() => $_clearField(6);
}

class DiffLine extends $pb.GeneratedMessage {
  factory DiffLine({
    DiffLineKind? kind,
    $core.int? oldLine,
    $core.int? newLine,
    $core.String? text,
    $core.int? skipped,
  }) {
    final result = DiffLine._();
    if (kind != null) result.kind = kind;
    if (oldLine != null) result.oldLine = oldLine;
    if (newLine != null) result.newLine = newLine;
    if (text != null) result.text = text;
    if (skipped != null) result.skipped = skipped;
    return result;
  }

  DiffLine._();

  factory DiffLine.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiffLine()..mergeFromBuffer(data, registry);
  factory DiffLine.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiffLine()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DiffLine',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DiffLine.$_createMessage)
    ..aE<DiffLineKind>(1, _omitFieldNames ? '' : 'kind',
        enumValues: DiffLineKind.values)
    ..aI(2, _omitFieldNames ? '' : 'oldLine')
    ..aI(3, _omitFieldNames ? '' : 'newLine')
    ..aOS(4, _omitFieldNames ? '' : 'text')
    ..aI(5, _omitFieldNames ? '' : 'skipped')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiffLine clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiffLine copyWith(void Function(DiffLine) updates) =>
      super.copyWith((message) => updates(message as DiffLine)) as DiffLine;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DiffLine() / DiffLine.new instead')
  static DiffLine create() => DiffLine._();
  static $pb.GeneratedMessage $_createMessage() => DiffLine._();
  @$core.override
  DiffLine createEmptyInstance() => DiffLine._();
  @$core.pragma('dart2js:noInline')
  static DiffLine getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DiffLine>(DiffLine.$_createMessage);
  static DiffLine? _defaultInstance;

  @$pb.TagNumber(1)
  DiffLineKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(DiffLineKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  /// Line numbers from 1 before and after the commit; 0 for the side the
  /// line is not on.
  @$pb.TagNumber(2)
  $core.int get oldLine => $_getIZ(1);
  @$pb.TagNumber(2)
  set oldLine($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOldLine() => $_has(1);
  @$pb.TagNumber(2)
  void clearOldLine() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get newLine => $_getIZ(2);
  @$pb.TagNumber(3)
  set newLine($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewLine() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewLine() => $_clearField(3);

  /// Without the line break.
  @$pb.TagNumber(4)
  $core.String get text => $_getSZ(3);
  @$pb.TagNumber(4)
  set text($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasText() => $_has(3);
  @$pb.TagNumber(4)
  void clearText() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get skipped => $_getIZ(4);
  @$pb.TagNumber(5)
  set skipped($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSkipped() => $_has(4);
  @$pb.TagNumber(5)
  void clearSkipped() => $_clearField(5);
}

class GetFileDiffResponse extends $pb.GeneratedMessage {
  factory GetFileDiffResponse({
    FileChange? change,
    $core.Iterable<DiffLine>? lines,
  }) {
    final result = GetFileDiffResponse._();
    if (change != null) result.change = change;
    if (lines != null) result.lines.addAll(lines);
    return result;
  }

  GetFileDiffResponse._();

  factory GetFileDiffResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileDiffResponse()..mergeFromBuffer(data, registry);
  factory GetFileDiffResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetFileDiffResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFileDiffResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: GetFileDiffResponse.$_createMessage)
    ..aOM<FileChange>(1, _omitFieldNames ? '' : 'change',
        subBuilder: FileChange.$_createMessage)
    ..pPM<DiffLine>(2, _omitFieldNames ? '' : 'lines',
        subBuilder: DiffLine.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileDiffResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFileDiffResponse copyWith(void Function(GetFileDiffResponse) updates) =>
      super.copyWith((message) => updates(message as GetFileDiffResponse))
          as GetFileDiffResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetFileDiffResponse() / GetFileDiffResponse.new instead')
  static GetFileDiffResponse create() => GetFileDiffResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetFileDiffResponse._();
  @$core.override
  GetFileDiffResponse createEmptyInstance() => GetFileDiffResponse._();
  @$core.pragma('dart2js:noInline')
  static GetFileDiffResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFileDiffResponse>(
          GetFileDiffResponse.$_createMessage);
  static GetFileDiffResponse? _defaultInstance;

  @$pb.TagNumber(1)
  FileChange get change => $_getN(0);
  @$pb.TagNumber(1)
  set change(FileChange value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasChange() => $_has(0);
  @$pb.TagNumber(1)
  void clearChange() => $_clearField(1);
  @$pb.TagNumber(1)
  FileChange ensureChange() => $_ensure(0);

  /// Empty for binary files and when nothing changed in the text.
  @$pb.TagNumber(2)
  $pb.PbList<DiffLine> get lines => $_getList(1);
}

class CheckoutRequest extends $pb.GeneratedMessage {
  factory CheckoutRequest({
    $core.String? notebookId,
    $core.String? hash,
  }) {
    final result = CheckoutRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (hash != null) result.hash = hash;
    return result;
  }

  CheckoutRequest._();

  factory CheckoutRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckoutRequest()..mergeFromBuffer(data, registry);
  factory CheckoutRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckoutRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckoutRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CheckoutRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'hash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckoutRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckoutRequest copyWith(void Function(CheckoutRequest) updates) =>
      super.copyWith((message) => updates(message as CheckoutRequest))
          as CheckoutRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckoutRequest() / CheckoutRequest.new instead')
  static CheckoutRequest create() => CheckoutRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckoutRequest._();
  @$core.override
  CheckoutRequest createEmptyInstance() => CheckoutRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckoutRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CheckoutRequest>(
          CheckoutRequest.$_createMessage);
  static CheckoutRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// The commit to show; empty to go back to the latest version.
  @$pb.TagNumber(2)
  $core.String get hash => $_getSZ(1);
  @$pb.TagNumber(2)
  set hash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearHash() => $_clearField(2);
}

class CheckoutResponse extends $pb.GeneratedMessage {
  factory CheckoutResponse({
    SyncStatus? status,
  }) {
    final result = CheckoutResponse._();
    if (status != null) result.status = status;
    return result;
  }

  CheckoutResponse._();

  factory CheckoutResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckoutResponse()..mergeFromBuffer(data, registry);
  factory CheckoutResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckoutResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckoutResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CheckoutResponse.$_createMessage)
    ..aOM<SyncStatus>(1, _omitFieldNames ? '' : 'status',
        subBuilder: SyncStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckoutResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckoutResponse copyWith(void Function(CheckoutResponse) updates) =>
      super.copyWith((message) => updates(message as CheckoutResponse))
          as CheckoutResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckoutResponse() / CheckoutResponse.new instead')
  static CheckoutResponse create() => CheckoutResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckoutResponse._();
  @$core.override
  CheckoutResponse createEmptyInstance() => CheckoutResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckoutResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CheckoutResponse>(
          CheckoutResponse.$_createMessage);
  static CheckoutResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SyncStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(SyncStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  SyncStatus ensureStatus() => $_ensure(0);
}

class RestoreRequest extends $pb.GeneratedMessage {
  factory RestoreRequest({
    $core.String? notebookId,
    $core.String? hash,
    $core.Iterable<$core.String>? paths,
    $core.String? toPath,
  }) {
    final result = RestoreRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (hash != null) result.hash = hash;
    if (paths != null) result.paths.addAll(paths);
    if (toPath != null) result.toPath = toPath;
    return result;
  }

  RestoreRequest._();

  factory RestoreRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreRequest()..mergeFromBuffer(data, registry);
  factory RestoreRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RestoreRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'hash')
    ..pPS(3, _omitFieldNames ? '' : 'paths')
    ..aOS(4, _omitFieldNames ? '' : 'toPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreRequest copyWith(void Function(RestoreRequest) updates) =>
      super.copyWith((message) => updates(message as RestoreRequest))
          as RestoreRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RestoreRequest() / RestoreRequest.new instead')
  static RestoreRequest create() => RestoreRequest._();
  static $pb.GeneratedMessage $_createMessage() => RestoreRequest._();
  @$core.override
  RestoreRequest createEmptyInstance() => RestoreRequest._();
  @$core.pragma('dart2js:noInline')
  static RestoreRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RestoreRequest>(
          RestoreRequest.$_createMessage);
  static RestoreRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get hash => $_getSZ(1);
  @$pb.TagNumber(2)
  set hash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearHash() => $_clearField(2);

  /// The files to bring back; empty for the whole notebook. A file that did
  /// not exist at the commit is deleted.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get paths => $_getList(2);

  /// With one path, bring it back under this one instead, like a note
  /// under its name now after a rename.
  @$pb.TagNumber(4)
  $core.String get toPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set toPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasToPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearToPath() => $_clearField(4);
}

class RestoreResponse extends $pb.GeneratedMessage {
  factory RestoreResponse({
    $core.Iterable<$core.String>? paths,
  }) {
    final result = RestoreResponse._();
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  RestoreResponse._();

  factory RestoreResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreResponse()..mergeFromBuffer(data, registry);
  factory RestoreResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RestoreResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreResponse copyWith(void Function(RestoreResponse) updates) =>
      super.copyWith((message) => updates(message as RestoreResponse))
          as RestoreResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RestoreResponse() / RestoreResponse.new instead')
  static RestoreResponse create() => RestoreResponse._();
  static $pb.GeneratedMessage $_createMessage() => RestoreResponse._();
  @$core.override
  RestoreResponse createEmptyInstance() => RestoreResponse._();
  @$core.pragma('dart2js:noInline')
  static RestoreResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RestoreResponse>(
          RestoreResponse.$_createMessage);
  static RestoreResponse? _defaultInstance;

  /// The files that changed; empty when they already were like that.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);
}

class CompareVersionsRequest extends $pb.GeneratedMessage {
  factory CompareVersionsRequest({
    $core.String? notebookId,
    $core.String? from,
    $core.String? to,
  }) {
    final result = CompareVersionsRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    return result;
  }

  CompareVersionsRequest._();

  factory CompareVersionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareVersionsRequest()..mergeFromBuffer(data, registry);
  factory CompareVersionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareVersionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompareVersionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CompareVersionsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'from')
    ..aOS(3, _omitFieldNames ? '' : 'to')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareVersionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareVersionsRequest copyWith(
          void Function(CompareVersionsRequest) updates) =>
      super.copyWith((message) => updates(message as CompareVersionsRequest))
          as CompareVersionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompareVersionsRequest() / CompareVersionsRequest.new instead')
  static CompareVersionsRequest create() => CompareVersionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CompareVersionsRequest._();
  @$core.override
  CompareVersionsRequest createEmptyInstance() => CompareVersionsRequest._();
  @$core.pragma('dart2js:noInline')
  static CompareVersionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompareVersionsRequest>(
          CompareVersionsRequest.$_createMessage);
  static CompareVersionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Each a commit's hash (also shortened), a branch here or on the remote,
  /// or empty for the latest version of the branch.
  @$pb.TagNumber(2)
  $core.String get from => $_getSZ(1);
  @$pb.TagNumber(2)
  set from($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFrom() => $_has(1);
  @$pb.TagNumber(2)
  void clearFrom() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get to => $_getSZ(2);
  @$pb.TagNumber(3)
  set to($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTo() => $_has(2);
  @$pb.TagNumber(3)
  void clearTo() => $_clearField(3);
}

class CompareVersionsResponse extends $pb.GeneratedMessage {
  factory CompareVersionsResponse({
    Commit? from,
    Commit? to,
    $core.Iterable<FileChange>? files,
    $core.Iterable<Commit>? onlyFrom,
    $core.bool? moreOnlyFrom,
    $core.Iterable<Commit>? onlyTo,
    $core.bool? moreOnlyTo,
  }) {
    final result = CompareVersionsResponse._();
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    if (files != null) result.files.addAll(files);
    if (onlyFrom != null) result.onlyFrom.addAll(onlyFrom);
    if (moreOnlyFrom != null) result.moreOnlyFrom = moreOnlyFrom;
    if (onlyTo != null) result.onlyTo.addAll(onlyTo);
    if (moreOnlyTo != null) result.moreOnlyTo = moreOnlyTo;
    return result;
  }

  CompareVersionsResponse._();

  factory CompareVersionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareVersionsResponse()..mergeFromBuffer(data, registry);
  factory CompareVersionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompareVersionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompareVersionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: CompareVersionsResponse.$_createMessage)
    ..aOM<Commit>(1, _omitFieldNames ? '' : 'from',
        subBuilder: Commit.$_createMessage)
    ..aOM<Commit>(2, _omitFieldNames ? '' : 'to',
        subBuilder: Commit.$_createMessage)
    ..pPM<FileChange>(3, _omitFieldNames ? '' : 'files',
        subBuilder: FileChange.$_createMessage)
    ..pPM<Commit>(4, _omitFieldNames ? '' : 'onlyFrom',
        subBuilder: Commit.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'moreOnlyFrom')
    ..pPM<Commit>(6, _omitFieldNames ? '' : 'onlyTo',
        subBuilder: Commit.$_createMessage)
    ..aOB(7, _omitFieldNames ? '' : 'moreOnlyTo')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareVersionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompareVersionsResponse copyWith(
          void Function(CompareVersionsResponse) updates) =>
      super.copyWith((message) => updates(message as CompareVersionsResponse))
          as CompareVersionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompareVersionsResponse() / CompareVersionsResponse.new instead')
  static CompareVersionsResponse create() => CompareVersionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => CompareVersionsResponse._();
  @$core.override
  CompareVersionsResponse createEmptyInstance() => CompareVersionsResponse._();
  @$core.pragma('dart2js:noInline')
  static CompareVersionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompareVersionsResponse>(
          CompareVersionsResponse.$_createMessage);
  static CompareVersionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Commit get from => $_getN(0);
  @$pb.TagNumber(1)
  set from(Commit value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasFrom() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrom() => $_clearField(1);
  @$pb.TagNumber(1)
  Commit ensureFrom() => $_ensure(0);

  @$pb.TagNumber(2)
  Commit get to => $_getN(1);
  @$pb.TagNumber(2)
  set to(Commit value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);
  @$pb.TagNumber(2)
  Commit ensureTo() => $_ensure(1);

  /// What changed from one to the other, sorted by path, with renames.
  @$pb.TagNumber(3)
  $pb.PbList<FileChange> get files => $_getList(2);

  /// The commits only from has and only to has, newest first, at most 50
  /// each; more when there are others.
  @$pb.TagNumber(4)
  $pb.PbList<Commit> get onlyFrom => $_getList(3);

  @$pb.TagNumber(5)
  $core.bool get moreOnlyFrom => $_getBF(4);
  @$pb.TagNumber(5)
  set moreOnlyFrom($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMoreOnlyFrom() => $_has(4);
  @$pb.TagNumber(5)
  void clearMoreOnlyFrom() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<Commit> get onlyTo => $_getList(5);

  @$pb.TagNumber(7)
  $core.bool get moreOnlyTo => $_getBF(6);
  @$pb.TagNumber(7)
  set moreOnlyTo($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMoreOnlyTo() => $_has(6);
  @$pb.TagNumber(7)
  void clearMoreOnlyTo() => $_clearField(7);
}

class SearchHistoryRequest extends $pb.GeneratedMessage {
  factory SearchHistoryRequest({
    $core.String? notebookId,
    $core.String? query,
    $core.String? path,
    $core.int? offset,
  }) {
    final result = SearchHistoryRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (query != null) result.query = query;
    if (path != null) result.path = path;
    if (offset != null) result.offset = offset;
    return result;
  }

  SearchHistoryRequest._();

  factory SearchHistoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchHistoryRequest()..mergeFromBuffer(data, registry);
  factory SearchHistoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchHistoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchHistoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SearchHistoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..aOS(3, _omitFieldNames ? '' : 'path')
    ..aI(4, _omitFieldNames ? '' : 'offset')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchHistoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchHistoryRequest copyWith(void Function(SearchHistoryRequest) updates) =>
      super.copyWith((message) => updates(message as SearchHistoryRequest))
          as SearchHistoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchHistoryRequest() / SearchHistoryRequest.new instead')
  static SearchHistoryRequest create() => SearchHistoryRequest._();
  static $pb.GeneratedMessage $_createMessage() => SearchHistoryRequest._();
  @$core.override
  SearchHistoryRequest createEmptyInstance() => SearchHistoryRequest._();
  @$core.pragma('dart2js:noInline')
  static SearchHistoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchHistoryRequest>(
          SearchHistoryRequest.$_createMessage);
  static SearchHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Found ignoring case.
  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  /// Only in this file, following it through renames; empty for all files.
  @$pb.TagNumber(3)
  $core.String get path => $_getSZ(2);
  @$pb.TagNumber(3)
  set path($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearPath() => $_clearField(3);

  /// Where to go on, the next_offset of the batch before; 0 to start.
  @$pb.TagNumber(4)
  $core.int get offset => $_getIZ(3);
  @$pb.TagNumber(4)
  set offset($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOffset() => $_has(3);
  @$pb.TagNumber(4)
  void clearOffset() => $_clearField(4);
}

class SearchHistoryResponse extends $pb.GeneratedMessage {
  factory SearchHistoryResponse({
    $core.Iterable<HistoryMatch>? matches,
    $core.int? nextOffset,
    $core.bool? more,
  }) {
    final result = SearchHistoryResponse._();
    if (matches != null) result.matches.addAll(matches);
    if (nextOffset != null) result.nextOffset = nextOffset;
    if (more != null) result.more = more;
    return result;
  }

  SearchHistoryResponse._();

  factory SearchHistoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchHistoryResponse()..mergeFromBuffer(data, registry);
  factory SearchHistoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchHistoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchHistoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SearchHistoryResponse.$_createMessage)
    ..pPM<HistoryMatch>(1, _omitFieldNames ? '' : 'matches',
        subBuilder: HistoryMatch.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'nextOffset')
    ..aOB(3, _omitFieldNames ? '' : 'more')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchHistoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchHistoryResponse copyWith(
          void Function(SearchHistoryResponse) updates) =>
      super.copyWith((message) => updates(message as SearchHistoryResponse))
          as SearchHistoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchHistoryResponse() / SearchHistoryResponse.new instead')
  static SearchHistoryResponse create() => SearchHistoryResponse._();
  static $pb.GeneratedMessage $_createMessage() => SearchHistoryResponse._();
  @$core.override
  SearchHistoryResponse createEmptyInstance() => SearchHistoryResponse._();
  @$core.pragma('dart2js:noInline')
  static SearchHistoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchHistoryResponse>(
          SearchHistoryResponse.$_createMessage);
  static SearchHistoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<HistoryMatch> get matches => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get nextOffset => $_getIZ(1);
  @$pb.TagNumber(2)
  set nextOffset($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextOffset() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextOffset() => $_clearField(2);

  /// There are older commits to look through.
  @$pb.TagNumber(3)
  $core.bool get more => $_getBF(2);
  @$pb.TagNumber(3)
  set more($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMore() => $_has(2);
  @$pb.TagNumber(3)
  void clearMore() => $_clearField(3);
}

class HistoryMatch extends $pb.GeneratedMessage {
  factory HistoryMatch({
    Commit? commit,
    $core.String? path,
    $core.int? before,
    $core.int? after,
    $core.String? line,
  }) {
    final result = HistoryMatch._();
    if (commit != null) result.commit = commit;
    if (path != null) result.path = path;
    if (before != null) result.before = before;
    if (after != null) result.after = after;
    if (line != null) result.line = line;
    return result;
  }

  HistoryMatch._();

  factory HistoryMatch.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HistoryMatch()..mergeFromBuffer(data, registry);
  factory HistoryMatch.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HistoryMatch()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HistoryMatch',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: HistoryMatch.$_createMessage)
    ..aOM<Commit>(1, _omitFieldNames ? '' : 'commit',
        subBuilder: Commit.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aI(3, _omitFieldNames ? '' : 'before')
    ..aI(4, _omitFieldNames ? '' : 'after')
    ..aOS(5, _omitFieldNames ? '' : 'line')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HistoryMatch clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HistoryMatch copyWith(void Function(HistoryMatch) updates) =>
      super.copyWith((message) => updates(message as HistoryMatch))
          as HistoryMatch;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HistoryMatch() / HistoryMatch.new instead')
  static HistoryMatch create() => HistoryMatch._();
  static $pb.GeneratedMessage $_createMessage() => HistoryMatch._();
  @$core.override
  HistoryMatch createEmptyInstance() => HistoryMatch._();
  @$core.pragma('dart2js:noInline')
  static HistoryMatch getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HistoryMatch>(
          HistoryMatch.$_createMessage);
  static HistoryMatch? _defaultInstance;

  @$pb.TagNumber(1)
  Commit get commit => $_getN(0);
  @$pb.TagNumber(1)
  set commit(Commit value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCommit() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommit() => $_clearField(1);
  @$pb.TagNumber(1)
  Commit ensureCommit() => $_ensure(0);

  /// The file in the commit; for a deleted file the path it had.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// How often the text is in the file before and after the commit.
  @$pb.TagNumber(3)
  $core.int get before => $_getIZ(2);
  @$pb.TagNumber(3)
  set before($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBefore() => $_has(2);
  @$pb.TagNumber(3)
  void clearBefore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get after => $_getIZ(3);
  @$pb.TagNumber(4)
  set after($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAfter() => $_has(3);
  @$pb.TagNumber(4)
  void clearAfter() => $_clearField(4);

  /// A line with the text, from after the commit when it came in, else
  /// from before.
  @$pb.TagNumber(5)
  $core.String get line => $_getSZ(4);
  @$pb.TagNumber(5)
  set line($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLine() => $_has(4);
  @$pb.TagNumber(5)
  void clearLine() => $_clearField(5);
}

class RevertCommitRequest extends $pb.GeneratedMessage {
  factory RevertCommitRequest({
    $core.String? notebookId,
    $core.String? hash,
  }) {
    final result = RevertCommitRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (hash != null) result.hash = hash;
    return result;
  }

  RevertCommitRequest._();

  factory RevertCommitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevertCommitRequest()..mergeFromBuffer(data, registry);
  factory RevertCommitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevertCommitRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevertCommitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RevertCommitRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'hash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevertCommitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevertCommitRequest copyWith(void Function(RevertCommitRequest) updates) =>
      super.copyWith((message) => updates(message as RevertCommitRequest))
          as RevertCommitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RevertCommitRequest() / RevertCommitRequest.new instead')
  static RevertCommitRequest create() => RevertCommitRequest._();
  static $pb.GeneratedMessage $_createMessage() => RevertCommitRequest._();
  @$core.override
  RevertCommitRequest createEmptyInstance() => RevertCommitRequest._();
  @$core.pragma('dart2js:noInline')
  static RevertCommitRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevertCommitRequest>(
          RevertCommitRequest.$_createMessage);
  static RevertCommitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get hash => $_getSZ(1);
  @$pb.TagNumber(2)
  set hash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearHash() => $_clearField(2);
}

class RevertCommitResponse extends $pb.GeneratedMessage {
  factory RevertCommitResponse({
    $core.Iterable<$core.String>? paths,
  }) {
    final result = RevertCommitResponse._();
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  RevertCommitResponse._();

  factory RevertCommitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevertCommitResponse()..mergeFromBuffer(data, registry);
  factory RevertCommitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevertCommitResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevertCommitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RevertCommitResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevertCommitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevertCommitResponse copyWith(void Function(RevertCommitResponse) updates) =>
      super.copyWith((message) => updates(message as RevertCommitResponse))
          as RevertCommitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevertCommitResponse() / RevertCommitResponse.new instead')
  static RevertCommitResponse create() => RevertCommitResponse._();
  static $pb.GeneratedMessage $_createMessage() => RevertCommitResponse._();
  @$core.override
  RevertCommitResponse createEmptyInstance() => RevertCommitResponse._();
  @$core.pragma('dart2js:noInline')
  static RevertCommitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevertCommitResponse>(
          RevertCommitResponse.$_createMessage);
  static RevertCommitResponse? _defaultInstance;

  /// The files that changed; empty when it was taken back already.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);
}

class ListBranchesRequest extends $pb.GeneratedMessage {
  factory ListBranchesRequest({
    $core.String? notebookId,
    $core.bool? fetch,
  }) {
    final result = ListBranchesRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (fetch != null) result.fetch = fetch;
    return result;
  }

  ListBranchesRequest._();

  factory ListBranchesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBranchesRequest()..mergeFromBuffer(data, registry);
  factory ListBranchesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBranchesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBranchesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListBranchesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOB(2, _omitFieldNames ? '' : 'fetch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBranchesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBranchesRequest copyWith(void Function(ListBranchesRequest) updates) =>
      super.copyWith((message) => updates(message as ListBranchesRequest))
          as ListBranchesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListBranchesRequest() / ListBranchesRequest.new instead')
  static ListBranchesRequest create() => ListBranchesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListBranchesRequest._();
  @$core.override
  ListBranchesRequest createEmptyInstance() => ListBranchesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListBranchesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBranchesRequest>(
          ListBranchesRequest.$_createMessage);
  static ListBranchesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Fetch from the remote first, so its new branches show up.
  @$pb.TagNumber(2)
  $core.bool get fetch => $_getBF(1);
  @$pb.TagNumber(2)
  set fetch($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFetch() => $_has(1);
  @$pb.TagNumber(2)
  void clearFetch() => $_clearField(2);
}

class Branch extends $pb.GeneratedMessage {
  factory Branch({
    $core.String? name,
    $core.bool? current,
    $core.bool? local,
    $core.bool? remote,
    Commit? tip,
    $core.int? ahead,
    $core.int? behind,
  }) {
    final result = Branch._();
    if (name != null) result.name = name;
    if (current != null) result.current = current;
    if (local != null) result.local = local;
    if (remote != null) result.remote = remote;
    if (tip != null) result.tip = tip;
    if (ahead != null) result.ahead = ahead;
    if (behind != null) result.behind = behind;
    return result;
  }

  Branch._();

  factory Branch.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Branch()..mergeFromBuffer(data, registry);
  factory Branch.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Branch()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Branch',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: Branch.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOB(2, _omitFieldNames ? '' : 'current')
    ..aOB(3, _omitFieldNames ? '' : 'local')
    ..aOB(4, _omitFieldNames ? '' : 'remote')
    ..aOM<Commit>(5, _omitFieldNames ? '' : 'tip',
        subBuilder: Commit.$_createMessage)
    ..aI(6, _omitFieldNames ? '' : 'ahead')
    ..aI(7, _omitFieldNames ? '' : 'behind')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Branch clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Branch copyWith(void Function(Branch) updates) =>
      super.copyWith((message) => updates(message as Branch)) as Branch;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Branch() / Branch.new instead')
  static Branch create() => Branch._();
  static $pb.GeneratedMessage $_createMessage() => Branch._();
  @$core.override
  Branch createEmptyInstance() => Branch._();
  @$core.pragma('dart2js:noInline')
  static Branch getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Branch>(Branch.$_createMessage);
  static Branch? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get current => $_getBF(1);
  @$pb.TagNumber(2)
  set current($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCurrent() => $_has(1);
  @$pb.TagNumber(2)
  void clearCurrent() => $_clearField(2);

  /// Here on the device; on the remote, as of the last fetch or sync.
  @$pb.TagNumber(3)
  $core.bool get local => $_getBF(2);
  @$pb.TagNumber(3)
  set local($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLocal() => $_has(2);
  @$pb.TagNumber(3)
  void clearLocal() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get remote => $_getBF(3);
  @$pb.TagNumber(4)
  set remote($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRemote() => $_has(3);
  @$pb.TagNumber(4)
  void clearRemote() => $_clearField(4);

  /// The latest commit, the local one when the branch is here; unset for a
  /// new branch without commits.
  @$pb.TagNumber(5)
  Commit get tip => $_getN(4);
  @$pb.TagNumber(5)
  set tip(Commit value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasTip() => $_has(4);
  @$pb.TagNumber(5)
  void clearTip() => $_clearField(5);
  @$pb.TagNumber(5)
  Commit ensureTip() => $_ensure(4);

  /// For branches here and on the remote: commits only here, and commits
  /// only on the remote.
  @$pb.TagNumber(6)
  $core.int get ahead => $_getIZ(5);
  @$pb.TagNumber(6)
  set ahead($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAhead() => $_has(5);
  @$pb.TagNumber(6)
  void clearAhead() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get behind => $_getIZ(6);
  @$pb.TagNumber(7)
  set behind($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBehind() => $_has(6);
  @$pb.TagNumber(7)
  void clearBehind() => $_clearField(7);
}

class ListBranchesResponse extends $pb.GeneratedMessage {
  factory ListBranchesResponse({
    $core.Iterable<Branch>? branches,
    $core.String? fetchError,
  }) {
    final result = ListBranchesResponse._();
    if (branches != null) result.branches.addAll(branches);
    if (fetchError != null) result.fetchError = fetchError;
    return result;
  }

  ListBranchesResponse._();

  factory ListBranchesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBranchesResponse()..mergeFromBuffer(data, registry);
  factory ListBranchesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBranchesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBranchesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: ListBranchesResponse.$_createMessage)
    ..pPM<Branch>(1, _omitFieldNames ? '' : 'branches',
        subBuilder: Branch.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'fetchError')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBranchesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBranchesResponse copyWith(void Function(ListBranchesResponse) updates) =>
      super.copyWith((message) => updates(message as ListBranchesResponse))
          as ListBranchesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListBranchesResponse() / ListBranchesResponse.new instead')
  static ListBranchesResponse create() => ListBranchesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListBranchesResponse._();
  @$core.override
  ListBranchesResponse createEmptyInstance() => ListBranchesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListBranchesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBranchesResponse>(
          ListBranchesResponse.$_createMessage);
  static ListBranchesResponse? _defaultInstance;

  /// Sorted by name.
  @$pb.TagNumber(1)
  $pb.PbList<Branch> get branches => $_getList(0);

  /// Why the fetch failed; the list is then the one from the last fetch.
  @$pb.TagNumber(2)
  $core.String get fetchError => $_getSZ(1);
  @$pb.TagNumber(2)
  set fetchError($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFetchError() => $_has(1);
  @$pb.TagNumber(2)
  void clearFetchError() => $_clearField(2);
}

class SwitchBranchRequest extends $pb.GeneratedMessage {
  factory SwitchBranchRequest({
    $core.String? notebookId,
    $core.String? name,
    $core.bool? createMissing,
  }) {
    final result = SwitchBranchRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (name != null) result.name = name;
    if (createMissing != null) result.createMissing = createMissing;
    return result;
  }

  SwitchBranchRequest._();

  factory SwitchBranchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SwitchBranchRequest()..mergeFromBuffer(data, registry);
  factory SwitchBranchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SwitchBranchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SwitchBranchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SwitchBranchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOB(3, _omitFieldNames ? '' : 'createMissing')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SwitchBranchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SwitchBranchRequest copyWith(void Function(SwitchBranchRequest) updates) =>
      super.copyWith((message) => updates(message as SwitchBranchRequest))
          as SwitchBranchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SwitchBranchRequest() / SwitchBranchRequest.new instead')
  static SwitchBranchRequest create() => SwitchBranchRequest._();
  static $pb.GeneratedMessage $_createMessage() => SwitchBranchRequest._();
  @$core.override
  SwitchBranchRequest createEmptyInstance() => SwitchBranchRequest._();
  @$core.pragma('dart2js:noInline')
  static SwitchBranchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SwitchBranchRequest>(
          SwitchBranchRequest.$_createMessage);
  static SwitchBranchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  /// Create the branch at the current commit when it is neither here nor on
  /// the remote.
  @$pb.TagNumber(3)
  $core.bool get createMissing => $_getBF(2);
  @$pb.TagNumber(3)
  set createMissing($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreateMissing() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreateMissing() => $_clearField(3);
}

class SwitchBranchResponse extends $pb.GeneratedMessage {
  factory SwitchBranchResponse({
    $core.Iterable<$core.String>? paths,
    SyncStatus? status,
  }) {
    final result = SwitchBranchResponse._();
    if (paths != null) result.paths.addAll(paths);
    if (status != null) result.status = status;
    return result;
  }

  SwitchBranchResponse._();

  factory SwitchBranchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SwitchBranchResponse()..mergeFromBuffer(data, registry);
  factory SwitchBranchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SwitchBranchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SwitchBranchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: SwitchBranchResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'paths')
    ..aOM<SyncStatus>(2, _omitFieldNames ? '' : 'status',
        subBuilder: SyncStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SwitchBranchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SwitchBranchResponse copyWith(void Function(SwitchBranchResponse) updates) =>
      super.copyWith((message) => updates(message as SwitchBranchResponse))
          as SwitchBranchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SwitchBranchResponse() / SwitchBranchResponse.new instead')
  static SwitchBranchResponse create() => SwitchBranchResponse._();
  static $pb.GeneratedMessage $_createMessage() => SwitchBranchResponse._();
  @$core.override
  SwitchBranchResponse createEmptyInstance() => SwitchBranchResponse._();
  @$core.pragma('dart2js:noInline')
  static SwitchBranchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SwitchBranchResponse>(
          SwitchBranchResponse.$_createMessage);
  static SwitchBranchResponse? _defaultInstance;

  /// The files that differ between the branches.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get paths => $_getList(0);

  @$pb.TagNumber(2)
  SyncStatus get status => $_getN(1);
  @$pb.TagNumber(2)
  set status(SyncStatus value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
  @$pb.TagNumber(2)
  SyncStatus ensureStatus() => $_ensure(1);
}

class MergeBranchRequest extends $pb.GeneratedMessage {
  factory MergeBranchRequest({
    $core.String? notebookId,
    $core.String? name,
  }) {
    final result = MergeBranchRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (name != null) result.name = name;
    return result;
  }

  MergeBranchRequest._();

  factory MergeBranchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MergeBranchRequest()..mergeFromBuffer(data, registry);
  factory MergeBranchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MergeBranchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MergeBranchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MergeBranchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MergeBranchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MergeBranchRequest copyWith(void Function(MergeBranchRequest) updates) =>
      super.copyWith((message) => updates(message as MergeBranchRequest))
          as MergeBranchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MergeBranchRequest() / MergeBranchRequest.new instead')
  static MergeBranchRequest create() => MergeBranchRequest._();
  static $pb.GeneratedMessage $_createMessage() => MergeBranchRequest._();
  @$core.override
  MergeBranchRequest createEmptyInstance() => MergeBranchRequest._();
  @$core.pragma('dart2js:noInline')
  static MergeBranchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MergeBranchRequest>(
          MergeBranchRequest.$_createMessage);
  static MergeBranchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  /// Its local version, or the remote's when it is not here.
  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

class MergeBranchResponse extends $pb.GeneratedMessage {
  factory MergeBranchResponse({
    $core.Iterable<$core.String>? changedPaths,
    $core.Iterable<$core.String>? conflicts,
    SyncStatus? status,
  }) {
    final result = MergeBranchResponse._();
    if (changedPaths != null) result.changedPaths.addAll(changedPaths);
    if (conflicts != null) result.conflicts.addAll(conflicts);
    if (status != null) result.status = status;
    return result;
  }

  MergeBranchResponse._();

  factory MergeBranchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MergeBranchResponse()..mergeFromBuffer(data, registry);
  factory MergeBranchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MergeBranchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MergeBranchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: MergeBranchResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'changedPaths')
    ..pPS(2, _omitFieldNames ? '' : 'conflicts')
    ..aOM<SyncStatus>(3, _omitFieldNames ? '' : 'status',
        subBuilder: SyncStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MergeBranchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MergeBranchResponse copyWith(void Function(MergeBranchResponse) updates) =>
      super.copyWith((message) => updates(message as MergeBranchResponse))
          as MergeBranchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use MergeBranchResponse() / MergeBranchResponse.new instead')
  static MergeBranchResponse create() => MergeBranchResponse._();
  static $pb.GeneratedMessage $_createMessage() => MergeBranchResponse._();
  @$core.override
  MergeBranchResponse createEmptyInstance() => MergeBranchResponse._();
  @$core.pragma('dart2js:noInline')
  static MergeBranchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MergeBranchResponse>(
          MergeBranchResponse.$_createMessage);
  static MergeBranchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get changedPaths => $_getList(0);

  /// Conflict copies, as a sync makes them.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get conflicts => $_getList(1);

  @$pb.TagNumber(3)
  SyncStatus get status => $_getN(2);
  @$pb.TagNumber(3)
  set status(SyncStatus value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);
  @$pb.TagNumber(3)
  SyncStatus ensureStatus() => $_ensure(2);
}

class RenameBranchRequest extends $pb.GeneratedMessage {
  factory RenameBranchRequest({
    $core.String? notebookId,
    $core.String? name,
    $core.String? newName,
    $core.bool? remote,
  }) {
    final result = RenameBranchRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (name != null) result.name = name;
    if (newName != null) result.newName = newName;
    if (remote != null) result.remote = remote;
    return result;
  }

  RenameBranchRequest._();

  factory RenameBranchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameBranchRequest()..mergeFromBuffer(data, registry);
  factory RenameBranchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameBranchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameBranchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameBranchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'newName')
    ..aOB(4, _omitFieldNames ? '' : 'remote')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameBranchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameBranchRequest copyWith(void Function(RenameBranchRequest) updates) =>
      super.copyWith((message) => updates(message as RenameBranchRequest))
          as RenameBranchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RenameBranchRequest() / RenameBranchRequest.new instead')
  static RenameBranchRequest create() => RenameBranchRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameBranchRequest._();
  @$core.override
  RenameBranchRequest createEmptyInstance() => RenameBranchRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameBranchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameBranchRequest>(
          RenameBranchRequest.$_createMessage);
  static RenameBranchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get newName => $_getSZ(2);
  @$pb.TagNumber(3)
  set newName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewName() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewName() => $_clearField(3);

  /// Rename it on the remote too, when it is there.
  @$pb.TagNumber(4)
  $core.bool get remote => $_getBF(3);
  @$pb.TagNumber(4)
  set remote($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRemote() => $_has(3);
  @$pb.TagNumber(4)
  void clearRemote() => $_clearField(4);
}

class RenameBranchResponse extends $pb.GeneratedMessage {
  factory RenameBranchResponse({
    SyncStatus? status,
  }) {
    final result = RenameBranchResponse._();
    if (status != null) result.status = status;
    return result;
  }

  RenameBranchResponse._();

  factory RenameBranchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameBranchResponse()..mergeFromBuffer(data, registry);
  factory RenameBranchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameBranchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameBranchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: RenameBranchResponse.$_createMessage)
    ..aOM<SyncStatus>(1, _omitFieldNames ? '' : 'status',
        subBuilder: SyncStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameBranchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameBranchResponse copyWith(void Function(RenameBranchResponse) updates) =>
      super.copyWith((message) => updates(message as RenameBranchResponse))
          as RenameBranchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RenameBranchResponse() / RenameBranchResponse.new instead')
  static RenameBranchResponse create() => RenameBranchResponse._();
  static $pb.GeneratedMessage $_createMessage() => RenameBranchResponse._();
  @$core.override
  RenameBranchResponse createEmptyInstance() => RenameBranchResponse._();
  @$core.pragma('dart2js:noInline')
  static RenameBranchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameBranchResponse>(
          RenameBranchResponse.$_createMessage);
  static RenameBranchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SyncStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(SyncStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  SyncStatus ensureStatus() => $_ensure(0);
}

class DeleteBranchRequest extends $pb.GeneratedMessage {
  factory DeleteBranchRequest({
    $core.String? notebookId,
    $core.String? name,
    $core.bool? remote,
  }) {
    final result = DeleteBranchRequest._();
    if (notebookId != null) result.notebookId = notebookId;
    if (name != null) result.name = name;
    if (remote != null) result.remote = remote;
    return result;
  }

  DeleteBranchRequest._();

  factory DeleteBranchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBranchRequest()..mergeFromBuffer(data, registry);
  factory DeleteBranchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBranchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteBranchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteBranchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'notebookId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOB(3, _omitFieldNames ? '' : 'remote')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBranchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBranchRequest copyWith(void Function(DeleteBranchRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteBranchRequest))
          as DeleteBranchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeleteBranchRequest() / DeleteBranchRequest.new instead')
  static DeleteBranchRequest create() => DeleteBranchRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteBranchRequest._();
  @$core.override
  DeleteBranchRequest createEmptyInstance() => DeleteBranchRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteBranchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteBranchRequest>(
          DeleteBranchRequest.$_createMessage);
  static DeleteBranchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get notebookId => $_getSZ(0);
  @$pb.TagNumber(1)
  set notebookId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNotebookId() => $_has(0);
  @$pb.TagNumber(1)
  void clearNotebookId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  /// Delete it on the remote too.
  @$pb.TagNumber(3)
  $core.bool get remote => $_getBF(2);
  @$pb.TagNumber(3)
  set remote($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRemote() => $_has(2);
  @$pb.TagNumber(3)
  void clearRemote() => $_clearField(3);
}

class DeleteBranchResponse extends $pb.GeneratedMessage {
  factory DeleteBranchResponse() => DeleteBranchResponse._();

  DeleteBranchResponse._();

  factory DeleteBranchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBranchResponse()..mergeFromBuffer(data, registry);
  factory DeleteBranchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBranchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteBranchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'githeft.v1'),
      createEmptyInstance: DeleteBranchResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBranchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBranchResponse copyWith(void Function(DeleteBranchResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteBranchResponse))
          as DeleteBranchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteBranchResponse() / DeleteBranchResponse.new instead')
  static DeleteBranchResponse create() => DeleteBranchResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteBranchResponse._();
  @$core.override
  DeleteBranchResponse createEmptyInstance() => DeleteBranchResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteBranchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteBranchResponse>(
          DeleteBranchResponse.$_createMessage);
  static DeleteBranchResponse? _defaultInstance;
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
