# Githeft

Markdown notebooks synced with git, for Android (main target), Linux and the
web. Notes are plain `.md` files with an optional YAML front matter, the
same format GitJournal and Obsidian use, so a notebook stays readable and
editable with any other tool.

## What it does

- **Notebooks** — one git repository each, several side by side. Clone one
  from any git host, start one on the device, or (Linux, web) open an
  existing repository in place. Big repositories can be cloned with only
  the recent history (the latest 100 commits); it syncs like any other,
  and the end of its history fetches 100 more or all of it.
- **Sync over HTTPS and SSH** — HTTPS with user name and password or access
  token; SSH with a key generated on the device (Ed25519 or RSA) or an
  imported one. Keys live apart from the notebooks: add, name and delete them
  in Settings, and pick one key for as many notebooks as you like (as an
  account key; hosts take a deploy key for one repository only). Adding a key
  that is already there gives the stored one. SSH host keys are remembered on
  first use and a changed key is refused until you forget the old one.
- **Backups** — besides its remote, a notebook can push to more remotes
  (Notebook settings → Backups), like a second host or a server of your
  own: every sync pushes the branch there too, with SSH or HTTPS as for
  the remote. They are copies, never fetched from; one that has commits
  of its own is not pushed to. The settings show when each one was pushed
  to and why it failed, and the sync button turns red when one failed.
- **Every change is a commit**; syncing commits leftovers, fetches, merges
  and pushes. Automatic sync after changes, on start and every 10 minutes,
  or by hand. A sync makes the commits saved since the last one a single
  commit before pushing, its message listing what they were, so the
  history shows a change per sync rather than one per save; merges,
  commits made by hand and what was pushed already stay as they are.
  **One commit per sync** in Notebook settings switches that off. Githeft
  names itself the committer of its commits (the author stays yours), so
  they can be told from commits made with git by hand.
- **Sync at a glance** — the drawer shows under each notebook how many
  files changed here, and how many commits there are to send and to
  receive (as of the last fetch), or that the last sync failed. **Changes
  to sync** (in the drawer, or holding the sync button) asks the remote
  what it has and lists what a sync would do: the files changed and not
  committed yet, the commits to send and the commits coming in, each one
  open to see its changes; offline, it says so and shows what is known.
- **Branches** — a notebook shows one branch and syncs that one; its name
  is under the notebook's in the title bar, a tap away from the list.
  Switch to any branch here or on the remote, start new ones, merge one
  into another (the same line-by-line merge as syncing), compare any two,
  rename them and delete them, here or on the remote too. Switching
  commits the changes to the branch they were made on. The remote's
  default branch keeps its name there; git hosts change that on their
  site.
- **No lost edits** — when two devices changed the same note, the edits are
  merged: the front matter key by key (tags each side added or removed, the
  later modified date), the rest line by line. If they touch the same lines,
  your version stays and the other becomes a conflict copy
  (`note.conflict-<time>.md`) next to it. A note deleted on one device and
  edited on the other is kept. The same happens when a sync changes a note
  that is open in the editor. Conflict copies, and notes with git conflict
  markers, open side by side with the note, the changed words marked. The
  version both were edited from is looked up in the history, so what only
  one side changed is picked already and only real conflicts are left: tick
  the lines to keep from each version, or keep one of them, and the copy is
  deleted.
- **Editor** with Markdown highlighting, toolbar, list continuation, preview
  (beside the text on wide screens), tags (in the front matter only; a
  `#word` in the text is no tag) and editing of the whole file including front
  matter. Undo and redo, find in note, an outline to jump to headings, zen
  mode, discard changes, renaming, moving and sharing the note. Saving only
  touches the lines it changes, so diffs stay small.
- **Folding** — an arrow left of a heading folds everything below it down
  to the next heading as high (its subheadings too), and code blocks, math
  blocks, fenced divs, `<details>`, quotes, list items with sub-items and
  the front matter fold the same way; a ⋯ marks what is folded. Shift+click
  (or a long press) folds or unfolds what is inside too. Ctrl+Shift+[ and ]
  fold and unfold at the cursor, with Alt everything; the menu has Fold all,
  Unfold all and Fold sections, which leaves every heading in sight. The
  cursor steps over folded lines, finding or jumping to something in them
  unfolds them, and each note keeps its folds for next time on the device.
- **Document map** (Settings → Editing) — in place of the scroll bar, the
  whole note in small beside the text as code editors show it: headings
  and code in their colours, folded parts left out, search matches and
  broken links marked. Tap it to go there, drag the slider to scroll.
- **Editor text** (Settings → Editing) — the font of the text (sans
  serif, serif or monospace; code and tables stay in monospace), its size
  (also Ctrl and + or − in the editor, Ctrl+0 back to 16), the line
  spacing, and where long lines wrap: at the editor's edge, or after 72,
  80, 100 or 120 characters as code editors do. **Line numbers** go beside
  the lines, one per line however it wraps, folded lines left out. The
  text file editor takes the size, spacing and numbers too.
- **Word count** — the editor's menu counts words, characters with and
  without spaces, paragraphs and lines of the note and of the selection,
  and the time to read it; switched on, the count shows below the text
  while writing.
- **Completing links** — typing a link's destination, `[text](…`, offers
  the notebook's notes and files that match what was typed (images first
  after `![`), as paths from the note's folder; after a `#` it offers the
  headings of that note, or of this one. Arrows and Enter or Tab pick one,
  Escape closes them.
- **Spelling** — words the dictionaries do not know get a red dotted line;
  the bar of the word at the cursor offers spellings to put in its place,
  adds it to the notebook's words or ignores it for now. Code, math, web
  and mail addresses, link targets, HTML, #tags and @citations are left
  out, and so are words in capitals or with digits. The notebook's words
  are in `.githeft-words`, which syncs, the words added on each device
  kept. Notes are checked in the device's languages or those chosen in
  Settings → Spelling, unless their folder names others (`spelling:` in
  `.githeft.yaml`, which can also switch it off) or the note does (`lang:`
  in its front matter); a word is right when one of them knows it.
  English comes with the app; Settings → Spelling downloads dictionaries
  for about ninety more languages (from github.com/wooorm/dictionaries),
  and marks those of its languages that have none or are not downloaded
  yet; a language without one is not checked. The core checks with
  the Hunspell rules of these dictionaries, compounds included, so German
  words like *Haustürschlüssel* count.
- **Broken links** — links to notes and files that are not there, and to
  headings or `^blocks` a note does not have, get a red wavy line in the
  editor, and the bar of the link at the cursor says what is wrong.
  **Broken links** in the drawer lists them for the whole notebook; a tap
  opens the note with the link selected.
- **Markdown checks** — mistakes in the Markdown get a yellow wavy line,
  as markdownlint finds them in code editors: a heading level skipped
  (`#` then `###`), lists mixing `-` and `*`, items of a level indented
  unlike each other, `** bold **` with spaces (which is not bold), spaces
  in `[ link text ]`, links written `(text)[link]` or going nowhere, `#Heading`
  without its space, two sibling headings alike, references without a
  definition and definitions nothing uses, table rows with too many or too
  few cells. The bar of the problem at the cursor says what is wrong and
  mends most of them in a tap (Make it level 2, Use -, Remove the spaces).
  **Markdown problems** in the drawer lists them for the whole notebook,
  by rule. A `.markdownlint.yaml` (or `.json`, `.jsonc`, `.yml`) in the
  notebook, the closest one above a note, chooses the rules as it does for
  markdownlint, among them line length, blank lines around headings and
  bare web addresses, which are off without one; comments like
  `<!-- markdownlint-disable-next-line MD001 -->` switch rules off in a
  note. Settings → Editing switches the checks off. The rules are listed in
  [docs/markdown-checks.md](docs/markdown-checks.md).
- **Notes in tabs** — select notes in the list and Open puts each in a tab;
  a note link or backlink opens in a new tab (a note open already is
  switched to), + opens another one. The tabs along the top switch between
  them; their ✕ or a middle click (or Ctrl+W) closes one, going back to the
  one before, and Ctrl+Tab goes to the next. A note left for another tab is
  saved, and stays as it was.
- **Two notes side by side** on wide screens: Shift+click a note link or a
  backlink, the Beside button next to a link's Open, or Open note beside
  (Ctrl+\\) opens one next to the note, the focus staying in it; a third
  takes the other's place, which stays open in its tab. A tab picked shows in
  place of the note being edited. Drag the line between them (double click
  shares the width evenly), ✕ closes one. Saving one
  updates the other's backlinks. On a phone (or a window too narrow for
  both) the note opened beside is the one to write in, and the note it was
  opened from a reference below it: its preview under a header, which shrinks to just the header while the
  keyboard is up. Tap the header to open or close it, drag it to make it
  taller; its links open in its place, ⇅ edits it instead, ✕ closes it,
  and Back closes it before the note.
- **Writing Markdown** — the toolbar does headings (again for smaller ones),
  strikethrough, lists and their indentation (also Tab and Shift+Tab), code
  blocks, tables, lines and a table of contents. Holding the code block
  button (or a right click) offers the languages chosen in Settings →
  Editing, and any other highlight.js knows (Terraform's HCL too); a tap
  starts a block in the language picked last, after the block the cursor
  is in rather than inside it, and held in a block it changes that block's
  language. Code is coloured in its language while you write, the front
  matter as YAML, HTML tags and comments muted, and code blocks and tables too wide for the text scroll
  sideways with a scrollbar instead of wrapping. Its arrows move lines up and
  down (also Alt and up or down; Alt+Shift copies them): a list item with its
  sub-items past the whole item next to it, and in a table the row; the
  front matter stays in place. Moving and indenting number numbered lists
  again, those numbered in order (3. 4. 5.); a list numbered otherwise
  (1. 1. 1. or 2019. 2024.) stays as it is. In a table, Tab and
  Shift+Tab move between cells (a new row after the last one), and a bar
  adds, removes and moves rows and columns (also Alt and the arrow keys),
  aligns them and sorts the rows by a column; the pipes are lined up as you
  go, and a row written anew lines up its table once the cursor leaves it. Sorting goes by what the cells read: numbers by their value (with
  currency or unit), `item 9` before `item 10`, letters regardless of case,
  empty cells last. Brackets and backticks close themselves, typing `*` `_` `~`
  `=` or a bracket over selected text wraps it, and pasting a web address
  over it makes a link. Links open with Ctrl+click or from the button that
  shows while the cursor is in one. Images pasted from the clipboard are
  stored next to the note and linked (Ctrl+V on Linux and the web; on
  Android from the keyboard or the image button).
- **Preview** — GitHub flavoured Markdown with code blocks highlighted in
  their language and a copy button, tables that scroll sideways and sort
  by a column from its header (only as shown, the note stays as it is), math
  (`$…$` and `$$…$$`, KaTeX syntax), footnotes, links to headings
  (`[text](#heading)`, `[[#Heading]]`), a table of contents (`[TOC]`,
  `[[_TOC_]]`), `==highlights==`, `~sub~` and `^super^`scripts, `:emoji:`,
  folded `<details>` and HTML like `<kbd>`, `<u>` and `<br>`; of other HTML
  (`<p>`, `<ul>`, `<table>`) the text and images. The front matter shows
  as a small table above the note.
- **Pandoc's Markdown** — the preview and the export also understand
  definition lists (`Term` then `:   Definition`), fenced divs (`::: warning`
  … `:::`, shown as callouts for note, tip, important, warning, caution and
  Quarto's `callout-…`; `::: columns` side by side), line blocks (`| …`),
  grid, simple and multiline tables with captions (`Table: …`), attributes
  (`# Heading {#id}`, ```` ```{.python} ````, `` `code`{.lang} ``,
  `![](x.png){width=50%}`, `[text]{.smallcaps}`, `.underline`, `.mark`),
  citations (`[see @key, p. 3]`, marked but kept as written, as there is no
  bibliography), inline footnotes (`^[…]`) and example lists (`(@)`,
  `(@label)`). Cells of grid tables show as text, with line breaks for their
  list items and paragraphs.
- **Export and print** — a note as one web page with its images inside, or
  printed (or saved as PDF from the print dialog), or as its Markdown file.
- **Notes as you like them** — titles from the first heading (the default),
  the front matter or the file name; new notes are named after their
  heading (`my_note.md`, `my_note_2.md`) or by date and time. Which file
  extensions are notes, the front matter keys, the date format and extra
  front matter for new notes are set per notebook. They live in the
  `.githeft.yaml` in the notebook's root, so every device that syncs it uses
  the same ones, or, if you prefer, only on this device. A `.githeft.yaml`
  in a folder changes them for the notes in it and its subfolders, like a
  journal folder whose notes are named by date (see *Folder settings*).
- **Folder settings** — a folder's menu → Settings writes a `.githeft.yaml`
  in it; Notebook settings → Editing writes the root's. **Edit as text** there opens
  the file itself: a new one starts from a template of recommended
  settings, the setting at the cursor shows its help and values to pick, +
  adds settings in their sections, and mistakes show while typing. Each setting is inherited
  from the folders above unless set: how new notes are named, where titles
  come from, front matter keys and dates, and how the editor writes notes
  (line up tables while typing, format on saving, bullets, removing spaces
  at line ends, the final line break, what Tab inserts).
  `.editorconfig` files count too (`indent_style`, `indent_size`,
  `trim_trailing_whitespace`, `insert_final_newline`) but `.githeft.yaml`
  wins, and a note can change the editor settings for itself under
  `githeft:` in its front matter. Comments and keys the app does not know
  stay when it changes a file. Notebooks that kept their settings in
  `.githeft/` move them into the root's `.githeft.yaml` when this version
  opens them; older versions of the app no longer see them. Every setting
  is described in [docs/settings.md](docs/settings.md).
- **Search** — words are found anywhere in a note (text, title, path) in
  any case, all of them; `"a phrase"` as written, `/a regex/`, `-word` for
  notes without it, `OR` and brackets: `garden -(seeds OR tools)`.
  `tag:`, `path:`, `file:`, `title:` and `content:` look only there, also
  with a phrase or a regex (`tag:/^pro/`). The ? in the search field lists
  them with examples.
- **Browsing** — all notes, folders, tags, the archive and search; sort by
  modified, created, title or file name, either way round. Select several
  notes to pin, archive, colour, move or delete them at once; rename, move
  and delete folders. Folders also list their other files, with previews of
  images and PDFs. Deleting, archiving and moving can be undone right away.
- **Graph** — the notes as dots and their links as lines, laid out so
  linked notes stay together; notes with more links are bigger, and dots
  take the notes' colours. Pinch or scroll to zoom, drag to move it or a
  dot. A tap picks a note and lights up its links; another tap, or Open,
  opens it. From the drawer for the whole notebook (notes without links
  can be left out), or Graph of links in the editor's menu for the notes
  one, two or three links away from the note.
- **Folder notes** — a folder's `README.md` (or else `index.md`) shows above
  it, rendered as on git hosts, folded when long; its links and images work.
- **Hidden files** — files and folders whose names start with a dot stay
  out of the way, and so do those a `.gitignore` ignores, which git does
  not commit or sync; they are left out of the lists, search, tags and
  the graph. **Show hidden files** (in the view menu of the folders, and
  in Settings) lists them, dimmed, ignored notes marked as not synced. New
  notebooks start with a `.gitignore` for the files systems and editors
  leave behind (`.DS_Store`, `Thumbs.db`, swap and lock files). Text files like `.gitignore` open
  in the text editor, `.githeft.yaml` in its own. `.git` and the trash
  are never listed.
- **Links follow notes** — renaming or moving a note, a file or a folder
  updates the links to it in every note, and the relative links in what
  moved, in the same commit: `[[wiki links]]` and `![[embeds]]`, Markdown
  links and images and reference definitions, keeping `#headings`,
  `|aliases` and how the link was written (from the note's folder, from the
  root, with or without extension). Links by name or title stay while they
  still find their note; code blocks are left alone.
- **Trash** — deleted notes, files and folders go to `.trash/` in the
  notebook (as in Obsidian), keeping their paths, and sync like the rest.
  Look at them there, restore them, or delete them for good one by one or
  all at once; then only the git history has them.
- **Reminders** — `remind: 2026-12-24 18:00` in the front matter rings a
  notification at that time on Android, also while the app is closed and
  after a restart; tapping it opens the note. A date without a time
  reminds at 09:00. Reminders repeat with `every day`, `every weekday`,
  `every week`, `every 2 weeks`, `every month`, `every year` (or `daily`,
  `weekly`, `monthly`, `yearly`, `hourly`, `every 30 minutes`) after the
  date: `remind: 2026-12-24 08:00 every week`. Times are on the phone's
  clock unless the date names its zone (`2026-12-24T18:00+01:00`); monthly
  reminders from the 31st ring on the last day of shorter months. Set one
  with Remind me in the editor's menu (also on Linux and the web, for the
  phones that sync the notebook) or by tapping it in the front matter;
  notes with a reminder show an alarm clock in the list. Reminders that
  arrive with a background sync are set as well, and one missed while the
  phone was off rings when it is back on.
- **Archive and colours** — archived notes (`archived: true` in the front
  matter) leave the lists but stay in search and folders; notes can have one
  of eleven colours (`color: teal`).
- **Recent notes** — the menu lists the last six notes opened in the
  notebook, the latest first, to get back to them in one tap; in the
  editor the clock button opens one in place of the note. Renaming,
  moving and deleting keep the list right; it stays on the device.
- **Tags** — listed in the menu with their colours; rename a tag in every
  note at once (tags below it included), merge it into another by giving
  that one's name, remove it, or give it a colour. Tag colours live in the
  notebook's `.githeft.yaml`, so they sync.
- **Checklists** — checked items move to a folded section at the bottom
  (only on screen; the file keeps its order), items nest with Tab and
  Shift+Tab or the indent buttons and move and check with their sub-items,
  drag to reorder, uncheck all or delete the checked ones.
- **Link previews** — title, description and image of web pages a note
  links to, below the text and in the preview. The core fetches the pages,
  only from public addresses; previews can be switched off.
- **Quick capture** — on Android, holding the app's icon offers a new
  note, checklist, journal entry or voice note; the same come from a home
  screen widget (a New note button and one for each other kind) and a
  Quick Settings tile for a new note. They open in the notebook open last;
  a voice note starts recording at once. The installed web app has the
  same shortcuts.
- **Sharing into Githeft** — text, links and images shared from other apps
  become a new note (Android; and the web app when installed from the
  browser, which posts shares to `githeft serve`).
- **Import from Google Keep** — the `.zip` from Google Takeout (or its
  `.json` files) becomes Markdown notes: labels as tags, lists as
  checklists, pinned, archived and colours in the front matter, attached
  images next to the notes. Notes in Keep's trash are left out.
- **Images** — PNG, JPEG, GIF, WebP, BMP and SVG; HEIC and AVIF where the
  system decodes them (Android; AVIF in browsers). Captions from the alt
  text or title, full screen with zoom and turning, and optionally inverted
  in the dark theme (for drawings and scans; `notheme` or `dotheme` in an
  image's title decides for it).
- **Voice notes** — the microphone button in the editor's toolbar
  records into the note: a sheet shows the time and how loud it is, Done
  stores the recording next to the note (AAC on Android, the browser's
  format on the web, WAV on Linux with PipeWire's, PulseAudio's or ALSA's
  recorder) and adds `![Voice note 0:42](voice-….m4a)` at the cursor.
  Sound files embedded like that (also MP3, Ogg, Opus, WAV, FLAC, WebM)
  play in the preview, one at a time, with a bar to move through them;
  on Linux they open in the default player. Opened from a folder or the
  history they play the same way, and exported notes keep them, playable.
- **Other files** — files in folders, and links from notes to them
  (`[paper](paper.pdf)`), open in the app: PDFs page by page with zoom,
  find, links and text to select; text files like code, data and logs in a
  plain text editor, coloured in their language (from highlight.js), with
  find, undo, Tab and Shift+Tab indenting (as `.editorconfig` says, else as
  the file does) and new lines keeping their indentation. It saves like the
  note editor and merges edits a sync made meanwhile; line ends and a byte
  order mark stay as they were. CSV and TSV files also show as a table.
  Any file opens in another app (on Linux the file itself, so edits there
  land in the notebook; on the web in a new tab or as a download), can be
  shared (Android, phone browsers) or saved as a copy. History and trash
  show PDFs, tables and text the same way, read only.
- **Drag and drop** (Linux, web) — files dropped onto a note are stored in
  the note's folder and linked from it (images are shown in the preview);
  files dropped onto a folder are stored there under their own name.
- **History** — every commit of the notebook or of one note, with the
  files it changed, their changed lines and images before and after, each
  marked **auto** (made by Githeft, here or on another device) or
  **manual** (made by hand with git); the filter button shows only one
  kind. Commits from before Githeft marked its own are told by its
  wording of their messages. A
  note's history goes on past renames and moves, under the names it had,
  and an old version comes back under its name now. Any file can be read
  as it was then and brought back, or the whole notebook restored to an
  older version, as a new commit. **Undo this commit** takes back just
  what one commit changed and keeps everything since: edits line by line,
  added files go, deleted ones come back, moved ones return; when a file
  changed again in the same places, it says which and changes nothing.
  **Line history** (in the editor's menu) shows which commit last changed
  each line of the note, as git blame does, following the note through
  renames and into merged changes from other devices: the lines in runs
  under their commit, newer ones in a stronger colour, those not
  committed yet marked; a tap shows what the commit changed.
  **Find** (the search button) lists the commits where a text came into a
  file or went out of it, with the line, in the notebook or in one note
  (also before its renames): the way to find text that was deleted.
  **Compare** any two versions: hold a commit in the history and tap
  another (or Now), or Compare with now on a commit, a file's change or
  an old version, or Compare with current or Compare with… on a branch.
  It lists the commits only one side has and the files that differ,
  renames and moves found, each line by line.
  Browsing an older commit
  checks it out: the notebook shows that version read only and stops
  syncing until you go back to the latest. Notebooks on GitHub, GitLab,
  Codeberg/Gitea/Forgejo, Bitbucket or SourceHut link to the repository,
  commits and files there.
- **Storage** — the notebook's settings tell how much its notes and its
  history take, and **Compact history** does what `git gc` does: packs the
  history into one file and removes what nothing refers to any more. A
  sync does it by itself once many objects piled up, since every save is
  a commit.
- **Two kinds of settings** — each notebook's own (remote, author, how
  notes are named and written; the gear next to it in the drawer, or
  Notebook settings), and the app's for all of them (Settings: theme,
  editing, background sync, the author new notebooks start with, the SSH
  keys with the notebooks that use them, and the remembered host keys).
- **Settings export and import** — notebooks with their remotes and
  options, SSH host keys and the app's preferences in one JSON file, with or
  without the SSH private keys and HTTPS passwords. Importing it on another
  device clones the notebooks and updates those that are already there.
  The notes themselves can be exported as a ZIP file.

## How it is built

```
app/        Flutter app (Android, Linux, web)
proto/      gRPC API between app and core
internal/   Go core: notes, git (go-git), merge, SSH keys, gRPC service
ffi/        libgitheft.so — the core as a library for the app
cmd/githeft command: web server, CLI sync
```

The Go core does all file and git work with go-git, so no git binary is
needed (Android has none). On Android and Linux the app loads
`libgitheft.so` through `dart:ffi`; the core serves gRPC on a Unix socket in
the app's private directory and the app talks to it with the `grpc`
package. The web version is the same Flutter app talking gRPC-Web to
`githeft serve`, which also serves the app's files.

## Building

Everything builds in podman; nothing is installed on the host.

```bash
scripts/build.sh apk                  # build/outputs/githeft-release.apk (arm64 phones)
scripts/build.sh linux                # build/outputs/githeft-linux/githeft
scripts/build.sh web cli              # app/build/web and build/outputs/githeft
build/outputs/githeft serve -web app/build/web   # http://127.0.0.1:8080
```

`scripts/build.sh` without arguments lists all commands. The `Makefile` has
the same ones as targets (`make` lists them) plus some that build and start
the app: `make serve` (the web app, see *Web server*; `LISTEN`, `PASSWORD`
and `DATA` set its options), `make run-linux` and `make emulator`. The Go core alone
builds and tests on the host with a plain Go toolchain:

```bash
go test ./...
```

The generated code in `gen/` and `app/lib/gen/` is checked in. After
changing `proto/`, regenerate it with `scripts/build.sh gen`, which needs
`buf`, `protoc-gen-go` and `protoc-gen-connect-go` on the host (`go install`
them) and takes `protoc-gen-dart` from the toolchain container.

The release APK is for arm64, which phones are; `scripts/build.sh apk
release x86_64` builds one for the emulator (`githeft-release-x86_64.apk`)
and `scripts/build.sh apk release armeabi-v7a` one for old 32-bit phones.
The debug APK has arm64 and x86_64.

`scripts/emulator.sh` runs the x86_64 APK in an Android emulator in podman, and
`scripts/emulator.sh remote` starts a throwaway git host next to it
(`scripts/testremote`) to clone from over HTTP and SSH.

## Web server

`githeft serve` keeps its notebooks in `~/.local/share/githeft`, or in
another folder given before the command: `githeft -data <dir> serve`. It listens on 127.0.0.1:8080 by default; to expose it, set a
password (`-password` or `GITHEFT_PASSWORD`, HTTP basic auth) and put it
behind TLS.

## License

MIT
