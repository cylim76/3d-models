"""Retain three distinct successful snapshots per type and design, on main only."""
import argparse
import json
import os
import subprocess
import time

from design_cache import KEY

REF = "refs/heads/main"
SCOPES = {"preview": ("views", "colors"), "print": ("print",)}


def obsolete(caches, scope):
    groups = {}
    for item in sorted(caches, key=lambda x: (x["created_at"], x["id"]), reverse=True):
        key = KEY.fullmatch(item["key"])
        if not key or item["ref"] != REF or key[1] not in SCOPES[scope]:
            continue
        seen = groups.setdefault((key[1], key[2]), set())
        if key[3] in seen or len(seen) >= 3:
            yield item
        else:
            seen.add(key[3])


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("scope", choices=SCOPES)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    if os.getenv("GITHUB_REF") != REF or os.getenv("GITHUB_REPOSITORY") != "cylim76/3d-models":
        parser.error("Only the main branch of cylim76/3d-models can prune its caches.")
    url = "repos/cylim76/3d-models/actions/caches"
    # Finish pagination before deleting by immutable ID. Never delete by prefix.
    pages = json.loads(subprocess.check_output([
        "gh", "api", "--paginate", "--slurp", f"{url}?ref=refs%2Fheads%2Fmain&per_page=100",
    ]))
    items = {x["id"]: x for page in pages for x in page["actions_caches"]}
    for entry in obsolete(items.values(), args.scope):
        print("Expired snapshot:", entry["key"], entry["id"])
        if args.apply:
            subprocess.run(["gh", "api", "--method", "DELETE", f"{url}/{int(entry['id'])}"], check=True)
            time.sleep(1)


if __name__ == "__main__":
    main()
