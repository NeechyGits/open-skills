#!/bin/sh
# Build the renderer. Run from video-src/src.
cd "$(dirname "$0")" && swiftc -O -swift-version 5 -o render core.swift logo.swift scenes1.swift scenes2.swift scenes3.swift scenes4.swift social.swift main.swift
