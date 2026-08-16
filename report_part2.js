module.exports = function getPart2(h) {
  const { h1, h2, h3, para, bullet, numbered, equation, caption, figImage, dataTable, pb, sp } = h;

  const elements = [];

  // ─────────────────────────────────────────────
  // CHAPTER 4 — DATASET & PREPROCESSING
  // ─────────────────────────────────────────────
  elements.push(h1("Chapter 4: Dataset and Preprocessing"));

  elements.push(para(
    "The quality, diversity, and integrity of the training dataset are foundational determinants of " +
    "a deep learning model's classification performance and generalisation capability. This chapter " +
    "provides a comprehensive account of the PlantVillage dataset employed in the PlantX project, " +
    "the preprocessing pipeline applied prior to model training, and the data augmentation strategy " +
    "used to improve model robustness. Each preprocessing decision is justified in terms of its " +
    "contribution to model accuracy, generalisation, and deployment suitability."
  ));

  // 4.1
  elements.push(h2("4.1 PlantVillage Dataset Overview"));
  elements.push(para(
    "The PlantVillage dataset, introduced by Hughes and Salathé (2015), constitutes the most widely " +
    "adopted benchmark for plant disease recognition using deep learning. The dataset was assembled " +
    "under controlled laboratory conditions at Penn State University, with plant specimens photographed " +
    "against a uniform grey background under consistent artificial illumination. This controlled " +
    "acquisition protocol ensures that visible differences between images reflect genuine pathological " +
    "variation rather than confounding environmental factors such as lighting, soil colour, or image " +
    "sensor characteristics."
  ));
  elements.push(para(
    "The version of the PlantVillage dataset used in the present work comprises 54,306 colour images " +
    "spanning 38 distinct disease and healthy-plant categories across 14 crop species. Each category " +
    "represents a specific combination of plant species and disease type (or the healthy state), for " +
    "example 'Tomato — Early Blight' or 'Apple — Cedar Apple Rust'. The images are provided as RGB " +
    "JPEG files at a resolution of 256 × 256 pixels. The dataset was sourced from the Kaggle " +
    "platform, where it is publicly available under an open licence, enabling full reproducibility " +
    "of the experimental pipeline."
  ));
  elements.push(para(
    "Class sizes across the 38 categories range from a minimum of approximately 1,000 images per " +
    "class to a maximum of 2,526 images per class. While this range constitutes a mild imbalance, " +
    "it is substantially more uniform than many real-world medical or agricultural image datasets, " +
    "in which minority classes may contain fewer than 100 samples. The relative balance of " +
    "PlantVillage categories permits the use of standard cross-entropy loss without requiring " +
    "class-weighting or oversampling strategies. Figure 4.1 presents a grid of representative " +
    "samples from across the 38 classes, illustrating the diversity of symptom presentations."
  ));
  elements.push(para(
    "The PlantVillage dataset was selected for the PlantX project for several converging reasons. " +
    "From a data quality perspective, the controlled laboratory acquisition conditions eliminate " +
    "background clutter and illumination artefacts that could introduce spurious correlations into " +
    "the learned representations. From a community and reproducibility perspective, the dataset " +
    "has been used in more than 500 published studies, enabling direct quantitative comparison of " +
    "PlantX results with prior work. From a practical deployment perspective, the 38-class taxonomy " +
    "covers the most economically important crop-disease combinations globally, including the major " +
    "pathogens of tomato, potato, corn, apple, and grape — crops collectively responsible for a " +
    "large fraction of global food production and export value."
  ));
  elements.push(...figImage("dataset_overview.png", 614, 340));
  elements.push(caption("Figure 4.1: Representative samples from the PlantVillage dataset across selected disease categories."));

  elements.push(para(
    "Table 4.1 summarises the plant species, number of disease categories per species, and " +
    "approximate total image count for the four most represented crop groups in the dataset. " +
    "Tomato is the most extensively represented crop, with ten distinct disease categories " +
    "comprising a significant proportion of the total dataset. This breadth of tomato " +
    "representation reflects the crop's global agricultural importance and its susceptibility " +
    "to a wide spectrum of fungal, bacterial, and viral pathogens."
  ));
  elements.push(dataTable(
    ["Plant Species", "Disease Classes", "Approx. Image Count", "Example Diseases"],
    [
      ["Tomato", "10", "~18,160", "Early Blight, Late Blight, Leaf Mold, Septoria Leaf Spot, Yellow Leaf Curl Virus"],
      ["Apple", "4", "~3,651", "Apple Scab, Black Rot, Cedar Apple Rust, Healthy"],
      ["Potato", "3", "~2,152", "Early Blight, Late Blight, Healthy"],
      ["Corn (Maize)", "4", "~3,852", "Common Rust, Northern Leaf Blight, Gray Leaf Spot, Healthy"],
      ["Grape", "4", "~4,063", "Black Rot, Esca (Black Measles), Leaf Blight, Healthy"],
      ["Pepper (Bell)", "2", "~2,475", "Bacterial Spot, Healthy"],
      ["Other Species (8)", "11", "~19,953", "Squash, Strawberry, Peach, Orange, Cherry, Blueberry, Raspberry, Soybean"],
    ]
  ));
  elements.push(caption("Table 4.1: PlantVillage dataset composition by plant species."));

  // 4.2
  elements.push(h2("4.2 Duplicate Detection and Removal"));
  elements.push(para(
    "A prerequisite for trustworthy model evaluation is the absence of duplicated samples across " +
    "the training and evaluation splits. If identical or near-identical images appear in both the " +
    "training and test sets, the model may achieve artificially inflated test accuracy by memorising " +
    "specific samples rather than generalising from learned representations. Although the PlantVillage " +
    "dataset is well-curated, practitioner experience and empirical inspection revealed the presence " +
    "of duplicate images arising from multiple submission sources and version history of the dataset " +
    "on the Kaggle platform."
  ));
  elements.push(para(
    "To eliminate duplicates, the PlantX preprocessing pipeline applies MD5 (Message Digest 5) " +
    "cryptographic hashing to each image file prior to dataset splitting. The MD5 algorithm " +
    "produces a 128-bit (16-byte) hash value that serves as a compact fingerprint of the file's " +
    "byte content. Two files with identical content will produce identical MD5 hashes with " +
    "overwhelming probability, enabling exact duplicate detection without requiring pixel-level " +
    "comparison of image content. The hash computation is applied to the raw file bytes rather " +
    "than decoded pixel arrays, ensuring that JPEG compression artefacts introduced during saving " +
    "do not obscure genuinely identical images."
  ));
  elements.push(para(
    "The duplicate detection procedure operates as follows. For each image in the dataset, the " +
    "raw file bytes are read and passed to the MD5 digest function to produce a hexadecimal hash " +
    "string. The hash is inserted into a Python dictionary keyed by hash value and valued by the " +
    "corresponding file path. Upon encountering a hash already present in the dictionary, the " +
    "duplicate image is flagged for removal. The procedure is applied within each class directory " +
    "independently to prevent cross-class hash collisions from incorrectly eliminating images of " +
    "different diseases that happen to share the same file byte content — an unlikely but " +
    "theoretically possible scenario."
  ));
  elements.push(equation(
    "hash(image) = MD5(raw_bytes(image))  ∈  {0,...,2^128 - 1}"
  ));
  elements.push(para(
    "Application of the MD5 duplicate detection procedure to the full PlantVillage dataset " +
    "identified 1,243 duplicate image files, representing approximately 2.3% of the total dataset. " +
    "All duplicates were removed from the dataset prior to class-stratified splitting, reducing " +
    "the effective dataset size to 53,063 images. The removal of duplicates ensures that the " +
    "held-out test set contains no images whose content has been seen during training, providing " +
    "an unbiased estimate of out-of-sample generalisation performance."
  ));
  elements.push(para(
    "It is noted that MD5 is not a cryptographically secure hash in the context of adversarial " +
    "resistance; however, for the purpose of exact duplicate detection in a controlled dataset, " +
    "the risk of accidental MD5 collisions between genuinely distinct images is negligibly small " +
    "(collision probability approximately 2^{-128} per pair). MD5 was preferred over SHA-256 for " +
    "its faster computation speed, which is advantageous when processing datasets of tens of " +
    "thousands of files."
  ));

  // 4.3
  elements.push(h2("4.3 HSV-Based Leaf Segmentation"));
  elements.push(para(
    "Leaf segmentation is the process of generating a binary mask that distinguishes leaf tissue " +
    "from background regions in an image. Applying this mask before classification focuses the " +
    "model's attention on diagnostically relevant leaf pixels, suppressing background features — " +
    "such as the grey studio backdrop in PlantVillage images or soil and sky in field photographs " +
    "— that could otherwise introduce spurious correlations between background content and disease " +
    "labels. This preprocessing step is particularly important for improving generalisation to " +
    "field images, where background appearance differs substantially from the controlled " +
    "PlantVillage acquisition environment."
  ));
  elements.push(para(
    "The PlantX segmentation pipeline employs HSV colour space thresholding, a computationally " +
    "efficient approach that exploits the separation of chromatic information (Hue, Saturation) " +
    "from luminance (Value) in the HSV colour space. The segmentation algorithm proceeds through " +
    "the following steps. First, the input image is read in BGR channel order (the default in " +
    "OpenCV) and converted to the HSV colour space using the cv2.cvtColor function with the " +
    "COLOR_BGR2HSV flag. This transformation decouples colour content from brightness, enabling " +
    "robust thresholding under varying illumination conditions."
  ));
  elements.push(para(
    "Second, a binary mask is generated by applying the following saturation and value thresholds: " +
    "pixels are classified as leaf tissue if their Saturation channel value exceeds 50 (on the " +
    "0–255 scale) and their Value channel exceeds 40. The Saturation threshold discriminates " +
    "chromatic leaf tissue from achromatic background (which has low saturation regardless of " +
    "value), while the Value threshold excludes very dark pixels that correspond to shadows or " +
    "imaging artefacts. Formally:"
  ));
  elements.push(equation(
    "mask(x,y) = 1  iff  S(x,y) > 50  AND  V(x,y) > 40"
  ));
  elements.push(para(
    "Third, morphological operations are applied to the binary mask to eliminate noise and fill " +
    "holes. A morphological opening operation (erosion followed by dilation with a 5×5 elliptical " +
    "structuring element) removes small spurious foreground regions caused by background texture " +
    "or sensor noise. A subsequent morphological closing operation (dilation followed by erosion " +
    "with the same structuring element) fills small holes within the leaf mask caused by specular " +
    "highlights or pale leaf regions. The combined open-then-close sequence produces a smooth, " +
    "hole-free leaf mask that accurately delineates the leaf boundary."
  ));
  elements.push(para(
    "Fourth, the binary mask is applied to the original BGR image by elementwise multiplication, " +
    "setting background pixels to zero (black). The masked image is then resized to 224×224 " +
    "pixels and passed to the EfficientNetB0 classification model. The choice of the 224×224 " +
    "input resolution matches the native input size of the EfficientNetB0 architecture and is " +
    "consistent with the ImageNet pre-training convention."
  ));
  elements.push(para(
    "The HSV segmentation approach was selected over alternative methods including neural " +
    "background removal models such as U2-Net and the rembg library. U2-Net, a two-level " +
    "nested U-Net architecture developed for salient object detection, achieves substantially " +
    "higher segmentation accuracy on uncontrolled field images but requires approximately 176 MB " +
    "of on-device storage and introduces inference latency of 400–800 milliseconds per image on " +
    "mobile hardware — costs incompatible with the NFR-01 and NFR-03 requirements. HSV " +
    "thresholding, by contrast, executes in under 5 milliseconds and adds negligible storage " +
    "overhead. Neural segmentation using U2-Net or a comparable architecture is identified as a " +
    "priority enhancement for a future version of PlantX targeting uncontrolled field photography, " +
    "where the chromatic contrast between leaf and background may be insufficient for reliable " +
    "HSV thresholding."
  ));
  elements.push(...figImage("segmentation_samples.png", 614, 340));
  elements.push(caption("Figure 4.2: HSV-based leaf segmentation results. Left: original images. Right: masked images after background suppression."));

  // 4.4
  elements.push(h2("4.4 Data Augmentation"));
  elements.push(para(
    "Data augmentation is a regularisation technique that artificially increases the effective " +
    "size and diversity of the training dataset by applying random perturbations to training " +
    "images during each epoch. Because the augmented images are generated on-the-fly during " +
    "training, augmentation does not require additional disk storage. The primary benefit of " +
    "augmentation is improved model generalisation: by exposing the network to diverse " +
    "perturbations of each training sample, augmentation prevents overfitting to specific " +
    "image characteristics and improves the model's invariance to the corresponding " +
    "nuisance transformations at inference time."
  ));
  elements.push(para(
    "The PlantX augmentation pipeline is applied exclusively to the training split; validation " +
    "and test images are not augmented. The augmentation strategy is designed to simulate the " +
    "natural variation encountered in real-world plant photography: geometric variation " +
    "(orientation and reflection), photometric variation (brightness and colour balance), " +
    "and sensor noise. The following six augmentation operations are applied in sequence " +
    "with specified parameters. Each operation is applied independently with a random " +
    "magnitude drawn uniformly from the specified parameter range."
  ));
  elements.push(para(
    "Table 4.2 summarises each augmentation technique with its parameter settings and the " +
    "practical justification for its inclusion in the pipeline."
  ));
  elements.push(dataTable(
    ["Augmentation Technique", "Parameter", "Rationale"],
    [
      ["Random Horizontal Flip", "p = 0.5 (50% probability)", "Leaves do not have a canonical left-right orientation; flipping doubles the effective training samples for each spatial layout."],
      ["Random Rotation", "±15 degrees", "Simulates variation in phone-capture angle. Limited to ±15° to avoid introducing unrealistic leaf orientations that degrade class-discriminative features."],
      ["Brightness Jitter", "±20% (factor range [0.8, 1.2])", "Accounts for differences in ambient lighting between capture environments. Prevents the model from exploiting absolute luminance as a diagnostic cue."],
      ["Hue Jitter", "±5 degrees on HSV Hue channel", "Simulates minor colour cast variation due to camera white balance differences. Limited range preserves the green-to-yellow/brown colour transitions critical for disease severity."],
      ["Saturation Jitter", "±20% (factor range [0.8, 1.2])", "Models variation in colour vividness across different smartphone camera sensors and lighting conditions. Works synergistically with hue jitter to improve colour robustness."],
      ["Gaussian Noise Injection", "σ = 0.01 (additive, pixel range [0,1])", "Simulates sensor noise in low-light capture conditions and JPEG compression artefacts. Low σ ensures noise is sub-perceptual while providing gradient-level regularisation."],
    ]
  ));
  elements.push(caption("Table 4.2: Data augmentation techniques, parameters, and rationale."));
  elements.push(para(
    "The choice to limit rotation to ±15° rather than the full ±30° or 90° rotations employed in " +
    "some prior works reflects a deliberate trade-off. Larger rotations introduce greater spatial " +
    "invariance but can rotate diagnostic lesion patterns to orientations where they are no longer " +
    "distinguishable from healthy tissue, introducing false negatives during augmented training. " +
    "The moderate rotation range of ±15° captures realistic camera tilt variation without " +
    "generating pathologically implausible images."
  ));
  elements.push(para(
    "Similarly, hue jitter is restricted to ±5° on the HSV Hue channel — substantially narrower " +
    "than the ±30° or ±50° ranges sometimes reported in the literature. This conservative choice " +
    "is deliberate: the hue of diseased tissue (characteristically shifting from green toward " +
    "yellow, brown, or black depending on the pathogen) is a primary diagnostic cue. Aggressive " +
    "hue perturbation would shift healthy green tissue into the diagnostic colour range of certain " +
    "diseases, creating label noise in the augmented training set. The ±5° range simulates camera " +
    "white balance variation without disrupting the pathologically significant green-to-yellow " +
    "colour gradient."
  ));
  elements.push(para(
    "Figure 4.3 illustrates examples of augmented images generated by the pipeline for a " +
    "representative tomato leaf sample. The progressive application of rotation, brightness " +
    "adjustment, and noise injection produces visually realistic variants while preserving " +
    "all diagnostically relevant symptom characteristics."
  ));
  elements.push(...figImage("augmentation_samples.png", 614, 360));
  elements.push(caption("Figure 4.3: Data augmentation examples. Each row shows the original image and six augmented variants generated by the pipeline."));

  // 4.5
  elements.push(h2("4.5 Dataset Splitting Strategy"));
  elements.push(para(
    "The de-duplicated dataset of 53,063 images was divided into three non-overlapping partitions: " +
    "a training set (70%), a validation set (15%), and a test set (15%). The training set is used " +
    "exclusively for gradient-based parameter optimisation during model training. The validation " +
    "set is used to monitor generalisation performance during training, to tune hyperparameters, " +
    "and to determine early stopping criteria. The test set is held out entirely until the final " +
    "model evaluation, providing an unbiased estimate of the model's out-of-sample performance " +
    "that is not subject to selection bias from hyperparameter tuning."
  ));
  elements.push(para(
    "The splitting procedure employs stratified random sampling, in which the class proportions " +
    "of the full dataset are preserved in each of the three partitions. Stratified splitting is " +
    "essential for class-imbalanced datasets because naive random splitting can produce " +
    "validation or test sets with under-representation of minority classes, causing the estimated " +
    "accuracy to be dominated by majority-class performance and to underestimate the model's " +
    "error rate on rarer disease categories. The PlantVillage dataset's mild class imbalance " +
    "(1,000–2,526 images per class) means that stratification primarily affects the smaller " +
    "classes, but is applied uniformly for methodological rigour."
  ));
  elements.push(para(
    "Stratification was implemented using the train_test_split function from the scikit-learn " +
    "library with the stratify parameter set to the class label array. The splitting was applied " +
    "in two sequential stages: first, a 70/30 split separated training from the remaining pool; " +
    "second, the 30% pool was further split 50/50 to yield the 15% validation and 15% test sets, " +
    "each with class proportions matching the original dataset. The random seed was fixed to " +
    "ensure reproducibility across runs."
  ));
  elements.push(dataTable(
    ["Plant Group", "Total Images (post dedup)", "Train (70%)", "Validation (15%)", "Test (15%)"],
    [
      ["Tomato (10 classes)", "~17,720", "~12,404", "~2,658", "~2,658"],
      ["Apple (4 classes)", "~3,566", "~2,496", "~535", "~535"],
      ["Potato (3 classes)", "~2,104", "~1,473", "~316", "~315"],
      ["Corn / Maize (4 classes)", "~3,764", "~2,635", "~565", "~564"],
      ["Grape (4 classes)", "~3,968", "~2,778", "~595", "~595"],
      ["Pepper, Bell (2 classes)", "~2,418", "~1,693", "~363", "~362"],
      ["Other Species (11 classes)", "~19,523", "~13,666", "~2,929", "~2,928"],
      ["Total (38 classes)", "~53,063", "~37,145", "~7,961", "~7,957"],
    ]
  ));
  elements.push(caption("Table 4.3: Dataset split distribution by plant group (post duplicate-removal, approximate counts)."));
  elements.push(para(
    "The 70/15/15 split ratio allocates the largest possible proportion of the available data " +
    "to training without excessively reducing the size of the evaluation sets. With approximately " +
    "8,000 images each in the validation and test sets — distributed across 38 classes — each " +
    "class is represented by approximately 200–350 evaluation images, providing sufficient " +
    "statistical power to estimate per-class accuracy with confidence intervals of approximately " +
    "±3 percentage points at the 95% confidence level."
  ));

  // 4.6
  elements.push(h2("4.6 Data Pipeline Implementation"));
  elements.push(para(
    "The training data pipeline was implemented using the tf.data API, TensorFlow's high-performance " +
    "input pipeline framework. The tf.data pipeline enables efficient data loading, preprocessing, " +
    "and augmentation through a declarative sequence of transformation operations that are " +
    "automatically parallelised and prefetched to overlap data preprocessing with model training " +
    "on the GPU. This pipelining is critical for achieving high GPU utilisation during training, " +
    "as the GPU would otherwise idle while waiting for the CPU-bound data loading and augmentation " +
    "operations to complete."
  ));
  elements.push(para(
    "The pipeline is constructed as follows. Image file paths and corresponding integer class " +
    "labels are assembled into a tf.data.Dataset using tf.data.Dataset.from_tensor_slices. " +
    "A map operation applies a load-and-preprocess function to each sample, which reads the " +
    "JPEG file, decodes it into a float32 tensor, resizes to 224×224 using bilinear interpolation, " +
    "and applies the augmentation operations described in Section 4.4 to training-set samples. " +
    "The pipeline then applies shuffling (with a shuffle buffer equal to the full dataset size " +
    "for maximal randomisation), batching to the specified batch size, and prefetching with " +
    "tf.data.AUTOTUNE to allow the runtime to determine the optimal prefetch buffer size."
  ));
  elements.push(para(
    "A critical pipeline configuration requirement arises from the use of tf.distribute.MirroredStrategy " +
    "for multi-GPU training on Kaggle's dual-T4 infrastructure (detailed in Section 5.5). " +
    "MirroredStrategy requires that each replica receive a batch of identical size, as it " +
    "distributes the global batch by splitting it evenly across replicas. If the dataset size " +
    "is not divisible by the global batch size, the final batch will be smaller than the global " +
    "batch size, producing unequal replica batch sizes that cause MirroredStrategy to raise a " +
    "runtime error. To prevent this, the pipeline sets drop_remainder=True in the batch operation, " +
    "discarding the incomplete final batch of each epoch. The practical effect is the loss of at " +
    "most (batch_size - 1) training samples per epoch — a negligible fraction of the 37,000+ " +
    "training images."
  ));
  elements.push(para(
    "The validation and test pipelines follow an identical structure except that augmentation is " +
    "omitted, drop_remainder is set to False (since MirroredStrategy is used only for the " +
    "training step), and shuffling is disabled to ensure reproducible evaluation across runs. " +
    "All three pipelines cache the loaded and resized images to memory after the first epoch " +
    "using the .cache() operator, eliminating redundant file I/O and decode operations in " +
    "subsequent epochs and substantially accelerating training throughput."
  ));

  elements.push(pb());

  // ─────────────────────────────────────────────
  // CHAPTER 5 — METHODOLOGY
  // ─────────────────────────────────────────────
  elements.push(h1("Chapter 5: Methodology"));

  elements.push(para(
    "This chapter presents the complete machine learning methodology underpinning the PlantX " +
    "plant disease diagnosis system. It covers the end-to-end training pipeline, the " +
    "EfficientNetB0 architecture and its selection rationale, the two-phase training strategy, " +
    "multi-GPU distribution, hyperparameter configuration, and the post-training pipeline " +
    "encompassing Grad-CAM explainability, disease severity estimation, and TFLite model " +
    "conversion. Each methodological decision is justified in terms of its contribution to " +
    "the system's performance, efficiency, and deployment suitability."
  ));

  // 5.1
  elements.push(h2("5.1 Machine Learning Pipeline Overview"));
  elements.push(para(
    "Figure 5.1 presents a schematic overview of the complete PlantX machine learning pipeline, " +
    "from raw dataset to deployed TFLite model. The pipeline consists of six sequential stages: " +
    "(1) dataset acquisition and de-duplication, (2) HSV-based leaf segmentation and preprocessing, " +
    "(3) data augmentation and tf.data pipeline construction, (4) two-phase EfficientNetB0 " +
    "training with MirroredStrategy, (5) model evaluation and selection, and (6) TFLite " +
    "conversion and quantisation for mobile deployment. The Grad-CAM and severity estimation " +
    "modules operate post-inference on the deployed model and are detailed in Sections 5.7 " +
    "and 5.8 respectively."
  ));
  elements.push(...figImage("ml_pipeline.png", 614, 260));
  elements.push(caption("Figure 5.1: PlantX end-to-end machine learning pipeline from dataset to deployed TFLite model."));
  elements.push(para(
    "The pipeline follows the transfer learning paradigm: a backbone network pre-trained on " +
    "ImageNet serves as a feature extractor whose generalised visual representations are " +
    "adapted to the domain-specific task of plant disease classification through supervised " +
    "fine-tuning. This approach is well-suited to the PlantVillage classification task, " +
    "where the visual features relevant to disease recognition (textures, colour patterns, " +
    "edge structures) share substantial overlap with the low- and mid-level visual features " +
    "learned from the ImageNet corpus. The two-phase training strategy described in " +
    "Section 5.4 further refines this adaptation while guarding against catastrophic " +
    "forgetting of the pre-trained representations."
  ));

  // 5.2
  elements.push(h2("5.2 EfficientNetB0 Architecture"));
  elements.push(para(
    "EfficientNetB0 is the baseline model of the EfficientNet family, introduced by Tan and " +
    "Le (2019) and discovered through a neural architecture search constrained to a fixed " +
    "FLOP budget. Its defining contribution is compound scaling: the simultaneous scaling " +
    "of network depth (number of layers), width (number of channels per layer), and input " +
    "resolution according to a set of fixed scaling coefficients. Compound scaling is " +
    "formalised by the following equations, where φ (phi) is the user-specified compound " +
    "coefficient and α, β, γ are constants (α = 1.2, β = 1.1, γ = 1.15) derived by " +
    "grid search on B0:"
  ));
  elements.push(equation(
    "Depth:       d = α^φ = 1.2^φ\n" +
    "Width:       w = β^φ = 1.1^φ\n" +
    "Resolution:  r = γ^φ = 1.15^φ\n" +
    "Subject to:  α · β² · γ² ≈ 2,  so FLOPs ≈ 2^φ"
  ));
  elements.push(para(
    "At φ = 0 (the B0 baseline), the network has depth d = 1, width w = 1, and input " +
    "resolution r = 224 × 224 pixels. The B0 model contains 5.3 million parameters, " +
    "requires 0.39 billion FLOPs per forward pass, and achieves 77.1% top-1 accuracy " +
    "on ImageNet — a markedly superior accuracy-per-FLOP ratio compared to architectures " +
    "of comparable or greater size."
  ));
  elements.push(para(
    "The fundamental computational unit of EfficientNetB0 is the Mobile Inverted Bottleneck " +
    "Convolution (MBConv) block. The MBConv block performs the following sequence of " +
    "operations: (1) an expansion pointwise convolution that increases the number of channels " +
    "by an expansion ratio (typically 1 or 6), (2) a depth-wise separable convolution that " +
    "applies a spatial filter to each channel independently, (3) a Squeeze-and-Excitation " +
    "(SE) attention module, and (4) a projection pointwise convolution that restores the " +
    "channel count to its original value. A residual connection is added between the block's " +
    "input and output if the input and output channel counts are equal."
  ));
  elements.push(para(
    "The Squeeze-and-Excitation module is of particular relevance to the plant disease " +
    "classification task. The SE module first applies global average pooling to produce a " +
    "channel descriptor vector, then passes this vector through two fully connected layers " +
    "with a sigmoid gating activation to produce a channel-wise attention weight vector. " +
    "This weight vector is applied to the feature map by elementwise multiplication, " +
    "recalibrating channel responses to emphasise informative channels (e.g., those " +
    "encoding specific colour or texture patterns diagnostic of a particular disease) and " +
    "suppress uninformative ones. This attention mechanism is particularly beneficial for " +
    "distinguishing disease categories whose symptoms differ primarily in colour distribution " +
    "rather than gross spatial structure."
  ));
  elements.push(para(
    "In the PlantX implementation, the EfficientNetB0 backbone is instantiated using the " +
    "tf.keras.applications.EfficientNetB0 class with ImageNet pre-trained weights, " +
    "include_top=False to exclude the original 1000-class classification head, and " +
    "input_shape=(224, 224, 3). EfficientNetB0 includes a built-in Rescaling layer " +
    "that normalises input pixel values from the [0, 255] integer range to [0.0, 1.0] " +
    "floating-point values by multiplying by 1/255. This internal normalisation is " +
    "consistent with the ImageNet pre-training convention and eliminates the need for " +
    "an external rescaling preprocessing step. Table 5.1 summarises the layer structure " +
    "of the PlantX model."
  ));
  elements.push(dataTable(
    ["Layer / Block", "Output Shape", "Parameters", "Notes"],
    [
      ["Input Layer", "224 × 224 × 3", "0", "RGB image input"],
      ["Rescaling (1/255)", "224 × 224 × 3", "0", "Built-in to EfficientNetB0"],
      ["Stem Conv 3×3 / BN / Swish", "112 × 112 × 32", "864", "Initial feature extraction"],
      ["MBConv1 × 1 (Stage 1)", "112 × 112 × 16", "1,448", "Expansion ratio 1, k=3"],
      ["MBConv6 × 2 (Stage 2)", "56 × 56 × 24", "6,004", "Expansion ratio 6, k=3"],
      ["MBConv6 × 2 (Stage 3)", "28 × 28 × 40", "10,740", "Expansion ratio 6, k=5"],
      ["MBConv6 × 3 (Stage 4)", "14 × 14 × 80", "54,816", "Expansion ratio 6, k=3"],
      ["MBConv6 × 3 (Stage 5)", "14 × 14 × 112", "111,864", "Expansion ratio 6, k=5, + SE"],
      ["MBConv6 × 4 (Stage 6)", "7 × 7 × 192", "397,920", "Expansion ratio 6, k=5, + SE"],
      ["MBConv6 × 1 (Stage 7)", "7 × 7 × 320", "549,440", "Expansion ratio 6, k=3, + SE"],
      ["Top Conv 1×1 / BN / Swish", "7 × 7 × 1280", "410,880", "Final feature projection"],
      ["Global Average Pooling", "1280", "0", "Spatial aggregation"],
      ["Dropout (rate=0.2)", "1280", "0", "Regularisation (Phase A only)"],
      ["Dense — Softmax(38)", "38", "48,678", "Classification head"],
    ]
  ));
  elements.push(caption("Table 5.1: EfficientNetB0 layer summary as instantiated in PlantX (38-class output)."));

  // 5.3
  elements.push(h2("5.3 Model Selection Rationale"));
  elements.push(para(
    "The selection of EfficientNetB0 as the classification backbone for PlantX was the result " +
    "of a systematic evaluation of candidate architectures against the system's operational " +
    "requirements. The candidate set comprised four architectures representing the most " +
    "widely cited options for plant disease classification in the prior literature: " +
    "MobileNetV2, ResNet-50, VGG-16, and InceptionV3. Each alternative was evaluated " +
    "against four criteria: classification accuracy on the 38-class PlantVillage benchmark, " +
    "on-device model size (TFLite format), inference latency on target Android hardware, " +
    "and architectural properties relevant to the specific texture and colour characteristics " +
    "of plant disease imagery."
  ));
  elements.push(para(
    "MobileNetV2 is an architecture designed specifically for mobile deployment, employing " +
    "inverted residual blocks with linear bottlenecks and depth-wise separable convolutions " +
    "to minimise parameter count and computational cost. When fine-tuned on the PlantVillage " +
    "38-class dataset using the same two-phase training protocol applied to EfficientNetB0, " +
    "MobileNetV2 achieved a test accuracy of 91.2%. While this performance is acceptable " +
    "in absolute terms, it falls 4.4 percentage points below EfficientNetB0's 95.6% test " +
    "accuracy. This gap is attributable to MobileNetV2's lack of a channel attention " +
    "mechanism: the Squeeze-and-Excitation module present in EfficientNetB0's MBConv " +
    "blocks enables explicit recalibration of channel responses to emphasise colour and " +
    "texture patterns diagnostic of specific diseases, a capability absent from MobileNetV2's " +
    "standard depth-wise separable convolutions. In a classification task where inter-class " +
    "differences are often subtle and colour-dependent — for example, distinguishing Early " +
    "Blight from Late Blight in tomato — this attention mechanism provides a meaningful " +
    "accuracy advantage."
  ));
  elements.push(para(
    "ResNet-50 achieves competitive classification accuracy (approximately 94.1% when fine-tuned " +
    "on PlantVillage) but at a parameter cost of 25.6 million — nearly five times the 5.3 million " +
    "parameters of EfficientNetB0. The TFLite Float32 model for ResNet-50 occupies approximately " +
    "98 MB of on-device storage, more than three times the 43 MB of EfficientNetB0's Float32 " +
    "TFLite model. More critically, the 17 MB Float16 TFLite model of EfficientNetB0 is " +
    "approximately 3× smaller than the corresponding ResNet-50 Float16 model (~36 MB), and " +
    "inference latency on the target Snapdragon 665 hardware is approximately 220 ms for " +
    "ResNet-50 versus 95 ms for EfficientNetB0 — a 2.3× latency penalty that approaches the " +
    "NFR-01 (< 500 ms) limit. Given that ResNet-50 also provides no accuracy improvement over " +
    "EfficientNetB0 on this specific task, there is no justification for accepting its " +
    "substantially higher resource cost."
  ));
  elements.push(para(
    "VGG-16 was evaluated as a historical baseline, given its widespread use in early plant " +
    "disease detection literature. With 138 million parameters, a TFLite Float32 model size " +
    "of approximately 520 MB, and an inference latency of approximately 550 ms on mid-range " +
    "Android hardware, VGG-16 is entirely impractical for on-device deployment. Its parameter " +
    "count exceeds the available RAM of many consumer Android devices, and its model file alone " +
    "would consume a substantial fraction of typical device storage. Even ignoring the deployment " +
    "constraints, VGG-16's ImageNet top-1 accuracy of 71.5% — nearly 6 percentage points below " +
    "EfficientNetB0 — indicates that its large parameter count does not translate to superior " +
    "representational efficiency. VGG-16 was therefore eliminated from consideration at the " +
    "architecture selection stage without requiring empirical evaluation on the target dataset."
  ));
  elements.push(para(
    "InceptionV3 (Szegedy et al., 2016) employs factorised convolutions and inception modules " +
    "to achieve high representational capacity with moderate parameter count. At 23.9 million " +
    "parameters, InceptionV3 achieves approximately 77.9% top-1 accuracy on ImageNet and " +
    "approximately 93.5% accuracy when fine-tuned on PlantVillage — superior to MobileNetV2 " +
    "but inferior to EfficientNetB0 by approximately 2.1 percentage points. The corresponding " +
    "TFLite Float16 model occupies approximately 48 MB and exhibits inference latency of " +
    "approximately 310 ms on the target hardware. While InceptionV3 is a viable candidate, " +
    "it provides no accuracy advantage over EfficientNetB0, is larger and slower, and lacks " +
    "the channel attention mechanism that contributes to EfficientNetB0's superior performance " +
    "on colour-discriminative tasks."
  ));
  elements.push(para(
    "EfficientNetB0 achieves the highest test accuracy (95.6%) among the four candidate " +
    "architectures on the PlantVillage 38-class benchmark, while simultaneously offering the " +
    "smallest TFLite model size (17 MB in Float16), the lowest inference latency (approximately " +
    "95 ms on mid-range Android hardware), and the most favourable accuracy-per-parameter ratio. " +
    "These properties are a direct consequence of the compound scaling principle: by simultaneously " +
    "optimising depth, width, and resolution, EfficientNetB0 achieves superior representational " +
    "efficiency compared to architectures that scale only one or two of these dimensions. " +
    "Furthermore, EfficientNetB0's built-in internal normalisation eliminates the need for a " +
    "separate pixel rescaling layer in the deployment pipeline. For these reasons, EfficientNetB0 " +
    "was selected as the classification backbone for the PlantX system."
  ));
  elements.push(...figImage("model_comparison.png", 614, 400));
  elements.push(caption("Figure 5.2: Model comparison across accuracy, parameter count, model size, and inference latency. EfficientNetB0 achieves the best overall profile."));
  elements.push(dataTable(
    ["Model", "Params (M)", "Test Acc (%)", "Inference (ms)", "TFLite Size (MB)", "Selected"],
    [
      ["MobileNetV2", "3.4", "91.2", "~65", "~14", "✗"],
      ["ResNet-50", "25.6", "94.1", "~220", "~36 (F16)", "✗"],
      ["VGG-16", "138.0", "~90.5", "~550", "~520 (F32)", "✗"],
      ["InceptionV3", "23.9", "93.5", "~310", "~48 (F16)", "✗"],
      ["EfficientNetB0", "5.3", "95.6", "~95", "17 (F16)", "✓"],
    ]
  ));
  elements.push(caption("Table 5.2: Comparative evaluation of candidate classification architectures. All accuracy figures obtained by fine-tuning on PlantVillage 38-class dataset with the same training protocol. Inference latency measured on Snapdragon 665 (mid-range Android). TFLite Float16 sizes reported except VGG-16 (Float32 only, impractically large)."));

  // 5.4
  elements.push(h2("5.4 Two-Phase Training Strategy"));
  elements.push(para(
    "The training of the PlantX classification model follows a two-phase protocol designed to " +
    "maximise the benefit of ImageNet pre-training while adapting the model effectively to the " +
    "target domain of plant disease imagery. The two-phase approach is motivated by the risk of " +
    "catastrophic forgetting: if the pre-trained EfficientNetB0 backbone is immediately " +
    "fine-tuned with a large learning rate, the stochastic gradient updates may overwrite the " +
    "valuable generalised visual representations accumulated during ImageNet training before the " +
    "new classification head has converged to a reasonable weight configuration. This risks " +
    "permanently degrading the backbone's representational quality, ultimately producing a " +
    "lower-accuracy model than one trained with a more conservative fine-tuning schedule."
  ));
  elements.push(para(
    "Phase A (Feature Extraction Warm-Up) addresses this risk by freezing all layers of the " +
    "EfficientNetB0 backbone and training only the newly added classification head. During " +
    "Phase A, the backbone weights are held constant at their ImageNet pre-trained values and " +
    "gradients are not computed for backbone parameters (trainable=False). Only the 38-unit " +
    "Dense softmax output layer — comprising 48,678 parameters — receives gradient updates. " +
    "The Adam optimiser is used with a learning rate of 1×10^{-3} and a batch size of 32 images " +
    "per replica (64 total across both T4 GPUs). Training proceeds for up to 15 epochs, with " +
    "early stopping terminating training if validation accuracy does not improve for 5 consecutive " +
    "epochs. Phase A achieves a validation accuracy of 94.1%, confirming that the pre-trained " +
    "EfficientNetB0 features are highly transferable to the plant disease classification task."
  ));
  elements.push(para(
    "Phase B (Selective Fine-Tuning) resumes training with the top 30 layers of the " +
    "EfficientNetB0 backbone unfrozen. The top 30 layers correspond to the upper-level MBConv " +
    "stages (Stages 5–7) and the top convolutional projection layer — the layers whose " +
    "learned representations are most specific to the ImageNet domain and therefore most in " +
    "need of adaptation to plant disease imagery. The lower layers (stem and Stages 1–4) " +
    "remain frozen, preserving the generalised low-level edge and colour detectors that are " +
    "domain-agnostic and require no adaptation. The Adam optimiser is used with a substantially " +
    "reduced learning rate of 1×10^{-5} — two orders of magnitude below the Phase A rate — " +
    "to apply small, cautious gradient updates that refine rather than overwrite the backbone " +
    "representations. Phase B trains for up to 10 additional epochs with the same early stopping " +
    "and learning rate reduction callbacks. Phase B achieves a final validation accuracy of 95.6%, " +
    "representing a 1.5 percentage point improvement over Phase A."
  ));
  elements.push(para(
    "The choice to unfreeze the top 30 layers rather than the full backbone is based on the " +
    "principle of layer specificity: empirical analysis of CNN feature representations has " +
    "established that lower layers learn universal low-level features (edges, colour gradients, " +
    "simple textures) that transfer broadly across visual domains, while upper layers learn " +
    "high-level semantic features specific to the training domain. For plant disease " +
    "classification, the upper-layer representations must capture domain-specific patterns " +
    "such as lesion textures, discolouration gradients, and pathological colour signatures " +
    "that differ substantially from the object-recognition features encoded during ImageNet " +
    "training. Unfreezing only the top 30 layers provides the necessary adaptation flexibility " +
    "for these upper-level representations while preserving the computational efficiency " +
    "benefit of frozen lower layers."
  ));
  elements.push(dataTable(
    ["", "Phase A (Warm-Up)", "Phase B (Fine-Tuning)"],
    [
      ["Layers Trainable", "Dense head only (48,678 params)", "Top 30 EfficientNetB0 + head (~1.2M params)"],
      ["Learning Rate", "1 × 10⁻³", "1 × 10⁻⁵"],
      ["Batch Size (per replica)", "32", "32"],
      ["Max Epochs", "15", "10"],
      ["Optimiser", "Adam", "Adam + weight decay"],
      ["Early Stopping Patience", "5 epochs", "5 epochs"],
      ["Validation Accuracy", "94.1%", "95.6%"],
    ]
  ));
  elements.push(caption("Table 5.3: Two-phase training strategy summary."));

  // 5.5
  elements.push(h2("5.5 Multi-GPU Training with MirroredStrategy"));
  elements.push(para(
    "Model training was conducted on Kaggle's cloud notebook infrastructure using a dual-NVIDIA " +
    "T4 GPU configuration. The T4 GPU provides 16 GB of GDDR6 memory and supports mixed-precision " +
    "training through its Turing Tensor Cores. The dual-T4 configuration provides 32 GB of total " +
    "GPU memory and approximately 2× the single-GPU training throughput, reducing Phase A training " +
    "time from approximately 45 minutes to 25 minutes per run."
  ));
  elements.push(para(
    "Multi-GPU synchronisation is managed by tf.distribute.MirroredStrategy, TensorFlow's " +
    "built-in data-parallel distributed training strategy for single-machine multi-GPU setups. " +
    "MirroredStrategy replicates the model on each GPU, distributes the global batch evenly " +
    "across replicas (16 images per GPU from a global batch of 32), and synchronises gradient " +
    "updates across replicas using an all-reduce communication pattern via NVIDIA's NCCL library. " +
    "The all-reduce operation ensures that each replica maintains identical model weights after " +
    "each parameter update, preserving the mathematical equivalence between single-GPU and " +
    "multi-GPU training (up to numerical precision differences from reduction ordering)."
  ));
  elements.push(para(
    "Model construction and compilation must be performed within the MirroredStrategy scope " +
    "(strategy.scope()) to ensure that variable initialisation, gradient tape allocation, and " +
    "loss reduction are distributed-aware. The global batch size is set to 32, yielding a " +
    "per-replica batch size of 16 for each T4 GPU. The training pipeline sets drop_remainder=True " +
    "in the tf.data batch operation, as described in Section 4.6, to guarantee that all batches " +
    "delivered to MirroredStrategy are of exactly the global batch size and can be evenly divided " +
    "across both replicas. Without drop_remainder=True, the incomplete final batch of each epoch " +
    "would contain fewer than 32 images, which MirroredStrategy cannot divide evenly into two " +
    "equal per-replica batches, causing a runtime shape mismatch error that halts training."
  ));
  elements.push(para(
    "It is noted that Kaggle's T4 GPU access imposes a 9-hour wall-clock limit per notebook " +
    "session, which constrains the maximum number of training epochs that can be completed in " +
    "a single session. The two-phase training schedule was designed with this constraint in mind: " +
    "Phase A (15 epochs) and Phase B (10 epochs) can be completed within a single 9-hour session " +
    "using the dual-T4 configuration, enabling end-to-end training without requiring session " +
    "resumption. Model checkpointing (described in Section 5.6) ensures that the best validation " +
    "checkpoint is saved to disk irrespective of early stopping or session timeout."
  ));

  // 5.6
  elements.push(h2("5.6 Hyperparameter Configuration"));
  elements.push(para(
    "Table 5.4 provides a comprehensive specification of all hyperparameters governing the " +
    "PlantX training pipeline. Hyperparameter values were determined through a combination " +
    "of established transfer learning best practices from the literature and targeted " +
    "empirical trials on the validation set. The final configuration represents the " +
    "best-performing setting identified within the available computational budget."
  ));
  elements.push(dataTable(
    ["Hyperparameter", "Value", "Justification"],
    [
      ["Input Image Size", "224 × 224 × 3", "Native EfficientNetB0 input resolution; matches ImageNet pre-training convention."],
      ["Phase A Learning Rate", "1 × 10⁻³", "Standard Adam learning rate for training a randomly initialised classification head on frozen features."],
      ["Phase B Learning Rate", "1 × 10⁻⁵", "Conservative fine-tuning rate — 100× reduction from Phase A — to prevent catastrophic forgetting."],
      ["Batch Size (global)", "32", "Balances GPU memory utilisation and gradient noise; 16 per T4 GPU under MirroredStrategy."],
      ["Phase A Max Epochs", "15", "Sufficient for head convergence on a frozen backbone; early stopping prevents overfitting."],
      ["Phase B Max Epochs", "10", "Fine-tuning converges faster due to small LR; 10 epochs sufficient for marginal accuracy gains."],
      ["Optimiser", "Adam (β₁=0.9, β₂=0.999, ε=1e-7)", "Adaptive learning rate; standard choice for transfer learning; Phase B adds weight decay."],
      ["Weight Decay (Phase B)", "1 × 10⁻⁴", "L2 regularisation on unfrozen backbone weights to prevent overfitting during fine-tuning."],
      ["Loss Function", "Categorical Cross-Entropy", "Standard multi-class classification loss; compatible with softmax output."],
      ["Dropout Rate", "0.2 (before output Dense)", "Regularisation on backbone output; consistent with original EfficientNetB0 paper recommendation."],
      ["Early Stopping Patience", "5 epochs", "Allows temporary plateaus in validation accuracy while terminating clearly stagnant training."],
      ["LR Reduction Factor", "0.5 (ReduceLROnPlateau)", "Halves LR on validation loss plateau (patience=3) to escape local optima."],
      ["Horizontal Flip", "p = 0.5", "See Section 4.4."],
      ["Rotation Range", "±15°", "See Section 4.4."],
      ["Brightness Jitter", "±20%", "See Section 4.4."],
      ["Hue Jitter", "±5°", "See Section 4.4."],
      ["Saturation Jitter", "±20%", "See Section 4.4."],
      ["Gaussian Noise σ", "0.01", "See Section 4.4."],
    ]
  ));
  elements.push(caption("Table 5.4: Comprehensive hyperparameter specification for the PlantX training pipeline."));
  elements.push(para(
    "Three Keras callbacks are employed during both training phases to automate training " +
    "management. EarlyStopping monitors validation accuracy with a patience of 5 epochs; if " +
    "validation accuracy fails to improve for 5 consecutive epochs, training is terminated and " +
    "the weights from the best epoch are restored via restore_best_weights=True. " +
    "ReduceLROnPlateau monitors validation loss with a patience of 3 epochs and a reduction " +
    "factor of 0.5, halving the learning rate when validation loss plateaus to enable finer " +
    "gradient descent steps near convergence. ModelCheckpoint saves the model weights to disk " +
    "whenever the validation accuracy improves, ensuring that the best checkpoint is preserved " +
    "even if training is subsequently terminated by early stopping or a session timeout."
  ));

  // 5.7
  elements.push(h2("5.7 Grad-CAM Explainability"));
  elements.push(para(
    "Gradient-weighted Class Activation Mapping (Grad-CAM), introduced by Selvaraju et al. " +
    "(2017), is a technique for producing visual explanations of CNN classification decisions " +
    "by combining gradient information from the output class score with the spatial activation " +
    "maps of a target convolutional layer. Grad-CAM produces a coarse localisation heatmap " +
    "that highlights the image regions most influential to the predicted class, providing " +
    "an intuitive visual explanation of the classification without requiring modification of " +
    "the network architecture."
  ));
  elements.push(para(
    "In the context of plant disease diagnosis, Grad-CAM serves a crucial function beyond " +
    "technical explainability: it provides visual evidence that the model is attending to " +
    "the leaf tissue and the lesion regions most characteristic of the diagnosed disease, " +
    "rather than to irrelevant image regions such as background artefacts or leaf edges. " +
    "For a farmer receiving a disease diagnosis, a Grad-CAM overlay that highlights the " +
    "specific lesions or discolouration patterns on the leaf provides tangible, interpretable " +
    "justification for the classification decision, substantially improving perceived " +
    "trustworthiness and the likelihood of acting on the diagnosis."
  ));
  elements.push(para(
    "Formally, the Grad-CAM heatmap for predicted class c is computed as follows. First, the " +
    "gradient of the class score y^c with respect to the feature map activations A^k of the " +
    "target convolutional layer (the last convolutional layer of EfficientNetB0, layer index " +
    "conv_top in the keras model) is computed via automatic differentiation. The importance " +
    "weight α_k^c for the k-th feature map is defined as the global average of these gradients " +
    "over the spatial dimensions (i, j):"
  ));
  elements.push(equation(
    "α_k^c = (1 / Z) · Σ_i Σ_j  ∂y^c / ∂A^k_{ij}"
  ));
  elements.push(para(
    "The Grad-CAM heatmap is then computed as the ReLU of the linear combination of feature " +
    "maps weighted by their importance coefficients:"
  ));
  elements.push(equation(
    "Grad-CAM(x) = ReLU( Σ_k  α_k^c · A^k )"
  ));
  elements.push(para(
    "The ReLU activation retains only the feature map channels that have a positive influence " +
    "on the target class score, discarding channels that are more strongly associated with " +
    "other classes. The resulting heatmap is upsampled from the spatial resolution of the " +
    "target convolutional layer (7×7 for EfficientNetB0's last conv layer) to the input " +
    "image resolution (224×224) using bilinear interpolation, normalised to the [0, 1] range, " +
    "and converted to a colour map (JET in the PlantX implementation) for visualisation. " +
    "The colour map is superimposed on the original leaf image as a semi-transparent overlay " +
    "with alpha = 0.4, producing a composite visualisation in which warm colours (red, yellow) " +
    "indicate high importance and cool colours (blue, green) indicate low importance."
  ));
  elements.push(para(
    "The choice of the last convolutional layer of EfficientNetB0 as the Grad-CAM target " +
    "layer is standard for architectures of this type and reflects the principle that the " +
    "last convolutional layer's feature maps encode the highest-level semantic representations " +
    "before spatial aggregation occurs via global average pooling. Feature maps at this layer " +
    "have the coarsest spatial resolution but the richest semantic content, making them ideal " +
    "for generating class-discriminative spatial heatmaps. Figure 5.3 presents Grad-CAM " +
    "overlays for a selection of correctly classified disease images, demonstrating that the " +
    "model consistently attends to lesion regions and discolouration patterns consistent with " +
    "the diagnosed disease."
  ));
  elements.push(...figImage("gradcam_samples.png", 614, 380));
  elements.push(caption("Figure 5.3: Grad-CAM heatmap overlays for representative PlantVillage disease images. Warm regions indicate the leaf areas most influential to the classification decision."));

  // 5.8
  elements.push(h2("5.8 Disease Severity Estimation"));
  elements.push(para(
    "The PlantX severity estimation module quantifies the extent of disease progression in a " +
    "diagnosed leaf image by computing the proportion of visible leaf area exhibiting " +
    "characteristic symptom coloration. The module operates on the HSV-segmented leaf image " +
    "(background-masked) produced by the preprocessing pipeline described in Section 4.3, " +
    "ensuring that severity calculations are performed exclusively on leaf tissue pixels."
  ));
  elements.push(para(
    "The severity algorithm applies three colour-based pixel classification rules to the " +
    "RGB leaf image, each targeting a distinct symptom category. Yellow pixels — characteristic " +
    "of early-stage chlorosis, fungal lesion halos, and nutrient deficiency symptoms — are " +
    "identified by the condition R > 150, G > 130, B < 80, which captures the high red and " +
    "green channel values with low blue channel values characteristic of yellow coloration. " +
    "Brown pixels — characteristic of necrotic tissue, late-stage fungal lesions, and bacterial " +
    "blight — are identified by R > 100, G < 90, B < 80, which captures the elevated red " +
    "channel with suppressed green and blue channels characteristic of brown-black " +
    "discolouration. Dark pixels — characteristic of severely necrotic tissue, advanced " +
    "late blight, or sooty mould — are identified by mean pixel intensity (R + G + B)/3 < 60, " +
    "capturing all darkened tissue regardless of specific hue."
  ));
  elements.push(para(
    "The overall severity ratio is computed as the proportion of foreground (non-background) " +
    "leaf pixels classified as symptomatic by any of the three rules:"
  ));
  elements.push(equation(
    "severity_ratio = (N_yellow + N_brown + N_dark) / N_leaf_foreground"
  ));
  elements.push(para(
    "where N_yellow, N_brown, N_dark are the counts of pixels satisfying the respective " +
    "colour conditions, and N_leaf_foreground is the total count of non-background leaf " +
    "pixels in the HSV-segmented image. Note that a pixel satisfying multiple conditions " +
    "is counted once in the numerator; the three pixel sets are unioned before division. " +
    "The severity ratio is mapped to a categorical severity label according to the " +
    "following thresholds, defined based on established plant pathology severity " +
    "rating scales:"
  ));
  elements.push(dataTable(
    ["Severity Label", "Severity Ratio", "Clinical Interpretation", "Recommended Action"],
    [
      ["Mild", "< 10%", "Early infection stage; limited tissue affected; disease contained", "Monitor closely; targeted fungicide application if pathogen identified"],
      ["Moderate", "10% – 35%", "Active spreading infection; significant proportion of tissue affected", "Immediate treatment recommended; remove heavily affected leaves"],
      ["Severe", "≥ 35%", "Advanced infection; majority of leaf area symptomatic; risk of total loss", "Urgent intervention required; consider removal of affected plants to prevent spread"],
    ]
  ));
  elements.push(caption("Table 5.5: Disease severity thresholds and clinical interpretation."));
  elements.push(para(
    "The colour threshold parameters (R > 150 for yellow detection, etc.) were determined " +
    "empirically through inspection of PlantVillage disease images across multiple categories, " +
    "selecting values that maximise agreement with visual expert assessment of symptomatic " +
    "tissue proportion on a sample validation set. The three-category severity scheme (Mild, " +
    "Moderate, Severe) with 10% and 35% thresholds aligns with the widely used Horsfall-Barratt " +
    "severity rating scale in plant pathology, adapted for binary-mask-based pixel counting " +
    "rather than visual area estimation."
  ));
  elements.push(...figImage("severity_analysis.png", 614, 300));
  elements.push(caption("Figure 5.4: Disease severity estimation results. Top row: original images. Middle row: symptomatic pixel masks. Bottom row: severity category labels and percentages."));

  // 5.9
  elements.push(h2("5.9 TFLite Conversion and Quantisation"));
  elements.push(para(
    "The Keras EfficientNetB0 model trained during Phase B is converted to TensorFlow Lite " +
    "format for on-device deployment on Android. The TFLite conversion pipeline transforms " +
    "the Keras SavedModel into a FlatBuffer binary representation optimised for inference on " +
    "mobile hardware, applying operator fusion, constant folding, and dead code elimination " +
    "to minimise model size and inference latency. Three quantisation variants of the deployed " +
    "model were evaluated: Float32 (baseline, no quantisation), Dynamic Range Quantisation, " +
    "and Float16 Quantisation."
  ));
  elements.push(para(
    "Float32 conversion preserves the full 32-bit floating-point precision of all model " +
    "weights and activations, producing the largest TFLite model at approximately 43 MB but " +
    "with zero accuracy degradation relative to the Keras model. The Float32 model serves as " +
    "the accuracy reference baseline and is used for validation of the quantised variants."
  ));
  elements.push(para(
    "Dynamic Range Quantisation applies post-training 8-bit quantisation to the model's " +
    "weights, reducing each 32-bit float weight to an 8-bit integer by computing a per-tensor " +
    "scale and zero-point during conversion. Activations remain in Float32 during inference " +
    "and are dynamically quantised to Int8 at each layer boundary. Dynamic range quantisation " +
    "does not require a representative calibration dataset and is the simplest quantisation " +
    "mode to apply. The resulting model is approximately 12 MB — a 3.6× reduction from the " +
    "Float32 baseline — at the cost of a minor accuracy drop of 0.3 percentage points " +
    "(from 95.6% to 95.3%). The accuracy drop is primarily attributable to weight quantisation " +
    "rounding errors in the MBConv expansion layers, where the large expansion ratio amplifies " +
    "small weight perturbations."
  ));
  elements.push(para(
    "Float16 Quantisation converts all Float32 model weights to Float16 (16-bit half-precision " +
    "floating-point), reducing model size by 2× to approximately 17 MB. Unlike dynamic range " +
    "quantisation, Float16 quantisation preserves the floating-point representation of weights, " +
    "avoiding the quantisation error introduced by integer rounding. On hardware with native " +
    "Float16 support — including modern Qualcomm Adreno GPUs and Apple Silicon — Float16 " +
    "inference can execute at full native precision with hardware-accelerated throughput. " +
    "The Float16 TFLite model exhibits zero measurable accuracy degradation relative to " +
    "the Float32 baseline (both 95.6% test accuracy on the evaluation set), making it the " +
    "unambiguously superior choice for deployment: it achieves the same accuracy as Float32 " +
    "at 2.5× smaller model size, and is more accurate than dynamic quantisation at 1.4× " +
    "larger model size."
  ));
  elements.push(para(
    "On the basis of this comparison, the Float16 TFLite model is deployed in the PlantX " +
    "Android application. The 17 MB model file is packaged within the Flutter application's " +
    "assets bundle, loaded at application startup into an Interpreter object provided by the " +
    "tflite_flutter Dart package, and invoked for each diagnosis request with a 224×224×3 " +
    "Float32 input tensor. The model's output is a 1×38 Float32 probability vector, from " +
    "which the top-1 class and confidence score are extracted. The entire inference pipeline " +
    "— including image preprocessing, TFLite invocation, and output decoding — executes in " +
    "approximately 95 milliseconds on a Snapdragon 665 device, comfortably within the " +
    "NFR-01 latency target of 500 milliseconds."
  ));
  elements.push(dataTable(
    ["Quantisation Mode", "Model Size (MB)", "Test Accuracy (%)", "Accuracy Drop (pp)", "Avg Latency (ms)", "Deployed"],
    [
      ["Float32 (baseline)", "43", "95.6", "0.0", "~145", "No"],
      ["Dynamic Range (Int8 weights)", "12", "95.3", "−0.3", "~80", "No"],
      ["Float16 (half-precision)", "17", "95.6", "0.0", "~95", "Yes ✓"],
    ]
  ));
  elements.push(caption("Table 5.6: Comparison of TFLite quantisation modes. Float16 is deployed as it achieves the same accuracy as Float32 at 2.5× smaller size. Latency measured on Snapdragon 665 (mid-range Android). pp = percentage points."));

  elements.push(pb());

  return elements;
};
