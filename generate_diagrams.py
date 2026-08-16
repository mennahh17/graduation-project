"""Generate all missing PlantX documentation figures."""
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
import matplotlib.patheffects as pe
import numpy as np
from pathlib import Path

OUT = Path("C:/Users/menna/Downloads")
GREEN  = "#2E7D32"
LGREEN = "#A5D6A7"
BLUE   = "#1565C0"
LBLUE  = "#BBDEFB"
ORANGE = "#E65100"
LORANGE= "#FFE0B2"
GRAY   = "#37474F"
LGRAY  = "#ECEFF1"
WHITE  = "#FFFFFF"
TEAL   = "#00695C"
LTEAL  = "#B2DFDB"
PURPLE = "#4A148C"
LPURPLE= "#E1BEE7"

def save(fig, name):
    fig.savefig(OUT / name, dpi=150, bbox_inches='tight', facecolor='white')
    plt.close(fig)
    print(f"  saved {name}")

def box(ax, x, y, w, h, label, fc=LBLUE, ec=BLUE, fs=10, bold=False, radius=0.02):
    rect = FancyBboxPatch((x-w/2, y-h/2), w, h,
        boxstyle=f"round,pad={radius}", fc=fc, ec=ec, lw=1.5, zorder=3)
    ax.add_patch(rect)
    ax.text(x, y, label, ha='center', va='center', fontsize=fs,
            fontweight='bold' if bold else 'normal', wrap=True,
            zorder=4, color=GRAY)

def arrow(ax, x1, y1, x2, y2, color=GRAY, label='', lw=1.5):
    ax.annotate('', xy=(x2,y2), xytext=(x1,y1),
        arrowprops=dict(arrowstyle='->', color=color, lw=lw), zorder=2)
    if label:
        mx, my = (x1+x2)/2, (y1+y2)/2
        ax.text(mx+0.02, my, label, fontsize=8, color=color, zorder=5)

# ─────────────────────────────────────────────────────────────────────────────
# Fig 1 — Three-Tier Architecture
# ─────────────────────────────────────────────────────────────────────────────
def fig1_architecture():
    fig, ax = plt.subplots(figsize=(12, 7))
    ax.set_xlim(0, 12); ax.set_ylim(0, 7); ax.axis('off')
    ax.set_title("PlantX — Three-Tier System Architecture", fontsize=14, fontweight='bold', color=GREEN, pad=10)

    # Tier backgrounds
    for x0, x1, color, label in [
        (0.1, 3.9, "#E8F5E9", "Tier 1\nMobile Client"),
        (4.1, 7.9, "#E3F2FD", "Tier 2\nCloud Backend"),
        (8.1, 11.9, "#FFF3E0", "Tier 3\nML Pipeline"),
    ]:
        rect = FancyBboxPatch((x0, 0.3), x1-x0, 6.2, boxstyle="round,pad=0.1",
            fc=color, ec=GRAY, lw=1, alpha=0.5)
        ax.add_patch(rect)
        ax.text((x0+x1)/2, 6.3, label, ha='center', va='bottom', fontsize=9,
                fontweight='bold', color=GRAY)

    # Tier 1 boxes
    box(ax, 2, 5.2, 3.2, 0.7, "Flutter UI\n(Screens / Widgets)", fc=LGREEN, ec=GREEN, fs=9)
    box(ax, 2, 4.0, 3.2, 0.7, "Camera / Gallery\nImage Input", fc=LGREEN, ec=GREEN, fs=9)
    box(ax, 2, 2.8, 3.2, 0.7, "TFLite Inference\n(On-Device, Offline)", fc=LGREEN, ec=GREEN, fs=9, bold=True)
    box(ax, 2, 1.6, 3.2, 0.7, "Grad-CAM\nVisualizer", fc=LGREEN, ec=GREEN, fs=9)

    # Tier 2 boxes
    box(ax, 6, 5.2, 3.2, 0.7, "Firebase Auth\n(Email / OAuth)", fc=LBLUE, ec=BLUE, fs=9)
    box(ax, 6, 4.0, 3.2, 0.7, "Cloud Firestore\n(User / History DB)", fc=LBLUE, ec=BLUE, fs=9)
    box(ax, 6, 2.8, 3.2, 0.7, "Cloudinary CDN\n(Image Storage)", fc=LBLUE, ec=BLUE, fs=9)
    box(ax, 6, 1.6, 3.2, 0.7, "Firebase Storage\n(Backup)", fc=LBLUE, ec=BLUE, fs=9)

    # Tier 3 boxes
    box(ax, 10, 5.2, 3.2, 0.7, "PlantVillage Dataset\n(54,306 images)", fc=LORANGE, ec=ORANGE, fs=9)
    box(ax, 10, 4.0, 3.2, 0.7, "EfficientNetB0\nTraining (Kaggle T4×2)", fc=LORANGE, ec=ORANGE, fs=9)
    box(ax, 10, 2.8, 3.2, 0.7, "TFLite Conversion\n(Float16 Quantization)", fc=LORANGE, ec=ORANGE, fs=9)
    box(ax, 10, 1.6, 3.2, 0.7, "label.txt + .tflite\nAsset Bundle", fc=LORANGE, ec=ORANGE, fs=9)

    # Arrows tier1→tier2
    for y in [5.2, 4.0, 1.6]:
        arrow(ax, 3.6, y, 4.4, y, color=BLUE)
    arrow(ax, 4.4, 2.8, 3.6, 2.8, color=GREEN, label='model asset')

    # Arrows tier3→tier1
    ax.annotate('', xy=(3.6, 2.5), xytext=(8.4, 2.5),
        arrowprops=dict(arrowstyle='->', color=ORANGE, lw=2,
            connectionstyle='arc3,rad=-0.3'), zorder=2)
    ax.text(6, 1.1, '.tflite deployed to app', ha='center', fontsize=8, color=ORANGE)

    save(fig, "arch_diagram.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 2 — Use Case Diagram
# ─────────────────────────────────────────────────────────────────────────────
def fig2_usecase():
    fig, ax = plt.subplots(figsize=(12, 8))
    ax.set_xlim(0, 12); ax.set_ylim(0, 8); ax.axis('off')
    ax.set_title("Use Case Diagram — PlantX Mobile Application", fontsize=14, fontweight='bold', color=GREEN, pad=10)

    # System boundary
    rect = FancyBboxPatch((2.5, 0.5), 7, 7, boxstyle="round,pad=0.1",
        fc="#F9FBE7", ec=GREEN, lw=2)
    ax.add_patch(rect)
    ax.text(6, 7.3, "«system»  PlantX Application", ha='center', fontsize=11, fontweight='bold', color=GREEN)

    # Actor — Farmer
    ax.plot(0.8, 4.5, 'o', ms=18, color=BLUE, zorder=3)
    ax.plot([0.8,0.8], [4.5-0.2, 4.5-0.9], color=BLUE, lw=2)
    ax.plot([0.8-0.4, 0.8+0.4], [4.5-0.5, 4.5-0.5], color=BLUE, lw=2)
    ax.plot([0.8, 0.8-0.35], [4.5-0.9, 4.5-1.5], color=BLUE, lw=2)
    ax.plot([0.8, 0.8+0.35], [4.5-0.9, 4.5-1.5], color=BLUE, lw=2)
    ax.text(0.8, 4.5+0.4, "Farmer\n(User)", ha='center', va='bottom', fontsize=9, fontweight='bold', color=BLUE)

    # Actor — Admin
    ax.plot(11.2, 4.5, 'o', ms=18, color=ORANGE, zorder=3)
    ax.plot([11.2,11.2], [4.5-0.2, 4.5-0.9], color=ORANGE, lw=2)
    ax.plot([11.2-0.4, 11.2+0.4], [4.5-0.5, 4.5-0.5], color=ORANGE, lw=2)
    ax.plot([11.2, 11.2-0.35], [4.5-0.9, 4.5-1.5], color=ORANGE, lw=2)
    ax.plot([11.2, 11.2+0.35], [4.5-0.9, 4.5-1.5], color=ORANGE, lw=2)
    ax.text(11.2, 4.5+0.4, "System\n(Firebase)", ha='center', va='bottom', fontsize=9, fontweight='bold', color=ORANGE)

    # Use cases
    ucs = [
        (6, 6.5, "Register / Login"),
        (6, 5.5, "Diagnose Plant Disease"),
        (6, 4.5, "View Diagnosis History"),
        (6, 3.5, "Get Treatment Recommendation"),
        (6, 2.5, "Share Diagnosis"),
        (6, 1.5, "Reset Password"),
        (4.2, 4.5, "Capture / Upload\nLeaf Image"),
        (7.8, 5.5, "On-Device Inference\n(TFLite)"),
        (7.8, 4.5, "Grad-CAM Explanation"),
    ]
    for x, y, lbl in ucs:
        ellipse = mpatches.Ellipse((x, y), 2.8 if '\n' not in lbl else 2.8, 0.55,
            fc=LBLUE, ec=BLUE, lw=1.5, zorder=3)
        ax.add_patch(ellipse)
        ax.text(x, y, lbl, ha='center', va='center', fontsize=8, zorder=4, color=GRAY)

    # Lines actor→UC
    farmer_ucs = [6.5, 5.5, 4.5, 3.5, 2.5, 1.5]
    for uy in farmer_ucs:
        ax.plot([1.2, 2.5], [4.5, uy], color=BLUE, lw=1, alpha=0.6)
    ax.plot([1.2, 2.8], [4.5, 4.5], color=BLUE, lw=1, alpha=0.6)

    admin_ucs = [6.5, 4.5, 1.5]
    for uy in admin_ucs:
        ax.plot([10.8, 9.2], [4.5, uy], color=ORANGE, lw=1, alpha=0.6)

    # Include relationships
    ax.annotate('', xy=(7.5, 5.5), xytext=(7.5, 5.2),
        arrowprops=dict(arrowstyle='->', color=GRAY, lw=1, linestyle='dashed'))

    save(fig, "usecase_diagram.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 3 — Sequence Diagram
# ─────────────────────────────────────────────────────────────────────────────
def fig3_sequence():
    fig, ax = plt.subplots(figsize=(14, 9))
    ax.set_xlim(0, 14); ax.set_ylim(0, 9); ax.axis('off')
    ax.set_title("Sequence Diagram — Plant Disease Diagnosis Flow", fontsize=14, fontweight='bold', color=GREEN, pad=10)

    actors = ["Farmer", "Flutter UI", "PlantClassifier", "TFLite\nModel", "Firebase\nFirestore"]
    xs = [1, 3.2, 5.8, 8.5, 11.5]
    colors = [BLUE, GREEN, TEAL, ORANGE, BLUE]

    for x, a, c in zip(xs, actors, colors):
        box(ax, x, 8.4, 1.6, 0.55, a, fc=LBLUE if c==BLUE else LGREEN if c==GREEN else LTEAL if c==TEAL else LORANGE, ec=c, fs=9, bold=True)
        ax.plot([x,x], [8.1, 0.3], color=c, lw=1, linestyle='--', alpha=0.5, zorder=1)

    msgs = [
        (1,   3.2, 7.8, "1. Select plant & upload image"),
        (3.2, 5.8, 7.1, "2. classify(imageFile, plantName)"),
        (5.8, 8.5, 6.4, "3. _preprocessImage()\n   resize 224×224, [0,255]"),
        (8.5, 5.8, 5.7, "4. run(input) → probabilities[38]"),
        (5.8, 3.2, 5.0, "5. argmax → bestClass, confidence"),
        (3.2, 1,   4.3, "6. Display: disease, confidence,\n   recommendation, Grad-CAM"),
        (3.2, 11.5,3.6, "7. saveToHistory(diagnosis)"),
        (11.5,3.2, 2.9, "8. history saved ✓"),
    ]
    for x1, x2, y, lbl in msgs:
        direction = 1 if x2 > x1 else -1
        ax.annotate('', xy=(x2, y), xytext=(x1, y),
            arrowprops=dict(arrowstyle='->', color=GRAY, lw=1.5), zorder=3)
        mx = (x1+x2)/2
        lines = lbl.split('\n')
        for i, line in enumerate(lines):
            ax.text(mx, y+0.12+(i*0.18), line, ha='center', fontsize=8, color=GRAY, zorder=4)

    # Activation bars
    for x, y_start, y_end, c in [
        (3.2, 4.0, 8.0, GREEN),
        (5.8, 5.3, 7.0, TEAL),
        (8.5, 5.5, 6.7, ORANGE),
    ]:
        rect = FancyBboxPatch((x-0.08, y_end-0.1), 0.16, y_start-y_end+0.1,
            boxstyle="square,pad=0", fc=c, ec=c, alpha=0.4, zorder=2)
        ax.add_patch(rect)

    save(fig, "sequence_diagram.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 4 — Activity Diagram
# ─────────────────────────────────────────────────────────────────────────────
def fig4_activity():
    fig, ax = plt.subplots(figsize=(10, 13))
    ax.set_xlim(0, 10); ax.set_ylim(0, 13); ax.axis('off')
    ax.set_title("Activity Diagram — User Authentication & Diagnosis Workflow", fontsize=13, fontweight='bold', color=GREEN, pad=10)

    def act(x, y, label, fc=LBLUE, ec=BLUE):
        box(ax, x, y, 3.8, 0.6, label, fc=fc, ec=ec, fs=9)

    def decision(x, y, label):
        diamond = plt.Polygon([[x, y+0.4],[x+0.9,y],[x,y-0.4],[x-0.9,y]],
            fc=LORANGE, ec=ORANGE, lw=1.5, zorder=3)
        ax.add_patch(diamond)
        ax.text(x, y, label, ha='center', va='center', fontsize=8, zorder=4, color=GRAY)

    def circle(x, y, filled=True):
        c = plt.Circle((x,y), 0.2, fc=GREEN if filled else WHITE, ec=GREEN, lw=2, zorder=3)
        ax.add_patch(c)

    def arr(x1,y1,x2,y2):
        ax.annotate('', xy=(x2,y2), xytext=(x1,y1),
            arrowprops=dict(arrowstyle='->', color=GRAY, lw=1.5), zorder=2)

    circle(5, 12.5)
    arr(5,12.3, 5,11.8)
    act(5,11.5,"Open App")
    arr(5,11.2, 5,10.7)
    act(5,10.4,"Enter Email & Password", fc=LGREEN, ec=GREEN)
    arr(5,10.1, 5,9.6)
    decision(5,9.2,"Valid\nCredentials?")
    # No → retry
    ax.annotate('', xy=(8.5,10.4), xytext=(5.9,9.2),
        arrowprops=dict(arrowstyle='->', color=ORANGE, lw=1.5,
            connectionstyle='arc3,rad=-0.4'), zorder=2)
    ax.text(7.5,9.9,"No", fontsize=8, color=ORANGE)
    ax.annotate('', xy=(6.9,10.4), xytext=(8.5,10.4),
        arrowprops=dict(arrowstyle='->', color=ORANGE, lw=1.5), zorder=2)
    ax.text(8.7,10.2,"Show\nError", fontsize=8, color=ORANGE)
    # Yes ↓
    arr(5,8.8, 5,8.3)
    ax.text(5.1,8.6,"Yes", fontsize=8, color=GREEN)
    act(5,8.0,"Home Screen\nLoaded", fc=LGREEN, ec=GREEN)
    arr(5,7.7, 5,7.2)
    act(5,6.9,"Select Plant Type\n(Apple / Potato / Tomato)")
    arr(5,6.6, 5,6.1)
    act(5,5.8,"Capture / Upload Leaf Image")
    arr(5,5.5, 5,5.0)
    act(5,4.7,"Preprocessing\n(Resize 224×224, [0,255])", fc=LTEAL, ec=TEAL)
    arr(5,4.4, 5,3.9)
    act(5,3.6,"TFLite Inference\n(EfficientNetB0 → 38 outputs)", fc=LTEAL, ec=TEAL)
    arr(5,3.3, 5,2.8)
    decision(5,2.4,"Confidence\n≥ 40%?")
    arr(5,2.0, 5,1.5)
    ax.text(5.1,1.8,"Yes", fontsize=8, color=GREEN)
    act(5,1.2,"Show Disease + Recommendation\n+ Grad-CAM + Save History", fc=LGREEN, ec=GREEN)
    ax.annotate('', xy=(1.5,2.4), xytext=(4.1,2.4),
        arrowprops=dict(arrowstyle='->', color=ORANGE, lw=1.5), zorder=2)
    ax.text(1.2,2.6,"No → Show\n'Uncertain'", fontsize=8, color=ORANGE)
    arr(5,0.9, 5,0.4)
    circle(5, 0.3, filled=False)
    ax.plot(5,0.3,'.',ms=8, color=GREEN, zorder=4)

    save(fig, "activity_diagram.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 6 — Sample Disease Images (text-based)
# ─────────────────────────────────────────────────────────────────────────────
def fig6_samples():
    fig, axes = plt.subplots(3, 6, figsize=(14, 7))
    fig.suptitle("Sample Images from PlantVillage Dataset — Selected Disease Classes", fontsize=12, fontweight='bold', color=GREEN)

    classes = [
        ("Apple Scab", "#4E342E", "🍎"),
        ("Apple Black Rot", "#BF360C", "🍎"),
        ("Apple Cedar Rust", "#F9A825", "🍎"),
        ("Apple Healthy", "#2E7D32", "🍎"),
        ("Potato Early Blight", "#795548", "🥔"),
        ("Potato Late Blight", "#37474F", "🥔"),
        ("Potato Healthy", "#388E3C", "🥔"),
        ("Tomato Bacterial Spot", "#880E4F", "🍅"),
        ("Tomato Early Blight", "#BF360C", "🍅"),
        ("Tomato Late Blight", "#1A237E", "🍅"),
        ("Tomato Leaf Mold", "#4CAF50", "🍅"),
        ("Tomato Septoria", "#FF6F00", "🍅"),
        ("Tomato Spider Mites", "#D50000", "🍅"),
        ("Tomato Target Spot", "#6D4C41", "🍅"),
        ("Tomato TYLCV", "#F57F17", "🍅"),
        ("Tomato Mosaic Virus", "#1B5E20", "🍅"),
        ("Tomato Healthy", "#33691E", "🍅"),
        ("Pepper Healthy", "#558B2F", "🌶"),
    ]

    colors_map = {
        "#4E342E":"#D7CCC8","#BF360C":"#FFCCBC","#F9A825":"#FFF9C4",
        "#2E7D32":"#C8E6C9","#795548":"#D7CCC8","#37474F":"#CFD8DC",
        "#388E3C":"#C8E6C9","#880E4F":"#F8BBD9","#BF360C":"#FFCCBC",
        "#1A237E":"#C5CAE9","#4CAF50":"#DCEDC8","#FF6F00":"#FFE0B2",
        "#D50000":"#FFCDD2","#6D4C41":"#D7CCC8","#F57F17":"#FFF9C4",
        "#1B5E20":"#C8E6C9","#33691E":"#DCEDC8","#558B2F":"#DCEDC8",
    }

    for idx, ax in enumerate(axes.flat):
        if idx < len(classes):
            name, ec, icon = classes[idx]
            bg = colors_map.get(ec, "#F5F5F5")
            ax.set_facecolor(bg)
            ax.set_xlim(0,1); ax.set_ylim(0,1)
            ax.set_xticks([]); ax.set_yticks([])
            for spine in ax.spines.values():
                spine.set_edgecolor(ec); spine.set_linewidth(2)
            ax.text(0.5, 0.62, icon, ha='center', va='center', fontsize=28)
            ax.text(0.5, 0.22, name, ha='center', va='center', fontsize=7.5,
                    fontweight='bold', color=ec, wrap=True,
                    multialignment='center')
        else:
            ax.axis('off')

    plt.tight_layout()
    save(fig, "sample_images.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 9 — ML Pipeline Flowchart
# ─────────────────────────────────────────────────────────────────────────────
def fig9_pipeline():
    fig, ax = plt.subplots(figsize=(14, 6))
    ax.set_xlim(0, 14); ax.set_ylim(0, 6); ax.axis('off')
    ax.set_title("ML Pipeline Flowchart — PlantX Training and Deployment", fontsize=13, fontweight='bold', color=GREEN, pad=10)

    steps = [
        (1.2,  3.0, "PlantVillage\nDataset\n54,306 imgs",   LGREEN,  GREEN),
        (3.2,  3.0, "Preprocessing\n• MD5 Dedup\n• HSV Seg\n• Augment",  LTEAL,  TEAL),
        (5.4,  3.0, "Train/Val/Test\nSplit\n70/15/15%",     LPURPLE, PURPLE),
        (7.5,  3.0, "EfficientNetB0\nPhase A: Frozen\nPhase B: Fine-tune", LBLUE, BLUE),
        (9.7,  3.0, "Evaluation\n• Accuracy 95.6%\n• F1 0.955\n• AUC 0.999", LGREEN, GREEN),
        (11.9, 3.0, "TFLite\nConversion\nFloat16 Quant\n< 20 MB",   LORANGE, ORANGE),
    ]
    for x, y, lbl, fc, ec in steps:
        box(ax, x, y, 1.9, 2.0, lbl, fc=fc, ec=ec, fs=8.5)

    for i in range(len(steps)-1):
        x1 = steps[i][0] + 0.95
        x2 = steps[i+1][0] - 0.95
        y  = 3.0
        arrow(ax, x1, y, x2, y, color=GRAY, lw=2)

    # Sub-labels
    labels = ["Raw Data", "Clean Data", "Splits", "Model", "Metrics", "Deployed"]
    for (x,_,__,___,____), lbl in zip(steps, labels):
        ax.text(x, 1.7, lbl, ha='center', fontsize=8, color=GRAY, style='italic')

    # Deploy arrow down to phone
    ax.annotate('', xy=(11.9, 0.8), xytext=(11.9, 1.95),
        arrowprops=dict(arrowstyle='->', color=ORANGE, lw=2), zorder=3)
    box(ax, 11.9, 0.45, 1.9, 0.6, "Android App (.tflite + label.txt)", fc=LORANGE, ec=ORANGE, fs=8)

    save(fig, "ml_pipeline.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 11 — Flutter Architecture
# ─────────────────────────────────────────────────────────────────────────────
def fig11_flutter_arch():
    fig, ax = plt.subplots(figsize=(12, 8))
    ax.set_xlim(0,12); ax.set_ylim(0,8); ax.axis('off')
    ax.set_title("Flutter Application Architecture — Feature-First Clean Architecture", fontsize=13, fontweight='bold', color=GREEN, pad=10)

    layers = [
        (7.0, "Presentation Layer\n(UI / Screens / Widgets)", LGREEN, GREEN),
        (5.5, "Application Layer\n(BLoC / Cubit / State Management)", LBLUE, BLUE),
        (4.0, "Domain Layer\n(Entities / Use Cases / Repository Interfaces)", LTEAL, TEAL),
        (2.5, "Data Layer\n(Repositories / Data Sources / DTOs)", LPURPLE, PURPLE),
        (1.0, "Infrastructure\n(Firebase Auth | Firestore | Cloudinary | TFLite)", LORANGE, ORANGE),
    ]
    for y, lbl, fc, ec in layers:
        rect = FancyBboxPatch((0.5, y-0.55), 11, 1.0,
            boxstyle="round,pad=0.05", fc=fc, ec=ec, lw=2, alpha=0.85)
        ax.add_patch(rect)
        ax.text(6, y, lbl, ha='center', va='center', fontsize=10, fontweight='bold', color=GRAY)

    # Feature columns
    features = ["Auth\nFeature", "Home\nFeature", "Diagnosis\nFeature", "History\nFeature", "Profile\nFeature"]
    for i, feat in enumerate(features):
        x = 1.2 + i*2.1
        rect = FancyBboxPatch((x-0.8, 6.8), 1.6, 0.7,
            boxstyle="round,pad=0.05", fc=LGREEN, ec=GREEN, lw=1.5)
        ax.add_patch(rect)
        ax.text(x, 7.15, feat, ha='center', va='center', fontsize=8.5, color=GRAY, fontweight='bold')

    ax.text(6, 7.65, "Features (Vertical Slices — each has Presentation / Domain / Data)", ha='center', fontsize=9, color=GREEN, fontweight='bold')

    # Dependency arrows
    for y1, y2 in [(6.55,6.45),(5.05,4.95),(3.55,3.45),(2.05,1.45)]:
        ax.annotate('', xy=(6,y2), xytext=(6,y1),
            arrowprops=dict(arrowstyle='->', color=GRAY, lw=1.5), zorder=3)
        ax.text(6.15,(y1+y2)/2,"depends on", fontsize=7, color=GRAY)

    save(fig, "flutter_arch.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 12 — ER Diagram
# ─────────────────────────────────────────────────────────────────────────────
def fig12_er():
    fig, ax = plt.subplots(figsize=(13, 8))
    ax.set_xlim(0,13); ax.set_ylim(0,8); ax.axis('off')
    ax.set_title("Entity-Relationship Diagram — PlantX Firestore Data Model", fontsize=13, fontweight='bold', color=GREEN, pad=10)

    def entity(x, y, title, fields, fc=LBLUE, ec=BLUE, w=3.5):
        h = 0.4 + len(fields)*0.35
        # header
        rect = FancyBboxPatch((x-w/2, y-0.25), w, 0.5, boxstyle="round,pad=0.02", fc=ec, ec=ec)
        ax.add_patch(rect)
        ax.text(x, y, title, ha='center', va='center', fontsize=10, fontweight='bold', color=WHITE)
        # body
        rect2 = FancyBboxPatch((x-w/2, y-0.25-h+0.5), w, h-0.5, boxstyle="square,pad=0.02", fc=fc, ec=ec, lw=1.5)
        ax.add_patch(rect2)
        for i, (name, typ) in enumerate(fields):
            fy = y - 0.55 - i*0.35
            pk = name.startswith('🔑')
            ax.text(x-w/2+0.15, fy, name, ha='left', va='center', fontsize=8,
                    fontweight='bold' if pk else 'normal', color=BLUE if pk else GRAY)
            ax.text(x+w/2-0.15, fy, typ, ha='right', va='center', fontsize=7.5, color="#78909C", style='italic')
        return y - 0.25 - h + 0.5  # bottom y

    b1 = entity(2.5, 7.0, "users", [
        ("🔑 uid", "String"),
        ("email", "String"),
        ("displayName", "String"),
        ("photoUrl", "String?"),
        ("createdAt", "Timestamp"),
    ], LBLUE, BLUE)

    b2 = entity(7.0, 7.0, "diagnoses", [
        ("🔑 id", "String (auto)"),
        ("userId", "String (ref)"),
        ("plantName", "String"),
        ("disease", "String"),
        ("confidence", "Double"),
        ("isHealthy", "Bool"),
        ("imageUrl", "String"),
        ("recommendation", "String"),
        ("severity", "String"),
        ("timestamp", "Timestamp"),
    ], LGREEN, GREEN, w=4.2)

    b3 = entity(11.5, 7.0, "plant_types", [
        ("🔑 id", "String"),
        ("name", "String"),
        ("arabicName", "String"),
        ("iconUrl", "String"),
        ("diseases", "List<String>"),
    ], LTEAL, TEAL)

    # Relationship lines
    # user → diagnoses (1:many)
    ax.annotate('', xy=(4.9, 5.5), xytext=(3.75, 5.5),
        arrowprops=dict(arrowstyle='->', color=BLUE, lw=2))
    ax.text(4.3, 5.65, "1 : N", fontsize=9, color=BLUE, fontweight='bold')
    ax.plot([3.75,3.75],[b1, 5.5], color=BLUE, lw=1.5)
    ax.plot([3.75, 4.9],[5.5, 5.5], color=BLUE, lw=1.5)
    ax.plot([4.9,4.9],[b2, 5.5], color=BLUE, lw=1.5)

    # diagnoses → plant_types
    ax.annotate('', xy=(9.4, 4.8), xytext=(11.1, 4.8),
        arrowprops=dict(arrowstyle='->', color=GREEN, lw=2))
    ax.text(9.8, 4.95, "N : 1", fontsize=9, color=GREEN, fontweight='bold')
    ax.plot([9.4,9.4],[b2, 4.8], color=GREEN, lw=1.5)
    ax.plot([9.4, 11.1],[4.8, 4.8], color=GREEN, lw=1.5)
    ax.plot([11.1,11.1],[b3, 4.8], color=GREEN, lw=1.5)

    # Legend
    ax.text(0.3, 0.4, "Collections: users  |  diagnoses  |  plant_types", fontsize=9, color=GRAY,
            style='italic')
    ax.text(0.3, 0.1, "🔑 = Primary / Document ID field", fontsize=9, color=GRAY)

    save(fig, "er_diagram.png")

# ─────────────────────────────────────────────────────────────────────────────
# Fig 13 — UI Mockup (3 screens)
# ─────────────────────────────────────────────────────────────────────────────
def fig13_ui_mockup():
    fig, axes = plt.subplots(1, 3, figsize=(14, 9))
    fig.suptitle("PlantX UI Screens — Home | Diagnosis | Results", fontsize=13, fontweight='bold', color=GREEN)
    fig.patch.set_facecolor('#F5F5F5')

    def phone_frame(ax, title):
        ax.set_xlim(0, 100); ax.set_ylim(0, 180); ax.axis('off')
        ax.set_facecolor('#F5F5F5')
        # Phone outline
        phone = FancyBboxPatch((5, 2), 90, 176, boxstyle="round,pad=4",
            fc=WHITE, ec="#37474F", lw=3)
        ax.add_patch(phone)
        # Status bar
        rect = FancyBboxPatch((5, 165), 90, 13, boxstyle="square,pad=0",
            fc=GREEN, ec=GREEN)
        ax.add_patch(rect)
        ax.text(50, 172, title, ha='center', va='center', fontsize=9, fontweight='bold', color=WHITE)
        # Home indicator
        ax.plot(50, 5, '_', ms=20, color="#90A4AE", lw=3)
        return ax

    # Screen 1: Home
    ax = axes[0]
    phone_frame(ax, "PlantX — Home")
    # greeting
    ax.text(50, 155, "Good Morning, Farmer!", ha='center', fontsize=8, color=GRAY)
    ax.text(50, 148, "Which plant do you want\nto check today?", ha='center', fontsize=8, color=GREEN, fontweight='bold')
    # plant cards
    for i, (label, color, y) in enumerate([("🍎  Apple", "#E8F5E9", 128), ("🥔  Potato", "#FFF8E1", 108), ("🍅  Tomato", "#FCE4EC", 88)]):
        rect = FancyBboxPatch((12, y-8), 76, 16, boxstyle="round,pad=2", fc=color, ec=GREEN, lw=1.5)
        ax.add_patch(rect)
        ax.text(50, y, label, ha='center', va='center', fontsize=10, fontweight='bold', color=GRAY)
    # recent diagnosis
    ax.text(50, 70, "Recent Diagnoses", ha='center', fontsize=8, fontweight='bold', color=GRAY)
    for i, (d, conf, y) in enumerate([("Tomato Late Blight", "94%", 58), ("Apple Scab", "89%", 44)]):
        rect = FancyBboxPatch((10, y-6), 80, 12, boxstyle="round,pad=1", fc="#F5F5F5", ec="#BDBDBD", lw=1)
        ax.add_patch(rect)
        ax.text(18, y, "🔴", ha='center', va='center', fontsize=9)
        ax.text(50, y+2, d, ha='center', fontsize=7.5, color=GRAY, fontweight='bold')
        ax.text(50, y-2, f"Confidence: {conf}", ha='center', fontsize=7, color=GREEN)
    # bottom nav
    rect = FancyBboxPatch((5, 12), 90, 16, boxstyle="square,pad=0", fc="#E8F5E9", ec=GREEN, lw=1)
    ax.add_patch(rect)
    for xi, (icon, lbl) in enumerate([("🏠","Home"),("🔍","Diagnose"),("📋","History"),("👤","Profile")]):
        x = 17 + xi*22
        ax.text(x, 23, icon, ha='center', va='center', fontsize=10)
        ax.text(x, 15, lbl, ha='center', va='center', fontsize=6.5, color=GREEN if xi==0 else GRAY)

    # Screen 2: Diagnosis
    ax = axes[1]
    phone_frame(ax, "PlantX — Diagnosis")
    ax.text(50, 155, "Tomato Selected", ha='center', fontsize=8, color=GREEN, fontweight='bold')
    # Camera frame
    rect = FancyBboxPatch((12, 100), 76, 52, boxstyle="round,pad=2", fc="#E0E0E0", ec="#90A4AE", lw=2, linestyle='--')
    ax.add_patch(rect)
    ax.text(50, 132, "📷", ha='center', va='center', fontsize=28)
    ax.text(50, 115, "Tap to capture leaf\nor upload from gallery", ha='center', fontsize=8, color="#90A4AE")
    # Tip box
    rect2 = FancyBboxPatch((10, 78), 80, 18, boxstyle="round,pad=2", fc="#E8F5E9", ec=GREEN, lw=1)
    ax.add_patch(rect2)
    ax.text(50, 88, "💡 Tip", ha='center', fontsize=8, fontweight='bold', color=GREEN)
    ax.text(50, 82, "Take close-up in natural daylight", ha='center', fontsize=7.5, color=GRAY)
    # Buttons
    rect3 = FancyBboxPatch((12, 58), 34, 14, boxstyle="round,pad=2", fc=GREEN, ec=GREEN)
    ax.add_patch(rect3)
    ax.text(29, 65, "📷 Camera", ha='center', va='center', fontsize=8, color=WHITE, fontweight='bold')
    rect4 = FancyBboxPatch((54, 58), 34, 14, boxstyle="round,pad=2", fc=BLUE, ec=BLUE)
    ax.add_patch(rect4)
    ax.text(71, 65, "🖼 Gallery", ha='center', va='center', fontsize=8, color=WHITE, fontweight='bold')
    # Analyze button
    rect5 = FancyBboxPatch((20, 38), 60, 15, boxstyle="round,pad=2", fc=ORANGE, ec=ORANGE)
    ax.add_patch(rect5)
    ax.text(50, 45.5, "🔍  Analyze Plant", ha='center', va='center', fontsize=9, color=WHITE, fontweight='bold')
    # Bottom nav
    rect = FancyBboxPatch((5, 12), 90, 16, boxstyle="square,pad=0", fc="#E8F5E9", ec=GREEN, lw=1)
    ax.add_patch(rect)
    for xi, (icon, lbl) in enumerate([("🏠","Home"),("🔍","Diagnose"),("📋","History"),("👤","Profile")]):
        x = 17 + xi*22
        ax.text(x, 23, icon, ha='center', va='center', fontsize=10)
        ax.text(x, 15, lbl, ha='center', va='center', fontsize=6.5, color=GREEN if xi==1 else GRAY)

    # Screen 3: Results
    ax = axes[2]
    phone_frame(ax, "PlantX — Results")
    ax.text(50, 155, "Diagnosis Complete", ha='center', fontsize=8, fontweight='bold', color=GREEN)
    # Confidence circle
    circle = plt.Circle((50, 132), 16, fc="#FCE4EC", ec="#E53935", lw=3)
    ax.add_patch(circle)
    ax.text(50, 136, "94%", ha='center', va='center', fontsize=14, fontweight='bold', color="#E53935")
    ax.text(50, 128, "confidence", ha='center', va='center', fontsize=7, color="#E53935")
    # Disease name
    ax.text(50, 110, "🔴  Tomato Late Blight", ha='center', fontsize=10, fontweight='bold', color="#C62828")
    ax.text(50, 103, "Status: Needs Attention", ha='center', fontsize=8, color=ORANGE)
    # Severity
    rect = FancyBboxPatch((15, 92), 70, 8, boxstyle="round,pad=1", fc="#FFF3E0", ec=ORANGE, lw=1)
    ax.add_patch(rect)
    ax.text(50, 96, "Severity: Moderate  (23%)", ha='center', va='center', fontsize=8, color=ORANGE)
    # Recommendation
    ax.text(50, 84, "Recommendation:", ha='center', fontsize=8, fontweight='bold', color=GRAY)
    rect2 = FancyBboxPatch((8, 60), 84, 22, boxstyle="round,pad=2", fc="#E8F5E9", ec=GREEN, lw=1)
    ax.add_patch(rect2)
    ax.text(50, 77, "Apply fungicide immediately", ha='center', fontsize=7.5, color=GRAY)
    ax.text(50, 71, "(metalaxyl). Destroy severely", ha='center', fontsize=7.5, color=GRAY)
    ax.text(50, 65, "infected plants to stop spread.", ha='center', fontsize=7.5, color=GRAY)
    # Grad-CAM label
    ax.text(50, 53, "🔥 Grad-CAM Heatmap", ha='center', fontsize=8, fontweight='bold', color=TEAL)
    rect3 = FancyBboxPatch((15, 38), 70, 12, boxstyle="round,pad=1", fc=LTEAL, ec=TEAL, lw=1.5, linestyle='--')
    ax.add_patch(rect3)
    ax.text(50, 44, "[Heatmap visualization]", ha='center', va='center', fontsize=7.5, color=TEAL)
    # Save/share
    rect4 = FancyBboxPatch((12, 24), 35, 11, boxstyle="round,pad=2", fc=GREEN, ec=GREEN)
    ax.add_patch(rect4)
    ax.text(29, 29.5, "💾 Save", ha='center', va='center', fontsize=8, color=WHITE, fontweight='bold')
    rect5 = FancyBboxPatch((53, 24), 35, 11, boxstyle="round,pad=2", fc=BLUE, ec=BLUE)
    ax.add_patch(rect5)
    ax.text(70.5, 29.5, "📤 Share", ha='center', va='center', fontsize=8, color=WHITE, fontweight='bold')
    # Bottom nav
    rectn = FancyBboxPatch((5, 12), 90, 16, boxstyle="square,pad=0", fc="#E8F5E9", ec=GREEN, lw=1)
    ax.add_patch(rectn)
    for xi, (icon, lbl) in enumerate([("🏠","Home"),("🔍","Diagnose"),("📋","History"),("👤","Profile")]):
        x = 17 + xi*22
        ax.text(x, 23, icon, ha='center', va='center', fontsize=10)
        ax.text(x, 15, lbl, ha='center', va='center', fontsize=6.5, color=GREEN if xi==1 else GRAY)

    plt.tight_layout()
    save(fig, "ui_mockup.png")

# ─────────────────────────────────────────────────────────────────────────────
if __name__ == "__main__":
    print("Generating diagrams...")
    fig1_architecture()
    fig2_usecase()
    fig3_sequence()
    fig4_activity()
    fig6_samples()
    fig9_pipeline()
    fig11_flutter_arch()
    fig12_er()
    fig13_ui_mockup()
    print("All done!")
