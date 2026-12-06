-- Q4. 매출 데이터의 작가명 중 작가 마스터에 없는 이름이 있는가?
-- 방법: author_1~9를 UNION ALL로 한 열로 펴고 author_master에 LEFT JOIN → 짝 없는 이름 찾기, TRIM으로 공백 문제와 표기 차이 구분
-- 배경: 같은 작가가 데이터마다 다른 표기(띄어쓰기, 앞뒤 공백, 번호 자릿수)로 입력되는 경우
-- 결과: 4행 (202610 정산분) — '작가 002' 띄어쓰기 2행(작품062), '작가108 ' 끝 공백 1행(작품119),
--       '작가23' 앞자리 0 누락 1행(작품214의 작가 2)
WITH sales_authors AS (
  SELECT settle_month, title, 1 AS author_no, CAST(author_1 AS STRING) AS author FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 2, CAST(author_2 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 3, CAST(author_3 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 4, CAST(author_4 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 5, CAST(author_5 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 6, CAST(author_6 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 7, CAST(author_7 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 8, CAST(author_8 AS STRING) FROM `su-datalab.settlement_validation.sales`
  UNION ALL SELECT settle_month, title, 9, CAST(author_9 AS STRING) FROM `su-datalab.settlement_validation.sales`
)
SELECT
  a.settle_month,
  a.title,
  a.author_no,
  CONCAT('[', a.author, ']') AS author_shown,  -- 끝 공백이 보이도록 대괄호로 감쌈
  CASE WHEN m2.author IS NOT NULL THEN '앞뒤 공백' ELSE '표기 다름' END AS cause
FROM sales_authors AS a
LEFT JOIN `su-datalab.settlement_validation.author_master` AS m
  ON a.author = m.author
LEFT JOIN `su-datalab.settlement_validation.author_master` AS m2
  ON TRIM(a.author) = m2.author
WHERE a.author != '0'  -- 빈 작가 칸은 0으로 채워져 있음 (CP 작품 포함)
  AND m.author IS NULL
ORDER BY a.settle_month, a.title;
