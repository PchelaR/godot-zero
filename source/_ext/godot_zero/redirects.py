import json
from html import escape
from pathlib import Path
from posixpath import dirname, relpath

from sphinx.application import Sphinx

MOVED_PREFIXES = {"2d/maze/": "game/", "2d/defense/": "defense/", "2d/recipes/": "recipes/"}
MOVED_BASICS = ("area", "character_body", "rigid_body", "shaders", "tilemap")
REMOVED_SHADER_PAGES = (
    "index",
    "objects/index",
    "objects/card",
    "objects/dissolve",
    "objects/fire",
    "screen/index",
    "screen/crt",
    "screen/shockwave",
    "screen/swirl",
)


def write_redirects(app: Sphinx, exception: Exception | None) -> None:
    if exception is not None or app.builder.name != "html":
        return
    docs = app.env.found_docs
    moves = {
        previous + name.removeprefix(current): name
        for current, previous in MOVED_PREFIXES.items()
        for name in sorted(docs)
        if name.startswith(current)
    }
    moves.update({f"basics/{name}": f"2d/basics/{name}" for name in MOVED_BASICS})
    moves = {old: new for old, new in moves.items() if old not in docs and new in docs}
    redirects = moves.copy()
    if "2d/recipes/index" in docs:
        redirects.update(
            {
                f"recipes/shaders/{name}": "2d/recipes/index"
                for name in REMOVED_SHADER_PAGES
                if f"recipes/shaders/{name}" not in docs
            }
        )

    outdir = Path(app.outdir)
    for old, new in redirects.items():
        page = outdir / f"{old}.html"
        page.parent.mkdir(parents=True, exist_ok=True)
        relative = relpath(f"{new}.html", dirname(old) or ".")
        target = escape(relative, quote=True)
        page.write_text(
            '<!doctype html><html lang="ru"><meta charset="utf-8">'
            "<title>Страница переехала</title>"
            f'<link rel="canonical" href="{target}">'
            f"<script>location.replace({json.dumps(relative)} + location.search + location.hash)</script>"
            f'<meta http-equiv="refresh" content="0; url={target}">'
            f'<p><a href="{target}">Перейти к статье</a></p></html>',
            encoding="utf-8",
        )

    static = outdir / "_static"
    static.mkdir(exist_ok=True)
    (static / "page-moves.js").write_text(
        "window.godotPageMoves = Object.fromEntries(\n"
        f"  Object.entries({json.dumps(moves, sort_keys=True)}).map(([old, current]) => [old, current].map(\n"
        '    (page) => new URL(`../${page}.html`, document.currentScript.src).pathname.replace(/index\\.html$/, "")\n'
        "  ))\n"
        ");\n",
        encoding="utf-8",
    )
