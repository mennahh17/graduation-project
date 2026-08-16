"""
PHASE 1: Dataset Analysis
Analyzes the uploaded plant disease dataset automatically.
Run: python phase1_dataset_analysis.py --dataset_path /path/to/dataset
"""

import os
import sys
import argparse
import hashlib
import json
import warnings
warnings.filterwarnings("ignore")

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
import seaborn as sns
from pathlib import Path
from PIL import Image
from tqdm import tqdm
from collections import Counter, defaultdict

# ── Config ─────────────────────────────────────────────────────────────────────
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".bmp", ".tiff", ".webp"}
OUTPUT_DIR = Path("analysis_output")


# ── Helpers ────────────────────────────────────────────────────────────────────
def compute_hash(path: Path) -> str:
    h = hashlib.md5()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()


def is_image_valid(path: Path) -> bool:
    try:
        with Image.open(path) as img:
            img.verify()
        return True
    except Exception:
        return False


def collect_images(dataset_path: Path):
    records = []
    for cls_dir in sorted(dataset_path.iterdir()):
        if not cls_dir.is_dir():
            continue
        cls_name = cls_dir.name
        images = [p for p in cls_dir.iterdir() if p.suffix.lower() in SUPPORTED_EXTENSIONS]
        for img_path in images:
            records.append({"class": cls_name, "path": img_path})
    return records


def analyze_images(records):
    results = []
    hash_map = defaultdict(list)

    for rec in tqdm(records, desc="Analyzing images"):
        path = rec["path"]
        valid = is_image_valid(path)
        h = compute_hash(path) if valid else None
        size = path.stat().st_size
        w = h_px = None
        if valid:
            try:
                with Image.open(path) as img:
                    w, h_px = img.size
            except Exception:
                valid = False
        if h:
            hash_map[h].append(str(path))
        results.append({
            "class": rec["class"],
            "path": str(path),
            "valid": valid,
            "hash": h,
            "size_bytes": size,
            "width": w,
            "height": h_px,
        })
    return results, hash_map


def find_duplicates(hash_map):
    return {h: paths for h, paths in hash_map.items() if len(paths) > 1}


# ── Reports ────────────────────────────────────────────────────────────────────
def generate_charts(df: pd.DataFrame, output_dir: Path):
    output_dir.mkdir(parents=True, exist_ok=True)

    # 1. Class distribution bar chart
    class_counts = df[df["valid"]].groupby("class").size().sort_values(ascending=False)
    fig, ax = plt.subplots(figsize=(16, 6))
    colors = sns.color_palette("husl", len(class_counts))
    bars = ax.bar(range(len(class_counts)), class_counts.values, color=colors)
    ax.set_xticks(range(len(class_counts)))
    ax.set_xticklabels(class_counts.index, rotation=45, ha="right", fontsize=9)
    ax.set_ylabel("Image Count")
    ax.set_title("Class Distribution — Plant Disease Dataset", fontsize=14, fontweight="bold")
    for bar, val in zip(bars, class_counts.values):
        ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 5,
                str(val), ha="center", va="bottom", fontsize=8)
    plt.tight_layout()
    fig.savefig(output_dir / "class_distribution.png", dpi=150)
    plt.close(fig)

    # 2. Pie chart — healthy vs diseased
    labels_lower = class_counts.index.str.lower()
    healthy_count = class_counts[labels_lower.str.contains("healthy")].sum()
    diseased_count = class_counts[~labels_lower.str.contains("healthy")].sum()
    fig, ax = plt.subplots(figsize=(7, 7))
    ax.pie([healthy_count, diseased_count],
           labels=["Healthy", "Diseased"],
           autopct="%1.1f%%",
           colors=["#4CAF50", "#F44336"],
           startangle=140,
           textprops={"fontsize": 13})
    ax.set_title("Healthy vs Diseased Split", fontsize=14, fontweight="bold")
    fig.savefig(output_dir / "healthy_vs_diseased.png", dpi=150)
    plt.close(fig)

    # 3. Image size scatter
    valid_df = df[df["valid"] & df["width"].notna()].copy()
    fig, ax = plt.subplots(figsize=(8, 6))
    sc = ax.scatter(valid_df["width"], valid_df["height"], alpha=0.3, s=10, c="steelblue")
    ax.set_xlabel("Width (px)")
    ax.set_ylabel("Height (px)")
    ax.set_title("Image Dimensions Distribution", fontsize=14, fontweight="bold")
    plt.tight_layout()
    fig.savefig(output_dir / "image_dimensions.png", dpi=150)
    plt.close(fig)

    # 4. Class imbalance heatmap (ratio)
    mean_count = class_counts.mean()
    imbalance_ratio = (class_counts / mean_count).round(2)
    fig, ax = plt.subplots(figsize=(5, max(4, len(imbalance_ratio) // 2)))
    sns.heatmap(imbalance_ratio.values.reshape(-1, 1),
                annot=True, fmt=".2f",
                yticklabels=imbalance_ratio.index,
                xticklabels=["Ratio to Mean"],
                cmap="RdYlGn", center=1.0, ax=ax,
                linewidths=0.5)
    ax.set_title("Class Imbalance Ratio\n(1.0 = perfectly balanced)", fontsize=12)
    plt.tight_layout()
    fig.savefig(output_dir / "class_imbalance_heatmap.png", dpi=150)
    plt.close(fig)

    print(f"[Charts] Saved 4 charts to {output_dir}/")


def print_report(df: pd.DataFrame, duplicates: dict, output_dir: Path):
    valid_df = df[df["valid"]]
    invalid_df = df[~df["valid"]]
    class_counts = valid_df.groupby("class").size().sort_values(ascending=False)

    # Detect species from class names
    species = set()
    diseases = set()
    for cls in class_counts.index:
        parts = cls.split()
        if len(parts) >= 1:
            species.add(parts[0])
        if len(parts) >= 2:
            diseases.add(" ".join(parts[1:]))

    total_dupes = sum(len(v) - 1 for v in duplicates.values())

    report = {
        "summary": {
            "total_images": len(df),
            "valid_images": len(valid_df),
            "corrupted_images": len(invalid_df),
            "duplicate_images": total_dupes,
            "num_classes": len(class_counts),
            "plant_species": sorted(species),
            "disease_categories": sorted(diseases),
        },
        "class_distribution": class_counts.to_dict(),
        "imbalance": {
            "min_class": class_counts.idxmin(),
            "min_count": int(class_counts.min()),
            "max_class": class_counts.idxmax(),
            "max_count": int(class_counts.max()),
            "imbalance_ratio": round(class_counts.max() / max(class_counts.min(), 1), 2),
        },
        "image_stats": {
            "mean_width": round(valid_df["width"].mean(), 1),
            "mean_height": round(valid_df["height"].mean(), 1),
            "mean_size_kb": round(valid_df["size_bytes"].mean() / 1024, 1),
        },
        "corrupted_files": invalid_df["path"].tolist(),
        "duplicate_groups": duplicates,
    }

    report_path = output_dir / "dataset_report.json"
    with open(report_path, "w") as f:
        json.dump(report, f, indent=2)

    print("\n" + "=" * 60)
    print("  PHASE 1 — DATASET ANALYSIS REPORT")
    print("=" * 60)
    print(f"  Total Images      : {report['summary']['total_images']}")
    print(f"  Valid Images      : {report['summary']['valid_images']}")
    print(f"  Corrupted Images  : {report['summary']['corrupted_images']}")
    print(f"  Duplicate Images  : {total_dupes}")
    print(f"  Number of Classes : {report['summary']['num_classes']}")
    print(f"  Plant Species     : {', '.join(report['summary']['plant_species'])}")
    print(f"  Imbalance Ratio   : {report['imbalance']['imbalance_ratio']:.2f}x")
    print(f"  (min={report['imbalance']['min_class']}:{report['imbalance']['min_count']}, "
          f"max={report['imbalance']['max_class']}:{report['imbalance']['max_count']})")
    print("=" * 60)
    print(f"  Full report saved: {report_path}")
    return report


# ── Clean ──────────────────────────────────────────────────────────────────────
def clean_dataset(df: pd.DataFrame, duplicates: dict, dataset_path: Path,
                  cleaned_path: Path):
    """Copy dataset to cleaned_path, removing duplicates and corrupted images."""
    import shutil

    dup_paths = set()
    for paths in duplicates.values():
        for p in paths[1:]:  # keep first, remove rest
            dup_paths.add(p)

    removed_corrupted = 0
    removed_dupes = 0
    kept = 0

    for _, row in tqdm(df.iterrows(), total=len(df), desc="Cleaning dataset"):
        src = Path(row["path"])
        rel = src.relative_to(dataset_path)
        dst = cleaned_path / rel

        if not row["valid"]:
            removed_corrupted += 1
            continue
        if str(src) in dup_paths:
            removed_dupes += 1
            continue

        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        kept += 1

    print(f"\n[Clean] Removed {removed_corrupted} corrupted, {removed_dupes} duplicates.")
    print(f"[Clean] Kept {kept} images → {cleaned_path}")


# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    parser = argparse.ArgumentParser(description="Phase 1: Dataset Analysis")
    parser.add_argument("--dataset_path", required=True, help="Root directory of dataset (one sub-dir per class)")
    parser.add_argument("--output_dir", default="analysis_output", help="Output directory for reports")
    parser.add_argument("--clean", action="store_true", help="Clean dataset (remove duplicates/corrupted)")
    parser.add_argument("--cleaned_path", default="dataset_cleaned", help="Output path for cleaned dataset")
    args = parser.parse_args()

    dataset_path = Path(args.dataset_path)
    output_dir = Path(args.output_dir)

    if not dataset_path.exists():
        print(f"ERROR: Dataset path not found: {dataset_path}")
        sys.exit(1)

    print(f"[Phase 1] Scanning dataset: {dataset_path}")
    records = collect_images(dataset_path)
    print(f"[Phase 1] Found {len(records)} image files across {len(set(r['class'] for r in records))} classes")

    print("[Phase 1] Analyzing images (hash + validation)...")
    results, hash_map = analyze_images(records)
    df = pd.DataFrame(results)

    duplicates = find_duplicates(hash_map)

    report = print_report(df, duplicates, output_dir)
    generate_charts(df[df["valid"]], output_dir)

    if args.clean:
        clean_dataset(df, duplicates, dataset_path, Path(args.cleaned_path))

    return report


if __name__ == "__main__":
    main()
