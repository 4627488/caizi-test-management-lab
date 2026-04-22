package com.caizi.lab;

public class NameFormatter {
    public String normalizeDisplayName(String name) {
        return name.trim().replaceAll("\\s+", " ");
    }
}

