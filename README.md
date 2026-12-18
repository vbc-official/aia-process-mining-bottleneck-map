# Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành

> **Nhóm chuyên môn:** AI Agent, Tự động hóa & BI Dữ liệu | **Kho độc lập:** `vbc-official/aia-process-mining-bottleneck-map` | **Giấy phép:** MIT

Ứng dụng kỹ thuật Process Mining trên dữ liệu nhật ký sự kiện (Event Log) từ ERP, CRM hoặc hệ thống ticket để vẽ lại luồng thực tế doanh nghiệp đang chạy, đo thời gian chờ từng khâu, phát hiện điểm nghẽn (bottleneck) và vòng lặp làm lại (rework).

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Ban lãnh đạo biết quy trình duyệt chi, xử lý đơn hàng hoặc giải quyết ticket mất nhiều ngày nhưng các phòng ban lại đổ lỗi cho nhau không biết khâu nào chậm nhất.
- Quy trình trên giấy tờ (SOP) vẽ một đường thẳng nhưng thực tế nhân viên chạy vòng vèo, trả hồ sơ qua lại nhiều lần gây lãng phí công sức.
- Doanh nghiệp muốn chọn đúng khâu nghẽn cổ chai nhất để ưu tiên đầu tư tự động hóa (ROI cao nhất) thay vì tự động hóa dàn trải.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `aia-process-mining-bottleneck-map` để thực hiện: Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Chuẩn dữ liệu Process Mining: Event Log tối thiểu 3 cột bắt buộc: `case_id` (Mã hồ sơ/đơn hàng), `activity` (Tên bước/trạng thái) và `timestamp` (Thời điểm xảy ra chính xác đến giây), kèm `resource` (Người/Bộ phận xử lý).
- Phương pháp đo hiệu suất quy trình: Cycle Time (Tổng thời gian từ đầu đến cuối), Waiting Time vs Processing Time, Variant Analysis và Rework Rate.
- Nguyên tắc Lý thuyết Ràng buộc (Theory of Constraints): tối ưu một bước không phải nút thắt cổ chai sẽ không làm quy trình nhanh hơn.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Nhật ký sự kiện (Event Log)** | Bảng lịch sử chuyển trạng thái từ ERP, Jira, Zendesk, WMS hoặc bảng Audit Log. |
| **Định nghĩa Quy trình chuẩn (Happy Path)** | Trình tự các bước lý tưởng và cam kết thời gian (SLA) cho toàn quy trình. |
| **Thuộc tính phân tích (Case Attributes)** | Chi nhánh, loại sản phẩm, giá trị đơn hàng, mức độ ưu tiên để so sánh hiệu suất giữa các nhóm. |
| **Mục tiêu cải tiến** | Rút ngắn Cycle Time, giảm tỷ lệ làm lại hay cân bằng tải giữa các nhân sự. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Nhật ký sự kiện (Event Log)": "<Bảng lịch sử chuyển trạng thái từ ERP, Jira, Zen>",
  "Định nghĩa Quy trình chuẩn (Happy Path)": "<Trình tự các bước lý tưởng và cam kết thời gian >",
  "Thuộc tính phân tích (Case Attributes)": "<Chi nhánh, loại sản phẩm, giá trị đơn hàng, mức >",
  "Mục tiêu cải tiến": "<Rút ngắn Cycle Time, giảm tỷ lệ làm lại hay cân >"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Chuẩn bị và kiểm tra chất lượng Event Log
  - Trích xuất dữ liệu gồm `case_id`, `activity`, `timestamp`, `resource`; sắp xếp theo `case_id` và `timestamp` tăng dần.
  - Xử lý các lỗi dữ liệu phổ biến: múi giờ không đồng nhất, các bước chỉ ghi ngày mà không ghi giờ (làm sai thứ tự), hoặc các hồ sơ chưa kết thúc (Open Cases) cần tách riêng khi tính Cycle Time.

### Bước 2: Khám phá luồng thực tế và Phân tích biến thể (Variant Analysis)
  - Tạo sơ đồ chuyển tiếp giữa các bước (Directly-Follows Graph) để nhìn thấy toàn cảnh các nhánh rẽ thực tế so với quy trình lý thuyết.
  - Thống kê Top 5-10 biến thể (Variants) chiếm tỷ trọng lớn nhất để phân biệt đâu là luồng chuẩn và đâu là luồng ngoại lệ.

### Bước 3: Đo thời gian chuyển bước và xác định Điểm nghẽn (Bottleneck)
  - Tính thời gian trung vị (Median) và phân vị 90 (P90) cho từng cặp chuyển bước `A -> B` để tìm đúng khâu có thời gian chờ lớn nhất.
  - Phân tách xem chậm do thiếu nhân sự ở khâu duyệt hay do dồn việc vào cuối ngày/cuối tuần.

### Bước 4: Đo lường Vòng lặp làm lại (Rework) và Vi phạm quy trình
  - Đếm tỷ lệ hồ sơ bị lặp lại cùng một bước (ví dụ: `Bổ sung hồ sơ -> Duyệt -> Trả lại bổ sung`) hoặc nhảy cóc bỏ qua bước kiểm soát bắt buộc.
  - Phân tích mối liên hệ giữa Rework với loại hồ sơ/chi nhánh để tìm nguyên nhân gốc rễ (thường do nhập thiếu thông tin ngay từ bước đầu).

### Bước 5: Đề xuất phương án tháo gỡ nút thắt và tính ROI tự động hóa
  - Đề xuất giải pháp tập trung vào 1-2 nút thắt lớn nhất (ví dụ: thêm form kiểm tra bắt buộc ở bước 1 để cắt giảm 40% vòng lặp trả hồ sơ).
  - Ước lượng số giờ công hoặc số ngày Cycle Time tiết kiệm được sau cải tiến để làm cơ sở ưu tiên dự án.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Cycle Time = Timestamp(End_Activity) - Timestamp(Start_Activity) tính trên các Case đã hoàn thành (Closed Cases).
- Rework Rate (%) = (Số Case có ít nhất 1 Activity lặp lại >= 2 lần / Tổng số Case) * 100.
- Quy tắc dùng Trung vị (Median) & P90: Luôn dùng Median và P90 thay cho giá trị trung bình (Mean) khi đo thời gian quy trình vì một vài hồ sơ bị treo nhiều tháng sẽ làm méo số trung bình.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Tính cả các hồ sơ đang chạy dở (chưa kết thúc) vào công thức Cycle Time làm thời gian trung bình bị sai lệch.
- [!] Chỉ nhìn vào số trung bình (Mean) mà bỏ qua phân vị P90 khiến không thấy được nhóm 10% hồ sơ bị kẹt cực lâu làm khách hàng phàn nàn.
- [!] Thấy một bước tốn thời gian nhưng không kiểm tra xem bước đó có phải là điểm nghẽn thật sự hay chỉ đang chờ bước khác.

### Checklist đầu ra bắt buộc
- [ ] Bộ Event Log đã làm sạch và chuẩn hóa (`case_id`, `activity`, `timestamp`, `resource`).
- [ ] Bản đồ luồng quy trình thực tế (Directly-Follows Graph) & Top biến thể phổ biến.
- [ ] Bảng xếp hạng điểm nghẽn theo Median/P90 thời gian chuyển bước và tỷ lệ Rework.
- [ ] Kế hoạch tháo gỡ nút thắt ưu tiên kèm ước lượng tác động lên Cycle Time.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/aia-process-mining-bottleneck-map.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\aia-process-mining-bottleneck-map` (Windows) hoặc `~/.gemini/config/plugins/aia-process-mining-bottleneck-map` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/aia-process-mining-bottleneck-map/` vào `.agents/skills/aia-process-mining-bottleneck-map` hoặc `.claude/skills/aia-process-mining-bottleneck-map`.

### Cấu trúc tệp trong Repository
```text
aia-process-mining-bottleneck-map/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/aia-process-mining-bottleneck-map/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
