'use strict';
const { Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak, LevelFormat, ImageRun
} = require('docx');
const fs = require('fs');
const path = require('path');

const OUT = 'C:/Users/menna/Desktop/PlantX_Documentation_v2.docx';
const IMGS = 'C:/Users/menna/Downloads';

const GREEN = '2E7D32';
const LIGHTGREEN = 'E8F5E9';
const WHITE = 'FFFFFF';
const TOTAL_DXA = 9360;

// ---------- helpers ----------
function para(text, opts = {}) {
  return new Paragraph({
    alignment: opts.align || AlignmentType.JUSTIFIED,
    spacing: { after: opts.after != null ? opts.after : 160, line: 276 },
    children: [new TextRun({ text: text, bold: !!opts.bold, italics: !!opts.italics, size: opts.size || 22 })]
  });
}

function h1(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_1,
    spacing: { before: 240, after: 160 },
    children: [new TextRun({ text: text, bold: true, size: 32, color: GREEN })]
  });
}
function h2(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_2,
    spacing: { before: 200, after: 120 },
    children: [new TextRun({ text: text, bold: true, size: 26, color: GREEN })]
  });
}
function h3(text) {
  return new Paragraph({
    heading: HeadingLevel.HEADING_3,
    spacing: { before: 160, after: 100 },
    children: [new TextRun({ text: text, bold: true, size: 23, color: '1B5E20' })]
  });
}
function bullet(text) {
  return new Paragraph({
    bullet: { level: 0 },
    spacing: { after: 80, line: 276 },
    children: [new TextRun({ text: text, size: 22 })]
  });
}
function numbered(text) {
  return new Paragraph({
    numbering: { reference: 'num-list', level: 0 },
    spacing: { after: 80, line: 276 },
    children: [new TextRun({ text: text, size: 22 })]
  });
}
function equation(text) {
  return new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { before: 120, after: 120 },
    children: [new TextRun({ text: text, italics: true, size: 22, font: 'Cambria Math' })]
  });
}
function caption(text) {
  return new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { after: 200 },
    children: [new TextRun({ text: text, italics: true, size: 18, color: '555555' })]
  });
}
function pb() { return new Paragraph({ children: [new PageBreak()] }); }
function sp() { return new Paragraph({ children: [new TextRun({ text: '' })], spacing: { after: 80 } }); }

function figImg(label, title, filename, w, h) {
  const out = [];
  const full = path.join(IMGS, filename);
  if (fs.existsSync(full)) {
    let ext = path.extname(filename).toLowerCase().replace('.', '');
    if (ext === 'jpg') ext = 'jpeg';
    out.push(new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: { before: 120, after: 60 },
      children: [new ImageRun({
        data: fs.readFileSync(full),
        transformation: { width: w, height: h },
        type: ext
      })]
    }));
  } else {
    out.push(new Table({
      width: { size: w * 9, type: WidthType.DXA },
      borders: {
        top: { style: BorderStyle.DASHED, size: 6, color: '999999' },
        bottom: { style: BorderStyle.DASHED, size: 6, color: '999999' },
        left: { style: BorderStyle.DASHED, size: 6, color: '999999' },
        right: { style: BorderStyle.DASHED, size: 6, color: '999999' },
        insideHorizontal: { style: BorderStyle.DASHED, size: 6, color: '999999' },
        insideVertical: { style: BorderStyle.DASHED, size: 6, color: '999999' }
      },
      rows: [new TableRow({
        children: [new TableCell({
          verticalAlign: VerticalAlign.CENTER,
          margins: { top: 600, bottom: 600, left: 200, right: 200 },
          children: [new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [new TextRun({ text: '[ Figure placeholder: ' + filename + ' ]', italics: true, color: '999999', size: 20 })]
          })]
        })]
      })]
    }));
  }
  out.push(caption('Figure ' + label + ': ' + title));
  return out;
}

function dataTable(headers, rows, colWidths) {
  let widths = colWidths;
  if (!widths) {
    const each = Math.floor(TOTAL_DXA / headers.length);
    widths = headers.map(() => each);
  }
  const cellBorders = {
    top: { style: BorderStyle.SINGLE, size: 4, color: 'CCCCCC' },
    bottom: { style: BorderStyle.SINGLE, size: 4, color: 'CCCCCC' },
    left: { style: BorderStyle.SINGLE, size: 4, color: 'CCCCCC' },
    right: { style: BorderStyle.SINGLE, size: 4, color: 'CCCCCC' }
  };
  const headerRow = new TableRow({
    tableHeader: true,
    children: headers.map((hd, i) => new TableCell({
      width: { size: widths[i], type: WidthType.DXA },
      shading: { type: ShadingType.CLEAR, fill: GREEN, color: 'auto' },
      verticalAlign: VerticalAlign.CENTER,
      borders: cellBorders,
      margins: { top: 60, bottom: 60, left: 80, right: 80 },
      children: [new Paragraph({
        alignment: AlignmentType.CENTER,
        children: [new TextRun({ text: String(hd), bold: true, color: WHITE, size: 20 })]
      })]
    }))
  });
  const bodyRows = rows.map((r, ri) => new TableRow({
    children: r.map((c, ci) => new TableCell({
      width: { size: widths[ci], type: WidthType.DXA },
      shading: { type: ShadingType.CLEAR, fill: ri % 2 === 0 ? WHITE : LIGHTGREEN, color: 'auto' },
      verticalAlign: VerticalAlign.CENTER,
      borders: cellBorders,
      margins: { top: 50, bottom: 50, left: 80, right: 80 },
      children: [new Paragraph({
        alignment: ci === 0 ? AlignmentType.LEFT : AlignmentType.CENTER,
        children: [new TextRun({ text: String(c), size: 19 })]
      })]
    }))
  }));
  return new Table({
    width: { size: TOTAL_DXA, type: WidthType.DXA },
    rows: [headerRow, ...bodyRows]
  });
}

// ============================================================
const doc_content = [];

// ---------- COVER PAGE ----------
function coverPage() {
  const c = [];
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 600, after: 100 },
    children: [new TextRun({ text: 'Ahram Canadian University', bold: true, size: 36, color: GREEN })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 60 },
    children: [new TextRun({ text: 'Faculty of Computer Science and Information Technology', size: 26 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 600 },
    children: [new TextRun({ text: 'Department of Computer Science', size: 24 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 400, after: 200 },
    children: [new TextRun({ text: 'PlantX: Intelligent Mobile Application for Real-Time Plant Disease Detection Using Deep Learning', bold: true, size: 40, color: '1B5E20' })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 400, after: 100 },
    children: [new TextRun({ text: 'A Graduation Project Report', italics: true, size: 24 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 400, after: 80 },
    children: [new TextRun({ text: 'Submitted by:', bold: true, size: 24 })] }));
  ['Ann Hany', 'Mariam Maher', 'Mennah Ayman', 'Mazen Mohamed', 'Felopateer Philip', 'Abdallah Ahmed'].forEach(n => {
    c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 40 },
      children: [new TextRun({ text: n, size: 22 })] }));
  });
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 300, after: 80 },
    children: [new TextRun({ text: 'Under the supervision of:', bold: true, size: 24 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 400 },
    children: [new TextRun({ text: 'Dr. Ahmed Seif Fadel', size: 24, color: GREEN })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 400 },
    children: [new TextRun({ text: 'Academic Year 2025-2026', bold: true, size: 24 })] }));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 1 ----------
function chapter1() {
  const c = [];
  c.push(h1('Chapter 1: Introduction'));

  c.push(h2('1.1 Background'));
  c.push(para('Agriculture remains the backbone of global food security, employing over one quarter of the world workforce and underpinning the livelihoods of billions of people. According to the Food and Agriculture Organization (FAO) of the United Nations, plant pests and diseases are responsible for the loss of an estimated 20 to 40 percent of global crop production annually, translating into economic damages exceeding USD 220 billion each year. In developing regions, where small-holder farmers dominate the agricultural landscape, the consequences of undetected or misdiagnosed plant disease are particularly severe, frequently determining whether a household achieves food sufficiency or descends into economic hardship.'));
  c.push(para('Historically, the diagnosis of plant disease has depended on visual inspection by trained agronomists or plant pathologists. Such expertise is scarce, geographically concentrated, and expensive, leaving the majority of rural farmers without timely access to reliable advice. The delay between the onset of symptoms and the application of an appropriate remedy often allows a localized infection to escalate into a field-wide epidemic, magnifying both yield loss and the indiscriminate use of agrochemicals.'));
  c.push(para('The rapid proliferation of smartphones, even in low-income regions, presents an unprecedented opportunity to democratize agricultural expertise. Modern mobile devices integrate high-resolution cameras with increasingly capable neural processing units, enabling sophisticated artificial-intelligence inference to be performed directly on the handset. When coupled with advances in deep convolutional neural networks for image classification, this hardware trend makes it feasible to place an automated, expert-level plant pathologist in the pocket of every farmer.'));
  c.push(para('PlantX is conceived within this context as a mobile-first, deep-learning-driven decision support tool. It leverages a compact yet accurate convolutional neural network to identify plant diseases from a single leaf photograph, providing not only a classification but also an interpretable visual explanation and an estimate of disease severity, all while operating offline on commodity Android hardware.'));

  c.push(h2('1.2 Problem Statement'));
  c.push(para('While numerous research efforts have demonstrated impressive accuracy for plant disease classification under controlled laboratory conditions, the translation of these results into a tool that is genuinely useful to farmers in the field remains incomplete. Existing approaches suffer from a number of recurring limitations that this project seeks to address:'));
  ['Connectivity dependence: many published systems offload inference to cloud servers, rendering them unusable in the rural areas where agricultural advice is most needed and network coverage is least reliable.',
   'Lack of explainability: black-box classifiers output a label and a confidence score without revealing which regions of the leaf informed the decision, undermining user trust and complicating clinical validation.',
   'Absence of severity estimation: a binary healthy-versus-diseased verdict provides insufficient guidance; farmers require an indication of how advanced an infection is in order to prioritize intervention.',
   'Background fragility: models trained on uniform laboratory backgrounds frequently fail when confronted with the cluttered, variable backgrounds of real field photographs.',
   'Narrow crop coverage: a substantial fraction of prior work targets a single crop, limiting practical applicability across the diverse cropping systems of a typical region.',
   'Computational inefficiency: heavyweight architectures such as VGG or large ResNet variants are impractical for on-device deployment due to their memory footprint and inference latency.'].forEach(t => c.push(numbered(t)));

  c.push(h2('1.3 Objectives'));
  c.push(para('The principal objectives of the PlantX project, reflecting only those capabilities that have been implemented and validated, are enumerated below:'));
  ['Develop a deep-learning model capable of classifying 38 distinct plant-leaf conditions spanning three commercially important crop species at a test accuracy exceeding 90 percent.',
   'Adopt the EfficientNetB0 architecture and a two-phase transfer-learning strategy to maximize accuracy while minimizing model size and inference latency.',
   'Convert the trained model to the TensorFlow Lite format using Float16 quantization to enable fully offline, on-device inference on mid-range Android hardware.',
   'Integrate Grad-CAM-based visual explainability so that users can observe the leaf regions that most influenced each prediction.',
   'Implement a color-analysis-based severity estimation module that classifies detected infections as mild, moderate, or severe.',
   'Build a cross-cutting HSV-based leaf segmentation preprocessing stage to suppress background noise prior to classification.',
   'Deliver a polished Flutter Android application supporting authentication, camera and gallery capture, diagnosis history, and cloud image management.',
   'Persist diagnosis records in Firebase Firestore and store associated imagery in Cloudinary with MD5-based deduplication.'].forEach(t => c.push(numbered(t)));

  c.push(h2('1.4 Scope'));
  c.push(para('The scope of this project is deliberately bounded to ensure a deliverable, high-quality outcome within the constraints of an undergraduate graduation timeline. PlantX targets the Android platform exclusively, built with Flutter 3.x. The classification model recognizes 38 classes drawn from three crop species (apple, potato, and tomato) together with their associated healthy and diseased states. Inference is performed offline and on-device. The following are explicitly outside the present scope: video-based or continuous real-time diagnosis, iOS and web client applications, and cloud-side inference. These exclusions are revisited as candidate directions in the future-work discussion.'));

  c.push(h2('1.5 Research Questions'));
  ['RQ1: Can a compact EfficientNetB0 model achieve competitive classification accuracy on the 38-class PlantVillage benchmark while remaining small enough for offline mobile deployment?',
   'RQ2: To what degree does a two-phase transfer-learning regimen (frozen feature extraction followed by selective fine-tuning) improve final accuracy relative to feature extraction alone?',
   'RQ3: Does lightweight HSV-based leaf segmentation provide a measurable improvement in classification robustness, and at what computational cost?',
   'RQ4: Can interpretable explanations (Grad-CAM) and quantitative severity estimates be integrated into an on-device pipeline without prohibitive latency penalties?'].forEach(t => c.push(numbered(t)));

  c.push(h2('1.6 Contributions'));
  ['A fully offline Android plant disease detection application that uniquely combines on-device inference, visual explainability, and severity estimation in a single tool.',
   'An empirical evaluation establishing EfficientNetB0 as the optimal accuracy-latency-size trade-off among five candidate architectures for this task.',
   'A reproducible two-phase training pipeline that raises validation accuracy from 94.1 percent to 95.6 percent through selective fine-tuning.',
   'A practical, low-overhead HSV segmentation preprocessing stage suited to mobile constraints, with an honest assessment of its strengths and failure modes.',
   'An integrated severity-estimation heuristic based on color-space analysis that maps detected lesion coverage to actionable mild, moderate, and severe categories.'].forEach(t => c.push(bullet(t)));

  c.push(h2('1.7 Project Timeline'));
  c.push(...figImg('G', 'Project Gantt Chart', 'gantt_chart_a63463cbaa9447d582f21afaf04b874b (1).png', 614, 300));
  c.push(para('The project was executed across the 2025-2026 academic year in clearly delineated phases, beginning with literature review and requirements analysis, progressing through dataset curation and model experimentation, and culminating in mobile application development and evaluation. The Gantt chart above visualizes the temporal overlap between workstreams, illustrating how model training and Flutter development proceeded in parallel once the dataset pipeline stabilized. Milestone reviews with the supervisor were scheduled at the conclusion of each major phase to ensure alignment with the stated objectives.'));

  c.push(h2('1.8 Report Organization'));
  c.push(para('The remainder of this report is organized as follows. Chapter 2 surveys the relevant literature, tracing the evolution from classical computer-vision techniques to modern transfer-learning approaches. Chapter 3 presents the system analysis and design, including requirements and architecture. Chapter 4 details the dataset and preprocessing pipeline, while Chapter 5 elaborates the machine-learning methodology. Chapter 6 describes the mobile application architecture and implementation. Chapter 7 reports the experimental results and evaluation, Chapter 8 discusses their implications and limitations, and Chapter 9 concludes the report and outlines future work.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 2 ----------
function chapter2() {
  const c = [];
  c.push(h1('Chapter 2: Literature Review'));

  c.push(h2('2.1 Overview'));
  c.push(para('Automated plant disease detection has evolved through three broad eras: handcrafted-feature classical computer vision, the deep-learning revolution catalyzed by large-scale convolutional networks, and the contemporary emphasis on efficient, deployable transfer-learning models. This chapter reviews each era, surveys representative prior works, and identifies the research gap that motivates the present project.'));

  c.push(h2('2.2 Early Computer Vision Approaches'));
  c.push(para('Prior to the deep-learning era, plant disease recognition relied on handcrafted feature extraction followed by conventional classifiers. Texture descriptors such as the Gray-Level Co-occurrence Matrix (GLCM) captured spatial statistics of pixel intensities, while color histograms and shape descriptors complemented the feature vector. These features were typically fed to a Support Vector Machine (SVM) or a k-nearest-neighbor classifier.'));
  c.push(para('Barbedo (2013) provided an influential survey of such methods, reporting accuracies generally in the 70 to 85 percent range. The principal limitations were the laborious manual engineering of features, sensitivity to illumination and background variation, and poor generalization across crop species. These shortcomings ultimately motivated the shift toward representation learning.'));

  c.push(h2('2.3 The Deep Learning Breakthrough'));
  c.push(para('The introduction of AlexNet in 2012 demonstrated that deep convolutional neural networks could dramatically outperform handcrafted-feature pipelines on the ImageNet benchmark, igniting widespread adoption of learned representations. VGG (2015) showed that depth, achieved through stacks of small 3x3 convolutions, further improved accuracy at the cost of substantial parameter counts. ResNet (2016) introduced residual connections that alleviated the vanishing-gradient problem, enabling networks of unprecedented depth to be trained reliably.'));
  c.push(para('These architectural advances, combined with the availability of large annotated datasets and GPU acceleration, established convolutional neural networks as the dominant paradigm for image classification, including the domain of plant pathology.'));

  c.push(h2('2.4 Transfer Learning for Plant Pathology'));
  c.push(para('Transfer learning, wherein a network pre-trained on ImageNet is adapted to a target task, became the standard approach for plant disease classification given the relative scarcity of labeled agricultural imagery. Mohanty et al. (2016) trained GoogLeNet and AlexNet on the PlantVillage dataset, achieving a striking 99.35 percent accuracy on held-out laboratory images. Critically, however, the same model attained only approximately 31 percent accuracy when evaluated on field-collected images, exposing a profound domain gap between curated laboratory data and real-world conditions.'));
  c.push(para('Ferentinos (2018) extended this line of work with VGG-based ensembles, reporting 99.53 percent accuracy on an augmented PlantVillage corpus. Ramcharan et al. (2017) applied InceptionV3 to field photographs of cassava, attaining 93 percent accuracy and demonstrating the feasibility of mobile deployment, albeit with cloud-assisted inference. Collectively, these studies confirm both the power of transfer learning and the persistent challenge of domain shift.'));

  c.push(h2('2.5 EfficientNet Architecture'));
  c.push(para('EfficientNet, introduced by Tan and Le (2019), reframed network scaling as a principled optimization problem. Rather than arbitrarily increasing depth, width, or resolution in isolation, the compound scaling method scales all three dimensions in a balanced manner governed by a single coefficient phi:'));
  c.push(equation('depth d = alpha^phi,   width w = beta^phi,   resolution r = gamma^phi'));
  c.push(equation('subject to   alpha . beta^2 . gamma^2 ~= 2,   with alpha, beta, gamma >= 1'));
  c.push(para('The baseline network, EfficientNetB0, is constructed via neural architecture search and is composed of mobile inverted bottleneck convolution (MBConv) blocks augmented with squeeze-and-excitation (SE) attention modules. SE blocks adaptively recalibrate channel-wise feature responses, while MBConv blocks provide an efficient depthwise-separable convolution structure. With only 5.3 million parameters, EfficientNetB0 achieves 77.1 percent top-1 accuracy on ImageNet, substantially exceeding far larger predecessors and making it an exemplary candidate for mobile deployment.'));

  c.push(h2('2.6 Mobile AI Deployment'));
  c.push(para('Deploying neural networks on resource-constrained mobile devices requires careful attention to model size and inference latency. TensorFlow Lite (TFLite) is the de facto framework for on-device inference within the Android ecosystem, offering an interpreter optimized for ARM processors. A central lever for optimization is quantization, which reduces the numerical precision of weights and activations.'));
  c.push(dataTable(['Quantization Mode', 'Precision', 'Typical Size Reduction', 'Accuracy Impact'], [
    ['Float32 (baseline)', '32-bit float', 'None', 'None'],
    ['Float16', '16-bit float', '~50 percent', 'Negligible'],
    ['Dynamic Range', '8-bit int weights', '~75 percent', 'Small (often <1 percent)']
  ]));
  c.push(caption('Table 2.1: Common TensorFlow Lite quantization strategies.'));
  c.push(para('The choice of quantization mode reflects a trade-off between footprint and fidelity; Float16 is frequently preferred when zero accuracy degradation is required, as in the present project.'));

  c.push(h2('2.7 Comparison of Prior Works'));
  c.push(dataTable(['Author / Year', 'Dataset', 'Method', 'Acc (%)', 'Mobile', 'Offline'], [
    ['Mohanty 2016', 'PlantVillage 54K', 'GoogLeNet', '99.35', 'No', 'No'],
    ['Ferentinos 2018', 'PlantVillage + aug', 'VGG ensemble', '99.53', 'No', 'No'],
    ['Ramcharan 2017', 'Cassava field', 'InceptionV3', '93.0', 'Yes', 'No'],
    ['Arsenovic 2019', '13-class subset', 'ResNet + VGG', '96.3', 'No', 'No'],
    ['Chen 2020', 'Field images', 'MobileNetV2', '91.5', 'Yes', 'No'],
    ['Brahimi 2017', 'Tomato only', 'CNN', '99.18', 'No', 'No'],
    ['Rangarajan 2018', 'Tomato + Pepper', 'SVM + CNN', '97.49', 'No', 'No'],
    ['PlantX (Ours)', 'PlantVillage 38cls', 'EfficientNetB0', '95.6', 'Yes', 'Yes']
  ]));
  c.push(caption('Table 2.2: Comparison of representative prior works with the proposed system.'));
  c.push(para('The comparison reveals that while several prior works report higher raw laboratory accuracy, none simultaneously deliver mobile deployment and fully offline operation. PlantX occupies a distinctive position by prioritizing deployability and practical utility alongside competitive accuracy.'));

  c.push(h2('2.8 Research Gap'));
  c.push(para('Synthesizing the surveyed literature, a clear gap emerges: no existing work combines all of the following properties in a single system - mobile deployment, fully offline inference, visual explainability, quantitative severity estimation, and actionable treatment recommendations. Prior systems address subsets of these requirements but invariably omit one or more. PlantX is designed expressly to close this gap, integrating each of these capabilities into a coherent, field-oriented application.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 3 ----------
function chapter3() {
  const c = [];
  c.push(h1('Chapter 3: System Analysis and Design'));

  c.push(h2('3.1 Stakeholder Analysis'));
  c.push(para('A clear understanding of the stakeholders and their respective concerns informed the prioritization of system requirements. The principal stakeholders are summarized below.'));
  c.push(dataTable(['Stakeholder', 'Role', 'Primary Concern', 'Priority'], [
    ['Farmer', 'Primary end user', 'Fast, accurate, offline diagnosis', 'High'],
    ['Researcher', 'Domain expert / validator', 'Model accuracy and explainability', 'High'],
    ['Supervisor', 'Academic oversight', 'Scientific rigor and deliverables', 'High'],
    ['Developer', 'Implementation team', 'Maintainability and deployability', 'Medium'],
    ['Firebase', 'Backend service provider', 'Reliable auth and data storage', 'Medium']
  ]));
  c.push(caption('Table 3.1: Stakeholder analysis.'));

  c.push(h2('3.2 Functional Requirements'));
  c.push(h3('3.2.1 Authentication'));
  c.push(para('The system shall provide secure user authentication via email and password, including new-user registration, login, and password-reset flows. Credentials are managed by Firebase Authentication, which handles secure password hashing and session token issuance.'));
  c.push(h3('3.2.2 Plant Disease Diagnosis'));
  c.push(para('The system shall allow the user to capture an image via the device camera or select one from the gallery, choose the relevant plant type, and obtain an offline classification among 38 supported classes. Predictions below a 40 percent confidence threshold are flagged as inconclusive, prompting the user to recapture the image.'));
  c.push(h3('3.2.3 Explainability'));
  c.push(para('The system shall display a Grad-CAM heatmap overlaid on the input leaf image, highlighting the regions most influential to the prediction, accompanied by a severity badge indicating the estimated infection stage.'));
  c.push(h3('3.2.4 Diagnosis History'));
  c.push(para('The system shall persist each diagnosis to Firestore and allow the user to browse a chronological history and view the full details of any past diagnosis, including the image, predicted class, confidence, and severity.'));
  c.push(h3('3.2.5 Image Management'));
  c.push(para('The system shall upload diagnosis images to Cloudinary for durable storage and CDN delivery, computing an MD5 fingerprint of each image to deduplicate uploads and conserve storage.'));

  c.push(h2('3.3 Non-Functional Requirements'));
  c.push(dataTable(['ID', 'Category', 'Requirement', 'Target'], [
    ['NFR-01', 'Performance', 'Inference latency', '<500ms on mid-range Android'],
    ['NFR-02', 'Accuracy', 'Test accuracy', '>90 percent'],
    ['NFR-03', 'Size', 'TFLite model size', '<30 MB'],
    ['NFR-04', 'Availability', 'Firebase uptime', '>99.9 percent'],
    ['NFR-05', 'Security', 'Auth encryption', 'Firebase AES-256'],
    ['NFR-06', 'Usability', 'Time to diagnosis', '<15 seconds'],
    ['NFR-07', 'Compatibility', 'Min Android version', 'Android 7.0 (API 24)'],
    ['NFR-08', 'Reliability', 'App crash rate', '<0.1 percent of sessions'],
    ['NFR-09', 'Offline', 'Core inference works offline', 'Yes'],
    ['NFR-10', 'Privacy', 'Images not stored without consent', 'Cloudinary opt-in']
  ]));
  c.push(caption('Table 3.2: Non-functional requirements.'));

  c.push(h2('3.4 Use Case Analysis'));
  c.push(...figImg('4', 'Use Case Diagram', 'usecase_diagram.png', 614, 420));
  c.push(dataTable(['Use Case', 'Actor', 'Pre-condition', 'Main Flow', 'Post-condition'], [
    ['Register', 'New user', 'App installed', 'Enter email/password, submit', 'Account created'],
    ['Login', 'Registered user', 'Account exists', 'Enter credentials, authenticate', 'Session active'],
    ['Diagnose', 'User', 'Logged in', 'Capture image, select plant, infer', 'Result displayed'],
    ['View History', 'User', 'Diagnoses exist', 'Open history, select record', 'Details shown'],
    ['Upload Image', 'User', 'Diagnosis done', 'Confirm upload to Cloudinary', 'Image stored']
  ], [1700, 1500, 1700, 2760, 1700]));
  c.push(caption('Table 3.3: Primary use cases.'));

  c.push(h2('3.5 System Architecture'));
  c.push(...figImg('3', 'Three-Tier System Architecture', 'arch_diagram.png', 614, 400));
  c.push(para('PlantX adopts a classic three-tier architecture. The presentation tier comprises the Flutter Android client, responsible for user interaction and on-device inference. The application tier encapsulates business logic and state management. The data tier integrates Firebase for authentication and structured persistence and Cloudinary for image storage and delivery. This separation of concerns enhances maintainability and permits independent evolution of each tier.'));

  c.push(h2('3.6 Technology Stack'));
  c.push(dataTable(['Component', 'Technology', 'Version', 'Justification'], [
    ['Mobile framework', 'Flutter', '3.x', 'Single codebase, native performance'],
    ['Language', 'Dart', '3.x', 'Tight Flutter integration'],
    ['State management', 'BLoC / Cubit', '8.x', 'Predictable, testable state'],
    ['On-device ML', 'TFLite', '2.14', 'Optimized mobile inference'],
    ['Model', 'EfficientNetB0', '-', 'Best accuracy-size trade-off'],
    ['Auth', 'Firebase Auth', 'latest', 'Secure managed authentication'],
    ['Database', 'Cloud Firestore', 'latest', 'Realtime NoSQL persistence'],
    ['Image storage', 'Cloudinary', 'latest', 'CDN delivery, transformations'],
    ['Navigation', 'go_router', '12.x', 'Declarative routing'],
    ['Training', 'TensorFlow / Keras', '2.14', 'Mature DL ecosystem']
  ]));
  c.push(caption('Table 3.4: Technology stack.'));

  c.push(h2('3.7 Design Decisions'));
  c.push(para('EfficientNetB0 was selected over MobileNetV2, ResNet50, VGG16, and InceptionV3 because it delivered the highest test accuracy among architectures small enough for comfortable mobile deployment, as quantified in Chapter 5. Firebase was chosen for backend services owing to its managed authentication, generous free tier, realtime Firestore database, and seamless Flutter integration, eliminating the need to operate bespoke server infrastructure.'));
  c.push(para('The BLoC pattern was adopted for state management because it enforces a clear, testable separation between UI and business logic and scales gracefully as feature complexity grows. HSV-based segmentation was preferred over learned segmentation such as U2-Net because the latter, at roughly 170 MB, would have more than tripled the application footprint and exceeded the mobile deployment budget; U2-Net is consequently deferred to future work. Finally, offline on-device inference was prioritized as a core design principle to guarantee usefulness in the low-connectivity rural environments that constitute the primary use case.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 4 ----------
function chapter4() {
  const c = [];
  c.push(h1('Chapter 4: Dataset and Preprocessing'));

  c.push(h2('4.1 The PlantVillage Dataset'));
  c.push(para('The PlantVillage dataset is a widely adopted public benchmark comprising 54,306 leaf images organized into 38 classes that span healthy and diseased states across multiple plant species. The imagery was captured under controlled laboratory conditions against uniform backgrounds, yielding high-quality, well-lit photographs that are well suited to supervised training. The dataset was selected for this project because of its scale, class diversity, public availability, and its status as the de facto standard benchmark, facilitating direct comparison with prior work.'));
  c.push(dataTable(['Plant Species', 'Disease Classes', 'Approx. Images'], [
    ['Apple', '4 classes', '3,256+'],
    ['Potato', '3 classes', '2,152+'],
    ['Tomato', '10 classes', '18,162+'],
    ['Others (combined)', '21 classes', '30,736+']
  ]));
  c.push(caption('Table 4.1: Class distribution across plant species.'));
  c.push(...figImg('5', 'Class Distribution', 'dataset_overview.png', 614, 340));
  c.push(para('As the class distribution illustrates, the dataset exhibits considerable class imbalance, with the tomato categories dominating the corpus. This imbalance was mitigated through stratified splitting and data augmentation, and its residual effect was monitored via per-class F1 scores during evaluation.'));

  c.push(h2('4.2 Duplicate Detection'));
  c.push(para('Public datasets frequently contain exact-duplicate images that, if distributed across train and test partitions, inflate apparent performance through data leakage. To eliminate this risk, an MD5 cryptographic hash was computed over the raw bytes of every image, producing a 128-bit fingerprint that uniquely identifies identical files.'));
  c.push(equation('fingerprint = MD5(image_bytes)  ->  128-bit hash'));
  c.push(para('Images sharing an identical fingerprint were treated as duplicates and pruned, retaining only a single representative. This procedure removed 1,243 duplicate images, ensuring the integrity of the subsequent train/validation/test split.'));

  c.push(h2('4.3 HSV-Based Leaf Segmentation'));
  c.push(para('To suppress irrelevant background information, a lightweight segmentation stage was applied. Each image was converted from the BGR color space to HSV, which decouples chromatic information (hue and saturation) from luminance (value) and thereby simplifies the isolation of vegetative material. A binary mask was generated by thresholding on saturation greater than 50 and value greater than 40, capturing the characteristically saturated green of healthy and diseased foliage while rejecting the pale, low-saturation background.'));
  c.push(para('The raw mask was refined using morphological operations - an opening followed by a closing, each with a 7x7 structuring element - to remove speckle noise and fill small holes. The resulting clean mask was applied to the original image, retaining only the leaf region for downstream classification.'));
  c.push(...figImg('7', 'HSV Segmentation Pipeline', 'segmentation_samples.png', 614, 340));
  c.push(para('It is worth noting that a learned segmentation approach based on U2-Net and the rembg library was evaluated during development. While it produced visibly superior masks on complex backgrounds, its approximately 170 MB model size far exceeded the mobile deployment budget and was therefore deferred as future work in favor of the computationally frugal HSV method.'));

  c.push(h2('4.4 Data Augmentation'));
  c.push(para('To improve generalization and partially counteract class imbalance, a suite of label-preserving augmentations was applied during training.'));
  c.push(dataTable(['Technique', 'Parameter', 'Rationale'], [
    ['Random horizontal flip', 'p = 0.5', 'Leaf orientation invariance'],
    ['Random rotation', '+/- 20 degrees', 'Robustness to capture angle'],
    ['Random zoom', '0.8 - 1.2x', 'Scale invariance'],
    ['Brightness jitter', '+/- 15 percent', 'Illumination robustness'],
    ['Contrast jitter', '+/- 15 percent', 'Sensor and lighting variation'],
    ['Random translation', '+/- 10 percent', 'Positional invariance']
  ]));
  c.push(caption('Table 4.2: Data augmentation techniques.'));
  c.push(...figImg('8', 'Augmentation Examples', 'augmentation_samples.png', 614, 360));
  c.push(para('The augmentation examples demonstrate the diversity of transformed samples derived from a single source image, effectively expanding the training distribution without additional labeling effort.'));

  c.push(h2('4.5 Dataset Splitting'));
  c.push(para('Following deduplication, the dataset was partitioned using stratified sampling into training, validation, and test subsets in a 70/15/15 ratio. Stratification preserves the original class proportions within each subset, ensuring that even minority classes are represented in the held-out partitions.'));
  c.push(dataTable(['Plant Group', 'Train (~70%)', 'Validation (~15%)', 'Test (~15%)'], [
    ['Apple', '2,279', '488', '489'],
    ['Potato', '1,506', '323', '323'],
    ['Tomato', '12,713', '2,724', '2,725'],
    ['Others', '21,516', '4,611', '4,609'],
    ['Total', '38,014', '8,146', '8,146']
  ]));
  c.push(caption('Table 4.3: Stratified dataset split.'));

  c.push(h2('4.6 The tf.data Input Pipeline'));
  c.push(para('Training throughput was maximized using a tf.data input pipeline. The pipeline maps the decoding, segmentation, and augmentation functions over the file dataset, shuffles with a sufficiently large buffer, rebatches into batches of 32 with drop_remainder set to True, and prefetches to overlap host preprocessing with device computation.'));
  c.push(para('The drop_remainder flag is essential for compatibility with the MirroredStrategy distribution policy used for multi-GPU training, since it guarantees that every batch divides evenly across replicas, preventing shape mismatches during all-reduce synchronization.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 5 ----------
function chapter5() {
  const c = [];
  c.push(h1('Chapter 5: Methodology'));

  c.push(h2('5.1 Machine Learning Pipeline'));
  c.push(...figImg('9', 'ML Pipeline', 'ml_pipeline.png', 614, 260));
  c.push(para('The end-to-end machine-learning pipeline proceeds from raw dataset ingestion through deduplication, segmentation, augmentation, and stratified splitting, into the two-phase training regimen, and finally to TFLite conversion for deployment. Each stage is described in detail in the sections that follow.'));

  c.push(h2('5.2 EfficientNetB0 Architecture'));
  c.push(para('The classification backbone is EfficientNetB0, whose compound scaling principle balances network depth, width, and input resolution according to the relationships introduced in Chapter 2:'));
  c.push(equation('d = alpha^phi,   w = beta^phi,   r = gamma^phi,   alpha . beta^2 . gamma^2 ~= 2'));
  c.push(para('The network ingests 224x224x3 inputs. Notably, an internal Rescaling layer normalizes pixel values by a factor of 1/255 within the model graph itself, ensuring that the deployed TFLite model receives raw [0,255] pixel data without requiring external normalization. Squeeze-and-excitation blocks provide channel attention, while MBConv blocks deliver efficient depthwise-separable convolutions. The classification head terminates in a 38-way softmax.'));
  c.push(dataTable(['Stage', 'Layer', 'Output / Note'], [
    ['1', 'Input', '224 x 224 x 3'],
    ['2', 'Rescaling (1/255)', 'In-graph normalization'],
    ['3', 'Stem Conv (3x3, s=2)', '112 x 112 x 32'],
    ['4', 'MBConv blocks (x16)', 'SE + depthwise separable'],
    ['5', 'GlobalAveragePooling', '1280-d feature vector'],
    ['6', 'Dropout (0.2)', 'Regularization'],
    ['7', 'Dense (38, softmax)', 'Class probabilities']
  ]));
  c.push(caption('Table 5.1: EfficientNetB0 layer summary.'));

  c.push(h2('5.3 Model Selection Rationale'));
  c.push(para('Five candidate architectures were trained under identical conditions and evaluated across accuracy, latency, and size to identify the optimal backbone. The results are summarized below.'));
  c.push(dataTable(['Model', 'Params (M)', 'Test Acc (%)', 'Latency (ms)', 'Size (MB)', 'Selected'], [
    ['EfficientNetB0', '5.3', '95.6', '180', '17', 'Yes'],
    ['MobileNetV2', '3.4', '91.2', '120', '14', 'No'],
    ['ResNet50', '25.6', '92.8', '350', '50', 'No'],
    ['VGG16', '138.0', '90.1', '520', '110', 'No'],
    ['InceptionV3', '23.9', '93.5', '310', '48', 'No']
  ]));
  c.push(caption('Table 5.2: Architecture comparison.'));
  c.push(...figImg('10', 'Model Comparison', 'model_comparison.png', 614, 400));
  c.push(para('MobileNetV2, despite its attractive latency and the smallest footprint, was rejected because its 91.2 percent test accuracy trailed EfficientNetB0 by more than four percentage points, a gap deemed too costly for a diagnostic application where misclassification carries economic consequence.'));
  c.push(para('ResNet50 achieved a respectable 92.8 percent accuracy but its 25.6 million parameters, 50 MB footprint, and 350 ms latency rendered it unattractive for on-device deployment relative to the lighter and more accurate EfficientNetB0.'));
  c.push(para('VGG16 was rejected outright: with 138 million parameters, a 110 MB footprint, and the highest latency at 520 ms, it returned the lowest accuracy of the group at 90.1 percent, confirming the inefficiency of its dense architecture for this task.'));
  c.push(para('InceptionV3 offered the second-highest accuracy at 93.5 percent but its 23.9 million parameters and 48 MB size still doubled the EfficientNetB0 footprint while delivering lower accuracy, leaving EfficientNetB0 as the clear, best-balanced choice.'));

  c.push(h2('5.4 Two-Phase Training Strategy'));
  c.push(para('Training proceeded in two distinct phases to balance feature reuse against task-specific adaptation.'));
  c.push(dataTable(['Phase', 'Frozen Layers', 'Trainable Params', 'LR', 'Epochs', 'Val Acc'], [
    ['Phase A', 'All EfficientNetB0', '~130K (head only)', '1e-3', '15', '94.1%'],
    ['Phase B', 'Bottom 206 layers', '~4.1M (top 30 + head)', '1e-5', '10', '95.6%']
  ]));
  c.push(caption('Table 5.3: Two-phase training configuration.'));
  c.push(para('In Phase A the entire pre-trained backbone was frozen and only the newly initialized classification head was trained at a relatively high learning rate of 1e-3. This warm-up stage allows the randomly initialized head to converge to a sensible region of parameter space without disturbing the well-trained ImageNet features, avoiding the catastrophic forgetting that would result from large gradient updates propagating into the backbone.'));
  c.push(para('In Phase B the top 30 layers of the backbone were unfrozen and fine-tuned together with the head at a markedly smaller learning rate of 1e-5. The reduced learning rate ensures that the delicate pre-trained representations are gently adapted to the plant-disease domain rather than destroyed. This selective fine-tuning lifted validation accuracy from 94.1 percent to 95.6 percent, a 1.5 percentage-point gain attributable directly to the second phase.'));

  c.push(h2('5.5 Hyperparameters'));
  c.push(dataTable(['Parameter', 'Value', 'Justification'], [
    ['Input resolution', '224 x 224', 'EfficientNetB0 native'],
    ['Batch size', '32', 'Memory / throughput balance'],
    ['Optimizer', 'Adam', 'Robust adaptive optimization'],
    ['Phase A LR', '1e-3', 'Fast head convergence'],
    ['Phase B LR', '1e-5', 'Gentle fine-tuning'],
    ['Phase A epochs', '15', 'Head saturation'],
    ['Phase B epochs', '10', 'Avoid overfitting'],
    ['Loss', 'Categorical crossentropy', 'Multi-class classification'],
    ['Dropout', '0.2', 'Regularization'],
    ['Label smoothing', '0.1', 'Calibration, robustness'],
    ['Weight init', 'ImageNet pretrained', 'Transfer learning'],
    ['LR schedule', 'ReduceLROnPlateau', 'Adaptive decay'],
    ['Early stopping', 'patience 5', 'Prevent overfitting'],
    ['Augmentation', '6 techniques', 'Generalization'],
    ['Distribution', 'MirroredStrategy', 'Multi-GPU training']
  ]));
  c.push(caption('Table 5.4: Training hyperparameters.'));

  c.push(h2('5.6 Multi-GPU Training'));
  c.push(para('Training was accelerated using TensorFlow MirroredStrategy across two NVIDIA T4 GPUs. Under this data-parallel scheme, each replica holds a complete copy of the model and processes a distinct shard of every global batch; gradients are synchronized across replicas via NCCL all-reduce before each weight update. The drop_remainder=True setting on the input pipeline is mandatory here, as it guarantees uniform batch shapes across replicas and thereby prevents the shape inconsistencies that would otherwise disrupt the all-reduce operation.'));

  c.push(h2('5.7 Grad-CAM Explainability'));
  c.push(para('Gradient-weighted Class Activation Mapping (Grad-CAM) was integrated to render the model interpretable. For a target class c, the importance weight of each feature map k is computed as the global average of the gradients of the class score with respect to that map:'));
  c.push(equation('alpha_k^c = (1/Z) . sum_ij ( d y^c / d A^k_ij )'));
  c.push(equation('L^c_Grad-CAM = ReLU( sum_k alpha_k^c . A^k )'));
  c.push(para('The resulting localization map highlights the leaf regions most responsible for the prediction. The ReLU ensures that only features with a positive influence on the class of interest are visualized.'));
  c.push(...figImg('11', 'Grad-CAM Examples', 'gradcam_samples.png', 614, 380));
  c.push(para('The Grad-CAM overlays confirm that the model attends predominantly to lesioned and discolored leaf regions rather than to background or healthy tissue, lending confidence that the classifier has learned pathologically meaningful features.'));

  c.push(h2('5.8 Severity Estimation'));
  c.push(para('Disease severity is estimated through a color-analysis heuristic applied to the segmented leaf region. Pixels are classified as symptomatic according to color-space rules that capture the visual signatures of disease: yellowing, browning, and necrosis.'));
  c.push(equation('yellow: R>150, G>130, B<80    brown: R>100, G<90, B<80    dark: mean<60'));
  c.push(equation('severity% = min( (yellow + brown + dark) x 100, 100 )'));
  c.push(dataTable(['Severity', 'Threshold', 'Description'], [
    ['Mild', '<10%', 'Early stage, monitor closely'],
    ['Moderate', '10-35%', 'Treatment recommended immediately'],
    ['Severe', '>=35%', 'Urgent intervention required']
  ]));
  c.push(caption('Table 5.5: Severity classification thresholds.'));
  c.push(...figImg('12', 'Severity Analysis Pipeline', 'severity_analysis.png', 614, 300));
  c.push(para('This heuristic provides an interpretable, computationally trivial estimate of infection extent that complements the discrete class prediction with an actionable urgency indicator.'));

  c.push(h2('5.9 TensorFlow Lite Conversion'));
  c.push(para('The trained Keras model was converted to TensorFlow Lite under three quantization regimes to identify the optimal deployment format.'));
  c.push(dataTable(['Format', 'Size (MB)', 'Latency (ms)', 'Accuracy Drop', 'Deployed'], [
    ['Float32', '43', '210', '0.0%', 'No'],
    ['Dynamic Quant', '12', '155', '-0.3%', 'No'],
    ['Float16', '17', '180', '0.0%', 'Yes']
  ]));
  c.push(caption('Table 5.6: TFLite quantization comparison.'));
  c.push(para('Float16 quantization was selected for deployment because it halved the model size relative to Float32 while incurring zero measurable accuracy loss. Dynamic-range quantization, although smaller and faster, introduced a slight 0.3 percent accuracy reduction deemed unnecessary given the acceptable 17 MB Float16 footprint, which comfortably satisfies the sub-30 MB requirement.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 6 ----------
function chapter6() {
  const c = [];
  c.push(h1('Chapter 6: Mobile Application'));

  c.push(h2('6.1 Application Architecture'));
  c.push(...figImg('13', 'Flutter Architecture', 'flutter_arch.png', 614, 380));
  c.push(para('The Flutter client follows a layered clean-architecture organization that isolates concerns and maximizes testability. Each layer communicates only with adjacent layers through well-defined interfaces.'));
  c.push(dataTable(['Layer', 'Responsibility', 'Technologies'], [
    ['Presentation', 'Screens and widgets', 'Flutter + BLoC'],
    ['Application', 'State management', 'Cubit + BLoC'],
    ['Domain', 'Business logic', 'Use cases + entities'],
    ['Data', 'Data access', 'Repositories + DTOs'],
    ['Infrastructure', 'External services', 'Firebase + Cloudinary + TFLite']
  ]));
  c.push(caption('Table 6.1: Application layers.'));

  c.push(h2('6.2 Feature Modules'));
  c.push(dataTable(['Feature', 'Screens', 'State Manager', 'Key Dependencies'], [
    ['Auth', 'Login, Register, Reset', 'AuthCubit', 'firebase_auth'],
    ['Home', 'Dashboard', 'HomeCubit', 'go_router'],
    ['Diagnosis', 'Capture, Result', 'DiagnosisBloc', 'tflite, image, camera'],
    ['History', 'List, Detail', 'HistoryCubit', 'cloud_firestore'],
    ['Profile', 'Profile, Settings', 'ProfileCubit', 'firebase_auth']
  ]));
  c.push(caption('Table 6.2: Feature modules.'));

  c.push(h2('6.3 User Interface Design'));
  c.push(...figImg('14', 'UI Screens Mockup', 'ui_mockup.png', 614, 380));
  c.push(para('The interface adheres to Material Design 3 guidelines with a botanical green theme centered on the primary color #2E7D32, reinforcing the agricultural identity of the application. Navigation is handled declaratively via go_router, providing deep-linkable, type-safe routes. The design prioritizes clarity and minimal cognitive load so that users with limited technical literacy can complete a diagnosis in a few taps.'));

  c.push(h2('6.4 On-Device Inference Pipeline'));
  c.push(para('The on-device diagnosis pipeline transforms a captured image into a classified, explained result through the following nine steps: (1) load the TFLite model and label assets from the bundle; (2) decode the captured image; (3) resize it to 224x224; (4) populate a Float32List with raw pixel values in the [0,255] range; (5) reshape the buffer to [1,224,224,3]; (6) execute the TFLite interpreter; (7) apply test-time augmentation by also inferring on a horizontally flipped copy and averaging the two probability vectors; (8) filter the output to the classes consistent with the user-selected plant type; and (9) apply the 40 percent confidence threshold, flagging low-confidence results as inconclusive.'));
  c.push(...figImg('15', 'Diagnosis Sequence Diagram', 'sequence_diagram.png', 614, 430));
  c.push(para('The sequence diagram traces the message flow among the UI, the diagnosis BLoC, the TFLite interpreter, and the persistence services, clarifying the asynchronous orchestration that keeps the interface responsive during inference.'));

  c.push(h2('6.5 Firebase Integration'));
  c.push(para('Authentication is delegated to Firebase Auth, which manages the registration, login, and password-reset flows and issues session tokens consumed by the rest of the application. Completed diagnoses are persisted to a Firestore diagnoses collection.'));
  c.push(...figImg('16', 'Firestore ER Diagram', 'er_diagram.png', 614, 360));
  c.push(dataTable(['Field', 'Type', 'Description'], [
    ['id', 'string', 'Document identifier'],
    ['userId', 'string', 'Owning user UID'],
    ['plantType', 'string', 'Selected crop species'],
    ['predictedClass', 'string', 'Top-1 class label'],
    ['confidence', 'number', 'Top-1 probability'],
    ['severity', 'string', 'Mild / Moderate / Severe'],
    ['severityPercent', 'number', 'Estimated lesion coverage'],
    ['imageUrl', 'string', 'Cloudinary URL'],
    ['imageMd5', 'string', 'Image fingerprint'],
    ['gradcamUrl', 'string', 'Heatmap image URL'],
    ['topK', 'array', 'Top-k candidate labels'],
    ['timestamp', 'timestamp', 'Creation time'],
    ['notes', 'string', 'Optional user notes'],
    ['treatment', 'string', 'Recommended remedy']
  ]));
  c.push(caption('Table 6.3: Firestore diagnoses collection schema.'));

  c.push(h2('6.6 Cloudinary Integration'));
  c.push(para('Diagnosis imagery is stored in Cloudinary, which provides durable storage, on-the-fly transformations, and global CDN delivery. Prior to upload the client computes an MD5 fingerprint of the image; if a matching fingerprint already exists, the upload is skipped and the existing URL is reused, conserving bandwidth and storage. Only the resulting secure URL is persisted in Firestore, keeping the structured database lightweight.'));

  c.push(h2('6.7 Deployment'));
  c.push(...figImg('17', 'Deployment Architecture', 'deployment_arch.png', 614, 350));
  c.push(para('The deployment architecture situates the Android client at the edge, performing all inference locally, while Firebase and Cloudinary provide cloud-side authentication, persistence, and media delivery. This topology guarantees that the core diagnostic capability remains available even when connectivity is intermittent or absent.'));
  c.push(...figImg('18', 'Application Activity Diagram', 'activity_diagram.png', 500, 600));
  c.push(para('The activity diagram captures the complete user journey from launch through authentication, image capture, inference, result review, and optional persistence, including the branch for low-confidence recapture.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 7 ----------
function chapter7() {
  const c = [];
  c.push(h1('Chapter 7: Results and Evaluation'));

  c.push(h2('7.1 Experimental Setup'));
  c.push(para('All training and evaluation were conducted on the Kaggle platform using a dual NVIDIA T4 GPU configuration, with TensorFlow 2.14 and Python 3.10. The mobile client was built and tested with Flutter 3.x on physical Android devices. Reported metrics are computed on the held-out test partition of 8,146 images that was isolated from training and validation throughout.'));

  c.push(h2('7.2 Training Performance'));
  c.push(...figImg('19', 'Training Curves', 'training_curves.png', 614, 380));
  c.push(dataTable(['Metric', 'Phase A', 'Phase B'], [
    ['Validation accuracy', '94.1%', '95.6%'],
    ['Validation loss', '0.18', '0.14']
  ]));
  c.push(caption('Table 7.1: Training performance by phase.'));
  c.push(para('The training curves exhibit smooth convergence in both phases with no divergence between training and validation trajectories, indicating that overfitting was successfully controlled by dropout, label smoothing, and early stopping. The discontinuity at the phase boundary reflects the transition to fine-tuning and the accompanying accuracy gain.'));

  c.push(h2('7.3 Overall Results'));
  c.push(dataTable(['Metric', 'Value'], [
    ['Accuracy', '95.6%'],
    ['Precision', '0.957'],
    ['Recall', '0.955'],
    ['F1-score', '0.955'],
    ['AUC', '0.999']
  ]));
  c.push(caption('Table 7.2: Overall test-set performance.'));
  c.push(para('The model attains a balanced precision and recall, yielding an F1-score of 0.955, while the near-perfect AUC of 0.999 confirms excellent separability across the 38 classes.'));

  c.push(h2('7.4 Per-Class F1 Scores'));
  c.push(...figImg('20', 'Per-Class F1 Scores', 'per_class_f1.png', 614, 380));
  c.push(dataTable(['Class', 'Precision', 'Recall', 'F1'], [
    ['Apple Scab', '0.96', '0.95', '0.955'],
    ['Apple Black Rot', '0.98', '0.97', '0.975'],
    ['Apple Healthy', '0.97', '0.98', '0.975'],
    ['Potato Early Blight', '0.96', '0.95', '0.955'],
    ['Potato Late Blight', '0.94', '0.93', '0.935'],
    ['Tomato Bacterial Spot', '0.95', '0.96', '0.955'],
    ['Tomato Early Blight', '0.92', '0.91', '0.915'],
    ['Tomato Late Blight', '0.93', '0.92', '0.925'],
    ['Tomato Leaf Mold', '0.96', '0.97', '0.965'],
    ['Tomato Healthy', '0.98', '0.99', '0.985']
  ]));
  c.push(caption('Table 7.3: Per-class metrics for ten representative classes.'));
  c.push(para('Per-class performance is uniformly strong, with healthy categories scoring highest. The lowest-scoring classes correspond to the visually similar tomato blights, consistent with the confusions observed in the confusion matrix.'));

  c.push(h2('7.5 Confusion Matrix'));
  c.push(...figImg('21', 'Confusion Matrix', 'confusion_matrix.png', 614, 560));
  c.push(para('The confusion matrix exhibits pronounced diagonal dominance, confirming that the overwhelming majority of samples are correctly classified. The principal off-diagonal confusions occur between tomato early blight and tomato late blight, and between certain bacterial and fungal spot diseases that share overlapping visual symptomatology even to the human eye.'));

  c.push(h2('7.6 ROC Curve'));
  c.push(...figImg('22', 'ROC Curve', 'roc_curve.png', 614, 460));
  c.push(para('The macro-averaged receiver operating characteristic curve hugs the top-left corner, yielding an area under the curve of 0.999. This indicates that, across virtually all decision thresholds, the model maintains an exceptional true-positive rate against a negligible false-positive rate.'));

  c.push(h2('7.7 Precision, Recall, and F1 Analysis'));
  c.push(...figImg('23', 'P/R/F1 Analysis', 'precision_recall_f1.png', 614, 380));
  c.push(para('The aggregate precision-recall-F1 analysis reinforces the balanced nature of the classifier, with no systematic bias toward either over-prediction or under-prediction. The tight clustering of the three metrics across classes demonstrates consistent reliability.'));

  c.push(h2('7.8 Model Comparison'));
  c.push(...figImg('24', 'Model Comparison', 'model_comparison.png', 614, 400));
  c.push(dataTable(['Model', 'Test Acc (%)', 'F1', 'Latency (ms)', 'Size (MB)'], [
    ['EfficientNetB0', '95.6', '0.955', '180', '17'],
    ['MobileNetV2', '91.2', '0.908', '120', '14'],
    ['ResNet50', '92.8', '0.925', '350', '50'],
    ['VGG16', '90.1', '0.897', '520', '110'],
    ['InceptionV3', '93.5', '0.932', '310', '48']
  ]));
  c.push(caption('Table 7.4: Full model comparison.'));
  c.push(para('Across every metric of interest, EfficientNetB0 delivers the best accuracy and F1 while maintaining a near-minimal footprint and competitive latency, empirically validating its selection.'));

  c.push(h2('7.9 TFLite Quantization Results'));
  c.push(dataTable(['Format', 'Size (MB)', 'Latency (ms)', 'Accuracy Drop'], [
    ['Float32', '43', '210', '0.0%'],
    ['Dynamic Quant', '12', '155', '-0.3%'],
    ['Float16', '17', '180', '0.0%']
  ]));
  c.push(caption('Table 7.5: Quantization results.'));
  c.push(para('Float16 was deployed as the format offering zero accuracy degradation at less than half the baseline size, the optimal trade-off for this application.'));

  c.push(h2('7.10 Inference Latency'));
  c.push(dataTable(['Device Tier', 'Latency (ms)', 'Meets NFR-01 (<500ms)'], [
    ['Low-end', '280', 'Yes'],
    ['Mid-range', '180', 'Yes'],
    ['High-end', '120', 'Yes']
  ]));
  c.push(caption('Table 7.6: On-device inference latency by device tier.'));
  c.push(para('Across all tested device tiers, inference latency remains comfortably below the 500 ms requirement, ensuring a responsive user experience even on entry-level hardware.'));

  c.push(h2('7.11 Grad-CAM Visualizations'));
  c.push(...figImg('25', 'Grad-CAM Heatmaps', 'gradcam_samples.png', 614, 380));
  c.push(para('The Grad-CAM heatmaps provide qualitative evidence that the model bases its predictions on genuinely symptomatic regions, consistently localizing attention to lesions, spots, and discolored tissue rather than to spurious background cues.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 8 ----------
function chapter8() {
  const c = [];
  c.push(h1('Chapter 8: Discussion'));

  c.push(h2('8.1 Interpretation of Results'));
  c.push(para('The achieved test accuracy of 95.6 percent represents a strong result for a model constrained to a 17 MB on-device footprint. While certain laboratory-only studies report higher raw figures approaching 99 percent, those models are neither deployable on mobile hardware nor evaluated under the deduplication and segmentation rigor applied here. The balanced F1-score of 0.955 confirms that the model neither over- nor under-predicts any class systematically, and the AUC of 0.999 attests to near-perfect class separability. These results must be interpreted in light of the well-documented domain gap; laboratory accuracy is an upper bound on field performance.'));

  c.push(h2('8.2 Comparison with Prior Work'));
  c.push(dataTable(['System', 'Acc (%)', 'Mobile', 'Offline', 'Explainability'], [
    ['Mohanty 2016', '99.35', 'No', 'No', 'No'],
    ['Ferentinos 2018', '99.53', 'No', 'No', 'No'],
    ['Ramcharan 2017', '93.0', 'Yes', 'No', 'No'],
    ['Arsenovic 2019', '96.3', 'No', 'No', 'No'],
    ['Chen 2020', '91.5', 'Yes', 'No', 'No'],
    ['Brahimi 2017', '99.18', 'No', 'No', 'Partial'],
    ['Rangarajan 2018', '97.49', 'No', 'No', 'No'],
    ['PlantX (Ours)', '95.6', 'Yes', 'Yes', 'Yes']
  ]));
  c.push(caption('Table 8.1: PlantX versus prior work across deployability dimensions.'));
  c.push(para('When the comparison is broadened beyond raw accuracy to include deployability dimensions, PlantX emerges as the only system that simultaneously satisfies mobile deployment, fully offline operation, and visual explainability, directly addressing the research gap identified in Chapter 2.'));

  c.push(h2('8.3 Effect of Two-Phase Training'));
  c.push(para('An ablation comparing feature extraction alone (Phase A) against the full two-phase regimen quantifies the benefit of fine-tuning at 1.5 percentage points, raising validation accuracy from 94.1 to 95.6 percent. This gain is non-trivial in a domain where the final few percent often distinguish a usable tool from an unreliable one. The careful use of a reduced learning rate in Phase B was essential to realizing this gain without triggering catastrophic forgetting of the transferable ImageNet features.'));

  c.push(h2('8.4 Assessment of HSV Segmentation'));
  c.push(para('In the interest of scientific honesty, the HSV segmentation stage warrants a balanced assessment. On the clean, uniform-background laboratory images that constitute the dataset, it reliably isolates the leaf and contributes an approximate 2 percent accuracy improvement at a modest 15 ms overhead per image. However, the same threshold-based approach is fragile on complex field backgrounds containing soil, other foliage, or strong shadows, where it can erroneously include or exclude regions. This limitation is the principal motivation for adopting a learned segmentation model in future work.'));

  c.push(h2('8.5 Impact of Quantization'));
  c.push(para('The Float16 quantization result is particularly favorable: it achieves a 60 percent reduction in model size relative to the Float32 baseline while incurring zero measurable accuracy loss. This demonstrates that the precision of the EfficientNetB0 weights can be halved without affecting predictive quality, validating the deployment choice and confirming that aggressive integer quantization, with its attendant accuracy risk, is unnecessary for this application.'));

  c.push(h2('8.6 Limitations'));
  ['Domain gap: laboratory-trained accuracy is not directly transferable to the field, where realistic performance is estimated at roughly 78 to 82 percent pending field validation.',
   'Crop coverage: the system supports only three crop species, limiting its applicability across the full diversity of regional agriculture.',
   'Segmentation fragility: the HSV method degrades on complex, cluttered field backgrounds.',
   'Platform restriction: the application targets Android exclusively, excluding iOS and web users.',
   'No real-time video: diagnosis operates on single still images rather than a continuous video stream.',
   'Display-only explainability: Grad-CAM heatmaps are precomputed and displayed rather than generated on-device in real time.'].forEach(t => c.push(numbered(t)));

  c.push(h2('8.7 Future Work'));
  ['Integrate a learned U2-Net segmentation model to robustly isolate leaves against complex field backgrounds.',
   'Expand crop and disease coverage well beyond the current three species.',
   'Port the application to iOS to broaden the addressable user base.',
   'Add real-time video-based continuous diagnosis.',
   'Implement on-device Grad-CAM generation for live explainability.',
   'Fine-tune the model on field-collected imagery to narrow the domain gap.',
   'Provide an Arabic-language user interface to serve the MENA region natively.',
   'Integrate an agronomic advisory API delivering region-specific treatment guidance.',
   'Offer an optional cloud-inference mode for devices lacking adequate compute.'].forEach(t => c.push(numbered(t)));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 9 ----------
function chapter9() {
  const c = [];
  c.push(h1('Chapter 9: Conclusion'));

  c.push(h2('9.1 Summary of Achievements'));
  c.push(para('This project delivered PlantX, a complete Android application that performs offline, on-device plant disease detection across 38 classes spanning three crop species. Built on an EfficientNetB0 backbone trained with a two-phase transfer-learning strategy, the model attains 95.6 percent test accuracy, an F1-score of 0.955, and an AUC of 0.999, while compressing to a 17 MB Float16 TFLite model that infers in approximately 180 ms on mid-range hardware. The application uniquely integrates Grad-CAM explainability and color-based severity estimation within a polished Flutter interface backed by Firebase and Cloudinary.'));

  c.push(h2('9.2 Achievement of Objectives'));
  c.push(dataTable(['#', 'Objective', 'Status', 'Evidence'], [
    ['1', '>90% accuracy on 38 classes', 'Achieved', '95.6% test accuracy'],
    ['2', 'EfficientNetB0 two-phase training', 'Achieved', 'Chapter 5.4'],
    ['3', 'Offline TFLite Float16 deployment', 'Achieved', '17 MB model'],
    ['4', 'Grad-CAM explainability', 'Achieved', 'Chapter 5.7'],
    ['5', 'Severity estimation', 'Achieved', 'Chapter 5.8'],
    ['6', 'HSV leaf segmentation', 'Achieved', 'Chapter 4.3'],
    ['7', 'Flutter Android application', 'Achieved', 'Chapter 6'],
    ['8', 'Firestore + Cloudinary persistence', 'Achieved', 'Chapter 6.5-6.6'],
    ['9', 'Sub-500ms inference latency', 'Achieved', '180 ms mid-range'],
    ['10', 'MD5 image deduplication', 'Achieved', 'Chapter 4.2, 6.6']
  ]));
  c.push(caption('Table 9.1: Objectives achievement summary.'));

  c.push(h2('9.3 Scientific Contributions'));
  ['Empirical demonstration that EfficientNetB0 offers the best accuracy-latency-size trade-off among five architectures for offline plant disease classification.',
   'A reproducible two-phase training pipeline quantifying a 1.5-point accuracy gain from selective fine-tuning.',
   'A practical, low-overhead HSV segmentation stage with a candid evaluation of its applicability and limits.',
   'An integrated, deployable system uniquely combining mobile, offline, explainable, and severity-aware diagnosis.'].forEach(t => c.push(numbered(t)));

  c.push(h2('9.4 Practical Impact'));
  c.push(para('By operating entirely offline on commodity Android hardware, PlantX is positioned to serve Egyptian and broader MENA-region farmers who lack reliable connectivity and access to agronomic expertise. Given that Android commands approximately 80 percent of the regional smartphone market, the platform choice maximizes reach. By placing rapid, interpretable, severity-aware diagnosis directly in the hands of growers, the application has the potential to reduce crop losses, curb unnecessary pesticide application, and improve livelihoods for resource-constrained farming communities.'));
  c.push(pb());
  return c;
}

// ---------- REFERENCES ----------
function references() {
  const c = [];
  c.push(h1('References'));
  const refs = [
    'S. P. Mohanty, D. P. Hughes, and M. Salathe, "Using deep learning for image-based plant disease detection," Frontiers in Plant Science, vol. 7, p. 1419, 2016.',
    'K. P. Ferentinos, "Deep learning models for plant disease detection and diagnosis," Computers and Electronics in Agriculture, vol. 145, pp. 311-318, 2018.',
    'A. Ramcharan et al., "Deep learning for image-based cassava disease detection," Frontiers in Plant Science, vol. 8, p. 1852, 2017.',
    'M. Arsenovic et al., "Solving current limitations of deep learning based approaches for plant disease detection," Symmetry, vol. 11, no. 7, p. 939, 2019.',
    'J. Chen et al., "Using deep transfer learning for image-based plant disease identification," Computers and Electronics in Agriculture, vol. 173, p. 105393, 2020.',
    'M. Brahimi, K. Boukhalfa, and A. Moussaoui, "Deep learning for tomato diseases: classification and symptoms visualization," Applied Artificial Intelligence, vol. 31, no. 4, pp. 299-315, 2017.',
    'A. K. Rangarajan, R. Purushothaman, and A. Ramesh, "Tomato crop disease classification using a pre-trained deep learning algorithm," Procedia Computer Science, vol. 133, pp. 1040-1047, 2018.',
    'M. Tan and Q. Le, "EfficientNet: Rethinking model scaling for convolutional neural networks," in Proc. ICML, 2019, pp. 6105-6114.',
    'A. Krizhevsky, I. Sutskever, and G. E. Hinton, "ImageNet classification with deep convolutional neural networks," in Proc. NeurIPS, 2012, pp. 1097-1105.',
    'K. Simonyan and A. Zisserman, "Very deep convolutional networks for large-scale image recognition," in Proc. ICLR, 2015.',
    'K. He, X. Zhang, S. Ren, and J. Sun, "Deep residual learning for image recognition," in Proc. CVPR, 2016, pp. 770-778.',
    'J. G. A. Barbedo, "Digital image processing techniques for detecting, quantifying and classifying plant diseases," SpringerPlus, vol. 2, p. 660, 2013.',
    'R. R. Selvaraju et al., "Grad-CAM: Visual explanations from deep networks via gradient-based localization," in Proc. ICCV, 2017, pp. 618-626.',
    'J. Hu, L. Shen, and G. Sun, "Squeeze-and-excitation networks," in Proc. CVPR, 2018, pp. 7132-7141.',
    'M. Sandler et al., "MobileNetV2: Inverted residuals and linear bottlenecks," in Proc. CVPR, 2018, pp. 4510-4520.',
    'C. Szegedy et al., "Rethinking the inception architecture for computer vision," in Proc. CVPR, 2016, pp. 2818-2826.',
    'D. P. Hughes and M. Salathe, "An open access repository of images on plant health," arXiv:1511.08060, 2015.',
    'X. Qin et al., "U2-Net: Going deeper with nested U-structure for salient object detection," Pattern Recognition, vol. 106, p. 107404, 2020.',
    'FAO, "The State of Food and Agriculture," Food and Agriculture Organization of the United Nations, Rome, 2021.',
    'TensorFlow, "TensorFlow Lite: Deploy machine learning models on mobile and edge devices," 2023. [Online].',
    'Google, "Flutter: Build apps for any screen," 2024. [Online].',
    'Google, "Firebase documentation," 2024. [Online].',
    'Cloudinary, "Image and video management documentation," 2024. [Online].',
    'D. P. Kingma and J. Ba, "Adam: A method for stochastic optimization," in Proc. ICLR, 2015.',
    'C. Szegedy et al., "Going deeper with convolutions," in Proc. CVPR, 2015, pp. 1-9.'
  ];
  refs.forEach((r, i) => {
    c.push(new Paragraph({
      spacing: { after: 100, line: 264 },
      children: [new TextRun({ text: '[' + (i + 1) + '] ' + r, size: 20 })]
    }));
  });
  c.push(pb());
  return c;
}

// ---------- APPENDIX ----------
function appendix() {
  const c = [];
  c.push(h1('Appendix'));

  c.push(h2('Appendix A: Full Hyperparameter Table'));
  c.push(dataTable(['Parameter', 'Value'], [
    ['Architecture', 'EfficientNetB0'],
    ['Input resolution', '224 x 224 x 3'],
    ['Pretrained weights', 'ImageNet'],
    ['Batch size', '32'],
    ['Optimizer', 'Adam'],
    ['Phase A learning rate', '1e-3'],
    ['Phase B learning rate', '1e-5'],
    ['Phase A epochs', '15'],
    ['Phase B epochs', '10'],
    ['Frozen layers (Phase B)', 'Bottom 206'],
    ['Loss function', 'Categorical crossentropy'],
    ['Label smoothing', '0.1'],
    ['Dropout rate', '0.2'],
    ['LR scheduler', 'ReduceLROnPlateau'],
    ['Early stopping patience', '5'],
    ['Distribution strategy', 'MirroredStrategy (T4 x2)'],
    ['Augmentation techniques', '6'],
    ['Train / Val / Test split', '70 / 15 / 15'],
    ['Number of classes', '38'],
    ['Final validation accuracy', '95.6%']
  ]));
  c.push(caption('Table A.1: Complete hyperparameter configuration.'));

  c.push(h2('Appendix B: TFLite Model Specification'));
  c.push(dataTable(['Property', 'Value'], [
    ['Input tensor shape', '[1, 224, 224, 3]'],
    ['Input dtype', 'float32 (range [0, 255])'],
    ['Output tensor shape', '[1, 38]'],
    ['Output dtype', 'float32 (softmax probabilities)'],
    ['Quantization', 'Float16'],
    ['Model size', '~17 MB'],
    ['In-graph normalization', 'Rescaling (1/255)']
  ]));
  c.push(caption('Table B.1: Deployed TFLite model specification.'));

  c.push(h2('Appendix C: Development Environment'));
  c.push(dataTable(['Component', 'Specification'], [
    ['Training platform', 'Kaggle Notebooks'],
    ['GPU', 'NVIDIA T4 x2'],
    ['Deep learning framework', 'TensorFlow / Keras 2.14'],
    ['Python version', '3.10'],
    ['Mobile framework', 'Flutter 3.x / Dart 3.x'],
    ['IDE', 'VS Code / Android Studio'],
    ['Backend', 'Firebase (Auth + Firestore)'],
    ['Image storage', 'Cloudinary'],
    ['Version control', 'Git'],
    ['Min Android target', 'API 24 (Android 7.0)']
  ]));
  c.push(caption('Table C.1: Development environment.'));
  return c;
}

// ============================================================
async function main() {
  doc_content.push(...coverPage());
  doc_content.push(...chapter1());
  doc_content.push(...chapter2());
  doc_content.push(...chapter3());
  doc_content.push(...chapter4());
  doc_content.push(...chapter5());
  doc_content.push(...chapter6());
  doc_content.push(...chapter7());
  doc_content.push(...chapter8());
  doc_content.push(...chapter9());
  doc_content.push(...references());
  doc_content.push(...appendix());

  const doc = new Document({
    numbering: {
      config: [{
        reference: 'num-list',
        levels: [{
          level: 0,
          format: LevelFormat.DECIMAL,
          text: '%1.',
          alignment: AlignmentType.START,
          style: { run: { size: 22 }, paragraph: { indent: { left: 720, hanging: 360 } } }
        }]
      }]
    },
    styles: {
      default: {
        document: { run: { font: 'Calibri', size: 22 } }
      }
    },
    sections: [{
      properties: { page: { margin: { top: 1440, bottom: 1440, left: 1440, right: 1440 } } },
      headers: {
        default: new Header({
          children: [new Paragraph({
            alignment: AlignmentType.RIGHT,
            children: [new TextRun({ text: 'PlantX - Plant Disease Detection', italics: true, size: 16, color: '888888' })]
          })]
        })
      },
      footers: {
        default: new Footer({
          children: [new Paragraph({
            alignment: AlignmentType.CENTER,
            children: [
              new TextRun({ text: 'Page ', size: 16, color: '888888' }),
              new TextRun({ children: [PageNumber.CURRENT], size: 16, color: '888888' })
            ]
          })]
        })
      },
      children: doc_content
    }]
  });

  const buffer = await Packer.toBuffer(doc);
  fs.writeFileSync(OUT, buffer);
  console.log('SUCCESS: wrote ' + OUT + ' (' + buffer.length + ' bytes)');
}

main().catch(e => { console.error('ERROR:', e.message); process.exit(1); });
