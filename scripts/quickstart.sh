#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="029"
SKILL_SLUG="tax-vat-shared-input-allocation"
REPO_URL="https://github.com/vbc-official/tax-vat-shared-input-allocation.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Doanh thu chịu thuế trong kỳ" "Tổng doanh thu bán ra áp thuế suất 0%, 5%, 8%, 10% (không bao gồm thuế GTGT)."
  printf '  - %s: %s\n' "Doanh thu KCT trong kỳ" "Tổng doanh thu không chịu thuế GTGT và doanh thu không phải kê khai tính nộp nhưng được tính vào mẫu số (nếu có theo quy định)."
  printf '  - %s: %s\n' "Thuế GTGT đầu vào hạch toán riêng" "Thuế đầu vào dùng riêng cho hoạt động chịu thuế (khấu trừ 100%) và dùng riêng cho KCT (không khấu trừ)."
  printf '  - %s: %s\n' "Thuế GTGT đầu vào dùng chung" "Thuế GTGT của chi phí văn phòng, điện nước, thuê nhà, phần mềm quản lý dùng chung cho cả 2 hoạt động."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng phân loại chi tiết hóa đơn đầu vào thành 3 nhóm (chịu thuế, KCT, dùng chung)."
  printf '%s\n' "2. [ ] Phụ lục 01-4A/GTGT hàng tháng/quý và Phụ lục 01-4B/GTGT điều chỉnh cuối năm."
  printf '%s\n' "3. [ ] Bút toán hạch toán kết chuyển phần thuế GTGT không được khấu trừ vào chi phí hợp lệ."
  printf '%s\n' "4. [ ] Đối chiếu khớp số thuế được khấu trừ trên 01/GTGT và sổ cái TK 133."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Tách bạch thuế GTGT đầu vào dùng riêng và dùng chung"
  printf '   - %s\n' "Phân loại toàn bộ hóa đơn đầu vào thành 3 rổ: (A) Dùng riêng chịu thuế, (B) Dùng riêng KCT, (C) Dùng chung."
  printf '   - %s\n' "Hạch toán riêng trên sổ kế toán (mở tiểu khoản TK 13311, 13312, 13313) để không đưa nhầm chi phí dùng riêng vào rổ phân bổ."
  printf '%s\n' "2. Xác định doanh thu làm căn cứ phân bổ kỳ tháng/quý"
  printf '   - %s\n' "Tổng hợp doanh thu chịu thuế (gồm 0%, 5%, 8%, 10%) và các khoản doanh thu không phải kê khai tính nộp được phép đưa vào tử số (nếu có theo quy định)."
  printf '   - %s\n' "Tổng hợp tổng doanh thu bán ra trên tờ khai 01/GTGT làm mẫu số tính tỷ lệ."
  printf '%s\n' "3. Tính thuế GTGT dùng chung được khấu trừ trên Phụ lục 01-4A/GTGT"
  printf '   - %s\n' "Tính Tỷ lệ % = Doanh thu chịu thuế / Tổng doanh thu bán ra."
  printf '   - %s\n' "Nhân tỷ lệ % với tổng thuế GTGT đầu vào dùng chung để ra số được khấu trừ; phần còn lại tính vào chi phí được trừ TNDN."
  printf '%s\n' "4. Khai vào chỉ tiêu [25] tờ khai 01/GTGT và hạch toán chi phí"
  printf '   - %s\n' "Điền tổng số thuế được khấu trừ = Rổ (A) + Phần được khấu trừ của Rổ (C) vào chỉ tiêu [25]."
  printf '   - %s\n' "Hạch toán phần thuế GTGT không được khấu trừ (Rổ B + phần còn lại của Rổ C) vào chi phí quản lý hoặc giá vốn (Nợ TK 642/632 / Có TK 133)."
  printf '%s\n' "5. Điều chỉnh lại tỷ lệ phân bổ cả năm tại kỳ cuối năm (01-4B/GTGT)"
  printf '   - %s\n' "Tại kỳ tháng 12 hoặc quý IV, cộng dồn doanh thu và thuế đầu vào dùng chung của cả 12 tháng để tính lại tỷ lệ phân bổ thực tế năm."
  printf '   - %s\n' "Kê khai số chênh lệch tăng/giảm vào Phụ lục 01-4B/GTGT và điều chỉnh trực tiếp vào chỉ tiêu [25] kỳ cuối năm."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Tỷ lệ phân bổ (%) = (Doanh thu HHDV chịu thuế GTGT + Doanh thu không phải kê khai, tính nộp thuế GTGT được tính vào tử số) / Tổng doanh thu bán ra."
  printf '  * %s\n' "Thuế GTGT đầu vào dùng chung được khấu trừ = Tổng thuế GTGT đầu vào dùng chung x Tỷ lệ phân bổ (%)."
  printf '  * %s\n' "Thuế GTGT đầu vào không được khấu trừ được tính vào chi phí được trừ khi xác định thu nhập chịu thuế TNDN (hoặc nguyên giá TSCĐ)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
