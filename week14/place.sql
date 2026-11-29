-- =====================================================================
--  빅데이터와 비즈니스인텔리전스 (2026-2) 입지 제안: 상권 한 곳 고르기  week14/place.sql
--  서울시 상권분석서비스(추정매출-상권) 2024년 1분기 ~ 2026년 2분기
--  (서울열린데이터광장 OA-15572, 서울신용보증재단)   DB: data/seoul_sales.db, 표 sales
--
--  시작: 이 파일은 고치지 않음. 터미널에 아래 한 줄을 입력해 내 파일로 복사한 뒤
--        내작업/w14_place.sql을 열어서 씀
--          cp week14/place.sql 내작업/w14_place.sql
--        보고서 파일도 아래 줄로 복사함. -n은 이미 있는 파일을 덮어쓰지 않게 함
--          cp -n week14/보고서_틀.md 내작업/w14_보고서.md
--
--  실행: 블록 하나를 SELECT부터 ; 까지 마우스로 끌어 선택 -> 오른쪽 클릭 ->
--        Run Query 바로 아래의 Run Selected Query (SQLite 확장의 메뉴)
--        처음 한 번은 데이터베이스로 data/seoul_sales.db를 고름. 결과 창이 비어 있으면 한 번 더 실행
--
--  업종: 치킨전문점
--  기간: 2025년 네 분기의 합(20251~20254)을 2024년 네 분기의 합(20241~20244)과 비교
--        상권 한 곳의 매출은 분기마다 크게 흔들리므로 1년 합으로 봄.
--        2026년은 두 분기뿐이라 네 분기가 모두 있는 가장 최근 해인 2025년을 씀.
--  내 업종으로 바꾸기: Ctrl+H, 찾기 칸에 따옴표를 붙인 치킨전문점, 바꾸기 칸에 따옴표를 붙인 내 업종
--        -> 모두 바꾸기(Ctrl+Alt+Enter). [1]~[7]의 업종 이름 7곳이 한 번에 바뀜.
--  표 sales의 한 행 = 한 분기 · 한 상권 · 한 업종.
--  상권_코드_명 = 상권 이름. 상권_구분_코드_명 = 발달상권, 골목상권, 관광특구, 전통시장.
--  당월_매출_금액 = 그 분기의 매출(원). 1e8(1억)로 나누면 억 원. 카드 결제 등으로 추정한 값.
--  이 표에는 점포 수 열이 없음. 그래서 점포 한 곳당 매출은 구할 수 없음.
--  증감률(%) = (2025년 - 2024년) * 100.0 / 2024년
--  건당 금액(원) = 2025년 매출 합 / 2025년 결제 건수 합
-- =====================================================================


-- [1] 업종 전체: 2024년 매출, 2025년 매출, 증감률, 2025년 상권 수 ===============
--     BETWEEN 20251 AND 20254 = 20251, 20252, 20253, 20254 네 분기.
--     COUNT(DISTINCT ...)는 서로 다른 값의 개수. 2025년에 매출이 있는 상권 수.

SELECT ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 작년_억,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 매출_억,
       ROUND(100.0 *
             (SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                  THEN 당월_매출_금액 END)
            - SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                  THEN 당월_매출_금액 END))
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                   THEN 당월_매출_금액 END), 1)
         AS 증감률,
       COUNT(DISTINCT CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                           THEN 상권_코드_명 END)
         AS 상권_수
FROM   sales
WHERE  서비스_업종_코드_명 = '치킨전문점'
  AND  기준_년분기_코드 BETWEEN 20241 AND 20254;


-- [2] 상권별 표: 2025년 매출이 큰 10곳 =========================================
--     GROUP BY 상권_코드_명: 상권마다 한 묶음 -> 상권마다 1행. 구분은 상권마다 하나라 함께 묶음.
--     LIMIT 10: 맨 위 10행만 보여 줌. 결과의 줄 번호가 곧 매출 순위.
--     실행하기 전에 1위 상권의 구분(발달상권, 골목상권, 관광특구, 전통시장)을 적어 봄.

SELECT 상권_코드_명 AS 상권,
       상권_구분_코드_명 AS 구분,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 작년_억,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 매출_억,
       ROUND(100.0 *
             (SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                  THEN 당월_매출_금액 END)
            - SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                  THEN 당월_매출_금액 END))
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                   THEN 당월_매출_금액 END), 1)
         AS 증감률,
       ROUND(1.0 * SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                       THEN 당월_매출_금액 END)
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                   THEN 당월_매출_건수 END), 0)
         AS 건당
FROM   sales
WHERE  서비스_업종_코드_명 = '치킨전문점'
  AND  기준_년분기_코드 BETWEEN 20241 AND 20254
GROUP BY 상권_코드_명, 상권_구분_코드_명
ORDER BY 매출_억 DESC
LIMIT 10;


-- [3] 증감률이 큰 10곳 =========================================================
--     [2]와 같고 맨 아래 ORDER BY만 증감률로 바꿈.
--     실행하기 전에 1위 상권의 작년(2024년) 매출이 얼마쯤일지 골라 수업 사이트 문항 5에 답함.

SELECT 상권_코드_명 AS 상권,
       상권_구분_코드_명 AS 구분,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 작년_억,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 매출_억,
       ROUND(100.0 *
             (SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                  THEN 당월_매출_금액 END)
            - SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                  THEN 당월_매출_금액 END))
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                   THEN 당월_매출_금액 END), 1)
         AS 증감률,
       ROUND(1.0 * SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                       THEN 당월_매출_금액 END)
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                   THEN 당월_매출_건수 END), 0)
         AS 건당
FROM   sales
WHERE  서비스_업종_코드_명 = '치킨전문점'
  AND  기준_년분기_코드 BETWEEN 20241 AND 20254
GROUP BY 상권_코드_명, 상권_구분_코드_명
ORDER BY 증감률 DESC
LIMIT 10;


-- [4] [3]의 1위 상권의 행 보기 =================================================
--     상권 이름은 [3]의 결과 첫 행에서 복사해 따옴표 안에 넣음(업종마다 다름).
--     실행하기 전에 2024년 행이 몇 개일지 적어 봄.

SELECT 기준_년분기_코드 AS 분기,
       당월_매출_금액 AS 매출_원,
       당월_매출_건수 AS 건수
FROM   sales
WHERE  서비스_업종_코드_명 = '치킨전문점'
  AND  상권_코드_명 = '길동주민센터(강동도서관)'
  AND  기준_년분기_코드 BETWEEN 20241 AND 20254
ORDER BY 기준_년분기_코드;


-- [5] 작년 매출이 일정 규모 이상인 상권만 남긴 증감률 순위 ======================
--     [3]에 분기_수 열과 HAVING 줄을 더함. HAVING은 GROUP BY로 만든 묶음(상권)을 거름.
--     WHERE는 묶기 전의 행을, HAVING은 묶은 뒤의 상권을 거름.
--     빈칸 ____ : 작년(2024년) 매출이 10억 원 이상인 상권만 남기는 조건.
--                 수업 사이트 문항 6에서 고른 줄을 그대로 씀. 빈칸을 두고 실행하면 오류.
--     분기_수 = 이 상권에 행이 있는 분기 수(2024~2025년, 최대 8).
--     고쳐 보기: HAVING 줄 끝에 AND COUNT(DISTINCT 기준_년분기_코드) = 8 을 더해
--                두 해 모두 네 분기가 있는 상권만 남겨 봄.

SELECT 상권_코드_명 AS 상권,
       상권_구분_코드_명 AS 구분,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 작년_억,
       ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                 THEN 당월_매출_금액 END) / 1e8, 1)
         AS 매출_억,
       ROUND(100.0 *
             (SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                  THEN 당월_매출_금액 END)
            - SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                  THEN 당월_매출_금액 END))
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                   THEN 당월_매출_금액 END), 1)
         AS 증감률,
       ROUND(1.0 * SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                       THEN 당월_매출_금액 END)
             / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                   THEN 당월_매출_건수 END), 0)
         AS 건당,
       COUNT(DISTINCT 기준_년분기_코드) AS 분기_수
FROM   sales
WHERE  서비스_업종_코드_명 = '치킨전문점'
  AND  기준_년분기_코드 BETWEEN 20241 AND 20254
GROUP BY 상권_코드_명, 상권_구분_코드_명
HAVING ____
ORDER BY 증감률 DESC
LIMIT 10;


-- [6] 고른 상권 한 곳의 숫자 (읽고 실행) ========================================
--     입지 제안 문단에 쓸 숫자를 한 행으로 냄. 맨 아래 따옴표 안의 상권 이름만 바꿈.
--     RANK() OVER (ORDER BY ... DESC) = 2025년 매출이 큰 순서의 순위(1위부터).
--     COUNT(...) OVER () = 2025년 매출이 있는 상권의 수. 순위와 함께 "몇 곳 중 몇 위"로 씀.
--     괄호 안 SELECT가 모든 상권의 순위를 먼저 매기고, 바깥 WHERE가 한 상권만 남김.

SELECT *
FROM (SELECT 상권_코드_명 AS 상권,
             상권_구분_코드_명 AS 구분,
             RANK() OVER (ORDER BY SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                                       THEN 당월_매출_금액 END) DESC)
               AS 순위,
             COUNT(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                       THEN 당월_매출_금액 END)) OVER ()
               AS 상권_수,
             ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                       THEN 당월_매출_금액 END) / 1e8, 1)
               AS 작년_억,
             ROUND(SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                       THEN 당월_매출_금액 END) / 1e8, 1)
               AS 매출_억,
             ROUND(100.0 *
                   (SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                        THEN 당월_매출_금액 END)
                  - SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                        THEN 당월_매출_금액 END))
                   / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                         THEN 당월_매출_금액 END), 1)
               AS 증감률,
             ROUND(1.0 * SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                             THEN 당월_매출_금액 END)
                   / SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                         THEN 당월_매출_건수 END), 0)
               AS 건당
      FROM   sales
      WHERE  서비스_업종_코드_명 = '치킨전문점'
        AND  기준_년분기_코드 BETWEEN 20241 AND 20254
      GROUP BY 상권_코드_명, 상권_구분_코드_명)
WHERE 상권 = '삼전역 3번';


-- [7] 내 업종의 작년 매출 기준 고르기 ==========================================
--     작년(2024년) 매출이 1억, 5억, 10억, 50억 원 이상인 상권이 각각 몇 곳인지 셈.
--     수업에서 쓰는 기준: 남는 상권이 상권_수의 5분의 1 이상인 기준 중 가장 큰 것.
--     (치킨전문점: 상권_수 540의 5분의 1은 108 -> 10억 원 이상 109곳이 남아 10억 원)
--     고른 기준은 [5]의 HAVING 줄의 10e8 자리에 씀(5억이면 5e8, 1억이면 1e8).

SELECT COUNT(a25)          AS 상권_수,
       SUM(a24 >= 1e8)     AS 억1_이상,
       SUM(a24 >= 5e8)     AS 억5_이상,
       SUM(a24 >= 10e8)    AS 억10_이상,
       SUM(a24 >= 50e8)    AS 억50_이상
FROM (SELECT 상권_코드_명,
             SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20241 AND 20244
                 THEN 당월_매출_금액 END) AS a24,
             SUM(CASE WHEN 기준_년분기_코드 BETWEEN 20251 AND 20254
                 THEN 당월_매출_금액 END) AS a25
      FROM   sales
      WHERE  서비스_업종_코드_명 = '치킨전문점'
        AND  기준_년분기_코드 BETWEEN 20241 AND 20254
      GROUP BY 상권_코드_명);


-- [8] 내 업종 고르기 ===========================================================
--     업종 목록(62행). 고를 업종 이름을 결과 창에서 그대로 복사함.
--     치킨전문점은 수업에서 예로 풀었음. 보고서의 다른 칸과 같은 업종을 고름.

SELECT DISTINCT 서비스_업종_코드_명 AS 업종
FROM   sales
ORDER BY 업종;


-- [부록] 이름이 바뀐 상권 (읽기용) ==============================================
--     상권_코드는 상권마다 하나인 번호. 같은 번호인데 이름이 둘인 상권을 찾음.
--     혜회동주민센터(2024년) -> 혜화동주민센터(2025년부터)처럼 이름이 바뀌면
--     상권_코드_명으로 묶을 때 한 상권이 두 행으로 나뉘고, 증감률이 빈 칸이 됨.
--     이런 상권을 고를 때는 GROUP BY 상권_코드_명 대신 GROUP BY 상권_코드로 묶음.

SELECT 상권_코드,
       GROUP_CONCAT(DISTINCT 상권_코드_명) AS 이름들,
       MIN(기준_년분기_코드) AS 첫_분기,
       MAX(기준_년분기_코드) AS 끝_분기
FROM   sales
GROUP BY 상권_코드
HAVING COUNT(DISTINCT 상권_코드_명) > 1;
