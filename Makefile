SHELL := /bin/bash

DAY ?=
SAMPLE ?=
SAMPLE_FLAG := $(if $(SAMPLE),-s,)
COMPARE_DIR := .build/compare

.PHONY: help build run test bench py new fetch compare clean

help:
	@echo "make new DAY=3       scaffold Day03.swift, day03.py, and a sample file"
	@echo "make fetch DAY=3     download input and the puzzle page"
	@echo "make run DAY=3       debug build, both parts"
	@echo "make run DAY=3 SAMPLE=1  run against the sample"
	@echo "make test            swift test (answers-driven suite)"
	@echo "make bench DAY=3     release build with timings"
	@echo "make py DAY=3        run the Python implementation"
	@echo "make compare DAY=3   run Swift and Python quietly and diff"
	@echo "make build           swift build"
	@echo "make clean           swift package clean"

build:
	swift build

run:
	swift run aoc $(DAY) $(SAMPLE_FLAG)

test:
	swift test

bench:
	swift run -c release aoc $(DAY) --timing

py:
	python3 python/main.py $(DAY) $(SAMPLE_FLAG)

new:
	@if [[ -z "$(DAY)" ]]; then echo "error: set DAY, e.g. make new DAY=3" >&2; exit 2; fi
	@./Scripts/new_day.sh $(DAY)

fetch:
	@./Scripts/fetch_input.sh $(DAY)

compare:
	@mkdir -p $(COMPARE_DIR)
	@set +e; \
	swift run --quiet aoc $(DAY) -q $(SAMPLE_FLAG) > $(COMPARE_DIR)/swift.out 2> $(COMPARE_DIR)/swift.err; \
	swift_status=$$?; \
	python3 python/main.py $(DAY) -q $(SAMPLE_FLAG) > $(COMPARE_DIR)/python.out 2> $(COMPARE_DIR)/python.err; \
	python_status=$$?; \
	set -e; \
	if [[ $$swift_status -ne 0 || $$python_status -ne 0 ]]; then \
		echo "compare failed: swift exit=$$swift_status, python exit=$$python_status" >&2; \
		echo "--- swift stderr ---" >&2; cat $(COMPARE_DIR)/swift.err >&2; \
		echo "--- python stderr ---" >&2; cat $(COMPARE_DIR)/python.err >&2; \
		exit 1; \
	fi; \
	if [[ ! -s $(COMPARE_DIR)/swift.out || ! -s $(COMPARE_DIR)/python.out ]]; then \
		echo "compare failed: one side produced no output (unimplemented day?)" >&2; \
		exit 1; \
	fi; \
	if diff -u $(COMPARE_DIR)/python.out $(COMPARE_DIR)/swift.out; then \
		echo "match: Swift and Python agree$(if $(DAY), for day $(DAY),)"; \
	else \
		echo "compare failed: outputs differ (python above, swift below)" >&2; \
		exit 1; \
	fi

clean:
	swift package clean
