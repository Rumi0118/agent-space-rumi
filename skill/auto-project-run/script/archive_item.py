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


def append_done_row(text, header, label, target, date, basis):
    lines = text.split('\n')
    i = None
    for index, line in enumerate(lines):
        if line.strip() == header.strip():
            i = index
            break
    if i is None:
        raise ValueError('header not found')
    j = i
    for index in range(i + 1, len(lines)):
        if lines[index].lstrip().startswith('|'):
            j = index
        else:
            break
    row = '| [`' + label + '`](' + target + ') | ' + date + ' | ' + basis + ' |'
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


def main(argv):
    import datetime
    import sys
    usage = "usage: archive_item.py <project-root> <slug> <basis (no pipe, one line)> [--prefix " + "|".join(ARCHIVE_PREFIXES) + "]\n"
    prefix = "done"
    if len(argv) == 5 and argv[3] == "--prefix":
        prefix = argv[4]
        argv = argv[:3]
    if len(argv) != 3 or any(c in argv[2] for c in "|\r\n") or prefix not in ARCHIVE_PREFIXES:
        sys.stderr.write(usage)
        return 2
    root, slug, basis = argv
    old_rel, new_rel = locate_item(root, slug)
    new_rel = retarget(new_rel, prefix)
    if os.path.exists(root + "/" + new_rel):
        sys.stderr.write("archive target exists: " + new_rel + "\n")
        return 1
    state_path = root + "/STATE.md"
    with open(state_path, encoding="utf-8", newline="") as fh:
        text = fh.read()
    text, removed = remove_pending_row(text, old_rel)
    if removed == 0:
        sys.stderr.write("no STATE.md table row links to " + old_rel + "\n")
        return 1
    if new_rel.endswith(".md"):
        label, target = new_rel[len("archive/"):], new_rel
    else:
        label, target = new_rel[len("archive/"):] + "/item.md", new_rel + "/item.md"
    text = append_done_row(text, DONE_HEADER, label, target, datetime.date.today().isoformat(), basis)
    text = sync_heading_counts(text)
    with open(state_path, "w", encoding="utf-8", newline="") as fh:
        fh.write(text)
    move_item(root, old_rel, new_rel)
    changed = rewrite_links_in_tree(root, old_rel, new_rel)
    print("ARCHIVED " + old_rel + " -> " + new_rel + " rows_removed=" + str(removed) + " files_relinked=" + str(changed))
    return 0


if __name__ == "__main__":
    import sys
    sys.exit(main(sys.argv[1:]))
