# run_mapper.py
"""
UNav Mapping Batch Runner

Usage:
    python run_mapper.py

This script batch-processes all mapping jobs as specified in mapping_config.py.
"""

import importlib
import subprocess

# Import config module (must be in the same directory or Python path)
config = importlib.import_module("mapping_config")

def main():
    for place in config.PLACES:
        for building in config.BUILDINGS:
            for floor in config.FLOORS:
                print("---------------------------------------------")
                print(f">> Mapping: Place={place} | Building={building} | Floor={floor}")
                print("---------------------------------------------")
                result = subprocess.run([
                    "python", "-m", "unav.run_mapping",
                    config.DATA_TEMP_ROOT,
                    config.DATA_FINAL_ROOT,
                    config.FEATURE_MODEL,
                    place,
                    building,
                    floor,
                ])
                if result.returncode != 0:
                    print(f"❌ Mapping failed for {place}-{building}-{floor}")
                    exit(result.returncode)
                print("")
    print("✅ All mapping jobs finished successfully.")

if __name__ == "__main__":
    main()
