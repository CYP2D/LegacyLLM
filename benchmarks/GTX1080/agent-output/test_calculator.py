"""Unit tests for calculator.py."""

import unittest

import calculator


class TestCalculator(unittest.TestCase):
    def test_add(self):
        self.assertEqual(calculator.add(2, 3), 5)
        self.assertEqual(calculator.add(-2, 3), 1)
        self.assertEqual(calculator.add(1.5, 2.5), 4.0)
        self.assertEqual(calculator.add(0, 0), 0)

    def test_subtract(self):
        self.assertEqual(calculator.subtract(5, 3), 2)
        self.assertEqual(calculator.subtract(2, 5), -3)
        self.assertEqual(calculator.subtract(1.5, 0.5), 1.0)
        self.assertEqual(calculator.subtract(0, 0), 0)

    def test_multiply(self):
        self.assertEqual(calculator.multiply(4, 3), 12)
        self.assertEqual(calculator.multiply(-4, 3), -12)
        self.assertEqual(calculator.multiply(1.5, 2), 3.0)
        self.assertEqual(calculator.multiply(0, 5), 0)

    def test_divide(self):
        self.assertEqual(calculator.divide(9, 3), 3.0)
        self.assertEqual(calculator.divide(-9, 3), -3.0)
        self.assertEqual(calculator.divide(1, 4), 0.25)
        self.assertEqual(calculator.divide(0, 5), 0.0)

    def test_divide_by_zero_raises(self):
        with self.assertRaises(ZeroDivisionError) as ctx:
            calculator.divide(10, 0)
        self.assertEqual(str(ctx.exception), "Cannot divide by zero")

    def test_divide_by_zero_float_raises(self):
        with self.assertRaises(ZeroDivisionError):
            calculator.divide(10, 0.0)


if __name__ == "__main__":
    unittest.main()
