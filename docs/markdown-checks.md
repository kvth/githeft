# Markdown checks

The editor marks mistakes in a note's Markdown with a yellow wavy line,
and **Markdown problems** in the drawer lists them for the whole
notebook. The rules are [markdownlint](https://github.com/DavidAnson/markdownlint)'s,
with its names, its configuration files and its comments, so a notebook
checked in VS Code or with `markdownlint-cli2` is checked alike here.
Settings → Editing → **Markdown checks** switches them off on the device.

## Which rules

Without a configuration file, notes are checked with the rules marked
*on* below: those that find mistakes, things that do not show as they were
meant to. The others are matters of style; a configuration file switches
them on.

| Rule | Name | Without a file | What it finds | Fix | Parameters |
|---|---|---|---|---|---|
| MD001 | `heading-increment` | on | A heading level skipped: `#` then `###` | Make it the next level | |
| MD004 | `ul-style` | on | Lists that mix `-`, `*` and `+` | Use the first one | `style`: `consistent`, `dash`, `asterisk`, `plus` |
| MD005 | `list-indent` | on | Items of the same level indented differently | Indent like the others | |
| MD009 | `no-trailing-spaces` | | Spaces at line ends, except two for a line break | Remove them | `br_spaces`, `strict` |
| MD010 | `no-hard-tabs` | | Tab characters | Spaces instead | `code_blocks`, `spaces_per_tab` |
| MD011 | `no-reversed-links` | on | `(text)[link]` | `[text](link)` | |
| MD012 | `no-multiple-blanks` | | Blank lines in a row | Remove the line | `maximum` |
| MD013 | `line-length` | | Lines longer than 80 characters that could wrap | | `line_length`, `heading_line_length`, `code_block_line_length`, `code_blocks`, `tables`, `headings`, `strict` |
| MD018 | `no-missing-space-atx` | on | `#Heading` without its space (lines of only `#tags` are left alone) | Add the space | |
| MD019 | `no-multiple-space-atx` | on | `##   Heading` | Leave one space | |
| MD022 | `blanks-around-headings` | | Headings without a blank line above or below | Add one | `lines_above`, `lines_below` |
| MD023 | `heading-start-left` | | Indented headings | Remove the indentation | |
| MD024 | `no-duplicate-heading` | on, siblings only | Two headings alike, which share their #link | | `siblings_only` |
| MD025 | `single-title` | | A second top-level heading in a note that starts with one, or has a title in its front matter | | `level`, `front_matter_title` |
| MD026 | `no-trailing-punctuation` | | Headings ending in `.,;:!` | Remove it | `punctuation` |
| MD027 | `no-multiple-space-blockquote` | | `>  quote` | Leave one space | `list_items` |
| MD031 | `blanks-around-fences` | | Code blocks without a blank line around them | Add one | `list_items` |
| MD034 | `no-bare-urls` | | Web and mail addresses not written as links | Put them in `< >` | |
| MD037 | `no-space-in-emphasis` | on | `** bold **` and `__ bold __`, which are not bold | Remove the spaces | |
| MD039 | `no-space-in-links` | on | `[ link text ](…)` | Remove the spaces | |
| MD040 | `fenced-code-language` | | Code blocks without a language | | `allowed_languages` |
| MD041 | `first-line-heading` | | Notes that do not start with a top-level heading (or a front matter title) | | `level`, `front_matter_title` |
| MD042 | `no-empty-links` | on | `[text]()` and `[text](#)` | | |
| MD045 | `no-alt-text` | | Images without alt text | | |
| MD047 | `single-trailing-newline` | | Notes that do not end with a line break | Add one | |
| MD052 | `reference-links-images` | on | `[text][label]` without a `[label]:` definition | | `ignored_labels` |
| MD053 | `link-image-reference-definitions` | on | Definitions nothing uses, or defined twice | Remove it | `ignored_definitions` |
| MD056 | `table-column-count` | on | Table rows with more or fewer cells than the table has columns (a `\|` in code splits a cell too, unless escaped) | | |
| MD058 | `blanks-around-tables` | | Tables without a blank line around them | Add one | |

markdownlint's other rules are not checked. Code blocks, math, front
matter and HTML comments are left out of the checks (MD010 and MD013 look
into code blocks, as in markdownlint).

## Configuration files

The first of these files found in a note's folder, or else in the closest
folder above it, decides for the note; files further up do not count:

- `.markdownlint-cli2.jsonc`, `.markdownlint-cli2.yaml` (the rules under `config:`)
- `.markdownlint.jsonc`, `.markdownlint.json`
- `.markdownlint.yaml`, `.markdownlint.yml`

As in markdownlint, every rule is on unless the file says otherwise:

```yaml
# .markdownlint.yaml
default: true          # false: only the rules named below
line-length: false     # by name
MD024:                 # or by id, with parameters
  siblings_only: true
whitespace: false      # or a tag: all its rules
extends: ../base.yaml  # another file, in the notebook, applied first
```

Githeft's own rules (when there is no file) are this file:

```yaml
default: false
heading-increment: true
ul-style: true
list-indent: true
no-reversed-links: true
no-missing-space-atx: true
no-multiple-space-atx: true
no-duplicate-heading:
  siblings_only: true
no-space-in-emphasis: true
no-space-in-links: true
no-empty-links: true
reference-links-images: true
link-image-reference-definitions: true
table-column-count: true
```

A file that cannot be read is skipped for these rules.

## Comments in a note

```markdown
<!-- markdownlint-disable MD001 no-bare-urls -->   rules off from here
<!-- markdownlint-enable -->                       all back on
<!-- markdownlint-disable-next-line MD024 -->      off for the next line
## Notes <!-- markdownlint-disable-line -->         off for this line
<!-- markdownlint-disable-file MD013 -->           off in the whole note
<!-- markdownlint-capture --> … <!-- markdownlint-restore -->
```

Without rule names they mean every rule.
