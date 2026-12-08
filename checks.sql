-- ========================================
-- ЗАПРОС 1: Участники с активным абонементом
-- ========================================
SELECT 
    m.id,
    m.first_name || ' ' || m.last_name AS full_name,
    m.email,
    mem.name AS membership_type,
    m.membership_start,
    m.membership_end,
    CASE 
        WHEN m.membership_end >= date('now') THEN '✅ Активен'
        ELSE '❌ Истёк'
    END AS status
FROM members m
JOIN memberships mem ON m.membership_id = mem.id
WHERE m.membership_end >= date('now')
ORDER BY m.membership_end ASC;

-- ========================================
-- ЗАПРОС 2: Количество записей на занятия по датам
-- ========================================
SELECT 
    c.schedule_day,
    c.schedule_time,
    c.name AS class_name,
    t.first_name || ' ' || t.last_name AS trainer,
    COUNT(ce.id) AS enrolled_count,
    c.max_capacity,
    c.max_capacity - COUNT(ce.id) AS spots_left
FROM classes c
JOIN trainers t ON c.trainer_id = t.id
LEFT JOIN class_enrollments ce ON c.id = ce.class_id AND ce.status = 'active'
GROUP BY c.id
ORDER BY 
    CASE c.schedule_day
        WHEN 'Monday' THEN 1
        WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3
        WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5
        WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END,
    c.schedule_time;

-- ========================================
-- ЗАПРОС 3: Список тренеров и их занятия
-- ========================================
SELECT 
    t.first_name || ' ' || t.last_name AS trainer_name,
    t.specialization,
    c.name AS class_name,
    c.schedule_day,
    c.schedule_time,
    c.duration_minutes || ' мин' AS duration
FROM trainers t
LEFT JOIN classes c ON t.id = c.trainer_id
ORDER BY t.last_name, c.schedule_day;

-- ========================================
-- ЗАПРОС 4: Участники, которые давно не посещали клуб (более 30 дней)
-- ========================================
SELECT 
    m.id,
    m.first_name || ' ' || m.last_name AS full_name,
    m.email,
    m.phone,
    MAX(v.visit_date) AS last_visit,
    CAST(julianday('now') - julianday(MAX(v.visit_date)) AS INTEGER) AS days_ago
FROM members m
LEFT JOIN visits v ON m.id = v.member_id
GROUP BY m.id
HAVING days_ago > 30 OR last_visit IS NULL
ORDER BY days_ago DESC;

-- ========================================
-- ЗАПРОС 5: Топ-3 самых популярных занятий
-- ========================================
SELECT 
    c.name AS class_name,
    t.first_name || ' '