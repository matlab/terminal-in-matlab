// Copyright 2026 The MathWorks, Inc.

package main

import (
	"regexp"
	"runtime"
	"strconv"
)

// sizeProbeInput returns shell input that prints the PTY size: `stty size`
// on Unix shells and `mode con` in cmd.exe on Windows (ConPTY).
func sizeProbeInput() string {
	if runtime.GOOS == "windows" {
		return "mode con\r\n"
	}
	return "echo SZ=$(stty size | tr ' ' x)\n"
}

var (
	unixSizeRe    = regexp.MustCompile(`SZ=(\d+)x(\d+)`)
	windowsSizeRe = regexp.MustCompile(`(?s)Lines:\s+(\d+).*?Columns:\s+(\d+)`)
)

// parseProbedSize extracts rows and cols from the output of sizeProbeInput.
// The echoed command line itself never matches because it has no digits
// where the size goes.
func parseProbedSize(out string) (rows, cols int, ok bool) {
	re := unixSizeRe
	if runtime.GOOS == "windows" {
		re = windowsSizeRe
	}
	m := re.FindAllStringSubmatch(out, -1)
	if len(m) == 0 {
		return 0, 0, false
	}
	last := m[len(m)-1]
	rows, _ = strconv.Atoi(last[1])
	cols, _ = strconv.Atoi(last[2])
	return rows, cols, true
}
