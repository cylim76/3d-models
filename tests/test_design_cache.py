"""Offline checks for the design cache. No remote writes or printer calls."""
from pathlib import Path
import shutil
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase, main
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))

import design_cache as dc
import print_state
import registry
from prune_design_cache import obsolete, REF


class Retention(TestCase):
    def test_scoped_and_distinct(self):
        def cache(number, group="views-001-A", revision=None, ref=REF):
            rev = revision or number
            return dict(id=number, ref=ref, created_at=str(number).zfill(4),
                        key=f"{dc.PREFIX}{group}-{rev:064x}-{number}-1")

        rows = [cache(i) for i in range(1, 6)]
        rows += [cache(6, revision=5), cache(7, ref="refs/heads/work")]
        rows += [cache(8, "colors-001-A"), cache(9, "views-002-A"), cache(10, "views-001-B")]
        rows += [cache(i, "print-001-A") for i in range(11, 15)]
        rows += [dict(cache(15), key="print-files-v2-Linux-123-1"), dict(cache(16), key="other")]
        self.assertEqual({x["id"] for x in obsolete(rows, "preview")}, {1, 2, 5})
        self.assertEqual({x["id"] for x in obsolete(rows, "print")}, {11})
        self.assertFalse(list(obsolete(rows[:3], "preview")))


class ModelCache(TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for module in (dc, registry, print_state, dc.print_job, dc.render):
            swap = patch.object(module, "ROOT", self.root)
            swap.start()
            self.addCleanup(swap.stop)
        for name, p in {"PLAN": "plan.json", "STAGE": "staged", "OUTPUT": "gallery",
                        "SITE": "gallery/pages"}.items():
            swap = patch.object(dc, name, self.root / p)
            swap.start()
            self.addCleanup(swap.stop)
        for name in ("scripts/setup-cad-renderer.sh", "tools/render.py", "tools/preview_dimensions.py",
                     "tools/dimension_drawing.py", "tools/package_3mf.py", "tools/color_preview.py",
                     "tools/pack_previews.py", "libraries/part.scad"):
            target = self.root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(name)
        self.models = []
        for ident in ("001-A", "002-A"):
            folder = self.root / ident
            folder.mkdir()
            (folder / "model.scad").write_text("use <../libraries/part.scad>\ncube(1);")
            info = {"id": ident, "version": "0.1", "print_views": ["base"],
                    "views": [{"id": "base", "source": "model.scad", "title": "盒"}]}
            dc.write_json(folder / "design.json", info)
            job = {"objects": [{"file": "models/base.stl", "filament": "part"}],
                   "filaments": {"part": {"preset": "Generic PLA", "color": "red"}}}
            dc.write_json(folder / "print/print-job.json", job)
            self.models.append(({}, {}, folder, info))
        swap = patch.object(dc, "catalogue", lambda: self.models)
        swap.start()
        self.addCleanup(swap.stop)

    def signatures(self):
        return {(e["design"], e["kind"]): e["signature"]
                for scope in ("print", "preview") for e in dc.plan(scope, version="test")}

    def test_incremental_inputs(self):
        old = self.signatures()

        def changed():
            return {k for k, v in self.signatures().items() if v != old[k]}

        a = self.root / "001-A"
        (a / "README.md").write_text("text only")
        self.assertEqual(changed(), set())
        job = a / "print/print-job.json"
        job.write_text(job.read_text().replace("red", "blue"))
        self.assertEqual(changed(), {("001-A", "print")})
        (a / "model.scad").write_text("use <../libraries/part.scad>\ncube(2);")
        self.assertEqual(changed(), {("001-A", k) for k in ("print", "views", "colors")})
        (self.root / "libraries/part.scad").write_text("module part() {}")
        self.assertEqual(changed(), set(old))

    def test_print_only_verified_current_tasks(self):
        e, = dc.plan("print", "001-A")
        dc.hydrate([e])
        self.assertEqual(len(e["tasks"]), 2)
        history = self.root / "001-A/output/print-toolkit"
        for i, (task, sig) in enumerate(e["tasks"].items()):
            run = history / str(i)
            dc.write_json(run / "input/job.json", {})
            dc.write_json(run / "result/report.json", {})
            (run / "toolkit.log").write_text("should not be cached")
            dc.write_json(run / "integration.json", dict(design="001-A", task_id=task,
                          status="sliced_verified", fingerprint=sig, version="0.1",
                          inputs={"input/job.json": dc.digest(run / "input/job.json")},
                          artifacts={"result/report.json": dc.digest(run / "result/report.json")}))
        dc.write_json(history / "old/integration.json", {"status": "failed"})
        self.assertEqual(dc.stage([e]), [e])
        payload = self.root / e["path"] / "files"
        self.assertEqual({x.name for x in payload.iterdir()}, {"0", "1"})
        self.assertFalse(list(payload.rglob("*.log")))
        shutil.rmtree(history)
        e["matched"] = e["prefix"] + e["signature"] + "-12-1"
        dc.hydrate([e])
        self.assertTrue(e["hit"])
        self.assertEqual(dc.stage([e]), [])
        self.assertTrue((history / "0/input/job.json").is_file())
        e["hit"] = False
        original = dc.read(history / "0/integration.json")
        for status in ("pending_slice", "failed"):
            dc.write_json(history / "0/integration.json", dict(original, status=status))
            self.assertFalse(dc.stage([e]))
        dc.write_json(history / "0/integration.json", original)
        (history / "0/input/job.json").write_text("bad")
        self.assertFalse(dc.stage([e]))

    def test_bad_archive_and_color_failure(self):
        e = dc.plan("preview", "002-A", "test")[1]
        dc.hydrate([e])
        dc.write_json(dc.SITE / "catalogue.json",
                      {"designs": [{"id": "002-A", "views": [{"id": "base", "color": "blue"}]}]})
        dc.write_json(dc.OUTPUT / "color-failures.json", ["002-A"])
        self.assertFalse(dc.stage([e]))
        dc.write_json(dc.OUTPUT / "color-failures.json", [])
        self.assertEqual(dc.stage([e]), [e])
        (self.root / e["path"] / "files/views.json").write_text("invalid")
        e["matched"] = e["prefix"] + e["signature"] + "-11-1"
        dc.hydrate([e])
        self.assertFalse(e["hit"])


if __name__ == "__main__":
    main()
