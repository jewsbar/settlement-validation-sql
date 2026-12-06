# 데이터
 
콘텐츠 매출 정산 구조를 본뜬 더미 데이터 (실데이터 아님)
 
정산 업무에서 자주 생기는 불일치 4유형을 일부러 심어 둠 → [오류 설계](../docs/error_design.md)
 
## 파일
 
| 파일 | 행 수 | 내용 | 쓰는 질문 |
| --- | ---: | --- | :---: |
| `sales.csv` | 30,262 | 플랫폼·작품별 월 매출 (정산월 202512~202611) | Q1 · Q3 · Q4 |
| `platform_map.csv` | 22 | 플랫폼 매핑표 | Q1 |
| `author_master.csv` | 134 | 작가 마스터 (계약상태) | Q3 · Q4 |
| `rate_table.csv` | 94 | 요율 예외 작품의 요율 | Q2 |
| `statement.csv` | 282 | 202611 작가별 정산서 (작가·작품당 한 줄) | Q2 |
| `payout.csv` | 128 | 202611 작가별 지급내역 | Q2 |
 
## 열
 
**sales.csv**
 
| 열 | 설명 |
| --- | --- |
| `settle_month` | 정산월 (YYYYMM) |
| `service_month` | 서비스월 (YYYYMM) |
| `platform` | 플랫폼명 |
| `title` | 작품명 |
| `platform_sales` | 플랫폼 매출 (원) |
| `company_sales` | 자사 매출 (원) |
| `bw_volume` | 흑백단행본 여부 |
| `category` | 분류 (국내_만화, 국내_소설, CP_A~E) |
| `co_production` | 공동제작 여부 (`공동제작` 또는 `0`) |
| `rs_rate` | 작가 요율 (`중복`이면 rate_table 참고) |
| `author_names` | 작가명 (공동 작가는 `/`로 연결) |
| `author_1` ~ `author_9` | 작가 (없으면 `0`) |
| `share_1` ~ `share_9` | 작가별 분배율 |
 
**나머지 파일**
 
| 파일 | 열 |
| --- | --- |
| `platform_map.csv` | `platform`, `report_name` (정산서 표기명) |
| `author_master.csv` | `author`, `contract_status` (진행 · 종료 · 빈칸) |
| `rate_table.csv` | `title`, `base_rate`, `exception_platform`, `exception_rate` |
| `statement.csv` | `settle_month`, `author`, `title`, `rate`, `share`, `amount` (정산금액) |
| `payout.csv` | `settle_month`, `author`, `payout_amount` (지급액) |
 
## 계산 규칙
 
- 정산금액 = `company_sales` × 요율 × 분배율. 작가·작품별로 합친 뒤 반올림
- `rs_rate`가 `중복`인 작품은 `exception_platform` 매출에 `exception_rate`, 나머지 플랫폼 매출에 `base_rate` 적용
- 정산서 생성 대상은 `contract_status`가 `종료`가 아닌 작가 (빈칸 포함)
- CP 작품(`author_1`이 `0`)은 작가 정산 대상 아님
 
