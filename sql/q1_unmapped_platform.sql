-- Q1. 매출 데이터에 플랫폼 매핑표에 없는 플랫폼명이 있는가?
-- 방법: sales를 platform_map에 LEFT JOIN → 짝이 없는 행은 매핑표 쪽 열이 null
-- 배경: 신규 거래처 추가나 표기 실수로 원천 데이터와 기준표의 이름이 어긋나는 경우
-- 결과: 5행 (202610 정산분) — 띄어쓰기 표기 오류 '플랫폼 K' 2행, 매핑표 미등록 '플랫폼W' 3행
SELECT s.settle_month, s.platform, s.title
FROM `su-datalab.settlement_validation.sales` AS s
LEFT JOIN `su-datalab.settlement_validation.platform_map` AS p
  ON s.platform = p.platform
WHERE p.platform IS NULL
ORDER BY s.settle_month, s.platform;
