-- Таблица тренеров
CREATE TABLE trainers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    specialization TEXT NOT NULL,
    phone TEXT UNIQUE NOT NULL,
    hire_date DATE NOT NULL DEFAULT (date('now')),
    salary REAL NOT NULL CHECK(salary > 0)
);

-- Таблица типов абонементов
CREATE TABLE memberships (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    duration_days INTEGER NOT NULL CHECK(duration_days > 0),
    price REAL NOT NULL CHECK(price > 0),
    description TEXT
);

-- Таблица участников
CREATE TABLE members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT NOT NULL,
    birth_date DATE NOT NULL,
    registration_date DATE NOT NULL DEFAULT (date('now')),
    membership_id INTEGER,
    membership_start DATE,
    membership_end DATE,
    FOREIGN KEY (membership_id) REFERENCES memberships(id)
);

-- Таблица оплат
CREATE TABLE payments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    membership_id INTEGER NOT NULL,
    amount REAL NOT NULL CHECK(amount > 0),
    payment_date DATE NOT NULL DEFAULT (date('now')),
    payment_method TEXT NOT NULL CHECK(payment_method IN ('cash', 'card', 'transfer')),
    FOREIGN KEY (member_id) REFERENCES members(id),
    FOREIGN KEY (membership_id) REFERENCES memberships(id)
);

-- Таблица занятий
CREATE TABLE classes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    trainer_id INTEGER NOT NULL,
    schedule_day TEXT NOT NULL CHECK(schedule_day IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')),
    schedule_time TIME NOT NULL,
    duration_minutes INTEGER NOT NULL CHECK(duration_minutes > 0),
    max_capacity INTEGER NOT NULL CHECK(max_capacity > 0),
    description TEXT,
    FOREIGN KEY (trainer_id) REFERENCES trainers(id)
);

-- Таблица посещений
CREATE TABLE visits (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    visit_date DATE NOT NULL DEFAULT (date('now')),
    check_in_time TIME,
    check_out_time TIME,
    notes TEXT,
    FOREIGN KEY (member_id) REFERENCES members(id)
);

-- Таблица записи на занятия (связь многие-ко-многим)
CREATE TABLE class_enrollments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,
    enrollment_date DATE NOT NULL DEFAULT (date('now')),
    status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active', 'cancelled', 'completed')),
    FOREIGN KEY (member_id) REFERENCES members(id),
    FOREIGN KEY (class_id) REFERENCES classes(id),
    UNIQUE(member_id, class_id, enrollment_date)
);

-- Индексы для ускорения поиска
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_members_membership_end ON members(membership_end);
CREATE INDEX idx_visits_member_date ON visits(member_id, visit_date);
CREATE INDEX idx_classes_trainer ON classes(trainer_id);
CREATE INDEX idx_payments_member ON payments(member_id);
CREATE INDEX idx_enrollments_member ON class_enrollments(member_id);