#!/usr/bin/env python3
"""Python runner and input validator for tax-vat-shared-input-allocation."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
