#
# SPDX-License-Identifier: MIT
#

from subprocess import Popen, PIPE

from oeqa.runtime.case import OERuntimeTestCase
from oeqa.core.decorator.oetimeout import OETimeout
import re
import time

class FreeRTOSTest(OERuntimeTestCase):

    @OETimeout(15)
    def test_freertos_periodic(self):
        # Send empty string which allows us to read the output of the RTOS serial console
        cmd = ''
        # Look for Periodic task which runs every 10 seconds, so there
        # should be one printed on the serial console since the timeout is 15
        pattern = 'Periodic task 10 secs'

        # Send it raw, so it does not look for echo $?, it just looks at the output

        # The following statement needs to be True:
        # 10 secs < run_serial timeout < test timeout
        # This will cause the run_serial function to return before the test times out,
        # but it will have run long enough for the pattern to be found in its output.
        status, output = self.target.runner.run_serial(cmd,raw=True, timeout=12)
        match = bool(re.search(pattern,output))
        self.assertEqual(match, True)
        if self.td["MACHINE"] in ("qemuarm", "qemuarm64", "qemuriscv32", "qemuriscv64", "qemux86"):
            self.assertGreaterEqual(output.count("Task1\r\n"), 5, output)

    @OETimeout(35)
    def test_freertos_pc_tick_timing(self):
        if self.td["MACHINE"] != "qemux86":
            self.skipTest("Checks the PC BSP's calibrated APIC clock")

        runner = self.target.runner
        original_pattern = runner.boot_patterns["search_cmd_finished"]
        samples = {"Task1\r\n": [], "Periodic task 10 secs\r\n": []}
        deadline = time.monotonic() + 30
        try:
            runner.boot_patterns["search_cmd_finished"] = "|".join(
                re.escape(marker) for marker in samples)
            while time.monotonic() < deadline:
                status, output = runner.run_serial(
                    "", raw=True, timeout=min(12, deadline - time.monotonic()))
                observed = time.monotonic()
                for marker, timestamps in samples.items():
                    timestamps.extend([observed] * output.count(marker))
                if all(len(timestamps) >= 2 for timestamps in samples.values()):
                    break
        finally:
            runner.boot_patterns["search_cmd_finished"] = original_pattern

        for marker, expected in (("Task1\r\n", 2), ("Periodic task 10 secs\r\n", 10)):
            timestamps = samples[marker]
            self.assertGreaterEqual(len(timestamps), 2, repr(samples))
            for previous, current in zip(timestamps, timestamps[1:]):
                with self.subTest(task=marker, interval=current - previous):
                    self.assertAlmostEqual(current - previous, expected,
                                           delta=expected * 0.2)
