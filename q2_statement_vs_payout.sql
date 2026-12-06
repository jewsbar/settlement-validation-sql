-- Q2. 작가별 지급내역 금액과 정산서 금액이 다른 건이 있는가?
-- 방법: 11월(202611) 정산서 금액을 작가별로 합쳐 지급액과 대사 → 차이 난 작가의 정산서에서 요율 예외 작품(rate_table) 확인
-- 실무 사례: 같은 작품인데 카카오 매출만 분배율 70%, 정산서는 행을 작품 단위로만 나눠 요율 차이가 묻힘
-- 결과: 작가 8명 — 지급액이 정산서보다 6~51 많음(차액 합계 127). 원인: 플랫폼R 매출에 예외요율 70% 대신 기본요율 적용
--       (작가002·014·051·053 각 13, 작가136 51, 작가137 6, 작가151 12, 작가157 6)
-- 참고: 한쪽에만 있는 작가도 잡히도록 FULL OUTER JOIN 사용.
WITH st AS (
  SELECT author, SUM(amount) AS statement_amount
  FROM `su-datalab.settlement_validation.statement`
  WHERE settle_month = 202611
  GROUP BY author
),
po AS (
  SELECT author, SUM(payout_amount) AS payout_amount
  FROM `su-datalab.settlement_validation.payout`
  WHERE settle_month = 202611
  GROUP BY author
),
diff AS (
  SELECT
    COALESCE(po.author, st.author) AS author,
    po.payout_amount,
    st.statement_amount,
    IFNULL(po.payout_amount, 0) - IFNULL(st.statement_amount, 0) AS diff
  FROM po
  FULL OUTER JOIN st ON po.author = st.author
  WHERE IFNULL(po.payout_amount, 0) != IFNULL(st.statement_amount, 0)
),
exception_titles AS (
  -- 정산서에 실린 작품 중 요율 예외가 있는 작품(RS '중복')
  SELECT s.author, STRING_AGG(DISTINCT s.title, ', ') AS exception_titles
  FROM `su-datalab.settlement_validation.statement` AS s
  JOIN `su-datalab.settlement_validation.rate_table` AS r
    ON s.title = r.title
  WHERE s.settle_month = 202611
  GROUP BY s.author
)
SELECT d.author, d.payout_amount, d.statement_amount, d.diff, t.exception_titles
FROM diff AS d
LEFT JOIN exception_titles AS t ON d.author = t.author
ORDER BY d.author;
