// This is a generated file - do not edit.
//
// Generated from githeft/v1/githeft.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'githeft.pb.dart' as $0;

export 'githeft.pb.dart';

/// Githeft is the API between the Flutter app and the Go core. On Android and
/// Linux the core runs inside the app process and listens on a Unix socket in
/// the app's private directory; the web version talks gRPC-Web to `githeft
/// serve`.
@$pb.GrpcServiceName('githeft.v1.Githeft')
class GitheftClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  GitheftClient(super.channel, {super.options, super.interceptors});

  /// Notebooks: one git repository each.
  $grpc.ResponseFuture<$0.ListNotebooksResponse> listNotebooks(
    $0.ListNotebooksRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listNotebooks, request, options: options);
  }

  $grpc.ResponseFuture<$0.Notebook> createNotebook(
    $0.CreateNotebookRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createNotebook, request, options: options);
  }

  $grpc.ResponseFuture<$0.Notebook> updateNotebook(
    $0.UpdateNotebookRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateNotebook, request, options: options);
  }

  $grpc.ResponseFuture<$0.DeleteNotebookResponse> deleteNotebook(
    $0.DeleteNotebookRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteNotebook, request, options: options);
  }

  /// Remotes and credentials.
  $grpc.ResponseFuture<$0.SshKey> generateSshKey(
    $0.GenerateSshKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$generateSshKey, request, options: options);
  }

  $grpc.ResponseFuture<$0.SshKey> importSshKey(
    $0.ImportSshKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$importSshKey, request, options: options);
  }

  $grpc.ResponseFuture<$0.SshKey> getSshKey(
    $0.GetSshKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSshKey, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListSshKeysResponse> listSshKeys(
    $0.ListSshKeysRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listSshKeys, request, options: options);
  }

  /// Names a key, to tell it apart when picking one for a notebook.
  $grpc.ResponseFuture<$0.SshKey> renameSshKey(
    $0.RenameSshKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$renameSshKey, request, options: options);
  }

  /// Deletes a key no notebook uses.
  $grpc.ResponseFuture<$0.DeleteSshKeyResponse> deleteSshKey(
    $0.DeleteSshKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteSshKey, request, options: options);
  }

  /// The SSH host keys remembered on first use.
  $grpc.ResponseFuture<$0.ListHostKeysResponse> listHostKeys(
    $0.ListHostKeysRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listHostKeys, request, options: options);
  }

  /// Checks that the remote can be reached with the given credentials, the way
  /// `git ls-remote` does, before a clone or after changing the remote.
  $grpc.ResponseFuture<$0.TestRemoteResponse> testRemote(
    $0.TestRemoteRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$testRemote, request, options: options);
  }

  /// Drops the remembered SSH host key of a host, after it legitimately changed.
  $grpc.ResponseFuture<$0.ForgetHostKeyResponse> forgetHostKey(
    $0.ForgetHostKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$forgetHostKey, request, options: options);
  }

  /// Notes and folders.
  $grpc.ResponseFuture<$0.ListNotesResponse> listNotes(
    $0.ListNotesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listNotes, request, options: options);
  }

  $grpc.ResponseFuture<$0.Note> getNote(
    $0.GetNoteRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getNote, request, options: options);
  }

  $grpc.ResponseFuture<$0.SaveNoteResponse> saveNote(
    $0.SaveNoteRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$saveNote, request, options: options);
  }

  $grpc.ResponseFuture<$0.RenameNoteResponse> renameNote(
    $0.RenameNoteRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$renameNote, request, options: options);
  }

  /// Moves a note, or any other file such as an attachment, to the trash.
  $grpc.ResponseFuture<$0.DeleteNoteResponse> deleteNote(
    $0.DeleteNoteRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteNote, request, options: options);
  }

  /// Moves notes (or other files) into a folder, in one commit.
  $grpc.ResponseFuture<$0.MoveNotesResponse> moveNotes(
    $0.MoveNotesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$moveNotes, request, options: options);
  }

  $grpc.ResponseFuture<$0.CreateFolderResponse> createFolder(
    $0.CreateFolderRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createFolder, request, options: options);
  }

  /// Renames or moves a folder with everything in it.
  $grpc.ResponseFuture<$0.RenameFolderResponse> renameFolder(
    $0.RenameFolderRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$renameFolder, request, options: options);
  }

  /// Moves a folder with everything in it to the trash.
  $grpc.ResponseFuture<$0.DeleteFolderResponse> deleteFolder(
    $0.DeleteFolderRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteFolder, request, options: options);
  }

  /// The settings a folder's .githeft.yaml sets for the notes in it and its
  /// subfolders, and those it inherits.
  $grpc.ResponseFuture<$0.GetFolderSettingsResponse> getFolderSettings(
    $0.GetFolderSettingsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getFolderSettings, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetFolderSettingsResponse> setFolderSettings(
    $0.SetFolderSettingsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setFolderSettings, request, options: options);
  }

  /// A folder's .githeft.yaml as text, to edit it by hand: with a template
  /// of recommended settings when there is none, what is wrong in it, and
  /// help on every setting.
  $grpc.ResponseFuture<$0.SettingsFile> getSettingsFile(
    $0.GetSettingsFileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSettingsFile, request, options: options);
  }

  /// Checks a text for a .githeft.yaml without saving it.
  $grpc.ResponseFuture<$0.SettingsFile> checkSettingsFile(
    $0.CheckSettingsFileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkSettingsFile, request, options: options);
  }

  /// Saves a .githeft.yaml as typed, in a commit; refused when it is no
  /// YAML mapping. Empty text removes the file.
  $grpc.ResponseFuture<$0.SettingsFile> saveSettingsFile(
    $0.SaveSettingsFileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$saveSettingsFile, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListTagsResponse> listTags(
    $0.ListTagsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listTags, request, options: options);
  }

  /// Renames a tag in the front matter of every note; renaming it to a tag
  /// that exists merges the two.
  $grpc.ResponseFuture<$0.RenameTagResponse> renameTag(
    $0.RenameTagRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$renameTag, request, options: options);
  }

  /// Removes a tag from the front matter of every note.
  $grpc.ResponseFuture<$0.DeleteTagResponse> deleteTag(
    $0.DeleteTagRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteTag, request, options: options);
  }

  /// Gives a tag a colour, kept in the notebook's .githeft.yaml so it syncs.
  $grpc.ResponseFuture<$0.SetTagColorResponse> setTagColor(
    $0.SetTagColorRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setTagColor, request, options: options);
  }

  /// Pins, archives or colours a note or changes its editor type, stored in
  /// the front matter (pinned: true, archived: true, color: red, type:
  /// Checklist), the pin and the type the way GitJournal writes them.
  $grpc.ResponseFuture<$0.Note> updateNoteMeta(
    $0.UpdateNoteMetaRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateNoteMeta, request, options: options);
  }

  /// Compares a note with its conflict copy line by line, and with the
  /// version both were edited from when that can be found.
  $grpc.ResponseFuture<$0.CompareNotesResponse> compareNotes(
    $0.CompareNotesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$compareNotes, request, options: options);
  }

  /// Saves the merged version of a note and deletes its conflict copy, in
  /// one commit.
  $grpc.ResponseFuture<$0.Note> resolveConflict(
    $0.ResolveConflictRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$resolveConflict, request, options: options);
  }

  /// The trash: .trash/ in the notebook (as Obsidian has it), where deleted
  /// files keep their paths. It syncs like any other folder.
  $grpc.ResponseFuture<$0.ListTrashResponse> listTrash(
    $0.ListTrashRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listTrash, request, options: options);
  }

  /// Moves files from the trash back to where they were.
  $grpc.ResponseFuture<$0.RestoreTrashResponse> restoreTrash(
    $0.RestoreTrashRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$restoreTrash, request, options: options);
  }

  /// Deletes files from the trash for good, or empties it. Only the git
  /// history still has them then.
  $grpc.ResponseFuture<$0.DeleteTrashResponse> deleteTrash(
    $0.DeleteTrashRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteTrash, request, options: options);
  }

  /// Converts a Google Keep export from Google Takeout into notes.
  $grpc.ResponseFuture<$0.ImportKeepResponse> importKeep(
    $0.ImportKeepRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$importKeep, request, options: options);
  }

  /// Images and other files next to the notes.
  $grpc.ResponseFuture<$0.AddAttachmentResponse> addAttachment(
    $0.AddAttachmentRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$addAttachment, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetFileResponse> getFile(
    $0.GetFileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getFile, request, options: options);
  }

  /// Saves a text file that is not a note (code, data, …), merging edits
  /// made to it since it was read like SaveNote does.
  $grpc.ResponseFuture<$0.SaveFileResponse> saveFile(
    $0.SaveFileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$saveFile, request, options: options);
  }

  /// The notebook's files as a ZIP archive, without the git history.
  $grpc.ResponseFuture<$0.ExportZipResponse> exportZip(
    $0.ExportZipRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$exportZip, request, options: options);
  }

  /// Links between notes: [[wiki links]] and relative Markdown links.
  $grpc.ResponseFuture<$0.ResolveLinkResponse> resolveLink(
    $0.ResolveLinkRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$resolveLink, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetBacklinksResponse> getBacklinks(
    $0.GetBacklinksRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getBacklinks, request, options: options);
  }

  /// Every note and the links between them, for a graph of the notebook.
  $grpc.ResponseFuture<$0.LinkGraph> getLinkGraph(
    $0.GetLinkGraphRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getLinkGraph, request, options: options);
  }

  /// Links that find nothing: no note or file of that name, or no such
  /// heading in the note they point to.
  $grpc.ResponseFuture<$0.GetBrokenLinksResponse> getBrokenLinks(
    $0.GetBrokenLinksRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getBrokenLinks, request, options: options);
  }

  /// Every note and file a link can point to, to complete links.
  $grpc.ResponseFuture<$0.ListLinkTargetsResponse> listLinkTargets(
    $0.ListLinkTargetsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listLinkTargets, request, options: options);
  }

  /// Markdown mistakes, as markdownlint finds them: heading levels skipped,
  /// mixed bullets, spaces inside ** **, table rows short of cells and the
  /// like. .markdownlint.yaml (or .json, .jsonc, .yml, or
  /// .markdownlint-cli2.*) files in the notebook choose the rules, the one
  /// in a note's folder or the closest above it; without one, a set of
  /// rules that finds mistakes and leaves style alone.
  $grpc.ResponseFuture<$0.GetMarkdownProblemsResponse> getMarkdownProblems(
    $0.GetMarkdownProblemsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMarkdownProblems, request, options: options);
  }

  /// Spelling: the words of a note the dictionaries do not know, how they
  /// may be spelled, the notebook's own words (in .githeft-words, which
  /// syncs), and the dictionaries on the device: English comes with the
  /// app, others are downloaded.
  $grpc.ResponseFuture<$0.CheckSpellingResponse> checkSpelling(
    $0.CheckSpellingRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkSpelling, request, options: options);
  }

  $grpc.ResponseFuture<$0.SuggestSpellingResponse> suggestSpelling(
    $0.SuggestSpellingRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$suggestSpelling, request, options: options);
  }

  $grpc.ResponseFuture<$0.AddWordResponse> addWord(
    $0.AddWordRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$addWord, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListDictionariesResponse> listDictionaries(
    $0.ListDictionariesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listDictionaries, request, options: options);
  }

  $grpc.ResponseFuture<$0.Dictionary> installDictionary(
    $0.InstallDictionaryRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$installDictionary, request, options: options);
  }

  $grpc.ResponseFuture<$0.RemoveDictionaryResponse> removeDictionary(
    $0.RemoveDictionaryRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$removeDictionary, request, options: options);
  }

  /// Title, description and image of a web page, for a preview of a link in
  /// a note. Only public http(s) addresses are fetched.
  $grpc.ResponseFuture<$0.LinkPreview> getLinkPreview(
    $0.GetLinkPreviewRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getLinkPreview, request, options: options);
  }

  /// What another app shared with the web app (installed as an app, the
  /// browser posts it to /share), once.
  $grpc.ResponseFuture<$0.TakeShareResponse> takeShare(
    $0.TakeShareRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$takeShare, request, options: options);
  }

  /// Setting up a notebook on GitHub, GitLab or a Gitea/Forgejo host
  /// (Codeberg): sign in, pick or create a repository, add a deploy key.
  $grpc.ResponseFuture<$0.HostInfoResponse> hostInfo(
    $0.HostInfoRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$hostInfo, request, options: options);
  }

  $grpc.ResponseFuture<$0.HostLoginStartResponse> hostLoginStart(
    $0.HostLoginStartRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$hostLoginStart, request, options: options);
  }

  $grpc.ResponseFuture<$0.HostLoginPollResponse> hostLoginPoll(
    $0.HostLoginPollRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$hostLoginPoll, request, options: options);
  }

  $grpc.ResponseFuture<$0.HostListReposResponse> hostListRepos(
    $0.HostListReposRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$hostListRepos, request, options: options);
  }

  $grpc.ResponseFuture<$0.HostRepo> hostCreateRepo(
    $0.HostCreateRepoRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$hostCreateRepo, request, options: options);
  }

  $grpc.ResponseFuture<$0.HostAddDeployKeyResponse> hostAddDeployKey(
    $0.HostAddDeployKeyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$hostAddDeployKey, request, options: options);
  }

  /// Sync: commit, fetch, merge and push.
  $grpc.ResponseFuture<$0.SyncStatus> sync(
    $0.SyncRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$sync, request, options: options);
  }

  $grpc.ResponseFuture<$0.SyncStatus> getSyncStatus(
    $0.GetSyncStatusRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSyncStatus, request, options: options);
  }

  /// What a sync would send and bring in, after fetching the remote when
  /// asked to.
  $grpc.ResponseFuture<$0.SyncPreview> getSyncPreview(
    $0.GetSyncPreviewRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSyncPreview, request, options: options);
  }

  /// Syncs every notebook that has automatic sync on, as the background job
  /// does.
  $grpc.ResponseFuture<$0.SyncAllResponse> syncAll(
    $0.SyncAllRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$syncAll, request, options: options);
  }

  /// What a notebook takes on disk, and compacting its history as git gc
  /// does; a sync compacts by itself when many objects piled up.
  $grpc.ResponseFuture<$0.NotebookStorage> getStorage(
    $0.GetStorageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getStorage, request, options: options);
  }

  $grpc.ResponseFuture<$0.NotebookStorage> compactNotebook(
    $0.CompactNotebookRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$compactNotebook, request, options: options);
  }

  /// Settings as a file, to move them to another device or keep a backup:
  /// notebooks with their remotes, SSH keys, known hosts and the app's own
  /// preferences.
  $grpc.ResponseFuture<$0.ExportSettingsResponse> exportSettings(
    $0.ExportSettingsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$exportSettings, request, options: options);
  }

  /// Applies an export: notebooks that exist here (same remote or folder) get
  /// the exported settings, the others are cloned or opened.
  $grpc.ResponseFuture<$0.ImportSettingsResponse> importSettings(
    $0.ImportSettingsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$importSettings, request, options: options);
  }

  /// History: the commits of a notebook or of one file, what each changed
  /// and the files as they were (GetFile with a commit).
  $grpc.ResponseFuture<$0.ListCommitsResponse> listCommits(
    $0.ListCommitsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listCommits, request, options: options);
  }

  /// Brings older commits to a notebook cloned with only the latest ones.
  $grpc.ResponseFuture<$0.FetchHistoryResponse> fetchHistory(
    $0.FetchHistoryRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$fetchHistory, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetCommitResponse> getCommit(
    $0.GetCommitRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getCommit, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetFileDiffResponse> getFileDiff(
    $0.GetFileDiffRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getFileDiff, request, options: options);
  }

  /// The commits where a text came into files or went out of them, newest
  /// first, a batch at a time.
  $grpc.ResponseFuture<$0.SearchHistoryResponse> searchHistory(
    $0.SearchHistoryRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$searchHistory, request, options: options);
  }

  /// The files that differ between two versions: commits, branches or the
  /// latest version. GetFileDiff with from compares one of them.
  $grpc.ResponseFuture<$0.CompareVersionsResponse> compareVersions(
    $0.CompareVersionsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$compareVersions, request, options: options);
  }

  /// Shows the whole notebook as it was at an older commit: its files become
  /// that commit's (a detached HEAD), and it is read only and does not sync
  /// until the latest version is checked out again. Uncommitted changes are
  /// committed first, so nothing gets lost.
  $grpc.ResponseFuture<$0.CheckoutResponse> checkout(
    $0.CheckoutRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkout, request, options: options);
  }

  /// Brings back files, or the whole notebook, as they were at a commit, in
  /// a new commit on top of the latest one. A checked out older commit is
  /// left first.
  $grpc.ResponseFuture<$0.RestoreResponse> restore(
    $0.RestoreRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$restore, request, options: options);
  }

  /// Takes back what one commit changed, in a new commit, keeping what
  /// changed since elsewhere in the files. FAILED_PRECONDITION when files
  /// changed again since in the same places; nothing changes then.
  $grpc.ResponseFuture<$0.RevertCommitResponse> revertCommit(
    $0.RevertCommitRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$revertCommit, request, options: options);
  }

  /// Which commit last changed each line of a file, following it through
  /// renames and merges.
  $grpc.ResponseFuture<$0.BlameResponse> blame(
    $0.BlameRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$blame, request, options: options);
  }

  /// Branches: a notebook shows one branch at a time and syncs that one.
  /// Switching commits the changes to the current branch first.
  $grpc.ResponseFuture<$0.ListBranchesResponse> listBranches(
    $0.ListBranchesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listBranches, request, options: options);
  }

  $grpc.ResponseFuture<$0.SwitchBranchResponse> switchBranch(
    $0.SwitchBranchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$switchBranch, request, options: options);
  }

  /// Merges another branch into the current one, the way a sync merges.
  $grpc.ResponseFuture<$0.MergeBranchResponse> mergeBranch(
    $0.MergeBranchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$mergeBranch, request, options: options);
  }

  /// Renames a branch here and, with remote, on the remote too; the current
  /// one keeps being shown and synced under its new name.
  $grpc.ResponseFuture<$0.RenameBranchResponse> renameBranch(
    $0.RenameBranchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$renameBranch, request, options: options);
  }

  $grpc.ResponseFuture<$0.DeleteBranchResponse> deleteBranch(
    $0.DeleteBranchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteBranch, request, options: options);
  }

  // method descriptors

  static final _$listNotebooks =
      $grpc.ClientMethod<$0.ListNotebooksRequest, $0.ListNotebooksResponse>(
          '/githeft.v1.Githeft/ListNotebooks',
          ($0.ListNotebooksRequest value) => value.writeToBuffer(),
          $0.ListNotebooksResponse.fromBuffer);
  static final _$createNotebook =
      $grpc.ClientMethod<$0.CreateNotebookRequest, $0.Notebook>(
          '/githeft.v1.Githeft/CreateNotebook',
          ($0.CreateNotebookRequest value) => value.writeToBuffer(),
          $0.Notebook.fromBuffer);
  static final _$updateNotebook =
      $grpc.ClientMethod<$0.UpdateNotebookRequest, $0.Notebook>(
          '/githeft.v1.Githeft/UpdateNotebook',
          ($0.UpdateNotebookRequest value) => value.writeToBuffer(),
          $0.Notebook.fromBuffer);
  static final _$deleteNotebook =
      $grpc.ClientMethod<$0.DeleteNotebookRequest, $0.DeleteNotebookResponse>(
          '/githeft.v1.Githeft/DeleteNotebook',
          ($0.DeleteNotebookRequest value) => value.writeToBuffer(),
          $0.DeleteNotebookResponse.fromBuffer);
  static final _$generateSshKey =
      $grpc.ClientMethod<$0.GenerateSshKeyRequest, $0.SshKey>(
          '/githeft.v1.Githeft/GenerateSshKey',
          ($0.GenerateSshKeyRequest value) => value.writeToBuffer(),
          $0.SshKey.fromBuffer);
  static final _$importSshKey =
      $grpc.ClientMethod<$0.ImportSshKeyRequest, $0.SshKey>(
          '/githeft.v1.Githeft/ImportSshKey',
          ($0.ImportSshKeyRequest value) => value.writeToBuffer(),
          $0.SshKey.fromBuffer);
  static final _$getSshKey = $grpc.ClientMethod<$0.GetSshKeyRequest, $0.SshKey>(
      '/githeft.v1.Githeft/GetSshKey',
      ($0.GetSshKeyRequest value) => value.writeToBuffer(),
      $0.SshKey.fromBuffer);
  static final _$listSshKeys =
      $grpc.ClientMethod<$0.ListSshKeysRequest, $0.ListSshKeysResponse>(
          '/githeft.v1.Githeft/ListSshKeys',
          ($0.ListSshKeysRequest value) => value.writeToBuffer(),
          $0.ListSshKeysResponse.fromBuffer);
  static final _$renameSshKey =
      $grpc.ClientMethod<$0.RenameSshKeyRequest, $0.SshKey>(
          '/githeft.v1.Githeft/RenameSshKey',
          ($0.RenameSshKeyRequest value) => value.writeToBuffer(),
          $0.SshKey.fromBuffer);
  static final _$deleteSshKey =
      $grpc.ClientMethod<$0.DeleteSshKeyRequest, $0.DeleteSshKeyResponse>(
          '/githeft.v1.Githeft/DeleteSshKey',
          ($0.DeleteSshKeyRequest value) => value.writeToBuffer(),
          $0.DeleteSshKeyResponse.fromBuffer);
  static final _$listHostKeys =
      $grpc.ClientMethod<$0.ListHostKeysRequest, $0.ListHostKeysResponse>(
          '/githeft.v1.Githeft/ListHostKeys',
          ($0.ListHostKeysRequest value) => value.writeToBuffer(),
          $0.ListHostKeysResponse.fromBuffer);
  static final _$testRemote =
      $grpc.ClientMethod<$0.TestRemoteRequest, $0.TestRemoteResponse>(
          '/githeft.v1.Githeft/TestRemote',
          ($0.TestRemoteRequest value) => value.writeToBuffer(),
          $0.TestRemoteResponse.fromBuffer);
  static final _$forgetHostKey =
      $grpc.ClientMethod<$0.ForgetHostKeyRequest, $0.ForgetHostKeyResponse>(
          '/githeft.v1.Githeft/ForgetHostKey',
          ($0.ForgetHostKeyRequest value) => value.writeToBuffer(),
          $0.ForgetHostKeyResponse.fromBuffer);
  static final _$listNotes =
      $grpc.ClientMethod<$0.ListNotesRequest, $0.ListNotesResponse>(
          '/githeft.v1.Githeft/ListNotes',
          ($0.ListNotesRequest value) => value.writeToBuffer(),
          $0.ListNotesResponse.fromBuffer);
  static final _$getNote = $grpc.ClientMethod<$0.GetNoteRequest, $0.Note>(
      '/githeft.v1.Githeft/GetNote',
      ($0.GetNoteRequest value) => value.writeToBuffer(),
      $0.Note.fromBuffer);
  static final _$saveNote =
      $grpc.ClientMethod<$0.SaveNoteRequest, $0.SaveNoteResponse>(
          '/githeft.v1.Githeft/SaveNote',
          ($0.SaveNoteRequest value) => value.writeToBuffer(),
          $0.SaveNoteResponse.fromBuffer);
  static final _$renameNote =
      $grpc.ClientMethod<$0.RenameNoteRequest, $0.RenameNoteResponse>(
          '/githeft.v1.Githeft/RenameNote',
          ($0.RenameNoteRequest value) => value.writeToBuffer(),
          $0.RenameNoteResponse.fromBuffer);
  static final _$deleteNote =
      $grpc.ClientMethod<$0.DeleteNoteRequest, $0.DeleteNoteResponse>(
          '/githeft.v1.Githeft/DeleteNote',
          ($0.DeleteNoteRequest value) => value.writeToBuffer(),
          $0.DeleteNoteResponse.fromBuffer);
  static final _$moveNotes =
      $grpc.ClientMethod<$0.MoveNotesRequest, $0.MoveNotesResponse>(
          '/githeft.v1.Githeft/MoveNotes',
          ($0.MoveNotesRequest value) => value.writeToBuffer(),
          $0.MoveNotesResponse.fromBuffer);
  static final _$createFolder =
      $grpc.ClientMethod<$0.CreateFolderRequest, $0.CreateFolderResponse>(
          '/githeft.v1.Githeft/CreateFolder',
          ($0.CreateFolderRequest value) => value.writeToBuffer(),
          $0.CreateFolderResponse.fromBuffer);
  static final _$renameFolder =
      $grpc.ClientMethod<$0.RenameFolderRequest, $0.RenameFolderResponse>(
          '/githeft.v1.Githeft/RenameFolder',
          ($0.RenameFolderRequest value) => value.writeToBuffer(),
          $0.RenameFolderResponse.fromBuffer);
  static final _$deleteFolder =
      $grpc.ClientMethod<$0.DeleteFolderRequest, $0.DeleteFolderResponse>(
          '/githeft.v1.Githeft/DeleteFolder',
          ($0.DeleteFolderRequest value) => value.writeToBuffer(),
          $0.DeleteFolderResponse.fromBuffer);
  static final _$getFolderSettings = $grpc.ClientMethod<
          $0.GetFolderSettingsRequest, $0.GetFolderSettingsResponse>(
      '/githeft.v1.Githeft/GetFolderSettings',
      ($0.GetFolderSettingsRequest value) => value.writeToBuffer(),
      $0.GetFolderSettingsResponse.fromBuffer);
  static final _$setFolderSettings = $grpc.ClientMethod<
          $0.SetFolderSettingsRequest, $0.GetFolderSettingsResponse>(
      '/githeft.v1.Githeft/SetFolderSettings',
      ($0.SetFolderSettingsRequest value) => value.writeToBuffer(),
      $0.GetFolderSettingsResponse.fromBuffer);
  static final _$getSettingsFile =
      $grpc.ClientMethod<$0.GetSettingsFileRequest, $0.SettingsFile>(
          '/githeft.v1.Githeft/GetSettingsFile',
          ($0.GetSettingsFileRequest value) => value.writeToBuffer(),
          $0.SettingsFile.fromBuffer);
  static final _$checkSettingsFile =
      $grpc.ClientMethod<$0.CheckSettingsFileRequest, $0.SettingsFile>(
          '/githeft.v1.Githeft/CheckSettingsFile',
          ($0.CheckSettingsFileRequest value) => value.writeToBuffer(),
          $0.SettingsFile.fromBuffer);
  static final _$saveSettingsFile =
      $grpc.ClientMethod<$0.SaveSettingsFileRequest, $0.SettingsFile>(
          '/githeft.v1.Githeft/SaveSettingsFile',
          ($0.SaveSettingsFileRequest value) => value.writeToBuffer(),
          $0.SettingsFile.fromBuffer);
  static final _$listTags =
      $grpc.ClientMethod<$0.ListTagsRequest, $0.ListTagsResponse>(
          '/githeft.v1.Githeft/ListTags',
          ($0.ListTagsRequest value) => value.writeToBuffer(),
          $0.ListTagsResponse.fromBuffer);
  static final _$renameTag =
      $grpc.ClientMethod<$0.RenameTagRequest, $0.RenameTagResponse>(
          '/githeft.v1.Githeft/RenameTag',
          ($0.RenameTagRequest value) => value.writeToBuffer(),
          $0.RenameTagResponse.fromBuffer);
  static final _$deleteTag =
      $grpc.ClientMethod<$0.DeleteTagRequest, $0.DeleteTagResponse>(
          '/githeft.v1.Githeft/DeleteTag',
          ($0.DeleteTagRequest value) => value.writeToBuffer(),
          $0.DeleteTagResponse.fromBuffer);
  static final _$setTagColor =
      $grpc.ClientMethod<$0.SetTagColorRequest, $0.SetTagColorResponse>(
          '/githeft.v1.Githeft/SetTagColor',
          ($0.SetTagColorRequest value) => value.writeToBuffer(),
          $0.SetTagColorResponse.fromBuffer);
  static final _$updateNoteMeta =
      $grpc.ClientMethod<$0.UpdateNoteMetaRequest, $0.Note>(
          '/githeft.v1.Githeft/UpdateNoteMeta',
          ($0.UpdateNoteMetaRequest value) => value.writeToBuffer(),
          $0.Note.fromBuffer);
  static final _$compareNotes =
      $grpc.ClientMethod<$0.CompareNotesRequest, $0.CompareNotesResponse>(
          '/githeft.v1.Githeft/CompareNotes',
          ($0.CompareNotesRequest value) => value.writeToBuffer(),
          $0.CompareNotesResponse.fromBuffer);
  static final _$resolveConflict =
      $grpc.ClientMethod<$0.ResolveConflictRequest, $0.Note>(
          '/githeft.v1.Githeft/ResolveConflict',
          ($0.ResolveConflictRequest value) => value.writeToBuffer(),
          $0.Note.fromBuffer);
  static final _$listTrash =
      $grpc.ClientMethod<$0.ListTrashRequest, $0.ListTrashResponse>(
          '/githeft.v1.Githeft/ListTrash',
          ($0.ListTrashRequest value) => value.writeToBuffer(),
          $0.ListTrashResponse.fromBuffer);
  static final _$restoreTrash =
      $grpc.ClientMethod<$0.RestoreTrashRequest, $0.RestoreTrashResponse>(
          '/githeft.v1.Githeft/RestoreTrash',
          ($0.RestoreTrashRequest value) => value.writeToBuffer(),
          $0.RestoreTrashResponse.fromBuffer);
  static final _$deleteTrash =
      $grpc.ClientMethod<$0.DeleteTrashRequest, $0.DeleteTrashResponse>(
          '/githeft.v1.Githeft/DeleteTrash',
          ($0.DeleteTrashRequest value) => value.writeToBuffer(),
          $0.DeleteTrashResponse.fromBuffer);
  static final _$importKeep =
      $grpc.ClientMethod<$0.ImportKeepRequest, $0.ImportKeepResponse>(
          '/githeft.v1.Githeft/ImportKeep',
          ($0.ImportKeepRequest value) => value.writeToBuffer(),
          $0.ImportKeepResponse.fromBuffer);
  static final _$addAttachment =
      $grpc.ClientMethod<$0.AddAttachmentRequest, $0.AddAttachmentResponse>(
          '/githeft.v1.Githeft/AddAttachment',
          ($0.AddAttachmentRequest value) => value.writeToBuffer(),
          $0.AddAttachmentResponse.fromBuffer);
  static final _$getFile =
      $grpc.ClientMethod<$0.GetFileRequest, $0.GetFileResponse>(
          '/githeft.v1.Githeft/GetFile',
          ($0.GetFileRequest value) => value.writeToBuffer(),
          $0.GetFileResponse.fromBuffer);
  static final _$saveFile =
      $grpc.ClientMethod<$0.SaveFileRequest, $0.SaveFileResponse>(
          '/githeft.v1.Githeft/SaveFile',
          ($0.SaveFileRequest value) => value.writeToBuffer(),
          $0.SaveFileResponse.fromBuffer);
  static final _$exportZip =
      $grpc.ClientMethod<$0.ExportZipRequest, $0.ExportZipResponse>(
          '/githeft.v1.Githeft/ExportZip',
          ($0.ExportZipRequest value) => value.writeToBuffer(),
          $0.ExportZipResponse.fromBuffer);
  static final _$resolveLink =
      $grpc.ClientMethod<$0.ResolveLinkRequest, $0.ResolveLinkResponse>(
          '/githeft.v1.Githeft/ResolveLink',
          ($0.ResolveLinkRequest value) => value.writeToBuffer(),
          $0.ResolveLinkResponse.fromBuffer);
  static final _$getBacklinks =
      $grpc.ClientMethod<$0.GetBacklinksRequest, $0.GetBacklinksResponse>(
          '/githeft.v1.Githeft/GetBacklinks',
          ($0.GetBacklinksRequest value) => value.writeToBuffer(),
          $0.GetBacklinksResponse.fromBuffer);
  static final _$getLinkGraph =
      $grpc.ClientMethod<$0.GetLinkGraphRequest, $0.LinkGraph>(
          '/githeft.v1.Githeft/GetLinkGraph',
          ($0.GetLinkGraphRequest value) => value.writeToBuffer(),
          $0.LinkGraph.fromBuffer);
  static final _$getBrokenLinks =
      $grpc.ClientMethod<$0.GetBrokenLinksRequest, $0.GetBrokenLinksResponse>(
          '/githeft.v1.Githeft/GetBrokenLinks',
          ($0.GetBrokenLinksRequest value) => value.writeToBuffer(),
          $0.GetBrokenLinksResponse.fromBuffer);
  static final _$listLinkTargets =
      $grpc.ClientMethod<$0.ListLinkTargetsRequest, $0.ListLinkTargetsResponse>(
          '/githeft.v1.Githeft/ListLinkTargets',
          ($0.ListLinkTargetsRequest value) => value.writeToBuffer(),
          $0.ListLinkTargetsResponse.fromBuffer);
  static final _$getMarkdownProblems = $grpc.ClientMethod<
          $0.GetMarkdownProblemsRequest, $0.GetMarkdownProblemsResponse>(
      '/githeft.v1.Githeft/GetMarkdownProblems',
      ($0.GetMarkdownProblemsRequest value) => value.writeToBuffer(),
      $0.GetMarkdownProblemsResponse.fromBuffer);
  static final _$checkSpelling =
      $grpc.ClientMethod<$0.CheckSpellingRequest, $0.CheckSpellingResponse>(
          '/githeft.v1.Githeft/CheckSpelling',
          ($0.CheckSpellingRequest value) => value.writeToBuffer(),
          $0.CheckSpellingResponse.fromBuffer);
  static final _$suggestSpelling =
      $grpc.ClientMethod<$0.SuggestSpellingRequest, $0.SuggestSpellingResponse>(
          '/githeft.v1.Githeft/SuggestSpelling',
          ($0.SuggestSpellingRequest value) => value.writeToBuffer(),
          $0.SuggestSpellingResponse.fromBuffer);
  static final _$addWord =
      $grpc.ClientMethod<$0.AddWordRequest, $0.AddWordResponse>(
          '/githeft.v1.Githeft/AddWord',
          ($0.AddWordRequest value) => value.writeToBuffer(),
          $0.AddWordResponse.fromBuffer);
  static final _$listDictionaries = $grpc.ClientMethod<
          $0.ListDictionariesRequest, $0.ListDictionariesResponse>(
      '/githeft.v1.Githeft/ListDictionaries',
      ($0.ListDictionariesRequest value) => value.writeToBuffer(),
      $0.ListDictionariesResponse.fromBuffer);
  static final _$installDictionary =
      $grpc.ClientMethod<$0.InstallDictionaryRequest, $0.Dictionary>(
          '/githeft.v1.Githeft/InstallDictionary',
          ($0.InstallDictionaryRequest value) => value.writeToBuffer(),
          $0.Dictionary.fromBuffer);
  static final _$removeDictionary = $grpc.ClientMethod<
          $0.RemoveDictionaryRequest, $0.RemoveDictionaryResponse>(
      '/githeft.v1.Githeft/RemoveDictionary',
      ($0.RemoveDictionaryRequest value) => value.writeToBuffer(),
      $0.RemoveDictionaryResponse.fromBuffer);
  static final _$getLinkPreview =
      $grpc.ClientMethod<$0.GetLinkPreviewRequest, $0.LinkPreview>(
          '/githeft.v1.Githeft/GetLinkPreview',
          ($0.GetLinkPreviewRequest value) => value.writeToBuffer(),
          $0.LinkPreview.fromBuffer);
  static final _$takeShare =
      $grpc.ClientMethod<$0.TakeShareRequest, $0.TakeShareResponse>(
          '/githeft.v1.Githeft/TakeShare',
          ($0.TakeShareRequest value) => value.writeToBuffer(),
          $0.TakeShareResponse.fromBuffer);
  static final _$hostInfo =
      $grpc.ClientMethod<$0.HostInfoRequest, $0.HostInfoResponse>(
          '/githeft.v1.Githeft/HostInfo',
          ($0.HostInfoRequest value) => value.writeToBuffer(),
          $0.HostInfoResponse.fromBuffer);
  static final _$hostLoginStart =
      $grpc.ClientMethod<$0.HostLoginStartRequest, $0.HostLoginStartResponse>(
          '/githeft.v1.Githeft/HostLoginStart',
          ($0.HostLoginStartRequest value) => value.writeToBuffer(),
          $0.HostLoginStartResponse.fromBuffer);
  static final _$hostLoginPoll =
      $grpc.ClientMethod<$0.HostLoginPollRequest, $0.HostLoginPollResponse>(
          '/githeft.v1.Githeft/HostLoginPoll',
          ($0.HostLoginPollRequest value) => value.writeToBuffer(),
          $0.HostLoginPollResponse.fromBuffer);
  static final _$hostListRepos =
      $grpc.ClientMethod<$0.HostListReposRequest, $0.HostListReposResponse>(
          '/githeft.v1.Githeft/HostListRepos',
          ($0.HostListReposRequest value) => value.writeToBuffer(),
          $0.HostListReposResponse.fromBuffer);
  static final _$hostCreateRepo =
      $grpc.ClientMethod<$0.HostCreateRepoRequest, $0.HostRepo>(
          '/githeft.v1.Githeft/HostCreateRepo',
          ($0.HostCreateRepoRequest value) => value.writeToBuffer(),
          $0.HostRepo.fromBuffer);
  static final _$hostAddDeployKey = $grpc.ClientMethod<
          $0.HostAddDeployKeyRequest, $0.HostAddDeployKeyResponse>(
      '/githeft.v1.Githeft/HostAddDeployKey',
      ($0.HostAddDeployKeyRequest value) => value.writeToBuffer(),
      $0.HostAddDeployKeyResponse.fromBuffer);
  static final _$sync = $grpc.ClientMethod<$0.SyncRequest, $0.SyncStatus>(
      '/githeft.v1.Githeft/Sync',
      ($0.SyncRequest value) => value.writeToBuffer(),
      $0.SyncStatus.fromBuffer);
  static final _$getSyncStatus =
      $grpc.ClientMethod<$0.GetSyncStatusRequest, $0.SyncStatus>(
          '/githeft.v1.Githeft/GetSyncStatus',
          ($0.GetSyncStatusRequest value) => value.writeToBuffer(),
          $0.SyncStatus.fromBuffer);
  static final _$getSyncPreview =
      $grpc.ClientMethod<$0.GetSyncPreviewRequest, $0.SyncPreview>(
          '/githeft.v1.Githeft/GetSyncPreview',
          ($0.GetSyncPreviewRequest value) => value.writeToBuffer(),
          $0.SyncPreview.fromBuffer);
  static final _$syncAll =
      $grpc.ClientMethod<$0.SyncAllRequest, $0.SyncAllResponse>(
          '/githeft.v1.Githeft/SyncAll',
          ($0.SyncAllRequest value) => value.writeToBuffer(),
          $0.SyncAllResponse.fromBuffer);
  static final _$getStorage =
      $grpc.ClientMethod<$0.GetStorageRequest, $0.NotebookStorage>(
          '/githeft.v1.Githeft/GetStorage',
          ($0.GetStorageRequest value) => value.writeToBuffer(),
          $0.NotebookStorage.fromBuffer);
  static final _$compactNotebook =
      $grpc.ClientMethod<$0.CompactNotebookRequest, $0.NotebookStorage>(
          '/githeft.v1.Githeft/CompactNotebook',
          ($0.CompactNotebookRequest value) => value.writeToBuffer(),
          $0.NotebookStorage.fromBuffer);
  static final _$exportSettings =
      $grpc.ClientMethod<$0.ExportSettingsRequest, $0.ExportSettingsResponse>(
          '/githeft.v1.Githeft/ExportSettings',
          ($0.ExportSettingsRequest value) => value.writeToBuffer(),
          $0.ExportSettingsResponse.fromBuffer);
  static final _$importSettings =
      $grpc.ClientMethod<$0.ImportSettingsRequest, $0.ImportSettingsResponse>(
          '/githeft.v1.Githeft/ImportSettings',
          ($0.ImportSettingsRequest value) => value.writeToBuffer(),
          $0.ImportSettingsResponse.fromBuffer);
  static final _$listCommits =
      $grpc.ClientMethod<$0.ListCommitsRequest, $0.ListCommitsResponse>(
          '/githeft.v1.Githeft/ListCommits',
          ($0.ListCommitsRequest value) => value.writeToBuffer(),
          $0.ListCommitsResponse.fromBuffer);
  static final _$fetchHistory =
      $grpc.ClientMethod<$0.FetchHistoryRequest, $0.FetchHistoryResponse>(
          '/githeft.v1.Githeft/FetchHistory',
          ($0.FetchHistoryRequest value) => value.writeToBuffer(),
          $0.FetchHistoryResponse.fromBuffer);
  static final _$getCommit =
      $grpc.ClientMethod<$0.GetCommitRequest, $0.GetCommitResponse>(
          '/githeft.v1.Githeft/GetCommit',
          ($0.GetCommitRequest value) => value.writeToBuffer(),
          $0.GetCommitResponse.fromBuffer);
  static final _$getFileDiff =
      $grpc.ClientMethod<$0.GetFileDiffRequest, $0.GetFileDiffResponse>(
          '/githeft.v1.Githeft/GetFileDiff',
          ($0.GetFileDiffRequest value) => value.writeToBuffer(),
          $0.GetFileDiffResponse.fromBuffer);
  static final _$searchHistory =
      $grpc.ClientMethod<$0.SearchHistoryRequest, $0.SearchHistoryResponse>(
          '/githeft.v1.Githeft/SearchHistory',
          ($0.SearchHistoryRequest value) => value.writeToBuffer(),
          $0.SearchHistoryResponse.fromBuffer);
  static final _$compareVersions =
      $grpc.ClientMethod<$0.CompareVersionsRequest, $0.CompareVersionsResponse>(
          '/githeft.v1.Githeft/CompareVersions',
          ($0.CompareVersionsRequest value) => value.writeToBuffer(),
          $0.CompareVersionsResponse.fromBuffer);
  static final _$checkout =
      $grpc.ClientMethod<$0.CheckoutRequest, $0.CheckoutResponse>(
          '/githeft.v1.Githeft/Checkout',
          ($0.CheckoutRequest value) => value.writeToBuffer(),
          $0.CheckoutResponse.fromBuffer);
  static final _$restore =
      $grpc.ClientMethod<$0.RestoreRequest, $0.RestoreResponse>(
          '/githeft.v1.Githeft/Restore',
          ($0.RestoreRequest value) => value.writeToBuffer(),
          $0.RestoreResponse.fromBuffer);
  static final _$revertCommit =
      $grpc.ClientMethod<$0.RevertCommitRequest, $0.RevertCommitResponse>(
          '/githeft.v1.Githeft/RevertCommit',
          ($0.RevertCommitRequest value) => value.writeToBuffer(),
          $0.RevertCommitResponse.fromBuffer);
  static final _$blame = $grpc.ClientMethod<$0.BlameRequest, $0.BlameResponse>(
      '/githeft.v1.Githeft/Blame',
      ($0.BlameRequest value) => value.writeToBuffer(),
      $0.BlameResponse.fromBuffer);
  static final _$listBranches =
      $grpc.ClientMethod<$0.ListBranchesRequest, $0.ListBranchesResponse>(
          '/githeft.v1.Githeft/ListBranches',
          ($0.ListBranchesRequest value) => value.writeToBuffer(),
          $0.ListBranchesResponse.fromBuffer);
  static final _$switchBranch =
      $grpc.ClientMethod<$0.SwitchBranchRequest, $0.SwitchBranchResponse>(
          '/githeft.v1.Githeft/SwitchBranch',
          ($0.SwitchBranchRequest value) => value.writeToBuffer(),
          $0.SwitchBranchResponse.fromBuffer);
  static final _$mergeBranch =
      $grpc.ClientMethod<$0.MergeBranchRequest, $0.MergeBranchResponse>(
          '/githeft.v1.Githeft/MergeBranch',
          ($0.MergeBranchRequest value) => value.writeToBuffer(),
          $0.MergeBranchResponse.fromBuffer);
  static final _$renameBranch =
      $grpc.ClientMethod<$0.RenameBranchRequest, $0.RenameBranchResponse>(
          '/githeft.v1.Githeft/RenameBranch',
          ($0.RenameBranchRequest value) => value.writeToBuffer(),
          $0.RenameBranchResponse.fromBuffer);
  static final _$deleteBranch =
      $grpc.ClientMethod<$0.DeleteBranchRequest, $0.DeleteBranchResponse>(
          '/githeft.v1.Githeft/DeleteBranch',
          ($0.DeleteBranchRequest value) => value.writeToBuffer(),
          $0.DeleteBranchResponse.fromBuffer);
}

@$pb.GrpcServiceName('githeft.v1.Githeft')
abstract class GitheftServiceBase extends $grpc.Service {
  $core.String get $name => 'githeft.v1.Githeft';

  GitheftServiceBase() {
    $addMethod(
        $grpc.ServiceMethod<$0.ListNotebooksRequest, $0.ListNotebooksResponse>(
            'ListNotebooks',
            listNotebooks_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListNotebooksRequest.fromBuffer(value),
            ($0.ListNotebooksResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateNotebookRequest, $0.Notebook>(
        'CreateNotebook',
        createNotebook_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CreateNotebookRequest.fromBuffer(value),
        ($0.Notebook value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateNotebookRequest, $0.Notebook>(
        'UpdateNotebook',
        updateNotebook_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.UpdateNotebookRequest.fromBuffer(value),
        ($0.Notebook value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DeleteNotebookRequest,
            $0.DeleteNotebookResponse>(
        'DeleteNotebook',
        deleteNotebook_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.DeleteNotebookRequest.fromBuffer(value),
        ($0.DeleteNotebookResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GenerateSshKeyRequest, $0.SshKey>(
        'GenerateSshKey',
        generateSshKey_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GenerateSshKeyRequest.fromBuffer(value),
        ($0.SshKey value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ImportSshKeyRequest, $0.SshKey>(
        'ImportSshKey',
        importSshKey_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ImportSshKeyRequest.fromBuffer(value),
        ($0.SshKey value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetSshKeyRequest, $0.SshKey>(
        'GetSshKey',
        getSshKey_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetSshKeyRequest.fromBuffer(value),
        ($0.SshKey value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ListSshKeysRequest, $0.ListSshKeysResponse>(
            'ListSshKeys',
            listSshKeys_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListSshKeysRequest.fromBuffer(value),
            ($0.ListSshKeysResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RenameSshKeyRequest, $0.SshKey>(
        'RenameSshKey',
        renameSshKey_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RenameSshKeyRequest.fromBuffer(value),
        ($0.SshKey value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.DeleteSshKeyRequest, $0.DeleteSshKeyResponse>(
            'DeleteSshKey',
            deleteSshKey_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.DeleteSshKeyRequest.fromBuffer(value),
            ($0.DeleteSshKeyResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ListHostKeysRequest, $0.ListHostKeysResponse>(
            'ListHostKeys',
            listHostKeys_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListHostKeysRequest.fromBuffer(value),
            ($0.ListHostKeysResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TestRemoteRequest, $0.TestRemoteResponse>(
        'TestRemote',
        testRemote_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.TestRemoteRequest.fromBuffer(value),
        ($0.TestRemoteResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ForgetHostKeyRequest, $0.ForgetHostKeyResponse>(
            'ForgetHostKey',
            forgetHostKey_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ForgetHostKeyRequest.fromBuffer(value),
            ($0.ForgetHostKeyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListNotesRequest, $0.ListNotesResponse>(
        'ListNotes',
        listNotes_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ListNotesRequest.fromBuffer(value),
        ($0.ListNotesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetNoteRequest, $0.Note>(
        'GetNote',
        getNote_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetNoteRequest.fromBuffer(value),
        ($0.Note value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SaveNoteRequest, $0.SaveNoteResponse>(
        'SaveNote',
        saveNote_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SaveNoteRequest.fromBuffer(value),
        ($0.SaveNoteResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RenameNoteRequest, $0.RenameNoteResponse>(
        'RenameNote',
        renameNote_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RenameNoteRequest.fromBuffer(value),
        ($0.RenameNoteResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DeleteNoteRequest, $0.DeleteNoteResponse>(
        'DeleteNote',
        deleteNote_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.DeleteNoteRequest.fromBuffer(value),
        ($0.DeleteNoteResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.MoveNotesRequest, $0.MoveNotesResponse>(
        'MoveNotes',
        moveNotes_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.MoveNotesRequest.fromBuffer(value),
        ($0.MoveNotesResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CreateFolderRequest, $0.CreateFolderResponse>(
            'CreateFolder',
            createFolder_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CreateFolderRequest.fromBuffer(value),
            ($0.CreateFolderResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.RenameFolderRequest, $0.RenameFolderResponse>(
            'RenameFolder',
            renameFolder_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.RenameFolderRequest.fromBuffer(value),
            ($0.RenameFolderResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.DeleteFolderRequest, $0.DeleteFolderResponse>(
            'DeleteFolder',
            deleteFolder_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.DeleteFolderRequest.fromBuffer(value),
            ($0.DeleteFolderResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetFolderSettingsRequest,
            $0.GetFolderSettingsResponse>(
        'GetFolderSettings',
        getFolderSettings_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetFolderSettingsRequest.fromBuffer(value),
        ($0.GetFolderSettingsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetFolderSettingsRequest,
            $0.GetFolderSettingsResponse>(
        'SetFolderSettings',
        setFolderSettings_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SetFolderSettingsRequest.fromBuffer(value),
        ($0.GetFolderSettingsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetSettingsFileRequest, $0.SettingsFile>(
        'GetSettingsFile',
        getSettingsFile_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetSettingsFileRequest.fromBuffer(value),
        ($0.SettingsFile value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CheckSettingsFileRequest, $0.SettingsFile>(
            'CheckSettingsFile',
            checkSettingsFile_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CheckSettingsFileRequest.fromBuffer(value),
            ($0.SettingsFile value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SaveSettingsFileRequest, $0.SettingsFile>(
        'SaveSettingsFile',
        saveSettingsFile_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SaveSettingsFileRequest.fromBuffer(value),
        ($0.SettingsFile value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListTagsRequest, $0.ListTagsResponse>(
        'ListTags',
        listTags_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ListTagsRequest.fromBuffer(value),
        ($0.ListTagsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RenameTagRequest, $0.RenameTagResponse>(
        'RenameTag',
        renameTag_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RenameTagRequest.fromBuffer(value),
        ($0.RenameTagResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DeleteTagRequest, $0.DeleteTagResponse>(
        'DeleteTag',
        deleteTag_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.DeleteTagRequest.fromBuffer(value),
        ($0.DeleteTagResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.SetTagColorRequest, $0.SetTagColorResponse>(
            'SetTagColor',
            setTagColor_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.SetTagColorRequest.fromBuffer(value),
            ($0.SetTagColorResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateNoteMetaRequest, $0.Note>(
        'UpdateNoteMeta',
        updateNoteMeta_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.UpdateNoteMetaRequest.fromBuffer(value),
        ($0.Note value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CompareNotesRequest, $0.CompareNotesResponse>(
            'CompareNotes',
            compareNotes_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CompareNotesRequest.fromBuffer(value),
            ($0.CompareNotesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ResolveConflictRequest, $0.Note>(
        'ResolveConflict',
        resolveConflict_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ResolveConflictRequest.fromBuffer(value),
        ($0.Note value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListTrashRequest, $0.ListTrashResponse>(
        'ListTrash',
        listTrash_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ListTrashRequest.fromBuffer(value),
        ($0.ListTrashResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.RestoreTrashRequest, $0.RestoreTrashResponse>(
            'RestoreTrash',
            restoreTrash_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.RestoreTrashRequest.fromBuffer(value),
            ($0.RestoreTrashResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.DeleteTrashRequest, $0.DeleteTrashResponse>(
            'DeleteTrash',
            deleteTrash_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.DeleteTrashRequest.fromBuffer(value),
            ($0.DeleteTrashResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ImportKeepRequest, $0.ImportKeepResponse>(
        'ImportKeep',
        importKeep_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ImportKeepRequest.fromBuffer(value),
        ($0.ImportKeepResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.AddAttachmentRequest, $0.AddAttachmentResponse>(
            'AddAttachment',
            addAttachment_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.AddAttachmentRequest.fromBuffer(value),
            ($0.AddAttachmentResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetFileRequest, $0.GetFileResponse>(
        'GetFile',
        getFile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetFileRequest.fromBuffer(value),
        ($0.GetFileResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SaveFileRequest, $0.SaveFileResponse>(
        'SaveFile',
        saveFile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SaveFileRequest.fromBuffer(value),
        ($0.SaveFileResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ExportZipRequest, $0.ExportZipResponse>(
        'ExportZip',
        exportZip_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ExportZipRequest.fromBuffer(value),
        ($0.ExportZipResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ResolveLinkRequest, $0.ResolveLinkResponse>(
            'ResolveLink',
            resolveLink_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ResolveLinkRequest.fromBuffer(value),
            ($0.ResolveLinkResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetBacklinksRequest, $0.GetBacklinksResponse>(
            'GetBacklinks',
            getBacklinks_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetBacklinksRequest.fromBuffer(value),
            ($0.GetBacklinksResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetLinkGraphRequest, $0.LinkGraph>(
        'GetLinkGraph',
        getLinkGraph_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetLinkGraphRequest.fromBuffer(value),
        ($0.LinkGraph value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetBrokenLinksRequest,
            $0.GetBrokenLinksResponse>(
        'GetBrokenLinks',
        getBrokenLinks_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetBrokenLinksRequest.fromBuffer(value),
        ($0.GetBrokenLinksResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListLinkTargetsRequest,
            $0.ListLinkTargetsResponse>(
        'ListLinkTargets',
        listLinkTargets_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListLinkTargetsRequest.fromBuffer(value),
        ($0.ListLinkTargetsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetMarkdownProblemsRequest,
            $0.GetMarkdownProblemsResponse>(
        'GetMarkdownProblems',
        getMarkdownProblems_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetMarkdownProblemsRequest.fromBuffer(value),
        ($0.GetMarkdownProblemsResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CheckSpellingRequest, $0.CheckSpellingResponse>(
            'CheckSpelling',
            checkSpelling_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CheckSpellingRequest.fromBuffer(value),
            ($0.CheckSpellingResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SuggestSpellingRequest,
            $0.SuggestSpellingResponse>(
        'SuggestSpelling',
        suggestSpelling_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SuggestSpellingRequest.fromBuffer(value),
        ($0.SuggestSpellingResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.AddWordRequest, $0.AddWordResponse>(
        'AddWord',
        addWord_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.AddWordRequest.fromBuffer(value),
        ($0.AddWordResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListDictionariesRequest,
            $0.ListDictionariesResponse>(
        'ListDictionaries',
        listDictionaries_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListDictionariesRequest.fromBuffer(value),
        ($0.ListDictionariesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.InstallDictionaryRequest, $0.Dictionary>(
        'InstallDictionary',
        installDictionary_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.InstallDictionaryRequest.fromBuffer(value),
        ($0.Dictionary value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RemoveDictionaryRequest,
            $0.RemoveDictionaryResponse>(
        'RemoveDictionary',
        removeDictionary_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RemoveDictionaryRequest.fromBuffer(value),
        ($0.RemoveDictionaryResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetLinkPreviewRequest, $0.LinkPreview>(
        'GetLinkPreview',
        getLinkPreview_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetLinkPreviewRequest.fromBuffer(value),
        ($0.LinkPreview value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TakeShareRequest, $0.TakeShareResponse>(
        'TakeShare',
        takeShare_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.TakeShareRequest.fromBuffer(value),
        ($0.TakeShareResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.HostInfoRequest, $0.HostInfoResponse>(
        'HostInfo',
        hostInfo_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.HostInfoRequest.fromBuffer(value),
        ($0.HostInfoResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.HostLoginStartRequest,
            $0.HostLoginStartResponse>(
        'HostLoginStart',
        hostLoginStart_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.HostLoginStartRequest.fromBuffer(value),
        ($0.HostLoginStartResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.HostLoginPollRequest, $0.HostLoginPollResponse>(
            'HostLoginPoll',
            hostLoginPoll_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.HostLoginPollRequest.fromBuffer(value),
            ($0.HostLoginPollResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.HostListReposRequest, $0.HostListReposResponse>(
            'HostListRepos',
            hostListRepos_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.HostListReposRequest.fromBuffer(value),
            ($0.HostListReposResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.HostCreateRepoRequest, $0.HostRepo>(
        'HostCreateRepo',
        hostCreateRepo_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.HostCreateRepoRequest.fromBuffer(value),
        ($0.HostRepo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.HostAddDeployKeyRequest,
            $0.HostAddDeployKeyResponse>(
        'HostAddDeployKey',
        hostAddDeployKey_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.HostAddDeployKeyRequest.fromBuffer(value),
        ($0.HostAddDeployKeyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SyncRequest, $0.SyncStatus>(
        'Sync',
        sync_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SyncRequest.fromBuffer(value),
        ($0.SyncStatus value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetSyncStatusRequest, $0.SyncStatus>(
        'GetSyncStatus',
        getSyncStatus_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetSyncStatusRequest.fromBuffer(value),
        ($0.SyncStatus value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetSyncPreviewRequest, $0.SyncPreview>(
        'GetSyncPreview',
        getSyncPreview_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetSyncPreviewRequest.fromBuffer(value),
        ($0.SyncPreview value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SyncAllRequest, $0.SyncAllResponse>(
        'SyncAll',
        syncAll_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SyncAllRequest.fromBuffer(value),
        ($0.SyncAllResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetStorageRequest, $0.NotebookStorage>(
        'GetStorage',
        getStorage_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetStorageRequest.fromBuffer(value),
        ($0.NotebookStorage value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CompactNotebookRequest, $0.NotebookStorage>(
            'CompactNotebook',
            compactNotebook_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CompactNotebookRequest.fromBuffer(value),
            ($0.NotebookStorage value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ExportSettingsRequest,
            $0.ExportSettingsResponse>(
        'ExportSettings',
        exportSettings_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ExportSettingsRequest.fromBuffer(value),
        ($0.ExportSettingsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ImportSettingsRequest,
            $0.ImportSettingsResponse>(
        'ImportSettings',
        importSettings_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ImportSettingsRequest.fromBuffer(value),
        ($0.ImportSettingsResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ListCommitsRequest, $0.ListCommitsResponse>(
            'ListCommits',
            listCommits_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListCommitsRequest.fromBuffer(value),
            ($0.ListCommitsResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.FetchHistoryRequest, $0.FetchHistoryResponse>(
            'FetchHistory',
            fetchHistory_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.FetchHistoryRequest.fromBuffer(value),
            ($0.FetchHistoryResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetCommitRequest, $0.GetCommitResponse>(
        'GetCommit',
        getCommit_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetCommitRequest.fromBuffer(value),
        ($0.GetCommitResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetFileDiffRequest, $0.GetFileDiffResponse>(
            'GetFileDiff',
            getFileDiff_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetFileDiffRequest.fromBuffer(value),
            ($0.GetFileDiffResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.SearchHistoryRequest, $0.SearchHistoryResponse>(
            'SearchHistory',
            searchHistory_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.SearchHistoryRequest.fromBuffer(value),
            ($0.SearchHistoryResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CompareVersionsRequest,
            $0.CompareVersionsResponse>(
        'CompareVersions',
        compareVersions_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CompareVersionsRequest.fromBuffer(value),
        ($0.CompareVersionsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CheckoutRequest, $0.CheckoutResponse>(
        'Checkout',
        checkout_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.CheckoutRequest.fromBuffer(value),
        ($0.CheckoutResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RestoreRequest, $0.RestoreResponse>(
        'Restore',
        restore_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RestoreRequest.fromBuffer(value),
        ($0.RestoreResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.RevertCommitRequest, $0.RevertCommitResponse>(
            'RevertCommit',
            revertCommit_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.RevertCommitRequest.fromBuffer(value),
            ($0.RevertCommitResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.BlameRequest, $0.BlameResponse>(
        'Blame',
        blame_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.BlameRequest.fromBuffer(value),
        ($0.BlameResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ListBranchesRequest, $0.ListBranchesResponse>(
            'ListBranches',
            listBranches_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListBranchesRequest.fromBuffer(value),
            ($0.ListBranchesResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.SwitchBranchRequest, $0.SwitchBranchResponse>(
            'SwitchBranch',
            switchBranch_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.SwitchBranchRequest.fromBuffer(value),
            ($0.SwitchBranchResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.MergeBranchRequest, $0.MergeBranchResponse>(
            'MergeBranch',
            mergeBranch_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.MergeBranchRequest.fromBuffer(value),
            ($0.MergeBranchResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.RenameBranchRequest, $0.RenameBranchResponse>(
            'RenameBranch',
            renameBranch_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.RenameBranchRequest.fromBuffer(value),
            ($0.RenameBranchResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.DeleteBranchRequest, $0.DeleteBranchResponse>(
            'DeleteBranch',
            deleteBranch_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.DeleteBranchRequest.fromBuffer(value),
            ($0.DeleteBranchResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.ListNotebooksResponse> listNotebooks_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListNotebooksRequest> $request) async {
    return listNotebooks($call, await $request);
  }

  $async.Future<$0.ListNotebooksResponse> listNotebooks(
      $grpc.ServiceCall call, $0.ListNotebooksRequest request);

  $async.Future<$0.Notebook> createNotebook_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CreateNotebookRequest> $request) async {
    return createNotebook($call, await $request);
  }

  $async.Future<$0.Notebook> createNotebook(
      $grpc.ServiceCall call, $0.CreateNotebookRequest request);

  $async.Future<$0.Notebook> updateNotebook_Pre($grpc.ServiceCall $call,
      $async.Future<$0.UpdateNotebookRequest> $request) async {
    return updateNotebook($call, await $request);
  }

  $async.Future<$0.Notebook> updateNotebook(
      $grpc.ServiceCall call, $0.UpdateNotebookRequest request);

  $async.Future<$0.DeleteNotebookResponse> deleteNotebook_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteNotebookRequest> $request) async {
    return deleteNotebook($call, await $request);
  }

  $async.Future<$0.DeleteNotebookResponse> deleteNotebook(
      $grpc.ServiceCall call, $0.DeleteNotebookRequest request);

  $async.Future<$0.SshKey> generateSshKey_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GenerateSshKeyRequest> $request) async {
    return generateSshKey($call, await $request);
  }

  $async.Future<$0.SshKey> generateSshKey(
      $grpc.ServiceCall call, $0.GenerateSshKeyRequest request);

  $async.Future<$0.SshKey> importSshKey_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ImportSshKeyRequest> $request) async {
    return importSshKey($call, await $request);
  }

  $async.Future<$0.SshKey> importSshKey(
      $grpc.ServiceCall call, $0.ImportSshKeyRequest request);

  $async.Future<$0.SshKey> getSshKey_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetSshKeyRequest> $request) async {
    return getSshKey($call, await $request);
  }

  $async.Future<$0.SshKey> getSshKey(
      $grpc.ServiceCall call, $0.GetSshKeyRequest request);

  $async.Future<$0.ListSshKeysResponse> listSshKeys_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListSshKeysRequest> $request) async {
    return listSshKeys($call, await $request);
  }

  $async.Future<$0.ListSshKeysResponse> listSshKeys(
      $grpc.ServiceCall call, $0.ListSshKeysRequest request);

  $async.Future<$0.SshKey> renameSshKey_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RenameSshKeyRequest> $request) async {
    return renameSshKey($call, await $request);
  }

  $async.Future<$0.SshKey> renameSshKey(
      $grpc.ServiceCall call, $0.RenameSshKeyRequest request);

  $async.Future<$0.DeleteSshKeyResponse> deleteSshKey_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteSshKeyRequest> $request) async {
    return deleteSshKey($call, await $request);
  }

  $async.Future<$0.DeleteSshKeyResponse> deleteSshKey(
      $grpc.ServiceCall call, $0.DeleteSshKeyRequest request);

  $async.Future<$0.ListHostKeysResponse> listHostKeys_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListHostKeysRequest> $request) async {
    return listHostKeys($call, await $request);
  }

  $async.Future<$0.ListHostKeysResponse> listHostKeys(
      $grpc.ServiceCall call, $0.ListHostKeysRequest request);

  $async.Future<$0.TestRemoteResponse> testRemote_Pre($grpc.ServiceCall $call,
      $async.Future<$0.TestRemoteRequest> $request) async {
    return testRemote($call, await $request);
  }

  $async.Future<$0.TestRemoteResponse> testRemote(
      $grpc.ServiceCall call, $0.TestRemoteRequest request);

  $async.Future<$0.ForgetHostKeyResponse> forgetHostKey_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ForgetHostKeyRequest> $request) async {
    return forgetHostKey($call, await $request);
  }

  $async.Future<$0.ForgetHostKeyResponse> forgetHostKey(
      $grpc.ServiceCall call, $0.ForgetHostKeyRequest request);

  $async.Future<$0.ListNotesResponse> listNotes_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListNotesRequest> $request) async {
    return listNotes($call, await $request);
  }

  $async.Future<$0.ListNotesResponse> listNotes(
      $grpc.ServiceCall call, $0.ListNotesRequest request);

  $async.Future<$0.Note> getNote_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetNoteRequest> $request) async {
    return getNote($call, await $request);
  }

  $async.Future<$0.Note> getNote(
      $grpc.ServiceCall call, $0.GetNoteRequest request);

  $async.Future<$0.SaveNoteResponse> saveNote_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SaveNoteRequest> $request) async {
    return saveNote($call, await $request);
  }

  $async.Future<$0.SaveNoteResponse> saveNote(
      $grpc.ServiceCall call, $0.SaveNoteRequest request);

  $async.Future<$0.RenameNoteResponse> renameNote_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RenameNoteRequest> $request) async {
    return renameNote($call, await $request);
  }

  $async.Future<$0.RenameNoteResponse> renameNote(
      $grpc.ServiceCall call, $0.RenameNoteRequest request);

  $async.Future<$0.DeleteNoteResponse> deleteNote_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DeleteNoteRequest> $request) async {
    return deleteNote($call, await $request);
  }

  $async.Future<$0.DeleteNoteResponse> deleteNote(
      $grpc.ServiceCall call, $0.DeleteNoteRequest request);

  $async.Future<$0.MoveNotesResponse> moveNotes_Pre($grpc.ServiceCall $call,
      $async.Future<$0.MoveNotesRequest> $request) async {
    return moveNotes($call, await $request);
  }

  $async.Future<$0.MoveNotesResponse> moveNotes(
      $grpc.ServiceCall call, $0.MoveNotesRequest request);

  $async.Future<$0.CreateFolderResponse> createFolder_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CreateFolderRequest> $request) async {
    return createFolder($call, await $request);
  }

  $async.Future<$0.CreateFolderResponse> createFolder(
      $grpc.ServiceCall call, $0.CreateFolderRequest request);

  $async.Future<$0.RenameFolderResponse> renameFolder_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RenameFolderRequest> $request) async {
    return renameFolder($call, await $request);
  }

  $async.Future<$0.RenameFolderResponse> renameFolder(
      $grpc.ServiceCall call, $0.RenameFolderRequest request);

  $async.Future<$0.DeleteFolderResponse> deleteFolder_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteFolderRequest> $request) async {
    return deleteFolder($call, await $request);
  }

  $async.Future<$0.DeleteFolderResponse> deleteFolder(
      $grpc.ServiceCall call, $0.DeleteFolderRequest request);

  $async.Future<$0.GetFolderSettingsResponse> getFolderSettings_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetFolderSettingsRequest> $request) async {
    return getFolderSettings($call, await $request);
  }

  $async.Future<$0.GetFolderSettingsResponse> getFolderSettings(
      $grpc.ServiceCall call, $0.GetFolderSettingsRequest request);

  $async.Future<$0.GetFolderSettingsResponse> setFolderSettings_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SetFolderSettingsRequest> $request) async {
    return setFolderSettings($call, await $request);
  }

  $async.Future<$0.GetFolderSettingsResponse> setFolderSettings(
      $grpc.ServiceCall call, $0.SetFolderSettingsRequest request);

  $async.Future<$0.SettingsFile> getSettingsFile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetSettingsFileRequest> $request) async {
    return getSettingsFile($call, await $request);
  }

  $async.Future<$0.SettingsFile> getSettingsFile(
      $grpc.ServiceCall call, $0.GetSettingsFileRequest request);

  $async.Future<$0.SettingsFile> checkSettingsFile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CheckSettingsFileRequest> $request) async {
    return checkSettingsFile($call, await $request);
  }

  $async.Future<$0.SettingsFile> checkSettingsFile(
      $grpc.ServiceCall call, $0.CheckSettingsFileRequest request);

  $async.Future<$0.SettingsFile> saveSettingsFile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SaveSettingsFileRequest> $request) async {
    return saveSettingsFile($call, await $request);
  }

  $async.Future<$0.SettingsFile> saveSettingsFile(
      $grpc.ServiceCall call, $0.SaveSettingsFileRequest request);

  $async.Future<$0.ListTagsResponse> listTags_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListTagsRequest> $request) async {
    return listTags($call, await $request);
  }

  $async.Future<$0.ListTagsResponse> listTags(
      $grpc.ServiceCall call, $0.ListTagsRequest request);

  $async.Future<$0.RenameTagResponse> renameTag_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RenameTagRequest> $request) async {
    return renameTag($call, await $request);
  }

  $async.Future<$0.RenameTagResponse> renameTag(
      $grpc.ServiceCall call, $0.RenameTagRequest request);

  $async.Future<$0.DeleteTagResponse> deleteTag_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DeleteTagRequest> $request) async {
    return deleteTag($call, await $request);
  }

  $async.Future<$0.DeleteTagResponse> deleteTag(
      $grpc.ServiceCall call, $0.DeleteTagRequest request);

  $async.Future<$0.SetTagColorResponse> setTagColor_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SetTagColorRequest> $request) async {
    return setTagColor($call, await $request);
  }

  $async.Future<$0.SetTagColorResponse> setTagColor(
      $grpc.ServiceCall call, $0.SetTagColorRequest request);

  $async.Future<$0.Note> updateNoteMeta_Pre($grpc.ServiceCall $call,
      $async.Future<$0.UpdateNoteMetaRequest> $request) async {
    return updateNoteMeta($call, await $request);
  }

  $async.Future<$0.Note> updateNoteMeta(
      $grpc.ServiceCall call, $0.UpdateNoteMetaRequest request);

  $async.Future<$0.CompareNotesResponse> compareNotes_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CompareNotesRequest> $request) async {
    return compareNotes($call, await $request);
  }

  $async.Future<$0.CompareNotesResponse> compareNotes(
      $grpc.ServiceCall call, $0.CompareNotesRequest request);

  $async.Future<$0.Note> resolveConflict_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ResolveConflictRequest> $request) async {
    return resolveConflict($call, await $request);
  }

  $async.Future<$0.Note> resolveConflict(
      $grpc.ServiceCall call, $0.ResolveConflictRequest request);

  $async.Future<$0.ListTrashResponse> listTrash_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListTrashRequest> $request) async {
    return listTrash($call, await $request);
  }

  $async.Future<$0.ListTrashResponse> listTrash(
      $grpc.ServiceCall call, $0.ListTrashRequest request);

  $async.Future<$0.RestoreTrashResponse> restoreTrash_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RestoreTrashRequest> $request) async {
    return restoreTrash($call, await $request);
  }

  $async.Future<$0.RestoreTrashResponse> restoreTrash(
      $grpc.ServiceCall call, $0.RestoreTrashRequest request);

  $async.Future<$0.DeleteTrashResponse> deleteTrash_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DeleteTrashRequest> $request) async {
    return deleteTrash($call, await $request);
  }

  $async.Future<$0.DeleteTrashResponse> deleteTrash(
      $grpc.ServiceCall call, $0.DeleteTrashRequest request);

  $async.Future<$0.ImportKeepResponse> importKeep_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ImportKeepRequest> $request) async {
    return importKeep($call, await $request);
  }

  $async.Future<$0.ImportKeepResponse> importKeep(
      $grpc.ServiceCall call, $0.ImportKeepRequest request);

  $async.Future<$0.AddAttachmentResponse> addAttachment_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.AddAttachmentRequest> $request) async {
    return addAttachment($call, await $request);
  }

  $async.Future<$0.AddAttachmentResponse> addAttachment(
      $grpc.ServiceCall call, $0.AddAttachmentRequest request);

  $async.Future<$0.GetFileResponse> getFile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetFileRequest> $request) async {
    return getFile($call, await $request);
  }

  $async.Future<$0.GetFileResponse> getFile(
      $grpc.ServiceCall call, $0.GetFileRequest request);

  $async.Future<$0.SaveFileResponse> saveFile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SaveFileRequest> $request) async {
    return saveFile($call, await $request);
  }

  $async.Future<$0.SaveFileResponse> saveFile(
      $grpc.ServiceCall call, $0.SaveFileRequest request);

  $async.Future<$0.ExportZipResponse> exportZip_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ExportZipRequest> $request) async {
    return exportZip($call, await $request);
  }

  $async.Future<$0.ExportZipResponse> exportZip(
      $grpc.ServiceCall call, $0.ExportZipRequest request);

  $async.Future<$0.ResolveLinkResponse> resolveLink_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ResolveLinkRequest> $request) async {
    return resolveLink($call, await $request);
  }

  $async.Future<$0.ResolveLinkResponse> resolveLink(
      $grpc.ServiceCall call, $0.ResolveLinkRequest request);

  $async.Future<$0.GetBacklinksResponse> getBacklinks_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetBacklinksRequest> $request) async {
    return getBacklinks($call, await $request);
  }

  $async.Future<$0.GetBacklinksResponse> getBacklinks(
      $grpc.ServiceCall call, $0.GetBacklinksRequest request);

  $async.Future<$0.LinkGraph> getLinkGraph_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetLinkGraphRequest> $request) async {
    return getLinkGraph($call, await $request);
  }

  $async.Future<$0.LinkGraph> getLinkGraph(
      $grpc.ServiceCall call, $0.GetLinkGraphRequest request);

  $async.Future<$0.GetBrokenLinksResponse> getBrokenLinks_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetBrokenLinksRequest> $request) async {
    return getBrokenLinks($call, await $request);
  }

  $async.Future<$0.GetBrokenLinksResponse> getBrokenLinks(
      $grpc.ServiceCall call, $0.GetBrokenLinksRequest request);

  $async.Future<$0.ListLinkTargetsResponse> listLinkTargets_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListLinkTargetsRequest> $request) async {
    return listLinkTargets($call, await $request);
  }

  $async.Future<$0.ListLinkTargetsResponse> listLinkTargets(
      $grpc.ServiceCall call, $0.ListLinkTargetsRequest request);

  $async.Future<$0.GetMarkdownProblemsResponse> getMarkdownProblems_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetMarkdownProblemsRequest> $request) async {
    return getMarkdownProblems($call, await $request);
  }

  $async.Future<$0.GetMarkdownProblemsResponse> getMarkdownProblems(
      $grpc.ServiceCall call, $0.GetMarkdownProblemsRequest request);

  $async.Future<$0.CheckSpellingResponse> checkSpelling_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CheckSpellingRequest> $request) async {
    return checkSpelling($call, await $request);
  }

  $async.Future<$0.CheckSpellingResponse> checkSpelling(
      $grpc.ServiceCall call, $0.CheckSpellingRequest request);

  $async.Future<$0.SuggestSpellingResponse> suggestSpelling_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SuggestSpellingRequest> $request) async {
    return suggestSpelling($call, await $request);
  }

  $async.Future<$0.SuggestSpellingResponse> suggestSpelling(
      $grpc.ServiceCall call, $0.SuggestSpellingRequest request);

  $async.Future<$0.AddWordResponse> addWord_Pre($grpc.ServiceCall $call,
      $async.Future<$0.AddWordRequest> $request) async {
    return addWord($call, await $request);
  }

  $async.Future<$0.AddWordResponse> addWord(
      $grpc.ServiceCall call, $0.AddWordRequest request);

  $async.Future<$0.ListDictionariesResponse> listDictionaries_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListDictionariesRequest> $request) async {
    return listDictionaries($call, await $request);
  }

  $async.Future<$0.ListDictionariesResponse> listDictionaries(
      $grpc.ServiceCall call, $0.ListDictionariesRequest request);

  $async.Future<$0.Dictionary> installDictionary_Pre($grpc.ServiceCall $call,
      $async.Future<$0.InstallDictionaryRequest> $request) async {
    return installDictionary($call, await $request);
  }

  $async.Future<$0.Dictionary> installDictionary(
      $grpc.ServiceCall call, $0.InstallDictionaryRequest request);

  $async.Future<$0.RemoveDictionaryResponse> removeDictionary_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RemoveDictionaryRequest> $request) async {
    return removeDictionary($call, await $request);
  }

  $async.Future<$0.RemoveDictionaryResponse> removeDictionary(
      $grpc.ServiceCall call, $0.RemoveDictionaryRequest request);

  $async.Future<$0.LinkPreview> getLinkPreview_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetLinkPreviewRequest> $request) async {
    return getLinkPreview($call, await $request);
  }

  $async.Future<$0.LinkPreview> getLinkPreview(
      $grpc.ServiceCall call, $0.GetLinkPreviewRequest request);

  $async.Future<$0.TakeShareResponse> takeShare_Pre($grpc.ServiceCall $call,
      $async.Future<$0.TakeShareRequest> $request) async {
    return takeShare($call, await $request);
  }

  $async.Future<$0.TakeShareResponse> takeShare(
      $grpc.ServiceCall call, $0.TakeShareRequest request);

  $async.Future<$0.HostInfoResponse> hostInfo_Pre($grpc.ServiceCall $call,
      $async.Future<$0.HostInfoRequest> $request) async {
    return hostInfo($call, await $request);
  }

  $async.Future<$0.HostInfoResponse> hostInfo(
      $grpc.ServiceCall call, $0.HostInfoRequest request);

  $async.Future<$0.HostLoginStartResponse> hostLoginStart_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.HostLoginStartRequest> $request) async {
    return hostLoginStart($call, await $request);
  }

  $async.Future<$0.HostLoginStartResponse> hostLoginStart(
      $grpc.ServiceCall call, $0.HostLoginStartRequest request);

  $async.Future<$0.HostLoginPollResponse> hostLoginPoll_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.HostLoginPollRequest> $request) async {
    return hostLoginPoll($call, await $request);
  }

  $async.Future<$0.HostLoginPollResponse> hostLoginPoll(
      $grpc.ServiceCall call, $0.HostLoginPollRequest request);

  $async.Future<$0.HostListReposResponse> hostListRepos_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.HostListReposRequest> $request) async {
    return hostListRepos($call, await $request);
  }

  $async.Future<$0.HostListReposResponse> hostListRepos(
      $grpc.ServiceCall call, $0.HostListReposRequest request);

  $async.Future<$0.HostRepo> hostCreateRepo_Pre($grpc.ServiceCall $call,
      $async.Future<$0.HostCreateRepoRequest> $request) async {
    return hostCreateRepo($call, await $request);
  }

  $async.Future<$0.HostRepo> hostCreateRepo(
      $grpc.ServiceCall call, $0.HostCreateRepoRequest request);

  $async.Future<$0.HostAddDeployKeyResponse> hostAddDeployKey_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.HostAddDeployKeyRequest> $request) async {
    return hostAddDeployKey($call, await $request);
  }

  $async.Future<$0.HostAddDeployKeyResponse> hostAddDeployKey(
      $grpc.ServiceCall call, $0.HostAddDeployKeyRequest request);

  $async.Future<$0.SyncStatus> sync_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SyncRequest> $request) async {
    return sync($call, await $request);
  }

  $async.Future<$0.SyncStatus> sync(
      $grpc.ServiceCall call, $0.SyncRequest request);

  $async.Future<$0.SyncStatus> getSyncStatus_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetSyncStatusRequest> $request) async {
    return getSyncStatus($call, await $request);
  }

  $async.Future<$0.SyncStatus> getSyncStatus(
      $grpc.ServiceCall call, $0.GetSyncStatusRequest request);

  $async.Future<$0.SyncPreview> getSyncPreview_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetSyncPreviewRequest> $request) async {
    return getSyncPreview($call, await $request);
  }

  $async.Future<$0.SyncPreview> getSyncPreview(
      $grpc.ServiceCall call, $0.GetSyncPreviewRequest request);

  $async.Future<$0.SyncAllResponse> syncAll_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SyncAllRequest> $request) async {
    return syncAll($call, await $request);
  }

  $async.Future<$0.SyncAllResponse> syncAll(
      $grpc.ServiceCall call, $0.SyncAllRequest request);

  $async.Future<$0.NotebookStorage> getStorage_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetStorageRequest> $request) async {
    return getStorage($call, await $request);
  }

  $async.Future<$0.NotebookStorage> getStorage(
      $grpc.ServiceCall call, $0.GetStorageRequest request);

  $async.Future<$0.NotebookStorage> compactNotebook_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CompactNotebookRequest> $request) async {
    return compactNotebook($call, await $request);
  }

  $async.Future<$0.NotebookStorage> compactNotebook(
      $grpc.ServiceCall call, $0.CompactNotebookRequest request);

  $async.Future<$0.ExportSettingsResponse> exportSettings_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ExportSettingsRequest> $request) async {
    return exportSettings($call, await $request);
  }

  $async.Future<$0.ExportSettingsResponse> exportSettings(
      $grpc.ServiceCall call, $0.ExportSettingsRequest request);

  $async.Future<$0.ImportSettingsResponse> importSettings_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ImportSettingsRequest> $request) async {
    return importSettings($call, await $request);
  }

  $async.Future<$0.ImportSettingsResponse> importSettings(
      $grpc.ServiceCall call, $0.ImportSettingsRequest request);

  $async.Future<$0.ListCommitsResponse> listCommits_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListCommitsRequest> $request) async {
    return listCommits($call, await $request);
  }

  $async.Future<$0.ListCommitsResponse> listCommits(
      $grpc.ServiceCall call, $0.ListCommitsRequest request);

  $async.Future<$0.FetchHistoryResponse> fetchHistory_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.FetchHistoryRequest> $request) async {
    return fetchHistory($call, await $request);
  }

  $async.Future<$0.FetchHistoryResponse> fetchHistory(
      $grpc.ServiceCall call, $0.FetchHistoryRequest request);

  $async.Future<$0.GetCommitResponse> getCommit_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetCommitRequest> $request) async {
    return getCommit($call, await $request);
  }

  $async.Future<$0.GetCommitResponse> getCommit(
      $grpc.ServiceCall call, $0.GetCommitRequest request);

  $async.Future<$0.GetFileDiffResponse> getFileDiff_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetFileDiffRequest> $request) async {
    return getFileDiff($call, await $request);
  }

  $async.Future<$0.GetFileDiffResponse> getFileDiff(
      $grpc.ServiceCall call, $0.GetFileDiffRequest request);

  $async.Future<$0.SearchHistoryResponse> searchHistory_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SearchHistoryRequest> $request) async {
    return searchHistory($call, await $request);
  }

  $async.Future<$0.SearchHistoryResponse> searchHistory(
      $grpc.ServiceCall call, $0.SearchHistoryRequest request);

  $async.Future<$0.CompareVersionsResponse> compareVersions_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CompareVersionsRequest> $request) async {
    return compareVersions($call, await $request);
  }

  $async.Future<$0.CompareVersionsResponse> compareVersions(
      $grpc.ServiceCall call, $0.CompareVersionsRequest request);

  $async.Future<$0.CheckoutResponse> checkout_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CheckoutRequest> $request) async {
    return checkout($call, await $request);
  }

  $async.Future<$0.CheckoutResponse> checkout(
      $grpc.ServiceCall call, $0.CheckoutRequest request);

  $async.Future<$0.RestoreResponse> restore_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RestoreRequest> $request) async {
    return restore($call, await $request);
  }

  $async.Future<$0.RestoreResponse> restore(
      $grpc.ServiceCall call, $0.RestoreRequest request);

  $async.Future<$0.RevertCommitResponse> revertCommit_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RevertCommitRequest> $request) async {
    return revertCommit($call, await $request);
  }

  $async.Future<$0.RevertCommitResponse> revertCommit(
      $grpc.ServiceCall call, $0.RevertCommitRequest request);

  $async.Future<$0.BlameResponse> blame_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.BlameRequest> $request) async {
    return blame($call, await $request);
  }

  $async.Future<$0.BlameResponse> blame(
      $grpc.ServiceCall call, $0.BlameRequest request);

  $async.Future<$0.ListBranchesResponse> listBranches_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListBranchesRequest> $request) async {
    return listBranches($call, await $request);
  }

  $async.Future<$0.ListBranchesResponse> listBranches(
      $grpc.ServiceCall call, $0.ListBranchesRequest request);

  $async.Future<$0.SwitchBranchResponse> switchBranch_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SwitchBranchRequest> $request) async {
    return switchBranch($call, await $request);
  }

  $async.Future<$0.SwitchBranchResponse> switchBranch(
      $grpc.ServiceCall call, $0.SwitchBranchRequest request);

  $async.Future<$0.MergeBranchResponse> mergeBranch_Pre($grpc.ServiceCall $call,
      $async.Future<$0.MergeBranchRequest> $request) async {
    return mergeBranch($call, await $request);
  }

  $async.Future<$0.MergeBranchResponse> mergeBranch(
      $grpc.ServiceCall call, $0.MergeBranchRequest request);

  $async.Future<$0.RenameBranchResponse> renameBranch_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RenameBranchRequest> $request) async {
    return renameBranch($call, await $request);
  }

  $async.Future<$0.RenameBranchResponse> renameBranch(
      $grpc.ServiceCall call, $0.RenameBranchRequest request);

  $async.Future<$0.DeleteBranchResponse> deleteBranch_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteBranchRequest> $request) async {
    return deleteBranch($call, await $request);
  }

  $async.Future<$0.DeleteBranchResponse> deleteBranch(
      $grpc.ServiceCall call, $0.DeleteBranchRequest request);
}
