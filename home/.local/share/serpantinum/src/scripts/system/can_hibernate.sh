#!/usr/bin/env bash
if "$HOME/.local/bin/check-hibernation" --quiet; then echo yes; else echo no; fi
