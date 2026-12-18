# Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT

> **Nhóm chuyên môn:** Thuế & Kế toán Doanh nghiệp 2026 | **Kho độc lập:** `vbc-official/tax-vat-shared-input-allocation` | **Giấy phép:** MIT

Tính toán tỷ lệ phân bổ thuế GTGT đầu vào dùng chung giữa hoạt động chịu thuế (0%, 5%, 8%, 10%) và không chịu thuế (KCT), lập Phụ lục 01-4A/GTGT hàng kỳ và điều chỉnh quyết toán cuối năm trên 01-4B/GTGT.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp vừa có doanh thu chịu thuế GTGT (0%, 5%, 8%, 10%) vừa có doanh thu không chịu thuế GTGT (phần mềm, giáo dục, y tế, lãi tiền gửi không thuộc trường hợp không phải kê khai...).
- Cuối mỗi kỳ khai thuế tháng/quý cần xác định phần thuế GTGT đầu vào dùng chung được khấu trừ trên chỉ tiêu [25] của 01/GTGT.
- Kỳ kê khai cuối năm (tháng 12 hoặc quý IV) cần tính lại tỷ lệ phân bổ cả năm trên Phụ lục 01-4B/GTGT.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `tax-vat-shared-input-allocation` để thực hiện: Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Thuế GTGT 48/2024/QH15 về nguyên tắc khấu trừ thuế GTGT đầu vào đối với cơ sở kinh doanh có cả hoạt động chịu thuế và không chịu thuế.
- Nghị định 181/2025/NĐ-CP hướng dẫn phương pháp hạch toán riêng và công thức phân bổ theo tỷ lệ doanh thu.
- Mẫu biểu Phụ lục 01-4A/GTGT (bảng phân bổ trong kỳ) và 01-4B/GTGT (bảng điều chỉnh phân bổ cuối năm).

## Quy chuẩn Kỹ thuật Trình bày Văn bản & Hợp đồng Chuẩn Nhà nước (Nghị định 30/2020/NĐ-CP)

Khi soạn thảo hoặc xuất bản in văn bản hành chính, hợp đồng, hồ sơ thủ tục hành chính, bắt buộc tuân thủ **Phụ lục I Nghị định 30/2020/NĐ-CP**:

| Thành phần kỹ thuật | Quy chuẩn bắt buộc |
| :--- | :--- |
| **Khổ giấy** | Khổ **A4 (210 mm x 297 mm)**, mặc định trình bày theo chiều dài (portrait); chỉ xoay ngang (landscape) khi có bảng, biểu rộng không làm phụ lục riêng. |
| **Định lề trang** | Lề trên: **20-25 mm** - Lề dưới: **20-25 mm** - Lề trái: **30-35 mm** - Lề phải: **15-20 mm**. |
| **Phông chữ & Bảng mã** | Phông **Times New Roman**, bảng mã **Unicode (TCVN 6909:2001)**, chữ **màu đen**. |
| **Cỡ chữ nội dung chính** | Cỡ **13 hoặc 14** (kiểu chữ đứng); lùi đầu dòng đoạn 1 cm hoặc 1,27 cm; khoảng cách đoạn tối thiểu 6 pt; giãn dòng đơn đến 1,5 lines. |
| **Đánh số trang** | Đánh bằng **chữ số Ả Rập** (cỡ 13-14, kiểu chữ đứng), **canh giữa lề trên** và **ẩn số trang 1**. |
| **Thể thức đầu trang** | Quốc hiệu (12-13 pt in hoa đậm) & Tiêu ngữ (13-14 pt đậm, gạch chân liền); Tên cơ quan (12-13 pt in hoa đậm, gạch dưới dài 1/3-1/2); Số/ký hiệu (13 pt đứng); Địa danh, ngày tháng năm (13-14 pt nghiêng, ngày < 10 và tháng 1, 2 thêm số 0). |

Mẫu HTML/CSS in A4 chuẩn đã được đính kèm sẵn tại `templates/mau-van-ban-a4-nd30.html`.


## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Doanh thu chịu thuế trong kỳ** | Tổng doanh thu bán ra áp thuế suất 0%, 5%, 8%, 10% (không bao gồm thuế GTGT). |
| **Doanh thu KCT trong kỳ** | Tổng doanh thu không chịu thuế GTGT và doanh thu không phải kê khai tính nộp nhưng được tính vào mẫu số (nếu có theo quy định). |
| **Thuế GTGT đầu vào hạch toán riêng** | Thuế đầu vào dùng riêng cho hoạt động chịu thuế (khấu trừ 100%) và dùng riêng cho KCT (không khấu trừ). |
| **Thuế GTGT đầu vào dùng chung** | Thuế GTGT của chi phí văn phòng, điện nước, thuê nhà, phần mềm quản lý dùng chung cho cả 2 hoạt động. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Doanh thu chịu thuế trong kỳ": "<Tổng doanh thu bán ra áp thuế suất 0%, 5%, 8%, 1>",
  "Doanh thu KCT trong kỳ": "<Tổng doanh thu không chịu thuế GTGT và doanh thu>",
  "Thuế GTGT đầu vào hạch toán riêng": "<Thuế đầu vào dùng riêng cho hoạt động chịu thuế >",
  "Thuế GTGT đầu vào dùng chung": "<Thuế GTGT của chi phí văn phòng, điện nước, thuê>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Tách bạch thuế GTGT đầu vào dùng riêng và dùng chung
  - Phân loại toàn bộ hóa đơn đầu vào thành 3 rổ: (A) Dùng riêng chịu thuế, (B) Dùng riêng KCT, (C) Dùng chung.
  - Hạch toán riêng trên sổ kế toán (mở tiểu khoản TK 13311, 13312, 13313) để không đưa nhầm chi phí dùng riêng vào rổ phân bổ.

### Bước 2: Xác định doanh thu làm căn cứ phân bổ kỳ tháng/quý
  - Tổng hợp doanh thu chịu thuế (gồm 0%, 5%, 8%, 10%) và các khoản doanh thu không phải kê khai tính nộp được phép đưa vào tử số (nếu có theo quy định).
  - Tổng hợp tổng doanh thu bán ra trên tờ khai 01/GTGT làm mẫu số tính tỷ lệ.

### Bước 3: Tính thuế GTGT dùng chung được khấu trừ trên Phụ lục 01-4A/GTGT
  - Tính Tỷ lệ % = Doanh thu chịu thuế / Tổng doanh thu bán ra.
  - Nhân tỷ lệ % với tổng thuế GTGT đầu vào dùng chung để ra số được khấu trừ; phần còn lại tính vào chi phí được trừ TNDN.

### Bước 4: Khai vào chỉ tiêu [25] tờ khai 01/GTGT và hạch toán chi phí
  - Điền tổng số thuế được khấu trừ = Rổ (A) + Phần được khấu trừ của Rổ (C) vào chỉ tiêu [25].
  - Hạch toán phần thuế GTGT không được khấu trừ (Rổ B + phần còn lại của Rổ C) vào chi phí quản lý hoặc giá vốn (Nợ TK 642/632 / Có TK 133).

### Bước 5: Điều chỉnh lại tỷ lệ phân bổ cả năm tại kỳ cuối năm (01-4B/GTGT)
  - Tại kỳ tháng 12 hoặc quý IV, cộng dồn doanh thu và thuế đầu vào dùng chung của cả 12 tháng để tính lại tỷ lệ phân bổ thực tế năm.
  - Kê khai số chênh lệch tăng/giảm vào Phụ lục 01-4B/GTGT và điều chỉnh trực tiếp vào chỉ tiêu [25] kỳ cuối năm.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Tỷ lệ phân bổ (%) = (Doanh thu HHDV chịu thuế GTGT + Doanh thu không phải kê khai, tính nộp thuế GTGT được tính vào tử số) / Tổng doanh thu bán ra.
- Thuế GTGT đầu vào dùng chung được khấu trừ = Tổng thuế GTGT đầu vào dùng chung x Tỷ lệ phân bổ (%).
- Thuế GTGT đầu vào không được khấu trừ được tính vào chi phí được trừ khi xác định thu nhập chịu thuế TNDN (hoặc nguyên giá TSCĐ).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Không mở sổ theo dõi riêng mà gộp toàn bộ thuế đầu vào (kể cả phần dùng riêng cho hoạt động chịu thuế) vào phân bổ gây thiệt hại số thuế được khấu trừ.
- [!] Quên lập Phụ lục 01-4B/GTGT tại kỳ tháng 12 hoặc quý IV để điều chỉnh lại số phân bổ cả năm.
- [!] Nhầm lẫn đưa lãi tiền gửi ngân hàng không kỳ hạn vào mẫu số làm giảm oan tỷ lệ khấu trừ (cần kiểm tra hướng dẫn chi tiết về khoản không phải kê khai tính nộp).

### Checklist đầu ra bắt buộc
- [ ] Bảng phân loại chi tiết hóa đơn đầu vào thành 3 nhóm (chịu thuế, KCT, dùng chung).
- [ ] Phụ lục 01-4A/GTGT hàng tháng/quý và Phụ lục 01-4B/GTGT điều chỉnh cuối năm.
- [ ] Bút toán hạch toán kết chuyển phần thuế GTGT không được khấu trừ vào chi phí hợp lệ.
- [ ] Đối chiếu khớp số thuế được khấu trừ trên 01/GTGT và sổ cái TK 133.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/tax-vat-shared-input-allocation.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\tax-vat-shared-input-allocation` (Windows) hoặc `~/.gemini/config/plugins/tax-vat-shared-input-allocation` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/tax-vat-shared-input-allocation/` vào `.agents/skills/tax-vat-shared-input-allocation` hoặc `.claude/skills/tax-vat-shared-input-allocation`.

### Cấu trúc tệp trong Repository
```text
tax-vat-shared-input-allocation/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/tax-vat-shared-input-allocation/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
├── templates/mau-van-ban-a4-nd30.html  # Mẫu in A4 chuẩn NĐ 30/2020/NĐ-CP
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
