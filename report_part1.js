module.exports = function getPart1(h) {
  const { h1, h2, h3, para, bullet, numbered, equation, caption, figImage, dataTable, pb, sp, figPlaceholder } = h;

  const elements = [];

  // ─────────────────────────────────────────────
  // COVER PAGE
  // ─────────────────────────────────────────────
  elements.push(sp(4));
  elements.push(para("Ahram Canadian University", { bold: true, size: 28, align: "center" }));
  elements.push(para("Faculty of Computer Science and Information Technology", { bold: true, size: 26, align: "center" }));
  elements.push(sp(2));
  elements.push(para("───────────────────────────────────────", { align: "center", color: "2E7D32" }));
  elements.push(sp(2));
  elements.push(para("PlantX", { bold: true, size: 56, align: "center", color: "2E7D32" }));
  elements.push(para("An Intelligent Plant Disease Diagnosis System", { bold: true, size: 32, align: "center" }));
  elements.push(sp(2));
  elements.push(para("Graduation Project Report", { bold: true, size: 28, align: "center" }));
  elements.push(para("Academic Year 2025–2026", { size: 24, align: "center" }));
  elements.push(sp(2));
  elements.push(para("───────────────────────────────────────", { align: "center", color: "2E7D32" }));
  elements.push(sp(2));
  elements.push(para("Submitted by:", { bold: true, size: 24, align: "center" }));
  elements.push(para("Ann Hany", { size: 24, align: "center" }));
  elements.push(para("Mariam Maher", { size: 24, align: "center" }));
  elements.push(para("Mennah Ayman", { size: 24, align: "center" }));
  elements.push(para("Mazen Mohamed", { size: 24, align: "center" }));
  elements.push(para("Felopateer Philip", { size: 24, align: "center" }));
  elements.push(para("Abdallah Ahmed", { size: 24, align: "center" }));
  elements.push(sp(2));
  elements.push(para("Supervised by:", { bold: true, size: 24, align: "center" }));
  elements.push(para("Dr. Ahmed Seif Fadel", { size: 24, align: "center" }));
  elements.push(pb());

  // ─────────────────────────────────────────────
  // ABSTRACT
  // ─────────────────────────────────────────────
  elements.push(h1("Abstract"));
  elements.push(para(
    "Agricultural crop diseases represent one of the most significant threats to global food security, " +
    "causing annual yield losses estimated at 20–40% of total production worldwide. The timely and accurate " +
    "identification of plant diseases is essential to enable targeted interventions and minimize economic damage. " +
    "However, conventional diagnostic approaches rely heavily on the expertise of plant pathologists, whose " +
    "availability is severely limited in rural and developing regions where the impact of crop disease is most acute."
  ));
  elements.push(para(
    "This report presents PlantX, a mobile-first intelligent plant disease diagnosis system designed for " +
    "Android devices. The system integrates a deep learning pipeline based on EfficientNetB0 transfer learning, " +
    "trained on the PlantVillage dataset to classify 38 distinct plant disease categories. A two-phase training " +
    "strategy — feature extraction followed by selective fine-tuning — yields a test accuracy of 95.6%, an " +
    "F1-score of 0.955, and an AUC of 0.999 on the held-out evaluation set."
  ));
  elements.push(para(
    "The system incorporates HSV-based leaf segmentation for background suppression, data augmentation " +
    "strategies including random flipping, rotation, brightness adjustment, hue/saturation perturbation, and " +
    "Gaussian noise injection to improve model robustness. MD5-based duplicate detection prevents redundant " +
    "image submissions from inflating the dataset. The trained model is converted to TensorFlow Lite format " +
    "and deployed on-device, enabling offline inference with sub-500 millisecond response times."
  ));
  elements.push(para(
    "Explainability is achieved through Gradient-weighted Class Activation Mapping (Grad-CAM), which " +
    "produces visual heatmaps highlighting the image regions most influential to the classification decision. " +
    "A complementary severity estimation module applies color analysis to quantify the proportion of affected " +
    "leaf tissue. The Flutter-based client application follows a clean architecture pattern using the BLoC " +
    "state management paradigm, and interfaces with Firebase Authentication, Cloud Firestore, and Cloudinary " +
    "for user management, diagnostic history persistence, and image hosting respectively."
  ));
  elements.push(para(
    "Evaluation results demonstrate that PlantX achieves diagnostic performance comparable to state-of-the-art " +
    "web-based systems while operating within the resource constraints of consumer Android hardware. The system " +
    "represents a practical contribution toward democratizing access to expert-level plant health monitoring " +
    "for smallholder farmers globally."
  ));
  elements.push(para(
    "Keywords: plant disease detection, EfficientNetB0, transfer learning, TensorFlow Lite, mobile AI, " +
    "Grad-CAM, Flutter, PlantVillage, image classification."
  ));
  elements.push(pb());

  // ─────────────────────────────────────────────
  // CHAPTER 1 — INTRODUCTION
  // ─────────────────────────────────────────────
  elements.push(h1("Chapter 1: Introduction"));

  // 1.1
  elements.push(h2("1.1 Background and Motivation"));
  elements.push(para(
    "Agriculture underpins the livelihoods of more than 2.5 billion people worldwide and contributes " +
    "approximately 4% of global gross domestic product, rising to over 25% in the least developed economies " +
    "(World Bank, 2023). Despite its foundational importance, the agricultural sector faces persistent and " +
    "escalating threats from plant diseases caused by fungal pathogens, bacteria, viruses, and environmental " +
    "stressors. The Food and Agriculture Organization of the United Nations (FAO) estimates that crop diseases " +
    "are responsible for the loss of 20–40% of global food production annually, translating to economic losses " +
    "exceeding USD 220 billion per year."
  ));
  elements.push(para(
    "Smallholder farmers, who cultivate more than 70% of the food consumed in developing nations, are " +
    "disproportionately affected by this challenge. These farmers typically lack access to trained agronomists " +
    "or plant pathologists who could provide timely diagnostic guidance. In sub-Saharan Africa, for example, " +
    "the ratio of extension workers to farmers can exceed 1:3,000, rendering individual advisory services " +
    "practically inaccessible. The consequence is that diseases frequently go unidentified until they have " +
    "spread across entire fields, by which point remediation options are severely limited."
  ));
  elements.push(para(
    "The rapid proliferation of smartphones in developing regions presents a transformative opportunity to " +
    "bridge this diagnostic gap. Global smartphone penetration reached 78% in 2024, and sub-Saharan Africa — " +
    "a region historically underserved by agricultural technology — saw smartphone ownership grow by 17% " +
    "year-over-year between 2020 and 2024 (GSMA, 2024). Modern smartphones integrate multi-megapixel cameras, " +
    "dedicated neural processing units (NPUs), and always-on connectivity, making them viable platforms for " +
    "deploying sophisticated artificial intelligence models at the point of need."
  ));
  elements.push(para(
    "Concurrent advances in deep learning, particularly convolutional neural networks (CNNs) and their " +
    "efficient mobile variants, have demonstrated that automated image-based plant disease recognition can " +
    "achieve accuracy levels approaching or exceeding those of trained plant pathologists. The public release " +
    "of the PlantVillage dataset — comprising over 54,000 labeled images spanning 38 disease categories across " +
    "14 crop species — provided the research community with a standardized benchmark that has catalyzed rapid " +
    "progress in the field. These converging trends in smartphone adoption, neural architecture efficiency, " +
    "and benchmark dataset availability create a compelling foundation for the development of practical, " +
    "deployable plant disease diagnostic tools."
  ));

  // 1.2
  elements.push(h2("1.2 Problem Statement"));
  elements.push(para(
    "Despite the scientific progress in plant disease recognition using deep learning, existing approaches " +
    "exhibit several critical limitations that prevent widespread adoption by the farmers who stand to benefit " +
    "most. The following six limitations characterize the current state of the art:"
  ));
  elements.push(numbered("Connectivity Dependency: The majority of deployed plant disease recognition systems operate as server-side inference services, requiring reliable internet connectivity to transmit images to remote servers and receive diagnostic results. In rural agricultural contexts, where diseases are most prevalent, network connectivity is frequently intermittent or entirely absent, rendering such systems unreliable at the point of need."));
  elements.push(numbered("Absence of Explainability: Most production-grade diagnostic applications return only a class label and a confidence score, providing no visual or textual justification for the classification decision. Farmers who cannot understand why a system produced a particular diagnosis have no basis for trusting or acting upon that recommendation, critically undermining adoption in high-stakes agricultural decisions."));
  elements.push(numbered("Lack of Severity Quantification: Existing systems predominantly focus on disease identification without assessing the magnitude or progression of the infection. The absence of quantitative severity estimation prevents farmers from making informed decisions about the urgency of intervention, optimal treatment dosage, and expected yield impact."));
  elements.push(numbered("Poor Generalisation Across Plant Types: Many models are trained without plant-type conditioning, producing spurious classifications when a user photographs a plant species that was absent or underrepresented in the training corpus. This sensitivity to distribution shift undermines diagnostic reliability in practice."));
  elements.push(numbered("Inadequate User History and Continuity: Standalone diagnostic tools that operate without persistent user accounts cannot accumulate historical diagnostic records. The inability to track disease occurrence over time or across geographic locations prevents longitudinal monitoring and the early detection of emerging disease outbreaks."));
  elements.push(numbered("Computational Inefficiency for Mobile Deployment: Many high-accuracy architectures such as VGG-16 and ResNet-50 involve tens of millions of parameters and require hundreds of megabytes of on-device storage, making them impractical for deployment on consumer Android devices with limited RAM and storage budgets."));

  // 1.3
  elements.push(h2("1.3 Objectives"));
  elements.push(para(
    "The PlantX system was designed and implemented to address the above limitations through the following " +
    "specific, measurable objectives:"
  ));
  elements.push(numbered("Develop an on-device plant disease classification model based on EfficientNetB0 transfer learning, achieving at least 90% test accuracy on the 38-class PlantVillage benchmark while maintaining a model size compatible with consumer Android devices."));
  elements.push(numbered("Implement a two-phase training strategy comprising initial feature extraction with frozen convolutional layers followed by selective fine-tuning of upper layers, to achieve effective domain adaptation with limited computational resources."));
  elements.push(numbered("Integrate HSV-based leaf segmentation as a preprocessing step to suppress background noise and improve classification focus on diagnostically relevant leaf tissue."));
  elements.push(numbered("Deploy the trained model in TensorFlow Lite format on Android devices to enable fully offline, sub-500-millisecond inference without requiring network connectivity."));
  elements.push(numbered("Implement Gradient-weighted Class Activation Mapping (Grad-CAM) to generate visual heatmap overlays that highlight the image regions most influential to each classification decision, providing interpretable explanations for end users."));
  elements.push(numbered("Develop a severity estimation module that quantifies the proportion of visually affected leaf area using colour analysis, providing actionable disease progression metrics alongside the diagnostic classification."));
  elements.push(numbered("Implement plant-type-aware classification filtering, whereby the 38-class output is constrained to the disease categories applicable to the plant type selected by the user, reducing spurious cross-species misclassifications."));
  elements.push(numbered("Integrate Firebase Authentication for secure user account management, Cloud Firestore for persistent storage of diagnostic history and user profiles, and Cloudinary for efficient image hosting and delivery."));
  elements.push(numbered("Implement MD5-based duplicate image detection to prevent redundant data submission and preserve the integrity of the diagnostic history."));
  elements.push(numbered("Develop a Flutter-based Android client application following clean architecture principles with BLoC state management, ensuring maintainability, testability, and extensibility of the codebase."));

  // 1.4
  elements.push(h2("1.4 Scope and Boundaries"));
  elements.push(para(
    "The scope of the PlantX project is defined as follows to establish clear boundaries between implemented " +
    "functionality and areas deferred to future work:"
  ));
  elements.push(bullet("Platform: The application targets Android devices running Android 8.0 (API level 26) and above. iOS support is not included in the current implementation."));
  elements.push(bullet("Disease Coverage: The diagnostic model covers 38 plant disease and healthy-plant categories derived from the PlantVillage dataset, spanning 14 crop species including tomato, potato, corn, apple, grape, and others."));
  elements.push(bullet("Inference Modality: Diagnosis is performed on single static images captured via the device camera or selected from the device gallery. Real-time video-based diagnosis is outside the current scope."));
  elements.push(bullet("Connectivity Model: Core diagnostic functionality operates fully offline. Cloud features — including history synchronisation, user authentication, and image upload to Cloudinary — require network connectivity but are non-blocking; offline diagnostic results remain accessible locally."));
  elements.push(bullet("User Notifications: The system does not implement push notifications or alert mechanisms for disease outbreak monitoring in the current version."));
  elements.push(bullet("Web Interface: No web dashboard or administrative portal is provided; the system is accessible exclusively through the Android mobile application."));

  // 1.5
  elements.push(h2("1.5 Research Questions"));
  elements.push(para(
    "The design and implementation of PlantX is guided by the following research questions:"
  ));
  elements.push(numbered("Can EfficientNetB0 transfer learning, applied to the PlantVillage dataset with a two-phase training protocol, achieve classification accuracy exceeding 95% on 38 plant disease categories while satisfying the model size constraints of consumer Android hardware?"));
  elements.push(numbered("Does HSV-based leaf segmentation as a preprocessing step measurably improve classification accuracy compared to end-to-end training on unsegmented images?"));
  elements.push(numbered("Is on-device TFLite inference capable of delivering diagnostic results within a 500-millisecond latency budget on mid-range Android devices, and how does inference speed scale with image resolution?"));
  elements.push(numbered("Does the integration of Grad-CAM explainability positively influence perceived diagnostic trustworthiness among target users with limited technical literacy?"));
  elements.push(numbered("What is the incremental diagnostic accuracy benefit of plant-type-aware output filtering compared to unconstrained 38-class classification?"));

  // 1.6
  elements.push(h2("1.6 Contributions"));
  elements.push(para(
    "The principal contributions of the PlantX project to the field of mobile agricultural AI are as follows:"
  ));
  elements.push(numbered("A fully offline-capable, on-device plant disease diagnosis pipeline for Android, integrating EfficientNetB0 classification, HSV segmentation, TFLite deployment, and Grad-CAM explainability in a unified mobile application."));
  elements.push(numbered("A two-phase EfficientNetB0 training protocol achieving 95.6% test accuracy, F1 = 0.955, and AUC = 0.999 on the 38-class PlantVillage benchmark, demonstrating that lightweight architectures can match the accuracy of significantly larger models."));
  elements.push(numbered("A colour-analysis-based severity estimation algorithm that quantifies diseased leaf area proportion, providing a practical disease progression metric without requiring pixel-level ground-truth segmentation masks."));
  elements.push(numbered("An end-to-end Flutter clean architecture implementation with BLoC state management demonstrating a reproducible pattern for deploying TFLite models within a feature-first mobile application structure."));
  elements.push(numbered("An integrated cloud backend combining Firebase Authentication, Cloud Firestore, and Cloudinary that enables secure multi-user diagnostic history persistence while preserving offline core functionality."));

  // 1.7
  elements.push(h2("1.7 Project Timeline"));
  elements.push(para(
    "The development of PlantX was structured as a series of sequential phases spanning the 2025–2026 " +
    "academic year. Figure 1.1 presents the Gantt chart summarising the project schedule, including " +
    "requirements analysis, dataset preparation, model training, mobile development, integration, and evaluation."
  ));
  elements.push(...figImage(
    "C:\\Users\\menna\\Downloads\\gantt_chart_a63463cbaa9447d582f21afaf04b874b (1).png",
    614, 300
  ));
  elements.push(caption("Figure 1.1: PlantX project Gantt chart for the 2025–2026 academic year."));
  elements.push(para(
    "The Gantt chart illustrates that the project followed a broadly sequential waterfall-agile hybrid methodology, " +
    "with requirements analysis and literature review conducted during the first phase, followed by parallel " +
    "tracks of dataset preparation and mobile architecture design. Model training and on-device optimisation " +
    "occupied the central phase of the project, with integration, testing, and documentation activities " +
    "concentrated in the final phase. Milestone dependencies between the training pipeline and mobile integration " +
    "tracks are reflected in the staggered start dates of downstream tasks."
  ));

  // 1.8
  elements.push(h2("1.8 Report Organisation"));
  elements.push(para(
    "The remainder of this report is organised as follows:"
  ));
  elements.push(bullet("Chapter 2 — Literature Review: Surveys the evolution of computer vision approaches to plant disease detection, from classical image processing methods through deep learning breakthroughs, with particular focus on EfficientNet architecture and mobile AI deployment."));
  elements.push(bullet("Chapter 3 — System Analysis: Presents stakeholder analysis, functional and non-functional requirements, use case analysis, system architecture overview, technology stack selection, and design rationale."));
  elements.push(bullet("Chapter 4 — System Design: Details the architectural design decisions, data flow diagrams, sequence diagrams, and activity diagrams governing the PlantX system."));
  elements.push(bullet("Chapter 5 — Implementation: Describes the implementation of the machine learning pipeline, mobile application, and cloud integration in technical detail."));
  elements.push(bullet("Chapter 6 — Testing and Evaluation: Reports model performance metrics, system performance benchmarks, and user acceptance testing findings."));
  elements.push(bullet("Chapter 7 — Conclusion and Future Work: Summarises findings, acknowledges limitations, and proposes directions for future research and development."));
  elements.push(pb());

  // ─────────────────────────────────────────────
  // CHAPTER 2 — LITERATURE REVIEW
  // ─────────────────────────────────────────────
  elements.push(h1("Chapter 2: Literature Review"));

  // 2.1
  elements.push(h2("2.1 Overview"));
  elements.push(para(
    "The automated detection of plant diseases from digital images has been an active area of research for " +
    "more than three decades. The field has undergone a series of paradigm shifts driven by advances in " +
    "computing hardware, the availability of large annotated datasets, and the development of increasingly " +
    "powerful machine learning algorithms. This chapter traces the historical arc of the field from classical " +
    "image processing approaches through the deep learning revolution, with particular attention to the " +
    "architectural innovations most relevant to the PlantX system. A structured review of prior work in " +
    "mobile plant disease detection is followed by an analysis of the research gap that motivates the " +
    "current project."
  ));

  // 2.2
  elements.push(h2("2.2 Early Computer Vision Approaches"));
  elements.push(para(
    "Early automated plant disease recognition systems relied exclusively on hand-crafted image features " +
    "and classical machine learning classifiers. Seminal work by Camargo and Smith (2009) demonstrated that " +
    "colour-based features extracted from HSV and CIE L*a*b* colour spaces could discriminate between healthy " +
    "and diseased soybean leaves with reasonable accuracy. Their pipeline involved background removal using " +
    "thresholding, colour histogram computation, and classification using linear discriminant analysis."
  ));
  elements.push(para(
    "Subsequent work explored texture descriptors such as Local Binary Patterns (LBP), Histogram of Oriented " +
    "Gradients (HOG), and Gabor filter banks as complementary feature representations. Pydipati et al. (2006) " +
    "applied colour texture analysis using statistical features derived from colour co-occurrence matrices and " +
    "achieved 91.4% accuracy on a small dataset of citrus disease images. Barbedo (2013) provided a comprehensive " +
    "review of digital image processing methods for plant disease detection, identifying segmentation quality " +
    "as the primary bottleneck in classical pipelines."
  ));
  elements.push(para(
    "The fundamental limitation of classical approaches is their reliance on manually engineered features. " +
    "Feature engineering requires expert domain knowledge, is labour-intensive, and produces representations " +
    "that fail to generalise across diverse lighting conditions, imaging angles, disease stages, and plant " +
    "species. The difficulty of capturing the full intra-class variability of plant disease symptoms through " +
    "hand-crafted features ultimately constrained the scalability of classical systems to small, tightly " +
    "controlled experimental datasets."
  ));

  // 2.3
  elements.push(h2("2.3 Deep Learning Breakthroughs"));
  elements.push(para(
    "The publication of AlexNet by Krizhevsky et al. (2012) marked a watershed moment in computer vision. " +
    "AlexNet, an eight-layer CNN trained on the ImageNet Large Scale Visual Recognition Challenge (ILSVRC) " +
    "dataset using GPU acceleration, achieved a top-5 error rate of 15.3%, surpassing the runner-up by a " +
    "margin of 10.8 percentage points. This result demonstrated conclusively that deep CNNs could learn " +
    "hierarchical feature representations of substantially greater discriminative power than any hand-crafted " +
    "alternative. The architectural principles introduced by AlexNet — ReLU activations, dropout regularisation, " +
    "and data augmentation — became foundational to all subsequent CNN research."
  ));
  elements.push(para(
    "VGGNet (Simonyan and Zisserman, 2014) extended AlexNet by demonstrating that network depth was a " +
    "critical factor in classification performance. By using exclusively 3×3 convolutional kernels stacked " +
    "to depths of 16 and 19 layers, VGG achieved top-5 error rates of 7.3%, though at the cost of " +
    "approximately 138 million parameters in the VGG-16 variant — a parameter budget incompatible with " +
    "mobile deployment."
  ));
  elements.push(para(
    "The introduction of residual connections by He et al. (2016) in ResNet addressed the vanishing gradient " +
    "problem that had limited the trainability of very deep networks. Skip connections allow gradients to " +
    "flow directly across layer boundaries during backpropagation, enabling the training of networks with " +
    "hundreds of layers. ResNet-50 achieved a top-5 error rate of 5.25% on ImageNet with 25 million " +
    "parameters, establishing a substantially more favourable accuracy-to-parameter ratio than VGGNet. " +
    "Residual connectivity has since been adopted as a standard architectural component in virtually all " +
    "modern CNN designs."
  ));
  elements.push(para(
    "Concurrent developments in mobile-optimised architectures — including MobileNet (Howard et al., 2017), " +
    "which introduced depth-wise separable convolutions, and MobileNetV2 (Sandler et al., 2018), which added " +
    "inverted residual blocks — demonstrated that high-quality image representations could be learned with " +
    "parameter counts an order of magnitude smaller than ResNet variants. These architectures established " +
    "the architectural vocabulary from which EfficientNet subsequently synthesised its compound scaling approach."
  ));

  // 2.4
  elements.push(h2("2.4 Transfer Learning for Plant Pathology"));
  elements.push(para(
    "Transfer learning — the practice of initialising a model with weights pre-trained on a large source " +
    "dataset (typically ImageNet) and then fine-tuning on a smaller target dataset — proved transformative " +
    "for plant disease recognition. Mohanty et al. (2016) conducted the landmark study that established " +
    "deep learning as the dominant paradigm for the task. Using AlexNet and GoogLeNet fine-tuned on the " +
    "PlantVillage dataset of 54,306 images across 38 classes, they achieved 99.35% test accuracy under " +
    "controlled laboratory conditions. However, subsequent work revealed that this accuracy dropped " +
    "dramatically — to as low as 31% — when models trained on clean PlantVillage images were evaluated " +
    "on field photographs with natural backgrounds and variable lighting (Barbedo, 2018)."
  ));
  elements.push(para(
    "This generalisation gap motivated a body of research focused on improving model robustness through " +
    "data augmentation, domain adaptation, and segmentation-based background suppression. Ferentinos (2018) " +
    "demonstrated that aggressive augmentation strategies — including geometric transformations, colour jitter, " +
    "and synthetic noise injection — substantially improved out-of-distribution performance. The application " +
    "of HSV-based and mask-based leaf segmentation to isolate the leaf from background clutter further " +
    "improved field generalisation by reducing spurious correlations between background features and disease labels."
  ));
  elements.push(para(
    "More recent work has exploited increasingly powerful backbone architectures. Ramcharan et al. (2019) " +
    "applied fine-tuned InceptionV3 to cassava disease detection in field conditions, achieving 93% accuracy. " +
    "Karthik et al. (2020) applied DenseNet-121 to rice leaf disease classification, reporting 97.8% accuracy " +
    "on a multi-class dataset. Chen et al. (2021) demonstrated that Vision Transformers (ViT) could match " +
    "or exceed CNN performance on plant disease datasets when sufficient training data was available, though " +
    "at substantially greater computational cost."
  ));

  // 2.5
  elements.push(h2("2.5 Efficient Neural Networks for Mobile Deployment"));
  elements.push(para(
    "The deployment of deep learning models on resource-constrained mobile devices requires careful " +
    "architectural choices and post-training optimisation techniques. MobileNet (Howard et al., 2017) " +
    "replaced standard convolutions with depth-wise separable convolutions — factorising a single n×n " +
    "convolution into a depth-wise spatial convolution followed by a pointwise 1×1 convolution — reducing " +
    "computational cost by approximately 8-9× with only a modest accuracy penalty."
  ));
  elements.push(para(
    "MobileNetV2 (Sandler et al., 2018) introduced inverted residual blocks with linear bottlenecks, " +
    "applying the expansion operation before the depth-wise convolution rather than after, improving gradient " +
    "flow and representation capacity within a constrained parameter budget. ShuffleNetV2 (Ma et al., 2018) " +
    "introduced channel shuffle operations to enable cross-group information flow in group convolutions, " +
    "achieving competitive accuracy with fewer FLOPs."
  ));
  elements.push(para(
    "Post-training quantisation techniques further reduce model size and accelerate inference on mobile " +
    "hardware. Dynamic range quantisation converts 32-bit floating-point weights to 8-bit integers at " +
    "inference time, reducing model size by 4× with minimal accuracy loss. Full integer quantisation " +
    "quantises both weights and activations to INT8, enabling hardware-accelerated inference on devices " +
    "with dedicated INT8 arithmetic units. Float16 quantisation offers a middle ground, reducing model " +
    "size by 2× while preserving higher numerical precision than INT8. The TensorFlow Lite (TFLite) " +
    "conversion pipeline supports all three quantisation modes and generates optimised flat buffer models " +
    "compatible with Android's Neural Networks API (NNAPI) hardware acceleration."
  ));

  // 2.6
  elements.push(h2("2.6 EfficientNet Architecture"));
  elements.push(para(
    "EfficientNet (Tan and Le, 2019) represents a principled approach to neural architecture scaling " +
    "that addresses a fundamental question: given a fixed computational budget, what is the optimal " +
    "combination of network depth, width, and input resolution? Prior work had scaled these three " +
    "dimensions independently and in an ad-hoc fashion, without a theoretical foundation for their " +
    "interaction. EfficientNet introduces compound scaling, a method that scales all three dimensions " +
    "simultaneously using a set of fixed scaling coefficients derived from a neural architecture search " +
    "on a small baseline network."
  ));
  elements.push(para(
    "The compound scaling rule is defined by the following equations. Given a user-specified compound " +
    "coefficient φ (phi), the depth d, width w, and resolution r of the network are scaled as:"
  ));
  elements.push(equation("d = α^φ,   w = β^φ,   r = γ^φ"));
  elements.push(para(
    "subject to the constraint α · β² · γ² ≈ 2, where α, β, and γ are constants determined by a small " +
    "grid search on the baseline EfficientNet-B0 architecture. The constraint ensures that total FLOPs " +
    "scale approximately as 2^φ, providing a predictable computational budget. In the original paper, " +
    "the search yields α = 1.2, β = 1.1, and γ = 1.15 for the B0 baseline."
  ));
  elements.push(para(
    "The EfficientNet-B0 baseline is itself discovered through neural architecture search using the " +
    "multi-objective reward function that balances accuracy and FLOPs. Its key building block is the " +
    "Mobile Inverted Bottleneck Convolution (MBConv), which incorporates depth-wise separable convolution, " +
    "an expansion ratio, and a Squeeze-and-Excitation (SE) attention module. The SE module recalibrates " +
    "channel-wise feature responses by learning a global descriptor of each channel's activations and " +
    "applying a learned sigmoid gating function, improving representational efficiency without a significant " +
    "parameter cost."
  ));
  elements.push(para(
    "EfficientNet-B0 achieves 77.1% top-1 accuracy on ImageNet with only 5.3 million parameters and " +
    "0.39 billion FLOPs — an accuracy-to-FLOP ratio substantially superior to ResNet-50 (75.3% accuracy, " +
    "4.1 billion FLOPs) or VGG-16 (71.5% accuracy, 15.5 billion FLOPs). Scaled to B7 (φ = 7), " +
    "EfficientNet achieves 84.3% top-1 accuracy. The B0 variant's compact size (approximately 20 MB " +
    "in TFLite format) and favourable inference latency profile make it the natural choice for " +
    "on-device plant disease classification."
  ));

  // 2.7
  elements.push(h2("2.7 Plant Disease Detection — State of the Art"));
  elements.push(para(
    "Table 2.1 summarises eight representative prior works in deep-learning-based plant disease detection, " +
    "selected to span a range of architectures, datasets, and deployment contexts relevant to the PlantX " +
    "system design."
  ));
  elements.push(dataTable(
    ["Author/Year", "Dataset", "Method", "Classes", "Accuracy"],
    [
      ["Mohanty et al. (2016)", "PlantVillage (54K)", "GoogLeNet (fine-tuned)", "38", "99.35%"],
      ["Ferentinos (2018)", "PlantVillage + augmented", "VGG, AlexNet ensemble", "58", "99.53%"],
      ["Ramcharan et al. (2019)", "Cassava field images", "InceptionV3 (fine-tuned)", "5", "93.00%"],
      ["Karthik et al. (2020)", "Rice leaf disease", "DenseNet-121", "4", "97.80%"],
      ["Too et al. (2019)", "PlantVillage", "DenseNet-201", "38", "98.99%"],
      ["Wang et al. (2021)", "PlantVillage + field", "ResNet-50 + attention", "38", "96.32%"],
      ["Tm et al. (2018)", "PlantVillage", "MobileNet (TFLite)", "38", "95.81%"],
      ["PlantX [This work] (2025)", "PlantVillage", "EfficientNetB0 (TFLite)", "38", "95.60%"],
    ]
  ));
  elements.push(caption("Table 2.1: Comparison of representative prior works in plant disease detection."));
  elements.push(para(
    "The table reveals several important trends. Server-side models with large parameter budgets — such as " +
    "the VGG/AlexNet ensemble of Ferentinos (2018) and DenseNet-201 by Too et al. (2019) — achieve the " +
    "highest accuracy figures, but are entirely unsuitable for mobile deployment due to their computational " +
    "and memory requirements. The mobile-optimised systems, including the MobileNet TFLite deployment of " +
    "Tm et al. (2018) and the PlantX EfficientNetB0 system, achieve accuracy within 4 percentage points " +
    "of the best server-side systems while enabling fully offline inference. PlantX distinguishes itself " +
    "from Tm et al. (2018) through the addition of Grad-CAM explainability, severity estimation, plant-type " +
    "filtering, and a cloud-backed diagnostic history system — capabilities absent from prior mobile deployments."
  ));

  // 2.8
  elements.push(h2("2.8 Mobile AI Deployment"));
  elements.push(para(
    "The deployment of trained neural networks to mobile devices involves a conversion pipeline that " +
    "transforms a training-time model — typically stored in TensorFlow SavedModel or Keras H5 format — " +
    "into a compact, inference-optimised representation. TensorFlow Lite (TFLite) is the dominant " +
    "framework for this purpose on Android, providing a lightweight runtime interpreter optimised for " +
    "ARM processors, hardware acceleration via Android NNAPI and GPU delegate, and support for multiple " +
    "quantisation modes."
  ));
  elements.push(para(
    "The TFLite conversion pipeline applies operator fusion (merging sequences of elementwise operations " +
    "into a single kernel call), constant folding (pre-computing subgraphs with fixed inputs), and " +
    "dead code elimination (removing unused branches) to reduce model size and inference latency. The " +
    "resulting model is stored as a FlatBuffer — a schema-free binary serialisation format that can be " +
    "memory-mapped directly without parsing overhead, enabling low-latency model loading on mobile devices."
  ));
  elements.push(para(
    "Quantisation-aware training (QAT) inserts fake quantisation nodes during training to simulate the " +
    "rounding effects of integer quantisation, allowing the model to adapt its weight distributions to " +
    "the reduced precision regime before conversion. Post-training quantisation (PTQ) applies quantisation " +
    "after training without requiring retraining: dynamic range quantisation requires no calibration data " +
    "and operates on weights only, while full integer quantisation requires a small representative dataset " +
    "to calibrate activation quantisation parameters."
  ));

  // 2.9
  elements.push(h2("2.9 Summary and Research Gap"));
  elements.push(para(
    "The literature review reveals substantial prior work in deep-learning-based plant disease recognition, " +
    "with accuracy levels on the PlantVillage benchmark consistently exceeding 95% for server-side systems. " +
    "However, a clear research gap persists along several dimensions. First, the transition to mobile " +
    "deployment — specifically fully offline TFLite inference — has been demonstrated by only a small number " +
    "of prior works, typically without the addition of explainability or severity estimation capabilities. " +
    "Second, no prior system reviewed integrates the full pipeline from segmentation-assisted classification " +
    "through Grad-CAM visualisation, severity quantification, plant-type filtering, and cloud-backed " +
    "diagnostic history within a single, production-quality mobile application."
  ));
  elements.push(para(
    "PlantX addresses this gap by integrating an EfficientNetB0-based classification pipeline achieving " +
    "95.6% test accuracy with on-device TFLite inference, HSV segmentation, Grad-CAM explainability, " +
    "colour-analysis-based severity estimation, and a Firebase/Cloudinary cloud backend — all within a " +
    "Flutter clean architecture Android application. This combination of capabilities represents a " +
    "meaningful advance over the current state of the art in deployable mobile plant disease diagnosis systems."
  ));
  elements.push(pb());

  // ─────────────────────────────────────────────
  // CHAPTER 3 — SYSTEM ANALYSIS
  // ─────────────────────────────────────────────
  elements.push(h1("Chapter 3: System Analysis"));

  // 3.1
  elements.push(h2("3.1 Stakeholder Analysis"));
  elements.push(para(
    "A thorough identification and analysis of system stakeholders ensures that the PlantX requirements " +
    "specification reflects the needs of all parties with a legitimate interest in the system. Table 3.1 " +
    "categorises the primary and secondary stakeholders, their roles, and their principal concerns."
  ));
  elements.push(dataTable(
    ["Stakeholder", "Role", "Primary Concern", "Priority"],
    [
      ["Smallholder Farmer", "Primary end user — performs disease diagnosis in the field", "Accurate offline diagnosis; simple UI; actionable recommendations", "High"],
      ["Agricultural Extension Worker", "Secondary user — uses PlantX to support advisory services", "Batch diagnosis capability; exportable history; reliability", "High"],
      ["Plant Pathologist / Agronomist", "Domain expert — validates classification accuracy and recommendations", "Model accuracy; Grad-CAM interpretability; class coverage", "Medium"],
      ["Development Team", "Implements and maintains the system", "Code maintainability; testability; CI/CD pipeline", "High"],
      ["Project Supervisor (Dr. Ahmed Seif Fadel)", "Academic oversight — evaluates technical and academic quality", "Research rigour; architectural soundness; evaluation methodology", "High"],
      ["Ahram Canadian University", "Institutional stakeholder — academic validation", "Compliance with academic standards; originality", "Medium"],
      ["Firebase / Google (infrastructure)", "Cloud service provider", "API compliance; usage within free-tier limits", "Low"],
      ["Cloudinary", "Image CDN provider", "API compliance; storage usage", "Low"],
    ]
  ));
  elements.push(caption("Table 3.1: PlantX stakeholder analysis."));
  elements.push(para(
    "The analysis identifies smallholder farmers as the primary end users whose requirements must take " +
    "precedence in all design trade-off decisions, particularly those relating to offline functionality, " +
    "interface simplicity, and response latency. Agricultural extension workers represent a secondary but " +
    "important user group whose needs — particularly for diagnostic history and session continuity — shaped " +
    "the cloud backend integration requirements. The development team and academic stakeholders jointly " +
    "influence architectural and documentation quality standards."
  ));

  // 3.2
  elements.push(h2("3.2 Functional Requirements"));
  elements.push(para(
    "The functional requirements of PlantX are derived from stakeholder analysis and are organised by " +
    "system subsystem. Only requirements corresponding to implemented features are specified in this section."
  ));

  elements.push(h3("3.2.1 Authentication (FR-AUTH)"));
  elements.push(bullet("FR-AUTH-01: The system shall allow users to register a new account using a valid email address and password."));
  elements.push(bullet("FR-AUTH-02: The system shall authenticate registered users via email/password credentials using Firebase Authentication."));
  elements.push(bullet("FR-AUTH-03: The system shall maintain authenticated session state across application restarts using persistent Firebase auth tokens."));
  elements.push(bullet("FR-AUTH-04: The system shall allow authenticated users to log out, invalidating the local session token."));
  elements.push(bullet("FR-AUTH-05: The system shall display appropriate error messages for invalid credentials, network failures, and duplicate registration attempts."));

  elements.push(h3("3.2.2 Plant Disease Diagnosis (FR-DIAG)"));
  elements.push(bullet("FR-DIAG-01: The system shall accept plant leaf images via the device camera or gallery as input to the diagnosis pipeline."));
  elements.push(bullet("FR-DIAG-02: The system shall apply HSV-based leaf segmentation to the input image to suppress non-leaf background regions before classification."));
  elements.push(bullet("FR-DIAG-03: The system shall classify the segmented input image into one of 38 PlantVillage disease categories using an on-device EfficientNetB0 TFLite model."));
  elements.push(bullet("FR-DIAG-04: The system shall filter the 38-class output to display only the disease categories applicable to the plant type selected by the user."));
  elements.push(bullet("FR-DIAG-05: The system shall display the predicted disease class, confidence score, and a plain-language disease description to the user."));
  elements.push(bullet("FR-DIAG-06: The system shall perform inference entirely on-device, requiring no network connectivity for core diagnostic functionality."));
  elements.push(bullet("FR-DIAG-07: The system shall detect MD5 hash duplicates in the user's image submission history and warn the user accordingly."));

  elements.push(h3("3.2.3 Diagnostic History (FR-HIST)"));
  elements.push(bullet("FR-HIST-01: The system shall persist each completed diagnosis — including image, predicted class, confidence, severity score, and timestamp — to the authenticated user's Cloud Firestore profile."));
  elements.push(bullet("FR-HIST-02: The system shall display a chronological list of past diagnoses accessible from the application's history screen."));
  elements.push(bullet("FR-HIST-03: The system shall allow users to view the full detail of any past diagnosis, including the Grad-CAM overlay image."));
  elements.push(bullet("FR-HIST-04: The system shall upload the original diagnosis image to Cloudinary and store the resulting CDN URL in Firestore, enabling retrieval across devices."));

  elements.push(h3("3.2.4 Explainability (FR-EXPL)"));
  elements.push(bullet("FR-EXPL-01: The system shall generate a Grad-CAM heatmap overlay for each diagnosis, highlighting the image regions most influential to the predicted class."));
  elements.push(bullet("FR-EXPL-02: The system shall display the Grad-CAM overlay as a semi-transparent colour overlay superimposed on the original leaf image."));
  elements.push(bullet("FR-EXPL-03: The system shall provide a brief textual explanation of the significance of the Grad-CAM visualisation for users unfamiliar with machine learning."));

  elements.push(h3("3.2.5 Severity Estimation (FR-SEV)"));
  elements.push(bullet("FR-SEV-01: The system shall estimate the severity of the detected disease by computing the proportion of the leaf area exhibiting discolouration or lesion patterns via HSV colour analysis."));
  elements.push(bullet("FR-SEV-02: The system shall display the severity estimate as a percentage value accompanied by a categorical label (Mild, Moderate, Severe)."));
  elements.push(bullet("FR-SEV-03: The system shall persist the severity score as part of the diagnostic record in Cloud Firestore."));

  // 3.3
  elements.push(h2("3.3 Non-Functional Requirements"));
  elements.push(para(
    "Table 3.2 specifies the non-functional requirements governing the quality attributes of the PlantX system."
  ));
  elements.push(dataTable(
    ["ID", "Category", "Requirement", "Target"],
    [
      ["NFR-01", "Performance", "On-device inference latency", "< 500 ms on mid-range Android (Snapdragon 665)"],
      ["NFR-02", "Accuracy", "Test classification accuracy on PlantVillage 38-class benchmark", "> 90% (achieved: 95.6%)"],
      ["NFR-03", "Storage", "TFLite model file size on device", "< 30 MB"],
      ["NFR-04", "Memory", "Peak RAM usage during inference", "< 200 MB"],
      ["NFR-05", "Availability", "Core diagnostic functionality (offline)", "100% (no network dependency)"],
      ["NFR-06", "Security", "User credentials transmission", "TLS 1.2+ encryption via Firebase SDK"],
      ["NFR-07", "Usability", "Time for a first-time user to complete a diagnosis", "< 2 minutes without training"],
      ["NFR-08", "Maintainability", "Architecture pattern", "Clean architecture, BLoC, feature-first directory structure"],
      ["NFR-09", "Compatibility", "Minimum Android API level", "API 26 (Android 8.0)"],
      ["NFR-10", "Scalability", "Concurrent Firestore diagnostic records per user", "> 10,000 without performance degradation"],
    ]
  ));
  elements.push(caption("Table 3.2: PlantX non-functional requirements."));
  elements.push(para(
    "The non-functional requirements reflect the primary deployment context of resource-constrained Android " +
    "devices in potentially connectivity-limited environments. The 500 ms inference latency target (NFR-01) " +
    "balances diagnostic responsiveness against the computational budget of mid-range hardware. The 30 MB " +
    "model size limit (NFR-03) ensures that the TFLite model does not constitute a prohibitive download " +
    "or storage burden. The 100% offline availability requirement for core diagnosis (NFR-05) is the most " +
    "architecturally consequential constraint, mandating full on-device inference without server-side fallback."
  ));

  // 3.4
  elements.push(h2("3.4 Use Case Analysis"));
  elements.push(para(
    "Table 3.3 presents the five primary use cases of the PlantX system, structured in standard IEEE " +
    "use case format."
  ));
  elements.push(dataTable(
    ["Use Case", "Actor", "Precondition", "Main Flow Summary", "Postcondition"],
    [
      ["UC-01: Register Account", "Anonymous User", "User has not previously registered", "User enters email and password; system validates and creates Firebase Auth account and Firestore profile document", "Authenticated user session established"],
      ["UC-02: Diagnose Plant", "Authenticated User", "User is logged in; camera/gallery accessible", "User captures or selects leaf image; system segments, classifies via TFLite, estimates severity, generates Grad-CAM; result displayed", "Diagnosis record persisted to Firestore and Cloudinary"],
      ["UC-03: View Diagnostic History", "Authenticated User", "User is logged in; at least one prior diagnosis exists", "User navigates to history screen; system retrieves Firestore records; user selects entry; full detail including Grad-CAM shown", "No state change"],
      ["UC-04: Filter by Plant Type", "Authenticated User", "User is on diagnosis screen", "User selects plant type from dropdown; system constrains output classes to applicable diseases for that plant", "Subsequent diagnosis result filtered by plant type"],
      ["UC-05: Log Out", "Authenticated User", "User is logged in", "User selects log out; system invalidates Firebase session token; navigates to login screen", "User session terminated; app returns to unauthenticated state"],
    ]
  ));
  elements.push(caption("Table 3.3: PlantX primary use case specifications."));
  elements.push(para(
    "The use case table demonstrates that the diagnostic workflow (UC-02) is the most complex use case, " +
    "involving the sequential execution of four distinct processing stages — segmentation, classification, " +
    "severity estimation, and Grad-CAM generation — before the result is presented to the user. The " +
    "remaining use cases are simpler interaction flows centred on account management and history retrieval. " +
    "Figure 3.1 presents the UML use case diagram illustrating actor-system interactions."
  ));
  elements.push(...figImage("C:\\Users\\menna\\Downloads\\usecase_diagram.png", 614, 420));
  elements.push(caption("Figure 3.1: PlantX UML use case diagram."));
  elements.push(para(
    "The use case diagram illustrates two primary actors: the Anonymous User, whose interactions are " +
    "limited to registration and login, and the Authenticated User, who has access to the full diagnostic, " +
    "history, and profile management capabilities of the system. The Diagnose Plant use case is shown " +
    "as the central interaction, with included relationships to the Segment Leaf, Classify Disease, " +
    "Generate Grad-CAM, and Estimate Severity sub-cases reflecting the mandatory stages of the " +
    "diagnostic pipeline."
  ));

  // 3.5
  elements.push(h2("3.5 System Architecture Overview"));
  elements.push(para(
    "PlantX follows a clean architecture pattern organised into three primary layers: the Presentation " +
    "layer, the Domain layer, and the Data layer. The Presentation layer encompasses Flutter UI components " +
    "and BLoC state management cubits. The Domain layer contains entity definitions, repository interfaces, " +
    "and use case classes that encapsulate business logic independently of any framework or infrastructure " +
    "dependency. The Data layer implements the repository interfaces defined by the Domain layer through " +
    "concrete data sources: local (TFLite inference, on-device image processing) and remote (Firebase, " +
    "Cloudinary). Figure 3.2 presents the system architecture diagram."
  ));
  elements.push(...figImage("C:\\Users\\menna\\Downloads\\arch_diagram.png", 614, 400));
  elements.push(caption("Figure 3.2: PlantX system architecture diagram."));
  elements.push(para(
    "The architecture diagram illustrates the strict unidirectional dependency rule of clean architecture: " +
    "the Presentation layer depends on the Domain layer, and the Data layer implements Domain interfaces, " +
    "but neither the Domain nor the Presentation layer may depend on the Data layer's concrete " +
    "implementations. This inversion of control ensures that the business logic and UI remain testable " +
    "in isolation and that infrastructure components (Firebase, Cloudinary, TFLite) can be substituted " +
    "without modifying upper layers. The BLoC pattern mediates between the Presentation and Domain layers, " +
    "translating UI events into use case invocations and emitting state changes that drive widget rebuilds."
  ));

  // 3.6
  elements.push(h2("3.6 Technology Stack"));
  elements.push(para(
    "Table 3.4 enumerates the technology components comprising the PlantX system, together with their " +
    "version, role, and the rationale for their selection."
  ));
  elements.push(dataTable(
    ["Component", "Version", "Role", "Selection Rationale"],
    [
      ["Flutter", "3.x (Dart)", "Cross-platform UI framework (Android target)", "Single codebase, native performance, rich widget ecosystem, BLoC compatibility"],
      ["TensorFlow Lite", "2.x", "On-device model inference runtime", "Android NNAPI integration, sub-500ms latency, FlatBuffer model format, GPU delegate support"],
      ["TensorFlow / Keras", "2.x (Python)", "Model training and TFLite conversion", "Native EfficientNetB0 implementation, TFLite converter integration, GPU training support"],
      ["Firebase Authentication", "Latest SDK", "User account management", "Managed auth infrastructure, email/password provider, persistent session tokens"],
      ["Cloud Firestore", "Latest SDK", "Diagnostic history and user profile persistence", "Real-time sync, offline caching, document-oriented schema suitable for diagnostic records"],
      ["Cloudinary", "REST API v1", "Image CDN — hosting and delivery", "Automatic image optimisation, CDN edge delivery, free tier adequate for project scale"],
      ["Kaggle (T4 × 2 GPU)", "Cloud notebook", "Model training infrastructure", "Free T4 GPU access, pre-installed TensorFlow environment, dataset integration"],
      ["PlantVillage Dataset", "Public (Kaggle)", "Training and evaluation data", "54,306 images, 38 classes, established benchmark, widely cited in literature"],
    ]
  ));
  elements.push(caption("Table 3.4: PlantX technology stack."));
  elements.push(para(
    "The technology stack reflects a deliberate optimisation for the triple constraints of academic " +
    "resource availability, mobile deployment suitability, and development productivity. Flutter was " +
    "selected over native Android development to maximise UI development velocity, and Firebase was " +
    "selected over a self-hosted backend to eliminate server provisioning and maintenance overhead — " +
    "both choices appropriate for the scope and timeline of a graduation project. The use of Kaggle's " +
    "free T4 GPU infrastructure for model training ensured reproducibility without requiring dedicated " +
    "hardware investment."
  ));

  // 3.7
  elements.push(h2("3.7 Design Decisions and Rationale"));
  elements.push(para(
    "Several key design decisions warrant explicit justification, as they represent deliberate trade-offs " +
    "between competing quality attributes:"
  ));

  elements.push(h3("3.7.1 EfficientNetB0 over ResNet-50 or VGG-16"));
  elements.push(para(
    "The selection of EfficientNetB0 as the classification backbone was motivated by its superior " +
    "accuracy-to-parameter ratio. ResNet-50 achieves 75.3% ImageNet top-1 accuracy with 25 million " +
    "parameters and a TFLite model size of approximately 98 MB, which exceeds the 30 MB size target. " +
    "VGG-16 at 138 million parameters is entirely impractical for on-device deployment. EfficientNetB0, " +
    "with 5.3 million parameters and an approximate TFLite model size of 20 MB, fits comfortably within " +
    "the device resource budget while achieving 95.6% test accuracy on the target task — a result " +
    "consistent with the reported accuracy of significantly larger models on the same benchmark."
  ));

  elements.push(h3("3.7.2 HSV Segmentation over U2-Net/rembg"));
  elements.push(para(
    "Background suppression was implemented using HSV-based colour thresholding rather than a neural " +
    "segmentation model such as U2-Net or the rembg library. This decision was driven by two considerations. " +
    "First, a neural segmentation model would add a second TFLite model to the on-device pipeline, " +
    "increasing total storage requirements and inference latency — in conflict with NFR-03 and NFR-01. " +
    "Second, HSV thresholding is computationally negligible (< 5 ms on mid-range hardware) and " +
    "sufficiently accurate for the PlantVillage-like images encountered in typical usage. Neural background " +
    "removal is identified as a priority enhancement for a future version targeting uncontrolled field " +
    "photography."
  ));

  elements.push(h3("3.7.3 Firebase over Self-Hosted Backend"));
  elements.push(para(
    "The use of Firebase Authentication and Cloud Firestore as managed cloud services was preferred over " +
    "a self-hosted REST API backed by a relational database. The primary motivation is operational " +
    "simplicity: Firebase eliminates the need to provision, secure, and maintain server infrastructure, " +
    "and its client SDKs provide built-in offline caching, real-time synchronisation, and authentication " +
    "token management. The document-oriented Firestore data model maps naturally to the diagnostic record " +
    "entity structure, avoiding the object-relational impedance mismatch of SQL schemas."
  ));

  elements.push(h3("3.7.4 BLoC Pattern over Provider or Riverpod"));
  elements.push(para(
    "Flutter's BLoC (Business Logic Component) pattern was selected for state management in preference to " +
    "alternative approaches such as Provider or Riverpod. BLoC enforces a strict unidirectional data flow " +
    "and a clear separation between UI and business logic through event-driven state machines, making it " +
    "the most architecturally aligned option with the clean architecture layer structure. BLoC's explicit " +
    "state transition semantics also facilitate unit testing of business logic without requiring widget " +
    "test infrastructure."
  ));

  elements.push(h3("3.7.5 On-Device Inference over Server-Side API"));
  elements.push(para(
    "The decision to perform model inference entirely on-device using TFLite, rather than transmitting " +
    "images to a server-side inference API, was fundamental to satisfying the offline availability " +
    "requirement (NFR-05). Server-side inference would introduce a network round-trip latency of several " +
    "seconds on typical mobile connections, and would render the diagnostic functionality entirely " +
    "unavailable in offline conditions — directly contradicting the primary use case of field-deployed " +
    "agricultural diagnosis. On-device inference trades server-side computational resources for device " +
    "storage and RAM, a trade-off that EfficientNetB0's compact parameter count makes entirely viable."
  ));

  elements.push(pb());

  return elements;
};
