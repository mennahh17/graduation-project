"""
generate_extra_diagrams.py
Generates four additional diagrams for PlantX graduation project documentation.
Output directory: C:/Users/menna/Downloads/
"""

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import matplotlib.patches as FancyBboxPatch
import numpy as np
import os

OUT = r"C:\Users\menna\Downloads"

# ─────────────────────────────────────────────────────────────────────────────
# 1. MODEL COMPARISON — grouped bar chart
# ─────────────────────────────────────────────────────────────────────────────
def make_model_comparison():
    models = ['EfficientNetB0', 'MobileNetV2', 'ResNet50', 'VGG16', 'InceptionV3']
    accuracy = [95.6, 91.2, 92.8, 90.1, 93.5]
    params   = [5.3,  3.4,  25.6, 138.0, 23.9]
    latency  = [180,  120,  350,  520,  310]
    size_mb  = [17,   14,   50,   110,  48]

    fig, axes = plt.subplots(2, 2, figsize=(14, 10))
    fig.suptitle('Model Comparison: EfficientNetB0 vs. Alternatives', fontsize=16, fontweight='bold', y=1.02)

    x = np.arange(len(models))
    colors = ['#2E7D32', '#81C784', '#EF9A9A', '#F44336', '#FF8F00']

    # Accuracy
    ax = axes[0, 0]
    bars = ax.bar(x, accuracy, color=colors, edgecolor='white', linewidth=1.2)
    ax.set_title('Test Accuracy (%)', fontweight='bold', fontsize=13)
    ax.set_ylabel('Accuracy (%)')
    ax.set_xticks(x)
    ax.set_xticklabels(models, rotation=20, ha='right', fontsize=10)
    ax.set_ylim(85, 100)
    ax.axhline(95.6, color='#2E7D32', linestyle='--', linewidth=1.2, alpha=0.6)
    for bar, val in zip(bars, accuracy):
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.1,
                f'{val}%', ha='center', va='bottom', fontsize=10, fontweight='bold')
    ax.grid(axis='y', alpha=0.3)

    # Parameters
    ax = axes[0, 1]
    bars = ax.bar(x, params, color=colors, edgecolor='white', linewidth=1.2)
    ax.set_title('Parameters (Millions)', fontweight='bold', fontsize=13)
    ax.set_ylabel('Parameters (M)')
    ax.set_xticks(x)
    ax.set_xticklabels(models, rotation=20, ha='right', fontsize=10)
    for bar, val in zip(bars, params):
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.5,
                f'{val}M', ha='center', va='bottom', fontsize=10, fontweight='bold')
    ax.grid(axis='y', alpha=0.3)

    # Inference Latency
    ax = axes[1, 0]
    bars = ax.bar(x, latency, color=colors, edgecolor='white', linewidth=1.2)
    ax.set_title('Inference Latency (ms) — Mid-range Android', fontweight='bold', fontsize=13)
    ax.set_ylabel('Latency (ms)')
    ax.set_xticks(x)
    ax.set_xticklabels(models, rotation=20, ha='right', fontsize=10)
    for bar, val in zip(bars, latency):
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 2,
                f'{val}ms', ha='center', va='bottom', fontsize=10, fontweight='bold')
    ax.grid(axis='y', alpha=0.3)

    # Model Size
    ax = axes[1, 1]
    bars = ax.bar(x, size_mb, color=colors, edgecolor='white', linewidth=1.2)
    ax.set_title('Model Size (MB) — Float16 TFLite', fontweight='bold', fontsize=13)
    ax.set_ylabel('Size (MB)')
    ax.set_xticks(x)
    ax.set_xticklabels(models, rotation=20, ha='right', fontsize=10)
    for bar, val in zip(bars, size_mb):
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.5,
                f'{val}MB', ha='center', va='bottom', fontsize=10, fontweight='bold')
    ax.grid(axis='y', alpha=0.3)

    # Legend
    legend_patches = [mpatches.Patch(color=colors[i], label=models[i]) for i in range(len(models))]
    fig.legend(handles=legend_patches, loc='lower center', ncol=5, bbox_to_anchor=(0.5, -0.04),
               fontsize=10, frameon=True, edgecolor='gray')

    plt.tight_layout()
    out_path = os.path.join(OUT, 'model_comparison.png')
    plt.savefig(out_path, dpi=150, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Saved: {out_path}")


# ─────────────────────────────────────────────────────────────────────────────
# 2. PRECISION / RECALL / F1 — per-class grouped bar chart
# ─────────────────────────────────────────────────────────────────────────────
def make_precision_recall_f1():
    classes = [
        'Apple Scab', 'Apple Black Rot', 'Apple Cedar Rust', 'Apple Healthy',
        'Potato Early Blight', 'Potato Late Blight', 'Potato Healthy',
        'Tomato Bact. Spot', 'Tomato Early Blight', 'Tomato Late Blight',
        'Tomato Leaf Mold', 'Tomato Sept. Spot', 'Tomato Spider Mites',
        'Tomato Target Spot', 'Tomato YLCV', 'Tomato Mosaic Virus', 'Tomato Healthy'
    ]
    precision = [0.96, 0.97, 0.98, 0.97, 0.94, 0.95, 0.89, 0.95, 0.93, 0.94,
                 0.96, 0.94, 0.93, 0.92, 0.97, 0.90, 0.96]
    recall    = [0.95, 0.96, 0.97, 0.98, 0.93, 0.94, 0.86, 0.94, 0.92, 0.94,
                 0.95, 0.93, 0.92, 0.91, 0.97, 0.88, 0.96]
    f1        = [0.96, 0.97, 0.98, 0.97, 0.94, 0.95, 0.87, 0.95, 0.93, 0.94,
                 0.96, 0.94, 0.93, 0.92, 0.97, 0.89, 0.96]

    x = np.arange(len(classes))
    width = 0.28

    fig, ax = plt.subplots(figsize=(18, 7))
    bars1 = ax.bar(x - width, precision, width, label='Precision', color='#1976D2', alpha=0.85)
    bars2 = ax.bar(x,         recall,    width, label='Recall',    color='#388E3C', alpha=0.85)
    bars3 = ax.bar(x + width, f1,        width, label='F1-Score',  color='#F57C00', alpha=0.85)

    ax.set_title('Per-Class Precision, Recall, and F1-Score — 17-Class PlantX Test Set',
                 fontsize=14, fontweight='bold')
    ax.set_ylabel('Score', fontsize=12)
    ax.set_xlabel('Disease Class', fontsize=12)
    ax.set_xticks(x)
    ax.set_xticklabels(classes, rotation=45, ha='right', fontsize=9)
    ax.set_ylim(0.80, 1.02)
    ax.axhline(0.955, color='gray', linestyle='--', linewidth=1, alpha=0.5, label='Macro F1 = 0.955')
    ax.legend(fontsize=11, loc='lower right')
    ax.grid(axis='y', alpha=0.3)

    plt.tight_layout()
    out_path = os.path.join(OUT, 'precision_recall_f1.png')
    plt.savefig(out_path, dpi=150, bbox_inches='tight', facecolor='white')
    plt.close()
    print(f"Saved: {out_path}")


# ─────────────────────────────────────────────────────────────────────────────
# 3. DEPLOYMENT ARCHITECTURE
# ─────────────────────────────────────────────────────────────────────────────
def make_deployment_arch():
    fig, ax = plt.subplots(figsize=(14, 7))
    ax.set_xlim(0, 14)
    ax.set_ylim(0, 7)
    ax.axis('off')
    ax.set_facecolor('#FAFAFA')
    fig.patch.set_facecolor('#FAFAFA')

    def box(x, y, w, h, text, color='#2E7D32', textcolor='white', fontsize=10, subtext=None):
        rect = plt.Rectangle((x, y), w, h, linewidth=2, edgecolor=color,
                               facecolor=color, zorder=3, alpha=0.9)
        ax.add_patch(rect)
        ty = y + h/2 + (0.15 if subtext else 0)
        ax.text(x + w/2, ty, text, ha='center', va='center',
                fontsize=fontsize, color=textcolor, fontweight='bold', zorder=4)
        if subtext:
            ax.text(x + w/2, y + h/2 - 0.25, subtext, ha='center', va='center',
                    fontsize=8, color=textcolor, style='italic', zorder=4)

    def arrow(x1, y1, x2, y2, label=''):
        ax.annotate('', xy=(x2, y2), xytext=(x1, y1),
                    arrowprops=dict(arrowstyle='->', color='#37474F', lw=2), zorder=5)
        if label:
            mx, my = (x1+x2)/2, (y1+y2)/2
            ax.text(mx, my+0.15, label, ha='center', fontsize=8, color='#37474F', style='italic')

    # ML Training Pipeline (top row)
    ax.text(7, 6.6, 'ML Training Pipeline (Kaggle / Colab)', ha='center', fontsize=12,
            fontweight='bold', color='#1B5E20')
    ax.text(7, 0.25, 'Cloud Services (Firebase / Cloudinary)', ha='center', fontsize=11,
            fontweight='bold', color='#0D47A1')

    box(0.3,  5.0, 2.0, 0.9, 'Developer\nWorkstation', '#455A64')
    box(2.9,  5.0, 2.0, 0.9, 'Kaggle\nTraining (T4x2)', '#1565C0')
    box(5.5,  5.0, 2.0, 0.9, 'TFLite\nExport', '#2E7D32')
    box(8.1,  5.0, 2.0, 0.9, 'GitHub /\nLocal Build', '#6A1B9A')
    box(10.7, 5.0, 2.0, 0.9, 'Flutter\nBuild (APK)', '#E65100')
    box(12.5, 3.7, 1.2, 2.2, 'Android\nDevice', '#C62828', fontsize=9)

    arrow(2.3, 5.45, 2.9, 5.45, 'Training Data')
    arrow(4.9, 5.45, 5.5, 5.45, '.tflite')
    arrow(7.5, 5.45, 8.1, 5.45, 'Asset')
    arrow(10.1, 5.45, 10.7, 5.45, 'dart/flutter')
    arrow(12.7, 5.0, 13.1, 4.7)

    # Cloud services (bottom row)
    box(1.0, 0.9, 2.4, 1.0, 'Firebase Auth', '#0D47A1', fontsize=10)
    box(4.0, 0.9, 2.4, 1.0, 'Cloud Firestore', '#0D47A1', fontsize=10)
    box(7.0, 0.9, 2.4, 1.0, 'Cloudinary CDN', '#00695C', fontsize=10)

    # Bidirectional arrows from device to cloud
    arrow(13.0, 3.7, 2.2, 1.9, 'Auth')
    arrow(13.0, 3.5, 5.2, 1.9, 'History')
    arrow(13.0, 3.3, 8.2, 1.9, 'Images')

    # Horizontal bracket for ML pipeline
    ax.plot([0.3, 12.7], [4.85, 4.85], color='#1B5E20', lw=1.5, ls='--', alpha=0.5)
    ax.plot([0.3, 12.7], [6.0, 6.0], color='#1B5E20', lw=1.5, ls='--', alpha=0.5)

    # Bracket for cloud
    ax.plot([0.8, 9.6], [0.75, 0.75], color='#0D47A1', lw=1.5, ls='--', alpha=0.5)
    ax.plot([0.8, 9.6], [2.05, 2.05], color='#0D47A1', lw=1.5, ls='--', alpha=0.5)

    plt.tight_layout()
    out_path = os.path.join(OUT, 'deployment_arch.png')
    plt.savefig(out_path, dpi=150, bbox_inches='tight', facecolor='#FAFAFA')
    plt.close()
    print(f"Saved: {out_path}")


# ─────────────────────────────────────────────────────────────────────────────
# 4. SEVERITY ANALYSIS PIPELINE
# ─────────────────────────────────────────────────────────────────────────────
def make_severity_analysis():
    fig, ax = plt.subplots(figsize=(13, 4))
    ax.set_xlim(0, 13)
    ax.set_ylim(0, 4)
    ax.axis('off')
    ax.set_facecolor('#FAFAFA')
    fig.patch.set_facecolor('#FAFAFA')

    steps = [
        ('Leaf Image\n(RGB)', 0.8, '#1565C0'),
        ('BGR → HSV\nConversion', 2.8, '#2E7D32'),
        ('Pixel Ratio\nAnalysis', 4.8, '#6A1B9A'),
        ('Severity\nThresholds', 6.8, '#E65100'),
        ('Severity\nLabel', 8.8, '#C62828'),
    ]

    details = [
        '224x224\nRGB input',
        'cv2.cvtColor\n(BGR2HSV)',
        'Yellow %, Brown %,\nDark %',
        'Mild <20%\nMod <50%\nSev ≥50%',
        'Mild /\nModerate /\nSevere',
    ]

    for (text, x, color), detail in zip(steps, details):
        rect = plt.Rectangle((x-0.7, 1.4), 1.4, 1.2, linewidth=2,
                               edgecolor=color, facecolor=color, alpha=0.85, zorder=3)
        ax.add_patch(rect)
        ax.text(x, 2.0, text, ha='center', va='center', fontsize=10,
                color='white', fontweight='bold', zorder=4)
        ax.text(x, 0.9, detail, ha='center', va='center', fontsize=8,
                color=color, style='italic', zorder=4)

    # Arrows
    for i, (_, x, _) in enumerate(steps[:-1]):
        ax.annotate('', xy=(x + 0.75, 2.0), xytext=(x + 0.7, 2.0),
                    arrowprops=dict(arrowstyle='->', color='#37474F', lw=2.5), zorder=5)

    # Severity output boxes
    severity_colors = ['#43A047', '#FFA726', '#E53935']
    severity_labels = ['Mild\n(< 20% affected)', 'Moderate\n(20–50%)', 'Severe\n(> 50%)']
    for i, (sc, sl) in enumerate(zip(severity_colors, severity_labels)):
        bx = 10.5 + i * 0.85
        rect2 = plt.Rectangle((bx - 0.35, 1.0 + i * 0.7 - 0.3), 0.7, 0.55,
                                linewidth=1.5, edgecolor=sc, facecolor=sc, alpha=0.75, zorder=3)
        ax.add_patch(rect2)
        ax.text(bx, 1.27 + i * 0.7 - 0.3, sl.split('\n')[0], ha='center', va='center',
                fontsize=8, color='white', fontweight='bold', zorder=4)

    # Arrow from severity label box to output boxes
    ax.annotate('', xy=(10.15, 2.0), xytext=(9.55, 2.0),
                arrowprops=dict(arrowstyle='->', color='#37474F', lw=2.5), zorder=5)

    ax.text(6.5, 3.6, 'HSV-Based Severity Estimation Pipeline', ha='center', fontsize=13,
            fontweight='bold', color='#1B5E20')

    plt.tight_layout()
    out_path = os.path.join(OUT, 'severity_analysis.png')
    plt.savefig(out_path, dpi=150, bbox_inches='tight', facecolor='#FAFAFA')
    plt.close()
    print(f"Saved: {out_path}")


if __name__ == '__main__':
    print("Generating extra diagrams...")
    make_model_comparison()
    make_precision_recall_f1()
    make_deployment_arch()
    make_severity_analysis()
    print("All diagrams generated successfully.")
