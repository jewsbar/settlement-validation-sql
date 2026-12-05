# 데이터

콘텐츠 매출 정산 구조를 본뜬 더미 데이터입니다. 회사 실데이터는 들어 있지 않습니다.
실무에서 겪은 정산 불일치 4유형을 재현하려고 오류를 일부러 심어 두었습니다 (docs/error_design.md 참고).

## 파일

| 파일 | 행 수 | 내용 |
| --- | --- | --- |
| sales.csv | 30,262 | 플랫폼·작품별 월 매출 (정산월 2025-12 ~ 2026-11) |
| platform_map.csv | 22 | 플랫폼 매핑표 |
| author_master.csv | 134 | 작가 마스터 (계약상태) |
| rate_table.csv | 94 | RS가 '중복'인 작품의 요율 |
| statement.csv | 282 | 2026-11 작가별 정산서 (작가·작품당 한 줄) |
| payout.csv | 128 | 2026-11 작가별 지급내역 |

## sales.csv 열

| 열 | 설명 |
| --- | --- |
| settle_month | 정산월 (YYYYMM) |
| service_month | 서비스월 (YYYYMM) |
| platform | 플랫폼명 |
| title | 작품명 |
| platform_sales | 플랫폼 매출 (원) |
| company_sales | 자사 매출 (원) |
| bw_volume | 흑백단행본 여부 |
| category | 분류 |
| co_production | 공동제작 여부 ('공동제작' 또는 0) |
| rs_rate | 작가 RS 요율 ('중복'이면 rate_table 참고) |
| author_names | 작가명 (공동 작가는 /로 연결) |
| author_1 ~ author_9 | 작가 (없으면 0) |
| share_1 ~ share_9 | 작가별 분배율 |

## 계산 규칙

- 정산금액 = company_sales × 요율 × 분배율. 작가·작품별로 합친 뒤 반올림합니다.
- rs_rate가 '중복'인 작품은 exception_platform 매출에 exception_rate, 나머지 플랫폼 매출에 base_rate를 적용합니다.
- 정산서 생성 대상은 author_master에서 contract_status가 '종료'가 아닌 작가입니다 (빈칸 포함).
- CP 작품(author_1이 0)은 작가 정산 대상이 아닙니다.
