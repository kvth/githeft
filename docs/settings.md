# Settings in the notebook: `.githeft.yaml`

Githeft keeps a notebook's settings in the notebook itself, so every device
that syncs it names, reads and writes notes the same way. They live in
`.githeft.yaml` files:

- the one in the notebook's **root** holds the notebook's settings;
- one in a **folder** changes them for the notes in that folder and all its
  subfolders. What it does not set comes from the folders above.

In the app, a folder's menu → **Settings** sets them with a form, and
Notebook settings → **Editing** does the same for the root. **Edit as text** in both
opens the file itself, with a template of recommended settings for a new
file, help on the setting under the cursor, and a check as you type.

```yaml
# /.githeft.yaml
version: 2
titleFrom: frontmatter
editor:
  formatOnSave: true
  listMarker: '-'
tags:
  colors:
    work: blue
```

```yaml
# /journal/.githeft.yaml
version: 2
newNoteName: datetime
frontMatter:
  dateFormat: date
editor:
  alignTables: false
```

## What applies to a note

From weakest to strongest:

1. the defaults below;
2. `.editorconfig` files (editor settings only, see below);
3. the `.githeft.yaml` files from the root down to the note's folder;
4. the note's own front matter, under `githeft:` (editor settings only):

   ```yaml
   ---
   title: Wide tables
   githeft:
     alignTables: false
   ---
   ```

Values the app cannot use (`titleFrom: bogus`) count as unset, so the
setting comes from further up. Keys it does not know stay in the file and do
nothing; comments stay too when the app changes a file.

When two devices change the same file and the lines cannot be merged, the
local version stays, without a conflict copy.

## Settings

### Notes

| Key | Values | Default | |
| --- | --- | --- | --- |
| `version` | number | `2` | The format version; the app writes it. |
| `newNoteName` | `title`, `datetime` | `title` | New notes are named after their title (`my_note.md`) or by date and time (`20261214T093000.md`). |
| `titleFrom` | `heading`, `frontmatter`, `filename` | `heading` | Where a note's title comes from; the others are the fallbacks. |
| `frontMatter` | section | | How new notes get their front matter. |
| `frontMatter.disabled` | `true`, `false` | `false` | `true`: new notes get none, unless they have tags or a type. |
| `frontMatter.createdKey` | key | `created` | The key of the creation date. |
| `frontMatter.modifiedKey` | key | `modified` | The key of the last change, updated on saving. |
| `frontMatter.tagsKey` | key | `tags` | The key of the tags. |
| `frontMatter.dateFormat` | `iso8601`, `iso8601zone`, `date`, `unix`, `unixms`, `none` | `iso8601` | How dates are written: `2026-08-26T19:27:20`, with the time zone, `2026-08-26`, Unix seconds or milliseconds, or none. Notes keep the format they have. |
| `frontMatter.extra` | YAML lines | | Lines every new note gets, like `author: me`. |

### Editor

| Key | Values | Default | |
| --- | --- | --- | --- |
| `editor` | section | | How the editor writes notes. |
| `editor.alignTables` | `true`, `false` | `true` | Keep table pipes lined up while typing; a table is lined up anew when the cursor leaves a row that was changed. |
| `editor.formatOnSave` | `true`, `false` | `false` | On saving, line up every table (with `alignTables`) and write every bullet with `listMarker`. Front matter and fenced code stay. |
| `editor.listMarker` | `'-'`, `'*'`, `'+'` | | The bullet of new lists and, with `formatOnSave`, of all lists. Quote it. Unset: new lists get `-`, others stay. |
| `editor.trimTrailingWhitespace` | `true`, `false` | `false` | On saving, remove spaces at line ends; two spaces that break a line stay. |
| `editor.finalNewline` | `true`, `false` | | On saving, end with a line break or without one. Unset: left as it is. |
| `editor.indentStyle` | `space`, `tab` | `space` | What Tab inserts outside lists and tables. |
| `editor.indentSize` | 1 to 16 | `4` | How many spaces Tab inserts. |

Saving only tidies a note that changed, so opening one never rewrites it.

### Spelling

| Key | Values | Default | |
| --- | --- | --- | --- |
| `spelling` | section | | How notes are spell checked. |
| `spelling.check` | `true`, `false` | `true` | `false`: the notes here are not checked, like notes of code. |
| `spelling.languages` | list | | The languages of the notes, like `[en, de]` or `[en-GB]`; a word is right when one of them knows it. Japanese (`ja`) is taken but not checked. Unset: the app's languages (Settings → Spelling). |

A note names its own language with `lang:` in its front matter, as Pandoc
does (`lang: de-AT`); that wins over the folders. Words the notebook takes
as right are in `.githeft-words` in its root, one a line; *Add to the
notebook's words* in the editor writes them there, and syncing keeps the
words added on every device.

### Only in the root

| Key | Values | Default | |
| --- | --- | --- | --- |
| `defaultFolder` | folder | | Where new notes go when they are not made in a folder. |
| `noteExtensions` | list | `[.md, .markdown, .txt]` | Which files are notes; new notes get the first extension. |
| `tags` | section | | What belongs to tags. |
| `tags.colors` | tag: colour | | Tag colours: `red`, `orange`, `yellow`, `green`, `teal`, `blue`, `darkblue`, `purple`, `pink`, `brown`, `gray`. |

## `.editorconfig`

Githeft reads [EditorConfig](https://editorconfig.org) files from the note's
folder up to the notebook's root (or the first with `root = true`), and
takes these properties as editor settings:

| `.editorconfig` | `.githeft.yaml` |
| --- | --- |
| `indent_style` | `editor.indentStyle` |
| `indent_size` (or `tab_width`) | `editor.indentSize` |
| `trim_trailing_whitespace` | `editor.trimTrailingWhitespace` |
| `insert_final_newline` | `editor.finalNewline` |

A `.githeft.yaml` that sets the same wins.

## Notes kept on one device

Notebook settings → Notes → **Same on all devices** off keeps the root's note
settings (names, titles, front matter) on that device instead. The editor
settings and folders' files still apply.

## From older versions

Before version 2, notebooks kept their settings in `.githeft/config.yaml`
and `.githeft/tags.yaml`. This version moves them into the root's
`.githeft.yaml` in a commit when it opens the notebook, comments and all.
Older versions of the app do not read the new file; update them on every
device. If one brings `.githeft/` back, it is removed again and the new file
wins.

## Safety

Whoever can push to a notebook can change its settings files, so nothing in
them fetches, runs or signs in to anything.
