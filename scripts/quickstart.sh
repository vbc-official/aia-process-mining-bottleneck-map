#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="474"
SKILL_SLUG="aia-process-mining-bottleneck-map"
REPO_URL="https://github.com/vbc-official/aia-process-mining-bottleneck-map.git"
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
  printf '  - %s: %s\n' "Nhật ký sự kiện (Event Log)" "Bảng lịch sử chuyển trạng thái từ ERP, Jira, Zendesk, WMS hoặc bảng Audit Log."
  printf '  - %s: %s\n' "Định nghĩa Quy trình chuẩn (Happy Path)" "Trình tự các bước lý tưởng và cam kết thời gian (SLA) cho toàn quy trình."
  printf '  - %s: %s\n' "Thuộc tính phân tích (Case Attributes)" "Chi nhánh, loại sản phẩm, giá trị đơn hàng, mức độ ưu tiên để so sánh hiệu suất giữa các nhóm."
  printf '  - %s: %s\n' "Mục tiêu cải tiến" "Rút ngắn Cycle Time, giảm tỷ lệ làm lại hay cân bằng tải giữa các nhân sự."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bộ Event Log đã làm sạch và chuẩn hóa (`case_id`, `activity`, `timestamp`, `resource`)."
  printf '%s\n' "2. [ ] Bản đồ luồng quy trình thực tế (Directly-Follows Graph) & Top biến thể phổ biến."
  printf '%s\n' "3. [ ] Bảng xếp hạng điểm nghẽn theo Median/P90 thời gian chuyển bước và tỷ lệ Rework."
  printf '%s\n' "4. [ ] Kế hoạch tháo gỡ nút thắt ưu tiên kèm ước lượng tác động lên Cycle Time."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Chuẩn bị và kiểm tra chất lượng Event Log"
  printf '   - %s\n' "Trích xuất dữ liệu gồm `case_id`, `activity`, `timestamp`, `resource`; sắp xếp theo `case_id` và `timestamp` tăng dần."
  printf '   - %s\n' "Xử lý các lỗi dữ liệu phổ biến: múi giờ không đồng nhất, các bước chỉ ghi ngày mà không ghi giờ (làm sai thứ tự), hoặc các hồ sơ chưa kết thúc (Open Cases) cần tách riêng khi tính Cycle Time."
  printf '%s\n' "2. Khám phá luồng thực tế và Phân tích biến thể (Variant Analysis)"
  printf '   - %s\n' "Tạo sơ đồ chuyển tiếp giữa các bước (Directly-Follows Graph) để nhìn thấy toàn cảnh các nhánh rẽ thực tế so với quy trình lý thuyết."
  printf '   - %s\n' "Thống kê Top 5-10 biến thể (Variants) chiếm tỷ trọng lớn nhất để phân biệt đâu là luồng chuẩn và đâu là luồng ngoại lệ."
  printf '%s\n' "3. Đo thời gian chuyển bước và xác định Điểm nghẽn (Bottleneck)"
  printf '   - %s\n' "Tính thời gian trung vị (Median) và phân vị 90 (P90) cho từng cặp chuyển bước `A -> B` để tìm đúng khâu có thời gian chờ lớn nhất."
  printf '   - %s\n' "Phân tách xem chậm do thiếu nhân sự ở khâu duyệt hay do dồn việc vào cuối ngày/cuối tuần."
  printf '%s\n' "4. Đo lường Vòng lặp làm lại (Rework) và Vi phạm quy trình"
  printf '   - %s\n' "Đếm tỷ lệ hồ sơ bị lặp lại cùng một bước (ví dụ: `Bổ sung hồ sơ -> Duyệt -> Trả lại bổ sung`) hoặc nhảy cóc bỏ qua bước kiểm soát bắt buộc."
  printf '   - %s\n' "Phân tích mối liên hệ giữa Rework với loại hồ sơ/chi nhánh để tìm nguyên nhân gốc rễ (thường do nhập thiếu thông tin ngay từ bước đầu)."
  printf '%s\n' "5. Đề xuất phương án tháo gỡ nút thắt và tính ROI tự động hóa"
  printf '   - %s\n' "Đề xuất giải pháp tập trung vào 1-2 nút thắt lớn nhất (ví dụ: thêm form kiểm tra bắt buộc ở bước 1 để cắt giảm 40% vòng lặp trả hồ sơ)."
  printf '   - %s\n' "Ước lượng số giờ công hoặc số ngày Cycle Time tiết kiệm được sau cải tiến để làm cơ sở ưu tiên dự án."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Cycle Time = Timestamp(End_Activity) - Timestamp(Start_Activity) tính trên các Case đã hoàn thành (Closed Cases)."
  printf '  * %s\n' "Rework Rate (%) = (Số Case có ít nhất 1 Activity lặp lại >= 2 lần / Tổng số Case) * 100."
  printf '  * %s\n' "Quy tắc dùng Trung vị (Median) & P90: Luôn dùng Median và P90 thay cho giá trị trung bình (Mean) khi đo thời gian quy trình vì một vài hồ sơ bị treo nhiều tháng sẽ làm méo số trung bình."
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
