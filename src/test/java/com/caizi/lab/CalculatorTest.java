package com.caizi.lab;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class CalculatorTest {
    @Test
    void addShouldReturnSum() {
        Calculator calculator = new Calculator();
        assertEquals(5, calculator.add(2, 3));
    }

    @Test
    void divideShouldReturnQuotient() {
        Calculator calculator = new Calculator();
        assertEquals(4, calculator.divide(8, 2));
    }

    @Test
    void divideShouldRejectZeroDivisor() {
        Calculator calculator = new Calculator();
        assertThrows(IllegalArgumentException.class, () -> calculator.divide(8, 0));
    }
}

