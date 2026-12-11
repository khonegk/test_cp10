import os
import re
from decimal import Decimal
from pathlib import Path

import psycopg2
import pytest
from psycopg2 import errors

BASE_DIR = Path(__file__).parent


def load_queries():
    """Читает queries.sql и разбирает его на словарь {номер: текст запроса}."""
    text = (BASE_DIR / "queries.sql").read_text(encoding="utf-8")
    parts = re.split(r"^-- Запрос (\d+)\..*$", text, flags=re.MULTILINE)
    # parts: ['', '1', 'sql1', '2', 'sql2', ...]
    return {int(parts[i]): parts[i + 1].strip() for i in range(1, len(parts), 2)}


@pytest.fixture(scope="module")
def conn():
    # параметры подключения берутся из переменных окружения
    connection = psycopg2.connect(
        host=os.getenv("PGHOST", "localhost"),
        port=os.getenv("PGPORT", "5432"),
        dbname=os.getenv("PGDATABASE", "shop_pytest"),
        user=os.getenv("PGUSER", "postgres"),
        password=os.getenv("PGPASSWORD", ""),
    )
    with connection.cursor() as cur:
        cur.execute((BASE_DIR / "schema.sql").read_text(encoding="utf-8"))
        cur.execute((BASE_DIR / "data.sql").read_text(encoding="utf-8"))
    connection.commit()
    yield connection
    connection.rollback()
    connection.close()


@pytest.fixture(scope="module")
def queries():
    return load_queries()


def run(conn, sql):
    with conn.cursor() as cur:
        cur.execute(sql)
        return cur.fetchall()


def test_all_five_queries_found(queries):
    assert sorted(queries) == [1, 2, 3, 4, 5]


def test_q1_customers_with_orders_this_month(conn, queries):
    rows = run(conn, queries[1])
    assert rows == [
        (1, "Алиев", "Магомед", Decimal("34400.00")),
        (2, "Гаджиев", "Али", Decimal("9500.00")),
    ]


def test_q1_sorted_by_total_descending(conn, queries):
    totals = [row[3] for row in run(conn, queries[1])]
    assert totals == sorted(totals, reverse=True)


def test_q2_price_above_category_average(conn, queries):
    rows = run(conn, queries[2])
    assert [(r[0], r[1]) for r in rows] == [
        (7, "Энциклопедия"),
        (10, "Кроссовки"),
        (8, "Куртка"),
        (4, "Планшет"),
        (1, "Смартфон"),
    ]


def test_q2_sorted_by_price_ascending(conn, queries):
    prices = [row[3] for row in run(conn, queries[2])]
    assert prices == sorted(prices)


def test_q3_orders_with_electronics(conn, queries):
    rows = run(conn, queries[3])
    assert [r[0] for r in rows] == [6, 4, 1, 2, 3]


def test_q3_has_no_duplicate_orders(conn, queries):
    order_ids = [row[0] for row in run(conn, queries[3])]
    assert len(order_ids) == len(set(order_ids))


def test_q4_customers_without_orders_last_year(conn, queries):
    rows = run(conn, queries[4])
    assert [(r[0], r[1], r[2]) for r in rows] == [
        (7, "Алиев", "Заур"),
        (1, "Алиев", "Магомед"),
        (2, "Гаджиев", "Али"),
        (3, "Исаев", "Вагид"),
    ]


def test_q4_year_boundary_customer_is_excluded(conn, queries):
    # у клиента 6 заказ ровно 31 декабря прошлого года, значит в выборке его быть не должно
    ids = [row[0] for row in run(conn, queries[4])]
    assert 6 not in ids


def test_q5_products_never_ordered(conn, queries):
    rows = run(conn, queries[5])
    assert [(r[0], r[1]) for r in rows] == [
        (10, "Кроссовки"),
        (4, "Планшет"),
        (7, "Энциклопедия"),
    ]


def test_negative_price_is_rejected(conn):
    with pytest.raises(errors.CheckViolation):
        with conn.cursor() as cur:
            cur.execute("INSERT INTO products (name, category_id, price) VALUES ('Тест', 1, -5)")
    conn.rollback()


def test_order_for_missing_customer_is_rejected(conn):
    with pytest.raises(errors.ForeignKeyViolation):
        with conn.cursor() as cur:
            cur.execute("INSERT INTO orders (customer_id, order_date) VALUES (999, CURRENT_DATE)")
    conn.rollback()


def test_duplicate_email_is_rejected(conn):
    with pytest.raises(errors.UniqueViolation):
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO customers (first_name, last_name, email) "
                "VALUES ('Тест', 'Тестов', 'ali@example.com')"
            )
    conn.rollback()
