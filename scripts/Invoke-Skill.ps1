<#
.SYNOPSIS
PowerShell runner for standalone skill repository aia-process-mining-bottleneck-map.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/aia-process-mining-bottleneck-map'
)

$ErrorActionPreference = 'Stop'
$SkillId = '474'
$SkillSlug = 'aia-process-mining-bottleneck-map'
$RepoUrl = 'https://github.com/vbc-official/aia-process-mining-bottleneck-map.git'

$RequiredInputs = @(
    @{ Field = 'Nhật ký sự kiện (Event Log)'; Detail = 'Bảng lịch sử chuyển trạng thái từ ERP, Jira, Zendesk, WMS hoặc bảng Audit Log.' },
    @{ Field = 'Định nghĩa Quy trình chuẩn (Happy Path)'; Detail = 'Trình tự các bước lý tưởng và cam kết thời gian (SLA) cho toàn quy trình.' },
    @{ Field = 'Thuộc tính phân tích (Case Attributes)'; Detail = 'Chi nhánh, loại sản phẩm, giá trị đơn hàng, mức độ ưu tiên để so sánh hiệu suất giữa các nhóm.' },
    @{ Field = 'Mục tiêu cải tiến'; Detail = 'Rút ngắn Cycle Time, giảm tỷ lệ làm lại hay cân bằng tải giữa các nhân sự.' }
)
$Checklist = @(
    'Bộ Event Log đã làm sạch và chuẩn hóa (`case_id`, `activity`, `timestamp`, `resource`).',
    'Bản đồ luồng quy trình thực tế (Directly-Follows Graph) & Top biến thể phổ biến.',
    'Bảng xếp hạng điểm nghẽn theo Median/P90 thời gian chuyển bước và tỷ lệ Rework.',
    'Kế hoạch tháo gỡ nút thắt ưu tiên kèm ước lượng tác động lên Cycle Time.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Phân tích nhật ký quy trình (Process Mining) tìm điểm nghẽn vận hành'
            Category = 'AI Agent, Tự động hóa & BI Dữ liệu'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
