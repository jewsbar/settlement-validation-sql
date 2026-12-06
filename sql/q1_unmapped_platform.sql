-- Q1. 매출 데이터의 플랫폼명 중 플랫폼 매핑표에 없는 건이 있는가?
-- 방법: sales를 platform_map에 LEFT JOIN → 짝이 없는 행은 매핑표 쪽 열이 null
-- 실무 사례: 신규 플랫폼이 매핑표에 없어 처리 프로그램이 "알 수 없는 플랫폼명"으로 보고
-- 결과: 5행 (202610 정산분) — '플랫폼 K' 띄어쓰기 2행, 신규 '플랫폼W' 3행
SELECT s.settle_month, s.platform, s.title
FROM `su-datalab.settlement_validation.sales` AS s
LEFT JOIN `su-datalab.settlement_validation.platform_map` AS p
  ON s.platform = p.platform
WHERE p.platform IS NULL
ORDER BY s.settle_month, s.platform;
