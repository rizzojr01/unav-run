#!/usr/bin/env python3
"""
Run UNav mapping stages 3-5 (feature extraction, matching, triangulation).

Usage:
  python run_mapper_stage35.py <data_temp_root> <data_final_root> <feature_model> <place> <building> <floor>
"""

import sys
import time

from unav.config import UNavConfig
from unav.mapper.feature_extractor import extract_features_from_dir
from unav.mapper.matcher import generate_and_stream_colmap
from unav.mapper.colmap_triangulator import run_colmap_triangulation


def parse_args():
    if len(sys.argv) != 7:
        print(
            f"Usage: python {sys.argv[0]} "
            "<data_temp_root> <data_final_root> <feature_model> <place> <building> <floor>"
        )
        sys.exit(1)
    return sys.argv[1:]


def main():
    data_temp_root, data_final_root, feature_model, place, building, floor = parse_args()

    cfg = UNavConfig(
        data_temp_root=data_temp_root,
        data_final_root=data_final_root,
        mapping_place=place,
        mapping_building=building,
        mapping_floor=floor,
        global_descriptor_model=feature_model,
    ).mapping_config

    print("Starting UNav mapping stages 3-5...")

    t0 = time.time()
    extract_features_from_dir(cfg)
    print(f"[Stage 3] Feature extraction completed in {time.time() - t0:.2f} seconds.")

    t1 = time.time()
    verified_pairs = generate_and_stream_colmap(cfg)
    print(
        f"[Stage 4] Feature matching and verification completed in "
        f"{time.time() - t1:.2f} seconds. Verified pairs: {len(verified_pairs)}"
    )

    t2 = time.time()
    run_colmap_triangulation(cfg)
    print(f"[Stage 5] COLMAP triangulation completed in {time.time() - t2:.2f} seconds.")

    print("UNav mapping stages 3-5 finished.")


if __name__ == "__main__":
    main()
