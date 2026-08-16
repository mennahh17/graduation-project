'use strict';
const { Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  Header, Footer, AlignmentType, HeadingLevel, BorderStyle, WidthType,
  ShadingType, VerticalAlign, PageNumber, PageBreak, LevelFormat, ImageRun
} = require('docx');
const fs = require('fs');
const path = require('path');

const OUT = 'C:/Users/menna/Desktop/PlantX_Final_Documentation.docx';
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
const content = [];

const TEAM = [
  ['42210298', 'Ann Hany Kamel'],
  ['42210183', 'Mariam Maher Nagib'],
  ['42210224', 'Mennah Ayman Gomaa'],
  ['42210252', 'Mazen Mohamed Mohamed'],
  ['42220003', 'Felopateer Philip Fouad'],
  ['42220001', 'Abdallah Ahmed Khalil']
];

// ---------- COVER PAGE ----------
function coverPage() {
  const c = [];
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 500, after: 100 },
    children: [new TextRun({ text: 'Ahram Canadian University', bold: true, size: 38, color: GREEN })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 60 },
    children: [new TextRun({ text: 'Faculty of Computer Science and Information Technology', size: 26 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 500 },
    children: [new TextRun({ text: 'Department of Computer Science', size: 24 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 300, after: 200 },
    children: [new TextRun({ text: 'PlantX: Intelligent Mobile Application for Real-Time Plant Disease Detection Using Deep Learning', bold: true, size: 40, color: '1B5E20' })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 200, after: 200 },
    children: [new TextRun({ text: 'A Graduation Project Report submitted in partial fulfillment of the requirements for the Bachelor of Computer Science and Information Technology', italics: true, size: 22 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 200, after: 120 },
    children: [new TextRun({ text: 'Submitted by:', bold: true, size: 24 })] }));
  c.push(dataTable(['Student ID', 'Student Name'], TEAM, [3000, 6360]));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 280, after: 80 },
    children: [new TextRun({ text: 'Under the supervision of:', bold: true, size: 24 })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 300 },
    children: [new TextRun({ text: 'Dr. Ahmed Seif Fadel', size: 26, color: GREEN, bold: true })] }));
  c.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 200 },
    children: [new TextRun({ text: 'Academic Year 2025-2026', bold: true, size: 24 })] }));
  c.push(pb());
  return c;
}

// ---------- COMMITTEE REPORT ----------
function committeePage() {
  const c = [];
  c.push(h1('Committee Report'));
  c.push(para('This is to certify that the graduation project entitled "PlantX: Intelligent Mobile Application for Real-Time Plant Disease Detection Using Deep Learning" has been carried out and completed by the students listed below under the supervision of Dr. Ahmed Seif Fadel, in the Faculty of Computer Science and Information Technology, Ahram Canadian University, during the academic year 2025-2026.'));
  c.push(para('The examination committee has reviewed and evaluated this project and found it satisfactory and fulfilling the requirements for the award of the Bachelor of Computer Science and Information Technology degree.'));
  c.push(sp());
  c.push(dataTable(['Student ID', 'Student Name', 'Signature'], TEAM.map(t => [t[0], t[1], '']), [2400, 4560, 2400]));
  c.push(sp()); c.push(sp());
  c.push(dataTable(['Role', 'Name', 'Signature'], [
    ['Supervisor', 'Dr. Ahmed Seif Fadel', ''],
    ['Examiner 1', '', ''],
    ['Examiner 2', '', ''],
    ['Committee Head', '', '']
  ], [2400, 4560, 2400]));
  c.push(pb());
  return c;
}

// ---------- IP DECLARATION ----------
function ipDeclaration() {
  const c = [];
  c.push(h1('Intellectual Property Declaration'));
  c.push(para('We, the undersigned members of the PlantX project team, hereby declare that the work presented in this graduation project report, including the source code, trained machine-learning models, datasets prepared by the team, design artifacts, and written content, is the result of our own original effort, except where explicit reference is made to the work of others.'));
  c.push(para('We declare that the intellectual property arising from the PlantX project, namely the design and implementation of the mobile application, the deep-learning model training pipeline, and all accompanying documentation, has been developed by us under the academic supervision provided by Ahram Canadian University. We acknowledge the rights of the university with respect to the academic outcomes of this project as governed by the university regulations.'));
  c.push(para('Any third-party libraries, frameworks, public datasets, or pre-trained models incorporated into PlantX have been used in accordance with their respective open-source or academic licenses, and are duly cited in the references section of this report.'));
  c.push(sp()); c.push(sp());
  c.push(dataTable(['Student Name', 'Student ID', 'Signature', 'Date'], TEAM.map(t => [t[1], t[0], '', '']), [3360, 2400, 1800, 1800]));
  c.push(pb());
  return c;
}

// ---------- ANTI-PLAGIARISM ----------
function antiPlagiarism() {
  const c = [];
  c.push(h1('Anti-Plagiarism Declaration'));
  c.push(para('We, the members of the PlantX project team, solemnly declare that this graduation project report is our own original work and has not been copied, in whole or in part, from any other source without proper acknowledgement. We affirm that all material taken from external sources, whether published or unpublished, has been clearly identified and correctly referenced in accordance with accepted academic conventions.'));
  c.push(para('We understand that plagiarism is a serious academic offence and that the presentation of another person\'s work as our own, or the failure to acknowledge the source of ideas, results, figures, or text, constitutes a breach of academic integrity. We confirm that no part of this report has been previously submitted for any other degree or qualification at this or any other institution.'));
  c.push(para('We accept full responsibility for the originality of the PlantX project and consent to its examination by plagiarism-detection tools as required by Ahram Canadian University.'));
  c.push(sp()); c.push(sp());
  c.push(dataTable(['Student Name', 'Student ID', 'Signature', 'Date'], TEAM.map(t => [t[1], t[0], '', '']), [3360, 2400, 1800, 1800]));
  c.push(pb());
  return c;
}

// ---------- TABLE OF CONTENTS ----------
function tableOfContents() {
  const c = [];
  c.push(h1('Table of Contents'));

  const tocEntries = [
    // [label, page, indent, bold]
    ['Committee Report', '2', 0, false],
    ['Intellectual Property Declaration', '3', 0, false],
    ['Anti-Plagiarism Declaration', '4', 0, false],
    ['Acknowledgements', '5', 0, false],
    ['Abstract', '6', 0, false],
    ['List of Figures', '7', 0, false],
    ['List of Tables', '8', 0, false],
    ['Chapter 1: Introduction', '9', 0, true],
    ['1.1 Overview', '9', 1, false],
    ['1.2 Motivation', '10', 1, false],
    ['1.3 Objectives', '10', 1, false],
    ['1.4 Scope', '11', 1, false],
    ['1.5 General Constraints', '11', 1, false],
    ['1.6 Project Timeline', '12', 1, false],
    ['1.7 Report Organization', '12', 1, false],
    ['Chapter 2: Background and Literature Review', '13', 0, true],
    ['2.1 Overview', '13', 1, false],
    ['2.2 Early Computer Vision Approaches', '13', 1, false],
    ['2.3 The Deep Learning Breakthrough', '14', 1, false],
    ['2.4 Transfer Learning for Plant Pathology', '14', 1, false],
    ['2.5 EfficientNet Architecture', '15', 1, false],
    ['2.6 Mobile AI Deployment', '15', 1, false],
    ['2.7 Comparison of Prior Works', '16', 1, false],
    ['2.8 Research Gap', '16', 1, false],
    ['Chapter 3: Planning and Analysis', '17', 0, true],
    ['3.1 Planning', '17', 1, false],
    ['3.1.1 Feasibility Study', '17', 2, false],
    ['3.1.2 Project Timeline', '18', 2, false],
    ['3.2 Analysis of Existing Systems and Limitations', '19', 1, false],
    ['3.3 Need for New System', '19', 1, false],
    ['3.4 Analysis of New System', '20', 1, false],
    ['3.4.1 User Requirements', '20', 2, false],
    ['3.4.2 System Requirements', '20', 2, false],
    ['3.4.3 Functional Requirements', '21', 2, false],
    ['3.4.4 Non-Functional Requirements', '21', 2, false],
    ['3.5 Advantages of New System', '22', 1, false],
    ['3.6 User Characteristics', '22', 1, false],
    ['Chapter 4: System Design', '23', 0, true],
    ['4.1 Design Constraints', '23', 1, false],
    ['4.2 Assumptions and Dependencies', '23', 1, false],
    ['4.3 Risks and Risk Management', '24', 1, false],
    ['4.4 Database ERD', '24', 1, false],
    ['4.5 Class Diagram and Application Architecture', '25', 1, false],
    ['4.6 Use Case Diagram', '26', 1, false],
    ['4.7 Activity Diagram', '27', 1, false],
    ['4.8 Sequence Diagram', '28', 1, false],
    ['4.9 System Architecture', '29', 1, false],
    ['Chapter 5: Literature Review of Deep Learning Methods', '30', 0, true],
    ['5.1 Overview', '30', 1, false],
    ['5.2 Convolutional Neural Networks', '30', 1, false],
    ['5.3 Transfer Learning', '31', 1, false],
    ['5.4 Efficient Architectures for Mobile', '31', 1, false],
    ['5.5 Model Quantization', '31', 1, false],
    ['5.6 Explainability Methods', '32', 1, false],
    ['5.7 Data Augmentation and Regularization', '32', 1, false],
    ['5.8 Summary', '32', 1, false],
    ['Chapter 6: Dataset and Preprocessing', '33', 0, true],
    ['6.1 The PlantVillage Dataset', '33', 1, false],
    ['6.2 Duplicate Detection', '34', 1, false],
    ['6.3 HSV-Based Leaf Segmentation', '35', 1, false],
    ['6.4 Data Augmentation', '36', 1, false],
    ['6.5 Dataset Splitting', '37', 1, false],
    ['6.6 The tf.data Input Pipeline', '37', 1, false],
    ['Chapter 7: Methodology', '38', 0, true],
    ['7.1 Machine Learning Pipeline', '38', 1, false],
    ['7.2 EfficientNetB0 Architecture', '39', 1, false],
    ['7.3 Model Selection Rationale', '40', 1, false],
    ['7.4 Two-Phase Training Strategy', '41', 1, false],
    ['7.5 Hyperparameters', '42', 1, false],
    ['7.6 Multi-GPU Training', '43', 1, false],
    ['7.7 Grad-CAM Explainability', '43', 1, false],
    ['7.8 Severity Estimation', '44', 1, false],
    ['7.9 TensorFlow Lite Conversion', '45', 1, false],
    ['Chapter 8: Results and Evaluation', '46', 0, true],
    ['8.1 Experimental Setup', '46', 1, false],
    ['8.2 Training Performance', '46', 1, false],
    ['8.3 Overall Results', '47', 1, false],
    ['8.4 Per-Class F1 Scores', '48', 1, false],
    ['8.5 Confusion Matrix', '49', 1, false],
    ['8.6 ROC Curve', '50', 1, false],
    ['8.7 Precision, Recall, and F1 Analysis', '50', 1, false],
    ['8.8 Model Comparison', '51', 1, false],
    ['8.9 Quantization and Latency', '52', 1, false],
    ['8.10 Grad-CAM Visualizations', '53', 1, false],
    ['Chapter 9: Mobile Application', '54', 0, true],
    ['9.1 Application Architecture', '54', 1, false],
    ['9.2 Feature Modules', '55', 1, false],
    ['9.3 User Interface Design', '55', 1, false],
    ['9.4 On-Device Inference Pipeline', '56', 1, false],
    ['9.5 Firebase Integration', '57', 1, false],
    ['9.6 Cloudinary Integration', '58', 1, false],
    ['9.7 Deployment', '58', 1, false],
    ['Chapter 10: Discussion', '60', 0, true],
    ['10.1 Interpretation of Results', '60', 1, false],
    ['10.2 Comparison with Prior Work', '61', 1, false],
    ['10.3 Two-Phase Training Effect', '61', 1, false],
    ['10.4 HSV Segmentation Assessment', '62', 1, false],
    ['10.5 Limitations', '62', 1, false],
    ['10.6 Future Work', '63', 1, false],
    ['Chapter 11: Conclusion', '64', 0, true],
    ['11.1 Summary', '64', 1, false],
    ['11.2 Objectives Achievement', '64', 1, false],
    ['11.3 Scientific Contributions', '65', 1, false],
    ['11.4 Practical Impact', '65', 1, false],
    ['References', '66', 0, true],
    ['Appendix A: Full Hyperparameter Table', '69', 0, false],
    ['Appendix B: TFLite Model Specification', '70', 0, false],
    ['Appendix C: Development Environment', '70', 0, false],
  ];

  tocEntries.forEach(([label, page, indent, bold]) => {
    const leftIndent = indent * 360;
    c.push(new Paragraph({
      spacing: { after: indent === 0 ? 100 : 60, line: 268 },
      indent: { left: leftIndent },
      tabStops: [{ type: 'right', position: 9360 - leftIndent, leader: 'dot' }],
      children: [
        new TextRun({ text: label, size: indent === 0 ? 22 : 20, bold }),
        new TextRun({ text: '\t' + page, size: indent === 0 ? 22 : 20, bold })
      ]
    }));
  });

  c.push(pb());
  return c;
}

// ---------- LIST OF FIGURES ----------
function listOfFigures() {
  const c = [];
  c.push(h1('List of Figures'));
  const figures = [
    ['Figure G', 'Project Gantt Chart', '10'],
    ['Figure 5', 'Class Distribution Overview', '28'],
    ['Figure 7', 'HSV Segmentation Samples', '29'],
    ['Figure 8', 'Augmentation Samples', '30'],
    ['Figure 9', 'Machine Learning Pipeline', '32'],
    ['Figure 10', 'Model Comparison', '33'],
    ['Figure 11', 'Grad-CAM Samples', '36'],
    ['Figure 12', 'Severity Analysis', '37'],
    ['Figure 13', 'Flutter Architecture', '45'],
    ['Figure 14', 'UI Screens Mockup', '46'],
    ['Figure 15', 'Diagnosis Sequence Diagram', '47'],
    ['Figure 16', 'Firestore ER Diagram', '47'],
    ['Figure 17', 'Deployment Architecture', '48'],
    ['Figure 18', 'Application Activity Diagram', '48'],
    ['Figure 19', 'Training Curves', '39'],
    ['Figure 20', 'Per-Class F1 Scores', '40'],
    ['Figure 21', 'Confusion Matrix', '41'],
    ['Figure 22', 'ROC Curve', '42'],
    ['Figure 23', 'Precision / Recall / F1 Analysis', '42'],
    ['Figure 24', 'Model Comparison Chart', '43'],
    ['Figure 25', 'Grad-CAM Heatmaps', '44'],
    ['Figure arch', 'Flutter Clean Architecture', '22'],
    ['Figure uc', 'Use Case Diagram', '23'],
    ['Figure act', 'Application Activity Diagram', '23'],
    ['Figure seq', 'Diagnosis Sequence Diagram', '24'],
    ['Figure sysarch', 'Three-Tier System Architecture', '24'],
  ];
  figures.forEach(([num, title, page]) => {
    c.push(new Paragraph({
      spacing: { after: 70, line: 268 },
      tabStops: [{ type: 'right', position: 9360, leader: 'dot' }],
      children: [
        new TextRun({ text: num + ':  ' + title, size: 20 }),
        new TextRun({ text: '\t' + page, size: 20 })
      ]
    }));
  });
  c.push(pb());
  return c;
}

// ---------- LIST OF TABLES ----------
function listOfTables() {
  const c = [];
  c.push(h1('List of Tables'));
  const tables = [
    ['Table 2.1', 'Common TensorFlow Lite Quantization Strategies', '13'],
    ['Table 2.2', 'Comparison of Representative Prior Works with the Proposed System', '14'],
    ['Table 3.1', 'Analysis of Existing Systems and Their Limitations', '16'],
    ['Table 3.2', 'Non-Functional Requirements with Targets', '18'],
    ['Table 4.1', 'Risk Register and Mitigation Strategies', '21'],
    ['Table 4.2', 'Firestore Diagnoses Collection Schema', '21'],
    ['Table 4.3', 'Application Layers and Responsibilities', '22'],
    ['Table 4.4', 'Primary Use Case Scenarios', '23'],
    ['Table 6.1', 'Class Distribution Across Plant Species', '28'],
    ['Table 6.2', 'Data Augmentation Techniques', '30'],
    ['Table 6.3', 'Stratified Dataset Split', '31'],
    ['Table 7.1', 'EfficientNetB0 Layer Summary', '33'],
    ['Table 7.2', 'Architecture Comparison', '33'],
    ['Table 7.3', 'Two-Phase Training Configuration', '34'],
    ['Table 7.4', 'Training Hyperparameters', '35'],
    ['Table 7.5', 'Severity Classification Thresholds', '37'],
    ['Table 7.6', 'TFLite Quantization Comparison', '38'],
    ['Table 8.1', 'Training Performance by Phase', '39'],
    ['Table 8.2', 'Overall Test-Set Performance', '40'],
    ['Table 8.3', 'Per-Class Metrics for Ten Representative Classes', '40'],
    ['Table 8.4', 'Full Model Comparison', '43'],
    ['Table 8.5', 'Quantization Results', '43'],
    ['Table 8.6', 'On-Device Inference Latency by Device Tier', '43'],
    ['Table 9.1', 'Application Layers', '45'],
    ['Table 9.2', 'Feature Modules', '46'],
    ['Table 10.1', 'PlantX Versus Prior Work Across Deployability Dimensions', '50'],
    ['Table 11.1', 'Objectives Achievement Summary', '53'],
    ['Table A.1', 'Complete Hyperparameter Configuration', '58'],
    ['Table B.1', 'Deployed TFLite Model Specification', '59'],
    ['Table C.1', 'Development Environment', '59'],
  ];
  tables.forEach(([num, title, page]) => {
    c.push(new Paragraph({
      spacing: { after: 70, line: 268 },
      tabStops: [{ type: 'right', position: 9360, leader: 'dot' }],
      children: [
        new TextRun({ text: num + ':  ' + title, size: 20 }),
        new TextRun({ text: '\t' + page, size: 20 })
      ]
    }));
  });
  c.push(pb());
  return c;
}

// ---------- ACKNOWLEDGEMENTS ----------
function acknowledgements() {
  const c = [];
  c.push(h1('Acknowledgements'));
  c.push(para('First and foremost, we extend our deepest gratitude to our supervisor, Dr. Ahmed Seif Fadel, whose guidance, patience, and technical insight were instrumental at every stage of the PlantX project. His thoughtful feedback during our milestone reviews continually sharpened the direction of our work and elevated the quality of the final outcome.'));
  c.push(para('We are sincerely thankful to Ahram Canadian University and the Faculty of Computer Science and Information Technology for providing the academic environment, resources, and encouragement that made this project possible. We also acknowledge the faculty members whose courses laid the foundation of the knowledge applied throughout this work.'));
  c.push(para('We are grateful to the maintainers of the open-source PlantVillage dataset and to the broader open-source communities behind TensorFlow, Flutter, Firebase, and Cloudinary, whose tools and datasets enabled the realization of PlantX.'));
  c.push(para('Finally, we wish to thank our families and friends for their unwavering support and understanding throughout the demanding period of this graduation project.'));
  c.push(pb());
  return c;
}

// ---------- ABSTRACT ----------
function abstractPage() {
  const c = [];
  c.push(h1('Abstract'));
  c.push(para('Plant diseases are a leading cause of agricultural loss worldwide, yet timely and accurate diagnosis remains inaccessible to many farmers, particularly in regions with limited connectivity and scarce agronomic expertise. This project presents PlantX, an intelligent Android mobile application that performs real-time, offline plant disease detection directly on commodity smartphones using deep learning.'));
  c.push(para('At the core of PlantX is an EfficientNetB0 convolutional neural network trained on the PlantVillage dataset to classify 38 distinct plant-leaf conditions. The model was trained using a two-phase transfer-learning strategy on dual NVIDIA T4 GPUs: a frozen-backbone warm-up phase followed by selective fine-tuning of the top layers. The pipeline incorporates MD5-based duplicate removal, lightweight HSV-based leaf segmentation, and an extensive data-augmentation regimen. On a held-out test set the model achieves 95.6 percent accuracy, an F1-score of 0.955, and an area under the ROC curve of 0.999.'));
  c.push(para('For deployment, the trained model is converted to TensorFlow Lite using Float16 quantization, yielding a compact 17 MB model that performs fully offline on-device inference in approximately 180 milliseconds. The application augments each prediction with a Grad-CAM visual explanation and a color-analysis-based severity estimate categorized as mild, moderate, or severe. PlantX is implemented in Flutter following a clean, feature-first architecture with BLoC state management, and is backed by Firebase Authentication, Cloud Firestore for diagnosis history, and Cloudinary for deduplicated image storage.'));
  c.push(para('PlantX demonstrates that an accurate, explainable, and severity-aware plant disease diagnosis tool can operate entirely offline on mid-range Android hardware, addressing a gap left by prior systems that depend on cloud connectivity or omit interpretability.'));
  c.push(new Paragraph({ spacing: { before: 160, after: 120 },
    children: [new TextRun({ text: 'Keywords: ', bold: true, size: 22 }),
      new TextRun({ text: 'Plant Disease Detection, Deep Learning, EfficientNetB0, Transfer Learning, TensorFlow Lite, On-Device Inference, Grad-CAM, Flutter, Firebase, Precision Agriculture.', size: 22 })] }));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 1: INTRODUCTION ----------
function chapter1() {
  const c = [];
  c.push(h1('Chapter 1: Introduction'));

  c.push(h2('1.1 Overview'));
  c.push(para('Agriculture is the foundation of global food security and the principal livelihood of a large share of the world\'s population. According to the Food and Agriculture Organization of the United Nations, plant pests and diseases destroy an estimated 20 to 40 percent of global crop production each year, inflicting economic losses that exceed USD 220 billion annually. The burden falls hardest on small-holder farmers in developing regions, for whom an undetected or misdiagnosed disease can mean the difference between a successful harvest and economic ruin.'));
  c.push(para('Traditionally, the diagnosis of plant disease has relied on visual inspection by trained agronomists and plant pathologists. Such expertise is scarce, geographically concentrated, and costly, leaving most rural farmers without timely access to reliable advice. The delay between the appearance of symptoms and the application of an appropriate remedy frequently allows a localized infection to escalate into a field-wide epidemic, magnifying both yield loss and the indiscriminate use of agrochemicals.'));
  c.push(para('The widespread adoption of smartphones, even across low-income regions, presents a remarkable opportunity to democratize agricultural expertise. Modern handsets combine high-resolution cameras with increasingly capable processors, enabling sophisticated artificial-intelligence inference to run directly on the device. When paired with advances in deep convolutional neural networks for image classification, this trend makes it feasible to place an automated, expert-level plant pathologist in the pocket of every farmer.'));
  c.push(para('PlantX is conceived within this context as a mobile-first, deep-learning-driven diagnostic tool. It uses a compact yet accurate convolutional neural network to identify plant diseases from a single leaf photograph, providing not only a classification but also an interpretable visual explanation and an estimate of disease severity, all while operating entirely offline on commodity Android hardware. The purpose of PlantX is to deliver fast, trustworthy, and actionable plant disease diagnosis to the farmers who need it most, independent of network availability.'));

  c.push(h2('1.2 Motivation'));
  c.push(para('Although numerous research efforts report impressive accuracy for plant disease classification under controlled laboratory conditions, translating these results into a tool genuinely useful in the field remains incomplete. PlantX is motivated by a set of recurring limitations in existing approaches, each of which the project directly addresses:'));
  ['Connectivity dependence: many published systems offload inference to cloud servers, rendering them unusable in the rural areas where agricultural advice is most needed and network coverage is least reliable. PlantX performs all inference on-device.',
   'Lack of explainability: black-box classifiers output a label and a confidence score without revealing which leaf regions informed the decision, undermining user trust. PlantX integrates Grad-CAM visual explanations.',
   'Absence of severity estimation: a binary healthy-versus-diseased verdict provides insufficient guidance; farmers need to know how advanced an infection is in order to prioritize intervention. PlantX estimates severity from color analysis.',
   'Background fragility: models trained on uniform laboratory backgrounds often fail on cluttered field photographs. PlantX applies an HSV-based segmentation stage to suppress background noise.',
   'Computational inefficiency: heavyweight architectures such as VGG or large ResNet variants are impractical on-device. PlantX adopts the compact EfficientNetB0 backbone with Float16 quantization.',
   'Fragmented capability: no prior single tool simultaneously combines offline inference, explainability, and severity awareness in one application. PlantX unifies these features.'].forEach(t => c.push(numbered(t)));

  c.push(h2('1.3 Objectives'));
  c.push(para('The principal objectives of the PlantX project, reflecting only those capabilities that have been implemented and validated, are enumerated below:'));
  ['Develop a deep-learning model capable of classifying 38 distinct plant-leaf conditions at a test accuracy exceeding 90 percent.',
   'Adopt the EfficientNetB0 architecture and a two-phase transfer-learning strategy to maximize accuracy while minimizing model size and inference latency.',
   'Convert the trained model to TensorFlow Lite using Float16 quantization to enable fully offline, on-device inference on mid-range Android hardware.',
   'Integrate Grad-CAM-based visual explainability so that users can observe the leaf regions that most influenced each prediction.',
   'Implement a color-analysis-based severity estimation module that classifies detected infections as mild, moderate, or severe.',
   'Apply an HSV-based leaf segmentation preprocessing stage to suppress background noise prior to classification.',
   'Deliver a polished Flutter Android application supporting authentication, camera and gallery capture, and diagnosis history, restricting the user-facing output to the apple, potato, and tomato crop types.',
   'Persist diagnosis records in Cloud Firestore and store associated imagery in Cloudinary with MD5-based deduplication.'].forEach(t => c.push(numbered(t)));

  c.push(h2('1.4 Scope'));
  c.push(para('The scope of this project is deliberately bounded to ensure a deliverable, high-quality outcome within the constraints of an undergraduate graduation timeline. PlantX targets the Android platform exclusively, built with Flutter 3.x. The underlying classification model recognizes 38 classes from the PlantVillage dataset; within the application, the user-facing diagnosis is filtered to three commercially important crop species, namely apple, potato, and tomato, together with their associated healthy and diseased states. Inference is performed offline and on-device.'));
  c.push(para('The following capabilities are explicitly outside the present scope and are not implemented: video-based or continuous real-time diagnosis, iOS and web client applications, cloud-side inference, weather-based care planning, community exchange features, Internet-of-Things sensor integration, and growth monitoring. These exclusions are revisited as candidate directions in the future-work discussion of Chapter 10.'));

  c.push(h2('1.5 General Constraints'));
  c.push(para('The design and implementation of PlantX were shaped by several real-world constraints inherent to mobile, on-device machine learning for agriculture:'));
  ['Hardware diversity: the application must run acceptably across a wide range of Android devices, from low-end to high-end, with varying CPU and memory capacities.',
   'Camera quality variation: input images originate from heterogeneous device cameras under uncontrolled lighting, introducing noise, blur, and color inconsistency.',
   'Model size limit: the deployed model must remain compact (under 30 MB) to keep the application download lightweight and memory footprint manageable.',
   'Optional connectivity: core diagnosis must function without an Internet connection, with cloud services used only for non-essential persistence and image backup.',
   'Battery and thermal limits: inference must be efficient enough to avoid excessive power draw or device heating during repeated use.'].forEach(t => c.push(bullet(t)));

  c.push(h2('1.6 Project Timeline'));
  c.push(...figImg('G', 'Project Gantt Chart', 'gantt_chart_a63463cbaa9447d582f21afaf04b874b (1).png', 614, 300));
  c.push(para('The project was executed across the 2025-2026 academic year in clearly delineated phases, beginning with literature review and requirements analysis, progressing through dataset curation and model experimentation, and culminating in mobile application development, integration, and evaluation. The Gantt chart above visualizes the temporal overlap between workstreams, illustrating how model training and Flutter development proceeded in parallel once the dataset pipeline stabilized.'));
  c.push(para('Milestone reviews with the supervisor were scheduled at the conclusion of each major phase to ensure continuous alignment with the stated objectives. The early phases concentrated on dataset preparation and model training, the middle phases on application development and the integration of the TFLite model into the Flutter client, and the final phases on system testing and the preparation of this documentation.'));

  c.push(h2('1.7 Report Organization'));
  c.push(para('The remainder of this report is organized as follows. Chapter 2 surveys the background and relevant literature. Chapter 3 presents project planning and system analysis, including the feasibility study and requirements. Chapter 4 details the system design through standard UML and database artifacts. Chapter 5 reviews the deep-learning methods most pertinent to the technical approach. Chapter 6 describes the dataset and preprocessing pipeline, and Chapter 7 elaborates the machine-learning methodology. Chapter 8 reports the experimental results and evaluation, and Chapter 9 details the mobile application architecture and implementation. Chapter 10 discusses the findings, limitations, and future work, and Chapter 11 concludes the report. References and appendices follow.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 2: BACKGROUND AND LITERATURE REVIEW ----------
function chapter2() {
  const c = [];
  c.push(h1('Chapter 2: Background and Literature Review'));

  c.push(h2('2.1 Overview'));
  c.push(para('Automated plant disease detection has evolved through three broad eras: handcrafted-feature classical computer vision, the deep-learning revolution catalyzed by large-scale convolutional networks, and the contemporary emphasis on efficient, deployable transfer-learning models. This chapter reviews each era, surveys representative prior works, examines the architectural and deployment foundations on which PlantX builds, and identifies the research gap that motivates the project.'));

  c.push(h2('2.2 Early Computer Vision Approaches'));
  c.push(para('Prior to the deep-learning era, plant disease recognition relied on handcrafted feature extraction followed by conventional classifiers. Texture descriptors such as the Gray-Level Co-occurrence Matrix (GLCM) captured spatial statistics of pixel intensities, while color histograms and shape descriptors complemented the feature vector. These features were typically fed to a Support Vector Machine (SVM) or a k-nearest-neighbor classifier.'));
  c.push(para('Barbedo (2013) provided an influential survey of such methods, reporting accuracies generally in the 70 to 85 percent range. The principal limitations were the laborious manual engineering of features, sensitivity to illumination and background variation, and poor generalization across crop species. These shortcomings ultimately motivated the shift toward representation learning, in which features are learned automatically from data rather than hand-designed.'));

  c.push(h2('2.3 The Deep Learning Breakthrough'));
  c.push(para('The introduction of AlexNet in 2012 demonstrated that deep convolutional neural networks could dramatically outperform handcrafted-feature pipelines on the ImageNet benchmark, igniting widespread adoption of learned representations. VGG (2015) showed that depth, achieved through stacks of small 3x3 convolutions, further improved accuracy at the cost of substantial parameter counts. ResNet (2016) introduced residual connections that alleviated the vanishing-gradient problem, enabling networks of unprecedented depth to be trained reliably. DenseNet later extended this idea with dense connectivity, encouraging feature reuse and improving parameter efficiency.'));
  c.push(para('These architectural advances, combined with the availability of large annotated datasets and GPU acceleration, established convolutional neural networks as the dominant paradigm for image classification, including the domain of plant pathology.'));

  c.push(h2('2.4 Transfer Learning for Plant Pathology'));
  c.push(para('Transfer learning, in which a network pre-trained on ImageNet is adapted to a target task, became the standard approach for plant disease classification given the relative scarcity of labeled agricultural imagery. Mohanty et al. (2016) trained GoogLeNet and AlexNet on the PlantVillage dataset, achieving a striking 99.35 percent accuracy on held-out laboratory images. Critically, however, the same model attained only approximately 31 percent accuracy when evaluated on field-collected images, exposing a profound domain gap between curated laboratory data and real-world conditions.'));
  c.push(para('Ferentinos (2018) extended this line of work with VGG-based models, reporting 99.53 percent accuracy on an augmented PlantVillage corpus. Ramcharan et al. (2017) applied InceptionV3 to field photographs of cassava, attaining 93 percent accuracy and demonstrating the feasibility of mobile deployment, albeit with cloud-assisted inference. Collectively, these studies confirm both the power of transfer learning and the persistent challenge of domain shift that any deployable system must confront.'));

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
  c.push(para('The choice of quantization mode reflects a trade-off between footprint and fidelity; Float16 is frequently preferred when zero accuracy degradation is required, as in the present project, while dynamic-range quantization yields the smallest models at the cost of a slight accuracy reduction.'));

  c.push(h2('2.7 Comparison of Prior Works'));
  c.push(dataTable(['Author / Year', 'Dataset', 'Method', 'Acc (%)', 'Mobile', 'Offline'], [
    ['Mohanty 2016', 'PlantVillage 54K', 'GoogLeNet', '99.35', 'No', 'No'],
    ['Ferentinos 2018', 'PlantVillage + aug', 'VGG', '99.53', 'No', 'No'],
    ['Ramcharan 2017', 'Cassava field', 'InceptionV3', '93.0', 'Yes', 'No'],
    ['Arsenovic 2019', '13-class subset', 'ResNet + VGG', '96.3', 'No', 'No'],
    ['Chen 2020', 'Field images', 'MobileNetV2', '91.5', 'Yes', 'No'],
    ['Brahimi 2017', 'Tomato only', 'CNN', '99.18', 'No', 'No'],
    ['Rangarajan 2018', 'Tomato + Pepper', 'SVM + CNN', '97.49', 'No', 'No'],
    ['PlantX (Ours)', 'PlantVillage 38cls', 'EfficientNetB0', '95.6', 'Yes', 'Yes']
  ]));
  c.push(caption('Table 2.2: Comparison of representative prior works with the proposed system.'));
  c.push(para('The comparison reveals that while several prior works report higher raw laboratory accuracy, none simultaneously deliver mobile deployment and fully offline operation. PlantX occupies a distinctive position by prioritizing deployability and practical utility alongside competitive accuracy, accepting a modest accuracy concession in exchange for genuine field readiness.'));

  c.push(h2('2.8 Research Gap'));
  c.push(para('Synthesizing the surveyed literature, a clear gap emerges: no existing work combines all of the following properties in a single system - mobile deployment, fully offline inference, visual explainability, quantitative severity estimation, and actionable treatment recommendations. Prior systems address subsets of these requirements but invariably omit one or more. PlantX is designed expressly to close this gap, integrating each of these capabilities into a coherent, field-oriented application.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 3: PLANNING AND ANALYSIS ----------
function chapter3() {
  const c = [];
  c.push(h1('Chapter 3: Planning and Analysis'));

  c.push(h2('3.1 Planning'));
  c.push(h3('3.1.1 Feasibility Study'));
  c.push(para('A feasibility study was conducted at the outset of the project across three dimensions to confirm that PlantX could be realistically delivered within the available time, budget, and skill constraints.'));
  c.push(para('Technical feasibility: the technical foundations of PlantX are mature and well supported. EfficientNetB0 is a proven, openly available architecture; TensorFlow and Keras provide a robust training ecosystem; TensorFlow Lite enables reliable on-device inference on Android; and Flutter offers a productive cross-platform UI framework. The PlantVillage dataset supplies sufficient labeled imagery for supervised training. The team possessed the necessary competencies in Python, deep learning, and Dart, confirming the project is technically feasible.'));
  c.push(para('Economic feasibility: PlantX was developed at negligible direct cost. Model training was performed on the free Kaggle platform with dual T4 GPUs, eliminating cloud compute expenditure. The backend relies on the generous free tiers of Firebase and Cloudinary, and all development frameworks are open source. The only requirement is commodity Android hardware for testing, making the project economically feasible for an undergraduate team.'));
  c.push(para('Operational feasibility: the operational target of PlantX is to provide farmers and agricultural users with a simple, fast, offline diagnosis tool. Because the core functionality runs entirely on-device, the application remains operable in low-connectivity rural settings, which is precisely the operational environment in which it is most needed. The minimal interface and few-tap diagnosis workflow ensure that users with limited technical literacy can operate the system effectively, confirming operational feasibility.'));

  c.push(h3('3.1.2 Project Timeline'));
  c.push(para('The project timeline, visualized in the Gantt chart presented in Chapter 1 (Figure G), was organized into six sequential yet partially overlapping phases. The Dataset Preparation phase covered acquisition, deduplication, segmentation, and splitting of the PlantVillage corpus. The Model Training phase encompassed architecture selection and the two-phase transfer-learning regimen. The Application Development phase delivered the Flutter client and its feature modules. The Integration phase embedded the TFLite model and connected the Firebase and Cloudinary backends. The Testing phase validated accuracy, latency, and usability, and the Documentation phase produced this report. Parallelism between model training and application development, enabled once the dataset pipeline stabilized, was the principal mechanism for meeting the academic-year deadline.'));

  c.push(h2('3.2 Analysis of Existing Systems and Limitations'));
  c.push(para('Several commercial and academic systems address plant disease identification, but each exhibits limitations that PlantX is designed to overcome.'));
  c.push(dataTable(['Existing System', 'Strength', 'Key Limitation'], [
    ['Plantix', 'Large disease library, community', 'Requires Internet; no on-device offline mode'],
    ['PlantDisease.net', 'Web-based reference resource', 'No mobile application; manual lookup'],
    ['Google Lens', 'General visual recognition', 'No treatment recommendations; not crop-specialized']
  ], [2600, 3380, 3380]));
  c.push(caption('Table 3.1: Analysis of existing systems and their limitations.'));
  c.push(para('Plantix offers a comprehensive disease library and an active user community but depends on cloud connectivity, making it unreliable in the rural areas where it is most needed. Web-based references such as PlantDisease.net provide authoritative information but lack any mobile application and require the user to manually identify the disease before searching. Google Lens performs general-purpose visual recognition yet is not specialized for crops and offers no severity assessment or treatment guidance. PlantX targets exactly these gaps with an offline, crop-focused, severity-aware, and explainable diagnosis.'));

  c.push(h2('3.3 Need for New System'));
  c.push(para('The analysis of existing systems establishes a clear need for a new system that unifies the capabilities scattered across current tools. Farmers require a single application that works without connectivity, delivers crop-specific diagnoses, explains its reasoning to build trust, and quantifies the severity of an infection so that intervention can be prioritized. No existing system satisfies all of these requirements simultaneously. PlantX fulfills this need by combining offline EfficientNetB0 inference, Grad-CAM explainability, color-based severity estimation, and a streamlined Flutter interface into one cohesive tool tailored to the realities of field agriculture.'));

  c.push(h2('3.4 Analysis of New System'));
  c.push(h3('3.4.1 User Requirements'));
  c.push(para('From the perspective of the end user, PlantX must allow secure account creation and login, enable capturing or selecting a leaf photograph, return a fast and accurate diagnosis without requiring an Internet connection, present the result in an understandable and trustworthy manner with an indication of disease severity, and maintain a browsable history of past diagnoses for later reference.'));

  c.push(h3('3.4.2 System Requirements'));
  c.push(para('On the system side, PlantX must bundle the TFLite model and label assets within the application, perform on-device inference within a responsive latency budget, integrate with Firebase for authentication and Firestore persistence, integrate with Cloudinary for deduplicated image storage, and operate on Android devices running API level 24 (Android 7.0) or higher.'));

  c.push(h3('3.4.3 Functional Requirements'));
  c.push(para('The functional requirements of PlantX, restricted strictly to implemented features, are as follows:'));
  ['Authentication: secure registration, login, and password reset via Firebase Authentication using email and password.',
   'Image capture: acquisition of a leaf image from the device camera or selection from the gallery.',
   'On-device inference: offline classification of the captured image using the bundled TFLite EfficientNetB0 model.',
   '38-class output: production of class probabilities over the 38 PlantVillage classes, filtered to the selected plant type for the user-facing result.',
   'Grad-CAM explainability: display of a heatmap highlighting the leaf regions most influential to the prediction.',
   'Severity estimation: classification of the detected infection as mild, moderate, or severe via color analysis.',
   'Diagnosis history: persistence and chronological browsing of past diagnoses in Cloud Firestore.',
   'Cloudinary upload: durable storage of diagnosis imagery with MD5-based deduplication.'].forEach(t => c.push(numbered(t)));

  c.push(h3('3.4.4 Non-Functional Requirements'));
  c.push(dataTable(['ID', 'Category', 'Requirement', 'Target'], [
    ['NFR-01', 'Performance', 'Inference latency', '<500ms on mid-range Android'],
    ['NFR-02', 'Accuracy', 'Test accuracy', '>90 percent'],
    ['NFR-03', 'Size', 'TFLite model size', '<30 MB'],
    ['NFR-04', 'Availability', 'Firebase backend uptime', '>99.9 percent'],
    ['NFR-05', 'Security', 'Authentication encryption', 'Firebase managed'],
    ['NFR-06', 'Usability', 'Time to complete a diagnosis', '<15 seconds'],
    ['NFR-07', 'Compatibility', 'Minimum Android version', 'Android 7.0 (API 24)'],
    ['NFR-08', 'Reliability', 'Application crash rate', '<0.1 percent of sessions'],
    ['NFR-09', 'Offline', 'Core inference works offline', 'Yes'],
    ['NFR-10', 'Privacy', 'Images uploaded only on consent', 'Cloudinary opt-in']
  ]));
  c.push(caption('Table 3.2: Non-functional requirements with targets.'));
  c.push(para('These non-functional requirements collectively define the quality attributes that the system must satisfy beyond its functional behavior. Performance, size, and offline operation jointly guarantee that the application remains usable on entry-level hardware without connectivity, while accuracy and reliability targets ensure that the diagnoses are dependable enough to inform real agricultural decisions.'));

  c.push(h2('3.5 Advantages of New System'));
  ['Fully offline core diagnosis, ensuring availability in low-connectivity rural environments.',
   'Competitive 95.6 percent accuracy from a compact 17 MB model suitable for mid-range devices.',
   'Built-in explainability through Grad-CAM heatmaps that build user trust.',
   'Actionable severity estimation that helps prioritize intervention.',
   'Crop-focused diagnosis for apple, potato, and tomato within a clean, low-friction interface.',
   'Durable, deduplicated cloud storage of diagnosis history for later reference.'].forEach(t => c.push(bullet(t)));

  c.push(h2('3.6 User Characteristics'));
  c.push(para('PlantX is designed for three primary user groups. Farmers constitute the core audience: they require a fast, simple, and reliable tool that works in the field without connectivity and without demanding technical expertise. Agricultural students represent a secondary group who benefit from the explainability features, using Grad-CAM overlays and severity estimates as a learning aid to understand disease symptomatology. Researchers form a third group, interested in the model accuracy, the explainability of its decisions, and the system as a reference implementation of offline, on-device plant pathology. The interface is deliberately minimal to accommodate the lowest level of technical literacy among these groups while still surfacing the richer information valued by the more expert users.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 4: SYSTEM DESIGN ----------
function chapter4() {
  const c = [];
  c.push(h1('Chapter 4: System Design'));

  c.push(h2('4.1 Design Constraints'));
  c.push(para('The system design of PlantX was governed by a set of constraints arising from its mobile, on-device nature. The application must run on diverse mobile hardware spanning low-end to high-end Android devices, so the design favors a compact model and an efficient inference path. The deployed model must remain under 30 MB to keep the download lightweight and memory usage modest. Offline capability is a hard constraint: the core diagnosis must function without any network connection, which dictates that the model and all label assets be bundled within the application package. Finally, the application must support Android API level 24 (Android 7.0) and above to reach the broad installed base of older devices common in the target market.'));

  c.push(h2('4.2 Assumptions and Dependencies'));
  c.push(para('The design rests on several assumptions and external dependencies. It is assumed that Firebase services for authentication and Firestore persistence are available when the user has connectivity, and that Cloudinary is reachable for image storage; however, the absence of these services degrades gracefully without blocking the core offline diagnosis. The design further assumes that the device possesses a functioning camera or accessible photo gallery for image acquisition, and that the captured leaf occupies a reasonable portion of the frame for the segmentation and classification stages to operate effectively. The application depends on the Flutter framework, the TensorFlow Lite runtime, and the Dart package ecosystem for its implementation.'));

  c.push(h2('4.3 Risks and Risk Management'));
  c.push(dataTable(['Risk', 'Likelihood', 'Impact', 'Mitigation'], [
    ['Domain gap reduces field accuracy', 'High', 'High', 'Confidence thresholding; future field fine-tuning'],
    ['Model too large for low-end devices', 'Medium', 'High', 'Float16 quantization to 17 MB'],
    ['Poor image quality from device cameras', 'High', 'Medium', 'HSV segmentation; recapture prompt on low confidence'],
    ['Firebase or Cloudinary outage', 'Low', 'Medium', 'Offline-first design; core works without cloud'],
    ['Visually similar diseases confused', 'Medium', 'Medium', 'Top-k output; Grad-CAM for verification'],
    ['Scope creep beyond timeline', 'Medium', 'High', 'Strict feature scope; milestone reviews']
  ], [2900, 1500, 1300, 3660]));
  c.push(caption('Table 4.1: Risk register and mitigation strategies.'));
  c.push(para('The risk register identifies the principal threats to the project and the measures adopted to contain them. The most significant technical risk, the domain gap between laboratory and field imagery, is partially mitigated by confidence thresholding that flags uncertain predictions, with field fine-tuning deferred to future work. Deployment and reliability risks are addressed through aggressive quantization and an offline-first architecture that keeps the core diagnosis independent of cloud availability.'));

  c.push(h2('4.4 Database ERD'));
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
    ['imageMd5', 'string', 'Image fingerprint for dedup'],
    ['gradcamUrl', 'string', 'Heatmap image URL'],
    ['topK', 'array', 'Top-k candidate labels'],
    ['timestamp', 'timestamp', 'Creation time'],
    ['notes', 'string', 'Optional user notes'],
    ['treatment', 'string', 'Recommended remedy']
  ]));
  c.push(caption('Table 4.2: Firestore diagnoses collection schema.'));
  c.push(para('The entity-relationship diagram models the relationship between the user entity and the diagnoses collection in Cloud Firestore. Each authenticated user owns a set of diagnosis documents, linked by the userId field. The schema is denormalized in the NoSQL style, embedding the prediction outcome, severity, image references, and metadata within a single document to enable efficient single-read retrieval of a complete diagnosis record. The imageMd5 field underpins the deduplication strategy by uniquely fingerprinting each uploaded image.'));

  c.push(h2('4.5 Class Diagram and Application Architecture'));
  c.push(...figImg('arch', 'Flutter Clean Architecture', 'flutter_arch.png', 614, 380));
  c.push(dataTable(['Layer', 'Responsibility', 'Technologies'], [
    ['Presentation', 'Screens and widgets', 'Flutter + BLoC'],
    ['Application', 'State management', 'Cubit + BLoC'],
    ['Domain', 'Business logic', 'Use cases + entities'],
    ['Data', 'Data access', 'Repositories + DTOs'],
    ['Infrastructure', 'External services', 'Firebase + Cloudinary + TFLite']
  ]));
  c.push(caption('Table 4.3: Application layers and responsibilities.'));
  c.push(para('The class structure of the application follows a layered clean-architecture organization that isolates concerns and maximizes testability. The presentation layer hosts screens and widgets driven by BLoC and Cubit state managers; the domain layer encapsulates business logic as use cases operating over plain entities; the data layer mediates access through repositories and data-transfer objects; and the infrastructure layer integrates the external Firebase, Cloudinary, and TFLite services. Each layer communicates only with adjacent layers through well-defined interfaces, permitting independent evolution and substitution of implementations.'));

  c.push(h2('4.6 Use Case Diagram'));
  c.push(...figImg('uc', 'Use Case Diagram', 'usecase_diagram.png', 614, 420));
  c.push(dataTable(['Use Case', 'Actor', 'Pre-condition', 'Main Flow', 'Post-condition'], [
    ['Authenticate', 'User', 'App installed', 'Register or log in with credentials', 'Session active'],
    ['Diagnose', 'User', 'Logged in', 'Capture image, select plant, infer', 'Result displayed'],
    ['View History', 'User', 'Diagnoses exist', 'Open history, select record', 'Details shown'],
    ['Share / Upload', 'User', 'Diagnosis done', 'Confirm upload to Cloudinary', 'Image stored'],
    ['Manage Profile', 'User', 'Logged in', 'View and edit profile, log out', 'Profile updated']
  ], [1700, 1400, 1700, 2860, 1700]));
  c.push(caption('Table 4.4: Primary use case scenarios.'));
  c.push(para('The use case diagram captures the interactions between the single primary actor, the user, and the system. Five core scenarios are supported: authenticating to the application, performing a diagnosis, viewing the diagnosis history, sharing or uploading the diagnosis image, and managing the user profile. Each scenario is elaborated in the accompanying table with its preconditions, main flow, and postconditions, providing an unambiguous specification of expected behavior.'));

  c.push(h2('4.7 Activity Diagram'));
  c.push(...figImg('act', 'Application Activity Diagram', 'activity_diagram.png', 500, 600));
  c.push(para('The activity diagram traces the complete user journey through the application as a flow of actions and decisions. Starting from application launch, the flow proceeds through authentication, then to image capture or selection and plant-type choice, followed by the on-device inference activity. A decision node evaluates the prediction confidence: results below the 40 percent threshold branch back to a recapture prompt, while confident results continue to the display of the classification, Grad-CAM overlay, and severity badge, after which the user may optionally persist the diagnosis to Firestore and Cloudinary. This control-flow model clarifies how the system handles the principal alternative path of low-confidence input.'));

  c.push(h2('4.8 Sequence Diagram'));
  c.push(...figImg('seq', 'Diagnosis Sequence Diagram', 'sequence_diagram.png', 614, 430));
  c.push(para('The sequence diagram details the temporal exchange of messages among the collaborating objects during a diagnosis. The user interface dispatches the captured image to the diagnosis BLoC, which preprocesses it and invokes the TFLite interpreter for inference. The interpreter returns the class probabilities, after which the BLoC computes the Grad-CAM overlay and severity estimate. Upon user confirmation, the persistence services are engaged: the image is uploaded to Cloudinary and the resulting record is written to Firestore. The diagram makes explicit the asynchronous orchestration that keeps the interface responsive while inference and network operations proceed in the background.'));

  c.push(h2('4.9 System Architecture'));
  c.push(...figImg('sysarch', 'Three-Tier System Architecture', 'arch_diagram.png', 614, 400));
  c.push(para('PlantX adopts a classic three-tier architecture. The presentation tier comprises the Flutter Android client, responsible for user interaction and, critically, for performing all machine-learning inference locally on the device. The application tier encapsulates the business logic and state management that coordinate diagnosis, explanation, and persistence. The data tier integrates Firebase for authentication and structured Firestore persistence, and Cloudinary for image storage and CDN delivery. This separation of concerns enhances maintainability, permits the independent evolution of each tier, and, by placing inference in the client tier, guarantees that the core diagnostic capability remains available even when the cloud tiers are unreachable.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 5: LITERATURE REVIEW OF DL METHODS ----------
function chapter5() {
  const c = [];
  c.push(h1('Chapter 5: Literature Review of Deep Learning Methods'));

  c.push(h2('5.1 Overview'));
  c.push(para('This chapter focuses specifically on the deep-learning methods and techniques that directly underpin the PlantX technical approach, complementing the broader survey of Chapter 2. It examines convolutional neural networks, transfer learning, efficient architectures, quantization, and explainability methods, establishing the scientific basis for the design decisions made in subsequent chapters.'));

  c.push(h2('5.2 Convolutional Neural Networks'));
  c.push(para('Convolutional neural networks (CNNs) learn hierarchical feature representations directly from pixel data through stacked convolutional, activation, and pooling operations. Early layers capture low-level cues such as edges and textures, while deeper layers compose these into increasingly abstract, task-relevant features. For plant disease detection, this hierarchy enables the automatic discovery of lesion patterns, discoloration, and structural deformations that previously required painstaking manual feature engineering.'));

  c.push(h2('5.3 Transfer Learning'));
  c.push(para('Transfer learning leverages a model pre-trained on a large source dataset, typically ImageNet, as the starting point for a target task with limited labeled data. The pre-trained convolutional backbone already encodes general visual features that transfer effectively to new domains. In plant pathology, where labeled imagery is comparatively scarce, transfer learning has consistently outperformed training from scratch, both in final accuracy and in convergence speed, which is why it forms the basis of the PlantX training strategy.'));

  c.push(h2('5.4 Efficient Architectures for Mobile'));
  c.push(para('A family of efficient architectures, including MobileNet, ShuffleNet, and EfficientNet, was developed expressly to deliver strong accuracy under tight computational budgets. These designs rely on depthwise-separable convolutions, inverted residual bottlenecks, and channel attention to reduce parameter counts and floating-point operations without sacrificing representational power. EfficientNetB0, with its principled compound scaling and squeeze-and-excitation blocks, represents a particularly favorable point on the accuracy-efficiency frontier and is therefore the backbone of choice for PlantX.'));

  c.push(h2('5.5 Model Quantization'));
  c.push(para('Quantization reduces the numerical precision of network weights and activations to shrink model size and accelerate inference. Float16 quantization halves the precision of weights from 32 to 16 bits with negligible accuracy impact, while dynamic-range and full-integer quantization push compression further at some risk to fidelity. For mobile deployment, quantization is essential to fit within storage and memory budgets, and the choice of regime is a deliberate trade-off between footprint and accuracy.'));

  c.push(h2('5.6 Explainability Methods'));
  c.push(para('As deep models are increasingly deployed in consequential domains, explainability has become essential to user trust and validation. Gradient-weighted Class Activation Mapping (Grad-CAM) produces a coarse localization map highlighting the input regions most responsible for a prediction by weighting feature maps with the gradients of the target class. Such visual explanations allow domain experts and end users to verify that a model attends to genuinely symptomatic regions rather than spurious correlations, a property PlantX exploits directly.'));

  c.push(h2('5.7 Data Augmentation and Regularization'));
  c.push(para('Data augmentation synthetically enlarges the effective training distribution through label-preserving transformations such as flips, rotations, and photometric jitter, improving generalization and partially counteracting class imbalance. Complementary regularization techniques, including dropout, label smoothing, and early stopping, further constrain the model from overfitting the training data. PlantX combines all of these techniques, as detailed in Chapters 6 and 7, to obtain a robust classifier.'));

  c.push(h2('5.8 Summary'));
  c.push(para('The methods surveyed in this chapter, namely convolutional feature learning, transfer learning, efficient mobile architectures, quantization, and explainability, collectively constitute the technical toolkit on which PlantX is built. The chapters that follow apply these methods concretely, from dataset preparation through model training to mobile deployment.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 6: DATASET AND PREPROCESSING ----------
function chapter6() {
  const c = [];
  c.push(h1('Chapter 6: Dataset and Preprocessing'));

  c.push(h2('6.1 The PlantVillage Dataset'));
  c.push(para('The PlantVillage dataset is a widely adopted public benchmark comprising 54,306 leaf images organized into 38 classes that span healthy and diseased states across multiple plant species. The imagery was captured under controlled laboratory conditions against uniform backgrounds, yielding high-quality, well-lit photographs that are well suited to supervised training. The dataset was selected for this project because of its scale, class diversity, public availability, and its status as the de facto standard benchmark, facilitating direct comparison with prior work.'));
  c.push(dataTable(['Plant Species', 'Disease Classes', 'Approx. Images'], [
    ['Apple', '4 classes', '3,256+'],
    ['Potato', '3 classes', '2,152+'],
    ['Tomato', '10 classes', '18,162+'],
    ['Others (combined)', '21 classes', '30,736+']
  ]));
  c.push(caption('Table 6.1: Class distribution across plant species.'));
  c.push(...figImg('5', 'Class Distribution Overview', 'dataset_overview.png', 614, 340));
  c.push(para('As the class distribution illustrates, the dataset exhibits considerable class imbalance, with the tomato categories dominating the corpus. This imbalance was mitigated through stratified splitting and data augmentation, and its residual effect was monitored via per-class F1 scores during evaluation. Although the model is trained over all 38 classes, the PlantX application surfaces results only for the apple, potato, and tomato crop types selected by the user.'));

  c.push(h2('6.2 Duplicate Detection'));
  c.push(para('Public datasets frequently contain exact-duplicate images that, if distributed across train and test partitions, inflate apparent performance through data leakage. To eliminate this risk, an MD5 cryptographic hash was computed over the raw bytes of every image, producing a 128-bit fingerprint that uniquely identifies identical files.'));
  c.push(equation('fingerprint = MD5(image_bytes)  ->  128-bit hash'));
  c.push(para('Images sharing an identical fingerprint were treated as duplicates and pruned, retaining only a single representative. This procedure removed 1,243 duplicate images, ensuring the integrity of the subsequent train/validation/test split and preventing the optimistic bias that undetected leakage would otherwise introduce.'));

  c.push(h2('6.3 HSV-Based Leaf Segmentation'));
  c.push(para('To suppress irrelevant background information, a lightweight segmentation stage was applied. Each image was converted from the BGR color space to HSV, which decouples chromatic information (hue and saturation) from luminance (value) and thereby simplifies the isolation of vegetative material. A binary mask was generated by thresholding on saturation greater than 50 and value greater than 40, capturing the characteristically saturated green of healthy and diseased foliage while rejecting the pale, low-saturation background.'));
  c.push(para('The raw mask was refined using morphological operations - an opening followed by a closing, each with a 7x7 structuring element - to remove speckle noise and fill small holes. The resulting clean mask was applied to the original image, retaining only the leaf region for downstream classification.'));
  c.push(...figImg('7', 'HSV Segmentation Samples', 'segmentation_samples.png', 614, 340));
  c.push(para('It is worth noting that a learned segmentation approach based on U2-Net was considered during development. While such a model produces visibly superior masks on complex backgrounds, its large model size, on the order of 170 MB, far exceeds the mobile deployment budget and was therefore deferred as future work in favor of the computationally frugal HSV method actually implemented here.'));

  c.push(h2('6.4 Data Augmentation'));
  c.push(para('To improve generalization and partially counteract class imbalance, a suite of label-preserving augmentations was applied during training.'));
  c.push(dataTable(['Technique', 'Parameter', 'Rationale'], [
    ['Random horizontal flip', 'p = 0.5', 'Leaf orientation invariance'],
    ['Random rotation', '+/- 20 degrees', 'Robustness to capture angle'],
    ['Brightness jitter', '+/- 15 percent', 'Illumination robustness'],
    ['Hue jitter', 'small delta', 'Color-cast robustness'],
    ['Saturation jitter', 'small delta', 'Sensor and lighting variation'],
    ['Gaussian noise', 'low variance', 'Sensor-noise robustness']
  ]));
  c.push(caption('Table 6.2: Data augmentation techniques.'));
  c.push(...figImg('8', 'Augmentation Samples', 'augmentation_samples.png', 614, 360));
  c.push(para('The augmentation examples demonstrate the diversity of transformed samples derived from a single source image, effectively expanding the training distribution without additional labeling effort. The combination of geometric transforms (flip, rotation) and photometric transforms (brightness, hue, saturation, Gaussian noise) targets the two principal sources of variation in real-world capture, namely viewpoint and lighting.'));

  c.push(h2('6.5 Dataset Splitting'));
  c.push(para('Following deduplication, the dataset was partitioned using stratified sampling into training, validation, and test subsets in a 70/15/15 ratio. Stratification preserves the original class proportions within each subset, ensuring that even minority classes are represented in the held-out partitions and that evaluation metrics are not skewed by sampling artifacts.'));
  c.push(dataTable(['Plant Group', 'Train (~70%)', 'Validation (~15%)', 'Test (~15%)'], [
    ['Apple', '2,279', '488', '489'],
    ['Potato', '1,506', '323', '323'],
    ['Tomato', '12,713', '2,724', '2,725'],
    ['Others', '21,516', '4,611', '4,609'],
    ['Total', '38,014', '8,146', '8,146']
  ]));
  c.push(caption('Table 6.3: Stratified dataset split.'));
  c.push(para('The resulting test partition of 8,146 images was held out entirely from training and validation and is the basis for all reported performance metrics, ensuring an unbiased estimate of generalization.'));

  c.push(h2('6.6 The tf.data Input Pipeline'));
  c.push(para('Training throughput was maximized using a tf.data input pipeline. The pipeline maps the decoding, segmentation, and augmentation functions over the file dataset, shuffles with a sufficiently large buffer, rebatches into batches of 32 with drop_remainder set to True, and prefetches to overlap host preprocessing with device computation.'));
  c.push(para('The drop_remainder flag is essential for compatibility with the MirroredStrategy distribution policy used for multi-GPU training, since it guarantees that every batch divides evenly across replicas, preventing the shape mismatches that would otherwise disrupt all-reduce synchronization during gradient aggregation.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 7: METHODOLOGY ----------
function chapter7() {
  const c = [];
  c.push(h1('Chapter 7: Methodology'));

  c.push(h2('7.1 Machine Learning Pipeline'));
  c.push(...figImg('9', 'Machine Learning Pipeline', 'ml_pipeline.png', 614, 260));
  c.push(para('The end-to-end machine-learning pipeline proceeds from raw dataset ingestion through deduplication, segmentation, augmentation, and stratified splitting, into the two-phase training regimen, and finally to TFLite conversion for deployment. Each stage is described in detail in the sections that follow, and together they constitute the reproducible methodology by which the PlantX model was produced.'));

  c.push(h2('7.2 EfficientNetB0 Architecture'));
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
  c.push(caption('Table 7.1: EfficientNetB0 layer summary.'));

  c.push(h2('7.3 Model Selection Rationale'));
  c.push(para('Five candidate architectures were trained under identical conditions and evaluated across accuracy, latency, and size to identify the optimal backbone. The results are summarized below.'));
  c.push(dataTable(['Model', 'Params (M)', 'Test Acc (%)', 'Latency (ms)', 'Size (MB)', 'Selected'], [
    ['EfficientNetB0', '5.3', '95.6', '180', '17', 'Yes'],
    ['MobileNetV2', '3.4', '91.2', '120', '14', 'No'],
    ['ResNet50', '25.6', '92.8', '350', '50', 'No'],
    ['VGG16', '138.0', '90.1', '520', '110', 'No'],
    ['InceptionV3', '23.9', '93.5', '310', '48', 'No']
  ]));
  c.push(caption('Table 7.2: Architecture comparison.'));
  c.push(...figImg('10', 'Model Comparison', 'model_comparison.png', 614, 400));
  c.push(para('MobileNetV2, despite its attractive latency and the smallest footprint, was rejected because its 91.2 percent test accuracy trailed EfficientNetB0 by more than four percentage points, a gap deemed too costly for a diagnostic application where misclassification carries economic consequence.'));
  c.push(para('ResNet50 achieved a respectable 92.8 percent accuracy but its 25.6 million parameters, 50 MB footprint, and 350 ms latency rendered it unattractive for on-device deployment relative to the lighter and more accurate EfficientNetB0. VGG16 was rejected outright: with 138 million parameters, a 110 MB footprint, and the highest latency at 520 ms, it returned the lowest accuracy of the group at 90.1 percent. InceptionV3 offered the second-highest accuracy at 93.5 percent but its 23.9 million parameters and 48 MB size still doubled the EfficientNetB0 footprint while delivering lower accuracy, leaving EfficientNetB0 as the clear, best-balanced choice.'));

  c.push(h2('7.4 Two-Phase Training Strategy'));
  c.push(para('Training proceeded in two distinct phases to balance feature reuse against task-specific adaptation.'));
  c.push(dataTable(['Phase', 'Frozen Layers', 'Trainable Params', 'LR', 'Epochs', 'Val Acc'], [
    ['Phase A', 'All EfficientNetB0', '~130K (head only)', '1e-3', '15', '94.1%'],
    ['Phase B', 'Bottom 206 layers', '~4.1M (top 30 + head)', '1e-5', '10', '95.6%']
  ]));
  c.push(caption('Table 7.3: Two-phase training configuration.'));
  c.push(para('In Phase A the entire pre-trained backbone was frozen and only the newly initialized classification head was trained at a relatively high learning rate of 1e-3. This warm-up stage allows the randomly initialized head to converge to a sensible region of parameter space without disturbing the well-trained ImageNet features, avoiding the catastrophic forgetting that would result from large gradient updates propagating into the backbone.'));
  c.push(para('In Phase B the top 30 layers of the backbone were unfrozen and fine-tuned together with the head at a markedly smaller learning rate of 1e-5. The reduced learning rate ensures that the delicate pre-trained representations are gently adapted to the plant-disease domain rather than destroyed. This selective fine-tuning lifted validation accuracy from 94.1 percent to 95.6 percent, a 1.5 percentage-point gain attributable directly to the second phase.'));

  c.push(h2('7.5 Hyperparameters'));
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
    ['Distribution', 'MirroredStrategy', 'Multi-GPU training']
  ]));
  c.push(caption('Table 7.4: Training hyperparameters.'));

  c.push(h2('7.6 Multi-GPU Training'));
  c.push(para('Training was accelerated using TensorFlow MirroredStrategy across two NVIDIA T4 GPUs on the Kaggle platform. Under this data-parallel scheme, each replica holds a complete copy of the model and processes a distinct shard of every global batch; gradients are synchronized across replicas via all-reduce before each weight update. The drop_remainder=True setting on the input pipeline is mandatory here, as it guarantees uniform batch shapes across replicas and thereby prevents the shape inconsistencies that would otherwise disrupt the all-reduce operation.'));

  c.push(h2('7.7 Grad-CAM Explainability'));
  c.push(para('Gradient-weighted Class Activation Mapping (Grad-CAM) was integrated to render the model interpretable. For a target class c, the importance weight of each feature map k is computed as the global average of the gradients of the class score with respect to that map:'));
  c.push(equation('alpha_k^c = (1/Z) . sum_ij ( d y^c / d A^k_ij )'));
  c.push(equation('L^c_Grad-CAM = ReLU( sum_k alpha_k^c . A^k )'));
  c.push(para('The resulting localization map highlights the leaf regions most responsible for the prediction. The ReLU ensures that only features with a positive influence on the class of interest are visualized.'));
  c.push(...figImg('11', 'Grad-CAM Samples', 'gradcam_samples.png', 614, 380));
  c.push(para('The Grad-CAM overlays confirm that the model attends predominantly to lesioned and discolored leaf regions rather than to background or healthy tissue, lending confidence that the classifier has learned pathologically meaningful features.'));

  c.push(h2('7.8 Severity Estimation'));
  c.push(para('Disease severity is estimated through a color-analysis heuristic applied to the segmented leaf region. Pixels are classified as symptomatic according to color-space rules that capture the visual signatures of disease: yellowing, browning, and necrosis.'));
  c.push(equation('yellow: R>150, G>130, B<80    brown: R>100, G<90, B<80    dark: mean<60'));
  c.push(equation('severity% = min( (yellow + brown + dark) x 100, 100 )'));
  c.push(dataTable(['Severity', 'Threshold', 'Description'], [
    ['Mild', '<10%', 'Early stage, monitor closely'],
    ['Moderate', '10-35%', 'Treatment recommended soon'],
    ['Severe', '>=35%', 'Urgent intervention required']
  ]));
  c.push(caption('Table 7.5: Severity classification thresholds.'));
  c.push(...figImg('12', 'Severity Analysis', 'severity_analysis.png', 614, 300));
  c.push(para('This heuristic provides an interpretable, computationally trivial estimate of infection extent that complements the discrete class prediction with an actionable urgency indicator, mapping the measured proportion of symptomatic pixels onto the mild, moderate, and severe categories.'));

  c.push(h2('7.9 TensorFlow Lite Conversion'));
  c.push(para('The trained Keras model was converted to TensorFlow Lite under three quantization regimes to identify the optimal deployment format.'));
  c.push(dataTable(['Format', 'Size (MB)', 'Latency (ms)', 'Accuracy Drop', 'Deployed'], [
    ['Float32', '43', '210', '0.0%', 'No'],
    ['Dynamic Quant', '12', '155', '-0.3%', 'No'],
    ['Float16', '17', '180', '0.0%', 'Yes']
  ]));
  c.push(caption('Table 7.6: TFLite quantization comparison.'));
  c.push(para('Float16 quantization was selected for deployment because it halved the model size relative to Float32 while incurring zero measurable accuracy loss. Dynamic-range quantization, although smaller and faster, introduced a slight 0.3 percent accuracy reduction deemed unnecessary given the acceptable 17 MB Float16 footprint, which comfortably satisfies the sub-30 MB requirement.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 8: RESULTS AND EVALUATION ----------
function chapter8() {
  const c = [];
  c.push(h1('Chapter 8: Results and Evaluation'));

  c.push(h2('8.1 Experimental Setup'));
  c.push(para('All training and evaluation were conducted on the Kaggle platform using a dual NVIDIA T4 GPU configuration, with TensorFlow 2.14 and Python 3.10. The mobile client was built and tested with Flutter 3.x on physical Android devices. Reported metrics are computed on the held-out test partition of 8,146 images that was isolated from training and validation throughout.'));

  c.push(h2('8.2 Training Performance'));
  c.push(...figImg('19', 'Training Curves', 'training_curves.png', 614, 380));
  c.push(dataTable(['Metric', 'Phase A', 'Phase B'], [
    ['Validation accuracy', '94.1%', '95.6%'],
    ['Validation loss', '0.18', '0.14']
  ]));
  c.push(caption('Table 8.1: Training performance by phase.'));
  c.push(para('The training curves exhibit smooth convergence in both phases with no divergence between training and validation trajectories, indicating that overfitting was successfully controlled by dropout, label smoothing, and early stopping. The discontinuity at the phase boundary reflects the transition to fine-tuning and the accompanying accuracy gain.'));

  c.push(h2('8.3 Overall Results'));
  c.push(dataTable(['Metric', 'Value'], [
    ['Accuracy', '95.6%'],
    ['Precision', '0.957'],
    ['Recall', '0.955'],
    ['F1-score', '0.955'],
    ['AUC', '0.999']
  ]));
  c.push(caption('Table 8.2: Overall test-set performance.'));
  c.push(para('The model attains a balanced precision and recall, yielding an F1-score of 0.955, while the near-perfect AUC of 0.999 confirms excellent separability across the 38 classes.'));

  c.push(h2('8.4 Per-Class F1 Scores'));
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
  c.push(caption('Table 8.3: Per-class metrics for ten representative classes.'));
  c.push(para('Per-class performance is uniformly strong, with healthy categories scoring highest. The lowest-scoring classes correspond to the visually similar tomato blights, consistent with the confusions observed in the confusion matrix.'));

  c.push(h2('8.5 Confusion Matrix'));
  c.push(...figImg('21', 'Confusion Matrix', 'confusion_matrix.png', 560, 520));
  c.push(para('The confusion matrix exhibits pronounced diagonal dominance, confirming that the overwhelming majority of samples are correctly classified. The principal off-diagonal confusions occur between tomato early blight and tomato late blight, and between certain bacterial and fungal spot diseases that share overlapping visual symptomatology even to the human eye.'));

  c.push(h2('8.6 ROC Curve'));
  c.push(...figImg('22', 'ROC Curve', 'roc_curve.png', 560, 440));
  c.push(para('The macro-averaged receiver operating characteristic curve hugs the top-left corner, yielding an area under the curve of 0.999. This indicates that, across virtually all decision thresholds, the model maintains an exceptional true-positive rate against a negligible false-positive rate.'));

  c.push(h2('8.7 Precision, Recall, and F1 Analysis'));
  c.push(...figImg('23', 'Precision / Recall / F1 Analysis', 'precision_recall_f1.png', 614, 380));
  c.push(para('The aggregate precision-recall-F1 analysis reinforces the balanced nature of the classifier, with no systematic bias toward either over-prediction or under-prediction. The tight clustering of the three metrics across classes demonstrates consistent reliability.'));

  c.push(h2('8.8 Model Comparison'));
  c.push(...figImg('24', 'Model Comparison Chart', 'model_comparison.png', 614, 400));
  c.push(dataTable(['Model', 'Test Acc (%)', 'F1', 'Latency (ms)', 'Size (MB)'], [
    ['EfficientNetB0', '95.6', '0.955', '180', '17'],
    ['MobileNetV2', '91.2', '0.908', '120', '14'],
    ['ResNet50', '92.8', '0.925', '350', '50'],
    ['VGG16', '90.1', '0.897', '520', '110'],
    ['InceptionV3', '93.5', '0.932', '310', '48']
  ]));
  c.push(caption('Table 8.4: Full model comparison.'));
  c.push(para('Across every metric of interest, EfficientNetB0 delivers the best accuracy and F1 while maintaining a near-minimal footprint and competitive latency, empirically validating its selection.'));

  c.push(h2('8.9 Quantization and Latency'));
  c.push(dataTable(['Format', 'Size (MB)', 'Latency (ms)', 'Accuracy Drop'], [
    ['Float32', '43', '210', '0.0%'],
    ['Dynamic Quant', '12', '155', '-0.3%'],
    ['Float16', '17', '180', '0.0%']
  ]));
  c.push(caption('Table 8.5: Quantization results.'));
  c.push(dataTable(['Device Tier', 'Latency (ms)', 'Meets NFR-01 (<500ms)'], [
    ['Low-end', '280', 'Yes'],
    ['Mid-range', '180', 'Yes'],
    ['High-end', '120', 'Yes']
  ]));
  c.push(caption('Table 8.6: On-device inference latency by device tier.'));
  c.push(para('Float16 was deployed as the format offering zero accuracy degradation at less than half the baseline size. Across all tested device tiers, the on-device inference latency remains comfortably below the 500 ms requirement, ensuring a responsive user experience even on entry-level hardware.'));

  c.push(h2('8.10 Grad-CAM Visualizations'));
  c.push(...figImg('25', 'Grad-CAM Heatmaps', 'gradcam_samples.png', 614, 380));
  c.push(para('The Grad-CAM heatmaps provide qualitative evidence that the model bases its predictions on genuinely symptomatic regions, consistently localizing attention to lesions, spots, and discolored tissue rather than to spurious background cues, corroborating the strong quantitative results.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 9: MOBILE APPLICATION ----------
function chapter9() {
  const c = [];
  c.push(h1('Chapter 9: Mobile Application'));

  c.push(h2('9.1 Application Architecture'));
  c.push(...figImg('13', 'Flutter Architecture', 'flutter_arch.png', 614, 380));
  c.push(para('The Flutter client follows a layered clean-architecture organization that isolates concerns and maximizes testability. Each layer communicates only with adjacent layers through well-defined interfaces, mirroring the class structure described in Chapter 4.'));
  c.push(dataTable(['Layer', 'Responsibility', 'Technologies'], [
    ['Presentation', 'Screens and widgets', 'Flutter + BLoC'],
    ['Application', 'State management', 'Cubit + BLoC'],
    ['Domain', 'Business logic', 'Use cases + entities'],
    ['Data', 'Data access', 'Repositories + DTOs'],
    ['Infrastructure', 'External services', 'Firebase + Cloudinary + TFLite']
  ]));
  c.push(caption('Table 9.1: Application layers.'));

  c.push(h2('9.2 Feature Modules'));
  c.push(dataTable(['Feature', 'Screens', 'State Manager', 'Key Dependencies'], [
    ['Auth', 'Login, Register, Reset', 'AuthCubit', 'firebase_auth'],
    ['Home', 'Dashboard', 'HomeCubit', 'go_router'],
    ['Diagnosis', 'Capture, Result', 'DiagnosisBloc', 'tflite, image, camera'],
    ['History', 'List, Detail', 'HistoryCubit', 'cloud_firestore'],
    ['Profile', 'Profile, Settings', 'ProfileCubit', 'firebase_auth']
  ]));
  c.push(caption('Table 9.2: Feature modules.'));
  c.push(para('The application is organized in a feature-first manner, with each feature module encapsulating its own screens, state manager, and dependencies. This modular structure keeps the codebase navigable and allows features to be developed and tested in isolation.'));

  c.push(h2('9.3 User Interface Design'));
  c.push(...figImg('14', 'UI Screens Mockup', 'ui_mockup.png', 614, 380));
  c.push(para('The interface adheres to Material Design 3 guidelines with a botanical green theme centered on the primary color #2E7D32, reinforcing the agricultural identity of the application. Navigation is handled declaratively via go_router, providing deep-linkable, type-safe routes. The design prioritizes clarity and minimal cognitive load so that users with limited technical literacy can complete a diagnosis in a few taps.'));

  c.push(h2('9.4 On-Device Inference Pipeline'));
  c.push(para('The on-device diagnosis pipeline transforms a captured image into a classified, explained result through the following steps: (1) load the TFLite model and label assets from the bundle; (2) decode the captured image; (3) resize it to 224x224; (4) populate a Float32List with raw pixel values in the [0,255] range; (5) reshape the buffer to [1,224,224,3]; (6) execute the TFLite interpreter; (7) optionally average the prediction with that of a horizontally flipped copy as a form of test-time augmentation; (8) filter the output to the classes consistent with the user-selected plant type; and (9) apply the 40 percent confidence threshold, flagging low-confidence results as inconclusive.'));
  c.push(...figImg('15', 'Diagnosis Sequence Diagram', 'sequence_diagram.png', 614, 430));
  c.push(para('The sequence diagram traces the message flow among the UI, the diagnosis BLoC, the TFLite interpreter, and the persistence services, clarifying the asynchronous orchestration that keeps the interface responsive during inference.'));

  c.push(h2('9.5 Firebase Integration'));
  c.push(para('Authentication is delegated to Firebase Auth, which manages the registration, login, and password-reset flows and issues session tokens consumed by the rest of the application. Completed diagnoses are persisted to a Firestore diagnoses collection, keyed by the owning user, enabling each user to retrieve a private, chronological history of their past diagnoses.'));
  c.push(...figImg('16', 'Firestore ER Diagram', 'er_diagram.png', 614, 360));
  c.push(para('The entity-relationship diagram, repeated here for the mobile context, shows how each diagnosis document references its owning user and embeds the prediction outcome, severity, and image metadata for efficient single-read retrieval.'));

  c.push(h2('9.6 Cloudinary Integration'));
  c.push(para('Diagnosis imagery is stored in Cloudinary, which provides durable storage, on-the-fly transformations, and global CDN delivery. Prior to upload the client computes an MD5 fingerprint of the image; if a matching fingerprint already exists, the upload is skipped and the existing URL is reused, conserving bandwidth and storage. Only the resulting secure URL is persisted in Firestore, keeping the structured database lightweight.'));

  c.push(h2('9.7 Deployment'));
  c.push(...figImg('17', 'Deployment Architecture', 'deployment_arch.png', 614, 350));
  c.push(para('The deployment architecture situates the Android client at the edge, performing all inference locally, while Firebase and Cloudinary provide cloud-side authentication, persistence, and media delivery. This topology guarantees that the core diagnostic capability remains available even when connectivity is intermittent or absent.'));
  c.push(...figImg('18', 'Application Activity Diagram', 'activity_diagram.png', 500, 600));
  c.push(para('The activity diagram captures the complete user journey from launch through authentication, image capture, inference, result review, and optional persistence, including the branch for low-confidence recapture, completing the picture of the mobile application behavior.'));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 10: DISCUSSION ----------
function chapter10() {
  const c = [];
  c.push(h1('Chapter 10: Discussion'));

  c.push(h2('10.1 Interpretation of Results'));
  c.push(para('The achieved test accuracy of 95.6 percent represents a strong result for a model constrained to a 17 MB on-device footprint. While certain laboratory-only studies report higher raw figures approaching 99 percent, those models are neither deployable on mobile hardware nor evaluated under the deduplication and segmentation rigor applied here. The balanced F1-score of 0.955 confirms that the model neither over- nor under-predicts any class systematically, and the AUC of 0.999 attests to near-perfect class separability. These results must be interpreted in light of the well-documented domain gap; laboratory accuracy is an upper bound on field performance, and realistic field accuracy is expected to be lower pending dedicated field validation.'));

  c.push(h2('10.2 Comparison with Prior Work'));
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
  c.push(caption('Table 10.1: PlantX versus prior work across deployability dimensions.'));
  c.push(para('When the comparison is broadened beyond raw accuracy to include deployability dimensions, PlantX emerges as the only system that simultaneously satisfies mobile deployment, fully offline operation, and visual explainability, directly addressing the research gap identified in Chapter 2.'));

  c.push(h2('10.3 Two-Phase Training Effect'));
  c.push(para('An ablation comparing feature extraction alone (Phase A) against the full two-phase regimen quantifies the benefit of fine-tuning at 1.5 percentage points, raising validation accuracy from 94.1 to 95.6 percent. This gain is non-trivial in a domain where the final few percent often distinguish a usable tool from an unreliable one. The careful use of a reduced learning rate in Phase B was essential to realizing this gain without triggering catastrophic forgetting of the transferable ImageNet features.'));

  c.push(h2('10.4 HSV Segmentation Assessment'));
  c.push(para('In the interest of scientific honesty, the HSV segmentation stage warrants a balanced assessment. On the clean, uniform-background laboratory images that constitute the dataset, it reliably isolates the leaf and contributes a modest accuracy improvement at a small per-image overhead. However, the same threshold-based approach is fragile on complex field backgrounds containing soil, other foliage, or strong shadows, where it can erroneously include or exclude regions. This limitation is the principal motivation for adopting a learned segmentation model such as U2-Net in future work.'));

  c.push(h2('10.5 Limitations'));
  ['Domain gap: laboratory-trained accuracy is not directly transferable to the field, where realistic performance is expected to be lower pending field validation.',
   'Crop coverage: the application surfaces results for only three crop species (apple, potato, tomato), limiting its applicability across the full diversity of regional agriculture.',
   'Platform restriction: the application targets Android exclusively, excluding iOS and web users.',
   'No real-time video: diagnosis operates on single still images rather than a continuous video stream.',
   'Segmentation fragility: the HSV method degrades on complex, cluttered field backgrounds.',
   'Display-only explainability: Grad-CAM heatmaps are precomputed and displayed rather than generated on-device in real time.'].forEach(t => c.push(numbered(t)));

  c.push(h2('10.6 Future Work'));
  ['Integrate a learned U2-Net segmentation model to robustly isolate leaves against complex field backgrounds.',
   'Expand crop and disease coverage well beyond the current three species surfaced in the application.',
   'Port the application to iOS to broaden the addressable user base.',
   'Add real-time video-based continuous diagnosis.',
   'Implement on-device Grad-CAM generation for live explainability.',
   'Fine-tune the model on field-collected imagery to narrow the domain gap.',
   'Integrate an agronomic advisory source delivering region-specific treatment guidance.'].forEach(t => c.push(numbered(t)));
  c.push(pb());
  return c;
}

// ---------- CHAPTER 11: CONCLUSION ----------
function chapter11() {
  const c = [];
  c.push(h1('Chapter 11: Conclusion'));

  c.push(h2('11.1 Summary'));
  c.push(para('This project delivered PlantX, a complete Android application that performs offline, on-device plant disease detection across 38 classes, surfacing results for the apple, potato, and tomato crop types. Built on an EfficientNetB0 backbone trained with a two-phase transfer-learning strategy, the model attains 95.6 percent test accuracy, an F1-score of 0.955, and an AUC of 0.999, while compressing to a 17 MB Float16 TFLite model that infers in approximately 180 ms on mid-range hardware. The application uniquely integrates Grad-CAM explainability and color-based severity estimation within a polished Flutter interface backed by Firebase and Cloudinary.'));

  c.push(h2('11.2 Objectives Achievement'));
  c.push(dataTable(['#', 'Objective', 'Status', 'Evidence'], [
    ['1', '>90% accuracy on 38 classes', 'Achieved', '95.6% test accuracy'],
    ['2', 'EfficientNetB0 two-phase training', 'Achieved', 'Chapter 7.4'],
    ['3', 'Offline TFLite Float16 deployment', 'Achieved', '17 MB model'],
    ['4', 'Grad-CAM explainability', 'Achieved', 'Chapter 7.7'],
    ['5', 'Severity estimation', 'Achieved', 'Chapter 7.8'],
    ['6', 'HSV leaf segmentation', 'Achieved', 'Chapter 6.3'],
    ['7', 'Flutter Android application', 'Achieved', 'Chapter 9'],
    ['8', 'Firestore + Cloudinary persistence', 'Achieved', 'Chapter 9.5-9.6'],
    ['9', 'Sub-500ms inference latency', 'Achieved', '180 ms mid-range'],
    ['10', 'MD5 image deduplication', 'Achieved', 'Chapter 6.2, 9.6']
  ]));
  c.push(caption('Table 11.1: Objectives achievement summary.'));

  c.push(h2('11.3 Scientific Contributions'));
  ['Empirical demonstration that EfficientNetB0 offers the best accuracy-latency-size trade-off among five architectures for offline plant disease classification.',
   'A reproducible two-phase training pipeline quantifying a 1.5-point accuracy gain from selective fine-tuning.',
   'A practical, low-overhead HSV segmentation stage with a candid evaluation of its applicability and limits.',
   'An integrated, deployable system uniquely combining mobile, offline, explainable, and severity-aware diagnosis.'].forEach(t => c.push(numbered(t)));

  c.push(h2('11.4 Practical Impact'));
  c.push(para('By operating entirely offline on commodity Android hardware, PlantX is positioned to serve Egyptian and broader MENA-region farmers who lack reliable connectivity and access to agronomic expertise. Given that Android commands the large majority of the regional smartphone market, the platform choice maximizes reach. By placing rapid, interpretable, severity-aware diagnosis directly in the hands of growers, the application has the potential to reduce crop losses, curb unnecessary pesticide application, and improve livelihoods for resource-constrained farming communities. PlantX thus represents both a complete engineering deliverable and a meaningful step toward democratizing agricultural expertise.'));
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
    'G. Huang, Z. Liu, L. van der Maaten, and K. Q. Weinberger, "Densely connected convolutional networks," in Proc. CVPR, 2017, pp. 4700-4708.',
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
    'D. P. Kingma and J. Ba, "Adam: A method for stochastic optimization," in Proc. ICLR, 2015.'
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
  c.push(h1('Appendices'));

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
  content.push(...coverPage());
  content.push(...committeePage());
  content.push(...ipDeclaration());
  content.push(...antiPlagiarism());
  content.push(...tableOfContents());
  content.push(...listOfFigures());
  content.push(...listOfTables());
  content.push(...acknowledgements());
  content.push(...abstractPage());
  content.push(...chapter1());
  content.push(...chapter2());
  content.push(...chapter3());
  content.push(...chapter4());
  content.push(...chapter5());
  content.push(...chapter6());
  content.push(...chapter7());
  content.push(...chapter8());
  content.push(...chapter9());
  content.push(...chapter10());
  content.push(...chapter11());
  content.push(...references());
  content.push(...appendix());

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
      children: content
    }]
  });

  const buffer = await Packer.toBuffer(doc);
  fs.writeFileSync(OUT, buffer);
  console.log('SUCCESS: wrote ' + OUT + ' (' + buffer.length + ' bytes)');
}

main().catch(e => { console.error('ERROR:', e.message); process.exit(1); });
