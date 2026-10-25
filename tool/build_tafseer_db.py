#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Alias script for tool/import_tafseer.py
"""
import sys
import os

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SCRIPT_DIR)

from import_tafseer import main

if __name__ == "__main__":
    main()
