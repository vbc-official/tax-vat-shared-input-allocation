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
  "id": "029",
  "slug": "tax-vat-shared-input-allocation",
  "title": "Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT",
  "description": "Tính toán tỷ lệ phân bổ thuế GTGT đầu vào dùng chung giữa hoạt động chịu thuế (0%, 5%, 8%, 10%) và không chịu thuế (KCT), lập Phụ lục 01-4A/GTGT hàng kỳ và điều chỉnh quyết toán cuối năm trên 01-4B/GTGT.",
  "category": "Thuế & Kế toán Doanh nghiệp 2026",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Doanh thu chịu thuế trong kỳ",
      "detail": "Tổng doanh thu bán ra áp thuế suất 0%, 5%, 8%, 10% (không bao gồm thuế GTGT)."
    },
    {
      "field": "Doanh thu KCT trong kỳ",
      "detail": "Tổng doanh thu không chịu thuế GTGT và doanh thu không phải kê khai tính nộp nhưng được tính vào mẫu số (nếu có theo quy định)."
    },
    {
      "field": "Thuế GTGT đầu vào hạch toán riêng",
      "detail": "Thuế đầu vào dùng riêng cho hoạt động chịu thuế (khấu trừ 100%) và dùng riêng cho KCT (không khấu trừ)."
    },
    {
      "field": "Thuế GTGT đầu vào dùng chung",
      "detail": "Thuế GTGT của chi phí văn phòng, điện nước, thuê nhà, phần mềm quản lý dùng chung cho cả 2 hoạt động."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Tách bạch thuế GTGT đầu vào dùng riêng và dùng chung",
      "actions": [
        "Phân loại toàn bộ hóa đơn đầu vào thành 3 rổ: (A) Dùng riêng chịu thuế, (B) Dùng riêng KCT, (C) Dùng chung.",
        "Hạch toán riêng trên sổ kế toán (mở tiểu khoản TK 13311, 13312, 13313) để không đưa nhầm chi phí dùng riêng vào rổ phân bổ."
      ]
    },
    {
      "stepTitle": "Xác định doanh thu làm căn cứ phân bổ kỳ tháng/quý",
      "actions": [
        "Tổng hợp doanh thu chịu thuế (gồm 0%, 5%, 8%, 10%) và các khoản doanh thu không phải kê khai tính nộp được phép đưa vào tử số (nếu có theo quy định).",
        "Tổng hợp tổng doanh thu bán ra trên tờ khai 01/GTGT làm mẫu số tính tỷ lệ."
      ]
    },
    {
      "stepTitle": "Tính thuế GTGT dùng chung được khấu trừ trên Phụ lục 01-4A/GTGT",
      "actions": [
        "Tính Tỷ lệ % = Doanh thu chịu thuế / Tổng doanh thu bán ra.",
        "Nhân tỷ lệ % với tổng thuế GTGT đầu vào dùng chung để ra số được khấu trừ; phần còn lại tính vào chi phí được trừ TNDN."
      ]
    },
    {
      "stepTitle": "Khai vào chỉ tiêu [25] tờ khai 01/GTGT và hạch toán chi phí",
      "actions": [
        "Điền tổng số thuế được khấu trừ = Rổ (A) + Phần được khấu trừ của Rổ (C) vào chỉ tiêu [25].",
        "Hạch toán phần thuế GTGT không được khấu trừ (Rổ B + phần còn lại của Rổ C) vào chi phí quản lý hoặc giá vốn (Nợ TK 642/632 / Có TK 133)."
      ]
    },
    {
      "stepTitle": "Điều chỉnh lại tỷ lệ phân bổ cả năm tại kỳ cuối năm (01-4B/GTGT)",
      "actions": [
        "Tại kỳ tháng 12 hoặc quý IV, cộng dồn doanh thu và thuế đầu vào dùng chung của cả 12 tháng để tính lại tỷ lệ phân bổ thực tế năm.",
        "Kê khai số chênh lệch tăng/giảm vào Phụ lục 01-4B/GTGT và điều chỉnh trực tiếp vào chỉ tiêu [25] kỳ cuối năm."
      ]
    }
  ],
  "rules": [
    "Tỷ lệ phân bổ (%) = (Doanh thu HHDV chịu thuế GTGT + Doanh thu không phải kê khai, tính nộp thuế GTGT được tính vào tử số) / Tổng doanh thu bán ra.",
    "Thuế GTGT đầu vào dùng chung được khấu trừ = Tổng thuế GTGT đầu vào dùng chung x Tỷ lệ phân bổ (%).",
    "Thuế GTGT đầu vào không được khấu trừ được tính vào chi phí được trừ khi xác định thu nhập chịu thuế TNDN (hoặc nguyên giá TSCĐ)."
  ],
  "pitfalls": [
    "Không mở sổ theo dõi riêng mà gộp toàn bộ thuế đầu vào (kể cả phần dùng riêng cho hoạt động chịu thuế) vào phân bổ gây thiệt hại số thuế được khấu trừ.",
    "Quên lập Phụ lục 01-4B/GTGT tại kỳ tháng 12 hoặc quý IV để điều chỉnh lại số phân bổ cả năm.",
    "Nhầm lẫn đưa lãi tiền gửi ngân hàng không kỳ hạn vào mẫu số làm giảm oan tỷ lệ khấu trừ (cần kiểm tra hướng dẫn chi tiết về khoản không phải kê khai tính nộp)."
  ],
  "checklist": [
    "Bảng phân loại chi tiết hóa đơn đầu vào thành 3 nhóm (chịu thuế, KCT, dùng chung).",
    "Phụ lục 01-4A/GTGT hàng tháng/quý và Phụ lục 01-4B/GTGT điều chỉnh cuối năm.",
    "Bút toán hạch toán kết chuyển phần thuế GTGT không được khấu trừ vào chi phí hợp lệ.",
    "Đối chiếu khớp số thuế được khấu trừ trên 01/GTGT và sổ cái TK 133."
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
