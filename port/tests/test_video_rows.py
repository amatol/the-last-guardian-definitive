# SPDX-License-Identifier: GPL-2.0-or-later
"""The launcher's three video rows (Upscale method, Upscale quality, Anti-aliasing) with the Arico Engine:
all three are usable, as in its in-game menu (work issue 188), and a pick lands in tlg.ini preset/upscaler."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'launcher'))

from tlg_launcher import AA_CHOICES, METHOD_OFF, METHODS, backend_video_choice  # noqa: E402

M = [value for _, value in METHODS]
A = [value for _, value in AA_CHOICES]


class BackendVideoRows(unittest.TestCase):
    def test_picking_an_upscale_method_upscales(self):
        # native FSR 4 AA, method row set to FSR 4: Quality (preset 1), upscaler FSR 4
        self.assertEqual(backend_video_choice((0, 'fsr4'), M.index('fsr4'), -1, A.index('fsr4')), (1, 'fsr4'))
        # native DLAA, method row set to FSR 4 (the AA row still shows DLAA): FSR 4 upscaling
        self.assertEqual(backend_video_choice((0, 'dlss'), M.index('fsr4'), -1, A.index('dlss')), (1, 'fsr4'))

    def test_quality_row_sets_the_render_size(self):
        self.assertEqual(backend_video_choice((1, 'fsr4'), M.index('fsr4'), 2, A.index('fsr4')), (3, 'fsr4'))

    def test_method_off_draws_at_the_output_size(self):
        self.assertEqual(backend_video_choice((2, 'fsr4'), METHOD_OFF, 1, A.index('fsr4')), (0, 'fsr4'))

    def test_anti_aliasing_row_switches_the_upscaler_and_keeps_the_size(self):
        self.assertEqual(backend_video_choice((2, 'fsr4'), M.index('fsr4'), 1, A.index('dlss')), (2, 'dlss'))
        # at the output size it stays the anti-aliasing
        self.assertEqual(backend_video_choice((0, 'dlss'), METHOD_OFF, -1, A.index('fsr3')), (0, 'fsr3'))

    def test_aa_kinds_without_upscaling_go_to_the_output_size(self):
        for kind in ('none', 'off', 'taa'):
            self.assertEqual(backend_video_choice((2, 'fsr4'), M.index('fsr4'), 1, A.index(kind)), (0, kind), kind)


if __name__ == '__main__':
    unittest.main()
