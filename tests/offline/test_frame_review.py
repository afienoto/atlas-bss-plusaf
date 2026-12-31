"""Run the self-contained analyzer in Chromium offline. Compare the actual downloads with FFprobe."""
import argparse
from fractions import Fraction
import json
from pathlib import Path
import shutil
from statistics import median
import subprocess
import tempfile
import time
import unittest

from playwright.sync_api import expect, sync_playwright


ROOT = Path(__file__).resolve().parents[2]
HTML = ROOT / "offline/frame-review.html"
PRIVATE_CLIP = None
STRESS = False


def probe(path):
    """Read packet presentation timestamps independently of the HTML parser."""
    data = subprocess.run([
        "ffprobe", "-v", "error", "-protocol_whitelist", "file", "-f", "mov",
        "-enable_drefs", "0", "-select_streams", "v:0", "-show_entries",
        "stream=time_base,duration_ts:packet=pts", "-of", "json", str(path),
    ], timeout=60, check=False, capture_output=True)
    if data.returncode:
        raise AssertionError("FFprobe could not read the local video track")
    payload = json.loads(data.stdout)
    stream = payload["streams"][0]
    pts = sorted(p["pts"] for p in payload["packets"])
    unit = 1000 * Fraction(stream["time_base"])
    intervals = [(b - a) * unit for a, b in zip(pts, pts[1:])]
    ordered = sorted(intervals)
    typical = median(intervals)
    cutoff = typical * 3 / 2
    gaps = [i for i, length in enumerate(intervals) if length > cutoff]

    def percentile(p):
        return ordered[(p * len(ordered) + 99) // 100 - 1]

    def mark(i):
        return {"frame": i + 1, "offsetMs": float((pts[i] - pts[0]) * unit)}

    return {
        "reportFormat": "plusaf.frame-timing.v1",
        "frames": len(pts), "intervals": len(intervals),
        "durationMs": float(stream["duration_ts"] * unit),
        "medianMs": float(typical), "p95Ms": float(percentile(95)),
        "p99Ms": float(percentile(99)), "maxMs": float(max(intervals)),
        "aboveMs": {str(n): sum(d > n for d in intervals) for n in (50, 100, 250)},
        "gapThresholdMs": float(cutoff),
        "gapCount": len(gaps), "gapsTruncated": len(gaps) > 200,
        "gaps": [dict(mark(i), intervalMs=float(intervals[i])) for i in gaps[:200]],
        "marks": [],
    }, pts, unit


def fixtures(folder):
    """Generate real MP4s with FFmpeg. No client, account, network or saved recording is needed."""
    def encode(name, source, *args):
        subprocess.run([
            "ffmpeg", "-loglevel", "error", "-nostdin", "-f", "lavfi", "-i", source,
            "-threads", "1", *args, "-metadata", "title=private-title", str(folder / (name + ".mp4")),
        ], check=True, timeout=80)

    pattern = "testsrc2=size=160x96:rate=60:duration="
    h264 = ("-c:v", "libx264", "-pix_fmt", "yuv420p")
    encode("constant", pattern + "2", *h264, "-bf", "0")
    encode("threshold", pattern + "2", *h264, "-bf", "0",
           "-vf", "setpts=2*N+floor(N/4)", "-fps_mode", "vfr")
    encode("variable", pattern + "3", *h264, "-bf", "3", "-movflags", "+faststart",
           "-vf", "select='not(between(n,45,49)+between(n,88,95)+between(n,119,136))'", "-fps_mode", "vfr")
    encode("gaps", "color=size=64x64:rate=60:duration=21", *h264, "-bf", "0",
           "-vf", "select='not(eq(mod(n,5),3))'", "-fps_mode", "vfr")
    encode("one", pattern + "0.01", *h264, "-frames:v", "1")
    encode("part2", pattern + "1", "-c:v", "mpeg4", "-bf", "0")
    encode("fragmented", pattern + "1", *h264, "-movflags", "+frag_keyframe+empty_moov")
    encode("audio", "anullsrc=r=8000:cl=mono", "-t", "0.2", "-c:a", "aac")
    encode("signed", pattern + "1", *h264, "-bf", "3", "-movflags", "+negative_cts_offsets")
    encode("reordered", pattern + "1", *h264, "-bf", "3")
    subprocess.run([
        "ffmpeg", "-loglevel", "error", "-nostdin", "-i", str(folder / "constant.mp4"),
        "-map", "0:v", "-map", "0:v", "-c", "copy", str(folder / "multiple.mp4"),
    ], check=True, timeout=20)
    if STRESS:
        encode("large", "color=size=32x32:rate=120:duration=1000", *h264,
               "-preset", "ultrafast", "-g", "600", "-bf", "0")
        # Remux, without synthesizing sample tables or loading a million frames into Python.
        for count in (1200000, 1200001):
            path = folder / f"{count}.mp4"
            subprocess.run([
                "ffmpeg", "-loglevel", "error", "-nostdin", "-stream_loop", "10",
                "-i", str(folder / "large.mp4"), "-frames:v", str(count), "-c:v", "copy", str(path),
            ], check=True, timeout=100)
            measured = subprocess.check_output([
                "ffprobe", "-v", "error", "-protocol_whitelist", "file", "-select_streams", "v:0",
                "-show_entries", "stream=nb_frames", "-of", "csv=p=0", str(path),
            ], timeout=35)
            if int(measured) != count:
                raise AssertionError("Wrong sample count in limit fixture")


class BrowserTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.directory = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.directory.cleanup)
        cls.folder = Path(cls.directory.name)
        fixtures(cls.folder)
        manager = sync_playwright().start()
        cls.addClassCleanup(manager.stop)
        # The runner can contain both a Chromium build without H.264 and full
        # Chrome. Select on codec support, then require a real successful seek.
        for name in ("chromium", "google-chrome"):
            executable = shutil.which(name)
            if not executable:
                continue
            candidate = manager.chromium.launch(executable_path=executable, headless=True,
                                                args=["--disable-dev-shm-usage"])
            probe_page = candidate.new_page(offline=True)
            support = probe_page.evaluate(
                "(type) => document.createElement('video').canPlayType(type)", 'video/mp4; codecs="avc1.64000b"'
            )
            print(f"\n{name} {candidate.version} H.264 support = {support or 'unavailable'}", flush=True)
            probe_page.close()
            if support:
                cls.browser = candidate
                cls.addClassCleanup(candidate.close)
                break
            candidate.close()
        else:
            raise RuntimeError("The playback checks require Chrome or Chromium with H.264 support")

    def setUp(self):
        self.context = self.browser.new_context(
            offline=True, locale="en-US", has_touch=True, is_mobile=True,
            viewport={"width": 360, "height": 800}, accept_downloads=True, service_workers="block",
        )
        self.addCleanup(self.context.close)
        self.page = self.context.new_page()
        self.page.set_default_timeout(8500)
        self.requested = []
        self.exceptions = []
        self.page.on("request", lambda req: self.requested.append(req.url.split(":", 1)[0]))
        self.page.on("pageerror", lambda err: self.exceptions.append(type(err).__name__))
        self.page.on("console", lambda msg: self.exceptions.append("CSP") if "Content Security Policy" in msg.text else None)
        self.page.set_content(HTML.read_text(encoding="utf-8"))
        self.loc = self.page.locator
        expect(self.loc("#choose")).to_have_text("Choose MP4")

    def tearDown(self):
        self.assertFalse(set(self.requested) - {"blob", "data", "about"})
        self.assertEqual(self.exceptions, [])

    def clip(self, name):
        return self.folder / (name + ".mp4")

    def load(self, path, *, valid=True):
        self.page.set_input_files("#file", path)
        self.page.wait_for_selector("#review:visible,#error:visible")
        if valid:
            expect(self.loc("#error")).to_be_hidden()
            expect(self.loc("#review")).to_be_visible()
        else:
            expect(self.loc("#error")).to_be_visible()
            expect(self.loc("#review")).to_be_hidden()
            self.assertIsNone(self.loc("#clip").get_attribute("src"))
        self.assertEqual(len(self.page.workers), 0)

    def download(self):
        with self.page.expect_download() as download:
            self.page.click("#export")
        self.assertEqual(download.value.suggested_filename, "plusaf-timing.json")
        raw = download.value.path().read_text(encoding="utf-8")
        self.assertNotIn("private-title", raw)
        self.assertNotIn("file:", raw)
        self.assertNotIn("blob:", raw)
        return json.loads(raw)

    def check_values(self, actual, expected):
        if isinstance(expected, dict):
            self.assertEqual(actual.keys(), expected.keys())
            for key in expected:
                self.check_values(actual[key], expected[key])
        elif isinstance(expected, list):
            self.assertEqual(len(actual), len(expected))
            for a, b in zip(actual, expected):
                self.check_values(a, b)
        elif isinstance(expected, float):
            self.assertAlmostEqual(actual, expected, delta=0.000001)
        else:
            self.assertEqual(actual, expected)

    def check_times(self, pts, unit):
        # Compare every presentation instant, including non-gap times omitted from JSON.
        scale, ticks = self.page.evaluate("() => [current.scale, Array.from(current.ticks)]")
        self.assertEqual(len(ticks), len(pts))
        for i, (tick, base) in enumerate(zip(ticks, pts)):
            if tick * 1000 * unit.denominator != (base - pts[0]) * scale * unit.numerator:
                self.fail(f"Presentation timestamp mismatch at frame {i + 1}")
        peaks = self.page.evaluate("() => Array.from(current.peaks)")
        self.assertEqual(len(peaks), min(4096, len(pts) - 1))
        for k, index in enumerate(peaks):
            begin = (k * (len(pts) - 1) + len(peaks) - 1) // len(peaks)
            end = ((k + 1) * (len(pts) - 1) + len(peaks) - 1) // len(peaks)
            self.assertEqual(index - 1, max(range(begin, end), key=lambda i: pts[i + 1] - pts[i]))

    def test_packet_times_and_export(self):
        for name in ("constant", "variable", "signed", "reordered", "threshold", "gaps"):
            with self.subTest(encoding=name):
                path = self.clip(name)
                self.load(path)
                actual = self.download()
                expected, pts, unit = probe(path)
                self.check_times(pts, unit)
                self.check_values(actual, expected)
                if name == "variable":
                    self.assertEqual(actual["aboveMs"], {"50": 3, "100": 2, "250": 1})
                    self.assertEqual(actual["gapCount"], 3)
                elif name == "gaps":
                    self.assertTrue(actual["gapsTruncated"])
                    self.assertEqual(len(actual["gaps"]), 200)
                    expect(self.loc("#list li")).to_have_count(6)
                    self.page.click("#newer")
                    expect(self.loc("#page")).to_contain_text("2 / ")
                    self.page.click("#older")
                else:
                    self.assertEqual(actual["gapCount"], 0)
                    if name == "threshold":
                        self.assertEqual(actual["maxMs"], actual["gapThresholdMs"])

    def test_tap_step_seek_and_mark(self):
        path = self.clip("variable")
        self.load(path)
        p = self.page
        expect(self.loc("#clip")).not_to_have_js_property("readyState", 0)
        self.loc("#list button").last.tap()
        expect(self.loc("#clip")).to_have_js_property("seeking", False)
        expect(self.loc("#clip")).to_have_js_property("videoWidth", 160)
        state, playback = self.loc("#clip").evaluate("video => [video.readyState, video.currentTime]")
        self.assertGreaterEqual(state, 2)
        self.assertAlmostEqual(playback, 118 / 60, delta=0.003)
        expect(self.loc("#time")).to_have_text("00:01.967")
        self.loc("#mark").tap()
        self.loc("#previous").tap()
        expect(self.loc("#position")).to_contain_text("105 /")
        self.loc("#next").tap()
        self.loc("#next").tap()
        expect(self.loc("#position")).to_contain_text("107 /")
        self.loc("#jump").tap()
        p.fill("#seek-time", "2222")
        p.click("#seek-go")
        expect(self.loc("#seek-error")).to_be_visible()
        p.fill("#seek-time", "0,506")
        p.press("#seek-time", "Enter")
        expect(self.loc("#seek-dialog")).to_be_hidden()
        expect(self.loc("#time")).to_have_text("00:00.500")
        self.loc("#mark").tap()
        expected, _, _ = probe(path)
        expected["marks"] = [{"frame": 31, "offsetMs": 500.0},
                             {"frame": 106, "offsetMs": 118000 / 60}]
        self.check_values(self.download(), expected)
        self.loc("#list button.square").first.tap()
        self.assertEqual(len(self.download()["marks"]), 1)
        self.loc("#plot").tap()
        expect(self.loc("#time")).not_to_have_text("00:00.500")
        p.press("#scrub", "End")
        expect(self.loc("#next")).to_be_disabled()
        p.press("#scrub", "Home")
        expect(self.loc("#previous")).to_be_disabled()
        p.click("#clear")
        expect(self.loc("#home")).to_be_visible()
        self.assertIsNone(self.loc("#clip").get_attribute("src"))
        self.assertEqual(self.loc("#list li").count(), 0)
        self.assertEqual(self.loc("#summary").text_content(), "")
        self.load(self.clip("constant"))
        self.assertEqual(self.download()["marks"], [])

    def test_screen_widths_and_locale(self):
        p = self.page
        for screen in ("home", "review"):
            if screen == "review":
                self.load(self.clip("variable"))
                p.click("#mark")
            for language in ("en", "ro"):
                self.assertEqual(self.loc("html").get_attribute("lang"), language)
                for width, height in ((320, 640), (360, 800), (412, 915), (844, 390), (1440, 900)):
                    p.set_viewport_size({"width": width, "height": height})
                    sizes = p.evaluate("() => [document.documentElement.scrollWidth, innerWidth]")
                    self.assertLessEqual(sizes[0], width)
                    self.assertEqual(sizes[1], width)
                    self.assertTrue(p.evaluate("""() => Array.from(document.querySelectorAll('button'))
                        .filter(button => button.getClientRects().length)
                        .every(button => button.getBoundingClientRect().height >= 44)"""))
                p.click("#guide")
                expect(self.loc("#info")).to_be_visible()
                p.press("#close", "Escape")
                p.click("#language")
            if screen == "review":
                self.assertEqual(self.download()["marks"], [{"frame": 1, "offsetMs": 0}])

    def test_bad_files_are_rejected_without_stale_results(self):
        self.load(self.clip("variable"))
        original = self.clip("constant").read_bytes()
        path = self.folder / "private-title.mp4"
        for name in ("fragmented", "audio", "one", "multiple"):
            self.load(self.clip(name), valid=False)
        for payload in (b"", b"private-title", original[:-33], original[:50], b"\x00\x00\x00\x04moov" * 3):
            path.write_bytes(payload)
            self.load(path, valid=False)
            self.assertNotIn("private-title", self.loc("#error").inner_text())
        for box, offset, replacement in (
            (b"stts", 12, 0), (b"stts", 16, 0), (b"stsz", 12, 1200001),
            (b"stsz", 16, 0), (b"stco", 12, 0), (b"stsc", 12, 3),
            (b"dref", 20, 0), (b"elst", 20, 0),
        ):
            with self.subTest(box=box, offset=offset):
                data = bytearray(original)
                at = data.index(box) + offset
                data[at:at + 4] = replacement.to_bytes(4, "big")
                path.write_bytes(data)
                self.load(path, valid=False)
        self.load(self.clip("constant"))
        expect(self.loc("#gap-count")).to_have_text("0")

    def test_cancel_and_repeat_imports(self):
        # Thousands of valid top-level padding boxes give cancellation time to
        # race with genuine asynchronous File reads, even for a small clip.
        path = self.folder / "cancel.mp4"
        path.write_bytes(b"\x00\x00\x00\x08free" * 3700 + self.clip("constant").read_bytes())
        count = 20 if STRESS else 4
        for i in range(count):
            self.page.set_input_files("#file", path)
            self.page.click("#cancel")
            expect(self.loc("#home")).to_be_visible()
            self.load(self.clip("variable" if i % 2 else "constant"))
            expect(self.loc("#gap-count")).to_have_text("3" if i % 2 else "0")
            self.page.click("#clear")
            self.assertIsNone(self.loc("#clip").get_attribute("src"))
        self.assertEqual(len(self.page.workers), 0)
        print(f"\n{count} cancellations and {count} completed imports, no active workers")

    def test_file_replacement_and_bounds(self):
        # Even an unsupported codec must leave timestamps, navigation and export usable.
        other = self.clip("part2")
        self.load(other)
        supported = self.loc("#clip").evaluate(
            "(video, type) => video.canPlayType(type)", 'video/mp4; codecs="mp4v.20.9"'
        )
        if supported:
            expect(self.loc("#clip")).not_to_have_js_property("readyState", 0)
        else:
            expect(self.loc("#unplayable")).to_be_visible()
            expect(self.loc("#clip")).to_be_hidden()
        self.page.click("#next")
        self.page.click("#mark")
        expected, pts, unit = probe(other)
        expected["marks"] = [{"frame": 2, "offsetMs": float((pts[1] - pts[0]) * unit)}]
        self.check_values(self.download(), expected)
        self.load(self.clip("variable"))
        self.page.click("#mark")
        self.load(self.clip("constant"))
        self.assertEqual(self.download()["marks"], [])
        if STRESS:
            self.load(self.clip("1200000"))
            data = self.download()
            self.assertEqual(data["frames"], 1200000)
            self.assertEqual(data["intervals"], 1199999)
            self.assertEqual(data["gapCount"], 0)
            self.assertEqual(data["maxMs"], 8.333333)
            self.assertEqual(self.page.evaluate(
                "() => [current.ticks.byteLength, current.gaps.byteLength, current.peaks.byteLength]"
            ), [9600000, 0, 16384])
            self.page.press("#scrub", "End")
            expect(self.loc("#next")).to_be_disabled()
            self.page.press("#scrub", "Home")
            expect(self.loc("#previous")).to_be_disabled()
            for i in range(6):
                width, height = (800, 360) if i % 2 == 0 else (360, 800)
                self.page.set_viewport_size({"width": width, "height": height})
                self.loc("#plot").tap()
            self.load(self.clip("1200001"), valid=False)
            expect(self.loc("#error")).to_contain_text("exceeds")
            print("\nAccepted 1,200,000 frames and rejected 1,200,001")

    def test_additional_timestamps_and_playback(self):
        paths = [self.clip("constant")]
        if STRESS:
            paths.append(self.clip("large"))
        if PRIVATE_CLIP:
            paths.append(PRIVATE_CLIP)
        for path in paths:
            before = time.perf_counter()
            self.load(path)
            elapsed = time.perf_counter() - before
            result = self.download()
            expected, pts, unit = probe(path)
            self.check_values(result, expected)
            self.check_times(pts, unit)
            if path == self.clip("large"):
                self.assertEqual(result["frames"], 120000)
            expect(self.loc("#clip")).not_to_have_js_property("readyState", 0)
            self.page.click("#jump")
            target = round(expected["durationMs"] * 0.6, 3)
            self.page.fill("#seek-time", f"{target / 1000:.6f}")
            self.page.click("#seek-go")
            self.page.click("#mark")
            logged = self.download()
            self.assertEqual(len(logged["marks"]), 1)
            selected = logged["marks"][0]
            i = selected["frame"] - 1
            self.assertGreaterEqual(i, 0)
            self.assertLess(i, len(pts) - 1)
            self.assertLessEqual(selected["offsetMs"], target + 0.000001)
            self.assertGreater(float((pts[i + 1] - pts[0]) * unit), target)
            print(f"\nFFprobe matched {result['frames']:,} frames, {result['gapCount']} gaps, "
                  f"{elapsed:.3f}s to show results")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clip", type=Path, help="Also check a local MP4. Never pass a URL.")
    parser.add_argument("--stress", action="store_true", help="Exercise 120,000 frames and 20 replacements")
    args = parser.parse_args()
    if args.clip is not None:
        if not args.clip.is_file():
            parser.error("The local clip is unavailable")
        PRIVATE_CLIP = args.clip.resolve()
    STRESS = args.stress
    unittest.main(argv=["test_frame_review.py"], verbosity=2)
