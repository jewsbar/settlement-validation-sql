-- Q3. 당월(202611) 매출이 없는데 정산서 생성 대상에 포함된 작가가 있는가?
-- 방법: 정산 대상(계약상태가 '종료'가 아닌 작가, 빈칸 포함) 중 당월 sales의 author_1~9 어디에도 없는 작가를 NOT EXISTS로 찾기
-- 배경: 계약이 끝났는데 상태값이 갱신되지 않아 불필요한 정산서가 만들어지는 경우
-- 결과: 3명 (작가065, 작가084, 작가115 — 모두 계약상태 빈칸)
-- 참고: 빈 작가 열이 적재 시 INT64로 잡혀 CAST(… AS STRING)으로 맞춤.
--       NOT IN은 비교 목록에 null이 있으면 0행이 되므로 NOT EXISTS 사용.
SELECT m.author, m.contract_status
FROM `su-datalab.settlement_validation.author_master` AS m
WHERE (m.contract_status != '종료' OR m.contract_status IS NULL)
  AND NOT EXISTS (
    SELECT 1
    FROM `su-datalab.settlement_validation.sales` AS s
    WHERE s.settle_month = 202611
      AND m.author IN (
        CAST(s.author_1 AS STRING), CAST(s.author_2 AS STRING), CAST(s.author_3 AS STRING),
        CAST(s.author_4 AS STRING), CAST(s.author_5 AS STRING), CAST(s.author_6 AS STRING),
        CAST(s.author_7 AS STRING), CAST(s.author_8 AS STRING), CAST(s.author_9 AS STRING)
      )
  )
ORDER BY m.author;
