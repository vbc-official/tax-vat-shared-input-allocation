<#
.SYNOPSIS
PowerShell runner for standalone skill repository tax-vat-shared-input-allocation.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tax-vat-shared-input-allocation'
)

$ErrorActionPreference = 'Stop'
$SkillId = '029'
$SkillSlug = 'tax-vat-shared-input-allocation'
$RepoUrl = 'https://github.com/vbc-official/tax-vat-shared-input-allocation.git'

$RequiredInputs = @(
    @{ Field = 'Doanh thu chịu thuế trong kỳ'; Detail = 'Tổng doanh thu bán ra áp thuế suất 0%, 5%, 8%, 10% (không bao gồm thuế GTGT).' },
    @{ Field = 'Doanh thu KCT trong kỳ'; Detail = 'Tổng doanh thu không chịu thuế GTGT và doanh thu không phải kê khai tính nộp nhưng được tính vào mẫu số (nếu có theo quy định).' },
    @{ Field = 'Thuế GTGT đầu vào hạch toán riêng'; Detail = 'Thuế đầu vào dùng riêng cho hoạt động chịu thuế (khấu trừ 100%) và dùng riêng cho KCT (không khấu trừ).' },
    @{ Field = 'Thuế GTGT đầu vào dùng chung'; Detail = 'Thuế GTGT của chi phí văn phòng, điện nước, thuê nhà, phần mềm quản lý dùng chung cho cả 2 hoạt động.' }
)
$Checklist = @(
    'Bảng phân loại chi tiết hóa đơn đầu vào thành 3 nhóm (chịu thuế, KCT, dùng chung).',
    'Phụ lục 01-4A/GTGT hàng tháng/quý và Phụ lục 01-4B/GTGT điều chỉnh cuối năm.',
    'Bút toán hạch toán kết chuyển phần thuế GTGT không được khấu trừ vào chi phí hợp lệ.',
    'Đối chiếu khớp số thuế được khấu trừ trên 01/GTGT và sổ cái TK 133.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Phân bổ thuế GTGT đầu vào dùng chung cho hoạt động chịu thuế và KCT'
            Category = 'Thuế & Kế toán Doanh nghiệp 2026'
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
