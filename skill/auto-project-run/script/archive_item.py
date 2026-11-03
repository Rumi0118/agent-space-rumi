#!/usr/bin/env python3
import os
import posixpath
import re
import shutil


def locate_item(root, slug):
    file_path = root + '/items/todo-' + slug + '.md'
    dir_path = root + '/items/todo-' + slug
    if os.path.isfile(file_path):
        old_rel = 'items/todo-' + slug + '.md'
        new_rel = 'archive/done-' + slug + '.md'
    elif os.path.isdir(dir_path):
        old_rel = 'items/todo-' + slug
        new_rel = 'archive/done-' + slug
    else:
        raise ValueError('item not found: ' + slug)
    if os.path.exists(root + '/' + new_rel):
        raise ValueError('archive target exists: ' + new_rel)
    return (old_rel, new_rel)


def move_item(root, old_rel, new_rel):
    src = root + '/' + old_rel
    dst = root + '/' + new_rel
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.move(src, dst)
    return None


def remove_pending_row(text, old_rel):
    kept_lines = []
    removed = 0
    for line in text.split('\n'):
        if not line.lstrip().startswith('|'):
            kept_lines.append(line)
            continue
        targets = re.findall(r'\]\(([^)\s]+)\)', line)
        match = False
        for target in targets:
            target = target.split('#', 1)[0]
            if target == old_rel or target.startswith(old_rel + '/'):
                match = True
                break
        if match:
            removed += 1
        else:
            kept_lines.append(line)
    return ('\n'.join(kept_lines), removed)


def pending_title(text, old_rel):
    # First cell of the pending-table row that links to old_rel (the item's title), '' when none.
    for line in text.split('\n'):
        if not line.lstrip().startswith('|'):
            continue
        for target in re.findall(r'\]\(([^)\s]+)\)', line):
            target = target.split('#', 1)[0]
            if target == old_rel or target.startswith(old_rel + '/'):
                cells = line.strip().strip('|').split('|')
                return cells[0].strip()
    return ''


def append_done_row(text, header, label, target, date, basis, title=''):
    lines = text.split('\n')
    i = -1
    for index in range(len(lines)):
        if lines[index].strip() == header.strip():
            i = index
            break
    if i == -1:
        raise ValueError('header not found')
    j = i
    for index in range(i + 1, len(lines)):
        if lines[index].lstrip().startswith('|'):
            j = index
        else:
            break
    cell = header.strip()
    if cell.startswith('|'):
        cell = cell[1:]
    if cell.endswith('|'):
        cell = cell[:-1]
    names = [part.strip() for part in cell.split('|')]
    values = []
    has_item = False
    has_file = '\u6a94\u6848' in names
    for name in names:
        lower = name.lower()
        if name == '\u65e5\u671f' or name == '\u5b8c\u6210\u65e5\u671f':
            values.append(date)
        elif (name == '\u9805\u76ee' or lower == 'item') and has_file:
            has_item = True
            values.append(title or label)
        elif name == '\u9805\u76ee' or lower == 'item':
            has_item = True
            values.append('[`' + label + '`](' + target + ')')
        elif name == '\u6458\u8981':
            values.append(date + ' ' + basis)
        elif name == '\u6a94\u6848':
            values.append('[' + target + '](' + target + ')')
        elif name == '\u8aaa\u660e' or name == '\u7d50\u6848\u4f9d\u64da':
            values.append(basis)
        else:
            values.append('')
    if not has_item:
        raise ValueError('no item column in header')
    row = '| ' + ' | '.join(values) + ' |'
    lines.insert(j + 1, row)
    return '\n'.join(lines)


def rewrite_links(text, file_dir, old_rel, new_rel):
    def repl(match):
        target = match.group(1)
        if '://' in target or target.startswith('#') or target.startswith('mailto:'):
            return '](' + target + ')'
        if '#' in target:
            path, frag = target.split('#', 1)
            frag = '#' + frag
        else:
            path, frag = target, ''
        resolved = posixpath.normpath(posixpath.join(file_dir, path))
        if resolved == old_rel or resolved.startswith(old_rel + '/'):
            new_resolved = new_rel + resolved[len(old_rel):]
            new_target = posixpath.relpath(new_resolved, file_dir or '.') + frag
            return '](' + new_target + ')'
        return '](' + target + ')'

    return re.sub(r'\]\(([^)\s]+)\)', repl, text)


def rewrite_links_in_tree(root, old_rel, new_rel):
    changed_count = 0
    for dirpath, dirnames, filenames in os.walk(root):
        if '.git' in dirnames:
            dirnames.remove('.git')
        if '.prl' in dirnames:
            try:
                dirnames.remove('.prl')
            except ValueError:
                pass
        for filename in filenames:
            if not filename.endswith('.md'):
                continue
            path = os.path.join(dirpath, filename)
            try:
                with open(path, encoding='utf-8', newline='') as f:
                    text = f.read()
            except Exception:
                continue
            file_dir = os.path.relpath(dirpath, root).replace(os.sep, '/')
            if file_dir == '.':
                file_dir = ''
            new_text = rewrite_links(text, file_dir, old_rel, new_rel)
            if new_text != text:
                with open(path, 'w', encoding='utf-8', newline='') as f:
                    f.write(new_text)
                changed_count += 1
    return changed_count


def sync_heading_counts(text):
    lines = text.split('\n')
    n = len(lines)
    i = 0
    while i < n:
        if re.match(r'^\s*\|', lines[i]) and i + 1 < n:
            sep = lines[i + 1]
            if re.match(r'^\s*\|[\s:|-]+\|\s*$', sep) and '-' in sep:
                last = i + 1
                j = i + 2
                while j < n and re.match(r'^\s*\|', lines[j]):
                    last = j
                    j += 1
                rows = last - i - 1
                h = i - 1
                while h >= 0 and not re.match(
                        r'^\s{0,3}#{1,6}\s', lines[h].rstrip('\r')):
                    h -= 1
                if h >= 0:
                    raw = lines[h]
                    stripped = raw.rstrip('\r')
                    m = re.search(
                        r'[\uff08(]\s*(\d+)\s*\u9805\s*[\uff09)]', stripped)
                    if m and int(m.group(1)) != rows:
                        updated = (stripped[:m.start(1)] + str(rows)
                                   + stripped[m.end(1):])
                        lines[h] = updated + raw[len(stripped):]
                i = last + 1
                continue
        i += 1
    return '\n'.join(lines)


DONE_HEADER = "| \u9805\u76ee | \u5b8c\u6210\u65e5\u671f | \u8aaa\u660e |"

# Archive prefixes of asset-set section 1 (Archive-only prefixes). check_archive_prefixes.py
# compares this set with the one asset-set currently defines.
ARCHIVE_PREFIXES = ("done", "dropped", "merged")


def retarget(new_rel, prefix):
    # locate_item always builds archive/done-<slug>; swap in the chosen prefix.
    return "archive/" + prefix + "-" + new_rel[len("archive/done-"):]


# Column names of the done-index table (date, item, basis), in either layout.
DATE_NAMES = ("\u65e5\u671f", "\u5b8c\u6210\u65e5\u671f")
ITEM_NAMES = ("\u9805\u76ee", "item")
BASIS_NAMES = ("\u8aaa\u660e", "\u7d50\u6848\u4f9d\u64da")
# Layout without a date column: item title, summary (date and basis), file link.
SUMMARY_NAME = "\u6458\u8981"
FILE_NAME = "\u6a94\u6848"


def infer_base(root, text, explicit):
    # The folder (relative to root) that holds items/ and archive/: "" for a
    # root-style project, "runtime" and the like otherwise. Fail closed.
    if explicit is not None:
        base = explicit.strip("/")
        if not (os.path.isdir(root + "/" + base + "/items") or os.path.isdir(root + "/" + base + "/archive")):
            raise ValueError("no items/ or archive/ under base: " + (base or "."))
        return base
    found = set()
    for m in re.finditer(r"\]\(((?:[^)\s/#]+/)*)(?:items|archive)/", text):
        prefix = m.group(1).rstrip("/")
        if os.path.isdir(root + "/" + prefix + "/items") or os.path.isdir(root + "/" + prefix + "/archive"):
            found.add(prefix)
    if len(found) > 1:
        raise ValueError("ambiguous base: " + ", ".join(sorted(found)))
    if found:
        return found.pop()
    if os.path.isdir(root + "/items") or os.path.isdir(root + "/archive"):
        return ""
    raise ValueError("cannot infer base: no items/ or archive/ found")


def table_columns(header):
    cells = header.strip()
    if cells.startswith("|"):
        cells = cells[1:]
    if cells.endswith("|"):
        cells = cells[:-1]
    return [c.strip().lower() for c in cells.split("|")]


def find_done_header(text, head):
    # Header line of the done-index table: the last table with date, item and
    # basis columns that already has a row linking into <head>archive/, else the
    # last table with those columns. None when there is no such table.
    lines = text.split("\n")
    marker = "](" + head + "archive/"
    found = None
    fallback = None
    i = 0
    while i + 1 < len(lines):
        sep = lines[i + 1]
        if lines[i].lstrip().startswith("|") and re.match(r"^\s*\|[\s:|-]+\|\s*$", sep) and "-" in sep:
            names = table_columns(lines[i])
            j = i + 2
            linked = False
            while j < len(lines) and lines[j].lstrip().startswith("|"):
                if marker in lines[j]:
                    linked = True
                j += 1
            if ((any(n in DATE_NAMES for n in names) and any(n in ITEM_NAMES for n in names)
                    and any(n in BASIS_NAMES for n in names))
                    or (SUMMARY_NAME in names and FILE_NAME in names and any(n in ITEM_NAMES for n in names))):
                fallback = lines[i]
                if linked:
                    found = lines[i]
            i = j
        else:
            i += 1
    return found or fallback


def locate_rename(work, slug):
    # done-todo-<slug> -> done-<slug>, a file or a folder, relative to the base folder.
    file_path = work + "/archive/done-todo-" + slug + ".md"
    dir_path = work + "/archive/done-todo-" + slug
    if os.path.isfile(file_path):
        old_rel = "archive/done-todo-" + slug + ".md"
        new_rel = "archive/done-" + slug + ".md"
    elif os.path.isdir(dir_path):
        old_rel = "archive/done-todo-" + slug
        new_rel = "archive/done-" + slug
    else:
        raise ValueError("archived item not found: done-todo-" + slug)
    if os.path.exists(work + "/" + new_rel):
        raise ValueError("rename target exists: " + new_rel)
    return (old_rel, new_rel)


def parse_args(argv):
    opts = {"prefix": "done", "base": None, "rename": False}
    pos = []
    k = 0
    while k < len(argv):
        a = argv[k]
        if a in ("--prefix", "--base"):
            if k + 1 >= len(argv):
                return None
            opts[a[2:]] = argv[k + 1]
            k += 2
        elif a == "--rename":
            opts["rename"] = True
            k += 1
        else:
            pos.append(a)
            k += 1
    return pos, opts


def main(argv):
    import datetime
    import sys
    usage = ("usage: archive_item.py <project-root> <slug> <basis (no pipe, one line)> [--prefix " + "|".join(ARCHIVE_PREFIXES)
             + "] [--base <folder>]\n       archive_item.py <project-root> <slug> --rename [--base <folder>]\n")
    parsed = parse_args(argv)
    if parsed is None:
        sys.stderr.write(usage)
        return 2
    pos, opts = parsed
    prefix = opts["prefix"]
    rename = opts["rename"]
    if len(pos) != (2 if rename else 3) or prefix not in ARCHIVE_PREFIXES or (rename and prefix != "done"):
        sys.stderr.write(usage)
        return 2
    if not rename and any(c in pos[2] for c in "|\r\n"):
        sys.stderr.write(usage)
        return 2
    root, slug = pos[0], pos[1]
    state_path = root + "/STATE.md"
    with open(state_path, encoding="utf-8", newline="") as fh:
        text = fh.read()
    try:
        base = infer_base(root, text, opts["base"])
    except ValueError as err:
        sys.stderr.write(str(err) + "\n")
        return 2
    head = base + "/" if base else ""
    work = root + "/" + base if base else root
    try:
        if rename:
            old_rel, new_rel = locate_rename(work, slug)
        else:
            old_rel, new_rel = locate_item(work, slug)
            new_rel = retarget(new_rel, prefix)
            if os.path.exists(work + "/" + new_rel):
                raise ValueError("archive target exists: " + new_rel)
    except ValueError as err:
        sys.stderr.write(str(err) + "\n")
        return 1
    full_old, full_new = head + old_rel, head + new_rel
    if rename:
        move_item(work, old_rel, new_rel)
        changed = rewrite_links_in_tree(root, full_old, full_new)
        print("RENAMED " + full_old + " -> " + full_new + " files_relinked=" + str(changed))
        return 0
    basis = pos[2]
    title = pending_title(text, full_old)
    text, removed = remove_pending_row(text, full_old)
    if removed == 0:
        sys.stderr.write("no STATE.md table row links to " + full_old + "\n")
        return 1
    if new_rel.endswith(".md"):
        label, target = new_rel[len("archive/"):], full_new
    else:
        label, target = new_rel[len("archive/"):] + "/item.md", full_new + "/item.md"
    header = find_done_header(text, head) or DONE_HEADER
    try:
        text = append_done_row(text, header, label, target, datetime.date.today().isoformat(), basis, title)
    except ValueError as err:
        sys.stderr.write("done index: " + str(err) + "\n")
        return 1
    text = sync_heading_counts(text)
    with open(state_path, "w", encoding="utf-8", newline="") as fh:
        fh.write(text)
    move_item(work, old_rel, new_rel)
    changed = rewrite_links_in_tree(root, full_old, full_new)
    print("ARCHIVED " + full_old + " -> " + full_new + " rows_removed=" + str(removed) + " files_relinked=" + str(changed))
    return 0


if __name__ == "__main__":
    import sys
    sys.exit(main(sys.argv[1:]))
