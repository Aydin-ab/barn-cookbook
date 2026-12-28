#!/usr/bin/env python3
"""Checks each recipe's README, and builds the catalog's pages from the recipe folders.

    scripts/catalog.py          checks every recipe
    scripts/catalog.py <dir>    checks, then writes the pages and the site config to <dir>

The home page is catalog/home.md, with a card for each recipe in place of its <!-- recipes --> line. A
recipe's page is its README, with an inputs table and its recipe.toml added.
"""

import html
import re
import shutil
import sys
import tomllib
from pathlib import Path

COOKBOOK = "barn-cookbook"
REPO = "https://github.com/Aydin-ab/barn-cookbook"
BARN_DOCS = "https://aydin-ab.github.io/barn/"
NAME = re.compile(r"[a-z0-9][a-z0-9-]*")  # Barn's rule for recipe names
HEADING = re.compile(r"(#{1,6}) +(.+?)")
LINK = re.compile(r"\]\(([^)\s]+)\)")
SCHEME = re.compile(r"[a-zA-Z][a-zA-Z0-9+.-]*:")
SIBLING = re.compile(r"\.\./([a-z0-9][a-z0-9-]*)/?(?:README\.md)?(#[^)]*)?")
SECTIONS = ("Requirements", "Usage")
ADDED = ("Inputs", "Source")
MARKER = "<!-- recipes -->"

ROOT = Path(__file__).resolve().parent.parent


def outline(lines):
    """Each heading outside a code block, as (line number, level, title)."""
    found, fence = [], ""
    for number, line in enumerate(lines):
        stripped = line.lstrip()
        if fence:
            if stripped.startswith(fence):
                fence = ""
        elif stripped.startswith(("```", "~~~")):
            fence = stripped[:3]
        elif m := HEADING.fullmatch(line.rstrip()):
            found.append((number, len(m[1]), m[2]))
    return found


def section(lines, heads, title):
    """The text of one ## section."""
    starts = [number for number, level, _ in heads if level <= 2]
    start = next(number for number, level, t in heads if level == 2 and t == title)
    end = next((n for n in starts if n > start), len(lines))
    return "\n".join(lines[start + 1 : end])


def local(link):
    return not (SCHEME.match(link) or link.startswith(("#", "/")))


def problems(folder, names):
    name, found = folder.name, []
    if not NAME.fullmatch(name):
        found.append("isn't a recipe name: use lowercase letters, digits and hyphens")
    try:
        recipe = tomllib.loads((folder / "recipe.toml").read_text())
    except FileNotFoundError:
        return found + ["no recipe.toml"]
    except tomllib.TOMLDecodeError as e:
        return found + [f"recipe.toml is bad TOML: {e}"]
    if not recipe.get("description"):
        found.append("recipe.toml has no description, which its card shows")
    try:
        lines = (folder / "README.md").read_text().splitlines()
    except FileNotFoundError:
        return found + ["no README.md: CONTRIBUTING.md says what goes in one"]
    heads = outline(lines)
    if not lines or lines[0] != f"# {name}":
        found.append(f"README.md must start with the line # {name}")
    if sum(level == 1 for _, level, _ in heads) > 1:
        found.append("README.md has a second # heading: use ## for its sections")
    titles = [t for _, level, t in heads if level == 2]
    for title in SECTIONS:
        if title not in titles:
            found.append(f"README.md has no ## {title} section")
        elif titles.count(title) > 1:
            found.append(f"README.md has {titles.count(title)} ## {title} sections")
    if all(titles.count(t) == 1 for t in SECTIONS):
        if titles.index("Requirements") > titles.index("Usage"):
            found.append("README.md has ## Usage before ## Requirements")
        if f"{COOKBOOK}/{name}" not in section(lines, heads, "Usage"):
            found.append(f"README.md's ## Usage never names {COOKBOOK}/{name}")
    for title in ADDED:
        if title in titles:
            found.append(f"README.md has a ## {title} section, which the catalog adds from recipe.toml")
    for link in LINK.findall("\n".join(lines)):
        if not local(link):
            continue
        sibling = SIBLING.fullmatch(link)
        if sibling and sibling[1] not in names or not sibling and not (folder / link.split("#")[0]).exists():
            found.append(f"README.md links to {link}, which doesn't exist")
    return found


def target(link, name, names):
    if not local(link):
        return link
    sibling = SIBLING.fullmatch(link)
    if sibling and sibling[1] in names:
        return f"{sibling[1]}.md{sibling[2] or ''}"
    return f"{REPO}/blob/main/recipes/{name}/{link}"


def table(rows):
    cells = [[c.replace("|", "\\|") for c in row] for row in rows]
    lines = ["| " + " | ".join(row) + " |" for row in cells]
    lines.insert(1, "|" + "---|" * len(rows[0]))
    return "\n".join(lines) + "\n"


def page(folder, names):
    name = folder.name
    source = (folder / "recipe.toml").read_text()
    inputs = tomllib.loads(source).get("inputs", {})
    body = "\n".join((folder / "README.md").read_text().splitlines()[1:])
    body = LINK.sub(lambda m: f"]({target(m[1], name, names)})", body)
    if inputs:
        rows = [("Input", "Default", "What it is")]
        for key, spec in inputs.items():
            default = f"`{spec['default']}`" if "default" in spec else "Required"
            rows.append((f"`{key}`", default, spec["description"][:1].upper() + spec["description"][1:]))
        before, usage, after = body.partition("\n## Usage\n")
        body = f"{before.rstrip()}\n\n## Inputs\n\n{table(rows)}{usage}{after}"
    return (
        f"# {name}\n{body.rstrip()}\n\n## Source\n\n"
        f'```toml title="recipe.toml"\n{source.rstrip()}\n```\n\n'
        f"All its files are [on GitHub]({REPO}/tree/main/recipes/{name}).\n"
    )


def card(name, recipe):
    description = html.escape(recipe["description"])
    return (
        f'<a class="recipe-card" href="recipes/{name}/" title="{description}">'
        f'<span class="name">{name}</span><span class="text">{description}</span></a>'
    )


def build(out, folders):
    names = {f.name for f in folders}
    recipes = {f.name: tomllib.loads((f / "recipe.toml").read_text()) for f in folders}
    pages = out / "pages"
    shutil.rmtree(pages, ignore_errors=True)
    shutil.copytree(ROOT / "catalog" / "assets", pages / "assets")
    (pages / "recipes").mkdir()
    for folder in folders:
        (pages / "recipes" / f"{folder.name}.md").write_text("---\nhide:\n  - navigation\n---\n\n" + page(folder, names))
    home = (ROOT / "catalog" / "home.md").read_text()
    if MARKER not in home:
        sys.exit(f"catalog/home.md has no {MARKER} line for the recipe cards")
    cards = "\n".join(card(f.name, recipes[f.name]) for f in folders)
    (pages / "index.md").write_text(home.replace(MARKER, f'<div class="recipe-cards">\n{cards}\n</div>'))
    nav = ["", "docs_dir: pages", "nav:", f"  - Docs: {BARN_DOCS}", "  - Cookbook:", "      - index.md", "      - Recipes:"]
    nav += [f"          - {f.name}: recipes/{f.name}.md" for f in folders]
    config = (ROOT / "catalog" / "mkdocs.yml").read_text().rstrip()
    (out / "mkdocs.yml").write_text(config + "\n" + "\n".join(nav) + "\n")


def main(args):
    folders = sorted(p for p in (ROOT / "recipes").iterdir() if p.is_dir())
    names = {f.name for f in folders}
    failed = False
    for folder in folders:
        found = problems(folder, names)
        for problem in found:
            print(f"FAIL  recipes/{folder.name}: {problem}", file=sys.stderr)
        if found:
            failed = True
        else:
            print(f"ok    recipes/{folder.name}/README.md")
    if failed:
        return 1
    if args:
        build(Path(args[0]), folders)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
