import importlib.machinery
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
loader = importlib.machinery.SourceFileLoader("helper", str(ROOT / "bin/weather-widget"))
spec = importlib.util.spec_from_loader("helper", loader)
helper = importlib.util.module_from_spec(spec)
loader.exec_module(helper)


class Fallback(unittest.TestCase):
    def fetch_failing(self, previous=None):
        with tempfile.TemporaryDirectory() as directory:
            state = Path(directory) / "state.json"
            if previous is not None:
                state.write_text(json.dumps(previous))
            with patch.object(helper, "STATE_DIR", Path(directory)), patch.object(helper, "STATE_FILE", state), \
                    patch.object(helper, "get_location_info", return_value=("Somewhere", 1.0, 2.0)), \
                    patch.object(helper.urllib.request, "urlopen", side_effect=OSError("offline")):
                result = helper.fetch_weather()
                self.assertEqual(json.loads(state.read_text()), result)
                return result

    def test_failure_without_history_reports_no_reading(self):
        result = self.fetch_failing()
        self.assertEqual(result["status"], "error")
        self.assertIsNone(result["currentTemp"])
        self.assertEqual(result["forecast"], [])

    def test_failure_keeps_last_reading_marked_stale(self):
        previous = {"status": "ok", "currentTemp": 8, "condition": "Mainly Clear", "forecast": [{"time": "03h", "temp": 7}]}
        result = self.fetch_failing(previous)
        self.assertEqual((result["status"], result["stale"], result["currentTemp"]), ("stale", True, 8))
        self.assertEqual(result["error"], "OSError")


if __name__ == "__main__":
    unittest.main()
