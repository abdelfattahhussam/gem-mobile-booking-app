-- PLACEHOLDER demo prices. NOT official museum prices.
-- Verify against the museum's current public price list before any real demo.

INSERT OR IGNORE INTO ticket_types
  (id, nationality_category, visitor_type, name_ar, name_en,
   description_ar, description_en, price_piasters, is_active,
   requires_eligibility_proof, eligibility_notes_ar, eligibility_notes_en)
VALUES
  ('egyptian_adult',   'egyptian', 'adult',   'مصري - بالغ',  'Egyptian - Adult',
   'سعر تجريبي', 'PLACEHOLDER price', 10000, 1, 0, '', ''),
  ('egyptian_student', 'egyptian', 'student', 'مصري - طالب',  'Egyptian - Student',
   'سعر تجريبي', 'PLACEHOLDER price', 5000, 1, 1,
   'يتطلب إثبات صفة الطالب', 'Student proof required'),
  ('egyptian_child',   'egyptian', 'child',   'مصري - طفل',   'Egyptian - Child',
   'سعر تجريبي', 'PLACEHOLDER price', 0, 1, 1,
   'الحد العمري يُراجع مع السياسة الرسمية', 'Age limit to be confirmed against official policy'),
  ('arab_adult',       'arab', 'adult',   'عربي - بالغ',  'Arab - Adult',
   'سعر تجريبي', 'PLACEHOLDER price', 40000, 1, 0, '', ''),
  ('arab_student',     'arab', 'student', 'عربي - طالب',  'Arab - Student',
   'سعر تجريبي', 'PLACEHOLDER price', 20000, 1, 1,
   'يتطلب إثبات صفة الطالب', 'Student proof required'),
  ('foreign_resident_adult', 'foreign_resident', 'adult', 'مقيم - بالغ', 'Resident - Adult',
   'سعر تجريبي', 'PLACEHOLDER price', 20000, 1, 1,
   'يتطلب إثبات الإقامة', 'Residence proof required'),
  ('other_adult',      'other', 'adult',  'أجنبي - بالغ', 'Foreign - Adult',
   'سعر تجريبي', 'PLACEHOLDER price', 40000, 1, 0, '', '');

WITH RECURSIVE
days(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM days WHERE n < 30),
times(t) AS (VALUES ('08:30'), ('11:00'), ('13:00'), ('15:00'), ('17:00'))
INSERT OR IGNORE INTO visit_slots (id, visit_date, start_time, capacity, is_active)
SELECT
  date('now', '+' || n || ' days') || '_' || replace(t, ':', ''),
  date('now', '+' || n || ' days'),
  t,
  100,
  1
FROM days CROSS JOIN times;