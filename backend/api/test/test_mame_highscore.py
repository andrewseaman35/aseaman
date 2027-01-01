import unittest


from mame_highscore import parsers, post_processors


class TestPostProcessors(unittest.TestCase):
    def test_multiply_ten(self):
        result = post_processors.multiply_ten(
            [{"score": -10}, {"score": 0}, {"score": 12}]
        )
        self.assertEqual(result, [{"score": -100}, {"score": 0}, {"score": 120}])


class TestParsers(unittest.TestCase):
    def test_default_chr(self):
        result = parsers.default_chr(
            [48, 49, 50, 51, 52, 52],
            [0, 3, 4],
        )
        self.assertEqual(result, "034")

    def test_default_int(self):
        result = parsers.default_int(
            [48, 49, 50, 51, 52, 52],
            [0, 3, 4],
        )
        self.assertEqual(result, 34)

    def test_hex_to_int(self):
        result = parsers.hex_to_int(
            [17, 18, 19, 20, 21],
            [0, 3, 4],
        )
        self.assertEqual(result, 111415)

    def test_galaga_score(self):
        # One digit per byte, 0x24 = blank tile for leading zeros.
        data = [0x24, 2, 0, 0, 0, 0, 0x24, 0x24, 5, 4, 3, 0]
        self.assertEqual(parsers.galaga_score(data, range(0, 6)), 20000)
        self.assertEqual(parsers.galaga_score(data, range(6, 12)), 5430)
        self.assertEqual(parsers.galaga_score([0x24] * 6, range(6)), 0)

    def test_gyruss_user(self):
        self.assertEqual(parsers.gyruss_user([0x34, 0x03, 0xC1], [0, 1, 2]), "ACS")
        self.assertEqual(parsers.gyruss_user([0xD7, 0xD3, 0xB1], [0, 1, 2]), "K.O")

    def test_galaga_user(self):
        result = parsers.galaga_user(
            [12, 18, 33, 22, 15],
            [0, 2, 3],
        )
        self.assertEqual(result, "CXM")
