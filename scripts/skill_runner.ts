import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "474",
  "slug": "aia-process-mining-bottleneck-map",
  "title": "Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành",
  "description": "Ứng dụng kỹ thuật Process Mining trên dữ liệu nhật ký sự kiện (Event Log) từ ERP, CRM hoặc hệ thống ticket để vẽ lại luồng thực tế doanh nghiệp đang chạy, đo thời gian chờ từng khâu, phát hiện điểm nghẽn (bottleneck) và vòng lặp làm lại (rework).",
  "category": "AI Agent, Tự động hóa & BI Dữ liệu",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Nhật ký sự kiện (Event Log)",
      "detail": "Bảng lịch sử chuyển trạng thái từ ERP, Jira, Zendesk, WMS hoặc bảng Audit Log."
    },
    {
      "field": "Định nghĩa Quy trình chuẩn (Happy Path)",
      "detail": "Trình tự các bước lý tưởng và cam kết thời gian (SLA) cho toàn quy trình."
    },
    {
      "field": "Thuộc tính phân tích (Case Attributes)",
      "detail": "Chi nhánh, loại sản phẩm, giá trị đơn hàng, mức độ ưu tiên để so sánh hiệu suất giữa các nhóm."
    },
    {
      "field": "Mục tiêu cải tiến",
      "detail": "Rút ngắn Cycle Time, giảm tỷ lệ làm lại hay cân bằng tải giữa các nhân sự."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Chuẩn bị và kiểm tra chất lượng Event Log",
      "actions": [
        "Trích xuất dữ liệu gồm `case_id`, `activity`, `timestamp`, `resource`; sắp xếp theo `case_id` và `timestamp` tăng dần.",
        "Xử lý các lỗi dữ liệu phổ biến: múi giờ không đồng nhất, các bước chỉ ghi ngày mà không ghi giờ (làm sai thứ tự), hoặc các hồ sơ chưa kết thúc (Open Cases) cần tách riêng khi tính Cycle Time."
      ]
    },
    {
      "stepTitle": "Khám phá luồng thực tế và Phân tích biến thể (Variant Analysis)",
      "actions": [
        "Tạo sơ đồ chuyển tiếp giữa các bước (Directly-Follows Graph) để nhìn thấy toàn cảnh các nhánh rẽ thực tế so với quy trình lý thuyết.",
        "Thống kê Top 5-10 biến thể (Variants) chiếm tỷ trọng lớn nhất để phân biệt đâu là luồng chuẩn và đâu là luồng ngoại lệ."
      ]
    },
    {
      "stepTitle": "Đo thời gian chuyển bước và xác định Điểm nghẽn (Bottleneck)",
      "actions": [
        "Tính thời gian trung vị (Median) và phân vị 90 (P90) cho từng cặp chuyển bước `A -> B` để tìm đúng khâu có thời gian chờ lớn nhất.",
        "Phân tách xem chậm do thiếu nhân sự ở khâu duyệt hay do dồn việc vào cuối ngày/cuối tuần."
      ]
    },
    {
      "stepTitle": "Đo lường Vòng lặp làm lại (Rework) và Vi phạm quy trình",
      "actions": [
        "Đếm tỷ lệ hồ sơ bị lặp lại cùng một bước (ví dụ: `Bổ sung hồ sơ -> Duyệt -> Trả lại bổ sung`) hoặc nhảy cóc bỏ qua bước kiểm soát bắt buộc.",
        "Phân tích mối liên hệ giữa Rework với loại hồ sơ/chi nhánh để tìm nguyên nhân gốc rễ (thường do nhập thiếu thông tin ngay từ bước đầu)."
      ]
    },
    {
      "stepTitle": "Đề xuất phương án tháo gỡ nút thắt và tính ROI tự động hóa",
      "actions": [
        "Đề xuất giải pháp tập trung vào 1-2 nút thắt lớn nhất (ví dụ: thêm form kiểm tra bắt buộc ở bước 1 để cắt giảm 40% vòng lặp trả hồ sơ).",
        "Ước lượng số giờ công hoặc số ngày Cycle Time tiết kiệm được sau cải tiến để làm cơ sở ưu tiên dự án."
      ]
    }
  ],
  "rules": [
    "Cycle Time = Timestamp(End_Activity) - Timestamp(Start_Activity) tính trên các Case đã hoàn thành (Closed Cases).",
    "Rework Rate (%) = (Số Case có ít nhất 1 Activity lặp lại >= 2 lần / Tổng số Case) * 100.",
    "Quy tắc dùng Trung vị (Median) & P90: Luôn dùng Median và P90 thay cho giá trị trung bình (Mean) khi đo thời gian quy trình vì một vài hồ sơ bị treo nhiều tháng sẽ làm méo số trung bình."
  ],
  "pitfalls": [
    "Tính cả các hồ sơ đang chạy dở (chưa kết thúc) vào công thức Cycle Time làm thời gian trung bình bị sai lệch.",
    "Chỉ nhìn vào số trung bình (Mean) mà bỏ qua phân vị P90 khiến không thấy được nhóm 10% hồ sơ bị kẹt cực lâu làm khách hàng phàn nàn.",
    "Thấy một bước tốn thời gian nhưng không kiểm tra xem bước đó có phải là điểm nghẽn thật sự hay chỉ đang chờ bước khác."
  ],
  "checklist": [
    "Bộ Event Log đã làm sạch và chuẩn hóa (`case_id`, `activity`, `timestamp`, `resource`).",
    "Bản đồ luồng quy trình thực tế (Directly-Follows Graph) & Top biến thể phổ biến.",
    "Bảng xếp hạng điểm nghẽn theo Median/P90 thời gian chuyển bước và tỷ lệ Rework.",
    "Kế hoạch tháo gỡ nút thắt ưu tiên kèm ước lượng tác động lên Cycle Time."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
